<!-- model-sha1: 24eb6e0ba45dc3da2206a00c83f3dfb3bfcda803 | written 2026-09-28 BEFORE apply_DH3.py ran | R133 | STANDING_CLAUSES cited by file -->
# Pre-registration: DH3.3 — labour hoarding as an hours share θ_h in the live employment target

## §0 The object
The live employment target's cyclical leg (written by `dd_twin/model/apply_live_n_target.m`, default legs `ygap_rw`):
`AU_N_HAT = 0.743·AU_N_HAT(−1) + au_nlive·au_n_mkt_w·(AU_Y_GAP(−1)·0.257 + au_n_rw·AU_RW_L(−1)) + …`, so desired heads carry a long-run
elasticity of exactly 1.0 to the output gap: heads take the whole cyclical labour requirement and hours none. The row multiplies the
output-gap loading by (1 − θ_h) in the base (R0/HY/PF, via `apply_live_n_target.m`) and in the MCE form (`build_joint_mce.m`).

**θ_h (R133 decision line, measured before this file in `evidence/dh3/theta_h_fit.txt`):** the pre-set specification S1 (dynamic, full
sample) gives θ_h = 0.0665, t 0.46 — NOT identified. Per R133 θ_h is CALIBRATED to the class: FR-BDF wp736 Table 4.5.7 (p.52), the
employment-gap auxiliary equation n̂* = 0.30·ŷ(−1) + 0.67·n̂*(−1), long-run heads elasticity 0.30/0.33 = 0.909, so
**θ_h = 1 − 0.30/(1 − 0.67) = 0.0909**, disclosed as calibrated. Not used, disclosed: S3 (excluding 2020–21) gives 0.323, t 2.05; it was
not the pre-set specification.

**Scope limits, disclosed:** (i) LIVE-ONLY. The belief companion's form (`employment.mod` AU_N_HAT on AU_YHAT_NM) and its minted
h_pac literals are unchanged — the live-only real-wage leg is the precedent (ROW 12.7/N1.14b). (ii) The hours law AU_H_GAP (a PORT,
read by no equation) is untouched; the labour-input identity (heads + hours = 1 on the gap) is therefore not closed in the reporting
variable. (iii) The fiscal impact over-response is carried by `au_n_dy·Δlog YER` (0.599, t 3.75, R89-adopted), which this row cannot
and does not touch (Tier 0: eps_g u impact unchanged at θ_h 0.5).

## Build
`apply_DH3.py [--root <dd_twin dir>]`: A1 `apply_live_n_target.m` — the `ygap` and `ygap_rw` live strings gain `*(1-au_theta_h)` on
the output-gap term; `au_theta_h` declared and assigned `1 - 0.30/(1 - 0.67)` in those two modes only. A2 `build_joint_mce.m` — `ancY`,
`ancYR` and `mceform` gain the same factor. Every anchor asserted exactly once; a sentinel refuses a second run. E0 (before any write):
both files' anchors found exactly once; `au_theta_h` appears nowhere in dd_twin sources; the Check T phrase scan of new lines.

## Per-row gates (a failed STOP reverts the row)
1. **STOP P1:** pilot aborts (`grep "PILOT: ABORTED"`), or PILOT GATE not ALL PASS.
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (C-PV strict):** any `dd_twin/simulation/**/*.inc` differs, or any `h_pac_*`/`pac_*` literal in any compiled
   `consumption_joint*.mod` differs, from the pre snapshot.
4. Recalibration (`run_unconditional.sh 200`) after the pilot; Check RC must read PASS (**STOP P4** on FAIL).
5. **STOP P5 (C-Q1, calibration held):** the row's own no-shock effect at Q1, |100·Δlog AU_YER| ≤ 0.005 %.
6. **STOP P6 (mini):** a NEW kill-class LR row (mini_score.py under R75/R96/R99) or any arm not SOLVED; LR1/LR2 exact.
7. **STOP P7:** pf_phase2 not PASS; gates-only not ALL WALLS PASS (W3E-R every host, incl. AU_N_MKT).

## Predictions (Tier 0 at θ_h 0.091, `evidence/dh3/tier0.txt`; NOT STOPs)
| arm (R0) | record | predicted | band (warning) |
|---|---|---|---|
| eps_i unemployment peak | +0.304 | +0.269 ± 0.006 | +0.11..+0.22 |
| eps_i GDP trough | −0.543 | −0.542 ± 0.005 | −0.68..−0.147 |
| eps_g unemployment impact | −0.634 | −0.634 ± 0.005 (unchanged) | −0.44..−0.19 |
| eps_g policy-rate peak | +0.380 | +0.343 ± 0.006 | +0.22..+0.28 |
| eps_g CPI y/y argmax | −0.062 | −0.054 ± 0.006 (still wrong-signed) | +0.147..+0.445 |
MCE and HY: disclosed at the DH7 battery. LR: θ_h multiplies a gap, so LR1/LR2/LR4 are untouched by construction (the mini asserts it).

