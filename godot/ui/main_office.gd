extends Control

const SimConst = preload("res://data/sim_constants.gd")
const SessionScript = preload("res://sim/game_session.gd")
const ThemeScript = preload("res://ui/office_theme.gd")
const AssetLoaderScript = preload("res://ui/asset_loader.gd")
const PaperCardScript = preload("res://ui/paper_card.gd")
const RedPencilScript = preload("res://ui/red_pencil_overlay.gd")
const ScratchpadScript = preload("res://ui/scratchpad_note.gd")
const SaveManagerScript = preload("res://sim/save_manager.gd")
const LedgerViewScript = preload("res://ui/ledger_settlement_view.gd")
const BerlinNightViewScript = preload("res://ui/berlin_night_view.gd")
const SaveLoadPanelScript = preload("res://ui/save_load_panel.gd")

var session: SessionScript
var _world_host: Control
var _head_up_view: Control
var _desk_view: Control
var _desk_surface_area: Control
var _red_pencil_overlay: RedPencilScript
var _overlay_layer: Control

var _in_desk_view: bool = true
var _view_tween: Tween
var _selected_doc_id: String = ""
var _red_pencil_mode: bool = false
var _pending_compare: Dictionary = {}
var _paper_cards: Dictionary = {}
var _archive_pulled: bool = false
var _reduce_panel_open: bool = false

var _clock_wall_label: Label
var _clock_desk_label: Label
var _window_sky_rect: ColorRect
var _wall_note_label: Label
var _desk_active_doc_label: Label
var _call_memo_label: Label
var _red_pencil_btn: Button
var _stamp_tray_active_label: Label
var _reduce_panel: PanelContainer
var _reduce_input: LineEdit
var _reduce_apply_evidence_btn: Button
var _stamp_buttons: Dictionary = {}
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween

var _morning_paper_overlay: Control
var _budget_alloc_overlay: Control
var _morning_filing_overlay: Control
var _phone_overlay: Control
var _map_zoom_overlay: Control
var _end_of_day_overlay: Control
var _ledger_view: LedgerViewScript
var _berlin_night_view: BerlinNightViewScript
var _save_load_panel: SaveLoadPanelScript

var _alloc_spins: Dictionary = {}
var _alloc_sum_label: Label
var _phone_ext_list_box: VBoxContainer
var _phone_detail_title: Label
var _phone_detail_role: Label
var _phone_detail_body: Label
var _phone_choices_box: VBoxContainer
var _selected_ext_id: String = "101"
var _end_day_status_label: Label


func _ready() -> void:
	theme = ThemeScript.build_base_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	session = SessionScript.new()
	_build_world_host()
	_build_head_up_view()
	_build_desk_view()
	_build_overlays()
	_build_toast()
	_set_view_instant(true)
	_sync_all_ui()
	_show_initial_phase_overlay()
	_check_capture_arg()


func _build_world_host() -> void:
	_world_host = Control.new()
	_world_host.name = "WorldHost"
	_world_host.position = Vector2.ZERO
	_world_host.size = Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.WORLD_HEIGHT)
	add_child(_world_host)


func _build_head_up_view() -> void:
	_head_up_view = Control.new()
	_head_up_view.name = "HeadUpView"
	_head_up_view.position = Vector2.ZERO
	_head_up_view.size = Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.VIEWPORT_HEIGHT)
	_world_host.add_child(_head_up_view)

	var wall_bg := AssetLoaderScript.create_art_slot(
		"ART-02",
		Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.VIEWPORT_HEIGHT),
		"",
		"",
		ThemeScript.BG_WALL_PANEL,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.INK_ON_DARK,
		true
	)
	_head_up_view.add_child(wall_bg)

	var header_panel := PanelContainer.new()
	header_panel.position = Vector2(32, 20)
	header_panel.size = Vector2(1856, 52)
	header_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 2, 18, 8))
	_head_up_view.add_child(header_panel)

	var header_row := HBoxContainer.new()
	header_panel.add_child(header_row)
	var period_title := Label.new()
	period_title.text = str(session.get_quarter_data().get("period_title", ""))
	period_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(period_title, ThemeScript.FONT_BODY, ThemeScript.INK_ON_DARK)
	header_row.add_child(period_title)
	var view_tag := Label.new()
	view_tag.text = "帝國財政部總主計長室　抬頭視角"
	ThemeScript.apply_label_style(view_tag, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER)
	header_row.add_child(view_tag)

	var save_wall_btn := Button.new()
	save_wall_btn.name = "WallSaveLoadBtn"
	save_wall_btn.text = "卷宗存讀檔"
	ThemeScript.apply_button_style(save_wall_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_SHADOW, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 14, 4)
	save_wall_btn.pressed.connect(_on_open_save_load)
	header_row.add_child(save_wall_btn)

	var window_frame := PanelContainer.new()
	window_frame.name = "WindowProp"
	window_frame.position = Vector2(48, 96)
	window_frame.size = Vector2(340, 620)
	window_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 3, 12, 12))
	_head_up_view.add_child(window_frame)

	var window_vbox := VBoxContainer.new()
	window_vbox.add_theme_constant_override("separation", 10)
	window_frame.add_child(window_vbox)

	var win_title := Label.new()
	win_title.text = "柏林高窗"
	win_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(win_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK)
	window_vbox.add_child(win_title)

	_window_sky_rect = ColorRect.new()
	_window_sky_rect.name = "WindowSkyRect"
	_window_sky_rect.color = ThemeScript.SKY_MORNING
	_window_sky_rect.custom_minimum_size = Vector2(0, 460)
	window_vbox.add_child(_window_sky_rect)

	var win_btn := Button.new()
	win_btn.text = "望向窗外"
	ThemeScript.apply_button_style(win_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 1, 10, 8)
	win_btn.pressed.connect(_on_window_clicked)
	window_vbox.add_child(win_btn)

	var map_frame := PanelContainer.new()
	map_frame.name = "EuropeMapProp"
	map_frame.position = Vector2(420, 96)
	map_frame.size = Vector2(680, 460)
	map_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.BRASS_SHADOW, 3, 12, 12))
	_head_up_view.add_child(map_frame)

	var map_vbox := VBoxContainer.new()
	map_vbox.add_theme_constant_override("separation", 8)
	map_frame.add_child(map_vbox)

	var map_art := AssetLoaderScript.create_art_slot(
		"ART-04",
		Vector2(656, 368),
		"1938 歐洲戰略與鐵路幹線圖",
		"早春　邊境鐵路與重工走廊正常運行",
		ThemeScript.PAPER_LEDGER,
		ThemeScript.INK_SECONDARY,
		ThemeScript.PAPER_BORDER,
		ThemeScript.INK_PRIMARY
	)
	map_vbox.add_child(map_art)

	var map_btn := Button.new()
	map_btn.text = "放大檢視 Q1 戰略地圖註記"
	ThemeScript.apply_button_style(map_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 1, 12, 6)
	map_btn.pressed.connect(_on_open_map_zoom)
	map_vbox.add_child(map_btn)

	var notice_frame := PanelContainer.new()
	notice_frame.name = "NoticeBoardProp"
	notice_frame.position = Vector2(1132, 96)
	notice_frame.size = Vector2(360, 460)
	notice_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_SHADOW, 3, 14, 14))
	_head_up_view.add_child(notice_frame)

	var notice_vbox := VBoxContainer.new()
	notice_vbox.add_theme_constant_override("separation", 12)
	notice_frame.add_child(notice_vbox)

	var notice_title := Label.new()
	notice_title.text = "總署內部通告欄"
	notice_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(notice_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK)
	notice_vbox.add_child(notice_title)

	var slip_1 := PanelContainer.new()
	slip_1.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 12, 10))
	var slip_1_lbl := Label.new()
	slip_1_lbl.text = "帝國銀行通告：梅福券一百二十億封頂展期，本季起新發債改列特別承兌國庫券。"
	slip_1_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(slip_1_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	slip_1.add_child(slip_1_lbl)
	notice_vbox.add_child(slip_1)

	var slip_2 := PanelContainer.new()
	slip_2.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.PAPER_BORDER, 1, 12, 10))
	var slip_2_lbl := Label.new()
	slip_2_lbl.text = "總主計長室提醒：標準審批窗口為十一時三十分至十八時整。"
	slip_2_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(slip_2_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	slip_2.add_child(slip_2_lbl)
	notice_vbox.add_child(slip_2)

	var clock_frame := PanelContainer.new()
	clock_frame.name = "WallClockProp"
	clock_frame.position = Vector2(1524, 96)
	clock_frame.size = Vector2(348, 224)
	clock_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 3, 14, 12))
	_head_up_view.add_child(clock_frame)

	var clock_vbox := VBoxContainer.new()
	clock_vbox.add_theme_constant_override("separation", 6)
	clock_frame.add_child(clock_vbox)

	var clock_title := Label.new()
	clock_title.text = "黃銅機械掛鐘"
	clock_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(clock_title, ThemeScript.FONT_BODY_MIN, ThemeScript.BRASS_HOVER)
	clock_vbox.add_child(clock_title)

	_clock_wall_label = Label.new()
	_clock_wall_label.name = "WallClockLabel"
	_clock_wall_label.text = "09:00"
	_clock_wall_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_clock_wall_label, 48, ThemeScript.INK_ON_DARK)
	clock_vbox.add_child(_clock_wall_label)

	var clock_hint := Label.new()
	clock_hint.text = "審批窗口　11:30 至 18:00"
	clock_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(clock_hint, ThemeScript.FONT_META, ThemeScript.PAPER_BORDER)
	clock_vbox.add_child(clock_hint)

	var bell_wall_btn := Button.new()
	bell_wall_btn.text = "檢視下班停筆抉擇"
	ThemeScript.apply_button_style(bell_wall_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_SHADOW, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 10, 6)
	bell_wall_btn.pressed.connect(_on_open_end_of_day)
	clock_vbox.add_child(bell_wall_btn)

	var cab_frame := PanelContainer.new()
	cab_frame.name = "ArchiveCabinetProp"
	cab_frame.position = Vector2(1524, 344)
	cab_frame.size = Vector2(348, 560)
	cab_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.INK_MUTED, 3, 14, 14))
	_head_up_view.add_child(cab_frame)

	var cab_vbox := VBoxContainer.new()
	cab_vbox.add_theme_constant_override("separation", 12)
	cab_frame.add_child(cab_vbox)

	var cab_title := Label.new()
	cab_title.text = "歷史卷宗櫃"
	cab_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(cab_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK)
	cab_vbox.add_child(cab_title)

	var cab_sub := Label.new()
	cab_sub.text = "有副手索引籤每次 15 分"
	cab_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(cab_sub, ThemeScript.FONT_META, ThemeScript.PAPER_BORDER)
	cab_vbox.add_child(cab_sub)

	var ind_btn := Button.new()
	ind_btn.name = "PullArchiveIndBtn"
	ind_btn.text = "IND 抽屜　抽出 1937 基準合約"
	ind_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ind_btn.custom_minimum_size = Vector2(0, 96)
	ThemeScript.apply_button_style(ind_btn, ThemeScript.CARBON_LIGHT, ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY_MIN, 2, 12, 10)
	ind_btn.pressed.connect(_on_pull_archive_ind)
	cab_vbox.add_child(ind_btn)

	for dept_label in ["RAL 抽屜　帝國鐵路局（暫無舊檔）", "WAR 抽屜　陸軍軍需署（暫無舊檔）", "BER 抽屜　內政與大柏林（暫無舊檔）"]:
		var d_btn := Button.new()
		d_btn.text = dept_label
		d_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_btn.custom_minimum_size = Vector2(0, 86)
		ThemeScript.apply_button_style(d_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_DARK, ThemeScript.INK_MUTED, ThemeScript.PAPER_BORDER, ThemeScript.FONT_META, 1, 12, 8)
		d_btn.pressed.connect(_on_empty_drawer_clicked.bind(dept_label))
		cab_vbox.add_child(d_btn)

	var deputy_frame := PanelContainer.new()
	deputy_frame.name = "DeputyDoorProp"
	deputy_frame.position = Vector2(420, 584)
	deputy_frame.size = Vector2(1072, 200)
	deputy_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_SHADOW, 3, 18, 14))
	_head_up_view.add_child(deputy_frame)

	var dep_row := HBoxContainer.new()
	dep_row.add_theme_constant_override("separation", 20)
	deputy_frame.add_child(dep_row)

	var dep_text_box := VBoxContainer.new()
	dep_text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dep_text_box.add_theme_constant_override("separation", 8)
	dep_row.add_child(dep_text_box)

	var dep_title := Label.new()
	dep_title.text = "門廊聯絡位　首席副手 馬丁・克勞澤（分機 102）"
	ThemeScript.apply_label_style(dep_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK)
	dep_text_box.add_child(dep_title)

	var dep_desc := Label.new()
	dep_desc.text = "可指派馬丁針對當前選取公文執行跨部會協查，每次耗時 40 分。十六時三十分後派查將影響其下班安排。"
	dep_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(dep_desc, ThemeScript.FONT_BODY_MIN, ThemeScript.PAPER_BORDER)
	dep_text_box.add_child(dep_desc)

	var dep_btn := Button.new()
	dep_btn.name = "DispatchDeputyWallBtn"
	dep_btn.text = "派馬丁協查\n（40 分）"
	dep_btn.custom_minimum_size = Vector2(220, 100)
	ThemeScript.apply_button_style(dep_btn, ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_HOVER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_BODY, 2, 16, 10)
	dep_btn.pressed.connect(_on_dispatch_deputy)
	dep_row.add_child(dep_btn)

	var wall_note_frame := PanelContainer.new()
	wall_note_frame.position = Vector2(48, 812)
	wall_note_frame.size = Vector2(1444, 92)
	wall_note_frame.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 2, 18, 12))
	_head_up_view.add_child(wall_note_frame)

	_wall_note_label = Label.new()
	_wall_note_label.text = "早春晨光斜照過護牆板。低頭審批前，可先檢視地圖、通告或翻閱卷宗櫃舊檔。"
	_wall_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_wall_note_label, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	wall_note_frame.add_child(_wall_note_label)

	var to_desk_bar := Button.new()
	to_desk_bar.name = "ToDeskGuideBar"
	to_desk_bar.position = Vector2(0, ThemeScript.VIEWPORT_HEIGHT - ThemeScript.GUIDE_BAR_HEIGHT - 8)
	to_desk_bar.size = Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.GUIDE_BAR_HEIGHT + 8)
	to_desk_bar.text = "▼　低頭回到辦公桌　按 S 或空白鍵切換"
	ThemeScript.apply_button_style(to_desk_bar, ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_HOVER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 16, 6)
	to_desk_bar.pressed.connect(_switch_to_desk)
	_head_up_view.add_child(to_desk_bar)


