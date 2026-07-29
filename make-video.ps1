<#
.SYNOPSIS
    Build a faceless video: a slideshow of images/cards timed to a voiceover.

.DESCRIPTION
    Put your images (png/jpg/jpeg/webp) and ONE voiceover audio file
    (mp3/wav/m4a/aac/flac) into a folder. Each image is scaled to 1080p and shown
    for an equal slice of the voiceover (or a fixed length, or per a cue sheet).
    The voiceover is laid on top and the result exported as a 1920x1080 mp4.

.PARAMETER InputDir
    Folder containing the images and the voiceover. Defaults to .\input

.PARAMETER Output
    Output file path. Defaults to .\output.mp4

.PARAMETER SecondsPerImage
    Fixed seconds per image. If omitted, images are spread evenly across the voiceover.
    Ignored when -Cues is given.

.PARAMETER KenBurns
    Add a subtle slow zoom to each image (the classic faceless-video motion).

.PARAMETER Crossfade
    Seconds of crossfade between images (default 0 = hard cuts). e.g. 0.5

.PARAMETER Transition
    xfade transition name when -Crossfade > 0 (default "fade"). e.g. fade, dissolve, wipeleft.

.PARAMETER Cues
    Path to a cue sheet that controls image order and timing. One line per visual:
        0:03   frame.png               # explicit start time (mm:ss, m:ss.ms, or raw seconds)
        ~phrase  frame.png             # phrase: synced to the voiceover via faster-whisper (WSL)
    Key and filename are separated by 2+ spaces or a tab. Lines starting with # are comments.
    Overrides -SecondsPerImage and the natural-sort image discovery.

.PARAMETER WslDistro
    WSL distribution for phrase sync (default: Debian). Only used if -Cues contains phrases.

.PARAMETER Fps
    Output frame rate. Default 30.

.EXAMPLE
    .\make-video.ps1
    .\make-video.ps1 -SecondsPerImage 5 -KenBurns -Crossfade 0.5
    .\make-video.ps1 -Cues .\cues.txt -Crossfade 0.4
#>
param(
    [string]$InputDir = "$PSScriptRoot\input",
    [string]$Output   = "$PSScriptRoot\output.mp4",
    [double]$SecondsPerImage = 0,
    [switch]$KenBurns,
    [double]$Crossfade = 0,
    [string]$Transition = "fade",
    [string]$Cues = "",
    [string]$WslDistro = "Debian",
    [int]$Fps = 30
)

$ErrorActionPreference = "Stop"

# --- Helpers -----------------------------------------------------------------
$imageExt = @(".png", ".jpg", ".jpeg", ".webp", ".bmp")
$audioExt = @(".mp3", ".wav", ".m4a", ".aac", ".flac", ".ogg")
$inv = [System.Globalization.CultureInfo]::InvariantCulture

# Format a number for ffmpeg using a '.' decimal regardless of system locale.
function NumStr([double]$n) { return [string]::Format($inv, "{0:0.####}", $n) }

# Natural sort so img2 comes before img10.
function NaturalKey([string]$s) {
    [regex]::Replace($s, '\d+', { param($m) $m.Value.PadLeft(10, '0') })
}

# Parse "1:23.5" / "1:02:03" / "83.5" into seconds.
function ParseTime([string]$s) {
    $s = $s.Trim()
    if ($s -match '^\d+(\.\d+)?$') { return [double]::Parse($s, $inv) }
    $parts = $s.Split(':')
    [double]$total = 0
    foreach ($p in $parts) { $total = $total * 60 + [double]::Parse($p, $inv) }
    return $total
}

# Windows path -> WSL /mnt path.
function ToWslPath([string]$p) {
    $p = $p -replace '\\', '/'
    return [regex]::Replace($p, '^([A-Za-z]):', { param($m) "/mnt/" + $m.Groups[1].Value.ToLower() })
}

# Normalize a token to [a-z0-9] for phrase matching ("600,000" -> "600000").
function NormTok([string]$t) { return ($t.ToLower() -replace '[^a-z0-9]', '') }

