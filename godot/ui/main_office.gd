extends Control

const SimConst = preload("res://data/sim_constants.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")
const SessionScript = preload("res://sim/game_session.gd")
const SaveManagerScript = preload("res://sim/save_manager.gd")
const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")
const PaperCardScript = preload("res://ui/paper_card.gd")
const RedPencilOverlayScript = preload("res://ui/red_pencil_overlay.gd")
const LedgerViewScript = preload("res://ui/ledger_settlement_view.gd")
const BerlinNightViewScript = preload("res://ui/berlin_night_view.gd")
const PrologueViewScript = preload("res://ui/prologue_view.gd")
const MartinBriefingViewScript = preload("res://ui/martin_briefing_view.gd")
const SaveLoadPanelScript = preload("res://ui/save_load_panel.gd")
const TutorialCoachScript = preload("res://ui/tutorial_coach.gd")
const CharPopupScript = preload("res://ui/character_card_popup.gd")

var session: SessionScript
var _world_host: Control
var _head_up_view: Control
var _desk_view: Control
var _head_up_backdrop: PropsScript.HeadUpBackdropCanvas
var _desk_backdrop: PropsScript.DeskBackdropCanvas
var _focus_layer: Control
var _view_guide_up_btn: Button
var _view_guide_down_btn: Button
var _guide_up_box: StyleBoxFlat
var _guide_down_box: StyleBoxFlat
var _guide_pulse_time: float = 0.0
var _esc_menu_btn: Button

var _window_prop: PropsScript.TallWindowProp
var _map_prop: PropsScript.EuropeMapProp
var _notice_board_prop: PropsScript.NoticeBoardProp
var _clock_prop: PropsScript.WallClockProp
var _archive_prop: PropsScript.ArchiveCabinetProp
var _phone_prop: PropsScript.RotaryPhoneProp
var _phone_memo_prop: PropsScript.PhoneMemoProp
var _paper_prop: PropsScript.MorningPaperProp
var _martin_brief_note_prop: PropsScript.MartinBriefNoteProp
var _family_photo_prop: PropsScript.FamilyPhotoProp
var _ledger_prop: PropsScript.DeskLedgerBookProp
var _pocket_watch_prop: PropsScript.PocketWatchProp
var _lindner_gift_prop: PropsScript.DeskGiftCigarBoxProp
var _pending_tray_prop: PropsScript.DocumentTrayProp
var _stamped_tray_prop: PropsScript.DocumentTrayProp
var _desk_drawer_prop: PropsScript.DeskDrawerProp

var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_tween: Tween
var _clock_feedback_panel: PanelContainer
var _clock_feedback_icon: PropsScript.MiniClockBadgeIcon
var _clock_feedback_lbl: Label
var _clock_feedback_tween: Tween
var _last_synced_clock_minutes: int = 0
var _focus_tween: Tween
var _dock_tween: Tween
var _camera_tween: Tween
var _photo_flip_tween: Tween
var _shake_tween: Tween
var _is_head_up: bool = false
var _stamp_audio_player: AudioStreamPlayer
var stamp_shake_count: int = 0
const REVIEW_DESK_BASE_POS := Vector2(28.0, 92.0)

var _morning_paper_overlay: ColorRect
var _martin_brief_overlay: ColorRect
var _narrative_martin_brief_body: Label
var _martin_brief_auto_shown_quarter: int = -1
var _prologue_overlay: PrologueViewScript
var _martin_briefing_overlay: MartinBriefingViewScript
var _budget_overlay: ColorRect
var _filing_overlay: ColorRect
var _handover_intro_overlay: ColorRect
var _narrative_handover_intro_body: Label
var _dossier_overlay: Control
var _archive_overlay: ColorRect
var _phone_overlay: ColorRect
var _map_overlay: ColorRect
var _end_of_day_overlay: ColorRect
var _notice_board_overlay: ColorRect
var _family_photo_overlay: ColorRect
var _desk_drawer_overlay: ColorRect
var _desk_gift_overlay: ColorRect
var _desk_gift_title_lbl: Label
var _desk_gift_detail_lbl: Label
var _system_menu_overlay: ColorRect
var _ledger_overlay: LedgerViewScript
var _berlin_night_overlay: BerlinNightViewScript
var _save_load_overlay: SaveLoadPanelScript
var _tutorial_coach: TutorialCoachScript
var _character_card_popup: CharPopupScript

var _doc_paper_date_lbl: Label
var _doc_paper_head_lbl: Label
var _doc_paper_brief_lbl: Label
var _doc_paper_brief_rich: RichTextLabel
var _weber_paper_margin_panel: PanelContainer
var _weber_paper_margin_rich: RichTextLabel
var _incoming_desk_banner: Button
var _choice_incoming_call_btn: Button
var _incoming_call_overlay: ColorRect
var _incoming_call_portrait: PropsScript.PortraitSilhouette
var _narrative_incoming_banner_lbl: Label
var _incoming_speaker_lbl: Label
var _incoming_role_lbl: Label
var _incoming_dialogue_box: VBoxContainer
var _incoming_choices_box: VBoxContainer
var _incoming_call_answered: bool = false
var _martin_sticky_panel: PanelContainer
var _martin_sticky_body: VBoxContainer
var _martin_sticky_toggle_btn: Button
var _martin_sticky_collapsed: bool = false
var _incoming_pulse_time: float = 0.0
var _incoming_btn_box: StyleBoxFlat
var _incoming_desk_box: StyleBoxFlat
var _ledger_budget_header_note_lbl: Label
var _budget_rows_box: VBoxContainer
var _dossier_doc_btns_box: HBoxContainer
var _calc_sheet: PanelContainer
var _calc_sheet_body: VBoxContainer
var _calc_sheet_toggle_btn: Button
var _calc_sheet_collapsed: bool = false
var _calc_sheet_dragging: bool = false
var _calc_sheet_drag_offset: Vector2 = Vector2.ZERO
var _ledger_calc_carry_lbl: Label
var _ledger_calc_reg_lbl: Label
var _calc_reserve_row: HBoxContainer
var _ledger_calc_reserve_lbl: Label
var _calc_levy_row: HBoxContainer
var _ledger_calc_levy_lbl: Label
var _calc_forfeit_row: HBoxContainer
var _ledger_calc_forfeit_lbl: Label
var _calc_reversal_row: HBoxContainer
var _ledger_calc_reversal_lbl: Label
var _ledger_calc_alloc_lbl: Label
var _calc_preview_row: HBoxContainer
var _ledger_calc_preview_key_lbl: Label
var _ledger_calc_preview_val_lbl: Label
var _ledger_calc_total_key_lbl: Label
var _calc_total_badge: PanelContainer
var _ledger_calc_total_val_lbl: Label
var _preview_stamp_id: String = ""
var _drawer_grid: GridContainer

var _review_desk_area: Control
var _red_pencil_overlay: RedPencilOverlayScript
var _stamp_dock: PanelContainer
var _stamp_drag_ghost: PropsScript.StampDragGhost
var _dragging_stamp_id: String = ""
var _red_pencil_btn: PropsScript.RedPencilButton
var _stamp_buttons: Dictionary = {}
var _stamp_popover: PanelContainer
var _popover_title: Label
var _popover_slider: HSlider
var _popover_val_lbl: Label
var _popover_preset_btn: Button
var _pending_stamp_type: String = ""
var _pending_stamp_target_doc: String = ""

var _budget_sliders: Dictionary = {}
var _budget_val_labels: Dictionary = {}
var _budget_effect_labels: Dictionary = {}
var _budget_dept_hint_labels: Dictionary = {}
var _budget_conseq_labels: Dictionary = {}
var _ledger_budget_conseq_reserve_lbl: Label
var _budget_dept_baselines: Dictionary = {}
var _budget_hint_lbl: Label
var _budget_fill_btn: Button
var _budget_submit_btn: Button

var _archive_drawer_box: VBoxContainer
var _archive_list_box: VBoxContainer
var _archive_selected_dept: String = "ALL"
var _prosecute_receipt_overlay: ColorRect
var _prosecute_receipt_stamp_bar: PanelContainer
var _receipt_prosecute_title_lbl: Label
var _receipt_prosecute_conseq_lbl: Label
var _receipt_prosecute_body_lbl: Label
var _prosecute_receipt_close_btn: Button
var _stamp_hover_hint_panel: PanelContainer
var _narrative_stamp_hint_lbl: Label

var _phone_portrait: PropsScript.PortraitSilhouette
var _dialogue_speaker_lbl: Label
var _dialogue_role_lbl: Label
var _dialogue_history_box: VBoxContainer
var _dialogue_choices_box: VBoxContainer
var _phone_receipt_panel: PanelContainer
var _receipt_phone_lbl: Label
var _narrative_contact_card_lbl: Label
var _narrative_contact_note_lbl: Label
var _phone_memo_box: VBoxContainer
var _phone_selected_ext: String = "101"

var _notice_list_box: VBoxContainer
var _narrative_notice_body: Label
var _selected_notice_idx: int = 0

var _photo_card_frame: PanelContainer
var _photo_front_box: Control
var _photo_back_box: Control
var _photo_flip_btn: Button
var _story_clara_letter: Label
var _ledger_ration_stub: Label
var _photo_is_back: bool = false

var _narrative_drawer_title: Label
var _narrative_drawer_detail: Label
var _drawer_place_btn: Button
var _drawer_burn_btn: Button
var _drawer_burn_notice: String = ""
var _selected_drawer_item_id: String = "ITEM_ARCHIVE_BRASS_KEY"

var _open_cards: Dictionary = {}
var _selected_doc_id: String = ""
var _last_desk_doc_id: String = ""
var _red_pencil_active: bool = false
var _red_first_doc: String = ""
var _red_first_field: String = ""
var _focus_open: bool = false
var _dock_visible: bool = false
var _ledger_return_to_review: bool = false
var _sys_menu_open: bool = false
var _save_opened_from_sys: bool = false


func _ready() -> void:
	name = "MainOffice"
	theme = ThemeScript.build_base_theme()
	session = SessionScript.new()
	_build_world_host()
	_build_guide_bars()
	_build_focus_layer()
	_build_prosecute_receipt_overlay()
	_build_tutorial_coach()
	_build_system_menu_overlay()
	_build_character_card_popup()
	_build_toast()
	_build_clock_feedback_banner()
	_init_stamp_audio()
	set_camera_view(false, true)
	_last_synced_clock_minutes = session.get_state().clock_minutes
	_sync_all_visuals()
	var capture_dir: String = _parse_capture_arg()
	if not capture_dir.is_empty():
		call_deferred("_run_visual_capture", capture_dir)
	elif session.get_state().quarter_index == 1 and session.get_state().phase == SimConst.PHASE_MORNING_PAPER and not session.get_state().prologue_seen:
		call_deferred("_auto_open_prologue")
	elif session.get_state().quarter_index == 1 and session.get_state().phase == SimConst.PHASE_MORNING_PAPER and not session.get_state().onboarding_briefing_done:
		call_deferred("_open_handover_intro_for_onboarding")
	elif session.get_state().phase == SimConst.PHASE_MORNING_PAPER:
		call_deferred("_auto_open_morning_paper")


func _auto_open_prologue() -> void:
	var st = session.get_state()
	if st.quarter_index == 1 and st.phase == SimConst.PHASE_MORNING_PAPER and not st.prologue_seen:
		var pages: Array = session.get_prologue_pages()
		var pro_data: Dictionary = session.get_quarter_data().get("prologue", {})
		var pro_title: String = str(pro_data.get("title", "上任第一晨"))
		_focus_layer.visible = true
		_focus_open = true
		_update_guide_bars()
		for child in _focus_layer.get_children():
			if child is CanvasItem:
				(child as CanvasItem).visible = (child == _prologue_overlay)
		_prologue_overlay.start_prologue(pages, pro_title)


func _open_handover_intro_for_onboarding() -> void:
	session.mark_handover_intro_shown()
	_show_focus_view(_handover_intro_overlay)


func _open_martin_briefing() -> void:
	var lines: Array = session.get_martin_budget_briefing()
	_focus_layer.visible = true
	_focus_open = true
	_update_guide_bars()
	for child in _focus_layer.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = (child == _martin_briefing_overlay)
	_martin_briefing_overlay.start_briefing(lines)


func _on_prologue_finished() -> void:
	session.mark_prologue_seen()
	var st = session.get_state()
	if st.quarter_index == 1 and st.phase == SimConst.PHASE_MORNING_PAPER and not st.onboarding_briefing_done:
		_open_handover_intro_for_onboarding()
	elif st.phase == SimConst.PHASE_MORNING_PAPER:
		_show_focus_view(_morning_paper_overlay)
	else:
		close_focus()


func _on_martin_briefing_finished() -> void:
	session.mark_onboarding_briefing_done()
	if session.get_state().phase == SimConst.PHASE_MORNING_PAPER:
		session.complete_morning_paper()
		_show_focus_view(_budget_overlay)
		_sync_all_visuals()
	else:
		close_focus()


func _auto_open_morning_paper() -> void:
	if session.get_state().phase == SimConst.PHASE_MORNING_PAPER:
		_show_focus_view(_morning_paper_overlay)


func _build_world_host() -> void:
	clip_contents = true
	_world_host = Control.new()
	_world_host.name = "WorldHost"
	_world_host.position = Vector2(0.0, -float(ThemeScript.VIEWPORT_HEIGHT))
	_world_host.size = Vector2(float(ThemeScript.VIEWPORT_WIDTH), float(ThemeScript.VIEWPORT_HEIGHT) * 2.0)
	_world_host.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_world_host)

	_head_up_view = Control.new()
	_head_up_view.name = "HeadUpView"
	_head_up_view.position = Vector2(0.0, 0.0)
	_head_up_view.size = Vector2(float(ThemeScript.VIEWPORT_WIDTH), float(ThemeScript.VIEWPORT_HEIGHT))
	_head_up_view.mouse_filter = Control.MOUSE_FILTER_PASS
	_world_host.add_child(_head_up_view)

	_head_up_backdrop = PropsScript.HeadUpBackdropCanvas.new()
	_head_up_view.add_child(_head_up_backdrop)

	_window_prop = PropsScript.TallWindowProp.new()
	_window_prop.position = Vector2(140.0, 118.0)
	_window_prop.prop_clicked.connect(_on_prop_clicked)
	_head_up_view.add_child(_window_prop)

	_map_prop = PropsScript.EuropeMapProp.new(false)
	_map_prop.position = Vector2(548.0, 196.0)
	_map_prop.prop_clicked.connect(_on_prop_clicked)
	_head_up_view.add_child(_map_prop)

	_notice_board_prop = PropsScript.NoticeBoardProp.new()
	_notice_board_prop.position = Vector2(1058.0, 196.0)
	_notice_board_prop.prop_clicked.connect(_on_prop_clicked)
	_head_up_view.add_child(_notice_board_prop)

	_clock_prop = PropsScript.WallClockProp.new()
	_clock_prop.position = Vector2(1548.0, 146.0)
	_clock_prop.prop_clicked.connect(_on_prop_clicked)
	_head_up_view.add_child(_clock_prop)

	_archive_prop = PropsScript.ArchiveCabinetProp.new()
	_archive_prop.position = Vector2(1515.0, 446.0)
	_archive_prop.prop_clicked.connect(_on_prop_clicked)
	_head_up_view.add_child(_archive_prop)

	_desk_view = Control.new()
	_desk_view.name = "DeskView"
	_desk_view.position = Vector2(0.0, float(ThemeScript.VIEWPORT_HEIGHT))
	_desk_view.size = Vector2(float(ThemeScript.VIEWPORT_WIDTH), float(ThemeScript.VIEWPORT_HEIGHT))
	_desk_view.mouse_filter = Control.MOUSE_FILTER_PASS
	_world_host.add_child(_desk_view)

	_desk_backdrop = PropsScript.DeskBackdropCanvas.new()
	_desk_view.add_child(_desk_backdrop)

	_paper_prop = PropsScript.MorningPaperProp.new()
	_paper_prop.position = Vector2(102.0, 190.0)
	_paper_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_paper_prop)

	_martin_brief_note_prop = PropsScript.MartinBriefNoteProp.new()
	_martin_brief_note_prop.position = Vector2(1506.0, 176.0)
	_martin_brief_note_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_martin_brief_note_prop)

	_phone_prop = PropsScript.RotaryPhoneProp.new()
	_phone_prop.position = Vector2(118.0, 448.0)
	_phone_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_phone_prop)

	_incoming_desk_banner = Button.new()
	_incoming_desk_banner.name = "choice_incoming_desk_banner"
	_incoming_desk_banner.text = ""
	_incoming_desk_banner.position = Vector2(96.0, 404.0)
	_incoming_desk_banner.custom_minimum_size = Vector2(300.0, 38.0)
	_incoming_desk_banner.visible = false
	_incoming_desk_banner.z_index = 12
	_incoming_desk_box = ThemeScript.make_box(Color("#6B1F1C"), ThemeScript.BRASS_HOVER, 2, 12, 4)
	ThemeScript.apply_button_style(
		_incoming_desk_banner,
		Color("#6B1F1C"),
		Color("#842824"),
		ThemeScript.BRASS_HOVER,
		ThemeScript.INK_ON_DARK,
		ThemeScript.FONT_META,
		2,
		12,
		4
	)
	_incoming_desk_banner.add_theme_stylebox_override("normal", _incoming_desk_box)
	_incoming_desk_banner.pressed.connect(open_incoming_call)
	_desk_view.add_child(_incoming_desk_banner)

	_phone_memo_prop = PropsScript.PhoneMemoProp.new()
	_phone_memo_prop.position = Vector2(124.0, 668.0)
	_phone_memo_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_phone_memo_prop)

	_family_photo_prop = PropsScript.FamilyPhotoProp.new()
	_family_photo_prop.position = Vector2(126.0, 812.0)
	_family_photo_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_family_photo_prop)

	_pending_tray_prop = PropsScript.DocumentTrayProp.new("inbox", "待審公文", false)
	_pending_tray_prop.position = Vector2(600.0, 430.0)
	_pending_tray_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_pending_tray_prop)

	_stamped_tray_prop = PropsScript.DocumentTrayProp.new("outbox", "已批公文", true)
	_stamped_tray_prop.position = Vector2(1018.0, 430.0)
	_stamped_tray_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_stamped_tray_prop)

	_ledger_prop = PropsScript.DeskLedgerBookProp.new()
	_ledger_prop.position = Vector2(1504.0, 344.0)
	_ledger_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_ledger_prop)

	_pocket_watch_prop = PropsScript.PocketWatchProp.new()
	_pocket_watch_prop.position = Vector2(1548.0, 588.0)
	_pocket_watch_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_pocket_watch_prop)

	_lindner_gift_prop = PropsScript.DeskGiftCigarBoxProp.new()
	_lindner_gift_prop.position = Vector2(1522.0, 778.0)
	_lindner_gift_prop.visible = false
	_lindner_gift_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_lindner_gift_prop)

	_desk_drawer_prop = PropsScript.DeskDrawerProp.new()
	_desk_drawer_prop.position = Vector2(1420.0, 992.0)
	_desk_drawer_prop.prop_clicked.connect(_on_prop_clicked)
	_desk_view.add_child(_desk_drawer_prop)


func _build_guide_bars() -> void:
	_view_guide_up_btn = Button.new()
	_view_guide_up_btn.name = "ViewGuideUpBtn"
	_view_guide_up_btn.text = ""
	_view_guide_up_btn.custom_minimum_size = Vector2(380.0, 46.0)
	_view_guide_up_btn.size = Vector2(380.0, 46.0)
	_view_guide_up_btn.position = Vector2((float(ThemeScript.VIEWPORT_WIDTH) - 380.0) * 0.5, 14.0)
	_view_guide_up_btn.z_index = 25
	_view_guide_up_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ThemeScript.apply_button_style(
		_view_guide_up_btn,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BRASS_HOVER,
		ThemeScript.BRASS_HOVER,
		ThemeScript.FONT_META,
		2,
		16,
		6
	)
	_guide_up_box = ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_HOVER, 2, 16, 6)
	_view_guide_up_btn.add_theme_stylebox_override("normal", _guide_up_box)
	var up_row := HBoxContainer.new()
	up_row.alignment = BoxContainer.ALIGNMENT_CENTER
	up_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	up_row.add_theme_constant_override("separation", 12)
	up_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view_guide_up_btn.add_child(up_row)
	var up_main_lbl := Label.new()
	up_main_lbl.text = "▲ 抬頭看牆面"
	up_main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(up_main_lbl, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER, false, true)
	up_row.add_child(up_main_lbl)
	var up_sub_lbl := Label.new()
	up_sub_lbl.text = "卷宗櫃・掛鐘・通告欄"
	up_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(up_sub_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
	up_row.add_child(up_sub_lbl)
	_view_guide_up_btn.pressed.connect(func() -> void: set_camera_view(true))
	add_child(_view_guide_up_btn)

	_view_guide_down_btn = Button.new()
	_view_guide_down_btn.name = "ViewGuideDownBtn"
	_view_guide_down_btn.text = ""
	_view_guide_down_btn.custom_minimum_size = Vector2(380.0, 46.0)
	_view_guide_down_btn.size = Vector2(380.0, 46.0)
	_view_guide_down_btn.position = Vector2((float(ThemeScript.VIEWPORT_WIDTH) - 380.0) * 0.5, 1020.0)
	_view_guide_down_btn.z_index = 25
	_view_guide_down_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ThemeScript.apply_button_style(
		_view_guide_down_btn,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BRASS_HOVER,
		ThemeScript.BRASS_HOVER,
		ThemeScript.FONT_META,
		2,
		16,
		6
	)
	_guide_down_box = ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_HOVER, 2, 16, 6)
	_view_guide_down_btn.add_theme_stylebox_override("normal", _guide_down_box)
	var down_row := HBoxContainer.new()
	down_row.alignment = BoxContainer.ALIGNMENT_CENTER
	down_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	down_row.add_theme_constant_override("separation", 12)
	down_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view_guide_down_btn.add_child(down_row)
	var down_main_lbl := Label.new()
	down_main_lbl.text = "▼ 低頭回案頭"
	down_main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(down_main_lbl, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER, false, true)
	down_row.add_child(down_main_lbl)
	var down_sub_lbl := Label.new()
	down_sub_lbl.text = "公文・電話・總務帳簿"
	down_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(down_sub_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
	down_row.add_child(down_sub_lbl)
	_view_guide_down_btn.pressed.connect(func() -> void: set_camera_view(false))
	add_child(_view_guide_down_btn)

	_esc_menu_btn = Button.new()
	_esc_menu_btn.name = "EscMenuBtn"
	_esc_menu_btn.text = "選單"
	_esc_menu_btn.position = Vector2(1800.0, 14.0)
	_esc_menu_btn.custom_minimum_size = Vector2(92.0, 36.0)
	_esc_menu_btn.z_index = 26
	ThemeScript.apply_button_style(
		_esc_menu_btn,
		Color(0.17, 0.12, 0.10, 0.72),
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_ON_DARK,
		ThemeScript.FONT_META,
		1,
		10,
		4
	)
	_esc_menu_btn.pressed.connect(toggle_system_menu)
	add_child(_esc_menu_btn)


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.name = "ToastBanner"
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.position = Vector2(660, 62)
	_toast_panel.custom_minimum_size = Vector2(600, 0)
	_toast_panel.z_index = 95
	_toast_panel.add_theme_stylebox_override(
		"panel",
		ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 2, 20, 10)
	)
	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_toast_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_ON_DARK)
	_toast_panel.add_child(_toast_lbl)
	add_child(_toast_panel)


func _build_clock_feedback_banner() -> void:
	_clock_feedback_panel = PanelContainer.new()
	_clock_feedback_panel.name = "ClockAdvanceBanner"
	_clock_feedback_panel.visible = false
	_clock_feedback_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock_feedback_panel.position = Vector2(1388.0, 28.0)
	_clock_feedback_panel.custom_minimum_size = Vector2(280.0, 44.0)
	_clock_feedback_panel.z_index = 96
	_clock_feedback_panel.add_theme_stylebox_override(
		"panel",
		ThemeScript.make_box(Color("#5C3D26"), ThemeScript.BRASS_HOVER, 2, 14, 6)
	)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	_clock_feedback_panel.add_child(row)
	_clock_feedback_icon = PropsScript.MiniClockBadgeIcon.new()
	row.add_child(_clock_feedback_icon)
	_clock_feedback_lbl = Label.new()
	_clock_feedback_lbl.name = "toast_clock_delta_lbl"
	_clock_feedback_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock_feedback_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_clock_feedback_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_ON_DARK, false, true)
	row.add_child(_clock_feedback_lbl)
	add_child(_clock_feedback_panel)


func set_camera_view(head_up: bool, instant: bool = false) -> void:
	_is_head_up = head_up
	var target_y: float = 0.0 if head_up else -float(ThemeScript.VIEWPORT_HEIGHT)
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	if instant:
		_world_host.position.y = target_y
	else:
		_camera_tween = create_tween()
		_camera_tween.set_trans(Tween.TRANS_CUBIC)
		_camera_tween.set_ease(Tween.EASE_OUT)
		_camera_tween.tween_property(_world_host, "position:y", target_y, 0.34)
	_update_guide_bars()
	_evaluate_tutorial_coach()


func _process(delta: float) -> void:
	var save_vis: bool = (_save_load_overlay != null and _save_load_overlay.visible)
	if (not _focus_open) and (not _sys_menu_open) and (not save_vis):
		_guide_pulse_time += delta * 2.2
		var pulse: float = 0.5 + 0.5 * sin(_guide_pulse_time)
		var border_col: Color = ThemeScript.BRASS_PRIMARY.lerp(ThemeScript.BRASS_HOVER.lightened(0.22), pulse)
		if _guide_up_box != null and _view_guide_up_btn != null and _view_guide_up_btn.visible:
			_guide_up_box.border_color = border_col
		if _guide_down_box != null and _view_guide_down_btn != null and _view_guide_down_btn.visible:
			_guide_down_box.border_color = border_col
	if session != null and session.has_active_incoming_call():
		_incoming_pulse_time += delta * 5.0
		var inc_p: float = 0.5 + 0.5 * sin(_incoming_pulse_time)
		var inc_bg: Color = Color("#6B1F1C").lerp(Color("#9A3229"), inc_p)
		var inc_bd: Color = ThemeScript.BRASS_HOVER.lerp(ThemeScript.INK_ON_DARK, inc_p)
		if _incoming_btn_box != null:
			_incoming_btn_box.bg_color = inc_bg
			_incoming_btn_box.border_color = inc_bd
		if _incoming_desk_box != null:
			_incoming_desk_box.bg_color = inc_bg
			_incoming_desk_box.border_color = inc_bd


func _update_guide_bars() -> void:
	var save_vis: bool = (_save_load_overlay != null and _save_load_overlay.visible)
	var show_guides: bool = (not _focus_open) and (not _sys_menu_open) and (not save_vis)
	if _view_guide_up_btn != null:
		_view_guide_up_btn.visible = show_guides and (not _is_head_up)
	if _view_guide_down_btn != null:
		_view_guide_down_btn.visible = show_guides and _is_head_up


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_ESCAPE:
			if _character_card_popup != null and _character_card_popup.visible:
				_character_card_popup.dismiss()
				get_viewport().set_input_as_handled()
				return
			if _save_load_overlay != null and _save_load_overlay.visible and _save_opened_from_sys:
				_save_opened_from_sys = false
				_save_load_overlay.visible = false
				_system_menu_overlay.visible = true
				_sys_menu_open = true
			else:
				toggle_system_menu()
			get_viewport().set_input_as_handled()
			return
		var save_vis: bool = (_save_load_overlay != null and _save_load_overlay.visible)
		if (not _focus_open) and (not _sys_menu_open) and (not save_vis):
			if ke.keycode == KEY_W or ke.keycode == KEY_UP:
				set_camera_view(true)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_S or ke.keycode == KEY_DOWN:
				set_camera_view(false)
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and (not _focus_open) and (not _sys_menu_open) and not (_save_load_overlay != null and _save_load_overlay.visible):
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_camera_view(true)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_camera_view(false)
			get_viewport().set_input_as_handled()


func _build_focus_layer() -> void:
	_focus_layer = Control.new()
	_focus_layer.name = "FocusLayer"
	_focus_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_focus_layer.visible = false
	_focus_layer.z_index = 40
	add_child(_focus_layer)

	_build_morning_paper_overlay()
	_build_martin_brief_overlay()
	_prologue_overlay = PrologueViewScript.new()
	_prologue_overlay.prologue_finished.connect(_on_prologue_finished)
	_focus_layer.add_child(_prologue_overlay)
	_martin_briefing_overlay = MartinBriefingViewScript.new()
	_martin_briefing_overlay.briefing_finished.connect(_on_martin_briefing_finished)
	_focus_layer.add_child(_martin_briefing_overlay)
	_build_budget_overlay()
	_build_filing_overlay()
	_build_handover_intro_overlay()
	_build_dossier_review_overlay()
	_build_archive_cabinet_overlay()
	_build_phone_overlay()
	_build_incoming_call_overlay()
	_build_map_zoom_overlay()
	_build_end_of_day_overlay()
	_build_notice_board_overlay()
	_build_family_photo_overlay()
	_build_desk_drawer_overlay()
	_build_desk_gift_overlay()

	_ledger_overlay = LedgerViewScript.new()
	_ledger_overlay.apply_poison_requested.connect(_on_apply_poison_requested)
	_ledger_overlay.finalize_requested.connect(_on_finalize_ledger_requested)
	_ledger_overlay.close_requested.connect(_on_ledger_close_requested)
	_ledger_overlay.start_settlement_requested.connect(func() -> void:
		_ledger_return_to_review = false
		_show_focus_view(_end_of_day_overlay)
	)
	_focus_layer.add_child(_ledger_overlay)

	_berlin_night_overlay = BerlinNightViewScript.new()
	_berlin_night_overlay.night_choice_selected.connect(_on_night_choice_selected)
	_berlin_night_overlay.night_option_selected.connect(_on_night_option_selected)
	_berlin_night_overlay.open_save_requested.connect(open_save_load)
	_berlin_night_overlay.restart_requested.connect(_on_restart_quarter)
	_berlin_night_overlay.advance_quarter_requested.connect(_on_advance_next_quarter)
	_berlin_night_overlay.character_link_clicked.connect(open_character_card)
	_berlin_night_overlay.set_popup_open_guard(is_character_card_open)
	_focus_layer.add_child(_berlin_night_overlay)

	_save_load_overlay = SaveLoadPanelScript.new()
	_save_load_overlay.z_index = 85
	_save_load_overlay.save_slot_requested.connect(_on_save_slot_requested)
	_save_load_overlay.load_slot_requested.connect(_on_load_slot_requested)
	_save_load_overlay.delete_slot_requested.connect(_on_delete_slot_requested)
	_save_load_overlay.close_requested.connect(_on_save_load_closed)
	add_child(_save_load_overlay)


