<!-- model-sha1: joint blob bda55c40da2d (L164A + DP3 landed provisional, 180712c7; DP1/DP2 reverted) | written 2026-09-28 BEFORE apply_DP5.py ran | R142 -->
# Pre-registration: DP5 — the market employment host's short-run leg on MARKET GVA growth, re-estimated (R142)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (§1.-323/-324).

## §0 The object and the deciding specification (named here, before the estimate exists)
`diff(log(AU_N_MKT)) = … + au_n_dy·diff(log(AU_YER)) + …` (joint :2531; `blocks/employment.mod:327`), au_n_dy 0.5989 (t 3.75) and
au_n_pac_L1 0.5538 (t 4.72), both ESTIMATED by ROW L1's conditional NLS (`employment.m:196-212`, EC speed fixed at b0_n 0.5034).
**R142 (principal, §1.-679):** the leg reads MARKET GVA growth `diff(log(AU_Q_NM))` (AU_N_MKT's own coverage) and is re-estimated.
**Deciding specification:** the SAME code path and sample as L1 — `pac.estimate.nls('AU_EMP_PAC', eparams_c, dbase, rangePAC,
'annealing')` conditional on au_ecm_pac_n = b0_n, host range 1996Q2..2025Q4 (unchanged: the panel's q_market covers 1974Q3..2026Q1).
**R89 decision line (a named STOP, below):** au_n_dy adopted iff |t| ≥ 1.96; **if |t| < 1.96 the ROW REVERTS** (the code would set it to
0 — that is NOT a landing here). au_n_pac_L1 follows the L1 recipe unchanged (estimate if |t| ≥ 1.96, else production's b1_n). No
alternative regressor, sample or estimator is tried after the result.

## Inventory and the DP5.1 blocker (resolved by path (a))
- AU_Q_NM's history is the ABS sector panel's `q_market` column, read by `build_sector_layer.m` AFTER the employment block (pilot 6y/6z).
  **Path (a):** `build_dbase.m` puts the same column on the dbase before the block; **CONTROL C-DP5** in `build_sector_layer.m` asserts
  the layer's series equals it to 1e-10 on every quarter both are finite (a pilot abort = STOP P1).
- employment.mod declares AU_YER as varexo with ONE reader (this leg); it becomes AU_Q_NM (a declared-but-unread exogenous is a Dynare error).
- The employment `ok` mask gains AU_Q_NM; rangeOLS/rangePAC are unchanged (coverage above), so au_emp_tar_const, au_emp_scale and the
  AU_N_O drift/AR (dyn_ols, same sample, no Q_NM regressor) do NOT move.
- **⚖ PROVISIONAL DECISION (not covered by R138–R142), recorded in the register at this row: the C-PV allowance.** The workflow allows
  `au_n_dy`, `au_n_pac_L1` only and asserts `h_pac_n_*` byte-identical "because the belief companion reads the target". The code says
  otherwise: `employment.m:214` — "RE-MINT AT THE PORTED SPEEDS: h and the GN correction are functions of the host's own EC and LAG
  coefficients" — and au_n_pac_L1 is re-estimated. So every `h_pac_n_*` literal and `pac_n_component1_pac_growth_neutrality_correction`
  MAY move (39 names, `evidence/dp5/cpv_allow_mint_names.txt`; checked: no joint literal of the pac_n family lies outside it). This is
  decided BEFORE the build from the code's own statement (the DP2 lesson), not after a result. Nothing else may move: any other `.inc` or
  literal (incl. `h_pac_n_nm*`, the non-market host's mint, and every other block) is a STOP.

## Build
`apply_DP5.py [--root <dd_twin dir>] [--dry]` — A employment.mod (varexo AU_YER → AU_Q_NM; the leg → diff(log(AU_Q_NM))); B employment.m
(mask; the dy tag names the regressor; a `ROW DP5` report line prints au_n_dy/au_n_pac_L1 estimates, t and rangePAC); C build_dbase.m
(dbase.AU_Q_NM from q_market, asserted positive, ≥ 100 q); D build_sector_layer.m (CONTROL C-DP5). Sentinel `ROW DP5`; anchors 2+2+1+1
once each; dry-run on a scratch copy PASS. MCE/HY/PF joints inherit the host text from the base (build_joint_mce copies it; no anchor on
the old leg exists outside employment.mod).

## Per-row gates (`dh_row_chain.sh DP5`, `CPV_ALLOW="--allow au_n_dy au_n_pac_L1 <the 39 names>"`; a failed STOP reverts)
1. **STOP P1:** pilot aborts (incl. CONTROL C-DP5) or PILOT GATE not ALL PASS.
2. **STOP P-R89:** the `employment ROW DP5` line in the pilot log reports |t(au_n_dy)| < 1.96 → REVERT (checked right after the pilot).
3. **STOP P2:** Check H FAIL.
4. **STOP P3 (C-PV):** anything outside the allowance above differs.
5. **STOP P5 (C-Q1):** |100·Δlog AU_YER| at Q1 of the no-shock path ≤ 0.005 %.
6. **STOP P4:** Check RC not PASS after recalibration.
7. **STOP P6 (mini):** a NEW kill-class LR row or any arm not SOLVED.
8. **STOP P7:** pf_phase2 not PASS; gates-only not ALL WALLS PASS (W3E-R N_MKT included).

## Predictions (Tier 0, R0; `evidence/dp5/tier0_base.txt` (the DP3 tree), `tier0_qnm.txt` (scratch joint with the leg re-pointed, grid
au_n_dy ∈ {0.30, 0.599, 0.90}), `tier0_mechanism.txt`; NOT STOPs, R129). The estimate is not known, so predictions are CONDITIONAL on it:
| arm (R0) | now (YER leg, 0.599) | Q_NM leg @0.30 | @0.599 | @0.90 |
|---|---|---|---|---|
| eps_g u-gap argmax | −0.635 @Q2 | −0.553 @Q8 | −0.641 @Q2 | −0.872 @Q2 |
| eps_g policy-rate peak | +0.377 | +0.385 | +0.365 | +0.350 |
| eps_i u-gap peak | +0.332 @Q11 | +0.342 | +0.295 @Q12 | +0.281 @Q5 |
| eps_c u-gap | −0.395 @Q2 | −0.326 @Q7 | −0.541 @Q2 | −0.788 @Q2 |
| eps_s u-gap (D3 AGREE+ row, standing −) | −0.619 @Q17 | −0.626 @Q18 | **+0.701 @Q3** | +1.025 @Q3 |
| eps_wdr u-gap | −0.036 | −0.039 | −0.047 | −0.067 |
| eps_tot_perm u Q200 / rate Q200 | −0.120 / +0.277 | unchanged ± 0.002 | | |
Interpolate linearly in au_n_dy for the estimate; state the interpolated values in the landing entry beside the measured ones.
- **The workflow's expectation (eps_g u impact toward −0.44..−0.19) is NOT supported by Tier 0 at an unchanged coefficient:** on eps_g,
  market GVA rises +0.75 % at Q1 and +1.17 % at Q2 against GDP's +0.94 % / +1.16 % (`tier0_mechanism.txt`): the government's own
  production takes the larger LEVEL share (Q_NMK +2.9 %), but market GVA is the smaller base, so its PERCENT growth — what the leg reads —
  is about the same. The impact falls only if the estimate falls. Disclosed as a finding before the result.
- **D3 exposure:** eps_s/unemployment is the AGREE+ row standing wrong-signed; at ≥ ~0.5 it is predicted to REGAIN (a lobe crossing:
  +0.70 @Q3 vs the record's −0.62 @Q17 lobe); at 0.30 it stays standing. No D3 row is predicted to be LOST in R0 at any grid value
  (eps_c/policy-rate +, eps_s/policy-rate −, eps_g/CPI + hold on the grid). MCE/HY at DP7.
- W3E-R N_MKT ρ1 within ±2e-3 of 0.98313 (the DP3 value); HH_COR within ±4e-4 of 0.98608.

## Kill clauses at DP7
STANDING_CLAUSES @ e06c8ded3527; D0–D5. A D3 sign newly lost kills.

## Hand acts
At DP7: re-pins; RDP-H (au_n_dy's row names the new regressor through its tag); Check X S4/T if flagged; DISCLOSURES.txt line 1
(Okun: the measured impact and peak, or the correction factor k_okun printed by DH6 if the row reverts); `pf_gates_twin.m:341` comment
(names the old leg) updated.

## Risks
- R1 the estimate is insignificant → REVERT (the named STOP), the fiscal Okun impact stays an upper-bound disclosure.
- R2 the estimate is significant but LARGER than 0.599 → the fiscal and consumption u impacts GROW (Tier 0 @0.90): a landing that moves
  E4 the wrong way; it is the estimate's result, disclosed, not re-judged.
- R3 an estimator the inventory missed moves an .inc line → P3 STOP.

---
## AMENDMENT 1 (2026-09-28, after chain step 3 STOPPED, BEFORE steps 4–8 and any battery) — ⚖ PROVISIONAL, the principal's to overturn
**What stopped:** C-PV (P3) listed, besides the allowed parameter lines (au_n_dy 0.5989 → 0.4793, au_n_pac_L1 0.5538 → 0.5518, the 39
pac_n mint lines), two NON-parameter `.inc` diffs: `simulation/estimation/employment/exogenous.inc` (AU_YER removed, AU_Q_NM added,
re-sorted) and `simulation/estimation/employment/model.inc` (the host equation). Those files are the compiled form of Build edit A
(employment.mod), which §Build pre-registers; P3's text named parameters only — a gap in THIS prereg's wording, not an unforeseen move.
**Mechanical test (no judgement):** the pre snapshot's `model.inc` with the ONE pre-registered substitution `au_n_dy*diff(log(AU_YER))` →
`au_n_dy*diff(log(AU_Q_NM))` (1 occurrence) EQUALS the post file byte-for-byte; the pre `exogenous.inc` set minus AU_YER plus AU_Q_NM
EQUALS the post set (29 lines each). Nothing else in any `.inc` or literal moved (every other line ALLOWED by name).
**Decision taken (the principal's instruction: a decision the rulings do not cover is taken, recorded provisional, and the work
continues):** P3 is scored PASS on this test, and the chain resumes at step 4 (FROM=4). No bar, tolerance or allowance of any other
STOP changes; P-R89 already passed (au_n_dy 0.4793, t 4.51; au_n_pac_L1 0.5518, t 5.27; C-DP5 0.0e+00 over 133/131 q).
If the principal rules that a wording gap in P3 must revert the row regardless, DP5 reverts by §0.9 with this evidence kept.

---
## §5 OUTCOME (2026-09-28): LANDED PROVISIONAL — register §1.-683
P-R89 PASS (au_n_dy 0.4793, t 4.51); P1–P7 PASS with P3 scored by Amendment 1 (the principal's to ratify). Measured R0: eps_g u −0.551,
eps_i u +0.311, eps_c u −0.446, eps_s u −0.594 @Q17 (`evidence/dp5/landed_r0.txt`; measured, not interpolated — verifier item B).
