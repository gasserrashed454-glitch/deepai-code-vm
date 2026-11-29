#!/usr/bin/env bash
# Starts the DeepAI Code server headlessly and prints everything needed to
# pair the desktop app (or a browser) to it: the URL + one-time pairing code.
set -euo pipefail

BIN="$HOME/.local/bin/deepai-code"
PORT="${DEEPAI_PORT:-3773}"
LOG="$HOME/deepai-code-server.log"

if [ ! -x "$BIN" ]; then
  echo "DeepAI Code not installed yet. Run: bash .devcontainer/setup.sh" >&2
  exit 1
fi

if ! pgrep -f "deepai-code serve" >/dev/null 2>&1; then
  echo "Starting DeepAI Code server on port $PORT…"
  nohup "$BIN" serve \
    --host 0.0.0.0 \
    --port "$PORT" \
    --no-browser \
    --cwd "${REMOTE_CONTAINERS_WORKSPACE_FOLDER:-${CODESPACE_VSCODE_FOLDER:-$HOME}}" \
    > "$LOG" 2>&1 &
fi

# Wait until the server is ready.
for _ in $(seq 1 60); do
  if curl -fsS -o /dev/null "http://127.0.0.1:$PORT/.well-known/t3/environment" 2>/dev/null; then
    break
  fi
  sleep 1
done

echo
echo "─────────────────────────────────────────────────────"
echo " DeepAI Code server is running (localhost:$PORT)"
echo "─────────────────────────────────────────────────────"

# Pairing details for the desktop app: pairing URL + one-time code.
"$BIN" pair 2>/dev/null || echo "Run '$BIN pair' to mint a pairing token once the server is up."

# In a Codespace, expose the port publicly so the desktop app can reach it,
# and print the public forwarded URL.
if [ -n "${CODESPACE_NAME:-}" ] && [ -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]; then
  gh codespace ports visibility "$PORT:public" -c "$CODESPACE_NAME" 2>/dev/null \
    || echo "NOTE: make port $PORT 'Public' in the Ports panel for the desktop app to connect."
  PUBLIC_URL="https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
  echo
  echo "Public Codespace URL (use this as the server address when pairing):"
  echo "  $PUBLIC_URL"
fi

echo
echo "Server log: $LOG"
