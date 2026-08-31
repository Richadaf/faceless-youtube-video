# Changelog

All notable changes to Beatsheet are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Optional Windows desktop interface (`beatsheet_studio.py`) for the existing
  transcription, frame-import, cue-sheet, and video-render workflow.

- Open-source community files: `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` (Contributor
  Covenant 2.1), `COPYING.md`, `SECURITY.md`, `SUPPORT.md`, `AUTHORS.md`, `CITATION.cff`,
  `.editorconfig`, and `.github/` issue and pull-request templates.

## [1.0.0] - 2026-07-29

First public release. A complete, standalone faceless-video pipeline: audio in, cue sheet
in the middle, 1920×1080 MP4 out.

### Added

- **`01.transcribe.py`** — word-level transcription via faster-whisper. Outputs
  `.words.json` and a human-readable `.txt`. `--device auto|cpu|cuda` and
  `--model turbo|large-v3`.
- **`02.cleanup-and-beat-grouping.txt`** — LLM prompt that cleans up transcription errors and
  groups words into ~3–5 second beats, enforcing the GAPLESS and MAX HOLD rules.
- **`03.STYLE.txt`** — the locked art direction block (riso duotone, flat cut-paper, two spot
  inks), pasted into every image-generation prompt.
- **`04.generate-frame.txt`** and **`make-images.txt`** — single-frame and bulk image
  generation prompt templates.
- **`make-card.ps1`** — ffmpeg-based 1920×1080 card renderer with four templates:
  `statement`, `framework`, `list`, `outro`.
- **`make-video.ps1`** — ffmpeg slideshow assembler. Cue-sheet timing (explicit timecodes or
  phrase sync via WSL), optional Ken Burns zoom, optional crossfade, configurable fps.
- **`tools/transcribe_words.py`** — WSL-side faster-whisper wrapper with a `--check` self-test.
- **`tools/fetch-fonts.ps1`** — downloads the four OFL fonts from their upstream repositories.
- **Documentation** — `README.md` (quickstart), `docs/PIPELINE.md` (full per-episode SOP),
  `BRAND.md` (the Pulp identity spec), `THIRD-PARTY-NOTICES.md` (font and tool attribution).
- **`LICENSE`** — MIT.

### Changed

Relative to the internal pipeline this was derived from:

- Rebranded to Beatsheet with the **Pulp** identity — Pulp/Indigo/Riso Pink/Riso Blue palette,
  Archivo Black / Space Grotesk / Work Sans / IBM Plex Mono typography, riso duotone cut-paper
  art direction, and the `|||  BEATSHEET` wordmark.
- Machine-specific paths removed in favor of parameters: the faster-whisper model cache is now
  `--model-root` / `BEATSHEET_MODEL_ROOT`, the WSL distribution is `-WslDistro` (default
  `Debian`), and the compute device defaults to CPU via `--device auto`.
- Fonts are fetched at runtime rather than vendored, keeping the repository free of binaries.

[Unreleased]: https://github.com/Richadaf/faceless-youtube-video/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/Richadaf/faceless-youtube-video/releases/tag/v1.0.0
