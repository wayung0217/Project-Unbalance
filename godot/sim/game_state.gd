class_name GameState
extends RefCounted

const SimConst = preload("res://data/sim_constants.gd")

var quarter_index: int = SimConst.FIRST_QUARTER_INDEX
var act_index: int = SimConst.MIN_ACT_INDEX
var phase: String = SimConst.PHASE_MORNING_PAPER
var season_key: String = SimConst.SEASON_EARLY_SPRING
var clock_minutes: int = 0

var cash_rm: float = SimConst.Q1_START_CASH_B
var quarter_start_cash_b: float = SimConst.Q1_START_CASH_B
var quarter_tax_b: float = SimConst.Q1_BASE_TAX_B
var quarter_bond_b: float = SimConst.Q1_BASE_VOLUNTARY_BOND_B
var quarter_special_levy_b: float = 0.0
var quarter_special_levy_label: String = ""
var quarter_forfeiture_b: float = 0.0
var quarter_reserve_cash_b: float = 0.0
var next_quarter_ind_tax_bonus_b: float = 0.0
var quarter_reversal_b: float = 0.0
var quarter_issued_debt_b: float = 0.0
var quarter_deferred_b: float = 0.0
var quarter_requisitioned_tons: float = 0.0
var quarter_requisition_cash_b: float = 0.0

var heavy_ind_cap: float = SimConst.Q1_HEAVY_IND_CAP
var heavy_ind_alloc: float = 0.0
var civil_goods: float = SimConst.Q1_CIVIL_GOODS_POOL
var civil_alloc: float = 0.0
var civil_need_base: float = SimConst.Q1_CIVIL_NEED_BASE
var off_balance_debt: float = SimConst.STARTING_OFF_BALANCE_DEBT_B

var audit_cracks: float = 0.0
var ever_falsified_ledger: bool = false
var hidden_blood_ledger_count: int = 0
var hidden_deputy_liability: int = 0
var hidden_deputy_strain: int = 0
var desk_exposure: float = 0.0
var risk_score: float = 0.0
var war_pressure: float = 0.0

var deferred_reversals: Array = []
var pending_heavy_ind_investments: Array = []
var faction_w: Dictionary = {}
var faction_s: Dictionary = {}
var character_trust: Dictionary = {}

var family_cash: float = SimConst.Q1_FAMILY_CASH_START_RM
var family_estrangement: int = 0
var family_size_coeff: float = SimConst.DEFAULT_FAMILY_SIZE_COEFF

var has_deputy_index_tabs: bool = true
var prologue_seen: bool = false
var onboarding_briefing_done: bool = false
var tutorial_completed: bool = false
var desk_gifts: Dictionary = {}
var overtime_used: bool = false
var night_locked_by_overtime: bool = false
var night_choice_id: String = ""
var night_memo_text: String = ""

var last_inflation_index: float = SimConst.INFLATION_BASE
var last_ration_rate: float = SimConst.RATION_MAX
var last_family_expense_rm: float = 0.0

var budget_alloc_ratios: Dictionary = {}
var document_states: Dictionary = {}
var phone_call_log: Dictionary = {}
var phone_memos: Array = []
var pulled_archive_docs: Array = []
var drawer_items: Array = []
var dynamic_archive_docs: Dictionary = {}
var on_1800_default_log: Array = []
var flags: Dictionary = {}
var archive_docs: Array = []
var archived_past_documents: Array = []


func _init() -> void:
	for faction_id in SimConst.ALL_FACTIONS:
		faction_w[faction_id] = 0.0
		faction_s[faction_id] = 0.0
	character_trust = {}
	for char_key in SimConst.ALL_TRUST_CHARS:
		character_trust[char_key] = 0
	budget_alloc_ratios = SimConst.DEFAULT_BUDGET_ALLOC_RATIOS.duplicate(true)


func mark_ledger_falsified() -> void:
	ever_falsified_ledger = true


func adjust_audit_cracks(delta: float) -> void:
	audit_cracks = max(0.0, audit_cracks + delta)


func add_faction_hostility(faction_id: String, delta: float) -> void:
	if not faction_w.has(faction_id):
		faction_w[faction_id] = 0.0
	faction_w[faction_id] = max(0.0, float(faction_w[faction_id]) + delta)


