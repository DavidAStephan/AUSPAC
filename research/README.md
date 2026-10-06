# research/ -- index

Research records are grouped by **model area**, not by date (reorganised 2026-10-07, register §1.-733). Inside each group, entries keep
their original dated names. Three living documents stay at this level:

- `open project issues.md` -- the register (rulings; read it first);
- `MODEL_HISTORY_AND_FINDINGS.md`;
- `AU_PAC_MODEL_RATIONALE.md`.

**Old paths.** Records written before 2026-10-07 cite `research/<entry>`. Read such a path as `research/<group>/<entry>`; `PATH_MAP.tsv`
lists every move. Live code and the guards were re-pointed. Hash-sealed records (folders that hold a `MANIFEST*.txt`, Check FZ's
frozen files, the model files and the battery reports) kept their bytes, so their text still cites the old paths.

New deliverables go in `research/<group>/<topic>_<date>/`.

## `model_build/dd_twin_port/` (77)
Porting the archived ll model into the dd-form model (the "twin" era, 2026-08-20..09-15): the ECB ladder, its ledger and audits, lean snapshots, parity work.

`DECISION_RULE_M6_S7A.md`, `DECISION_RULE_M6_SBAR.md`, `DEEP_PUSH_dd_twin_M6_STAGE8.md`, `TRAPS_dd_twin.md`, `WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md`, `WORKFLOW_dd_twin_COMPLETION_2026-09-08.md`, `WORKFLOW_dd_twin_ECB_LADDER_TIERED.md`, `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`, `WORKFLOW_dd_twin_IRF_ALIGNMENT.md`, `WORKFLOW_dd_twin_M3C_CONSUMPTION_CORE.md`, `WORKFLOW_dd_twin_M3_DORMANT_COMPARATOR.md`, `WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md`, `WORKFLOW_dd_twin_M5B_DEMAND_AGGREGATE.md`, `WORKFLOW_dd_twin_M5E_YHAT_NM_REPOINT.md`, `WORKFLOW_dd_twin_M5_QUASI_INDUSTRIES.md`, `WORKFLOW_dd_twin_M6_LONG_RUN.md`, `WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md`, `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`, `WORKFLOW_dd_twin_PRODUCTION_READY.md`, `WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md`, `architecture_deep_dive_2026-08-20`, `coverage_ceiling_2026-09-01`, `dd_twin_bgp_2026-08-21`, `dd_twin_checkpoint_b_2026-08-22`, `dd_twin_checkv_2026-08-22`, `dd_twin_commodity_drift_2026-08-21`, `dd_twin_consumption_p2_2026-08-20`, `dd_twin_cutover_2026-08-23`, `dd_twin_d1_nairu_2026-08-22`, `dd_twin_ecb_audit_2026-09-02`, `dd_twin_fidelity_2026-08-23`, `dd_twin_finish_2026-08-23`, `dd_twin_ibnm_nullport_2026-08-22`, `dd_twin_ih_port_2026-08-22`, `dd_twin_import_elasticity_2026-08-20`, `dd_twin_irf_equiv_2026-08-24`, `dd_twin_irf_replication_2026-08-24`, `dd_twin_ladder_criterion_2026-08-22`, `dd_twin_leg_c_horizon_2026-08-21`, `dd_twin_m6_2026-08-28`, `dd_twin_m6_2026-08-29`, `dd_twin_m6_2026-08-30`, `dd_twin_nnm_port_2026-08-22`, `dd_twin_pQnm_port_2026-08-22`, `dd_twin_pf_parity_2026-08-21`, `dd_twin_pf_terminal_2026-08-21`, `dd_twin_port_order_2026-08-24`, `dd_twin_rb3a_2026-08-22`, `dd_twin_scale_hygiene_2026-08-22`, `dd_twin_scoping_2026-08-20`, `dd_twin_stage5_debts_2026-08-22`, `dd_twin_state_port_2026-08-22`, `dd_twin_step4_2026-08-20`, `dd_twin_step_ii_2026-08-21`, `dd_twin_supply_2026-08-20`, `dd_twin_three_regime_2026-09-14`, `dd_twin_trade_2026-08-22`, `dd_twin_trend_default_2026-08-22`, `dd_twin_trend_flip_2026-08-22`, `dd_twin_tvalid_wall_2026-08-22`, `e_level_2026-09-01`, `ecb_alignment_2026-08-18`, `ecb_ladder_2026-09-02`, `ecb_residuals_2026-08-18`, `g10_2026-09-01`, `lean`, `overnight_2026-08-31`, `phase_c_2026-09-02`, `s3_exhibits_2026-08-31`, `s9_2026-08-31`, `spiral_control_2026-09-01`, `star_leg_audit_2026-08-20`, `t16_2026-09-01`, `t9_2026-08-31`, `theta_dem_lock_2026-08-31`, `u1_2026-09-01`, `yhat_park_ruling_2026-08-31`

