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
FORBIDDEN_FORM_WIDGET_RE = re.compile(r"\b(?:SpinBox|LineEdit|OptionButton)\b")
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
FORBIDDEN_PAREN_NUM_RE = re.compile(r"[（(][^）)]*\d+[^）)]*[）)]")
PURE_YEAR_PAREN_RE = re.compile(r"^[（(](?:19|20)\d{2}[）)]$")
FORBIDDEN_INTERNAL_CODE_RE = re.compile(r"[A-Z]{2,}_[A-Z0-9_]+")
CJK_RE = re.compile(r"[\u4e00-\u9fff]")

AI_SLOP_BLACKLIST = (
    "4＋1",
    "4+1",
    "印章托盤",
    "停筆抉擇",
    "隨時可檢視",
    "無論有無矛盾",
    "點兩格",
    "案頭稽查工具",
    "手算便條",
    "待輸入",
    "ARCHIVE_",
)

NARRATIVE_SLOP_BLACKLIST = (
    "點擊",
    "按鈕",
    "歸零",
    "不僅是",
    "更是",
    "在這個時代",
    "冰冷的數字",
)

NARRATIVE_JSON_SECTIONS = {
    "prologue",
    "budget_hints",
    "handover_note",
    "phone_extensions",
    "deputy_audit_copy_doc",
    "morning_paper",
    "drawer_items",
    "berlin_night_choices",
}

BUTTON_WHITELIST_PREFIXES = (
    "dialogue_",
    "field_",
    "archive_item_",
    "choice_",
)

LABEL_WHITELIST_PREFIXES = (
    "doc_",
    "narrative_",
    "dialogue_",
    "ledger_",
    "receipt_",
    "toast_",
    "slot_",
    "story_",
)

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
    "portrait_art_id",
    "portrait_path",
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
TEXT_ASSIGN_RE = re.compile(
    r"(?:self\.)?([A-Za-z_][A-Za-z0-9_]*)\.(text|tooltip_text)\s*=\s*(?:\"((?:[^\"\\]|\\.)*)\"|'((?:[^'\\]|\\.)*)')"
)
TSCN_TEXT_ASSIGN_RE = re.compile(r'\btext\s*=\s*"((?:[^"\\]|\\.)*)"')
VAR_DECL_TYPE_RE = re.compile(
    r"\b(?:var\s+)([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*([A-Za-z0-9_]+)|:=\s*([A-Za-z0-9_]+)\.new)"
)
RES_PATH_RE = re.compile(r"^(?:res|user)://")
SNAKE_ID_RE = re.compile(r"^[A-Z0-9_]+$")


def report(violations: list[str], path: Path, line_no: int, rule: str, detail: str) -> None:
    rel = path.relative_to(ROOT)
    violations.append(f"{rel}:{line_no} [{rule}] {detail}")


def count_cjk(text: str) -> int:
    return len(CJK_RE.findall(text))


def check_visible_string_rules(
    violations: list[str],
    path: Path,
    line_no: int,
    text: str,
    context: str,
    check_internal_code: bool = True,
) -> None:
    for m in FORBIDDEN_PAREN_NUM_RE.finditer(text):
        token = m.group(0)
        if PURE_YEAR_PAREN_RE.match(token):
            continue
        report(
            violations,
            path,
            line_no,
            "FORBIDDEN_PAREN_NUM",
            f"Parenthesized numeric token '{token}' in {context}: {text}",
        )
    if check_internal_code:
        for m in FORBIDDEN_INTERNAL_CODE_RE.finditer(text):
            report(
                violations,
                path,
                line_no,
                "FORBIDDEN_INTERNAL_CODE",
                f"Internal UPPER_SNAKE code '{m.group(0)}' in {context}: {text}",
            )
    for bad in AI_SLOP_BLACKLIST:
        if bad in text:
            report(
                violations,
                path,
                line_no,
                "FORBIDDEN_AI_SLOP",
                f"Forbidden AI-slop phrase '{bad}' in {context}: {text}",
            )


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


