# Housing: dwellings industry, prices, investment, wealth, debt, stamp duty, turnover

> Provenance spec for the AU-PAC working-paper rewrite. Every equation is transcribed
> verbatim from `dynare/au_pac.mod` (live) and every number is cited to `au_pac.mod:line`
> or a `data/pac_blocks/results_*.txt`. Last verified against the live file 2026-06-28.
> This is the block that changed the most since the 2026-06-19 paper alignment (commits
> cbeb1f1, eb7a57d, 35dff56, 4969fdb plus the Tobin-Q accelerator and the SA-data
> housing-inv re-estimate).

## Purpose and role in the model

Australia's housing economy is split across five distinct mechanisms that this block ties
together:

1. **Dwellings quasi-industry** — ownership-of-dwellings value added produced by a
   "Production-of-Rent" capacity ratchet ($\ln QN_{dw}=\kappa_{qh}\ln K_{dw}+\text{land}$,
   $\kappa_{qh}\approx0.95$), one of the five GVA branches of potential output (weight
   $w^{QN}_{dw}=0.0928$). Recursive/report-only: feeds `ln_QN_recon`/`ln_Q` and the CPI
   rent leg, not the gap dynamics directly.
2. **House prices** — `dln_ph`/`ph_gap`: an estimated error-correcting law with real-rate
   forcing, momentum, population-pressure ($hd\_gap$), reverting to a fundamentals trend
   `ph_eq` that now capitalises stamp duty ($-\theta_{stamp}\tau_{stamp}$) and a slow real
   user-cost trend.
3. **Housing investment** — `ih_hat` (FR-BDF target) + `ln_ih_level` (2nd-order PAC) with a
   Tobin-Q price-to-cost term, adaptive capital gains, population pass-through; plus the
   `pi_ih` housing-investment deflator ECM (FX inheritance via $p^{M,level}$).
4. **Housing wealth → consumption** — `wealth_gap` (housing $ph\_gap$ NET of mortgage debt
   $d2y\_gap$ + financial) entering the consumption LR target via the housing-wealth MPC
   $a_{c,w}$.
5. **Credit/transaction block** — endogenous mortgage **leverage** $d2y\_gap$, household
   **debt-service** $DSR\_gap$ (cash-flow channel into consumption), **turnover** $to\_gap$
   (the sole price→leverage route), **ownership-transfer costs** (OTC, $\xi_{iotc}=0.32$),
   and the **stamp-duty** policy lever $\tau_{stamp}$ with its capitalisation channel.

Most of the dwellings-industry, house-price and credit machinery is wired **report-only /
near-bit-identical** for the headline monetary IRF; the load-bearing live channels are
(a) housing investment into GDP-E, (b) wealth/DSR into consumption, and (c) the CPI rent
leg. The block is built for housing/debt-cycle and policy (stamp-duty, leverage) scenarios.

## Variables (name | meaning | units class)

Units class: **fraction-x100** = log-deviation/ratio carried as a fraction (×100 to read as
%); **percent-x1** = already in percent or pp; **level** = trending log accumulator.

| Variable | Meaning | Units class | Decl. line |
|----------|---------|-------------|-----------|
| `dln_ph` | real house-price growth (q/q) | fraction-x100 | au_pac.mod:72 |
| `ph_gap` | real house-price gap (RW accumulator of `dln_ph`) | fraction-x100 | au_pac.mod:236 |
| `ph_eq` | house-price fundamentals target (trend) | fraction-x100 | au_pac.mod:1733 |
| `uc_h_gap` | composite real housing user-cost gap | fraction (x1) | au_pac.mod:1733 |
| `uc_trend` | slow-reverting trend real user cost | fraction (x1) | au_pac.mod:1734 |
| `tau_prop_gap` | property/land-tax RATE gap | fraction (x1) | au_pac.mod:1733 |
| `hd_gap` | dwellings-per-capita demand-pressure gap (≈ inverse vacancy) | fraction-x100 | au_pac.mod:207 |
| `dln_k_dw` | dwelling-capital growth gap | fraction-x100 | au_pac.mod:205 |
| `ln_K_dw` | dwelling capital stock (trending I(1)) | level | au_pac.mod:206 |
| `ln_QN_dw` | ownership-of-dwellings potential VA | level | au_pac.mod:130 |
| `dln_y_star_dw` / `_rep` | dwellings potential growth (+ land leg) | fraction-x100 | au_pac.mod:82 |
| `pi_Q_dw` | dwelling-services (rent) VA-deflator inflation | percent-x1 (%/q) | au_pac.mod:209 |
| `p_Qdw_level` | rent-deflator level accumulator | percent-x1 | au_pac.mod:210 |
| `ln_Q_dw` | realised dwelling-services VA | level | au_pac.mod:211 |
| `yhat_dw_gap` | realised dwelling utilisation gap | fraction-x100 | au_pac.mod:136 |
| `ih_hat` | housing-investment realised target (E-SAT aux) | fraction-x100 | au_pac.mod:112 |
| `ln_ih_level` | housing-investment level accumulator | level | au_pac.mod:214 |
| `ln_IH` | real housing investment (report) | level | au_pac.mod:117 |
| `ln_IHN` | nominal housing investment | level | au_pac.mod:1643 |
| `pi_ih` | housing-investment deflator inflation | percent-x1 (%/q) | au_pac.mod:279 |
| `p_IH_level` / `p_IH_star_level` | housing-inv deflator level / LR target | percent-x1 | au_pac.mod:290/291 |
| `wealth_gap` | composite NET household wealth gap | fraction-x100 | au_pac.mod:264 |
| `fwstock_gap` | financial-wealth stock gap | fraction-x100 | au_pac.mod:263 |
| `tau_stamp_gap` | stamp-duty rate gap (policy lever) | fraction (x1) | au_pac.mod:256 |
| `to_gap` | housing-turnover (transactions) gap | fraction-x100 | au_pac.mod:259 |
| `d2y_gap` | household mortgage debt-to-income (leverage) gap | fraction/pp | au_pac.mod:258 |
| `DSR_gap` | household debt-service-ratio gap | percent-x1 (pp) | au_pac.mod:257 |
| `dep_inc_gap` | household deposit interest-income gap (asset side) | percent-x1 (pp) | au_pac.mod:1736 |

