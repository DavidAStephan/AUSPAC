# Government, fiscal rules and taxes

*Provenance spec for the AU-PAC working-paper rewrite. Every equation and number is transcribed
from the LIVE model `dynare/au_pac.mod` (and estimation files in `data/pac_blocks/`) with
file:line citations. Do not trust memory over this file; re-verify against the cited lines.*

---

## Purpose and role in the model

This block governs the **public sector**: how government demand (consumption `G` and investment
`IG`) is set, how public capital `ln_K_g` feeds potential output, how tax-rate instruments
(GST, PAYG, CIT, stamp duty) perturb prices/consumption/user-cost, and how a stock-flow-consistent
**financing block** (`tau_*/b_*/w_*`) reports the government balance sheet. It also carries a
**resource-fiscal satellite** (commodity windfall → CIT + royalty revenue → `gov_debt_res`).

Three design facts dominate the block and are load-bearing for the whole model:

1. **Fiscal demand is a level-error-correcting policy process, not estimated behaviour.** The
   PEER-A/ECB-MC level-EC form (G a constant share of potential) is *data-rejected* for Australia
   (G/Y trended up, no cointegration). So `rho_g`, `phi_g`, `b0_g` are **calibrated structural
   devices** whose job is to (a) make `eps_g` steady-state-neutral and (b) deliver countercyclical
   automatic stabilisation — they are *not* the OLS estimates.
2. **A government-spending expansion is supply-side, not a demand boom.** A persistent `G` rise
   lifts non-market value-added through the **own-production route** (`w_gc·w_nm_g` into the
   non-market demand aggregate `dln_Q_nmk_dem`), while the balanced-budget income netting closes
   the demand loop (CPI/FX near-flat). After the 2026-06-24 demand-determined non-market rebuild,
   this routing moved from POTENTIAL to the DEMAND aggregate.
3. **The financing block is report-only.** `tau_F/G/H/N`, `b_F/G/H/N`, `w_F/G/H/N`, `b_ROW`,
   `gov_debt_res` feed *no live behavioural equation*, so adding/changing them is bit-identical to
   the headline IRFs. The live fiscal-debt channel (sovereign premium, true debt accumulator)
   stays data-gated.

---

## Variables (name | meaning | units class)

Units class convention: **fraction-x100** = a log-level or log-ratio carried ×100 so 1.0 ≈ 1 percent;
**percent-x1** = a rate/inflation already in percentage points; **fraction-x1** = a raw ratio.

| Name | Meaning | Units class |
|------|---------|-------------|
| `dln_g` | Government CONSUMPTION (GFCE) growth, deviation form (SS = `g_g`) | fraction-x1 (log-diff) |
| `dln_ig` | Government INVESTMENT (general-govt GFCF) growth (SS = `g_g`) | fraction-x1 |
| `ln_G` | De-drifted govt-consumption level (cumulates `dln_g`; SS = 0) | fraction-x100 |
| `ln_IG` | De-drifted govt-investment level (cumulates `dln_ig`; SS = 0) | fraction-x100 |
| `dln_G_rep` | Report-only realised govt-consumption growth (SS = `g_g`) | fraction-x1 |
| `g_hat` | Govt EC target = de-drifted aggregate potential `ln_QN` | fraction-x100 |
| `ln_QN_g_target` | The actual target G/IG error-correct to (potential at `g_g` drift) | fraction-x100 |
| `dln_k_g` | Public-capital growth (PIM), deviation form | fraction-x1 |
| `ln_K_g` | Public-capital stock, trending I(1) at `g_y`; **reporting-only** | fraction-x100 |
| `pi_g` | Government (public-services) deflator inflation | percent-x1 |
| `p_Qg_level` | Govt-deflator price LEVEL | percent-x1 (log×100) |
| `pi_w_nmk` | Public-sector wage inflation (drives `pi_g`) | percent-x1 |
| `tau_GST_gap` | GST rate gap (consumption-tax lever) | fraction-x1 |
| `tau_PAYG_gap` | PAYG (income-tax) rate gap | fraction-x1 |
| `tau_CIT_gap` | Company-income-tax rate gap | fraction-x1 |
| `tau_stamp_gap` | Stamp-duty rate gap (pure policy lever) | fraction-x1 |
| `rev_res_gap` | Resource-fiscal revenue gap (CIT+royalty windfall), pp-of-GDP | percent-x1 |
| `gov_debt_res` | Resource-debt tracker (− cumulated `rev_res_gap`); report-only | percent-x1 |
| `tau_F,tau_G,tau_N` | Transfers to firms / households / RoW (financing block) | fraction-x1 |
| `b_F,b_G,b_H,b_N,b_ROW` | Sector financial balances (flows); report-only | fraction-x1 |
| `w_F,w_G,w_H,w_N` | Sector net-wealth ratios (stocks); report-only | fraction-x1 |
| `yf_F,yf_G,yf_H,yf_N` | Sector net financial income | fraction-x1 |

