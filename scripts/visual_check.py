#!/usr/bin/env python3
import argparse
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_DIR = ROOT / "godot"
OUT_DIR = GODOT_DIR / ".visual_check"
DEFAULT_RESOLUTIONS = "1920x1080,1280x720"
EXPECTED_CAPTURES = [
    "01_morning_paper.png",
    "02_head_up_office.png",
    "03_desk_red_pencil_stamps.png",
    "04_phone_contacts.png",
    "05_ledger_settlement.png",
    "06_berlin_night.png",
]


def parse_resolutions(raw: str) -> list[tuple[int, int]]:
    items: list[tuple[int, int]] = []
    for part in raw.split(","):
        cleaned = part.strip().lower()
        if not cleaned:
            continue
        if "x" not in cleaned:
            raise ValueError(f"Invalid resolution format: {part}")
        w_str, h_str = cleaned.split("x", 1)
        w, h = int(w_str), int(h_str)
        if w <= 0 or h <= 0:
            raise ValueError(f"Resolution must be positive: {part}")
        items.append((w, h))
    if not items:
        raise ValueError("No valid resolutions provided.")
    return items


def find_godot_binary() -> str | None:
    return shutil.which("godot") or shutil.which("godot4")


def run_capture(godot_bin: str, width: int, height: int) -> int:
    target_dir = OUT_DIR / f"{width}x{height}"
    target_dir.mkdir(parents=True, exist_ok=True)
    base_cmd = [
        godot_bin,
        "--path",
        str(GODOT_DIR),
        "--resolution",
        f"{width}x{height}",
        "--quit-after",
        "240",
        "--",
        f"--capture-stage2={target_dir}",
    ]
    xvfb = shutil.which("xvfb-run")
    cmd = [xvfb, "-a", *base_cmd] if xvfb else base_cmd
    print(f"Running visual capture {width}x{height}: {' '.join(cmd)}")
    proc = subprocess.run(cmd, cwd=ROOT, check=False)
    if proc.returncode != 0:
        print(f"Visual capture FAILED for {width}x{height} (exit={proc.returncode})", file=sys.stderr)
        return proc.returncode

    missing = [name for name in EXPECTED_CAPTURES if not (target_dir / name).is_file()]
    if missing:
        print(f"Missing captures for {width}x{height}: {', '.join(missing)}", file=sys.stderr)
        return 1
    print(f"Visual capture OK for {width}x{height} -> {target_dir}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Capture dual-resolution Stage 2 screenshots.")
    parser.add_argument(
        "--resolutions",
        default=DEFAULT_RESOLUTIONS,
        help="Comma-separated resolutions (default: 1920x1080,1280x720)",
    )
    args = parser.parse_args()

    try:
        resolutions = parse_resolutions(args.resolutions)
    except ValueError as exc:
        print(f"Argument error: {exc}", file=sys.stderr)
        return 2

    godot_bin = find_godot_binary()
    if godot_bin is None:
        print("Godot binary not found in PATH; cannot run visual capture.", file=sys.stderr)
        return 127

    for width, height in resolutions:
        code = run_capture(godot_bin, width, height)
        if code != 0:
            return code
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
