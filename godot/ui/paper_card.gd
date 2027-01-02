class_name PaperCard
extends PanelContainer

signal doc_selected(doc_id: String)
signal field_clicked(doc_id: String, field_key: String, global_rect: Rect2)
signal moved(doc_id: String)
signal collapse_requested(doc_id: String)
signal character_link_clicked(char_id: String)

const ThemeScript = preload("res://ui/office_theme.gd")
const SimConst = preload("res://data/sim_constants.gd")
const CharPopupScript = preload("res://ui/character_card_popup.gd")

const DESK_CARD_SIZE := Vector2(672.0, 680.0)
const ARCHIVE_CARD_SIZE := Vector2(510.0, 540.0)
const ARCHIVE_BG := Color("#CBD3DA")
const ARCHIVE_BORDER := Color("#6E7B86")
const AMOUNT_HERO_BG := Color("#E5D8BE")
const CONSEQUENCE_BG := Color("#EDE3CA")
const FORM_LABEL_BG := Color("#E6DBC2")
const VERIFIED_CLEAN_BG := Color("#DDE7DF")
const DEPUTY_AUDIT_BG := Color("#EFE1CC")
const GAZETTE_RULE_BG := Color("#2C343A")
const GAZETTE_HEADER_BG := Color("#B8C3CD")
const DRAG_THRESHOLD_PX := 6.0

var doc_id: String = ""
var quarter_index: int = 1
var is_archive: bool = false
var is_active_selection: bool = false
var is_drop_hover: bool = false
var _red_pencil_mode: bool = false
var _link_labels: Array[RichTextLabel] = []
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
var _doc_clean_panel: PanelContainer
var _doc_clean_lbl: Label
var _deputy_audit_panel: PanelContainer
var _narrative_deputy_audit_lbl: Label
var _conseq_panel: PanelContainer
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


func setup_desk_document(doc_data: Dictionary, p_quarter_index: int = 1) -> void:
	doc_id = str(doc_data.get("doc_id", ""))
	quarter_index = p_quarter_index
	is_archive = false
	_link_labels.clear()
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
	var min_sz: Vector2 = get_combined_minimum_size()
	size = Vector2(max(target.x, min_sz.x), max(target.y, min_sz.y))
	if _frame_fx != null:
		_frame_fx.size = size
		_frame_fx.queue_redraw()


func setup_archive_document(arch_data: Dictionary, p_quarter_index: int = 1) -> void:
	doc_id = str(arch_data.get("doc_id", ""))
	quarter_index = p_quarter_index
	is_archive = true
	_link_labels.clear()
	name = "Archive_" + doc_id
	custom_minimum_size = ARCHIVE_CARD_SIZE
	size = ARCHIVE_CARD_SIZE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeScript.make_box(ARCHIVE_BG, ARCHIVE_BORDER, 0, 0, 0))
	_build_archive_body(arch_data)
	_attach_frame_fx()
	call_deferred("_enforce_card_size")


func _attach_frame_fx() -> void:
	_frame_fx = CardFrameFx.new(self)
	add_child(_frame_fx)


class HoverFrameFx extends Control:
	var active_border: bool = false
	var border_color: Color = ThemeScript.RED_PENCIL_LINE
	var border_width: float = 2.0

	func _init() -> void:
		name = "HoverFrameFx"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if not active_border:
			return
		var half: float = border_width * 0.5
		var r := Rect2(Vector2(half, half), Vector2(max(0.0, size.x - border_width), max(0.0, size.y - border_width)))
		draw_rect(r, border_color, false, border_width)


