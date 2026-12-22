<#
    deploy-probe.ps1 - Deploy AltStableSyncProbe, a ForeverProbe module (#85).

    One call to the ForeverProbe checkout's own deploy.ps1 -Module (..\ForeverProbe, or
    $env:FOREVERPROBE; #125). It checks the module (its TOC's files, luac -p), deploys the
    host, then copies only what the TOC lists, stamps the copied TOC with ## X-FP-Commit,
    lints the globals and removes files the TOC no longer lists. A refusal copies nothing.
    legacy\, the old /syncprobe kept for porting, is never listed, so never deployed (its
    TOC has the same folder and SavedVariables names).

    Never packaged: it lives under Tools/, which .pkgmeta ignores, and
    Tools/deploy.ps1 never copies it.

    Usage:
        pwsh Tools/deploy-probe.ps1
        pwsh Tools/deploy-probe.ps1 -AddOnsPath "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns"
    Then /reload in game and /fp steps sync stress.
#>

param(
    [string]$AddOnsPath = "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns"
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$ForeverProbe = if ($env:FOREVERPROBE) { $env:FOREVERPROBE } else { Join-Path (Split-Path -Parent $RepoRoot) "ForeverProbe" }

if (-not (Test-Path -LiteralPath $AddOnsPath)) { Write-Error "AddOns path not found: $AddOnsPath"; exit 1 }
$hostDeploy = Join-Path $ForeverProbe "Tools\deploy.ps1"
if (-not (Test-Path -LiteralPath $hostDeploy)) {
    Write-Error "ForeverProbe checkout not found at $ForeverProbe (or set `$env:FOREVERPROBE)"; exit 1
}
# A checkout from before ForeverProbe#47 has no -Module: it would deploy only
# the host and exit 0 (GlassPanel's deploy has the same guard).
if (-not (Get-Command -Name $hostDeploy).Parameters.ContainsKey("Module")) {
    Write-Error "ForeverProbe at $ForeverProbe has no deploy.ps1 -Module (ForeverProbe#47): update that checkout"; exit 1
}
& pwsh -NoProfile -File $hostDeploy -AddOnsPath $AddOnsPath -Module (Join-Path $RepoRoot "Tools\AltStableSyncProbe")
if ($LASTEXITCODE -ne 0) { Write-Error "probe deploy refused (AltStableSyncProbe)"; exit 1 }
Write-Host "In game: /console scriptErrors 1, /reload, then /fp steps sync stress (or /fp sync for the commands)." -ForegroundColor Yellow
