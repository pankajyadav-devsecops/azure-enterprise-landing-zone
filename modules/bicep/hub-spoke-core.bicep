targetScope = 'subscription'

@allowed([
  'dev'
  'uat'
  'prod'
])
param environment string

param location string = deployment().location
param hubAddressPrefix string = '10.0.0.0/16'
param firewallSubnetPrefix string = '10.0.1.0/26'
param bastionSubnetPrefix string = '10.0.2.0/26'

var rgName = 'rg-hub-bicep-${environment}'
var vnetName = 'vnet-hub-bicep-${environment}'

resource hubRg 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: rgName
  location: location
  tags: {
    Environment: environment
    ManagedBy: 'Bicep'
    Architecture: 'Enterprise-Landing-Zone'
  }
}

module hubNetwork 'br/public:avm/res/network/virtual-network:0.1.8' = {
  name: 'deploy-${vnetName}'
  scope: hubRg
  params: {
    name: vnetName
    location: location
    addressPrefixes: [
      hubAddressPrefix
    ]
    subnets: [
      {
        name: 'AzureFirewallSubnet'
        addressPrefix: firewallSubnetPrefix
      }
      {
        name: 'AzureBastionSubnet'
        addressPrefix: bastionSubnetPrefix
      }
    ]
  }
}

output hubResourceGroup string = hubRg.name
output hubVnetId string = hubNetwork.outputs.resourceId
