# Installs the manifest in this working copy with Scoop and runs the binary.
# Needs Windows and the network. Installs Scoop first if it is missing
# (as CI runners need), and removes modelctl again afterwards.
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$manifest = Join-Path $root 'bucket\modelctl.json'
$want = (Get-Content $manifest -Raw | ConvertFrom-Json).version

if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    Invoke-Expression "& {$(Invoke-RestMethod get.scoop.sh)} -RunAsAdmin"
    $env:PATH = "$env:USERPROFILE\scoop\shims;$env:PATH"
}

scoop install $manifest
if ($LASTEXITCODE -ne 0) { throw "scoop install failed" }
try {
    $got = (& modelctl version | Out-String).Trim()
    if ($got -notmatch [regex]::Escape($want)) {
        throw "modelctl version printed '$got', expected it to contain '$want'"
    }
    Write-Host "ok: installed modelctl $got"
}
finally {
    scoop uninstall modelctl | Out-Null
}
