class_name OfficeTheme
extends RefCounted

const BG_WALNUT_DARK := Color("#2B1F19")
const BG_WALNUT_MID := Color("#3D2C22")
const BG_WALNUT_LIGHT := Color("#4E392C")
const BG_DESK_BLOTTER := Color("#24332C")
const BG_DESK_BLOTTER_EDGE := Color("#1D2923")
const BG_WALL_PANEL := Color("#332B24")
const BG_WALL_PLASTER := Color("#473C31")
const BG_WALL_SHADOW := Color("#261F19")
const PAPER_DOC := Color("#EFE6D5")
const PAPER_NEWSPAPER := Color("#E5DEC9")
const PAPER_LEDGER := Color("#EAE0C8")
const PAPER_NOTE_YELLOW := Color("#EFE0A8")
const FOLDER_KRAFT := Color("#C9B08A")
const FOLDER_KRAFT_DARK := Color("#A88E68")
const CARBON_LIGHT := Color("#D8DEE3")
const PAPER_BORDER := Color("#B8AA92")
const INK_PRIMARY := Color("#231F1D")
const INK_SECONDARY := Color("#524B45")
const INK_MUTED := Color("#787067")
const INK_ON_DARK := Color("#EAE2D3")
const BRASS_PRIMARY := Color("#A88B53")
const BRASS_HOVER := Color("#C4A76B")
const BRASS_SHADOW := Color("#6E5A35")
const BAKELITE_DARK := Color("#201D1B")
const BAKELITE_MID := Color("#34302C")
const BAKELITE_HIGHLIGHT := Color("#4B453F")
const STAMP_APPROVE := Color("#26533D")
const STAMP_REDUCE := Color("#35516B")
const STAMP_REJECT := Color("#8C2D28")
const STAMP_PROSECUTE := Color("#4A2B4F")
const PEN_GREY_INK := Color("#4D555B")
const PENCIL_HINT := Color("#594D41")
const RED_PENCIL_LINE := Color("#B2322A")
const MAP_LAND := Color("#D9CBB0")
const MAP_NEIGHBOR := Color("#C8BBA0")
const MAP_WATER := Color("#7F929A")
const MAP_RAIL := Color("#5A4636")
const GLASS_FROST := Color("#8B8E82")

const SKY_MORNING := Color("#C9D2D8")
const SKY_NOON := Color("#D5D9D2")
const SKY_AFTERNOON := Color("#CFC0A8")
const SKY_DUSK := Color("#7B6A5E")
const OVERLAY_SCRIM := Color(0.145, 0.110, 0.088, 0.78)
const SHADOW_SOFT := Color(0.09, 0.06, 0.04, 0.42)
const SHADOW_DEEP := Color(0.06, 0.04, 0.03, 0.62)

const VIEWPORT_WIDTH: int = 1920
const VIEWPORT_HEIGHT: int = 1080
const SAFE_MARGIN: int = 32
const MIN_GRAB_MARGIN: int = 120
const RED_LINE_WIDTH: float = 3.0
const PRESS_OFFSET_Y: float = 2.0

const FONT_HEADLINE: int = 34
const FONT_SUBHEAD: int = 24
const FONT_HEADER: int = 24
const FONT_STAMP: int = 22
const FONT_MONO: int = 18
const FONT_BODY: int = 18
const FONT_BODY_MIN: int = 17
const FONT_META: int = 15

const VIEW_TRANS_DURATION: float = 0.32
const PAPER_TRANS_DURATION: float = 0.28
const STAMP_PRESS_DURATION: float = 0.12
const DOCK_SLIDE_DURATION: float = 0.30

const SERIF_FONT_PATH: String = "res://assets/fonts/NotoSerifTC-VF.ttf"
const TYPEWRITER_FONT_PATH: String = "res://assets/fonts/SpecialElite-Regular.ttf"
const OPENTYPE_TAG_WGHT: int = 2003265652

static var _cached_serif_regular: Font = null
static var _cached_serif_bold: Font = null
static var _cached_typewriter: Font = null


