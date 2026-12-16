function Get-OsQueryFirefoxAddOns {
    <#
    .SYNOPSIS
    Retrieves information about installed Firefox add-ons on the system.

    .DESCRIPTION
    This function queries the firefox_addons table using osquery to return details about all installed Firefox add-ons.

    .PARAMETER TimeoutSec
    Maximum execution time per osqueryi process in seconds. Defaults to 30.
    .PARAMETER Limit
    Maximum rows per query. Zero adds no row limit.
    .EXAMPLE
    Get-OsQueryFirefoxAddOns
    #>
    [CmdletBinding()]
    param (
        [ValidateRange(0,2147483647)][int]$Limit = 0,
        [ValidateRange(1,2147483)][int]$TimeoutSec = 30
    )

    $query = "SELECT * FROM firefox_addons;"
    Write-Verbose "Executing query: $query"
    Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit -Query $query
}