Key **parameters used as variables-by-aggregation**: `theta_g_nmk` (own-production loading, now
provenance-only), `w_nm_g` (G→non-market routing share), `kappa_qk_g` (public-capital → potential).

---

## Equations (live transcription → LaTeX → plain-English)

### 1. Government EC target — `g_hat` and `ln_QN_g_target` (au_pac.mod:2825-2828)

Live:
```
g_hat = ln_QN;
ln_QN_g_target = ln_QN_g_target(-1) + (dln_y_star + (g_g - g_y));
```
$$\hat g_t = \ln Q\!N_t, \qquad \ln Q\!N^{g,\text{tgt}}_t = \ln Q\!N^{g,\text{tgt}}_{t-1} + \big(\Delta\ln y^{\star}_t + (g_g - g_y)\big)$$

`g_hat` is just a de-drifted copy of aggregate potential `ln_QN`. `ln_QN_g_target` is the actual
anchor the spending levels error-correct to: it tracks potential growth `dln_y_star` offset by the
govt-vs-output drift wedge `(g_g − g_y)` (= 0 since `g_g = g_y`, au_pac.mod:1128).

### 2. Government CONSUMPTION rule (au_pac.mod:2830)

Live:
```
dln_g = g_g + rho_g*(dln_g(-1)-g_g) + b0_g*(ln_QN_g_target(-1)-ln_G(-1)) + phi_g*yhat_au + eps_g;
```
$$\Delta\ln G_t = g_g + \rho_g(\Delta\ln G_{t-1}-g_g) + b_{0,g}\big(\ln Q\!N^{g,\text{tgt}}_{t-1}-\ln G_{t-1}\big) + \phi_g\,\hat y^{au}_t + \varepsilon^g_t$$

Govt-consumption growth = BGP drift + persistence + level-EC toward potential + countercyclical
output-gap term. The level-EC term `b0_g·(target − ln_G)` kills the permanent demand drift an
`eps_g` impulse would otherwise inject (SS-neutral); `phi_g < 0` shaves spending when the gap is
positive (automatic stabiliser).

### 3. Government INVESTMENT rule + level (au_pac.mod:2834-2836)

Live:
```
dln_ig = g_g + rho_ig*(dln_ig(-1)-g_g) + b_ig*(ln_QN_g_target(-1)-ln_IG(-1)) + eps_ig;
ln_IG  = ln_IG(-1) + dln_ig;
```
$$\Delta\ln I^G_t = g_g + \rho_{ig}(\Delta\ln I^G_{t-1}-g_g) + b_{ig}\big(\ln Q\!N^{g,\text{tgt}}_{t-1}-\ln I^G_{t-1}\big) + \varepsilon^{ig}_t, \quad \ln I^G_t = \ln I^G_{t-1}+\Delta\ln I^G_t$$

Public GFCF is a separate behavioural flow (mirror of consumption level-EC), anchored to the same
potential target, driving the public-capital PIM. No automatic-stabiliser term.