func _build_desk_view() -> void:
	_desk_view = Control.new()
	_desk_view.name = "DeskView"
	_desk_view.position = Vector2(0, ThemeScript.VIEWPORT_HEIGHT)
	_desk_view.size = Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.VIEWPORT_HEIGHT)
	_world_host.add_child(_desk_view)

	var desk_bg := AssetLoaderScript.create_art_slot(
		"ART-01",
		Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.VIEWPORT_HEIGHT),
		"",
		"",
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_ON_DARK,
		true
	)
	_desk_view.add_child(desk_bg)

	var to_wall_bar := Button.new()
	to_wall_bar.name = "ToHeadUpGuideBar"
	to_wall_bar.position = Vector2(0, 0)
	to_wall_bar.size = Vector2(ThemeScript.VIEWPORT_WIDTH, ThemeScript.GUIDE_BAR_HEIGHT + 8)
	to_wall_bar.text = "▲　抬頭查看牆面地圖、掛鐘與卷宗櫃　按 W 或空白鍵切換"
	ThemeScript.apply_button_style(to_wall_bar, ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_HOVER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 16, 6)
	to_wall_bar.pressed.connect(_switch_to_head_up)
	_desk_view.add_child(to_wall_bar)

	var left_col := VBoxContainer.new()
	left_col.name = "LeftPropsColumn"
	left_col.position = Vector2(32, 56)
	left_col.size = Vector2(288, 860)
	left_col.add_theme_constant_override("separation", 14)
	_desk_view.add_child(left_col)

	var paper_prop := PanelContainer.new()
	paper_prop.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NEWSPAPER, ThemeScript.PAPER_BORDER, 2, 12, 10))
	var paper_vbox := VBoxContainer.new()
	paper_vbox.add_theme_constant_override("separation", 6)
	paper_prop.add_child(paper_vbox)
	var paper_lbl := Label.new()
	paper_lbl.text = "《柏林晨報》折疊本"
	ThemeScript.apply_label_style(paper_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	paper_vbox.add_child(paper_lbl)
	var paper_btn := Button.new()
	paper_btn.name = "ReopenMorningPaperBtn"
	paper_btn.text = "展開重讀（0 分）"
	ThemeScript.apply_button_style(paper_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 10, 6)
	paper_btn.pressed.connect(_on_reopen_morning_paper)
	paper_vbox.add_child(paper_btn)
	left_col.add_child(paper_prop)

	var phone_prop := PanelContainer.new()
	phone_prop.name = "PhoneProp"
	phone_prop.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 2, 10, 10))
	var phone_vbox := VBoxContainer.new()
	phone_vbox.add_theme_constant_override("separation", 8)
	phone_prop.add_child(phone_vbox)
	var phone_art := AssetLoaderScript.create_art_slot(
		"ART-05",
		Vector2(264, 178),
		"黑膠木轉盤電話",
		"分機 101　102　103",
		ThemeScript.BG_WALNUT_DARK,
		ThemeScript.BRASS_PRIMARY,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_ON_DARK
	)
	phone_vbox.add_child(phone_art)
	var phone_btn := Button.new()
	phone_btn.name = "OpenPhoneBtn"
	phone_btn.text = "撥打電話與聯絡卡（30 分）"
	ThemeScript.apply_button_style(phone_btn, ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_HOVER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 10, 8)
	phone_btn.pressed.connect(_on_open_phone)
	phone_vbox.add_child(phone_btn)
	left_col.add_child(phone_prop)

	var memo_prop := PanelContainer.new()
	memo_prop.size_flags_vertical = Control.SIZE_EXPAND_FILL
	memo_prop.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, 1, 12, 10))
	var memo_vbox := VBoxContainer.new()
	memo_vbox.add_theme_constant_override("separation", 6)
	memo_prop.add_child(memo_vbox)
	var memo_title := Label.new()
	memo_title.text = "通話備忘便籤"
	ThemeScript.apply_label_style(memo_title, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	memo_vbox.add_child(memo_title)
	_call_memo_label = Label.new()
	_call_memo_label.text = "本季尚未通話。"
	_call_memo_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_call_memo_label, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	memo_vbox.add_child(_call_memo_label)
	left_col.add_child(memo_prop)

	var desk_clock_box := PanelContainer.new()
	desk_clock_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 2, 12, 10))
	var dc_vbox := VBoxContainer.new()
	dc_vbox.add_theme_constant_override("separation", 4)
	desk_clock_box.add_child(dc_vbox)
	_clock_desk_label = Label.new()
	_clock_desk_label.name = "DeskClockLabel"
	_clock_desk_label.text = "懷錶　09:00"
	_clock_desk_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(_clock_desk_label, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_ON_DARK)
	dc_vbox.add_child(_clock_desk_label)
	_desk_active_doc_label = Label.new()
	_desk_active_doc_label.text = "待審公文　準備中"
	_desk_active_doc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desk_active_doc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_desk_active_doc_label, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER)
	dc_vbox.add_child(_desk_active_doc_label)
	left_col.add_child(desk_clock_box)

	var blotter_bg := PanelContainer.new()
	blotter_bg.position = Vector2(340, 56)
	blotter_bg.size = Vector2(1220, 860)
	blotter_bg.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_DESK_BLOTTER, ThemeScript.BRASS_SHADOW, 3, 0, 0))
	_desk_view.add_child(blotter_bg)

	_desk_surface_area = Control.new()
	_desk_surface_area.name = "DeskSurfaceArea"
	_desk_surface_area.position = Vector2(340, 56)
	_desk_surface_area.size = Vector2(1220, 860)
	_desk_surface_area.clip_contents = true
	_desk_view.add_child(_desk_surface_area)

	_build_desk_documents()

	_red_pencil_overlay = RedPencilScript.new()
	_red_pencil_overlay.name = "RedPencilOverlay"
	_desk_surface_area.add_child(_red_pencil_overlay)

	var right_col := VBoxContainer.new()
	right_col.name = "RightPropsColumn"
	right_col.position = Vector2(1580, 56)
	right_col.size = Vector2(308, 860)
	right_col.add_theme_constant_override("separation", 14)
	_desk_view.add_child(right_col)

	var tool_box := PanelContainer.new()
	tool_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 2, 12, 10))
	var tool_vbox := VBoxContainer.new()
	tool_vbox.add_theme_constant_override("separation", 8)
	tool_box.add_child(tool_vbox)
	var tool_title := Label.new()
	tool_title.text = "案頭稽查工具"
	ThemeScript.apply_label_style(tool_title, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_ON_DARK)
	tool_vbox.add_child(tool_title)
	_red_pencil_btn = Button.new()
	_red_pencil_btn.name = "RedPencilToggleBtn"
	_red_pencil_btn.text = "啟用紅鉛筆比對（30 分）"
	ThemeScript.apply_button_style(_red_pencil_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_PENCIL_LINE, ThemeScript.FONT_META, 2, 10, 8, ThemeScript.RED_PENCIL_LINE)
	_red_pencil_btn.pressed.connect(_on_toggle_red_pencil)
	tool_vbox.add_child(_red_pencil_btn)
	var tool_hint := Label.new()
	tool_hint.text = "紅鉛筆比對無論有無矛盾皆扣 30 分。"
	tool_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(tool_hint, ThemeScript.FONT_META, ThemeScript.PAPER_BORDER)
	tool_vbox.add_child(tool_hint)
	right_col.add_child(tool_box)

	var scratchpad := ScratchpadScript.new()
	right_col.add_child(scratchpad)

	var quick_box := PanelContainer.new()
	quick_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_SHADOW, 2, 12, 10))
	var quick_vbox := VBoxContainer.new()
	quick_vbox.add_theme_constant_override("separation", 8)
	quick_box.add_child(quick_vbox)
	var quick_title := Label.new()
	quick_title.text = "卷宗與副手"
	ThemeScript.apply_label_style(quick_title, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_ON_DARK)
	quick_vbox.add_child(quick_title)
	var pull_btn := Button.new()
	pull_btn.name = "DeskPullArchiveBtn"
	pull_btn.text = "抽 1937 基準合約（15 分）"
	ThemeScript.apply_button_style(pull_btn, ThemeScript.CARBON_LIGHT, ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 10, 7)
	pull_btn.pressed.connect(_on_pull_archive_ind)
	quick_vbox.add_child(pull_btn)
	var dep_desk_btn := Button.new()
	dep_desk_btn.name = "DeskDeputyBtn"
	dep_desk_btn.text = "派馬丁跨部會協查（40 分）"
	ThemeScript.apply_button_style(dep_desk_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 10, 7)
	dep_desk_btn.pressed.connect(_on_dispatch_deputy)
	quick_vbox.add_child(dep_desk_btn)
	right_col.add_child(quick_box)

	var bell_box := PanelContainer.new()
	bell_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bell_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 2, 12, 10))
	var bell_vbox := VBoxContainer.new()
	bell_vbox.add_theme_constant_override("separation", 8)
	bell_box.add_child(bell_vbox)
	var bell_title := Label.new()
	bell_title.text = "十八時下班鈴"
	ThemeScript.apply_label_style(bell_title, ThemeScript.FONT_BODY_MIN, ThemeScript.BRASS_HOVER)
	bell_vbox.add_child(bell_title)
	var bell_desc := Label.new()
	bell_desc.text = "隨時可檢視停筆結帳或留守加班抉擇。"
	bell_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(bell_desc, ThemeScript.FONT_META, ThemeScript.PAPER_BORDER)
	bell_vbox.add_child(bell_desc)
	var bell_btn := Button.new()
	bell_btn.name = "DeskBellBtn"
	bell_btn.text = "敲響下班鈴・停筆抉擇"
	ThemeScript.apply_button_style(bell_btn, ThemeScript.BRASS_PRIMARY, ThemeScript.BRASS_HOVER, ThemeScript.BRASS_SHADOW, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 2, 10, 10)
	bell_btn.pressed.connect(_on_open_end_of_day)
	bell_vbox.add_child(bell_btn)
	var save_desk_btn := Button.new()
	save_desk_btn.name = "DeskSaveLoadBtn"
	save_desk_btn.text = "卷宗存讀檔"
	ThemeScript.apply_button_style(save_desk_btn, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_SHADOW, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 10, 8)
	save_desk_btn.pressed.connect(_on_open_save_load)
	bell_vbox.add_child(save_desk_btn)
	right_col.add_child(bell_box)

	_build_stamp_tray()


