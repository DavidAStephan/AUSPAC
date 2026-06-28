# External trade: exports, imports, NFA

*Provenance spec for the ground-up paper rewrite. Source of truth: `dynare/au_pac.mod`
(verified live, commit on `main` at 2026-06-28). Every number is cited file:line; nothing
is taken from memory. Old-paper section being replaced: §4.8 (and parts of §4.9, §6.6,
appendix E1.6/E1.11).*

## Purpose and role in the model

This block carries the open-economy real flows: export volume, import volume (split into
energy / non-energy sub-components), and the net-foreign-asset stock. It is a proper
FR-BDF-style **error-correction model**: each volume has an I(1) long-run cointegrating
**level target** (`ln_x_eq`, `ln_m_ne_eq`, `ln_m_e_eq`) and a deviation-form short-run
equation that error-corrects toward it. The real exchange rate that enters the targets is
the sum of a **permanent Dutch-disease RER trend** `s_bar` (driven by the commodity-price
trend `pcom_bar`) and the **stationary RER gap** `s_gap`.

Three jobs:
1. **Exports** reach GDP, but the bulk is mining value added; total `dln_x` keeps the
   foreign-demand/RER ECM and is then **decomposed** into a resource stream
   (`dln_x_res`, supply-driven off mining VA) and a non-resource stream
   (`dln_x_nonres`) by construction. The split is **reporting-only** — resource exports
   have no demand-side footprint (mining VA reaches GDP through the supply block, §mining).
2. **Imports** are import-weighted absorption of domestic demand (the `iad`/`iad_e` indices),
   carrying the **C2 mining-capex import nexus** (`omega_m_imp`): mining capex is
   import-intensive, so it is stripped out of the generic investment leg and re-injected at
   its own higher import content.