static func _load_font_file(path: String) -> FontFile:
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is FontFile:
			return res as FontFile
	if FileAccess.file_exists(path):
		var ff := FontFile.new()
		if ff.load_dynamic_font(path) == OK:
			return ff
	return null


static func get_serif_font() -> Font:
	if _cached_serif_regular != null:
		return _cached_serif_regular
	var base: FontFile = _load_font_file(SERIF_FONT_PATH)
	if base != null:
		var fv := FontVariation.new()
		fv.base_font = base
		fv.variation_opentype = {OPENTYPE_TAG_WGHT: 450}
		_cached_serif_regular = fv
		return _cached_serif_regular
	_cached_serif_regular = ThemeDB.fallback_font
	return _cached_serif_regular


static func get_serif_bold_font() -> Font:
	if _cached_serif_bold != null:
		return _cached_serif_bold
	var base: FontFile = _load_font_file(SERIF_FONT_PATH)
	if base != null:
		var fv := FontVariation.new()
		fv.base_font = base
		fv.variation_opentype = {OPENTYPE_TAG_WGHT: 700}
		_cached_serif_bold = fv
		return _cached_serif_bold
	_cached_serif_bold = ThemeDB.fallback_font
	return _cached_serif_bold


static func get_typewriter_font() -> Font:
	if _cached_typewriter != null:
		return _cached_typewriter
	var base: FontFile = _load_font_file(TYPEWRITER_FONT_PATH)
	var cjk_fallback: Font = get_serif_font()
	if base != null:
		var fv := FontVariation.new()
		fv.base_font = base
		fv.fallbacks = [cjk_fallback]
		_cached_typewriter = fv
		return _cached_typewriter
	_cached_typewriter = cjk_fallback
	return _cached_typewriter


static func make_box(
	bg_color: Color,
	border_color: Color,
	border_width: int = 2,
	margin_h: int = 0,
	margin_v: int = 0
) -> StyleBoxFlat:
	var eff_bw: int = 0 if border_width <= 0 else max(border_width, 2)
	var box := StyleBoxFlat.new()
	box.bg_color = bg_color
	box.border_color = border_color
	box.border_width_left = eff_bw
	box.border_width_top = eff_bw
	box.border_width_right = eff_bw
	box.border_width_bottom = eff_bw
	box.corner_radius_top_left = 0
	box.corner_radius_top_right = 0
	box.corner_radius_bottom_right = 0
	box.corner_radius_bottom_left = 0
	box.content_margin_left = margin_h
	box.content_margin_right = margin_h
	box.content_margin_top = margin_v
	box.content_margin_bottom = margin_v
	return box


static func apply_label_style(label: Label, font_size: int, color: Color, force_typewriter: bool = false, force_bold: bool = false) -> void:
	label.add_theme_font_size_override("font_size", max(font_size, FONT_META))
	label.add_theme_color_override("font_color", color)
	if force_typewriter or font_size == FONT_MONO:
		label.add_theme_font_override("font", get_typewriter_font())
	elif force_bold or font_size >= FONT_SUBHEAD:
		label.add_theme_font_override("font", get_serif_bold_font())
	else:
		label.add_theme_font_override("font", get_serif_font())


static func apply_button_style(
	btn: Button,
	normal_bg: Color,
	hover_bg: Color,
	border_color: Color,
	text_color: Color,
	font_size: int = FONT_BODY,
	border_width: int = 2,
	pad_h: int = 14,
	pad_v: int = 8,
	hover_border: Color = BRASS_HOVER
) -> void:
	var eff_bw: int = max(border_width, 2)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", max(font_size, FONT_META))
	if font_size >= FONT_SUBHEAD:
		btn.add_theme_font_override("font", get_serif_bold_font())
	else:
		btn.add_theme_font_override("font", get_serif_font())
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_disabled_color", INK_MUTED)
	btn.add_theme_stylebox_override("normal", make_box(normal_bg, border_color, eff_bw, pad_h, pad_v))
	btn.add_theme_stylebox_override("hover", make_box(hover_bg, hover_border, eff_bw, pad_h, pad_v))
	btn.add_theme_stylebox_override("pressed", make_box(hover_bg.darkened(0.12), border_color, eff_bw, pad_h, pad_v + int(PRESS_OFFSET_Y)))
	btn.add_theme_stylebox_override("disabled", make_box(normal_bg, border_color, 2, pad_h, pad_v))


