# Demand deflators: the eight two-step ECMs and permanent ERPT

*Provenance spec for the ground-up paper rewrite. Every number is transcribed from `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt` with a `file:line` citation. Live file read 2026-06-28.*

## Purpose and role in the model

This block converts the model's *real* expenditure and value-added quantities into *nominal* prices. It does three jobs:

1. **FX-bearing price-LEVEL infrastructure.** AU-PAC is a gap/deviation model (max|SS| = 0), but FR-BDF deflators error-correct toward *level* cointegrating relationships. The port resolves this with backward random-walk price *levels* that live off the gap manifold — `e_level` (nominal FX, AUD price of USD), `pcm_f_level` (foreign commodity USD), `pcm_aud_level = pcm_f_level + e_level`, `p_oil_usd_level`, `p_oil_aud_level = p_oil_usd_level + e_level`. Each carries a single unit root (BK-tolerated) and enters the model **only through stationary ECM target differences** — never as a jumper, gap, or belief-VAR regressor — so the Blanchard–Kahn count is unchanged in every regime (`au_pac.mod:1221`, `1668`).
2. **Eight two-step Engle–Granger ECM deflators.** Each demand component's deflator error-corrects toward an FX-bearing cointegrating *price level*: P-A consumption, P-B energy import, P-C the price-level foundation, P-D non-energy import, P-E export, P-F VA-price↔real-RER (documented in the VA-price block, listed here for completeness), P-G government, plus business- and housing-investment deflators.
3. **CPI composition.** Headline CPI `pi_au` is a structural aggregate of estimated food/energy/core/rent legs, reading a *domestic* VA-inflation concept `piQ_dom` (ex-mining) so that iron-ore export prices never enter household prices.

The deliverable is a **permanent exchange-rate pass-through** (ERPT): a permanent FX move passes through *permanently* to nominal prices while long-run monetary neutrality (transitory FX under a monetary shock) is preserved by construction.

## Variables (name | meaning | units class)

| Name | Meaning | Units class |
|------|---------|-------------|
| `e_level` | Nominal FX LEVEL (AUD price of USD); random walk | LT_RW deflator (percent-x1, accumulated %/q) |
| `de_level` | PPP-drift companion of `e_level` (reporting-only) | percent-x1 |
| `pcm_f_level` | Foreign commodity price LEVEL in USD; random walk | LT_RW |
| `pcm_aud_level` | Commodity price LEVEL in AUD = `pcm_f_level + e_level` | LT_RW |
| `p_oil_usd_level` | Oil/commodity price LEVEL in USD; random walk + permanent ToT | LT_RW |
| `p_oil_aud_level` | Oil price LEVEL in AUD = `p_oil_usd_level + e_level` | LT_RW |
| `p_C_level` | Consumer-price LEVEL accumulator | LT_P (trends at pi_ss_au) |
| `p_C_star_level` | Consumer-price LR cointegrating target level | LT_P |
| `p_M_ne_level` / `p_M_ne_star_level` | Non-energy import price level / target | LT_P |
| `p_M_e_level` / `p_M_e_star_level` | Energy import price level / target | LT_P |
| `p_M_level` | Composite import price level (= w_ne·ne + w_e·e legs via pi_m) | LT_P |
| `p_X_level` / `p_X_star_level` | Export price level / target | LT_P |
| `p_IB_level` / `p_IB_star_level` | Business-investment deflator level / target | LT_P |
| `p_IH_level` / `p_IH_star_level` | Housing-investment deflator level / target | LT_P |
| `p_Qg_level` | Government VA-price level (= ∫pi_g) | LT_P |
| `pQ_level_nm` | Non-mining VA-price keystone level (drives the targets) | LT_P |
| `pi_c` | Consumer-price inflation (core consumption deflator), %/q | percent-x1 |
| `pi_m_ne`, `pi_m_e`, `pi_m` | Non-energy / energy / composite import inflation | percent-x1 |
| `pi_x` | Export-price inflation | percent-x1 |
| `pi_ib`, `pi_ih` | Business- / housing-investment deflator inflation | percent-x1 |
| `pi_g` | Government-deflator inflation | percent-x1 |
| `pi_au` | Headline CPI inflation, %/q | percent-x1 |
| `piQ_dom` | Domestic (ex-mining) VA-price inflation | percent-x1 |
| `pi_au_food`, `pi_au_energy`, `pi_au_core` | CPI component legs | percent-x1 |
| `pi_au_trad`, `pi_au_nontrad`, `pi_au_trim` | Tradeables / non-tradeables / trimmed-mean (report-only) | percent-x1 |
| `pi_Q_dw` | Dwelling rent deflator inflation (feeds CPI rent leg) | percent-x1 |
| `s_bar` | Permanent Dutch-disease RER trend = −theta_rer_com·pcom_bar | percent-x1 (level, I(1)) |
| `eps_tot_perm` | Permanent ToT/commodity-price-LEVEL innovation | — (shock) |

Sign convention: `s_gap`/`s_bar`/`e_level` UP = AUD **depreciation**.

