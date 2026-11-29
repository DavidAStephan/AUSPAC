[name='AU_YER', type='longrun']
AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IB_AG + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER + AU_C_RDEV;   // + AU_IV_L at ladder row 1.2b (production's ln_Q carries iv_gap, au_pac.mod:2552)

[name='AU_ABS', type='longrun']
AU_ABS = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IB_AG + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_ABS + AU_C_RDEV;   // stockbuilding is domestic absorption too (row 1.2b); ROW MC6c (2026-11-29, review finding F10 item 5, register 1.-1222): rent consumption of the dwelling shock is absorption (AU_YER carries it), so AU_ABS = AU_YER - AU_X + AU_M holds in a dwelling-shock arm. Reporting only: no equation reads AU_ABS; AU_C_RDEV is zero on history

[name='AU_Y_GAP', type='longrun']
AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;

[name='AU_PCOM_AUD_L']
AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W;   // R368 (register §1.-1059): the A$ price at the TOTAL real rate, the wedge net of AU_S_BAR; ROW SP.H5 (R279, register §1.-920): the REAL A$ commodity price, read by the A$ income objects

[name='AU_PCOM_AUD_BAR']
AU_PCOM_AUD_BAR = AU_PCOM_BAR + AU_S_BAR/100 + AU_XUSD_W;   // ROW SP.H5: its equilibrium counterpart at the FEER, read by the NFA anchor

[name='AU_PCOM_AUD_EQ']
AU_PCOM_AUD_EQ = AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W;   // ROW SP.H5R (R288, register §1.-924): the A$ price at the EQUILIBRIUM real rate, read by the ACCUMULATING income objects

[name='AU_COE', type='longrun']
AU_COE = AU_W*(AU_N_M*AU_ESH_M + AU_N_NMK*AU_ESH_NMK + AU_N_AG*AU_ESH_AG + AU_N_MKT*AU_ESH_MKT) + res_AU_COE;   // ROW SP.H7 (R277, register §1.-915): AU_W is COE per EMPLOYEE; the AU_ESH_* are the sectors' national-accounts employee shares (LFS, exogenous, held at launch); superseded 2026-10-18: AU_W * AU_N (no square brackets in an .inc line: aggregate() reads them as a tag)

[name='AU_HH_DIR', type='longrun']
AU_HH_DIR = AU_COE / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) + res_AU_HH_DIR;   // ROW IG7a (register 1.-568): deflated by the CONSUMPTION DEFLATOR (ruling 1.-557(3)), not the CPI

[name='AU_Q_M', type='longrun']
AU_Q_M = exp(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND) + AU_QM_GAP + AU_QADJ_M);   // STAGE M1 (2026-09-21, register 1.-510): THE MULTI-INDUSTRY LAYER, REAL SIDE -- five sector VA LEVELS ($bn chain volume, AU_YER's units) + the wedge to GDP; EXACT, RESIDUAL-FREE. SUPERSEDED: this line once said the five levels were read by nothing, which STAGES M3/M4 made false LATER THE SAME DAY and which stood until 2026-09-22 (register 1.-520). AU_Q_M, AU_Q_NMK and AU_Q_AG are each read by a LIVE employment leaf (AU_NLEAF_M / _NMK / _AG in supply.mod), feeding AU_N_LEVEL_AGG and thence AU_U_GAP at au_nsec = 1; AU_Q_NM and AU_Q_DW are read by the nominal layer and the wedge. The guard that should have caught it now reads .inc files and the reader graph (Check T CLASS R). WARNING TO THE NEXT EDITOR: square brackets are ILLEGAL on a model.inc line -- aggregate() reads them as an equation tag. AU_QADJ_* = exogenous log add-factors carrying ABS 5206 T6 on history, HELD at launch on the projection. | mining: the CAPITAL leg of capacity (AU_QNM_CYC + its trend) + the EFFECTIVE-LABOUR leg at 1-kappa_qk_m (production ln_QN_m :2457-2462; the same leg ROW N1.10 put in the export target -- MEASURED without it: mining +0.50 for a +1 % productivity shock) + the mining gap