static func apply_slider_style(slider: HSlider, fill_color: Color = BRASS_PRIMARY) -> void:
	slider.focus_mode = Control.FOCUS_NONE
	slider.custom_minimum_size = Vector2(180, 28)
	var track := make_box(BG_WALNUT_DARK, BRASS_SHADOW, 2, 0, 5)
	var grab := make_box(fill_color, INK_PRIMARY, 2, 0, 0)
	var grab_area := make_box(fill_color, BRASS_SHADOW, 2, 0, 5)
	var grab_area_hi := make_box(fill_color.lightened(0.15), BRASS_HOVER, 2, 0, 5)
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", grab_area)
	slider.add_theme_stylebox_override("grabber_area_highlight", grab_area_hi)
	var tex_normal := _make_grabber_texture(fill_color, BRASS_HOVER)
	var tex_hi := _make_grabber_texture(fill_color.lightened(0.18), INK_ON_DARK)
	slider.add_theme_icon_override("grabber", tex_normal)
	slider.add_theme_icon_override("grabber_highlight", tex_hi)
	slider.add_theme_icon_override("grabber_disabled", _make_grabber_texture(INK_MUTED, PAPER_BORDER))
	grab.bg_color = fill_color


static func _make_grabber_texture(fill: Color, border: Color) -> ImageTexture:
	var w: int = 16
	var h: int = 28
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(fill)
	for x in range(w):
		img.set_pixel(x, 0, border)
		img.set_pixel(x, h - 1, border)
	for y in range(h):
		img.set_pixel(0, y, border)
		img.set_pixel(w - 1, y, border)
	for y in range(6, h - 6):
		img.set_pixel(int(w * 0.5), y, INK_PRIMARY)
	return ImageTexture.create_from_image(img)


static func create_double_frame(
	bg_color: Color,
	outer_color: Color,
	inner_color: Color,
	outer_pad: int = 4,
	inner_pad_h: int = 12,
	inner_pad_v: int = 10
) -> Array[PanelContainer]:
	var outer := PanelContainer.new()
	outer.add_theme_stylebox_override("panel", make_box(bg_color, outer_color, 3, outer_pad, outer_pad))
	var inner := PanelContainer.new()
	inner.add_theme_stylebox_override("panel", make_box(bg_color, inner_color, 2, inner_pad_h, inner_pad_v))
	outer.add_child(inner)
	return [outer, inner]


static func sky_color_for_minutes(clock_minutes: int) -> Color:
	var t: float = clamp(float(clock_minutes) / 540.0, 0.0, 1.0)
	if t < 0.35:
		return SKY_MORNING.lerp(SKY_NOON, t / 0.35)
	if t < 0.72:
		return SKY_NOON.lerp(SKY_AFTERNOON, (t - 0.35) / 0.37)
	return SKY_AFTERNOON.lerp(SKY_DUSK, (t - 0.72) / 0.28)


static func build_base_theme() -> Theme:
	var theme := Theme.new()
	var serif: Font = get_serif_font()
	theme.default_font = serif
	theme.set_font("font", "Label", serif)
	theme.set_font("font", "Button", serif)
	theme.set_font_size("font_size", "Label", FONT_BODY)
	theme.set_font_size("font_size", "Button", FONT_BODY)
	theme.set_color("font_color", "Label", INK_PRIMARY)
	theme.set_stylebox("panel", "PanelContainer", make_box(PAPER_DOC, PAPER_BORDER, 2, 0, 0))
	return theme
