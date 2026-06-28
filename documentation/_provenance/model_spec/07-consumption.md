# Household consumption: OCOR target, HtM legs, permanent income, wealth

> Provenance spec for the LIVE model `dynare/au_pac.mod`. Every number is cited to `au_pac.mod:line`
> or a `data/pac_blocks/results_*.txt`. Line numbers are as of the read on 2026-06-28.
> Class convention: **fraction-x100** = a log/share gap carried ×100 (so a "1" ≈ 1%), **percent-x1** =
> a rate carried in percent (so "1" = 1pp). Rate gaps that enter a fraction-class equation are divided
> by 100 in the equation text.

## Purpose and role in the model

This block determines real private consumption `ln_C`. It follows the FR-BDF / wp1044 PAC
architecture (a short-run polynomial-adjustment-cost level equation that error-corrects toward an
I(1) cointegrating "OCOR" target), restructured (2026-06) to the ECB-MC `DE_HH_OCOR` household
income-and-wealth form: **wealth and the three household income sources sit in the long-run target
`c_hat`** (so wealth carries a genuine LR cointegrating MPC), while the short-run equation
`ln_c_level` carries three **hand-to-mouth (liquidity-constrained) income legs** plus a
growth-neutrality correction. Consumption is one of the two surviving "discounting" PAC blocks
(with housing investment); it is the dominant private-demand channel feeding the output gap.

Auxiliary objects supporting the block: the income-output-ratio belief state `yh_ratio_hat`; the
forward permanent-income PV `pv_yh` and its reporting trend `dln_c_star_bar`; the three income-source
gaps (`wt_H_real_gap` labour, `tr_H_real_gap` transfer, `prop_H_real_gap` property); the composite
`wealth_gap` (housing + financial − debt + external); the financial-wealth stock `fwstock_gap`; and
the SFC saving-rate identity `s_H_gap`.

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `ln_C` | real private consumption (level, reported) | fraction-x100 (log×100) |
| `ln_C_star` | consumption trend/BGP path | fraction-x100 |
| `ln_c_level` | consumption cyclical level (the PAC level object; `ln_C = ln_C_star + ln_c_level`) | fraction-x100 |
| `dln_c` | reported consumption growth (`Δln_c_level + g_y`) | fraction-x100 |
| `c_hat` | OCOR cointegrating target (permanent-income/wealth target the level EC-corrects to) | fraction-x100 |
| `pac_expectation_pac_c` | PAC forward-expectation term feeding `Δln_c_level` | fraction-x100 |
| `yh_ratio_hat` | disposable-income-to-output ratio gap (belief companion state) | fraction-x100 |
| `pv_yh` | forward PV of `yh_ratio_hat` (permanent income) | fraction-x100 |
| `dln_c_star_bar` | reporting-only consumption-trend growth (driven by Δpv_yh + drags) | fraction-x100 |
| `pv_r_lh_gap` | forward PV of the real lending-rate gap (inert, α_c_r=0) | percent-x1 |
| `wt_H_real_gap` | labour+wage real-income gap | fraction-x100 |
| `tr_H_real_gap` | transfer real-income gap (countercyclical) | fraction-x100 |
| `prop_H_real_gap` | property real-income gap (dividends + imputed rent + net interest) | fraction-x100 |
| `wealth_gap` | composite net-worth gap (housing − debt + financial + external) | fraction-x100 |
| `fwstock_gap` | financial-wealth STOCK gap (equities/super/deposits) | fraction-x100 |
| `s_H_gap` | household saving-rate gap (income sources − consumption) | fraction-x100 |

## Equations (live transcription -> LaTeX -> plain-English)

### 1. OCOR cointegrating target `c_hat` (au_pac.mod:1808-1814)

Live:
```
c_hat = rho_c_aux*c_hat(-1)+(ln_QN_cyc(-1)-ln_QN_g(-1))*a_c_y+(i_gap(-1)/100)*a_c_i
        +(pi_au_gap(-1)/100)*a_c_pi+u_gap(-1)*a_c_u+yh_ratio_hat(-1)*a_c_yh
        +tau_PAYG_gap(-1)*a_c_PAYG+a_c_w*wealth_gap(-1)+beta_cl*wt_H_real_gap(-1)
        +beta_ct*tr_H_real_gap(-1)+beta_cp*prop_H_real_gap(-1)+eps_var_c;
```

