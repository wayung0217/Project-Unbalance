class_name GameSession
extends RefCounted

const SimConst = preload("res://data/sim_constants.gd")
const StateScript = preload("res://sim/game_state.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")

var state: StateScript
var quarter_data: Dictionary = {}
var _doc_index: Dictionary = {}
var _archive_index: Dictionary = {}
var _loaded_narrative_files: Array[String] = []


func _init(data_path: String = SimConst.Q1_DATA_PATH) -> void:
	state = StateScript.new()
	load_quarter_data(data_path)
	_setup_initial_state()


func load_quarter_data(data_path: String) -> Dictionary:
	if not FileAccess.file_exists(data_path):
		return {"ok": false, "error": "missing_data_file"}
	var raw_text: String = FileAccess.get_file_as_string(data_path)
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return {"ok": false, "error": "invalid_json_data"}
	quarter_data = (parsed as Dictionary).duplicate(true)
	_loaded_narrative_files.clear()
	var narrative_paths: Array[String] = _resolve_narrative_files(quarter_data)
	for n_path in narrative_paths:
		if not FileAccess.file_exists(n_path):
			return {"ok": false, "error": "missing_narrative_file", "path": n_path}
		var n_raw: String = FileAccess.get_file_as_string(n_path)
		var n_parsed: Variant = JSON.parse_string(n_raw)
		if not (n_parsed is Dictionary):
			return {"ok": false, "error": "invalid_narrative_json", "path": n_path}
		var n_dict: Dictionary = n_parsed as Dictionary
		for key in n_dict.keys():
			quarter_data[key] = n_dict[key]
		_loaded_narrative_files.append(n_path)
	_doc_index.clear()
	_archive_index.clear()
	for doc in quarter_data.get("desk_documents", []):
		_doc_index[str(doc.get("doc_id", ""))] = doc
	for arch in quarter_data.get("archive_docs", []):
		_archive_index[str(arch.get("doc_id", ""))] = arch
	return {"ok": true, "error": ""}


