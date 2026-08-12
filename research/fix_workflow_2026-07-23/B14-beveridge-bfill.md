# B14 — Beveridge buffer-stock activation (b_fill_n × kappa_theta)

**Status:** partial-by-data — sensitivity grid complete and verified; the filling-friction
identification remains blocked on data that does not exist in-repo. Finalised 2026-07-24
from the fleet's on-disk grid (`bev_bfill_sensitivity_results.txt`, generated 23-Jul 18:15)
after the original agent's repair round was killed by session limits.

## 1. Why this matters

The PEER-A buffer-stock Beveridge block ships fully built, falsification-tested, and inert
(`kappa_theta = 0`, `b_fill_n = 0` — au_pac.mod ~:1197/:1217). Activation is a first-order
transmission property: the grid below shows `b_fill_n = 0.10` **cuts the monetary
unemployment response by 57%** while barely touching the output trough.

## 2. Sensitivity grid [stated — REGIME=0, +100bp eps_i, pre-promotion vintage]

| b_fill_n | kappa_theta | max\|eig\| | u_meas peak (pp) | yhat peak (%) | n_level peak (%) | pi_w peak (%/q) |
|---|---|---|---|---|---|---|
| 0.00 | 0.00 | 1.000000 | 0.0885 | −0.3388 | −0.1211 | −0.1063 |
| 0.00 | 0.05 | 1.000000 | 0.0885 | −0.3388 | −0.1211 | −0.1069 |
| 0.05 | 0.00 | 1.000000 | 0.0566 | −0.3419 | −0.0764 | −0.1063 |
| 0.05 | 0.05 | 1.000000 | 0.0566 | −0.3419 | −0.0764 | −0.1069 |
| 0.10 | 0.00 | 1.000000 | 0.0379 | −0.3441 | −0.0515 | −0.1063 |
| 0.10 | 0.05 | 1.000000 | 0.0379 | −0.3441 | −0.0515 | −0.1068 |

Readings: (i) stability is never at issue (max|eig| = 1.000000 throughout); (ii) the
friction smooths employment/unemployment, not output — yhat deepens only 0.005pp at
b_fill_n=0.10 while the u response drops 0.0885 → 0.0379pp; (iii) `kappa_theta` is inert
on these margins (wage response +0.0006 at most) — `b_fill_n` is the only knob that
matters. [Note: grid predates the 2026-07-24 promotions; the zero-knob row matches the
pre-promotion pin −0.3388, so post-promotion levels shift slightly but the RELATIVE
activation effects are structural.]

## 3. Why it stays OFF — the identification gap [stated]

The reduced-form filling regression conflates friction with cycle (the −1.51, t=−3.3
value is explicitly marked not-to-be-used in the RDP §7.5), and `xi_match = 0.50` is a
Petrongolo–Pissarides prior, not an AU estimate. No gross-hires or matching-flow series
exists in-repo (searched during the fleet run and re-confirmed at finalisation: nothing
under data/ matches labour-account/hires/mobility/JSA/IVI patterns).

## 4. Exact data that would identify b_fill_n [assumed-absent locally]

1. **ABS Labour Account Australia (cat. 6150.0.55.003), quarterly — "Jobs" table:
   filled jobs + job vacancies by industry.** Gross flows into filled jobs give the
   hires rate; with vacancies (ABS 6354 already used for the Beveridge slope) this
   identifies the matching function and hence the filling friction directly instead of
   the cycle-conflated reduced form.
2. Secondary/instrument: **ABS Job Mobility (annual, February)** for the hires-separations
   split, and the **JSA/IVI Internet Vacancy Index** (monthly, Jobs and Skills Australia)
   as a vacancy-flow instrument that is not ABS-stock-based.
3. With (1), estimate hires_t = m(u_t, v_t) in logs, back out the filling-rate elasticity,
   and map to `b_fill_n` via the buffer-stock law (vacancies = kappa_buf*(n_hat −
   ln_n_level)); a cycle control (yhat_au) then tests whether the friction survives —
   the test the reduced form could not run.

## 5. Recommendation

Keep `b_fill_n = 0` (default OFF) until the Labour Account estimation is run — consistent
with the block's recursive-at-zero design guarantee (core bit-identical). When the data
is downloaded, the estimation slots into the existing `estimate_*` harness and the grid
above already documents the policy consequence of any promoted value.
