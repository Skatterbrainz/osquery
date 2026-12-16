function Get-OsQueryUptime {
    <#
    .SYNOPSIS
        Retrieves system uptime from osquery.
    .DESCRIPTION
        Queries the uptime table to get the current system uptime.
    .PARAMETER TimeoutSec
    Maximum execution time per osqueryi process in seconds. Defaults to 30.
    .EXAMPLE
        Get-OsQueryUptime

        Returns the current system uptime in Days, Hours, Minutes, Seconds and Total_Seconds.
    #>
    [CmdletBinding()]
    param (
        [ValidateRange(1,2147483)][int]$TimeoutSec = 30
    )
    $query = "SELECT * FROM uptime;"
    Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Query $query
}