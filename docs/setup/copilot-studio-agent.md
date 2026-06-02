# Copilot Studio Agent Setup Guide

The `copilot-studio/agent.yaml` file is a **configuration reference**. The agent must be created manually in [copilotstudio.microsoft.com](https://copilotstudio.microsoft.com).

## Steps

### 1. Create the Agent
- Go to [copilotstudio.microsoft.com](https://copilotstudio.microsoft.com)
- Create → New agent
- Name: `Powercret Lead Scanner`
- Description: `Autonomous agent that scans platforms for Microsoft consulting leads and notifies the team via Teams`
- Language: English

### 2. Set Instructions
- In the agent → Instructions tab
- Replace default text with the full `instructions` block from `copilot-studio/agent.yaml`

### 3. Add Playwright MCP Action
- Actions → Add action → Model Context Protocol (MCP)
- Server URL: `https://<your-aca-hostname>.azurecontainerapps.io/mcp`
  *(Get this URL after running `infra/setup.sh` — see Task 6)*
- Auth: API Key → Header name: `X-MCP-Key` → Value: your chosen key
- Allow tools: `browser_navigate`, `browser_snapshot`, `browser_click`, `browser_type`

### 4. Add Dataverse Actions
- Actions → Add action → Dataverse
- Connect to your Dataverse environment (`https://orgXXXXXXXX.crm.dynamics.com`)
- Enable:
  - List rows → table: `pwr_lead`
  - Create row → table: `pwr_lead`
  - Create row → table: `pwr_scan_run`

### 5. Add Teams Action
- Actions → Add action → Microsoft Teams
- Enable: Post message in a chat or channel
- Select the Teams channel for lead notifications

### 6. Export and Commit
After setup:
- Settings → Export → Download as YAML
- Replace `copilot-studio/agent.yaml` with the exported file
- Commit: `git add copilot-studio/agent.yaml && git commit -m "chore: update agent.yaml from Copilot Studio export"`

## Next Step
After the agent is created, proceed to Task 4 (Scan Platforms topic) and Task 6 (Azure infra) to get the real MCP server URL.
