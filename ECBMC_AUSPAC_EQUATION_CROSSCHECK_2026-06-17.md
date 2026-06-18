# ECB-MC ↔ AUSPAC Equation Cross-Check

**One-by-one comparison of AUSPAC (`dynare/au_pac.mod`, branch `nominal-pq-p0`) against ECB-MC (wp3119) Appendix E equations + Appendix F variable definitions.**

Date: 2026-06-17 · Author: synthesis agent (14 verified per-domain cross-checks + completeness critic)

---

## 1. Introduction — method, sources, caveats

### Method
Each AUSPAC behavioural/identity equation was located in the live `dynare/au_pac.mod` (verbatim RHS + line number), decoded against its ECB-MC counterpart in `.scratch_refs/ecb_mc_equations.txt` (with cryptic names decoded via `.scratch_refs/ecb_mc_variables.txt`), and classified:

- **exact** — same spec AND same style.
- **equivalent** — same economics; only the deviation-vs-levels re-expression differs.
- **different** — substantive spec difference (different regressors / target / functional form / nominal-accounting treatment).
- **auspac-only** / **ecbmc-only** — no counterpart on the other side.

The ECB-MC `..._PAC_PE` companion-VAR literals (the backward expectation) are IGNORED per brief; the focus is the core spec: the error-correction TARGET, the speed/adjustment, the cointegrating/long-run relation, and the IDENTITY equations. AUSPAC's mirror expectation machinery (`pac_expectation_*`, the `b_*` belief-VAR block, `pv_*_aux`) is likewise treated as plumbing.

### Sources
- ECB-MC App E equations (German "DE" block; other countries structurally identical): `.scratch_refs/ecb_mc_equations.txt`
- ECB-MC App F variable definitions: `.scratch_refs/ecb_mc_variables.txt`
- AUSPAC model: `dynare/au_pac.mod` (308 named equations)
- Prior context built on: `AUSPAC_vs_ECBMC_DEEP_AUDIT_2026-06-14.md`, `ECBMC_REARCH_SKETCH.md`, `ECBMC_vs_AUSPAC_gap_architecture.md`, `ECB_BASE_ALIGNMENT_ROADMAP_2026-06-15.md`.

### The 5 structural caveats (classify against these; do NOT re-litigate)
1. **Deviation-vs-levels.** AUSPAC is in STATIONARY DEVIATION/GAP form (SS=0); ECB-MC is in TRENDING LEVELS. An AUSPAC eq that is the ECB-MC eq re-expressed in deviations is **equivalent**, not **different**.
2. **GDP inversion.** AUSPAC: `ln_Q = potential(ln_QN) + gap(yhat_au)`. ECB-MC builds GDP bottom-up = Divisia of real *expenditure* components + statistical-discrepancy residual `res_DE_YER`; gap = identity `100*(logYER − logT_YER)`. The F2 flip made the AUSPAC MARKET gap a demand-minus-potential residual, *partially* aligning the two.
3. **4-sector F2 hybrid.** AUSPAC = mining / non-mining-market / non-market / dwellings (+ agriculture); ECB-MC = a single Cobb-Douglas production sector. AUSPAC's mining/agriculture/non-market PRODUCTION blocks have NO ECB-MC counterpart (**auspac-only**).
4. **Backward PAC.** Both solve REGIME=0 PURELY BACKWARD (PAC + backward-VAR expectations); App E has 0 forward leads.
5. **Nominal-P×Q overlay.** ECB-MC uses nominal = `P·Q` component identities (`DE_HH_CON = DE_HH_COR · DE_HH_COD`; nominal GDP = Σ`P_i·Q_i`; shares = nominal_i/nominal_GDP, ENDOGENOUS and live). AUSPAC historically used FIXED-WEIGHT real aggregation; it now carries a nominal-P×Q **reporting overlay** (`share_*_nom` leaves, bit-identical) + a Divisia (current-nominal-share-weighted) GDP deflator `piQ` whose reweighting term is **second-order** (identically zero at order=1). Treat nominal-identity STYLE as a first-class check in every domain.

---

## 2. Summary table (by domain)

| Domain | exact | equiv | different | auspac-only | ecbmc-only | Headline divergence |
|---|---:|---:|---:|---:|---:|---|
| GDP aggregation / closure / output-gap identities | 0 | 6 | 2 | 2 | 1 | GDP built from sector VAs (production axis) vs ECB demand-Divisia; gap is a residual identity on both. |
| Potential output & supply side | 0 | 14 | 2 | 6 | 0 | Single CD potential ↔ VA-weighted SUM of 5 sector potentials; participation & hours classified *different*. |
| Household consumption | 0 | 5 | 3 | 1 | 0 | LR target is reduced-form AR(1) (no wealth/3-way perm-income); wealth enters SR not LR; nominal identity report-only. |
| Business (non-residential) investment | 0 | 8 | 2 | 3 | 0 | Accelerator is output-GAP not output-GROWTH; AUSPAC adds a 2nd mining-investment leg; nominal identity report-only. |
| Residential investment & house prices | 0 | 6 | 5 | 4 | 0 | House-price reverts to trend (no income/stock/user-cost cointegrating LEVEL target); composite housing user-cost absent. |
| Inventories / changes in stocks | 0 | 1 | 4 | 0 | 3 | AUSPAC has NO stock variable: a flow-AR(1) gap replaces ECB's stock-EC-to-trend-ratio + nominal-residual closure. |
| Exports (volumes & deflator) | 0 | 4 | 2 | 2 | 1 | LR target splits exports into world-demand + a domestic-mining-capacity (supply) share; commodity-in-AUD anchor. |
| Imports (volumes & deflator) | 0 | 2 | 1 | (split legs) | (intra/extra) | Energy import deflator is a full FR-BDF sticky ECM vs ECB's static exogenous oil/commodity identity. |
| VA & expenditure deflators, GDP deflator | 0 | 9 | 3 | 5 | 1 | GDP deflator BUILT supply-side (sector-VA composite + Divisia) vs ECB's residual nominal/real; nominal P·Q report-only. |
| HICP / CPI & components | 0 | 7 | 4 | 6 | 0 | Energy/food/core sub-indices are static report-only mixes vs ECB PAC-EC to price-LEVEL targets; flat-Phillips routed via wages. |
| Wages & labour market | 0 | 8 | 1 | 1 | (feeders) | Wage Phillips on nominal-wage-inflation w/ explicit productivity-index + rw-norm EC vs ECB real-comp-gap-to-target; no wage-bill identity. |
| Monetary policy & interest rates | 0 | 11 | 4 | 4 | 1 | AUSPAC has an ACTIVE RBA Taylor rule; ECB-MC policy rate is EXOGENOUS (currency-union); no sovereign-debt-spread channel. |
| Exchange rate, NFA, CA, country premium | 0 | 2 | 4 | 3 | 1 | ECB-MC has NO FX/UIP equation (exogenous); AUSPAC endogenizes the AUD entirely + adds NFA stock-EC; external block report-only. |
| Household income, wealth & property income | 0 | 3 | 6 | 2 | 3 | No nominal disposable-income/wealth-stock SFC identities; financial-wealth leg severed (kappa_nfa=0); DSR vs net-interest-income. |
| Fiscal: spending, investment, taxes & debt | 0 | 2 | 5 | (several) | 0 | INVERTED: AUSPAC adds behavioural G/IG/tax-rate processes; ECB keeps them exogenous but keeps the live debt→spread channel AUSPAC gates off. |

**Overall (approximate counts across all rowed comparisons): ~0 exact · ~88 equivalent · ~48 different · ~41 auspac-only · ~12 ecbmc-only.** No comparison is "exact" — every match is at best **equivalent**, because AUSPAC's deviation/gap form is never byte-for-byte the ECB-MC trending-levels spec.

---

## 3. Per-domain comparisons

> Legend for match: `=` equivalent · `≠` different · `A` auspac-only · `E` ecbmc-only.

### 3.1 GDP aggregation, closure & output-gap identities

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Real GDP aggregation | `DE_YER` Divisia of real EXPENDITURE components + `res_DE_YER` (Closure 86–95) | `ln_Q` = VA sum of 5 sectors + `iv_gap` (`ln_Q` :2009) | `=` | ECB expenditure-Divisia vs AUSPAC production-VA sum (F2 vs single CD). |
| Output-gap identity | `DE_G_YER = 100·(logYER − logT_YER) + res_DE_G_YER` (103–104) | `yhat_au = ln_Q − ln_QN` (:1736) | `=` | Both = residual identity; ECB scaling ×100 + `res_DE_G_YER` on the gap, AUSPAC fractional deviation. |
| Potential output | single CD `DE_T_YER` (680–685) | `dln_y_star` = Σ 5 sector potentials (:2127), accumulated `ln_QN` (:1849) | `=` | Single CD vs VA-weighted sum; sector potentials are auspac-only. |
| Trend-GDP smoother | `DE_H_Q_YER`/`DE_T_Q_YER` smoother (248–280) | no smoother; `dy_bar_gap` RW trend-gap (:2779) | `≠` | Deviation-form RW trend-gap, not an HP-style smoother. |
| Sector-potential reconciliation | none (single `DE_T_YER`) | `ln_QN_recon` = Σ 5 potentials, weights Σ=1 (:2003) | `A` | 4–5-sector partition needs explicit reconciliation (≈4.6e-13). |
| Nominal GDP identity | `log(DE_YEN) = log(DE_YED)+log(DE_YER)` (84–85) | `nom_GDP := ln_Q + pQ_level` (overlay comment :2014) | `=` | ECB explicit live hub; AUSPAC report-only overlay. |
| Nominal shares | component real × deflator (82–83), endogenous | P0 overlay `share_*_nom`, report-only (:2011–2052) | `=` | ECB levels/live; AUSPAC deviation/report-only. |
| Divisia GDP deflator | implicit `DE_YED`, current-weighted (84–95) | `piQ` (:1821–1825), fixed-weight base + 2nd-order reweighting | `=` | Current vs fixed weights; reweighting zero at order 1. |
| Inventories closure | `DE_IVN` nominal residual closing `DE_YEN` (110) | `iv_gap` AR(1) (:2551) enters `ln_Q` additively (:2009) | `≠` | ECB residual plug; AUSPAC exogenous-driven additive level + `sd_gap` diagnostic. |
| Expenditure reconciliation | none (Divisia IS live GDP) | `ln_Q_E`/`yhat_E`/`sd_gap` (:2558/2560/2575) | `A` | AUSPAC report-only GDP-P vs GDP-E reconciliation wedge. |
| Income-side closure | `DE_GOSMIN = YEN − CEN − TIN` (96) | none — no income-side closure | `E` | ECB income approach; AUSPAC has no nominal income accounting (deviation-form). |
| **Market-demand residual gap** *(critic Priority-1)* | `res_DE_YER` / `res_DE_G_YER` (GDP/gap residual, 86–104) | `yhat_nm_resid = ln_Q_nm_dem − w_qn_nm·ln_QN_nm − kappa_mqc·qn_m_abs + w_qn_nm·eps_q` (:2605); demand EC `−theta_dem·yhat_nm_resid(-1)` in `dln_Q_nm_dem` (:2596) | `=` | THE live F2 market term of `yhat_au`. Same gap-as-residual role; SUBSTANTIVE add = the `theta_dem` demand→potential cointegration EC (no ECB counterpart — ECB lets bottom-up Divisia + competitiveness stabilize). `kappa_mqc` RETIRED to 0. |

