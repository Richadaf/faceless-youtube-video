# Summary

<!-- What does this change, and why? One or two sentences. Link the issue it closes: "Closes #12" -->

## Which part of the pipeline does this touch?

<!-- Delete what doesn't apply -->

- [ ] 1 — Transcription (`01.transcribe.py`, `tools/transcribe_words.py`)
- [ ] 2 — Beat grouping prompt (`02.cleanup-and-beat-grouping.txt`)
- [ ] 3 — Style block (`03.STYLE.txt`)
- [ ] 4 — Frame generation prompts (`04.generate-frame.txt`, `make-images.txt`)
- [ ] 5 — Card rendering (`make-card.ps1`)
- [ ] 5 — Video assembly (`make-video.ps1`)
- [ ] Tooling / setup (`tools/`)
- [ ] Documentation only

## How I tested this

<!-- Paste the commands you actually ran and their output. "Looks fine" is not a test. -->

```
```

<!-- Delete the checks that don't apply to your change -->

- [ ] `python -m py_compile 01.transcribe.py tools/transcribe_words.py`
- [ ] `python tools/transcribe_words.py --check` exits 0
- [ ] PowerShell scripts parse (`[Parser]::ParseFile`)
- [ ] `.\make-card.ps1 -Template statement -Out test.png -Lines "Timing is","the product."` renders
- [ ] End-to-end: `.\make-video.ps1 -Cues cues.txt` produces a correctly synced MP4

## Checklist

- [ ] Title follows Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`)
- [ ] No media, fonts, or other binaries committed (`.gitignore` should already cover it)
- [ ] No hardcoded machine paths — no `/home/...`, no `-d Debian`, no `device="cuda"`
- [ ] `03.STYLE.txt` art direction unchanged (it's locked — see CONTRIBUTING.md)
- [ ] Project identity unchanged — `|||  BEATSHEET` wordmark, Pulp palette (see BRAND.md)
- [ ] PowerShell comment-based help updated if I added or changed a parameter
- [ ] Console output is ASCII-only (PowerShell 5.1 codepage)
- [ ] `CHANGELOG.md` entry added under `## [Unreleased]` if this is user-visible
- [ ] `README.md` / `docs/PIPELINE.md` updated if behavior changed
- [ ] Beat timing changes preserve GAPLESS and MAX HOLD (≤6s per frame)

## Screenshots

<!-- If this changes rendered output, show before and after. -->
