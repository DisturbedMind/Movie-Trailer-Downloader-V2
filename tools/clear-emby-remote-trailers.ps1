param(
    [Parameter(Mandatory = $true)]
    [string]$EmbyProgramData,

    [switch]$Apply,
    [switch]$IStoppedEmby
)

$ErrorActionPreference = "Stop"

$programData = (Resolve-Path -LiteralPath $EmbyProgramData).ProviderPath
$dbPath = Join-Path $programData "data\library.db"
$walPath = "$dbPath-wal"
$shmPath = "$dbPath-shm"

if (-not (Test-Path -LiteralPath $dbPath)) {
    throw "library.db not found at: $dbPath"
}

if (((Test-Path -LiteralPath $walPath) -or (Test-Path -LiteralPath $shmPath)) -and -not $IStoppedEmby) {
    throw "library.db-wal or library.db-shm exists. Stop Emby Server first, then rerun with -IStoppedEmby to confirm it is stopped."
}

if ($Apply -and -not $IStoppedEmby) {
    throw "Stop Emby Server first, then rerun with -IStoppedEmby -Apply. Editing library.db while Emby is running can corrupt the database."
}

$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) {
    throw "Python was not found on PATH. Install Python or run from the Movie Trailer Downloader environment."
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupPath = "$dbPath.remote-trailers-backup-$stamp"
$backupWalPath = "$walPath.remote-trailers-backup-$stamp"
$backupShmPath = "$shmPath.remote-trailers-backup-$stamp"
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) "emby-remote-trailers-$stamp"
$tempData = Join-Path $tempRoot "data"
$localDbPath = Join-Path $tempData "library.db"
$localWalPath = "$localDbPath-wal"
$localShmPath = "$localDbPath-shm"
New-Item -ItemType Directory -Force -Path $tempData | Out-Null

Copy-Item -LiteralPath $dbPath -Destination $localDbPath -Force
if (Test-Path -LiteralPath $walPath) {
    Copy-Item -LiteralPath $walPath -Destination $localWalPath -Force
}
if (Test-Path -LiteralPath $shmPath) {
    try {
        Copy-Item -LiteralPath $shmPath -Destination $localShmPath -Force
    } catch {
        Write-Host "Could not copy library.db-shm; this is usually harmless if Emby is stopped."
    }
}

$script = @'
import sqlite3
import sys
from pathlib import Path

db_path = Path(sys.argv[1])
apply = sys.argv[2].lower() == "true"

conn = sqlite3.connect(str(db_path))
cur = conn.cursor()
cur.execute("select count(*) from MediaItems where RemoteTrailers is not null and RemoteTrailers <> ''")
count = cur.fetchone()[0]
print(f"MediaItems with RemoteTrailers: {count}")

if not apply:
    cur.execute("""
        select Name, ProductionYear, Path, RemoteTrailers
        from MediaItems
        where RemoteTrailers is not null and RemoteTrailers <> ''
        limit 20
    """)
    for name, year, path, trailers in cur.fetchall():
        print(f"- {name} ({year or 'no year'}) | {path} | {trailers}")
    print("Dry run complete. Run again with -Apply to clear RemoteTrailers.")
    conn.close()
    raise SystemExit(0)

cur.execute("update MediaItems set RemoteTrailers = null where RemoteTrailers is not null and RemoteTrailers <> ''")
conn.commit()
try:
    cur.execute("pragma wal_checkpoint(TRUNCATE)")
except sqlite3.DatabaseError:
    pass
conn.close()
print(f"Cleared RemoteTrailers from {count} item(s).")
'@

$tempScript = [System.IO.Path]::GetTempFileName() + ".py"
Set-Content -LiteralPath $tempScript -Value $script -Encoding UTF8
try {
    & $python.Source $tempScript $localDbPath ([string][bool]$Apply)
    if ($LASTEXITCODE -ne 0) {
        throw "Python cleanup failed with exit code $LASTEXITCODE"
    }

    if ($Apply) {
        Copy-Item -LiteralPath $dbPath -Destination $backupPath -Force
        if (Test-Path -LiteralPath $walPath) {
            Copy-Item -LiteralPath $walPath -Destination $backupWalPath -Force
        }
        if (Test-Path -LiteralPath $shmPath) {
            try {
                Copy-Item -LiteralPath $shmPath -Destination $backupShmPath -Force
            } catch {
                Write-Host "Could not back up library.db-shm; continuing because the database and WAL were backed up."
            }
        }

        Copy-Item -LiteralPath $localDbPath -Destination $dbPath -Force
        Remove-Item -LiteralPath $walPath -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $shmPath -Force -ErrorAction SilentlyContinue
        Write-Host "Cleaned database copied back to: $dbPath"
        Write-Host "Backup written to: $backupPath"
        if (Test-Path -LiteralPath $backupWalPath) {
            Write-Host "WAL backup written to: $backupWalPath"
        }
    }
} finally {
    Remove-Item -LiteralPath $tempScript -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}