### 3.2 Potential output & supply side

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Aggregate potential | one level CD `log(DE_T_YER)` (680–685) | VA-weighted sum of sector potential GROWTHS → `ln_QN` (`dln_y_star` :2127, `ln_QN` :1849) | `=` | Single CD ↔ multi-sector additive (deviation form). |
| Non-mining-market potential | CD term inside `DE_T_YER` (680–685) | `dln_y_star_nm` (:1900) keeps `α·dK + (1−α)·dLab + dTFP`, ADDS export-capacity `kappa_xq·(dln_wdr−g_world)` & `−kappa_unm·Δu_star_gap` | `=` | Core CD form identical; AU export-pull & trend-NAIRU loadings added. |
| CES vs CD | pure CD, unit elasticity | `sigma_nm`=0.545/`sigma_ces`=0.5366 enter ONLY factor demand (`dln_ib_star_bar` :2266); labour CES dormant (`lambda_hyst`=0) | `=` | Trend is CD on both sides; sub-unity σ confined to investment FOC. |
| Trend TFP | deterministic `Q_T_PRO` + small residual (686–689) | `ln_tfp_LR` RW + `ln_tfp` slow EC (rho=0.95) (:2130/2133/2136) | `=` | Same role; AUSPAC splits permanent vs transitory TFP (cointegration fix). |
| Productivity→labour conversion | baked into CD | explicit `dln_prod = dln_tfp/(1−alpha_k)` (:2139) | `=` | Needed for wage Phillips + potential-employment; `alpha_k`≠`alpha_nm` is a disclosed seam. |
| Capital PIM | `DE_SKFR` levels (687–688) | `dln_k` log-linear PIM w/ BGP I/K=g+d (:1846), `ln_K` (:2080) | `=` | Same accumulation; AUSPAC per-sector stocks. |
| Residential capital | `DE_SKHR` (455–456/677–678) | `dln_k_dw`/`ln_K_dw` (:1984/1986) | `=` | Same PIM; AUSPAC then feeds a production-of-rent VA leg. |
| Trend/potential employment | built FROM exogenous inputs `DE_T_LNN = LFP·WAP·(1−NAIRU)` (515) | `dln_n_star_bar` derived FROM potential/productivity (:2185) | `=` | AUSPAC INVERTS (Okun inversion); same identity, opposite direction. |
| Working-age population | exogenous `DE_WAP` level (683/515) | `dln_pop_bar` exogenous AR(1) growth (:2725) | `=` | Both exogenous; AUSPAC also routes pop into housing demand. |
| NAIRU | exogenous AR(1) `DE_T_R_LUN` → `de_t_r_lun_lr` (518–519) | `u_star_gap` AR(1)→0 (:2192), `nairu_rep` level (:2195) | `=` | Both AR(1); AUSPAC wires NAIRU into BOTH wage slack AND potential. |
| Trend participation | exogenous AR(1) `DE_T_R_LFP` feeds potential (522–523) | `lfp_gap` AR(1), report-only (feeds only `u_meas_rep`) (:2201) | `≠` | ECB has a trend-participation-into-potential leg; AUSPAC's participation is a cyclical report-only gap (channel gated). |
| Hours per worker | `DE_C_LNH` ECM to trend-hours `DE_T_C_LNH` (497–525) | `h_gap` AR(1) on lagged output gap (:2206) | `≠` | ECB error-corrects actual→trend hours; AUSPAC is an output-gap labour-hoarding accelerator (no trend-hours target). |
| Mining potential | none | `dln_y_star_m` capital-ratchet w/ 4–16q time-to-build, `kappa_qk_m`<1 (:1891–1894) | `A` | AU resource supply block. |
| Non-market potential | none (govt = expenditure only) | `dln_y_star_nmk` govt own-production + public capital + care trend (:1906) | `A` | AU public-services quasi-industry. |
| Dwellings potential | none | `dln_y_star_dw_rep = kappa_qh·dln_k_dw(-1)` (:1993) | `A` | AU ownership-of-dwellings (imputed rent). |
| Agriculture potential | none | `dln_y_star_ag` trend + shock (:1967); weather gap `yhat_ag_gap` (:1971) | `A` | AU farm quasi-industry (rainfall-driven). |
| Potential residual | one AR(0.9782) `DE_EPS_L_DE_T_YER` (685/690) | distributed: `eps_y_nmk`, `eps_y_ag`, `eps_tfp_LR`, `rho_tfp`=0.95 | `=` | Same idea, sector-distributed. |
| Sector-potential reconciliation | none | `ln_QN_recon` (:2003) | `A` | 5-way partition needs an identity. |

### 3.3 Household consumption

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Real consumption PAC EC | `Δlog(DE_HH_COR)` EC to `DE_HH_OCOR`, growth inertia, HtM `(1−γ)·DLYHLT` (232–236) | `ln_c_level` (:1638): `b0_c·(c_hat−ln_c_level)` + inertia + PAC-exp + gap regressors + HtM | `=` | Same PAC-EC; AUSPAC adds AU-data gap regressors; wealth in SR here vs ECB LR. |
| LR consumption target | `log(DE_HH_OCOR)` = net real wealth `TWR` + 3 weighted permanent incomes + trend (237–241) | `c_hat` reduced-form AR(1) on cyclical income base + state gaps, NO wealth, NO 3-way perm-income (:1645) | `≠` | Reduced-form realized target (bounded/stationary, no ABS wealth/3-income observables). |
| Permanent-income object | `EDIRL/EDIRP/EDIR` discounted exp. of trend `T_YER` (192–207) | `pv_yh` PV/VAR-forecast of OUTPUT GAP → `dln_c_star_bar` via `kappa_inc`=0.05 (:2228–2233/2245) | `=` | Same role; gap-based feeding growth vs level feeding target. |
| Consumption trend/gap | none (single trending `DE_HH_COR`) | `ln_C_star`/`dln_c_star`/`ln_C` explicit trend+gap (:2056/2059/2226) | `A` | ll→dd architecture (trend + stationary gap). |
| Wealth → consumption | wealth in the LR target `OCOR`, FULL net wealth (fin+housing) (237/960–964) | `wealth_gap` (HOUSING-only, `kappa_nfa`=0) → SR eq, `alpha_c_w`=0.03 (:2765/1638) | `≠` | SR vs LR placement; housing-only vs full net wealth; no financial-revaluation leg. |
| Hand-to-mouth income | one combined `DLYHLT` (lab+transfer growth, de-meaned) (236/246) | split `b_HtM·(wt_H_real_gap−yhat_au)+b_HtM_tr·(tr_H_real_gap−yhat_au)` (:1638) | `=` | AU splits labour vs transfers (higher transfer MPC); income gaps vs growth. |
| Nominal consumption identity | `DE_HH_CON = DE_HH_COR·DE_HH_COD` LIVE driving aggregation (82) | `share_c_nom` fixed-weight report-only overlay (:2042) | `≠` | ECB endogenous-share live P·Q; AUSPAC fixed-weight report-only (migration in progress). |
| Consumption deflator dynamics | `Δlog(DE_HH_COD)` PAC-EC to `OCOD`, HICP/YED/MED pass-through (622–626) | `p_C_level` cumulant (:1770) + `pi_c` EC w/ pass-through (:2484) | `=` | EC + pass-through relocated to `pi_c`, not dropped. |

