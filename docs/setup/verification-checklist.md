# End-to-End Verification Checklist

Work through these steps in order after completing all setup tasks (Tasks 1–7).

---

## Phase 1: Azure Infrastructure

- [ ] Run `bash infra/setup.sh` — confirm all 7 resources created successfully
- [ ] Note the Playwright MCP server URL printed at the end:
      `https://<hostname>.azurecontainerapps.io/mcp`
- [ ] Push LinkedIn session cookie to Key Vault:
      `az keyvault secret set --vault-name kv-leadscan --name linkedin-session-cookie --value <li_at value>`
- [ ] Push Twitter session cookie to Key Vault:
      `az keyvault secret set --vault-name kv-leadscan --name twitter-session-cookie --value <auth_token value>`
- [ ] Assign managed identity to the Container App and grant Key Vault Secrets User role
- [ ] Link Key Vault secrets to Container App secret refs
- [ ] Build and push the Docker image to ACR:
      ```bash
      cd playwright-mcp-server
      docker build -t pwrleadscan.azurecr.io/playwright-mcp:latest .
      az acr login --name pwrleadscan
      docker push pwrleadscan.azurecr.io/playwright-mcp:latest
      ```
- [ ] Update the Container App with the pushed image:
      ```bash
      az containerapp update \
        --name playwright-mcp \
        --resource-group rg-powercret-leadscan \
        --image pwrleadscan.azurecr.io/playwright-mcp:latest
      ```
- [ ] Confirm Container App is running:
      `az containerapp show --name playwright-mcp --resource-group rg-powercret-leadscan --query "properties.runningStatus"`
      Expected: `"Running"`

---

## Phase 2: MCP Server Reachability

- [ ] Verify the MCP server responds:
      `curl -I https://<hostname>.azurecontainerapps.io/mcp`
      Expected: HTTP 200 or SSE headers (not 502/503)
- [ ] Check Container App logs for startup messages:
      ```bash
      az containerapp logs show \
        --name playwright-mcp \
        --resource-group rg-powercret-leadscan \
        --follow
      ```
      Expected lines:
      ```
      [startup] Storage state written to /app/state.json
      [startup] Starting @playwright/mcp server on port 3000...
      Playwright MCP Server listening on http://0.0.0.0:3000
      ```

---

## Phase 3: Dataverse Tables

- [ ] Open [make.powerapps.com](https://make.powerapps.com) → Tables
- [ ] Confirm `pwr_lead` table exists with all columns from `docs/setup/dataverse-tables.md`
- [ ] Confirm `pwr_scan_run` table exists with all columns
- [ ] Note your Dataverse environment URL (Settings → Session details)

---

## Phase 4: Copilot Studio Agent

- [ ] Open [copilotstudio.microsoft.com](https://copilotstudio.microsoft.com)
- [ ] Confirm `Powercret Lead Scanner` agent exists
- [ ] Confirm agent instructions match `copilot-studio/agent.yaml` instructions block
- [ ] Confirm Playwright MCP action is configured with the real Container App URL from Phase 1
- [ ] Confirm Dataverse actions are connected (List rows pwr_lead, Create row pwr_lead, Create row pwr_scan_run)
- [ ] Confirm Teams action is connected to the correct channel
- [ ] Confirm `Scan All Platforms` topic exists with all nodes built
- [ ] Agent is published (Settings → Publish)

---

## Phase 5: Manual Scan Test

- [ ] In Copilot Studio → Test panel, type: `start scan`
- [ ] Confirm in the activity log:
  - `browser_navigate` tool called (Playwright MCP working)
  - `browser_snapshot` tool called
  - Dataverse `CreateRow` action called at least once
  - Teams `PostMessage` action called (if any Hot/Warm leads found)
- [ ] Open [make.powerapps.com](https://make.powerapps.com) → pwr_lead table
  - Confirm at least one row exists with `pwr_intent` = Hot or Warm
- [ ] Open pwr_scan_run table — confirm one row exists for this run
- [ ] Check Teams channel — confirm Adaptive Card appeared (if leads found)

---

## Phase 6: Power Automate Flow

- [ ] Open [make.powerautomate.com](https://make.powerautomate.com) → My flows
- [ ] Confirm `Lead Scanner — Hourly Trigger` flow exists and is **On**
- [ ] Run the flow manually (Run → Run flow)
- [ ] Confirm the flow run succeeds (green tick in Run history)
- [ ] Confirm a new pwr_scan_run record was created in Dataverse
- [ ] Wait for the next hourly trigger (or check again after 1 hour)

---

## Phase 7: Azure DevOps Pipeline

- [ ] In Azure DevOps → Pipelines, confirm the pipeline is linked to this repo
- [ ] Create the `lead-scanner-vars` Library variable group with:
  - `ACR_NAME` = `pwrleadscan`
  - `ACR_SERVICE_CONNECTION` = your Docker registry service connection name
  - `AZURE_ARM_CONNECTION` = your ARM service connection name
  - `RG_NAME` = `rg-powercret-leadscan`
  - `APP_NAME` = `playwright-mcp`
- [ ] Make a trivial change to any file in `playwright-mcp-server/` and push to `main`
- [ ] Confirm pipeline triggers automatically
- [ ] Confirm Build stage succeeds (image pushed to ACR)
- [ ] Confirm Deploy stage succeeds (Container App updated)

---

## Post-Verification Notes

- Session cookies expire ~30 days. Set a recurring calendar reminder to refresh:
  `az keyvault secret set --vault-name kv-leadscan --name linkedin-session-cookie --value <new-value>`
  `az keyvault secret set --vault-name kv-leadscan --name twitter-session-cookie --value <new-value>`
  Then restart the Container App replica.

- If a platform fails consistently, check the pwr_scan_run.pwr_errors column in Dataverse for details.

- Monitor Container App logs via Log Analytics for unexpected crashes or CAPTCHA blocks.
