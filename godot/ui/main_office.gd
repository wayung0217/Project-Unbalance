extends Control

const SimConst = preload("res://data/sim_constants.gd")
const SessionScript = preload("res://sim/game_session.gd")
const SaveManagerScript = preload("res://sim/save_manager.gd")
const ThemeScript = preload("res://ui/office_theme.gd")
const PropsScript = preload("res://ui/office_props.gd")
const PaperCardScript = preload("res://ui/paper_card.gd")
const RedPencilOverlayScript = preload("res://ui/red_pencil_overlay.gd")
const LedgerViewScript = preload("res://ui/ledger_settlement_view.gd")
const BerlinNightViewScript = preload("res://ui/berlin_night_view.gd")
const SaveLoadPanelScript = preload("res://ui/save_load_panel.gd")

var session: SessionScript
var _panorama: Control
var _backdrop: PropsScript.OfficeBackdropCanvas
var _focus_layer: Control

var _map_prop: PropsScript.EuropeMapProp
var _clock_prop: PropsScript.WallClockProp
var _archive_prop: PropsScript.ArchiveCabinetProp
var _deputy_prop: PropsScript.DeputyDoorProp
var _phone_prop: PropsScript.RotaryPhoneProp
var _paper_prop: PropsScript.MorningPaperProp
var _ledger_prop: PropsScript.DeskLedgerBookProp
var _pending_tray_prop: PropsScript.DocumentTrayProp
var _stamped_tray_prop: PropsScript.DocumentTrayProp
var _save_drawer_prop: PropsScript.SaveDrawerProp

var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_tween: Tween
var _focus_tween: Tween
var _dock_tween: Tween

var _morning_paper_overlay: ColorRect
var _budget_overlay: ColorRect
var _filing_overlay: ColorRect
var _dossier_overlay: Control
var _archive_overlay: ColorRect
var _phone_overlay: ColorRect
var _map_overlay: ColorRect
var _end_of_day_overlay: ColorRect
var _ledger_overlay: LedgerViewScript
var _berlin_night_overlay: BerlinNightViewScript
var _save_load_overlay: SaveLoadPanelScript

var _review_desk_area: Control
var _red_pencil_overlay: RedPencilOverlayScript
var _stamp_dock: PanelContainer
var _red_pencil_btn: PropsScript.RedPencilButton
var _stamp_buttons: Dictionary = {}
var _stamp_popover: PanelContainer
var _popover_title: Label
var _popover_slider: HSlider
var _popover_val_lbl: Label
var _popover_preset_btn: Button
var _pending_stamp_type: String = ""

var _budget_sliders: Dictionary = {}
var _budget_val_labels: Dictionary = {}
var _budget_hint_lbl: Label

var _archive_list_box: VBoxContainer
var _archive_selected_dept: String = "IND"
var _archive_dept_btns: Dictionary = {}

var _phone_portrait: PropsScript.PortraitSilhouette
var _dialogue_speaker_lbl: Label
var _dialogue_role_lbl: Label
var _dialogue_history_box: VBoxContainer
var _dialogue_choices_box: VBoxContainer
var _phone_selected_ext: String = "101"

var _open_cards: Dictionary = {}
var _selected_doc_id: String = ""
var _red_pencil_active: bool = false
var _red_first_doc: String = ""
var _red_first_field: String = ""
var _focus_open: bool = false
var _dock_visible: bool = false


func _ready() -> void:
	name = "MainOffice"
	theme = ThemeScript.build_base_theme()
	session = SessionScript.new()
	_build_office_panorama()
	_build_focus_layer()
	_sync_all_visuals()
	var capture_dir: String = _parse_capture_arg()
	if not capture_dir.is_empty():
		call_deferred("_run_visual_capture", capture_dir)


func _build_office_panorama() -> void:
	_panorama = Control.new()
	_panorama.name = "OfficePanorama"
	_panorama.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panorama.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_panorama)

	_backdrop = PropsScript.OfficeBackdropCanvas.new()
	_panorama.add_child(_backdrop)

	_map_prop = PropsScript.EuropeMapProp.new(false)
	_map_prop.position = Vector2(680, 118)
	_map_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_map_prop)

	_clock_prop = PropsScript.WallClockProp.new()
	_clock_prop.position = Vector2(1265, 130)
	_clock_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_clock_prop)

	_archive_prop = PropsScript.ArchiveCabinetProp.new()
	_archive_prop.position = Vector2(58, 250)
	_archive_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_archive_prop)

	_deputy_prop = PropsScript.DeputyDoorProp.new()
	_deputy_prop.position = Vector2(1590, 175)
	_deputy_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_deputy_prop)

	_phone_prop = PropsScript.RotaryPhoneProp.new()
	_phone_prop.position = Vector2(180, 620)
	_phone_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_phone_prop)

	_paper_prop = PropsScript.MorningPaperProp.new()
	_paper_prop.position = Vector2(515, 650)
	_paper_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_paper_prop)

	_ledger_prop = PropsScript.DeskLedgerBookProp.new()
	_ledger_prop.position = Vector2(950, 675)
	_ledger_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_ledger_prop)

	_pending_tray_prop = PropsScript.DocumentTrayProp.new("inbox", "待審公文", false)
	_pending_tray_prop.position = Vector2(1225, 595)
	_pending_tray_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_pending_tray_prop)

	_stamped_tray_prop = PropsScript.DocumentTrayProp.new("outbox", "已批公文", true)
	_stamped_tray_prop.position = Vector2(1555, 650)
	_stamped_tray_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_stamped_tray_prop)

	_save_drawer_prop = PropsScript.SaveDrawerProp.new()
	_save_drawer_prop.position = Vector2(210, 996)
	_save_drawer_prop.prop_clicked.connect(_on_prop_clicked)
	_panorama.add_child(_save_drawer_prop)

	_toast_panel = PanelContainer.new()
	_toast_panel.name = "ToastBanner"
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.position = Vector2(660, 40)
	_toast_panel.custom_minimum_size = Vector2(600, 0)
	_toast_panel.z_index = 90
	_toast_panel.add_theme_stylebox_override(
		"panel",
		ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 2, 20, 10)
	)
	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_toast_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_ON_DARK)
	_toast_panel.add_child(_toast_lbl)
	add_child(_toast_panel)


func _build_focus_layer() -> void:
	_focus_layer = Control.new()
	_focus_layer.name = "FocusLayer"
	_focus_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_focus_layer.visible = false
	_focus_layer.z_index = 40
	add_child(_focus_layer)

	_build_morning_paper_overlay()
	_build_budget_overlay()
	_build_filing_overlay()
	_build_dossier_review_overlay()
	_build_archive_cabinet_overlay()
	_build_phone_overlay()
	_build_map_zoom_overlay()
	_build_end_of_day_overlay()

	_ledger_overlay = LedgerViewScript.new()
	_ledger_overlay.apply_poison_requested.connect(_on_apply_poison_requested)
	_ledger_overlay.finalize_requested.connect(_on_finalize_ledger_requested)
	_ledger_overlay.close_requested.connect(close_focus)
	_focus_layer.add_child(_ledger_overlay)

	_berlin_night_overlay = BerlinNightViewScript.new()
	_berlin_night_overlay.night_choice_selected.connect(_on_night_choice_selected)
	_berlin_night_overlay.open_save_requested.connect(open_save_load)
	_berlin_night_overlay.restart_requested.connect(_on_restart_quarter)
	_focus_layer.add_child(_berlin_night_overlay)

	_save_load_overlay = SaveLoadPanelScript.new()
	_save_load_overlay.save_slot_requested.connect(_on_save_slot_requested)
	_save_load_overlay.load_slot_requested.connect(_on_load_slot_requested)
	_save_load_overlay.delete_slot_requested.connect(_on_delete_slot_requested)
	_save_load_overlay.close_requested.connect(close_focus)
	_focus_layer.add_child(_save_load_overlay)


