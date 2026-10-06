# DECISION RULE — §6.2: the monetary 100bp IRF, twin-PF vs certified ll-R1/R2

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Pre-registered BEFORE the run and not edited after.** Stage 1(a) of
`research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`; brief
`research/sessions_archive/NEXT_SESSION_dd_twin_pf_parity.md`; doctrine
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` §6 item 2. Executed by the new
`dd_twin/parity/pf_monetary_irf.m` (CWD = `dd_twin/model/`, judged by its report token).

## The object

Twin-PF (the m=1 MCE variant certified `PF PHASE-2 PROBE: PASS` at §1.-85) under the pin
convention's 100bp `eps_i` analogue (+0.25 %/q on `res_AU_I_GAP` at Q1), solved at
T = 200 with the §1.-85 configuration (derived wall, auxinit, PESTAR derived once at
2T = 400 and held fixed in shocked and unshocked runs), IRF = shocked − unshocked,
peaks over Q1–60, against the CERTIFIED ll forward regimes:

* **R1 (full-MCE) is the walled comparison** — the twin's transform is production's own
  REGIME==1 m=1 recursion (bit-identical form, `au_pac.mod:2125` + siblings), so R1 is
  the form-faithful analogue. Anchoring is the §1.-66 G1 chain: ll R1 stoch ≈ ll PF at
  1.55e-3 relative @100bp, so no stochastic MCE solve is needed on either side.
* **R2 (HYBRID) is reported as context, never walled** — the twin has no hybrid regime.

## Certified sources (both READ at run time, never typed)

1. `dynare/pins/CURRENT_IRF_PINS.txt` — the per-regime components table (ln_C, ln_IB,
   ln_IH, i_10y annualised) and per-regime sections (u_gap, s_gap, yhat_au/ln_Q troughs).
2. `research/comparators/standard_shocks_2026-08-19/csv/eps_i.csv` — full 200q certified paths for
   regimes 0/1/2 (peak QUARTERS and the CPI-inflation and GDP legs).
3. Cross-check between the two on every shared R1 peak, wall 5e-4 (the monetary_irf.m
   construction) — if the two certified artefacts disagree, that is a finding, not a
   choice of source.

## Legs and walls (walls are §6 provisional; ratified only at cutover; REPORT-FIRST —
misses are DISCLOSED and adjudicated per-block, never tuned toward)

Eight legs, mirroring parity 1 so the R0 and PF exhibits are readable side by side:

| leg | twin object | certified R1 object | walls |
|---|---|---|---|
| 1 consumption | 100·dlog AU_HH_COR | ln_C (csv consumption_pct) | sign; 5e-2 rel peak |
| 2 business inv | 100·dlog(AU_IB_M+AU_IB_NM) | ln_IB (csv business_investment_pct) | sign; 5e-2 rel peak |
| 3 dwelling inv | 100·dlog AU_IH | ln_IH (csv dwelling_investment_pct) | sign; 5e-2 rel peak |
| 4 prices | Δ of 100·dlog AU_PQ (%/q) | pi_au (csv cpi_inflation_qtr_pp) | sign; 5e-2 rel peak |
| 5 unemployment | AU_U_GAP (pp) | u_gap (csv unemployment_gap_pp) | sign; 5e-2 rel peak |
| 6 term structure | AU_I10Y_GAP ×4 (visible bridge) | i_10y annualised (pin components) | sign (rises); 5e-2 rel peak |
| 7 exchange rate | AU_S_GAP | s_gap (pin per-regime; csv real_exchange_rate_pct context) | fx_ok (s_gap ≤ 0 over Q1–12, peak < 0); 5e-2 rel peak, with the nominal-TWI vs real-rate object mismatch disclosed |
| 8 GDP | 100·dlog AU_YER | gdp_pct (csv) | sign; 5e-2 rel peak; object note: certified is a GAP, twin is a level deviation from its own baseline — comparable as % deviations |

Peak-quarter is REPORTED per leg (twin vs certified), not walled — scoping §6 walls
sign+quarter only on the R0-vs-R0 comparison; the PF wall as written is "5e-2 relative
on peaks, adjudicated per-block".

Employment magnitude stays UNAVAILABLE (no certified ln_N under eps_i in either
artefact — the parity-1 registry gap, unchanged); sign-only via u_gap.

## Disclosures that must travel with every number

* R6 — a PF path certifies EXISTENCE only, never parity or uniqueness; no pin, battery
  item or conformance verdict may cite one where a stochastic object exists.
* The §1.-85 horizon disclosure: ~1.2e-04 relative horizon error on the reported window
  (LEG C 1.183e-04; ladder extrapolation 1.201e-04).
* T_valid: 2T = 400 sits inside the coarse T_valid = 520 (trend-OFF); the fine-partition
  Q59 caveat is disclosed, not adjudicated (§1.-84(5), the principal's wall redesign).
* The G1-chain anchor (1.55e-3) and the trend-OFF baseline (opts.trend default false —
  the flip is a stacked principal decision, not taken here).

## Correctness legs (not parity walls)

* Every PF solve: converged, relative residual < 1e-10 (LEG B's wall).
* NEGATIVE CONTROL (the visible-failure discipline): the shocked solve re-run with
  maxit = 3 must FAIL the relative-residual wall. Restated instance of the §1.-81
  control — instance #3 of this control class in the PF harness (phase-2, blip, here).
* PESTAR fixed point converged (< 1e-4 relative move).

## The pre-stated open question (the brief's)

The twin's forward/backward consumption ratio is 0.374 (§1.-85 reference ratio); ll's
R1/R0 ratio from the same pin table is 0.5267/0.7276 ≈ 0.724. Whether twin-PF lands
within 5e-2 of ll-R1 is the measurement; the arithmetic prior (0.374 × the backward
twin's 72.3%-of-certified) predicts a large miss on consumption. If it misses, the
per-block adjudication attributes to the named absent layer (the reduced 2-state belief
companion vs production's 23-state one; `yh_ratio_hat` alone is 54.6% of production's
consumption expectation and has no twin state — §1.-72, unchanged) and the result feeds
stages 2/5. A red exhibit is a stage-1 finding, not a blocker (roadmap exit criterion).

## Verdict rule

* Token `PF PARITY (§6.2 monetary, twin-PF vs ll-R1): ALL WALLS PASS` iff every walled
  leg passes AND all correctness legs pass AND the negative control fires.
* Token `... : WALLS MISS — MEASURED, ATTRIBUTED` if any parity wall misses but all
  correctness legs pass and the control fires. This is a VALID stage-1 exit.
* Token `... : VOID` if any correctness leg fails or the control does not fire — the
  measurement does not stand and nothing is adjudicated from it.
* If `PF PHASE-2 PROBE: PASS` is not the standing token at run time, STOP the session
  (regression; the §1.-85 flip is load-bearing).
