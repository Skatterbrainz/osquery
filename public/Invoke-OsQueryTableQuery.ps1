function Invoke-OsQueryTableQuery {
	<#
	.SYNOPSIS
		Executes a query against an osquery table.
	.DESCRIPTION
		This function executes a specified query against an osquery table by calling the osqueryi command-line tool.
	.PARAMETER Query
		The osquery SQL query to execute.
	.PARAMETER TableName
		The name of the osquery table to query. If provided, a default query of "SELECT * FROM TableName;" will be constructed.
	.PARAMETER ComputerName
		The name of the remote computer to execute the query on. If omitted, the query runs locally.
	.EXAMPLE
		Invoke-OsQueryTableQuery -Query "SELECT * FROM processes;"

		Executes the specified query against the osquery processes table.
	.EXAMPLE
		Invoke-OsQueryTableQuery -TableName "users"
		
		Executes a default query against the osquery users table.
	.NOTES
		A successful empty query returns no objects. Use -ErrorAction Stop to catch failures.
	#>
	[CmdletBinding()]
	param(
		[parameter(Mandatory=$false)][string]$Query,
		[parameter(Mandatory=$false)][string][Alias('Table')]$TableName,
		[parameter(Mandatory=$false)][string]$ComputerName
	)
	try {
		if ([string]::IsNullOrEmpty($Query) -and -not [string]::IsNullOrEmpty($TableName)) {
			$Query = "SELECT * FROM $TableName;"
		} elseif ([string]::IsNullOrEmpty($Query) -and [string]::IsNullOrEmpty($TableName)) {
			throw "Either Query or TableName parameter must be provided."
		} elseif (-not $Query.EndsWith(';')) {
			$Query += ';'
		}
		$params = @{
			ScriptBlock = {
				param($sql)
				# Resolve on the execution host, which may have a different OS or PATH.
				$bin = Get-Command osqueryi -CommandType Application -ErrorAction SilentlyContinue |
					Select-Object -First 1
				if (!$bin) { throw 'osqueryi not found in PATH on the execution host.' }

				$PSNativeCommandUseErrorActionPreference = $false
				$output = & $bin.Source --json $sql 2>&1
				$exitCode = $LASTEXITCODE
				$messages = [System.Collections.Generic.List[string]]::new()
				$lines = foreach ($line in $output) {
					if ($line -is [System.Management.Automation.ErrorRecord]) {
						$messages.Add($line.ToString())
					} else {
						$line
					}
				}
				[pscustomobject]@{
					ExitCode = $exitCode
					Json = $lines -join [Environment]::NewLine
					Diagnostics = $messages -join [Environment]::NewLine
				}
			}
			ArgumentList = @($Query)
			ErrorAction = 'Stop'
		}
		if (![string]::IsNullOrEmpty($ComputerName)) {
			$params.ComputerName = $ComputerName
		}
		$result = Invoke-Command @params
		if ($result.ExitCode -ne 0) {
			throw "osqueryi failed (exit code $($result.ExitCode)). $($result.Diagnostics)"
		}
		if ($result.Diagnostics) { Write-Warning $result.Diagnostics }
		if ([string]::IsNullOrWhiteSpace($result.Json)) { throw 'osqueryi returned no JSON output.' }
		if (!$result.Json.TrimStart().StartsWith('[')) { throw 'Expected a JSON array from osqueryi.' }
		$result.Json | ConvertFrom-Json -ErrorAction Stop
	} catch {
		$PSCmdlet.WriteError($_)
	}
}
