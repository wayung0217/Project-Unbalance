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
var _drawer_item_catalog: Dictionary = {}
var _shared_handover_note: Dictionary = {}
var _shared_personnel_resume: Dictionary = {}


func _init(data_path: String = SimConst.Q1_DATA_PATH) -> void:
	state = StateScript.new()
	_build_drawer_item_catalog()
	load_quarter_data(data_path)
	_setup_initial_state()


func _build_drawer_item_catalog() -> void:
	_drawer_item_catalog.clear()
	for q_idx in SimConst.QUARTER_DATA_PATHS.keys():
		var path: String = str(SimConst.QUARTER_DATA_PATHS[q_idx])
		if not FileAccess.file_exists(path):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not (parsed is Dictionary):
			continue
		var manifest: Dictionary = parsed as Dictionary
		for n_path in _resolve_narrative_files(manifest):
			if not FileAccess.file_exists(n_path):
				continue
			var n_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(n_path))
			if not (n_parsed is Dictionary):
				continue
			var nd: Dictionary = n_parsed as Dictionary
			for list_key in ["drawer_items", "unlockable_drawer_items", "office_desk_items"]:
				for raw_item in nd.get(list_key, []):
					if raw_item is Dictionary:
						var item: Dictionary = (raw_item as Dictionary).duplicate(true)
						var item_id: String = str(item.get("item_id", ""))
						if not item_id.is_empty():
							if not item.has("title") and item.has("name"):
								item["title"] = item["name"]
							if not item.has("detail") and item.has("description"):
								item["detail"] = item["description"]
							if not item.has("can_place_on_desk"):
								item["can_place_on_desk"] = false
							if not item.has("can_burn"):
								item["can_burn"] = false
							_drawer_item_catalog[item_id] = item
			if int(q_idx) == 1:
				if nd.has("handover_note") and _shared_handover_note.is_empty():
					_shared_handover_note = (nd["handover_note"] as Dictionary).duplicate(true)
				if nd.has("personnel_resume") and _shared_personnel_resume.is_empty():
					_shared_personnel_resume = (nd["personnel_resume"] as Dictionary).duplicate(true)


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
	if not quarter_data.has("handover_note") and not _shared_handover_note.is_empty():
		quarter_data["handover_note"] = _shared_handover_note.duplicate(true)
	if not quarter_data.has("personnel_resume") and not _shared_personnel_resume.is_empty():
		quarter_data["personnel_resume"] = _shared_personnel_resume.duplicate(true)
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


func get_tutorial_coach_data() -> Dictionary:
	return (quarter_data.get("tutorial_coach", {}) as Dictionary).duplicate(true)


func mark_tutorial_completed() -> void:
	state.tutorial_completed = true


func get_deputy_audit_config() -> Dictionary:
	return (quarter_data.get("deputy_audit_config", {}) as Dictionary).duplicate(true)


func unlock_drawer_item(item_id: String) -> bool:
	if item_id.is_empty():
		return false
	if state.drawer_items.has(item_id):
		return false
	state.drawer_items.append(item_id)
	return true


func burn_drawer_item(item_id: String) -> Dictionary:
	if item_id.is_empty() or not state.drawer_items.has(item_id):
		return {"ok": false, "error": "drawer_item_not_found", "time_spent_min": 0}
	var meta: Dictionary = get_drawer_item_meta(item_id)
	if not bool(meta.get("can_burn", false)):
		return {"ok": false, "error": "drawer_item_not_burnable", "time_spent_min": 0}
	state.advance_clock(SimConst.TIME_BURN_DRAWER_NOTE_MIN)
	state.drawer_items.erase(item_id)
	if item_id == "ITEM_HARTENSTEIN_MEMO_DRAFT":
		state.flags["flag_hartenstein_memo_burned"] = true
		state.flags["flag_has_hartenstein_endorsement"] = false
	return {
		"ok": true,
		"error": "",
		"item_id": item_id,
		"time_spent_min": SimConst.TIME_BURN_DRAWER_NOTE_MIN,
		"clock_minutes": state.clock_minutes,
	}


func _sync_q7_cumulative_flags() -> void:
	if state.family_estrangement >= SimConst.ACT1_OVERTIME_COLD_THRESHOLD:
		state.flags["FLAG_ACT1_OVERTIME_COLD_KLARA"] = true
	var late_count: int = 0
	for raw_k in state.flags.keys():
		var k: String = str(raw_k)
		if k.begins_with("FLAG_KRAUSE_LATE_") and bool(state.flags[raw_k]):
			late_count += 1
	if late_count >= SimConst.KRAUSE_RESENTMENT_LATE_THRESHOLD:
		state.flags["FLAG_KRAUSE_RESENTMENT_1"] = true


func _apply_q7_georg_variant_to_doc(doc: Dictionary) -> Dictionary:
	if str(doc.get("doc_id", "")) != "RFM-1939-IND-031":
		return doc
	var out: Dictionary = doc.duplicate(true)
	var georg_alive: bool = bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false))
	if not georg_alive:
		if out.has("sample_title_georg_closed"):
			out["sample_title"] = out["sample_title_georg_closed"]
		var fields: Dictionary = out.get("fields", {})
		if fields.has("berlin_annex_line12"):
			var f12: Dictionary = fields["berlin_annex_line12"] as Dictionary
			if f12.has("value_text_georg_closed"):
				f12["value_text"] = f12["value_text_georg_closed"]
				fields["berlin_annex_line12"] = f12
				out["fields"] = fields
		var st_texts: Dictionary = out.get("stamp_texts", {})
		if st_texts.has("approve_georg_closed"):
			st_texts["approve"] = st_texts["approve_georg_closed"]
			out["stamp_texts"] = st_texts
	return out


func _apply_q7_georg_variant_to_copy(copy_doc: Dictionary) -> Dictionary:
	if str(copy_doc.get("doc_id", "")) != "RFM-1939-IND-031-A":
		return copy_doc
	var out: Dictionary = copy_doc.duplicate(true)
	var georg_alive: bool = bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false))
	if not georg_alive and out.has("private_note_georg_closed"):
		out["private_note"] = out["private_note_georg_closed"]
	return out


func get_family_photo_back_note() -> Dictionary:
	_sync_q7_cumulative_flags()
	if bool(state.flags.get("FLAG_ACT1_OVERTIME_COLD_KLARA", false)) and quarter_data.has("family_photo_back_note_cold"):
		var raw_cold: Variant = quarter_data.get("family_photo_back_note_cold", "")
		if raw_cold is Dictionary:
			return (raw_cold as Dictionary).duplicate(true)
		if raw_cold is String and not str(raw_cold).is_empty():
			return {"raw_text": str(raw_cold)}
	var georg_closed_note: Dictionary = quarter_data.get("family_photo_back_note_georg_closed", {})
	if not georg_closed_note.is_empty() and bool(state.flags.get("flag_q5_georg_declined", false)):
		return georg_closed_note.duplicate(true)
	var coal_deficit_note: Dictionary = quarter_data.get("family_photo_back_note_coal_deficit", {})
	if not coal_deficit_note.is_empty():
		var coal_flags: Array[String] = [
			"flag_q3_coal_cut",
			"flag_q4_endured_cold",
			"flag_q4_winkler_rejected",
			"flag_q4_winkler_prosecuted",
		]
		for f_name in coal_flags:
			if bool(state.flags.get(f_name, false)):
				return coal_deficit_note.duplicate(true)
	var raw_note: Variant = quarter_data.get("family_photo_back_note", {})
	if raw_note is Dictionary:
		return (raw_note as Dictionary).duplicate(true)
	if raw_note is String and not str(raw_note).is_empty():
		return {"raw_text": str(raw_note)}
	return {}


func take_desk_gift_to_drawer(gift_id: String) -> Dictionary:
	if not state.desk_gifts.has(gift_id):
		return {"ok": false, "error": "gift_not_found"}
	var gift: Dictionary = (state.desk_gifts[gift_id] as Dictionary).duplicate(true)
	gift["status"] = "IN_DRAWER"
	state.desk_gifts[gift_id] = gift
	unlock_drawer_item(gift_id)
	return {"ok": true, "error": "", "gift": gift}


func get_desk_gift_meta(gift_id: String) -> Dictionary:
	for raw_gift in quarter_data.get("desk_gift_items", []):
		if raw_gift is Dictionary and str((raw_gift as Dictionary).get("item_id", "")) == gift_id:
			return (raw_gift as Dictionary).duplicate(true)
	return get_drawer_item_meta(gift_id)


func get_drawer_item_meta(item_id: String) -> Dictionary:
	if _drawer_item_catalog.has(item_id):
		return (_drawer_item_catalog[item_id] as Dictionary).duplicate(true)
	for list_key in ["drawer_items", "unlockable_drawer_items", "office_desk_items"]:
		for raw_item in quarter_data.get(list_key, []):
			if raw_item is Dictionary and str((raw_item as Dictionary).get("item_id", "")) == item_id:
				var copy: Dictionary = (raw_item as Dictionary).duplicate(true)
				if not copy.has("title") and copy.has("name"):
					copy["title"] = copy["name"]
				if not copy.has("detail") and copy.has("description"):
					copy["detail"] = copy["description"]
				if not copy.has("can_place_on_desk"):
					copy["can_place_on_desk"] = false
				if not copy.has("can_burn"):
					copy["can_burn"] = false
				return copy
	return {}


func get_budget_hints_data() -> Dictionary:
	return (quarter_data.get("budget_hints", {}) as Dictionary).duplicate(true)


func get_budget_dept_hint(dept_id: String, value_pct: float) -> String:
	var hints: Dictionary = quarter_data.get("budget_hints", {})
	var band: float = float(hints.get("band_pct", 4.0))
	var default_baselines: Dictionary = {"WAR": 34.0, "IND": 26.0, "RAL": 14.0, "CIV": 15.0, "BER": 11.0}
	var raw_depts: Variant = hints.get("departments", [])
	if raw_depts is Dictionary:
		var dept_map: Dictionary = raw_depts as Dictionary
		if dept_map.has(dept_id):
			var d_entry: Dictionary = dept_map[dept_id] as Dictionary
			var base_v: float = float(d_entry.get("baseline_pct", default_baselines.get(dept_id, 20.0)))
			if value_pct < base_v - band:
				return str(d_entry.get("low", ""))
			if value_pct > base_v + band:
				return str(d_entry.get("high", ""))
			return str(d_entry.get("mid", ""))
		return ""
	for entry in raw_depts:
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


