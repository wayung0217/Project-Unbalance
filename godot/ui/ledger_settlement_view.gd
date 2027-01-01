class_name LedgerSettlementView
extends ColorRect

signal apply_poison_requested(issue_debt_b: float, defer_amount_b: float, req_civil_tons: float)
signal finalize_requested()
signal close_requested()
signal start_settlement_requested()

const SimConst = preload("res://data/sim_constants.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")
const ThemeScript = preload("res://ui/office_theme.gd")

var _active_page: String = "books"
var _tab_handover_btn: Button
var _tab_books_btn: Button
var _tab_settle_btn: Button

var _handover_spread: HBoxContainer
var _books_spread: HBoxContainer
var _settle_spread: HBoxContainer

var _narrative_handover_title: Label
var _narrative_handover_date: Label
var _narrative_handover_body: Label
var _narrative_resume_body: Label
var _ledger_resume_meta_lbl: Label

var _ledger_bk_start_lbl: Label
var _ledger_bk_tax_lbl: Label
var _ledger_bk_bond_lbl: Label
var _ledger_bk_alloc_lbl: Label
var _ledger_bk_cash_lbl: Label
var _ledger_bk_heavy_lbl: Label
var _ledger_bk_civil_lbl: Label
var _ledger_bk_debt_lbl: Label
var _ledger_bk_inf_lbl: Label
var _ledger_quad_state_lbl: Label
var _ledger_quad_people_lbl: Label
var _ledger_quad_war_lbl: Label
var _ledger_quad_family_lbl: Label
var _books_end_day_btn: Button

var _ledger_start_cash_lbl: Label
var _ledger_tax_lbl: Label
var _ledger_bond_lbl: Label
var _ledger_reserve_cash_row: HBoxContainer
var _ledger_reserve_cash_lbl: Label
var _ledger_special_levy_row: HBoxContainer
var _ledger_special_levy_key_lbl: Label
var _ledger_special_levy_lbl: Label
var _ledger_forfeiture_row: HBoxContainer
var _ledger_forfeiture_lbl: Label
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

	var outer_col := VBoxContainer.new()
	outer_col.add_theme_constant_override("separation", 0)
	center.add_child(outer_col)

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	outer_col.add_child(tab_row)

	_tab_handover_btn = _make_tab_btn("LedgerTabHandoverBtn", "扉頁交接", "handover")
	tab_row.add_child(_tab_handover_btn)
	_tab_books_btn = _make_tab_btn("LedgerTabBooksBtn", "總帳四表", "books")
	tab_row.add_child(_tab_books_btn)
	_tab_settle_btn = _make_tab_btn("LedgerTabSettleBtn", "平帳籌措", "settle")
	tab_row.add_child(_tab_settle_btn)

	var tab_spacer := Control.new()
	tab_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_row.add_child(tab_spacer)

	var top_close_btn := Button.new()
	top_close_btn.name = "CloseLedgerTopBtn"
	top_close_btn.text = "合上帳簿"
	top_close_btn.custom_minimum_size = Vector2(140, 42)
	ThemeScript.apply_button_style(top_close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 2, 14, 6)
	top_close_btn.pressed.connect(func() -> void: close_requested.emit())
	tab_row.add_child(top_close_btn)

	var cover := PanelContainer.new()
	cover.custom_minimum_size = Vector2(1580, 820)
	cover.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 3, 12, 12))
	outer_col.add_child(cover)

	var stack := Control.new()
	stack.custom_minimum_size = Vector2(1556, 796)
	cover.add_child(stack)

	_handover_spread = _make_spread_container("HandoverSpread")
	stack.add_child(_handover_spread)
	_build_handover_pages(_handover_spread)

	_books_spread = _make_spread_container("FourBooksSpread")
	stack.add_child(_books_spread)
	_build_four_books_pages(_books_spread)

	_settle_spread = _make_spread_container("SettlementSpread")
	stack.add_child(_settle_spread)
	_build_settlement_pages(_settle_spread)

	select_page("books")


