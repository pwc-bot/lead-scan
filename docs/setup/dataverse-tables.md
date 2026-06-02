# Dataverse Tables Setup Guide

Create these two tables in [make.powerapps.com](https://make.powerapps.com) → Tables → New table.

---

## Table 1: `pwr_lead`

**Display name:** Lead  
**Schema name:** pwr_lead

### Columns

| Display name | Schema name | Type | Notes |
|---|---|---|---|
| Platform | pwr_platform | Choice | Options: LinkedIn (100000000), Reddit (100000001), Upwork (100000002), StackOverflow (100000003), MSTechCommunity (100000004), Clutch (100000005), Twitter (100000006), G2 (100000007) |
| URL | pwr_url | URL | |
| Title | pwr_title | Single line text | Max 255 |
| Snippet | pwr_snippet | Multiline text | |
| Author | pwr_author | Single line text | |
| Intent | pwr_intent | Choice | Options: Hot (100000000), Warm (100000001), Cold (100000002) |
| Reasoning | pwr_reasoning | Multiline text | |
| Recommended Service | pwr_recommended_service | Single line text | |
| Discovered On | pwr_discovered_on | Date and time | |
| Notified | pwr_notified | Yes/No | Default: No |
| Hash | pwr_hash | Single line text | Max 64 — SHA-256 hex of the lead URL, used for deduplication |

---

## Table 2: `pwr_scan_run`

**Display name:** Scan Run  
**Schema name:** pwr_scan_run

### Columns

| Display name | Schema name | Type | Notes |
|---|---|---|---|
| Started At | pwr_started_at | Date and time | |
| Completed At | pwr_completed_at | Date and time | |
| Leads Found | pwr_leads_found | Whole number | Total raw results evaluated this run |
| Leads New | pwr_leads_new | Whole number | New leads written (after dedup) |
| Hot | pwr_hot | Whole number | Hot leads this run |
| Warm | pwr_warm | Whole number | Warm leads this run |
| Status | pwr_status | Choice | Options: Success (100000000), PartialFailure (100000001), Failed (100000002) |
| Errors | pwr_errors | Multiline text | JSON array of per-platform errors |

---

## After Creating Tables

1. Note your Dataverse environment URL — found in make.powerapps.com → Settings → Session details.  
   Format: `https://orgXXXXXXXX.crm.dynamics.com`

2. You will use this URL when configuring the Copilot Studio Dataverse connection (Task 3).
