class_name PrologueView
extends ColorRect

signal prologue_finished()

const ThemeScript = preload("res://ui/office_theme.gd")

const PROLOGUE_BG := Color(0.11, 0.082, 0.062, 0.96)
const PROLOGUE_PANEL_BG := Color(0.145, 0.106, 0.080, 0.98)
const TYPEWRITER_CHARS_PER_SEC: float = 28.0
const CONTINUE_BLINK_SPEED: float = 3.4

var _pages: Array = []
var _page_index: int = 0
var _active_text: String = ""
var _type_progress: float = 0.0
var _is_typing: bool = false
var _blink_time: float = 0.0

var _frame: PanelContainer
var _story_page_lbl: Label
var _narrative_body_lbl: Label
var _continue_tri: Label
var _skip_btn: Button
var _title_lbl: Label
var _fade_tween: Tween


func _init() -> void:
	name = "PrologueOverlay"
	color = PROLOGUE_BG
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _build_ui() -> void:
	gui_input.connect(_on_surface_gui_input)

	_skip_btn = Button.new()
	_skip_btn.name = "PrologueSkipBtn"
	_skip_btn.text = "略過"
	_skip_btn.position = Vector2(float(ThemeScript.VIEWPORT_WIDTH) - 168.0, 42.0)
	_skip_btn.custom_minimum_size = Vector2(118.0, 46.0)
	ThemeScript.apply_button_style(
		_skip_btn,
		Color(0.19, 0.14, 0.10, 0.90),
		ThemeScript.BG_WALNUT_LIGHT,
		ThemeScript.BRASS_PRIMARY,
		ThemeScript.INK_ON_DARK,
		ThemeScript.FONT_BODY_MIN,
		2,
		18,
		8
	)
	_skip_btn.pressed.connect(skip_prologue)
	add_child(_skip_btn)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_frame = PanelContainer.new()
	_frame.name = "PrologueFrame"
	_frame.custom_minimum_size = Vector2(1160.0, 430.0)
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_frame.add_theme_stylebox_override(
		"panel",
		ThemeScript.make_box(PROLOGUE_PANEL_BG, ThemeScript.BRASS_PRIMARY, 2, 64, 52)
	)
	_frame.gui_input.connect(_on_surface_gui_input)
	center.add_child(_frame)

	var inner := Control.new()
	inner.custom_minimum_size = Vector2(1028.0, 322.0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(inner)

	_title_lbl = Label.new()
	_title_lbl.name = "story_prologue_title"
	_title_lbl.text = "上任第一晨"
	_title_lbl.position = Vector2(0.0, 0.0)
	_title_lbl.size = Vector2(1028.0, 40.0)
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_title_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.BRASS_HOVER, false, true)
	inner.add_child(_title_lbl)

	var rule := ColorRect.new()
	rule.color = ThemeScript.BRASS_SHADOW
	rule.position = Vector2(364.0, 50.0)
	rule.size = Vector2(300.0, 2.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(rule)

	_narrative_body_lbl = Label.new()
	_narrative_body_lbl.name = "narrative_prologue_body"
	_narrative_body_lbl.position = Vector2(16.0, 88.0)
	_narrative_body_lbl.size = Vector2(996.0, 180.0)
	_narrative_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_narrative_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_narrative_body_lbl.add_theme_constant_override("line_spacing", 14)
	_narrative_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_narrative_body_lbl, 27, ThemeScript.INK_ON_DARK)
	inner.add_child(_narrative_body_lbl)

	_story_page_lbl = Label.new()
	_story_page_lbl.name = "story_prologue_page_lbl"
	_story_page_lbl.position = Vector2(0.0, 290.0)
	_story_page_lbl.size = Vector2(200.0, 28.0)
	_story_page_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_story_page_lbl, ThemeScript.FONT_MONO, ThemeScript.BRASS_PRIMARY, true)
	inner.add_child(_story_page_lbl)

	_continue_tri = Label.new()
	_continue_tri.name = "prologue_continue_tri"
	_continue_tri.text = "▼"
	_continue_tri.position = Vector2(992.0, 286.0)
	_continue_tri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_continue_tri.visible = false
	ThemeScript.apply_label_style(_continue_tri, 22, ThemeScript.BRASS_HOVER)
	inner.add_child(_continue_tri)


func start_prologue(pages: Array, title_text: String = "上任第一晨") -> void:
	_pages = pages.duplicate(true)
	_page_index = 0
	_title_lbl.text = title_text
	if _pages.is_empty():
		visible = false
		prologue_finished.emit()
		return
	visible = true
	modulate.a = 1.0
	_show_page(0)


func _show_page(idx: int) -> void:
	_page_index = idx
	_active_text = str(_pages[idx])
	_narrative_body_lbl.text = _active_text
	_narrative_body_lbl.visible_characters = 0
	_story_page_lbl.text = "%d 之 %d" % [idx + 1, _pages.size()]
	_type_progress = 0.0
	_is_typing = true
	_blink_time = 0.0
	_continue_tri.visible = false
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_narrative_body_lbl.modulate.a = 0.0
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_CUBIC)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(_narrative_body_lbl, "modulate:a", 1.0, 0.22)


func _process(delta: float) -> void:
	if not visible:
		return
	if _is_typing:
		_type_progress += delta * TYPEWRITER_CHARS_PER_SEC
		var shown: int = int(_type_progress)
		if shown >= _active_text.length():
			snap_typewriter()
		else:
			_narrative_body_lbl.visible_characters = shown
			_continue_tri.visible = false
	else:
		_blink_time += delta * CONTINUE_BLINK_SPEED
		_continue_tri.visible = true
		_continue_tri.modulate.a = 0.45 + 0.55 * abs(sin(_blink_time))


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER:
			advance_page()
			get_viewport().set_input_as_handled()


func _on_surface_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			advance_page()
			accept_event()


func snap_typewriter() -> void:
	_is_typing = false
	_type_progress = float(_active_text.length())
	_narrative_body_lbl.visible_characters = -1
	_narrative_body_lbl.modulate.a = 1.0
	_continue_tri.visible = true


func snap_opaque() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	modulate.a = 1.0
	_narrative_body_lbl.modulate.a = 1.0
	snap_typewriter()


func advance_page() -> void:
	if not visible:
		return
	if _is_typing:
		snap_typewriter()
		return
	if _page_index + 1 < _pages.size():
		_show_page(_page_index + 1)
	else:
		skip_prologue()


func skip_prologue() -> void:
	if not visible:
		return
	visible = false
	_is_typing = false
	prologue_finished.emit()


func get_current_page_index() -> int:
	return _page_index


func get_page_count() -> int:
	return _pages.size()


func get_current_page_text() -> String:
	return _active_text