## Equations (live transcription → LaTeX → plain-English)

### FX-bearing price-level infrastructure (P-C foundation)

**`pcm_f_level`** (`au_pac.mod:2380-2381`)
```
pcm_f_level = pcm_f_level(-1) + eps_pcm_f;
```
$$pcm^{f,lvl}_t = pcm^{f,lvl}_{t-1} + \varepsilon^{pcm_f}_t$$
Foreign commodity price (USD) as a driftless random walk; inert (only the permanent shock moves it).

**`e_level`** (`au_pac.mod:2383-2385`)
```
e_level = e_level(-1) + eps_e_perm + ((s_bar + s_gap) - (s_bar(-1) + s_gap(-1)));
```
$$e^{lvl}_t = e^{lvl}_{t-1} + \varepsilon^{e}_{perm,t} + \big[(\bar s_t + s^{gap}_t) - (\bar s_{t-1} + s^{gap}_{t-1})\big]$$
Nominal FX carries the FULL real-RER change = permanent trend (`s_bar`) + transitory gap (`s_gap`) plus a permanent FX innovation. A monetary shock moves `s_gap` but reverts it ⇒ **zero permanent FX move** ⇒ Q200 neutrality preserved. A permanent ToT appreciation (`s_bar`↓) durably lowers `e_level`. The permanent leg flows on to `pcm_aud_level`/`p_oil_aud_level`/`pi_Q_m`/`pQ_level_nm`/`pi_au_trad` via `e_level` (they read `e_level`, not `s_gap`) — nominal consistency.

**`pcm_aud_level`** (`au_pac.mod:2399-2400`)
```
pcm_aud_level = pcm_f_level + e_level;
```
$$pcm^{aud,lvl}_t = pcm^{f,lvl}_t + e^{lvl}_t$$
Commodity competitor price in AUD = foreign USD price + FX.

**`p_oil_usd_level`** (`au_pac.mod:2402-2403`)
```
p_oil_usd_level = p_oil_usd_level(-1) + dln_pcom + eps_tot_perm;
```
$$p^{oil,usd,lvl}_t = p^{oil,usd,lvl}_{t-1} + \Delta\ln pcom_t + \varepsilon^{tot}_{perm,t}$$
Oil/commodity USD level accumulates the transitory commodity-price change plus a **permanent** ToT innovation that re-levels the export & energy-import targets; the real gap stays neutral.

**`p_oil_aud_level`** (`au_pac.mod:2405-2406`)
```
p_oil_aud_level = p_oil_usd_level + e_level;
```
$$p^{oil,aud,lvl}_t = p^{oil,usd,lvl}_t + e^{lvl}_t$$
Oil price in AUD.

**`s_bar`** (`au_pac.mod:2064-2065`) — permanent Dutch-disease RER trend
```
s_bar = - theta_rer_com * pcom_bar;
```
$$\bar s_t = -\theta^{rer}_{com}\,\overline{pcom}_t$$
The equilibrium real exchange rate appreciates with the permanent commodity-price trend (`s_bar`<0 = appreciation). Enters ONLY the I(1) export/import LEVEL targets and `e_level` — never the stationary `s_gap` or any growth equation (the reverted attempt that blew up moments).

### General form (each demand deflator)

$$\pi^j_t = \rho_j\,\pi^j_{t-1} + \alpha_j\,\pi^Q_t + (1-\rho_j-\alpha_j)\,\bar\pi^{au}_t + b^j_{sr}\,\Delta(\text{FX-lvl})_t + b^j_{ECM}\big(p^{j,*}_{t-1} - p^{j,lvl}_{t-1}\big) + \varepsilon^j_t$$

The realised level accumulates the deflator's deviation from the anchor plus the SS trend, e.g. `p_M_ne_level = p_M_ne_level(-1) + (pi_m_ne - pibar_au) + pi_ss_au` (`au_pac.mod:2786-2787`). At SS every FX level is constant, the cointegrating gap is 0, so the deflator inherits `pi_ss_au` (growth-neutral) — bit-identical to the old reduced forms in detrended dynamics.

### P-D — Non-energy import deflator (`au_pac.mod:2765-2769`)
```
p_M_ne_star_level = pQ_level_nm + (1 - beta0_pm) * (pcm_aud_level - pQ_level_nm_cyc);
pi_m_ne = rho_pm_ne*pi_m_ne(-1) + alpha_pm_ne*piQ + (1-rho_pm_ne-alpha_pm_ne)*pibar_au
          + b_sr_pm*(pcm_aud_level - pcm_aud_level(-1)) + b_ECM_pm_ne*(p_M_ne_star_level(-1) - p_M_ne_level(-1)) + eps_pm_ne;
```
$$p^{M,ne,*}_t = \beta^{pm}_0\,pQ^{lvl}_{nm,t} + (1-\beta^{pm}_0)\,pcm^{aud,lvl}_t$$
$$\pi^{M,ne}_t = \rho_{pm,ne}\pi^{M,ne}_{t-1} + \alpha_{pm,ne}\pi^Q_t + (1-\rho_{pm,ne}-\alpha_{pm,ne})\bar\pi^{au}_t + b^{pm}_{sr}\Delta pcm^{aud,lvl}_t + b^{ne}_{ECM}\big(p^{M,ne,*}_{t-1}-p^{M,ne,lvl}_{t-1}\big) + \varepsilon^{pm,ne}_t$$
Import price error-corrects toward a mix of domestic VA price and the FX-bearing AUD competitor price; fast short-run pass-through onto the *change* in `pcm_aud_level` (at-the-dock ERPT). Replaced the perverse contemporaneous flow `beta_pm_ne·s_gap` (OLS −8.59 pathology).

