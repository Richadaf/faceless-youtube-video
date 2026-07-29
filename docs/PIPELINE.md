# Beatsheet — Per-Episode Frame Pipeline (SOP)

Run the same 5 steps on every episode. Inputs: one audio file. Output: a 1920×1080 MP4 video synced to precise timestamps, ready for YouTube.

---

## STEP 1 — Transcribe (faster-whisper, word-level)

Save once as `01.transcribe.py`. Run per episode:

```bash
python 01.transcribe.py episode.m4a
```

Outputs:
- `episode.words.json` — JSON array of word objects `{word, start, end}` (seconds).
- `episode.txt` — Human-readable transcription (for sanity-check).

### How It Works

```python
import sys, json
from faster_whisper import WhisperModel

audio = sys.argv[1]
base  = audio.rsplit(".", 1)[0]

model = WhisperModel("turbo")
segments, info = model.transcribe(audio, word_timestamps=True, vad_filter=True)

words = []
for seg in segments:
    for w in seg.words:
        words.append({"word": w.word, "start": round(w.start, 3), "end": round(w.end, 3)})

with open(base + ".words.json", "w") as f:
    json.dump(words, f, indent=2)
```

**Flags:**
- `word_timestamps=True` → precise per-word in/out points (your beats ride on this).
- `vad_filter=True` → trims silence, tightens timestamps. Keep it on.

**GPU acceleration:** Pass `--device cuda --model turbo` if you have CUDA; CPU defaults are fine.

---

## STEP 2 — Cleanup + Beat Grouping (one LLM prompt)

Paste `episode.words.json` where indicated. One pass does transcription cleanup **and** grouping into image beats.

```
You are preparing a YouTube B-roll cue sheet for "Beatsheet"
(open faceless-video pipeline; riso duotone zine style).

INPUT: a JSON array of Whisper word timestamps: [{word, start, end}, ...] (seconds).

DO:
1. CLEANUP — fix transcription errors only. Force these proper nouns:
   <<PROPER NOUNS — one per line>>
   Do not rewrite or paraphrase the script.
2. GROUP into BEATS. One beat = one complete visual idea (a clause / short
   sentence), ~3–5 seconds each. A 60s stretch should yield ~15–20 beats.
   Never split mid-idea; never merge two distinct ideas.
   FACELESS CHANNEL RULES (strict):
   - GAPLESS: beats must cover the entire runtime with no holes. Every beat's
     `out` must equal the next beat's `in`. There is no camera to cut back to,
     so a gap = a black/frozen frame on screen.
   - MAX HOLD: no beat may exceed ~6 seconds. If narration dwells on one idea
     longer than that, split it into 2 frames (e.g. a setup frame and a payoff
     frame) so something on screen always changes.
3. For each beat output:
   - in  : start time of the beat's FIRST word, format M:SS.ss
   - out : start time of the NEXT beat's first word (final beat = last word's end)
   - line: cleaned narration for that beat
   - image: ONE 16:9 frame in riso duotone cut-paper vocabulary — flat shapes,
     Indigo Ink text, Riso Pink + Riso Blue overprints (no outlines), wobbly
     hand-cut edges, halftone dots in fills, paper grain, misregistration.
     One concept per frame. No gradients, no photorealism, no polish.

OUTPUT: a markdown table — | # | in | out | line | image | — and nothing else.

INPUT JSON:
<<paste episode.words.json here>>
```

### Output Format

Your cue sheet (save as `cues.txt` or similar):

```markdown
| # | in | out | line | image |
|---|---|---|---|---|
| 1 | 0:00.00 | 0:03.45 | Opening narration. | A flat Riso Blue rectangle with a Riso Pink pulse, wobbly edges, paper grain. |
| 2 | 0:03.45 | 0:07.20 | The problem. | A question mark split in half: left side fades (Riso Blue), right side solid (Riso Pink). |
| 3 | 0:07.20 | 0:10.80 | The solution. | Flat circles: Pink + Blue overlapping to make magenta. Indigo text: "|||". |
```

The `image` column describes **one 16:9 frame** in the Pulp visual language (see Step 3).

---

## STEP 3 — Style Block (lock once, reuse forever)

Save as `03.STYLE.txt`. **Never edit between episodes** — this is what keeps the channel visually consistent.

```
STYLE: flat riso duotone zine. Two spot inks (Riso Pink + Riso Blue),
deliberate misregistration, cut-paper aesthetic.
- No outlines — shapes define form by color and edge.
- Flat shapes only: circles, rectangles, triangles, arrows, plus signs.
- Riso Pink + Riso Blue where they overlap = magenta.
- Indigo Ink (#1B2A4A) for all text only.
- Wobbly hand-cut edges, no vector precision.
- Halftone dot texture in fills (newsprint style).
- Paper grain visible in negative space.
- Pulp (#FFFCF2) background showing through light areas.
- No gradients, 3D, shadows, gloss, or realism.
- Simple geometric vocabulary: discs, bars, arrows, stars, plus signs.

FORMAT: horizontal 16:9 YouTube frame. Centered, clean, readable. Nothing cropped.
No broken anatomy, no unreadable text, no messy overlaps.
Intentionally flat, bold, zine-like — like a 1970s cut-paper collage.
```

This block is **pasted into every image generation prompt** (Step 4) to maintain consistency.

