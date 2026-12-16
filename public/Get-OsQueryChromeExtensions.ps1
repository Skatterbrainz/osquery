function Get-OsQueryChromeExtensions {
    <#
    .SYNOPSIS
    Retrieves information about installed Chrome extensions on the system.

    .DESCRIPTION
    This function queries the chrome_extensions table using osquery to return details about all installed Chrome extensions.

    .PARAMETER TimeoutSec
    Maximum execution time per osqueryi process in seconds. Defaults to 30.
    .PARAMETER Limit
    Maximum rows per query. Zero adds no row limit.
    .EXAMPLE
    Get-OsQueryChromeExtensions
    #>
    [CmdletBinding()]
    param (
        [ValidateRange(0,2147483647)][int]$Limit = 0,
        [ValidateRange(1,2147483)][int]$TimeoutSec = 30
    )

    $query = "SELECT * FROM chrome_extensions;"
    Write-Verbose "Executing query: $query"
    Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit -Query $query
}