### 3.4 Business (non-residential) investment

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Real business-inv PAC EC | `Δlog(DE_BU_ITR)` EC to `DE_BU_OITR` + lags + accelerator (59–63) | `ln_ib_level_nm` (:1706) PAC-EC to `ib_hat`, lags, PAC-exp, `yhat_nm·b3_ib`; agg `ln_ib_level` (:1648) | `=` | Same PAC structure (ex-mining-market leg). |
| Accelerator / forcing | `DE_BUSINESS_AUX` = desired-K-ratio growth + real GDP GROWTH (64) | output GAP `yhat_nm·b3_ib` (:1706/1746) | `≠` | Growth-rate vs gap regressor (gap form; trend in LR target). |
| Target desired real inv | `DE_BU_OITR = K/Y·YER·(growth+depr)` (73) | `ib_hat = ...(ln_QN_nm_cyc − sigma_nm·rKB_hat)` (:1653) | `=` | Multiplicative K/Y vs log-linear CES FOC. |
| Desired K/Y ratio | `DE_BU_Y_ITR = share/user-cost` (74) | folded into `ib_hat` via `−sigma_nm·rKB_hat` (:1653) | `=` | Single elasticity vs explicit K/Y variable. |
| Real user cost (Jorgenson) | `DE_BU_U_ITR` multiplicative (75, w/ rel-price smoother 77–78) | `uc_k` additive %/q (:2255) | `=` | Additive linearization; W1 deflates by `piQ_dom` (AU 4-sector). |
| Financial cost / WACC | `DE_BU_L_ITN = w·CB + w·LRN + w·COE` (375/597) | `wacc = w·i_COE + w·i_LB_firms + w·i_BBB` (:2324) | `=` | Both bond/loan/equity WACC blends; AUSPAC adds leverage spreads. |
| User-cost gap → inv | direct into K/Y | `uc_k_gap` (:2258) → `rKB_hat` (:1661) → `ib_hat` | `=` | Gap + belief-companion (deviation form). |
| Capital PIM | implicit in K/Y ratio | explicit `dln_k` (:1846) | `A` | Needed to drive sector potential. |
| Mining business investment | none | `dln_ib_m` ECM to commodity-quasi-rent cash flow `ib_m_hat` (:1874/1872) | `A` | AU resource supply block (no user-cost FOC, no PAC). |
| Nominal business-inv identity | `DE_BU_ITN = ITR·ITD` LIVE → `DE_ITN` (83/105) | `share_ib_nom` report-only overlay (:2044) | `≠` | ECB primitive nominal identity; AUSPAC report-only. |
| Business-inv deflator | `Δlog(DE_BU_ITD)` EC to `OITD` = YED+MTD blend (627–630/638–640) | `pi_ib` EC to `p_IB_star_level` = VA-price + import-price blend (:2488/1784) | `=` | Both blend domestic + import price; SR-vs-LR placement of the import term. |
| Jorgenson reporting/hysteresis ladder | none | `dln_ib_star_bar`/`ln_IB_star` reporting target, `lambda_hyst`=0 (:2266/2062) | `A` | dd-levels scaffold; hysteresis leg OFF (LR-neutral). |

### 3.5 Residential investment & house prices

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| House-price equation | `Δlog(DE_S_RPPD)` PAC-EC to structural target `DE_OS_RPPD`, no other forcing (443–445) | `dln_ph` reduced-form growth + rate/demand forcings − `lambda_ph·ph_gap` (:2624); `ph_gap` RW (:2629) | `≠` | ECB EC-to-structural-fundamental-LEVEL; AUSPAC reduced-form growth reverting to trend, fundamentals as growth forcings. |
| House-price cointegration target | `DE_OS_RPPD` = income/housing-stock + real user cost (446–448) | none (implicit ph_gap=0); fundamentals enter growth eq (`hd_gap`, real-rate) | `≠` | No level cointegration; no household-income term; demand-pressure (pop − dwelling-stock) substitutes. |
| Real housing user cost | `DE_HH_U_IHR` = mortgage − π + housing tax − exp. capital gain (454) | no composite; real-rate gap `alpha_ph_r` + (cap-gain `c_eg` relocated to investment) | `≠` | No composite user-cost level; no housing-tax term; cap-gain repurposed. |
| Residential-inv PAC EC | `Δlog(DE_HH_IHR)` EC to `DE_HH_OIHR`, 3 own-lags (767–772) | `ln_ih_level` (:1672) EC to `ih_hat`, 2 lags, PAC-exp, Tobin-Q, cap-gain, pop | `=` | Same EC; AUSPAC adds wp1044 Eq67 Tobin-Q + cap-gain momentum forcings. |
| Residential-inv target | `DE_HH_OIHR` cointegrates GDP + user-cost + Tobin-Q (773–776) | `ih_hat` reduced-form aux-VAR on output/rate/inflation/slack gaps (:1676) | `≠` | Generic cyclical target; Tobin-Q placed in the diff eq, not the target. |
| Residential-inv user cost | `DE_HH_U_IHR2` long-rate − exp. rel-price growth (780) | none standalone; rate gap `a_ih_i` + cap-gain momentum | `≠` | No composite long-rate residential user cost. |
| Residential capital PIM | `DE_SKHR` (455–456) | `dln_k_dw`/`ln_K_dw` (:1984/1986) | `=` | Deviation-form PIM w/ BGP loading. |
| Housing demand pressure | none | `hd_gap = rho·hd_gap(-1) + (dln_pop_bar − dln_k_dw)` (:1990) | `A` | AU population-driven dwellings-per-capita shortage. |
| Dwelling-services VA (Production-of-Rent) | none | `dln_y_star_dw_rep`/`yhat_dw_gap`/`ln_Q_dw` (:1993/1757/2001) | `A` | AU dwellings quasi-industry. |
| Rent / dwelling-services VA deflator | none (rent in HICP) | `pi_Q_dw`/`p_Qdw_level` (:1996/1998) | `A` | AU rent-VA producer block; feeds CPI rent leg. |
| Residential-inv deflator | `Δlog(DE_HH_IHD)` EC to `OIHD` = MTD+YED blend (631–635/641–643) | `pi_ih` EC to `p_IH_star_level` = VA + import blend (:2492/1791) | `=` | Both blend domestic + import price; domestic tilt (AU domestically produced). |
| Nominal residential-inv identity | `DE_HH_IHN = IHD·IHR` LIVE → `DE_ITN` (782/105) | `share_ih_nom` report-only overlay (:2046) | `≠` | ECB primitive; AUSPAC report-only. |
| Housing wealth → consumption | structural GOS/property-income SFC chain `DE_HH_GOS` (692) | reduced-form `wealth_gap` (housing live, ext OFF) → `alpha_c_w`=0.03 (:2765) | `=` | Same channel; SFC vs reduced-form (external SFC leg data-gated). |
| Adaptive expected capital gains | embedded in user costs (Q16 avg, load 0.4) (453–454/780) | `c_eg·dln_ph(-1)` momentum in residential INV (:1672) | `=` | Same object (`c_eg`≈0.55 "brackets ECB-MC 0.4"), relocated to investment. |

### 3.6 Inventories / changes in stocks

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Inventory STOCK error-correction | `Δlog(DE_SIVR)` EC to trend stock/GDP ratio `DE_T_Y_SIVR` + GDP-growth accelerator (457–461) | `iv_gap = rho_iv·iv_gap(-1) + psi_iv·yhat_au(-1) + eps_iv` (:2550–2551) | `≠` | NO stock variable (grep-confirmed); flow-AR(1) replaces stock-EC; accelerator on output GAP not GDP growth ("ECB-MC transfer B1"). |
| Stock/GDP trend ratio (EC target) | `DE_T_Y_SIVR` slow trend; `DE_Y_SIVR=SIVR/YER` (462–464) | none — AR(1) reverts to 0 | `E` | No stock ⇒ no stock/GDP trend (deviation form). |
| Change-in-inventories FLOW | `DE_IVR = DE_SIVR − DE_SIVR(-1)` (derived) (465) | `iv_gap` is the primitive, GDP-scaled (:2551) | `≠` | Causal direction reversed (flow primitive vs derived stock difference). |
| Inventories → real GDP | nominal residual closure `DE_IVN` (110) + Divisia stock-growth contribution (93–94) | additive `+ iv_gap` into `ln_Q` (:2009) | `≠` | Residual-vs-additive; stock-growth-vs-flow-level; nominal-vs-real. |
| Inventory contribution to expenditure accumulators | flow = stock difference, consistent | `(iv_gap − iv_gap(-1))` in report-only `yhat_dom`/`ln_Q_E`/`ln_Q_div` (:2541/2558/2568) | `≠` | Level-vs-Δ split is a deliberate double-count guard; report-only diagnostics have no ECB analog. |
| Household-sector inventory split | `DE_HH_IVN` (944–945) → `DE_HH_KFN` (949) | none | `E` | No SFC sector accounts for households. |
| Inventory shock | `res_DE_SIVR` family (multiple host eqs) | `eps_iv` on the flow AR(1) (:2551) | `=` | Same economic role; single vs multiple residuals; host spec differs. |

### 3.7 Exports (volumes & deflator)

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Real-export EC / SR dynamics | `Δlog(DE_XTR)` PAC-EC to `DE_OXTR` + world-demand GROWTH + rel-price GROWTH (810–813) | `dln_x` (:2388): drift + AR + EC + `yhat_us` + `s_gap` | `=` | SR demand is foreign GAP not growth; SR competitiveness is RER LEVEL not own-vs-competitor deflator. |
| Real-export LR target | `DE_OXTR` = world demand (unit) + competitiveness (832–834) | `ln_x_eq` SPLITS into world-demand share + domestic mining-capacity `ln_QN_m` share + RER (:2380) | `≠` | ~51% exports are supply-determined resources (mining capacity, not foreign demand). |
| World-demand driver | `DE_WDR` extra/intra-area composite (866–868) | `ln_wdr` single trading-partner trend (:2376) + `yhat_us` cyclical | `=` | No intra/extra split for AU. |
| Export deflator EC | `Δlog(DE_XTD)` EC to `DE_OXTD` + competitor/import-price pass-through (805–809) | `pi_x` EC to `p_X_star_level` + commodity-in-AUD pass-through (:2503) | `=` | Commodity-in-AUD replaces competitor prices (price-taker). |
| Export deflator LR target | `DE_OXTD` anchored on competitor prices `DE_CXD` (828–831) | `p_X_star_level` = VA-price + commodity-in-AUD blend (:2497) | `≠` | World commodity price, not competing-exporter index. |
| Nominal exports identity | `DE_XTN = XTR·XTD` LIVE → GDP/TB/NFA (857) | `share_x_nom` report-only overlay (:2034) | `=` | Deviation log-linearization; NFA avoids nominal levels (I(2) guard). |
| Intra/extra-area export split | `DE_XXR/XXD` etc. (814–821) | none | `E` | AU not a currency union. |
| Resource/non-resource decomposition | none | `dln_x_res`/`dln_x_nonres` reporting legs (:2392/2395) | `A` | AU resource-export split (report-only). |
| Export-capacity → potential | none | `kappa_xq·(dln_wdr − g_world)` in `dln_y_star_nm` (:1900) | `A` | Inverted-GDP needs world demand to lift potential (else permanent gap). |

