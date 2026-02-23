# openclaw-utilities

Operational scripts for managing a local OpenClaw installation on macOS. These are **not** part of the OpenClaw codebase — they're personal utilities for launching, restarting, debugging, and testing the gateway.

## Directory Structure

```
bin/               # Gateway lifecycle scripts (start, stop, restart)
scripts/           # Ad-hoc helpers (mock servers, debug tools)
launchd/           # macOS launchd plist and launcher wrapper
```

## Quick Reference

| Script | Purpose |
|--------|---------|
| `bin/restart-gateway.sh` | Build, deploy, and restart the gateway (kills stale processes) |
| `launchd/gateway-launcher.sh` | launchd wrapper that ensures clean starts |
| `launchd/ai.openclaw.gateway.plist` | launchd job definition |
| `scripts/mock-503-server.js` | Node HTTP server returning 503 for retry testing |

## Setup

```bash
git clone https://github.com/Performant-Labs/openclaw-utilities.git
cd openclaw-utilities
./deploy.sh
```

This makes all scripts executable, creates the log directory, symlinks the
launchd plist, and loads the gateway job.
