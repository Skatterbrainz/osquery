function Get-OsQueryDockerContainers {
	<#
	.SYNOPSIS
		Retrieves Docker container information from osquery.
	.DESCRIPTION
		Queries the 'docker_containers' table and optionally 'docker_images'.
		Requires the Docker daemon to be running and osquery to have access to the Docker socket.
	.PARAMETER IncludeImages
		If specified, also queries 'docker_images' and returns both containers and images.
	.PARAMETER Limit
		Maximum number of records to return per table. Default is 0 (all).
	.PARAMETER ComputerName
		Remote computer to query. If not provided, queries locally.
	.PARAMETER TimeoutSec
	Maximum execution time per osqueryi process in seconds. Defaults to 30.
	.EXAMPLE
		Get-OsQueryDockerContainers

		Returns all Docker containers.
	.EXAMPLE
		Get-OsQueryDockerContainers -IncludeImages

		Returns Docker containers and images.
	#>
	[CmdletBinding()]
	param (
		[parameter(Mandatory=$false)][switch]$IncludeImages,
		[parameter(Mandatory=$false)][ValidateRange(0,2147483647)][int]$Limit = 0,
		[parameter(Mandatory=$false)][string]$ComputerName,
		[ValidateRange(1,2147483)][int]$TimeoutSec = 30
	)
	$invokeParams = @{}
	if (![string]::IsNullOrEmpty($ComputerName)) { $invokeParams.ComputerName = $ComputerName }

	$containerTable = 'docker_containers'
	$containerQuery = if ($Limit -gt 0) { "SELECT * FROM $containerTable LIMIT $Limit;" } else { "SELECT * FROM $containerTable;" }
	Write-Verbose "query: $containerQuery"
	$results = Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Query $containerQuery @invokeParams |
		Select-Object -Property *, @{Name = 'tablename'; Expression = { $containerTable }}

	if ($IncludeImages.IsPresent) {
		$imageTable = 'docker_images'
		$imageQuery = if ($Limit -gt 0) { "SELECT * FROM $imageTable LIMIT $Limit;" } else { "SELECT * FROM $imageTable;" }
		Write-Verbose "query: $imageQuery"
		$images = Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Query $imageQuery @invokeParams |
			Select-Object -Property *, @{Name = 'tablename'; Expression = { $imageTable }}
		$results = @($results) + @($images)
	}

	$results
}
