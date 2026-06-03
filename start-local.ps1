# Local dev launcher for playwright-mcp server (Windows replacement for startup.sh)
# Usage: .\start-local.ps1 [-LinkedInCookie <li_at>] [-TwitterCookie <auth_token>]
param(
    [string]$LinkedInCookie = $env:LINKEDIN_SESSION_COOKIE,
    [string]$TwitterCookie  = $env:TWITTER_SESSION_COOKIE
)

$StateFile = "$PSScriptRoot\state.json"

if ($LinkedInCookie -or $TwitterCookie) {
    $state = @{
        cookies = @(
            @{ name="li_at";      value=$LinkedInCookie; domain=".linkedin.com"; path="/"; httpOnly=$true; secure=$true; sameSite="None"; expires=-1 }
            @{ name="auth_token"; value=$TwitterCookie;  domain=".twitter.com";  path="/"; httpOnly=$true; secure=$true; sameSite="None"; expires=-1 }
            @{ name="auth_token"; value=$TwitterCookie;  domain=".x.com";        path="/"; httpOnly=$true; secure=$true; sameSite="None"; expires=-1 }
        )
        origins = @()
    }
    $state | ConvertTo-Json -Depth 5 | Set-Content $StateFile -Encoding utf8
    Write-Host "[startup] Storage state written to $StateFile"
    Write-Host "[startup] Starting @playwright/mcp server on port 3000 (with session cookies)..."
    npx @playwright/mcp --headless --port 3000 --storage-state $StateFile
} else {
    Write-Host "[startup] No cookies provided - starting without session state."
    Write-Host "[startup] Starting @playwright/mcp server on port 3000..."
    npx @playwright/mcp --headless --port 3000
}
