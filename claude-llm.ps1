# Claude Code wrapper for local LLMs (Windows).
# Reads config from ~\.config\claude-llm\config

$ConfigDir = "$env:USERPROFILE\.config\claude-llm"
$ConfigFile = "$ConfigDir\config"
$ExaConfig = "$ConfigDir\exa.json"

if (-not (Test-Path $ConfigFile)) {
    Write-Host "Error: No config found at $ConfigFile"
    Write-Host "Run install.ps1 first, or copy config.example to $ConfigFile"
    exit 1
}

Get-Content $ConfigFile | ForEach-Object {
    if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
    if ($_ -match '^([^=]+)=(.*)$') {
        Set-Variable -Name $matches[1].Trim() -Value $matches[2].Trim()
    }
}

$env:ANTHROPIC_BASE_URL = $LLM_BASE_URL
$env:ANTHROPIC_AUTH_TOKEN = "local"
$env:ANTHROPIC_MODEL = $LLM_MODEL
$env:ANTHROPIC_DEFAULT_HAIKU_MODEL = $LLM_MODEL
$env:CLAUDE_CODE_MAX_CONTEXT_TOKENS = $LLM_CONTEXT_TOKENS
$env:CLAUDE_CODE_MAX_OUTPUT_TOKENS = $LLM_MAX_OUTPUT_TOKENS
$env:CLAUDE_CODE_ATTRIBUTION_HEADER = "0"
$env:CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"
$env:API_TIMEOUT_MS = $API_TIMEOUT_MS
$env:API_FORCE_IDLE_TIMEOUT = "0"
$env:CLAUDE_STREAM_IDLE_TIMEOUT_MS = $STREAM_IDLE_TIMEOUT_MS
$env:CLAUDE_BYTE_STREAM_IDLE_TIMEOUT_MS = $STREAM_IDLE_TIMEOUT_MS
$env:CLAUDE_CODE_DISABLE_TERMINAL_TITLE = "1"
$env:CLAUDE_CODE_ENABLE_AWAY_SUMMARY = "0"
$env:CLAUDE_CODE_UPFRONT_TOOLS = "Monitor,SendMessage,TaskStop"

$McpArgs = @()
if (Test-Path $ExaConfig) {
    $McpArgs += "--mcp-config", $ExaConfig
}

& claude --disallowed-tools WebSearch,WebFetch,Workflow,ToolSearch @McpArgs @args
