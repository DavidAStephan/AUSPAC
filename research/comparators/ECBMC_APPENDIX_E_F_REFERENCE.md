# ECB-MC (wp3119) Appendices E & F — Curated Reference (German DE block)

Curated, decoded lookup of the ECB-MC German (DE) model block (Appendix E equations + Appendix F
variable definitions). Other country-blocks are structurally identical; only parameter estimates differ.

**Conventions used below**
- Each variable name is decoded inline from Appendix F, e.g. `DE_HH_COR (real private consumption)`.
- `<backward PAC over: [...]>` replaces the verbatim ~24-term `h1_pac_*` companion-VAR list. The companion
  VAR is the SAME for every PAC block: lagged (1 & 2) of the core forecasting state vector
  `[U2_A_YED, U2_G_YER, U2_STN, U2_G_EYER, U2_EHIC, U2_ESTN, DE_A_YED, DE_G_YER, DE_G_EYER, DE_EHIC,
  diff(log(own target/driver)), block-specific growth-neutrality var]`. The "actual driver variables" noted
  per block are the block-specific terms beyond that common state.
- PAC short-run equations decompose as: **target (ECM cointegration) + own-lag dynamics + PAC forward
  expectation + growth-neutrality correction**. Each is summarized as TARGET + COINTEGRATING RELATION + SPEED.
- `_VE` = VAR-expectation present value; `_PE` = PAC expectation term; `O*`/`OS_*`/`OMTR` etc. = the "O"
  (target/desired/"optimal") long-run level the PAC error-corrects toward; `T_*` = trend; `H_*` = HP/smoothed;
  `G_*` = gap; `S_*` = share or "spread" (context-dependent); `R_*` = rate.

**Common exogenous forcing state** (used across PAC/VAR-expectation blocks):
`U2_A_YED` (EA annual GDP-deflator inflation), `U2_G_YER` (EA output gap), `U2_STN` (EA policy rate / 3M EURIBOR),
`U2_G_EYER` (expected EA real GDP gap), `U2_EHIC` (EA inflation expectations), `U2_ESTN` (EA interest-rate
expectations), `U2_EXR` (USD exchange rate), plus DE counterparts `DE_A_YED, DE_G_YER, DE_G_EYER, DE_EHIC`.

---

## BUSINESS — business (corporate) investment

Decoded core variables: `DE_BU_ITR` (business investment, real), `DE_BU_ITD` (its deflator),
`DE_BU_ITN` (nominal), `DE_BU_OITR` (target/desired real business investment), `DE_BU_OITR_T` (its trend),
`DE_BU_Y_ITR` (desired capital-output ratio), `DE_BU_U_ITR` (real user cost of capital),
`DE_BU_Y_MIBR` (capital-income share proxy), `DE_BU_L_ITR` (real financial cost of capital = lending rate),
`DE_BU_L_ITN` (nominal interest paid on business investment), `DE_BU_D_ITR` (depreciation rate, exo),
`DE_BU_S_DTN` (corporate tax rate, exo), `DE_HGPDR` (smoothed change in relative investment price),
`DE_Y_ITD` (relative price of investment to GDP deflator), `DE_BUSINESS_AUX` (accelerator proxy),
`DE_T_Q_YER_100` (QoQ potential-GDP growth /100), `DE_T_BU_Y_Q_ITR_100` (desired capital-ratio growth trend).

- **PAC investment** `diff(log(DE_BU_ITR))` = `gamma_business * [ ECM + own-lags(L1,L2) + PAC_PE + growth-neutrality ] + (1-gamma_business)*accelerator(DE_BUSINESS_AUX)`
  - TARGET: `log(DE_BU_OITR)` (desired real business investment)
  - COINTEGRATION: `de_ecm_pac_business * (log(DE_BU_OITR(-1)) - log(DE_BU_ITR(-1)))`
  - SPEED: `gamma_business` (PAC weight); off-PAC weight `(1-gamma_business)` loads pure accelerator
  - PAC EXPECTATION: `<backward PAC over: common state + diff(log(DE_BU_OITR)) + DE_T_Q_YER_100>`
- IDENTITY `DE_BUSINESS_AUX = DE_T_BU_Y_Q_ITR_100 + diff(log(DE_YER))` (accelerator)
- IDENTITY `DE_BU_OITR = DE_BU_Y_ITR * DE_YER * (DE_H_Q_YER/100 + DE_BU_D_ITR/100)` (desired investment = desired K/Y × output × (potential growth + depreciation))
- IDENTITY `DE_BU_Y_ITR = DE_BU_Y_MIBR / (DE_BU_U_ITR/400)` (desired K/Y = capital share ÷ user cost)
- IDENTITY `DE_BU_U_ITR = 400*DE_Y_ITD(-1)*(DE_BU_D_ITR/100 + DE_BU_L_ITR/400 - (1-DE_BU_D_ITR/100)*DE_HGPDR/400)/(1-DE_BU_S_DTN)` (real user cost of capital)
- IDENTITY `DE_Y_ITD = DE_ITD / DE_YED` (relative investment price)
- AR companion `DE_HGPDR = 0.975*DE_HGPDR(-1) + 2.5*(log(DE_Y_ITD)-log(DE_Y_ITD(-1))) + res` (smoothed relative-price change)
- IDENTITY `DE_BU_L_ITR = DE_BU_L_ITN - DE_EHIC` (real cost of capital = nominal − inflation expectation)
- RANDOM-WALK trends: `DE_T_BU_Y_Q_ITR_100`, `DE_T_Q_YER_100` (each = own lag + res); `DE_BU_OITR_T = DE_T_Q_YER_100 + DE_T_BU_Y_Q_ITR_100`; `DE_T_BU_Y_Q_ITR = 0.95*lag + 0.05*log(DE_BU_Y_ITR/lag) + res`

## CLOSURE — accounting identities tying the demand side to GDP

Decoded: `DE_YER` (real GDP, chain-linked), `DE_YEN` (nominal GDP at market prices), `DE_YED` (GDP deflator),
`DE_HH_COR/COD/CON` (real/deflator/nominal private consumption), `DE_GO_COR/CON` (real/nominal govt consumption, exo),
`DE_BU_ITR/ITN` (business inv real/nominal), `DE_HH_IHR/IHN` (residential inv real/nominal),
`DE_GO_ITR/ITN` (govt inv real/nominal, exo), `DE_XTR/XTN` (exports real/nominal), `DE_MTR/MTN` (imports real/nominal),
`DE_SIVR` (real inventory stock), `DE_IVN` (nominal change in inventories), `DE_ITR/ITN/ITD` (total inv real/nominal/deflator),
`DE_CEN` (compensation of employees), `DE_C_CEN` (comp per employee), `DE_LEN` (employees),
`DE_TIN` (taxes on production & imports less subsidies), `DE_GOSMIN` (gross operating surplus & mixed income),
`DE_G_YER` (output gap, %), `DE_T_YER` (potential output).