func _make_tab_btn(node_name: String, label_txt: String, page_id: String) -> Button:
	var btn := Button.new()
	btn.name = node_name
	btn.text = label_txt
	btn.custom_minimum_size = Vector2(156, 44)
	btn.pressed.connect(func() -> void: select_page(page_id))
	return btn


func _make_spread_container(node_name: String) -> HBoxContainer:
	var spread := HBoxContainer.new()
	spread.name = node_name
	spread.set_anchors_preset(Control.PRESET_FULL_RECT)
	spread.add_theme_constant_override("separation", 0)
	return spread


func _make_book_pages(spread: HBoxContainer) -> Array[PanelContainer]:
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
	return [left_page, right_page]


func _build_handover_pages(spread: HBoxContainer) -> void:
	var pages: Array[PanelContainer] = _make_book_pages(spread)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 12)
	pages[0].add_child(lv)

	_narrative_handover_title = Label.new()
	_narrative_handover_title.text = "前任總主計長交接便箋"
	ThemeScript.apply_label_style(_narrative_handover_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	lv.add_child(_narrative_handover_title)

	_narrative_handover_date = Label.new()
	ThemeScript.apply_label_style(_narrative_handover_date, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	lv.add_child(_narrative_handover_date)

	lv.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(scroll)

	_narrative_handover_body = Label.new()
	_narrative_handover_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_handover_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_narrative_handover_body.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(_narrative_handover_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	scroll.add_child(_narrative_handover_body)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 14)
	pages[1].add_child(rv)

	var r_title := Label.new()
	r_title.text = "人事履歷卡"
	ThemeScript.apply_label_style(r_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	rv.add_child(r_title)

	rv.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, 2, 22, 18))
	rv.add_child(card)

	_narrative_resume_body = Label.new()
	_narrative_resume_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_resume_body.add_theme_constant_override("line_spacing", 10)
	ThemeScript.apply_label_style(_narrative_resume_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	card.add_child(_narrative_resume_body)

	var meta_box := PanelContainer.new()
	meta_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.BRASS_SHADOW, 2, 20, 14))
	rv.add_child(meta_box)

	_ledger_resume_meta_lbl = Label.new()
	_ledger_resume_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ledger_resume_meta_lbl.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(_ledger_resume_meta_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	meta_box.add_child(_ledger_resume_meta_lbl)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(sp)

	var go_books_btn := Button.new()
	go_books_btn.text = "翻閱四本帳"
	go_books_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(go_books_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
	go_books_btn.pressed.connect(func() -> void: select_page("books"))
	rv.add_child(go_books_btn)


func _build_four_books_pages(spread: HBoxContainer) -> void:
	var pages: Array[PanelContainer] = _make_book_pages(spread)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	pages[0].add_child(lv)

	var l_title := Label.new()
	l_title.text = "國庫明帳與實物雙池"
	ThemeScript.apply_label_style(l_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	lv.add_child(l_title)

	var ledger_sub := Label.new()
	ledger_sub.text = "借方 SOLL 與 貸方 HABEN　單位億馬克"
	ThemeScript.apply_label_style(ledger_sub, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	lv.add_child(ledger_sub)

	lv.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	_ledger_bk_start_lbl = _add_ledger_row(lv, "期初國庫現金")
	_ledger_bk_tax_lbl = _add_ledger_row(lv, "本季常規稅收")
	_ledger_bk_bond_lbl = _add_ledger_row(lv, "公開市場長債")
	_ledger_bk_alloc_lbl = _add_ledger_row(lv, "已批公文實撥")
	lv.add_child(_make_rule(ThemeScript.PAPER_BORDER, 1))
	_ledger_bk_cash_lbl = _add_ledger_row(lv, "當前帳面餘額")

	lv.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))
	var pool_hdr := Label.new()
	pool_hdr.text = "實物雙池與暗債"
	ThemeScript.apply_label_style(pool_hdr, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	lv.add_child(pool_hdr)

	_ledger_bk_heavy_lbl = _add_ledger_row(lv, "重工產能上限")
	_ledger_bk_civil_lbl = _add_ledger_row(lv, "民生物資存量")
	_ledger_bk_debt_lbl = _add_ledger_row(lv, "表外承兌暗帳")
	_ledger_bk_inf_lbl = _add_ledger_row(lv, "黑市通膨指數")

	var lsp := Control.new()
	lsp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(lsp)

	_books_end_day_btn = Button.new()
	_books_end_day_btn.name = "BooksProceedSettleBtn"
	_books_end_day_btn.text = "18:00 封帳"
	_books_end_day_btn.custom_minimum_size = Vector2(0, 48)
	ThemeScript.apply_button_style(_books_end_day_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 8)
	_books_end_day_btn.pressed.connect(func() -> void: start_settlement_requested.emit())
	lv.add_child(_books_end_day_btn)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 12)
	pages[1].add_child(rv)

	var r_title := Label.new()
	r_title.text = "四本無法平的帳"
	ThemeScript.apply_label_style(r_title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	rv.add_child(r_title)

	rv.add_child(_make_rule(ThemeScript.INK_PRIMARY, 2))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	rv.add_child(grid)

	_ledger_quad_state_lbl = _make_quad_card(grid, "國家帳", ThemeScript.STAMP_REDUCE)
	_ledger_quad_people_lbl = _make_quad_card(grid, "人民帳", ThemeScript.STAMP_APPROVE)
	_ledger_quad_war_lbl = _make_quad_card(grid, "戰爭帳", ThemeScript.STAMP_REJECT)
	_ledger_quad_family_lbl = _make_quad_card(grid, "家庭帳", ThemeScript.BRASS_SHADOW)


func _make_quad_card(parent: GridContainer, title_txt: String, accent: Color) -> Label:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, accent, 2, 18, 16))
	parent.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = title_txt
	ThemeScript.apply_label_style(title, ThemeScript.FONT_SUBHEAD, accent)
	vbox.add_child(title)

	vbox.add_child(_make_rule(accent, 2))

	var ledger_lbl := Label.new()
	ledger_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ledger_lbl.add_theme_constant_override("line_spacing", 8)
	ThemeScript.apply_label_style(ledger_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	vbox.add_child(ledger_lbl)
	return ledger_lbl


func _build_settlement_pages(spread: HBoxContainer) -> void:
	var pages: Array[PanelContainer] = _make_book_pages(spread)
	_build_left_page(pages[0])
	_build_right_page(pages[1])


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
	_ledger_reserve_cash_row = HBoxContainer.new()
	_ledger_reserve_cash_row.name = "LedgerReserveCashRow"
	_ledger_reserve_cash_row.visible = false
	var reserve_key_lbl := Label.new()
	reserve_key_lbl.text = "機動儲備調撥"
	reserve_key_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(reserve_key_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE, false, true)
	_ledger_reserve_cash_row.add_child(reserve_key_lbl)
	_ledger_reserve_cash_lbl = Label.new()
	_ledger_reserve_cash_lbl.name = "ledger_reserve_cash_val"
	_ledger_reserve_cash_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_ledger_reserve_cash_lbl, ThemeScript.FONT_MONO, ThemeScript.STAMP_APPROVE)
	_ledger_reserve_cash_row.add_child(_ledger_reserve_cash_lbl)
	vbox.add_child(_ledger_reserve_cash_row)
	_ledger_special_levy_row = HBoxContainer.new()
	_ledger_special_levy_row.name = "LedgerSpecialLevyRow"
	_ledger_special_levy_row.visible = false
	_ledger_special_levy_key_lbl = Label.new()
	_ledger_special_levy_key_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(_ledger_special_levy_key_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	_ledger_special_levy_row.add_child(_ledger_special_levy_key_lbl)
	_ledger_special_levy_lbl = Label.new()
	_ledger_special_levy_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_ledger_special_levy_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	_ledger_special_levy_row.add_child(_ledger_special_levy_lbl)
	vbox.add_child(_ledger_special_levy_row)
	_ledger_forfeiture_row = HBoxContainer.new()
	_ledger_forfeiture_row.name = "LedgerForfeitureRow"
	_ledger_forfeiture_row.visible = false
	var forfeit_key_lbl := Label.new()
	forfeit_key_lbl.text = "審計院查封罰沒入庫"
	forfeit_key_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(forfeit_key_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE, false, true)
	_ledger_forfeiture_row.add_child(forfeit_key_lbl)
	_ledger_forfeiture_lbl = Label.new()
	_ledger_forfeiture_lbl.name = "ledger_forfeiture_val"
	_ledger_forfeiture_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_ledger_forfeiture_lbl, ThemeScript.FONT_MONO, ThemeScript.STAMP_APPROVE)
	_ledger_forfeiture_row.add_child(_ledger_forfeiture_lbl)
	vbox.add_child(_ledger_forfeiture_row)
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
	lock_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, 2, 14, 10))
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
		vbox, "增發特別承兌暗債", "億", 0.0, 60.0, 0.5, ThemeScript.STAMP_REDUCE, "Debt"
	)
	_debt_slider = debt_block["slider"]
	_ledger_debt_val_lbl = debt_block["value_lbl"]
	_ledger_debt_preview_lbl = debt_block["preview_lbl"]
	(debt_block["fill_btn"] as Button).pressed.connect(_on_quick_fill_debt)

	var defer_block: Dictionary = _make_poison_slider_block(
		vbox, "跨期在途款項遞延", "億", 0.0, 60.0, 0.5, ThemeScript.STAMP_PROSECUTE, "Defer"
	)
	_defer_slider = defer_block["slider"]
	_ledger_defer_val_lbl = defer_block["value_lbl"]
	_ledger_defer_preview_lbl = defer_block["preview_lbl"]
	(defer_block["fill_btn"] as Button).pressed.connect(_on_quick_fill_defer)

	var req_block: Dictionary = _make_poison_slider_block(
		vbox, "強徵民生實物變現", "萬噸", 0.0, 1000.0, 10.0, ThemeScript.STAMP_REJECT, "Req"
	)
	_req_slider = req_block["slider"]
	_ledger_req_val_lbl = req_block["value_lbl"]
	_ledger_req_preview_lbl = req_block["preview_lbl"]
	(req_block["fill_btn"] as Button).pressed.connect(_on_quick_fill_req)

	var proj_panel := PanelContainer.new()
	proj_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 14, 10))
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
	panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 14, 10))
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


