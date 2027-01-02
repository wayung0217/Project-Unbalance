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
- `godot/data/narrative/character_cards.json`
- `godot/data/narrative/q1/00_prologue.json`
- `godot/data/narrative/q1/01_handover_note.json`
- `godot/data/narrative/q1/02_morning_paper.json`
- `godot/data/narrative/q1/03_budget_hints.json`
- `godot/data/narrative/q1/04_dossiers_and_archives.json`
- `godot/data/narrative/q1/05_phone_dialogues.json`
- `godot/data/narrative/q1/06_berlin_night.json`
- `godot/data/narrative/q1/07_office_items_and_resume.json`
- `godot/data/narrative/q1/08_tutorial_coach.json`
- `godot/data/narrative/q2/02_morning_paper.json`
- `godot/data/narrative/q2/03_budget_hints.json`
- `godot/data/narrative/q2/04_dossiers_and_archives.json`
- `godot/data/narrative/q2/05_phone_dialogues.json`
- `godot/data/narrative/q2/06_berlin_night.json`
- `godot/data/narrative/q2/07_office_items_and_resume.json`
- `godot/data/narrative/q3/02_morning_paper.json`
- `godot/data/narrative/q3/03_budget_hints.json`
- `godot/data/narrative/q3/04_dossiers_and_archives.json`
- `godot/data/narrative/q3/05_phone_dialogues.json`
- `godot/data/narrative/q3/06_berlin_night.json`
- `godot/data/narrative/q3/07_office_items_and_resume.json`
- `godot/data/narrative/q4/02_morning_paper.json`
- `godot/data/narrative/q4/03_budget_hints.json`
- `godot/data/narrative/q4/04_dossiers_and_archives.json`
- `godot/data/narrative/q4/05_phone_dialogues.json`
- `godot/data/narrative/q4/06_berlin_night.json`
- `godot/data/narrative/q4/07_office_items_and_resume.json`
- `godot/data/narrative/q5/02_morning_paper.json`
- `godot/data/narrative/q5/03_budget_hints.json`
- `godot/data/narrative/q5/04_dossiers_and_archives.json`
- `godot/data/narrative/q5/05_phone_dialogues.json`
- `godot/data/narrative/q5/06_berlin_night.json`
- `godot/data/narrative/q5/07_office_items_and_resume.json`
- `godot/data/narrative/q6/02_morning_paper.json`
- `godot/data/narrative/q6/03_budget_hints.json`
- `godot/data/narrative/q6/04_dossiers_and_archives.json`
- `godot/data/narrative/q6/05_phone_dialogues.json`
- `godot/data/narrative/q6/06_berlin_night.json`
- `godot/data/narrative/q6/07_office_items_and_resume.json`
- `godot/data/narrative/q7/02_morning_paper.json`
- `godot/data/narrative/q7/03_budget_hints.json`
- `godot/data/narrative/q7/04_dossiers_and_archives.json`
- `godot/data/narrative/q7/05_phone_dialogues.json`
- `godot/data/narrative/q7/06_berlin_night.json`
- `godot/data/narrative/q7/07_office_items_and_resume.json`
- `godot/data/narrative/STYLE_SHEET.md`
- `godot/data/q1_data.json`
- `godot/data/q2_data.json`
- `godot/data/q3_data.json`
- `godot/data/q4_data.json`
- `godot/data/q5_data.json`
- `godot/data/q6_data.json`
- `godot/data/q7_data.json`
- `godot/data/sim_constants.gd`：`class_name SimConstants`；函式：`get_quarter_data_path`, `has_next_quarter`

### `godot/sim/` — 純模擬狀態機、白箱公式、工時與結算（嚴禁引用 UI／場景）
- `godot/sim/economy_engine.gd`：`class_name EconomyEngine`；函式：`get_season_coeff`, `calc_inflation_multiplier`, `calc_ration_rate`, `calc_scarcity_premium`, `calc_family_expense_rm`, `calc_requisition_cash_b`, `calc_deferred_audit_delta`, `calc_deferred_reversal_amount` 等 13 項公開函式
- `godot/sim/game_session.gd`：`class_name GameSession`；函式：`load_quarter_data`, `get_loaded_narrative_files`, `get_prologue_pages`, `mark_prologue_seen`, `get_martin_budget_briefing`, `mark_onboarding_briefing_done`, `get_tutorial_coach_data`, `mark_tutorial_completed` 等 66 項公開函式
- `godot/sim/game_state.gd`：`class_name GameState`；函式：`mark_ledger_falsified`, `adjust_audit_cracks`, `add_faction_hostility`, `add_faction_shelter`, `add_character_trust`, `advance_clock`, `get_total_allocated_b`, `to_dict` 等 9 項公開函式
- `godot/sim/save_manager.gd`：`class_name SaveManager`；函式：`get_slot_path`, `save_slot`, `load_slot`, `list_slots`, `delete_slot`

