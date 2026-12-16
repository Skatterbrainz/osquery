function Get-OsQueryFirewall {
	<#
	.SYNOPSIS
		Retrieves firewall rule information from osquery.
	.DESCRIPTION
		Queries the appropriate platform firewall table:
		'iptables' on Linux, 'windows_firewall_rules' on Windows, 'alf' on macOS.
	.PARAMETER ComputerName
		Remote computer to query. If not provided, queries locally.
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.PARAMETER Limit
	Maximum rows per query. Zero adds no row limit.
	.EXAMPLE
		Get-OsQueryFirewall

		Returns firewall rules for the current platform.
	.EXAMPLE
		Get-OsQueryFirewall -ComputerName "server01"

		Returns firewall rules from a remote computer.
	#>
	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(0,2147483647)][int]$Limit = 0,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	$tablename = if ($IsWindows) { 'windows_firewall_rules' } elseif ($IsMacOS) { 'alf' } else { 'iptables' }
	$query = "SELECT * FROM $tablename;"
	Write-Verbose "query: $query"
	$invokeParams = @{ Query = $query }
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit @invokeParams | Select-Object -Property *, @{Name = 'tablename'; Expression = { $tablename }}
}
