# Beatsheet Brand Identity — "Pulp"

> Three bars. Three beats. Timing is the product.

Beatsheet is a **riso duotone zine** — flat cut-paper collage in navy ink, fluorescent pink and electric blue, with deliberate misregistration and paper grain. Zero outlines. Shapes define form.

This document locks the identity so every frame, card, and asset feels like it comes from the same project.

---

## Palette — "Pulp"

| Role | Name | Hex | RGB | Use |
|---|---|---|---|---|
| **Base / light** | Pulp | `#FFFCF2` | 255,252,242 | Backgrounds, fills, base layer |
| **Text / dark** | Indigo Ink | `#1B2A4A` | 27,42,74 | All body text, outlines, callouts *(navy, not black)* |
| **Accent 1 (signal)** | Riso Pink | `#FF4F81` | 255,79,129 | Highlights, emphasis, key words |
| **Accent 2 (energy)** | Riso Blue | `#0050FF` | 0,80,255 | Diagrams, energy callouts, second spot ink |
| **Accent 3 (highlight)** | Riso Yellow | `#FFD400` | 255,212,0 | Tertiary accent, rare use |
| **Neutral** | Graphite | `#6B7280` | 107,114,128 | Subtext, dividers, faint rules |

### Why This Palette

- **Pulp** (`#FFFCF2`) is a warm cream, not pure white — feels like zine paper, not plastic.
- **Indigo Ink** (`#1B2A4A`) is navy, not black — softer than #000000, reads as "printed" rather than "digital."
- **Riso Pink + Riso Blue** are the signature overprint pair — they mix to magenta where they overlap (a classic riso property). Pink on blue background reads differently than pink on pulp.
- **No pure red** — Riso is designed around these two inks, not after-the-fact RGB adjustment.

---

## Typography

All fonts are **SIL OFL 1.1** (free, open source) from Google Fonts. Downloaded as **static instances, not variables** — ffmpeg's `drawtext` filter silently renders a variable font's default weight, ignoring bold/semibold requests.

| Use | Font | File | Weight |
|---|---|---|---|
| Display / headlines | Archivo Black | `ArchivoBlack-Regular.ttf` | Black (one weight only) |
| Wordmark / logo | Space Grotesk | `SpaceGrotesk-Bold.ttf` | Bold 700 |
| Body / sub-lines | Work Sans | `WorkSans-Medium.ttf` | Medium 500 |
| Numbers / lists / code | IBM Plex Mono | `IBMPlexMono-SemiBold.ttf` | SemiBold 600 |

### Hard Rules

- Never more than 2 font *families* in a single asset.
- Archivo Black is **all caps only** — its lowercase is weak. Use `TEXT_TRANSFORM: UPPERCASE` or type caps-lock.
- Never use cursive, script, thin, or light weights — they fail at mobile sizes.
- Every font downloads to `fonts/` on first run via `tools/fetch-fonts.ps1`.

---

## Wordmark

```
|||  BEATSHEET
```

Three ASCII pipes = three beats. Uses only `|` character, so it renders in every font without glyph lookup. The bars suggest film frames, a beat's cadence, or bars on sheet music.

Never render it as:
- A fancy symbol or custom glyph in place of the pipes
- Lowercase
- With serifs or script

---

## Art Direction

Beats are rendered as **flat cut-paper shapes, 2 spot inks (Riso Pink + Riso Blue), overprinting to create a third value where they overlap.**

### Visual Rules

- **No outlines.** Shapes are defined by their color and edge, not strokes. A circle is a solid Riso Pink disc, not a outline.
- **No gradients, 3D, shadows, or gloss.** Flat. Paper grain visible.
- **Deliberate ~2px misregistration.** The two inks are slightly offset — this is a feature, not a bug. It reads as "printed," not "computer rendered."
- **Hand-cut wobbly edges.** Straight lines are deliberately imperfect. No Bezier perfection.
- **Halftone dot texture in fills.** Darker areas use dot screens (coarse newsprint style), not solid fills.
- **Indigo Ink for text only.** All text is navy, no exceptions.
- **Simple geometric shapes:** circles, rectangles, triangles, arrows, stars, plus signs. No organic curves unless they have hand-cut wobble.
- **Sparse composition.** Lots of negative space (Pulp background showing). Nothing crowded.

### Explicit NOs

