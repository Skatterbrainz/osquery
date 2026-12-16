function Get-OsQuerySchema {
	<#
	.SYNOPSIS
		Retrieves the osquery schema information.
	.DESCRIPTION
		This function retrieves the osquery schema information by calling the Get-OsQuerySchema function from the osquery module.
	.PARAMETER Type
		The type of schema to retrieve. Valid values are 'config', 'config_parser', 'database', 'distributed', 'enroll', 'event_publisher', 'event_subscriber', '
		'logger', 'numeric_monitoring', 'sql', and 'table'. Default is 'table'.
	.PARAMETER ComputerName
		The name of the remote computer to execute the query on. If not provided, the query
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.PARAMETER Limit
	Maximum rows per query. Zero adds no row limit.
	.EXAMPLE
		Get-OsQuerySchema
		
		Retrieves the osquery table schema information.
	.EXAMPLE
		Get-OsQuerySchema -Type 'table' -ComputerName 'RemotePC'
		
		Retrieves the osquery table schema information from the remote computer named RemotePC.
	.NOTES
	#>
	param (
		[parameter(Mandatory=$false)]
		[ValidateSet('config','config_parser','database','distributed','enroll','event_publisher','event_subscriber','logger','numeric_monitoring','sql','table')]
		[string]$Type = 'table',
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(0,2147483647)][int]$Limit = 0,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	$query = "SELECT name FROM osquery_registry WHERE registry='$Type';"
	Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit -Query $query -ComputerName $ComputerName
}
