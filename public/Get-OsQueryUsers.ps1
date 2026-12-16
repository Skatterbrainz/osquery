function Get-OsQueryUsers {
	<#
	.SYNOPSIS
	Retrieves a list of users from the osquery database.
	
	.DESCRIPTION
	This function queries the 'users' table in the osquery database to retrieve user information.
	
	.PARAMETER Limit
	Specifies the maximum number of user records to return. Default is 0.
	
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.EXAMPLE
	Get-OsQueryUsers

	Retrieves all user records from the osquery database.

	.EXAMPLE
	Get-OsQueryUsers -Limit 50

	Retrieves up to 50 user records from the osquery database.
	
	#>
	
	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][ValidateRange(0,2147483647)][int]$Limit = 0,
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	
	$tablename = "users"
	
	if ($Limit -gt 0) {
		$query = "SELECT * FROM $tablename LIMIT $Limit;"
	} else {
		$query = "SELECT * FROM $tablename;"
	}
	Write-Verbose "Executing query: $query"
	$invokeParams = @{ Query = $query }
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec @invokeParams | Select-Object -Property *, @{Name = "tablename"; Expression = { $tablename }}
}