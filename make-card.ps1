<#
.SYNOPSIS
    Render a 1920x1080 Beatsheet brand text card (PNG) with ffmpeg.

.DESCRIPTION
    Generates on-brand title cards used as slideshow frames by make-video.ps1.
    Uses the Pulp identity (riso duotone, flat cut-paper) with Archivo Black,
    Space Grotesk, Work Sans, and IBM Plex Mono fonts from Google Fonts.

.PARAMETER Template
    statement | framework | list | outro

.PARAMETER Out
    Output PNG path.

.PARAMETER Lines
    Text lines (statement headline, or list items). Each entry is one rendered line.

.PARAMETER Sub
    Optional sub-line under a statement (Work Sans, smaller, muted).

.PARAMETER Left / -Right
    framework template: left-box and right-box labels (use \n inside a string for 2 lines).

.PARAMETER Bg / -Fg / -Accent
    Color names (pulp, indigo, pink, blue, yellow, graphite) or #hex.

.PARAMETER Cta
    outro template: subscribe call-to-action line (rendered in -Accent).

.PARAMETER Size
    Override the headline font size.

.EXAMPLE
    .\make-card.ps1 -Template statement -Out a.png -Lines "Timing is","the product." -Fg pink
    .\make-card.ps1 -Template framework -Out f.png -Left "AUDIO\nWORDS" -Right "BEATS\nFRAMES"
    .\make-card.ps1 -Template list -Out l.png -Lines "transcribe","group","generate","render"
    .\make-card.ps1 -Template outro -Out o.png -Sub "the open faceless-video pipeline"
#>
param(
    [Parameter(Mandatory)][ValidateSet('statement','framework','list','outro')][string]$Template,
    [Parameter(Mandatory)][string]$Out,
    [string[]]$Lines = @(),
    [string]$Sub = "",
    [string]$Left = "",
    [string]$Right = "",
    [string]$Bg = "indigo",
    [string]$Fg = "pulp",
    [string]$Accent = "pink",
    [string]$Cta = "",
    [int]$Size = 0
)

$ErrorActionPreference = "Stop"
$W = 1920; $H = 1080
$fontDir = Join-Path $PSScriptRoot "fonts"

# The framework template lives on a Pulp field with Indigo boxes/labels.
if ($Template -eq 'framework' -and -not $PSBoundParameters.ContainsKey('Bg')) { $Bg = 'pulp' }

$palette = @{
    pulp = "0xFFFCF2"; indigo = "0x1B2A4A"; pink = "0xFF4F81"
    blue = "0x0050FF"; yellow = "0xFFD400"; graphite = "0x6B7280"
}
$fonts = @{
    display  = Join-Path $fontDir "ArchivoBlack-Regular.ttf"
    wordmark = Join-Path $fontDir "SpaceGrotesk-Bold.ttf"
    body     = Join-Path $fontDir "WorkSans-Medium.ttf"
    mono     = Join-Path $fontDir "IBMPlexMono-SemiBold.ttf"
}

function Col([string]$c) {
    if ($palette.ContainsKey($c.ToLower())) { return $palette[$c.ToLower()] }
    if ($c -match '^#?[0-9A-Fa-f]{6}$') { return "0x" + ($c -replace '#','') }
    throw "Unknown color: $c"
}
# Escape a font path for an ffmpeg filter value (forward slashes + escaped drive colon).
function FF([string]$p) { return ($p -replace '\\','/' -replace '^([A-Za-z]):','$1\:') }

