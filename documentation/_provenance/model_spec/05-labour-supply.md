# Labour supply: employment, NAIRU, participation, hours, population

> Provenance spec for the ground-up working-paper rewrite. All equations transcribed from the LIVE
> `dynare/au_pac.mod` (3930 lines, verified 2026-06-28); all parameter values cited file:line.
> Estimation evidence in `data/pac_blocks/results_*.txt`. Where a value is calibrated or unidentified
> it is flagged. **Do not trust the old paper prose** — §4.4.2/4.4.3 are substantially stale (see
> "Staleness" below).

## Purpose and role in the model

This block supplies the model's **labour input** and **labour-market slack** to three downstream uses:

1. **Cyclical slack → wages and policy.** The cyclical employment level `ln_n_level` defines the
   unemployment gap `u_gap = -ln_n_level + phi_lfp·lfp_gap` (FR-BDF labour-accounting identity, no Okun
   short-cut), which drives the wage Phillips curve (`pi_w`, via `pv_u_gap`) and — after the B1 swap —
   the Taylor rule. This is the **gap / cyclical** channel.

2. **Effective labour supply → potential output and capital.** Four supply margins —
   **population** (`dln_pop_bar`), **NAIRU** via the employment rate `(1−u*)` (`dln_emprate`),
   **participation** (`dln_lfp_star`) and **average hours** (`dln_h_star`) — accumulate into the CES
   labour-input level `ln_N_eff` and the investment-target anchor `ln_Leff_cyc`. A permanent change in
   any margin moves potential output, business/dwelling/mining capital, and (via balanced growth)
   sector employment 1:1 in the long run. This is the **trend / supply** channel.

3. **Reporting.** `ln_N = ln_N_star + ln_n_level` (trend + cycle), `nairu_rep`, `u_meas_rep`,
   `dln_prod_nf` are observable-reporting objects with no IRF feedback.

The design follows three recent re-architectures that the old paper predates: (a) the
**population-coherence fix** (commit 3a904a6 / project note 2026-06-24) so +1% population → GDP +1.0,
no employment double-count, no spurious policy rate; (b) **NAIRU-in-labour-supply** (commit 849f8ea)
which retired the additive `kappa_unm` potential shifter AND the wage-Phillips `kappa_w·u_star` leg in
favour of the `(1−u*)` employment-rate margin; and (c) **participation/hours in effective labour
supply** (commit 213544b, "Tier P / Tier H").

## Variables (name | meaning | units class)

Units class: **fraction-x100** = log-deviation as a fraction (×1, SS=0 unless trending); **percent-x1** =
already in percentage points; growth rates are per-quarter log-changes in the same class as their level.

| Name | Meaning | Units class |
|------|---------|-------------|
| `ln_n_level` | cyclical aggregate employment (composite, mean-zero gap) | fraction (SS=0) |
| `ln_n_level_nm` | cyclical **non-mining-market** employment clone (carries the PAC) | fraction (SS=0) |
| `n_hat` | PAC **target** for `ln_n_level_nm` (purely cyclical auxiliary) | fraction (SS=0) |
| `ln_N_star` | trend (natural) employment LEVEL, I(1), trends at `g_pop` | fraction (de-drifted SS=0) |
| `ln_N` | total observable employment = `ln_N_star + ln_n_level` | fraction (trends `g_pop`) |
| `dln_n` | total employment growth (= Δ`ln_n_level` + `g_pop`) | fraction/q, SS=`g_pop` |
| `dln_n_star_bar` | trend-employment (HEADCOUNT) growth = pop·partrate·(1−u*) | fraction/q (SS=0) |
| `dln_n_1/2/3` | lags of `dln_n` (auxiliary) | fraction/q, SS=`g_pop` |
| `u_gap` | unemployment gap = `−ln_n_level + phi_lfp·lfp_gap` | fraction (SS=0)* |
| `u_star_gap` | trend-NAIRU deviation (stationary, exogenous) | **percent-x1** (pp, SS=0) |
| `dln_emprate` | growth of the employment-rate factor `(1−u*)` from a NAIRU change | fraction/q (SS=0) |
| `nairu_rep` | report-only time-varying NAIRU level = `u_star_ss + u_star_gap` | **percent-x1** (pp) |
| `lfp_star_gap` | exogenous TREND participation-rate deviation (extensive margin) | fraction (SS=0) |
| `dln_lfp_star` | growth of trend participation | fraction/q (SS=0) |
| `h_star_gap` | exogenous TREND hours-per-worker deviation (intensive margin) | fraction (SS=0) |
| `dln_h_star` | growth of trend hours | fraction/q (SS=0) |
| `lfp_gap` | cyclical participation gap (discouraged-worker) | fraction (SS=0) |
| `h_gap` | cyclical hours-per-worker gap (labour hoarding) | fraction (SS=0) |
| `u_meas_rep` | report-only participation-adjusted measured-u gap | **percent-x1** (pp) |
| `ln_N_eff` | CES labour INPUT level = pop·partrate·hours·(1−u*); trends `g_y` | fraction (de-drifted SS=0) |
| `ln_Leff_cyc` | de-drifted effective-labour-supply anchor (above × λN) | fraction (SS=0) |
| `dln_pop_bar` | exogenous working-age-population trend growth | fraction/q (SS=0) |
| `ln_N_nmk`,`ln_N_m`,`ln_N_ag` | sector employment (public, mining, agriculture) | fraction (SS=0) |
| `ln_N_nonfarm` | non-farm employment = `ln_N − share_n_ag·ln_N_ag` (report) | fraction |
| `dln_prod_nf` | non-farm labour-productivity growth (report) | fraction/q |

