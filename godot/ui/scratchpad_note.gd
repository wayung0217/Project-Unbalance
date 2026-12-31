class_name ScratchpadNote
extends PanelContainer

const ThemeScript = preload("res://ui/office_theme.gd")

var _expr_input: LineEdit
var _result_label: Label


func _init() -> void:
	name = "ScratchpadNote"
	custom_minimum_size = Vector2(300, 0)
	add_theme_stylebox_override("panel", ThemeScript.make_box(ThemeScript.PAPER_NOTE_YELLOW, ThemeScript.PAPER_BORDER, 2, 12, 10))
	_build_ui()


func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	var header := Label.new()
	header.text = "手算便條紙"
	ThemeScript.apply_label_style(header, ThemeScript.FONT_BODY_MIN, ThemeScript.INK_PRIMARY)
	vbox.add_child(header)

	var hint := Label.new()
	hint.text = "支援 ＋ － × 除　單位真實核算"
	ThemeScript.apply_label_style(hint, ThemeScript.FONT_META, ThemeScript.INK_SECONDARY)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(hint)

	_expr_input = LineEdit.new()
	_expr_input.name = "FormulaInput"
	_expr_input.placeholder_text = "例：180 × 160"
	_expr_input.add_theme_font_size_override("font_size", ThemeScript.FONT_MONO)
	_expr_input.add_theme_color_override("font_color", ThemeScript.INK_PRIMARY)
	_expr_input.text_submitted.connect(_on_submit)
	vbox.add_child(_expr_input)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	vbox.add_child(btn_row)

	var calc_btn := Button.new()
	calc_btn.text = "核算"
	calc_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeScript.apply_button_style(calc_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_DOC, ThemeScript.INK_SECONDARY, ThemeScript.INK_PRIMARY, ThemeScript.FONT_META, 1, 8, 4)
	calc_btn.pressed.connect(evaluate_expression)
	btn_row.add_child(calc_btn)

	var clear_btn := Button.new()
	clear_btn.text = "清除"
	ThemeScript.apply_button_style(clear_btn, ThemeScript.PAPER_LEDGER, ThemeScript.PAPER_DOC, ThemeScript.PAPER_BORDER, ThemeScript.INK_SECONDARY, ThemeScript.FONT_META, 1, 8, 4)
	clear_btn.pressed.connect(_on_clear)
	btn_row.add_child(clear_btn)

	_result_label = Label.new()
	_result_label.name = "CalcResultLabel"
	_result_label.text = "結果　待輸入"
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ThemeScript.apply_label_style(_result_label, ThemeScript.FONT_MONO, ThemeScript.INK_PRIMARY)
	vbox.add_child(_result_label)


func set_formula(text: String) -> void:
	_expr_input.text = text
	evaluate_expression()


func _on_submit(_new_text: String) -> void:
	evaluate_expression()


func _on_clear() -> void:
	_expr_input.text = ""
	_result_label.text = "結果　待輸入"


func evaluate_expression() -> void:
	var raw: String = _expr_input.text.strip_edges()
	if raw.is_empty():
		_result_label.text = "結果　待輸入"
		return
	var normalized: String = raw
	normalized = normalized.replace(" ", "")
	normalized = normalized.replace("　", "")
	normalized = normalized.replace("＋", "+")
	normalized = normalized.replace("－", "-")
	normalized = normalized.replace("×", "*")
	normalized = normalized.replace("÷", ":")
	normalized = normalized.replace("除", ":")
	var res: Dictionary = _eval_add_sub(normalized)
	if not bool(res.get("ok", false)):
		_result_label.text = "算式無法辨識"
		return
	var value: float = float(res.get("value", 0.0))
	if abs(value - round(value)) < 0.0001:
		_result_label.text = "結果　%.0f" % round(value)
	else:
		_result_label.text = "結果　%.2f" % value


func _eval_add_sub(expr: String) -> Dictionary:
	var terms: Array[String] = []
	var ops: Array[String] = []
	var current: String = ""
	for i in range(expr.length()):
		var ch: String = expr[i]
		if (ch == "+" or ch == "-") and not current.is_empty():
			terms.append(current)
			ops.append(ch)
			current = ""
		else:
			current += ch
	if current.is_empty():
		return {"ok": false, "value": 0.0}
	terms.append(current)
	var first: Dictionary = _eval_mul_div(terms[0])
	if not bool(first.get("ok", false)):
		return first
	var acc: float = float(first.get("value", 0.0))
	for i in range(ops.size()):
		var nxt: Dictionary = _eval_mul_div(terms[i + 1])
		if not bool(nxt.get("ok", false)):
			return nxt
		if ops[i] == "+":
			acc += float(nxt.get("value", 0.0))
		else:
			acc -= float(nxt.get("value", 0.0))
	return {"ok": true, "value": acc}


func _eval_mul_div(term: String) -> Dictionary:
	var factors: Array[String] = []
	var ops: Array[String] = []
	var current: String = ""
	for i in range(term.length()):
		var ch: String = term[i]
		if ch == "*" or ch == ":":
			if current.is_empty():
				return {"ok": false, "value": 0.0}
			factors.append(current)
			ops.append(ch)
			current = ""
		else:
			current += ch
	if current.is_empty():
		return {"ok": false, "value": 0.0}
	factors.append(current)
	if not factors[0].is_valid_float():
		return {"ok": false, "value": 0.0}
	var acc: float = factors[0].to_float()
	for i in range(ops.size()):
		if not factors[i + 1].is_valid_float():
			return {"ok": false, "value": 0.0}
		var val: float = factors[i + 1].to_float()
		if ops[i] == "*":
			acc *= val
		else:
			if abs(val) < 0.000001:
				return {"ok": false, "value": 0.0}
			acc /= val
	return {"ok": true, "value": acc}
