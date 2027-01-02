extends SceneTree

const SimConst = preload("res://data/sim_constants.gd")
const StateScript = preload("res://sim/game_state.gd")
const EconomyScript = preload("res://sim/economy_engine.gd")
const SessionScript = preload("res://sim/game_session.gd")
const SaveManagerScript = preload("res://sim/save_manager.gd")

var _passed: int = 0
var _failed: int = 0
var _failures: Array[String] = []


func _initialize() -> void:
	await process_frame
	_run_test("q1_golden_path_and_serialization", _test_q1_golden_path_and_serialization)
	_run_test("ever_falsified_ledger_irreversible_lock", _test_ever_falsified_ledger_irreversible_lock)
	_run_test("deferred_vs_grey_pen_reversal_split", _test_deferred_vs_grey_pen_reversal_split)
	_run_test("zero_audit_and_exposure_immunity", _test_zero_audit_and_exposure_immunity)
	_run_test("stop_1800_overtime_and_defensive_boundaries", _test_stop_1800_overtime_and_defensive_boundaries)
	_run_test("whitebox_formula_constants_and_stamp_costs", _test_whitebox_formula_constants_and_stamp_costs)
	_run_test("unproven_prosecute_and_archive_index_tabs", _test_unproven_prosecute_and_archive_index_tabs)
	_run_test("three_poison_requisition_and_cash_balance_guard", _test_three_poison_requisition_and_cash_balance_guard)
	_run_test("save_manager_disk_persistence", _test_save_manager_disk_persistence)
	_run_test("main_office_scene_smoke_binding", _test_main_office_scene_smoke_binding)
	await _run_test_async("red_pencil_drag_and_collapse_lifecycle", _test_red_pencil_drag_and_collapse_lifecycle)
	_run_test("ledger_reopen_after_return_to_desk", _test_ledger_reopen_after_return_to_desk)
	_run_test("world_host_dual_view_and_props", _test_world_host_dual_view_and_props)
	_run_test("budget_allocation_strict_100_lock", _test_budget_allocation_strict_100_lock)
	_run_test("phone_consequences_no_duplicate_and_deputy_copy", _test_phone_consequences_no_duplicate_and_deputy_copy)
	_run_test("esc_system_menu_and_zero_min_ledger_browse", _test_esc_system_menu_and_zero_min_ledger_browse)
	_run_test("pocket_watch_sync_and_q1_handover_defaults", _test_pocket_watch_sync_and_q1_handover_defaults)
	await _run_test_async("archive_focus_fallback_and_drag_stamp_bump", _test_archive_focus_fallback_and_drag_stamp_bump)
	_run_test("phone_contact_note_and_receipt_update", _test_phone_contact_note_and_receipt_update)
	await _run_test_async("stage38_card_zorder_and_field_drag", _test_stage38_card_zorder_and_field_drag)
	_run_test("stage38_ledger_return_stack", _test_stage38_ledger_return_stack)
	_run_test("stage38_phone_names_flags_and_kickback", _test_stage38_phone_names_flags_and_kickback)
	_run_test("stage41_berlin_night_routes_branches_and_serialization", _test_stage41_berlin_night_routes_branches_and_serialization)
	await _run_test_async("stage41_red_pencil_occlusion_layering", _test_stage41_red_pencil_occlusion_layering)
	_run_test("stage42_seven_narrative_files_and_handover", _test_stage42_seven_narrative_files_and_handover)
	_run_test("stage42_prologue_four_pages_and_skip", _test_stage42_prologue_four_pages_and_skip)
	_run_test("stage42_budget_five_depts_dynamic_hints", _test_stage42_budget_five_depts_dynamic_hints)
	_run_test("stage42_rpg_typewriter_and_two_layer_nameplates", _test_stage42_rpg_typewriter_and_two_layer_nameplates)
	_run_test("stage43_ssot_eight_narrative_files", _test_stage43_ssot_eight_narrative_files)
	_run_test("stage43_anti_jitter_typewriter_alignment", _test_stage43_anti_jitter_typewriter_alignment)
	_run_test("stage43_opening_flow_handover_then_martin_briefing", _test_stage43_opening_flow_handover_then_martin_briefing)
	_run_test("stage43_berlin_night_options_and_georg_grey_pen", _test_stage43_berlin_night_options_and_georg_grey_pen)
	_run_test("stage45_opening_flow_q1_vs_restart", _test_stage45_opening_flow_q1_vs_restart)
	_run_test("stage45_stamp_status_badges", _test_stage45_stamp_status_badges)
	_run_test("stage45_prosecute_three_tier_feedback", _test_stage45_prosecute_three_tier_feedback)
	_run_test("stage45_phone_102_three_way_mutex", _test_stage45_phone_102_three_way_mutex)
	_run_test("stage45_clock_advance_feedback_format_and_banner", _test_stage45_clock_advance_feedback_format_and_banner)
	_run_test("stage5_q1_to_q2_quarter_advance", _test_stage5_q1_to_q2_quarter_advance)
	_run_test("stage5_q2_save_load_roundtrip", _test_stage5_q2_save_load_roundtrip)
	_run_test("stage5_q2_ral_audit_and_prosecute_rules", _test_stage5_q2_ral_audit_and_prosecute_rules)
	_run_test("stage5_q2_berlin_night_schmidt_and_lehmann", _test_stage5_q2_berlin_night_schmidt_and_lehmann)
	_run_test("stage5_q1_tutorial_coach_steps_and_skip", _test_stage5_q1_tutorial_coach_steps_and_skip)
	_run_test("stage6_q1_defer_reversal_q3_and_q2_q3_q4_save_load", _test_stage6_q1_defer_reversal_q3_and_q2_q3_q4_save_load)
	_run_test("stage6_q3_ral018_dual_evidence_paths", _test_stage6_q3_ral018_dual_evidence_paths)
	_run_test("stage6_q3_ind019_gift_vs_protest_telegram", _test_stage6_q3_ind019_gift_vs_protest_telegram)
	_run_test("stage6_q3_night_conditional_schmidt_and_martin_strain", _test_stage6_q3_night_conditional_schmidt_and_martin_strain)
	_run_test("stage6_q4_special_levy_winter_and_winkler_four_states", _test_stage6_q4_special_levy_winter_and_winkler_four_states)
	_run_test("stage6_q4_night_winter_coal_voucher_and_meyer", _test_stage6_q4_night_winter_coal_voucher_and_meyer)
	_run_test("stage65_cross_quarter_phone_reset", _test_stage65_cross_quarter_phone_reset)
	_run_test("stage65_tutorial_note_height_and_fixed_anchor", _test_stage65_tutorial_note_height_and_fixed_anchor)
	_run_test("stage65_q1_to_q4_buttons_and_layout_sweep", _test_stage65_q1_to_q4_buttons_and_layout_sweep)
	_run_test("stage66_year1_narrative_consistency_lock", _test_stage66_year1_narrative_consistency_lock)
	_run_test("stage7_q4_to_q5_advance_and_narrative_load", _test_stage7_q4_to_q5_advance_and_narrative_load)
	_run_test("stage7_q5_ind003_two_tier_prosecute_reduce_and_gift", _test_stage7_q5_ind003_two_tier_prosecute_reduce_and_gift)
	_run_test("stage7_q5_hartenstein_endorsement_branch", _test_stage7_q5_hartenstein_endorsement_branch)
	_run_test("stage7_q5_drawer_burn_zero_min_and_save_load", _test_stage7_q5_drawer_burn_zero_min_and_save_load)
	_run_test("stage7_q5_georg_plea_dual_state_option_filter", _test_stage7_q5_georg_plea_dual_state_option_filter)
	_run_test("stage7_q5_photo_note_coal_deficit_and_copy_lock", _test_stage7_q5_photo_note_coal_deficit_and_copy_lock)
	_run_test("stage8_q5_to_q6_advance_and_cigar_backfill", _test_stage8_q5_to_q6_advance_and_cigar_backfill)
	_run_test("stage8_q6_wolf_blood_ledger_and_seal_exemption", _test_stage8_q6_wolf_blood_ledger_and_seal_exemption)
	_run_test("stage8_q6_ind022_two_tier_audit_and_war015_cut", _test_stage8_q6_ind022_two_tier_audit_and_war015_cut)
	_run_test("stage8_q6_dietrich_walkthrough_cigar_box_exposure", _test_stage8_q6_dietrich_walkthrough_cigar_box_exposure)
	_run_test("stage8_q6_night_lehmann_and_lindner_anti_leak_branches", _test_stage8_q6_night_lehmann_and_lindner_anti_leak_branches)
	_run_test("stage8_q6_photo_note_georg_closed_and_copy_lock", _test_stage8_q6_photo_note_georg_closed_and_copy_lock)
	_run_test("stage8_1_desk_treasury_snapshot_and_preview", _test_stage8_1_desk_treasury_snapshot_and_preview)
	_run_test("stage8_1_paper_card_readability_and_fallback", _test_stage8_1_paper_card_readability_and_fallback)
	_run_test("stage8_2_q1_price_gazette_and_standard_fields", _test_stage8_2_q1_price_gazette_and_standard_fields)
	_run_test("stage8_2_q2_compliant_check_and_no_spoiler", _test_stage8_2_q2_compliant_check_and_no_spoiler)
	_run_test("stage8_2_unified_archive_cabinet_ui", _test_stage8_2_unified_archive_cabinet_ui)
	_run_test("stage8_2_5_martin_direct_conclusion_and_prosecute", _test_stage8_2_5_martin_direct_conclusion_and_prosecute)
	_run_test("stage8_2_5_cross_quarter_archived_past_docs", _test_stage8_2_5_cross_quarter_archived_past_docs)
	_run_test("stage8_2_5_prosecute_receipt_and_dept_archive_ui", _test_stage8_2_5_prosecute_receipt_and_dept_archive_ui)
	_run_test("stage8_3_prosecute_forfeiture_and_ledger_math", _test_stage8_3_prosecute_forfeiture_and_ledger_math)
	_run_test("stage8_3_morning_plain_brief_and_dedup_martin_strip", _test_stage8_3_morning_plain_brief_and_dedup_martin_strip)
	_run_test("stage8_3_dual_column_receipt_and_klara_bill", _test_stage8_3_dual_column_receipt_and_klara_bill)
	_run_test("stage8_3_5_martin_brief_note_and_clean_morning_paper", _test_stage8_3_5_martin_brief_note_and_clean_morning_paper)
	_run_test("stage8_3_5_desk_calc_sheet_breakdown_and_preview", _test_stage8_3_5_desk_calc_sheet_breakdown_and_preview)
	_run_test("stage8_3_5_budget_four_pillar_feedback", _test_stage8_3_5_budget_four_pillar_feedback)
	_run_test("stage8_4_copy_polish_and_ui_sweep", _test_stage8_4_copy_polish_and_ui_sweep)
	_run_test("stage9_q7_act1_finale", _test_stage9_q7_act1_finale)
	await _run_test_async("stage9_playtest_bugfixes_regression", _test_stage9_playtest_bugfixes_regression)
	await _run_test_async("stage10a_immersion_and_q1_q4", _test_stage10a_immersion_and_q1_q4)

	print("TEST_SUMMARY: passed=%d failed=%d total=%d" % [_passed, _failed, _passed + _failed])
	if _failed > 0 or _passed == 0:
		for msg in _failures:
			printerr("FAIL: " + msg)
		quit(1)
		return
	quit(0)


func _run_test(test_name: String, fn: Callable) -> void:
	var before_failed: int = _failed
	fn.call()
	if _failed == before_failed:
		_passed += 1
		print("PASS: " + test_name)


func _run_test_async(test_name: String, fn: Callable) -> void:
	var before_failed: int = _failed
	await fn.call()
	if _failed == before_failed:
		_passed += 1
		print("PASS: " + test_name)


func _assert_true(cond: bool, label: String) -> void:
	if not cond:
		_failed += 1
		_failures.append(label)


func _assert_false(cond: bool, label: String) -> void:
	_assert_true(not cond, label)


func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failed += 1
		_failures.append("%s (expected=%s actual=%s)" % [label, str(expected), str(actual)])


func _assert_approx(actual: float, expected: float, eps: float, label: String) -> void:
	if abs(actual - expected) > eps:
		_failed += 1
		_failures.append("%s (expected=%.6f actual=%.6f)" % [label, expected, actual])


func _enter_q1_desk_review(session: SessionScript) -> void:
	var r1: Dictionary = session.complete_morning_paper()
	_assert_true(bool(r1.get("ok", false)), "complete_morning_paper ok")
	var r2: Dictionary = session.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	_assert_true(bool(r2.get("ok", false)), "submit_budget_allocation ok")
	var r3: Dictionary = session.complete_morning_filing()
	_assert_true(bool(r3.get("ok", false)), "complete_morning_filing ok")


func _test_q1_golden_path_and_serialization() -> void:
	var session := SessionScript.new()
	var s := session.get_state()
	_assert_eq(s.quarter_index, 1, "initial quarter_index")
	_assert_eq(s.act_index, 1, "initial act_index")
	_assert_approx(s.off_balance_debt, 120.0, 0.0001, "initial off_balance_debt 120")
	_assert_eq(s.phase, SimConst.PHASE_MORNING_PAPER, "initial phase")
	_assert_eq(session.get_clock_label(), "09:00", "initial clock label 09:00")

	_enter_q1_desk_review(session)
	_assert_eq(s.clock_minutes, 150, "desk window starts at +150 min")
	_assert_eq(session.get_clock_label(), "11:30", "clock label 11:30")

	var read_res: Dictionary = session.read_document("RFM-1938-IND-004")
	_assert_true(bool(read_res.get("ok", false)), "read IND-004 ok")
	_assert_eq(int(read_res.get("time_spent_min", -1)), 0, "read costs 0 min")

	var arch_res: Dictionary = session.pull_archive_doc("RFM-1937-IND-001")
	_assert_true(bool(arch_res.get("ok", false)), "pull baseline archive ok")
	_assert_eq(int(arch_res.get("time_spent_min", -1)), 15, "archive with index tabs costs 15 min")

	var cmp_ok: Dictionary = session.red_pencil_compare(
		"RFM-1938-IND-004",
		"cracking_pipe_unit_price",
		"RFM-1937-IND-001",
		"cracking_pipe_unit_price"
	)
	_assert_true(bool(cmp_ok.get("ok", false)), "red pencil IND-004 ok")
	_assert_true(bool(cmp_ok.get("found_flaw", false)), "IND-004 flaw detected")
	_assert_eq(int(cmp_ok.get("time_spent_min", -1)), 30, "red pencil hit costs 30 min")

	var stamp_ind: Dictionary = session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	_assert_true(bool(stamp_ind.get("ok", false)), "stamp reduce IND-004 ok")
	_assert_approx(float(stamp_ind.get("allocated_b", -1.0)), 28.0, 0.0001, "IND-004 reduced to 28B")
	_assert_eq(int(stamp_ind.get("time_spent_min", -1)), 60, "Act 1 regular stamp costs 60 min")

	var clock_before_miss: int = s.clock_minutes
	var cmp_miss: Dictionary = session.red_pencil_compare(
		"RFM-1938-BER-002",
		"hospital_repair_amount",
		"RFM-1937-IND-001",
		"cracking_pipe_unit_price"
	)
	_assert_true(bool(cmp_miss.get("ok", false)), "red pencil miss call ok")
	_assert_false(bool(cmp_miss.get("found_flaw", true)), "BER-002 has zero flaw")
	_assert_eq(int(cmp_miss.get("time_spent_min", -1)), 30, "red pencil miss still costs 30 min")
	_assert_eq(s.clock_minutes - clock_before_miss, 30, "clock advanced 30 min on miss")

	var stamp_ber: Dictionary = session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(stamp_ber.get("ok", false)), "stamp approve BER-002 ok")
	_assert_approx(float(stamp_ber.get("allocated_b", -1.0)), 6.0, 0.0001, "BER-002 allocated 6B")

	var phone_103: Dictionary = session.call_phone("103", "PROBE_AUDIT_IND")
	_assert_true(bool(phone_103.get("ok", false)), "call 103 ok")
	_assert_eq(str(phone_103.get("stage", "")), "after_stamp", "phone 103 stage after_stamp")
	_assert_eq(int(phone_103.get("time_spent_min", -1)), 30, "phone call costs 30 min")

	var phone_103_repeat: Dictionary = session.call_phone("103", "PROBE_AUDIT_STERN")
	_assert_false(bool(phone_103_repeat.get("ok", true)), "redial 103 rejected in same phase")
	_assert_eq(str(phone_103_repeat.get("error", "")), "already_called_this_phase", "redial error code")

	var stop_res: Dictionary = session.stop_at_1800()
	_assert_true(bool(stop_res.get("ok", false)), "stop_at_1800 ok")
	_assert_eq(s.phase, SimConst.PHASE_LEDGER_SETTLEMENT, "entered LEDGER_SETTLEMENT")
	_assert_false(s.night_locked_by_overtime, "berlin night remains unlocked")
	_assert_approx(s.cash_rm, -18.0, 0.0001, "deficit before poison is -18B")

	var blocked_finalize: Dictionary = session.finalize_ledger_settlement()
	_assert_false(bool(blocked_finalize.get("ok", true)), "cannot pass quarter while cash_rm < 0")

	var poison_res: Dictionary = session.apply_settlement_poison(18.0, 0.0, 0.0)
	_assert_true(bool(poison_res.get("ok", false)), "issue 18B debt ok")
	_assert_approx(s.cash_rm, 0.0, 0.0001, "cash_rm balanced to 0.0")
	_assert_approx(s.off_balance_debt, 138.0, 0.0001, "off_balance_debt = 138B")

	var fin_res: Dictionary = session.finalize_ledger_settlement()
	_assert_true(bool(fin_res.get("ok", false)), "finalize settlement ok")
	_assert_eq(s.phase, SimConst.PHASE_BERLIN_NIGHT, "entered BERLIN_NIGHT")
	_assert_false(s.ever_falsified_ledger, "golden path keeps ever_falsified_ledger false")
	_assert_approx(s.audit_cracks, 0.0, 0.0001, "golden path audit_cracks is 0")

	var night_res: Dictionary = session.choose_berlin_night("BECKER_CAFE")
	_assert_true(bool(night_res.get("ok", false)), "berlin night choice ok")
	_assert_eq(s.phase, SimConst.PHASE_QUARTER_COMPLETE, "quarter complete")

	var saved: Dictionary = session.save_state_dict()
	var json_str: String = JSON.stringify(saved)
	var reparsed: Variant = JSON.parse_string(json_str)
	_assert_true(reparsed is Dictionary, "JSON round-trip valid dictionary")
	var restored: StateScript = StateScript.from_dict(reparsed as Dictionary)
	var restored_dict: Dictionary = restored.to_dict()
	_assert_eq(JSON.stringify(restored_dict), json_str, "full serialization round-trip identical")


func _test_ever_falsified_ledger_irreversible_lock() -> void:
	var session_grey := SessionScript.new()
	_enter_q1_desk_review(session_grey)
	var grey_res: Dictionary = session_grey.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_GREY_PEN, {})
	_assert_true(bool(grey_res.get("ok", false)), "grey pen applied ok")
	var sg := session_grey.get_state()
	_assert_true(sg.ever_falsified_ledger, "grey pen sets ever_falsified_ledger true")
	_assert_true(sg.audit_cracks > 0.0, "grey pen raises audit_cracks")
	sg.adjust_audit_cracks(-999.0)
	_assert_approx(sg.audit_cracks, 0.0, 0.0001, "audit_cracks clamped to 0")
	_assert_true(sg.ever_falsified_ledger, "ever_falsified_ledger remains true after audit reduction")

	var session_def := SessionScript.new()
	_enter_q1_desk_review(session_def)
	session_def.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	session_def.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session_def.stop_at_1800()
	session_def.apply_settlement_poison(0.0, 24.0, 0.0)
	var sd := session_def.get_state()
	_assert_true(sd.ever_falsified_ledger, "deferred reversal sets ever_falsified_ledger true")
	sd.adjust_audit_cracks(-500.0)
	_assert_approx(sd.audit_cracks, 0.0, 0.0001, "deferred audit_cracks reduced to 0")
	_assert_true(sd.ever_falsified_ledger, "deferred ever_falsified_ledger stays true")

	var session_pros := SessionScript.new()
	_enter_q1_desk_review(session_pros)
	var pros_res: Dictionary = session_pros.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_PROSECUTE, {})
	_assert_true(bool(pros_res.get("ok", false)), "unproven prosecute callable (zero spoiler)")
	var sp := session_pros.get_state()
	_assert_true(sp.ever_falsified_ledger, "unproven prosecute sets ever_falsified_ledger true")
	sp.adjust_audit_cracks(-500.0)
	_assert_true(sp.ever_falsified_ledger, "unproven prosecute ever_falsified_ledger stays true")


func _test_deferred_vs_grey_pen_reversal_split() -> void:
	var session := SessionScript.new()
	_enter_q1_desk_review(session)
	var grey_res: Dictionary = session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_GREY_PEN, {})
	_assert_true(bool(grey_res.get("ok", false)), "grey pen ok")
	_assert_eq(int(grey_res.get("time_spent_min", -1)), 115, "grey pen costs 115 min")
	_assert_eq(session.get_state().deferred_reversals.size(), 0, "grey pen adds zero deferred reversals")

	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	var defer_amount: float = 20.0
	var def_res: Dictionary = session.apply_settlement_poison(4.0, defer_amount, 0.0)
	_assert_true(bool(def_res.get("ok", false)), "deferred poison ok")
	var s := session.get_state()
	_assert_eq(s.deferred_reversals.size(), 1, "exactly one reversal entry queued")
	_assert_approx(session.get_due_reversals_for_quarter(2), 0.0, 0.0001, "no reversal at t+1")
	_assert_approx(session.get_due_reversals_for_quarter(3), 1.2 * defer_amount, 0.0001, "1.2x reversal due at t+2")
	_assert_approx(s.audit_cracks, SimConst.GREY_PEN_AUDIT_PENALTY + 0.15 * defer_amount, 0.0001, "audit delta matches formula")


func _test_zero_audit_and_exposure_immunity() -> void:
	var hostile_w: Dictionary = {
		SimConst.FACTION_BANK: 50.0,
		SimConst.FACTION_INDUSTRY: 100.0,
		SimConst.FACTION_MILITARY: 200.0,
		SimConst.FACTION_SECURITY: 999.0,
	}
	var shelter_s: Dictionary = {
		SimConst.FACTION_BANK: 0.0,
		SimConst.FACTION_INDUSTRY: 0.0,
		SimConst.FACTION_MILITARY: 0.0,
		SimConst.FACTION_SECURITY: 0.0,
	}
	var risk: float = EconomyScript.calc_risk_score(0.0, hostile_w, shelter_s, 0.0)
	_assert_approx(risk, 0.0, 0.0001, "Risk_t must be 0 when Audit_t == 0 and DeskExposure_t == 0")

	var risk_exposed: float = EconomyScript.calc_risk_score(0.0, hostile_w, shelter_s, 5.0)
	_assert_approx(risk_exposed, 5.0, 0.0001, "Risk_t equals DeskExposure_t when Audit_t == 0")


func _test_stop_1800_overtime_and_defensive_boundaries() -> void:
	var s1 := SessionScript.new()
	_enter_q1_desk_review(s1)
	var stop_res: Dictionary = s1.stop_at_1800()
	_assert_true(bool(stop_res.get("ok", false)), "stop_at_1800 with pending docs ok")
	var st1 := s1.get_state()
	_assert_eq(st1.on_1800_default_log.size(), 2, "both pending docs handled by on_1800_default")
	_assert_true(st1.ever_falsified_ledger, "18:00 deputy signing fake IND-004 sets ever_falsified_ledger")
	_assert_eq(st1.hidden_deputy_liability, 1, "deputy liability incremented for IND-004 fake")
	_assert_eq(str(st1.document_states["RFM-1938-BER-002"]["stamp_type"]), SimConst.STAMP_REJECT, "BER-002 deferred return at 18:00")
	_assert_false(st1.night_locked_by_overtime, "stop_at_1800 preserves berlin night")

	var s2 := SessionScript.new()
	_enter_q1_desk_review(s2)
	var ot_res: Dictionary = s2.continue_overtime()
	_assert_true(bool(ot_res.get("ok", false)), "continue_overtime ok")
	_assert_true(s2.get_state().overtime_used, "overtime_used true")
	_assert_true(s2.get_state().night_locked_by_overtime, "overtime locks berlin night")
	_assert_eq(s2.get_state().family_estrangement, 1, "overtime adds family estrangement")
	var ot_repeat: Dictionary = s2.continue_overtime()
	_assert_true(bool(ot_repeat.get("ok", false)), "repeat continue_overtime safe")
	_assert_eq(s2.get_state().family_estrangement, 1, "repeat continue_overtime does not double-increment estrangement")
	s2.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	s2.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	s2.finish_overtime_to_settlement()
	s2.apply_settlement_poison(24.0, 0.0, 0.0)
	var fin_ot: Dictionary = s2.finalize_ledger_settlement()
	_assert_true(bool(fin_ot.get("ok", false)), "finalize after overtime ok")
	_assert_eq(s2.get_state().phase, SimConst.PHASE_QUARTER_COMPLETE, "overtime skips BERLIN_NIGHT")
	var blocked_night: Dictionary = s2.choose_berlin_night("HOME_DINNER")
	_assert_false(bool(blocked_night.get("ok", true)), "cannot enter BERLIN_NIGHT after overtime")

	var s3 := SessionScript.new()
	_enter_q1_desk_review(s3)
	var bad_doc: Dictionary = s3.apply_stamp("NON_EXISTENT_DOC", SimConst.STAMP_APPROVE, {})
	_assert_false(bool(bad_doc.get("ok", true)), "invalid doc_id safely rejected")
	var bad_reduce: Dictionary = s3.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": -5.0})
	_assert_false(bool(bad_reduce.get("ok", true)), "negative reduction safely rejected")
	var over_reduce: Dictionary = s3.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 999.0})
	_assert_false(bool(over_reduce.get("ok", true)), "excessive reduction safely rejected")
	var first_stamp: Dictionary = s3.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(first_stamp.get("ok", false)), "first valid stamp ok")
	var clock_after_first: int = s3.get_state().clock_minutes
	var dup_stamp: Dictionary = s3.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REJECT, {})
	_assert_false(bool(dup_stamp.get("ok", true)), "duplicate stamp rejected")
	_assert_eq(s3.get_state().clock_minutes, clock_after_first, "duplicate stamp costs 0 extra min")


func _test_whitebox_formula_constants_and_stamp_costs() -> void:
	_assert_approx(EconomyScript.calc_inflation_multiplier(120.0), 1.0, 0.0001, "I_t at D=120 is 1.0")
	var expected_220: float = 1.0 + 0.0008 * 100.0 + 0.0000012 * 10000.0
	_assert_approx(EconomyScript.calc_inflation_multiplier(220.0), expected_220, 0.0001, "I_t at D=220 exact")
	_assert_approx(EconomyScript.calc_ration_rate(10.0, 1000.0, SimConst.SEASON_WINTER), 0.15, 0.0001, "R_t clamped to min 0.15")
	_assert_approx(EconomyScript.calc_ration_rate(5000.0, 800.0, SimConst.SEASON_SUMMER), 1.0, 0.0001, "R_t clamped to max 1.0")
	_assert_approx(EconomyScript.get_season_coeff(SimConst.SEASON_SPRING), 1.0, 0.0001, "spring coeff 1.0")
	_assert_approx(EconomyScript.get_season_coeff(SimConst.SEASON_SUMMER), 1.0, 0.0001, "summer coeff 1.0")
	_assert_approx(EconomyScript.get_season_coeff(SimConst.SEASON_EARLY_SPRING), 1.2, 0.0001, "early spring coeff 1.2")
	_assert_approx(EconomyScript.get_season_coeff(SimConst.SEASON_WINTER), 1.5, 0.0001, "winter coeff 1.5")

	var session := SessionScript.new()
	_assert_eq(session.get_available_stamps().size(), 5, "always 4+1 stamps exposed")
	session.get_state().act_index = 1
	_assert_eq(session.get_stamp_cost_min(SimConst.STAMP_APPROVE), 60, "act 1 stamp 60")
	session.get_state().act_index = 2
	_assert_eq(session.get_stamp_cost_min(SimConst.STAMP_REDUCE), 75, "act 2 stamp 75")
	session.get_state().act_index = 3
	_assert_eq(session.get_stamp_cost_min(SimConst.STAMP_REJECT), 85, "act 3 stamp 85")
	session.get_state().act_index = 4
	_assert_eq(session.get_stamp_cost_min(SimConst.STAMP_PROSECUTE), 95, "act 4 stamp 95")
	_assert_eq(session.get_stamp_cost_min(SimConst.STAMP_GREY_PEN), 115, "grey pen always 115")


func _test_unproven_prosecute_and_archive_index_tabs() -> void:
	var session := SessionScript.new()
	_enter_q1_desk_review(session)
	session.get_state().has_deputy_index_tabs = false
	var arch_slow: Dictionary = session.pull_archive_doc("RFM-1937-IND-001")
	_assert_true(bool(arch_slow.get("ok", false)), "pull archive without tabs ok")
	_assert_eq(int(arch_slow.get("time_spent_min", -1)), 35, "archive without index tabs costs 35 min")

	var dep_res: Dictionary = session.dispatch_deputy_audit("RFM-1938-IND-004")
	_assert_true(bool(dep_res.get("ok", false)), "deputy audit ok")
	_assert_eq(int(dep_res.get("time_spent_min", -1)), 40, "deputy audit costs 40 min")


func _test_three_poison_requisition_and_cash_balance_guard() -> void:
	var session := SessionScript.new()
	_enter_q1_desk_review(session)
	session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	var s := session.get_state()
	_assert_approx(s.cash_rm, -24.0, 0.0001, "full approve deficit -24B")

	var bad_req: Dictionary = session.apply_settlement_poison(0.0, 0.0, 99999.0)
	_assert_false(bool(bad_req.get("ok", true)), "cannot requisition beyond physical pool")

	var req_res: Dictionary = session.apply_settlement_poison(14.0, 0.0, 100.0)
	_assert_true(bool(req_res.get("ok", false)), "requisition 100W tons + issue 14B debt ok")
	_assert_approx(s.civil_goods, 900.0, 0.0001, "physical civil pool conserved (1000-100)")
	_assert_approx(s.cash_rm, 0.0, 0.0001, "100W tons yields 10B + 14B = 24B")

	s.civil_alloc = 0.0
	EconomyScript.recompute_state_metrics(s)
	_assert_approx(s.last_ration_rate, 0.15, 0.0001, "zero civil_alloc clamps ration rate to 0.15")


func _test_save_manager_disk_persistence() -> void:
	var tmp_dir: String = "user://test_saves_stage3"
	var abs_dir: String = ProjectSettings.globalize_path(tmp_dir)
	for slot_id in [1, 2, 3]:
		SaveManagerScript.delete_slot(slot_id, tmp_dir)

	var bad_save: Dictionary = SaveManagerScript.save_slot(0, {}, tmp_dir)
	_assert_false(bool(bad_save.get("ok", true)), "slot_id 0 rejected")

	var session := SessionScript.new()
	_enter_q1_desk_review(session)
	session.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_GREY_PEN, {})
	session.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	session.stop_at_1800()
	session.apply_settlement_poison(4.0, 20.0, 0.0)
	var fin_res: Dictionary = session.finalize_ledger_settlement()
	_assert_true(bool(fin_res.get("ok", false)), "finalize settlement before save ok")
	var night_res: Dictionary = session.choose_berlin_night("BECKER_CAFE")
	_assert_true(bool(night_res.get("ok", false)), "choose berlin night before save ok")

	var src_state := session.get_state()
	var save_res: Dictionary = SaveManagerScript.save_slot(1, session.save_state_dict(), tmp_dir)
	_assert_true(bool(save_res.get("ok", false)), "save_slot 1 ok")
	_assert_false(str(save_res.get("saved_at", "")).contains("/"), "saved_at contains no slash")

	var slots: Array[Dictionary] = SaveManagerScript.list_slots(tmp_dir, 3)
	_assert_eq(slots.size(), 3, "list_slots returns 3 entries")
	_assert_true(bool(slots[0].get("exists", false)), "slot 1 exists in list")
	_assert_false(bool(slots[1].get("exists", true)), "slot 2 empty in list")
	_assert_false(bool(slots[2].get("exists", true)), "slot 3 empty in list")
	_assert_eq(int(slots[0].get("quarter_index", 0)), 1, "slot 1 metadata quarter_index")
	_assert_eq(str(slots[0].get("phase", "")), SimConst.PHASE_QUARTER_COMPLETE, "slot 1 metadata phase")

	var load_res: Dictionary = SaveManagerScript.load_slot(1, tmp_dir)
	_assert_true(bool(load_res.get("ok", false)), "load_slot 1 ok")
	var restored_session := SessionScript.new()
	restored_session.load_state_dict(load_res.get("state", {}))
	var dst_state := restored_session.get_state()

	_assert_eq(dst_state.ever_falsified_ledger, src_state.ever_falsified_ledger, "persisted ever_falsified_ledger")
	_assert_eq(dst_state.deferred_reversals.size(), src_state.deferred_reversals.size(), "persisted deferred_reversals size")
	if dst_state.deferred_reversals.size() > 0 and src_state.deferred_reversals.size() > 0:
		_assert_approx(
			float(dst_state.deferred_reversals[0].get("reversal_amount", 0.0)),
			float(src_state.deferred_reversals[0].get("reversal_amount", 0.0)),
			0.0001,
			"persisted reversal_amount"
		)
	_assert_eq(dst_state.night_choice_id, src_state.night_choice_id, "persisted night_choice_id")
	_assert_approx(dst_state.family_cash, src_state.family_cash, 0.0001, "persisted family_cash")
	_assert_approx(dst_state.audit_cracks, src_state.audit_cracks, 0.0001, "persisted audit_cracks")

	var del_res: Dictionary = SaveManagerScript.delete_slot(1, tmp_dir)
	_assert_true(bool(del_res.get("ok", false)), "delete_slot 1 ok")
	var missing_res: Dictionary = SaveManagerScript.load_slot(1, tmp_dir)
	_assert_false(bool(missing_res.get("ok", true)), "deleted slot cannot be loaded")
	DirAccess.remove_absolute(abs_dir)


func _test_main_office_scene_smoke_binding() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	_assert_true(packed is PackedScene, "main_office.tscn loads as PackedScene")
	if not (packed is PackedScene):
		return
	var instance: Node = (packed as PackedScene).instantiate()
	_assert_true(instance is Control, "main_office root is Control")
	if not (instance is Control):
		if instance != null:
			instance.free()
		return
	root.add_child(instance)
	_assert_true(instance.get("session") != null, "main_office binds GameSession")
	_assert_true(instance.find_child("DeputyDoorProp", true, false) == null, "DeputyDoorProp must be removed")
	for node_name in [
		"WorldHost",
		"HeadUpView",
		"DeskView",
		"FocusLayer",
		"TallWindowProp",
		"EuropeMapProp",
		"NoticeBoardProp",
		"WallClockProp",
		"PocketWatchProp",
		"ArchiveCabinetProp",
		"HandoverIntroOverlay",
		"AcceptHandoverBtn",
		"PhoneReceiptBar",
		"StampDragGhost",
		"RotaryPhoneProp",
		"PhoneMemoProp",
		"MorningPaperProp",
		"FamilyPhotoProp",
		"DeskLedgerBookProp",
		"PendingTrayProp",
		"StampedTrayProp",
		"DeskDrawerProp",
		"SystemMenuOverlay",
		"DeskDrawerOverlay",
		"FamilyPhotoOverlay",
		"NoticeBoardOverlay",
		"DossierReviewOverlay",
		"ReviewDeskArea",
		"RedPencilOverlay",
		"StampDock",
		"MorningPaperOverlay",
		"BudgetAllocOverlay",
		"MorningFilingOverlay",
		"ArchiveCabinetOverlay",
		"PhoneOverlay",
		"MapZoomOverlay",
		"EndOfDayOverlay",
		"LedgerSettlementOverlay",
		"ApplyPoisonBtn",
		"FinalizeLedgerBtn",
		"BerlinNightOverlay",
		"BerlinNightChoicesBox",
		"QuarterReceiptBox",
		"SaveLoadOverlay",
		"SaveSlotBtn_1",
		"LoadSlotBtn_1",
	]:
		var found: Node = instance.find_child(node_name, true, false)
		_assert_true(found != null, "node exists: " + node_name)

	for view_name in ["HeadUpView", "DeskView"]:
		var view_node: Node = instance.find_child(view_name, true, false)
		if view_node != null:
			for child in view_node.get_children():
				_assert_false(child is HBoxContainer, view_name + " has no direct HBoxContainer")
				_assert_false(child is VBoxContainer, view_name + " has no direct VBoxContainer")

	var focus_layer: Control = instance.find_child("FocusLayer", true, false) as Control
	if focus_layer != null:
		_assert_false(focus_layer.visible, "FocusLayer initially hidden")

	var stamp_dock: Control = instance.find_child("StampDock", true, false) as Control
	if stamp_dock != null:
		_assert_false(stamp_dock.visible, "StampDock hidden before dossier opened")

	instance.call("open_desk_document", "RFM-1938-IND-004")
	if stamp_dock != null:
		_assert_true(stamp_dock.visible, "StampDock visible after desk dossier opened")

	for stamp_id in SimConst.ALL_STAMPS:
		var stamp_btn: Node = instance.find_child("StampBtn_" + stamp_id, true, false)
		_assert_true(stamp_btn is Button, "stamp button exists: " + stamp_id)
		if stamp_btn is Button:
			_assert_false((stamp_btn as Button).disabled, "stamp button always enabled: " + stamp_id)
	root.remove_child(instance)
	instance.free()


