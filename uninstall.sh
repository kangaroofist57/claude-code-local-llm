#!/bin/bash
# Uninstall claude-llm
set -euo pipefail

BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.config/claude-llm"

echo "=== Uninstall Claude Code Local LLM ==="
echo ""

if [[ -f "${BIN_DIR}/claude-llm" ]]; then
    rm "${BIN_DIR}/claude-llm"
    echo "Removed ${BIN_DIR}/claude-llm"
else
    echo "claude-llm not found in ${BIN_DIR}"
fi

if [[ -d "$CONFIG_DIR" ]]; then
    read -rp "Remove config at ${CONFIG_DIR}? [y/N]: " remove_config
    if [[ "$remove_config" =~ ^[yY]$ ]]; then
        rm -rf "$CONFIG_DIR"
        echo "Removed ${CONFIG_DIR}"
    else
        echo "Kept ${CONFIG_DIR}"
    fi
fi

echo ""
echo "Done. Claude Code itself is not affected."
