class_name PaperCard
extends PanelContainer

signal doc_selected(doc_id: String)
signal field_clicked(doc_id: String, field_key: String, global_rect: Rect2)
signal moved(doc_id: String)
signal collapse_requested(doc_id: String)

const ThemeScript = preload("res://ui/office_theme.gd")
const SimConst = preload("res://data/sim_constants.gd")

const DESK_CARD_SIZE := Vector2(590.0, 680.0)
const ARCHIVE_CARD_SIZE := Vector2(510.0, 520.0)
const ARCHIVE_BG := Color("#CBD3DA")
const ARCHIVE_BORDER := Color("#6E7B86")
const DRAG_THRESHOLD_PX := 6.0

var doc_id: String = ""
var is_archive: bool = false
var is_active_selection: bool = false
var is_drop_hover: bool = false
var _red_pencil_mode: bool = false
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _field_press_active: bool = false
var _field_press_start: Vector2 = Vector2.ZERO
var _field_press_key: String = ""
var _field_press_btn: Button = null
var _field_buttons: Dictionary = {}
var _active_border_panel: PanelContainer
var _frame_fx: Control
var _stamp_badge: Control
var _stamp_word: String = ""
var _stamp_sub: String = ""
var _stamp_detail_txt: String = ""
var _stamp_color: Color = ThemeScript.STAMP_APPROVE
var _stamp_tween: Tween
var _doc_evidence_lbl: Label
var _prosecute_note_lbl: Label
var _clip_badge: PanelContainer
var _clip_lbl: Label
var _is_stamped: bool = false


class CardFrameFx extends Control:
	var owner_card: PaperCard

	func _init(p_card: PaperCard) -> void:
		owner_card = p_card
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 0
		z_as_relative = true

	func _draw() -> void:
		if owner_card == null:
			return
		var r := Rect2(Vector2.ZERO, size)
		if owner_card.is_drop_hover and not owner_card.is_archive:
			draw_rect(r.grow(4.0), Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, 0.22), true)
			draw_rect(r.grow(3.0), ThemeScript.BRASS_HOVER, false, 4.0)
			draw_rect(r.grow(-3.0), ThemeScript.BRASS_PRIMARY, false, 2.0)
			return
		if owner_card.is_archive:
			draw_rect(r, ARCHIVE_BORDER, false, 2.5)
			draw_rect(r.grow(-5.0), Color(0.36, 0.42, 0.48, 0.65), false, 2.0)
			if owner_card.is_active_selection:
				draw_rect(r.grow(2.0), Color("#7D94A8"), false, 3.0)
		else:
			if owner_card.is_active_selection:
				draw_rect(Rect2(size.x + 2.0, 8.0, 8.0, size.y), ThemeScript.SHADOW_DEEP, true)
				draw_rect(Rect2(8.0, size.y + 2.0, size.x, 8.0), ThemeScript.SHADOW_DEEP, true)
				draw_rect(r.grow(2.0), ThemeScript.BRASS_HOVER, false, 4.0)
				draw_rect(r.grow(-4.0), ThemeScript.BRASS_PRIMARY, false, 2.0)
			else:
				draw_rect(r, ThemeScript.PAPER_BORDER, false, 2.0)


