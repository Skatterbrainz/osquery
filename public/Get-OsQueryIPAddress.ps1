function Get-OsQueryIPAddress {
	<#
	.SYNOPSIS
	Retrieves IP address information from the osquery database.

	.DESCRIPTION
	This function queries the 'interface_addresses' table in the osquery database to retrieve IP address information.

	.PARAMETER Limit
	Specifies the maximum number of IP address records to return. Default is 0.

	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.EXAMPLE
	Get-OsQueryIPAddress

	Retrieves all IP address records from the osquery database.

	.EXAMPLE
	Get-OsQueryIPAddress -Limit 25

	Retrieves up to 25 IP address records from the osquery database.

	#>

	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][ValidateRange(0,2147483647)][int]$Limit = 0,
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)

	$tablename = "interface_addresses"

	if ($Limit -gt 0) {
		$query = "SELECT * FROM $tablename LIMIT $Limit;"
	} else {
		$query = "SELECT * FROM $tablename;"
	}
	Write-Verbose "query: $query"
	$invokeParams = @{ Query = $query }
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec @invokeParams | Select-Object -Property *, @{Name = "tablename"; Expression = { $tablename }}
}