### P-B — Energy import deflator (`au_pac.mod:2772-2779`)
```
p_M_e_star_level = pQ_level_nm + beta0_pm_e * (p_oil_aud_level - pQ_level_nm_cyc);
pi_m_e = rho_pm_e*pi_m_e(-1) + alpha_pm_e*piQ + (1-rho_pm_e-alpha_pm_e)*pibar_au
         + b_sr_pm_e*(p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_pm_e*(p_M_e_star_level(-1) - p_M_e_level(-1)) + eps_pm_e;
```
$$p^{M,e,*}_t = \beta^{pm,e}_0\,p^{oil,aud,lvl}_t + (1-\beta^{pm,e}_0)\,pQ^{lvl}_{nm,t}$$
$$\pi^{M,e}_t = \rho_{pm,e}\pi^{M,e}_{t-1} + \alpha_{pm,e}\pi^Q_t + (1-\rho_{pm,e}-\alpha_{pm,e})\bar\pi^{au}_t + b^{pm,e}_{sr}\Delta p^{oil,aud,lvl}_t + b^{e}_{ECM}\big(p^{M,e,*}_{t-1}-p^{M,e,lvl}_{t-1}\big) + \varepsilon^{pm,e}_t$$
Energy imports (overwhelmingly oil) error-correct to oil-in-AUD; high oil-dominated pass-through (the largest of the permanent FX elasticities). Composite import deflator: `pi_m = w_m_ne*pi_m_ne + w_m_e*pi_m_e` (`au_pac.mod:2782-2783`).

### P-E — Export deflator (`au_pac.mod:2806-2813`)
```
p_X_star_level = pQ_level_nm + (1 - w_px_va) * (p_oil_aud_level - pQ_level_nm_cyc);
pi_x = rho_px*pi_x(-1) + alpha_px*piQ + (1-rho_px-alpha_px)*pibar_au
       + b_sr_px*(p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_px*(p_X_star_level(-1) - p_X_level(-1)) + eps_px;
```
$$p^{X,*}_t = w^{px}_{va}\,pQ^{lvl}_{nm,t} + (1-w^{px}_{va})\,p^{oil,aud,lvl}_t$$
$$\pi^X_t = \rho_{px}\pi^X_{t-1} + \alpha_{px}\pi^Q_t + (1-\rho_{px}-\alpha_{px})\bar\pi^{au}_t + b^{px}_{sr}\Delta p^{oil,aud,lvl}_t + b^{px}_{ECM}\big(p^{X,*}_{t-1}-p^{X,lvl}_{t-1}\big) + \varepsilon^{px}_t$$
Australia is a commodity price-taker: export prices track the world commodity price in AUD almost mechanically (the SR pass-through is the best-identified coefficient in the block, t=27).

### P-A — Consumption deflator (`au_pac.mod:1965-1967`, `2789-2795`)
```
p_C_star_level = (1 - omega_pc) * pQ_level_nm + omega_pc * p_M_ne_level;
pi_c = (1 - omega_pc)*(w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g)
       + omega_pc*pi_m_ne + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc;
```
$$p^{C,*}_t = (1-\omega_{pc})\,pQ^{lvl}_{nm,t} + \omega_{pc}\,p^{M,ne,lvl}_t$$
$$\pi^c_t = (1-\omega_{pc})\big[w^{c}_{nm}\,\Delta pQ^{lvl}_{nm,t} + w^{c}_{nmk}\,\pi^g_t\big] + \omega_{pc}\,\pi^{M,ne}_t + b^{pc}_{ECM}\big(p^{C,*}_{t-1}-p^{C,lvl}_{t-1}\big) + \alpha_{GST}\,\tau^{GST}_{gap,t} + \varepsilon^{pc}_t$$
Core consumer inflation = fast-pass-through composite (contemporaneous non-mining-MARKET VA inflation `w_c_nm_core` + non-market-PUBLIC price `pi_g` at `w_c_nmk_core`, blended at core-HFCE weights, + the non-energy import leg at `omega_pc`) **plus** a lagged price-LEVEL error-correction to `p_C_star`, **plus** a GST-rate-gap pass-through. The level anchor pins the consumer-price LEVEL so the forward VA-price PAC jumper cannot leave it indeterminate under full MCE — serves all three regimes. CPI target uses the *non-energy* import price (FR-BDF wp1044 §3.6.1).

