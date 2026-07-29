# Third-Party Notices

Beatsheet uses the following open-source tools and fonts. Licenses are reproduced below or linked.

---

## Fonts — SIL Open Font License 1.1

All fonts are from **Google Fonts**, available at https://fonts.google.com/

### Archivo Black
- **Author:** Omnibus-Type (https://www.omnibus-type.com/)
- **Repository:** https://github.com/Omnibus-Type/Archivo
- **License:** SIL OFL 1.1 (see below)

### Space Grotesk
- **Author:** Florian Karsten
- **Repository:** https://github.com/floriankarsten/space-grotesk
- **License:** SIL OFL 1.1 (see below)

### Work Sans
- **Author:** Wei Huang
- **Repository:** https://github.com/weissich/work-sans
- **License:** SIL OFL 1.1 (see below)

### IBM Plex Mono
- **Author:** IBM
- **Repository:** https://github.com/IBM/plex
- **License:** SIL OFL 1.1 (see below)

---

## SIL OPEN FONT LICENSE Version 1.1

**Preamble** — The goals of the Open Font License (OFL) are to stimulate worldwide development of collaborative font projects, to support the font creation efforts of academic and linguistic communities, and to provide a free and open framework in which fonts may be shared and improved in partnership with others.

The OFL allows the licensed fonts to be used, studied, modified and redistributed freely as long as they are not sold by themselves. The fonts, including any derivative works, can be bundled, embedded, redistributed and/or resold with any software provided that any reserved names are not used by derivative works. The fonts and derivatives, however, cannot be released under any other type of license. The requirement for fonts to remain under this license does not apply to any document created using the fonts or their derivatives.

**Definitions** — Font Software refers to the set of files released by the licensor under this license and clearly marked as such. This may include source files, build scripts and documentation.

User Modified Version is any modification made to one or more components of the Font Software, such as modifying or changing the design or form of a glyph.

---

## FFmpeg

- **Website:** https://ffmpeg.org/
- **License:** LGPL 2.1+ and other licenses (https://ffmpeg.org/legal.html)
- **Download:** https://ffmpeg.org/download.html

Beatsheet uses ffmpeg's `drawtext`, `scale`, `pad`, `fps`, `format`, `concat`, `xfade`, and `zoompan` filters to render cards and assemble videos.

---

## Faster-Whisper

- **Repository:** https://github.com/SYSTRAN/faster-whisper
- **License:** MIT
- **Installation:** See `tools/transcribe_words.py` or https://github.com/SYSTRAN/faster-whisper#installation

Faster-Whisper is an optimized inference implementation of OpenAI's Whisper. Beatsheet uses it to transcribe audio with word-level timestamps.

---

## OpenAI Whisper (underlying model)

- **Repository:** https://github.com/openai/whisper
- **License:** MIT
- **Model cards:** https://github.com/openai/whisper/blob/main/README.md

Faster-Whisper downloads and runs Whisper's turbo or large-v3 model.

---

## Beatsheet (This Project)

- **License:** MIT
- **Copyright:** 2026 Richard A. Famoroti

See `LICENSE` in the root directory.

---

## Summary of Compliance

| Tool/Font | License | Allowed Use |
|---|---|---|
| Archivo Black, Space Grotesk, Work Sans, IBM Plex Mono | SIL OFL 1.1 | Distribute with project, modify, embed |
| FFmpeg | LGPL 2.1+ | Use in pipeline (binary linked) |
| Faster-Whisper | MIT | Use, modify, distribute |
| Beatsheet | MIT | Use, modify, distribute, sublicense |

All third-party components are free and open-source. No proprietary or commercial licenses are required to use, modify, or distribute Beatsheet.
