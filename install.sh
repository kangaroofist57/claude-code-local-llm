#!/bin/bash
# Install claude-llm: Claude Code wrapper for local LLMs.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="${HOME}/.config/claude-llm"
BIN_DIR="${HOME}/.local/bin"
LOCAL_CONFIG="${SCRIPT_DIR}/config"

echo "=== Claude Code Local LLM Setup ==="
echo ""

# First run: create local config from example
if [[ ! -f "$LOCAL_CONFIG" ]]; then
    cp "$SCRIPT_DIR/config.example" "$LOCAL_CONFIG"
    echo "Created config file. Edit it with your LLM settings:"
    echo "  ${LOCAL_CONFIG}"
    echo ""
    echo "Then run install.sh again to apply."
    exit 0
fi

# Validate required fields
source "$LOCAL_CONFIG"
if [[ -z "${LLM_BASE_URL:-}" || -z "${LLM_MODEL:-}" ]]; then
    echo "Error: LLM_BASE_URL and LLM_MODEL are required in config."
    echo "Edit: ${LOCAL_CONFIG}"
    exit 1
fi
if [[ "${LLM_MODEL}" == "my-model" ]]; then
    echo "Error: LLM_MODEL is still set to 'my-model'. Update it in config."
    echo "Edit: ${LOCAL_CONFIG}"
    exit 1
fi

# Install the wrapper script
mkdir -p "$BIN_DIR"
cp "$SCRIPT_DIR/claude-llm" "$BIN_DIR/claude-llm"
chmod +x "$BIN_DIR/claude-llm"
echo "Installed claude-llm to ${BIN_DIR}/claude-llm"

# Deploy config
mkdir -p "$CONFIG_DIR"
cp "$LOCAL_CONFIG" "${CONFIG_DIR}/config"
echo "Config deployed to ${CONFIG_DIR}/config"

# Generate exa.json if key is set
if [[ -n "${EXA_API_KEY:-}" ]]; then
    cat > "${CONFIG_DIR}/exa.json" << EOF
{
  "mcpServers": {
    "exa": {
      "type": "http",
      "url": "https://mcp.exa.ai/mcp",
      "headers": {
        "x-api-key": "${EXA_API_KEY}"
      },
      "alwaysLoad": true
    }
  }
}
EOF
    echo "Exa MCP config deployed (API key set)"
else
    # No key — remove stale exa.json if it exists
    rm -f "${CONFIG_DIR}/exa.json"
    echo "Exa MCP skipped (no EXA_API_KEY in config)"
fi

echo ""
echo "=== Done ==="
echo ""
echo "Usage:"
echo "  claude-llm                    # interactive session"
echo "  claude-llm -p 'hello'         # one-shot prompt"
echo "  claude-llm --resume <id>      # resume a session"
echo ""
echo "To change settings, edit ${LOCAL_CONFIG} and run install.sh again."

# Check PATH
if ! echo "$PATH" | grep -q "${BIN_DIR}"; then
    echo ""
    echo "Warning: ${BIN_DIR} is not in your PATH."
    echo "Add this to your ~/.bashrc:"
    echo "  export PATH=\"\${HOME}/.local/bin:\${PATH}\""
fi
