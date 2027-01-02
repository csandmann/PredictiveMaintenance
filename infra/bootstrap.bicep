// Setup that is deployed by hand: allows GitHub Actions to deploy into this
// resource group without a stored password (ADR-0010). GitHub Actions cannot
// change its own permissions, so changes to this file must be deployed by hand too.

@description('Region of the identity')
param location string = resourceGroup().location

@description('Who may log in: GitHub owner and repository, each with its numeric id')
param githubRepository string = 'csandmann@4628183/PredictiveMaintenance@1515007180'

@description('Only workflow runs on this branch may log in')
param branch string = 'main'

// The identity GitHub Actions uses in Azure
resource githubIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-github-actions'
  location: location
}

// Trust: Azure accepts tokens issued by GitHub for exactly this repository and branch
resource githubTrust 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2023-01-31' = {
  parent: githubIdentity
  name: 'github-${branch}'
  properties: {
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:${githubRepository}:ref:refs/heads/${branch}'
    audiences: ['api://AzureADTokenExchange']
  }
}

// Permission: create and change resources, but only in this resource group
var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

resource githubContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, githubIdentity.id, contributorRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', contributorRoleId)
    principalId: githubIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Permission: assign roles, but only the ones the pipeline needs. Without this
// limit, GitHub Actions could make itself the owner of the resource group.
var roleAdministratorId = 'f58310d9-a9f6-439a-9e8d-f62e7b41a168'
var assignableRoleIds = join([
  'ba92f5b4-2d11-453d-a403-e96b0029c9fe' // Storage Blob Data Contributor: IoT Hub writes measurements
  '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1' // Storage Blob Data Reader: classifier reads measurements
  'b447c946-2db7-41ec-983d-d8bf3b1c77e3' // IoT Hub Data Reader: classifier reads the device tags
  '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull: classifier job pulls its image
], ', ')
var onlyAssignableRoles = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${assignableRoleIds}})) AND ((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/delete\'})) OR (@Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${assignableRoleIds}}))'

resource githubRoleAdministrator 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, githubIdentity.id, roleAdministratorId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roleAdministratorId)
    principalId: githubIdentity.properties.principalId
    principalType: 'ServicePrincipal'
    condition: onlyAssignableRoles
    conditionVersion: '2.0'
  }
}

// Permissions of the developer (whoever deploys this file). Even the owner of a
// subscription has no access to the data itself without these roles.
var developerRoleIds = [
  '4fc6c259-987e-4a07-842e-c321cc9d413f' // IoT Hub Data Contributor: register devices and set their tags
  '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1' // Storage Blob Data Reader: look at the measurements
]

resource developerRoles 'Microsoft.Authorization/roleAssignments@2022-04-01' = [
  for roleId in developerRoleIds: {
    name: guid(resourceGroup().id, deployer().objectId, roleId)
    properties: {
      roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roleId)
      principalId: deployer().objectId
      principalType: 'User'
    }
  }
]

// Values for the GitHub secrets
output AZURE_CLIENT_ID string = githubIdentity.properties.clientId
output AZURE_TENANT_ID string = subscription().tenantId
output AZURE_SUBSCRIPTION_ID string = subscription().subscriptionId
