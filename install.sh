#!/usr/bin/env bash
# ─────────────────────────────────────────────
#  cpbase installer — Run: bash install.sh
# ─────────────────────────────────────────────
set -euo pipefail

SCRIPT="cpbase"
INSTALL_DIR="/usr/local/bin"
LOCAL_DIR="$HOME/.local/bin"

GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
RED='\033[0;31m'; BOLD='\033[1m'; RESET='\033[0m'

echo ""
echo -e "${BOLD}${CYAN}cpbase installer${RESET}"
echo ""

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$SCRIPT"
if [[ ! -f "$SCRIPT_PATH" ]]; then
  echo -e "${RED}✖${RESET} Could not find '$SCRIPT' next to this install script."
  exit 1
fi

chmod +x "$SCRIPT_PATH"

if [[ -w "$INSTALL_DIR" ]] || sudo -n true 2>/dev/null; then
  sudo cp "$SCRIPT_PATH" "$INSTALL_DIR/$SCRIPT"
  sudo chmod +x "$INSTALL_DIR/$SCRIPT"
  FINAL="$INSTALL_DIR/$SCRIPT"
else
  echo -e "${YELLOW}⚠${RESET}  No write access to $INSTALL_DIR — installing to $LOCAL_DIR instead"
  mkdir -p "$LOCAL_DIR"
  cp "$SCRIPT_PATH" "$LOCAL_DIR/$SCRIPT"
  chmod +x "$LOCAL_DIR/$SCRIPT"
  FINAL="$LOCAL_DIR/$SCRIPT"
  if [[ ":$PATH:" != *":$LOCAL_DIR:"* ]]; then
    echo ""
    echo -e "${YELLOW}  Add this to your ~/.bashrc or ~/.zshrc:${RESET}"
    echo -e "    ${BOLD}export PATH=\"\$HOME/.local/bin:\$PATH\"${RESET}"
  fi
fi

echo ""
echo -e "${GREEN}✔${RESET} Installed to ${BOLD}$FINAL${RESET}"
echo ""
echo -e "  Try it: ${BOLD}cpbase --help${RESET}"
echo ""
