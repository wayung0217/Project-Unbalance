class_name BerlinNightView
extends ColorRect

signal night_choice_selected(choice_id: String)
signal open_save_requested()
signal restart_requested()

const SimConst = preload("res://data/sim_constants.gd")
const SessionScript = preload("res://sim/game_session.gd")
const ThemeScript = preload("res://ui/office_theme.gd")

var _title_lbl: Label
var _subtitle_lbl: Label
var _content_stack: VBoxContainer
var _choices_box: VBoxContainer
var _story_box: VBoxContainer
var _story_title_lbl: Label
var _story_body_lbl: Label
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

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_title_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.INK_PRIMARY)
	_content_stack.add_child(_title_lbl)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_subtitle_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	_content_stack.add_child(_subtitle_lbl)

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

	_story_title_lbl = Label.new()
	ThemeScript.apply_label_style(_story_title_lbl, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	story_inner.add_child(_story_title_lbl)

	_story_body_lbl = Label.new()
	_story_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_story_body_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	story_inner.add_child(_story_body_lbl)

	var archive_btn := Button.new()
	archive_btn.name = "ArchiveQuarterBtn"
	archive_btn.text = "歸檔本季卷宗"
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
	save_btn.text = "存入卷宗櫃存檔"
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(save_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	save_btn.pressed.connect(func() -> void: open_save_requested.emit())
	btn_row.add_child(save_btn)

	var restart_btn := Button.new()
	restart_btn.name = "RestartQ1Btn"
	restart_btn.text = "重開 1938 第一季試玩"
	restart_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restart_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(restart_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	restart_btn.pressed.connect(func() -> void: restart_requested.emit())
	btn_row.add_child(restart_btn)


func show_with_fade(session: SessionScript, instant: bool = false) -> void:
	_cached_session = session
	_showing_story = false
	refresh_from_session(session)
	visible = true
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if instant:
		modulate.a = 1.0
		return
	modulate.a = 0.0
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_CUBIC)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(self, "modulate:a", 1.0, ThemeScript.VIEW_TRANS_DURATION)


func show_story_result(choice_data: Dictionary) -> void:
	_showing_story = true
	_title_lbl.text = "《柏林之夜》　1938 第一季"
	_subtitle_lbl.text = "夜色下的停頓，也是下一季帳簿的起點"
	_story_title_lbl.text = str(choice_data.get("title", ""))
	_story_body_lbl.text = str(choice_data.get("body", ""))
	_choices_box.visible = false
	_story_box.visible = true
	_receipt_box.visible = false
	visible = true


func refresh_from_session(session: SessionScript) -> void:
	_cached_session = session
	var s = session.get_state()
	if s.night_locked_by_overtime or (s.phase == SimConst.PHASE_QUARTER_COMPLETE and not _showing_story):
		_show_receipt(session)
		return
	if _showing_story:
		return
	_show_choices(session)


func _show_choices(session: SessionScript) -> void:
	_title_lbl.text = "《柏林之夜》　1938 年早春"
	_subtitle_lbl.text = "十八時準時停筆，今夜僅能擇一前往"
	_choices_box.visible = true
	_story_box.visible = false
	_receipt_box.visible = false

	for child in _choices_box.get_children():
		child.queue_free()

	var choices: Array = session.get_quarter_data().get("berlin_night_choices", [])
	for entry in choices:
		var cid: String = str(entry.get("choice_id", ""))
		var title_text: String = str(entry.get("title", ""))
		var desc_text: String = str(entry.get("body", ""))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, 2, 22, 18))
		_choices_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		card.add_child(row)

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", 6)
		row.add_child(text_col)

		var t_lbl := Label.new()
		t_lbl.text = title_text
		ThemeScript.apply_label_style(t_lbl, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
		text_col.add_child(t_lbl)

		var b_lbl := Label.new()
		b_lbl.text = desc_text
		b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(b_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
		text_col.add_child(b_lbl)

		var pick_btn := Button.new()
		pick_btn.name = "NightChoiceBtn_" + cid
		pick_btn.text = "前往此處"
		pick_btn.custom_minimum_size = Vector2(180, 56)
		pick_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ThemeScript.apply_button_style(pick_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
		pick_btn.pressed.connect(func() -> void: night_choice_selected.emit(cid))
		row.add_child(pick_btn)


func _on_archive_pressed() -> void:
	_showing_story = false
	if _cached_session != null:
		_show_receipt(_cached_session)


func _show_receipt(session: SessionScript) -> void:
	var s = session.get_state()
	var qdata: Dictionary = session.get_quarter_data()
	_choices_box.visible = false
	_story_box.visible = false
	_receipt_box.visible = true

	if s.night_locked_by_overtime:
		_title_lbl.text = "加班夜歸案頭回執"
		_subtitle_lbl.text = "本季留守加班，未能赴約《柏林之夜》"
		_receipt_banner_lbl.text = "本季因留守加班缺席家庭晚餐。燈光熄滅前，僅留下本季總帳與案頭處置紀錄。"
		ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.STAMP_REJECT)
	else:
		_title_lbl.text = "1938 第一季　季末歸檔回執"
		var night_label: String = _lookup_night_title(qdata, str(s.night_choice_id))
		_subtitle_lbl.text = "已赴夜約　%s" % night_label if not night_label.is_empty() else "第一季卷宗已完成歸檔"
		_receipt_banner_lbl.text = "第一季明帳已封冊歸檔，以下為本季結算摘要。"
		ThemeScript.apply_label_style(_receipt_banner_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)

	for child in _receipt_docs_box.get_children():
		child.queue_free()
	var d_title := Label.new()
	d_title.text = "本季公文處置摘要"
	ThemeScript.apply_label_style(d_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	_receipt_docs_box.add_child(d_title)

	for doc_entry in qdata.get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = s.document_states.get(doc_id, {})
		var stamp_zh: String = _stamp_to_zh(str(ds.get("stamp_type", "")))
		var alloc_b: float = float(ds.get("allocated_b", 0.0))
		var default_tag: String = "（十八時副手預設）" if bool(ds.get("via_1800_default", false)) else ""
		_add_receipt_row(_receipt_docs_box, "%s　%s%s" % [doc_id, stamp_zh, default_tag], "實撥 %.1f 億馬克" % alloc_b)

	for child in _receipt_metrics_box.get_children():
		child.queue_free()
	var m_title := Label.new()
	m_title.text = "季末帳簿與狀態紀錄"
	ThemeScript.apply_label_style(m_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	_receipt_metrics_box.add_child(m_title)

	_add_receipt_row(_receipt_metrics_box, "表外暗債餘額", "%.1f 億馬克" % float(s.off_balance_debt))
	_add_receipt_row(_receipt_metrics_box, "實物民生池餘額", "%.0f 萬噸" % float(s.civil_goods))
	_add_receipt_row(_receipt_metrics_box, "官方配給覆蓋率", "%.1f%%" % (float(s.last_ration_rate) * 100.0))
	_add_receipt_row(_receipt_metrics_box, "家庭季度固定薪資", "%.0f 馬克" % SimConst.QUARTERLY_SALARY_RM)
	_add_receipt_row(_receipt_metrics_box, "本季家庭生活開銷", "-%.0f 馬克" % float(s.last_family_expense_rm))
	_add_receipt_row(_receipt_metrics_box, "期末家庭現金結餘", "%.0f 馬克" % float(s.family_cash))
	_add_receipt_row(_receipt_metrics_box, "審計裂痕累積", "%.2f" % float(s.audit_cracks))
	var falsified_text: String = "已留有不可逆造假紀錄" if bool(s.ever_falsified_ledger) else "無帳面造假紀錄"
	var falsified_color: Color = ThemeScript.RED_PENCIL_LINE if bool(s.ever_falsified_ledger) else ThemeScript.STAMP_APPROVE
	var f_lbl := _add_receipt_row(_receipt_metrics_box, "帳簿造假旗標", falsified_text)
	ThemeScript.apply_label_style(f_lbl, ThemeScript.FONT_MONO, falsified_color)


func _add_receipt_row(parent: VBoxContainer, key_text: String, val_text: String) -> Label:
	var row := HBoxContainer.new()
	var k := Label.new()
	k.text = key_text
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(k, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	row.add_child(k)
	var v := Label.new()
	v.text = val_text
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(v, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	row.add_child(v)
	parent.add_child(row)
	return v


func _lookup_night_title(qdata: Dictionary, choice_id: String) -> String:
	for entry in qdata.get("berlin_night_choices", []):
		if str(entry.get("choice_id", "")) == choice_id:
			return str(entry.get("title", ""))
	return ""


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
