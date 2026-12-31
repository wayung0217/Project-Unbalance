class_name SaveManager
extends RefCounted

const SCHEMA_VERSION: String = "1.0"
const DEFAULT_BASE_DIR: String = "user://saves"
const DEFAULT_SLOT_COUNT: int = 3
const MIN_SLOT_ID: int = 1


static func get_slot_path(slot_id: int, base_dir: String = DEFAULT_BASE_DIR) -> String:
	return base_dir.path_join("slot_%d.json" % slot_id)


static func _resolve_dir_abs(dir_path: String) -> String:
	if dir_path.begins_with("user://") or dir_path.begins_with("res://"):
		return ProjectSettings.globalize_path(dir_path)
	return dir_path


static func _format_saved_at() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d %02d:%02d:%02d" % [
		int(dt.get("year", 1938)),
		int(dt.get("month", 1)),
		int(dt.get("day", 1)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
		int(dt.get("second", 0)),
	]


static func save_slot(
	slot_id: int,
	state_dict: Dictionary,
	base_dir: String = DEFAULT_BASE_DIR
) -> Dictionary:
	if slot_id < MIN_SLOT_ID:
		return {"ok": false, "error": "invalid_slot_id"}
	var dir_abs: String = _resolve_dir_abs(base_dir)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(dir_abs)
	if mk_err != OK and not DirAccess.dir_exists_absolute(dir_abs):
		return {"ok": false, "error": "cannot_create_save_dir"}

	var saved_at: String = _format_saved_at()
	var payload: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"slot_id": slot_id,
		"saved_at": saved_at,
		"state": state_dict.duplicate(true),
	}
	var file_path: String = get_slot_path(slot_id, base_dir)
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "cannot_open_save_file"}
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return {
		"ok": true,
		"error": "",
		"slot_id": slot_id,
		"saved_at": saved_at,
		"schema_version": SCHEMA_VERSION,
		"path": file_path,
	}


static func load_slot(slot_id: int, base_dir: String = DEFAULT_BASE_DIR) -> Dictionary:
	if slot_id < MIN_SLOT_ID:
		return {"ok": false, "error": "invalid_slot_id"}
	var file_path: String = get_slot_path(slot_id, base_dir)
	if not FileAccess.file_exists(file_path):
		return {"ok": false, "error": "slot_not_found"}
	var raw_text: String = FileAccess.get_file_as_string(file_path)
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return {"ok": false, "error": "invalid_save_json"}
	var payload: Dictionary = parsed as Dictionary
	var state_variant: Variant = payload.get("state", null)
	if not (state_variant is Dictionary):
		return {"ok": false, "error": "missing_save_state"}
	return {
		"ok": true,
		"error": "",
		"slot_id": int(payload.get("slot_id", slot_id)),
		"schema_version": str(payload.get("schema_version", SCHEMA_VERSION)),
		"saved_at": str(payload.get("saved_at", "")),
		"state": (state_variant as Dictionary).duplicate(true),
	}


static func list_slots(
	base_dir: String = DEFAULT_BASE_DIR,
	slot_count: int = DEFAULT_SLOT_COUNT
) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for slot_id in range(MIN_SLOT_ID, slot_count + MIN_SLOT_ID):
		var loaded: Dictionary = load_slot(slot_id, base_dir)
		if bool(loaded.get("ok", false)):
			var st: Dictionary = loaded.get("state", {})
			items.append({
				"slot_id": slot_id,
				"exists": true,
				"schema_version": str(loaded.get("schema_version", SCHEMA_VERSION)),
				"saved_at": str(loaded.get("saved_at", "")),
				"quarter_index": int(st.get("quarter_index", 1)),
				"act_index": int(st.get("act_index", 1)),
				"clock_minutes": int(st.get("clock_minutes", 0)),
				"phase": str(st.get("phase", "")),
			})
		else:
			items.append({
				"slot_id": slot_id,
				"exists": false,
				"schema_version": "",
				"saved_at": "",
				"quarter_index": 0,
				"act_index": 0,
				"clock_minutes": 0,
				"phase": "",
			})
	return items


static func delete_slot(slot_id: int, base_dir: String = DEFAULT_BASE_DIR) -> Dictionary:
	if slot_id < MIN_SLOT_ID:
		return {"ok": false, "error": "invalid_slot_id"}
	var file_path: String = get_slot_path(slot_id, base_dir)
	var file_abs: String = _resolve_dir_abs(file_path)
	if not FileAccess.file_exists(file_path) and not FileAccess.file_exists(file_abs):
		return {"ok": false, "error": "slot_not_found"}
	var err: Error = DirAccess.remove_absolute(file_abs)
	if err != OK:
		return {"ok": false, "error": "cannot_delete_save_file"}
	return {"ok": true, "error": "", "slot_id": slot_id}
