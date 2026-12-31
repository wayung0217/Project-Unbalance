class_name AssetLoader
extends RefCounted

const ThemeScript = preload("res://ui/office_theme.gd")

const ASSET_PATHS: Dictionary = {
	"ART-01": "res://assets/desk/desk_surface.png",
	"ART-02": "res://assets/office/head_up_wall.png",
	"ART-03": "res://assets/paper/q1_morning_illus.png",
	"ART-04": "res://assets/office/europe_map_1938.png",
	"ART-05": "res://assets/props/phone_and_cards.png",
	"ART-06": "res://assets/props/stamps_tray_set.png",
}


static func get_asset_path(art_id: String) -> String:
	return str(ASSET_PATHS.get(art_id, ""))


static func has_asset(art_id: String) -> bool:
	var path: String = get_asset_path(art_id)
	if path.is_empty():
		return false
	return FileAccess.file_exists(path) or ResourceLoader.exists(path)


static func load_texture_if_present(art_id: String) -> Texture2D:
	var path: String = get_asset_path(art_id)
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = ResourceLoader.load(path)
		if loaded is Texture2D:
			return loaded as Texture2D
	if FileAccess.file_exists(path):
		var image := Image.new()
		var err: Error = image.load(path)
		if err == OK:
			return ImageTexture.create_from_image(image)
	return null


static func create_art_slot(
	art_id: String,
	min_size: Vector2,
	title_text: String,
	subtitle_text: String,
	bg_color: Color,
	outer_border: Color,
	inner_border: Color,
	ink_color: Color,
	expand_fill: bool = false
) -> Control:
	var tex: Texture2D = load_texture_if_present(art_id)
	if tex != null:
		var rect := TextureRect.new()
		rect.name = "Art_" + art_id
		rect.texture = tex
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		rect.custom_minimum_size = min_size
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if expand_fill:
			rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		return rect

	var frame: Array[PanelContainer] = ThemeScript.create_double_frame(
		bg_color,
		outer_border,
		inner_border,
		4,
		10,
		8
	)
	var outer: PanelContainer = frame[0]
	var inner: PanelContainer = frame[1]
	outer.name = "Placeholder_" + art_id
	outer.custom_minimum_size = min_size
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand_fill:
		outer.set_anchors_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(vbox)

	if not title_text.is_empty():
		var title := Label.new()
		title.text = title_text
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(title, ThemeScript.FONT_BODY_MIN, ink_color)
		vbox.add_child(title)

	if not subtitle_text.is_empty():
		var sub := Label.new()
		sub.text = subtitle_text
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ThemeScript.apply_label_style(sub, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY if ink_color == ThemeScript.INK_PRIMARY else ThemeScript.PAPER_BORDER)
		vbox.add_child(sub)

	return outer
