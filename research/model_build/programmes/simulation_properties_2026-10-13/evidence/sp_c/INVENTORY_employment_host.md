<!-- model-sha1: 8c272d6b012ac495c2ea22320988279c78708cde | written: 2026-10-13 | by an Explore subagent, read-only, every line read directly [stated] -->
# SP.C dependency inventory — everything keyed to the market employment PAC host

The purpose is R212: firms choose TOTAL HOURS (a new host, e.g. AU_L_MKT), with a cyclical hours-per-worker equation and market heads
AU_N_MKT as the residual. **HC** marks a place that hard-codes the host name, the host list or the host count.

## Flags that shape the build plan
1. **Forward-regime parse contract** (`auspac/model/build_joint_mce.m:157-197`). The new host must keep:
   - a `diff(log(AU_L_MKT))` LHS;
   - an `ec*(TARGET(-1)-log(AU_L_MKT(-1)))` term;
   - a `*_pac_growth_neutrality_correction*diff(TREND(-1))` term (asserted);
   - a `+res_AU_L_MKT` residual (asserted).

   With those, PE_MCE_AU_L_MKT is generated automatically. **HC** `'PE_MCE_AU_N_MKT'` in `pf_gates_auspac.m:352,367` (W3d6) and
   `probes/mce_wedge_probe.m:28`. **HC** `build_joint_mce.m:176` asserts `numel(hosts) >= 5`.
2. **Exact-string anchors that move in lockstep:**
   - `model/apply_live_n_target.m:83-92` (anchor `AU_YHAT_NM(-1)*au_n_hat_y`; live legs with `(1-au_theta_h)`; θ_h typed at `:128`);
   - `build_joint_mce.m:352-373` (the AU_N_HAT MCE rewrite, anchors asserted);
   - `blocks/employment_xcovid_nls.m:19-25` (anchors on employment.mod text).
3. **Hard-coded lists/rows:**
   - `research/.../deployment_blockers_workflow_2026-10-07/tools/host_roots.py:24` plus `host_roots_pin.txt:11` (Check ROOTS);
   - `aux/check_belief_fidelity.py:103` (Check B), with `belief_fidelity_pin.txt:236`, `frozen_states_pin.txt:54`;
   - `gates/pilot_gate.m:93` (res_AU_N_MKT), `:178` (AU_N, AU_N_O), `:192-193` (AU_H_GAP), `:388` (WALL 6 row h_pac_n);
   - `parity/auspac_baseline.m:92, :495-515` (IR6 add-factor D_n on res_AU_N_O), `:529-530`, `:1011-1015`;
   - `parity/tot_parking.m:827`;
   - `scenario/scenario_bands.m:26`;
   - `pe_eval_names.m:34`;
   - `aux/phase6_estimation_table.py:185`;
   - `aux/kappa_live_comparator.py:46-47`;
   - `make_dd_model_description.py:40` (HOST prefix map `'AU_N_': 'employment'`);
   - `blocks/employment.m:221` (HOLD values) and `:417-419` (cherrypick list).
4. **"AU_H_GAP is read by nothing" is asserted** at `blocks/supply.mod:733-735`, `aux/coverage_map_pin.txt:327`,
   `aux/auspac_claims_pin.txt:193,200` and paper `S07_labour.tex:236`. Wiring hours falsifies them (Checks T and C).
5. **Data:**
   - no hours-per-worker LEVEL or total-hours series is saved on the dbase (`data/build_dbase.m:454-531` keeps the gap and the trend only; `hrs_q` at `:586-587` is local);
   - no market-sector hours exist (the division file `data/abs_labour_account_emp_by_division_q.csv` is M19 only);
   - `AU_NSTAR_MKT_L` (the O-target driver, `simulation/identities/model.inc:139-140`) is in heads, as is `AU_COE_MKT = AU_W*AU_N_MKT` (`:169-170`).

## By role (file:line — what it does)
- **A. Block estimation:**
  - `blocks/employment.mod:61-64` (pac_params), `:72-104` (decls), `:179-206` (esat_n, pac_target_info: AU_N_O dd/pe_n_o, AU_N_HAT dl/pe_n_hat), `:213-256` (belief laws), `:273-274` (target), `:291-330` (DLN chain, host tag AU_EMP_PAC), `:360-361` (AU_EMP_TARGET rename);
  - `blocks/employment.m:8-33` (histories, sample), `:38-75` (pprod ports and asserts), `:105-126` (AU_N_HAT history), `:155-191` (dyn_ols, NLS), `:194-246` (native/conditional/ex-COVID, the port, HOLD at `:221`), `:281-315` (report lines parsed by host_roots and the RDP-H table), `:389-440` (h-vectors, cherrypick, asserts);
  - `blocks/employment_xcovid_nls.m`; `blocks/supply.mod:111-112, 248-249, 733-746, 773` (AU_H_GAP/AU_H_STAR_GAP laws); `blocks/supply.m:436-460, 1445`; `blocks/employment_nm_design2.mod`, `blocks/design2_spec.m:32` (Design-II mint, pac_n_nm).
