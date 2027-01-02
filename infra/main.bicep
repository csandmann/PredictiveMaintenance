// All Azure resources of the pipeline, deployed by GitHub Actions (ADR-0004)

@description('Region of all resources')
param location string = resourceGroup().location

// Storage account names must be unique across all of Azure
var storageAccountName = 'stpm${uniqueString(resourceGroup().id)}'

// Log: results and errors of all classifier runs (ADR-0013)
resource logs 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'log-predictive-maintenance'
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
    // Protects the budget: stop collecting after 0.5 GB per day
    workspaceCapping: {
      dailyQuotaGb: json('0.5')
    }
  }
}

// Measurement storage: raw measurements as JSON files (ADR-0014)
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    allowBlobPublicAccess: false
    // No account keys, only identities may log in (ADR-0010)
    allowSharedKeyAccess: false
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storageAccount
  name: 'default'
}

resource measurements 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: 'measurements'
}
