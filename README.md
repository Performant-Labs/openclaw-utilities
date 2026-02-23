# openclaw-utilities

Operational scripts for managing a local [OpenClaw](https://github.com/Performant-Labs/openclaw) installation on macOS. These are **not** part of the OpenClaw codebase — they're standalone utilities for launching, restarting, debugging, and testing the gateway.

## Prerequisites

- macOS (uses `launchd` for process management)
- [OpenClaw CLI](https://github.com/Performant-Labs/openclaw) installed via Homebrew
- Node.js (for the mock server script)
- pnpm (if building OpenClaw from source)

## Quick Start

```bash
git clone https://github.com/Performant-Labs/openclaw-utilities.git
cd openclaw-utilities
./deploy.sh
```

`deploy.sh` will:

1. Make all scripts executable
2. Create `~/.openclaw/logs/` if it doesn't exist
3. Symlink the launchd plist into `~/Library/LaunchAgents/`
4. Load (or reload) the `ai.openclaw.gateway` launchd job

Re-running `deploy.sh` is safe — it's idempotent.

## Directory Structure

```
deploy.sh          # One-command Mac installer
bin/               # Gateway lifecycle scripts (start, stop, restart)
scripts/           # Ad-hoc helpers (mock servers, debug tools)
launchd/           # macOS launchd plist and launcher wrapper
```

## Scripts

| Script | Purpose |
|--------|---------|
| `deploy.sh` | Install and configure everything on a fresh Mac |
| `bin/restart-gateway.sh` | Build, deploy, and restart the gateway (kills stale processes) |
| `bin/stop-gateway.sh` | Stop the gateway and kill all openclaw-gateway processes |
| `launchd/gateway-launcher.sh` | launchd wrapper that ensures clean starts |
| `launchd/ai.openclaw.gateway.plist` | launchd job definition (auto-start on login) |
| `scripts/mock-503-server.js` | Node HTTP server returning 503 for retry testing |

## Usage

### Restart the gateway (build + deploy)

```bash
bin/restart-gateway.sh
```

Skip the build step if you've already built separately:

```bash
bin/restart-gateway.sh --no-build
```

### Stop the gateway

```bash
bin/stop-gateway.sh
```

### Test retry logic with a mock 503 server

```bash
node scripts/mock-503-server.js
```

## Configuration

The launchd plist (`launchd/ai.openclaw.gateway.plist`) contains environment variables and paths that you may need to update for your machine:

| Variable | Default | Description |
|----------|---------|-------------|
| `OPENCLAW_GATEWAY_PORT` | `18789` | Port the gateway listens on |
| `OPENCLAW_GATEWAY_TOKEN` | *(set in plist)* | Authentication token for the gateway |
| `OPENCLAW_SERVICE_VERSION` | `2026.2.17` | Installed OpenClaw version |

The plist also references the Homebrew Cellar path for the OpenClaw CLI. If you install a different version, update the path in both `launchd/gateway-launcher.sh` and `bin/restart-gateway.sh`.

## Logs

```bash
# Live gateway output
tail -f ~/.openclaw/logs/gateway.log

# Error log
tail -f ~/.openclaw/logs/gateway.err.log
```