func _resolve_narrative_files(manifest: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if manifest.has("narrative_files"):
		for item in manifest.get("narrative_files", []):
			var p: String = str(item)
			if not p.is_empty():
				out.append(p)
		return out
	var n_dir: String = str(manifest.get("narrative_dir", ""))
	if n_dir.is_empty():
		return out
	var dir := DirAccess.open(n_dir)
	if dir == null:
		return out
	var files: Array[String] = []
	dir.list_dir_begin()
	var f_name: String = dir.get_next()
	while not f_name.is_empty():
		if not dir.current_is_dir() and f_name.ends_with(".json"):
			files.append(f_name)
		f_name = dir.get_next()
	dir.list_dir_end()
	files.sort()
	for f in files:
		out.append(n_dir.path_join(f))
	return out


func get_loaded_narrative_files() -> Array[String]:
	return _loaded_narrative_files.duplicate()


func get_prologue_pages() -> Array:
	var pro: Dictionary = quarter_data.get("prologue", {})
	return (pro.get("pages", []) as Array).duplicate(true)


func mark_prologue_seen() -> void:
	state.prologue_seen = true


func get_martin_budget_briefing() -> Array:
	return (quarter_data.get("martin_budget_briefing", []) as Array).duplicate(true)


func mark_onboarding_briefing_done() -> void:
	state.onboarding_briefing_done = true


func get_budget_hints_data() -> Dictionary:
	return (quarter_data.get("budget_hints", {}) as Dictionary).duplicate(true)


func get_budget_dept_hint(dept_id: String, value_pct: float) -> String:
	var hints: Dictionary = quarter_data.get("budget_hints", {})
	var band: float = float(hints.get("band_pct", 4.0))
	for entry in hints.get("departments", []):
		var d: Dictionary = entry as Dictionary
		if str(d.get("department_id", "")) == dept_id:
			var base_v: float = float(d.get("baseline_pct", 20.0))
			if value_pct < base_v - band:
				return str(d.get("low", ""))
			if value_pct > base_v + band:
				return str(d.get("high", ""))
			return str(d.get("mid", ""))
	return ""


func submit_five_dept_budget(dept_pcts: Dictionary) -> Dictionary:
	if state.phase != SimConst.PHASE_BUDGET_ALLOC:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	var keys: Array[String] = ["WAR", "IND", "RAL", "CIV", "BER"]
	var total: float = 0.0
	for k in keys:
		var v: float = float(dept_pcts.get(k, 0.0))
		if v < 0.0:
			return {"ok": false, "error": "negative_budget_ratio", "time_spent_min": 0}
		total += v
	if abs(total - 100.0) > SimConst.BUDGET_SUM_TOLERANCE_PCT:
		return {"ok": false, "error": "budget_sum_not_100", "time_spent_min": 0, "total_ratio": total}
	var mapped: Dictionary = {
		"WAR": float(dept_pcts.get("WAR", 0.0)),
		"IND": float(dept_pcts.get("IND", 0.0)),
		"CIVIL": float(dept_pcts.get("CIV", 0.0)),
		"RESERVE": float(dept_pcts.get("RAL", 0.0)) + float(dept_pcts.get("BER", 0.0)),
	}
	var res: Dictionary = submit_budget_allocation(mapped)
	if bool(res.get("ok", false)):
		state.flags["BUDGET_DEPT_PCTS"] = dept_pcts.duplicate(true)
	return res


func _setup_initial_state() -> void:
	state.quarter_index = int(quarter_data.get("quarter_index", SimConst.FIRST_QUARTER_INDEX))
	state.act_index = int(quarter_data.get("act_index", SimConst.MIN_ACT_INDEX))
	state.season_key = str(quarter_data.get("season_key", SimConst.SEASON_EARLY_SPRING))
	state.phase = SimConst.PHASE_MORNING_PAPER
	state.clock_minutes = 0
	state.off_balance_debt = SimConst.STARTING_OFF_BALANCE_DEBT_B
	state.quarter_start_cash_b = SimConst.Q1_START_CASH_B
	state.quarter_tax_b = SimConst.Q1_BASE_TAX_B
	state.quarter_bond_b = SimConst.Q1_BASE_VOLUNTARY_BOND_B
	state.heavy_ind_cap = SimConst.Q1_HEAVY_IND_CAP
	state.civil_goods = SimConst.Q1_CIVIL_GOODS_POOL
	state.civil_alloc = SimConst.Q1_CIVIL_GOODS_POOL
	state.civil_need_base = SimConst.Q1_CIVIL_NEED_BASE
	state.family_cash = SimConst.Q1_FAMILY_CASH_START_RM
	state.has_deputy_index_tabs = true
	state.overtime_used = false
	state.night_locked_by_overtime = false
	state.night_choice_id = ""
	state.night_memo_text = ""
	state.archive_docs.clear()
	for arch_id in _archive_index.keys():
		state.archive_docs.append(arch_id)
	state.phone_memos.clear()
	state.pulled_archive_docs.clear()
	state.dynamic_archive_docs.clear()
	state.drawer_items.clear()
	for item_entry in quarter_data.get("drawer_items", []):
		state.drawer_items.append(str(item_entry.get("item_id", "")))
	state.document_states.clear()
	for doc_id in _doc_index.keys():
		state.document_states[doc_id] = {
			"status": "PENDING",
			"stamp_type": "",
			"allocated_b": 0.0,
			"reduced_b": 0.0,
			"evidence_found": false,
			"evidence_summary": "",
			"evidence_ref_ids": [],
			"prosecute_outcome": "",
			"prosecute_note": "",
			"red_pencil_checks": 0,
			"deputy_audited": false,
			"via_1800_default": false,
			"read_count": 0,
		}
	EconomyScript.recompute_state_metrics(state)


func get_state() -> StateScript:
	return state


func save_state_dict() -> Dictionary:
	return state.to_dict()


func load_state_dict(data: Dictionary) -> void:
	state = StateScript.from_dict(data)
	EconomyScript.recompute_state_metrics(state)


func get_quarter_data() -> Dictionary:
	return quarter_data.duplicate(true)


func get_doc_data(doc_id: String) -> Dictionary:
	if not _doc_index.has(doc_id):
		return {}
	return (_doc_index[doc_id] as Dictionary).duplicate(true)


func get_archive_doc_data(doc_id: String) -> Dictionary:
	if _archive_index.has(doc_id):
		return (_archive_index[doc_id] as Dictionary).duplicate(true)
	if state.dynamic_archive_docs.has(doc_id):
		return (state.dynamic_archive_docs[doc_id] as Dictionary).duplicate(true)
	return {}


func get_all_archive_docs() -> Array:
	var result: Array = []
	for arch in quarter_data.get("archive_docs", []):
		result.append((arch as Dictionary).duplicate(true))
	for doc_id in state.dynamic_archive_docs.keys():
		result.append((state.dynamic_archive_docs[doc_id] as Dictionary).duplicate(true))
	return result


func _append_phone_memo(ext_id: String, memo_text: String) -> void:
	state.phone_memos.append({
		"ext_id": ext_id,
		"clock_label": get_clock_label(),
		"text": memo_text,
	})


func mark_handover_intro_shown() -> void:
	state.flags["Q1_HANDOVER_INTRO_SHOWN"] = true


func consume_q1_ledger_first_open() -> bool:
	if state.quarter_index == 1 and not bool(state.flags.get("Q1_LEDGER_DEFAULT_HANDOVER_SHOWN", false)):
		state.flags["Q1_LEDGER_DEFAULT_HANDOVER_SHOWN"] = true
		return true
	return false


func get_phone_contact_note(ext_id: String) -> String:
	return str(state.flags.get("PHONE_NOTE_" + ext_id, ""))


func get_phone_receipt(ext_id: String) -> String:
	return str(state.flags.get("PHONE_RECEIPT_" + ext_id, ""))


static func format_clock_delta(minutes: int) -> String:
	if minutes <= 0:
		return ""
	var hours: int = int(minutes / SimConst.MINUTES_PER_HOUR)
	var mins: int = minutes % SimConst.MINUTES_PER_HOUR
	if hours == 0:
		return "時針撥過 %d 分鐘" % mins
	if mins == 0:
		return "時針撥過 %d 小時" % hours
	return "時針撥過 %d 小時 %d 分" % [hours, mins]


func get_prosecute_feedback_data() -> Dictionary:
	return (quarter_data.get("prosecute_feedback", {}) as Dictionary).duplicate(true)


func get_clock_label() -> String:
	var total_min: int = SimConst.DAY_START_HOUR * SimConst.MINUTES_PER_HOUR + SimConst.DAY_START_MINUTE + state.clock_minutes
	var hour: int = int(total_min / SimConst.MINUTES_PER_HOUR)
	var minute: int = total_min % SimConst.MINUTES_PER_HOUR
	return "%02d:%02d" % [hour, minute]


func get_stamp_cost_min(stamp_type: String) -> int:
	if stamp_type == SimConst.STAMP_GREY_PEN:
		return SimConst.GREY_PEN_DURATION_MIN
	var clamped_act: int = clamp(state.act_index, SimConst.MIN_ACT_INDEX, SimConst.MAX_ACT_INDEX)
	return int(SimConst.STAMP_DURATION_BY_ACT_MIN.get(clamped_act, SimConst.STAMP_DURATION_BY_ACT_MIN[1]))


func get_available_stamps() -> Array[String]:
	return SimConst.ALL_STAMPS.duplicate()


func complete_morning_paper() -> Dictionary:
	if state.phase != SimConst.PHASE_MORNING_PAPER:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	state.phase = SimConst.PHASE_BUDGET_ALLOC
	return {"ok": true, "error": "", "phase": state.phase, "time_spent_min": 0}


func submit_budget_allocation(ratios: Dictionary) -> Dictionary:
	if state.phase != SimConst.PHASE_BUDGET_ALLOC:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	var sanitized: Dictionary = {}
	var total_ratio: float = 0.0
	for key in SimConst.DEFAULT_BUDGET_ALLOC_RATIOS.keys():
		var val: float = float(ratios.get(key, 0.0))
		if val < SimConst.DEFAULT_BUDGET_RATIO_MIN:
			return {"ok": false, "error": "negative_budget_ratio", "time_spent_min": 0}
		sanitized[key] = val
		total_ratio += val
	if total_ratio <= 0.0:
		return {"ok": false, "error": "empty_budget_allocation", "time_spent_min": 0}
	var is_unit_ratio: bool = abs(total_ratio - 1.0) <= SimConst.BUDGET_SUM_TOLERANCE_RATIO
	var is_percent_sum: bool = abs(total_ratio - 100.0) <= SimConst.BUDGET_SUM_TOLERANCE_PCT
	if not is_unit_ratio and not is_percent_sum:
		return {"ok": false, "error": "budget_sum_not_100", "time_spent_min": 0, "total_ratio": total_ratio}
	if is_percent_sum:
		for key in sanitized.keys():
			sanitized[key] = float(sanitized[key]) / 100.0
	state.budget_alloc_ratios = sanitized
	state.heavy_ind_alloc = state.heavy_ind_cap * float(sanitized.get("IND", 0.0))
	var civil_ratio_factor: float = float(sanitized.get("CIVIL", 0.0)) / float(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS["CIVIL"])
	state.civil_alloc = min(state.civil_goods, state.civil_goods * civil_ratio_factor)
	state.advance_clock(SimConst.BUDGET_ALLOC_DURATION_MIN)
	state.phase = SimConst.PHASE_MORNING_FILING
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"time_spent_min": SimConst.BUDGET_ALLOC_DURATION_MIN,
		"clock_minutes": state.clock_minutes,
	}