$$\hat c_t = \rho^{c}_{aux}\hat c_{t-1} + a_{c,y}(\ln Q^{N}_{cyc,t-1}-\ln Q^{N}_{g,t-1}) + a_{c,i}\tfrac{\tilde\imath_{t-1}}{100} + a_{c,\pi}\tfrac{\tilde\pi^{au}_{t-1}}{100} + a_{c,u}\tilde u_{t-1} + a_{c,yh}\widehat{yh}_{t-1} + a_{c,PAYG}\tau^{PAYG}_{gap,t-1}$$
$$\qquad + a_{c,w}\,wealth^{gap}_{t-1} + \beta_{cl}\widehat{wt}^{H}_{t-1} + \beta_{ct}\widehat{tr}^{H}_{t-1} + \beta_{cp}\widehat{prop}^{H}_{t-1} + \varepsilon^{var\_c}_t$$

Desired consumption is an AR(1) tracking permanent income (the aggregate potential-output cycle gap,
net of the own-production-G slice `ln_QN_g`), the user-cost real-rate pair ($a_{c,i}=-a_{c,\pi}$), the
disposable-income ratio, the PAYG tax wedge, the composite wealth gap, and additive labour/transfer/
property income legs. **Additive gap form** (not the ECB income-minus-wealth normalisation): every
term is a detrended SS-zero gap, so the subtraction is unnecessary and would flip the wealth sign.
Effective LR wealth MPC = `a_c_w/(1-rho_c_aux) = 0.05/0.419 ≈ 0.12`.

### 2. Short-run PAC level equation `ln_c_level` (au_pac.mod:1799-1803)

Live:
```
diff(ln_c_level) = b0_c*(c_hat(-1)-ln_c_level(-1))+b1_c*diff(ln_c_level(-1))+pac_expectation_pac_c
   +(i_gap(-1)/100)*b2_c+yhat_au*b3_c+alpha_c_r*pv_r_lh_gap+b_HtM*(wt_H_real_gap-yhat_au)
   +b_HtM_tr*(tr_H_real_gap-yhat_au)+b_HtM_pr*(prop_H_real_gap-yhat_au)+alpha_c_w*wealth_gap
   +kappa_c_gn*(dln_y_star(-1)-g_y)+eps_c;
```

$$\Delta\ln C^{lev}_t = b^c_0(\hat c_{t-1}-\ln C^{lev}_{t-1}) + b^c_1\Delta\ln C^{lev}_{t-1} + pac\_exp_c + b^c_2\tfrac{\tilde\imath_{t-1}}{100} + b^c_3\hat y^{au}_t + \alpha_{c,r}\,pv^{rlh}_t$$
$$\quad + b_{HtM}(\widehat{wt}^{H}_t-\hat y^{au}_t) + b_{HtM,tr}(\widehat{tr}^{H}_t-\hat y^{au}_t) + b_{HtM,pr}(\widehat{prop}^{H}_t-\hat y^{au}_t) + \alpha_{c,w}\,wealth^{gap}_t + \kappa_{c,gn}(\Delta\ln y^{*}_{t-1}-g_y) + \varepsilon^c_t$$

Consumption growth error-corrects to the OCOR target at speed `b0_c`, plus a Δc lag, the PAC forward
term, a short-run rate term, an output-gap accelerator, three hand-to-mouth income-source legs (each
net of the output gap so they vanish when income just tracks output), and a growth-neutrality
correction on potential-output-growth deviations. Two terms are economically dead: `alpha_c_r`
(real-rate Euler, DEMOTED to 0) and `alpha_c_w` (SR wealth, RETIRED to 0 — wealth lives in `c_hat`).

### 3. PAC forward-expectation term `pac_expectation_pac_c` (au_pac.mod:1790-1797)