func _test_red_pencil_drag_and_collapse_lifecycle() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_on_pull_archive_pressed", "RFM-1937-IND-001")

	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var arch_card: Control = instance.find_child("Archive_RFM-1937-IND-001", true, false) as Control
	var overlay: Control = instance.find_child("RedPencilOverlay", true, false) as Control
	_assert_true(ind_card != null, "IND-004 card instantiated")
	_assert_true(arch_card != null, "RFM-1937-IND-001 archive card instantiated")
	_assert_true(overlay != null, "RedPencilOverlay present")
	if ind_card == null or arch_card == null or overlay == null:
		root.remove_child(instance)
		instance.free()
		return

	var cmp: Dictionary = sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	_assert_true(bool(cmp.get("found_flaw", false)), "red pencil flaw detected in UI lifecycle test")
	await process_frame
	await process_frame
	overlay.call("add_bound_evidence_link", ind_card, "cracking_pipe_unit_price", arch_card, "cracking_pipe_unit_price")
	var links_before: Array = overlay.call("get_active_links")
	_assert_eq(links_before.size(), 1, "one active red pencil link created")
	var pos_a_before: Vector2 = (links_before[0]["rect_a"] as Rect2).position

	ind_card.position += Vector2(200.0, 120.0)
	await process_frame
	overlay.call("sync_links")
	var links_after_drag: Array = overlay.call("get_active_links")
	_assert_eq(links_after_drag.size(), 1, "red pencil link still active after drag")
	var pos_a_after: Vector2 = (links_after_drag[0]["rect_a"] as Rect2).position
	_assert_approx(pos_a_after.x - pos_a_before.x, 200.0, 1.0, "red pencil rect_a x follows drag")
	_assert_approx(pos_a_after.y - pos_a_before.y, 120.0, 1.0, "red pencil rect_a y follows drag")

	instance.call("collapse_paper_card", "RFM-1937-IND-001")
	var links_after_collapse: Array = overlay.call("get_active_links")
	_assert_eq(links_after_collapse.size(), 0, "collapsing archive card clears dangling red pencil link")
	var ind_state: Dictionary = sess.get_state().document_states.get("RFM-1938-IND-004", {})
	_assert_true(bool(ind_state.get("evidence_found", false)), "evidence flag remains preserved after collapse")

	root.remove_child(instance)
	instance.free()


func _test_ledger_reopen_after_return_to_desk() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()

	var ledger_overlay: Control = instance.find_child("LedgerSettlementOverlay", true, false) as Control
	var eod_overlay: Control = instance.find_child("EndOfDayOverlay", true, false) as Control
	_assert_true(ledger_overlay != null and eod_overlay != null, "ledger and eod overlays exist")

	instance.call("open_ledger_or_end_of_day")
	_assert_true(ledger_overlay.visible, "ledger opens in LEDGER_SETTLEMENT")
	_assert_false(eod_overlay.visible, "eod stays hidden in LEDGER_SETTLEMENT")

	instance.call("close_focus")
	_assert_false(ledger_overlay.visible, "ledger hides when returning to desk")

	instance.call("open_ledger_or_end_of_day")
	_assert_true(ledger_overlay.visible, "ledger reopens directly without softlock")
	_assert_false(eod_overlay.visible, "eod does not hijack reopen in LEDGER_SETTLEMENT")

	root.remove_child(instance)
	instance.free()


func _test_world_host_dual_view_and_props() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var world_host: Control = instance.find_child("WorldHost", true, false) as Control
	var head_up: Control = instance.find_child("HeadUpView", true, false) as Control
	var desk: Control = instance.find_child("DeskView", true, false) as Control
	_assert_true(world_host != null and head_up != null and desk != null, "WorldHost dual views exist")
	_assert_approx(world_host.size.y, 2160.0, 0.5, "WorldHost height is 200% (2160)")
	_assert_approx(head_up.position.y, 0.0, 0.5, "HeadUpView at y=0")
	_assert_approx(desk.position.y, 1080.0, 0.5, "DeskView at y=1080")
	_assert_approx(world_host.position.y, -1080.0, 0.5, "Initial landing view is DeskView")
	instance.call("set_camera_view", true, true)
	_assert_approx(world_host.position.y, 0.0, 0.5, "Switch to HeadUpView y=0")
	instance.call("set_camera_view", false, true)
	_assert_approx(world_host.position.y, -1080.0, 0.5, "Switch back to DeskView y=-1080")
	root.remove_child(instance)
	instance.free()


func _test_budget_allocation_strict_100_lock() -> void:
	var session := SessionScript.new()
	session.complete_morning_paper()
	var low_res: Dictionary = session.submit_budget_allocation({"WAR": 0.30, "IND": 0.30, "CIVIL": 0.20, "RESERVE": 0.10})
	_assert_false(bool(low_res.get("ok", true)), "budget sum 90% rejected")
	_assert_eq(str(low_res.get("error", "")), "budget_sum_not_100", "budget 90% error code")
	var high_res: Dictionary = session.submit_budget_allocation({"WAR": 40.0, "IND": 40.0, "CIVIL": 25.0, "RESERVE": 10.0})
	_assert_false(bool(high_res.get("ok", true)), "budget sum 115% rejected")
	_assert_eq(str(high_res.get("error", "")), "budget_sum_not_100", "budget 115% error code")
	var ok_pct: Dictionary = session.submit_budget_allocation({"WAR": 35.0, "IND": 30.0, "CIVIL": 25.0, "RESERVE": 10.0})
	_assert_true(bool(ok_pct.get("ok", false)), "budget sum exact 100% accepted")


func _test_phone_consequences_no_duplicate_and_deputy_copy() -> void:
	var session := SessionScript.new()
	_enter_q1_desk_review(session)
	var st := session.get_state()

	var r101: Dictionary = session.call_phone("101", "PROBE_IND_LIMIT")
	_assert_true(bool(r101.get("ok", false)), "call 101 ok")
	_assert_true(bool(st.flags.get("flag_berg_warned_ind_margin", false)), "101 sets flag_berg_warned_ind_margin")
	_assert_eq(int(st.character_trust.get("berg", 0)), 1, "101 increases berg trust by 1")
	_assert_eq(str(r101.get("response", "")), str(r101.get("reply_followup", "")), "101 stores single non-duplicated reply")

	var r102: Dictionary = session.call_phone("102", "ASK_PREDECESSOR")
	_assert_true(bool(r102.get("ok", false)), "call 102 ok")
	_assert_true(bool(st.flags.get("flag_martin_shared_predecessor_truth", false)), "102 sets flag_martin_shared_predecessor_truth")
	_assert_eq(int(st.character_trust.get("martin", 0)), 1, "102 increases martin trust by 1")
	var dep_blocked: Dictionary = session.dispatch_deputy_audit("RFM-1938-IND-004")
	_assert_false(bool(dep_blocked.get("ok", true)), "dispatch blocked after 102 ASK_PREDECESSOR")

	var s_audit := SessionScript.new()
	_enter_q1_desk_review(s_audit)
	var st_audit := s_audit.get_state()
	var dep_res: Dictionary = s_audit.call_phone("102", "DISPATCH_RUHR_AUDIT")
	_assert_true(bool(dep_res.get("ok", false)), "102 DISPATCH_RUHR_AUDIT ok")
	_assert_eq(str(dep_res.get("created_archive_id", "")), "RFM-1938-IND-004-A", "martin audit creates IND-004-A")
	_assert_true(st_audit.archive_docs.has("RFM-1938-IND-004-A"), "IND-004-A added to archive drawer")
	var note_doc: Dictionary = s_audit.get_archive_doc_data("RFM-1938-IND-004-A")
	_assert_true(str(note_doc.get("title", "")).contains("抽成去向"), "IND-004-A is field kickback note")
	_assert_true(str(note_doc.get("fields", {}).get("kickback_agent", {}).get("value_text", "")).contains("萊茵工業運輸社"), "IND-004-A mentions shell agent")
	var cmp_copy: Dictionary = s_audit.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1938-IND-004-A", "cracking_pipe_unit_price")
	_assert_true(bool(cmp_copy.get("found_flaw", false)), "red pencil matches martin audit copy IND-004-A")
	var dep_dup: Dictionary = s_audit.dispatch_deputy_audit("RFM-1938-IND-004")
	_assert_false(bool(dep_dup.get("ok", true)), "duplicate martin audit rejected")
	var ask_blocked: Dictionary = s_audit.call_phone("102", "ASK_PREDECESSOR")
	_assert_false(bool(ask_blocked.get("ok", true)), "ASK_PREDECESSOR blocked after DISPATCH_RUHR_AUDIT")

	var r103: Dictionary = session.call_phone("103", "PROBE_AUDIT_STERN")
	_assert_true(bool(r103.get("ok", false)), "call 103 stern ok")
	_assert_true(bool(st.flags.get("flag_dietrich_hospital_deflected", false)), "103 sets flag_dietrich_hospital_deflected")
	_assert_true(st.phone_memos.size() >= 3, "phone memos updated for 101, 102, 103")


func _test_esc_system_menu_and_zero_min_ledger_browse() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	var clock_before: int = sess.get_state().clock_minutes

	var sys_menu: Control = instance.find_child("SystemMenuOverlay", true, false) as Control
	_assert_false(sys_menu.visible, "SystemMenuOverlay initially hidden")
	instance.call("toggle_system_menu")
	_assert_true(sys_menu.visible, "SystemMenuOverlay opens on toggle")
	instance.call("toggle_system_menu")
	_assert_false(sys_menu.visible, "SystemMenuOverlay closes on toggle")

	instance.call("open_ledger_book", "handover")
	var ledger_overlay: Control = instance.find_child("LedgerSettlementOverlay", true, false) as Control
	var handover_spread: Control = instance.find_child("HandoverSpread", true, false) as Control
	_assert_true(ledger_overlay.visible, "ledger opens during DESK_REVIEW")
	_assert_true(handover_spread.visible, "handover note spread visible")
	_assert_eq(sess.get_state().clock_minutes, clock_before, "browsing ledger costs 0 minutes")

	instance.call("open_ledger_book", "books")
	var books_spread: Control = instance.find_child("FourBooksSpread", true, false) as Control
	_assert_true(books_spread.visible, "four books spread visible")
	_assert_eq(sess.get_state().clock_minutes, clock_before, "browsing four books costs 0 minutes")

	root.remove_child(instance)
	instance.free()


func _test_pocket_watch_sync_and_q1_handover_defaults() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript

	var wall_clock: Control = instance.find_child("WallClockProp", true, false) as Control
	var pocket_watch: Control = instance.find_child("PocketWatchProp", true, false) as Control
	_assert_true(wall_clock != null and pocket_watch != null, "WallClockProp and PocketWatchProp exist")

	sess.complete_morning_paper()
	sess.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	instance.call("_on_filing_completed")

	var intro_overlay: Control = instance.find_child("HandoverIntroOverlay", true, false) as Control
	_assert_true(intro_overlay != null and intro_overlay.visible, "Q1 filing auto-opens HandoverIntroOverlay")
	_assert_eq(int(pocket_watch.get("clock_minutes")), int(wall_clock.get("clock_minutes")), "pocket watch syncs with wall clock at 11:30")

	sess.get_state().advance_clock(30)
	instance.call("_sync_all_visuals")
	_assert_eq(int(pocket_watch.get("clock_minutes")), 180, "pocket watch updates to 180 min")
	_assert_eq(int(pocket_watch.get("clock_minutes")), int(wall_clock.get("clock_minutes")), "pocket watch stays synced after clock advance")

	instance.call("close_focus")
	var ledger_overlay: Control = instance.find_child("LedgerSettlementOverlay", true, false) as Control
	var handover_spread: Control = instance.find_child("HandoverSpread", true, false) as Control
	var books_spread: Control = instance.find_child("FourBooksSpread", true, false) as Control

	instance.call("open_ledger_book")
	_assert_true(ledger_overlay.visible and handover_spread.visible, "Q1 first ledger open defaults to handover page")
	instance.call("close_focus")
	instance.call("open_ledger_book")
	_assert_true(ledger_overlay.visible and books_spread.visible, "Q1 subsequent ledger open defaults to books page")

	root.remove_child(instance)
	instance.free()


func _test_archive_focus_fallback_and_drag_stamp_bump() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_on_pull_archive_pressed", "RFM-1937-IND-001")
	await process_frame

	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var arch_card: Control = instance.find_child("Archive_RFM-1937-IND-001", true, false) as Control
	_assert_true(ind_card != null and arch_card != null, "desk and archive cards present")
	ind_card.position = Vector2(90, 42)
	arch_card.position = Vector2(820, 48)
	await process_frame

	instance.call("_select_doc", "RFM-1937-IND-001")
	var drop_arch: Dictionary = instance.call("drop_stamp_at_global_pos", SimConst.STAMP_APPROVE, arch_card.get_global_rect().get_center())
	_assert_false(bool(drop_arch.get("ok", true)), "dropping stamp on archive rejected")
	_assert_eq(str(drop_arch.get("reason", "")), "archive_only", "archive drop returns archive_only")
	_assert_eq(str(sess.get_state().document_states["RFM-1938-IND-004"]["status"]), "PENDING", "archive drop leaves desk doc pending")

	var shakes_before: int = int(instance.get("stamp_shake_count"))
	instance.call("_on_stamp_tool_pressed", SimConst.STAMP_APPROVE)
	_assert_eq(str(sess.get_state().document_states["RFM-1938-IND-004"]["status"]), "STAMPED", "clicking stamp while archive selected falls back to pending desk doc")
	_assert_true(int(instance.get("stamp_shake_count")) > shakes_before, "stamping triggers shake counter")
	var imprint: Control = ind_card.find_child("StampImprint_RFM-1938-IND-004", true, false) as Control
	_assert_true(imprint != null and imprint.visible, "stamp imprint becomes visible")

	instance.call("open_desk_document", "RFM-1938-BER-002")
	await process_frame
	var ber_card: Control = instance.find_child("Paper_RFM-1938-BER-002", true, false) as Control
	ber_card.position = Vector2(200, 42)
	await process_frame
	var shakes_before_drag: int = int(instance.get("stamp_shake_count"))
	var drop_ber: Dictionary = instance.call("drop_stamp_at_global_pos", SimConst.STAMP_APPROVE, ber_card.get_global_rect().get_center())
	_assert_true(bool(drop_ber.get("ok", false)), "drag-drop stamp hits BER-002")
	_assert_eq(str(sess.get_state().document_states["RFM-1938-BER-002"]["status"]), "STAMPED", "BER-002 stamped by drag-drop")
	_assert_true(int(instance.get("stamp_shake_count")) > shakes_before_drag, "drag-drop stamp triggers shake")

	root.remove_child(instance)
	instance.free()


func _test_phone_contact_note_and_receipt_update() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_phone_dialogue")

	var note_lbl: Label = instance.find_child("narrative_contact_note", true, false) as Label
	var receipt_lbl: Label = instance.find_child("receipt_phone_lbl", true, false) as Label
	var receipt_bar: Control = instance.find_child("PhoneReceiptBar", true, false) as Control
	_assert_true(note_lbl != null and receipt_lbl != null and receipt_bar != null, "phone feedback widgets exist")
	_assert_false(receipt_bar.visible, "receipt bar hidden before calling")

	instance.call("_on_phone_choice_pressed", "101", "PROBE_IND_LIMIT")
	_assert_true(note_lbl.text.contains("砍單價須有紙本憑證"), "101 contact note updated")
	_assert_true(receipt_bar.visible and receipt_lbl.text.contains("次長辦公室"), "101 receipt bar shown")

	instance.set("_phone_selected_ext", "102")
	instance.call("_refresh_phone_view")
	instance.call("_on_phone_choice_pressed", "102", "ASK_PREDECESSOR")
	_assert_true(note_lbl.text.contains("中飽私囊"), "102 contact note updated")
	_assert_true(receipt_lbl.text.contains("前任線索"), "102 receipt updated")

	instance.set("_phone_selected_ext", "103")
	instance.call("_refresh_phone_view")
	instance.call("_on_phone_choice_pressed", "103", "PROBE_AUDIT_IND")
	_assert_true(note_lbl.text.contains("硬憑證"), "103 contact note updated")
	_assert_true(receipt_lbl.text.contains("審計院"), "103 receipt updated")

	root.remove_child(instance)
	instance.free()


func _test_stage38_card_zorder_and_field_drag() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("open_desk_document", "RFM-1938-BER-002")
	await process_frame

	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var ber_card: Control = instance.find_child("Paper_RFM-1938-BER-002", true, false) as Control
	_assert_true(ind_card != null and ber_card != null, "both desk cards opened")
	for child in ind_card.get_children():
		if child is Control and child.get_class() == "Control" and not (child is PanelContainer):
			_assert_eq(child.z_index, 0, "CardFrameFx z_index must be 0")
			_assert_true(child.z_as_relative, "CardFrameFx z_as_relative must be true")

	var start_pos: Vector2 = ind_card.position
	var field_btn: Button = ind_card.find_child("Field_cracking_pipe_unit_price", true, false) as Button
	_assert_true(field_btn != null, "field button found on IND-004")
	if field_btn != null:
		var press_ev := InputEventMouseButton.new()
		press_ev.button_index = MOUSE_BUTTON_LEFT
		press_ev.pressed = true
		press_ev.global_position = Vector2(300.0, 300.0)
		ind_card.call("_on_field_gui_input", press_ev, "cracking_pipe_unit_price", field_btn)

		var move_ev := InputEventMouseMotion.new()
		move_ev.global_position = Vector2(440.0, 380.0)
		ind_card.call("_on_field_gui_input", move_ev, "cracking_pipe_unit_price", field_btn)

		var rel_ev := InputEventMouseButton.new()
		rel_ev.button_index = MOUSE_BUTTON_LEFT
		rel_ev.pressed = false
		rel_ev.global_position = Vector2(440.0, 380.0)
		ind_card.call("_on_field_gui_input", rel_ev, "cracking_pipe_unit_price", field_btn)

		_assert_approx(ind_card.position.x - start_pos.x, 140.0, 1.0, "dragging field row moves card x")
		_assert_approx(ind_card.position.y - start_pos.y, 80.0, 1.0, "dragging field row moves card y")
		_assert_true(ind_card.get_index() > ber_card.get_index(), "dragging card moves it to front")

	root.remove_child(instance)
	instance.free()


func _test_stage38_ledger_return_stack() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")

	var dossier_overlay: Control = instance.find_child("DossierReviewOverlay", true, false) as Control
	var ledger_overlay: Control = instance.find_child("LedgerSettlementOverlay", true, false) as Control
	var ledger_btn: Button = instance.find_child("OpenLedgerFromDeskBtn", true, false) as Button
	_assert_true(ledger_btn != null, "OpenLedgerFromDeskBtn exists")
	_assert_eq(ledger_btn.text, "翻帳本", "OpenLedgerFromDeskBtn label matches spec")

	ledger_btn.pressed.emit()
	_assert_true(ledger_overlay.visible, "ledger opens from desk review")
	_assert_false(dossier_overlay.visible, "dossier hides while ledger open")

	instance.call("_on_ledger_close_requested")
	_assert_true(dossier_overlay.visible, "closing ledger returns to dossier review")
	_assert_false(ledger_overlay.visible, "ledger closed")
	_assert_true(instance.find_child("Paper_RFM-1938-IND-004", true, false) != null, "open card preserved after ledger return")

	instance.call("close_focus")
	instance.call("_on_prop_clicked", "ledger")
	_assert_true(ledger_overlay.visible, "ledger opens from desk prop")
	instance.call("_on_ledger_close_requested")
	_assert_false(ledger_overlay.visible, "desk prop ledger closes")
	_assert_false(dossier_overlay.visible, "desk prop ledger returns to desk view")

	root.remove_child(instance)
	instance.free()


func _test_stage38_phone_names_flags_and_kickback() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var ext_101: Button = instance.find_child("ExtBtn_101", true, false) as Button
	var ext_102: Button = instance.find_child("ExtBtn_102", true, false) as Button
	var ext_103: Button = instance.find_child("ExtBtn_103", true, false) as Button
	_assert_eq(ext_101.text, "101 貝爾格", "ext 101 real name")
	_assert_eq(ext_102.text, "102 馬丁", "ext 102 real name")
	_assert_eq(ext_103.text, "103 迪特里希", "ext 103 real name")
	root.remove_child(instance)
	instance.free()

	var s1 := SessionScript.new()
	_enter_q1_desk_review(s1)
	s1.call_phone("101", "PROBE_HOSPITAL_SIGN")
	s1.call_phone("102", "HOLD_IND_COURIER")
	_assert_true(bool(s1.get_state().flags.get("flag_berg_flagged_hospital_risk", false)), "101B flag set")
	_assert_true(bool(s1.get_state().flags.get("flag_martin_delayed_ind_push", false)), "102B flag set")
	_assert_eq(int(s1.get_state().character_trust.get("martin", 0)), 1, "102B martin trust +1")
	_assert_true(float(s1.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)) > 0.0, "102B ind hostility increased")

	var s2 := SessionScript.new()
	_enter_q1_desk_review(s2)
	s2.get_state().clock_minutes = SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN
	var late_res: Dictionary = s2.call_phone("102", "DISPATCH_RUHR_AUDIT")
	_assert_true(bool(late_res.get("late_dispatch", false)), "dispatch after 16:30 flagged late")
	_assert_eq(s2.get_state().hidden_deputy_strain, 1, "late dispatch increments hidden_deputy_strain")
	_assert_true(bool(s2.get_state().flags.get("flag_martin_missed_clinic_q1", false)), "late dispatch sets flag_martin_missed_clinic_q1")
	_assert_true(str(late_res.get("late_reply", "")).contains("小女兒的藥"), "late dispatch returns verbatim reply")

	var cmp: Dictionary = s2.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1938-IND-004-A", "cracking_pipe_unit_price")
	_assert_true(bool(cmp.get("found_flaw", false)), "field note matches red pencil")
	var pros: Dictionary = s2.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_true(bool(pros.get("ok", false)), "prosecute IND-004 ok")
	_assert_true(bool(s2.get_state().flags.get("flag_ind_kickback_exposed", false)), "kickback exposed flag set")
	_assert_true(int(s2.get_state().character_trust.get("dietrich", 0)) >= 2, "dietrich trust boosted on kickback exposure")

	var saved: Dictionary = s2.save_state_dict()
	var json_str: String = JSON.stringify(saved)
	var restored: StateScript = StateScript.from_dict(JSON.parse_string(json_str) as Dictionary)
	_assert_eq(JSON.stringify(restored.to_dict()), json_str, "stage38 character_trust and flags serialize identically")


func _reach_berlin_night(ind_stamp: String, poison_debt: float) -> SessionScript:
	var sess := SessionScript.new()
	_enter_q1_desk_review(sess)
	if ind_stamp == SimConst.STAMP_REDUCE:
		sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
		sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	elif ind_stamp == SimConst.STAMP_PROSECUTE:
		sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
		sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	elif ind_stamp == SimConst.STAMP_GREY_PEN:
		sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_GREY_PEN, {})
	else:
		sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()
	sess.apply_settlement_poison(poison_debt, 0.0, 0.0)
	var fin_res: Dictionary = sess.finalize_ledger_settlement()
	_assert_true(bool(fin_res.get("ok", false)), "finalize reaches berlin night for " + ind_stamp)
	return sess


func _test_stage41_berlin_night_routes_branches_and_serialization() -> void:
	var s_reduce := _reach_berlin_night(SimConst.STAMP_REDUCE, 18.0)
	_assert_eq(s_reduce.get_night_daytime_branch_key(), "if_ind_cut_or_prosecute", "REDUCE maps to cut_or_prosecute branch")
	var s_pros := _reach_berlin_night(SimConst.STAMP_PROSECUTE, 0.0)
	_assert_eq(s_pros.get_night_daytime_branch_key(), "if_ind_cut_or_prosecute", "PROSECUTE maps to cut_or_prosecute branch")
	var s_approve := _reach_berlin_night(SimConst.STAMP_APPROVE, 24.0)
	_assert_eq(s_approve.get_night_daytime_branch_key(), "if_ind_approved_default", "APPROVE maps to approved_default branch")
	var s_grey := _reach_berlin_night(SimConst.STAMP_GREY_PEN, 24.0)
	_assert_eq(s_grey.get_night_daytime_branch_key(), "if_grey_pen_used", "GREY_PEN maps to grey_pen branch")
	s_reduce.get_state().mark_ledger_falsified()
	_assert_eq(s_reduce.get_night_daytime_branch_key(), "if_grey_pen_used", "ever_falsified_ledger takes priority over REDUCE")

	var s_home_a := _reach_berlin_night(SimConst.STAMP_REDUCE, 18.0)
	var r_home_a: Dictionary = s_home_a.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	_assert_true(bool(r_home_a.get("ok", false)), "HOME_DINNER WARN_GEORG_STEEL ok")
	var st_ha := s_home_a.get_state()
	_assert_eq(st_ha.night_choice_id, "HOME_DINNER", "night_choice_id HOME_DINNER")
	_assert_true(bool(st_ha.flags.get("flag_georg_warned_steel_q1", false)), "flag_georg_warned_steel_q1 set")
	_assert_eq(int(st_ha.character_trust.get("georg", 0)), 1, "georg trust +1")
	_assert_eq(int(st_ha.character_trust.get("klara", 0)), 1, "klara trust +1 on WARN_GEORG_STEEL")
	_assert_true(st_ha.night_memo_text.contains("威丁區"), "WARN_GEORG_STEEL memo text saved")

	var saved_ha: String = JSON.stringify(s_home_a.save_state_dict())
	var restored_ha: StateScript = StateScript.from_dict(JSON.parse_string(saved_ha) as Dictionary)
	_assert_eq(JSON.stringify(restored_ha.to_dict()), saved_ha, "HOME_DINNER A serialization identical")
	_assert_eq(restored_ha.night_memo_text, st_ha.night_memo_text, "night_memo_text restored")
	_assert_eq(int(restored_ha.character_trust.get("klara", -1)), 1, "klara trust restored")
	_assert_eq(int(restored_ha.character_trust.get("georg", -1)), 1, "georg trust restored")

	var s_home_b := _reach_berlin_night(SimConst.STAMP_APPROVE, 24.0)
	var r_home_b: Dictionary = s_home_b.commit_night_dialogue_choice("HOME_DINNER", "SHIELD_FAMILY")
	_assert_true(bool(r_home_b.get("ok", false)), "HOME_DINNER SHIELD_FAMILY ok")
	var st_hb := s_home_b.get_state()
	_assert_true(bool(st_hb.flags.get("flag_family_shielded_q1", false)), "flag_family_shielded_q1 set")
	_assert_eq(int(st_hb.character_trust.get("klara", 0)), 1, "klara trust +1 on SHIELD_FAMILY")
	_assert_eq(int(st_hb.character_trust.get("georg", 0)), 0, "georg trust unchanged on SHIELD_FAMILY")
	_assert_true(st_hb.night_memo_text.contains("銀框相架背面"), "SHIELD_FAMILY memo text saved")

	var s_cafe_a := _reach_berlin_night(SimConst.STAMP_PROSECUTE, 0.0)
	var r_cafe_a: Dictionary = s_cafe_a.commit_night_dialogue_choice("BECKER_CAFE", "COLD_WATER_REARM")
	_assert_true(bool(r_cafe_a.get("ok", false)), "BECKER_CAFE COLD_WATER_REARM ok")
	var st_ca := s_cafe_a.get_state()
	_assert_true(bool(st_ca.flags.get("flag_erich_warned_rearm_q1", false)), "flag_erich_warned_rearm_q1 set")
	_assert_eq(int(st_ca.character_trust.get("erich", 0)), 1, "erich trust +1 on COLD_WATER_REARM")
	_assert_true(st_ca.night_memo_text.contains("陸軍"), "COLD_WATER_REARM memo text saved")

	var s_cafe_b := _reach_berlin_night(SimConst.STAMP_GREY_PEN, 24.0)
	var r_cafe_b: Dictionary = s_cafe_b.commit_night_dialogue_choice("BECKER_CAFE", "TOAST_OLD_FRIEND")
	_assert_true(bool(r_cafe_b.get("ok", false)), "BECKER_CAFE TOAST_OLD_FRIEND ok")
	var st_cb := s_cafe_b.get_state()
	_assert_true(bool(st_cb.flags.get("flag_erich_toast_q1", false)), "flag_erich_toast_q1 set")
	_assert_eq(int(st_cb.character_trust.get("erich", 0)), 1, "erich trust +1 on TOAST_OLD_FRIEND")
	_assert_true(st_cb.night_memo_text.contains("奧地利"), "TOAST_OLD_FRIEND memo text saved")

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var night_view: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	var s_ui := _reach_berlin_night(SimConst.STAMP_REDUCE, 18.0)
	night_view.call("show_night_choices", s_ui)
	_assert_true(night_view.find_child("NightPreviewPortrait_HOME_DINNER", true, false) != null, "HOME_DINNER preview portrait exists")
	_assert_true(night_view.find_child("NightPreviewPortrait_BECKER_CAFE", true, false) != null, "BECKER_CAFE preview portrait exists")
	night_view.call("show_night_dialogue", s_ui, s_ui.get_night_choice_data("HOME_DINNER"))
	var sp_r1_open: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp_r1_open.get("portrait_variant", "")), "klara", "round1 opening starts with klara portrait")
	night_view.call("snap_typewriter")
	night_view.call("advance_dialogue")
	var sp_r1: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp_r1.get("portrait_variant", "")), "georg", "round1 dynamic switches portrait to georg")
	night_view.call("snap_typewriter")
	var ui_res: Dictionary = s_ui.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	night_view.call("show_night_round3_outcome", s_ui, ui_res)
	var sp_r3_first: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp_r3_first.get("portrait_variant", "")), "georg", "round3 reply 1 starts with georg")
	night_view.call("snap_typewriter")
	night_view.call("advance_dialogue")
	var sp_r3: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp_r3.get("portrait_variant", "")), "klara", "round3 reply 2 switches portrait back to klara")
	night_view.call("snap_typewriter")
	var memo_box: Control = night_view.find_child("NightMemoBox", true, false) as Control
	_assert_true(memo_box != null and memo_box.visible, "round3 shows NightMemoBox")
	night_view.call("show_quarter_receipt", s_ui)
	var receipt_memo: Label = night_view.find_child("receipt_night_memo_lbl", true, false) as Label
	_assert_true(receipt_memo != null and receipt_memo.text.contains("威丁區"), "quarter receipt displays night memo")
	root.remove_child(instance)
	instance.free()


func _test_stage41_red_pencil_occlusion_layering() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_on_pull_archive_pressed", "RFM-1937-IND-001")

	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var arch_card: Control = instance.find_child("Archive_RFM-1937-IND-001", true, false) as Control
	var overlay: Control = instance.find_child("RedPencilOverlay", true, false) as Control
	ind_card.position = Vector2(90, 42)
	arch_card.position = Vector2(820, 48)
	await process_frame
	await process_frame

	overlay.call("add_bound_evidence_link", ind_card, "cracking_pipe_unit_price", arch_card, "cracking_pipe_unit_price")
	overlay.call("sync_links")
	var occ_clear: Dictionary = overlay.call("get_link_occlusion_state", 0)
	_assert_false(bool(occ_clear.get("any_occluded", true)), "link unobstructed when only linked cards open")
	_assert_approx(float(occ_clear.get("line_alpha", 0.0)), 1.0, 0.001, "unobstructed link alpha is 1.0")

	instance.call("open_desk_document", "RFM-1938-BER-002")
	var ber_card: Control = instance.find_child("Paper_RFM-1938-BER-002", true, false) as Control
	ber_card.position = Vector2(400, 90)
	ber_card.move_to_front()
	await process_frame
	await process_frame
	overlay.call("sync_links")
	var occ_blocked: Dictionary = overlay.call("get_link_occlusion_state", 0)
	_assert_true(bool(occ_blocked.get("any_occluded", false)), "link marked occluded when unrelated card placed on top")
	_assert_true(bool(occ_blocked.get("line_occluded", false)), "connector line occluded by upper card")
	_assert_approx(float(occ_blocked.get("line_alpha", 1.0)), 0.18, 0.001, "occluded link alpha lowered to 0.18")

	ber_card.position = Vector2(1400, 90)
	await process_frame
	await process_frame
	overlay.call("sync_links")
	var occ_cleared: Dictionary = overlay.call("get_link_occlusion_state", 0)
	_assert_false(bool(occ_cleared.get("any_occluded", true)), "occlusion clears after upper card moved away")
	_assert_approx(float(occ_cleared.get("line_alpha", 0.0)), 1.0, 0.001, "cleared link alpha restored to 1.0")

	root.remove_child(instance)
	instance.free()


func _test_stage42_seven_narrative_files_and_handover() -> void:
	var sess := SessionScript.new()
	var loaded: Array = sess.get_loaded_narrative_files()
	_assert_eq(loaded.size(), 9, "all 9 Q1 narrative files loaded")
	var expected_names: Array[String] = [
		"00_prologue.json",
		"01_handover_note.json",
		"02_morning_paper.json",
		"03_budget_hints.json",
		"04_dossiers_and_archives.json",
		"05_phone_dialogues.json",
		"06_berlin_night.json",
		"07_office_items_and_resume.json",
		"08_tutorial_coach.json",
	]
	for fname in expected_names:
		var found: bool = false
		for p in loaded:
			if str(p).ends_with(fname):
				found = true
				break
		_assert_true(found, "loaded narrative file: " + fname)

	var qdata: Dictionary = sess.get_quarter_data()
	var handover: Dictionary = qdata.get("handover_note", {})
	_assert_eq(str(handover.get("date_label", "")), "1938 年 3 月 30 日夜・克萊斯特親筆留箋", "handover subtitle matches Stage 4.2")
	var body_txt: String = str(handover.get("body", ""))
	_assert_true(body_txt.begins_with("韋伯："), "handover body opens with 韋伯：")
	_assert_true(body_txt.ends_with("—— 克萊斯特，1938 年 3 月 30 日夜"), "handover signoff uses short name 克萊斯特")
	_assert_true(str(qdata.get("personnel_resume", {}).get("name_label", "")).contains("韋伯"), "resume includes protagonist surname 韋伯")


func _test_stage42_prologue_four_pages_and_skip() -> void:
	var sess := SessionScript.new()
	_assert_false(sess.get_state().prologue_seen, "fresh Q1 starts with prologue_seen false")
	var pages: Array = sess.get_prologue_pages()
	_assert_eq(pages.size(), 4, "prologue has exactly 4 pages")
	_assert_true(str(pages[0]).begins_with("克萊斯特昨晚臨時調去統計局"), "prologue page 1 verbatim start")
	_assert_true(str(pages[2]).contains("盧卡斯開春的支氣管藥也快見底"), "prologue page 3 personal stakes")
	_assert_true(str(pages[3]).contains("1938 年 3 月 31 日，上午 09:00。威廉街的掛鐘響了。"), "prologue page 4 verbatim date")

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var pro_view: Control = instance.find_child("PrologueOverlay", true, false) as Control
	_assert_true(pro_view != null, "PrologueOverlay exists in scene")
	pro_view.call("start_prologue", pages, "上任第一晨")
	_assert_true(pro_view.visible, "PrologueOverlay visible after start")
	_assert_eq(int(pro_view.call("get_current_page_index")), 0, "starts on page 0")
	pro_view.call("advance_page")
	_assert_eq(int(pro_view.call("get_current_page_index")), 0, "first click completes typewriter on same page")
	pro_view.call("advance_page")
	_assert_eq(int(pro_view.call("get_current_page_index")), 1, "second click advances to page 1")
	pro_view.call("skip_prologue")
	_assert_false(pro_view.visible, "skip hides PrologueOverlay")

	var ui_sess: SessionScript = instance.get("session") as SessionScript
	_assert_true(ui_sess.get_state().prologue_seen, "skip marks prologue_seen true")
	var saved_json: String = JSON.stringify(ui_sess.save_state_dict())
	var restored: StateScript = StateScript.from_dict(JSON.parse_string(saved_json) as Dictionary)
	_assert_true(restored.prologue_seen, "prologue_seen persists across save/load")

	instance.call("_on_restart_quarter")
	var restarted_sess: SessionScript = instance.get("session") as SessionScript
	_assert_true(restarted_sess.get_state().prologue_seen, "restart quarter does not force prologue replay")

	root.remove_child(instance)
	instance.free()


