#!/bin/bash
# stop-gateway.sh — Stop the gateway and kill all openclaw-gateway processes.
#
# Usage:
#   ./bin/stop-gateway.sh

set -euo pipefail

PLIST="$HOME/Library/LaunchAgents/ai.openclaw.gateway.plist"

echo "▸ Unloading launchd job..."
launchctl unload "$PLIST" 2>/dev/null || true

echo "▸ Killing any remaining openclaw-gateway processes..."
existing_pids=$(pgrep -f "openclaw.*gateway" 2>/dev/null || true)
if [ -n "$existing_pids" ]; then
  for pid in $existing_pids; do
    echo "  killing PID $pid"
    kill "$pid" 2>/dev/null || true
  done
  sleep 2
  # Force-kill any survivors
  for pid in $existing_pids; do
    kill -9 "$pid" 2>/dev/null || true
  done
fi

if pgrep -f "openclaw.*gateway" > /dev/null 2>&1; then
  echo "✘ Some processes survived"
  exit 1
else
  echo "✔ Gateway stopped"
fi
