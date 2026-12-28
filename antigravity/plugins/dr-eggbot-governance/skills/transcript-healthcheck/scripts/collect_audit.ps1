param(
  [int]$Hours = 24
)

$ErrorActionPreference = 'SilentlyContinue'
$cutoff = (Get-Date).AddHours(-$Hours)
$brainRoot = Join-Path $env:USERPROFILE '.gemini\antigravity\brain'
$pluginsRoot = Join-Path $env:USERPROFILE '.gemini\config\plugins'

Write-Output "=== RECENT TRANSCRIPTS (last ${Hours}h) ==="
if (Test-Path $brainRoot) {
  $logs = Get-ChildItem -Path $brainRoot -Directory | ForEach-Object {
    $f = Join-Path $_.FullName '.system_generated\logs\transcript.jsonl'
    if (Test-Path $f) { Get-Item $f }
  } | Where-Object { $_.LastWriteTime -ge $cutoff } | Sort-Object LastWriteTime -Descending | Select-Object -First 10

  if (-not $logs) {
    Write-Output "(none)"
  } else {
    foreach ($log in $logs) {
      $convId = Split-Path (Split-Path (Split-Path (Split-Path $log.FullName -Parent) -Parent) -Parent) -Leaf
      $lineCount = (Get-Content -Path $log.FullName -Encoding UTF8).Count
      Write-Output "- conv=$convId updated=$($log.LastWriteTime.ToString('yyyy-MM-dd HH:mm')) lines=$lineCount path=$($log.FullName)"
    }
  }
} else {
  Write-Output "(brain directory not found)"
}

Write-Output ""
Write-Output "=== GLOBAL PLUGINS: RULES & AGENTS ==="
if (Test-Path $pluginsRoot) {
  Get-ChildItem -Path $pluginsRoot -Directory | ForEach-Object {
    $pName = $_.Name
    $ruleFiles = Get-ChildItem -Path (Join-Path $_.FullName 'rules') -Filter '*.md' -File
    foreach ($rf in $ruleFiles) {
      $lc = (Get-Content -Path $rf.FullName -Encoding UTF8).Count
      Write-Output "- rule plugin=$pName file=$($rf.Name) lines=$lc path=$($rf.FullName)"
    }
    $agentFiles = Get-ChildItem -Path (Join-Path $_.FullName 'agents') -Filter '*.md' -File
    foreach ($af in $agentFiles) {
      $raw = Get-Content -Path $af.FullName -Raw -Encoding UTF8
      $hasAnti = $raw -match 'Anti-Jobs'
      $hasSub = $raw -match '(?m)^subagent:\s*true'
      $toolsLine = ([regex]::Match($raw, '(?m)^tools:.*$')).Value
      Write-Output "- agent plugin=$pName file=$($af.Name) subagent=$hasSub antiJobs=$hasAnti $toolsLine path=$($af.FullName)"
    }
  }
} else {
  Write-Output "(plugins directory not found)"
}