func _build_tutorial_coach() -> void:
	_tutorial_coach = TutorialCoachScript.new()
	_tutorial_coach.z_index = 65
	_tutorial_coach.skip_requested.connect(_on_skip_tutorial_requested)
	_tutorial_coach.configure(session.get_tutorial_coach_data())
	add_child(_tutorial_coach)


func _on_skip_tutorial_requested() -> void:
	session.mark_tutorial_completed()
	if _tutorial_coach != null:
		_tutorial_coach.hide_coach()
	_show_toast("已略過教學")


func _evaluate_tutorial_coach() -> void:
	if _tutorial_coach == null:
		return
	var st = session.get_state()
	if st.quarter_index != 1 or bool(st.tutorial_completed) or _sys_menu_open or (_save_load_overlay != null and _save_load_overlay.visible):
		_tutorial_coach.hide_coach()
		return
	if st.phase == SimConst.PHASE_LEDGER_SETTLEMENT:
		if _ledger_overlay != null and _ledger_overlay.visible:
			_tutorial_coach.update_step("BALANCE_LEDGER", Rect2(), Vector2(360.0, 6.0), 1200.0, true)
		elif not _focus_open:
			var l_rect: Rect2 = _ledger_prop.get_global_rect() if _ledger_prop != null else Rect2()
			_tutorial_coach.update_step("BALANCE_LEDGER", l_rect, Vector2(360.0, 834.0), 1120.0, true)
		else:
			_tutorial_coach.hide_coach()
		return
	if st.phase != SimConst.PHASE_DESK_REVIEW:
		_tutorial_coach.hide_coach()
		return
	if _prologue_overlay.visible or _martin_briefing_overlay.visible or _martin_brief_overlay.visible or _handover_intro_overlay.visible or _morning_paper_overlay.visible or _budget_overlay.visible or _filing_overlay.visible or _berlin_night_overlay.visible:
		_tutorial_coach.hide_coach()
		return

	var ind_ds: Dictionary = st.document_states.get("RFM-1938-IND-004", {})
	var ber_ds: Dictionary = st.document_states.get("RFM-1938-BER-002", {})
	var ind_stamped: bool = str(ind_ds.get("status", "PENDING")) == "STAMPED"
	var ber_stamped: bool = str(ber_ds.get("status", "PENDING")) == "STAMPED"
	var ind_evidence: bool = bool(ind_ds.get("evidence_found", false))
	var ind_opened: bool = _open_cards.has("RFM-1938-IND-004")
	var base_pulled: bool = st.pulled_archive_docs.has(SimConst.Q1_BASELINE_ARCHIVE_DOC_ID) or st.pulled_archive_docs.has("RFM-1938-PRC-Q1")
	var base_opened: bool = _open_cards.has(SimConst.Q1_BASELINE_ARCHIVE_DOC_ID) or _open_cards.has("RFM-1938-PRC-Q1")
	var call_102_key: String = "%d_%s_102" % [st.quarter_index, st.phase]
	var called_102: bool = st.phone_call_log.has(call_102_key)

	var step_id: String = ""
	var hl_rect := Rect2()
	const FIXED_TUTORIAL_POS := Vector2(360.0, 834.0)
	const FIXED_TUTORIAL_WIDTH: float = 1120.0
	var note_pos := FIXED_TUTORIAL_POS
	var note_w: float = FIXED_TUTORIAL_WIDTH
	var use_compact: bool = true

	if not ind_stamped:
		if ind_evidence:
			if not called_102:
				step_id = "CALL_MARTIN_102"
				if _phone_overlay.visible:
					var ext_btn_ev := _phone_overlay.find_child("ExtBtn_102", true, false) as Control
					hl_rect = ext_btn_ev.get_global_rect() if ext_btn_ev != null else Rect2()
				elif not _focus_open and not _is_head_up:
					hl_rect = _phone_prop.get_global_rect() if _phone_prop != null else Rect2()
				elif _dossier_overlay.visible:
					var back_btn_ev := _dossier_overlay.find_child("BackToOfficeBtn", true, false) as Control
					hl_rect = back_btn_ev.get_global_rect() if back_btn_ev != null else Rect2()
				else:
					_tutorial_coach.hide_coach()
					return
			else:
				step_id = "STAMP_FIRST_DOC"
				hl_rect = _stamp_dock.get_global_rect() if _stamp_dock.visible else Rect2()
		elif not base_pulled and not ind_opened:
			step_id = "OPEN_FIRST_DOC"
			if _dossier_overlay.visible:
				var btn1 := _dossier_doc_btns_box.find_child("OpenDocBtn_RFM-1938-IND-004", true, false) as Control
				hl_rect = btn1.get_global_rect() if btn1 != null else Rect2()
			elif not _focus_open and not _is_head_up:
				hl_rect = _pending_tray_prop.get_global_rect() if _pending_tray_prop != null else Rect2()
			elif not _focus_open and _is_head_up:
				hl_rect = _view_guide_down_btn.get_global_rect() if _view_guide_down_btn != null else Rect2()
		elif not base_pulled and ind_opened:
			step_id = "PULL_ARCHIVE"
			if _archive_overlay.visible:
				var pull_btn := _archive_list_box.find_child("PullArchiveBtn_RFM-1938-PRC-Q1", true, false) as Control
				if pull_btn == null:
					pull_btn = _archive_list_box.find_child("PullArchiveBtn_RFM-1937-IND-001", true, false) as Control
				hl_rect = pull_btn.get_global_rect() if pull_btn != null else Rect2()
			elif _dossier_overlay.visible:
				var cab_btn := _dossier_overlay.find_child("OpenCabinetFromDeskBtn", true, false) as Control
				hl_rect = cab_btn.get_global_rect() if cab_btn != null else Rect2()
			elif not _focus_open and _is_head_up:
				hl_rect = _archive_prop.get_global_rect() if _archive_prop != null else Rect2()
			elif not _focus_open and not _is_head_up:
				hl_rect = _view_guide_up_btn.get_global_rect() if _view_guide_up_btn != null else Rect2()
		elif base_pulled and (_is_head_up and not _focus_open or not _dossier_overlay.visible or not ind_opened or not base_opened):
			if _phone_overlay.visible:
				_tutorial_coach.hide_coach()
				return
			step_id = "ARRANGE_DESK"
			if _is_head_up and not _focus_open:
				hl_rect = _view_guide_down_btn.get_global_rect() if _view_guide_down_btn != null else Rect2()
			elif not _focus_open:
				hl_rect = _pending_tray_prop.get_global_rect() if _pending_tray_prop != null else Rect2()
			else:
				var ob := _dossier_doc_btns_box.find_child("OpenDocBtn_RFM-1938-IND-004", true, false) as Control
				hl_rect = ob.get_global_rect() if ob != null else Rect2()
		else:
			step_id = "RED_PENCIL_LINK"
			hl_rect = _red_pencil_btn.get_global_rect() if (_red_pencil_btn != null and _stamp_dock.visible) else Rect2()
	elif not ber_stamped:
		step_id = "REVIEW_CLEAN_DOC"
		if _dossier_overlay.visible:
			var ber_btn := _dossier_doc_btns_box.find_child("OpenDocBtn_RFM-1938-BER-002", true, false) as Control
			hl_rect = ber_btn.get_global_rect() if ber_btn != null else Rect2()
		elif not _focus_open and not _is_head_up:
			hl_rect = _pending_tray_prop.get_global_rect() if _pending_tray_prop != null else Rect2()
		else:
			_tutorial_coach.hide_coach()
			return
	else:
		_tutorial_coach.hide_coach()
		return

	_tutorial_coach.update_step(step_id, hl_rect, note_pos, note_w, use_compact)


func _refresh_quarter_ui() -> void:
	var qdata: Dictionary = session.get_quarter_data()
	if _doc_paper_date_lbl != null:
		_doc_paper_date_lbl.text = str(qdata.get("period_title", ""))
	var mp: Dictionary = qdata.get("morning_paper", {})
	if _doc_paper_head_lbl != null:
		_doc_paper_head_lbl.text = str(mp.get("headline", ""))
	if _doc_paper_brief_lbl != null:
		var brief_txt: String = str(mp.get("cold_brief", ""))
		_doc_paper_brief_lbl.text = brief_txt
		if _doc_paper_brief_rich != null:
			_doc_paper_brief_rich.text = CharPopupScript.format_bbcode_with_names(brief_txt, session.get_state().quarter_index, false)
	if _weber_paper_margin_panel != null and _weber_paper_margin_rich != null:
		var margin_txt: String = str(mp.get("weber_paper_margin_note", ""))
		_weber_paper_margin_panel.visible = not margin_txt.is_empty()
		if not margin_txt.is_empty():
			var close_i: String = "[" + String.chr(47) + "i]"
			var linked_m: String = CharPopupScript.format_bbcode_with_names(margin_txt, session.get_state().quarter_index, false)
			_weber_paper_margin_rich.text = "[i]✎ %s%s" % [linked_m, close_i]
	_refresh_martin_sticky_notes()
	_refresh_incoming_call_indicators()
	var plain_brief_txt: String = str(mp.get("plain_brief", ""))
	if _narrative_martin_brief_body != null:
		_narrative_martin_brief_body.text = plain_brief_txt
	if _martin_brief_note_prop != null:
		_martin_brief_note_prop.visible = not plain_brief_txt.is_empty()
	_rebuild_budget_rows()
	_rebuild_dossier_doc_buttons()
	_rebuild_drawer_grid()
	_refresh_archive_drawer()
	_refresh_phone_view()
	_refresh_notice_board()
	_refresh_family_photo_content()
	if _tutorial_coach != null:
		_tutorial_coach.configure(session.get_tutorial_coach_data())


