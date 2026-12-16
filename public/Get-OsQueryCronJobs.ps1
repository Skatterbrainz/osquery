function Get-OsQueryCronJobs {
	<#
	.SYNOPSIS
		Retrieves crontab scheduled job information from osquery.
	.DESCRIPTION
		Queries the 'crontab' table on Linux and macOS. Not supported on Windows.
	.PARAMETER ComputerName
		Remote computer to query. If not provided, queries locally.
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.PARAMETER Limit
	Maximum rows per query. Zero adds no row limit.
	.EXAMPLE
		Get-OsQueryCronJobs

		Returns all crontab entries on the local machine.
	.EXAMPLE
		Get-OsQueryCronJobs -ComputerName "server01"

		Returns crontab entries from a remote Linux/macOS computer.
	#>
	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(0,2147483647)][int]$Limit = 0,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	if ($IsWindows -and [string]::IsNullOrEmpty($ComputerName)) {
		Write-Warning "The 'crontab' table is not available on Windows."
		return
	}
	$tablename = 'crontab'
	$query = "SELECT * FROM $tablename;"
	Write-Verbose "query: $query"
	$invokeParams = @{ Query = $query }
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit @invokeParams | Select-Object -Property *, @{Name = 'tablename'; Expression = { $tablename }}
}
