# Contributing to Beatsheet

Thanks for wanting to help. Beatsheet is a small, opinionated pipeline — audio in, MP4 out — and
it stays useful by staying small. This document tells you what fits, what doesn't, and how to
test a change before you send it.

**Repository:** https://github.com/Richadaf/faceless-youtube-video

---

## What Fits

Good contributions, roughly in order of how welcome they are:

- **Bug fixes** to `make-video.ps1`, `make-card.ps1`, `01.transcribe.py`, or `tools/`.
- **Ports** — bash/macOS/Linux equivalents of the PowerShell steps. The pipeline is
  Windows-first today; that's a limitation, not a design goal.
- **New card templates** in `make-card.ps1` (alongside `statement`, `framework`, `list`,
  `outro`) that respect the Pulp palette and geometry in `BRAND.md`.
- **Cue-sheet improvements** — new sync formats, better error messages when a phrase isn't
  found, validation that catches gaps before you render.
- **Documentation** — clearer setup, troubleshooting entries you hit yourself, worked examples.
- **Dependency hygiene** — keeping ffmpeg filter usage current, updating font URLs when
  upstream repos move.

---

## What Will Be Rejected

These aren't arbitrary. Each one is an invariant the project already documents:

**1. Changes to the art direction in `03.STYLE.txt`.**
It is locked on purpose. A faceless channel feels like a channel because the visual language
never drifts between episodes — see `docs/PIPELINE.md` ("Keep It Locked") and `BRAND.md`.
If you want a different look, fork and edit it there; that's what the file is for.

**2. Changing the project identity.**
The wordmark is `|||  BEATSHEET` and the palette is Pulp — see `BRAND.md` for the exact hex
values and typography. Beatsheet was deliberately separated from an earlier, non-public
identity; PRs that reintroduce other branding, other palettes, or a different wordmark will be
closed. Rename freely *in your fork*.

**3. Hardcoded machine paths.**
The following were parameterized on purpose and must stay that way:

| Don't reintroduce | Use instead |
|---|---|
| A hardcoded model cache path | `--model-root` / `BEATSHEET_MODEL_ROOT` |
| `wsl -d Debian` | the `-WslDistro` parameter |
| `device="cuda"` | `--device auto` (defaults to CPU) |
| `\\wsl$\...\python3.13` | resolve from PATH |

**4. Committed binaries or media.**
Fonts are fetched at runtime by `tools/fetch-fonts.ps1` and excluded by `.gitignore`
(`fonts/*.ttf`). Don't vendor them — the OFL lets us redistribute, but a font in git is a font
that goes stale. Same for audio, frames, and rendered MP4s.

**5. New runtime dependencies** without a strong reason. Python is stdlib plus
`faster-whisper`. PowerShell is built-ins plus ffmpeg. Adding a package means every user
installs it.

---

## Setup