Production/HYBRID branch (REGIME!=1) is the frozen belief-VAR `h_pac_c` literal (line 1796).
Full-MCE branch (REGIME==1, line 1794):
```
pac_expectation_pac_c = -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1));
```
Hand-rolled m=1 MCE-PAC recursion (native trend-component PAC on the I(1) `c_hat` is
architecturally blocked). The h_pac literal feeding the production regime loads `c_hat(-1)` with
`h_pac_c_var_c_hat_lag_1 = 0.0392553...` (au_pac.mod:943).

### 4. Income-output-ratio belief state `yh_ratio_hat` (au_pac.mod:1805-1806)

```
yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1)+yhat_au(-1)*a_yh_y+u_gap(-1)*a_yh_u+eps_var_yh;
```
$$\widehat{yh}_t = \rho^{yh}_{aux}\widehat{yh}_{t-1} + a_{yh,y}\hat y^{au}_{t-1} + a_{yh,u}\tilde u_{t-1} + \varepsilon^{var\_yh}_t$$
Disposable-income-to-output ratio gap; feeds `c_hat` (via `a_c_yh`) and the forward PV `pv_yh`. A
belief-companion VAR state.

### 5. Forward permanent income `pv_yh` (au_pac.mod:2537-2542)

VAR branch (PVMODE_yh==0, line 2539): frozen belief-companion literal with `+0.399141630901*yh_ratio_hat(-1)` etc.
Forward branch (line 2541):
```
pv_yh = (1 - beta_c) * yh_ratio_hat + beta_c * pv_yh(+1);
```
$$pv^{yh}_t = (1-\beta_c)\widehat{yh}_t + \beta_c\,\mathrm{E}_t[pv^{yh}_{t+1}]$$
Discounted PV of the disposable-income ratio gap (the permanent-income object), discount `beta_c=0.95`.

### 6. Consumption reporting trend `dln_c_star_bar` (au_pac.mod:2552-2554)

```
dln_c_star_bar = kappa_inc*(pv_yh-pv_yh(-1)) + alpha_c_r*(Δ real-lending-rate gap)
   - alpha_PAYG*(tau_PAYG_gap-tau_PAYG_gap(-1)) + alpha_DSR*((DSR_gap-DSR_gap(-1))/100)
   + alpha_dep*((dep_inc_gap-dep_inc_gap(-1))/100);
```
$$\Delta\bar c^{*}_t = \kappa_{inc}\,\Delta pv^{yh}_t + \alpha_{c,r}\,\Delta r^{LH,gap}_t - \alpha_{PAYG}\,\Delta\tau^{PAYG}_t + \alpha_{DSR}\tfrac{\Delta DSR_t}{100} + \alpha_{dep}\tfrac{\Delta dep^{inc}_t}{100}$$
Reporting-only trend (`ln_C_star` accumulates it): unit MPC on Δpermanent-income plus tax/debt-service/
deposit-income drags. `alpha_c_r=0` so the real-rate leg is inert here too. Feeds `ln_C_star`, not the
gap dynamics (the gap goes through `ln_c_level`).

### 7. Trend / reported levels (au_pac.mod:2343-2347, 2018)

```
ln_C_star = ln_C_star(-1) + dln_c_star_bar + g_c;
ln_C      = ln_C_star + ln_c_level;
dln_c     = (ln_c_level - ln_c_level(-1)) + g_y;
```
Trend accumulates `dln_c_star_bar` + BGP drift `g_c`; reported level adds the cyclical PAC level;
reported growth is Δcyclical + `g_y`.

### 8. Three household income-source gaps (au_pac.mod:3083-3094)