[name='AU_Q_NM', type='longrun']
AU_Q_NM = AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG;   // ROW IG2 (register 1.-539): non-mining MARKET GVA IS THE DEMAND RESIDUAL (P-8, PEER-A sfsup made single-sector). With AU_SD exogenous and ZERO on the projection, GDP(E) = sum GVA + TLS holds EXACTLY in every simulation (the principal's invariant, register 1.-527). History: AU_SD is the ABS discrepancy, so this reproduces the ABS market series. AU_SD is EXOGENOUS since IG2 -- its equation AU_SD = AU_Q_WEDGE - AU_TLS is SUPERSEDED and now holds by construction. SUPERSEDED here: exp(AU_QN_NM_L + AU_YHAT_NM_DEM/au_w_qn_nm + AU_QADJ_NM), which made market GVA the accumulator's and let every unmatched expenditure dollar leak into the discrepancy

[name='AU_YHAT_NM_DEM', type='longrun']
AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM);   // ROW IG2: the MARKET DEMAND GAP, DERIVED from the residual -- market GVA against its CES potential, in GDP-weighted units (fraction class). Its 16 readers read it as a gap, as before. Lives HERE, not in supply.mod, because build_sector_layer.m derives AU_QADJ_NM's history FROM this gap's history after every block has run; supply.mod keeps the accumulator form as the HISTORY LAW. On history the two agree exactly, by AU_QADJ_NM's construction. The launch discrepancy and MUP, the calibrated market-potential scalar, reach this equation through AU_QADJ_NM's projection in auspac_baseline.m

[name='AU_Q_NMK', type='longrun']
AU_Q_NMK = exp(AU_Q_NMK_L + AU_QADJ_NMK);   // non-market (O+P+Q): the level the fiscal block already carries (production ln_Q_nmk, :2497)

[name='AU_Q_DW', type='longrun']
AU_Q_DW = exp(au_kappa_qh*AU_KDW_L(-1) + (1-au_kappa_qh)*AU_ELS_L + AU_YHAT_DW_GAP + AU_QADJ_DW);   // dwellings: production ln_QN_dw (:2520) with AU_ELS_L for the refused ln_Leff_cyc, + the dwelling gap (:2544)

[name='AU_Q_AG', type='longrun']
AU_Q_AG = exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG);   // agriculture: labour-supply capacity + the farm gap (production ln_Q_ag, :2512)

[name='AU_Q_WEDGE', type='longrun']
AU_Q_WEDGE = AU_YER - AU_Q_M - AU_Q_NM - AU_Q_NMK - AU_Q_DW - AU_Q_AG;   // GDP - GVA: taxes less subsidies on products + the statistical discrepancy. Adding-up is EXACT by construction; Check SEC watches its SHARE.

[name='AU_PTREND_L', type='longrun']
AU_PTREND_L = AU_PTREND_L(-1) + au_piss_au + AU_PITAR_DEV;   // STAGE M2 (2026-09-21, register 1.-511): THE EXACT NOMINAL LAYER, inert. The cumulated inflation TARGET (percent): what turns a gap-form price level into an absolute one

[name='AU_VN_M', type='longrun']
AU_VN_M = AU_Q_M*exp((AU_P_QM_L + AU_PTREND_L + AU_PADJ_M)/100);   // mining nominal VA: volume x the ABSOLUTE mining VA deflator (AU_P_QM_L is gap form, vs steady inflation), re-based to the ABS reference year

[name='AU_VN_NM_H', type='longrun']
AU_VN_NM_H = AU_Q_NM*exp((AU_P_QNM_L + AU_PADJ_NM)/100);   // market nominal VA at the host price (AU_P_QNM_L is already absolute)

[name='AU_VN_NM', type='longrun']
AU_VN_NM = AU_YEN*(1 - AU_SDN_S) - AU_VN_M - AU_VN_NMK - AU_VN_DW - AU_VN_AG - AU_TLS_N;   // ROW IOC2 (R397): nominal market VA is the residual of nominal GDP, as AU_Q_NM is of real GDP (P-8); the timing gap between VA and expenditure prices lands on the market margin

[name='AU_MARGIN_NM', type='longrun']
AU_MARGIN_NM = 100*(AU_VN_NM/AU_VN_NM_H - 1);   // ROW IOC2: the market margin, % of market VA at the host price; 0 on the no-shock path