- **B. Generators and identities:**
  - `model/build_joint.m:14, 27-28`; `model/build_joint_pf.m` (same call; pf_phase0 asserts byte-identity);
  - `model/apply_live_n_target.m`;
  - `simulation/identities/model.inc:137` (AU_N sum), `:139-140` (AU_NSTAR_MKT_L), `:169-176` (COE_MKT, GOS_NM), `:200`;
  - generated `consumption_joint{,_pf,_hyb,_mce}.mod`.
- **C. Forward regimes and PF:**
  - `build_joint_mce.m:143-202, 352-417, 474-479`;
  - `model/pf_termpe.m:102, 146, 183`; `model/pf_map_auspac.m:74, 80`;
  - `model/pf_solve_auspac.m:140-155` (X_AU_YGAPREF/X_AU_RWREF); `model/pf_uref_auspac.m:32-40` (switches the live employment legs off on the reference path);
  - `gates/pf_gates_auspac.m` (W2 and W3e generic; W3d5 `:321-327` and W3d6 `:339-367` HC);
  - `probes/mce_wedge_probe.m:27-28` HC (Check TT reads its report).
- **D. Belief/PAC mint:**
  - employment.mod/.m (pac_n, h_pac_n_component{1,2}_*, the GN correction); `pe_eval_names.m:34`;
  - `aux/kappa_live_comparator.py:46-47` + `kappa_live_pin.txt:18`; `aux/regen_prod_h.py` (production side only).
- **E. Guards/pins:**
  - Check X (`check_auspac_structure.py:90-93, 340-372`: hosts by regex; an EC target named _TARGET needs more than one expectation term);
  - Check B; Check F; Check ROOTS; Check MJ (`check_minted_loadings.py:63, 81` + pin `:102-120`); Check H (`identity_history_pin.txt:77-78`);
  - Check C (`coverage_map_pin.txt:113-115, 272, 275, 325, 327-328, 333-334, 540`);
  - Check T (`auspac_claims_pin.txt:113-114, 168-169, 191, 193, 200, 228-229, 483`); Check R (`claim_names_pin.txt:120-129`);
  - Check RC (`check_rebase_calibration.py:47-52`, NADD on res_AU_N_O); `phase6_estimation_table.py:185`;
  - check_mce_form.py:321-337 (host-count prose); RDP-H (`make_rdp_estimates_table.py:15`); Check V and D (generic).
- **F. Probes and outputs:**
  - battery membership: run_step_fast.sh:48-99, run_step.sh:15-66, run_mini.sh:74-120, run_pilot.m:103-224;
  - lr_probe.m reporting lists; non-battery probes with hard-coded names (baseline_residual_probe, pf_hosts_loo_probe, res_window_probe, pf_price_host_rate_probe, target_level_probe, phase_probe, p38_auspac_ugap_probe, n22j_supply_split, n22d_uref_baseline, unconditional_close (writes rebase_calibration.txt), perm_closure_probe, r0_supply_diag, sector_layer_probe:71);
  - scenario_run.m:75 (`hours_per_worker_gap_pct`), :77 and scenario_run_fwd.m:80 (employment_pct); DISCLOSURES lines 5, 33, 34, 38.
- **G. Data:**
  - build_dbase.m (above, plus `:1394-1401` AU_N_MKT = total − mining − non-market − farm via emp_division_shares);
  - `data/build_sector_layer.m:157-158, 229-231`; DATA_DICTIONARY.md:73, 175 (Check DICT).
- **H. Paper/docs:**
  - S07_labour.tex `:33-36, 64-66, 76-88, 109, 116, 146-158, 178, 236, 361-364`; S04 `:5, 82-88, 281, 312, 320, 394`; S02 `:46, 221, 228, 279`; S03 `:177, 221`; S12 `:21`;
  - generated ddB/ddC/ddD appendices and AUSPAC_MODEL_DESCRIPTION.md (Checks DD-APP, DD-DESC); tab_h_r89_estimates.tex;
  - FORECASTING_MODE.md:68-69; QUARTERLY_UPDATE_PROCEDURE.md:27; KNOWN_LIMITATIONS.md:32.