```
wt_H_real_gap = rho_wtH*wt_H_real_gap(-1)+alpha_wtH_y*yhat_au(-1)+alpha_wtH_u*u_gap(-1)+alpha_wtH_tau*tau_PAYG_gap(-1)+eps_wtH;
tr_H_real_gap = rho_tr*tr_H_real_gap(-1)+alpha_tr_u*u_gap(-1)+alpha_tr_tau*tau_PAYG_gap(-1)+eps_tr;
prop_H_real_gap = rho_prop*prop_H_real_gap(-1)+alpha_prop_y*yhat_au(-1)+alpha_prop_ph*ph_gap(-1)+alpha_prop_i*(i_gap(-1)/100)+alpha_prop_com*(pcom_level(-1)/100)+eps_prop;
```
$$\widehat{wt}^{H}_t = \rho_{wtH}\widehat{wt}^{H}_{t-1} + \alpha_{wtH,y}\hat y^{au}_{t-1} + \alpha_{wtH,u}\tilde u_{t-1} + \alpha_{wtH,\tau}\tau^{PAYG}_{t-1} + \varepsilon^{wtH}_t$$
$$\widehat{tr}^{H}_t = \rho_{tr}\widehat{tr}^{H}_{t-1} + \alpha_{tr,u}\tilde u_{t-1} + \alpha_{tr,\tau}\tau^{PAYG}_{t-1} + \varepsilon^{tr}_t$$
$$\widehat{prop}^{H}_t = \rho_{prop}\widehat{prop}^{H}_{t-1} + \alpha_{prop,y}\hat y^{au}_{t-1} + \alpha_{prop,ph}ph^{gap}_{t-1} + \alpha_{prop,i}\tfrac{\tilde\imath_{t-1}}{100} + \alpha_{prop,com}\tfrac{pcom^{lev}_{t-1}}{100} + \varepsilon^{prop}_t$$
Three stationary AR(1) income sources (labour procyclical; transfers countercyclical; property =
dividends+rent+interest). **The property gap now reads the OBSERVED commodity price LEVEL**
`pcom_level` via `alpha_prop_com` — the ToT income channel (Option A): a commodity windfall lifts
domestic dividends → property income → consumption (empirically tiny, AU foreign-ownership mute).

### 9. Composite wealth gap `wealth_gap` (au_pac.mod:3103-3105)

```
wealth_gap = rho_w*wealth_gap(-1)+(1-rho_w)*(kappa_ph*ph_gap(-1)-kappa_debt*d2y_gap(-1)+kappa_fw*fwstock_gap(-1)+kappa_nfa*nfa_gdp(-1));
```
$$wealth^{gap}_t = \rho_w\,wealth^{gap}_{t-1} + (1-\rho_w)\big(\kappa_{ph}ph^{gap}_{t-1} - \kappa_{debt}d2y^{gap}_{t-1} + \kappa_{fw}fwstock^{gap}_{t-1} + \kappa_{nfa}nfa^{gdp}_{t-1}\big)$$
Smoothed net-worth gap = housing (ph_gap) **MINUS mortgage debt (d2y_gap, NET-EQUITY)** + financial
(fwstock_gap) + external (nfa, OFF). The `-kappa_debt*d2y_gap` term is NEW (net housing equity): a
debt-financed boom raises net wealth less.

### 10. Financial-wealth stock + SFC saving identity (au_pac.mod:3100-3111)

```
fwstock_gap = rho_fw*fwstock_gap(-1)+alpha_fw_y*yhat_au(-1)+alpha_fw_i*(i_gap(-1)/100)+omega_sav*s_H_gap(-1)+eps_fw;
s_H_gap = w_sav_L*wt_H_real_gap+w_sav_T*tr_H_real_gap+w_sav_P*prop_H_real_gap-c_share_sav*ln_c_level;
```
$$fwstock^{gap}_t = \rho_{fw}fwstock^{gap}_{t-1} + \alpha_{fw,y}\hat y^{au}_{t-1} + \alpha_{fw,i}\tfrac{\tilde\imath_{t-1}}{100} + \omega_{sav}s^{H}_{gap,t-1} + \varepsilon^{fw}_t$$
$$s^{H}_{gap,t} = w^{sav}_{L}\widehat{wt}^{H}_t + w^{sav}_{T}\widehat{tr}^{H}_t + w^{sav}_{P}\widehat{prop}^{H}_t - c^{share}_{sav}\ln C^{lev}_t$$
Financial wealth = revalued lag (falls with rates, `alpha_fw_i<0` = monetary wealth channel) + slow
saving inflow. Saving-rate gap = income sources minus consumption (ECB `GSN = DIN - CON`), closing the
income→saving→wealth loop.

## Parameters (name | value | role | status | source)