func select_page(page_id: String) -> void:
	var is_settlement: bool = _cached_state != null and str(_cached_state.phase) == SimConst.PHASE_LEDGER_SETTLEMENT
	if page_id == "settle" and not is_settlement:
		page_id = "books"
	_active_page = page_id
	_handover_spread.visible = (page_id == "handover")
	_books_spread.visible = (page_id == "books")
	_settle_spread.visible = (page_id == "settle")
	_tab_settle_btn.visible = is_settlement
	_style_tab(_tab_handover_btn, page_id == "handover")
	_style_tab(_tab_books_btn, page_id == "books")
	_style_tab(_tab_settle_btn, page_id == "settle")


func _style_tab(btn: Button, active: bool) -> void:
	ThemeScript.apply_button_style(
		btn,
		ThemeScript.PAPER_LEDGER if active else ThemeScript.BG_WALNUT_MID,
		ThemeScript.PAPER_DOC if active else ThemeScript.BG_WALNUT_LIGHT,
		ThemeScript.BRASS_PRIMARY if active else ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_PRIMARY if active else ThemeScript.INK_ON_DARK,
		ThemeScript.FONT_BODY_MIN,
		2,
		16,
		6
	)


func open_for_session(session: RefCounted, preferred_page: String = "") -> void:
	refresh_from_session(session)
	var st = session.call("get_state")
	if not preferred_page.is_empty():
		select_page(preferred_page)
	elif str(st.phase) == SimConst.PHASE_LEDGER_SETTLEMENT:
		select_page("settle")
	elif bool(session.call("consume_q1_ledger_first_open")):
		select_page("handover")
	else:
		select_page("books")


