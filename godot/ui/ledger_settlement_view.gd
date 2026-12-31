class_name LedgerSettlementView
extends ColorRect

signal apply_poison_requested(issue_debt_b: float, defer_amount_b: float, req_civil_tons: float)
signal finalize_requested()
signal close_requested()

const SimConst = preload("res://data/sim_constants.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")
const ThemeScript = preload("res://ui/office_theme.gd")

var _ledger_start_cash_lbl: Label
var _ledger_tax_lbl: Label
var _ledger_bond_lbl: Label
var _ledger_reversal_lbl: Label
var _doc_lines_box: VBoxContainer
var _ledger_issued_debt_lbl: Label
var _ledger_deferred_lbl: Label
var _ledger_req_cash_lbl: Label
var _ledger_cash_end_lbl: Label
var _ledger_lock_note_lbl: Label

var _debt_slider: HSlider
var _defer_slider: HSlider
var _req_slider: HSlider

var _ledger_debt_val_lbl: Label
var _ledger_defer_val_lbl: Label
var _ledger_req_val_lbl: Label
var _ledger_debt_preview_lbl: Label
var _ledger_defer_preview_lbl: Label
var _ledger_req_preview_lbl: Label
var _ledger_projected_lbl: Label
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
	cover.custom_minimum_size = Vector2(1580, 860)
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

	var ledger_title := Label.new()
	ledger_title.text = "《帝國總務帳簿》　國庫明帳"
	ThemeScript.apply_label_style(ledger_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(ledger_title)

	var ledger_sub := Label.new()
	ledger_sub.text = "借方 SOLL 與 貸方 HABEN　單位億馬克"
	ThemeScript.apply_label_style(ledger_sub, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(ledger_sub)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	_ledger_start_cash_lbl = _add_ledger_row(vbox, "期初國庫現金")
	_ledger_tax_lbl = _add_ledger_row(vbox, "本季常規稅收")
	_ledger_bond_lbl = _add_ledger_row(vbox, "公開市場長債")
	_ledger_reversal_lbl = _add_ledger_row(vbox, "到期跨期回沖")

	vbox.add_child(_make_rule(ThemeScript.PAPER_BORDER, 1))

	var doc_sec_lbl := Label.new()
	doc_sec_lbl.text = "本季公文實撥明細"
	ThemeScript.apply_label_style(doc_sec_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_sec_lbl)

	_doc_lines_box = VBoxContainer.new()
	_doc_lines_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_doc_lines_box)

	vbox.add_child(_make_rule(ThemeScript.PAPER_BORDER, 1))

	var adj_lbl := Label.new()
	adj_lbl.text = "已登錄調節額"
	ThemeScript.apply_label_style(adj_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(adj_lbl)

	_ledger_issued_debt_lbl = _add_ledger_row(vbox, "增發特別暗債")
	_ledger_deferred_lbl = _add_ledger_row(vbox, "跨期在途遞延")
	_ledger_req_cash_lbl = _add_ledger_row(vbox, "強徵物資變現")

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var end_row := HBoxContainer.new()
	var end_key := Label.new()
	end_key.text = "期末國庫餘額"
	end_key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(end_key, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	end_row.add_child(end_key)
	_ledger_cash_end_lbl = Label.new()
	_ledger_cash_end_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_ledger_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.STAMP_REJECT)
	end_row.add_child(_ledger_cash_end_lbl)
	vbox.add_child(end_row)

	var lock_box := PanelContainer.new()
	lock_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, 1, 14, 10))
	_ledger_lock_note_lbl = Label.new()
	_ledger_lock_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_ledger_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_REJECT)
	lock_box.add_child(_ledger_lock_note_lbl)
	vbox.add_child(lock_box)


