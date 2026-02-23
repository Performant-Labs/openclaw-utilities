#!/bin/bash
# restart-gateway.sh — Build from source, deploy to Homebrew, and restart
# the gateway via launchd.
#
# Delegates to stop-gateway.sh for thorough process cleanup before restarting.
#
# Usage:
#   ./bin/restart-gateway.sh            # build + deploy + restart
#   ./bin/restart-gateway.sh --no-build # deploy + restart (skip build)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OPENCLAW_SRC="${OPENCLAW_SRC:-$HOME/Projects/openclaw}"
OPENCLAW_DIST="/opt/homebrew/Cellar/openclaw-cli/2026.2.17/libexec/lib/node_modules/openclaw/dist"
PLIST="$HOME/Library/LaunchAgents/ai.openclaw.gateway.plist"

cd "$OPENCLAW_SRC"

# ── Build ────────────────────────────────────────────────────────────
if [[ "${1:-}" != "--no-build" ]]; then
  echo "▸ Building..."
  pnpm build
else
  echo "▸ Skipping build"
fi

# ── Deploy ───────────────────────────────────────────────────────────
echo "▸ Deploying dist/ → Homebrew..."
cp -R ./dist/ "$OPENCLAW_DIST/"

# ── Stop (thorough cleanup) ──────────────────────────────────────────
echo "▸ Stopping gateway..."
"$SCRIPT_DIR/stop-gateway.sh"

# ── Start ────────────────────────────────────────────────────────────
echo "▸ Starting gateway..."
launchctl load "$PLIST"

# ── Verify ───────────────────────────────────────────────────────────
sleep 3
if pgrep -f "openclaw.*gateway" > /dev/null 2>&1; then
  pid=$(pgrep -f "openclaw.*gateway" | head -1)
  echo "✔ Gateway running (PID $pid)"
else
  echo "✘ Gateway not running — check: tail ~/.openclaw/logs/gateway.err.log"
  exit 1
fi
