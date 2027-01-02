class_name BerlinNightView
extends ColorRect

signal night_choice_selected(choice_id: String)
signal night_option_selected(choice_id: String, option_id: String)
signal open_save_requested()
signal restart_requested()
signal advance_quarter_requested()
signal character_link_clicked(char_id: String)

const SimConst = preload("res://data/sim_constants.gd")
const SessionScript = preload("res://sim/game_session.gd")
const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")
const CharPopupScript = preload("res://ui/character_card_popup.gd")

const NIGHT_FRAME_BG := Color("#E7DABF")
const NIGHT_PAPER_BG := Color("#EFE5CE")
const NIGHT_MEMO_BG := Color("#E8D8B0")
const NIGHT_OUTER_BORDER := Color("#231914")
const NIGHT_LAMP_WASH := Color(0.11, 0.08, 0.06, 0.86)
const RPG_BOX_BG := Color(0.15, 0.11, 0.082, 0.91)
const RPG_PLATE_BG := Color(0.19, 0.138, 0.102, 0.96)
const RPG_OPTION_BG := Color(0.17, 0.125, 0.095, 0.92)
const RPG_OPTION_HOVER := Color(0.27, 0.196, 0.140, 0.96)

const TYPEWRITER_CHARS_PER_SEC: float = 28.0
const CONTINUE_BLINK_SPEED: float = 3.6
const PORTRAIT_SIZE := Vector2(360.0, 432.0)
const DIALOGUE_BOX_Y: float = 776.0
const DIALOGUE_BOX_H: float = 264.0

enum BeatStage {
	IDLE,
	ROUND1_LINES,
	ROUND2_CHOICES,
	ROUND3_LINES,
	ROUND3_DONE,
}

var _center_overlay: CenterContainer
var _outer_frame: PanelContainer
var _story_title_lbl: Label
var _story_sub_lbl: Label
var _content_stack: VBoxContainer
var _choices_box: VBoxContainer
var _receipt_box: VBoxContainer
var _receipt_banner_lbl: Label
var _receipt_memo_panel: PanelContainer
var _receipt_memo_lbl: Label
var _receipt_docs_box: VBoxContainer
var _receipt_metrics_box: VBoxContainer
var _receipt_household_box: VBoxContainer
var _receipt_klara_note_lbl: Label
var _receipt_next_quarter_btn: Button
var _receipt_sealed_lbl: Label

var _rpg_stage: Control
var _scene_backdrop: PropsScript.NightSceneBackdrop
var _scene_title_pill: PanelContainer
var _scene_title_lbl: Label
var _portrait_anchor: Control
var _dialogue_portrait: PropsScript.PortraitSilhouette
var _dialogue_choices_box: VBoxContainer
var _memo_panel: PanelContainer
var _narrative_memo_lbl: Label
var _archive_btn: Button
var _dialogue_box: PanelContainer
var _nameplate_panel: PanelContainer
var _dialogue_speaker_lbl: Label
var _dialogue_role_lbl: Label
var _dialogue_text_lbl: Label
var _dialogue_rich_lbl: RichTextLabel
var _continue_indicator: Label
var _suppress_advance_frame: int = -1
var _popup_open_guard: Callable = Callable()

var _fade_tween: Tween
var _portrait_tween: Tween

var _cached_session: SessionScript = null
var _active_choice_id: String = ""
var _active_choice_data: Dictionary = {}
var _current_speaker_name: String = ""
var _current_speaker_role: String = ""
var _current_portrait_variant: String = ""
var _showing_dialogue: bool = false
var _dialogue_completed: bool = false
var _beat_stage: int = BeatStage.IDLE
var _script_queue: Array = []
var _script_index: int = 0
var _active_full_text: String = ""
var _type_progress: float = 0.0
var _is_typing: bool = false
var _blink_time: float = 0.0
var _pending_memo_text: String = ""


func _init() -> void:
	name = "BerlinNightOverlay"
	color = NIGHT_LAMP_WASH
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_rpg_stage()
	_build_card_shell()


