<!-- model-sha1: regenerate after the final battery (tree carries uncommitted P1/P2/P3/P5/P6) | written: 2026-08-09 -->

# P5 adjudication ledger — the single estimation pass

Seven single-equation estimation agents, evidence-only (no agent could touch the model).
Full reports and artefacts under `research/comparators/cross_model_comparison_2026-08-08/p5/<key>/`.
Doctrine applied: *adopt only if significant*, *never impose against a significant
estimate*, *impose theory targets / estimate speeds / calibrate only where unidentified
and disclose*.

## Adopted (1)

| parameter | 0.10 → **0.18** | evidence |
|---|---|---|
| **`alpha_c_wb`** — the P1 real wage-bill leg | ADOPTED 2026-08-09 | 0.1834, **t_NW = 2.27**; significant at 5% HAC in **every** predetermined window (range 0.145–0.188 over six); the imposed `(pi_w−pi_c)/100 + Δln n` form passes its own test (t = 0.17 against a free-weights alternative); the regressor is 71% orthogonal to the rest of the equation. The leg I calibrated at 0.10 in P1 is now **estimated**. Monetary-IRF sign guard re-run at adoption: `yhat_au` −0.4615 → **−0.4929%** @Q9, sign preserved, no flip; nominal block clean. |

That is the whole write-back list. Six of seven agents returned **no parameter change**
— which is the doctrine working, not a null result: three incumbent values were
*confirmed by direct estimation for the first time*.

## Confirmed incumbents (previously unverified)

- **`chi_m_cyc` = 0.50 — the owed §1.-21 rider is DISCHARGED.** Free re-estimation on
  the model's own gap object gives **χ̂ = +0.513 (se 0.617)**: 0.50 sits *at* the nested-F
  profile minimum (F = 0.00) and is not rejected in any of six profiles (max F = 2.36).
  The data adds an **upper** bound — χ ≥ 2.0 rejected (χ ≥ 1.5 pre-COVID), so the
  determinacy-ray note and the data now agree: **do not raise it**. Reclassified in the
  `.mod` from "PEER-B-imposed" to "PEER-B value, AU-confirmed".
- **`beta_u` = 0.644 — provenance corrected and corroborated.** The `.mod` called this a
  "NATIVE OLS value"; it is an **Okun-equivalence calibration** with no producing
  artefact. Direct single-equation estimation now lands 0.582–0.671 (ex-ELB) and
  0.536–0.730 (pre-COVID), u-gap leg t_NW −4.4 to −6.3 — a calibration endorsed by
  evidence. Comment corrected; artefact pointer recorded.
- **`alpha_i` = 0.3001** sits at the top of the estimated range (0.124–0.221); sub-Taylor
  confirmed independently. Nothing supports `STRONG_TAYLOR=1` (1.04 ≈ 5× the estimate).
- **`b0_c` = 0.2006 / `b2_c` = −0.71**: the AU estimates *are* the incumbents
  (0.2071 / −0.9073, H₀ never rejected). FR-BDF-update's 0.29 and −1.07 are **not AU
  numbers** — importing them was correctly refused; the update's replacement regressor
  tests to zero on AU data.
- **`rho_lh` = 0.7996** survives HAC (t ≈ +11 at every lag truncation) — P0's
  ESTIMATE-STANDS verdict holds under the stronger test.

## Tested NEGATIVE — record so they are not re-chased

- **Δu speed-limit in the wage PC** (labour F3): wrong-signed at 2 of 4 timings; the
  best correctly-signed variant is t_NW = −1.99 full / −1.73 pre-COVID, and it buys fit
  by hollowing out the PV-slack term (3.70 → 1.37). **Closes negative.**
- **PEER-A asymmetric speed limit**: the significant branch is wrong-signed; COVID artefact.
- **`gamma_w` constrained NKWPC re-try** (prices F2): −0.186 full / +0.139 pre-COVID,
  |t| ≤ 1.39. **`gamma_w = 0` stands** — the disclosed zero prices F2 explicitly allowed
  for. At FR-BDF's `pi_c(−1)` timing it is a near-miss (+0.263, t = 1.90) but below the
  bar in both samples, and would spend MCE nominal headroom that is already exhausted.
- **Δu speed-limit in the policy rule** (monetary F4): correct sign in all six clean
  fits and classically significant, but HAC significance **does not survive** once
  2020–22 enters in any form (dummied or deleted). Pre-COVID evidence is real; the leg
  becomes adoptable only if a future vintage restores full-sample HAC significance.
