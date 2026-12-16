function Get-OsQueryLoggedInUsers {
	<#
	.SYNOPSIS
		Retrieves currently logged-in user session information from osquery.
	.DESCRIPTION
		Queries the 'logged_in_users' table to return active login sessions
		including user, type, host, and login time.
	.PARAMETER ComputerName
		Remote computer to query. If not provided, queries locally.
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.PARAMETER Limit
	Maximum rows per query. Zero adds no row limit.
	.EXAMPLE
		Get-OsQueryLoggedInUsers

		Returns all active login sessions on the local machine.
	.EXAMPLE
		Get-OsQueryLoggedInUsers -ComputerName "server01"

		Returns active sessions on a remote computer.
	#>
	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(0,2147483647)][int]$Limit = 0,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	$tablename = 'logged_in_users'
	$query = "SELECT * FROM $tablename;"
	Write-Verbose "query: $query"
	$invokeParams = @{ Query = $query }
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit @invokeParams | Select-Object -Property *, @{Name = 'tablename'; Expression = { $tablename }}
}
