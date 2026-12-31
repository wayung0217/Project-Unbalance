class_name GameSession
extends RefCounted

const SimConst = preload("res://data/sim_constants.gd")
const StateScript = preload("res://sim/game_state.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")

var state: StateScript
var quarter_data: Dictionary = {}
var _doc_index: Dictionary = {}
var _archive_index: Dictionary = {}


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
	quarter_data = parsed
	_doc_index.clear()
	_archive_index.clear()
	for doc in quarter_data.get("desk_documents", []):
		_doc_index[str(doc.get("doc_id", ""))] = doc
	for arch in quarter_data.get("archive_docs", []):
		_archive_index[str(arch.get("doc_id", ""))] = arch
	return {"ok": true, "error": ""}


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
	state.archive_docs.clear()
	for arch_id in _archive_index.keys():
		state.archive_docs.append(arch_id)
	state.document_states.clear()
	for doc_id in _doc_index.keys():
		state.document_states[doc_id] = {
			"status": "PENDING",
			"stamp_type": "",
			"allocated_b": 0.0,
			"reduced_b": 0.0,
			"evidence_found": false,
			"evidence_summary": "",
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
		var val: float = float(ratios.get(key, SimConst.DEFAULT_BUDGET_ALLOC_RATIOS[key]))
		if val < SimConst.DEFAULT_BUDGET_RATIO_MIN:
			return {"ok": false, "error": "negative_budget_ratio", "time_spent_min": 0}
		sanitized[key] = val
		total_ratio += val
	if total_ratio <= 0.0:
		return {"ok": false, "error": "empty_budget_allocation", "time_spent_min": 0}
	for key in sanitized.keys():
		sanitized[key] = float(sanitized[key]) / total_ratio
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
	if not _archive_index.has(doc_id) or not state.archive_docs.has(doc_id):
		return {"ok": false, "error": "archive_doc_not_found", "time_spent_min": 0}
	var cost: int = SimConst.TIME_ARCHIVE_WITH_INDEX_MIN if state.has_deputy_index_tabs else SimConst.TIME_ARCHIVE_NO_INDEX_MIN
	state.advance_clock(cost)
	return {
		"ok": true,
		"error": "",
		"time_spent_min": cost,
		"clock_minutes": state.clock_minutes,
		"archive_doc": (_archive_index[doc_id] as Dictionary).duplicate(true),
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
		var eq_ref: bool = str(match_spec.get("ref_id", "")) == ref_id
		var eq_b: bool = str(match_spec.get("field_b", "")) == field_b
		if eq_a and eq_ref and eq_b:
			found_flaw = true
			summary = str(match_spec.get("summary", ""))
			doc_state["evidence_found"] = true
			doc_state["evidence_summary"] = summary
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

	state.advance_clock(SimConst.TIME_PHONE_CALL_MIN)
	var stage: String = _resolve_phone_stage()
	var responses: Dictionary = ext_data.get("responses", {})
	var opening: String = str(ext_data.get("opening", ""))
	var reply: String = str(responses.get(stage, ""))
	var reply_followup: String = str(matched_choice.get("reply_followup", ""))
	state.phone_call_log[call_key] = {
		"ext_id": ext_id,
		"choice_id": choice_id,
		"stage": stage,
		"opening": opening,
		"response": reply,
		"reply_followup": reply_followup,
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
		"reply_followup": reply_followup,
		"time_spent_min": SimConst.TIME_PHONE_CALL_MIN,
		"clock_minutes": state.clock_minutes,
	}


func dispatch_deputy_audit(doc_id: String) -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase", "time_spent_min": 0}
	if not _doc_index.has(doc_id) or not state.document_states.has(doc_id):
		return {"ok": false, "error": "invalid_doc_id", "time_spent_min": 0}
	var is_late: bool = state.clock_minutes >= SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN
	state.advance_clock(SimConst.TIME_DEPUTY_AUDIT_MIN)
	if is_late:
		state.hidden_deputy_strain += SimConst.DEPUTY_STRAIN_DELTA
	var doc_state: Dictionary = state.document_states[doc_id]
	doc_state["deputy_audited"] = true
	state.document_states[doc_id] = doc_state
	return {
		"ok": true,
		"error": "",
		"time_spent_min": SimConst.TIME_DEPUTY_AUDIT_MIN,
		"clock_minutes": state.clock_minutes,
		"late_dispatch": is_late,
	}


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
		if has_flaw and evidence_found:
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.PROVEN_PROSECUTE_FACTION_W_DELTA)
			state.add_faction_shelter(SimConst.FACTION_BANK, SimConst.PROVEN_PROSECUTE_AUDITOR_S_DELTA)
			state.flags["PROSECUTED_" + doc_id] = true
		else:
			state.adjust_audit_cracks(SimConst.UNPROVEN_PROSECUTE_AUDIT_PENALTY)
			state.mark_ledger_falsified()
			if SimConst.ALL_FACTIONS.has(faction_id):
				state.add_faction_hostility(faction_id, SimConst.UNPROVEN_FACTION_W_DELTA)
			state.flags["UNPROVEN_PROSECUTE_" + doc_id] = true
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
	state.document_states[doc_id] = doc_state
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"doc_id": doc_id,
		"stamp_type": stamp_type,
		"allocated_b": allocated_b,
		"reduced_b": reduced_b,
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
