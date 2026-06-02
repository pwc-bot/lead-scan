#!/usr/bin/env bash
set -euo pipefail

STORAGE_STATE_FILE="/app/state.json"

# Build Playwright storage-state JSON with session cookies for LinkedIn and Twitter.
# This pre-loads auth so the agent does not need to log in during each scan.
cat > "$STORAGE_STATE_FILE" <<EOF
{
  "cookies": [
    {
      "name": "li_at",
      "value": "${LINKEDIN_SESSION_COOKIE}",
      "domain": ".linkedin.com",
      "path": "/",
      "httpOnly": true,
      "secure": true,
      "sameSite": "None"
    },
    {
      "name": "auth_token",
      "value": "${TWITTER_SESSION_COOKIE}",
      "domain": ".twitter.com",
      "path": "/",
      "httpOnly": true,
      "secure": true,
      "sameSite": "None"
    }
  ],
  "origins": []
}
EOF

echo "[startup] Storage state written to $STORAGE_STATE_FILE"
echo "[startup] Starting @playwright/mcp server on port 3000..."

exec npx @playwright/mcp \
  --headless \
  --port 3000 \
  --storage-state "$STORAGE_STATE_FILE"