### OCOR target `c_hat`
| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `rho_c_aux` | 0.581 | target AR(1) persistence | CALIBRATED (E-SAT-anchored) | au_pac.mod:3648 |
| `a_c_y` | 0.419 | permanent-income elasticity (=1−rho_c_aux, unit) | IMPOSED-theory-target | au_pac.mod:3649 |
| `a_c_i` | −0.48 | user-cost rate leg (display ×100, /100 in eq; =−a_c_pi) | IMPOSED (FR-BDF anchor wp1044 α₁=−1.15) | au_pac.mod:3650 |
| `a_c_pi` | 0.48 | user-cost inflation leg | IMPOSED (=−a_c_i) | au_pac.mod:3651 |
| `a_c_u` | 0.0 | u_gap leg (off) | CALIBRATED (tautological w/ u_gap) | au_pac.mod:3652 |
| `a_c_yh` | **0.419** | disposable-income leg (unit elast =1−rho_c_aux) | IMPOSED-theory-target | au_pac.mod:3653 |
| `a_c_PAYG` | −0.1 | PAYG tax wedge on target | CALIBRATED | au_pac.mod:937 |
| `a_c_w` | 0.05 | wealth anchor in OCOR target (eff. LR MPC ~0.12) | CALIBRATED (RBA housing-wealth MPC; weakly identified) | au_pac.mod:3658 |
| `beta_cl` | 0.03 | labour permanent-income leg | CALIBRATED small (large betas sign-flip monetary IRF) | au_pac.mod:3659 |
| `beta_ct` | 0.02 | transfer leg | CALIBRATED small | au_pac.mod:3660 |
| `beta_cp` | 0.0 | property leg DROPPED | data-rejected (wrong-signed/insig on AU) | au_pac.mod:3661 |

### Short-run PAC `ln_c_level`
| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `b0_c` | 0.1816 | ECM speed on c*−c | ESTIMATED (SE 0.071, t=2.56, N=108) | au_pac.mod:3591; results_consumption.txt |
| `b1_c` | 0.0100 | Δc lag (hit lower clamp) | ESTIMATED→clamped (raw −0.1203, t=−1.40) | au_pac.mod:3592; results_consumption.txt |
| `b2_c` | −0.71 | SR rate semi-elasticity (display ×100, /100 in eq) | CALIBRATED | au_pac.mod:3593 |
| `b3_c` | 0.0265 | output-gap accelerator (HtM level-diff) | ESTIMATED (AU not identified; raw 0.0098 t=0.13) | au_pac.mod:3594; results_consumption.txt |
| `alpha_c_r` | **0** | real-rate Euler (forward PV) — DEMOTED | data/design (was −0.95; full-MCE amplifier; ECB has no direct rate term) | au_pac.mod:1162 |
| `alpha_c_w` | **0** | SR wealth term — RETIRED (moved to c_hat) | design (avoid double-count) | au_pac.mod:3769 |
| `b_HtM` | 0.32 | labour hand-to-mouth MPC | IMPOSED (wp1044 anchor; AU short-run b3 insig t=0.35) | au_pac.mod:3771 |
| `b_HtM_tr` | 0.05 | transfer hand-to-mouth MPC (higher MPC) | CALIBRATED | au_pac.mod:1152 |
| `b_HtM_pr` | 0.05 | property hand-to-mouth MPC | CALIBRATED small (single-eq insig, << labour) | au_pac.mod:3748 |
| `kappa_c_gn` | 0.0607862979381 | growth-neutrality correction on (Δln_y_star−g_y) | minted/CALIBRATED | au_pac.mod:3774 |
| `b_PAC_c` | 0.8263 | RETIRED from ln_c_level (kept declared) | retired | au_pac.mod:3772 |

