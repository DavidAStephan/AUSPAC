# AUSPAC vs ECB-MC (wp3119) — Deep Identity/Aggregate Comparison (2026-06-14)

Source: 15-agent workflow `auspac-vs-ecbmc-deep-audit` (run `wlxm64j0t`). ECB-MC equations extracted in
`.scratch_refs/ecb_mc_equations.txt` (wp3119 App E, German DE block) + `ecb_mc_variables.txt`; full paper
`references/ecb-mc.pdf`. Every line ref + weight figure re-verified against the live `au_pac.mod` on `main`.
Memory summary: `project_ecbmc_deep_audit_2026_06_14`.

## Organizing fact
ECB-MC builds GDP **bottom-up**: real GDP `DE_YER` = Divisia weighted-log-growth of expenditure components
(C, Gcon, Ibu, Ih, Igo, X, M, inventories) **+ a statistical-discrepancy residual `res_DE_YER`** (CLOSURE block);
inventories `DE_IVN` = the nominal-identity residual; the output gap `DE_G_YER = 100·(log YER − log T_YER) + res`
is an **identity**; potential `DE_T_YER` = **Cobb-Douglas** (`de_alpha`·log K + (1−de_alpha)·(TFP+LFP+WAP+(1−LUN))).
**AUSPAC INVERTS this**: GDP `ln_Q = ln_QN(potential) + yhat_au(gap)`, gap = weighted SECTOR-gap sum. The 2026-06
F2 flip moved the market term to a demand−potential residual (aligned-ish); the inversion forces a chain of
un-enforced "report-only" identities + a few cross-class couplings.

## Executive summary — the genuine shortcuts/hacks
- **A. `kappa_w` wage-Phillips muted ~100× (HACK, HIGH) — FIXED `fc3bddd`.** Fit per-pp u-rate gap (u_hat coef
  −0.3387, **t=−2.96 SIGNIFICANT**) but applied to fraction-class `pv_u_gap` ⇒ ~100× muted = imposing flatness
  against a significant estimate. FIX: kappa_w 0.3432→34.32 (×100). CPI monetary `pi_au −0.001→−0.010 %/q`.
- **B. Belief VAR persistence ≠ realized (`lambda_q=0.6959` vs `rho_ynm=0.30`) (HACK, HIGH) — comment FIXED `5ea9de7`.**
  The `:959` `realized==belief` comment was provably false; corrected. Deeper decision (making them consistent →
  −1.405%) already ratified against (the muted realized law is the production state). Belief regen tested immaterial.
- **C. Wealth/NFA→consumption channel — HOUSING leg WIRED LIVE 2026-06-14 (Phase B0/B1/B2, `efd32ee`).**
  ECB-MC: wealth (incl. actual NFA stock via property income) anchors consumption. AUSPAC NOW has a LIVE
  wealth→consumption channel: the HOUSING leg (house prices → `wealth_gap` → `diff(ln_c_level)` via
  `alpha_c_w=0.03`, the DE_HWN→DE_HH_TWR→DE_HH_OCOR analogue), built from the bounded-stationary `ph_gap`
  so no I(2)/n_exp break. Calibrated to the RBA MPC-out-of-housing-wealth anchor (the level-spec OLS gives
  +0.047, t=0.69 — correct sign + RBA-range, superseding the prior wrong-signed first-difference rejection).
  Signature: house-price boom → consumption +0.077% → output +0.049% (expansionary); 100bp tightening drags
  consumption deeper (monetary trough −0.3267%→−0.3366%@Q10), both reverting (LR-neutral). BOTH gates PASS.
  Still report-only (`kappa_nfa=0`): the EXTERNAL leg (`nfa_gdp`, `gni_gap`, `tb_gap`) — `nfa_gdp` permanently
  shifts under a monetary shock (bounded I(1)) so loading it would threaten gap-reversion + it is the M7
  reporting-artifact; the faithful SFC NFA→property-income loop (Strategy b) stays data-gated (ABS 5232/5352,
  Phase B3). **→ `WEALTH_CONSUMPTION_SCOPING.md` (executed through B2).**
- **D. Inventories orphaned by the flip (MEDIUM) — FIXED `c6bdf6c`.** `yhat_au += iv_gap`; `eps_iv` moves GDP +0.46%.
- **E. Govt 3-weight discontinuity (MEDIUM) — DISCLOSED `1d0090a`.** (1−w_nm_g)·w_g=0.0273 / m_g·w_g=0.0729 /
  w_g=0.24; ~2.67× apart, latent fiscal-multiplier jump. **F. Capital-share wedge (MEDIUM) — DISCLOSED `1d0090a`.**
  alpha_k=0.45 gross vs 0.272 CES vs 0.232 net (levels_ss.m WARNs).