class DualColFieldButton extends Button:
	signal char_link_clicked(char_id: String)

	var _content: HBoxContainer
	var _key_bg: ColorRect
	var _key_lbl: Label
	var _val_lbl: Label
	var _val_rich: RichTextLabel
	var _note_rich: RichTextLabel
	var _hover_fx: HoverFrameFx
	var _red_active: bool = false
	var _hovered_row: bool = false
	var _min_width: float = 626.0
	var _key_width: float = 152.0
	var _pad_h: float = 10.0
	var _pad_v: float = 6.0
	var _label_text: String = ""
	var _value_text: String = ""
	var _personal_note: String = ""
	var _quarter_index: int = 1

	func setup_dual_column(field_key: String, label_text: String, value_text: String, min_width: float = 626.0, personal_note: String = "", p_quarter_index: int = 1) -> void:
		_min_width = min_width
		_label_text = label_text
		_value_text = value_text
		_personal_note = personal_note
		_quarter_index = p_quarter_index
		text = ""
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true
		_content = HBoxContainer.new()
		_content.mouse_filter = Control.MOUSE_FILTER_PASS
		_content.set_anchors_preset(Control.PRESET_FULL_RECT)
		_content.add_theme_constant_override("separation", 0)
		add_child(_content)

		_key_bg = ColorRect.new()
		_key_bg.color = FORM_LABEL_BG
		_key_bg.custom_minimum_size = Vector2(_key_width, 0.0)
		_key_bg.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_key_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(_key_bg)

		var key_pad := MarginContainer.new()
		key_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		key_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
		key_pad.add_theme_constant_override("margin_left", 8)
		key_pad.add_theme_constant_override("margin_right", 8)
		key_pad.add_theme_constant_override("margin_top", int(_pad_v))
		key_pad.add_theme_constant_override("margin_bottom", int(_pad_v))
		_key_bg.add_child(key_pad)

		_key_lbl = Label.new()
		_key_lbl.name = "narrative_field_lbl_" + field_key
		_key_lbl.text = label_text
		_key_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_key_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(_key_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY, false, true)
		key_pad.add_child(_key_lbl)

		var v_div := ColorRect.new()
		v_div.color = ThemeScript.PAPER_BORDER
		v_div.custom_minimum_size = Vector2(1.0, 0.0)
		v_div.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(v_div)

		var val_pad := MarginContainer.new()
		val_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val_pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
		val_pad.mouse_filter = Control.MOUSE_FILTER_PASS
		val_pad.add_theme_constant_override("margin_left", int(_pad_h))
		val_pad.add_theme_constant_override("margin_right", int(_pad_h))
		val_pad.add_theme_constant_override("margin_top", int(_pad_v))
		val_pad.add_theme_constant_override("margin_bottom", int(_pad_v))
		_content.add_child(val_pad)

		var val_stack := VBoxContainer.new()
		val_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val_stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		val_stack.mouse_filter = Control.MOUSE_FILTER_PASS
		val_stack.add_theme_constant_override("separation", 4)
		val_pad.add_child(val_stack)

		var val_holder := Control.new()
		val_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val_holder.mouse_filter = Control.MOUSE_FILTER_PASS
		var avail_w: float = max(_min_width, size.x)
		var val_w: float = max(140.0, avail_w - _key_width - 1.0 - _pad_h * 2.0)
		var val_h_est: float = ThemeScript.get_serif_bold_font().get_multiline_string_size(value_text, HORIZONTAL_ALIGNMENT_LEFT, val_w, ThemeScript.FONT_BODY_MIN).y
		val_holder.custom_minimum_size = Vector2(0.0, max(24.0, ceil(val_h_est)))
		val_stack.add_child(val_holder)

		_val_lbl = Label.new()
		_val_lbl.name = "narrative_field_val_" + field_key
		_val_lbl.text = value_text
		_val_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		_val_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_val_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(_val_lbl, ThemeScript.FONT_BODY_MIN, Color(ThemeScript.INK_PRIMARY.r, ThemeScript.INK_PRIMARY.g, ThemeScript.INK_PRIMARY.b, 0.0), false, true)
		val_holder.add_child(_val_lbl)

		var val_bb: String = CharPopupScript.format_bbcode_with_names(value_text, _quarter_index, false)
		_val_rich = RichTextLabel.new()
		_val_rich.name = "narrative_field_rich_" + field_key
		_val_rich.bbcode_enabled = true
		_val_rich.fit_content = true
		_val_rich.scroll_active = false
		_val_rich.set_anchors_preset(Control.PRESET_FULL_RECT)
		_val_rich.mouse_filter = Control.MOUSE_FILTER_PASS
		_val_rich.meta_underlined = false
		_val_rich.add_theme_font_override("normal_font", ThemeScript.get_serif_bold_font())
		_val_rich.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_BODY_MIN)
		_val_rich.add_theme_color_override("default_color", ThemeScript.INK_PRIMARY)
		_val_rich.text = val_bb
		_val_rich.meta_clicked.connect(func(meta: Variant) -> void:
			if not _red_active:
				char_link_clicked.emit(str(meta))
		)
		val_holder.add_child(_val_rich)

		if not _personal_note.is_empty():
			var note_panel := PanelContainer.new()
			note_panel.mouse_filter = Control.MOUSE_FILTER_PASS
			note_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(Color("#EFE2D6"), Color("#7A2E22"), 0, 0, 0))
			val_stack.add_child(note_panel)

			var note_row := HBoxContainer.new()
			note_row.mouse_filter = Control.MOUSE_FILTER_PASS
			note_row.add_theme_constant_override("separation", 0)
			note_panel.add_child(note_row)

			var note_bar := ColorRect.new()
			note_bar.color = Color("#7A2E22")
			note_bar.custom_minimum_size = Vector2(3.0, 0.0)
			note_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			note_row.add_child(note_bar)

			var note_pad := MarginContainer.new()
			note_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			note_pad.mouse_filter = Control.MOUSE_FILTER_PASS
			note_pad.add_theme_constant_override("margin_left", 8)
			note_pad.add_theme_constant_override("margin_right", 8)
			note_pad.add_theme_constant_override("margin_top", 4)
			note_pad.add_theme_constant_override("margin_bottom", 4)
			note_row.add_child(note_pad)

			var close_i: String = "[" + String.chr(47) + "i]"
			var note_linked: String = CharPopupScript.format_bbcode_with_names(_personal_note, _quarter_index, false)
			_note_rich = RichTextLabel.new()
			_note_rich.name = "narrative_weber_note_" + field_key
			_note_rich.bbcode_enabled = true
			_note_rich.fit_content = true
			_note_rich.scroll_active = false
			_note_rich.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_note_rich.mouse_filter = Control.MOUSE_FILTER_PASS
			_note_rich.meta_underlined = false
			_note_rich.add_theme_font_override("normal_font", ThemeScript.get_serif_font())
			_note_rich.add_theme_font_override("italics_font", ThemeScript.get_serif_font())
			_note_rich.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_META)
			_note_rich.add_theme_font_size_override("italics_font_size", ThemeScript.FONT_META)
			_note_rich.add_theme_color_override("default_color", Color("#7A2E22"))
			_note_rich.text = "[i]✎ 韋伯自註：%s%s" % [note_linked, close_i]
			_note_rich.meta_clicked.connect(func(meta: Variant) -> void:
				if not _red_active:
					char_link_clicked.emit(str(meta))
			)
			note_pad.add_child(_note_rich)

		_hover_fx = HoverFrameFx.new()
		add_child(_hover_fx)
		mouse_entered.connect(_on_row_hover.bind(true))
		mouse_exited.connect(_on_row_hover.bind(false))

		custom_minimum_size = _calc_required_size()

	func set_red_hover_active(active: bool) -> void:
		_red_active = active
		var mf: Control.MouseFilter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_PASS
		if _val_rich != null:
			_val_rich.mouse_filter = mf
		if _note_rich != null:
			_note_rich.mouse_filter = mf
		_sync_hover_fx()

	func _on_row_hover(entered: bool) -> void:
		_hovered_row = entered
		_sync_hover_fx()

	func _sync_hover_fx() -> void:
		if _hover_fx == null:
			return
		_hover_fx.active_border = _hovered_row and _red_active
		_hover_fx.border_color = ThemeScript.RED_PENCIL_LINE
		_hover_fx.border_width = 2.0
		_hover_fx.queue_redraw()

	func _calc_required_size() -> Vector2:
		var avail_w: float = max(_min_width, size.x)
		var val_w: float = max(140.0, avail_w - _key_width - 1.0 - _pad_h * 2.0)
		var key_font: Font = ThemeScript.get_serif_bold_font()
		var val_font: Font = ThemeScript.get_serif_bold_font()
		var key_h: float = key_font.get_multiline_string_size(_label_text, HORIZONTAL_ALIGNMENT_CENTER, _key_width - 16.0, ThemeScript.FONT_META).y
		var val_h: float = val_font.get_multiline_string_size(_value_text, HORIZONTAL_ALIGNMENT_LEFT, val_w, ThemeScript.FONT_BODY_MIN).y
		var note_h: float = 0.0
		if not _personal_note.is_empty():
			var note_font: Font = ThemeScript.get_serif_font()
			note_h = note_font.get_multiline_string_size("✎ 韋伯自註：" + _personal_note, HORIZONTAL_ALIGNMENT_LEFT, val_w - 20.0, ThemeScript.FONT_META).y + 18.0
		var total_h: float = max(key_h, val_h + note_h) + _pad_v * 2.0 + 10.0
		return Vector2(_min_width, max(42.0, ceil(total_h)))

	func _get_minimum_size() -> Vector2:
		return _calc_required_size()


