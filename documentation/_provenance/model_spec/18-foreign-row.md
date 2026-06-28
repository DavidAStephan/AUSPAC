# Foreign / Rest-of-World block

## Purpose and role

AU-PAC is a small open economy with a **single foreign bloc: the United States** (the
wp1044 euro-area-foreign block was replaced with the US — see `documentation/AUSPAC_WORKING_PAPER.md`,
"the wp1044 EA-foreign block — replaced with US"). The block supplies the four exogenous
"rest-of-world" drivers the domestic model needs:

- **Foreign activity** `yhat_us` (US output gap) — the proxy for global demand. Feeds the
  export quantity equation, the mining quantity world-demand rationing leg, the
  intl-education non-market gap, the commodity-price world-demand leg, and (via the E-SAT
  belief companion `b_yhat_us`) the household/firm expectation PVs. The "1pp foreign demand"
  IRF is the `eps_q_us` shock.
- **Foreign inflation** `pi_us` = `pi_us_gap` + `pibar_us` — the US side of the PPP and
  real-rate UIP legs in `s_gap`.
- **Foreign monetary policy / neutral rate** `i_us` = `ibar_us` + Taylor terms — the foreign
  leg of the UIP rate differential.
- **World demand for AU exports** `ln_wdr` (I(1) trend, growth `dln_wdr`) and its de-drifted
  companion `ln_wdr_dd` — the cointegrating target for non-resource exports and the
  export-capacity leg into non-mining-market potential.

The block is **monetary-policy-exogenous**: all four processes are zero under `eps_i`, so the
domestic monetary IRF is bit-identical with or without the foreign bloc (`ln_wdr` is
"MP-exogenous => zero under eps_i => monetary bit-identical", au_pac.mod:1230).

## Variables (name | meaning | units class)

| name | meaning | units class |
|---|---|---|
| `yhat_us` | US (foreign) output gap; the global-demand proxy | fraction (×100 = percent dev) |
| `pi_us` | US headline inflation (gap + trend) | percent-x1 (%/q) |
| `pi_us_gap` | US inflation gap (deviation from `pibar_us`) | percent-x1 |
| `pibar_us` | US inflation anchor/trend (→ `pi_ss_us`) | percent-x1 |
| `i_us` | US policy rate (foreign UIP leg) | percent-x1 |
| `ibar_us` | US neutral/anchor policy rate (→ `i_ss_us`) | percent-x1 |
| `ln_wdr` | I(1) world-demand level (AU export market) | fraction (log level, drifts `g_world`) |
| `dln_wdr` | world-demand growth (SS = `g_world`) | fraction (%/q growth) |
| `ln_wdr_dd` | de-drifted world demand (export-capacity CES leg; SS=0) | fraction |
| `ln_x_eq` | export level target reading `ln_wdr` (downstream, in trade block) | fraction (log level) |
| `b_yhat_us` | E-SAT belief companion of `yhat_us` (AR(1), `lambda_q_us`) | fraction |

## Equations (live transcription → LaTeX → plain-English; au_pac.mod line cited)

### 1. Foreign output gap `yhat_us` (au_pac.mod:1983-1984)
```
yhat_us = lambda_q_us * yhat_us(-1) + eps_q_us;
```
$$\hat y^{US}_t = \lambda^{US}_q\,\hat y^{US}_{t-1} + \varepsilon^{q,US}_t$$
US output gap is an exogenous **AR(1)** in `lambda_q_us = 0.8057`. This is the sole stochastic
driver of foreign real activity; a 1-std `eps_q_us` is the "1pp foreign-demand" shock.

### 2. Foreign inflation gap `pi_us_gap` (au_pac.mod:1986-1987)
```
pi_us_gap = lambda_pi_us * pi_us_gap(-1) + kappa_pi_us * yhat_us(-1) + eps_pi_us;
```
$$\pi^{US,gap}_t = \lambda^{US}_\pi\,\pi^{US,gap}_{t-1} + \kappa^{US}_\pi\,\hat y^{US}_{t-1} + \varepsilon^{\pi,US}_t$$
AR(1) US inflation gap (`lambda_pi_us = 0.6529`) with a small foreign-Phillips slope on the
US gap (`kappa_pi_us = 0.0131`, insignificant). Feeds the PPP leg `(pi_au_gap − pi_us_gap)`
in `s_gap` and the real-rate UIP leg.

### 3. Foreign inflation level `pi_us` (au_pac.mod:1927-1928)
```
pi_us = pi_us_gap + pibar_us;
```
$$\pi^{US}_t = \pi^{US,gap}_t + \bar\pi^{US}_t$$
Identity: headline US inflation = gap + anchor. `pi_us` is a `varobs` (observable).