func _test_stage42_budget_five_depts_dynamic_hints() -> void:
	var sess := SessionScript.new()
	var hints_data: Dictionary = sess.get_budget_hints_data()
	_assert_true(str(hints_data.get("header_note", "")).contains("中央五部會預算框架分配表"), "budget header note loaded")
	_assert_eq((hints_data.get("departments", []) as Array).size(), 5, "5 departments configured")

	_assert_true(sess.get_budget_dept_hint("WAR", 10.0).contains("陸軍後勤"), "WAR low hint")
	_assert_true(sess.get_budget_dept_hint("WAR", 30.0).contains("維持常規軍需"), "WAR mid hint")
	_assert_true(sess.get_budget_dept_hint("WAR", 50.0).contains("前線裝備優先"), "WAR high hint")
	_assert_true(sess.get_budget_dept_hint("IND", 10.0).contains("催單施壓"), "IND low hint")
	_assert_true(sess.get_budget_dept_hint("IND", 45.0).contains("浮報空間"), "IND high hint")
	_assert_true(sess.get_budget_dept_hint("RAL", 2.0).contains("運力吃緊"), "RAL low hint")
	_assert_true(sess.get_budget_dept_hint("CIV", 10.0).contains("供暖承壓"), "CIV low hint")
	_assert_true(sess.get_budget_dept_hint("BER", 2.0).contains("恐遭排擠"), "BER low hint")
	_assert_true(sess.get_budget_dept_hint("BER", 25.0).contains("無虞"), "BER high hint")

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	for dept_id in ["WAR", "IND", "RAL", "CIV", "BER"]:
		_assert_true(instance.find_child("BudgetSlider_" + dept_id, true, false) is HSlider, "slider exists for " + dept_id)
		_assert_true(instance.find_child("ledger_budget_hint_" + dept_id, true, false) is Label, "hint label exists for " + dept_id)
	var war_sl: HSlider = instance.find_child("BudgetSlider_WAR", true, false) as HSlider
	var war_hint: Label = instance.find_child("ledger_budget_hint_WAR", true, false) as Label
	war_sl.value = 10.0
	instance.call("_update_budget_readout")
	_assert_true(war_hint.text.contains("陸軍後勤"), "UI WAR hint switches on low slider")
	war_sl.value = 50.0
	instance.call("_update_budget_readout")
	_assert_true(war_hint.text.contains("前線裝備優先"), "UI WAR hint switches on high slider")
	root.remove_child(instance)
	instance.free()

	sess.complete_morning_paper()
	var bad_sum: Dictionary = sess.submit_five_dept_budget({"WAR": 20, "IND": 20, "RAL": 10, "CIV": 20, "BER": 10})
	_assert_false(bool(bad_sum.get("ok", true)), "five dept sum 80 rejected")
	var ok_sum: Dictionary = sess.submit_five_dept_budget({"WAR": 30, "IND": 25, "RAL": 10, "CIV": 25, "BER": 10})
	_assert_true(bool(ok_sum.get("ok", false)), "five dept sum 100 accepted")


func _test_stage42_rpg_typewriter_and_two_layer_nameplates() -> void:
	var sess := SessionScript.new()
	var expected_phone_plates: Dictionary = {
		"101": ["貝爾格", "財政部次長"],
		"102": ["馬丁", "首席副手"],
		"103": ["迪特里希", "審計稽核官"],
	}
	var exts: Dictionary = sess.get_quarter_data().get("phone_extensions", {})
	for ext_id in expected_phone_plates.keys():
		var e: Dictionary = exts.get(ext_id, {})
		_assert_eq(str(e.get("speaker_name", "")), expected_phone_plates[ext_id][0], "phone short name " + ext_id)
		_assert_eq(str(e.get("role_title", "")), expected_phone_plates[ext_id][1], "phone role plate " + ext_id)
		_assert_true(str(e.get("contact_card_title", "")).length() > 0, "contact card full name kept " + ext_id)

	var expected_night_roles: Dictionary = {
		"克拉拉": "音樂教師",
		"格奧爾格": "五金廠主",
		"埃里希": "預備役少尉",
	}
	for entry in sess.get_quarter_data().get("berlin_night_choices", []):
		var open_line: Dictionary = entry.get("round1_opening", {})
		var sp_n: String = str(open_line.get("speaker_name", ""))
		_assert_eq(str(open_line.get("speaker_role", "")), str(expected_night_roles.get(sp_n, "")), "night role matches " + sp_n)
		var dyn_map: Dictionary = entry.get("round1_dynamic", {})
		for dk in dyn_map.keys():
			var dyn_val: Variant = dyn_map[dk]
			var lines_to_check: Array = []
			if dyn_val is Array:
				lines_to_check = dyn_val as Array
			elif dyn_val is Dictionary:
				lines_to_check = [dyn_val]
			for raw_dl in lines_to_check:
				var dl: Dictionary = raw_dl as Dictionary
				var d_name: String = str(dl.get("speaker_name", ""))
				var d_role: String = str(dl.get("speaker_role", ""))
				_assert_eq(d_role, str(expected_night_roles.get(d_name, "")), "dyn role matches " + d_name)
				_assert_false(d_role.contains("妻") or d_role.contains("子"), "no kinship word in nameplate: " + d_role)

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var night_view: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	var s_ui := _reach_berlin_night(SimConst.STAMP_REDUCE, 18.0)
	night_view.call("show_night_dialogue", s_ui, s_ui.get_night_choice_data("BECKER_CAFE"))
	_assert_true(bool(night_view.call("is_typing")), "typewriter starts typing on dialogue open")
	var sp_lbl: Label = night_view.find_child("dialogue_speaker_lbl", true, false) as Label
	var role_lbl: Label = night_view.find_child("dialogue_role_lbl", true, false) as Label
	_assert_eq(sp_lbl.text, "埃里希", "RPG nameplate shows short name 埃里希")
	_assert_eq(role_lbl.text, "預備役少尉", "RPG nameplate shows role 預備役少尉")
	night_view.call("snap_typewriter")
	_assert_false(bool(night_view.call("is_typing")), "snap_typewriter finishes line immediately")
	root.remove_child(instance)
	instance.free()


func _test_stage43_ssot_eight_narrative_files() -> void:
	var raw_manifest: String = FileAccess.get_file_as_string(SimConst.Q1_DATA_PATH)
	var manifest: Variant = JSON.parse_string(raw_manifest)
	_assert_true(manifest is Dictionary, "q1_data.json parses as Dictionary")
	var m_dict: Dictionary = manifest as Dictionary
	for forbidden_key in [
		"personnel_resume",
		"drawer_items",
		"prologue",
		"handover_note",
		"morning_paper",
		"budget_hints",
		"martin_budget_briefing",
		"desk_documents",
		"archive_docs",
		"phone_extensions",
		"berlin_night_choices",
	]:
		_assert_false(m_dict.has(forbidden_key), "q1_data.json has no duplicate narrative key: " + forbidden_key)
	_assert_eq((m_dict.get("narrative_files", []) as Array).size(), 9, "q1_data.json lists 9 narrative files")

	var sess := SessionScript.new()
	var qdata: Dictionary = sess.get_quarter_data()
	_assert_true((qdata.get("personnel_resume", {}) as Dictionary).has("name_label"), "personnel_resume loaded from 07 JSON")
	_assert_eq((qdata.get("drawer_items", []) as Array).size(), 2, "drawer_items loaded from 07 JSON")
	_assert_eq(sess.get_martin_budget_briefing().size(), 3, "martin_budget_briefing has 3 verbatim lines")


func _test_stage43_anti_jitter_typewriter_alignment() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)

	var pro_view: Control = instance.find_child("PrologueOverlay", true, false) as Control
	var pro_lbl: Label = pro_view.find_child("narrative_prologue_body", true, false) as Label
	var pages: Array = (instance.get("session") as SessionScript).get_prologue_pages()
	pro_view.call("start_prologue", pages, "上任第一晨")
	_assert_eq(pro_lbl.horizontal_alignment, HORIZONTAL_ALIGNMENT_LEFT, "prologue body left-aligned")
	_assert_eq(pro_lbl.vertical_alignment, VERTICAL_ALIGNMENT_TOP, "prologue body top-aligned")
	_assert_eq(pro_lbl.text, str(pages[0]), "prologue body holds full pre-laid-out text")
	_assert_eq(pro_lbl.visible_characters, 0, "prologue typewriter starts at visible_characters=0")
	pro_view.call("snap_typewriter")
	_assert_eq(pro_lbl.visible_characters, -1, "prologue typewriter snaps to visible_characters=-1")

	var martin_view: Control = instance.find_child("MartinBriefingOverlay", true, false) as Control
	var martin_lbl: Label = martin_view.find_child("dialogue_martin_text_lbl", true, false) as Label
	var lines: Array = (instance.get("session") as SessionScript).get_martin_budget_briefing()
	martin_view.call("start_briefing", lines)
	_assert_eq(martin_lbl.horizontal_alignment, HORIZONTAL_ALIGNMENT_LEFT, "martin briefing left-aligned")
	_assert_eq(martin_lbl.vertical_alignment, VERTICAL_ALIGNMENT_TOP, "martin briefing top-aligned")
	_assert_eq(martin_lbl.text, str(lines[0]), "martin briefing holds full pre-laid-out text")
	_assert_eq(martin_lbl.visible_characters, 0, "martin briefing starts at visible_characters=0")
	martin_view.call("snap_typewriter")
	_assert_eq(martin_lbl.visible_characters, -1, "martin briefing snaps to visible_characters=-1")

	var night_view: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	var night_lbl: Label = night_view.find_child("dialogue_text_lbl", true, false) as Label
	var s_ui := _reach_berlin_night(SimConst.STAMP_REDUCE, 18.0)
	night_view.call("show_night_dialogue", s_ui, s_ui.get_night_choice_data("HOME_DINNER"))
	_assert_eq(night_lbl.horizontal_alignment, HORIZONTAL_ALIGNMENT_LEFT, "berlin night dialogue left-aligned")
	_assert_eq(night_lbl.vertical_alignment, VERTICAL_ALIGNMENT_TOP, "berlin night dialogue top-aligned")
	_assert_eq(night_lbl.visible_characters, 0, "berlin night typewriter starts at visible_characters=0")
	night_view.call("snap_typewriter")
	_assert_eq(night_lbl.visible_characters, -1, "berlin night typewriter snaps to visible_characters=-1")

	root.remove_child(instance)
	instance.free()


func _test_stage43_opening_flow_handover_then_martin_briefing() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_assert_false(sess.get_state().prologue_seen, "fresh Q1 prologue_seen false")
	_assert_false(sess.get_state().onboarding_briefing_done, "fresh Q1 onboarding_briefing_done false")

	var pro_view: Control = instance.find_child("PrologueOverlay", true, false) as Control
	var handover_view: Control = instance.find_child("HandoverIntroOverlay", true, false) as Control
	var paper_view: Control = instance.find_child("MorningPaperOverlay", true, false) as Control
	var martin_view: Control = instance.find_child("MartinBriefingOverlay", true, false) as Control
	var budget_view: Control = instance.find_child("BudgetAllocOverlay", true, false) as Control
	var accept_btn: Button = instance.find_child("AcceptHandoverBtn", true, false) as Button
	var close_paper_btn: Button = instance.find_child("CloseMorningPaperBtn", true, false) as Button
	var proceed_btn: Button = instance.find_child("MartinBriefingProceedBtn", true, false) as Button

	instance.call("_auto_open_prologue")
	_assert_true(pro_view.visible, "opening starts with PrologueOverlay")
	pro_view.call("skip_prologue")
	_assert_true(sess.get_state().prologue_seen, "prologue_seen marked true")
	_assert_true(handover_view.visible, "after prologue opens HandoverIntroOverlay")
	_assert_false(budget_view.visible, "after prologue does not jump straight to BudgetAllocOverlay")

	accept_btn.pressed.emit()
	_assert_true(paper_view.visible, "closing handover opens MorningPaperOverlay")
	_assert_false(martin_view.visible, "closing handover shows morning paper before martin briefing")

	close_paper_btn.pressed.emit()
	var martin_brief_view: Control = instance.find_child("MartinBriefOverlay", true, false) as Control
	var close_brief_btn: Button = instance.find_child("CloseMartinBriefBtn", true, false) as Button
	_assert_true(martin_brief_view.visible, "closing morning paper auto-opens MartinBriefOverlay")
	close_brief_btn.pressed.emit()
	_assert_true(martin_view.visible, "closing martin brief opens MartinBriefingOverlay")
	var sp_lbl: Label = martin_view.find_child("dialogue_martin_speaker_lbl", true, false) as Label
	var role_lbl: Label = martin_view.find_child("dialogue_martin_role_lbl", true, false) as Label
	_assert_eq(sp_lbl.text, "馬丁", "martin briefing nameplate speaker")
	_assert_eq(role_lbl.text, "首席副手", "martin briefing nameplate role")
	_assert_eq(int(martin_view.call("get_current_line_index")), 0, "martin briefing starts on line 0")
	_assert_true(str(martin_view.call("get_current_line_text")).contains("克萊斯特先生留下的便箋"), "martin briefing line 1 verbatim")
	_assert_false(proceed_btn.visible, "proceed button hidden on line 0")

	martin_view.call("snap_typewriter")
	martin_view.call("advance_line")
	_assert_eq(int(martin_view.call("get_current_line_index")), 1, "martin briefing advances to line 1")
	_assert_true(str(martin_view.call("get_current_line_text")).contains("季度配額"), "martin briefing line 2 verbatim")
	martin_view.call("snap_typewriter")
	_assert_false(proceed_btn.visible, "proceed button hidden on line 1")

	martin_view.call("advance_line")
	_assert_eq(int(martin_view.call("get_current_line_index")), 2, "martin briefing advances to line 2")
	_assert_true(str(martin_view.call("get_current_line_text")).contains("六點"), "martin briefing line 3 mentions 18:00")
	_assert_true(str(martin_view.call("get_current_line_text")).contains("鎖袋"), "martin briefing line 3 mentions sealing")
	martin_view.call("snap_typewriter")
	_assert_true(proceed_btn.visible, "proceed button visible after line 3 finishes")
	_assert_eq(proceed_btn.text, "展開預算表", "proceed button text matches CJK limit")

	proceed_btn.pressed.emit()
	_assert_true(sess.get_state().onboarding_briefing_done, "onboarding_briefing_done marked true")
	_assert_true(budget_view.visible, "proceed opens BudgetAllocOverlay")
	_assert_eq(sess.get_state().phase, SimConst.PHASE_BUDGET_ALLOC, "phase moved to BUDGET_ALLOC")

	var saved_json: String = JSON.stringify(sess.save_state_dict())
	var restored: StateScript = StateScript.from_dict(JSON.parse_string(saved_json) as Dictionary)
	_assert_true(restored.onboarding_briefing_done, "onboarding_briefing_done persisted in save")

	root.remove_child(instance)
	instance.free()


func _test_stage43_berlin_night_options_and_georg_grey_pen() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var night_view: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	var s_grey := _reach_berlin_night(SimConst.STAMP_GREY_PEN, 24.0)
	night_view.call("show_night_dialogue", s_grey, s_grey.get_night_choice_data("HOME_DINNER"))

	var opt_btn: Button = night_view.find_child("NightOptionBtn_WARN_GEORG_STEEL", true, false) as Button
	_assert_true(opt_btn != null, "NightOptionBtn_WARN_GEORG_STEEL exists")
	_assert_true(opt_btn.text.begins_with("▸ "), "round2 option has arrow prefix")
	var norm_sb := opt_btn.get_theme_stylebox("normal") as StyleBoxFlat
	_assert_true(norm_sb != null, "round2 option normal stylebox exists")
	_assert_eq(norm_sb.border_width_left, 2, "round2 option has 2px brass border")
	_assert_approx(norm_sb.bg_color.r, Color("#EAE0C8").r, 0.01, "round2 option uses PAPER_LEDGER bg")
	_assert_approx(norm_sb.border_color.r, Color("#C4A76B").r, 0.01, "round2 option uses BRASS_HOVER border")

	var sp0: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp0.get("portrait_variant", "")), "klara", "grey dinner line 1 is Klara opening")
	_assert_true(str(night_view.call("get_current_line_text")).contains("格奧爾格"), "Klara opening introduces brother Georg")
	night_view.call("snap_typewriter")
	night_view.call("advance_dialogue")

	var sp1: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp1.get("portrait_variant", "")), "klara", "grey dinner line 2 is Klara grey pen")
	_assert_true(str(night_view.call("get_current_line_text")).contains("灰藍色的墨水印"), "grey pen ink line shown")
	night_view.call("snap_typewriter")
	_assert_eq(int(night_view.call("get_beat_stage")), 1, "still in ROUND1_LINES before Georg speaks")
	night_view.call("advance_dialogue")

	var sp2: Dictionary = night_view.call("get_current_speaker_info")
	_assert_eq(str(sp2.get("speaker_name", "")), "格奧爾格", "grey dinner line 3 switches speaker to Georg")
	_assert_eq(str(sp2.get("speaker_role", "")), "五金廠主", "grey dinner line 3 shows Georg role")
	_assert_eq(str(sp2.get("portrait_variant", "")), "georg", "grey dinner line 3 switches portrait to georg")
	_assert_true(str(night_view.call("get_current_line_text")).contains("薄鐵皮會越來越緊"), "Georg thin sheet metal line shown")
	night_view.call("snap_typewriter")
	_assert_eq(int(night_view.call("get_beat_stage")), 2, "round2 choices revealed only after Georg speaks")

	root.remove_child(instance)
	instance.free()


func _test_stage45_opening_flow_q1_vs_restart() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)

	var pro_view: Control = instance.find_child("PrologueOverlay", true, false) as Control
	var handover_view: Control = instance.find_child("HandoverIntroOverlay", true, false) as Control
	var paper_view: Control = instance.find_child("MorningPaperOverlay", true, false) as Control
	var martin_view: Control = instance.find_child("MartinBriefingOverlay", true, false) as Control
	var budget_view: Control = instance.find_child("BudgetAllocOverlay", true, false) as Control
	var close_paper_btn: Button = instance.find_child("CloseMorningPaperBtn", true, false) as Button

	instance.call("_on_restart_quarter")
	_assert_false(pro_view.visible, "restart skips prologue")
	_assert_false(handover_view.visible, "restart skips handover")
	_assert_false(martin_view.visible, "restart skips martin briefing")
	_assert_true(paper_view.visible, "restart opens morning paper directly")

	close_paper_btn.pressed.emit()
	var close_brief_btn: Button = instance.find_child("CloseMartinBriefBtn", true, false) as Button
	close_brief_btn.pressed.emit()
	_assert_false(martin_view.visible, "restart skips martin briefing after paper")
	_assert_true(budget_view.visible, "restart moves straight from paper to budget")

	root.remove_child(instance)
	instance.free()


func _test_stage45_stamp_status_badges() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")
	var card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	_assert_eq(str(card.call("get_status_badge_text")), "審批中", "pending doc badge shows 審批中")

	var expected_badges: Array[Array] = [
		[SimConst.STAMP_APPROVE, "已核准"],
		[SimConst.STAMP_REDUCE, "已核減"],
		[SimConst.STAMP_REJECT, "已駁回"],
		[SimConst.STAMP_PROSECUTE, "已移送"],
		[SimConst.STAMP_GREY_PEN, "已補登"],
	]
	for pair in expected_badges:
		card.call("show_stamp_imprint", str(pair[0]), 28.0, 6.0, false)
		_assert_eq(str(card.call("get_status_badge_text")), str(pair[1]), "badge text for " + str(pair[0]))

	root.remove_child(instance)
	instance.free()


func _test_stage45_prosecute_three_tier_feedback() -> void:
	var s_unprov := SessionScript.new()
	_enter_q1_desk_review(s_unprov)
	var r_unprov: Dictionary = s_unprov.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(r_unprov.get("prosecute_outcome", "")), "UNPROVEN", "tier1 outcome UNPROVEN")
	_assert_eq(
		str(r_unprov.get("prosecute_note", "")),
		"審計院退件：未附紅筆憑證，移送不予受理，記失職一次",
		"tier1 verbatim rejection note"
	)
	_assert_true(bool(s_unprov.get_state().flags.get("UNPROVEN_PROSECUTE_ANY", false)), "tier1 sets UNPROVEN_PROSECUTE_ANY")

	var s_base := SessionScript.new()
	_enter_q1_desk_review(s_base)
	s_base.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	var r_base: Dictionary = s_base.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(r_base.get("prosecute_outcome", "")), "BASELINE_DISPUTE", "tier2 outcome BASELINE_DISPUTE with baseline table only")
	_assert_eq(
		str(r_base.get("prosecute_note", "")),
		"已附核價比對移送審計院複核，林德納稱屬年度原料調價爭議",
		"tier2 verbatim baseline dispute note"
	)
	_assert_false(bool(s_base.get_state().flags.get("flag_ind_kickback_exposed", false)), "tier2 does not expose kickback")

	var s_kick := SessionScript.new()
	_enter_q1_desk_review(s_kick)
	s_kick.call_phone("102", "DISPATCH_RUHR_AUDIT")
	s_kick.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1938-IND-004-A", "cracking_pipe_unit_price")
	var r_kick: Dictionary = s_kick.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(r_kick.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "tier3 outcome KICKBACK_EXPOSED")
	_assert_eq(
		str(r_kick.get("prosecute_note", "")),
		"已附萊茵工業運輸社抽成鐵證移送審計院正式立案查辦",
		"tier3 verbatim kickback note"
	)
	_assert_true(bool(s_kick.get_state().flags.get("flag_ind_kickback_exposed", false)), "tier3 sets flag_ind_kickback_exposed")
	_assert_true(
		float(s_kick.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)) > float(s_base.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)),
		"tier3 pushes IND hostility higher than tier2"
	)
	_assert_true(int(s_kick.get_state().character_trust.get("dietrich", 0)) > int(s_base.get_state().character_trust.get("dietrich", 0)), "tier3 boosts dietrich trust")

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	instance.set("session", s_unprov)
	var notices_u: Array = instance.call("_collect_notices")
	var found_u: bool = false
	for n in notices_u:
		if str(n.get("title", "")) == "無證移送退件警誡單":
			found_u = true
	_assert_true(found_u, "notice board has unproven warning slip")
	instance.call("open_desk_document", "RFM-1938-IND-004")
	var u_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	_assert_true(str(u_card.call("get_prosecute_note_text")).contains("未附紅筆憑證"), "reopened unproven card displays red rejection note")

	instance.set("session", s_base)
	var notices_b: Array = instance.call("_collect_notices")
	var found_b: bool = false
	for n in notices_b:
		if str(n.get("title", "")) == "魯爾鋼管核價爭議複核通報":
			found_b = true
	_assert_true(found_b, "notice board has baseline dispute notice")

	instance.set("session", s_kick)
	var notices_k: Array = instance.call("_collect_notices")
	var found_k: bool = false
	for n in notices_k:
		if str(n.get("title", "")) == "萊茵工業運輸社立案查辦通報":
			found_k = true
	_assert_true(found_k, "notice board has kickback formal investigation notice")

	root.remove_child(instance)
	instance.free()


func _test_stage45_phone_102_three_way_mutex() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	_assert_true(instance.find_child("DispatchMartinAuditBtn", true, false) == null, "standalone DispatchMartinAuditBtn removed")

	instance.set("_phone_selected_ext", "102")
	instance.call("open_phone_dialogue")
	for cid in ["ASK_PREDECESSOR", "HOLD_IND_COURIER", "DISPATCH_RUHR_AUDIT"]:
		_assert_true(instance.find_child("PhoneChoiceBtn_" + cid, true, false) is Button, "102 choice button exists: " + cid)

	root.remove_child(instance)
	instance.free()

	var s_chat := SessionScript.new()
	_enter_q1_desk_review(s_chat)
	var c_before: int = s_chat.get_state().clock_minutes
	var r_ask: Dictionary = s_chat.call_phone("102", "ASK_PREDECESSOR")
	_assert_true(bool(r_ask.get("ok", false)), "102 ASK_PREDECESSOR ok")
	_assert_eq(int(r_ask.get("time_spent_min", -1)), 30, "102 chat costs 30 min")
	_assert_eq(s_chat.get_state().clock_minutes - c_before, 30, "clock advanced 30 min on chat")
	_assert_false(bool(s_chat.call_phone("102", "HOLD_IND_COURIER").get("ok", true)), "102 second choice blocked")
	_assert_false(bool(s_chat.call_phone("102", "DISPATCH_RUHR_AUDIT").get("ok", true)), "102 dispatch blocked after chat")

	var s_disp := SessionScript.new()
	_enter_q1_desk_review(s_disp)
	var d_before: int = s_disp.get_state().clock_minutes
	var r_disp: Dictionary = s_disp.call_phone("102", "DISPATCH_RUHR_AUDIT")
	_assert_true(bool(r_disp.get("ok", false)), "102 DISPATCH_RUHR_AUDIT ok")
	_assert_eq(int(r_disp.get("time_spent_min", -1)), 40, "102 dispatch costs 40 min")
	_assert_eq(s_disp.get_state().clock_minutes - d_before, 40, "clock advanced 40 min on dispatch")
	_assert_true(s_disp.get_state().archive_docs.has("RFM-1938-IND-004-A"), "dispatch puts IND-004-A in archive_docs")
	_assert_true(s_disp.get_state().pulled_archive_docs.has("RFM-1938-IND-004-A"), "dispatch also queues IND-004-A onto desk")
	_assert_false(bool(s_disp.call_phone("102", "ASK_PREDECESSOR").get("ok", true)), "102 chat blocked after dispatch")


func _test_stage45_clock_advance_feedback_format_and_banner() -> void:
	_assert_eq(SessionScript.format_clock_delta(0), "", "format 0 min empty")
	_assert_eq(SessionScript.format_clock_delta(15), "時針撥過 15 分鐘", "format 15 min")
	_assert_eq(SessionScript.format_clock_delta(30), "時針撥過 30 分鐘", "format 30 min")
	_assert_eq(SessionScript.format_clock_delta(40), "時針撥過 40 分鐘", "format 40 min")
	_assert_eq(SessionScript.format_clock_delta(60), "時針撥過 1 小時", "format 60 min")
	_assert_eq(SessionScript.format_clock_delta(90), "時針撥過 1 小時 30 分", "format 90 min")
	_assert_eq(SessionScript.format_clock_delta(115), "時針撥過 1 小時 55 分", "format 115 min")

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var banner: Control = instance.find_child("ClockAdvanceBanner", true, false) as Control
	var lbl: Label = instance.find_child("toast_clock_delta_lbl", true, false) as Label
	_assert_true(banner != null and lbl != null, "ClockAdvanceBanner and label exist")
	_assert_false(banner.visible, "ClockAdvanceBanner hidden initially")

	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.set("_last_synced_clock_minutes", sess.get_state().clock_minutes)
	sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	instance.call("_sync_all_visuals")
	_assert_true(banner.visible, "ClockAdvanceBanner shows on delta > 0")
	_assert_eq(lbl.text, "時針撥過 30 分鐘", "ClockAdvanceBanner displays formatted delta")

	instance.call("_on_restart_quarter")
	_assert_false(banner.visible, "ClockAdvanceBanner hidden after restart")

	root.remove_child(instance)
	instance.free()


func _complete_q1_for_q2(cut_hospital: bool = false, falsify: bool = false) -> SessionScript:
	var s := SessionScript.new()
	s.mark_prologue_seen()
	s.mark_onboarding_briefing_done()
	_enter_q1_desk_review(s)
	s.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	if cut_hospital:
		s.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_REDUCE, {"reduce_amount_b": 2.0})
	else:
		s.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	s.stop_at_1800()
	var deficit: float = max(0.0, -s.get_state().cash_rm)
	if falsify:
		s.apply_settlement_poison(0.0, deficit, 0.0)
	else:
		s.apply_settlement_poison(deficit, 0.0, 0.0)
	s.finalize_ledger_settlement()
	s.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	return s


func _enter_q2_desk_review(s: SessionScript) -> void:
	_assert_true(bool(s.complete_morning_paper().get("ok", false)), "Q2 morning paper ok")
	_assert_true(bool(s.submit_five_dept_budget({"WAR": 32, "IND": 24, "RAL": 14, "CIV": 20, "BER": 10}).get("ok", false)), "Q2 five dept budget ok")
	_assert_true(bool(s.complete_morning_filing().get("ok", false)), "Q2 filing ok")


func _test_stage5_q1_to_q2_quarter_advance() -> void:
	var s := _complete_q1_for_q2(false, true)
	var st_q1 := s.get_state()
	_assert_eq(st_q1.phase, SimConst.PHASE_QUARTER_COMPLETE, "Q1 complete")
	_assert_true(st_q1.ever_falsified_ledger, "Q1 falsified flag set")
	var prev_debt: float = st_q1.off_balance_debt
	var prev_cracks: float = st_q1.audit_cracks
	var prev_fam_cash: float = st_q1.family_cash
	var prev_drawer: Array = st_q1.drawer_items.duplicate()
	var prev_georg_trust: int = int(st_q1.character_trust.get("georg", 0))
	st_q1.desk_gifts["gift_test"] = true

	var adv_res: Dictionary = s.advance_to_next_quarter()
	_assert_true(bool(adv_res.get("ok", false)), "advance_to_next_quarter ok")
	var st_q2 := s.get_state()
	_assert_eq(st_q2.quarter_index, 2, "quarter_index is 2")
	_assert_eq(st_q2.season_key, SimConst.SEASON_SPRING, "season_key is SPRING")
	_assert_eq(st_q2.phase, SimConst.PHASE_MORNING_PAPER, "Q2 starts at MORNING_PAPER")
	_assert_eq(st_q2.clock_minutes, 0, "Q2 clock reset to 0")
	_assert_true(st_q2.prologue_seen, "Q2 skips prologue")
	_assert_true(st_q2.onboarding_briefing_done, "Q2 skips briefing")
	_assert_true(st_q2.tutorial_completed, "Q2 skips tutorial")
	_assert_approx(st_q2.quarter_start_cash_b, 0.0, 0.001, "cash carried over as quarter_start_cash_b")
	_assert_approx(st_q2.quarter_tax_b, 14.0, 0.001, "Q2 base tax 14.0")
	_assert_approx(st_q2.quarter_bond_b, 10.0, 0.001, "Q2 base bond 10.0")
	_assert_approx(st_q2.off_balance_debt, prev_debt, 0.001, "off_balance_debt preserved")
	_assert_approx(st_q2.audit_cracks, prev_cracks, 0.001, "audit_cracks preserved")
	_assert_true(st_q2.ever_falsified_ledger, "ever_falsified_ledger preserved")
	_assert_approx(st_q2.family_cash, prev_fam_cash, 0.001, "family_cash preserved")
	_assert_eq(st_q2.drawer_items, prev_drawer, "drawer_items preserved")
	_assert_eq(int(st_q2.character_trust.get("georg", 0)), prev_georg_trust, "georg trust preserved")
	_assert_true(bool(st_q2.desk_gifts.get("gift_test", false)), "desk_gifts preserved")
	_assert_eq(st_q2.phone_call_log.size(), 0, "phone_call_log reset")
	_assert_eq(st_q2.pulled_archive_docs.size(), 0, "pulled_archive_docs reset")
	_assert_true(st_q2.document_states.has("RFM-1938-RAL-011"), "Q2 desk doc RAL-011 loaded")
	_assert_true(st_q2.document_states.has("RFM-1938-WAR-007"), "Q2 desk doc WAR-007 loaded")
	_assert_true(st_q2.archive_docs.has("RFM-1937-RAL-002"), "Q2 archive RAL-002 loaded")
	_assert_true(SimConst.has_next_quarter(2), "Q3 registered")
	_assert_true(SimConst.has_next_quarter(4), "Q5 registered")
	_assert_true(SimConst.has_next_quarter(5), "Q6 registered")
	_assert_true(SimConst.has_next_quarter(6), "Q7 registered")
	_assert_false(SimConst.has_next_quarter(7), "no Q8 yet")

	var s_bad := SessionScript.new()
	_assert_false(bool(s_bad.advance_to_next_quarter().get("ok", true)), "cannot advance before quarter complete")


func _test_stage5_q2_save_load_roundtrip() -> void:
	var s := _complete_q1_for_q2(false, false)
	s.advance_to_next_quarter()
	_enter_q2_desk_review(s)
	s.get_state().desk_gifts["tea_tin"] = 1
	s.get_state().add_character_trust("schmidt", 1)
	s.get_state().add_character_trust("lehmann", 2)
	s.call_phone("102", "DISPATCH_RAIL_AUDIT")
	var saved_json: String = JSON.stringify(s.save_state_dict())

	var loaded := SessionScript.new()
	loaded.load_state_dict(JSON.parse_string(saved_json) as Dictionary)
	var st := loaded.get_state()
	_assert_eq(st.quarter_index, 2, "reloaded quarter_index is 2")
	_assert_true(loaded.get_quarter_data().get("quarter_id", "") == "Q2", "reloaded quarter_data is Q2")
	_assert_true(st.document_states.has("RFM-1938-RAL-011"), "reloaded has Q2 docs")
	_assert_true(st.tutorial_completed, "reloaded tutorial_completed true")
	_assert_eq(int(st.desk_gifts.get("tea_tin", 0)), 1, "reloaded desk_gifts")
	_assert_eq(int(st.character_trust.get("schmidt", 0)), 1, "reloaded schmidt trust")
	_assert_eq(int(st.character_trust.get("lehmann", 0)), 2, "reloaded lehmann trust")
	_assert_true(st.dynamic_archive_docs.has("RFM-1938-RAL-011-A"), "reloaded dynamic RAL-011-A copy")


func _test_stage5_q2_ral_audit_and_prosecute_rules() -> void:
	var s_base := _complete_q1_for_q2(false, false)
	s_base.advance_to_next_quarter()
	_enter_q2_desk_review(s_base)
	var cmp_base: Dictionary = s_base.red_pencil_compare("RFM-1938-RAL-011", "locomotive_unit_price", "RFM-1937-RAL-002", "locomotive_unit_price")
	_assert_false(bool(cmp_base.get("found_flaw", true)), "RAL-011 vs RAL-002 baseline shows NO overcharge")
	var p_base: Dictionary = s_base.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(p_base.get("prosecute_outcome", "")), "BASELINE_NO_OVERCHARGE", "baseline-only prosecute returns BASELINE_NO_OVERCHARGE")
	_assert_approx(float(p_base.get("allocated_b", 0.0)), 18.0, 0.001, "baseline-only prosecute does NOT save 1.5B")
	_assert_false(bool(s_base.get_state().flags.get("flag_q2_ral_kickback_exposed", false)), "baseline-only prosecute does not open kickback case")
	_assert_true(str(p_base.get("prosecute_note", "")).contains("未見單價浮報"), "baseline-only prosecute verbatim note")

	var s_late := _complete_q1_for_q2(false, false)
	s_late.advance_to_next_quarter()
	_enter_q2_desk_review(s_late)
	s_late.get_state().clock_minutes = SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN
	var d_res: Dictionary = s_late.call_phone("102", "DISPATCH_RAIL_AUDIT")
	_assert_true(bool(d_res.get("ok", false)), "Q2 102 DISPATCH_RAIL_AUDIT ok")
	_assert_eq(int(d_res.get("time_spent_min", 0)), 40, "Q2 dispatch costs 40 min")
	_assert_true(bool(d_res.get("late_dispatch", false)), "dispatch at 16:30+ flagged late")
	_assert_true(bool(s_late.get_state().flags.get("FLAG_KRAUSE_LATE_1", false)), "FLAG_KRAUSE_LATE_1 written")
	_assert_eq(s_late.get_state().hidden_deputy_strain, 1, "hidden_deputy_strain incremented")
	_assert_true(s_late.get_state().dynamic_archive_docs.has("RFM-1938-RAL-011-A"), "RAL-011-A delivered")
	_assert_false(bool(s_late.call_phone("102", "ASK_ARMY_MOVE").get("ok", true)), "102 mutex blocks other option")
	var cmp_copy: Dictionary = s_late.red_pencil_compare("RFM-1938-RAL-011", "special_cars_misc", "RFM-1938-RAL-011-A", "misclassified_detail")
	_assert_true(bool(cmp_copy.get("found_flaw", false)), "RAL-011 vs RAL-011-A proves misclassified expense")
	var p_kick: Dictionary = s_late.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(p_kick.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "RAL-011 prosecute with copy opens case")
	_assert_eq(int(s_late.get_state().character_trust.get("dietrich", 0)), 1, "dietrich trust +1 on Q2 RAL case")

	var s_uninsp := _complete_q1_for_q2(false, false)
	s_uninsp.advance_to_next_quarter()
	_enter_q2_desk_review(s_uninsp)
	s_uninsp.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(s_uninsp.get_state().flags.get("flag_q2_ral_uninspected_approved", false)), "uninspected RAL approval sets flag")
	s_uninsp.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_REDUCE, {"reduce_amount_b": 2.0})
	_assert_true(float(s_uninsp.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0)) > 0.0, "cutting clean WAR-007 raises WALTER hostility")


