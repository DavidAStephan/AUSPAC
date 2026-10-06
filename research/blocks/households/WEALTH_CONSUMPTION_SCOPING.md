# WEALTH -> CONSUMPTION SCOPING

**Wiring ECB-MC's wealth / NFA -> consumption channel into AUSPAC.**

Status: **EXECUTED through Phase B2 (2026-06-14).** Created 2026-06-14. Author: synthesizer over four
verified strands (ECB-MC architecture, AUSPAC live-code state, ABS data, BK/stock-flow strategy).
Deliverable named in `AUSPAC_vs_ECBMC_DEEP_AUDIT_2026-06-14.md` (lines 28, 80).

> **EXECUTION LOG (2026-06-14).** Strategy (a), housing-dominant, shipped on branch `wealth-consumption-b0`.
> - **Phase B0** (`5a72204`): `wealth_gap` state + params (`rho_w=0.90`, `kappa_ph=1`, `kappa_nfa=0`,
>   `alpha_c_w=0`) wired INERT — model BIT-IDENTICAL under both gates (REGIME=0 yhat_au −0.3267%@Q9,
>   REGIME=2 −0.3132%, n_exp=2==nfwd).
> - **Phase B1/B2** (`efd32ee`): `alpha_c_w` turned ON at 0.03 (RBA MPC-out-of-housing-wealth anchor; the
>   NEW level-spec OLS gives +0.047, t=0.69 — correct sign + RBA-range, SUPERSEDING the prior wrong-signed
>   first-difference rejection; estimator `data/pac_blocks/estimate_wealth_consumption_level.m`). BOTH gates
>   PASS: REGIME=0 max|eig|=1.0, yhat_au −0.3366%@Q10 (reverts), check_moments dln_c 1.64 (O(1)); REGIME=2
>   n_exp=2==nfwd UNCHANGED, −0.3234%. Signature (`dynare/diag_wealth_channel.m`): house-price boom → ln_C
>   +0.077% → yhat_au +0.049% (EXPANSIONARY, reverting). Housing leg = the ECB-MC DE_HWN→DE_HH_TWR→DE_HH_OCOR
>   analogue, LIVE.
> - **Baseline note:** the production monetary trough is **−0.3267%@Q9** (post-F2/de-muting), NOT the
>   −0.0810%@Q4 cited from the stale tier2 memory throughout §3.4/§6 below.
> - **OPEN (deferred, data-gated):** Phase D (ABS 5232/5302/6432 downloads), Phase B3 (the faithful SFC
>   NFA→property-income leg via `kappa_nfa`/`r_prop` — left OFF because `nfa_gdp` permanently shifts under a
>   monetary shock, +5.14%@100bp, which would threaten gap-reversion / LR neutrality).

---

## 1. GOAL & CONTEXT

The deep ECB-MC audit (`AUSPAC_vs_ECBMC_DEEP_AUDIT_2026-06-14.md`, memory
`project_ecbmc_deep_audit_2026_06_14`) found **one remaining structural divergence** between AUSPAC
and ECB-MC: AUSPAC has **no wealth / NFA -> consumption channel**. In ECB-MC, household consumption
is anchored to a real-wealth stock that is itself accumulated from a closed stock-flow loop (net
foreign assets -> property income -> disposable income -> saving -> financial wealth -> total wealth
-> consumption target). In AUSPAC, **all** of the wealth / NFA / external machinery
(`nfa_gdp`, `inc_out_gap`, `gni_gap`, `tb_gap`, the `yf_*/b_*/w_*` sectoral satellite) is
**report-only** — grep-confirmed off every live RHS — and live consumption carries only an **income**
gap, never a wealth **stock**.

This document scopes **wiring that channel**: the ECB-MC target to replicate, the AUSPAC objects
that already exist and are reusable, the ABS/RBA data to acquire, the Blanchard-Kahn (BK) obstruction
that previously blocked it and three BK-safe ways around it, a phased plan gated by the standard
BK gates with commit-on-PASS, and the fallbacks/disclosures. It is written so a fresh session
(starting from this doc + the listed memories) can execute it end to end.

**Coefficient policy reminder** (memory `project_overview`): IMPOSE theory targets, ESTIMATE
speeds/SR dynamics, calibrate only where unidentified. "Nothing calibrated" rule retired 2026-06-07,
but any calibration must be disclosed.

---

## 2. ECB-MC TARGET STRUCTURE (the stock-flow loop to replicate)

All line refs below are into `/Users/davidstephan/Documents/AUSPAC/.scratch_refs/ecb_mc_equations.txt`
(variable meanings in `ecb_mc_variables.txt`); this is the wp3119 Appendix-E German-block dump.
The dump gives parameter **names**, not numeric values — AUSPAC re-estimates/calibrates on AU data
regardless (the ECB-MC parameter file is not in the repo).

### 2.1 The consumption anchor (the destination)

ECB-MC consumption is a PAC equation whose long-run ECM **target `DE_HH_OCOR` is an explicit
function of REAL TOTAL WEALTH `DE_HH_TWR`** (eq. L237-241):

```
log(DE_HH_OCOR) = log(DE_HH_TWR) + de_c_cons_tar
                + de_beta_cons_l * (log(DE_HH_EDIRL) - log(DE_HH_TWR))   # labour perm income vs wealth
                + de_beta_cons_t * (log(DE_HH_DIRT)  - log(DE_HH_TWR))   # transfer income   vs wealth
                + de_beta_cons_p * (log(DE_HH_EDIRP) - log(DE_HH_TWR))   # property perm income vs wealth
                + de_beta_cons_trend * DE_TTREND
```

Real wealth is the **spine**: if all three `de_beta_cons_*` are zero, target consumption is a fixed
multiple of real wealth (pure wealth anchor); the betas tilt it toward the three permanent-income
concepts.

The short-run PAC law (L232-236):

```
diff(log(DE_HH_COR)) = de_gamma_cons * ( de_ecm_pac_cons*(log(OCOR(-1)) - log(COR(-1)))
                       + AR lag + DE_CONS_PAC_PE [forward PAC expectation] + growth-neutrality )
                     + de_hh_cor_pac_de_hh_dsl_con_lt_10y * diff(DE_HH_L_CON)   # debt-service / cash-flow
                     + (1 - de_gamma_cons) * de_dlyhlt * DE_DLYHLT + res
```

### 2.2 The wealth stock (the spine)

