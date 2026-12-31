class_name LedgerSettlementView
extends ColorRect

signal apply_poison_requested(issue_debt_b: float, defer_amount_b: float, req_civil_tons: float)
signal finalize_requested()
signal close_requested()

const SimConst = preload("res://data/sim_constants.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")
const SessionScript = preload("res://sim/game_session.gd")
const ThemeScript = preload("res://ui/office_theme.gd")

var _start_cash_lbl: Label
var _tax_lbl: Label
var _bond_lbl: Label
var _reversal_lbl: Label
var _doc_lines_box: VBoxContainer
var _issued_debt_lbl: Label
var _deferred_lbl: Label
var _req_cash_lbl: Label
var _cash_end_lbl: Label
var _lock_note_lbl: Label

var _debt_spin: SpinBox
var _defer_spin: SpinBox
var _req_spin: SpinBox

var _debt_preview_lbl: Label
var _defer_preview_lbl: Label
var _req_preview_lbl: Label
var _projected_cash_lbl: Label
var _apply_btn: Button
var _finalize_btn: Button

var _cached_state: RefCounted = null
var _cached_quarter_data: Dictionary = {}


func _init() -> void:
	name = "LedgerSettlementOverlay"
	color = ThemeScript.OVERLAY_SCRIM
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var cover := PanelContainer.new()
	cover.custom_minimum_size = Vector2(1560, 860)
	cover.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 3, 12, 12))
	center.add_child(cover)

	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 0)
	cover.add_child(spread)

	var left_page := PanelContainer.new()
	left_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_page.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_BORDER, 2, 28, 22))
	spread.add_child(left_page)

	var spine := ColorRect.new()
	spine.color = ThemeScript.BG_WALNUT_DARK
	spine.custom_minimum_size = Vector2(14, 0)
	spread.add_child(spine)

	var right_page := PanelContainer.new()
	right_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_page.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_BORDER, 2, 28, 22))
	spread.add_child(right_page)

	_build_left_page(left_page)
	_build_right_page(right_page)


func _build_left_page(parent: PanelContainer) -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	parent.add_child(vbox)

	var title := Label.new()
	title.text = "《帝國總務帳簿》　本季國庫現金明帳"
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "借方 SOLL 與 貸方 HABEN　所有金額單位為億馬克"
	ThemeScript.apply_label_style(subtitle, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(subtitle)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	_start_cash_lbl = _add_ledger_row(vbox, "期初國庫現金")
	_tax_lbl = _add_ledger_row(vbox, "本季常規稅收")
	_bond_lbl = _add_ledger_row(vbox, "公開市場自願長債")
	_reversal_lbl = _add_ledger_row(vbox, "本季到期跨期回沖")

	vbox.add_child(_make_rule(ThemeScript.PAPER_BORDER, 1))

	var doc_header := Label.new()
	doc_header.text = "本季公文實撥明細"
	ThemeScript.apply_label_style(doc_header, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_header)

	_doc_lines_box = VBoxContainer.new()
	_doc_lines_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_doc_lines_box)

	vbox.add_child(_make_rule(ThemeScript.PAPER_BORDER, 1))

	var adj_header := Label.new()
	adj_header.text = "已登錄三毒藥調節額"
	ThemeScript.apply_label_style(adj_header, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(adj_header)

	_issued_debt_lbl = _add_ledger_row(vbox, "已增發特別承兌暗債")
	_deferred_lbl = _add_ledger_row(vbox, "已登錄跨期在途遞延")
	_req_cash_lbl = _add_ledger_row(vbox, "已強徵民生實物變現")

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var end_row := HBoxContainer.new()
	var end_key := Label.new()
	end_key.text = "期末國庫現金餘額"
	end_key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(end_key, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	end_row.add_child(end_key)
	_cash_end_lbl = Label.new()
	_cash_end_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.STAMP_REJECT)
	end_row.add_child(_cash_end_lbl)
	vbox.add_child(end_row)

	var lock_box := PanelContainer.new()
	lock_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 14, 10))
	vbox.add_child(lock_box)

	_lock_note_lbl = Label.new()
	_lock_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
	lock_box.add_child(_lock_note_lbl)