# Transcribe the voiceover (once, cached) and resolve phrases -> start seconds.
function Resolve-Phrases([string]$audioPath, [string[]]$phrases) {
    $jsonPath = "$audioPath.words.json"
    if (-not (Test-Path $jsonPath)) {
        Write-Host "Transcribing voiceover for phrase sync (WSL faster-whisper)..." -ForegroundColor Yellow
        $wslScript = ToWslPath (Join-Path $PSScriptRoot "tools\transcribe_words.py")
        $wslAudio  = ToWslPath $audioPath
        $wslJson   = ToWslPath $jsonPath
        $bash = "python3 '$wslScript' '$wslAudio' '$wslJson'"
        $prev = $ErrorActionPreference; $ErrorActionPreference = "Continue"
        & wsl -d $WslDistro bash -lc $bash
        $code = $LASTEXITCODE; $ErrorActionPreference = $prev
        if ($code -ne 0 -or -not (Test-Path $jsonPath)) {
            throw "Whisper transcription failed (exit $code). Ensure faster-whisper is installed in your $WslDistro WSL distro, or use explicit timecodes in the cue sheet instead of phrase sync."
        }
    }
    $words = Get-Content $jsonPath -Raw | ConvertFrom-Json
    $tokens = @($words | ForEach-Object { NormTok $_.word })
    $starts = @($words | ForEach-Object { [double]$_.start })

    $result = @{}
    foreach ($phrase in $phrases) {
        $needle = @(($phrase -split '\s+') | ForEach-Object { NormTok $_ } | Where-Object { $_ -ne '' })
        $found = $null
        for ($i = 0; $i -le $tokens.Count - $needle.Count; $i++) {
            $ok = $true
            for ($j = 0; $j -lt $needle.Count; $j++) {
                if ($tokens[$i + $j] -ne $needle[$j]) { $ok = $false; break }
            }
            if ($ok) { $found = $starts[$i]; break }
        }
        if ($null -eq $found) { throw "Phrase not found in voiceover: '$phrase'" }
        $result[$phrase] = $found
    }
    return $result
}

# --- Locate voiceover --------------------------------------------------------
if (-not (Test-Path $InputDir)) { throw "Input folder not found: $InputDir" }

$audio = Get-ChildItem -File -Path $InputDir |
    Where-Object { $audioExt -contains $_.Extension.ToLower() } |
    Select-Object -First 1
if (-not $audio) { throw "No voiceover audio file found in $InputDir" }

$dur = [double]::Parse(
    (& ffprobe -v error -show_entries format=duration -of csv=p=0 "$($audio.FullName)"), $inv)
if (-not $dur -or $dur -le 0) { throw "Could not read voiceover duration." }

# --- Resolve images + per-image durations ------------------------------------
$images    = @()   # full paths, in display order
$durations = @()   # seconds each image is the "solid" frame

if ($Cues) {
    if (-not (Test-Path $Cues)) { throw "Cue sheet not found: $Cues" }
    $lines = Get-Content $Cues | Where-Object { $_.Trim() -ne '' -and $_.Trim() -notmatch '^#' }

    $keys = @(); $files = @()
    foreach ($line in $lines) {
        $parts = [regex]::Split($line.Trim(), '\s{2,}|\t')
        if ($parts.Count -lt 2) { throw "Bad cue line (need '<time-or-~phrase>  <file>'): $line" }
        $keys  += $parts[0].Trim()
        $files += $parts[($parts.Count - 1)].Trim()
    }

    # Resolve phrase keys (those starting with ~) in one transcription pass.
    $phrases = @($keys | Where-Object { $_.StartsWith('~') } | ForEach-Object { $_.Substring(1).Trim() })
    $phraseTimes = @{}
    if ($phrases.Count -gt 0) { $phraseTimes = Resolve-Phrases $audio.FullName $phrases }

    $starts = @()
    foreach ($k in $keys) {
        if ($k.StartsWith('~')) { $starts += [double]$phraseTimes[$k.Substring(1).Trim()] }
        else                    { $starts += ParseTime $k }
    }

    for ($i = 0; $i -lt $files.Count; $i++) {
        $imgPath = if ([System.IO.Path]::IsPathRooted($files[$i])) { $files[$i] } else { Join-Path $InputDir $files[$i] }
        if (-not (Test-Path $imgPath)) { throw "Cue image not found: $imgPath" }
        $images += (Resolve-Path $imgPath).Path
        $end = if ($i -lt $files.Count - 1) { $starts[$i + 1] } else { $dur }
        $d = $end - $starts[$i]
        if ($d -le 0) { throw "Non-increasing cue time at '$($files[$i])' ($($starts[$i])s)" }
        $durations += $d
    }
}
else {
    $found = Get-ChildItem -File -Path $InputDir |
        Where-Object { $imageExt -contains $_.Extension.ToLower() } |
        Sort-Object { NaturalKey $_.Name }
    if ($found.Count -eq 0) { throw "No images found in $InputDir" }
    $images = @($found | ForEach-Object { $_.FullName })
    $per = if ($SecondsPerImage -gt 0) { $SecondsPerImage } else { [math]::Round($dur / $found.Count, 3) }
    $durations = @(1..$found.Count | ForEach-Object { $per })
}

