"""
Launcher that patches the upstream Rinkhals-Timelapse app.py (v1.0.1) before
running it. Upstream is unmaintained, so the fixes live here.

Bug: at the end of a print Moonraker reports state "printing" with progress
100% for a while (end G-code still running). The monitor loop then starts a
"print", immediately sees 100% and stops it, kicks off a render thread and
`continue`s without sleeping. That repeats as fast as it can poll, spawning
dozens of concurrent ffmpeg processes that all write the same mp4 until the
container is OOMKilled. The result is 0/48-byte videos with no thumbnail, and
snapshots are never cleaned up, so every later render gets bigger.

Each patch must match exactly once, so an image bump that changes app.py
fails at startup instead of silently running unpatched code.
"""

import sys
import types

APP = "/app/app.py"

PATCHES = [
    # Don't treat "printing at 100%" (end G-code) as the start of a new print.
    (
        'if state == "printing" and is_active and not is_printing:',
        'if state == "printing" and is_active and not is_printing and print_progress < 100:',
    ),
    # Don't busy-loop right after a print stops.
    (
        "                    last_layer = -1\n                    continue\n",
        "                    last_layer = -1\n                    time.sleep(2)\n                    continue\n",
    ),
    # Only ever run one render (auto or manual) at a time.
    (
        'def render_video(job_name="manual_render"):',
        'def _render_video_unlocked(job_name="manual_render"):',
    ),
    (
        "def get_smart_interval(filename):",
        "_RENDER_LOCK = threading.Lock()\n"
        "\n"
        'def render_video(job_name="manual_render"):\n'
        "    if not _RENDER_LOCK.acquire(blocking=False):\n"
        '        log_it("Render already running, skipped.")\n'
        "        return\n"
        "    try:\n"
        "        _render_video_unlocked(job_name)\n"
        "    finally:\n"
        "        _RENDER_LOCK.release()\n"
        "\n"
        "def get_smart_interval(filename):",
    ),
    # Don't leave a broken mp4 in the gallery when ffmpeg fails.
    (
        '        log_it(f"Render Error: {e}")\n',
        '        log_it(f"Render Error: {e}")\n'
        "        if os.path.exists(output_file): os.remove(output_file)\n",
    ),
]

with open(APP) as f:
    src = f.read()

for old, new in PATCHES:
    count = src.count(old)
    if count != 1:
        sys.exit(f"patch: expected 1 match in {APP}, found {count}: {old.strip()!r}")
    src = src.replace(old, new)

# Run as __main__ with __file__ pointing at /app/app.py, so Flask's root_path
# stays /app (send_from_directory resolves relative dirs against it).
mod = types.ModuleType("__main__")
mod.__file__ = APP
sys.modules["__main__"] = mod
exec(compile(src, APP, "exec"), mod.__dict__)