class PriceGazetteRowButton extends Button:
	var _content: HBoxContainer
	var _hover_fx: HoverFrameFx
	var _red_active: bool = false
	var _hovered_row: bool = false
	var _min_width: float = 470.0
	var _col_item_w: float = 140.0
	var _col_off_w: float = 164.0
	var _col_mkt_w: float = 164.0
	var _item_text: String = ""
	var _official_text: String = ""
	var _market_text: String = ""

	func setup_gazette_row(field_key: String, item_text: String, official_text: String, market_text: String, min_width: float = 470.0) -> void:
		_min_width = min_width
		_item_text = item_text
		_official_text = official_text
		_market_text = market_text
		_col_item_w = 140.0
		_col_off_w = floor((min_width - _col_item_w - 2.0) * 0.5)
		_col_mkt_w = max(120.0, min_width - _col_item_w - _col_off_w - 2.0)
		text = ""
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true
		_content = HBoxContainer.new()
		_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.set_anchors_preset(Control.PRESET_FULL_RECT)
		_content.add_theme_constant_override("separation", 0)
		add_child(_content)

		_add_cell("narrative_gz_item_" + field_key, item_text, _col_item_w, ThemeScript.INK_PRIMARY, false, true, HORIZONTAL_ALIGNMENT_LEFT)
		_add_v_div()
		_add_cell("narrative_gz_off_" + field_key, official_text, _col_off_w, ThemeScript.INK_PRIMARY, false, true, HORIZONTAL_ALIGNMENT_LEFT)
		_add_v_div()
		_add_cell("narrative_gz_mkt_" + field_key, market_text, _col_mkt_w, ThemeScript.INK_SECONDARY, false, false, HORIZONTAL_ALIGNMENT_LEFT)

		_hover_fx = HoverFrameFx.new()
		add_child(_hover_fx)
		mouse_entered.connect(_on_row_hover.bind(true))
		mouse_exited.connect(_on_row_hover.bind(false))

		custom_minimum_size = _calc_required_size()

	func set_red_hover_active(active: bool) -> void:
		_red_active = active
		_sync_hover_fx()

	func _on_row_hover(entered: bool) -> void:
		_hovered_row = entered
		_sync_hover_fx()

	func _sync_hover_fx() -> void:
		if _hover_fx == null:
			return
		_hover_fx.active_border = _hovered_row and _red_active
		_hover_fx.border_color = ThemeScript.RED_PENCIL_LINE
		_hover_fx.border_width = 2.0
		_hover_fx.queue_redraw()

	func _add_v_div() -> void:
		var d := ColorRect.new()
		d.color = ARCHIVE_BORDER
		d.custom_minimum_size = Vector2(1.0, 0.0)
		d.size_flags_vertical = Control.SIZE_EXPAND_FILL
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(d)

	func _add_cell(lbl_name: String, txt: String, col_w: float, col: Color, force_mono: bool, force_bold: bool, align: HorizontalAlignment) -> void:
		var pad := MarginContainer.new()
		pad.custom_minimum_size = Vector2(col_w, 0.0)
		pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad.add_theme_constant_override("margin_left", 6)
		pad.add_theme_constant_override("margin_right", 4)
		pad.add_theme_constant_override("margin_top", 6)
		pad.add_theme_constant_override("margin_bottom", 6)
		_content.add_child(pad)

		var lbl := Label.new()
		lbl.name = lbl_name
		lbl.text = txt
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.horizontal_alignment = align
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(lbl, ThemeScript.FONT_META, col, force_mono, force_bold)
		pad.add_child(lbl)

	func _calc_required_size() -> Vector2:
		var f_reg: Font = ThemeScript.get_serif_font()
		var f_bold: Font = ThemeScript.get_serif_bold_font()
		var h1: float = f_bold.get_multiline_string_size(_item_text, HORIZONTAL_ALIGNMENT_LEFT, _col_item_w - 14.0, ThemeScript.FONT_META).y
		var h2: float = f_bold.get_multiline_string_size(_official_text, HORIZONTAL_ALIGNMENT_LEFT, _col_off_w - 14.0, ThemeScript.FONT_META).y
		var h3: float = f_reg.get_multiline_string_size(_market_text, HORIZONTAL_ALIGNMENT_LEFT, _col_mkt_w - 14.0, ThemeScript.FONT_META).y
		return Vector2(_min_width, max(44.0, ceil(max(h1, max(h2, h3))) + 18.0))

	func _get_minimum_size() -> Vector2:
		return _calc_required_size()


