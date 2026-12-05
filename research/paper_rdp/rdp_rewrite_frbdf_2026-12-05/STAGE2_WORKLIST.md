<!-- model-sha1: f6c35d675e6fd0d808635965351f474a02b0323e | repo-head: f5ca2c6 | flags:  | written: 2026-12-05 -->
# Programme RW: Stage 1 and 2 results and the worklist they leave

## Stage 1 (crosswalk): done
`CROSSWALK.tsv`: 837 units from 8 readers (workflow `wf_90c40180-52a`).
- Every non-blank line of the 20 files is covered, apart from 34 `%` rule-comment lines.
- Every `\label` lands in a row.
- 37 units are DROPPED, each with its reason.
- 246 units are marked stale, and 318 carry hand-typed model numbers.

## Stage 2 (generators): done except G7 (deferred, R507)

Every generator lives in `documentation/rdp/tools/`. Each has a `--check`, and each check is in the guard sweep.

| id | generator | writes | check |
|---|---|---|---|
| G1-G3 | `make_belief_core_tables.py` | `tables/gen_belief_core_{system,matrix,estimates}.tex`, `figures/dd_belief_irf_{rate,world}.pdf` | BELIEF-CORE |
| G4 | `make_equation_variable_tables.py` | `tables/gen_vars_<eq>.tex` (9) | EQ-VARS (allowed until 2026-12-19 for undescribed variables only) |
| G5 | `make_equation_estimate_tables.py` | `tables/gen_est_<eq>.tex` (9) | EQ-EST |
| G6 | `make_pac_policy_tables.py` | `tables/gen_pac_policy_<host>.tex` (6) | PAC-POLICY |
| G8 | `make_supply_tables.py` | `tables/gen_supply_{partition,params}.tex` | SUPPLY-TAB |
| G9 | `make_baseline_figure.py` (+ `auspac/probes/run_baseline_paths_dump.m`) | `figures/dd_baseline_convergence.pdf` | BASELINE-FIG |
| (row RDP-IRF) | `make_dd_irf_figs.py` | `figures/dd_irf_*.pdf`, `tables/fig_dd_irf_*.tex` | DD-IRF |

## Worklist: found by the generators, owed before or during Stage 4

1. **Provenance classes of published parameters.** The tables print the provenance table's class as it stands. Fix these through
   `auspac/aux/provenance_pin.txt` and the documented regeneration (never `make_provenance_table.py` without `--check`, `--out` or
   `--regenerate`):
   - nine UNCLASSIFIED parameters in principal equations: `sigma_nm_w`, `au_binv_df`, `chi_m_cyc_w`, `au_pq_uck_sr`, `au_wage_mspill`,
     `au_c_tw_pi_live`, `rho_yh_aux`, `au_c_tw_pi`, `au_l_ygap_sr`;
   - in the supply table: `au_x_qm_leff` (UNCLASSIFIED; the old text says imposed, 1 - kappa_qk_m), `au_ces_sigma` and `au_ces_alpha`
     (PORTED-BY-VALUE; the old text says imposed), `au_kappa_qh` (TYPED/SWITCH; the old text says imposed, reference 0.95),
     `au_g_km` (CALIBRATED; the old text says derived from trend assumptions).
2. **`AU_NFA_GDP` is not Australia's net foreign asset position** (checked 2026-12-05). Its law (`consumption_joint.mod`, the
   `AU_NFA_GDP` equation) accumulates the effective trade-balance gap less the income-outflow gap and revaluation, and decays at
   `au_theta_nfa` = 0.0118 a quarter (half-life about 58 quarters). On the inverted history it climbs from -7.8 (1997Q2) to +101.9 at the
   2026Q2 launch, then decays to +36.9 by 2076Q2 (`auspac/probes/baseline_paths.csv`), whereas Australia's net foreign liabilities are about
   40 per cent of GDP. Section 6.6 must call it an accumulated external-balance gap, not quote it as the NFA ratio. Its unit, percentage
   points of GDP, is [inferred] from the revaluation leg's per-cent exchange-rate terms.
   **RESOLVED 2026-12-05 (Stage 5 TODOs; this item's first reading is [superseded]):**
   - On history the series IS the published ABS position:
     - net international investment position, sign-reversed, in per cent of QUARTERLY GDP;
     - measured from its 1993Q1–2026Q1 mean of −197.9 (`data/build_bop_nfa_q.py`; the /400 bridge at `apply_review_rows.m:619`).
   - The launch value +101.9 is therefore −96.0 per cent of quarterly GDP, about −24 per cent of annual GDP.
   - The paper (W02, W05a, W06b, W07) now says this. See `STAGE5_TODOS.md`.
3. **Appendix A's two tables are the archived model's:** `tables/tab_hvectors.tex` and `tables/tab_pac_blocks.tex` (August, au_pac.mod).
   Replace them with `gen_pac_policy_*` and a generated host summary, or drop them.
4. **Undisclosed expectation terms.** The consumption income expectation `pe_yh` carries four live income terms outside the belief VAR
   (row CO2, `au_cyx_on`). `gen_pac_policy_consumption.tex` prints them; section 5.3 must say so.
5. **The belief core's activity law keeps the reference values.** Batch BV's native estimates are wrong-signed (`gen_belief_core_estimates.tex`:
   rate loading -0.0024, t -2.04). Section 3.2 must say why that row is not adopted.
6. **Undescribed variables:** 136 entries in 9 tables (`make_equation_variable_tables.py --todo`). Each Stage 4 drafter writes
   `documentation/rdp/tools/glossary/<section>.tsv`, with the unit read from the variable's own equation.
7. **G7 (dynamic contributions)** is built after the restructure lands (R507 (4)).