```
TWR  = TWN / COD                                          (real = nominal / cons deflator)   L961
TWN  = FWN + HWN                                          (financial + housing)               L960
HWN  = HWN(-1)*RPPD/RPPD(-1) + IHN - CFKN + res           (house-price reval + res.inv - dep) L962-963
       CFKN = HWN(-1)*D_IHN ; D_IHN ~ AR(1) -> de_hh_d_ihn_lr                                 L953-954
FWN  = FWN(-1)*(0.5930 + 0.0666*YRB_10Y(-1)/YRB_10Y
               + 0.1622*CB(-1)/CB + 0.1782*COE(-1)/COE) + B9N + res                            L964-965
```

`DE_HWN` (var L489) is where **house prices enter wealth** (revaluation by the house-price deflator
`DE_RPPD`, var L1304) plus residential investment `DE_HH_IHN` minus depreciation `DE_HH_CFKN`.
`DE_HH_FWN` (var L564) revalues the existing financial stock by bond/equity yield ratios
(the {0.5930, 0.0666, 0.1622, 0.1782} portfolio weights on {persistence, `DE_YRB_10Y`, `DE_CB`,
`DE_COE`}) plus the net-lending flow `DE_HH_B9N`.

### 2.3 The flow side that closes the loop

```
B9N  = GSN + B_KTN - KFNPN                 (net lending = gross saving + net cap transfers - cap formation) L956
GSN  = DIN + B_APN - CON                   (gross saving = disposable income + pension adj - consumption)    L942  <- LOOP CLOSES
DIN  = DINL + DINT + DINP                  (labour + transfers + PROPERTY income)                            L275
DINP = C_DDN + GOS + B_IRN + B_OPPN - net soc contribs - net direct taxes                                   L741
```

Consumption `CON` feeds **negatively** into saving `GSN` -> net lending `B9N` -> next-period
financial wealth `FWN` -> next-period wealth -> next-period consumption target. That is the closed
feedback.

### 2.4 The NFA leg (where the external stock enters) — and the critical de-risking finding

Net interest income carries the NFA-stock leg (L694-698):

```
B_IRN = DE_YEN*de_hh_b_irn_de_yen + trend/dummy/persistence
      + de_hh_b_irn_de_s_rw_nfan_de_yen * DE_YEN * 0.01 * DE_S_RW_NFAN(-1)              # <- THE NFA-STOCK LEG (L696)
      + de_hh_b_irn_de_stn_de_yen * U2_STN * DE_YEN                                     # short rate x GDP
      + de_hh_b_irn_de_hh_l_ihn_de_hh_l_dep_de_yen * DE_YEN * (DE_HH_L_IHN - DE_HH_L_DEP)  # mortgage-deposit spread x GDP
```

So net interest income = (rate on the NFA stock) + (rate on the mortgage-minus-deposit spread),
scaled by nominal GDP `DE_YEN`. This routes: **NFA stock -> B_IRN -> DINP -> DIN -> GSN -> B9N ->
FWN -> TWN -> TWR -> OCOR -> COR**, and back via saving.

**CRITICAL DE-RISKING FINDING.** `DE_S_RW_NFAN` ("Share of net foreign assets to nominal GDP",
var L1273) — the NFA object that drives household interest income at L696 — **is EXOGENOUS in ECB-MC**
(listed in the Exogenous Variables table, L996). ECB-MC *does* build an endogenous NFA level
`DE_NFAN` (L607-610, `DE_Y_DNFAN=(XTN-MTN)/YEN(-1)+NFANRV_S`; `DE_NFAN=Y_DNFAN*YEN(-1)+NFAN(-1)`,
with a revaluation block at L598-602), but **that endogenous level does NOT feed consumption.** The
consumption-relevant NFA enters as an **exogenous share-of-GDP** — already bounded (a ratio, I(1)
at worst). This sidesteps the AUSPAC I(2) obstruction (Section 5), because a ratio-to-GDP is exactly
the bounded construction AUSPAC's `nfa_gdp` already targets (au_pac.mod:2832). **AUSPAC does not have
to close the foreign-asset stock endogenously to be faithful — ECB-MC itself does not.**

### 2.5 Second-order refinements AUSPAC can defer

The dividend leg `DE_HH_C_DDN` (L740 = `DE_HH_C_DDR*DE_HH_COD`) is itself a PAC equation (L726-731)
whose target `DE_HH_C_ODDR` (L733) tracks the household share of gross operating surplus. This is
off the wealth-stock spine — defer.

### 2.6 Minimal closed loop AUSPAC must replicate (deviation form)

1. A **real total wealth state** `twr_gap = (fwn + hwn)/cod` deviation — the new consumption-target spine.
2. **Housing wealth** `hwn`: house-price revaluation + residential investment - depreciation.
   AUSPAC already has the inputs (`ph_gap` and the residential-investment block); this is the route
   by which `ph_gap` finally reaches consumption.
3. **Financial wealth** `fwn`: net-lending flow `b9n = saving = disposable income - consumption` +
   yield revaluation — the loop-closing feedback.
