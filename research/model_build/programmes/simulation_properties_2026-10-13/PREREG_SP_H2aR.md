<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# PREREG SP.H2a-R — business investment and imports on ABS data, with their relative prices net of deterministic trends (R272 "trends"; R281's rework)

Written 2026-10-19 before any run. Record SPH2AL1 (e81be5c0, joint 664db2d23baf). Antecedents: PREREG_SP_H2a.md Addenda B–E (§1.-917, §1.-918).

## Why
On data, business investment (IB) and imports (M) fail W3e (witness 0.044 and 0.0175 alone; 0.107 together). The attribution: the relative prices those
histories feed carry the data's secular drifts — the relative price of capital (user cost, AU_RP_K) and the relative import prices (import target,
AU_RPM_NE/E_GAP). The user-cost OLS bends its long-rate leg to absorb the trend (au_rkb_i10y 0.70 → 0.16), and the import target's re-fitted constant
centres a drifting series, leaving the launch far from it (terminal add-factor YUP −0.035 → −0.113). Under R272 the data stay; the specification is reworked.

## The change (`apply_SP_H2aR.py`)
The SP.H2a overlays for IB and M (`apply_SP_H2a.py --overlay-only --families IB,M`) plus three exogenous deterministic-trend terms, each the OLS linear trend
of its relative price on history, zero at the series' first finite quarter, held at the launch value forward: AU_RPK_TR (financial.m/.mod: AU_RP_K =
P_IB + P* − P_QNM − au_rpk_launch − AU_RPK_TR; percent) and AU_RPM_NE_TR, AU_RPM_E_TR (imports.m/.mod: the gaps net of them; fraction). Estimation then reads
relative-price cycles. **Forward, relative prices are constant (the model's assumption) — disclosed:** the data's equipment-price decline and import-price
decline are not projected.

## Bars (fixed now)
- **Pilot (clone):** gate ALL PASS incl. WALL 1. **C1:** only the three trend exogenous added. **P1:** AU_PI_IB, AU_PI_M_E, AU_PI_M = 100·Δlog of their data
  (1e-10); AU_RP_K + AU_RPK_TR = the raw re-centred relative price (1e-10) and AU_RP_K(i0) = 0; each trend's slope printed.
- **Measured, no bar:** the user-cost OLS (au_rkb_i10y, ar), the imports speeds/constant, au_pc_lvl0, YUP — record vs clone.
- **W3e (wall):** witness < 1e-2 with PF GATES, HY TIER 1, Check MF. **If W3e still fails:** no landing; report the witness per host to the principal.
- **Mini, then landing battery SPH2ARL1**, D0–D5 as the programme scores them. NO KILL → hand acts. A KILL → the principal.

## Addendum A (2026-10-19, after the clone) — the trends restore the estimates but W3e still fails; the residual channel is the import history's launch state
Clone (`evidence/sp_h2/clone_h2ar/`): pilot ALL PASS, C1 (the three trends), P1 PASS (histories = data; trends: relative price of capital −0.419 %/q, non-energy
imports −0.0053 /q, energy imports +0.0067 /q). Estimates (record → clone): au_rkb_i10y 0.70 → **0.61**, ar 0.229 → 0.227 (the user cost is restored); imports
speeds held (not significant on the cycle), au_imp_tar_const −0.34 → −0.32 (restored); **au_pc_lvl0 −2.26 → −1.50** (unchanged from H2a); YUP **−0.116**, MUP
−0.003 → **+0.046**. **W3e witness 0.088** (consumption host; IB_NM 0.010, both over the bar). Reading: the remaining channel is the import history's effect on
the consumption-price law (it reads AU_PI_M), its launch-level constant and the consumption-price wedge AU_PADJ_C, i.e. the launch state, which the detrending
does not touch. **By this prereg's rule: no landing; to the principal.** Business investment ALONE failed only through the user cost (Addendum E of SP.H2a),
which the trend now fixes — IB-with-trend alone is untested.

## Addendum B (2026-10-19) — R282 (principal: "Test IB-with-trend alone")
`apply_SP_H2aR.py --ib-only`: the business-investment overlay and AU_RPK_TR only; imports stay on their law. Clone `H2AR_FLAGS=--ib-only H2AR_TAG=_ib
tools/sp_h2ar_clone.sh` (C1: only AU_RPK_TR; P1 without the import rows). Same bars. If it passes W3e and the mini: the live chain and landing battery SPH2ARL1;
imports are parked with the Addendum A attribution (the consumption-price launch channel). If it fails: to the principal.

## Addendum C (2026-10-19) — R282's result: IB-with-trend alone FAILS W3e (0.048)
Clone `evidence/sp_h2/clone_h2ar_ib/`: pilot ALL PASS, C1 (AU_RPK_TR only), P1 PASS (trend −0.419 %/q), user cost au_rkb_i10y 0.607 / ar 0.227 (near the record's
0.696 / 0.229), YUP −0.033 (normal), MUP +0.005; **W3e witness 0.048** — the consumption host (E(L2) 9.7e-7 → 1.02e-6); AU_IB_NM 0.0096. Across every failing
variant the consumption host's absolute horizon move is ≈ 5–7e-8 while its late-window envelope E(L2) ranges 6e-7 … 3.6e-6, so the witness ratio swings
0.013 … 0.12 with the size of the denominator; the record sits at 9.2e-3 (92 % of the bar). [inferred from the per-host prints; the record's own per-host
values are not printed] **By Addendum B's rule: to the principal.**