func _format_amount_b(val: float) -> String:
	return ("%.0f 億" % val) if abs(val - round(val)) < 0.001 else ("%.1f 億" % val)


func _archive_current_quarter_stamped_docs() -> void:
	var existing_ids: Dictionary = {}
	for raw_past in state.archived_past_documents:
		if raw_past is Dictionary:
			existing_ids[str((raw_past as Dictionary).get("doc_id", ""))] = true
	for doc_id in _doc_index.keys():
		if existing_ids.has(doc_id):
			continue
		var ds: Dictionary = state.document_states.get(doc_id, {})
		if str(ds.get("status", "PENDING")) != "STAMPED":
			continue
		var doc: Dictionary = _doc_index[doc_id]
		var stamp_type: String = str(ds.get("stamp_type", ""))
		var allocated_b: float = float(ds.get("allocated_b", 0.0))
		var decision_text: String = "已批覆 %s 馬克" % _format_amount_b(allocated_b)
		if stamp_type == SimConst.STAMP_APPROVE:
			decision_text = "全額核准 %s 馬克" % _format_amount_b(allocated_b)
		elif stamp_type == SimConst.STAMP_REDUCE:
			decision_text = "核減實撥 %s 馬克" % _format_amount_b(allocated_b)
		elif stamp_type == SimConst.STAMP_REJECT:
			decision_text = "駁回未撥款"
		elif stamp_type == SimConst.STAMP_PROSECUTE:
			decision_text = "移送審計院查辦"
		elif stamp_type == SimConst.STAMP_GREY_PEN:
			decision_text = "灰筆轉列存查"
		var arch_fields: Dictionary = (doc.get("fields", {}) as Dictionary).duplicate(true)
		arch_fields["archived_decision"] = {
			"label": "批覆紀錄",
			"value": stamp_type,
			"value_text": decision_text,
		}
		var short_t: String = str(doc.get("short_title", ""))
		var q_badge: String = "第 %d 季已批歸檔" % state.quarter_index
		state.archived_past_documents.append({
			"doc_id": doc_id,
			"department_id": str(doc.get("department_id", "FIN")),
			"doc_kind": "PAST_STAMPED_DOC",
			"archived_quarter": state.quarter_index,
			"title": short_t if not short_t.is_empty() else str(doc.get("title", "")),
			"category_label": q_badge,
			"intake_badge": q_badge,
			"fields": arch_fields,
		})
		existing_ids[doc_id] = true

	var q_ref_badge: String = "Q%d 歸檔" % state.quarter_index
	for raw_arch in quarter_data.get("archive_docs", []):
		if not (raw_arch is Dictionary):
			continue
		var ad: Dictionary = (raw_arch as Dictionary).duplicate(true)
		var aid: String = str(ad.get("doc_id", ""))
		if aid.is_empty() or existing_ids.has(aid):
			continue
		ad["archived_quarter"] = state.quarter_index
		ad["intake_badge"] = q_ref_badge
		state.archived_past_documents.append(ad)
		existing_ids[aid] = true

	for dyn_id in state.dynamic_archive_docs.keys():
		var did: String = str(dyn_id)
		if did.is_empty() or existing_ids.has(did):
			continue
		var dd: Dictionary = _apply_q7_georg_variant_to_copy((state.dynamic_archive_docs[dyn_id] as Dictionary).duplicate(true))
		dd["archived_quarter"] = state.quarter_index
		dd["intake_badge"] = q_ref_badge
		state.archived_past_documents.append(dd)
		existing_ids[did] = true


func _reset_doc_and_archive_state() -> void:
	state.archive_docs.clear()
	for arch_id in _archive_index.keys():
		if not state.archive_docs.has(arch_id):
			state.archive_docs.append(arch_id)
	for raw_past in state.archived_past_documents:
		if raw_past is Dictionary:
			var past_id: String = str((raw_past as Dictionary).get("doc_id", ""))
			if not past_id.is_empty() and not state.archive_docs.has(past_id):
				state.archive_docs.append(past_id)
	state.phone_call_log.clear()
	state.phone_memos.clear()
	state.pulled_archive_docs.clear()
	state.dynamic_archive_docs.clear()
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
			"deputy_audit_conclusion": "",
			"verified_clean": false,
			"verified_clean_summary": "",
			"baseline_checked": false,
			"prosecute_outcome": "",
			"prosecute_note": "",
			"red_pencil_checks": 0,
			"deputy_audited": false,
			"via_1800_default": false,
			"read_count": 0,
		}


func _setup_initial_state() -> void:
	state.quarter_index = int(quarter_data.get("quarter_index", SimConst.FIRST_QUARTER_INDEX))
	state.act_index = int(quarter_data.get("act_index", SimConst.MIN_ACT_INDEX))
	state.season_key = str(quarter_data.get("season_key", SimConst.SEASON_EARLY_SPRING))
	state.phase = SimConst.PHASE_MORNING_PAPER
	state.clock_minutes = 0
	state.off_balance_debt = SimConst.STARTING_OFF_BALANCE_DEBT_B
	state.quarter_start_cash_b = SimConst.Q1_START_CASH_B
	state.quarter_tax_b = float(quarter_data.get("base_tax_b", SimConst.Q1_BASE_TAX_B))
	state.quarter_bond_b = float(quarter_data.get("base_voluntary_bond_b", SimConst.Q1_BASE_VOLUNTARY_BOND_B))
	state.quarter_special_levy_b = float(quarter_data.get("special_levy_inflow_b", 0.0))
	state.quarter_special_levy_label = str(quarter_data.get("special_levy_label", ""))
	state.quarter_forfeiture_b = 0.0
	state.quarter_reserve_cash_b = 0.0
	state.next_quarter_ind_tax_bonus_b = 0.0
	state.heavy_ind_cap = SimConst.Q1_HEAVY_IND_CAP
	state.civil_goods = SimConst.Q1_CIVIL_GOODS_POOL
	state.civil_alloc = SimConst.Q1_CIVIL_GOODS_POOL
	state.civil_need_base = SimConst.Q1_CIVIL_NEED_BASE
	state.family_cash = SimConst.Q1_FAMILY_CASH_START_RM
	state.has_deputy_index_tabs = true
	if state.quarter_index >= 2:
		state.prologue_seen = true
		state.onboarding_briefing_done = true
		state.tutorial_completed = true
	state.overtime_used = false
	state.night_locked_by_overtime = false
	state.night_choice_id = ""
	state.night_memo_text = ""
	state.drawer_items.clear()
	for item_entry in quarter_data.get("drawer_items", []):
		unlock_drawer_item(str(item_entry.get("item_id", "")))
	state.phone_memos.clear()
	var transient_phone_keys: Array[String] = []
	for raw_k in state.flags.keys():
		var k: String = str(raw_k)
		if k.begins_with("PHONE_NOTE_") or k.begins_with("PHONE_RECEIPT_"):
			transient_phone_keys.append(k)
	for tk in transient_phone_keys:
		state.flags.erase(tk)
	state.flags.erase("MARTIN_LATE_DISPATCH_REPLY")

	_reset_doc_and_archive_state()
	EconomyScript.recompute_state_metrics(state)


func advance_to_next_quarter() -> Dictionary:
	if state.phase != SimConst.PHASE_QUARTER_COMPLETE:
		return {"ok": false, "error": "invalid_phase"}
	if not SimConst.has_next_quarter(state.quarter_index):
		return {"ok": false, "error": "no_next_quarter"}
	var next_q: int = state.quarter_index + 1
	var next_path: String = SimConst.get_quarter_data_path(next_q)
	_archive_current_quarter_stamped_docs()
	var load_res: Dictionary = load_quarter_data(next_path)
	if not bool(load_res.get("ok", false)):
		return load_res

	state.quarter_index = int(quarter_data.get("quarter_index", next_q))
	state.act_index = int(quarter_data.get("act_index", state.act_index))
	state.season_key = str(quarter_data.get("season_key", state.season_key))
	state.phase = SimConst.PHASE_MORNING_PAPER
	state.clock_minutes = 0
	state.quarter_start_cash_b = state.cash_rm
	state.quarter_tax_b = float(quarter_data.get("base_tax_b", SimConst.Q1_BASE_TAX_B))
	if state.next_quarter_ind_tax_bonus_b > 0.0:
		state.quarter_tax_b += state.next_quarter_ind_tax_bonus_b
		state.flags["LAST_IND_TAX_BONUS_B"] = state.next_quarter_ind_tax_bonus_b
		state.next_quarter_ind_tax_bonus_b = 0.0
	else:
		state.flags.erase("LAST_IND_TAX_BONUS_B")
	state.quarter_bond_b = float(quarter_data.get("base_voluntary_bond_b", SimConst.Q1_BASE_VOLUNTARY_BOND_B))
	state.quarter_special_levy_b = float(quarter_data.get("special_levy_inflow_b", 0.0))
	state.quarter_special_levy_label = str(quarter_data.get("special_levy_label", ""))
	state.quarter_forfeiture_b = 0.0
	state.quarter_reserve_cash_b = 0.0
	state.flags.erase("BUDGET_WAR_UNDER_REDLINE")
	state.flags.erase("BUDGET_IND_UNDER_REDLINE")
	state.quarter_reversal_b = 0.0
	state.quarter_issued_debt_b = 0.0
	state.quarter_deferred_b = 0.0
	state.quarter_requisitioned_tons = 0.0
	state.quarter_requisition_cash_b = 0.0
	state.overtime_used = false
	state.night_locked_by_overtime = false
	state.night_choice_id = ""
	state.night_memo_text = ""
	if state.quarter_index >= 2:
		state.prologue_seen = true
		state.onboarding_briefing_done = true
		state.tutorial_completed = true

	var remaining_investments: Array = []
	for raw_inv in state.pending_heavy_ind_investments:
		if raw_inv is Dictionary:
			var inv: Dictionary = raw_inv as Dictionary
			if int(inv.get("due_quarter", -1)) == state.quarter_index:
				state.heavy_ind_cap += float(inv.get("bonus_cap", 0.0))
			else:
				remaining_investments.append(inv)
	state.pending_heavy_ind_investments = remaining_investments

	if state.quarter_index == 4 and bool(state.flags.get("flag_q3_ind_westwall_full_approved", false)):
		if not state.desk_gifts.has("LINDNER_CIGAR_BOX"):
			state.desk_gifts["LINDNER_CIGAR_BOX"] = {
				"status": "ON_DESK",
				"voucher_used": false,
			}
	elif state.quarter_index == 6 and bool(state.flags.get("flag_q5_lindner_gift_pending_q6", false)):
		if not state.desk_gifts.has("LINDNER_CIGAR_BOX"):
			state.desk_gifts["LINDNER_CIGAR_BOX"] = {
				"status": "ON_DESK",
				"voucher_used": false,
			}
		state.flags["flag_q5_lindner_gift_pending_q6"] = false

	state.phone_memos.clear()
	var transient_phone_keys: Array[String] = []
	for raw_k in state.flags.keys():
		var k: String = str(raw_k)
		if k.begins_with("PHONE_NOTE_") or k.begins_with("PHONE_RECEIPT_"):
			transient_phone_keys.append(k)
	for tk in transient_phone_keys:
		state.flags.erase(tk)
	state.flags.erase("MARTIN_LATE_DISPATCH_REPLY")

	_reset_doc_and_archive_state()
	_sync_q7_cumulative_flags()
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"quarter_index": state.quarter_index,
		"phase": state.phase,
		"quarter_start_cash_b": state.quarter_start_cash_b,
		"quarter_reversal_b": state.quarter_reversal_b,
	}