### 4. Public-capital PIM and stock (au_pac.mod:2152-2154)

Live:
```
dln_k_g = (1 - delta_k_g - g_y/100)*dln_k_g(-1) + (delta_k_g + g_y/100)*(dln_ig - g_g);
ln_K_g  = ln_K_g(-1) + dln_k_g + g_y;
```
$$\Delta\ln K^g_t = (1-\delta_{k,g}-g_y/100)\,\Delta\ln K^g_{t-1} + (\delta_{k,g}+g_y/100)\,(\Delta\ln I^G_t-g_g),\qquad \ln K^g_t = \ln K^g_{t-1}+\Delta\ln K^g_t+g_y$$

Perpetual-inventory accumulation of public capital from the govt-investment flow. `ln_K_g` is a
trending I(1) reporting leaf; it feeds **only** the non-market potential/level (below). Nothing else
reads `ln_K_g`.

### 5. Public capital → non-market potential and level (au_pac.mod:2149, 2238)

Live (potential growth):
```
dln_y_star_nmk = g_y + kappa_qk_g*dln_k_g(-1) + (1 - kappa_qk_g)*(dln_y_star(-1) - g_y) + nmk_trend + eps_y_nmk;
```
Live (level):
```
ln_QN_nmk = kappa_qk_g*ln_K_g(-1) + ln_nmk_resid + (1 - kappa_qk_g)*(ln_pot_trend + ln_QN_cyc(-1)) + kappa_qk_g*g_y;
```
$$\Delta y^{\star,nmk}_t = g_y + \kappa^g_{qk}\Delta\ln K^g_{t-1} + (1-\kappa^g_{qk})(\Delta y^{\star}_{t-1}-g_y)+\dots$$

Public capital enters the non-market (public-services) capacity at the capital COST share
`kappa_qk_g` (output measured at cost = COE+CFC, so no public user-cost FOC). After the
demand-determined rebuild the `theta_g_nmk·ln_G` own-production driver was **dropped from
potential**; the residual drag coefficient went `(1−theta_g_nmk−kappa_qk_g) → (1−kappa_qk_g)`,
preserving the `g_y` trend exactly.

### 6. Government own-production into the non-market DEMAND aggregate (au_pac.mod:2909, 2163)

Live (demand aggregate, govt legs only shown):
```
dln_Q_nmk_dem = ... + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g) - theta_dem_nmk*yhat_nmk_resid(-1) + w_qn_nmk*g_y;
```
Live (income netting of govt-funded production out of private income):
```
ln_QN_g = ln_QN_g(-1) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g);
```
$$\text{govt own-production leg} = w_{gc}\,w_{nm,g}\,(\Delta\ln G_t - g_g) + w_{gi}\,n_{ib}\,(\Delta\ln I^G_t - g_g)$$

This is the **supply route** by which a fiscal expansion is expansionary: the govt-funded slice of
public-services output (`w_gc·w_nm_g = w_qn_nmk·theta_g_nmk` exactly) raises non-market VA, while
`ln_QN_g` nets the same govt-funded production out of private (consumption) income so the demand
loop closes balanced-budget.

### 7. Government deflator (au_pac.mod:2838-2839, level 2782)

Live:
```
pi_g       = rho_pg*pi_g(-1) + alpha_pg*(pi_w_nmk - prod_pub) + (1 - rho_pg - alpha_pg)*pibar_au + eps_pg;
p_Qg_level = p_Qg_level(-1) + (pi_g - pibar_au) + pi_ss_au;
```
$$\pi^g_t = \rho_{pg}\pi^g_{t-1} + \alpha_{pg}(\pi^w_{nmk,t}-\text{prod}_{pub}) + (1-\rho_{pg}-\alpha_{pg})\,\bar\pi^{au}_t + \varepsilon^{pg}_t$$