func add_faction_shelter(faction_id: String, delta: float) -> void:
	if not faction_s.has(faction_id):
		faction_s[faction_id] = 0.0
	faction_s[faction_id] = max(0.0, float(faction_s[faction_id]) + delta)


func add_character_trust(char_key: String, delta: int) -> void:
	character_trust[char_key] = int(character_trust.get(char_key, 0)) + delta


func advance_clock(minutes: int) -> void:
	clock_minutes += max(0, minutes)


func get_total_allocated_b() -> float:
	var total: float = 0.0
	for doc_id in document_states.keys():
		var doc_state: Dictionary = document_states[doc_id]
		total += float(doc_state.get("allocated_b", 0.0))
	return total


func to_dict() -> Dictionary:
	return {
		"quarter_index": quarter_index,
		"act_index": act_index,
		"phase": phase,
		"season_key": season_key,
		"clock_minutes": clock_minutes,
		"cash_rm": cash_rm,
		"quarter_start_cash_b": quarter_start_cash_b,
		"quarter_tax_b": quarter_tax_b,
		"quarter_bond_b": quarter_bond_b,
		"quarter_special_levy_b": quarter_special_levy_b,
		"quarter_special_levy_label": quarter_special_levy_label,
		"quarter_forfeiture_b": quarter_forfeiture_b,
		"quarter_reserve_cash_b": quarter_reserve_cash_b,
		"next_quarter_ind_tax_bonus_b": next_quarter_ind_tax_bonus_b,
		"quarter_reversal_b": quarter_reversal_b,
		"quarter_issued_debt_b": quarter_issued_debt_b,
		"quarter_deferred_b": quarter_deferred_b,
		"quarter_requisitioned_tons": quarter_requisitioned_tons,
		"quarter_requisition_cash_b": quarter_requisition_cash_b,
		"heavy_ind_cap": heavy_ind_cap,
		"heavy_ind_alloc": heavy_ind_alloc,
		"civil_goods": civil_goods,
		"civil_alloc": civil_alloc,
		"civil_need_base": civil_need_base,
		"off_balance_debt": off_balance_debt,
		"audit_cracks": audit_cracks,
		"ever_falsified_ledger": ever_falsified_ledger,
		"hidden_blood_ledger_count": hidden_blood_ledger_count,
		"hidden_deputy_liability": hidden_deputy_liability,
		"hidden_deputy_strain": hidden_deputy_strain,
		"desk_exposure": desk_exposure,
		"risk_score": risk_score,
		"war_pressure": war_pressure,
		"deferred_reversals": deferred_reversals.duplicate(true),
		"pending_heavy_ind_investments": pending_heavy_ind_investments.duplicate(true),
		"faction_w": faction_w.duplicate(true),
		"faction_s": faction_s.duplicate(true),
		"character_trust": character_trust.duplicate(true),
		"family_cash": family_cash,
		"family_estrangement": family_estrangement,
		"family_size_coeff": family_size_coeff,
		"has_deputy_index_tabs": has_deputy_index_tabs,
		"prologue_seen": prologue_seen,
		"onboarding_briefing_done": onboarding_briefing_done,
		"tutorial_completed": tutorial_completed,
		"desk_gifts": desk_gifts.duplicate(true),
		"overtime_used": overtime_used,
		"night_locked_by_overtime": night_locked_by_overtime,
		"night_choice_id": night_choice_id,
		"night_memo_text": night_memo_text,
		"last_inflation_index": last_inflation_index,
		"last_ration_rate": last_ration_rate,
		"last_family_expense_rm": last_family_expense_rm,
		"budget_alloc_ratios": budget_alloc_ratios.duplicate(true),
		"document_states": document_states.duplicate(true),
		"phone_call_log": phone_call_log.duplicate(true),
		"phone_memos": phone_memos.duplicate(true),
		"pulled_archive_docs": pulled_archive_docs.duplicate(true),
		"drawer_items": drawer_items.duplicate(true),
		"dynamic_archive_docs": dynamic_archive_docs.duplicate(true),
		"on_1800_default_log": on_1800_default_log.duplicate(true),
		"flags": flags.duplicate(true),
		"archive_docs": archive_docs.duplicate(true),
		"archived_past_documents": archived_past_documents.duplicate(true),
	}


