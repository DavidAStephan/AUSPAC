<!-- model-sha1: 2ef81f8c041234f1c1a64baea6ea997fca2238c2 | repo-head: efa19e3 | flags:  | written: 2026-10-18 -->
# SCOPING SP.H2/H3 — the deflator histories and the nominal layer on actual data (audit H2/H3; principal R277 under R272)

Written 2026-10-18. The inventory below was compiled by a read-only search over the code (every claim cites file:line; [unverified] where it could not be
checked) and is the input to the preregs; nothing here is a measurement of the model's behaviour.

## What the inventory found (headline)
- Every expenditure and sector deflator except the CPI (AU_PQ), the market VA price (AU_PQ_NM, SP.P3) and the consumption price LEVEL (AU_PADJ_C is a
  time-varying add-factor that makes C's level the HFCE IPD) is the model's own law run on history, mostly with a zero residual (prices.m; "NO DATA" comments at
  prices.m:324, :410-412, :529-535, :952, :1092).
- The matching ABS series exist: 5206 Table 5 IPDs in `data/abs_rba/abs_5206_ipd.xlsx` (A2303710J business investment, A2303713R dwellings, A2303728F exports,
  A2303729J imports, A2303939F GG FCE, A2303723V/A2303724W public GFCF, A2303730T GDP), several also in `data/model_data_quarterly.csv`; 6457 MPI fuels 6013004;
  6401 food 20001 and energy components; the SP.P1d industry deflators `defl_mining`, `defl_nonmarket`, `defl_dwellings`, `defl_agriculture` (unread by auspac).
- Principal's decision 2 (2026-09-21, register §1.-509; WORKFLOW_MULTI_INDUSTRY_LAYER.md:60-65) made SECTOR VA prices model laws because quarterly current-price
  industry VA does not exist; SP.P1d's Denton build removed that reason, and the expenditure deflators were never covered by it (5206 T5 is quarterly).
- Every price coefficient is PORTED (pprod/model_object.json); none is estimated on the law histories. Downstream constants DO read them: fiscal.m launch
  constants (au_she_gx0, au_chi_cit_gos, au_gosm_y0, au_vnm_y0), imports.m's au_imp_tar_const via AU_RPM_*_GAP, financial.m's AU_RP_K for the AU_RKB_GAP OLS,
  dwelling.m:369 (P_IH − P_C).
- Five laws have NO residual (AU_PI_Q_M, AU_PI_AU_EN, AU_PI_AU_FOOD, AU_PI_M, AU_PI_AU): a data history needs a residual or add-factor there first.
- Nominal layer (build_sector_layer.m): VN_M/VN_NMK/VN_DW, EN_IB/IH/G/IG/X/M, AU_YEN and AU_PGDP are real × LAW prices (bsl:96-106); VN_NM and VN_AG use the data
  market deflator (agriculture uses the market deflator, not defl_agriculture); GOS = law VN − data COE.

## Plan (one row per stage, each prereg → Tier 0 → clone → mini → landing battery)
- **SP.H2a expenditure deflators** (quarterly ABS, no interpolation): IB, IH, X, M (M_E from 6457 fuels, M_NE the remainder at the w_m weights), G and IG.
  History = data; each law keeps its ported coefficients and carries res_ = data − law on history (AU_PI_M gets one). Levels P_x_L + P_STAR_L = 100·log IPD +
  const (launch-normalised as today).
- **SP.H2b sector VA deflators** from the SP.P1d build: mining (AU_PI_Q_M, residual added), non-market (AU_PI_G), dwellings (AU_PI_Q_DW), agriculture (VN_AG on
  defl_agriculture).
- **SP.H2c CPI components**: food (6401 20001) and energy (6401 fuel/electricity/gas at production's 0.50/0.35/0.15 weights), residuals added; tradables/non-
  tradables not in data/ (to source).
- **SP.H3 nominal layer**: falls out of H2a/H2b (real × data price); then fiscal/imports/financial/dwelling constants re-derive.
- Each stage's Tier 0 measures the law-vs-data gap (level and inflation) per series; under R272 a large gap is fixed by re-estimating or calibrating the law's
  coefficients on the actual data (the ported values were estimated in production on AUD data), never by keeping the law history.