3. **NFA / external position** (`nfa_gdp`, `tb_gap`, `ca_gap`, `tbn_gdp`) is a stationary,
   **REPORTING-ONLY** satellite (`kappa_nfa = 0`, au_pac.mod:3754) — it feeds nothing live,
   so it has no IRF footprint, but it is constructed to mean-revert (BK-safe in all regimes).

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `dln_x` | Total real export growth (composite) | fraction (Δlog) |
| `ln_x_level` | Total real export log-level (I(1) accumulator; reporting / GDP identity) | log-level |
| `ln_x_eq` | Export LR cointegrating target level | log-level |
| `x_gap` | Export EC gap = target − actual | fraction (log) |
| `dln_x_res` | Resource (mining) export growth (decomposition; report-only) | fraction (Δlog) |
| `dln_x_nonres` | Non-resource export growth (decomposition; report-only) | fraction (Δlog) |
| `dln_m` | Total real import growth (composite, GDP identity) | fraction (Δlog) |
| `ln_m_level` | Total real import log-level (I(1), detrended via LT_M) | log-level |
| `dln_m_ne` / `dln_m_e` | Non-energy / energy import growth | fraction (Δlog) |
| `ln_m_ne_level` / `ln_m_e_level` | Sub-component import log-levels | log-level |
| `ln_m_ne_eq` / `ln_m_e_eq` | Sub-component LR cointegrating targets | log-level |
| `m_ne_gap` / `m_e_gap` | Sub-component EC gaps | fraction (log) |
| `iad` / `iad_e` | Import-weighted absorption of demand, non-energy / energy | fraction (Δlog) |
| `ln_d_iad_ne` / `ln_d_iad_e` | IAD level accumulators (the cointegrating demand index) | log-level |
| `s_bar` | Permanent Dutch-disease RER trend = −θ·`pcom_bar` (I(1); SS=0) | fraction (log) |
| `s_gap` | Stationary RER gap (model sign: up = DEPRECIATION) | fraction (log) |
| `tb_gap` | Trade-balance gap (bounded EC-residual; report-only) | fraction (pp of GDP at ×100) |
| `tbn_gdp` | Nominal trade balance / GDP (SS=0) | fraction (pp at ×100) |
| `inc_out_gap` | Net primary-income outflow (foreign owners' dividend leg) | fraction |
| `nfa_gdp` | Net-foreign-assets / GDP gap (stationary; report-only) | fraction (pp at ×100) |
| `ca_gap` | Current-account/GDP gap = `tb_gap` − `inc_out_gap` | fraction |
| `ln_XN` / `ln_MN` | Nominal exports / imports (= real level + deflator/100) | log-level |
| `share_x_nom` / `share_m_nom` | Nominal export / import GDP shares | percent |

## Equations (live transcription → LaTeX → plain-English)

### Export LR target and gap (au_pac.mod:2692, 2695)
```
ln_x_eq = (1 - w_x_res) * beta_x * ln_wdr + w_x_res * ln_QN_m + gamma_x * (s_bar + s_gap);
x_gap   = ln_x_eq - ln_x_level;
```
$$\ln X^{eq}_t = (1-w^{res}_x)\,\beta_x\,\ln WDR_t + w^{res}_x\,\ln Q\!N^m_t + \gamma_x\,(\bar s_t + s^{gap}_t),\qquad x\_gap_t = \ln X^{eq}_t - \ln X^{lvl}_t$$

Non-resource exports cointegrate (unit elasticity) to the I(1) world-demand trend `ln_wdr`;
the resource share tracks mining nominal capacity `ln_QN_m`; the RER (trend + gap) enters
both. The permanent appreciation (`s_bar` < 0 in a commodity boom) permanently lowers
non-resource competitiveness — Dutch disease — but only via this I(1) LEVEL target, so the
stationary gap/growths are untouched.

### Total export short-run ECM (au_pac.mod:2700)
```
dln_x = g_x + b0_x * x_gap(-1) + b1_x * (dln_x(-1) - g_x) + b2_x * yhat_us + b3_x * s_gap + eps_x;
```
$$\Delta\ln X_t = g_x + b^x_0\,x\_gap_{t-1} + b^x_1(\Delta\ln X_{t-1}-g_x) + b^x_2\,\hat y^{US}_t + b^x_3\,s^{gap}_t + \varepsilon^x_t$$

Drift `g_x` (= BGP `g_y`) plus deviation-form AR(1), error-correcting to the trending
target. **`b3_x` is the headline 2026-06 sign fix**: free AU OLS returned −0.3610
(wrong-signed: a depreciation lowering exports, insig); imposed to the wp1044 theory value
**+0.10** (depreciation raises exports). This de-mutes monetary transmission and removes the
"commodity boom contracts GDP" pathology.

### Resource / non-resource decomposition (au_pac.mod:2703, 2706) — report-only
```
dln_x_res    = eta_xm * (dln_Q_m - g_qm) + b_xres * s_gap;
dln_x_nonres = (dln_x - w_x_res * dln_x_res) / (1 - w_x_res);
```
$$\Delta\ln X^{res}_t = \eta_{xm}(\Delta\ln Q^m_t - g_{qm}) + b_{xres}\,s^{gap}_t,\qquad \Delta\ln X^{nonres}_t = \frac{\Delta\ln X_t - w^{res}_x\,\Delta\ln X^{res}_t}{1-w^{res}_x}$$

Resource exports follow mining VA growth one-for-one ($\eta_{xm}=1$); non-resource is the
residual. Both are reporting decompositions that sum to `dln_x` and feed nothing live.

### Composite imports (au_pac.mod:2710)
```
dln_m = w_m_ne * dln_m_ne + w_m_e * dln_m_e + g_m;
```
$$\Delta\ln M_t = w^{ne}_m\,\Delta\ln M^{ne}_t + w^{e}_m\,\Delta\ln M^{e}_t + g_m$$
Volume-share weighted sum of the two sub-components, with drift `g_m`.

### Import-weighted absorption of demand (au_pac.mod:2717, 2721) — the C2 nexus
```
iad   = w_iad_ne_c*(dln_c-g_c) + w_iad_ne_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m)
      + w_iad_ne_ih*(dln_ih-g_ih) + w_iad_ne_g*(dln_g-g_g) + w_iad_ne_x*(dln_x-g_x)
      + omega_m_imp * w_ib_m * dln_ib_m;
iad_e = w_iad_e_c*(dln_c-g_c) + w_iad_e_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m)
      + w_iad_e_ih*(dln_ih-g_ih) + w_iad_e_g*(dln_g-g_g) + w_iad_e_x*(dln_x-g_x);
```
$$iad_t = \sum_j w^{iad,ne}_j\,\Delta\widehat{X}_{j,t} \;-\; w^{iad,ne}_{ib}\,w^m_{ib}\,\Delta\ln I^B_{m,t} \;+\; \omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t}$$

Each demand component enters at its import content. **Mining capex is stripped out of the
generic investment leg** (the $-w^m_{ib}\Delta\ln I^B_m$ inside the `dln_ib` term) and
**re-injected at its own import content `omega_m_imp` = 0.174** — the sole mining-capex
import channel. The energy index `iad_e` uses the same mining-stripped investment flow but
carries no `omega_m_imp` (capital equipment has no energy-good import content).

