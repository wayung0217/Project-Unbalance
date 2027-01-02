class_name OfficeProps
extends RefCounted

const ThemeScript = preload("res://ui/office_theme.gd")
const LoaderScript = preload("res://ui/asset_loader.gd")
const SimConst = preload("res://data/sim_constants.gd")


class HeadUpBackdropCanvas extends Control:
	var clock_minutes: int = 0
	var ration_rate: float = 1.0
	var _wall_tex: Texture2D

	func _init() -> void:
		name = "HeadUpBackdropCanvas"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(float(ThemeScript.VIEWPORT_WIDTH), float(ThemeScript.VIEWPORT_HEIGHT))
		_wall_tex = LoaderScript.load_texture_if_present("ART-02")

	func set_environment(minutes: int, ration: float) -> void:
		clock_minutes = minutes
		ration_rate = clamp(ration, 0.15, 1.0)
		queue_redraw()

	func _draw() -> void:
		var w: float = float(ThemeScript.VIEWPORT_WIDTH)
		var h: float = float(ThemeScript.VIEWPORT_HEIGHT)
		if _wall_tex != null:
			draw_texture_rect(_wall_tex, Rect2(0, 0, w, h), false)
			_draw_tall_window(w, h)
			return

		draw_rect(Rect2(0, 0, w, h), ThemeScript.BG_WALL_PLASTER, true)
		var cornice_shade := ThemeScript.BG_WALL_PLASTER.darkened(0.14)
		draw_rect(Rect2(0, 0, w, 78), cornice_shade, true)
		draw_rect(Rect2(0, 74, w, 16), ThemeScript.BG_WALNUT_DARK, true)
		draw_rect(Rect2(0, 90, w, 4), ThemeScript.BRASS_SHADOW, true)

		var left_wall := PackedVector2Array([
			Vector2(0, 0),
			Vector2(92, 0),
			Vector2(92, h),
			Vector2(0, h),
		])
		draw_colored_polygon(left_wall, ThemeScript.BG_WALL_PANEL.darkened(0.22))
		var right_wall := PackedVector2Array([
			Vector2(w - 92, 0),
			Vector2(w, 0),
			Vector2(w, h),
			Vector2(w - 92, h),
		])
		draw_colored_polygon(right_wall, ThemeScript.BG_WALL_PANEL.darkened(0.24))
		draw_line(Vector2(92, 0), Vector2(92, h), ThemeScript.BG_WALNUT_DARK, 4.0)
		draw_line(Vector2(w - 92, 0), Vector2(w - 92, h), ThemeScript.BG_WALNUT_DARK, 4.0)

		var wainscot_top: float = 650.0
		draw_rect(Rect2(92, wainscot_top, w - 184, h - wainscot_top), ThemeScript.BG_WALL_PANEL, true)
		draw_rect(Rect2(92, wainscot_top - 10, w - 184, 16), ThemeScript.BG_WALNUT_MID, true)
		draw_line(Vector2(92, wainscot_top - 10), Vector2(w - 92, wainscot_top - 10), ThemeScript.BRASS_SHADOW, 2.5)
		draw_rect(Rect2(0, h - 64, w, 64), ThemeScript.BG_WALNUT_DARK, true)
		draw_line(Vector2(0, h - 64), Vector2(w, h - 64), ThemeScript.BG_WALNUT_LIGHT, 3.0)

		var panel_count: int = 8
		var panel_w: float = (w - 224.0) / float(panel_count)
		for i in range(panel_count):
			var px: float = 112.0 + float(i) * panel_w
			var pr := Rect2(px + 10.0, wainscot_top + 28.0, panel_w - 20.0, h - wainscot_top - 118.0)
			draw_rect(pr, ThemeScript.BG_WALL_PANEL.darkened(0.14), true)
			draw_rect(pr, ThemeScript.BG_WALNUT_LIGHT, false, 2.0)
			draw_rect(pr.grow(-9.0), ThemeScript.BG_WALL_SHADOW, false, 1.5)

		_draw_tall_window(w, h)

	func _draw_tall_window(w: float, h: float) -> void:
		var sky: Color = ThemeScript.sky_color_for_minutes(clock_minutes)
		if ration_rate < 0.72:
			sky = sky.darkened(0.16)
		var win_rect := Rect2(150.0, 128.0, 320.0, 560.0)
		draw_rect(win_rect.grow(22.0), ThemeScript.BG_WALNUT_DARK, true)
		draw_rect(win_rect.grow(14.0), ThemeScript.BG_WALNUT_MID, true)
		draw_rect(win_rect.grow(14.0), ThemeScript.BRASS_SHADOW, false, 2.0)
		draw_rect(win_rect, sky, true)

		var roof_col := sky.darkened(0.36)
		var b1 := Rect2(win_rect.position.x + 8, win_rect.end.y - 165, 92, 165)
		var b2 := Rect2(win_rect.position.x + 112, win_rect.end.y - 210, 88, 210)
		var b3 := Rect2(win_rect.position.x + 212, win_rect.end.y - 140, 100, 140)
		draw_rect(b1, roof_col, true)
		draw_rect(b2, roof_col.darkened(0.08), true)
		draw_rect(b3, roof_col.lightened(0.04), true)

		var is_dusk: bool = clock_minutes >= 420
		var lit_col := Color("#D8B86A") if is_dusk else sky.lightened(0.06)
		for wy in range(3):
			for wx in range(2):
				draw_rect(Rect2(b1.position.x + 18 + float(wx) * 32, b1.position.y + 24 + float(wy) * 36, 16, 20), lit_col if (is_dusk and (wx + wy) % 2 == 0) else roof_col.darkened(0.20), true)
				draw_rect(Rect2(b2.position.x + 16 + float(wx) * 32, b2.position.y + 28 + float(wy) * 40, 16, 22), lit_col if (is_dusk and wy == 1) else roof_col.darkened(0.22), true)

		var chimneys: Array[Vector2] = [
			Vector2(b1.position.x + 64, b1.position.y - 42),
			Vector2(b2.position.x + 26, b2.position.y - 54),
			Vector2(b3.position.x + 68, b3.position.y - 36),
		]
		var smoke_strength: float = clamp((ration_rate - 0.35) / 0.65, 0.0, 1.0)
		for c_idx in range(chimneys.size()):
			var cp: Vector2 = chimneys[c_idx]
			draw_rect(Rect2(cp.x - 7, cp.y, 14, 58), roof_col.darkened(0.18), true)
			if smoke_strength > 0.12:
				var puffs: int = 3 if c_idx != 1 else 4
				for p in range(puffs):
					var alpha: float = (0.28 - float(p) * 0.06) * smoke_strength
					var offset := Vector2(8.0 + float(p) * 18.0, -10.0 - float(p) * 16.0)
					draw_circle(cp + offset, 9.0 + float(p) * 4.5, Color(0.84, 0.82, 0.78, alpha))

		for c in range(1, 3):
			var mx: float = win_rect.position.x + win_rect.size.x * (float(c) / 3.0)
			draw_rect(Rect2(mx - 5, win_rect.position.y, 10, win_rect.size.y), ThemeScript.BG_WALNUT_DARK, true)
		for r in range(1, 5):
			var my: float = win_rect.position.y + win_rect.size.y * (float(r) / 5.0)
			draw_rect(Rect2(win_rect.position.x, my - 5, win_rect.size.x, 10), ThemeScript.BG_WALNUT_DARK, true)

		var sill := Rect2(win_rect.position.x - 30, win_rect.end.y + 12, win_rect.size.x + 60, 22)
		draw_rect(sill, ThemeScript.BG_WALNUT_LIGHT, true)
		draw_rect(sill, ThemeScript.BG_WALNUT_DARK, false, 2.0)

		var beam := PackedVector2Array([
			Vector2(win_rect.position.x + 4, win_rect.end.y),
			Vector2(win_rect.end.x - 4, win_rect.end.y),
			Vector2(860.0, h),
			Vector2(110.0, h),
		])
		draw_colored_polygon(beam, Color(sky.r, sky.g, sky.b, 0.075))

		var drape_col := Color("#3E2824")
		var drape_l := PackedVector2Array([
			Vector2(win_rect.position.x - 54, win_rect.position.y - 20),
			Vector2(win_rect.position.x + 14, win_rect.position.y - 20),
			Vector2(win_rect.position.x + 4, win_rect.end.y + 110),
			Vector2(win_rect.position.x - 48, win_rect.end.y + 110),
		])
		var drape_r := PackedVector2Array([
			Vector2(win_rect.end.x - 14, win_rect.position.y - 20),
			Vector2(win_rect.end.x + 54, win_rect.position.y - 20),
			Vector2(win_rect.end.x + 48, win_rect.end.y + 110),
			Vector2(win_rect.end.x - 4, win_rect.end.y + 110),
		])
		draw_colored_polygon(drape_l, drape_col)
		draw_colored_polygon(drape_r, drape_col)
		draw_line(Vector2(win_rect.position.x - 68, win_rect.position.y - 26), Vector2(win_rect.end.x + 68, win_rect.position.y - 26), ThemeScript.BRASS_PRIMARY, 7.0)
		draw_circle(Vector2(win_rect.position.x - 70, win_rect.position.y - 26), 8.0, ThemeScript.BRASS_HOVER)
		draw_circle(Vector2(win_rect.end.x + 70, win_rect.position.y - 26), 8.0, ThemeScript.BRASS_HOVER)


class DeskBackdropCanvas extends Control:
	var clock_minutes: int = 0
	var _desk_tex: Texture2D

	func _init() -> void:
		name = "DeskBackdropCanvas"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(float(ThemeScript.VIEWPORT_WIDTH), float(ThemeScript.VIEWPORT_HEIGHT))
		_desk_tex = LoaderScript.load_texture_if_present("ART-01")

	func set_clock_minutes(minutes: int) -> void:
		clock_minutes = minutes
		queue_redraw()

	func _draw() -> void:
		var w: float = float(ThemeScript.VIEWPORT_WIDTH)
		var h: float = float(ThemeScript.VIEWPORT_HEIGHT)
		if _desk_tex != null:
			draw_texture_rect(_desk_tex, Rect2(0, 0, w, h), false)
			return

		draw_rect(Rect2(0, 0, w, h), ThemeScript.BG_WALNUT_DARK, true)
		draw_rect(Rect2(0, 0, w, 148), ThemeScript.BG_WALL_PANEL.darkened(0.14), true)
		draw_rect(Rect2(0, 128, w, 24), ThemeScript.BG_WALNUT_DARK, true)
		draw_line(Vector2(0, 128), Vector2(w, 128), ThemeScript.BRASS_SHADOW, 2.0)

		var desk_top_y: float = 152.0
		var desk_lip_y: float = 954.0
		var top_l: float = 72.0
		var top_r: float = w - 72.0

		var desk_top := PackedVector2Array([
			Vector2(top_l, desk_top_y),
			Vector2(top_r, desk_top_y),
			Vector2(w, desk_lip_y),
			Vector2(0, desk_lip_y),
		])
		draw_colored_polygon(desk_top, ThemeScript.BG_WALNUT_MID)

		for i in range(28):
			var frac: float = float(i + 1) / 29.0
			var gy: float = lerp(desk_top_y, desk_lip_y, frac)
			var gx_l: float = lerp(top_l, 0.0, frac)
			var gx_r: float = lerp(top_r, w, frac)
			var alpha: float = 0.20 + (0.08 if i % 4 == 0 else 0.0)
			draw_line(Vector2(gx_l, gy), Vector2(gx_r, gy), Color(ThemeScript.BG_WALNUT_DARK.r, ThemeScript.BG_WALNUT_DARK.g, ThemeScript.BG_WALNUT_DARK.b, alpha), 1.5)

		draw_line(Vector2(top_l, desk_top_y), Vector2(top_r, desk_top_y), ThemeScript.BG_WALNUT_LIGHT, 4.0)
		draw_line(Vector2(top_l, desk_top_y), Vector2(0, desk_lip_y), ThemeScript.BG_WALNUT_LIGHT, 3.0)
		draw_line(Vector2(top_r, desk_top_y), Vector2(w, desk_lip_y), ThemeScript.BG_WALNUT_LIGHT, 3.0)

		var edge_poly := Rect2(0, desk_lip_y, w, 34.0)
		draw_rect(edge_poly, ThemeScript.BG_WALNUT_DARK, true)
		draw_line(Vector2(0, desk_lip_y), Vector2(w, desk_lip_y), ThemeScript.BG_WALNUT_LIGHT, 3.0)
		draw_line(Vector2(0, desk_lip_y + 34.0), Vector2(w, desk_lip_y + 34.0), ThemeScript.BRASS_SHADOW, 2.0)
		draw_rect(Rect2(0, desk_lip_y + 34.0, w, h - (desk_lip_y + 34.0)), ThemeScript.BG_WALNUT_DARK.darkened(0.24), true)

		var blotter_tl := Vector2(490.0, 265.0)
		var blotter_tr := Vector2(1430.0, 265.0)
		var blotter_br := Vector2(1510.0, 865.0)
		var blotter_bl := Vector2(410.0, 865.0)

		draw_colored_polygon(PackedVector2Array([
			blotter_tl + Vector2(8, 12),
			blotter_tr + Vector2(8, 12),
			blotter_br + Vector2(8, 12),
			blotter_bl + Vector2(8, 12),
		]), ThemeScript.SHADOW_DEEP)

		draw_colored_polygon(PackedVector2Array([
			blotter_tl + Vector2(-10, -8),
			blotter_tr + Vector2(10, -8),
			blotter_br + Vector2(12, 10),
			blotter_bl + Vector2(-12, 10),
		]), ThemeScript.BG_WALNUT_DARK)
		draw_colored_polygon(PackedVector2Array([blotter_tl, blotter_tr, blotter_br, blotter_bl]), ThemeScript.BG_DESK_BLOTTER)
		draw_polyline(PackedVector2Array([blotter_tl, blotter_tr, blotter_br, blotter_bl, blotter_tl]), ThemeScript.BG_DESK_BLOTTER_EDGE, 3.0)

		var inset: float = 18.0
		var gold_pts := PackedVector2Array([
			blotter_tl + Vector2(inset, inset * 0.8),
			blotter_tr + Vector2(-inset, inset * 0.8),
			blotter_br + Vector2(-inset - 4.0, -inset * 0.8),
			blotter_bl + Vector2(inset + 4.0, -inset * 0.8),
			blotter_tl + Vector2(inset, inset * 0.8),
		])
		draw_polyline(gold_pts, Color(ThemeScript.BRASS_PRIMARY.r, ThemeScript.BRASS_PRIMARY.g, ThemeScript.BRASS_PRIMARY.b, 0.45), 1.6)

		var c_len: float = 34.0
		draw_colored_polygon(PackedVector2Array([blotter_tl, blotter_tl + Vector2(c_len, 0), blotter_tl + Vector2(-4, c_len * 0.85)]), ThemeScript.BRASS_SHADOW)
		draw_colored_polygon(PackedVector2Array([blotter_tr, blotter_tr + Vector2(-c_len, 0), blotter_tr + Vector2(4, c_len * 0.85)]), ThemeScript.BRASS_SHADOW)
		draw_colored_polygon(PackedVector2Array([blotter_bl, blotter_bl + Vector2(c_len, 0), blotter_bl + Vector2(5, -c_len * 0.85)]), ThemeScript.BRASS_SHADOW)
		draw_colored_polygon(PackedVector2Array([blotter_br, blotter_br + Vector2(-c_len, 0), blotter_br + Vector2(-5, -c_len * 0.85)]), ThemeScript.BRASS_SHADOW)

		var lamp_base := Vector2(610.0, 212.0)
		var cone_alpha: float = 0.09 if clock_minutes >= 360 else 0.055
		var cone := PackedVector2Array([
			Vector2(lamp_base.x - 56.0, lamp_base.y - 84.0),
			Vector2(lamp_base.x + 56.0, lamp_base.y - 84.0),
			Vector2(1180.0, 740.0),
			Vector2(210.0, 740.0),
		])
		draw_colored_polygon(cone, Color(0.94, 0.82, 0.54, cone_alpha))

		draw_rect(Rect2(lamp_base.x - 38, lamp_base.y - 8, 76, 20), ThemeScript.BRASS_SHADOW, true)
		draw_rect(Rect2(lamp_base.x - 30, lamp_base.y - 14, 60, 8), ThemeScript.BRASS_PRIMARY, true)
		draw_rect(Rect2(lamp_base.x - 6, lamp_base.y - 98, 12, 86), ThemeScript.BRASS_PRIMARY, true)
		var shade := PackedVector2Array([
			Vector2(lamp_base.x - 46, lamp_base.y - 122),
			Vector2(lamp_base.x + 46, lamp_base.y - 122),
			Vector2(lamp_base.x + 70, lamp_base.y - 86),
			Vector2(lamp_base.x - 70, lamp_base.y - 86),
		])
		draw_colored_polygon(shade, Color("#29533B"))
		draw_polyline(PackedVector2Array([shade[0], shade[1], shade[2], shade[3], shade[0]]), ThemeScript.BRASS_PRIMARY, 2.5)
		draw_rect(Rect2(lamp_base.x - 58, lamp_base.y - 86, 116, 8), Color("#E3CFA0"), true)


class InteractivePropBase extends Control:
	signal prop_clicked(prop_id: String)

	var prop_id: String = ""
	var hover_label: String = ""
	var highlight_cue: bool = false
	var _hovered: bool = false
	var _lift_y: float = 0.0
	var _lift_tween: Tween
	var _tag_panel: PanelContainer
	var _tag_lbl: Label

	func _init(p_id: String = "", p_hover: String = "") -> void:
		prop_id = p_id
		hover_label = p_hover
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(_on_mouse_entered)
		mouse_exited.connect(_on_mouse_exited)

	func _ready() -> void:
		_build_hover_tag()

	func _build_hover_tag() -> void:
		_tag_panel = PanelContainer.new()
		_tag_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tag_panel.visible = false
		_tag_panel.z_index = 20
		_tag_panel.add_theme_stylebox_override(
			"panel",
			ThemeScript.make_box(ThemeScript.BG_WALNUT_DARK, ThemeScript.BRASS_PRIMARY, 1, 10, 4)
		)
		_tag_lbl = Label.new()
		_tag_lbl.name = "prop_tag_lbl"
		_tag_lbl.text = hover_label
		_tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(_tag_lbl, ThemeScript.FONT_META, ThemeScript.INK_ON_DARK)
		_tag_panel.add_child(_tag_lbl)
		add_child(_tag_panel)
		_position_hover_tag()

	func set_hover_text(txt: String) -> void:
		hover_label = txt
		if _tag_lbl != null:
			_tag_lbl.text = txt
			_position_hover_tag()

	func set_highlight_cue(active: bool) -> void:
		highlight_cue = active
		queue_redraw()

	func _position_hover_tag() -> void:
		if _tag_panel == null:
			return
		var min_sz: Vector2 = _tag_panel.get_combined_minimum_size()
		_tag_panel.size = min_sz
		_tag_panel.position = Vector2((size.x - min_sz.x) * 0.5, -min_sz.y - 8.0)

	func _on_mouse_entered() -> void:
		_hovered = true
		if _tag_panel != null and not hover_label.is_empty():
			_position_hover_tag()
			_tag_panel.visible = true
		_animate_lift(-3.0)
		queue_redraw()

	func _on_mouse_exited() -> void:
		_hovered = false
		if _tag_panel != null:
			_tag_panel.visible = false
		_animate_lift(0.0)
		queue_redraw()

	func _animate_lift(target: float) -> void:
		if _lift_tween != null and _lift_tween.is_valid():
			_lift_tween.kill()
		_lift_tween = create_tween()
		_lift_tween.set_trans(Tween.TRANS_CUBIC)
		_lift_tween.set_ease(Tween.EASE_OUT)
		_lift_tween.tween_method(_set_lift_y, _lift_y, target, 0.16)

	func _set_lift_y(v: float) -> void:
		_lift_y = v
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				prop_clicked.emit(prop_id)
				accept_event()

	func _rim_color() -> Color:
		if _hovered:
			return ThemeScript.BRASS_HOVER
		if highlight_cue:
			return ThemeScript.BRASS_PRIMARY
		return Color(0, 0, 0, 0)


class WallClockProp extends InteractivePropBase:
	var clock_minutes: int = 0
	var _display_minutes: float = 0.0
	var _glow_alpha: float = 0.0
	var _hand_tween: Tween
	var _glow_tween: Tween

	func _init() -> void:
		super._init("clock", "掛鐘")
		name = "WallClockProp"
		custom_minimum_size = Vector2(150, 150)
		size = Vector2(150, 150)

	func set_clock_minutes(minutes: int, label_text: String, animate: bool = false) -> void:
		var prev_min: float = _display_minutes
		clock_minutes = minutes
		set_hover_text(label_text)
		if animate and abs(float(minutes) - prev_min) > 0.1:
			if _hand_tween != null and _hand_tween.is_valid():
				_hand_tween.kill()
			_hand_tween = create_tween()
			_hand_tween.set_trans(Tween.TRANS_CUBIC)
			_hand_tween.set_ease(Tween.EASE_OUT)
			_hand_tween.tween_method(_set_display_minutes, prev_min, float(minutes), 0.48)
			_pulse_brass_glow()
		else:
			_display_minutes = float(minutes)
			queue_redraw()

	func _set_display_minutes(v: float) -> void:
		_display_minutes = v
		queue_redraw()

	func _pulse_brass_glow() -> void:
		if _glow_tween != null and _glow_tween.is_valid():
			_glow_tween.kill()
		_glow_alpha = 0.95
		_glow_tween = create_tween()
		_glow_tween.set_trans(Tween.TRANS_CUBIC)
		_glow_tween.set_ease(Tween.EASE_OUT)
		_glow_tween.tween_method(_set_glow_alpha, 0.95, 0.0, 0.9)

	func _set_glow_alpha(v: float) -> void:
		_glow_alpha = v
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5 + Vector2(0, _lift_y)
		var r: float = min(size.x, size.y) * 0.44
		draw_circle(c + Vector2(4, 7), r + 6.0, ThemeScript.SHADOW_SOFT)
		draw_circle(c, r + 6.0, ThemeScript.BRASS_SHADOW)
		draw_circle(c, r + 2.0, ThemeScript.BRASS_PRIMARY)
		if _glow_alpha > 0.01:
			draw_arc(c, r + 11.0, 0.0, TAU, 48, Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, _glow_alpha * 0.55), 7.0)
			draw_arc(c, r + 8.0, 0.0, TAU, 48, Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, _glow_alpha), 3.0)
		if _hovered or highlight_cue:
			draw_arc(c, r + 8.0, 0.0, TAU, 48, _rim_color(), 3.0)
		draw_circle(c, r - 6.0, ThemeScript.PAPER_LEDGER)
		draw_arc(c, r - 6.0, 0.0, TAU, 48, ThemeScript.INK_SECONDARY, 2.0)
		draw_arc(c, r - 12.0, 0.0, TAU, 48, ThemeScript.PAPER_BORDER, 1.0)

		for i in range(12):
			var ang: float = -PI * 0.5 + float(i) * (TAU / 12.0)
			var inner_r: float = r - (22.0 if i % 3 == 0 else 15.0)
			var outer_r: float = r - 9.0
			var width: float = 3.2 if i % 3 == 0 else 1.6
			draw_line(
				c + Vector2(cos(ang), sin(ang)) * inner_r,
				c + Vector2(cos(ang), sin(ang)) * outer_r,
				ThemeScript.INK_PRIMARY,
				width
			)

		var total_min: float = float(SimConst.DAY_START_HOUR * 60 + SimConst.DAY_START_MINUTE) + _display_minutes
		var min_ang: float = -PI * 0.5 + fmod(total_min, 60.0) / 60.0 * TAU
		var hr_ang: float = -PI * 0.5 + fmod(total_min / 60.0, 12.0) / 12.0 * TAU
		draw_line(c, c + Vector2(cos(hr_ang), sin(hr_ang)) * (r * 0.48), ThemeScript.INK_PRIMARY, 4.5)
		draw_line(c, c + Vector2(cos(min_ang), sin(min_ang)) * (r * 0.72), ThemeScript.INK_PRIMARY, 2.8)
		draw_circle(c, 5.5, ThemeScript.BRASS_SHADOW)
		draw_circle(c, 3.0, ThemeScript.INK_PRIMARY)