class StampImprintView extends Control:
	var owner_card: PaperCard

	func _init(p_card: PaperCard) -> void:
		owner_card = p_card
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(530, 94)
		visible = false

	func _draw() -> void:
		if owner_card == null or owner_card._stamp_word.is_empty():
			return
		var col: Color = owner_card._stamp_color
		var wash := Color(col.r, col.g, col.b, 0.09)
		var r := Rect2(4, 4, size.x - 8, size.y - 8)
		draw_rect(r, wash, true)
		draw_rect(r, col, false, 3.5)
		draw_rect(r.grow(-6.0), col, false, 1.6)
		var tick: float = 12.0
		draw_line(Vector2(r.position.x + 2, r.position.y + tick), Vector2(r.position.x + tick, r.position.y + tick), col, 1.5)
		draw_line(Vector2(r.end.x - tick, r.position.y + tick), Vector2(r.end.x - 2, r.position.y + tick), col, 1.5)
		draw_line(Vector2(r.position.x + 2, r.end.y - tick), Vector2(r.position.x + tick, r.end.y - tick), col, 1.5)
		draw_line(Vector2(r.end.x - tick, r.end.y - tick), Vector2(r.end.x - 2, r.end.y - tick), col, 1.5)
		var font: Font = ThemeScript.get_typewriter_font()
		var w_main: float = font.get_string_size(owner_card._stamp_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		draw_string(font, Vector2((size.x - w_main) * 0.5, r.position.y + 36), owner_card._stamp_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col)
		var sub_font: Font = ThemeScript.get_serif_font()
		var sub_line: String = "%s　%s" % [owner_card._stamp_sub, owner_card._stamp_detail_txt]
		var w_sub: float = sub_font.get_string_size(sub_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_string(sub_font, Vector2((size.x - w_sub) * 0.5, r.position.y + 66), sub_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col.darkened(0.18))


func setup_desk_document(doc_data: Dictionary) -> void:
	doc_id = str(doc_data.get("doc_id", ""))
	is_archive = false
	name = "Paper_" + doc_id
	custom_minimum_size = DESK_CARD_SIZE
	size = DESK_CARD_SIZE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 0, 0, 0))
	_build_body(doc_data, ThemeScript.PAPER_DOC, "中央統籌公文")
	_attach_frame_fx()
	call_deferred("_enforce_card_size")


func _enforce_card_size() -> void:
	var target: Vector2 = ARCHIVE_CARD_SIZE if is_archive else DESK_CARD_SIZE
	size = Vector2(max(target.x, get_combined_minimum_size().x), max(target.y, get_combined_minimum_size().y))
	if _frame_fx != null:
		_frame_fx.size = size
		_frame_fx.queue_redraw()


func setup_archive_document(arch_data: Dictionary) -> void:
	doc_id = str(arch_data.get("doc_id", ""))
	is_archive = true
	name = "Archive_" + doc_id
	custom_minimum_size = ARCHIVE_CARD_SIZE
	size = ARCHIVE_CARD_SIZE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeScript.make_box(ARCHIVE_BG, ARCHIVE_BORDER, 0, 0, 0))
	_build_archive_body(arch_data)
	_attach_frame_fx()


func _attach_frame_fx() -> void:
	_frame_fx = CardFrameFx.new(self)
	add_child(_frame_fx)