func _remaining_deficit() -> float:
	if _cached_state == null:
		return 0.0
	return max(0.0, -float(_cached_state.cash_rm))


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
	var is_settlement: bool = str(s.phase) == SimConst.PHASE_LEDGER_SETTLEMENT

	var handover: Dictionary = _cached_quarter_data.get("handover_note", {})
	_narrative_handover_title.text = str(handover.get("title", "前任總主計長交接便箋"))
	_narrative_handover_date.text = str(handover.get("date_label", ""))
	_narrative_handover_body.text = str(handover.get("body", ""))

	var resume: Dictionary = _cached_quarter_data.get("personnel_resume", {})
	_narrative_resume_body.text = "%s\n%s\n%s\n%s\n\n%s" % [
		str(resume.get("name_label", "")),
		str(resume.get("origin_label", "")),
		str(resume.get("salary_label", "")),
		str(resume.get("family_label", "")),
		str(resume.get("note_label", "")),
	]
	_ledger_resume_meta_lbl.text = "當前時鐘：%s\n本期階段：%s\n待審或已批總額：%.1f 億馬克\n表外暗帳結餘：%.1f 億馬克" % [
		str(session.call("get_clock_label")),
		_phase_zh(str(s.phase)),
		float(s.get_total_allocated_b()),
		float(s.off_balance_debt),
	]

	_ledger_bk_start_lbl.text = "%.1f" % float(s.quarter_start_cash_b)
	_ledger_bk_tax_lbl.text = "+%.1f" % float(s.quarter_tax_b)
	_ledger_bk_bond_lbl.text = "+%.1f" % float(s.quarter_bond_b)
	_ledger_bk_alloc_lbl.text = "-%.1f" % float(s.get_total_allocated_b())
	_ledger_bk_cash_lbl.text = "%.1f 億" % float(s.cash_rm)
	_ledger_bk_heavy_lbl.text = "%.0f 萬噸" % float(s.heavy_ind_cap)
	_ledger_bk_civil_lbl.text = "%.0f 萬噸" % float(s.civil_goods)
	_ledger_bk_debt_lbl.text = "%.1f 億" % float(s.off_balance_debt)
	_ledger_bk_inf_lbl.text = "%.3f 倍" % float(s.last_inflation_index)

	_books_end_day_btn.visible = (str(s.phase) == SimConst.PHASE_DESK_REVIEW)

	_ledger_quad_state_lbl.text = "期末明帳現金：%.1f 億馬克\n常規稅收與長債：%.1f 億馬克\n表外承兌暗帳：%.1f 億馬克\n審計院帳面裂痕：%.1f" % [
		float(s.cash_rm),
		float(s.quarter_tax_b) + float(s.quarter_bond_b) + float(s.quarter_special_levy_b),
		float(s.off_balance_debt),
		float(s.audit_cracks),
	]
	_ledger_quad_people_lbl.text = "民生物資存量：%.0f 萬噸\n當季配給核定：%.0f 萬噸\n官方配給覆蓋率：%.1f%%\n黑市通膨倍數：%.3f 倍" % [
		float(s.civil_goods),
		float(s.civil_alloc),
		float(s.last_ration_rate) * 100.0,
		float(s.last_inflation_index),
	]
	var war_pct: float = float(s.budget_alloc_ratios.get("WAR", 0.35)) * 100.0
	var ind_pct: float = float(s.budget_alloc_ratios.get("IND", 0.30)) * 100.0
	_ledger_quad_war_lbl.text = "軍工預算切餅：%.0f%%\n重工擴產切餅：%.0f%%\n重工產能配額：%.0f 萬噸\n本季強徵變現：%.1f 億馬克" % [
		war_pct,
		ind_pct,
		float(s.heavy_ind_alloc),
		float(s.quarter_requisition_cash_b),
	]
	_ledger_quad_family_lbl.text = "家庭現金餘額：%.0f 馬克\n凍漲季度薪俸：%.0f 馬克\n估算季度開銷：%.0f 馬克\n官方糧煤配給：%.1f%%" % [
		float(s.family_cash),
		SimConst.QUARTERLY_SALARY_RM,
		float(s.last_family_expense_rm),
		float(s.last_ration_rate) * 100.0,
	]

	_ledger_start_cash_lbl.text = "%.1f" % float(s.quarter_start_cash_b)
	_ledger_tax_lbl.text = "+%.1f" % float(s.quarter_tax_b)
	_ledger_bond_lbl.text = "+%.1f" % float(s.quarter_bond_b)
	var reserve_cash_b: float = float(s.quarter_reserve_cash_b)
	if _ledger_reserve_cash_row != null and _ledger_reserve_cash_lbl != null:
		_ledger_reserve_cash_row.visible = reserve_cash_b > 0.001
		if reserve_cash_b > 0.001:
			_ledger_reserve_cash_lbl.text = "+%.1f" % reserve_cash_b
	var special_levy_b: float = float(s.quarter_special_levy_b)
	if _ledger_special_levy_row != null:
		_ledger_special_levy_row.visible = special_levy_b > 0.0
		if special_levy_b > 0.0:
			_ledger_special_levy_key_lbl.text = str(s.quarter_special_levy_label)
			_ledger_special_levy_lbl.text = "+%.1f" % special_levy_b
	var forfeiture_b: float = float(s.quarter_forfeiture_b)
	if _ledger_forfeiture_row != null and _ledger_forfeiture_lbl != null:
		_ledger_forfeiture_row.visible = forfeiture_b > 0.0
		if forfeiture_b > 0.0:
			_ledger_forfeiture_lbl.text = "+%.1f" % forfeiture_b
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
		var stamp_type: String = str(ds.get("stamp_type", ""))
		var stamp_zh: String = _stamp_to_zh(stamp_type)
		var suffix: String = "　副手預設" if via_default else ""

		var line_row := HBoxContainer.new()
		var ledger_left := Label.new()
		ledger_left.text = "%s　%s%s" % [doc_id, stamp_zh, suffix]
		ledger_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ledger_left.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(ledger_left, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
		line_row.add_child(ledger_left)

		var ledger_right := Label.new()
		ledger_right.name = "ledger_doc_amt_" + doc_id
		if alloc_b <= 0.001 and (stamp_type == SimConst.STAMP_REJECT or stamp_type == SimConst.STAMP_PROSECUTE):
			ledger_right.text = "停撥"
		else:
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
		_finalize_btn.add_theme_color_override("font_disabled_color", Color("#C5C2B8"))
	else:
		ThemeScript.apply_label_style(_ledger_cash_end_lbl, ThemeScript.FONT_HEADLINE, ThemeScript.STAMP_APPROVE)
		_ledger_lock_note_lbl.text = "明帳已平衡，可簽署封冊過季"
		ThemeScript.apply_label_style(_ledger_lock_note_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_APPROVE)
		_finalize_btn.disabled = false

	_req_slider.max_value = max(0.0, float(s.civil_goods))
	_tab_settle_btn.visible = is_settlement
	if is_settlement and _active_page != "settle":
		select_page("settle")
	elif (not is_settlement) and _active_page == "settle":
		select_page("books")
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


func _phase_zh(phase: String) -> String:
	match phase:
		SimConst.PHASE_MORNING_PAPER:
			return "晨報閱覽"
		SimConst.PHASE_BUDGET_ALLOC:
			return "季度切餅令"
		SimConst.PHASE_MORNING_FILING:
			return "晨間收發"
		SimConst.PHASE_DESK_REVIEW:
			return "案頭審批"
		SimConst.PHASE_LEDGER_SETTLEMENT:
			return "18:00 平帳"
		SimConst.PHASE_BERLIN_NIGHT:
			return "柏林之夜"
		SimConst.PHASE_QUARTER_COMPLETE:
			return "季末結算"
		_:
			return "進行中"
