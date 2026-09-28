<!-- model-sha1: 748c3d2e2144d5878706cc67ae6617079fa1b14d (L164A record; DP1 reverted, §1.-680) | written 2026-09-28 BEFORE apply_DP2.py ran | R139 -->
# Pre-registration: DP2 — the foreign-owned mining deduction re-weighted to potential's own mining elasticity (R139)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (§1.-323/-324).

## §0 The object
`AU_HH_YPOT = exp(AU_YSTAR_L)·(1 − phi_fo_w_qn_m·(e^q − 1)) − w_nm_g·AU_G`, q = AU_QNM_CYC − au_ypot_qk·(AU_ELS_L − AU_QM_TREND −
au_elsqmt_launch). Record: `phi_fo_w_qn_m = phi_fo·w_qn_m = 0.7·0.118 = 0.0826` (P63), which subtracts the foreign share of mining's
OUTPUT share while potential (a CES of AU_K and effective labour) carries mining only through aggregate capital (F-DH5a, §1.-674).
**R139 (principal, §1.-679):** the weight is φ_fo × ε_mining.

**The rule and its value (the arm and statistic named in `specs/SPEC_DP2_mining_arm.md`, committed eb7c71bf BEFORE the measurement):**
ε_mining = 100·Δlog Y*/100·Δq at Q100 on a permanent +0.01 `res_AU_IB_M` arm, R0, on the record (DP1 reverted, so the tree is L164A).
`evidence/dp2/tier0.txt`: **ε_mining(Q100) = 0.0631 → phi_fo_w_qn_m = 0.7 × 0.0631 = 0.044170** (record 0.0826). Disclosed beside it:
Q20 0.1396, Q40 0.0860, Q200 0.0569 on the same arm; the one-quarter arm 0.0229 @Q100; eps_tot_perm 0.0795 @Q100, 0.0715 @Q200 (a
comparison, not a candidate).

**Baseline drift (Tier 0 (b)):** the no-shock slice argument is large — q = +38.1 % at Q1, +31.4 % at Q200 — so the factor is 0.962 on
the record and 0.980 at the rule value; the no-shock YPOT LEVEL rises 2.13 % at Q1 (1.44 % at Q200). The level is absorbed by the
re-fitted `au_consumption_tar_const` (history) and the consumption target's launch rebase (mode 'T'); C-Q1 tests that it is.

## Build
`apply_DP2.py [--root <dd_twin dir>] [--dry]`: `blocks/consumption.m:95` `pprod('phi_fo') * pprod('w_qn_m')` → `pprod('phi_fo') * 0.0631`
(ε READ from the tier0.txt RULE line by the script, never typed), and the `blocks/consumption.mod:334` placeholder 0.0826 → 0.044170.
Sentinel `ROW DP2`. E0: both anchors once; the RULE line multiplies out to 1e-6. Dry-run on a scratch copy: diff = the two lines.

## Per-row gates (`dh_row_chain.sh DP2` with `CPV_ALLOW="--allow phi_fo_w_qn_m au_consumption_tar_const"`; a failed STOP reverts)
1. **STOP P1:** pilot aborts, or PILOT GATE not ALL PASS. Named risk: `consumption.m` CONTROL C-D arm L asserts the exact-vs-linear
   relative wedge exceeds 4.104304e-03; the record measures 1.0621e-02 and the wedge scales ~ with φ, so **predicted ≈ 5.5e-03** (passes).
2. **STOP P2:** Check H FAIL (law = history on AU_HH_YPOT is rebuilt with the new φ).
3. **STOP P3 (C-PV):** any `.inc` or `h_pac_*`/`pac_*` literal differs other than `phi_fo_w_qn_m` and `au_consumption_tar_const`.
4. **STOP P5 (C-Q1):** |100·Δlog AU_YER| at Q1 of the no-shock path ≤ 0.005 %.
5. **STOP P4:** Check RC not PASS after `run_unconditional.sh 200` (the YUP move is printed and disclosed, §1.-622 protocol).
6. **STOP P6 (mini):** a NEW kill-class LR row (mini_score.py under R75/R96/R99) or any arm not SOLVED.
7. **STOP P7:** pf_phase2 not PASS; gates-only not ALL WALLS PASS.

## Predictions (Tier 0, R0, `evidence/dp2/tier0.txt` (c) and `evidence/dp2/tier0_allarms.txt`; NOT STOPs, R129)
| object (R0) | record | predicted |
|---|---|---|
| eps_tot_perm consumption Q200 | +0.193 | **+0.44 ± 0.05** (argmax +0.643 @Q45, was +0.587 @Q14) |
| eps_tot_perm YPOT Q200 | −0.333 % | −0.04 ± 0.03 % |
| eps_tot_perm GDP Q200 | +0.617 | +0.676 ± 0.02 (the workflow's "± 0.05 unchanged" guess is superseded by Tier 0: +0.059) |
| eps_tot_perm u-gap Q200 / rate Q200 (LR5 REPORT trace, LD1 class) | −0.120 / +0.277 | −0.16 / +0.37 (the permanent-ToT trace GROWS, disclosed) |
| eps_tot_perm CPI y/y peak | +0.275 @Q3 | +0.275 (unchanged) |
| every other class arm (R0) | — | within ±0.01 of the record; **0 sign changes** on all 12 arms (tier0_allarms) |
- LR1/LR2/LR4 (the mini's arms): the workflow's "the factor is 1 on those arms" is NOT true on this model (baseline q ≠ 0 and q reads
  AU_ELS_L), so no exactness is claimed; the mini measures them.
- W3E-R HH_COR ρ1 within ±4e-4 of 0.98592 (prediction). YUP moves by the re-fit's launch effect (printed; no bar).
- MCE and HY: measured disclosures at DP7; the D3 kill applies to every cell (eps_tot_perm consumption is a D3 regained-sign row).

## Kill clauses at DP7
STANDING_CLAUSES @ e06c8ded3527; D0–D5. A D3 sign newly lost kills.

## Hand acts
At DP7: re-pins; DISCLOSURES.txt line 4 (F-DH5a closed by R139, measured numbers); Check X/T adjudication if flagged, ground "R139".

## Risks
- R1 C-Q1: the 2.1 % no-shock YPOT level shift must be absorbed at launch; if the consumption rebase does not take all of it, P5 stops.
- R2 the Q100 elasticity is lower than the ToT arm's (0.063 vs 0.080): the deduction is now smaller than R139's comparison arm would
  give; that is the pre-named arm's result, not a choice made after it.

---
## §5 OUTCOME (2026-09-28): REVERTED on STOP P3 (C-PV) — register §1.-681
P1 PASS (C-D wedge 5.5423e-03 as predicted), P2 PASS; P3: `h_pac_consumption_component1_constant` and `…_var_AUX_DIFF_10_lag_1` moved
outside the allowance. The target's nonstationary-component mint reads the rebuilt target history [inferred]. Re-land is the principal's call.