func _build_body(doc_data: Dictionary, bg: Color, tag_text: String) -> void:
	var outer := PanelContainer.new()
	outer.custom_minimum_size = DESK_CARD_SIZE
	outer.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_theme_stylebox_override("panel", ThemeScript.make_box(bg, ThemeScript.PAPER_BORDER, 2, 18, 14))
	_active_border_panel = outer
	add_child(outer)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_theme_constant_override("separation", 8)
	outer.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_PASS
	top_row.add_theme_constant_override("separation", 8)
	vbox.add_child(top_row)

	var doc_tag := Label.new()
	doc_tag.text = tag_text
	ThemeScript.apply_label_style(doc_tag, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	doc_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(doc_tag)

	_clip_badge = PanelContainer.new()
	_clip_badge.name = "ActiveClipBadge_" + doc_id
	_clip_badge.visible = true
	_clip_badge.mouse_filter = Control.MOUSE_FILTER_PASS
	_clip_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_SHADOW, 1, 10, 2))
	_clip_lbl = Label.new()
	_clip_lbl.name = "StatusBadgeLabel_" + doc_id
	_clip_lbl.text = "審批中"
	ThemeScript.apply_label_style(_clip_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	_clip_badge.add_child(_clip_lbl)
	top_row.add_child(_clip_badge)

	var collapse_btn := Button.new()
	collapse_btn.name = "CollapseBtn_" + doc_id
	collapse_btn.text = "收合"
	ThemeScript.apply_button_style(
		collapse_btn,
		ThemeScript.PAPER_NEWSPAPER,
		bg.darkened(0.08),
		ThemeScript.PAPER_BORDER,
		ThemeScript.INK_SECONDARY,
		ThemeScript.FONT_META,
		1,
		10,
		2,
		ThemeScript.INK_PRIMARY
	)
	collapse_btn.pressed.connect(func() -> void: collapse_requested.emit(doc_id))
	top_row.add_child(collapse_btn)

	var doc_title := Label.new()
	doc_title.text = str(doc_data.get("title", ""))
	doc_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	doc_title.custom_minimum_size = Vector2(540, 0)
	ThemeScript.apply_label_style(doc_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_title)

	var sep := ColorRect.new()
	sep.color = ThemeScript.PAPER_BORDER
	sep.custom_minimum_size = Vector2(0, 2)
	sep.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sep)

	var req_amt: float = float(doc_data.get("requested_amount_b", 0.0))
	var amount_text: String = ("請款額　%.0f 億馬克" % req_amt) if abs(req_amt - round(req_amt)) < 0.001 else ("請款額　%.1f 億馬克" % req_amt)
	_add_inspect_field(vbox, "doc_id", "統一文號", doc_id, bg)
	_add_inspect_field(vbox, "department", "主管部門", str(doc_data.get("department_id", "")), bg)
	_add_inspect_field(vbox, "presenter", "呈報人員", str(doc_data.get("presenter_name", "")), bg)
	_add_inspect_field(vbox, "requested_amount", "申請總額", amount_text, bg)

	var doc_sample_lbl := Label.new()
	doc_sample_lbl.text = str(doc_data.get("sample_title", ""))
	doc_sample_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	doc_sample_lbl.custom_minimum_size = Vector2(540, 0)
	ThemeScript.apply_label_style(doc_sample_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_sample_lbl)

	var fields: Dictionary = doc_data.get("fields", {})
	for key in fields.keys():
		var fdata: Dictionary = fields[key]
		_add_inspect_field(vbox, str(key), str(fdata.get("label", "")), str(fdata.get("value_text", "")), bg)

	_doc_evidence_lbl = Label.new()
	_doc_evidence_lbl.visible = false
	_doc_evidence_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_doc_evidence_lbl.custom_minimum_size = Vector2(540, 0)
	ThemeScript.apply_label_style(_doc_evidence_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE)
	vbox.add_child(_doc_evidence_lbl)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sp)

	_stamp_badge = StampImprintView.new(self)
	_stamp_badge.name = "StampImprint_" + doc_id
	vbox.add_child(_stamp_badge)

	_prosecute_note_lbl = Label.new()
	_prosecute_note_lbl.name = "doc_prosecute_note_" + doc_id
	_prosecute_note_lbl.visible = false
	_prosecute_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prosecute_note_lbl.custom_minimum_size = Vector2(540, 0)
	ThemeScript.apply_label_style(_prosecute_note_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE, false, true)
	vbox.add_child(_prosecute_note_lbl)