func _build_morning_paper_overlay() -> void:
	_morning_paper_overlay = ColorRect.new()
	_morning_paper_overlay.name = "MorningPaperOverlay"
	_morning_paper_overlay.color = ThemeScript.OVERLAY_SCRIM
	_morning_paper_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_morning_paper_overlay.visible = false
	_focus_layer.add_child(_morning_paper_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_morning_paper_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_NEWSPAPER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.INK_PRIMARY,
		8,
		40,
		30
	)
	frame[0].custom_minimum_size = Vector2(1060, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var masthead := Label.new()
	masthead.text = "《柏林晨報》"
	masthead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(masthead, ThemeScript.FONT_HEADLINE, ThemeScript.INK_PRIMARY)
	vbox.add_child(masthead)

	var doc_date_lbl := Label.new()
	doc_date_lbl.text = str(session.get_quarter_data().get("period_title", ""))
	doc_date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(doc_date_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_date_lbl)

	var rule := ColorRect.new()
	rule.color = ThemeScript.INK_PRIMARY
	rule.custom_minimum_size = Vector2(0, 3)
	vbox.add_child(rule)

	var mp: Dictionary = session.get_quarter_data().get("morning_paper", {})
	var doc_head_lbl := Label.new()
	doc_head_lbl.text = str(mp.get("headline", ""))
	doc_head_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(doc_head_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_head_lbl)

	var doc_brief_lbl := Label.new()
	doc_brief_lbl.text = str(mp.get("cold_brief", ""))
	doc_brief_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(doc_brief_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_SECONDARY)
	vbox.add_child(doc_brief_lbl)

	var illus := _make_newspaper_illustration()
	vbox.add_child(illus)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	var close_btn := Button.new()
	close_btn.name = "CloseMorningPaperBtn"
	close_btn.text = "收起晨報"
	close_btn.custom_minimum_size = Vector2(180, 50)
	ThemeScript.apply_button_style(close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 18, 10)
	close_btn.pressed.connect(_on_morning_paper_closed)
	btn_row.add_child(close_btn)


func _make_newspaper_illustration() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(960, 220)
	panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, 1, 12, 12))
	var art := Control.new()
	art.custom_minimum_size = Vector2(920, 190)
	art.draw.connect(func() -> void:
		var w: float = art.size.x
		var h: float = art.size.y
		art.draw_rect(Rect2(0, 0, w, h), Color("#DDD4BE"), true)
		var ground_y: float = h - 26.0
		art.draw_rect(Rect2(0, ground_y, w, 26.0), ThemeScript.INK_SECONDARY, true)
		var smoke_col := Color(0.32, 0.29, 0.27, 0.28)
		for i in range(8):
			var bx: float = 48.0 + float(i) * 108.0
			var bw: float = 76.0 if i % 2 == 0 else 64.0
			var bh: float = 68.0 + float((i * 29) % 52)
			art.draw_rect(Rect2(bx, ground_y - bh, bw, bh), ThemeScript.INK_PRIMARY.lightened(0.08 if i % 2 == 0 else 0.0), true)
			art.draw_colored_polygon(PackedVector2Array([
				Vector2(bx, ground_y - bh),
				Vector2(bx + bw * 0.5, ground_y - bh - 18.0),
				Vector2(bx + bw, ground_y - bh),
			]), ThemeScript.INK_SECONDARY)
			if i % 2 == 0:
				var sx: float = bx + bw * 0.65
				var sy: float = ground_y - bh - 56.0
				art.draw_rect(Rect2(sx - 6.0, sy, 12.0, 56.0), ThemeScript.INK_PRIMARY, true)
				art.draw_circle(Vector2(sx + 10.0, sy - 8.0), 11.0, smoke_col)
				art.draw_circle(Vector2(sx + 28.0, sy - 16.0), 15.0, Color(0.32, 0.29, 0.27, 0.20))
				art.draw_circle(Vector2(sx + 50.0, sy - 24.0), 18.0, Color(0.32, 0.29, 0.27, 0.13))
			for wy in range(2):
				for wx in range(3):
					art.draw_rect(Rect2(bx + 12.0 + float(wx) * 18.0, ground_y - bh + 16.0 + float(wy) * 20.0, 10.0, 12.0), Color("#DDD4BE"), true)
	)
	panel.add_child(art)
	return panel


