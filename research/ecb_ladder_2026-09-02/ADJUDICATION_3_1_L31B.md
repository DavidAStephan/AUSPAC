<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5ae77150 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# ADJUDICATION — ladder row 3.1 (`AU_PV_I`), battery L31B (model-side landing; L31A ABORTED on the stage's own C1 ordering — addendum A1; L31B's R-B3(a) probe ABORTED on `build_joint_mce.m`'s extension regex — addendum A2; L31C the 0-abort token of record) — analyst (Opus); orchestrator V4-checked
<!-- inputs: PREREG_3_1_AU_PV_I.md §2–§4 + A1/A2; DIGEST_3_1_L31B.md; monetary_irf_report.txt:85-100, 210-230; biphasic_legs.csv vs biphasic_legs_BEFORE_3_1.csv -->

## §5 OUTCOME
| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | endo 373 (aux 66) \| exo 122 \| param 736; `mod_sha1` changes | 373 (66) \| 122 \| 736; `6d584195df63 → 0d4e0a83efe9` | HIT (exact) |
| P2 | both laws compiled; `au_i10y_i` 0 times | `consumption_joint.mod:2104` + `:2173` (14 terms, 5 bridges visible); count 0 | HIT |
| P3 | PILOT ALL PASS; ranges/OLS unchanged; mints stamps-only | ALL PASS; C1–C7 + C13 PASS (`L31B_pilot.log:4117-4150`); `rangeOLS 1995Q1..2026Q1`; `au_rkb_i10y`, `au_rkb_ar_L1`, `au_s_rho` byte-identical; Check B/F PASS | HIT |
| P4 ⭐ | 10y +0.206 pp @Q2, band [+0.185, +0.215] | **+0.2058 @Q2**; INSIDE both class bands; production +0.2080 | HIT to 0.2 % of certified |
| P4a | `AU_I10Y_GAP(Q1) = 0` exactly; peak Q1 → Q2 | impact/peak 0.000; peak @Q2 | HIT |
| P4b | front-loading 1.000 → 0.000 in R0 and PF | 0.000 (R0) vs 0.000 (PF) | HIT |
| P5 | eps_i/RER shallower into [−0.05, −0.13], 1–2 q later; **fx_ok holds** | −0.126850 → −0.048329, still @Q8; **fx_ok FALSE in R0** | MISS (see below) |
| P6 | ≥ 100 of 145 legs move | 132 | HIT |
| P7 ⭐ | PF every host OWN within bands | OWN: `1.5840e-2`, `0.175`, `0.032` | HIT |
| P8 | Check H: `AU_PV_I` clean, no pin row; ZIMIC unchanged | H PASS; `AU_PV_I` absent from H1/H2; ZIMIC 4.708e-01 = pin | HIT |
| P9 | coverage 158; `pv_i` SUBST → PORT; +5 BR rows | 157; pins not yet written (post-battery work; moot on revert) | MISS (moot) |
| P10 | TOTALGAP 107 ± 4 / INSIDE 18 ± 3, all attributed | TOTALGAP 105, INSIDE 20; 8 moves attributed; one new UNPINNED DEFECT `eps_i/gdp_pct` (disclosed) | HIT |