\* `u_gap` is a fraction-class gap (it is `−ln_n_level`); the reported NAIRU level/measured-u objects
are pp-class (×100). `pv_u_gap` (PV of the slack) is documented in the wages/prices block but cited here.

## Equations (live transcription → LaTeX → plain-English; cite au_pac.mod:line)

### E1 — Cyclical employment composite (au_pac.mod:1855)
**Live:**
```
ln_n_level = (share_n_nm - share_n_nmk - share_n_ag)*ln_n_level_nm + share_n_nmk*ln_N_nmk + share_n_m*ln_N_m + share_n_ag*ln_N_ag;
```
$$\ln n^{level}_t = (s^n_{nm}-s^n_{nmk}-s^n_{ag})\,\ln n^{nm}_t + s^n_{nmk}\,\ln N^{nmk}_t + s^n_m\,\ln N^{m}_t + s^n_{ag}\,\ln N^{ag}_t$$
Cyclical aggregate employment is a share-weighted composite: the non-mining-market clone (which carries
the PAC) plus three thin output-derived legs — public (`nmk`), mining (`m`), agriculture (`ag`). Weights
are additive carve-outs that sum to 1.0.

### E2 — Employment PAC target (au_pac.mod:1870)
**Live:**
```
n_hat = rho_n_aux*n_hat(-1)+i_gap(-1)*a_n_i+pi_au_gap(-1)*a_n_pi+u_gap(-1)*a_n_u+dln_pop_bar(-1)*a_n_pop+eps_var_n;
```
$$\hat n_t = \rho^n_{aux}\hat n_{t-1} + a^n_i\,\tilde i_{t-1} + a^n_\pi\,\tilde\pi^{au}_{t-1} + a^n_u\,\tilde u_{t-1} + a^n_{pop}\,\Delta\ln\overline{pop}_{t-1} + \varepsilon^n_t$$
The auxiliary (E-SAT companion) target for cyclical non-mining employment. **POPULATION-DOUBLE-COUNT
FIX (2026-06-24):** the prior `(ln_Leff_cyc − ln_lambdaN)` population-LEVEL term was dropped; `n_hat`
is now a purely cyclical deviation (→0 in the LR). With `a_n_i=a_n_pi=a_n_u=0` (see params), the only
live loadings are own-persistence and the population-growth term `a_n_pop=1`.

