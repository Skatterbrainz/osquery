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
	.PARAMETER Limit
		Maximum rows per SELECT query. Zero keeps the original query unchanged.
	.PARAMETER TimeoutSec
		Maximum native execution time in seconds. Defaults to 30.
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
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(0,2147483647)][int]$Limit = 0,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	try {
		if ([string]::IsNullOrEmpty($Query) -and -not [string]::IsNullOrEmpty($TableName)) {
			$Query = "SELECT * FROM $TableName;"
		} elseif ([string]::IsNullOrEmpty($Query) -and [string]::IsNullOrEmpty($TableName)) {
			throw "Either Query or TableName parameter must be provided."
		} elseif (-not $Query.EndsWith(';')) {
			$Query += ';'
		}
		if ($Limit -gt 0) {
			# An outer limit preserves ordering, offsets and smaller inner limits.
			$statement = $Query.TrimEnd().TrimEnd(';')
			$syntax = $statement -replace '''(?:[^'']|'''')*''|"[^"]*"|\[[^\]]*\]', ''
			if ($syntax -notmatch '^\s*(SELECT|WITH)\b' -or $syntax.Contains(';')) {
				throw 'Limit requires a single SELECT or WITH query.'
			}
			$Query = "SELECT * FROM ($statement`n) LIMIT $Limit;"
		}
		$params = @{
			ScriptBlock = {
				param($sql, $seconds)
				# Resolve on the execution host, which may have a different OS or PATH.
				$bin = Get-Command osqueryi -CommandType Application -ErrorAction SilentlyContinue |
					Select-Object -First 1
				if (!$bin) { throw 'osqueryi not found in PATH on the execution host.' }

				$process = [System.Diagnostics.Process]::new()
				$started = $false
				try {
					$info = $process.StartInfo
					$info.FileName = $bin.Source
					$info.UseShellExecute = $false
					$info.RedirectStandardOutput = $true
					$info.RedirectStandardError = $true
					$info.StandardOutputEncoding = [Text.Encoding]::UTF8
					$info.StandardErrorEncoding = [Text.Encoding]::UTF8
					$info.ArgumentList.Add('--json')
					$info.ArgumentList.Add($sql)
					$clock = [Diagnostics.Stopwatch]::StartNew()
					$started = $process.Start()
					# Drain both pipes concurrently so large results cannot block the child.
					$stdout = $process.StandardOutput.ReadToEndAsync()
					$stderr = $process.StandardError.ReadToEndAsync()
					$budget = $seconds * 1000
					$exited = $process.WaitForExit($budget)
					$remaining = [int][Math]::Max(0L, $budget - $clock.ElapsedMilliseconds)
					if (!$exited -or ![Threading.Tasks.Task]::WaitAll(@($stdout, $stderr), $remaining)) {
						throw [TimeoutException]::new("osqueryi timed out after $seconds seconds.")
					}
					[pscustomobject]@{
						ExitCode = $process.ExitCode
						Json = $stdout.GetAwaiter().GetResult()
						Diagnostics = $stderr.GetAwaiter().GetResult().TrimEnd()
					}
				} finally {
					try {
						if ($started -and !$process.HasExited) {
							$process.Kill($true)
							$null = $process.WaitForExit(2000)
						}
					} finally {
						$process.Dispose()
					}
				}
			}
			ArgumentList = @($Query, $TimeoutSec)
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