### Income-output ratio / permanent income
| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `rho_yh_aux` | 0.93 | yh_ratio_hat AR(1) | CALIBRATED (E-SAT) | au_pac.mod:3642 |
| `a_yh_y` | 0.12 | output loading | CALIBRATED | au_pac.mod:3643 |
| `a_yh_u` | −0.07 | u_gap loading | CALIBRATED | au_pac.mod:3644 |
| `beta_c` | 0.95 | consumption discount factor (pv_yh / pv_r_lh) | CALIBRATED | au_pac.mod:1161 |
| `kappa_inc` | 1.0 | unit MPC on Δpermanent income (reporting trend only) | IMPOSED-theory-target (FR-BDF) | au_pac.mod:1160 |
| `alpha_PAYG` | 0.10 | PAYG tax drag in dln_c_star_bar | CALIBRATED | au_pac.mod:3715 |
| `alpha_DSR` | −0.1006 | debt-service drag (Δ form, /100) | ESTIMATED (insig, right-signed, t=−0.38) | au_pac.mod:3720 |
| `alpha_dep` | 0.05 | deposit interest-income offset | CALIBRATED (savers' MPC < borrowers') | au_pac.mod:3733 |

### Income-source gap processes
| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `rho_wtH` | 0.50 | labour-income gap persistence | CALIBRATED (W8a) | au_pac.mod:3738 |
| `alpha_wtH_y` | 0.50 | procyclical labour income | CALIBRATED | au_pac.mod:3739 |
| `alpha_wtH_u` | 0.30 | u_gap loading | CALIBRATED | au_pac.mod:3740 |
| `alpha_wtH_tau` | −0.40 | PAYG wedge | CALIBRATED | au_pac.mod:3741 |
| `rho_tr` | 0.50 | transfer-income persistence | CALIBRATED | au_pac.mod:1153 |
| `alpha_tr_u` | 0.30 | countercyclical transfers | CALIBRATED | au_pac.mod:1154 |
| `alpha_tr_tau` | −0.40 | PAYG wedge on transfers | CALIBRATED | au_pac.mod:1155 |
| `rho_prop` | 0.644 | property-income persistence | ESTIMATED (t=7.2, ABS 5206 A2302916W) | au_pac.mod:3743 |
| `alpha_prop_y` | 0.377 | procyclical (dividends/rent) | ESTIMATED (t=1.1, weak) | au_pac.mod:3744 |
| `alpha_prop_ph` | 0.256 | housing/rent valuation loading | ESTIMATED (t=3.0, SIG) | au_pac.mod:3745 |
| `alpha_prop_i` | 0.50 | interest-income rate loading | CALIBRATED conservative | au_pac.mod:3746 |
| `alpha_prop_com` | 0.01 | **ToT commodity windfall → property income** | ESTIMATED small/weak (AU foreign-ownership mute; estimate_prop_income_commodity.m) | au_pac.mod:3747 |

### Wealth gap + SFC stock
| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `rho_w` | 0.90 | wealth-stock smoothing | CALIBRATED | au_pac.mod:3751 |
| `kappa_ph` | 1.00 | housing weight (HWN) | CALIBRATED | au_pac.mod:3752 |
| `kappa_debt` | **0.3** | **mortgage-debt subtraction (NET equity)** | CALIBRATED (~30% of housing value) | au_pac.mod:3753 |
| `kappa_nfa` | 0.00 | external NFA weight OFF | data-rejected + reversion-unsafe | au_pac.mod:3754 |
| `rho_fw` | 0.802 | financial-wealth gap persistence | ESTIMATED (t=13.7, ABS 5232 A83722657A) | au_pac.mod:3756 |
| `alpha_fw_y` | 0.10 | procyclical financial wealth | CALIBRATED (B-EST insig) | au_pac.mod:3757 |
| `alpha_fw_i` | −0.675 | wealth falls with rates (monetary wealth channel) | ESTIMATED (t=−2.56, SIG) | au_pac.mod:3758 |
| `kappa_fw` | 0.50 | financial weight in composite | CALIBRATED conservative | au_pac.mod:3759 |
| `w_sav_L` | 0.899 | labour share of GDI | CALIBRATED (ABS 5206) | au_pac.mod:3763 |
| `w_sav_T` | 0.152 | transfer share of GDI | CALIBRATED | au_pac.mod:3764 |
| `w_sav_P` | 0.129 | property share of GDI | CALIBRATED | au_pac.mod:3765 |
| `c_share_sav` | 0.88 | consumption share of GDI (=1−saving ratio) | CALIBRATED | au_pac.mod:3766 |
| `omega_sav` | 0.10 | saving inflow into fin-wealth stock | CALIBRATED small | au_pac.mod:3767 |

