# Getting Help

Beatsheet has a small surface area, and most problems fall into a handful of buckets. Work
through these in order — it's the fastest path to an answer.

## 1. Check Troubleshooting First

[`docs/PIPELINE.md`](docs/PIPELINE.md#troubleshooting) covers the common failures:

| Symptom | Usual cause |
|---|---|
| "No images found in `input/`" | Frames in a subfolder, or an unsupported extension |
| "Phrase not found in voiceover" | Typo in the cue phrase, or WSL/faster-whisper not set up |
| Boxes (□) instead of arrows on a card | Font lacks the `→` glyph |
| Colors look wrong or washed out | Font stubs, or an edited palette in `make-card.ps1` |
| Audio and video drift apart | Cue-sheet timecodes don't match the audio |
| Black frames mid-video | A gap between beats — see the GAPLESS rule |

## 2. Re-read the Docs for Your Step

| Question | File |
|---|---|
| How does the whole pipeline work? | [`README.md`](README.md) |
| What exactly do I run, per episode? | [`docs/PIPELINE.md`](docs/PIPELINE.md) |
| What are the colors, fonts, and rules? | [`BRAND.md`](BRAND.md) |
| What can I change without breaking things? | [`CONTRIBUTING.md`](CONTRIBUTING.md) |
| Can I use this commercially? | [`COPYING.md`](COPYING.md) |

Script parameters are documented in the scripts themselves:

```powershell
Get-Help .\make-video.ps1 -Full
Get-Help .\make-card.ps1 -Full
python 01.transcribe.py --help
```

## 3. Verify Your Setup

Most "it just doesn't work" reports are environment problems. Run these:

```powershell
ffmpeg -version                              # need 8.0+
ffprobe -version
python --version                             # need 3.10+
python tools\transcribe_words.py --check     # exits 0 if faster-whisper is importable
$PSVersionTable.PSVersion                    # need 5.1+
Get-ChildItem fonts\*.ttf                    # four files, each well over 20 KB
```

If the fonts are missing or suspiciously small, re-run `.\tools\fetch-fonts.ps1`.

## 4. Ask

**Questions, ideas, "is this possible?"** →
[Discussions](https://github.com/Richadaf/faceless-youtube-video/discussions)

**Reproducible bugs** →
[Open an issue](https://github.com/Richadaf/faceless-youtube-video/issues/new/choose)

**Security problems** → do **not** open an issue. See [`SECURITY.md`](SECURITY.md).

### What to Include

Whichever route you take, this is what makes a report answerable:

- Your OS and PowerShell version (`$PSVersionTable.PSVersion`)
- `ffmpeg -version` (first line is enough)
- `python --version`
- The **exact command** you ran, copy-pasted
- What you expected, and what happened instead
- The error text, and the `.card.log` file if a card render failed
- The relevant lines of your cue sheet, if timing or sync is involved

## Response Times

This is maintained by one person alongside other work. Expect days, not hours. Bugs with a
clear reproduction get looked at first; "it doesn't work" without details tends to sit.

Forking is always an option and always encouraged — the pipeline is deliberately small enough
to read end to end in an afternoon.
