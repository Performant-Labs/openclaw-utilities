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

## AI Prompt

Copy the following into an OpenClaw (or other AI assistant) memory or system prompt so it knows how to manage the gateway:

<details>
<summary>Click to expand prompt</summary>

```
You have access to openclaw-utilities, a set of operational scripts for
managing the local OpenClaw gateway on macOS. The repo lives at
~/Projects/openclaw-utilities, separate from the main OpenClaw codebase.

## Commands

| Command                        | What it does                                                        |
|--------------------------------|---------------------------------------------------------------------|
| openclawctl deploy             | Install: chmod scripts, create log dir, symlink plist, load launchd |
| openclawctl stop               | Two-pass kill (by name + by port), unload launchd                   |
| openclawctl restart            | Build from source → deploy dist/ to Homebrew Cellar → restart       |
| openclawctl restart --no-build | Skip build, just deploy + restart                                   |
| openclawctl status             | Show PIDs, port usage, launchd state                                |
| openclawctl logs               | tail -f ~/.openclaw/logs/gateway.log                                |
| openclawctl logs --err         | tail -f ~/.openclaw/logs/gateway.err.log                            |

## Key Paths

- Utilities repo: ~/Projects/openclaw-utilities
- OpenClaw source: ~/Projects/openclaw (set via $OPENCLAW_SRC)
- Homebrew dist: /opt/homebrew/Cellar/openclaw-cli/2026.2.17/libexec/lib/node_modules/openclaw/dist
- launchd plist: ~/Library/LaunchAgents/ai.openclaw.gateway.plist (symlink)
- Gateway logs: ~/.openclaw/logs/gateway.log and gateway.err.log
- Gateway port: 18789 (configurable via $OPENCLAW_GATEWAY_PORT)

## Architecture

- The gateway runs as a launchd user agent (ai.openclaw.gateway) via a
  launcher wrapper that kills stale processes before starting.
- Process cleanup uses two passes: pgrep by name, then lsof by port.
  This catches hung processes and orphans that launchd lost track of.
- "restart" builds OpenClaw from source (pnpm build), copies dist/ into
  the Homebrew Cellar, then reloads the launchd job.
- Use --no-build when you only changed config or want to redeploy
  an existing build.

## When to Use

- After editing OpenClaw source: openclawctl restart
- After editing only config/plist: openclawctl restart --no-build
- To debug gateway issues: openclawctl status, then openclawctl logs --err
- Gateway not responding: openclawctl stop, then openclawctl restart
- Fresh machine setup: openclawctl deploy
```

</details>