## Full findings table (confirmed; classification / severity / line refs)
**GDP-CLOSURE:** G1 GDP=potential+gap inversion (justified, info, :2445/:2035/:3109); G2 TWO parallel demand
aggregates — PACs read single-weight `yhat_nm`, the GDP gap reads double-weight `yhat_nm_resid` (**shortcut, med**,
b2_pQ/b3_ib/b5_n + yhat_nm:2081); G3 w_i·m_i vs single Divisia, Σ=0.6042≈w_qn_nm (justified, low); G4 `sd_gap`
un-closed + measures wrong wedge (shortcut, low — DISCLOSED); G5 ln_QN==ln_QN_recon by construction (justified,
low); G6 potential carries −(yhat_au−yhat_au(-1)) self-feedback (justified, med); G7 govt 3 weights (justified,
med — DISCLOSED); G8 inventories orphaned (shortcut, med — **FIXED**).
**GAP-POTENTIAL:** P1 gap=sector-sum not 100·(GDP−pot) (justified, med); P3 kappa_mqc=5.5 commodity absorption
(hack, med — accepted/disclosed); P4 theta_dem=0.05 demand-EC (justified, med); P5 kappa_xq=0.1125 export-capacity
(justified, low); P8 capital-share inconsistency (**shortcut, med — DISCLOSED**).
**PRICE-DEFLATORS:** D1 no nominal-GDP-deflator identity (justified, med — deviation-form can't); D2 VA-price
weights sum 0.9965 (shortcut, low); D3 piQ_dom ex-mining 1/(1−w_pq_m) (justified, low); D4 dead pathology params
beta_pm=−8.59/alpha_pm/rho_pm/beta_pm_ne (hack, low — **DELETED `1d0090a`**); D6 gamma_oil=0 (justified, info).
**TRADE-NFA:** T1 NFA accumulator report-only — channel severed (**shortcut, HIGH — see scoping**); T2 tb_gap from
stationary residuals not XTN−MTN (justified, med — BK); T3 tb_gap pcom_gap cross-class (hack, med — report-only,
zero IRF); T4 endogenous UIP s_gap, no ECB analog (justified, info); T5 no country-risk-premium loop (justified,
low); T6 resource/non-resource export split (justified, low).
**INCOME-WEALTH-INV:** W1 household wealth report-only = consumption anchor in ECB-MC (**shortcut, HIGH — scoping**);
W3 inventories AR(1) vs ECB stock-ECM+residual (justified, low); W4 GNI/foreign-ownership report-only (shortcut,
med); W5 govt routing (1−w_nm_g) vs m_g (justified, med); W6 yhat_dom weights sum 0.787 (justified, med); W7
property-income satellite not SFC (shortcut, low).
**LABOUR-WAGE:** L1 kappa_w cross-class (**hack, HIGH — FIXED `fc3bddd`**); L2 u_gap=−ln_n_level proxy not
100·(1−LNN/LFN) (justified, med); L3 acyclical public emp (justified, low); L7 wage PV jumper vs ECB backward
(justified, med); L8 omega_n orphan (shortcut, info — **DELETED**).
**WIRINGS-UNITS-BELIEFS:** B1 belief VAR not self-consistent + false comment (hack, HIGH — **comment FIXED**); B2
yhat_E/sd_gap = ECB GDP identity + stat-discrepancy, unenforced (shortcut, high — DISCLOSED); B4 external/resource
identities feed nothing live (shortcut, med — scoping); B7 coupling-rescale complete, no implicit cross-class in a
live identity (aligned, info); B8 belief lambda_i=0.1 vs live 0.9576 (shortcut, med — by design).

## Already aligned / justified (do NOT worry)
Coupling-rescale complete (no remaining implicit cross-class in a live identity bar the now-fixed kappa_w + the
report-only tb_gap-pcom). F2 closed the gap-construction hack (market gap is a demand−potential residual). The
deviation-form architecture genuinely **cannot** enforce nominal accounting identities, so the absent Divisia/NFA/
inventory-residual closures are justified, not omissions. Endogenous UIP, resource-export split, acyclical public
employment, ex-mining CPI, gamma_oil=0 are correct AU divergences. The 4-way potential partition is a
self-consistency cross-check (ln_QN==ln_QN_recon).

## Action status (5 commits, all gate-verified)
`5ea9de7` comment traps · `c6bdf6c` inventories re-add · `1d0090a` dead-param sweep + govt-weight/sd_gap/
capital-share/wealth disclosure notes · `4554403`→`fc3bddd` kappa_w (rejected-then-corrected to data-driven).
**Current headline:** monetary yhat_au −0.327%, CPI pi_au −0.010 %/q, commodity +0.75%, eps_iv +0.46%, gap
stationary, both gates PASS, max|eig|=1.0.

## THE ONE OPEN STRUCTURAL ITEM — HOUSING leg now CLOSED (2026-06-14)
The **wealth/NFA→consumption channel** (A/C above; findings T1, W1, W4, W7, B4) — the single biggest
behavioural divergence from ECB-MC — is now PARTLY CLOSED: the **HOUSING-wealth leg is LIVE** (Phase B0/B1/B2,
`efd32ee`; house prices → `wealth_gap` → consumption at `alpha_c_w=0.03`, RBA-anchored, both gates PASS,
expansionary house-price boom + LR-neutral). What REMAINS open is the faithful **stock-flow NFA→property-income**
leg (Strategy b): data-blocked (ABS 5232/5352) + the ECB-BASE rebuild P4/P6 re-architecture, because the bounded
`nfa_gdp` permanently shifts under shocks (threatens gap-reversion) — Phase B3. So AUSPAC reproduces the ECB-MC
wealth-anchor *qualitatively* (the dominant AU housing channel); the external-stock leg is the residual divergence.
Scoping + execution log: **`WEALTH_CONSUMPTION_SCOPING.md`** (executed through Phase B2).