### Investment deflators (`au_pac.mod:1973-1974`, `1980-1981`, `2797-2803`)
```
p_IB_star_level = omega_pib * pQ_level_nm + (1 - omega_pib) * p_M_level;
pi_ib = rho_pib*pi_ib(-1) + alpha_pib*piQ + beta_pib_m*pi_m + (1-rho_pib-alpha_pib-beta_pib_m)*pibar_au
        + b_ECM_pib*(p_IB_star_level(-1) - p_IB_level(-1)) + eps_pib;
p_IH_star_level = omega_pih * pQ_level_nm + (1 - omega_pih) * p_M_level;
pi_ih = rho_pih*pi_ih(-1) + alpha_pih*piQ + beta_pih_m*pi_m + (1-rho_pih-alpha_pih-beta_pih_m)*pibar_au
        + b_ECM_pih*(p_IH_star_level(-1) - p_IH_level(-1)) + eps_pih;
```
$$p^{IB,*}_t = \omega_{pib}\,pQ^{lvl}_{nm,t} + (1-\omega_{pib})\,p^{M,lvl}_t,\qquad p^{IH,*}_t = \omega_{pih}\,pQ^{lvl}_{nm,t} + (1-\omega_{pih})\,p^{M,lvl}_t$$
Business- and housing-investment deflators error-correct toward import-weighted level targets; their import linkage runs through the composite `p_M_level`, not a dedicated FX competitor level. Housing-inv deflator is reporting-only (`omega_pih=0.9626`: dwellings are domestically produced, so the deflator tracks the GDP deflator ≈1:1).

### P-G — Government deflator (`au_pac.mod:2838-2839`)
```
pi_g = rho_pg*pi_g(-1) + alpha_pg*(pi_w_nmk - prod_pub) + (1-rho_pg-alpha_pg)*pibar_au + eps_pg;
```
$$\pi^g_t = \rho_{pg}\pi^g_{t-1} + \alpha_{pg}(\pi^{w,nmk}_t - \Delta\ln prod^{pub}_t) + (1-\rho_{pg}-\alpha_{pg})\bar\pi^{au}_t + \varepsilon^{pg}_t$$
The one **mechanical** FR-BDF rule: government output prices track public-sector unit labour costs (public-sector wage growth `pi_w_nmk` net of Baumol productivity `prod_pub`≈0) with weight `alpha_pg`, the residual anchored on trend inflation. With `rho_pg=0`: `pi_g = 0.54·(pi_w_nmk−prod_pub) + 0.46·pibar_au`.

### CPI composition

**`piQ_dom`** (`au_pac.mod:2012-2015`) — domestic VA-inflation concept
```
piQ_dom = ((pQ_level - pQ_level(-1) - pi_ss_au) - w_pq_m*(p_Qm_level - p_Qm_level(-1))) / (1 - w_pq_m) + pi_ss_au;
```
$$\pi^{Q,dom}_t = \frac{(\Delta pQ^{lvl}_t - \pi^{ss}) - w^{pQ}_m\,\Delta p^{Qm}_{lvl,t}}{1 - w^{pQ}_m} + \pi^{ss}$$
Composite VA-price inflation EXCLUDING the mining slice (export prices households never pay), renormalised to the domestic basket. Consumed by food/trimmed-mean SR legs; producer-side stays on aggregate `piQ`.

**Headline CPI `pi_au`** (`au_pac.mod:1955-1956`)
```
pi_au = w_cpi_food*pi_au_food + w_cpi_energy*pi_au_energy + w_cpi_rent*(pibar_au + pi_Q_dw)
        + (1 - w_cpi_food - w_cpi_energy - w_cpi_rent)*pi_au_core;
```
$$\pi^{au}_t = w^{cpi}_{food}\pi^{food}_t + w^{cpi}_{energy}\pi^{energy}_t + w^{cpi}_{rent}(\bar\pi^{au}_t + \pi^{Q,dw}_t) + (1-w^{cpi}_{food}-w^{cpi}_{energy}-w^{cpi}_{rent})\pi^{core}_t$$
Structural aggregate of estimated food/energy/core legs plus a convex rent leg. SS-exact.

**Component legs** (`au_pac.mod:3001-3020`)
```
pi_au_food = rho_food*pi_au_food(-1) + (1-rho_food)*(delta_food_piQ*piQ_dom + (1-delta_food_piQ)*pibar_au + delta_food_pcom*(dln_pcom + e_level - e_level(-1)));
pi_au_energy = delta_energy_pm*pi_m + (1-delta_energy_pm)*pibar_au + delta_energy_pcom*(dln_pcom + e_level - e_level(-1));
pi_au_core = pi_c + eps_pi;
pi_au_trad = delta_trad_pm*pi_m + (1-delta_trad_pm)*pibar_au + delta_trad_pcom*(dln_pcom + e_level - e_level(-1)) + delta_trad_s*s_gap;
pi_au_nontrad = (pi_au - w_cpi_trad*pi_au_trad)/(1 - w_cpi_trad);
pi_au_trim = rho_trim*pi_au_trim(-1) + (1-rho_trim)*(delta_trim_piQ*piQ_dom + (1-delta_trim_piQ)*pibar_au);
```
Food reads `piQ_dom` (domestic VA) + a world-commodity-in-AUD leg; energy reads import inflation + commodity-in-AUD; core IS the consumption deflator `pi_c` + a CPI residual; trad/nontrad/trim are report-only HICP-style decompositions. Commodity legs are USD converted to AUD via `dln_pcom + Δe_level`.

