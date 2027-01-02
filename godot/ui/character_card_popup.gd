class_name CharacterCardPopup
extends Control

signal dismissed()

const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")

const CARDS_PATH: String = "res://data/narrative/character_cards.json"
const CARD_BG := Color("#F2E9D5")
const CARD_STATUS_BG := Color("#EADEC5")
const CARD_INK_LIGHT := "#6A2B1F"
const CARD_INK_DARK := "#E5C67E"
const STATUS_RED := Color("#7B241E")

static var _catalog_loaded: bool = false
static var _characters: Array = []
static var _characters_by_id: Dictionary = {}

var _scrim: ColorRect
var _card_outer: PanelContainer
var _portrait: PropsScript.PortraitSilhouette
var _narrative_name_lbl: Label
var _narrative_role_lbl: Label
var _narrative_relation_lbl: Label
var _narrative_bio_lbl: Label
var _status_sep: ColorRect
var _status_panel: PanelContainer
var _narrative_status_lbl: Label
var _current_char_id: String = ""
var _current_info: Dictionary = {}


static func _ensure_catalog() -> void:
	if _catalog_loaded:
		return
	_catalog_loaded = true
	_characters.clear()
	_characters_by_id.clear()
	if not FileAccess.file_exists(CARDS_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CARDS_PATH))
	if not (parsed is Dictionary):
		return
	for raw_char in (parsed as Dictionary).get("characters", []):
		if raw_char is Dictionary:
			var entry: Dictionary = (raw_char as Dictionary).duplicate(true)
			var cid: String = str(entry.get("id", ""))
			if not cid.is_empty():
				_characters.append(entry)
				_characters_by_id[cid] = entry


static func get_all_characters() -> Array:
	_ensure_catalog()
	return _characters.duplicate(true)


static func get_character_data(char_id: String, quarter_index: int, flags: Dictionary = {}) -> Dictionary:
	_ensure_catalog()
	if not _characters_by_id.has(char_id):
		return {}
	var raw: Dictionary = _characters_by_id[char_id] as Dictionary
	var out: Dictionary = raw.duplicate(true)
	if quarter_index >= 3:
		if out.has("role_title_q3_plus"):
			out["role_title"] = str(out["role_title_q3_plus"])
		if out.has("relation_tag_q3_plus"):
			out["relation_tag"] = str(out["relation_tag_q3_plus"])
	var matched_status: String = ""
	for raw_rule in out.get("dynamic_status_rules", []):
		if not (raw_rule is Dictionary):
			continue
		var rule: Dictionary = raw_rule as Dictionary
		var ok: bool = true
		if rule.has("min_quarter") and quarter_index < int(rule["min_quarter"]):
			ok = false
		if ok and rule.has("require_any_flag"):
			var any_hit: bool = false
			for req_f in rule.get("require_any_flag", []):
				if bool(flags.get(str(req_f), false)):
					any_hit = true
					break
			ok = any_hit
		if ok:
			matched_status = str(rule.get("text", ""))
			break
	out["dynamic_status"] = matched_status
	return out


static func _bb_close(tag_name: String) -> String:
	return "[" + String.chr(47) + tag_name + "]"


static func _build_alias_pairs(quarter_index: int) -> Array:
	_ensure_catalog()
	var pairs: Array = []
	for raw_char in _characters:
		if not (raw_char is Dictionary):
			continue
		var ch: Dictionary = raw_char as Dictionary
		if int(ch.get("unlock_quarter", 1)) > quarter_index:
			continue
		var cid: String = str(ch.get("id", ""))
		for raw_alias in ch.get("aliases", []):
			var alias_str: String = str(raw_alias)
			if not alias_str.is_empty():
				pairs.append({"alias": alias_str, "id": cid})
	pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["alias"]).length() > str(b["alias"]).length()
	)
	return pairs


