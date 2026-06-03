#!/usr/bin/env bash
set -euo pipefail

: "${LINKEDIN_SESSION_COOKIE:?LINKEDIN_SESSION_COOKIE env var is required}"
: "${TWITTER_SESSION_COOKIE:?TWITTER_SESSION_COOKIE env var is required}"
: "${UPWORK_SESSION_COOKIE:?UPWORK_SESSION_COOKIE env var is required}"

STORAGE_STATE_FILE="/app/state.json"

# Build Playwright storage-state JSON with session cookies for LinkedIn, Twitter, and Upwork.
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
      "sameSite": "None",
      "expires": -1
    },
    {
      "name": "auth_token",
      "value": "${TWITTER_SESSION_COOKIE}",
      "domain": ".twitter.com",
      "path": "/",
      "httpOnly": true,
      "secure": true,
      "sameSite": "None",
      "expires": -1
    },
    {
      "name": "auth_token",
      "value": "${TWITTER_SESSION_COOKIE}",
      "domain": ".x.com",
      "path": "/",
      "httpOnly": true,
      "secure": true,
      "sameSite": "None",
      "expires": -1
    },
    {
      "name": "oauth2_global_js_token",
      "value": "${UPWORK_SESSION_COOKIE}",
      "domain": ".upwork.com",
      "path": "/",
      "httpOnly": false,
      "secure": true,
      "sameSite": "Lax",
      "expires": -1
    }
  ],
  "origins": []
}
EOF

echo "[startup] Storage state written to $STORAGE_STATE_FILE"
echo "[startup] Starting @playwright/mcp server on port 3000..."

exec npx --no @playwright/mcp \
  --headless \
  --port 3000 \
  --storage-state "$STORAGE_STATE_FILE"
