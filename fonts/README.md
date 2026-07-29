# Beatsheet Fonts

This folder contains the four Google Fonts used by Beatsheet for card rendering. They are downloaded on first run, not vendored in the repository.

## Fonts

| Font | File | Weight | Use |
|---|---|---|---|
| Archivo Black | `ArchivoBlack-Regular.ttf` | Black | Display / headlines (all-caps only) |
| Space Grotesk | `SpaceGrotesk-Bold.ttf` | Bold 700 | Wordmark / logo |
| Work Sans | `WorkSans-Medium.ttf` | Medium 500 | Body text / sub-lines |
| IBM Plex Mono | `IBMPlexMono-SemiBold.ttf` | SemiBold 600 | Mono / lists / data |

## Fetching Fonts

Run this once to download all fonts:

```powershell
.\tools\fetch-fonts.ps1
```

The script:
- Skips fonts that already exist
- Verifies downloads are non-empty (catches corrupted files)
- Fails loudly if any download fails

## Licensing

All fonts are from **Google Fonts**, licensed under the **SIL Open Font License 1.1**. See `THIRD-PARTY-NOTICES.md` for full license text.

- **Archivo Black** — Omnibus-Type (https://github.com/Omnibus-Type/Archivo)
- **Space Grotesk** — Florian Karsten (https://github.com/floriankarsten/space-grotesk)
- **Work Sans** — Wei Huang (https://github.com/weissich/work-sans)
- **IBM Plex Mono** — IBM (https://github.com/IBM/plex)
