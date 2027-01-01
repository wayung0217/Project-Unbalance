class_name MartinBriefingView
extends ColorRect

signal briefing_finished()

const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")

const SCRIM_COLOR := Color(0.11, 0.08, 0.06, 0.72)
const BOX_BG := Color(0.15, 0.11, 0.082, 0.94)
const PLATE_BG := Color(0.19, 0.138, 0.102, 0.96)
const PORTRAIT_SIZE := Vector2(360.0, 432.0)
const DIALOGUE_BOX_Y: float = 756.0
const DIALOGUE_BOX_H: float = 278.0
const TYPEWRITER_CHARS_PER_SEC: float = 30.0
const CONTINUE_BLINK_SPEED: float = 3.6

var _lines: Array = []
var _line_index: int = 0
var _active_text: String = ""
var _type_progress: float = 0.0
var _is_typing: bool = false
var _blink_time: float = 0.0

var _portrait: PropsScript.PortraitSilhouette
var _dialogue_box: PanelContainer
var _dialogue_speaker_lbl: Label
var _dialogue_role_lbl: Label
var _dialogue_text_lbl: Label
var _continue_tri: Label
var _proceed_btn: Button
var _fade_tween: Tween


func _init() -> void:
	name = "MartinBriefingOverlay"
	color = SCRIM_COLOR
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _build_ui() -> void:
	gui_input.connect(_on_surface_gui_input)

	var portrait_anchor := Control.new()
	portrait_anchor.name = "MartinPortraitAnchor"
	portrait_anchor.size = PORTRAIT_SIZE
	portrait_anchor.position = Vector2((float(ThemeScript.VIEWPORT_WIDTH) - PORTRAIT_SIZE.x) * 0.5, DIALOGUE_BOX_Y - PORTRAIT_SIZE.y)
	portrait_anchor.clip_contents = true
	portrait_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait_anchor)

	_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-02", "martin", PORTRAIT_SIZE, true)
	_portrait.name = "MartinBriefingPortrait"
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_anchor.add_child(_portrait)

	_dialogue_box = PanelContainer.new()
	_dialogue_box.name = "MartinDialogueBox"
	_dialogue_box.position = Vector2(120.0, DIALOGUE_BOX_Y)
	_dialogue_box.size = Vector2(1680.0, DIALOGUE_BOX_H)
	_dialogue_box.custom_minimum_size = Vector2(1680.0, DIALOGUE_BOX_H)
	_dialogue_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_dialogue_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_dialogue_box.add_theme_stylebox_override("panel", ThemeScript.make_box(BOX_BG, ThemeScript.BRASS_PRIMARY, 2, 42, 30))
	_dialogue_box.gui_input.connect(_on_surface_gui_input)
	add_child(_dialogue_box)

	var dlg_inner := Control.new()
	dlg_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_box.add_child(dlg_inner)

	_dialogue_text_lbl = Label.new()
	_dialogue_text_lbl.name = "dialogue_martin_text_lbl"
	_dialogue_text_lbl.position = Vector2(0.0, 14.0)
	_dialogue_text_lbl.size = Vector2(1592.0, 140.0)
	_dialogue_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_dialogue_text_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_dialogue_text_lbl.add_theme_constant_override("line_spacing", 10)
	_dialogue_text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_dialogue_text_lbl, 24, ThemeScript.INK_ON_DARK)
	dlg_inner.add_child(_dialogue_text_lbl)

	_continue_tri = Label.new()
	_continue_tri.name = "martin_continue_tri"
	_continue_tri.text = "▼"
	_continue_tri.position = Vector2(1556.0, 174.0)
	_continue_tri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_continue_tri.visible = false
	ThemeScript.apply_label_style(_continue_tri, 22, ThemeScript.BRASS_HOVER)
	dlg_inner.add_child(_continue_tri)

	_proceed_btn = Button.new()
	_proceed_btn.name = "MartinBriefingProceedBtn"
	_proceed_btn.text = "展開切餅表"
	_proceed_btn.position = Vector2(1372.0, 158.0)
	_proceed_btn.custom_minimum_size = Vector2(220.0, 52.0)
	_proceed_btn.visible = false
	_proceed_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ThemeScript.apply_button_style(
		_proceed_btn,
		ThemeScript.PAPER_LEDGER,
		ThemeScript.PAPER_LEDGER.lightened(0.08),
		ThemeScript.BRASS_HOVER,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_SUBHEAD,
		2,
		22,
		10,
		ThemeScript.BRASS_HOVER
	)
	_proceed_btn.pressed.connect(_on_proceed_pressed)
	dlg_inner.add_child(_proceed_btn)

	var nameplate_panel := PanelContainer.new()
	nameplate_panel.name = "MartinNameplatePanel"
	nameplate_panel.position = Vector2(146.0, DIALOGUE_BOX_Y - 62.0)
	nameplate_panel.custom_minimum_size = Vector2(210.0, 0.0)
	nameplate_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nameplate_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(PLATE_BG, ThemeScript.BRASS_PRIMARY, 2, 22, 8))
	add_child(nameplate_panel)

	var name_col := VBoxContainer.new()
	name_col.add_theme_constant_override("separation", 2)
	name_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nameplate_panel.add_child(name_col)

	_dialogue_speaker_lbl = Label.new()
	_dialogue_speaker_lbl.name = "dialogue_martin_speaker_lbl"
	_dialogue_speaker_lbl.text = "馬丁"
	_dialogue_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialogue_speaker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_dialogue_speaker_lbl, 26, ThemeScript.INK_ON_DARK, false, true)
	name_col.add_child(_dialogue_speaker_lbl)

	_dialogue_role_lbl = Label.new()
	_dialogue_role_lbl.name = "dialogue_martin_role_lbl"
	_dialogue_role_lbl.text = "首席副手"
	_dialogue_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialogue_role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_dialogue_role_lbl, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER)
	name_col.add_child(_dialogue_role_lbl)