$n = $images.Count
$useXfade = ($Crossfade -gt 0 -and $n -ge 2)

Write-Host "Images : $n"            -ForegroundColor Cyan
Write-Host "Voice  : $($audio.Name)" -ForegroundColor Cyan
Write-Host ("Length : {0:N1}s" -f $dur) -ForegroundColor Cyan
if ($Cues)    { Write-Host "Cues   : $Cues" -ForegroundColor Cyan }
if ($useXfade){ Write-Host "Xfade  : $($Transition) $(NumStr $Crossfade)s" -ForegroundColor Cyan }

# --- Build ffmpeg inputs -----------------------------------------------------
$extra = if ($useXfade) { $Crossfade } else { 0 }   # overlap room per clip
$args = @("-y")
for ($i = 0; $i -lt $n; $i++) {
    $args += @("-loop", "1", "-t", (NumStr ($durations[$i] + $extra)), "-i", $images[$i])
}
$args += @("-i", $audio.FullName)
$audioIndex = $n

# --- Per-image normalize chains ----------------------------------------------
$labels = ""
$chains = ""
for ($i = 0; $i -lt $n; $i++) {
    if ($KenBurns) {
        $fr = [int][math]::Round(($durations[$i] + $extra) * $Fps)
        $f = "scale=2400:-1,zoompan=z='min(zoom+0.0006,1.18)':d=$fr" +
             ":x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=$Fps,setsar=1"
    } else {
        $f = "scale=1920:1080:force_original_aspect_ratio=decrease," +
             "pad=1920:1080:(ow-iw)/2:(oh-ih)/2:color=black,setsar=1,fps=$Fps"
    }
    $chains += "[${i}:v]$f,format=yuv420p[v$i];"
    $labels += "[v$i]"
}

# --- Join: xfade chain or concat ---------------------------------------------
if ($useXfade) {
    $join = ""
    $cum = 0.0
    $prevLabel = "v0"
    for ($i = 1; $i -lt $n; $i++) {
        $cum += $durations[$i - 1]
        $outLabel = if ($i -eq $n - 1) { "v" } else { "x$i" }
        $join += "[$prevLabel][v$i]xfade=transition=$($Transition):duration=$(NumStr $Crossfade):offset=$(NumStr $cum)[$outLabel];"
        $prevLabel = $outLabel
    }
    $filter = "$chains$join".TrimEnd(';')
} else {
    $filter = "$chains$labels" + "concat=n=${n}:v=1:a=0[v]"
}

$args += @(
    "-filter_complex", $filter,
    "-map", "[v]",
    "-map", "$($audioIndex):a",
    "-c:v", "libx264", "-preset", "medium", "-crf", "20",
    "-c:a", "aac", "-b:a", "192k",
    "-pix_fmt", "yuv420p",
    "-shortest", "-movflags", "+faststart",
    $Output
)

# --- Render ------------------------------------------------------------------
Write-Host "`nRendering..." -ForegroundColor Yellow
$ffLog = [System.IO.Path]::ChangeExtension($Output, ".ffmpeg.log")
$prevEAP = $ErrorActionPreference
$ErrorActionPreference = "Continue"
& ffmpeg @args 2> $ffLog
$ffExit = $LASTEXITCODE
$ErrorActionPreference = $prevEAP
if ($ffExit -ne 0) {
    Write-Host "`n--- ffmpeg error (tail) ---" -ForegroundColor Red
    Get-Content $ffLog -Tail 20 | Write-Host
    throw "ffmpeg failed (exit $ffExit). Full log: $ffLog"
}
Remove-Item $ffLog -ErrorAction SilentlyContinue

Write-Host "`nDone -> $Output" -ForegroundColor Green