func _build_right_page(parent: PanelContainer) -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	parent.add_child(vbox)

	var ledger_r_title := Label.new()
	ledger_r_title.text = "平帳籌措與封冊"
	ThemeScript.apply_label_style(ledger_r_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(ledger_r_title)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var debt_block: Dictionary = _make_poison_slider_block(
		vbox,
		"增發特別承兌暗債",
		"億",
		0.0,
		60.0,
		0.5,
		ThemeScript.STAMP_REDUCE,
		"Debt"
	)
	_debt_slider = debt_block["slider"]
	_ledger_debt_val_lbl = debt_block["value_lbl"]
	_ledger_debt_preview_lbl = debt_block["preview_lbl"]
	(debt_block["fill_btn"] as Button).pressed.connect(_on_quick_fill_debt)

	var defer_block: Dictionary = _make_poison_slider_block(
		vbox,
		"跨期在途款項遞延",
		"億",
		0.0,
		60.0,
		0.5,
		ThemeScript.STAMP_PROSECUTE,
		"Defer"
	)
	_defer_slider = defer_block["slider"]
	_ledger_defer_val_lbl = defer_block["value_lbl"]
	_ledger_defer_preview_lbl = defer_block["preview_lbl"]
	(defer_block["fill_btn"] as Button).pressed.connect(_on_quick_fill_defer)

	var req_block: Dictionary = _make_poison_slider_block(
		vbox,
		"強徵民生實物變現",
		"萬噸",
		0.0,
		1000.0,
		10.0,
		ThemeScript.STAMP_REJECT,
		"Req"
	)
	_req_slider = req_block["slider"]
	_ledger_req_val_lbl = req_block["value_lbl"]
	_ledger_req_preview_lbl = req_block["preview_lbl"]
	(req_block["fill_btn"] as Button).pressed.connect(_on_quick_fill_req)

	var proj_panel := PanelContainer.new()
	proj_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 14, 10))
	vbox.add_child(proj_panel)
	_ledger_projected_lbl = Label.new()
	_ledger_projected_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_ledger_projected_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	proj_panel.add_child(_ledger_projected_lbl)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 12)
	vbox.add_child(action_row)

	_apply_btn = Button.new()
	_apply_btn.name = "ApplyPoisonBtn"
	_apply_btn.text = "登帳"
	_apply_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_apply_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(_apply_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
	_apply_btn.pressed.connect(_on_apply_pressed)
	action_row.add_child(_apply_btn)

	var reset_btn := Button.new()
	reset_btn.name = "ResetLedgerBtn"
	reset_btn.text = "歸零"
	reset_btn.custom_minimum_size = Vector2(116, 48)
	ThemeScript.apply_button_style(reset_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 12, 8)
	reset_btn.pressed.connect(_on_reset_preview)
	action_row.add_child(reset_btn)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	vbox.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 12)
	vbox.add_child(bottom_row)

	var close_btn := Button.new()
	close_btn.name = "CloseLedgerBtn"
	close_btn.text = "暫返案頭"
	close_btn.custom_minimum_size = Vector2(148, 52)
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 14, 10)
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	bottom_row.add_child(close_btn)

	_finalize_btn = Button.new()
	_finalize_btn.name = "FinalizeLedgerBtn"
	_finalize_btn.text = "封冊過季"
	_finalize_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_finalize_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(_finalize_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 18, 10)
	_finalize_btn.pressed.connect(func() -> void: finalize_requested.emit())
	bottom_row.add_child(_finalize_btn)