func _build_rpg_stage() -> void:
	_rpg_stage = Control.new()
	_rpg_stage.name = "BerlinNightRpgStage"
	_rpg_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rpg_stage.visible = false
	add_child(_rpg_stage)

	_scene_backdrop = PropsScript.NightSceneBackdrop.new("HOME_DINNER")
	_rpg_stage.add_child(_scene_backdrop)

	var top_vignette := ColorRect.new()
	top_vignette.color = Color(0.08, 0.055, 0.04, 0.24)
	top_vignette.position = Vector2.ZERO
	top_vignette.size = Vector2(float(ThemeScript.VIEWPORT_WIDTH), 120.0)
	top_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rpg_stage.add_child(top_vignette)

	_scene_title_pill = PanelContainer.new()
	_scene_title_pill.name = "NightSceneTitlePill"
	_scene_title_pill.position = Vector2(48.0, 34.0)
	_scene_title_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene_title_pill.add_theme_stylebox_override("panel", ThemeScript.make_box(RPG_PLATE_BG, ThemeScript.BRASS_PRIMARY, 2, 20, 10))
	_rpg_stage.add_child(_scene_title_pill)

	_scene_title_lbl = Label.new()
	_scene_title_lbl.name = "story_scene_title_lbl"
	ThemeScript.apply_label_style(_scene_title_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK, false, true)
	_scene_title_pill.add_child(_scene_title_lbl)

	_portrait_anchor = Control.new()
	_portrait_anchor.name = "NightPortraitAnchor"
	_portrait_anchor.size = PORTRAIT_SIZE
	_portrait_anchor.position = Vector2((float(ThemeScript.VIEWPORT_WIDTH) - PORTRAIT_SIZE.x) * 0.5, DIALOGUE_BOX_Y - PORTRAIT_SIZE.y)
	_portrait_anchor.clip_contents = true
	_portrait_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rpg_stage.add_child(_portrait_anchor)

	_dialogue_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-KLARA", "klara", PORTRAIT_SIZE, true)
	_dialogue_portrait.name = "NightDialoguePortrait"
	_dialogue_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_anchor.add_child(_dialogue_portrait)

	_dialogue_choices_box = VBoxContainer.new()
	_dialogue_choices_box.name = "NightRound2ChoicesBox"
	_dialogue_choices_box.position = Vector2(440.0, 616.0)
	_dialogue_choices_box.custom_minimum_size = Vector2(1080.0, 0.0)
	_dialogue_choices_box.size = Vector2(1080.0, 134.0)
	_dialogue_choices_box.add_theme_constant_override("separation", 10)
	_dialogue_choices_box.visible = false
	_rpg_stage.add_child(_dialogue_choices_box)

	_memo_panel = PanelContainer.new()
	_memo_panel.name = "NightMemoBox"
	_memo_panel.position = Vector2(440.0, 560.0)
	_memo_panel.custom_minimum_size = Vector2(1080.0, 140.0)
	_memo_panel.size = Vector2(1080.0, 140.0)
	_memo_panel.visible = false
	_memo_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_MEMO_BG, ThemeScript.BRASS_PRIMARY, 2, 26, 14))
	_rpg_stage.add_child(_memo_panel)

	var memo_v := VBoxContainer.new()
	memo_v.add_theme_constant_override("separation", 12)
	_memo_panel.add_child(memo_v)

	_narrative_memo_lbl = Label.new()
	_narrative_memo_lbl.name = "narrative_memo_lbl"
	_narrative_memo_lbl.custom_minimum_size = Vector2(1024.0, 0.0)
	_narrative_memo_lbl.size = Vector2(1024.0, 0.0)
	_narrative_memo_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_narrative_memo_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_memo_lbl.add_theme_constant_override("line_spacing", 6)
	ThemeScript.apply_label_style(_narrative_memo_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	memo_v.add_child(_narrative_memo_lbl)

	var memo_btn_row := HBoxContainer.new()
	memo_btn_row.alignment = BoxContainer.ALIGNMENT_END
	memo_v.add_child(memo_btn_row)

	_archive_btn = Button.new()
	_archive_btn.name = "ArchiveQuarterBtn"
	_archive_btn.text = "歸檔卷宗"
	_archive_btn.custom_minimum_size = Vector2(210.0, 48.0)
	_archive_btn.visible = false
	ThemeScript.apply_button_style(_archive_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 22, 10)
	_archive_btn.pressed.connect(_on_archive_pressed)
	memo_btn_row.add_child(_archive_btn)

	_dialogue_box = PanelContainer.new()
	_dialogue_box.name = "RpgDialogueBox"
	_dialogue_box.position = Vector2(120.0, DIALOGUE_BOX_Y)
	_dialogue_box.size = Vector2(1680.0, DIALOGUE_BOX_H)
	_dialogue_box.custom_minimum_size = Vector2(1680.0, DIALOGUE_BOX_H)
	_dialogue_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_dialogue_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_dialogue_box.add_theme_stylebox_override("panel", ThemeScript.make_box(RPG_BOX_BG, ThemeScript.BRASS_PRIMARY, 2, 40, 30))
	_dialogue_box.gui_input.connect(_on_dialogue_box_gui_input)
	_rpg_stage.add_child(_dialogue_box)

	var dlg_inner := Control.new()
	dlg_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_box.add_child(dlg_inner)

	_dialogue_text_lbl = Label.new()
	_dialogue_text_lbl.name = "dialogue_text_lbl"
	_dialogue_text_lbl.position = Vector2(0.0, 18.0)
	_dialogue_text_lbl.size = Vector2(1596.0, 162.0)
	_dialogue_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_dialogue_text_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_dialogue_text_lbl.add_theme_constant_override("line_spacing", 10)
	_dialogue_text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_dialogue_text_lbl, 24, Color(ThemeScript.INK_ON_DARK.r, ThemeScript.INK_ON_DARK.g, ThemeScript.INK_ON_DARK.b, 0.0))
	dlg_inner.add_child(_dialogue_text_lbl)

	_dialogue_rich_lbl = RichTextLabel.new()
	_dialogue_rich_lbl.name = "dialogue_text_rich"
	_dialogue_rich_lbl.bbcode_enabled = true
	_dialogue_rich_lbl.scroll_active = false
	_dialogue_rich_lbl.position = Vector2(0.0, 18.0)
	_dialogue_rich_lbl.size = Vector2(1596.0, 162.0)
	_dialogue_rich_lbl.meta_underlined = false
	_dialogue_rich_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	_dialogue_rich_lbl.add_theme_constant_override("line_separation", 10)
	_dialogue_rich_lbl.add_theme_font_override("normal_font", ThemeScript.get_serif_font())
	_dialogue_rich_lbl.add_theme_font_size_override("normal_font_size", 24)
	_dialogue_rich_lbl.add_theme_color_override("default_color", ThemeScript.INK_ON_DARK)
	_dialogue_rich_lbl.meta_clicked.connect(func(meta: Variant) -> void:
		_suppress_advance_frame = Engine.get_process_frames()
		character_link_clicked.emit(str(meta))
	)
	dlg_inner.add_child(_dialogue_rich_lbl)

	_continue_indicator = Label.new()
	_continue_indicator.name = "dialogue_continue_tri"
	_continue_indicator.text = "▼"
	_continue_indicator.position = Vector2(1560.0, 168.0)
	_continue_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_continue_indicator.visible = false
	ThemeScript.apply_label_style(_continue_indicator, 22, ThemeScript.BRASS_HOVER)
	dlg_inner.add_child(_continue_indicator)

	_nameplate_panel = PanelContainer.new()
	_nameplate_panel.name = "RpgNameplatePanel"
	_nameplate_panel.position = Vector2(146.0, DIALOGUE_BOX_Y - 62.0)
	_nameplate_panel.custom_minimum_size = Vector2(210.0, 0.0)
	_nameplate_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nameplate_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(RPG_PLATE_BG, ThemeScript.BRASS_PRIMARY, 2, 22, 8))
	_rpg_stage.add_child(_nameplate_panel)

	var name_col := VBoxContainer.new()
	name_col.add_theme_constant_override("separation", 2)
	name_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nameplate_panel.add_child(name_col)

	_dialogue_speaker_lbl = Label.new()
	_dialogue_speaker_lbl.name = "dialogue_speaker_lbl"
	_dialogue_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialogue_speaker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_dialogue_speaker_lbl, 26, ThemeScript.INK_ON_DARK, false, true)
	name_col.add_child(_dialogue_speaker_lbl)

	_dialogue_role_lbl = Label.new()
	_dialogue_role_lbl.name = "dialogue_role_lbl"
	_dialogue_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialogue_role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_dialogue_role_lbl, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER)
	name_col.add_child(_dialogue_role_lbl)