func _rebuild_budget_rows() -> void:
	if _budget_rows_box == null:
		return
	for child in _budget_rows_box.get_children():
		_budget_rows_box.remove_child(child)
		child.queue_free()
	var hints_data: Dictionary = session.get_budget_hints_data()
	if _ledger_budget_header_note_lbl != null:
		_ledger_budget_header_note_lbl.text = str(hints_data.get("header_note", ""))
	_budget_sliders.clear()
	_budget_val_labels.clear()
	_budget_effect_labels.clear()
	_budget_dept_hint_labels.clear()
	_budget_conseq_labels.clear()
	if _ledger_budget_conseq_reserve_lbl != null:
		_budget_conseq_labels["RESERVE"] = _ledger_budget_conseq_reserve_lbl
	_budget_dept_baselines.clear()
	var default_baselines: Dictionary = {"WAR": 34.0, "IND": 26.0, "RAL": 14.0, "CIV": 15.0, "BER": 11.0}
	var default_accents: Dictionary = {
		"WAR": "#8C2D28",
		"IND": "#35516B",
		"RAL": "#6E5A35",
		"CIV": "#26533D",
		"BER": "#4A2B4F",
	}
	var dept_items: Array = []
	var raw_depts: Variant = hints_data.get("departments", [])
	if raw_depts is Dictionary:
		var dept_map: Dictionary = raw_depts as Dictionary
		for dk in ["WAR", "IND", "RAL", "CIV", "BER"]:
			if dept_map.has(dk):
				var entry_d: Dictionary = (dept_map[dk] as Dictionary).duplicate(true)
				entry_d["department_id"] = dk
				if not entry_d.has("label"):
					entry_d["label"] = str(entry_d.get("short_name", dk))
				if not entry_d.has("baseline_pct"):
					entry_d["baseline_pct"] = float(default_baselines.get(dk, 20.0))
				if not entry_d.has("accent"):
					entry_d["accent"] = str(default_accents.get(dk, "#6E5A35"))
				dept_items.append(entry_d)
	else:
		dept_items = raw_depts as Array
	for entry in dept_items:
		var item: Dictionary = entry as Dictionary
		var key: String = str(item.get("department_id", ""))
		var zh: String = str(item.get("label", key))
		var init_v: float = float(item.get("baseline_pct", 20.0))
		var accent: Color = Color(str(item.get("accent", "#6E5A35")))
		_budget_dept_baselines[key] = init_v
		var block := VBoxContainer.new()
		block.add_theme_constant_override("separation", 3)
		_budget_rows_box.add_child(block)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		block.add_child(row)
		var lbl := Label.new()
		lbl.text = zh
		lbl.custom_minimum_size = Vector2(88, 0)
		ThemeScript.apply_label_style(lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY, false, true)
		row.add_child(lbl)
		var slider := HSlider.new()
		slider.name = "BudgetSlider_" + key
		slider.min_value = 0.0
		slider.max_value = 60.0
		slider.step = 1.0
		slider.value = init_v
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ThemeScript.apply_slider_style(slider, accent)
		slider.value_changed.connect(func(_v: float) -> void: _update_budget_readout())
		row.add_child(slider)
		var ledger_v := Label.new()
		ledger_v.custom_minimum_size = Vector2(72, 0)
		ledger_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ThemeScript.apply_label_style(ledger_v, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY, true)
		row.add_child(ledger_v)
		var ledger_eff := Label.new()
		ledger_eff.custom_minimum_size = Vector2(260, 0)
		ledger_eff.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ThemeScript.apply_label_style(ledger_eff, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
		row.add_child(ledger_eff)
		var ledger_hint := Label.new()
		ledger_hint.name = "ledger_budget_hint_" + key
		ledger_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(ledger_hint, ThemeScript.FONT_META, ThemeScript.PENCIL_HINT)
		block.add_child(ledger_hint)
		_budget_sliders[key] = slider
		_budget_val_labels[key] = ledger_v
		_budget_effect_labels[key] = ledger_eff
		_budget_dept_hint_labels[key] = ledger_hint
		if key == "WAR" or key == "IND" or key == "CIV":
			var ledger_conseq := Label.new()
			ledger_conseq.name = "ledger_budget_conseq_" + key
			ledger_conseq.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ThemeScript.apply_label_style(ledger_conseq, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
			block.add_child(ledger_conseq)
			_budget_conseq_labels[key] = ledger_conseq
	_update_budget_readout()


func _refresh_dossier_tab_styles() -> void:
	if _dossier_doc_btns_box == null:
		return
	for ch in _dossier_doc_btns_box.get_children():
		if ch is Button:
			var btn := ch as Button
			var is_curr: bool = (btn.text == _selected_doc_id)
			if is_curr:
				ThemeScript.apply_button_style(btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_DOC, ThemeScript.BRASS_HOVER, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 3, 12, 6, ThemeScript.BRASS_HOVER)
			else:
				ThemeScript.apply_button_style(btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK.darkened(0.22), ThemeScript.FONT_META, 1, 12, 6, ThemeScript.BRASS_PRIMARY)


func _rebuild_dossier_doc_buttons() -> void:
	if _dossier_doc_btns_box == null:
		return
	for child in _dossier_doc_btns_box.get_children():
		_dossier_doc_btns_box.remove_child(child)
		child.queue_free()
	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var tab_btn := Button.new()
		tab_btn.name = "OpenDocBtn_" + doc_id
		tab_btn.text = doc_id
		ThemeScript.apply_button_style(tab_btn, ThemeScript.FOLDER_KRAFT, ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 12, 6)
		tab_btn.pressed.connect(func() -> void: open_desk_document(doc_id))
		_dossier_doc_btns_box.add_child(tab_btn)
	_refresh_dossier_tab_styles()


func _rebuild_drawer_grid() -> void:
	if _drawer_grid == null:
		return
	for child in _drawer_grid.get_children():
		child.queue_free()
	var item_ids: Array = session.get_state().drawer_items
	if not item_ids.is_empty() and not item_ids.has(_selected_drawer_item_id):
		_selected_drawer_item_id = str(item_ids[0])
	for slot_idx in range(6):
		var slot_panel := PanelContainer.new()
		slot_panel.custom_minimum_size = Vector2(310, 150)
		slot_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#2D2119"), ThemeScript.BRASS_SHADOW, 2, 12, 10))
		_drawer_grid.add_child(slot_panel)

		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.add_theme_constant_override("separation", 6)
		slot_panel.add_child(sv)

		if slot_idx < item_ids.size():
			var item_id: String = str(item_ids[slot_idx])
			var item: Dictionary = session.get_drawer_item_meta(item_id)
			var icon := PropsScript.DrawerItemIcon.new(item_id)
			icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			sv.add_child(icon)
			var pick_btn := Button.new()
			pick_btn.name = "choice_drawer_" + item_id
			pick_btn.text = str(item.get("title", item_id))
			ThemeScript.apply_button_style(pick_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_LIGHT, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 10, 4)
			pick_btn.pressed.connect(func() -> void:
				_drawer_burn_notice = ""
				_selected_drawer_item_id = item_id
				_refresh_drawer_detail()
			)
			sv.add_child(pick_btn)
		else:
			var empty_icon := PropsScript.DrawerItemIcon.new("")
			empty_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			sv.add_child(empty_icon)
			var empty_lbl := Label.new()
			empty_lbl.text = "預留格位"
			empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ThemeScript.apply_label_style(empty_lbl, ThemeScript.FONT_META, ThemeScript.INK_MUTED)
			sv.add_child(empty_lbl)
	_refresh_drawer_detail()


func _build_system_menu_overlay() -> void:
	_system_menu_overlay = ColorRect.new()
	_system_menu_overlay.name = "SystemMenuOverlay"
	_system_menu_overlay.color = ThemeScript.OVERLAY_SCRIM
	_system_menu_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_system_menu_overlay.visible = false
	_system_menu_overlay.z_index = 80
	add_child(_system_menu_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_system_menu_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(460, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "系統選單"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var btn_specs: Array[Array] = [
		["SysSaveBtn", "存檔", func() -> void: _open_save_from_sys()],
		["SysLoadBtn", "讀檔", func() -> void: _open_save_from_sys()],
		["SysRestartBtn", "重開本季", func() -> void: _on_restart_from_sys()],
		["SysResumeBtn", "返回辦公桌", func() -> void: toggle_system_menu()],
	]
	for spec in btn_specs:
		var b := Button.new()
		b.name = str(spec[0])
		b.text = str(spec[1])
		b.custom_minimum_size = Vector2(0, 50)
		ThemeScript.apply_button_style(b, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
		b.pressed.connect(spec[2])
		vbox.add_child(b)


func toggle_system_menu() -> void:
	_sys_menu_open = not _sys_menu_open
	_system_menu_overlay.visible = _sys_menu_open
	_update_guide_bars()
	_evaluate_tutorial_coach()


func _open_save_from_sys() -> void:
	_save_opened_from_sys = true
	_system_menu_overlay.visible = false
	_save_load_overlay.refresh_slots()
	_save_load_overlay.visible = true


func _on_save_load_closed() -> void:
	_save_load_overlay.visible = false
	if _save_opened_from_sys:
		_save_opened_from_sys = false
		_system_menu_overlay.visible = true
		_sys_menu_open = true
	_update_guide_bars()


func _on_restart_from_sys() -> void:
	_sys_menu_open = false
	_system_menu_overlay.visible = false
	_on_restart_quarter()


func _build_character_card_popup() -> void:
	_character_card_popup = CharPopupScript.new()
	add_child(_character_card_popup)


func open_character_card(char_id: String) -> bool:
	if _character_card_popup == null or session == null:
		return false
	var st = session.get_state()
	return _character_card_popup.show_character(char_id, st.quarter_index, st.flags)


func dismiss_character_card() -> void:
	if _character_card_popup != null:
		_character_card_popup.dismiss()


func is_character_card_open() -> bool:
	return _character_card_popup != null and _character_card_popup.visible


func _build_morning_paper_overlay() -> void:
	_morning_paper_overlay = ColorRect.new()
	_morning_paper_overlay.name = "MorningPaperOverlay"
	_morning_paper_overlay.color = ThemeScript.OVERLAY_SCRIM
	_morning_paper_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_morning_paper_overlay.visible = false
	_focus_layer.add_child(_morning_paper_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_morning_paper_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_NEWSPAPER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.INK_PRIMARY,
		8,
		40,
		28
	)
	frame[0].custom_minimum_size = Vector2(1060, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var masthead := Label.new()
	masthead.text = "《柏林晨報》"
	masthead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(masthead, ThemeScript.FONT_HEADLINE, ThemeScript.INK_PRIMARY)
	vbox.add_child(masthead)

	_doc_paper_date_lbl = Label.new()
	_doc_paper_date_lbl.text = str(session.get_quarter_data().get("period_title", ""))
	_doc_paper_date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_doc_paper_date_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(_doc_paper_date_lbl)

	var rule := ColorRect.new()
	rule.color = ThemeScript.INK_PRIMARY
	rule.custom_minimum_size = Vector2(0, 3)
	vbox.add_child(rule)

	var mp: Dictionary = session.get_quarter_data().get("morning_paper", {})
	_doc_paper_head_lbl = Label.new()
	_doc_paper_head_lbl.text = str(mp.get("headline", ""))
	_doc_paper_head_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_doc_paper_head_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	vbox.add_child(_doc_paper_head_lbl)

	var brief_txt: String = str(mp.get("cold_brief", ""))
	var brief_holder := Control.new()
	brief_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var brief_est_h: float = ThemeScript.get_serif_font().get_multiline_string_size(brief_txt, HORIZONTAL_ALIGNMENT_LEFT, 960.0, ThemeScript.FONT_BODY).y
	brief_holder.custom_minimum_size = Vector2(960.0, max(54.0, ceil(brief_est_h) + 12.0))
	vbox.add_child(brief_holder)

	_doc_paper_brief_lbl = Label.new()
	_doc_paper_brief_lbl.text = brief_txt
	_doc_paper_brief_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_doc_paper_brief_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_doc_paper_brief_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_doc_paper_brief_lbl, ThemeScript.FONT_BODY, Color(ThemeScript.INK_SECONDARY.r, ThemeScript.INK_SECONDARY.g, ThemeScript.INK_SECONDARY.b, 0.0))
	brief_holder.add_child(_doc_paper_brief_lbl)

	_doc_paper_brief_rich = RichTextLabel.new()
	_doc_paper_brief_rich.name = "narrative_paper_brief_rich"
	_doc_paper_brief_rich.bbcode_enabled = true
	_doc_paper_brief_rich.fit_content = true
	_doc_paper_brief_rich.scroll_active = false
	_doc_paper_brief_rich.set_anchors_preset(Control.PRESET_FULL_RECT)
	_doc_paper_brief_rich.meta_underlined = false
	_doc_paper_brief_rich.add_theme_font_override("normal_font", ThemeScript.get_serif_font())
	_doc_paper_brief_rich.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_BODY)
	_doc_paper_brief_rich.add_theme_color_override("default_color", ThemeScript.INK_SECONDARY)
	_doc_paper_brief_rich.text = CharPopupScript.format_bbcode_with_names(brief_txt, session.get_state().quarter_index, false)
	_doc_paper_brief_rich.meta_clicked.connect(func(meta: Variant) -> void: open_character_card(str(meta)))
	brief_holder.add_child(_doc_paper_brief_rich)

	vbox.add_child(_make_newspaper_illustration())

	var margin_txt: String = str(mp.get("weber_paper_margin_note", ""))
	_weber_paper_margin_panel = PanelContainer.new()
	_weber_paper_margin_panel.name = "WeberPaperMarginPanel"
	_weber_paper_margin_panel.visible = not margin_txt.is_empty()
	_weber_paper_margin_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#EFE3C8"), ThemeScript.RED_PENCIL_LINE, 2, 0, 0))
	vbox.add_child(_weber_paper_margin_panel)

	var margin_row := HBoxContainer.new()
	margin_row.add_theme_constant_override("separation", 0)
	_weber_paper_margin_panel.add_child(margin_row)

	var margin_bar := ColorRect.new()
	margin_bar.color = ThemeScript.RED_PENCIL_LINE
	margin_bar.custom_minimum_size = Vector2(5.0, 0.0)
	margin_row.add_child(margin_bar)

	var margin_pad := MarginContainer.new()
	margin_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin_pad.add_theme_constant_override("margin_left", 14)
	margin_pad.add_theme_constant_override("margin_right", 14)
	margin_pad.add_theme_constant_override("margin_top", 8)
	margin_pad.add_theme_constant_override("margin_bottom", 8)
	margin_row.add_child(margin_pad)

	var margin_v := VBoxContainer.new()
	margin_v.add_theme_constant_override("separation", 3)
	margin_pad.add_child(margin_v)

	var margin_hdr := Label.new()
	margin_hdr.text = "紅筆圈註"
	ThemeScript.apply_label_style(margin_hdr, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
	margin_v.add_child(margin_hdr)

	var close_i: String = "[" + String.chr(47) + "i]"
	_weber_paper_margin_rich = RichTextLabel.new()
	_weber_paper_margin_rich.name = "narrative_weber_paper_margin_note"
	_weber_paper_margin_rich.bbcode_enabled = true
	_weber_paper_margin_rich.fit_content = true
	_weber_paper_margin_rich.scroll_active = false
	_weber_paper_margin_rich.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weber_paper_margin_rich.meta_underlined = false
	_weber_paper_margin_rich.add_theme_font_override("normal_font", ThemeScript.get_serif_font())
	_weber_paper_margin_rich.add_theme_font_override("italics_font", ThemeScript.get_serif_font())
	_weber_paper_margin_rich.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_BODY_MIN)
	_weber_paper_margin_rich.add_theme_font_size_override("italics_font_size", ThemeScript.FONT_BODY_MIN)
	_weber_paper_margin_rich.add_theme_color_override("default_color", ThemeScript.RED_PENCIL_LINE)
	_weber_paper_margin_rich.text = "[i]✎ %s%s" % [CharPopupScript.format_bbcode_with_names(margin_txt, session.get_state().quarter_index, false), close_i] if not margin_txt.is_empty() else ""
	_weber_paper_margin_rich.meta_clicked.connect(func(meta: Variant) -> void: open_character_card(str(meta)))
	margin_v.add_child(_weber_paper_margin_rich)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	var close_btn := Button.new()
	close_btn.name = "CloseMorningPaperBtn"
	close_btn.text = "折好放回桌角"
	close_btn.custom_minimum_size = Vector2(210, 50)
	ThemeScript.apply_button_style(close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 18, 10)
	close_btn.pressed.connect(_on_morning_paper_closed)
	btn_row.add_child(close_btn)


func _build_martin_brief_overlay() -> void:
	_martin_brief_overlay = ColorRect.new()
	_martin_brief_overlay.name = "MartinBriefOverlay"
	_martin_brief_overlay.color = ThemeScript.OVERLAY_SCRIM
	_martin_brief_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_martin_brief_overlay.visible = false
	_focus_layer.add_child(_martin_brief_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_martin_brief_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(760, 0)
	card.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_SHADOW, 3, 34, 24))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	var pin_bar := HBoxContainer.new()
	pin_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(pin_bar)
	var pin_dot := Control.new()
	pin_dot.name = "MartinBriefPin"
	pin_dot.custom_minimum_size = Vector2(24, 24)
	pin_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin_dot.draw.connect(func() -> void:
		var c: Vector2 = pin_dot.size * 0.5
		pin_dot.draw_circle(c + Vector2(1.8, 2.6), 8.5, ThemeScript.SHADOW_DEEP)
		pin_dot.draw_circle(c, 8.5, ThemeScript.RED_PENCIL_LINE.darkened(0.32))
		pin_dot.draw_circle(c, 6.8, ThemeScript.RED_PENCIL_LINE)
		pin_dot.draw_circle(c, 8.5, ThemeScript.BRASS_PRIMARY, false, 1.5)
		pin_dot.draw_circle(c + Vector2(-2.3, -2.3), 2.4, Color("#F0D9C8"))
	)
	pin_bar.add_child(pin_dot)

	var narrative_hdr := Label.new()
	narrative_hdr.name = "MartinBriefTitleLabel"
	narrative_hdr.text = "馬丁便條・今晨急件摘要"
	narrative_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(narrative_hdr, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY, false, true)
	vbox.add_child(narrative_hdr)

	var div := ColorRect.new()
	div.color = ThemeScript.BRASS_SHADOW
	div.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(div)

	var init_plain: String = str((session.get_quarter_data().get("morning_paper", {}) as Dictionary).get("plain_brief", ""))
	_narrative_martin_brief_body = Label.new()
	_narrative_martin_brief_body.name = "narrative_martin_brief_body"
	_narrative_martin_brief_body.text = init_plain
	_narrative_martin_brief_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_martin_brief_body.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(_narrative_martin_brief_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(_narrative_martin_brief_body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	var close_btn := Button.new()
	close_btn.name = "CloseMartinBriefBtn"
	close_btn.text = "收妥便條"
	close_btn.custom_minimum_size = Vector2(180, 48)
	ThemeScript.apply_button_style(close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 18, 10)
	close_btn.pressed.connect(_on_martin_brief_closed)
	btn_row.add_child(close_btn)


func _make_newspaper_illustration() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(960, 220)
	panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, 1, 12, 12))
	var art := Control.new()
	art.custom_minimum_size = Vector2(920, 190)
	art.draw.connect(func() -> void:
		var w: float = art.size.x
		var h: float = art.size.y
		art.draw_rect(Rect2(0, 0, w, h), Color("#DDD4BE"), true)
		var ground_y: float = h - 26.0
		art.draw_rect(Rect2(0, ground_y, w, 26.0), ThemeScript.INK_SECONDARY, true)
		var smoke_col := Color(0.32, 0.29, 0.27, 0.28)
		for i in range(8):
			var bx: float = 48.0 + float(i) * 108.0
			var bw: float = 76.0 if i % 2 == 0 else 64.0
			var bh: float = 68.0 + float((i * 29) % 52)
			art.draw_rect(Rect2(bx, ground_y - bh, bw, bh), ThemeScript.INK_PRIMARY.lightened(0.08 if i % 2 == 0 else 0.0), true)
			art.draw_colored_polygon(PackedVector2Array([
				Vector2(bx, ground_y - bh),
				Vector2(bx + bw * 0.5, ground_y - bh - 18.0),
				Vector2(bx + bw, ground_y - bh),
			]), ThemeScript.INK_SECONDARY)
			if i % 2 == 0:
				var sx: float = bx + bw * 0.65
				var sy: float = ground_y - bh - 56.0
				art.draw_rect(Rect2(sx - 6.0, sy, 12.0, 56.0), ThemeScript.INK_PRIMARY, true)
				art.draw_circle(Vector2(sx + 10.0, sy - 8.0), 11.0, smoke_col)
				art.draw_circle(Vector2(sx + 28.0, sy - 16.0), 15.0, Color(0.32, 0.29, 0.27, 0.20))
				art.draw_circle(Vector2(sx + 50.0, sy - 24.0), 18.0, Color(0.32, 0.29, 0.27, 0.13))
			for wy in range(2):
				for wx in range(3):
					art.draw_rect(Rect2(bx + 12.0 + float(wx) * 18.0, ground_y - bh + 16.0 + float(wy) * 20.0, 10.0, 12.0), Color("#DDD4BE"), true)
	)
	panel.add_child(art)
	return panel


func _build_budget_overlay() -> void:
	_budget_overlay = ColorRect.new()
	_budget_overlay.name = "BudgetAllocOverlay"
	_budget_overlay.color = ThemeScript.OVERLAY_SCRIM
	_budget_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_budget_overlay.visible = false
	_focus_layer.add_child(_budget_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_budget_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		18
	)
	frame[0].custom_minimum_size = Vector2(1180, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "季度預算配置"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	_ledger_budget_header_note_lbl = Label.new()
	_ledger_budget_header_note_lbl.name = "ledger_budget_header_note"
	_ledger_budget_header_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ledger_budget_header_note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_ledger_budget_header_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.PENCIL_HINT)
	vbox.add_child(_ledger_budget_header_note_lbl)

	var header_rule := ColorRect.new()
	header_rule.color = ThemeScript.BRASS_SHADOW
	header_rule.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(header_rule)

	_budget_rows_box = VBoxContainer.new()
	_budget_rows_box.add_theme_constant_override("separation", 8)
	vbox.add_child(_budget_rows_box)

	var res_footer := PanelContainer.new()
	res_footer.name = "BudgetReserveSummaryPanel"
	res_footer.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#EAE0C8"), ThemeScript.BRASS_SHADOW, 2, 14, 6))
	vbox.add_child(res_footer)
	_ledger_budget_conseq_reserve_lbl = Label.new()
	_ledger_budget_conseq_reserve_lbl.name = "ledger_budget_conseq_RESERVE"
	_ledger_budget_conseq_reserve_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_ledger_budget_conseq_reserve_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
	res_footer.add_child(_ledger_budget_conseq_reserve_lbl)
	_budget_conseq_labels["RESERVE"] = _ledger_budget_conseq_reserve_lbl

	var helper_row := HBoxContainer.new()
	helper_row.add_theme_constant_override("separation", 12)
	vbox.add_child(helper_row)

	var fill_btn := Button.new()
	fill_btn.name = "FillRemainBudgetBtn"
	fill_btn.text = "補齊剩餘"
	ThemeScript.apply_button_style(fill_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 2, 14, 6)
	fill_btn.add_theme_stylebox_override("disabled", ThemeScript.make_box(Color("#DDD6C8"), ThemeScript.INK_MUTED, 2, 14, 6))
	fill_btn.pressed.connect(_on_budget_fill_remaining)
	helper_row.add_child(fill_btn)
	_budget_fill_btn = fill_btn

	var reset_btn := Button.new()
	reset_btn.name = "ResetBudgetBtn"
	reset_btn.text = "恢復預設"
	ThemeScript.apply_button_style(reset_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	reset_btn.pressed.connect(_on_budget_reset_defaults)
	helper_row.add_child(reset_btn)

	_budget_hint_lbl = Label.new()
	_budget_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_budget_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_budget_hint_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_SECONDARY)
	helper_row.add_child(_budget_hint_lbl)

	_budget_submit_btn = Button.new()
	_budget_submit_btn.name = "SubmitBudgetBtn"
	_budget_submit_btn.text = "簽發分配令"
	_budget_submit_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(_budget_submit_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 18, 10)
	_budget_submit_btn.pressed.connect(_on_budget_submitted)
	vbox.add_child(_budget_submit_btn)
	_rebuild_budget_rows()


func _build_filing_overlay() -> void:
	_filing_overlay = ColorRect.new()
	_filing_overlay.name = "MorningFilingOverlay"
	_filing_overlay.color = ThemeScript.OVERLAY_SCRIM
	_filing_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_filing_overlay.visible = false
	_focus_layer.add_child(_filing_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_filing_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_DOC,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(760, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "晨間收發核對"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var doc_body := Label.new()
	doc_body.text = "兩份待審卷宗已放入桌面收件木盤，副手已完成索引歸檔。"
	doc_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(doc_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_body)

	var start_btn := Button.new()
	start_btn.name = "StartReviewBtn"
	start_btn.text = "開始審批"
	start_btn.custom_minimum_size = Vector2(0, 50)
	ThemeScript.apply_button_style(start_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 18, 10)
	start_btn.pressed.connect(_on_filing_completed)
	vbox.add_child(start_btn)


func _build_handover_intro_overlay() -> void:
	_handover_intro_overlay = ColorRect.new()
	_handover_intro_overlay.name = "HandoverIntroOverlay"
	_handover_intro_overlay.color = ThemeScript.OVERLAY_SCRIM
	_handover_intro_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_handover_intro_overlay.visible = false
	_focus_layer.add_child(_handover_intro_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_handover_intro_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		40,
		30
	)
	frame[0].custom_minimum_size = Vector2(920, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var handover: Dictionary = session.get_quarter_data().get("handover_note", {})
	var doc_title := Label.new()
	doc_title.text = str(handover.get("title", "前任總主計長交接便箋"))
	doc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(doc_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_title)

	var doc_date := Label.new()
	doc_date.text = str(handover.get("date_label", ""))
	doc_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(doc_date, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_date)

	var rule := ColorRect.new()
	rule.color = ThemeScript.INK_PRIMARY
	rule.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(rule)

	_narrative_handover_intro_body = Label.new()
	_narrative_handover_intro_body.name = "narrative_handover_intro_body"
	_narrative_handover_intro_body.text = str(handover.get("body", ""))
	_narrative_handover_intro_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_handover_intro_body.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(_narrative_handover_intro_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(_narrative_handover_intro_body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	var accept_btn := Button.new()
	accept_btn.name = "AcceptHandoverBtn"
	accept_btn.text = "收下便箋"
	accept_btn.custom_minimum_size = Vector2(180, 50)
	ThemeScript.apply_button_style(accept_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 18, 10)
	accept_btn.pressed.connect(func() -> void:
		var st = session.get_state()
		if st.quarter_index == 1 and st.phase == SimConst.PHASE_MORNING_PAPER and not st.onboarding_briefing_done:
			_show_focus_view(_morning_paper_overlay)
		else:
			close_focus()
			_show_toast("公文已送入收件木盤")
	)
	btn_row.add_child(accept_btn)


func _build_dossier_review_overlay() -> void:
	_dossier_overlay = Control.new()
	_dossier_overlay.name = "DossierReviewOverlay"
	_dossier_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dossier_overlay.visible = false
	_focus_layer.add_child(_dossier_overlay)

	var blotter_bg := ColorRect.new()
	blotter_bg.color = ThemeScript.BG_DESK_BLOTTER
	blotter_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dossier_overlay.add_child(blotter_bg)

	var border_frame := Panel.new()
	border_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	border_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(Color(0, 0, 0, 0), ThemeScript.BG_WALNUT_DARK, 18))
	_dossier_overlay.add_child(border_frame)

	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(28, 22)
	top_bar.size = Vector2(1864, 58)
	top_bar.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 2, 16, 8))
	_dossier_overlay.add_child(top_bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top_bar.add_child(top_row)

	var bar_title := Label.new()
	bar_title.text = "案頭審閱"
	ThemeScript.apply_label_style(bar_title, ThemeScript.FONT_SUBHEAD, ThemeScript.BRASS_HOVER)
	top_row.add_child(bar_title)

	_dossier_doc_btns_box = HBoxContainer.new()
	_dossier_doc_btns_box.add_theme_constant_override("separation", 12)
	top_row.add_child(_dossier_doc_btns_box)
	_rebuild_dossier_doc_buttons()

	var arch_btn := Button.new()
	arch_btn.name = "OpenCabinetFromDeskBtn"
	arch_btn.text = "卷宗櫃"
	ThemeScript.apply_button_style(arch_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_LIGHT, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 14, 6)
	arch_btn.pressed.connect(open_archive_cabinet)
	top_row.add_child(arch_btn)

	var ledger_btn := Button.new()
	ledger_btn.name = "OpenLedgerFromDeskBtn"
	ledger_btn.text = "翻帳本"
	ThemeScript.apply_button_style(ledger_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_LIGHT, ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 14, 6)
	ledger_btn.pressed.connect(func() -> void:
		_ledger_return_to_review = true
		open_ledger_book("books")
	)
	top_row.add_child(ledger_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	_choice_incoming_call_btn = Button.new()
	_choice_incoming_call_btn.name = "choice_incoming_call_btn"
	_choice_incoming_call_btn.text = ""
	_choice_incoming_call_btn.visible = false
	_incoming_btn_box = ThemeScript.make_box(Color("#6B1F1C"), ThemeScript.BRASS_HOVER, 2, 14, 6)
	ThemeScript.apply_button_style(
		_choice_incoming_call_btn,
		Color("#6B1F1C"),
		Color("#8A2A24"),
		ThemeScript.BRASS_HOVER,
		ThemeScript.INK_ON_DARK,
		ThemeScript.FONT_META,
		2,
		14,
		6
	)
	_choice_incoming_call_btn.add_theme_stylebox_override("normal", _incoming_btn_box)
	_choice_incoming_call_btn.pressed.connect(open_incoming_call)
	top_row.add_child(_choice_incoming_call_btn)

	var back_btn := Button.new()
	back_btn.name = "BackToOfficeBtn"
	back_btn.text = "返回案頭"
	ThemeScript.apply_button_style(back_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 2, 16, 6)
	back_btn.pressed.connect(close_focus)
	top_row.add_child(back_btn)

	_review_desk_area = Control.new()
	_review_desk_area.name = "ReviewDeskArea"
	_review_desk_area.position = REVIEW_DESK_BASE_POS
	_review_desk_area.size = Vector2(1864, 836)
	_review_desk_area.mouse_filter = Control.MOUSE_FILTER_PASS
	_dossier_overlay.add_child(_review_desk_area)

	_red_pencil_overlay = RedPencilOverlayScript.new()
	_red_pencil_overlay.name = "RedPencilOverlay"
	_red_pencil_overlay.z_index = 25
	_review_desk_area.add_child(_red_pencil_overlay)

	_stamp_dock = PanelContainer.new()
	_stamp_dock.name = "StampDock"
	_stamp_dock.position = Vector2(340, 1090)
	_stamp_dock.size = Vector2(1240, 118)
	_stamp_dock.visible = false
	_stamp_dock.z_index = 35
	_stamp_dock.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, 3, 18, 10))
	_dossier_overlay.add_child(_stamp_dock)

	var dock_row := HBoxContainer.new()
	dock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_row.add_theme_constant_override("separation", 14)
	_stamp_dock.add_child(dock_row)

	var stamp_specs: Array[Array] = [
		[SimConst.STAMP_APPROVE, "核准", "GENEHMIGT", ThemeScript.STAMP_APPROVE, false],
		[SimConst.STAMP_REDUCE, "核減", "GEKÜRZT", ThemeScript.STAMP_REDUCE, false],
		[SimConst.STAMP_REJECT, "駁回", "ABGELEHNT", ThemeScript.STAMP_REJECT, false],
		[SimConst.STAMP_PROSECUTE, "移送查辦", "PRÜFUNG", ThemeScript.STAMP_PROSECUTE, false],
		[SimConst.STAMP_GREY_PEN, "灰色鋼筆", "ÄNDERUNG", ThemeScript.PEN_GREY_INK, true],
	]
	for spec in stamp_specs:
		var s_id: String = str(spec[0])
		var s_zh: String = str(spec[1])
		var s_seal: String = str(spec[2])
		var s_col: Color = spec[3]
		var is_grey: bool = bool(spec[4])
		var btn := PropsScript.StampToolButton.new(s_id, s_zh, s_seal, s_col, is_grey)
		btn.stamp_clicked.connect(_on_stamp_tool_pressed)
		btn.stamp_drag_started.connect(_on_stamp_drag_started)
		btn.stamp_drag_moved.connect(_on_stamp_drag_moved)
		btn.stamp_drag_released.connect(_on_stamp_drag_released)
		btn.mouse_entered.connect(func() -> void: _set_preview_stamp(s_id))
		btn.mouse_exited.connect(func() -> void:
			if _dragging_stamp_id.is_empty():
				_clear_preview_stamp()
		)
		dock_row.add_child(btn)
		_stamp_buttons[s_id] = btn

	_red_pencil_btn = PropsScript.RedPencilButton.new()
	_red_pencil_btn.pressed.connect(_toggle_red_pencil_mode)
	dock_row.add_child(_red_pencil_btn)

	_stamp_drag_ghost = PropsScript.StampDragGhost.new()
	_dossier_overlay.add_child(_stamp_drag_ghost)

	_stamp_hover_hint_panel = PanelContainer.new()
	_stamp_hover_hint_panel.name = "StampHoverHintBar"
	_stamp_hover_hint_panel.visible = false
	_stamp_hover_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp_hover_hint_panel.position = Vector2(560, 892)
	_stamp_hover_hint_panel.custom_minimum_size = Vector2(800, 38)
	_stamp_hover_hint_panel.z_index = 36
	_stamp_hover_hint_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#2D2119"), ThemeScript.BRASS_PRIMARY, 2, 16, 6))
	_narrative_stamp_hint_lbl = Label.new()
	_narrative_stamp_hint_lbl.name = "narrative_stamp_hover_hint"
	_narrative_stamp_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_narrative_stamp_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_narrative_stamp_hint_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
	_stamp_hover_hint_panel.add_child(_narrative_stamp_hint_lbl)
	_dossier_overlay.add_child(_stamp_hover_hint_panel)

	_build_desk_calc_sheet()
	_build_stamp_popover()


func _make_calc_sheet_row(parent: VBoxContainer, row_name: String, key_text: String, val_name: String, key_col: Color, val_col: Color) -> Array:
	var row := HBoxContainer.new()
	row.name = row_name
	row.add_theme_constant_override("separation", 8)
	var k_lbl := Label.new()
	k_lbl.text = key_text
	k_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(k_lbl, ThemeScript.FONT_META, key_col)
	row.add_child(k_lbl)
	var ledger_val := Label.new()
	ledger_val.name = val_name
	ledger_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(ledger_val, ThemeScript.FONT_META, val_col, true, true)
	row.add_child(ledger_val)
	parent.add_child(row)
	return [row, k_lbl, ledger_val]


func _build_desk_calc_sheet() -> void:
	_calc_sheet = PanelContainer.new()
	_calc_sheet.name = "DeskCalcSheet"
	_calc_sheet.position = Vector2(1580.0, 96.0)
	_calc_sheet.custom_minimum_size = Vector2(312.0, 0.0)
	_calc_sheet.z_index = 34
	_calc_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_calc_sheet.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#F3EBD6"), Color("#6E5A35"), 2, 0, 0))
	_dossier_overlay.add_child(_calc_sheet)

	var outer_v := VBoxContainer.new()
	outer_v.add_theme_constant_override("separation", 0)
	_calc_sheet.add_child(outer_v)

	var drag_bar := PanelContainer.new()
	drag_bar.name = "CalcSheetDragHeader"
	drag_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	drag_bar.mouse_default_cursor_shape = Control.CURSOR_MOVE
	drag_bar.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#DFD1AE"), Color("#6E5A35"), 2, 12, 6))
	drag_bar.gui_input.connect(_on_calc_sheet_header_gui_input)
	outer_v.add_child(drag_bar)

	var header_h := HBoxContainer.new()
	header_h.mouse_filter = Control.MOUSE_FILTER_PASS
	header_h.add_theme_constant_override("separation", 8)
	drag_bar.add_child(header_h)

	var title_lbl := Label.new()
	title_lbl.name = "CalcSheetTitleLabel"
	title_lbl.text = "國庫速算單"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(title_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
	header_h.add_child(title_lbl)

	_calc_sheet_toggle_btn = Button.new()
	_calc_sheet_toggle_btn.name = "CalcSheetToggleBtn"
	_calc_sheet_toggle_btn.text = "收合"
	ThemeScript.apply_button_style(_calc_sheet_toggle_btn, Color("#EFE4C6"), Color("#E6D7B0"), Color("#6E5A35"), ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 2, 8, 2)
	_calc_sheet_toggle_btn.pressed.connect(_toggle_calc_sheet_collapsed)
	header_h.add_child(_calc_sheet_toggle_btn)

	var body_pad := MarginContainer.new()
	body_pad.add_theme_constant_override("margin_left", 14)
	body_pad.add_theme_constant_override("margin_right", 14)
	body_pad.add_theme_constant_override("margin_top", 10)
	body_pad.add_theme_constant_override("margin_bottom", 12)
	outer_v.add_child(body_pad)

	_calc_sheet_body = VBoxContainer.new()
	_calc_sheet_body.name = "CalcSheetBody"
	_calc_sheet_body.add_theme_constant_override("separation", 6)
	body_pad.add_child(_calc_sheet_body)

	var r_carry: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcCarryoverRow", "上季結轉盈餘", "ledger_calc_carryover_val", ThemeScript.INK_SECONDARY, ThemeScript.INK_SECONDARY)
	_ledger_calc_carry_lbl = r_carry[2]

	var r_reg: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcRegularRow", "本季稅收與公債", "ledger_calc_regular_val", ThemeScript.INK_PRIMARY, ThemeScript.INK_PRIMARY)
	_ledger_calc_reg_lbl = r_reg[2]

	var r_res: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcReserveRow", "機動儲備調撥", "ledger_calc_reserve_val", ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE)
	_calc_reserve_row = r_res[0]
	_ledger_calc_reserve_lbl = r_res[2]
	_calc_reserve_row.visible = false

	var r_levy: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcSpecialLevyRow", "特別徵收進帳", "ledger_calc_levy_val", ThemeScript.INK_PRIMARY, ThemeScript.INK_PRIMARY)
	_calc_levy_row = r_levy[0]
	_ledger_calc_levy_lbl = r_levy[2]
	_calc_levy_row.visible = false

	var r_forf: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcForfeitureRow", "審計查封罰沒", "ledger_calc_forfeiture_val", ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE)
	_calc_forfeit_row = r_forf[0]
	_ledger_calc_forfeit_lbl = r_forf[2]
	_calc_forfeit_row.visible = false

	var r_rev: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcReversalRow", "遞延到期回沖", "ledger_calc_reversal_val", ThemeScript.STAMP_REJECT, ThemeScript.STAMP_REJECT)
	_calc_reversal_row = r_rev[0]
	_ledger_calc_reversal_lbl = r_rev[2]
	_calc_reversal_row.visible = false

	var thin_rule := ColorRect.new()
	thin_rule.color = Color("#C2B38D")
	thin_rule.custom_minimum_size = Vector2(0, 1)
	_calc_sheet_body.add_child(thin_rule)

	var r_alloc: Array = _make_calc_sheet_row(_calc_sheet_body, "CalcAllocatedRow", "已批支出", "ledger_calc_allocated_val", ThemeScript.INK_PRIMARY, ThemeScript.INK_PRIMARY)
	_ledger_calc_alloc_lbl = r_alloc[2]

	_calc_preview_row = HBoxContainer.new()
	_calc_preview_row.name = "CalcPreviewRow"
	_calc_preview_row.visible = false
	_calc_preview_row.add_theme_constant_override("separation", 8)
	_ledger_calc_preview_key_lbl = Label.new()
	_ledger_calc_preview_key_lbl.name = "ledger_calc_preview_key"
	_ledger_calc_preview_key_lbl.text = "此案將撥"
	_ledger_calc_preview_key_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(_ledger_calc_preview_key_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
	_calc_preview_row.add_child(_ledger_calc_preview_key_lbl)
	_ledger_calc_preview_val_lbl = Label.new()
	_ledger_calc_preview_val_lbl.name = "ledger_calc_preview_val"
	_ledger_calc_preview_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_ledger_calc_preview_val_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, true, true)
	_calc_preview_row.add_child(_ledger_calc_preview_val_lbl)
	_calc_sheet_body.add_child(_calc_preview_row)

	var thick_rule := ColorRect.new()
	thick_rule.color = Color("#6E5A35")
	thick_rule.custom_minimum_size = Vector2(0, 2)
	_calc_sheet_body.add_child(thick_rule)

	var total_row := HBoxContainer.new()
	total_row.name = "CalcTotalRow"
	total_row.add_theme_constant_override("separation", 8)
	_ledger_calc_total_key_lbl = Label.new()
	_ledger_calc_total_key_lbl.name = "ledger_calc_total_key"
	_ledger_calc_total_key_lbl.text = "目前結餘"
	_ledger_calc_total_key_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ledger_calc_total_key_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_ledger_calc_total_key_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
	total_row.add_child(_ledger_calc_total_key_lbl)

	_calc_total_badge = PanelContainer.new()
	_calc_total_badge.name = "CalcTotalBadge"
	_calc_total_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#2D4739"), ThemeScript.BRASS_PRIMARY, 2, 10, 3))
	_ledger_calc_total_val_lbl = Label.new()
	_ledger_calc_total_val_lbl.name = "ledger_calc_total_val"
	_ledger_calc_total_val_lbl.text = "+16.0 億"
	ThemeScript.apply_label_style(_ledger_calc_total_val_lbl, ThemeScript.FONT_META, Color("#E5ECCE"), true, true)
	_calc_total_badge.add_child(_ledger_calc_total_val_lbl)
	total_row.add_child(_calc_total_badge)
	_calc_sheet_body.add_child(total_row)

	_build_martin_sticky_panel()


func _build_martin_sticky_panel() -> void:
	_martin_sticky_panel = PanelContainer.new()
	_martin_sticky_panel.name = "MartinStickyNotePanel"
	_martin_sticky_panel.position = Vector2(1580.0, 316.0)
	_martin_sticky_panel.custom_minimum_size = Vector2(312.0, 0.0)
	_martin_sticky_panel.size = Vector2(312.0, 120.0)
	_martin_sticky_panel.z_index = 33
	_martin_sticky_panel.visible = false
	_martin_sticky_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_martin_sticky_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_SHADOW, 2, 0, 0))
	_dossier_overlay.add_child(_martin_sticky_panel)

	var outer_v := VBoxContainer.new()
	outer_v.custom_minimum_size = Vector2(312.0, 0.0)
	outer_v.add_theme_constant_override("separation", 0)
	_martin_sticky_panel.add_child(outer_v)

	var hdr_bar := PanelContainer.new()
	hdr_bar.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#E3CF8C"), ThemeScript.BRASS_SHADOW, 2, 12, 5))
	outer_v.add_child(hdr_bar)

	var hdr_h := HBoxContainer.new()
	hdr_h.add_theme_constant_override("separation", 8)
	hdr_bar.add_child(hdr_h)

	var hdr_lbl := Label.new()
	hdr_lbl.text = "馬丁便利貼"
	hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(hdr_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
	hdr_h.add_child(hdr_lbl)

	_martin_sticky_toggle_btn = Button.new()
	_martin_sticky_toggle_btn.name = "MartinStickyToggleBtn"
	_martin_sticky_toggle_btn.text = "收合"
	ThemeScript.apply_button_style(_martin_sticky_toggle_btn, Color("#EFE0A8"), Color("#E7D493"), ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 2, 8, 2)
	_martin_sticky_toggle_btn.pressed.connect(_toggle_martin_sticky_collapsed)
	hdr_h.add_child(_martin_sticky_toggle_btn)

	var body_pad := MarginContainer.new()
	body_pad.add_theme_constant_override("margin_left", 14)
	body_pad.add_theme_constant_override("margin_right", 14)
	body_pad.add_theme_constant_override("margin_top", 10)
	body_pad.add_theme_constant_override("margin_bottom", 12)
	outer_v.add_child(body_pad)

	_martin_sticky_body = VBoxContainer.new()
	_martin_sticky_body.name = "MartinStickyBody"
	_martin_sticky_body.custom_minimum_size = Vector2(280.0, 0.0)
	_martin_sticky_body.add_theme_constant_override("separation", 8)
	body_pad.add_child(_martin_sticky_body)
	_refresh_martin_sticky_notes()


func _refresh_martin_sticky_notes() -> void:
	if _martin_sticky_panel == null or _martin_sticky_body == null or session == null:
		return
	for ch in _martin_sticky_body.get_children():
		_martin_sticky_body.remove_child(ch)
		ch.queue_free()
	var notes: Array = session.get_martin_sticky_notes()
	_martin_sticky_panel.visible = not notes.is_empty()
	if notes.is_empty():
		return
	var q_idx: int = session.get_state().quarter_index
	var note_font: Font = ThemeScript.get_serif_font()
	var text_w: float = 280.0
	for i in range(notes.size()):
		var n_txt: String = "・" + str(notes[i])
		var est_h: float = ceil(note_font.get_multiline_string_size(n_txt, HORIZONTAL_ALIGNMENT_LEFT, text_w - 8.0, ThemeScript.FONT_META).y) + 8.0
		var r_lbl := RichTextLabel.new()
		r_lbl.name = "narrative_martin_sticky_%d" % i
		r_lbl.bbcode_enabled = true
		r_lbl.fit_content = true
		r_lbl.scroll_active = false
		r_lbl.custom_minimum_size = Vector2(text_w, max(24.0, est_h))
		r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_lbl.meta_underlined = false
		r_lbl.add_theme_font_override("normal_font", note_font)
		r_lbl.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_META)
		r_lbl.add_theme_color_override("default_color", ThemeScript.INK_PRIMARY)
		r_lbl.text = "・" + CharPopupScript.format_bbcode_with_names(str(notes[i]), q_idx, false)
		r_lbl.meta_clicked.connect(func(meta: Variant) -> void: open_character_card(str(meta)))
		_martin_sticky_body.add_child(r_lbl)
	_martin_sticky_body.visible = not _martin_sticky_collapsed
	_martin_sticky_panel.reset_size()
	call_deferred("_position_martin_sticky_panel")


func _toggle_martin_sticky_collapsed() -> void:
	_martin_sticky_collapsed = not _martin_sticky_collapsed
	if _martin_sticky_body != null:
		_martin_sticky_body.visible = not _martin_sticky_collapsed
	if _martin_sticky_toggle_btn != null:
		_martin_sticky_toggle_btn.text = "便利貼" if _martin_sticky_collapsed else "收合"
	if _martin_sticky_panel != null:
		_martin_sticky_panel.reset_size()
	call_deferred("_position_martin_sticky_panel")


func _position_martin_sticky_panel() -> void:
	if _martin_sticky_panel == null or _calc_sheet == null or not _martin_sticky_panel.visible:
		return
	var cs_min: Vector2 = _calc_sheet.get_combined_minimum_size()
	var cs_w: float = max(312.0, cs_min.x)
	var cs_h: float = cs_min.y
	_calc_sheet.size = Vector2(cs_w, cs_h)
	var st_min: Vector2 = _martin_sticky_panel.get_combined_minimum_size()
	var st_w: float = max(312.0, st_min.x)
	var st_h: float = st_min.y
	_martin_sticky_panel.size = Vector2(st_w, st_h)
	var target_x: float = 1580.0
	var target_y: float = 96.0 + cs_h + 14.0
	if _calc_sheet.position.x > 1200.0:
		target_x = _calc_sheet.position.x
		target_y = _calc_sheet.position.y + cs_h + 14.0
	target_y = clamp(target_y, 96.0, max(96.0, 920.0 - st_h))
	_martin_sticky_panel.position = Vector2(target_x, target_y)


func _toggle_calc_sheet_collapsed() -> void:
	_calc_sheet_collapsed = not _calc_sheet_collapsed
	if _calc_sheet_body != null:
		_calc_sheet_body.visible = not _calc_sheet_collapsed
	if _calc_sheet_toggle_btn != null:
		_calc_sheet_toggle_btn.text = "速算單" if _calc_sheet_collapsed else "收合"
	if _calc_sheet != null:
		_calc_sheet.reset_size()
		_clamp_calc_sheet()
	call_deferred("_position_martin_sticky_panel")


func _clamp_calc_sheet() -> void:
	if _calc_sheet == null:
		return
	var max_x: float = max(8.0, float(ThemeScript.VIEWPORT_WIDTH) - _calc_sheet.size.x - 8.0)
	var max_y: float = max(86.0, float(ThemeScript.VIEWPORT_HEIGHT) - _calc_sheet.size.y - 8.0)
	_calc_sheet.position.x = clamp(_calc_sheet.position.x, 8.0, max_x)
	_calc_sheet.position.y = clamp(_calc_sheet.position.y, 86.0, max_y)
	call_deferred("_position_martin_sticky_panel")


func _on_calc_sheet_header_gui_input(event: InputEvent) -> void:
	if _calc_sheet == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_calc_sheet_dragging = true
				_calc_sheet_drag_offset = mb.global_position - _calc_sheet.global_position
				_calc_sheet.move_to_front()
			else:
				_calc_sheet_dragging = false
				_clamp_calc_sheet()
	elif event is InputEventMouseMotion and _calc_sheet_dragging:
		var mm := event as InputEventMouseMotion
		_calc_sheet.global_position = mm.global_position - _calc_sheet_drag_offset
		_clamp_calc_sheet()


func _build_stamp_popover() -> void:
	_stamp_popover = PanelContainer.new()
	_stamp_popover.name = "StampAmountPopover"
	_stamp_popover.visible = false
	_stamp_popover.z_index = 45
	_stamp_popover.position = Vector2(690, 720)
	_stamp_popover.custom_minimum_size = Vector2(540, 0)
	_stamp_popover.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.BRASS_PRIMARY, 3, 20, 16))
	_dossier_overlay.add_child(_stamp_popover)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_stamp_popover.add_child(vbox)

	_popover_title = Label.new()
	_popover_title.text = "核定金額"
	ThemeScript.apply_label_style(_popover_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	vbox.add_child(_popover_title)

	var slider_row := HBoxContainer.new()
	slider_row.add_theme_constant_override("separation", 12)
	vbox.add_child(slider_row)

	_popover_slider = HSlider.new()
	_popover_slider.min_value = 0.0
	_popover_slider.max_value = 40.0
	_popover_slider.step = 1.0
	_popover_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_slider_style(_popover_slider, ThemeScript.STAMP_REDUCE)
	_popover_slider.value_changed.connect(func(v: float) -> void:
		_popover_val_lbl.text = "%.0f 億" % v
	)
	slider_row.add_child(_popover_slider)

	_popover_val_lbl = Label.new()
	_popover_val_lbl.text = "0 億"
	_popover_val_lbl.custom_minimum_size = Vector2(72, 0)
	_popover_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_popover_val_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	slider_row.add_child(_popover_val_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)

	_popover_preset_btn = Button.new()
	_popover_preset_btn.text = "依實證核減"
	ThemeScript.apply_button_style(_popover_preset_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.STAMP_REDUCE, ThemeScript.STAMP_REDUCE, ThemeScript.FONT_META, 1, 12, 6)
	_popover_preset_btn.pressed.connect(_on_popover_preset_pressed)
	btn_row.add_child(_popover_preset_btn)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.add_child(sp)

	var cancel_btn := Button.new()
	cancel_btn.text = "取消"
	ThemeScript.apply_button_style(cancel_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	cancel_btn.pressed.connect(func() -> void: _stamp_popover.visible = false)
	btn_row.add_child(cancel_btn)

	var confirm_btn := Button.new()
	confirm_btn.name = "ConfirmStampAmountBtn"
	confirm_btn.text = "落章確認"
	ThemeScript.apply_button_style(confirm_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 2, 16, 6)
	confirm_btn.pressed.connect(_on_popover_confirm_pressed)
	btn_row.add_child(confirm_btn)


func _build_archive_cabinet_overlay() -> void:
	_archive_overlay = ColorRect.new()
	_archive_overlay.name = "ArchiveCabinetOverlay"
	_archive_overlay.color = ThemeScript.OVERLAY_SCRIM
	_archive_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_archive_overlay.visible = false
	_focus_layer.add_child(_archive_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_archive_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		28,
		24
	)
	frame[0].custom_minimum_size = Vector2(1140, 580)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	frame[1].add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	var title := Label.new()
	title.text = "檔案櫃・分部門底冊"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_ON_DARK)
	top_row.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "關閉"
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	close_btn.pressed.connect(close_focus)
	top_row.add_child(close_btn)

	var narrative_archive_subtitle := Label.new()
	narrative_archive_subtitle.name = "narrative_archive_subtitle"
	narrative_archive_subtitle.text = "預設列出全部可查底冊；左側抽屜可依部門篩選，抽出即可比對"
	ThemeScript.apply_label_style(narrative_archive_subtitle, ThemeScript.FONT_BODY_MIN, ThemeScript.BRASS_HOVER)
	vbox.add_child(narrative_archive_subtitle)

	var split := HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	vbox.add_child(split)

	_archive_drawer_box = VBoxContainer.new()
	_archive_drawer_box.name = "ArchiveDrawerBox"
	_archive_drawer_box.custom_minimum_size = Vector2(216, 0)
	_archive_drawer_box.add_theme_constant_override("separation", 8)
	split.add_child(_archive_drawer_box)

	var list_panel := PanelContainer.new()
	list_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.CARBON_LIGHT, ThemeScript.INK_SECONDARY, 2, 18, 16))
	split.add_child(list_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.add_child(scroll)

	_archive_list_box = VBoxContainer.new()
	_archive_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_archive_list_box.add_theme_constant_override("separation", 12)
	scroll.add_child(_archive_list_box)
	_refresh_archive_drawer()


func _build_prosecute_receipt_overlay() -> void:
	_prosecute_receipt_overlay = ColorRect.new()
	_prosecute_receipt_overlay.name = "ProsecuteReceiptOverlay"
	_prosecute_receipt_overlay.color = ThemeScript.OVERLAY_SCRIM
	_prosecute_receipt_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prosecute_receipt_overlay.visible = false
	_prosecute_receipt_overlay.z_index = 70
	add_child(_prosecute_receipt_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prosecute_receipt_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		32,
		24
	)
	frame[0].custom_minimum_size = Vector2(760, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	_prosecute_receipt_stamp_bar = PanelContainer.new()
	_prosecute_receipt_stamp_bar.name = "ProsecuteReceiptStampBar"
	_prosecute_receipt_stamp_bar.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#1F3B5C"), ThemeScript.BRASS_PRIMARY, 2, 18, 10))
	vbox.add_child(_prosecute_receipt_stamp_bar)

	_receipt_prosecute_title_lbl = Label.new()
	_receipt_prosecute_title_lbl.name = "receipt_prosecute_title"
	_receipt_prosecute_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_receipt_prosecute_title_lbl, ThemeScript.FONT_HEADER, ThemeScript.INK_ON_DARK, false, true)
	_prosecute_receipt_stamp_bar.add_child(_receipt_prosecute_title_lbl)

	var conseq_panel := PanelContainer.new()
	conseq_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#E5D8BE"), ThemeScript.BRASS_SHADOW, 2, 18, 12))
	vbox.add_child(conseq_panel)

	var conseq_v := VBoxContainer.new()
	conseq_v.add_theme_constant_override("separation", 6)
	conseq_panel.add_child(conseq_v)

	var conseq_hdr := Label.new()
	conseq_hdr.text = "本案即時後果"
	ThemeScript.apply_label_style(conseq_hdr, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY, false, true)
	conseq_v.add_child(conseq_hdr)

	_receipt_prosecute_conseq_lbl = Label.new()
	_receipt_prosecute_conseq_lbl.name = "receipt_prosecute_consequence"
	_receipt_prosecute_conseq_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_receipt_prosecute_conseq_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY, false, true)
	conseq_v.add_child(_receipt_prosecute_conseq_lbl)

	var body_rule := ColorRect.new()
	body_rule.color = ThemeScript.PAPER_BORDER
	body_rule.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(body_rule)

	_receipt_prosecute_body_lbl = Label.new()
	_receipt_prosecute_body_lbl.name = "receipt_prosecute_body"
	_receipt_prosecute_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_receipt_prosecute_body_lbl.add_theme_constant_override("line_spacing", 6)
	ThemeScript.apply_label_style(_receipt_prosecute_body_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	vbox.add_child(_receipt_prosecute_body_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	_prosecute_receipt_close_btn = Button.new()
	_prosecute_receipt_close_btn.name = "CloseProsecuteReceiptBtn"
	_prosecute_receipt_close_btn.text = "收執歸檔"
	_prosecute_receipt_close_btn.custom_minimum_size = Vector2(180, 48)
	ThemeScript.apply_button_style(_prosecute_receipt_close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 18, 8)
	_prosecute_receipt_close_btn.pressed.connect(func() -> void: _prosecute_receipt_overlay.visible = false)
	btn_row.add_child(_prosecute_receipt_close_btn)


func _show_prosecute_receipt(_doc_id: String, outcome: String, note_text: String) -> void:
	if _prosecute_receipt_overlay == null:
		return
	var bar_color := Color("#1F3B5C")
	var title_txt := "帝國審計院調卷複核回執"
	var conseq_txt := "本案暫緩撥付，審計院收卷留底。"
	match outcome:
		"UNPROVEN":
			bar_color = ThemeScript.STAMP_REJECT
			title_txt = "帝國審計院退件警誡單"
			conseq_txt = "本案停撥。未附紅筆比對憑證，移送不予受理，本庭依規記失職一次。"
		"BASELINE_DISPUTE":
			bar_color = Color("#9C6D1F")
			title_txt = "帝國審計院調卷複核回執"
			conseq_txt = "本案暫緩撥付。呈報單位已就核價口徑遞交異議，本庭暫列調卷複核，尚未正式立案。"
		"BASELINE_NO_OVERCHARGE":
			bar_color = Color("#9C6D1F")
			title_txt = "帝國審計院退回補證覆函"
			conseq_txt = "退回原呈報單位按原額辦理。單價與官定基準相符，請補具他項違規憑證後再行移送。"
		"KICKBACK_EXPOSED":
			bar_color = Color("#1F3B5C")
			title_txt = "帝國審計院正式立案查辦通報"
			conseq_txt = "本案停撥，本庭已正式立案查辦並查封追繳罰沒款 1.5 億馬克入庫。呈報單位已遞交書面強烈異議，併案歸檔。"
		"SEAL_EXEMPTION_BLOCKED":
			bar_color = ThemeScript.PEN_GREY_INK
			title_txt = "特別治安機密免附退回單"
			conseq_txt = "本案暫緩撥付。單據已蓋特別治安機密免附令，本庭依法無權調閱用工底冊，原卷退回。"
	_prosecute_receipt_stamp_bar.add_theme_stylebox_override("panel", ThemeScript.make_box(bar_color, ThemeScript.BRASS_PRIMARY, 2, 18, 10))
	_receipt_prosecute_title_lbl.text = title_txt
	_receipt_prosecute_conseq_lbl.text = conseq_txt
	_receipt_prosecute_body_lbl.text = note_text
	_prosecute_receipt_overlay.visible = true


func _build_phone_overlay() -> void:
	_phone_overlay = ColorRect.new()
	_phone_overlay.name = "PhoneOverlay"
	_phone_overlay.color = ThemeScript.OVERLAY_SCRIM
	_phone_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_overlay.visible = false
	_focus_layer.add_child(_phone_overlay)

	var phone_margin := MarginContainer.new()
	phone_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	phone_margin.add_theme_constant_override("margin_top", 24)
	phone_margin.add_theme_constant_override("margin_bottom", 148)
	_phone_overlay.add_child(phone_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	phone_margin.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		28,
		20
	)
	frame[0].custom_minimum_size = Vector2(1420, 640)
	center.add_child(frame[0])

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	frame[1].add_child(root_vbox)

	var top_row := HBoxContainer.new()
	root_vbox.add_child(top_row)

	var header := Label.new()
	header.text = "直通分機"
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(header, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	top_row.add_child(header)

	var hangup_btn := Button.new()
	hangup_btn.name = "HangupPhoneBtn"
	hangup_btn.text = "掛斷"
	ThemeScript.apply_button_style(hangup_btn, ThemeScript.STAMP_REJECT, ThemeScript.STAMP_REJECT.lightened(0.1), ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 18, 6)
	hangup_btn.pressed.connect(close_focus)
	top_row.add_child(hangup_btn)

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 20)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(split)

	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(240, 0)
	left_col.add_theme_constant_override("separation", 10)
	split.add_child(left_col)

	_phone_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-01", "berg")
	_phone_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left_col.add_child(_phone_portrait)

	_dialogue_speaker_lbl = Label.new()
	_dialogue_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_dialogue_speaker_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	left_col.add_child(_dialogue_speaker_lbl)

	_dialogue_role_lbl = Label.new()
	_dialogue_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_dialogue_role_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	left_col.add_child(_dialogue_role_lbl)

	var ext_col := VBoxContainer.new()
	ext_col.alignment = BoxContainer.ALIGNMENT_CENTER
	ext_col.add_theme_constant_override("separation", 8)
	left_col.add_child(ext_col)

	var ext_specs: Array[Array] = [
		["101", "101 貝爾格"],
		["102", "102 馬丁"],
		["103", "103 迪特里希"],
	]
	for spec in ext_specs:
		var ext_id: String = str(spec[0])
		var ext_label: String = str(spec[1])
		var e_btn := Button.new()
		e_btn.name = "ExtBtn_" + ext_id
		e_btn.text = ext_label
		e_btn.custom_minimum_size = Vector2(216, 42)
		e_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		ThemeScript.apply_button_style(e_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 1, 14, 6)
		e_btn.pressed.connect(func() -> void:
			_phone_selected_ext = ext_id
			_refresh_phone_view()
		)
		ext_col.add_child(e_btn)

	var mid_col := VBoxContainer.new()
	mid_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_col.add_theme_constant_override("separation", 10)
	split.add_child(mid_col)

	var transcript_panel := PanelContainer.new()
	transcript_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 20, 16))
	mid_col.add_child(transcript_panel)

	var msg_scroll := ScrollContainer.new()
	msg_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript_panel.add_child(msg_scroll)

	_dialogue_history_box = VBoxContainer.new()
	_dialogue_history_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dialogue_history_box.add_theme_constant_override("separation", 12)
	msg_scroll.add_child(_dialogue_history_box)

	_dialogue_choices_box = VBoxContainer.new()
	_dialogue_choices_box.add_theme_constant_override("separation", 8)
	mid_col.add_child(_dialogue_choices_box)

	_phone_receipt_panel = PanelContainer.new()
	_phone_receipt_panel.name = "PhoneReceiptBar"
	_phone_receipt_panel.visible = false
	_phone_receipt_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.STAMP_APPROVE, 2, 16, 10))
	mid_col.add_child(_phone_receipt_panel)

	_receipt_phone_lbl = Label.new()
	_receipt_phone_lbl.name = "receipt_phone_lbl"
	_receipt_phone_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_receipt_phone_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE)
	_phone_receipt_panel.add_child(_receipt_phone_lbl)

	var card_col := VBoxContainer.new()
	card_col.custom_minimum_size = Vector2(340, 0)
	card_col.add_theme_constant_override("separation", 10)
	split.add_child(card_col)

	var card_panel := PanelContainer.new()
	card_panel.name = "ContactCardPanel"
	card_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.CARBON_LIGHT, ThemeScript.INK_SECONDARY, 2, 16, 14))
	card_col.add_child(card_panel)

	var card_v := VBoxContainer.new()
	card_v.add_theme_constant_override("separation", 8)
	card_panel.add_child(card_v)

	var card_title := Label.new()
	card_title.text = "人事聯絡卡"
	ThemeScript.apply_label_style(card_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	card_v.add_child(card_title)

	var card_rule := ColorRect.new()
	card_rule.color = ThemeScript.INK_SECONDARY
	card_rule.custom_minimum_size = Vector2(0, 1)
	card_v.add_child(card_rule)

	_narrative_contact_card_lbl = Label.new()
	_narrative_contact_card_lbl.name = "narrative_contact_card_body"
	_narrative_contact_card_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_contact_card_lbl.add_theme_constant_override("line_spacing", 6)
	ThemeScript.apply_label_style(_narrative_contact_card_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	card_v.add_child(_narrative_contact_card_lbl)

	var note_rule := ColorRect.new()
	note_rule.color = ThemeScript.BRASS_SHADOW
	note_rule.custom_minimum_size = Vector2(0, 1)
	card_v.add_child(note_rule)

	var note_hdr := Label.new()
	note_hdr.text = "行政批註"
	ThemeScript.apply_label_style(note_hdr, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE)
	card_v.add_child(note_hdr)

	_narrative_contact_note_lbl = Label.new()
	_narrative_contact_note_lbl.name = "narrative_contact_note"
	_narrative_contact_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_contact_note_lbl.add_theme_constant_override("line_spacing", 5)
	ThemeScript.apply_label_style(_narrative_contact_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
	card_v.add_child(_narrative_contact_note_lbl)

	var memo_panel := PanelContainer.new()
	memo_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	memo_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_SHADOW, 1, 14, 12))
	card_col.add_child(memo_panel)

	var memo_v := VBoxContainer.new()
	memo_v.add_theme_constant_override("separation", 6)
	memo_panel.add_child(memo_v)

	var memo_hdr := Label.new()
	memo_hdr.text = "通話備忘條"
	ThemeScript.apply_label_style(memo_hdr, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	memo_v.add_child(memo_hdr)

	var memo_scroll := ScrollContainer.new()
	memo_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	memo_v.add_child(memo_scroll)

	_phone_memo_box = VBoxContainer.new()
	_phone_memo_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_phone_memo_box.add_theme_constant_override("separation", 6)
	memo_scroll.add_child(_phone_memo_box)

	_refresh_phone_view()


func _build_incoming_call_overlay() -> void:
	_incoming_call_overlay = ColorRect.new()
	_incoming_call_overlay.name = "IncomingCallOverlay"
	_incoming_call_overlay.color = ThemeScript.OVERLAY_SCRIM
	_incoming_call_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_incoming_call_overlay.visible = false
	_focus_layer.add_child(_incoming_call_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_incoming_call_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.RED_PENCIL_LINE,
		8,
		30,
		22
	)
	frame[0].custom_minimum_size = Vector2(1060.0, 480.0)
	center.add_child(frame[0])

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 14)
	frame[1].add_child(root_v)

	var banner_panel := PanelContainer.new()
	banner_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#6B1F1C"), ThemeScript.BRASS_HOVER, 2, 16, 8))
	root_v.add_child(banner_panel)

	var banner_row := HBoxContainer.new()
	banner_row.add_theme_constant_override("separation", 12)
	banner_panel.add_child(banner_row)

	_narrative_incoming_banner_lbl = Label.new()
	_narrative_incoming_banner_lbl.name = "narrative_incoming_banner_lbl"
	_narrative_incoming_banner_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(_narrative_incoming_banner_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK, false, true)
	banner_row.add_child(_narrative_incoming_banner_lbl)

	var defer_btn := Button.new()
	defer_btn.name = "DeferIncomingCallBtn"
	defer_btn.text = "先擱著"
	ThemeScript.apply_button_style(
		defer_btn,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BRASS_PRIMARY,
		ThemeScript.INK_ON_DARK,
		ThemeScript.FONT_META,
		2,
		14,
		6
	)
	defer_btn.pressed.connect(_on_incoming_dismiss_pressed)
	banner_row.add_child(defer_btn)

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 24)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(split)

	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(220.0, 0.0)
	left_col.add_theme_constant_override("separation", 8)
	split.add_child(left_col)

	_incoming_call_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-LINDNER", "lindner", Vector2(200.0, 236.0), false)
	_incoming_call_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left_col.add_child(_incoming_call_portrait)

	_incoming_speaker_lbl = Label.new()
	_incoming_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_incoming_speaker_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY, false, true)
	left_col.add_child(_incoming_speaker_lbl)

	_incoming_role_lbl = Label.new()
	_incoming_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_incoming_role_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	left_col.add_child(_incoming_role_lbl)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 12)
	split.add_child(right_col)

	var transcript_panel := PanelContainer.new()
	transcript_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 20, 16))
	right_col.add_child(transcript_panel)

	var msg_scroll := ScrollContainer.new()
	msg_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript_panel.add_child(msg_scroll)

	_incoming_dialogue_box = VBoxContainer.new()
	_incoming_dialogue_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_incoming_dialogue_box.add_theme_constant_override("separation", 10)
	msg_scroll.add_child(_incoming_dialogue_box)

	_incoming_choices_box = VBoxContainer.new()
	_incoming_choices_box.add_theme_constant_override("separation", 8)
	right_col.add_child(_incoming_choices_box)


