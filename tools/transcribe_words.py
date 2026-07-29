#!/usr/bin/env python3
"""Transcribe an audio file to word-level timestamps using faster-whisper.

Emits a JSON array: [{"word": "...", "start": 1.23, "end": 1.45}, ...].

Usage:
    python3 transcribe_words.py <audio> <out.json> [--model large-v3] [--lang en] [--model-root /path]
    python3 transcribe_words.py --check          # plumbing self-test, no model load
"""
import argparse
import json
import os
import sys


def check():
    """Validate the environment without loading the (multi-GB) model."""
    try:
        import faster_whisper
    except ImportError:
        print("FATAL: faster_whisper not installed. See https://github.com/SYSTRAN/faster-whisper", file=sys.stderr)
        return 1
    print("python      :", sys.executable)
    print("faster_whisper:", faster_whisper.__version__)
    print("OK")
    return 0


def transcribe(audio, out_json, model_name, lang, model_root):
    from faster_whisper import WhisperModel

    kwargs = {
        "device": "cpu",
        "compute_type": "int8",
    }
    if model_root:
        kwargs["download_root"] = model_root
        kwargs["local_files_only"] = True

    model = WhisperModel(model_name, **kwargs)
    segments, _info = model.transcribe(
        audio,
        language=lang,
        word_timestamps=True,
        vad_filter=True,
    )

    words = []
    for seg in segments:
        for w in (seg.words or []):
            words.append(
                {"word": w.word.strip(), "start": round(w.start, 3), "end": round(w.end, 3)}
            )

    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(words, f, ensure_ascii=False, indent=2)
    print(f"wrote {len(words)} words -> {out_json}")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("audio", nargs="?")
    ap.add_argument("out_json", nargs="?")
    ap.add_argument("--model", default="large-v3")
    ap.add_argument("--lang", default="en")
    ap.add_argument("--model-root", default="", help="faster-whisper model cache directory (env: BEATSHEET_MODEL_ROOT)")
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()

    if args.check:
        return check()

    if not args.audio or not args.out_json:
        ap.error("audio and out_json are required unless --check is given")

    model_root = args.model_root or os.environ.get("BEATSHEET_MODEL_ROOT", "")
    return transcribe(args.audio, args.out_json, args.model, args.lang, model_root)


if __name__ == "__main__":
    sys.exit(main())