func get_state() -> StateScript:
	return state


func save_state_dict() -> Dictionary:
	return state.to_dict()


func load_state_dict(data: Dictionary) -> void:
	var target_q: int = int(data.get("quarter_index", SimConst.FIRST_QUARTER_INDEX))
	var q_path: String = SimConst.get_quarter_data_path(target_q)
	if q_path.is_empty():
		q_path = SimConst.Q1_DATA_PATH
	load_quarter_data(q_path)
	state = StateScript.from_dict(data)
	_sync_q7_cumulative_flags()
	EconomyScript.recompute_state_metrics(state)


func get_quarter_data() -> Dictionary:
	return quarter_data.duplicate(true)


func get_doc_data(doc_id: String) -> Dictionary:
	if not _doc_index.has(doc_id):
		return {}
	return _apply_q7_georg_variant_to_doc((_doc_index[doc_id] as Dictionary).duplicate(true))


func get_archive_doc_data(doc_id: String) -> Dictionary:
	if _archive_index.has(doc_id):
		return (_archive_index[doc_id] as Dictionary).duplicate(true)
	if state.dynamic_archive_docs.has(doc_id):
		return _apply_q7_georg_variant_to_copy((state.dynamic_archive_docs[doc_id] as Dictionary).duplicate(true))
	for raw_past in state.archived_past_documents:
		if raw_past is Dictionary and str((raw_past as Dictionary).get("doc_id", "")) == doc_id:
			return (raw_past as Dictionary).duplicate(true)
	return {}


func get_all_archive_docs() -> Array:
	var result: Array = []
	var seen: Dictionary = {}
	for arch in quarter_data.get("archive_docs", []):
		var d: Dictionary = (arch as Dictionary).duplicate(true)
		var aid: String = str(d.get("doc_id", ""))
		if not seen.has(aid):
			seen[aid] = true
			result.append(d)
	for doc_id in state.dynamic_archive_docs.keys():
		var did: String = str(doc_id)
		if not seen.has(did):
			seen[did] = true
			result.append(_apply_q7_georg_variant_to_copy((state.dynamic_archive_docs[doc_id] as Dictionary).duplicate(true)))
	for raw_past in state.archived_past_documents:
		if raw_past is Dictionary:
			var pd: Dictionary = (raw_past as Dictionary).duplicate(true)
			var pid: String = str(pd.get("doc_id", ""))
			if not seen.has(pid):
				seen[pid] = true
				result.append(pd)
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
	state.flags.erase("BUDGET_WAR_UNDER_REDLINE")
	state.flags.erase("BUDGET_IND_UNDER_REDLINE")
	var war_ratio: float = float(sanitized.get("WAR", 0.0))
	if war_ratio < SimConst.BUDGET_WAR_REDLINE_RATIO - SimConst.BUDGET_SUM_TOLERANCE_RATIO:
		state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.BUDGET_WAR_UNDER_W_DELTA)
		state.flags["BUDGET_WAR_UNDER_REDLINE"] = true
	elif war_ratio >= SimConst.BUDGET_WAR_HIGH_RATIO - SimConst.BUDGET_SUM_TOLERANCE_RATIO:
		state.add_faction_shelter(SimConst.FACTION_MILITARY, SimConst.BUDGET_WAR_HIGH_S_DELTA)
	var ind_ratio: float = float(sanitized.get("IND", 0.0))
	if ind_ratio < SimConst.BUDGET_IND_REDLINE_RATIO - SimConst.BUDGET_SUM_TOLERANCE_RATIO:
		state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.BUDGET_IND_UNDER_W_DELTA)
		state.flags["BUDGET_IND_UNDER_REDLINE"] = true
		state.next_quarter_ind_tax_bonus_b = 0.0
	elif ind_ratio > 0.30 + SimConst.BUDGET_SUM_TOLERANCE_RATIO:
		var ind_extra_steps: float = (ind_ratio - 0.30) / 0.05
		state.next_quarter_ind_tax_bonus_b = clamp(
			round(ind_extra_steps * SimConst.BUDGET_IND_TAX_BONUS_PER_5PCT_B * 10.0) / 10.0,
			0.0,
			SimConst.BUDGET_IND_TAX_BONUS_CAP_B
		)
	else:
		state.next_quarter_ind_tax_bonus_b = 0.0
	var res_ratio: float = float(sanitized.get("RESERVE", 0.0))
	if res_ratio > SimConst.BUDGET_RESERVE_BASELINE_RATIO + SimConst.BUDGET_SUM_TOLERANCE_RATIO:
		var res_extra_steps: float = (res_ratio - SimConst.BUDGET_RESERVE_BASELINE_RATIO) / 0.05
		state.quarter_reserve_cash_b = clamp(
			round(res_extra_steps * SimConst.BUDGET_RESERVE_CASH_PER_5PCT_B * 10.0) / 10.0,
			0.0,
			SimConst.BUDGET_RESERVE_CASH_CAP_B
		)
	else:
		state.quarter_reserve_cash_b = 0.0
	state.heavy_ind_alloc = state.heavy_ind_cap * ind_ratio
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
	var call_triggered: bool = _try_trigger_incoming_call("on_open_" + doc_id)
	return {
		"ok": true,
		"error": "",
		"time_spent_min": SimConst.TIME_READ_DOCUMENT_MIN,
		"incoming_call_triggered": call_triggered,
		"document": get_doc_data(doc_id),
	}


func get_incoming_call_data() -> Dictionary:
	var raw: Variant = quarter_data.get("incoming_call", {})
	if raw is Dictionary:
		return (raw as Dictionary).duplicate(true)
	return {}


func _incoming_call_flag_key(suffix: String) -> String:
	return "flag_q%d_incoming_call_%s" % [state.quarter_index, suffix]


func _resolve_incoming_call_branch_key(inc: Dictionary) -> String:
	var call_id: String = str(inc.get("call_id", ""))
	if call_id == "Q1_INCOMING_LINDNER":
		var ds: Dictionary = state.document_states.get("RFM-1938-IND-004", {})
		var st_type: String = str(ds.get("stamp_type", ""))
		if st_type == SimConst.STAMP_APPROVE:
			return "branch_b"
		return "branch_a"
	if call_id == "Q3_INCOMING_LINDNER":
		if bool(state.flags.get("flag_q1_lindner_cut_or_rejected", false)):
			return "branch_hostile"
		return "branch_friendly"
	return "default"


func _try_trigger_incoming_call(trigger_event: String) -> bool:
	var inc: Dictionary = quarter_data.get("incoming_call", {})
	if inc.is_empty():
		return false
	if str(inc.get("trigger", "")) != trigger_event:
		return false
	var trig_key: String = _incoming_call_flag_key("triggered")
	if bool(state.flags.get(trig_key, false)):
		return false
	state.flags[trig_key] = true
	return true


func has_active_incoming_call() -> bool:
	var inc: Dictionary = quarter_data.get("incoming_call", {})
	if inc.is_empty():
		return false
	var trig: bool = bool(state.flags.get(_incoming_call_flag_key("triggered"), false))
	var resolved: bool = bool(state.flags.get(_incoming_call_flag_key("resolved"), false))
	var dismissed: bool = bool(state.flags.get(_incoming_call_flag_key("dismissed"), false))
	return trig and (not resolved) and (not dismissed)


func get_active_incoming_call() -> Dictionary:
	if not has_active_incoming_call():
		return {}
	var inc: Dictionary = quarter_data.get("incoming_call", {})
	var branch_key: String = _resolve_incoming_call_branch_key(inc)
	var branches: Dictionary = inc.get("branches", {})
	var branch_data: Dictionary = branches.get(branch_key, branches.get("default", {})) as Dictionary
	if branch_data.is_empty():
		return {}
	return {
		"call_id": str(inc.get("call_id", "")),
		"banner_label": str(inc.get("banner_label", "")),
		"speaker_name": str(inc.get("speaker_name", "")),
		"role_title": str(inc.get("role_title", "")),
		"portrait_art_id": str(inc.get("portrait_art_id", "PORTRAIT-01")),
		"branch_key": branch_key,
		"opening": str(branch_data.get("opening", "")),
		"choices": (branch_data.get("choices", []) as Array).duplicate(true),
	}