class EuropeMapProp extends InteractivePropBase:
	var is_zoomed: bool = false
	var _tex: Texture2D

	func _init(zoomed: bool = false) -> void:
		super._init("map", "歐洲地圖")
		name = "EuropeMapProp"
		is_zoomed = zoomed
		_tex = LoaderScript.load_texture_if_present("ART-04")
		if zoomed:
			custom_minimum_size = Vector2(960, 580)
			size = Vector2(960, 580)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			mouse_default_cursor_shape = Control.CURSOR_ARROW
		else:
			custom_minimum_size = Vector2(460, 290)
			size = Vector2(460, 290)

	func _draw() -> void:
		var oy: float = 0.0 if is_zoomed else _lift_y
		var frame_r := Rect2(0, oy, size.x, size.y)
		if not is_zoomed:
			draw_rect(Rect2(6, oy + 8, size.x, size.y), ThemeScript.SHADOW_SOFT, true)
		draw_rect(frame_r, ThemeScript.BG_WALNUT_DARK, true)
		draw_rect(frame_r.grow(-8.0), ThemeScript.BRASS_SHADOW, false, 2.0)
		var rim := _rim_color()
		if not is_zoomed and rim.a > 0.0:
			draw_rect(frame_r.grow(2.0), rim, false, 3.0)

		var map_r := frame_r.grow(-14.0)
		if _tex != null:
			draw_texture_rect(_tex, map_r, false)
			return

		draw_rect(map_r, ThemeScript.MAP_WATER, true)
		var mx: float = map_r.position.x
		var my: float = map_r.position.y
		var mw: float = map_r.size.x
		var mh: float = map_r.size.y

		var neighbor_west := PackedVector2Array([
			Vector2(mx, my + mh * 0.25),
			Vector2(mx + mw * 0.30, my + mh * 0.22),
			Vector2(mx + mw * 0.27, my + mh * 0.62),
			Vector2(mx + mw * 0.32, my + mh),
			Vector2(mx, my + mh),
		])
		draw_colored_polygon(neighbor_west, ThemeScript.MAP_NEIGHBOR)

		var neighbor_east := PackedVector2Array([
			Vector2(mx + mw * 0.64, my),
			Vector2(mx + mw, my),
			Vector2(mx + mw, my + mh),
			Vector2(mx + mw * 0.60, my + mh),
			Vector2(mx + mw * 0.68, my + mh * 0.56),
		])
		draw_colored_polygon(neighbor_east, ThemeScript.MAP_NEIGHBOR)

		var germany := PackedVector2Array([
			Vector2(mx + mw * 0.31, my + mh * 0.14),
			Vector2(mx + mw * 0.45, my + mh * 0.10),
			Vector2(mx + mw * 0.63, my + mh * 0.16),
			Vector2(mx + mw * 0.70, my + mh * 0.40),
			Vector2(mx + mw * 0.62, my + mh * 0.58),
			Vector2(mx + mw * 0.56, my + mh * 0.72),
			Vector2(mx + mw * 0.36, my + mh * 0.74),
			Vector2(mx + mw * 0.28, my + mh * 0.50),
			Vector2(mx + mw * 0.26, my + mh * 0.28),
		])
		draw_colored_polygon(germany, ThemeScript.MAP_LAND)
		draw_polyline(_close_poly(germany), ThemeScript.INK_SECONDARY, 2.0)

		var austria := PackedVector2Array([
			Vector2(mx + mw * 0.42, my + mh * 0.74),
			Vector2(mx + mw * 0.59, my + mh * 0.70),
			Vector2(mx + mw * 0.71, my + mh * 0.74),
			Vector2(mx + mw * 0.66, my + mh * 0.88),
			Vector2(mx + mw * 0.46, my + mh * 0.86),
		])
		draw_colored_polygon(austria, Color("#D6B69C"))
		draw_polyline(_close_poly(austria), ThemeScript.STAMP_REJECT, 2.0)

		var rhine := PackedVector2Array([
			Vector2(mx + mw * 0.31, my + mh * 0.24),
			Vector2(mx + mw * 0.30, my + mh * 0.42),
			Vector2(mx + mw * 0.35, my + mh * 0.62),
			Vector2(mx + mw * 0.38, my + mh * 0.74),
		])
		draw_polyline(rhine, ThemeScript.MAP_WATER.darkened(0.22), 2.5 if is_zoomed else 1.5)

		var berlin := Vector2(mx + mw * 0.54, my + mh * 0.34)
		var ruhr := Vector2(mx + mw * 0.32, my + mh * 0.41)
		var munich := Vector2(mx + mw * 0.48, my + mh * 0.68)
		var vienna := Vector2(mx + mw * 0.64, my + mh * 0.78)
		var konigsberg := Vector2(mx + mw * 0.76, my + mh * 0.16)

		draw_polyline(PackedVector2Array([ruhr, berlin, konigsberg]), ThemeScript.MAP_RAIL, 2.4 if is_zoomed else 1.6)
		draw_polyline(PackedVector2Array([berlin, munich, vienna]), ThemeScript.MAP_RAIL, 2.4 if is_zoomed else 1.6)
		draw_polyline(PackedVector2Array([ruhr, munich]), ThemeScript.MAP_RAIL, 1.8 if is_zoomed else 1.2)

		var pin_r: float = 8.0 if is_zoomed else 5.0
		draw_circle(berlin, pin_r + 2.0, ThemeScript.INK_PRIMARY)
		draw_circle(berlin, pin_r, ThemeScript.RED_PENCIL_LINE)
		draw_circle(ruhr, pin_r * 0.85, ThemeScript.BRASS_PRIMARY)
		draw_circle(munich, pin_r * 0.75, ThemeScript.BRASS_SHADOW)
		draw_circle(vienna, pin_r * 0.85, ThemeScript.STAMP_REJECT)

		var font: Font = ThemeScript.get_serif_bold_font() if is_zoomed else ThemeScript.get_serif_font()
		var fs: int = 18 if is_zoomed else 12
		draw_string(font, berlin + Vector2(10, 5), "柏林", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ThemeScript.INK_PRIMARY)
		draw_string(font, ruhr + Vector2(8, -8), "魯爾", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ThemeScript.INK_PRIMARY)
		draw_string(font, vienna + Vector2(8, 5), "維也納", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ThemeScript.STAMP_REJECT)

		if is_zoomed:
			draw_string(font, Vector2(mx + 22, my + 34), "1938 年早春　中歐鐵路與重工佈防圖", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ThemeScript.INK_PRIMARY)

		draw_rect(map_r, ThemeScript.INK_SECONDARY, false, 1.5)

	func _close_poly(pts: PackedVector2Array) -> PackedVector2Array:
		var out := pts.duplicate()
		if pts.size() > 0:
			out.append(pts[0])
		return out


class ArchiveCabinetProp extends InteractivePropBase:
	const DRAWERS: Array[String] = ["IND", "RAL", "BER", "WAR", "FIN"]

	func _init() -> void:
		super._init("archive", "卷宗櫃")
		name = "ArchiveCabinetProp"
		custom_minimum_size = Vector2(215, 455)
		size = Vector2(215, 455)

	func _draw() -> void:
		var oy: float = _lift_y * 0.5
		var w: float = size.x
		var h: float = size.y
		draw_rect(Rect2(10, oy + 12, w - 6, h - 8), ThemeScript.SHADOW_DEEP, true)

		var top_face := PackedVector2Array([
			Vector2(0, oy + 22),
			Vector2(38, oy),
			Vector2(w, oy),
			Vector2(w - 34, oy + 22),
		])
		draw_colored_polygon(top_face, ThemeScript.BG_WALNUT_LIGHT)
		draw_polyline(PackedVector2Array([top_face[0], top_face[1], top_face[2], top_face[3], top_face[0]]), ThemeScript.BG_WALNUT_DARK, 2.0)

		var front_r := Rect2(0, oy + 22, w - 34, h - 22)
		draw_rect(front_r, ThemeScript.BG_WALNUT_MID, true)
		draw_rect(front_r, ThemeScript.BG_WALNUT_DARK, false, 3.0)

		var side_face := PackedVector2Array([
			Vector2(w - 34, oy + 22),
			Vector2(w, oy),
			Vector2(w, h - 22 + oy),
			Vector2(w - 34, h + oy),
		])
		draw_colored_polygon(side_face, ThemeScript.BG_WALNUT_DARK)
		draw_polyline(PackedVector2Array([side_face[0], side_face[1], side_face[2], side_face[3], side_face[0]]), ThemeScript.BG_WALL_SHADOW, 2.0)

		var drawer_h: float = (front_r.size.y - 36.0) / float(DRAWERS.size())
		var font: Font = ThemeScript.get_typewriter_font()
		for i in range(DRAWERS.size()):
			var dr := Rect2(front_r.position.x + 12, front_r.position.y + 12 + float(i) * (drawer_h + 4.0), front_r.size.x - 24, drawer_h - 6.0)
			draw_rect(dr, ThemeScript.BG_WALNUT_DARK, true)
			draw_rect(dr.grow(-2.0), ThemeScript.BG_WALNUT_MID.lightened(0.05), true)
			draw_rect(dr, ThemeScript.BRASS_SHADOW if (i == 0 and highlight_cue) else ThemeScript.BG_WALL_SHADOW, false, 2.0)

			var plate_r := Rect2(dr.get_center().x - 38, dr.position.y + 10, 76, 24)
			draw_rect(plate_r, ThemeScript.BRASS_PRIMARY if (i == 0 and highlight_cue) else ThemeScript.BRASS_SHADOW, true)
			draw_rect(plate_r.grow(-3.0), ThemeScript.PAPER_LEDGER, true)
			draw_string(font, Vector2(plate_r.position.x + 18, plate_r.position.y + 18), DRAWERS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ThemeScript.INK_PRIMARY)

			var handle_c := Vector2(dr.get_center().x, dr.end.y - 16)
			draw_rect(Rect2(handle_c.x - 24, handle_c.y - 5, 48, 10), ThemeScript.BRASS_PRIMARY, true)
			draw_rect(Rect2(handle_c.x - 18, handle_c.y - 2, 36, 4), ThemeScript.BG_WALNUT_DARK, true)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(front_r.grow(2.0), rim, false, 3.0)


class TallWindowProp extends InteractivePropBase:
	func _init() -> void:
		super._init("window", "高窗")
		name = "TallWindowProp"
		custom_minimum_size = Vector2(340, 580)
		size = Vector2(340, 580)

	func _draw() -> void:
		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(Rect2(0, 0, size.x, size.y), rim, false, 3.0)


class NoticeBoardProp extends InteractivePropBase:
	var _notices: Array = []

	func _init() -> void:
		super._init("notice_board", "通告欄")
		name = "NoticeBoardProp"
		custom_minimum_size = Vector2(340, 310)
		size = Vector2(340, 310)

	func set_notices(items: Array) -> void:
		_notices = items.duplicate(true)
		queue_redraw()

	func _draw() -> void:
		var oy: float = _lift_y * 0.5
		var frame_r := Rect2(0, oy, size.x, size.y)
		draw_rect(Rect2(8, oy + 10, size.x, size.y), ThemeScript.SHADOW_DEEP, true)
		draw_rect(frame_r, ThemeScript.BG_WALNUT_DARK, true)
		var cork_r := frame_r.grow(-16.0)
		draw_rect(cork_r, Color("#6E543B"), true)
		draw_rect(cork_r, ThemeScript.BRASS_SHADOW, false, 2.0)

		for y in range(int(cork_r.position.y) + 18, int(cork_r.end.y) - 10, 26):
			draw_line(Vector2(cork_r.position.x + 8, float(y)), Vector2(cork_r.end.x - 8, float(y)), Color(0.32, 0.23, 0.16, 0.22), 1.0)

		var slots: Array[Rect2] = [
			Rect2(cork_r.position.x + 18, cork_r.position.y + 22, 128, 108),
			Rect2(cork_r.position.x + 162, cork_r.position.y + 28, 124, 98),
			Rect2(cork_r.position.x + 28, cork_r.position.y + 146, 126, 104),
			Rect2(cork_r.position.x + 166, cork_r.position.y + 142, 122, 110),
		]
		var font: Font = ThemeScript.get_serif_font()
		var count: int = min(_notices.size(), slots.size())
		for i in range(count):
			var n: Dictionary = _notices[i]
			var tone: String = str(n.get("tone", "cream"))
			var nr: Rect2 = slots[i]
			var bg: Color = ThemeScript.PAPER_DOC
			var border: Color = ThemeScript.PAPER_BORDER
			var pin: Color = ThemeScript.BRASS_PRIMARY
			if tone == "red":
				bg = ThemeScript.PAPER_LEDGER
				border = ThemeScript.RED_PENCIL_LINE
				pin = ThemeScript.RED_PENCIL_LINE
			elif tone == "telegram":
				bg = ThemeScript.PAPER_NOTE_YELLOW
				border = ThemeScript.BRASS_SHADOW
				pin = ThemeScript.STAMP_REJECT
			draw_rect(Rect2(nr.position + Vector2(3, 4), nr.size), ThemeScript.SHADOW_SOFT, true)
			draw_rect(nr, bg, true)
			draw_rect(nr, border, false, 2.5 if tone == "red" else 1.5)
			draw_circle(Vector2(nr.get_center().x, nr.position.y + 9), 5.0, pin)
			var short_title: String = str(n.get("short_label", "通告"))
			draw_string(font, Vector2(nr.position.x + 12, nr.position.y + 34), short_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ThemeScript.INK_PRIMARY)
			for ln in range(3):
				draw_line(
					Vector2(nr.position.x + 12, nr.position.y + 52 + float(ln) * 14),
					Vector2(nr.end.x - 16, nr.position.y + 52 + float(ln) * 14),
					ThemeScript.INK_MUTED,
					1.6
				)
			if tone == "red":
				draw_rect(Rect2(nr.end.x - 36, nr.end.y - 24, 24, 14), ThemeScript.RED_PENCIL_LINE, false, 2.0)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(frame_r.grow(2.0), rim, false, 3.0)


class PhoneMemoProp extends InteractivePropBase:
	var _memo_count: int = 0
	var _unread_pulse: bool = false
	var _pulse_alpha: float = 0.0
	var _pulse_tween: Tween

	func _init() -> void:
		super._init("phone_memo", "通話備忘")
		name = "PhoneMemoProp"
		custom_minimum_size = Vector2(246, 126)
		size = Vector2(246, 126)

	func set_memo_count(count: int) -> void:
		_memo_count = count
		queue_redraw()

	func set_unread_highlight(active: bool) -> void:
		if _unread_pulse == active:
			return
		_unread_pulse = active
		if _pulse_tween != null and _pulse_tween.is_valid():
			_pulse_tween.kill()
		if active:
			_pulse_alpha = 0.9
			_pulse_tween = create_tween()
			_pulse_tween.set_loops()
			_pulse_tween.set_trans(Tween.TRANS_SINE)
			_pulse_tween.set_ease(Tween.EASE_IN_OUT)
			_pulse_tween.tween_method(_set_pulse_alpha, 0.25, 1.0, 0.65)
			_pulse_tween.tween_method(_set_pulse_alpha, 1.0, 0.25, 0.65)
		else:
			_pulse_alpha = 0.0
		queue_redraw()

	func _set_pulse_alpha(v: float) -> void:
		_pulse_alpha = v
		queue_redraw()

	func _draw() -> void:
		var oy: float = _lift_y
		var tl := Vector2(18, 16 + oy)
		var tr := Vector2(size.x - 14, 16 + oy)
		var br := Vector2(size.x - 4, size.y - 10 + oy)
		var bl := Vector2(8, size.y - 10 + oy)
		draw_colored_polygon(PackedVector2Array([tl + Vector2(5, 6), tr + Vector2(5, 6), br + Vector2(5, 6), bl + Vector2(5, 6)]), ThemeScript.SHADOW_DEEP)
		draw_colored_polygon(PackedVector2Array([tl, tr, br, bl]), ThemeScript.PAPER_NOTE_YELLOW)
		draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), ThemeScript.BRASS_SHADOW, 1.5)
		draw_rect(Rect2(tl.x + 84, tl.y - 6, 54, 16), ThemeScript.BRASS_PRIMARY, true)
		var font: Font = ThemeScript.get_serif_bold_font()
		draw_string(font, tl + Vector2(16, 30), "通話備忘", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ThemeScript.INK_PRIMARY)
		var lines: int = min(3, max(1, _memo_count))
		var line_col: Color = ThemeScript.INK_SECONDARY if _memo_count > 0 else ThemeScript.INK_MUTED
		for i in range(lines):
			var fy: float = 0.44 + float(i) * 0.18
			draw_line(tl.lerp(bl, fy) + Vector2(16, 0), tr.lerp(br, fy) + Vector2(-20 - float(i % 2) * 28, 0), line_col, 2.0)
		if _unread_pulse:
			var glow := ThemeScript.BRASS_HOVER
			glow.a = _pulse_alpha
			draw_polyline(PackedVector2Array([tl + Vector2(-3, -3), tr + Vector2(3, -3), br + Vector2(3, 3), bl + Vector2(-3, 3), tl + Vector2(-3, -3)]), glow, 4.0)
			draw_circle(tr + Vector2(-18, 18), 6.0, Color(ThemeScript.RED_PENCIL_LINE.r, ThemeScript.RED_PENCIL_LINE.g, ThemeScript.RED_PENCIL_LINE.b, _pulse_alpha))
		var rim := _rim_color()
		if rim.a > 0.0:
			draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), rim, 3.0)


class MartinBriefNoteProp extends InteractivePropBase:
	func _init() -> void:
		super._init("martin_brief_note", "馬丁便條")
		name = "DeskMartinBriefNote"
		custom_minimum_size = Vector2(216, 134)
		size = Vector2(216, 134)

	func _draw() -> void:
		var oy: float = _lift_y
		var fold: float = 20.0
		var tl := Vector2(14, 16 + oy)
		var tr := Vector2(size.x - 14, 12 + oy)
		var br_top := Vector2(size.x - 10, size.y - 12 - fold + oy)
		var br_bot := Vector2(size.x - 10 - fold, size.y - 12 + oy)
		var bl := Vector2(10, size.y - 10 + oy)
		var note_poly := PackedVector2Array([tl, tr, br_top, br_bot, bl])
		var shadow_poly := PackedVector2Array([
			tl + Vector2(6, 7),
			tr + Vector2(6, 7),
			br_top + Vector2(6, 7),
			br_bot + Vector2(6, 7),
			bl + Vector2(6, 7),
		])
		draw_colored_polygon(shadow_poly, ThemeScript.SHADOW_DEEP)
		draw_colored_polygon(note_poly, ThemeScript.PAPER_NOTE_YELLOW)
		draw_polyline(PackedVector2Array([tl, tr, br_top, br_bot, bl, tl]), ThemeScript.BRASS_SHADOW, 2.0)

		var corner_inner := Vector2(br_bot.x, br_top.y)
		draw_colored_polygon(PackedVector2Array([br_top, br_bot, corner_inner]), ThemeScript.PAPER_NOTE_YELLOW.darkened(0.18))
		draw_polyline(PackedVector2Array([br_top, corner_inner, br_bot]), ThemeScript.BRASS_SHADOW, 1.5)

		var pin_center := Vector2((tl.x + tr.x) * 0.5, tl.y - 1.0)
		draw_circle(pin_center + Vector2(2, 3), 8.0, ThemeScript.SHADOW_DEEP)
		draw_circle(pin_center, 8.0, ThemeScript.RED_PENCIL_LINE)
		draw_circle(pin_center, 8.0, ThemeScript.BRASS_PRIMARY, false, 1.5)
		draw_circle(pin_center + Vector2(-2.2, -2.2), 2.5, Color("#F0D9C8"))

		var font: Font = ThemeScript.get_serif_bold_font()
		draw_string(font, tl + Vector2(16, 36), "馬丁便條", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ThemeScript.INK_PRIMARY)
		for i in range(3):
			var ly: float = 56.0 + float(i) * 18.0
			var line_end: float = tr.x - 24.0 - float(i % 2) * 26.0
			draw_line(Vector2(tl.x + 16.0, tl.y + ly), Vector2(line_end, tl.y + ly), ThemeScript.INK_SECONDARY, 2.0)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_polyline(PackedVector2Array([tl, tr, br_top, br_bot, bl, tl]), rim, 3.0)


class PocketWatchProp extends InteractivePropBase:
	var clock_minutes: int = 0
	var _display_minutes: float = 0.0
	var _glow_alpha: float = 0.0
	var _hand_tween: Tween
	var _glow_tween: Tween

	func _init() -> void:
		super._init("pocket_watch", "金殼懷錶")
		name = "PocketWatchProp"
		custom_minimum_size = Vector2(156, 168)
		size = Vector2(156, 168)

	func set_clock_minutes(minutes: int, label_text: String, animate: bool = false) -> void:
		var prev_min: float = _display_minutes
		clock_minutes = minutes
		set_hover_text(label_text)
		if animate and abs(float(minutes) - prev_min) > 0.1:
			if _hand_tween != null and _hand_tween.is_valid():
				_hand_tween.kill()
			_hand_tween = create_tween()
			_hand_tween.set_trans(Tween.TRANS_CUBIC)
			_hand_tween.set_ease(Tween.EASE_OUT)
			_hand_tween.tween_method(_set_display_minutes, prev_min, float(minutes), 0.48)
			_pulse_brass_glow()
		else:
			_display_minutes = float(minutes)
			queue_redraw()

	func _set_display_minutes(v: float) -> void:
		_display_minutes = v
		queue_redraw()

	func _pulse_brass_glow() -> void:
		if _glow_tween != null and _glow_tween.is_valid():
			_glow_tween.kill()
		_glow_alpha = 0.95
		_glow_tween = create_tween()
		_glow_tween.set_trans(Tween.TRANS_CUBIC)
		_glow_tween.set_ease(Tween.EASE_OUT)
		_glow_tween.tween_method(_set_glow_alpha, 0.95, 0.0, 0.9)

	func _set_glow_alpha(v: float) -> void:
		_glow_alpha = v
		queue_redraw()

	func _draw() -> void:
		var oy: float = _lift_y
		var c := Vector2(size.x * 0.5, size.y * 0.58 + oy)
		var r: float = 54.0

		var chain_pts := PackedVector2Array([
			Vector2(c.x, c.y - r - 24.0),
			Vector2(c.x + 28.0, c.y - r - 30.0),
			Vector2(c.x + 56.0, c.y - r - 12.0),
			Vector2(c.x + 68.0, c.y - 12.0),
			Vector2(c.x + 60.0, c.y + 34.0),
		])
		draw_polyline(chain_pts, ThemeScript.BRASS_SHADOW, 4.5)
		draw_polyline(chain_pts, ThemeScript.BRASS_HOVER, 2.0)
		for i in range(chain_pts.size()):
			draw_circle(chain_pts[i], 3.2, ThemeScript.BRASS_PRIMARY)

		draw_circle(c + Vector2(6, 9), r + 8.0, ThemeScript.SHADOW_DEEP)

		var ring_c := Vector2(c.x, c.y - r - 22.0)
		draw_arc(ring_c, 13.0, 0.0, TAU, 24, ThemeScript.BRASS_SHADOW, 5.0)
		draw_arc(ring_c, 13.0, 0.0, TAU, 24, ThemeScript.BRASS_HOVER, 2.6)
		draw_rect(Rect2(c.x - 9.0, c.y - r - 14.0, 18.0, 12.0), ThemeScript.BRASS_PRIMARY, true)
		draw_rect(Rect2(c.x - 9.0, c.y - r - 14.0, 18.0, 12.0), ThemeScript.BRASS_SHADOW, false, 1.5)
		draw_rect(Rect2(c.x - 11.0, c.y - r - 18.0, 22.0, 5.0), ThemeScript.BRASS_HOVER, true)

		draw_circle(c, r + 7.0, ThemeScript.BRASS_SHADOW)
		draw_circle(c, r + 4.0, ThemeScript.BRASS_PRIMARY)
		draw_arc(c, r + 4.0, -PI * 0.85, -PI * 0.15, 24, ThemeScript.BRASS_HOVER, 2.4)
		if _glow_alpha > 0.01:
			draw_arc(c, r + 13.0, 0.0, TAU, 40, Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, _glow_alpha * 0.55), 6.5)
			draw_arc(c, r + 10.0, 0.0, TAU, 40, Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, _glow_alpha), 3.0)
		if _hovered or highlight_cue:
			draw_arc(c, r + 10.0, 0.0, TAU, 40, _rim_color(), 3.2)

		draw_circle(c, r - 4.0, ThemeScript.PAPER_LEDGER)
		draw_arc(c, r - 4.0, 0.0, TAU, 40, ThemeScript.INK_SECONDARY, 1.8)
		draw_arc(c, r - 9.0, 0.0, TAU, 40, ThemeScript.PAPER_BORDER, 1.0)

		for i in range(12):
			var ang: float = -PI * 0.5 + float(i) * (TAU / 12.0)
			var inner_r: float = r - (16.0 if i % 3 == 0 else 11.0)
			var outer_r: float = r - 6.0
			var width: float = 2.8 if i % 3 == 0 else 1.4
			draw_line(
				c + Vector2(cos(ang), sin(ang)) * inner_r,
				c + Vector2(cos(ang), sin(ang)) * outer_r,
				ThemeScript.INK_PRIMARY,
				width
			)

		var total_min: float = float(SimConst.DAY_START_HOUR * 60 + SimConst.DAY_START_MINUTE) + _display_minutes
		var min_ang: float = -PI * 0.5 + fmod(total_min, 60.0) / 60.0 * TAU
		var hr_ang: float = -PI * 0.5 + fmod(total_min / 60.0, 12.0) / 12.0 * TAU
		draw_line(c, c + Vector2(cos(hr_ang), sin(hr_ang)) * (r * 0.46), ThemeScript.INK_PRIMARY, 4.0)
		draw_line(c, c + Vector2(cos(min_ang), sin(min_ang)) * (r * 0.68), ThemeScript.INK_PRIMARY, 2.4)
		draw_circle(c, 4.5, ThemeScript.BRASS_SHADOW)
		draw_circle(c, 2.4, ThemeScript.INK_PRIMARY)

		var sub_c := Vector2(c.x, c.y + 20.0)
		draw_arc(sub_c, 10.0, 0.0, TAU, 20, ThemeScript.PAPER_BORDER, 1.0)
		draw_circle(sub_c, 1.5, ThemeScript.INK_SECONDARY)