func start_briefing(lines: Array) -> void:
	_lines = lines.duplicate(true)
	_line_index = 0
	if _lines.is_empty():
		visible = false
		briefing_finished.emit()
		return
	visible = true
	modulate.a = 1.0
	_show_line(0)


func _show_line(idx: int) -> void:
	_line_index = idx
	_active_text = str(_lines[idx])
	_dialogue_text_lbl.text = _active_text
	_dialogue_text_lbl.visible_characters = 0
	_type_progress = 0.0
	_is_typing = true
	_blink_time = 0.0
	_continue_tri.visible = false
	_proceed_btn.visible = false
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_dialogue_text_lbl.modulate.a = 0.0
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_CUBIC)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(_dialogue_text_lbl, "modulate:a", 1.0, 0.2)


func _process(delta: float) -> void:
	if not visible:
		return
	if _is_typing:
		_type_progress += delta * TYPEWRITER_CHARS_PER_SEC
		var shown: int = int(_type_progress)
		if shown >= _active_text.length():
			snap_typewriter()
		else:
			_dialogue_text_lbl.visible_characters = shown
			_continue_tri.visible = false
			_proceed_btn.visible = false
	elif _line_index < _lines.size() - 1:
		_blink_time += delta * CONTINUE_BLINK_SPEED
		_continue_tri.visible = true
		_continue_tri.modulate.a = 0.45 + 0.55 * abs(sin(_blink_time))
		_proceed_btn.visible = false
	else:
		_continue_tri.visible = false
		_proceed_btn.visible = true


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER:
			if not _is_typing and _line_index >= _lines.size() - 1:
				_on_proceed_pressed()
			else:
				advance_line()
			get_viewport().set_input_as_handled()


func _on_surface_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if _is_typing or _line_index < _lines.size() - 1:
				advance_line()
			accept_event()


func snap_typewriter() -> void:
	_is_typing = false
	_type_progress = float(_active_text.length())
	_dialogue_text_lbl.visible_characters = -1
	_dialogue_text_lbl.modulate.a = 1.0
	if _line_index < _lines.size() - 1:
		_continue_tri.visible = true
		_proceed_btn.visible = false
	else:
		_continue_tri.visible = false
		_proceed_btn.visible = true


func snap_opaque() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	modulate.a = 1.0
	_dialogue_text_lbl.modulate.a = 1.0
	snap_typewriter()


func advance_line() -> void:
	if not visible:
		return
	if _is_typing:
		snap_typewriter()
		return
	if _line_index + 1 < _lines.size():
		_show_line(_line_index + 1)


func _on_proceed_pressed() -> void:
	if not visible:
		return
	visible = false
	_is_typing = false
	briefing_finished.emit()


func is_typing() -> bool:
	return _is_typing


func get_current_line_index() -> int:
	return _line_index


func get_line_count() -> int:
	return _lines.size()


func get_current_line_text() -> String:
	return _active_text


func get_speaker_info() -> Dictionary:
	return {
		"speaker_name": _dialogue_speaker_lbl.text,
		"speaker_role": _dialogue_role_lbl.text,
		"portrait_variant": "martin",
	}
