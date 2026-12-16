function Get-OsQueryDisk {
	<#
	.SYNOPSIS
		Retrieves disk and mount information from osquery.
	.DESCRIPTION
		Queries 'mounts' on Linux/macOS or 'disk_info' on Windows.
	.PARAMETER ComputerName
		Remote computer to query. If not provided, queries locally.
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.PARAMETER Limit
	Maximum rows per query. Zero adds no row limit.
	.EXAMPLE
		Get-OsQueryDisk

		Returns mount points (Linux/macOS) or disk info (Windows).
	.EXAMPLE
		Get-OsQueryDisk -ComputerName "server01"

		Returns disk information from a remote computer.
	#>
	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(0,2147483647)][int]$Limit = 0,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	$tablename = if ($IsWindows) { 'disk_info' } else { 'mounts' }
	$query = "SELECT * FROM $tablename;"
	Write-Verbose "query: $query"
	$invokeParams = @{ Query = $query }
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit @invokeParams | Select-Object -Property *, @{Name = 'tablename'; Expression = { $tablename }}
}