## `model_build/programmes/` (11)
The dd-form production programmes after the port: workflows to declaration and production, close-out, deployment hardening and decisions, model weaknesses, nonlinear scope, IRF issues.

`dd_form_closeout_2026-09-22`, `dd_form_deployment_decisions_2026-09-28`, `dd_form_deployment_hardening_2026-09-28`, `dd_form_n43_2026-09-22`, `dd_form_production_2026-09-16`, `dd_form_production_workflow_2026-09-25`, `fix_workflow_2026-07-23`, `irf_issues_workflow_2026-10-01`, `model_weaknesses_workflow_2026-09-29`, `n10b_optionA_2026-09-19`, `nonlinear_scope_2026-09-26`

## `model_build/expectations_pac/` (14)
Expectations and PAC machinery: PAC targets and companions, the belief VAR, MCE/hybrid regimes, determinacy, target naming.

`A2_pac_targets_2026-08-01`, `DYNARE_NATIVE_PAC_ROADMAP_2026-07-03.md`, `ESAT_IMPLEMENTATION_LOG_2026-07-03.md`, `ESAT_IMPROVEMENT_SCOPING_2026-07-03.md`, `EXPECTATIONS_MCE_INVESTIGATION_2026-06-22.md`, `F2_FORWARD_WORK_PLAN.md`, `PATH_B_TRENDING_DL_SCOPING_2026-06-20.md`, `STEP1_NATIVE_PAC_CRASH_BISECTION_2026-06-20.md`, `THREE_REGIME_EXPECTATIONS_RESULT.md`, `determinacy_boundary_2026-08-07`, `otarget_rename_scoping_2026-08-13`, `pac_audit_2026-08-18`, `pac_companions_2026-08-18`, `var_expectations_2026-08-10`

## `model_build/numerics_bgp/` (5)
Balanced growth paths and perfect-foresight solver work.

`bgp_audit_2026-08-31`, `bgp_coherence_2026-08-31`, `pf_mode_implementation_2026-08-20`, `pf_mode_scoping_2026-08-20`, `pf_phase2_and_jumper_validation_2026-08-20`

## `model_build/accounting_identities/` (11)
GDP identity closure, statistical discrepancy, weight closure, import-adjusted demand and supply wedges.

`gdp_identity_closure_2026-08-04`, `iad_level_rederivation_2026-08-07`, `iad_two_basis_2026-08-07`, `marginal_va_content_2026-08-03`, `nominal_pq_golive_2026-08-03`, `sd_gap_2026-08-03`, `supply_wedge_levers_2026-08-07`, `w_iad_audit_2026-08-03`, `wedge_endgame_2026-08-07`, `wedge_residual_legs_2026-08-07`, `weight_closure_2026-08-02`

## `model_build/ll_production/` (10)
Work on the archived ll production model (archive/au_pac.mod): migrations, consolidation, long-run and shock studies.

`COUPLING_RESCALE_DECISION_2026-06-11.md`, `DEDRIFT_LEVELS_REPRESENTATION_SCOPE_2026-06-15.md`, `LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md`, `PORT_ESTIMATION_TO_MATLAB_PLAN.md`, `consolidate_2026-07-30`, `long_horizon_2026-07-25`, `shock_longrun_2026-08-14`, `stages012_2026-07-25`, `theta_dem_zero_candidate_2026-08-08`, `theta_zero_closure_2026-08-08`

## `blocks/financial/` (3)
Monetary policy, interest rates, the term structure, financial conditions.

`B1_TAYLOR_UGAP_FULL_BELIEF_SWAP_SCOPING_2026-06-23.md`, `TERM_STRUCTURE_BELIEF_REVERSAL_2026-06-23.md`, `financial_markets_2026-08-10`