### E3 — Non-mining employment short-run PAC (au_pac.mod:1915)
**Live:**
```
diff(ln_n_level_nm) = b0_n*(n_hat(-1)-ln_n_level_nm(-1))+b1_n*diff(ln_n_level_nm(-1))+b2_n*diff(ln_n_level_nm(-2))+b3_n*diff(ln_n_level_nm(-3))+b4_n*diff(ln_n_level_nm(-4))+pac_expectation_pac_n_nm+yhat_nm*b5_n+eps_n_nm;
```
$$\Delta n^{nm}_t = b^n_0(\hat n_{t-1}-n^{nm}_{t-1}) + \sum_{k=1}^{4} b^n_k\,\Delta n^{nm}_{t-k} + \mathrm{PV}(\Delta\hat n)_{t} + b^n_5\,\hat y^{nm}_t + \varepsilon^{n,nm}_t$$
The wp1044-faithful employment PAC: ECM toward the target `n_hat` (speed `b0_n`), four Δn momentum
lags (`b4_n`=0, depth-3), the forward PAC expectation term, and a contemporaneous demand accelerator
on the **non-mining** output gap `yhat_nm` (carried as `b5_n`). COVID dummies are in the estimation,
not the live model.

### E4 — PAC expectation term (REGIME-dependent) (au_pac.mod:1909/1911)
**Live (REGIME=1, MCE):** `pac_expectation_pac_n_nm = (1 - b0_n)*beta_pac*pac_expectation_pac_n_nm(+1) + b0_n*(n_hat - n_hat(-1));`
**Live (REGIME=0/2, backward VAR/HYBRID — production):** frozen h-vector,
`= h_pac_n_nm_constant + Σ h_pac_n_nm_var_X·X(-1)` over 19 belief-companion states incl.
`dln_pop_bar(-1)` (coef **0.6764**, au_pac.mod:1055) and `n_hat(-1)` (coef **0.3032**, au_pac.mod:1059).
$$\mathrm{PV}(\Delta\hat n)_t = (1-b^n_0)\beta_{pac}\,\mathrm{PV}(\Delta\hat n)_{t+1} + b^n_0(\hat n_t-\hat n_{t-1})\quad[\text{MCE}]$$
The discounted present value of expected target growth. Production uses the backward belief-VAR
projection (`h_pac` literal); the full-MCE regime uses the recursive forward form.

### E5 — Total employment growth (au_pac.mod:2027)
**Live:** `dln_n = (ln_n_level - ln_n_level(-1)) + g_pop;`
$$\Delta\ln N_t = \Delta\ln n^{level}_t + g_{pop}$$
Balanced-growth: total employment grows at the population rate `g_pop` plus the cyclical change.

### E6 — Trend employment level (au_pac.mod:2362)
**Live:** `ln_N_star = ln_N_star(-1) + dln_n_star_bar + g_pop;`
$$\ln N^{star}_t = \ln N^{star}_{t-1} + \Delta\ln N^{*,bar}_t + g_{pop}$$
The natural/trend employment level, I(1), trends at `g_pop`. Cumulates the trend-employment growth.

### E7 — Observable employment (au_pac.mod:2365)
**Live:** `ln_N = ln_N_star + ln_n_level;`
$$\ln N_t = \ln N^{star}_t + \ln n^{level}_t$$
Observable = trend (supply-pinned) + cycle. The clean trend/cycle split that the population fix relies on.

### E8 — Trend-employment (headcount) growth (au_pac.mod:2477)
**Live:** `dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star - lambda_hyst*sigma_ces*rw_gap;`
$$\Delta\ln N^{*,bar}_t = \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t - \lambda_{hyst}\sigma_{CES}\,rw\_gap_t$$
**Trend HEADCOUNT growth = labour-force × (1−u*):** population + NAIRU employment-rate + participation
(all **extensive** margins). Hours `dln_h_star` is **excluded** (intensive — no headcount). The CES
real-wage-gap leg is gated OFF (`lambda_hyst=0`, LR-neutral). This is the EMPLOYMENT-TREND FIX
(2026-06-23): trend employment is labour SUPPLY, not output-inverted.

### E9 — Unemployment gap (au_pac.mod:2456)
**Live:** `u_gap = -ln_n_level + phi_lfp * lfp_gap;`
$$\tilde u_t = -\ln n^{level}_t + \phi_{lfp}\,lfp^{gap}_t$$
FR-BDF labour-accounting identity (no Okun short-cut): the unemployment gap is the negative of the
cyclical employment level, plus a small participation (discouraged-worker) re-activation `phi_lfp`.
Because the NAIRU is now in `ln_N_star`, this `u_gap` already IS the `(u−u*)` slack.