### 3.8 Imports (volumes & deflator)

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Real-import volumes (EC + LR + indicator) | `DE_MTR` EC to `DE_OMTR` on import-content `DE_WER` + rel-price (784/794–797/822–824/847) | `dln_m_ne` (:2430) EC to `ln_m_ne_eq` on `iad` (import-content demand) + `s_gap`; composite `dln_m` (:2399) | `=` | Same EC; deviation form; AUSPAC splits energy/non-energy + business/housing inv + re-routes mining capex. |
| Non-energy import deflator | `DE_MEED` EC to `DE_OMEED` (CMD/YED blend) (784–787/825–827) | `pi_m_ne` EC to `p_M_ne_star_level` (VA + FX-competitor blend) (:2459/2456) | `=` | Two-step EG ECM; `pibar_au` anchor vs `EHIC`; explicit FX via `e_level`. |
| Energy import deflator | `DE_MED` = static `0.8·oil + 0.2·commodity` identity, exogenous (854–855) | `pi_m_e` FULL sticky two-step ECM onto oil-in-AUD (:2470) | `≠` | Dynamic sticky ECM (FR-BDF Eq90-91) vs instantaneous identity. |
| Intra/extra-area import split | `DE_MXR/MXD/MNR/MNN` (798/802/861/864) | none | `E` | AU single rest-of-world. |

### 3.9 VA & expenditure deflators, GDP deflator (nominal P·Q style)

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| GDP deflator (top-level) | residual `log(YEN)=log(YED)+log(YER)` (84–85), implicit Divisia price index | `piQ` BUILT supply-side = sector-VA-price composite `pQ_level` (:1620) + Divisia reweighting (:1821–1825) | `≠` | ECB residual nominal/real; AUSPAC inverts on the price side too (fixed-weight base + 2nd-order reweighting). |
| Nominal GDP = ΣP·Q identity | `DE_YEN` live hub → GOS/inventories/deflator (84–110) | no live nominal GDP; report-only `share_VA_sum_nom`/`share_E_sum_nom` (:2032/2052) | `≠` | ECB load-bearing; AUSPAC first-order report-only (bit-identical). |
| Consumption deflator | `DE_HH_COD` PAC-EC to `OCOD`∝HICP (622–626/636) | `pi_c` EC to `p_C_star_level` (VA + non-energy import) + GST term (:2484/1777) | `=` | Anchors to domestic VA price not HICP (HICP circular); same family. |
| Business-inv deflator | `DE_BU_ITD` EC to `OITD` (YED+MTD) (627–630/638–640) | `pi_ib` EC to `p_IB_star_level` (:2488/1784) | `=` | Both VA+import blend. |
| Housing-inv deflator | `DE_HH_IHD` EC to `OIHD` (MTD+YED) (631–635/641–643) | `pi_ih` EC to `p_IH_star_level` (:2492/1791) | `=` | Both VA+import blend. |
| Aggregate investment deflator | `DE_ITD = ITN/ITR` (implicit Divisia) (105–107) | none (deflators kept disaggregated) | `E` | Not built (real/gap aggregation). |
| Non-energy import deflator | `DE_MEED`/`DE_MXD` ECM (784–801/825) | `pi_m_ne` (:2459) | `=` | FX-bearing competitor target. |
| Energy import deflator | `DE_MED` (791–793) | `pi_m_e` (:2470), composite `pi_m` (:2474) | `=` | Both split energy/non-energy. |
| Export deflator | `DE_XTD` ECM to `OXTD` (805–831) | `pi_x` (:2503) | `=` | Commodity-in-AUD anchor. |
| Government deflator | NO live govt-deflator eq; `DE_GCD_N` variable-list-only/exogenous | `pi_g` Baumol = public-wage − public-productivity (:2533); `p_Qg_level` (:1622) | `A` | AUSPAC adds an explicit Baumol eq where ECB has none live. |
| Non-mining VA deflator | none (GDP deflator IS the single VA price) | `pQ_level_nm` PAC (ULC + user-cost + RER) EC to `piQ_hat` (:1695/1626) | `=` | The supply-side hub feeding every expenditure deflator + GDP deflator. |
| Mining VA deflator | none | `pi_Q_m` = USD commodity at nominal FX, full pass-through (:1941); `p_Qm_level` (:1878) | `A` | AU price-taker resource VA. |
| Dwelling-services VA deflator | none | `pi_Q_dw` (:1996) | `A` | AU rent VA. |
| Domestic (ex-mining) GDP deflator | none | `piQ_dom` (:1830) | `A` | Strips mining export prices for the consumer block. |
| Nominal VA-share decomposition | endogenous live shares (82–83) | `share_Q*_nom` report-only leaves (:2022–2030), fixed `w_pq_*` base | `≠` | Live endogenous shares vs report-only first-order share devs. |
| Nominal trade balance | `DE_XTN/MTN/TBN` live (856–857/620) | `share_x_nom`/`share_m_nom` report-only (:2034/2036) | `≠` | Migration seam. |
| Deflator level accumulators | `log(DE_*D)` natural levels | de-drifted `p_*_level = p_*(-1) + (pi_* − pibar_au)`; mining/dwelling accumulate raw (already SS=0) | `=` | dd-migration scaffolding (deviation form). |
| CPI / HICP aggregate | `log(DE_HICP)` = energy+ex-energy blend + `DE_ZHICP` (414–417) | `pi_au` food/energy/rent/core blend (:1766) | `=` | AU adds rent leg; ECB nests food in HEX + carries ZHICP residual. |

### 3.10 HICP / CPI & components

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Headline CPI/HICP aggregation | `log(DE_HICP)` weighted log-levels of HEG/HEX (414–416) | `pi_au` fixed-weight food/energy/rent/core inflation rates (:1766) | `=` | Deviation form; AU rent leg; ECB ZHICP residual. |
| Energy sub-index | `DE_HEG` PAC-EC to `DE_OHEG` (YED+MED) + tax (386–391/406–408) | `pi_au_energy` static `pi_m`+anchor+commodity-in-AUD mix (:2704) | `≠` | Static report-only mix vs PAC-EC to price LEVEL; EC carried by `pi_c`. |
| Food sub-index | `DE_HIF` PAC-EC to `DE_OHIF`∝YED + tax (400–403/412–413) | `pi_au_food` AR(1) `piQ_dom`+anchor+commodity mix (:2701) | `≠` | Report-only; no level-EC; ex-mining domestic deflator. |
| Core sub-index | `DE_HEF` own PAC-EC to `DE_OHEF` (YED+MEED) + tax (377–383/409–411) | `pi_au_core = pi_c + eps_pi` (:2708) | `≠` | Definitional pass-through of `pi_c`; EC lives in `pi_c`. |
| Consumption deflator (underlying) | `DE_HH_COD` EC to `OCOD`∝HICP (622–626/636–637) | `pi_c` EC to `p_C_star_level` + GST (:2484) | `=` | Domestic VA driver; same FR-BDF family. |
| GDP-deflator inflation Phillips | `DE_A_YED` behavioural Phillips (wage gap + 0.4286·output gap + MED + EHIC) (920–931) | `piQ` = Divisia aggregation IDENTITY (:1821); activity slope in belief `b_pi_au_gap` (:1609) | `≠` | ECB puts the output-gap Phillips on the GDP deflator; AUSPAC routes the (flat) slope via wages + belief companion. |
| Domestic ex-mining VA inflation | none | `piQ_dom` (:1830) | `A` | Strips export prices households never pay. |
| Tradeables CPI | none | `pi_au_trad` (:2711) | `A` | RBA reporting convention (report-only). |
| Non-tradeables CPI | none | `pi_au_nontrad` residual (:2714) | `A` | RBA reporting convention. |
| Trimmed-mean inflation | none (ex-food-ex-energy core) | `pi_au_trim` AR(1) on `piQ_dom` (:2718) | `A` | RBA headline underlying gauge. |
| Rent / dwelling-services CPI leg | none (folded in HEF) | `pi_au` rent term via `pi_Q_dw` (:1766/1996) | `A` | AU 4-sector dwellings + large CPI rent share. |
| CPI/inflation gap | `DE_G_A_YED = A_YED − target` (936) | `pi_au_gap = pi_au − pibar_au` (:1726) | `=` | Anchors on CPI (RBA target). |
| Inflation expectations / anchor | `DE_EHIC` + slow-drift `DE_A_YED_TAR` (932–938) | `pibar_au` single endogenous anchor (:1809) | `=` | Folds expectations+target into one (ECB-BASE eq71). |
| Wage Phillips / comp per employee | `DE_C_CER` real-comp-gap EC to productivity-target (888–895) | `pi_w` nominal-wage Phillips w/ prod-index + rw-norm EC (:2178) | `=` | See Wages domain. |
| Unit labour cost | implicit in `DE_C_CER`/`DE_A_YED` | `dln_ulc = pi_w − dln_prod` (:2142); `rw_gap` (:2608) | `=` | Explicit ULC + real-wage-norm EC. |