## Equations (live transcription → LaTeX → plain-English)

### E1. Dwellings potential VA (Production-of-Rent) — `ln_QN_dw` (au_pac.mod:2273)

Live:
```
ln_QN_dw  = kappa_qh * ln_K_dw(-1) + (1 - kappa_qh) * (ln_pot_trend + ln_Leff_cyc) + kappa_qh * g_y;
```
$$\ln QN^{dw}_t = \kappa_{qh}\,\ln K^{dw}_{t-1} + (1-\kappa_{qh})\,(\ln pot\_trend_t + \ln Leff^{cyc}_t) + \kappa_{qh}\,g_y$$
Dwelling-services capacity is the PEER-A "Production of Rent": a $\kappa_{qh}\!\approx\!1$
elasticity to the actual dwelling capital stock plus a $(1-\kappa_{qh})$ housing-LAND leg
that grows with effective labour SUPPLY (`ln_Leff_cyc` = pop × participation × hours ×
$(1{-}u^*)$ × $\lambda_N$), so dwellings VA scales 1:1 under a uniform productivity, popula-
tion, or NAIRU gain (PEER-B land-efficiency architecture). Bit-identical ex-pop/TFP shocks.

### E2. Dwelling capital accumulator — `dln_k_dw` / `ln_K_dw` (au_pac.mod:2278, 2280)

Live:
```
dln_k_dw = (1 - delta_h - g_y/100) * dln_k_dw(-1) + (delta_h + g_y/100) * (dln_ih - g_ih);
ln_K_dw  = ln_K_dw(-1) + dln_k_dw + g_y;
```
$$\Delta k^{dw}_t = (1-\delta_h-\tfrac{g_y}{100})\,\Delta k^{dw}_{t-1} + (\delta_h+\tfrac{g_y}{100})\,(\Delta\ln I^H_t - g_{ih});\qquad \ln K^{dw}_t=\ln K^{dw}_{t-1}+\Delta k^{dw}_t+g_y$$
Perpetual-inventory dwelling stock with BGP I/K loading $\delta_h+g$; residential construc-
tion (`dln_ih`) accumulates into the stock that the rent capacity reads. Report-only.

### E3. Housing demand pressure — `hd_gap` (au_pac.mod:2284)

Live:
```
hd_gap = rho_hd * hd_gap(-1) + (dln_pop_bar - dln_k_dw);
```
$$hd^{gap}_t = \rho_{hd}\,hd^{gap}_{t-1} + (\Delta\ln\overline{pop}_t - \Delta k^{dw}_t)$$
Mean-reverting dwellings-per-capita shortage gap: population growth outrunning the dwelling
stock raises pressure (≈ inverse vacancy). Feeds house prices via $\alpha_{ph,hd}$, closing
the single price→construction→stock negative-feedback loop.

### E4. Rent deflator and CPI rent leg — `pi_Q_dw` (au_pac.mod:2290), `pi_au` (au_pac.mod:1956)

Live:
```
pi_Q_dw = rho_pdw * pi_Q_dw(-1) + phi_w_pdw * pi_w_gap + eps_pdw;
pi_au = ... + w_cpi_rent * (pibar_au + pi_Q_dw) + ...;
```
$$\pi^{Q}_{dw,t} = \rho_{pdw}\,\pi^{Q}_{dw,t-1} + \phi_{w,pdw}\,\widetilde{\pi^w}_t + \varepsilon^{pdw}_t$$
Rent inflation is a cost-plus pass-through of the wage gap; it enters headline CPI with the
basket weight $w_{cpi,rent}=0.065$. This is one of the few **live** dwelling channels (rent
→ CPI → policy).

### E5. House-price growth — `dln_ph` / `ph_gap` (au_pac.mod:2928, 2933)

Live:
```
dln_ph = rho_ph * dln_ph(-1) + alpha_ph_y * yhat_au(-1) + alpha_ph_r * ((i_gap(-1) - pi_au_gap(-1)) / 100) - lambda_ph * (ph_gap(-1) - ph_eq(-1)) + alpha_ph_hd * hd_gap(-1) + eps_ph;
ph_gap = ph_gap(-1) + dln_ph;
```
$$\Delta\ln P^H_t = \rho_{ph}\Delta\ln P^H_{t-1} + \alpha_{ph,y}\hat y^{au}_{t-1} + \alpha_{ph,r}\frac{\tilde\imath_{t-1}-\tilde\pi^{au}_{t-1}}{100} - \lambda_{ph}(ph^{gap}_{t-1}-ph^{eq}_{t-1}) + \alpha_{ph,hd}\,hd^{gap}_{t-1} + \varepsilon^{ph}_t$$
Real house prices are momentum + real-rate forcing + population-pressure, error-correcting
to the fundamentals trend `ph_eq`. $\alpha_{ph,y}=0$ is a standing BK exception (closes a
$ph\_gap\!\to\!ih\!\to\!yhat\!\to\!dln\_ph$ loop). The explicit `/100` is the dimensional
seam fix (the rate gap is percent-class, `dln_ph` fraction-class).

### E6. House-price fundamentals target — `ph_eq` (au_pac.mod:3138)

