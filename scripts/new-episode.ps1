<#
.SYNOPSIS
  Scaffold a new <CHARACTER> episode folder from the template.

.EXAMPLE
  .\scripts\new-episode.ps1 -Id S01E04 -Slug the-customer -Title "The Customer"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Id,
    [Parameter(Mandatory)][string]$Slug,
    [string]$Title = ""
)

$ErrorActionPreference = 'Stop'
$root     = Split-Path -Parent $PSScriptRoot
$template = Join-Path $root 'episodes\_template'
$dest     = Join-Path $root "episodes\$Id-$Slug"

if (Test-Path $dest) {
    Write-Error "Episode folder already exists: $dest"
}
if (-not $Title) { $Title = (Get-Culture).TextInfo.ToTitleCase($Slug -replace '-', ' ') }

Copy-Item $template $dest -Recurse
New-Item -ItemType Directory -Force -Path (Join-Path $dest 'prompts') | Out-Null

# Substitute <ID> and <Title> placeholders in the copied markdown/toml files
Get-ChildItem $dest -File -Include *.md, *.toml -Recurse | ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    $content = $content -replace '<ID>', $Id -replace '<Title>', $Title
    Set-Content -Path $_.FullName -Value $content -Encoding utf8
}

Write-Host "Created $dest" -ForegroundColor Green
Write-Host ""
Write-Host "Next:" -ForegroundColor Cyan
Write-Host "  1. Fill in script.md   (logline, beat, the button)"
Write-Host "  2. Break it into shotlist.md as 8-second beats, one action each"
Write-Host "  3. Copy the frozen prompt blocks - never retype them from memory"
Write-Host "  4. gflow movie run `"$dest\movie.toml`" --dry-run"