### E10 — Trend NAIRU (au_pac.mod:2484)
**Live:** `u_star_gap = rho_ustar * u_star_gap(-1) + eps_ustar;`
$$u^{*,gap}_t = \rho_{ustar}\,u^{*,gap}_{t-1} + \varepsilon^{ustar}_t$$
Exogenous, stationary (`rho_ustar<1`) NAIRU-rate deviation (pp). Enters effective labour supply via
`dln_emprate` (below). Not in the belief VAR → no h_pac regen.

### E11 — Employment-rate margin from NAIRU (au_pac.mod:2494)
**Live:** `dln_emprate = -(u_star_gap - u_star_gap(-1)) / (100 - u_star_ss);`
$$\Delta\ln(1-u^*)_t = -\frac{u^{*,gap}_t - u^{*,gap}_{t-1}}{100 - u_{ss}^*}$$
Log-linearised growth of the employment-rate factor `(1−u*)`. The `(100 − u_star_ss)=95.5` denominator
is the SS employment-rate base, so a 1pp NAIRU cut is a +1.047% employment-rate rise. **This is the
single threading object** that puts the NAIRU into labour supply (commit 849f8ea), replacing the
retired additive `kappa_unm` shifter and the wage-Phillips `kappa_w·u_star` leg.

### E12 — Trend hours growth (au_pac.mod:2501)
**Live:** `dln_h_star = h_star_gap - h_star_gap(-1);`
$$\Delta\ln h^*_t = h^{*,gap}_t - h^{*,gap}_{t-1}$$
Growth of trend hours-per-worker. INTENSIVE margin: moves the labour input (potential + capital) but
NOT headcount — threaded into `ln_N_eff`/`ln_Leff_cyc`/sector potentials, NOT `dln_n_star_bar`.

### E13 — Trend participation growth (au_pac.mod:2508)
**Live:** `dln_lfp_star = lfp_star_gap - lfp_star_gap(-1);`
$$\Delta\ln lfp^*_t = lfp^{*,gap}_t - lfp^{*,gap}_{t-1}$$
Growth of the trend participation rate. EXTENSIVE margin: changes the labour FORCE, so it moves BOTH
the labour input AND headcount → threaded everywhere `dln_emprate` is, incl. `dln_n_star_bar`.

### E14 — Exogenous trend states (au_pac.mod:3151, 3158)
**Live:** `h_star_gap = rho_hstar * h_star_gap(-1) + eps_hstar;`
**Live:** `lfp_star_gap = rho_lfpstar * lfp_star_gap(-1) + eps_lfpstar;`
$$h^{*,gap}_t = \rho_{hstar}h^{*,gap}_{t-1}+\varepsilon^{hstar}_t,\qquad lfp^{*,gap}_t = \rho_{lfpstar}lfp^{*,gap}_{t-1}+\varepsilon^{lfpstar}_t$$
Exogenous slow-moving structural trends (mirror `u_star_gap`).

### E15 — Cyclical participation gap (au_pac.mod:2516)
**Live:** `lfp_gap = rho_lfp * lfp_gap(-1) + alpha_lfp_u * u_gap(-1) + eps_lfp;`
$$lfp^{gap}_t = \rho_{lfp}\,lfp^{gap}_{t-1} + \alpha_{lfp,u}\,\tilde u_{t-1} + \varepsilon^{lfp}_t$$
Discouraged-worker feedback: a higher unemployment gap pulls participation down (`alpha_lfp_u<0`).
Feeds the live `u_gap` (weight `phi_lfp`) and the report-only `u_meas_rep`.

### E16 — Cyclical hours gap (au_pac.mod:2521)
**Live:** `h_gap = rho_h*h_gap(-1) + alpha_h_y*yhat_au(-1) - lambda_h*(h_gap(-1) - h_star_gap(-1)) + eps_h;`
$$h^{gap}_t = \rho_h\,h^{gap}_{t-1} + \alpha_{h,y}\,\hat y^{au}_{t-1} - \lambda_h(h^{gap}_{t-1}-h^{*,gap}_{t-1}) + \varepsilon^h_t$$
Labour hoarding: hours respond to the lagged output gap and error-correct to the trend-hours target.
Driven leaf (reporting).