- **Mining hurdle-rate slow smoother** (investment F3): the comparators' claim is now
  properly *nested* and does not survive. `sigma_ibm = 0` stands.
- **`cn_gap` leg in `dln_x`** (trade F1 deferred): +0.099, t = +0.82 (HAC +1.03),
  F = 0.67 vs 3.84. Rejected, not close. All measured-`wdr` **short-run** export
  variants also rejected (replacing `yhat_us` makes fit *worse*).
- **PEER-B-style wage-consistent NAIRU** (labour F4): corr 0.996 with the production HP
  path, RMS 0.31 pp, *identical* 4.19% at the ragged edge; it does **not** whiten the
  wage residuals (makes AC(1) worse — the defect is MA(1)-shaped/high-frequency, which a
  random-walk NAIRU structurally cannot fix), and the incumbent **wins** the likelihood
  head-to-head (ΔAIC +17.4 against). Ruling requested: close F4 as *tested and rejected*,
  recording that **FR-BDF's flagged wage-PC/NAIRU inconsistency is empirically empty in
  Australian data** — a positive result about the incumbent.

## P3 world-demand series — independent evidence, mixed and useful

- **Export long run: the measured series strictly dominates** the incumbent US-GDP
  target (EG-ADF −2.39 vs −1.46; residual AR(1) 0.906 vs 0.936), and the artificial
  capacity trend the incumbent target needs (**+0.53 %/q**) collapses to a modest
  share loss (−0.34 %/q). Measuring demand *addressed to Australia* removes a ramp the
  model was inventing. Neither cointegrates at 5% — "less bad", not established.
- **Import short run: significant** (Δln wdr t_NW +2.44; with lag ΔR² = +0.138) and it
  does **not** absorb the cyclical-leakage term — distinct channels. ⚠ caveat: partner
  *import* growth co-moves with the global trade cycle, so significance is not proof of
  a structural channel.
- **Export short run: no** (t_NW +1.50).

## Non-parameter findings requiring the principal's attention

1. ⚠⚠ **`l2_data_layer_v2.mat` `u_hat` is two quarters out of step** with the current
   `supply_data` `urate` (best match at a 2-quarter shift, corr 0.944; corr(Δu_gap,
   Δurate) = 0.13 vs 0.976 aligned), and every `data/pac_blocks` wage estimator mixes
   the two in one regression. **Any level-slack estimate produced between 2026-07-28
   and a fix is suspect at first-difference frequency.** Panel-side; needs a register
   entry and a regeneration of `l2_data_layer_v2.mat`.
2. ⚠ **`lambda_i` = 0.9576 exceeds every specification and sample** (estimated
   0.675–0.880; half-life 16.0q vs 1.8–5.4q). Genuine, previously unmeasured
   discrepancy — but entangled with the belief/PV layer (78×–131× rate-PV resonance),
   so **not** a single-parameter writeback. Register as an open, scoped item requiring
   full `build_pv_var`/`regen_hpac` regeneration and three-regime gating.
3. ⚠ **`omega_lh` = 0.8829 rests on a wrong rate vintage** — the series used prints
   2.03% p.a. in 2018Q2 against a 1.50% cash-rate target. On corrected data neither the
   cash nor the 10y leg is identified (t_NW 1.26 / 1.14). Doctrine cannot adjudicate:
   there is no significant estimate in *either* direction. Recommended resolution —
   impose ω = 1 on institutional grounds (AU mortgages are variable-rate), estimate
   only `rho_lh`/`spread_lh` on the corrected vintage, and **disclose as calibration**.
   `rho_lh` would move 0.7996 → 0.8254 as a *vintage correction*; do the three together
   or not at all.
4. **`b1_c` clamp** (0.0100, justified in the `.mod` as "still negative"): that
   justification is COVID-driven — excluding 2020–21 gives +0.16 (t = 2.76) ≈ FR-BDF's
   0.17. Not adopt-grade here (pre-COVID-only is weak, +0.068), but a dedicated
   re-estimation is warranted; `b1_c` also drives `chi` in the PAC machinery.
5. **`pi_w` enters the wage estimators demeaned while `pi_c`/`pibar` enter levelled**
   — a one-line re-levelling fix that makes the no-intercept restriction innocuous.
6. ⚠ **`lambda_w` = 0.4979 (CLOSED) reproduces only in the defective data vintage**, and
   the residual diagnostics prefer ≈0.30 (LB(8) passes only below 0.3). Flagged, not
   proposed — a closed item plus a suspect vintage needs a ruling, not a drive-by.
