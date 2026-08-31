# Beatsheet

> **Timing is the product.**

Beatsheet is an open-source faceless-video pipeline: audio → beat cue sheet → frame images → video slideshow. No editing software required. No render farms. One command.

```bash
python 01.transcribe.py episode.m4a
# → episode.words.json + episode.txt

# Paste episode.words.json into the Step-2 LLM prompt (02.cleanup-and-beat-grouping.txt)
# → get a cue sheet of beats with frame descriptions

# For each beat, run Step-3 image generation with 03.STYLE.txt
# → PNG frames

.\make-video.ps1 -Cues cues.txt -KenBurns -Crossfade 0.4
# → output.mp4
```

## Requirements

- **Windows 11** (PowerShell 5.1+)
- **ffmpeg 8.0+** and **ffprobe** ([download](https://ffmpeg.org/download.html) or `choco install ffmpeg`)
- **Python 3.10+** with `faster-whisper` ([install](https://github.com/SYSTRAN/faster-whisper))
- **WSL Debian** (for phrase-sync in cue sheets; optional if you use explicit timecodes)
- **Google Fonts** (auto-fetched on first run; see `tools/fetch-fonts.ps1`)

## Quick Start

1. **Clone/download** this repository.
2. **Run** `.\tools\fetch-fonts.ps1` to download the four open-source fonts.
3. **Place** one `.m4a` / `.mp3` / `.wav` voiceover into `input/`.
4. **Run** `python 01.transcribe.py input/episode.m4a` → outputs `.words.json` and `.txt`.
5. **Copy** the `.words.json` into the Step-2 prompt (02.cleanup-and-beat-grouping.txt), run it against your LLM, save the output cue sheet.
6. **For each beat**, paste the art direction (`03.STYLE.txt`) + the frame description into an image generator (Claude, DALL-E, etc.). Save frames as `ep01_beat01_0m03s.png`, etc.
7. **Run** `.\make-video.ps1 -Cues cues.txt -KenBurns -Crossfade 0.4` → `output.mp4`.

See `docs/PIPELINE.md` for the complete per-episode SOP.

## Optional desktop interface

On Windows, launch the standard-library GUI with:

```powershell
python beatsheet_studio.py
```

It provides buttons for adding narration and generated frames, transcription,
opening the existing prompt files, and rendering the finished video. The GUI
runs the same scripts documented above; ffmpeg/ffprobe and `faster-whisper`
must still be installed as described in Requirements.

## File Structure

```
MIT/
  README.md                        this file
  BRAND.md                         Pulp identity spec (riso duotone, flat cut-paper style)
  CLAUDE.md                        project config for Claude Code
  LICENSE                          MIT license
  COPYING.md                       licensing at a glance (your videos are yours)
  THIRD-PARTY-NOTICES.md           font and tool licenses
  CONTRIBUTING.md                  how to contribute, and what won't be merged
  CODE_OF_CONDUCT.md               Contributor Covenant 2.1
  SECURITY.md                      how to report a vulnerability
  SUPPORT.md                       where to get help
  CHANGELOG.md                     version history
  AUTHORS.md                       maintainer and contributors
  CITATION.cff                     citation metadata
  .editorconfig
  .gitignore

  .github/
    ISSUE_TEMPLATE/                bug, render issue, feature request
    PULL_REQUEST_TEMPLATE.md

  docs/
    PIPELINE.md                    complete step-by-step per-episode workflow

  01.transcribe.py                 word-level transcription (faster-whisper)
  02.cleanup-and-beat-grouping.txt LLM prompt: cleanup text + group into beats
  03.STYLE.txt                     locked art direction (riso duotone cut-paper)
  04.generate-frame.txt            LLM prompt template: generate one frame
  make-images.txt                  bulk prompt for batch image generation
  make-card.ps1                    ffmpeg card renderer (title/framework/list/outro)
  make-video.ps1                   ffmpeg video builder (slideshow + audio sync)

  tools/
    transcribe_words.py            WSL faster-whisper wrapper (generates .words.json)
    fetch-fonts.ps1                downloads 4 OFL fonts from Google Fonts

  fonts/
    (auto-populated by fetch-fonts.ps1)
    README.md                      font attribution

  input/
    (place audio files and images here)
```

## The Five Pipeline Steps

| Step | File(s) | Input | Output | Do |
|---|---|---|---|---|
| 1 | `01.transcribe.py` | `.m4a` / `.mp3` / `.wav` | `.words.json` + `.txt` | Run faster-whisper on the voiceover |
| 2 | `02.cleanup-and-beat-grouping.txt` | `.words.json` | cue sheet (markdown table) | Paste into LLM; fix transcription errors, group into ~3–5s beats |
| 3 | `03.STYLE.txt` | (locked art direction) | (reference only) | Never edit between episodes — this defines the visual language |
| 4 | `04.generate-frame.txt` + `make-images.txt` | cue sheet beats | `.png` frames | Image generator: one frame per beat, named `epNN_beatNN_<time>.png` |
| 5 | `make-card.ps1` + `make-video.ps1` | frames + audio + cues | `.mp4` | Render ffmpeg title/framework/list cards, assemble slideshow with Ken Burns + xfade, sync to cue sheet |

## Cue Sheet Format

Two ways to sync frames to audio:

**Explicit timecodes** (always works):
```
0:00   ep01_beat01_0m00s.png
0:03   ep01_beat02_0m03s.png
0:07   ep01_beat03_0m07s.png
```

**Phrase sync** (requires WSL + faster-whisper):
```
~hook opening              ep01_beat01.png
~evolutionary psychology   ep01_beat02.png
~stoic response            ep01_beat03.png
```

Beatsheet finds the phrase in the voiceover and syncs the frame to it. See `make-video.ps1` for details.

## Customization

- **Brand identity:** See `BRAND.md` for the Pulp palette and typography. Edit `03.STYLE.txt` to change the art direction in your own copy — upstream it stays locked so the look never drifts between episodes.
- **Card templates:** Edit `make-card.ps1` to add new templates or tweak dimensions (all others are geometry-locked).
- **Video settings:** `make-video.ps1` accepts `-SecondsPerImage`, `-KenBurns`, `-Crossfade`, `-Transition`, `-Fps`.

## Contributing

Contributions are welcome — bug fixes, new card templates, macOS/Linux ports, and
documentation especially. Read [CONTRIBUTING.md](CONTRIBUTING.md) first: it covers setup, how
to test a change, and the handful of things that are locked on purpose (the art direction in
`03.STYLE.txt`, machine-path parameterization, no vendored binaries).

Forks and variants are equally encouraged. The pipeline is small enough to read end to end and
is meant to be taken apart.

| | Where |
|---|---|
| Contribution guide | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Community standards | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Getting help | [SUPPORT.md](SUPPORT.md) |
| Reporting a vulnerability | [SECURITY.md](SECURITY.md) |
| Version history | [CHANGELOG.md](CHANGELOG.md) |

## License

MIT — see [LICENSE](LICENSE). [COPYING.md](COPYING.md) is the plain-English summary: you may
use this commercially, and **the videos you produce are yours**. Font and tool attribution is
in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
