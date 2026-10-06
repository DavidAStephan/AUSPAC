<!-- model-sha1: 748c3d2e2144d5878706cc67ae6617079fa1b14d (L164A record; DP1 §1.-680 and DP2 §1.-681 reverted) | written 2026-09-28 BEFORE apply_DP3.py ran | R140 -->
# Pre-registration: DP3 — the oil-into-food CPI leg removed, au_food_omega = 0 (R140)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (§1.-323/-324).

## §0 The object
`AU_P_FOOD_STAR_L = AU_P_QNM_L + au_food_omega·(AU_P_OIL_AUD_L − AU_PQ_NM_CYC)` (joint; `prices.mod:1639`), `au_food_omega =
pprod('omega_food') = 0.1171` set in `blocks/prices.m:1052` (port_ef), the food history rebuilt from it (`prices.m:1105, :1155`), the
CPI aggregate history `AU_PI_AU` built from the components (`prices.m:1634`). ABS: CPI food y/y on AUD fuel import prices +0.0065,
t 0.93 (`research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh5/passthrough.txt`) — not identified. **R140 (principal, §1.-679):
au_food_omega = 0.** The equation's FORM is kept (a re-estimate re-opens it by one value) and the zero is LOCKED by Check A.

## Inventory (MATLAB-free, done before this file; the lesson of DP2's STOP)
- **Readers of the food objects:** AU_P_FOOD_STAR_L → AU_PI_AU_FOOD, AU_P_FOOD_L (their own ECM); AU_PI_AU_FOOD → AU_PI_AU (weight
  au_cpi_w_food) → AU_CPI/AU_PQ. AU_P_OIL_AUD_L stays LIVE through the export-price block (AU_PI_X, AU_P_X_STAR_L), so no variable goes dead.
- **History:** prices.m rebuilds AU_P_FOOD_STAR_L, AU_PI_AU_FOOD, AU_P_FOOD_L and AU_PI_AU with the new ω, and res_AU_PQ_C (the data-CPI
  wedge) with them; EF-C1..C4/C9 and PQ1-F assert the laws on the full history, Check H re-checks law = history.
