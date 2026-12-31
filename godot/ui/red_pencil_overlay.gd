class_name RedPencilOverlay
extends Control

const ThemeScript = preload("res://ui/office_theme.gd")

var _evidence_links: Array[Dictionary] = []
var _pending_rect: Rect2 = Rect2()
var _has_pending: bool = false
var _miss_pos: Vector2 = Vector2.ZERO
var _miss_alpha: float = 0.0
var _miss_tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func set_pending_rect(global_rect: Rect2) -> void:
	_pending_rect = _to_local_rect(global_rect)
	_has_pending = true
	queue_redraw()


func clear_pending() -> void:
	_has_pending = false
	queue_redraw()


func add_evidence_link(global_rect_a: Rect2, global_rect_b: Rect2) -> void:
	_evidence_links.append({
		"rect_a": _to_local_rect(global_rect_a),
		"rect_b": _to_local_rect(global_rect_b),
	})
	_has_pending = false
	queue_redraw()


func clear_evidence_links() -> void:
	_evidence_links.clear()
	_has_pending = false
	queue_redraw()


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
