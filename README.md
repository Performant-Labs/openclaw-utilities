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
./openclawctl deploy
```

## Usage

```
openclawctl deploy              Install and configure on this Mac
openclawctl stop                Stop the gateway (thorough cleanup)
openclawctl restart             Build, deploy, and restart the gateway
openclawctl restart --no-build  Deploy and restart (skip build)
openclawctl status              Show gateway process and launchd status
openclawctl logs                Tail the gateway log
openclawctl logs --err          Tail the error log
openclawctl help                Show help
```

### Test retry logic with a mock 503 server

```bash
node scripts/mock-503-server.js
```

## Directory Structure

```
openclawctl        # Unified CLI entry point
deploy.sh          # Mac installer (called by openclawctl deploy)
bin/               # Gateway lifecycle scripts (stop, restart)
scripts/           # Ad-hoc helpers (mock servers, debug tools)
launchd/           # macOS launchd plist and launcher wrapper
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
openclawctl logs          # Live gateway output
openclawctl logs --err    # Error log
```
