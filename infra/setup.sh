#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Powercret Lead Scanner — Azure Infrastructure Setup
# Run this script ONCE to provision all Azure resources.
# Prerequisites: Azure CLI logged in (az login), subscription set.
# ---------------------------------------------------------------------------

RG="rg-powercret-leadscan"
LOCATION="australiaeast"
ACR_NAME="pwrleadscan"
ACA_ENV="aca-env-leadscan"
APP_NAME="playwright-mcp"
KV_NAME="kv-leadscan"
LOG_WS_NAME="log-leadscan"

echo "=== Powercret Lead Scanner: Azure Infrastructure Setup ==="
echo ""
echo "Active Azure subscription:"
az account show --query "{Name:name, ID:id}" --output table
echo ""
read -r -p "Continue provisioning to this subscription? (y/N) " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
  echo "Aborted."
  exit 0
fi
echo ""

echo "[1/7] Creating resource group: $RG in $LOCATION..."
az group create --name "$RG" --location "$LOCATION" --output none
echo "      Done."

echo "[2/7] Creating Azure Container Registry: $ACR_NAME..."
az acr create \
  --name "$ACR_NAME" \
  --resource-group "$RG" \
  --sku Basic \
  --output none
echo "      Done."

echo "[3/7] Creating Key Vault: $KV_NAME..."
az keyvault create \
  --name "$KV_NAME" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --output none
echo "      Done."

echo "[4/7] Creating Log Analytics workspace..."
az monitor log-analytics workspace create \
  --workspace-name "$LOG_WS_NAME" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --output none

LOG_WS_ID=$(az monitor log-analytics workspace show \
  --workspace-name "$LOG_WS_NAME" \
  --resource-group "$RG" \
  --query customerId -o tsv)

LOG_WS_KEY=$(az monitor log-analytics workspace get-shared-keys \
  --workspace-name "$LOG_WS_NAME" \
  --resource-group "$RG" \
  --query primarySharedKey -o tsv)
echo "      Done."

echo "[5/7] Creating Container Apps Environment: $ACA_ENV..."
az containerapp env create \
  --name "$ACA_ENV" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --logs-workspace-id "$LOG_WS_ID" \
  --logs-workspace-key "$LOG_WS_KEY" \
  --output none
echo "      Done."

# NOTE: The Container App is created with secretref: env vars, but the Key Vault
# secrets do not exist yet. The app will fail to start until you:
#   1. Assign a managed identity to the Container App
#   2. Grant the identity Key Vault Secrets User role
#   3. Add the secrets to Key Vault (see next-steps output below)
# The Container App creation itself will succeed — Azure does not validate secret refs at create time.
echo "[6/7] Creating Playwright MCP Container App: $APP_NAME..."
az containerapp create \
  --name "$APP_NAME" \
  --resource-group "$RG" \
  --environment "$ACA_ENV" \
  --image "${ACR_NAME}.azurecr.io/playwright-mcp:latest" \
  --registry-server "${ACR_NAME}.azurecr.io" \
  --target-port 3000 \
  --ingress external \
  --min-replicas 1 \
  --max-replicas 1 \
  --cpu 2.0 \
  --memory 4Gi \
  --env-vars \
    "LINKEDIN_SESSION_COOKIE=secretref:linkedin-session-cookie" \
    "TWITTER_SESSION_COOKIE=secretref:twitter-session-cookie" \
  --output none
echo "      Done."

echo "[7/7] Retrieving Container App hostname..."
HOSTNAME=$(az containerapp show \
  --name "$APP_NAME" \
  --resource-group "$RG" \
  --query "properties.configuration.ingress.fqdn" -o tsv)

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Playwright MCP server URL (use this in Copilot Studio agent MCP action):"
echo "  https://${HOSTNAME}/mcp"
echo ""
echo "Next steps:"
echo "  1. Push session cookie secrets to Key Vault:"
echo "     az keyvault secret set --vault-name $KV_NAME --name linkedin-session-cookie --value <your-li_at-value>"
echo "     az keyvault secret set --vault-name $KV_NAME --name twitter-session-cookie --value <your-auth_token-value>"
echo ""
echo "  2. Link Key Vault to Container App (assign managed identity + secret refs)"
echo ""
echo "  3. Use managed identity for ACR pull instead of admin credentials:"
echo "     az acr update --name $ACR_NAME --admin-enabled false"
echo "     az role assignment create --assignee <container-app-managed-identity-principal-id> \\"
echo "       --role AcrPull --scope \$(az acr show --name $ACR_NAME --query id -o tsv)"
echo ""
echo "  4. Build and push the Docker image:"
echo "     cd playwright-mcp-server"
echo "     docker build -t ${ACR_NAME}.azurecr.io/playwright-mcp:latest ."
echo "     az acr login --name $ACR_NAME"
echo "     docker push ${ACR_NAME}.azurecr.io/playwright-mcp:latest"
echo ""
echo "  5. Update the MCP server URL in copilot-studio/agent.yaml and in Copilot Studio UI"
echo "     URL: https://${HOSTNAME}/mcp"
