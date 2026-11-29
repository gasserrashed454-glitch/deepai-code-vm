#!/usr/bin/env bash
# Installs the official DeepAI Code Linux host (rootless, self-contained).
# https://downloads.deepai.org/deepai-code/host/install.sh
set -euo pipefail

BIN="$HOME/.local/bin/deepai-code"

if [ -x "$BIN" ]; then
  echo "DeepAI Code already installed: $("$BIN" --version 2>/dev/null || echo 'unknown')"
  exit 0
fi

echo "Installing DeepAI Code host…"
curl -fsSL https://downloads.deepai.org/deepai-code/host/install.sh | env DEEPAI_CODE_INSTALL_ONLY=1 sh

echo "Skipping automatic 'deepai-code connect' (account link) — run it manually if you want this VM linked to your DeepAI account:"
echo "  $BIN connect"