## `blocks/fiscal/` (5)
Government, fiscal rules and debt.

`GOVERNMENT_LEVEL_EC_WORKPLAN_2026-06-15.md`, `GOVERNMENT_STAGE3_DEBT_RULE_SCOPE_2026-06-15.md`, `GOVT_NONMARKET_WORKPLAN_2026-06-14.md`, `NONMARKET_DEMAND_DETERMINED_SCOPING_2026-06-24.md`, `g_hat_removal_2026-08-13`

## `blocks/households/` (11)
Consumption, dwellings, housing wealth.

`HOUSE_PRICE_RESPEC_SCOPING_2026-06-20.md`, `HOUSING_TURNOVER_UNIFICATION_SCOPING_2026-06-25.md`, `HOUSING_WEALTH_MORTGAGE_DEBT_2026-06-25.md`, `OTC_OWNERSHIP_TRANSFER_COSTS_SCOPING_2026-06-25.md`, `STAMP_DUTY_ELASTICITY_2026-07-24.md`, `WEALTH_CONSUMPTION_DEFERRED_C3_D2_D3_D5_SCOPING_2026-06-19.md`, `WEALTH_CONSUMPTION_SCOPING.md`, `WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md`, `WEALTH_INCOME_CONSUMPTION_PLAN_2026-06-18.md`, `consumption_followup_2026-08-09`, `dwelling_spec_2026-08-18`

## `blocks/industry/` (12)
The multi-industry layer and GDP(E) by industry.

`AGRICULTURE_SECTOR_PHASE2_3_HANDOFF_2026-06-15.md`, `AGRICULTURE_SECTOR_SCOPING_2026-06-15.md`, `INDUSTRY_BACKTEST_C6_NOTE.md`, `INDUSTRY_BLOCKS_AUDIT_AND_ROADMAP_2026-06-11.md`, `IO_LINKAGES_SCOPING_2026-07-23.md`, `PAC_MINING_NONMARKET_SCOPING_2026-06-25.md`, `dd_form_industry_audit_2026-09-22`, `dd_form_industry_gdpe_module_2026-09-23`, `dd_form_mi6_mi8_2026-09-22`, `dd_form_mi7_scope_2026-09-23`, `mining_pac_2026-08-14`, `multi_industry_layer_2026-09-21`

## `blocks/investment/` (5)
Business and mining investment, capital.

`CAPITAL_CONVERGENCE_ACCELERATOR_2026-06-25.md`, `CAPITAL_IN_POTENTIAL_OUTPUT_2026-06-25.md`, `MCAPEX_SPILLOVER_C4_NOTE.md`, `PAC_MINING_INVESTMENT_SCOPING_2026-06-25.md`, `PERMANENT_COMMODITY_MINING_INVESTMENT_SCOPING_2026-06-25.md`

## `blocks/labour/` (6)
Employment, wages, unemployment, NAIRU, population.

`AWE_ORIGINAL_EXTENSION_2026-07-24.md`, `BEVERIDGE_CURVE_DESIGN_2026-07-07.md`, `BEVERIDGE_IDENTIFICATION_2026-07-24.md`, `PHIFO_ANCHOR_2026-07-24.md`, `beveridge_removal_2026-08-13`, `wapro_scoping_2026-08-13`

## `blocks/prices/` (5)
Prices, CPI, Phillips curves.

`EXPENDITURE_DEFLATOR_MAPPING_SCOPING_2026-06-21.md`, `aupq_a1a2_2026-09-01`, `aupq_split_2026-09-01`, `deflator_2026-09-01`, `prices_deflators_2026-08-09`

## `blocks/supply/` (3)
Potential output, productivity, supply side.

`TFP_POTENTIAL_OUTPUT_DEFECT_SCOPING_2026-06-23.md`, `TFP_TOTAL_PRODUCTIVITY_OVERSHOOT_SCOPING_2026-06-23.md`, `rba_prod_2026-08-31`

## `blocks/trade_fx/` (10)
Exports, imports, commodity prices, the exchange rate, the external sector.

`COMMODITY_PRICE_TREND_ARCHITECTURE_SCOPING_2026-06-25.md`, `FX_RER_TREND_FOLLOWUP_PLAN_2026-06-25.md`, `TOT_INCOME_CHANNEL_SCOPING_2026-06-23.md`, `beta_uip_scoping_2026-08-11`, `bop_netlending_2026-08-11`, `m6_2026-07-26`, `rer_anchor_2026-08-11`, `sgap_wedge_2026-08-11`, `theta_nfa_scoping_2026-08-11`, `xm_trade_2026-08-10`

