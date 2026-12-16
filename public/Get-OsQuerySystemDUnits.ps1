function Get-OsQuerySystemDUnits {
    <#
    .SYNOPSIS
    Retrieves information about systemd units on the system.

    .DESCRIPTION
    This function queries the systemd_units table using osquery to return details about all systemd units.

    .PARAMETER TimeoutSec
    Maximum execution time per osqueryi process in seconds. Defaults to 30.
    .PARAMETER Limit
    Maximum rows per query. Zero adds no row limit.
    .EXAMPLE
    Get-OsQuerySystemDUnits
    #>
    [CmdletBinding()]
    param (
        [ValidateRange(0,2147483647)][int]$Limit = 0,
        [ValidateRange(1,2147483)][int]$TimeoutSec = 30
    )

    $query = "SELECT * FROM systemd_units;"
    Write-Verbose "Executing query: $query"
    Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit -Query $query
}