**Rent deflator `pi_Q_dw`** (`au_pac.mod:2289-2292`)
```
pi_Q_dw = rho_pdw*pi_Q_dw(-1) + phi_w_pdw*pi_w_gap + eps_pdw;
p_Qdw_level = p_Qdw_level(-1) + pi_Q_dw;
```
$$\pi^{Q,dw}_t = \rho_{pdw}\pi^{Q,dw}_{t-1} + \phi^w_{pdw}\,\pi^{w,gap}_t + \varepsilon^{pdw}_t$$
Dwelling rent deflator with a contemporaneous wage pass-through (strictly downstream of `pi_w`, no simultaneity loop); feeds the CPI rent leg.

## Parameters (name | value | role | status | source)

### FX/level infrastructure & VA-price closure
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `theta_rer_com` | 0.107 | Permanent Dutch-disease RER↔commodity elasticity (s_bar = −θ·pcom_bar) | ESTIMATED (cointegrating ln_TWI~ln_pcom levels elasticity, `estimate_rer_commodity.m`) | `au_pac.mod:1212` |
| `theta_rer` | 0.0067 | VA-price→real-RER EC speed (P-F); low FX pass-through on domestic VA | ESTIMATED (t≈5.0, §4.3) | `au_pac.mod:1275` |
| `pi_ss_au` | 0.625 | SS AU inflation %/q (~2.5% p.a.); the single deflator-trend anchor | CALIBRATED (RBA target) | `au_pac.mod:1109` |
| `pi_ss_us` | 0.5 | SS US inflation %/q | CALIBRATED | `au_pac.mod:1110` |

### P-D non-energy import
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `beta0_pm` | 0.44 | VA-price weight in LR target; (1−β0)=0.56 LR FX pass-through | IMPOSED-theory (FR-BDF; AU free est 0.4255 t=11.5, EG-ADF −2.77 borderline) | `au_pac.mod:1464`; `results_import_price_ecm.txt` |
| `b_ECM_pm_ne` | 0.0255 | ECM speed | ESTIMATED (t=−2.27, T=223, 1970Q2–2025Q4) | `au_pac.mod:1465`; `results_import_price_ecm.txt` |
| `b_sr_pm` | 0.5494 | Short-run FX pass-through on Δpcm_aud (at-the-dock ERPT) | ESTIMATED (t=−15.14, R²=0.575) | `au_pac.mod:1466`; `results_import_price_ecm.txt` |
| `rho_pm_ne` | 0.2230 | Persistence | ESTIMATED (standalone OLS) | `au_pac.mod:1461` |
| `alpha_pm_ne` | 0.0568 | VA-price loading | ESTIMATED (insig) | `au_pac.mod:1462` |
| `w_m_ne` | 0.95 | Non-energy share of imports | CALIBRATED (ABS) | `au_pac.mod:1436` |
| `w_m_e` | 0.05 | Energy share of imports | CALIBRATED | `au_pac.mod:1437` |

### P-B energy import
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `beta0_pm_e` | 0.80 | Oil-in-AUD weight in LR target | CALIBRATED-unidentified (no clean AU energy-import split; oil-dominated) | `au_pac.mod:1472` |
| `b_sr_pm_e` | 0.80 | Short-run pass-through on Δp_oil_aud | CALIBRATED | `au_pac.mod:1473` |
| `b_ECM_pm_e` | 0.10 | ECM speed (energy adjusts fast) | CALIBRATED | `au_pac.mod:1474` |
| `rho_pm_e` | 0.10 | Persistence | CALIBRATED | `au_pac.mod:1468` |
| `alpha_pm_e` | 0.05 | VA-price loading | CALIBRATED | `au_pac.mod:1469` |

### P-E export
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `w_px_va` | 0.32 | VA-price weight in LR target; (1−w)=0.68 on commodity-in-AUD | ESTIMATED-renormalised (AU free 0.2521/(0.2521+0.5163), t=5.02; EG-ADF −1.84 borderline) | `au_pac.mod:1270`; `results_export_price_ecm.txt` |
| `b_sr_px` | 0.5565 | Short-run commodity+FX pass-through on Δp_oil_aud | ESTIMATED (t=27.31, R²=0.90 — best-identified in block) | `au_pac.mod:1271`; `results_export_price_ecm.txt` |
| `b_ECM_px` | 0.0347 | ECM speed (the one borderline speed) | ESTIMATED (t=−1.53, insig; retained under OLS-over-cal convention) | `au_pac.mod:1272`; `results_export_price_ecm.txt` |
| `rho_px` | 0.0430 | Persistence | ESTIMATED (insig) | `au_pac.mod:1264` |
| `alpha_px` | −0.0333 | VA-price loading | ESTIMATED (insig, wrong-signed) | `au_pac.mod:1265` |
| `beta_px` | −0.2439 | RETIRED (FX now via p_oil_aud_level); kept declared | RETIRED | `au_pac.mod:1266` |
| `alpha_pcom` | 0.5843 | RETIRED (replaced by b_sr_px on Δp_oil_aud); kept declared | RETIRED | `au_pac.mod:1267` |

