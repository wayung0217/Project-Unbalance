#!/usr/bin/env python3
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_DIR = ROOT / "godot"
SIM_DIR = GODOT_DIR / "sim"
DATA_DIR = GODOT_DIR / "data"
UI_DIR = GODOT_DIR / "ui"
SCENES_DIR = GODOT_DIR / "scenes"

SCAN_EXTENSIONS = {".gd", ".tscn", ".tres"}

FORBIDDEN_COLOR_RE = re.compile(r"#(?:000000|ffffff)(?![0-9a-fA-F])", re.IGNORECASE)
FORBIDDEN_TRANS_RE = re.compile(r"\b(?:TRANS_BOUNCE|TRANS_ELASTIC)\b")
FORBIDDEN_SIM_REFS = [
    re.compile(r"godot/ui"),
    re.compile(r"godot/scenes"),
    re.compile(r"res://ui\b"),
    re.compile(r"res://scenes\b"),
    re.compile(r"\bControl\b"),
    re.compile(r"\bCanvasItem\b"),
    re.compile(r"\bNode2D\b"),
    re.compile(r"\bTexture\b"),
]
FORBIDDEN_VISIBLE_CHARS_RE = re.compile(r"[/／|｜]")

NON_DISPLAY_JSON_KEYS = {
    "id",
    "doc_id",
    "ref_id",
    "ext_id",
    "choice_id",
    "quarter_id",
    "act_id",
    "department_id",
    "faction_id",
    "presenter_id",
    "speaker_id",
    "season",
    "season_key",
    "field_a",
    "field_b",
    "field_key",
    "stamp_type",
    "default_on_1800",
    "source",
    "status",
    "unit",
    "path",
    "file_path",
    "formula",
    "note",
    "internal_note",
    "key",
    "code",
    "type",
    "phase",
    "category",
    "schema_version",
    "baseline_version",
}

GD_STRING_RE = re.compile(r'"((?:[^"\\]|\\.)*)"|\'((?:[^\'\\]|\\.)*)\'')
RES_PATH_RE = re.compile(r"^(?:res|user)://")
SNAKE_ID_RE = re.compile(r"^[A-Z0-9_]+$")


def report(violations, path: Path, line_no: int, rule: str, detail: str) -> None:
    rel = path.relative_to(ROOT)
    violations.append(f"{rel}:{line_no} [{rule}] {detail}")


def scan_common_lines(path: Path, violations: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    for idx, line in enumerate(text.splitlines(), start=1):
        for match in FORBIDDEN_COLOR_RE.finditer(line):
            report(
                violations,
                path,
                idx,
                "FORBIDDEN_COLOR",
                f"Disallowed color literal {match.group(0)}",
            )
        for match in FORBIDDEN_TRANS_RE.finditer(line):
            report(
                violations,
                path,
                idx,
                "FORBIDDEN_TRANSITION",
                f"Disallowed transition curve {match.group(0)}",
            )


def scan_sim_boundaries(path: Path, violations: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    for idx, line in enumerate(text.splitlines(), start=1):
        for pattern in FORBIDDEN_SIM_REFS:
            match = pattern.search(line)
            if match:
                report(
                    violations,
                    path,
                    idx,
                    "SIM_BOUNDARY",
                    f"Forbidden UI/scene reference '{match.group(0)}' inside godot/sim/",
                )


def is_non_display_key(key: str) -> bool:
    if key in NON_DISPLAY_JSON_KEYS:
        return True
    return key.endswith(("_id", "_key", "_path", "_code", "_source", "_unit", "_status"))


def find_json_key_line(lines: list[str], key: str, value: str) -> int:
    escaped_key = json.dumps(key, ensure_ascii=False)
    escaped_val = json.dumps(value, ensure_ascii=False)
    for idx, line in enumerate(lines, start=1):
        if escaped_key in line and escaped_val in line:
            return idx
    for idx, line in enumerate(lines, start=1):
        if escaped_val in line:
            return idx
    return 1


def scan_json_value(
    node,
    path: Path,
    lines: list[str],
    violations: list[str],
    parent_key: str = "",
) -> None:
    if isinstance(node, dict):
        for k, v in node.items():
            if is_non_display_key(str(k)):
                continue
            scan_json_value(v, path, lines, violations, str(k))
    elif isinstance(node, list):
        for item in node:
            scan_json_value(item, path, lines, violations, parent_key)
    elif isinstance(node, str):
        if RES_PATH_RE.match(node) or SNAKE_ID_RE.match(node):
            return
        if FORBIDDEN_VISIBLE_CHARS_RE.search(node):
            line_no = find_json_key_line(lines, parent_key, node)
            report(
                violations,
                path,
                line_no,
                "FORBIDDEN_TEXT_CHAR",
                f"Forbidden separator in player-visible field '{parent_key}': {node}",
            )


def scan_data_gd_strings(path: Path, violations: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    in_metadata_block = False
    for idx, line in enumerate(text.splitlines(), start=1):
        stripped = line.lstrip()
        if stripped.startswith("#"):
            continue
        code_part = line.split("#", 1)[0]
        if "const METADATA" in code_part:
            in_metadata_block = True
        if in_metadata_block:
            if stripped == "}":
                in_metadata_block = False
            continue
        for match in GD_STRING_RE.finditer(code_part):
            literal = match.group(1) if match.group(1) is not None else match.group(2)
            if RES_PATH_RE.match(literal) or SNAKE_ID_RE.match(literal):
                continue
            if FORBIDDEN_VISIBLE_CHARS_RE.search(literal):
                report(
                    violations,
                    path,
                    idx,
                    "FORBIDDEN_TEXT_CHAR",
                    f"Forbidden separator in data string literal: {literal}",
                )


def main() -> int:
    violations: list[str] = []

    if GODOT_DIR.exists():
        for path in sorted(GODOT_DIR.rglob("*")):
            if not path.is_file():
                continue
            if ".godot" in path.parts:
                continue
            if path.suffix in SCAN_EXTENSIONS:
                scan_common_lines(path, violations)
            if SIM_DIR in path.parents and path.suffix in SCAN_EXTENSIONS:
                scan_sim_boundaries(path, violations)
            if (UI_DIR in path.parents or SCENES_DIR in path.parents) and path.suffix in SCAN_EXTENSIONS:
                scan_data_gd_strings(path, violations)

    if DATA_DIR.exists():
        for path in sorted(DATA_DIR.rglob("*")):
            if not path.is_file() or path.name == ".gitkeep":
                continue
            if path.suffix == ".json":
                scan_common_lines(path, violations)
                raw = path.read_text(encoding="utf-8")
                lines = raw.splitlines()
                try:
                    payload = json.loads(raw)
                except json.JSONDecodeError as exc:
                    report(violations, path, exc.lineno, "INVALID_JSON", str(exc))
                    continue
                scan_json_value(payload, path, lines, violations)
            elif path.suffix == ".gd":
                scan_data_gd_strings(path, violations)
            elif path.suffix in {".tres", ".tscn", ".yaml", ".yml"}:
                scan_common_lines(path, violations)

    if violations:
        print("Redline lint FAILED:", file=sys.stderr)
        for v in violations:
            print(f"  {v}", file=sys.stderr)
        return 1

    print("Redline lint PASSED (0 violations).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