- IDENTITY `DE_HH_CON = DE_HH_COR * DE_HH_COD` (nominal C = real × deflator)
- IDENTITY `DE_BU_ITN = DE_BU_ITR * DE_BU_ITD`
- IDENTITY `log(DE_YEN) = log(DE_YED) + log(DE_YER)` (nominal GDP = deflator × real GDP)
- **DIVISIA / Törnqvist GDP growth** `diff(log(DE_YER)) = Σ share_i * diff(log(component_i)) + res`, with components C, G, business-inv, residential-inv, govt-inv, exports, imports (negative), inventory contribution (two lags); weights `de_yer_de_*` are the nominal demand shares. (This is the bottom-up real-GDP aggregator — AUSPAC's key cross-check.)
- IDENTITY `DE_GOSMIN = DE_YEN - DE_CEN - DE_TIN + res` (gross operating surplus = nominal GDP − compensation − net production taxes)
- RW `log(DE_TIN) = lag + diff(log(DE_GO_TIN - DE_GO_SIN)) + res` (production taxes track govt taxes-less-subsidies)
- IDENTITY `DE_G_YER = 100*(log(DE_YER) - log(DE_T_YER)) + res` (output gap = log real GDP − log potential, ×100)
- IDENTITY `DE_ITN = DE_BU_ITN + DE_HH_IHN + DE_GO_ITN` (total nominal inv = business + dwellings + govt)
- IDENTITY `DE_ITR = DE_GO_ITR + DE_BU_ITR + DE_HH_IHR` (total real inv)
- IDENTITY `log(DE_ITD) = log(DE_ITN) - log(DE_ITR)` (total investment deflator)
- IDENTITY `log(DE_CEN) = log(DE_C_CEN) + log(DE_LEN)` (compensation = per-head × employees)
- IDENTITY `DE_IVN = DE_YEN - DE_HH_CON - DE_GO_CON - DE_ITN - DE_XTN + DE_MTN + res` (**inventories as nominal expenditure residual**)

## CONSUMPTION — household real consumption + permanent-income / disposable-income system

Decoded: `DE_HH_COR` (real consumption), `DE_HH_OCOR` (target real consumption), `DE_HH_TWR` (real total wealth),
`DE_HH_EDIRL/T/P` (expected permanent labour/transfer/property income), `DE_HH_DIR/DIRL/DIRT/DIRP` (real disposable income total/labour/transfer/property),
`DE_HH_DIN/DINL/DINT/DINP` (nominal disposable income total/labour/transfer/property),
`DE_G_VYER` (present value of output gap), `DE_G_HH_Y_VDIR` (PV of income-over-GDP-share gap),
`DE_G_HH_S_VDIRL/T/P` (PV of labour/transfer/property income-share gaps), `DE_DLYHLT` (de-meaned growth of labour+transfer income),
`DE_HH_L_CON` (consumer-credit lending rate), `DE_H_HH_Y_DIR` (trend income/GDP), `DE_H_HH_S_DIRL/T/P` (trend income-share by source),
`DE_W0_CEN` (compensation receivable by households), `DE_MIN` (mixed income), `DE_HH_DTN` (direct taxes),
`DE_HH_B_SBN/SCN` (net social benefits / net social contributions), `DE_S_DTNL/T` (direct-tax shares to labour/transfer),
`DE_S_SCNL/T` (social-contribution shares, exo), `DE_HH_PYN` (nominal disposable income), `DE_TTREND` (time trend).

- **PAC consumption** `diff(log(DE_HH_COR))` = `de_gamma_cons * [ ECM + own-lag(L1) + PAC_PE + growth-neutrality ] + de_hh_cor_pac_*_dsl * diff(DE_HH_L_CON) + (1-de_gamma_cons)*de_dlyhlt*DE_DLYHLT + res`
  - TARGET: `log(DE_HH_OCOR)` (target real consumption)
  - COINTEGRATION: `de_ecm_pac_cons * (log(DE_HH_OCOR(-1)) - log(DE_HH_COR(-1)))`
  - SPEED: `de_gamma_cons`; off-PAC weight loads labour+transfer income growth `DE_DLYHLT`; plus a direct lending-rate term `diff(DE_HH_L_CON)`
  - PAC EXPECTATION: `<backward PAC over: common state + diff(log(DE_HH_OCOR)) + DE_H_Q_YER400>`
- **TARGET** `log(DE_HH_OCOR) = log(DE_HH_TWR) + c + de_beta_cons_l*(log(DE_HH_EDIRL)-log(DE_HH_TWR)) + de_beta_cons_t*(log(DE_HH_DIRT)-log(DE_HH_TWR)) + de_beta_cons_p*(log(DE_HH_EDIRP)-log(DE_HH_TWR)) + de_beta_cons_trend*DE_TTREND + res`
  → target consumption is anchored on **real total wealth** with weighted deviations of (expected labour, transfer, expected property) permanent income from wealth. (AUSPAC wealth→consumption analogue.)
- IDENTITY `DE_HH_EDIR = DE_H_HH_Y_DIR * DE_T_YER * exp(DE_G_HH_Y_VDIR/100 + DE_G_VYER/100)` (expected total permanent income from trend shares × potential × PV gaps)
- IDENTITY `log(DE_HH_EDIRL) = log(DE_H_HH_S_DIRL)+log(DE_H_HH_Y_DIR)+log(DE_T_YER) + (DE_G_VYER + DE_G_HH_Y_VDIR + DE_G_HH_S_VDIRL)/100` (expected labour permanent income; analogous EDIRT, EDIRP)
- VAR-EXPECTATION PV blocks: `DE_G_VYER_VE`, `DE_G_HH_Y_VDIR_VE`, `DE_G_HH_S_VDIRL/T/P_VE` each = `<VAR-expectation PV over: common state + DE_G_HH_Y_DIR + DE_G_HH_S_DIRL/T/P>`, then `*_V* = (1-de_beta_discount_cons) * *_VE` (discounted present value).
- IDENTITY income build-up: `DE_HH_DINL = DE_W0_CEN + DE_MIN - DE_S_SCNL*DE_HH_B_SCN - DE_HH_DTN*DE_S_DTNL` (labour disposable income); `DE_HH_DINT = DE_HH_B_SBN - DE_HH_B_SCN*DE_S_SCNT - DE_HH_DTN*DE_S_DTNT` (transfer); `DE_HH_DIN = DE_HH_DINT+DE_HH_DINL+DE_HH_DINP` (total nominal disposable income).
- IDENTITY deflate: `log(DE_HH_DIRL) = log(DE_HH_DINL)-log(DE_HH_COD)` (and DIRT, DIR analogously).
- GAP defs: `DE_G_HH_Y_DIR = 100*(DE_HH_DIR/DE_YER/DE_H_HH_Y_DIR - 1)`; `DE_G_HH_S_DIRL = 100*(DE_HH_DIRL/DE_HH_DIR/DE_H_HH_S_DIRL - 1)` (and DIRT).
- TREND updaters (all `x = x(-1) + 0.05*(realised - x(-1)) + res`): `DE_H_Q_YER` (potential growth), `DE_H_HH_Y_DIR` (income/GDP), `DE_H_HH_S_DIRL`, `DE_H_HH_S_DIRT`.
- AR/share processes: `DE_S_DTNL`, `DE_S_DTNT` (= `(1-l1)*lr + l1*lag + res`).
- RW carriers: `DE_W0_CEN`, `DE_MIN`, `DE_HH_DTN`, `DE_HH_B_SBN`, `DE_HH_B_SCN`, `DE_HH_PYN` (each `log = log(lag) + diff(log(driver)) + res`).
- IDENTITY `DE_DLYHLT = log((DE_HH_DIRL+DE_HH_DIRT)/(lag sum))`; `DE_T_Q_YER = 100*(log(DE_T_YER)-log(lag))`; `DE_H_Q_YER400 = DE_H_Q_YER/100`.
- Pinned to zero (expected-income gaps, closure devices): `DE_G_HH_Y_EDIR = 0`, `DE_G_HH_S_EDIRL = 0`, `DE_G_HH_S_EDIRT = 0`, `DE_G_HH_S_EDIRP = 0`.

## COUNTRY-PREMIUM — sovereign spread

Decoded: `DE_CP_10Y` (10Y govt benchmark bond yield / country premium), `DE_G_YER_E10Y` (expected 10Y real GDP gap),
`DE_YER_VAR` (real-GDP variance), `DE_YER_VAR_DB` (variance × debt/GDP), `DE_DB2YEN_DM` (govt debt/nominal GDP demeaned),
`DE_DB2YEN_DM_SQ` (squared), `DE_DF2YEN` (deficit/nominal GDP), `DE_GO_MAL` (Maastricht debt, exo), `DE_GO_B9N` (net lending/borrowing, exo).

- AR `DE_CP_10Y = const + L1*lag + de_cp_10y_de_g_yer_e10y*DE_G_YER_E10Y + de_cp_10y_de_yer_var*DE_YER_VAR + ...*DE_YER_VAR_DB + ...*DE_DB2YEN_DM + ...*DE_DF2YEN + res` (sovereign premium rises with growth-gap risk, GDP volatility, and debt/deficit ratios)
- IDENTITY `DE_YER_VAR = (diff(log(DE_YER))*100 - DE_H_Q_YER)^2` (squared deviation of GDP growth from potential)
- IDENTITY `DE_DB2YEN_DM = 100*DE_GO_MAL/(4*DE_YEN) - de_db2yen_m` (debt/GDP demeaned); `DE_DB2YEN_DM_SQ = DE_DB2YEN_DM^2`
- IDENTITY `DE_DF2YEN = 100*DE_GO_B9N/(4*DE_YEN)` (deficit/GDP); `DE_YER_VAR_DB = DE_YER_VAR * DE_DB2YEN_DM`

## FINANCIAL-NFA — term structure, expected gaps, lending rates (financial side)

Decoded: `U2_G_YER_E10Y` (expected 10Y EA real-GDP gap), `U2_STN_E10Y` (expected 10Y EA short rate),
`U2_TP_10Y` (10Y term premium), `U2_OIS_10Y` (10Y OIS), `U2_USTP_10Y` (US 10Y term premium), `U2_dUSTP_10Y` (demeaned),
`U2_US_10Y` (US long rate, exo), `DE_G_YER_E10Y` (expected 10Y DE real-GDP gap), `DE_YRB_10Y` (DE 10Y govt bond yield),
`DE_CP_10Y` (country premium), `DE_HH_L_CON/IHN/DEP` (consumer / mortgage / deposit rates), `DE_LRN` (business lending rate),
`DE_CB` (corporate bond rate), `DE_COE` (cost of equity), `DE_HH_SL_CON/IHN/DEP` (spreads on consumer/housing/deposit),
`DE_SLRN` (business lending-rate spread), `DE_SCB` (corporate bond spread), `DE_SCOE` (cost-of-equity spread),
`U2_STN` (policy rate), `DE_BU_L_ITN` (nominal cost of capital), `maturity_val` (discount param).

- VAR-EXPECTATION term-structure: `U2_G_YER_E10Y_VE`, `U2_STN_E10Y_VE`, `DE_G_YER_E10Y_VE` each = `<VAR-expectation PV over: common EA state>`; then expected value = `1/(1+maturity_val) * *_VE`.
- AR `U2_TP_10Y = const + L1*lag + u2_tp_10y_u2_g_yer_e10y*U2_G_YER_E10Y + *_dustp*U2_dUSTP_10Y + res` (term premium)
- IDENTITY `U2_OIS_10Y = U2_STN_E10Y + U2_TP_10Y` (10Y OIS = expected short rate + term premium)
- AR `U2_USTP_10Y = const + L1*lag + res`; `U2_dUSTP_10Y = U2_USTP_10Y - const/(1-L1)` (US term-premium gap)
- IDENTITY `DE_YRB_10Y = U2_OIS_10Y + DE_CP_10Y` (DE bond yield = OIS + country premium)
- SPREAD AR processes (each `x = L1*lag + de_*_de_g_yer_e10y*DE_G_YER_E10Y + const + res`): `DE_HH_SL_CON`, `DE_HH_SL_IHN`, `DE_SLRN`, `DE_SCB`, `DE_SCOE`, `DE_HH_SL_DEP` (spreads widen with the expected growth gap).
- RETAIL-RATE pass-through (each blends short rate & long bond + spread): `DE_HH_L_CON = U2_STN*(1-w) + w*DE_YRB_10Y + DE_HH_SL_CON + res` (w = `de_hh_l_con_de_yrb_10y`); analogously `DE_HH_L_IHN` (mortgage), `DE_LRN` (business loan), `DE_HH_L_DEP` (deposit), `DE_CB` (corp bond), `DE_COE` (cost of equity).
- IDENTITY `DE_BU_L_ITN = de_bu_l_itn_de_cb*DE_CB + de_bu_l_itn_de_lrn*DE_LRN + de_bu_l_itn_de_coe*DE_COE` (corporate cost of capital = weighted bond + loan + equity).
- (NFA-revaluation eqs `DE_NFANRV_S`, `DE_IR_TAN/TLN`, `DE_Y_DNFAN`, `DE_NFAN`, `DE_NFANRV`, `DE_TBR/TBN` appear under the NFA dump on p76 — see **NFA** block below.)

## HICP — consumer price index components (energy, food, core) and aggregation

Decoded: `DE_HICP` (overall HICP), `DE_HEF` (HICP ex energy & food = core), `DE_HEG` (HICP energy), `DE_HEX` (HICP ex energy),
`DE_HIF` (HICP food incl. alcohol/tobacco), `DE_OHEF/OHEG/OHIF` (long-run targets of core/energy/food),
`DE_YED` (GDP deflator), `DE_MED` (energy import deflator, exo via POU/PCU), `DE_MEED` (import deflator ex energy),
`U2_EXR` (USD exchange rate), `DE_EHIC` (inflation expectations), `DE_GO_R_TIN_HEF/HEG` (fiscal/indirect-tax measures, exo),
`DE_ZHICP` (modelled HICP residual), `DYN_H_HICP` (homogeneity-restriction dummy), `DUMMY_CRISIS`, `DE_TTREND`.

- **ECM core** `diff(log(DE_HEF)) = DE_EHIC/400 + c + de_hef_ecm*(log(DE_HEF(-1))-log(DE_OHEF(-1))) + de_hef_de_yed*(diff(log(DE_YED))-DE_EHIC/400) + de_hef_de_meed*(diff(log(DE_MEED))-DE_EHIC/400) + lags + fiscal(diff(DE_GO_R_TIN_HEF)) + res`
  - TARGET `DE_OHEF`; COINT `de_hef_ecm*(log HEF(-1) − log OHEF(-1))`; driven by GDP deflator & non-energy import inflation in deviation from expected inflation.
- **ECM energy** `diff(log(DE_HEG)) = c + DE_EHIC/400 + de_heg_ecm*(log(DE_HEG(-1))-log(DE_OHEG(-1))) + de_heg_med*(diff(log(DE_MED)-log(U2_EXR))-DE_EHIC/400) + lags + fiscal + res` (TARGET `DE_OHEG`; driven by exchange-rate-adjusted energy import prices).
- **ECM food** `diff(log(DE_HIF)) = DE_EHIC/400 + c + de_hif_ecm*(log(DE_HIF(-1))-log(DE_OHIF(-1))) + de_hif_de_yed*(diff(log(DE_YED))-DE_EHIC/400) + lags + fiscal + res` (TARGET `DE_OHIF`).
- IDENTITY `log(DE_HEX) = c + (1-de_hex_hif)*log(DE_HEF) + de_hex_hif*log(DE_HIF) + res` (HICP-ex-energy = weighted core + food).
- TARGET defs (long-run "O" levels): `log(DE_OHEG) = c + (1-de_oheg_med)*log(DE_YED) + de_oheg_med*(log(DE_MED)-log(U2_EXR)) + trend`; `log(DE_OHEF) = c + crisis-dummy + (1-de_s_c_wer)*log(DE_YED) + de_s_c_wer*log(DE_MEED) + trend`; `log(DE_OHIF) = log(DE_YED) + c + trend`.
- **AGGREGATION** `log(DE_HICP) = DE_ZHICP + de_hicp_we*log(DE_HEG) + (1-de_hicp_we)*log(DE_HEX) + res` (overall HICP = energy + ex-energy weighted, plus modelled residual).
- AR residual `DE_ZHICP = DE_ZHICP(-1)*DYN_H_HICP + res`.
- NSA carriers (each `x = x/x(-4)*x_NSA(-4) + res`): `DE_HEF_NSA`, `DE_HEG_NSA`, `DE_HEX_NSA`, `DE_HICP_NSA`, `DE_HIF_NSA`.

## HOUSEPRICE — relative house price (to consumption deflator)

Decoded: `DE_S_RPPD` (relative house price to consumption deflator), `DE_OS_RPPD` (its target), `DE_OS_RPPD_T` (target trend, exo),
`DE_RPPD` (residential property price deflator), `DE_HH_DIR` (real disposable income), `DE_SKHR` (real residential capital stock),
`DE_HH_U_IHR` (real user cost / house prices), `DE_Q16_S_RPPD` (smoothed avg growth of relative house price),
`DE_HH_L_IHN` (mortgage rate), `DE_EHIC` (inflation exp.), `DE_S_TIH` (housing-tax share, exo), `DE_D_IHR` (dwellings depreciation, exo),
`DE_HH_IHR` (residential investment, real), `DE_HH_COD` (consumption deflator).

- **PAC house price** `diff(log(DE_S_RPPD)) = de_ecm_pac_houseprice*(log(DE_OS_RPPD(-1))-log(DE_S_RPPD(-1))) + de_s_rppd_pac_L1*diff(log(DE_S_RPPD(-1))) + PAC_PE + growth-neutrality + res`
  - TARGET `DE_OS_RPPD`; COINT `de_ecm_pac_houseprice*(log OS_RPPD(-1) − log S_RPPD(-1))`; SPEED `de_ecm_pac_houseprice`.
  - PAC EXPECTATION: `<backward PAC over: common state + diff(log(DE_OS_RPPD)) + DE_OS_RPPD_T>`
- **TARGET** `log(DE_OS_RPPD) = c + de_beta_houseprice_hh_dir*(log(DE_HH_DIR)-log(DE_SKHR)) + de_beta_houseprice_hh_u_ihr*log(DE_HH_U_IHR) + res` → relative house price driven by income-per-housing-stock and user cost.
- IDENTITY `DE_RPPD = DE_S_RPPD * DE_HH_COD` (house-price deflator = relative price × consumption deflator).
- SMOOTHER `DE_Q16_S_RPPD = (log S_RPPD − log S_RPPD(-1))*100/16 + 0.9375*lag` (16-quarter smoothed appreciation, for user cost).
- IDENTITY `DE_HH_U_IHR = 400*(0.034 + DE_HH_L_IHN/400 - DE_EHIC/400 + DE_S_TIH/4 - DE_Q16_S_RPPD*0.4/100)` (real user cost of housing = risk premium + mortgage − inflation + tax − expected capital gain).
- PIM `DE_SKHR = DE_SKHR(-1)*(1-DE_D_IHR/100) + DE_HH_IHR` (residential capital stock accumulation).
  (NB: this house-price block is reproduced verbatim inside the PRICE block on p77 too.)

## INVENTORIES — real inventory stock & change

Decoded: `DE_SIVR` (real inventory stock), `DE_Y_SIVR` (inventory/GDP ratio), `DE_T_Y_SIVR` (its trend),
`DE_IVR` (real change in inventories), `DE_YER` (real GDP).

- **ECM inventories** `diff(log(DE_SIVR)) = de_ecm_sivr*(log(DE_T_Y_SIVR(-1))-log(DE_Y_SIVR(-1))) + de_sivr_L1*(Δlog SIVR(-1)) + (1-de_sivr_L1)*(Δlog YER(-1)) + res`
  - TARGET: trend inventory/GDP ratio `DE_T_Y_SIVR`; COINT `de_ecm_sivr*(log T_Y_SIVR(-1) − log Y_SIVR(-1))`; SPEED `de_ecm_sivr`; loads lagged stock growth and lagged GDP growth.
- IDENTITY `DE_Y_SIVR = DE_SIVR / DE_YER` (inventory/GDP ratio).
- TREND `DE_T_Y_SIVR = DE_T_Y_SIVR(-1)*de_y_sivr_L1 + de_y_sivr_de_t_y_sivr*(DE_Y_SIVR - DE_T_Y_SIVR(-1)) + res`.
- IDENTITY `DE_IVR = DE_SIVR - DE_SIVR(-1)` (real inventory change = stock difference).

## LABOUR — employment, hours, self-employment, participation, unemployment, potential employment

Decoded: `DE_LNN` (total employment, persons), `DE_OLNN` (target employment), `DE_T_LNN` (trend employment),
`DE_LSN` (self-employed), `DE_OLSN` (target self-employed), `DE_LEN` (employees = LNN − LSN),
`DE_C_LNH` (hours per employed), `DE_T_C_LNH` (trend hours), `DE_R_LFP` (participation rate), `DE_T_R_LFP` (trend participation),
`DE_R_LUN` (unemployment rate), `DE_T_R_LUN` (trend NAIRU), `DE_G_R_LUN` (unemployment gap), `DE_G_LNN` (employment gap),
`DE_LFN` (labour force), `DE_WAP` (working-age population, exo), `DE_TAU` (population level), `DE_Q_TAU` (population growth),
`DE_G_C_CER` (compensation-per-employee gap), `DE_Q_TAU` growth-neutrality var, `DE_H_Q_YER400` (annualised potential growth).

- **PAC employment** `diff(log(DE_LNN)) = de_ecm_pac_labor*(log(DE_OLNN(-1))-log(DE_LNN(-1))) + lags(L1,L2) + de_lnn_de_g_yer*(diff(log(DE_YER))-DE_H_Q_YER400) + PAC_PE + growth-neutrality + res`
  - TARGET `DE_OLNN`; COINT `de_ecm_pac_labor*(log OLNN(-1) − log LNN(-1))`; SPEED `de_ecm_pac_labor`; loads an Okun-type term (GDP growth above potential).
  - PAC EXPECTATION: `<backward PAC over: common state + diff(log(DE_OLNN)) + DE_Q_TAU>`
- TARGET `log(DE_OLNN) = -0.015*DE_G_C_CER + log(DE_T_LNN)` (target employment = trend employment, dented by real-wage gap).
- **ECM hours** `diff(log(DE_C_LNH)) = de_ecm_lnh*(log(DE_T_C_LNH(-1))-log(DE_C_LNH(-1))) + de_c_lnh_a1*(diff(DE_G_YER)-diff(DE_G_LNN)) + diff(log(DE_T_C_LNH)) + res` (hours error-correct to trend, move with output-minus-employment gap).
- **ECM self-employed** `diff(log(DE_LSN)) = de_lsn_lsn*Δlog LSN(-1) + de_lsn_ecm*(log(DE_OLSN(-1))-log(DE_LSN(-1))) + res`; `log(DE_OLSN) = log(DE_OLNN) + c`.
- **ECM participation** `diff(DE_R_LFP) = de_ecm_r_lfp*(DE_T_R_LFP(-1)-DE_R_LFP(-1)) + de_r_lfp_r_lun_L1*(DE_R_LUN(-1)/100-DE_T_R_LUN(-1)/100) + diff(DE_T_R_LFP) + res` (participation error-corrects to trend, discouraged-worker term on unemployment gap).
- POPULATION `diff(log(DE_TAU)) = diff(log(DE_TAU(-1)))*dummy_long_run + log(1+u2_annual_pop_growth_rate/100)/4*(1-dummy_long_run) + res`; `DE_Q_TAU = (DE_TAU-lag)/lag`.
- IDENTITIES: `DE_G_LNN = 100*(log(DE_LNN)-log(DE_T_LNN))` (employment gap); `DE_T_LNN = DE_T_R_LFP/100*DE_WAP*(1-DE_T_R_LUN/100)` (trend employment from trend participation, WAP, NAIRU); `DE_LEN = DE_LNN - DE_LSN`; `DE_LFN = DE_WAP*DE_R_LFP/100`; `DE_R_LUN = 100*(1-DE_LNN/DE_LFN)` (unemployment rate); `DE_G_R_LUN = DE_R_LUN - DE_T_R_LUN`.
- AR trends (`x = (1-l1)*lr + l1*lag + res`): `DE_T_R_LUN` (NAIRU), `DE_T_R_LFP` (trend participation), `DE_T_C_LNH` (trend hours).

## NFA — net foreign assets & balance-of-payments revaluation

(On p76 the financial term-structure equations are re-dumped first — see FINANCIAL-NFA. The genuinely
NFA-specific equations are:)

Decoded: `DE_NFAN` (nominal net foreign assets), `DE_NFANRV` (revaluation on NFA), `DE_NFANRV_S` (revaluation share),
`DE_Y_DNFAN` (Δ NFA-share in nominal GDP), `DE_S_RW_NFAN` (NFA/GDP share, exo), `DE_IR_TAN/TLN` (interest rate on total assets/liabilities, nominal),
`DE_IR_TAN_RV/TLN_RV` (revaluation terms), `DE_XTN/MTN` (nominal exports/imports), `DE_YEN` (nominal GDP),
`DE_CXEDEX` (competitors' export prices in own currency), `DE_EENX` (nominal effective exchange rate, export side, exo),
`DE_YED` (GDP deflator), `U2_US_10Y` (US long rate), `DE_YRB_10Y` (DE bond yield), `DE_TBR/TBN` (real/nominal trade balance).

- REVALUATION SHARE `DE_NFANRV_S = de_nfanrv_s_de_ywd*(Δlog CXEDEX − 0.25*log(1+inflation)) + de_nfanrv_s_de_yed*(Δlog YED − 0.25*log(1+inflation)) + de_nfanrv_s_de_eenx*Δlog EENX + const*dummy_long_run + de_nfanrv_s_de_ir*((ΔIR_TLN)-(ΔIR_TAN)) + res` (valuation effects from foreign prices, domestic prices, FX, and rate-of-return differentials).
- IDENTITY `DE_IR_TAN = ir_const + de_cp_10y_const/(1-L1) + coeff_one*DE_IR_TAN_RV + de_ir_tan_us_10y*(U2_US_10Y - 3.2 - cp_const/(1-L1))` (return on foreign assets tracks US long rate); `DE_IR_TLN` analogous but tracks `DE_YRB_10Y` (domestic).
- FLOW `DE_Y_DNFAN = (DE_XTN-DE_MTN)/DE_YEN(-1) + DE_NFANRV_S + res` (Δ NFA share = trade balance/GDP + revaluation).
- STOCK `DE_NFAN = DE_Y_DNFAN*DE_YEN(-1) + DE_NFAN(-1)` (NFA accumulation).
- AR revaluation `DE_IR_TAN_RV = 0.99*lag + res`; `DE_IR_TLN_RV = 0.99*lag + res`.
- IDENTITY `DE_NFANRV = DE_YEN(-1)*DE_NFANRV_S`; `DE_TBR = DE_XTR - DE_MTR` (real trade balance); `DE_TBN = DE_XTN - DE_MTN` (nominal).

## PRICE — expenditure deflators (consumption, business inv, residential inv) + their targets

(The house-price PAC sub-system is re-listed here too — see HOUSEPRICE.)

Decoded: `DE_HH_COD` (consumption deflator), `DE_HH_OCOD` (its target), `DE_BU_ITD` (business-inv deflator), `DE_BU_OITD` (target),
`DE_HH_IHD` (residential-inv deflator), `DE_HH_OIHD` (target), `DE_HICP`, `DE_YED` (GDP deflator), `DE_MED` (energy import deflator),
`DE_MTD` (total import deflator), `de_s_i_wer` (import share in investment), `DUMMY_CRISIS`, `DE_TTREND`.

- **ECM consumption deflator** `diff(log(DE_HH_COD)) = c + de_hh_cod_de_hicp*diff(log(DE_HICP)) + ecm_hh_cod*(log(DE_HH_COD(-1))-log(DE_HH_OCOD(-1))) + de_hh_cod_de_q_yed*diff(log(DE_YED)) + (1-...)*diff(log(DE_MED)) + res`
  - TARGET `DE_HH_OCOD`; driven by HICP, GDP deflator, energy import prices.
- **ECM business-inv deflator** `diff(log(DE_BU_ITD)) = c + crisis-dummy + ecm_bu_itd*(log(DE_BU_ITD(-1))-log(DE_BU_OITD(-1))) + de_bu_q_itd_de_q_yed*diff(log(DE_YED)) + lag + res` (TARGET `DE_BU_OITD`).
- **ECM residential-inv deflator** `diff(log(DE_HH_IHD)) = c + crisis-dummy + de_hh_ihd_de_mxd*diff(log(DE_MTD)) + ecm_hh_ihd*(log(DE_HH_IHD(-1))-log(DE_HH_OIHD(-1))) + de_hh_q_ihd_de_q_yed*diff(log(DE_YED)) + lag + res` (TARGET `DE_HH_OIHD`).
- TARGET defs: `log(DE_HH_OCOD) = c + trend + log(DE_HICP) + res`; `log(DE_BU_OITD) = c + trend + crisis-dummy + (1-de_s_i_wer)*log(DE_YED) + de_s_i_wer*log(DE_MTD) + res`; `log(DE_HH_OIHD) = de_s_i_wer*log(DE_MTD) + (1-de_s_i_wer)*log(DE_YED) + c + trend + crisis-dummy + res`.

## PRODUCTION — potential output (Cobb-Douglas) and capital stock

Decoded: `DE_T_YER` (potential output), `DE_SKFR` (real total capital stock), `DE_T_PRO` (labour-augmenting productivity),
`DE_Q_T_PRO` (quarterly trend productivity growth), `DE_T_R_LFP` (trend participation), `DE_WAP` (working-age pop),
`DE_T_R_LUN` (NAIRU), `DE_alpha` (capital share), `DE_D_ITR` (depreciation rate), `DE_ITR` (real investment),
`DE_EPS_L_DE_T_YER` (potential-output residual, AR(1)).

- **POTENTIAL OUTPUT (Cobb-Douglas)** `log(DE_T_YER) = de_alpha*log(DE_SKFR) + (1-de_alpha)*log(DE_T_PRO) + (1-de_alpha)*(log(DE_T_R_LFP/100)+log(DE_WAP)+log(1-DE_T_R_LUN/100)) + DE_EPS_L_DE_T_YER` (capital + augmented labour at trend participation, WAP, NAIRU).
- IDENTITY `DE_T_PRO = DE_Q_T_PRO * DE_T_PRO(-1)` (productivity accumulation).
- PIM `DE_SKFR = DE_SKFR(-1)*(1-DE_D_ITR/100) + DE_ITR` (total capital stock accumulation).
- TFP growth `DE_Q_T_PRO = (1+u2_annual_tfp_growth_rate/100)^0.25 + res`.
- AR residual `DE_EPS_L_DE_T_YER = 0.9782*DE_EPS_L_DE_T_YER(-1)`.

## PROPERTY-INCOME — household dividend / property income (PAC) + interest income

Decoded: `DE_HH_C_DDR` (real dividend income), `DE_HH_C_ODDR` (its long-run target), `DE_HH_C_DDN` (nominal dividend income),
`DE_HH_GOS` (household gross operating surplus), `DE_HH_GOSMIN` (GOS + mixed income), `DE_HH_B_IRN` (net interest income),
`DE_HH_B_OPPN` (net other property income), `DE_HH_DINP/DIRP` (nominal/real property disposable income),
`DE_H_HH_S_DIRP` (trend property-income share), `DE_G_HH_S_DIRP` (property-income-share gap),
`DE_SKHR` (residential capital), `DE_HH_IHD` (residential deflator), `DE_S_RPPD` (relative house price), `DE_YEN` (nominal GDP),
`DE_S_RW_NFAN` (NFA share, exo), `U2_STN` (policy rate), `DE_HH_L_IHN/L_DEP` (mortgage/deposit rates).

- **PAC dividend income** `diff(log(DE_HH_C_DDR)) = de_ecm_pac_property*(log(DE_HH_C_ODDR(-1))-log(DE_HH_C_DDR(-1))) + lags(L1,L2,L3) + PAC_PE + growth-neutrality + res`
  - TARGET `DE_HH_C_ODDR`; COINT `de_ecm_pac_property*(log ODDR(-1) − log DDR(-1))`; SPEED `de_ecm_pac_property`.
  - PAC EXPECTATION: `<backward PAC over: common state + diff(log(DE_HH_C_ODDR)) + DE_H_Q_YER400>`
- TARGET `log(DE_HH_C_ODDR) = c + crisis-dummy + log(DE_HH_GOSMIN) - log(DE_HH_COD) + trend + res` (real dividends track real corporate operating surplus).
- IDENTITY `DE_HH_GOS = de_beta_hh_gos_de_skhr_de_hh_ihd*DE_SKHR*DE_HH_IHD + de_beta_hh_gos_de_s_rppd_de_yen*(DE_S_RPPD-1)*DE_YEN + de_beta_hh_gos_trend*DE_YEN*DE_TTREND + res` (household GOS from imputed-rent / housing valuation).
- IDENTITY `DE_HH_GOSMIN = DE_HH_GOS + DE_MIN`.
- IDENTITY `DE_HH_B_IRN = DE_YEN*β1 + DE_YEN*trend*β2 + crisis term + β*DE_YEN*lag-ratio + β*DE_YEN*0.01*DE_S_RW_NFAN(-1) + β*U2_STN*DE_YEN + β*DE_YEN*(DE_HH_L_IHN-DE_HH_L_DEP) + res` (net interest income scaled by nominal GDP; loads NFA, policy rate, mortgage-minus-deposit spread).
- AR growth `DE_HH_B_OPPN = ((1+infl)(1+pop)(1+tfp))^0.25 * lag + res` (other property income grows at nominal trend).
- IDENTITY `log(DE_HH_DIRP) = log(DE_HH_DINP) - log(DE_HH_COD)`; `DE_HH_DINP = DE_HH_C_DDN + DE_HH_GOS + DE_HH_B_IRN + DE_HH_B_OPPN - (1-S_SCNL-S_SCNT)*DE_HH_B_SCN - (1-S_DTNL-S_DTNT)*DE_HH_DTN` (nominal property disposable income build-up).
- IDENTITY `DE_HH_C_DDN = DE_HH_C_DDR*DE_HH_COD`; `DE_G_HH_S_DIRP = 100*(DE_HH_DIRP/DE_HH_DIR/DE_H_HH_S_DIRP - 1)`.
- TREND `DE_H_HH_S_DIRP = lag + 0.05*(DE_HH_DIRP/DE_HH_DIR - lag) + res`.

## RESIDENTIAL — residential investment (PAC) + user cost + dwellings stock

Decoded: `DE_HH_IHR` (residential investment, real), `DE_HH_OIHR` (target), `DE_HH_IHN/IHD` (nominal/deflator),
`DE_HH_U_IHR2` (user cost of residential investment), `DE_S_RPPD_IHD` (relative house price to residential-inv deflator),
`DE_ES_RPPD_IHD` (smoothed growth of that ratio), `DE_RPPD` (house-price deflator), `DE_YER` (real GDP),
`DE_LRN` (business lending rate), `DE_EHIC` (inflation exp.), `DE_H_Q_YER400` (annualised potential growth), `DE_TTREND`.

- **PAC residential investment** `diff(log(DE_HH_IHR)) = de_ecm_pac_residential*(log(DE_HH_OIHR(-1))-log(DE_HH_IHR(-1))) + lags(L1,L2,L3) + PAC_PE + growth-neutrality + res`
  - TARGET `DE_HH_OIHR`; COINT `de_ecm_pac_residential*(log OIHR(-1) − log IHR(-1))`; SPEED `de_ecm_pac_residential`.
  - PAC EXPECTATION: `<backward PAC over: common state + diff(log(DE_HH_OIHR)) + DE_H_Q_YER400>`
- TARGET `log(DE_HH_OIHR) = res + c + trend + de_beta_residential_de_yer*log(DE_YER) + de_beta_residential_de_hh_u_ihr2*log(DE_HH_U_IHR2) + de_beta_residential_de_s_rppd_ihd*log(DE_S_RPPD_IHD)` (target residential inv from output, user cost, relative house price).
- IDENTITY `DE_S_RPPD_IHD = DE_RPPD/DE_HH_IHD`; `DE_Q_S_RPPD_IHD = diff(log(DE_S_RPPD_IHD))*100`; smoother `DE_ES_RPPD_IHD = 0.875*lag + 0.125*DE_Q_S_RPPD_IHD`.
- IDENTITY `DE_HH_U_IHR2 = 400*(0.034 + DE_LRN/400 - DE_EHIC/400 - DE_ES_RPPD_IHD/100)` (user cost = premium + loan rate − inflation − expected capital gain).
- IDENTITY `DE_HH_S_IHD = DE_HH_IHN/DE_HH_IHR/DE_HH_COD`; `DE_HH_IHN = DE_HH_IHD*DE_HH_IHR`.

## TRADE — exports, imports (total + intra/extra euro area), deflators, foreign prices

Decoded — volumes: `DE_XTR` (total exports real), `DE_XXR` (extra-EA exports real), `DE_XNR` (intra-EA, = XTR−XXR),
`DE_MTR` (total imports real), `DE_MXR` (extra-EA imports real), `DE_MNR` (intra-EA, = MTR−MXR). Deflators: `DE_XTD/XXD/XND`
(export deflators total/extra/intra), `DE_MTD/MXD/MND` (import deflators), `DE_MEED` (import deflator ex energy),
`DE_MED` (energy import deflator = 0.8·oil + 0.2·commodity). Targets ("O*"): `DE_OMTR, DE_OMEED, DE_OMXR, DE_OMXD, DE_OXTR,
DE_OXTD, DE_OXXR, DE_OXXD`. Foreign/demand: `DE_WDR` (world demand), `DE_WDREX` (extra-EA world demand, exo),
`DE_WER/WEREX` (domestic absorption = import-demand indicator), `DE_CXD/CXDEX` (competitors' export prices),
`DE_CMD/CMDEX` (competitors' import prices), `DE_CXEDEX` (competitors' export prices in their currency, exo),
`DE_EENX` (nominal effective FX, export side, exo), `U2_EXR` (USD rate), `DE_POU` (oil price, exo), `U2_PCU` (commodity price, exo),
`DE_H_Q_YER` (potential growth), `DE_TREND_*_AUX` (volume/deflator trends, exo), `DE_TTREND`.

- **ECM import deflator ex-energy** `diff(log(DE_MEED)) = DE_EHIC/400 + c + de_meed_ecm*(log(DE_MEED(-1))-log(DE_OMEED(-1))) + de_meed_de_cmd*(diff(log(DE_CMD))-DE_EHIC/400) + de_meed_de_yed*(diff(log(DE_YED))-DE_EHIC/400) + trend + res` (TARGET `DE_OMEED`; driven by competitors' import prices & GDP deflator).
- IDENTITY `log(DE_MTD) = (1-de_s_mtd_med)*log(DE_MEED) + de_s_mtd_med*(log(DE_MED)-log(U2_EXR)) + res` (total import deflator = ex-energy + energy share).
- **ECM total imports real** `diff(log(DE_MTR)) = c + DE_H_Q_YER/100 + TREND_AUX + de_mtr_ecm*(log(DE_MTR(-1))-log(DE_OMTR(-1))) + de_mtr_de_wer*(diff(log(DE_WER))-DE_H_Q_YER/100) + de_mtr_de_mtd*diff(log(DE_MEED)) + res` (TARGET `DE_OMTR`; driven by domestic absorption `DE_WER` & import prices).
- **ECM total exports real** `diff(log(DE_XTR)) = c + DE_H_Q_YER/100 + TREND_AUX + de_xtr_ecm*(log(DE_XTR(-1))-log(DE_OXTR(-1))) + de_xtr_de_wdr*diff(log(DE_WDR)-DE_H_Q_YER/100) + de_xtr_de_xtd*diff(log(DE_XTD/DE_CXD)) + res` (TARGET `DE_OXTR`; driven by world demand `DE_WDR` & relative export price vs competitors).
- Parallel ECMs (TARGET in parentheses): extra-EA imports deflator `DE_MXD` (`DE_OMXD`), extra-EA imports real `DE_MXR` (`DE_OMXR`), total export deflator `DE_XTD` (`DE_OXTD`), extra-EA export deflator `DE_XXD` (`DE_OXXD`), extra-EA exports real `DE_XXR` (`DE_OXXR`) — all `diff(log) = ecm*(log(-1)-log(O(-1))) + competitor/FX/world-demand drivers + trend + res`.
- TARGET defs ("O*"): each `log(O*) = log(foreign anchor) + c + β*(relative-price term) + trend + res` — e.g. `log(DE_OMTR) = log(DE_WER) + c + de_omtr_de_mtd*(log MEED − log YED) + trend`; `log(DE_OXTR) = log(DE_WDR) + c + de_oxtr_de_xtd_cxd*(log XTD − log CXD) + trend`; similar for OMEED, OXTD, OXXR, OXXD, OMXR, OMXD.
- ABSORPTION `DE_WER = de_s_c_wer*DE_HH_COR + de_s_g_wer*DE_GO_COR + de_s_i_wer*DE_ITR + de_s_x_wer*DE_XTR` (import-demand indicator = weighted final demand); `DE_WEREX` same but with extra-EA exports `DE_XXR`.
- FOREIGN-PRICE IDENTITIES: `log(DE_CXDEX) = log(DE_CXEDEX) + log(DE_EENX)` (competitors' export prices in domestic currency); `log(DE_CMDEX) = log(DE_CXEDEX) + log(DE_EENX) + res`; `log(DE_MED) = 0.8*log(DE_POU) + 0.2*log(U2_PCU)` (energy import deflator = 80% oil + 20% commodity).
- NOMINAL & NET TRADE IDENTITIES: `DE_MTN = DE_MTD*DE_MTR`; `DE_XTN = DE_XTR*DE_XTD`; `DE_XXN = DE_XXR*DE_XXD`; `DE_MXN = DE_MXD*DE_MXR`; `DE_XNN = DE_XTN-DE_XXN` (intra-EA exports nominal); `DE_MNN = DE_MTN-DE_MXN`; `DE_XNR = DE_XTR-DE_XXR`; `DE_XND = DE_XNN/DE_XNR`; `DE_MNR = DE_MTR-DE_MXR`; `DE_MND = DE_MNN/DE_MNR`.
- WORLD-DEMAND / COMPETITOR-PRICE blends: `DE_WDR = (1-de_wdrin)*DE_WDREX + de_wdrin*DE_WDRIN + res`; `DE_CXD = (1-de_cxdin)*DE_CXDEX + de_cxdin*DE_CXDIN + res`; `DE_CMD` analogous (intra/extra blend).

## WAGE — compensation per employee (gap + target) and wage-inflation aggregates

Decoded: `DE_C_CER` (real compensation per employee), `DE_C_CER_TAR` (its target), `DE_C_CEN` (nominal comp per employee),
`DE_G_C_CER` (compensation gap), `DE_G_C_CER_VE` (its VAR-expectation), `DE_T_G_C_CER` (trend gap, exo),
`DE_E_G_C_CER` (expected gap, exo), `DE_C_WAN/WAR` (nominal/real comp ex social contributions), `DE_WAN` (total comp ex SSC),
`DE_C_GO_BU_SCN` (employers' social contributions), `DE_GO_BU_R_SCN` (SSC rate, exo), `DE_A_C_CEN/CER/WAN` (annual growth rates),
`DE_EHIC` (inflation exp.), `DE_G_A_YED` (inflation gap), `DE_G_R_LUN` (unemployment gap), `DE_T_YER, DE_T_LNN` (potential output/employment),
`DE_YED, DE_HH_COD` (GDP/consumption deflators), `u2_annual_inflation_rate`, `DE_TTREND`.

- VAR-EXPECTATION `DE_G_C_CER_VE = <VAR-expectation over: common state + DE_E_G_C_CER + DE_T_G_C_CER>` (forecast of the comp gap).
- **WAGE PHILLIPS (comp gap)** `DE_G_C_CER = (0.4112*DE_G_C_CER_VE + 0.3*DE_G_C_CER(-1) + 0.1609*(DE_EHIC-infl) - 0.5523*DE_G_A_YED + 0.3913*DE_G_A_YED(-1))/1.1234 - 0.0921*DE_G_R_LUN(-1) + res`
  → comp-per-employee gap = forward expectation + persistence + inflation-expectation surprise + inflation gap (current & lag) − **unemployment-gap (slack) term** (the wage-Phillips slack coefficient; cf. AUSPAC kappa_w).
- TARGET `log(DE_C_CER_TAR) = trend + c + log(DE_T_YER) - log(DE_T_LNN) + log(DE_YED) - log(DE_HH_COD) + res` (target real wage = trend labour productivity × relative GDP/consumption price).
- IDENTITY `log(DE_C_CER) = DE_G_C_CER/100 + log(DE_C_CER_TAR)` (actual real wage = target × gap).
- IDENTITIES: `log(DE_C_CEN) = log(DE_C_CER)+log(DE_HH_COD)` (nominal comp per head); `DE_C_WAR = DE_C_CER - DE_C_GO_BU_SCN/DE_HH_COD` (real wage ex SSC); `log(DE_C_WAN) = log(DE_HH_COD)+log(DE_C_WAR)`; `log(DE_WAN) = log(DE_C_WAN)+log(DE_LEN)`; `DE_C_GO_BU_SCN = DE_GO_BU_R_SCN*DE_C_CEN`.
- ANNUAL-GROWTH transforms: `DE_A_C_CEN`, `DE_A_C_CER`, `DE_A_C_WAN`, `DE_A_C_CER_TAR` (each `100*((ratio)^4-1)`); `DE_T_A_C_CEN = 100*(exp(4*(DE_H_Q_YER/100 - diff(log DE_TAU)))-1) + DE_EHIC` (trend nominal wage growth).

## WAPRO — wage/price block: GDP-deflator inflation, inflation expectations & anchor

Decoded: `DE_YED` (GDP deflator), `DE_A_YED` (annual GDP-deflator inflation), `DE_A_YED_VE` (its VAR-expectation),
`DE_A_YED_TAR` (inflation target/anchor), `DE_A4_YED` (annualised quarterly), `DE_G_A_YED` (inflation gap),
`DE_EHIC` (perceived inflation expectations), `DE_MED` (energy import deflator), `DE_G_C_CER` (wage gap), `DE_G_YER` (output gap),
`DE_GO_R_TIN_YED` (fiscal/indirect-tax measure for GDP deflator, exo), `u2_annual_inflation_rate`.

- IDENTITY `log(DE_YED) = log(DE_YED(-1)) + log((1+DE_A_YED/100)^0.25)` (GDP deflator from annual inflation).
- VAR-EXPECTATION `DE_A_YED_VE = <VAR-expectation over: DE_A_YED, DE_G_YER, U2_ESTN, DE_EHIC, DE_G_EYER, U2_STN (and lags)>`.
- **GDP-DEFLATOR PHILLIPS** `DE_A_YED = (0.3873*DE_A_YED(-1) + 0.6295*DE_A_YED_VE + 0.000625*Σ(8 lags of annualised energy-import inflation 100*((MED/MED(-1))^4-1)) + 0.2269*DE_EHIC + 0.1214*(DE_G_C_CER + 0.4286*DE_G_YER))/1.2443 + 0.4*(ΔGO_R_TIN_YED*400 - 154.908*ΔGO_R_TIN_YED(-1)) + res`
  → GDP-deflator inflation = persistence + forward expectation + energy import-price pass-through + inflation expectations + marginal-cost term (wage gap + output gap) + fiscal/indirect-tax term.
- INFLATION EXPECTATIONS `DE_EHIC = 0.75*DE_EHIC(-1) + 0.25*(0.4*DE_A_YED(-1) + 0.60*DE_A_YED_TAR(-1)) + res` (adaptive: 75% inertia + 25% weighted recent inflation & anchor).
- IDENTITY `DE_A4_YED = 100*(DE_YED/DE_YED(-4)-1)` (4-quarter inflation); `DE_G_A_YED = DE_A_YED - DE_A_YED_TAR` (inflation gap).
- ANCHOR `DE_A_YED_TAR = 0.9596*DE_A_YED_TAR(-1) + 0.0404*u2_annual_inflation_rate` (slow mean-reversion to EA target).

## WEALTH — household balance sheet: total / financial / housing wealth & flows

Decoded: `DE_HH_TWN/TWR` (total wealth nominal/real), `DE_HH_FWN` (financial wealth nominal), `DE_HWN` (housing wealth nominal, net),
`DE_HH_GSN` (gross savings), `DE_HH_DIN` (nominal disposable income), `DE_HH_CON` (nominal consumption),
`DE_HH_B_APN` (net pension-entitlement adjustment), `DE_HH_B_KTN` (net capital transfers), `DE_HH_B9N` (net lending to household),
`DE_HH_KFN/KFNPN` (gross capital formation / + non-produced), `DE_HH_ITN` (household fixed investment), `DE_HH_IVN` (household inventories),
`DE_HH_NPN` (acquisitions less disposals of non-produced assets), `DE_HH_CFKN` (consumption of fixed capital / depreciation),
`DE_HH_D_IHN` (depreciation rate), `DE_RPPD` (house-price deflator), `DE_HH_IHN` (residential inv nominal),
`DE_YRB_10Y, DE_CB, DE_COE` (bond/corp-bond/equity returns), `DE_HH_COD` (consumption deflator).

- IDENTITY `DE_HH_GSN = DE_HH_DIN + DE_HH_B_APN - DE_HH_CON` (gross savings = disposable income + pension adj − consumption).
- IDENTITY `DE_HH_KFN = DE_HH_ITN + DE_HH_IVN`; `DE_HH_KFNPN = DE_HH_KFN + DE_HH_NPN` (gross capital formation; + non-produced).
- IDENTITY `DE_HH_B9N = DE_HH_GSN + DE_HH_B_KTN - DE_HH_KFNPN` (net lending = savings + capital transfers − capital formation).
- IDENTITY `DE_HH_CFKN = DE_HWN(-1)*DE_HH_D_IHN` (depreciation on housing wealth).
- **TOTAL WEALTH** `DE_HH_TWN = DE_HH_FWN + DE_HWN`; `DE_HH_TWR = DE_HH_TWN/DE_HH_COD` (real total wealth → feeds CONSUMPTION target).
- **HOUSING WEALTH** `DE_HWN = DE_HWN(-1)*DE_RPPD/DE_RPPD(-1) + DE_HH_IHN - DE_HH_CFKN + res` (revalued by house-price change + net residential investment − depreciation).
- **FINANCIAL WEALTH** `DE_HH_FWN = DE_HH_FWN(-1)*(0.5930 + 0.0666*DE_YRB_10Y(-1)/DE_YRB_10Y + 0.1622*DE_CB(-1)/DE_CB + 0.1782*DE_COE(-1)/DE_COE) + DE_HH_B9N + res` (revalued by bond/corp-bond/equity return ratios + net lending).
- AR growth (`x = ((1+infl)(1+pop)(1+tfp))^0.25 * lag + res`): `DE_HH_B_APN`, `DE_HH_B_KTN`, `DE_HH_NPN` (nominal-trend growers).
- RW `DE_HH_IVN = lag*DE_IVN/DE_IVN(-1) + res`; `log(DE_HH_ITN) = log(lag) + diff(log(DE_HH_IHN)) + res`.
- AR `DE_HH_D_IHN = (1-l1)*lr + l1*lag + res` (depreciation rate).

---

## Cross-cutting structural notes (for AUSPAC comparison)

1. **Bottom-up Divisia GDP** (CLOSURE `diff(log(DE_YER))`) = nominal-share-weighted sum of demand-component growth; inventories are the **nominal expenditure residual** (`DE_IVN`). This is the canonical ECB-MC aggregation AUSPAC is migrating toward (vs AUSPAC's inverted production/demand-hybrid).
2. **Output gap is an identity** `DE_G_YER = 100*(log YER − log T_YER)` against a Cobb-Douglas potential (PRODUCTION). No residual gap.
3. **PAC blocks** (Business, Consumption, Houseprice, Labour, Property-income, Residential) all share the FRB/US-style structure: `Δlog(x) = γ·[ecm·(log target(−1) − log x(−1)) + own lags + backward-PAC expectation + growth-neutrality] + (off-PAC accelerator/income term)`. The PAC expectation is a **backward companion VAR** over the common forcing state plus the block's own target growth — NO forward leads (consistent with AUSPAC's VAR-prod default; cf. `reference_ecbmc_appendixE_no_leads`).
4. **Wage & GDP-deflator Phillips** (WAGE `DE_G_C_CER`, WAPRO `DE_A_YED`) carry **explicit slack terms** (unemployment gap −0.092; output gap via marginal cost). The wage equation's slack coefficient is the analogue of AUSPAC's data-driven `kappa_w` fix.
5. **Consumption target** anchors on **real total wealth** `DE_HH_TWR` (housing + financial), with permanent-income deviations — the structural template for AUSPAC's wealth→consumption leg.
6. **Financial side** is rich: full term structure (`U2_OIS_10Y = expected short + term premium`), country premium driven by debt/deficit/GDP-volatility, retail-rate pass-through with spreads, and a wealth-revaluation loop. AUSPAC's term-premium / country-premium / NFA-revaluation legs map here.
7. **NFA** is a genuine stock-flow accumulator (`DE_NFAN = TB/GDP + revaluation`), with asset/liability returns tied to US vs domestic long rates — the SFC external loop AUSPAC keeps data-gated (`kappa_nfa=0`).
