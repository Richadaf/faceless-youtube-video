# Security Policy

## Supported Versions

Beatsheet is a small pipeline maintained by one person. Only the latest `main` is supported.

| Version | Supported |
|---|---|
| `main` (latest) | ✅ |
| Older tags | ❌ — please update |

## Reporting a Vulnerability

**Do not open a public issue for a security problem.**

Email **richardfamoroti@gmail.com** with:

- What the issue is, and which file or command it affects
- Steps to reproduce — a minimal cue sheet, filename, or input that triggers it
- What an attacker gains
- Your assessment of severity, if you have one

You'll get an acknowledgement within about **7 days**. If a fix is warranted, it lands on
`main` and gets a `CHANGELOG.md` entry crediting you, unless you'd rather stay anonymous.

There is no bug bounty. This is a hobby-scale open-source project — I can offer credit and a
prompt fix, nothing more.

## Threat Model

Beatsheet takes files you supply and shells out to external programs. That's the whole attack
surface, and it's worth being specific about it:

**In scope:**

- **Argument or command injection through filenames and cue-sheet text.** `make-video.ps1` and
  `make-card.ps1` build ffmpeg filter graphs from user-supplied strings — image filenames, cue
  phrases, `-Lines` text passed to `drawtext`. If a crafted filename or cue line can escape
  its quoting and execute something, that's a real bug. Report it.
- **Path traversal** — a cue sheet or template parameter that writes outside the intended
  output directory.
- **Unsafe WSL invocation** — `make-video.ps1` calls into WSL for phrase sync; injection through
  the distro name or the passed paths counts.
- **Insecure downloads** — `tools/fetch-fonts.ps1` fetches fonts over the network. Issues with
  how those are retrieved or verified are in scope.
- **Unsafe deserialization** of `.words.json` or cue sheets.

**Out of scope:**

- Vulnerabilities in **ffmpeg**, **Python**, **faster-whisper**, or **Whisper models**. Report
  those upstream — see `THIRD-PARTY-NOTICES.md` for links. If Beatsheet uses one of them in a
  way that *creates* an exposure that wouldn't otherwise exist, that part is in scope.
- Anything requiring the attacker to already have code execution on your machine. If someone
  can edit your `cues.txt`, they can also run PowerShell directly.
- Resource exhaustion from rendering a very long video. That's ffmpeg working as intended.

## For Users

Two practical notes, since this pipeline is often pointed at files from elsewhere:

- **Cue sheets and filenames are code-adjacent.** Treat a cue sheet from an untrusted source
  the way you'd treat a shell script from that source.
- **Media files are parsed by ffmpeg and Whisper.** A malicious audio or image file is an
  attack on those tools, not on Beatsheet. Keep ffmpeg current.