### 4. Foreign inflation anchor `pibar_us` (au_pac.mod:1998-1999)
```
pibar_us = lambda_pibar_us * pibar_us(-1) + (1 - lambda_pibar_us) * pi_ss_us + eps_pibar_us;
```
$$\bar\pi^{US}_t = \lambda^{US}_{\bar\pi}\,\bar\pi^{US}_{t-1} + (1-\lambda^{US}_{\bar\pi})\,\pi^{ss}_{US} + \varepsilon^{\bar\pi,US}_t$$
Slow-mean-reverting anchor (`lambda_pibar_us = 0.93`) to the foreign inflation steady state
`pi_ss_us = 0.5` %/q.

### 5. Foreign neutral rate `ibar_us` (au_pac.mod:3029-3030)
```
ibar_us = lambda_ibar_us * ibar_us(-1) + (1 - lambda_ibar_us) * i_ss_us + eps_ibar_us;
```
$$\bar\imath^{US}_t = \lambda^{US}_{\bar\imath}\,\bar\imath^{US}_{t-1} + (1-\lambda^{US}_{\bar\imath})\,i^{ss}_{US} + \varepsilon^{\bar\imath,US}_t$$
Very persistent (`lambda_ibar_us = 0.985`) US neutral-rate anchor reverting to `i_ss_us = 0.625` %/q.

### 6. Foreign policy rate `i_us` (au_pac.mod:3032-3033)
```
i_us = ibar_us + alpha_i_us * pi_us_gap(-1) + beta_i_us * yhat_us(-1) + eps_i_us;
```
$$i^{US}_t = \bar\imath^{US}_t + \alpha^{US}_i\,\pi^{US,gap}_{t-1} + \beta^{US}_i\,\hat y^{US}_{t-1} + \varepsilon^{i,US}_t$$
Stylised foreign **Taylor rule**: neutral rate plus inflation-gap (`alpha_i_us = 0.5`) and
output-gap (`beta_i_us = 0.5`) responses. The rate **differential** `(i_us − ibar_us)` enters
the forward UIP PV `pv_i_uip` and `(ibar_us − i_ss_us)` enters the real-long-rate UIP leg.

### 7. World demand growth `dln_wdr` (au_pac.mod:2684-2685)
```
dln_wdr = g_world + eps_wdr + eps_gprod;
```
$$\Delta\ln wdr_t = g_{world} + \varepsilon^{wdr}_t + \varepsilon^{gprod}_t$$
World demand grows at the BGP rate `g_world = g_y = 0.75` %/q. `eps_gprod` is the GLOBAL
composite leg (foreign-demand proxy for a +1% foreign productivity shock).

### 8. World demand level `ln_wdr` (au_pac.mod:2686-2687)
```
ln_wdr = ln_wdr(-1) + dln_wdr;
```
$$\ln wdr_t = \ln wdr_{t-1} + \Delta\ln wdr_t$$
I(1) world-demand **trend**; the cointegrating target for non-resource exports.

### 9. De-drifted world demand `ln_wdr_dd` (au_pac.mod:2210-2211)
```
ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world);
```
$$\ln wdr^{dd}_t = \ln wdr^{dd}_{t-1} + (\Delta\ln wdr_t - g_{world})$$
De-drifted (SS=0) world demand entering non-mining-market potential via the export-capacity
leg `kappa_xq * ln_wdr_dd` (au_pac.mod:2221).

### 10. E-SAT belief companion `b_yhat_us` (au_pac.mod:1772-1773)
```
b_yhat_us = lambda_q_us*b_yhat_us(-1) + eps_q_us;
```
Belief-VAR companion of the foreign gap (same AR(1) law); enters the present-value objects
`pv_u_gap`, `pv_yh`, `pv_r_lh_gap`, `pv_i`, `pv_i_uip` as a state (au_pac.mod:2460-2622).

### How the block feeds the domestic model
- **UIP / FX** — `pv_i_uip` carries the discounted-average AU−US differential
  `((i_au−ibar) − (i_us−ibar_us))` (au_pac.mod:2624); `s_gap` adds the PPP leg
  `alpha_s_pi*(pi_au_gap − pi_us_gap)` and the real-long-rate UIP leg comparing
  `(ibar_us−i_ss_us+ustp_gap)−(pi_us−pi_ss_us)` to the AU side (au_pac.mod:2629-2631).
- **Exports** — `ln_x_eq = (1−w_x_res)*beta_x*ln_wdr + …` (au_pac.mod:2692) cointegrates
  non-resource exports to world demand; `dln_x` adds `b2_x*yhat_us` (au_pac.mod:2700).
