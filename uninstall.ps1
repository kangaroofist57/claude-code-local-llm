# Uninstall claude-llm (Windows).

$ConfigDir = "$env:USERPROFILE\.config\claude-llm"

Write-Host "=== Uninstall Claude Code Local LLM ==="
Write-Host ""

if (Test-Path $ConfigDir) {
    # Remove from PATH if present
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($UserPath -like "*$ConfigDir*") {
        $NewPath = ($UserPath -split ";" | Where-Object { $_ -ne $ConfigDir }) -join ";"
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
        Write-Host "Removed $ConfigDir from PATH"
    }

    $Remove = Read-Host "Remove config at $ConfigDir? [y/N]"
    if ($Remove -match '^[yY]$') {
        Remove-Item -Recurse -Force $ConfigDir
        Write-Host "Removed $ConfigDir"
    } else {
        Write-Host "Kept $ConfigDir"
    }
} else {
    Write-Host "Nothing to remove — $ConfigDir not found"
}

Write-Host ""
Write-Host "Done. Claude Code itself is not affected."