### P-A consumption
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `omega_pc` | 0.2162 | Import content of HFCE (core-CPI import weight) | ESTIMATED/IMPOSED (AU free Step-1 import weight 0.20≈FR-BDF 0.23; ABS 5209 I-O) | `au_pac.mod:1247`; `results_consumption_deflator_ecm.txt` |
| `b_ECM_pc` | 0.0888 | ECM speed | ESTIMATED (t=9.55, T=184, R²=0.76 — 2nd-best in block) | `au_pac.mod:3615`; `results_consumption_deflator_ecm.txt` |
| `w_c_nm_core` | 0.8484 | Core-consumption weight on non-mining-MARKET VA inflation | ESTIMATED/derived (Step-1 a_vapq 0.8575, t=59.7) | `au_pac.mod:1250` |
| `w_c_nmk_core` | 0.1516 | Core-consumption weight on non-market-PUBLIC price pi_g | derived (= 1 − w_c_nm_core) | `au_pac.mod:1251` |
| `rho_pc` | 0.67 | Consumption-deflator persistence (legacy SR slope) | ESTIMATED (CPI Phillips OLS) | `au_pac.mod:1246` |
| `alpha_GST` | 0.05 | GST-rate-gap pass-through into CPI | CALIBRATED | `au_pac.mod:3714` |

### Investment & government
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `omega_pib` | 0.678 | Domestic-VA weight in business-inv ECM target (= 1 − import content 0.322) | CALIBRATED (FR-BDF-anchored) | `au_pac.mod:1257` |
| `b_ECM_pib` | 0.07 | Business-inv deflator EC speed | CALIBRATED (FR-BDF) | `au_pac.mod:1256` |
| `rho_pib` | 0.4742 | Persistence | ESTIMATED | `au_pac.mod:1253` |
| `alpha_pib` | −0.0861 | VA-price loading | ESTIMATED (insig, wrong-signed) | `au_pac.mod:1254` |
| `beta_pib_m` | 0.0971 | Import-price loading | ESTIMATED | `au_pac.mod:1255` |
| `omega_pih` | 0.9626 | VA-price share of housing-inv ECM target | ESTIMATED (Step-1b convex weight 1.28→0.9626; t=107) | `au_pac.mod:1263`; `results_houseinv_deflator_ecm.txt` |
| `b_ECM_pih` | 0.0080 | Housing-inv deflator EC speed (weak) | ESTIMATED (t=1.38; reporting-only) | `au_pac.mod:1262`; `results_houseinv_deflator_ecm.txt` |
| `rho_pih` | 0.3663 | Persistence | ESTIMATED | `au_pac.mod:1258` |
| `alpha_pih` | −0.0554 | VA-price loading | ESTIMATED (insig) | `au_pac.mod:1259` |
| `beta_pih_m` | −0.0194 | Import-price loading | ESTIMATED (insig) | `au_pac.mod:1260` |
| `rho_pg` | 0.0 | Govt-deflator AR (AU est −0.4711 discarded) | IMPOSED (no AR) | `au_pac.mod:1284` |
| `alpha_pg` | 0.54 | Public-sector wage-cost share | IMPOSED-theory (FR-BDF; AU OLS 0.0355 insig rejected) | `au_pac.mod:1285` |
| `prod_pub` | 0.0 | Public-sector productivity growth (Baumol) | CALIBRATED | `au_pac.mod:1150` |

