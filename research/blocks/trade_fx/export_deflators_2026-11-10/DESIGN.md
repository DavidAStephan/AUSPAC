# Programme XD: export deflators by type (resource, farm, non-resource), 2026-11-10

Model: REL1, joint 752ad7b0a138 (`model_facts.py --check` FRESH, head 49eb82556). Asked by the principal: "it needs to have export
deflators for each type (ag, res, nonres) anything else is non-sensical given the volume split. work hard at getting proper functional
forms for each, calibrate where needed, include trends/dummies/etc."

Today the three export volumes (`AU_X_RES`, `AU_X_AG`, `AU_X_NR`) are valued at ONE deflator, `AU_P_X_L` (DF, R427: an EC on the IO
content of a dollar of total exports). Nominal resource, farm and non-resource exports, the terms of trade and nominal GDP's export side
cannot respond to their own world prices. Two rows, one batch (lean dynamics: one landing battery), each read separately.

## 1. Tier 0 evidence (`tools/xd_frame.py`, `tools/xd_lib.py`; `evidence/xd_frame.csv`; raw data listed in xd_frame.py's header)

**Data found.** The ABS `BOP` dataflow (not `BOP_GOODS`) publishes SEASONALLY ADJUSTED current prices, chain volumes and implicit price
indexes for every goods credit item and for services credits, 1985Q1–2026Q2 (`data/abs_bop_credits_cp_cvm_ipd_2026q2.csv`, fetched today).

**A pre-existing defect (row XD0).** `AU_X_RES` is built from ORIGINAL (unadjusted) BOP chain volumes (build_dbase.m ROW IG3; the IG3/R412
notes say "ABS publishes no SA for these items" -- true of `BOP_GOODS`, not of `BOP`). Its quarterly growth has a seasonal spread of
14.4 pp (quarter-dummy F p 1.7e-31; the SA series 0.28 pp, p 0.98). Because `AU_X_NR = AU_X (SA) - AU_X_RES - AU_X_AG`, the non-resource
volume carries the inverse seasonal. The launch quarter 2026Q2's seasonal factor is 1.022: the projection starts resource exports 2.2 %
above their SA level (about 1 % of total exports), and `AU_XR_M` (the mining IO ratio, exact on history, held at launch) carries that
factor for ever. The SA series preserves financial-year sums exactly (max |diff| 0.0000).

**The clean price of each bundle.** Prices are Tornqvist indexes of the components' own SA IPDs on their nominal shares. The NR residual
volume is a chain-volume residual and is not additive: nominal / residual volume differs from the Tornqvist price by +4.2 % (1990-95) to
-4.6 % (2012). Nominal shares of total exports, last four quarters: resource 0.446, farm 0.050, non-resource 0.503. The NR bundle is
~42 % services, 10-21 % non-monetary gold (rising sharply since 2024), ~6 % metals, ~9 % meat, ~15-20 % manufactures.

**Long run (DOLS +-2, NW(4) s.e.; Engle-Granger ADF on the residual, MacKinnon 5 % values), 1993Q1-2026Q1.**

| type | form tested | result |
|---|---|---|
| RES | on the RBA all-items / non-rural A$ index | 1.23 / 1.10, NO cointegration (EG -1.9 / -2.2) |
| RES | on the RBA BULK-commodities A$ index | 0.94, EG -3.92 (cv -3.34) |
| RES | homogeneous: w*bulk A$ + (1-w)*market VA | **w 0.894** (t 23.5), EG -3.82 |
| AG | on the RBA rural A$ index | 0.46 (+ trend -1.5 %/yr), EG -3.24 / -3.64: the RBA rural index is beef/lamb-heavy; the bundle has no meat |
| AG | on the WORLD PRICE OF THE BUNDLE (FRED IMF prices on the bundle's own BOP shares) | 0.84, EG -4.30 |
| AG | homogeneous: farm A$, competitors A$, market VA | **0.639 / 0.320 / 0.041**, EG -4.94 (cv -3.74), unrestricted sum 0.977 |
| NR | any fixed-weight form, to 2026 | no cointegration: the 2024-26 gold surge (share 13 -> 21 %, A$ gold price x2) is composition |
| NR | homogeneous, 1993Q1-2023Q4: market VA, competitors, all-items A$, farm A$ | **0.523 / 0.232 / 0.077 / 0.168**, EG -3.27 (cv -4.10, low power), unrestricted sum 1.022, sd 2.2 % |
| NR parts | services: 0.80 market VA + 0.20 competitors, EG -3.89; metals on base metals 0.82, EG -3.96; manufactures on competitors, a quality drift |

**Short run (ECM, OLS NW(4); prices in 100 log).** RES (1994-2026): own lag 0.35, EC 0.095 (t 3.0), d bulk A$ 0.63, lag -0.22, a 2009Q2
dummy -12.8 (t -14.6: the annual iron-ore/coal benchmark contracts re-priced down in April 2009; |resid| > 3 sd only there). AG: own lag 0.23,
EC 0.40 (t 7.6), d farm A$ 0.21, d competitors 0.52, lag -0.26. NR (1994-2023): own lag 0.07, EC 0.076 (t 1.61, weakly identified), d
competitors 0.22, d all-items A$ 0.10, d farm A$ 0.03. The market VA deflator's quarterly path is interpolated within each financial year
(SP.P1d); its short-run coefficients are erratic (+1.35 RES, -1.21 AG), so it is not a short-run regressor.

## 2. The specification (row XD1)

Every target is HOMOGENEOUS BY CONSTRUCTION (weights sum to one; theory imposed, weights estimated) and written as the market VA price plus
weighted driver levels RELATIVE to it, so it grows at the trend on the projection:

- A$ world prices are ABSOLUTE 100 log levels: `100 log AU_PQ` (the CPI) + the REAL A$ price in the model's own conversion (SP.H5, R368, M9a/M9b:
  the real US$ price + the real TWI `AU_S_GAP + AU_S_BAR` + `100*AU_XUSD_W`; on history `AU_PCOM_AUD_L = AU_PCOM_L + (S_GAP + S_BAR)/100 + AU_XUSD_W`
  is log(the A$ index / the CPI)). So on history each level is EXACTLY 100 log of the nominal A$ price (control XD-C0), and on the projection it
  grows with the CPI (homogeneous). `AU_P_BULK_XD_L = 100 log AU_PQ + 100*(AU_PCOM_L + AU_PBULK_W + AU_XUSD_W) + S`; `AU_P_COM_XD_L` the same
  without the wedge; `AU_P_FARM_XD_L = 100 log AU_PQ + AU_P_FARM_USD_L + 100*AU_XUSD_W + S`; the competitor price `AU_P_PCM_XD_L = AU_P_QNM_L +
  AU_PCM_AUD_L - AU_PQ_NM_CYC` (the non-energy import target's relative form). [superseded 2026-11-10, before any run: an earlier draft added the
  market VA price to the real conversion, which on history would have counted the price level twice -- AU_PCOM_AUD_L is deflated by the CPI.]
