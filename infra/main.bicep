// All Azure resources of the pipeline, deployed by GitHub Actions (ADR-0004)

@description('Region of all resources')
param location string = resourceGroup().location

@description('Version of the classifier image. Empty: do not create or change the classifier')
param classifierImageTag string = ''

// These names must be unique across all of Azure
var storageAccountName = 'stpm${uniqueString(resourceGroup().id)}'
var iotHubName = 'iot-pm-${uniqueString(resourceGroup().id)}'
var registryName = 'crpm${uniqueString(resourceGroup().id)}'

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

// Image registry: classifier images with code and model (ADR-0016)
resource registry 'Microsoft.ContainerRegistry/registries@2023-07-01' = {
  name: registryName
  location: location
  sku: {
    name: 'Basic'
  }
  properties: {
    // No shared password, only identities may log in (ADR-0010)
    adminUserEnabled: false
  }
}

// The identity of the classifier and its permissions: only reading, nothing else
resource classifierIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-classifier'
  location: location
}

var acrPullRoleId = '7f951dda-4ed3-4680-a7ca-43fe172d538d'
var blobDataReaderRoleId = '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1'
var iotHubDataReaderRoleId = 'b447c946-2db7-41ec-983d-d8bf3b1c77e3'

resource classifierPullsImage 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: registry
  name: guid(registry.id, classifierIdentity.id, acrPullRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', acrPullRoleId)
    principalId: classifierIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource classifierReadsMeasurements 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: storageAccount
  name: guid(storageAccount.id, classifierIdentity.id, blobDataReaderRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', blobDataReaderRoleId)
    principalId: classifierIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource classifierReadsDevices 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: iotHub
  name: guid(iotHub.id, classifierIdentity.id, iotHubDataReaderRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', iotHubDataReaderRoleId)
    principalId: classifierIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Runtime environment of the classifier (ADR-0008)
resource containerEnvironment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: 'cae-predictive-maintenance'
  location: location
  properties: {
    appLogsConfiguration: {
      destination: 'azure-monitor'
    }
    workloadProfiles: [
      {
        // Pay only while a job is running
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
  }
}

resource containerLogs 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: containerEnvironment
  name: 'send-to-log'
  properties: {
    workspaceId: logs.id
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
  }
}

// Classifier: starts every hour, evaluates all devices and stops (ADR-0007, ADR-0017)
resource classifier 'Microsoft.App/jobs@2024-03-01' = if (!empty(classifierImageTag)) {
  name: 'job-classifier'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${classifierIdentity.id}': {}
    }
  }
  properties: {
    environmentId: containerEnvironment.id
    workloadProfileName: 'Consumption'
    configuration: {
      triggerType: 'Schedule'
      scheduleTriggerConfig: {
        cronExpression: '0 * * * *'
        parallelism: 1
        replicaCompletionCount: 1
      }
      // Stop after 10 minutes at the latest, try once more after an error
      replicaTimeout: 600
      replicaRetryLimit: 1
      registries: [
        {
          server: registry.properties.loginServer
          identity: classifierIdentity.id
        }
      ]
    }
    template: {
      containers: [
        {
          name: 'classifier'
          image: '${registry.properties.loginServer}/classifier:${classifierImageTag}'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: [
            {
              // Tells the Azure SDK which managed identity to use
              name: 'AZURE_CLIENT_ID'
              value: classifierIdentity.properties.clientId
            }
            {
              // Written into every result, see reporter.py
              name: 'CLASSIFIER_VERSION'
              value: classifierImageTag
            }
            {
              name: 'IOT_HUB_HOSTNAME'
              value: iotHub.properties.hostName
            }
            {
              name: 'STORAGE_URL'
              value: 'https://${storageAccount.name}.blob.${environment().suffixes.storage}'
            }
            {
              name: 'DEVICE_MODEL'
              value: 'metro-compressor'
            }
            {
              name: 'LOOKBACK_HOURS'
              value: '2'
            }
          ]
        }
      ]
    }
  }
  dependsOn: [
    classifierPullsImage
    classifierReadsMeasurements
    classifierReadsDevices
  ]
}

output registryName string = registry.name
