class_name BerlinNightView
extends ColorRect

signal night_choice_selected(choice_id: String)
signal night_option_selected(choice_id: String, option_id: String)
signal open_save_requested()
signal restart_requested()

const SimConst = preload("res://data/sim_constants.gd")
const SessionScript = preload("res://sim/game_session.gd")
const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")

const NIGHT_FRAME_BG := Color("#E7DABF")
const NIGHT_PAPER_BG := Color("#EFE5CE")
const NIGHT_MEMO_BG := Color("#E8D8B0")
const NIGHT_PLAYER_BG := Color("#DFD1B4")
const NIGHT_OUTER_BORDER := Color("#231914")
const NIGHT_LAMP_WASH := Color(0.11, 0.08, 0.06, 0.84)

var _outer_frame: PanelContainer
var _story_title_lbl: Label
var _story_sub_lbl: Label
var _content_stack: VBoxContainer
var _choices_box: VBoxContainer
var _story_box: VBoxContainer
var _dialogue_portrait: PropsScript.PortraitSilhouette
var _dialogue_speaker_lbl: Label
var _dialogue_role_lbl: Label
var _dialogue_scroll: ScrollContainer
var _dialogue_history_box: VBoxContainer
var _dialogue_choices_box: VBoxContainer
var _memo_panel: PanelContainer
var _narrative_memo_lbl: Label
var _archive_btn: Button
var _receipt_box: VBoxContainer
var _receipt_banner_lbl: Label
var _receipt_memo_panel: PanelContainer
var _receipt_memo_lbl: Label
var _receipt_docs_box: VBoxContainer
var _receipt_metrics_box: VBoxContainer
var _fade_tween: Tween

var _cached_session: SessionScript = null
var _active_choice_id: String = ""
var _active_choice_data: Dictionary = {}
var _current_speaker_name: String = ""
var _current_speaker_role: String = ""
var _current_portrait_variant: String = ""
var _showing_dialogue: bool = false
var _dialogue_completed: bool = false
var _scroll_bottom_frames: int = 0


func _init() -> void:
	name = "BerlinNightOverlay"
	color = NIGHT_LAMP_WASH
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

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
	center.add_child(_outer_frame)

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

	_build_dialogue_box()
	_build_receipt_box()


func _process(_delta: float) -> void:
	if _scroll_bottom_frames > 0:
		_scroll_bottom_frames -= 1
		if _scroll_bottom_frames == 0:
			_apply_scroll_bottom()