- `AU_PBULK_W` = log(RBA bulk US$ / RBA all-items US$): a NEW EXOGENOUS wedge, data on history, held at launch (the `AU_XUSD_W` idiom), so a
  commodity shock moves bulk prices one for one. `AU_P_FARM_USD_L` = 100 log(world farm-bundle price / US CPI): a NEW EXOGENOUS foreign price
  (FRED, the data rule), held at launch; an all-items commodity shock does NOT move it (rural and bulk prices are different markets: quarterly
  corr(dlog farm US$, dlog RBA bulk US$) 0.16, with the all-items index 0.45, 1993-2026).

Targets: `AU_P_XRES_STAR_L = AU_P_QNM_L + w_rb*REL_bulk`; `AU_P_XAG_STAR_L = AU_P_QNM_L + w_af*REL_farm + w_ac*REL_pcm`;
`AU_P_XNR_STAR_L = AU_P_QNM_L + w_nc*REL_pcm + w_nm*REL_com + w_nf*REL_farm`.
Laws (%/q, the DF form, homogeneous in the short run): `AU_PI_X<i> = rho*AU_PI_X<i>(-1) + sum_j g_j*diff(AU_P_<j>_XD_L) + (1 - rho - sum g)*(piss + PITAR_DEV)
+ ecm*(STAR(-1) - AU_P_STAR_L(-1) - AU_P_X<i>_L(-1)) + res`; levels accumulate as `AU_P_X_L` does. Dummies and constants are estimated and
stay OUT of the laws (DF's convention); the launch gap is neutralised by the SP.LD3a add-factor (auspac_baseline's PL table).
Aggregate, in the nominal layer (identities/model.inc): `AU_EN_X = sum_i AU_X_<i>*exp((AU_P_X<i>_L + AU_P_STAR_L + AU_PADJ_X<i>)/100)` (EXACT
nominal additivity), `AU_P_X_L = 100*log(AU_EN_X/AU_X) - AU_P_STAR_L - AU_PADJ_X`, `AU_PI_X` its inflation. `AU_PADJ_X<i>` are time-varying on
history (actual nominal = model nominal; the NR one absorbs chain non-additivity) and held at launch. `AU_P_X_STAR_L` and the DF export law retire.

## 3. Estimation rules (fixed before the pilot; in prices.m on the block frame)

1. Long-run weights: DOLS (+-2 leads/lags of the driver differences, NW(4)) of `P_i - P_QNM` on `REL_j`, the block's own histories. Samples:
   RES and AG 1993Q1 to the last data quarter; NR 1993Q1-2023Q4 (the gold-composition surge excluded: disclosed).
2. Short run: `df_ols` on 1994Q1 to the last quarter (NR to 2023Q4), regressors: own lag, the driver changes named in §1, the lagged gap,
   a constant (out of the law), and for RES the 2009Q2 impulse dummy (out of the law).
3. BARS (each an assert in prices.m): every weight in [0, 1] and the anchor share in (-0.05, 1); RES and AG EC > 0 with t >= 2; NR EC > 0
   (if t < 2 it is kept at its estimate and DISCLOSED as weakly identified; if <= 0 the pilot stops). The fitted laws reproduce history
   (Check H: residual = data minus the law).

## 4. What is read after the light battery (R418: the wall is convergence in R0, MCE and HY)

- The class table against REL1 (diff3), D3; the full LR probe (LR4 price homogeneity must PASS on every new law; RES/AG/NR relative prices
  on the permanent commodity trend are reports).
- eps_tot_perm (+10 % commodity trend): nominal exports, the terms of trade, nominal GDP, `AU_VN_NM` (nominal market VA is the residual of
  nominal GDP, IOC2) -- PREDICTED: resource export prices +8.9 % of the shock (w_rb), the farm price unmoved, NR +0.8 %; AU_VN_NM must not
  absorb an implausible share (read it against REL1).
- XD0 alone: the resource export host's coefficients (exports.m) and `AU_XR_M`'s launch value move; the projection's resource export level
  falls about 2.2 % at launch against REL1.
- Check IOA, SEC, the eight EXAMPLE_* (WALLS PASS), the guard sweep.