func _refresh_incoming_call_indicators() -> void:
	if session == null:
		return
	var active: Dictionary = session.get_active_incoming_call()
	var is_ring: bool = not active.is_empty()
	var banner_txt: String = str(active.get("banner_label", ""))
	var speaker_txt: String = str(active.get("speaker_name", ""))
	if _phone_prop != null:
		_phone_prop.set_ringing(is_ring, banner_txt)
	if _incoming_desk_banner != null:
		_incoming_desk_banner.visible = is_ring
		_incoming_desk_banner.text = banner_txt
	if _choice_incoming_call_btn != null:
		_choice_incoming_call_btn.visible = is_ring
		if is_ring:
			_choice_incoming_call_btn.text = "來電中・%s（點擊接聽）" % speaker_txt


func open_incoming_call() -> void:
	if session == null:
		return
	var active: Dictionary = session.get_active_incoming_call()
	if active.is_empty():
		open_phone_dialogue()
		return
	_incoming_call_answered = false
	var speaker_name: String = str(active.get("speaker_name", ""))
	var art_id: String = str(active.get("portrait_art_id", "PORTRAIT-LINDNER"))
	var variant: String = "lindner"
	if speaker_name.contains("溫克勒"):
		variant = "winkler"
	_incoming_call_portrait.set_portrait(art_id, variant)
	_narrative_incoming_banner_lbl.text = str(active.get("banner_label", ""))
	_incoming_speaker_lbl.text = speaker_name
	_incoming_role_lbl.text = str(active.get("role_title", ""))

	for ch in _incoming_dialogue_box.get_children():
		ch.queue_free()
	for ch in _incoming_choices_box.get_children():
		ch.queue_free()

	_append_rich_dialogue_line(_incoming_dialogue_box, "", str(active.get("opening", "")), ThemeScript.INK_PRIMARY)

	for raw_c in active.get("choices", []):
		if not (raw_c is Dictionary):
			continue
		var c: Dictionary = raw_c as Dictionary
		var cid: String = str(c.get("choice_id", ""))
		var clbl: String = str(c.get("label", ""))
		var btn := Button.new()
		btn.name = "IncomingChoiceBtn_" + cid
		btn.text = clbl
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_button_style(btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 2, 14, 10, ThemeScript.BRASS_PRIMARY)
		btn.pressed.connect(func() -> void: _on_incoming_choice_pressed(cid, clbl, speaker_name))
		_incoming_choices_box.add_child(btn)

	_show_focus_view(_incoming_call_overlay)


func _on_incoming_choice_pressed(choice_id: String, chosen_label: String, speaker_name: String) -> void:
	if _incoming_call_answered:
		return
	var res: Dictionary = session.resolve_incoming_call(choice_id)
	if not bool(res.get("ok", false)):
		return
	_incoming_call_answered = true
	_append_rich_dialogue_line(_incoming_dialogue_box, "韋伯", chosen_label, ThemeScript.STAMP_REDUCE)
	_append_rich_dialogue_line(_incoming_dialogue_box, "", str(res.get("reply_followup", "")), ThemeScript.INK_PRIMARY)
	for ch in _incoming_choices_box.get_children():
		ch.queue_free()
	var hang_btn := Button.new()
	hang_btn.name = "IncomingHangupBtn"
	hang_btn.text = "掛斷"
	hang_btn.custom_minimum_size = Vector2(180.0, 46.0)
	ThemeScript.apply_button_style(hang_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 16, 8)
	hang_btn.pressed.connect(func() -> void:
		if not _open_cards.is_empty():
			_show_focus_view(_dossier_overlay)
			_update_stamp_dock_visibility()
		else:
			close_focus()
		_sync_all_visuals()
	)
	_incoming_choices_box.add_child(hang_btn)
	_refresh_incoming_call_indicators()
	_sync_all_visuals()


func _on_incoming_dismiss_pressed() -> void:
	if not _incoming_call_answered:
		session.dismiss_incoming_call()
	_refresh_incoming_call_indicators()
	if not _open_cards.is_empty():
		_show_focus_view(_dossier_overlay)
		_update_stamp_dock_visibility()
	else:
		close_focus()
	_sync_all_visuals()


func _append_rich_dialogue_line(parent_box: VBoxContainer, speaker: String, body: String, col: Color) -> void:
	if body.is_empty():
		return
	var holder := MarginContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var full_txt: String = ("%s：%s" % [speaker, body]) if not speaker.is_empty() else body
	var dialogue_lbl := Label.new()
	dialogue_lbl.text = full_txt
	dialogue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(dialogue_lbl, ThemeScript.FONT_BODY, Color(col.r, col.g, col.b, 0.0))
	holder.add_child(dialogue_lbl)

	var r_lbl := RichTextLabel.new()
	r_lbl.bbcode_enabled = true
	r_lbl.fit_content = true
	r_lbl.scroll_active = false
	r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_lbl.meta_underlined = false
	r_lbl.add_theme_font_override("normal_font", ThemeScript.get_serif_font())
	r_lbl.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_BODY)
	r_lbl.add_theme_color_override("default_color", col)
	var q_idx: int = session.get_state().quarter_index if session != null else 1
	var linked_body: String = CharPopupScript.format_bbcode_with_names(body, q_idx, false)
	r_lbl.text = ("%s：%s" % [speaker, linked_body]) if not speaker.is_empty() else linked_body
	r_lbl.meta_clicked.connect(func(meta: Variant) -> void: open_character_card(str(meta)))
	holder.add_child(r_lbl)
	parent_box.add_child(holder)


