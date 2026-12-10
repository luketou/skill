# Install skill packages from this repo into Claude Code (Windows PowerShell 5.1+).
# Usage: .\install.ps1 [-DryRun] [all | matt pstack nature hpc ...]
# Env:   CLAUDE_CONFIG_DIR (default ~\.claude), SKILLS_DIR (default $CLAUDE_CONFIG_DIR\skills)
param(
    [switch]$DryRun,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Packages
)
$ErrorActionPreference = 'Stop'

$Repo = $PSScriptRoot
$Config = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$Skills = if ($env:SKILLS_DIR) { $env:SKILLS_DIR } else { Join-Path $Config 'skills' }
$Backup = Join-Path $Config ('skills-backup\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$All = @('matt', 'pstack', 'nature', 'hpc')
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Say([string]$Text) { if (-not $DryRun) { Write-Host $Text } }

function Invoke-Step([string]$Text, [scriptblock]$Action) {
    if ($DryRun) { Write-Host "  [dry-run] $Text" } else { & $Action }
}

# Move an existing file, folder or link aside before replacing it, so local edits are never lost.
function Backup-Item([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return }
    Invoke-Step "move $Path -> $Backup" {
        New-Item -ItemType Directory -Force $Backup | Out-Null
        Move-Item -LiteralPath $Path -Destination $Backup
    }
    Say "  backed up $(Split-Path $Path -Leaf) -> $Backup"
}

function Get-TreeHash([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return '' }
    $root = (Resolve-Path -LiteralPath $Path).Path
    (Get-ChildItem -LiteralPath $root -Recurse -File | Sort-Object FullName | ForEach-Object {
        $_.FullName.Substring($root.Length) + ':' + (Get-FileHash -LiteralPath $_.FullName).Hash
    }) -join "`n"
}

function Install-PstackConfig {
    $cfg = Join-Path $Repo 'pstack\config'
    $sheet = Join-Path $Config 'pstack-models.md'
    $claudeMd = Join-Path $Config 'CLAUDE.md'
    $src = Join-Path $cfg 'pstack-models.md'
    $same = (Test-Path $sheet) -and ((Get-FileHash $src).Hash -eq (Get-FileHash $sheet).Hash)
    if (-not $same) {
        Backup-Item $sheet
        Invoke-Step "copy pstack-models.md" { Copy-Item $src $sheet }
        Say "  installed pstack-models.md"
    }
    $text = if (Test-Path $claudeMd) { [IO.File]::ReadAllText($claudeMd) } else { '' }
    $link = '@' + ($sheet -replace '\\', '/')
    if (-not $text.Contains($link)) {
        Invoke-Step "append $link to CLAUDE.md" { [IO.File]::AppendAllText($claudeMd, "`n$link`n", $Utf8) }
        Say "  linked pstack-models.md from CLAUDE.md"
    }
    if (-not $text.Contains('# Issues and grilling')) {
        $rules = [IO.File]::ReadAllText((Join-Path $cfg 'CLAUDE.issues-and-grilling.md'))
        Invoke-Step "append issue/grilling rules to CLAUDE.md" { [IO.File]::AppendAllText($claudeMd, "`n$rules", $Utf8) }
        Say "  added issue/grilling rules to CLAUDE.md"
    }
}

function Install-Package([string]$Pkg) {
    $dir = Join-Path $Repo $Pkg
    if (-not (Test-Path $dir -PathType Container)) { throw "unknown package: $Pkg (choose from: $($All -join ' '))" }
    Write-Host "== $Pkg"
    foreach ($skill in Get-ChildItem $dir -Directory) {
        if (-not (Test-Path (Join-Path $skill.FullName 'SKILL.md'))) { continue }
        $dest = Join-Path $Skills $skill.Name
        if ((Get-TreeHash $skill.FullName) -eq (Get-TreeHash $dest)) { Write-Host "  up to date $($skill.Name)"; continue }
        Backup-Item $dest
        Invoke-Step "copy $($skill.Name)" { Copy-Item $skill.FullName $Skills -Recurse }
        Say "  installed $($skill.Name)"
    }
    if ($Pkg -eq 'pstack') { Install-PstackConfig }
}

if (-not $Packages -or $Packages -contains 'all') { $Packages = $All }
Invoke-Step "create $Skills" { New-Item -ItemType Directory -Force $Skills | Out-Null }
foreach ($p in $Packages) { Install-Package $p }

Write-Host ''
Write-Host "Done. Skills in $Skills. Start a new Claude Code session (or /reload-plugins) to load them."
if ($Packages -contains 'pstack') {
    Write-Host 'pstack package also needs:'
    Write-Host '  /plugin marketplace add michael-denyer/pstack-claude  then  /plugin install pstack@pstack-claude'
    Write-Host "  academic-humanizer in $Skills (used by issue-style)"
}