### E17 — Reporting NAIRU and measured-u (au_pac.mod:2511, 2526)
**Live:** `nairu_rep = u_star_ss + u_star_gap;`  `u_meas_rep = 100 * (-ln_n_level + lfp_gap);`
$$\text{nairu\_rep}_t = u^*_{ss}+u^{*,gap}_t,\qquad u^{meas,rep}_t = 100(-\ln n^{level}_t + lfp^{gap}_t)$$
Report-only: time-varying NAIRU level (pp) and participation-adjusted measured-u gap (pp).

### E18 — CES labour-input level (au_pac.mod:2209)
**Live:** `ln_N_eff = ln_N_eff(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y;`
$$\ln N^{eff}_t = \ln N^{eff}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t + \Delta\ln h^*_t + g_y$$
The CES labour-input LEVEL = population × participation × hours × (1−u*). All FOUR supply margins move
potential output (paired with `ln_QN_nm`). Trends at `g_y`.

### E19 — Effective-labour-supply anchor (au_pac.mod:2230)
**Live:** `ln_Leff_cyc = ln_Leff_cyc(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN;`
$$\ln L^{eff,cyc}_t = \ln L^{eff,cyc}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t + \Delta\ln h^*_t + \Delta\ln\lambda^N_t$$
The de-drifted effective-labour-supply anchor (= `ln_N_eff` margins plus labour-augmenting tech `λN`).
Drives the investment target `ib_hat` (capital) and the mining/dwellings potential. Bit-identical
ex-supply-shock (all margins 0).

### E20 — Population trend (au_pac.mod:3027)
**Live:** `dln_pop_bar = rho_pop * dln_pop_bar(-1) + eps_pop_bar;`
$$\Delta\ln\overline{pop}_t = \rho_{pop}\,\Delta\ln\overline{pop}_{t-1}+\varepsilon^{pop}_t$$
Exogenous working-age-population trend growth (deviation from `g_pop`). Threaded into every labour-supply
object (E8, E18, E19, sector potentials/employment) for the **population-coherence** property.

### E21 — Sector employment legs (au_pac.mod:2178, 2254, 2269)
**Live (mining):** `ln_N_m = ln_N_m(-1) + n_q_m*(dln_Q_m - g_qm - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star) + a3_nem*(dln_ib_m - dln_k_m);`
**Live (public):** `ln_N_nmk = ln_N_nmk(-1) + n_q_nmk*(dln_Q_nmk - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star) + (1-n_q_nmk)*nmk_trend;`
**Live (farm):** `ln_N_ag = ln_N_ag(-1) + n_q_ag*(dln_Q_ag - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star);`
$$\ln N^{j}_t = \ln N^{j}_{t-1} + n_{q,j}\big(\Delta\ln Q^{j}_t - g_j - \Delta\ln\lambda^N_t - \text{(full labour-supply trend)}_t\big)\;[+\,\text{leg-specific}]$$
Thin, output-derived **cyclical leaves** (no PAC). Each nets out the FULL labour-supply trend
(λN + pop + (1−u*) + lfp + hours) so the leaf → 0 for any trend shock (trend sector headcount is in
`ln_N_star`). Mining adds the NEMIN build-phase accelerator `a3_nem·(Δln I_m − Δln K_m)`; public adds
the NDIS/care-economy trend top-up.