func _build_desk_documents() -> void:
	var docs: Array = session.get_quarter_data().get("desk_documents", [])
	var offsets: Array[Vector2] = [Vector2(36, 36), Vector2(636, 36)]
	for i in range(docs.size()):
		var doc_data: Dictionary = docs[i]
		var card := PaperCardScript.new()
		card.setup_desk_document(doc_data)
		card.position = offsets[i] if i < offsets.size() else Vector2(80 + i * 60, 80)
		card.doc_selected.connect(_on_doc_selected)
		card.field_clicked.connect(_on_paper_field_clicked)
		_desk_surface_area.add_child(card)
		_paper_cards[card.doc_id] = card
	if docs.size() > 0:
		_selected_doc_id = str(docs[0].get("doc_id", ""))
		_update_selected_card_frames()


func _build_stamp_tray() -> void:
	var tray := PanelContainer.new()
	tray.name = "StampTray"
	tray.position = Vector2(32, 934)
	tray.size = Vector2(1856, 118)
	tray.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 2, 16, 10))
	_desk_view.add_child(tray)

	var main_row := HBoxContainer.new()
	main_row.add_theme_constant_override("separation", 14)
	tray.add_child(main_row)

	var tray_info := VBoxContainer.new()
	tray_info.custom_minimum_size = Vector2(280, 0)
	tray_info.alignment = BoxContainer.ALIGNMENT_CENTER
	tray_info.add_theme_constant_override("separation", 4)
	main_row.add_child(tray_info)

	var tray_art := AssetLoaderScript.create_art_slot(
		"ART-06",
		Vector2(260, 38),
		"4＋1 印章托盤",
		"",
		ThemeScript.BG_WALNUT_MID,
		ThemeScript.BRASS_SHADOW,
		ThemeScript.INK_MUTED,
		ThemeScript.INK_ON_DARK
	)
	tray_info.add_child(tray_art)

	_stamp_tray_active_label = Label.new()
	_stamp_tray_active_label.text = "選定公文　無"
	ThemeScript.apply_label_style(_stamp_tray_active_label, ThemeScript.FONT_META, ThemeScript.BRASS_HOVER)
	tray_info.add_child(_stamp_tray_active_label)

	var stamps_spec: Array[Dictionary] = [
		{"id": SimConst.STAMP_APPROVE, "word": "GENEHMIGT", "zh": "核准", "color": ThemeScript.STAMP_APPROVE, "cost": "60 分"},
		{"id": SimConst.STAMP_REDUCE, "word": "GEKÜRZT", "zh": "核減", "color": ThemeScript.STAMP_REDUCE, "cost": "60 分"},
		{"id": SimConst.STAMP_REJECT, "word": "ABGELEHNT", "zh": "駁回", "color": ThemeScript.STAMP_REJECT, "cost": "60 分"},
		{"id": SimConst.STAMP_PROSECUTE, "word": "PRÜFUNG", "zh": "移送查辦", "color": ThemeScript.STAMP_PROSECUTE, "cost": "60 分"},
		{"id": SimConst.STAMP_GREY_PEN, "word": "灰色鋼筆", "zh": "改列緩辦", "color": ThemeScript.PEN_GREY_INK, "cost": "115 分"},
	]

	for spec in stamps_spec:
		var sid: String = str(spec["id"])
		var color: Color = spec["color"]
		var btn := Button.new()
		btn.name = "StampBtn_" + sid
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 86)
		btn.text = "%s\n%s　%s" % [str(spec["word"]), str(spec["zh"]), str(spec["cost"])]
		ThemeScript.apply_button_style(btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, color, color, ThemeScript.FONT_STAMP, 3, 12, 6, color.lightened(0.2))
		btn.pressed.connect(_on_stamp_pressed.bind(sid))
		main_row.add_child(btn)
		_stamp_buttons[sid] = btn

	_reduce_panel = PanelContainer.new()
	_reduce_panel.name = "ReduceAmountPanel"
	_reduce_panel.visible = false
	_reduce_panel.position = Vector2(560, 816)
	_reduce_panel.size = Vector2(540, 108)
	_reduce_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.STAMP_REDUCE, 3, 14, 10))
	_desk_view.add_child(_reduce_panel)

	var r_vbox := VBoxContainer.new()
	r_vbox.add_theme_constant_override("separation", 6)
	_reduce_panel.add_child(r_vbox)
	var r_title := Label.new()
	r_title.text = "核減金額設定（單位　億馬克）"
	ThemeScript.apply_label_style(r_title, ThemeScript.FONT_META, ThemeScript.STAMP_REDUCE)
	r_vbox.add_child(r_title)
	var r_row := HBoxContainer.new()
	r_row.add_theme_constant_override("separation", 8)
	r_vbox.add_child(r_row)
	_reduce_input = LineEdit.new()
	_reduce_input.name = "ReduceInput"
	_reduce_input.text = "0"
	_reduce_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_row.add_child(_reduce_input)
	_reduce_apply_evidence_btn = Button.new()
	_reduce_apply_evidence_btn.text = "帶入實證 6 億"
	_reduce_apply_evidence_btn.visible = false
	ThemeScript.apply_button_style(_reduce_apply_evidence_btn, ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.PAPER_LEDGER, ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_PENCIL_LINE, ThemeScript.FONT_META, 1, 10, 4)
	_reduce_apply_evidence_btn.pressed.connect(_on_fill_evidence_reduce)
	r_row.add_child(_reduce_apply_evidence_btn)
	var confirm_reduce_btn := Button.new()
	confirm_reduce_btn.name = "ConfirmReduceBtn"
	confirm_reduce_btn.text = "確認落章"
	ThemeScript.apply_button_style(confirm_reduce_btn, ThemeScript.STAMP_REDUCE, ThemeScript.STAMP_REDUCE.lightened(0.1), ThemeScript.STAMP_REDUCE, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 1, 12, 4)
	confirm_reduce_btn.pressed.connect(_on_confirm_reduce_stamp)
	r_row.add_child(confirm_reduce_btn)
	var cancel_reduce_btn := Button.new()
	cancel_reduce_btn.text = "取消"
	ThemeScript.apply_button_style(cancel_reduce_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, ThemeScript.INK_SECONDARY, ThemeScript.FONT_META, 1, 10, 4)
	cancel_reduce_btn.pressed.connect(func() -> void: _reduce_panel.visible = false; _reduce_panel_open = false)
	r_row.add_child(cancel_reduce_btn)