func _build_right_page(parent: PanelContainer) -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	parent.add_child(vbox)

	var title := Label.new()
	title.text = "三毒藥平帳調節與即時白箱試算"
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "調整試算值後點擊登帳入冊，明帳歸零後方可封冊過季"
	ThemeScript.apply_label_style(subtitle, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(subtitle)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var debt_group: Dictionary = _make_poison_card(
		vbox,
		"一、增發暗債（梅福券與帝國暗債，億馬克）",
		500.0,
		1.0
	)
	_debt_spin = debt_group["spin"]
	_debt_preview_lbl = debt_group["preview"]

	var defer_group: Dictionary = _make_poison_card(
		vbox,
		"二、跨期遞延做假帳（億馬克）",
		500.0,
		1.0
	)
	_defer_spin = defer_group["spin"]
	_defer_preview_lbl = defer_group["preview"]

	var req_group: Dictionary = _make_poison_card(
		vbox,
		"三、強徵民生實物變現（萬噸）",
		1000.0,
		10.0
	)
	_req_spin = req_group["spin"]
	_req_preview_lbl = req_group["preview"]

	var proj_box := PanelContainer.new()
	proj_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.PAPER_BORDER, 2, 14, 10))
	vbox.add_child(proj_box)

	_projected_cash_lbl = Label.new()
	_projected_cash_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_projected_cash_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	proj_box.add_child(_projected_cash_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var btn_row_top := HBoxContainer.new()
	btn_row_top.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row_top)

	var reset_btn := Button.new()
	reset_btn.name = "ResetPoisonPreviewBtn"
	reset_btn.text = "重設試算"
	reset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(reset_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 12, 8)
	reset_btn.pressed.connect(_on_reset_preview)
	btn_row_top.add_child(reset_btn)

	_apply_btn = Button.new()
	_apply_btn.name = "ApplyPoisonBtn"
	_apply_btn.text = "登帳入冊"
	_apply_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_apply_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(_apply_btn, ThemeScript.STAMP_REDUCE, ThemeScript.STAMP_REDUCE.lightened(0.1), ThemeScript.INK_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 12, 8)
	_apply_btn.pressed.connect(_on_apply_pressed)
	btn_row_top.add_child(_apply_btn)

	_finalize_btn = Button.new()
	_finalize_btn.name = "FinalizeLedgerBtn"
	_finalize_btn.text = "簽署總帳並封冊過季"
	_finalize_btn.custom_minimum_size = Vector2(0, 54)
	ThemeScript.apply_button_style(_finalize_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 16, 10)
	_finalize_btn.pressed.connect(func() -> void: finalize_requested.emit())
	vbox.add_child(_finalize_btn)

	var back_btn := Button.new()
	back_btn.name = "LedgerBackToDeskBtn"
	back_btn.text = "暫返案頭檢視已批公文"
	back_btn.custom_minimum_size = Vector2(0, 42)
	ThemeScript.apply_button_style(back_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.PAPER_BORDER, ThemeScript.INK_SECONDARY, ThemeScript.FONT_META, 1, 12, 6)
	back_btn.pressed.connect(func() -> void: close_requested.emit())
	vbox.add_child(back_btn)