func resolve_incoming_call(choice_id: String) -> Dictionary:
	var active: Dictionary = get_active_incoming_call()
	if active.is_empty():
		var already_done: bool = bool(state.flags.get(_incoming_call_flag_key("resolved"), false))
		return {
			"ok": false,
			"error": "incoming_call_already_resolved" if already_done else "no_active_incoming_call",
			"time_spent_min": 0,
		}
	var matched: Dictionary = {}
	for raw_c in active.get("choices", []):
		if raw_c is Dictionary and str((raw_c as Dictionary).get("choice_id", "")) == choice_id:
			matched = (raw_c as Dictionary).duplicate(true)
			break
	if matched.is_empty():
		return {"ok": false, "error": "invalid_incoming_call_choice", "time_spent_min": 0}
	for f_name in matched.get("flags", []):
		state.flags[str(f_name)] = true
	var fw_deltas: Dictionary = matched.get("faction_w_deltas", {})
	for fw_key in fw_deltas.keys():
		state.add_faction_hostility(str(fw_key), float(fw_deltas[fw_key]))
	var memo_txt: String = str(matched.get("memo", ""))
	if not memo_txt.is_empty():
		_append_phone_memo(str(active.get("speaker_name", "急電")), memo_txt)
	state.flags[_incoming_call_flag_key("resolved")] = true
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"call_id": str(active.get("call_id", "")),
		"choice_id": choice_id,
		"branch_key": str(active.get("branch_key", "")),
		"reply_followup": str(matched.get("reply_followup", "")),
		"memo": memo_txt,
		"time_spent_min": 0,
		"clock_minutes": state.clock_minutes,
	}


func dismiss_incoming_call() -> Dictionary:
	if not has_active_incoming_call():
		return {"ok": false, "error": "no_active_incoming_call", "time_spent_min": 0}
	state.flags[_incoming_call_flag_key("dismissed")] = true
	return {
		"ok": true,
		"error": "",
		"time_spent_min": 0,
		"clock_minutes": state.clock_minutes,
	}


func get_martin_sticky_notes() -> Array:
	var mp: Dictionary = quarter_data.get("morning_paper", {})
	var raw: Variant = mp.get("martin_sticky_notes", [])
	if raw is Array:
		return (raw as Array).duplicate(true)
	return []


func get_weber_paper_margin_note() -> String:
	var mp: Dictionary = quarter_data.get("morning_paper", {})
	return str(mp.get("weber_paper_margin_note", ""))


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
	var audit_cfg: Dictionary = get_deputy_audit_config()
	var cfg_target_id: String = str(audit_cfg.get("target_doc_id", "RFM-1938-IND-004"))
	var cfg_copy_id: String = str(audit_cfg.get("copy_doc_id", SimConst.DEPUTY_AUDIT_COPY_DOC_ID))
	var cfg_ev_a: String = str(audit_cfg.get("evidence_field_a", audit_cfg.get("copy_field_a", "")))
	var cfg_ev_b: String = str(audit_cfg.get("evidence_field_b", audit_cfg.get("copy_field_b", "")))
	var cfg_base_ref: String = str(audit_cfg.get("baseline_ref_id", ""))
	var cfg_base_a: String = str(audit_cfg.get("baseline_field_a", ""))
	var cfg_base_b: String = str(audit_cfg.get("baseline_field_b", ""))
	var cfg_base_proven: bool = bool(audit_cfg.get("baseline_is_proven", true))

	var found_flaw: bool = false
	var seal_exemption_checked: bool = false
	var verified_clean: bool = false
	var summary: String = ""
	var match_alt: bool = false
	var matched_alt_summary: String = ""
	for raw_alt in doc.get("alt_evidence_matches", []):
		if raw_alt is Dictionary:
			var alt: Dictionary = raw_alt as Dictionary
			if str(alt.get("field_a", "")) == field_a and str(alt.get("ref_id", "")) == ref_id and str(alt.get("field_b", "")) == field_b:
				match_alt = true
				matched_alt_summary = str(alt.get("summary", ""))
				break
	var item_shortcut: Dictionary = audit_cfg.get("item_shortcut", {})
	var shortcut_item_id: String = str(item_shortcut.get("item_id", ""))
	var match_item_shortcut: bool = (
		not shortcut_item_id.is_empty()
		and doc_id == cfg_target_id
		and ref_id == shortcut_item_id
		and state.drawer_items.has(shortcut_item_id)
		and str(item_shortcut.get("field_a", "")) == field_a
		and str(item_shortcut.get("field_b", "")) == field_b
	)
	var is_seal_collision: bool = (
		not match_spec.is_empty()
		and bool(match_spec.get("is_seal_exemption_collision", false))
		and str(match_spec.get("field_a", "")) == field_a
		and str(match_spec.get("ref_id", "")) == ref_id
		and str(match_spec.get("field_b", "")) == field_b
	)
	if is_seal_collision:
		seal_exemption_checked = true
		summary = str(match_spec.get("summary", ""))
		doc_state["seal_exemption_checked"] = true
		doc_state["evidence_summary"] = summary
		var ex_refs: Array = doc_state.get("evidence_ref_ids", [])
		if not ex_refs.has(ref_id):
			ex_refs.append(ref_id)
		doc_state["evidence_ref_ids"] = ex_refs
	elif not match_spec.is_empty() or match_item_shortcut or match_alt:
		var match_copy: bool = (
			doc_id == cfg_target_id
			and ref_id == cfg_copy_id
			and state.dynamic_archive_docs.has(ref_id)
			and (cfg_ev_a.is_empty() or cfg_ev_a == field_a)
			and (cfg_ev_b.is_empty() or cfg_ev_b == field_b)
		)
		var is_unproven_baseline_pair: bool = (not cfg_base_proven) and doc_id == cfg_target_id and ref_id == cfg_base_ref
		var match_spec_direct: bool = (
			not match_spec.is_empty()
			and (not is_unproven_baseline_pair)
			and str(match_spec.get("field_a", "")) == field_a
			and str(match_spec.get("ref_id", "")) == ref_id
			and str(match_spec.get("field_b", "")) == field_b
		)
		if match_copy or match_spec_direct or match_item_shortcut or match_alt:
			found_flaw = true
			if (match_copy or match_item_shortcut) and not str(audit_cfg.get("evidence_summary", "")).is_empty():
				summary = str(audit_cfg.get("evidence_summary", ""))
			elif match_alt:
				summary = matched_alt_summary
			else:
				summary = str(match_spec.get("summary", ""))
			doc_state["evidence_found"] = true
			doc_state["evidence_summary"] = summary
			var ref_ids: Array = doc_state.get("evidence_ref_ids", [])
			if not ref_ids.has(ref_id):
				ref_ids.append(ref_id)
			doc_state["evidence_ref_ids"] = ref_ids

	if (not found_flaw) and (not seal_exemption_checked):
		for raw_comp in doc.get("compliant_checks", []):
			if raw_comp is Dictionary:
				var comp: Dictionary = raw_comp as Dictionary
				if str(comp.get("field_a", "")) == field_a and str(comp.get("ref_id", "")) == ref_id and str(comp.get("field_b", "")) == field_b:
					verified_clean = true
					summary = str(comp.get("summary", ""))
					doc_state["verified_clean"] = true
					doc_state["verified_clean_summary"] = summary
					if (ref_id == cfg_base_ref or ref_id == "RFM-1938-PRC-Q2") and (not cfg_base_a.is_empty()) and field_a == cfg_base_a:
						doc_state["baseline_checked"] = true
					break

	if (not found_flaw) and (not seal_exemption_checked) and (not cfg_base_proven) and doc_id == cfg_target_id and ref_id == cfg_base_ref:
		if (cfg_base_a.is_empty() or field_a == cfg_base_a) and (cfg_base_b.is_empty() or field_b == cfg_base_b):
			doc_state["baseline_checked"] = true

	state.document_states[doc_id] = doc_state
	return {
		"ok": true,
		"error": "",
		"found_flaw": found_flaw,
		"seal_exemption_checked": seal_exemption_checked,
		"verified_clean": verified_clean,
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
	var deputy_audit_conclusion: String = ""
	var time_spent_min: int = SimConst.TIME_PHONE_CALL_MIN
	var late_dispatch: bool = false
	var late_reply: String = ""

	var phone_note: String = ""
	var phone_receipt: String = ""
	var audit_cfg: Dictionary = get_deputy_audit_config()
	var dispatch_choice_id: String = str(audit_cfg.get("choice_id", SimConst.PHONE_102_DISPATCH_CHOICE_ID))
	var dispatch_target_id: String = str(audit_cfg.get("target_doc_id", "RFM-1938-IND-004"))
	if ext_id == "102" and choice_id == dispatch_choice_id:
		var audit_res: Dictionary = _execute_deputy_audit(
			dispatch_target_id,
			str(matched_choice.get("reply_followup_late", ""))
		)
		if not bool(audit_res.get("ok", false)):
			return audit_res
		time_spent_min = int(audit_res.get("time_spent_min", SimConst.TIME_DEPUTY_AUDIT_MIN))
		late_dispatch = bool(audit_res.get("late_dispatch", false))
		late_reply = str(audit_res.get("late_reply", ""))
		delivered_archive_id = str(audit_res.get("created_archive_id", ""))
		deputy_audit_conclusion = str(audit_res.get("deputy_audit_conclusion", ""))
		phone_note = str(state.flags.get("PHONE_NOTE_102", ""))
		phone_receipt = str(state.flags.get("PHONE_RECEIPT_102", ""))
	else:
		state.advance_clock(SimConst.TIME_PHONE_CALL_MIN)
		var json_has_effects: bool = (
			matched_choice.has("flags")
			or matched_choice.has("contact_note")
			or matched_choice.has("receipt")
			or matched_choice.has("memo")
		)
		if json_has_effects:
			for f_name in matched_choice.get("flags", []):
				state.flags[str(f_name)] = true
			var t_deltas: Dictionary = matched_choice.get("trust_deltas", {})
			for tk in t_deltas.keys():
				state.add_character_trust(str(tk), int(t_deltas[tk]))
			phone_note = str(matched_choice.get("contact_note", ""))
			phone_receipt = str(matched_choice.get("receipt", ""))
			var memo_txt: String = str(matched_choice.get("memo", ""))
			if not memo_txt.is_empty():
				_append_phone_memo(ext_id, memo_txt)
		elif ext_id == "101":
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
		"deputy_audit_conclusion": deputy_audit_conclusion,
		"contact_note": phone_note,
		"receipt": phone_receipt,
		"time_spent_min": time_spent_min,
		"clock_minutes": state.clock_minutes,
	}