The public-services deflator is a cost-plus (Baumol) blend of public-sector wage inflation
(`pi_w_nmk`, net of ~zero public productivity `prod_pub`) and the inflation anchor. `rho_pg = 0`
(no AR), `alpha_pg = 0.54` (public-sector wage share). SS-invariant.

### 8. Tax-rate instruments (au_pac.mod:3039, 3042, 3080, 3049)

Live:
```
tau_GST_gap   = rho_tau_GST*tau_GST_gap(-1)   + alpha_tau*yhat_au(-1) + eps_tau_GST;
tau_PAYG_gap  = rho_tau_PAYG*tau_PAYG_gap(-1) + alpha_tau*yhat_au(-1) + eps_tau_PAYG;
tau_CIT_gap   = rho_tau_CIT*tau_CIT_gap(-1)   + alpha_tau*yhat_au(-1) + eps_tau_CIT;
tau_stamp_gap = rho_tau_stamp*tau_stamp_gap(-1) + eps_stamp;
```
$$\tau^j_{gap,t} = \rho_{\tau,j}\,\tau^j_{gap,t-1} + \alpha_\tau\,\hat y^{au}_{t-1} + \varepsilon^{\tau,j}_t,\quad j\in\{GST,PAYG,CIT\};\qquad \tau^{stamp}_{gap,t}=\rho_{\tau,stamp}\tau^{stamp}_{gap,t-1}+\varepsilon^{stamp}_t$$

GST/PAYG/CIT are persistent rate gaps with a revenue-side automatic stabiliser (`alpha_tau·yhat_au`:
rates rise in booms). Stamp duty is a **pure policy lever** (no stabiliser term).

**Where the tax gaps act (live wiring):**
- `tau_GST_gap` → CPI: `pi_c = ... + alpha_GST*tau_GST_gap + ...` (au_pac.mod:2795).
- `tau_GST_gap` → non-mining VA price belief proxy `piQ_hat` via `a_pQ_GST` (au_pac.mod:1786).
- `tau_PAYG_gap` → consumption: `−alpha_PAYG*(tau_PAYG_gap − tau_PAYG_gap(-1))` in
  `dln_c_star_bar` (au_pac.mod:2554); also `a_c_PAYG` in `c_hat` (au_pac.mod:1814) and into
  `wt_H_real_gap`/`tr_H_real_gap` via `alpha_wtH_tau`/`alpha_tr_tau`.
- `tau_CIT_gap` → non-mining user cost of capital: `uc_k = ... + alpha_CIT*tau_CIT_gap`
  (au_pac.mod:2558).
- `tau_stamp_gap` → house-price target capitalisation `−theta_stamp*tau_stamp_gap(-1)` in `ph_eq`
  (au_pac.mod:3138) and housing-turnover lock-in `−a_to_stamp*tau_stamp_gap(-1)` in `to_gap`
  (au_pac.mod:3056). Real OTC rides `iotc = xriotc·ln_IH` (xriotc=0.32) — described only in the
  comment at au_pac.mod:3046; there is **no live `iotc` equation** in this block.

### 9. Resource-fiscal satellite (au_pac.mod:2680-2682)

Live:
```
rev_res_gap  = chi_cit_gdp*pcom_level + chi_roy_gdp*pcom_level(-1);
gov_debt_res = gov_debt_res(-1) - rev_res_gap;
```
$$rev^{res}_t = \chi_{CIT}\,pcom^{lvl}_t + \chi_{roy}\,pcom^{lvl}_{t-1},\qquad gov\_debt^{res}_t = gov\_debt^{res}_{t-1}-rev^{res}_t$$

Commodity windfall → company-tax + royalty revenue (pp-of-GDP), cumulating into a resource-debt
tracker. **Report-only**, deliberately NOT routed through the CIT *rate* `tau_CIT_gap` (which feeds
user cost — booms would turn contractionary). As of the 2026-06-25 P2 migration it reads the
commodity price **LEVEL** `pcom_level` (not the gap), so a *permanent* ToT durably lifts the flow
(sovereign-fund accumulation). Bit-identical for transitory shocks.