static func from_dict(data: Dictionary) -> RefCounted:
	var s = new()
	s.quarter_index = int(data.get("quarter_index", SimConst.FIRST_QUARTER_INDEX))
	s.act_index = int(data.get("act_index", SimConst.MIN_ACT_INDEX))
	s.phase = str(data.get("phase", SimConst.PHASE_MORNING_PAPER))
	s.season_key = str(data.get("season_key", SimConst.SEASON_EARLY_SPRING))
	s.clock_minutes = int(data.get("clock_minutes", 0))
	s.cash_rm = float(data.get("cash_rm", SimConst.Q1_START_CASH_B))
	s.quarter_start_cash_b = float(data.get("quarter_start_cash_b", SimConst.Q1_START_CASH_B))
	s.quarter_tax_b = float(data.get("quarter_tax_b", SimConst.Q1_BASE_TAX_B))
	s.quarter_bond_b = float(data.get("quarter_bond_b", SimConst.Q1_BASE_VOLUNTARY_BOND_B))
	s.quarter_special_levy_b = float(data.get("quarter_special_levy_b", 0.0))
	s.quarter_special_levy_label = str(data.get("quarter_special_levy_label", ""))
	s.quarter_forfeiture_b = float(data.get("quarter_forfeiture_b", 0.0))
	s.quarter_reserve_cash_b = float(data.get("quarter_reserve_cash_b", 0.0))
	s.next_quarter_ind_tax_bonus_b = float(data.get("next_quarter_ind_tax_bonus_b", 0.0))
	s.quarter_reversal_b = float(data.get("quarter_reversal_b", 0.0))
	s.quarter_issued_debt_b = float(data.get("quarter_issued_debt_b", 0.0))
	s.quarter_deferred_b = float(data.get("quarter_deferred_b", 0.0))
	s.quarter_requisitioned_tons = float(data.get("quarter_requisitioned_tons", 0.0))
	s.quarter_requisition_cash_b = float(data.get("quarter_requisition_cash_b", 0.0))
	s.heavy_ind_cap = float(data.get("heavy_ind_cap", SimConst.Q1_HEAVY_IND_CAP))
	s.heavy_ind_alloc = float(data.get("heavy_ind_alloc", 0.0))
	s.civil_goods = float(data.get("civil_goods", SimConst.Q1_CIVIL_GOODS_POOL))
	s.civil_alloc = float(data.get("civil_alloc", 0.0))
	s.civil_need_base = float(data.get("civil_need_base", SimConst.Q1_CIVIL_NEED_BASE))
	s.off_balance_debt = float(data.get("off_balance_debt", SimConst.STARTING_OFF_BALANCE_DEBT_B))
	s.audit_cracks = float(data.get("audit_cracks", 0.0))
	s.ever_falsified_ledger = bool(data.get("ever_falsified_ledger", false))
	s.hidden_blood_ledger_count = int(data.get("hidden_blood_ledger_count", 0))
	s.hidden_deputy_liability = int(data.get("hidden_deputy_liability", 0))
	s.hidden_deputy_strain = int(data.get("hidden_deputy_strain", 0))
	s.desk_exposure = float(data.get("desk_exposure", 0.0))
	s.risk_score = float(data.get("risk_score", 0.0))
	s.war_pressure = float(data.get("war_pressure", 0.0))
	s.deferred_reversals = []
	for raw_rev in data.get("deferred_reversals", []):
		var rev: Dictionary = (raw_rev as Dictionary).duplicate(true)
		rev["source_quarter"] = int(rev.get("source_quarter", SimConst.FIRST_QUARTER_INDEX))
		rev["due_quarter"] = int(rev.get("due_quarter", SimConst.FIRST_QUARTER_INDEX))
		rev["original_amount"] = float(rev.get("original_amount", 0.0))
		rev["reversal_amount"] = float(rev.get("reversal_amount", 0.0))
		s.deferred_reversals.append(rev)
	s.pending_heavy_ind_investments = (data.get("pending_heavy_ind_investments", []) as Array).duplicate(true)
	s.faction_w = (data.get("faction_w", {}) as Dictionary).duplicate(true)
	s.faction_s = (data.get("faction_s", {}) as Dictionary).duplicate(true)
	s.character_trust = {}
	var raw_trust: Dictionary = data.get("character_trust", {})
	for char_key in SimConst.ALL_TRUST_CHARS:
		s.character_trust[char_key] = int(raw_trust.get(char_key, 0))
	for extra_key in raw_trust.keys():
		var k_str: String = str(extra_key)
		if not s.character_trust.has(k_str):
			s.character_trust[k_str] = int(raw_trust[extra_key])
	for faction_id in SimConst.ALL_FACTIONS:
		if not s.faction_w.has(faction_id):
			s.faction_w[faction_id] = 0.0
		if not s.faction_s.has(faction_id):
			s.faction_s[faction_id] = 0.0
	s.family_cash = float(data.get("family_cash", SimConst.Q1_FAMILY_CASH_START_RM))
	s.family_estrangement = int(data.get("family_estrangement", 0))
	s.family_size_coeff = float(data.get("family_size_coeff", SimConst.DEFAULT_FAMILY_SIZE_COEFF))
	s.has_deputy_index_tabs = bool(data.get("has_deputy_index_tabs", true))
	var legacy_progressed: bool = (s.phase != SimConst.PHASE_MORNING_PAPER) or (s.clock_minutes > 0) or (s.quarter_index > 1)
	s.prologue_seen = bool(data.get("prologue_seen", legacy_progressed))
	s.onboarding_briefing_done = bool(data.get("onboarding_briefing_done", legacy_progressed))
	s.tutorial_completed = bool(data.get("tutorial_completed", legacy_progressed))
	s.desk_gifts = (data.get("desk_gifts", {}) as Dictionary).duplicate(true)
	s.overtime_used = bool(data.get("overtime_used", false))
	s.night_locked_by_overtime = bool(data.get("night_locked_by_overtime", false))
	s.night_choice_id = str(data.get("night_choice_id", ""))
	s.night_memo_text = str(data.get("night_memo_text", ""))
	s.last_inflation_index = float(data.get("last_inflation_index", SimConst.INFLATION_BASE))
	s.last_ration_rate = float(data.get("last_ration_rate", SimConst.RATION_MAX))
	s.last_family_expense_rm = float(data.get("last_family_expense_rm", 0.0))
	s.budget_alloc_ratios = (data.get("budget_alloc_ratios", SimConst.DEFAULT_BUDGET_ALLOC_RATIOS) as Dictionary).duplicate(true)
	s.document_states = {}
	var raw_docs: Dictionary = data.get("document_states", {})
	for doc_id in raw_docs.keys():
		var ds: Dictionary = (raw_docs[doc_id] as Dictionary).duplicate(true)
		ds["read_count"] = int(ds.get("read_count", 0))
		ds["red_pencil_checks"] = int(ds.get("red_pencil_checks", 0))
		ds["allocated_b"] = float(ds.get("allocated_b", 0.0))
		ds["reduced_b"] = float(ds.get("reduced_b", 0.0))
		s.document_states[str(doc_id)] = ds
	s.phone_call_log = {}
	var raw_calls: Dictionary = data.get("phone_call_log", {})
	for call_key in raw_calls.keys():
		var call_entry: Dictionary = (raw_calls[call_key] as Dictionary).duplicate(true)
		call_entry["clock_minutes"] = int(call_entry.get("clock_minutes", 0))
		s.phone_call_log[str(call_key)] = call_entry
	s.phone_memos = (data.get("phone_memos", []) as Array).duplicate(true)
	s.pulled_archive_docs = (data.get("pulled_archive_docs", []) as Array).duplicate(true)
	s.drawer_items = (data.get("drawer_items", []) as Array).duplicate(true)
	s.dynamic_archive_docs = (data.get("dynamic_archive_docs", {}) as Dictionary).duplicate(true)
	s.on_1800_default_log = []
	for raw_def in data.get("on_1800_default_log", []):
		var def_entry: Dictionary = (raw_def as Dictionary).duplicate(true)
		def_entry["quarter_index"] = int(def_entry.get("quarter_index", SimConst.FIRST_QUARTER_INDEX))
		def_entry["allocated_b"] = float(def_entry.get("allocated_b", 0.0))
		s.on_1800_default_log.append(def_entry)
	s.flags = (data.get("flags", {}) as Dictionary).duplicate(true)
	s.archive_docs = (data.get("archive_docs", []) as Array).duplicate(true)
	s.archived_past_documents = (data.get("archived_past_documents", []) as Array).duplicate(true)
	return s