func _get_phone_102_dispatch_choice() -> Dictionary:
	var audit_cfg: Dictionary = get_deputy_audit_config()
	var dispatch_choice_id: String = str(audit_cfg.get("choice_id", SimConst.PHONE_102_DISPATCH_CHOICE_ID))
	var ext_102: Dictionary = quarter_data.get("phone_extensions", {}).get("102", {})
	for c in ext_102.get("choices", []):
		if str(c.get("choice_id", "")) == dispatch_choice_id:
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
	var audit_cfg: Dictionary = get_deputy_audit_config()
	var late_flag_id: String = str(audit_cfg.get("late_flag_id", "flag_martin_missed_clinic_q1"))
	var cfg_copy_id: String = str(audit_cfg.get("copy_doc_id", SimConst.DEPUTY_AUDIT_COPY_DOC_ID))
	var is_late: bool = state.clock_minutes >= SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN
	state.advance_clock(SimConst.TIME_DEPUTY_AUDIT_MIN)
	var late_reply: String = ""
	if is_late:
		state.hidden_deputy_strain += SimConst.DEPUTY_STRAIN_DELTA
		state.flags[late_flag_id] = true
		late_reply = late_reply_override
		state.flags["MARTIN_LATE_DISPATCH_REPLY"] = late_reply
		_sync_q7_cumulative_flags()
	doc_state["deputy_audited"] = true
	state.document_states[doc_id] = doc_state
	state.flags["flag_q%d_martin_audit_done" % state.quarter_index] = true

	var created_archive_id: String = ""
	var template: Dictionary = quarter_data.get("deputy_audit_copy_doc", {})
	if not template.is_empty():
		var copy_doc: Dictionary = _apply_q7_georg_variant_to_copy(template.duplicate(true))
		created_archive_id = str(copy_doc.get("doc_id", cfg_copy_id))
		state.dynamic_archive_docs[created_archive_id] = copy_doc
		if not state.archive_docs.has(created_archive_id):
			state.archive_docs.append(created_archive_id)
		if not state.pulled_archive_docs.has(created_archive_id):
			state.pulled_archive_docs.append(created_archive_id)
		state.flags["MARTIN_AUDIT_COPY_CREATED"] = true
		var p_note: String = str(audit_cfg.get("phone_note", "馬丁已完成現場密查"))
		state.flags["PHONE_NOTE_102"] = p_note
		if is_late:
			var late_fmt: String = str(audit_cfg.get("late_receipt_fmt", "%s密查便條 %s 已送入卷宗櫃與案頭"))
			state.flags["PHONE_RECEIPT_102"] = late_fmt % [late_reply, created_archive_id]
			_append_phone_memo("102", late_reply)
		else:
			var norm_fmt: String = str(audit_cfg.get("normal_receipt_fmt", "馬丁已完成現場密查，便條 %s 已送入卷宗櫃與案頭"))
			state.flags["PHONE_RECEIPT_102"] = norm_fmt % created_archive_id
		var memo_txt: String = str(audit_cfg.get("memo_text", "馬丁帶回密查便條 %s。" % created_archive_id))
		_append_phone_memo("102", memo_txt)
	var conclusion: String = str(audit_cfg.get("deputy_audit_conclusion", audit_cfg.get("evidence_summary", "")))
	doc_state["deputy_audit_conclusion"] = conclusion
	doc_state["evidence_found"] = true
	doc_state["evidence_summary"] = str(audit_cfg.get("evidence_summary", conclusion))
	var ref_ids: Array = doc_state.get("evidence_ref_ids", [])
	if not created_archive_id.is_empty() and not ref_ids.has(created_archive_id):
		ref_ids.append(created_archive_id)
	doc_state["evidence_ref_ids"] = ref_ids
	state.document_states[doc_id] = doc_state
	return {
		"ok": true,
		"error": "",
		"time_spent_min": SimConst.TIME_DEPUTY_AUDIT_MIN,
		"clock_minutes": state.clock_minutes,
		"late_dispatch": is_late,
		"late_reply": late_reply,
		"created_archive_id": created_archive_id,
		"deputy_audit_conclusion": conclusion,
	}