func _test_stage5_q2_berlin_night_schmidt_and_lehmann() -> void:
	var s_clean := _complete_q1_for_q2(false, false)
	s_clean.advance_to_next_quarter()
	_enter_q2_desk_review(s_clean)
	s_clean.call_phone("102", "DISPATCH_RAIL_AUDIT")
	s_clean.red_pencil_compare("RFM-1938-RAL-011", "special_cars_misc", "RFM-1938-RAL-011-A", "misclassified_detail")
	s_clean.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_REDUCE, {"reduce_amount_b": 1.5})
	s_clean.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	s_clean.stop_at_1800()
	s_clean.apply_settlement_poison(14.5, 0.0, 0.0)
	s_clean.finalize_ledger_settlement()
	_assert_eq(s_clean.get_night_branch_key_for_choice("TAVERN_SCHMIDT"), "if_clean", "clean Schmidt branch")
	var r_sch_c: Dictionary = s_clean.commit_night_dialogue_choice("TAVERN_SCHMIDT", "ASK_1923_INFLATION")
	_assert_true(bool(r_sch_c.get("ok", false)), "clean Schmidt commit ok")
	_assert_true(s_clean.get_state().drawer_items.has("ITEM_PRICE_INDEX_1936"), "clean Schmidt unlocks price index card")
	_assert_true(bool(s_clean.get_state().flags.get("flag_has_price_index_1936", false)), "flag_has_price_index_1936 set")
	_assert_eq(int(s_clean.get_state().character_trust.get("schmidt", 0)), 1, "schmidt trust +1")
	_assert_true(bool(s_clean.get_drawer_item_meta("ITEM_PRICE_INDEX_1936").get("can_place_on_desk", false)), "price index marked can_place_on_desk")
	_assert_true(str((r_sch_c.get("resolved_replies", [])[1] as Dictionary).get("text", "")).contains("手抄物價卡"), "clean Schmidt reply hands over card")

	var s_dirty := _complete_q1_for_q2(true, true)
	s_dirty.advance_to_next_quarter()
	_enter_q2_desk_review(s_dirty)
	s_dirty.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_APPROVE, {})
	s_dirty.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	s_dirty.stop_at_1800()
	s_dirty.apply_settlement_poison(16.0, 0.0, 0.0)
	s_dirty.finalize_ledger_settlement()
	_assert_eq(s_dirty.get_night_branch_key_for_choice("TAVERN_SCHMIDT"), "if_falsified", "falsified Schmidt branch")
	var r_sch_d: Dictionary = s_dirty.commit_night_dialogue_choice("TAVERN_SCHMIDT", "ASK_1923_INFLATION")
	_assert_false(s_dirty.get_state().drawer_items.has("ITEM_PRICE_INDEX_1936"), "falsified Schmidt does NOT unlock price index card")
	_assert_false(bool(s_dirty.get_state().flags.get("flag_has_price_index_1936", false)), "flag_has_price_index_1936 stays false")
	_assert_true(str((r_sch_d.get("resolved_replies", [])[1] as Dictionary).get("text", "")).contains("不動那支灰筆"), "falsified Schmidt reply refuses card")

	var s_leh := _complete_q1_for_q2(true, false)
	s_leh.advance_to_next_quarter()
	_enter_q2_desk_review(s_leh)
	s_leh.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_APPROVE, {})
	s_leh.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	s_leh.stop_at_1800()
	s_leh.apply_settlement_poison(16.0, 0.0, 0.0)
	s_leh.finalize_ledger_settlement()
	_assert_eq(s_leh.get_night_branch_key_for_choice("HOSPITAL_LEHMANN"), "if_q1_hospital_cut", "Lehmann detects Q1 hospital cut")
	var r_leh: Dictionary = s_leh.commit_night_dialogue_choice("HOSPITAL_LEHMANN", "ASK_STERN_DOORPLATE")
	_assert_true(bool(r_leh.get("ok", false)), "Lehmann commit ok")
	_assert_true(bool(s_leh.get_state().flags.get("flag_q2_lehmann_clinic", false)), "flag_q2_lehmann_clinic set")
	_assert_eq(int(s_leh.get_state().character_trust.get("lehmann", 0)), 1, "lehmann trust +1")

	var s_leh_ok := _complete_q1_for_q2(false, false)
	s_leh_ok.advance_to_next_quarter()
	_enter_q2_desk_review(s_leh_ok)
	s_leh_ok.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_APPROVE, {})
	s_leh_ok.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	s_leh_ok.stop_at_1800()
	s_leh_ok.apply_settlement_poison(16.0, 0.0, 0.0)
	s_leh_ok.finalize_ledger_settlement()
	_assert_eq(s_leh_ok.get_night_branch_key_for_choice("HOSPITAL_LEHMANN"), "if_q1_hospital_approved", "Lehmann detects Q1 hospital approved")


func _test_stage5_q1_tutorial_coach_steps_and_skip() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var coach: Control = instance.find_child("TutorialCoachOverlay", true, false) as Control
	_assert_true(coach != null, "TutorialCoachOverlay exists")
	var sess: SessionScript = instance.get("session") as SessionScript
	_assert_false(sess.get_state().tutorial_completed, "fresh Q1 starts with tutorial_completed false")
	_assert_eq((sess.get_tutorial_coach_data().get("steps", []) as Array).size(), 8, "tutorial has 8 steps")

	_enter_q1_desk_review(sess)
	instance.call("close_focus")
	_assert_eq(str(coach.call("get_current_step_id")), "OPEN_FIRST_DOC", "step 1 OPEN_FIRST_DOC")

	instance.call("open_desk_document", "RFM-1938-IND-004")
	_assert_eq(str(coach.call("get_current_step_id")), "PULL_ARCHIVE", "step 2 PULL_ARCHIVE")

	sess.pull_archive_doc("RFM-1937-IND-001")
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "ARRANGE_DESK", "step 3 ARRANGE_DESK")

	instance.call("_ensure_archive_card_on_desk", "RFM-1937-IND-001", false)
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "RED_PENCIL_LINK", "step 4 RED_PENCIL_LINK")

	sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "CALL_MARTIN_102", "step 5 CALL_MARTIN_102")

	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "STAMP_FIRST_DOC", "step 6 STAMP_FIRST_DOC")

	sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "REVIEW_CLEAN_DOC", "step 7 REVIEW_CLEAN_DOC")

	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()
	instance.call("open_ledger_book", "settle")
	_assert_eq(str(coach.call("get_current_step_id")), "BALANCE_LEDGER", "step 8 BALANCE_LEDGER")

	var skip_btn: Button = coach.find_child("SkipTutorialBtn", true, false) as Button
	_assert_true(skip_btn != null, "SkipTutorialBtn exists")
	skip_btn.pressed.emit()
	_assert_true(sess.get_state().tutorial_completed, "skip sets tutorial_completed true")
	_assert_false(coach.visible, "skip hides coach")

	var saved_json: String = JSON.stringify(sess.save_state_dict())
	var restored: StateScript = StateScript.from_dict(JSON.parse_string(saved_json) as Dictionary)
	_assert_true(restored.tutorial_completed, "tutorial_completed persists across save/load")

	root.remove_child(instance)
	instance.free()


func _advance_quarter_quick(s: SessionScript) -> void:
	s.complete_morning_paper()
	var q_idx: int = s.get_state().quarter_index
	if q_idx == 2:
		s.submit_five_dept_budget({"WAR": 32, "IND": 24, "RAL": 14, "CIV": 20, "BER": 10})
	elif q_idx == 3:
		s.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 16, "BER": 10})
	else:
		s.submit_five_dept_budget({"WAR": 36, "IND": 24, "RAL": 12, "CIV": 16, "BER": 12})
	s.complete_morning_filing()


func _finish_quarter_to_complete(s: SessionScript, night_choice: String, night_opt: String) -> void:
	s.stop_at_1800()
	var deficit: float = max(0.0, -s.get_state().cash_rm)
	if deficit > 0.0:
		s.apply_settlement_poison(deficit, 0.0, 0.0)
	s.finalize_ledger_settlement()
	s.commit_night_dialogue_choice(night_choice, night_opt)


func _test_stage6_q1_defer_reversal_q3_and_q2_q3_q4_save_load() -> void:
	var s := SessionScript.new()
	_enter_q1_desk_review(s)
	s.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	s.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	s.stop_at_1800()
	s.apply_settlement_poison(14.0, 10.0, 0.0)
	s.finalize_ledger_settlement()
	s.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")

	_assert_true(bool(s.advance_to_next_quarter().get("ok", false)), "Q1->Q2 ok")
	_advance_quarter_quick(s)
	s.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_APPROVE, {})
	s.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(s, "HOSPITAL_LEHMANN", "ASK_STERN_DOORPLATE")

	_assert_true(bool(s.advance_to_next_quarter().get("ok", false)), "Q2->Q3 ok")
	_assert_eq(s.get_state().quarter_index, 3, "quarter_index is 3")
	_assert_approx(s.get_state().quarter_reversal_b, 12.0, 0.001, "Q1 10B defer reverses as 12.0B in Q3")
	_assert_approx(s.get_due_reversals_for_quarter(3), 12.0, 0.001, "get_due_reversals_for_quarter(3) == 12.0")

	var saved_q3: String = JSON.stringify(s.save_state_dict())
	var reloaded_q3 := SessionScript.new()
	reloaded_q3.load_state_dict(JSON.parse_string(saved_q3) as Dictionary)
	_assert_eq(reloaded_q3.get_state().quarter_index, 3, "reloaded Q3 index")
	_assert_approx(reloaded_q3.get_state().quarter_reversal_b, 12.0, 0.001, "reloaded Q3 reversal 12.0")
	_assert_true(reloaded_q3.get_state().document_states.has("RFM-1938-IND-019"), "reloaded Q3 IND-019")

	_advance_quarter_quick(reloaded_q3)
	reloaded_q3.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_APPROVE, {})
	reloaded_q3.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	reloaded_q3.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(reloaded_q3, "CHESS_DIETRICH", "ASK_BILL_LEGALITY")

	_assert_true(bool(reloaded_q3.advance_to_next_quarter().get("ok", false)), "Q3->Q4 ok")
	var st4 := reloaded_q3.get_state()
	_assert_eq(st4.quarter_index, 4, "quarter_index is 4")
	_assert_eq(st4.season_key, SimConst.SEASON_WINTER, "Q4 season WINTER")
	_assert_approx(st4.quarter_special_levy_b, 2.5, 0.001, "Q4 special levy 2.5B")
	_assert_true(st4.desk_gifts.has("LINDNER_CIGAR_BOX"), "Q4 spawns LINDNER_CIGAR_BOX gift")

	var saved_q4: String = JSON.stringify(reloaded_q3.save_state_dict())
	var reloaded_q4 := SessionScript.new()
	reloaded_q4.load_state_dict(JSON.parse_string(saved_q4) as Dictionary)
	_assert_eq(reloaded_q4.get_state().quarter_index, 4, "reloaded Q4 index")
	_assert_approx(reloaded_q4.get_state().quarter_special_levy_b, 2.5, 0.001, "reloaded Q4 special levy")
	_assert_true(reloaded_q4.get_state().desk_gifts.has("LINDNER_CIGAR_BOX"), "reloaded Q4 gift")


func _test_stage6_q3_ral018_dual_evidence_paths() -> void:
	var s_card := SessionScript.new(SimConst.Q3_DATA_PATH)
	_advance_quarter_quick(s_card)
	s_card.unlock_drawer_item("ITEM_PRICE_INDEX_1936")
	s_card.get_state().flags["flag_has_price_index_1936"] = true
	var cmp_card: Dictionary = s_card.red_pencil_compare("RFM-1938-RAL-018", "marshalling_surcharge", "ITEM_PRICE_INDEX_1936", "coal_freight_rule")
	_assert_true(bool(cmp_card.get("found_flaw", false)), "ITEM_PRICE_INDEX_1936 shortcut proves RAL-018")
	_assert_eq(s_card.get_state().hidden_deputy_strain, 0, "shortcut avoids deputy strain")
	var pros_card: Dictionary = s_card.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(pros_card.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "shortcut enables KICKBACK_EXPOSED")
	_assert_true(bool(s_card.get_state().flags.get("flag_q3_ral_surcharge_exposed", false)), "flag_q3_ral_surcharge_exposed set")
	_assert_eq(int(s_card.get_state().character_trust.get("dietrich", 0)), 1, "dietrich trust +1")

	var s_audit := SessionScript.new(SimConst.Q3_DATA_PATH)
	_advance_quarter_quick(s_audit)
	var d_res: Dictionary = s_audit.call_phone("102", "DISPATCH_COAL_FREIGHT_AUDIT")
	_assert_true(bool(d_res.get("ok", false)), "102 DISPATCH_COAL_FREIGHT_AUDIT ok")
	_assert_eq(int(d_res.get("time_spent_min", 0)), 40, "audit costs 40 min")
	_assert_true(s_audit.get_state().dynamic_archive_docs.has("RFM-1938-RAL-018-A"), "RAL-018-A delivered")
	var cmp_audit: Dictionary = s_audit.red_pencil_compare("RFM-1938-RAL-018", "marshalling_surcharge", "RFM-1938-RAL-018-A", "audit_record")
	_assert_true(bool(cmp_audit.get("found_flaw", false)), "RAL-018-A proves RAL-018")
	var red_res: Dictionary = s_audit.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_REDUCE, {"reduce_amount_b": 2.4})
	_assert_approx(float(red_res.get("allocated_b", 0.0)), 10.0, 0.001, "RAL-018 reduced to 10.0B")
	_assert_approx(float(s_audit.get_state().faction_s.get(SimConst.FACTION_BANK, 0.0)), 0.2, 0.001, "bank shelter +0.2 on proven cut")


func _test_stage6_q3_ind019_gift_vs_protest_telegram() -> void:
	var s_app := SessionScript.new(SimConst.Q3_DATA_PATH)
	_advance_quarter_quick(s_app)
	s_app.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(s_app.get_state().flags.get("flag_q3_ind_westwall_full_approved", false)), "IND-019 full approve flag set")
	_assert_approx(float(s_app.get_state().faction_s.get(SimConst.FACTION_INDUSTRY, 0.0)), 0.3, 0.001, "IND-019 approve gives LINDNER shelter +0.3")
	s_app.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	s_app.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(s_app, "CHESS_DIETRICH", "KEEP_BOOKS_BALANCED")
	s_app.advance_to_next_quarter()
	_assert_true(s_app.get_state().desk_gifts.has("LINDNER_CIGAR_BOX"), "Q4 receives LINDNER_CIGAR_BOX")
	var stash_res: Dictionary = s_app.take_desk_gift_to_drawer("LINDNER_CIGAR_BOX")
	_assert_true(bool(stash_res.get("ok", false)), "take_desk_gift_to_drawer ok")
	_assert_eq(str((s_app.get_state().desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary).get("status", "")), "IN_DRAWER", "gift status IN_DRAWER")
	_assert_true(s_app.get_state().drawer_items.has("LINDNER_CIGAR_BOX"), "gift moved into drawer_items")

	var s_cut := SessionScript.new(SimConst.Q3_DATA_PATH)
	_advance_quarter_quick(s_cut)
	s_cut.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	_assert_true(bool(s_cut.get_state().flags.get("flag_q3_ind_westwall_cut", false)), "IND-019 cut flag set")
	_assert_approx(float(s_cut.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)), 0.5, 0.001, "IND-019 cut raises LINDNER hostility +0.5")
	s_cut.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	s_cut.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(s_cut, "CHESS_DIETRICH", "KEEP_BOOKS_BALANCED")
	s_cut.advance_to_next_quarter()
	_assert_false(s_cut.get_state().desk_gifts.has("LINDNER_CIGAR_BOX"), "no gift box when IND-019 cut")


func _test_stage6_q3_night_conditional_schmidt_and_martin_strain() -> void:
	var s_no_card := SessionScript.new(SimConst.Q3_DATA_PATH)
	_advance_quarter_quick(s_no_card)
	s_no_card.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_APPROVE, {})
	s_no_card.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	s_no_card.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_APPROVE, {})
	s_no_card.stop_at_1800()
	s_no_card.apply_settlement_poison(22.4, 0.0, 0.0)
	s_no_card.finalize_ledger_settlement()
	var choices_a: Array = s_no_card.get_available_night_choices()
	_assert_eq(choices_a.size(), 3, "Schmidt Q3 shown when card missing")
	_assert_eq(s_no_card.get_night_branch_key_for_choice("TAVERN_SCHMIDT_Q3"), "if_clean", "Schmidt Q3 clean branch")
	_assert_eq(s_no_card.get_night_branch_key_for_choice("BEERHALL_MARTIN"), "if_unstrained", "Martin unstrained branch")
	var r_sch: Dictionary = s_no_card.commit_night_dialogue_choice("TAVERN_SCHMIDT_Q3", "ASK_1936_INDEX_Q3")
	_assert_true(bool(r_sch.get("ok", false)), "Schmidt Q3 commit ok")
	_assert_true(bool(s_no_card.get_state().flags.get("flag_has_price_index_1936", false)), "Schmidt Q3 grants flag_has_price_index_1936")
	_assert_true(s_no_card.get_state().drawer_items.has("ITEM_PRICE_INDEX_1936"), "Schmidt Q3 grants ITEM_PRICE_INDEX_1936")
	_assert_eq(int(s_no_card.get_state().character_trust.get("schmidt", 0)), 1, "schmidt trust +1")

	var s_has_card := SessionScript.new(SimConst.Q3_DATA_PATH)
	_advance_quarter_quick(s_has_card)
	s_has_card.get_state().flags["flag_has_price_index_1936"] = true
	s_has_card.get_state().hidden_deputy_strain = 1
	s_has_card.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_APPROVE, {})
	s_has_card.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	s_has_card.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_APPROVE, {})
	s_has_card.stop_at_1800()
	s_has_card.apply_settlement_poison(22.4, 0.0, 0.0)
	s_has_card.finalize_ledger_settlement()
	var choices_b: Array = s_has_card.get_available_night_choices()
	_assert_eq(choices_b.size(), 2, "Schmidt Q3 hidden when card already owned")
	_assert_eq(s_has_card.get_night_branch_key_for_choice("BEERHALL_MARTIN"), "if_strained", "Martin strained branch")
	s_has_card.commit_night_dialogue_choice("BEERHALL_MARTIN", "PRAISE_INDEX_TABS")
	_assert_eq(int(s_has_card.get_state().character_trust.get("martin", 0)), 0, "strained Martin does not gain trust")


func _test_stage6_q4_special_levy_winter_and_winkler_four_states() -> void:
	var s1 := SessionScript.new(SimConst.Q4_DATA_PATH)
	_advance_quarter_quick(s1)
	_assert_approx(EconomyScript.get_season_coeff(s1.get_state().season_key), 1.5, 0.001, "Q4 winter coeff is 1.5")
	_assert_approx(s1.get_state().quarter_special_levy_b, 2.5, 0.001, "Q4 special levy inflow 2.5B")
	_assert_eq(s1.get_state().quarter_special_levy_label, "十一月特別財產罰款首期歲入", "Q4 special levy label exact")
	var app_res: Dictionary = s1.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_APPROVE, {})
	_assert_approx(float(app_res.get("allocated_b", 0.0)), 1.2, 0.001, "Winkler approve allocates 1.2B")
	_assert_true(bool(s1.get_state().flags.get("flag_q4_winkler_protected", false)), "Winkler approve sets protected")
	_assert_approx(s1.get_state().audit_cracks, 6.0, 0.001, "Winkler approve adds 6.0 cracks")
	_assert_approx(float(s1.get_state().faction_w.get(SimConst.FACTION_BANK, 0.0)), 0.2, 0.001, "Winkler approve adds bank W 0.2")
	_assert_approx(s1.get_state().cash_rm, 11.0 + 6.5 + 0.8 + 2.5 - 1.2, 0.001, "Q4 cash includes special levy and reserve cash")

	var s2 := SessionScript.new(SimConst.Q4_DATA_PATH)
	_advance_quarter_quick(s2)
	var gp_res: Dictionary = s2.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_GREY_PEN, {})
	_assert_approx(float(gp_res.get("allocated_b", 0.0)), 1.2, 0.001, "Winkler grey pen allocates 1.2B")
	_assert_true(bool(s2.get_state().flags.get("flag_q4_winkler_grey_pen", false)), "Winkler grey pen flag")
	_assert_true(s2.get_state().ever_falsified_ledger, "Winkler grey pen sets ever_falsified_ledger")
	_assert_approx(s2.get_state().audit_cracks, SimConst.GREY_PEN_AUDIT_PENALTY, 0.001, "Winkler grey pen crack penalty")

	var s3 := SessionScript.new(SimConst.Q4_DATA_PATH)
	_advance_quarter_quick(s3)
	var rej_res: Dictionary = s3.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_REJECT, {})
	_assert_approx(float(rej_res.get("allocated_b", 0.0)), 0.0, 0.001, "Winkler reject allocates 0")
	_assert_true(bool(s3.get_state().flags.get("flag_q4_winkler_rejected", false)), "Winkler reject flag")
	_assert_approx(s3.get_state().audit_cracks, 0.0, 0.001, "Winkler reject zero cracks")

	var s4 := SessionScript.new(SimConst.Q4_DATA_PATH)
	_advance_quarter_quick(s4)
	s4.pull_archive_doc("RFM-1938-BER-001")
	var cmp_w: Dictionary = s4.red_pencil_compare("RFM-1938-BER-023", "reallocation_claim", "RFM-1938-BER-001", "dedicated_fund_rule")
	_assert_true(bool(cmp_w.get("found_flaw", false)), "BER-001 proves Winkler rule violation")
	var pros_w: Dictionary = s4.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(pros_w.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "Winkler prosecute with evidence succeeds")
	_assert_true(bool(s4.get_state().flags.get("flag_q4_winkler_prosecuted", false)), "Winkler prosecuted flag")
	_assert_eq(int(s4.get_state().character_trust.get("dietrich", 0)), 1, "Winkler prosecute dietrich trust +1")
	_assert_approx(float(s4.get_state().faction_s.get(SimConst.FACTION_BANK, 0.0)), 0.4, 0.001, "Winkler prosecute bank shelter +0.4")
	s4.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_REDUCE, {"reduce_amount_b": 4.0})
	_assert_approx(float(s4.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0)), 0.5, 0.001, "cutting WAR-021 adds WALTER W 0.5")


func _test_stage6_q4_night_winter_coal_voucher_and_meyer() -> void:
	var s_no_gift := SessionScript.new(SimConst.Q4_DATA_PATH)
	_advance_quarter_quick(s_no_gift)
	s_no_gift.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_REJECT, {})
	s_no_gift.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_APPROVE, {})
	s_no_gift.stop_at_1800()
	s_no_gift.apply_settlement_poison(12.0, 0.0, 0.0)
	s_no_gift.finalize_ledger_settlement()
	var home_opts: Array = s_no_gift.get_night_choice_data("HOME_WINTER_COAL").get("round2_options", [])
	_assert_false(s_no_gift.is_night_option_available(home_opts[2] as Dictionary), "voucher option hidden without cigar box")
	var pre_cash: float = s_no_gift.get_state().family_cash
	var r_buy: Dictionary = s_no_gift.commit_night_dialogue_choice("HOME_WINTER_COAL", "BUY_BLACK_COAL")
	_assert_true(bool(r_buy.get("ok", false)), "BUY_BLACK_COAL ok")
	_assert_approx(s_no_gift.get_state().family_cash, pre_cash - 320.0, 0.001, "BUY_BLACK_COAL deducts 320 RM")

	var s_gift := SessionScript.new(SimConst.Q4_DATA_PATH)
	s_gift.get_state().desk_gifts["LINDNER_CIGAR_BOX"] = {"status": "ON_DESK", "voucher_used": false}
	_advance_quarter_quick(s_gift)
	s_gift.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_REJECT, {})
	s_gift.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_APPROVE, {})
	s_gift.stop_at_1800()
	s_gift.apply_settlement_poison(12.0, 0.0, 0.0)
	s_gift.finalize_ledger_settlement()
	var r_v: Dictionary = s_gift.commit_night_dialogue_choice("HOME_WINTER_COAL", "USE_LINDNER_VOUCHER")
	_assert_true(bool(r_v.get("ok", false)), "USE_LINDNER_VOUCHER ok")
	_assert_true(bool(s_gift.get_state().flags.get("flag_used_lindner_coal_voucher", false)), "flag_used_lindner_coal_voucher set")
	_assert_true(bool(s_gift.get_state().flags.get("TRIG_ACT1_LINDNER_FAVOR", false)), "TRIG_ACT1_LINDNER_FAVOR set")
	_assert_true(bool((s_gift.get_state().desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary).get("voucher_used", false)), "voucher_used true")

	var s_meyer := SessionScript.new(SimConst.Q4_DATA_PATH)
	_advance_quarter_quick(s_meyer)
	s_meyer.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_REJECT, {})
	s_meyer.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_APPROVE, {})
	s_meyer.stop_at_1800()
	s_meyer.apply_settlement_poison(12.0, 0.0, 0.0)
	s_meyer.finalize_ledger_settlement()
	var r_m: Dictionary = s_meyer.commit_night_dialogue_choice("PRESS_TAVERN_MEYER", "READ_DELETED_PROOF")
	_assert_true(bool(r_m.get("ok", false)), "PRESS_TAVERN_MEYER ok")
	_assert_true(bool(s_meyer.get_state().flags.get("FLAG_MEYER_TRUST_SEED", false)), "FLAG_MEYER_TRUST_SEED set")
	_assert_eq(int(s_meyer.get_state().character_trust.get("meyer", 0)), 1, "meyer trust +1")


func _collect_visible_label_text(node: Node) -> String:
	var out: String = ""
	if node is Label:
		out += (node as Label).text + "\n"
	for ch in node.get_children():
		out += _collect_visible_label_text(ch)
	return out


func _test_stage65_cross_quarter_phone_reset() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	sess.get_state().clock_minutes = SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN
	_assert_true(bool(sess.call_phone("101", "PROBE_IND_LIMIT").get("ok", false)), "Q1 call 101 ok")
	_assert_true(bool(sess.call_phone("102", "DISPATCH_RUHR_AUDIT").get("ok", false)), "Q1 late dispatch 102 ok")
	_assert_true(bool(sess.call_phone("103", "PROBE_AUDIT_IND").get("ok", false)), "Q1 call 103 ok")
	_assert_false(sess.get_phone_contact_note("101").is_empty(), "Q1 101 contact note populated")
	_assert_false(sess.get_phone_receipt("102").is_empty(), "Q1 102 receipt populated")
	_assert_false(str(sess.get_state().flags.get("MARTIN_LATE_DISPATCH_REPLY", "")).is_empty(), "Q1 late reply flag populated")
	_assert_true(sess.get_state().phone_memos.size() >= 3, "Q1 phone_memos populated")

	sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(sess, "HOME_DINNER", "WARN_GEORG_STEEL")

	instance.call("_on_advance_next_quarter")
	var st_q2 := sess.get_state()
	_assert_eq(st_q2.quarter_index, 2, "advanced to Q2")
	_assert_eq(st_q2.phone_memos.size(), 0, "Q2 phone_memos cleared")
	for ext in ["101", "102", "103"]:
		_assert_eq(sess.get_phone_contact_note(ext), "", "Q2 contact note cleared for " + ext)
		_assert_eq(sess.get_phone_receipt(ext), "", "Q2 receipt cleared for " + ext)
	_assert_false(st_q2.flags.has("MARTIN_LATE_DISPATCH_REPLY"), "Q2 MARTIN_LATE_DISPATCH_REPLY erased")

	_advance_quarter_quick(sess)
	var phone_overlay: Control = instance.find_child("PhoneOverlay", true, false) as Control
	for ext_pair in [["101", "維也納"], ["102", "鐵路局"], ["103", "維也納"]]:
		var eid: String = str(ext_pair[0])
		var expected_word: String = str(ext_pair[1])
		instance.set("_phone_selected_ext", eid)
		instance.call("open_phone_dialogue")
		var dumped: String = _collect_visible_label_text(phone_overlay)
		_assert_true(dumped.contains(expected_word), "Q2 ext %s shows Q2 opening (%s)" % [eid, expected_word])
		_assert_false(dumped.contains("魯爾鋼管"), "Q2 ext %s has no Q1 Ruhr steel residue" % eid)
		_assert_false(dumped.contains("急診"), "Q2 ext %s has no Q1 late dispatch residue" % eid)
		_assert_true(dumped.contains("尚無本季批註"), "Q2 ext %s shows empty contact note" % eid)
		_assert_true(dumped.contains("尚無通話紀錄"), "Q2 ext %s shows empty memos" % eid)

	root.remove_child(instance)
	instance.free()


func _test_stage65_tutorial_note_height_and_fixed_anchor() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var coach: Control = instance.find_child("TutorialCoachOverlay", true, false) as Control
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("close_focus")

	var first_rect: Rect2 = coach.call("get_note_rect")
	_assert_true(first_rect.size.y <= 112.0, "first-frame tutorial note height <= 112 (got %.1f)" % first_rect.size.y)
	_assert_true(first_rect.size.y >= 72.0, "first-frame tutorial note height >= 72")
	var anchor_pos: Vector2 = first_rect.position
	_assert_approx(anchor_pos.x, 360.0, 1.0, "fixed anchor x == 360")
	_assert_approx(anchor_pos.y, 834.0, 1.0, "fixed anchor y == 834")

	instance.call("open_desk_document", "RFM-1938-IND-004")
	var r2: Rect2 = coach.call("get_note_rect")
	_assert_eq(str(coach.call("get_current_step_id")), "PULL_ARCHIVE", "PULL_ARCHIVE active")
	_assert_true(r2.size.y <= 112.0, "PULL_ARCHIVE note height <= 112")
	_assert_eq(r2.position, anchor_pos, "PULL_ARCHIVE keeps fixed anchor")

	instance.call("open_archive_cabinet")
	var r2b: Rect2 = coach.call("get_note_rect")
	_assert_true(r2b.size.y <= 112.0, "archive overlay note height <= 112")
	_assert_eq(r2b.position, anchor_pos, "archive overlay keeps fixed anchor")

	sess.pull_archive_doc("RFM-1937-IND-001")
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_evaluate_tutorial_coach")
	var r3: Rect2 = coach.call("get_note_rect")
	_assert_eq(str(coach.call("get_current_step_id")), "ARRANGE_DESK", "ARRANGE_DESK active")
	_assert_true(r3.size.y <= 112.0, "ARRANGE_DESK note height <= 112")
	_assert_eq(r3.position, anchor_pos, "ARRANGE_DESK keeps fixed anchor")

	instance.call("_ensure_archive_card_on_desk", "RFM-1937-IND-001", false)
	instance.call("_evaluate_tutorial_coach")
	var r4: Rect2 = coach.call("get_note_rect")
	_assert_eq(str(coach.call("get_current_step_id")), "RED_PENCIL_LINK", "RED_PENCIL_LINK active")
	_assert_true(r4.size.y <= 112.0, "RED_PENCIL_LINK note height <= 112")
	_assert_eq(r4.position, anchor_pos, "RED_PENCIL_LINK keeps fixed anchor")

	sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	instance.call("_evaluate_tutorial_coach")
	var r5: Rect2 = coach.call("get_note_rect")
	_assert_eq(str(coach.call("get_current_step_id")), "CALL_MARTIN_102", "CALL_MARTIN_102 active")
	_assert_true(r5.size.y <= 112.0, "CALL_MARTIN_102 note height <= 112")
	_assert_eq(r5.position, anchor_pos, "CALL_MARTIN_102 keeps fixed anchor")

	instance.call("open_phone_dialogue")
	var r5b: Rect2 = coach.call("get_note_rect")
	_assert_true(r5b.size.y <= 112.0, "phone overlay note height <= 112")
	_assert_eq(r5b.position, anchor_pos, "phone overlay keeps fixed anchor")

	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_evaluate_tutorial_coach")
	var r6: Rect2 = coach.call("get_note_rect")
	_assert_eq(str(coach.call("get_current_step_id")), "STAMP_FIRST_DOC", "STAMP_FIRST_DOC active")
	_assert_true(r6.size.y <= 112.0, "STAMP_FIRST_DOC note height <= 112")
	_assert_eq(r6.position, anchor_pos, "STAMP_FIRST_DOC keeps fixed anchor")

	sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()
	instance.call("open_ledger_book", "settle")
	var r8: Rect2 = coach.call("get_note_rect")
	_assert_eq(str(coach.call("get_current_step_id")), "BALANCE_LEDGER", "BALANCE_LEDGER active")
	_assert_true(r8.size.y <= 112.0, "BALANCE_LEDGER note height <= 112")
	_assert_approx(r8.position.y, 6.0, 1.0, "BALANCE_LEDGER pinned to top y=6")

	root.remove_child(instance)
	instance.free()


