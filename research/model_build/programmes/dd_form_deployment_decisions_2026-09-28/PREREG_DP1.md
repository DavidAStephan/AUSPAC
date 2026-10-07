<!-- model-sha1: 748c3d2e2144d5878706cc67ae6617079fa1b14d (L164A record) | written 2026-09-28 BEFORE apply_DP1.py ran | R138 -->
# Pre-registration: DP1 — θ_h = 0.323, the S3 (ex-2020/21) estimate, decides (R138)

Clauses: auspac/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (§1.-323/-324).

## §0 The object
`auspac/model/apply_live_n_target.m:128` assigns `au_theta_h = 1 - 0.30/(1 - 0.67);` (0.0909, the FR-BDF-derived class value R133 used [superseded]
because the pre-set S1 estimate was not identified) into the joint `.mod`. The live employment target's gap leg reads
`AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)` in the base (R0/HY/PF) and in the MCE form (`build_joint_mce.m`, which reads the NAME, unchanged).
**R138 (principal, §1.-679)** makes S3 decisive: `research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh3/theta_h_fit.txt`,
"S3 = S1 excluding 2020Q1-2021Q4 … long-run +0.3230 (s.e. 0.1578, t +2.05)". **Value: 0.3230, ESTIMATED** (ROW DP1, R138: S3 ex-2020/21,
t 2.05). The principal's act is the choice of deciding specification; the agent applies it and does not re-open it.

**Scope limits, carried from PREREG_DH3 §0 (unchanged):** (i) LIVE-ONLY — the belief companion's AU_N_HAT and its minted h_pac literals
do not change, so C-PV runs STRICT with no allowance. (ii) Hours-gap disclosure: AU_H_GAP is read by no equation, so the intensive margin
is not carried as labour input; the labour-input identity is not closed in the reporting variable. (iii) The fiscal u impact runs through
`au_n_dy·Δlog YER` (R89) and is DP5's object, not this row's.

## Build
`apply_DP1.py [--root <dd_twin dir>] [--dry]`: ONE anchor in `apply_live_n_target.m` — the assignment text
`au_theta_h = 1 - 0.30/(1 - 0.67);   // ROW DH3 (R133, register 1.-672): …` → `au_theta_h = 0.3230;   // ROW DP1 (R138, register 1.-680): …
ESTIMATED S3 ex-2020/21 …`. Sentinel `ROW DP1`. E0 (before any write): the anchor found exactly once; no Check T phrase in the new text.
Post-pilot check: `grep -c "au_theta_h = 0.3230"` = 1 in every compiled `auspac/model/consumption_joint*.mod` that declares au_theta_h.

## Per-row gates (the DH row chain, `research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/tools/dh_row_chain.sh DP1`; a failed STOP reverts)
1. **STOP P1:** pilot aborts (`grep "PILOT: ABORTED"`), or PILOT GATE not ALL PASS.
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (C-PV strict, no allowance):** any `auspac/simulation/**/*.inc` or any `h_pac_*`/`pac_*` literal in any compiled joint
   differs from the pre snapshot.
4. **STOP P5 (C-Q1):** the row's own no-shock effect at Q1, |100·Δlog AU_YER| ≤ 0.005 %.
5. **STOP P4:** Check RC not PASS after `run_unconditional.sh 200`.
6. **STOP P6 (mini):** a NEW kill-class LR row (mini_score.py under R75/R96/R99) or any arm not SOLVED; LR1/LR2 exact.
7. **STOP P7:** pf_phase2 not PASS; gates-only not ALL WALLS PASS (W3E-R every host ≤ 0.99288, incl. AU_N_MKT).