class MiniClockBadgeIcon extends Control:
	var _display_minutes: float = 0.0
	var _hand_tween: Tween

	func _init() -> void:
		name = "MiniClockBadgeIcon"
		custom_minimum_size = Vector2(30, 30)
		size = Vector2(30, 30)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func animate_minutes(from_min: int, to_min: int) -> void:
		if _hand_tween != null and _hand_tween.is_valid():
			_hand_tween.kill()
		_display_minutes = float(from_min)
		_hand_tween = create_tween()
		_hand_tween.set_trans(Tween.TRANS_CUBIC)
		_hand_tween.set_ease(Tween.EASE_OUT)
		_hand_tween.tween_method(_set_display_minutes, float(from_min), float(to_min), 0.52)

	func _set_display_minutes(v: float) -> void:
		_display_minutes = v
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r: float = 12.5
		draw_circle(c, r + 1.5, ThemeScript.BRASS_HOVER)
		draw_circle(c, r - 1.0, ThemeScript.PAPER_LEDGER)
		for i in range(12):
			if i % 3 != 0:
				continue
			var ang: float = -PI * 0.5 + float(i) * (TAU / 12.0)
			draw_line(
				c + Vector2(cos(ang), sin(ang)) * (r - 4.5),
				c + Vector2(cos(ang), sin(ang)) * (r - 2.0),
				ThemeScript.INK_PRIMARY,
				1.6
			)
		var total_min: float = float(SimConst.DAY_START_HOUR * 60 + SimConst.DAY_START_MINUTE) + _display_minutes
		var min_ang: float = -PI * 0.5 + fmod(total_min, 60.0) / 60.0 * TAU
		var hr_ang: float = -PI * 0.5 + fmod(total_min / 60.0, 12.0) / 12.0 * TAU
		draw_line(c, c + Vector2(cos(hr_ang), sin(hr_ang)) * (r * 0.45), ThemeScript.INK_PRIMARY, 2.2)
		draw_line(c, c + Vector2(cos(min_ang), sin(min_ang)) * (r * 0.68), ThemeScript.RED_PENCIL_LINE, 1.8)
		draw_circle(c, 2.0, ThemeScript.BRASS_SHADOW)


class FamilyPhotoProp extends InteractivePropBase:
	func _init() -> void:
		super._init("family_photo", "全家福相架")
		name = "FamilyPhotoProp"
		custom_minimum_size = Vector2(204, 184)
		size = Vector2(204, 184)

	func _draw() -> void:
		var oy: float = _lift_y
		var frame_r := Rect2(20, 14 + oy, size.x - 40, size.y - 30)
		draw_colored_polygon(PackedVector2Array([
			Vector2(frame_r.position.x + 12, frame_r.end.y + 4),
			Vector2(frame_r.end.x + 18, frame_r.end.y + 10),
			Vector2(frame_r.end.x + 8, frame_r.position.y + 18),
			Vector2(frame_r.position.x + 16, frame_r.position.y + 18),
		]), ThemeScript.SHADOW_DEEP)
		draw_rect(frame_r, Color("#9EA19E"), true)
		draw_rect(frame_r, Color("#5F625E"), false, 3.0)
		draw_rect(frame_r.grow(-7.0), Color("#CFD1CC"), false, 2.0)
		var inner := frame_r.grow(-13.0)
		draw_rect(inner, Color("#D7D3C9"), true)
		var cx: float = inner.get_center().x
		var bot: float = inner.end.y
		var dark_sil := Color("#35322F")
		var mid_sil := Color("#534F4B")
		draw_circle(Vector2(cx - 26, bot - 86), 14.0, dark_sil)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 52, bot), Vector2(cx - 46, bot - 56), Vector2(cx - 6, bot - 56), Vector2(cx - 2, bot)
		]), dark_sil)
		draw_circle(Vector2(cx + 24, bot - 80), 13.0, mid_sil)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx + 2, bot), Vector2(cx + 8, bot - 52), Vector2(cx + 42, bot - 52), Vector2(cx + 48, bot)
		]), mid_sil)
		draw_circle(Vector2(cx, bot - 56), 10.5, dark_sil)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 18, bot), Vector2(cx - 14, bot - 38), Vector2(cx + 14, bot - 38), Vector2(cx + 18, bot)
		]), Color("#6A6660"))
		draw_rect(inner, ThemeScript.INK_SECONDARY, false, 1.5)
		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(frame_r.grow(2.0), rim, false, 3.0)


class FamilyPhotoLargeCanvas extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(460, 360)
		size = Vector2(460, 360)

	func _draw() -> void:
		var frame_r := Rect2(Vector2.ZERO, size)
		draw_rect(frame_r, Color("#9EA19E"), true)
		draw_rect(frame_r, Color("#575A56"), false, 4.0)
		draw_rect(frame_r.grow(-12.0), Color("#D2D4CE"), false, 2.0)
		var inner := frame_r.grow(-22.0)
		draw_rect(inner, Color("#D8D3C7"), true)
		draw_rect(Rect2(inner.position.x, inner.position.y, inner.size.x, inner.size.y * 0.62), Color("#C7C1B5"), true)
		draw_rect(Rect2(inner.position.x + 28, inner.position.y + 24, 108, 124), Color("#B8B1A4"), false, 3.0)
		var cx: float = inner.get_center().x
		var bot: float = inner.end.y
		var sil_d := Color("#2F2C29")
		var sil_m := Color("#4C4844")
		draw_circle(Vector2(cx - 72, bot - 210), 34.0, sil_d)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 134, bot), Vector2(cx - 118, bot - 138), Vector2(cx - 24, bot - 138), Vector2(cx - 10, bot)
		]), sil_d)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 86, bot - 138), Vector2(cx - 58, bot - 138), Vector2(cx - 72, bot - 92)
		]), Color("#E2DDD2"))
		draw_circle(Vector2(cx + 68, bot - 196), 31.0, sil_m)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx + 10, bot), Vector2(cx + 22, bot - 130), Vector2(cx + 114, bot - 130), Vector2(cx + 128, bot)
		]), sil_m)
		draw_circle(Vector2(cx, bot - 132), 24.0, sil_d)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 46, bot), Vector2(cx - 34, bot - 88), Vector2(cx + 34, bot - 88), Vector2(cx + 46, bot)
		]), Color("#6A665E"))
		draw_rect(inner, ThemeScript.INK_SECONDARY, false, 2.0)


class RotaryPhoneProp extends InteractivePropBase:
	var _tex: Texture2D
	var _ringing: bool = false
	var _ring_phase: float = 0.0
	var _ring_banner_text: String = ""

	func _init() -> void:
		super._init("phone", "電話")
		name = "RotaryPhoneProp"
		custom_minimum_size = Vector2(240, 200)
		size = Vector2(240, 200)
		_tex = LoaderScript.load_texture_if_present("ART-05")

	func set_ringing(active: bool, banner_text: String = "") -> void:
		_ringing = active
		_ring_banner_text = banner_text
		set_process(active)
		if not active:
			_ring_phase = 0.0
			position.x = position.x
		queue_redraw()

	func is_ringing() -> bool:
		return _ringing

	func _process(delta: float) -> void:
		if not _ringing:
			return
		_ring_phase += delta * 18.0
		queue_redraw()

	func _draw() -> void:
		var ox: float = sin(_ring_phase) * 3.5 if _ringing else 0.0
		var oy: float = _lift_y + (abs(cos(_ring_phase)) * -2.0 if _ringing else 0.0)
		if _tex != null:
			draw_texture_rect(_tex, Rect2(ox, oy, size.x, size.y), false)
			var rim_t := _rim_color()
			if rim_t.a > 0.0:
				draw_rect(Rect2(ox, oy, size.x, size.y), rim_t, false, 3.0)
			if _ringing:
				_draw_ring_indicator(ox, oy)
			return

		var cx: float = size.x * 0.52 + ox
		var base_y: float = size.y * 0.80 + oy

		var cord := PackedVector2Array([
			Vector2(cx - 72, base_y - 38),
			Vector2(cx - 102, base_y - 8),
			Vector2(cx - 94, base_y + 18),
			Vector2(cx - 64, base_y + 16),
			Vector2(cx - 48, base_y + 2),
		])
		draw_polyline(cord, ThemeScript.BAKELITE_DARK, 7.0)

		draw_colored_polygon(_ellipse_pts(Vector2(cx + 8, base_y + 12), 88.0, 24.0, 24), ThemeScript.SHADOW_DEEP)

		var body := PackedVector2Array([
			Vector2(cx - 74, base_y + 6),
			Vector2(cx - 58, base_y - 72),
			Vector2(cx + 58, base_y - 72),
			Vector2(cx + 76, base_y + 6),
			Vector2(cx + 66, base_y + 22),
			Vector2(cx - 66, base_y + 22),
		])
		draw_colored_polygon(body, ThemeScript.BAKELITE_DARK)
		var front_slope := PackedVector2Array([
			Vector2(cx - 64, base_y - 54),
			Vector2(cx + 64, base_y - 54),
			Vector2(cx + 72, base_y + 4),
			Vector2(cx - 72, base_y + 4),
		])
		draw_colored_polygon(front_slope, ThemeScript.BAKELITE_MID)

		draw_rect(Rect2(cx - 38, base_y - 94, 14, 26), ThemeScript.BAKELITE_DARK, true)
		draw_rect(Rect2(cx + 24, base_y - 94, 14, 26), ThemeScript.BAKELITE_DARK, true)
		draw_rect(Rect2(cx - 40, base_y - 96, 18, 6), ThemeScript.BRASS_SHADOW, true)
		draw_rect(Rect2(cx + 22, base_y - 96, 18, 6), ThemeScript.BRASS_SHADOW, true)

		var handset_bar := PackedVector2Array([
			Vector2(cx - 96, base_y - 114),
			Vector2(cx - 48, base_y - 134),
			Vector2(cx + 48, base_y - 134),
			Vector2(cx + 96, base_y - 114),
			Vector2(cx + 88, base_y - 98),
			Vector2(cx + 42, base_y - 114),
			Vector2(cx - 42, base_y - 114),
			Vector2(cx - 88, base_y - 98),
		])
		draw_colored_polygon(handset_bar, ThemeScript.BAKELITE_DARK)
		draw_line(Vector2(cx - 42, base_y - 130), Vector2(cx + 42, base_y - 130), ThemeScript.BAKELITE_HIGHLIGHT, 4.0)
		draw_colored_polygon(_ellipse_pts(Vector2(cx - 84, base_y - 96), 24.0, 14.0, 18), ThemeScript.BAKELITE_MID)
		draw_colored_polygon(_ellipse_pts(Vector2(cx + 84, base_y - 96), 24.0, 14.0, 18), ThemeScript.BAKELITE_MID)

		var dial_c := Vector2(cx, base_y - 24)
		var dial_rx: float = 42.0
		var dial_ry: float = 28.0
		draw_colored_polygon(_ellipse_pts(dial_c, dial_rx + 5.0, dial_ry + 4.0, 28), ThemeScript.BRASS_SHADOW)
		draw_colored_polygon(_ellipse_pts(dial_c, dial_rx + 2.0, dial_ry + 1.5, 28), ThemeScript.BRASS_PRIMARY)
		draw_colored_polygon(_ellipse_pts(dial_c, dial_rx - 3.0, dial_ry - 2.0, 28), ThemeScript.PAPER_LEDGER)

		for i in range(10):
			var ang: float = deg_to_rad(135.0 + float(i) * 28.0)
			var hx: float = dial_c.x + cos(ang) * (dial_rx * 0.67)
			var hy: float = dial_c.y + sin(ang) * (dial_ry * 0.67)
			draw_colored_polygon(_ellipse_pts(Vector2(hx, hy), 5.6, 4.2, 12), ThemeScript.BAKELITE_DARK)

		draw_colored_polygon(_ellipse_pts(dial_c, 13.0, 9.5, 16), ThemeScript.BRASS_PRIMARY)
		draw_colored_polygon(_ellipse_pts(dial_c, 10.0, 7.0, 16), ThemeScript.PAPER_DOC)
		draw_line(dial_c + Vector2(22, 10), dial_c + Vector2(44, 18), ThemeScript.BRASS_HOVER, 4.0)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(Rect2(10, oy + 14, size.x - 16, size.y - 22), rim, false, 3.0)
		if _ringing:
			_draw_ring_indicator(ox, oy)

	func _draw_ring_indicator(ox: float, oy: float) -> void:
		var pulse: float = 0.5 + 0.5 * sin(_ring_phase * 0.7)
		var ring_col: Color = ThemeScript.RED_PENCIL_LINE.lerp(ThemeScript.BRASS_HOVER, pulse)
		var dot_pos := Vector2(size.x - 28.0 + ox, 24.0 + oy)
		draw_circle(dot_pos, 15.0 + pulse * 4.0, Color(ring_col.r, ring_col.g, ring_col.b, 0.35))
		draw_circle(dot_pos, 10.0, ring_col)
		draw_circle(dot_pos, 10.0, ThemeScript.INK_ON_DARK, false, 2.0)
		draw_arc(Vector2(size.x * 0.52 + ox, oy + 28.0), 66.0 + pulse * 6.0, deg_to_rad(200.0), deg_to_rad(245.0), 10, ring_col, 3.0)
		draw_arc(Vector2(size.x * 0.52 + ox, oy + 28.0), 66.0 + pulse * 6.0, deg_to_rad(295.0), deg_to_rad(340.0), 10, ring_col, 3.0)

	func _ellipse_pts(c: Vector2, rx: float, ry: float, segs: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in range(segs):
			var a: float = TAU * float(i) / float(segs)
			pts.append(Vector2(c.x + cos(a) * rx, c.y + sin(a) * ry))
		return pts


class MorningPaperProp extends InteractivePropBase:
	var _tex: Texture2D

	func _init() -> void:
		super._init("paper", "柏林晨報")
		name = "MorningPaperProp"
		custom_minimum_size = Vector2(360, 220)
		size = Vector2(360, 220)
		_tex = LoaderScript.load_texture_if_present("ART-03")

	func _draw() -> void:
		var oy: float = _lift_y
		var tl := Vector2(34, 24 + oy)
		var tr := Vector2(size.x - 24, 24 + oy)
		var br := Vector2(size.x - 4, size.y - 18 + oy)
		var bl := Vector2(10, size.y - 18 + oy)

		draw_colored_polygon(PackedVector2Array([tl + Vector2(8, 10), tr + Vector2(8, 10), br + Vector2(8, 10), bl + Vector2(8, 10)]), ThemeScript.SHADOW_DEEP)
		var back_sheet := PackedVector2Array([tl + Vector2(6, -6), tr + Vector2(8, -4), br + Vector2(6, 4), bl + Vector2(4, 2)])
		draw_colored_polygon(back_sheet, ThemeScript.PAPER_NEWSPAPER.darkened(0.14))
		draw_colored_polygon(PackedVector2Array([tl, tr, br, bl]), ThemeScript.PAPER_NEWSPAPER)
		draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), ThemeScript.PAPER_BORDER, 2.0)

		var l_head := tl.lerp(bl, 0.22)
		var r_head := tr.lerp(br, 0.22)
		draw_line(l_head + Vector2(18, -4), r_head + Vector2(-18, -4), ThemeScript.INK_PRIMARY, 3.0)
		draw_line(l_head + Vector2(18, 4), r_head + Vector2(-18, 4), ThemeScript.INK_PRIMARY, 1.5)
		var font: Font = ThemeScript.get_serif_bold_font()
		draw_string(font, tl + Vector2(82, 30), "柏林晨報", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ThemeScript.INK_PRIMARY)

		var crease_l := tl.lerp(bl, 0.56)
		var crease_r := tr.lerp(br, 0.56)
		draw_line(crease_l, crease_r, ThemeScript.PAPER_BORDER, 2.0)

		var col_top := tl.lerp(bl, 0.30)
		if _tex != null:
			draw_texture_rect(_tex, Rect2(col_top.x + 18, col_top.y, 140, 82), false)
		else:
			var img_r := Rect2(col_top.x + 18, col_top.y + 4, 140, 80)
			draw_rect(img_r, ThemeScript.PAPER_DOC.darkened(0.08), true)
			draw_rect(img_r, ThemeScript.INK_SECONDARY, false, 1.5)
			draw_rect(Rect2(img_r.position.x + 14, img_r.end.y - 34, 30, 34), ThemeScript.INK_SECONDARY, true)
			draw_rect(Rect2(img_r.position.x + 50, img_r.end.y - 52, 18, 52), ThemeScript.INK_PRIMARY, true)
			draw_rect(Rect2(img_r.position.x + 76, img_r.end.y - 44, 24, 44), ThemeScript.INK_SECONDARY, true)
			draw_rect(Rect2(img_r.position.x + 106, img_r.end.y - 62, 14, 62), ThemeScript.INK_PRIMARY, true)

		for row in range(8):
			var fy: float = 0.32 + float(row) * 0.08
			var p1 := tl.lerp(bl, fy)
			var p2 := tr.lerp(br, fy)
			if row < 5:
				draw_line(p1.lerp(p2, 0.56), p1.lerp(p2, 0.92), ThemeScript.INK_MUTED, 2.0)
			else:
				draw_line(p1.lerp(p2, 0.08), p1.lerp(p2, 0.46), ThemeScript.INK_MUTED, 2.0)
				draw_line(p1.lerp(p2, 0.56), p1.lerp(p2, 0.92), ThemeScript.INK_MUTED, 2.0)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), rim, 3.5)


class DocumentTrayProp extends InteractivePropBase:
	var doc_ids: Array[String] = []
	var is_outbox: bool = false

	func _init(p_id: String = "inbox", p_hover: String = "待審公文", outbox: bool = false) -> void:
		super._init(p_id, p_hover)
		is_outbox = outbox
		name = "StampedTrayProp" if outbox else "PendingTrayProp"
		custom_minimum_size = Vector2(340, 224)
		size = Vector2(340, 224)

	func set_documents(ids: Array[String]) -> void:
		doc_ids = ids.duplicate()
		queue_redraw()

	func _draw() -> void:
		var oy: float = _lift_y
		var tl := Vector2(22, 34 + oy)
		var tr := Vector2(size.x - 10, 34 + oy)
		var br := Vector2(size.x, size.y - 26 + oy)
		var bl := Vector2(12, size.y - 26 + oy)

		draw_colored_polygon(PackedVector2Array([tl + Vector2(6, 22), tr + Vector2(6, 22), br + Vector2(6, 24), bl + Vector2(6, 24)]), ThemeScript.SHADOW_DEEP)

		draw_colored_polygon(PackedVector2Array([tl, tr, br, bl]), ThemeScript.BG_WALNUT_DARK)
		draw_colored_polygon(PackedVector2Array([tl + Vector2(10, 8), tr + Vector2(-10, 8), br + Vector2(-12, -10), bl + Vector2(12, -10)]), ThemeScript.BG_WALNUT_DARK.darkened(0.22))

		var count: int = doc_ids.size()
		var font: Font = ThemeScript.get_typewriter_font()
		var zh_font: Font = ThemeScript.get_serif_bold_font()
		for i in range(count):
			var stack_off := Vector2(float(i) * -4.0, float(-i) * 14.0 - 6.0)
			var ftl := tl + Vector2(14, 14) + stack_off
			var ftr := tr + Vector2(-16, 14) + stack_off
			var fbr := br + Vector2(-18, -14) + stack_off
			var fbl := bl + Vector2(16, -14) + stack_off

			var fcol := ThemeScript.FOLDER_KRAFT if i % 2 == 0 else ThemeScript.FOLDER_KRAFT_DARK
			if is_outbox:
				fcol = fcol.darkened(0.08)
			draw_colored_polygon(PackedVector2Array([ftl, ftr, fbr, fbl]), fcol)
			draw_polyline(PackedVector2Array([ftl, ftr, fbr, fbl, ftl]), ThemeScript.INK_SECONDARY, 1.5)

			var inner_sheet := PackedVector2Array([
				ftl + Vector2(10, 10),
				ftr + Vector2(-10, 10),
				fbr + Vector2(-12, -16),
				fbl + Vector2(12, -16),
			])
			draw_colored_polygon(inner_sheet, ThemeScript.PAPER_DOC)

			var tab_x: float = ftl.x + (2.0 if i == 0 else 152.0)
			var tab_y: float = ftl.y - (48.0 if i == 0 else 18.0)
			var tab_r := Rect2(tab_x, tab_y, 146.0, 24.0)
			draw_rect(tab_r, fcol.lightened(0.08 if i == 0 else 0.02), true)
			draw_rect(tab_r, ThemeScript.INK_SECONDARY, false, 1.5)
			var short_id: String = doc_ids[i]
			draw_string(font, Vector2(tab_r.position.x + 6, tab_r.position.y + 17), short_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ThemeScript.INK_PRIMARY)

			if i == count - 1:
				for ln in range(3):
					var p1 := ftl.lerp(fbl, 0.36 + float(ln) * 0.16) + Vector2(20, 0)
					var p2 := ftr.lerp(fbr, 0.36 + float(ln) * 0.16) + Vector2(-24, 0)
					draw_line(p1, p2, ThemeScript.INK_MUTED, 2.0)

		var front_wall := PackedVector2Array([
			bl,
			br,
			br + Vector2(0, 26),
			bl + Vector2(0, 26),
		])
		draw_colored_polygon(front_wall, ThemeScript.BG_WALNUT_MID)
		draw_polyline(PackedVector2Array([front_wall[0], front_wall[1], front_wall[2], front_wall[3], front_wall[0]]), ThemeScript.BG_WALNUT_LIGHT, 2.0)
		var notch := Rect2((bl.x + br.x) * 0.5 - 32, bl.y, 64, 14)
		draw_rect(notch, ThemeScript.BG_WALNUT_DARK, true)

		var plaque := Rect2((bl.x + br.x) * 0.5 - 48, bl.y + 4, 96, 18)
		draw_rect(plaque, ThemeScript.BRASS_PRIMARY if highlight_cue else ThemeScript.BRASS_SHADOW, true)
		var tag_txt: String = "已批出件" if is_outbox else "待審收件"
		draw_string(zh_font, Vector2(plaque.position.x + 18, plaque.position.y + 14), tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ThemeScript.INK_PRIMARY)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_polyline(PackedVector2Array([tl, tr, br + Vector2(0, 26), bl + Vector2(0, 26), tl]), rim, 3.5)


class DeskLedgerBookProp extends InteractivePropBase:
	func _init() -> void:
		super._init("ledger", "總帳本")
		name = "DeskLedgerBookProp"
		custom_minimum_size = Vector2(230, 170)
		size = Vector2(230, 170)

	func _draw() -> void:
		var oy: float = _lift_y
		var tl := Vector2(18, 22 + oy)
		var tr := Vector2(size.x - 24, 22 + oy)
		var br := Vector2(size.x - 6, size.y - 30 + oy)
		var bl := Vector2(8, size.y - 30 + oy)

		draw_colored_polygon(PackedVector2Array([tl + Vector2(6, 20), tr + Vector2(6, 20), br + Vector2(6, 22), bl + Vector2(6, 22)]), ThemeScript.SHADOW_DEEP)

		var pages_front := PackedVector2Array([bl, br, br + Vector2(0, 22), bl + Vector2(0, 22)])
		draw_colored_polygon(pages_front, ThemeScript.PAPER_LEDGER.darkened(0.08))
		for py in range(4):
			var y_off: float = float(py + 1) * 4.5
			draw_line(bl + Vector2(0, y_off), br + Vector2(0, y_off), ThemeScript.PAPER_BORDER, 1.0)

		var cover := PackedVector2Array([tl, tr, br, bl])
		draw_colored_polygon(cover, Color("#3B221D"))
		draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), ThemeScript.BRASS_SHADOW, 2.5)
		draw_line(tl + Vector2(18, 0), bl + Vector2(18, 0), ThemeScript.BRASS_PRIMARY, 2.5)

		draw_colored_polygon(PackedVector2Array([tr, tr + Vector2(-22, 0), tr + Vector2(4, 22)]), ThemeScript.BRASS_PRIMARY)
		draw_colored_polygon(PackedVector2Array([br, br + Vector2(-22, 0), br + Vector2(-6, -22)]), ThemeScript.BRASS_PRIMARY)

		var plate := Rect2(tl.x + 48, tl.y + 38, 102, 34)
		draw_rect(plate, ThemeScript.BRASS_PRIMARY, true)
		draw_rect(plate.grow(-3.0), Color("#3B221D"), true)
		var font: Font = ThemeScript.get_serif_bold_font()
		draw_string(font, Vector2(plate.position.x + 12, plate.position.y + 23), "總務帳簿", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, ThemeScript.BRASS_HOVER)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_polyline(PackedVector2Array([tl, tr, br + Vector2(0, 22), bl + Vector2(0, 22), tl]), rim, 3.5)


