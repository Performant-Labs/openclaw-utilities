#!/bin/bash
# gateway-launcher.sh — Wrapper for launchd that ensures no stale
# openclaw-gateway processes survive across restarts.
#
# launchd only tracks the child it spawned. If the gateway was started
# by a previous load (or orphaned), the old process holds the port and
# the new spawn exits immediately with "Gateway already running".
#
# This wrapper uses two-pass detection (name + port) to kill any
# existing openclaw-gateway processes before exec'ing the real binary.

set -euo pipefail

GATEWAY_BIN="/opt/homebrew/bin/node"
GATEWAY_SCRIPT="/opt/homebrew/Cellar/openclaw-cli/2026.2.17/libexec/lib/node_modules/openclaw/dist/index.js"
GATEWAY_PORT="${OPENCLAW_GATEWAY_PORT:-18789}"
SCRIPT_PID=$$

# ── Helper: kill a list of PIDs (SIGTERM → wait → SIGKILL) ──────────
kill_pids() {
  local pids="$1"
  local label="$2"

  if [ -z "$pids" ]; then
    return
  fi

  echo "[gateway-launcher] $label: $pids"

  for pid in $pids; do
    kill "$pid" 2>/dev/null || true
  done

  sleep 2

  for pid in $pids; do
    if kill -0 "$pid" 2>/dev/null; then
      echo "[gateway-launcher] SIGKILL → $pid"
      kill -9 "$pid" 2>/dev/null || true
    fi
  done
}

# ── Pass 1: kill by command-line pattern ─────────────────────────────
name_pids=$(pgrep -f "openclaw.*gateway" 2>/dev/null | grep -v "^${SCRIPT_PID}$" || true)
kill_pids "$name_pids" "Killing stale processes (by name)"

# ── Pass 2: kill by port ownership ───────────────────────────────────
port_pids=$(lsof -ti :"$GATEWAY_PORT" 2>/dev/null | grep -v "^${SCRIPT_PID}$" || true)
kill_pids "$port_pids" "Killing stale processes (on port $GATEWAY_PORT)"

sleep 1

echo "[gateway-launcher] Starting fresh gateway"
exec "$GATEWAY_BIN" "$GATEWAY_SCRIPT" gateway --port "$GATEWAY_PORT"
