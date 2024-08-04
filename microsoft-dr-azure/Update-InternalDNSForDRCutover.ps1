<#
.SYNOPSIS
    Swaps internal AD-integrated DNS A-records for Tier-1 ERP/App endpoints to DR IPs during failover.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)][string]$DnsServer,
    [Parameter(Mandatory = $true)][string]$ZoneName,
    [hashtable]$RecordMap = @{ 'erp' = '10.30.2.20'; 'portal' = '10.30.2.21' }
)

foreach ($hostName in $RecordMap.Keys) {
    $newIp = $RecordMap[$hostName]
    if ($PSCmdlet.ShouldProcess("$hostName.$ZoneName", "Update A-record to DR IP $newIp (TTL 5m)")) {
        Remove-DnsServerResourceRecord -ComputerName $DnsServer -ZoneName $ZoneName -Name $hostName -RRType A -Force -ErrorAction SilentlyContinue
        Add-DnsServerResourceRecordA -ComputerName $DnsServer -ZoneName $ZoneName -Name $hostName -IPv4Address $newIp -TimeToLive (New-TimeSpan -Minutes 5)
        Write-Output "[DR-DNS] $hostName.$ZoneName -> $newIp"
    }
}
