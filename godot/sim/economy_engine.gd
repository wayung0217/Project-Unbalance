class_name EconomyEngine
extends RefCounted

const SimConst = preload("res://data/sim_constants.gd")
const StateScript = preload("res://sim/game_state.gd")


static func get_season_coeff(season_key: String) -> float:
	match season_key:
		SimConst.SEASON_EARLY_SPRING:
			return SimConst.SEASON_COEFF_EARLY_SPRING
		SimConst.SEASON_WINTER:
			return SimConst.SEASON_COEFF_WINTER
		SimConst.SEASON_AUTUMN:
			return SimConst.SEASON_COEFF_AUTUMN
		_:
			return SimConst.SEASON_COEFF_SPRING_SUMMER


static func calc_inflation_multiplier(off_balance_debt_b: float) -> float:
	var delta_d: float = max(0.0, off_balance_debt_b - SimConst.STARTING_OFF_BALANCE_DEBT_B)
	return (
		SimConst.INFLATION_BASE
		+ SimConst.INFLATION_LINEAR_COEFF * delta_d
		+ SimConst.INFLATION_QUAD_COEFF * delta_d * delta_d
	)


static func calc_ration_rate(civil_alloc: float, civil_need_base: float, season_key: String) -> float:
	var denom: float = civil_need_base * get_season_coeff(season_key)
	if denom <= 0.0:
		return SimConst.RATION_MAX
	return clamp(civil_alloc / denom, SimConst.RATION_MIN, SimConst.RATION_MAX)


static func calc_scarcity_premium(ration_rate: float) -> float:
	return 1.0 + SimConst.BLACK_MARKET_SCARCITY_COEFF * (1.0 - ration_rate)


static func calc_family_expense_rm(
	family_size_coeff: float,
	season_key: String,
	ration_rate: float,
	inflation_mult: float
) -> float:
	var sigma: float = get_season_coeff(season_key)
	var phi: float = calc_scarcity_premium(ration_rate)
	var official_cost: float = ration_rate * SimConst.FAM_BASE_BASKET_RM
	var black_market_cost: float = (1.0 - ration_rate) * SimConst.FAM_BASE_BASKET_RM * inflation_mult * phi
	return family_size_coeff * sigma * (official_cost + black_market_cost)


static func calc_requisition_cash_b(civil_tons: float) -> float:
	return (civil_tons / SimConst.REQUISITION_CIVIL_TONS_PER_UNIT) * SimConst.REQUISITION_CASH_B_PER_UNIT


static func calc_deferred_audit_delta(deferred_amount_b: float) -> float:
	return SimConst.DEFERRED_AUDIT_COEFF * deferred_amount_b


static func calc_deferred_reversal_amount(deferred_amount_b: float) -> float:
	return SimConst.DEFERRED_REVERSAL_MULT * deferred_amount_b


static func calc_cash_end_b(
	c_start_b: float,
	tax_b: float,
	bond_b: float,
	total_alloc_b: float,
	reversal_b: float,
	issued_debt_b: float,
	deferred_amount_b: float,
	requisition_cash_b: float,
	special_levy_b: float = 0.0,
	forfeiture_b: float = 0.0,
	reserve_cash_b: float = 0.0
) -> float:
	var result: float = c_start_b + tax_b + bond_b + reserve_cash_b + special_levy_b + forfeiture_b + issued_debt_b + deferred_amount_b + requisition_cash_b - total_alloc_b - reversal_b
	return 0.0 if abs(result) < 0.0000001 else result


static func calc_risk_score(
	audit_cracks: float,
	faction_w: Dictionary,
	faction_s: Dictionary,
	desk_exposure: float
) -> float:
	if audit_cracks <= 0.0 and desk_exposure <= 0.0:
		return SimConst.MIN_RISK_SCORE
	var sum_w: float = 0.0
	for key in faction_w.keys():
		sum_w += float(faction_w[key])
	var sum_s: float = 0.0
	for key in faction_s.keys():
		sum_s += float(faction_s[key])
	var audit_term: float = max(SimConst.MIN_RISK_SCORE, audit_cracks * (SimConst.RISK_BASE_MULT + sum_w - sum_s))
	return audit_term + max(SimConst.MIN_RISK_SCORE, desk_exposure)


static func sum_due_reversals(deferred_reversals: Array, quarter_index: int) -> float:
	var total: float = 0.0
	for entry in deferred_reversals:
		if int(entry.get("due_quarter", -1)) == quarter_index:
			total += float(entry.get("reversal_amount", 0.0))
	return total


static func recompute_state_metrics(state: StateScript) -> void:
	state.quarter_reversal_b = sum_due_reversals(state.deferred_reversals, state.quarter_index)
	state.quarter_requisition_cash_b = calc_requisition_cash_b(state.quarter_requisitioned_tons)
	state.cash_rm = calc_cash_end_b(
		state.quarter_start_cash_b,
		state.quarter_tax_b,
		state.quarter_bond_b,
		state.get_total_allocated_b(),
		state.quarter_reversal_b,
		state.quarter_issued_debt_b,
		state.quarter_deferred_b,
		state.quarter_requisition_cash_b,
		state.quarter_special_levy_b,
		state.quarter_forfeiture_b,
		state.quarter_reserve_cash_b
	)
	state.last_inflation_index = calc_inflation_multiplier(state.off_balance_debt)
	state.last_ration_rate = calc_ration_rate(state.civil_alloc, state.civil_need_base, state.season_key)
	state.last_family_expense_rm = calc_family_expense_rm(
		state.family_size_coeff,
		state.season_key,
		state.last_ration_rate,
		state.last_inflation_index
	)
	state.risk_score = calc_risk_score(
		state.audit_cracks,
		state.faction_w,
		state.faction_s,
		state.desk_exposure
	)


static func apply_settlement_poison(
	state: StateScript,
	issue_debt_b: float,
	defer_amount_b: float,
	req_civil_tons: float
) -> Dictionary:
	if issue_debt_b < 0.0 or defer_amount_b < 0.0 or req_civil_tons < 0.0:
		return {"ok": false, "error": "negative_poison_amount"}
	if req_civil_tons > state.civil_goods:
		return {"ok": false, "error": "insufficient_civil_goods"}

	if issue_debt_b > 0.0:
		state.off_balance_debt += issue_debt_b
		state.quarter_issued_debt_b += issue_debt_b

	if defer_amount_b > 0.0:
		state.quarter_deferred_b += defer_amount_b
		state.adjust_audit_cracks(calc_deferred_audit_delta(defer_amount_b))
		state.mark_ledger_falsified()
		state.deferred_reversals.append({
			"source_quarter": state.quarter_index,
			"due_quarter": state.quarter_index + SimConst.DEFERRED_REVERSAL_DELAY_QUARTERS,
			"original_amount": defer_amount_b,
			"reversal_amount": calc_deferred_reversal_amount(defer_amount_b),
		})

	if req_civil_tons > 0.0:
		state.civil_goods -= req_civil_tons
		state.civil_alloc = max(0.0, state.civil_alloc - req_civil_tons)
		state.quarter_requisitioned_tons += req_civil_tons

	recompute_state_metrics(state)
	return {
		"ok": true,
		"error": "",
		"cash_rm": state.cash_rm,
		"off_balance_debt": state.off_balance_debt,
		"audit_cracks": state.audit_cracks,
		"ever_falsified_ledger": state.ever_falsified_ledger,
		"inflation_index": state.last_inflation_index,
	}