- **Mining quantity** — `q_m_gap = … + psi_qm_wd*yhat_us(-1)` (au_pac.mod:1942), the
  quantity world-demand rationing leg (`psi_qm_wd=0.1987`).
- **Non-market (intl education)** — `yhat_nmk_gap = … + beta_nmk_xed*yhat_us` (au_pac.mod:1945).
- **Commodity price** — `dln_pcom = … + b_us_pcom*(100*yhat_us) + …` (au_pac.mod:2817).
- **Potential** — `dln_y_star_nm += kappa_xq*(dln_wdr − g_world)` and CES level via
  `ln_wdr_dd` (au_pac.mod:2136, 2221).

## Parameters (name | value | role | status | source)

| name | value | role | status | source |
|---|---|---|---|---|
| `lambda_q_us` | 0.8057 | US output-gap AR(1) persistence | estimated (OLS; free `lambda_q_us=0.8116`, R²=0.654) | results_foreign_block.txt:5-7 |
| `lambda_pi_us` | 0.6529 | US inflation-gap AR(1) persistence | estimated (OLS; free 0.7194, R²=0.492) | results_foreign_block.txt:9-11; au_pac.mod:1102 |
| `kappa_pi_us` | 0.0131 | US foreign-Phillips slope on `yhat_us(-1)` | imposed (free OLS −0.0084, insignificant; sign-fixed positive) | results_foreign_block.txt:11; au_pac.mod:1103 |
| `lambda_pibar_us` | 0.93 | US inflation-anchor persistence | calibrated (mirrors AU `lambda_pibar`) | au_pac.mod:1107 |
| `lambda_ibar_us` | 0.985 | US neutral-rate-anchor persistence | calibrated | au_pac.mod:3705 |
| `alpha_i_us` | 0.5 | US Taylor inflation-gap response | calibrated (stylised) | au_pac.mod:3707 |
| `beta_i_us` | 0.5 | US Taylor output-gap response | calibrated (stylised) | au_pac.mod:3708 |
| `i_ss_us` | 0.625 | US neutral-rate steady state (%/q) | calibrated | au_pac.mod:3706 |
| `pi_ss_us` | 0.5 | US inflation steady state (%/q) | calibrated | au_pac.mod:1110 |
| `g_world` | `g_y` = 0.75 | world-demand BGP drift (%/q) | imposed (= balanced-growth `g_y`) | au_pac.mod:1125 |
| `kappa_xq` | 0.1125 | export-capacity world-demand leg into non-mining potential | calibrated | au_pac.mod:1231 |
| `b2_x` | 0.0220 | contemporaneous `yhat_us` in `dln_x` | estimated (insignificant) | au_pac.mod:1226 |
| `psi_qm_wd` | 0.1987 | mining quantity world-demand rationing leg on `yhat_us(-1)` | estimated | au_pac.mod:1320 |
| `b_us_pcom` | 0.2895 | US-activity leg in commodity-price growth | estimated (insig., controlled for China) | au_pac.mod:1132 |

Note: the FX legs reading the foreign bloc (`alpha_s_pi`, `alpha_s_rlong`, `beta_uip`,
`alpha_s_nfa`) are documented in `12-exchange-rate-fx.md`; the China world-demand leg
(`b_cn_pcom`, `rho_cn`) is in `04-mining-commodity.md`.

## Shocks (name | perturbs | std | class)

| shock | perturbs | std | class | source |
|---|---|---|---|---|
| `eps_q_us` | US output gap `yhat_us` (the "1pp foreign-demand" shock) | 0.011118 | fraction | au_pac.mod:3805; results_foreign_block.txt:6 (was calibrated 1.138) |
| `eps_pi_us` | US inflation gap `pi_us_gap` | 0.2625 | percent | au_pac.mod:3806; results_foreign_block.txt:10 (was calibrated 0.319) |
| `eps_pibar_us` | US inflation anchor `pibar_us` | 0.01 | percent (calibrated) | au_pac.mod:3809 |
| `eps_ibar_us` | US neutral rate `ibar_us` | 0.01 | percent (calibrated) | au_pac.mod:3865 |
| `eps_i_us` | US policy rate `i_us` | 0.15 | percent (calibrated) | au_pac.mod:3866 |
| `eps_wdr` | world-demand trend growth `dln_wdr` | 0.005 | fraction (calibrated) | au_pac.mod:3827 |
| `eps_gprod` | GLOBAL composite (lambdaN + world demand simultaneously; foreign-productivity proxy) | 0.01 | fraction | au_pac.mod:3841 |