func complete_morning_filing() -> Dictionary:
	if state.phase != SimConst.PHASE_MORNING_FILING:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	state.advance_clock(SimConst.MORNING_FILING_DURATION_MIN)
	state.phase = SimConst.PHASE_DESK_REVIEW
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"time_spent_min": SimConst.MORNING_FILING_DURATION_MIN,
		"clock_minutes": state.clock_minutes,
	}


func read_document(doc_id: String) -> Dictionary:
	if not _doc_index.has(doc_id) or not state.document_states.has(doc_id):
		return {"ok": false, "error": "invalid_doc_id", "time_spent_min": 0}
	var doc_state: Dictionary = state.document_states[doc_id]
	doc_state["read_count"] = int(doc_state.get("read_count", 0)) + 1
	state.document_states[doc_id] = doc_state
	return {
		"ok": true,
		"error": "",
		"time_spent_min": SimConst.TIME_READ_DOCUMENT_MIN,
		"document": get_doc_data(doc_id),
	}


func pull_archive_doc(doc_id: String) -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	var arch_data: Dictionary = get_archive_doc_data(doc_id)
	if arch_data.is_empty() or not state.archive_docs.has(doc_id):
		return {"ok": false, "error": "archive_doc_not_found", "time_spent_min": 0}
	var cost: int = SimConst.TIME_ARCHIVE_WITH_INDEX_MIN if state.has_deputy_index_tabs else SimConst.TIME_ARCHIVE_NO_INDEX_MIN
	state.advance_clock(cost)
	if not state.pulled_archive_docs.has(doc_id):
		state.pulled_archive_docs.append(doc_id)
	return {
		"ok": true,
		"error": "",
		"time_spent_min": cost,
		"clock_minutes": state.clock_minutes,
		"archive_doc": arch_data,
	}


