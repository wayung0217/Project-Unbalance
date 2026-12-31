class_name SaveLoadPanel
extends ColorRect

signal save_slot_requested(slot_id: int)
signal load_slot_requested(slot_id: int)
signal delete_slot_requested(slot_id: int)
signal close_requested()

const SimConst = preload("res://data/sim_constants.gd")
const SaveManagerScript = preload("res://sim/save_manager.gd")
const ThemeScript = preload("res://ui/office_theme.gd")

var _slots_box: VBoxContainer


func _init() -> void:
	name = "SaveLoadOverlay"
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
		32,
		24
	)
	frame[0].custom_minimum_size = Vector2(960, 0)
	center.add_child(frame[0])

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame[1].add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	var title := Label.new()
	title.text = "檔案櫃　卷宗存讀檔"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_label_style(title, ThemeScript.FONT_HEADER, ThemeScript.INK_PRIMARY)
	top_row.add_child(title)

	var close_btn := Button.new()
	close_btn.name = "CloseSaveLoadBtn"
	close_btn.text = "關閉卷宗櫃"
	ThemeScript.apply_button_style(close_btn, ThemeScript.PAPER_DOC, ThemeScript.PAPER_NEWSPAPER, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 16, 6)
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	top_row.add_child(close_btn)

	var desc := Label.new()
	desc.text = "共三組實體檔案槽，存入後可隨時讀取並還原案頭公文、印章、紅筆實證、電話紀錄與掛鐘。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(desc, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_SECONDARY)
	vbox.add_child(desc)

	var rule := ColorRect.new()
	rule.color = ThemeScript.PAPER_BORDER
	rule.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(rule)

	_slots_box = VBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 12)
	vbox.add_child(_slots_box)

	refresh_slots()


func refresh_slots(base_dir: String = SaveManagerScript.DEFAULT_BASE_DIR) -> void:
	for child in _slots_box.get_children():
		child.queue_free()

	var slots: Array[Dictionary] = SaveManagerScript.list_slots(base_dir, SaveManagerScript.DEFAULT_SLOT_COUNT)
	for entry in slots:
		var slot_id: int = int(entry.get("slot_id", 1))
		var exists: bool = bool(entry.get("exists", false))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_DOC, ThemeScript.BRASS_SHADOW if exists else ThemeScript.PAPER_BORDER, 2 if exists else 1, 18, 14))
		_slots_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 4)
		row.add_child(info_col)

		var slot_title := Label.new()
		slot_title.text = "檔案槽 %d" % slot_id
		ThemeScript.apply_label_style(slot_title, ThemeScript.FONT_SUBHEAD, ThemeScript.INK_PRIMARY)
		info_col.add_child(slot_title)

		var detail := Label.new()
		if exists:
			var q_idx: int = int(entry.get("quarter_index", 1))
			var clock_str: String = _format_clock(int(entry.get("clock_minutes", 0)))
			var phase_zh: String = _phase_to_zh(str(entry.get("phase", "")))
			var saved_at: String = str(entry.get("saved_at", ""))
			detail.text = "第 %d 季　掛鐘 %s　%s　儲存於 %s" % [q_idx, clock_str, phase_zh, saved_at]
			ThemeScript.apply_label_style(detail, ThemeScript.FONT_META, ThemeScript.INK_PRIMARY)
		else:
			detail.text = "空檔案槽　尚未歸檔"
			ThemeScript.apply_label_style(detail, ThemeScript.FONT_META, ThemeScript.INK_MUTED)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(detail)

		var save_btn := Button.new()
		save_btn.name = "SaveSlotBtn_%d" % slot_id
		save_btn.text = "存入"
		save_btn.custom_minimum_size = Vector2(96, 46)
		ThemeScript.apply_button_style(save_btn, ThemeScript.BG_WALNUT_DARK, ThemeScript.BG_WALNUT_MID, ThemeScript.BRASS_PRIMARY, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 12, 8)
		save_btn.pressed.connect(func() -> void: save_slot_requested.emit(slot_id))
		row.add_child(save_btn)

		var load_btn := Button.new()
		load_btn.name = "LoadSlotBtn_%d" % slot_id
		load_btn.text = "讀取"
		load_btn.disabled = not exists
		load_btn.custom_minimum_size = Vector2(96, 46)
		ThemeScript.apply_button_style(load_btn, ThemeScript.STAMP_APPROVE, ThemeScript.STAMP_APPROVE.lightened(0.1), ThemeScript.BRASS_SHADOW, ThemeScript.INK_ON_DARK, ThemeScript.FONT_BODY_MIN, 2, 12, 8)
		load_btn.pressed.connect(func() -> void: load_slot_requested.emit(slot_id))
		row.add_child(load_btn)

		var del_btn := Button.new()
		del_btn.name = "DeleteSlotBtn_%d" % slot_id
		del_btn.text = "刪除"
		del_btn.disabled = not exists
		del_btn.custom_minimum_size = Vector2(96, 46)
		ThemeScript.apply_button_style(del_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_NEWSPAPER, ThemeScript.STAMP_REJECT, ThemeScript.STAMP_REJECT, ThemeScript.FONT_BODY_MIN, 1, 12, 8)
		del_btn.pressed.connect(func() -> void: delete_slot_requested.emit(slot_id))
		row.add_child(del_btn)


func _format_clock(clock_minutes: int) -> String:
	var total_min: int = SimConst.DAY_START_HOUR * SimConst.MINUTES_PER_HOUR + SimConst.DAY_START_MINUTE + clock_minutes
	var hour: int = int(total_min / SimConst.MINUTES_PER_HOUR)
	var minute: int = total_min % SimConst.MINUTES_PER_HOUR
	return "%02d:%02d" % [hour, minute]


func _phase_to_zh(phase: String) -> String:
	match phase:
		SimConst.PHASE_MORNING_PAPER:
			return "晨報閱覽"
		SimConst.PHASE_BUDGET_ALLOC:
			return "季度切餅令"
		SimConst.PHASE_MORNING_FILING:
			return "晨間收發核對"
		SimConst.PHASE_DESK_REVIEW:
			return "案頭公文審批"
		SimConst.PHASE_LEDGER_SETTLEMENT:
			return "總帳平帳結算"
		SimConst.PHASE_BERLIN_NIGHT:
			return "柏林之夜"
		SimConst.PHASE_QUARTER_COMPLETE:
			return "季末歸檔回執"
		_:
			return "準備中"
