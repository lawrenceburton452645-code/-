<#
.SYNOPSIS
  Scans all local CapCut Desktop drafts and Cache\music to automatically build/refresh sfx_catalog.json.
  Run this once on a new machine (or whenever you download new CapCut SFX) so apply_pro_edits.ps1 can rotate them.
#>
$ErrorActionPreference = "Stop"
$draftRoots = @()
if ($env:CAPCUT_DRAFT_ROOT -and (Test-Path $env:CAPCUT_DRAFT_ROOT)) { $draftRoots += $env:CAPCUT_DRAFT_ROOT }
if (Test-Path "D:\CapCut Drafts") { $draftRoots += "D:\CapCut Drafts" }
$defaultRoot = Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft"
if (Test-Path $defaultRoot) { $draftRoots += $defaultRoot }
$draftRoots = $draftRoots | Select-Object -Unique
$outPath   = Join-Path (Split-Path $PSScriptRoot -Parent) "sfx_catalog.json"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$pain   = New-Object System.Collections.ArrayList
$payoff = New-Object System.Collections.ArrayList
$wow    = New-Object System.Collections.ArrayList
$seen   = @{}

foreach ($draftRoot in $draftRoots) {
  Get-ChildItem $draftRoot -Directory | ForEach-Object {
    $files = @()
    $rootDc = Join-Path $_.FullName "draft_content.json"
    if (Test-Path $rootDc) { $files += $rootDc }
    $tlRoot = Join-Path $_.FullName "Timelines"
    if (Test-Path $tlRoot) {
      Get-ChildItem $tlRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $tdc = Join-Path $_.FullName "draft_content.json"
        if (Test-Path $tdc) { $files += $tdc }
      }
    }
    foreach ($f in $files) {
      try {
        $dc = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
        foreach ($a in $dc.materials.audios) {
          if ($a.path -and ($a.name -notmatch 'vo_|voiceover') -and (Test-Path $a.path)) {
            $fi = Get-Item $a.path -ErrorAction SilentlyContinue
            if ($fi -and $fi.Length -lt 400KB) {
              $key = $a.path.ToLower()
              if (-not $seen.ContainsKey($key)) {
                $seen[$key] = $true
                $entry = [ordered]@{
                  name = $a.name
                  path = ($a.path -replace '\\','/')
                  durationUs = [int64](if ($a.duration) { $a.duration } else { 800000 })
                }
                if ($a.name -match '错误|Wrong|buzz|fail|尖叫|error') { [void]$pain.Add($entry) }
                elseif ($a.name -match '正确|Right|ding|pop|success') { [void]$payoff.Add($entry) }
                else { [void]$wow.Add($entry) }
              }
            }
          }
        }
      } catch {}
    }
  }
}

$catalog = [ordered]@{
  pain   = $pain.ToArray()
  payoff = $payoff.ToArray()
  wow    = $wow.ToArray()
}
[System.IO.File]::WriteAllText($outPath, ($catalog | ConvertTo-Json -Depth 5), $utf8NoBom)
Write-Output ("SFX CATALOG UPDATED: pain=$($pain.Count), payoff=$($payoff.Count), wow=$($wow.Count) -> $outPath")