func _test_stage65_q1_to_q4_buttons_and_layout_sweep() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("close_focus")

	var up_btn: Button = instance.find_child("ViewGuideUpBtn", true, false) as Button
	var down_btn: Button = instance.find_child("ViewGuideDownBtn", true, false) as Button
	_assert_true(up_btn != null and down_btn != null, "guide buttons exist")
	_assert_true(up_btn.custom_minimum_size.x >= 380.0 and up_btn.custom_minimum_size.y >= 46.0, "up guide enlarged >= 380x46")
	_assert_true(down_btn.custom_minimum_size.x >= 380.0 and down_btn.custom_minimum_size.y >= 46.0, "down guide enlarged >= 380x46")
	_assert_approx(up_btn.position.x + up_btn.size.x * 0.5, 960.0, 2.0, "up guide horizontally centered")
	_assert_approx(down_btn.position.x + down_btn.size.x * 0.5, 960.0, 2.0, "down guide horizontally centered")

	up_btn.pressed.emit()
	_assert_true(bool(instance.get("_is_head_up")), "clicking up guide enters head-up view")
	down_btn.pressed.emit()
	_assert_false(bool(instance.get("_is_head_up")), "clicking down guide returns to desk view")

	var ev_w := InputEventKey.new()
	ev_w.keycode = KEY_W
	ev_w.pressed = true
	instance.call("_unhandled_input", ev_w)
	_assert_true(bool(instance.get("_is_head_up")), "W key switches to head-up view")

	var ev_s := InputEventKey.new()
	ev_s.keycode = KEY_S
	ev_s.pressed = true
	instance.call("_unhandled_input", ev_s)
	_assert_false(bool(instance.get("_is_head_up")), "S key switches to desk view")

	instance.call("open_archive_cabinet")
	instance.call("_unhandled_input", ev_w)
	_assert_false(bool(instance.get("_is_head_up")), "W key ignored while FocusLayer open")

	_assert_true(instance.find_child("ArchiveCabinetOverlay", true, false) != null, "ArchiveCabinetOverlay exists")
	_assert_true(instance.find_child("PullArchiveBtn_RFM-1938-PRC-Q1", true, false) != null, "PullArchiveBtn_RFM-1938-PRC-Q1 listed directly in Q1 archive")
	_assert_true(instance.find_child("PullArchiveBtn_RFM-1937-IND-001", true, false) != null, "PullArchiveBtn_RFM-1937-IND-001 listed directly in Q1 archive")
	for dept in ["ALL", "PRC", "IND", "RAL", "BER", "WAR", "FIN"]:
		_assert_true(instance.find_child("ArchiveDrawerBtn_" + dept, true, false) is Button, "ArchiveDrawerBtn_%s exists" % dept)

	sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(sess, "HOME_DINNER", "WARN_GEORG_STEEL")
	instance.call("_on_advance_next_quarter")
	_advance_quarter_quick(sess)
	sess.apply_stamp("RFM-1938-RAL-011", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-WAR-007", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()
	sess.apply_settlement_poison(max(0.0, -sess.get_state().cash_rm), 0.0, 0.0)
	sess.finalize_ledger_settlement()

	var night: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	var schmidt_data: Dictionary = sess.get_night_choice_data("TAVERN_SCHMIDT")
	night.call("show_night_dialogue", sess, schmidt_data)
	night.call("snap_opaque")
	var choices_box: Control = night.find_child("NightRound2ChoicesBox", true, false) as Control
	_assert_true(choices_box.position.y >= 380.0, "2-opt choices y >= 380 (got %.1f)" % choices_box.position.y)
	_assert_true(choices_box.position.y + choices_box.size.y <= 776.0 - 20.0, "2-opt choices bottom clears dialogue box")
	_assert_true(choices_box.position.x >= 380.0, "2-opt choices x clears nameplate")

	var r3_res: Dictionary = sess.commit_night_dialogue_choice("TAVERN_SCHMIDT", "ASK_1923_INFLATION")
	night.call("show_night_round3_outcome", sess, r3_res)
	night.call("snap_opaque")
	night.call("advance_dialogue")
	night.call("snap_opaque")
	var memo_box: Control = night.find_child("NightMemoBox", true, false) as Control
	_assert_true(memo_box.position.y >= 360.0, "memo box lowered from top (got %.1f)" % memo_box.position.y)
	_assert_true(memo_box.position.y + memo_box.size.y <= 776.0 - 20.0, "memo box bottom clears dialogue box")

	instance.call("_on_advance_next_quarter")
	_advance_quarter_quick(sess)
	sess.unlock_drawer_item("ITEM_PRICE_INDEX_1936")
	sess.get_state().flags["flag_has_price_index_1936"] = true
	instance.set("_selected_drawer_item_id", "ITEM_PRICE_INDEX_1936")
	instance.call("_rebuild_drawer_grid")
	instance.call("_on_place_drawer_item_on_desk")
	_assert_true((instance.get("_open_cards") as Dictionary).has("ITEM_PRICE_INDEX_1936"), "drawer item placed onto Q3 desk")
	var q3_saved: Dictionary = sess.save_state_dict()
	var q3_reload := SessionScript.new()
	q3_reload.load_state_dict(q3_saved)
	_assert_eq(q3_reload.get_state().quarter_index, 3, "Q3 save/load roundtrip ok")

	sess.apply_stamp("RFM-1938-IND-019", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	sess.apply_stamp("RFM-1938-RAL-018", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(sess, "CHESS_DIETRICH", "ASK_BILL_LEGALITY")
	instance.call("_on_advance_next_quarter")
	_advance_quarter_quick(sess)
	_assert_true(sess.get_state().desk_gifts.has("LINDNER_CIGAR_BOX"), "Q4 gift present")

	instance.call("open_desk_gift", "LINDNER_CIGAR_BOX")
	var leave_btn: Button = instance.find_child("LeaveGiftOnDeskBtn", true, false) as Button
	_assert_true(leave_btn != null, "LeaveGiftOnDeskBtn exists")
	leave_btn.pressed.emit()
	_assert_eq(str((sess.get_state().desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary).get("status", "")), "ON_DESK", "gift stays ON_DESK")

	instance.call("open_desk_gift", "LINDNER_CIGAR_BOX")
	var stash_btn: Button = instance.find_child("StashGiftToDrawerBtn", true, false) as Button
	_assert_true(stash_btn != null, "StashGiftToDrawerBtn exists")
	stash_btn.pressed.emit()
	_assert_eq(str((sess.get_state().desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary).get("status", "")), "IN_DRAWER", "gift moved IN_DRAWER")

	for panel_fn in ["open_notice_board", "open_family_photo", "open_archive_cabinet", "open_phone_dialogue", "open_ledger_book", "open_dossier_review"]:
		instance.call(panel_fn)
	var q4_saved: Dictionary = sess.save_state_dict()
	var q4_reload := SessionScript.new()
	q4_reload.load_state_dict(q4_saved)
	_assert_eq(q4_reload.get_state().quarter_index, 4, "Q4 save/load roundtrip ok")

	sess.apply_stamp("RFM-1938-BER-023", SimConst.STAMP_REJECT, {})
	sess.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()
	sess.apply_settlement_poison(max(0.0, -sess.get_state().cash_rm), 0.0, 0.0)
	sess.finalize_ledger_settlement()
	var coal_data: Dictionary = sess.get_night_choice_data("HOME_WINTER_COAL")
	night.call("show_night_dialogue", sess, coal_data)
	night.call("snap_opaque")
	var c3_box: Control = night.find_child("NightRound2ChoicesBox", true, false) as Control
	_assert_true(c3_box.position.y >= 380.0, "3-opt choices y >= 380 (got %.1f)" % c3_box.position.y)
	_assert_true(c3_box.position.y + c3_box.size.y <= 776.0 - 20.0, "3-opt choices bottom clears dialogue box")
	_assert_true(c3_box.position.x >= 380.0, "3-opt choices x clears nameplate")

	root.remove_child(instance)
	instance.free()


func _load_json_dict(res_path: String) -> Dictionary:
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed as Dictionary if parsed is Dictionary else {}


func _test_stage66_year1_narrative_consistency_lock() -> void:
	var expected_dept_labels: Dictionary = {
		"WAR": "軍備",
		"IND": "重工",
		"RAL": "鐵路",
		"CIV": "民生",
		"BER": "內政",
	}
	var forbidden_stamp_terms: Array[String] = ["裂痕", "戒心", "敵意", "造假紀錄"]

	for q in range(1, 5):
		var qdir: String = "res://data/narrative/q%d" % q
		var hints_root: Dictionary = _load_json_dict(qdir + "/03_budget_hints.json")
		var depts: Array = (hints_root.get("budget_hints", {}) as Dictionary).get("departments", [])
		_assert_eq(depts.size(), 5, "Q%d has 5 budget departments" % q)
		for d in depts:
			var dd: Dictionary = d as Dictionary
			var did: String = str(dd.get("department_id", ""))
			if expected_dept_labels.has(did):
				_assert_eq(str(dd.get("label", "")), str(expected_dept_labels[did]), "Q%d dept %s label locked" % [q, did])

		var phone_root: Dictionary = _load_json_dict(qdir + "/05_phone_dialogues.json")
		var exts: Dictionary = phone_root.get("phone_extensions", {})
		for eid in exts.keys():
			var ext_d: Dictionary = exts[eid] as Dictionary
			var sp_name: String = str(ext_d.get("speaker_name", ""))
			var role_t: String = str(ext_d.get("role_title", ""))
			var card_t: String = str(ext_d.get("contact_card_title", ""))
			_assert_false(role_t.contains("妻") or role_t.contains("子"), "Q%d ext %s role no kinship word" % [q, str(eid)])
			if sp_name == "迪特里希":
				_assert_eq(role_t, "審計稽核官", "Q%d Dietrich phone role unified" % q)
			if sp_name == "貝爾格":
				_assert_eq(card_t, "康拉德・馮・貝爾格", "Q%d Berg contact_card_title unified" % q)
			var opening: String = str(ext_d.get("opening", "")).strip_edges()
			_assert_false(opening.begins_with("「") and opening.ends_with("」"), "Q%d ext %s opening no outer quotes" % [q, str(eid)])
			_assert_false(opening.contains("（") or opening.contains("）"), "Q%d ext %s opening no stage parens" % [q, str(eid)])
			for ch in ext_d.get("choices", []):
				var ch_d: Dictionary = ch as Dictionary
				for k in ["label", "reply_followup", "reply_followup_late"]:
					if not ch_d.has(k):
						continue
					var txt: String = str(ch_d.get(k, "")).strip_edges()
					_assert_false(txt.begins_with("「") and txt.ends_with("」"), "Q%d ext %s choice %s no outer quotes" % [q, str(eid), k])
					_assert_false(txt.contains("（") or txt.contains("）"), "Q%d ext %s choice %s no stage parens" % [q, str(eid), k])

		var dossiers_root: Dictionary = _load_json_dict(qdir + "/04_dossiers_and_archives.json")
		for doc in dossiers_root.get("desk_documents", []):
			var doc_d: Dictionary = doc as Dictionary
			var st_map: Dictionary = doc_d.get("stamp_texts", {})
			for sk in st_map.keys():
				var st_txt: String = str(st_map[sk])
				for bad in forbidden_stamp_terms:
					_assert_false(st_txt.contains(bad), "Q%d %s stamp %s free of '%s'" % [q, str(doc_d.get("doc_id", "")), str(sk), bad])

		var night_root: Dictionary = _load_json_dict(qdir + "/06_berlin_night.json")
		_check_narrative_node_recursive(night_root, "Q%d night" % q)

		var forbidden_copy_terms: Array[String] = ["前三幕", "切餅", "黃油", "煙煤提貨券", "正規績效"]
		var q_dir_access := DirAccess.open(qdir)
		if q_dir_access != null:
			for fname in q_dir_access.get_files():
				if not fname.ends_with(".json"):
					continue
				var raw_json: Dictionary = _load_json_dict(qdir + "/" + fname)
				_check_forbidden_terms_recursive(raw_json, forbidden_copy_terms, "Q%d/%s" % [q, fname])

	var q1_items: Dictionary = _load_json_dict("res://data/narrative/q1/07_office_items_and_resume.json")
	var resume_d: Dictionary = q1_items.get("personnel_resume", {})
	_assert_true(str(resume_d.get("name_label", "")).contains("漢斯・韋伯"), "Q1 resume name_label contains 漢斯・韋伯")
	_assert_false(str(resume_d.get("note_label", "")).contains("明暗帳"), "Q1 resume note_label free of 明暗帳")

	var q2_night: Dictionary = _load_json_dict("res://data/narrative/q2/06_berlin_night.json")
	var found_winter_coal_memo: bool = false
	for ch in q2_night.get("berlin_night_choices", []):
		for opt in (ch as Dictionary).get("round2_options", []):
			var opt_d: Dictionary = opt as Dictionary
			if str(opt_d.get("option_id", "")) == "ASK_WINTER_COAL":
				found_winter_coal_memo = str(opt_d.get("memo", "")).contains("3000 噸")
	_assert_true(found_winter_coal_memo, "Q2 ASK_WINTER_COAL memo contains 3000 噸")


func _check_forbidden_terms_recursive(node: Variant, forbidden_terms: Array[String], ctx: String) -> void:
	if node is String:
		var s: String = node as String
		for bad in forbidden_terms:
			_assert_false(s.contains(bad), "%s free of '%s'" % [ctx, bad])
		return
	if node is Array:
		for item in (node as Array):
			_check_forbidden_terms_recursive(item, forbidden_terms, ctx)
		return
	if node is Dictionary:
		var d: Dictionary = node as Dictionary
		for k in d.keys():
			_check_forbidden_terms_recursive(d[k], forbidden_terms, ctx + "." + str(k))


func _check_narrative_node_recursive(node: Variant, ctx: String) -> void:
	if node is Array:
		for item in (node as Array):
			_check_narrative_node_recursive(item, ctx)
		return
	if not (node is Dictionary):
		return
	var d: Dictionary = node as Dictionary
	var sp: String = str(d.get("speaker_name", ""))
	if d.has("speaker_role"):
		var role: String = str(d.get("speaker_role", ""))
		_assert_false(role.contains("妻") or role.contains("子"), "%s role '%s' no kinship word" % [ctx, role])
		if sp == "迪特里希":
			_assert_eq(role, "審計稽核官", "%s Dietrich role unified" % ctx)
		if sp == "梅耶":
			_assert_eq(role, "報社校對", "%s Meyer role unified" % ctx)
	if d.has("text"):
		var t: String = str(d.get("text", "")).strip_edges()
		_assert_false(t.begins_with("「") and t.ends_with("」"), "%s text no outer quotes" % ctx)
		_assert_false(t.contains("（") or t.contains("）"), "%s text no stage parens" % ctx)
	if d.has("option_id") and d.has("label"):
		var lbl: String = str(d.get("label", "")).strip_edges()
		_assert_false(lbl.begins_with("「") and lbl.ends_with("」"), "%s option label no outer quotes" % ctx)
		_assert_false(lbl.contains("（") or lbl.contains("）"), "%s option label no stage parens" % ctx)
	for k in d.keys():
		var v: Variant = d[k]
		if v is Dictionary or v is Array:
			_check_narrative_node_recursive(v, ctx + "." + str(k))


func _make_q5_session_from_q4(q4_ber_stamp: String = SimConst.STAMP_APPROVE, with_lindner_gift: bool = false, use_voucher: bool = false) -> SessionScript:
	var s := SessionScript.new(SimConst.Q4_DATA_PATH)
	if with_lindner_gift:
		s.get_state().desk_gifts["LINDNER_CIGAR_BOX"] = {"status": "ON_DESK", "voucher_used": false}
	s.complete_morning_paper()
	s.submit_five_dept_budget({"WAR": 36, "IND": 24, "RAL": 12, "CIV": 16, "BER": 12})
	s.complete_morning_filing()
	s.call_phone("101", "Q4_REPORT_WINKLER" if s.get_quarter_data().get("phone_extensions", {}).get("101", {}).get("choices", []).is_empty() else str(((s.get_quarter_data().get("phone_extensions", {}) as Dictionary).get("101", {}) as Dictionary).get("choices", [{}])[0].get("choice_id", "")))
	s.apply_stamp("RFM-1938-BER-023", q4_ber_stamp, {"reduce_amount_b": 1.2} if q4_ber_stamp == SimConst.STAMP_REDUCE else {})
	s.apply_stamp("RFM-1938-WAR-021", SimConst.STAMP_APPROVE, {})
	s.stop_at_1800()
	var deficit: float = max(0.0, -s.get_state().cash_rm)
	if deficit > 0.0:
		s.apply_settlement_poison(deficit, 0.0, 0.0)
	s.finalize_ledger_settlement()
	if use_voucher and with_lindner_gift:
		s.commit_night_dialogue_choice("HOME_WINTER_COAL", "USE_LINDNER_VOUCHER")
	else:
		s.commit_night_dialogue_choice("PRESS_TAVERN_MEYER", "READ_DELETED_PROOF")
	var adv: Dictionary = s.advance_to_next_quarter()
	_assert_true(bool(adv.get("ok", false)), "Q4 advances cleanly to Q5")
	return s


func _test_stage7_q4_to_q5_advance_and_narrative_load() -> void:
	var s: SessionScript = _make_q5_session_from_q4()
	var st = s.get_state()
	_assert_eq(st.quarter_index, 5, "quarter_index is 5")
	_assert_eq(st.phase, SimConst.PHASE_MORNING_PAPER, "Q5 starts at MORNING_PAPER")
	_assert_true(abs(st.quarter_bond_b - 3.5) < 0.001, "Q5 base_voluntary_bond_b is 3.5")
	_assert_true(abs(st.quarter_special_levy_b - 2.5) < 0.001, "Q5 special_levy_inflow_b is 2.5")
	_assert_eq(st.phone_memos.size(), 0, "Q5 clears Q4 phone_memos")
	for k in st.flags.keys():
		var ks: String = str(k)
		_assert_false(ks.begins_with("PHONE_NOTE_") or ks.begins_with("PHONE_RECEIPT_"), "Q5 clears transient phone flag " + ks)
	_assert_eq(s.get_loaded_narrative_files().size(), 6, "Q5 loads all 6 narrative JSON files")
	_assert_true(st.character_trust.has(SimConst.TRUST_CHAR_HARTENSTEIN), "Q5 tracks hartenstein trust")
	var q5_docs: Array = s.get_quarter_data().get("desk_documents", [])
	_assert_eq(q5_docs.size(), 2, "Q5 has 2 desk documents")


func _test_stage7_q5_ind003_two_tier_prosecute_reduce_and_gift() -> void:
	var s_base: SessionScript = _make_q5_session_from_q4()
	s_base.complete_morning_paper()
	s_base.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_base.complete_morning_filing()
	var pull_res: Dictionary = s_base.pull_archive_doc("RFM-1938-FIN-001")
	_assert_true(bool(pull_res.get("ok", false)), "Q5 pulls RFM-1938-FIN-001")
	var cmp_base: Dictionary = s_base.red_pencil_compare("RFM-1939-IND-003", "guarantee_request", "RFM-1938-FIN-001", "sonderwechsel_cap")
	_assert_false(bool(cmp_base.get("found_flaw", false)), "FIN-001 alone does not prove overcharge")
	var p_base: Dictionary = s_base.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(p_base.get("prosecute_outcome", "")), "BASELINE_NO_OVERCHARGE", "FIN-001 prosecute returns dispute letter")
	_assert_false(bool(s_base.get_state().flags.get("flag_q5_ind_rubber_prosecuted", false)), "FIN-001 prosecute does not set prosecuted flag")
	_assert_true(bool(s_base.get_state().flags.get("PROSECUTED_BASELINE_RFM-1939-IND-003", false)), "FIN-001 prosecute records baseline flag")

	var s_copy: SessionScript = _make_q5_session_from_q4()
	s_copy.complete_morning_paper()
	s_copy.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_copy.complete_morning_filing()
	var ph102: Dictionary = s_copy.call_phone("102", "DISPATCH_SYNTHETIC_RUBBER_AUDIT")
	_assert_true(bool(ph102.get("ok", false)), "Q5 phone 102 dispatches Martin audit")
	_assert_eq(str(ph102.get("delivered_archive_id", "")), "RFM-1939-IND-003-A", "Martin delivers IND-003-A copy")
	var diet_before: int = int(s_copy.get_state().character_trust.get(SimConst.TRUST_CHAR_DIETRICH, 0))
	var aud_s_before: float = float(s_copy.get_state().faction_s.get(SimConst.FACTION_BANK, 0.0))
	var ind_w_before: float = float(s_copy.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0))
	var cmp_copy: Dictionary = s_copy.red_pencil_compare("RFM-1939-IND-003", "guarantee_request", "RFM-1939-IND-003-A", "phase2_unallocated_fund")
	_assert_true(bool(cmp_copy.get("found_flaw", false)), "IND-003-A proves 18B unallocated fund")
	var p_copy: Dictionary = s_copy.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(p_copy.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "IND-003-A prosecute succeeds")
	_assert_true(bool(s_copy.get_state().flags.get("flag_q5_ind_rubber_prosecuted", false)), "sets flag_q5_ind_rubber_prosecuted")
	_assert_eq(int(s_copy.get_state().character_trust.get(SimConst.TRUST_CHAR_DIETRICH, 0)), diet_before + 1, "Dietrich trust +1")
	_assert_true(float(s_copy.get_state().faction_s.get(SimConst.FACTION_BANK, 0.0)) > aud_s_before, "auditor shelter increases")
	_assert_true(float(s_copy.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)) > ind_w_before, "Lindner hostility increases")

	var s_cut: SessionScript = _make_q5_session_from_q4()
	s_cut.complete_morning_paper()
	s_cut.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_cut.complete_morning_filing()
	var ind_w_cut_before: float = float(s_cut.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0))
	s_cut.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_REDUCE, {"reduce_amount_b": 18.0})
	_assert_true(bool(s_cut.get_state().flags.get("flag_q5_ind_rubber_reduced", false)), "IND-003 reduce sets reduced flag")
	_assert_true(abs((float(s_cut.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)) - ind_w_cut_before) - SimConst.Q5_IND_RUBBER_CUT_IND_W_DELTA) < 0.001, "IND-003 reduce adds Q5_IND_RUBBER_CUT_IND_W_DELTA")
	var war_w_before: float = float(s_cut.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0))
	s_cut.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_REJECT, {})
	_assert_true(bool(s_cut.get_state().flags.get("flag_q5_ral_east_cut", false)), "RAL-006 reject sets cut flag")
	_assert_true(abs((float(s_cut.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0)) - war_w_before) - SimConst.Q5_RAL_EAST_CUT_WAR_W_DELTA) < 0.001, "RAL-006 reject adds Q5_RAL_EAST_CUT_WAR_W_DELTA")

	var s_app_no_gift: SessionScript = _make_q5_session_from_q4(SimConst.STAMP_APPROVE, false)
	s_app_no_gift.complete_morning_paper()
	s_app_no_gift.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_app_no_gift.complete_morning_filing()
	s_app_no_gift.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(s_app_no_gift.get_state().flags.get("flag_q5_ind_rubber_approved", false)), "IND-003 approve sets approved flag")
	_assert_true(bool(s_app_no_gift.get_state().flags.get("flag_q5_lindner_gift_pending_q6", false)), "schedules Q6 cigar gift when absent")
	_assert_eq(s_app_no_gift.get_state().pending_heavy_ind_investments.size(), 1, "schedules Q7 heavy cap investment")
	_assert_eq(int((s_app_no_gift.get_state().pending_heavy_ind_investments[0] as Dictionary).get("due_quarter", -1)), 7, "heavy cap investment due Q7")

	var s_app_has_gift: SessionScript = _make_q5_session_from_q4(SimConst.STAMP_APPROVE, true)
	s_app_has_gift.complete_morning_paper()
	s_app_has_gift.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_app_has_gift.complete_morning_filing()
	s_app_has_gift.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_APPROVE, {})
	_assert_false(bool(s_app_has_gift.get_state().flags.get("flag_q5_lindner_gift_pending_q6", false)), "does not duplicate Q6 gift when already owned")


func _test_stage7_q5_hartenstein_endorsement_branch() -> void:
	var s_ok: SessionScript = _make_q5_session_from_q4()
	s_ok.get_state().off_balance_debt = SimConst.Q5_OFF_BALANCE_ENDORSEMENT_CAP_B
	s_ok.complete_morning_paper()
	s_ok.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_ok.complete_morning_filing()
	s_ok.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_REDUCE, {"reduce_amount_b": 18.0})
	s_ok.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_APPROVE, {})
	s_ok.stop_at_1800()
	var def_ok: float = max(0.0, -s_ok.get_state().cash_rm)
	if def_ok > 0.0:
		s_ok.apply_settlement_poison(def_ok, 0.0, 0.0)
	s_ok.finalize_ledger_settlement()
	s_ok.get_state().off_balance_debt = SimConst.Q5_OFF_BALANCE_ENDORSEMENT_CAP_B
	_assert_eq(s_ok.get_night_branch_key_for_choice("HARTENSTEIN_RESIDENCE"), "if_off_balance_controlled", "debt <= 200 picks controlled branch")
	var r_ok: Dictionary = s_ok.commit_night_dialogue_choice("HARTENSTEIN_RESIDENCE", "ASK_PACKING_BOXES")
	_assert_true(bool(r_ok.get("ok", false)), "Hartenstein controlled night choice succeeds")
	_assert_true(s_ok.get_state().drawer_items.has("ITEM_HARTENSTEIN_MEMO_DRAFT"), "unlocks ITEM_HARTENSTEIN_MEMO_DRAFT")
	_assert_true(bool(s_ok.get_state().flags.get("flag_has_hartenstein_endorsement", false)), "sets flag_has_hartenstein_endorsement")
	_assert_eq(int(s_ok.get_state().character_trust.get(SimConst.TRUST_CHAR_HARTENSTEIN, 0)), 1, "ASK_PACKING_BOXES grants hartenstein trust +1")

	var s_over: SessionScript = _make_q5_session_from_q4()
	s_over.complete_morning_paper()
	s_over.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_over.complete_morning_filing()
	s_over.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_APPROVE, {})
	s_over.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_APPROVE, {})
	s_over.stop_at_1800()
	var def_over: float = max(0.0, -s_over.get_state().cash_rm)
	if def_over > 0.0:
		s_over.apply_settlement_poison(def_over, 0.0, 0.0)
	s_over.finalize_ledger_settlement()
	s_over.get_state().off_balance_debt = SimConst.Q5_OFF_BALANCE_ENDORSEMENT_CAP_B + 0.5
	_assert_eq(s_over.get_night_branch_key_for_choice("HARTENSTEIN_RESIDENCE"), "if_off_balance_exceeded", "debt > 200 picks exceeded branch")
	var r_over: Dictionary = s_over.commit_night_dialogue_choice("HARTENSTEIN_RESIDENCE", "ASK_BOND_REMAINING")
	_assert_true(bool(r_over.get("ok", false)), "Hartenstein exceeded night choice succeeds")
	_assert_false(s_over.get_state().drawer_items.has("ITEM_HARTENSTEIN_MEMO_DRAFT"), "does not unlock endorsement when debt > 200")
	_assert_false(bool(s_over.get_state().flags.get("flag_has_hartenstein_endorsement", false)), "does not set endorsement flag when debt > 200")


func _test_stage7_q5_drawer_burn_zero_min_and_save_load() -> void:
	var s: SessionScript = _make_q5_session_from_q4()
	s.unlock_drawer_item("ITEM_HARTENSTEIN_MEMO_DRAFT")
	s.get_state().flags["flag_has_hartenstein_endorsement"] = true
	var clk_before: int = s.get_state().clock_minutes
	var burn_res: Dictionary = s.burn_drawer_item("ITEM_HARTENSTEIN_MEMO_DRAFT")
	_assert_true(bool(burn_res.get("ok", false)), "burn_drawer_item succeeds")
	_assert_eq(int(burn_res.get("time_spent_min", -1)), 0, "burn consumes 0 minutes")
	_assert_eq(s.get_state().clock_minutes, clk_before, "clock unchanged after burn")
	_assert_false(s.get_state().drawer_items.has("ITEM_HARTENSTEIN_MEMO_DRAFT"), "burned item removed from drawer")
	_assert_true(bool(s.get_state().flags.get("flag_hartenstein_memo_burned", false)), "burned flag set")
	_assert_false(bool(s.get_state().flags.get("flag_has_hartenstein_endorsement", false)), "endorsement flag cleared")
	var re_burn: Dictionary = s.burn_drawer_item("ITEM_HARTENSTEIN_MEMO_DRAFT")
	_assert_false(bool(re_burn.get("ok", false)), "cannot burn missing item twice")

	var saved: Dictionary = s.save_state_dict()
	var s2 := SessionScript.new()
	s2.load_state_dict(saved)
	_assert_eq(s2.get_state().quarter_index, 5, "reload keeps Q5")
	_assert_false(s2.get_state().drawer_items.has("ITEM_HARTENSTEIN_MEMO_DRAFT"), "reload keeps item burned")
	_assert_true(bool(s2.get_state().flags.get("flag_hartenstein_memo_burned", false)), "reload keeps burned flag")
	_assert_false(bool(s2.get_state().flags.get("flag_has_hartenstein_endorsement", false)), "reload keeps endorsement flag false")


func _test_stage7_q5_georg_plea_dual_state_option_filter() -> void:
	var s_no: SessionScript = _make_q5_session_from_q4()
	s_no.complete_morning_paper()
	s_no.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_no.complete_morning_filing()
	s_no.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_APPROVE, {})
	s_no.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_APPROVE, {})
	s_no.stop_at_1800()
	var def_no: float = max(0.0, -s_no.get_state().cash_rm)
	if def_no > 0.0:
		s_no.apply_settlement_poison(def_no, 0.0, 0.0)
	s_no.finalize_ledger_settlement()
	_assert_eq(s_no.get_night_branch_key_for_choice("HOME_GEORG_PLEA"), "if_no_lindner_favor", "no favor branch key")
	var georg_no_opts: Array = []
	for opt in s_no.get_night_choice_data("HOME_GEORG_PLEA").get("round2_options", []):
		if s_no.is_night_option_available(opt as Dictionary):
			georg_no_opts.append(str((opt as Dictionary).get("option_id", "")))
	_assert_eq(georg_no_opts.size(), 2, "no favor shows exactly 2 options")
	_assert_true(georg_no_opts.has("PROMISE_HELP_GEORG") and georg_no_opts.has("DECLINE_GEORG_PLEA"), "no favor shows PROMISE/DECLINE")
	var blocked_no: Dictionary = s_no.commit_night_dialogue_choice("HOME_GEORG_PLEA", "ACCEPT_LINDNER_STEEL")
	_assert_false(bool(blocked_no.get("ok", false)), "no favor blocks ACCEPT_LINDNER_STEEL")
	var ok_no: Dictionary = s_no.commit_night_dialogue_choice("HOME_GEORG_PLEA", "DECLINE_GEORG_PLEA")
	_assert_true(bool(ok_no.get("ok", false)), "DECLINE_GEORG_PLEA succeeds")
	_assert_true(bool(s_no.get_state().flags.get("flag_q5_georg_declined", false)), "sets flag_q5_georg_declined")

	var s_fav: SessionScript = _make_q5_session_from_q4(SimConst.STAMP_APPROVE, true, true)
	s_fav.complete_morning_paper()
	s_fav.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s_fav.complete_morning_filing()
	s_fav.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_APPROVE, {})
	s_fav.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_APPROVE, {})
	s_fav.stop_at_1800()
	var def_fav: float = max(0.0, -s_fav.get_state().cash_rm)
	if def_fav > 0.0:
		s_fav.apply_settlement_poison(def_fav, 0.0, 0.0)
	s_fav.finalize_ledger_settlement()
	_assert_eq(s_fav.get_night_branch_key_for_choice("HOME_GEORG_PLEA"), "if_lindner_favor_active", "favor active branch key")
	var georg_fav_opts: Array = []
	for opt in s_fav.get_night_choice_data("HOME_GEORG_PLEA").get("round2_options", []):
		if s_fav.is_night_option_available(opt as Dictionary):
			georg_fav_opts.append(str((opt as Dictionary).get("option_id", "")))
	_assert_eq(georg_fav_opts.size(), 2, "favor active shows exactly 2 options")
	_assert_true(georg_fav_opts.has("ACCEPT_LINDNER_STEEL") and georg_fav_opts.has("WARN_CLOSE_SHOP"), "favor active shows ACCEPT/WARN")
	var ok_fav: Dictionary = s_fav.commit_night_dialogue_choice("HOME_GEORG_PLEA", "ACCEPT_LINDNER_STEEL")
	_assert_true(bool(ok_fav.get("ok", false)), "ACCEPT_LINDNER_STEEL succeeds")
	_assert_true(bool(s_fav.get_state().flags.get("FLAG_GEORG_SHOP_ALIVE_Q7", false)), "sets FLAG_GEORG_SHOP_ALIVE_Q7")


func _test_stage7_q5_photo_note_coal_deficit_and_copy_lock() -> void:
	var s_normal: SessionScript = _make_q5_session_from_q4(SimConst.STAMP_APPROVE, false)
	var note_normal: Dictionary = s_normal.get_family_photo_back_note()
	_assert_true(str(note_normal.get("body", "")).contains("新校帽"), "Q5 default photo note shows normal spring entry")

	var s_coal: SessionScript = _make_q5_session_from_q4(SimConst.STAMP_REJECT, false)
	_assert_true(bool(s_coal.get_state().flags.get("flag_q4_winkler_rejected", false)), "Q4 BER-023 reject sets flag_q4_winkler_rejected")
	var note_coal: Dictionary = s_coal.get_family_photo_back_note()
	_assert_true(str(note_coal.get("body", "")).contains("市立醫院"), "Q5 coal deficit photo note triggers on flag_q4_winkler_rejected")

	var qdir: String = "res://data/narrative/q5"
	var night_root: Dictionary = _load_json_dict(qdir + "/06_berlin_night.json")
	_check_narrative_node_recursive(night_root, "Q5 night")
	var forbidden_copy_terms: Array[String] = ["前三幕", "切餅", "黃油", "煙煤提貨券", "正規績效"]
	var forbidden_stamp_terms: Array[String] = ["裂痕", "戒心", "敵意", "造假紀錄"]
	var dossiers_root: Dictionary = _load_json_dict(qdir + "/04_dossiers_and_archives.json")
	for doc in dossiers_root.get("desk_documents", []):
		var doc_d: Dictionary = doc as Dictionary
		var st_map: Dictionary = doc_d.get("stamp_texts", {})
		for sk in st_map.keys():
			var st_txt: String = str(st_map[sk])
			for bad in forbidden_stamp_terms:
				_assert_false(st_txt.contains(bad), "Q5 %s stamp %s free of '%s'" % [str(doc_d.get("doc_id", "")), str(sk), bad])
	var da := DirAccess.open(qdir)
	if da != null:
		for fname in da.get_files():
			if not fname.ends_with(".json"):
				continue
			var raw_json: Dictionary = _load_json_dict(qdir + "/" + fname)
			_check_forbidden_terms_recursive(raw_json, forbidden_copy_terms, "Q5/%s" % fname)


func _make_q6_session_from_q5(ind_stamp: String = SimConst.STAMP_APPROVE, has_gift_already: bool = false) -> SessionScript:
	var s: SessionScript = _make_q5_session_from_q4(SimConst.STAMP_APPROVE, has_gift_already, false)
	s.complete_morning_paper()
	s.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s.complete_morning_filing()
	if ind_stamp == SimConst.STAMP_REDUCE:
		s.apply_stamp("RFM-1939-IND-003", SimConst.STAMP_REDUCE, {"reduce_amount_b": 18.0})
	else:
		s.apply_stamp("RFM-1939-IND-003", ind_stamp, {})
	s.apply_stamp("RFM-1939-RAL-006", SimConst.STAMP_APPROVE, {})
	s.stop_at_1800()
	var def_b: float = max(0.0, -s.get_state().cash_rm)
	if def_b > 0.0:
		s.apply_settlement_poison(def_b, 0.0, 0.0)
	s.finalize_ledger_settlement()
	s.commit_night_dialogue_choice("HOME_GEORG_PLEA", "DECLINE_GEORG_PLEA")
	s.advance_to_next_quarter()
	return s


func _enter_q6_desk_review(s: SessionScript) -> void:
	s.complete_morning_paper()
	s.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	s.complete_morning_filing()


func _test_stage8_q5_to_q6_advance_and_cigar_backfill() -> void:
	var s: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, false)
	var st = s.get_state()
	_assert_eq(st.quarter_index, 6, "quarter_index is 6")
	_assert_eq(st.phase, SimConst.PHASE_MORNING_PAPER, "Q6 starts at MORNING_PAPER")
	_assert_approx(st.quarter_tax_b, 13.5, 0.001, "Q6 base_tax_b is 13.5")
	_assert_approx(st.quarter_bond_b, 2.0, 0.001, "Q6 base_voluntary_bond_b is 2.0")
	_assert_approx(st.quarter_special_levy_b, 2.5, 0.001, "Q6 special_levy_inflow_b is 2.5")
	_assert_eq(s.get_loaded_narrative_files().size(), 6, "Q6 loads all 6 narrative JSON files")
	_assert_true(st.character_trust.has(SimConst.TRUST_CHAR_LINDNER), "Q6 tracks lindner trust")
	_assert_true(st.desk_gifts.has("LINDNER_CIGAR_BOX"), "Q6 backfills LINDNER_CIGAR_BOX when pending")
	_assert_eq(str((st.desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary).get("status", "")), "ON_DESK", "backfilled cigar box is ON_DESK")
	_assert_false(bool(st.flags.get("flag_q5_lindner_gift_pending_q6", false)), "pending cigar flag cleared after backfill")
	_assert_eq(st.phone_memos.size(), 0, "Q6 clears Q5 phone_memos")
	for k in st.flags.keys():
		var ks: String = str(k)
		_assert_false(ks.begins_with("PHONE_NOTE_") or ks.begins_with("PHONE_RECEIPT_"), "Q6 clears transient phone flag " + ks)
	_assert_eq(s.get_quarter_data().get("desk_documents", []).size(), 3, "Q6 has 3 desk documents")
	_assert_true(s.get_budget_dept_hint("WAR", 34.0).contains("常規器材"), "Q6 Dictionary budget_hints resolves WAR mid")

	var s_dup: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, true)
	var st_dup = s_dup.get_state()
	_assert_eq(str((st_dup.desk_gifts["LINDNER_CIGAR_BOX"] as Dictionary).get("status", "")), "ON_DESK", "existing cigar box preserved without duplicate")
	_assert_false(bool(st_dup.flags.get("flag_q5_lindner_gift_pending_q6", false)), "pending cigar flag stays false when already owned")


func _test_stage8_q6_wolf_blood_ledger_and_seal_exemption() -> void:
	var s_app: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_app)
	s_app.pull_archive_doc("RFM-1938-FIN-002")
	var cmp_res: Dictionary = s_app.red_pencil_compare("RFM-1939-BER-017", "labor_payroll_exemption", "RFM-1938-FIN-002", "guarantee_payroll_rule")
	_assert_false(bool(cmp_res.get("found_flaw", true)), "seal exemption collision is not arithmetic flaw")
	_assert_true(bool(cmp_res.get("seal_exemption_checked", false)), "seal_exemption_checked returned true")
	_assert_true(bool((s_app.get_state().document_states["RFM-1939-BER-017"] as Dictionary).get("seal_exemption_checked", false)), "doc_state records seal_exemption_checked")
	var cracks_before: float = s_app.get_state().audit_cracks
	var sec_s_before: float = float(s_app.get_state().faction_s.get(SimConst.FACTION_SECURITY, 0.0))
	var r_app: Dictionary = s_app.apply_stamp("RFM-1939-BER-017", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(r_app.get("ok", false)), "BER-017 approve succeeds")
	_assert_eq(s_app.get_state().hidden_blood_ledger_count, 1, "first blood ledger increments count to 1")
	_assert_approx(s_app.get_state().audit_cracks, cracks_before, 0.001, "blood ledger approve leaves audit_cracks unchanged")
	_assert_false(s_app.get_state().ever_falsified_ledger, "blood ledger approve does not mark ever_falsified_ledger")
	_assert_true(bool(s_app.get_state().flags.get("flag_q6_wolf_dest_approved", false)), "sets flag_q6_wolf_dest_approved")
	_assert_true(bool(s_app.get_state().flags.get("flag_wolf_channel_open", false)), "sets flag_wolf_channel_open")
	_assert_true(s_app.get_state().drawer_items.has("ITEM_WOLF_DIRECT_CARD"), "unlocks ITEM_WOLF_DIRECT_CARD")
	_assert_approx(float(s_app.get_state().faction_s.get(SimConst.FACTION_SECURITY, 0.0)) - sec_s_before, SimConst.Q6_WOLF_DEST_APPROVE_SHELTER_DELTA, 0.001, "adds WOLF shelter delta")

	var s_pros: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_pros)
	var cracks_p: float = s_pros.get_state().audit_cracks
	var r_pros: Dictionary = s_pros.apply_stamp("RFM-1939-BER-017", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(r_pros.get("prosecute_outcome", "")), "SEAL_EXEMPTION_BLOCKED", "BER-017 prosecute returns SEAL_EXEMPTION_BLOCKED")
	_assert_approx(float(r_pros.get("allocated_b", -1.0)), 0.0, 0.001, "blocked prosecute allocates 0")
	_assert_eq(s_pros.get_state().hidden_blood_ledger_count, 0, "blocked prosecute does not count blood ledger")
	_assert_approx(s_pros.get_state().audit_cracks, cracks_p, 0.001, "blocked prosecute adds no audit crack")
	_assert_false(s_pros.get_state().ever_falsified_ledger, "blocked prosecute does not falsify ledger")
	_assert_true(bool(s_pros.get_state().flags.get("flag_q6_wolf_dest_prosecute_blocked", false)), "sets flag_q6_wolf_dest_prosecute_blocked")
	_assert_true(str(r_pros.get("prosecute_note", "")).contains("特別治安機密免附令"), "seal_exemption_doc_note populated")

	var s_rej: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_rej)
	var sec_w_before: float = float(s_rej.get_state().faction_w.get(SimConst.FACTION_SECURITY, 0.0))
	s_rej.apply_stamp("RFM-1939-BER-017", SimConst.STAMP_REJECT, {})
	_assert_eq(s_rej.get_state().hidden_blood_ledger_count, 0, "reject does not count blood ledger")
	_assert_true(bool(s_rej.get_state().flags.get("flag_q6_wolf_dest_rejected", false)), "sets flag_q6_wolf_dest_rejected")
	_assert_approx(float(s_rej.get_state().faction_w.get(SimConst.FACTION_SECURITY, 0.0)) - sec_w_before, SimConst.Q6_WOLF_DEST_REJECT_W_DELTA, 0.001, "reject adds only Q6_WOLF_DEST_REJECT_W_DELTA")

	var s_grey: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_grey)
	var r_grey: Dictionary = s_grey.apply_stamp("RFM-1939-BER-017", SimConst.STAMP_GREY_PEN, {})
	_assert_eq(s_grey.get_state().hidden_blood_ledger_count, 0, "grey pen does not count blood ledger")
	_assert_eq(int(r_grey.get("time_spent_min", 0)), SimConst.GREY_PEN_DURATION_MIN, "grey pen costs 115 min")
	_assert_true(s_grey.get_state().ever_falsified_ledger, "grey pen sets ever_falsified_ledger")
	_assert_true(s_grey.get_state().audit_cracks > 0.0, "grey pen adds audit cracks")
	_assert_true(bool(s_grey.get_state().flags.get("flag_q6_wolf_dest_grey_pen", false)), "sets flag_q6_wolf_dest_grey_pen")


