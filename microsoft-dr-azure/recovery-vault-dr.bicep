param location string = resourceGroup().location
param vaultName string = 'rsv-ent-dr-prod'

resource drVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-ent-dr-failover'
  location: location
  properties: {
    addressSpace: { addressPrefixes: ['10.30.0.0/16'] }
    subnets: [
      { name: 'snet-dr-tier0-ad', properties: { addressPrefix: '10.30.1.0/24' } }
      { name: 'snet-dr-tier1-erp', properties: { addressPrefix: '10.30.2.0/24' } }
      { name: 'snet-dr-isolated-drill', properties: { addressPrefix: '10.30.99.0/24' } }
    ]
  }
}

resource rsv 'Microsoft.RecoveryServices/vaults@2024-01-01' = {
  name: vaultName
  location: location
  sku: { name: 'RS0', tier: 'Standard' }
  properties: {
    securitySettings: {
      softDeleteSettings: { softDeleteState: 'Enabled', softDeleteRetentionPeriodInDays: 14 }
    }
  }
}