### 3.11 Wages & labour market

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Wage Phillips | `DE_G_C_CER` real-comp-gap EC, − lagged u-gap slack (888–891) | `pi_w` nominal-wage-inflation Phillips: inertia + `pi_c` + `−kappa_w·pv_u_gap` + `+kappa_w·u_star_gap/100` + `(1−lambda_w)·dln_prod` + mining-spillover + `−lambda_rw·rw_gap` (:2178) | `=` | Real-comp-gap vs nominal-inflation form; PV/expected u-gap slack; explicit prod-index + rw-norm EC. |
| Real-comp LR target | `DE_C_CER_TAR` = trend productivity × price wedge + trend (892–894) | none standalone; in `pi_w` via `(1−lambda_w)·dln_prod` + `−lambda_rw·rw_gap` | `=` | Cointegration re-expressed as indexation + rw-growth EC. |
| Nominal wage/comp identity | `DE_C_CEN`/`DE_WAN = C_WAN·LEN` (896–905) | none (only `pi_w`/`dln_ulc`) | `≠` | No income-side nominal wage-bill accounting. |
| Employment EC + accelerator | `Δlog(DE_LNN)` EC to `DE_OLNN` + output-GROWTH accelerator (491–496/510) | `ln_n_level_nm` (:1716) EC to `n_hat` (:1683), 4 lags + `yhat_nm` forcing | `=` | Output-GAP forcing; reduced-form target (no wage-cost wedge); richer SR lags. |
| Sectoral / mining employment | none (single `DE_LNN`) | `ln_N_m` w/ NEMIN inv-accelerator (:1932); `ln_N_nmk` (:1961); `ln_N_ag` (:1977); wage satellites `pi_w_m`/`pi_w_nmk` | `A` | AU 4-sector labour split. |
| Unemployment rate | `DE_R_LUN = 100·(1 − LNN/LFN)` (520) | `u_gap = −ln_n_level` (:2167); report `u_meas_rep` (:2211) | `=` | Deviation linearization (LF gap shut off; participation gated). |
| NAIRU | `DE_T_R_LUN` AR(1)→LR const (518–519) | `u_star_gap` AR(1)→0 (:2192) | `=` | Both AR(1); AUSPAC wires NAIRU into wage + potential. |
| Participation | `DE_R_LFP` EC to trend + discouraged-worker u-gap (506–509) | `lfp_gap` AR(1) + u-gap, report-only (:2201) | `≠` | Report-only gap; feedback into live u-gap GATED. |
| Hours per worker | `DE_C_LNH` EC to trend hours (497–500) | `h_gap` AR(1) on output gap, report-only (:2206) | `≠` | Output-gap accelerator; no trend-hours target. |
| Okun's law | implicit (accelerator + identity) | implicit (`u_gap=−ln_n_level`); `okun_coeff` live only in belief `b_u_gap` (:1612) | `=` | Same implicit chain; explicit Okun shortcut retired from structural u-gap. |
| Unit labour cost | implicit `DE_C_CER`→`DE_A_YED` (929) | `dln_ulc` explicit (:2142), feeds `pQ_level_nm` | `=` | Same content, explicit naming. |

### 3.12 Monetary policy & interest rates

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Policy reaction function | NONE — `U2_STN` EXOGENOUS (varexo, 1021) | `i_gap` active inertial Taylor rule (:1761); `i_au = i_gap + ibar` (:1719) | `≠` | Currency-union member takes EA rate; AU floats → needs own rule. |
| Short-rate trend anchor | none (whole rate exogenous) | `ibar` AR(1)→`i_ss` (:1800) | `≠` | Deviation form needs an explicit neutral-rate anchor. |
| 10y rate decomposition | `U2_OIS_10Y = U2_STN_E10Y + U2_TP_10Y` (331) | `i_10y = pv_i + tp + eps_10y` (:2299) | `=` | Same EH decomposition + i.i.d. shock. |
| EH expected-short-rate PV | `U2_STN_E10Y = 1/(1+m)·VAR-exp` (328) | `pv_i` recursive geometric PV (:2295) | `=` | Recursive vs single VAR-exp; same discounting. |
| Term premium | `U2_TP_10Y` AR(1) + exp. GDP GAP + US-TP (329–330) | `tp` AR(1) + `yhat_au(-1)` + `ustp_gap` (:2288) | `=` | Both load a GDP gap + US-TP spillover. |
| US term-premium input | `U2_dUSTP_10Y` de-meaned AR(1) (332–334) | `ustp_gap` AR(1)→0 (:2734) | `=` | AUSPAC gap = ECB de-meaned. |
| Sovereign / country premium | `DE_CP_10Y` on debt/GDP, deficit/GDP, GDP variance → `DE_YRB_10Y` (297–298/359) | none (debt→spread data-gated) | `E` | AAA sovereign; fiscal→premium not built. |
| Mortgage lending rate | `DE_HH_L_IHN` = w·STN + w·YRB + spread (349–350) | `i_lh` AR(1) blend short/long + spread (:2615) | `=` | AR(1) repricing-smoothing (AU variable-rate). |
| Business lending rate | `DE_LRN` blend + `DE_SLRN` AR(1)+exp-GDP-gap (351–352/339–340) | `i_LB_firms` blend + `s_LB_firms` AR(1)+leverage gap (:2318/2309) | `=` | Cyclical driver = leverage gap vs exp-GDP-gap. |
| Corporate bond rate | `DE_CB` blend + `DE_SCB` AR(1)+exp-GDP-gap (355–356/341–342) | `i_BBB` blend + `s_BBB` AR(1)+leverage gap (:2321/2312) | `=` | Same. |
| Cost of equity | `DE_COE` blend + `DE_SCOE` AR(1)+exp-GDP-gap (357–358/343–344) | `i_COE` blend + `s_COE` PURE AR(1) (:2315/2302) | `=` | AUSPAC equity spread is SIMPLER (acyclical). |
| WACC aggregator | `DE_BU_L_ITN` = w·CB + w·LRN + w·COE (375/597) | `wacc` (:2324) | `=` | Both financing-weighted blends. |
| Spread cyclical driver | exp. GDP gap `DE_G_YER_E10Y` (339–344) | NFC `lev_nfc_gap` (:2306) → spreads | `≠` | Leverage-accelerator channel vs expected-GDP-gap. |
| Bank-lending-rate gap (ops) | none | `BLR_hat` (:2768) | `A` | W7 ops/reporting overlay. |
| Macroprudential MAPI | none | `MAPI_hat` on `ph_gap` (:2771) | `A` | APRA macroprudential (report-only). |
| Macroprudential MAPU | none | `MAPU_hat` on `dln_ih` (:2774) | `A` | APRA (report-only). |
| Household DSR channel | `DE_HH_B_IRN` net-interest INCOME → disposable income (694–698) | `DSR_gap` debt-SERVICE ratio → consumption (:2745) | `A` | Cash-flow/liability side; AR(1) ratio gap (ECB nets interest into income). |
| Inflation anchor | none in country block | `pibar_au` partial-endogenous anchor (:1809) | `≠` | Defines `pi_au_gap` for the Taylor rule. |

### 3.13 Exchange rate, NFA, current account & country premium

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Nominal/effective FX level | EXOGENOUS `U2_EXR`/`DE_EENX` (no eq; 976/1017) | `e_level` RW accumulator of `s_gap` Δ + `eps_e_perm` (:2099); `de_level` PPP companion (:2105) | `≠` | AUSPAC endogenizes FX entirely; ECB leaves it exogenous. |
| Real FX gap via UIP | NONE | `s_gap` AR + PV-UIP + PPP + ToT + real-long legs (:2335); `pv_i_uip` (:2330) | `A` | AU small-open commodity economy; FX = primary transmission. Anchored to ECB-(RE)BASE WP2965 Eq10, NOT ECB-MC. |
| Country/sovereign risk premium | `DE_CP_10Y` on debt/deficit/GDP-variance → `DE_YRB_10Y` (297–298/359) | `tp` cyclical TERM premium (output gap + US-TP) (:2288) | `≠` | Debt-driven sovereign premium vs cyclical term premium (debt leg data-gated). |
| NFA-share revaluation | `DE_NFANRV_S` multi-driver (foreign price/YED/EENX/yield) (598–602) | single FX term `nfa_reval·(s_gap − s_gap(-1))` in `nfa_gdp` (:2357) | `≠` | Collapsed to FX-only valuation (report-only block, BK-safe). |
| Change in NFA (CA flow) | `DE_Y_DNFAN = (XTN−MTN)/YEN(-1) + NFANRV_S` (607–608) | `ca_gap = tb_gap − inc_out_gap` (:2363) | `=` | Stationary real-volume gaps + income outflow vs nominal levels + revaluation. |
| Nominal NFA stock | `DE_NFAN` near-unit-root accumulator, no stock-EC (609–610) | `nfa_gdp` w/ explicit stock-EC `−theta_nfa·(nfa_gdp(-1)−ss)` (:2357) | `≠` | AUSPAC adds stock-EC stabilizer (report-only block cut off from trade feedback). |
| NFA → household interest income | LIVE `DE_HH_B_IRN` via `DE_S_RW_NFAN(-1)` (694–698) | `kappa_nfa=0` (OFF); `wealth_gap` analog wired but disabled (:2765) | `E` | External SFC loop data-gated (nfa_gdp permanently shifts → breaks gap-reversion). |
| Trade balance identity | `DE_TBN = XTN − MTN` (level, 620) | `tb_gap` stationary pp-of-GDP gap from volume gaps + ToT (:2351) | `=` | Deviation form; no nominal levels (I(2) guard). |
| UIP differential / US rate | exogenous `U2_US_10Y`/`U2_USTP` spillover only (332–334) | `i_us` foreign Taylor rule (:2731); `ibar_us` (:2728); `ustp_gap` (:2734) | `A` | Endogenous AU-US differential drives UIP/FX (no ECB FX eq). |

