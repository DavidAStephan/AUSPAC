# PF Phase 2 + jumper validation + horizon exhibit (register §1.-67)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 9d02501f | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

**Status: IMPLEMENTED AND RUN, NOT COMMITTED.** The three follow-ons recommended after
§1.-66 (PFMODE build): (1) the m=1/PV recursion discounted-sum validation, (2) Phase-2
scenario adjudication and runs (E2 double shock, E3 forward guidance), (3) the bounded-MCE
horizon exhibit. **No model change anywhere — `au_pac.mod` untouched this session**, so the
§3 battery is not triggered; everything here is `dynare/pf/` scripts + exhibits. All PF
output is scenario/diagnostic exhibit, never gate evidence (R6).

## 1. Jumper validation: the m=1 recursions and pv_* objects ARE their discounted sums — now measured

`dynare/pf/pf_pv_validation.m` (asserting; report `pf/pf_pv_validation_report.txt` ends
`ALL JUMPER VALIDATIONS PASS`). Design: each of the 11 REGIME=1 jumpers is reconstructed
**independently of the build** — discount and forcing hand-read from the cited `.mod` lines —
and the recursion identity is closed against the PF-solved path. Machine-exact closure proves
the compiled equation is exactly that recursion with exactly those named parameter values; a
wrong discount, wrong forcing leg, or drifted parameter would show as a systematic gap. A
second leg computes the pure truncated discounted sum (terminal term discarded) to measure how
literally each jumper equals its *infinite* sum at T=400.

Results, both on the temporary 100bp `eps_i` path and the permanent `eps_tot_perm` path
[stated]:

- **Leg 1 identity: max gap ≤ 9.0e-16 across all 11 jumpers on both paths** — the six
  `pac_expectation_pac_*` are exactly `b0·Σ((1−b0)β_pac)^k Δtarget_{t+k}` (the FR-BDF m=1
  form under the imposed +1 restriction) and the five `pv_*` are exactly
  `(1−b)·Σ b^k forcing_{t+k}` with the §1.-47 cycle anchors in the forcing.
- **Leg 2 tails ≤ 1e-16 by Q250** — at T=400 the truncation term is numerically absent; the
  jumpers can be read as their infinite discounted sums without qualification.

This upgrades two closed items from argued-from-algebra to measured: the **hand-rolled m=1
MCE recursion** (kept for architectural reasons, ECB-MC machinery audit 2026-07-14) and the
**imposed +1 PV restriction**. Stated limit: the reconstruction copies the `.mod`'s economic
intent — it detects encoding drift, not a forcing that is wrong identically in both encodings.

## 2. E2 — the FR-BDF "double shock", stylised AUSPAC twin

Family design read first-hand this session (FR-BDF-update §6, pdftotext extraction): a
~16-quarter short-rate path plus a **simultaneous upward shift of the perceived terminal rate**
(SMA-implied, ~+1.25pp at peak in long-horizon forecasts), both reverting gradually. Their
headline: the terminal leg contributes **"close to one half of the peak responses of GDP and
HICP inflation"**, and in the backward (VBE) regime the terminal shock *mutes* transmission
because the expectations block reads the rate **in deviation from its terminal value** — the
identical mechanic AUSPAC carries natively (`i_gap = i_au − ibar` feeds the belief companion;
`pv_i` passes `ibar` through 1:1).

Adjudicated stylised twin (`pf_e2_double_shock_run.m` + the updated
`pf_scenarios/pf_scen_e2_double_shock.m`): SR = E1's 100bp `eps_i` at Q1; TR = `ibar` held at
+100bp for Q1–16 (`eps_ibar_1 = 1`, then `1−λ_ibar` = 0.015/q), natural decay after
(λ_ibar = 0.985, half-life ~46q). Grid: {SR, TR, both} × {R0 VBE-analogue, R2 hybrid, R1 MCE}
— the family's §6.4.1/6.4.2 structure. Results [stated], all comparator readings disclosed as
WARNINGS per the 2026-08-18 ruling:

- **The terminal-rate leg contributes ~half of the peak GDP response in every regime** —
  TR share 0.57 (R0), 0.44 (R2), 0.53 (R1) — FR-BDF's headline "close to one half" landed on.
  Inflation shares 0.40/0.26/0.56: FR-BDF flags an exception on the backward regime's
  value-added inflation; ours sits on the hybrid instead (R2 0.26) with R0 at 0.40 —
  same qualitative "prices except in one backward-ish regime" pattern, different member.