func _build_budget_overlay() -> void:
	_budget_overlay = ColorRect.new()
	_budget_overlay.name = "BudgetAllocOverlay"
	_budget_overlay.color = ThemeScript.OVERLAY_SCRIM
	_budget_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_budget_overlay.visible = false
	_focus_layer.add_child(_budget_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_budget_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(880, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "年度資源分配指令"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var items: Array[Array] = [
		["WAR", "軍工配額", 35.0, ThemeScript.STAMP_REJECT],
		["IND", "重工擴產", 30.0, ThemeScript.STAMP_REDUCE],
		["CIVIL", "民生保供", 25.0, ThemeScript.STAMP_APPROVE],
		["RESERVE", "戰略儲備", 10.0, ThemeScript.BRASS_SHADOW],
	]
	for item in items:
		var key: String = str(item[0])
		var zh: String = str(item[1])
		var init_v: float = float(item[2])
		var accent: Color = item[3]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		vbox.add_child(row)
		var lbl := Label.new()
		lbl.text = zh
		lbl.custom_minimum_size = Vector2(120, 0)
		ThemeScript.apply_label_style(lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
		row.add_child(lbl)
		var slider := HSlider.new()
		slider.name = "BudgetSlider_" + key
		slider.min_value = 0.0
		slider.max_value = 80.0
		slider.step = 1.0
		slider.value = init_v
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ThemeScript.apply_slider_style(slider, accent)
		slider.value_changed.connect(func(_v: float) -> void: _update_budget_readout())
		row.add_child(slider)
		var ledger_v := Label.new()
		ledger_v.custom_minimum_size = Vector2(80, 0)
		ledger_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ThemeScript.apply_label_style(ledger_v, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
		row.add_child(ledger_v)
		_budget_sliders[key] = slider
		_budget_val_labels[key] = ledger_v

	_budget_hint_lbl = Label.new()
	_budget_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_budget_hint_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_SECONDARY)
	vbox.add_child(_budget_hint_lbl)
	_update_budget_readout()

	var submit_btn := Button.new()
	submit_btn.name = "SubmitBudgetBtn"
	submit_btn.text = "簽發切餅令"
	submit_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(submit_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 18, 10)
	submit_btn.pressed.connect(_on_budget_submitted)
	vbox.add_child(submit_btn)


func _build_filing_overlay() -> void:
	_filing_overlay = ColorRect.new()
	_filing_overlay.name = "MorningFilingOverlay"
	_filing_overlay.color = ThemeScript.OVERLAY_SCRIM
	_filing_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_filing_overlay.visible = false
	_focus_layer.add_child(_filing_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_filing_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_DOC,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(760, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "晨間收發核對"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var doc_body := Label.new()
	doc_body.text = "兩份待審卷宗已放入桌面收件木盤，副手已完成索引歸檔。"
	doc_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(doc_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(doc_body)

	var start_btn := Button.new()
	start_btn.name = "StartReviewBtn"
	start_btn.text = "開始審批"
	start_btn.custom_minimum_size = Vector2(0, 50)
	ThemeScript.apply_button_style(start_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_SUBHEAD, 2, 18, 10)
	start_btn.pressed.connect(_on_filing_completed)
	vbox.add_child(start_btn)


func _build_dossier_review_overlay() -> void:
	_dossier_overlay = Control.new()
	_dossier_overlay.name = "DossierReviewOverlay"
	_dossier_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dossier_overlay.visible = false
	_focus_layer.add_child(_dossier_overlay)

	var blotter_bg := ColorRect.new()
	blotter_bg.color = ThemeScript.BG_DESK_BLOTTER
	blotter_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dossier_overlay.add_child(blotter_bg)

	var border_frame := Panel.new()
	border_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	border_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(Color(0, 0, 0, 0), ThemeScript.BG_WALNUT_DARK, 18))
	_dossier_overlay.add_child(border_frame)

	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(28, 22)
	top_bar.size = Vector2(1864, 58)
	top_bar.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 2, 16, 8))
	_dossier_overlay.add_child(top_bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top_bar.add_child(top_row)

	var bar_title := Label.new()
	bar_title.text = "案頭審閱"
	ThemeScript.apply_label_style(bar_title, ThemeScript.FONT_SUBHEAD, ThemeScript.BRASS_HOVER)
	top_row.add_child(bar_title)

	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var tab_btn := Button.new()
		tab_btn.name = "OpenDocBtn_" + doc_id
		tab_btn.text = doc_id
		ThemeScript.apply_button_style(tab_btn, ThemeScript.FOLDER_KRAFT, ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 12, 6)
		tab_btn.pressed.connect(func() -> void: open_desk_document(doc_id))
		top_row.add_child(tab_btn)

	var arch_btn := Button.new()
	arch_btn.name = "OpenCabinetFromDeskBtn"
	arch_btn.text = "卷宗櫃"
	ThemeScript.apply_button_style(arch_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_LIGHT, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 14, 6)
	arch_btn.pressed.connect(open_archive_cabinet)
	top_row.add_child(arch_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	var back_btn := Button.new()
	back_btn.name = "BackToOfficeBtn"
	back_btn.text = "返回案頭"
	ThemeScript.apply_button_style(back_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 2, 16, 6)
	back_btn.pressed.connect(close_focus)
	top_row.add_child(back_btn)

	_review_desk_area = Control.new()
	_review_desk_area.name = "ReviewDeskArea"
	_review_desk_area.position = Vector2(28, 92)
	_review_desk_area.size = Vector2(1864, 836)
	_review_desk_area.mouse_filter = Control.MOUSE_FILTER_PASS
	_dossier_overlay.add_child(_review_desk_area)

	_red_pencil_overlay = RedPencilOverlayScript.new()
	_red_pencil_overlay.name = "RedPencilOverlay"
	_red_pencil_overlay.z_index = 25
	_review_desk_area.add_child(_red_pencil_overlay)

	_stamp_dock = PanelContainer.new()
	_stamp_dock.name = "StampDock"
	_stamp_dock.position = Vector2(360, 1090)
	_stamp_dock.size = Vector2(1200, 114)
	_stamp_dock.visible = false
	_stamp_dock.z_index = 35
	_stamp_dock.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, 3, 18, 10))
	_dossier_overlay.add_child(_stamp_dock)

	var dock_row := HBoxContainer.new()
	dock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_row.add_theme_constant_override("separation", 14)
	_stamp_dock.add_child(dock_row)

	var stamp_specs: Array[Array] = [
		[SimConst.STAMP_APPROVE, "GENEHMIGT", ThemeScript.STAMP_APPROVE, false],
		[SimConst.STAMP_REDUCE, "GEKÜRZT", ThemeScript.STAMP_REDUCE, false],
		[SimConst.STAMP_REJECT, "ABGELEHNT", ThemeScript.STAMP_REJECT, false],
		[SimConst.STAMP_PROSECUTE, "PRÜFUNG", ThemeScript.STAMP_PROSECUTE, false],
		[SimConst.STAMP_GREY_PEN, "灰色鋼筆", ThemeScript.PEN_GREY_INK, true],
	]
	for spec in stamp_specs:
		var s_id: String = str(spec[0])
		var s_word: String = str(spec[1])
		var s_col: Color = spec[2]
		var is_grey: bool = bool(spec[3])
		var btn := PropsScript.StampToolButton.new(s_id, s_word, s_col, is_grey)
		btn.pressed.connect(_on_stamp_tool_pressed.bind(s_id))
		dock_row.add_child(btn)
		_stamp_buttons[s_id] = btn

	_red_pencil_btn = PropsScript.RedPencilButton.new()
	_red_pencil_btn.pressed.connect(_toggle_red_pencil_mode)
	dock_row.add_child(_red_pencil_btn)

	_build_stamp_popover()


func _build_stamp_popover() -> void:
	_stamp_popover = PanelContainer.new()
	_stamp_popover.name = "StampAmountPopover"
	_stamp_popover.visible = false
	_stamp_popover.z_index = 45
	_stamp_popover.position = Vector2(690, 720)
	_stamp_popover.custom_minimum_size = Vector2(540, 0)
	_stamp_popover.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.BRASS_PRIMARY, 3, 20, 16))
	_dossier_overlay.add_child(_stamp_popover)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_stamp_popover.add_child(vbox)

	_popover_title = Label.new()
	_popover_title.text = "核定金額"
	ThemeScript.apply_label_style(_popover_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	vbox.add_child(_popover_title)

	var slider_row := HBoxContainer.new()
	slider_row.add_theme_constant_override("separation", 12)
	vbox.add_child(slider_row)

	_popover_slider = HSlider.new()
	_popover_slider.min_value = 0.0
	_popover_slider.max_value = 40.0
	_popover_slider.step = 1.0
	_popover_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_slider_style(_popover_slider, ThemeScript.STAMP_REDUCE)
	_popover_slider.value_changed.connect(func(v: float) -> void:
		_popover_val_lbl.text = "%.0f 億" % v
	)
	slider_row.add_child(_popover_slider)

	_popover_val_lbl = Label.new()
	_popover_val_lbl.text = "0 億"
	_popover_val_lbl.custom_minimum_size = Vector2(72, 0)
	_popover_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_popover_val_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	slider_row.add_child(_popover_val_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)

	_popover_preset_btn = Button.new()
	_popover_preset_btn.text = "依實證核減"
	ThemeScript.apply_button_style(_popover_preset_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.STAMP_REDUCE, ThemeScript.STAMP_REDUCE, ThemeScript.FONT_META, 1, 12, 6)
	_popover_preset_btn.pressed.connect(_on_popover_preset_pressed)
	btn_row.add_child(_popover_preset_btn)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.add_child(sp)

	var cancel_btn := Button.new()
	cancel_btn.text = "取消"
	ThemeScript.apply_button_style(cancel_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	cancel_btn.pressed.connect(func() -> void: _stamp_popover.visible = false)
	btn_row.add_child(cancel_btn)

	var confirm_btn := Button.new()
	confirm_btn.name = "ConfirmStampAmountBtn"
	confirm_btn.text = "落章確認"
	ThemeScript.apply_button_style(confirm_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 2, 16, 6)
	confirm_btn.pressed.connect(_on_popover_confirm_pressed)
	btn_row.add_child(confirm_btn)


func _build_archive_cabinet_overlay() -> void:
	_archive_overlay = ColorRect.new()
	_archive_overlay.name = "ArchiveCabinetOverlay"
	_archive_overlay.color = ThemeScript.OVERLAY_SCRIM
	_archive_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_archive_overlay.visible = false
	_focus_layer.add_child(_archive_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_archive_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		28,
		24
	)
	frame[0].custom_minimum_size = Vector2(980, 560)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	frame[1].add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	var title := Label.new()
	title.text = "部會卷宗櫃"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_ON_DARK)
	top_row.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "關閉"
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	close_btn.pressed.connect(close_focus)
	top_row.add_child(close_btn)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(body)

	var drawer_col := VBoxContainer.new()
	drawer_col.custom_minimum_size = Vector2(220, 0)
	drawer_col.add_theme_constant_override("separation", 10)
	body.add_child(drawer_col)

	var depts: Array[Array] = [
		["IND", "IND 工業部"],
		["BER", "BER 柏林市政"],
		["WAR", "WAR 國防軍務"],
		["FIN", "FIN 財政總署"],
	]
	for d in depts:
		var code: String = str(d[0])
		var lbl: String = str(d[1])
		var d_btn := Button.new()
		d_btn.name = "ArchiveDrawerBtn_" + code
		d_btn.text = lbl
		d_btn.custom_minimum_size = Vector2(0, 56)
		ThemeScript.apply_button_style(d_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_LIGHT, ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 12, 8)
		d_btn.pressed.connect(func() -> void:
			_archive_selected_dept = code
			_refresh_archive_drawer()
		)
		drawer_col.add_child(d_btn)
		_archive_dept_btns[code] = d_btn

	var list_panel := PanelContainer.new()
	list_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.CARBON_LIGHT, ThemeScript.INK_SECONDARY, 2, 18, 16))
	body.add_child(list_panel)

	_archive_list_box = VBoxContainer.new()
	_archive_list_box.add_theme_constant_override("separation", 12)
	list_panel.add_child(_archive_list_box)
	_refresh_archive_drawer()