func red_pencil_compare(doc_id: String, field_a: String, ref_id: String, field_b: String) -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	if not _doc_index.has(doc_id) or not state.document_states.has(doc_id):
		return {"ok": false, "error": "invalid_doc_id", "time_spent_min": 0}
	var cost: int = SimConst.TIME_RED_PENCIL_MIN
	state.advance_clock(cost)
	var doc: Dictionary = _doc_index[doc_id]
	var doc_state: Dictionary = state.document_states[doc_id]
	doc_state["red_pencil_checks"] = int(doc_state.get("red_pencil_checks", 0)) + 1

	var match_spec: Dictionary = doc.get("audit_evidence_match", {})
	var found_flaw: bool = false
	var summary: String = ""
	if not match_spec.is_empty():
		var eq_a: bool = str(match_spec.get("field_a", "")) == field_a
		var target_ref: String = str(match_spec.get("ref_id", ""))
		var eq_ref: bool = (target_ref == ref_id) or (
			doc_id == "RFM-1938-IND-004"
			and ref_id == SimConst.DEPUTY_AUDIT_COPY_DOC_ID
			and state.dynamic_archive_docs.has(ref_id)
		)
		var eq_b: bool = str(match_spec.get("field_b", "")) == field_b
		if eq_a and eq_ref and eq_b:
			found_flaw = true
			if doc_id == "RFM-1938-IND-004" and ref_id == SimConst.DEPUTY_AUDIT_COPY_DOC_ID:
				summary = "對照馬丁現場密查便條 RFM-1938-IND-004-A，魯爾二廠實際入廠鋼管每噸 1000 馬克，差額每噸 180 馬克流向萊茵工業運輸社，160 份分包合計抽水 6 億馬克。"
			else:
				summary = str(match_spec.get("summary", ""))
			doc_state["evidence_found"] = true
			doc_state["evidence_summary"] = summary
			var ref_ids: Array = doc_state.get("evidence_ref_ids", [])
			if not ref_ids.has(ref_id):
				ref_ids.append(ref_id)
			doc_state["evidence_ref_ids"] = ref_ids
	state.document_states[doc_id] = doc_state
	return {
		"ok": true,
		"error": "",
		"found_flaw": found_flaw,
		"summary": summary,
		"time_spent_min": cost,
		"clock_minutes": state.clock_minutes,
	}


func _resolve_phone_stage() -> String:
	var any_stamped: bool = false
	var any_audited: bool = false
	for doc_id in state.document_states.keys():
		var ds: Dictionary = state.document_states[doc_id]
		if str(ds.get("status", "PENDING")) == "STAMPED":
			any_stamped = true
		if bool(ds.get("evidence_found", false)) or bool(ds.get("deputy_audited", false)):
			any_audited = true
	if any_stamped:
		return "after_stamp"
	if any_audited:
		return "after_audit"
	return "before_review"


func call_phone(ext_id: String, choice_id: String) -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	var extensions: Dictionary = quarter_data.get("phone_extensions", {})
	if not extensions.has(ext_id):
		return {"ok": false, "error": "invalid_extension", "time_spent_min": 0}
	var ext_data: Dictionary = extensions[ext_id]
	var valid_choice: bool = false
	var matched_choice: Dictionary = {}
	for c in ext_data.get("choices", []):
		if str(c.get("choice_id", "")) == choice_id:
			valid_choice = true
			matched_choice = c as Dictionary
			break
	if not valid_choice:
		return {"ok": false, "error": "invalid_phone_choice", "time_spent_min": 0}
	var call_key: String = "%d_%s_%s" % [state.quarter_index, state.phase, ext_id]
	if state.phone_call_log.has(call_key):
		return {"ok": false, "error": "already_called_this_phase", "time_spent_min": 0}

	var stage: String = _resolve_phone_stage()
	var responses: Dictionary = ext_data.get("responses", {})
	var opening: String = str(ext_data.get("opening", ""))
	var reply_followup: String = str(matched_choice.get("reply_followup", ""))
	var reply: String = reply_followup if not reply_followup.is_empty() else str(responses.get(stage, ""))
	var delivered_archive_id: String = ""
	var time_spent_min: int = SimConst.TIME_PHONE_CALL_MIN
	var late_dispatch: bool = false
	var late_reply: String = ""

	var phone_note: String = ""
	var phone_receipt: String = ""
	if ext_id == "102" and choice_id == SimConst.PHONE_102_DISPATCH_CHOICE_ID:
		var audit_res: Dictionary = _execute_deputy_audit(
			"RFM-1938-IND-004",
			str(matched_choice.get("reply_followup_late", ""))
		)
		if not bool(audit_res.get("ok", false)):
			return audit_res
		time_spent_min = int(audit_res.get("time_spent_min", SimConst.TIME_DEPUTY_AUDIT_MIN))
		late_dispatch = bool(audit_res.get("late_dispatch", false))
		late_reply = str(audit_res.get("late_reply", ""))
		delivered_archive_id = str(audit_res.get("created_archive_id", ""))
		phone_note = str(state.flags.get("PHONE_NOTE_102", ""))
		phone_receipt = str(state.flags.get("PHONE_RECEIPT_102", ""))
	else:
		state.advance_clock(SimConst.TIME_PHONE_CALL_MIN)
		if ext_id == "101":
			if choice_id == "PROBE_IND_LIMIT":
				state.flags["flag_berg_warned_ind_margin"] = true
				state.add_character_trust(SimConst.TRUST_CHAR_BERG, SimConst.TRUST_DELTA_PHONE)
				phone_note = "貝爾格暗示：元帥只看總盤與軍備，砍單價須有紙本憑證"
				phone_receipt = "次長辦公室已掛線，通話紀錄已記入備忘"
				_append_phone_memo(ext_id, "貝爾格暗示：元帥只看總盤與軍備，砍單價須有紙本憑證")
			elif choice_id == "PROBE_HOSPITAL_SIGN":
				state.flags["flag_berg_flagged_hospital_risk"] = true
				phone_note = "貝爾格提醒：市立醫院人事屬內政部清理範圍，切勿替人背書"
				phone_receipt = "次長辦公室已掛線，通話紀錄已記入備忘"
				_append_phone_memo(ext_id, "貝爾格提醒：市立醫院人事屬內政部清理範圍，切勿替人背書")
		elif ext_id == "102":
			if choice_id == "ASK_PREDECESSOR":
				state.flags["flag_martin_shared_predecessor_truth"] = true
				state.add_character_trust(SimConst.TRUST_CHAR_MARTIN, SimConst.TRUST_DELTA_PHONE)
				phone_note = "馬丁轉述前任遺言：四年計畫署帳目有人中飽私囊"
				phone_receipt = "馬丁已將前任線索交代完畢"
				_append_phone_memo(ext_id, "馬丁轉述前任遺言：四年計畫署帳目有人中飽私囊")
			elif choice_id == "HOLD_IND_COURIER":
				state.flags["flag_martin_delayed_ind_push"] = true
				state.add_character_trust(SimConst.TRUST_CHAR_MARTIN, SimConst.TRUST_DELTA_PHONE)
				state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.IND_DELAY_PUSH_W_DELTA)
				phone_note = "馬丁壓下四年計畫署急件，已與林德納結下梁子"
				phone_receipt = "收發口已攔下四年計畫署急件"
				_append_phone_memo(ext_id, "馬丁壓下四年計畫署急件，已與林德納結下梁子")
		elif ext_id == "103":
			if choice_id == "PROBE_AUDIT_IND":
				state.flags["flag_dietrich_ind_boundary"] = true
				phone_note = "迪特里希底線：移送四年計畫署必須附硬憑證，否則退件記過"
				phone_receipt = "審計院已說明立案要件，移送須附硬憑證"
				_append_phone_memo(ext_id, "迪特里希底線：移送四年計畫署必須附硬憑證，否則退件記過")
			elif choice_id == "PROBE_AUDIT_STERN":
				state.flags["flag_dietrich_hospital_deflected"] = true
				phone_note = "迪特里希對斯特恩醫師簽名拒絕表態，僅稱按程序核對"
				phone_receipt = "審計院對斯特恩醫師簽名不置可否"
				_append_phone_memo(ext_id, "迪特里希對斯特恩醫師簽名拒絕表態，僅稱按程序核對")

	if not phone_note.is_empty():
		state.flags["PHONE_NOTE_" + ext_id] = phone_note
	if not phone_receipt.is_empty():
		state.flags["PHONE_RECEIPT_" + ext_id] = phone_receipt

	EconomyScript.recompute_state_metrics(state)
	state.phone_call_log[call_key] = {
		"ext_id": ext_id,
		"choice_id": choice_id,
		"stage": stage,
		"opening": opening,
		"response": reply,
		"reply_followup": reply,
		"late_dispatch": late_dispatch,
		"late_reply": late_reply,
		"delivered_archive_id": delivered_archive_id,
		"contact_note": phone_note,
		"receipt": phone_receipt,
		"clock_minutes": state.clock_minutes,
	}
	return {
		"ok": true,
		"error": "",
		"ext_id": ext_id,
		"choice_id": choice_id,
		"stage": stage,
		"opening": opening,
		"response": reply,
		"reply_followup": reply,
		"late_dispatch": late_dispatch,
		"late_reply": late_reply,
		"delivered_archive_id": delivered_archive_id,
		"created_archive_id": delivered_archive_id,
		"contact_note": phone_note,
		"receipt": phone_receipt,
		"time_spent_min": time_spent_min,
		"clock_minutes": state.clock_minutes,
	}