### `godot/tests/` — 自動化單元測試與不變量驗證
- `godot/tests/run_tests.gd`

### `godot/ui/` — 雙視角辦公室與案頭道具介面（Stage 2 起實作）
- `godot/ui/asset_loader.gd`：`class_name AssetLoader`；函式：`get_asset_path`, `has_asset`, `load_texture_if_present`
- `godot/ui/berlin_night_view.gd`：`class_name BerlinNightView`；函式：`set_popup_open_guard`, `snap_opaque`, `snap_typewriter`, `is_typing`, `get_beat_stage`, `get_current_speaker_info`, `get_current_line_text`, `advance_dialogue` 等 13 項公開函式
- `godot/ui/character_card_popup.gd`：`class_name CharacterCardPopup`；函式：`get_all_characters`, `get_character_data`, `format_bbcode_with_names`, `show_character`, `dismiss`, `is_showing`, `get_displayed_info`, `get_current_char_id`
- `godot/ui/ledger_settlement_view.gd`：`class_name LedgerSettlementView`；函式：`select_page`, `open_for_session`, `refresh_from_session`, `reset_inputs`
- `godot/ui/main_office.gd`：函式：`set_camera_view`, `toggle_system_menu`, `open_character_card`, `dismiss_character_card`, `is_character_card_open`, `open_incoming_call`, `open_desk_gift`, `open_ledger_book` 等 20 項公開函式
- `godot/ui/martin_briefing_view.gd`：`class_name MartinBriefingView`；函式：`start_briefing`, `snap_typewriter`, `snap_opaque`, `advance_line`, `is_typing`, `get_current_line_index`, `get_line_count`, `get_current_line_text` 等 9 項公開函式
- `godot/ui/office_props.gd`：`class_name OfficeProps`
- `godot/ui/office_theme.gd`：`class_name OfficeTheme`；函式：`get_serif_font`, `get_serif_bold_font`, `get_typewriter_font`, `make_box`, `apply_label_style`, `apply_button_style`, `apply_slider_style`, `create_double_frame` 等 10 項公開函式
- `godot/ui/paper_card.gd`：`class_name PaperCard`；函式：`setup_desk_document`, `setup_archive_document`, `set_selected`, `set_drop_hover`, `set_red_pencil_mode`, `get_field_global_rect`, `show_evidence_summary`, `show_verified_clean` 等 14 項公開函式
- `godot/ui/prologue_view.gd`：`class_name PrologueView`；函式：`start_prologue`, `snap_typewriter`, `snap_opaque`, `advance_page`, `skip_prologue`, `get_current_page_index`, `get_page_count`, `get_current_page_text`
- `godot/ui/red_pencil_overlay.gd`：`class_name RedPencilOverlay`；函式：`set_pending_card_field`, `set_pending_rect`, `clear_pending`, `add_bound_evidence_link`, `sync_links`, `remove_links_for_doc`, `clear_evidence_links`, `get_active_links` 等 10 項公開函式
- `godot/ui/save_load_panel.gd`：`class_name SaveLoadPanel`；函式：`refresh_slots`
- `godot/ui/tutorial_coach.gd`：`class_name TutorialCoach`；函式：`configure`, `update_step`, `snap_opaque`, `hide_coach`, `get_current_step_id`, `get_current_step_index`, `get_note_rect`

### `godot/scenes/` — Godot 場景檔（Stage 2 起實作）
- `godot/scenes/main_office.tscn`

### `godot/assets/` — 美術與音效資產（Stage 2 起實作）
- `godot/assets/fonts/NotoSerifTC-OFL.txt`
- `godot/assets/fonts/NotoSerifTC-VF.ttf`
- `godot/assets/fonts/SpecialElite-LICENSE.txt`
- `godot/assets/fonts/SpecialElite-Regular.ttf`

### `scripts/` — 紅線靜態掃描與索引生成腳本
- `scripts/gen_repo_map.py`
- `scripts/lint_redlines.py`
- `scripts/visual_check.py`

### `.github/workflows/` — 雲端 CI 工作流程
- `.github/workflows/ci.yml`