func _build_map_zoom_overlay() -> void:
	_map_overlay = ColorRect.new()
	_map_overlay.name = "MapZoomOverlay"
	_map_overlay.color = ThemeScript.OVERLAY_SCRIM
	_map_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_overlay.visible = false
	_focus_layer.add_child(_map_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_overlay.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	center.add_child(vbox)

	vbox.add_child(PropsScript.EuropeMapProp.new(true))

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var close_btn := Button.new()
	close_btn.text = "收起地圖"
	close_btn.custom_minimum_size = Vector2(180, 46)
	ThemeScript.apply_button_style(close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 16, 8)
	close_btn.pressed.connect(close_focus)
	btn_row.add_child(close_btn)


func _build_end_of_day_overlay() -> void:
	_end_of_day_overlay = ColorRect.new()
	_end_of_day_overlay.name = "EndOfDayOverlay"
	_end_of_day_overlay.color = ThemeScript.OVERLAY_SCRIM
	_end_of_day_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_of_day_overlay.visible = false
	_focus_layer.add_child(_end_of_day_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_of_day_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(680, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "晚間收工與封帳"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	var stop_btn := Button.new()
	stop_btn.name = "StopAt1800Btn"
	stop_btn.text = "準時封帳"
	stop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stop_btn.custom_minimum_size = Vector2(0, 54)
	ThemeScript.apply_button_style(stop_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 14, 10)
	stop_btn.pressed.connect(_on_stop_1800_pressed)
	btn_row.add_child(stop_btn)

	var ot_btn := Button.new()
	ot_btn.name = "OvertimeBtn"
	ot_btn.text = "繼續加班"
	ot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ot_btn.custom_minimum_size = Vector2(0, 54)
	ThemeScript.apply_button_style(ot_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.STAMP_REJECT, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 14, 10)
	ot_btn.pressed.connect(_on_overtime_pressed)
	btn_row.add_child(ot_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "返回"
	ThemeScript.apply_button_style(cancel_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	cancel_btn.pressed.connect(close_focus)
	vbox.add_child(cancel_btn)


func _build_notice_board_overlay() -> void:
	_notice_board_overlay = ColorRect.new()
	_notice_board_overlay.name = "NoticeBoardOverlay"
	_notice_board_overlay.color = ThemeScript.OVERLAY_SCRIM
	_notice_board_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_notice_board_overlay.visible = false
	_focus_layer.add_child(_notice_board_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_notice_board_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		Color("#6E543B"),
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		10,
		28,
		24
	)
	frame[0].custom_minimum_size = Vector2(1180, 660)
	center.add_child(frame[0])

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 14)
	frame[1].add_child(root_v)

	var top_row := HBoxContainer.new()
	root_v.add_child(top_row)

	var title := Label.new()
	title.text = "總署內部通告欄"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_ON_DARK)
	top_row.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "關閉"
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	close_btn.pressed.connect(close_focus)
	top_row.add_child(close_btn)

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 18)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(split)

	_notice_list_box = VBoxContainer.new()
	_notice_list_box.custom_minimum_size = Vector2(360, 0)
	_notice_list_box.add_theme_constant_override("separation", 10)
	split.add_child(_notice_list_box)

	var read_panel := PanelContainer.new()
	read_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	read_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, 2, 26, 22))
	split.add_child(read_panel)

	_narrative_notice_body = Label.new()
	_narrative_notice_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_notice_body.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(_narrative_notice_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	read_panel.add_child(_narrative_notice_body)


func _build_family_photo_overlay() -> void:
	_family_photo_overlay = ColorRect.new()
	_family_photo_overlay.name = "FamilyPhotoOverlay"
	_family_photo_overlay.color = ThemeScript.OVERLAY_SCRIM
	_family_photo_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_family_photo_overlay.visible = false
	_focus_layer.add_child(_family_photo_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_family_photo_overlay.add_child(center)

	var outer_v := VBoxContainer.new()
	outer_v.add_theme_constant_override("separation", 14)
	outer_v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(outer_v)

	_photo_card_frame = PanelContainer.new()
	_photo_card_frame.custom_minimum_size = Vector2(720, 480)
	_photo_card_frame.pivot_offset = Vector2(360, 240)
	_photo_card_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, Color("#B4B6B2"), 4, 24, 22))
	outer_v.add_child(_photo_card_frame)

	_photo_front_box = CenterContainer.new()
	_photo_front_box.add_child(PropsScript.FamilyPhotoLargeCanvas.new())
	_photo_card_frame.add_child(_photo_front_box)

	_photo_back_box = PanelContainer.new()
	_photo_back_box.visible = false
	_photo_back_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_BORDER, 2, 26, 22))
	_photo_card_frame.add_child(_photo_back_box)

	var back_v := VBoxContainer.new()
	back_v.add_theme_constant_override("separation", 12)
	_photo_back_box.add_child(back_v)

	var back_hdr := Label.new()
	back_hdr.text = "家庭配給存根與短箋"
	ThemeScript.apply_label_style(back_hdr, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	back_v.add_child(back_hdr)

	var back_rule := ColorRect.new()
	back_rule.color = ThemeScript.INK_SECONDARY
	back_rule.custom_minimum_size = Vector2(0, 1)
	back_v.add_child(back_rule)

	_ledger_ration_stub = Label.new()
	ThemeScript.apply_label_style(_ledger_ration_stub, ThemeScript.FONT_MONO, ThemeScript.INK_SECONDARY)
	back_v.add_child(_ledger_ration_stub)

	_story_clara_letter = Label.new()
	_story_clara_letter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_clara_letter.add_theme_constant_override("line_spacing", 9)
	ThemeScript.apply_label_style(_story_clara_letter, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	back_v.add_child(_story_clara_letter)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	outer_v.add_child(btn_row)

	_photo_flip_btn = Button.new()
	_photo_flip_btn.name = "FlipFamilyPhotoBtn"
	_photo_flip_btn.text = "翻看背面"
	_photo_flip_btn.custom_minimum_size = Vector2(180, 46)
	ThemeScript.apply_button_style(_photo_flip_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 16, 8)
	_photo_flip_btn.pressed.connect(toggle_family_photo_flip)
	btn_row.add_child(_photo_flip_btn)

	var close_btn := Button.new()
	close_btn.text = "放回桌角"
	close_btn.custom_minimum_size = Vector2(160, 46)
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 16, 8)
	close_btn.pressed.connect(close_focus)
	btn_row.add_child(close_btn)


func _build_desk_drawer_overlay() -> void:
	_desk_drawer_overlay = ColorRect.new()
	_desk_drawer_overlay.name = "DeskDrawerOverlay"
	_desk_drawer_overlay.color = ThemeScript.OVERLAY_SCRIM
	_desk_drawer_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_desk_drawer_overlay.visible = false
	_focus_layer.add_child(_desk_drawer_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_desk_drawer_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		10,
		28,
		24
	)
	frame[0].custom_minimum_size = Vector2(1060, 600)
	center.add_child(frame[0])

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 14)
	frame[1].add_child(root_v)

	var top_row := HBoxContainer.new()
	root_v.add_child(top_row)

	var title := Label.new()
	title.text = "桌下木抽屜"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_ON_DARK)
	top_row.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "推回抽屜"
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	close_btn.pressed.connect(close_focus)
	top_row.add_child(close_btn)

	_drawer_grid = GridContainer.new()
	_drawer_grid.columns = 3
	_drawer_grid.add_theme_constant_override("h_separation", 14)
	_drawer_grid.add_theme_constant_override("v_separation", 14)
	root_v.add_child(_drawer_grid)

	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, 2, 22, 16))
	root_v.add_child(detail_panel)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	detail_panel.add_child(dv)

	_narrative_drawer_title = Label.new()
	ThemeScript.apply_label_style(_narrative_drawer_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	dv.add_child(_narrative_drawer_title)

	_narrative_drawer_detail = Label.new()
	_narrative_drawer_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_drawer_detail.add_theme_constant_override("line_spacing", 6)
	ThemeScript.apply_label_style(_narrative_drawer_detail, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	dv.add_child(_narrative_drawer_detail)

	var drawer_btn_row := HBoxContainer.new()
	drawer_btn_row.alignment = BoxContainer.ALIGNMENT_END
	drawer_btn_row.add_theme_constant_override("separation", 12)
	dv.add_child(drawer_btn_row)

	_drawer_burn_btn = Button.new()
	_drawer_burn_btn.name = "BurnDrawerItemBtn"
	_drawer_burn_btn.text = "焚入菸灰缸"
	_drawer_burn_btn.visible = false
	_drawer_burn_btn.custom_minimum_size = Vector2(160, 44)
	ThemeScript.apply_button_style(_drawer_burn_btn, Color("#3A1D1B"), Color("#542825"), ThemeScript.STAMP_REJECT, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 14, 6)
	_drawer_burn_btn.pressed.connect(_on_burn_drawer_item)
	drawer_btn_row.add_child(_drawer_burn_btn)

	_drawer_place_btn = Button.new()
	_drawer_place_btn.name = "PlaceItemOnDeskBtn"
	_drawer_place_btn.text = "攤上案頭"
	_drawer_place_btn.visible = false
	_drawer_place_btn.custom_minimum_size = Vector2(160, 44)
	ThemeScript.apply_button_style(_drawer_place_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 14, 6)
	_drawer_place_btn.pressed.connect(_on_place_drawer_item_on_desk)
	drawer_btn_row.add_child(_drawer_place_btn)
	_rebuild_drawer_grid()


func _build_desk_gift_overlay() -> void:
	_desk_gift_overlay = ColorRect.new()
	_desk_gift_overlay.name = "DeskGiftOverlay"
	_desk_gift_overlay.color = ThemeScript.OVERLAY_SCRIM
	_desk_gift_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_desk_gift_overlay.visible = false
	_focus_layer.add_child(_desk_gift_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_desk_gift_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(760, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	_desk_gift_title_lbl = Label.new()
	ThemeScript.apply_label_style(_desk_gift_title_lbl, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(_desk_gift_title_lbl)

	var rule := ColorRect.new()
	rule.color = ThemeScript.BRASS_SHADOW
	rule.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(rule)

	_desk_gift_detail_lbl = Label.new()
	_desk_gift_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desk_gift_detail_lbl.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(_desk_gift_detail_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(_desk_gift_detail_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	var stash_btn := Button.new()
	stash_btn.name = "StashGiftToDrawerBtn"
	stash_btn.text = "收進抽屜"
	stash_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stash_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(stash_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
	stash_btn.pressed.connect(func() -> void:
		var res: Dictionary = session.take_desk_gift_to_drawer("LINDNER_CIGAR_BOX")
		if bool(res.get("ok", false)):
			_rebuild_drawer_grid()
			_show_toast("已收進桌下抽屜")
		close_focus()
	)
	btn_row.add_child(stash_btn)

	var leave_btn := Button.new()
	leave_btn.name = "LeaveGiftOnDeskBtn"
	leave_btn.text = "留在桌面"
	leave_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leave_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(leave_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY, 2, 16, 8)
	leave_btn.pressed.connect(close_focus)
	btn_row.add_child(leave_btn)


func _on_place_drawer_item_on_desk() -> void:
	var item: Dictionary = session.get_drawer_item_meta(_selected_drawer_item_id)
	if item.is_empty() or not bool(item.get("can_place_on_desk", false)):
		return
	var item_id: String = str(item.get("item_id", ""))
	if item_id.is_empty():
		return
	if session.get_state().phase != SimConst.PHASE_DESK_REVIEW:
		_show_toast("尚未進入案頭審批")
		return
	_show_focus_view(_dossier_overlay)
	if _open_cards.has(item_id):
		var existing: PaperCardScript = _open_cards[item_id]
		existing.visible = true
		existing.move_to_front()
		_select_doc(item_id)
	else:
		var card := PaperCardScript.new()
		var card_data: Dictionary = item.duplicate(true)
		card_data["doc_id"] = item_id
		card.setup_archive_document(card_data, session.get_state().quarter_index)
		card.position = Vector2(820.0, 60.0)
		card.doc_selected.connect(_select_doc)
		card.field_clicked.connect(_on_card_field_clicked)
		card.character_link_clicked.connect(open_character_card)
		card.moved.connect(func(_id: String) -> void: _red_pencil_overlay.sync_links())
		card.collapse_requested.connect(collapse_paper_card)
		_review_desk_area.add_child(card)
		_open_cards[item_id] = card
		card.set_red_pencil_mode(_red_pencil_active)
		_select_doc(item_id)
	_update_stamp_dock_visibility()


func open_desk_gift(gift_id: String = "LINDNER_CIGAR_BOX") -> void:
	var meta: Dictionary = session.get_desk_gift_meta(gift_id)
	_desk_gift_title_lbl.text = str(meta.get("title", "林德納雪茄木盒"))
	_desk_gift_detail_lbl.text = str(meta.get("detail", ""))
	_show_focus_view(_desk_gift_overlay)


func _on_burn_drawer_item() -> void:
	if _selected_drawer_item_id.is_empty():
		return
	var res: Dictionary = session.burn_drawer_item(_selected_drawer_item_id)
	if bool(res.get("ok", false)):
		_drawer_burn_notice = "背書函已焚為灰燼，未動用工時。"
		_selected_drawer_item_id = ""
		_rebuild_drawer_grid()


func _refresh_drawer_detail() -> void:
	if not _drawer_burn_notice.is_empty():
		_narrative_drawer_title.text = "灰燼"
		_narrative_drawer_detail.text = _drawer_burn_notice
		if _drawer_place_btn != null:
			_drawer_place_btn.visible = false
		if _drawer_burn_btn != null:
			_drawer_burn_btn.visible = false
		return
	var item: Dictionary = session.get_drawer_item_meta(_selected_drawer_item_id)
	if item.is_empty():
		var item_ids: Array = session.get_state().drawer_items
		if not item_ids.is_empty():
			_selected_drawer_item_id = str(item_ids[0])
			item = session.get_drawer_item_meta(_selected_drawer_item_id)
	if not item.is_empty():
		_narrative_drawer_title.text = "%s　%s" % [str(item.get("title", "")), str(item.get("subtitle", ""))]
		_narrative_drawer_detail.text = str(item.get("detail", ""))
		if _drawer_place_btn != null:
			_drawer_place_btn.visible = bool(item.get("can_place_on_desk", false))
		if _drawer_burn_btn != null:
			_drawer_burn_btn.visible = bool(item.get("can_burn", false))
	else:
		_narrative_drawer_title.text = ""
		_narrative_drawer_detail.text = ""
		if _drawer_place_btn != null:
			_drawer_place_btn.visible = false
		if _drawer_burn_btn != null:
			_drawer_burn_btn.visible = false


func _on_prop_clicked(prop_id: String) -> void:
	var st = session.get_state()
	match prop_id:
		"window":
			var msg: String = "柏林早春薄霧籠罩，遠處屋頂仍有炊煙。" if st.last_ration_rate >= 0.72 else "遠處居民樓的煙囪冷清了許多。"
			_show_toast(msg)
		"paper":
			_show_focus_view(_morning_paper_overlay)
		"martin_brief_note":
			_open_martin_brief_overlay()
		"map":
			_show_focus_view(_map_overlay)
		"notice_board":
			open_notice_board()
		"family_photo":
			open_family_photo(false)
		"drawer":
			_drawer_burn_notice = ""
			_rebuild_drawer_grid()
			_show_focus_view(_desk_drawer_overlay)
		"lindner_gift":
			open_desk_gift("LINDNER_CIGAR_BOX")
		"archive":
			if st.phase != SimConst.PHASE_DESK_REVIEW:
				_show_toast("尚未進入案頭審批")
				return
			open_archive_cabinet()
		"inbox":
			if st.phase == SimConst.PHASE_MORNING_PAPER:
				_show_focus_view(_morning_paper_overlay)
				return
			if st.phase == SimConst.PHASE_BUDGET_ALLOC:
				_show_focus_view(_budget_overlay)
				return
			if st.phase == SimConst.PHASE_MORNING_FILING:
				_show_focus_view(_filing_overlay)
				return
			open_dossier_review()
		"outbox":
			open_dossier_review()
		"phone", "phone_memo":
			if st.phase != SimConst.PHASE_DESK_REVIEW:
				_show_toast("請先完成晨間指令")
				return
			if _phone_memo_prop != null and prop_id == "phone_memo":
				_phone_memo_prop.set_unread_highlight(false)
			if prop_id == "phone" and session.has_active_incoming_call():
				open_incoming_call()
				return
			open_phone_dialogue()
		"ledger":
			_ledger_return_to_review = false
			open_ledger_book()
		"clock", "pocket_watch":
			open_ledger_or_end_of_day()


func open_ledger_book(preferred_page: String = "") -> void:
	var st = session.get_state()
	if st.phase == SimConst.PHASE_BERLIN_NIGHT:
		_berlin_night_overlay.show_night_choices(session)
		_show_focus_view(_berlin_night_overlay)
		return
	if st.phase == SimConst.PHASE_QUARTER_COMPLETE:
		_berlin_night_overlay.show_quarter_receipt(session)
		_show_focus_view(_berlin_night_overlay)
		return
	_ledger_overlay.open_for_session(session, preferred_page)
	_show_focus_view(_ledger_overlay)


func open_notice_board() -> void:
	_refresh_notice_board()
	_show_focus_view(_notice_board_overlay)


func open_family_photo(start_back: bool = false) -> void:
	_refresh_family_photo_content()
	_photo_is_back = start_back
	_photo_front_box.visible = not start_back
	_photo_back_box.visible = start_back
	_photo_card_frame.scale.x = 1.0
	_photo_flip_btn.text = "翻回正面" if start_back else "翻看背面"
	_show_focus_view(_family_photo_overlay)


func toggle_family_photo_flip() -> void:
	_photo_is_back = not _photo_is_back
	if _photo_flip_tween != null and _photo_flip_tween.is_valid():
		_photo_flip_tween.kill()
	_photo_card_frame.pivot_offset = _photo_card_frame.size * 0.5
	_photo_flip_tween = create_tween()
	_photo_flip_tween.set_trans(Tween.TRANS_CUBIC)
	_photo_flip_tween.set_ease(Tween.EASE_IN_OUT)
	_photo_flip_tween.tween_property(_photo_card_frame, "scale:x", 0.04, 0.16)
	_photo_flip_tween.tween_callback(func() -> void:
		_photo_front_box.visible = not _photo_is_back
		_photo_back_box.visible = _photo_is_back
		_photo_flip_btn.text = "翻回正面" if _photo_is_back else "翻看背面"
	)
	_photo_flip_tween.tween_property(_photo_card_frame, "scale:x", 1.0, 0.16)


func _refresh_family_photo_content() -> void:
	var st = session.get_state()
	var ration_pct: float = st.last_ration_rate * 100.0
	_ledger_ration_stub.text = "配給率 %.1f%%　預估家計 %.0f 馬克　季薪 %.0f 馬克" % [ration_pct, st.last_family_expense_rm, SimConst.QUARTERLY_SALARY_RM]
	var q_note: Dictionary = session.get_family_photo_back_note()
	var letter: String = ""
	if not q_note.is_empty():
		if q_note.has("raw_text"):
			letter = str(q_note.get("raw_text", ""))
		else:
			letter = "%s\n\n%s\n　　　　　　　　　　　　　　%s" % [
				str(q_note.get("title", "")),
				str(q_note.get("body", "")),
				str(q_note.get("author", "")),
			]
	elif st.quarter_requisitioned_tons > 0.0 or st.last_ration_rate < 0.75:
		letter = "今早去巷口煤店排了快一小時，只拎回半袋碎煤。我想著你剛領回來的薪袋，還是沒往後門繞。晚上早點回，客廳爐子還溫著。\n　　　　　　　　　　　　　　克拉拉"
	elif st.overtime_used:
		letter = "豬肩肉替你熱了兩回，八點半才收進冷櫥。盧卡斯抱著火車頭在沙發上睡著了，臨睡前還問明天能不能見到爸爸。帳明天再算吧，先回家睡一覺。\n　　　　　　　　　　　　　　克拉拉"
	else:
		letter = "今早替隔壁女孩上完鋼琴課，順路帶了剛出爐的黑麥麵包。盧卡斯把發條火車拆了一地，說要等你回來修。六點能走就早點回，別又在部裡啃冷三明治。\n　　　　　　　　　　　　　　克拉拉"
	_story_clara_letter.text = letter


func _collect_notices() -> Array:
	var st = session.get_state()
	var items: Array = []
	items.append({
		"short_label": "總務收發",
		"tone": "cream",
		"title": "帝國財政部收發處季初通告",
		"body": "本季起所有往期基準表與簽訖副本一律採 RFM 年份部會編號歸檔。18:00 準點鎖箱，未批卷宗將由副手依慣例代辦。",
	})
	if bool(st.flags.get("BUDGET_WAR_UNDER_REDLINE", false)):
		items.append({
			"short_label": "陸軍質詢",
			"tone": "red",
			"title": "陸軍總司令部軍需處質詢照會",
			"body": "本季軍工切餅低於三成底線，陸軍總司令部軍需處已來函要求說明。",
		})
	if bool(st.flags.get("BUDGET_IND_UNDER_REDLINE", false)):
		items.append({
			"short_label": "擴產抗議",
			"tone": "red",
			"title": "四年計畫署擴產配額抗議書",
			"body": "本季重工切餅低於兩成五底線，四年計畫署已遞交書面抗議。",
		})
	if st.off_balance_debt > SimConst.STARTING_OFF_BALANCE_DEBT_B:
		items.append({
			"short_label": "央行照會",
			"tone": "red",
			"title": "帝國銀行貼現緊縮紅邊照會",
			"body": "鑒於表外特別承兌票據總額已逾 120 億馬克基準，目前結餘為 %.1f 億馬克，貼現視窗即日起收緊審查，請貴室審慎評估黑市物價壓力。" % st.off_balance_debt,
		})
	var fb: Dictionary = session.get_prosecute_feedback_data()
	if bool(st.flags.get("UNPROVEN_PROSECUTE_ANY", false)):
		items.append({
			"short_label": str(fb.get("unproven_notice_short", "退件警誡")),
			"tone": "red",
			"title": str(fb.get("unproven_notice_title", "無證移送退件警誡單")),
			"body": str(fb.get("unproven_notice_body", "")),
		})
	if st.audit_cracks > 0.0:
		items.append({
			"short_label": "審計紅印",
			"tone": "red",
			"title": "帝國審計院重點複核通知單",
			"body": "貴室近期帳目已累積 %.1f 點審計異常紀錄。請於下季收發前補齊紅筆勾稽底單，否則本院將擴大抽樣範圍。" % st.audit_cracks,
		})
	if bool(st.flags.get("Q1_IND_REDUCED_WITH_EVIDENCE", false)):
		items.append({
			"short_label": "四年署電",
			"tone": "telegram",
			"title": "四年計畫署重工擴產處催辦電報",
			"body": "林德納處長來電表示：魯爾二廠鋼構批次核減 6 億馬克已造成分包商停工抗議，請總主計長於下一季重審時給予明確交待。",
		})
	elif bool(st.flags.get("PROSECUTED_RFM-1938-IND-004", false)):
		if bool(st.flags.get("flag_ind_kickback_exposed", false)):
			items.append({
				"short_label": str(fb.get("kickback_notice_short", "立案查辦")),
				"tone": "red",
				"title": str(fb.get("kickback_notice_title", "萊茵工業運輸社立案查辦通報")),
				"body": str(fb.get("kickback_notice_body", "")),
			})
		else:
			items.append({
				"short_label": str(fb.get("baseline_notice_short", "核價複核")),
				"tone": "telegram",
				"title": str(fb.get("baseline_notice_title", "魯爾鋼管核價爭議複核通報")),
				"body": str(fb.get("baseline_notice_body", "")),
			})
	if bool(st.flags.get("flag_q2_ral_kickback_exposed", false)):
		items.append({
			"short_label": str(fb.get("kickback_notice_short", "立案查辦")),
			"tone": "red",
			"title": str(fb.get("kickback_notice_title", "鐵路局公務專列混報立案通報")),
			"body": str(fb.get("kickback_notice_body", "")),
		})
	elif bool(st.flags.get("PROSECUTED_BASELINE_RFM-1938-RAL-011", false)):
		items.append({
			"short_label": str(fb.get("baseline_notice_short", "退回補證")),
			"tone": "telegram",
			"title": str(fb.get("baseline_notice_title", "鐵路局機車頭核價覆函")),
			"body": str(fb.get("baseline_notice_body", "")),
		})
	if bool(st.flags.get("flag_q3_ind_westwall_cut", false)):
		items.append({
			"short_label": "西線抗議電",
			"tone": "red",
			"title": "四年計畫署林德納催辦抗議電報",
			"body": "林德納處長急電：西部築城工程水泥與型鋼特別徵調補償案遭核減或駁回，西線工地分包商聯名抗議，請總主計長室立即說明。",
		})
	if bool(st.flags.get("flag_q3_ral_surcharge_exposed", false)):
		items.append({
			"short_label": "煤運立案",
			"tone": "red",
			"title": "鐵路局煤運調車費重複列帳通報",
			"body": "帝國審計院第二複核庭通報：憑核對實證揭發魯爾與西里西亞煤運結算單重複列計 2.4 億馬克專項編組調車費，已正式立案查辦。",
		})
	if bool(st.flags.get("flag_q4_winkler_prosecuted", false)):
		items.append({
			"short_label": "流用立案",
			"tone": "red",
			"title": "市政道路結餘違規流用立案通報",
			"body": "帝國審計院第二複核庭通報：憑 RFM-1938-BER-001 專款專用條款實證，已對溫克勒擅自流用道路結餘款 1.2 億馬克立案查辦。",
		})
	if bool(st.flags.get("flag_q5_ind_rubber_reduced", false)):
		items.append({
			"short_label": "催辦紅電",
			"tone": "red",
			"title": "四年計畫署合成橡膠擔保催辦電報",
			"body": "四年計畫署重工擴產處急電：財政部核減合成橡膠與輕金屬二期融資擔保，將直接拖延全國擴產排程，本署已呈報總理府備查。",
		})
	if bool(st.flags.get("flag_q5_ind_rubber_prosecuted", false)):
		items.append({
			"short_label": str(fb.get("kickback_notice_short", "立案查辦")),
			"tone": "red",
			"title": str(fb.get("kickback_notice_title", "合成橡膠擔保虛列立案通報")),
			"body": str(fb.get("kickback_notice_body", "")),
		})
	elif bool(st.flags.get("PROSECUTED_BASELINE_RFM-1939-IND-003", false)):
		items.append({
			"short_label": str(fb.get("baseline_notice_short", "授權爭議")),
			"tone": "telegram",
			"title": str(fb.get("baseline_notice_title", "擔保授權爭議覆函")),
			"body": str(fb.get("baseline_notice_body", "")),
		})
	if bool(st.flags.get("flag_q6_dietrich_saw_cigar_box", false)):
		items.append({
			"short_label": str(fb.get("walkthrough_notice_short", "官箴警示")),
			"tone": "red",
			"title": str(fb.get("walkthrough_notice_title", "帝國審計院官箴警示紅單")),
			"body": str(fb.get("walkthrough_notice_body", "")),
		})
	if bool(st.flags.get("flag_q6_ind_subsidy_prosecuted", false)):
		items.append({
			"short_label": str(fb.get("kickback_notice_short", "立案查辦")),
			"tone": "red",
			"title": str(fb.get("kickback_notice_title", "保護國原料重複補貼立案通報")),
			"body": str(fb.get("kickback_notice_body", "")),
		})
	elif bool(st.flags.get("PROSECUTED_BASELINE_RFM-1939-IND-022", false)):
		items.append({
			"short_label": str(fb.get("baseline_notice_short", "補具清冊")),
			"tone": "telegram",
			"title": str(fb.get("baseline_notice_title", "外匯補貼補證覆函")),
			"body": str(fb.get("baseline_notice_body", "")),
		})
	if bool(st.flags.get("Q1_BER_OVER_REDUCED", false)):
		items.append({
			"short_label": "市政呈函",
			"tone": "cream",
			"title": "大柏林直轄區醫療修繕陳情函",
			"body": "市立醫院內科大樓春季管網與消毒鍋爐修繕款項遭核減，溫克勒科員附呈舊報修單請求覆議。",
		})
	return items


func _refresh_notice_board() -> void:
	var notices: Array = _collect_notices()
	if _notice_board_prop != null:
		_notice_board_prop.set_notices(notices)
	if _notice_list_box == null:
		return
	for child in _notice_list_box.get_children():
		child.queue_free()
	if _selected_notice_idx >= notices.size():
		_selected_notice_idx = 0
	for i in range(notices.size()):
		var n: Dictionary = notices[i]
		var tone: String = str(n.get("tone", "cream"))
		var b := Button.new()
		b.name = "choice_notice_%d" % i
		b.text = str(n.get("short_label", "通告"))
		b.custom_minimum_size = Vector2(0, 52)
		var border_col: Color = ThemeScript.RED_PENCIL_LINE if tone == "red" else (ThemeScript.BRASS_PRIMARY if i == _selected_notice_idx else ThemeScript.PAPER_BORDER)
		ThemeScript.apply_button_style(b, ThemeScript.PAPER_NOTE_YELLOW if tone == "telegram" else ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, border_col, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 2, 14, 8)
		var idx_copy: int = i
		b.pressed.connect(func() -> void:
			_selected_notice_idx = idx_copy
			_refresh_notice_board()
		)
		_notice_list_box.add_child(b)
	if notices.size() > 0:
		var sel: Dictionary = notices[_selected_notice_idx]
		_narrative_notice_body.text = "%s\n\n%s" % [str(sel.get("title", "")), str(sel.get("body", ""))]


func open_dossier_review() -> void:
	_show_focus_view(_dossier_overlay)
	var first_pending: String = ""
	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
		if str(ds.get("status", "PENDING")) != "STAMPED" and first_pending.is_empty():
			first_pending = doc_id
	if not first_pending.is_empty() and not _open_cards.has(first_pending):
		open_desk_document(first_pending)
	for arch_id in session.get_state().pulled_archive_docs:
		_ensure_archive_card_on_desk(str(arch_id), false)
	_update_stamp_dock_visibility()
	_refresh_desk_treasury_strip()


func open_desk_document(doc_id: String) -> void:
	if not _dossier_overlay.visible:
		_show_focus_view(_dossier_overlay)
	if _open_cards.has(doc_id):
		var existing: PaperCardScript = _open_cards[doc_id]
		existing.visible = true
		existing.move_to_front()
		_select_doc(doc_id)
		_update_stamp_dock_visibility()
		return
	var doc_data: Dictionary = session.get_doc_data(doc_id)
	if doc_data.is_empty():
		return
	var read_res: Dictionary = session.read_document(doc_id)
	var card := PaperCardScript.new()
	card.setup_desk_document(doc_data, session.get_state().quarter_index)
	var slot_idx: int = _open_cards.size()
	card.position = Vector2(96.0 + float(slot_idx % 2) * 620.0, 28.0 + float(slot_idx % 3) * 20.0)
	card.doc_selected.connect(_select_doc)
	card.field_clicked.connect(_on_card_field_clicked)
	card.character_link_clicked.connect(open_character_card)
	card.moved.connect(func(_id: String) -> void: _red_pencil_overlay.sync_links())
	card.collapse_requested.connect(collapse_paper_card)
	_review_desk_area.add_child(card)
	_open_cards[doc_id] = card

	var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
	if bool(ds.get("verified_clean", false)):
		card.show_verified_clean(str(ds.get("verified_clean_summary", "")))
	if bool(ds.get("evidence_found", false)) or bool(ds.get("seal_exemption_checked", false)):
		card.show_evidence_summary(str(ds.get("evidence_summary", "")))
	var dep_conc: String = str(ds.get("deputy_audit_conclusion", ""))
	if not dep_conc.is_empty():
		card.show_deputy_audit_conclusion(dep_conc)
	if str(ds.get("status", "PENDING")) == "STAMPED":
		card.show_stamp_imprint(str(ds.get("stamp_type", "")), float(ds.get("allocated_b", 0.0)), float(ds.get("reduced_b", 0.0)))
		var p_note: String = str(ds.get("prosecute_note", ""))
		if not p_note.is_empty():
			card.show_prosecute_note(p_note, str(ds.get("prosecute_outcome", "")) == "UNPROVEN")
	card.set_red_pencil_mode(_red_pencil_active)
	_select_doc(doc_id)
	if bool(read_res.get("incoming_call_triggered", false)):
		_refresh_incoming_call_indicators()
		_show_toast("外線急電響鈴中")
	_update_stamp_dock_visibility()
	_evaluate_tutorial_coach()


func _ensure_archive_card_on_desk(arch_id: String, bring_to_front: bool = true) -> void:
	if _open_cards.has(arch_id):
		if bring_to_front:
			var existing: PaperCardScript = _open_cards[arch_id]
			existing.visible = true
			existing.move_to_front()
			_select_doc(arch_id)
		return
	var arch_data: Dictionary = session.get_archive_doc_data(arch_id)
	if arch_data.is_empty():
		return
	var card := PaperCardScript.new()
	card.setup_archive_document(arch_data, session.get_state().quarter_index)
	card.position = Vector2(820.0, 48.0 if arch_id == SimConst.Q1_BASELINE_ARCHIVE_DOC_ID else 92.0)
	card.doc_selected.connect(_select_doc)
	card.field_clicked.connect(_on_card_field_clicked)
	card.character_link_clicked.connect(open_character_card)
	card.moved.connect(func(_id: String) -> void: _red_pencil_overlay.sync_links())
	card.collapse_requested.connect(collapse_paper_card)
	_review_desk_area.add_child(card)
	_open_cards[arch_id] = card
	card.set_red_pencil_mode(_red_pencil_active)
	if bring_to_front:
		_select_doc(arch_id)


func open_archive_cabinet() -> void:
	_archive_selected_dept = "ALL"
	_refresh_archive_drawer()
	_show_focus_view(_archive_overlay)


func open_phone_dialogue() -> void:
	_refresh_phone_view()
	_show_focus_view(_phone_overlay)


func open_save_load() -> void:
	_save_opened_from_sys = false
	_save_load_overlay.refresh_slots()
	_save_load_overlay.visible = true


func open_ledger_or_end_of_day() -> void:
	var st = session.get_state()
	if st.phase == SimConst.PHASE_LEDGER_SETTLEMENT:
		_ledger_overlay.open_for_session(session, "settle")
		_show_focus_view(_ledger_overlay)
		return
	if st.phase == SimConst.PHASE_DESK_REVIEW and st.overtime_used:
		var fin_ot: Dictionary = session.finish_overtime_to_settlement()
		if bool(fin_ot.get("ok", false)):
			_ledger_overlay.reset_inputs()
			_ledger_overlay.open_for_session(session, "settle")
			_show_focus_view(_ledger_overlay)
			_sync_all_visuals()
		return
	if st.phase == SimConst.PHASE_DESK_REVIEW:
		_show_focus_view(_end_of_day_overlay)
		return
	if st.phase == SimConst.PHASE_BERLIN_NIGHT:
		_berlin_night_overlay.show_night_choices(session)
		_show_focus_view(_berlin_night_overlay)
		return
	if st.phase == SimConst.PHASE_QUARTER_COMPLETE:
		_berlin_night_overlay.show_quarter_receipt(session)
		_show_focus_view(_berlin_night_overlay)
		return
	_show_toast("請先完成晨間指令")


func _show_focus_view(target: CanvasItem) -> void:
	for child in _focus_layer.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = (child == target)
	_focus_layer.visible = true
	_focus_open = true
	_update_guide_bars()
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	target.modulate.a = 0.0
	_focus_tween = create_tween()
	_focus_tween.set_trans(Tween.TRANS_CUBIC)
	_focus_tween.set_ease(Tween.EASE_OUT)
	_focus_tween.tween_property(target, "modulate:a", 1.0, ThemeScript.VIEW_TRANS_DURATION)
	_evaluate_tutorial_coach()


func _on_ledger_close_requested() -> void:
	if _ledger_return_to_review:
		_ledger_return_to_review = false
		_show_focus_view(_dossier_overlay)
		_update_stamp_dock_visibility()
		_sync_all_visuals()
		return
	close_focus()


func close_focus() -> void:
	_ledger_return_to_review = false
	_stamp_popover.visible = false
	if _prosecute_receipt_overlay != null:
		_prosecute_receipt_overlay.visible = false
	_preview_stamp_id = ""
	_set_red_pencil_mode(false)
	for child in _focus_layer.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = false
	_focus_layer.visible = false
	_focus_open = false
	_update_guide_bars()
	_sync_all_visuals()
	_evaluate_tutorial_coach()


func collapse_paper_card(doc_id: String) -> void:
	if _red_pencil_overlay != null:
		_red_pencil_overlay.remove_links_for_doc(doc_id)
	if _open_cards.has(doc_id):
		var card: PaperCardScript = _open_cards[doc_id]
		_open_cards.erase(doc_id)
		if is_instance_valid(card):
			card.visible = false
			card.queue_free()
	if _selected_doc_id == doc_id:
		_selected_doc_id = ""
		for rem_id in _open_cards.keys():
			var rem_card: PaperCardScript = _open_cards[rem_id]
			if not rem_card.is_archive:
				_select_doc(str(rem_id))
				break
	if _red_first_doc == doc_id:
		_red_first_doc = ""
		_red_first_field = ""
	_refresh_archive_drawer()
	_update_stamp_dock_visibility()


func _has_open_desk_doc() -> bool:
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card) and card.visible and not card.is_archive:
			return true
	return false


func _update_stamp_dock_visibility() -> void:
	var should_show: bool = _dossier_overlay.visible and _has_open_desk_doc()
	if should_show == _dock_visible and _stamp_dock.visible == should_show:
		return
	_dock_visible = should_show
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	if should_show:
		_stamp_dock.visible = true
		_stamp_dock.position.y = 1090.0
		_dock_tween = create_tween()
		_dock_tween.set_trans(Tween.TRANS_QUART)
		_dock_tween.set_ease(Tween.EASE_OUT)
		_dock_tween.tween_property(_stamp_dock, "position:y", 942.0, ThemeScript.DOCK_SLIDE_DURATION)
	else:
		_stamp_popover.visible = false
		_stamp_dock.visible = false
		_stamp_dock.position.y = 1090.0


func _select_doc(doc_id: String) -> void:
	_selected_doc_id = doc_id
	if _open_cards.has(doc_id):
		var c: PaperCardScript = _open_cards[doc_id]
		if is_instance_valid(c) and not c.is_archive:
			_last_desk_doc_id = doc_id
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.set_selected(str(id) == doc_id)
	_refresh_dossier_tab_styles()
	_refresh_desk_treasury_strip()


func _resolve_stamp_target_doc_id() -> String:
	if not _selected_doc_id.is_empty() and _open_cards.has(_selected_doc_id):
		var sel: PaperCardScript = _open_cards[_selected_doc_id]
		if is_instance_valid(sel) and not sel.is_archive:
			return _selected_doc_id
	if not _last_desk_doc_id.is_empty() and _open_cards.has(_last_desk_doc_id):
		var prev: PaperCardScript = _open_cards[_last_desk_doc_id]
		var pds: Dictionary = session.get_state().document_states.get(_last_desk_doc_id, {})
		if is_instance_valid(prev) and (not prev.is_archive) and str(pds.get("status", "PENDING")) != "STAMPED":
			return _last_desk_doc_id
	for id in _open_cards.keys():
		var c: PaperCardScript = _open_cards[id]
		var ds: Dictionary = session.get_state().document_states.get(str(id), {})
		if is_instance_valid(c) and (not c.is_archive) and str(ds.get("status", "PENDING")) != "STAMPED":
			return str(id)
	for id in _open_cards.keys():
		var c2: PaperCardScript = _open_cards[id]
		if is_instance_valid(c2) and not c2.is_archive:
			return str(id)
	return ""


func _toggle_red_pencil_mode() -> void:
	_set_red_pencil_mode(not _red_pencil_active)


func _set_red_pencil_mode(active: bool) -> void:
	_red_pencil_active = active
	_red_first_doc = ""
	_red_first_field = ""
	if _red_pencil_btn != null:
		_red_pencil_btn.set_active_mode(active)
	if _red_pencil_overlay != null:
		_red_pencil_overlay.clear_pending()
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.set_red_pencil_mode(active)


func _on_card_field_clicked(doc_id: String, field_key: String, global_rect: Rect2) -> void:
	if not _red_pencil_active:
		return
	var card: PaperCardScript = _open_cards.get(doc_id, null)
	if card == null:
		return
	if _red_first_doc.is_empty():
		_red_first_doc = doc_id
		_red_first_field = field_key
		_red_pencil_overlay.set_pending_card_field(card, field_key)
		return
	if _red_first_doc == doc_id and _red_first_field == field_key:
		_red_first_doc = ""
		_red_first_field = ""
		_red_pencil_overlay.clear_pending()
		return

	var first_card: PaperCardScript = _open_cards.get(_red_first_doc, null)
	var desk_id: String = _red_first_doc
	var desk_field: String = _red_first_field
	var ref_id: String = doc_id
	var ref_field: String = field_key
	var desk_card: PaperCardScript = first_card
	var ref_card: PaperCardScript = card
	if first_card != null and first_card.is_archive and not card.is_archive:
		desk_id = doc_id
		desk_field = field_key
		desk_card = card
		ref_id = _red_first_doc
		ref_field = _red_first_field
		ref_card = first_card

	var res: Dictionary = session.red_pencil_compare(desk_id, desk_field, ref_id, ref_field)
	_red_first_doc = ""
	_red_first_field = ""
	_red_pencil_overlay.clear_pending()
	if not bool(res.get("ok", false)):
		_show_toast("目前無法執行紅筆核對")
		return
	if bool(res.get("found_flaw", false)):
		var summary: String = str(res.get("summary", ""))
		if desk_card != null and ref_card != null:
			_red_pencil_overlay.add_bound_evidence_link(desk_card, desk_field, ref_card, ref_field)
		if desk_card != null:
			desk_card.show_evidence_summary(summary)
		_show_toast("已標記紅筆實證")
	elif bool(res.get("seal_exemption_checked", false)):
		var ex_summary: String = str(res.get("summary", ""))
		if desk_card != null and ref_card != null:
			_red_pencil_overlay.add_bound_evidence_link(desk_card, desk_field, ref_card, ref_field)
		if desk_card != null:
			desk_card.show_evidence_summary(ex_summary)
		_show_toast("已核對保密免附條款")
	elif bool(res.get("verified_clean", false)):
		if desk_card != null:
			desk_card.show_verified_clean(str(res.get("summary", "")))
		_show_toast("核價相符・無浮報")
	else:
		_red_pencil_overlay.show_miss_marker(global_rect.get_center())
		_show_toast("兩欄無直接對應，請換欄比對")
	_sync_all_visuals()


func _on_stamp_tool_pressed(stamp_type: String) -> void:
	var target_id: String = _resolve_stamp_target_doc_id()
	if target_id.is_empty():
		_show_toast("請先打開一份公文")
		return
	_select_doc(target_id)
	_apply_stamp_to_target(target_id, stamp_type)


func _apply_stamp_to_target(doc_id: String, stamp_type: String) -> void:
	var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
	if str(ds.get("status", "PENDING")) == "STAMPED":
		_show_toast("此案已批覆")
		return
	if stamp_type == SimConst.STAMP_REDUCE or stamp_type == SimConst.STAMP_GREY_PEN:
		_open_stamp_popover(doc_id, stamp_type)
		return
	_execute_stamp(doc_id, stamp_type, {})


func _on_stamp_drag_started(stamp_type: String, global_pos: Vector2) -> void:
	var btn: PropsScript.StampToolButton = _stamp_buttons.get(stamp_type, null)
	if btn == null or _stamp_drag_ghost == null:
		return
	_dragging_stamp_id = stamp_type
	_set_preview_stamp(stamp_type)
	_stamp_drag_ghost.configure(stamp_type, btn.display_word, btn.seal_word, btn.ink_color, btn.is_grey_pen)
	_stamp_drag_ghost.global_position = global_pos - _stamp_drag_ghost.size * 0.5
	_stamp_drag_ghost.visible = true
	_update_drop_hovers(global_pos)


func _on_stamp_drag_moved(_stamp_type: String, global_pos: Vector2) -> void:
	if _stamp_drag_ghost == null or not _stamp_drag_ghost.visible:
		return
	_stamp_drag_ghost.global_position = global_pos - _stamp_drag_ghost.size * 0.5
	_update_drop_hovers(global_pos)


func _on_stamp_drag_released(stamp_type: String, global_pos: Vector2) -> void:
	if _stamp_drag_ghost != null:
		_stamp_drag_ghost.visible = false
	_dragging_stamp_id = ""
	_clear_preview_stamp()
	_clear_drop_hovers()
	drop_stamp_at_global_pos(stamp_type, global_pos)


func _clear_drop_hovers() -> void:
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.set_drop_hover(false)


func _find_top_card_at(global_pos: Vector2) -> PaperCardScript:
	var best_card: PaperCardScript = null
	var best_idx: int = -1
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if not is_instance_valid(card) or not card.visible:
			continue
		if card.get_global_rect().has_point(global_pos):
			var idx: int = card.get_index()
			if idx > best_idx:
				best_idx = idx
				best_card = card
	return best_card


func _update_drop_hovers(global_pos: Vector2) -> void:
	var hit: PaperCardScript = _find_top_card_at(global_pos)
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.set_drop_hover(hit == card and not card.is_archive)


func drop_stamp_at_global_pos(stamp_type: String, global_pos: Vector2) -> Dictionary:
	var hit: PaperCardScript = _find_top_card_at(global_pos)
	if hit == null:
		return {"ok": false, "reason": "no_target"}
	if hit.is_archive:
		_show_toast("舊檔僅供比對")
		return {"ok": false, "reason": "archive_only", "doc_id": hit.doc_id}
	var ds: Dictionary = session.get_state().document_states.get(hit.doc_id, {})
	if str(ds.get("status", "PENDING")) == "STAMPED":
		_show_toast("此案已批覆")
		return {"ok": false, "reason": "already_stamped", "doc_id": hit.doc_id}
	_select_doc(hit.doc_id)
	if stamp_type == SimConst.STAMP_REDUCE or stamp_type == SimConst.STAMP_GREY_PEN:
		_open_stamp_popover(hit.doc_id, stamp_type)
		return {"ok": true, "reason": "popover_opened", "doc_id": hit.doc_id}
	var res: Dictionary = _execute_stamp(hit.doc_id, stamp_type, {})
	return res


func _open_stamp_popover(doc_id: String, stamp_type: String) -> void:
	_pending_stamp_type = stamp_type
	_pending_stamp_target_doc = doc_id
	var doc_data: Dictionary = session.get_doc_data(doc_id)
	var req_b: float = float(doc_data.get("requested_amount_b", 0.0))
	var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
	_popover_slider.min_value = 0.0
	_popover_slider.max_value = max(1.0, req_b)
	_popover_slider.step = 1.0
	if stamp_type == SimConst.STAMP_REDUCE:
		_popover_title.text = "核減金額"
		var default_red: float = float(doc_data.get("overcharge_total_b", 0.0)) if bool(ds.get("evidence_found", false)) else 0.0
		_popover_slider.value = default_red
		_popover_preset_btn.text = "依實證核減"
		ThemeScript.apply_slider_style(_popover_slider, ThemeScript.STAMP_REDUCE)
	else:
		_popover_title.text = "灰筆改列實撥額"
		_popover_slider.value = req_b
		_popover_preset_btn.text = "維持全額"
		ThemeScript.apply_slider_style(_popover_slider, ThemeScript.PEN_GREY_INK)
	_popover_val_lbl.text = "%.0f 億" % _popover_slider.value
	_stamp_popover.visible = true


func _on_popover_preset_pressed() -> void:
	var target_id: String = _pending_stamp_target_doc if not _pending_stamp_target_doc.is_empty() else _resolve_stamp_target_doc_id()
	var doc_data: Dictionary = session.get_doc_data(target_id)
	if _pending_stamp_type == SimConst.STAMP_REDUCE:
		_popover_slider.value = float(doc_data.get("overcharge_total_b", 0.0))
	else:
		_popover_slider.value = float(doc_data.get("requested_amount_b", 0.0))
	_popover_val_lbl.text = "%.0f 億" % _popover_slider.value


func _on_popover_confirm_pressed() -> void:
	_stamp_popover.visible = false
	var target_id: String = _pending_stamp_target_doc if not _pending_stamp_target_doc.is_empty() else _resolve_stamp_target_doc_id()
	var payload: Dictionary = {}
	if _pending_stamp_type == SimConst.STAMP_REDUCE:
		payload["reduce_amount_b"] = _popover_slider.value
	else:
		payload["allocated_b"] = _popover_slider.value
	_execute_stamp(target_id, _pending_stamp_type, payload)


func _execute_stamp(doc_id: String, stamp_type: String, payload: Dictionary) -> Dictionary:
	var res: Dictionary = session.apply_stamp(doc_id, stamp_type, payload)
	if not bool(res.get("ok", false)):
		_show_toast("無法落章")
		return res
	if _open_cards.has(doc_id):
		var card: PaperCardScript = _open_cards[doc_id]
		card.show_stamp_imprint(stamp_type, float(res.get("allocated_b", 0.0)), float(res.get("reduced_b", 0.0)), true)
		var p_note: String = str(res.get("prosecute_note", ""))
		if not p_note.is_empty():
			card.show_prosecute_note(p_note, str(res.get("prosecute_outcome", "")) == "UNPROVEN")
	_trigger_stamp_impact()
	if _red_pencil_overlay != null:
		_red_pencil_overlay.remove_links_for_doc(doc_id)
	if stamp_type == SimConst.STAMP_PROSECUTE:
		var outcome: String = str(res.get("prosecute_outcome", ""))
		_show_prosecute_receipt(doc_id, outcome, str(res.get("prosecute_note", "")))
		if outcome == "UNPROVEN":
			_show_toast("無證移送遭審計院退回")
		elif outcome == "SEAL_EXEMPTION_BLOCKED":
			_show_toast("保密令退回無權調閱")
		elif outcome == "KICKBACK_EXPOSED":
			_show_toast("已附鐵證立案查辦")
		else:
			_show_toast("已附比對表移送複核")
	else:
		_show_toast("已落章送入出件木盤")
	if bool(res.get("incoming_call_triggered", false)):
		_refresh_incoming_call_indicators()
		_show_toast("外線急電響鈴中")
	_preview_stamp_id = ""
	_sync_all_visuals()
	return res


func _init_stamp_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var player := AudioStreamPlayer.new()
	player.name = "StampAudioPlayer"
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.25
	player.stream = gen
	player.volume_db = -4.0
	add_child(player)
	_stamp_audio_player = player


func _play_stamp_thud() -> void:
	if DisplayServer.get_name() == "headless" or _stamp_audio_player == null:
		return
	if not _stamp_audio_player.playing:
		_stamp_audio_player.play()
	var playback := _stamp_audio_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var rate: float = 22050.0
	var total_frames: int = int(rate * 0.13)
	var avail: int = playback.get_frames_available()
	var n: int = min(total_frames, avail)
	for i in range(n):
		var t: float = float(i) / rate
		var env: float = exp(-t * 28.0)
		var freq: float = lerp(145.0, 52.0, clamp(t / 0.10, 0.0, 1.0))
		var sample: float = sin(TAU * freq * t) * 0.72 + sin(TAU * freq * 2.1 * t) * 0.18
		var v: float = clamp(sample * env, -0.95, 0.95)
		playback.push_frame(Vector2(v, v))


func _trigger_stamp_impact() -> void:
	stamp_shake_count += 1
	_play_stamp_thud()
	if _review_desk_area == null:
		return
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	_review_desk_area.position = REVIEW_DESK_BASE_POS
	_shake_tween = create_tween()
	_shake_tween.set_trans(Tween.TRANS_SINE)
	_shake_tween.set_ease(Tween.EASE_OUT)
	_shake_tween.tween_property(_review_desk_area, "position", REVIEW_DESK_BASE_POS + Vector2(5.0, 4.0), 0.03)
	_shake_tween.tween_property(_review_desk_area, "position", REVIEW_DESK_BASE_POS + Vector2(-4.0, -3.0), 0.035)
	_shake_tween.tween_property(_review_desk_area, "position", REVIEW_DESK_BASE_POS + Vector2(2.0, 2.0), 0.035)
	_shake_tween.set_trans(Tween.TRANS_CUBIC)
	_shake_tween.tween_property(_review_desk_area, "position", REVIEW_DESK_BASE_POS, 0.04)


func _get_archive_bucket(arch: Dictionary) -> String:
	if str(arch.get("doc_kind", "")) == "PRICE_GAZETTE":
		return "PRC"
	return str(arch.get("department_id", "FIN"))


func _refresh_archive_drawer() -> void:
	if _archive_list_box == null:
		return
	for child in _archive_list_box.get_children():
		_archive_list_box.remove_child(child)
		child.queue_free()

	var all_docs: Array = session.get_all_archive_docs()
	var bucket_counts: Dictionary = {
		"ALL": all_docs.size(),
		"PRC": 0,
		"IND": 0,
		"RAL": 0,
		"BER": 0,
		"WAR": 0,
		"FIN": 0,
	}
	for raw_cnt in all_docs:
		var bk: String = _get_archive_bucket(raw_cnt as Dictionary)
		bucket_counts[bk] = int(bucket_counts.get(bk, 0)) + 1

	if _archive_drawer_box != null:
		for d_child in _archive_drawer_box.get_children():
			_archive_drawer_box.remove_child(d_child)
			d_child.queue_free()
		var drawer_specs: Array[Array] = [
			["ALL", "全部底冊"],
			["PRC", "物價公報"],
			["IND", "IND 工業"],
			["RAL", "RAL 鐵路"],
			["BER", "BER 市政"],
			["WAR", "WAR 軍務"],
			["FIN", "FIN 財政"],
		]
		for spec in drawer_specs:
			var code: String = str(spec[0])
			var base_lbl: String = str(spec[1])
			var cnt: int = int(bucket_counts.get(code, 0))
			var is_sel: bool = (_archive_selected_dept == code)
			var d_btn := Button.new()
			d_btn.name = "ArchiveDrawerBtn_" + code
			d_btn.text = "%s　%d 份" % [base_lbl, cnt]
			d_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			d_btn.custom_minimum_size = Vector2(208, 44)
			var bg_col: Color = Color("#4F3B28") if is_sel else (ThemeScript.BG_WALNUT_DARK if cnt > 0 else Color("#261D17"))
			var hov_col: Color = Color("#5C4630") if is_sel else ThemeScript.BG_WALNUT_MID
			var bd_col: Color = ThemeScript.BRASS_HOVER if is_sel else (ThemeScript.BRASS_SHADOW if cnt > 0 else Color("#4A3F34"))
			var tx_col: Color = ThemeScript.INK_ON_DARK if (is_sel or cnt > 0) else ThemeScript.INK_MUTED
			ThemeScript.apply_button_style(d_btn, bg_col, hov_col, bd_col, tx_col, ThemeScript.FONT_META, 2, 14, 6)
			d_btn.pressed.connect(func() -> void:
				_archive_selected_dept = code
				_refresh_archive_drawer()
			)
			_archive_drawer_box.add_child(d_btn)

	var filtered_docs: Array = []
	for raw_d in all_docs:
		var arch_d: Dictionary = raw_d as Dictionary
		if _archive_selected_dept == "ALL" or _get_archive_bucket(arch_d) == _archive_selected_dept:
			filtered_docs.append(arch_d)

	if filtered_docs.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "本季尚無可查底冊" if all_docs.is_empty() else "此部門尚無歸檔底冊"
		ThemeScript.apply_label_style(empty_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
		_archive_list_box.add_child(empty_lbl)
		return

	var st = session.get_state()
	for raw_arch in filtered_docs:
		var arch: Dictionary = raw_arch as Dictionary
		var arch_id: String = str(arch.get("doc_id", ""))
		var doc_kind: String = str(arch.get("doc_kind", ""))
		var badge_text: String = "部會基準"
		var badge_bg := Color("#52606C")
		var badge_bd := Color("#36424C")
		if doc_kind == "PRICE_GAZETTE":
			badge_text = "物價公報"
			badge_bg = ThemeScript.BRASS_SHADOW
			badge_bd = ThemeScript.BRASS_PRIMARY
		elif doc_kind == "PAST_STAMPED_DOC":
			badge_text = "已批歸檔"
			badge_bg = Color("#465C50")
			badge_bd = Color("#2C3B33")
		elif arch_id.ends_with("-A"):
			badge_text = "馬丁密查"
			badge_bg = ThemeScript.RED_PENCIL_LINE
			badge_bd = ThemeScript.STAMP_REJECT

		var is_on_desk: bool = _open_cards.has(arch_id) or st.pulled_archive_docs.has(arch_id)
		var row := PanelContainer.new()
		row.name = "ArchiveRow_" + arch_id
		row.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, 2, 16, 12))
		_archive_list_box.add_child(row)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 14)
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(hbox)

		var badge_panel := PanelContainer.new()
		badge_panel.custom_minimum_size = Vector2(96, 36)
		badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(badge_bg, badge_bd, 2, 10, 4))
		var badge_lbl := Label.new()
		badge_lbl.text = badge_text
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ThemeScript.apply_label_style(badge_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK, false, true)
		badge_panel.add_child(badge_lbl)
		hbox.add_child(badge_panel)

		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 2)
		hbox.add_child(col)

		var meta_row := HBoxContainer.new()
		meta_row.add_theme_constant_override("separation", 10)
		col.add_child(meta_row)

		var doc_id_lbl := Label.new()
		doc_id_lbl.text = arch_id
		ThemeScript.apply_label_style(doc_id_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_SECONDARY)
		meta_row.add_child(doc_id_lbl)

		var intake_txt: String = str(arch.get("intake_badge", ""))
		if not intake_txt.is_empty():
			var intake_pill := PanelContainer.new()
			intake_pill.name = "IntakeBadge_" + arch_id
			intake_pill.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#8B5A2B"), Color("#C48A47"), 2, 8, 1))
			var narrative_intake_lbl := Label.new()
			narrative_intake_lbl.name = "narrative_intake_badge_" + arch_id
			narrative_intake_lbl.text = intake_txt
			ThemeScript.apply_label_style(narrative_intake_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK, false, true)
			intake_pill.add_child(narrative_intake_lbl)
			meta_row.add_child(intake_pill)

		var doc_name_lbl := Label.new()
		doc_name_lbl.text = str(arch.get("title", ""))
		doc_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(doc_name_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY, false, true)
		col.add_child(doc_name_lbl)

		var cat_txt: String = str(arch.get("category_label", ""))
		if not cat_txt.is_empty():
			var doc_cat_lbl := Label.new()
			doc_cat_lbl.text = cat_txt
			ThemeScript.apply_label_style(doc_cat_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
			col.add_child(doc_cat_lbl)

		var pull_btn := Button.new()
		pull_btn.name = "PullArchiveBtn_" + arch_id
		pull_btn.text = "已在案頭" if is_on_desk else "抽出底冊"
		pull_btn.custom_minimum_size = Vector2(140, 44)
		pull_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ThemeScript.apply_button_style(
			pull_btn,
			ThemeScript.STAMP_APPROVE if is_on_desk else ThemeScript.BG_WALNUT_DARK,
			ThemeScript.STAMP_APPROVE.lightened(0.1) if is_on_desk else ThemeScript.BG_WALNUT_MID,
			ThemeScript.BRASS_PRIMARY,
			ThemeScript.INK_ON_DARK,
			ThemeScript.FONT_META,
			2,
			12,
			6
		)
		pull_btn.pressed.connect(func() -> void: _on_pull_archive_pressed(arch_id))
		hbox.add_child(pull_btn)


func _on_pull_archive_pressed(arch_id: String) -> void:
	if _open_cards.has(arch_id):
		_show_focus_view(_dossier_overlay)
		var existing: PaperCardScript = _open_cards[arch_id]
		existing.visible = true
		existing.move_to_front()
		_select_doc(arch_id)
		_refresh_archive_drawer()
		_update_stamp_dock_visibility()
		return
	var res: Dictionary = session.pull_archive_doc(arch_id)
	if not bool(res.get("ok", false)):
		_show_toast("目前無法抽出舊檔")
		return
	_ensure_archive_card_on_desk(arch_id, true)
	_show_focus_view(_dossier_overlay)
	_refresh_archive_drawer()
	_update_stamp_dock_visibility()
	_sync_all_visuals()


func _refresh_phone_view() -> void:
	var extensions: Dictionary = session.get_quarter_data().get("phone_extensions", {})
	if not extensions.has(_phone_selected_ext):
		_phone_selected_ext = "101"
	var ext_data: Dictionary = extensions[_phone_selected_ext]
	var art_id: String = str(ext_data.get("portrait_art_id", "PORTRAIT-01"))
	var variant: String = "berg"
	if _phone_selected_ext == "102":
		variant = "martin"
	elif _phone_selected_ext == "103":
		variant = "dietrich"
	_phone_portrait.set_portrait(art_id, variant)
	var speaker_name: String = str(ext_data.get("speaker_name", ""))
	_dialogue_speaker_lbl.text = speaker_name
	_dialogue_role_lbl.text = str(ext_data.get("role_title", ""))

	var st = session.get_state()
	var call_key: String = "%d_%s_%s" % [st.quarter_index, st.phase, _phone_selected_ext]
	var called_str: String = "本季已通話記錄" if st.phone_call_log.has(call_key) else "本季尚未撥通"
	var card_full_name: String = str(ext_data.get("contact_card_title", speaker_name))
	_narrative_contact_card_lbl.text = "姓名：%s\n所屬：%s\n線路：%s\n職稱：%s\n轉接註記：%s\n狀態：%s" % [
		card_full_name,
		str(ext_data.get("dept_label", "")),
		str(ext_data.get("line_note", "")),
		str(ext_data.get("role_title", "")),
		str(ext_data.get("routing_note", "")),
		called_str,
	]
	var contact_note: String = str(session.call("get_phone_contact_note", _phone_selected_ext))
	if _narrative_contact_note_lbl != null:
		_narrative_contact_note_lbl.text = contact_note if not contact_note.is_empty() else "尚無本季批註"
	var receipt_txt: String = str(session.call("get_phone_receipt", _phone_selected_ext))
	if _phone_receipt_panel != null and _receipt_phone_lbl != null:
		_phone_receipt_panel.visible = not receipt_txt.is_empty()
		_receipt_phone_lbl.text = "行政回執：%s" % receipt_txt

	for child in _phone_memo_box.get_children():
		child.queue_free()
	if st.phone_memos.is_empty():
		var empty_m := Label.new()
		empty_m.text = "尚無通話紀錄"
		ThemeScript.apply_label_style(empty_m, ThemeScript.FONT_META, ThemeScript.INK_MUTED)
		_phone_memo_box.add_child(empty_m)
	else:
		for m in st.phone_memos:
			var doc_m_lbl := Label.new()
			doc_m_lbl.text = "%s　%s" % [str(m.get("clock_label", "")), str(m.get("text", ""))]
			doc_m_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ThemeScript.apply_label_style(doc_m_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
			_phone_memo_box.add_child(doc_m_lbl)

	for child in _dialogue_history_box.get_children():
		child.queue_free()
	for child in _dialogue_choices_box.get_children():
		child.queue_free()

	var opening: String = str(ext_data.get("opening", ""))
	_append_dialogue_line(speaker_name, opening, ThemeScript.INK_PRIMARY)

	if st.phone_call_log.has(call_key):
		var log_entry: Dictionary = st.phone_call_log[call_key]
		var chosen_id: String = str(log_entry.get("choice_id", ""))
		var chosen_text: String = ""
		for c in ext_data.get("choices", []):
			if str(c.get("choice_id", "")) == chosen_id:
				chosen_text = str(c.get("label", ""))
				break
		if not chosen_text.is_empty():
			_append_dialogue_line("韋伯", chosen_text, ThemeScript.STAMP_REDUCE)
		var single_reply: String = str(log_entry.get("response", ""))
		if not single_reply.is_empty():
			_append_dialogue_line(speaker_name, single_reply, ThemeScript.INK_PRIMARY)
		if _phone_selected_ext == "102":
			var late_line_called: String = str(st.flags.get("MARTIN_LATE_DISPATCH_REPLY", ""))
			if not late_line_called.is_empty():
				_append_dialogue_line(speaker_name, late_line_called, ThemeScript.RED_PENCIL_LINE)
		return

	if _phone_selected_ext == "102":
		var late_line: String = str(st.flags.get("MARTIN_LATE_DISPATCH_REPLY", ""))
		if not late_line.is_empty():
			_append_dialogue_line(speaker_name, late_line, ThemeScript.RED_PENCIL_LINE)

	for c in ext_data.get("choices", []):
		var cid: String = str(c.get("choice_id", ""))
		var clbl: String = str(c.get("label", ""))
		var dialogue_choice_btn := Button.new()
		dialogue_choice_btn.name = "PhoneChoiceBtn_" + cid
		dialogue_choice_btn.text = clbl
		dialogue_choice_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		dialogue_choice_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_button_style(dialogue_choice_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 14, 10, ThemeScript.BRASS_PRIMARY)
		dialogue_choice_btn.pressed.connect(func() -> void: _on_phone_choice_pressed(_phone_selected_ext, cid))
		_dialogue_choices_box.add_child(dialogue_choice_btn)


func _append_dialogue_line(speaker: String, body: String, col: Color) -> void:
	_append_rich_dialogue_line(_dialogue_history_box, speaker, body, col)


func _on_phone_choice_pressed(ext_id: String, choice_id: String) -> void:
	var res: Dictionary = session.call_phone(ext_id, choice_id)
	if not bool(res.get("ok", false)):
		_show_toast("本階段已通話")
		return
	var delivered_id: String = str(res.get("delivered_archive_id", ""))
	if not delivered_id.is_empty():
		_ensure_archive_card_on_desk(delivered_id, false)
		_refresh_archive_drawer()
		_show_toast("密查便條已送達案頭")
	if _phone_memo_prop != null:
		_phone_memo_prop.set_unread_highlight(true)
	_refresh_phone_view()
	_sync_all_visuals()


func _open_martin_brief_overlay() -> void:
	var plain_brief_txt: String = str((session.get_quarter_data().get("morning_paper", {}) as Dictionary).get("plain_brief", ""))
	if plain_brief_txt.is_empty():
		return
	if _narrative_martin_brief_body != null:
		_narrative_martin_brief_body.text = plain_brief_txt
	_show_focus_view(_martin_brief_overlay)


func _proceed_after_morning_paper() -> void:
	var st = session.get_state()
	if st.phase == SimConst.PHASE_MORNING_PAPER:
		if st.quarter_index == 1 and not st.onboarding_briefing_done:
			_open_martin_briefing()
		else:
			session.complete_morning_paper()
			_show_focus_view(_budget_overlay)
			_sync_all_visuals()
	else:
		close_focus()


func _on_morning_paper_closed() -> void:
	var st = session.get_state()
	var plain_brief_txt: String = str((session.get_quarter_data().get("morning_paper", {}) as Dictionary).get("plain_brief", ""))
	if (not plain_brief_txt.is_empty()) and _martin_brief_auto_shown_quarter != st.quarter_index:
		_martin_brief_auto_shown_quarter = st.quarter_index
		_open_martin_brief_overlay()
		return
	_proceed_after_morning_paper()


func _on_martin_brief_closed() -> void:
	var st = session.get_state()
	if st.phase == SimConst.PHASE_MORNING_PAPER:
		_proceed_after_morning_paper()
	else:
		close_focus()


func _update_budget_readout() -> void:
	var total: float = 0.0
	var war_v: float = 0.0
	var ind_v: float = 0.0
	var ral_v: float = 0.0
	var civ_v: float = 0.0
	var ber_v: float = 0.0
	for key in _budget_sliders.keys():
		var sl: HSlider = _budget_sliders[key]
		total += sl.value
		(_budget_val_labels[key] as Label).text = "%.0f%%" % sl.value
		if key == "WAR":
			war_v = sl.value
		elif key == "IND":
			ind_v = sl.value
		elif key == "RAL":
			ral_v = sl.value
		elif key == "CIV":
			civ_v = sl.value
		elif key == "BER":
			ber_v = sl.value
		if _budget_dept_hint_labels.has(key):
			(_budget_dept_hint_labels[key] as Label).text = session.get_budget_dept_hint(str(key), sl.value)

	var st = session.get_state()
	var est_ind_tons: float = st.heavy_ind_cap * (ind_v / 100.0)
	var civil_factor: float = (civ_v / 100.0) / float(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS["CIVIL"])
	var est_civil_alloc: float = min(st.civil_goods, st.civil_goods * civil_factor)
	var est_ration: float = EconomyScript.calc_ration_rate(est_civil_alloc, st.civil_need_base, st.season_key)
	var est_fam_exp: float = EconomyScript.calc_family_expense_rm(st.family_size_coeff, st.season_key, est_ration, st.last_inflation_index)

	var res_baseline_pct: float = SimConst.BUDGET_RESERVE_BASELINE_RATIO * 100.0
	var res_v: float = ral_v + ber_v
	var ral_eff_txt: String = "超額併入機動儲備" if (res_v > res_baseline_pct and ral_v > 10.0) else "幹線運力與基建"
	var ber_eff_txt: String = "超額併入機動儲備" if (res_v > res_baseline_pct and ber_v > 10.0) else "市政日常與防空"

	if _budget_effect_labels.has("WAR"):
		var war_eff_lbl: Label = _budget_effect_labels["WAR"]
		if war_v < SimConst.BUDGET_WAR_REDLINE_RATIO * 100.0:
			war_eff_lbl.text = "未達底線 30%"
		elif war_v >= SimConst.BUDGET_WAR_HIGH_RATIO * 100.0:
			war_eff_lbl.text = "達背書線 40%"
		else:
			war_eff_lbl.text = "符合底線"
	if _budget_effect_labels.has("IND"):
		(_budget_effect_labels["IND"] as Label).text = "本季重工產能 %.0f 萬噸" % est_ind_tons
	if _budget_effect_labels.has("RAL"):
		(_budget_effect_labels["RAL"] as Label).text = ral_eff_txt
	if _budget_effect_labels.has("CIV"):
		var civ_eff_lbl: Label = _budget_effect_labels["CIV"]
		if est_fam_exp > SimConst.QUARTERLY_SALARY_RM:
			civ_eff_lbl.text = "須動用家底"
			ThemeScript.apply_label_style(civ_eff_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
		else:
			civ_eff_lbl.text = "尚餘 %.0f 馬克" % (SimConst.QUARTERLY_SALARY_RM - est_fam_exp)
			ThemeScript.apply_label_style(civ_eff_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	if _budget_effect_labels.has("BER"):
		(_budget_effect_labels["BER"] as Label).text = ber_eff_txt

	if _budget_conseq_labels.has("WAR"):
		var ledger_war_lbl: Label = _budget_conseq_labels["WAR"]
		if war_v < 30.0:
			ledger_war_lbl.text = "低於軍方底線 30%，陸軍總司令部將發函質詢"
			ThemeScript.apply_label_style(ledger_war_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
		elif war_v >= 40.0:
			ledger_war_lbl.text = "超出軍方預期，軍需部門將予以背書"
			ThemeScript.apply_label_style(ledger_war_lbl, ThemeScript.FONT_META, ThemeScript.STAMP_APPROVE, false, true)
		else:
			ledger_war_lbl.text = "符合軍方基本配額，本季暫無異議"
			ThemeScript.apply_label_style(ledger_war_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	if _budget_conseq_labels.has("IND"):
		var ledger_ind_lbl: Label = _budget_conseq_labels["IND"]
		if ind_v < 25.0:
			ledger_ind_lbl.text = "低於四年計畫署底線，工業部門將遞交抗議"
			ThemeScript.apply_label_style(ledger_ind_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
		elif ind_v > 30.0:
			var ind_bonus_b: float = clamp(round(((ind_v - 30.0) / 5.0) * SimConst.BUDGET_IND_TAX_BONUS_PER_5PCT_B * 10.0) / 10.0, 0.0, SimConst.BUDGET_IND_TAX_BONUS_CAP_B)
			ledger_ind_lbl.text = "擴產帶動下季常規稅收增加約 %.1f 億馬克" % ind_bonus_b
			ThemeScript.apply_label_style(ledger_ind_lbl, ThemeScript.FONT_META, ThemeScript.STAMP_APPROVE, false, true)
		else:
			ledger_ind_lbl.text = "維持既定產能配額，稅收按原表進帳"
			ThemeScript.apply_label_style(ledger_ind_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	if _budget_conseq_labels.has("CIV"):
		var ledger_civ_lbl: Label = _budget_conseq_labels["CIV"]
		var civ_txt: String = "市面官價配給 %.0f%%，自家預估開銷 %.0f 馬克，季薪 %.0f 馬克" % [est_ration * 100.0, est_fam_exp, SimConst.QUARTERLY_SALARY_RM]
		if est_fam_exp > SimConst.QUARTERLY_SALARY_RM:
			ledger_civ_lbl.text = civ_txt + "，將動用家底"
			ThemeScript.apply_label_style(ledger_civ_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
		else:
			ledger_civ_lbl.text = civ_txt
			ThemeScript.apply_label_style(ledger_civ_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	if _budget_conseq_labels.has("RESERVE"):
		var ledger_res_lbl: Label = _budget_conseq_labels["RESERVE"]
		if res_v > res_baseline_pct:
			var res_cash_b: float = clamp(round(((res_v - res_baseline_pct) / 5.0) * SimConst.BUDGET_RESERVE_CASH_PER_5PCT_B * 10.0) / 10.0, 0.0, SimConst.BUDGET_RESERVE_CASH_CAP_B)
			ledger_res_lbl.text = "鐵路 + 內政合計 %.0f%%，逾 20%% 基準：本季機動儲備調撥 +%.1f 億馬克" % [res_v, res_cash_b]
			ThemeScript.apply_label_style(ledger_res_lbl, ThemeScript.FONT_META, ThemeScript.STAMP_APPROVE, false, true)
		else:
			ledger_res_lbl.text = "鐵路 + 內政合計 %.0f%%，未逾 20%% 基準：本季無額外機動儲備調撥" % res_v
			ThemeScript.apply_label_style(ledger_res_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)

	var balanced: bool = abs(total - 100.0) <= SimConst.BUDGET_SUM_TOLERANCE_PCT
	if _budget_hint_lbl != null:
		if balanced:
			_budget_hint_lbl.text = "合計 %.0f%%　可以簽發" % total
			ThemeScript.apply_label_style(_budget_hint_lbl, ThemeScript.FONT_MONO, ThemeScript.STAMP_APPROVE, true)
		else:
			var diff: float = 100.0 - total
			_budget_hint_lbl.text = "合計 %.0f%%　尚差 %+.0f%%" % [total, diff]
			ThemeScript.apply_label_style(_budget_hint_lbl, ThemeScript.FONT_MONO, ThemeScript.RED_PENCIL_LINE, true)
	if _budget_fill_btn != null:
		_budget_fill_btn.disabled = balanced
	if _budget_submit_btn != null:
		_budget_submit_btn.disabled = not balanced


func _on_budget_fill_remaining() -> void:
	var other: float = 0.0
	for key in _budget_sliders.keys():
		if key != "BER":
			other += (_budget_sliders[key] as HSlider).value
	var target: float = clamp(100.0 - other, 0.0, 60.0)
	if _budget_sliders.has("BER"):
		(_budget_sliders["BER"] as HSlider).value = target
	_update_budget_readout()


func _on_budget_reset_defaults() -> void:
	for key in _budget_sliders.keys():
		var def_v: float = float(_budget_dept_baselines.get(key, 20.0))
		(_budget_sliders[key] as HSlider).value = def_v
	_update_budget_readout()


func _on_budget_submitted() -> void:
	var pcts: Dictionary = {}
	for key in _budget_sliders.keys():
		pcts[key] = (_budget_sliders[key] as HSlider).value
	var res: Dictionary = session.submit_five_dept_budget(pcts)
	if bool(res.get("ok", false)):
		_show_focus_view(_filing_overlay)
		_sync_all_visuals()
	else:
		_show_toast("五項合計須為 100%")


func _on_filing_completed() -> void:
	var res: Dictionary = session.complete_morning_filing()
	if bool(res.get("ok", false)):
		var st = session.get_state()
		if st.quarter_index == 1 and not bool(st.flags.get("Q1_HANDOVER_INTRO_SHOWN", false)):
			session.mark_handover_intro_shown()
			_show_focus_view(_handover_intro_overlay)
		else:
			close_focus()
			_show_toast("公文已送入收件木盤")
	_sync_all_visuals()


func _on_stop_1800_pressed() -> void:
	var res: Dictionary = session.stop_at_1800()
	if bool(res.get("ok", false)):
		_ledger_overlay.reset_inputs()
		_ledger_overlay.open_for_session(session, "settle")
		_show_focus_view(_ledger_overlay)
		_sync_all_visuals()


func _on_overtime_pressed() -> void:
	var res: Dictionary = session.continue_overtime()
	if bool(res.get("ok", false)):
		close_focus()
		_show_toast("已留守加班")
		_sync_all_visuals()


func _on_apply_poison_requested(issue_debt_b: float, defer_amount_b: float, req_civil_tons: float) -> void:
	var res: Dictionary = session.apply_settlement_poison(issue_debt_b, defer_amount_b, req_civil_tons)
	if not bool(res.get("ok", false)):
		_show_toast("調節額度超出上限")
		return
	_ledger_overlay.reset_inputs()
	_ledger_overlay.refresh_from_session(session)
	_show_toast("已寫入帝國總務帳簿")
	_sync_all_visuals()


func _on_finalize_ledger_requested() -> void:
	var res: Dictionary = session.finalize_ledger_settlement()
	if not bool(res.get("ok", false)):
		_show_toast("明帳尚有赤字")
		return
	if session.get_state().quarter_index == 1:
		session.mark_tutorial_completed()
	if session.get_state().phase == SimConst.PHASE_BERLIN_NIGHT:
		_berlin_night_overlay.show_night_choices(session)
		_show_focus_view(_berlin_night_overlay)
	else:
		_berlin_night_overlay.show_quarter_receipt(session)
		_show_focus_view(_berlin_night_overlay)
	_sync_all_visuals()


func _hide_transient_banners() -> void:
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	if _toast_panel != null:
		_toast_panel.visible = false
	if _clock_feedback_tween != null and _clock_feedback_tween.is_valid():
		_clock_feedback_tween.kill()
	if _clock_feedback_panel != null:
		_clock_feedback_panel.visible = false


func _on_advance_next_quarter() -> void:
	var res: Dictionary = session.advance_to_next_quarter()
	if not bool(res.get("ok", false)):
		_show_toast("尚無下一季資料")
		return
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.queue_free()
	_open_cards.clear()
	_selected_doc_id = ""
	_last_desk_doc_id = ""
	_pending_stamp_target_doc = ""
	if _phone_memo_prop != null:
		_phone_memo_prop.set_unread_highlight(false)
	_red_pencil_overlay.clear_evidence_links()
	_last_synced_clock_minutes = session.get_state().clock_minutes
	_hide_transient_banners()
	_phone_selected_ext = "101"
	_selected_notice_idx = 0
	_martin_brief_auto_shown_quarter = -1
	_refresh_quarter_ui()
	set_camera_view(false, true)
	close_focus()
	_sync_all_visuals()
	_show_focus_view(_morning_paper_overlay)


func _on_night_choice_selected(choice_id: String) -> void:
	var choice_data: Dictionary = session.get_night_choice_data(choice_id)
	if not choice_data.is_empty():
		_berlin_night_overlay.show_night_dialogue(session, choice_data)
		_sync_all_visuals()


func _on_night_option_selected(choice_id: String, option_id: String) -> void:
	var res: Dictionary = session.commit_night_dialogue_choice(choice_id, option_id)
	if bool(res.get("ok", false)):
		_berlin_night_overlay.show_night_round3_outcome(session, res)
		_sync_all_visuals()


func _on_restart_quarter() -> void:
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.queue_free()
	_open_cards.clear()
	_selected_doc_id = ""
	_last_desk_doc_id = ""
	_pending_stamp_target_doc = ""
	if _phone_memo_prop != null:
		_phone_memo_prop.set_unread_highlight(false)
	_red_pencil_overlay.clear_evidence_links()
	_martin_brief_auto_shown_quarter = -1
	session = SessionScript.new()
	session.mark_prologue_seen()
	session.mark_onboarding_briefing_done()
	_last_synced_clock_minutes = session.get_state().clock_minutes
	if _clock_feedback_panel != null:
		_clock_feedback_panel.visible = false
	_refresh_quarter_ui()
	set_camera_view(false, true)
	close_focus()
	_sync_all_visuals()
	_show_focus_view(_morning_paper_overlay)


func _on_save_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.save_slot(slot_id, session.save_state_dict())
	if bool(res.get("ok", false)):
		_save_load_overlay.refresh_slots()
		_show_toast("已歸檔至檔案槽 %d" % slot_id)
	else:
		_show_toast("存檔失敗")


func _on_load_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.load_slot(slot_id)
	if not bool(res.get("ok", false)):
		_show_toast("讀取失敗")
		return
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.queue_free()
	_open_cards.clear()
	_selected_doc_id = ""
	_last_desk_doc_id = ""
	_pending_stamp_target_doc = ""
	if _phone_memo_prop != null:
		_phone_memo_prop.set_unread_highlight(false)
	_red_pencil_overlay.clear_evidence_links()
	session.load_state_dict(res.get("state", {}))
	_last_synced_clock_minutes = session.get_state().clock_minutes
	if _clock_feedback_panel != null:
		_clock_feedback_panel.visible = false
	_refresh_quarter_ui()
	_save_opened_from_sys = false
	_save_load_overlay.visible = false
	_sys_menu_open = false
	_system_menu_overlay.visible = false
	close_focus()
	_sync_all_visuals()
	_show_toast("已讀取檔案槽 %d" % slot_id)


func _on_delete_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.delete_slot(slot_id)
	if bool(res.get("ok", false)):
		_save_load_overlay.refresh_slots()
		_show_toast("已清除檔案槽 %d" % slot_id)


func _sync_all_visuals() -> void:
	var st = session.get_state()
	var mins: int = st.clock_minutes
	var prev_mins: int = _last_synced_clock_minutes
	var delta_min: int = mins - prev_mins
	var should_anim_clock: bool = delta_min > 0
	_last_synced_clock_minutes = mins
	var clock_str: String = session.get_clock_label()
	if _head_up_backdrop != null:
		_head_up_backdrop.set_environment(mins, st.last_ration_rate)
	if _desk_backdrop != null:
		_desk_backdrop.set_clock_minutes(mins)
	if _clock_prop != null:
		_clock_prop.set_clock_minutes(mins, clock_str, should_anim_clock)
	if _pocket_watch_prop != null:
		_pocket_watch_prop.set_clock_minutes(mins, clock_str, should_anim_clock)
		_pocket_watch_prop.set_highlight_cue(mins >= SimConst.WORKDAY_END_MIN and st.phase == SimConst.PHASE_DESK_REVIEW)
	if _lindner_gift_prop != null:
		var gift_info: Dictionary = st.desk_gifts.get("LINDNER_CIGAR_BOX", {})
		_lindner_gift_prop.visible = (str(gift_info.get("status", "")) == "ON_DESK")
	if should_anim_clock:
		_show_clock_advance_feedback(prev_mins, mins, delta_min)
	if _notice_board_prop != null:
		_notice_board_prop.set_notices(_collect_notices())
	if _phone_memo_prop != null:
		_phone_memo_prop.set_memo_count(st.phone_memos.size())
	_refresh_incoming_call_indicators()
	_refresh_martin_sticky_notes()

	var pending_ids: Array[String] = []
	var stamped_ids: Array[String] = []
	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = st.document_states.get(doc_id, {})
		if str(ds.get("status", "PENDING")) == "STAMPED":
			stamped_ids.append(doc_id)
		else:
			pending_ids.append(doc_id)
	if _pending_tray_prop != null:
		_pending_tray_prop.set_documents(pending_ids)
		_pending_tray_prop.set_highlight_cue(st.phase == SimConst.PHASE_DESK_REVIEW and not pending_ids.is_empty())
	if _stamped_tray_prop != null:
		_stamped_tray_prop.set_documents(stamped_ids)
	if _paper_prop != null:
		_paper_prop.set_highlight_cue(st.phase == SimConst.PHASE_MORNING_PAPER)
	if _martin_brief_note_prop != null:
		var pb_now: String = str((session.get_quarter_data().get("morning_paper", {}) as Dictionary).get("plain_brief", ""))
		_martin_brief_note_prop.visible = not pb_now.is_empty()
	if _ledger_prop != null:
		_ledger_prop.set_highlight_cue(st.phase == SimConst.PHASE_LEDGER_SETTLEMENT or (st.phase == SimConst.PHASE_DESK_REVIEW and pending_ids.is_empty()))
	for cid in _open_cards.keys():
		var card_obj: PaperCardScript = _open_cards[cid]
		if not is_instance_valid(card_obj) or card_obj.is_archive:
			continue
		var cds: Dictionary = st.document_states.get(str(cid), {})
		if bool(cds.get("verified_clean", false)):
			card_obj.show_verified_clean(str(cds.get("verified_clean_summary", "")))
		if bool(cds.get("evidence_found", false)) or bool(cds.get("seal_exemption_checked", false)):
			card_obj.show_evidence_summary(str(cds.get("evidence_summary", "")))
		var c_dep_conc: String = str(cds.get("deputy_audit_conclusion", ""))
		if not c_dep_conc.is_empty():
			card_obj.show_deputy_audit_conclusion(c_dep_conc)
	_refresh_desk_treasury_strip()
	_evaluate_tutorial_coach()


func _format_treasury_b(val: float) -> String:
	var clean_v: float = 0.0 if abs(val) < 0.001 else val
	return ("%.0f 億" % clean_v) if abs(clean_v - round(clean_v)) < 0.001 else ("%.1f 億" % clean_v)


func _format_signed_treasury_b(val: float) -> String:
	if abs(val) < 0.001:
		return "0 億"
	var body: String = _format_treasury_b(val)
	return ("+" + body) if val > 0.0 else body


func _get_stamp_preview_prefix(stamp_type: String) -> String:
	if stamp_type == SimConst.STAMP_APPROVE:
		return "核准後"
	if stamp_type == SimConst.STAMP_REDUCE:
		return "核減後"
	if stamp_type == SimConst.STAMP_REJECT:
		return "駁回後"
	if stamp_type == SimConst.STAMP_PROSECUTE:
		return "移送後"
	if stamp_type == SimConst.STAMP_GREY_PEN:
		return "灰筆後"
	return "落章後"


func _sync_stamp_preview_highlight() -> void:
	for s_id in _stamp_buttons.keys():
		var btn: PropsScript.StampToolButton = _stamp_buttons[s_id]
		if is_instance_valid(btn):
			btn.set_previewed(str(s_id) == _preview_stamp_id)


func _set_preview_stamp(stamp_id: String) -> void:
	_preview_stamp_id = stamp_id
	_sync_stamp_preview_highlight()
	_refresh_desk_treasury_strip()


func _clear_preview_stamp() -> void:
	_preview_stamp_id = ""
	_sync_stamp_preview_highlight()
	_refresh_desk_treasury_strip()


func _refresh_desk_treasury_strip() -> void:
	if _calc_sheet == null or session == null:
		return
	var target_doc: String = _selected_doc_id
	if target_doc.is_empty() or (not _open_cards.has(target_doc)) or (_open_cards[target_doc] as PaperCardScript).is_archive:
		target_doc = _resolve_stamp_target_doc_id()
	var snap: Dictionary = session.get_desk_treasury_snapshot(target_doc, _preview_stamp_id)
	var carryover_b: float = float(snap.get("carryover_b", 0.0))
	var regular_b: float = float(snap.get("regular_inflow_b", 0.0))
	var reserve_b: float = float(snap.get("reserve_cash_b", 0.0))
	var levy_b: float = float(snap.get("special_levy_b", 0.0))
	var forfeit_b: float = float(snap.get("forfeiture_b", 0.0))
	var reversal_b: float = float(snap.get("reversal_b", 0.0))
	var allocated_b: float = float(snap.get("allocated_b", 0.0))
	var balance_b: float = float(snap.get("balance_b", 0.0))

	if abs(carryover_b) < 0.001:
		_ledger_calc_carry_lbl.text = "0.0 億"
		ThemeScript.apply_label_style(_ledger_calc_carry_lbl, ThemeScript.FONT_META, ThemeScript.INK_MUTED, true, true)
	else:
		_ledger_calc_carry_lbl.text = "%+.1f 億" % carryover_b
		ThemeScript.apply_label_style(_ledger_calc_carry_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY if carryover_b > 0.0 else ThemeScript.STAMP_REJECT, true, true)

	_ledger_calc_reg_lbl.text = "+%.1f 億" % regular_b

	_calc_reserve_row.visible = reserve_b > 0.001
	if _calc_reserve_row.visible:
		_ledger_calc_reserve_lbl.text = "+%.1f 億" % reserve_b

	_calc_levy_row.visible = levy_b > 0.001
	if _calc_levy_row.visible:
		_ledger_calc_levy_lbl.text = "+%.1f 億" % levy_b

	_calc_forfeit_row.visible = forfeit_b > 0.001
	if _calc_forfeit_row.visible:
		_ledger_calc_forfeit_lbl.text = "+%.1f 億" % forfeit_b

	_calc_reversal_row.visible = reversal_b > 0.001
	if _calc_reversal_row.visible:
		_ledger_calc_reversal_lbl.text = "-%.1f 億" % reversal_b

	_ledger_calc_alloc_lbl.text = "0.0 億" if abs(allocated_b) < 0.001 else ("-%.1f 億" % allocated_b)

	var has_preview: bool = bool(snap.get("has_preview", false))
	var disp_balance_b: float = balance_b
	if has_preview:
		var p_type: String = str(snap.get("preview_stamp_type", ""))
		var p_add: float = float(snap.get("preview_add_b", 0.0))
		var p_forf: float = float(snap.get("preview_forfeiture_b", 0.0))
		disp_balance_b = float(snap.get("preview_balance_b", balance_b))
		var p_col: Color = ThemeScript.RED_PENCIL_LINE
		if p_type == SimConst.STAMP_APPROVE or p_type == SimConst.STAMP_REDUCE:
			_ledger_calc_preview_key_lbl.text = "此案將撥"
			_ledger_calc_preview_val_lbl.text = "-%.1f 億" % p_add
		elif p_type == SimConst.STAMP_REJECT:
			_ledger_calc_preview_key_lbl.text = "此案處置"
			_ledger_calc_preview_val_lbl.text = "停撥"
			p_col = ThemeScript.INK_SECONDARY
		elif p_type == SimConst.STAMP_PROSECUTE:
			if p_forf > 0.001:
				_ledger_calc_preview_key_lbl.text = "此案停撥，查封罰沒"
				_ledger_calc_preview_val_lbl.text = "+%.1f 億" % p_forf
				p_col = ThemeScript.STAMP_APPROVE
			else:
				_ledger_calc_preview_key_lbl.text = "此案處置"
				_ledger_calc_preview_val_lbl.text = "停撥"
				p_col = ThemeScript.INK_SECONDARY
		elif p_type == SimConst.STAMP_GREY_PEN:
			_ledger_calc_preview_key_lbl.text = "此案將撥"
			if p_add <= 0.001:
				_ledger_calc_preview_val_lbl.text = "停撥"
				p_col = ThemeScript.INK_SECONDARY
			else:
				_ledger_calc_preview_val_lbl.text = "-%.1f 億" % p_add
		ThemeScript.apply_label_style(_ledger_calc_preview_key_lbl, ThemeScript.FONT_META, p_col, false, true)
		ThemeScript.apply_label_style(_ledger_calc_preview_val_lbl, ThemeScript.FONT_META, p_col, true, true)
		_calc_preview_row.visible = true
		_ledger_calc_total_key_lbl.text = "預計結餘"
	else:
		_calc_preview_row.visible = false
		_ledger_calc_total_key_lbl.text = "目前結餘"

	if disp_balance_b < -0.001:
		_calc_total_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#6B1F1C"), ThemeScript.RED_PENCIL_LINE, 2, 10, 3))
		_ledger_calc_total_val_lbl.text = "赤字 -%.1f 億" % abs(disp_balance_b)
		ThemeScript.apply_label_style(_ledger_calc_total_val_lbl, ThemeScript.FONT_META, Color("#F4EBE0"), true, true)
	elif abs(disp_balance_b) < 0.001:
		_calc_total_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#2D4739"), ThemeScript.BRASS_PRIMARY, 2, 10, 3))
		_ledger_calc_total_val_lbl.text = "0.0 億"
		ThemeScript.apply_label_style(_ledger_calc_total_val_lbl, ThemeScript.FONT_META, Color("#E5ECCE"), true, true)
	else:
		_calc_total_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#2D4739"), ThemeScript.BRASS_PRIMARY, 2, 10, 3))
		_ledger_calc_total_val_lbl.text = "+%.1f 億" % disp_balance_b
		ThemeScript.apply_label_style(_ledger_calc_total_val_lbl, ThemeScript.FONT_META, Color("#E5ECCE"), true, true)

	if _stamp_hover_hint_panel != null and _narrative_stamp_hint_lbl != null:
		if _preview_stamp_id == SimConst.STAMP_PROSECUTE:
			var target_ds: Dictionary = session.get_state().document_states.get(target_doc, {}) if not target_doc.is_empty() else {}
			if bool(target_ds.get("evidence_found", false)):
				_narrative_stamp_hint_lbl.text = "本案已附鐵證：停撥並移送審計院，立案後查封罰沒，本官免責"
			else:
				_narrative_stamp_hint_lbl.text = "本案尚無鐵證：停撥並移送審計院將遭退件並記失職，建議先查證"
			_stamp_hover_hint_panel.visible = true
		else:
			_stamp_hover_hint_panel.visible = false


func _show_toast(msg: String) -> void:
	if _toast_panel == null or _toast_lbl == null:
		return
	_toast_lbl.text = msg
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_trans(Tween.TRANS_CUBIC)
	_toast_tween.set_ease(Tween.EASE_OUT)
	_toast_tween.tween_interval(1.8)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.45)
	_toast_tween.tween_callback(func() -> void: _toast_panel.visible = false)


func _show_clock_advance_feedback(from_min: int, to_min: int, delta_min: int) -> void:
	if _clock_feedback_panel == null or _clock_feedback_lbl == null or delta_min <= 0:
		return
	var msg: String = SessionScript.format_clock_delta(delta_min)
	if msg.is_empty():
		return
	_clock_feedback_lbl.text = msg
	_clock_feedback_panel.visible = true
	_clock_feedback_panel.modulate.a = 1.0
	if _clock_feedback_icon != null:
		_clock_feedback_icon.animate_minutes(from_min, to_min)
	if _clock_feedback_tween != null and _clock_feedback_tween.is_valid():
		_clock_feedback_tween.kill()
	_clock_feedback_tween = create_tween()
	_clock_feedback_tween.set_trans(Tween.TRANS_CUBIC)
	_clock_feedback_tween.set_ease(Tween.EASE_OUT)
	_clock_feedback_tween.tween_interval(1.35)
	_clock_feedback_tween.tween_property(_clock_feedback_panel, "modulate:a", 0.0, 0.45)
	_clock_feedback_tween.tween_callback(func() -> void: _clock_feedback_panel.visible = false)


func _parse_capture_arg() -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-stage36="):
			return arg.substr("--capture-stage36=".length())
		if arg.begins_with("--capture-stage35="):
			return arg.substr("--capture-stage35=".length())
	return ""


func _wait_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw


func _save_shot(dir_path: String, file_name: String) -> void:
	await _wait_frames(3)
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(dir_path.path_join(file_name))


func _snap_focus_opaque(target: CanvasItem) -> void:
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	target.modulate.a = 1.0


func _run_visual_capture(target_dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(target_dir)

	var pro_pages: Array = session.get_prologue_pages()
	_show_focus_view(_prologue_overlay)
	_prologue_overlay.start_prologue(pro_pages, str(session.get_quarter_data().get("prologue", {}).get("title", "上任第一晨")))
	_snap_focus_opaque(_prologue_overlay)
	_prologue_overlay.snap_opaque()
	await _save_shot(target_dir, "00_prologue.png")
	session.mark_prologue_seen()

	_show_focus_view(_morning_paper_overlay)
	_snap_focus_opaque(_morning_paper_overlay)
	await _save_shot(target_dir, "03_morning_paper.png")

	var briefing_lines: Array = session.get_martin_budget_briefing()
	_show_focus_view(_martin_briefing_overlay)
	_martin_briefing_overlay.start_briefing(briefing_lines)
	_snap_focus_opaque(_martin_briefing_overlay)
	_martin_briefing_overlay.snap_opaque()
	_martin_briefing_overlay.advance_line()
	_martin_briefing_overlay.snap_opaque()
	_martin_briefing_overlay.advance_line()
	_martin_briefing_overlay.snap_opaque()
	await _save_shot(target_dir, "19_martin_briefing.png")
	session.mark_onboarding_briefing_done()

	session.complete_morning_paper()
	_show_focus_view(_budget_overlay)
	_snap_focus_opaque(_budget_overlay)
	await _save_shot(target_dir, "04_budget_alloc.png")

	session.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	session.complete_morning_filing()
	session.mark_tutorial_completed()
	close_focus()
	set_camera_view(true, true)
	_sync_all_visuals()
	await _save_shot(target_dir, "01_head_up_view.png")

	set_camera_view(false, true)
	_sync_all_visuals()
	await _save_shot(target_dir, "02_desk_view.png")

	open_ledger_book("handover")
	_snap_focus_opaque(_ledger_overlay)
	await _save_shot(target_dir, "05_ledger_handover.png")

	open_ledger_book("books")
	_snap_focus_opaque(_ledger_overlay)
	await _save_shot(target_dir, "06_ledger_four_books.png")

	open_family_photo(true)
	_snap_focus_opaque(_family_photo_overlay)
	await _save_shot(target_dir, "07_family_photo_back.png")

	_phone_selected_ext = "102"
	open_phone_dialogue()
	_snap_focus_opaque(_phone_overlay)
	_sync_all_visuals()
	await _save_shot(target_dir, "10_phone_and_contact_card.png")
	session.call_phone("102", SimConst.PHONE_102_DISPATCH_CHOICE_ID)
	_sync_all_visuals()

	_refresh_drawer_detail()
	_show_focus_view(_desk_drawer_overlay)
	_snap_focus_opaque(_desk_drawer_overlay)
	await _save_shot(target_dir, "11_desk_drawer.png")

	open_desk_document("RFM-1938-IND-004")
	_ensure_archive_card_on_desk("RFM-1937-IND-001", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var ind_card: PaperCardScript = _open_cards.get("RFM-1938-IND-004", null)
	var arch_card: PaperCardScript = _open_cards.get("RFM-1937-IND-001", null)
	if ind_card != null and arch_card != null:
		ind_card.position = Vector2(90, 42)
		arch_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var cmp_res: Dictionary = session.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
		if bool(cmp_res.get("found_flaw", false)):
			ind_card.show_evidence_summary(str(cmp_res.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(ind_card, "cracking_pipe_unit_price", arch_card, "cracking_pipe_unit_price")
	_sync_all_visuals()
	await _save_shot(target_dir, "09_dossier_review_stamps.png")

	open_desk_document("RFM-1938-BER-002")
	_ensure_archive_card_on_desk("RFM-1938-IND-004-A", true)
	var ber_card: PaperCardScript = _open_cards.get("RFM-1938-BER-002", null)
	var note_card: PaperCardScript = _open_cards.get("RFM-1938-IND-004-A", null)
	if ind_card != null and ber_card != null and note_card != null:
		ind_card.position = Vector2(180, 46)
		ber_card.position = Vector2(460, 110)
		note_card.position = Vector2(820, 160)
		ber_card.move_to_front()
		_select_doc("RFM-1938-BER-002")
	await _wait_frames(3)
	await _save_shot(target_dir, "14_overlapping_cards.png")
	collapse_paper_card("RFM-1938-IND-004-A")

	session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	if ind_card != null:
		ind_card.show_stamp_imprint(SimConst.STAMP_REDUCE, 28.0, 6.0, false)
	if ber_card != null:
		ber_card.show_stamp_imprint(SimConst.STAMP_APPROVE, 6.0, 0.0, false)
	open_dossier_review()
	_snap_focus_opaque(_dossier_overlay)
	if ind_card != null and ber_card != null:
		ind_card.position = Vector2(96, 46)
		ber_card.position = Vector2(740, 46)
	_show_clock_advance_feedback(150, 210, 60)
	if _clock_feedback_tween != null and _clock_feedback_tween.is_valid():
		_clock_feedback_tween.kill()
	_clock_feedback_panel.modulate.a = 1.0
	await _save_shot(target_dir, "22_stamped_badges.png")
	open_notice_board()
	_snap_focus_opaque(_notice_board_overlay)
	_sync_all_visuals()
	await _save_shot(target_dir, "08_notice_board.png")

	session.stop_at_1800()
	_ledger_overlay.reset_inputs()
	_ledger_overlay.open_for_session(session, "settle")
	_show_focus_view(_ledger_overlay)
	_snap_focus_opaque(_ledger_overlay)
	_sync_all_visuals()
	await _save_shot(target_dir, "12_ledger_settlement.png")

	session.apply_settlement_poison(18.0, 0.0, 0.0)
	session.finalize_ledger_settlement()
	_berlin_night_overlay.show_night_choices(session)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_sync_all_visuals()
	await _save_shot(target_dir, "13_berlin_night.png")

	var home_data: Dictionary = session.get_night_choice_data("HOME_DINNER")
	_berlin_night_overlay.show_night_dialogue(session, home_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	await _wait_frames(3)
	await _save_shot(target_dir, "15_berlin_night_dialogue_r1.png")

	var r3_res: Dictionary = session.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	if bool(r3_res.get("ok", false)):
		_berlin_night_overlay.show_night_round3_outcome(session, r3_res)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	await _wait_frames(3)
	await _save_shot(target_dir, "16_berlin_night_dialogue_r3.png")

	var cafe_data: Dictionary = session.get_night_choice_data("BECKER_CAFE")
	_berlin_night_overlay.show_night_dialogue(session, cafe_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	await _wait_frames(3)
	await _save_shot(target_dir, "18_berlin_night_cafe.png")

	_berlin_night_overlay.show_quarter_receipt(session)
	_berlin_night_overlay.snap_opaque()
	await _wait_frames(2)
	await _save_shot(target_dir, "17_quarter_receipt.png")

	session.get_state().mark_ledger_falsified()
	var home_grey_data: Dictionary = session.get_night_choice_data("HOME_DINNER")
	_berlin_night_overlay.show_night_dialogue(session, home_grey_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	await _wait_frames(3)
	await _save_shot(target_dir, "20_dinner_grey_georg.png")

	var unprov_sess := SessionScript.new()
	unprov_sess.complete_morning_paper()
	unprov_sess.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	unprov_sess.complete_morning_filing()
	session = unprov_sess
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var c_old: PaperCardScript = _open_cards[id]
		if is_instance_valid(c_old):
			c_old.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	open_desk_document("RFM-1938-IND-004")
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	_execute_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	if _clock_feedback_tween != null and _clock_feedback_tween.is_valid():
		_clock_feedback_tween.kill()
	_clock_feedback_panel.modulate.a = 1.0
	_clock_feedback_panel.visible = true
	if _open_cards.has("RFM-1938-IND-004"):
		(_open_cards["RFM-1938-IND-004"] as PaperCardScript).position = Vector2(96, 42)
	await _save_shot(target_dir, "21_unproven_prosecute_and_clock.png")
	_selected_notice_idx = 1
	open_notice_board()
	_snap_focus_opaque(_notice_board_overlay)
	await _save_shot(target_dir, "23_notice_unproven_warning.png")

	var tut_sess := SessionScript.new()
	tut_sess.mark_prologue_seen()
	tut_sess.mark_onboarding_briefing_done()
	tut_sess.complete_morning_paper()
	tut_sess.submit_five_dept_budget({"WAR": 30, "IND": 25, "RAL": 10, "CIV": 25, "BER": 10})
	tut_sess.complete_morning_filing()
	session = tut_sess
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var c_t: PaperCardScript = _open_cards[id]
		if is_instance_valid(c_t):
			c_t.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_refresh_quarter_ui()
	open_desk_document("RFM-1938-IND-004")
	_ensure_archive_card_on_desk("RFM-1937-IND-001", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	if _open_cards.has("RFM-1938-IND-004"):
		(_open_cards["RFM-1938-IND-004"] as PaperCardScript).position = Vector2(90, 18)
	if _open_cards.has("RFM-1937-IND-001"):
		(_open_cards["RFM-1937-IND-001"] as PaperCardScript).position = Vector2(820, 28)
	_hide_transient_banners()
	await _wait_frames(3)
	_evaluate_tutorial_coach()
	if _tutorial_coach != null:
		_tutorial_coach.snap_opaque()
	await _save_shot(target_dir, "24_q1_tutorial_desk.png")

	session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	_ledger_overlay.reset_inputs()
	_ledger_overlay.open_for_session(session, "settle")
	_show_focus_view(_ledger_overlay)
	_snap_focus_opaque(_ledger_overlay)
	_sync_all_visuals()
	_hide_transient_banners()
	_evaluate_tutorial_coach()
	if _tutorial_coach != null:
		_tutorial_coach.snap_opaque()
	await _wait_frames(2)
	await _save_shot(target_dir, "25_q1_tutorial_ledger.png")

	session.apply_settlement_poison(18.0, 0.0, 0.0)
	session.finalize_ledger_settlement()
	session.mark_tutorial_completed()
	session.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	_berlin_night_overlay.show_quarter_receipt(session)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _save_shot(target_dir, "26_q1_receipt_next_quarter.png")

	_on_advance_next_quarter()
	_snap_focus_opaque(_morning_paper_overlay)
	_hide_transient_banners()
	await _save_shot(target_dir, "27_q2_morning_paper.png")

	session.complete_morning_paper()
	_show_focus_view(_budget_overlay)
	_snap_focus_opaque(_budget_overlay)
	_hide_transient_banners()
	await _save_shot(target_dir, "28_q2_budget_alloc.png")

	session.submit_five_dept_budget({"WAR": 32, "IND": 24, "RAL": 14, "CIV": 20, "BER": 10})
	session.complete_morning_filing()
	_phone_selected_ext = "102"
	open_phone_dialogue()
	_snap_focus_opaque(_phone_overlay)
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "30_q2_phone_102.png")

	session.call_phone("102", "DISPATCH_RAIL_AUDIT")
	open_desk_document("RFM-1938-RAL-011")
	_ensure_archive_card_on_desk("RFM-1938-RAL-011-A", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var ral_card: PaperCardScript = _open_cards.get("RFM-1938-RAL-011", null)
	var rala_card: PaperCardScript = _open_cards.get("RFM-1938-RAL-011-A", null)
	if ral_card != null and rala_card != null:
		ral_card.position = Vector2(90, 42)
		rala_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var q2_cmp: Dictionary = session.red_pencil_compare("RFM-1938-RAL-011", "special_cars_misc", "RFM-1938-RAL-011-A", "misclassified_detail")
		if bool(q2_cmp.get("found_flaw", false)):
			ral_card.show_evidence_summary(str(q2_cmp.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(ral_card, "special_cars_misc", rala_card, "misclassified_detail")
	_sync_all_visuals()
	if _toast_panel != null:
		_toast_panel.visible = false
	await _save_shot(target_dir, "29_q2_ral_audit_red_pencil.png")

	session.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_REDUCE, {"reduce_amount_b": 1.5})
	session.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	session.apply_settlement_poison(14.5, 0.0, 0.0)
	session.finalize_ledger_settlement()
	var schmidt_data: Dictionary = session.get_night_choice_data("TAVERN_SCHMIDT")
	_berlin_night_overlay.show_night_dialogue(session, schmidt_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "31_q2_night_tavern_schmidt.png")

	var lehmann_data: Dictionary = session.get_night_choice_data("HOSPITAL_LEHMANN")
	_berlin_night_overlay.show_night_dialogue(session, lehmann_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "32_q2_night_hospital_lehmann.png")

	session.commit_night_dialogue_choice("TAVERN_SCHMIDT", "ASK_1923_INFLATION")
	_selected_drawer_item_id = "ITEM_PRICE_INDEX_1936"
	_rebuild_drawer_grid()
	_show_focus_view(_desk_drawer_overlay)
	_snap_focus_opaque(_desk_drawer_overlay)
	_hide_transient_banners()
	await _save_shot(target_dir, "33_q2_drawer_price_index.png")

	_on_advance_next_quarter()
	_snap_focus_opaque(_morning_paper_overlay)
	_hide_transient_banners()
	await _save_shot(target_dir, "34_q3_morning_paper.png")

	session.complete_morning_paper()
	session.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 16, "BER": 10})
	session.complete_morning_filing()
	session.unlock_drawer_item("ITEM_PRICE_INDEX_1936")
	session.get_state().flags["flag_has_price_index_1936"] = true
	open_desk_document("RFM-1938-RAL-018")
	_selected_drawer_item_id = "ITEM_PRICE_INDEX_1936"
	_on_place_drawer_item_on_desk()
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var q3_ral: PaperCardScript = _open_cards.get("RFM-1938-RAL-018", null)
	var q3_idx_card: PaperCardScript = _open_cards.get("ITEM_PRICE_INDEX_1936", null)
	if q3_ral != null and q3_idx_card != null:
		q3_ral.position = Vector2(90, 42)
		q3_idx_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var q3_cmp: Dictionary = session.red_pencil_compare("RFM-1938-RAL-018", "marshalling_surcharge", "ITEM_PRICE_INDEX_1936", "coal_freight_rule")
		if bool(q3_cmp.get("found_flaw", false)):
			q3_ral.show_evidence_summary(str(q3_cmp.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(q3_ral, "marshalling_surcharge", q3_idx_card, "coal_freight_rule")
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "35_q3_price_index_red_pencil.png")

	session.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_APPROVE, {})
	session.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	session.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_REDUCE, {"reduce_amount_b": 2.4})
	session.stop_at_1800()
	var q3_def: float = max(0.0, -session.get_state().cash_rm)
	if q3_def > 0.0:
		session.apply_settlement_poison(q3_def, 0.0, 0.0)
	session.finalize_ledger_settlement()

	var chess_data: Dictionary = session.get_night_choice_data("CHESS_DIETRICH")
	_berlin_night_overlay.show_night_dialogue(session, chess_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "36_q3_night_chess_dietrich.png")

	var beer_data: Dictionary = session.get_night_choice_data("BEERHALL_MARTIN")
	_berlin_night_overlay.show_night_dialogue(session, beer_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "37_q3_night_beerhall_martin.png")

	session.commit_night_dialogue_choice("CHESS_DIETRICH", "ASK_BILL_LEGALITY")
	_on_advance_next_quarter()
	_snap_focus_opaque(_morning_paper_overlay)
	_hide_transient_banners()
	await _save_shot(target_dir, "38_q4_morning_paper.png")

	session.complete_morning_paper()
	session.submit_five_dept_budget({"WAR": 36, "IND": 24, "RAL": 12, "CIV": 16, "BER": 12})
	session.complete_morning_filing()
	close_focus()
	set_camera_view(false, true)
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "39_q4_desk_lindner_gift.png")

	session.pull_archive_doc("RFM-1938-BER-001")
	open_desk_document("RFM-1938-BER-023")
	_ensure_archive_card_on_desk("RFM-1938-BER-001", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var w_card: PaperCardScript = _open_cards.get("RFM-1938-BER-023", null)
	var b_card: PaperCardScript = _open_cards.get("RFM-1938-BER-001", null)
	if w_card != null and b_card != null:
		w_card.position = Vector2(90, 42)
		b_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var q4_cmp: Dictionary = session.red_pencil_compare("RFM-1938-BER-023", "reallocation_claim", "RFM-1938-BER-001", "dedicated_fund_rule")
		if bool(q4_cmp.get("found_flaw", false)):
			w_card.show_evidence_summary(str(q4_cmp.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(w_card, "reallocation_claim", b_card, "dedicated_fund_rule")
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "40_q4_winkler_red_pencil.png")

	session.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_REJECT, {})
	session.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	_ledger_overlay.reset_inputs()
	_ledger_overlay.open_for_session(session, "settle")
	_show_focus_view(_ledger_overlay)
	_snap_focus_opaque(_ledger_overlay)
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "41_q4_ledger_special_levy.png")

	var q4_def: float = max(0.0, -session.get_state().cash_rm)
	if q4_def > 0.0:
		session.apply_settlement_poison(q4_def, 0.0, 0.0)
	session.finalize_ledger_settlement()

	var coal_data: Dictionary = session.get_night_choice_data("HOME_WINTER_COAL")
	_berlin_night_overlay.show_night_dialogue(session, coal_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "42_q4_night_winter_coal_3opts.png")

	var meyer_data: Dictionary = session.get_night_choice_data("PRESS_TAVERN_MEYER")
	_berlin_night_overlay.show_night_dialogue(session, meyer_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "43_q4_night_meyer_tavern.png")

	session.commit_night_dialogue_choice("PRESS_TAVERN_MEYER", "READ_DELETED_PROOF")
	_on_advance_next_quarter()
	_snap_focus_opaque(_morning_paper_overlay)
	_hide_transient_banners()
	await _save_shot(target_dir, "44_q5_morning_paper.png")

	session.complete_morning_paper()
	session.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	session.complete_morning_filing()
	session.call_phone("102", "DISPATCH_SYNTHETIC_RUBBER_AUDIT")
	open_desk_document("RFM-1939-IND-003")
	_ensure_archive_card_on_desk("RFM-1939-IND-003-A", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var q5_ind_card: PaperCardScript = _open_cards.get("RFM-1939-IND-003", null)
	var q5_copy_card: PaperCardScript = _open_cards.get("RFM-1939-IND-003-A", null)
	if q5_ind_card != null and q5_copy_card != null:
		q5_ind_card.position = Vector2(90, 42)
		q5_copy_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var q5_cmp: Dictionary = session.red_pencil_compare("RFM-1939-IND-003", "guarantee_request", "RFM-1939-IND-003-A", "phase2_unallocated_fund")
		if bool(q5_cmp.get("found_flaw", false)):
			q5_ind_card.show_evidence_summary(str(q5_cmp.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(q5_ind_card, "guarantee_request", q5_copy_card, "phase2_unallocated_fund")
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "45_q5_ind_rubber_red_pencil.png")

	session.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_REDUCE, {"reduce_amount_b": 18.0})
	session.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	var q5_def: float = max(0.0, -session.get_state().cash_rm)
	if q5_def > 0.0:
		session.apply_settlement_poison(q5_def, 0.0, 0.0)
	session.finalize_ledger_settlement()
	session.get_state().off_balance_debt = SimConst.Q5_OFF_BALANCE_ENDORSEMENT_CAP_B

	var hartenstein_data: Dictionary = session.get_night_choice_data("HARTENSTEIN_RESIDENCE")
	_berlin_night_overlay.show_night_dialogue(session, hartenstein_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "46_q5_night_hartenstein_study.png")

	var georg_data: Dictionary = session.get_night_choice_data("HOME_GEORG_PLEA")
	session.get_state().flags.erase("TRIG_ACT1_LINDNER_FAVOR")
	_berlin_night_overlay.show_night_dialogue(session, georg_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "47_q5_night_georg_no_favor.png")

	session.get_state().flags["TRIG_ACT1_LINDNER_FAVOR"] = true
	_berlin_night_overlay.show_night_dialogue(session, georg_data)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "48_q5_night_georg_favor.png")

	session.commit_night_dialogue_choice("HARTENSTEIN_RESIDENCE", "ASK_PACKING_BOXES")
	_drawer_burn_notice = ""
	_selected_drawer_item_id = "ITEM_HARTENSTEIN_MEMO_DRAFT"
	_rebuild_drawer_grid()
	_show_focus_view(_desk_drawer_overlay)
	_snap_focus_opaque(_desk_drawer_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "49_q5_drawer_endorsement_burn.png")

	_on_advance_next_quarter()
	session.get_state().desk_gifts["LINDNER_CIGAR_BOX"] = {
		"status": "ON_DESK",
		"voucher_used": false,
	}
	_snap_focus_opaque(_morning_paper_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "50_q6_morning_paper.png")

	session.complete_morning_paper()
	session.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	session.complete_morning_filing()
	session.pull_archive_doc("RFM-1938-FIN-002")
	open_desk_document("RFM-1939-BER-017")
	_ensure_archive_card_on_desk("RFM-1938-FIN-002", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var q6_wolf_card: PaperCardScript = _open_cards.get("RFM-1939-BER-017", null)
	var q6_fin_card: PaperCardScript = _open_cards.get("RFM-1938-FIN-002", null)
	if q6_wolf_card != null and q6_fin_card != null:
		q6_wolf_card.position = Vector2(90, 42)
		q6_fin_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var q6_cmp: Dictionary = session.red_pencil_compare("RFM-1939-BER-017", "labor_payroll_exemption", "RFM-1938-FIN-002", "guarantee_payroll_rule")
		if bool(q6_cmp.get("seal_exemption_checked", false)):
			q6_wolf_card.show_evidence_summary(str(q6_cmp.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(q6_wolf_card, "labor_payroll_exemption", q6_fin_card, "guarantee_payroll_rule")
	_sync_all_visuals()
	_hide_transient_banners()
	await _save_shot(target_dir, "51_q6_wolf_dest_red_pencil.png")

	session.apply_stamp("RFM-1939-BER-017", SimConst.STAMP_APPROVE, {})
	session.apply_stamp("RFM-1939-WAR-015", SimConst.STAMP_APPROVE, {})
	session.apply_stamp("RFM-1939-IND-022", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	var q6_notices: Array = _collect_notices()
	_selected_notice_idx = 0
	for ni in range(q6_notices.size()):
		if str((q6_notices[ni] as Dictionary).get("short_label", "")) == "官箴警示":
			_selected_notice_idx = ni
			break
	open_notice_board()
	_snap_focus_opaque(_notice_board_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "52_q6_notice_cigar_warning.png")

	var q6_def: float = max(0.0, -session.get_state().cash_rm)
	if q6_def > 0.0:
		session.apply_settlement_poison(q6_def, 0.0, 0.0)
	session.finalize_ledger_settlement()
	session.get_state().flags["flag_q5_georg_promised_help"] = true
	session.get_state().flags.erase("FLAG_GEORG_SHOP_ALIVE_Q7")
	session.get_state().flags.erase("flag_q5_georg_declined")
	var lindner_data: Dictionary = session.get_night_choice_data("PRUSSIAN_CLUB_LINDNER")
	_berlin_night_overlay.show_night_dialogue(session, lindner_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "53_q6_night_prussian_club_lindner.png")

	_drawer_burn_notice = ""
	_selected_drawer_item_id = "ITEM_WOLF_DIRECT_CARD"
	_rebuild_drawer_grid()
	_show_focus_view(_desk_drawer_overlay)
	_snap_focus_opaque(_desk_drawer_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "54_q6_drawer_wolf_card.png")

	var s82_sess := SessionScript.new(SimConst.Q1_DATA_PATH)
	s82_sess.mark_prologue_seen()
	s82_sess.mark_onboarding_briefing_done()
	s82_sess.mark_tutorial_completed()
	s82_sess.complete_morning_paper()
	s82_sess.submit_five_dept_budget({"WAR": 30, "IND": 25, "RAL": 10, "CIV": 25, "BER": 10})
	s82_sess.complete_morning_filing()
	session = s82_sess
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var c82: PaperCardScript = _open_cards[id]
		if is_instance_valid(c82):
			c82.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_refresh_quarter_ui()
	open_archive_cabinet()
	_snap_focus_opaque(_archive_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "55_stage8_2_archive_cabinet.png")

	session.pull_archive_doc("RFM-1938-PRC-Q1")
	open_desk_document("RFM-1938-BER-002")
	_ensure_archive_card_on_desk("RFM-1938-PRC-Q1", false)
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var ber82_card: PaperCardScript = _open_cards.get("RFM-1938-BER-002", null)
	var gz82_card: PaperCardScript = _open_cards.get("RFM-1938-PRC-Q1", null)
	if ber82_card != null and gz82_card != null:
		ber82_card.position = Vector2(90, 26)
		gz82_card.position = Vector2(820, 48)
		await _wait_frames(3)
		var cmp82: Dictionary = session.red_pencil_compare("RFM-1938-BER-002", "hospital_repair_amount", "RFM-1938-PRC-Q1", "hospital_repair_rate")
		if bool(cmp82.get("verified_clean", false)):
			ber82_card.show_verified_clean(str(cmp82.get("summary", "")))
	_sync_all_visuals()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "56_stage8_2_q1_price_gazette.png")

	var s825_sess := SessionScript.new(SimConst.Q1_DATA_PATH)
	s825_sess.mark_prologue_seen()
	s825_sess.mark_onboarding_briefing_done()
	s825_sess.mark_tutorial_completed()
	s825_sess.complete_morning_paper()
	s825_sess.submit_five_dept_budget({"WAR": 30, "IND": 25, "RAL": 10, "CIV": 25, "BER": 10})
	s825_sess.complete_morning_filing()
	session = s825_sess
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var c825: PaperCardScript = _open_cards[id]
		if is_instance_valid(c825):
			c825.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_refresh_quarter_ui()
	session.call_phone("102", "DISPATCH_RUHR_AUDIT")
	open_desk_document("RFM-1938-IND-004")
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var ind825: PaperCardScript = _open_cards.get("RFM-1938-IND-004", null)
	if ind825 != null:
		ind825.position = Vector2(96, 26)
	_sync_all_visuals()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "57_stage8_2_5_martin_direct_conclusion.png")

	_execute_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "58_stage8_2_5_prosecute_receipt.png")
	if _prosecute_receipt_overlay != null:
		_prosecute_receipt_overlay.visible = false

	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	_stamp_dock.visible = false
	_dock_visible = false
	_dossier_overlay.visible = false
	_ledger_overlay.open_for_session(session, "settle")
	_ledger_overlay.visible = true
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "60_stage8_3_ledger_forfeiture.png")
	_ledger_overlay.visible = false

	session.apply_settlement_poison(0.0, 0.0, 0.0)
	session.finalize_ledger_settlement()
	session.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	_berlin_night_overlay.show_quarter_receipt(session)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "61_stage8_3_dual_receipt_forfeiture.png")
	_berlin_night_overlay.visible = false

	_on_advance_next_quarter()
	session.complete_morning_paper()
	session.submit_five_dept_budget({"WAR": 32, "IND": 24, "RAL": 14, "CIV": 20, "BER": 10})
	session.complete_morning_filing()
	open_archive_cabinet()
	_snap_focus_opaque(_archive_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "59_stage8_2_5_q2_dept_archive.png")

	var s835_sess := SessionScript.new(SimConst.Q1_DATA_PATH)
	s835_sess.mark_prologue_seen()
	s835_sess.mark_onboarding_briefing_done()
	s835_sess.mark_tutorial_completed()
	session = s835_sess
	_martin_brief_auto_shown_quarter = -1
	_refresh_quarter_ui()
	_open_martin_brief_overlay()
	_snap_focus_opaque(_martin_brief_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "62_stage8_3_5_martin_brief_overlay.png")

	session.complete_morning_paper()
	_show_focus_view(_budget_overlay)
	_snap_focus_opaque(_budget_overlay)
	if _budget_sliders.has("WAR"):
		(_budget_sliders["WAR"] as HSlider).value = 25.0
	if _budget_sliders.has("IND"):
		(_budget_sliders["IND"] as HSlider).value = 35.0
	if _budget_sliders.has("RAL"):
		(_budget_sliders["RAL"] as HSlider).value = 15.0
	if _budget_sliders.has("CIV"):
		(_budget_sliders["CIV"] as HSlider).value = 15.0
	if _budget_sliders.has("BER"):
		(_budget_sliders["BER"] as HSlider).value = 10.0
	_update_budget_readout()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "63_stage8_3_5_budget_four_pillar.png")

	session.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	session.complete_morning_filing()
	session.call_phone("102", "DISPATCH_RUHR_AUDIT")
	for id in _open_cards.keys():
		var c835: PaperCardScript = _open_cards[id]
		if is_instance_valid(c835):
			c835.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_last_synced_clock_minutes = session.get_state().clock_minutes
	open_desk_document("RFM-1938-IND-004")
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var ind835: PaperCardScript = _open_cards.get("RFM-1938-IND-004", null)
	if ind835 != null:
		ind835.position = Vector2(96, 26)
	_set_preview_stamp(SimConst.STAMP_PROSECUTE)
	_sync_all_visuals()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "64_stage8_3_5_calc_sheet_prosecute_preview.png")
	_clear_preview_stamp()

	var q7_sess := SessionScript.new(SimConst.Q7_DATA_PATH)
	q7_sess.get_state().flags["FLAG_GEORG_SHOP_ALIVE_Q7"] = true
	session = q7_sess
	_martin_brief_auto_shown_quarter = -1
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var cq7: PaperCardScript = _open_cards[id]
		if is_instance_valid(cq7):
			cq7.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_refresh_quarter_ui()
	_show_focus_view(_morning_paper_overlay)
	_snap_focus_opaque(_morning_paper_overlay)
	_open_martin_brief_overlay()
	_snap_focus_opaque(_martin_brief_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "65_q7_morning_paper_and_brief.png")

	session.complete_morning_paper()
	session.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	session.complete_morning_filing()
	open_desk_document("RFM-1939-WAR-029")
	open_desk_document("RFM-1939-IND-031")
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var q7_war_card: PaperCardScript = _open_cards.get("RFM-1939-WAR-029", null)
	var q7_ind_card: PaperCardScript = _open_cards.get("RFM-1939-IND-031", null)
	if q7_war_card != null and q7_ind_card != null:
		q7_war_card.position = Vector2(48, 36)
		q7_ind_card.position = Vector2(752, 46)
	_sync_all_visuals()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "66_q7_war029_and_ind031_desk.png")

	session.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_APPROVE, {})
	session.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_REDUCE, {})
	session.stop_at_1800()
	var q7_def: float = max(0.0, -session.get_state().cash_rm)
	if q7_def > 0.0:
		session.apply_settlement_poison(q7_def, 0.0, 0.0)
	session.finalize_ledger_settlement()
	var erich_data: Dictionary = session.get_night_choice_data("BECKER_CAFE_ERICH_FAREWELL")
	_berlin_night_overlay.show_night_dialogue(session, erich_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_berlin_night_overlay.advance_dialogue()
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "67_q7_berlin_night_erich_cafe.png")

	var klara_data: Dictionary = session.get_night_choice_data("HOME_KLARA_PANTRY")
	_berlin_night_overlay.show_night_dialogue(session, klara_data)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "68_q7_berlin_night_klara_home.png")

	var s10a_q3 := SessionScript.new(SimConst.Q3_DATA_PATH)
	s10a_q3.get_state().flags["flag_q1_lindner_cut_or_rejected"] = true
	s10a_q3.get_state().flags["flag_q1_martin_audit_done"] = true
	s10a_q3.complete_morning_paper()
	session = s10a_q3
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var c10a: PaperCardScript = _open_cards[id]
		if is_instance_valid(c10a):
			c10a.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_refresh_quarter_ui()
	_show_focus_view(_morning_paper_overlay)
	_snap_focus_opaque(_morning_paper_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "72_stage10a_q3_morning_paper_margin_note.png")

	session.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 16, "BER": 10})
	session.complete_morning_filing()
	open_desk_document("RFM-1938-IND-019")
	open_desk_document("RFM-1938-BER-014")
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var q3_ind_c: PaperCardScript = _open_cards.get("RFM-1938-IND-019", null)
	var q3_ber_c: PaperCardScript = _open_cards.get("RFM-1938-BER-014", null)
	if q3_ind_c != null and q3_ber_c != null:
		q3_ind_c.position = Vector2(48, 36)
		q3_ber_c.position = Vector2(752, 46)
	_sync_all_visuals()
	_position_martin_sticky_panel()
	_hide_transient_banners()
	await _wait_frames(4)
	await _save_shot(target_dir, "71_stage10a_q3_desk_sticky_and_weber_note.png")

	open_character_card("CHAR_FAC_LINDNER")
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "69_stage10a_character_card_popup.png")
	dismiss_character_card()

	var s10a_q4 := SessionScript.new(SimConst.Q4_DATA_PATH)
	s10a_q4.complete_morning_paper()
	s10a_q4.submit_five_dept_budget({"WAR": 36, "IND": 24, "RAL": 12, "CIV": 16, "BER": 12})
	s10a_q4.complete_morning_filing()
	session = s10a_q4
	_last_synced_clock_minutes = session.get_state().clock_minutes
	for id in _open_cards.keys():
		var c10b: PaperCardScript = _open_cards[id]
		if is_instance_valid(c10b):
			c10b.queue_free()
	_open_cards.clear()
	_red_pencil_overlay.clear_evidence_links()
	_refresh_quarter_ui()
	session.read_document("RFM-1938-BER-023")
	open_incoming_call()
	_snap_focus_opaque(_incoming_call_overlay)
	_hide_transient_banners()
	await _wait_frames(3)
	await _save_shot(target_dir, "70_stage10a_q4_winkler_incoming_call.png")

	get_tree().quit(0)