[name='AU_VN_NMK', type='longrun']
AU_VN_NMK = AU_Q_NMK*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100);   // non-market nominal VA (AU_P_QG_L is net of the anchor)

[name='AU_VN_DW', type='longrun']
AU_VN_DW = AU_Q_DW*exp((AU_P_QDW_LEVEL + AU_PTREND_L + AU_PADJ_DW)/100);   // dwellings nominal VA (rents are gap form vs the ANCHOR); ROW DV: on the target path, AU_PADJ_DW carries AU_P_STAR_L on history

[name='AU_VN_AG', type='longrun']
AU_VN_AG = AU_Q_AG*exp(((1 - au_w_ag_x)*AU_P_QNM_L + au_w_ag_x*(AU_P_XAG_L + AU_P_STAR_L) + AU_PADJ_AG)/100);   // REVIEW ROW 1.6 (register §1.-1169): the reference price is 0.70 farm export deflator + 0.30 market VA price; SUPERSEDED: the market price alone.   // ROW SP.H2b: farm nominal VA at the market price plus a time-varying add-factor = the farm deflator on history, held on the projection

[name='AU_GVAN', type='longrun']
AU_GVAN = AU_VN_M + AU_VN_NM + AU_VN_NMK + AU_VN_DW + AU_VN_AG;   // nominal gross value added

[name='AU_PGVA', type='longrun']
AU_PGVA = AU_GVAN/(AU_YER - AU_Q_WEDGE);   // the IMPLICIT GVA deflator (index, 1 in the ABS reference year): nominal / real, an identity

[name='AU_SH_M', type='longrun']
AU_SH_M = AU_VN_M/AU_GVAN;   // current-weighted nominal VA shares; the five sum to 1 EXACTLY (production's first-order share deviations close only up to sd_gap + a price wedge)

[name='AU_SH_NM', type='longrun']
AU_SH_NM = AU_VN_NM/AU_GVAN;

[name='AU_SH_NMK', type='longrun']
AU_SH_NMK = AU_VN_NMK/AU_GVAN;

[name='AU_SH_DW', type='longrun']
AU_SH_DW = AU_VN_DW/AU_GVAN;

[name='AU_SH_AG', type='longrun']
AU_SH_AG = AU_VN_AG/AU_GVAN;

[name='AU_EN_C', type='longrun']
AU_EN_C = AU_HH_COR*exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100);   // nominal expenditure components: volume x the ABSOLUTE deflator (each *_L here is net of the anchor)

[name='AU_EN_IB', type='longrun']
AU_EN_IB = AU_IB*exp((AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100);

[name='AU_EN_IH', type='longrun']
AU_EN_IH = AU_IH*exp((AU_P_IH_L + AU_P_STAR_L + AU_PADJ_IH)/100);

[name='AU_EN_G', type='longrun']
AU_EN_G = AU_G*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_G)/100);   // ROW SP.H3: government consumption at the non-market price plus a time-varying add-factor = the GG FCE IPD on history, held on the projection

[name='AU_EN_IG', type='longrun']
AU_EN_IG = AU_IG*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_IG)/100);   // ROW SP.H3: public investment, the same with the public GFCF IPD on history

[name='AU_EN_X_RES', type='longrun']
AU_EN_X_RES = AU_X_RES*exp((AU_P_XRES_L + AU_P_STAR_L + AU_PADJ_XRES)/100);   // PROGRAMME XD (register §1.-1166): nominal exports BY TYPE at their own deflators; AU_PADJ_X<i> time-varying on history (= the data), held on the projection

[name='AU_EN_X_AG', type='longrun']
AU_EN_X_AG = AU_X_AG*exp((AU_P_XAG_L + AU_P_STAR_L + AU_PADJ_XAG)/100);

[name='AU_EN_X_NR', type='longrun']
AU_EN_X_NR = AU_X_NR*exp((AU_P_XNR_L + AU_P_STAR_L + AU_PADJ_XNR)/100);   // its add-factor also carries the chain non-additivity of the residual volume

[name='AU_EN_X', type='longrun']
AU_EN_X = AU_EN_X_RES + AU_EN_X_AG + AU_EN_X_NR;   // PROGRAMME XD: EXACT nominal additivity; superseded 2026-11-10, PROGRAMME XD: AU_X*exp((AU_P_X_L + AU_P_STAR_L + AU_PADJ_X)/100)