static func format_bbcode_with_names(raw_text: String, quarter_index: int, dark_bg: bool = false) -> String:
	if raw_text.is_empty():
		return ""
	var pairs: Array = _build_alias_pairs(quarter_index)
	if pairs.is_empty():
		return raw_text
	var color_hex: String = CARD_INK_DARK if dark_bg else CARD_INK_LIGHT
	var close_u: String = _bb_close("u")
	var close_col: String = _bb_close("color")
	var close_url: String = _bb_close("url")
	var out: String = ""
	var i: int = 0
	var total_len: int = raw_text.length()
	while i < total_len:
		var matched: bool = false
		for p in pairs:
			var alias_str: String = str(p["alias"])
			var a_len: int = alias_str.length()
			if i + a_len <= total_len and raw_text.substr(i, a_len) == alias_str:
				var cid: String = str(p["id"])
				out += "[url=%s][color=%s][u]%s%s%s%s" % [cid, color_hex, alias_str, close_u, close_col, close_url]
				i += a_len
				matched = true
				break
		if not matched:
			out += raw_text[i]
			i += 1
	return out


func _init() -> void:
	name = "CharacterCardPopup"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	z_index = 90
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "CharacterCardScrim"
	_scrim.color = Color(0.06, 0.05, 0.04, 0.45)
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		CARD_BG,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		6,
		26,
		20
	)
	_card_outer = frame[0]
	_card_outer.name = "CharacterCardFrame"
	_card_outer.custom_minimum_size = Vector2(620.0, 0.0)
	_card_outer.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(_card_outer)

	var root_v := VBoxContainer.new()
	root_v.mouse_filter = Control.MOUSE_FILTER_PASS
	root_v.add_theme_constant_override("separation", 12)
	frame[1].add_child(root_v)

	var header_bar := HBoxContainer.new()
	header_bar.add_theme_constant_override("separation", 10)
	root_v.add_child(header_bar)

	var index_tag := Label.new()
	index_tag.text = "人事索引卡"
	index_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(index_tag, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY, false, true)
	header_bar.add_child(index_tag)

	var close_btn := Button.new()
	close_btn.name = "CloseCharacterCardBtn"
	close_btn.text = "關閉"
	ThemeScript.apply_button_style(
		close_btn,
		ThemeScript.PAPER_DOC,
		ThemeScript.PAPER_NEWSPAPER,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_PRIMARY,
		ThemeScript.FONT_META,
		2,
		12,
		4
	)
	close_btn.pressed.connect(dismiss)
	header_bar.add_child(close_btn)

	var top_rule := ColorRect.new()
	top_rule.color = ThemeScript.BRASS_SHADOW
	top_rule.custom_minimum_size = Vector2(0.0, 2.0)
	root_v.add_child(top_rule)

	var profile_row := HBoxContainer.new()
	profile_row.add_theme_constant_override("separation", 18)
	root_v.add_child(profile_row)

	_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-01", "berg", Vector2(116.0, 138.0), false)
	_portrait.name = "CharacterCardPortrait"
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	profile_row.add_child(_portrait)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.alignment = BoxContainer.ALIGNMENT_CENTER
	info_col.add_theme_constant_override("separation", 6)
	profile_row.add_child(info_col)

	_narrative_name_lbl = Label.new()
	_narrative_name_lbl.name = "narrative_char_short_name"
	ThemeScript.apply_label_style(_narrative_name_lbl, 30, ThemeScript.INK_PRIMARY, false, true)
	info_col.add_child(_narrative_name_lbl)

	_narrative_role_lbl = Label.new()
	_narrative_role_lbl.name = "narrative_char_role_title"
	ThemeScript.apply_label_style(_narrative_role_lbl, ThemeScript.FONT_BODY, ThemeScript.STAMP_REDUCE, false, true)
	info_col.add_child(_narrative_role_lbl)

	_narrative_relation_lbl = Label.new()
	_narrative_relation_lbl.name = "narrative_char_relation_tag"
	_narrative_relation_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_narrative_relation_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	info_col.add_child(_narrative_relation_lbl)

	var bio_rule := ColorRect.new()
	bio_rule.color = ThemeScript.PAPER_BORDER
	bio_rule.custom_minimum_size = Vector2(0.0, 2.0)
	root_v.add_child(bio_rule)

	_narrative_bio_lbl = Label.new()
	_narrative_bio_lbl.name = "narrative_char_base_bio"
	_narrative_bio_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_bio_lbl.custom_minimum_size = Vector2(548.0, 0.0)
	_narrative_bio_lbl.add_theme_constant_override("line_spacing", 7)
	ThemeScript.apply_label_style(_narrative_bio_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	root_v.add_child(_narrative_bio_lbl)

	_status_sep = ColorRect.new()
	_status_sep.color = ThemeScript.BRASS_SHADOW
	_status_sep.custom_minimum_size = Vector2(0.0, 2.0)
	_status_sep.visible = false
	root_v.add_child(_status_sep)

	_status_panel = PanelContainer.new()
	_status_panel.name = "CharacterStatusPanel"
	_status_panel.visible = false
	_status_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(CARD_STATUS_BG, STATUS_RED, 2, 14, 10))
	root_v.add_child(_status_panel)

	var status_col := VBoxContainer.new()
	status_col.add_theme_constant_override("separation", 4)
	_status_panel.add_child(status_col)

	var status_hdr := Label.new()
	status_hdr.text = "目前近況"
	ThemeScript.apply_label_style(status_hdr, ThemeScript.FONT_META, STATUS_RED, false, true)
	status_col.add_child(status_hdr)

	_narrative_status_lbl = Label.new()
	_narrative_status_lbl.name = "narrative_char_status"
	_narrative_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_status_lbl.custom_minimum_size = Vector2(516.0, 0.0)
	ThemeScript.apply_label_style(_narrative_status_lbl, ThemeScript.FONT_BODY_MIN, STATUS_RED, false, true)
	status_col.add_child(_narrative_status_lbl)

	var dismiss_hint_row := HBoxContainer.new()
	dismiss_hint_row.alignment = BoxContainer.ALIGNMENT_END
	root_v.add_child(dismiss_hint_row)

	var narrative_dismiss_hint := Label.new()
	narrative_dismiss_hint.name = "narrative_char_dismiss_hint"
	narrative_dismiss_hint.text = "點擊空白處收起"
	ThemeScript.apply_label_style(narrative_dismiss_hint, ThemeScript.FONT_META, ThemeScript.INK_MUTED)
	dismiss_hint_row.add_child(narrative_dismiss_hint)