func _get_phone_102_dispatch_choice() -> Dictionary:
	var ext_102: Dictionary = quarter_data.get("phone_extensions", {}).get("102", {})
	for c in ext_102.get("choices", []):
		if str(c.get("choice_id", "")) == SimConst.PHONE_102_DISPATCH_CHOICE_ID:
			return c as Dictionary
	return {}


func _execute_deputy_audit(doc_id: String, late_reply_override: String = "") -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	if not _doc_index.has(doc_id) or not state.document_states.has(doc_id):
		return {"ok": false, "error": "invalid_doc_id", "time_spent_min": 0}
	var doc_state: Dictionary = state.document_states[doc_id]
	if bool(doc_state.get("deputy_audited", false)):
		return {"ok": false, "error": "already_deputy_audited", "time_spent_min": 0}
	var is_late: bool = state.clock_minutes >= SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN
	state.advance_clock(SimConst.TIME_DEPUTY_AUDIT_MIN)
	var late_reply: String = ""
	if is_late:
		state.hidden_deputy_strain += SimConst.DEPUTY_STRAIN_DELTA
		state.flags["flag_martin_missed_clinic_q1"] = true
		late_reply = late_reply_override
		state.flags["MARTIN_LATE_DISPATCH_REPLY"] = late_reply
	doc_state["deputy_audited"] = true
	state.document_states[doc_id] = doc_state

	var created_archive_id: String = ""
	var template: Dictionary = quarter_data.get("deputy_audit_copy_doc", {})
	if not template.is_empty():
		var copy_doc: Dictionary = template.duplicate(true)
		created_archive_id = str(copy_doc.get("doc_id", SimConst.DEPUTY_AUDIT_COPY_DOC_ID))
		state.dynamic_archive_docs[created_archive_id] = copy_doc
		if not state.archive_docs.has(created_archive_id):
			state.archive_docs.append(created_archive_id)
		if not state.pulled_archive_docs.has(created_archive_id):
			state.pulled_archive_docs.append(created_archive_id)
		state.flags["MARTIN_AUDIT_COPY_CREATED"] = true
		state.flags["PHONE_NOTE_102"] = "馬丁查回萊茵工業運輸社抽成密查便條"
		if is_late:
			state.flags["PHONE_RECEIPT_102"] = "%s密查便條 %s 已送入卷宗櫃與案頭" % [late_reply, created_archive_id]
			_append_phone_memo("102", late_reply)
		else:
			state.flags["PHONE_RECEIPT_102"] = "馬丁已完成現場密查，便條 %s 已送入卷宗櫃與案頭" % created_archive_id
		_append_phone_memo("102", "馬丁帶回密查便條 %s：差額流向萊茵工業運輸社。" % created_archive_id)
	return {
		"ok": true,
		"error": "",
		"time_spent_min": SimConst.TIME_DEPUTY_AUDIT_MIN,
		"clock_minutes": state.clock_minutes,
		"late_dispatch": is_late,
		"late_reply": late_reply,
		"created_archive_id": created_archive_id,
	}


