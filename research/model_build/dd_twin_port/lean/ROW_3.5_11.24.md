<!-- repo-head: 5b59a3c8 | base: L92R (7.5(i) landed, declared R58) | written: 2026-09-15 -->
# ROW 3.5 (+3.5m imports) and ROW 11.24 — trade targets on production's competitiveness LEVELS; a floor is a stall. Tag `L93A`

Scripts: `apply_11_24.py` (2 anchors; `pf_solve_pereq.m`) and `apply_3_5.py` (21 anchors; exports/imports `.m`/`.mod`, `shock_base_of.m`,
`phase_attribution.m`). Snapshot `research/model_build/dd_twin_port/lean/snap_3.5_L93/` (from `git show HEAD`, every file byte-equal to the tree).
Owner: row 11.20, the blocker of row 10.4 (`research/model_build/dd_twin_port/lean/ROW_11.20.md` M1–M4).

## Why together
- 11.24 is a pure harness rule: a no-op wherever ramps STALL normally, which is true on the landed model (L92R).
- The 3.5 port's MCE 2T seed needs it (`p35ramp`: NON-CONVERGED at relres 1.1e-15 without the rule, solved with it).
- 11.24 cannot move any number except where a ramp previously truncated, and no landed exhibit truncates (every L92R PF token PASS).

## Scratch smoke (`c36`: full pilot 12:19 rebuilt, PILOT GATE ALL PASS; class table; scoreboard over it)
- Compiled joint: `AU_X_O … +au_gamma_x*AU_RER_PQ_GAP`; `AU_M_O … +AU_RPM_NE_GAP*au_gamma_m_ne_w+AU_RPM_E_GAP*au_gamma_m_e_w`;
  `AU_RPM_NE_GAP = (AU_P_M_NE_L-AU_P_QNM_L)/100`.
- **D2′ PASS (0 implausible); 2×-edge cleared 3** (`eps_tot_perm/gdp_pct` in R0, MCE, HY); NEW 0.
- **D3: 6 regained**:
  - `eps_tot_perm/policy_rate` in R0 and MCE (row 11.20's object);
  - MCE `eps_tot_perm/dwelling`;
  - `eps_pQ_nm/gdp` in all three regimes.
- New disagreements:
  - `eps_tot_perm/consumption` early dip (R0 −0.032 @Q70, MCE −0.074 @Q6, HY −0.044): R59 immaterial;
  - MCE `eps_s` policy/unemployment: R59 immaterial;
  - R0 `eps_g/cpi` R50 lobe-crossing.
- Class counts (disclosure): R0 20 → 21, MCE 17 → 16, HY 15 → 18.
- ⚠ The smoke's P2 (vs the previous battery's equivalence report) and P5 (git) are scratch-instrument artefacts; D5 was read from stale PF
  copies. **The battery is the record.**

## Predictions (BEFORE `L93A`)
| # | prediction | a miss means |
|---|---|---|
| Q1 | PILOT ALL PASS; the compiled `.mod` carries both level targets and the two identities | void ⇒ fix the build |
| Q2 | D1 PASS; PF phase 2 PASS; no `pf_termpe` refusal | ⇒ REVERT |
| Q3 | D2′ 0 implausible; 2×-edge NEW 0 | ⇒ REVERT |
| Q4 | D3 PASS (the new disagreements score R59/R50 as on scratch) | a kill ⇒ REVERT |
| Q5 | D5 PASS: PF gates W1/W3e, E2/E3, TIER 1 in R0/PF/HY, `fx_ok` | a wall ⇒ REVERT |
| Q6 | R0 `eps_tot_perm`: exports < 0 at Q20 and policy rate > 0 at Q80 (production −0.64, +0.03) | the port did not reach the model |
| Q7 | Check U / MJ / X / BR / coverage pins move, and are re-pinned only after adjudication | — |

## Adjudication — battery `L93A` (evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_20/L93A.done`, `class_table_report_L93A.txt`)
Token: **`EXIT CONDITION MET (R58) -- D1-D5 PASS`**; the class-table controls P1/P2/P4/P5 PASS in battery. `mod_sha1 999d4269b5a6`; endo 388 → 390
(the two relative-price identities), param 734 → 735.

| # | verdict | measured |
|---|---|---|
| Q1 | ✅ MET | PILOT ALL PASS (rebuilt 12:29); compiled `.mod` carries `+au_gamma_x*AU_RER_PQ_GAP`, `+AU_RPM_NE_GAP*au_gamma_m_ne_w+AU_RPM_E_GAP*au_gamma_m_e_w`, `AU_RPM_NE_GAP = (AU_P_M_NE_L-AU_P_QNM_L)/100` |
| Q2 | ✅ MET | D1 PASS; PF phase 2 PASS; no refusal |
| Q3 | ✅ MET | D2′ 0 implausible; 2×-edge NEW 0, **cleared 3** (`eps_tot_perm/gdp_pct` R0/MCE/HY) |
| Q4 | ✅ MET | D3 PASS, 6 regained (`eps_tot_perm/policy_rate` R0 + MCE; MCE `eps_tot_perm/dwelling`; `eps_pQ_nm/gdp` ×3); new disagreements R59 immaterial / R50 lobe-crossing, exactly as smoked |
| Q5 | ✅ MET | PF gates ALL WALLS PASS; E2/E3 ALL WALLS PASS; TIER 1 R0/PF/HY; BGP walls PASS; HY PHASE-PROPERTY |
| Q6 | ✅ MET | R0 `eps_tot_perm/policy_rate` +0.0083 @Q200, now class-signed (was −0.0465); exports/imports path as in M4 V2 |
| Q7 | paid | Check U: 8 claims + README §6.2 by hand; scoreboard `--repin`; RDP table regenerated (TT PASS); Check R: 4 historical mentions of the retired proxies pinned; coverage map `ln_x_eq`/`ln_m_ne_eq` SUBST → PARTIAL (Check C regenerated its inventory). Guard sweep after re-pins: only Z (59 → 53 findings), Q (32 → 30 hard-stale) and W (re-freeze deferred to the final state) fail |

Class counts (disclosure): R0 20 → 21, MCE 17 → 16, HY 15 → 18. **VERDICT: LAND** rows 3.5 (+3.5m) and 11.24.