func _build_overlays() -> void:
	_overlay_layer = Control.new()
	_overlay_layer.name = "OverlayLayer"
	_overlay_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_layer)

	_build_morning_paper_overlay()
	_build_budget_alloc_overlay()
	_build_morning_filing_overlay()
	_build_phone_overlay()
	_build_map_zoom_overlay()
	_build_end_of_day_overlay()
	_build_ledger_settlement_view()
	_build_berlin_night_view()
	_build_save_load_panel()


func _make_scrim_overlay(node_name: String) -> Array:
	var root := ColorRect.new()
	root.name = node_name
	root.color = ThemeScript.OVERLAY_SCRIM
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	_overlay_layer.add_child(root)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	return [root, center]


func _build_morning_paper_overlay() -> void:
	var pair: Array = _make_scrim_overlay("MorningPaperOverlay")
	_morning_paper_overlay = pair[0]
	var center: CenterContainer = pair[1]

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_PRIMARY, ThemeScript.PAPER_BORDER, 6, 36, 28)
	frame[0].custom_minimum_size = Vector2(1060, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var masthead := Label.new()
	masthead.text = "《柏林晨報》　1938 年早春號"
	masthead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(masthead, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(masthead)

	var paper_data: Dictionary = session.get_quarter_data().get("morning_paper", {})
	var headline := Label.new()
	headline.text = str(paper_data.get("headline", ""))
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(headline, ThemeScript.FONT_HEADLINE, ThemeScript.INK_PRIMARY)
	vbox.add_child(headline)

	var rule := ColorRect.new()
	rule.color = ThemeScript.INK_PRIMARY
	rule.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(rule)

	var illus_center := CenterContainer.new()
	vbox.add_child(illus_center)
	var illus := AssetLoaderScript.create_art_slot(
		"ART-03",
		Vector2(640, 360),
		"炭筆水洗紀實插畫框",
		"早春柏林工業擴產紀實",
		ThemeScript.PAPER_NEWSPAPER,
		ThemeScript.INK_SECONDARY,
		ThemeScript.PAPER_BORDER,
		ThemeScript.INK_PRIMARY
	)
	illus_center.add_child(illus)

	var cold_brief := Label.new()
	cold_brief.text = str(paper_data.get("cold_brief", ""))
	cold_brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(cold_brief, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(cold_brief)

	var btn_row := CenterContainer.new()
	vbox.add_child(btn_row)
	var fold_btn := Button.new()
	fold_btn.name = "FoldMorningPaperBtn"
	fold_btn.text = "折好放回桌角"
	fold_btn.custom_minimum_size = Vector2(280, 52)
	ThemeScript.apply_button_style(fold_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 24, 10)
	fold_btn.pressed.connect(_on_fold_morning_paper)
	btn_row.add_child(fold_btn)


func _build_budget_alloc_overlay() -> void:
	var pair: Array = _make_scrim_overlay("BudgetAllocOverlay")
	_budget_alloc_overlay = pair[0]
	var center: CenterContainer = pair[1]

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(ThemeScript.PAPER_DOC, ThemeScript.INK_PRIMARY, ThemeScript.PAPER_BORDER, 6, 32, 24)
	frame[0].custom_minimum_size = Vector2(760, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "季度總預算切餅令　09:00 至 10:30"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var desc := Label.new()
	desc.text = "請分配四大部門季度占比，合計須為 100。核定後掛鐘將推進 90 分鐘。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(desc, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(desc)

	var depts: Array[Dictionary] = [
		{"key": "WAR", "label": "陸軍軍需署（WAR）", "val": 35},
		{"key": "IND", "label": "工業與能源部（IND）", "val": 30},
		{"key": "CIVIL", "label": "內政民生物資（CIVIL）", "val": 25},
		{"key": "RESERVE", "label": "國庫機動預備（RESERVE）", "val": 10},
	]
	for d in depts:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var lbl := Label.new()
		lbl.text = str(d["label"])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ThemeScript.apply_label_style(lbl, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
		row.add_child(lbl)
		var spin := SpinBox.new()
		spin.min_value = 0
		spin.max_value = 100
		spin.step = 1
		spin.value = int(d["val"])
		spin.custom_minimum_size = Vector2(140, 40)
		spin.value_changed.connect(_on_alloc_spin_changed)
		row.add_child(spin)
		_alloc_spins[str(d["key"])] = spin
		vbox.add_child(row)

	_alloc_sum_label = Label.new()
	_alloc_sum_label.text = "目前合計　100"
	_alloc_sum_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeScript.apply_label_style(_alloc_sum_label, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	vbox.add_child(_alloc_sum_label)

	var submit_btn := Button.new()
	submit_btn.name = "SubmitBudgetAllocBtn"
	submit_btn.text = "簽核切餅令並進入晨間核對（90 分）"
	submit_btn.custom_minimum_size = Vector2(0, 50)
	ThemeScript.apply_button_style(submit_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	submit_btn.pressed.connect(_on_submit_budget_alloc)
	vbox.add_child(submit_btn)


func _build_morning_filing_overlay() -> void:
	var pair: Array = _make_scrim_overlay("MorningFilingOverlay")
	_morning_filing_overlay = pair[0]
	var center: CenterContainer = pair[1]

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(ThemeScript.PAPER_DOC, ThemeScript.INK_PRIMARY, ThemeScript.PAPER_BORDER, 6, 32, 24)
	frame[0].custom_minimum_size = Vector2(680, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "晨間收發與上季歸檔核對　10:30 至 11:30"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var body := Label.new()
	body.text = "收發處已將本季兩份中央統籌公文送至案頭。確認歸檔核對完成後，掛鐘推進至 11:30 並開啟案頭審批窗口。"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(body)

	var ok_btn := Button.new()
	ok_btn.name = "CompleteMorningFilingBtn"
	ok_btn.text = "核對完畢，攤開案頭公文（60 分）"
	ok_btn.custom_minimum_size = Vector2(0, 50)
	ThemeScript.apply_button_style(ok_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY, 2, 16, 10)
	ok_btn.pressed.connect(_on_complete_morning_filing)
	vbox.add_child(ok_btn)


func _build_phone_overlay() -> void:
	var pair: Array = _make_scrim_overlay("PhoneOverlay")
	_phone_overlay = pair[0]
	var center: CenterContainer = pair[1]

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(ThemeScript.PAPER_DOC, ThemeScript.BG_WALNUT_DARK, ThemeScript.PAPER_BORDER, 6, 28, 22)
	frame[0].custom_minimum_size = Vector2(980, 540)
	center.add_child(frame[0])

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(outer_vbox)

	var top_row := HBoxContainer.new()
	outer_vbox.add_child(top_row)
	var title := Label.new()
	title.text = "黑膠木轉盤電話與人事聯絡卡　每次通話 30 分"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	top_row.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "掛斷返回"
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 14, 6)
	close_btn.pressed.connect(func() -> void: _phone_overlay.visible = false)
	top_row.add_child(close_btn)

	var content_row := HBoxContainer.new()
	content_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_row.add_theme_constant_override("separation", 20)
	outer_vbox.add_child(content_row)

	_phone_ext_list_box = VBoxContainer.new()
	_phone_ext_list_box.custom_minimum_size = Vector2(320, 0)
	_phone_ext_list_box.add_theme_constant_override("separation", 10)
	content_row.add_child(_phone_ext_list_box)

	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_BORDER, 1, 18, 16))
	content_row.add_child(detail_panel)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 10)
	detail_panel.add_child(detail_vbox)

	_phone_detail_title = Label.new()
	ThemeScript.apply_label_style(_phone_detail_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
	detail_vbox.add_child(_phone_detail_title)

	_phone_detail_role = Label.new()
	ThemeScript.apply_label_style(_phone_detail_role, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	detail_vbox.add_child(_phone_detail_role)

	var sep := ColorRect.new()
	sep.color = ThemeScript.PAPER_BORDER
	sep.custom_minimum_size = Vector2(0, 1)
	detail_vbox.add_child(sep)

	_phone_detail_body = Label.new()
	_phone_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_phone_detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(_phone_detail_body, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	detail_vbox.add_child(_phone_detail_body)

	_phone_choices_box = VBoxContainer.new()
	_phone_choices_box.add_theme_constant_override("separation", 8)
	detail_vbox.add_child(_phone_choices_box)

	_refresh_phone_overlay()


func _build_map_zoom_overlay() -> void:
	var pair: Array = _make_scrim_overlay("MapZoomOverlay")
	_map_zoom_overlay = pair[0]
	var center: CenterContainer = pair[1]

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(ThemeScript.PAPER_LEDGER, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_SECONDARY, 6, 28, 22)
	frame[0].custom_minimum_size = Vector2(1020, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "1938 歐洲戰略與鐵路幹線圖　第一季註記"
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	var art := AssetLoaderScript.create_art_slot(
		"ART-04",
		Vector2(960, 520),
		"1938 歐洲戰略與鐵路幹線圖",
		"早春　魯爾工業走廊與南部邊境鐵路維持平時運轉",
		ThemeScript.PAPER_LEDGER,
		ThemeScript.INK_SECONDARY,
		ThemeScript.PAPER_BORDER,
		ThemeScript.INK_PRIMARY
	)
	vbox.add_child(art)

	var note := Label.new()
	note.text = "奧地利邊境駐防平穩，全國生鐵與煤炭調運以魯爾區至首都圈為主幹線。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(note, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(note)

	var close_btn := Button.new()
	close_btn.text = "收起地圖"
	ThemeScript.apply_button_style(close_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 18, 8)
	close_btn.pressed.connect(func() -> void: _map_zoom_overlay.visible = false)
	vbox.add_child(close_btn)


func _build_end_of_day_overlay() -> void:
	var pair: Array = _make_scrim_overlay("EndOfDayOverlay")
	_end_of_day_overlay = pair[0]
	var center: CenterContainer = pair[1]

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(ThemeScript.PAPER_DOC, ThemeScript.INK_PRIMARY, ThemeScript.PAPER_BORDER, 6, 32, 24)
	frame[0].custom_minimum_size = Vector2(780, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var title := Label.new()
	title.text = "十八時下班鈴　停筆或留守加班"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	vbox.add_child(title)

	_end_day_status_label = Label.new()
	_end_day_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_end_day_status_label, ThemeScript.FONT_BODY, ThemeScript.INK_PRIMARY)
	vbox.add_child(_end_day_status_label)

	var warn_box := PanelContainer.new()
	warn_box.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.STAMP_REJECT, 2, 14, 10))
	var warn_lbl := Label.new()
	warn_lbl.text = "提醒：選擇留守加班將鎖死本季《柏林之夜》，錯過晚飯並累積家庭疏離。"
	warn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(warn_lbl, ThemeScript.FONT_BODY_MIN, ThemeScript.STAMP_REJECT)
	warn_box.add_child(warn_lbl)
	vbox.add_child(warn_box)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)

	var stop_btn := Button.new()
	stop_btn.name = "StopAt1800Btn"
	stop_btn.text = "準時停筆並進入季末總帳平帳"
	stop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stop_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(stop_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 12, 8)
	stop_btn.pressed.connect(_on_stop_at_1800)
	btn_row.add_child(stop_btn)

	var ot_btn := Button.new()
	ot_btn.name = "ContinueOvertimeBtn"
	ot_btn.text = "留守加班處理未批公文"
	ot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ot_btn.custom_minimum_size = Vector2(0, 52)
	ThemeScript.apply_button_style(ot_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_DOC, ThemeScript.STAMP_REJECT, ThemeScript.STAMP_REJECT, ThemeScript.FONT_BODY_MIN, 2, 12, 8)
	ot_btn.pressed.connect(_on_continue_overtime)
	btn_row.add_child(ot_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "暫時返回案頭"
	ThemeScript.apply_button_style(cancel_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_BORDER, ThemeScript.INK_SECONDARY, ThemeScript.FONT_META, 1, 12, 6)
	cancel_btn.pressed.connect(func() -> void: _end_of_day_overlay.visible = false)
	vbox.add_child(cancel_btn)


func _build_ledger_settlement_view() -> void:
	_ledger_view = LedgerViewScript.new()
	_ledger_view.apply_poison_requested.connect(_on_ledger_apply_poison)
	_ledger_view.finalize_requested.connect(_on_ledger_finalize)
	_ledger_view.close_requested.connect(_on_ledger_close)
	_overlay_layer.add_child(_ledger_view)


func _build_berlin_night_view() -> void:
	_berlin_night_view = BerlinNightViewScript.new()
	_berlin_night_view.night_choice_selected.connect(_on_night_choice_selected)
	_berlin_night_view.open_save_requested.connect(_on_open_save_load)
	_berlin_night_view.restart_requested.connect(_on_restart_q1)
	_overlay_layer.add_child(_berlin_night_view)


func _build_save_load_panel() -> void:
	_save_load_panel = SaveLoadPanelScript.new()
	_save_load_panel.save_slot_requested.connect(_on_save_slot_requested)
	_save_load_panel.load_slot_requested.connect(_on_load_slot_requested)
	_save_load_panel.delete_slot_requested.connect(_on_delete_slot_requested)
	_save_load_panel.close_requested.connect(func() -> void: _save_load_panel.visible = false)
	_overlay_layer.add_child(_save_load_panel)


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.name = "ToastPanel"
	_toast_panel.visible = false
	_toast_panel.position = Vector2(1380, 56)
	_toast_panel.size = Vector2(508, 0)
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 2, 16, 10))
	add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeScript.apply_label_style(_toast_label, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
	_toast_panel.add_child(_toast_label)


func _show_toast(msg: String) -> void:
	_toast_label.text = msg
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_trans(Tween.TRANS_CUBIC)
	_toast_tween.set_ease(Tween.EASE_OUT)
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func() -> void: _toast_panel.visible = false)


func _set_view_instant(desk: bool) -> void:
	if _view_tween != null and _view_tween.is_valid():
		_view_tween.kill()
	_in_desk_view = desk
	_world_host.position.y = -float(ThemeScript.VIEWPORT_HEIGHT) if desk else 0.0


func _switch_to_head_up() -> void:
	_animate_view(false)


func _switch_to_desk() -> void:
	_animate_view(true)


func _animate_view(desk: bool) -> void:
	if _in_desk_view == desk:
		return
	_in_desk_view = desk
	var target_y: float = -float(ThemeScript.VIEWPORT_HEIGHT) if desk else 0.0
	if _view_tween != null and _view_tween.is_valid():
		_view_tween.kill()
	_view_tween = create_tween()
	_view_tween.set_trans(Tween.TRANS_QUART)
	_view_tween.set_ease(Tween.EASE_OUT)
	_view_tween.tween_property(_world_host, "position:y", target_y, ThemeScript.VIEW_TRANS_DURATION)


func _unhandled_input(event: InputEvent) -> void:
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	if focus_owner is LineEdit or focus_owner is TextEdit or focus_owner is SpinBox:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_W or ke.keycode == KEY_UP:
			_switch_to_head_up()
		elif ke.keycode == KEY_S or ke.keycode == KEY_DOWN:
			_switch_to_desk()
		elif ke.keycode == KEY_SPACE:
			_animate_view(not _in_desk_view)


func _show_initial_phase_overlay() -> void:
	var phase: String = session.get_state().phase
	_morning_paper_overlay.visible = (phase == SimConst.PHASE_MORNING_PAPER)
	_budget_alloc_overlay.visible = (phase == SimConst.PHASE_BUDGET_ALLOC)
	_morning_filing_overlay.visible = (phase == SimConst.PHASE_MORNING_FILING)
	_ledger_view.visible = (phase == SimConst.PHASE_LEDGER_SETTLEMENT)
	if phase == SimConst.PHASE_LEDGER_SETTLEMENT:
		_ledger_view.refresh_from_session(session)
	if phase == SimConst.PHASE_BERLIN_NIGHT or phase == SimConst.PHASE_QUARTER_COMPLETE:
		_berlin_night_view.show_with_fade(session, true)
	else:
		_berlin_night_view.visible = false


func _sync_all_ui() -> void:
	var clock_str: String = session.get_clock_label()
	_clock_wall_label.text = clock_str
	_clock_desk_label.text = "懷錶　%s" % clock_str
	_update_window_sky()

	var doc_text: String = _selected_doc_id if not _selected_doc_id.is_empty() else "無"
	_desk_active_doc_label.text = "選定公文　%s" % doc_text
	_stamp_tray_active_label.text = "選定公文　%s" % doc_text

	_refresh_call_memo()
	_refresh_phone_overlay()

	var s := session.get_state()
	if s.phase == SimConst.PHASE_LEDGER_SETTLEMENT:
		_ledger_view.refresh_from_session(session)

	var ds: Dictionary = s.document_states.get(_selected_doc_id, {})
	var has_ev: bool = bool(ds.get("evidence_found", false))
	_reduce_apply_evidence_btn.visible = has_ev and _selected_doc_id == "RFM-1938-IND-004"

	for sid in _stamp_buttons.keys():
		var btn: Button = _stamp_buttons[sid]
		btn.disabled = false


func _update_window_sky() -> void:
	var m: int = session.get_state().clock_minutes
	if m < 150:
		_window_sky_rect.color = ThemeScript.SKY_MORNING
	elif m < 360:
		_window_sky_rect.color = ThemeScript.SKY_NOON
	elif m < 510:
		_window_sky_rect.color = ThemeScript.SKY_AFTERNOON
	else:
		_window_sky_rect.color = ThemeScript.SKY_DUSK


func _check_auto_1800_bell() -> void:
	var s := session.get_state()
	if s.phase == SimConst.PHASE_DESK_REVIEW and s.clock_minutes >= SimConst.WORKDAY_END_MIN and not s.overtime_used:
		_on_open_end_of_day()


func _on_fold_morning_paper() -> void:
	if session.get_state().phase == SimConst.PHASE_MORNING_PAPER:
		session.complete_morning_paper()
		_morning_paper_overlay.visible = false
		_budget_alloc_overlay.visible = true
		_sync_all_ui()
		_show_toast("已折放《柏林晨報》，進入季度切餅令。")
	else:
		_morning_paper_overlay.visible = false


func _on_reopen_morning_paper() -> void:
	_morning_paper_overlay.visible = true


func _on_alloc_spin_changed(_val: float) -> void:
	var total: int = 0
	for key in _alloc_spins.keys():
		total += int((_alloc_spins[key] as SpinBox).value)
	_alloc_sum_label.text = "目前合計　%d" % total


func _on_submit_budget_alloc() -> void:
	var total: float = 0.0
	var ratios: Dictionary = {}
	for key in _alloc_spins.keys():
		var v: float = float((_alloc_spins[key] as SpinBox).value)
		ratios[key] = v
		total += v
	if abs(total - 100.0) > 0.001:
		_show_toast("四部門合計須為 100，請重新調整。")
		return
	var res: Dictionary = session.submit_budget_allocation(ratios)
	if bool(res.get("ok", false)):
		_budget_alloc_overlay.visible = false
		_morning_filing_overlay.visible = true
		_sync_all_ui()
	else:
		_show_toast("目前階段無法送出切餅令。")


func _on_complete_morning_filing() -> void:
	var res: Dictionary = session.complete_morning_filing()
	if bool(res.get("ok", false)):
		_morning_filing_overlay.visible = false
		_sync_all_ui()
		_show_toast("掛鐘抵達 11:30，Q1 兩份待審公文已攤開。")


func _on_window_clicked() -> void:
	var m: int = session.get_state().clock_minutes
	if m < 150:
		_wall_note_label.text = "早春的柏林街景清冷安靜，遠處煙囪升起穩定白煙。"
	elif m < 450:
		_wall_note_label.text = "日光轉亮，廣場上傳來電車鈴聲。財政部院內一切如常。"
	else:
		_wall_note_label.text = "天色漸暗，對街公署點亮黃銅燈罩，將近十八時下班線。"


func _on_open_map_zoom() -> void:
	_map_zoom_overlay.visible = true


func _on_empty_drawer_clicked(label_text: String) -> void:
	_wall_note_label.text = "%s。本季僅 IND 抽屜備有 1937 年度基準合約。" % label_text


func _on_pull_archive_ind() -> void:
	if _archive_pulled:
		if _paper_cards.has("ARCHIVE_IND_1937_BASELINE"):
			var existing: PaperCardScript = _paper_cards["ARCHIVE_IND_1937_BASELINE"]
			existing.move_to_front()
			_switch_to_desk()
			_show_toast("1937 年度基準合約已在案頭。")
		return
	var res: Dictionary = session.pull_archive_doc("ARCHIVE_IND_1937_BASELINE")
	if not bool(res.get("ok", false)):
		_show_toast("須進入案頭審批窗口（11:30）後方可抽檔。")
		return
	_archive_pulled = true
	var arch_data: Dictionary = res.get("archive_doc", {})
	var card := PaperCardScript.new()
	card.setup_archive_document(arch_data)
	card.position = Vector2(360, 320)
	card.doc_selected.connect(_on_doc_selected)
	card.field_clicked.connect(_on_paper_field_clicked)
	_desk_surface_area.add_child(card)
	_desk_surface_area.move_child(_red_pencil_overlay, _desk_surface_area.get_child_count() - 1)
	_paper_cards[card.doc_id] = card
	card.set_red_pencil_mode(_red_pencil_mode)
	_switch_to_desk()
	_sync_all_ui()
	_show_toast("已抽出 IND 1937 基準合約至案頭，耗時 %d 分。" % int(res.get("time_spent_min", 15)))
	_check_auto_1800_bell()


func _on_dispatch_deputy() -> void:
	if _selected_doc_id.is_empty():
		_show_toast("請先在案頭選取欲協查的公文。")
		return
	var res: Dictionary = session.dispatch_deputy_audit(_selected_doc_id)
	if not bool(res.get("ok", false)):
		_show_toast("目前階段無法指派副手協查。")
		return
	var late_note: String = "（已逾 16:30，副手須加班配合）" if bool(res.get("late_dispatch", false)) else ""
	var msg: String = "已派馬丁協查 %s，耗時 %d 分%s。" % [_selected_doc_id, int(res.get("time_spent_min", 40)), late_note]
	_wall_note_label.text = msg
	_sync_all_ui()
	_show_toast(msg)
	_check_auto_1800_bell()


func _on_doc_selected(doc_id: String) -> void:
	if _paper_cards.has(doc_id):
		var card: PaperCardScript = _paper_cards[doc_id]
		if not card.is_archive:
			_selected_doc_id = doc_id
			session.read_document(doc_id)
			_update_selected_card_frames()
			_sync_all_ui()


func _update_selected_card_frames() -> void:
	for id in _paper_cards.keys():
		var card: PaperCardScript = _paper_cards[id]
		card.set_selected(id == _selected_doc_id and not card.is_archive)


func _on_toggle_red_pencil() -> void:
	_red_pencil_mode = not _red_pencil_mode
	_pending_compare.clear()
	_red_pencil_overlay.clear_pending()
	for id in _paper_cards.keys():
		(_paper_cards[id] as PaperCardScript).set_red_pencil_mode(_red_pencil_mode)
	if _red_pencil_mode:
		_red_pencil_btn.text = "紅鉛筆比對中（點兩格核對）"
		ThemeScript.apply_button_style(_red_pencil_btn, ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_PENCIL_LINE.lightened(0.08), ThemeScript.INK_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_META, 2, 10, 8, ThemeScript.INK_PRIMARY)
		_show_toast("請依序點選兩份紙張上的可核對欄位。")
	else:
		_red_pencil_btn.text = "啟用紅鉛筆比對（30 分）"
		ThemeScript.apply_button_style(_red_pencil_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_PENCIL_LINE, ThemeScript.FONT_META, 2, 10, 8, ThemeScript.RED_PENCIL_LINE)


func _on_paper_field_clicked(doc_id: String, field_key: String, global_rect: Rect2) -> void:
	if not _red_pencil_mode:
		return
	if session.get_state().phase != SimConst.PHASE_DESK_REVIEW:
		_show_toast("尚未進入案頭審批窗口。")
		return
	if _pending_compare.is_empty():
		_pending_compare = {
			"doc_id": doc_id,
			"field_key": field_key,
			"rect": global_rect,
		}
		_red_pencil_overlay.set_pending_rect(global_rect)
		return

	var first_doc: String = str(_pending_compare["doc_id"])
	var first_field: String = str(_pending_compare["field_key"])
	var first_rect: Rect2 = _pending_compare["rect"]
	_pending_compare.clear()
	_red_pencil_overlay.clear_pending()

	var target_doc: String = first_doc
	var target_field: String = first_field
	var ref_doc: String = doc_id
	var ref_field: String = field_key
	var first_card: PaperCardScript = _paper_cards.get(first_doc, null)
	if first_card != null and first_card.is_archive:
		target_doc = doc_id
		target_field = field_key
		ref_doc = first_doc
		ref_field = first_field

	var res: Dictionary = session.red_pencil_compare(target_doc, target_field, ref_doc, ref_field)
	if not bool(res.get("ok", false)):
		_show_toast("紅鉛筆比對無法執行。")
		return
	var found: bool = bool(res.get("found_flaw", false))
	if found:
		_red_pencil_overlay.add_evidence_link(first_rect, global_rect)
		if _paper_cards.has(target_doc):
			(_paper_cards[target_doc] as PaperCardScript).show_evidence_summary(str(res.get("summary", "")))
		_show_toast("查實矛盾並蓋出紅筆實證，扣 30 分。")
	else:
		_red_pencil_overlay.show_miss_marker(global_rect.get_center())
		_show_toast("未發現矛盾，照常扣除 30 分。")
	_sync_all_ui()
	_check_auto_1800_bell()


func _on_stamp_pressed(stamp_type: String) -> void:
	if _selected_doc_id.is_empty():
		_show_toast("請先點選待審公文。")
		return
	if session.get_state().phase != SimConst.PHASE_DESK_REVIEW:
		_show_toast("尚未進入案頭審批窗口。")
		return
	var btn: Button = _stamp_buttons.get(stamp_type, null)
	if btn != null:
		var origin_y: float = btn.position.y
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_CUBIC)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "position:y", origin_y + ThemeScript.PRESS_OFFSET_Y, ThemeScript.STAMP_PRESS_DURATION * 0.5)
		tw.tween_property(btn, "position:y", origin_y, ThemeScript.STAMP_PRESS_DURATION * 0.5)

	if stamp_type == SimConst.STAMP_REDUCE:
		_reduce_panel_open = true
		var ds: Dictionary = session.get_state().document_states.get(_selected_doc_id, {})
		var has_ev: bool = bool(ds.get("evidence_found", false))
		_reduce_apply_evidence_btn.visible = has_ev and _selected_doc_id == "RFM-1938-IND-004"
		_reduce_input.text = "6" if _reduce_apply_evidence_btn.visible else "0"
		_reduce_panel.visible = true
		return

	_execute_stamp(_selected_doc_id, stamp_type, {})


func _on_fill_evidence_reduce() -> void:
	_reduce_input.text = "6"


func _on_confirm_reduce_stamp() -> void:
	var val: float = float(_reduce_input.text.strip_edges())
	_reduce_panel.visible = false
	_reduce_panel_open = false
	_execute_stamp(_selected_doc_id, SimConst.STAMP_REDUCE, {"reduce_amount_b": val})


func _execute_stamp(doc_id: String, stamp_type: String, payload: Dictionary) -> void:
	var res: Dictionary = session.apply_stamp(doc_id, stamp_type, payload)
	if not bool(res.get("ok", false)):
		var err: String = str(res.get("error", ""))
		if err == "already_stamped":
			_show_toast("此份公文已落章歸檔。")
		elif err == "invalid_reduce_amount":
			_show_toast("核減金額超出公文請款範圍。")
		else:
			_show_toast("目前無法落章。")
		return
	if _paper_cards.has(doc_id):
		(_paper_cards[doc_id] as PaperCardScript).show_stamp_imprint(
			stamp_type,
			float(res.get("allocated_b", 0.0)),
			float(res.get("reduced_b", 0.0))
		)
	_show_toast("已於 %s 落章，扣 %d 分。" % [doc_id, int(res.get("time_spent_min", 60))])
	_sync_all_ui()
	_check_auto_1800_bell()


func _on_open_phone() -> void:
	_refresh_phone_overlay()
	_phone_overlay.visible = true


func _refresh_phone_overlay() -> void:
	if _phone_ext_list_box == null:
		return
	for child in _phone_ext_list_box.get_children():
		child.queue_free()
	for child in _phone_choices_box.get_children():
		child.queue_free()

	var extensions: Dictionary = session.get_quarter_data().get("phone_extensions", {})
	var keys: Array = extensions.keys()
	keys.sort()
	for ext_id in keys:
		var ed: Dictionary = extensions[ext_id]
		var btn := Button.new()
		btn.name = "ExtCard_" + str(ext_id)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "分機 %s\n%s\n%s" % [str(ext_id), str(ed.get("speaker_name", "")), str(ed.get("role_title", ""))]
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0, 96)
		var active: bool = (str(ext_id) == _selected_ext_id)
		ThemeScript.apply_button_style(
			btn,
			ThemeScript.PAPER_LEDGER if active else ThemeScript.PAPER_DOC,
			ThemeScript.PAPER_LEDGER,
			ThemeScript.BRASS_PRIMARY if active else ThemeScript.PAPER_BORDER,
			ThemeScript.INK_PRIMARY,
			ThemeScript.FONT_META,
			2 if active else 1,
			12,
			8
		)
		btn.pressed.connect(func() -> void: _selected_ext_id = str(ext_id); _refresh_phone_overlay())
		_phone_ext_list_box.add_child(btn)

	if not extensions.has(_selected_ext_id):
		return
	var cur: Dictionary = extensions[_selected_ext_id]
	_phone_detail_title.text = "分機 %s　%s" % [_selected_ext_id, str(cur.get("speaker_name", ""))]
	_phone_detail_role.text = str(cur.get("role_title", ""))

	var s := session.get_state()
	var call_key: String = "%d_%s_%s" % [s.quarter_index, s.phase, _selected_ext_id]
	if s.phone_call_log.has(call_key):
		var log_entry: Dictionary = s.phone_call_log[call_key]
		_phone_detail_body.text = "已通話紀錄（本階段不可重撥洗選項）：\n\n%s" % str(log_entry.get("response", ""))
		return

	_phone_detail_body.text = "請選擇通話議題。撥通後將扣除 30 分掛鐘工時，掛斷即定案。"
	for c in cur.get("choices", []):
		var cid: String = str(c.get("choice_id", ""))
		var c_btn := Button.new()
		c_btn.name = "PhoneChoice_" + cid
		c_btn.text = str(c.get("label", ""))
		ThemeScript.apply_button_style(c_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 1, 14, 10)
		c_btn.pressed.connect(_on_call_phone_choice.bind(_selected_ext_id, cid))
		_phone_choices_box.add_child(c_btn)


func _on_call_phone_choice(ext_id: String, choice_id: String) -> void:
	var res: Dictionary = session.call_phone(ext_id, choice_id)
	if not bool(res.get("ok", false)):
		var err: String = str(res.get("error", ""))
		if err == "invalid_phase":
			_show_toast("須進入案頭審批窗口（11:30）後方可撥號。")
		else:
			_show_toast("此分機本階段已通話，不可重複撥打。")
		return
	_show_toast("已與分機 %s 通話完畢，扣 30 分。" % ext_id)
	_sync_all_ui()
	_check_auto_1800_bell()


func _refresh_call_memo() -> void:
	var log_dict: Dictionary = session.get_state().phone_call_log
	if log_dict.is_empty():
		_call_memo_label.text = "本季尚未通話。"
		return
	var lines: Array[String] = []
	for key in log_dict.keys():
		var entry: Dictionary = log_dict[key]
		lines.append("分機 %s：%s" % [str(entry.get("ext_id", "")), str(entry.get("response", ""))])
	_call_memo_label.text = "\n\n".join(lines)


func _on_open_end_of_day() -> void:
	var s := session.get_state()
	var pending: int = 0
	for doc_id in s.document_states.keys():
		if str((s.document_states[doc_id] as Dictionary).get("status", "PENDING")) != "STAMPED":
			pending += 1
	_end_day_status_label.text = "當前掛鐘　%s\n案頭尚有 %d 份未批公文。準時停筆將由副手依 18:00 通則交接，並轉入季末《帝國總務帳簿》平帳。" % [session.get_clock_label(), pending]
	_end_of_day_overlay.visible = true


func _on_stop_at_1800() -> void:
	var res: Dictionary = session.stop_at_1800()
	_end_of_day_overlay.visible = false
	if bool(res.get("ok", false)):
		_sync_all_ui()
		_ledger_view.reset_inputs()
		_ledger_view.refresh_from_session(session)
		_ledger_view.visible = true
	else:
		_show_toast("目前階段無法執行十八時停筆。")


func _on_continue_overtime() -> void:
	var res: Dictionary = session.continue_overtime()
	_end_of_day_overlay.visible = false
	if bool(res.get("ok", false)):
		_sync_all_ui()
		_show_toast("已選擇留守加班，本季《柏林之夜》已鎖定。")
	else:
		_show_toast("目前階段無法選擇留守加班。")


func _on_ledger_apply_poison(debt_b: float, defer_b: float, req_tons: float) -> void:
	var res: Dictionary = session.apply_settlement_poison(debt_b, defer_b, req_tons)
	if not bool(res.get("ok", false)):
		var err: String = str(res.get("error", ""))
		if err == "insufficient_civil_goods":
			_show_toast("強徵數量超過實體民生物資池上限。")
		elif err == "negative_poison_amount":
			_show_toast("調節數值不得為負數。")
		else:
			_show_toast("目前階段無法登帳調節。")
		return
	_ledger_view.reset_inputs()
	_ledger_view.refresh_from_session(session)
	_sync_all_ui()
	_show_toast("三毒藥調節已登帳入冊，當前國庫現金 %.1f 億馬克。" % session.get_state().cash_rm)


func _on_ledger_finalize() -> void:
	var res: Dictionary = session.finalize_ledger_settlement()
	if not bool(res.get("ok", false)):
		_show_toast("明帳尚有赤字，未歸零前不得封冊過季。")
		return
	_ledger_view.visible = false
	_sync_all_ui()
	_berlin_night_view.show_with_fade(session, false)


func _on_ledger_close() -> void:
	_ledger_view.visible = false
	_sync_all_ui()


func _on_night_choice_selected(choice_id: String) -> void:
	var res: Dictionary = session.choose_berlin_night(choice_id)
	if not bool(res.get("ok", false)):
		_show_toast("目前無法選擇《柏林之夜》去處。")
		return
	var chosen: Dictionary = res.get("choice", {})
	_berlin_night_view.show_story_result(chosen)
	_sync_all_ui()


func _on_open_save_load() -> void:
	_save_load_panel.refresh_slots()
	_save_load_panel.visible = true


func _on_save_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.save_slot(slot_id, session.save_state_dict())
	if bool(res.get("ok", false)):
		_save_load_panel.refresh_slots()
		_show_toast("已存入檔案槽 %d。" % slot_id)
	else:
		_show_toast("存檔失敗，請稍後再試。")


func _on_load_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.load_slot(slot_id)
	if not bool(res.get("ok", false)):
		_show_toast("讀取檔案槽 %d 失敗。" % slot_id)
		return
	var state_dict: Dictionary = res.get("state", {})
	session.load_state_dict(state_dict)
	_save_load_panel.visible = false
	_phone_overlay.visible = false
	_map_zoom_overlay.visible = false
	_end_of_day_overlay.visible = false
	_rebuild_desk_from_session()
	_sync_all_ui()
	_show_initial_phase_overlay()
	_show_toast("已讀取檔案槽 %d，案頭狀態已重建。" % slot_id)


func _on_delete_slot_requested(slot_id: int) -> void:
	var res: Dictionary = SaveManagerScript.delete_slot(slot_id)
	if bool(res.get("ok", false)):
		_save_load_panel.refresh_slots()
		_show_toast("已刪除檔案槽 %d。" % slot_id)
	else:
		_show_toast("無法刪除檔案槽 %d。" % slot_id)


func _on_restart_q1() -> void:
	session = SessionScript.new()
	_berlin_night_view.visible = false
	_ledger_view.visible = false
	_save_load_panel.visible = false
	_phone_overlay.visible = false
	_map_zoom_overlay.visible = false
	_end_of_day_overlay.visible = false
	_rebuild_desk_from_session()
	_set_view_instant(true)
	_sync_all_ui()
	_show_initial_phase_overlay()
	_show_toast("已重開 1938 第一季試玩。")


func _rebuild_desk_from_session() -> void:
	for id in _paper_cards.keys():
		var card: Node = _paper_cards[id]
		if is_instance_valid(card):
			card.queue_free()
	_paper_cards.clear()
	_archive_pulled = false
	_red_pencil_mode = false
	_pending_compare.clear()
	_reduce_panel.visible = false
	_reduce_panel_open = false
	_red_pencil_overlay.clear_pending()
	_red_pencil_overlay.clear_evidence_links()
	_red_pencil_btn.text = "啟用紅鉛筆比對（30 分）"
	ThemeScript.apply_button_style(_red_pencil_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_LEDGER, ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_PENCIL_LINE, ThemeScript.FONT_META, 2, 10, 8, ThemeScript.RED_PENCIL_LINE)

	_build_desk_documents()
	var s := session.get_state()
	var need_archive_card: bool = false
	for doc_id in _paper_cards.keys():
		var ds: Dictionary = s.document_states.get(doc_id, {})
		var card: PaperCardScript = _paper_cards[doc_id]
		if bool(ds.get("evidence_found", false)):
			card.show_evidence_summary(str(ds.get("evidence_summary", "")))
			need_archive_card = true
		if str(ds.get("status", "PENDING")) == "STAMPED":
			card.show_stamp_imprint(
				str(ds.get("stamp_type", "")),
				float(ds.get("allocated_b", 0.0)),
				float(ds.get("reduced_b", 0.0))
			)

	if need_archive_card:
		for arch_data in session.get_quarter_data().get("archive_docs", []):
			if str(arch_data.get("doc_id", "")) == "ARCHIVE_IND_1937_BASELINE":
				var arch_card := PaperCardScript.new()
				arch_card.setup_archive_document(arch_data)
				arch_card.position = Vector2(360, 320)
				arch_card.doc_selected.connect(_on_doc_selected)
				arch_card.field_clicked.connect(_on_paper_field_clicked)
				_desk_surface_area.add_child(arch_card)
				_paper_cards[arch_card.doc_id] = arch_card
				_archive_pulled = true
				break

	_desk_surface_area.move_child(_red_pencil_overlay, _desk_surface_area.get_child_count() - 1)


func _check_capture_arg() -> void:
	var capture_dir: String = ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-stage2="):
			capture_dir = arg.trim_prefix("--capture-stage2=")
	if capture_dir.is_empty():
		return
	call_deferred("_run_visual_captures", capture_dir)


func _run_visual_captures(capture_dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(capture_dir)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_capture(capture_dir, "01_morning_paper.png")

	_on_fold_morning_paper()
	_on_submit_budget_alloc()
	_on_complete_morning_filing()
	_set_view_instant(false)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_capture(capture_dir, "02_head_up_office.png")

	_on_pull_archive_ind()
	_set_view_instant(true)
	await get_tree().process_frame
	await get_tree().process_frame
	_on_toggle_red_pencil()
	if _paper_cards.has("RFM-1938-IND-004") and _paper_cards.has("ARCHIVE_IND_1937_BASELINE"):
		var r1: Rect2 = (_paper_cards["RFM-1938-IND-004"] as PaperCardScript).get_field_global_rect("cracking_pipe_unit_price")
		var r2: Rect2 = (_paper_cards["ARCHIVE_IND_1937_BASELINE"] as PaperCardScript).get_field_global_rect("cracking_pipe_unit_price")
		_on_paper_field_clicked("RFM-1938-IND-004", "cracking_pipe_unit_price", r1)
		_on_paper_field_clicked("ARCHIVE_IND_1937_BASELINE", "cracking_pipe_unit_price", r2)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_capture(capture_dir, "03_desk_red_pencil_stamps.png")

	_on_open_phone()
	await get_tree().process_frame
	await get_tree().process_frame
	_save_capture(capture_dir, "04_phone_contacts.png")

	_phone_overlay.visible = false
	_execute_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	_execute_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_on_stop_at_1800()
	await get_tree().process_frame
	await get_tree().process_frame
	_save_capture(capture_dir, "05_ledger_settlement.png")

	_on_ledger_apply_poison(18.0, 0.0, 0.0)
	var fin_res: Dictionary = session.finalize_ledger_settlement()
	if bool(fin_res.get("ok", false)):
		_ledger_view.visible = false
		_berlin_night_view.show_with_fade(session, true)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_capture(capture_dir, "06_berlin_night.png")

	get_tree().quit(0)


func _save_capture(capture_dir: String, filename: String) -> void:
	var vp_tex: ViewportTexture = get_viewport().get_texture()
	if vp_tex == null:
		return
	var img: Image = vp_tex.get_image()
	if img != null:
		img.save_png(capture_dir.path_join(filename))