func _build_dialogue_box() -> void:
	_story_box = VBoxContainer.new()
	_story_box.name = "BerlinNightStoryBox"
	_story_box.add_theme_constant_override("separation", 14)
	_story_box.visible = false
	_content_stack.add_child(_story_box)

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 24)
	split.custom_minimum_size = Vector2(0, 560)
	_story_box.add_child(split)

	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(276, 0)
	left_col.alignment = BoxContainer.ALIGNMENT_BEGIN
	left_col.add_theme_constant_override("separation", 12)
	split.add_child(left_col)

	var portrait_holder := PanelContainer.new()
	portrait_holder.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.BRASS_SHADOW, 2, 10, 10))
	portrait_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left_col.add_child(portrait_holder)

	_dialogue_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-KLARA", "klara", Vector2(246, 294))
	_dialogue_portrait.name = "NightDialoguePortrait"
	portrait_holder.add_child(_dialogue_portrait)

	var nameplate := PanelContainer.new()
	nameplate.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.PAPER_BORDER, 1, 14, 12))
	left_col.add_child(nameplate)

	var name_col := VBoxContainer.new()
	name_col.add_theme_constant_override("separation", 4)
	nameplate.add_child(name_col)

	_dialogue_speaker_lbl = Label.new()
	_dialogue_speaker_lbl.name = "dialogue_speaker_lbl"
	_dialogue_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_dialogue_speaker_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	name_col.add_child(_dialogue_speaker_lbl)

	_dialogue_role_lbl = Label.new()
	_dialogue_role_lbl.name = "dialogue_role_lbl"
	_dialogue_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_dialogue_role_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	name_col.add_child(_dialogue_role_lbl)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 12)
	split.add_child(right_col)

	var transcript_panel := PanelContainer.new()
	transcript_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript_panel.custom_minimum_size = Vector2(0, 320)
	transcript_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.PAPER_BORDER, 2, 20, 16))
	right_col.add_child(transcript_panel)

	_dialogue_scroll = ScrollContainer.new()
	_dialogue_scroll.name = "NightDialogueScroll"
	_dialogue_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialogue_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	transcript_panel.add_child(_dialogue_scroll)

	_dialogue_history_box = VBoxContainer.new()
	_dialogue_history_box.name = "NightDialogueHistoryBox"
	_dialogue_history_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dialogue_history_box.add_theme_constant_override("separation", 12)
	_dialogue_scroll.add_child(_dialogue_history_box)

	_dialogue_choices_box = VBoxContainer.new()
	_dialogue_choices_box.name = "NightRound2ChoicesBox"
	_dialogue_choices_box.add_theme_constant_override("separation", 10)
	right_col.add_child(_dialogue_choices_box)

	_memo_panel = PanelContainer.new()
	_memo_panel.name = "NightMemoBox"
	_memo_panel.visible = false
	_memo_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_MEMO_BG, ThemeScript.BRASS_SHADOW, 2, 18, 12))
	right_col.add_child(_memo_panel)

	_narrative_memo_lbl = Label.new()
	_narrative_memo_lbl.name = "narrative_memo_lbl"
	_narrative_memo_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_narrative_memo_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	_memo_panel.add_child(_narrative_memo_lbl)

	_archive_btn = Button.new()
	_archive_btn.name = "ArchiveQuarterBtn"
	_archive_btn.text = "歸檔卷宗"
	_archive_btn.custom_minimum_size = Vector2(0, 50)
	_archive_btn.visible = false
	ThemeScript.apply_button_style(_archive_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 20, 10)
	_archive_btn.pressed.connect(_on_archive_pressed)
	right_col.add_child(_archive_btn)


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
	_receipt_memo_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_MEMO_BG, ThemeScript.BRASS_SHADOW, 1, 18, 12))
	_receipt_box.add_child(_receipt_memo_panel)

	_receipt_memo_lbl = Label.new()
	_receipt_memo_lbl.name = "receipt_night_memo_lbl"
	_receipt_memo_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_receipt_memo_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	_receipt_memo_panel.add_child(_receipt_memo_lbl)

	var docs_panel := PanelContainer.new()
	docs_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.PAPER_BORDER, 1, 18, 14))
	_receipt_box.add_child(docs_panel)

	_receipt_docs_box = VBoxContainer.new()
	_receipt_docs_box.add_theme_constant_override("separation", 6)
	docs_panel.add_child(_receipt_docs_box)

	var metrics_panel := PanelContainer.new()
	metrics_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(NIGHT_PAPER_BG, ThemeScript.PAPER_BORDER, 1, 18, 14))
	_receipt_box.add_child(metrics_panel)

	_receipt_metrics_box = VBoxContainer.new()
	_receipt_metrics_box.add_theme_constant_override("separation", 8)
	metrics_panel.add_child(_receipt_metrics_box)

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
	ThemeScript.apply_button_style(restart_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	restart_btn.pressed.connect(func() -> void: restart_requested.emit())
	btn_row.add_child(restart_btn)


func _fade_in_content() -> void:
	_content_stack.modulate.a = 0.0
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_CUBIC)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(_content_stack, "modulate:a", 1.0, 0.28)


func snap_opaque() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_content_stack.modulate.a = 1.0


func get_current_speaker_info() -> Dictionary:
	return {
		"speaker_name": _current_speaker_name,
		"speaker_role": _current_speaker_role,
		"portrait_variant": _current_portrait_variant,
	}


func _set_left_speaker(entry: Dictionary) -> void:
	var sp_name: String = str(entry.get("speaker_name", ""))
	var sp_role: String = str(entry.get("speaker_role", ""))
	var art_id: String = str(entry.get("portrait_art_id", "PORTRAIT-KLARA"))
	var variant: String = str(entry.get("portrait_variant", "klara"))
	_current_speaker_name = sp_name
	_current_speaker_role = sp_role
	_current_portrait_variant = variant
	_dialogue_portrait.set_portrait(art_id, variant)
	_dialogue_speaker_lbl.text = sp_name
	_dialogue_role_lbl.text = sp_role


