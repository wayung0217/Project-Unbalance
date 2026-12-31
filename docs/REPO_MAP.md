# REPO_MAP — 倉庫導航索引

> 本索引由 `python scripts/gen_repo_map.py` 自動生成，模組異動後須同步執行更新。

## 頂層檔案與規格區

- `AGENTS.md`：工程代理（Antigravity）硬性工作規範與不變量紅線
- `GEMINI_AGENTS.md`：架構師（Gemini）派單、實審與 CI 治理規範
- `DEV_LOG.md`：製作人里程碑進度日誌（讀取時僅准讀檔頭與檔尾各 25 行）
- `docs/design/`：封版設計文件（唯讀真相來源）與 UI 規格
- `godot/project.godot`：Godot 4.8 專案設定（1920×1080 基準、1280×720 視窗預設）

## 模組目錄與實際檔案

### `godot/data/` — 純靜態配置、白箱常數表與 Q1 劇本資料（禁含業務邏輯）
- `godot/data/q1_data.json`
- `godot/data/sim_constants.gd`：`class_name SimConstants`

### `godot/sim/` — 純模擬狀態機、白箱公式、工時與結算（嚴禁引用 UI／場景）
- `godot/sim/economy_engine.gd`：`class_name EconomyEngine`；函式：`get_season_coeff`, `calc_inflation_multiplier`, `calc_ration_rate`, `calc_scarcity_premium`, `calc_family_expense_rm`, `calc_requisition_cash_b`, `calc_deferred_audit_delta`, `calc_deferred_reversal_amount` 等 13 項公開函式
- `godot/sim/game_session.gd`：`class_name GameSession`；函式：`load_quarter_data`, `get_state`, `save_state_dict`, `load_state_dict`, `get_quarter_data`, `get_doc_data`, `get_clock_label`, `get_stamp_cost_min` 等 25 項公開函式
- `godot/sim/game_state.gd`：`class_name GameState`；函式：`mark_ledger_falsified`, `adjust_audit_cracks`, `add_faction_hostility`, `add_faction_shelter`, `advance_clock`, `get_total_allocated_b`, `to_dict`, `from_dict`

### `godot/tests/` — 自動化單元測試與不變量驗證
- `godot/tests/run_tests.gd`

### `godot/ui/` — 雙視角辦公室與案頭道具介面（Stage 2 起實作）
- （目前尚無模組檔案）

### `godot/scenes/` — Godot 場景檔（Stage 2 起實作）
- （目前尚無模組檔案）

### `godot/assets/` — 美術與音效資產（Stage 2 起實作）
- （目前尚無模組檔案）

### `scripts/` — 紅線靜態掃描與索引生成腳本
- `scripts/gen_repo_map.py`
- `scripts/lint_redlines.py`

### `.github/workflows/` — 雲端 CI 工作流程
- `.github/workflows/ci.yml`
