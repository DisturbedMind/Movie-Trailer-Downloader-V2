param(
    [string]$Server = "192.168.137.110",
    [string]$ServiceName = "Emby",
    [string]$EmbyProgramData = "\\192.168.137.110\embyserver\programdata",
    [int]$TimeoutSeconds = 180
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$cleanupScript = Join-Path $scriptRoot "clear-emby-remote-trailers.ps1"

if (-not (Test-Path -LiteralPath $cleanupScript)) {
    throw "Cleanup helper not found: $cleanupScript"
}

function Get-RemoteServiceState {
    param(
        [string]$TargetServer,
        [string]$TargetService
    )

    if ($TargetServer -in @(".", "localhost", "127.0.0.1", $env:COMPUTERNAME)) {
        $output = & sc.exe query $TargetService 2>&1
    } else {
        $output = & sc.exe "\\$TargetServer" query $TargetService 2>&1
    }
    if ($LASTEXITCODE -ne 0) {
        throw "Could not query service '$TargetService' on '$TargetServer': $output"
    }

    $stateLine = $output | Where-Object { $_ -match "STATE\s+:" } | Select-Object -First 1
    if (-not $stateLine) {
        throw "Could not read service state for '$TargetService' on '$TargetServer'."
    }

    if ($stateLine -match "STATE\s+:\s+\d+\s+(\w+)") {
        return $Matches[1].ToUpperInvariant()
    }

    throw "Unrecognized service state line: $stateLine"
}

function Invoke-ServiceControl {
    param(
        [string]$TargetServer,
        [string]$TargetService,
        [string]$Action
    )

    if ($TargetServer -in @(".", "localhost", "127.0.0.1", $env:COMPUTERNAME)) {
        & sc.exe $Action $TargetService
    } else {
        & sc.exe "\\$TargetServer" $Action $TargetService
    }
}

function Wait-RemoteServiceState {
    param(
        [string]$TargetServer,
        [string]$TargetService,
        [string]$WantedState,
        [int]$Timeout
    )

    $deadline = (Get-Date).AddSeconds($Timeout)
    do {
        $state = Get-RemoteServiceState -TargetServer $TargetServer -TargetService $TargetService
        Write-Host "$TargetService state: $state"
        if ($state -eq $WantedState) {
            return
        }
        Start-Sleep -Seconds 2
    } while ((Get-Date) -lt $deadline)

    throw "Timed out waiting for '$TargetService' to reach '$WantedState'. Last state: $state"
}

$cleanupError = $null

try {
    $state = Get-RemoteServiceState -TargetServer $Server -TargetService $ServiceName
    if ($state -ne "STOPPED") {
        Write-Host "Stopping $ServiceName on $Server..."
        Invoke-ServiceControl -TargetServer $Server -TargetService $ServiceName -Action "stop" | Out-Host
        Wait-RemoteServiceState -TargetServer $Server -TargetService $ServiceName -WantedState "STOPPED" -Timeout $TimeoutSeconds
    } else {
        Write-Host "$ServiceName is already stopped."
    }

    Write-Host "Clearing Emby RemoteTrailers..."
    & powershell -NoProfile -ExecutionPolicy Bypass -File $cleanupScript -EmbyProgramData $EmbyProgramData -IStoppedEmby -Apply
    if ($LASTEXITCODE -ne 0) {
        throw "RemoteTrailers cleanup failed with exit code $LASTEXITCODE."
    }
} catch {
    $cleanupError = $_
} finally {
    try {
        $state = Get-RemoteServiceState -TargetServer $Server -TargetService $ServiceName
        if ($state -ne "RUNNING") {
            Write-Host "Starting $ServiceName on $Server..."
            Invoke-ServiceControl -TargetServer $Server -TargetService $ServiceName -Action "start" | Out-Host
            Wait-RemoteServiceState -TargetServer $Server -TargetService $ServiceName -WantedState "RUNNING" -Timeout $TimeoutSeconds
        } else {
            Write-Host "$ServiceName is already running."
        }
    } catch {
        Write-Error $_
        if ($cleanupError) {
            Write-Error "Cleanup also failed earlier: $cleanupError"
        }
        throw
    }
}

if ($cleanupError) {
    throw $cleanupError
}

Write-Host "Done. Emby is running and RemoteTrailers cleanup has completed."