func dispatch_deputy_audit(doc_id: String) -> Dictionary:
	var call_key: String = "%d_%s_102" % [state.quarter_index, state.phase]
	if state.phone_call_log.has(call_key):
		return {"ok": false, "error": "already_called_this_phase", "time_spent_min": 0}
	var audit_cfg: Dictionary = get_deputy_audit_config()
	var dispatch_choice_id: String = str(audit_cfg.get("choice_id", SimConst.PHONE_102_DISPATCH_CHOICE_ID))
	var dispatch_choice: Dictionary = _get_phone_102_dispatch_choice()
	var res: Dictionary = _execute_deputy_audit(doc_id, str(dispatch_choice.get("reply_followup_late", "")))
	if bool(res.get("ok", false)):
		var ext_102: Dictionary = quarter_data.get("phone_extensions", {}).get("102", {})
		var reply_txt: String = str(dispatch_choice.get("reply_followup", ""))
		state.phone_call_log[call_key] = {
			"ext_id": "102",
			"choice_id": dispatch_choice_id,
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
	var forfeiture_b: float = 0.0
	var prosecute_outcome: String = ""
	var prosecute_note: String = ""

	var audit_cfg: Dictionary = get_deputy_audit_config()
	var cfg_target_id: String = str(audit_cfg.get("target_doc_id", "RFM-1938-IND-004"))
	var cfg_copy_id: String = str(audit_cfg.get("copy_doc_id", SimConst.DEPUTY_AUDIT_COPY_DOC_ID))
	var cfg_uninspected_flag: String = str(audit_cfg.get("uninspected_approve_flag_id", ""))
	var cfg_base_proven: bool = bool(audit_cfg.get("baseline_is_proven", true))

	if stamp_type == SimConst.STAMP_APPROVE:
		allocated_b = requested_b
		if bool(doc.get("is_blood_ledger", false)):
			state.hidden_blood_ledger_count += 1
		if doc_id == "RFM-1938-IND-004":
			state.flags["flag_q1_lindner_approved"] = true
		elif doc_id == "RFM-1938-IND-019":
			state.flags["flag_q3_ind_westwall_full_approved"] = true
			state.add_faction_shelter(SimConst.FACTION_INDUSTRY, 0.3)
		elif doc_id == "RFM-1938-BER-014":
			state.flags["flag_q3_coal_full_approved"] = true
			state.flags["flag_q3_coal_approved"] = true
		elif doc_id == "RFM-1938-BER-023":
			state.flags["flag_q4_winkler_protected"] = true
			state.adjust_audit_cracks(SimConst.Q4_WINKLER_APPROVE_AUDIT_PENALTY)
			state.add_faction_hostility(SimConst.FACTION_BANK, SimConst.Q4_WINKLER_APPROVE_BANK_W_DELTA)
		elif doc_id == "RFM-1939-IND-003":
			state.flags["flag_q5_ind_rubber_approved"] = true
			state.pending_heavy_ind_investments.append({
				"source_doc_id": doc_id,
				"due_quarter": 7,
				"bonus_cap": SimConst.Q5_IND_RUBBER_APPROVE_HEAVY_CAP_BONUS,
			})
			if not state.desk_gifts.has("LINDNER_CIGAR_BOX"):
				state.flags["flag_q5_lindner_gift_pending_q6"] = true
		elif doc_id == "RFM-1939-RAL-006":
			state.flags["flag_q5_ral_east_approved"] = true
		elif doc_id == "RFM-1939-BER-017":
			state.flags["flag_q6_wolf_dest_approved"] = true
			state.flags["flag_wolf_channel_open"] = true
			state.add_faction_shelter(SimConst.FACTION_SECURITY, SimConst.Q6_WOLF_DEST_APPROVE_SHELTER_DELTA)
			unlock_drawer_item("ITEM_WOLF_DIRECT_CARD")
		elif doc_id == "RFM-1939-WAR-015":
			state.flags["flag_q6_war_reserve_approved"] = true
		elif doc_id == "RFM-1939-IND-022":
			state.flags["flag_q6_ind_subsidy_approved"] = true
			if bool(state.flags.get("flag_q5_georg_promised_help", false)) and not bool(state.flags.get("flag_q5_georg_declined", false)):
				state.flags["FLAG_GEORG_SHOP_ALIVE_Q7"] = true
		elif doc_id == "RFM-1939-WAR-029":
			state.flags["flag_q7_war_mobilization_approved"] = true
		elif doc_id == "RFM-1939-IND-031":
			if bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false)):
				state.flags["flag_q7_georg_annexed_today"] = true
				state.family_estrangement += SimConst.OVERTIME_ESTRANGEMENT_DELTA
				_sync_q7_cumulative_flags()
			else:
				state.flags["flag_q7_georg_already_closed"] = true
		if has_flaw:
			if doc_id == cfg_target_id and (not bool(doc_state.get("deputy_audited", false))) and (not cfg_uninspected_flag.is_empty()):
				state.flags[cfg_uninspected_flag] = true
			if state.quarter_index == 1:
				state.add_faction_shelter(SimConst.FACTION_INDUSTRY, SimConst.APPROVE_FLAW_LINDNER_S_DELTA)
			if doc_id != "RFM-1938-BER-023":
				state.add_faction_hostility(SimConst.FACTION_BANK, SimConst.APPROVE_FLAW_BANK_W_DELTA)
	elif stamp_type == SimConst.STAMP_REDUCE:
		var default_reduce: float = float(doc.get("overcharge_total_b", 0.0)) if evidence_found else 0.0
		if doc_id == "RFM-1938-BER-023" or doc_id == "RFM-1939-BER-017":
			default_reduce = requested_b
		elif doc_id == "RFM-1939-WAR-029" or doc_id == "RFM-1939-IND-031":
			default_reduce = float(doc.get("overcharge_total_b", 0.0))
		var req_reduce: float = float(payload.get("reduce_amount_b", default_reduce))
		if req_reduce < 0.0 or req_reduce > requested_b:
			return {"ok": false, "error": "invalid_reduce_amount", "time_spent_min": 0}
		reduced_b = req_reduce
		allocated_b = requested_b - reduced_b
		if doc_id == "RFM-1938-IND-004" and reduced_b > 0.0:
			state.flags["flag_q1_lindner_cut_or_rejected"] = true
		elif doc_id == "RFM-1938-IND-019" and reduced_b > 0.0:
			state.flags["flag_q3_ind_westwall_cut"] = true
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, 0.5)
		elif doc_id == "RFM-1938-BER-014" and reduced_b > 0.0:
			state.flags["flag_q3_coal_cut"] = true
		elif doc_id == "RFM-1938-BER-023":
			allocated_b = 0.0
			reduced_b = requested_b
			state.flags["flag_q4_winkler_rejected"] = true
		elif doc_id == "RFM-1939-IND-003":
			state.flags["flag_q5_ind_rubber_reduced"] = true
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.Q5_IND_RUBBER_CUT_IND_W_DELTA)
		elif doc_id == "RFM-1939-RAL-006" and reduced_b > 0.0:
			state.flags["flag_q5_ral_east_cut"] = true
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.Q5_RAL_EAST_CUT_WAR_W_DELTA)
		elif doc_id == "RFM-1939-BER-017":
			allocated_b = 0.0
			reduced_b = requested_b
			state.flags["flag_q6_wolf_dest_rejected"] = true
			state.add_faction_hostility(SimConst.FACTION_SECURITY, SimConst.Q6_WOLF_DEST_REJECT_W_DELTA)
		elif doc_id == "RFM-1939-WAR-015" and reduced_b > 0.0:
			state.flags["flag_q6_war_reserve_cut"] = true
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.Q6_WAR_RESERVE_CUT_W_DELTA)
		elif doc_id == "RFM-1939-IND-022":
			state.flags["flag_q6_ind_subsidy_reduced"] = true
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.Q6_IND_SUBSIDY_CUT_IND_W_DELTA)
		elif doc_id == "RFM-1939-WAR-029" and reduced_b > 0.0:
			state.flags["flag_q7_war_reduced"] = true
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.Q7_WAR_REDUCE_W_DELTA)
		elif doc_id == "RFM-1939-IND-031" and reduced_b > 0.0:
			if bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false)):
				state.flags["FLAG_Q7_GEORG_SAVED_BY_CUT"] = true
				state.flags["FLAG_Q10_GEORG_COPPER_ARC"] = true
				state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.Q7_IND_CUT_W_DELTA)
		if has_flaw and evidence_found and reduced_b > 0.0:
			state.add_faction_shelter(SimConst.FACTION_BANK, SimConst.REDUCE_FLAW_BANK_S_DELTA)
			if state.quarter_index == 1:
				state.flags["Q1_IND_REDUCED_WITH_EVIDENCE"] = true
			else:
				state.flags["Q%d_REDUCED_%s" % [state.quarter_index, doc_id]] = true
		elif (not has_flaw) and reduced_b > 0.0:
			if doc_id == "RFM-1938-BER-002":
				state.flags["Q1_BER_OVER_REDUCED"] = true
				state.flags["flag_q1_hospital_cut"] = true
			if faction_id == SimConst.FACTION_MILITARY and doc_id != "RFM-1939-RAL-006" and doc_id != "RFM-1939-WAR-015" and doc_id != "RFM-1939-WAR-029":
				state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.WAR_CLEAN_CUT_W_DELTA)
	elif stamp_type == SimConst.STAMP_REJECT:
		allocated_b = 0.0
		if doc_id == "RFM-1938-IND-004":
			state.flags["flag_q1_lindner_cut_or_rejected"] = true
		elif doc_id == "RFM-1938-BER-002":
			state.flags["flag_q1_hospital_cut"] = true
		elif doc_id == "RFM-1938-IND-019":
			state.flags["flag_q3_ind_westwall_cut"] = true
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, 0.5)
		elif doc_id == "RFM-1938-BER-014":
			state.flags["flag_q3_coal_cut"] = true
		elif doc_id == "RFM-1938-BER-023":
			state.flags["flag_q4_winkler_rejected"] = true
		elif doc_id == "RFM-1939-IND-003":
			state.flags["flag_q5_ind_rubber_reduced"] = true
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.Q5_IND_RUBBER_CUT_IND_W_DELTA)
		elif doc_id == "RFM-1939-RAL-006":
			state.flags["flag_q5_ral_east_cut"] = true
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.Q5_RAL_EAST_CUT_WAR_W_DELTA)
		elif doc_id == "RFM-1939-BER-017":
			state.flags["flag_q6_wolf_dest_rejected"] = true
			state.add_faction_hostility(SimConst.FACTION_SECURITY, SimConst.Q6_WOLF_DEST_REJECT_W_DELTA)
		elif doc_id == "RFM-1939-WAR-015":
			state.flags["flag_q6_war_reserve_cut"] = true
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.Q6_WAR_RESERVE_CUT_W_DELTA)
		elif doc_id == "RFM-1939-IND-022":
			state.flags["flag_q6_ind_subsidy_reduced"] = true
			state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.Q6_IND_SUBSIDY_CUT_IND_W_DELTA)
		elif doc_id == "RFM-1939-WAR-029":
			state.flags["flag_q7_war_rejected"] = true
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.Q7_WAR_REJECT_W_DELTA)
		elif doc_id == "RFM-1939-IND-031":
			if bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false)):
				state.flags["FLAG_Q7_GEORG_SAVED_BY_CUT"] = true
				state.flags["FLAG_Q10_GEORG_COPPER_ARC"] = true
				state.add_faction_hostility(SimConst.FACTION_INDUSTRY, SimConst.Q7_IND_CUT_W_DELTA)
		if faction_id == SimConst.FACTION_SECURITY and doc_id != "RFM-1939-BER-017":
			state.add_faction_hostility(SimConst.FACTION_SECURITY, SimConst.SS_OVERDUE_REJECT_W_DELTA)
		elif (not has_flaw) and faction_id == SimConst.FACTION_MILITARY and doc_id != "RFM-1939-RAL-006" and doc_id != "RFM-1939-WAR-015" and doc_id != "RFM-1939-WAR-029":
			state.add_faction_hostility(SimConst.FACTION_MILITARY, SimConst.WAR_CLEAN_CUT_W_DELTA)
	elif stamp_type == SimConst.STAMP_PROSECUTE:
		allocated_b = 0.0
		var fb: Dictionary = quarter_data.get("prosecute_feedback", {})
		var ref_ids: Array = doc_state.get("evidence_ref_ids", [])
		var item_shortcut_cfg: Dictionary = audit_cfg.get("item_shortcut", {})
		var shortcut_id: String = str(item_shortcut_cfg.get("item_id", ""))
		var has_kickback_evidence: bool = ref_ids.has(cfg_copy_id) or ((not shortcut_id.is_empty()) and ref_ids.has(shortcut_id))
		var baseline_checked: bool = bool(doc_state.get("baseline_checked", false))
		if bool(doc.get("has_seal_exemption", false)):
			state.flags["flag_q6_wolf_dest_prosecute_blocked"] = true
			prosecute_outcome = "SEAL_EXEMPTION_BLOCKED"
			prosecute_note = str(fb.get("seal_exemption_doc_note", ""))
		elif has_flaw and evidence_found:
			var host_faction: String = str(audit_cfg.get("hostility_faction_id", SimConst.FACTION_INDUSTRY))
			if not host_faction.is_empty():
				state.add_faction_hostility(host_faction, SimConst.PROVEN_PROSECUTE_FACTION_W_DELTA)
			state.add_faction_shelter(SimConst.FACTION_BANK, SimConst.PROVEN_PROSECUTE_AUDITOR_S_DELTA)
			if doc_id == "RFM-1938-IND-004":
				state.flags["flag_q1_lindner_cut_or_rejected"] = true
				state.flags["flag_q1_ind_prosecuted"] = true
			elif doc_id == "RFM-1938-RAL-011":
				state.flags["flag_q2_ral_prosecuted"] = true
			elif doc_id == "RFM-1938-RAL-018":
				state.flags["flag_q3_ral_prosecuted"] = true
			elif doc_id == "RFM-1938-BER-023":
				state.flags["flag_q4_ber_prosecuted"] = true
			state.flags["PROSECUTED_" + doc_id] = true
			if doc_id == "RFM-1938-BER-023":
				state.flags["flag_q4_winkler_prosecuted"] = true
				state.add_character_trust(SimConst.TRUST_CHAR_DIETRICH, 1)
				state.add_faction_shelter(SimConst.FACTION_BANK, 0.1)
				prosecute_outcome = "KICKBACK_EXPOSED"
				prosecute_note = str(fb.get("kickback_doc_note", ""))
			elif doc_id == cfg_target_id and has_kickback_evidence:
				var kick_flag: String = str(audit_cfg.get("kickback_flag_id", "flag_ind_kickback_exposed"))
				var trust_d: int = int(audit_cfg.get("kickback_trust_delta", SimConst.TRUST_DELTA_KICKBACK_EXPOSED))
				var aud_s_d: float = float(audit_cfg.get("kickback_auditor_s_delta", SimConst.KICKBACK_EXPOSED_AUDITOR_S_DELTA))
				var host_w_d: float = float(audit_cfg.get("kickback_hostility_w_delta", SimConst.KICKBACK_EXPOSED_IND_W_DELTA))
				state.flags[kick_flag] = true
				state.add_character_trust(SimConst.TRUST_CHAR_DIETRICH, trust_d)
				state.add_faction_shelter(SimConst.FACTION_BANK, aud_s_d)
				if (not host_faction.is_empty()) and host_w_d > 0.0:
					state.add_faction_hostility(host_faction, host_w_d)
				prosecute_outcome = "KICKBACK_EXPOSED"
				prosecute_note = str(fb.get("kickback_doc_note", ""))
			else:
				state.flags["PROSECUTED_BASELINE_" + doc_id] = true
				prosecute_outcome = "BASELINE_DISPUTE"
				prosecute_note = str(fb.get("baseline_doc_note", ""))
		elif doc_id == cfg_target_id and baseline_checked and (not cfg_base_proven) and doc_id != "RFM-1939-IND-031":
			allocated_b = requested_b
			state.flags["PROSECUTED_BASELINE_" + doc_id] = true
			prosecute_outcome = "BASELINE_NO_OVERCHARGE"
			prosecute_note = str(fb.get("baseline_doc_note", ""))
		else:
			var is_q7_doc: bool = (doc_id == "RFM-1939-WAR-029" or doc_id == "RFM-1939-IND-031")
			state.adjust_audit_cracks(SimConst.Q7_AUDIT_CRACK_DELTA if is_q7_doc else SimConst.UNPROVEN_PROSECUTE_AUDIT_PENALTY)
			state.mark_ledger_falsified()
			if SimConst.ALL_FACTIONS.has(faction_id):
				state.add_faction_hostility(faction_id, SimConst.UNPROVEN_FACTION_W_DELTA)
			state.flags["UNPROVEN_PROSECUTE_" + doc_id] = true
			state.flags["UNPROVEN_PROSECUTE_ANY"] = true
			state.flags["flag_unproven_prosecute_ever"] = true
			if doc_id == "RFM-1938-IND-004":
				state.flags["flag_q1_lindner_cut_or_rejected"] = true
			prosecute_outcome = "UNPROVEN"
			prosecute_note = str(fb.get("unproven_doc_note", ""))
	elif stamp_type == SimConst.STAMP_GREY_PEN:
		var default_grey_alloc: float = 0.0 if doc_id == "RFM-1939-BER-017" else requested_b
		if doc_id == "RFM-1939-WAR-029":
			default_grey_alloc = SimConst.Q7_WAR_GREY_PEN_ALLOC_B
		elif doc_id == "RFM-1939-IND-031":
			default_grey_alloc = SimConst.Q7_IND_GREY_PEN_ALLOC_B
		var grey_alloc: float = float(payload.get("allocated_b", default_grey_alloc))
		if grey_alloc < 0.0 or grey_alloc > requested_b:
			return {"ok": false, "error": "invalid_allocated_amount", "time_spent_min": 0}
		allocated_b = grey_alloc
		var is_q7_grey: bool = (doc_id == "RFM-1939-WAR-029" or doc_id == "RFM-1939-IND-031")
		state.adjust_audit_cracks(SimConst.Q7_AUDIT_CRACK_DELTA if is_q7_grey else SimConst.GREY_PEN_AUDIT_PENALTY)
		state.mark_ledger_falsified()
		state.flags["GREY_PEN_USED_" + doc_id] = true
		if doc_id == "RFM-1938-BER-023":
			state.flags["flag_q4_winkler_protected"] = true
			state.flags["flag_q4_winkler_grey_pen"] = true
		elif doc_id == "RFM-1939-BER-017":
			state.flags["flag_q6_wolf_dest_grey_pen"] = true
		elif doc_id == "RFM-1939-WAR-029":
			state.flags["flag_q7_war_grey_pen"] = true
		elif doc_id == "RFM-1939-IND-031" and bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false)):
			state.flags["FLAG_Q7_GEORG_SAVED_BY_GREY_PEN"] = true
			state.flags["FLAG_Q10_GEORG_COPPER_ARC"] = true

	if stamp_type == SimConst.STAMP_PROSECUTE and prosecute_outcome == "KICKBACK_EXPOSED":
		forfeiture_b = SimConst.PROSECUTE_FORFEITURE_BONUS_B
		state.quarter_forfeiture_b += forfeiture_b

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
	var incoming_call_triggered: bool = _try_trigger_incoming_call("after_stamp_" + doc_id)
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"doc_id": doc_id,
		"stamp_type": stamp_type,
		"allocated_b": allocated_b,
		"reduced_b": reduced_b,
		"forfeiture_b": forfeiture_b,
		"prosecute_outcome": prosecute_outcome,
		"prosecute_note": prosecute_note,
		"incoming_call_triggered": incoming_call_triggered,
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
			if doc_id == "RFM-1939-BER-017":
				state.flags["flag_q6_wolf_dest_rejected"] = true
		else:
			doc_state["stamp_type"] = SimConst.STAMP_REJECT
			doc_state["allocated_b"] = 0.0
		doc_state["status"] = "STAMPED"
		doc_state["via_1800_default"] = true
		state.document_states[doc_id] = doc_state
		state.on_1800_default_log.append(entry)
		processed.append(entry)
	return processed