func _build_phone_overlay() -> void:
	_phone_overlay = ColorRect.new()
	_phone_overlay.name = "PhoneOverlay"
	_phone_overlay.color = ThemeScript.OVERLAY_SCRIM
	_phone_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_overlay.visible = false
	_focus_layer.add_child(_phone_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		28,
		24
	)
	frame[0].custom_minimum_size = Vector2(1140, 620)
	center.add_child(frame[0])

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(root_vbox)

	var top_row := HBoxContainer.new()
	root_vbox.add_child(top_row)

	var header := Label.new()
	header.text = "直通分機"
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(header, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	top_row.add_child(header)

	var hangup_btn := Button.new()
	hangup_btn.name = "HangupPhoneBtn"
	hangup_btn.text = "掛斷"
	ThemeScript.apply_button_style(hangup_btn, ThemeScript.STAMP_REJECT, ThemeScript.STAMP_REJECT.lightened(0.1), ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 18, 6)
	hangup_btn.pressed.connect(close_focus)
	top_row.add_child(hangup_btn)

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 24)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(split)

	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(250, 0)
	left_col.add_theme_constant_override("separation", 10)
	split.add_child(left_col)

	_phone_portrait = PropsScript.PortraitSilhouette.new("PORTRAIT-01", "berg")
	_phone_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left_col.add_child(_phone_portrait)

	_dialogue_speaker_lbl = Label.new()
	_dialogue_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_dialogue_speaker_lbl, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	left_col.add_child(_dialogue_speaker_lbl)

	_dialogue_role_lbl = Label.new()
	_dialogue_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_dialogue_role_lbl, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	left_col.add_child(_dialogue_role_lbl)

	var ext_row := HBoxContainer.new()
	ext_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ext_row.add_theme_constant_override("separation", 8)
	left_col.add_child(ext_row)

	for ext_id in ["101", "102", "103"]:
		var e_btn := Button.new()
		e_btn.name = "ExtBtn_" + ext_id
		e_btn.text = ext_id
		e_btn.custom_minimum_size = Vector2(68, 40)
		ThemeScript.apply_button_style(e_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_MONO, 1, 8, 6)
		e_btn.pressed.connect(func() -> void:
			_phone_selected_ext = ext_id
			_refresh_phone_view()
		)
		ext_row.add_child(e_btn)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 12)
	split.add_child(right_col)

	var transcript_panel := PanelContainer.new()
	transcript_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 20, 16))
	right_col.add_child(transcript_panel)

	_dialogue_history_box = VBoxContainer.new()
	_dialogue_history_box.add_theme_constant_override("separation", 12)
	transcript_panel.add_child(_dialogue_history_box)

	_dialogue_choices_box = VBoxContainer.new()
	_dialogue_choices_box.add_theme_constant_override("separation", 8)
	right_col.add_child(_dialogue_choices_box)

	_refresh_phone_view()