### 3.14 Household income, wealth & property income

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Total wealth STOCK (real) | `DE_HH_TWN = FWN + HWN`, deflated `DE_HH_TWR` (960–961) | `wealth_gap` AR(1) housing-only (`kappa_nfa`=0) (:2765) | `≠` | No nominal stock identity; financial-wealth leg absent. |
| Housing-wealth stock | `DE_HWN` PIM revalued by house-price + IHN − CFKN (962–963) | `ph_gap` RW house-PRICE accumulator (:2629) | `≠` | Price-index gap, not a quantity×price stock. |
| Financial-wealth stock + revaluation | `DE_HH_FWN` yield-revalued + net lending (964–965) | none | `E` | Biggest behavioural divergence; severed (I(1) nominal incompatible). |
| Wealth → consumption | wealth in LR target `OCOR` (full wealth) (237) | SR term `alpha_c_w·wealth_gap` (housing-only) (:1638) | `=` | Same sign/channel; LR-anchor-vs-SR-term placement + housing-only restriction. |
| Nominal disposable income identity | `DE_HH_DIN/DINL/DINT/DINP` (273–278/741) | none; reduced-form `wt_H_real_gap`/`tr_H_real_gap` (:2752/2758) | `≠` | No nominal flow identities; stationary income gaps. |
| Labour disposable-income flow | `DE_HH_DINL = W0_CEN + MIN − contributions − tax` (273) | `wt_H_real_gap` reduced-form real income gap (:2752) | `≠` | No wage×employment product; gap form. |
| Transfer disposable-income flow | `DE_HH_DINT` inside the identity (274) | `tr_H_real_gap` separate countercyclical gap, own MPC (:2758) | `≠` | Differential transfer MPC (AU enrichment). |
| Property/dividend income (GOS) | `DE_HH_GOS` + dividend PAC `DE_HH_C_DDR` (692/726–733) | none | `E` | No imputed-rent/operating-surplus income flow (not SFC). |
| Net interest income flow | `DE_HH_B_IRN` (asset − liability, NFA share, rate spread) (694–698) | `DSR_gap` debt-service ratio (liability side) (:2745) | `≠` | Ratio gap (liability/cash-flow) vs net nominal flow. |
| NFC leverage / financial accelerator | spreads on exp. GDP gap (339–344) | `lev_nfc_gap` (:2306) → corporate spreads | `≠` | Explicit leverage gap (wp1044 §3.5.3). |
| Net foreign assets stock | exogenous `DE_S_RW_NFAN` (996) | endogenous `nfa_gdp` accumulator + stock-EC, report-only (:2357) | `≠` | AUSPAC builds it (W9); feeds nothing live. |
| Net income outflows | generic via `DE_HH_B_IRN`/`DE_HH_B_OPPN` (696/732) | `inc_out_gap` foreign-mining-dividend outflow (:2355) | `≠` | AU resource-rent leak (~70% mining equity foreign-owned). |
| GNI / disposable-income gap | `DE_G_HH_S_DIRP` property-income-share gap (739) | `gni_gap` macro GDI gap (GDP gap + ToT − outflows) (:2366) | `≠` | National-accounts GDI gap vs household-account share. |
| Current-account gap | none (NFA exogenous) | `ca_gap = tb_gap − inc_out_gap` (:2363) | `A` | Flow feeding the AUSPAC NFA accumulator. |
| Macroprudential satellites | none | `BLR_hat`/`MAPI_hat`/`MAPU_hat` (:2768/2771/2774) | `A` | RBA/APRA monitoring (report-only). |

### 3.15 Fiscal: government spending, investment, taxes & debt

| Concept | ECB-MC | AUSPAC (eq @ line) | Match | Difference / Why |
|---|---|---|---|---|
| Government real consumption | EXOGENOUS `DE_GO_COR` (no eq; 981) | `dln_g` AR(1) + level-EC to potential + countercyclical (:2523) | `≠` | AUSPAC adds a behavioural EC process (data-rejected → calibrated debt-stabiliser). |
| Government real investment | EXOGENOUS `DE_GO_ITR` (no eq; 984) | `dln_ig` AR(1) + level-EC (:2528) | `≠` | Behavioural process + drives public capital. |
| Govt-spending EC target | none | `g_hat = ln_QN` (:2519); `ln_QN_g_target` (:2521) | `A` | Potential-linked cointegration target (debt-rule scaffold). |
| Public capital PIM | none (single economy-wide capital) | `dln_k_g`/`ln_K_g` (:1909/1911) → public-services potential | `A` | AU public-services capacity channel. |
| Government VA routing | none | `theta_g_nmk·(dln_g−g_g)` own-production + market-input split (:1906/2541/2596) | `A` | 4-sector I-O VA bridge (tax-financed provision ≠ net income). |
| GDP / expenditure identity w/ govt | Divisia `Δlog(DE_YER)` incl. govt C & I (86–95) | report-only `ln_Q_E`/`ln_Q_div` w/ `w_gc`/`w_gi`; `sd_gap` (:2558/2568/2575) | `=` | Govt term aligned (same Divisia share form); live GDP is the inversion. |
| Indirect/GST tax | accounting identity `DE_TIN` + exogenous rate → HICP/deflator (97–99/382/929) | `tau_GST_gap` AR(1)+auto-stabiliser → `pi_c`/`piQ_hat` (:2737) | `≠` | Behavioural rate-gap shock vs identity+exogenous-rate shifter. |
| Direct/PAYG tax | nominal flows in disposable-income chain (273–275/741) | `tau_PAYG_gap` → consumption Δ, beliefs, income gaps (:2740) | `≠` | Rate-gap forcing direct-to-consumption vs via disposable-income identity. |
| Corporate (CIT) tax | accounting flow `DE_GO_BU_DTN`; no user-cost channel (96) | `tau_CIT_gap` → business user cost `uc_k` (:2748/2255) | `≠` | CIT operative through investment user cost. |
| Resource fiscal windfall | none | `rev_res_gap` commodity-tax/royalty (:2369); `gov_debt_res` (:2371) | `A` | AU resource-fiscal satellite (report-only). |
| Deficit/debt accounting | `DE_GO_B9N`/`DE_GO_MAL`, debt/GDP, deficit/GDP (300–302) | report-only `b_G`/`w_G`/`yf_G`/`i_G` (:2673/2685/2647/2635) | `=` | Same SFC sector-balance accounting (deviation form, report-only). |
| Fiscal-debt → spread feedback | LIVE `DE_DB2YEN_DM`/`DE_DF2YEN` → `DE_CP_10Y` (297–359) | report-only debt-stabilising TRANSFER rule `tau_G` w/ `kappa_debt`; `i_G` carries NO debt premium (:2667/2635) | `≠` | ECB live debt→spread; AUSPAC debt→transfer, report-only (AAA/low-debt, data-gated). |
| Other sector tax/transfer flows | institutional-sector accounting across Property-income/Nfa/Wealth | report-only `tau_F`/`tau_N`/`yf_H`/`b_ROW` (:2657/2660/2651/2694) | `=` | Compact 4-sector SFC closure (deviation form, report-only). |

---

## 4. Substantive specification divergences (every `different`, ordered by importance)

These are the genuine FORM differences, not parameter-value differences. Ordered roughly by economic weight.

1. **Monetary policy reaction function.** AUSPAC has an ACTIVE inertial RBA Taylor rule (`i_gap` :1761, with `ibar` anchor :1800 and `pibar_au` :1809); ECB-MC's policy rate `U2_STN` is EXOGENOUS (currency-union member). *Why:* AU is a stand-alone floating-rate inflation-targeter; ECB-MC takes the centrally-set EA rate. The single biggest structural delta.

2. **Exchange rate / UIP.** ECB-MC has NO FX or interest-parity equation — `U2_EXR`/`DE_EENX` are exogenous. AUSPAC endogenizes the entire AUD: `s_gap` real-FX-gap via PV-UIP + PPP + ToT + real-long legs (:2335), `e_level` nominal accumulator (:2099), `i_us` foreign Taylor rule (:2731). *Why:* AU is a small-open commodity economy where FX is the primary monetary AND commodity transmission channel; spec is anchored to ECB-(RE)BASE WP2965 Eq10, not ECB-MC App E.

3. **Inventory equation form.** ECB-MC models the inventory STOCK (`DE_SIVR`) as a level-EC to a trend stock/GDP ratio with a GDP-growth accelerator, deriving the flow as the stock difference and closing nominal GDP with `DE_IVN` as the residual. AUSPAC has NO stock variable at all — a flow-AR(1) gap (`iv_gap` :2551, accelerator on the output GAP) added additively into real GDP (:2009). *Why:* deviation/gap form + single-equation reduction ("ECB-MC transfer B1"); inverted-GDP, no nominal-P·Q closure.

4. **Fiscal emphasis inverted.** ECB-MC keeps government consumption (`DE_GO_COR`) and investment (`DE_GO_ITR`) EXOGENOUS but keeps the LIVE debt→sovereign-spread channel. AUSPAC ADDS behavioural G/IG processes (`dln_g` :2523, `dln_ig` :2528) + behavioural tax-RATE gaps (GST/PAYG/CIT, feeding prices/consumption/user-cost LIVE) but RELEGATES the debt rule to a report-only debt-stabilising *transfer* (`kappa_debt`, `i_G` carries no debt premium). *Why:* AU behavioural govt-EC was data-rejected → calibrated stabilisers; the fiscal-debt→premium channel is data-gated (AAA/low-debt).