func _make_poison_slider_block(
	parent: VBoxContainer,
	title_txt: String,
	unit_txt: String,
	min_v: float,
	max_v: float,
	step_v: float,
	accent: Color,
	key_suffix: String
) -> Dictionary:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 14, 10))
	parent.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	vbox.add_child(top_row)

	var ledger_lbl := Label.new()
	ledger_lbl.text = title_txt
	ledger_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(ledger_lbl, ThemeScript.FONT_BODY, accent)
	top_row.add_child(ledger_lbl)

	var ledger_val_lbl := Label.new()
	ledger_val_lbl.text = "0.0 %s" % unit_txt
	ledger_val_lbl.custom_minimum_size = Vector2(110, 0)
	ledger_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(ledger_val_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	top_row.add_child(ledger_val_lbl)

	var fill_btn := Button.new()
	fill_btn.name = "FillBtn_" + key_suffix
	fill_btn.text = "補足赤字"
	ThemeScript.apply_button_style(fill_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_NEWSPAPER, accent, accent, ThemeScript.FONT_META, 1, 10, 4)
	top_row.add_child(fill_btn)

	var slider := HSlider.new()
	slider.name = "Slider_" + key_suffix
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = 0.0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_slider_style(slider, accent)
	slider.value_changed.connect(func(_v: float) -> void: _update_preview())
	vbox.add_child(slider)

	var ledger_prev_lbl := Label.new()
	ledger_prev_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(ledger_prev_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(ledger_prev_lbl)

	return {
		"slider": slider,
		"value_lbl": ledger_val_lbl,
		"preview_lbl": ledger_prev_lbl,
		"fill_btn": fill_btn,
	}


func _add_ledger_row(parent: VBoxContainer, key_text: String) -> Label:
	var row := HBoxContainer.new()
	var k := Label.new()
	k.text = key_text
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(k, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	row.add_child(k)
	var ledger_v := Label.new()
	ledger_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(ledger_v, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	row.add_child(ledger_v)
	parent.add_child(row)
	return ledger_v


func _make_rule(col: Color, h: int) -> ColorRect:
	var r := ColorRect.new()
	r.color = col
	r.custom_minimum_size = Vector2(0, h)
	return r


func _remaining_deficit() -> float:
	if _cached_state == null:
		return 0.0
	var cash: float = float(_cached_state.cash_rm)
	return max(0.0, -cash)


func _on_quick_fill_debt() -> void:
	var rem: float = _remaining_deficit()
	var other: float = _defer_slider.value + EconomyScript.calc_requisition_cash_b(_req_slider.value)
	_debt_slider.value = clamp(max(0.0, rem - other), _debt_slider.min_value, _debt_slider.max_value)
	_update_preview()


func _on_quick_fill_defer() -> void:
	var rem: float = _remaining_deficit()
	var other: float = _debt_slider.value + EconomyScript.calc_requisition_cash_b(_req_slider.value)
	_defer_slider.value = clamp(max(0.0, rem - other), _defer_slider.min_value, _defer_slider.max_value)
	_update_preview()


func _on_quick_fill_req() -> void:
	var rem: float = _remaining_deficit()
	var other: float = _debt_slider.value + _defer_slider.value
	var need_b: float = max(0.0, rem - other)
	var tons: float = ceil((need_b / SimConst.REQUISITION_CASH_B_PER_UNIT) * SimConst.REQUISITION_CIVIL_TONS_PER_UNIT / 10.0) * 10.0
	_req_slider.value = clamp(tons, _req_slider.min_value, _req_slider.max_value)
	_update_preview()


func refresh_from_session(session: RefCounted) -> void:
	_cached_state = session.call("get_state")
	_cached_quarter_data = session.call("get_quarter_data")
	var s = _cached_state
	var q_idx: int = int(s.quarter_index)
	var due_rev: float = float(session.call("get_due_reversals_for_quarter", q_idx))

	_ledger_start_cash_lbl.text = "%.1f" % float(s.quarter_start_cash_b)
	_ledger_tax_lbl.text = "+%.1f" % float(s.quarter_tax_b)
	_ledger_bond_lbl.text = "+%.1f" % float(s.quarter_bond_b)
	_ledger_reversal_lbl.text = "0.0" if abs(due_rev) < 0.05 else "-%.1f" % due_rev
	_ledger_issued_debt_lbl.text = "+%.1f" % float(s.quarter_issued_debt_b)
	_ledger_deferred_lbl.text = "+%.1f" % float(s.quarter_deferred_b)
	_ledger_req_cash_lbl.text = "+%.1f" % float(s.quarter_requisition_cash_b)

	for child in _doc_lines_box.get_children():
		child.queue_free()

	for doc_entry in _cached_quarter_data.get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = s.document_states.get(doc_id, {})
		var alloc_b: float = float(ds.get("allocated_b", 0.0))
		var via_default: bool = bool(ds.get("via_1800_default", false))
		var stamp_zh: String = _stamp_to_zh(str(ds.get("stamp_type", "")))
		var suffix: String = "　副手預設" if via_default else ""

		var line_row := HBoxContainer.new()
		var ledger_left := Label.new()
		ledger_left.text = "%s　%s%s" % [doc_id, stamp_zh, suffix]
		ledger_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ledger_left.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(ledger_left, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
		line_row.add_child(ledger_left)

		var ledger_right := Label.new()
		ledger_right.text = "-%.1f" % alloc_b
		ledger_right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ThemeScript.apply_label_style(ledger_right, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
		line_row.add_child(ledger_right)
		_doc_lines_box.add_child(line_row)

	var cash_end: float = float(s.cash_rm)
	_ledger_cash_end_lbl.text = "%.1f 億馬克" % cash_end
	if cash_end < SimConst.MIN_CASH_END_B:
		ThemeScript.apply_label_style(_ledger_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.RED_PENCIL_LINE)
		_ledger_lock_note_lbl.text = "尚有赤字，未歸零前不得封冊"
		ThemeScript.apply_label_style(_ledger_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.RED_PENCIL_LINE)
		_finalize_btn.disabled = true
	else:
		ThemeScript.apply_label_style(_ledger_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.STAMP_APPROVE)
		_ledger_lock_note_lbl.text = "明帳已平衡，可簽署封冊過季"
		ThemeScript.apply_label_style(_ledger_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE)
		_finalize_btn.disabled = false

	_req_slider.max_value = max(0.0, float(s.civil_goods))
	_update_preview()


func reset_inputs() -> void:
	_on_reset_preview()


func _on_reset_preview() -> void:
	_debt_slider.value = 0.0
	_defer_slider.value = 0.0
	_req_slider.value = 0.0
	_update_preview()


func _on_apply_pressed() -> void:
	apply_poison_requested.emit(
		max(0.0, _debt_slider.value),
		max(0.0, _defer_slider.value),
		max(0.0, _req_slider.value)
	)


func _update_preview() -> void:
	if _cached_state == null:
		return
	var s = _cached_state
	var debt_b: float = max(0.0, _debt_slider.value)
	var defer_b: float = max(0.0, _defer_slider.value)
	var req_tons: float = min(max(0.0, _req_slider.value), float(s.civil_goods))

	_ledger_debt_val_lbl.text = "%.1f 億" % debt_b
	_ledger_defer_val_lbl.text = "%.1f 億" % defer_b
	_ledger_req_val_lbl.text = "%.0f 萬噸" % req_tons

	var new_debt: float = float(s.off_balance_debt) + debt_b
	var cur_inf: float = EconomyScript.calc_inflation_multiplier(float(s.off_balance_debt))
	var new_inf: float = EconomyScript.calc_inflation_multiplier(new_debt)
	_ledger_debt_preview_lbl.text = "表外總債 %.1f 億　通膨 %.3f 至 %.3f 倍" % [new_debt, cur_inf, new_inf]

	var audit_delta: float = EconomyScript.calc_deferred_audit_delta(defer_b)
	var reversal_amt: float = EconomyScript.calc_deferred_reversal_amount(defer_b)
	var due_q: int = int(s.quarter_index) + SimConst.DEFERRED_REVERSAL_DELAY_QUARTERS
	_ledger_defer_preview_lbl.text = "裂痕 +%.2f　第 %d 季回沖 %.1f 億" % [audit_delta, due_q, reversal_amt]

	var req_cash: float = EconomyScript.calc_requisition_cash_b(req_tons)
	var new_alloc: float = max(0.0, float(s.civil_alloc) - req_tons)
	var new_ration: float = EconomyScript.calc_ration_rate(new_alloc, float(s.civil_need_base), str(s.season_key))
	var new_fam_exp: float = EconomyScript.calc_family_expense_rm(float(s.family_size_coeff), str(s.season_key), new_ration, new_inf)
	_ledger_req_preview_lbl.text = "變現 +%.1f 億　配給 %.1f%%　家計 %.0f 馬克" % [req_cash, new_ration * 100.0, new_fam_exp]

	var projected_cash: float = float(s.cash_rm) + debt_b + defer_b + req_cash
	_ledger_projected_lbl.text = "試算期末餘額　%.1f 億馬克　調節 +%.1f 億" % [projected_cash, debt_b + defer_b + req_cash]
	if projected_cash < SimConst.MIN_CASH_END_B:
		ThemeScript.apply_label_style(_ledger_projected_lbl, ThemeScript.FONT_MONO, ThemeScript.RED_PENCIL_LINE)
	else:
		ThemeScript.apply_label_style(_ledger_projected_lbl, ThemeScript.FONT_MONO, ThemeScript.STAMP_APPROVE)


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
