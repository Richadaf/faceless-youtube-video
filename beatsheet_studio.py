"""A small Windows GUI for the Beatsheet audio-to-video workflow.

Run with: python beatsheet_studio.py
"""

from __future__ import annotations

import os
import queue
import shutil
import subprocess
import sys
import threading
import tkinter as tk
from pathlib import Path
from tkinter import filedialog, messagebox, scrolledtext, ttk


ROOT = Path(__file__).resolve().parent
INPUT = ROOT / "input"
AUDIO_EXTENSIONS = {".mp3", ".m4a", ".wav", ".aac", ".flac", ".ogg"}
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}


class BeatsheetStudio(tk.Tk):
    """Tkinter front end for the existing command-line pipeline."""

    def __init__(self) -> None:
        super().__init__()
        self.title("Beatsheet Studio")
        self.geometry("980x680")
        self.minsize(820, 560)
        self.events: queue.Queue[tuple[str, str]] = queue.Queue()
        self.audio = tk.StringVar()
        self.cues = tk.StringVar()
        self.ken_burns = tk.BooleanVar(value=True)
        self.crossfade = tk.BooleanVar(value=True)
        self._build_ui()
        self.refresh_files()
        self.after(150, self._drain_events)

    def _build_ui(self) -> None:
        outer = ttk.Frame(self, padding=20)
        outer.pack(fill="both", expand=True)
        outer.columnconfigure(0, weight=3)
        outer.columnconfigure(1, weight=2)
        outer.rowconfigure(1, weight=1)

        ttk.Label(outer, text="Beatsheet Studio", font=("Segoe UI", 22, "bold")).grid(row=0, column=0, sticky="w")
        ttk.Label(outer, text="A local interface for the audio → beats → frames → MP4 workflow.").grid(
            row=0, column=1, sticky="e"
        )

        workflow = ttk.LabelFrame(outer, text="Episode workflow", padding=16)
        workflow.grid(row=1, column=0, sticky="nsew", padx=(0, 12), pady=(16, 0))
        workflow.columnconfigure(1, weight=1)
        self._step(workflow, 0, "1", "Add narration", "Copy a voiceover file into input/.", self.add_audio)
        self._step(workflow, 1, "2", "Transcribe", "Create a transcript and word-level timestamps.", self.transcribe)
        self._step(workflow, 2, "3", "Open prompt files", "Use the beat-grouping and style prompts to plan your frames.", self.open_prompts)
        self._step(workflow, 3, "4", "Add frames", "Copy your generated images into input/.", self.add_frames)
        self._step(workflow, 4, "5", "Render video", "Build the MP4 using frames, narration, and optional cues.", self.render_video)

        options = ttk.Frame(workflow)
        options.grid(row=5, column=0, columnspan=2, sticky="ew", pady=(12, 0))
        ttk.Checkbutton(options, text="Ken Burns motion", variable=self.ken_burns).pack(side="left")
        ttk.Checkbutton(options, text="0.4s crossfade", variable=self.crossfade).pack(side="left", padx=12)
        ttk.Button(options, text="Refresh files", command=self.refresh_files).pack(side="right")

        files = ttk.LabelFrame(outer, text="Current episode", padding=12)
        files.grid(row=1, column=1, sticky="new", pady=(16, 0))
        ttk.Label(files, text="Narration audio").pack(anchor="w")
        self.audio_box = ttk.Combobox(files, textvariable=self.audio, state="readonly")
        self.audio_box.pack(fill="x", pady=(3, 12))
        ttk.Label(files, text="Cue sheet (optional)").pack(anchor="w")
        self.cues_box = ttk.Combobox(files, textvariable=self.cues, state="readonly")
        self.cues_box.pack(fill="x", pady=(3, 7))
        ttk.Button(files, text="Choose cue sheet...", command=self.choose_cues).pack(anchor="e")
        ttk.Separator(files).pack(fill="x", pady=14)
        ttk.Label(files, text="Use explicit timecodes in cue sheets when WSL is unavailable.", wraplength=260).pack(anchor="w")
        ttk.Button(files, text="Open project folder", command=lambda: self.open_path(ROOT)).pack(anchor="w", pady=(12, 0))
        ttk.Button(files, text="Open output.mp4", command=self.open_output).pack(anchor="w", pady=(6, 0))

        activity = ttk.LabelFrame(outer, text="Activity", padding=8)
        activity.grid(row=2, column=0, columnspan=2, sticky="nsew", pady=(16, 0))
        self.log = scrolledtext.ScrolledText(activity, height=9, wrap="word", state="disabled", font=("Consolas", 9))
        self.log.pack(fill="both", expand=True)
        self.note("Ready. Add a narrated audio file to begin.")

    def _step(self, parent: ttk.Widget, row: int, number: str, title: str, description: str, command) -> None:
        ttk.Label(parent, text=number, font=("Segoe UI", 14, "bold"), width=3).grid(row=row, column=0, sticky="nw", pady=8)
        content = ttk.Frame(parent)
        content.grid(row=row, column=1, sticky="ew", pady=8)
        content.columnconfigure(0, weight=1)
        ttk.Label(content, text=title, font=("Segoe UI", 11, "bold")).grid(row=0, column=0, sticky="w")
        ttk.Label(content, text=description, wraplength=420).grid(row=1, column=0, sticky="w", pady=(2, 5))
        ttk.Button(content, text=title, command=command).grid(row=0, column=1, rowspan=2, padx=(12, 0))

    def note(self, text: str) -> None:
        self.log.configure(state="normal")
        self.log.insert("end", text.rstrip() + "\n")
        self.log.see("end")
        self.log.configure(state="disabled")

    def _drain_events(self) -> None:
        while not self.events.empty():
            kind, text = self.events.get_nowait()
            self.note(text)
            if kind == "done":
                self.refresh_files()
                messagebox.showinfo("Beatsheet Studio", "Task completed. See Activity for details.")
            elif kind == "error":
                messagebox.showerror("Beatsheet Studio", "Task failed. See Activity for details.")
        self.after(150, self._drain_events)

    def refresh_files(self) -> None:
        INPUT.mkdir(exist_ok=True)
        audio_files = sorted(str(path.relative_to(ROOT)) for path in INPUT.iterdir() if path.suffix.lower() in AUDIO_EXTENSIONS)
        cue_files = sorted(
            str(path.relative_to(ROOT))
            for path in ROOT.glob("*.txt")
            if path.name not in {"02.cleanup-and-beat-grouping.txt", "03.STYLE.txt", "04.generate-frame.txt", "make-images.txt"}
        )
        self.audio_box["values"] = audio_files
        self.cues_box["values"] = cue_files
        if audio_files and self.audio.get() not in audio_files:
            self.audio.set(audio_files[0])
        if cue_files and self.cues.get() not in cue_files:
            self.cues.set(cue_files[0])

    def add_audio(self) -> None:
        source = filedialog.askopenfilename(title="Choose narration audio", filetypes=[("Audio", "*.mp3 *.m4a *.wav *.aac *.flac *.ogg"), ("All files", "*.*")])
        if source:
            destination = INPUT / Path(source).name
            if Path(source).resolve() != destination.resolve():
                shutil.copy2(source, destination)
            self.audio.set(str(destination.relative_to(ROOT)))
            self.note(f"Narration ready: {destination.name}")
            self.refresh_files()

    def add_frames(self) -> None:
        sources = filedialog.askopenfilenames(title="Choose generated frames", filetypes=[("Images", "*.png *.jpg *.jpeg *.webp *.bmp"), ("All files", "*.*")])
        for source in sources:
            shutil.copy2(source, INPUT / Path(source).name)
        if sources:
            self.note(f"Added {len(sources)} frame(s) to input/.")

    def choose_cues(self) -> None:
        source = filedialog.askopenfilename(title="Choose cue sheet", initialdir=ROOT, filetypes=[("Text files", "*.txt"), ("All files", "*.*")])
        if source:
            path = Path(source).resolve()
            self.cues.set(str(path.relative_to(ROOT)) if ROOT in path.parents else str(path))

    def transcribe(self) -> None:
        if not self.audio.get():
            messagebox.showwarning("Narration required", "Add a narration audio file first.")
            return
        self.run([sys.executable, "01.transcribe.py", self.audio.get()], "Transcription")

    def open_prompts(self) -> None:
        self.open_path(ROOT / "02.cleanup-and-beat-grouping.txt")
        self.open_path(ROOT / "03.STYLE.txt")

    def render_video(self) -> None:
        if not self.audio.get():
            messagebox.showwarning("Narration required", "Add a narration audio file first.")
            return
        command = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "make-video.ps1", "-InputDir", "input", "-Output", "output.mp4"]
        if self.cues.get():
            command += ["-Cues", self.cues.get()]
        if self.ken_burns.get():
            command.append("-KenBurns")
        if self.crossfade.get():
            command += ["-Crossfade", "0.4"]
        self.run(command, "Video render")

    def run(self, command: list[str], label: str) -> None:
        self.note(f"{label} started...")

        def worker() -> None:
            try:
                result = subprocess.run(command, cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=False)
                if result.stdout:
                    self.events.put(("log", result.stdout))
                status = "completed." if result.returncode == 0 else f"failed (exit {result.returncode})."
                self.events.put(("done" if result.returncode == 0 else "error", f"{label} {status}"))
            except OSError as error:
                self.events.put(("error", f"{label} failed: {error}"))

        threading.Thread(target=worker, daemon=True).start()

    def open_output(self) -> None:
        output = ROOT / "output.mp4"
        if output.exists():
            self.open_path(output)
        else:
            messagebox.showinfo("Beatsheet Studio", "No output.mp4 has been rendered yet.")

    @staticmethod
    def open_path(path: Path) -> None:
        os.startfile(path)  # type: ignore[attr-defined]


if __name__ == "__main__":
    BeatsheetStudio().mainloop()
