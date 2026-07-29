# Beatsheet

Open-source faceless-video pipeline. Audio → word timestamps → beat cue sheet → frame images → MP4 slideshow.

## What It Is

A production pipeline for building faceless YouTube videos (or any slideshow video with narration). Five steps:

1. `01.transcribe.py` — faster-whisper transcription (word-level timestamps).
2. `02.cleanup-and-beat-grouping.txt` — LLM prompt: fix text, group into ~3–5s beats.
3. `03.STYLE.txt` — locked art direction (Pulp identity: riso duotone, cut-paper).
4. `04.generate-frame.txt` + `make-images.txt` — image generation prompts.
5. `make-card.ps1` + `make-video.ps1` — ffmpeg card rendering + video assembly.

## Pipeline Order

- `01.transcribe.py` outputs `.words.json` and `.txt`.
- Paste `.words.json` into `02.*` prompt (an LLM), save the cue-sheet table.
- For each beat row: render a frame image using `03.STYLE.txt` + the frame description.
- Name frames `epNN_beatNN_<time>.png`; they auto-sort in the editor.
- Run `make-video.ps1 -Cues cues.txt` to assemble.

## Layout & Gotchas

- `input/` — per-episode source media (audio files, downloaded images). Don't bulk-read media.
- `fonts/` — auto-fetched from Google Fonts on first run; never vendored.
- `tools/` — helper scripts (transcribe_words.py for WSL, fetch-fonts.ps1 for fonts).
- No git repo; check before any destructive changes.

## Key Concepts

**Beats** — a beat is one visual idea (a clause, phrase) that lasts ~3–5 seconds. Beats must be gapless (no black frames between) and ≤6 seconds each. The cue sheet maps beats to frame start times.

**Cues** — a cue sheet is a text file mapping timestamps (or phrases) to frame filenames. Two formats:
```
0:03  frame1.png          # explicit timecode
~key phrase word  frame2.png  # phrase sync (WSL + faster-whisper)
```

**GAPLESS rule** — in faceless mode, every moment must show something. If a beat ends at 0:05 and the next starts at 0:07, the viewer sees a black frame (bad UX). Every beat's `out` time must equal the next beat's `in` time.

**MAX HOLD rule** — no single frame should hold longer than ~6 seconds. If narration dwells on one idea for 10 seconds, split it into two beats (setup + payoff).

## Customization

Edit `03.STYLE.txt` to change the visual style — this is the art direction block that goes into every image generation prompt. Edit `make-card.ps1` to tweak card template geometry or add new templates.

## Machine Setup

- Windows 11, PowerShell 5.1+
- ffmpeg 8.0+, ffprobe
- Python 3.10+ with `faster-whisper`
- WSL Debian (for phrase sync; optional if using explicit timecodes)
- `tools/fetch-fonts.ps1` runs on first use to download 4 OFL fonts

## Testing

```powershell
# Fetch fonts
.\tools\fetch-fonts.ps1

# Render a single card to test palette + fonts
.\make-card.ps1 -Template statement -Out test.png -Lines "Timing is","the product."

# Full flow (need an audio file in input/)
python 01.transcribe.py input/episode.m4a
# → edit 02.cleanup-and-beat-grouping.txt with the output
# → generate frames (one per beat)
# → create cues.txt
.\make-video.ps1 -Cues cues.txt -KenBurns
```

## Brand Notes

Beatsheet uses the **Pulp** identity: riso duotone zine (navy ink, fluorescent pink/blue, cut-paper collage). See `BRAND.md` for the full spec. Keep it consistent — the palette and wordmark are what make a faceless channel feel like a channel.

## References

- Full pipeline SOP: `docs/PIPELINE.md`
- Brand spec: `BRAND.md`
- FFmpeg docs: https://ffmpeg.org/
- Faster-Whisper: https://github.com/SYSTRAN/faster-whisper
- Google Fonts: https://fonts.google.com/
