class_name BerlinNightView
extends ColorRect

signal night_choice_selected(choice_id: String)
signal open_save_requested()
signal restart_requested()

const SimConst = preload("res://data/sim_constants.gd")
const SessionScript = preload("res://sim/game_session.gd")
const ThemeScript = preload("res://ui/office_theme.gd")

var _story_title_lbl: Label
var _story_sub_lbl: Label
var _content_stack: VBoxContainer
var _choices_box: VBoxContainer
var _story_box: VBoxContainer
var _narrative_title_lbl: Label
var _narrative_body_lbl: Label
var _receipt_box: VBoxContainer
var _receipt_banner_lbl: Label
var _receipt_docs_box: VBoxContainer
var _receipt_metrics_box: VBoxContainer
var _fade_tween: Tween

var _cached_session: SessionScript = null
var _showing_story: bool = false


func _init() -> void:
	name = "BerlinNightOverlay"
	color = ThemeScript.OVERLAY_SCRIM
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		36,
		28
	)
	frame[0].custom_minimum_size = Vector2(1060, 0)
	center.add_child(frame[0])

	_content_stack = VBoxContainer.new()
	_content_stack.add_theme_constant_override("separation", 16)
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
	_choices_box.add_theme_constant_override("separation", 14)
	_content_stack.add_child(_choices_box)

	_story_box = VBoxContainer.new()
	_story_box.name = "BerlinNightStoryBox"
	_story_box.add_theme_constant_override("separation", 18)
	_story_box.visible = false
	_content_stack.add_child(_story_box)

	var story_panel := PanelContainer.new()
	story_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 24, 22))
	_story_box.add_child(story_panel)

	var story_inner := VBoxContainer.new()
	story_inner.add_theme_constant_override("separation", 12)
	story_panel.add_child(story_inner)

	_narrative_title_lbl = Label.new()
	ThemeScript.apply_label_style(_narrative_title_lbl, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	story_inner.add_child(_narrative_title_lbl)

	_narrative_body_lbl = Label.new()
	_narrative_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_narrative_body_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	story_inner.add_child(_narrative_body_lbl)

	var archive_btn := Button.new()
	archive_btn.name = "ArchiveQuarterBtn"
	archive_btn.text = "歸檔卷宗"
	archive_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(archive_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 20, 10)
	archive_btn.pressed.connect(_on_archive_pressed)
	_story_box.add_child(archive_btn)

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

	var docs_panel := PanelContainer.new()
	docs_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 18, 14))
	_receipt_box.add_child(docs_panel)

	_receipt_docs_box = VBoxContainer.new()
	_receipt_docs_box.add_theme_constant_override("separation", 6)
	docs_panel.add_child(_receipt_docs_box)

	var metrics_panel := PanelContainer.new()
	metrics_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 18, 14))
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


func show_night_choices(session: SessionScript) -> void:
	_cached_session = session
	_showing_story = false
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

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, 2, 20, 16))
		_choices_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		card.add_child(row)

		var txt_col := VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_col.add_theme_constant_override("separation", 6)
		row.add_child(txt_col)

		var story_c_title := Label.new()
		story_c_title.text = title_txt
		ThemeScript.apply_label_style(story_c_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
		txt_col.add_child(story_c_title)

		var story_c_body := Label.new()
		story_c_body.text = body_txt
		story_c_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(story_c_body, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
		txt_col.add_child(story_c_body)

		var choice_btn := Button.new()
		choice_btn.name = "NightChoiceBtn_" + cid
		choice_btn.text = "前往"
		choice_btn.custom_minimum_size = Vector2(116, 48)
		choice_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ThemeScript.apply_button_style(choice_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
		choice_btn.pressed.connect(func() -> void: night_choice_selected.emit(cid))
		row.add_child(choice_btn)

	visible = true
	_fade_in_content()


func show_night_story(session: SessionScript, choice_data: Dictionary) -> void:
	_cached_session = session
	_showing_story = true
	_story_title_lbl.text = "柏林之夜"
	_story_sub_lbl.text = "1938 年早春夜色沉降"
	_choices_box.visible = false
	_story_box.visible = true
	_receipt_box.visible = false
	_narrative_title_lbl.text = str(choice_data.get("title", ""))
	_narrative_body_lbl.text = str(choice_data.get("body", ""))
	visible = true
	_fade_in_content()


func show_quarter_receipt(session: SessionScript) -> void:
	_cached_session = session
	_showing_story = false
	var s = session.get_state()
	_story_title_lbl.text = "季末歸檔回執"
	_story_sub_lbl.text = "1938 年第 1 季　總主計長室存查"
	_choices_box.visible = false
	_story_box.visible = false
	_receipt_box.visible = true

	if bool(s.night_locked_by_overtime):
		_receipt_banner_lbl.text = "本季留守加班，略過柏林之夜"
		ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.STAMP_REJECT)
	else:
		var chosen_title: String = _find_night_title(session, str(s.night_choice_id))
		_receipt_banner_lbl.text = "本季夜晚去向　%s" % chosen_title
		ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.STAMP_APPROVE)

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
	if _cached_session != null and _showing_story:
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