## `comparators/` (36)
Comparisons with other models (FR-BDF, ECB-BASE, ECB-MC and family) and the standard shocks.

`AUDIT_ECBMC_MACHINERY_COMPARISON_2026-07-14.md`, `AUSPAC_vs_ECBMC_DEEP_AUDIT_2026-06-14.md`, `AU_DOMESTIC_MODELS_GAP_AUDIT_2026-06-23.md`, `AU_DOMESTIC_MODELS_GAP_AUDIT_INSTRUCTIONS.md`, `AU_DOMESTIC_MODELS_GAP_AUDIT_SCOPING_2026-06-23.md`, `ECBMC_ALIGNMENT_FIX_WORKFLOW_2026-07-04.md`, `ECBMC_APPENDIX_EF_vs_LIVE_MAIN_2026-06-20.md`, `ECBMC_APPENDIX_E_F_REFERENCE.md`, `ECBMC_AUSPAC_EQUATION_CROSSCHECK_2026-06-17.md`, `ECBMC_COMPARISON_GAPS_VS_LEVELS_2026-07-04.md`, `ECBMC_GAP_CLOSURE_WORKFLOW_2026-06-20.md`, `ECBMC_REARCH_SKETCH.md`, `ECBMC_REBUILD_PLAN_2026-06-14.md`, `ECBMC_W1_W5_EMPIRICAL_ISSUES_2026-06-20.md`, `ECBMC_vs_AUSPAC_GN_UPGRADE_COMPARISON_2026-06-21.md`, `ECBMC_vs_AUSPAC_gap_architecture.md`, `ECB_BASE_ALIGNMENT_ROADMAP_2026-06-15.md`, `ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md`, `EMPLOYMENT_EQ_SCOPING_AUSPAC_VS_FRBDF_2026-06-25.md`, `GAP_TERMS_AUDIT_vs_ECBMC_2026-06-20.md`, `INVESTMENT_EQ_SCOPING_AUSPAC_VS_FRBDF_ECBBASE_2026-06-23.md`, `MONETARY_IRF_2DAY_AUDIT_AND_BENCHMARK_2026-06-25.md`, `MONETARY_PRICE_IRF_COMPARISON_2026-06-21.md`, `REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md`, `auspac_irf_comparison_2026-07-12.csv`, `business_investment_comparison_2026-08-09`, `comparator_irfs_2026-09-26`, `comparator_overlays_2026-09-29`, `consumption_family_check_2026-08-18`, `cross_model_comparison_2026-08-08`, `dwelling_investment_comparison_2026-08-09`, `ecb_shock_comparison_2026-08-18`, `ecbmc_code_comparison_2026-08-13`, `family_comparison_2026-08-14`, `investment_family_check_2026-08-18`, `standard_shocks_2026-08-19`

## `forecasting/` (4)
Forecasting mode, forecast evaluation, vintages and jump-off.

`FORECASTING_READINESS_SCOPING_2026-06-28.md`, `JUMPOFF_2026Q1_CELLS_2026-07-24.md`, `VINTAGE_REFRESH_2026Q1_2026-07-24.md`, `forecast_evaluation_2026-10-01`

## `audits_reviews/` (14)
Cross-cutting audits and reviews of the model and repository.

`AUDIT_FIX_WORKPLAN_2026-06-15.md`, `AUDIT_INDUSTRY_AND_IDENTITIES_2026-06-14.md`, `AUDIT_INDUSTRY_PAC_STRUCTURE_2026-07-04.md`, `AUDIT_LEVELS_VS_GAPS_2026-06-15.md`, `AUSPAC_DEEP_REVIEW_2026-07-03.md`, `AUSPAC_MODEL_EVALUATION_2026-07-12.md`, `DATA_AUDIT_2026-06-22.md`, `DEEP_AUDIT_2026-06-10.md`, `GAP_VARIABLE_AUDIT_2026-06-25.md`, `MONETARY_MUTING_AUDIT.md`, `PRODUCTIVITY_TFP_CONSISTENCY_AUDIT_2026-06-25.md`, `VAR_AUDIT_2026-06-21.md`, `deep_read_2026-08-13`, `provenance_2026-07-30`