class DeskDrawerProp extends InteractivePropBase:
	func _init() -> void:
		super._init("drawer", "桌下抽屜")
		name = "DeskDrawerProp"
		custom_minimum_size = Vector2(320, 74)
		size = Vector2(320, 74)

	func _draw() -> void:
		var r := Rect2(0, _lift_y * 0.3, size.x, size.y)
		draw_rect(r, ThemeScript.BG_WALNUT_MID.darkened(0.18), true)
		draw_rect(r, ThemeScript.BG_WALNUT_LIGHT, false, 2.0)
		draw_rect(r.grow(-8.0), ThemeScript.BG_WALNUT_DARK, false, 2.0)

		var cx: float = r.get_center().x
		var cy: float = r.get_center().y
		draw_rect(Rect2(cx - 32, cy - 11, 64, 22), ThemeScript.BRASS_SHADOW, true)
		draw_rect(Rect2(cx - 26, cy - 7, 52, 14), ThemeScript.BRASS_PRIMARY, true)
		draw_circle(Vector2(cx, cy - 1), 4.0, ThemeScript.BG_WALNUT_DARK)
		draw_rect(Rect2(cx - 1.5, cy, 3, 7), ThemeScript.BG_WALNUT_DARK, true)
		draw_arc(Vector2(cx - 88, cy + 4), 12.0, 0.0, TAU, 24, ThemeScript.BRASS_PRIMARY, 3.2)
		draw_arc(Vector2(cx + 88, cy + 4), 12.0, 0.0, TAU, 24, ThemeScript.BRASS_PRIMARY, 3.2)

		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(r, rim, false, 3.0)