func _build_archive_body(arch_data: Dictionary) -> void:
	var outer := PanelContainer.new()
	outer.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_theme_stylebox_override("panel", ThemeScript.make_box(ARCHIVE_BG, ARCHIVE_BORDER, 2, 16, 14))
	_active_border_panel = outer
	add_child(outer)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_theme_constant_override("separation", 8)
	outer.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_PASS
	top_row.add_theme_constant_override("separation", 8)
	vbox.add_child(top_row)

	var tag_pill := PanelContainer.new()
	tag_pill.mouse_filter = Control.MOUSE_FILTER_PASS
	tag_pill.add_theme_stylebox_override("panel", ThemeScript.make_box(ARCHIVE_BORDER, ThemeScript.INK_PRIMARY, 1, 10, 2))
	var doc_tag := Label.new()
	doc_tag.text = "歷史舊檔・僅供比對"
	ThemeScript.apply_label_style(doc_tag, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
	tag_pill.add_child(doc_tag)
	top_row.add_child(tag_pill)

	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_sp.mouse_filter = Control.MOUSE_FILTER_PASS
	top_row.add_child(top_sp)

	var collapse_btn := Button.new()
	collapse_btn.name = "CollapseBtn_" + doc_id
	collapse_btn.text = "歸還"
	ThemeScript.apply_button_style(
		collapse_btn,
		ARCHIVE_BG.darkened(0.08),
		ARCHIVE_BG.darkened(0.16),
		ARCHIVE_BORDER,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_META,
		1,
		10,
		2,
		ThemeScript.INK_PRIMARY
	)
	collapse_btn.pressed.connect(func() -> void: collapse_requested.emit(doc_id))
	top_row.add_child(collapse_btn)

	var doc_title := Label.new()
	doc_title.text = str(arch_data.get("title", ""))
	doc_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	doc_title.custom_minimum_size = Vector2(460, 0)
	ThemeScript.apply_label_style(doc_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_title)

	var doc_cat := Label.new()
	doc_cat.text = str(arch_data.get("category_label", ""))
	ThemeScript.apply_label_style(doc_cat, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_cat)

	_add_inspect_field(vbox, "doc_id", "統一文號", doc_id, ARCHIVE_BG)

	var sep := ColorRect.new()
	sep.color = ARCHIVE_BORDER
	sep.custom_minimum_size = Vector2(0, 1)
	sep.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sep)

	var fields: Dictionary = arch_data.get("fields", {})
	for key in fields.keys():
		var fdata: Dictionary = fields[key]
		_add_inspect_field(vbox, str(key), str(fdata.get("label", "")), str(fdata.get("value_text", "")), ARCHIVE_BG)

	var private_note: String = str(arch_data.get("private_note", ""))
	if not private_note.is_empty():
		var note_lbl := Label.new()
		note_lbl.name = "narrative_private_note"
		note_lbl.text = private_note
		note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note_lbl.custom_minimum_size = Vector2(460, 0)
		ThemeScript.apply_label_style(note_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE)
		vbox.add_child(note_lbl)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sp)


func _add_inspect_field(parent: VBoxContainer, field_key: String, label_text: String, value_text: String, bg: Color) -> void:
	var field_btn := Button.new()
	field_btn.name = "Field_" + field_key
	field_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	field_btn.text = "%s　%s" % [label_text, value_text]
	field_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	field_btn.custom_minimum_size = Vector2(460 if is_archive else 540, 0)
	field_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	ThemeScript.apply_button_style(
		field_btn,
		bg,
		bg.darkened(0.06),
		ARCHIVE_BORDER if is_archive else ThemeScript.PAPER_BORDER,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_BODY_MIN,
		2,
		10,
		6,
		ThemeScript.INK_SECONDARY
	)
	if field_key == "doc_id":
		field_btn.add_theme_font_override("font", ThemeScript.get_typewriter_font())
	field_btn.pressed.connect(_on_field_pressed.bind(field_key, field_btn))
	field_btn.gui_input.connect(_on_field_gui_input.bind(field_key, field_btn))
	parent.add_child(field_btn)
	_field_buttons[field_key] = field_btn


func _on_field_gui_input(event: InputEvent, field_key: String, btn: Button) -> void:
	if _red_pencil_mode:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var pointer_pos: Vector2 = mb.global_position
				_field_press_active = true
				_dragging = false
				_field_press_start = pointer_pos
				_field_press_key = field_key
				_field_press_btn = btn
				_drag_offset = pointer_pos - global_position
				move_to_front()
				doc_selected.emit(doc_id)
				btn.accept_event()
			elif _field_press_active and _field_press_btn == btn:
				var was_dragging: bool = _dragging
				_field_press_active = false
				_dragging = false
				var released_key: String = _field_press_key
				_field_press_key = ""
				_field_press_btn = null
				if was_dragging:
					clamp_to_parent()
				else:
					field_clicked.emit(doc_id, released_key, btn.get_global_rect())
				btn.accept_event()
	elif event is InputEventMouseMotion and _field_press_active and _field_press_btn == btn:
		var mm := event as InputEventMouseMotion
		var pointer_pos: Vector2 = mm.global_position
		if (not _dragging) and pointer_pos.distance_to(_field_press_start) > DRAG_THRESHOLD_PX:
			_dragging = true
		if _dragging:
			global_position = pointer_pos - _drag_offset
			clamp_to_parent()
			btn.accept_event()


func _on_field_pressed(field_key: String, btn: Button) -> void:
	if not _red_pencil_mode:
		return
	move_to_front()
	doc_selected.emit(doc_id)
	field_clicked.emit(doc_id, field_key, btn.get_global_rect())


