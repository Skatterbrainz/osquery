function Get-OsQueryMounts {
    <#
    .SYNOPSIS
    Retrieves information about mounted filesystems on the system.

    .DESCRIPTION
    This function queries the mounts table using osquery to return details about all mounted filesystems.

    .PARAMETER TimeoutSec
    Maximum execution time per osqueryi process in seconds. Defaults to 30.
    .PARAMETER Limit
    Maximum rows per query. Zero adds no row limit.
    .EXAMPLE
    Get-OsQueryMounts

    Returns information about all mounted filesystems on the system.
    #>
    [CmdletBinding()]
    param (
        [ValidateRange(0,2147483647)][int]$Limit = 0,
        [ValidateRange(1,2147483)][int]$TimeoutSec = 30
    )

    $query = "SELECT * FROM mounts;"
    Write-Verbose "Executing query: $query"
    Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit -Query $query
}