func dispatch_deputy_audit(doc_id: String) -> Dictionary:
	var call_key: String = "%d_%s_102" % [state.quarter_index, state.phase]
	if state.phone_call_log.has(call_key):
		return {"ok": false, "error": "already_called_this_phase", "time_spent_min": 0}
	var dispatch_choice: Dictionary = _get_phone_102_dispatch_choice()
	var res: Dictionary = _execute_deputy_audit(doc_id, str(dispatch_choice.get("reply_followup_late", "")))
	if bool(res.get("ok", false)):
		var ext_102: Dictionary = quarter_data.get("phone_extensions", {}).get("102", {})
		var reply_txt: String = str(dispatch_choice.get("reply_followup", ""))
		state.phone_call_log[call_key] = {
			"ext_id": "102",
			"choice_id": SimConst.PHONE_102_DISPATCH_CHOICE_ID,
			"stage": _resolve_phone_stage(),
			"opening": str(ext_102.get("opening", "")),
			"response": reply_txt,
			"reply_followup": reply_txt,
			"late_dispatch": bool(res.get("late_dispatch", false)),
			"late_reply": str(res.get("late_reply", "")),
			"delivered_archive_id": str(res.get("created_archive_id", "")),
			"contact_note": str(state.flags.get("PHONE_NOTE_102", "")),
			"receipt": str(state.flags.get("PHONE_RECEIPT_102", "")),
			"clock_minutes": state.clock_minutes,
		}
		EconomyScript.recompute_state_metrics(state)
	return res


func apply_stamp(doc_id: String, stamp_type: String, payload: Dictionary = {}) -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	if not _doc_index.has(doc_id) or not state.document_states.has(doc_id):
		return {"ok": false, "error": "invalid_doc_id", "time_spent_min": 0}
	if not SimConst.ALL_STAMPS.has(stamp_type):
		return {"ok": false, "error": "invalid_stamp_type", "time_spent_min": 0}
	var doc_state: Dictionary = state.document_states[doc_id]
	if str(doc_state.get("status", "PENDING")) == "STAMPED":
		return {"ok": false, "error": "already_stamped", "time_spent_min": 0}

	var doc: Dictionary = _doc_index[doc_id]
	var requested_b: float = float(doc.get("requested_amount_b", 0.0))
	var has_flaw: bool = bool(doc.get("has_flaw", false))
	var evidence_found: bool = bool(doc_state.get("evidence_found", false))
	var faction_id: String = str(doc.get("faction_id", ""))
	var allocated_b: float = 0.0
	var reduced_b: float = 0.0
	var prosecute_outcome: String = ""
	var prosecute_note: String = ""

	if stamp_type == SimConst.STAMP_APPROVE:
		allocated_b = requested_b
		if bool(doc.get("is_blood_ledger", false)):
			state.hidden_blood_ledger_count += 1
		if has_flaw:
			state.add_faction_shelter(SimConst.FACTION_INDUSTRY, SimConst.APPROVE_FLAW_LINDNER_S_DELTA)
			state.add_faction_hostility(SimConst.FACTION_BANK, SimConst.APPROVE_FLAW_BANK_W_DELTA)
	elif stamp_type == SimConst.STAMP_REDUCE:
		var default_reduce: float = float(doc.get("overcharge_total_b", 0.0)) if evidence_found else 0.0
		var req_reduce: float = float(payload.get("reduce_amount_b", default_reduce))
		if req_reduce < 0.0 or req_reduce > requested_b:
			return {"ok": false, "error": "invalid_reduce_amount", "time_spent_min": 0}
		reduced_b = req_reduce
		allocated_b = requested_b - reduced_b
		if has_flaw and evidence_found and reduced_b > 0.0:
			state.add_faction_shelter(SimConst.FACTION_BANK, SimConst.REDUCE_FLAW_BANK_S_DELTA)
			state.flags["Q1_IND_REDUCED_WITH_EVIDENCE"] = true
		elif (not has_flaw) and reduced_b > 0.0:
			state.flags["Q1_BER_OVER_REDUCED"] = true
	elif stamp_type == SimConst.STAMP_REJECT:
		allocated_b = 0.0
		if faction_id == SimConst.FACTION_SECURITY:
			state.add_faction_hostility(SimConst.FACTION_SECURITY, SimConst.SS_OVERDUE_REJECT_W_DELTA)
	elif stamp_type == SimConst.STAMP_PROSECUTE:
		allocated_b = 0.0
		var fb: Dictionary = quarter_data.get("prosecute_feedback", {})
		var ref_ids: Array = doc_state.get("evidence_ref_ids", [])
		var has_kickback_evidence: bool = ref_ids.has(SimConst.DEPUTY_AUDIT_COPY_DOC_ID)
		if has_flaw and evidence_found:
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.PROVEN_PROSECUTE_FACTION_W_DELTA)
			state.add_faction_shelter(SimConst.FACTION_BANK, SimConst.PROVEN_PROSECUTE_AUDITOR_S_DELTA)
			state.flags["PROSECUTED_" + doc_id] = true
			if doc_id == "RFM-1938-IND-004" and has_kickback_evidence:
				state.flags["flag_ind_kickback_exposed"] = true
				state.add_character_trust(SimConst.TRUST_CHAR_DIETRICH, SimConst.TRUST_DELTA_KICKBACK_EXPOSED)
				state.add_faction_shelter(SimConst.FACTION_BANK, SimConst.KICKBACK_EXPOSED_AUDITOR_S_DELTA)
				state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.KICKBACK_EXPOSED_IND_W_DELTA)
				prosecute_outcome = "KICKBACK_EXPOSED"
				prosecute_note = str(fb.get("kickback_doc_note", ""))
			else:
				state.flags["PROSECUTED_BASELINE_" + doc_id] = true
				prosecute_outcome = "BASELINE_DISPUTE"
				prosecute_note = str(fb.get("baseline_doc_note", ""))
		else:
			state.adjust_audit_cracks(SimConst.UNPROVEN_PROSECUTE_AUDIT_PENALTY)
			state.mark_ledger_falsified()
			if SimConst.ALL_FACTIONS.has(faction_id):
				state.add_faction_hostility(faction_id, SimConst.UNPROVEN_FACTION_W_DELTA)
			state.flags["UNPROVEN_PROSECUTE_" + doc_id] = true
			state.flags["UNPROVEN_PROSECUTE_ANY"] = true
			prosecute_outcome = "UNPROVEN"
			prosecute_note = str(fb.get("unproven_doc_note", ""))
	elif stamp_type == SimConst.STAMP_GREY_PEN:
		var grey_alloc: float = float(payload.get("allocated_b", requested_b))
		if grey_alloc < 0.0 or grey_alloc > requested_b:
			return {"ok": false, "error": "invalid_allocated_amount", "time_spent_min": 0}
		allocated_b = grey_alloc
		state.adjust_audit_cracks(SimConst.GREY_PEN_AUDIT_PENALTY)
		state.mark_ledger_falsified()
		state.flags["GREY_PEN_USED_" + doc_id] = true

	var cost: int = get_stamp_cost_min(stamp_type)
	state.advance_clock(cost)
	doc_state["status"] = "STAMPED"
	doc_state["stamp_type"] = stamp_type
	doc_state["allocated_b"] = allocated_b
	doc_state["reduced_b"] = reduced_b
	if not prosecute_outcome.is_empty():
		doc_state["prosecute_outcome"] = prosecute_outcome
		doc_state["prosecute_note"] = prosecute_note
	state.document_states[doc_id] = doc_state
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"doc_id": doc_id,
		"stamp_type": stamp_type,
		"allocated_b": allocated_b,
		"reduced_b": reduced_b,
		"prosecute_outcome": prosecute_outcome,
		"prosecute_note": prosecute_note,
		"time_spent_min": cost,
		"clock_minutes": state.clock_minutes,
		"audit_cracks": state.audit_cracks,
		"ever_falsified_ledger": state.ever_falsified_ledger,
	}