4. **Property-income leg** in disposable income: rate x `nfa_gdp(-1)` (read AUSPAC's existing bounded
   share, per ECB-MC's exogenous `DE_S_RW_NFAN`) + rate x mortgage-deposit spread.
5. **Consumption ECM target** = f(real wealth, permanent incomes): the `de_beta_cons_l/_t/_p` tilt
   structure with the wealth term as the spine.

### 2.7 Behavioural parameters to port (names; numeric values not in the App-E dump)

| Role | ECB-MC parameter |
|---|---|
| Consumption PAC speed | `de_gamma_cons` |
| Wealth-ECM loading | `de_ecm_pac_cons` |
| Income-vs-wealth tilts | `de_beta_cons_l`, `de_beta_cons_t`, `de_beta_cons_p` |
| Cons target trend / forward discount | `de_beta_cons_trend`, `de_beta_discount_cons` |
| Financial-wealth reval weights | {0.5930, 0.0666, 0.1622, 0.1782} on {persistence, YRB_10Y, CB, COE} (L964) |
| Housing depreciation | `de_hh_d_ihn_lr`, `de_hh_d_ihn_l1` (L954) |
| Property income: rate-on-NFA | `de_hh_b_irn_de_s_rw_nfan_de_yen` (on `0.01*NFA-share*GDP`, L696) |
| Property income: rate / spread legs | `de_hh_b_irn_de_stn_de_yen`, `de_hh_b_irn_de_hh_l_ihn_de_hh_l_dep_de_yen` |

---

## 3. AUSPAC CURRENT STATE (what exists, what's reusable, the wiring point)

All line refs verified against the live `dynare/au_pac.mod` as of 2026-06-14.

### 3.1 The live consumption law (the only one that drives GDP)

`diff(ln_c_level)` at **au_pac.mod:1843** is the structural consumption PAC. Term-by-term, with
live/dead status (params at :1029-1033, :3676-3896):

| Term | Param (value) | Status |
|---|---|---|
| `b0_c*(c_hat(-1)-ln_c_level(-1))` | b0_c=0.2307 | LIVE level ECM; target `c_hat` (:1861) anchors on **potential output** (ln_QN-ln_QN_g) = permanent income, **not wealth** |
| `b1_c*diff(ln_c_level(-1))` | b1_c | LIVE SR persistence |
| `pac_expectation_pac_c` | — | LIVE forward target-change projection (:1826 VAR / :1824 MCE) |
| `(i_gap(-1)/100)*b2_c` | b2_c=-0.71 | LIVE short-run policy-rate channel |
| `b_di_c*di_gap` | b_di_c=0 | DEAD (orphan removed, :1029) |
| `yhat_au*b3_c` | b3_c=0.0265 | live, tiny output-gap term |
| `alpha_c_r*pv_r_lh_gap` | alpha_c_r=0 | DEAD (demoted per ECB-(RE)BASE D1, :1033); PV object still computed (:2654/:2656) but loads zero |
| `b_HtM*(wt_H_real_gap - yhat_au)` | b_HtM=0.32 | **LIVE — the only behavioural non-rate channel; carries an INCOME gap (wage+transfer real income), no wealth stock** |
| `b_PAC_c*dy_bar_gap(-1)` | b_PAC_c | live growth-neutrality trend |
| `lambda_toti*tot_gap` | lambda_toti=0 | DEAD (ToT household channel ruled absent in AU, :1407) |
| `+ eps_c` | — | shock |

`dln_c` (:2184) = `diff(ln_c_level)` + drift; it feeds `ln_C` (:2448) and every GDP aggregator.
**No wealth STOCK is on any of these terms.** Of the behavioural inputs only `b_HtM` (income gap),
`b2_c` (rate), `b3_c` (output gap), and the PAC are live.

A **second, report-only** consumption target `dln_c_star_bar` (:2668) is richer — perm-income PV
`kappa_inc*(pv_yh - pv_yh(-1))` (kappa_inc=0.05), `alpha_c_r*Δ(real-rate gap)` (alpha_c_r=0 dead),
`-alpha_PAYG*Δtau_PAYG_gap`, and the live DSR cash-flow drag `alpha_DSR*Δ(DSR_gap)/100` — but it
flows only into the reporting accumulator `c_gap` (:2671, a Fix-C de-drift accumulator). It does
**not** drive the live `ln_c_level` path.

### 3.2 What's missing: the household wealth stock

- **House-price wealth -> consumption: absent.** `ph_gap` (:3161, `ph_gap = ph_gap(-1) + dln_ph`)
  reaches **residential investment only** — `b_ph_ih*(ph_gap(-1)-...)` in `diff(ln_ih_level)` at
  :1924. Grep confirms `ph_gap` is in **no** consumption equation
  (`ln_c_level`/`dln_c_star_bar`/`c_hat`/`pac_c`). ECB-MC's `HWN -> TWN -> OCOR` leg has no AUSPAC
  analogue.
- **NFA / external wealth -> consumption: absent.** `nfa_gdp` (:2832), `tb_gap` (:2814),
  `gni_gap`, `inc_out_gap`, `gov_debt_res`, `rev_res_gap` are **report-only** — each appears only in
  its own block, its own lag, `steady_state_model` (SS=0, e.g. :3566), the var-list (:152), the
  `stoch_simul` list, and comments. The severed-channel disclosure is already in code at :2822-2829.
- **Sectoral net-worth -> consumption: absent.** The `yf_*/b_*/w_*` satellite (:3175-3228) —
  including household net-worth-to-GDP `w_H` (:3222) — is a passive accounting shell closed by the
  residual `b_ROW = -(b_F+b_G+b_H+b_N)` (:3228). Nothing reads `w_H` into consumption. This is the
  closest analogue to ECB-MC's `DE_HH_TWN/FWN` but it is inert.

### 3.3 Reusable scaffolding (promote-live candidates, ranked)

1. **`w_H`** (:3222): `w_H = 0.98*w_H(-1) + 0.02*(-(w_F_ss+w_G_ss+w_N_ss)) + b_H` — household
   net-wealth-to-GDP, already a **bounded-I(1) AR(0.98) accumulator error-correcting to a great-ratio
   SS** (`w_F_ss=-2.8`, `w_G_ss=-1.6`, `w_N_ss=0.08`, :1626-1628), SS pinned in `steady_state_model`
   (:3462). **THE ready-made wealth stock.** Caveat (:3198): the 0.98 decay + `b_H` feeds make it
   stock-flow-inexact; a comment flags an FR-BDF `rho_stab` transfer rule as the prerequisite if made
   live (relevant to BK/convergence).
2. **`ph_gap`** (:3161): already LIVE into housing investment; a `b_W_h*ph_gap(-1)` housing-wealth
   leg could be added to :1843 reusing this BK-proven object (the HWN analogue, the cheapest
   housing-wealth channel).
3. **`nfa_gdp`** (:2832): bounded-I(1) NFA-to-GDP accumulator — the external-wealth analogue of
   ECB-MC's exogenous `DE_S_RW_NFAN`. Reusable as the foreign-asset stock and could feed a
   property-income leg via `nfa_gdp(-1)` directly. Built from **stationary cointegrating residuals**
   (M7 disclosure :2807) so its level is **not** a clean current account — inherits that caveat.
4. **`wt_H_real_gap` AR(1)** (:3309-3310, `rho_wtH`): template for any new stationary wealth-gap
   forcing process.
5. **`b_H`/`yf_H`** (:3210/:3184): household saving flow + property income — for a flow/saving-rate
   channel. `b_H` already carries an interest-income/valuation term via `i_H`.

### 3.4 The precise wiring point

Insert the wealth regressor **alongside `b_HtM`** in the live `diff(ln_c_level)` (:1843), e.g.
`+ b_W*(w_H - w_H_ss)` or `+ b_W_h*ph_gap(-1)` or `+ alpha_c_w*wealth_gap`. This is the ECB-MC-style
wealth->consumption leg and is the lightest path because:

- The stock objects (`w_H`, `ph_gap`, `nfa_gdp`) **already exist and are already in the BK count**
  (they solve report-only as bounded accumulators, n_exp=5). Promoting one adds **no new state**;
  BK risk lives only in the new feedback loop (wealth -> c -> yhat_au -> b_H/ph_gap -> wealth), not
  in the variable.
- **A contemporaneous wealth term can enter `ln_c_level` directly WITHOUT a belief/h_pac regen** —
  exactly how `b_HtM` works today. The income gap's PAC-expectation loading is hard-zeroed
  (`h_pac_c_var_wt_H_real_gap_lag_1 = 0`, **:829**, verified), with the design note at :825-828:
  `wt_H_real_gap` is in the var-model state but `c_hat` does not load on it, so the discounted-sum
  projection is exactly zero; the `b_HtM` channel enters `ln_c_level` **directly**, not through
  `pac_expectation`. Routing wealth through the PAC belief instead would require a full `h_pac_c`
  regen from `aux/aux_consumption.mod` — the expensive/BK-risky route flagged in
  `BELIEF_REGEN_FINDINGS`.

The **more ECB-faithful** alternative is to add wealth to the perm-income target `dln_c_star_bar`
(:2668) — ECB reads wealth into the consumption *anchor*, not the SR error-correction — but that path
is report-only via `c_gap` and would require re-pointing the live ECM target `c_hat` (:1861) at it,
a larger re-architecture.

Ready params already in code: `phi_fo=0.70` (:1485, calibrated ABS 5352 IIP foreign-ownership share),
`nfa_reval=0.45` (:1129, 5352-IIP OLS marked TODO at :2806), `w_qn_m=0.118` (:1294).

---

## 4. DATA ACQUISITION CHECKLIST

The channel needs four new household-wealth / NFA / property-income series mapping onto ECB-MC's
`DE_HH_TWN` (total net worth), `FWN` (financial net worth), `HWN` (housing wealth), `B_IRN`
(property income), and `DE_S_RW_NFAN` (NFA stock). RBA E2/D2 are already in the repo as cross-checks;
ABS 5206 Table 20 (property-income flow) is already downloaded and needs only extra columns
extracted. **Two genuinely new downloads** are required (5232 Table 35 + the 5302 IIP tables) and
**one needs a URL refresh** (6432).

### 4.1 Series to acquire (mapped to ECB-MC)

| # | ECB-MC target | ABS source | Table | Series / concept | Freq | Start | Status |
|---|---|---|---|---|---|---|---|
| 1 | `DE_HH_TWN` / `FWN` + B_IRN stocks | **ABS 5232.0** Finance & Wealth | **Table 35 Household Balance Sheet** | Net worth; total financial assets (deposits, equities, superannuation reserves, other); total liabilities (loans); non-financial assets (land + dwellings) | Q | 1988Q3 | NEW download |
| 2 | `DE_S_RW_NFAN` | **ABS 5302.0** BoP & IIP | **International Investment Position tables** | Net international investment position (quarterly NFA stock, $m) | Q | 1988Q3 | NEW download (repo has 5302 Table 6 only) |
| 3 | `DE_HH_HWN` | **ABS 6432.0** Total Value of Dwellings | **Table 1** | Total value of residential dwellings ($m); splice pre-2011 with 5232 Table 35 land+dwellings | Q | 2011Q3 | URL refresh (replaces discontinued 6416 RPPI) |
| 4 | `DE_HH_B_IRN` | **ABS 5206.0** | **Table 20 Household Income Account** | Property income receivable - payable (interest, dividends, rent incl. imputed) | Q | 1959Q3 | already in repo (`abs_5206_household_income.xlsx`); extract extra columns |

**Note on 5352.0:** it is now the **ANNUAL** IIP *Supplementary* (counterpart-country) statistics —
use it ONLY for foreign-ownership / currency-exposure SHARES (to OLS the calibrated `phi_fo=0.70`
at `au_pac.mod:1485` and `nfa_reval=0.45` at `:1129`/TODO at `:2806`). The **quarterly** NFA stock
lives in **5302.0**, not 5352.0.

**5232 Table 35 components** (pull the full Series-ID row from `Data1` at download time):
- Net worth (total household wealth) -> `DE_HH_TWN`
- Total financial assets (deposits + shares/equity + superannuation/pension reserves + other) ->
  the `FWN` asset side
- Total liabilities (loans) -> the `FWN` liability side + the mortgage/deposit stocks behind
  `DINP`/`B_IRN`
- Non-financial assets: Land + Dwellings -> `DE_HWN` (cross-check vs 6432)

**5206 Table 20 property-income legs** (re-extract from the existing xlsx — no new download): interest
received, interest paid (dwellings/consumer debt), dividends, rent on dwellings (incl. imputed); the
`B_IRN` analogue is the "property income receivable - property income payable" rows. The repo
currently extracts only `W_H` (A2302915V), transfers (A2302919C), gross disposable income
(A2302939L) via `prepare_household_income.m`.

### 4.2 Already-in-repo cross-checks (no download)

- `data/abs_rba/rba_e2_data.csv` — RBA E2 "Household Finances - Selected Ratios" (QUARTERLY, from
  1977Q1). Series IDs confirmed in-file: `BHFADIT` (assets/income), `BHFADIFA` (financial
  assets/income), `BHFHDI` (housing assets/income), `BHFDA` (debt/assets), `BHFDDIT` (debt/income),
  `BHFHDHA` (housing debt/housing assets). ABS-sourced (= 5232/6432 re-expressed against annualised
  disposable income) — use to **validate the direct 5232 build**, and as a ready-made **stationary
  ratio fallback** if the dollar build proves BK-fragile.
- `data/abs_rba/rba_d2_data.csv` — RBA D2 "Lending and Credit Aggregates" ($b, MONTHLY).
  `DLCACOHS` (owner-occupier housing credit SA), `DLCACIHS` (investor housing credit SA),
  `DLCACOPS` (other personal SA), `DLCACS` (total credit SA) = household mortgage-debt stock,
  the `B_IRN` interest-paid leg cross-check.

### 4.3 Acquisition steps (reuse existing patterns)

1. **Precondition for any PAC-block estimation:** `git show 7995ce7^:dataset.csv > dataset.csv`
   (memory `reference_dataset_csv`; the E-SAT observables were removed in cleanup 7995ce7).
2. **Add URLs to `data/download_abs_rba.m`** (existing `websave` recipe) for 5232 Table 35 and the
   5302 IIP tables. The ABS quarterly-release URL form is
   `/statistics/.../<release-name>/<mon>-<quarter>-<year>/<numeric-tableid>.xlsx`. The **release-folder
   date + numeric filename ROTATE every quarter** (the script's stale `dec-quarter-2025/6432001.xlsx`
   attempt shows the trap) — **do NOT hard-code**; scrape the `.xlsx` hrefs from the latest-release
   landing page (or bump the date folder each vintage). Landing pages:
   - 5232: `/national-accounts/australian-national-accounts-finance-and-wealth/latest-release`
   - 5302: `/international-trade/balance-payments-and-international-investment-position-australia/latest-release`
   - 6432: `/price-indexes-and-inflation/total-value-dwellings/latest-release`
   - At run time, confirm the exact 5232 Table-35 numeric filename and the 5302 IIP-table numeric
     filename from the live landing pages.
3. **Parse with the descriptor-match pattern** from `build_dwelling_data.py`: ABS time-series
   spreadsheets have sheets `['Index','Data1','Enquiries']`; `Data1` header rows 1-10 (row1
   descriptor, row2 Unit, row3 Series Type, row5 Frequency=Quarter, row7 Series Start, row10 Series
   ID), data from row 11, col 1 = date. **Match the FULL concatenated header (rows 1-10), assert
   exactly ONE column, never index by position** — this is the documented trade-b1 / housing-wealth
   off-by-one bug (memory `project_trade_b1_constrained`: always check the "Series Type" row — Trend
   vs Seasonally Adjusted). For CSV variants use
   `data/pac_blocks/matlab_io/load_abs_csv_col.m` (day-first date parse, SA guard;
   `readcell` parses ABS D/MM/YYYY month-first, so `load_abs_csv_col` parses raw text day-first —
   memory `project_estimation_port_matlab`).
4. **UNITS DOCTRINE (load-bearing for BK; memories `project_coupling_rescale`, `project_deep_audit`):**
   everything must land **FRACTION-internal or as a stationary gap**. Build wealth as a
   **stock-to-GDP or stock-to-disposable-income RATIO** (E2 already does the latter), then HP-detrend
   to a **stationary gap** (the `wt_H_real_gap`/`ph_gap` precedent), so it enters the deviation-form
   model without re-introducing the I(2) / `n_exp` 5->6 BK break the satellite was built to avoid.
   **Do NOT carry raw $ levels.** Run the `check_moments.m` sim-vs-data ratio test (O(1)) after
   wiring.
5. **New estimator** under `data/pac_blocks/`, registered in `run_port_regression` (the
   estimation-to-matlab gate, memory `project_estimation_port_matlab`). Template =
   `estimate_housing_wealth_consumption.m` — the EXISTING but REJECTED `ph_gap` proxy; the new
   wealth-STOCK estimator supersedes it.

---

## 5. BK / STOCK-FLOW STRATEGY

### 5.1 The obstruction (verified vs live code)

ECB-MC closes the wealth loop **for free** because it is a **levels / stock-flow-consistent (SFC)**
model: cointegration among trending levels is automatic (`DE_S_RW_NFAN(-1)` -> `B_IRN` -> `B9N` ->
`FWN` -> `TWN` -> `OCOR`).

AUSPAC is a **deviation-form (gap) model** (kind='dl', all SS=0, offline `levels_ss.m` /
`report_levels.m` for the BGP great ratios). A **raw trending wealth LEVEL is BK-infeasible**: the
levels-conversion project + `levels_ss.m` (commit e235a28) PROVED in-model growing levels = no finite
fixed point / singular Jacobian (`report_levels.m:16`, "proven FAIL in `bg_test.mod`"; `trend_var`/dl
breaks BK).

**The specific break path** (re-verified, memory `project_levels_phase5_trade`): a genuine trending
I(1) world-demand level `ln_wdr` retargeting exports makes `ln_x_level` stochastic-I(1); `tb_gap`
(au_pac.mod:2814) would consume it raw -> `nfa_gdp` (:2832) accumulates an I(1) flow -> `nfa_gdp`
goes **I(2)** -> a degenerate unit-root pair spills one root > 1 -> **n_exp 5->6 -> Blanchard-Kahn
BREAK**. Empirically proven in `dynare/scratch_bk_test/`: `check_nonfa` (remove nfa) -> n_exp=5 PASS;
`check_d1` (trending) -> n_exp=6 FAIL; `check_tbfix` (x_gap but raw `ln_m_level`) STILL n_exp=6
because `ln_m_level` is ALSO already I(1) (imports cointegrate with free I(1) `ln_d_iad_ne`,
au_pac.mod:2437/2792).

**The existing dodge** (au_pac.mod:2794-2815): `nfa_gdp` is kept a **clean bounded I(1)** by building
`tb_gap` entirely from **stationary cointegrating residuals**:
`tb_gap = -w_x*x_gap + w_m*(w_m_ne*m_ne_gap + w_m_e*m_e_gap) + w_x_res*w_x*pcom_gap` (all
mean-reverting). `nfa_gdp = nfa_gdp(-1) + tb_gap - inc_out_gap + nfa_reval*(s_gap - s_gap(-1))`
(`nfa_reval=0.45`, :1129). It CONVERGES (terminal slope -4.2e-11 under permanent `eps_wdr`) — but
that is exactly why it **cannot host a raw wealth STOCK**: it is a bounded I(1) accumulator of
stationary flows, not an integrated level.

**The escape (from Section 2.4):** ECB-MC's consumption-relevant NFA is *itself* an **exogenous
share-of-GDP** (`DE_S_RW_NFAN`), not the endogenous level. AUSPAC's `nfa_gdp` is the same kind of
object. So the faithful loop can read `nfa_gdp(-1)` (a bounded I(1)) into a property-income leg
**without** re-introducing an I(2) level. The I(2) break only arises if a *raw trending level* is
closed in.

### 5.2 Two test gates (the surface every phase must pass)

- **REGIME=0 (VAR, production default, au_pac.mod:24):** purely BACKWARD (`maximum_lead=0`). Gate
  `check_bk_var.m` -> NONMON gate: backward `T=-(J0\Jm1)`, requires `max|eig(T)| <= 1` (I(1)
  accumulators sit AT 1, no eig > 1), static residual < 1e-6 at `oo_.dr.ys`, AND an
  **IRF-MAGNITUDE bound** (100bp `eps_i` over 200q: `|yhat_au| < 2%`, `|s_gap| < 5%`,
  mean-reverting). Load-bearing: `max|eig| <= 1` ALONE passes the broken -95% model, so the IRF bound
  is mandatory. **KEY PROPERTY** (memory `project_ecbbase_rebuild`, commit 8a158be): backward
  REGIME=0 admits **strong trending cointegration with `max|eig|=1.0` bounded** — the forward saddle
  that breaks the hybrid does not exist backward. A trending/wealth state is **far safer to attempt
  in REGIME=0** than in the forward regimes.
- **REGIME=1/2 (forward MCE option):** gate `check_bk.m` -> general BK `n_exp == nfwd` (#explosive
  eig == #forward jumpers) + eig_band + IRF bound. This is where the I(2) extra-root break bites
  (n_exp 5->6). REGIME=2 = the O2 selective-MCE option.

Headless toolchain (memory `reference_bk_verify_toolchain`):
`/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk.m')"` (or `check_bk_var.m`).

### 5.3 Three BK-safe wiring strategies

**(a) STATIONARY WEALTH-GAP error-correcting to a wealth/income great-ratio — RECOMMENDED FIRST.**

Construction: define a stationary wealth-gap state mirroring the existing `w_H` accumulator —
```
wealth_gap = rho_w*wealth_gap(-1) + kappa_ph*ph_gap + kappa_eq*(financial/equity gap) + kappa_nfa*nfa_gdp;
```
then feed consumption: add `+ alpha_c_w*wealth_gap` to `diff(ln_c_level)` (:1843) at an
estimated/calibrated elasticity. Because `wealth_gap` is a mean-reverting AR(1) of STATIONARY inputs
(`ph_gap` is a bounded RW with AR root `1-lambda_ph ≈ 0.81` via the `dln_ph` EC, :3156-3161;
`nfa_gdp` is bounded I(1); the financial gap can be an AR(1) like `wt_H_real_gap`), it stays
stationary -> **no new explosive root, no trending level**.
- **BK risk: LOW** (works in both REGIME=0 and REGIME=1/2). Caveat: feeding `ph_gap` into
  consumption adds a feedback path `ph_gap -> c -> yhat_au -> dln_ph -> ph_gap`; `ph_gap` is already
  AR ~0.81 so the closed loop should stay < 1, but must verify `max|eig| <= 1` (REGIME=0) / n_exp
  unchanged (REGIME=1).
- **Buys:** a LIVE wealth->consumption channel reproducing the ECB-MC anchor's **qualitative**
  behaviour (house-price/financial booms lift consumption) WITHOUT touching the NFA-trend
  showstopper. Uses only in-model series (`ph_gap`, `nfa_gdp`) + at most one new AR(1) financial-gap
  proxy. Data-light, executable now.
- **Test:** `dynare au_pac.mod -DREGIME=0 nograph`; `check_bk_var` NONMON gate; then REGIME=1/2 via
  `check_bk` (n_exp unchanged from 5). Re-run `gen_var_irfs.m` monetary baseline to confirm
  transmission stays sane.

**(b) ATOMIC NFA+TRADE+WEALTH refactor keeping NFA a bounded I(1) STOCK that feeds property income —
HIGH fidelity / HIGH risk.**

Construction: the only ECB-MC-faithful route (NFA stock -> property income -> disposable income ->
wealth -> consumption). Keep `nfa_gdp` a clean bounded I(1) (`tb_gap` already stationary from
`x_gap`+`m_gap`, :2814-2815), then add a property-income flow `yprop = r_prop*nfa_gdp(-1)` feeding a
disposable-income gap -> `wealth_gap` -> consumption — replicating `DE_HH_B_IRN` reading
`DE_S_RW_NFAN(-1)`.
- **BK risk: MEDIUM-HIGH.** `nfa_gdp` is already bounded I(1) (no new root from reading
  `nfa_gdp(-1)`). The danger is the **new closed loop** `nfa_gdp -> yprop -> c -> yhat_au -> tb_gap
  (via x_gap/m_gap) -> nfa_gdp`: positive feedback through the bounded-I(1) accumulator can push the
  unit root above 1 (turn the benign I(1) into a divergent mode). Keep `r_prop` small and the EC
  speeds fast. In REGIME=1/2 this is where n_exp 5->6 risk reappears; develop and ship in REGIME=0
  only first.
- **Buys:** the genuinely ECB-MC-faithful stock-flow loop (the acceptance-test target: ECB-BASE
  authors should recognize the channel). Highest fidelity.
- **Test:** incremental. Loop OPEN first (`r_prop=0`, bit-identical sanity), then bisect `r_prop` up
  while running `check_bk_var` after each step; watch `max|eig(T)|` approach 1 from below. Then
  REGIME=1 `check_bk` (n_exp must stay == nfwd). If n_exp 5->6 reappears, fall back to (a).

**(c) REDUCED-FORM wealth-gap PROXY feeding consumption at an estimated elasticity — PRAGMATIC
FALLBACK.**

Construction: skip the stock entirely. Build ONE composite stationary wealth proxy from already-gappable
observables — `wproxy = b_ph*ph_gap + b_nfa*nfa_gdp` (+ optional equity-index gap as an exogenous
AR(1) eps-driven state) — estimate the b's by OLS on the consumption residual (or calibrate to an
RBA MPC-out-of-wealth ~0.03-0.04), and add `+ alpha_c_w*wproxy` to `diff(ln_c_level)`. Differs from
(a) only in that `wproxy` is a contemporaneous linear combination (no own AR state) -> even safer.
- **BK risk: LOWEST** (no new state if `wproxy` is purely contemporaneous in existing stationary
  gaps; one benign AR(1) exo state if an equity gap is added). Cannot break BK barring the
  `ph_gap->c` feedback (same caveat as (a), smaller).
- **Buys:** a defensible empirical wealth-effect coefficient with minimal architecture; directly
  addresses the audit's "no live wealth->consumption channel" finding. But it is REDUCED-FORM, not
  the SFC stock-flow loop — a **disclosed divergence** from ECB-MC.
- **Test:** `check_bk_var` (REGIME=0) + `check_bk` (REGIME=1/2). Plus a single-equation OLS gate
  (sign of `alpha_c_w` positive, magnitude in the RBA MPC-out-of-wealth range) since the prior
  housing-only proxy was REJECTED (`b_hw=-0.0313`, t=-0.74, commit 3691196) — the multi-component
  proxy must beat that bar.

### 5.4 Recommended strategy

Start with **(a)**. It is BK-low-risk in both regimes, executable now with in-model series, and
reproduces the ECB-MC anchor's qualitative wealth effect. Upgrade to **(b)** only once ABS 5232/5352
data is in hand OR the user explicitly accepts the feedback-loop BK risk — (b) is the only fully
faithful route. Keep **(c)** as the disclosed reduced-form fallback if (a)'s wealth effect estimates
weak/wrong-signed.

---

## 6. PHASED IMPLEMENTATION PLAN

Every phase ends with both gates run headless and **commit-on-PASS** (branch off `main`; do not push
unless the user asks). Gates:
`check_bk_var.m` (NONMON — REGIME=0 production) AND `check_bk.m` (REGIME=2 / O2 selective-MCE).
Monetary baseline cross-check via `gen_var_irfs.m`; moments via `check_moments.m`.

### Phase D — DATA BUILD (no model change; data-gated phases only)
1. `git show 7995ce7^:dataset.csv > dataset.csv` (estimation precondition).
2. Add 5232 Table 35 + 5302 IIP URLs to `data/download_abs_rba.m` (scrape hrefs, do not hard-code);
   refresh the 6432 URL. Re-extract the 5206 Table 20 property-income columns.
3. Build stock-to-GDP / stock-to-income RATIO series; HP-detrend to stationary gaps
   (descriptor-match parse, one-column assert, SA guard). Validate against RBA E2.
4. New estimator under `data/pac_blocks/`, registered in `run_port_regression`; template =
   `estimate_housing_wealth_consumption.m`.
**Gate:** `run_port_regression` PASS; series stationary (ADF) + ratios O(1) under `check_moments.m`
philosophy. Commit data + estimator.
*Note:* Phases B0-B2 below run on **in-model series only** (`ph_gap`, `nfa_gdp`) and do NOT require
Phase D. Phase D is the precondition for Phase B3 (Strategy b) and for replacing the in-model proxies
with estimated AU wealth-gap inputs.

### Phase B0 — INFRASTRUCTURE, NO IRF MOVE (the "infrastructure-not-turn-on" precedent)
Add the `wealth_gap` (Strategy a) or `wproxy` (Strategy c) state with **`alpha_c_w = 0`**. Declare
any new var/param; wire the law but leave the consumption loading off.
**Gate:** model **bit-identical** under both `check_bk_var` and `check_bk` (monetary IRF
unchanged — current production trough is `yhat_au` -0.0810%@Q4 per memory `project_industry_tier2`;
confirm no drift). This is the levels-conversion Phases-0-3 precedent (bit-identical scaffolds
de-risk the later flip). Commit.

### Phase B1 — TURN ON IN REGIME=0 (the first IRF-moving step)
Set `alpha_c_w` to its estimated/calibrated value (Strategy a/c). Estimate the wealth-gap loading by
OLS on the consumption residual, or calibrate to the RBA MPC-out-of-wealth range (~0.03-0.04) if
unidentified (disclose).
**Gate:** `check_bk_var` NONMON (REGIME=0): `max|eig(T)| <= 1`, static residual < 1e-6, monetary IRF
`|yhat_au| < 2%` / `|s_gap| < 5%` mean-reverting. Watch the `ph_gap -> c -> yhat_au -> dln_ph ->
ph_gap` loop keeps `max|eig| <= 1`. Re-run `gen_var_irfs.m` monetary baseline + a house-price /
financial-wealth shock IRF (the channel should make a wealth boom expansionary). `check_moments.m`
ratios stay O(1). Commit on PASS.

### Phase B2 — FORWARD REGIME (O2 selective-MCE)
Run REGIME=1/2 `check_bk`: `n_exp == nfwd` must be **unchanged from 5**. The contemporaneous wealth
term should not add a forward jumper.
**Gate:** `check_bk` n_exp == nfwd, eig_band, IRF bound. If n_exp 5->6 appears, the wealth-gap inputs
are not stationary enough — re-inspect (likely `nfa_gdp` interpretation) or fall back to Strategy (c)
contemporaneous-only. Commit on PASS.

### Phase B3 — FAITHFUL SFC LOOP (Strategy b; data-gated)
Only after Phase D (ABS 5232/5352) OR explicit user acceptance of the feedback BK risk. Add
`yprop = r_prop*nfa_gdp(-1)` -> disposable-income gap -> `wealth_gap` -> consumption (the
`DE_HH_B_IRN`/`DE_S_RW_NFAN(-1)` analogue). Optionally route housing wealth via `ph_gap -> hwn`
component of `wealth_gap` to finally land the ECB-MC `HWN -> TWN -> OCOR` leg. OLS `r_prop` /
`nfa_reval` from 5302/5352 (the :2806 TODO).
**Gate (incremental):** loop OPEN (`r_prop=0`, bit-identical) -> bisect `r_prop` up, `check_bk_var`
after each step (`max|eig(T)|` from below) -> REGIME=1/2 `check_bk` n_exp == nfwd. Commit on each
PASS; if n_exp 5->6 reappears, ship B1/B2 (Strategy a) as terminal and disclose (b) as
data/architecture-gated.

### Phase B4 — VALIDATE & DOCUMENT
- Monetary IRF re-pin (memory notes the live monetary trough is the moving target;
  current production -0.0810%@Q4). Disclose the wealth channel's effect on it.
- House-price / financial-wealth / NFA shock IRFs (new channel's signature).
- Update memory (`project_ecbmc_deep_audit_2026_06_14` -> channel CLOSED or partially wired),
  the audit doc, and the paper §4/§7 if the IRF moves materially.

---

## 7. RISKS & FALLBACKS

1. **`ph_gap` -> consumption feedback loop** (all strategies) — the one genuinely new BK risk.
   Mitigate with a small `alpha_c_w` + the fast `ph_gap` EC (`lambda_ph`); verify `max|eig| <= 1`
   (REGIME=0) and n_exp unchanged (REGIME=1). If it bites, shrink the loading or drop the `ph_gap`
   component from `wealth_gap`.
2. **`nfa_gdp` is NOT a true current account** (au_pac.mod:2807-2813, M7 disclosure: built from
   target-minus-actual volume gaps; a depreciation worsens measured `tb_gap` with no real trade
   change). Feeding it into wealth inherits this caveat — the FX/world-demand wealth response is a
   **reporting artifact**, not a true external-balance path. Either disclose, or switch `nfa_gdp` to a
   flow-based construction first (which then **diverges** under permanent shocks — the original
   trade-off that motivated the stationary-residual build).
3. **Strategy (b) is the only ECB-MC-faithful one but is the highest BK risk and data-gated**
   (ABS 5232 financial wealth + ABS 5352 IIP for `r_prop`/`nfa_reval` OLS, currently TODO at :2806).
   It is the only path that fully earns the acceptance test ("ECB-BASE authors recognize the
   channel"); (a)/(c) are qualitative/reduced-form.
4. **The empirical wealth effect may be weak or wrong-signed.** A prior housing-only proxy was
   tested + REJECTED on AU data (`b_hw=-0.0313`, t=-0.74, commit 3691196). The multi-component
   `wealth_gap`/`wproxy` must clear that bar, or the channel is **calibrated** (allowed under the
   retired nothing-calibrated rule — but disclose, and prefer the RBA MPC-out-of-wealth ~0.03-0.04
   anchor).
5. **Belief/h_pac route is the expensive trap.** A contemporaneous wealth term enters `ln_c_level`
   directly with NO h_pac regen (the `b_HtM` precedent, :829/:825-828). Routing wealth through
   `pac_expectation_pac_c` instead requires a full `h_pac_c` regen from `aux/aux_consumption.mod` —
   the BK-risky route flagged in `BELIEF_REGEN_FINDINGS`. **Stay contemporaneous unless the user
   explicitly wants the forward-belief wealth anchor.**

**Reduced-form fallback (Strategy c):** if (a) and (b) both fail BK or estimate badly, ship the
contemporaneous `wproxy` at a calibrated RBA-anchored elasticity — the lowest-risk way to satisfy the
audit finding, disclosed as a reduced-form (non-SFC) divergence from ECB-MC.

**If the channel stays report-only (worst case):** disclose in the paper §7.5 candid-limitations
register (alongside the existing VAR-dl non-monetary disclosure) that AUSPAC's wealth/NFA machinery
is report-only because the deviation-form architecture cannot host a trending wealth level without
the I(2)/n_exp 5->6 BK break, and that ECB-MC itself routes the consumption-relevant NFA as an
**exogenous share-of-GDP** (Section 2.4) — i.e. the divergence is narrower than "no wealth channel":
it is "no live wealth-stock loading on consumption," with the bounded objects (`nfa_gdp`, `ph_gap`,
`w_H`) all present and ready.

---

## 8. RESUME POINTER

**Deliverable / this doc:** `/Users/davidstephan/Documents/AUSPAC/WEALTH_CONSUMPTION_SCOPING.md`

**The audit that spawned this:** `AUSPAC_vs_ECBMC_DEEP_AUDIT_2026-06-14.md` (the one open structural
divergence; names this doc at lines 28, 80). Memory: `project_ecbmc_deep_audit_2026_06_14`.

**ECB-MC equation refs:** `.scratch_refs/ecb_mc_equations.txt` (consumption L232-241; wealth
L960-965; net-lending/saving L942/L956; disposable income L275/L741; property income / NFA leg
L694-698; endogenous NFA L598-610; exogenous-variable table incl. `DE_S_RW_NFAN` L996) +
`.scratch_refs/ecb_mc_variables.txt` (`DE_HH_OCOR` L527, `DE_HH_TWR`, `DE_HH_TWN`, `DE_HH_FWN` L564,
`DE_HWN` L489, `DE_S_RW_NFAN` L1273, `DE_RPPD` L1304).

**Live model:** `dynare/au_pac.mod` — consumption `diff(ln_c_level)` :1843; ECM target `c_hat`
:1861; report-only target `dln_c_star_bar` :2668 / `c_gap` :2671; `ph_gap` :3161; `nfa_gdp` :2832 /
`tb_gap` :2814 (severed-channel comment :2822-2829, M7 disclosure :2807); `w_H` :3222 / `b_H` :3210 /
`yf_H` :3184; `wt_H_real_gap` AR(1) :3309-3310; hard-zeroed PAC loading :829 (note :825-828);
`alpha_c_r=0` :1033; `phi_fo=0.70` :1485; `nfa_reval=0.45` :1129 (TODO :2806).

**Gates:** `dynare/check_bk_var.m` (NONMON, REGIME=0 production), `dynare/check_bk.m` (REGIME=2/O2),
`dynare/check_moments.m` (sim-vs-data ratios), `gen_var_irfs.m` (monetary baseline),
`run_port_regression` (estimator harness). Headless:
`/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk_var.m')"`
(memory `reference_bk_verify_toolchain`).

**Data:** `data/download_abs_rba.m` (add 5232 T35 + 5302 IIP URLs, refresh 6432);
`data/build_dwelling_data.py` (descriptor-match parse template);
`data/pac_blocks/matlab_io/load_abs_csv_col.m` (CSV day-first/SA guard); in-repo
`data/abs_rba/rba_e2_data.csv` (E2 ratios), `rba_d2_data.csv` (D2 credit),
`abs_5206_household_income.xlsx` (5206 T20). Estimation precondition:
`git show 7995ce7^:dataset.csv > dataset.csv`.

**Relevant memories:** `project_ecbmc_deep_audit_2026_06_14` (the audit), `project_ecbbase_rebuild`
(P4 wealth / P6 consumption re-arch BLOCKED-DATA; REGIME=0 trending-cointegration-safe commit
8a158be; rejected housing proxy commit 3691196), `project_levels_phase5_trade` (the I(2)/n_exp 5->6
break path + scratch_bk_test evidence), `project_belief_regen_ecbmc_dl` (h_pac regen = expensive
route), `project_coupling_rescale` + `project_deep_audit_2026_06_10` (units doctrine, check_moments),
`project_estimation_port_matlab` (run_port_regression gate, readcell date trap),
`reference_dataset_csv` (dataset.csv restore), `reference_bk_verify_toolchain` (headless BK),
`project_trade_b1_constrained` (ABS Series-Type / off-by-one parse bug), `project_overview`
(coefficient policy).

**Recommended entry point for the fresh session:** Phase B0 with Strategy (a) — add a `wealth_gap`
state (`kappa_ph*ph_gap + kappa_nfa*nfa_gdp`) with `alpha_c_w=0`, prove bit-identical under both
gates, then Phase B1 turn it on in REGIME=0. No data download needed to start; Phase D is the
precondition only for the faithful Strategy-(b) upgrade (Phase B3).