### 10. Financing block — transfers, balances, wealth (au_pac.mod:2960-2996)

Live (key rows):
```
tau_F = (1-rho_stab_1)*tau_F(-1) + rho_stab_1*tau_F_ss;
tau_N = (1-rho_stab_1)*tau_N(-1) + rho_stab_1*tau_N_ss;
tau_G = (1-rho_stab_1)*tau_G(-1) + rho_stab_1*tau_G_ss - 0.05*yhat_au + kappa_debt*(w_G(-1)-w_G_ss);
b_G   = -w_gc*(dln_g-g_g) - w_gi*(dln_ig-g_g) + 0.30*yhat_au - (tau_G-tau_G_ss) + (i_G-(i_ss+tp_ss))*w_G_ss;
w_G   = 0.98*w_G(-1) + 0.02*w_G_ss + b_G;
b_ROW = -(b_F + b_G + b_H + b_N);
```
$$\tau^G_t = (1-\rho_{s1})\tau^G_{t-1}+\rho_{s1}\tau^G_{ss} - 0.05\,\hat y^{au}_t + \kappa_{debt}\,(w_{G,t-1}-w^G_{ss})$$

The **debt-stabilising transfer rule**: government transfers error-correct toward a net-government-
wealth target `w_G_ss = −1.6` at speed `kappa_debt = 0.05` (debt rising → lower transfers → balance
recovers), plus a `−0.05·yhat_au` automatic stabiliser. The sector balances `b_*` and wealth stocks
`w_*` close stock-flow-consistently (`b_ROW` is the residual rest-of-world balance). **The entire
block feeds nothing live** — it is internally consistent reporting; transfers DO reach the household
income identity `yf_H` (au_pac.mod:2955) but `yf_H` itself is report-only.

