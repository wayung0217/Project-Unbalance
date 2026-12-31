class_name OfficeTheme
extends RefCounted

const BG_WALNUT_DARK := Color("#2B1F19")
const BG_WALNUT_MID := Color("#3D2C22")
const BG_DESK_BLOTTER := Color("#24332C")
const BG_WALL_PANEL := Color("#332B24")
const PAPER_DOC := Color("#EFE6D5")
const PAPER_NEWSPAPER := Color("#E5DEC9")
const PAPER_LEDGER := Color("#EAE0C8")
const PAPER_NOTE_YELLOW := Color("#EFE0A8")
const CARBON_LIGHT := Color("#D8DEE3")
const PAPER_BORDER := Color("#B8AA92")
const INK_PRIMARY := Color("#231F1D")
const INK_SECONDARY := Color("#524B45")
const INK_MUTED := Color("#787067")
const INK_ON_DARK := Color("#EAE2D3")
const BRASS_PRIMARY := Color("#A88B53")
const BRASS_HOVER := Color("#C4A76B")
const BRASS_SHADOW := Color("#6E5A35")
const STAMP_APPROVE := Color("#26533D")
const STAMP_REDUCE := Color("#35516B")
const STAMP_REJECT := Color("#8C2D28")
const STAMP_PROSECUTE := Color("#4A2B4F")
const PEN_GREY_INK := Color("#4D555B")
const RED_PENCIL_LINE := Color("#B2322A")

const SKY_MORNING := Color("#C9D2D8")
const SKY_NOON := Color("#D5D9D2")
const SKY_AFTERNOON := Color("#CFC0A8")
const SKY_DUSK := Color("#7B6A5E")
const OVERLAY_SCRIM := Color(0.168, 0.122, 0.098, 0.72)

const VIEWPORT_WIDTH: int = 1920
const VIEWPORT_HEIGHT: int = 1080
const WORLD_HEIGHT: int = 2160
const SAFE_MARGIN: int = 32
const MIN_GRAB_MARGIN: int = 120
const RED_LINE_WIDTH: float = 3.0
const PRESS_OFFSET_Y: float = 2.0
const GUIDE_BAR_HEIGHT: int = 34

const FONT_HEADLINE: int = 34
const FONT_SUBHEAD: int = 24
const FONT_HEADER: int = 24
const FONT_STAMP: int = 22
const FONT_MONO: int = 18
const FONT_BODY: int = 18
const FONT_BODY_MIN: int = 17
const FONT_META: int = 15

const VIEW_TRANS_DURATION: float = 0.36
const PAPER_TRANS_DURATION: float = 0.30
const STAMP_PRESS_DURATION: float = 0.12


static func make_box(
	bg_color: Color,
	border_color: Color,
	border_width: int = 1,
	margin_h: int = 0,
	margin_v: int = 0
) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg_color
	box.border_color = border_color
	box.border_width_left = border_width
	box.border_width_top = border_width
	box.border_width_right = border_width
	box.border_width_bottom = border_width
	box.corner_radius_top_left = 0
	box.corner_radius_top_right = 0
	box.corner_radius_bottom_right = 0
	box.corner_radius_bottom_left = 0
	box.content_margin_left = margin_h
	box.content_margin_right = margin_h
	box.content_margin_top = margin_v
	box.content_margin_bottom = margin_v
	return box


static func apply_label_style(label: Label, font_size: int, color: Color) -> void:
	label.add_theme_font_size_override("font_size", max(font_size, FONT_META))
	label.add_theme_color_override("font_color", color)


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
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", max(font_size, FONT_META))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_disabled_color", INK_MUTED)
	btn.add_theme_stylebox_override("normal", make_box(normal_bg, border_color, border_width, pad_h, pad_v))
	btn.add_theme_stylebox_override("hover", make_box(hover_bg, hover_border, border_width, pad_h, pad_v))
	btn.add_theme_stylebox_override("pressed", make_box(hover_bg.darkened(0.12), border_color, border_width, pad_h, pad_v + int(PRESS_OFFSET_Y)))
	btn.add_theme_stylebox_override("disabled", make_box(normal_bg, border_color, 1, pad_h, pad_v))


static func create_double_frame(
	bg_color: Color,
	outer_color: Color,
	inner_color: Color,
	outer_pad: int = 4,
	inner_pad_h: int = 12,
	inner_pad_v: int = 10
) -> Array[PanelContainer]:
	var outer := PanelContainer.new()
	outer.add_theme_stylebox_override("panel", make_box(bg_color, outer_color, 2, outer_pad, outer_pad))
	var inner := PanelContainer.new()
	inner.add_theme_stylebox_override("panel", make_box(bg_color, inner_color, 1, inner_pad_h, inner_pad_v))
	outer.add_child(inner)
	return [outer, inner]


static func build_base_theme() -> Theme:
	var theme := Theme.new()
	theme.set_font_size("font_size", "Label", FONT_BODY)
	theme.set_font_size("font_size", "Button", FONT_BODY)
	theme.set_font_size("font_size", "LineEdit", FONT_MONO)
	theme.set_color("font_color", "Label", INK_PRIMARY)
	theme.set_color("font_color", "LineEdit", INK_PRIMARY)
	theme.set_color("caret_color", "LineEdit", INK_PRIMARY)
	theme.set_stylebox("normal", "LineEdit", make_box(PAPER_DOC, PAPER_BORDER, 1, 8, 4))
	theme.set_stylebox("focus", "LineEdit", make_box(PAPER_DOC, BRASS_PRIMARY, 2, 8, 4))
	theme.set_stylebox("panel", "PanelContainer", make_box(PAPER_DOC, PAPER_BORDER, 1, 0, 0))
	return theme
