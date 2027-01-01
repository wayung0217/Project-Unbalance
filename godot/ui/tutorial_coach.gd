class_name TutorialCoach
extends Control

signal skip_requested()

const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")

const NOTE_DEFAULT_POS := Vector2(36.0, 786.0)
const NOTE_DEFAULT_WIDTH: float = 960.0
const HIGHLIGHT_ALPHA: float = 0.85


class HighlightFrame extends Control:
	var target_rect: Rect2 = Rect2()

	func _init() -> void:
		name = "TutorialHighlightFrame"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func set_target(r: Rect2) -> void:
		target_rect = r
		queue_redraw()

	func _draw() -> void:
		if target_rect.size.x <= 2.0 or target_rect.size.y <= 2.0:
			return
		var outer: Rect2 = target_rect.grow(6.0)
		var col := Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, HIGHLIGHT_ALPHA)
		var wash := Color(ThemeScript.BRASS_PRIMARY.r, ThemeScript.BRASS_PRIMARY.g, ThemeScript.BRASS_PRIMARY.b, 0.12)
		draw_rect(outer, wash, true)
		draw_rect(outer, col, false, 3.0)
		draw_rect(outer.grow(4.0), Color(ThemeScript.BRASS_PRIMARY.r, ThemeScript.BRASS_PRIMARY.g, ThemeScript.BRASS_PRIMARY.b, 0.42), false, 2.0)


var _highlight_frame: HighlightFrame
var _note_panel: PanelContainer
var _portrait: PropsScript.PortraitSilhouette
var _speaker_lbl: Label
var _role_lbl: Label
var _skip_btn: Button
var _narrative_body_lbl: Label
var _root_row: HBoxContainer
var _content_col: VBoxContainer
var _step_texts: Dictionary = {}
var _step_order: Array[String] = []
var _current_step_id: String = ""
var _fade_tween: Tween


func _init() -> void:
	name = "TutorialCoachOverlay"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()


func _build_ui() -> void:
	_highlight_frame = HighlightFrame.new()
	add_child(_highlight_frame)

	_note_panel = PanelContainer.new()
	_note_panel.name = "TutorialNotePanel"
	_note_panel.position = NOTE_DEFAULT_POS
	_note_panel.custom_minimum_size = Vector2(NOTE_DEFAULT_WIDTH, 118.0)
	_note_panel.size = Vector2(NOTE_DEFAULT_WIDTH, 118.0)
	_note_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_note_panel.add_theme_stylebox_override(
		"panel",
		ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_PRIMARY, 2, 16, 12)
	)
	add_child(_note_panel)

	_root_row = HBoxContainer.new()
	_root_row.add_theme_constant_override("separation", 14)
	_root_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_note_panel.add_child(_root_row)

	_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-02", "martin", Vector2(76.0, 92.0))
	_portrait.name = "TutorialMartinPortrait"
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_row.add_child(_portrait)

	_content_col = VBoxContainer.new()
	_content_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_col.add_theme_constant_override("separation", 6)
	_content_col.mouse_filter = Control.MOUSE_FILTER_PASS
	_root_row.add_child(_content_col)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	hdr_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_content_col.add_child(hdr_row)

	_speaker_lbl = Label.new()
	_speaker_lbl.name = "tutorial_speaker_lbl"
	_speaker_lbl.text = "馬丁"
	_speaker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_speaker_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY, false, true)
	hdr_row.add_child(_speaker_lbl)

	_role_lbl = Label.new()
	_role_lbl.name = "tutorial_role_lbl"
	_role_lbl.text = "首席副手"
	_role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_role_lbl, ThemeScript.FONT_META, ThemeScript.BRASS_SHADOW)
	hdr_row.add_child(_role_lbl)

	_skip_btn = Button.new()
	_skip_btn.name = "SkipTutorialBtn"
	_skip_btn.text = "略過教學"
	_skip_btn.custom_minimum_size = Vector2(108.0, 34.0)
	_skip_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ThemeScript.apply_button_style(
		_skip_btn,
		ThemeScript.PAPER_LEDGER,
		ThemeScript.PAPER_DOC,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_META,
		2,
		10,
		4
	)
	_skip_btn.pressed.connect(func() -> void: skip_requested.emit())
	hdr_row.add_child(_skip_btn)

	_narrative_body_lbl = Label.new()
	_narrative_body_lbl.name = "narrative_tutorial_body"
	_narrative_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_narrative_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_narrative_body_lbl.add_theme_constant_override("line_spacing", 8)
	_narrative_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_narrative_body_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	_content_col.add_child(_narrative_body_lbl)