### E22 — Reporting non-farm productivity (au_pac.mod:2885, 2887)
**Live:** `ln_N_nonfarm = ln_N - share_n_ag*ln_N_ag;`  `dln_prod_nf = (ln_Q_nonfarm-ln_Q_nonfarm(-1)) - (ln_N_nonfarm-ln_N_nonfarm(-1));`
Report-only non-farm employment and labour-productivity growth.

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `b0_n` | 0.4798 | employment ECM speed (n*−n) | **ESTIMATED** t=12.84, N=124, R²=0.86 | au_pac.mod:3602; results_employment.txt:7 |
| `b1_n` | 0.2506 | Δn lag-1 momentum | **ESTIMATED** t=4.41 | au_pac.mod:3603; results_employment.txt:8 |
| `b2_n` | −0.0048 | Δn lag-2 | **ESTIMATED** t=−0.13 (insig) | au_pac.mod:988; results_employment.txt:9 |
| `b3_n` | 0.0201 | Δn lag-3 | **ESTIMATED** t=0.54 (insig) | au_pac.mod:989; results_employment.txt:10 |
| `b4_n` | 0 | Δn lag-4 | IMPOSED 0 (wp1044 depth-3) | au_pac.mod:990 |
| `b5_n` | −0.0231 | contemp `yhat_nm` accelerator | **ESTIMATED** t=−0.99 (insig) | au_pac.mod:3604; results_employment.txt:11 |
| `rho_n_aux` | 0.743 | `n_hat` aux persistence | ESTIMATED (aux VAR, rho≈0.926 base) | au_pac.mod:3635 |
| `a_n_y` | 0.257 | `n_hat`/`pv_n_aux` output loading = (1−ρ)·1.0 | IMPOSED unit output elasticity | au_pac.mod:3636 |
| `a_n_i` | 0.0 | `n_hat` rate loading | CALIBRATED 0 | au_pac.mod:3637 |
| `a_n_pi` | 0.0 | `n_hat` inflation loading | CALIBRATED 0 | au_pac.mod:3638 |
| `a_n_u` | 0.0 | `n_hat` u_gap loading | CALIBRATED 0 (tautological w/ u_gap=−ln_n) | au_pac.mod:3639 |
| `a_n_pop` | 1 | `n_hat` population-growth loading | IMPOSED unit | au_pac.mod:987 |
| `beta_pac` | 0.98 | PAC discount factor | IMPOSED/CALIBRATED | au_pac.mod:1511 |
| `share_n_nm` | 0.98 | non-mining-market employment share | CALIBRATED (ABS Labour Account) | au_pac.mod:1364 |
| `share_n_m` | 0.02 | mining employment share | CALIBRATED | au_pac.mod:1365 |
| `share_n_nmk` | 0.31 | non-market public employment share | CALIBRATED (ABS Labour Account) | au_pac.mod:1367 |
| `share_n_ag` | 0.026 | agriculture employment share | CALIBRATED (ABS Labour Account) | au_pac.mod:1366 |
| `n_q_m` | 0.2414 | mining VA→employment elasticity | **ESTIMATED** t=2.07 | au_pac.mod:1368; results_mining_employment.txt |
| `a3_nem` | 0.1762 | mining build-phase accelerator | ESTIMATED (NEMIN) | au_pac.mod:1369 |
| `n_q_nmk` | 0.2538 | public VA→employment elasticity | ESTIMATED | au_pac.mod:1370; results_nmk_employment.txt |
| `n_q_ag` | 0.25 | farm Leontief loading | CALIBRATED | au_pac.mod:1390 |
| `rho_ustar` | 0.97 | trend-NAIRU persistence | CALIBRATED near-I(1) (HP-trend AR(1)=0.973) | au_pac.mod:1140; results_okun_nairu.txt:4 |
| `u_star_ss` | 4.5 | report-only NAIRU level (pp) | CALIBRATED (RBA ~4.5) | au_pac.mod:1143 |
| `rho_lfp` | 0.85 | participation-gap persistence | CALIBRATED (trend/COVID-dominated) | au_pac.mod:1144; estimate_lfp_hours.m |
| `alpha_lfp_u` | −0.15 | discouraged-worker feedback | CALIBRATED (RBA/Treasury anchor) | au_pac.mod:1145; estimate_lfp_hours.m |
| `rho_h` | 0.70 | hours-gap persistence | CALIBRATED | au_pac.mod:1146 |
| `alpha_h_y` | 0.50 | labour-hoarding accelerator | CALIBRATED | au_pac.mod:1147 |
| `phi_lfp` | 0.50 | participation→live u_gap | CALIBRATED (W3.2; AU feedback weak) | au_pac.mod:1716 |
| `lambda_h` | 0.10 | hours-gap EC to trend | CALIBRATED (report-only) | au_pac.mod:1713 |
| `rho_hstar` | 0.90 | trend-hours persistence | CALIBRATED (mirror u_star_gap) | au_pac.mod:1714 |
| `rho_lfpstar` | 0.97 | trend-participation persistence | CALIBRATED (mirror u_star_gap) | au_pac.mod:1715 |
| `rho_pop` | 0.95 | population-trend persistence | CALIBRATED | au_pac.mod:3703 |
| `lambda_hyst` | 0 | LR-neutrality switch (real-wage leg) | IMPOSED 0 (do NOT restore) | au_pac.mod:1428 |
| `sigma_ces` | 0.5366 | CES elasticity (in gated leg) | ESTIMATED | au_pac.mod:1310 |
| `g_pop` | 0.35 | BGP population growth (%/q) | CALIBRATED | au_pac.mod:1119 |
| `g_y` | 0.75 | BGP output growth = g_prod+g_pop | derived | au_pac.mod:1121 |