- **Both halves of FR-BDF's ranking story reproduce.** Standard SR shock: hybrid is the
  deepest real contraction (R2 −0.0256 vs R0 −0.0232, R1 −0.0216) — their §5.1/§6.4.2
  "hybrid typically generated the strongest real contraction". With the terminal-rate shock:
  hybrid becomes **comparable to or weaker than MCE, particularly for prices and business
  investment** (TR-alone π: R2 −0.108 vs R1 −0.487; E2 π: R2 −0.408 vs R1 −0.861; E2 ln_IB:
  R2 −0.299 ≈ R1 −0.298) — their exact §6.4.2 finding, mechanism included: the backward real
  side reads `i_gap = i_au − ibar`, so a terminal-rate shock is internalised by backward
  agents too, closing the informational wedge that powers hybrid amplification.
- **The term-structure mechanics split exactly as they describe**: forward-financial regimes
  price the revision on impact (i_10y TR-alone +0.68 @Q1 in R1 and R2) while the backward
  regime's long rate builds slowly to a later, larger peak (+1.17 @Q19 in R0).

## 3. E3 — forward guidance: NO PUZZLE, the family-shaped result

`pf_e3_forward_guidance_run.m` (report `pf/pf_e3_report.txt`): +100bp `eps_i` dated quarter
k ∈ {1,4,8,12,16}, announced at t=1, REGIME=1. [stated]:

- **Peak output response is non-increasing in announcement horizon** beyond a 6% hump at k=4:
  yhat_au peak −0.0216 (k=1) → −0.0229 (k=4) → −0.0128 (k=16). π_au the same shape (max ratio
  1.021). **No forward-guidance puzzle** — the NK amplification-in-k signature is absent.
- Impact (announcement-quarter) responses shrink monotonically in k (yhat_au −0.0017 → −0.0005).
- The term structure carries the announcement as it should: i_10y peak *rises* modestly with
  k (0.276 → 0.323) while real responses shrink — the rate path is priced, the real side
  discounts it through income/wealth channels rather than an Euler leg.

This is the wp736 §6.3 claim reproduced, for the family's own reason: **`alpha_c_r = 0`** (no
direct real-rate Euler leg in consumption — the load-bearing closed zero). Measured, not fixed,
per the standing instruction.

## 4. Horizon exhibit — what bounded-MCE solving costs on this persistence class

`pf_horizon_exhibit.m` (report `pf/pf_horizon_exhibit_report.txt`). The family solves MCE
horizon-bounded by construction (WP2965 "perfect foresight solvers or extended path"; wp736
PF); AUSPAC's stochastic R1 is horizon-free. Measured cost of boundedness on E1, vs T=600
[stated]:

| T | max abs diff Q1-40 | Q1-80 | jumpers-only Q1-40 |
|---|---|---|---|
| 100 | 4.2e-01 | 9.3e-01 | 5.8e-03 |
| 200 | 2.6e-02 | 6.6e-02 | 2.6e-04 |
| 300 | 1.5e-03 | 3.9e-03 | 1.3e-05 |
| 400 | 7.9e-05 | 2.1e-04 | 6.6e-07 |

Every worst-case is `ln_rw_level` (the slowest level anchor, `lambda_rw_lvl` = 0.055 class);
the gap shrinks ~18× per +100 quarters of horizon; the 11 stationary jumpers are 2–3 orders
tighter throughout. Reading: a family-style bounded solve at T=100 would visibly contaminate
even a 40-quarter exhibit window *on this model*; at the D4 default T=400 the contamination is
below exhibit resolution. RDP inclusion remains a later decision (per the §1.-65 scope).

## Files

- `dynare/pf/pf_pv_validation.m` + `pf/pf_pv_validation_report.txt`
- `dynare/pf/pf_e2_double_shock_run.m`, updated `pf_scenarios/pf_scen_e2_double_shock.m`
  (adjudicated sizing; the λ_ibar literal there is documentation — the run script reads the
  compiled value), `pf/pf_e2_report.txt`, `pf/runs/e2_regime{0,1,2}.mat`
- `dynare/pf/pf_e3_forward_guidance_run.m` + `pf/pf_e3_report.txt`
- `dynare/pf/pf_horizon_exhibit.m` + `pf/pf_horizon_exhibit_report.txt`

Considered and NOT pursued (rulings unchanged): genuine-`dd` trending beliefs under PF (D6 —
would require a model-block fork and PF can certify nothing about it, R6); Dynare native
`pac_model`/`var_expectation_model` (closed architectural ruling; §1 above now validates the
hand-rolled recursion numerically). Phase 3 (staggered E4 + G5) still rolls forward.