func _process_on_1800_defaults() -> Array:
	var processed: Array = []
	for doc_id in _doc_index.keys():
		var doc_state: Dictionary = state.document_states[doc_id]
		if str(doc_state.get("status", "PENDING")) == "STAMPED":
			continue
		var doc: Dictionary = _doc_index[doc_id]
		var rule: String = str(doc.get("default_on_1800", SimConst.DEFAULT_ON_1800_RETURN_DEFERRED))
		var requested_b: float = float(doc.get("requested_amount_b", 0.0))
		var entry: Dictionary = {
			"quarter_index": state.quarter_index,
			"doc_id": doc_id,
			"rule": rule,
			"stamp_type": SimConst.STAMP_REJECT,
			"allocated_b": 0.0,
		}
		if rule == SimConst.DEFAULT_ON_1800_DEPUTY_FAKE:
			doc_state["stamp_type"] = SimConst.STAMP_APPROVE
			doc_state["allocated_b"] = requested_b
			state.hidden_deputy_liability += SimConst.DEPUTY_LIABILITY_DELTA
			state.adjust_audit_cracks(SimConst.DEFAULT_DEPUTY_FAKE_AUDIT_PENALTY)
			state.mark_ledger_falsified()
			entry["stamp_type"] = SimConst.STAMP_APPROVE
			entry["allocated_b"] = requested_b
		elif rule == SimConst.DEFAULT_ON_1800_DEPUTY_CLEAN:
			doc_state["stamp_type"] = SimConst.STAMP_APPROVE
			doc_state["allocated_b"] = requested_b
			if bool(doc.get("is_blood_ledger", false)):
				state.hidden_blood_ledger_count += 1
			entry["stamp_type"] = SimConst.STAMP_APPROVE
			entry["allocated_b"] = requested_b
		elif rule == SimConst.DEFAULT_ON_1800_SS_OVERDUE_REJECT:
			doc_state["stamp_type"] = SimConst.STAMP_REJECT
			doc_state["allocated_b"] = 0.0
			state.add_faction_hostility(SimConst.FACTION_SECURITY, SimConst.SS_OVERDUE_REJECT_W_DELTA)
		else:
			doc_state["stamp_type"] = SimConst.STAMP_REJECT
			doc_state["allocated_b"] = 0.0
		doc_state["status"] = "STAMPED"
		doc_state["via_1800_default"] = true
		state.document_states[doc_id] = doc_state
		state.on_1800_default_log.append(entry)
		processed.append(entry)
	return processed


func stop_at_1800() -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase"}
	state.clock_minutes = max(state.clock_minutes, SimConst.WORKDAY_END_MIN)
	var defaults_applied: Array = _process_on_1800_defaults()
	state.phase = SimConst.PHASE_LEDGER_SETTLEMENT
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"night_locked_by_overtime": state.night_locked_by_overtime,
		"defaults_applied": defaults_applied,
		"cash_rm": state.cash_rm,
	}