**RETIRED:** `kappa_unm` (the additive NAIRU→potential shifter, =1−α_nm=0.65) — REMOVED 2026-06-24,
replaced by the `(1−u*)` employment-rate margin `dln_emprate` (au_pac.mod:1141). The wage-Phillips
`+kappa_w·(u_star_gap/100)` NAIRU leg was removed in the SAME commit (au_pac.mod:2467).
**SUPERSEDED-IN-STRUCTURE:** `okun_coeff=-0.13` (au_pac.mod:1139) and `rho_u_gap=0.946` (au_pac.mod:1157)
are NO longer the structural `u_gap` (that is now E9); they survive ONLY inside the belief-VAR
companion `b_u_gap` (au_pac.mod:1770).

## Shocks (name | what it perturbs | std)

| Name | Perturbs | std | Source |
|------|----------|-----|--------|
| `eps_n_nm` | non-mining employment PAC residual | 0.004852 (fraction) | au_pac.mod:3817 |
| `eps_var_n` | `n_hat` aux-VAR innovation | (belief-companion; small) | au_pac.mod:1870 |
| `eps_ustar` | trend-NAIRU innovation | 0.1 (pp, calibrated) | au_pac.mod:3811 |
| `eps_lfp` | cyclical participation-gap | 0.001 (fraction, calibrated) | au_pac.mod:3812 |
| `eps_h` | cyclical hours-gap | 0.005 (fraction, calibrated) | au_pac.mod:3813 |
| `eps_lfpstar` | trend-participation innovation | 0.0008 (fraction, calibrated) | au_pac.mod:3861 |
| `eps_hstar` | trend-hours innovation | 0.002 (fraction, calibrated) | au_pac.mod:3860 |
| `eps_pop_bar` | population-trend growth | 0.0005 (fraction, calibrated) | au_pac.mod:3863 |

`eps_ustar` uses `rho_ustar=0.97` so it is near-permanent for scenario use (the project routes
permanent NAIRU/population scenarios at ρ≈1). `eps_lfpstar`/`eps_hstar`/`eps_pop_bar` are all flagged
for a data-backed refresh from ABS 6202 (in-repo series labels unverified per `estimate_lfp_hours.m`).

## Reference-model counterpart

- **FR-BDF (wp736 §4.5 / wp1044 Eq 30):** the employment short-run PAC (E3) is the wp1044 form. AU
  differs on the ECM speed (`b0_n=0.48` vs France 0.07 — ~7× faster) and finds the deep Δn lags and
  contemp accelerator small/insignificant. The labour-accounting `u_gap = −ln_n` identity (E9) is
  FR-BDF §4.5.1 (ref confirmed in old-paper prose; primary PDF TBD). FR-BDF has an exogenous
  labour-force trend with no cyclical participation — AU adds the cyclical `lfp_gap`/`h_gap` and the
  four-margin effective supply.
- **PEER-B:** the explicit driver for the **supply-margin** architecture — industry labour grows with
  working-age population; the housing-land FF grows with population, the efficiency `λ` with labour
  efficiency. AU adopts this for the sector potentials and the dwellings land leg (E18/E19/E21).
- **PEER-A:** closest AU comparator; trend-participation = demographic QDEML + stochastic QTNLF, and a
  U−NAIRU wage Phillips. AU's `lfp_star_gap`/`u_star_gap`/`h_star_gap` exogenous-trend trio mirrors
  this decomposition; the wage Phillips now reads the labour-accounting `u_gap` (= u−u*).
- **ECB-BASE / ECB-MC:** potential reads ACTUAL capital and trend labour (confirmed; AUSPAC matches);
  these models do not separately carve NAIRU into a `(1−u*)` employment-rate growth term the way E11
  does — AU's `dln_emprate` threading is a bespoke device to keep the NAIRU effect a CES labour-input
  move rather than an additive potential shifter.

## Staleness vs old paper (§4.4.1–4.4.3, lines ~836–943)

