// One-time setup, deployed by hand: allows GitHub Actions to deploy into this
// resource group without a stored password (ADR-0010).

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

// Values for the GitHub secrets
output AZURE_CLIENT_ID string = githubIdentity.properties.clientId
output AZURE_TENANT_ID string = subscription().tenantId
output AZURE_SUBSCRIPTION_ID string = subscription().subscriptionId