func _format_billions_short(val: float) -> String:
	return ("%.0f 億" % val) if abs(val - round(val)) < 0.001 else ("%.1f 億" % val)


func _build_body(doc_data: Dictionary, bg: Color, _tag_text: String) -> void:
	var outer := PanelContainer.new()
	outer.custom_minimum_size = DESK_CARD_SIZE
	outer.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_theme_stylebox_override("panel", ThemeScript.make_box(bg, ThemeScript.PAPER_BORDER, 2, 18, 12))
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

	var doc_id_lbl := Label.new()
	doc_id_lbl.name = "DocIdMetaLabel_" + doc_id
	doc_id_lbl.text = doc_id
	ThemeScript.apply_label_style(doc_id_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY, true)
	doc_id_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_id_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_row.add_child(doc_id_lbl)

	_clip_badge = PanelContainer.new()
	_clip_badge.name = "ActiveClipBadge_" + doc_id
	_clip_badge.visible = true
	_clip_badge.mouse_filter = Control.MOUSE_FILTER_PASS
	_clip_badge.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_SHADOW, 2, 10, 2))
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
		2,
		10,
		2,
		ThemeScript.INK_PRIMARY
	)
	collapse_btn.pressed.connect(func() -> void: collapse_requested.emit(doc_id))
	top_row.add_child(collapse_btn)

	var hero_row := HBoxContainer.new()
	hero_row.mouse_filter = Control.MOUSE_FILTER_PASS
	hero_row.add_theme_constant_override("separation", 14)
	hero_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hero_row)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.mouse_filter = Control.MOUSE_FILTER_PASS
	title_col.add_theme_constant_override("separation", 6)
	hero_row.add_child(title_col)

	var short_title_txt: String = str(doc_data.get("short_title", ""))
	var display_title: String = short_title_txt if not short_title_txt.is_empty() else str(doc_data.get("title", ""))
	var doc_title := Label.new()
	doc_title.name = "narrative_doc_title"
	doc_title.text = display_title
	doc_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	doc_title.custom_minimum_size = Vector2(360.0, 0.0)
	ThemeScript.apply_label_style(doc_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY, false, true)
	title_col.add_child(doc_title)

	var short_pres_txt: String = str(doc_data.get("short_presenter", ""))
	var display_presenter: String = short_pres_txt if not short_pres_txt.is_empty() else str(doc_data.get("presenter_name", ""))
	var pres_holder := Control.new()
	pres_holder.custom_minimum_size = Vector2(360.0, 26.0)
	pres_holder.mouse_filter = Control.MOUSE_FILTER_PASS
	title_col.add_child(pres_holder)

	var doc_presenter := Label.new()
	doc_presenter.name = "narrative_doc_presenter"
	doc_presenter.text = display_presenter
	doc_presenter.set_anchors_preset(Control.PRESET_FULL_RECT)
	doc_presenter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	doc_presenter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(doc_presenter, ThemeScript.FONT_META, Color(ThemeScript.INK_SECONDARY.r, ThemeScript.INK_SECONDARY.g, ThemeScript.INK_SECONDARY.b, 0.0))
	pres_holder.add_child(doc_presenter)

	var pres_rich := RichTextLabel.new()
	pres_rich.name = "narrative_doc_presenter_rich"
	pres_rich.bbcode_enabled = true
	pres_rich.fit_content = true
	pres_rich.scroll_active = false
	pres_rich.set_anchors_preset(Control.PRESET_FULL_RECT)
	pres_rich.mouse_filter = Control.MOUSE_FILTER_PASS
	pres_rich.meta_underlined = false
	pres_rich.add_theme_font_override("normal_font", ThemeScript.get_serif_font())
	pres_rich.add_theme_font_size_override("normal_font_size", ThemeScript.FONT_META)
	pres_rich.add_theme_color_override("default_color", ThemeScript.INK_SECONDARY)
	pres_rich.text = CharPopupScript.format_bbcode_with_names(display_presenter, quarter_index, false)
	pres_rich.meta_clicked.connect(func(meta: Variant) -> void:
		if not _red_pencil_mode:
			character_link_clicked.emit(str(meta))
	)
	pres_holder.add_child(pres_rich)
	_link_labels.append(pres_rich)

	var req_amt: float = float(doc_data.get("requested_amount_b", 0.0))
	var amount_btn := Button.new()
	amount_btn.name = "AmountHeroBox"
	amount_btn.text = ""
	amount_btn.custom_minimum_size = Vector2(156.0, 96.0)
	amount_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	amount_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	ThemeScript.apply_button_style(
		amount_btn,
		AMOUNT_HERO_BG,
		AMOUNT_HERO_BG.darkened(0.06),
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_META,
		2,
		8,
		6,
		ThemeScript.INK_PRIMARY
	)
	var amt_center := CenterContainer.new()
	amt_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	amt_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount_btn.add_child(amt_center)

	var amt_vbox := VBoxContainer.new()
	amt_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	amt_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	amt_vbox.add_theme_constant_override("separation", 2)
	amt_center.add_child(amt_vbox)

	var amt_top := Label.new()
	amt_top.text = "請款"
	amt_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amt_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(amt_top, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	amt_vbox.add_child(amt_top)

	var amt_num := Label.new()
	amt_num.name = "AmountHeroValue"
	amt_num.text = _format_billions_short(req_amt)
	amt_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amt_num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(amt_num, 28, ThemeScript.STAMP_REJECT, false, true)
	amt_vbox.add_child(amt_num)

	var amt_unit := Label.new()
	amt_unit.text = "帝國馬克"
	amt_unit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amt_unit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(amt_unit, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	amt_vbox.add_child(amt_unit)

	amount_btn.pressed.connect(_on_field_pressed.bind("requested_amount", amount_btn))
	amount_btn.gui_input.connect(_on_field_gui_input.bind("requested_amount", amount_btn))
	hero_row.add_child(amount_btn)
	_field_buttons["requested_amount"] = amount_btn

	var sep := ColorRect.new()
	sep.color = ThemeScript.PAPER_BORDER
	sep.custom_minimum_size = Vector2(0, 2)
	sep.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sep)

	var sample_txt: String = str(doc_data.get("sample_title", ""))
	if not sample_txt.is_empty():
		var doc_sample_lbl := Label.new()
		doc_sample_lbl.name = "narrative_sample_title"
		doc_sample_lbl.text = sample_txt
		doc_sample_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		doc_sample_lbl.custom_minimum_size = Vector2(622, 0)
		ThemeScript.apply_label_style(doc_sample_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
		vbox.add_child(doc_sample_lbl)

	var fields: Dictionary = doc_data.get("fields", {})
	var form_table := PanelContainer.new()
	form_table.name = "StandardFormTable"
	form_table.mouse_filter = Control.MOUSE_FILTER_PASS
	form_table.add_theme_stylebox_override("panel", ThemeScript.make_box(bg, ThemeScript.PAPER_BORDER, 2, 2, 2))
	vbox.add_child(form_table)

	var table_vbox := VBoxContainer.new()
	table_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	table_vbox.add_theme_constant_override("separation", 0)
	form_table.add_child(table_vbox)

	var f_keys: Array = fields.keys()
	for i in range(f_keys.size()):
		var key: String = str(f_keys[i])
		var fdata: Dictionary = fields[key]
		if i > 0:
			var row_div := ColorRect.new()
			row_div.color = ThemeScript.PAPER_BORDER
			row_div.custom_minimum_size = Vector2(0, 1)
			row_div.mouse_filter = Control.MOUSE_FILTER_PASS
			table_vbox.add_child(row_div)
		_add_inspect_field(
			table_vbox,
			key,
			str(fdata.get("label", "")),
			str(fdata.get("value_text", "")),
			bg,
			str(fdata.get("weber_personal_note", ""))
		)

	_doc_clean_panel = PanelContainer.new()
	_doc_clean_panel.name = "VerifiedCleanStrip"
	_doc_clean_panel.visible = false
	_doc_clean_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_doc_clean_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(VERIFIED_CLEAN_BG, ThemeScript.STAMP_APPROVE, 2, 10, 6))
	_doc_clean_lbl = Label.new()
	_doc_clean_lbl.name = "narrative_doc_clean"
	_doc_clean_lbl.visible = false
	_doc_clean_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_doc_clean_lbl.custom_minimum_size = Vector2(602, 0)
	ThemeScript.apply_label_style(_doc_clean_lbl, ThemeScript.FONT_META, ThemeScript.STAMP_APPROVE, false, true)
	_doc_clean_panel.add_child(_doc_clean_lbl)
	vbox.add_child(_doc_clean_panel)

	_doc_evidence_lbl = Label.new()
	_doc_evidence_lbl.name = "narrative_doc_evidence"
	_doc_evidence_lbl.visible = false
	_doc_evidence_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_doc_evidence_lbl.custom_minimum_size = Vector2(622, 0)
	ThemeScript.apply_label_style(_doc_evidence_lbl, ThemeScript.FONT_META, ThemeScript.RED_PENCIL_LINE)
	vbox.add_child(_doc_evidence_lbl)

	_deputy_audit_panel = PanelContainer.new()
	_deputy_audit_panel.name = "DeputyAuditStrip"
	_deputy_audit_panel.visible = false
	_deputy_audit_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_deputy_audit_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(DEPUTY_AUDIT_BG, ThemeScript.BRASS_SHADOW, 2, 0, 0))
	var dep_row := HBoxContainer.new()
	dep_row.mouse_filter = Control.MOUSE_FILTER_PASS
	dep_row.add_theme_constant_override("separation", 0)
	_deputy_audit_panel.add_child(dep_row)

	var dep_bar := ColorRect.new()
	dep_bar.color = ThemeScript.RED_PENCIL_LINE
	dep_bar.custom_minimum_size = Vector2(4.0, 0.0)
	dep_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	dep_row.add_child(dep_bar)

	var dep_pad := MarginContainer.new()
	dep_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dep_pad.mouse_filter = Control.MOUSE_FILTER_PASS
	dep_pad.add_theme_constant_override("margin_left", 12)
	dep_pad.add_theme_constant_override("margin_right", 12)
	dep_pad.add_theme_constant_override("margin_top", 8)
	dep_pad.add_theme_constant_override("margin_bottom", 8)
	dep_row.add_child(dep_pad)

	_narrative_deputy_audit_lbl = Label.new()
	_narrative_deputy_audit_lbl.name = "narrative_deputy_audit_conclusion"
	_narrative_deputy_audit_lbl.visible = false
	_narrative_deputy_audit_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_deputy_audit_lbl.custom_minimum_size = Vector2(510.0, 0.0)
	ThemeScript.apply_label_style(_narrative_deputy_audit_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
	dep_pad.add_child(_narrative_deputy_audit_lbl)
	vbox.add_child(_deputy_audit_panel)

	var plain_conseq: String = str(doc_data.get("plain_consequence", ""))
	if not plain_conseq.is_empty():
		_conseq_panel = PanelContainer.new()
		_conseq_panel.name = "ConsequenceStrip"
		_conseq_panel.mouse_filter = Control.MOUSE_FILTER_PASS
		_conseq_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(CONSEQUENCE_BG, ThemeScript.BRASS_SHADOW, 2, 0, 0))
		var conseq_row := HBoxContainer.new()
		conseq_row.mouse_filter = Control.MOUSE_FILTER_PASS
		conseq_row.add_theme_constant_override("separation", 0)
		_conseq_panel.add_child(conseq_row)

		var accent_bar := ColorRect.new()
		accent_bar.color = ThemeScript.RED_PENCIL_LINE
		accent_bar.custom_minimum_size = Vector2(4.0, 0.0)
		accent_bar.mouse_filter = Control.MOUSE_FILTER_PASS
		conseq_row.add_child(accent_bar)

		var conseq_pad := MarginContainer.new()
		conseq_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		conseq_pad.mouse_filter = Control.MOUSE_FILTER_PASS
		conseq_pad.add_theme_constant_override("margin_left", 12)
		conseq_pad.add_theme_constant_override("margin_right", 12)
		conseq_pad.add_theme_constant_override("margin_top", 8)
		conseq_pad.add_theme_constant_override("margin_bottom", 8)
		conseq_row.add_child(conseq_pad)

		var conseq_lbl := Label.new()
		conseq_lbl.name = "narrative_plain_consequence"
		conseq_lbl.text = plain_conseq
		conseq_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		conseq_lbl.custom_minimum_size = Vector2(510.0, 0.0)
		ThemeScript.apply_label_style(conseq_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
		conseq_pad.add_child(conseq_lbl)
		vbox.add_child(_conseq_panel)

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
	doc_tag.name = "ArchiveTagLabel_" + doc_id
	var arch_title: String = str(arch_data.get("title", ""))
	var is_martin_copy: bool = (
		doc_id.ends_with("-A")
		or str(arch_data.get("doc_kind", "")) == "DEPUTY_AUDIT_COPY"
		or arch_title.contains("馬丁")
		or arch_title.contains("抄件")
	)
	doc_tag.text = "當季密查・馬丁抄件" if is_martin_copy else "歷史舊檔・僅供比對"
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

	var rule_text: String = str(arch_data.get("settlement_rule", ""))
	if not rule_text.is_empty():
		var rule_panel := PanelContainer.new()
		rule_panel.name = "SettlementRuleStrip"
		rule_panel.mouse_filter = Control.MOUSE_FILTER_PASS
		rule_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(GAZETTE_RULE_BG, ARCHIVE_BORDER, 2, 10, 6))
		var doc_rule_lbl := Label.new()
		doc_rule_lbl.name = "narrative_settlement_rule"
		doc_rule_lbl.text = rule_text
		doc_rule_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		doc_rule_lbl.custom_minimum_size = Vector2(450, 0)
		ThemeScript.apply_label_style(doc_rule_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
		rule_panel.add_child(doc_rule_lbl)
		vbox.add_child(rule_panel)

	_add_inspect_field(vbox, "doc_id", "統一文號", doc_id, ARCHIVE_BG)

	var sep := ColorRect.new()
	sep.color = ARCHIVE_BORDER
	sep.custom_minimum_size = Vector2(0, 1)
	sep.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sep)

	var fields: Dictionary = arch_data.get("fields", {})
	var is_gazette: bool = str(arch_data.get("doc_kind", "")) == "PRICE_GAZETTE"
	if not is_gazette:
		for k in fields.keys():
			var fd: Dictionary = fields[k]
			if fd.has("official_price") and fd.has("market_price"):
				is_gazette = true
				break

	if is_gazette:
		_build_price_gazette_table(vbox, fields)
	else:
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


