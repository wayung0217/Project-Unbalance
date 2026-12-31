class_name RedPencilOverlay
extends Control

const ThemeScript = preload("res://ui/office_theme.gd")
const PaperCardScript = preload("res://ui/paper_card.gd")

var _evidence_links: Array[Dictionary] = []
var _pending_card: PaperCardScript = null
var _pending_field: String = ""
var _pending_rect: Rect2 = Rect2()
var _has_pending: bool = false
var _miss_pos: Vector2 = Vector2.ZERO
var _miss_alpha: float = 0.0
var _miss_tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	if not _evidence_links.is_empty() or _pending_card != null:
		sync_links()


func set_pending_card_field(card: PaperCardScript, field_key: String) -> void:
	_pending_card = card
	_pending_field = field_key
	if card != null and is_instance_valid(card):
		_pending_rect = _to_local_rect(card.get_field_global_rect(field_key))
		_has_pending = true
	else:
		_has_pending = false
	queue_redraw()


func set_pending_rect(global_rect: Rect2) -> void:
	_pending_card = null
	_pending_field = ""
	_pending_rect = _to_local_rect(global_rect)
	_has_pending = true
	queue_redraw()


func clear_pending() -> void:
	_pending_card = null
	_pending_field = ""
	_has_pending = false
	queue_redraw()


func add_bound_evidence_link(
	card_a: PaperCardScript,
	field_a: String,
	card_b: PaperCardScript,
	field_b: String
) -> void:
	if card_a == null or card_b == null:
		return
	var doc_a: String = card_a.doc_id
	var doc_b: String = card_b.doc_id
	for existing in _evidence_links:
		if str(existing.get("doc_a", "")) == doc_a and str(existing.get("field_a", "")) == field_a and str(existing.get("doc_b", "")) == doc_b and str(existing.get("field_b", "")) == field_b:
			clear_pending()
			sync_links()
			return
	_evidence_links.append({
		"doc_a": doc_a,
		"card_a": card_a,
		"field_a": field_a,
		"doc_b": doc_b,
		"card_b": card_b,
		"field_b": field_b,
		"rect_a": _to_local_rect(card_a.get_field_global_rect(field_a)),
		"rect_b": _to_local_rect(card_b.get_field_global_rect(field_b)),
	})
	clear_pending()
	queue_redraw()


func sync_links() -> void:
	var dirty: bool = false
	var kept: Array[Dictionary] = []
	for link in _evidence_links:
		var ca: Variant = link.get("card_a", null)
		var cb: Variant = link.get("card_b", null)
		if ca == null or cb == null or not is_instance_valid(ca) or not is_instance_valid(cb):
			dirty = true
			continue
		var card_a: PaperCardScript = ca as PaperCardScript
		var card_b: PaperCardScript = cb as PaperCardScript
		if not card_a.visible or not card_b.visible:
			dirty = true
			continue
		var next_a: Rect2 = _to_local_rect(card_a.get_field_global_rect(str(link.get("field_a", ""))))
		var next_b: Rect2 = _to_local_rect(card_b.get_field_global_rect(str(link.get("field_b", ""))))
		if next_a != link.get("rect_a", Rect2()) or next_b != link.get("rect_b", Rect2()):
			link["rect_a"] = next_a
			link["rect_b"] = next_b
			dirty = true
		kept.append(link)
	if kept.size() != _evidence_links.size():
		_evidence_links = kept
		dirty = true

	if _pending_card != null:
		if not is_instance_valid(_pending_card) or not _pending_card.visible:
			_pending_card = null
			_pending_field = ""
			_has_pending = false
			dirty = true
		else:
			var next_p: Rect2 = _to_local_rect(_pending_card.get_field_global_rect(_pending_field))
			if next_p != _pending_rect:
				_pending_rect = next_p
				dirty = true

	if dirty:
		queue_redraw()


func remove_links_for_doc(doc_id: String) -> void:
	var kept: Array[Dictionary] = []
	for link in _evidence_links:
		if str(link.get("doc_a", "")) == doc_id or str(link.get("doc_b", "")) == doc_id:
			continue
		kept.append(link)
	_evidence_links = kept
	if _pending_card != null and is_instance_valid(_pending_card) and _pending_card.doc_id == doc_id:
		_pending_card = null
		_pending_field = ""
		_has_pending = false
	queue_redraw()


func clear_evidence_links() -> void:
	_evidence_links.clear()
	clear_pending()
	queue_redraw()


func get_active_links() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for link in _evidence_links:
		out.append(link.duplicate())
	return out


func show_miss_marker(global_pos: Vector2) -> void:
	_miss_pos = global_pos - global_position
	_miss_alpha = 1.0
	queue_redraw()
	if _miss_tween != null and _miss_tween.is_valid():
		_miss_tween.kill()
	_miss_tween = create_tween()
	_miss_tween.set_trans(Tween.TRANS_CUBIC)
	_miss_tween.set_ease(Tween.EASE_OUT)
	_miss_tween.tween_method(_set_miss_alpha, 1.0, 0.0, 0.9)


func _set_miss_alpha(val: float) -> void:
	_miss_alpha = val
	queue_redraw()


func _to_local_rect(global_rect: Rect2) -> Rect2:
	return Rect2(global_rect.position - global_position, global_rect.size)


func _orthogonal_points(rect_a: Rect2, rect_b: Rect2) -> PackedVector2Array:
	var a_center: Vector2 = rect_a.get_center()
	var b_center: Vector2 = rect_b.get_center()
	var start: Vector2
	var end: Vector2
	if a_center.x <= b_center.x:
		start = Vector2(rect_a.end.x, a_center.y)
		end = Vector2(rect_b.position.x, b_center.y)
	else:
		start = Vector2(rect_a.position.x, a_center.y)
		end = Vector2(rect_b.end.x, b_center.y)
	var mid_x: float = (start.x + end.x) * 0.5
	return PackedVector2Array([
		start,
		Vector2(mid_x, start.y),
		Vector2(mid_x, end.y),
		end,
	])


func _draw() -> void:
	if _has_pending:
		draw_rect(_pending_rect.grow(3.0), ThemeScript.RED_PENCIL_LINE, false, 2.0)

	for link in _evidence_links:
		var ra: Rect2 = link["rect_a"]
		var rb: Rect2 = link["rect_b"]
		draw_rect(ra.grow(4.0), ThemeScript.RED_PENCIL_LINE, false, ThemeScript.RED_LINE_WIDTH)
		draw_rect(rb.grow(4.0), ThemeScript.RED_PENCIL_LINE, false, ThemeScript.RED_LINE_WIDTH)
		var pts: PackedVector2Array = _orthogonal_points(ra, rb)
		draw_polyline(pts, ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_LINE_WIDTH)

	if _miss_alpha > 0.01:
		var col := ThemeScript.RED_PENCIL_LINE
		col.a = _miss_alpha
		var box := Rect2(_miss_pos - Vector2(18.0, 18.0), Vector2(36.0, 36.0))
		draw_rect(box, col, false, 2.0)
		var font: Font = ThemeDB.fallback_font
		draw_string(font, _miss_pos + Vector2(-6.0, 8.0), "？", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