### Non-energy import block (au_pac.mod:2725, 2729, 2733, 2737, 2741)
```
ln_m_ne_level = ln_m_ne_level(-1) + dln_m_ne;
ln_d_iad_ne   = ln_d_iad_ne(-1) + iad;
ln_m_ne_eq    = beta_m_ne * ln_d_iad_ne + gamma_m_ne * (s_bar + s_gap);
m_ne_gap      = ln_m_ne_eq - ln_m_ne_level;
dln_m_ne      = b0_m_ne * m_ne_gap(-1) + b1_m_ne * dln_m_ne(-1) + iad + eps_m_ne;
```
$$\ln M^{ne,eq}_t = \beta^{ne}_m\,\ln D^{iad,ne}_t + \gamma^{ne}_m(\bar s_t + s^{gap}_t),\quad \Delta\ln M^{ne}_t = b^{ne}_0\,m^{ne}\_gap_{t-1} + b^{ne}_1\,\Delta\ln M^{ne}_{t-1} + iad_t + \varepsilon^{ne}_t$$

Non-energy imports cointegrate (unit elasticity, $\beta^{ne}_m=1$) to the accumulated IAD
demand index, error-correct at speed `b0_m_ne`, and track the contemporaneous IAD flow.
`gamma_m_ne < 0`: a permanent appreciation (`s_bar`<0) RAISES import demand (Dutch disease,
I(1) target only). The energy block (au_pac.mod:2745-2761) is structurally identical with
`_e` parameters.

### External position (au_pac.mod:2659, 2663, 2668, 2670, 2674)
```
tbn_gdp     = w_x*(ln_XN - ln_YEN) - w_m*(ln_MN - ln_YEN);
tb_gap      = -w_x*x_gap + w_m*(w_m_ne*m_ne_gap + w_m_e*m_e_gap) + w_x_res*w_x*pcom_gap;
inc_out_gap = phi_fo * w_qn_m * (pcom_level + 100*q_m_gap);
nfa_gdp     = nfa_gdp(-1) - theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap + nfa_reval*(s_gap - s_gap(-1));
ca_gap      = tb_gap - inc_out_gap;
```
$$nfa\_gdp_t = nfa\_gdp_{t-1} - \theta_{nfa}(nfa\_gdp_{t-1} - \overline{nfa}) + tb\_gap_t - inc\_out\_gap_t + nfa^{reval}(s^{gap}_t - s^{gap}_{t-1})$$

