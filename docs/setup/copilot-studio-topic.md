# Scan All Platforms Topic Setup Guide

The `copilot-studio/topics/scan-platforms.yaml` is a **configuration reference**.
Build this topic in the Copilot Studio topic editor, then export and replace this file.

## Steps

1. In your agent → Topics → New topic → From blank
2. Name: `Scan All Platforms`
3. Trigger phrase: `start scan`
4. Build the flow following the YAML structure in `scan-platforms.yaml`
5. Test in the Test panel: type `start scan`
6. Export: Topics → Scan All Platforms → Export YAML
7. Replace `copilot-studio/topics/scan-platforms.yaml` with the export
8. Commit: `git add copilot-studio/topics/scan-platforms.yaml && git commit -m "chore: update topic YAML from Copilot Studio export"`

## Key nodes to build (in order)

1. **Set variables** — scanStartTime, hotCount, warmCount, totalFound, errors
2. **Set platforms table** — 8 entries with name + URL (see yaml file for URLs)
3. **ForEach platform** — navigate → snapshot → AI evaluate → ForEach result → dedup → save
4. **Condition** — if hotCount + warmCount > 0 → post Teams Adaptive Card
5. **Create pwr_scan_run** — summary record with totals and status
6. **End conversation**