❌ Gradients (any kind)  
❌ Realistic humans or photorealism  
❌ 3D or perspective  
❌ Drop shadows or inner glow  
❌ Gloss, shine, reflections  
❌ Vector-smooth curves or Bezier precision  
❌ Detailed backgrounds or textures (other than paper grain + halftone)  
❌ Outlines defining shapes (color and edge define them)  
❌ More than 2 spot inks per frame (Pink + Blue)  
❌ Cinematic lighting or mood  

### What This Looks Like

Picture a 1970s issue of *Mad Magazine* or a Looney Tunes opening sequence printed offset — flat colors, visible printing dots, paper showing through light areas, misaligned color separations, wobbled line weight, bold sans-serif type.

---

## Card Templates (4 Approved Types)

Beatsheet includes ffmpeg-rendered cards for titles, frameworks, lists, and outros. All use the Pulp palette and Archivo Black / Space Grotesk / Work Sans stack.

### 1. Statement Card

- **Layout:** Centered text block on Indigo Ink background.
- **Headline:** 1–3 lines in Archivo Black, Pulp color.
- **Sub-line:** Optional smaller line in Work Sans Medium, Graphite.
- **Use for:** Assertion videos, key idea introduction.
- **Example:**
  ```
  TIMING IS
  THE PRODUCT
  
  Beatsheet
  ```

### 2. Framework Card

- **Layout:** Indigo Ink background (Pulp base). Two boxes (outlines only, no fill) with a blue arrow between.
- **Labels:** Box text in Archivo Black, Indigo Ink.
- **Arrow:** Riso Blue, centered.
- **Use for:** Concept mapping, 2-part explanations.
- **Example:**
  ```
  AUDIO ──→ BEATS
  ```

### 3. List Card

- **Layout:** Centered list of items in IBM Plex Mono SemiBold, Indigo Ink on Pulp.
- **Items:** Each on its own line.
- **Use for:** Checklist, series, step breakdown.
- **Example:**
  ```
  • transcribe
  • group
  • generate
  • render
  • ship
  ```

### 4. Outro Card

- **Layout:** Wordmark (|||  BEATSHEET) + tagline + optional CTA, centered.
- **Wordmark:** Space Grotesk Bold, Pulp on Indigo Ink.
- **Tagline:** Work Sans Medium, Graphite.
- **CTA:** Optional, Riso Pink.
- **Use for:** End-screen, channel branding.
- **Example:**
  ```
  |||  BEATSHEET
  
  the open faceless-video pipeline
  ```

---

## Video Format

- **Resolution:** 1920×1080 (16:9, YouTube standard).
- **Frame rate:** 30 fps (default, override with `-Fps` in `make-video.ps1`).
- **Codec:** H.264 video, AAC audio.
- **Ken Burns:** Optional slow zoom (default off; enable with `-KenBurns`).
- **Crossfade:** Optional transition between frames (default 0; set `-Crossfade 0.4` for 400ms xfade).

---

## Don'ts (Brand Guardrails)

❌ Never use a palette other than Pulp — the six colors above, no substitutions.  
❌ Never use MS-Paint stickman style.  
❌ Never mix the Pulp identity with another project's branding.  
❌ Never ship fonts as part of the repo — they're fetched on first run.  
❌ Never hardcode machine-specific paths (home directories, WSL distro names, drive letters).  
❌ Never change the wordmark from `|||  BEATSHEET`.  
❌ Never add outlines to shapes in the art direction.  
❌ Never use more than 2 spot inks per frame.  

---

## Fonts Attribution

All fonts are from Google Fonts, licensed under the SIL Open Font License 1.1:

- **Archivo Black** — GitHub: `Omnibus-Type/Archivo`
- **Space Grotesk** — GitHub: `floriankarsten/space-grotesk`
- **Work Sans** — GitHub: `weissich/work-sans`
- **IBM Plex Mono** — GitHub: `IBM/plex`

See `THIRD-PARTY-NOTICES.md` for full text.

---

## Implementation Checklist

- [x] Palette swap in `make-card.ps1`
- [x] Font fetch in `tools/fetch-fonts.ps1`
- [x] Art direction in `03.STYLE.txt`
- [x] Wordmark in `04.generate-frame.txt` and card templates
- [x] Outro default set to the `|||  BEATSHEET` wordmark
- [x] All identity references consistent across prompts and scripts
- [x] No hardcoded paths (all parameterized)