## CLAUSES
**Clause 1 — TRIPPED.** `monetary_irf_report.txt:92` `WALL P15 fx_ok … : false` (L29B `: true`); `:218` TIER 1 STRUCTURAL false. §4 clause 1 lists `fx_ok` false in any regime verbatim; it is a WALL (`monetary_irf.m:345` `fx_ok = all(irf_s(1:12) <= 0) && twin_s_peak < 0`). s_gap path Q1/Q2/Q4/Q8/Q12 = +0.000000 / −0.017491 / −0.038445 / −0.048329 / −0.044032 %; the failure is **Q1 alone**: the printed +0.000000 means `0 < irf_s(1) < 5e-7` [stated by the wall's arithmetic]. Why: every `AU_PV_I` regressor is at (−1), so `AU_I10Y_GAP(Q1) = 0` exactly (P4a), and `− au_s_uip*AU_I10Y_GAP` (`financial.mod:437`) is the twin's ONLY impact FX channel; before the stage it delivered −1.00 × 0.1214 = −0.121 % at Q1. Whether the surviving Q1 residual is the `au_s_pi` price leg or numerical dust is [inferred, unresolved] — the joint stage must print `irf_s(1)` at `%.3e`. Widening the wall is the forbidden move.
**Clause 2 — NOT TRIPPED.** TOTALGAP 107 → 105, INSIDE 18 → 20, Z 43 → 42; the one new unpinned row attributed (`eps_i/gdp_pct` lost its `unported:ib_nm` host as IB's own response shrank).
**Clause 3 — TRIPPED on 3(b) as refined at §1.-299.** `eps_g/real_exchange_rate_pct` `t1b_sign_ok 1 → 0`, LOBE-ORDER → INVERTED, `twin_at_cert_peak −0.000651 → +0.005045` against cert −0.127553 @Q17 — AWAY at the certified quarter, a NEW inversion. Not row 0.7's class (`twin_lobe_ratio` NaN, `biphasic = 0`, single-lobe; sign_ok was 1 before). Not R8-exempt (the block holds only `eps_pibar_au/RER`, unchanged 0 → 0). The one reported SIGN FLIP, `eps_c/RER +0.012138 → −0.012208`, is TOWARD (sign_ok stays 1). Orchestrator sweep: 1 → 0 flips = 1 (this leg), 0 → 1 = 0.
**Clause 4 — NOT TRIPPED, one control degraded and disclosed:** C5 ran as a text-parse of `au_pac.mod:2825` against `r31_coef` — the same table that wrote the history — so it no longer catches a transcription error that reproduces +0.206 independently; the indirect corroboration is 0.206162049959 × 0.25 = +0.2062 pp vs measured +0.2058. The joint stage pre-registers Φ from a MATLAB recompute through `build_pv_var.m`. The RB3A abort is A2's instrument case, not clause 1.
**Clause 5 — NOT TRIPPED.** Check H PASS; `AU_PV_I` clean; ZIMIC unchanged.

## ATTRIBUTION (all eight moves, none unattributable)
`eps_s/govt_consumption_pct` and `eps_s/govt_investment_pct` → INSIDE (host fiscal: the five 10y readers now follow the lagged PV); `eps_i/business_investment_pct` −3.593 → −1.976 vs cert −2.157 (host `AU_RKB_GAP`: the monetary impulse into the user cost arrives a quarter later and smaller — **1.666× → 0.916× of certified**); `eps_i/gdp_pct` −0.572 → −0.411 and `eps_i/imports_pct` (the IB shrink propagating); `eps_c/RER` TOWARD and `eps_g/RER` AWAY (host `AU_S_GAP`: removing the impact term leaves the lagged UIP hump to set the argmax).

## VERDICT: **REVERT** (clauses 1 and 3(b)).

## THE FINDING
(1) The literal is correct and the model side is clean: the 10y ON the certificate (+0.2058 vs +0.2080, INSIDE both class bands, peak Q2), IB's monetary leg 1.666× → 0.916× of certified, TOTALGAP 105 / INSIDE 20, front-loading 1.000 → 0.000 in both regimes, PF every host OWN, Check H clean.
(2) **The twin's FX block has no contemporaneous rate channel once the 10y is production's lagged PV.** `− au_s_uip*AU_I10Y_GAP` is the sole impact driver of `AU_S_GAP`; with `AU_I10Y_GAP(Q1) = 0` the Q1 appreciation vanishes (clause 1) and the RER hump re-shapes enough to invert `eps_g/RER` at the certified quarter (clause 3). No coefficient fixes it. The mirror image of row 1.3's §1.-280(3).
(3) **Rows 3.1 and 3.2 land as ONE JOINT stage** (the row 2.1 precedent, §1.-285/-289), with the R8 block emptying at that joint stage by register entry.
(4) ⚠ Correction to the assumed fix: production's `pv_i_uip` (`au_pac.mod:2864`) has exactly one contemporaneous term, `−0.08*(i_us − ibar_us)` — foreign — so on a domestic `eps_i` production's own `s_gap(Q1)` is [inferred] ≈ 0 and its gate passes on a non-strict comparison against an analytic zero. **Row 3.2 restores the Q2-onward hump, not an impact appreciation.** The joint stage must pre-register `irf_s(1)` at `%.3e` before and after, and **whether the `fx_ok` Q1 leg is satisfied by an exact zero or needs a tolerance is a WALL question = the principal's: RULING R10 filed.** Second pre-registration, derivable now: `alpha_s_uip = 0.0185` multiplies a PERCENT rate object into production's FRACTION `s_gap`; the twin's `AU_S_GAP` is PERCENT — ported verbatim the UIP leg shrinks ~26×, with the visible ×100 bridge (1.85 percent-per-percent against `pv_i_uip`'s `b_i_gap` loading 0.432277 = 2.10× `pv_i`'s) it roughly doubles; that arithmetic is the joint stage's central prediction.
(5) Restore: `snapshot_pre_3_1/` five files + `git checkout dd_twin/model/build_joint_mce.m` (the A2 regex targets the new law); battery L31R; 145 legs bit-identical to BEFORE_3_1; `fx_ok : true` restored at `monetary_irf_report.txt:92`. The A2 lesson survives: a branch is dead only if no battery leg calls it — grep the probes, not the default.
(6) Pins: NONE move. Carried into the joint stage's prereg (not applied): `pv_i` SUBST → PORT, +5 BR rows, the `eps_c/RER` and `eps_s/govt_investment_pct` retirements, the `eps_i/gdp_pct` adjudication, TOTALGAP/INSIDE re-pins.

## SCORING P5 HONESTLY
Two predictions welded together. The first half hit (eps_i/RER shallower, direction right, 0.0017 outside the band's shallow edge; the phase sub-clause missed). The second — "`fx_ok` must hold" — was an ASSUMPTION inside a leg prediction. P4a predicted `AU_I10Y_GAP(Q1) = 0` exactly; `monetary_irf.m:345` asserts `all(irf_s(1:12) <= 0)`; `financial.mod:437` is the only impact driver — composing three lines available at spec time yields `irf_s(1) = 0 ± residual`: **the kill was derivable before the battery**, and the spec would then have pre-registered 3.1+3.2 as one joint stage. **Lesson for the driver: a prediction about a WALL must be derived from the same arithmetic as the predictions about the legs — never asserted beside them.**

## CORRECTION (evening, from STAGE_SPEC_3_1_3_2_JOINT.md): `au_s_uip`'s COMPILED value is 0.3400358480 (financial.m:701-706 overrides the declared 1.00 from the P64 object), so the pre-stage Q1 UIP leg was −0.3400 × 0.121351 = −0.04126 (measured s_gap(1) −0.041246), not −0.121. The finding stands; the magnitude is restated.
