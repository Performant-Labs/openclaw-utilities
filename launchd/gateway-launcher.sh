#!/bin/bash
# gateway-launcher.sh — Wrapper for launchd that ensures no stale
# openclaw-gateway processes survive across restarts.
#
# launchd only tracks the child it spawned. If the gateway was started
# by a previous load (or orphaned), the old process holds the port and
# the new spawn exits immediately with "Gateway already running".
# This wrapper force-kills any existing openclaw-gateway processes
# before exec'ing into the real gateway binary.

set -euo pipefail

GATEWAY_BIN="/opt/homebrew/bin/node"
GATEWAY_SCRIPT="/opt/homebrew/Cellar/openclaw-cli/2026.2.17/libexec/lib/node_modules/openclaw/dist/index.js"

# Kill ALL existing openclaw-gateway processes (except this script).
# Use SIGTERM first, then SIGKILL after 2s if they're stubborn.
existing_pids=$(pgrep -f "openclaw.*gateway" 2>/dev/null | grep -v "$$" || true)
if [ -n "$existing_pids" ]; then
  echo "[gateway-launcher] Killing stale openclaw-gateway processes: $existing_pids"
  for pid in $existing_pids; do
    kill "$pid" 2>/dev/null || true
  done
  sleep 2
  # Force-kill any survivors
  for pid in $existing_pids; do
    kill -9 "$pid" 2>/dev/null || true
  done
  sleep 1
fi

echo "[gateway-launcher] Starting fresh gateway"
exec "$GATEWAY_BIN" "$GATEWAY_SCRIPT" gateway --port "${OPENCLAW_GATEWAY_PORT:-18789}"