func set_selected(selected: bool) -> void:
	is_active_selection = selected
	if _clip_badge != null:
		_clip_badge.visible = not is_archive
	if _frame_fx != null:
		_frame_fx.queue_redraw()


func set_drop_hover(active: bool) -> void:
	if is_drop_hover == active:
		return
	is_drop_hover = active
	if _frame_fx != null:
		_frame_fx.queue_redraw()


func set_red_pencil_mode(active: bool) -> void:
	_red_pencil_mode = active
	var bg: Color = ARCHIVE_BG if is_archive else ThemeScript.PAPER_DOC
	var hover_border: Color = ThemeScript.RED_PENCIL_LINE if active else ThemeScript.INK_SECONDARY
	for key in _field_buttons.keys():
		var field_btn: Button = _field_buttons[key]
		ThemeScript.apply_button_style(
			field_btn,
			bg,
			bg.darkened(0.06),
			ARCHIVE_BORDER if is_archive else ThemeScript.PAPER_BORDER,
			ThemeScript.INK_PRIMARY,
			ThemeScript.FONT_BODY_MIN,
			2,
			10,
			6,
			hover_border
		)
		if str(key) == "doc_id":
			field_btn.add_theme_font_override("font", ThemeScript.get_typewriter_font())


func get_field_global_rect(field_key: String) -> Rect2:
	if _field_buttons.has(field_key):
		var field_btn: Button = _field_buttons[field_key]
		return field_btn.get_global_rect()
	return Rect2()


func show_evidence_summary(summary: String) -> void:
	if _doc_evidence_lbl == null:
		return
	_doc_evidence_lbl.text = "紅筆實證：%s" % summary
	_doc_evidence_lbl.visible = true


func show_prosecute_note(note_text: String, is_unproven: bool) -> void:
	if _prosecute_note_lbl == null:
		return
	if note_text.is_empty():
		_prosecute_note_lbl.visible = false
		return
	var col: Color = ThemeScript.RED_PENCIL_LINE if is_unproven else ThemeScript.STAMP_PROSECUTE
	ThemeScript.apply_label_style(_prosecute_note_lbl, ThemeScript.FONT_META, col, false, true)
	_prosecute_note_lbl.text = note_text
	_prosecute_note_lbl.visible = true


func get_status_badge_text() -> String:
	return _clip_lbl.text if _clip_lbl != null else ""


func get_prosecute_note_text() -> String:
	return _prosecute_note_lbl.text if (_prosecute_note_lbl != null and _prosecute_note_lbl.visible) else ""