func _append_dialogue_turn(entry: Dictionary, is_player: bool = false) -> void:
	var row := PanelContainer.new()
	var bg_col: Color = NIGHT_PLAYER_BG if is_player else ThemeScript.PAPER_DOC
	var left_accent: Color = ThemeScript.BG_WALNUT_MID if is_player else ThemeScript.BRASS_PRIMARY
	var style := ThemeScript.make_box(bg_col, ThemeScript.PAPER_BORDER, 1, 16, 12)
	style.border_width_left = 4
	style.border_color = left_accent
	row.add_theme_stylebox_override("panel", style)
	_dialogue_history_box.add_child(row)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	row.add_child(v)

	var sp_name: String = "總主計長" if is_player else str(entry.get("speaker_name", ""))
	var sp_role: String = "" if is_player else str(entry.get("speaker_role", ""))
	var who_text: String = sp_name if sp_role.is_empty() else "%s　%s" % [sp_name, sp_role]
	var dialogue_who_lbl := Label.new()
	dialogue_who_lbl.text = who_text
	ThemeScript.apply_label_style(dialogue_who_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	v.add_child(dialogue_who_lbl)

	var dialogue_text_lbl := Label.new()
	dialogue_text_lbl.text = str(entry.get("text", ""))
	dialogue_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(dialogue_text_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	v.add_child(dialogue_text_lbl)

	if not is_player and entry.has("portrait_variant"):
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var entry_copy: Dictionary = entry.duplicate(true)
		row.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
					_set_left_speaker(entry_copy)
		)


func _scroll_to_bottom() -> void:
	if _dialogue_scroll == null:
		return
	_scroll_bottom_frames = 2


func _apply_scroll_bottom() -> void:
	if _dialogue_scroll != null:
		var vbar := _dialogue_scroll.get_v_scroll_bar()
		if vbar != null:
			_dialogue_scroll.scroll_vertical = int(vbar.max_value)


func show_night_choices(session: SessionScript) -> void:
	_cached_session = session
	_showing_dialogue = false
	_dialogue_completed = false
	_outer_frame.custom_minimum_size = Vector2(1140, 0)
	_story_title_lbl.text = "柏林之夜"
	_story_sub_lbl.text = "總帳封冊。離開威爾海姆街前，今晚去哪裡？"
	_choices_box.visible = true
	_story_box.visible = false
	_receipt_box.visible = false

	for child in _choices_box.get_children():
		child.queue_free()

	var qdata: Dictionary = session.get_quarter_data()
	for entry in qdata.get("berlin_night_choices", []):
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
	_fade_in_content()


func show_night_dialogue(session: SessionScript, choice_data: Dictionary) -> void:
	_cached_session = session
	_active_choice_id = str(choice_data.get("choice_id", ""))
	_active_choice_data = choice_data.duplicate(true)
	_showing_dialogue = true
	_dialogue_completed = false
	_outer_frame.custom_minimum_size = Vector2(1320, 0)
	_story_title_lbl.text = str(choice_data.get("title", "柏林之夜"))
	_story_sub_lbl.text = "1938 年早春夜色沉降"
	_choices_box.visible = false
	_story_box.visible = true
	_receipt_box.visible = false
	_memo_panel.visible = false
	_archive_btn.visible = false
	_dialogue_choices_box.visible = true

	for child in _dialogue_history_box.get_children():
		child.queue_free()
	for child in _dialogue_choices_box.get_children():
		child.queue_free()

	var opening: Dictionary = choice_data.get("round1_opening", {})
	if not opening.is_empty():
		_append_dialogue_turn(opening, false)
		_set_left_speaker(opening)

	var branch_key: String = session.get_night_daytime_branch_key()
	var dynamic_map: Dictionary = choice_data.get("round1_dynamic", {})
	var dynamic_line: Dictionary = dynamic_map.get(branch_key, {})
	if not dynamic_line.is_empty():
		_append_dialogue_turn(dynamic_line, false)
		_set_left_speaker(dynamic_line)

	for opt in choice_data.get("round2_options", []):
		var opt_dict: Dictionary = opt as Dictionary
		var opt_id: String = str(opt_dict.get("option_id", ""))
		var opt_label: String = str(opt_dict.get("label", ""))
		var choice_opt_btn := Button.new()
		choice_opt_btn.name = "NightOptionBtn_" + opt_id
		choice_opt_btn.text = opt_label
		choice_opt_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice_opt_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice_opt_btn.custom_minimum_size = Vector2(0, 56)
		ThemeScript.apply_button_style(
			choice_opt_btn,
			ThemeScript.BG_WALNUT_DARK,
			ThemeScript.BG_WALNUT_MID,
			ThemeScript.BRASS_PRIMARY,
			ThemeScript.INK_ON_DARK,
			ThemeScript.FONT_BODY_MIN,
			2,
			16,
			10
		)
		choice_opt_btn.pressed.connect(func() -> void: _on_round2_option_pressed(_active_choice_id, opt_id))
		_dialogue_choices_box.add_child(choice_opt_btn)

	_scroll_to_bottom()
	visible = true
	_fade_in_content()


func _on_round2_option_pressed(choice_id: String, option_id: String) -> void:
	if _dialogue_completed:
		return
	night_option_selected.emit(choice_id, option_id)


func show_night_round3_outcome(session: SessionScript, result: Dictionary) -> void:
	_cached_session = session
	_dialogue_completed = true
	var option_data: Dictionary = result.get("option", {})
	var player_txt: String = str(option_data.get("label", ""))
	if not player_txt.is_empty():
		_append_dialogue_turn({"text": player_txt}, true)

	var replies: Array = option_data.get("replies", [])
	for rep in replies:
		var rep_dict: Dictionary = rep as Dictionary
		_append_dialogue_turn(rep_dict, false)
		_set_left_speaker(rep_dict)

	_dialogue_choices_box.visible = false
	var memo_txt: String = str(result.get("memo", session.get_state().night_memo_text))
	if not memo_txt.is_empty():
		_narrative_memo_lbl.text = "當晚記要：%s" % memo_txt
		_memo_panel.visible = true
	_archive_btn.visible = true
	_scroll_to_bottom()


func show_night_story(session: SessionScript, choice_data: Dictionary) -> void:
	show_night_dialogue(session, choice_data)


func show_quarter_receipt(session: SessionScript) -> void:
	_cached_session = session
	_showing_dialogue = false
	_outer_frame.custom_minimum_size = Vector2(1080, 0)
	var s = session.get_state()
	_story_title_lbl.text = "季末歸檔回執"
	_story_sub_lbl.text = "1938 年第 1 季　總主計長室存查"
	_choices_box.visible = false
	_story_box.visible = false
	_receipt_box.visible = true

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

	var doc_head := Label.new()
	doc_head.text = "公文審批總覽"
	ThemeScript.apply_label_style(doc_head, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	_receipt_docs_box.add_child(doc_head)

	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = s.document_states.get(doc_id, {})
		var alloc_b: float = float(ds.get("allocated_b", 0.0))
		var stamp_zh: String = _stamp_to_zh(str(ds.get("stamp_type", "")))
		var receipt_row := Label.new()
		receipt_row.text = "%s　%s　實撥 %.1f 億馬克" % [doc_id, stamp_zh, alloc_b]
		ThemeScript.apply_label_style(receipt_row, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
		_receipt_docs_box.add_child(receipt_row)

	if bool(s.flags.get("flag_ind_kickback_exposed", false)):
		var receipt_kickback_lbl := Label.new()
		receipt_kickback_lbl.text = "萊茵工業運輸社已遭審計院立案追查，林德納派系反彈。"
		receipt_kickback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(receipt_kickback_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_receipt_docs_box.add_child(receipt_kickback_lbl)

	for child in _receipt_metrics_box.get_children():
		child.queue_free()

	var metrics_head := Label.new()
	metrics_head.text = "季末帳務結算"
	ThemeScript.apply_label_style(metrics_head, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	_receipt_metrics_box.add_child(metrics_head)

	_add_metric_row(_receipt_metrics_box, "國庫明帳餘額", "%.1f 億馬克" % float(s.cash_rm))
	_add_metric_row(_receipt_metrics_box, "表外總負債", "%.1f 億馬克" % float(s.off_balance_debt))
	_add_metric_row(_receipt_metrics_box, "審計裂痕", "%.2f" % float(s.audit_cracks))
	_add_metric_row(_receipt_metrics_box, "風險總值", "%.2f" % float(s.risk_score))
	_add_metric_row(_receipt_metrics_box, "帳簿造假紀錄", "已寫入" if bool(s.ever_falsified_ledger) else "清白")
	_add_metric_row(_receipt_metrics_box, "家庭現金餘額", "%.0f 馬克" % float(s.family_cash))
	_add_metric_row(_receipt_metrics_box, "民生配給率", "%.1f%%" % (float(s.last_ration_rate) * 100.0))

	visible = true
	_fade_in_content()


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