Live:
```
ph_eq = beta_phy * (wt_H_real_gap(-1) + tr_H_real_gap(-1) + prop_H_real_gap(-1)) + beta_phuc * uc_h_gap(-1) + beta_rent_ph * p_Qdw_level(-1) - theta_uc * uc_trend(-1) - theta_stamp * tau_stamp_gap(-1);
```
$$ph^{eq}_t = \beta_{phy}\big(\widehat{wt}^H+\widehat{tr}^H+\widehat{prop}^H\big)_{t-1} + \beta_{phuc}\,uc^h_{gap,t-1} + \beta_{rent,ph}\,p^{Qdw}_{t-1} - \theta_{uc}\,uc^{trend}_{t-1} - \theta_{stamp}\,\tau^{stamp}_{gap,t-1}$$
The reverting price target. Cyclical income/user-cost legs ($\beta_{phy}=\beta_{phuc}=0$)
and rent capitalisation ($\beta_{rent,ph}=0$) are RETIRED (not AU-identified / BK-unsafe).
The two live levels loadings are the slow real-user-cost trend ($-\theta_{uc}\,uc\_trend$:
falling trend real rate → higher price-rent ratio) and the **stamp-duty capitalisation**
($-\theta_{stamp}\,\tau_{stamp}$: +1pp stamp duty → ~2% lower price target; ECB user-cost-
of-ownership route, commit 35dff56).

### E7. Composite user cost / property tax / user-cost trend (au_pac.mod:3130, 3134, 3143)

Live:
```
uc_h_gap = (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) / 100 - pi_au_gap / 100 + tau_prop_gap - c_eg_h * dln_ph(-1);
tau_prop_gap = rho_tau_prop * tau_prop_gap(-1) + eps_tau_prop;
uc_trend = rho_uc_tr * uc_trend(-1) + (1 - rho_uc_tr) * ((i_gap(-1) - pi_au_gap(-1)) / 100) + eps_uc_tr;
```
$$uc^h_{gap}=\tfrac{i^{LH}-i^{LH}_{ss}}{100}-\tfrac{\tilde\pi^{au}}{100}+\tau^{prop}_{gap}-c^{eg}_h\Delta\ln P^H_{-1};\quad uc^{trend}_t=\rho_{uc,tr}uc^{trend}_{t-1}+(1-\rho_{uc,tr})\tfrac{\tilde\imath-\tilde\pi^{au}}{100}$$
Composite real cost of housing ownership = mortgage-rate gap − expected inflation + property
tax − expected capital gain. `uc_trend` is its slow accumulator feeding `ph_eq`.

### E8. Housing-investment target — `ih_hat` (au_pac.mod:1851)

Live:
```
ih_hat = rho_ih_aux*ih_hat(-1)+ln_Leff_cyc(-1)*a_ih_y+(i_gap(-1)/100)*a_ih_i+(pi_au_gap(-1)/100)*a_ih_pi+u_gap(-1)*a_ih_u+a_ih_uc*uc_h_gap(-1)+eps_var_ih;
```
$$\widehat{ih}_t = \rho_{ih,aux}\widehat{ih}_{t-1} + a_{ih,y}\ln Leff^{cyc}_{t-1} + a_{ih,i}\tfrac{\tilde\imath_{t-1}}{100} + a_{ih,\pi}\tfrac{\tilde\pi^{au}_{t-1}}{100} + a_{ih,u}\tilde u_{t-1} + a_{ih,uc}uc^h_{gap,t-1} + \varepsilon^{var,ih}_t$$
The realised E-SAT housing-investment target. FR-BDF fix: the income leg reads the EXOGENOUS
effective-labour trend `ln_Leff_cyc` (unit elasticity $a_{ih,y}=1-\rho_{ih,aux}$), NOT the
capital-inclusive aggregate potential — so housing investment does not chase its own dwelling
capital (the +1.43 overshoot). Real-rate pair $a_{ih,i}=-a_{ih,\pi}$ with explicit `/100`.

### E9. Housing-investment PAC and level law — `pac_expectation_pac_ih` / `ln_ih_level` (au_pac.mod:1840, 1845)

Live (production REGIME≠1):
```
pac_expectation_pac_ih = kappa_pac_ih*(ln_Leff_cyc(-1) - ih_hat(-1));
diff(ln_ih_level) = b0_ih*(ih_hat(-1)-ln_ih_level(-1))+b1_ih*diff(ln_ih_level(-1))+b2_ih*diff(ln_ih_level(-2))+pac_expectation_pac_ih+yhat_au*b3_ih+b_ph_ih*(ph_gap(-1)-(p_IH_level(-1)-p_C_level(-1))/100)+c_eg*dln_ph(-1)+kappa_ih_pop*dln_pop_bar+eps_ih;
```
$$\Delta\ln I^{H}_t = b^{ih}_0(\widehat{ih}_{t-1}-\ln I^H_{t-1}) + b^{ih}_1\Delta\ln I^H_{t-1} + b^{ih}_2\Delta\ln I^H_{t-2} + \mathrm{PAC}^{ih}_t + b^{ih}_3\hat y^{au}_t + b^{ih}_{ph}\Big(ph^{gap}_{t-1}-\tfrac{p^{IH}_{t-1}-p^C_{t-1}}{100}\Big) + c_{eg}\Delta\ln P^H_{t-1} + \kappa_{ih,pop}\Delta\ln\overline{pop}_t + \varepsilon^{ih}_t$$
where the production PAC is the FR-BDF growth-neutral form $\mathrm{PAC}^{ih}=\kappa_{pac,ih}(\ln Leff^{cyc}_{t-1}-\widehat{ih}_{t-1})\to0$ in the LR (REGIME=1 uses the MCE-PAC
$\mathrm{PAC}^{ih}=(1-b^{ih}_0)\beta_{pac}\,\mathrm{PAC}^{ih}_{t+1}+b^{ih}_0(\widehat{ih}-\widehat{ih}_{-1})$).
2nd-order PAC with **Tobin-Q price-to-construction-cost** ($b^{ih}_{ph}$ on RPPI-vs-IPD
margin), **adaptive capital gains** ($c_{eg}$ on lagged real price growth), and **unit
population pass-through** ($\kappa_{ih,pop}\Delta\ln\overline{pop}$). $b^{ih}_2=0$.

