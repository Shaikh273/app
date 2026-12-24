$ErrorActionPreference = "Stop"

$indexPath = Join-Path $PSScriptRoot "index.html"
if (-not (Test-Path -LiteralPath $indexPath -PathType Leaf)) {
  throw "Could not find index.html next to this script: $indexPath"
}

Write-Host "Schedule the portrait to open once. Use your computer's local time."
$timeText = (Read-Host "Date and time (YYYY-MM-DD HH:mm or HH:mm:ss)").Trim().TrimEnd([char]92)
$runAt = [DateTime]::MinValue
$valid = [DateTime]::TryParseExact(
  $timeText,
  [string[]]@("yyyy-MM-dd HH:mm", "yyyy-MM-dd HH:mm:ss"),
  [Globalization.CultureInfo]::InvariantCulture,
  [Globalization.DateTimeStyles]::AssumeLocal,
  [ref]$runAt
)
if (-not $valid) {
  throw "Enter the date and time as YYYY-MM-DD HH:mm or YYYY-MM-DD HH:mm:ss, for example 2026-12-24 20:30:00."
}
if ($runAt -le (Get-Date)) {
  throw "That date and time has passed. Current local time is $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')). Enter a future local date and time."
}

$taskName = "ASCII Portrait One-Time Launch"
$existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existingTask) {
  $replace = Read-Host "A portrait launch is already scheduled. Replace it? (Y/N)"
  if ($replace -notin @("Y", "y")) {
    Write-Host "No changes made."
    exit 0
  }
}

$action = New-ScheduledTaskAction `
  -Execute (Join-Path $env:WINDIR "explorer.exe") `
  -Argument ('"{0}"' -f $indexPath)
$trigger = New-ScheduledTaskTrigger -Once -At $runAt
$principal = New-ScheduledTaskPrincipal `
  -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) `
  -LogonType Interactive `
  -RunLevel Limited
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable

Register-ScheduledTask `
  -TaskName $taskName `
  -Action $action `
  -Trigger $trigger `
  -Principal $principal `
  -Settings $settings `
  -Description "Opens the local Animated ASCII Portrait page once at the configured time." `
  -Force | Out-Null

Write-Host "Scheduled to open $indexPath at $($runAt.ToString('yyyy-MM-dd HH:mm'))."
Write-Host "Keep Windows on and your account signed in at that time."