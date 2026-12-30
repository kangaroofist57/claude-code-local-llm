# Claude Code Local LLM

Use [Claude Code](https://docs.anthropic.com/en/docs/claude-code) as a coding agent harness for local LLMs (llama.cpp, vLLM, Ollama, etc.).

Claude Code is a powerful coding agent with tool use, MCP support, and multi-turn conversations — but it normally only talks to Anthropic's API. This wrapper lets you point it at any OpenAI-compatible local LLM server instead.

## What works

| Feature | Status | Notes |
|---|---|---|
| Tool use (Bash, Read, Write, Edit) | Works | Core tools load normally |
| MCP servers | Works | Requires `alwaysLoad: true` (see below) |
| Web search | Works | Via [Exa MCP](#web-search-with-exa) (replaces broken built-in search) |
| Monitor, SendMessage, TaskStop | Works | Loaded via `CLAUDE_CODE_UPFRONT_TOOLS` |
| Skills and rules | Works | Inherited from your Claude Code config |
| Session history / JSONL | Works | Same `~/.claude/projects/` as regular Claude Code |
| Effort controls | No effect | Passes through but local LLMs ignore thinking params |
| Extended thinking | No effect | `thinking_tokens` always 0 |

## What doesn't work

- **WebSearch / WebFetch** — Claude Code's built-in search tools are Anthropic server-side features that return empty results with local LLMs. This wrapper hides them and includes an [Exa MCP](#web-search-with-exa) replacement.
- **ToolSearch / deferred tool loading** — Claude Code's lazy tool loading returns tool references but doesn't inject schemas through local LLM proxies. Fixed by `alwaysLoad: true` on MCP servers and `CLAUDE_CODE_UPFRONT_TOOLS` for built-in tools.
- **Auto-mode permission classifier** — Anthropic-specific. Use interactive mode (approve/deny tool calls manually) or `--dangerously-skip-permissions` if you trust the model.

## Web search with Exa

Claude Code's built-in WebSearch and WebFetch are Anthropic server-side features — they accept requests from local LLMs but always return empty results. This wrapper hides them with `--disallowed-tools` and uses [Exa](https://exa.ai) as a drop-in replacement via MCP, providing:

- **`web_search_exa`** — search the web, get clean content
- **`web_fetch_exa`** — fetch any URL as clean markdown

Exa setup is optional — everything else works without it. If you leave `EXA_API_KEY` empty in your config, the LLM simply won't have web search.

To enable it, create a free account at [dashboard.exa.ai](https://dashboard.exa.ai) — no credit card required — which gives you **~2,500 free searches per month** (resets on the 1st). Add your key to `config` and run `install.sh` to apply.

## Quick start

```bash
git clone https://github.com/kangaroofist57/claude-code-local-llm.git
cd claude-code-local-llm
```

**Linux / macOS:**
```bash
bash install.sh        # first run creates a config file
nano config            # edit with your LLM settings
bash install.sh        # deploy your settings
claude-llm             # run it
```

**Windows (PowerShell):**
```powershell
powershell -ExecutionPolicy Bypass -File install.ps1    # first run creates a config file
notepad config                                          # edit with your LLM settings
powershell -ExecutionPolicy Bypass -File install.ps1    # deploy your settings
claude-llm                                              # run it
```

Edit `config` with your LLM server URL, model name, and optionally an [Exa API key](#web-search-with-exa). Run the installer again anytime you change it.

> **Windows note:** The installer adds `claude-llm` to your user PATH. You must **restart your system** (or sign out and back in) for the PATH change to take effect in all terminals. Until then, run it with the full path: `%USERPROFILE%\.config\claude-llm\claude-llm.cmd`. In PowerShell, use `claude-llm.cmd` (with the extension).

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed (`npm install -g @anthropic-ai/claude-code`)
- An OpenAI-compatible LLM server (llama.cpp, vLLM, Ollama, text-generation-inference, etc.)
- A model that supports tool/function calling

## How it works

`claude-llm` is a thin wrapper around `claude` that sets environment variables to redirect API calls to your local server:

| Env var | Purpose |
|---|---|
| `ANTHROPIC_BASE_URL` | Points to your LLM server |
| `ANTHROPIC_MODEL` | Model name for your server |
| `CLAUDE_CODE_MAX_CONTEXT_TOKENS` | Context window size |
| `CLAUDE_CODE_UPFRONT_TOOLS` | Loads Monitor, SendMessage, TaskStop without ToolSearch |
| `API_FORCE_IDLE_TIMEOUT=0` | Prevents timeout during long prompt processing |
| `CLAUDE_STREAM_IDLE_TIMEOUT_MS` | Stream idle timeout (default 5min is too short for large prompts) |

It also passes `--disallowed-tools WebSearch,WebFetch` and optionally loads [Exa](#web-search-with-exa) via `--mcp-config`.

## Key discoveries for local LLM compatibility

### MCP tools need `alwaysLoad: true`

Claude Code defers MCP tool schema loading behind a `ToolSearch` mechanism. With local LLMs, ToolSearch returns tool references (names only) but never injects the full parameter schemas. Adding `"alwaysLoad": true` to your MCP server config forces the full schemas into every prompt, bypassing ToolSearch entirely.

```json
{
  "mcpServers": {
    "my-server": {
      "command": "node",
      "args": ["my-server.js"],
      "alwaysLoad": true
    }
  }
}
```

### Built-in deferred tools need `CLAUDE_CODE_UPFRONT_TOOLS`

Some built-in tools (Monitor, SendMessage, TaskStop, WebSearch, WebFetch) are also deferred. The `CLAUDE_CODE_UPFRONT_TOOLS` environment variable is a comma-separated list of tool names to promote from deferred to directly callable:

```bash
export CLAUDE_CODE_UPFRONT_TOOLS=Monitor,SendMessage,TaskStop
```

### Timeouts need to be generous

Local LLMs on consumer hardware can take minutes to process a large prompt before the first token arrives. Claude Code's default stream idle timeout (5 minutes) will drop the connection. Set:

```bash
export API_FORCE_IDLE_TIMEOUT=0                    # no hard idle limit
export CLAUDE_STREAM_IDLE_TIMEOUT_MS=1800000       # 30 min stream idle
export CLAUDE_BYTE_STREAM_IDLE_TIMEOUT_MS=1800000  # 30 min byte stream idle
export API_TIMEOUT_MS=3600000                      # 1 hour total timeout
```

## Configuration

All settings live in one file: `config` in the repo root (created from `config.example` on first install, gitignored so it's never committed).

```bash
nano config            # change anything
bash install.sh        # deploy changes
```

**Linux / macOS:** The installer copies your config and the `claude-llm` script to `~/.config/claude-llm/` and `~/.local/bin/`.

**Windows:** The installer copies your config, script, and a `claude-llm.cmd` wrapper to `%USERPROFILE%\.config\claude-llm\` and optionally adds it to your PATH. To apply changes:

```powershell
notepad config                                          # edit config in the repo
powershell -ExecutionPolicy Bypass -File install.ps1    # redeploy
```

Changes take effect on the next `claude-llm` launch.

## Updating

```bash
cd claude-code-local-llm
git pull
bash install.sh
```

Your `config` is gitignored — `git pull` won't touch it. The installer deploys your existing config alongside any script updates.

## Uninstalling

```bash
bash uninstall.sh                        # Linux / macOS
powershell -File uninstall.ps1           # Windows
```

Removes the `claude-llm` script and optionally deletes your deployed config. Your regular Claude Code installation is not affected.