## Predictions (Tier 0 on the record, R0: `evidence/dp1/tier0.txt`, `evidence/dp1/tier0_allarms.txt`; NOT STOPs, R129)
| arm (R0) | record (Tier-0 reproduction) | predicted at θ_h 0.323 | band (warning) |
|---|---|---|---|
| eps_i unemployment-gap peak | +0.332 @Q11 | **+0.246 ± 0.01** @Q11 | +0.11..+0.22 (still OUTSIDE by ~0.03, disclosed) |
| eps_i GDP trough | −0.532 @Q8 | −0.530 ± 0.005 | −0.68..−0.147 |
| eps_i N_MKT trough | −0.654 @Q12 | −0.487 ± 0.01 | — |
| eps_g unemployment impact | −0.635 @Q2 | −0.635 ± 0.005 (unchanged: the host's growth leg, DP5's object) | −0.44..−0.19 |
| eps_g policy-rate peak | +0.377 @Q12 | **+0.285 ± 0.01** | +0.22..+0.28 (at the edge) |
| eps_g CPI y/y argmax | +0.224 @Q5 | +0.222 ± 0.005 | +0.147..+0.445 |
| eps_c policy-rate peak | +0.226 @Q10 | +0.169 ± 0.01 (D3 row, sign +: holds) | — |
| eps_s policy-rate | −0.370 @Q11 | −0.283 ± 0.01 (D3 row, sign −: holds) | −0.28..0 |
| eps_s unemployment (standing D3 miss) | −0.617 @Q17 | −0.487 ± 0.01 (still wrong-signed; standing, not new) | +0.353 |

- **u-gap decomposition (eps_i, at the peak):** heads leg +0.433 → +0.325, participation −0.084 → −0.066 (the whole move is heads).
- **Tier-0 all-arm sign changes against the record (R0, rule quarter): 3, none on a D3 class-consensus row** — eps_c/dwelling
  (−0.3245 @Q11 → +0.3077 @Q3), eps_s/consumption (+0.424 @Q19 → −0.416 @Q5), eps_s/imports (+0.536 @Q15 → −0.477 @Q5): each a
  biphasic LOBE SWAP (the other lobe ≥ 0.9 of the argmax on the record), a D2 disclosure; scored at DP7 under R50's lobe rule if the checker
  reads them.
- **W3E-R (prediction):** HH_COR ρ1 within ±4e-4 of 0.98592; N_MKT ρ1 within ±1e-3 of 0.98308. The wall itself is STOP P7.
- **LR:** θ_h multiplies a gap, so LR1/LR2/LR4 are untouched by construction (the mini asserts it).
- **MCE and HY:** no direction predicted; MEASURED DISCLOSURES at DP7 (the D3 kill applies to every cell).

## Kill clauses at DP7
`auspac/aux/STANDING_CLAUSES.md` @ e06c8ded3527; D0–D5 as in `WORKFLOW_DEPLOYMENT_HARDENING.md` §0.5. A D3 sign NEWLY lost kills.

## Hand acts
At DP7: re-pins; RDP-H (θ_h becomes an ESTIMATED row: the ROW DP1 comment says "ESTIMATED"); Check X/T adjudication if flagged, ground
"R138, the principal's choice of deciding specification; S3 t 2.05".

## Risks
- R1 the eps_i u peak stays above the band's far edge (+0.246 vs +0.22): a disclosure, not a tune (bands are warnings).
- R2 the lobe swaps above may be read by D3's lobe rule if the checker's class set includes them; they are not AGREE rows today.

---
## §5 OUTCOME (2026-09-28, after the chain): REVERTED on STOP P6 — register §1.-680
P1–P5 PASS; **P6 mini: 2 new kill-class rows**, LR4/eps_pibar_perm/HY/AU_K (+0.0595 @T vs tol 0.05) and AU_KB_NM (+0.1235, MOVING).
Both rows are SMALLER at T than on the record (+0.0784 / +0.1573, R75 CONVERGING there) but non-monotone, so R75's shape rule fails them.
T = 400 diagnostic (not D0): +0.0038 / +0.0073 at Q400. Predictions were not reached (the chain stopped before any battery). The
"≥ 0.9 lobe ratio" wording in the predictions section is [unverified] (verifier read (a)). The verdict question is the principal's.