def scan_form_widgets(path: Path, violations: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    for idx, line in enumerate(text.splitlines(), start=1):
        stripped = line.lstrip()
        if stripped.startswith("#"):
            continue
        code_part = line.split("#", 1)[0]
        for match in FORBIDDEN_FORM_WIDGET_RE.finditer(code_part):
            report(
                violations,
                path,
                idx,
                "FORBIDDEN_FORM_WIDGET",
                f"Disallowed form widget '{match.group(0)}' in UI/scene",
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
    in_narrative: bool = False,
) -> None:
    if isinstance(node, dict):
        for k, v in node.items():
            k_str = str(k)
            if is_non_display_key(k_str):
                continue
            child_narrative = in_narrative or (k_str in NARRATIVE_JSON_SECTIONS)
            scan_json_value(v, path, lines, violations, k_str, child_narrative)
    elif isinstance(node, list):
        for item in node:
            scan_json_value(item, path, lines, violations, parent_key, in_narrative)
    elif isinstance(node, str):
        if RES_PATH_RE.match(node) or SNAKE_ID_RE.match(node):
            return
        line_no = find_json_key_line(lines, parent_key, node)
        if FORBIDDEN_VISIBLE_CHARS_RE.search(node):
            report(
                violations,
                path,
                line_no,
                "FORBIDDEN_TEXT_CHAR",
                f"Forbidden separator in player-visible field '{parent_key}': {node}",
            )
        check_visible_string_rules(
            violations,
            path,
            line_no,
            node,
            f"JSON field '{parent_key}'",
            check_internal_code=True,
        )
        if in_narrative:
            for bad in NARRATIVE_SLOP_BLACKLIST:
                if bad in node:
                    report(
                        violations,
                        path,
                        line_no,
                        "FORBIDDEN_NARRATIVE_SLOP",
                        f"Forbidden narrative/tutorial slop phrase '{bad}' in JSON field '{parent_key}': {node}",
                    )


def collect_var_types(text: str) -> dict[str, str]:
    types: dict[str, str] = {}
    for m in VAR_DECL_TYPE_RE.finditer(text):
        var_name = m.group(1)
        declared = m.group(2) or m.group(3)
        if declared:
            types[var_name] = declared
    return types


def scan_gd_ui_rules(path: Path, violations: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    var_types = collect_var_types(text)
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
                    f"Forbidden separator in string literal: {literal}",
                )
            if CJK_RE.search(literal) or any(bad in literal for bad in AI_SLOP_BLACKLIST):
                check_visible_string_rules(
                    violations,
                    path,
                    idx,
                    literal,
                    "string literal",
                    check_internal_code=False,
                )

        for tm in TEXT_ASSIGN_RE.finditer(code_part):
            raw_var = tm.group(1)
            prop = tm.group(2)
            literal = tm.group(3) if tm.group(3) is not None else tm.group(4)
            if RES_PATH_RE.match(literal):
                continue
            check_visible_string_rules(
                violations,
                path,
                idx,
                literal,
                f"{raw_var}.{prop}",
                check_internal_code=True,
            )
            if prop != "text":
                continue
            clean_var = raw_var.lstrip("_")
            lower_var = clean_var.lower()
            vtype = var_types.get(raw_var, "")
            is_button = (vtype == "Button") or ("btn" in lower_var) or ("button" in lower_var)
            is_label = (vtype == "Label") or any(
                tok in lower_var for tok in ("lbl", "label", "title", "tag", "hint", "header")
            )
            cjk_len = count_cjk(literal)
            if is_button:
                if not any(lower_var.startswith(pref) for pref in BUTTON_WHITELIST_PREFIXES):
                    if cjk_len > 6:
                        report(
                            violations,
                            path,
                            idx,
                            "BUTTON_TEXT_TOO_LONG",
                            f"Button '{raw_var}' has {cjk_len} CJK chars (max 6): {literal}",
                        )
            elif is_label:
                if not any(lower_var.startswith(pref) for pref in LABEL_WHITELIST_PREFIXES):
                    if cjk_len > 10:
                        report(
                            violations,
                            path,
                            idx,
                            "LABEL_TEXT_TOO_LONG",
                            f"Label '{raw_var}' has {cjk_len} CJK chars (max 10): {literal}",
                        )


def scan_tscn_visible_text(path: Path, violations: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    for idx, line in enumerate(text.splitlines(), start=1):
        for m in TSCN_TEXT_ASSIGN_RE.finditer(line):
            literal = m.group(1)
            if FORBIDDEN_VISIBLE_CHARS_RE.search(literal):
                report(
                    violations,
                    path,
                    idx,
                    "FORBIDDEN_TEXT_CHAR",
                    f"Forbidden separator in scene text: {literal}",
                )
            check_visible_string_rules(
                violations,
                path,
                idx,
                literal,
                "scene text",
                check_internal_code=True,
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
            if UI_DIR in path.parents or SCENES_DIR in path.parents:
                if path.suffix in SCAN_EXTENSIONS:
                    scan_form_widgets(path, violations)
                if path.suffix == ".gd":
                    scan_gd_ui_rules(path, violations)
                elif path.suffix == ".tscn":
                    scan_tscn_visible_text(path, violations)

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
                is_narrative_file = "narrative" in path.relative_to(DATA_DIR).parts
                scan_json_value(payload, path, lines, violations, in_narrative=is_narrative_file)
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