[name='AU_P_X_L']
AU_P_X_L = 100*log(AU_EN_X/AU_X) - AU_P_STAR_L - AU_PADJ_X;   // PROGRAMME XD: the AGGREGATE implicit export deflator (prices.mod's AU_XN_L reads it); the FRACTION log bridged by a visible *100

[name='AU_EN_M', type='longrun']
AU_EN_M = AU_M*exp((AU_P_M_L + AU_P_STAR_L + AU_PADJ_IMP)/100);

[name='AU_YEN', type='longrun']
AU_YEN = (AU_EN_C + AU_EN_IB + AU_EN_IH + AU_EN_G + AU_EN_IG + AU_EN_X - AU_EN_M)*AU_YER/(AU_HH_COR + AU_IB + AU_IH + AU_G + AU_IG + AU_X - AU_M);   // NOMINAL GDP(E): inventories and the unidentified remainder are valued at the identified components' own implicit deflator

[name='AU_PGDP', type='longrun']
AU_PGDP = AU_YEN/AU_YER;   // THE IMPLICIT GDP DEFLATOR = nominal / real (principal's decision 4). AU_PQ, the CPI, stays the behavioural price

[name='AU_SHE_C', type='longrun']
AU_SHE_C = AU_EN_C/AU_YEN;   // nominal expenditure shares of GDP; imports enter the identity with a minus

[name='AU_SHE_IB', type='longrun']
AU_SHE_IB = AU_EN_IB/AU_YEN;

[name='AU_SHE_IH', type='longrun']
AU_SHE_IH = AU_EN_IH/AU_YEN;

[name='AU_SHE_G', type='longrun']
AU_SHE_G = AU_EN_G/AU_YEN;

[name='AU_SHE_IG', type='longrun']
AU_SHE_IG = AU_EN_IG/AU_YEN;

[name='AU_SHE_X', type='longrun']
AU_SHE_X = AU_EN_X/AU_YEN;

[name='AU_SHE_M', type='longrun']
AU_SHE_M = AU_EN_M/AU_YEN;

[name='AU_SHE_REST', type='longrun']
AU_SHE_REST = 1 - AU_SHE_C - AU_SHE_IB - AU_SHE_IH - AU_SHE_G - AU_SHE_IG - AU_SHE_X + AU_SHE_M;   // inventories + the unidentified remainder, so C+IB+IH+G+IG+X-M+REST = 1 EXACTLY

[name='AU_N_M', type='longrun']
AU_N_M = au_share_n_m*exp((AU_NSTAR_L + AU_NSTAR_L(-1) + AU_NSTAR_L(-2) + AU_NSTAR_L(-3))/4 + AU_NLEAF_M);   // sector employment LEVELS (millions, AU_N's units): the sector's share of trend employment, moved by its leaf. REVIEW ROW 3.3 (register 1.-1169, first review L3): the three sector heads read the FOUR-QUARTER AVERAGE of trend heads (build_sector_layer.m builds the leaves on the same average, so each identity holds on history exactly); SUPERSEDED: the same quarter's trend heads, with which 35 per cent of heads jumped with labour supply

[name='AU_N_NMK', type='longrun']
AU_N_NMK = au_share_n_nmk*exp((AU_NSTAR_L + AU_NSTAR_L(-1) + AU_NSTAR_L(-2) + AU_NSTAR_L(-3))/4 + AU_NLEAF_NMK);

[name='AU_N_AG', type='longrun']
AU_N_AG = au_share_n_ag*exp((AU_NSTAR_L + AU_NSTAR_L(-1) + AU_NSTAR_L(-2) + AU_NSTAR_L(-3))/4 + AU_NLEAF_AG);

[name='AU_N_MKT']
AU_N_MKT = AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L);   // ROW SP.H4 (R277, §1.-914): + the market's relative hours per worker (Labour Account, exogenous). ROW SP.C1 (R212, register §1.-805): MARKET HEADS ARE THE RESIDUAL of the hours host and the cyclical hours per worker