func continue_overtime() -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase"}
	if not state.overtime_used:
		state.overtime_used = true
		state.night_locked_by_overtime = true
		state.family_estrangement += SimConst.OVERTIME_ESTRANGEMENT_DELTA
	return {
		"ok": true,
		"error": "",
		"overtime_used": state.overtime_used,
		"night_locked_by_overtime": state.night_locked_by_overtime,
		"family_estrangement": state.family_estrangement,
	}


func finish_overtime_to_settlement() -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase"}
	state.overtime_used = true
	state.night_locked_by_overtime = true
	var defaults_applied: Array = _process_on_1800_defaults()
	state.phase = SimConst.PHASE_LEDGER_SETTLEMENT
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"night_locked_by_overtime": state.night_locked_by_overtime,
		"defaults_applied": defaults_applied,
		"cash_rm": state.cash_rm,
	}


func apply_settlement_poison(issue_debt_b: float, defer_amount_b: float, req_civil_tons: float) -> Dictionary:
	if state.phase != SimConst.PHASE_LEDGER_SETTLEMENT:
		return {"ok": false, "error": "invalid_phase"}
	return EconomyScript.apply_settlement_poison(state, issue_debt_b, defer_amount_b, req_civil_tons)


func finalize_ledger_settlement() -> Dictionary:
	if state.phase != SimConst.PHASE_LEDGER_SETTLEMENT:
		return {"ok": false, "error": "invalid_phase"}
	EconomyScript.recompute_state_metrics(state)
	if state.cash_rm < SimConst.MIN_CASH_END_B:
		return {"ok": false, "error": "cash_not_balanced", "cash_rm": state.cash_rm}
	state.family_cash = state.family_cash + SimConst.QUARTERLY_SALARY_RM - state.last_family_expense_rm
	if state.night_locked_by_overtime:
		state.phase = SimConst.PHASE_QUARTER_COMPLETE
	else:
		state.phase = SimConst.PHASE_BERLIN_NIGHT
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"cash_rm": state.cash_rm,
		"family_cash": state.family_cash,
		"risk_score": state.risk_score,
	}


func get_night_daytime_branch_key() -> String:
	if bool(state.ever_falsified_ledger):
		return "if_grey_pen_used"
	var ind_state: Dictionary = state.document_states.get("RFM-1938-IND-004", {})
	var ind_stamp: String = str(ind_state.get("stamp_type", ""))
	if ind_stamp == SimConst.STAMP_REDUCE or ind_stamp == SimConst.STAMP_PROSECUTE:
		return "if_ind_cut_or_prosecute"
	return "if_ind_approved_default"


func get_night_choice_data(choice_id: String) -> Dictionary:
	for entry in quarter_data.get("berlin_night_choices", []):
		if str(entry.get("choice_id", "")) == choice_id:
			return (entry as Dictionary).duplicate(true)
	return {}


func commit_night_dialogue_choice(choice_id: String, option_id: String) -> Dictionary:
	if state.night_locked_by_overtime:
		return {"ok": false, "error": "night_locked_by_overtime"}
	if state.phase != SimConst.PHASE_BERLIN_NIGHT:
		return {"ok": false, "error": "invalid_phase"}
	var chosen_data: Dictionary = get_night_choice_data(choice_id)
	if chosen_data.is_empty():
		return {"ok": false, "error": "invalid_night_choice"}
	var matched_option: Dictionary = {}
	for opt in chosen_data.get("round2_options", []):
		if str((opt as Dictionary).get("option_id", "")) == option_id:
			matched_option = (opt as Dictionary).duplicate(true)
			break
	if matched_option.is_empty():
		return {"ok": false, "error": "invalid_night_option"}

	state.night_choice_id = choice_id
	state.flags["Q1_NIGHT_" + choice_id] = true
	for flag_name in matched_option.get("flags", []):
		state.flags[str(flag_name)] = true
	var trust_deltas: Dictionary = matched_option.get("trust_deltas", {})
	for char_key in trust_deltas.keys():
		state.add_character_trust(str(char_key), int(trust_deltas[char_key]))
	state.night_memo_text = str(matched_option.get("memo", ""))
	state.phase = SimConst.PHASE_QUARTER_COMPLETE
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"choice_id": choice_id,
		"option_id": option_id,
		"memo": state.night_memo_text,
		"choice": chosen_data,
		"option": matched_option,
	}


func choose_berlin_night(choice_id: String) -> Dictionary:
	if state.night_locked_by_overtime:
		return {"ok": false, "error": "night_locked_by_overtime"}
	if state.phase != SimConst.PHASE_BERLIN_NIGHT:
		return {"ok": false, "error": "invalid_phase"}
	var valid: bool = false
	var chosen_data: Dictionary = {}
	for entry in quarter_data.get("berlin_night_choices", []):
		if str(entry.get("choice_id", "")) == choice_id:
			valid = true
			chosen_data = entry
			break
	if not valid:
		return {"ok": false, "error": "invalid_night_choice"}
	state.night_choice_id = choice_id
	state.flags["Q1_NIGHT_" + choice_id] = true
	state.phase = SimConst.PHASE_QUARTER_COMPLETE
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"choice": chosen_data.duplicate(true),
	}


func get_due_reversals_for_quarter(target_quarter: int) -> float:
	return EconomyScript.sum_due_reversals(state.deferred_reversals, target_quarter)