func _build_card_shell() -> void:
	_center_overlay = CenterContainer.new()
	_center_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_center_overlay)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		NIGHT_FRAME_BG,
		NIGHT_OUTER_BORDER,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		24
	)
	_outer_frame = frame[0]
	_outer_frame.custom_minimum_size = Vector2(1140, 0)
	_center_overlay.add_child(_outer_frame)

	_content_stack = VBoxContainer.new()
	_content_stack.add_theme_constant_override("separation", 14)
	frame[1].add_child(_content_stack)

	_story_title_lbl = Label.new()
	_story_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_story_title_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.INK_PRIMARY)
	_content_stack.add_child(_story_title_lbl)

	_story_sub_lbl = Label.new()
	_story_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_story_sub_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	_content_stack.add_child(_story_sub_lbl)

	var rule := ColorRect.new()
	rule.color = ThemeScript.BRASS_SHADOW
	rule.custom_minimum_size = Vector2(0, 2)
	_content_stack.add_child(rule)

	_choices_box = VBoxContainer.new()
	_choices_box.name = "BerlinNightChoicesBox"
	_choices_box.add_theme_constant_override("separation", 16)
	_content_stack.add_child(_choices_box)

	_build_receipt_box()


func _build_receipt_box() -> void:
	_receipt_box = VBoxContainer.new()
	_receipt_box.name = "QuarterReceiptBox"
	_receipt_box.add_theme_constant_override("separation", 14)
	_receipt_box.visible = false
	_content_stack.add_child(_receipt_box)

	_receipt_banner_lbl = Label.new()
	_receipt_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_receipt_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	_receipt_box.add_child(_receipt_banner_lbl)

	_receipt_memo_panel = PanelContainer.new()
	_receipt_memo_panel.name = "ReceiptNightMemoPanel"
	_receipt_memo_panel.visible = false
	_receipt_memo_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_MEMO_BG, ThemeScript.BRASS_SHADOW, 2, 18, 12))
	_receipt_box.add_child(_receipt_memo_panel)

	_receipt_memo_lbl = Label.new()
	_receipt_memo_lbl.name = "receipt_night_memo_lbl"
	_receipt_memo_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_receipt_memo_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	_receipt_memo_panel.add_child(_receipt_memo_lbl)

	var dual_cols := HBoxContainer.new()
	dual_cols.name = "ReceiptDualColumns"
	dual_cols.add_theme_constant_override("separation", 18)
	_receipt_box.add_child(dual_cols)

	var left_col_panel := PanelContainer.new()
	left_col_panel.name = "ImperialLedgerCol"
	left_col_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.PAPER_BORDER, 2, 20, 16))
	dual_cols.add_child(left_col_panel)

	var left_col_v := VBoxContainer.new()
	left_col_v.add_theme_constant_override("separation", 10)
	left_col_panel.add_child(left_col_v)

	var imp_head := Label.new()
	imp_head.text = "帝國明帳總表"
	ThemeScript.apply_label_style(imp_head, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY, false, true)
	left_col_v.add_child(imp_head)

	var imp_rule := ColorRect.new()
	imp_rule.color = ThemeScript.PAPER_BORDER
	imp_rule.custom_minimum_size = Vector2(0, 2)
	left_col_v.add_child(imp_rule)

	_receipt_docs_box = VBoxContainer.new()
	_receipt_docs_box.add_theme_constant_override("separation", 6)
	left_col_v.add_child(_receipt_docs_box)

	var mid_rule := ColorRect.new()
	mid_rule.color = ThemeScript.PAPER_BORDER
	mid_rule.custom_minimum_size = Vector2(0, 1)
	left_col_v.add_child(mid_rule)

	_receipt_metrics_box = VBoxContainer.new()
	_receipt_metrics_box.add_theme_constant_override("separation", 8)
	left_col_v.add_child(_receipt_metrics_box)

	var right_col_panel := PanelContainer.new()
	right_col_panel.name = "HouseholdBillCol"
	right_col_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#EFE3C8"), ThemeScript.BRASS_SHADOW, 2, 20, 16))
	dual_cols.add_child(right_col_panel)

	var right_col_v := VBoxContainer.new()
	right_col_v.add_theme_constant_override("separation", 10)
	right_col_panel.add_child(right_col_v)

	var house_head := Label.new()
	house_head.text = "柏林街頭與自家餐桌"
	ThemeScript.apply_label_style(house_head, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY, false, true)
	right_col_v.add_child(house_head)

	var house_sub := Label.new()
	house_sub.text = "克拉拉手寫家計帳單"
	ThemeScript.apply_label_style(house_sub, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY, false, true)
	right_col_v.add_child(house_sub)

	var house_rule := ColorRect.new()
	house_rule.color = ThemeScript.BRASS_SHADOW
	house_rule.custom_minimum_size = Vector2(0, 2)
	right_col_v.add_child(house_rule)

	_receipt_household_box = VBoxContainer.new()
	_receipt_household_box.add_theme_constant_override("separation", 8)
	right_col_v.add_child(_receipt_household_box)

	var note_rule := ColorRect.new()
	note_rule.color = ThemeScript.BRASS_SHADOW
	note_rule.custom_minimum_size = Vector2(0, 1)
	right_col_v.add_child(note_rule)

	var note_panel := PanelContainer.new()
	note_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#E9D9B8"), ThemeScript.BRASS_SHADOW, 2, 14, 10))
	right_col_v.add_child(note_panel)

	_receipt_klara_note_lbl = Label.new()
	_receipt_klara_note_lbl.name = "narrative_klara_bill_note"
	_receipt_klara_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_receipt_klara_note_lbl.add_theme_constant_override("line_spacing", 6)
	ThemeScript.apply_label_style(_receipt_klara_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	note_panel.add_child(_receipt_klara_note_lbl)

	_receipt_sealed_lbl = Label.new()
	_receipt_sealed_lbl.name = "receipt_sealed_lbl"
	_receipt_sealed_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_receipt_sealed_lbl.visible = false
	ThemeScript.apply_label_style(_receipt_sealed_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.BRASS_SHADOW, false, true)
	_receipt_box.add_child(_receipt_sealed_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	_receipt_box.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.name = "ReceiptSaveBtn"
	save_btn.text = "開啟檔案槽"
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.custom_minimum_size = Vector2(0, 50)
	ThemeScript.apply_button_style(save_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	save_btn.pressed.connect(func() -> void: open_save_requested.emit())
	btn_row.add_child(save_btn)

	var restart_btn := Button.new()
	restart_btn.name = "ReceiptRestartBtn"
	restart_btn.text = "重開本季"
	restart_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restart_btn.custom_minimum_size = Vector2(0, 50)
	ThemeScript.apply_button_style(restart_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_LIGHT, ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	restart_btn.pressed.connect(func() -> void: restart_requested.emit())
	btn_row.add_child(restart_btn)

	_receipt_next_quarter_btn = Button.new()
	_receipt_next_quarter_btn.name = "ReceiptNextQuarterBtn"
	_receipt_next_quarter_btn.text = "進入下一季"
	_receipt_next_quarter_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_receipt_next_quarter_btn.custom_minimum_size = Vector2(0, 50)
	_receipt_next_quarter_btn.visible = false
	ThemeScript.apply_button_style(_receipt_next_quarter_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	_receipt_next_quarter_btn.pressed.connect(func() -> void: advance_quarter_requested.emit())
	btn_row.add_child(_receipt_next_quarter_btn)


func _process(delta: float) -> void:
	if not visible or not _showing_dialogue:
		return
	if _is_typing:
		_type_progress += delta * TYPEWRITER_CHARS_PER_SEC
		var total_len: int = _active_full_text.length()
		var shown: int = int(_type_progress)
		if shown >= total_len:
			_finish_current_line()
		else:
			_dialogue_text_lbl.visible_characters = shown
			if _dialogue_rich_lbl != null:
				_dialogue_rich_lbl.visible_characters = shown
			_continue_indicator.visible = false
	elif _beat_stage == BeatStage.ROUND1_LINES or _beat_stage == BeatStage.ROUND3_LINES:
		_blink_time += delta * CONTINUE_BLINK_SPEED
		_continue_indicator.visible = true
		_continue_indicator.modulate.a = 0.45 + 0.55 * abs(sin(_blink_time))
	else:
		_continue_indicator.visible = false


func set_popup_open_guard(guard: Callable) -> void:
	_popup_open_guard = guard


func _is_popup_blocking() -> bool:
	return _popup_open_guard.is_valid() and bool(_popup_open_guard.call())


func _input(event: InputEvent) -> void:
	if not visible or not _showing_dialogue or _is_popup_blocking():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER:
			if _beat_stage == BeatStage.ROUND1_LINES or _beat_stage == BeatStage.ROUND3_LINES:
				advance_dialogue()
				get_viewport().set_input_as_handled()


func _on_dialogue_box_gui_input(event: InputEvent) -> void:
	if _is_popup_blocking():
		_dialogue_box.accept_event()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if Engine.get_process_frames() == _suppress_advance_frame:
				_dialogue_box.accept_event()
				return
			if _beat_stage == BeatStage.ROUND1_LINES or _beat_stage == BeatStage.ROUND3_LINES:
				advance_dialogue()
				_dialogue_box.accept_event()


func _fade_in_content(target: Control) -> void:
	target.modulate.a = 0.0
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_CUBIC)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(target, "modulate:a", 1.0, 0.28)


func snap_opaque() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if _portrait_tween != null and _portrait_tween.is_valid():
		_portrait_tween.kill()
	_content_stack.modulate.a = 1.0
	_rpg_stage.modulate.a = 1.0
	_dialogue_portrait.modulate.a = 1.0
	snap_typewriter()


func snap_typewriter() -> void:
	if _is_typing:
		_finish_current_line()


func is_typing() -> bool:
	return _is_typing


func get_beat_stage() -> int:
	return _beat_stage


func get_current_speaker_info() -> Dictionary:
	return {
		"speaker_name": _current_speaker_name,
		"speaker_role": _current_speaker_role,
		"portrait_variant": _current_portrait_variant,
	}


func get_current_line_text() -> String:
	return _active_full_text


func _apply_speaker_line(entry: Dictionary, animate_swap: bool = true) -> void:
	var sp_name: String = str(entry.get("speaker_name", ""))
	var sp_role: String = str(entry.get("speaker_role", ""))
	var art_id: String = str(entry.get("portrait_art_id", "PORTRAIT-KLARA"))
	var variant: String = str(entry.get("portrait_variant", "klara"))
	var changed_portrait: bool = (variant != _current_portrait_variant)

	_current_speaker_name = sp_name
	_current_speaker_role = sp_role
	_current_portrait_variant = variant
	_dialogue_speaker_lbl.text = sp_name
	_dialogue_role_lbl.text = sp_role

	_dialogue_portrait.set_portrait(art_id, variant)
	if changed_portrait and animate_swap:
		if _portrait_tween != null and _portrait_tween.is_valid():
			_portrait_tween.kill()
		_dialogue_portrait.modulate.a = 0.0
		_portrait_tween = create_tween()
		_portrait_tween.set_trans(Tween.TRANS_CUBIC)
		_portrait_tween.set_ease(Tween.EASE_OUT)
		_portrait_tween.tween_property(_dialogue_portrait, "modulate:a", 1.0, 0.24)
	else:
		_dialogue_portrait.modulate.a = 1.0

	_active_full_text = str(entry.get("text", ""))
	_dialogue_text_lbl.text = _active_full_text
	_dialogue_text_lbl.visible_characters = 0
	if _dialogue_rich_lbl != null:
		var q_idx: int = _cached_session.get_state().quarter_index if _cached_session != null else 1
		_dialogue_rich_lbl.text = CharPopupScript.format_bbcode_with_names(_active_full_text, q_idx, true)
		_dialogue_rich_lbl.visible_characters = 0
	_type_progress = 0.0
	_is_typing = true
	_continue_indicator.visible = false


func _finish_current_line() -> void:
	_is_typing = false
	_type_progress = float(_active_full_text.length())
	_dialogue_text_lbl.visible_characters = -1
	if _dialogue_rich_lbl != null:
		_dialogue_rich_lbl.visible_characters = -1
	_blink_time = 0.0
	if _beat_stage == BeatStage.ROUND1_LINES or _beat_stage == BeatStage.ROUND3_LINES:
		_continue_indicator.visible = true
		if _script_index >= _script_queue.size() - 1:
			_on_script_tail_reached()
	else:
		_continue_indicator.visible = false


func _on_script_tail_reached() -> void:
	if _beat_stage == BeatStage.ROUND1_LINES:
		_reveal_round2_choices()
	elif _beat_stage == BeatStage.ROUND3_LINES:
		_reveal_round3_memo()


func advance_dialogue() -> void:
	if not _showing_dialogue:
		return
	if _is_typing:
		_finish_current_line()
		return
	if _beat_stage == BeatStage.ROUND1_LINES:
		if _script_index + 1 < _script_queue.size():
			_script_index += 1
			_apply_speaker_line(_script_queue[_script_index], true)
		else:
			_reveal_round2_choices()
	elif _beat_stage == BeatStage.ROUND3_LINES:
		if _script_index + 1 < _script_queue.size():
			_script_index += 1
			_apply_speaker_line(_script_queue[_script_index], true)
		else:
			_reveal_round3_memo()


func _position_dialogue_choices_box(option_count: int = -1) -> void:
	if _dialogue_choices_box == null:
		return
	var count: int = option_count if option_count >= 0 else _dialogue_choices_box.get_child_count()
	for ch in _dialogue_choices_box.get_children():
		if ch is Control:
			(ch as Control).custom_minimum_size.x = 1080.0
			(ch as Control).size.x = 1080.0
	var compact: bool = count >= 3
	var sep: float = 6.0 if compact else 10.0
	var per_btn_h: float = 52.0 if compact else 62.0
	_dialogue_choices_box.add_theme_constant_override("separation", int(sep))
	var est_h: float = float(count) * per_btn_h + float(max(0, count - 1)) * sep
	var measured_h: float = _dialogue_choices_box.get_combined_minimum_size().y
	var bottom_y: float = DIALOGUE_BOX_Y - (22.0 if compact else 26.0)
	var box_h: float = clamp(max(est_h, measured_h), 56.0, bottom_y - 480.0)
	var target_y: float = clamp(bottom_y - box_h, 480.0, 680.0)
	_dialogue_choices_box.size = Vector2(1080.0, box_h)
	_dialogue_choices_box.position = Vector2(440.0, target_y)


func _position_memo_panel() -> void:
	if _memo_panel == null:
		return
	var text_w: float = 1024.0
	var text_h: float = 56.0
	if _narrative_memo_lbl != null:
		var lbl_font: Font = _narrative_memo_lbl.get_theme_font("font")
		if lbl_font != null:
			var sz: Vector2 = lbl_font.get_multiline_string_size(
				_narrative_memo_lbl.text,
				HORIZONTAL_ALIGNMENT_LEFT,
				text_w,
				ThemeScript.FONT_BODY
			)
			var extra_lines: int = max(0, int(ceil(sz.y / float(ThemeScript.FONT_BODY + 6))) - 1)
			text_h = max(36.0, sz.y + float(extra_lines) * 6.0)
		_narrative_memo_lbl.custom_minimum_size = Vector2(text_w, text_h)
		_narrative_memo_lbl.size = Vector2(text_w, text_h)
	var btn_h: float = 60.0 if (_archive_btn != null and _archive_btn.visible) else 0.0
	var bottom_y: float = DIALOGUE_BOX_Y - 36.0
	var box_h: float = clamp(28.0 + text_h + btn_h, 136.0, bottom_y - 420.0)
	_memo_panel.custom_minimum_size = Vector2(1080.0, box_h)
	_memo_panel.size = Vector2(1080.0, box_h)
	_memo_panel.position = Vector2(440.0, bottom_y - box_h)


func _reveal_round2_choices() -> void:
	_beat_stage = BeatStage.ROUND2_CHOICES
	_position_dialogue_choices_box()
	_dialogue_choices_box.visible = true
	_memo_panel.visible = false
	_archive_btn.visible = false
	_continue_indicator.visible = false
	call_deferred("_position_dialogue_choices_box")


func _reveal_round3_memo() -> void:
	_beat_stage = BeatStage.ROUND3_DONE
	_dialogue_completed = true
	_dialogue_choices_box.visible = false
	_continue_indicator.visible = false
	if not _pending_memo_text.is_empty():
		_narrative_memo_lbl.text = "當晚記要：%s" % _pending_memo_text
	_archive_btn.visible = true
	_position_memo_panel()
	_memo_panel.visible = true
	call_deferred("_position_memo_panel")


func show_night_choices(session: SessionScript) -> void:
	_cached_session = session
	_showing_dialogue = false
	_dialogue_completed = false
	_beat_stage = BeatStage.IDLE
	_rpg_stage.visible = false
	_center_overlay.visible = true
	_outer_frame.custom_minimum_size = Vector2(1140, 0)
	_story_title_lbl.text = "柏林之夜"
	_story_sub_lbl.text = "總帳封冊。離開威廉街前，今晚去哪裡？"
	_choices_box.visible = true
	_receipt_box.visible = false

	for child in _choices_box.get_children():
		child.queue_free()

	var choices_list: Array = session.get_available_night_choices()
	for entry in choices_list:
		var cid: String = str(entry.get("choice_id", ""))
		var title_txt: String = str(entry.get("title", ""))
		var body_txt: String = str(entry.get("body", ""))
		var art_id: String = str(entry.get("preview_portrait_art_id", "PORTRAIT-KLARA"))
		var variant: String = str(entry.get("preview_portrait_variant", "klara"))

		var card := PanelContainer.new()
		card.name = "NightChoiceCard_" + cid
		card.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.BRASS_SHADOW, 2, 18, 14))
		_choices_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		card.add_child(row)

		var thumb := PropsScript.PortraitSilhouette.new(art_id, variant, Vector2(116, 138))
		thumb.name = "NightPreviewPortrait_" + cid
		thumb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(thumb)

		var txt_col := VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_col.alignment = BoxContainer.ALIGNMENT_CENTER
		txt_col.add_theme_constant_override("separation", 8)
		row.add_child(txt_col)

		var story_c_title := Label.new()
		story_c_title.text = title_txt
		ThemeScript.apply_label_style(story_c_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
		txt_col.add_child(story_c_title)

		var story_c_body := Label.new()
		story_c_body.text = body_txt
		story_c_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(story_c_body, ThemeScript.FONT_BODY, ThemeScript.INK_SECONDARY)
		txt_col.add_child(story_c_body)

		var choice_btn := Button.new()
		choice_btn.name = "NightChoiceBtn_" + cid
		choice_btn.text = "前往"
		choice_btn.custom_minimum_size = Vector2(124, 50)
		choice_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ThemeScript.apply_button_style(choice_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
		choice_btn.pressed.connect(func() -> void: night_choice_selected.emit(cid))
		row.add_child(choice_btn)

	visible = true
	_fade_in_content(_content_stack)


func show_night_dialogue(session: SessionScript, choice_data: Dictionary) -> void:
	_cached_session = session
	_active_choice_id = str(choice_data.get("choice_id", ""))
	_active_choice_data = choice_data.duplicate(true)
	_showing_dialogue = true
	_dialogue_completed = false
	_pending_memo_text = ""

	_center_overlay.visible = false
	_rpg_stage.visible = true
	_memo_panel.visible = false
	_archive_btn.visible = false
	_dialogue_choices_box.visible = false

	var bg_art_id: String = str(choice_data.get("background_art_id", ""))
	_scene_backdrop.set_scene(_active_choice_id, bg_art_id)
	_scene_title_lbl.text = str(choice_data.get("title", "柏林之夜"))

	for child in _dialogue_choices_box.get_children():
		_dialogue_choices_box.remove_child(child)
		child.queue_free()

	var available_opts: Array[Dictionary] = []
	for opt in choice_data.get("round2_options", []):
		var opt_dict: Dictionary = opt as Dictionary
		if session.is_night_option_available(opt_dict):
			available_opts.append(opt_dict)
	var option_count: int = available_opts.size()
	var compact_opts: bool = option_count >= 3
	var btn_min_h: float = 46.0 if compact_opts else 56.0
	var btn_pad_v: int = 8 if compact_opts else 12
	var btn_pad_v_pressed: int = 9 if compact_opts else 14
	for opt_dict in available_opts:
		var opt_id: String = str(opt_dict.get("option_id", ""))
		var opt_label: String = str(opt_dict.get("label", ""))
		var choice_opt_btn := Button.new()
		choice_opt_btn.name = "NightOptionBtn_" + opt_id
		choice_opt_btn.text = "▸ " + opt_label
		choice_opt_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice_opt_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice_opt_btn.custom_minimum_size = Vector2(0, btn_min_h)
		choice_opt_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var opt_hover_bg: Color = ThemeScript.PAPER_LEDGER.lightened(0.08)
		ThemeScript.apply_button_style(
			choice_opt_btn,
			ThemeScript.PAPER_LEDGER,
			opt_hover_bg,
			ThemeScript.BRASS_HOVER,
			ThemeScript.INK_PRIMARY,
			ThemeScript.FONT_BODY,
			2,
			26,
			btn_pad_v,
			ThemeScript.BRASS_HOVER
		)
		choice_opt_btn.add_theme_stylebox_override(
			"hover",
			ThemeScript.make_box(opt_hover_bg, ThemeScript.BRASS_HOVER, 4, 26, btn_pad_v)
		)
		choice_opt_btn.add_theme_stylebox_override(
			"pressed",
			ThemeScript.make_box(ThemeScript.PAPER_LEDGER.darkened(0.06), ThemeScript.BRASS_HOVER, 4, 26, btn_pad_v_pressed)
		)
		choice_opt_btn.pressed.connect(func() -> void: _on_round2_option_pressed(_active_choice_id, opt_id))
		_dialogue_choices_box.add_child(choice_opt_btn)
	_position_dialogue_choices_box(option_count)

	_script_queue.clear()
	var opening: Dictionary = choice_data.get("round1_opening", {})
	if not opening.is_empty():
		_script_queue.append(opening)
	var branch_key: String = session.get_night_branch_key_for_choice(_active_choice_id)
	var dynamic_map: Dictionary = choice_data.get("round1_dynamic", {})
	var dynamic_entry: Variant = dynamic_map.get(branch_key, null)
	if dynamic_entry == null and dynamic_map.has("default"):
		dynamic_entry = dynamic_map.get("default", null)
	if dynamic_entry is Array:
		for dyn_item in dynamic_entry:
			if dyn_item is Dictionary and not (dyn_item as Dictionary).is_empty():
				_script_queue.append(dyn_item as Dictionary)
	elif dynamic_entry is Dictionary and not (dynamic_entry as Dictionary).is_empty():
		_script_queue.append(dynamic_entry as Dictionary)

	_dialogue_speaker_lbl.text = ""
	_dialogue_role_lbl.text = ""
	_dialogue_text_lbl.text = ""
	if _dialogue_rich_lbl != null:
		_dialogue_rich_lbl.text = ""
	_active_full_text = ""
	_current_portrait_variant = ""
	_script_index = 0
	_beat_stage = BeatStage.ROUND1_LINES
	if not _script_queue.is_empty():
		_apply_speaker_line(_script_queue[0], false)

	visible = true
	_fade_in_content(_rpg_stage)


func _on_round2_option_pressed(choice_id: String, option_id: String) -> void:
	if _dialogue_completed:
		return
	night_option_selected.emit(choice_id, option_id)


func show_night_round3_outcome(session: SessionScript, result: Dictionary) -> void:
	_cached_session = session
	_dialogue_choices_box.visible = false
	_memo_panel.visible = false
	_archive_btn.visible = false

	var option_data: Dictionary = result.get("option", {})
	_pending_memo_text = str(result.get("memo", session.get_state().night_memo_text))
	_script_queue.clear()
	var replies_src: Array = result.get("resolved_replies", [])
	if replies_src.is_empty():
		replies_src = option_data.get("replies", [])
	for rep in replies_src:
		_script_queue.append(rep as Dictionary)

	_script_index = 0
	_beat_stage = BeatStage.ROUND3_LINES
	if not _script_queue.is_empty():
		_apply_speaker_line(_script_queue[0], true)
	else:
		_reveal_round3_memo()


func show_night_story(session: SessionScript, choice_data: Dictionary) -> void:
	show_night_dialogue(session, choice_data)


func show_quarter_receipt(session: SessionScript) -> void:
	_cached_session = session
	_showing_dialogue = false
	_beat_stage = BeatStage.IDLE
	_rpg_stage.visible = false
	_center_overlay.visible = true
	_outer_frame.custom_minimum_size = Vector2(1260, 0)
	var s = session.get_state()
	var q_idx: int = int(s.quarter_index)
	var year_num: int = 1938 + int((q_idx - 1) / 4)
	var q_in_year: int = ((q_idx - 1) % 4) + 1
	_story_title_lbl.text = "第一幕完結回執" if (not SimConst.has_next_quarter(q_idx) and q_idx == 7) else "季末歸檔回執"
	_story_sub_lbl.text = "%d 年第 %d 季　總主計長室存查" % [year_num, q_in_year]
	_choices_box.visible = false
	_receipt_box.visible = true

	var can_advance: bool = SimConst.has_next_quarter(q_idx)
	if _receipt_next_quarter_btn != null:
		_receipt_next_quarter_btn.visible = can_advance
	if _receipt_sealed_lbl != null:
		_receipt_sealed_lbl.visible = not can_advance
		_receipt_sealed_lbl.text = "第一幕完結　檔案已封存" if q_idx == 7 else ("%d 第 %d 季結算封存" % [year_num, q_in_year])

	if bool(s.night_locked_by_overtime):
		_receipt_banner_lbl.text = "本季留守加班，略過柏林之夜"
		ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.STAMP_REJECT)
		_receipt_memo_panel.visible = false
	else:
		var chosen_title: String = _find_night_title(session, str(s.night_choice_id))
		_receipt_banner_lbl.text = "本季夜晚去向　%s" % chosen_title
		ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.STAMP_APPROVE)
		if not str(s.night_memo_text).is_empty():
			_receipt_memo_lbl.text = "當晚記要：%s" % str(s.night_memo_text)
			_receipt_memo_panel.visible = true
		else:
			_receipt_memo_panel.visible = false

	for child in _receipt_docs_box.get_children():
		child.queue_free()

	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = s.document_states.get(doc_id, {})
		var alloc_b: float = float(ds.get("allocated_b", 0.0))
		var stamp_type: String = str(ds.get("stamp_type", ""))
		var stamp_zh: String = _stamp_to_zh(stamp_type)
		var receipt_row := Label.new()
		receipt_row.name = "receipt_doc_row_" + doc_id
		if alloc_b <= 0.001 and (stamp_type == SimConst.STAMP_REJECT or stamp_type == SimConst.STAMP_PROSECUTE):
			receipt_row.text = "%s　%s　停撥" % [doc_id, stamp_zh]
		else:
			receipt_row.text = "%s　%s　實撥 %.1f 億馬克" % [doc_id, stamp_zh, alloc_b]
		ThemeScript.apply_label_style(receipt_row, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
		_receipt_docs_box.add_child(receipt_row)

	var forfeit_b: float = float(s.quarter_forfeiture_b)
	if forfeit_b > 0.0:
		var forfeit_row := HBoxContainer.new()
		var forfeit_k := Label.new()
		forfeit_k.name = "receipt_forfeiture_key"
		forfeit_k.text = "審計院查封罰沒入庫"
		forfeit_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ThemeScript.apply_label_style(forfeit_k, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE, false, true)
		forfeit_row.add_child(forfeit_k)
		var forfeit_v := Label.new()
		forfeit_v.name = "receipt_forfeiture_val"
		forfeit_v.text = "+%.1f 億馬克" % forfeit_b
		forfeit_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ThemeScript.apply_label_style(forfeit_v, ThemeScript.FONT_MONO, ThemeScript.STAMP_APPROVE)
		forfeit_row.add_child(forfeit_v)
		_receipt_docs_box.add_child(forfeit_row)

	if bool(s.flags.get("flag_ind_kickback_exposed", false)) and int(s.quarter_index) == 1:
		var receipt_kickback_lbl := Label.new()
		receipt_kickback_lbl.text = "萊茵工業運輸社已遭審計院立案追查，林德納派系反彈。"
		receipt_kickback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(receipt_kickback_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_receipt_docs_box.add_child(receipt_kickback_lbl)
	if bool(s.flags.get("flag_q2_ral_kickback_exposed", false)) and int(s.quarter_index) == 2:
		var receipt_q2_kick_lbl := Label.new()
		receipt_q2_kick_lbl.text = "鐵路局公務專列混報案已移送審計院立案查辦。"
		receipt_q2_kick_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(receipt_q2_kick_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_receipt_docs_box.add_child(receipt_q2_kick_lbl)
	if bool(s.flags.get("flag_has_price_index_1936", false)) and (int(s.quarter_index) == 2 or int(s.quarter_index) == 3):
		var receipt_item_lbl := Label.new()
		receipt_item_lbl.text = "已收入桌下抽屜：1936 帝國基準物價手抄索引卡"
		receipt_item_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(receipt_item_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE)
		_receipt_docs_box.add_child(receipt_item_lbl)
	if bool(s.flags.get("flag_q3_ral_surcharge_exposed", false)) and int(s.quarter_index) == 3:
		var receipt_q3_kick_lbl := Label.new()
		receipt_q3_kick_lbl.text = "鐵路局煤運調車費重複列帳案已移送審計院立案查辦。"
		receipt_q3_kick_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(receipt_q3_kick_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_receipt_docs_box.add_child(receipt_q3_kick_lbl)
	if bool(s.flags.get("flag_q4_winkler_prosecuted", false)) and int(s.quarter_index) == 4:
		var receipt_q4_pros_lbl := Label.new()
		receipt_q4_pros_lbl.text = "市政道路結餘違規流用案已移送審計院立案查辦。"
		receipt_q4_pros_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(receipt_q4_pros_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_receipt_docs_box.add_child(receipt_q4_pros_lbl)

	for child in _receipt_metrics_box.get_children():
		child.queue_free()

	_add_metric_row(_receipt_metrics_box, "國庫明帳餘額", "%.1f 億馬克" % float(s.cash_rm))
	_add_metric_row(_receipt_metrics_box, "表外承兌總額", "%.1f 億馬克" % float(s.off_balance_debt))
	var audit_status_txt: String = "已有留底紀錄" if (bool(s.ever_falsified_ledger) or float(s.audit_cracks) > 0.0) else "清白無異狀"
	_add_metric_row(_receipt_metrics_box, "審計院存查狀態", audit_status_txt)

	for child in _receipt_household_box.get_children():
		child.queue_free()

	_add_metric_row(_receipt_household_box, "本季薪俸（依法凍漲）", "+%.0f 馬克" % SimConst.QUARTERLY_SALARY_RM)
	var exp_rm: float = float(s.last_family_expense_rm)
	var is_overdraft: bool = exp_rm > SimConst.QUARTERLY_SALARY_RM
	var exp_row := HBoxContainer.new()
	var exp_k := Label.new()
	exp_k.text = "煤糧與家用實支"
	exp_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(exp_k, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	exp_row.add_child(exp_k)
	if is_overdraft:
		var overdraft_badge := PanelContainer.new()
		overdraft_badge.name = "HouseholdOverdraftBadge"
		overdraft_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.STAMP_REJECT, ThemeScript.INK_PRIMARY, 2, 8, 2))
		var od_lbl := Label.new()
		od_lbl.text = "本季透支"
		ThemeScript.apply_label_style(od_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK, false, true)
		overdraft_badge.add_child(od_lbl)
		exp_row.add_child(overdraft_badge)
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(8, 0)
		exp_row.add_child(gap)
	var exp_v := Label.new()
	exp_v.name = "receipt_family_expense_val"
	exp_v.text = "-%.0f 馬克" % exp_rm
	exp_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(exp_v, ThemeScript.FONT_MONO, ThemeScript.STAMP_REJECT if is_overdraft else ThemeScript.INK_PRIMARY)
	exp_row.add_child(exp_v)
	_receipt_household_box.add_child(exp_row)

	_add_metric_row(_receipt_household_box, "家用現金餘額", "%.0f 馬克" % float(s.family_cash))
	var ration_r: float = float(s.last_ration_rate)
	_add_metric_row(_receipt_household_box, "柏林市面官價配給", "%.1f%%" % (ration_r * 100.0))

	var inf_idx: float = float(s.last_inflation_index)
	if is_overdraft or ration_r < 0.85:
		_receipt_klara_note_lbl.text = "克拉拉記：煤棧的官價無煙煤斷了三天，黑市翻了快一倍。我把壓箱的銀茶匙當了，才把盧卡斯的藥錢湊齊。"
	elif inf_idx > 1.02 or exp_rm > SimConst.QUARTERLY_SALARY_RM * 0.88:
		_receipt_klara_note_lbl.text = "克拉拉記：肉舖說官價豬肉一早就空了，後門買貴了兩成。這回買菜差點超支，入秋爐子得省著燒。"
	else:
		_receipt_klara_note_lbl.text = "克拉拉記：這季煤棧還買得到官價煤，剩的零錢先壓在抽屜底，秋天給盧卡斯換雙厚底鞋。"

	visible = true
	_fade_in_content(_content_stack)


func _add_metric_row(parent: VBoxContainer, key_txt: String, val_txt: String) -> void:
	var row := HBoxContainer.new()
	var receipt_k := Label.new()
	receipt_k.text = key_txt
	receipt_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(receipt_k, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	row.add_child(receipt_k)
	var receipt_v := Label.new()
	receipt_v.text = val_txt
	receipt_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(receipt_v, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	row.add_child(receipt_v)
	parent.add_child(row)


func _on_archive_pressed() -> void:
	if _cached_session != null and _showing_dialogue and _dialogue_completed:
		show_quarter_receipt(_cached_session)


func _find_night_title(session: SessionScript, choice_id: String) -> String:
	for entry in session.get_quarter_data().get("berlin_night_choices", []):
		if str(entry.get("choice_id", "")) == choice_id:
			return str(entry.get("title", ""))
	return "未登記"


func _stamp_to_zh(stamp_type: String) -> String:
	match stamp_type:
		SimConst.STAMP_APPROVE:
			return "核准"
		SimConst.STAMP_REDUCE:
			return "核減"
		SimConst.STAMP_REJECT:
			return "駁回"
		SimConst.STAMP_PROSECUTE:
			return "移送查辦"
		SimConst.STAMP_GREY_PEN:
			return "灰色鋼筆"
		_:
			return "待批"