func _test_stage8_q6_ind022_two_tier_audit_and_war015_cut() -> void:
	var s_base: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_base)
	s_base.pull_archive_doc("RFM-1939-IND-001")
	var cmp_base: Dictionary = s_base.red_pencil_compare("RFM-1939-IND-022", "subsidy_total", "RFM-1939-IND-001", "import_fx_basis")
	_assert_false(bool(cmp_base.get("found_flaw", true)), "IND-001 alone does not prove Bohemia zero-fx batch")
	var p_base: Dictionary = s_base.apply_stamp("RFM-1939-IND-022", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(p_base.get("prosecute_outcome", "")), "BASELINE_NO_OVERCHARGE", "IND-001 prosecute returns supplement request")
	_assert_false(bool(s_base.get_state().flags.get("flag_q6_ind_subsidy_prosecuted", false)), "IND-001 prosecute does not set prosecuted flag")

	var s_copy: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_copy)
	var ph102: Dictionary = s_copy.call_phone("102", "DISPATCH_BOHEMIA_SUBSIDY_AUDIT")
	_assert_true(bool(ph102.get("ok", false)), "Q6 phone 102 dispatches Bohemia audit")
	_assert_eq(str(ph102.get("delivered_archive_id", "")), "RFM-1939-IND-022-A", "Martin delivers IND-022-A copy")
	var diet_before: int = int(s_copy.get_state().character_trust.get(SimConst.TRUST_CHAR_DIETRICH, 0))
	var aud_s_before: float = float(s_copy.get_state().faction_s.get(SimConst.FACTION_BANK, 0.0))
	var ind_w_before: float = float(s_copy.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0))
	var cmp_copy: Dictionary = s_copy.red_pencil_compare("RFM-1939-IND-022", "subsidy_total", "RFM-1939-IND-022-A", "prague_zero_fx_transfer")
	_assert_true(bool(cmp_copy.get("found_flaw", false)), "IND-022-A proves 3.2B duplicate subsidy")
	var p_copy: Dictionary = s_copy.apply_stamp("RFM-1939-IND-022", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(p_copy.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "IND-022-A prosecute succeeds")
	_assert_true(bool(s_copy.get_state().flags.get("flag_q6_ind_subsidy_prosecuted", false)), "sets flag_q6_ind_subsidy_prosecuted")
	_assert_eq(int(s_copy.get_state().character_trust.get(SimConst.TRUST_CHAR_DIETRICH, 0)), diet_before + 1, "Dietrich trust +1")
	_assert_true(float(s_copy.get_state().faction_s.get(SimConst.FACTION_BANK, 0.0)) > aud_s_before, "auditor shelter increases")
	_assert_true(float(s_copy.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)) > ind_w_before, "Lindner hostility increases")

	var war_w_before: float = float(s_copy.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0))
	s_copy.apply_stamp("RFM-1939-WAR-015", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	_assert_true(bool(s_copy.get_state().flags.get("flag_q6_war_reserve_cut", false)), "sets flag_q6_war_reserve_cut")
	_assert_approx(float(s_copy.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0)) - war_w_before, SimConst.Q6_WAR_RESERVE_CUT_W_DELTA, 0.001, "WAR-015 cut adds exact Q6_WAR_RESERVE_CUT_W_DELTA without double penalty")


func _test_stage8_q6_dietrich_walkthrough_cigar_box_exposure() -> void:
	var s_seen: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, false)
	_enter_q6_desk_review(s_seen)
	var exp_before: float = s_seen.get_state().desk_exposure
	s_seen.stop_at_1800()
	_assert_true(bool(s_seen.get_state().flags.get("flag_q6_dietrich_saw_cigar_box", false)), "cigar box ON_DESK triggers Dietrich warning")
	_assert_approx(s_seen.get_state().desk_exposure - exp_before, SimConst.Q6_DIETRICH_WALKTHROUGH_DESK_EXPOSURE_DELTA, 0.001, "adds exact walkthrough exposure delta")
	var recheck: Dictionary = s_seen.check_q6_dietrich_walkthrough()
	_assert_false(bool(recheck.get("triggered", true)), "walkthrough is idempotent")
	_assert_approx(s_seen.get_state().desk_exposure - exp_before, SimConst.Q6_DIETRICH_WALKTHROUGH_DESK_EXPOSURE_DELTA, 0.001, "exposure not doubled on recheck")

	var s_safe: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, false)
	_enter_q6_desk_review(s_safe)
	s_safe.take_desk_gift_to_drawer("LINDNER_CIGAR_BOX")
	var exp_safe: float = s_safe.get_state().desk_exposure
	s_safe.stop_at_1800()
	_assert_false(bool(s_safe.get_state().flags.get("flag_q6_dietrich_saw_cigar_box", false)), "cigar box IN_DRAWER avoids Dietrich warning")
	_assert_approx(s_safe.get_state().desk_exposure, exp_safe, 0.001, "cigar box IN_DRAWER adds zero exposure")


func _test_stage8_q6_night_lehmann_and_lindner_anti_leak_branches() -> void:
	var s_l1: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_l1)
	s_l1.apply_stamp("RFM-1939-IND-022", SimConst.STAMP_APPROVE, {})
	s_l1.stop_at_1800()
	var d1: float = max(0.0, -s_l1.get_state().cash_rm)
	if d1 > 0.0:
		s_l1.apply_settlement_poison(d1, 0.0, 0.0)
	s_l1.finalize_ledger_settlement()
	s_l1.get_state().flags["flag_q4_winkler_prosecuted"] = true
	_assert_eq(s_l1.get_night_branch_key_for_choice("HOSPITAL_NIGHT_LEHMANN"), "if_hospital_strained_winkler_fired", "Lehmann branch winkler fired")
	s_l1.get_state().flags["flag_q4_winkler_prosecuted"] = false
	s_l1.get_state().flags["flag_q3_coal_cut"] = true
	_assert_eq(s_l1.get_night_branch_key_for_choice("HOSPITAL_NIGHT_LEHMANN"), "if_hospital_strained", "Lehmann branch strained")
	s_l1.get_state().flags["flag_q3_coal_cut"] = false
	s_l1.get_state().flags["flag_q4_winkler_rejected"] = false
	_assert_eq(s_l1.get_night_branch_key_for_choice("HOSPITAL_NIGHT_LEHMANN"), "if_hospital_stable", "Lehmann branch stable")
	var fam_before: float = s_l1.get_state().family_cash
	var don_res: Dictionary = s_l1.commit_night_dialogue_choice("HOSPITAL_NIGHT_LEHMANN", "LEAVE_DONATION_UNDER_SLIP")
	_assert_true(bool(don_res.get("ok", false)), "Lehmann silent aid donation succeeds")
	_assert_approx(fam_before - s_l1.get_state().family_cash, SimConst.Q6_LEHMANN_SILENT_AID_COST_RM, 0.001, "donation deducts 80 RM family cash")

	var s_c1: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_c1)
	s_c1.call_phone("102", "DISPATCH_BOHEMIA_SUBSIDY_AUDIT")
	s_c1.apply_stamp("RFM-1939-IND-022", SimConst.STAMP_REDUCE, {"reduce_amount_b": 3.2})
	s_c1.stop_at_1800()
	var dc1: float = max(0.0, -s_c1.get_state().cash_rm)
	if dc1 > 0.0:
		s_c1.apply_settlement_poison(dc1, 0.0, 0.0)
	s_c1.finalize_ledger_settlement()
	_assert_eq(s_c1.get_night_branch_key_for_choice("PRUSSIAN_CLUB_LINDNER"), "if_ind_cut_with_audit", "Lindner cut with audit branch")
	s_c1.get_state().flags["flag_q5_georg_promised_help"] = true
	s_c1.get_state().flags.erase("FLAG_GEORG_SHOP_ALIVE_Q7")
	s_c1.get_state().flags.erase("flag_q5_georg_declined")
	var opts_pending: Array = []
	for opt in s_c1.get_night_choice_data("PRUSSIAN_CLUB_LINDNER").get("round2_options", []):
		if s_c1.is_night_option_available(opt as Dictionary):
			opts_pending.append(str((opt as Dictionary).get("option_id", "")))
	_assert_eq(opts_pending.size(), 2, "georg_deal_pending shows 2 deal options")
	_assert_true(opts_pending.has("DEAL_GEORG_STEEL_PERMIT") and opts_pending.has("REFUSE_GEORG_DEAL"), "pending shows DEAL/REFUSE")
	_assert_false(bool(s_c1.commit_night_dialogue_choice("PRUSSIAN_CLUB_LINDNER", "SMOOTH_OVER_QUOTA").get("ok", true)), "blocks SMOOTH_OVER_QUOTA when pending")

	var s_c2: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_REDUCE, false)
	_enter_q6_desk_review(s_c2)
	s_c2.apply_stamp("RFM-1939-IND-022", SimConst.STAMP_REDUCE, {"reduce_amount_b": 3.2})
	s_c2.stop_at_1800()
	var dc2: float = max(0.0, -s_c2.get_state().cash_rm)
	if dc2 > 0.0:
		s_c2.apply_settlement_poison(dc2, 0.0, 0.0)
	s_c2.finalize_ledger_settlement()
	_assert_eq(s_c2.get_night_branch_key_for_choice("PRUSSIAN_CLUB_LINDNER"), "if_ind_cut_no_audit", "Lindner cut without audit branch")
	s_c2.get_state().flags["flag_q5_georg_promised_help"] = false
	var opts_closed: Array = []
	for opt in s_c2.get_night_choice_data("PRUSSIAN_CLUB_LINDNER").get("round2_options", []):
		if s_c2.is_night_option_available(opt as Dictionary):
			opts_closed.append(str((opt as Dictionary).get("option_id", "")))
	_assert_eq(opts_closed.size(), 2, "no pending deal shows 2 general options")
	_assert_true(opts_closed.has("SMOOTH_OVER_QUOTA") and opts_closed.has("KEEP_OFFICIAL_DISTANCE"), "shows SMOOTH/DISTANCE")
	var ind_w_pre: float = float(s_c2.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0))
	var tr_res: Dictionary = s_c2.commit_night_dialogue_choice("PRUSSIAN_CLUB_LINDNER", "SMOOTH_OVER_QUOTA")
	_assert_true(bool(tr_res.get("ok", false)), "SMOOTH_OVER_QUOTA succeeds")
	_assert_approx(ind_w_pre - float(s_c2.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)), SimConst.Q6_LINDNER_CLUB_TRUCE_W_REDUCTION, 0.001, "SMOOTH_OVER_QUOTA reduces Lindner hostility by 0.2")

	var s_c3: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, false)
	s_c3.get_state().flags.erase("flag_q5_georg_declined")
	s_c3.get_state().flags.erase("flag_q5_ind_rubber_reduced")
	s_c3.get_state().flags.erase("flag_q5_ind_rubber_prosecuted")
	_assert_eq(s_c3.get_night_branch_key_for_choice("PRUSSIAN_CLUB_LINDNER"), "if_ind_approved_georg_active", "Lindner approved georg active branch")
	s_c3.get_state().flags["flag_q5_georg_declined"] = true
	_assert_eq(s_c3.get_night_branch_key_for_choice("PRUSSIAN_CLUB_LINDNER"), "if_ind_approved_georg_closed", "Lindner approved georg closed branch")


func _test_stage8_q6_photo_note_georg_closed_and_copy_lock() -> void:
	var s_closed: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, false)
	_assert_true(bool(s_closed.get_state().flags.get("flag_q5_georg_declined", false)), "Q5 DECLINE_GEORG_PLEA sets flag_q5_georg_declined")
	var note_closed: Dictionary = s_closed.get_family_photo_back_note()
	_assert_true(str(note_closed.get("body", "")).contains("威丁區爐房"), "Q6 shows Georg closed photo note")

	var s_open: SessionScript = _make_q6_session_from_q5(SimConst.STAMP_APPROVE, false)
	s_open.get_state().flags["flag_q5_georg_declined"] = false
	var note_open: Dictionary = s_open.get_family_photo_back_note()
	_assert_true(str(note_open.get("body", "")).contains("天竺葵"), "Q6 default photo note shown when Georg not declined")

	var qdir: String = "res://data/narrative/q6"
	var night_root: Dictionary = _load_json_dict(qdir + "/06_berlin_night.json")
	_check_narrative_node_recursive(night_root, "Q6 night")
	var forbidden_copy_terms: Array[String] = ["前三幕", "切餅", "黃油", "煙煤提貨券", "正規績效"]
	var forbidden_stamp_terms: Array[String] = ["裂痕", "戒心", "敵意", "造假紀錄"]
	var dossiers_root: Dictionary = _load_json_dict(qdir + "/04_dossiers_and_archives.json")
	for doc in dossiers_root.get("desk_documents", []):
		var doc_d: Dictionary = doc as Dictionary
		var st_map: Dictionary = doc_d.get("stamp_texts", {})
		for sk in st_map.keys():
			var st_txt: String = str(st_map[sk])
			for bad in forbidden_stamp_terms:
				_assert_false(st_txt.contains(bad), "Q6 %s stamp %s free of '%s'" % [str(doc_d.get("doc_id", "")), str(sk), bad])
	var da := DirAccess.open(qdir)
	if da != null:
		for fname in da.get_files():
			if not fname.ends_with(".json"):
				continue
			var raw_json: Dictionary = _load_json_dict(qdir + "/" + fname)
			_check_forbidden_terms_recursive(raw_json, forbidden_copy_terms, "Q6/%s" % fname)


func _test_stage8_1_desk_treasury_snapshot_and_preview() -> void:
	var sess := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(sess)
	var base_snap: Dictionary = sess.get_desk_treasury_snapshot()
	_assert_approx(float(base_snap.get("inflow_b", 0.0)), 16.0, 0.001, "Q1 inflow is 16.0B")
	_assert_approx(float(base_snap.get("allocated_b", -1.0)), 0.0, 0.001, "Q1 initial allocated is 0.0B")
	_assert_approx(float(base_snap.get("balance_b", 0.0)), 16.0, 0.001, "Q1 initial balance is +16.0B")
	_assert_false(bool(base_snap.get("has_preview", true)), "base snapshot has no preview")

	var prev_app: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_APPROVE)
	_assert_true(bool(prev_app.get("has_preview", false)), "approve preview active")
	_assert_approx(float(prev_app.get("preview_add_b", 0.0)), 34.0, 0.001, "approve preview adds 34.0B")
	_assert_approx(float(prev_app.get("preview_balance_b", 0.0)), -18.0, 0.001, "approve preview balance -18.0B")

	var prev_red_unproven: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_REDUCE)
	_assert_approx(float(prev_red_unproven.get("preview_add_b", 0.0)), 34.0, 0.001, "unproven reduce preview keeps 34.0B")
	_assert_approx(float(prev_red_unproven.get("preview_balance_b", 0.0)), -18.0, 0.001, "unproven reduce preview balance -18.0B")

	sess.pull_archive_doc("RFM-1937-IND-001")
	var cmp_res: Dictionary = sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	_assert_true(bool(cmp_res.get("found_flaw", false)), "IND-004 red pencil flaw found")

	var prev_red: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_REDUCE)
	_assert_approx(float(prev_red.get("preview_add_b", 0.0)), 28.0, 0.001, "proven reduce preview uses 28.0B")
	_assert_approx(float(prev_red.get("preview_balance_b", 0.0)), -12.0, 0.001, "proven reduce preview balance -12.0B")

	var prev_rej: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_REJECT)
	_assert_approx(float(prev_rej.get("preview_add_b", -1.0)), 0.0, 0.001, "reject preview adds 0.0B")
	_assert_approx(float(prev_rej.get("preview_balance_b", 0.0)), 16.0, 0.001, "reject preview keeps +16.0B")

	var stamp_res: Dictionary = sess.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	_assert_true(bool(stamp_res.get("ok", false)), "IND-004 reduce stamp applied")
	var after_snap: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_APPROVE)
	_assert_approx(float(after_snap.get("allocated_b", 0.0)), 28.0, 0.001, "allocated_b == 28.0 after reduce")
	_assert_approx(float(after_snap.get("balance_b", 0.0)), -12.0, 0.001, "balance_b == -12.0 after reduce")
	_assert_false(bool(after_snap.get("has_preview", true)), "stamped doc disables preview")


func _test_stage8_1_paper_card_readability_and_fallback() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")

	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	_assert_true(ind_card != null, "IND-004 PaperCard exists")
	if ind_card != null:
		var title_lbl: Label = ind_card.find_child("narrative_doc_title", true, false) as Label
		var pres_lbl: Label = ind_card.find_child("narrative_doc_presenter", true, false) as Label
		var amt_box: Button = ind_card.find_child("AmountHeroBox", true, false) as Button
		var amt_val: Label = ind_card.find_child("AmountHeroValue", true, false) as Label
		var conseq_lbl: Label = ind_card.find_child("narrative_plain_consequence", true, false) as Label
		_assert_true(title_lbl != null and title_lbl.text == "魯爾合成燃料廠鋼構撥款", "PaperCard displays short_title")
		_assert_true(pres_lbl != null and pres_lbl.text == "林德納・四年計畫署", "PaperCard displays short_presenter")
		_assert_true(amt_box != null and amt_val != null and amt_val.text == "34 億", "AmountHeroBox displays 34 億")
		_assert_true(conseq_lbl != null and conseq_lbl.text.contains("四年計畫署鋼廠急單"), "ConsequenceStrip displays neutral Q1 background note")

	var old_strip: Node = instance.find_child("DeskTreasuryStrip", true, false)
	_assert_true(old_strip == null, "legacy top DeskTreasuryStrip removed")
	var calc_sheet: PanelContainer = instance.find_child("DeskCalcSheet", true, false) as PanelContainer
	var carry_lbl: Label = instance.find_child("ledger_calc_carryover_val", true, false) as Label
	var reg_lbl: Label = instance.find_child("ledger_calc_regular_val", true, false) as Label
	var alloc_lbl: Label = instance.find_child("ledger_calc_allocated_val", true, false) as Label
	var total_key: Label = instance.find_child("ledger_calc_total_key", true, false) as Label
	var total_val: Label = instance.find_child("ledger_calc_total_val", true, false) as Label
	var total_badge: PanelContainer = instance.find_child("CalcTotalBadge", true, false) as PanelContainer
	var prev_row: Control = instance.find_child("CalcPreviewRow", true, false) as Control
	var prev_key: Label = instance.find_child("ledger_calc_preview_key", true, false) as Label
	var prev_val: Label = instance.find_child("ledger_calc_preview_val", true, false) as Label
	_assert_true(calc_sheet != null, "DeskCalcSheet exists")
	_assert_eq(carry_lbl.text, "0.0 億", "initial carryover text exact")
	_assert_eq(reg_lbl.text, "+16.0 億", "initial regular inflow text exact")
	_assert_eq(alloc_lbl.text, "0.0 億", "initial allocated text exact")
	_assert_eq(total_key.text, "目前結餘", "initial total key exact")
	_assert_eq(total_val.text, "+16.0 億", "initial balance text exact")
	_assert_false(prev_row.visible, "preview row hidden by default")

	instance.call("_set_preview_stamp", SimConst.STAMP_APPROVE)
	_assert_true(prev_row.visible, "preview row visible on hover")
	_assert_eq(prev_key.text, "此案將撥", "approve preview key exact")
	_assert_eq(prev_val.text, "-34.0 億", "approve preview shows single-doc delta")
	_assert_eq(total_key.text, "預計結餘", "total key switches to projected")
	_assert_eq(total_val.text, "赤字 -18.0 億", "projected balance shows deficit after approve")

	instance.call("_execute_stamp", "RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	_assert_false(prev_row.visible, "preview row hidden after stamping")
	_assert_eq(alloc_lbl.text, "-34.0 億", "allocated updated after approve")
	_assert_eq(total_val.text, "赤字 -18.0 億", "balance badge switches to deficit text")
	var badge_sb := total_badge.get_theme_stylebox("panel") as StyleBoxFlat
	_assert_true(badge_sb != null and badge_sb.bg_color.is_equal_approx(Color("#6B1F1C")), "deficit badge uses dark red #6B1F1C")

	var q3_sess := SessionScript.new(SimConst.Q3_DATA_PATH)
	var ral_doc: Dictionary = q3_sess.get_doc_data("RFM-1938-RAL-018")
	var card_script = load("res://ui/paper_card.gd")
	var fallback_card = card_script.new()
	fallback_card.call("setup_desk_document", ral_doc)
	root.add_child(fallback_card)
	var fb_title: Label = fallback_card.find_child("narrative_doc_title", true, false) as Label
	var fb_pres: Label = fallback_card.find_child("narrative_doc_presenter", true, false) as Label
	var fb_conseq: Node = fallback_card.find_child("ConsequenceStrip", true, false)
	_assert_true(fb_title != null and fb_title.text == str(ral_doc.get("title", "")), "Q3 doc falls back to full title")
	_assert_true(fb_pres != null and fb_pres.text == str(ral_doc.get("presenter_name", "")), "Q3 doc falls back to full presenter_name")
	_assert_true(fb_conseq == null, "Q3 doc without plain_consequence omits ConsequenceStrip")

	fallback_card.queue_free()
	instance.queue_free()


func _test_stage8_2_q1_price_gazette_and_standard_fields() -> void:
	var sess := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(sess)
	var archs: Array = sess.get_all_archive_docs()
	_assert_true(archs.size() >= 2, "Q1 has at least 2 archive docs")
	var gazette: Dictionary = archs[0] as Dictionary
	_assert_eq(str(gazette.get("doc_id", "")), "RFM-1938-PRC-Q1", "Q1 price gazette is first archive doc")
	_assert_eq(str(gazette.get("doc_kind", "")), "PRICE_GAZETTE", "Q1 gazette doc_kind is PRICE_GAZETTE")
	_assert_false(str(gazette.get("settlement_rule", "")).is_empty(), "Q1 gazette has settlement_rule")
	_assert_eq(str((archs[1] as Dictionary).get("doc_id", "")), "RFM-1937-IND-001", "RFM-1937-IND-001 preserved second")

	var ind_doc: Dictionary = sess.get_doc_data("RFM-1938-IND-004")
	var ber_doc: Dictionary = sess.get_doc_data("RFM-1938-BER-002")
	_assert_eq((ind_doc.get("fields", {}) as Dictionary).size(), 5, "Q1 IND-004 has unified 5 fields")
	_assert_eq((ber_doc.get("fields", {}) as Dictionary).size(), 5, "Q1 BER-002 has unified 5 fields")

	sess.pull_archive_doc("RFM-1938-PRC-Q1")
	var cmp_flaw: Dictionary = sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1938-PRC-Q1", "cracking_pipe_unit_price")
	_assert_true(bool(cmp_flaw.get("found_flaw", false)), "IND-004 vs Q1 gazette flags overcharge")
	_assert_false(bool(cmp_flaw.get("verified_clean", true)), "IND-004 vs Q1 gazette is not verified_clean")
	_assert_true(str(cmp_flaw.get("summary", "")).contains("1180"), "IND-004 gazette summary mentions 1180")
	_assert_true(bool((sess.get_state().document_states["RFM-1938-IND-004"] as Dictionary).get("evidence_found", false)), "IND-004 evidence_found recorded")

	var cmp_clean: Dictionary = sess.red_pencil_compare("RFM-1938-BER-002", "hospital_repair_amount", "RFM-1938-PRC-Q1", "hospital_repair_rate")
	_assert_false(bool(cmp_clean.get("found_flaw", true)), "BER-002 vs Q1 gazette has no flaw")
	_assert_true(bool(cmp_clean.get("verified_clean", false)), "BER-002 vs Q1 gazette returns verified_clean")
	_assert_true(str(cmp_clean.get("summary", "")).contains("32"), "BER-002 clean summary mentions 32")
	_assert_true(bool((sess.get_state().document_states["RFM-1938-BER-002"] as Dictionary).get("verified_clean", false)), "BER-002 verified_clean persisted in doc_state")


func _test_stage8_2_q2_compliant_check_and_no_spoiler() -> void:
	var sess := SessionScript.new(SimConst.Q2_DATA_PATH)
	_enter_q2_desk_review(sess)
	var archs: Array = sess.get_all_archive_docs()
	_assert_true(archs.size() >= 2, "Q2 has at least 2 archive docs")
	_assert_eq(str((archs[0] as Dictionary).get("doc_id", "")), "RFM-1938-PRC-Q2", "Q2 price gazette is first archive doc")
	_assert_eq(str((archs[1] as Dictionary).get("doc_id", "")), "RFM-1937-RAL-002", "RFM-1937-RAL-002 preserved second")

	var ral_doc: Dictionary = sess.get_doc_data("RFM-1938-RAL-011")
	var war_doc: Dictionary = sess.get_doc_data("RFM-1938-WAR-007")
	_assert_eq((ral_doc.get("fields", {}) as Dictionary).size(), 5, "Q2 RAL-011 has unified 5 fields")
	_assert_eq((war_doc.get("fields", {}) as Dictionary).size(), 5, "Q2 WAR-007 has unified 5 fields")
	var ral_conseq: String = str(ral_doc.get("plain_consequence", ""))
	var war_conseq: String = str(war_doc.get("plain_consequence", ""))
	_assert_eq(ral_conseq, "", "RAL-011 static plain_consequence cleared in Stage 8.3.5")
	_assert_eq(war_conseq, "", "WAR-007 static plain_consequence cleared in Stage 8.3.5")

	sess.pull_archive_doc("RFM-1938-PRC-Q2")
	var cmp_ral_gz: Dictionary = sess.red_pencil_compare("RFM-1938-RAL-011", "locomotive_unit_price", "RFM-1938-PRC-Q2", "locomotive_unit_price")
	_assert_false(bool(cmp_ral_gz.get("found_flaw", true)), "RAL-011 loco vs Q2 gazette not flaw")
	_assert_true(bool(cmp_ral_gz.get("verified_clean", false)), "RAL-011 loco vs Q2 gazette verified_clean")
	_assert_true(bool((sess.get_state().document_states["RFM-1938-RAL-011"] as Dictionary).get("baseline_checked", false)), "RAL-011 loco check sets baseline_checked")

	var sess_b := SessionScript.new(SimConst.Q2_DATA_PATH)
	_enter_q2_desk_review(sess_b)
	var cmp_ral_base: Dictionary = sess_b.red_pencil_compare("RFM-1938-RAL-011", "locomotive_unit_price", "RFM-1937-RAL-002", "locomotive_unit_price")
	_assert_true(bool(cmp_ral_base.get("verified_clean", false)), "RAL-011 loco vs RAL-002 verified_clean")
	_assert_true(bool((sess_b.get_state().document_states["RFM-1938-RAL-011"] as Dictionary).get("baseline_checked", false)), "RAL-011 loco vs RAL-002 sets baseline_checked")

	var cmp_war: Dictionary = sess.red_pencil_compare("RFM-1938-WAR-007", "diesel_unit_price", "RFM-1938-PRC-Q2", "diesel_unit_price")
	_assert_false(bool(cmp_war.get("found_flaw", true)), "WAR-007 diesel vs Q2 gazette not flaw")
	_assert_true(bool(cmp_war.get("verified_clean", false)), "WAR-007 diesel vs Q2 gazette verified_clean")


func _test_stage8_2_unified_archive_cabinet_ui() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_archive_cabinet")

	_assert_eq(str(instance.get("_archive_selected_dept")), "ALL", "archive cabinet defaults to ALL")
	var expected_drawer_texts: Dictionary = {
		"ALL": "全部底冊　2 份",
		"PRC": "物價公報　1 份",
		"IND": "IND 工業　1 份",
		"RAL": "RAL 鐵路　0 份",
		"BER": "BER 市政　0 份",
		"WAR": "WAR 軍務　0 份",
		"FIN": "FIN 財政　0 份",
	}
	for dept in ["ALL", "PRC", "IND", "RAL", "BER", "WAR", "FIN"]:
		var db: Button = instance.find_child("ArchiveDrawerBtn_" + dept, true, false) as Button
		_assert_true(db != null, "drawer button exists: " + dept)
		if db != null:
			_assert_eq(db.text, str(expected_drawer_texts[dept]), "drawer count label exact for " + dept)
			_assert_false(db.text.contains("(") or db.text.contains("（"), "no parenthesized count in " + dept)
	var prc_btn: Button = instance.find_child("PullArchiveBtn_RFM-1938-PRC-Q1", true, false) as Button
	var ind_btn: Button = instance.find_child("PullArchiveBtn_RFM-1937-IND-001", true, false) as Button
	_assert_true(prc_btn != null, "PullArchiveBtn_RFM-1938-PRC-Q1 rendered")
	_assert_true(ind_btn != null, "PullArchiveBtn_RFM-1937-IND-001 rendered")
	if prc_btn != null:
		_assert_eq(prc_btn.text, "抽出底冊", "initial archive button text is 抽出底冊")
		prc_btn.pressed.emit()
	_assert_true((instance.get("_open_cards") as Dictionary).has("RFM-1938-PRC-Q1"), "gazette card opened on desk")
	var gz_card: Control = (instance.get("_open_cards") as Dictionary).get("RFM-1938-PRC-Q1", null) as Control
	_assert_true(gz_card != null and gz_card.find_child("PriceGazetteTable", true, false) != null, "gazette renders PriceGazetteTable")
	_assert_true(gz_card != null and gz_card.find_child("SettlementRuleStrip", true, false) != null, "gazette renders SettlementRuleStrip")

	instance.call("open_archive_cabinet")
	var prc_btn_after: Button = instance.find_child("PullArchiveBtn_RFM-1938-PRC-Q1", true, false) as Button
	_assert_true(prc_btn_after != null and prc_btn_after.text == "已在案頭", "pulled archive shows 已在案頭")

	instance.call("open_desk_document", "RFM-1938-BER-002")
	var ber_card: Control = (instance.get("_open_cards") as Dictionary).get("RFM-1938-BER-002", null) as Control
	_assert_true(ber_card != null and ber_card.find_child("StandardFormTable", true, false) != null, "desk doc renders StandardFormTable")
	instance.call("_set_red_pencil_mode", true)
	instance.call("_on_card_field_clicked", "RFM-1938-BER-002", "hospital_repair_amount", Rect2())
	instance.call("_on_card_field_clicked", "RFM-1938-PRC-Q1", "hospital_repair_rate", Rect2())
	var clean_strip: Control = ber_card.find_child("VerifiedCleanStrip", true, false) as Control if ber_card != null else null
	_assert_true(clean_strip != null and clean_strip.visible, "VerifiedCleanStrip visible after compliant compare")

	instance.queue_free()


func _test_stage8_2_5_martin_direct_conclusion_and_prosecute() -> void:
	var sess := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(sess)
	var disp_res: Dictionary = sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	_assert_true(bool(disp_res.get("ok", false)), "Q1 DISPATCH_RUHR_AUDIT ok")
	var conc: String = str(disp_res.get("deputy_audit_conclusion", ""))
	_assert_true(conc.contains("萊茵工業運輸社"), "dispatch returns deputy_audit_conclusion")
	var ds: Dictionary = sess.get_state().document_states.get("RFM-1938-IND-004", {})
	_assert_true(bool(ds.get("evidence_found", false)), "dispatch auto-sets evidence_found true")
	_assert_eq(str(ds.get("deputy_audit_conclusion", "")), conc, "doc_state saves deputy_audit_conclusion")
	_assert_true((ds.get("evidence_ref_ids", []) as Array).has("RFM-1938-IND-004-A"), "doc_state auto-attaches IND-004-A ref")

	var cmp_idem: Dictionary = sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1938-IND-004-A", "cracking_pipe_unit_price")
	_assert_true(bool(cmp_idem.get("found_flaw", false)), "manual red pencil compare remains idempotent")
	var refs_after: Array = (sess.get_state().document_states["RFM-1938-IND-004"] as Dictionary).get("evidence_ref_ids", [])
	_assert_eq(refs_after.count("RFM-1938-IND-004-A"), 1, "IND-004-A ref is not duplicated")

	var sess_direct := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(sess_direct)
	sess_direct.call_phone("102", "DISPATCH_RUHR_AUDIT")
	var pros_res: Dictionary = sess_direct.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(pros_res.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "direct prosecute triggers KICKBACK_EXPOSED without manual red line")
	_assert_true(bool(sess_direct.get_state().flags.get("flag_ind_kickback_exposed", false)), "direct prosecute sets flag_ind_kickback_exposed")


func _test_stage8_2_5_cross_quarter_archived_past_docs() -> void:
	var sess := _complete_q1_for_q2(false, false)
	var adv: Dictionary = sess.advance_to_next_quarter()
	_assert_true(bool(adv.get("ok", false)), "advance Q1 to Q2 ok")
	var st := sess.get_state()
	_assert_eq(st.archived_past_documents.size(), 4, "Q1 2 stamped docs + 2 ref archive docs archived into Q2")
	var past_ids: Array = []
	var stamped_count: int = 0
	var ref_count: int = 0
	for raw_p in st.archived_past_documents:
		var pd: Dictionary = raw_p as Dictionary
		_assert_eq(int(pd.get("archived_quarter", 0)), 1, "archived_quarter is 1")
		var did: String = str(pd.get("doc_id", ""))
		if str(pd.get("doc_kind", "")) == "PAST_STAMPED_DOC":
			stamped_count += 1
			_assert_eq(str(pd.get("intake_badge", "")), "第 1 季已批歸檔", "stamped archived intake_badge exact")
			var dec: Dictionary = (pd.get("fields", {}) as Dictionary).get("archived_decision", {})
			_assert_eq(str(dec.get("label", "")), "批覆紀錄", "archived_decision label present")
			_assert_false(str(dec.get("value_text", "")).is_empty(), "archived_decision text non-empty")
		else:
			ref_count += 1
			_assert_eq(str(pd.get("intake_badge", "")), "Q1 歸檔", "ref archived intake_badge is Q1 歸檔")
		past_ids.append(did)
	_assert_eq(stamped_count, 2, "2 Q1 stamped docs archived")
	_assert_eq(ref_count, 2, "2 Q1 ref archive docs archived")
	_assert_true(past_ids.has("RFM-1938-IND-004"), "IND-004 archived")
	_assert_true(past_ids.has("RFM-1938-BER-002"), "BER-002 archived")
	_assert_true(past_ids.has("RFM-1938-PRC-Q1"), "PRC-Q1 archived")
	_assert_true(past_ids.has("RFM-1937-IND-001"), "IND-001 archived")

	var all_arch: Array = sess.get_all_archive_docs()
	var ral_base: Dictionary = {}
	for raw_a in all_arch:
		var ad: Dictionary = raw_a as Dictionary
		if str(ad.get("doc_id", "")) == "RFM-1937-RAL-002":
			ral_base = ad
	_assert_eq(str(ral_base.get("intake_badge", "")), "本季收發處新歸檔", "RFM-1937-RAL-002 has intake_badge")
	_assert_true(st.archive_docs.has("RFM-1938-IND-004") and st.archive_docs.has("RFM-1938-BER-002"), "past docs registered in archive_docs")

	var ind_past: Dictionary = sess.get_archive_doc_data("RFM-1938-IND-004")
	_assert_true(str((ind_past.get("fields", {}) as Dictionary).get("archived_decision", {}).get("value_text", "")).contains("28 億"), "IND-004 archived decision retains 28 億")

	var saved_json: String = JSON.stringify(sess.save_state_dict())
	var reloaded := SessionScript.new()
	reloaded.load_state_dict(JSON.parse_string(saved_json) as Dictionary)
	_assert_eq(reloaded.get_state().archived_past_documents.size(), 4, "archived_past_documents (stamped + refs) survives save/load")
	_assert_eq(str(reloaded.get_archive_doc_data("RFM-1938-BER-002").get("department_id", "")), "BER", "reloaded BER-002 keeps dept BER")


func _test_stage8_2_5_prosecute_receipt_and_dept_archive_ui() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)

	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_sync_all_visuals")
	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var dep_strip: Control = ind_card.find_child("DeputyAuditStrip", true, false) as Control
	var dep_lbl: Label = ind_card.find_child("narrative_deputy_audit_conclusion", true, false) as Label
	_assert_true(dep_strip != null and dep_strip.visible, "DeputyAuditStrip visible after Martin dispatch")
	_assert_true(dep_lbl != null and dep_lbl.text.contains("萊茵工業運輸社"), "DeputyAuditStrip shows conclusion")

	instance.call("_execute_stamp", "RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	var receipt_ov: Control = instance.find_child("ProsecuteReceiptOverlay", true, false) as Control
	var receipt_title: Label = instance.find_child("receipt_prosecute_title", true, false) as Label
	var receipt_conseq: Label = instance.find_child("receipt_prosecute_consequence", true, false) as Label
	var close_btn: Button = instance.find_child("CloseProsecuteReceiptBtn", true, false) as Button
	_assert_true(receipt_ov != null and receipt_ov.visible, "ProsecuteReceiptOverlay pops immediately on prosecute")
	_assert_eq(receipt_title.text, "帝國審計院正式立案查辦通報", "receipt title matches KICKBACK_EXPOSED")
	_assert_true(receipt_conseq.text.contains("正式立案查辦"), "receipt consequence describes KICKBACK_EXPOSED")
	_assert_true(close_btn != null and close_btn.text == "收執歸檔", "CloseProsecuteReceiptBtn labeled 收執歸檔")
	close_btn.pressed.emit()
	_assert_false(receipt_ov.visible, "CloseProsecuteReceiptBtn dismisses overlay")

	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(sess, "HOME_DINNER", "WARN_GEORG_STEEL")
	instance.call("_on_advance_next_quarter")
	_advance_quarter_quick(sess)
	instance.call("open_archive_cabinet")

	var all_btn: Button = instance.find_child("ArchiveDrawerBtn_ALL", true, false) as Button
	var prc_btn: Button = instance.find_child("ArchiveDrawerBtn_PRC", true, false) as Button
	var ind_btn: Button = instance.find_child("ArchiveDrawerBtn_IND", true, false) as Button
	var ral_btn: Button = instance.find_child("ArchiveDrawerBtn_RAL", true, false) as Button
	var ber_btn: Button = instance.find_child("ArchiveDrawerBtn_BER", true, false) as Button
	_assert_eq(all_btn.text, "全部底冊　7 份", "Q2 archive ALL count is 7 (Q1 2 stamped + 2 ref + 1 copy + Q2 2)")
	_assert_eq(prc_btn.text, "物價公報　2 份", "Q2 archive PRC count is 2")
	_assert_eq(ind_btn.text, "IND 工業　3 份", "Q2 archive IND count is 3 (IND-004, IND-004-A, IND-001)")
	_assert_eq(ral_btn.text, "RAL 鐵路　1 份", "Q2 archive RAL count is 1")
	_assert_eq(ber_btn.text, "BER 市政　1 份", "Q2 archive BER count is 1")

	ral_btn.pressed.emit()
	_assert_true(instance.find_child("PullArchiveBtn_RFM-1937-RAL-002", true, false) != null, "RAL filter shows RAL-002")
	_assert_true(instance.find_child("PullArchiveBtn_RFM-1938-IND-004", true, false) == null, "RAL filter hides IND-004")
	var ral_badge: Label = instance.find_child("narrative_intake_badge_RFM-1937-RAL-002", true, false) as Label
	_assert_true(ral_badge != null and ral_badge.text == "本季收發處新歸檔", "RAL-002 row renders intake badge")

	ind_btn.pressed.emit()
	_assert_true(instance.find_child("PullArchiveBtn_RFM-1938-IND-004", true, false) != null, "IND filter shows archived Q1 IND-004")
	var ind_badge: Label = instance.find_child("narrative_intake_badge_RFM-1938-IND-004", true, false) as Label
	_assert_true(ind_badge != null and ind_badge.text == "第 1 季已批歸檔", "IND-004 row renders quarter archive badge")

	root.remove_child(instance)
	instance.free()


func _test_stage8_3_prosecute_forfeiture_and_ledger_math() -> void:
	var legacy_cash: float = EconomyScript.calc_cash_end_b(0.0, 10.0, 6.0, 6.0, 0.0, 0.0, 0.0, 0.0, 0.0)
	_assert_approx(legacy_cash, 10.0, 0.001, "calc_cash_end_b backward compatible 9-arg default 0.0")
	var forfeit_cash: float = EconomyScript.calc_cash_end_b(0.0, 10.0, 6.0, 6.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5)
	_assert_approx(forfeit_cash, 11.5, 0.001, "calc_cash_end_b includes forfeiture_b +1.5")

	var s_kick := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_kick)
	var before_snap: Dictionary = s_kick.get_desk_treasury_snapshot()
	_assert_approx(float(before_snap.get("inflow_b", 0.0)), 16.0, 0.001, "Q1 initial inflow_b is 16.0")
	s_kick.call_phone("102", "DISPATCH_RUHR_AUDIT")
	var pros_res: Dictionary = s_kick.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(pros_res.get("prosecute_outcome", "")), "KICKBACK_EXPOSED", "Q1 kickback exposed")
	_assert_approx(float(pros_res.get("forfeiture_b", 0.0)), 1.5, 0.001, "apply_stamp returns forfeiture_b 1.5")
	_assert_approx(s_kick.get_state().quarter_forfeiture_b, 1.5, 0.001, "state.quarter_forfeiture_b is 1.5")
	_assert_approx(s_kick.get_state().cash_rm, 17.5, 0.001, "state.cash_rm reflects +1.5 forfeiture bonus")
	var after_snap: Dictionary = s_kick.get_desk_treasury_snapshot()
	_assert_approx(float(after_snap.get("inflow_b", 0.0)), 17.5, 0.001, "treasury snapshot inflow_b includes +1.5 forfeiture")

	var saved_json: String = JSON.stringify(s_kick.save_state_dict())
	var reloaded := SessionScript.new()
	reloaded.load_state_dict(JSON.parse_string(saved_json) as Dictionary)
	_assert_approx(reloaded.get_state().quarter_forfeiture_b, 1.5, 0.001, "quarter_forfeiture_b survives save/load")
	_assert_approx(reloaded.get_state().cash_rm, 17.5, 0.001, "reloaded cash_rm keeps +1.5 forfeiture")

	reloaded.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(reloaded, "HOME_DINNER", "WARN_GEORG_STEEL")
	var adv_res: Dictionary = reloaded.advance_to_next_quarter()
	_assert_true(bool(adv_res.get("ok", false)), "advance to Q2 ok")
	_assert_approx(reloaded.get_state().quarter_forfeiture_b, 0.0, 0.001, "quarter_forfeiture_b resets to 0.0 in Q2")

	var s_base := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_base)
	s_base.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	var base_res: Dictionary = s_base.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(base_res.get("prosecute_outcome", "")), "BASELINE_DISPUTE", "baseline-only returns BASELINE_DISPUTE")
	_assert_approx(float(base_res.get("forfeiture_b", -1.0)), 0.0, 0.001, "baseline-only forfeiture_b is 0.0")
	_assert_approx(s_base.get_state().quarter_forfeiture_b, 0.0, 0.001, "baseline-only state.quarter_forfeiture_b is 0.0")
	_assert_approx(s_base.get_state().cash_rm, 16.0, 0.001, "baseline-only cash_rm unchanged")

	var s_rej := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_rej)
	var rej_res: Dictionary = s_rej.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REJECT, {})
	_assert_approx(float(rej_res.get("forfeiture_b", -1.0)), 0.0, 0.001, "reject forfeiture_b is 0.0")
	_assert_approx(s_rej.get_state().quarter_forfeiture_b, 0.0, 0.001, "reject state.quarter_forfeiture_b is 0.0")

	var fb: Dictionary = s_kick.get_prosecute_feedback_data()
	_assert_eq(
		str(fb.get("kickback_notice_body", "")),
		"帝國審計院第二複核庭通報：憑馬丁現場密查便條揭發萊茵工業運輸社抽成鐵證，本案已正式立案查辦並查封追繳罰沒款 1.5 億馬克入庫。四年計畫署林德納處長已就本案遞交書面異議，本庭已併案存查。",
		"Q1 kickback_notice_body matches verbatim lock"
	)
	var ind_doc: Dictionary = s_kick.get_doc_data("RFM-1938-IND-004")
	_assert_eq(
		str((ind_doc.get("stamp_texts", {}) as Dictionary).get("prosecute", "")),
		"全案停撥，附紅筆實證移送審計院查辦分包商並查封追繳罰沒款入庫。",
		"IND-004 prosecute stamp text matches verbatim lock"
	)


