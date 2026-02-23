#!/bin/bash
# deploy.sh — Install openclaw-utilities on macOS.
#
# What it does:
#   1. Makes all scripts executable
#   2. Creates ~/.openclaw/logs/ if missing
#   3. Symlinks the launchd plist into ~/Library/LaunchAgents/
#   4. Loads (or reloads) the launchd job
#
# Usage:
#   ./deploy.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
PLIST_NAME="ai.openclaw.gateway.plist"
PLIST_LABEL="ai.openclaw.gateway"
PLIST_SRC="$REPO_DIR/launchd/$PLIST_NAME"
PLIST_DST="$HOME/Library/LaunchAgents/$PLIST_NAME"
LOG_DIR="$HOME/.openclaw/logs"

echo "▸ openclaw-utilities deploy"
echo "  repo: $REPO_DIR"
echo ""

# ── 1. Make scripts executable ──────────────────────────────────────
echo "▸ Making scripts executable..."
chmod +x "$REPO_DIR"/bin/*.sh
chmod +x "$REPO_DIR"/launchd/gateway-launcher.sh
echo "  ✔ bin/restart-gateway.sh"
echo "  ✔ bin/stop-gateway.sh"
echo "  ✔ launchd/gateway-launcher.sh"

# ── 2. Create log directory ─────────────────────────────────────────
if [ ! -d "$LOG_DIR" ]; then
  echo "▸ Creating $LOG_DIR..."
  mkdir -p "$LOG_DIR"
  echo "  ✔ Created"
else
  echo "▸ Log directory already exists: $LOG_DIR"
fi

# ── 3. Symlink the plist ────────────────────────────────────────────
echo "▸ Symlinking plist..."
ln -sf "$PLIST_SRC" "$PLIST_DST"
echo "  ✔ $PLIST_DST → $PLIST_SRC"

# ── 4. Load the launchd job ─────────────────────────────────────────
echo "▸ Loading launchd job..."
launchctl unload "$PLIST_DST" 2>/dev/null || true
sleep 1
launchctl load "$PLIST_DST"

sleep 2
if launchctl list "$PLIST_LABEL" &>/dev/null; then
  echo "  ✔ launchd job loaded"
else
  echo "  ⚠ launchd job may not have loaded — check with: launchctl list | grep openclaw"
fi

# ── Summary ─────────────────────────────────────────────────────────
echo ""
echo "──────────────────────────────────────────"
echo "  Deploy complete!"
echo ""
echo "  Available commands:"
echo "    bin/restart-gateway.sh        Build + deploy + restart"
echo "    bin/restart-gateway.sh --no-build  Deploy + restart (skip build)"
echo "    bin/stop-gateway.sh           Stop the gateway"
echo ""
echo "  Logs:"
echo "    tail -f ~/.openclaw/logs/gateway.log"
echo "    tail -f ~/.openclaw/logs/gateway.err.log"
echo "──────────────────────────────────────────"