class DrawerItemIcon extends Control:
	var item_id: String = ""
	var _tex: Texture2D = null

	func _init(p_item_id: String = "") -> void:
		item_id = p_item_id
		custom_minimum_size = Vector2(140, 88)
		size = Vector2(140, 88)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if p_item_id == "ITEM_PRICE_INDEX_1936":
			_tex = LoaderScript.load_texture_if_present("ITEM-PRICE-INDEX-1936")

	func _draw() -> void:
		if _tex != null:
			draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)
			return
		var cx: float = size.x * 0.5
		var cy: float = size.y * 0.5
		if item_id == "ITEM_ARCHIVE_BRASS_KEY":
			draw_circle(Vector2(cx - 26, cy - 2), 16.0, ThemeScript.BRASS_PRIMARY)
			draw_circle(Vector2(cx - 26, cy - 2), 16.0, ThemeScript.INK_PRIMARY, false, 2.0)
			draw_circle(Vector2(cx - 26, cy - 2), 6.5, Color("#2D2119"))
			draw_circle(Vector2(cx - 26, cy - 2), 6.5, ThemeScript.INK_PRIMARY, false, 1.5)
			draw_rect(Rect2(cx - 11, cy - 6, 48, 8), ThemeScript.BRASS_PRIMARY, true)
			draw_rect(Rect2(cx - 11, cy - 6, 48, 8), ThemeScript.INK_PRIMARY, false, 1.8)
			draw_rect(Rect2(cx + 21, cy + 2, 6, 11), ThemeScript.BRASS_SHADOW, true)
			draw_rect(Rect2(cx + 30, cy + 2, 7, 14), ThemeScript.BRASS_SHADOW, true)
			draw_line(Vector2(cx - 38, cy - 12), Vector2(cx - 46, cy + 12), ThemeScript.INK_MUTED, 1.5)
			draw_rect(Rect2(cx - 56, cy + 12, 24, 18), ThemeScript.PAPER_LEDGER, true)
			draw_rect(Rect2(cx - 56, cy + 12, 24, 18), ThemeScript.INK_SECONDARY, false, 1.5)
			draw_line(Vector2(cx - 51, cy + 19), Vector2(cx - 37, cy + 19), ThemeScript.INK_MUTED, 1.2)
			draw_line(Vector2(cx - 51, cy + 24), Vector2(cx - 41, cy + 24), ThemeScript.INK_MUTED, 1.2)
		elif item_id == "ITEM_WEIMAR_SLIDE_RULE":
			draw_rect(Rect2(cx - 56, cy - 13, 112, 26), ThemeScript.BRASS_PRIMARY, true)
			draw_rect(Rect2(cx - 56, cy - 13, 112, 26), ThemeScript.INK_PRIMARY, false, 2.0)
			draw_rect(Rect2(cx - 54, cy - 5, 108, 10), ThemeScript.PAPER_LEDGER, true)
			draw_rect(Rect2(cx - 54, cy - 5, 108, 10), ThemeScript.INK_SECONDARY, false, 1.2)
			for i in range(13):
				var tx: float = cx - 48.0 + float(i) * 8.0
				var tick_h: float = 5.0 if i % 4 == 0 else 3.0
				draw_line(Vector2(tx, cy - 13), Vector2(tx, cy - 13 + tick_h), ThemeScript.INK_PRIMARY, 1.2)
				draw_line(Vector2(tx, cy + 13), Vector2(tx, cy + 13 - tick_h), ThemeScript.INK_PRIMARY, 1.2)
			draw_rect(Rect2(cx + 2, cy - 17, 14, 34), Color(0.92, 0.88, 0.78, 0.28), true)
			draw_rect(Rect2(cx + 2, cy - 17, 14, 34), ThemeScript.BRASS_SHADOW, false, 2.0)
			draw_line(Vector2(cx + 9, cy - 16), Vector2(cx + 9, cy + 16), ThemeScript.STAMP_REJECT, 1.5)
		elif item_id == "ITEM_PRICE_INDEX_1936":
			var card := Rect2(cx - 54, cy - 32, 108, 64)
			draw_rect(Rect2(card.position + Vector2(4, 5), card.size), ThemeScript.SHADOW_DEEP, true)
			draw_rect(card, Color("#E7D8B0"), true)
			draw_rect(card, ThemeScript.INK_PRIMARY, false, 2.0)
			draw_rect(Rect2(card.position.x + 2, card.position.y + 12, card.size.x - 4, 4), ThemeScript.RED_PENCIL_LINE, true)
			draw_rect(Rect2(card.position.x + 2, card.position.y + 20, card.size.x - 4, 2), ThemeScript.STAMP_REDUCE, true)
			for row in range(4):
				var ly: float = card.position.y + 30.0 + float(row) * 8.0
				draw_line(Vector2(card.position.x + 8, ly), Vector2(card.end.x - 8, ly), ThemeScript.INK_MUTED, 1.2)
			draw_line(Vector2(card.position.x + 36, card.position.y + 24), Vector2(card.position.x + 36, card.end.y - 4), ThemeScript.STAMP_REDUCE, 1.2)
			draw_line(Vector2(card.position.x + 70, card.position.y + 24), Vector2(card.position.x + 70, card.end.y - 4), ThemeScript.STAMP_REDUCE, 1.2)
			draw_colored_polygon(PackedVector2Array([
				Vector2(card.end.x - 14, card.position.y),
				Vector2(card.end.x, card.position.y),
				Vector2(card.end.x, card.position.y + 14),
			]), Color("#C8B78D"))
			draw_line(Vector2(card.end.x - 14, card.position.y), Vector2(card.end.x, card.position.y + 14), ThemeScript.INK_SECONDARY, 1.5)
			var f: Font = ThemeScript.get_typewriter_font()
			draw_string(f, Vector2(card.position.x + 8, card.position.y + 10), "1936", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ThemeScript.INK_PRIMARY)
		elif item_id == "ITEM_HARTENSTEIN_MEMO_DRAFT":
			var sheet := Rect2(cx - 52, cy - 34, 104, 68)
			draw_rect(Rect2(sheet.position + Vector2(4, 5), sheet.size), ThemeScript.SHADOW_DEEP, true)
			draw_rect(sheet, Color("#EAE1CE"), true)
			draw_rect(sheet, ThemeScript.INK_PRIMARY, false, 2.0)
			draw_rect(sheet.grow(-6.0), Color("#B8AC94"), false, 1.2)
			draw_line(Vector2(sheet.position.x + 28, sheet.position.y + 14), Vector2(sheet.end.x - 28, sheet.position.y + 14), ThemeScript.INK_SECONDARY, 2.0)
			draw_line(Vector2(sheet.position.x + 38, sheet.position.y + 19), Vector2(sheet.end.x - 38, sheet.position.y + 19), ThemeScript.BRASS_SHADOW, 1.4)
			for row in range(3):
				var ly: float = sheet.position.y + 28.0 + float(row) * 8.0
				var right_trim: float = 14.0 if row == 2 else 10.0
				draw_line(Vector2(sheet.position.x + 12, ly), Vector2(sheet.end.x - right_trim, ly), ThemeScript.INK_MUTED, 1.3)
			var sig_pts := PackedVector2Array([
				Vector2(sheet.position.x + 14, sheet.end.y - 11),
				Vector2(sheet.position.x + 22, sheet.end.y - 17),
				Vector2(sheet.position.x + 28, sheet.end.y - 10),
				Vector2(sheet.position.x + 36, sheet.end.y - 15),
				Vector2(sheet.position.x + 48, sheet.end.y - 12),
			])
			draw_polyline(sig_pts, Color("#2F4C7A"), 2.0)
			var seal_c := Vector2(sheet.end.x - 20, sheet.end.y - 15)
			draw_circle(seal_c, 9.0, Color("#6A2220"))
			draw_circle(seal_c, 6.0, Color("#882E2B"))
			draw_arc(seal_c, 6.0, 0.0, TAU, 16, Color("#501816"), 1.4)
		elif item_id == "ITEM_WOLF_DIRECT_CARD":
			var card_w := Rect2(cx - 54, cy - 31, 108, 62)
			draw_rect(Rect2(card_w.position + Vector2(4, 5), card_w.size), ThemeScript.SHADOW_DEEP, true)
			draw_rect(card_w, Color("#C6CACD"), true)
			draw_rect(card_w, Color("#40454A"), false, 2.0)
			draw_rect(card_w.grow(-5.0), Color("#5B6166"), false, 1.2)
			var w_pts := PackedVector2Array([
				Vector2(card_w.end.x - 26, card_w.position.y + 11),
				Vector2(card_w.end.x - 22, card_w.position.y + 23),
				Vector2(card_w.end.x - 18, card_w.position.y + 15),
				Vector2(card_w.end.x - 14, card_w.position.y + 23),
				Vector2(card_w.end.x - 10, card_w.position.y + 11),
			])
			draw_polyline(w_pts, Color("#24292E"), 1.8)
			for row in range(3):
				var ly: float = card_w.position.y + 30.0 + float(row) * 9.0
				var x_end: float = card_w.end.x - (24.0 if row == 2 else 14.0)
				draw_line(Vector2(card_w.position.x + 14, ly), Vector2(x_end, ly), Color("#3E444A"), 1.6)
		elif item_id == "ITEM_ERICH_LIGHTER_1930":
			var body := Rect2(cx - 20, cy - 12, 40, 46)
			draw_rect(Rect2(body.position + Vector2(4, 5), body.size), ThemeScript.SHADOW_DEEP, true)
			draw_rect(body, Color("#C2C6C9"), true)
			draw_rect(Rect2(body.position.x, body.position.y, 14, body.size.y), Color("#D8DCDE"), true)
			draw_rect(Rect2(body.end.x - 10, body.position.y, 10, body.size.y), Color("#9AA0A6"), true)
			draw_rect(body, Color("#3B3F44"), false, 2.0)
			var cap := Rect2(cx - 20, cy - 28, 40, 16)
			draw_rect(Rect2(cap.position + Vector2(4, 5), cap.size), ThemeScript.SHADOW_DEEP, true)
			draw_rect(cap, Color("#CDD1D4"), true)
			draw_rect(cap, Color("#3B3F44"), false, 2.0)
			draw_rect(Rect2(cx + 18, cy - 16, 6, 8), ThemeScript.BRASS_PRIMARY, true)
			draw_rect(Rect2(cx + 18, cy - 16, 6, 8), Color("#3B3F44"), false, 1.4)
			var fl := ThemeScript.get_typewriter_font()
			draw_string(fl, Vector2(cx - 15, cy + 16), "1930", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#40464D"))
		else:
			draw_rect(Rect2(cx - 44, cy - 22, 88, 44), Color(0.18, 0.14, 0.11, 0.55), true)
			draw_rect(Rect2(cx - 44, cy - 22, 88, 44), ThemeScript.BRASS_SHADOW, false, 1.0)


class StampToolButton extends Button:
	signal stamp_clicked(stamp_id: String)
	signal stamp_drag_started(stamp_id: String, global_pos: Vector2)
	signal stamp_drag_moved(stamp_id: String, global_pos: Vector2)
	signal stamp_drag_released(stamp_id: String, global_pos: Vector2)

	var stamp_id: String = ""
	var ink_color: Color = ThemeScript.STAMP_APPROVE
	var display_word: String = ""
	var seal_word: String = ""
	var is_grey_pen: bool = false
	var _hovered_tool: bool = false
	var is_previewed: bool = false
	var _press_active: bool = false
	var _is_dragging: bool = false
	var _press_global_pos: Vector2 = Vector2.ZERO

	func set_previewed(active: bool) -> void:
		if is_previewed == active:
			return
		is_previewed = active
		queue_redraw()

	func _init(
		s_id: String = "",
		zh_lbl: String = "",
		seal_txt: String = "",
		col: Color = ThemeScript.STAMP_APPROVE,
		grey_pen: bool = false
	) -> void:
		stamp_id = s_id
		display_word = zh_lbl
		seal_word = seal_txt
		ink_color = col
		is_grey_pen = grey_pen
		name = "StampBtn_" + s_id
		text = ""
		flat = true
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		custom_minimum_size = Vector2(172, 96)
		mouse_entered.connect(func() -> void: _hovered_tool = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered_tool = false; queue_redraw())

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_press_active = true
					_is_dragging = false
					_press_global_pos = mb.global_position
					queue_redraw()
					accept_event()
				elif _press_active:
					_press_active = false
					if _is_dragging:
						_is_dragging = false
						stamp_drag_released.emit(stamp_id, mb.global_position)
					else:
						stamp_clicked.emit(stamp_id)
					queue_redraw()
					accept_event()
		elif event is InputEventMouseMotion and _press_active:
			var mm := event as InputEventMouseMotion
			if (not _is_dragging) and mm.global_position.distance_to(_press_global_pos) > 10.0:
				_is_dragging = true
				stamp_drag_started.emit(stamp_id, mm.global_position)
			elif _is_dragging:
				stamp_drag_moved.emit(stamp_id, mm.global_position)
			accept_event()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var lift: float = -4.0 if _hovered_tool else 0.0
		if _press_active and not _is_dragging:
			lift = 2.0

		var is_hi: bool = _hovered_tool or is_previewed
		var tray_r := Rect2(2, 6, w - 4, h - 8)
		draw_rect(tray_r, ThemeScript.BG_WALNUT_MID.lightened(0.08) if is_hi else ThemeScript.BG_WALNUT_DARK, true)
		draw_rect(tray_r, ThemeScript.BRASS_PRIMARY if is_hi else ThemeScript.BRASS_SHADOW, false, 3.5 if is_hi else 2.0)
		if is_hi:
			draw_rect(tray_r.grow(-3.0), ThemeScript.BRASS_HOVER, false, 1.5)

		var cx: float = w * 0.5
		var font: Font = ThemeScript.get_serif_bold_font()
		var seal_font: Font = ThemeScript.get_typewriter_font()
		if is_grey_pen:
			var shaft := PackedVector2Array([
				Vector2(cx - 56, 36 + lift),
				Vector2(cx + 32, 20 + lift),
				Vector2(cx + 36, 32 + lift),
				Vector2(cx - 52, 48 + lift),
			])
			draw_colored_polygon(shaft, ThemeScript.PEN_GREY_INK)
			draw_line(Vector2(cx - 56, 36 + lift), Vector2(cx + 32, 20 + lift), Color("#8B959C"), 2.0)
			var band := PackedVector2Array([
				Vector2(cx + 12, 23 + lift),
				Vector2(cx + 22, 21 + lift),
				Vector2(cx + 26, 34 + lift),
				Vector2(cx + 16, 36 + lift),
			])
			draw_colored_polygon(band, ThemeScript.BRASS_PRIMARY)
			var nib := PackedVector2Array([
				Vector2(cx + 32, 20 + lift),
				Vector2(cx + 60, 21 + lift),
				Vector2(cx + 36, 32 + lift),
			])
			draw_colored_polygon(nib, Color("#C4C8C5"))
			draw_line(Vector2(cx + 36, 26 + lift), Vector2(cx + 58, 21 + lift), ThemeScript.INK_PRIMARY, 1.5)
		else:
			var base_r := Rect2(cx - 56, 40 + lift, 112, 20)
			draw_rect(Rect2(base_r.position + Vector2(3, 4), base_r.size), ThemeScript.SHADOW_SOFT, true)
			draw_rect(base_r, ink_color, true)
			draw_rect(base_r, ThemeScript.INK_PRIMARY, false, 1.5)
			draw_rect(base_r.grow(-3.0), ThemeScript.INK_ON_DARK, false, 1.0)
			var sw: float = seal_font.get_string_size(seal_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			draw_string(seal_font, Vector2((w - sw) * 0.5, base_r.position.y + 14.0), seal_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ThemeScript.INK_ON_DARK)
			draw_rect(Rect2(cx - 46, 32 + lift, 92, 9), ThemeScript.BG_WALNUT_MID, true)
			draw_rect(Rect2(cx - 12, 22 + lift, 24, 11), ThemeScript.BRASS_PRIMARY, true)
			var handle := PackedVector2Array([
				Vector2(cx - 10, 22 + lift),
				Vector2(cx - 18, 11 + lift),
				Vector2(cx + 18, 11 + lift),
				Vector2(cx + 10, 22 + lift),
			])
			draw_colored_polygon(handle, Color("#6C442E"))
			draw_circle(Vector2(cx, 11 + lift), 11.0, Color("#7A4E34"))
			draw_arc(Vector2(cx, 11 + lift), 11.0, PI, TAU, 16, Color("#996A4D"), 2.0)

		var tw: float = font.get_string_size(display_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string(font, Vector2((w - tw) * 0.5, h - 13), display_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ThemeScript.INK_ON_DARK)


class StampDragGhost extends Control:
	var stamp_id: String = ""
	var zh_label: String = ""
	var seal_word: String = ""
	var ink_color: Color = ThemeScript.STAMP_APPROVE
	var is_grey_pen: bool = false

	func _init() -> void:
		name = "StampDragGhost"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(210, 108)
		visible = false
		z_index = 60

	func configure(s_id: String, zh_lbl: String, seal_txt: String, col: Color, grey_pen: bool) -> void:
		stamp_id = s_id
		zh_label = zh_lbl
		seal_word = seal_txt
		ink_color = col
		is_grey_pen = grey_pen
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var cx: float = w * 0.5
		var seal_r := Rect2(cx - 90, h - 60, 180, 50)
		var bg := Color(ThemeScript.PAPER_DOC.r, ThemeScript.PAPER_DOC.g, ThemeScript.PAPER_DOC.b, 0.84)
		var col := Color(ink_color.r, ink_color.g, ink_color.b, 0.90)
		draw_rect(Rect2(seal_r.position + Vector2(4, 5), seal_r.size), Color(0.09, 0.06, 0.04, 0.34), true)
		draw_rect(seal_r, bg, true)
		draw_rect(seal_r, col, false, 3.0)
		draw_rect(seal_r.grow(-5.0), col, false, 1.5)
		if is_grey_pen:
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 12, 16), Vector2(cx + 38, 6), Vector2(cx + 42, 18), Vector2(cx - 8, 28)
			]), Color(ThemeScript.PEN_GREY_INK.r, ThemeScript.PEN_GREY_INK.g, ThemeScript.PEN_GREY_INK.b, 0.88))
		else:
			draw_rect(Rect2(cx - 12, 26, 24, 22), Color(ThemeScript.BRASS_PRIMARY.r, ThemeScript.BRASS_PRIMARY.g, ThemeScript.BRASS_PRIMARY.b, 0.88), true)
			draw_circle(Vector2(cx, 20), 14.0, Color(0.48, 0.31, 0.20, 0.88))
		var font: Font = ThemeScript.get_typewriter_font()
		var zh_font: Font = ThemeScript.get_serif_bold_font()
		var sw: float = font.get_string_size(seal_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string(font, Vector2((w - sw) * 0.5, seal_r.position.y + 24), seal_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, col)
		var zw: float = zh_font.get_string_size(zh_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_string(zh_font, Vector2((w - zw) * 0.5, seal_r.position.y + 42), zh_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col)


class RedPencilButton extends Button:
	var active_mode: bool = false
	var _hovered_tool: bool = false

	func _init() -> void:
		name = "RedPencilBtn"
		text = ""
		flat = true
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		custom_minimum_size = Vector2(168, 92)
		mouse_entered.connect(func() -> void: _hovered_tool = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered_tool = false; queue_redraw())

	func set_active_mode(active: bool) -> void:
		active_mode = active
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var lift: float = -4.0 if (_hovered_tool or active_mode) else 0.0
		var tray_r := Rect2(2, 6, w - 4, h - 8)
		draw_rect(tray_r, Color("#401B18") if active_mode else (ThemeScript.BG_WALNUT_MID.lightened(0.08) if _hovered_tool else ThemeScript.BG_WALNUT_DARK), true)
		draw_rect(tray_r, ThemeScript.RED_PENCIL_LINE if active_mode else (ThemeScript.BRASS_PRIMARY if _hovered_tool else ThemeScript.BRASS_SHADOW), false, 3.5 if (_hovered_tool or active_mode) else 2.0)
		if _hovered_tool and not active_mode:
			draw_rect(tray_r.grow(-3.0), ThemeScript.BRASS_HOVER, false, 1.5)

		var cx: float = w * 0.5
		var body := PackedVector2Array([
			Vector2(cx - 56, 38 + lift),
			Vector2(cx + 30, 22 + lift),
			Vector2(cx + 34, 34 + lift),
			Vector2(cx - 52, 50 + lift),
		])
		draw_colored_polygon(body, ThemeScript.RED_PENCIL_LINE)
		draw_line(Vector2(cx - 56, 40 + lift), Vector2(cx + 30, 24 + lift), Color("#D6594D"), 2.0)
		var ferrule := PackedVector2Array([
			Vector2(cx - 64, 39 + lift),
			Vector2(cx - 54, 37 + lift),
			Vector2(cx - 50, 50 + lift),
			Vector2(cx - 60, 52 + lift),
		])
		draw_colored_polygon(ferrule, ThemeScript.BRASS_PRIMARY)
		var wood := PackedVector2Array([
			Vector2(cx + 30, 22 + lift),
			Vector2(cx + 58, 22 + lift),
			Vector2(cx + 34, 34 + lift),
		])
		draw_colored_polygon(wood, Color("#DFC498"))
		var tip := PackedVector2Array([
			Vector2(cx + 46, 22 + lift),
			Vector2(cx + 58, 22 + lift),
			Vector2(cx + 48, 27 + lift),
		])
		draw_colored_polygon(tip, ThemeScript.RED_PENCIL_LINE)

		var font: Font = ThemeScript.get_serif_bold_font()
		var lbl: String = "紅筆中" if active_mode else "紅鉛筆"
		var tw: float = font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		draw_string(font, Vector2((w - tw) * 0.5, h - 14), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, ThemeScript.INK_ON_DARK)


class PortraitSilhouette extends Control:
	const REF_INNER_W: float = 188.0
	const REF_INNER_H: float = 228.0

	var art_id: String = "PORTRAIT-01"
	var variant: String = "berg"
	var frameless_bust: bool = false
	var _tex: Texture2D

	func _init(p_art_id: String = "PORTRAIT-01", p_variant: String = "berg", p_size: Vector2 = Vector2(210, 250), p_frameless: bool = false) -> void:
		art_id = p_art_id
		variant = p_variant
		frameless_bust = p_frameless
		custom_minimum_size = p_size
		size = p_size
		_tex = LoaderScript.load_texture_if_present(art_id)

	func set_portrait(p_art_id: String, p_variant: String) -> void:
		art_id = p_art_id
		variant = p_variant
		_tex = LoaderScript.load_texture_if_present(art_id)
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var inner: Rect2 = r
		if frameless_bust:
			if _tex != null:
				draw_texture_rect(_tex, inner, false)
				return
			var bust_bg := Color("#DDD0B8")
			if variant == "klara":
				bust_bg = Color("#E3D5BE")
			elif variant == "georg":
				bust_bg = Color("#D6C9B2")
			elif variant == "erich" or variant == "erich_uniform":
				bust_bg = Color("#CFC6B6")
			elif variant == "hannah":
				bust_bg = Color("#D8C9B5")
			elif variant == "schmidt":
				bust_bg = Color("#CFC0A8")
			elif variant == "lehmann":
				bust_bg = Color("#CBD4CE")
			elif variant == "hartenstein":
				bust_bg = Color("#D1CDC4")
			elif variant == "lindner":
				bust_bg = Color("#CFC6B8")
			draw_rect(inner, Color(bust_bg.r, bust_bg.g, bust_bg.b, 0.94), true)
			draw_rect(inner, Color(ThemeScript.BRASS_PRIMARY.r, ThemeScript.BRASS_PRIMARY.g, ThemeScript.BRASS_PRIMARY.b, 0.65), false, 2.0)
			draw_line(Vector2(inner.position.x, inner.position.y), Vector2(inner.end.x, inner.position.y), Color(ThemeScript.BRASS_HOVER.r, ThemeScript.BRASS_HOVER.g, ThemeScript.BRASS_HOVER.b, 0.78), 3.0)
		else:
			var border_w: float = 2.0 if size.x < 140.0 else 3.0
			var inset_1: float = 4.0 if size.x < 140.0 else 7.0
			var inset_2: float = 7.0 if size.x < 140.0 else 11.0
			draw_rect(r, ThemeScript.PAPER_LEDGER, true)
			draw_rect(r, ThemeScript.BG_WALNUT_DARK, false, border_w)
			draw_rect(r.grow(-inset_1), ThemeScript.BRASS_SHADOW, false, 2.0)
			inner = r.grow(-inset_2)

			if _tex != null:
				draw_texture_rect(_tex, inner, false)
				return

			var bg_col := Color("#D6CBB4")
			if variant == "klara":
				bg_col = Color("#E1D6C0")
			elif variant == "georg":
				bg_col = Color("#D3C8B2")
			elif variant == "erich" or variant == "erich_uniform":
				bg_col = Color("#CFC8BA")
			elif variant == "hannah":
				bg_col = Color("#D8C9B5")
			elif variant == "schmidt":
				bg_col = Color("#CFC0A8")
			elif variant == "lehmann":
				bg_col = Color("#CBD4CE")
			elif variant == "lindner":
				bg_col = Color("#CFC6B8")
			draw_rect(inner, bg_col, true)

		var sc: float = min(inner.size.x / REF_INNER_W, inner.size.y / REF_INNER_H)
		var draw_w: float = REF_INNER_W * sc
		var draw_h: float = REF_INNER_H * sc
		var origin := Vector2(
			inner.position.x + (inner.size.x - draw_w) * 0.5,
			inner.end.y - draw_h
		)
		draw_set_transform(origin, 0.0, Vector2(sc, sc))

		var cx: float = REF_INNER_W * 0.5
		var bot: float = REF_INNER_H
		var sil := ThemeScript.INK_PRIMARY
		var charcoal_mid := Color("#4A443E")
		var charcoal_soft := Color("#6E665C")
		var chalk := Color("#EAE0C8")

		for stripe in range(0, int(REF_INNER_H), 14):
			var sy: float = float(stripe)
			draw_line(Vector2(0.0, sy), Vector2(REF_INNER_W, sy), Color(0.32, 0.27, 0.22, 0.08), 1.0)

		if variant == "berg":
			var shoulders := PackedVector2Array([
				Vector2(cx - 80, bot),
				Vector2(cx - 68, bot - 62),
				Vector2(cx - 26, bot - 86),
				Vector2(cx + 26, bot - 86),
				Vector2(cx + 68, bot - 62),
				Vector2(cx + 80, bot),
			])
			draw_colored_polygon(shoulders, sil)
			draw_rect(Rect2(cx - 24, bot - 104, 48, 26), sil, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 24, bot - 86),
				Vector2(cx - 8, bot - 86),
				Vector2(cx - 16, bot - 68),
			]), ThemeScript.BRASS_PRIMARY)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 24, bot - 86),
				Vector2(cx + 8, bot - 86),
				Vector2(cx + 16, bot - 68),
			]), ThemeScript.BRASS_PRIMARY)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 24, bot - 146),
				Vector2(cx - 18, bot - 182),
				Vector2(cx + 20, bot - 182),
				Vector2(cx + 24, bot - 146),
				Vector2(cx + 16, bot - 102),
				Vector2(cx - 16, bot - 102),
			]), sil)
			draw_line(Vector2(cx - 20, bot - 178), Vector2(cx + 20, bot - 178), ThemeScript.PAPER_BORDER, 2.5)
			draw_rect(Rect2(cx - 16, bot - 122, 32, 4), ThemeScript.PAPER_BORDER, true)
		elif variant == "martin":
			var shoulders_m := PackedVector2Array([
				Vector2(cx - 72, bot),
				Vector2(cx - 58, bot - 58),
				Vector2(cx - 22, bot - 80),
				Vector2(cx + 22, bot - 80),
				Vector2(cx + 58, bot - 58),
				Vector2(cx + 72, bot),
			])
			draw_colored_polygon(shoulders_m, sil)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 16, bot - 80),
				Vector2(cx + 16, bot - 80),
				Vector2(cx, bot - 36),
			]), ThemeScript.PAPER_LEDGER)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 5, bot - 72),
				Vector2(cx + 5, bot - 72),
				Vector2(cx + 7, bot - 42),
				Vector2(cx, bot - 34),
				Vector2(cx - 7, bot - 42),
			]), ThemeScript.STAMP_REDUCE)
			draw_circle(Vector2(cx, bot - 134), 34.0, sil)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 32, bot - 150),
				Vector2(cx - 24, bot - 174),
				Vector2(cx + 26, bot - 170),
				Vector2(cx + 32, bot - 144),
			]), sil)
			draw_arc(Vector2(cx - 13, bot - 136), 9.0, 0.0, TAU, 16, ThemeScript.PAPER_LEDGER, 2.2)
			draw_arc(Vector2(cx + 13, bot - 136), 9.0, 0.0, TAU, 16, ThemeScript.PAPER_LEDGER, 2.2)
			draw_line(Vector2(cx - 4, bot - 136), Vector2(cx + 4, bot - 136), ThemeScript.PAPER_LEDGER, 2.0)
		elif variant == "klara":
			var skin_k := Color("#8B8175")
			var skin_k_light := Color("#B8AC9B")
			for h_i in range(6):
				var hx: float = 16.0 + float(h_i) * 26.0
				draw_line(Vector2(hx, 14.0), Vector2(hx - 14.0, 74.0), Color(0.45, 0.39, 0.32, 0.14), 1.4)
			var cardigan := PackedVector2Array([
				Vector2(cx - 68, bot),
				Vector2(cx - 58, bot - 44),
				Vector2(cx - 40, bot - 68),
				Vector2(cx - 16, bot - 78),
				Vector2(cx + 16, bot - 78),
				Vector2(cx + 40, bot - 68),
				Vector2(cx + 58, bot - 44),
				Vector2(cx + 68, bot),
			])
			draw_colored_polygon(cardigan, charcoal_mid)
			var blouse := PackedVector2Array([
				Vector2(cx - 22, bot - 78),
				Vector2(cx + 22, bot - 78),
				Vector2(cx + 14, bot - 42),
				Vector2(cx, bot - 30),
				Vector2(cx - 14, bot - 42),
			])
			draw_colored_polygon(blouse, chalk)
			draw_arc(Vector2(cx - 13, bot - 72), 14.0, 0.15, PI * 0.95, 16, sil, 2.0)
			draw_arc(Vector2(cx + 13, bot - 72), 14.0, 0.05, PI * 0.85, 16, sil, 2.0)
			draw_circle(Vector2(cx, bot - 54), 5.0, ThemeScript.BRASS_PRIMARY)
			draw_circle(Vector2(cx, bot - 54), 2.5, ThemeScript.BRASS_HOVER)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 42, bot - 64),
				Vector2(cx - 28, bot - 64),
				Vector2(cx - 32, bot),
				Vector2(cx - 50, bot),
			]), sil)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 28, bot - 64),
				Vector2(cx + 42, bot - 64),
				Vector2(cx + 50, bot),
				Vector2(cx + 32, bot),
			]), sil)
			draw_rect(Rect2(cx - 11, bot - 106, 22, 34), skin_k, true)
			draw_circle(Vector2(cx + 30, bot - 130), 21.0, sil)
			draw_arc(Vector2(cx + 30, bot - 130), 16.0, -PI * 0.8, PI * 0.25, 16, charcoal_soft, 2.2)
			draw_circle(Vector2(cx - 2, bot - 144), 34.0, sil)
			draw_circle(Vector2(cx - 24, bot - 128), 6.0, skin_k)
			draw_circle(Vector2(cx + 20, bot - 128), 5.5, skin_k)
			var face_k := PackedVector2Array([
				Vector2(cx - 23, bot - 150),
				Vector2(cx - 21, bot - 122),
				Vector2(cx - 12, bot - 103),
				Vector2(cx - 1, bot - 97),
				Vector2(cx + 10, bot - 103),
				Vector2(cx + 19, bot - 122),
				Vector2(cx + 21, bot - 148),
			])
			draw_colored_polygon(face_k, skin_k_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 1, bot - 146),
				Vector2(cx + 21, bot - 148),
				Vector2(cx + 19, bot - 122),
				Vector2(cx + 10, bot - 103),
				Vector2(cx - 1, bot - 97),
			]), skin_k)
			var hair_wave := PackedVector2Array([
				Vector2(cx - 33, bot - 134),
				Vector2(cx - 32, bot - 166),
				Vector2(cx - 14, bot - 181),
				Vector2(cx + 16, bot - 179),
				Vector2(cx + 32, bot - 160),
				Vector2(cx + 34, bot - 130),
				Vector2(cx + 19, bot - 142),
				Vector2(cx - 3, bot - 154),
				Vector2(cx - 22, bot - 142),
			])
			draw_colored_polygon(hair_wave, sil)
			draw_line(Vector2(cx - 16, bot - 169), Vector2(cx + 14, bot - 167), charcoal_soft, 2.4)
			draw_line(Vector2(cx - 15, bot - 137), Vector2(cx - 6, bot - 138), sil, 1.8)
			draw_line(Vector2(cx + 4, bot - 138), Vector2(cx + 13, bot - 137), sil, 1.8)
			draw_line(Vector2(cx - 14, bot - 132), Vector2(cx - 7, bot - 132), sil, 2.0)
			draw_line(Vector2(cx + 5, bot - 132), Vector2(cx + 12, bot - 132), sil, 2.0)
			draw_line(Vector2(cx - 1, bot - 130), Vector2(cx - 2, bot - 119), Color("#635A50"), 1.6)
			draw_line(Vector2(cx - 6, bot - 111), Vector2(cx + 4, bot - 111), Color("#5E4B44"), 2.0)
			draw_circle(Vector2(cx - 23, bot - 119), 2.8, ThemeScript.BRASS_HOVER)
		elif variant == "georg":
			var skin_g := Color("#7E7367")
			var skin_g_light := Color("#A89C8C")
			for h_i in range(7):
				var hx: float = 12.0 + float(h_i) * 26.0
				draw_line(Vector2(hx, 24.0), Vector2(hx + 16.0, 96.0), Color(0.28, 0.24, 0.20, 0.14), 1.6)
			var jacket := PackedVector2Array([
				Vector2(cx - 84, bot),
				Vector2(cx - 76, bot - 60),
				Vector2(cx - 56, bot - 80),
				Vector2(cx - 24, bot - 88),
				Vector2(cx + 24, bot - 88),
				Vector2(cx + 56, bot - 80),
				Vector2(cx + 76, bot - 60),
				Vector2(cx + 84, bot),
			])
			draw_colored_polygon(jacket, sil)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 28, bot - 88),
				Vector2(cx + 28, bot - 88),
				Vector2(cx + 22, bot - 48),
				Vector2(cx - 22, bot - 48),
			]), charcoal_mid)
			draw_arc(Vector2(cx, bot - 78), 24.0, 0.0, PI, 20, chalk, 4.0)
			draw_arc(Vector2(cx, bot - 78), 24.0, 0.0, PI, 20, charcoal_soft, 1.8)
			draw_line(Vector2(cx - 48, bot - 42), Vector2(cx - 18, bot - 42), charcoal_soft, 2.0)
			draw_rect(Rect2(cx - 46, bot - 42, 26, 28), charcoal_mid, false, 1.8)
			draw_circle(Vector2(cx - 33, bot - 34), 2.5, ThemeScript.BRASS_SHADOW)
			draw_line(Vector2(cx, bot - 50), Vector2(cx, bot), charcoal_soft, 2.0)
			draw_circle(Vector2(cx + 10, bot - 34), 3.0, chalk)
			draw_circle(Vector2(cx + 10, bot - 14), 3.0, chalk)
			draw_rect(Rect2(cx - 17, bot - 108, 34, 28), skin_g, true)
			draw_circle(Vector2(cx - 29, bot - 134), 7.5, skin_g_light)
			draw_circle(Vector2(cx + 29, bot - 134), 7.5, skin_g)
			var face_g := PackedVector2Array([
				Vector2(cx - 27, bot - 154),
				Vector2(cx - 24, bot - 178),
				Vector2(cx - 10, bot - 188),
				Vector2(cx + 12, bot - 188),
				Vector2(cx + 25, bot - 178),
				Vector2(cx + 27, bot - 154),
				Vector2(cx + 24, bot - 110),
				Vector2(cx + 11, bot - 96),
				Vector2(cx - 11, bot - 96),
				Vector2(cx - 24, bot - 110),
			])
			draw_colored_polygon(face_g, skin_g_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx, bot - 188),
				Vector2(cx + 12, bot - 188),
				Vector2(cx + 25, bot - 178),
				Vector2(cx + 27, bot - 154),
				Vector2(cx + 24, bot - 110),
				Vector2(cx + 11, bot - 96),
				Vector2(cx, bot - 96),
			]), skin_g)
			var hair_g := PackedVector2Array([
				Vector2(cx - 30, bot - 146),
				Vector2(cx - 28, bot - 176),
				Vector2(cx - 14, bot - 191),
				Vector2(cx + 14, bot - 191),
				Vector2(cx + 28, bot - 176),
				Vector2(cx + 30, bot - 146),
				Vector2(cx + 24, bot - 158),
				Vector2(cx + 18, bot - 166),
				Vector2(cx - 18, bot - 166),
				Vector2(cx - 24, bot - 158),
			])
			draw_colored_polygon(hair_g, sil)
			draw_line(Vector2(cx - 16, bot - 179), Vector2(cx + 14, bot - 181), charcoal_soft, 2.2)
			draw_line(Vector2(cx - 19, bot - 150), Vector2(cx - 6, bot - 148), sil, 2.8)
			draw_line(Vector2(cx + 6, bot - 148), Vector2(cx + 19, bot - 150), sil, 2.8)
			draw_line(Vector2(cx - 17, bot - 142), Vector2(cx - 8, bot - 142), sil, 2.4)
			draw_line(Vector2(cx + 8, bot - 142), Vector2(cx + 17, bot - 142), sil, 2.4)
			draw_line(Vector2(cx, bot - 142), Vector2(cx - 2, bot - 129), Color("#5B5248"), 2.0)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 18, bot - 121),
				Vector2(cx - 5, bot - 125),
				Vector2(cx + 5, bot - 125),
				Vector2(cx + 18, bot - 121),
				Vector2(cx + 13, bot - 115),
				Vector2(cx - 13, bot - 115),
			]), sil)
			var beard_g := PackedVector2Array([
				Vector2(cx - 25, bot - 120),
				Vector2(cx - 18, bot - 114),
				Vector2(cx - 11, bot - 107),
				Vector2(cx, bot - 104),
				Vector2(cx + 11, bot - 107),
				Vector2(cx + 18, bot - 114),
				Vector2(cx + 25, bot - 120),
				Vector2(cx + 24, bot - 108),
				Vector2(cx + 11, bot - 95),
				Vector2(cx - 11, bot - 95),
				Vector2(cx - 24, bot - 108),
			])
			draw_colored_polygon(beard_g, Color("#342E29"))
			draw_line(Vector2(cx - 7, bot - 110), Vector2(cx + 7, bot - 110), Color("#63594F"), 1.6)
		elif variant == "erich" or variant == "erich_uniform":
			var is_uni: bool = (variant == "erich_uniform")
			var skin_e := Color("#888076")
			var skin_e_light := Color("#B5ACA0")
			var coat := PackedVector2Array([
				Vector2(cx - 78, bot),
				Vector2(cx - 70, bot - 58),
				Vector2(cx - 46, bot - 82),
				Vector2(cx - 22, bot - 90),
				Vector2(cx + 22, bot - 90),
				Vector2(cx + 46, bot - 82),
				Vector2(cx + 70, bot - 58),
				Vector2(cx + 78, bot),
			])
			draw_colored_polygon(coat, Color("#4E554D") if is_uni else charcoal_mid)
			if is_uni:
				draw_rect(Rect2(cx - 64, bot - 86, 30, 10), Color("#A8AAA2"), true)
				draw_rect(Rect2(cx + 34, bot - 86, 30, 10), Color("#A8AAA2"), true)
				draw_rect(Rect2(cx - 64, bot - 86, 30, 10), sil, false, 1.5)
				draw_rect(Rect2(cx + 34, bot - 86, 30, 10), sil, false, 1.5)
				draw_rect(Rect2(cx - 22, bot - 102, 44, 18), Color("#363D36"), true)
				draw_rect(Rect2(cx - 20, bot - 98, 12, 9), Color("#A8AAA2"), true)
				draw_rect(Rect2(cx + 8, bot - 98, 12, 9), Color("#A8AAA2"), true)
				draw_line(Vector2(cx, bot - 84), Vector2(cx, bot), sil, 2.6)
				for b_i in range(3):
					var by: float = bot - 66.0 + float(b_i) * 22.0
					draw_circle(Vector2(cx, by), 3.4, Color("#A2A6A0"))
			else:
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx - 56, bot - 78),
					Vector2(cx - 32, bot - 86),
					Vector2(cx - 34, bot - 70),
					Vector2(cx - 60, bot - 62),
				]), sil)
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx + 56, bot - 78),
					Vector2(cx + 32, bot - 86),
					Vector2(cx + 34, bot - 70),
					Vector2(cx + 60, bot - 62),
				]), sil)
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx - 18, bot - 92),
					Vector2(cx + 18, bot - 92),
					Vector2(cx + 8, bot - 38),
					Vector2(cx - 8, bot - 38),
				]), chalk)
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx - 4, bot - 86),
					Vector2(cx + 4, bot - 86),
					Vector2(cx + 6, bot - 48),
					Vector2(cx, bot - 38),
					Vector2(cx - 6, bot - 48),
				]), Color("#3A4750"))
				var collar_l := PackedVector2Array([
					Vector2(cx - 48, bot - 76),
					Vector2(cx - 36, bot - 116),
					Vector2(cx - 16, bot - 108),
					Vector2(cx - 16, bot - 68),
				])
				var collar_r := PackedVector2Array([
					Vector2(cx + 48, bot - 76),
					Vector2(cx + 36, bot - 116),
					Vector2(cx + 16, bot - 108),
					Vector2(cx + 16, bot - 68),
				])
				draw_colored_polygon(collar_l, sil)
				draw_colored_polygon(collar_r, sil)
				draw_line(Vector2(cx - 36, bot - 116), Vector2(cx - 16, bot - 108), chalk, 1.8)
				draw_line(Vector2(cx + 36, bot - 116), Vector2(cx + 16, bot - 108), chalk, 1.8)
				draw_line(Vector2(cx - 44, bot - 76), Vector2(cx - 12, bot), sil, 2.5)
				draw_line(Vector2(cx + 44, bot - 76), Vector2(cx + 12, bot), sil, 2.5)
				draw_circle(Vector2(cx - 18, bot - 34), 3.2, ThemeScript.BRASS_SHADOW)
				draw_circle(Vector2(cx + 18, bot - 34), 3.2, ThemeScript.BRASS_SHADOW)
			draw_rect(Rect2(cx - 13, bot - 112, 26, 26), skin_e, true)
			draw_circle(Vector2(cx - 26, bot - 138), 6.5, skin_e_light)
			draw_circle(Vector2(cx + 26, bot - 138), 6.5, skin_e)
			var face_e := PackedVector2Array([
				Vector2(cx - 24, bot - 154),
				Vector2(cx - 22, bot - 178),
				Vector2(cx - 4, bot - 190),
				Vector2(cx + 16, bot - 186),
				Vector2(cx + 25, bot - 172),
				Vector2(cx + 24, bot - 140),
				Vector2(cx + 16, bot - 114),
				Vector2(cx, bot - 102),
				Vector2(cx - 16, bot - 114),
				Vector2(cx - 24, bot - 140),
			])
			draw_colored_polygon(face_e, skin_e_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx, bot - 190),
				Vector2(cx + 16, bot - 186),
				Vector2(cx + 25, bot - 172),
				Vector2(cx + 24, bot - 140),
				Vector2(cx + 16, bot - 114),
				Vector2(cx, bot - 102),
			]), skin_e)
			var erich_hair := PackedVector2Array([
				Vector2(cx - 27, bot - 146),
				Vector2(cx - 27, bot - 180),
				Vector2(cx - 10, bot - 197),
				Vector2(cx + 18, bot - 195),
				Vector2(cx + 32, bot - 177),
				Vector2(cx + 26, bot - 146),
				Vector2(cx + 14, bot - 165),
				Vector2(cx - 10, bot - 161),
			])
			draw_colored_polygon(erich_hair, sil)
			draw_line(Vector2(cx - 18, bot - 184), Vector2(cx + 14, bot - 187), charcoal_soft, 2.2)
			draw_line(Vector2(cx - 16, bot - 148), Vector2(cx - 5, bot - 146), sil, 2.2)
			draw_line(Vector2(cx + 5, bot - 146), Vector2(cx + 16, bot - 148), sil, 2.2)
			draw_line(Vector2(cx - 14, bot - 140), Vector2(cx - 6, bot - 140), sil, 2.2)
			draw_line(Vector2(cx + 6, bot - 140), Vector2(cx + 14, bot - 140), sil, 2.2)
			draw_line(Vector2(cx, bot - 140), Vector2(cx - 2, bot - 127), Color("#625B53"), 1.8)
			draw_line(Vector2(cx - 6, bot - 118), Vector2(cx + 6, bot - 119), Color("#594E48"), 1.8)
		elif variant == "hannah":
			var skin_h := Color("#9A8B7A")
			var skin_h_light := Color("#C9BAA6")
			var dress_h := PackedVector2Array([
				Vector2(cx - 68, bot),
				Vector2(cx - 60, bot - 54),
				Vector2(cx - 38, bot - 78),
				Vector2(cx - 18, bot - 86),
				Vector2(cx + 18, bot - 86),
				Vector2(cx + 38, bot - 78),
				Vector2(cx + 60, bot - 54),
				Vector2(cx + 68, bot),
			])
			draw_colored_polygon(dress_h, Color("#4D3E36"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 30, bot),
				Vector2(cx - 24, bot - 64),
				Vector2(cx + 24, bot - 64),
				Vector2(cx + 30, bot),
			]), Color("#D6CBB8"))
			draw_line(Vector2(cx - 24, bot - 64), Vector2(cx - 16, bot - 86), Color("#D6CBB8"), 4.0)
			draw_line(Vector2(cx + 24, bot - 64), Vector2(cx + 16, bot - 86), Color("#D6CBB8"), 4.0)
			draw_rect(Rect2(cx - 11, bot - 108, 22, 24), skin_h, true)
			draw_circle(Vector2(cx, bot - 164), 22.0, Color("#3A312B"))
			draw_circle(Vector2(cx + 24, bot - 148), 11.0, Color("#2E2621"))
			var face_h := PackedVector2Array([
				Vector2(cx - 22, bot - 150),
				Vector2(cx - 19, bot - 172),
				Vector2(cx, bot - 182),
				Vector2(cx + 19, bot - 172),
				Vector2(cx + 22, bot - 150),
				Vector2(cx + 14, bot - 116),
				Vector2(cx, bot - 104),
				Vector2(cx - 14, bot - 116),
			])
			draw_colored_polygon(face_h, skin_h_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 24, bot - 158),
				Vector2(cx - 12, bot - 186),
				Vector2(cx + 14, bot - 185),
				Vector2(cx + 25, bot - 160),
				Vector2(cx + 14, bot - 168),
				Vector2(cx - 14, bot - 166),
			]), Color("#2F2722"))
			draw_line(Vector2(cx - 14, bot - 144), Vector2(cx - 5, bot - 144), sil, 2.0)
			draw_line(Vector2(cx + 5, bot - 144), Vector2(cx + 14, bot - 144), sil, 2.0)
			draw_line(Vector2(cx, bot - 141), Vector2(cx - 2, bot - 128), Color("#6E6054"), 1.6)
			draw_line(Vector2(cx - 6, bot - 118), Vector2(cx + 6, bot - 118), Color("#6E4E46"), 1.8)
		elif variant == "schmidt":
			var skin_s := Color("#83786C")
			var skin_s_light := Color("#AEA292")
			var vest_s := Color("#463C34")
			var jacket_s := PackedVector2Array([
				Vector2(cx - 76, bot),
				Vector2(cx - 68, bot - 58),
				Vector2(cx - 46, bot - 80),
				Vector2(cx - 20, bot - 88),
				Vector2(cx + 20, bot - 88),
				Vector2(cx + 46, bot - 80),
				Vector2(cx + 68, bot - 58),
				Vector2(cx + 76, bot),
			])
			draw_colored_polygon(jacket_s, sil)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 30, bot - 86),
				Vector2(cx + 30, bot - 86),
				Vector2(cx + 24, bot),
				Vector2(cx - 24, bot),
			]), vest_s)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 16, bot - 88),
				Vector2(cx + 16, bot - 88),
				Vector2(cx + 8, bot - 50),
				Vector2(cx - 8, bot - 50),
			]), chalk)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 4, bot - 82),
				Vector2(cx + 4, bot - 82),
				Vector2(cx + 6, bot - 48),
				Vector2(cx, bot - 38),
				Vector2(cx - 6, bot - 48),
			]), Color("#5B332D"))
			draw_circle(Vector2(cx, bot - 28), 3.0, ThemeScript.BRASS_PRIMARY)
			draw_circle(Vector2(cx, bot - 12), 3.0, ThemeScript.BRASS_PRIMARY)
			draw_rect(Rect2(cx - 14, bot - 110, 28, 28), skin_s, true)
			draw_circle(Vector2(cx - 26, bot - 138), 6.5, skin_s_light)
			draw_circle(Vector2(cx + 26, bot - 138), 6.5, skin_s)
			var face_s := PackedVector2Array([
				Vector2(cx - 25, bot - 154),
				Vector2(cx - 22, bot - 178),
				Vector2(cx - 6, bot - 188),
				Vector2(cx + 10, bot - 188),
				Vector2(cx + 24, bot - 176),
				Vector2(cx + 25, bot - 148),
				Vector2(cx + 20, bot - 112),
				Vector2(cx + 6, bot - 98),
				Vector2(cx - 8, bot - 98),
				Vector2(cx - 21, bot - 114),
			])
			draw_colored_polygon(face_s, skin_s_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx, bot - 188),
				Vector2(cx + 10, bot - 188),
				Vector2(cx + 24, bot - 176),
				Vector2(cx + 25, bot - 148),
				Vector2(cx + 20, bot - 112),
				Vector2(cx + 6, bot - 98),
				Vector2(cx, bot - 98),
			]), skin_s)
			var grey_hair := PackedVector2Array([
				Vector2(cx - 29, bot - 146),
				Vector2(cx - 27, bot - 178),
				Vector2(cx - 10, bot - 190),
				Vector2(cx + 12, bot - 190),
				Vector2(cx + 27, bot - 176),
				Vector2(cx + 29, bot - 146),
				Vector2(cx + 20, bot - 166),
				Vector2(cx - 18, bot - 166),
			])
			draw_colored_polygon(grey_hair, Color("#969087"))
			draw_line(Vector2(cx - 16, bot - 179), Vector2(cx + 14, bot - 179), Color("#C2BCB2"), 2.4)
			draw_line(Vector2(cx - 18, bot - 151), Vector2(cx - 6, bot - 149), Color("#6E6860"), 2.4)
			draw_line(Vector2(cx + 6, bot - 149), Vector2(cx + 18, bot - 151), Color("#6E6860"), 2.4)
			draw_arc(Vector2(cx - 12, bot - 138), 9.5, 0.0, TAU, 18, ThemeScript.BRASS_PRIMARY, 2.2)
			draw_arc(Vector2(cx + 12, bot - 138), 9.5, 0.0, TAU, 18, ThemeScript.BRASS_PRIMARY, 2.2)
			draw_line(Vector2(cx - 2.5, bot - 138), Vector2(cx + 2.5, bot - 138), ThemeScript.BRASS_PRIMARY, 2.0)
			draw_line(Vector2(cx - 15, bot - 138), Vector2(cx - 9, bot - 138), sil, 2.2)
			draw_line(Vector2(cx + 9, bot - 138), Vector2(cx + 15, bot - 138), sil, 2.2)
			draw_line(Vector2(cx, bot - 134), Vector2(cx - 2, bot - 122), Color("#5E564E"), 1.8)
			draw_line(Vector2(cx - 9, bot - 114), Vector2(cx + 9, bot - 114), Color("#7A736A"), 3.2)
		elif variant == "lehmann":
			var skin_l := Color("#837B72")
			var skin_l_light := Color("#B2A99E")
			var coat_l := PackedVector2Array([
				Vector2(cx - 78, bot),
				Vector2(cx - 70, bot - 58),
				Vector2(cx - 48, bot - 82),
				Vector2(cx - 20, bot - 92),
				Vector2(cx + 20, bot - 92),
				Vector2(cx + 48, bot - 82),
				Vector2(cx + 70, bot - 58),
				Vector2(cx + 78, bot),
			])
			draw_colored_polygon(coat_l, Color("#DFDDD6"))
			draw_polyline(PackedVector2Array([coat_l[0], coat_l[1], coat_l[2], coat_l[3], coat_l[4], coat_l[5], coat_l[6], coat_l[7]]), ThemeScript.INK_SECONDARY, 2.2)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 18, bot - 92),
				Vector2(cx + 18, bot - 92),
				Vector2(cx + 10, bot - 52),
				Vector2(cx - 10, bot - 52),
			]), Color("#4D565C"))
			draw_line(Vector2(cx - 16, bot - 92), Vector2(cx - 10, bot - 48), ThemeScript.INK_SECONDARY, 2.2)
			draw_line(Vector2(cx + 16, bot - 92), Vector2(cx + 10, bot - 48), ThemeScript.INK_SECONDARY, 2.2)
			draw_polyline(PackedVector2Array([
				Vector2(cx - 32, bot - 88),
				Vector2(cx - 30, bot - 46),
				Vector2(cx - 12, bot - 28),
				Vector2(cx + 12, bot - 28),
				Vector2(cx + 30, bot - 46),
				Vector2(cx + 32, bot - 88),
			]), Color("#2D3033"), 4.2)
			draw_circle(Vector2(cx, bot - 16), 9.0, Color("#73797D"))
			draw_circle(Vector2(cx, bot - 16), 5.0, Color("#B4B8B8"))
			draw_line(Vector2(cx, bot - 28), Vector2(cx, bot - 24), Color("#2D3033"), 3.2)
			draw_rect(Rect2(cx - 14, bot - 112, 28, 28), skin_l, true)
			draw_circle(Vector2(cx - 25, bot - 138), 6.5, skin_l_light)
			draw_circle(Vector2(cx + 25, bot - 138), 6.5, skin_l)
			var face_l := PackedVector2Array([
				Vector2(cx - 24, bot - 154),
				Vector2(cx - 22, bot - 178),
				Vector2(cx - 6, bot - 189),
				Vector2(cx + 10, bot - 189),
				Vector2(cx + 23, bot - 176),
				Vector2(cx + 24, bot - 146),
				Vector2(cx + 18, bot - 112),
				Vector2(cx + 4, bot - 98),
				Vector2(cx - 6, bot - 98),
				Vector2(cx - 19, bot - 114),
			])
			draw_colored_polygon(face_l, skin_l_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx, bot - 189),
				Vector2(cx + 10, bot - 189),
				Vector2(cx + 23, bot - 176),
				Vector2(cx + 24, bot - 146),
				Vector2(cx + 18, bot - 112),
				Vector2(cx + 4, bot - 98),
				Vector2(cx, bot - 98),
			]), skin_l)
			var hair_l := PackedVector2Array([
				Vector2(cx - 26, bot - 148),
				Vector2(cx - 25, bot - 178),
				Vector2(cx - 12, bot - 192),
				Vector2(cx + 14, bot - 192),
				Vector2(cx + 26, bot - 176),
				Vector2(cx + 26, bot - 148),
				Vector2(cx + 16, bot - 168),
				Vector2(cx - 14, bot - 166),
			])
			draw_colored_polygon(hair_l, Color("#3B3632"))
			draw_line(Vector2(cx - 18, bot - 149), Vector2(cx - 5, bot - 144), sil, 2.4)
			draw_line(Vector2(cx + 5, bot - 144), Vector2(cx + 18, bot - 149), sil, 2.4)
			draw_line(Vector2(cx - 15, bot - 139), Vector2(cx - 7, bot - 139), sil, 2.2)
			draw_line(Vector2(cx + 7, bot - 139), Vector2(cx + 15, bot - 139), sil, 2.2)
			draw_line(Vector2(cx, bot - 138), Vector2(cx - 2, bot - 125), Color("#5E564E"), 1.8)
			draw_line(Vector2(cx - 7, bot - 115), Vector2(cx + 7, bot - 116), Color("#574E47"), 2.0)
		elif variant == "meyer":
			var skin_m := Color("#857A6E")
			var skin_m_light := Color("#B5A99B")
			var vest_m := Color("#3E3830")
			var jacket_m := PackedVector2Array([
				Vector2(cx - 74, bot),
				Vector2(cx - 66, bot - 58),
				Vector2(cx - 44, bot - 82),
				Vector2(cx - 18, bot - 88),
				Vector2(cx + 18, bot - 88),
				Vector2(cx + 44, bot - 82),
				Vector2(cx + 66, bot - 58),
				Vector2(cx + 74, bot),
			])
			draw_colored_polygon(jacket_m, Color("#2E2823"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 26, bot - 86),
				Vector2(cx + 26, bot - 86),
				Vector2(cx + 22, bot),
				Vector2(cx - 22, bot),
			]), vest_m)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 15, bot - 88),
				Vector2(cx + 15, bot - 88),
				Vector2(cx + 8, bot - 50),
				Vector2(cx - 8, bot - 50),
			]), chalk)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 4, bot - 82),
				Vector2(cx + 4, bot - 82),
				Vector2(cx + 5, bot - 52),
				Vector2(cx, bot - 44),
				Vector2(cx - 5, bot - 52),
			]), Color("#3B4D54"))
			draw_line(Vector2(cx + 20, bot - 66), Vector2(cx + 26, bot - 42), ThemeScript.RED_PENCIL_LINE, 3.0)
			draw_rect(Rect2(cx - 13, bot - 110, 26, 26), skin_m, true)
			draw_circle(Vector2(cx - 24, bot - 136), 6.0, skin_m_light)
			draw_circle(Vector2(cx + 24, bot - 136), 6.0, skin_m)
			var face_m := PackedVector2Array([
				Vector2(cx - 23, bot - 154),
				Vector2(cx - 20, bot - 178),
				Vector2(cx - 5, bot - 189),
				Vector2(cx + 9, bot - 189),
				Vector2(cx + 22, bot - 176),
				Vector2(cx + 23, bot - 146),
				Vector2(cx + 18, bot - 112),
				Vector2(cx + 5, bot - 98),
				Vector2(cx - 6, bot - 98),
				Vector2(cx - 18, bot - 114),
			])
			draw_colored_polygon(face_m, skin_m_light)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx, bot - 189),
				Vector2(cx + 9, bot - 189),
				Vector2(cx + 22, bot - 176),
				Vector2(cx + 23, bot - 146),
				Vector2(cx + 18, bot - 112),
				Vector2(cx + 5, bot - 98),
				Vector2(cx, bot - 98),
			]), skin_m)
			var hair_m := PackedVector2Array([
				Vector2(cx - 26, bot - 148),
				Vector2(cx - 24, bot - 179),
				Vector2(cx - 8, bot - 193),
				Vector2(cx + 12, bot - 193),
				Vector2(cx + 26, bot - 176),
				Vector2(cx + 25, bot - 148),
				Vector2(cx + 12, bot - 168),
				Vector2(cx - 14, bot - 164),
			])
			draw_colored_polygon(hair_m, Color("#332D28"))
			draw_line(Vector2(cx - 16, bot - 151), Vector2(cx - 5, bot - 149), sil, 2.2)
			draw_line(Vector2(cx + 5, bot - 149), Vector2(cx + 16, bot - 151), sil, 2.2)
			draw_arc(Vector2(cx - 11, bot - 138), 8.5, 0.0, TAU, 18, Color("#242220"), 2.2)
			draw_arc(Vector2(cx + 11, bot - 138), 8.5, 0.0, TAU, 18, Color("#242220"), 2.2)
			draw_line(Vector2(cx - 2.5, bot - 138), Vector2(cx + 2.5, bot - 138), Color("#242220"), 2.0)
			draw_line(Vector2(cx - 14, bot - 138), Vector2(cx - 8, bot - 138), sil, 2.0)
			draw_line(Vector2(cx + 8, bot - 138), Vector2(cx + 14, bot - 138), sil, 2.0)
			draw_line(Vector2(cx, bot - 134), Vector2(cx - 2, bot - 122), Color("#5E564E"), 1.8)
			draw_line(Vector2(cx - 7, bot - 114), Vector2(cx + 8, bot - 115), Color("#524942"), 2.0)
		elif variant == "hartenstein":
			var suit_dark := Color("#303234")
			var vest_mid := Color("#414447")
			var shoulders_h := PackedVector2Array([
				Vector2(cx - 80, bot),
				Vector2(cx - 66, bot - 60),
				Vector2(cx - 26, bot - 88),
				Vector2(cx + 26, bot - 88),
				Vector2(cx + 66, bot - 60),
				Vector2(cx + 80, bot),
			])
			draw_colored_polygon(shoulders_h, suit_dark)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 24, bot - 88),
				Vector2(cx + 24, bot - 88),
				Vector2(cx + 20, bot),
				Vector2(cx - 20, bot),
			]), vest_mid)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 19, bot - 90),
				Vector2(cx + 19, bot - 90),
				Vector2(cx + 10, bot - 54),
				Vector2(cx - 10, bot - 54),
			]), chalk)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 16, bot - 84),
				Vector2(cx, bot - 76),
				Vector2(cx - 16, bot - 69),
			]), Color("#232426"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 16, bot - 84),
				Vector2(cx, bot - 76),
				Vector2(cx + 16, bot - 69),
			]), Color("#232426"))
			draw_circle(Vector2(cx, bot - 76), 4.2, Color("#2E3033"))
			draw_line(Vector2(cx, bot - 52), Vector2(cx, bot - 4), Color("#242628"), 2.0)
			for bi in range(3):
				draw_circle(Vector2(cx, bot - 40 + float(bi) * 16.0), 2.5, ThemeScript.BRASS_SHADOW)
			draw_line(Vector2(cx - 26, bot - 86), Vector2(cx - 18, bot - 36), Color("#595D61"), 2.4)
			draw_line(Vector2(cx + 26, bot - 86), Vector2(cx + 18, bot - 36), Color("#595D61"), 2.4)
			var neck_h := Color("#C9BEB0")
			draw_rect(Rect2(cx - 15, bot - 108, 30, 22), neck_h, true)
			var head_h := PackedVector2Array([
				Vector2(cx - 25, bot - 146),
				Vector2(cx - 24, bot - 170),
				Vector2(cx - 13, bot - 186),
				Vector2(cx + 13, bot - 186),
				Vector2(cx + 24, bot - 170),
				Vector2(cx + 25, bot - 146),
				Vector2(cx + 21, bot - 116),
				Vector2(cx + 11, bot - 100),
				Vector2(cx - 11, bot - 100),
				Vector2(cx - 21, bot - 116),
			])
			draw_colored_polygon(head_h, Color("#D8CFC0"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 24, bot - 148),
				Vector2(cx - 25, bot - 172),
				Vector2(cx - 14, bot - 190),
				Vector2(cx + 14, bot - 190),
				Vector2(cx + 25, bot - 172),
				Vector2(cx + 24, bot - 148),
				Vector2(cx + 18, bot - 166),
				Vector2(cx, bot - 172),
				Vector2(cx - 18, bot - 166),
			]), Color("#6A6862"))
			draw_line(Vector2(cx - 14, bot - 174), Vector2(cx + 14, bot - 174), Color("#A5A096"), 2.2)
			draw_line(Vector2(cx - 18, bot - 168), Vector2(cx + 18, bot - 168), Color("#918C83"), 1.6)
			draw_line(Vector2(cx - 16, bot - 152), Vector2(cx - 5, bot - 150), charcoal_mid, 2.4)
			draw_line(Vector2(cx + 5, bot - 150), Vector2(cx + 16, bot - 152), charcoal_mid, 2.4)
			draw_arc(Vector2(cx - 11, bot - 139), 8.2, 0.0, TAU, 20, Color("#242220"), 2.0)
			draw_arc(Vector2(cx + 11, bot - 139), 8.2, 0.0, TAU, 20, Color("#242220"), 2.0)
			draw_line(Vector2(cx - 2.8, bot - 139), Vector2(cx + 2.8, bot - 139), Color("#242220"), 1.8)
			draw_line(Vector2(cx - 19.2, bot - 139), Vector2(cx - 24, bot - 142), Color("#242220"), 1.5)
			draw_line(Vector2(cx + 19.2, bot - 139), Vector2(cx + 24, bot - 142), Color("#242220"), 1.5)
			draw_circle(Vector2(cx - 11, bot - 139), 1.9, sil)
			draw_circle(Vector2(cx + 11, bot - 139), 1.9, sil)
			draw_line(Vector2(cx, bot - 136), Vector2(cx - 2, bot - 122), Color("#635B52"), 1.8)
			draw_line(Vector2(cx - 8, bot - 114), Vector2(cx + 8, bot - 114), Color("#4A433D"), 2.0)
			draw_line(Vector2(cx - 15, bot - 123), Vector2(cx - 10, bot - 118), Color("#8B8176"), 1.2)
			draw_line(Vector2(cx + 15, bot - 123), Vector2(cx + 10, bot - 118), Color("#8B8176"), 1.2)
		elif variant == "lindner":
			var suit_l := Color("#2B2C2F")
			var stripe_col := Color("#4B4E54")
			var shoulders_l := PackedVector2Array([
				Vector2(cx - 88, bot),
				Vector2(cx - 76, bot - 62),
				Vector2(cx - 32, bot - 90),
				Vector2(cx + 32, bot - 90),
				Vector2(cx + 76, bot - 62),
				Vector2(cx + 88, bot),
			])
			draw_colored_polygon(shoulders_l, suit_l)
			for si in range(-5, 6):
				var sx: float = cx + float(si) * 14.0
				draw_line(Vector2(sx, bot - 82), Vector2(sx * 0.98 + cx * 0.02, bot), Color(stripe_col.r, stripe_col.g, stripe_col.b, 0.42), 1.4)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 22, bot - 90),
				Vector2(cx + 22, bot - 90),
				Vector2(cx + 10, bot - 36),
				Vector2(cx - 10, bot - 36),
			]), chalk)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 5, bot - 84),
				Vector2(cx + 5, bot - 84),
				Vector2(cx + 8, bot - 42),
				Vector2(cx, bot - 30),
				Vector2(cx - 8, bot - 42),
			]), Color("#5E2B2A"))
			draw_rect(Rect2(cx - 7, bot - 58, 14, 3), ThemeScript.BRASS_HOVER, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 46, bot - 86),
				Vector2(cx - 14, bot - 88),
				Vector2(cx - 8, bot - 28),
				Vector2(cx - 34, bot - 52),
			]), Color("#232427"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 46, bot - 86),
				Vector2(cx + 14, bot - 88),
				Vector2(cx + 8, bot - 28),
				Vector2(cx + 34, bot - 52),
			]), Color("#232427"))
			draw_circle(Vector2(cx - 22, bot - 20), 3.6, ThemeScript.BRASS_SHADOW)
			draw_circle(Vector2(cx + 22, bot - 20), 3.6, ThemeScript.BRASS_SHADOW)
			draw_circle(Vector2(cx - 22, bot - 40), 3.6, ThemeScript.BRASS_SHADOW)
			draw_circle(Vector2(cx + 22, bot - 40), 3.6, ThemeScript.BRASS_SHADOW)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 32, bot - 50),
				Vector2(cx + 42, bot - 60),
				Vector2(cx + 50, bot - 54),
				Vector2(cx + 54, bot - 48),
			]), Color("#E5DDD0"))
			draw_rect(Rect2(cx - 20, bot - 108, 40, 24), Color("#B8AC9D"), true)
			draw_circle(Vector2(cx - 31, bot - 138), 7.5, Color("#C6BAA9"))
			draw_circle(Vector2(cx + 31, bot - 138), 7.5, Color("#B0A393"))
			var face_l := PackedVector2Array([
				Vector2(cx - 30, bot - 150),
				Vector2(cx - 29, bot - 174),
				Vector2(cx - 14, bot - 188),
				Vector2(cx + 14, bot - 188),
				Vector2(cx + 29, bot - 174),
				Vector2(cx + 30, bot - 150),
				Vector2(cx + 28, bot - 114),
				Vector2(cx + 16, bot - 98),
				Vector2(cx - 16, bot - 98),
				Vector2(cx - 28, bot - 114),
			])
			draw_colored_polygon(face_l, Color("#D2C6B5"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 2, bot - 188),
				Vector2(cx + 14, bot - 188),
				Vector2(cx + 29, bot - 174),
				Vector2(cx + 30, bot - 150),
				Vector2(cx + 28, bot - 114),
				Vector2(cx + 16, bot - 98),
				Vector2(cx + 2, bot - 98),
			]), Color("#B8AB99"))
			var hair_li := PackedVector2Array([
				Vector2(cx - 32, bot - 150),
				Vector2(cx - 31, bot - 178),
				Vector2(cx - 14, bot - 193),
				Vector2(cx + 16, bot - 193),
				Vector2(cx + 31, bot - 178),
				Vector2(cx + 32, bot - 150),
				Vector2(cx + 25, bot - 166),
				Vector2(cx + 8, bot - 176),
				Vector2(cx - 18, bot - 174),
				Vector2(cx - 26, bot - 164),
			])
			draw_colored_polygon(hair_li, Color("#292623"))
			draw_line(Vector2(cx - 18, bot - 184), Vector2(cx + 18, bot - 185), Color("#6E6760"), 2.4)
			draw_line(Vector2(cx - 12, bot - 180), Vector2(cx + 20, bot - 179), Color("#59534D"), 1.6)
			draw_line(Vector2(cx - 22, bot - 151), Vector2(cx - 7, bot - 149), sil, 2.8)
			draw_line(Vector2(cx + 7, bot - 149), Vector2(cx + 22, bot - 151), sil, 2.8)
			draw_line(Vector2(cx - 19, bot - 141), Vector2(cx - 9, bot - 141), sil, 2.4)
			draw_line(Vector2(cx + 9, bot - 141), Vector2(cx + 19, bot - 141), sil, 2.4)
			draw_line(Vector2(cx, bot - 140), Vector2(cx - 3, bot - 126), Color("#665C52"), 2.0)
			draw_line(Vector2(cx - 11, bot - 116), Vector2(cx + 12, bot - 118), Color("#4E423C"), 2.2)
			draw_line(Vector2(cx - 14, bot - 106), Vector2(cx + 14, bot - 106), Color("#8E8274"), 1.6)
		else:
			var suit_d := Color("#2C2E33")
			var shoulders_d := PackedVector2Array([
				Vector2(cx - 80, bot),
				Vector2(cx - 68, bot - 60),
				Vector2(cx - 26, bot - 86),
				Vector2(cx + 26, bot - 86),
				Vector2(cx + 68, bot - 60),
				Vector2(cx + 80, bot),
			])
			draw_colored_polygon(shoulders_d, suit_d)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 20, bot - 86),
				Vector2(cx + 20, bot - 86),
				Vector2(cx + 8, bot - 40),
				Vector2(cx - 8, bot - 40),
			]), chalk)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 5, bot - 80),
				Vector2(cx + 5, bot - 80),
				Vector2(cx + 7, bot - 46),
				Vector2(cx, bot - 36),
				Vector2(cx - 7, bot - 46),
			]), Color("#46384B"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 40, bot - 82),
				Vector2(cx - 14, bot - 84),
				Vector2(cx - 7, bot - 34),
				Vector2(cx - 30, bot - 54),
			]), Color("#23252A"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 40, bot - 82),
				Vector2(cx + 14, bot - 84),
				Vector2(cx + 7, bot - 34),
				Vector2(cx + 30, bot - 54),
			]), Color("#23252A"))
			draw_rect(Rect2(cx - 16, bot - 106, 32, 24), Color("#BEB2A2"), true)
			draw_circle(Vector2(cx - 28, bot - 138), 6.5, Color("#C9BDAC"))
			draw_circle(Vector2(cx + 28, bot - 138), 6.5, Color("#B4A796"))
			var face_d := PackedVector2Array([
				Vector2(cx - 27, bot - 148),
				Vector2(cx - 26, bot - 170),
				Vector2(cx - 13, bot - 184),
				Vector2(cx + 13, bot - 184),
				Vector2(cx + 26, bot - 170),
				Vector2(cx + 27, bot - 148),
				Vector2(cx + 24, bot - 114),
				Vector2(cx + 13, bot - 100),
				Vector2(cx - 13, bot - 100),
				Vector2(cx - 24, bot - 114),
			])
			draw_colored_polygon(face_d, Color("#D5C9B8"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx + 2, bot - 184),
				Vector2(cx + 13, bot - 184),
				Vector2(cx + 26, bot - 170),
				Vector2(cx + 27, bot - 148),
				Vector2(cx + 24, bot - 114),
				Vector2(cx + 13, bot - 100),
				Vector2(cx + 2, bot - 100),
			]), Color("#BCB09F"))
			var hair_d := PackedVector2Array([
				Vector2(cx - 28, bot - 150),
				Vector2(cx - 28, bot - 174),
				Vector2(cx - 14, bot - 189),
				Vector2(cx + 14, bot - 189),
				Vector2(cx + 28, bot - 174),
				Vector2(cx + 28, bot - 150),
				Vector2(cx + 22, bot - 166),
				Vector2(cx, bot - 172),
				Vector2(cx - 22, bot - 166),
			])
			draw_colored_polygon(hair_d, Color("#4E4740"))
			draw_line(Vector2(cx - 16, bot - 178), Vector2(cx + 16, bot - 179), Color("#7D746B"), 2.0)
			draw_line(Vector2(cx - 19, bot - 150), Vector2(cx - 6, bot - 148), charcoal_mid, 2.4)
			draw_line(Vector2(cx + 6, bot - 148), Vector2(cx + 19, bot - 150), charcoal_mid, 2.4)
			draw_circle(Vector2(cx - 11, bot - 139), 2.3, sil)
			draw_circle(Vector2(cx + 11, bot - 139), 2.3, sil)
			draw_line(Vector2(cx - 16, bot - 142), Vector2(cx - 7, bot - 142), Color("#595047"), 1.6)
			draw_line(Vector2(cx + 7, bot - 142), Vector2(cx + 16, bot - 142), Color("#595047"), 1.6)
			draw_line(Vector2(cx, bot - 139), Vector2(cx - 2, bot - 125), Color("#665C52"), 1.8)
			draw_line(Vector2(cx - 9, bot - 116), Vector2(cx + 9, bot - 116), Color("#4E433D"), 2.0)
			draw_line(Vector2(cx - 13, bot - 107), Vector2(cx + 13, bot - 107), Color("#8E8274"), 1.4)

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class NightSceneBackdrop extends Control:
	var scene_id: String = "HOME_DINNER"
	var bg_art_id: String = "BG-HOME-DINNER"
	var _tex: Texture2D = null

	func _init(p_scene_id: String = "HOME_DINNER") -> void:
		name = "NightSceneBackdrop"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		set_scene(p_scene_id)

	func set_scene(p_scene_id: String, p_art_id: String = "") -> void:
		scene_id = p_scene_id
		if not p_art_id.is_empty():
			bg_art_id = p_art_id
		elif p_scene_id == "BECKER_CAFE" or p_scene_id == "BECKER_CAFE_ERICH_FAREWELL":
			bg_art_id = "BG-BECKER-CAFE"
		elif p_scene_id == "HOME_KLARA_PANTRY":
			bg_art_id = "BG-HOME-PANTRY"
		elif p_scene_id == "TAVERN_SCHMIDT" or p_scene_id == "TAVERN_SCHMIDT_Q3":
			bg_art_id = "BG-ALLEY-TAVERN"
		elif p_scene_id == "HOSPITAL_LEHMANN" or p_scene_id == "HOSPITAL_NIGHT_LEHMANN":
			bg_art_id = "BG-HOSPITAL-CORRIDOR" if p_scene_id == "HOSPITAL_NIGHT_LEHMANN" else "BG-HOSPITAL-CLINIC"
		elif p_scene_id == "CHESS_DIETRICH":
			bg_art_id = "BG-POTSDAM-CHESS"
		elif p_scene_id == "BEERHALL_MARTIN":
			bg_art_id = "BG-CORNER-BEERHALL"
		elif p_scene_id == "PRESS_TAVERN_MEYER":
			bg_art_id = "BG-PRESS-TAVERN"
		elif p_scene_id == "HARTENSTEIN_RESIDENCE":
			bg_art_id = "BG-HARTENSTEIN-STUDY"
		elif p_scene_id == "PRUSSIAN_CLUB_LINDNER":
			bg_art_id = "BG-PRUSSIAN-CLUB"
		else:
			bg_art_id = "BG-HOME-DINNER"
		_tex = LoaderScript.load_texture_if_present(bg_art_id)
		queue_redraw()

	func _draw() -> void:
		var w: float = max(size.x, float(ThemeScript.VIEWPORT_WIDTH))
		var h: float = max(size.y, float(ThemeScript.VIEWPORT_HEIGHT))
		if _tex != null:
			draw_texture_rect(_tex, Rect2(0, 0, w, h), false)
			return
		if scene_id == "BECKER_CAFE" or scene_id == "BECKER_CAFE_ERICH_FAREWELL":
			_draw_becker_cafe(w, h)
		elif scene_id == "HOME_KLARA_PANTRY":
			_draw_home_pantry(w, h)
		elif scene_id == "TAVERN_SCHMIDT" or scene_id == "TAVERN_SCHMIDT_Q3":
			_draw_alley_tavern(w, h)
		elif scene_id == "HOSPITAL_LEHMANN" or scene_id == "HOSPITAL_NIGHT_LEHMANN":
			_draw_hospital_clinic(w, h)
		elif scene_id == "CHESS_DIETRICH":
			_draw_potsdam_chess(w, h)
		elif scene_id == "BEERHALL_MARTIN":
			_draw_corner_beerhall(w, h)
		elif scene_id == "PRESS_TAVERN_MEYER":
			_draw_press_tavern(w, h)
		elif scene_id == "HARTENSTEIN_RESIDENCE":
			_draw_hartenstein_study(w, h)
		elif scene_id == "PRUSSIAN_CLUB_LINDNER":
			_draw_prussian_club(w, h)
		else:
			_draw_home_dinner(w, h)

	func _draw_home_dinner(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#2B211A"), true)
		var plaster := Color("#4A392C")
		var plaster_hi := Color("#5F4835")
		draw_rect(Rect2(0, 0, w, h * 0.56), plaster, true)
		draw_rect(Rect2(w * 0.16, 0, w * 0.68, h * 0.56), plaster_hi, true)

		var cornice := Rect2(0, 0, w, 46)
		draw_rect(cornice, Color("#241B15"), true)
		draw_line(Vector2(0, 46), Vector2(w, 46), ThemeScript.BRASS_SHADOW, 3.0)

		var win_r := Rect2(142, 130, 310, 430)
		draw_rect(win_r.grow(18), Color("#231914"), true)
		draw_rect(win_r, Color("#202833"), true)
		draw_rect(Rect2(win_r.position.x, win_r.end.y - 125, 110, 125), Color("#191D26"), true)
		draw_rect(Rect2(win_r.position.x + 125, win_r.end.y - 165, 95, 165), Color("#1B2029"), true)
		draw_rect(Rect2(win_r.position.x + 230, win_r.end.y - 110, 80, 110), Color("#161A22"), true)
		draw_circle(Vector2(win_r.position.x + 165, win_r.end.y - 98), 7.0, Color("#E3BD72"))
		draw_circle(Vector2(win_r.position.x + 56, win_r.end.y - 68), 5.0, Color("#D6AC60"))
		draw_rect(win_r, Color(0.75, 0.78, 0.84, 0.08), true)
		for mx in [1, 2]:
			var px: float = win_r.position.x + win_r.size.x * (float(mx) / 3.0)
			draw_rect(Rect2(px - 4, win_r.position.y, 8, win_r.size.y), Color("#231914"), true)
		for my in [1, 2, 3]:
			var py: float = win_r.position.y + win_r.size.y * (float(my) / 4.0)
			draw_rect(Rect2(win_r.position.x, py - 4, win_r.size.x, 8), Color("#231914"), true)
		var drape_col := Color("#4A2B26")
		draw_colored_polygon(PackedVector2Array([
			Vector2(win_r.position.x - 44, win_r.position.y - 16),
			Vector2(win_r.position.x + 30, win_r.position.y - 16),
			Vector2(win_r.position.x + 16, win_r.end.y + 84),
			Vector2(win_r.position.x - 36, win_r.end.y + 84),
		]), drape_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(win_r.end.x - 30, win_r.position.y - 16),
			Vector2(win_r.end.x + 44, win_r.position.y - 16),
			Vector2(win_r.end.x + 36, win_r.end.y + 84),
			Vector2(win_r.end.x - 16, win_r.end.y + 84),
		]), drape_col)
		draw_line(Vector2(win_r.position.x - 58, win_r.position.y - 20), Vector2(win_r.end.x + 58, win_r.position.y - 20), ThemeScript.BRASS_PRIMARY, 6.0)

		var pic_r := Rect2(w - 430, 180, 260, 190)
		draw_rect(pic_r.grow(10), ThemeScript.BG_WALNUT_DARK, true)
		draw_rect(pic_r.grow(6), ThemeScript.BRASS_SHADOW, false, 2.0)
		draw_rect(pic_r, Color("#6C5B46"), true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(pic_r.position.x, pic_r.end.y),
			Vector2(pic_r.position.x + 80, pic_r.position.y + 86),
			Vector2(pic_r.position.x + 165, pic_r.position.y + 118),
			Vector2(pic_r.end.x, pic_r.position.y + 72),
			Vector2(pic_r.end.x, pic_r.end.y),
		]), Color("#3E372D"))

		var wain_y: float = h * 0.50
		draw_rect(Rect2(0, wain_y, w, h - wain_y), Color("#302219"), true)
		draw_rect(Rect2(0, wain_y - 10, w, 14), Color("#4A3628"), true)
		draw_line(Vector2(0, wain_y - 10), Vector2(w, wain_y - 10), ThemeScript.BRASS_SHADOW, 2.0)
		for i in range(9):
			var px: float = 28.0 + float(i) * (w - 56.0) / 9.0
			var pw: float = (w - 56.0) / 9.0 - 16.0
			draw_rect(Rect2(px, wain_y + 20, pw, 220), Color("#261B14"), true)
			draw_rect(Rect2(px, wain_y + 20, pw, 220), Color("#4D392A"), false, 2.0)

		var lamp_c := Vector2(w * 0.5, 198.0)
		draw_line(Vector2(lamp_c.x, 0), Vector2(lamp_c.x, lamp_c.y - 42), ThemeScript.BRASS_PRIMARY, 6.0)
		draw_circle(lamp_c, 340.0, Color(0.95, 0.78, 0.44, 0.08))
		draw_circle(lamp_c, 210.0, Color(0.97, 0.82, 0.48, 0.12))
		var light_cone := PackedVector2Array([
			Vector2(lamp_c.x - 110, lamp_c.y + 16),
			Vector2(lamp_c.x + 110, lamp_c.y + 16),
			Vector2(w * 0.84, h),
			Vector2(w * 0.16, h),
		])
		draw_colored_polygon(light_cone, Color(0.96, 0.80, 0.46, 0.11))
		var shade := PackedVector2Array([
			Vector2(lamp_c.x - 78, lamp_c.y - 40),
			Vector2(lamp_c.x + 78, lamp_c.y - 40),
			Vector2(lamp_c.x + 126, lamp_c.y + 18),
			Vector2(lamp_c.x - 126, lamp_c.y + 18),
		])
		draw_colored_polygon(shade, Color("#C79850"))
		draw_polyline(PackedVector2Array([shade[0], shade[1], shade[2], shade[3], shade[0]]), ThemeScript.BRASS_SHADOW, 3.0)
		draw_rect(Rect2(lamp_c.x - 98, lamp_c.y + 16, 196, 12), Color("#F0DCA8"), true)

		var tbl_top := PackedVector2Array([
			Vector2(180, 680),
			Vector2(w - 180, 680),
			Vector2(w - 40, h),
			Vector2(40, h),
		])
		draw_colored_polygon(tbl_top, Color("#DFD1B8"))
		draw_polyline(PackedVector2Array([tbl_top[0], tbl_top[1], tbl_top[2], tbl_top[3], tbl_top[0]]), Color("#B4A286"), 3.0)
		draw_rect(Rect2(240, 690, 220, 12), Color("#C9B79B"), true)
		draw_circle(Vector2(370, 672), 34, Color("#EFE6D5"))
		draw_circle(Vector2(370, 672), 20, Color("#B49C7A"))
		draw_rect(Rect2(w - 420, 560, 34, 126), Color("#2B3D2C"), true)
		draw_rect(Rect2(w - 411, 526, 16, 36), Color("#2B3D2C"), true)
		draw_rect(Rect2(w - 416, 608, 26, 30), Color("#E3D4B6"), true)
		draw_rect(Rect2(w - 360, 616, 30, 68), Color("#634124"), true)
		draw_rect(Rect2(w - 352, 592, 14, 24), Color("#634124"), true)
		draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.05, 0.03, 0.14), true)

	func _draw_home_pantry(w: float, h: float) -> void:
		_draw_home_dinner(w, h)
		var shelf_x: float = w - 520.0
		var shelf_w: float = 380.0
		draw_rect(Rect2(shelf_x, 150, shelf_w, 330), Color("#2B1F16"), true)
		draw_rect(Rect2(shelf_x, 150, shelf_w, 330), ThemeScript.BRASS_SHADOW, false, 2.0)
		for sy in [255.0, 365.0, 470.0]:
			draw_rect(Rect2(shelf_x - 8, sy, shelf_w + 16, 14), Color("#4A3526"), true)
		for ti in range(3):
			var tx: float = shelf_x + 42.0 + float(ti) * 110.0
			draw_rect(Rect2(tx, 197, 68, 58), Color("#B8B2A4"), true)
			draw_rect(Rect2(tx, 191, 68, 10), Color("#7D786E"), true)
			draw_rect(Rect2(tx, 197, 68, 58), Color("#2E2620"), false, 2.0)
			draw_rect(Rect2(tx + 12, 215, 44, 22), Color("#EDE2CC"), true)
		for ji in range(4):
			var jx: float = shelf_x + 28.0 + float(ji) * 86.0
			draw_rect(Rect2(jx, 315, 56, 50), Color("#8B6D4B"), true)
			draw_rect(Rect2(jx, 315, 56, 50), Color("#2E2620"), false, 2.0)
		draw_rect(Rect2(138, 126, 318, 438), Color(0.08, 0.08, 0.10, 0.56), true)
		draw_rect(Rect2(142, 130, 310, 430), Color("#1E1A18"), false, 6.0)

	func _draw_becker_cafe(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#1E2026"), true)
		var win_r := Rect2(120, 74, w - 240, 590)
		draw_rect(win_r, Color("#18202B"), true)
		draw_rect(Rect2(win_r.position.x, win_r.position.y, win_r.size.x, win_r.size.y * 0.60), Color("#1C2533"), true)

		var street_y: float = win_r.end.y - 120
		draw_rect(Rect2(win_r.position.x, street_y, win_r.size.x, 120), Color("#161B24"), true)
		for l_idx in range(5):
			var lx: float = win_r.position.x + 150.0 + float(l_idx) * 320.0
			draw_rect(Rect2(lx - 4, street_y - 150, 8, 162), Color("#14171D"), true)
			draw_circle(Vector2(lx, street_y - 154), 56.0, Color(0.95, 0.78, 0.42, 0.14))
			draw_circle(Vector2(lx, street_y - 154), 14.0, Color("#EED08B"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(lx - 10, street_y + 4),
				Vector2(lx + 10, street_y + 4),
				Vector2(lx + 26, win_r.end.y),
				Vector2(lx - 26, win_r.end.y),
			]), Color(0.92, 0.74, 0.38, 0.16))

		var bld_heights: Array[float] = [240.0, 310.0, 210.0, 285.0, 250.0, 330.0]
		for bi in range(bld_heights.size()):
			var bx: float = win_r.position.x + float(bi) * 280.0
			var bh: float = bld_heights[bi]
			draw_rect(Rect2(bx, street_y - bh, 265, bh), Color("#131822"), true)
			for wy in range(3):
				for wx in range(3):
					var lit: bool = ((bi + wx + wy) % 4 == 0)
					draw_rect(
						Rect2(bx + 32 + float(wx) * 68, street_y - bh + 34 + float(wy) * 62, 24, 34),
						Color("#C99E54") if lit else Color("#1D2430"),
						true
					)

		for ri in range(44):
			var rx: float = win_r.position.x + fmod(float(ri) * 73.0, win_r.size.x)
			var ry: float = win_r.position.y + fmod(float(ri) * 131.0, win_r.size.y - 60.0)
			draw_line(Vector2(rx, ry), Vector2(rx - 14.0, ry + 58.0), Color(0.76, 0.82, 0.88, 0.16), 1.5)

		draw_rect(Rect2(0, 0, 120, h), Color("#2A1D16"), true)
		draw_rect(Rect2(w - 120, 0, 120, h), Color("#2A1D16"), true)
		draw_rect(Rect2(0, 0, w, 74), Color("#241913"), true)
		draw_rect(Rect2(0, 664, w, h - 664), Color("#2B1E16"), true)
		for mx in [1, 2, 3]:
			var px: float = win_r.position.x + win_r.size.x * (float(mx) / 4.0)
			draw_rect(Rect2(px - 10, win_r.position.y, 20, win_r.size.y), Color("#2D2018"), true)
			draw_line(Vector2(px - 10, win_r.position.y), Vector2(px - 10, win_r.end.y), ThemeScript.BRASS_SHADOW, 2.0)
		draw_rect(Rect2(win_r.position.x, win_r.position.y + 340, win_r.size.x, 16), Color("#2D2018"), true)
		draw_rect(win_r, ThemeScript.BRASS_SHADOW, false, 4.0)

		var booth_l := Rect2(120, 490, 220, 260)
		var booth_r := Rect2(w - 340, 490, 220, 260)
		draw_rect(booth_l, Color("#4E2623"), true)
		draw_rect(booth_l, Color("#241210"), false, 3.0)
		draw_rect(booth_r, Color("#4E2623"), true)
		draw_rect(booth_r, Color("#241210"), false, 3.0)

		var lamp_pos := Vector2(360.0, 560.0)
		draw_circle(lamp_pos + Vector2(0, -24), 260.0, Color(0.96, 0.78, 0.42, 0.14))
		draw_circle(lamp_pos + Vector2(0, -24), 120.0, Color(0.98, 0.84, 0.50, 0.22))
		draw_rect(Rect2(lamp_pos.x - 24, lamp_pos.y + 92, 48, 12), ThemeScript.BRASS_PRIMARY, true)
		draw_rect(Rect2(lamp_pos.x - 5, lamp_pos.y - 6, 10, 100), ThemeScript.BRASS_PRIMARY, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(lamp_pos.x - 32, lamp_pos.y - 44),
			Vector2(lamp_pos.x + 32, lamp_pos.y - 44),
			Vector2(lamp_pos.x + 56, lamp_pos.y - 4),
			Vector2(lamp_pos.x - 56, lamp_pos.y - 4),
		]), Color("#C89246"))
		draw_rect(Rect2(lamp_pos.x - 42, lamp_pos.y - 4, 84, 8), Color("#F2DFAD"), true)

		var tbl := PackedVector2Array([
			Vector2(200, 668),
			Vector2(w - 200, 668),
			Vector2(w - 40, h),
			Vector2(40, h),
		])
		draw_colored_polygon(tbl, Color("#C9BAA3"))
		draw_polyline(PackedVector2Array([tbl[0], tbl[1], tbl[2], tbl[3], tbl[0]]), ThemeScript.BRASS_SHADOW, 3.0)
		draw_rect(Rect2(w - 430, 634, 62, 34), Color("#EFE6D5"), true)
		draw_rect(Rect2(w - 440, 666, 82, 8), Color("#DCD0BA"), true)
		draw_rect(Rect2(w - 340, 646, 54, 22), Color("#EFE6D5"), true)
		draw_line(Vector2(w - 405, 626), Vector2(w - 400, 594), Color(0.92, 0.88, 0.80, 0.34), 2.5)
		draw_line(Vector2(w - 388, 624), Vector2(w - 382, 588), Color(0.92, 0.88, 0.80, 0.28), 2.0)
		draw_rect(Rect2(0, 0, w, h), Color(0.06, 0.05, 0.05, 0.10), true)

	func _draw_alley_tavern(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#221914"), true)
		draw_rect(Rect2(0, 0, w, h * 0.54), Color("#38281E"), true)
		for beam_i in range(4):
			var by: float = 18.0 + float(beam_i) * 116.0
			if beam_i == 0:
				draw_rect(Rect2(0, by - 18, w, 46), Color("#241912"), true)
				draw_line(Vector2(0, by + 28), Vector2(w, by + 28), ThemeScript.BRASS_SHADOW, 2.0)
		for post_x in [180.0, 560.0, 1360.0, 1740.0]:
			draw_rect(Rect2(post_x - 16, 42, 32, h), Color("#2A1D15"), true)
			draw_line(Vector2(post_x + 16, 42), Vector2(post_x + 16, h), Color("#4A3527"), 2.0)

		var win_r := Rect2(260, 150, 230, 300)
		draw_rect(win_r.grow(14), Color("#1F1510"), true)
		draw_rect(win_r, Color("#242D36"), true)
		draw_rect(Rect2(win_r.position.x, win_r.end.y - 70, win_r.size.x, 70), Color("#1A2027"), true)
		draw_rect(win_r, Color(0.76, 0.78, 0.74, 0.14), true)
		draw_rect(Rect2(win_r.position.x + win_r.size.x * 0.5 - 5, win_r.position.y, 10, win_r.size.y), Color("#1F1510"), true)
		draw_rect(Rect2(win_r.position.x, win_r.position.y + win_r.size.y * 0.48, win_r.size.x, 10), Color("#1F1510"), true)
		draw_rect(win_r, ThemeScript.BRASS_SHADOW, false, 2.0)

		var shelf_r := Rect2(1420, 170, 280, 16)
		draw_rect(shelf_r, Color("#261A12"), true)
		draw_rect(Rect2(1420, 310, 280, 16), Color("#261A12"), true)
		for bi in range(5):
			var bx: float = 1438.0 + float(bi) * 48.0
			var bh: float = 88.0 + float((bi * 13) % 24)
			var col := Color("#3D2B1F") if bi % 2 == 0 else Color("#2C3B2B")
			draw_rect(Rect2(bx, 170 - bh, 30, bh), col, true)
			draw_rect(Rect2(bx + 9, 170 - bh - 24, 12, 26), col, true)
			draw_rect(Rect2(bx + 4, 170 - bh + 22, 22, 28), Color("#D9CBB0"), true)

		for sx in [740.0, 1180.0]:
			var sconce := Vector2(sx, 265.0)
			draw_circle(sconce, 210.0, Color(0.95, 0.72, 0.36, 0.10))
			draw_circle(sconce, 96.0, Color(0.96, 0.78, 0.42, 0.16))
			draw_rect(Rect2(sconce.x - 10, sconce.y + 18, 20, 34), ThemeScript.BRASS_SHADOW, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(sconce.x - 22, sconce.y - 24),
				Vector2(sconce.x + 22, sconce.y - 24),
				Vector2(sconce.x + 34, sconce.y + 18),
				Vector2(sconce.x - 34, sconce.y + 18),
			]), Color("#C9964B"))

		draw_rect(Rect2(0, h * 0.54, w, h * 0.46), Color("#2B1F17"), true)
		draw_line(Vector2(0, h * 0.54), Vector2(w, h * 0.54), ThemeScript.BRASS_SHADOW, 3.0)

		var tbl := PackedVector2Array([
			Vector2(170, 668),
			Vector2(w - 170, 668),
			Vector2(w - 20, h),
			Vector2(20, h),
		])
		draw_colored_polygon(tbl, Color("#4D3524"))
		draw_polyline(PackedVector2Array([tbl[0], tbl[1], tbl[2], tbl[3], tbl[0]]), Color("#2A1B12"), 3.0)
		for g in range(5):
			var gy: float = 706.0 + float(g) * 66.0
			draw_line(Vector2(120, gy), Vector2(w - 120, gy), Color(0.16, 0.10, 0.06, 0.25), 2.0)

		var mug_x: float = 420.0
		var mug_y: float = 610.0
		draw_rect(Rect2(mug_x, mug_y, 58, 72), Color("#302116"), true)
		draw_rect(Rect2(mug_x + 4, mug_y + 4, 50, 26), Color("#6A4B2A"), true)
		draw_rect(Rect2(mug_x + 2, mug_y - 4, 54, 14), Color("#E6DCC6"), true)
		draw_arc(Vector2(mug_x + 60, mug_y + 36), 16.0, -PI * 0.45, PI * 0.45, 14, Color("#8F7C66"), 6.0)
		draw_rect(Rect2(mug_x, mug_y, 58, 72), Color("#B8AA92"), false, 2.0)

		draw_rect(Rect2(w - 460, 646, 118, 28), Color("#E3D4B0"), true)
		draw_rect(Rect2(w - 460, 646, 118, 28), ThemeScript.BRASS_SHADOW, false, 2.0)
		draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.05, 0.03, 0.14), true)

	func _draw_hospital_clinic(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#C9CFC8"), true)
		draw_rect(Rect2(0, 0, w, h * 0.46), Color("#D2D7CF"), true)
		draw_rect(Rect2(0, h * 0.46, w, h * 0.54), Color("#8B9B91"), true)
		draw_rect(Rect2(0, h * 0.45, w, 14), Color("#5D6B62"), true)
		draw_line(Vector2(0, h * 0.45), Vector2(w, h * 0.45), Color("#46524B"), 2.0)
		for ty in range(int(h * 0.48), int(h * 0.80), 42):
			draw_line(Vector2(0, float(ty)), Vector2(w, float(ty)), Color(0.32, 0.38, 0.35, 0.24), 1.5)
		for tx in range(0, int(w), 88):
			draw_line(Vector2(float(tx), h * 0.47), Vector2(float(tx), h * 0.80), Color(0.32, 0.38, 0.35, 0.20), 1.5)

		for l_x in [440.0, 960.0, 1480.0]:
			draw_line(Vector2(l_x, 0), Vector2(l_x, 128), Color("#4A514C"), 5.0)
			draw_circle(Vector2(l_x, 140), 220.0, Color(0.95, 0.90, 0.74, 0.14))
			draw_circle(Vector2(l_x, 140), 28.0, Color("#EAE1C4"))
			draw_arc(Vector2(l_x, 140), 28.0, 0.0, TAU, 24, ThemeScript.BRASS_SHADOW, 2.0)

		var door_r := Rect2(220, 196, 260, 520)
		draw_rect(door_r.grow(14), Color("#4B4740"), true)
		draw_rect(door_r, Color("#6C6356"), true)
		draw_rect(Rect2(door_r.position.x + 28, door_r.position.y + 34, 204, 190), Color("#585147"), false, 3.0)
		draw_rect(Rect2(door_r.position.x + 28, door_r.position.y + 260, 204, 224), Color("#585147"), false, 3.0)
		draw_circle(Vector2(door_r.end.x - 32, door_r.position.y + 292), 10.0, ThemeScript.BRASS_PRIMARY)
		var plaque := Rect2(door_r.position.x + 48, door_r.position.y + 124, 164, 48)
		draw_rect(plaque, ThemeScript.BRASS_PRIMARY, true)
		draw_rect(plaque, ThemeScript.BG_WALNUT_DARK, false, 2.0)
		var pf: Font = ThemeScript.get_serif_bold_font()
		draw_string(pf, Vector2(plaque.position.x + 20, plaque.position.y + 31), "內科主任", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ThemeScript.INK_PRIMARY)

		var door_r2 := Rect2(w - 480, 196, 260, 520)
		draw_rect(door_r2.grow(14), Color("#4B4740"), true)
		draw_rect(door_r2, Color("#6C6356"), true)
		draw_rect(Rect2(door_r2.position.x + 28, door_r2.position.y + 34, 204, 190), Color("#585147"), false, 3.0)
		draw_rect(Rect2(door_r2.position.x + 28, door_r2.position.y + 260, 204, 224), Color("#585147"), false, 3.0)
		draw_circle(Vector2(door_r2.position.x + 32, door_r2.position.y + 292), 10.0, ThemeScript.BRASS_PRIMARY)

		var bench_r := Rect2(560, 580, 800, 146)
		draw_rect(Rect2(bench_r.position.x + 20, bench_r.end.y, 18, 60), Color("#3A2A1E"), true)
		draw_rect(Rect2(bench_r.end.x - 38, bench_r.end.y, 18, 60), Color("#3A2A1E"), true)
		draw_rect(Rect2(bench_r.position.x, bench_r.position.y, bench_r.size.x, 76), Color("#6A4B34"), true)
		draw_rect(Rect2(bench_r.position.x, bench_r.position.y + 82, bench_r.size.x, 42), Color("#5A3E2A"), true)
		draw_rect(bench_r, Color("#3A2A1E"), false, 2.5)
		draw_line(Vector2(bench_r.position.x + 20, bench_r.position.y + 36), Vector2(bench_r.end.x - 20, bench_r.position.y + 36), Color("#463122"), 2.0)

		draw_rect(Rect2(0, 718, w, h - 718), Color("#6E716A"), true)
		draw_rect(Rect2(0, 0, w, h), Color(0.10, 0.12, 0.11, 0.22), true)

	func _draw_potsdam_chess(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#24201B"), true)
		draw_rect(Rect2(0, 0, w, h * 0.56), Color("#38312A"), true)
		var win_r := Rect2(140, 120, 420, 460)
		draw_rect(win_r.grow(16), Color("#1E1813"), true)
		draw_rect(win_r, Color("#2A3540"), true)
		draw_rect(Rect2(win_r.position.x, win_r.end.y - 120, 420, 120), Color("#1E252D"), true)
		draw_rect(Rect2(win_r.position.x + 206, win_r.position.y, 8, win_r.size.y), Color("#1E1813"), true)
		draw_rect(Rect2(win_r.position.x, win_r.position.y + 226, win_r.size.x, 8), Color("#1E1813"), true)
		var clock_c := Vector2(w - 300.0, 250.0)
		draw_circle(clock_c, 82.0, ThemeScript.BRASS_SHADOW)
		draw_circle(clock_c, 74.0, ThemeScript.PAPER_LEDGER)
		draw_line(clock_c, clock_c + Vector2(0, -46), ThemeScript.INK_PRIMARY, 4.0)
		draw_line(clock_c, clock_c + Vector2(36, 12), ThemeScript.INK_PRIMARY, 3.0)
		draw_circle(Vector2(w * 0.5, 196.0), 260.0, Color(0.96, 0.80, 0.44, 0.10))
		var tbl := PackedVector2Array([Vector2(180, 670), Vector2(w - 180, 670), Vector2(w - 40, h), Vector2(40, h)])
		draw_colored_polygon(tbl, Color("#4D3525"))
		draw_polyline(PackedVector2Array([tbl[0], tbl[1], tbl[2], tbl[3], tbl[0]]), ThemeScript.BRASS_SHADOW, 3.0)
		var board_x: float = 340.0
		var board_y: float = 696.0
		var cell: float = 28.0
		for r in range(4):
			for c in range(8):
				var sq_col := Color("#D8CBB0") if (r + c) % 2 == 0 else Color("#3A2B1F")
				draw_rect(Rect2(board_x + float(c) * cell, board_y + float(r) * (cell * 0.55), cell, cell * 0.55), sq_col, true)
		draw_rect(Rect2(board_x - 4, board_y - 4, cell * 8 + 8, cell * 2.2 + 8), ThemeScript.BRASS_SHADOW, false, 2.0)

	func _draw_corner_beerhall(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#261B14"), true)
		draw_rect(Rect2(0, 0, w, h * 0.55), Color("#463122"), true)
		for px in [160.0, 620.0, 1300.0, 1760.0]:
			draw_rect(Rect2(px - 18, 0, 36, h), Color("#2A1C13"), true)
		var lamp_c := Vector2(w * 0.5, 220.0)
		draw_circle(lamp_c, 320.0, Color(0.95, 0.72, 0.34, 0.11))
		draw_colored_polygon(PackedVector2Array([
			Vector2(lamp_c.x - 66, lamp_c.y - 34),
			Vector2(lamp_c.x + 66, lamp_c.y - 34),
			Vector2(lamp_c.x + 98, lamp_c.y + 18),
			Vector2(lamp_c.x - 98, lamp_c.y + 18),
		]), Color("#B8823D"))
		var barrel := Rect2(w - 380, 380, 190, 260)
		draw_rect(barrel, Color("#3B281B"), true)
		draw_rect(Rect2(barrel.position.x - 4, barrel.position.y + 38, barrel.size.x + 8, 12), Color("#56504A"), true)
		draw_rect(Rect2(barrel.position.x - 4, barrel.end.y - 50, barrel.size.x + 8, 12), Color("#56504A"), true)
		var tbl := PackedVector2Array([Vector2(140, 668), Vector2(w - 140, 668), Vector2(w - 10, h), Vector2(10, h)])
		draw_colored_polygon(tbl, Color("#583C28"))
		draw_polyline(PackedVector2Array([tbl[0], tbl[1], tbl[2], tbl[3], tbl[0]]), Color("#2A1A10"), 3.0)
		for mx in [360.0, 448.0]:
			draw_rect(Rect2(mx, 616, 48, 62), Color("#D2C4A8"), true)
			draw_rect(Rect2(mx + 2, 608, 44, 12), Color("#EFE6D5"), true)
			draw_rect(Rect2(mx, 616, 48, 62), Color("#7D6E59"), false, 2.0)

	func _draw_press_tavern(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#1E1A18"), true)
		draw_rect(Rect2(0, 0, w, h * 0.56), Color("#2D2926"), true)
		var rack := Rect2(140, 160, 340, 280)
		draw_rect(rack, Color("#241F1B"), true)
		draw_rect(rack, ThemeScript.BRASS_SHADOW, false, 2.0)
		for ri in range(3):
			var ry: float = rack.position.y + 30.0 + float(ri) * 82.0
			draw_rect(Rect2(rack.position.x + 18, ry, 304, 14), Color("#463A2E"), true)
			for ni in range(4):
				draw_rect(Rect2(rack.position.x + 28 + float(ni) * 70, ry - 40, 56, 40), Color("#D8CEB8"), true)
		draw_circle(Vector2(w * 0.5, 210.0), 270.0, Color(0.92, 0.78, 0.48, 0.10))
		var tbl := PackedVector2Array([Vector2(160, 668), Vector2(w - 160, 668), Vector2(w - 20, h), Vector2(20, h)])
		draw_colored_polygon(tbl, Color("#3B2B22"))
		draw_polyline(PackedVector2Array([tbl[0], tbl[1], tbl[2], tbl[3], tbl[0]]), Color("#201610"), 3.0)
		draw_rect(Rect2(320, 646, 260, 26), Color("#E3D6BC"), true)
		draw_rect(Rect2(320, 646, 260, 26), Color("#5E5245"), false, 2.0)
		for ln in range(3):
			draw_line(Vector2(342, 654 + float(ln) * 6), Vector2(548, 654 + float(ln) * 6), Color("#2D2824"), 1.5)

	func _draw_hartenstein_study(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#211914"), true)
		draw_rect(Rect2(0, 0, w, h * 0.62), Color("#352820"), true)
		draw_rect(Rect2(0, 0, w, 46), Color("#1A130F"), true)
		draw_line(Vector2(0, 46), Vector2(w, 46), ThemeScript.BRASS_SHADOW, 2.5)
		var shelf_specs: Array[Rect2] = [
			Rect2(110, 118, 420, 520),
			Rect2(w - 530, 118, 420, 520),
		]
		var spine_colors: Array[Color] = [
			Color("#4A2B26"),
			Color("#2B3B31"),
			Color("#57432B"),
			Color("#363B48"),
			Color("#63523B"),
		]
		for si in range(shelf_specs.size()):
			var sr: Rect2 = shelf_specs[si]
			draw_rect(sr, Color("#241912"), true)
			draw_rect(sr, Color("#4D3626"), false, 4.0)
			for r in range(4):
				var sy: float = sr.position.y + 116.0 + float(r) * 124.0
				draw_rect(Rect2(sr.position.x + 12, sy, sr.size.x - 24, 14), Color("#4A3424"), true)
				for bi in range(8):
					if (si == 1 and r == 2 and bi >= 5) or (si == 0 and r == 3 and bi <= 2):
						continue
					var bx: float = sr.position.x + 24.0 + float(bi) * 46.0
					var bh: float = 68.0 + float((bi * 13 + r * 7 + si * 5) % 24)
					var col: Color = spine_colors[(bi + r + si) % spine_colors.size()]
					draw_rect(Rect2(bx, sy - bh, 34, bh), col, true)
					draw_rect(Rect2(bx, sy - bh, 34, bh), Color("#1E1611"), false, 1.5)
					draw_line(Vector2(bx + 5, sy - bh + 16), Vector2(bx + 29, sy - bh + 16), ThemeScript.BRASS_SHADOW, 1.5)
		var win_r := Rect2(w * 0.5 - 210, 128, 420, 410)
		draw_rect(win_r.grow(16), Color("#1D1510"), true)
		draw_rect(win_r, Color("#1A222E"), true)
		draw_rect(Rect2(win_r.position.x + 206, win_r.position.y, 8, win_r.size.y), Color("#1D1510"), true)
		draw_rect(Rect2(win_r.position.x, win_r.position.y + 200, win_r.size.x, 8), Color("#1D1510"), true)
		var crate_l := Rect2(106, 566, 178, 126)
		draw_rect(crate_l, Color("#634930"), true)
		draw_rect(crate_l, Color("#2E2014"), false, 3.0)
		for slat in range(3):
			var ly: float = crate_l.position.y + 32.0 + float(slat) * 32.0
			draw_line(Vector2(crate_l.position.x, ly), Vector2(crate_l.end.x, ly), Color("#382718"), 2.5)
		draw_rect(Rect2(crate_l.position.x + 16, crate_l.position.y - 26, 42, 28), Color("#4A2B26"), true)
		draw_rect(Rect2(crate_l.position.x + 64, crate_l.position.y - 20, 56, 22), Color("#363B48"), true)
		draw_rect(Rect2(crate_l.position.x + 124, crate_l.position.y - 16, 40, 18), Color("#D8CEB8"), true)
		var tbl := PackedVector2Array([Vector2(130, 668), Vector2(w - 130, 668), Vector2(w - 20, h), Vector2(20, h)])
		draw_colored_polygon(tbl, Color("#402D20"))
		draw_polyline(PackedVector2Array([tbl[0], tbl[1], tbl[2], tbl[3], tbl[0]]), ThemeScript.BRASS_SHADOW, 3.0)
		var lamp_c := Vector2(362.0, 562.0)
		draw_circle(lamp_c + Vector2(0, 14), 290.0, Color(0.95, 0.80, 0.42, 0.13))
		draw_circle(lamp_c + Vector2(0, 18), 155.0, Color(0.96, 0.84, 0.50, 0.14))
		draw_rect(Rect2(lamp_c.x - 32, lamp_c.y + 84, 64, 18), ThemeScript.BRASS_SHADOW, true)
		draw_rect(Rect2(lamp_c.x - 7, lamp_c.y + 12, 14, 74), ThemeScript.BRASS_PRIMARY, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(lamp_c.x - 42, lamp_c.y - 34),
			Vector2(lamp_c.x + 42, lamp_c.y - 34),
			Vector2(lamp_c.x + 72, lamp_c.y + 18),
			Vector2(lamp_c.x - 72, lamp_c.y + 18),
		]), Color("#C8A866"))
		draw_rect(Rect2(lamp_c.x - 62, lamp_c.y + 14, 124, 6), Color("#EAE0C8"), true)
		var pot_c := Vector2(w - 260.0, 648.0)
		draw_rect(Rect2(pot_c.x - 36, pot_c.y + 18, 72, 10), Color("#CFC9BE"), true)
		draw_circle(pot_c, 28.0, Color("#DDD6C9"))
		draw_arc(pot_c, 28.0, 0.0, TAU, 24, Color("#6D675F"), 2.0)
		draw_arc(pot_c + Vector2(28, -2), 12.0, -PI * 0.5, PI * 0.5, 16, Color("#CFC9BE"), 4.0)
		draw_line(pot_c + Vector2(-24, -2), pot_c + Vector2(-42, -14), Color("#DDD6C9"), 6.0)
		draw_rect(Rect2(pot_c.x - 10, pot_c.y - 32, 20, 8), Color("#BDB6AA"), true)
		draw_circle(pot_c + Vector2(0, -34), 4.0, Color("#D8D2C5"))


	func _draw_prussian_club(w: float, h: float) -> void:
		draw_rect(Rect2(0, 0, w, h), Color("#1E1512"), true)
		draw_rect(Rect2(0, 0, w, h * 0.64), Color("#2E2019"), true)
		draw_rect(Rect2(0, 0, w, 44), Color("#18110E"), true)
		draw_line(Vector2(0, 44), Vector2(w, 44), ThemeScript.BRASS_SHADOW, 2.5)
		var panel_count: int = 8
		var pw: float = w / float(panel_count)
		for i in range(panel_count):
			var pr := Rect2(float(i) * pw + 18.0, 96.0, pw - 36.0, h * 0.50)
			draw_rect(pr, Color("#241813"), true)
			draw_rect(pr, Color("#4D3525"), false, 3.0)
			draw_rect(pr.grow(-14.0), Color("#38261C"), false, 1.5)
		var curtain_l := PackedVector2Array([
			Vector2(0, 44),
			Vector2(270, 44),
			Vector2(238, h * 0.66),
			Vector2(0, h * 0.66),
		])
		var curtain_r := PackedVector2Array([
			Vector2(w - 270, 44),
			Vector2(w, 44),
			Vector2(w, h * 0.66),
			Vector2(w - 238, h * 0.66),
		])
		draw_colored_polygon(curtain_l, Color("#4A1E20"))
		draw_colored_polygon(curtain_r, Color("#4A1E20"))
		for fold in range(4):
			var fx_l: float = 44.0 + float(fold) * 52.0
			draw_line(Vector2(fx_l, 48), Vector2(fx_l - 12.0, h * 0.65), Color("#311214"), 4.0)
			var fx_r: float = w - 44.0 - float(fold) * 52.0
			draw_line(Vector2(fx_r, 48), Vector2(fx_r + 12.0, h * 0.65), Color("#311214"), 4.0)
		for sx in [410.0, w - 410.0]:
			var sconce := Vector2(sx, 252.0)
			draw_circle(sconce, 240.0, Color(0.92, 0.72, 0.36, 0.11))
			draw_circle(sconce, 108.0, Color(0.96, 0.80, 0.44, 0.18))
			draw_rect(Rect2(sconce.x - 10, sconce.y + 18, 20, 40), ThemeScript.BRASS_SHADOW, true)
			draw_rect(Rect2(sconce.x - 5, sconce.y + 4, 10, 22), ThemeScript.BRASS_PRIMARY, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(sconce.x - 24, sconce.y - 26),
				Vector2(sconce.x + 24, sconce.y - 26),
				Vector2(sconce.x + 36, sconce.y + 16),
				Vector2(sconce.x - 36, sconce.y + 16),
			]), Color("#C89B54"))
			draw_rect(Rect2(sconce.x - 30, sconce.y + 14, 60, 6), Color("#EADAB0"), true)
		var tbl_rim := PackedVector2Array([
			Vector2(110, 668),
			Vector2(w - 110, 668),
			Vector2(w + 10, h),
			Vector2(-10, h),
		])
		draw_colored_polygon(tbl_rim, Color("#3A241A"))
		var tbl_felt := PackedVector2Array([
			Vector2(160, 684),
			Vector2(w - 160, 684),
			Vector2(w - 30, h),
			Vector2(30, h),
		])
		draw_colored_polygon(tbl_felt, Color("#1D4130"))
		draw_polyline(PackedVector2Array([tbl_felt[0], tbl_felt[1], tbl_felt[2], tbl_felt[3], tbl_felt[0]]), ThemeScript.BRASS_SHADOW, 3.0)
		for gx in [320.0, w - 350.0]:
			var gy: float = 618.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(gx - 22, gy),
				Vector2(gx + 22, gy),
				Vector2(gx + 18, gy + 58),
				Vector2(gx - 18, gy + 58),
			]), Color("#C9C2B6"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(gx - 19, gy + 24),
				Vector2(gx + 19, gy + 24),
				Vector2(gx + 16, gy + 56),
				Vector2(gx - 16, gy + 56),
			]), Color("#A35E24"))
			draw_line(Vector2(gx - 18, gy + 24), Vector2(gx + 18, gy + 24), Color("#D2934A"), 2.0)
			draw_rect(Rect2(gx - 20, gy + 56, 40, 6), Color("#8B8378"), true)
		var tray_x: float = w - 250.0
		draw_rect(Rect2(tray_x, 660, 88, 18), Color("#6E655A"), true)
		draw_rect(Rect2(tray_x + 12, 650, 66, 8), Color("#5E3A24"), true)
		draw_rect(Rect2(tray_x + 70, 650, 8, 8), Color("#B85038"), true)
		for wi in range(5):
			var wx: float = tray_x + 72.0 - float(wi) * 24.0
			var wy: float = 636.0 - float(wi) * 58.0
			var r_s: float = 18.0 + float(wi) * 16.0
			draw_circle(Vector2(wx, wy), r_s, Color(0.76, 0.74, 0.70, 0.065 - float(wi) * 0.008))
		for wi2 in range(4):
			var wx2: float = 340.0 + float(wi2) * 32.0
			var wy2: float = 470.0 - float(wi2) * 62.0
			draw_circle(Vector2(wx2, wy2), 26.0 + float(wi2) * 18.0, Color(0.74, 0.71, 0.66, 0.045 - float(wi2) * 0.006))
		draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.05, 0.03, 0.14), true)