## `paper_rdp/` (4)
The RDP paper and the presentation deck.

`PAPER_REPIN_BACKLOG_2026-06-19.md`, `dd_twin_rdp_2026-08-23`, `rba_deck`, `rdp_fix_2026-07-31`

## `sessions_archive/` (64)
Session reports, next-session prompts and other dated hand-overs.

`NEW_SESSION_PROMPT.md`, `NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md`, `NEXT_REBUILD_PLAN.md`, `NEXT_SESSION_PROMPT.md`, `NEXT_SESSION_PROMPT_2026-08-06.md`, `NEXT_SESSION_PROMPT_2026-08-07.md`, `NEXT_SESSION_architecture_deep_dive.md`, `NEXT_SESSION_dd_twin_FIDELITY.md`, `NEXT_SESSION_dd_twin_FINISH.md`, `NEXT_SESSION_dd_twin_INVERTED.md`, `NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md`, `NEXT_SESSION_dd_twin_IRF_FINISH.md`, `NEXT_SESSION_dd_twin_IRF_REPLICATION.md`, `NEXT_SESSION_dd_twin_M2_BELIEF.md`, `NEXT_SESSION_dd_twin_NOMINAL_FIRST.md`, `NEXT_SESSION_dd_twin_PORT_ORDER.md`, `NEXT_SESSION_dd_twin_PQ_FIRST.md`, `NEXT_SESSION_dd_twin_R4_LADDER.md`, `NEXT_SESSION_dd_twin_RATE_LEG.md`, `NEXT_SESSION_dd_twin_RDP.md`, `NEXT_SESSION_dd_twin_TOT_BUNDLE.md`, `NEXT_SESSION_dd_twin_TRADE_PRICE.md`, `NEXT_SESSION_dd_twin_build.md`, `NEXT_SESSION_dd_twin_checkpoint_b.md`, `NEXT_SESSION_dd_twin_commodity_drift.md`, `NEXT_SESSION_dd_twin_convention_ruling.md`, `NEXT_SESSION_dd_twin_cutover.md`, `NEXT_SESSION_dd_twin_handover.md`, `NEXT_SESSION_dd_twin_import_elasticity.md`, `NEXT_SESSION_dd_twin_leg_c_horizon.md`, `NEXT_SESSION_dd_twin_legb.md`, `NEXT_SESSION_dd_twin_level_boom.md`, `NEXT_SESSION_dd_twin_pf_horizon_wall.md`, `NEXT_SESSION_dd_twin_pf_parity.md`, `NEXT_SESSION_dd_twin_pf_terminal_condition.md`, `NEXT_SESSION_dd_twin_pf_truncation.md`, `NEXT_SESSION_dd_twin_rb3a.md`, `NEXT_SESSION_dd_twin_residual_convention.md`, `NEXT_SESSION_dd_twin_roadmap.md`, `NEXT_SESSION_dd_twin_scale_hygiene.md`, `NEXT_SESSION_dd_twin_scoping.md`, `NEXT_SESSION_dd_twin_stage3_rollout.md`, `NEXT_SESSION_dd_twin_step4_onward.md`, `NEXT_SESSION_dd_twin_step_ii_common_trend.md`, `NEXT_SESSION_dd_twin_stopping_rule.md`, `NEXT_SESSION_dd_twin_supply_and_beliefs.md`, `NEXT_SESSION_dd_twin_tolrel_repin.md`, `NEXT_SESSION_export_3way_split_2026-06-17.md`, `NEXT_SESSION_family_mechanics.md`, `NEXT_SESSION_forward_ToT_FX_2026-06-16.md`, `NEXT_SESSION_genuine_nonlinear_CES_2026-06-18.md`, `NEXT_SESSION_inversion_forecasting.md`, `NEXT_SESSION_perm_income_routing_2026-06-23.md`, `NEXT_SESSION_pf_mode_implementation.md`, `NEXT_STEPS_2026-07-24.md`, `NEXT_STEP_dd_gateway_2026-06-15.md`, `next_session.md`, `next_session_2sept.md`, `session_2026-07-26`, `session_2026-07-27`, `session_2026-07-28`, `session_2026-07-29`, `session_2026-07-30`, `workflow_sep2.md`