`eps_q_us` and `eps_pi_us` standard deviations are estimated as AU OLS residual stds on the
canonical sample (N=122, demeaned, no intercept); the remaining foreign shocks are calibrated.
Reporting group "Foreign/FX" bundles `eps_q_us, eps_pi_us, eps_pibar_us, eps_ibar_us, eps_i_us,
eps_wdr` (plus FX shocks `eps_ustp, eps_s, eps_x, eps_pcm_f, eps_e_perm`) at au_pac.mod:3921.
`varobs` includes `yhat_us` and `pi_us` (au_pac.mod:3899) with measurement stds 0.005 / 0.06
(au_pac.mod:3908-3909).

## Reference-model counterpart (ECB-MC / ECB-BASE foreign bloc; how AU differs)

- **ECB-MC** (references/ecb-mc.pdf): the foreign sector affects domestic prices and real
  activity through import/export equations whose arguments are **relative prices and world
  demand for euro-area products**; "foreign nominal interest rates are exogenous and captured
  by the US long rate" (ecb-mc p.270). External indicators are an **effective exchange rate
  based on weighted averages of main trading partners, world demand, and competitors' prices**
  (ecb-mc p.517-518); world demand includes both intra- and extra-euro-area trade (p.682). The
  Linked setup adds bilateral trade flows / competitors' prices (p.495-497) — AU-PAC has none.
- **ECB-BASE**: same FRB/US-tradition exogenous external block (world demand, competitors'
  export/import prices, energy prices, foreign interest rates as technical assumptions).
- **AU-PAC difference**: a deliberately **minimal single-US foreign bloc** rather than a
  trade-weighted multi-partner aggregate. Foreign demand is the **US output gap** (`yhat_us`),
  not a weighted average of trading-partner import volumes; there are no competitor-price
  indices and no bilateral flows. The US stands in for "world" because (a) AU has no direct
  observables for the wp1044 EA-foreign components, and (b) the AU-relevant world-demand signal
  is carried separately by the **China** leg in commodity prices (`b_cn_pcom` is the
  significant driver; the US leg `b_us_pcom` is insignificant). World demand for AU exports is
  a single I(1) trend `ln_wdr` (driftless de-drifted companion for the CES leg), not a
  partner-weighted index. Foreign monetary policy is a stylised two-parameter Taylor rule
  (`alpha_i_us=beta_i_us=0.5`) plus a persistent neutral-rate anchor — both calibrated, where
  ECB models take foreign rates as exogenous technical assumptions.

## Staleness vs old paper

- The old paper (`documentation/AUSPAC_WORKING_PAPER.md`) correctly states "the United States as
  the foreign bloc" and that the wp1044 EA-foreign block was "replaced with US"; it correctly
  attributes the world-demand signal to the **China** leg and notes `b_us_pcom` is
  insignificant and `psi_qm_wd=0.1987` on `yhat_us`. These remain accurate.
- The paper does **not** transcribe the four foreign laws of motion (`yhat_us`,
  `pi_us_gap`/`pi_us`, `i_us`/`ibar_us`, `ln_wdr`/`dln_wdr`) as explicit equations, nor list
  their parameters/persistences (`lambda_q_us=0.8057`, `lambda_pi_us=0.6529`,
  `kappa_pi_us=0.0131`, `lambda_pibar_us=0.93`, `lambda_ibar_us=0.985`, `alpha_i_us=beta_i_us=0.5`)
  — this spec is the first consolidated transcription.
- Shock-std provenance is stale in spirit: `eps_q_us` (0.011118) and `eps_pi_us` (0.2625) were
  **re-estimated** from AU OLS residuals (results_foreign_block.txt), superseding the earlier
  calibrated values (1.138 and 0.319) — worth noting in any std table.
- The de-drifted export-capacity companion `ln_wdr_dd` and its CES potential leg
  (`kappa_xq*ln_wdr_dd`) and the `eps_gprod` GLOBAL composite are recent additions not
  separately documented in the old paper's foreign discussion.

## Reusable framing

A **single-foreign-bloc** small-open-economy closure: four exogenous AR(1)/anchor processes
(activity, inflation gap, inflation anchor, policy + neutral rate) plus an I(1) world-demand
trend, all monetary-policy-exogenous so domestic monetary IRFs are bit-identical. The bloc
plugs into the domestic model through five clean seams — UIP rate differential and PPP leg into
`s_gap`, world-demand cointegration into exports, world-demand rationing into mining, intl-edu
demand into non-market, and the activity proxy into commodity prices — with the AU-specific
twist that the *price* world-demand signal is carried by China, not the US bloc.
