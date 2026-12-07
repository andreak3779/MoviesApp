#!/usr/bin/env bash
# Deploy the Web API and MVC app to Azure Container Apps.
# Usage: ./infra/azure/deploy.sh <resource-group> <your-public-ip> [image-tag]
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <resource-group> <your-public-ip> [image-tag]" >&2
  exit 2
fi
here=$(cd "$(dirname "$0")" && pwd)
group=$1
ip=$2
tag=${3:-sha-$(git -C "$here" rev-parse --short=12 HEAD)}

if ! [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "'$ip' is not an IPv4 address" >&2
  exit 2
fi

az group show --name "$group" --output none

if [ "$(az provider show --namespace Microsoft.App --query registrationState --output tsv)" != "Registered" ]; then
  echo "Registering Microsoft.App. This can take a few minutes."
  az provider register --namespace Microsoft.App --wait
fi

echo "Deploying images tagged $tag to $group"
url=$(az deployment group create \
  --resource-group "$group" \
  --template-file "$here/main.bicep" \
  --parameters imageTag="$tag" allowedIp="$ip" jwtSecretKey="$(openssl rand -base64 48)" \
  --query properties.outputs.webUrl.value --output tsv)

echo
echo "Web app: $url (open it from $ip)"
az containerapp list --resource-group "$group" --query "[].{name:name, state:properties.provisioningState}" --output table