---

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `rho_g` | 0.85 | Govt-consumption growth AR | **CALIBRATED** — OLS gave −0.19 (t=−2.3); calibrated as a structural device because the level-EC form is data-rejected | au_pac.mod:1287; results_govt_ec.txt |
| `phi_g` | −0.10 | Countercyclical response to `yhat_au` | **CALIBRATED** — OLS gave +0.0056 (t=1.6), wrong sign/insig; calibrated small countercyclical + disclosed | au_pac.mod:1288; results_govt_ec.txt |
| `b0_g` | 0.05 | Govt level-EC speed to potential (SS-neutrality device) | **CALIBRATED** — OLS gave 0.0017 (t=0.1); G/Y not cointegrated | au_pac.mod:1289; results_govt_ec.txt |
| `rho_ig` | 0.85 | Govt-investment growth AR | CALIBRATED (mirror of `rho_g`) | au_pac.mod:1297 |
| `b_ig` | 0.05 | Govt-investment level-EC speed | CALIBRATED (mirror of `b0_g`) | au_pac.mod:1298 |
| `w_g` | 0.24 | Total govt demand weight (= `w_gc`+`w_gi`) | CALIBRATED (ABS expenditure share) | au_pac.mod:1293 |
| `w_gc` | 0.20 | Govt CONSUMPTION (GFCE) weight | CALIBRATED (ABS) | au_pac.mod:1295 |
| `w_gi` | 0.04 | Govt INVESTMENT (public GFCF) weight | CALIBRATED (ABS) | au_pac.mod:1296 |
| `g_g` | = `g_y` | Govt consumption+investment drift = BGP | IMPOSED (balanced-growth) | au_pac.mod:1128 |
| `delta_k_g` | 0.01229 | Public-services capital depreciation (= CFC/K) | CALIBRATED (ABS national-accounts ratio) | au_pac.mod:1336 |
| `kappa_qk_g` | 0.1079 | Public-capital output elasticity = capital COST share CFC/(COE+CFC) | IMPOSED-theory-target (cost-share = elasticity at cost) | au_pac.mod:1337 |
| `w_nm_g` | 0.581727 | G → non-market routing share (non-market VA content of G) | CALIBRATED-from-io_bridge (hard constraint `w_nm_g·w_g ≤ w_qn_nmk`) | au_pac.mod:1402 |
| `theta_g_nmk` | 0.629234 (= `w_nm_g·w_gc/w_qn_nmk`) | Own-production loading; **RETIRED from potential** (provenance only since 2026-06-24) | DERIVED | au_pac.mod:1405; computed 0.581727·0.20/0.1849 |
| `rho_pg` | 0.0 | Govt-deflator AR (none) | CALIBRATED | au_pac.mod:1284 |
| `alpha_pg` | 0.54 | Public-sector wage share in `pi_g` | CALIBRATED (national-accounts COE share) | au_pac.mod:1285 |
| `prod_pub` | 0.0 | Public-sector productivity growth (Baumol) | IMPOSED (≈0) | au_pac.mod:1150 |
| `alpha_tau` | 0.05 | Revenue-side automatic stabiliser (tax gaps on lagged `yhat_au`) | CALIBRATED | au_pac.mod:1151 |
| `rho_tau_GST` | 0.90 | GST rate-gap persistence | CALIBRATED (policy-durable) | au_pac.mod:3709 |
| `rho_tau_PAYG` | 0.92 | PAYG rate-gap persistence | CALIBRATED | au_pac.mod:3710 |
| `rho_tau_CIT` | 0.94 | CIT rate-gap persistence | CALIBRATED | au_pac.mod:3711 |
| `rho_tau_stamp` | 0.95 | Stamp-duty rate-gap persistence | CALIBRATED (most durable; no stabiliser) | au_pac.mod:3713 |
| `alpha_GST` | 0.05 | GST gap → CPI loading | CALIBRATED | au_pac.mod:3714 |
| `alpha_PAYG` | 0.10 | PAYG gap → consumption drag | CALIBRATED | au_pac.mod:3715 |
| `alpha_CIT` | 0.02 | CIT gap → non-mining user cost | CALIBRATED | au_pac.mod:3716 |
| `theta_stamp` | 2.0 | Stamp-duty capitalisation into `ph_eq` (house price) | CALIBRATED | au_pac.mod:1727 |
| `xriotc` | 0.32 | OTC / dwelling-investment ratio (PEER-A `iotc=xriotc·idw`) | CALIBRATED (ABS 5206 A2304099V/A2304098T) | au_pac.mod:3712 |
| `chi_cit_gdp` | 0.011 | CIT resource windfall, pp-of-GDP per pp commodity | **ESTIMATED-backed**: CIT-gap~commodity-gap elasticity +0.24 (t=3.8) × ~4.5% CIT/GDP share | au_pac.mod:1417; results_tot_fiscal_channels.txt |
| `chi_roy_gdp` | 0.009 | Royalty windfall, pp-of-GDP per pp commodity (lagged 1q) | CALIBRATED (PEER-A form; ABS 5512 GFS estimation is a flagged TODO) | au_pac.mod:1418 |
| `rho_stab_1` | 0.1 | Financing transfer-rule reversion speed | CALIBRATED | au_pac.mod:1503 |
| `kappa_debt` (transfer rule) | 0.05 | Debt-stabilising transfer-rule speed (`tau_G` → `w_G_ss`) | CALIBRATED | au_pac.mod:1505 |
| `w_F_ss` | −2.8 | Firm net-wealth target | CALIBRATED | au_pac.mod:1497 |
| `w_G_ss` | −1.6 | Government net-wealth target | CALIBRATED | au_pac.mod:1498 |
| `w_N_ss` | 0.08 | RoW/other net-wealth target | CALIBRATED | au_pac.mod:1499 |
| `tau_F_ss` | 0.026 | Firm-transfer SS | CALIBRATED | au_pac.mod:1500 |
| `tau_G_ss` | 0.16 | Govt-transfer SS | CALIBRATED | au_pac.mod:1501 |
| `tau_N_ss` | 0.00026 | RoW-transfer SS | CALIBRATED | au_pac.mod:1502 |