> **NAME-COLLISION CAVEAT (worth flagging for the paper / a code fix):** `kappa_debt` is assigned
> TWICE — line 1505 `=0.05` (the fiscal debt-stabilising transfer-rule speed used at au_pac.mod:2969)
> and line 3753 `=0.3` (the housing net-equity weight in `wealth_gap`). Dynare takes the LAST
> assignment, so BOTH uses run at **0.3**. This appears unintended for the fiscal rule.

## Shocks (name | what it perturbs | std)

| Shock | Perturbs | std | Source |
|---|---|---|---|
| `eps_c` | short-run consumption (`Δln_c_level`) | 0.018362 | au_pac.mod:3814 |
| `eps_wtH` | labour+wage income gap | 0.012 | au_pac.mod:3877 |
| `eps_tr` | transfer-income gap | 0.008 | au_pac.mod:3878 |
| `eps_prop` | property-income gap | 0.015 | au_pac.mod:3879 |
| `eps_fw` | financial-wealth stock gap | 0.020 | au_pac.mod:3880 |
| `eps_var_c` | belief-companion `c_hat` (declared, EXCLUDED from std block) | — | au_pac.mod:1580, 3917 |
| `eps_var_yh` | belief-companion `yh_ratio_hat` (declared, EXCLUDED) | — | au_pac.mod:1586, 3917 |

`eps_var_c`/`eps_var_yh` are belief-VAR duplicate shocks deliberately omitted from the `shocks` block
to avoid double-counting (au_pac.mod:3917).

## Reference-model counterpart

- **FR-BDF (wp736 §4.6.1) / wp1044 (eq 35, 61):** the PAC architecture and the consumption ECM/forward
  expectation come from here. wp1044 FR Table 3.5.2: `b0=0.29, b1=0.17, b2=0.32, b3=−1.07, R²=0.95`
  (results_consumption.txt). AU's `b0_c=0.18` is the closest-to-France ECM speed of any block; AU's
  HtM impact terms (`b2/b3`) are NOT identified so the labour MPC is imposed at the wp1044 anchor 0.32.
  `kappa_inc=1.0` is the FR-BDF unit-MPC-on-permanent-income target.
- **ECB-MC (wp3119) `DE_HH_OCOR`:** the wealth-in-target restructure and the three income sources
  (`DINL` labour, `DINT` transfer, `DINP` property → `DIN`), the composite `TWR = FWN + HWN`, and the
  SFC `GSN = DIN − CON` saving identity are AU renderings of the ECB-MC household block. AU difference:
  **additive gap form** (not the ECB income-minus-wealth degree-1 normalisation) because every AU term
  is already a detrended SS-zero gap. AU also DEMOTES the direct real-rate Euler (`alpha_c_r=0`) to
  match ECB-MC (which carries no direct consumption real-rate term) — this is what de-amplifies AU's
  full/hybrid MCE.
- **ECB-(RE)BASE (wp2965):** diagnosis that the direct real-rate consumption term is the full-MCE
  amplifier; motivated the D1 demotion.
- **PEER-A:** property income / dividend pass-through is muted by AU foreign ownership (~70-80% of mining
  profits leak abroad), which is why `alpha_prop_com=0.01` and `beta_cp=0` (ToT→household channel weak).

## Staleness vs old paper (§4.5)

Things the old paper section 4.5 states that are now WRONG or MISSING against the LIVE file:

1. **`a_c_yh` is WRONG in the old paper.** Old Table 4.5.1 (line 969) lists `a_c_yh = 0.10`
   "calibrated (unit 0.419 breaks BK)". LIVE value is **0.419** (au_pac.mod:3653), the unit
   permanent-income elasticity (1−rho_c_aux). This was the D2 fix (committed 82f5edd): the
   disposable-income leg was raised to ECB unit elasticity. The old "0.10 calibrated, unit breaks BK"
   narrative is stale.