5. **Sovereign/country risk premium.** ECB-MC's long rate carries an endogenous sovereign premium on debt/GDP, deficit/GDP, GDP variance (`DE_CP_10Y` → `DE_YRB_10Y`). AUSPAC's long-rate add-on is a cyclical TERM premium (`tp` :2288, output gap + US-TP) with no debt-driven sovereign spread. *Why:* AAA single sovereign with own central bank; intra-union spread has no AU analogue; debt→spread data-gated.

6. **House-price cointegration target.** ECB-MC error-corrects the real house price to a structural LEVEL target (`DE_OS_RPPD` = income/housing-stock + real user cost). AUSPAC has NO level target — `ph_gap` reverts to a smoothed trend, with fundamentals (demand-pressure `hd_gap`, real-rate gap) as growth-rate forcings (`dln_ph` :2624); no household-income term, no composite housing user-cost level. *Why:* the income/stock cointegration was unidentified on AU data; AU population-driven demand pressure substitutes.

7. **Consumption LR target.** ECB-MC's `DE_HH_OCOR` is a structural cointegrating relation (net real wealth + 3 weighted permanent incomes + trend). AUSPAC's `c_hat` (:1716) was a reduced-form AR(1) on a cyclical income base + state gaps — NO wealth, NO 3-way permanent-income decomposition; wealth entered the SR equation instead. *Why:* gap architecture + no ABS-backed wealth/3-income observables; wealth-as-level would break gap-reversion. ★ **LARGELY CLOSED 2026-06-19 (Layer C, bounded variant).** `c_hat` now carries the OCOR FORM: a wealth anchor `a_c_w*wealth_gap` (=0.05; SR `alpha_c_w` retired → wealth in the target only, ECB-style) + labour/transfer permanent-income deviation legs `beta_cl/ct*(income_gap_i − wealth_gap)` (=0.05/0.02). Wealth now has a genuine cointegrating LR MPC for the first time (house-price boom → ln_C +0.18%@Q8 vs the old SR +0.077%). RESIDUAL divergence (the bounded variant): the loadings are SMALL/AU-calibrated not ECB-magnitude (the ECB labour-dominant ~0.8 is reversion-infeasible + 3-25× the AU level-OLS — refuted by sweep); `wealth_gap` is a bounded reverting composite not the ECB I(1) TWR stock; property leg DROPPED (wrong-signed on AU); and the legs are realized-only (a documented belief seam — `pac_expectation_pac_c` is wealth-blind, no `build_pv_var` regen). Both gates PASS (REGIME=0 −0.2535%@Q8 reverts; REGIME=2 −0.2899%). See `WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md` §1.

8. **Financial-wealth → consumption leg severed.** ECB-MC routes FULL net wealth (financial `DE_HH_FWN` yield-revalued + housing `DE_HWN`) into consumption. AUSPAC carries ONLY the housing leg (`wealth_gap` :2765, `kappa_nfa`=0 OFF). *Why:* the external/NFA SFC loop permanently shifts under shocks (LR-unsafe), data-gated; housing-only is the documented RBA-anchored partial replication. ★ **PARTLY CLOSED:** Layer B (2026-06-19) added a reverting financial-wealth gap `fw_gap` (`kappa_fw`=0.50) to the composite (= ECB TWR=FWN+HWN, domestic side); the external/NFA leg (`kappa_nfa`=0) stays gated (needs the D2 `nfa_gdp→s_gap` competitiveness stabiliser — see scoping doc §2.3).

9. **Energy import deflator.** ECB-MC's `DE_MED` is a static exogenous `0.8·oil + 0.2·commodity` identity (no dynamics). AUSPAC's `pi_m_e` (:2470) is a full FR-BDF sticky two-step ECM onto oil-in-AUD. *Why:* AUSPAC adopts the FR-BDF Eq90-91 sticky-ECM design; ECB treats energy import price as a world-price assumption.

10. **Household income/wealth nominal-accounting absent.** ECB-MC builds a full nominal disposable-income identity (`DE_HH_DIN/DINL/DINT/DINP`), a total wealth stock identity, property/dividend income (`DE_HH_GOS`/`DE_HH_C_DDR`), net interest income (`DE_HH_B_IRN`), and a nominal wage bill (`DE_WAN`). AUSPAC has none of these — stationary income GAPS, a DSR ratio gap (liability/cash-flow side), and `pi_w`/`dln_ulc` only. *Why:* deviation/gap form has no nominal flow levels; the SFC income loop is data-gated.

11. **House-price / residential user costs.** ECB-MC builds composite real user costs for both house prices (`DE_HH_U_IHR`, incl. housing tax + expected capital gain) and residential investment (`DE_HH_U_IHR2`, long-rate based). AUSPAC has neither composite — a generic real-rate gap + a relocated capital-gains momentum term (`c_eg`). *Why:* deviation form; cap-gain relocated to investment; no AU housing-tax series.

12. **Investment accelerator type.** ECB-MC's business-investment accelerator is real GDP GROWTH; AUSPAC's is the output GAP (`yhat_nm·b3_ib` :1706). Likewise residential. *Why:* gap form; trend output enters the LR target.

13. **Spread cyclical driver.** ECB-MC corporate spreads load the EXPECTED GDP gap (`DE_G_YER_E10Y`); AUSPAC routes cyclicality through an explicit NFC LEVERAGE gap (`lev_nfc_gap` :2306). *Why:* AUSPAC adopts the wp1044 §3.5.3 financial accelerator.

14. **GDP deflator construction.** ECB-MC's `DE_YED` is the residual of bottom-up nominal/real GDP (implicit Divisia). AUSPAC BUILDS `piQ` supply-side from a fixed-weight sector-VA-price composite + a second-order Divisia reweighting. *Why:* price-side inversion mirroring the GDP-volume inversion.

15. **GDP-deflator Phillips placement.** ECB-MC puts the output-gap Phillips slope ON the GDP deflator (`DE_A_YED`). AUSPAC makes `piQ` a pure aggregation identity and routes the (flat, AU-estimated) activity slope through the wage Phillips + the belief companion `b_pi_au_gap`. *Why:* AU flat-Phillips finding (only persistence identified on headline CPI).

16. **CPI sub-index dynamics.** ECB-MC energy/food/core are PAC error-corrections to price-LEVEL targets. AUSPAC's `pi_au_energy`/`pi_au_food`/`pi_au_core` are static report-only mixes (core = `pi_c + eps_pi`); the EC lives one layer down in `pi_c`. *Why:* report-only HICP decomposition; structural EC carried by the consumption deflator.

17. **Tradeable / participation / hours.** Participation (`lfp_gap` :2201) and hours (`h_gap` :2206) are cyclical report-only gaps with feedback into the live unemployment gap GATED; ECB-MC's participation feeds the live labour-force/unemployment-rate identity and hours error-correct to a trend-hours target. *Why:* BK/gating choice; AUSPAC derives heads from potential/productivity.

18. **NFA stock-EC + revaluation.** AUSPAC adds an explicit stock-EC (`theta_nfa`) and collapses ECB's multi-driver revaluation to a single FX term. *Why:* the report-only block is cut off from ECB's trade-competitiveness stabiliser, so it needs the EC to stay BK-safe.

19. **Several nominal-identity report-only flips** (consumption `share_c_nom`, business `share_ib_nom`, residential `share_ih_nom`, trade `share_x/m_nom`, nominal GDP `share_VA_sum_nom`): live endogenous P·Q on the ECB side → first-order report-only overlay on the AUSPAC side. See §5.

---

## 5. NOMINAL-IDENTITY STYLE callout (the user's motivating example)

This is the recurring "different" thread across the consumption, business-investment, residential, trade, VA-deflator, and GDP-aggregation domains, and it deserves to be read as ONE finding.

**ECB-MC.** Nominal magnitudes are built from `P·Q` component identities that are LIVE and load-bearing:
- `DE_HH_CON = DE_HH_COR · DE_HH_COD` (nominal consumption, eq 82)
- `DE_BU_ITN = DE_BU_ITR · DE_BU_ITD`, `DE_HH_IHN = DE_HH_IHD · DE_HH_IHR` (nominal investment, eq 83/782)
- `DE_XTN = DE_XTR · DE_XTD`, `DE_MTN = DE_MTD · DE_MTR` (nominal trade, eq 856–857)
- `log(DE_YEN) = log(DE_YED) + log(DE_YER)` (nominal GDP, eq 84–85)

From these, nominal GDP is the sum of `P_i·Q_i`, the GDP deflator `DE_YED` is the RESIDUAL `nominal/real` (an implicit current-weighted Divisia price index), and **nominal shares = nominal_i / nominal_GDP are ENDOGENOUS** — they move whenever relative prices or volumes move, and they ARE the current weights driving the Divisia GDP and deflator. Inventories close the identity as the nominal residual (`DE_IVN`, eq 110). The whole system is stock-flow consistent.

