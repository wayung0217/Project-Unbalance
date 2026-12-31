class_name PaperCard
extends PanelContainer

signal doc_selected(doc_id: String)
signal field_clicked(doc_id: String, field_key: String, global_rect: Rect2)
signal moved(doc_id: String)
signal collapse_requested(doc_id: String)

const ThemeScript = preload("res://ui/office_theme.gd")
const SimConst = preload("res://data/sim_constants.gd")

var doc_id: String = ""
var is_archive: bool = false
var is_active_selection: bool = false
var _red_pencil_mode: bool = false
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _field_buttons: Dictionary = {}
var _active_border_panel: PanelContainer
var _stamp_badge: PanelContainer
var _stamp_title: Label
var _stamp_detail: Label
var _doc_evidence_lbl: Label


func setup_desk_document(doc_data: Dictionary) -> void:
	doc_id = str(doc_data.get("doc_id", ""))
	is_archive = false
	name = "Paper_" + doc_id
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	custom_minimum_size = Vector2(580, 0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 0, 0))
	_build_body(doc_data, ThemeScript.PAPER_DOC, "中央統籌公文")
	call_deferred("_fit_compact_height", 580.0)


func setup_archive_document(arch_data: Dictionary) -> void:
	doc_id = str(arch_data.get("doc_id", ""))
	is_archive = true
	name = "Archive_" + doc_id
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	custom_minimum_size = Vector2(500, 0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.CARBON_LIGHT, ThemeScript.INK_SECONDARY, 2, 0, 0))
	_build_archive_body(arch_data)
	call_deferred("_fit_compact_height", 500.0)


func _fit_compact_height(target_w: float) -> void:
	if not is_instance_valid(self):
		return
	var min_sz: Vector2 = get_combined_minimum_size()
	size = Vector2(max(target_w, min_sz.x), min_sz.y)


func _build_body(doc_data: Dictionary, bg: Color, tag_text: String) -> void:
	var outer := PanelContainer.new()
	outer.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_theme_stylebox_override("panel", ThemeScript.make_box(bg, ThemeScript.PAPER_BORDER, 1, 16, 14))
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
	doc_title.custom_minimum_size = Vector2(520, 0)
	ThemeScript.apply_label_style(doc_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_title)

	var sep := ColorRect.new()
	sep.color = ThemeScript.PAPER_BORDER
	sep.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(sep)

	var amount_text: String = "請款額　%.0f 億馬克" % float(doc_data.get("requested_amount_b", 0.0))
	_add_inspect_field(vbox, "doc_id", "統一文號", doc_id, bg)
	_add_inspect_field(vbox, "department", "主管部門", str(doc_data.get("department_id", "")), bg)
	_add_inspect_field(vbox, "presenter", "呈報人員", str(doc_data.get("presenter_name", "")), bg)
	_add_inspect_field(vbox, "requested_amount", "申請總額", amount_text, bg)

	var doc_sample_lbl := Label.new()
	doc_sample_lbl.text = str(doc_data.get("sample_title", ""))
	doc_sample_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(doc_sample_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_sample_lbl)

	var fields: Dictionary = doc_data.get("fields", {})
	for key in fields.keys():
		var fdata: Dictionary = fields[key]
		_add_inspect_field(vbox, str(key), str(fdata.get("label", "")), str(fdata.get("value_text", "")), bg)

	_doc_evidence_lbl = Label.new()
	_doc_evidence_lbl.visible = false
	_doc_evidence_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_doc_evidence_lbl.custom_minimum_size = Vector2(520, 0)
	ThemeScript.apply_label_style(_doc_evidence_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE)
	vbox.add_child(_doc_evidence_lbl)

	_stamp_badge = PanelContainer.new()
	_stamp_badge.visible = false
	var stamp_vbox := VBoxContainer.new()
	stamp_vbox.add_theme_constant_override("separation", 2)
	_stamp_badge.add_child(stamp_vbox)
	_stamp_title = Label.new()
	_stamp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_stamp_title, ThemeScript.FONT_STAMP, ThemeScript.STAMP_APPROVE)
	stamp_vbox.add_child(_stamp_title)
	_stamp_detail = Label.new()
	_stamp_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_stamp_detail, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
	stamp_vbox.add_child(_stamp_detail)
	vbox.add_child(_stamp_badge)