[name='AU_HRS_TR_L']
AU_HRS_TR_L = AU_LSUP_L - AU_NSUP_L;   // ROW SP.C1: trend log hours per worker (the CES's own trend)

[name='AU_LSTAR_MKT_L', type='longrun']
AU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L + AU_HMKT_REL_L;   // ROW SP.H4: + relative hours. ROW SP.C1: trend market hours, the hours host's O-target driver

[name='AU_L_TOT']
AU_L_TOT = AU_N*exp(AU_HRS_TR_L + AU_H_GAP);   // ROW SP.C1: total hours worked, all sectors (aggregate hours per worker)

[name='AU_YPH_L']
AU_YPH_L = log(AU_YER) - log(AU_L_TOT);   // ROW SP.C1: GDP per hour worked (log)

[name='AU_N', type='longrun']
AU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG;   // ROW IG5 (register 1.-553): total employment is the SUM of the industries' (P-1): market from its PAC host, the three others from their output-driven leaves

[name='AU_NSTAR_MKT_L', type='longrun']
AU_NSTAR_MKT_L = log(exp(AU_NSTAR_L) - AU_N_M - AU_N_NMK - AU_N_AG);   // ROW IG5 (register 1.-553): labour-supply-consistent MARKET employment (trend employment at the NAIRU less what the output-driven sectors employ) -- the market host's O-target driver, read at a lag

[name='AU_TBN_GDP', type='longrun']
AU_TBN_GDP = 100*(AU_SHE_X - AU_SHE_M);   // production's tbn_gdp (au_pac.mod:2923) in EXACT form: the nominal trade balance, percent of nominal GDP. A SINK.

[name='AU_C_RDEV', type='longrun']
AU_C_RDEV = AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent;   // ROW IGDW (register 1.-552): RENT consumption of the ownership-of-dwellings output the gap SHOCK adds (AU_DWS, 0 on every no-shock path); au_od_rent = OD VA per $ of rent, READ. Not in TLS or imports (their 0.04 per $ lands in the market residual, disclosed)

[name='AU_TLS', type='longrun']
AU_TLS = AU_XR_TLS*(au_tlsp_cnr*(AU_HH_COR - AU_C_RENT_K) + au_tlsp_crent*AU_C_RENT_K + au_tlsp_ibx*AU_IB + au_tlsp_ih*AU_IH + au_tlsp_gc*AU_G + au_tlsp_gi*AU_IG + au_tlsp_x*AU_X + au_tlsp_inv*AU_IV_L);   // ROW IG0 (register 1.-529): TAXES LESS SUBSIDIES ON PRODUCTS, IO-weighted on final demand (PEER-A gits = xrgits*egits). au_tlsp_* are PURCHASERS'-price net product-tax contents per $ of each leg, DERIVED from ABS 5209 by data/build_io_bridge.m (direct taxes on the final product + taxes on intermediates in its chain; the seven legs add to GDP - GVA exactly) and written into this block's parameter files by build_sector_layer.m from tls_weights.m. NOT the basic-price tax_* rows, which omit GST. AU_XR_TLS is exogenous: history carries ABS 5206 taxes less subsidies (chain volume) exactly, the projection holds it at launch. AU_REST_DEM carries no tax content (not an I-O final-demand category).

[name='AU_SD_GDP', type='longrun']
AU_SD_GDP = 100*AU_SD/AU_YER;   // the discrepancy in PERCENT of GDP: the fraction AU_SD/AU_YER bridged by a VISIBLE *100. Read by lr_probe as a REPORT row in all three regimes

[name='AU_TLS_N', type='longrun']
AU_TLS_N = AU_XR_TLS*((au_tlsp_cnr + (au_tlsp_crent - au_tlsp_cnr)*AU_C_RENT_K/AU_HH_COR)*AU_EN_C + au_tlsp_ibx*AU_EN_IB + au_tlsp_ih*AU_EN_IH + au_tlsp_gc*AU_EN_G + au_tlsp_gi*AU_EN_IG + au_tlsp_x*AU_EN_X + au_tlsp_inv*AU_IV_L*AU_PGDP) + AU_TAU_GST_GAP*AU_EN_C;   // ROW AU2.F2 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): product taxes read the GST gap (a FRACTION, row FC3) on nominal consumption, so a GST change is booked as the tax it is and not as market surplus (AU_VN_NM is the residual of AU_YEN); AU_XR_TLS and the real AU_TLS are unchanged. NOMINAL taxes less subsidies, the same weights on nominal expenditure (ROW IS7: nominal consumption split by the REAL rent share, AUSPAC carries no nominal rent) (inventories at the GDP deflator, as AU_YEN values them)