func show_character(char_id: String, quarter_index: int, flags: Dictionary = {}) -> bool:
	var info: Dictionary = get_character_data(char_id, quarter_index, flags)
	if info.is_empty():
		return false
	_current_char_id = char_id
	_current_info = info
	var variant: String = str(info.get("portrait_variant", "berg"))
	_portrait.set_portrait("PORTRAIT-" + variant.to_upper(), variant)
	_narrative_name_lbl.text = str(info.get("short_name", ""))
	_narrative_role_lbl.text = str(info.get("role_title", ""))
	_narrative_relation_lbl.text = str(info.get("relation_tag", ""))
	_narrative_bio_lbl.text = str(info.get("base_bio", ""))
	var dyn_status: String = str(info.get("dynamic_status", ""))
	var has_status: bool = not dyn_status.is_empty()
	_status_sep.visible = has_status
	_status_panel.visible = has_status
	_narrative_status_lbl.text = dyn_status
	visible = true
	move_to_front()
	return true


func dismiss() -> void:
	if not visible:
		return
	visible = false
	_current_char_id = ""
	_current_info = {}
	dismissed.emit()


func is_showing() -> bool:
	return visible


func get_displayed_info() -> Dictionary:
	return _current_info.duplicate(true)


func get_current_char_id() -> String:
	return _current_char_id


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			dismiss()
			_scrim.accept_event()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_ESCAPE:
			dismiss()
			get_viewport().set_input_as_handled()
