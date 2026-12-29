# Install claude-llm: Claude Code wrapper for local LLMs (Windows).

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigDir = "$env:USERPROFILE\.config\claude-llm"
$LocalConfig = "$ScriptDir\config"

Write-Host "=== Claude Code Local LLM Setup ==="
Write-Host ""

# First run: create local config from example
if (-not (Test-Path $LocalConfig)) {
    Copy-Item "$ScriptDir\config.example" $LocalConfig
    Write-Host "Created config file. Edit it with your LLM settings:"
    Write-Host "  $LocalConfig"
    Write-Host ""
    Write-Host "Then run install.ps1 again to apply."
    exit 0
}

# Read config
$Config = @{}
Get-Content $LocalConfig | ForEach-Object {
    if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
    if ($_ -match '^([^=]+)=(.*)$') {
        $Config[$matches[1].Trim()] = $matches[2].Trim()
    }
}

# Validate required fields
if (-not $Config['LLM_BASE_URL'] -or -not $Config['LLM_MODEL']) {
    Write-Host "Error: LLM_BASE_URL and LLM_MODEL are required in config."
    Write-Host "Edit: $LocalConfig"
    exit 1
}
if ($Config['LLM_MODEL'] -eq 'my-model') {
    Write-Host "Error: LLM_MODEL is still set to 'my-model'. Update it in config."
    Write-Host "Edit: $LocalConfig"
    exit 1
}

# Deploy config
New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
Copy-Item $LocalConfig "$ConfigDir\config" -Force
Write-Host "Config deployed to $ConfigDir\config"

# Copy the wrapper script
Copy-Item "$ScriptDir\claude-llm.ps1" "$ConfigDir\claude-llm.ps1" -Force
Write-Host "Installed claude-llm.ps1 to $ConfigDir\claude-llm.ps1"

# Generate exa.json if key is set
if ($Config['EXA_API_KEY']) {
    $ExaJson = @{
        mcpServers = @{
            exa = @{
                type = "http"
                url = "https://mcp.exa.ai/mcp"
                headers = @{
                    "x-api-key" = $Config['EXA_API_KEY']
                }
                alwaysLoad = $true
            }
        }
    } | ConvertTo-Json -Depth 4
    Set-Content -Path "$ConfigDir\exa.json" -Value $ExaJson -Encoding UTF8
    Write-Host "Exa MCP config deployed (API key set)"
} else {
    Remove-Item "$ConfigDir\exa.json" -ErrorAction SilentlyContinue
    Write-Host "Exa MCP skipped (no EXA_API_KEY in config)"
}

# Create a claude-llm.cmd wrapper for easy PATH access
$CmdWrapper = "@echo off`r`npowershell -ExecutionPolicy Bypass -File `"$ConfigDir\claude-llm.ps1`" %*"
Set-Content -Path "$ConfigDir\claude-llm.cmd" -Value $CmdWrapper -Encoding ASCII
Write-Host "Created claude-llm.cmd wrapper"

# Check if config dir is in PATH
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$ConfigDir*") {
    Write-Host ""
    $AddPath = Read-Host "Add $ConfigDir to your PATH? [y/N]"
    if ($AddPath -match '^[yY]$') {
        [Environment]::SetEnvironmentVariable("Path", "$UserPath;$ConfigDir", "User")
        $env:Path = "$env:Path;$ConfigDir"
        Write-Host "Added to PATH (restart your terminal for it to take effect)"
    } else {
        Write-Host "Skipped. Run claude-llm with:"
        Write-Host "  powershell -File $ConfigDir\claude-llm.ps1"
        Write-Host "Or add $ConfigDir to your PATH manually."
    }
}

Write-Host ""
Write-Host "=== Done ==="
Write-Host ""
Write-Host "Usage:"
Write-Host "  claude-llm                    # interactive session"
Write-Host "  claude-llm -p 'hello'         # one-shot prompt"
Write-Host "  claude-llm --resume <id>      # resume a session"
Write-Host ""
Write-Host "To change settings, edit $LocalConfig and run install.ps1 again."
