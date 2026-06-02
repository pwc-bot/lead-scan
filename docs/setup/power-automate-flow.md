# Power Automate Flow Setup Guide

The `power-automate/hourly-trigger.json` is a **configuration reference**.
Create this flow manually in [make.powerautomate.com](https://make.powerautomate.com).

## Steps

### 1. Create Scheduled Flow
- New flow → Scheduled cloud flow
- Name: `Lead Scanner — Hourly Trigger`
- Start: now, Repeat every: 1 Hour

### 2. Add HTTP Action (triggers the Copilot Studio agent)
- Add action → HTTP
- Method: POST
- URI: Copilot Studio Direct Line endpoint
  *(Find in Copilot Studio → Settings → Channels → Direct Line → copy Secret)*
- Headers:
  - `Content-Type: application/json`
  - `Authorization: Bearer <your-directline-secret>`
- Body:
  ```json
  { "locale": "en-US", "text": "start scan" }
  ```

### 3. Add Manual HTTP Trigger
- Add trigger → When an HTTP request is received
- Leave schema empty (no body needed)
- Save the flow — Power Automate generates the HTTP POST URL
- Use this URL for on-demand triggering (e.g. from Azure Portal or curl)

### 4. Save and Test
- Save the flow
- Run manually: My flows → Lead Scanner — Hourly Trigger → Run
- Verify the Copilot Studio agent starts a scan (check agent conversation history)

### 5. Turn On the Flow
- My flows → Lead Scanner — Hourly Trigger → toggle to **On**

### 6. Export and Commit
- My flows → Lead Scanner — Hourly Trigger → Export → Download as ZIP
- Unzip and copy the flow definition JSON to `power-automate/hourly-trigger.json`
- Commit: `git add power-automate/hourly-trigger.json && git commit -m "chore: update Power Automate flow from export"`
