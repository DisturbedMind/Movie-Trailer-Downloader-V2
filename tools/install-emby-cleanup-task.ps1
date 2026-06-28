param(
    [Parameter(Mandatory = $true)]
    [string]$EmbyProgramData,

    [string]$TaskName = "Movie Trailer Downloader - Clear Emby Remote Trailers",
    [string]$ServiceName = "Emby",
    [datetime]$At = "02:00",
    [int]$TimeoutSeconds = 180
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$runner = Join-Path $scriptRoot "run-emby-remote-trailer-cleanup.ps1"

if (-not (Test-Path -LiteralPath $runner)) {
    throw "Runner script not found: $runner"
}

if (-not (Test-Path -LiteralPath $EmbyProgramData)) {
    throw "Emby programdata path not found: $EmbyProgramData"
}

$currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principalCheck = New-Object Security.Principal.WindowsPrincipal($currentIdentity)
if (-not $principalCheck.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run this PowerShell window as Administrator to register a SYSTEM scheduled task."
}

$argument = @(
    "-NoProfile",
    "-ExecutionPolicy", "Bypass",
    "-File", "`"$runner`"",
    "-Server", "`".`"",
    "-ServiceName", "`"$ServiceName`"",
    "-EmbyProgramData", "`"$EmbyProgramData`"",
    "-TimeoutSeconds", "$TimeoutSeconds"
) -join " "

$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $argument
$trigger = New-ScheduledTaskTrigger -Daily -At $At
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit (New-TimeSpan -Hours 2)

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $action `
    -Trigger $trigger `
    -Principal $principal `
    -Settings $settings `
    -Description "Stops Emby, clears MediaItems.RemoteTrailers, starts Emby, and verifies the service is running." `
    -Force | Out-Null

Write-Host "Scheduled task registered: $TaskName"
Write-Host "Runs daily at: $($At.ToString('HH:mm'))"
Write-Host "Runs as: SYSTEM"
Write-Host "Emby programdata: $EmbyProgramData"
Write-Host ""
Write-Host "To test it manually:"
Write-Host "    Start-ScheduledTask -TaskName `"$TaskName`""
Write-Host ""
Write-Host "To inspect it:"
Write-Host "    Get-ScheduledTask -TaskName `"$TaskName`""