> NOTE on `kappa_debt`: the symbol is declared once (au_pac.mod:900) and assigned twice
> (au_pac.mod:810 and 1505 both = 0.05). In this block it denotes the transfer-rule speed; the
> housing/wealth block reuses the same symbol/value as the net-housing-equity debt loading. Both = 0.05.

---

## Shocks (name | what it perturbs | std)

| Name | Perturbs | Std | Source |
|------|----------|-----|--------|
| `eps_g` | Govt-CONSUMPTION growth (fraction class) | 0.003 | au_pac.mod:3837 |
| `eps_ig` | Govt-INVESTMENT growth (~2× `eps_g`, calibrated) | 0.006 | au_pac.mod:3838 |
| `eps_pg` | Govt-deflator inflation (percent class) | 0.5 | au_pac.mod:3839 |
| `eps_tau_GST` | GST rate gap (fraction) | 0.001 | au_pac.mod:3867 |
| `eps_tau_PAYG` | PAYG rate gap (fraction) | 0.002 | au_pac.mod:3868 |
| `eps_tau_CIT` | CIT rate gap (fraction) | 0.003 | au_pac.mod:3869 |
| `eps_stamp` | Stamp-duty rate gap (fraction; report-only in Option A) | 0.001 | au_pac.mod:3870 |
| `eps_tau_prop` | Property/land-tax rate gap (housing block, adjacent) | 0.0005 | au_pac.mod:3857 |

Shock group `'Fiscal'` = `eps_g, eps_ig, eps_pg, eps_tau_GST, eps_tau_PAYG, eps_tau_CIT`
(au_pac.mod:3922). `eps_stamp`/`eps_tau_prop` sit in the housing group.

---

## Reference-model counterpart

- **FR-BDF (wp736) / wp1044 update (ref TBD on page):** FR-BDF eq. 42 is a fiscal rule of the same
  family (G error-correcting to a potential anchor with a cyclical term). AU-PAC keeps the *form*
  but **calibrates** the coefficients because the AUS data reject the level-EC behaviourally
  (results_govt_ec.txt). AU adds an explicit consumption/investment split (`w_gc`/`w_gi`) and a
  public-capital PIM not separately modelled in single-sector FR-BDF.
- **ECB-MC (wp3119):** the level-EC "G a constant share of potential, error-correcting like every
  component" framing is the ECB-MC house style; AU-PAC's `g_hat = ln_QN` target mirrors it.
- **PEER-A:** the non-market sector is a single **demand-determined HUC** industry with cost-plus
  public ULC and own-production weights in I-O demand — this is exactly the route AU-PAC adopted in
  the 2026-06-24 demand-determined rebuild (`dln_Q_nmk_dem` with the `w_gc·w_nm_g` govt leg). The
  OTC/iotc treatment (`iotc = xriotc·idw`) and the stamp-duty capitalisation/turnover-lock-in are
  also PEER-A templates. PEER-A differs in having an explicit live government financing/debt block;
  AU-PAC keeps its financing block report-only and gates the live debt channel.
- **PEER-B:** government VA = cost of fixed capital on public capital (no public productivity); AU-PAC
  follows PEER-B on `pi_g` Baumol (`prod_pub = 0`) and the cost-share elasticity `kappa_qk_g`.
- **ECB-BASE / ECB-(RE)BASE:** ref TBD for the specific fiscal-rule coefficients.

How AU differs in one line: **the fiscal rule is calibrated-structural (data-rejects behaviour),
the non-market provision is demand-determined PEER-A-style, and the entire financing/debt block is
report-only with the live sovereign-debt channel data-gated.**

---

## Staleness vs old paper (§4.11.1, AUSPAC_WORKING_PAPER.md:1705-1713)

The old §4.11.1 is **substantially stale**. Concrete corrections:

1. **`theta_g_nmk` value AND role are wrong.** Old paper (line 1709) says
   `theta_g_nmk = w_nm,g·w_gc/w_qn,nmk = 0.7551` and that the expansion works because this share of
   the spending flow "lands in non-market value-added growth" via the **POTENTIAL/supply route**.
   LIVE: `theta_g_nmk = 0.629234` (au_pac.mod:1405; recompute 0.581727·0.20/0.1849), and it is
   **RETIRED from potential** — the 2026-06-24 demand-determined rebuild moved the own-production
   driver to the **DEMAND aggregate** `dln_Q_nmk_dem` as `w_gc·w_nm_g` (au_pac.mod:2909). The 0.7551
   figure (and the implied `w_gc` that produced it) is from a pre-rebuild vintage. The task header's
   "0.7551 / 0.5817" pair conflates the stale `theta_g_nmk`=0.7551 with the current `w_nm_g`=0.5817
   — neither is the current `theta_g_nmk`=0.6292.

2. **Govt deflator is missing entirely from §4.11.1, and the version mentioned elsewhere is wrong.**
   The header comment at au_pac.mod:1283 still says "pi_g = 0.54·(pi_w − dln_prod) + 0.46·pibar_au".
   The LIVE deflator (au_pac.mod:2839) regresses on **public-sector wage `pi_w_nmk`** (a distinct
   AR(1) of `pi_w`, au_pac.mod:2184), not aggregate `pi_w`. The new section must document
   `pi_g`, `p_Qg_level`, `pi_w_nmk`, `rho_pg=0`, `alpha_pg=0.54`, `prod_pub=0`.

3. **Tax instruments and the resource-fiscal level-vs-gap switch are stale/incomplete.** The old
   §4.11.1 (line 1713) describes the resource satellite as reading the commodity **gap**
   (`pcom_gap`); the LIVE form reads the **level** `pcom_level` (au_pac.mod:2680, P2 2026-06-25) so a
   permanent ToT durably lifts revenue. The old paper does **not** document the four tax-rate
   instruments (`tau_GST/PAYG/CIT/stamp`), their `alpha_tau` automatic stabiliser, their wiring
   (`alpha_GST`→CPI, `alpha_PAYG`→consumption, `alpha_CIT`→user-cost, `theta_stamp`→house price), nor
   the OTC/stamp-duty additions (`xriotc`, `theta_stamp`, turnover lock-in) — all post-2026-06-19.

Lesser staleness: the IRF magnitudes quoted in old §4.11.1 (`ln Q +1.49% @Q40`, `−0.011% @Q7`) are
pre-rebuild and pre-TFP-1:1 and should be re-run, not transcribed.

---

## Reusable framing (old-paper prose worth keeping)

- The framing that **fiscal demand is a genuine behavioural level-error-correcting process** whose
  level-EC term "kills the permanent demand drift an `eps_g` impulse otherwise injected and makes
  the long run steady-state-neutral" (line 1709) — still accurate and well-put.
- The narrative that **a government-spending expansion is supply-side (own-production), not a demand
  boom**; "a tax-financed provision expansion is supply-side, not a demand boom" (line 1709) — keep,
  but re-attribute the mechanism to the DEMAND aggregate route, not potential.
- The **debt-stabilising transfer-rule + report-only financing block** description (line 1711),
  including the explicit "feeds no live behavioural equation → bit-identical to the headline IRFs"
  and "the live fiscal-debt channel stays data-gated" — accurate and worth keeping verbatim.
- The **resource-fiscal satellite** prose (line 1713) — `chi_CIT` estimation provenance (+0.24,
  t=3.8), the deliberate non-routing through the CIT rate, the "fiscal honesty without a demand
  impulse" framing — keep, but update gap→level.
- The honest "OLS rejected the behavioural form, so we calibrate + disclose" stance (matches
  results_govt_ec.txt) — keep; it is the cleanest example of the project's coefficient policy.
