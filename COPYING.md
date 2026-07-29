# Copying and Licensing

Short version: **Beatsheet is MIT licensed, and the videos you make with it are yours.**

This page is a plain-English overview. The binding texts are [`LICENSE`](LICENSE) (the MIT
License, in full) and [`THIRD-PARTY-NOTICES.md`](THIRD-PARTY-NOTICES.md) (attribution for
everything Beatsheet depends on). Where this page and those files disagree, those files win.

---

## What You May Do

You may use, copy, modify, merge, publish, distribute, sublicense, and sell Beatsheet —
commercially or not — for any purpose. You do not need permission. You do not owe anyone a fee.

The one condition: **keep the copyright notice and the MIT permission notice** in copies or
substantial portions of the software. In practice, ship the `LICENSE` file with your fork.

There is **no warranty**. If Beatsheet renders a broken video the night before your upload
deadline, that's on you.

---

## Your Output Is Yours

Beatsheet claims nothing over what you produce with it:

- Videos, frames, cue sheets, and cards you render are **your work**, under whatever terms you
  choose.
- Your voiceover, script, and generated imagery are **your** copyright (or your image
  generator's — check their terms, not ours).
- You owe no attribution to Beatsheet in your videos. A credit is appreciated, never required.

The MIT License covers the *tool*. It does not reach through to the *output*, the same way a
text editor's license doesn't cover the novel you write in it.

---

## What's Bundled and Under What Terms

| Component | License | What it means for you |
|---|---|---|
| **Beatsheet** (scripts, prompts, docs) | MIT | Use, modify, redistribute, sell. Keep the notice. |
| **Fonts** — Archivo Black, Space Grotesk, Work Sans, IBM Plex Mono | SIL OFL 1.1 | Bundle and embed freely. You may not sell the fonts *by themselves*. Derivatives stay under OFL. |
| **FFmpeg** | LGPL 2.1+ (build-dependent) | Beatsheet calls the `ffmpeg` binary as a separate process; it isn't linked in or redistributed here. You install it yourself. |
| **faster-whisper** | MIT | Use, modify, redistribute. |
| **OpenAI Whisper models** | MIT | Downloaded at runtime by faster-whisper. |

Fonts are **not committed to this repository** — `tools/fetch-fonts.ps1` downloads them from
their upstream sources on first run, and `.gitignore` excludes `fonts/*.ttf`. If you
redistribute a build with the fonts included, carry `THIRD-PARTY-NOTICES.md` along with it;
that satisfies the OFL's attribution requirement.

Full license texts and upstream repository links are in
[`THIRD-PARTY-NOTICES.md`](THIRD-PARTY-NOTICES.md).

---

## A Few Things This Doesn't Cover

- **Your image generator's terms.** If you generate frames with a commercial model, its terms
  govern that imagery, not this license.
- **Your audio.** Music, samples, and voice you didn't create come with their own rights.
- **Trademark.** The MIT License grants copyright permission, not trademark rights. Fork
  freely; just don't present your fork as the official Beatsheet.

---

## Contributing

Contributions are accepted under the MIT License — the same terms as the rest of the project.
There is no contributor licence agreement and no copyright assignment; you keep your copyright.
See [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

Copyright (c) 2026 Richard A. Famoroti. Licensed under the MIT License.
