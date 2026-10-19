<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# PREREG SP.H5 — the commodity price's history is the REAL US$ price; the A$ income objects read it at the real exchange rate (R279; audit H5)

Written 2026-10-19 before any run; the apply is written after SP.H2a-R lands (both edit financial.mod). Scope: `research/model_build/commodity_numeraire_2026-10-10/SCOPE.md`
Addenda 1–2 (concept REAL; the mining expectation stays on US$ states by construction, mining.m:573).

## Data (done)
`data/build_real_commodity_q.py` → `data/real_commodity_prices_q.csv`: US CPI = quarterly mean of FRED CPIAUCSL (2025Q4 from November–December: BLS published no
October 2025 index — disclosed); pcom_usd_real = log(GRCPAIUSD / US CPI). Control C-U: one short quarter (2025Q4), no gaps.

## Tier 0 (`tools/sp_h5_t0.py`, `evidence/sp_h5/sp_h5_t0.txt`; and the launch arithmetic)
1993Q1–2026Q2: nominal A$ index (today) trend +148.6 log-points, launch − mean +0.667; real US$ +80.1, launch − mean +0.180; real A$ (A$ index / AU CPI) +62.7,
+0.199; the cross-rate wedge (real A$ − real US$ − AU_S_GAP/100) +26.6, sd detrended 0.080, AR1 0.994. corr(Δ real US$, Δ real A$) 0.749 → 0.944 with ΔS_GAP/100.
**Launch arithmetic (record coefficients):** the FEER anchor S_BAR = −au_theta_rer_com·100·(PCOM_BAR − norm) = −0.214·66.7 = **−14.3 %** on today's history
vs −0.214·18.0 = **−3.9 %** on the real US$; the GNI gap's commodity leg au_w_x_res·au_w_x·100·(PCOM − norm) ≈ **+8.6 pp vs +2.6 pp** (real A$); outward
income's au_phi_fo·au_wqn_m·100·(PCOM − norm) ≈ **+5.5 vs +1.6 pp**. Today's launch anchors carry the nominal index's inflation drift; this row removes it.

## The change (to be written as `apply_SP_H5.py`)
1. build_dbase: AU_PCOM_L = pcom_usd_real (history; BAR = level, DPCOM = its change, as now); au_pcom_norm re-derives as its mean (financial.m, fiscal.m).
2. A new exogenous AU_XUSD_W (cross-rate wedge, held at launch) and an identity AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W (the visible /100: AU_S_GAP is
   percent), whose history equals log(GRCPAIAD / AU CPI); a norm au_pcom_aud_norm = its mean.
3. A$ objects read AU_PCOM_AUD_L (and its norm): mining cash flow AU_CF_IBM_GAP (the live target) and the short-run leg au_ib_m_pcom_sr·Δ; AU_INC_OUT_GAP;
   AU_GNI_GAP; the fiscal launch constants that read the commodity level. US$ (world, real) stays: the AU_DPCOM law, oil/fuel, AU_PCM_F_L, the RER's
   terms-of-trade leg, S_BAR's FEER term, AU_NFA_BAR (an equilibrium object at the FEER), AU_QM_GAP, AU_TB_GAP (a ratio), the mining PAC expectation.
4. Every coefficient stays ported (they were estimated in production on the A$ index — disclosed); constants re-derive.

## Bars (to be fixed with the apply; the outline now)
Pilot ALL PASS incl. WALL 1; C1 only AU_XUSD_W (exogenous), AU_PCOM_AUD_L (endogenous), au_pcom_aud_norm (parameter) added; P1: AU_PCOM_L = pcom_usd_real and
AU_PCOM_AUD_L = log(GRCPAIAD/AU_PQ) on history (1e-10); launch values of S_BAR, AU_GNI_GAP, AU_INC_OUT_GAP reported against the arithmetic above; PF leg (W3e),
mini (with eps_tot_perm, eps_s, eps_pcom arms), landing battery. A KILL → the principal with a rework proposal (R272).

## Addendum A (2026-10-19, before any run) — the apply and the bars, fixed now
**Correction to the draft above:** R279 (§1.-916) names the NFA anchor among the A$ objects; the draft kept it in US$. It is A$ here, at the EQUILIBRIUM real
exchange rate (AU_NFA_BAR is an equilibrium object): AU_PCOM_AUD_BAR = AU_PCOM_BAR + AU_S_BAR/100 + AU_XUSD_W. The fiscal resource-revenue launch constants
(fiscal.m, set so the revenue law matches production's at launch on the commodity level) are an A$ income object too and read AU_PCOM_AUD_L with the A$
norm. `apply_SP_H5.py` (dry run: every anchor once): build_dbase (real US$ history; the A$ index over the AU CPI; the wedge; an identity assert 1e-12),
identities (AU_PCOM_AUD_L, AU_PCOM_AUD_BAR endogenous; AU_XUSD_W exogenous, no comment), mining.mod/.m (cash flow and the short-run leg on AU_PCOM_AUD_L; the
expectation unchanged), financial.mod/.m (au_pcom_aud_norm; NFA anchor, outward income, GNI on the A$ objects), fiscal.m (the launch constants).
**Bars:** pilot ALL PASS incl. WALL 1; **C1:** var +{AU_PCOM_AUD_L, AU_PCOM_AUD_BAR}, varexo +{AU_XUSD_W}, parameters +{au_pcom_aud_norm}, nothing removed;
**P1:** AU_PCOM_L = the CSV's pcom_usd_real (1e-10); AU_PCOM_AUD_L − AU_PCOM_L − AU_S_GAP/100 − AU_XUSD_W = 0 and AU_PCOM_AUD_BAR − AU_PCOM_BAR − AU_S_BAR/100 −
AU_XUSD_W = 0 on history (1e-10); the launch values of AU_S_BAR, AU_GNI_GAP and AU_NFA_BAR reported against the record (no bar; Tier 0's arithmetic beside);
Check RC; PF leg (W3e and every wall); mini with eps_tot_perm and eps_s; landing battery SPH5L1. A KILL → the principal (R272 rework, not the nominal index).

## Addendum B (2026-10-19, after the clone) — STOP at W3e: the K5 known-root control fails and the witness fails (the CN1 situation, R207)
Clone (`evidence/sp_h5/clone_h5/`): pilot ALL PASS, C1 (exactly the H5 set), P1 PASS (history = the real US$ series; both A$ identities ≤ 1e-16); launch
values record → clone: AU_S_BAR −14.18 → −3.83 (the Tier 0 arithmetic said −3.9), AU_GNI_GAP +7.24 → +1.24, AU_NFA_BAR −115.5 → −66.0; Check RC PASS, YUP
−0.035 → −0.068. **PF leg: W3E-R VOID** — (i) the **K5 known-root control FAILS**: AU_IB_M's root 0.869 vs the expected 0.900 (= 1 − au_lambda_pcom); K5's
premise is that the mining target is driven by the commodity process alone, and with cash flow in A$ the target carries the real exchange-rate gap (the
mining host is no longer DUST under the permanent shock); (ii) the **witness 0.036** (bar 1e-2; host not printed in this clone). Every host's own ρ passes.
This is CN1's wall: ruling **R207** (§1.-795) kept CN1 parked and declined to re-judge either W3e control (K5's premise, the witness bar). By this prereg:
no landing; to the principal.