func _build_map_zoom_overlay() -> void:
	_map_overlay = ColorRect.new()
	_map_overlay.name = "MapZoomOverlay"
	_map_overlay.color = ThemeScript.OVERLAY_SCRIM
	_map_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_overlay.visible = false
	_focus_layer.add_child(_map_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_overlay.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	center.add_child(vbox)

	var zoomed_map := PropsScript.EuropeMapProp.new(true)
	vbox.add_child(zoomed_map)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var close_btn := Button.new()
	close_btn.text = "收起地圖"
	close_btn.custom_minimum_size = Vector2(180, 46)
	ThemeScript.apply_button_style(close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 16, 8)
	close_btn.pressed.connect(close_focus)
	btn_row.add_child(close_btn)


func _build_end_of_day_overlay() -> void:
	_end_of_day_overlay = ColorRect.new()
	_end_of_day_overlay.name = "EndOfDayOverlay"
	_end_of_day_overlay.color = ThemeScript.OVERLAY_SCRIM
	_end_of_day_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_of_day_overlay.visible = false
	_focus_layer.add_child(_end_of_day_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_of_day_overlay.add_child(center)

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		ThemeScript.PAPER_LEDGER,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		8,
		34,
		26
	)
	frame[0].custom_minimum_size = Vector2(680, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "晚間收工與封帳"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	var stop_btn := Button.new()
	stop_btn.name = "StopAt1800Btn"
	stop_btn.text = "準時封帳"
	stop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stop_btn.custom_minimum_size = Vector2(0, 54)
	ThemeScript.apply_button_style(stop_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 14, 10)
	stop_btn.pressed.connect(_on_stop_1800_pressed)
	btn_row.add_child(stop_btn)

	var ot_btn := Button.new()
	ot_btn.name = "OvertimeBtn"
	ot_btn.text = "繼續加班"
	ot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ot_btn.custom_minimum_size = Vector2(0, 54)
	ThemeScript.apply_button_style(ot_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.STAMP_REJECT, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 14, 10)
	ot_btn.pressed.connect(_on_overtime_pressed)
	btn_row.add_child(ot_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "返回"
	ThemeScript.apply_button_style(cancel_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	cancel_btn.pressed.connect(close_focus)
	vbox.add_child(cancel_btn)


func _on_prop_clicked(prop_id: String) -> void:
	var st = session.get_state()
	match prop_id:
		"paper":
			_show_focus_view(_morning_paper_overlay)
		"map":
			_show_focus_view(_map_overlay)
		"archive":
			if st.phase != SimConst.PHASE_DESK_REVIEW:
				_show_toast("尚未進入案頭審批")
				return
			open_archive_cabinet()
		"inbox":
			if st.phase == SimConst.PHASE_MORNING_PAPER:
				_show_focus_view(_morning_paper_overlay)
				return
			if st.phase == SimConst.PHASE_BUDGET_ALLOC:
				_show_focus_view(_budget_overlay)
				return
			if st.phase == SimConst.PHASE_MORNING_FILING:
				_show_focus_view(_filing_overlay)
				return
			open_dossier_review()
		"outbox":
			open_dossier_review()
		"phone":
			if st.phase != SimConst.PHASE_DESK_REVIEW:
				_show_toast("請先完成晨間指令")
				return
			open_phone_dialogue()
		"deputy":
			_on_deputy_door_clicked()
		"ledger", "clock":
			open_ledger_or_end_of_day()
		"save":
			open_save_load()


func open_dossier_review() -> void:
	_show_focus_view(_dossier_overlay)
	var first_pending: String = ""
	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
		if str(ds.get("status", "PENDING")) != "STAMPED" and first_pending.is_empty():
			first_pending = doc_id
	if not first_pending.is_empty() and not _open_cards.has(first_pending):
		open_desk_document(first_pending)
	_update_stamp_dock_visibility()


func open_desk_document(doc_id: String) -> void:
	if not _dossier_overlay.visible:
		_show_focus_view(_dossier_overlay)
	if _open_cards.has(doc_id):
		var existing: PaperCardScript = _open_cards[doc_id]
		existing.visible = true
		existing.move_to_front()
		_select_doc(doc_id)
		_update_stamp_dock_visibility()
		return
	var doc_data: Dictionary = session.get_doc_data(doc_id)
	if doc_data.is_empty():
		return
	session.read_document(doc_id)
	var card := PaperCardScript.new()
	card.setup_desk_document(doc_data)
	var slot_idx: int = _open_cards.size()
	card.position = Vector2(96.0 + float(slot_idx % 2) * 580.0, 28.0 + float(slot_idx % 3) * 24.0)
	card.doc_selected.connect(_select_doc)
	card.field_clicked.connect(_on_card_field_clicked)
	card.moved.connect(func(_id: String) -> void: _red_pencil_overlay.sync_links())
	card.collapse_requested.connect(collapse_paper_card)
	_review_desk_area.add_child(card)
	_open_cards[doc_id] = card

	var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
	if bool(ds.get("evidence_found", false)):
		card.show_evidence_summary(str(ds.get("evidence_summary", "")))
	if str(ds.get("status", "PENDING")) == "STAMPED":
		card.show_stamp_imprint(str(ds.get("stamp_type", "")), float(ds.get("allocated_b", 0.0)), float(ds.get("reduced_b", 0.0)))
	card.set_red_pencil_mode(_red_pencil_active)
	_select_doc(doc_id)
	_update_stamp_dock_visibility()


func open_archive_cabinet() -> void:
	_refresh_archive_drawer()
	_show_focus_view(_archive_overlay)


func open_phone_dialogue() -> void:
	_refresh_phone_view()
	_show_focus_view(_phone_overlay)


func open_save_load() -> void:
	_save_load_overlay.refresh_slots()
	_show_focus_view(_save_load_overlay)


func open_ledger_or_end_of_day() -> void:
	var st = session.get_state()
	if st.phase == SimConst.PHASE_LEDGER_SETTLEMENT:
		_ledger_overlay.refresh_from_session(session)
		_show_focus_view(_ledger_overlay)
		return
	if st.phase == SimConst.PHASE_DESK_REVIEW and st.overtime_used:
		var fin_ot: Dictionary = session.finish_overtime_to_settlement()
		if bool(fin_ot.get("ok", false)):
			_ledger_overlay.reset_inputs()
			_ledger_overlay.refresh_from_session(session)
			_show_focus_view(_ledger_overlay)
			_sync_all_visuals()
		return
	if st.phase == SimConst.PHASE_DESK_REVIEW:
		_show_focus_view(_end_of_day_overlay)
		return
	if st.phase == SimConst.PHASE_BERLIN_NIGHT:
		_berlin_night_overlay.show_night_choices(session)
		_show_focus_view(_berlin_night_overlay)
		return
	if st.phase == SimConst.PHASE_QUARTER_COMPLETE:
		_berlin_night_overlay.show_quarter_receipt(session)
		_show_focus_view(_berlin_night_overlay)
		return
	_show_toast("請先完成晨間指令")


func _show_focus_view(target: CanvasItem) -> void:
	for child in _focus_layer.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = (child == target)
	_focus_layer.visible = true
	_focus_open = true
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	target.modulate.a = 0.0
	_focus_tween = create_tween()
	_focus_tween.set_trans(Tween.TRANS_CUBIC)
	_focus_tween.set_ease(Tween.EASE_OUT)
	_focus_tween.tween_property(target, "modulate:a", 1.0, ThemeScript.VIEW_TRANS_DURATION)


func close_focus() -> void:
	_stamp_popover.visible = false
	_set_red_pencil_mode(false)
	for child in _focus_layer.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = false
	_focus_layer.visible = false
	_focus_open = false
	_sync_all_visuals()


func collapse_paper_card(doc_id: String) -> void:
	if _red_pencil_overlay != null:
		_red_pencil_overlay.remove_links_for_doc(doc_id)
	if _open_cards.has(doc_id):
		var card: PaperCardScript = _open_cards[doc_id]
		_open_cards.erase(doc_id)
		if is_instance_valid(card):
			card.visible = false
			card.queue_free()
	if _selected_doc_id == doc_id:
		_selected_doc_id = ""
		for rem_id in _open_cards.keys():
			var rem_card: PaperCardScript = _open_cards[rem_id]
			if not rem_card.is_archive:
				_select_doc(str(rem_id))
				break
	if _red_first_doc == doc_id:
		_red_first_doc = ""
		_red_first_field = ""
	_update_stamp_dock_visibility()


func _has_open_desk_doc() -> bool:
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card) and card.visible and not card.is_archive:
			return true
	return false


func _update_stamp_dock_visibility() -> void:
	var should_show: bool = _dossier_overlay.visible and _has_open_desk_doc()
	if should_show == _dock_visible and _stamp_dock.visible == should_show:
		return
	_dock_visible = should_show
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	if should_show:
		_stamp_dock.visible = true
		_stamp_dock.position.y = 1090.0
		_dock_tween = create_tween()
		_dock_tween.set_trans(Tween.TRANS_QUART)
		_dock_tween.set_ease(Tween.EASE_OUT)
		_dock_tween.tween_property(_stamp_dock, "position:y", 942.0, ThemeScript.DOCK_SLIDE_DURATION)
	else:
		_stamp_popover.visible = false
		_stamp_dock.visible = false
		_stamp_dock.position.y = 1090.0


func _select_doc(doc_id: String) -> void:
	_selected_doc_id = doc_id
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.set_selected(str(id) == doc_id)


func _toggle_red_pencil_mode() -> void:
	_set_red_pencil_mode(not _red_pencil_active)


func _set_red_pencil_mode(active: bool) -> void:
	_red_pencil_active = active
	_red_first_doc = ""
	_red_first_field = ""
	if _red_pencil_btn != null:
		_red_pencil_btn.set_active_mode(active)
	if _red_pencil_overlay != null:
		_red_pencil_overlay.clear_pending()
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.set_red_pencil_mode(active)


func _on_card_field_clicked(doc_id: String, field_key: String, global_rect: Rect2) -> void:
	if not _red_pencil_active:
		return
	var card: PaperCardScript = _open_cards.get(doc_id, null)
	if card == null:
		return
	if _red_first_doc.is_empty():
		_red_first_doc = doc_id
		_red_first_field = field_key
		_red_pencil_overlay.set_pending_card_field(card, field_key)
		return
	if _red_first_doc == doc_id and _red_first_field == field_key:
		_red_first_doc = ""
		_red_first_field = ""
		_red_pencil_overlay.clear_pending()
		return

	var first_card: PaperCardScript = _open_cards.get(_red_first_doc, null)
	var desk_id: String = _red_first_doc
	var desk_field: String = _red_first_field
	var ref_id: String = doc_id
	var ref_field: String = field_key
	var desk_card: PaperCardScript = first_card
	var ref_card: PaperCardScript = card
	if first_card != null and first_card.is_archive and not card.is_archive:
		desk_id = doc_id
		desk_field = field_key
		desk_card = card
		ref_id = _red_first_doc
		ref_field = _red_first_field
		ref_card = first_card

	var res: Dictionary = session.red_pencil_compare(desk_id, desk_field, ref_id, ref_field)
	_red_first_doc = ""
	_red_first_field = ""
	_red_pencil_overlay.clear_pending()
	if not bool(res.get("ok", false)):
		_show_toast("目前無法執行紅筆核對")
		return
	if bool(res.get("found_flaw", false)):
		var summary: String = str(res.get("summary", ""))
		if desk_card != null and ref_card != null:
			_red_pencil_overlay.add_bound_evidence_link(desk_card, desk_field, ref_card, ref_field)
		if desk_card != null:
			desk_card.show_evidence_summary(summary)
		_show_toast("已標記紅筆實證")
	else:
		_red_pencil_overlay.show_miss_marker(global_rect.get_center())
		_show_toast("未發現單價矛盾")
	_sync_all_visuals()


func _on_stamp_tool_pressed(stamp_type: String) -> void:
	if _selected_doc_id.is_empty() or not _open_cards.has(_selected_doc_id):
		_show_toast("請先點選一份公文")
		return
	var selected_card: PaperCardScript = _open_cards[_selected_doc_id]
	if selected_card.is_archive:
		_show_toast("舊檔無法落章")
		return
	var ds: Dictionary = session.get_state().document_states.get(_selected_doc_id, {})
	if str(ds.get("status", "PENDING")) == "STAMPED":
		_show_toast("此案已批覆")
		return

	if stamp_type == SimConst.STAMP_REDUCE or stamp_type == SimConst.STAMP_GREY_PEN:
		_open_stamp_popover(_selected_doc_id, stamp_type)
		return
	_execute_stamp(_selected_doc_id, stamp_type, {})


func _open_stamp_popover(doc_id: String, stamp_type: String) -> void:
	_pending_stamp_type = stamp_type
	var doc_data: Dictionary = session.get_doc_data(doc_id)
	var req_b: float = float(doc_data.get("requested_amount_b", 0.0))
	var ds: Dictionary = session.get_state().document_states.get(doc_id, {})
	_popover_slider.min_value = 0.0
	_popover_slider.max_value = max(1.0, req_b)
	_popover_slider.step = 1.0
	if stamp_type == SimConst.STAMP_REDUCE:
		_popover_title.text = "核減金額"
		var default_red: float = float(doc_data.get("overcharge_total_b", 0.0)) if bool(ds.get("evidence_found", false)) else 0.0
		_popover_slider.value = default_red
		_popover_preset_btn.text = "依實證核減"
		ThemeScript.apply_slider_style(_popover_slider, ThemeScript.STAMP_REDUCE)
	else:
		_popover_title.text = "灰筆改列實撥額"
		_popover_slider.value = req_b
		_popover_preset_btn.text = "維持全額"
		ThemeScript.apply_slider_style(_popover_slider, ThemeScript.PEN_GREY_INK)
	_popover_val_lbl.text = "%.0f 億" % _popover_slider.value
	_stamp_popover.visible = true


func _on_popover_preset_pressed() -> void:
	var doc_data: Dictionary = session.get_doc_data(_selected_doc_id)
	if _pending_stamp_type == SimConst.STAMP_REDUCE:
		_popover_slider.value = float(doc_data.get("overcharge_total_b", 0.0))
	else:
		_popover_slider.value = float(doc_data.get("requested_amount_b", 0.0))
	_popover_val_lbl.text = "%.0f 億" % _popover_slider.value


func _on_popover_confirm_pressed() -> void:
	_stamp_popover.visible = false
	var payload: Dictionary = {}
	if _pending_stamp_type == SimConst.STAMP_REDUCE:
		payload["reduce_amount_b"] = _popover_slider.value
	else:
		payload["allocated_b"] = _popover_slider.value
	_execute_stamp(_selected_doc_id, _pending_stamp_type, payload)


func _execute_stamp(doc_id: String, stamp_type: String, payload: Dictionary) -> void:
	var res: Dictionary = session.apply_stamp(doc_id, stamp_type, payload)
	if not bool(res.get("ok", false)):
		_show_toast("無法落章")
		return
	if _open_cards.has(doc_id):
		var card: PaperCardScript = _open_cards[doc_id]
		card.show_stamp_imprint(stamp_type, float(res.get("allocated_b", 0.0)), float(res.get("reduced_b", 0.0)))
	if _red_pencil_overlay != null:
		_red_pencil_overlay.remove_links_for_doc(doc_id)
	_show_toast("已落章送入出件木盤")
	_sync_all_visuals()


func _refresh_archive_drawer() -> void:
	for child in _archive_list_box.get_children():
		child.queue_free()
	for code in _archive_dept_btns.keys():
		var btn: Button = _archive_dept_btns[code]
		var active: bool = (str(code) == _archive_selected_dept)
		ThemeScript.apply_button_style(
			btn,
			ThemeScript.BRASS_PRIMARY if active else ThemeScript.BG_WALNUT_DARK,
			ThemeScript.BRASS_HOVER if active else ThemeScript.BG_WALNUT_LIGHT,
			ThemeScript.BRASS_HOVER if active else ThemeScript.BRASS_SHADOW,
			ThemeScript.INK_PRIMARY if active else ThemeScript.INK_ON_DARK,
			ThemeScript.FONT_BODY_MIN,
			2,
			12,
			8
		)

	var found_any: bool = false
	for arch in session.get_quarter_data().get("archive_docs", []):
		if str(arch.get("department_id", "IND")) != _archive_selected_dept:
			continue
		found_any = true
		var arch_id: String = str(arch.get("doc_id", ""))
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, 1, 16, 12))
		_archive_list_box.add_child(row)
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		row.add_child(hbox)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(col)
		var doc_id_lbl := Label.new()
		doc_id_lbl.text = arch_id
		ThemeScript.apply_label_style(doc_id_lbl, ThemeScript.FONT_MONO, ThemeScript.INK_SECONDARY)
		col.add_child(doc_id_lbl)
		var doc_name_lbl := Label.new()
		doc_name_lbl.text = str(arch.get("title", ""))
		doc_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_label_style(doc_name_lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
		col.add_child(doc_name_lbl)
		var pull_btn := Button.new()
		pull_btn.name = "PullArchiveBtn_" + arch_id
		pull_btn.text = "抽出基準表"
		pull_btn.custom_minimum_size = Vector2(140, 44)
		ThemeScript.apply_button_style(pull_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 2, 12, 6)
		pull_btn.pressed.connect(func() -> void: _on_pull_archive_pressed(arch_id))
		hbox.add_child(pull_btn)

	if not found_any:
		var empty_lbl := Label.new()
		empty_lbl.text = "本季無抽調紀錄"
		ThemeScript.apply_label_style(empty_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
		_archive_list_box.add_child(empty_lbl)


func _on_pull_archive_pressed(arch_id: String) -> void:
	if _open_cards.has(arch_id):
		_show_focus_view(_dossier_overlay)
		var existing: PaperCardScript = _open_cards[arch_id]
		existing.visible = true
		existing.move_to_front()
		_select_doc(arch_id)
		_update_stamp_dock_visibility()
		return
	var res: Dictionary = session.pull_archive_doc(arch_id)
	if not bool(res.get("ok", false)):
		_show_toast("目前無法抽出舊檔")
		return
	var arch_data: Dictionary = res.get("archive_doc", {})
	var card := PaperCardScript.new()
	card.setup_archive_document(arch_data)
	card.position = Vector2(1180, 48)
	card.doc_selected.connect(_select_doc)
	card.field_clicked.connect(_on_card_field_clicked)
	card.moved.connect(func(_id: String) -> void: _red_pencil_overlay.sync_links())
	card.collapse_requested.connect(collapse_paper_card)
	_review_desk_area.add_child(card)
	_open_cards[arch_id] = card
	card.set_red_pencil_mode(_red_pencil_active)
	_show_focus_view(_dossier_overlay)
	_select_doc(arch_id)
	_update_stamp_dock_visibility()
	_sync_all_visuals()


func _refresh_phone_view() -> void:
	var extensions: Dictionary = session.get_quarter_data().get("phone_extensions", {})
	if not extensions.has(_phone_selected_ext):
		_phone_selected_ext = "101"
	var ext_data: Dictionary = extensions[_phone_selected_ext]
	var art_id: String = str(ext_data.get("portrait_art_id", "PORTRAIT-01"))
	var variant: String = "berg"
	if _phone_selected_ext == "102":
		variant = "martin"
	elif _phone_selected_ext == "103":
		variant = "dietrich"
	_phone_portrait.set_portrait(art_id, variant)
	var speaker_name: String = str(ext_data.get("speaker_name", ""))
	_dialogue_speaker_lbl.text = speaker_name
	_dialogue_role_lbl.text = str(ext_data.get("role_title", ""))

	for child in _dialogue_history_box.get_children():
		child.queue_free()
	for child in _dialogue_choices_box.get_children():
		child.queue_free()

	var opening: String = str(ext_data.get("opening", ""))
	_append_dialogue_line(speaker_name, opening, ThemeScript.INK_PRIMARY)

	var st = session.get_state()
	var call_key: String = "%d_%s_%s" % [st.quarter_index, st.phase, _phone_selected_ext]
	if st.phone_call_log.has(call_key):
		var log_entry: Dictionary = st.phone_call_log[call_key]
		var chosen_id: String = str(log_entry.get("choice_id", ""))
		var chosen_text: String = ""
		for c in ext_data.get("choices", []):
			if str(c.get("choice_id", "")) == chosen_id:
				chosen_text = str(c.get("label", ""))
				break
		if not chosen_text.is_empty():
			_append_dialogue_line("我", chosen_text, ThemeScript.STAMP_REDUCE)
		var resp: String = str(log_entry.get("response", ""))
		var follow: String = str(log_entry.get("reply_followup", ""))
		if not resp.is_empty():
			_append_dialogue_line(speaker_name, resp, ThemeScript.INK_PRIMARY)
		if not follow.is_empty():
			_append_dialogue_line(speaker_name, follow, ThemeScript.INK_SECONDARY)
		return

	for c in ext_data.get("choices", []):
		var cid: String = str(c.get("choice_id", ""))
		var clbl: String = str(c.get("label", ""))
		var dialogue_choice_btn := Button.new()
		dialogue_choice_btn.name = "PhoneChoiceBtn_" + cid
		dialogue_choice_btn.text = clbl
		dialogue_choice_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		dialogue_choice_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeScript.apply_button_style(dialogue_choice_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 14, 10, ThemeScript.BRASS_PRIMARY)
		dialogue_choice_btn.pressed.connect(func() -> void: _on_phone_choice_pressed(_phone_selected_ext, cid))
		_dialogue_choices_box.add_child(dialogue_choice_btn)


func _append_dialogue_line(speaker: String, body: String, col: Color) -> void:
	if body.is_empty():
		return
	var dialogue_lbl := Label.new()
	dialogue_lbl.text = "%s：%s" % [speaker, body]
	dialogue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(dialogue_lbl, ThemeScript.FONT_BODY, col)
	_dialogue_history_box.add_child(dialogue_lbl)


func _on_phone_choice_pressed(ext_id: String, choice_id: String) -> void:
	var res: Dictionary = session.call_phone(ext_id, choice_id)
	if not bool(res.get("ok", false)):
		_show_toast("本階段已通話")
		return
	_refresh_phone_view()
	_sync_all_visuals()


func _on_deputy_door_clicked() -> void:
	var st = session.get_state()
	if st.phase != SimConst.PHASE_DESK_REVIEW:
		_show_toast("馬丁尚未上班")
		return
	var target_doc: String = _selected_doc_id
	if target_doc.is_empty() or target_doc.begins_with("RFM-1937"):
		target_doc = "RFM-1938-IND-004"
	var res: Dictionary = session.dispatch_deputy_audit(target_doc)
	if bool(res.get("ok", false)):
		_show_toast("已派馬丁外出協查")
		_sync_all_visuals()


func _on_morning_paper_closed() -> void:
	if session.get_state().phase == SimConst.PHASE_MORNING_PAPER:
		session.complete_morning_paper()
		_show_focus_view(_budget_overlay)
		_sync_all_visuals()
	else:
		close_focus()


func _update_budget_readout() -> void:
	var total: float = 0.0
	for key in _budget_sliders.keys():
		var sl: HSlider = _budget_sliders[key]
		total += sl.value
		(_budget_val_labels[key] as Label).text = "%.0f%%" % sl.value
	if _budget_hint_lbl != null:
		_budget_hint_lbl.text = "合計比重 %.0f%%" % total


func _on_budget_submitted() -> void:
	var ratios: Dictionary = {}
	for key in _budget_sliders.keys():
		ratios[key] = (_budget_sliders[key] as HSlider).value
	var res: Dictionary = session.submit_budget_allocation(ratios)
	if bool(res.get("ok", false)):
		_show_focus_view(_filing_overlay)
		_sync_all_visuals()
	else:
		_show_toast("分配比例無效")


func _on_filing_completed() -> void:
	var res: Dictionary = session.complete_morning_filing()
	if bool(res.get("ok", false)):
		close_focus()
		_show_toast("公文已送入收件木盤")
	_sync_all_visuals()


func _on_stop_1800_pressed() -> void:
	var res: Dictionary = session.stop_at_1800()
	if bool(res.get("ok", false)):
		_ledger_overlay.reset_inputs()
		_ledger_overlay.refresh_from_session(session)
		_show_focus_view(_ledger_overlay)
		_sync_all_visuals()


func _on_overtime_pressed() -> void:
	var res: Dictionary = session.continue_overtime()
	if bool(res.get("ok", false)):
		close_focus()
		_show_toast("已留守加班")
		_sync_all_visuals()


func _on_apply_poison_requested(issue_debt_b: float, defer_amount_b: float, req_civil_tons: float) -> void:
	var res: Dictionary = session.apply_settlement_poison(issue_debt_b, defer_amount_b, req_civil_tons)
	if not bool(res.get("ok", false)):
		_show_toast("調節額度超出上限")
		return
	_ledger_overlay.reset_inputs()
	_ledger_overlay.refresh_from_session(session)
	_show_toast("已寫入帝國總務帳簿")
	_sync_all_visuals()


func _on_finalize_ledger_requested() -> void:
	var res: Dictionary = session.finalize_ledger_settlement()
	if not bool(res.get("ok", false)):
		_show_toast("明帳尚有赤字")
		return
	if session.get_state().phase == SimConst.PHASE_BERLIN_NIGHT:
		_berlin_night_overlay.show_night_choices(session)
		_show_focus_view(_berlin_night_overlay)
	else:
		_berlin_night_overlay.show_quarter_receipt(session)
		_show_focus_view(_berlin_night_overlay)
	_sync_all_visuals()


func _on_night_choice_selected(choice_id: String) -> void:
	var res: Dictionary = session.choose_berlin_night(choice_id)
	if bool(res.get("ok", false)):
		_berlin_night_overlay.show_night_story(session, res.get("choice", {}))
		_sync_all_visuals()


func _on_restart_quarter() -> void:
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.queue_free()
	_open_cards.clear()
	_selected_doc_id = ""
	_red_pencil_overlay.clear_evidence_links()
	session = SessionScript.new()
	close_focus()
	_sync_all_visuals()


func _on_save_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.save_slot(slot_id, session.save_state_dict())
	if bool(res.get("ok", false)):
		_save_load_overlay.refresh_slots()
		_show_toast("已歸檔至檔案槽 %d" % slot_id)
	else:
		_show_toast("存檔失敗")


func _on_load_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.load_slot(slot_id)
	if not bool(res.get("ok", false)):
		_show_toast("讀取失敗")
		return
	for id in _open_cards.keys():
		var card: PaperCardScript = _open_cards[id]
		if is_instance_valid(card):
			card.queue_free()
	_open_cards.clear()
	_selected_doc_id = ""
	_red_pencil_overlay.clear_evidence_links()
	session.load_state_dict(res.get("state", {}))
	close_focus()
	_sync_all_visuals()
	_show_toast("已讀取檔案槽 %d" % slot_id)


func _on_delete_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.delete_slot(slot_id)
	if bool(res.get("ok", false)):
		_save_load_overlay.refresh_slots()
		_show_toast("已清除檔案槽 %d" % slot_id)


func _sync_all_visuals() -> void:
	var st = session.get_state()
	var mins: int = st.clock_minutes
	var clock_str: String = session.get_clock_label()
	if _backdrop != null:
		_backdrop.set_clock_minutes(mins)
	if _clock_prop != null:
		_clock_prop.set_clock_minutes(mins, clock_str)

	var pending_ids: Array[String] = []
	var stamped_ids: Array[String] = []
	for doc_entry in session.get_quarter_data().get("desk_documents", []):
		var doc_id: String = str(doc_entry.get("doc_id", ""))
		var ds: Dictionary = st.document_states.get(doc_id, {})
		if str(ds.get("status", "PENDING")) == "STAMPED":
			stamped_ids.append(doc_id)
		else:
			pending_ids.append(doc_id)
	if _pending_tray_prop != null:
		_pending_tray_prop.set_documents(pending_ids)
		_pending_tray_prop.set_highlight_cue(st.phase == SimConst.PHASE_DESK_REVIEW and not pending_ids.is_empty())
	if _stamped_tray_prop != null:
		_stamped_tray_prop.set_documents(stamped_ids)
	if _paper_prop != null:
		_paper_prop.set_highlight_cue(st.phase == SimConst.PHASE_MORNING_PAPER)
	if _ledger_prop != null:
		_ledger_prop.set_highlight_cue(st.phase == SimConst.PHASE_LEDGER_SETTLEMENT or (st.phase == SimConst.PHASE_DESK_REVIEW and pending_ids.is_empty()))
	if _archive_prop != null:
		_archive_prop.set_highlight_cue(false)


func _show_toast(msg: String) -> void:
	if _toast_panel == null or _toast_lbl == null:
		return
	_toast_lbl.text = msg
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_trans(Tween.TRANS_CUBIC)
	_toast_tween.set_ease(Tween.EASE_OUT)
	_toast_tween.tween_interval(1.8)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.45)
	_toast_tween.tween_callback(func() -> void: _toast_panel.visible = false)


func _parse_capture_arg() -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-stage35="):
			return arg.substr("--capture-stage35=".length())
		if arg.begins_with("--capture-stage2="):
			return arg.substr("--capture-stage2=".length())
	return ""


func _wait_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw


func _save_shot(dir_path: String, file_name: String) -> void:
	await _wait_frames(3)
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(dir_path.path_join(file_name))


func _snap_focus_opaque(target: CanvasItem) -> void:
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	target.modulate.a = 1.0


func _run_visual_capture(target_dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(target_dir)
	session.complete_morning_paper()
	session.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	session.complete_morning_filing()
	close_focus()
	_sync_all_visuals()
	await _save_shot(target_dir, "01_office_panorama.png")

	_show_focus_view(_morning_paper_overlay)
	_snap_focus_opaque(_morning_paper_overlay)
	await _save_shot(target_dir, "02_morning_paper.png")

	open_desk_document("RFM-1938-IND-004")
	_on_pull_archive_pressed("RFM-1937-IND-001")
	_snap_focus_opaque(_dossier_overlay)
	if _dock_tween != null and _dock_tween.is_valid():
		_dock_tween.kill()
	_stamp_dock.visible = true
	_stamp_dock.position.y = 942.0
	_dock_visible = true
	var ind_card: PaperCardScript = _open_cards.get("RFM-1938-IND-004", null)
	var arch_card: PaperCardScript = _open_cards.get("RFM-1937-IND-001", null)
	if ind_card != null and arch_card != null:
		ind_card.position = Vector2(90, 42)
		arch_card.position = Vector2(1180, 62)
		await _wait_frames(3)
		var cmp_res: Dictionary = session.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
		if bool(cmp_res.get("found_flaw", false)):
			ind_card.show_evidence_summary(str(cmp_res.get("summary", "")))
			await _wait_frames(2)
			_red_pencil_overlay.add_bound_evidence_link(ind_card, "cracking_pipe_unit_price", arch_card, "cracking_pipe_unit_price")
	_sync_all_visuals()
	await _save_shot(target_dir, "03_dossier_review_stamps.png")

	open_archive_cabinet()
	_snap_focus_opaque(_archive_overlay)
	await _save_shot(target_dir, "04_archive_cabinet.png")

	_phone_selected_ext = "103"
	session.call_phone("103", "CONFIRM_AUDIT_STANDARD")
	open_phone_dialogue()
	_snap_focus_opaque(_phone_overlay)
	_sync_all_visuals()
	await _save_shot(target_dir, "05_phone_dialogue.png")

	session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	_ledger_overlay.reset_inputs()
	_ledger_overlay.refresh_from_session(session)
	_show_focus_view(_ledger_overlay)
	_snap_focus_opaque(_ledger_overlay)
	_sync_all_visuals()
	await _save_shot(target_dir, "06_ledger_settlement.png")

	session.apply_settlement_poison(18.0, 0.0, 0.0)
	session.finalize_ledger_settlement()
	_berlin_night_overlay.show_night_choices(session)
	_show_focus_view(_berlin_night_overlay)
	_snap_focus_opaque(_berlin_night_overlay)
	_berlin_night_overlay.snap_opaque()
	_sync_all_visuals()
	await _save_shot(target_dir, "07_berlin_night.png")

	get_tree().quit(0)