| Requirement | Notes |
|---|---|
| Windows 11, PowerShell 5.1+ | Primary target. `pwsh` 7 works too. |
| ffmpeg 8.0+ and ffprobe | Must be on `PATH`. `choco install ffmpeg` or [ffmpeg.org](https://ffmpeg.org/download.html) |
| Python 3.10+ | With [`faster-whisper`](https://github.com/SYSTRAN/faster-whisper) |
| WSL (optional) | Only needed for phrase-sync cue sheets |

First run:

```powershell
.\tools\fetch-fonts.ps1
```

This downloads the four OFL fonts into `fonts/`. Nothing renders correctly without them —
`make-card.ps1` will emit tofu boxes or fail outright.

---

## Test Before You Open a PR

Run whatever subset touches your change. Paste the output into the PR.

**Python syntax + plumbing:**

```powershell
python -m py_compile 01.transcribe.py tools/transcribe_words.py
python tools/transcribe_words.py --check     # exits 0 if faster-whisper imports
```

**PowerShell parses:**

```powershell
$errs = $null
[System.Management.Automation.Language.Parser]::ParseFile(
  "$PWD\make-video.ps1", [ref]$null, [ref]$errs) | Out-Null
if ($errs) { $errs } else { "make-video.ps1 OK" }
```

**Render one card** (fastest visual check that fonts + palette still work):

```powershell
.\make-card.ps1 -Template statement -Out test.png -Lines "Timing is","the product."
```

**Full pipeline** (needs a short audio file in `input/`):

```powershell
python 01.transcribe.py input\episode.m4a
.\make-video.ps1 -Cues cues.txt -KenBurns -Crossfade 0.4
```

A 20-second clip is enough to catch sync regressions. Check the result with:

```powershell
ffprobe -v error -show_entries format=duration output.mp4
```

Video duration should match audio duration.

---

## Code Style

Match the file you're editing before inventing anything new.

### PowerShell

- Every script opens with a comment-based help block: `.SYNOPSIS`, `.DESCRIPTION`, one
  `.PARAMETER` per parameter, `.EXAMPLE`. See `make-card.ps1` for the shape. If you add a
  parameter, add its `.PARAMETER` entry in the same commit.
- `$ErrorActionPreference = "Stop"` at the top. Fail loud.
- `param()` blocks use `[ValidateSet(...)]` for enumerated values, defaults for everything else.
- **ASCII-only console output.** PowerShell 5.1's default codepage mangles emoji and
  box-drawing characters. Markdown files can use whatever; `Write-Host` cannot.
- **Locale-safe numbers.** Never interpolate a double straight into an ffmpeg argument — a
  German locale renders `0.5` as `0,5` and ffmpeg chokes. Use the existing `NumStr` helper in
  `make-video.ps1`.
- Quote every path. This project's own directories contain spaces.

### Python

- `argparse`, not manual `sys.argv` parsing.
- Standard library only, apart from `faster_whisper`.
- `encoding="utf-8"` on every file open, and `ensure_ascii=False` when dumping JSON —
  transcripts contain non-ASCII text.
- Errors go to `stderr` with a non-zero exit code.

### Comments

Default to none. Comment a non-obvious constraint, a workaround, or an invariant a future
reader would otherwise break. Don't narrate what the code does.

---

## The Two Rules Reviewers Enforce

If your change touches beat timing, cue-sheet parsing, or the Step-2 prompt, it must preserve
both of these. They're the difference between a video and a slideshow with holes in it.

**GAPLESS** — every beat's `out` time equals the next beat's `in` time. There is no camera to
cut back to; a gap is a black frame on screen.

**MAX HOLD** — no single frame holds longer than ~6 seconds. If narration dwells on one idea,
split it into a setup frame and a payoff frame so something on screen always changes.

---

## Commits and Pull Requests

- **Conventional Commits** for the title: `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`.
  Example: `fix: escape colons in drawtext filenames on Windows paths`.
- One logical change per PR. A bug fix and a refactor are two PRs.
- Fill in the PR template — especially the "how I tested this" section. "Looks fine" is not a test.
- Add a `CHANGELOG.md` entry under `## [Unreleased]` for anything user-visible.
- Update `README.md` or `docs/PIPELINE.md` if you changed behavior a user would notice.

---

## Reporting Bugs

Use the issue templates. The most useful bug report includes your OS, `ffmpeg -version`,
`python --version`, the exact command you ran, and the error text. For "the video looks wrong"
problems, use the **Render / output issue** template — it asks for the cue-sheet excerpt, which
is usually where the answer is.

See [SUPPORT.md](SUPPORT.md) for where to ask questions, and
[docs/PIPELINE.md](docs/PIPELINE.md) for the Troubleshooting section — check it first.

---

## Conduct and Licensing

Participation is covered by the [Code of Conduct](CODE_OF_CONDUCT.md). By contributing, you
agree your contributions are licensed under the [MIT License](LICENSE) — see
[COPYING.md](COPYING.md) for the plain-English summary. No CLA, no copyright assignment.

Forks and variants are actively encouraged. This pipeline is meant to be taken apart.
