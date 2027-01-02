// All Azure resources of the pipeline, deployed by GitHub Actions (ADR-0004)

@description('Region of all resources')
param location string = resourceGroup().location

// These names must be unique across all of Azure
var storageAccountName = 'stpm${uniqueString(resourceGroup().id)}'
var iotHubName = 'iot-pm-${uniqueString(resourceGroup().id)}'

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

// The identity the IoT Hub uses to write into the storage account
resource iotHubIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-iot-hub'
  location: location
}

var blobDataContributorRoleId = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'

resource iotHubWritesMeasurements 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: storageAccount
  name: guid(storageAccount.id, iotHubIdentity.id, blobDataContributorRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', blobDataContributorRoleId)
    principalId: iotHubIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Device gateway: receives the measurements and stores them (ADR-0006, ADR-0014)
resource iotHub 'Microsoft.Devices/IotHubs@2023-06-30' = {
  name: iotHubName
  location: location
  sku: {
    // Free tier: one per subscription, 8000 messages per day
    name: 'F1'
    capacity: 1
  }
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${iotHubIdentity.id}': {}
    }
  }
  properties: {
    minTlsVersion: '1.2'
    // No hub-wide keys. Each device still has its own key (ADR-0010)
    disableLocalAuth: true
    eventHubEndpoints: {
      events: {
        retentionTimeInDays: 1
        partitionCount: 2
      }
    }
    routing: {
      endpoints: {
        storageContainers: [
          {
            name: 'measurement-storage'
            authenticationType: 'identityBased'
            identity: {
              userAssignedIdentity: iotHubIdentity.id
            }
            endpointUri: 'https://${storageAccount.name}.blob.${environment().suffixes.storage}'
            containerName: measurements.name
            encoding: 'JSON'
            fileNameFormat: '{iothub}/{partition}/{YYYY}/{MM}/{DD}/{HH}/{mm}'
            // Write a file every 60 seconds or every 10 MB (the minimum of both)
            batchFrequencyInSeconds: 60
            maxChunkSizeInBytes: 10485760
          }
        ]
      }
      routes: [
        {
          name: 'measurements-to-storage'
          source: 'DeviceMessages'
          condition: 'true'
          endpointNames: ['measurement-storage']
          isEnabled: true
        }
      ]
    }
  }
  // The identity needs its permission before the IoT Hub checks the endpoint
  dependsOn: [iotHubWritesMeasurements]
}

output iotHubName string = iotHub.name
