class_name RedPencilOverlay
extends Control

const ThemeScript = preload("res://ui/office_theme.gd")
const PaperCardScript = preload("res://ui/paper_card.gd")

const OCCLUDED_ALPHA: float = 0.18
const OCCLUDED_DASH_LEN: float = 10.0
const OCCLUDED_LINE_WIDTH: float = 2.0

var _evidence_links: Array[Dictionary] = []
var _pending_card: PaperCardScript = null
var _pending_field: String = ""
var _pending_rect: Rect2 = Rect2()
var _pending_occluded: bool = false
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
		_pending_occluded = _is_rect_occluded_by_upper_card(_pending_rect.grow(3.0), card.get_index(), card, null)
		_has_pending = true
	else:
		_pending_occluded = false
		_has_pending = false
	queue_redraw()


func set_pending_rect(global_rect: Rect2) -> void:
	_pending_card = null
	_pending_field = ""
	_pending_rect = _to_local_rect(global_rect)
	_pending_occluded = false
	_has_pending = true
	queue_redraw()


func clear_pending() -> void:
	_pending_card = null
	_pending_field = ""
	_pending_occluded = false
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
	var ra: Rect2 = _to_local_rect(card_a.get_field_global_rect(field_a))
	var rb: Rect2 = _to_local_rect(card_b.get_field_global_rect(field_b))
	var occ: Dictionary = _compute_link_occlusion(card_a, card_b, ra, rb)
	_evidence_links.append({
		"doc_a": doc_a,
		"card_a": card_a,
		"field_a": field_a,
		"doc_b": doc_b,
		"card_b": card_b,
		"field_b": field_b,
		"rect_a": ra,
		"rect_b": rb,
		"occlusion": occ,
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
		var next_occ: Dictionary = _compute_link_occlusion(card_a, card_b, next_a, next_b)
		if next_a != link.get("rect_a", Rect2()) or next_b != link.get("rect_b", Rect2()):
			link["rect_a"] = next_a
			link["rect_b"] = next_b
			dirty = true
		if next_occ != link.get("occlusion", {}):
			link["occlusion"] = next_occ
			dirty = true
		kept.append(link)
	if kept.size() != _evidence_links.size():
		_evidence_links = kept
		dirty = true

	if _pending_card != null:
		if not is_instance_valid(_pending_card) or not _pending_card.visible:
			_pending_card = null
			_pending_field = ""
			_pending_occluded = false
			_has_pending = false
			dirty = true
		else:
			var next_p: Rect2 = _to_local_rect(_pending_card.get_field_global_rect(_pending_field))
			var next_p_occ: bool = _is_rect_occluded_by_upper_card(next_p.grow(3.0), _pending_card.get_index(), _pending_card, null)
			if next_p != _pending_rect or next_p_occ != _pending_occluded:
				_pending_rect = next_p
				_pending_occluded = next_p_occ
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
		_pending_occluded = false
		_has_pending = false
	queue_redraw()


func clear_evidence_links() -> void:
	_evidence_links.clear()
	clear_pending()
	queue_redraw()


func get_active_links() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for link in _evidence_links:
		out.append(link.duplicate(true))
	return out


func get_link_occlusion_state(index: int) -> Dictionary:
	if index < 0 or index >= _evidence_links.size():
		return {}
	var link: Dictionary = _evidence_links[index]
	var occ: Dictionary = link.get("occlusion", {})
	return occ.duplicate(true)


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


func _is_rect_occluded_by_upper_card(
	target_rect: Rect2,
	min_sibling_index: int,
	ignore_a: PaperCardScript,
	ignore_b: PaperCardScript
) -> bool:
	var host: Node = get_parent()
	if host == null:
		return false
	for child in host.get_children():
		if not (child is PaperCardScript):
			continue
		var sib: PaperCardScript = child as PaperCardScript
		if not sib.visible or sib == ignore_a or sib == ignore_b:
			continue
		if sib.get_index() <= min_sibling_index:
			continue
		var sib_rect: Rect2 = _to_local_rect(sib.get_global_rect())
		if sib_rect.intersects(target_rect):
			return true
	return false


func _segment_rect(p0: Vector2, p1: Vector2) -> Rect2:
	var min_x: float = min(p0.x, p1.x)
	var min_y: float = min(p0.y, p1.y)
	var w: float = abs(p1.x - p0.x)
	var h: float = abs(p1.y - p0.y)
	var pad: float = ThemeScript.RED_LINE_WIDTH * 0.5 + 1.0
	return Rect2(min_x - pad, min_y - pad, w + pad * 2.0, h + pad * 2.0)


func _compute_link_occlusion(
	card_a: PaperCardScript,
	card_b: PaperCardScript,
	ra: Rect2,
	rb: Rect2
) -> Dictionary:
	var idx_a: int = card_a.get_index()
	var idx_b: int = card_b.get_index()
	var min_idx: int = min(idx_a, idx_b)
	var occ_a: bool = _is_rect_occluded_by_upper_card(ra.grow(4.0), idx_a, card_a, null)
	var occ_b: bool = _is_rect_occluded_by_upper_card(rb.grow(4.0), idx_b, card_b, null)
	var pts: PackedVector2Array = _orthogonal_points(ra, rb)
	var seg_occluded: Array[bool] = []
	var any_seg_occ: bool = occ_a or occ_b
	var upper_pair_card: PaperCardScript = card_b if idx_b > idx_a else (card_a if idx_a > idx_b else null)
	var upper_pair_rect: Rect2 = _to_local_rect(upper_pair_card.get_global_rect()) if upper_pair_card != null else Rect2()
	for i in range(pts.size() - 1):
		var sr: Rect2 = _segment_rect(pts[i], pts[i + 1])
		var is_occ: bool = _is_rect_occluded_by_upper_card(sr, min_idx, card_a, card_b)
		if (not is_occ) and upper_pair_card != null and upper_pair_card.visible:
			var seg_mid: Vector2 = (pts[i] + pts[i + 1]) * 0.5
			if upper_pair_rect.grow(-2.0).has_point(seg_mid) or ((i == 0 and upper_pair_card == card_b and occ_a) or (i == pts.size() - 2 and upper_pair_card == card_a and occ_b)):
				is_occ = true
		if occ_a or occ_b:
			is_occ = true
		seg_occluded.append(is_occ)
		if is_occ:
			any_seg_occ = true
	var any_occ: bool = occ_a or occ_b or any_seg_occ
	return {
		"rect_a_occluded": occ_a,
		"rect_b_occluded": occ_b,
		"seg_occluded": seg_occluded,
		"line_occluded": any_seg_occ,
		"any_occluded": any_occ,
		"line_alpha": OCCLUDED_ALPHA if any_occ else 1.0,
	}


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


func _draw_dashed_rect(rect: Rect2, col: Color, width: float) -> void:
	var tl := rect.position
	var tr := Vector2(rect.end.x, rect.position.y)
	var br := rect.end
	var bl := Vector2(rect.position.x, rect.end.y)
	draw_dashed_line(tl, tr, col, width, OCCLUDED_DASH_LEN)
	draw_dashed_line(tr, br, col, width, OCCLUDED_DASH_LEN)
	draw_dashed_line(br, bl, col, width, OCCLUDED_DASH_LEN)
	draw_dashed_line(bl, tl, col, width, OCCLUDED_DASH_LEN)


func _draw_box_with_occlusion(rect: Rect2, occluded: bool, solid_width: float) -> void:
	if occluded:
		var faint := ThemeScript.RED_PENCIL_LINE
		faint.a = OCCLUDED_ALPHA
		_draw_dashed_rect(rect, faint, OCCLUDED_LINE_WIDTH)
	else:
		draw_rect(rect, ThemeScript.RED_PENCIL_LINE, false, solid_width)


func _draw() -> void:
	if _has_pending:
		_draw_box_with_occlusion(_pending_rect.grow(3.0), _pending_occluded, 2.0)

	for link in _evidence_links:
		var ra: Rect2 = link["rect_a"]
		var rb: Rect2 = link["rect_b"]
		var occ: Dictionary = link.get("occlusion", {})
		var occ_a: bool = bool(occ.get("rect_a_occluded", false))
		var occ_b: bool = bool(occ.get("rect_b_occluded", false))
		var seg_occ: Array = occ.get("seg_occluded", [])
		_draw_box_with_occlusion(ra.grow(4.0), occ_a, ThemeScript.RED_LINE_WIDTH)
		_draw_box_with_occlusion(rb.grow(4.0), occ_b, ThemeScript.RED_LINE_WIDTH)
		var pts: PackedVector2Array = _orthogonal_points(ra, rb)
		var faint_line := ThemeScript.RED_PENCIL_LINE
		faint_line.a = OCCLUDED_ALPHA
		for i in range(pts.size() - 1):
			var is_seg_occ: bool = i < seg_occ.size() and bool(seg_occ[i])
			if is_seg_occ:
				draw_dashed_line(pts[i], pts[i + 1], faint_line, OCCLUDED_LINE_WIDTH, OCCLUDED_DASH_LEN)
			else:
				draw_line(pts[i], pts[i + 1], ThemeScript.RED_PENCIL_LINE, ThemeScript.RED_LINE_WIDTH)

	if _miss_alpha > 0.01:
		var col := ThemeScript.RED_PENCIL_LINE
		col.a = _miss_alpha
		var box := Rect2(_miss_pos - Vector2(18.0, 18.0), Vector2(36.0, 36.0))
		draw_rect(box, col, false, 2.0)
		var font: Font = ThemeScript.get_serif_bold_font()
		draw_string(font, _miss_pos + Vector2(-6.0, 8.0), "？", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