### E10. Housing-investment deflator ECM — `pi_ih` / target (au_pac.mod:2803, 1981)

Live:
```
pi_ih = rho_pih * pi_ih(-1) + alpha_pih * piQ + beta_pih_m * pi_m + (1 - rho_pih - alpha_pih - beta_pih_m) * pibar_au + b_ECM_pih * (p_IH_star_level(-1) - p_IH_level(-1)) + eps_pih;
p_IH_star_level = omega_pih * pQ_level_nm + (1 - omega_pih) * p_M_level;
```
$$\pi^{IH}_t=\rho_{pih}\pi^{IH}_{t-1}+\alpha_{pih}\pi^Q_t+\beta_{pih,m}\pi^M_t+(1-\rho_{pih}-\alpha_{pih}-\beta_{pih,m})\bar\pi^{au}_t+b^{ECM}_{pih}(p^{IH*}_{t-1}-p^{IH}_{t-1})+\varepsilon^{pih}_t;\quad p^{IH*}_t=\omega_{pih}pQ^{nm}_t+(1-\omega_{pih})p^M_t$$
Dwelling-investment deflator error-correcting to a composite of the domestic VA price
($\omega_{pih}=0.96$, dwellings domestically produced) and the FX-bearing import-price level
($1-\omega_{pih}=0.04$) — so a permanent depreciation still passes through without re-pointing.
Report-only (`ln_IH` feeds no dynamics) → bit-identical for the gap manifold.

### E11. Stamp-duty lever and OTC — `tau_stamp_gap` (au_pac.mod:3049), OTC identity (comment au_pac.mod:3046)

Live:
```
tau_stamp_gap = rho_tau_stamp * tau_stamp_gap(-1) + eps_stamp;
```
$$\tau^{stamp}_{gap,t}=\rho_{\tau stamp}\,\tau^{stamp}_{gap,t-1}+\varepsilon^{stamp}_t$$
Pure exogenous policy lever (no automatic-stabiliser term, unlike GST/PAYG/CIT). Real OTC
rides on dwelling investment via the PEER-A template $iotc=\xi_{iotc}\ln I^H$ ($\xi_{iotc}=0.32$,
ABS 5206 A2304099V/A2304098T). Stamp duty reaches the economy two ways: capitalisation into
`ph_eq` (E6, $-\theta_{stamp}$) and the lock-in into turnover (E12, $-a_{to,stamp}$).

### E12. Housing turnover — `to_gap` (au_pac.mod:3056)

Live:
```
to_gap = rho_to * to_gap(-1) + a_to_ph * dln_ph(-1) - a_to_stamp * tau_stamp_gap(-1) - a_to_r * (i_gap(-1)/100) + eps_to;
```
$$to^{gap}_t=\rho_{to}\,to^{gap}_{t-1}+a_{to,ph}\Delta\ln P^H_{t-1}-a_{to,stamp}\tau^{stamp}_{gap,t-1}-a_{to,r}\tfrac{\tilde\imath_{t-1}}{100}+\varepsilon^{to}_t$$
Transactions rise with price momentum, fall with stamp duty (the AU **lock-in** effect) and
the policy rate (affordability). C2 unification (4969fdb): turnover is the SINGLE driver of
both new mortgage lending ($\to d2y$, E13) and ownership-transfer costs, so a stamp-duty
rise produces one coherent drop in {transactions, new debt, OTC}.

### E13. Mortgage leverage — `d2y_gap` (au_pac.mod:3066)

Live:
```
d2y_gap = rho_d2y * d2y_gap(-1) + a_d2y_to * to_gap(-1) + eps_d2y;
```
$$d2y^{gap}_t=\rho_{d2y}\,d2y^{gap}_{t-1}+a_{d2y,to}\,to^{gap}_{t-1}+\varepsilon^{d2y}_t$$
Endogenous debt-to-income gap. New lending = turnover × LTV, so leverage builds PRIMARILY
through turnover (C2): the direct price→leverage shortcut $\kappa_{d2y,ph}\,ph\_gap$ is
RETIRED (weak/detrend-fragile, LR=0.28). Mean-reverting → BK-safe. Feeds DSR (level effect)
and net wealth.

### E14. Debt-service ratio — `DSR_gap` (au_pac.mod:3071)

Live:
```
DSR_gap = rho_DSR * DSR_gap(-1) + (1 - rho_DSR) * d2y_ss * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + kappa_dsr_d2y * d2y_gap + eps_DSR;
```
$$DSR^{gap}_t=\rho_{DSR}DSR^{gap}_{t-1}+(1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t-i^{LH}_{ss})+\kappa_{dsr,d2y}\,d2y^{gap}_t+\varepsilon^{DSR}_t$$
Household debt-service-ratio gap driven by the mortgage-rate deviation (LR slope $d2y_{ss}=5.91$
pp per %/q = 4× annual debt/income) plus the endogenous-leverage LEVEL effect. The AU-specific
variable-rate cash-flow channel; feeds consumption (`dln_c_star_bar`, $\alpha_{DSR}$).

### E15. Composite NET wealth gap — `wealth_gap` (au_pac.mod:3105)

