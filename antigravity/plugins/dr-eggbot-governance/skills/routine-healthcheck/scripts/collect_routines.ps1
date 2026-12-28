$ErrorActionPreference = 'SilentlyContinue'
$sidecarsRoot = Join-Path $env:USERPROFILE '.gemini\config\sidecars'
$dataRoot = Join-Path $env:USERPROFILE '.gemini\antigravity\sidecar_data'

Write-Output "=== SCHEDULED AUTOMATIONS ==="
if (-not (Test-Path $sidecarsRoot)) {
  Write-Output "(none)"
  exit 0
}

$dirs = Get-ChildItem -Path $sidecarsRoot -Directory
if (-not $dirs) {
  Write-Output "(none)"
  exit 0
}

foreach ($d in $dirs) {
  $cfgPath = Join-Path $d.FullName 'sidecar.json'
  if (-not (Test-Path $cfgPath)) { continue }
  $cfg = Get-Content -Path $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($cfg.builtin -ne 'schedule') { continue }

  $cron = if ($cfg.args -and $cfg.args.Count -gt 0) { $cfg.args[0] } else { '(missing)' }
  $reuse = ($cfg.args -contains '--reuse-conversation')
  $prompt = if ($cfg.args -and $cfg.args.Count -gt 0) { $cfg.args[$cfg.args.Count - 1] } else { '' }
  $hasQuiet = $prompt -match '靜默|無異常|無需調整|無須調整|quiet|no-op'
  $grants = if ($cfg.agent_permissions -and $cfg.agent_permissions.access_grants) { $cfg.agent_permissions.access_grants -join '; ' } else { '(none)' }

  $logDir = Join-Path $dataRoot "$($d.Name)\logs"
  $latestLog = if (Test-Path $logDir) {
    Get-ChildItem -Path $logDir -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  } else { $null }
  $logInfo = if ($latestLog) { "$($latestLog.Name) ($($latestLog.LastWriteTime.ToString('yyyy-MM-dd HH:mm')))" } else { '(never run)' }

  Write-Output "- id=$($d.Name) | name=$($cfg.display_name)"
  Write-Output "  cron=$cron | reuseConversation=$reuse | quietRule=$hasQuiet | restart=$($cfg.restart_policy)"
  Write-Output "  grants=$grants"
  Write-Output "  latestLog=$logInfo"
}
