#!/usr/bin/env python3
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "docs" / "REPO_MAP.md"

CLASS_NAME_RE = re.compile(r"^class_name\s+([A-Za-z0-9_]+)", re.MULTILINE)
FUNC_RE = re.compile(r"^(?:static\s+)?func\s+([A-Za-z0-9_]+)\s*\(", re.MULTILINE)

TOP_LEVEL_ITEMS = [
    ("AGENTS.md", "工程代理（Antigravity）硬性工作規範與不變量紅線"),
    ("GEMINI_AGENTS.md", "架構師（Gemini）派單、實審與 CI 治理規範"),
    ("DEV_LOG.md", "製作人里程碑進度日誌（讀取時僅准讀檔頭與檔尾各 25 行）"),
    ("docs/design/", "封版設計文件（唯讀真相來源）與 UI 規格"),
    ("godot/project.godot", "Godot 4.8 專案設定（1920×1080 基準、1280×720 視窗預設）"),
]

MODULE_DIRS = [
    ("godot/data", "純靜態配置、白箱常數表與 Q1 劇本資料（禁含業務邏輯）"),
    ("godot/sim", "純模擬狀態機、白箱公式、工時與結算（嚴禁引用 UI／場景）"),
    ("godot/tests", "自動化單元測試與不變量驗證"),
    ("godot/ui", "雙視角辦公室與案頭道具介面（Stage 2 起實作）"),
    ("godot/scenes", "Godot 場景檔（Stage 2 起實作）"),
    ("godot/assets", "美術與音效資產（Stage 2 起實作）"),
    ("scripts", "紅線靜態掃描與索引生成腳本"),
    (".github/workflows", "雲端 CI 工作流程"),
]


def summarize_gd(path: Path) -> str:
    text = path.read_text(encoding="utf-8")
    cls_match = CLASS_NAME_RE.search(text)
    funcs = [f for f in FUNC_RE.findall(text) if not f.startswith("_")]
    parts = []
    if cls_match:
        parts.append(f"`class_name {cls_match.group(1)}`")
    if funcs:
        preview = ", ".join(f"`{fn}`" for fn in funcs[:8])
        if len(funcs) > 8:
            preview += f" 等 {len(funcs)} 項公開函式"
        parts.append(f"函式：{preview}")
    return "；".join(parts)


def collect_files(rel_dir: str) -> list[Path]:
    target = ROOT / rel_dir
    if not target.exists():
        return []
    files = []
    for p in sorted(target.rglob("*")):
        if not p.is_file():
            continue
        if p.name == ".gitkeep" or "__pycache__" in p.parts or ".godot" in p.parts:
            continue
        files.append(p)
    return files


def build_repo_map() -> str:
    lines: list[str] = [
        "# REPO_MAP — 倉庫導航索引",
        "",
        "> 本索引由 `python scripts/gen_repo_map.py` 自動生成，模組異動後須同步執行更新。",
        "",
        "## 頂層檔案與規格區",
        "",
    ]
    for item, desc in TOP_LEVEL_ITEMS:
        if (ROOT / item.rstrip("/")).exists():
            lines.append(f"- `{item}`：{desc}")

    lines.append("")
    lines.append("## 模組目錄與實際檔案")

    for rel_dir, desc in MODULE_DIRS:
        lines.append("")
        lines.append(f"### `{rel_dir}/` — {desc}")
        files = collect_files(rel_dir)
        if not files:
            lines.append("- （目前尚無模組檔案）")
            continue
        for f in files:
            rel_path = f.relative_to(ROOT).as_posix()
            if f.suffix == ".gd":
                summary = summarize_gd(f)
                if summary:
                    lines.append(f"- `{rel_path}`：{summary}")
                else:
                    lines.append(f"- `{rel_path}`")
            else:
                lines.append(f"- `{rel_path}`")

    lines.append("")
    return "\n".join(lines)


def main() -> int:
    content = build_repo_map()
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(content, encoding="utf-8")
    print(f"Updated {OUTPUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