Live:
```
wealth_gap = rho_w * wealth_gap(-1) + (1 - rho_w) * (kappa_ph * ph_gap(-1) - kappa_debt * d2y_gap(-1) + kappa_fw * fwstock_gap(-1) + kappa_nfa * nfa_gdp(-1));
```
$$wealth^{gap}_t=\rho_w wealth^{gap}_{t-1}+(1-\rho_w)\big(\kappa_{ph}ph^{gap}_{t-1}-\kappa_{debt}d2y^{gap}_{t-1}+\kappa_{fw}fwstock^{gap}_{t-1}+\kappa_{nfa}nfa^{gdp}_{t-1}\big)$$
Total net household wealth = housing equity (gross house-price gap MINUS mortgage debt,
$-\kappa_{debt}d2y\_gap$, the NET-EQUITY term, eb7a57d) + financial + external (off). Enters
the LR consumption target `c_hat` via the housing-wealth MPC $a_{c,w}=0.05$. Debt-financed
booms raise net wealth less; a debt overhang reduces it.

### E16. DSR / deposit cash-flow into consumption — `dln_c_star_bar` (au_pac.mod:2554), `c_hat` (au_pac.mod:1814)

Live (relevant legs):
```
dln_c_star_bar = ... + alpha_DSR * ((DSR_gap - DSR_gap(-1)) / 100) + alpha_dep * ((dep_inc_gap - dep_inc_gap(-1)) / 100);
c_hat = ... + a_c_w*wealth_gap(-1) + ...;
```
The consumption trend target loads $\Delta DSR$ (borrower drain, $\alpha_{DSR}$) netted by
$\Delta$deposit-income (saver gain, $\alpha_{dep}$); the consumption LR target `c_hat` loads
the net wealth gap ($a_{c,w}$). These are the two live routes by which the housing/credit
block reaches GDP through consumption.

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `kappa_qh` | 0.95 | dwelling-VA elasticity to capital (Production-of-Rent) | ESTIMATED (growth-A 0.950 t=6.7 R²=0.578; levels 0.895 t=16.1) | au_pac.mod:1376; results_dwelling_supply.txt |
| `delta_h` | 0.00718 | quarterly dwelling depreciation | CALIBRATED (PIM inversion; annual 2.84%) | au_pac.mod:1375; results_dwelling_supply.txt |
| `w_qn_dw` / `w_pq_dw` | 0.0928 | dwellings GVA / VA-price weight | CALIBRATED (ABS national accounts) | au_pac.mod:1317, 1423 |
| `rho_pdw` | 0.6848 | rent-deflator persistence | ESTIMATED (t=11.22, N=121) | au_pac.mod:1377; results_rent_cpi.txt |
| `phi_w_pdw` | 0.0967 | wage→rent pass-through | ESTIMATED (t=3.32) | au_pac.mod:1378; results_rent_cpi.txt |
| `w_cpi_rent` | 0.065 | CPI rent basket weight | CALIBRATED (ABS 6401) | au_pac.mod:1379; results_rent_cpi.txt |
| `rho_dw` | 0.945 | dwelling util-gap persistence | ESTIMATED (0.9453, near-acyclical) | au_pac.mod:1380; results_dwelling_supply.txt |
| `psi_dw` | 0.0 | realized-dwelling-gap←ph_gap pass-through | CALIBRATED-OFF (decouples a near-unit-root chain; est 0.0119 t=1.8) | au_pac.mod:1381; results_dwelling_supply.txt |
| `beta_dw_c` | 0.0530 | consumption→dwellings demand link | CALIBRATED (bounded by acyclical evidence) | au_pac.mod:1382 |
| `rho_hd` | 0.7140 | hd_gap persistence | ESTIMATED (plain AR(1) writeback; model-form ~1) | au_pac.mod:1484; results_housing_demand_pressure.txt |
| `alpha_ph_hd` | 0.8547 | house-price ← demand pressure | ESTIMATED (t=2.21, jointly) | au_pac.mod:1485; results_housing_demand_pressure.txt |
| `rho_ph` | 0.5114 | dln_ph momentum | ESTIMATED (t=6.18) | au_pac.mod:1486; results_housing_demand_pressure.txt |
| `alpha_ph_y` | 0.0 | output-gap forcing on prices | IMPOSED-0 (BK exception) | au_pac.mod:1487 |
| `alpha_ph_r` | -0.8253 | real-rate forcing on prices | ESTIMATED (t=-2.85) | au_pac.mod:1489; results_housing_capgains.txt |
| `lambda_ph` | 0.1840 | house-price EC speed to trend | ESTIMATED (t=-4.29) | au_pac.mod:1490; results_houseprice_ecm.txt |
| `theta_uc` | 4.0 | user-cost-trend loading in ph_eq | CALIBRATED | au_pac.mod:1726 |
| `theta_stamp` | 2.0 | stamp-duty capitalisation in ph_eq (+1pp→~−2%) | CALIBRATED (capitalisation est.) | au_pac.mod:1727 |
| `rho_uc_tr` | 0.95 | trend real-user-cost persistence | CALIBRATED | au_pac.mod:1730 |
| `c_eg_h` | 0.5481 | expected-cap-gain in user cost (=c_eg) | ESTIMATED (t=2.53) | au_pac.mod:1707 |
| `beta_phy`,`beta_phuc`,`beta_rent_ph` | 0.0 | cyclical/rent ph_eq legs | RETIRED (not AU-identified / BK-unsafe) | au_pac.mod:1705,1706,1731 |
| `rho_ih_aux` | 0.699 | ih_hat persistence | ESTIMATED (90% CI [0.600,0.797]) | au_pac.mod:3674 |
| `a_ih_y` | 0.3010 | income leg (=1−ρ, unit elastic) | IMPOSED-theory-target | au_pac.mod:3676 |
| `a_ih_i`/`a_ih_pi` | -0.3132 / 0.3132 | real-rate pair (display, /100 in eq) | ESTIMATED | au_pac.mod:3677,3678 |
| `a_ih_u`,`a_ih_uc` | 0.0 | unemployment / user-cost-LEVEL legs | RETIRED (not identified) | au_pac.mod:3679, 1709 |
| `b0_ih` | 0.3165 | housing-inv ECM speed | ESTIMATED (t=4.15, N=70 SA-data) | au_pac.mod:3597; results_housing_inv.txt |
| `b1_ih` | 0.0684 | Δln IH lag | ESTIMATED (t=0.55, insig) | au_pac.mod:3598; results_housing_inv.txt |
| `b2_ih` | 0 | Δln IH lag-2 | IMPOSED-0 (not identified) | au_pac.mod:967 |
| `b3_ih` | 0.2179 | output-gap accelerator | ESTIMATED (t=0.70, insig) | au_pac.mod:3599; results_housing_inv.txt |
| `b_ph_ih` | 0.0778 | Tobin-Q price-to-cost | ESTIMATED (t=0.62 joint w/ c_eg) | au_pac.mod:1181; results_housing_tobinq.txt |
| `c_eg` | 0.5481 | adaptive capital gains | ESTIMATED (t=2.53) | au_pac.mod:1182; results_housing_capgains.txt |
| `kappa_ih_pop` | 1.0 | population→housing-inv pass-through | IMPOSED-theory-target (unit) | au_pac.mod:1495 |
| `kappa_pac_ih` | =0.179 (formula) | FR-BDF growth-neutral PAC gain | DERIVED from b0_ih,ρ,β_pac | au_pac.mod:3782 |
| `rho_pih` | 0.3663 | housing-inv deflator persistence | ESTIMATED (R²=0.10) | au_pac.mod:1258; results_houseinv_deflator_ecm.txt |
| `alpha_pih` | -0.0554 | VA-price pass-through | ESTIMATED (insig) | au_pac.mod:1259 |
| `beta_pih_m` | -0.0194 | import-price pass-through | ESTIMATED (insig) | au_pac.mod:1260 |
| `b_ECM_pih` | 0.0080 | deflator EC speed | ESTIMATED (t=1.38 weak) | au_pac.mod:1262; results_houseinv_deflator_ecm.txt |
| `omega_pih` | 0.9626 | VA-price share of deflator target | ESTIMATED (t=107, N=184) | au_pac.mod:1263; results_houseinv_deflator_ecm.txt |
| `xriotc` | 0.32 | OTC / dwelling-investment ratio | CALIBRATED (ABS 5206 A2304099V/A2304098T; PEER-A) | au_pac.mod:3712; inspect_otc.m |
| `rho_tau_stamp` | 0.95 | stamp-duty gap persistence | CALIBRATED (policy-durable) | au_pac.mod:3713 |
| `rho_to` | 0.75 | turnover-gap persistence | CALIBRATED (no ABS 5601 lending data) | au_pac.mod:3724; estimate_leverage_d2y.m |
| `a_to_ph` | 0.50 | turnover ← price momentum | CALIBRATED | au_pac.mod:3725 |
| `a_to_stamp` | 1.50 | turnover ← stamp duty (lock-in) | CALIBRATED (Treasury micro-elasticity, no time series) | au_pac.mod:3726 |
| `a_to_r` | 0.50 | turnover ← policy rate | CALIBRATED | au_pac.mod:3727 |
| `a_d2y_to` | 0.10 | leverage ← turnover (sole price→debt route) | CALIBRATED (unestimable w/o turnover data) | au_pac.mod:3728 |
| `rho_d2y` | 0.68 | leverage-gap persistence | ESTIMATED (Hamilton filter t=10.1, RBA E2; range 0.68–0.98) | au_pac.mod:3721; estimate_leverage_d2y.m |
| `kappa_d2y_ph` | 0.09 | direct price→leverage | RETIRED-but-declared (est. Hamilton t=2.0; LR=0.28 weak/insig under HP) | au_pac.mod:3722 |
| `kappa_dsr_d2y` | 0.05 | DSR ← leverage LEVEL | CALIBRATED (~SS debt-service rate) | au_pac.mod:3723 |
| `rho_DSR` | 0.2897 | DSR-gap persistence | ESTIMATED (t=3.79, N=128) | au_pac.mod:3718; results_dsr_endogenous.txt |
| `d2y_ss` | 5.9098 | LR DSR slope (4× annual debt/income) | ESTIMATED (γ=4.20 t=8.48; implied D/Y=1.48) | au_pac.mod:3719; results_dsr_endogenous.txt |
| `alpha_DSR` | -0.1006 | Δ(DSR)→dln_c | ESTIMATED (t=-0.38 insig, right-signed) | au_pac.mod:3720; results_dsr_endogenous.txt |
| `dep2y_ss` | 3.1939 | deposit-income LR slope | CALIBRATED (4× deposit/income) | au_pac.mod:3731 |
| `alpha_dep` | 0.05 | Δ(deposit income)→dln_c | CALIBRATED (saver MPC < borrower) | au_pac.mod:3733 |
| `rho_dep_inc` | 0.2897 | deposit-income gap persistence (=ρ_DSR mirror) | CALIBRATED | au_pac.mod:3732 |
| `rho_w` | 0.90 | wealth-stock smoothing | CALIBRATED (predetermined stock) | au_pac.mod:3751 |
| `kappa_ph` | 1.00 | housing weight in wealth_gap | CALIBRATED | au_pac.mod:3752 |
| **`kappa_debt`** | **0.3** | mortgage debt subtracted from gross housing wealth (NET equity) | CALIBRATED (debt ~30% of housing value) | au_pac.mod:3753 |
| `kappa_fw` | 0.50 | financial-wealth weight | CALIBRATED | au_pac.mod:3759 |
| `kappa_nfa` | 0.00 | external (NFA) weight | RETIRED-OFF (reversion-unsafe + AU-rejected) | au_pac.mod:3754 |
| `a_c_w` | 0.05 | housing-wealth MPC in c_hat (eff. LR ~0.12) | CALIBRATED (RBA wealth-MPC anchor; weakly identified) | au_pac.mod:3658 |
| `b_HtM_pr` | 0.05 | property-income MPC | CALIBRATED (weak, ≪ labour 0.32) | au_pac.mod:3748 |
| `rho_tau_prop` | UNKNOWN (grep TBD) | property-tax gap persistence | exogenous AR(1) | au_pac.mod:3134 |

