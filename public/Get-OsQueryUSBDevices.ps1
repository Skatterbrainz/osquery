function Get-OsQueryUSBDevices {
    <#
    .SYNOPSIS
    Retrieves information about USB devices on the system.

    .DESCRIPTION
    This function queries the usb_devices table using osquery to return details about all connected USB devices.

    .PARAMETER TimeoutSec
    Maximum execution time per osqueryi process in seconds. Defaults to 30.
    .PARAMETER Limit
    Maximum rows per query. Zero adds no row limit.
    .EXAMPLE
    Get-OsQueryUSBDevices
    #>
    [CmdletBinding()]
    param (
        [ValidateRange(0,2147483647)][int]$Limit = 0,
        [ValidateRange(1,2147483)][int]$TimeoutSec = 30
    )
    $query = "SELECT * FROM usb_devices;"
    Write-Verbose "Executing query: $query"
    Invoke-OsQueryTableQuery -TimeoutSec $TimeoutSec -Limit $Limit -Query $query
}