class DeskGiftCigarBoxProp extends InteractivePropBase:
	var _tex: Texture2D

	func _init() -> void:
		super._init("lindner_gift", "雪茄木盒")
		name = "DeskGiftCigarBoxProp"
		custom_minimum_size = Vector2(210, 128)
		size = Vector2(210, 128)
		_tex = LoaderScript.load_texture_if_present("PROP-DESK-GIFT-LINDNER")

	func _draw() -> void:
		var oy: float = _lift_y
		if _tex != null:
			draw_texture_rect(_tex, Rect2(0, oy, size.x, size.y), false)
			return
		var shadow := Rect2(14, 24 + oy, size.x - 16, size.y - 20)
		draw_rect(shadow, ThemeScript.SHADOW_DEEP, true)
		var box_r := Rect2(8, 22 + oy, size.x - 24, size.y - 28)
		draw_rect(box_r, Color("#4D231B"), true)
		var lid_top := PackedVector2Array([
			Vector2(20, 10 + oy),
			Vector2(size.x - 6, 10 + oy),
			Vector2(size.x - 16, 22 + oy),
			Vector2(8, 22 + oy),
		])
		draw_colored_polygon(lid_top, Color("#683226"))
		draw_polyline(PackedVector2Array([lid_top[0], lid_top[1], lid_top[2], lid_top[3], lid_top[0]]), ThemeScript.BRASS_SHADOW, 2.0)
		draw_rect(box_r, Color("#2E140F"), false, 2.5)
		draw_rect(box_r.grow(-8.0), ThemeScript.BRASS_SHADOW, false, 1.5)
		var voucher_pts := PackedVector2Array([
			Vector2(box_r.end.x - 52, box_r.position.y - 6),
			Vector2(box_r.end.x - 12, box_r.position.y - 12),
			Vector2(box_r.end.x - 6, box_r.position.y + 12),
			Vector2(box_r.end.x - 46, box_r.position.y + 16),
		])
		draw_colored_polygon(voucher_pts, ThemeScript.PAPER_NOTE_YELLOW)
		draw_polyline(PackedVector2Array([voucher_pts[0], voucher_pts[1], voucher_pts[2], voucher_pts[3], voucher_pts[0]]), ThemeScript.BRASS_SHADOW, 1.2)
		var clasp := Rect2(box_r.get_center().x - 18, box_r.position.y + 22, 36, 18)
		draw_rect(clasp, ThemeScript.BRASS_PRIMARY, true)
		draw_rect(clasp, ThemeScript.BG_WALNUT_DARK, false, 1.5)
		draw_circle(clasp.get_center(), 3.0, ThemeScript.BG_WALNUT_DARK)
		var rim := _rim_color()
		if rim.a > 0.0:
			draw_rect(box_r.grow(3.0), rim, false, 3.0)