> ⚠ **`kappa_debt` collision (load-bearing provenance note).** `kappa_debt` is declared
> twice (au_pac.mod:810 and :900) and assigned twice — `kappa_debt=0.05` at line 1505 (the
> fiscal debt-stabilising transfer rule comment) and `kappa_debt=0.3` at line 3753 (NET
> equity). The **later assignment wins**, so the LIVE value is **0.3** for BOTH the
> wealth_gap (E15) AND the fiscal transfer rule `tau_G` (au_pac.mod:2969). The fiscal rule's
> in-line comment "0.05" and the old paper §4.11.1 ($\kappa_{debt}=0.05$) are therefore
> STALE — the transfer rule actually error-corrects at 0.3. The fiscal rule is report-only
> (no live feedback), so the headline IRF is unaffected, but the paper must state 0.3 or
> rename one of the two parameters. (Introduced by commit eb7a57d, which appended a fresh
> declaration+assignment rather than reusing/renaming.)

## Shocks (name | what it perturbs | std)

| Shock | Perturbs | std | Source |
|-------|----------|-----|--------|
| `eps_ph` | house-price growth `dln_ph` | 0.016239 (fraction) | au_pac.mod:3856 |
| `eps_pdw` | dwelling rent deflator `pi_Q_dw` | 0.3622 (%/q) | au_pac.mod:3847 |
| `eps_q_dw` | dwelling util gap `yhat_dw_gap` | 0.00239 (fraction) | au_pac.mod:3848 |
| `eps_ih` | housing-inv level `ln_ih_level` | 0.013938 (fraction) | au_pac.mod:3818 |
| `eps_pih` | housing-inv deflator `pi_ih` | 0.5 | au_pac.mod:3833 |
| `eps_stamp` | stamp-duty gap `tau_stamp_gap` | 0.001 (fraction) | au_pac.mod:3870 |
| `eps_to` | turnover gap `to_gap` | 0.5 | au_pac.mod:3873 |
| `eps_d2y` | leverage gap `d2y_gap` | 0.5 | au_pac.mod:3872 |
| `eps_DSR` | DSR gap `DSR_gap` | 0.4688 (pp) | au_pac.mod:3871 |
| `eps_fw` | financial-wealth gap `fwstock_gap` | 0.020 (placeholder) | au_pac.mod:3880 |
| `eps_tau_prop` | property-tax gap | 0.0005 (fraction) | au_pac.mod:3857 |
| `eps_uc_tr` | trend real user cost | 0.0005 (fraction) | au_pac.mod:3862 |
| `eps_prop` | property-income gap | 0.015 (placeholder) | au_pac.mod:3879 |