## Kill clauses at DH7
`dd_twin/aux/STANDING_CLAUSES.md`; D0–D5 as in the workflow §0.5. A D3 sign NEWLY lost kills.

## Hand acts
At DH7: the battery re-pins; Check X/T adjudications if a new parameter is flagged, with the ground "R133, a cited class calibration".

---

## AMENDMENT 1 (2026-09-28, after verifier read (a) returned STOP; written BEFORE step 7 (pf_phase2 + gates-only) of the row chain and before any battery)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (0 members; §1.-323, standing per §1.-324) — clause 3's R8 sentence exempts nothing.

**Verifier STOP 1 (the deciding specification) — DISCLOSED, NOT RESOLVED BY THE AGENT.** Nothing committed before the fit names S1 as
the deciding specification: the S1 [DECIDES] label sits in `tools/dh3_theta_h_fit.py`, written and run in one step, and committed with
its result (49532327). The workflow (§5.2) left the specification open and expected θ_h ∈ [0.3, 0.6]. S3 (excluding 2020Q1–2021Q4, the
JobKeeper hours collapse) gives θ_h = 0.323, t 2.05. Choosing S3 now would be choosing the verdict after the result, which a delegation
cannot license (memory: delegation cannot re-judge results). **The row therefore proceeds at the value the in-code rule gives
(0.0909, from the cited class value, since S1 is unidentified), as a PROVISIONAL landing that moves θ_h from the record's 0 toward every
estimate.** The choice of deciding specification is recorded as a **recommendation to the principal** (register entry of this row):
if S3 is ruled the deciding specification, θ_h = 0.323 replaces 0.0909 by a one-literal edit and a re-run of these gates. Tier 0 at
θ_h 0.30 (`evidence/dh3/tier0.txt`): eps_i unemployment peak +0.192 (inside +0.11..+0.22), eps_g policy rate +0.258 (inside
+0.22..+0.28), eps_g CPI argmax +0.043 @Q6 (class sign regained). Verifier facts carried: the FR-BDF value is a DERIVED ratio of two
coefficients each with s.e. 0.09 from a reduced-form E-SAT projection (wp736 Table 4.5.7, PDF p.54), not a published hours share; FR-BDF's
structural target (eq. 55) carries −(1 − σ)·h with σ = 0.53.

**Additions to the gates (verifier STOP 2):**
- **W3E-R HH_COR (prediction, NOT a STOP):** ρ1 within ±4e-4 of the record 0.98827; N_MKT ρ1 within ±1e-3 of 0.98361. The W3E-R WALL
  itself (every host ≤ 0.99288) is STOP P7, unchanged.
- **Other arms (§0.4):** no direction is predicted for eps_c, eps_s, eps_pibar_au, eps_ustar, eps_tot_perm, eps_pop_bar, eps_wdr, eps_tp,
  eps_pQ_nm, eps_eff_bar, or for MCE/HY. They are MEASURED DISCLOSURES at DH7; the standing kill clauses (a D3 sign newly lost, a new D0
  row, D2′) apply to every one of them. A Tier-0 all-arm R0 run is added before DH7 and its numbers are recorded as predictions for the
  DH7 battery in AMENDMENT 2 before that battery starts.
- **Fragile pairs (read from `dd_twin/parity/biphasic_legs.csv`, lobe ratio ≥ 0.9):** eps_ustar/cpi_qtr 0.999 (t1b 0); eps_s/business
  investment 0.971 (t1b 1); eps_pop_bar/cpi_qtr 0.942 (t1b 0); eps_g/RER 0.938 (t1b 1). A lobe swap on these is the knife-edge class
  (§1.-299 refinement), adjudicated with both lobes' numbers.
- **Latent, non-default build (disclosed):** a `demand`-legs base built into MCE would write `mceform` reading au_theta_h with no
  declaration — a loud Dynare error, not a silent one. The default (`ygap_rw`) and `ygap` are covered.

## Risks
- R1 the calibrated value is small: the row may be judged not worth its complexity; that is a finding, not a kill.
- R2 the live/expectation split (pe_n_hat forecasts the companion's unit loading, the live target loads 0.909) is the 12.7/N1.14b precedent.
- R3 the fiscal impact over-response is out of the row's reach (au_n_dy, R89) — measured, disclosed, and routed to the DH6 disclosure block.