func _build_price_gazette_table(parent: VBoxContainer, fields: Dictionary) -> void:
	var table_panel := PanelContainer.new()
	table_panel.name = "PriceGazetteTable"
	table_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	table_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ARCHIVE_BG, ARCHIVE_BORDER, 2, 2, 2))
	parent.add_child(table_panel)

	var table_v := VBoxContainer.new()
	table_v.mouse_filter = Control.MOUSE_FILTER_PASS
	table_v.add_theme_constant_override("separation", 0)
	table_panel.add_child(table_v)

	var header_bg := ColorRect.new()
	header_bg.color = GAZETTE_HEADER_BG
	header_bg.custom_minimum_size = Vector2(470.0, 34.0)
	header_bg.mouse_filter = Control.MOUSE_FILTER_PASS
	table_v.add_child(header_bg)

	var h_row := HBoxContainer.new()
	h_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	h_row.add_theme_constant_override("separation", 0)
	h_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_bg.add_child(h_row)

	var off_w: float = floor((470.0 - 140.0 - 2.0) * 0.5)
	var mkt_w: float = max(120.0, 470.0 - 140.0 - off_w - 2.0)
	var header_specs: Array[Array] = [
		["品項", 140.0],
		["官方核定牌價", off_w],
		["本季市面實價", mkt_w],
	]
	for hi in range(header_specs.size()):
		if hi > 0:
			var vd := ColorRect.new()
			vd.color = ARCHIVE_BORDER
			vd.custom_minimum_size = Vector2(1.0, 0.0)
			vd.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h_row.add_child(vd)
		var h_pad := MarginContainer.new()
		h_pad.custom_minimum_size = Vector2(float(header_specs[hi][1]), 0.0)
		h_pad.add_theme_constant_override("margin_left", 6)
		h_pad.add_theme_constant_override("margin_right", 4)
		h_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var h_lbl := Label.new()
		h_lbl.text = str(header_specs[hi][0])
		h_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(h_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY, false, true)
		h_pad.add_child(h_lbl)
		h_row.add_child(h_pad)

	var keys: Array = fields.keys()
	for i in range(keys.size()):
		var key: String = str(keys[i])
		var fdata: Dictionary = fields[key]
		var r_div := ColorRect.new()
		r_div.color = ARCHIVE_BORDER
		r_div.custom_minimum_size = Vector2(0, 1)
		r_div.mouse_filter = Control.MOUSE_FILTER_PASS
		table_v.add_child(r_div)
		var row_btn := PriceGazetteRowButton.new()
		row_btn.name = "Field_" + key
		row_btn.setup_gazette_row(
			key,
			str(fdata.get("label", "")),
			str(fdata.get("official_price", fdata.get("value_text", ""))),
			str(fdata.get("market_price", "")),
			470.0
		)
		_apply_table_row_button_style(row_btn, ARCHIVE_BG, ARCHIVE_BG.darkened(0.06), false)
		row_btn.pressed.connect(_on_field_pressed.bind(key, row_btn))
		row_btn.gui_input.connect(_on_field_gui_input.bind(key, row_btn))
		table_v.add_child(row_btn)
		_field_buttons[key] = row_btn