func configure(coach_data: Dictionary) -> void:
	_step_texts.clear()
	_step_order.clear()
	if coach_data.is_empty():
		return
	_speaker_lbl.text = str(coach_data.get("speaker_name", "馬丁"))
	_role_lbl.text = str(coach_data.get("speaker_role", "首席副手"))
	_skip_btn.text = str(coach_data.get("skip_label", "略過教學"))
	for raw_step in coach_data.get("steps", []):
		if raw_step is Dictionary:
			var st: Dictionary = raw_step as Dictionary
			var sid: String = str(st.get("step_id", ""))
			if not sid.is_empty():
				_step_order.append(sid)
				_step_texts[sid] = str(st.get("text", ""))


func update_step(step_id: String, highlight_rect: Rect2, note_pos: Vector2, note_width: float = NOTE_DEFAULT_WIDTH, compact: bool = false) -> void:
	if step_id.is_empty() or not _step_texts.has(step_id):
		hide_coach()
		return
	var step_changed: bool = (step_id != _current_step_id) or (not visible)
	_current_step_id = step_id
	_narrative_body_lbl.text = str(_step_texts[step_id])
	if compact:
		_note_panel.add_theme_stylebox_override(
			"panel",
			ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_PRIMARY, 2, 12, 6)
		)
		_portrait.custom_minimum_size = Vector2(56.0, 62.0)
		_portrait.size = Vector2(56.0, 62.0)
		_content_col.add_theme_constant_override("separation", 2)
		_skip_btn.custom_minimum_size = Vector2(96.0, 26.0)
		_narrative_body_lbl.add_theme_constant_override("line_spacing", 3)
		ThemeScript.apply_label_style(_narrative_body_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	else:
		_note_panel.add_theme_stylebox_override(
			"panel",
			ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_PRIMARY, 2, 16, 8)
		)
		_portrait.custom_minimum_size = Vector2(64.0, 72.0)
		_portrait.size = Vector2(64.0, 72.0)
		_content_col.add_theme_constant_override("separation", 3)
		_skip_btn.custom_minimum_size = Vector2(104.0, 28.0)
		_narrative_body_lbl.add_theme_constant_override("line_spacing", 4)
		ThemeScript.apply_label_style(_narrative_body_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	var body_w: float = max(240.0, note_width - 140.0)
	_narrative_body_lbl.custom_minimum_size = Vector2(body_w, 0.0)
	_narrative_body_lbl.size = Vector2(body_w, 0.0)
	var min_h: float = 76.0 if compact else 86.0
	var max_h: float = 92.0 if compact else 104.0
	_note_panel.custom_minimum_size = Vector2(note_width, min_h)
	var raw_h: float = _note_panel.get_combined_minimum_size().y
	var final_h: float = min(108.0, clamp(raw_h, min_h, max_h))
	_note_panel.custom_minimum_size = Vector2(note_width, final_h)
	_note_panel.size = Vector2(note_width, final_h)
	_note_panel.position = Vector2(
		clamp(note_pos.x, 20.0, float(ThemeScript.VIEWPORT_WIDTH) - _note_panel.size.x - 20.0),
		clamp(note_pos.y, 6.0, float(ThemeScript.VIEWPORT_HEIGHT) - _note_panel.size.y - 10.0)
	)
	_highlight_frame.set_target(highlight_rect)
	visible = true
	if step_changed:
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		_note_panel.modulate.a = 0.0
		_fade_tween = create_tween()
		_fade_tween.set_trans(Tween.TRANS_CUBIC)
		_fade_tween.set_ease(Tween.EASE_OUT)
		_fade_tween.tween_property(_note_panel, "modulate:a", 1.0, 0.22)
	else:
		_note_panel.modulate.a = 1.0


func snap_opaque() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_note_panel.modulate.a = 1.0


func hide_coach() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_current_step_id = ""
	_highlight_frame.set_target(Rect2())
	visible = false


func get_current_step_id() -> String:
	return _current_step_id


func get_current_step_index() -> int:
	if _current_step_id.is_empty():
		return -1
	return _step_order.find(_current_step_id)


func get_note_rect() -> Rect2:
	return Rect2(_note_panel.position, _note_panel.size)
