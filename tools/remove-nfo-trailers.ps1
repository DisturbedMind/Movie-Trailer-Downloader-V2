param(
    [Parameter(Mandatory = $true)]
    [string]$Root,

    [string]$VideoId,
    [switch]$Apply,
    [switch]$NoBackup
)

$ErrorActionPreference = "Stop"

$resolvedRoot = Resolve-Path -LiteralPath $Root
$nfoFiles = Get-ChildItem -LiteralPath $resolvedRoot -Recurse -Filter "*.nfo" -File
$changed = 0
$trailerPattern = "(?ims)^[ \t]*<trailer>.*?</trailer>[ \t]*(\r?\n)?"
if ($VideoId) {
    $escapedVideoId = [regex]::Escape($VideoId)
    $trailerPattern = "(?ims)^[ \t]*<trailer>[^<]*video_id=$escapedVideoId[^<]*</trailer>[ \t]*(\r?\n)?"
}

foreach ($file in $nfoFiles) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    $updated = [regex]::Replace($text, $trailerPattern, "")
    if ($updated -eq $text) {
        continue
    }

    $changed++
    if (-not $Apply) {
        Write-Host "Would remove trailer tag from: $($file.FullName)"
        continue
    }

    if (-not $NoBackup) {
        Copy-Item -LiteralPath $file.FullName -Destination "$($file.FullName).bak" -Force
    }
    Set-Content -LiteralPath $file.FullName -Value $updated -NoNewline -Encoding UTF8
    Write-Host "Removed trailer tag from: $($file.FullName)"
}

if ($Apply) {
    Write-Host "Done. Updated $changed NFO file(s)."
    if (-not $NoBackup) {
        Write-Host "Backups were written as .nfo.bak files."
    }
} else {
    Write-Host "Dry run complete. $changed NFO file(s) contain trailer tags."
    Write-Host "Run again with -Apply to modify files."
}