`eps_var_ih` is the belief/E-SAT companion innovation for `ih_hat` (declared separately).

## Reference-model counterpart

- **FR-BDF (wp736 §4.6.3) / wp1044 (§3.5.2 Eq 37)**: housing investment is a PAC level law
  with a permanent-income target and mortgage-rate/Tobin-Q legs — AU keeps the form but
  writes back AU-OLS short-run coefficients ($b^{ih}_0=0.32$ vs wp1044 0.12; AU "faster
  ECM" pattern) and re-anchors the income leg on the EXOGENOUS effective-labour trend to
  kill the dwelling-capital-chasing overshoot. The two-step housing-deflator ECM mirrors
  FR-BDF's $\pi^{IB}$ pricing port; AU's $\omega_{pih}=0.96$ (vs wp1044 0.17) reflects that
  AU dwellings are domestically produced. House prices (FR-BDF eq 69) are AU-ESTIMATED here.
- **PEER-A** (closest AU comparator): the **Production-of-Rent** dwelling block ($cre=\xi_{cre}k_{dw}$, validated by $\kappa_{qh}\approx0.95$), the **OTC** carve-out
  ($iotc=\xi_{iotc}\,idw$, $\xi_{iotc}=0.32$), and the **stamp-duty lock-in** on turnover are
  all PEER-A templates. PEER-A is the ONLY reference that carves OTC out as a separate line;
  no reference model has mortgage **turnover/MEW** or a stamp-duty wealth-liquidity channel —
  AUSPAC's turnover-unified OTC↔leverage and DSR cash-flow block are best-in-class among the
  refs (per MEMORY housing-wealth-debt note; PEER-A is the one ref separating housing wealth).
- **ECB-MC (wp3119 App E/F)**: the composite user-cost gap, property-tax gap, `ph_eq`
  fundamentals target and DSR cash-flow shape are the ECB-MC App E/F gap-closure forms; AU
  retires the cyclical income/user-cost LEVEL legs ($\beta_{phy}=\beta_{phuc}=0$) as
  AU-unidentified, keeping only the levels (user-cost-trend + stamp) loadings.
- **PEER-B**: the dwelling-land "supply of land grows with working-age population, efficiency
  with labour efficiency" architecture is the $(1-\kappa_{qh})\ln Leff^{cyc}$ land leg in E1.
- **FR-BDF-update (wp1044)**: only the debt STOCK is modelled there; AUSPAC adds the
  endogenous leverage→DSR→consumption and net-equity chain. (ref confirmed via memory; PDF
  page TBD.)

## Staleness vs old paper (explicit list of what §4.7 / §4.10.5–7 / §4.5.6 now get WRONG or MISS)

1. **MISSING — the entire credit/transaction block.** Old §4.10.7 covers DSR as a function
   of the mortgage rate ONLY. The live model now has: endogenous **leverage** `d2y_gap`
   (E13, cbeb1f1), **turnover** `to_gap` (E12, C1 4969fdb), the **leverage LEVEL effect on
   DSR** ($+\kappa_{dsr,d2y}d2y\_gap$, NOT in the old DSR equation), and the asset-side
   **deposit-income** offset `dep_inc_gap`/$\alpha_{dep}$ netting the borrower drain. The old
   DSR equation (§4.10.7) omits the $\kappa_{dsr,d2y}d2y\_gap$ term entirely.
2. **WRONG — net-equity wealth gap.** Old §4.5.6 Eq (4.5.6) writes
   $wealth^{gap}=\rho_w wealth^{gap}_{-1}+(1-\rho_w)(\kappa_{ph}ph^{gap}+\kappa_{fw}fwstock+\kappa_{nfa}nfa)$ —
   the live equation (E15, eb7a57d) SUBTRACTS $\kappa_{debt}d2y\_gap$ (NET housing equity,
   $\kappa_{debt}=0.3$). The old table 4.5.6 has no debt row.
3. **WRONG/MISSING — stamp duty & OTC.** Old §4.7/§4.10.6 have no stamp-duty lever, no OTC
   carve-out, no `theta_stamp` capitalisation in `ph_eq` (35dff56). `ph_eq` in the live model
   carries BOTH $-\theta_{uc}\,uc\_trend$ AND $-\theta_{stamp}\,\tau_{stamp}$; old §4.10.6
   doesn't quote `ph_eq` at all (it presents only the `dln_ph` law).
4. **WRONG — housing-investment short-run coefficients.** Old Table 4.7.2 quotes
   $b^{ih}_0=0.5996$, $b^{ih}_1=0.3539$, $b^{ih}_3=-0.0723$, $\chi=0.3293$, R²=0.5016 (N=70,
   pre-SA-data). The LIVE values after the 2026-06-22 SA-data re-estimate are
   **$b^{ih}_0=0.3165$, $b^{ih}_1=0.0684$, $b^{ih}_3=0.2179$** (au_pac.mod:3597–3599,
   results_housing_inv.txt). The old §4.7.4 IRF prose half-acknowledges this ("lowered
   $b^{ih}_0$ from 0.60 to 0.32") but the headline TABLE is stale.
5. **WRONG — `kappa_debt` value in the fiscal rule.** Old §4.11.1 states the debt-stabilising
   transfer rule runs at $\kappa_{debt}=0.05$. Because the net-equity commit reused the same
   parameter name with a later assignment of 0.3, the LIVE transfer-rule speed is **0.3**, not
   0.05 (see the collision note above). Both the §4.11.1 prose and the §4.7.1 hysteresis-rename
   note ("renamed from `kappa_ph` to break a name collision") are now incomplete — a NEW
   collision (`kappa_debt`) exists.
6. **STALE detail — Tobin-Q and population.** Old §4.7.2 already has $b^{ih}_{ph}=0.0778$,
   $c_{eg}=0.5481$, $\kappa_{ih,pop}=1.0$ correctly; those carry over. But it predates the
   capital-accelerator (Tobin's-Q `lambda_kacc`, 2b45f3f) which is in the BUSINESS-investment
   block, not housing — no housing change, just confirm no cross-contamination in the rewrite.
7. **STALE framing — `psi_dw`.** Old dwelling-supply prose may imply a live $ph\_gap\to$
   dwelling-gap pass-through; the live value is $\psi_{dw}=0$ (decoupled; est 0.0119 t=1.8
   borderline, set 0 to break a near-unit-root chain).

## Reusable framing (old-paper prose worth keeping)

- §4.7's "Reader's overview" para (lines 1258) — the four structural changes vs the
  single-sector paper (verbatim SR coeffs, multi-sector PAC gap vector, deflator ECM with
  FX inheritance, the 2026-06 Tobin-Q/capital-gains/population upgrade). Update the
  $b^{ih}_0$ number and append the credit block.
- §4.10.6's house-price exposition — the three-candidate-leg story (price ADOPTED, rents
  REJECTED $t=-0.27$ imputed-OO smoothing, utilisation REJECTED $t=-5.4$ near-full
  occupancy) and the "single negative-feedback loop price→construction→stock" framing are
  clean and worth reusing verbatim.
- §4.10.7's DSR cash-flow arithmetic — "implied annual D/Y = 1.48 = raw-series mean = inside
  RBA E2 1.4–1.9; a sustained 100bp lifts DSR by 1.48pp of income" — keep, then extend to
  the leverage LEVEL effect.
- §4.7.3's "permanent FX inheritance" para — the $p^{M,level}$ off-manifold accumulator and
  why $\omega_{pih}=0.96$ leaves only 0.04 on the FX leg (dwellings domestically produced) —
  keep verbatim.
- §4.5.6's "TWR = FWN + HWN" ECB-MC mapping and the $\kappa_{nfa}=0$ rationale (NFA leg
  reversion-unsafe + AU-rejected, indirect channel via $\alpha_{prop,i}$) — keep, then add
  the net-equity ($-\kappa_{debt}d2y$) term.