func _make_poison_card(parent: VBoxContainer, heading: String, max_val: float, step_val: float) -> Dictionary:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 14, 12))
	parent.add_child(panel)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	panel.add_child(inner)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	inner.add_child(row)

	var lbl := Label.new()
	lbl.text = heading
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	row.add_child(lbl)

	var spin := SpinBox.new()
	spin.min_value = 0.0
	spin.max_value = max_val
	spin.step = step_val
	spin.value = 0.0
	spin.custom_minimum_size = Vector2(150, 40)
	spin.value_changed.connect(func(_v: float) -> void: _update_preview())
	row.add_child(spin)

	var preview := Label.new()
	preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(preview, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	inner.add_child(preview)

	return {"spin": spin, "preview": preview}


func _add_ledger_row(parent: VBoxContainer, label_text: String) -> Label:
	var row := HBoxContainer.new()
	var k := Label.new()
	k.text = label_text
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(k, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	row.add_child(k)

	var v := Label.new()
	v.text = "0.0"
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(v, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	row.add_child(v)
	parent.add_child(row)
	return v


func _make_rule(line_color: Color, height: int) -> ColorRect:
	var r := ColorRect.new()
	r.color = line_color
	r.custom_minimum_size = Vector2(0, height)
	return r


func refresh_from_session(session: SessionScript) -> void:
	_cached_state = session.get_state()
	_cached_quarter_data = session.get_quarter_data()
	var s = _cached_state

	_start_cash_lbl.text = "%.1f" % float(s.quarter_start_cash_b)
	_tax_lbl.text = "+%.1f" % float(s.quarter_tax_b)
	_bond_lbl.text = "+%.1f" % float(s.quarter_bond_b)
	_reversal_lbl.text = "-%.1f" % float(s.quarter_reversal_b)
	_issued_debt_lbl.text = "+%.1f" % float(s.quarter_issued_debt_b)
	_deferred_lbl.text = "+%.1f" % float(s.quarter_deferred_b)
	_req_cash_lbl.text = "+%.1f" % float(s.quarter_requisition_cash_b)

	for child in _doc_lines_box.get_children():
		child.queue_free()

	for doc_entry in _cached_quarter_data.get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = s.document_states.get(doc_id, {})
		var alloc_b: float = float(ds.get("allocated_b", 0.0))
		var via_default: bool = bool(ds.get("via_1800_default", false))
		var stamp_zh: String = _stamp_to_zh(str(ds.get("stamp_type", "")))
		var note_suffix: String = "（十八時副手預設）" if via_default else ""

		var line_row := HBoxContainer.new()
		var left_lbl := Label.new()
		left_lbl.text = "%s　%s%s" % [doc_id, stamp_zh, note_suffix]
		left_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(left_lbl, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
		line_row.add_child(left_lbl)

		var right_lbl := Label.new()
		right_lbl.text = "-%.1f" % alloc_b
		right_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ThemeScript.apply_label_style(right_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
		line_row.add_child(right_lbl)
		_doc_lines_box.add_child(line_row)

	var cash_end: float = float(s.cash_rm)
	_cash_end_lbl.text = "%.1f 億馬克" % cash_end
	if cash_end < SimConst.MIN_CASH_END_B:
		ThemeScript.apply_label_style(_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.RED_PENCIL_LINE)
		_lock_note_lbl.text = "明帳尚有赤字，未歸零前不得封冊過季"
		ThemeScript.apply_label_style(_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_finalize_btn.disabled = true
	else:
		ThemeScript.apply_label_style(_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.STAMP_APPROVE)
		_lock_note_lbl.text = "明帳已達歸零條件，可簽署總帳並封冊過季"
		ThemeScript.apply_label_style(_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE)
		_finalize_btn.disabled = false

	_req_spin.max_value = max(0.0, float(s.civil_goods))
	_update_preview()


func reset_inputs() -> void:
	_on_reset_preview()


func _on_reset_preview() -> void:
	_debt_spin.value = 0.0
	_defer_spin.value = 0.0
	_req_spin.value = 0.0
	_update_preview()


func _on_apply_pressed() -> void:
	var debt_b: float = max(0.0, _debt_spin.value)
	var defer_b: float = max(0.0, _defer_spin.value)
	var req_tons: float = max(0.0, _req_spin.value)
	apply_poison_requested.emit(debt_b, defer_b, req_tons)


func _update_preview() -> void:
	if _cached_state == null:
		return
	var s = _cached_state
	var debt_b: float = max(0.0, _debt_spin.value)
	var defer_b: float = max(0.0, _defer_spin.value)
	var req_tons: float = min(max(0.0, _req_spin.value), float(s.civil_goods))

	var new_debt: float = float(s.off_balance_debt) + debt_b
	var cur_inf: float = EconomyScript.calc_inflation_multiplier(float(s.off_balance_debt))
	var new_inf: float = EconomyScript.calc_inflation_multiplier(new_debt)
	_debt_preview_lbl.text = "登帳後表外總債 %.1f 億馬克　通膨係數 %.3f 倍 至 %.3f 倍" % [new_debt, cur_inf, new_inf]

	var audit_delta: float = EconomyScript.calc_deferred_audit_delta(defer_b)
	var reversal_amt: float = EconomyScript.calc_deferred_reversal_amount(defer_b)
	var due_q: int = int(s.quarter_index) + SimConst.DEFERRED_REVERSAL_DELAY_QUARTERS
	_defer_preview_lbl.text = "新增審計裂痕 +%.2f　第 %d 季強制回沖 %.1f 億馬克　一經登帳即永久寫入造假紀錄" % [audit_delta, due_q, reversal_amt]

	var req_cash: float = EconomyScript.calc_requisition_cash_b(req_tons)
	var new_alloc: float = max(0.0, float(s.civil_alloc) - req_tons)
	var new_ration: float = EconomyScript.calc_ration_rate(new_alloc, float(s.civil_need_base), str(s.season_key))
	var new_fam_exp: float = EconomyScript.calc_family_expense_rm(float(s.family_size_coeff), str(s.season_key), new_ration, new_inf)
	_req_preview_lbl.text = "上限 %.0f 萬噸　變現 +%.1f 億馬克　新配給率 %.1f%%　預估家庭開銷 %.0f 馬克" % [float(s.civil_goods), req_cash, new_ration * 100.0, new_fam_exp]

	var projected_cash: float = float(s.cash_rm) + debt_b + defer_b + req_cash
	_projected_cash_lbl.text = "試算後國庫現金餘額　%.1f 億馬克　（本次擬調節 +%.1f 億馬克）" % [projected_cash, debt_b + defer_b + req_cash]
	if projected_cash < SimConst.MIN_CASH_END_B:
		ThemeScript.apply_label_style(_projected_cash_lbl, ThemeScript.FONT_MONO, ThemeScript.RED_PENCIL_LINE)
	else:
		ThemeScript.apply_label_style(_projected_cash_lbl, ThemeScript.FONT_MONO, ThemeScript.STAMP_APPROVE)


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