func _apply_table_row_button_style(btn: Button, normal_bg: Color, hover_bg: Color, red_active: bool) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", ThemeScript.make_box(normal_bg, normal_bg, 0, 0, 0))
	var hover_border_col: Color = ThemeScript.RED_PENCIL_LINE if red_active else ThemeScript.PAPER_BORDER
	btn.add_theme_stylebox_override("hover", ThemeScript.make_box(hover_bg, hover_border_col, 2 if red_active else 0, 0, 0))
	btn.add_theme_stylebox_override("pressed", ThemeScript.make_box(hover_bg.darkened(0.08), hover_border_col, 2 if red_active else 0, 0, 0))
	btn.add_theme_stylebox_override("disabled", ThemeScript.make_box(normal_bg, normal_bg, 0, 0, 0))
	if btn is DualColFieldButton:
		(btn as DualColFieldButton).set_red_hover_active(red_active)
	elif btn is PriceGazetteRowButton:
		(btn as PriceGazetteRowButton).set_red_hover_active(red_active)


func _add_inspect_field(parent: VBoxContainer, field_key: String, label_text: String, value_text: String, bg: Color, personal_note: String = "") -> void:
	if is_archive:
		var arch_btn := Button.new()
		arch_btn.name = "Field_" + field_key
		arch_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		arch_btn.text = "%s　%s" % [label_text, value_text]
		arch_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		arch_btn.custom_minimum_size = Vector2(460, 0)
		arch_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		ThemeScript.apply_button_style(
			arch_btn,
			bg,
			bg.darkened(0.06),
			ARCHIVE_BORDER,
			ThemeScript.INK_PRIMARY,
			ThemeScript.FONT_BODY_MIN,
			2,
			10,
			6,
			ThemeScript.INK_SECONDARY
		)
		if field_key == "doc_id":
			arch_btn.add_theme_font_override("font", ThemeScript.get_typewriter_font())
		arch_btn.pressed.connect(_on_field_pressed.bind(field_key, arch_btn))
		arch_btn.gui_input.connect(_on_field_gui_input.bind(field_key, arch_btn))
		parent.add_child(arch_btn)
		_field_buttons[field_key] = arch_btn
		return

	var field_btn := DualColFieldButton.new()
	field_btn.name = "Field_" + field_key
	field_btn.setup_dual_column(field_key, label_text, value_text, 626.0, personal_note, quarter_index)
	field_btn.char_link_clicked.connect(func(cid: String) -> void:
		if not _red_pencil_mode:
			character_link_clicked.emit(cid)
	)
	_apply_table_row_button_style(field_btn, bg, bg.darkened(0.05), false)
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
	for rl in _link_labels:
		if is_instance_valid(rl):
			rl.mouse_filter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_PASS
	var bg: Color = ARCHIVE_BG if is_archive else ThemeScript.PAPER_DOC
	var hover_border: Color = ThemeScript.RED_PENCIL_LINE if active else ThemeScript.INK_SECONDARY
	for key in _field_buttons.keys():
		var field_btn: Button = _field_buttons[key]
		if (not is_archive) and str(key) == "requested_amount":
			ThemeScript.apply_button_style(
				field_btn,
				AMOUNT_HERO_BG,
				AMOUNT_HERO_BG.darkened(0.06),
				ThemeScript.BRASS_SHADOW,
				ThemeScript.INK_PRIMARY,
				ThemeScript.FONT_META,
				2,
				8,
				6,
				ThemeScript.RED_PENCIL_LINE if active else ThemeScript.INK_PRIMARY
			)
			continue
		if field_btn is DualColFieldButton or field_btn is PriceGazetteRowButton:
			_apply_table_row_button_style(field_btn, bg, bg.darkened(0.06 if is_archive else 0.05), active)
			continue
		ThemeScript.apply_button_style(
			field_btn,
			bg,
			bg.darkened(0.06),
			ARCHIVE_BORDER,
			ThemeScript.INK_PRIMARY,
			ThemeScript.FONT_BODY_MIN,
			2,
			10,
			6,
			hover_border
		)
		if is_archive and str(key) == "doc_id":
			field_btn.add_theme_font_override("font", ThemeScript.get_typewriter_font())


