# DR Activation Sequence
1. Lower TTL on Tier-1 DNS records to 300 seconds permanently in steady state.
2. When HQ fails, Branch FortiGates detect HQ BGP hold-timer expiration within 30 seconds and steer traffic to Azure DR (`10.30.0.0/16`).
3. Boot Tier-1 VMs in Azure Recovery Vault, run `Update-InternalDNSForDRCutover.ps1`, and validate branch ERP access.