**AUSPAC.** Historically, AUSPAC aggregated with FIXED REAL weights. The migration to FR-BDF/ECB-MC nominal `P·Q` is IN PROGRESS (`project_nominal_pq_migration`; commits `e83f861`/`9cb2cbf`/`58c0205` = P0/P0b/P2) and currently sits at the FIRST step:
- **Reporting overlay.** `share_c_nom` (:2042), `share_ib_nom` (:2044), `share_ih_nom` (:2046), `share_x_nom` (:2034), `share_m_nom` (:2036), the VA-side `share_Q*_nom` (:2022–2030), and the closure checks `share_VA_sum_nom` (:2032) / `share_E_sum_nom` (:2052) re-express each ECB-MC `P·Q` identity in log-DEVIATION form (real-quantity share-deviation + relative-deflator share-deviation about a FIXED steady-state weight). These leaves **feed NOTHING live** — all live IRFs are bit-identical (comment :2017). They report the FIRST-ORDER share MOVEMENT but are not the aggregator.
- **Divisia deflator.** The `piQ` GDP deflator (:1821–1825) carries the current-nominal-share-weighted reweighting term `(1/100)·Σ share_Q*_nom(-1)·sector-VA-inflation` — the aggregation-side analogue of ECB-MC's current-weighting. But this term is a **deviation × deviation product, identically ZERO at order=1** and live only at order ≥ 2. So at the production (first-order) solution, AUSPAC still aggregates with FIXED real VA weights `w_qn_*`/`w_pq_*`.

**Bottom line on nominal style.** ECB-MC's nominal `P·Q` is the LIVE primitive backbone (endogenous shares, residual GDP deflator, nominal-residual inventory closure, full SFC income/wealth accounting). AUSPAC's is a bit-identical, first-order, report-only OVERLAY plus a second-order Divisia deflator that is zero at order 1. The endogenous-nominal-share-as-primitive flip — the move that would make AUSPAC's aggregation genuinely current-weighted and let nominal shares re-weight the deflator/GDP — is the still-pending P2/P3 phase of the migration. Consequently several rows that look like clean deviation re-expressions are downgraded to **different**: a fixed-weight report-only share is NOT the same spec as ECB-MC's live endogenous-share identity (the consumption-deflator `share_c_nom` row was explicitly downgraded `equivalent → different` for exactly this reason).

This also explains the inventory and income-side gaps: AUSPAC's lack of nominal `P·Q` for inventories (no inventory share leg in the overlay) is WHY `iv_gap` enters real GDP additively rather than as a nominal residual closure; and AUSPAC's absence of the nominal disposable-income/wealth-stock identities is the same nominal-accounting gap on the household side.

---

## 6. Completeness

### Unmapped AUSPAC equations
Of 308 named equations, ~235 are explicitly rowed. The "unmapped" set decomposes into **exactly one substantive miss** plus trivial plumbing:

**Substantive (now folded into §3.1 as a row):**
- `yhat_nm_resid` (:2605) — THE live F2 market-demand residual gap entering `ln_Q` (:2009) and hence the headline `yhat_au`. The direct AUSPAC analogue of ECB-MC's `res_DE_YER`/`res_DE_G_YER`; substantive add = the `−theta_dem·yhat_nm_resid(-1)` demand→potential cointegration EC in `dln_Q_nm_dem` (:2596). **Added to the GDP-aggregation table.**

**Minor (auspac-only/exogenous, low impact, not separately rowed):**
- `dln_pcom` (:2508) + `cn_gap` (:2511) — the commodity-price law of motion (China-IP/US-demand drivers), the exogenous forcing of the whole mining/ToT/FX block. Auspac-only (ECB has no commodity-price state). *(verified live)*
- US foreign macro block: `yhat_us`, `pi_us_gap`, `pibar_us`, `pi_us` — referenced as RHS drivers across ~6 blocks; `pi_us_gap` is a behavioural US Phillips. Mostly auspac-only/exogenous-foreign.

**Trivial (correctly excluded):**
- PAC expectation companions `pac_expectation_*` (the AUSPAC mirror of the ECB `..._PAC_PE` literals the brief said to ignore).
- The 8-member `b_*` belief-VAR block + 7 `pv_*_aux` belief companions (expectation machinery; `b_pi_au_gap`/`b_u_gap` ARE discussed where they carry a structural slope).
- Lag-restatement (`dln_*_1`, `dln_n_1/2/3`), de-drift accumulators (`ln_QN_cyc`, `ib_gap`, `n_gap`, `yhat_div`), level accumulators (`ln_N`/`ln_N_star`/`ln_P_star`/`ln_QN_nm`/`ln_Q_m`/`ln_m_*level`/`p_oil_usd_level`/`pcm_f_level`), reporting restatements (`dln_G_rep`, `dln_prod_nf`, `ln_Q_nonfarm`, `ln_N_nonfarm`, `dln_Q_ag`, `dln_uc_k`, `def_pi_w_gap`), the `def_p_IH` level/target pair (sibling of the rowed `def_p_C`/`def_p_IB`), and the report-only SFC financing F/H/N siblings (`b_F/H/N`, `w_F/H/N`, `i_F/H/N`, `yf_F/N`) covered by the equivalent-class rowing. `qn_m_abs` is inert (`kappa_mqc`=0, RETIRED).

### Uncovered ECB-MC equations
All 18 App E blocks are TOUCHED. The within-block gaps are correctly captured by `ecbmc-only` rows rather than full enumeration:
- **Income-side / nominal-accounting** (`DE_GOSMIN`, `DE_CEN`/`DE_W0_CEN`, `DE_WAN = C_WAN·LEN`): ECB's income approach to GDP, entirely absent in AUSPAC.
- **Household full nominal disposable-income + wealth chain** (`DE_HH_DIN/DINL/DINT/DINP`, `DE_HH_GOS`/`DE_HH_C_DDR`, `DE_HH_FWN`, `DE_HH_B_OPPN`): the biggest ECB live block with no AUSPAC counterpart.
- **Sovereign country-premium debt loadings** (`DE_CP_10Y` debt/deficit/variance → `DE_YRB_10Y`).
- **Intra/extra euro-area destination splits** (exports `DE_XX*`, imports `DE_MX*`/`DE_MN*`, `DE_WDREX/IN`).
- **Inventory STOCK system** (`DE_SIVR`, `DE_T_Y_SIVR`, `DE_Y_SIVR`, `DE_IVR`, `DE_HH_IVN`).
- **NFA revaluation + interest-income loop** (`DE_NFANRV_S`, `DE_NFAN`, `DE_HH_B_IRN`).
- **Self-employment + WAP labour scaffolding** (`DE_LSN`/`DE_OLSN`, `DE_WAP`/`DE_TAU`/`DE_LFN`/`DE_LEN`, trend-hours `DE_T_C_LNH`).

No domain is thin or shallow; every per-domain cross-check was adversarially re-verified (line numbers, verbatim RHS, App-F decodes, parameter values) and several caught and corrected real first-pass errors (Hours-per-worker `auspac-only → different`; WACC `auspac-only → equivalent`; govt-deflator `equivalent → auspac-only`; `pac_c → ln_c_level`; ECB-spread `acyclical → cyclical`; consumption nominal identity `equivalent → different`).

---

## 7. Bottom line

**AUSPAC is, in STYLE, a faithful member of the FR-BDF / ECB-MC / ECB-BASE family.** The overwhelming majority of behavioural equations are PAC / error-correction specifications toward cointegrating cost/demand targets, re-expressed in AUSPAC's stationary deviation/gap form (SS=0) — `equivalent`, not `different`. The deflator family (consumption, business-inv, residential-inv, exports, imports, non-mining VA price) is the clearest example: every one is the ECB-MC two-step EG/PAC ECM toward a domestic-VA-plus-import cointegrating LEVEL target, re-expressed in deviations. The output gap is an ECB-aligned residual identity post-F2-flip. Potential output retains the exact ECB Cobb-Douglas growth-accounting inside the non-mining-market sector. NO equation is byte-for-byte ECB-MC (deviation form prevents `exact`), but the economic content aligns across the board.

**The GENUINE (substantive) divergences are concentrated and well-documented**, and almost every one is forced by one of three things: (a) AU's small-open floating commodity-economy structure, (b) AUSPAC's stationary-gap / BK-stability architecture, or (c) the in-progress nominal-P·Q migration. The prioritized list, with the why:

1. **Active RBA Taylor rule vs ECB exogenous policy rate** — single-country floating vs currency-union.
2. **Endogenous AUD / UIP vs ECB exogenous FX** — small-open commodity economy; FX is the primary transmission channel.
3. **Flow-AR(1) inventory gap vs ECB stock-EC + nominal-residual closure** — deviation form, no nominal-P·Q, single-eq reduction.
4. **Inverted fiscal emphasis** — behavioural G/IG/tax-rate processes (data-rejected → calibrated) but debt→spread channel gated off (AAA/low-debt, data-gated).
5. **No sovereign-debt risk premium** — AAA single sovereign; debt→premium data-gated.
6. **House-price reverts to trend, no income/stock cointegration** — AU income/stock cointegration unidentified; population-driven demand-pressure substitutes.
7. **Reduced-form consumption LR target (no wealth/3-way perm-income); wealth in SR not LR** — gap architecture, no ABS wealth observables, BK-stability.
8. **Financial-wealth → consumption leg severed (`kappa_nfa`=0)** — external SFC loop permanently shifts under shocks, data-gated.
9. **Energy import deflator full sticky ECM vs ECB static identity** — FR-BDF Eq90-91 design choice.
10. **No nominal income/wealth-stock SFC identities; DSR (liability) vs net-interest-income** — deviation form has no nominal flow levels; SFC income loop data-gated.
11. **Nominal P·Q is a first-order report-only overlay (+ second-order Divisia deflator), not the live endogenous-share primitive** — the migration's go-live (P2/P3) is still pending; this is the user's motivating example and the common root of the inventory, income-side, and several share-identity divergences.

In short: AUSPAC's stylistic alignment with ECB-MC is **strong**, the equivalent-class matches dominate, and the substantive divergences are a coherent, deliberate, and documented adaptation of the ECB-MC template to a small-open commodity economy solved in stationary-gap form — with the nominal-P·Q endogenous-share flip the single most consequential remaining gap between the two.