1. **NAIRU treatment is WRONG in the old paper.** Old §4.4.1 (l.821, l.829) says `kappa_w=34.32` and
   the NAIRU enters the wage slack as `+kappa_w·(u_star_gap/100)`. This leg was **REMOVED** (commit
   849f8ea, au_pac.mod:2467). The live `kappa_w=24.5` (au_pac.mod:1138), applied to `pv_u_gap`, and the
   NAIRU now enters via the `(1−u*)` employment-rate margin `dln_emprate` (E11) into effective labour
   supply. The additive `kappa_unm` potential shifter is also retired. **None of E10–E11 exist in the
   old paper.**

2. **The trend-employment growth equation is WRONG.** Old §4.4.2 (l.858) writes
   `Δln N*_bar = Δŷ − ΔTFP/(1−α_K) − λ_hyst·σ·rw_gap + Δln pop`. The LIVE form (E8) is
   `dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star − λ_hyst·σ·rw_gap` — i.e. trend
   employment is labour SUPPLY (pop × partrate × (1−u*)), with NO output-inversion (`Δŷ`) and NO TFP
   term (EMPLOYMENT-TREND FIX 2026-06-23). The participation and NAIRU margins (`dln_lfp_star`,
   `dln_emprate`) are entirely new.

3. **The effective-labour-supply architecture is MISSING.** The old paper has no `ln_N_eff`,
   `ln_Leff_cyc`, `dln_emprate`, `dln_lfp_star`, `dln_h_star`, `lfp_star_gap`, or `h_star_gap` — the
   entire four-margin (population/NAIRU/participation/hours) supply block (E11–E14, E18–E19) post-dates
   the paper (commits 213544b, 849f8ea, 213544b/Tier P/H). The whole "+1% population → GDP 1:1,
   employment double-count fixed" coherence story (E2 population-double-count fix, E7 split) is absent.

Additional smaller staleness:
- `u_star_ss` is **4.5** live (au_pac.mod:1143), but `results_okun_nairu.txt` still says 6.0/6.04 and
  the old paper inherits the wage-Phillips NAIRU framing — the writeback note in that results file is
  stale (it still mentions `kappa_unm=0.65` and `kappa_w STAYS 34.32`).
- Old §4.4.2 says the employment PAC carries the demographic loading `+1.0·Δln pop(-1)` in the E-SAT
  auxiliary `n_hat`. That loading (`a_n_pop=1`) is still live, but the prior `(ln_Leff_cyc − ln_lambdaN)`
  population-LEVEL term in `n_hat` was DROPPED (population-double-count fix) — the old prose's framing
  of `n_hat` as carrying labour supply is now wrong; `n_hat` is purely cyclical.
- `results_employment.txt` shows N=124, R²=0.86 — these (and Table 4.4.2) remain accurate for the PAC
  coefficients; the staleness is the surrounding NAIRU/trend prose, not the PAC table.

## Reusable framing (old-paper prose worth keeping)

- The **Okun-shortcut critique** (l.844–847): the earlier `ũ = ρ_u·ũ + okun·ŷ` form implied an
  implausible LR Okun multiplier ≈−2.4; per wp736 §4.4 eq (47) the Okun relation is retained only as
  an E-SAT auxiliary, not the structural gap. Still true and worth keeping (now living in `b_u_gap`).
- The **employment-PAC fit narrative** (l.895–905): best in-sample fit of the surviving PAC blocks
  (R²=0.86), `b0_n=0.48` ≈7× France's, deep lags insignificant. Table 4.4.2 numbers are still correct.
- The **sector-composite framing** (l.916–943): the four-way composite with thin no-PAC legs, mining
  capital-intensity (`n_q_m=0.24`, t=2.07), the NEMIN accelerator, and the two-speed wage-satellite
  test (`kappa_spill` nil at 2% mining share) are all still accurate. Keep.
- The **non-farm pivot / acyclical-weather** framing (l.565) for how agriculture carves cleanly out of
  the cyclical trend.
- The wage-Phillips **structural-sign and RBA-literature anchoring** (Cassidy & Doyle 2018; Bishop &
  Cassidy 2017) — keep the citations, update the coefficient to `kappa_w=24.5` and the slack-into-
  labour-supply mechanism.
