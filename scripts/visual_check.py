#!/usr/bin/env python3
import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_DIR = ROOT / "godot"
OUT_DIR = GODOT_DIR / ".visual_check"
DEFAULT_RESOLUTIONS = "1920x1080,1280x720"
EXPECTED_CAPTURES = [
    "00_prologue.png",
    "01_head_up_view.png",
    "02_desk_view.png",
    "03_morning_paper.png",
    "04_budget_alloc.png",
    "05_ledger_handover.png",
    "06_ledger_four_books.png",
    "07_family_photo_back.png",
    "08_notice_board.png",
    "09_dossier_review_stamps.png",
    "10_phone_and_contact_card.png",
    "11_desk_drawer.png",
    "12_ledger_settlement.png",
    "13_berlin_night.png",
    "14_overlapping_cards.png",
    "15_berlin_night_dialogue_r1.png",
    "16_berlin_night_dialogue_r3.png",
    "17_quarter_receipt.png",
    "18_berlin_night_cafe.png",
    "19_martin_briefing.png",
    "20_dinner_grey_georg.png",
    "21_unproven_prosecute_and_clock.png",
    "22_stamped_badges.png",
    "23_notice_unproven_warning.png",
    "24_q1_tutorial_desk.png",
    "25_q1_tutorial_ledger.png",
    "26_q1_receipt_next_quarter.png",
    "27_q2_morning_paper.png",
    "28_q2_budget_alloc.png",
    "29_q2_ral_audit_red_pencil.png",
    "30_q2_phone_102.png",
    "31_q2_night_tavern_schmidt.png",
    "32_q2_night_hospital_lehmann.png",
    "33_q2_drawer_price_index.png",
    "34_q3_morning_paper.png",
    "35_q3_price_index_red_pencil.png",
    "36_q3_night_chess_dietrich.png",
    "37_q3_night_beerhall_martin.png",
    "38_q4_morning_paper.png",
    "39_q4_desk_lindner_gift.png",
    "40_q4_winkler_red_pencil.png",
    "41_q4_ledger_special_levy.png",
    "42_q4_night_winter_coal_3opts.png",
    "43_q4_night_meyer_tavern.png",
    "44_q5_morning_paper.png",
    "45_q5_ind_rubber_red_pencil.png",
    "46_q5_night_hartenstein_study.png",
    "47_q5_night_georg_no_favor.png",
    "48_q5_night_georg_favor.png",
    "49_q5_drawer_endorsement_burn.png",
    "50_q6_morning_paper.png",
    "51_q6_wolf_dest_red_pencil.png",
    "52_q6_notice_cigar_warning.png",
    "53_q6_night_prussian_club_lindner.png",
    "54_q6_drawer_wolf_card.png",
    "62_stage8_3_5_martin_brief_overlay.png",
    "63_stage8_3_5_budget_four_pillar.png",
    "64_stage8_3_5_calc_sheet_prosecute_preview.png",
    "65_q7_morning_paper_and_brief.png",
    "66_q7_war029_and_ind031_desk.png",
    "67_q7_berlin_night_erich_cafe.png",
    "68_q7_berlin_night_klara_home.png",
    "69_stage10a_character_card_popup.png",
    "70_stage10a_q4_winkler_incoming_call.png",
    "71_stage10a_q3_desk_sticky_and_weber_note.png",
    "72_stage10a_q3_morning_paper_margin_note.png",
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
    env_bin = os.environ.get("GODOT_BIN", "").strip()
    if env_bin and Path(env_bin).is_file():
        return env_bin
    which_bin = shutil.which("godot") or shutil.which("godot4")
    if which_bin:
        return which_bin
    desktop = Path.home() / "Desktop"
    for candidate in (
        desktop / "Godot_v4.8-stable_win64_console.exe",
        desktop / "Godot_v4.8-stable_win64.exe",
    ):
        if candidate.is_file():
            return str(candidate)
    return None


def run_capture(godot_bin: str, width: int, height: int) -> int:
    target_dir = OUT_DIR / f"{width}x{height}"
    target_dir.mkdir(parents=True, exist_ok=True)
    for stale in EXPECTED_CAPTURES:
        p = target_dir / stale
        if p.exists():
            p.unlink()
    base_cmd = [
        godot_bin,
        "--path",
        str(GODOT_DIR),
        "--resolution",
        f"{width}x{height}",
        "--quit-after",
        "600",
        "--",
        f"--capture-stage36={target_dir}",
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
    parser = argparse.ArgumentParser(description="Capture dual-resolution Stage 3.5 screenshots.")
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