`tb_gap` is the **bounded stationary EC-residual** trade balance (the only form that keeps
`nfa_gdp` BK-safe in the forward regimes — an actual nominal CA drifts under the HYBRID/MCE
jumpers). The NIIP/GDP stock mean-reverts (`-theta_nfa` stock-EC, half-life ~14q), receives
the trade-balance flow minus foreign-owner dividend outflows `inc_out_gap`, plus FX
revaluation. **All report-only** (`kappa_nfa=0`).

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `b0_x` | 0.3632 | Export ECM speed | **ESTIMATED** (t=−4.38, R²=0.20, N=121, SA OLS) | au_pac.mod:1224; results_exports.txt:6,13 |
| `b1_x` | 0.0923 | `dln_x` AR(1) | **ESTIMATED** (t=0.97, insig; SA-fix from 0.8673 Trend) | au_pac.mod:1225; results_exports.txt:9 |
| `b2_x` | 0.0220 | SR `yhat_us` loading | **ESTIMATED** (insig) | au_pac.mod:1226 |
| `b3_x` | **+0.10** | SR export–RER response | **IMPOSED-theory** (wp1044; AU OLS −0.3610 wrong-signed/insig — the sign fix) | au_pac.mod:1227 |
| `beta_x` | 1.0 | LR foreign-demand elasticity | **IMPOSED-theory** (unit; AU OLS ≈0 insig) | au_pac.mod:1228 |
| `gamma_x` | 0.4 | LR export RER elasticity | **CALIBRATED-unidentified** (AU OLS ≈−9.5 excessive) | au_pac.mod:1241 |
| `eta_xm` | 1.0 | Resource-export / mining-VA growth elast | **CALIBRATED** (accounting; reporting-only) | au_pac.mod:1355 |
| `w_x_res` | 0.513 | Mining share of gross exports | **CALIBRATED** (I-O / gross-trade share) | au_pac.mod:1356 |
| `b_xres` | 0.0 | Resource-export RER elast | **CALIBRATED-unidentified** (insig) | au_pac.mod:1357 |
| `omega_m_imp` | 0.174 | Mining-capex import content | **CALIBRATED** (I-O ≈0.16–0.18) | au_pac.mod:1358 |
| `beta_m_ne` | 1.00 | Non-energy LR income elasticity | **IMPOSED-theory** (unit; AU OLS dead) | au_pac.mod:1451 |
| `gamma_m_ne` | −0.40 | Non-energy LR RER elasticity | **CALIBRATED-unidentified** (AU OLS +55.9 wrong-signed) | au_pac.mod:1452; results_imports_dl.txt |
| `b0_m_ne` | 0.0625 | Non-energy ECM speed | **ESTIMATED** (refit b0=0.0618, t=−2.24, N=103; rounded) | au_pac.mod:1453; results_imports_dl.txt |
| `b1_m_ne` | 0.0950 | Non-energy AR(1) | **ESTIMATED** (SA; data-audit re-fix from 0.232) | au_pac.mod:1454 |
| `beta_m_e` | 1.00 | Energy LR income elasticity | **IMPOSED-theory** | au_pac.mod:1456 |
| `gamma_m_e` | −0.19 | Energy LR RER elasticity | **CALIBRATED** | au_pac.mod:1457 |
| `b0_m_e` | 0.11 | Energy ECM speed | **CALIBRATED** | au_pac.mod:1458 |
| `b1_m_e` | 0.38 | Energy AR(1) | **CALIBRATED** | au_pac.mod:1459 |
| `w_m_ne` / `w_m_e` | 0.95 / 0.05 | Non-energy / energy import volume shares | **CALIBRATED** (ABS) | au_pac.mod:1436-1437 |
| `w_iad_ne_{c,ib,ih,g,x}` | 0.193, 0.276, 0.161, 0.106, 0.337 | Non-energy IAD weights | **CALIBRATED** (wp1044/AU I-O) | au_pac.mod:1439-1443 |
| `w_iad_e_{c,ib,ih,g,x}` | 0.027, 0.007, 0.001, 0.009, 0.014 | Energy IAD weights | **CALIBRATED** | au_pac.mod:1445-1449 |
| `theta_rer_com` | 0.107 | RER-trend Dutch-disease elasticity (`s_bar`=−θ·`pcom_bar`) | **ESTIMATED** (ln_TWI~ln_pcom levels coint, estimate_rer_commodity.m) | au_pac.mod:1212; def au_pac.mod:2065 |
| `theta_nfa` | 0.05 | NIIP/GDP stock-EC speed (half-life ~14q) | **CALIBRATED** | au_pac.mod:1216 |
| `nfa_gdp_ss` | 0.0 | NIIP/GDP gap reversion target | **IMPOSED** (gap form) | au_pac.mod:1217 |
| `nfa_reval` | 0.45 | FX-valuation loading on NFA stock | **CALIBRATED** (≈ net FX exposure share) | au_pac.mod:1215 |
| `kappa_nfa` | 0.00 | NFA→consumption loading (block OFF) | **CALIBRATED** (data-gated off; report-only) | au_pac.mod:3754 |
| `alpha_s_nfa` | 0.002 | FX competitiveness elast on NFA (FEER) | **CALIBRATED** | au_pac.mod:1220 |
| `w_x` / `w_m` | 0.25 / 0.23 | Export / import GDP expenditure shares | **CALIBRATED** (ABS) | au_pac.mod:1299-1300 |
| `g_x` / `g_m` / `g_world` | = `g_y` (BGP) | Drift terms | **IMPOSED** (balanced growth) | au_pac.mod:1125-1127 |

*Note: `beta_s_perm` = 0.024 (au_pac.mod:1211) is RETIRED/declared-but-unused — the permanent
commodity→FX leg now runs exclusively through the `s_bar` RER trend, not the stationary gap.*

## Shocks (name | what it perturbs | std)

| Shock | Perturbs | Std | Source |
|---|---|---|---|
| `eps_x` | Export volume (`dln_x`) | 0.01 (fraction) | au_pac.mod:3828 |
| `eps_m_ne` | Non-energy import volume | 0.01 (fraction) | au_pac.mod:3829 |
| `eps_m_e` | Energy import volume (volatile) | 0.03 (fraction) | au_pac.mod:3830 |
| `eps_wdr` | World-demand trend innovation (`dln_wdr`) | 0.005 (fraction) | au_pac.mod:3827 |
| `eps_gprod` | Global productivity composite (market λN + world demand, +1%) | 0.01 | au_pac.mod:3841 |

(The RER gap shock `eps_s`, std 0.03, lives in the FX block but drives the trade targets.)

## Reference-model counterpart

- **FR-BDF (wp736 §4.7 / wp1044 §3.6, §3.8.1)**: AU adopts the FR-BDF export/import
  income-and-RER ECM and the energy/non-energy import split wholesale (commit 013c642).
  AU **imposes unit LR income elasticities** (β=1) where FR-BDF used ≈1.2–1.5, because the
  AU ~55-year openness trend makes the cointegrating weights borderline-unidentified;
  AU estimates only the speeds/persistence. (FR-BDF ref TBD on exact β values.)
