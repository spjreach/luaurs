"""Small Tkinter front-end for the Rust Luau CLI.

Run with:  python tools/luau_gui.py

Code tab: type code in the editor, press Ctrl+Enter (or the Run button) to
execute it with the release luau.exe and see stdout/stderr in the bottom pane.
Native code generation (the JIT) is on by default; the toolbar toggles it and
picks the optimization (-O) and debug (-g) levels. A run is killed after
TIMEOUT_SECONDS so a runaway loop cannot freeze the machine.

FFlags tab: every flag the selected luau.exe registers (`--fflags-list`),
grouped as feature / tuning / debug. Flags changed from their defaults are
passed as `--fflags=Name=value,...` on each run, and remembered between
sessions (in ~/.luau_gui.json).
"""

import json
import os
import subprocess
import tempfile
import time
import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext
from tkinter import ttk

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_EXE = os.path.join(ROOT, "target", "release", "luau.exe")
TIMEOUT_SECONDS = 5000
SETTINGS = os.path.join(os.path.expanduser("~"), ".luau_gui.json")
CLASSES = ("feature", "tuning", "debug")

SAMPLE = """print("hello from Luau")
local t = {}
for i = 1, 5 do t[i] = i * i end
print(table.concat(t, ", "))

-- Turn on LuaursEnum and LuaursMatch in the FFlags tab to run this:
-- enum Shape { Circle(r), Rect(w, h) }
-- local function area(s)
--     return match s
--         when Shape.Circle(r) then math.pi * r * r
--         when Shape.Rect(w, h) then w * h
--     end
-- end
-- print(area(Shape.Rect(2, 3)), area(Shape.Circle(1)))
"""


class Flag:
    def __init__(self, name: str, cls: str, default: str, doc: str) -> None:
        self.name = name
        self.cls = cls
        self.default = default
        self.doc = doc
        self.is_bool = default in ("true", "false")
        self.var: tk.Variable | None = None
        self.row: ttk.Frame | None = None

    def value(self) -> str:
        assert self.var is not None
        v = self.var.get()
        if self.is_bool:
            return "true" if v else "false"
        return str(v).strip()

    def changed(self) -> bool:
        return self.value() != self.default and self.value() != ""

    def reset(self) -> None:
        assert self.var is not None
        self.var.set(self.default == "true" if self.is_bool else self.default)


def parse_flag_list(text: str) -> list[Flag]:
    flags = []
    for line in text.splitlines():
        # "Name [class] default=value  description"
        try:
            head, doc = line.split("  ", 1) if "  " in line else (line, "")
            name, cls, default = head.split(" ", 2)
            cls = cls.strip("[]")
            default = default.removeprefix("default=")
        except ValueError:
            continue
        flags.append(Flag(name, cls, default, doc.strip()))
    return flags


