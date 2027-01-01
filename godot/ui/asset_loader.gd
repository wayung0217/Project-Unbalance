class_name AssetLoader
extends RefCounted

const ASSET_PATHS: Dictionary = {
	"ART-01": "res://assets/desk/desk_surface.png",
	"ART-02": "res://assets/office/head_up_wall.png",
	"ART-03": "res://assets/paper/q1_morning_illus.png",
	"ART-04": "res://assets/office/europe_map_1938.png",
	"ART-05": "res://assets/props/phone_and_cards.png",
	"ART-06": "res://assets/props/stamps_tray_set.png",
	"ITEM-PRICE-INDEX-1936": "res://assets/props/item_price_index_1936.png",
	"PROP-DESK-GIFT-LINDNER": "res://assets/props/desk_gift_lindner.png",
	"PORTRAIT-01": "res://assets/portraits/berg.png",
	"PORTRAIT-02": "res://assets/portraits/martin.png",
	"PORTRAIT-03": "res://assets/portraits/dietrich.png",
	"PORTRAIT-KLARA": "res://assets/portraits/klara.png",
	"PORTRAIT-GEORG": "res://assets/portraits/georg.png",
	"PORTRAIT-ERICH": "res://assets/portraits/erich.png",
	"PORTRAIT-SCHMIDT": "res://assets/portraits/schmidt.png",
	"PORTRAIT-LEHMANN": "res://assets/portraits/lehmann.png",
	"PORTRAIT-MEYER": "res://assets/portraits/meyer.png",
	"PORTRAIT-HARTENSTEIN": "res://assets/portraits/portrait_hartenstein.png",
	"PORTRAIT-LINDNER": "res://assets/portraits/portrait_lindner.png",
	"BG-HOME-DINNER": "res://assets/backgrounds/bg_home_dinner.png",
	"BG-BECKER-CAFE": "res://assets/backgrounds/bg_becker_cafe.png",
	"BG-ALLEY-TAVERN": "res://assets/backgrounds/bg_alley_tavern.png",
	"BG-HOSPITAL-CLINIC": "res://assets/backgrounds/bg_hospital_clinic.png",
	"BG-HOSPITAL-CORRIDOR": "res://assets/backgrounds/bg_hospital_corridor.png",
	"BG-POTSDAM-CHESS": "res://assets/backgrounds/bg_potsdam_chess.png",
	"BG-CORNER-BEERHALL": "res://assets/backgrounds/bg_corner_beerhall.png",
	"BG-PRESS-TAVERN": "res://assets/backgrounds/bg_press_tavern.png",
	"BG-HARTENSTEIN-STUDY": "res://assets/backgrounds/bg_hartenstein_study.png",
	"BG-PRUSSIAN-CLUB": "res://assets/backgrounds/bg_prussian_club.png",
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
