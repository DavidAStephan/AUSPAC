<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: 6bd25ba4 | written: 2026-10-23 -->
# PREREG SP.T2 — Tier 0: re-attribute LD1 on today's record (RULING R319, register §1.-973)

Written 2026-10-23 before any run. DIAGNOSTIC: no model change. `tools/sp_t2_ld1_attrib.m` = §1.-639's `ld1_attrib_probe.m` verbatim, routed
through `auspac_simul_bw` (R180) and writing to `evidence/sp_t2/`. R0, T = 400, res_AU_PCOM_BAR +log(1.10) at Q1.

**Why:** SP.T1 (§1.-972) traced the D2′ excess to LD1, the permanent output gap after a permanent commodity rise; at §1.-639 it was +0.15 pp @Q400
(R0) and split mining-in-potential 0.457 / non-mining crowd-out 0.543; on SPM8L1 the LR report prints +0.339 @Q200 (R0). R319: re-measure the
split before any row is proposed.

**Bars (fixed now):** the probe's own closures and negative controls (demand, supply, potential/CES, Shapley, (D)) must hold as they are coded
(asserts); **K0** dev Y_GAP @Q200 reproduces the LR report's LD1 R0 cell +0.339 to 0.005 (same shock, log 1.10). The probe's K0 line still
prints §1.-636's +0.148 @Q400 — a HISTORICAL comparator, expected to miss. **Read-out:** the mining share of the gap at Q200 and Q400, and each
component's move since §1.-639. **Line (kept from §1.-639):** a mining share ≥ 0.5 names the C5/MI7 class as the larger half. No outcome predicted.

**Deviation, recorded before the second run (12:15):** the first run aborted at the probe's own K0, which ASSERTS §1.-636's +0.148 @Q400 (this
prereg wrongly said it only printed it); measured +0.3482 @Q400, u −0.0518. The assert is replaced by this prereg's K0 (@Q200 vs +0.339); the
§1.-636 values stay printed as history. Nothing else changes.

## Result (2026-10-23; register §1.-973) — evidence/sp_t2/sp_t2_ld1_attrib_report.txt
K0 PASS (+0.3388 @Q200 vs +0.339); every closure and negative control holds (demand 2.7e-12, supply 2.7e-12, CES 2.6e-14, Shapley 2.2e-14,
(D) 5.7e-9; controls fire). **@Q400 dev Y_GAP +0.348 = mining +0.053 (Q_M +0.521 − KB_M leg +0.469; mining at capacity, AU_QM_GAP ≡ 0) +
non-mining +0.295** (non-mining VA +0.232: Q_NM +0.121, Q_NMK +0.062, TLS +0.040, Q_DW +0.008; against non-mining potential −0.064: KB_NM −0.055,
KH −0.009, ELS 0). **Mining share 0.152** (0.457 at §1.-639) → by the line, NOT the C5/MI7 class: the N4.1 class (non-mining demand above
non-mining potential), and it is the part that grew (+0.080 → +0.295). Demand side @Q400: X_RES +0.80, IB_M +0.31, **HH_COR +0.157 (was −0.061)**,
G +0.088, M −0.38, X_NR −0.20. Consumption now carries the terms-of-trade income gain (SP.H5/H5R, the A$ conversion; the au_c_tg term), so a
permanent demand rise meets an unchanged non-mining potential and a policy rule with no neutral-rate term.