func _build_archive_body(arch_data: Dictionary) -> void:
	var outer := PanelContainer.new()
	outer.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.CARBON_LIGHT, ThemeScript.INK_SECONDARY, 1, 14, 12))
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
	doc_tag.text = "複寫舊檔"
	doc_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(doc_tag, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	top_row.add_child(doc_tag)

	var collapse_btn := Button.new()
	collapse_btn.name = "CollapseBtn_" + doc_id
	collapse_btn.text = "歸還"
	ThemeScript.apply_button_style(
		collapse_btn,
		ThemeScript.CARBON_LIGHT.darkened(0.05),
		ThemeScript.CARBON_LIGHT.darkened(0.12),
		ThemeScript.INK_SECONDARY,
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
	doc_title.custom_minimum_size = Vector2(440, 0)
	ThemeScript.apply_label_style(doc_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_title)

	var doc_cat := Label.new()
	doc_cat.text = str(arch_data.get("category_label", ""))
	ThemeScript.apply_label_style(doc_cat, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_cat)

	_add_inspect_field(vbox, "doc_id", "統一文號", doc_id, ThemeScript.CARBON_LIGHT)

	var sep := ColorRect.new()
	sep.color = ThemeScript.INK_SECONDARY
	sep.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(sep)

	var fields: Dictionary = arch_data.get("fields", {})
	for key in fields.keys():
		var fdata: Dictionary = fields[key]
		_add_inspect_field(vbox, str(key), str(fdata.get("label", "")), str(fdata.get("value_text", "")), ThemeScript.CARBON_LIGHT)


func _add_inspect_field(parent: VBoxContainer, field_key: String, label_text: String, value_text: String, bg: Color) -> void:
	var field_btn := Button.new()
	field_btn.name = "Field_" + field_key
	field_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	field_btn.text = "%s　%s" % [label_text, value_text]
	field_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	field_btn.custom_minimum_size = Vector2(440 if is_archive else 520, 0)
	field_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	ThemeScript.apply_button_style(
		field_btn,
		bg,
		bg.darkened(0.06),
		ThemeScript.PAPER_BORDER,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_BODY_MIN,
		1,
		10,
		6,
		ThemeScript.INK_SECONDARY
	)
	field_btn.pressed.connect(_on_field_pressed.bind(field_key, field_btn))
	parent.add_child(field_btn)
	_field_buttons[field_key] = field_btn


func _on_field_pressed(field_key: String, btn: Button) -> void:
	move_to_front()
	doc_selected.emit(doc_id)
	field_clicked.emit(doc_id, field_key, btn.get_global_rect())


func set_selected(selected: bool) -> void:
	is_active_selection = selected
	if _active_border_panel == null:
		return
	var bg: Color = ThemeScript.CARBON_LIGHT if is_archive else ThemeScript.PAPER_DOC
	var border_col: Color = ThemeScript.BRASS_PRIMARY if selected else (ThemeScript.INK_SECONDARY if is_archive else ThemeScript.PAPER_BORDER)
	var border_w: int = 3 if selected else 1
	_active_border_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(bg, border_col, border_w, 16 if not is_archive else 14, 14 if not is_archive else 12))


func set_red_pencil_mode(active: bool) -> void:
	_red_pencil_mode = active
	var bg: Color = ThemeScript.CARBON_LIGHT if is_archive else ThemeScript.PAPER_DOC
	var hover_border: Color = ThemeScript.RED_PENCIL_LINE if active else ThemeScript.INK_SECONDARY
	for key in _field_buttons.keys():
		var field_btn: Button = _field_buttons[key]
		ThemeScript.apply_button_style(
			field_btn,
			bg,
			bg.darkened(0.06),
			ThemeScript.PAPER_BORDER,
			ThemeScript.INK_PRIMARY,
			ThemeScript.FONT_BODY_MIN,
			1,
			10,
			6,
			hover_border
		)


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
	call_deferred("_fit_compact_height", 500.0 if is_archive else 580.0)


func show_stamp_imprint(stamp_type: String, allocated_b: float, reduced_b: float) -> void:
	if _stamp_badge == null:
		return
	var display_word: String = stamp_type
	var color: Color = ThemeScript.STAMP_APPROVE
	var detail: String = "實撥 %.0f 億馬克" % allocated_b
	if stamp_type == SimConst.STAMP_APPROVE:
		display_word = "GENEHMIGT"
		color = ThemeScript.STAMP_APPROVE
		detail = "已核准　%.0f 億馬克" % allocated_b
	elif stamp_type == SimConst.STAMP_REDUCE:
		display_word = "GEKÜRZT"
		color = ThemeScript.STAMP_REDUCE
		detail = "核減 %.0f 億　實撥 %.0f 億" % [reduced_b, allocated_b]
	elif stamp_type == SimConst.STAMP_REJECT:
		display_word = "ABGELEHNT"
		color = ThemeScript.STAMP_REJECT
		detail = "已駁回　不予動支"
	elif stamp_type == SimConst.STAMP_PROSECUTE:
		display_word = "PRÜFUNG"
		color = ThemeScript.STAMP_PROSECUTE
		detail = "已移送審計院查辦"
	elif stamp_type == SimConst.STAMP_GREY_PEN:
		display_word = "灰色鋼筆"
		color = ThemeScript.PEN_GREY_INK
		detail = "緩辦改列　%.0f 億馬克" % allocated_b
	var box_bg := ThemeScript.PAPER_DOC.darkened(0.04)
	_stamp_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(box_bg, color, 2, 12, 8))
	ThemeScript.apply_label_style(_stamp_title, ThemeScript.FONT_STAMP, color)
	_stamp_title.text = display_word
	_stamp_detail.text = detail
	_stamp_badge.visible = true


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
				_drag_offset = get_global_mouse_position() - global_position
				move_to_front()
				doc_selected.emit(doc_id)
			else:
				_dragging = false
				clamp_to_parent()
	elif event is InputEventMouseMotion and _dragging:
		global_position = get_global_mouse_position() - _drag_offset
		clamp_to_parent()