- **MARTIN**: capture rising import openness with a deterministic short-run trend
  $+\alpha t$ (BGP-violating). AU instead relies on unit-elasticity cointegration to the
  demand index — no ad-hoc trend in the deviation-form model.
- **PEER-B / ECB-MC**: counterpart RER trade elasticities; AU's permanent Dutch-disease RER
  trend `s_bar` (commodity-price driven) is an AU-specific addition with no direct ECB
  counterpart (ref TBD).
- **Resource/non-resource export split** and the **mining-capex import nexus** are AU
  industry-split de-double-counting devices not present in the single-sector references.

## Staleness vs old paper (§4.8)

1. **The RER trend `s_bar` is entirely missing.** Old §4.8 writes the targets with `s_gap`
   only (e.g. eq. 71 `ln_x_eq = β_x·ŷ_US + γ_x·s_gap`). The LIVE targets read
   `gamma_x*(s_bar + s_gap)` — the permanent Dutch-disease RER trend (`s_bar = −0.107·pcom_bar`,
   au_pac.mod:2065) was added 2026-06-25 and is the channel by which a permanent commodity
   boom permanently appreciates the AUD and re-prices non-resource exports/imports. Must be
   documented.

2. **Export LR target is mis-stated.** Old eq. 71 has exports cointegrating to the **US
   output gap `ŷ_US`**. The LIVE target (au_pac.mod:2692) is the I(1) **world-demand level
   `ln_wdr`** on the non-resource share PLUS **mining nominal capacity `ln_QN_m`** on the
   resource share: `(1-w_x_res)*beta_x*ln_wdr + w_x_res*ln_QN_m + gamma_x*(s_bar+s_gap)`.
   The resource share now tracks mining capacity inside the target itself, not just the
   decomposition.

3. **Import LR elasticities/parameters are wrong.** Old §4.8.2 / Table 4.8.2 states
   `β_m = 1.50` ("> 1 captures rising openness") and `b0_ne = 0.3090`, `b1_ne = 0.1845`.
   LIVE: **`beta_m_ne = 1.00`** (imposed unit, the dl-refit, not 1.50), **`b0_m_ne = 0.0625`**
   (the refit ECM speed, not 0.3090 which was on an HP-detrended target), and **`b1_m_ne =
   0.0950`** (re-fixed in the 2026-06-22 data audit from the refit's 0.232, after the import
   series-ID/SA bug). The "β_m>1 → openness" prose is now false.

Also missing/stale (secondary): the explicit **demand-determined IAD index** form (`iad`/
`iad_e` as Δlog absorption, accumulated into `ln_d_iad_ne`); the NFA block written as a
**stationary** `nfa_gdp` with `theta_nfa` stock-EC + `inc_out_gap` foreign-dividend leg +
`nfa_reval` FX revaluation, all under `kappa_nfa=0` report-only; and the nominal trade
aggregates `ln_XN`/`ln_MN`/`tbn_gdp`/`share_x_nom`/`share_m_nom` from the nominal-P·Q
migration.

## Reusable framing (old-paper prose worth keeping)

- §4.8 ¶2 — the **two structural refinements** framing (resource/non-resource export split;
  C2 mining-capex import nexus as "de-double-counting devices required once business
  investment became a mining/non-mining composite"). Still accurate and well-put.
- §4.8.1 ¶ on `b3_x` — the **headline 2026-06 sign-fix narrative** (free OLS −0.3610
  wrong-signed → two pathologies: depreciation lowers exports + commodity boom contracts
  GDP; imposed +0.10; de-mutes monetary transmission). Keep, but re-verify the cited IRF
  trough numbers against the current model (they predate ~80 commits).
- §4.8.1 ¶ on the two coherence points — resource/non-resource are **reporting-only**, and
  the commodity→export effect is NOT added to the non-mining demand gap. Still load-bearing.
- §4.8.2 — the **`omega_m_imp` strip-and-reinject arithmetic** (0.276+0.174=0.450 = 2.59×
  intended leakage without the correction). Excellent, keep verbatim (re-check `w_ib_m=0.21`).
- §4.8.3 + §6.6 / appendix E1.6 — the **Trend-vs-SA data-error story** (spurious AR ≈0.87/0.74
  on Henderson-smoothed Trend → 11q oscillation; SA collapses them) is the canonical
  identification-asymmetry exposition. Keep, but update `b1_m_ne` to the current 0.095.
