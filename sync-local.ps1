# 快速将本仓库技能同步到本机 .agents\skills 与 .codex\skills
$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "Syncing local skills from $RepoRoot ..." -ForegroundColor Cyan
gh skill install $RepoRoot --all --from-local --agent universal --scope user --force
gh skill install $RepoRoot --all --from-local --dir "$HOME\.codex\skills" --force
Write-Host "Done! Installed skills:" -ForegroundColor Green
gh skill list
