<!-- model: L165A + DP1b landed provisional (cd8355c0), joint blob 5c887c9bd23f | written 2026-09-28 BEFORE apply_DP2.py re-ran | R139 + R144 -->
# Pre-registration: DP2b — the foreign-owned mining deduction re-weighted, re-landed with NL4-E2d's allowance (R139 + R144)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 0955470c980d. R8 block status: EMPTY.

## §0 The object and the rule (unchanged from PREREG_DP2 and `specs/SPEC_DP2_mining_arm.md`, committed eb7c71bf)
φ_fo_w_qn_m := au_phi_fo × ε_mining, ε_mining = 100·Δlog Y*/100·Δq at Q100 on the permanent +0.01 res_AU_IB_M arm, measured on the tree as
it stands (the spec's words: after DP1 — now DP1b). **Re-measured (`evidence/dp2b/tier0.txt`, = `evidence/dp2/tier0.txt` now; DP2's L164A
run kept as `evidence/dp2/tier0_DP2run_L164A.txt`): ε_mining(Q100) = 0.0663 → φ_fo_w_qn_m = 0.7 × 0.0663 = 0.046410** (DP2 read 0.0631 on
L164A; the tree moved by DP3, DP5, DP1b). `apply_DP2.py` reads the RULE line (unchanged script).

## The allowance — R144 (§1.-687), NL4-E2d's (§1.-654), fixed before this build
`CPV_ALLOW="--allow phi_fo_w_qn_m au_consumption_tar_const au_hh_ocor_drift au_hh_ocor_ar_L1 h_pac_consumption_component1_constant
h_pac_consumption_component1_var_AUX_DIFF_10_lag_1"`. Mechanism (stated, verifier read of DP2): the SUR drift/AR of AU_HH_OCOR_L re-fit on
the rebuilt target history and feed component 1 of the consumption h-vector. Anything else moving is a STOP.

## Per-row gates: PREREG_DP2's P1–P7 unchanged (P1 names CONTROL C-D arm L: record wedge 1.06e-2 × 0.0464/0.0826 ≈ 5.8e-3 > 4.10e-3).

## Predictions (Tier 0 on the DP1b tree, R0; `evidence/dp2b/tier0.txt` (c), `evidence/dp2b/tier0_allarms.txt`; NOT STOPs)
| object (R0) | now | predicted |
|---|---|---|
| eps_tot_perm consumption Q200 | +0.262 | +0.52 ± 0.05 (peak +0.597 → +0.656) |
| eps_tot_perm GDP Q200 | +0.651 | +0.717 ± 0.02 |
| eps_tot_perm policy rate Q200 (LR5 trace) | +0.220 | +0.290 (grows, disclosed) |
| eps_tot_perm u-gap Q200 | −0.096 | −0.126 (grows, disclosed) |
| every other arm | — | < 0.035 move except the two lobe swaps below |
- Tier-0 sign changes: 2 — eps_ustar A/CPI and eps_pop_bar B/CPI swap back to their L165A lobe (unbanded; not D3 rows). No D3 loss predicted.
- No-shock YPOT level +2.0 % at Q1 (absorbed by the re-fitted constant and the consumption rebase; C-Q1 tests it).
- W3E-R HH_COR ρ1 within ±6e-4 of 0.98549 (the DP1b value).

## Kill clauses at DP7b: STANDING_CLAUSES @ 0955470c980d; D0–D5.

---
## §5 OUTCOME (2026-09-28): REVERTED on STOP P5 (C-Q1 +0.0054 % vs 0.005 %) — register §1.-689
P1–P3 PASS (C-PV with R144's allowance: exactly the allowed names moved). Risk R1 realised by 0.0004 pp.