func _update_status_badge_for_stamp(stamp_type: String) -> void:
	if _clip_badge == null or _clip_lbl == null:
		return
	_is_stamped = true
	var badge_text: String = "已批覆"
	var bg_col := Color("#585E63")
	var bd_col := Color("#3B4044")
	if stamp_type == SimConst.STAMP_APPROVE:
		badge_text = "已核准"
		bg_col = Color("#465C50")
		bd_col = Color("#2C3B33")
	elif stamp_type == SimConst.STAMP_REDUCE:
		badge_text = "已核減"
		bg_col = Color("#485764")
		bd_col = Color("#303B45")
	elif stamp_type == SimConst.STAMP_REJECT:
		badge_text = "已駁回"
		bg_col = Color("#6B4542")
		bd_col = Color("#492E2C")
	elif stamp_type == SimConst.STAMP_PROSECUTE:
		badge_text = "已移送"
		bg_col = Color("#57475B")
		bd_col = Color("#3B2F3E")
	elif stamp_type == SimConst.STAMP_GREY_PEN:
		badge_text = "已補登"
		bg_col = Color("#585E63")
		bd_col = Color("#3B4044")
	_clip_lbl.text = badge_text
	_clip_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(bg_col, bd_col, 2, 10, 2))
	ThemeScript.apply_label_style(_clip_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
	_clip_badge.visible = not is_archive


func show_stamp_imprint(stamp_type: String, allocated_b: float, reduced_b: float, animate_bump: bool = false) -> void:
	if _stamp_badge == null:
		return
	if stamp_type == SimConst.STAMP_APPROVE:
		_stamp_word = "GENEHMIGT"
		_stamp_sub = "核准"
		_stamp_color = ThemeScript.STAMP_APPROVE
		_stamp_detail_txt = ("實撥 %.0f 億馬克" % allocated_b) if abs(allocated_b - round(allocated_b)) < 0.001 else ("實撥 %.1f 億馬克" % allocated_b)
	elif stamp_type == SimConst.STAMP_REDUCE:
		_stamp_word = "GEKÜRZT"
		_stamp_sub = "核減"
		_stamp_color = ThemeScript.STAMP_REDUCE
		_stamp_detail_txt = ("核減 %.0f 億　實撥 %.0f 億" % [reduced_b, allocated_b]) if (abs(reduced_b - round(reduced_b)) < 0.001 and abs(allocated_b - round(allocated_b)) < 0.001) else ("核減 %.1f 億　實撥 %.1f 億" % [reduced_b, allocated_b])
	elif stamp_type == SimConst.STAMP_REJECT:
		_stamp_word = "ABGELEHNT"
		_stamp_sub = "駁回"
		_stamp_color = ThemeScript.STAMP_REJECT
		_stamp_detail_txt = "不予動支"
	elif stamp_type == SimConst.STAMP_PROSECUTE:
		_stamp_word = "PRÜFUNG"
		_stamp_sub = "移送查辦"
		_stamp_color = ThemeScript.STAMP_PROSECUTE
		_stamp_detail_txt = "送交審計院"
	elif stamp_type == SimConst.STAMP_GREY_PEN:
		_stamp_word = "ÄNDERUNG"
		_stamp_sub = "灰色鋼筆"
		_stamp_color = ThemeScript.PEN_GREY_INK
		_stamp_detail_txt = "緩辦改列 %.0f 億" % allocated_b
	else:
		_stamp_word = stamp_type
		_stamp_sub = ""
		_stamp_color = ThemeScript.STAMP_APPROVE
		_stamp_detail_txt = "實撥 %.0f 億馬克" % allocated_b

	_update_status_badge_for_stamp(stamp_type)
	_stamp_badge.visible = true
	_stamp_badge.queue_redraw()
	if _stamp_tween != null and _stamp_tween.is_valid():
		_stamp_tween.kill()
	if animate_bump:
		_stamp_badge.pivot_offset = _stamp_badge.size * 0.5
		if _stamp_badge.pivot_offset == Vector2.ZERO:
			_stamp_badge.pivot_offset = Vector2(265.0, 47.0)
		_stamp_badge.scale = Vector2(1.22, 1.22)
		_stamp_tween = create_tween()
		_stamp_tween.set_trans(Tween.TRANS_QUART)
		_stamp_tween.set_ease(Tween.EASE_OUT)
		_stamp_tween.tween_property(_stamp_badge, "scale", Vector2.ONE, 0.09)
	else:
		_stamp_badge.scale = Vector2.ONE


func clamp_to_parent() -> void:
	var parent_ctrl := get_parent() as Control
	if parent_ctrl == null:
		return
	var psize: Vector2 = parent_ctrl.size
	var card_size: Vector2 = size
	var min_x: float = float(ThemeScript.SAFE_MARGIN) - max(0.0, card_size.x - float(ThemeScript.MIN_GRAB_MARGIN))
	var max_x: float = psize.x - float(ThemeScript.SAFE_MARGIN) - float(ThemeScript.MIN_GRAB_MARGIN)
	var min_y: float = float(ThemeScript.SAFE_MARGIN)
	var max_y: float = psize.y - float(ThemeScript.SAFE_MARGIN) - float(ThemeScript.MIN_GRAB_MARGIN)
	if max_x < min_x:
		max_x = min_x
	if max_y < min_y:
		max_y = min_y
	position.x = clamp(position.x, min_x, max_x)
	position.y = clamp(position.y, min_y, max_y)
	moved.emit(doc_id)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_offset = mb.global_position - global_position
				move_to_front()
				doc_selected.emit(doc_id)
			else:
				_dragging = false
				clamp_to_parent()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		global_position = mm.global_position - _drag_offset
		clamp_to_parent()