### CPI composition
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `w_cpi_food` | 0.17 | Food + non-alc bev CPI basket weight | CALIBRATED (ABS 6401) | `au_pac.mod:3686` |
| `w_cpi_energy` | 0.07 | Auto fuel + electricity + gas weight | CALIBRATED | `au_pac.mod:3687` |
| `w_cpi_rent` | 0.065 | Rent basket weight | CALIBRATED (ABS 6401) | `au_pac.mod:1379` |
| `w_cpi_trad` | 0.35 | Tradeables share (report-only decomp) | CALIBRATED | `au_pac.mod:3688` |
| `rho_food` | 0.40 | Food CPI own-lag | CALIBRATED | `au_pac.mod:1149` |
| `delta_food_piQ` | 0.2831 | Food ← domestic VA price `piQ_dom` | ESTIMATED (t=3.25, N=142, ABS 6401) | `au_pac.mod:3690`; `results_cpi_components.txt` |
| `delta_food_pcom` | 0.0346 | Food ← world-commodity pass-through | ESTIMATED (t=2.51) | `au_pac.mod:3691` |
| `delta_energy_pm` | 0.0660 | Energy ← imported fuel | ESTIMATED (t=0.51 insig, right-signed) | `au_pac.mod:3692` |
| `delta_energy_pcom` | 0.0989 | Energy ← commodity pass-through | ESTIMATED (t=1.85) | `au_pac.mod:3693` |
| `delta_trad_pm` | 0.85 | Tradeables ← imports (report-only) | CALIBRATED | `au_pac.mod:3694` |
| `delta_trad_pcom` | 0.15 | Tradeables ← commodity | CALIBRATED | `au_pac.mod:3695` |
| `delta_trad_s` | +0.10 | Tradeables ← s_gap (report-only) | CALIBRATED | `au_pac.mod:3696` |
| `rho_trim` | 0.85 | Trimmed-mean persistence | CALIBRATED | `au_pac.mod:3697` |
| `delta_trim_piQ` | 0.70 | Trimmed mean ← `piQ_dom` | CALIBRATED | `au_pac.mod:3698` |
| `rho_pdw` | 0.6848 | Rent-deflator persistence | ESTIMATED (t=11.22, N=121, R²=0.57) | `au_pac.mod:1377`; `results_rent_cpi.txt` |
| `phi_w_pdw` | 0.0967 | Contemporaneous pi_w_gap → rent inflation | ESTIMATED (t=3.32) | `au_pac.mod:1378`; `results_rent_cpi.txt` |
| `w_pq_m` | 0.1166 | Mining weight in composite VA-price level (used in `piQ_dom`) | CALIBRATED (VA share) | `au_pac.mod:1362` |

### Mining VA deflator (the piQ_dom-stripped slice; feeds piQ via pQ_level)
| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `alpha_pQm` | 1.2194 | Contemporaneous AUD-commodity pass-through into mining VA deflator (>1 = bulk-vs-broad) | ESTIMATED | `au_pac.mod:1371` |
| `alpha_pQm1` | −0.0265 | 1-quarter contract lag (~0) | ESTIMATED | `au_pac.mod:1372` |
| `rho_pQm` | 0.2226 | Mining VA-deflator persistence | ESTIMATED | `au_pac.mod:1373` |

## Shocks (name | what it perturbs | std)

| Name | Perturbs | Std | Source |
|------|----------|-----|--------|
| `eps_e_perm` | Permanent nominal FX LEVEL innovation (e_level) | 0.01 | `au_pac.mod:3883` |
| `eps_pcm_f` | Foreign commodity PRICE level (pcm_f_level); inert | 1.0 | `au_pac.mod:3882` |
| `eps_tot_perm` | Permanent commodity-price TREND (pcom_bar, p_oil_usd_level, mining VA defl); drives the permanent-ToT channel | 0.05 | `au_pac.mod:3884` |
| `eps_pc` | Consumption-deflator inflation | 0.15 | `au_pac.mod:3831` |
| `eps_pm_ne` | Non-energy import inflation | 0.5 | `au_pac.mod:3835` |
| `eps_pm_e` | Energy import inflation (volatile) | 2.0 | `au_pac.mod:3836` |
| `eps_px` | Export inflation | 0.5 | `au_pac.mod:3834` |
| `eps_pib` | Business-inv deflator inflation | 0.5 | `au_pac.mod:3832` |
| `eps_pih` | Housing-inv deflator inflation | 0.5 | `au_pac.mod:3833` |
| `eps_pg` | Government-deflator inflation | 0.5 | `au_pac.mod:3839` |
| `eps_pdw` | Dwelling rent-deflator | 0.3622 | `au_pac.mod:3847` |
| `eps_pi` | CPI-specific residual (Phillips OLS resid; via pi_au_core) | 0.4867 | `au_pac.mod:3804` |
| `eps_pQ_nm` | Non-mining VA-price keystone (drives all targets) | 0.6975 | `au_pac.mod:3815` |
| `eps_pcom` | Residual world-demand commodity shock (transitory) | 6.4933 | `au_pac.mod:3842` |

## Reference-model counterpart

- **FR-BDF (wp736 / wp1044):** the parent. Each demand deflator is a two-step Engle–Granger ECM toward an FX-bearing cointegrating *level*; CPI target uses the non-energy import price (wp1044 §3.6.1 Eq 51); the government deflator is the mechanical public-services-as-wage-cost rule (Eq 92). AU differs by mapping FR-BDF's *level* cointegration onto a pure gap model via the off-manifold random-walk price levels — the structural innovation of this block. AU also imposes FR-BDF LR weights (β0=0.44, α_pg=0.54) where AU EG-ADF statistics are borderline (~−1.5 to −2.8 vs the −3.4 clean-cointegration threshold) and estimates only the load-bearing ECM speeds and SR pass-throughs. *(refs read via old-paper citations; FR-BDF PDF section numbers TBD against the actual PDF.)*
- **ECB-MC (wp3119):** comparable two-step ECM deflators (housing-inv ECM = ECB-MC C3). AU's `piQ_dom` ex-mining concept and the explicit five-leg CPI aggregator are AU-specific.
- **PEER-A:** ECM-everywhere deflators with adaptive expectations (≈AUSPAC VAR regime); the energy/non-energy import split and the rent→CPI structuralisation are AU adaptations to the ABS basket. *(ref TBD on exact PEER-A deflator spec.)*

