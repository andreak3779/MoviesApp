// MoviesApp Web API and MVC app on Azure Container Apps.
// The API has internal ingress only. The MVC app is public but limited to one IP address.

@description('Image tag published by the Release Images workflow, for example sha-0123456789ab')
param imageTag string

@description('Your public IPv4 address. Only this address can open the web app.')
param allowedIp string

@description('JWT signing key for the API')
@secure()
@minLength(32)
param jwtSecretKey string

param imageOwner string = 'andreak3779'
param location string = resourceGroup().location

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: 'moviesapp-env'
  location: location
  properties: {
    workloadProfiles: [
      { name: 'Consumption', workloadProfileType: 'Consumption' }
    ]
  }
}

resource api 'Microsoft.App/containerApps@2024-03-01' = {
  name: 'web-api'
  location: location
  properties: {
    managedEnvironmentId: environment.id
    workloadProfileName: 'Consumption'
    configuration: {
      ingress: { external: false, targetPort: 8080 }
      secrets: [
        { name: 'jwt-secret', value: jwtSecretKey }
      ]
    }
    template: {
      containers: [
        {
          name: 'web-api'
          image: 'ghcr.io/${imageOwner}/moviesapp-web-api:${imageTag}'
          resources: { cpu: json('0.25'), memory: '0.5Gi' }
          env: [
            { name: 'ASPNETCORE_ENVIRONMENT', value: 'Production' }
            { name: 'JwtSettings__SecretKey', secretRef: 'jwt-secret' }
          ]
          probes: [
            { type: 'Liveness', httpGet: { path: '/health', port: 8080 }, initialDelaySeconds: 20, periodSeconds: 30 }
          ]
        }
      ]
      // SQLite lives inside the container, so run exactly one replica.
      scale: { minReplicas: 1, maxReplicas: 1 }
    }
  }
}

resource web 'Microsoft.App/containerApps@2024-03-01' = {
  name: 'mvc-web'
  location: location
  properties: {
    managedEnvironmentId: environment.id
    workloadProfileName: 'Consumption'
    configuration: {
      ingress: {
        external: true
        targetPort: 8080
        ipSecurityRestrictions: [
          { name: 'only-me', ipAddressRange: '${allowedIp}/32', action: 'Allow' }
        ]
      }
    }
    template: {
      containers: [
        {
          name: 'mvc-web'
          image: 'ghcr.io/${imageOwner}/moviesapp-mvc-web:${imageTag}'
          resources: { cpu: json('0.25'), memory: '0.5Gi' }
          env: [
            { name: 'ASPNETCORE_ENVIRONMENT', value: 'Production' }
            { name: 'MoviesApi__BaseUrl', value: 'https://${api.properties.configuration.ingress.fqdn}/api/v1' }
          ]
          probes: [
            { type: 'Liveness', httpGet: { path: '/health', port: 8080 }, initialDelaySeconds: 20, periodSeconds: 30 }
          ]
        }
      ]
      // Sessions are held in memory, so run exactly one replica.
      scale: { minReplicas: 1, maxReplicas: 1 }
    }
  }
}

output webUrl string = 'https://${web.properties.configuration.ingress.fqdn}'