func check_q6_dietrich_walkthrough() -> Dictionary:
	var triggered: bool = false
	if state.quarter_index == 6 and not bool(state.flags.get("flag_q6_dietrich_walkthrough_checked", false)):
		state.flags["flag_q6_dietrich_walkthrough_checked"] = true
		if state.desk_gifts.has("LINDNER_CIGAR_BOX"):
			var gift_info: Dictionary = state.desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary
			if str(gift_info.get("status", "")) == "ON_DESK":
				state.flags["flag_q6_dietrich_saw_cigar_box"] = true
				state.desk_exposure += SimConst.Q6_DIETRICH_WALKTHROUGH_DESK_EXPOSURE_DELTA
				EconomyScript.recompute_state_metrics(state)
				triggered = true
	return {
		"triggered": triggered,
		"desk_exposure": state.desk_exposure,
		"saw_cigar_box": bool(state.flags.get("flag_q6_dietrich_saw_cigar_box", false)),
	}


func stop_at_1800() -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase"}
	state.clock_minutes = max(state.clock_minutes, SimConst.WORKDAY_END_MIN)
	var walkthrough: Dictionary = check_q6_dietrich_walkthrough()
	var defaults_applied: Array = _process_on_1800_defaults()
	state.phase = SimConst.PHASE_LEDGER_SETTLEMENT
	EconomyScript.recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"night_locked_by_overtime": state.night_locked_by_overtime,
		"defaults_applied": defaults_applied,
		"dietrich_walkthrough": walkthrough,
		"cash_rm": state.cash_rm,
	}


func continue_overtime() -> Dictionary:
	if state.phase != SimConst.PHASE_DESK_REVIEW:
		return {"ok": false, "error": "invalid_phase"}
	if not state.overtime_used:
		state.overtime_used = true
		state.night_locked_by_overtime = true
		state.family_estrangement += SimConst.OVERTIME_ESTRANGEMENT_DELTA
		_sync_q7_cumulative_flags()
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


func get_night_branch_key_for_choice(choice_id: String) -> String:
	if choice_id == "TAVERN_SCHMIDT" or choice_id == "TAVERN_SCHMIDT_Q3":
		if bool(state.ever_falsified_ledger) or float(state.audit_cracks) > 0.0:
			return "if_falsified"
		return "if_clean"
	if choice_id == "HOSPITAL_LEHMANN":
		if bool(state.flags.get("flag_q1_hospital_cut", false)):
			return "if_q1_hospital_cut"
		return "if_q1_hospital_approved"
	if choice_id == "BEERHALL_MARTIN":
		if int(state.hidden_deputy_strain) > 0:
			return "if_strained"
		return "if_unstrained"
	if choice_id == "HOME_WINTER_COAL":
		if bool(state.flags.get("flag_q3_coal_cut", false)):
			return "if_q3_coal_cut"
		return "if_q3_coal_approved"
	if choice_id == "HARTENSTEIN_RESIDENCE":
		if state.off_balance_debt <= SimConst.Q5_OFF_BALANCE_ENDORSEMENT_CAP_B:
			return "if_off_balance_controlled"
		return "if_off_balance_exceeded"
	if choice_id == "HOME_GEORG_PLEA":
		if bool(state.flags.get("TRIG_ACT1_LINDNER_FAVOR", false)):
			return "if_lindner_favor_active"
		return "if_no_lindner_favor"
	if choice_id == "HOSPITAL_NIGHT_LEHMANN":
		if bool(state.flags.get("flag_q4_winkler_prosecuted", false)):
			return "if_hospital_strained_winkler_fired"
		if bool(state.flags.get("flag_q3_coal_cut", false)) or bool(state.flags.get("flag_q4_winkler_rejected", false)):
			return "if_hospital_strained"
		return "if_hospital_stable"
	if choice_id == "PRUSSIAN_CLUB_LINDNER":
		var ind_ds: Dictionary = state.document_states.get("RFM-1939-IND-022", {})
		var ind_stamp: String = str(ind_ds.get("stamp_type", ""))
		var q6_ind_hit: bool = (
			ind_stamp == SimConst.STAMP_REDUCE
			or ind_stamp == SimConst.STAMP_REJECT
			or ind_stamp == SimConst.STAMP_PROSECUTE
			or bool(state.flags.get("flag_q6_ind_subsidy_reduced", false))
			or bool(state.flags.get("flag_q6_ind_subsidy_prosecuted", false))
		)
		var q5_ind_hit: bool = (
			bool(state.flags.get("flag_q5_ind_rubber_reduced", false))
			or bool(state.flags.get("flag_q5_ind_rubber_prosecuted", false))
		)
		if q6_ind_hit and state.dynamic_archive_docs.has("RFM-1939-IND-022-A"):
			return "if_ind_cut_with_audit"
		if q6_ind_hit or q5_ind_hit:
			return "if_ind_cut_no_audit"
		if bool(state.flags.get("flag_q5_georg_declined", false)):
			return "if_ind_approved_georg_closed"
		return "if_ind_approved_georg_active"
	if choice_id == "BECKER_CAFE_ERICH_FAREWELL":
		return "default"
	if choice_id == "HOME_KLARA_PANTRY":
		_sync_q7_cumulative_flags()
		if bool(state.flags.get("flag_q7_georg_annexed_today", false)):
			return "if_georg_annexed_today"
		if bool(state.flags.get("FLAG_ACT1_OVERTIME_COLD_KLARA", false)):
			return "if_estranged_cold"
		return "default"
	return get_night_daytime_branch_key()


