#!/usr/bin/env python3
"""Transcribe audio to word-level timestamps using faster-whisper.

Usage:
    python 01.transcribe.py <audio-file> [--device auto|cpu|cuda] [--model turbo|large-v3]

Outputs:
    <audio-file>.words.json  — JSON array: [{word, start, end}, ...]
    <audio-file>.txt         — Human-readable transcript

Examples:
    python 01.transcribe.py episode.m4a
    python 01.transcribe.py episode.m4a --device cuda --model turbo
    python 01.transcribe.py episode.wav --model large-v3
"""
import sys
import json
import argparse
from faster_whisper import WhisperModel


def main():
    ap = argparse.ArgumentParser(
        description="Transcribe audio to word-level timestamps using faster-whisper."
    )
    ap.add_argument("audio", help="Audio file path (.m4a, .mp3, .wav, etc.)")
    ap.add_argument(
        "--device",
        default="auto",
        choices=["auto", "cpu", "cuda"],
        help="Compute device (default: auto = CPU if CUDA unavailable)",
    )
    ap.add_argument(
        "--model",
        default="turbo",
        choices=["turbo", "large-v3"],
        help="Whisper model (default: turbo = fast + accurate)",
    )
    args = ap.parse_args()

    audio_path = args.audio
    base_name = audio_path.rsplit(".", 1)[0]

    print(f"Loading {args.model} model (device: {args.device})...")
    model = WhisperModel(args.model, device=args.device)

    print(f"Transcribing {audio_path}...")
    segments, info = model.transcribe(
        audio_path, word_timestamps=True, vad_filter=True
    )

    words = []
    lines = []
    for seg in segments:
        lines.append(f"[{seg.start:.2f}-{seg.end:.2f}] {seg.text.strip()}")
        for w in seg.words:
            words.append(
                {"word": w.word.strip(), "start": round(w.start, 3), "end": round(w.end, 3)}
            )

    json_path = base_name + ".words.json"
    txt_path = base_name + ".txt"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(words, f, indent=2, ensure_ascii=False)

    with open(txt_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))

    print(f"OK  {len(words)} words -> {json_path}")
    print(f"    Transcript -> {txt_path}")


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)
