## Appendix A: Complete variable list

The production model carries **405 endogenous variables** — **358 explicitly declared in
`au_pac.mod` plus 47 Dynare-generated auxiliaries** (13 `AUX_DIFF*` and 34 `AUX_ENDO_LAG*`
slots minted for the model's leads and lags ≥ 2). This is the live re-pin
(`M_.endo_nbr = 405`, `M_.orig_endo_nbr = 358`); the old single-sector and intermediate drafts
(180, 220, 259, 373, 389) are superseded by the five-way industry split, the labour-supply
rebuild, the labour-market vacancy / Beveridge buffer-stock block, the housing
credit/turnover/wealth block, the commodity trend–cycle decomposition, the demand-determined
non-market sector, the agriculture quasi-industry, the nominal $P\cdot Q$ overlay, and the
permanent-FX RER trend.

AU-PAC is a **pure gap / deviation system**: $\max|\text{steady state}| = 0$. Every variable is
either (i) a stationary deviation with a zero steady state, (ii) a nominal anchor pinned to its
calibrated steady-state target ($i_{ss}=1.0491$, $\bar\pi_{au}=0.625$, $\bar\pi_{us}=0.5$,
$tp_{ss}=0.30$), (iii) a growth-rate variable sitting at its balanced-growth drift
($\Delta\ln Q^N = g_y = 0.75$, $\Delta\ln n = g_{pop}=0.35$, etc.), or (iv) a trending I(1)
level declared via Dynare `log_trend_var`/`log_deflator` and detrended internally, so its
*detrended* companion enters the decision rule at $0$. The tables below report the steady-state
*target* for the anchors/drift variables and "$0$" for every gap.

The catalogue is grouped **thematically by block** (declaration order is not preserved). Within
each table: variable name, a one-line description, and the steady-state value. Units follow the
two-class doctrine of the methodology chapter — *fraction* class (real quantities, gaps, growth
rates, log-levels, shares; displayed ×100), *percent* class (inflation $\pi_*$ and interest
rates $i_*$; already in percent/quarter). Report-only / diagnostic objects (which route nothing
into the live transmission) are flagged as such.

### A.1 Supply: aggregate potential, the five-way GVA partition, and the gap-as-residual (24)

The supply core partitions gross value added **five ways** — mining, non-mining market
(ex-agriculture), non-market (public), dwellings, agriculture — with the non-mining-market
branch a genuine nonlinear CES aggregator ($\sigma_{nm}=0.5366$). The aggregate gap is the **F2
gap-as-residual** flip $\hat y^{au}=\ln Q-\ln Q^N$, so the realised gap is a
production/demand hybrid residual, not a free accumulator.

| Variable | Description | SS |
|---|---|---|
| `ln_Q` | Aggregate real GDP (gross VA) log-level | 0 |
| `ln_QN` | Aggregate potential-output log-level | 0 |
| `ln_QN_recon` | Five-way reconciliation identity ($\equiv\ln Q^N$ to $\sim10^{-13}$) | 0 |
| `yhat_au` | Aggregate output gap, $\ln Q-\ln Q^N$ (F2 residual) | 0 |
| `ln_QN_m` / `ln_QN_nm` / `ln_QN_nmk` / `ln_QN_dw` / `ln_QN_ag` | Sector potential log-levels: mining / non-mining-market / non-market / dwellings / agriculture | 0 |
| `dln_y_star` | Aggregate potential-output growth | $g_y$ |
| `dln_y_star_m` / `dln_y_star_nm` / `dln_y_star_nmk` / `dln_y_star_dw` / `dln_y_star_ag` | Sector potential-growth laws | $g_y$/0 |
| `dln_y_star_dw_rep` | Report-only dwellings potential growth | 0 |
| `dln_k` / `dln_k_nm` | Aggregate / non-mining capital-services growth | 0 |
| `dln_lambdaN` / `ln_lambdaN` / `ln_lambdaN_LR` | Labour-augmenting (Harrod-neutral) TFP growth, smoothed level, RW level | 0 |
| `dln_prod` | Labour-productivity growth ($=\Delta\ln\lambda_N$) | 0 |
| `dln_ulc` | Unit-labour-cost growth | $\bar\pi_{au}$ |
| `dln_uc_k` / `uc_k` / `uc_k_gap` | User cost of capital: growth, level, gap | 0 / $wacc+\delta_k$ / 0 |
| `ln_pot_trend` / `nmk_trend` | Shared potential-intercept trend; non-market potential-trend residual | 0 |

The non-mining CES inputs (`ln_K_nm`, `ln_N_eff`, `ln_Leff_cyc`) and the de-drifted potential
cyclical companions are listed under §A.21 (trending I(1) `dd`-levels and de-drifted cyclical
companions).

### A.2 Labour: employment, NAIRU, participation, hours, and effective supply (29)

The labour block is rebuilt around a **four-margin effective labour supply**: population ×
participation × average hours × $(1-u^*)$. Trend employment is now a labour-*supply* object (not
output-inverted), and the NAIRU enters effective supply through the employment-rate change
$\Delta emprate=-\Delta u^*_{gap}/(100-u^*_{ss})$ rather than the retired additive shifter.

| Variable | Description | SS |
|---|---|---|
| `ln_N` / `ln_N_star` | Employment log-level; trend (potential) employment | 0 |
| `dln_n` / `dln_n_star_bar` | Employment growth; trend-employment growth | $g_{pop}$ / 0 |
| `dln_n_1` / `dln_n_2` / `dln_n_3` | Employment-growth lag auxiliaries (PAC) | 0 |
| `n_hat` | Employment ECM target (keyed on `yhat_nm`) | 0 |
| `ln_n_level` / `ln_n_level_nm` | Cyclical employment PAC accumulator (composite / non-mining clone) | 0 |
| `u_gap` | Cyclical unemployment gap | 0 |
| `u_star_gap` | Trend-NAIRU deviation (stationary, exogenous) | 0 |
| `dln_emprate` | Employment-rate change from the NAIRU, $(1-u^*)$ margin | 0 |
| `lfp_gap` / `lfp_star_gap` | Cyclical / trend participation-rate gap (extensive margin) | 0 |
| `dln_lfp_star` | Trend-participation growth | 0 |
| `h_gap` / `h_star_gap` | Cyclical / trend hours-per-worker gap (intensive margin) | 0 |
| `dln_h_star` | Trend average-hours growth | 0 |
| `ln_N_eff` | Effective labour input level (CES) | 0 |
| `ln_Leff_cyc` | Cyclical effective-labour anchor (investment-target input) | 0 |
| `nairu_rep` / `u_meas_rep` | Report-only NAIRU level and measured-unemployment reconstruction | $u^*_{ss}$ / — |
| `pi_w` / `pi_w_gap` | Wage inflation; wage-inflation gap ($\pi^w-\bar\pi_{au}$) | $\bar\pi_{au}$ / 0 |
| `pi_w_m` / `pi_w_nmk` | Mining / public-sector wage-inflation satellites (the latter drives `pi_g`) | $\bar\pi_{au}$ |
| `rw_gap` | Real-wage-growth gap | 0 |
| `dln_pop_bar` | Demographic-trend growth gap | 0 |

The aggregate wage Phillips curve applies the AENA-per-employee slope $\kappa_w=351.7$
(fraction-class rescale on the present-value scale; effective $\approx$0.644 %/q per 1pp u-gap, with
$\gamma_w=0$ carrying the nominal slack response) to the present-value $pv_{u\,gap}$ of §A.14;
the retired $+\kappa_w\!\cdot\!u^*$ NAIRU leg is gone (the NAIRU now enters via effective labour
supply). A gated tightness term $+\kappa_\theta\,\theta^{gap}$ (default $\kappa_\theta=0$) links
in the Beveridge block of §A.2b.

### A.2b Labour-market vacancy / Beveridge buffer-stock block (7)

Before this block, unemployment was a pure linear accounting identity
($u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$) with no floor. A gated `@#if BEVERIDGE` block
now adds vacancies, tightness, a matching function and a convex measured-unemployment level. Two
variants are compiled — `1` = DMP search-and-matching (free-floating vacancies); **`2` = the
PEER-A buffer-stock (the default)** — with the buffer variant declaring the extra `vstar_gap`,
`q_gap` pair. Each variant is **recursive at its activation knobs' default zero**
($\kappa_\theta=b_{fill,n}=0$): the objects below are diagnostic and feed nothing back into the
live transmission, so the core is bit-identical to the pre-block model in every regime. Turning a
knob on activates the buffer (e.g. a small positive $b_{fill,n}$ holds excess labour demand as
vacancies and damps the unemployment response). The slope $b_{ev,slope}=0.188$ and buffer scale
$\kappa_{buf}=4.13$ are estimated against ABS 6354 job vacancies (`results_beveridge.txt`); the
matching elasticity $\xi_{match}=0.50$ and $b_{fill,n}$ are calibrated (the reduced-form
filling coefficient is procyclicality, not the structural friction, and is not identified without
matching-flow data).

| Variable | Description | SS |
|---|---|---|
| `v_gap` | Vacancies gap (firms' unmet labour demand); buffer form $vstar^{gap}+\kappa_{buf}(\hat n-\widehat{\ln n})+\varepsilon_v$ | 0 |
| `theta_gap` | Labour-market tightness gap, $\ln(V/U)=$ `v_gap` $-$ `u_hat_bev` | 0 |
| `f_gap` | Job-finding-rate gap from the matching function, $(1-\xi_{match})\,\theta^{gap}$ | 0 |
| `u_hat_bev` | Log-deviation of the unemployed count, $u^{gap}/(u^*_{ss}/100)$ | 0 |
| `u_meas_bev` | Report-only convex measured-unemployment **level** (pp), $nairu_{rep}\,e^{100\,u^{gap}/nairu_{rep}}$, floored at 0 | $u^*_{ss}$ |
| `vstar_gap` | (variant 2) Equilibrium vacancy-rate gap consistent with $u=u^*$, $=-b_{ev,slope}\,u^{*gap}$ | 0 |
| `q_gap` | (variant 2) Vacancy-filling-rate gap, $=-\xi_{match}\,\theta^{gap}$ (falls with tightness) | 0 |

The block also introduces one shock, `eps_v` (vacancy-posting innovation, std $0.089$;
Appendix B). The state-dependent unemployment floor that this structure motivates is enforced in
the optimal-control forecast (`forecast_optcontrol.m`), not inside the order-1 decision rule.

### A.3 Consumption and the household wealth/income arc (20)

Consumption error-corrects toward an I(1) cointegrating **OCOR** target carrying wealth and
permanent-income; a stock–flow-consistent income → saving → wealth → consumption loop closes
the accounting in gap space.

| Variable | Description | SS |
|---|---|---|
| `ln_C` / `ln_C_star` | Consumption log-level; target log-level | 0 |
| `dln_c` / `dln_c_star_bar` | Consumption growth; trend | $g_c$ / 0 |
| `c_hat` | Consumption I(1) target (OCOR: $a_{c,yh}=0.419$ perm income + wealth) | 0 |
| `ln_c_level` | Consumption PAC log-level accumulator | 0 |
| `cn_gap` | China industrial-production HP-gap (world-demand leaf for `dln_pcom`) | 0 |
| `wt_H_real_gap` | Household real **labour-income** gap | 0 |
| `tr_H_real_gap` | Household real **transfer-income** gap | 0 |
| `prop_H_real_gap` | Household real **property-income** gap (dividends + rent + net interest; carries the live, small ToT income leg $\alpha_{prop,com}\,pcom^{level}$) | 0 |
| `fwstock_gap` | Household **financial-wealth stock** gap (revalued lag + saving inflow) | 0 |
| `wealth_gap` | **Wealth composite** (housing + financial; **net** of mortgage debt, $-\kappa_{debt}\,d2y$, $\kappa_{debt}=0.3$) | 0 |
| `s_H_gap` | Household **saving-rate** gap (income $-$ consumption) | 0 |
| `yh_ratio_hat` | Income-ratio auxiliary target | 0 |
| `pv_yh` | Permanent-income present value (feeds `c_hat`) | 0 |
| `DSR_gap` | Debt-service-ratio gap (mortgage cash-flow channel) | 0 |
| `dep_inc_gap` | Asset-side deposit-income gap (partly nets the DSR drag) | 0 |
| `i_dep` | Household deposit rate | $i_{ss}+(1-\omega_{dep})tp_{ss}+s_{dep}$ |
| `dep2y` | (deposit-stock ratio inputs; see deposit law) | — |

### A.4 Housing: dwellings quasi-industry, prices, investment, credit, turnover, stamp duty (28)

Dwellings is a production-of-rent quasi-industry ($\kappa_{qh}=0.95$). The block adds an
endogenous credit/transaction layer — leverage, turnover, ownership-transfer costs and stamp
duty — capitalised into the house price and (via net-equity wealth) into consumption.

| Variable | Description | SS |
|---|---|---|
| `ln_Q_dw` / `dln_y_star_dw` (above) | Dwellings gross-VA log-level | 0 |
| `pi_Q_dw` / `p_Qdw_level` | Dwellings VA-deflator inflation; price log-level | $\bar\pi_{au}$ / 0 |
| `yhat_dw_gap` | Dwellings output gap ($\equiv$ `yhat_nm`) | 0 |
| `dln_k_dw` / `ln_K_dw` | Dwellings capital-services growth; capital log-level | 0 |
| `hd_gap` | Dwellings-per-capita demand-pressure gap ($\approx$ inverse vacancy) | 0 |
| `ph_gap` / `dln_ph` | House-price gap; house-price growth | 0 |
| `ph_eq` | House-price equilibrium (capitalises $-\theta_{stamp}\tau_{stamp}$, slow real user cost) | 0 |
| `ln_IH` / `ln_IH_star` | Housing-investment log-level; target | 0 |
| `dln_ih` / `dln_ih_star_bar` / `dln_ih_1` | Housing-investment growth; trend; lag auxiliary | $g_{ih}$/0/0 |
| `ih_hat` | Housing-investment ECM target | 0 |
| `ln_ih_level` | Housing-investment PAC accumulator | 0 |
| `pi_ih` / `p_IH_level` / `p_IH_star_level` | Housing-investment deflator inflation; price level; target | $\bar\pi_{au}$/0/0 |
| `d2y_gap` | Endogenous mortgage-debt-to-income (leverage) gap | 0 |
| `to_gap` | Housing-turnover (transactions) gap | 0 |
| `uc_h_gap` | Composite real housing user-cost gap | 0 |
| `uc_trend` | Slow-reverting trend real housing user cost | 0 |
| `tau_stamp_gap` | Stamp-duty rate gap (policy lever) | 0 |
| `tau_prop_gap` | Property/land-tax rate gap | 0 |
| `i_lh` | Household bank lending (mortgage) rate | $i_{ss}+tp_{ss}+\textit{spread}_{lh}$ |
| `pv_r_lh_gap` | PV of the real-lending-rate gap (forward jumper in HYBRID/MCE) | 0 |
| `s_H_gap` | (saving-rate gap; listed in §A.3) | 0 |

### A.5 Business investment, capital, and the Tobin-Q accelerator (18)

Business investment is a composite of a non-mining wp1044 PAC clone (the one block whose strict
PAC restriction AU data reject — Appendix G) and a mining ECM leg. The desired-capital anchor is
the *exogenous* effective-labour level (so TFP → GDP is exactly 1:1, $k^*\to0$), with a small
Tobin-Q accelerator $\lambda_{kacc}=0.05$.

| Variable | Description | SS |
|---|---|---|
| `ln_IB` / `ln_IB_star` | Aggregate business-investment log-level; target | 0 |
| `dln_ib` / `dln_ib_star_bar` / `dln_ib_1` | Business-investment growth; trend; lag auxiliary | $g_{ib}$/0/0 |
| `ib_hat` | Business-investment ECM target (anchored to exogenous `ln_Leff_cyc`) | 0 |
| `ln_ib_level` / `ln_ib_level_nm` | Business-investment PAC accumulator (composite / non-mining clone) | 0 |
| `pi_ib` / `p_IB_level` / `p_IB_star_level` | Business-investment deflator inflation; price level; target | $\bar\pi_{au}$/0/0 |
| `ln_K` / `dln_k` (above) | Aggregate capital log-level | 0 |
| `ln_K_nm` | Non-mining capital log-level (CES input) | 0 |
| `rKB_hat` | Capital-return auxiliary target | 0 |
| `wacc` | Weighted average cost of capital (cash/long blended anchors) | $\textstyle\sum w_j i_j$ |
| `lev_nfc_gap` | NFC leverage gap (leverage-based financial accelerator) | 0 |
| `iv_gap` / `iv_stock` | Cyclical inventory flow gap; inventory stock/GDP gap (ECB `DE_SIVR`) | 0 |
| `i_COE` / `i_LB_firms` / `i_BBB` | Component corporate rates (equity / long bank / BBB) | $i_{ss}+tp_{ss}+s_{\cdot}$ |
| `s_COE` / `s_LB_firms` / `s_BBB` | Component corporate spreads | $s_{\cdot,ss}$ |

### A.6 Mining sector and commodity price (trend + cycle) (22)

Commodity price is decomposed into a permanent **trend** level (`pcom_bar`, driftless RW shifted
by the permanent ToT shock), an observed **level** (`pcom_level`, slow EC to trend), and a
stationary **gap** (`pcom_gap`). Mining investment is now a **forward-PAC** leg; the channels
read the observed *level*, so a permanent commodity shift has a real channel ($\lambda_{pcom}=0.10$).

| Variable | Description | SS |
|---|---|---|
| `pcom_bar` | Permanent commodity-price trend level (RW + `eps_tot_perm`) | 0 |
| `pcom_level` | Observed real commodity-price level (slow EC to `pcom_bar`) | 0 |
| `pcom_gap` | Commodity-price gap, `pcom_level − pcom_bar` (report-only units) | 0 |
| `dln_pcom` | Commodity-price growth | 0 |
| `q_m_gap` | Mining utilisation gap | 0 |
| `ib_m_hat` / `cf_ibm_gap` | Mining-investment forward-PAC target; mining quasi-rent cash-flow gap | 0 |
| `dln_ib_m` / `ln_ib_m_level` / `ln_ib_m_cyc` | Mining-investment growth; level accumulator; de-drifted cyclical level | 0 |
| `pac_expectation_pac_ib_m` | PAC expectation term, mining investment | 0 |
| `dln_k_m` / `ln_K_m` | Mining capital-services growth; mining capital log-level | 0 |
| `ln_Q_m` / `dln_Q_m` | Mining gross-VA log-level; growth | 0 |
| `ln_N_m` | Mining employment log-level | 0 |
| `pi_Q_m` / `p_Qm_level` | Mining VA-deflator inflation (world price-taker); price level | $\bar\pi_{au}$ / 0 |
| `p_Qm_level` (above) | — | 0 |
| `qn_m_abs` | Absolute mining potential reference (level bookkeeping) | 0 |
| `pcm_f_level` / `pcm_aud_level` | Foreign commodity-price level (RW); same in AUD | 0 |
| `p_oil_usd_level` / `p_oil_aud_level` | Oil price log-level in USD / AUD | 0 |

### A.7 Agriculture quasi-industry and non-farm reconciliation (9)

The farm sector ($GAG=GAGU+GRAIN$) is carved from the non-mining-market slice (VA weight
$w_{qn,ag}=0.0213$), weather-acyclical, with the *non-farm* measures read by the employment trend
so farm weather does not move the labour-market trend.

| Variable | Description | SS |
|---|---|---|
| `ln_Q_ag` / `dln_Q_ag` | Agriculture gross-VA log-level; growth | 0 |
| `yhat_ag_gap` | Agriculture (rainfall/weather "GRAIN") output gap, acyclical | 0 |
| `ln_N_ag` | Agriculture employment log-level | 0 |
| `ln_Q_nonfarm` / `yhat_nonfarm` | Non-farm GVA log-level; non-farm output gap (LIVE; drives the employment trend) | 0 |
| `ln_N_nonfarm` | Non-farm employment log-level | 0 |
| `dln_prod_nf` | Non-farm labour-productivity growth (report-only) | 0 |
| `ln_Q_nonfarm` (above) | — | 0 |

### A.8 Non-market (public) demand-determined sector (8)

Non-market output is **demand-determined** (clones the live market machinery): an I-O demand
aggregate drives a supply norm, with the government own-production loading
$\theta_{g,nmk}=0.6292$ now routed through the *demand* aggregate.

| Variable | Description | SS |
|---|---|---|
| `ln_Q_nmk` / `dln_Q_nmk` | Non-market gross-VA log-level; growth | 0 |
| `ln_N_nmk` | Non-market employment log-level | 0 |
| `yhat_nmk_gap` | Non-market output gap ($\equiv$ `yhat_nm`) | 0 |
| `dln_Q_nm_dem` / `ln_Q_nm_dem` | Non-mining-market demand aggregate: growth; level | 0 |
| `dln_Q_nmk_dem` / `ln_Q_nmk_dem` | Non-market demand aggregate: growth; level | 0 |
| `yhat_nm_resid` / `yhat_nmk_resid` | Demand-vs-supply residual gaps (non-mining-market / non-market) | 0 |
| `p_Qg_level` | Public-services VA-price log-level | 0 |

### A.9 Non-mining-market gap and sector-gap identity (4)

| Variable | Description | SS |
|---|---|---|
| `yhat_nm` | Non-mining-market output gap (stationary AR $\rho=0.30$, trend-EC $\theta_{dem}=0.05$) | 0 |
| `ln_q_nm_real` | Non-mining real VA reference level | 0 |
| `ln_QN_nm_cyc` / `ln_QN_m_cyc` | De-drifted non-mining / mining potential cyclical levels | 0 |

### A.10 Prices and deflators (8 ECM deflators + CPI legs) (32)

All eight demand/VA deflators are FR-BDF two-step Engle–Granger error-correction equations onto
FX-bearing price *levels*; CPI is a structural aggregate of estimated food/energy/core/rent legs
reading a *domestic* (ex-mining) VA-inflation concept `piQ_dom`.

| Variable | Description | SS |
|---|---|---|
| `piQ` / `piQ_hat` | Aggregate VA-price inflation; VA-price error-correction target | $\bar\pi_{au}$ / 0 |
| `piQ_dom` | Domestic (ex-mining) VA inflation (CPI feed) | $\bar\pi_{au}$ |
| `pQ_level` / `pQ_level_nm` / `pQ_level_nm_cyc` | VA-price log-levels: aggregate / non-mining / de-drifted cyclical | 0 |
| `pi_c` / `pi_ib` / `pi_ih` (A.4/A.5) / `pi_x` / `pi_m` / `pi_g` | Demand deflators: consumption / business-inv / housing-inv / export / import / government | $\bar\pi_{au}$ |
| `pi_au` / `pi_au_gap` | Headline GDP-deflator (CPI) inflation; gap | $\bar\pi_{au}$ / 0 |
| `pi_au_food` / `pi_au_energy` / `pi_au_core` | CPI components: food / energy / core | $\bar\pi_{au}$ |
| `pi_au_trad` / `pi_au_nontrad` / `pi_au_trim` | CPI: tradables / non-tradables / trimmed-mean | $\bar\pi_{au}$ |
| `pi_m_ne` / `pi_m_e` | Non-energy / energy import-price inflation | $\bar\pi_{au}$ |
| `pi_ib` / `pi_ih` | (listed with their investment blocks) | $\bar\pi_{au}$ |
| `p_C_level` / `p_C_star_level` | Consumer price log-level; cointegrating target | 0 |
| `p_M_level` / `p_M_ne_level` / `p_M_ne_star_level` | Import price level; non-energy level; non-energy target | 0 |
| `p_M_e_level` / `p_M_e_star_level` | Energy import price level; target | 0 |
| `p_X_level` / `p_X_star_level` | Export price level; cointegrating target | 0 |
| `ln_P` / `ln_P_star` | Aggregate price log-level; target | 0 |
| `piQ_phil_rep` | Report-only activity-Phillips GDP-deflator benchmark (ECB W4) | 0 |

### A.11 Exchange rate and FX-bearing companions (5)

| Variable | Description | SS |
|---|---|---|
| `s_gap` | Real exchange-rate gap (UIP $\alpha_{s,uip}=0.0185$; $\rho_s=0.775$) | 0 |
| `s_bar` | Equilibrium RER **trend** (Dutch-disease, $=-\theta_{rer,com}\,pcom^{bar}$, $\theta=0.107$) | 0 |
| `e_level` / `de_level` | Nominal-FX log-level (RW + accumulated `s_gap` change + `s_bar`); PPP-drift companion (report-only) | 0 |
| `x_gap` | (export EC term; see Trade §A.12) | 0 |

### A.12 Trade: exports, the split import block, NFA / external (32)

The export target is now $\ln wdr + \ln Q^N_m$ (world demand plus mining capacity), with the
RER trend $s^{bar}+s^{gap}$ in the I(1) targets and the short-run FX leg $b_{3,x}=+0.10$. The
import block is split into non-energy and energy legs.

| Variable | Description | SS |
|---|---|---|
| `dln_x` / `ln_x_level` / `ln_x_eq` | Export growth; export log-level; LR equilibrium | 0 |
| `x_gap` | Export error-correction term | 0 |
| `dln_x_res` / `dln_x_nonres` | Resource / non-resource export-growth decomposition (report-only) | 0 |
| `dln_m` / `ln_m_level` | Aggregate import growth; log-import level (composite) | 0 |
| `dln_m_ne` / `dln_m_e` | Non-energy / energy import growth | 0 |
| `ln_m_ne_level` / `ln_m_e_level` | Non-energy / energy import-level accumulators | 0 |
| `ln_m_ne_eq` / `ln_m_e_eq` | Non-energy / energy import LR equilibria | 0 |
| `m_ne_gap` / `m_e_gap` | Non-energy / energy import EC terms | 0 |
| `ln_d_iad_ne` / `ln_d_iad_e` | Non-energy / energy import-weighted demand levels | 0 |
| `iad` / `iad_e` | Import-adjusted demand (non-energy / energy) | 0 |
| `nfa_gdp` | Net-foreign-assets / GDP gap (report-only units) | 0 |
| `tb_gap` / `tbn_gdp` | Real / nominal trade-balance gap (stationary) | 0 |
| `ca_gap` | Current-account gap (stationary) | 0 |
| `gni_gap` | Gross-national-income gap (foreign-ownership primary-income leg) | 0 |
| `inc_out_gap` | Net primary-income outflow (foreign owners' dividend leg) | 0 |

### A.13 Monetary policy, term structure, and the foreign / RoW bloc (16)

The Taylor rule responds to the **unemployment gap** ($\beta_u=64.4$, 0.644 %/q per pp); the term structure is
the Fix-C repair (belief rate monotone AR $a_{1,i}=0.85$, normalised $pv_{i,uip}$).

| Variable | Description | SS |
|---|---|---|
| `i_au` / `i_gap` / `ibar` | RBA cash rate; rate gap ($i_{au}-\bar\imath$); long-run rate anchor | $i_{ss}$ / 0 / $i_{ss}$ |
| `i_10y` | 10-year bond yield | $i_{ss}+tp_{ss}$ |
| `tp` | Term premium | $tp_{ss}$ |
| `cp_gap` | Sovereign-credit-premium gap (addend in `i_10y`) | 0 |
| `pv_i` / `pv_i_uip` | PV of expected short rates; forward-UIP present value | $i_{ss}$ / 0 |
| `pibar_au` | AU inflation anchor | $\bar\pi_{au}$ |
| `i_us` / `ibar_us` | US policy rate (foreign Taylor rule); US rate anchor | $i^{us}_{ss}$ |
| `pi_us` / `pi_us_gap` / `pibar_us` | US inflation; gap; anchor | $\bar\pi_{us}$ / 0 / $\bar\pi_{us}$ |
| `ustp_gap` | US term-premium gap (enters the UIP differential) | 0 |
| `yhat_us` | US output gap (foreign IS) | 0 |
| `ln_wdr` / `dln_wdr` / `ln_wdr_dd` | World demand for AU exports: I(1) trend level; growth; de-drifted | 0 |

### A.14 Expectations: belief-VAR shadow, PAC present-value objects, ECM targets (24)

In the production VAR regime, expectations are frozen closed-form policy-function expansions of
an estimated companion VAR; the `b_*` states are its insulated shadow.

| Variable | Description | SS |
|---|---|---|
| `pac_expectation_pac_c` / `pac_expectation_pac_ih` / `pac_expectation_pac_pQ_nm` / `pac_expectation_pac_ib_nm` / `pac_expectation_pac_n_nm` | PAC expectation terms: consumption / housing inv / non-mining VA-price / non-mining bus.-inv / non-mining employment | 0 |
| `pv_c_aux` / `pv_ib_aux` / `pv_ih_aux` / `pv_n_aux` / `pv_piQ_aux` / `pv_rKB_aux` | Belief-VAR PAC present-value correction terms | 0 |
| `pv_u_gap` | PV of future unemployment gaps (wage Phillips) | 0 |
| `b_yhat_nm` / `b_q_m_gap` / `b_yhat_nmk_gap` / `b_yhat_dw_gap` | Belief-VAR sector-gap shadow states | 0 |
| `b_i_gap` / `b_i_gap_lag` / `b_pi_au_gap` / `b_u_gap` / `b_yhat_us` | Belief-VAR rate / inflation / unemployment / US-gap shadow states | 0 |
| `dy_bar_gap` | Trend-GDP-growth random-walk gap (10th `varobs`) | 0 |

### A.15 Aggregate real levels and PAC accumulators (8)

| Variable | Description | SS |
|---|---|---|
| `ln_N_star` (A.2) / `ln_C_star` (A.3) / `ln_IB_star` (A.5) / `ln_IH_star` (A.4) | Target log-levels (grouped with their blocks) | 0 |
| `ln_m_level` | Import PAC log-level accumulator | 0 |
| `c_hat` / `ib_hat` / `ih_hat` / `n_hat` / `rKB_hat` / `yh_ratio_hat` | ECM/auxiliary targets (listed with their blocks above) | 0 |

### A.16 Government, fiscal rules, taxes, and the resource satellite (24)

Government is behavioural with four tax-rate instruments; the resource-fiscal satellite reads the
commodity *level* `pcom_level`.

| Variable | Description | SS |
|---|---|---|
| `ln_G` / `dln_g` / `dln_G_rep` | Government-consumption log-level; growth (level-EC to `g_hat`); report-only realised growth | 0 / 0 / $g_g$ |
| `g_hat` | Government-consumption ECM target (potential) | 0 |
| `dln_ig` / `ln_IG` | Government-investment (GFCF) growth; log-level | 0 |
| `dln_k_g` / `ln_K_g` | Public-capital-services growth; public-capital log-level (PIM) | 0 |
| `ln_QN_g` / `ln_QN_g_target` | Government potential-contribution level; target | 0 |
| `pi_g` (A.10) | Government deflator (uses `pi_w_nmk`) | $\bar\pi_{au}$ |
| `tau_GST_gap` / `tau_PAYG_gap` / `tau_CIT_gap` / `tau_stamp_gap` (A.4) | Tax-rate gaps: GST / PAYG / CIT / stamp duty | 0 |
| `rev_res_gap` / `gov_debt_res` | Resource-fiscal revenue gap (CIT+royalty windfall); govt-debt residual | 0 |
| `b_F` / `b_G` / `b_H` / `b_N` / `b_ROW` | Net-lending deviations: firms / govt / households / NPISH / rest-of-world | 0 |
| `w_F` / `w_G` / `w_H` / `w_N` | Sectoral net-asset (wealth) ratios | $w_{\cdot,ss}$ |
| `i_F` / `i_G` / `i_H` / `i_N` | Sectoral effective returns | $i_{ss}+tp_{ss}+\textit{prem}_\cdot$ |
| `tau_F` / `tau_G` / `tau_N` | Sectoral net-transfer ratios | $\tau_{\cdot,ss}$ |
| `yf_F` / `yf_G` / `yf_H` / `yf_N` | Sectoral property income | (see SS) |

These four-institutional-sector accounts close the flow of funds and are report-only into the
headline transmission.

### A.17 Macroprudential reporting and miscellaneous report-only states (4)

| Variable | Description | SS |
|---|---|---|
| `BLR_hat` | Bank-lending-rate nowcast injection (report-only AR(1)) | 0 |
| `MAPI_hat` / `MAPU_hat` | Macroprudential indicators on house price / housing-investment underwriting | 0 |
| `dy_bar_gap` (A.14) | Trend-GDP-growth RW gap | 0 |

### A.18 Native nominal aggregates and the nominal P·Q share overlay (24)

A report-only overlay carrying first-class nominal $P\cdot Q$ aggregates plus first-order nominal
share-deviation diagnostics (how the *nominal* composition reweights when relative prices/volumes
move), with two closure-check sums.

| Variable | Description | SS |
|---|---|---|
| `ln_YEN` | Nominal GDP log-level (ECB `DE_YEN`) | 0 |
| `ln_CN` / `ln_IBN` / `ln_IHN` / `ln_GN` | Nominal consumption / business-inv / housing-inv / government log-levels | 0 |
| `ln_XN` / `ln_MN` | Nominal exports / imports log-levels (ECB `DE_XTN`/`DE_MTN`) | 0 |
| `tbn_gdp` (A.12) | Nominal trade balance / GDP | 0 |
| `share_Qm_nom` / `share_Qnm_nom` / `share_Qnmk_nom` / `share_Qdw_nom` / `share_Qag_nom` | Nominal VA-share deviations: mining / non-mining / non-market / dwellings / agriculture | 0 |
| `share_VA_sum_nom` | Nominal VA-share closure check ($\Sigma=0$) | 0 |
| `share_c_nom` / `share_ib_nom` / `share_ih_nom` / `share_g_nom` / `share_ig_nom` / `share_x_nom` / `share_m_nom` | Nominal expenditure-share deviations | 0 |
| `share_E_sum_nom` | Nominal expenditure-share closure check ($\Sigma=0$) | 0 |

### A.19 GDP-E ≡ GDP-P reconciliation and demand identities (6)

| Variable | Description | SS |
|---|---|---|
| `yhat_dom` | Domestic-demand gap | 0 |
| `ln_Q_E` / `yhat_E` | Expenditure-side (GDP-E) level; gap (EC to bottom-up GDP-P) | 0 |
| `ln_Q_div` / `yhat_div` | Divisia-GDP reconciliation level; gap | 0 |
| `sd_gap` | GDP-E $-$ GDP-P statistical-discrepancy gap (report-only) | 0 |

### A.20 Dividend-income and miscellaneous (2)

| Variable | Description | SS |
|---|---|---|
| `ln_Q_div` (A.19) / `yhat_div` (A.19) | (Divisia reconciliation; listed above) | 0 |
| `iv_stock` (A.5) | (inventory stock; listed above) | 0 |

### A.21 Trending I(1) `dd`-levels and de-drifted cyclical companions (Layer-B)

The ll→dd levels migration carries the model's I(1) levels *trending* (via Dynare
`log_trend_var`/`log_deflator`), detrended internally so the *detrended* system is bit-identical
to the de-drifted gap model. The conversion is **not live** in production (REGIME=0 stays in
gap/deviation form); these are the bit-identical scaffolding. The trending companions and
de-drifted cyclical states declared for this purpose include `ln_QN_cyc`, `ln_QN_nm_cyc`,
`ln_QN_m_cyc`, `ln_QN_g_target`, `pQ_level_nm_cyc`, `ln_ib_m_cyc` (de-drifted cyclical states);
`ln_K_nm`, `ln_N_eff` (CES input levels); `ln_pot_trend`, `ln_nmk_resid` (shared potential
intercept and non-market residual level); and `ln_wdr_dd` (de-drifted world demand). At the
detrended steady state all of these sit at $0$.

### A.22 Dynare-generated auxiliary variables (47)

Beyond the 358 declared variables, the Dynare preprocessor mints **47 auxiliary variables** to
hold leads, lagged differences, and lags of order ≥ 2. These split into:

- **13 `AUX_DIFF*` / `AUX_DIFF_LAG*`** — auxiliary slots for lagged first differences entering
  PAC and ECM equations (4 `AUX_DIFF_*`, e.g. `AUX_DIFF_335`; 9 `AUX_DIFF_LAG_*`, e.g.
  `AUX_DIFF_LAG_338`).
- **34 `AUX_ENDO_LAG*`** — extra lag-order slots, dominated by two 15-deep PAC lag chains
  (`AUX_ENDO_LAG_131_1..15` and `AUX_ENDO_LAG_133_1..15`) plus four single lags
  (`AUX_ENDO_LAG_48_1`, `AUX_ENDO_LAG_261_1`, `AUX_ENDO_LAG_301_1`, `AUX_ENDO_LAG_1070_1`).

These auxiliaries are mechanical state-space book-keeping (not behavioural), each with a zero
steady state, and bring the total to **405 endogenous variables** matching $M_.endo\_nbr$.

---

**Reconciliation.** The thematic grouping above re-organises the live declaration order; a small
number of objects (target log-levels, the import accumulator, several auxiliary ECM targets, the
Divisia and inventory states) are described under their home block and merely cross-referenced
where they would otherwise duplicate. Counting each declared variable once, the catalogue covers
all **358 declared** objects; with the **47 Dynare auxiliaries** of §A.22 the model carries
**405 endogenous variables** in total ($M_.endo\_nbr = 405$), against **92 exogenous shocks**
(Appendix B) and **668 parameters** (Appendix E).