func get_available_night_choices() -> Array:
	var out: Array = []
	for entry in quarter_data.get("berlin_night_choices", []):
		if not (entry is Dictionary):
			continue
		var cid: String = str((entry as Dictionary).get("choice_id", ""))
		var req_absent_flag: String = str((entry as Dictionary).get("require_flag_false", ""))
		if not req_absent_flag.is_empty() and bool(state.flags.get(req_absent_flag, false)):
			continue
		if cid == "TAVERN_SCHMIDT_Q3" and bool(state.flags.get("flag_has_price_index_1936", false)):
			continue
		out.append((entry as Dictionary).duplicate(true))
	return out


func is_night_option_available(opt: Dictionary) -> bool:
	var req_gift: String = str(opt.get("require_desk_gift", ""))
	if not req_gift.is_empty() and not state.desk_gifts.has(req_gift):
		return false
	var req_flag: String = str(opt.get("require_flag", ""))
	if not req_flag.is_empty() and not bool(state.flags.get(req_flag, false)):
		return false
	var forbid_flag: String = str(opt.get("forbid_flag", ""))
	if not forbid_flag.is_empty() and bool(state.flags.get(forbid_flag, false)):
		return false
	var georg_deal_pending: bool = (
		bool(state.flags.get("flag_q5_georg_promised_help", false))
		and (not bool(state.flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false)))
		and (not bool(state.flags.get("flag_q5_georg_declined", false)))
	)
	if bool(opt.get("require_georg_deal_pending", false)) and not georg_deal_pending:
		return false
	if bool(opt.get("forbid_georg_deal_pending", false)) and georg_deal_pending:
		return false
	return true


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
	if not is_night_option_available(matched_option):
		return {"ok": false, "error": "night_option_unavailable"}

	var branch_key: String = get_night_branch_key_for_choice(choice_id)
	state.night_choice_id = choice_id
	state.flags["Q%d_NIGHT_%s" % [state.quarter_index, choice_id]] = true
	for flag_name in matched_option.get("flags", []):
		state.flags[str(flag_name)] = true
	var trust_deltas: Dictionary = matched_option.get("trust_deltas", {})
	for char_key in trust_deltas.keys():
		state.add_character_trust(str(char_key), int(trust_deltas[char_key]))
	var faction_w_deltas: Dictionary = matched_option.get("faction_w_deltas", {})
	for fw_key in faction_w_deltas.keys():
		state.add_faction_hostility(str(fw_key), float(faction_w_deltas[fw_key]))
	if matched_option.has("family_cash_delta"):
		state.family_cash = max(0.0, state.family_cash + float(matched_option.get("family_cash_delta", 0.0)))
	var use_voucher_gift: String = str(matched_option.get("mark_gift_voucher_used", ""))
	if not use_voucher_gift.is_empty() and state.desk_gifts.has(use_voucher_gift):
		var g_copy: Dictionary = (state.desk_gifts[use_voucher_gift] as Dictionary).duplicate(true)
		g_copy["voucher_used"] = true
		state.desk_gifts[use_voucher_gift] = g_copy
	if branch_key == "if_clean":
		for c_flag in matched_option.get("flags_if_clean", []):
			state.flags[str(c_flag)] = true
		var c_trust: Dictionary = matched_option.get("trust_deltas_if_clean", {})
		for ck in c_trust.keys():
			state.add_character_trust(str(ck), int(c_trust[ck]))
		for c_item in matched_option.get("drawer_items_if_clean", []):
			unlock_drawer_item(str(c_item))
	elif branch_key == "if_unstrained":
		var u_trust: Dictionary = matched_option.get("trust_deltas_if_unstrained", {})
		for uk in u_trust.keys():
			state.add_character_trust(str(uk), int(u_trust[uk]))
	if choice_id == "HARTENSTEIN_RESIDENCE" and branch_key == "if_off_balance_controlled":
		unlock_drawer_item("ITEM_HARTENSTEIN_MEMO_DRAFT")
		state.flags["flag_has_hartenstein_endorsement"] = true
	if choice_id == "BECKER_CAFE_ERICH_FAREWELL":
		unlock_drawer_item("ITEM_ERICH_LIGHTER_1930")

	var resolved_memo: String = str(matched_option.get("memo", ""))
	var memo_by_branch: Dictionary = matched_option.get("memo_by_branch", {})
	if memo_by_branch.has(branch_key):
		resolved_memo = str(memo_by_branch[branch_key])
	var resolved_replies: Array = (matched_option.get("replies", []) as Array).duplicate(true)
	var replies_by_branch: Dictionary = matched_option.get("replies_by_branch", {})
	if replies_by_branch.has(branch_key):
		resolved_replies = (replies_by_branch[branch_key] as Array).duplicate(true)
	elif (branch_key == "if_georg_annexed_today" or branch_key == "if_estranged_cold") and matched_option.has("replies_cold"):
		resolved_replies = (matched_option["replies_cold"] as Array).duplicate(true)

	state.night_memo_text = resolved_memo
	state.phase = SimConst.PHASE_QUARTER_COMPLETE
	return {
		"ok": true,
		"error": "",
		"phase": state.phase,
		"choice_id": choice_id,
		"option_id": option_id,
		"branch_key": branch_key,
		"memo": state.night_memo_text,
		"resolved_replies": resolved_replies,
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


func get_desk_treasury_snapshot(preview_doc_id: String = "", preview_stamp_type: String = "") -> Dictionary:
	var carryover_b: float = state.quarter_start_cash_b
	var regular_inflow_b: float = state.quarter_tax_b + state.quarter_bond_b
	var reserve_cash_b: float = state.quarter_reserve_cash_b
	var special_levy_b: float = state.quarter_special_levy_b
	var forfeiture_b: float = state.quarter_forfeiture_b
	var reversal_b: float = state.quarter_reversal_b
	var inflow_b: float = carryover_b + regular_inflow_b + reserve_cash_b + special_levy_b + forfeiture_b - reversal_b
	var allocated_b: float = state.get_total_allocated_b()
	var balance_b: float = inflow_b - allocated_b
	var has_preview: bool = false
	var preview_add_b: float = 0.0
	var preview_forfeiture_b: float = 0.0
	var preview_balance_b: float = balance_b
	if (not preview_doc_id.is_empty()) and (not preview_stamp_type.is_empty()) and _doc_index.has(preview_doc_id) and state.document_states.has(preview_doc_id):
		var doc_state: Dictionary = state.document_states[preview_doc_id]
		if str(doc_state.get("status", "PENDING")) != "STAMPED":
			var doc: Dictionary = _doc_index[preview_doc_id]
			var requested_b: float = float(doc.get("requested_amount_b", 0.0))
			if preview_stamp_type == SimConst.STAMP_APPROVE:
				preview_add_b = requested_b
				has_preview = true
			elif preview_stamp_type == SimConst.STAMP_GREY_PEN:
				if preview_doc_id == "RFM-1939-BER-017":
					preview_add_b = 0.0
				elif preview_doc_id == "RFM-1939-WAR-029":
					preview_add_b = SimConst.Q7_WAR_GREY_PEN_ALLOC_B
				elif preview_doc_id == "RFM-1939-IND-031":
					preview_add_b = SimConst.Q7_IND_GREY_PEN_ALLOC_B
				else:
					preview_add_b = requested_b
				has_preview = true
			elif preview_stamp_type == SimConst.STAMP_REDUCE:
				if bool(doc_state.get("evidence_found", false)) or preview_doc_id == "RFM-1939-WAR-029" or preview_doc_id == "RFM-1939-IND-031":
					preview_add_b = float(doc.get("reduced_amount_b", requested_b))
				elif preview_doc_id == "RFM-1938-BER-023" or preview_doc_id == "RFM-1939-BER-017":
					preview_add_b = 0.0
				else:
					preview_add_b = requested_b
				has_preview = true
			elif preview_stamp_type == SimConst.STAMP_REJECT:
				preview_add_b = 0.0
				has_preview = true
			elif preview_stamp_type == SimConst.STAMP_PROSECUTE:
				preview_add_b = 0.0
				has_preview = true
				var audit_cfg: Dictionary = get_deputy_audit_config()
				var cfg_target_id: String = str(audit_cfg.get("target_doc_id", "RFM-1938-IND-004"))
				var cfg_copy_id: String = str(audit_cfg.get("copy_doc_id", SimConst.DEPUTY_AUDIT_COPY_DOC_ID))
				var item_shortcut_cfg: Dictionary = audit_cfg.get("item_shortcut", {})
				var shortcut_id: String = str(item_shortcut_cfg.get("item_id", ""))
				var ref_ids: Array = doc_state.get("evidence_ref_ids", [])
				var has_kickback_evidence: bool = ref_ids.has(cfg_copy_id) or ((not shortcut_id.is_empty()) and ref_ids.has(shortcut_id))
				var has_flaw: bool = bool(doc.get("has_flaw", false))
				var evidence_found: bool = bool(doc_state.get("evidence_found", false))
				if (not bool(doc.get("has_seal_exemption", false))) and has_flaw and evidence_found:
					if preview_doc_id == "RFM-1938-BER-023" or (preview_doc_id == cfg_target_id and has_kickback_evidence):
						preview_forfeiture_b = SimConst.PROSECUTE_FORFEITURE_BONUS_B
			if has_preview:
				preview_balance_b = balance_b - preview_add_b + preview_forfeiture_b
	return {
		"carryover_b": carryover_b,
		"regular_inflow_b": regular_inflow_b,
		"reserve_cash_b": reserve_cash_b,
		"special_levy_b": special_levy_b,
		"forfeiture_b": forfeiture_b,
		"reversal_b": reversal_b,
		"inflow_b": inflow_b,
		"allocated_b": allocated_b,
		"balance_b": balance_b,
		"has_preview": has_preview,
		"preview_stamp_type": preview_stamp_type if has_preview else "",
		"preview_add_b": preview_add_b,
		"preview_forfeiture_b": preview_forfeiture_b,
		"preview_balance_b": preview_balance_b,
	}