class LuauGui:
    def __init__(self, root: tk.Tk) -> None:
        root.title("luaurs scratchpad")
        root.geometry("1000x760")
        self.root = root

        saved = self.load_settings()
        self.exe = tk.StringVar(value=saved.get("exe") or DEFAULT_EXE)
        self.status = tk.StringVar(value="Ready")
        self.codegen = tk.BooleanVar(value=saved.get("codegen", True))
        self.opt_level = tk.StringVar(value=saved.get("opt", "0"))
        self.debug_level = tk.StringVar(value=saved.get("debug", "2"))
        self.saved_flags: dict[str, str] = saved.get("flags", {})
        self.flags: list[Flag] = []

        toolbar = ttk.Frame(root, padding=(6, 6, 6, 0))
        toolbar.pack(fill=tk.X)
        ttk.Button(toolbar, text="Run (Ctrl+Enter)", command=self.run).pack(side=tk.LEFT)
        ttk.Button(toolbar, text="Clear output", command=self.clear_output).pack(side=tk.LEFT, padx=(6, 0))
        ttk.Button(toolbar, text="Open...", command=self.open_file).pack(side=tk.LEFT, padx=(6, 0))
        ttk.Button(toolbar, text="Save...", command=self.save_file).pack(side=tk.LEFT, padx=(6, 0))
        ttk.Checkbutton(toolbar, text="Native codegen (JIT)", variable=self.codegen).pack(side=tk.LEFT, padx=(12, 0))
        ttk.Label(toolbar, text="-O").pack(side=tk.LEFT, padx=(12, 0))
        ttk.Combobox(toolbar, textvariable=self.opt_level, values=("0", "1", "2"), width=3, state="readonly").pack(side=tk.LEFT)
        ttk.Label(toolbar, text="-g").pack(side=tk.LEFT, padx=(8, 0))
        ttk.Combobox(toolbar, textvariable=self.debug_level, values=("0", "1", "2"), width=3, state="readonly").pack(side=tk.LEFT)

        exe_row = ttk.Frame(root, padding=(6, 6, 6, 0))
        exe_row.pack(fill=tk.X)
        ttk.Label(exe_row, text="luau.exe:").pack(side=tk.LEFT)
        ttk.Entry(exe_row, textvariable=self.exe).pack(side=tk.LEFT, fill=tk.X, expand=True, padx=(6, 0))
        ttk.Button(exe_row, text="Reload flags", command=self.load_flags).pack(side=tk.LEFT, padx=(6, 0))

        self.tabs = ttk.Notebook(root)
        self.tabs.pack(fill=tk.BOTH, expand=True, padx=6, pady=6)

        # --- Code tab
        code_tab = ttk.Frame(self.tabs)
        self.tabs.add(code_tab, text="Code")
        panes = ttk.PanedWindow(code_tab, orient=tk.VERTICAL)
        panes.pack(fill=tk.BOTH, expand=True)
        code_frame = ttk.Frame(panes)
        self.code = scrolledtext.ScrolledText(code_frame, wrap=tk.NONE, undo=True, font=("Consolas", 11))
        self.code.pack(fill=tk.BOTH, expand=True)
        self.code.insert("1.0", SAMPLE)
        self.code.bind("<Control-Return>", lambda _event: (self.run(), "break")[1])
        panes.add(code_frame, weight=3)
        out_frame = ttk.Frame(panes)
        ttk.Label(out_frame, text="Output").pack(anchor=tk.W)
        self.output = scrolledtext.ScrolledText(out_frame, wrap=tk.WORD, state=tk.DISABLED, font=("Consolas", 10))
        self.output.pack(fill=tk.BOTH, expand=True)
        self.output.tag_configure("stderr", foreground="#b00020")
        self.output.tag_configure("info", foreground="#666666")
        panes.add(out_frame, weight=2)

        # --- FFlags tab
        flags_tab = ttk.Frame(self.tabs)
        self.tabs.add(flags_tab, text="FFlags")
        bar = ttk.Frame(flags_tab, padding=(0, 6, 0, 6))
        bar.pack(fill=tk.X)
        ttk.Label(bar, text="Search:").pack(side=tk.LEFT)
        self.search = tk.StringVar()
        self.search.trace_add("write", lambda *_: self.filter_flags())
        ttk.Entry(bar, textvariable=self.search, width=30).pack(side=tk.LEFT, padx=(6, 12))
        self.only_changed = tk.BooleanVar(value=False)
        ttk.Checkbutton(bar, text="Only changed", variable=self.only_changed, command=self.filter_flags).pack(side=tk.LEFT)
        self.show = {c: tk.BooleanVar(value=True) for c in CLASSES}
        for c in CLASSES:
            ttk.Checkbutton(bar, text=c, variable=self.show[c], command=self.filter_flags).pack(side=tk.LEFT, padx=(8, 0))
        ttk.Button(bar, text="Reset all", command=self.reset_flags).pack(side=tk.RIGHT)

        body = ttk.Frame(flags_tab)
        body.pack(fill=tk.BOTH, expand=True)
        self.canvas = tk.Canvas(body, highlightthickness=0)
        scroll = ttk.Scrollbar(body, orient=tk.VERTICAL, command=self.canvas.yview)
        self.canvas.configure(yscrollcommand=scroll.set)
        scroll.pack(side=tk.RIGHT, fill=tk.Y)
        self.canvas.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        self.flag_frame = ttk.Frame(self.canvas)
        self.flag_window = self.canvas.create_window((0, 0), window=self.flag_frame, anchor=tk.NW)
        self.flag_frame.bind("<Configure>", lambda _e: self.canvas.configure(scrollregion=self.canvas.bbox("all")))
        self.canvas.bind("<Configure>", lambda e: self.canvas.itemconfigure(self.flag_window, width=e.width))
        self.canvas.bind_all("<MouseWheel>", self.on_wheel)

        self.preview = tk.StringVar(value="")
        ttk.Label(flags_tab, textvariable=self.preview, anchor=tk.W, wraplength=950, foreground="#333366").pack(fill=tk.X, pady=(6, 0))

        ttk.Label(root, textvariable=self.status, anchor=tk.W).pack(fill=tk.X, padx=6, pady=(0, 6))
        root.protocol("WM_DELETE_WINDOW", self.close)
        self.load_flags()

    # --- settings
    def load_settings(self) -> dict:
        try:
            with open(SETTINGS, "r", encoding="utf-8") as handle:
                return json.load(handle)
        except (OSError, ValueError):
            return {}

    def save_settings(self) -> None:
        data = {
            "exe": self.exe.get(),
            "codegen": self.codegen.get(),
            "opt": self.opt_level.get(),
            "debug": self.debug_level.get(),
            "flags": {f.name: f.value() for f in self.flags if f.changed()} if self.flags else self.saved_flags,
        }
        try:
            with open(SETTINGS, "w", encoding="utf-8") as handle:
                json.dump(data, handle, indent=1)
        except OSError:
            pass

    def close(self) -> None:
        self.save_settings()
        self.root.destroy()

    # --- flags
    def load_flags(self) -> None:
        exe = self.exe.get().strip()
        if self.flags:
            self.saved_flags = {f.name: f.value() for f in self.flags if f.changed()}
        for child in self.flag_frame.winfo_children():
            child.destroy()
        self.flags = []
        try:
            out = subprocess.run([exe, "--fflags-list"], capture_output=True, text=True, timeout=10).stdout
        except (OSError, subprocess.TimeoutExpired) as error:
            ttk.Label(self.flag_frame, text=f"Could not list flags from {exe}: {error}").pack(anchor=tk.W)
            return
        self.flags = parse_flag_list(out)
        for cls in CLASSES:
            group = [f for f in self.flags if f.cls == cls]
            if not group:
                continue
            header = ttk.Label(self.flag_frame, text=f"{cls.capitalize()} ({len(group)})", font=("Segoe UI", 10, "bold"))
            header.pack(anchor=tk.W, pady=(10, 2))
            header.cls_header = cls  # type: ignore[attr-defined]
            for f in group:
                self.make_row(f)
        self.update_preview()
        self.filter_flags()
        self.status.set(f"{len(self.flags)} flags from {exe}")

    def make_row(self, f: Flag) -> None:
        row = ttk.Frame(self.flag_frame)
        f.row = row
        saved = self.saved_flags.get(f.name)
        if f.is_bool:
            f.var = tk.BooleanVar(value=(saved if saved is not None else f.default) == "true")
            ttk.Checkbutton(row, text=f.name, variable=f.var, width=34).pack(side=tk.LEFT)
        else:
            f.var = tk.StringVar(value=saved if saved is not None else f.default)
            ttk.Label(row, text=f.name, width=34).pack(side=tk.LEFT)
            ttk.Entry(row, textvariable=f.var, width=10).pack(side=tk.LEFT, padx=(0, 8))
        f.var.trace_add("write", lambda *_: self.update_preview())
        ttk.Label(row, text=f"(default {f.default})  {f.doc}", foreground="#666666").pack(side=tk.LEFT, fill=tk.X)

    def filter_flags(self) -> None:
        needle = self.search.get().strip().lower()
        for child in self.flag_frame.winfo_children():
            child.pack_forget()
        for cls in CLASSES:
            if not self.show[cls].get():
                continue
            rows = [
                f for f in self.flags
                if f.cls == cls
                and (not needle or needle in f.name.lower() or needle in f.doc.lower())
                and (not self.only_changed.get() or f.changed())
            ]
            if not rows:
                continue
            for child in self.flag_frame.winfo_children():
                if getattr(child, "cls_header", None) == cls:
                    child.pack(anchor=tk.W, pady=(10, 2))
            for f in rows:
                assert f.row is not None
                f.row.pack(fill=tk.X, anchor=tk.W)
        self.canvas.yview_moveto(0)

    def reset_flags(self) -> None:
        for f in self.flags:
            f.reset()
        self.filter_flags()

    def flag_arg(self) -> str | None:
        changed = [f"{f.name}={f.value()}" for f in self.flags if f.changed()]
        return "--fflags=" + ",".join(changed) if changed else None

    def update_preview(self) -> None:
        arg = self.flag_arg()
        self.preview.set(arg if arg else "All flags at their defaults.")
        n = sum(1 for f in self.flags if f.changed())
        self.tabs.tab(1, text=f"FFlags ({n} changed)" if n else "FFlags")

    def on_wheel(self, event: tk.Event) -> None:
        if self.tabs.index(self.tabs.select()) == 1:
            self.canvas.yview_scroll(int(-event.delta / 120), "units")

    # --- code
    def append(self, text: str, tag: str | None = None) -> None:
        self.output.configure(state=tk.NORMAL)
        self.output.insert(tk.END, text, tag)
        self.output.see(tk.END)
        self.output.configure(state=tk.DISABLED)

    def clear_output(self) -> None:
        self.output.configure(state=tk.NORMAL)
        self.output.delete("1.0", tk.END)
        self.output.configure(state=tk.DISABLED)

    def open_file(self) -> None:
        path = filedialog.askopenfilename(filetypes=[("Luau scripts", "*.luau *.lua"), ("All files", "*.*")])
        if path:
            with open(path, "r", encoding="utf-8") as handle:
                self.code.delete("1.0", tk.END)
                self.code.insert("1.0", handle.read())
            self.status.set(f"Loaded {path}")

    def save_file(self) -> None:
        path = filedialog.asksaveasfilename(defaultextension=".luau", filetypes=[("Luau scripts", "*.luau"), ("All files", "*.*")])
        if path:
            with open(path, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(self.code.get("1.0", "end-1c"))
            self.status.set(f"Saved {path}")

    def run(self) -> None:
        exe = self.exe.get().strip()
        if not os.path.isfile(exe):
            messagebox.showerror("Luau", f"Executable not found:\n{exe}")
            return
        self.tabs.select(0)
        source = self.code.get("1.0", "end-1c")
        self.clear_output()
        self.status.set("Running...")
        self.root.update_idletasks()

        fd, path = tempfile.mkstemp(prefix="luau_gui_", suffix=".luau")
        try:
            with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(source)
            args = [exe, "--codegen" if self.codegen.get() else "--no-codegen", f"-O{self.opt_level.get()}", f"-g{self.debug_level.get()}"]
            flag_arg = self.flag_arg()
            if flag_arg:
                args.append(flag_arg)
            args.append(path)
            started = time.perf_counter()
            completed = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=TIMEOUT_SECONDS)
            elapsed = time.perf_counter() - started
        except subprocess.TimeoutExpired as expired:
            out = expired.stdout or ""
            err = expired.stderr or ""
            if isinstance(out, bytes):
                out = out.decode("utf-8", "replace")
            if isinstance(err, bytes):
                err = err.decode("utf-8", "replace")
            if out:
                self.append(out)
            if err:
                self.append(err, "stderr")
            self.append(f"\n[timeout after {TIMEOUT_SECONDS}s; process killed]\n", "stderr")
            self.status.set(f"Timed out after {TIMEOUT_SECONDS}s")
            return
        except OSError as error:
            self.append(f"{error}\n", "stderr")
            self.status.set("Failed to start luau.exe")
            return
        finally:
            try:
                os.remove(path)
            except OSError:
                pass

        if completed.stdout:
            self.append(completed.stdout)
        if completed.stderr:
            self.append(completed.stderr, "stderr")
        code = completed.returncode
        mode = "JIT" if self.codegen.get() else "interpreter"
        result = "Finished" if code == 0 else f"Exited with code {code}"
        self.status.set(f"{result} in {elapsed * 1000:.0f} ms ({mode}, {' '.join(args[1:-1])})")


def main() -> None:
    root = tk.Tk()
    LuauGui(root)
    root.mainloop()


if __name__ == "__main__":
    main()