# Write text to a BOM-less UTF-8 temp file and return its escaped path for textfile=.
$tmpDir = Join-Path $env:TEMP ("card-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmpDir | Out-Null
$enc = New-Object System.Text.UTF8Encoding($false)
$tfIdx = 0
function TextFile([string]$text) {
    $script:tfIdx++
    $p = Join-Path $tmpDir "t$script:tfIdx.txt"
    [System.IO.File]::WriteAllText($p, $text, $enc)
    return (FF $p)
}

$bgCol = Col $Bg
$fgCol = Col $Fg
$acCol = Col $Accent
$filters = @()

# One centered drawtext line at vertical position y, returns the filter string.
function DrawLine([string]$text, [string]$font, [int]$size, [string]$color, [string]$y) {
    $tf = TextFile $text
    $ff = FF $font
    return "drawtext=fontfile='$ff':textfile='$tf':fontcolor=$($color):fontsize=$($size):x=(w-text_w)/2:y=$y"
}

switch ($Template) {
    'statement' {
        if ($Size -le 0) { $Size = 96 }
        $lineH = [int]($Size * 1.18)
        $count = $Lines.Count
        $blockTop = [int](($H - $count * $lineH) / 2)
        if ($Sub) { $blockTop -= 40 }
        for ($i = 0; $i -lt $count; $i++) {
            $y = $blockTop + $i * $lineH
            $filters += DrawLine $Lines[$i] $fonts.display $Size $fgCol "$y"
        }
        if ($Sub) {
            $y = $blockTop + $count * $lineH + 50
            $filters += DrawLine $Sub $fonts.body ([int]($Size*0.42)) (Col 'graphite') "$y"
        }
    }
    'list' {
        if ($Size -le 0) { $Size = 64 }
        $lineH = [int]($Size * 1.5)
        $count = $Lines.Count
        $blockTop = [int](($H - $count * $lineH) / 2)
        for ($i = 0; $i -lt $count; $i++) {
            $y = $blockTop + $i * $lineH
            $filters += DrawLine $Lines[$i] $fonts.mono $Size $fgCol "$y"
        }
    }
    'framework' {
        # Pulp background, two indigo-outlined boxes, blue arrow between.
        $boxY = 400; $boxH = 280; $boxW = 720
        $lx = 130; $rx = $W - 130 - $boxW
        $ob = Col 'indigo'
        $filters += "drawbox=x=$($lx):y=$($boxY):w=$($boxW):h=$($boxH):color=$($ob):t=6"
        $filters += "drawbox=x=$($rx):y=$($boxY):w=$($boxW):h=$($boxH):color=$($ob):t=6"
        # blue arrow
        $aff = FF $fonts.display
        $atf = TextFile ([char]0x2192)  # →
        $filters += "drawtext=fontfile='$aff':textfile='$atf':fontcolor=$($acCol):fontsize=140:x=(w-text_w)/2:y=(h-text_h)/2-20"
        # box labels (centered within each box; supports \n -> two lines)
        function BoxLabel([string]$raw, [int]$bx) {
            $parts = $raw -split '\\n'
            $fs = 52
            $lh = [int]($fs * 1.15)
            $top = $boxY + [int](($boxH - $parts.Count * $lh) / 2)
            $out = @()
            for ($k = 0; $k -lt $parts.Count; $k++) {
                $tf = TextFile $parts[$k]
                $ff = FF $fonts.display
                $y = $top + $k * $lh
                $out += "drawtext=fontfile='$ff':textfile='$tf':fontcolor=$($ob):fontsize=$($fs):x=$bx+($boxW-text_w)/2:y=$y"
            }
            return $out
        }
        $filters += BoxLabel $Left  $lx
        $filters += BoxLabel $Right $rx
    }
    'outro' {
        # Wordmark + tagline (+ optional CTA), centered on background.
        if ($Size -le 0) { $Size = 110 }
        $mark = if ($Lines.Count -gt 0) { $Lines[0] } else { "|||  BEATSHEET" }
        $filters += DrawLine $mark $fonts.wordmark $Size $fgCol "(h-text_h)/2-90"
        if ($Sub) {
            $filters += DrawLine $Sub $fonts.body 44 (Col 'graphite') "(h)/2+30"
        }
        if ($Cta) {
            $filters += DrawLine $Cta $fonts.body 50 $acCol "(h)/2+130"
        }
    }
}

$vf = ($filters -join ",")
$args = @(
    "-y", "-f", "lavfi", "-i", "color=c=$($bgCol):s=${W}x${H}",
    "-vf", $vf, "-frames:v", "1", $Out
)

$ffLog = [System.IO.Path]::ChangeExtension($Out, ".card.log")
$prevEAP = $ErrorActionPreference; $ErrorActionPreference = "Continue"
& ffmpeg @args 2> $ffLog
$code = $LASTEXITCODE; $ErrorActionPreference = $prevEAP
Remove-Item $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
if ($code -ne 0) {
    Write-Host "--- ffmpeg error (tail) ---" -ForegroundColor Red
    Get-Content $ffLog -Tail 15 | Write-Host
    throw "Card render failed (exit $code). Log: $ffLog"
}
Remove-Item $ffLog -ErrorAction SilentlyContinue
Write-Host "card -> $Out" -ForegroundColor Green
