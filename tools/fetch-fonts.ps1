<#
.SYNOPSIS
    Download the 4 OFL fonts from Google Fonts for Beatsheet.

.DESCRIPTION
    Fetches Archivo Black, Space Grotesk Bold, Work Sans Medium, and IBM Plex Mono
    SemiBold from Google Fonts, saving them to .\fonts\ for use by make-card.ps1.
    Skips files that already exist; re-run to refresh.

.PARAMETER FontDir
    Output directory for fonts. Defaults to .\fonts

.EXAMPLE
    .\tools\fetch-fonts.ps1
#>
param(
    [string]$FontDir = "$PSScriptRoot\..\fonts"
)

$ErrorActionPreference = "Stop"

# Ensure fonts directory exists
if (-not (Test-Path $FontDir)) {
    New-Item -ItemType Directory -Path $FontDir | Out-Null
}

$fonts = @(
    @{
        name = "ArchivoBlack-Regular.ttf"
        url  = "https://github.com/Omnibus-Type/Archivo/raw/master/fonts/ttf/ArchivoBlack-Regular.ttf"
        desc = "Archivo Black (display)"
    },
    @{
        name = "SpaceGrotesk-Bold.ttf"
        url  = "https://github.com/floriankarsten/space-grotesk/raw/master/fonts/static/SpaceGrotesk-Bold.ttf"
        desc = "Space Grotesk Bold (wordmark)"
    },
    @{
        name = "WorkSans-Medium.ttf"
        url  = "https://github.com/weissich/work-sans/raw/master/fonts/static/WorkSans-Medium.ttf"
        desc = "Work Sans Medium (body)"
    },
    @{
        name = "IBMPlexMono-SemiBold.ttf"
        url  = "https://github.com/IBM/plex/raw/master/IBM%20Plex%20Mono/fonts/split/IBMPlexMono-SemiBold.ttf"
        desc = "IBM Plex Mono SemiBold (mono)"
    }
)

$downloaded = 0
$skipped = 0
$failed = 0

foreach ($font in $fonts) {
    $outPath = Join-Path $FontDir $font.name

    if (Test-Path $outPath) {
        Write-Host "  [OK]  $($font.desc) already present" -ForegroundColor Green
        $skipped++
        continue
    }

    Write-Host "  [FETCH] Downloading $($font.desc)..." -ForegroundColor Cyan
    try {
        $ProgressPreference = "SilentlyContinue"
        Invoke-WebRequest -Uri $font.url -OutFile $outPath -TimeoutSec 30

        # Verify file is non-empty (failed downloads sometimes still create 0-byte files)
        $size = (Get-Item $outPath).Length
        if ($size -lt 10000) {
            throw "Downloaded file too small ($size bytes); likely corrupted"
        }

        $sizeKb = [math]::Round($size/1024, 1)
        Write-Host "        -> $outPath ($sizeKb KB)" -ForegroundColor Green
        $downloaded++
    } catch {
        Write-Host "  [FAIL] Failed to download $($font.desc)" -ForegroundColor Red
        Write-Host "        Error: $_" -ForegroundColor Red
        Remove-Item $outPath -ErrorAction SilentlyContinue
        $failed++
    }
}

Write-Host ""
Write-Host "Summary:" -ForegroundColor Cyan
Write-Host "  Downloaded: $downloaded"
Write-Host "  Skipped:    $skipped"
if ($failed -gt 0) {
    Write-Host "  Failed:     $failed" -ForegroundColor Red
    exit 1
}

if ($downloaded -eq 0 -and $skipped -eq 4) {
    Write-Host ""
    Write-Host "All fonts ready [OK]" -ForegroundColor Green
} elseif ($failed -eq 0) {
    Write-Host ""
    Write-Host "Fonts ready [OK]" -ForegroundColor Green
}