func get_field_global_rect(field_key: String) -> Rect2:
	if _field_buttons.has(field_key):
		var field_btn: Button = _field_buttons[field_key]
		return field_btn.get_global_rect()
	return Rect2()


func show_evidence_summary(summary: String) -> void:
	if _conseq_panel != null:
		_conseq_panel.visible = false
	if _doc_evidence_lbl == null:
		return
	if _deputy_audit_panel != null and _deputy_audit_panel.visible:
		_doc_evidence_lbl.visible = false
		return
	_doc_evidence_lbl.text = "紅筆實證：%s" % summary
	_doc_evidence_lbl.visible = true


func show_verified_clean(summary: String) -> void:
	if _doc_clean_panel == null or _doc_clean_lbl == null:
		return
	_doc_clean_lbl.text = "核價相符・無浮報　%s" % summary
	_doc_clean_lbl.visible = true
	_doc_clean_panel.visible = true


func show_deputy_audit_conclusion(conclusion_text: String) -> void:
	if _deputy_audit_panel == null or _narrative_deputy_audit_lbl == null:
		return
	if conclusion_text.is_empty():
		_deputy_audit_panel.visible = false
		_narrative_deputy_audit_lbl.visible = false
		return
	_narrative_deputy_audit_lbl.text = conclusion_text
	_narrative_deputy_audit_lbl.visible = true
	_deputy_audit_panel.visible = true
	if _conseq_panel != null:
		_conseq_panel.visible = false
	if _doc_evidence_lbl != null:
		_doc_evidence_lbl.visible = false
	call_deferred("_enforce_card_size")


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