## Staleness vs old paper (§4.9, §4.9.9)

The old paper's §4.9 is broadly correct in *architecture* but stale in several specifics:

1. **The consumption deflator `pi_c` has been re-specified.** The old §4.9.5 LaTeX (line 1521) shows `pi_c` with explicit `rho_pc·pi_c(-1)`, `alpha_pc·piQ`, `beta_pc_m·pi_m_ne`, **and a `gamma_oil·Δln pcom` term**. The LIVE `pi_c` (`au_pac.mod:2795`) is now `(1−omega_pc)·[w_c_nm_core·Δ(pQ_level_nm) + w_c_nmk_core·pi_g] + omega_pc·pi_m_ne + b_ECM_pc·(p_C_star−p_C) + alpha_GST·tau_GST_gap + eps_pc` — **no `gamma_oil` term, no `rho_pc·pi_c(-1)` own-lag**, and a new public/market split via `w_c_nm_core=0.8484`/`w_c_nmk_core=0.1516` plus the GST-gap pass-through `alpha_GST`. The paper's narrative `gamma_oil=−0.0147` and `alpha_pc=0.0006` no longer appear in the live equation (gamma_oil retired; `gamma_oil_belief=0.03` survives only in the frozen belief Phillips).

2. **The entire permanent-FX/RER story has changed substance.** The old §4.9.0/§4.9.7 describes `e_level = e_level(-1) + eps_e_perm + (s_gap − s_gap(-1))` (line 1452). The LIVE `e_level` (`au_pac.mod:2385`) carries the FULL real-RER change **`(s_bar + s_gap) − (s_bar(-1) + s_gap(-1))`** — the permanent Dutch-disease RER **trend `s_bar = −theta_rer_com·pcom_bar`** (θ=0.107) is entirely new (2026-06-25, merged efb17bf) and absent from the old paper. The `eps_tot_perm` permanent-ToT shock (drives `pcom_bar`, `p_oil_usd_level`, mining VA deflator) is also new. The old `eps_pcm_f`-as-headline-permanent-shock framing is now secondary (it is inert; the live permanent channel is `eps_tot_perm`/`eps_e_perm`). The old "two new permanent shocks" count (line 1455) is now three.

3. **The permanent-FX pass-through Table 4.9.4 numbers (line 1555-1561) are STALE** — they predate the `s_bar` trend, the `kappa_w` slope-on-PV wage fix, the B1 Taylor-on-u-gap swap, and the CPI re-spec, all of which move the deflator IRFs. The @Q200 elasticities (import 0.571, energy 0.805, export 0.688, VA 0.025, consumer 0.151) must be regenerated against the current model before quoting.

Additional smaller staleness:
- Old §4.9.9 reports `delta_food_piQ` etc as the *headline* estimated legs; these values still hold, but the `rho_food=0.40` own-lag and the `eps_pi`-via-`pi_au_core` routing should be stated explicitly (the old text frames core as a free leg, not `pi_c + eps_pi`).
- Line references in the old paper (e.g. `au_pac.mod:1738-1750`, `2043-2047`, `2069-2075`, `2088-2095`, `2105-2106`) are all stale by ~700 lines — the live equations are at `2380-2406` (levels), `2765-2813` (P-D/P-B/P-E), `2789-2795` (P-A), `2838-2839` (P-G).
- `omega_pih` is quoted at FR-BDF 0.17 in old §4.9.6/Table 4.9.5 (line 1541, 1578) but the LIVE value is **0.9626** (dwellings domestically produced; re-estimated). The old "via p_M_level, FR-BDF-calibrated ω_pih=0.17" is wrong on both count (estimated, ≈0.96).
- The old paper does not document the `omega_pib=0.678` (it quotes 0.72).

## Reusable framing (old-paper prose worth keeping)

- §4.9.0's framing of the off-manifold random-walk price levels as "the same idiom AU-PAC already used for the foreign price level ln P*" and "FR-BDF level-cointegration architecture mapped onto a gap model" — clean and accurate; keep (update line cites).
- §4.9.1's growth-neutrality argument (at SS every FX level is constant ⇒ ECM and SR terms vanish ⇒ deflator inherits the SS rate) — still exactly right; keep.
- §4.9.1's "Estimation honesty: borderline cointegration" paragraph (EG-ADF −1.5 to −2.8 vs −3.4 threshold ⇒ impose FR-BDF LR weights, estimate only ECM speeds + SR pass-throughs) — the central methodological caveat; keep verbatim.
- §4.9.5's "border ERPT fast and near-complete, low only at the consumer level" asymmetry framing — the headline economic story; keep, but re-anchor the numbers.
- §5.4 ("Exchange-rate pass-through is fast at the border, low at the consumer — a cross-block asymmetry") — the discussion-section companion; keep.
- §4.9.9's three-part CPI-upgrade narrative (domestic VA concept; estimated component legs; rents reach CPI) — keep; the `piQ_dom`/rent structure is unchanged.