[name='AU_SD_N', type='longrun']
AU_SD_N = AU_YEN - AU_GVAN - AU_TLS_N;   // the NOMINAL discrepancy. ROW IOC2 (R397): = AU_SDN_S*AU_YEN by construction, so a shock cannot move its share (Check IOA S5); history keeps the data

[name='AU_COE_M', type='longrun']
AU_COE_M = AU_W*AU_N_M*AU_ESH_M;   // ROW SP.H7: x the sector's employee share. THE INCOME SIDE: compensation of employees by sector at the AGGREGATE wage -- no sector wage LEVEL exists in the auspac (disclosed). Dwellings employ nobody (ownership of dwellings, goal G7), so there is no AU_COE_DW

[name='AU_COE_NMK', type='longrun']
AU_COE_NMK = AU_W*AU_N_NMK*AU_ESH_NMK;   // ROW SP.H7

[name='AU_COE_AG', type='longrun']
AU_COE_AG = AU_W*AU_N_AG*AU_ESH_AG;   // ROW SP.H7

[name='AU_COE_MKT', type='longrun']
AU_COE_MKT = AU_W*AU_N_MKT*AU_ESH_MKT;   // the four add to AU_COE less its residual exactly (ROW SP.H7; ROW IG5)

[name='AU_GOS_M', type='longrun']
AU_GOS_M = AU_VN_M - AU_COE_M;   // gross operating surplus + mixed income + net other taxes on production, by sector: basic-price VA less compensation

[name='AU_GOS_NM', type='longrun']
AU_GOS_NM = AU_VN_NM - AU_COE_MKT;

[name='AU_GOS_NMK', type='longrun']
AU_GOS_NMK = AU_VN_NMK - AU_COE_NMK;

[name='AU_GOS_AG', type='longrun']
AU_GOS_AG = AU_VN_AG - AU_COE_AG;

[name='AU_GOS_DIST', type='longrun']
AU_GOS_DIST = AU_GOS_NM + AU_GOS_AG + (1 - au_phi_fo)*AU_GOS_M;   // ROW IG7c2 (register 1.-575): the operating surplus distributable to resident households -- market, farm and the domestically owned mining share. Non-market GOS goes to government and dwellings GOS is imputed rent, a separate household line

[name='AU_VA_DIST', type='longrun']
AU_VA_DIST = AU_VN_NM + AU_VN_AG + (1 - au_phi_fo)*AU_VN_M;   // ROW IG7c2 (register 1.-575): the matching distributable nominal VALUE ADDED, strictly positive

[name='AU_SH_DIST', type='longrun']
AU_SH_DIST = AU_GOS_DIST / AU_VA_DIST;   // ROW IG7c2 (register 1.-575): its profit share

[name='AU_PROPN', type='longrun']
AU_PROPN = exp(AU_PROPADJ + (AU_SH_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST;   // ROW IG7c2 (register 1.-575): household property income receivable, nominal -- to first order the distributed share of GOS, on a base that cannot reach zero, the ABS series on history

[name='AU_PROP_HR', type='longrun']
AU_PROP_HR = AU_PROPN / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100);   // ROW IG7c2 (register 1.-575): at consumption prices (IG7a's deflator)

[name='AU_GDPI_N', type='longrun']
AU_GDPI_N = AU_COE_M + AU_COE_NMK + AU_COE_AG + AU_COE_MKT + AU_GOS_M + AU_GOS_NM + AU_GOS_NMK + AU_VN_DW + AU_GOS_AG + AU_TLS_N;   // NOMINAL GDP(I): every dollar of VA assigned to labour or capital, plus product taxes. AU_VN_DW enters whole: dwellings VA is all operating surplus. GDP(I) = GDP(E) - AU_SD_N by construction; the sector probe checks that identity. Its behavioural consumers are row IG7's