2. **The NET-EQUITY debt term is MISSING from the wealth gap.** Old §4.5.6 eq (line 1090) and Table
   4.5.6 give `wealth_gap = rho_w·wealth_gap(-1) + (1-rho_w)(kappa_ph·ph_gap + kappa_fw·fwstock_gap +
   kappa_nfa·nfa_gdp)` — NO debt term. The LIVE equation (au_pac.mod:3105) subtracts
   `kappa_debt·d2y_gap` (=0.3): wealth is now NET housing equity. This is a substantive 2026-06-25
   addition (mortgage debt/leverage block) entirely absent from the old section.

3. **The ToT commodity income channel is described as DEAD; it is now LIVE (small).** Old §4.5.4 (line
   1060-1066) says "the household terms-of-trade income channel is dead, `lambda_toti = 0`" via the SR
   `lambda_toti·tot_gap` term. The LIVE model has NO `lambda_toti` term in `ln_c_level` (au_pac.mod:1803)
   — instead the ToT income channel was rebuilt as **Option A** (f1b51e0): `alpha_prop_com·pcom_level/100`
   inside `prop_H_real_gap` (au_pac.mod:3094, `alpha_prop_com=0.01`), routing the commodity windfall to
   household property income → consumption. Faithful framing flipped: not "dead", but "present and
   empirically tiny (foreign-ownership mute)". The whole §4.5.4 `lambda_toti` prose is stale.

Additional smaller staleness:
4. **Saving shares differ.** Old Table 4.5.7 lists `w_sav_L=0.71, w_sav_T=0.12, w_sav_P=0.10`; LIVE
   values are `0.899 / 0.152 / 0.129` (au_pac.mod:3763-3765).
5. **`b0_c`/N drift.** Old Table 4.5.2 headlines `β0=0.231, N=103`; LIVE `b0_c=0.1816`, and
   results_consumption.txt reports `β0=0.1816 (SE 0.071, t=2.56), N=108`. The old "0.231 SA layer"
   numbers no longer match the deployed write-back.
6. **Reporting-trend drags missing.** Old paper does not document `dln_c_star_bar` carrying the
   `alpha_DSR`/`alpha_dep` debt-service & deposit-income drags (au_pac.mod:2554) — it attributes DSR
   only to the §4.5.1 note. The `alpha_dep` deposit interest-income leg is entirely new.
7. **Growth-neutrality term.** Old §4.5.2 eq still shows the retired `b_PAC_c·Δȳ_gap` term; LIVE uses
   `kappa_c_gn·(Δln_y_star−g_y)` (au_pac.mod:1803) instead.

## Reusable framing (old-paper prose worth keeping)

- §4.5.1 para on **why additive gap form** (not ECB income-minus-wealth normalisation): "every term is
  already a detrended SS-zero deviation, so the ECB subtraction is unnecessary and would entangle the
  wealth sign … net loading <0 would flip the wealth response negative." Keep verbatim.
- §4.5.1 "**first time wealth carries a genuine LR cointegrating MPC**", eff. MPC = a_c_w/(1−rho_c_aux)=0.12.
- §4.5.2 demotion rationale for `alpha_c_r=0` (the full-MCE amplifier; ECB-MC has no direct real-rate
  consumption term) and `alpha_c_w=0` (avoid double-count with the OCOR target leg).
- §4.5.5 property-income estimation evidence (`rho_prop=0.644 t=7.2`, `alpha_prop_ph=0.256 t=3.0 SIG`)
  and the labour/transfer countercyclicality story.
- §4.5.6 NFA-leg-OFF rationale (reversion-unsafe + AU-data-rejected; faithful ECB external channel is
  INDIRECT via property net-interest income through `alpha_prop_i`).
- §4.5.7 SFC saving→wealth loop framing and the rejection of a root-0.95 saving-dominated accumulator
  (wrong sign + broke HYBRID reversion). The wealth-channel-of-monetary-policy reading of `alpha_fw_i<0`.
- §4.5.4's structural interpretation of the muted commodity→household channel (mining ~80%
  foreign-owned, import-heavy; windfall leaks abroad) — keep, but re-cast from "dead `lambda_toti`" to
  "tiny live `alpha_prop_com` ToT-via-property channel".