- **Estimators that could re-fit (every dyn_ols/sur/nls call in dd_twin/blocks/*.m read):** none reads AU_P_FOOD_*, AU_PI_AU_FOOD,
  AU_PI_AU or AU_CPI. The price host NLS reads AU_COE, AU_PIW_GAP, AU_PI_M, AU_PQ_NM, its target, AU_RER_PQ_GAP, AU_YER; the esat_pq
  companion's states are the shared core + AU_PQ_O/PIW_GAP/PQ_HAT; policy's rule reads AU_PI_GAP (a data-stage series); wages and
  fiscal read AU_PQ (data CPI) / AU_P_C_L (core). **So the C-PV allowance is `au_food_omega` ALONE**; anything else moving is a STOP.
- **Placeholder:** prices.mod DECLARES au_food_omega and assigns no value (set_param_value from port_ef), so the workflow's 1e-3
  placeholder step has NO subject (disclosed; nothing to adapt).
- **EF-C6** asserts PRODUCTION's omega_food ≠ 0 ("write the leg out") — still true, so it passes; a note records the twin's ruled zero.

## Build
`apply_DP3.py [--root <dd_twin dir>] [--dry]`: (A) `prices.m:1052` `'au_food_omega', pprod('omega_food')` → `'au_food_omega', 0` with the
ROW DP3 comment; (B) a two-line note after EF-C6; (C) `dd_twin/aux/check_zero_lock.py` LOCK gains
`dict(twin='au_food_omega', block='prices', prod=None, value=0.0, why=…R140…)` (S1 reads prices/parameter-values.inc, S2 every .mod that
assigns it). Sentinel `ROW DP3`; E0 anchors once each; dry-run on the live tree PASS.

## Per-row gates (`dh_row_chain.sh DP3` with `CPV_ALLOW="--allow au_food_omega"`; a failed STOP reverts)
1. **STOP P1:** pilot aborts or PILOT GATE not ALL PASS (EF-C1..C9, PQ1-F/G, AG-C9 all run in the pilot).
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (C-PV):** any `.inc` or `h_pac_*`/`pac_*` literal differs other than `au_food_omega`.
4. **STOP P5 (C-Q1):** |100·Δlog AU_YER| at Q1 of the no-shock path ≤ 0.005 %.
5. **STOP P4:** Check RC not PASS after recalibration.
6. **STOP P6 (mini):** a NEW kill-class LR row or any arm not SOLVED.
7. **STOP P7:** pf_phase2 not PASS; gates-only not ALL WALLS PASS.
After the chain: the guard sweep must read 26/26 with Check A showing the new lock ok (S1 and S2).

## Predictions (Tier 0 on the record, R0, `evidence/dp3/tier0_allarms.txt`; NOT STOPs, R129)
| arm (R0) | record | predicted at ω = 0 | band (warning) |
|---|---|---|---|
| eps_tot_perm CPI y/y peak | +0.2754 @Q3 | **+0.107 ± 0.01** @Q2 | +0.01..+0.10 (was 2.75× the far edge; now 0.007 above it) |
| eps_s CPI y/y trough | −0.9382 @Q4 | **−0.863 ± 0.01** (shrinks; still 0.06 outside −0.8) | −0.8..−0.386 |
| eps_i CPI y/y | −0.1681 @Q8 | −0.170 ± 0.005 | — |
| eps_g CPI y/y | +0.2236 @Q5 | +0.230 ± 0.005 | +0.147..+0.445 |
| eps_pQ_nm CPI y/y | +0.6002 @Q3 | +0.610 ± 0.005 | — |
| eps_s GDP / policy rate | −1.287 / −0.370 | −1.251 / −0.377 | — |
| eps_tot_perm consumption peak / Q200 | +0.587 @Q14 / +0.193 | +0.599 / +0.193 | — |
| eps_tot_perm policy rate Q200 | +0.277 | +0.277 (unchanged) | — |
- **D3 CPI rows (the class signs this row must keep):** eps_i −, eps_s −, eps_g +, eps_tot_perm + — all hold in R0 at Tier 0.
- **Tier-0 sign changes (2), neither a D3 LOSS:** eps_s/business_investment −1.988 @Q5 → +1.981 @Q13 (class SPLIT, not D3-tested; a
  knife-edge lobe swap, the two lobes within 0.4 % of each other [inferred from the two cases' argmax magnitudes]);
  **eps_tot_perm/dwelling_investment +0.2998 @Q4 → −0.1846 @Q200 in R0 — the class AGREE− row standing OPEN on the record (D3_OPEN R0
  and HY, §1.-676's R50 lobe-crossing): R0 is predicted to REGAIN the class sign.** HY/MCE measured at DP7.
- W3E-R PQ_NM ρ1 within ±2e-3 of 0.98802 (the thin host after DH4; wall 0.99288 is STOP P7). LR: a price-level target leg on a
  component; LR1/LR2/LR4 unaffected by construction is NOT claimed — the mini measures them.

## Kill clauses at DP7
STANDING_CLAUSES @ e06c8ded3527; D0–D5. A D3 sign newly lost kills.

## Hand acts
At DP7: re-pins (the eps_tot_perm/dwelling D3_OPEN pins move if R0/HY regain); DISCLOSURES.txt line 4 (F-DH5b closed by R140, measured
CPI +0.107); Check X/T adjudication if flagged, ground "R140, a ruled zero on an unidentified AU pass-through (t 0.93)".

## Risks
- R1 a D3 CPI sign in HY/MCE — not measured by Tier 0; the battery decides.
- R2 an estimator the inventory missed moves an .inc line → P3 STOP (DP2's failure mode); the inventory above is the defence.

---
## AMENDMENT 1 (2026-09-28, after verifier read (a) returned STOP; written during chain step 5, BEFORE step 7 and any battery)
**Verifier STOP (the post-chain sweep line):** Check A S2 scans every `.mod` under dd_twin/model; three GITIGNORED, stale probe joints
`consumption_joint_t19{,ia,ib}.mod` (written 2026-09-04 by `dd_twin/probes/t19_prod_loop_probe.m`, regenerated only by that probe, read
by nothing in any pilot/chain/battery) still assign au_food_omega = 0.1171, so "26/26 with Check A ok" could not hold. The five older
locks pass on them only because their values never changed. **Remedy (agent, disclosed, no checker edit and no lock edit):** the three
files are archived to `evidence/dp3/stale_t19_joints_2026-09-04.tar.gz` (values recorded in `evidence/dp3/stale_t19_values.txt`) and
removed from dd_twin/model; re-running the t19 probe regenerates them from the live joint. The pf/mce/hyb joints clear at step 7
(regenerated from the base joint). The sweep line stands as written.
**Verifier advisories, recorded:** (a) `prices_block_report.txt` prints au_food_omega "PORTED ... via pprod" — false for a ruled zero;
the report text is corrected at DP7 (the block's print line), not by hand-editing a generated report. (b) §1.-682 is forward-cited by the
new comments until the landing entry exists. (c) C-Q1 passed (Q1 ΔYER −0.0011 %), but the no-shock AU_PI_AU level moves −7.4 % at Q1
(a rate of ≈ −0.045 pp/q) and AU_W_G_GAP −5.3 % @Q8 — not predicted; disclosed, measured again at DP7.

---
## §5 OUTCOME (2026-09-28): LANDED PROVISIONAL — register §1.-682
P1–P7 PASS; step 8 PASS on the pre-registered file set after the t19 restore (see §1.-682). Scored at DP7 (L165A).
