<#
.SYNOPSIS
    Audits Hyper-V Replica status and confirms DR Domain Controller replication health.
#>
[CmdletBinding()]
param([string]$OutputJson = "./reports/dr-health.json")

$replicas = @()
if (Get-Command Get-VMReplication -ErrorAction SilentlyContinue) {
    $replicas = Get-VMReplication | Select-Object VMName, State, Health, PrimaryServer, ReplicaServer, LastReplicationTime
}
$repFailures = @()
if (Get-Command Get-ADReplicationFailure -ErrorAction SilentlyContinue) {
    $repFailures = Get-ADReplicationFailure -Scope Forest
}

$out = [PSCustomObject]@{
    CheckedUtc          = (Get-Date).ToUniversalTime().ToString('o')
    HyperVReplicas      = $replicas
    ADReplicationErrors = @($repFailures).Count
}
$dir = Split-Path -Path $OutputJson -Parent
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$out | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Output "DR health check written to $OutputJson"