func _test_stage8_3_morning_plain_brief_and_dedup_martin_strip() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var old_pb: Node = instance.find_child("MorningPaperPlainBriefPanel", true, false)
	_assert_true(old_pb == null, "MorningPaperPlainBriefPanel removed from newspaper")
	var note_prop: Control = instance.find_child("DeskMartinBriefNote", true, false) as Control
	var brief_ov: Control = instance.find_child("MartinBriefOverlay", true, false) as Control
	var brief_lbl: Label = instance.find_child("narrative_martin_brief_body", true, false) as Label
	_assert_true(note_prop != null and note_prop.visible, "Q1 DeskMartinBriefNote visible")
	_assert_true(brief_ov != null and brief_lbl != null, "MartinBriefOverlay and body exist")
	_assert_eq(
		brief_lbl.text,
		"長官，收發處剛送來兩份急件，共 40 億馬克；這季能動用的稅債只有 16 億。四年計畫署催得最急，市立醫院那張也等著開春動工。",
		"Q1 morning plain_brief verbatim in MartinBriefOverlay"
	)

	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_sync_all_visuals")
	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var dep_strip: Control = ind_card.find_child("DeputyAuditStrip", true, false) as Control
	var ev_lbl: Label = ind_card.find_child("narrative_doc_evidence", true, false) as Label
	_assert_true(dep_strip != null and dep_strip.visible, "DeputyAuditStrip visible after Martin dispatch")
	_assert_false(ev_lbl.visible, "duplicate narrative_doc_evidence hidden when DeputyAuditStrip visible")
	ind_card.call("show_evidence_summary", "重複測試文字")
	_assert_false(ev_lbl.visible, "show_evidence_summary does not re-show duplicate line after Martin audit")

	var s_manual := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_manual)
	s_manual.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	var inst_manual: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(inst_manual)
	inst_manual.set("session", s_manual)
	inst_manual.call("open_desk_document", "RFM-1938-IND-004")
	inst_manual.call("_sync_all_visuals")
	var manual_card: Control = inst_manual.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var manual_dep: Control = manual_card.find_child("DeputyAuditStrip", true, false) as Control
	var manual_ev: Label = manual_card.find_child("narrative_doc_evidence", true, false) as Label
	_assert_false(manual_dep.visible, "DeputyAuditStrip hidden when only manual red pencil used")
	_assert_true(manual_ev.visible, "narrative_doc_evidence visible when only manual red pencil used")
	root.remove_child(inst_manual)
	inst_manual.free()

	var s_q2 := SessionScript.new(SimConst.Q2_DATA_PATH)
	instance.set("session", s_q2)
	instance.call("_refresh_quarter_ui")
	_assert_true(note_prop.visible, "Q2 DeskMartinBriefNote visible")
	_assert_eq(
		brief_lbl.text,
		"長官，維也納的帳剛併進來，這季進帳多了些，有 24 億馬克。不過鐵路併軌跟第三軍區演訓兩張單子就要 40 億；外頭煤和肉的價錢，比開春又貴了一截。",
		"Q2 morning plain_brief verbatim in MartinBriefOverlay"
	)

	var s_q3 := SessionScript.new(SimConst.Q3_DATA_PATH)
	instance.set("session", s_q3)
	instance.call("_refresh_quarter_ui")
	_assert_true(note_prop.visible, "Q3 DeskMartinBriefNote visible with Stage 8.4 plain_brief")

	root.remove_child(instance)
	instance.free()


func _test_stage8_3_dual_column_receipt_and_klara_bill() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")

	instance.call("_execute_stamp", "RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	var receipt_conseq: Label = instance.find_child("receipt_prosecute_consequence", true, false) as Label
	var receipt_body: Label = instance.find_child("receipt_prosecute_body", true, false) as Label
	_assert_false(receipt_conseq.text.contains("撥款 0 億馬克"), "prosecute receipt consequence has no 撥款 0 億馬克")
	_assert_false(receipt_body.text.contains("留心後續施壓"), "prosecute receipt body has no 留心後續施壓")
	_assert_true(receipt_conseq.text.contains("1.5 億馬克入庫"), "prosecute receipt consequence mentions 1.5B forfeiture")

	var close_btn: Button = instance.find_child("CloseProsecuteReceiptBtn", true, false) as Button
	close_btn.pressed.emit()

	sess.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	sess.stop_at_1800()
	var ledger_ov: Control = instance.find_child("LedgerSettlementOverlay", true, false) as Control
	ledger_ov.call("open_for_session", sess, "settle")
	var forfeit_row: Control = ledger_ov.find_child("LedgerForfeitureRow", true, false) as Control
	var forfeit_val: Label = ledger_ov.find_child("ledger_forfeiture_val", true, false) as Label
	var ind_amt_lbl: Label = ledger_ov.find_child("ledger_doc_amt_RFM-1938-IND-004", true, false) as Label
	_assert_true(forfeit_row != null and forfeit_row.visible, "LedgerForfeitureRow visible on settlement")
	_assert_eq(forfeit_val.text, "+1.5", "LedgerForfeitureRow displays +1.5")
	_assert_eq(ind_amt_lbl.text, "停撥", "ledger doc detail prints 停撥 instead of -0.0")

	sess.apply_settlement_poison(0.0, 0.0, 0.0)
	sess.finalize_ledger_settlement()
	sess.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	var night_ov: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	night_ov.call("show_quarter_receipt", sess)
	var imp_col: Control = night_ov.find_child("ImperialLedgerCol", true, false) as Control
	var house_col: Control = night_ov.find_child("HouseholdBillCol", true, false) as Control
	var rec_ind_row: Label = night_ov.find_child("receipt_doc_row_RFM-1938-IND-004", true, false) as Label
	var rec_forf_val: Label = night_ov.find_child("receipt_forfeiture_val", true, false) as Label
	var klara_note: Label = night_ov.find_child("narrative_klara_bill_note", true, false) as Label
	_assert_true(imp_col != null and house_col != null, "dual columns ImperialLedgerCol and HouseholdBillCol exist")
	_assert_true(rec_ind_row != null and rec_ind_row.text.contains("停撥"), "receipt doc row shows 停撥")
	_assert_false(rec_ind_row.text.contains("0.0 億馬克"), "receipt doc row does not show 0.0 億馬克")
	_assert_true(rec_forf_val != null and rec_forf_val.text == "+1.5 億馬克", "receipt shows forfeiture bonus +1.5 億馬克")
	_assert_true(klara_note != null and klara_note.text.begins_with("克拉拉記："), "klara bill note rendered")
	var all_labels: Array = night_ov.find_children("*", "Label", true, false)
	var has_risk_word: bool = false
	var has_audit_status: bool = false
	for raw_l in all_labels:
		var l_txt: String = (raw_l as Label).text
		if l_txt.contains("風險總值"):
			has_risk_word = true
		if l_txt.contains("審計院存查狀態"):
			has_audit_status = true
	_assert_false(has_risk_word, "receipt removes raw 風險總值 system term")
	_assert_true(has_audit_status, "receipt shows human-readable 審計院存查狀態")

	sess.get_state().last_family_expense_rm = 1800.0
	sess.get_state().last_ration_rate = 0.95
	sess.get_state().last_inflation_index = 1.0
	night_ov.call("show_quarter_receipt", sess)
	_assert_true(klara_note.text.contains("盧卡斯換雙厚底鞋"), "stable tier Klara note")

	sess.get_state().last_family_expense_rm = 2250.0
	sess.get_state().last_inflation_index = 1.05
	night_ov.call("show_quarter_receipt", sess)
	_assert_true(klara_note.text.contains("入秋爐子得省著燒"), "tight tier Klara note")

	sess.get_state().last_family_expense_rm = 2700.0
	sess.get_state().last_ration_rate = 0.75
	night_ov.call("show_quarter_receipt", sess)
	_assert_true(klara_note.text.contains("銀茶匙當了"), "overdraft tier Klara note")
	_assert_true(night_ov.find_child("HouseholdOverdraftBadge", true, false) != null, "overdraft badge visible when family expense exceeds salary")

	root.remove_child(instance)
	instance.free()


func _test_stage8_3_5_martin_brief_note_and_clean_morning_paper() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	sess.mark_prologue_seen()
	sess.mark_onboarding_briefing_done()
	var paper_ov: Control = instance.find_child("MorningPaperOverlay", true, false) as Control
	var brief_ov: Control = instance.find_child("MartinBriefOverlay", true, false) as Control
	var note_prop: Control = instance.find_child("DeskMartinBriefNote", true, false) as Control
	_assert_true(instance.find_child("MorningPaperPlainBriefPanel", true, false) == null, "clean newspaper omits embedded brief")
	_assert_true(brief_ov != null and note_prop != null, "MartinBriefOverlay and DeskMartinBriefNote exist")
	_assert_true(note_prop.visible, "Q1 DeskMartinBriefNote visible")
	_assert_eq(sess.get_state().clock_minutes, 0, "clock starts at 0")

	instance.call("_show_focus_view", paper_ov)
	instance.call("_on_morning_paper_closed")
	_assert_true(brief_ov.visible, "MartinBriefOverlay auto-opens after closing morning paper")
	_assert_eq(sess.get_state().clock_minutes, 0, "auto-opening brief costs 0 minutes")
	_assert_eq(sess.get_state().phase, SimConst.PHASE_MORNING_PAPER, "phase waits until brief dismissed")

	var close_brief_btn: Button = instance.find_child("CloseMartinBriefBtn", true, false) as Button
	close_brief_btn.pressed.emit()
	_assert_false(brief_ov.visible, "MartinBriefOverlay closes on 收妥便條")
	_assert_eq(sess.get_state().phase, SimConst.PHASE_BUDGET_ALLOC, "phase advances to budget alloc after brief")
	_assert_eq(sess.get_state().clock_minutes, 0, "closing brief costs 0 minutes")

	sess.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	sess.complete_morning_filing()
	var clock_before: int = sess.get_state().clock_minutes
	instance.call("_on_prop_clicked", "martin_brief_note")
	_assert_true(brief_ov.visible, "clicking DeskMartinBriefNote reopens overlay")
	_assert_eq(sess.get_state().clock_minutes, clock_before, "reopening brief costs 0 minutes")
	close_brief_btn.pressed.emit()
	_assert_false(brief_ov.visible, "reopened brief closes cleanly")

	var q3_sess := SessionScript.new(SimConst.Q3_DATA_PATH)
	instance.set("session", q3_sess)
	instance.set("_martin_brief_auto_shown_quarter", -1)
	instance.call("_refresh_quarter_ui")
	_assert_true(note_prop.visible, "Q3 shows DeskMartinBriefNote")
	instance.call("_on_morning_paper_closed")
	_assert_true(brief_ov.visible, "Q3 auto-opens MartinBriefOverlay")

	root.remove_child(instance)
	instance.free()


func _test_stage8_3_5_desk_calc_sheet_breakdown_and_preview() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	sess.get_state().quarter_start_cash_b = 3.0
	instance.call("open_desk_document", "RFM-1938-IND-004")
	instance.call("_sync_all_visuals")

	var carry_lbl: Label = instance.find_child("ledger_calc_carryover_val", true, false) as Label
	var reg_lbl: Label = instance.find_child("ledger_calc_regular_val", true, false) as Label
	var alloc_lbl: Label = instance.find_child("ledger_calc_allocated_val", true, false) as Label
	var prev_key: Label = instance.find_child("ledger_calc_preview_key", true, false) as Label
	var prev_val: Label = instance.find_child("ledger_calc_preview_val", true, false) as Label
	var total_val: Label = instance.find_child("ledger_calc_total_val", true, false) as Label
	_assert_eq(carry_lbl.text, "+3.0 億", "calc sheet separates carryover surplus")
	_assert_eq(reg_lbl.text, "+16.0 億", "calc sheet lists regular tax and bond")
	_assert_eq(alloc_lbl.text, "0.0 億", "calc sheet lists approved spending")
	_assert_eq(total_val.text, "+19.0 億", "calc sheet total includes carryover")

	var snap_no_ev: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE)
	_assert_approx(float(snap_no_ev.get("preview_forfeiture_b", -1.0)), 0.0, 0.001, "unproven prosecute previews 0 forfeiture")
	_assert_approx(float(snap_no_ev.get("preview_balance_b", 0.0)), 19.0, 0.001, "unproven prosecute keeps 19.0B")
	instance.call("_set_preview_stamp", SimConst.STAMP_PROSECUTE)
	_assert_eq(prev_key.text, "此案處置", "unproven prosecute preview key")
	_assert_eq(prev_val.text, "停撥", "unproven prosecute preview value")
	_assert_eq(total_val.text, "+19.0 億", "unproven prosecute total unchanged")
	_assert_eq((instance.find_child("narrative_stamp_hover_hint", true, false) as Label).text, "本案尚無鐵證：停撥並移送審計院將遭退件並記失職，建議先查證", "unproven prosecute tooltip")

	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	var snap_with_ev: Dictionary = sess.get_desk_treasury_snapshot("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE)
	_assert_approx(float(snap_with_ev.get("preview_forfeiture_b", 0.0)), 1.5, 0.001, "proven prosecute previews +1.5B forfeiture")
	_assert_approx(float(snap_with_ev.get("preview_balance_b", 0.0)), 20.5, 0.001, "proven prosecute adds +1.5B to preview balance")
	instance.call("_set_preview_stamp", SimConst.STAMP_PROSECUTE)
	_assert_eq(prev_key.text, "此案停撥，查封罰沒", "proven prosecute preview key")
	_assert_eq(prev_val.text, "+1.5 億", "proven prosecute preview value")
	_assert_eq(total_val.text, "+20.5 億", "proven prosecute total adds forfeiture")
	_assert_eq((instance.find_child("narrative_stamp_hover_hint", true, false) as Label).text, "本案已附鐵證：停撥並移送審計院，立案後查封罰沒，本官免責", "proven prosecute tooltip")

	var q2_sess := SessionScript.new(SimConst.Q2_DATA_PATH)
	_assert_eq(str(q2_sess.get_doc_data("RFM-1938-RAL-011").get("plain_consequence", "")), "", "Q2 RAL-011 has no static plain_consequence")
	_assert_eq(str(q2_sess.get_doc_data("RFM-1938-WAR-007").get("plain_consequence", "")), "", "Q2 WAR-007 has no static plain_consequence")

	var q2_ral_card_script = load("res://ui/paper_card.gd")
	var q2_card = q2_ral_card_script.new()
	q2_card.call("setup_desk_document", q2_sess.get_doc_data("RFM-1938-RAL-011"))
	root.add_child(q2_card)
	_assert_true(q2_card.find_child("ConsequenceStrip", true, false) == null, "empty plain_consequence hides ConsequenceStrip")
	q2_card.queue_free()

	root.remove_child(instance)
	instance.free()


func _test_stage8_3_5_budget_four_pillar_feedback() -> void:
	var s_def := SessionScript.new(SimConst.Q1_DATA_PATH)
	s_def.complete_morning_paper()
	s_def.submit_budget_allocation(SimConst.DEFAULT_BUDGET_ALLOC_RATIOS)
	var st_def := s_def.get_state()
	_assert_approx(st_def.quarter_reserve_cash_b, 0.0, 0.001, "default budget reserve cash is 0.0")
	_assert_approx(st_def.next_quarter_ind_tax_bonus_b, 0.0, 0.001, "default budget next tax bonus is 0.0")
	_assert_false(bool(st_def.flags.get("BUDGET_WAR_UNDER_REDLINE", false)), "default WAR not under redline")
	_assert_false(bool(st_def.flags.get("BUDGET_IND_UNDER_REDLINE", false)), "default IND not under redline")
	_assert_approx(float(st_def.faction_w.get(SimConst.FACTION_MILITARY, 0.0)), 0.0, 0.001, "default WAR hostility 0")

	for q_path in [SimConst.Q1_DATA_PATH, SimConst.Q2_DATA_PATH]:
		var s_qdef := SessionScript.new(q_path)
		s_qdef.complete_morning_paper()
		var q_depts: Array = s_qdef.get_budget_hints_data().get("departments", [])
		var q_pcts: Dictionary = {}
		for d in q_depts:
			q_pcts[str((d as Dictionary).get("department_id", ""))] = float((d as Dictionary).get("baseline_pct", 0.0))
		_assert_true(bool(s_qdef.submit_five_dept_budget(q_pcts).get("ok", false)), "default five-dept budget ok for " + q_path)
		var st_qdef := s_qdef.get_state()
		_assert_approx(st_qdef.quarter_reserve_cash_b, 0.0, 0.001, "default reserve cash 0.0 for " + q_path)
		_assert_false(bool(st_qdef.flags.get("BUDGET_WAR_UNDER_REDLINE", false)), "default WAR not under redline for " + q_path)
		_assert_false(bool(st_qdef.flags.get("BUDGET_IND_UNDER_REDLINE", false)), "default IND not under redline for " + q_path)

	var s_war := SessionScript.new(SimConst.Q1_DATA_PATH)
	s_war.complete_morning_paper()
	s_war.submit_budget_allocation({"WAR": 0.25, "IND": 0.35, "CIVIL": 0.15, "RESERVE": 0.25})
	var st_war := s_war.get_state()
	_assert_true(bool(st_war.flags.get("BUDGET_WAR_UNDER_REDLINE", false)), "WAR < 30% triggers redline flag")
	_assert_approx(float(st_war.faction_w.get(SimConst.FACTION_MILITARY, 0.0)), 0.25, 0.001, "WAR < 30% adds hostility")
	_assert_approx(st_war.next_quarter_ind_tax_bonus_b, 0.5, 0.001, "IND 35% queues +0.5B next quarter tax")
	_assert_approx(st_war.quarter_reserve_cash_b, 1.0, 0.001, "RESERVE 25% immediately grants +1.0B reserve cash")
	_assert_approx(st_war.cash_rm, 17.0, 0.001, "calc_cash_end_b includes quarter_reserve_cash_b")
	var snap_res: Dictionary = s_war.get_desk_treasury_snapshot()
	_assert_approx(float(snap_res.get("reserve_cash_b", 0.0)), 1.0, 0.001, "snapshot exposes reserve_cash_b")
	_assert_approx(float(snap_res.get("inflow_b", 0.0)), 17.0, 0.001, "snapshot inflow_b includes reserve_cash_b")

	var saved_json: String = JSON.stringify(s_war.save_state_dict())
	var reloaded := SessionScript.new()
	reloaded.load_state_dict(JSON.parse_string(saved_json) as Dictionary)
	_assert_approx(reloaded.get_state().quarter_reserve_cash_b, 1.0, 0.001, "quarter_reserve_cash_b serialized")
	_assert_approx(reloaded.get_state().next_quarter_ind_tax_bonus_b, 0.5, 0.001, "next_quarter_ind_tax_bonus_b serialized")

	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	instance.set("session", s_war)
	var notices: Array = instance.call("_collect_notices")
	var has_war_notice: bool = false
	for n in notices:
		if str((n as Dictionary).get("short_label", "")) == "陸軍質詢":
			has_war_notice = true
	_assert_true(has_war_notice, "notice board pins red 陸軍質詢 when WAR < 30%")

	s_war.complete_morning_filing()
	s_war.stop_at_1800()
	s_war.apply_settlement_poison(23.0, 0.0, 0.0)
	s_war.finalize_ledger_settlement()
	s_war.commit_night_dialogue_choice("HOME_DINNER", "WARN_GEORG_STEEL")
	var adv_res: Dictionary = s_war.advance_to_next_quarter()
	_assert_true(bool(adv_res.get("ok", false)), "Q1 advances to Q2 with IND tax bonus")
	_assert_approx(s_war.get_state().quarter_tax_b, 14.5, 0.001, "Q2 base tax 14.0 + 0.5 IND bonus = 14.5")
	_assert_approx(s_war.get_state().quarter_reserve_cash_b, 0.0, 0.001, "quarter_reserve_cash_b resets in Q2")
	_assert_approx(s_war.get_state().next_quarter_ind_tax_bonus_b, 0.0, 0.001, "next_quarter_ind_tax_bonus_b resets in Q2")
	_assert_false(bool(s_war.get_state().flags.get("BUDGET_WAR_UNDER_REDLINE", false)), "WAR redline flag cleared in Q2")

	var s_ui := SessionScript.new(SimConst.Q1_DATA_PATH)
	instance.set("session", s_ui)
	instance.call("_refresh_quarter_ui")
	(instance.find_child("BudgetSlider_WAR", true, false) as HSlider).value = 25.0
	(instance.find_child("BudgetSlider_IND", true, false) as HSlider).value = 35.0
	(instance.find_child("BudgetSlider_RAL", true, false) as HSlider).value = 15.0
	(instance.find_child("BudgetSlider_CIV", true, false) as HSlider).value = 15.0
	(instance.find_child("BudgetSlider_BER", true, false) as HSlider).value = 10.0
	instance.call("_update_budget_readout")
	_assert_true((instance.find_child("ledger_budget_conseq_WAR", true, false) as Label).text.contains("低於軍方底線 30%"), "WAR live conseq text uses 30%")
	_assert_true((instance.find_child("ledger_budget_conseq_IND", true, false) as Label).text.contains("0.5 億馬克"), "IND live conseq text")
	var civ_conseq_txt: String = (instance.find_child("ledger_budget_conseq_CIV", true, false) as Label).text
	_assert_true(civ_conseq_txt.contains("自家預估開銷") and civ_conseq_txt.contains("季薪 2500 馬克"), "CIV live conseq text includes salary anchor")
	var res_conseq_txt: String = (instance.find_child("ledger_budget_conseq_RESERVE", true, false) as Label).text
	_assert_true(res_conseq_txt.contains("逾 20% 基準") and res_conseq_txt.contains("+1.0 億馬克"), "RESERVE live conseq text above 20% baseline")
	(instance.find_child("BudgetSlider_RAL", true, false) as HSlider).value = 10.0
	(instance.find_child("BudgetSlider_CIV", true, false) as HSlider).value = 20.0
	instance.call("_update_budget_readout")
	var res_base_txt: String = (instance.find_child("ledger_budget_conseq_RESERVE", true, false) as Label).text
	_assert_true(res_base_txt.contains("未逾 20% 基準") and res_base_txt.contains("無額外機動儲備調撥"), "RESERVE live conseq text at 20% baseline")

	root.remove_child(instance)
	instance.free()


func _test_stage8_4_copy_polish_and_ui_sweep() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)

	var budget_ov: Control = instance.find_child("BudgetAllocOverlay", true, false) as Control
	var found_budget_title: bool = false
	for raw_l in budget_ov.find_children("*", "Label", true, false):
		if (raw_l as Label).text == "季度預算配置":
			found_budget_title = true
	_assert_true(found_budget_title, "budget overlay title is 季度預算配置")
	var submit_btn: Button = instance.find_child("SubmitBudgetBtn", true, false) as Button
	var fill_btn: Button = instance.find_child("FillRemainBudgetBtn", true, false) as Button
	_assert_eq(submit_btn.text, "簽發分配令", "budget submit button is 簽發分配令")
	_assert_true(fill_btn.disabled, "FillRemainBudgetBtn disabled when sum is 100%")
	(instance.find_child("BudgetSlider_WAR", true, false) as HSlider).value = 25.0
	instance.call("_update_budget_readout")
	_assert_false(fill_btn.disabled, "FillRemainBudgetBtn enabled when sum != 100%")
	(instance.find_child("BudgetSlider_WAR", true, false) as HSlider).value = 30.0
	instance.call("_update_budget_readout")
	_assert_true(fill_btn.disabled, "FillRemainBudgetBtn disabled again at 100%")

	var calc_toggle: Button = instance.find_child("CalcSheetToggleBtn", true, false) as Button
	_assert_eq(calc_toggle.text, "收合", "CalcSheetToggleBtn expanded text is 收合")
	instance.call("_toggle_calc_sheet_collapsed")
	_assert_eq(calc_toggle.text, "速算單", "CalcSheetToggleBtn collapsed text is 速算單")
	instance.call("_toggle_calc_sheet_collapsed")
	_assert_eq(calc_toggle.text, "收合", "CalcSheetToggleBtn restores 收合")

	var pin_node: Node = instance.find_child("MartinBriefPin", true, false)
	_assert_true(pin_node != null and not (pin_node is ColorRect), "MartinBriefPin is custom-drawn Control, not ColorRect")

	var sess: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(sess)
	instance.call("open_desk_document", "RFM-1938-IND-004")
	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var conseq_strip: Control = ind_card.find_child("ConsequenceStrip", true, false) as Control
	_assert_true(conseq_strip != null and conseq_strip.visible, "ConsequenceStrip visible before evidence")
	sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1937-IND-001", "cracking_pipe_unit_price")
	instance.call("_sync_all_visuals")
	_assert_false(conseq_strip.visible, "ConsequenceStrip hides once evidence_found is true")

	instance.call("_set_preview_stamp", SimConst.STAMP_PROSECUTE)
	var pros_btn: Node = instance.find_child("StampBtn_" + SimConst.STAMP_PROSECUTE, true, false)
	_assert_true(pros_btn != null and bool(pros_btn.get("is_previewed")), "previewed stamp button highlighted")
	instance.call("_clear_preview_stamp")
	_assert_false(bool(pros_btn.get("is_previewed")), "preview highlight cleared")

	var brief_ov: Control = instance.find_child("MartinBriefOverlay", true, false) as Control
	var note_prop: Control = instance.find_child("DeskMartinBriefNote", true, false) as Control
	var brief_lbl: Label = instance.find_child("narrative_martin_brief_body", true, false) as Label
	var q_paths: Array[String] = [
		SimConst.Q3_DATA_PATH,
		SimConst.Q4_DATA_PATH,
		SimConst.Q5_DATA_PATH,
		SimConst.Q6_DATA_PATH,
	]
	for qp in q_paths:
		var qs := SessionScript.new(qp)
		instance.set("session", qs)
		instance.set("_martin_brief_auto_shown_quarter", -1)
		instance.call("_refresh_quarter_ui")
		var pb: String = str((qs.get_quarter_data().get("morning_paper", {}) as Dictionary).get("plain_brief", ""))
		_assert_true(not pb.is_empty(), "non-empty plain_brief in " + qp)
		_assert_true(note_prop.visible, "DeskMartinBriefNote visible for " + qp)
		_assert_eq(brief_lbl.text, pb, "MartinBriefOverlay body synced for " + qp)
		instance.call("_on_morning_paper_closed")
		_assert_true(brief_ov.visible, "MartinBriefOverlay auto-opens for " + qp)
		_assert_eq(qs.get_state().clock_minutes, 0, "auto-opening brief costs 0 minutes for " + qp)
		brief_ov.visible = false

	var q5_night_txt: String = FileAccess.get_file_as_string("res://data/narrative/q5/06_berlin_night.json")
	_assert_true(q5_night_txt.contains("3.5 億"), "q5 night script uses 3.5 億")
	_assert_false(q5_night_txt.contains("35 億"), "q5 night script removes 35 億 typo")

	var q1_dos_txt: String = FileAccess.get_file_as_string("res://data/narrative/q1/04_dossiers_and_archives.json")
	_assert_false(q1_dos_txt.contains("02 v1.5"), "q1 dossiers omit internal 02 v1.5 note")
	_assert_false(q1_dos_txt.contains("待定佔位"), "q1 dossiers omit internal 待定佔位 note")

	var s_b := SessionScript.new(SimConst.Q1_DATA_PATH)
	instance.set("session", s_b)
	instance.call("_refresh_quarter_ui")
	(instance.find_child("BudgetSlider_WAR", true, false) as HSlider).value = 30.0
	(instance.find_child("BudgetSlider_IND", true, false) as HSlider).value = 25.0
	(instance.find_child("BudgetSlider_RAL", true, false) as HSlider).value = 10.0
	(instance.find_child("BudgetSlider_CIV", true, false) as HSlider).value = 25.0
	(instance.find_child("BudgetSlider_BER", true, false) as HSlider).value = 10.0
	instance.call("_update_budget_readout")
	var eff_labels: Dictionary = instance.get("_budget_effect_labels") as Dictionary
	_assert_eq((eff_labels["RAL"] as Label).text, "幹線運力與基建", "RAL right column at 20% sum")
	_assert_eq((eff_labels["BER"] as Label).text, "市政日常與防空", "BER right column at 20% sum")
	_assert_true((eff_labels["CIV"] as Label).text.begins_with("尚餘"), "CIV right column shows 尚餘 when affordable without duplicating 自家開銷")
	var civ_conseq: String = (instance.find_child("ledger_budget_conseq_CIV", true, false) as Label).text
	_assert_true(civ_conseq.contains("馬克，季薪"), "CIV conseq includes 馬克 unit on estimated family expense")
	(instance.find_child("BudgetSlider_RAL", true, false) as HSlider).value = 15.0
	(instance.find_child("BudgetSlider_CIV", true, false) as HSlider).value = 20.0
	instance.call("_update_budget_readout")
	_assert_eq((eff_labels["RAL"] as Label).text, "超額併入機動儲備", "RAL right column above 20% sum with ral > 10")
	_assert_eq((eff_labels["BER"] as Label).text, "市政日常與防空", "BER right column stays distinct when ber <= 10")
	(instance.find_child("BudgetSlider_BER", true, false) as HSlider).value = 15.0
	(instance.find_child("BudgetSlider_CIV", true, false) as HSlider).value = 15.0
	instance.call("_update_budget_readout")
	_assert_eq((eff_labels["BER"] as Label).text, "超額併入機動儲備", "BER right column above 20% sum with ber > 10")
	(instance.find_child("BudgetSlider_CIV", true, false) as HSlider).value = 5.0
	instance.call("_update_budget_readout")
	_assert_eq((eff_labels["CIV"] as Label).text, "須動用家底", "CIV right column shows 須動用家底 when exceeding salary")
	var res_lbl_txt: String = (instance.find_child("ledger_budget_conseq_RESERVE", true, false) as Label).text
	_assert_true(res_lbl_txt.contains("鐵路 + 內政") and not res_lbl_txt.contains("＋"), "RESERVE summary uses consistent halfwidth +")

	var card_script = load("res://ui/paper_card.gd")
	var arch_old = card_script.new()
	arch_old.call("setup_archive_document", {"doc_id": "RFM-1937-IND-001", "title": "1937 年度工業基準表"})
	root.add_child(arch_old)
	_assert_eq((arch_old.find_child("ArchiveTagLabel_RFM-1937-IND-001", true, false) as Label).text, "歷史舊檔・僅供比對", "historical archive card tag")
	arch_old.queue_free()

	var arch_copy = card_script.new()
	arch_copy.call("setup_archive_document", {"doc_id": "RFM-1938-RAL-011-A", "title": "鐵路局機務處內部抄件"})
	root.add_child(arch_copy)
	_assert_eq((arch_copy.find_child("ArchiveTagLabel_RFM-1938-RAL-011-A", true, false) as Label).text, "當季密查・馬丁抄件", "Martin audit copy card tag")
	arch_copy.queue_free()

	root.remove_child(instance)
	instance.free()


