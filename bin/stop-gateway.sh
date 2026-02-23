#!/bin/bash
# stop-gateway.sh — Stop the gateway and kill all openclaw-gateway processes.
#
# Two-pass detection:
#   1. pgrep by command-line pattern (catches processes by name)
#   2. lsof by port (catches anything still holding the gateway port)
#
# Each pass uses SIGTERM first, then SIGKILL after 2s for hung processes.
#
# Usage:
#   ./bin/stop-gateway.sh

set -euo pipefail

GATEWAY_PORT="${OPENCLAW_GATEWAY_PORT:-18789}"
PLIST="$HOME/Library/LaunchAgents/ai.openclaw.gateway.plist"
SCRIPT_PID=$$

# ── Helper: kill a list of PIDs (SIGTERM → wait → SIGKILL) ──────────
kill_pids() {
  local pids="$1"
  local label="$2"

  if [ -z "$pids" ]; then
    return
  fi

  echo "  $label: $pids"

  for pid in $pids; do
    kill "$pid" 2>/dev/null || true
  done

  sleep 2

  # Force-kill any survivors
  for pid in $pids; do
    if kill -0 "$pid" 2>/dev/null; then
      echo "  SIGKILL → $pid"
      kill -9 "$pid" 2>/dev/null || true
    fi
  done
}

# ── 1. Unload launchd job ───────────────────────────────────────────
echo "▸ Unloading launchd job..."
launchctl unload "$PLIST" 2>/dev/null || true

# ── 2. Pass 1: kill by command-line pattern ─────────────────────────
echo "▸ Pass 1: searching by process name..."
name_pids=$(pgrep -f "openclaw.*gateway" 2>/dev/null | grep -v "^${SCRIPT_PID}$" || true)
kill_pids "$name_pids" "found by name"

# ── 3. Pass 2: kill by port ownership ──────────────────────────────
echo "▸ Pass 2: checking port $GATEWAY_PORT..."
port_pids=$(lsof -ti :"$GATEWAY_PORT" 2>/dev/null | grep -v "^${SCRIPT_PID}$" || true)
kill_pids "$port_pids" "found on port $GATEWAY_PORT"

# ── 4. Final verification ──────────────────────────────────────────
sleep 1
remaining_name=$(pgrep -f "openclaw.*gateway" 2>/dev/null | grep -v "^${SCRIPT_PID}$" || true)
remaining_port=$(lsof -ti :"$GATEWAY_PORT" 2>/dev/null || true)

if [ -n "$remaining_name" ] || [ -n "$remaining_port" ]; then
  echo "✘ Some processes survived — manual intervention needed"
  [ -n "$remaining_name" ] && echo "  by name: $remaining_name"
  [ -n "$remaining_port" ] && echo "  on port: $remaining_port"
  exit 1
else
  echo "✔ Gateway stopped"
fi