---

## STEP 4 — Generate Frames (one beat at a time)

Image models make ONE image per request. For each row in the Step-2 cue sheet, send:

```
[paste 03.STYLE.txt]

Generate this single frame:
<<the row's `image` description>>
```

### Consistency Tricks

- **Channel style anchor:** Generate ONE reference frame (e.g., the opening beat). Save it.
- **Attach it to every generation** (as an image reference). This anchors the visual style and prevents drift between frames and between videos.
- Generate beat 1 first; attach beat 1 (and the anchor) when generating beats 2…N.

### File Naming

Save frames as:
```
ep01_beat01_0m00s.png
ep01_beat02_0m03s.png
ep01_beat03_0m07s.png
```

Sorting by filename auto-lines them up in timeline order.

**Naming scheme:** `ep<episode>_beat<beat-number>_<in-time>.png`

---

## STEP 5 — Assemble Video (ffmpeg)

Drop frames + audio into `input/` and run:

```powershell
.\make-video.ps1 -Cues cues.txt -KenBurns -Crossfade 0.4
```

### What Happens

1. Renders optional title cards using `make-card.ps1` (statement, framework, list, outro templates).
2. Scales frames to 1920×1080 (maintaining aspect ratio).
3. Applies Ken Burns (optional slow zoom) and crossfade (optional transition).
4. Concatenates frames with audio (synced to cue sheet timecodes).
5. Outputs `output.mp4` at 30 fps, H.264 codec, AAC audio.

### Options

```powershell
# Render with Ken Burns + 0.4s crossfade
.\make-video.ps1 -Cues cues.txt -KenBurns -Crossfade 0.4

# Render with explicit per-frame duration (no cue sheet)
.\make-video.ps1 -SecondsPerImage 5

# Render at 60 fps with dissolve transition
.\make-video.ps1 -Cues cues.txt -Fps 60 -Transition dissolve

# All options
.\make-video.ps1 `
  -InputDir input `
  -Output output.mp4 `
  -Cues cues.txt `
  -KenBurns `
  -Crossfade 0.4 `
  -Transition fade `
  -Fps 30
```

---

## One-Glance Checklist Per Episode

1. ✅ `python 01.transcribe.py epNN.m4a` → `.words.json` + `.txt`
2. ✅ Paste `.words.json` into Step-2 prompt → save cue-sheet table
3. ✅ For each beat: render frame using Step-3 STYLE block + image description
4. ✅ Name `epNN_beatNN_<time>.png`, drop into `input/`
5. ✅ Save cue sheet as `cues.txt` (timecodes or phrases)
6. ✅ Run `.\make-video.ps1 -Cues cues.txt -KenBurns -Crossfade 0.4` → `output.mp4`
7. ✅ Upload to YouTube, watch full-length for sync issues

**Time estimate per episode:** ~2 hours (transcription, beat-grouping, image generation). The pipeline itself (Step 5) takes ~5 minutes.

---

## Cue Sheet Formats (Two Ways to Sync)

### Explicit Timecodes (Always Works)

```
0:00   ep01_beat01_0m00s.png
0:03   ep01_beat02_0m03s.png
0:07   ep01_beat03_0m07s.png
0:10   ep01_beat04_0m10s.png
```

Each line: `MM:SS.ss` or raw seconds, then two spaces (or tab), then the frame filename.

### Phrase Sync (Requires WSL + faster-whisper)

```
~the opening hook     ep01_beat01_0m00s.png
~key insight here     ep01_beat02_0m03s.png
~and then this        ep01_beat03_0m07s.png
```

Prefix the phrase with `~`. Beatsheet finds the phrase in the voiceover and syncs the frame to it. Useful if your beats don't align perfectly with timecodes.

---

## Troubleshooting

**"No images found in input/"**
- Check frames are `.png`, `.jpg`, `.jpeg`, or `.webp`.
- Check they're not in a subfolder (they must be in the root of `input/`).

**"Phrase not found in voiceover"**
- Check spelling and grammar of the phrase.
- Check it actually appears in the audio (listen or check the `.txt` from Step 1).
- Fall back to explicit timecodes if phrase sync fails.

**Arrow missing from framework card**
- Some fonts don't have the `→` glyph. If `make-card.ps1` renders tofu (□), edit the script to use `drawbox` primitives instead (see `BRAND.md` for coordinates).

**Video looks dark or colors are off**
- Check the Pulp palette (`#1B2A4A` / `#FF4F81` / `#0050FF`) in `make-card.ps1`.
- Check fonts are the four OFL ones (not substitutes). Run `.\tools\fetch-fonts.ps1` to re-download.

**Audio/video out of sync**
- Check cue-sheet timecodes match the actual beat times in the audio.
- Use ffprobe to verify audio duration: `ffprobe -v error -show_entries format=duration input/audio.m4a`.

---

## Keep It Locked (for Consistency)

The `03.STYLE.txt` block should **never change between episodes**. This is what makes a faceless-video channel *feel* like a channel — consistent visual language, even though the content changes.

If you need to evolve the style, do it consciously: change Step 3 across all future episodes, not retroactively.

---

## Next Steps

- Read `BRAND.md` for the complete Pulp identity spec.
- Read `CLAUDE.md` for machine setup and troubleshooting.
- See `README.md` for the five-step overview and quickstart.