func _enter_q7_desk_review(sess: SessionScript) -> void:
	sess.complete_morning_paper()
	sess.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 15, "BER": 11})
	sess.complete_morning_filing()


func _test_stage9_q7_act1_finale() -> void:
	var q1_raw: String = FileAccess.get_file_as_string(SimConst.Q1_DATA_PATH)
	var q2_raw: String = FileAccess.get_file_as_string(SimConst.Q2_DATA_PATH)
	_assert_true(q1_raw.contains("萊茵工業運輸社，鐵證已附卷。"), "Q1 Martin conclusion trimmed")
	_assert_false(q1_raw.contains("可直接核減或移送立案"), "Q1 Martin conclusion has no button-guide suffix")
	_assert_true(q2_raw.contains("沿線行館修繕，鐵證已附卷。"), "Q2 Martin conclusion trimmed")
	_assert_false(q2_raw.contains("可直接核減或移送立案"), "Q2 Martin conclusion has no button-guide suffix")

	var s_base := SessionScript.new(SimConst.Q7_DATA_PATH)
	_assert_eq(s_base.get_state().quarter_index, 7, "Q7 loads quarter_index 7")
	_assert_eq(s_base.get_loaded_narrative_files().size(), 6, "Q7 loads all 6 narrative files")
	_assert_false(SimConst.has_next_quarter(7), "no Q8 registered after Q7")
	_assert_true(str((s_base.get_quarter_data().get("morning_paper", {}) as Dictionary).get("plain_brief", "")).contains("55 億急件"), "Q7 morning paper plain_brief verbatim")
	var q7_doc_a: Dictionary = s_base.get_doc_data("RFM-1939-IND-031")
	_assert_true(str(q7_doc_a.get("sample_title", "")).contains("初夏停爐註銷"), "branch A sample title")
	_assert_true(str((q7_doc_a.get("fields", {}).get("berlin_annex_line12", {}) as Dictionary).get("value_text", "")).contains("不涉整併撥款"), "branch A line 12 text")
	_enter_q7_desk_review(s_base)
	var war_app: Dictionary = s_base.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_APPROVE, {})
	_assert_eq(float(war_app.get("allocated_b", 0.0)), 55.0, "WAR-029 approve allocates 55B")
	_assert_true(bool(s_base.get_state().flags.get("flag_q7_war_mobilization_approved", false)), "flag_q7_war_mobilization_approved set")
	var ind_a_app: Dictionary = s_base.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(ind_a_app.get("ok", false)), "IND-031 branch A approve ok")
	_assert_true(bool(s_base.get_state().flags.get("flag_q7_georg_already_closed", false)), "branch A approve sets flag_q7_georg_already_closed")
	_assert_eq(s_base.get_state().family_estrangement, 0, "branch A approve does not add estrangement")

	var s_war_cut := SessionScript.new(SimConst.Q7_DATA_PATH)
	_enter_q7_desk_review(s_war_cut)
	var w_cut_res: Dictionary = s_war_cut.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_REDUCE, {})
	_assert_eq(float(w_cut_res.get("allocated_b", 0.0)), 45.0, "WAR-029 reduce allocates 45B")
	_assert_true(bool(s_war_cut.get_state().flags.get("flag_q7_war_reduced", false)), "flag_q7_war_reduced set")
	_assert_true(abs(float(s_war_cut.get_state().faction_w.get(SimConst.FACTION_MILITARY, 0.0)) - 0.8) < 0.001, "WAR-029 reduce adds 0.8 WALTER hostility")

	var s_war_grey := SessionScript.new(SimConst.Q7_DATA_PATH)
	_enter_q7_desk_review(s_war_grey)
	var w_grey_res: Dictionary = s_war_grey.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_GREY_PEN, {})
	_assert_eq(float(w_grey_res.get("allocated_b", 0.0)), 45.0, "WAR-029 grey pen allocates 45B")
	_assert_true(bool(s_war_grey.get_state().flags.get("flag_q7_war_grey_pen", false)), "flag_q7_war_grey_pen set")
	_assert_true(abs(s_war_grey.get_state().audit_cracks - 1.0) < 0.001, "WAR-029 grey pen adds 1.0 audit crack")
	var ind_pros_a: Dictionary = s_war_grey.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(ind_pros_a.get("prosecute_outcome", "")), "UNPROVEN", "IND-031 branch A prosecute rejected")
	_assert_true(abs(s_war_grey.get_state().audit_cracks - 2.0) < 0.001, "IND-031 prosecute adds 1.0 audit crack")

	var s_war_pros := SessionScript.new(SimConst.Q7_DATA_PATH)
	_enter_q7_desk_review(s_war_pros)
	var wp_res: Dictionary = s_war_pros.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(wp_res.get("prosecute_outcome", "")), "UNPROVEN", "WAR-029 prosecute unproven")
	_assert_true(abs(s_war_pros.get_state().audit_cracks - 1.0) < 0.001, "WAR-029 prosecute adds 1.0 audit crack")
	var wr_res: Dictionary = s_war_pros.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_GREY_PEN, {})
	_assert_eq(float(wr_res.get("allocated_b", 0.0)), 13.5, "IND-031 grey pen allocates 13.5B")

	var s_b_cut := SessionScript.new(SimConst.Q7_DATA_PATH)
	s_b_cut.get_state().flags["FLAG_GEORG_SHOP_ALIVE_Q7"] = true
	s_b_cut.get_state().flags["FLAG_KRAUSE_LATE_1"] = true
	s_b_cut.get_state().flags["FLAG_KRAUSE_LATE_2"] = true
	var q7_doc_b: Dictionary = s_b_cut.get_doc_data("RFM-1939-IND-031")
	_assert_true(str(q7_doc_b.get("sample_title", "")).contains("列入併購移交"), "branch B sample title")
	_enter_q7_desk_review(s_b_cut)
	s_b_cut.get_state().clock_minutes = SimConst.DEPUTY_OVERTIME_THRESHOLD_MIN + 10
	var audit_res: Dictionary = s_b_cut.call_phone("102", "DISPATCH_CONSOLIDATION_AUDIT")
	_assert_eq(str(audit_res.get("created_archive_id", "")), "RFM-1939-IND-031-A", "102 audit creates IND-031-A")
	_assert_true(bool(s_b_cut.get_state().flags.get("FLAG_KRAUSE_LATE_6", false)), "late 102 sets FLAG_KRAUSE_LATE_6")
	_assert_true(bool(s_b_cut.get_state().flags.get("FLAG_KRAUSE_RESENTMENT_1", false)), "3+ late flags set FLAG_KRAUSE_RESENTMENT_1")
	var ind_b_pros := SessionScript.new(SimConst.Q7_DATA_PATH)
	ind_b_pros.get_state().flags["FLAG_GEORG_SHOP_ALIVE_Q7"] = true
	_enter_q7_desk_review(ind_b_pros)
	ind_b_pros.call_phone("102", "DISPATCH_CONSOLIDATION_AUDIT")
	var bp_res: Dictionary = ind_b_pros.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_PROSECUTE, {})
	_assert_eq(str(bp_res.get("prosecute_outcome", "")), "UNPROVEN", "IND-031 branch B prosecute still unproven after audit")
	_assert_true(abs(ind_b_pros.get_state().audit_cracks - 1.0) < 0.001, "IND-031 branch B prosecute adds 1.0 audit crack")

	var ind_b_cut: Dictionary = s_b_cut.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_REDUCE, {})
	_assert_eq(float(ind_b_cut.get("allocated_b", 0.0)), 13.5, "IND-031 branch B reduce allocates 13.5B")
	_assert_true(bool(s_b_cut.get_state().flags.get("FLAG_Q7_GEORG_SAVED_BY_CUT", false)), "branch B cut sets FLAG_Q7_GEORG_SAVED_BY_CUT")
	_assert_true(bool(s_b_cut.get_state().flags.get("FLAG_Q10_GEORG_COPPER_ARC", false)), "branch B cut sets FLAG_Q10_GEORG_COPPER_ARC")
	_assert_true(abs(float(s_b_cut.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0)) - 0.6) < 0.001, "branch B cut adds 0.6 LINDNER hostility")
	_assert_true(abs(s_b_cut.get_state().audit_cracks) < 0.001, "branch B cut has zero audit crack")

	var s_b_grey := SessionScript.new(SimConst.Q7_DATA_PATH)
	s_b_grey.get_state().flags["FLAG_GEORG_SHOP_ALIVE_Q7"] = true
	_enter_q7_desk_review(s_b_grey)
	s_b_grey.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_GREY_PEN, {})
	_assert_true(bool(s_b_grey.get_state().flags.get("FLAG_Q7_GEORG_SAVED_BY_GREY_PEN", false)), "branch B grey pen sets FLAG_Q7_GEORG_SAVED_BY_GREY_PEN")
	_assert_true(bool(s_b_grey.get_state().flags.get("FLAG_Q10_GEORG_COPPER_ARC", false)), "branch B grey pen sets FLAG_Q10_GEORG_COPPER_ARC")
	_assert_true(abs(s_b_grey.get_state().audit_cracks - 1.0) < 0.001, "branch B grey pen adds 1.0 audit crack")
	_assert_true(abs(float(s_b_grey.get_state().faction_w.get(SimConst.FACTION_INDUSTRY, 0.0))) < 0.001, "branch B grey pen does not upset Lindner")

	var s_ot := SessionScript.new(SimConst.Q7_DATA_PATH)
	s_ot.get_state().family_estrangement = 2
	_enter_q7_desk_review(s_ot)
	s_ot.continue_overtime()
	_assert_true(bool(s_ot.get_state().flags.get("FLAG_ACT1_OVERTIME_COLD_KLARA", false)), "3rd overtime sets FLAG_ACT1_OVERTIME_COLD_KLARA")
	_assert_true(str(s_ot.get_family_photo_back_note().get("raw_text", "")).contains("——K."), "cold family photo note signed K.")
	s_ot.finish_overtime_to_settlement()
	var ot_def: float = max(0.0, -s_ot.get_state().cash_rm)
	s_ot.apply_settlement_poison(ot_def, 0.0, 0.0)
	var ot_fin: Dictionary = s_ot.finalize_ledger_settlement()
	_assert_eq(str(ot_fin.get("phase", "")), SimConst.PHASE_QUARTER_COMPLETE, "Q7 overtime skips Berlin night directly")
	_assert_false(bool(s_ot.get_state().flags.get("FLAG_ERICH_FAREWELL_SEEN", false)), "FLAG_ERICH_FAREWELL_SEEN remains false after overtime")
	var next_res: Dictionary = s_ot.advance_to_next_quarter()
	_assert_false(bool(next_res.get("ok", false)), "advancing past Q7 safely returns error without crash")

	var s_erich := SessionScript.new(SimConst.Q7_DATA_PATH)
	_enter_q7_desk_review(s_erich)
	s_erich.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_APPROVE, {})
	s_erich.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_APPROVE, {})
	s_erich.stop_at_1800()
	s_erich.apply_settlement_poison(max(0.0, -s_erich.get_state().cash_rm), 0.0, 0.0)
	s_erich.finalize_ledger_settlement()
	_assert_eq(s_erich.get_night_branch_key_for_choice("BECKER_CAFE_ERICH_FAREWELL"), "default", "Erich cafe branch key resolves to default")
	var cafe_res: Dictionary = s_erich.commit_night_dialogue_choice("BECKER_CAFE_ERICH_FAREWELL", "ERICH_WARN_WAR_REAL")
	_assert_true(bool(cafe_res.get("ok", false)), "Erich farewell cafe choice ok")
	_assert_true(bool(s_erich.get_state().flags.get("FLAG_ERICH_FAREWELL_SEEN", false)), "FLAG_ERICH_FAREWELL_SEEN set")
	_assert_true(s_erich.get_state().drawer_items.has("ITEM_ERICH_LIGHTER_1930"), "silver lighter added to drawer_items")
	_assert_eq(str(s_erich.get_drawer_item_meta("ITEM_ERICH_LIGHTER_1930").get("title", "")), "埃里希的銀質打火機", "drawer lighter meta normalized")

	var s_home_cold := SessionScript.new(SimConst.Q7_DATA_PATH)
	s_home_cold.get_state().flags["FLAG_GEORG_SHOP_ALIVE_Q7"] = true
	_enter_q7_desk_review(s_home_cold)
	s_home_cold.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_APPROVE, {})
	s_home_cold.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(s_home_cold.get_state().flags.get("flag_q7_georg_annexed_today", false)), "branch B approve sets flag_q7_georg_annexed_today")
	s_home_cold.stop_at_1800()
	s_home_cold.apply_settlement_poison(max(0.0, -s_home_cold.get_state().cash_rm), 0.0, 0.0)
	s_home_cold.finalize_ledger_settlement()
	_assert_eq(s_home_cold.get_night_branch_key_for_choice("HOME_KLARA_PANTRY"), "if_georg_annexed_today", "annexed branch overrides cold/default")
	var cold_reply_res: Dictionary = s_home_cold.commit_night_dialogue_choice("HOME_KLARA_PANTRY", "KLARA_HELP_SEAL_TINS")
	var cold_reps: Array = cold_reply_res.get("resolved_replies", [])
	_assert_true(cold_reps.size() > 0 and str((cold_reps[0] as Dictionary).get("text", "")).contains("你要吃自己盛吧"), "cold branch uses replies_cold")

	var s_home_warm := SessionScript.new(SimConst.Q7_DATA_PATH)
	_enter_q7_desk_review(s_home_warm)
	s_home_warm.apply_stamp("RFM-1939-WAR-029", SimConst.STAMP_APPROVE, {})
	s_home_warm.apply_stamp("RFM-1939-IND-031", SimConst.STAMP_APPROVE, {})
	s_home_warm.stop_at_1800()
	s_home_warm.apply_settlement_poison(max(0.0, -s_home_warm.get_state().cash_rm), 0.0, 0.0)
	s_home_warm.finalize_ledger_settlement()
	_assert_eq(s_home_warm.get_night_branch_key_for_choice("HOME_KLARA_PANTRY"), "default", "warm branch default")
	var warm_reply_res: Dictionary = s_home_warm.commit_night_dialogue_choice("HOME_KLARA_PANTRY", "KLARA_HELP_SEAL_TINS")
	var warm_reps: Array = warm_reply_res.get("resolved_replies", [])
	_assert_true(warm_reps.size() > 0 and str((warm_reps[0] as Dictionary).get("text", "")).contains("你手好涼"), "warm branch uses replies")


func _test_stage9_playtest_bugfixes_regression() -> void:
	var packed: Resource = load("res://scenes/main_office.tscn")
	var instance: Control = (packed as PackedScene).instantiate() as Control
	root.add_child(instance)
	var sess: SessionScript = instance.get("session") as SessionScript
	sess.mark_prologue_seen()
	sess.mark_onboarding_briefing_done()
	_enter_q1_desk_review(sess)
	instance.call("_refresh_quarter_ui")

	instance.call("open_desk_document", "RFM-1938-IND-004")
	sess.pull_archive_doc("RFM-1938-PRC-Q1")
	instance.call("_ensure_archive_card_on_desk", "RFM-1938-PRC-Q1", false)
	instance.call("_evaluate_tutorial_coach")
	var coach: Control = instance.find_child("TutorialCoachOverlay", true, false) as Control
	_assert_eq(str(coach.call("get_current_step_id")), "RED_PENCIL_LINK", "pulling PRC-Q1 satisfies tutorial base_pulled/base_opened")

	var cmp_res: Dictionary = sess.red_pencil_compare("RFM-1938-IND-004", "cracking_pipe_unit_price", "RFM-1938-PRC-Q1", "cracking_pipe_unit_price")
	_assert_true(bool(cmp_res.get("found_flaw", false)), "PRC-Q1 comparison proves flaw")
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "CALL_MARTIN_102", "evidence via PRC-Q1 jumps straight to CALL_MARTIN_102")

	sess.call_phone("102", "DISPATCH_RUHR_AUDIT")
	instance.call("_evaluate_tutorial_coach")
	_assert_eq(str(coach.call("get_current_step_id")), "STAMP_FIRST_DOC", "after 102 call tutorial advances to STAMP_FIRST_DOC")

	var ind_card: Control = instance.find_child("Paper_RFM-1938-IND-004", true, false) as Control
	var prc_card: Control = instance.find_child("Archive_RFM-1938-PRC-Q1", true, false) as Control
	var overlay: Control = instance.find_child("RedPencilOverlay", true, false) as Control
	ind_card.set_red_pencil_mode(true)
	prc_card.set_red_pencil_mode(true)
	var desk_row: Control = ind_card.find_child("Field_cracking_pipe_unit_price", true, false) as Control
	var gz_row: Control = prc_card.find_child("Field_cracking_pipe_unit_price", true, false) as Control
	_assert_true(desk_row != null and desk_row.find_child("HoverFrameFx", true, false) != null, "DualColFieldButton has top HoverFrameFx overlay")
	_assert_true(gz_row != null and gz_row.find_child("HoverFrameFx", true, false) != null, "PriceGazetteRowButton has top HoverFrameFx overlay")

	ind_card.position = Vector2(90, 40)
	prc_card.position = Vector2(820, 40)
	await process_frame
	overlay.call("add_bound_evidence_link", ind_card, "cracking_pipe_unit_price", prc_card, "cracking_pipe_unit_price")
	overlay.call("sync_links")
	var occ_side: Dictionary = overlay.call("get_link_occlusion_state", 0)
	_assert_false(bool(occ_side.get("any_occluded", true)), "side-by-side paired cards not occluded")

	prc_card.move_to_front()
	prc_card.position = ind_card.position + Vector2(20, 20)
	await process_frame
	overlay.call("sync_links")
	var occ_pair: Dictionary = overlay.call("get_link_occlusion_state", 0)
	_assert_true(bool(occ_pair.get("rect_a_occluded", false)), "paired upper card_b occludes lower card_a red box")
	_assert_true(bool(occ_pair.get("line_occluded", false)), "paired upper card_b occludes connector line")
	_assert_approx(float(occ_pair.get("line_alpha", 1.0)), 0.18, 0.001, "paired occlusion lowers alpha to 0.18")

	prc_card.position = Vector2(820, 40)
	await process_frame
	overlay.call("sync_links")
	var occ_restored: Dictionary = overlay.call("get_link_occlusion_state", 0)
	_assert_false(bool(occ_restored.get("any_occluded", true)), "moving paired card away clears occlusion")

	var tab_ind: Button = instance.find_child("OpenDocBtn_RFM-1938-IND-004", true, false) as Button
	var tab_ber: Button = instance.find_child("OpenDocBtn_RFM-1938-BER-002", true, false) as Button
	_assert_true(tab_ind != null and tab_ber != null, "Q1 doc tabs exist")
	instance.call("_select_doc", "RFM-1938-IND-004")
	var active_sb := tab_ind.get_theme_stylebox("normal") as StyleBoxFlat
	var inactive_sb := tab_ber.get_theme_stylebox("normal") as StyleBoxFlat
	_assert_true(active_sb.bg_color.get_luminance() > inactive_sb.bg_color.get_luminance(), "active tab bright ivory vs inactive dark walnut")
	_assert_eq(active_sb.border_width_left, 3, "active tab has 3px bright brass border")

	root.remove_child(instance)
	instance.free()

	var s_q := SessionScript.new()
	s_q.mark_prologue_seen()
	s_q.mark_onboarding_briefing_done()
	_enter_q1_desk_review(s_q)
	s_q.call_phone("102", "DISPATCH_RUHR_AUDIT")
	s_q.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	s_q.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	_finish_quarter_to_complete(s_q, "HOME_DINNER", "WARN_GEORG_STEEL")
	_assert_true(bool(s_q.advance_to_next_quarter().get("ok", false)), "advance Q1 to Q2")
	_advance_quarter_quick(s_q)
	_finish_quarter_to_complete(s_q, "TAVERN_SCHMIDT", "ASK_1936_PRICES")
	_assert_true(bool(s_q.advance_to_next_quarter().get("ok", false)), "advance Q2 to Q3")
	var q3_ids: Array = []
	for raw_a in s_q.get_all_archive_docs():
		q3_ids.append(str((raw_a as Dictionary).get("doc_id", "")))
	_assert_true(q3_ids.has("RFM-1938-PRC-Q1"), "Q3 retains Q1 price gazette")
	_assert_true(q3_ids.has("RFM-1937-IND-001"), "Q3 retains Q1 1937 baseline")
	_assert_true(q3_ids.has("RFM-1938-IND-004-A"), "Q3 retains Q1 Martin audit copy")
	_assert_true(q3_ids.has("RFM-1938-PRC-Q2"), "Q3 retains Q2 price gazette")
	_assert_true(q3_ids.has("RFM-1937-RAL-002"), "Q3 retains Q2 1937 baseline")
	_assert_eq(str(s_q.get_archive_doc_data("RFM-1938-PRC-Q1").get("intake_badge", "")), "Q1 歸檔", "Q1 ref doc carries Q1 歸檔 badge")
	_assert_eq(str(s_q.get_archive_doc_data("RFM-1938-PRC-Q2").get("intake_badge", "")), "Q2 歸檔", "Q2 ref doc carries Q2 歸檔 badge")
	var saved_q3: String = JSON.stringify(s_q.save_state_dict())
	var restored_q3 := SessionScript.new()
	restored_q3.load_state_dict(JSON.parse_string(saved_q3) as Dictionary)
	_assert_true(not restored_q3.get_archive_doc_data("RFM-1938-PRC-Q1").is_empty(), "Q1 ref archive survives Q3 save/load")
	_assert_true(not restored_q3.get_archive_doc_data("RFM-1938-PRC-Q2").is_empty(), "Q2 ref archive survives Q3 save/load")


func _test_stage10a_immersion_and_q1_q4() -> void:
	var char_popup_script = load("res://ui/character_card_popup.gd")
	var all_chars: Array = char_popup_script.call("get_all_characters")
	_assert_eq(all_chars.size(), 13, "character_cards.json loads all 13 characters")

	var stern_q1: Dictionary = char_popup_script.call("get_character_data", "CHAR_STERN", 1, {})
	var stern_q2: Dictionary = char_popup_script.call("get_character_data", "CHAR_STERN", 2, {})
	var stern_q3: Dictionary = char_popup_script.call("get_character_data", "CHAR_STERN", 3, {})
	var stern_q4: Dictionary = char_popup_script.call("get_character_data", "CHAR_STERN", 4, {})
	_assert_eq(str(stern_q1.get("role_title", "")), "市立醫院內科主任", "Stern Q1 shows original role title")
	_assert_eq(str(stern_q2.get("role_title", "")), "市立醫院內科主任", "Stern Q2 shows original role title")
	_assert_eq(str(stern_q1.get("dynamic_status", "")), "", "Stern Q1 has no spoiler status")
	_assert_eq(str(stern_q3.get("role_title", "")), "前內科主任", "Stern Q3 switches to former chief")
	_assert_eq(str(stern_q3.get("relation_tag", "")), "熟識醫師・原柏林市立醫院內科", "Stern Q3 switches relation tag")
	_assert_true(str(stern_q3.get("dynamic_status", "")).contains("註銷行醫執照"), "Stern Q3 status shows license revocation")
	_assert_true(str(stern_q4.get("dynamic_status", "")).contains("特別財產贖罪金"), "Stern Q4 status shows levy list")

	var bb_q2: String = str(char_popup_script.call("format_bbcode_with_names", "萊曼醫師來信談及雅各布・斯特恩醫師。", 2, false))
	_assert_true(not bb_q2.contains("CHAR_DOC_LEHMANN"), "Lehmann is not auto-linked before Q3")
	_assert_true(bb_q2.contains("[url=CHAR_STERN]"), "Stern full alias is auto-linked")
	var bb_q3: String = str(char_popup_script.call("format_bbcode_with_names", "萊曼醫師來信談及雅各布・斯特恩醫師。", 3, false))
	_assert_true(bb_q3.contains("[url=CHAR_DOC_LEHMANN]"), "Lehmann is auto-linked starting Q3")
	_assert_eq(bb_q3.count("[url="), 2, "longest alias match prevents duplicate nested links")

	var lindner_cut: Dictionary = char_popup_script.call("get_character_data", "CHAR_FAC_LINDNER", 2, {"flag_q1_lindner_cut_or_rejected": true})
	var lindner_ok: Dictionary = char_popup_script.call("get_character_data", "CHAR_FAC_LINDNER", 2, {"flag_q1_lindner_approved": true})
	_assert_true(str(lindner_cut.get("dynamic_status", "")).contains("懷恨在心"), "Lindner cut status updates")
	_assert_true(str(lindner_ok.get("dynamic_status", "")).contains("同路人"), "Lindner approved status updates")

	var s_q1 := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_q1)
	_assert_false(s_q1.has_active_incoming_call(), "Q1 incoming call inactive before stamp")
	var stamp_res: Dictionary = s_q1.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_REDUCE, {"reduce_amount_b": 6.0})
	_assert_true(bool(stamp_res.get("incoming_call_triggered", false)), "Q1 stamping IND-004 triggers Lindner incoming call")
	_assert_true(bool(s_q1.get_state().flags.get("flag_q1_lindner_cut_or_rejected", false)), "Q1 reduce sets flag_q1_lindner_cut_or_rejected")
	_assert_true(s_q1.has_active_incoming_call(), "Q1 incoming call is active")
	var inc_q1: Dictionary = s_q1.get_active_incoming_call()
	_assert_eq(str(inc_q1.get("branch_key", "")), "branch_a", "Q1 reduce routes to branch_a")
	var clock_before: int = s_q1.get_state().clock_minutes
	var w_before: float = float(s_q1.get_state().faction_w.get("LINDNER", 0.0))
	var res_q1_inc: Dictionary = s_q1.resolve_incoming_call("Q1_INC_LINDNER_FIRM")
	_assert_true(bool(res_q1_inc.get("ok", false)), "Q1 incoming call choice resolves")
	_assert_eq(int(res_q1_inc.get("time_spent_min", -1)), 0, "Q1 incoming call spends 0 minutes")
	_assert_eq(s_q1.get_state().clock_minutes, clock_before, "Q1 clock unchanged after incoming call")
	_assert_true(bool(s_q1.get_state().flags.get("flag_q1_incoming_lindner_firm", false)), "Q1 incoming call writes choice flag")
	_assert_approx(float(s_q1.get_state().faction_w.get("LINDNER", 0.0)), w_before + 0.15, 0.001, "Q1 firm reply adds Lindner hostility")
	_assert_false(s_q1.has_active_incoming_call(), "Q1 incoming call resolved only once")
	_assert_false(bool(s_q1.resolve_incoming_call("Q1_INC_LINDNER_SOFT").get("ok", false)), "Q1 incoming call cannot be resolved twice")

	var s_q1_ok := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_q1_ok)
	var m_res: Dictionary = s_q1_ok.call_phone("102", "DISPATCH_RUHR_AUDIT")
	_assert_true(bool(m_res.get("ok", false)), "Q1 Martin audit succeeds")
	_assert_true(bool(s_q1_ok.get_state().flags.get("flag_q1_martin_audit_done", false)), "Martin audit sets flag_q1_martin_audit_done")
	s_q1_ok.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(s_q1_ok.get_state().flags.get("flag_q1_lindner_approved", false)), "Q1 approve sets flag_q1_lindner_approved")
	_assert_eq(str(s_q1_ok.get_active_incoming_call().get("branch_key", "")), "branch_b", "Q1 approve routes to branch_b")
	var clock_before_dismiss: int = s_q1_ok.get_state().clock_minutes
	var dis_res: Dictionary = s_q1_ok.dismiss_incoming_call()
	_assert_true(bool(dis_res.get("ok", false)), "Q1 incoming call can be dismissed")
	_assert_eq(s_q1_ok.get_state().clock_minutes, clock_before_dismiss, "Dismissing incoming call spends 0 minutes")
	_assert_false(s_q1_ok.has_active_incoming_call(), "Dismissed incoming call hides banner")
	_assert_true(bool(s_q1_ok.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {}).get("ok", false)), "Dismissing incoming call does not block stamping")

	var s_unprov := SessionScript.new(SimConst.Q1_DATA_PATH)
	_enter_q1_desk_review(s_unprov)
	s_unprov.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_PROSECUTE, {})
	_assert_true(bool(s_unprov.get_state().flags.get("flag_unproven_prosecute_ever", false)), "Unproven prosecute writes flag_unproven_prosecute_ever")

	var s_q3 := SessionScript.new(SimConst.Q3_DATA_PATH)
	s_q3.get_state().flags["flag_q1_lindner_cut_or_rejected"] = true
	s_q3.complete_morning_paper()
	s_q3.submit_five_dept_budget({"WAR": 34, "IND": 26, "RAL": 14, "CIV": 16, "BER": 10})
	s_q3.complete_morning_filing()
	var q3_read: Dictionary = s_q3.read_document("RFM-1938-IND-019")
	_assert_true(bool(q3_read.get("incoming_call_triggered", false)), "Opening Q3 IND-019 triggers Lindner incoming call")
	_assert_eq(str(s_q3.get_active_incoming_call().get("branch_key", "")), "branch_hostile", "Q3 routes to hostile branch when Q1 cut")
	_assert_false(bool(s_q3.read_document("RFM-1938-IND-019").get("incoming_call_triggered", false)), "Q3 incoming call triggers at most once")
	var q3_clk: int = s_q3.get_state().clock_minutes
	_assert_true(bool(s_q3.resolve_incoming_call("Q3_INC_LINDNER_DEFER").get("ok", false)), "Q3 incoming call resolves")
	_assert_eq(s_q3.get_state().clock_minutes, q3_clk, "Q3 incoming call spends 0 minutes")
	s_q3.apply_stamp("RFM-1938-BER-014", SimConst.STAMP_APPROVE, {})
	_assert_true(bool(s_q3.get_state().flags.get("flag_q3_coal_approved", false)), "Q3 BER-014 approve sets flag_q3_coal_approved")

	var s_q4 := SessionScript.new(SimConst.Q4_DATA_PATH)
	s_q4.complete_morning_paper()
	s_q4.submit_five_dept_budget({"WAR": 36, "IND": 24, "RAL": 12, "CIV": 16, "BER": 12})
	s_q4.complete_morning_filing()
	var q4_read: Dictionary = s_q4.read_document("RFM-1938-BER-023")
	_assert_true(bool(q4_read.get("incoming_call_triggered", false)), "Opening Q4 BER-023 triggers Winkler incoming call")
	_assert_eq(str(s_q4.get_active_incoming_call().get("speaker_name", "")), "溫克勒", "Q4 incoming caller is Winkler")
	var q4_clk: int = s_q4.get_state().clock_minutes
	_assert_true(bool(s_q4.resolve_incoming_call("Q4_INC_WINKLER_VERIFY").get("ok", false)), "Q4 incoming call resolves")
	_assert_eq(s_q4.get_state().clock_minutes, q4_clk, "Q4 incoming call spends 0 minutes")
	_assert_true(bool(s_q4.get_state().flags.get("flag_q4_incoming_winkler_coal_hint", false)), "Q4 incoming call writes coal hint flag")

	for q_num in [1, 2, 3, 4]:
		var s_check := SessionScript.new(SimConst.get_quarter_data_path(q_num))
		_assert_true(not s_check.get_weber_paper_margin_note().is_empty(), "Q%d has weber_paper_margin_note" % q_num)
		_assert_eq(s_check.get_martin_sticky_notes().size(), 2, "Q%d has 2 martin_sticky_notes" % q_num)

	var ber_q1_fields: Dictionary = s_q1.get_doc_data("RFM-1938-BER-002").get("fields", {})
	_assert_true(str((ber_q1_fields.get("hospital_repair_amount", {}) as Dictionary).get("weber_personal_note", "")).contains("盧卡斯"), "Q1 BER-002 has Weber personal note mentioning Lukas")
	var ind_q3_fields: Dictionary = s_q3.get_doc_data("RFM-1938-IND-019").get("fields", {})
	_assert_true(str((ind_q3_fields.get("civil_impact_note", {}) as Dictionary).get("weber_personal_note", "")).contains("格奧爾格"), "Q3 IND-019 has Weber personal note mentioning Georg")
	var ber_q3_fields: Dictionary = s_q3.get_doc_data("RFM-1938-BER-014").get("fields", {})
	_assert_true(str((ber_q3_fields.get("berlin_annex", {}) as Dictionary).get("weber_personal_note", "")).contains("兒科病房"), "Q3 BER-014 has Weber personal note")
	var ber_q4_fields: Dictionary = s_q4.get_doc_data("RFM-1938-BER-023").get("fields", {})
	_assert_true(str((ber_q4_fields.get("berlin_annex_detail", {}) as Dictionary).get("weber_personal_note", "")).contains("鍋爐的煤"), "Q4 BER-023 has Weber personal note")

	var main_scene: PackedScene = load("res://scenes/main_office.tscn")
	var instance: Control = main_scene.instantiate() as Control
	root.add_child(instance)
	await process_frame

	var night_view: Control = instance.find_child("BerlinNightOverlay", true, false) as Control
	var s_night: SessionScript = instance.get("session") as SessionScript
	_enter_q1_desk_review(s_night)
	s_night.apply_stamp("RFM-1938-IND-004", SimConst.STAMP_APPROVE, {})
	s_night.apply_stamp("RFM-1938-BER-002", SimConst.STAMP_APPROVE, {})
	s_night.stop_at_1800()
	s_night.apply_settlement_poison(max(0.0, -s_night.get_state().cash_rm), 0.0, 0.0)
	s_night.finalize_ledger_settlement()
	var home_data: Dictionary = s_night.get_night_choice_data("HOME_DINNER")
	night_view.call("show_night_dialogue", s_night, home_data)
	night_view.call("snap_opaque")
	var line_before: String = str(night_view.call("get_current_line_text"))

	_assert_true(bool(instance.call("open_character_card", "CHAR_WIFE_KLARA")), "CharacterCardPopup opens")
	_assert_true(bool(instance.call("is_character_card_open")), "popup reports open")
	var popup: Control = instance.find_child("CharacterCardPopup", true, false) as Control
	var scrim: ColorRect = popup.find_child("CharacterCardScrim", true, false) as ColorRect
	var click_ev := InputEventMouseButton.new()
	click_ev.button_index = MOUSE_BUTTON_LEFT
	click_ev.pressed = true
	click_ev.position = Vector2(24, 24)
	click_ev.global_position = Vector2(24, 24)
	scrim.emit_signal("gui_input", click_ev)
	await process_frame
	_assert_false(bool(instance.call("is_character_card_open")), "clicking scrim closes popup")
	_assert_eq(str(night_view.call("get_current_line_text")), line_before, "clicking popup scrim does not advance dialogue")

	var test_card = load("res://ui/paper_card.gd").new()
	test_card.setup_desk_document(s_q1.get_doc_data("RFM-1938-BER-002"), 1)
	root.add_child(test_card)
	await process_frame
	var note_rich: RichTextLabel = test_card.find_child("narrative_weber_note_hospital_repair_amount", true, false) as RichTextLabel
	_assert_true(note_rich != null, "Weber personal note RichTextLabel rendered")
	_assert_eq(note_rich.mouse_filter, Control.MOUSE_FILTER_PASS, "link label passes clicks when red pencil inactive")
	test_card.set_red_pencil_mode(true)
	_assert_eq(note_rich.mouse_filter, Control.MOUSE_FILTER_IGNORE, "link label ignores clicks in red pencil mode")
	root.remove_child(test_card)
	test_card.free()

	root.remove_child(instance)
	instance.free()
