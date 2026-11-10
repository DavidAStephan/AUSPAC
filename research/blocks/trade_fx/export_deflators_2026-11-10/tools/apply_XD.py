# apply_XD.py --root <repo> [--dry] -- PROGRAMME XD (export deflators by type; DESIGN.md, register §1.-1166). Two rows, one batch:
#  XD0  AU_X_RES from the SEASONALLY ADJUSTED BOP chain volumes (dataflow BOP, TSEST 20) -- the IG3 build read the ORIGINAL series;
#  XD1  three typed export deflators (resource, farm, non-resource), each its own DF-form law on a homogeneous target (DOLS weights), the
#       aggregate AU_P_X_L an identity of the nominal layer (AU_EN_X = the sum of the three typed nominal flows), AU_PI_X and the DF export law retired.
# Every anchor is asserted ONCE; --dry checks them all and writes nothing.
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]; DRY = '--dry' in sys.argv
def rd(rel): return open(os.path.join(root, rel), encoding='utf-8').read()
def wr(rel, t):
    if not DRY: open(os.path.join(root, rel), 'w', encoding='utf-8').write(t)
def rep(t, rel, o, n):
    assert t.count(o) == 1, f'apply_XD: {rel}: anchor found {t.count(o)} times: {o[:90]!r}'; return t.replace(o, n)
def slice_rep(t, rel, start, end, n, keep_end=False):
    assert t.count(start) == 1, f'apply_XD: {rel}: start marker found {t.count(start)} times: {start[:90]!r}'
    i = t.index(start); j = t.index(end, i); assert j > i, f'apply_XD: {rel}: end marker not after start: {end[:90]!r}'
    if not keep_end: j += len(end)
    return t[:i] + n + t[j:]
XDREF = 'register §1.-1166'

# ================================================================ build_dbase.m (XD0 + the two new exogenous drivers)
rel = 'auspac/data/build_dbase.m'; t = rd(rel)
t = slice_rep(t, rel, "BG3  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'abs_bop_goods_exports_cvm_2026q2.csv')",
              "AU_X_RES = xr3 / M_PER_BN;                          % $m -> $bn, NaN wherever any of the three items is missing\n",
f"""% ⭐ ROW XD0 (programme XD, {XDREF}; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md §1): AU_X_RES is the SEASONALLY ADJUSTED BOP
% chain volume of items 1400 + 1450 + 1500 (ABS data API, dataflow BOP, TSEST 20; data/build_export_prices_q.py -> data/export_prices_by_type_q.csv,
% x_res_sa). [superseded 2026-11-10, ROW XD0] the ORIGINAL series (dataflow BOP_GOODS, TSEST 10, data/abs_bop_goods_exports_cvm_2026q2.csv): "ABS
% publishes no SA for these items" held for BOP_GOODS only. Its quarterly growth had a 14.4 pp seasonal spread (quarter-dummy p 1.7e-31), AU_X_NR
% (= AU_X SA - AU_X_RES - AU_X_AG) carried the inverse, and the launch quarter's factor (1.022 at 2026Q2) was held for ever by AU_XR_M. The SA
% series keeps the original financial-year sums (C1 of the builder, 4e-5).
XDP  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
xdpk = str2double(extractBefore(XDP.date, 'Q'))*4 + str2double(extractAfter(XDP.date, 'Q')) - 1;   % '2026Q1' -> the qkey of 2026Q1
xr3  = align_on(xdpk, XDP.x_res_sa, mk);
assert(sum(isfinite(xr3)) > 100, 'build_dbase ROW XD0: the SA resource volume aligned on only %d quarters', sum(isfinite(xr3)));
AU_X_RES = xr3 / M_PER_BN;                          % $m -> $bn
% ⭐ PROGRAMME XD (row XD1): the two new EXOGENOUS export-price drivers, data on history, held at launch (exogenous levels are held). AU_PBULK_W = log(RBA
% bulk-commodities US$) - log(RBA all-items US$) (FRACTION; the AU_XUSD_W idiom: a commodity shock moves bulk prices one for one); AU_P_FARM_USD_L =
% 100 log(the world price of the farm bundle, US$ / US CPI) (PERCENT; FRED IMF prices chained on the bundle's own BOP shares).
AU_PBULK_W = align_on(xdpk, XDP.bulk_w, mk);
AU_P_FARM_USD_L = align_on(xdpk, XDP.farm_usd_real, mk);
assert(sum(isfinite(AU_PBULK_W)) > 100 && sum(isfinite(AU_P_FARM_USD_L)) > 100, 'build_dbase PROGRAMME XD: the export-price drivers aligned on too few quarters');
""")
t = rep(t, rel, "         'AU_ELSQ_BAR', ...   % ROW XC (R429a): the FEER's relative-supply reference\n",
        "         'AU_ELSQ_BAR', ...   % ROW XC (R429a): the FEER's relative-supply reference\n"
        "         'AU_PBULK_W', 'AU_P_FARM_USD_L', ...   % PROGRAMME XD (row XD1): the export-price drivers\n")
t = rep(t, rel, "                 AU_ELSQ_BAR ...   % ROW XC (R429a): the FEER's relative-supply reference\n",
        "                 AU_ELSQ_BAR ...   % ROW XC (R429a): the FEER's relative-supply reference\n"
        "                 AU_PBULK_W AU_P_FARM_USD_L ...   % PROGRAMME XD (row XD1): the export-price drivers\n")
wr(rel, t); print(f'apply_XD: {rel}')

# ================================================================ prices.mod
rel = 'auspac/blocks/prices.mod'; t = rd(rel)
NEWVARS = ['AU_PI_XRES', 'AU_P_XRES_L', 'AU_P_XRES_STAR_L', 'AU_PI_XAG', 'AU_P_XAG_L', 'AU_P_XAG_STAR_L', 'AU_PI_XNR', 'AU_P_XNR_L', 'AU_P_XNR_STAR_L',
           'AU_P_BULK_XD_L', 'AU_P_COM_XD_L', 'AU_P_FARM_XD_L', 'AU_P_PCM_XD_L']
t = rep(t, rel, "AU_PI_X\nAU_P_X_L\nAU_P_X_STAR_L\n// ⭑ M6 STAGE 8 ITEM E",
        f"// [superseded 2026-11-10, PROGRAMME XD ({XDREF})] AU_PI_X AU_P_X_L AU_P_X_STAR_L: the single export deflator. AU_P_X_L is now the\n"
        "// AGGREGATE implicit deflator, an identity of the nominal layer (identities/model.inc), varexo here; AU_PI_X and AU_P_X_STAR_L retired.\n"
        "// ⭑⭑⭑ PROGRAMME XD (row XD1): the export deflators BY TYPE, their targets and the four A$ driver levels they read.\n"
        + '\n'.join(NEWVARS) + "\n// ⭑ M6 STAGE 8 ITEM E")
t = rep(t, rel, "res_AU_PI_X\n// ⭑⭑⭑ PHASE C STEP 1",
        f"// [superseded 2026-11-10, PROGRAMME XD ({XDREF})] res_AU_PI_X. The three typed laws' residuals (data minus the law, prices.m):\n"
        "res_AU_PI_XRES\nres_AU_PI_XAG\nres_AU_PI_XNR\n"
        "// PROGRAMME XD: the two new export-price drivers (EXOGENOUS: data on history, held at launch), the real US$ commodity price (mining.mod's;\n"
        "// endogenous in the joint) and the aggregate export deflator (identities/model.inc's; endogenous in the joint), read here by AU_XN_L.\n"
        "AU_PBULK_W\nAU_P_FARM_USD_L\nAU_PCOM_L\nAU_P_X_L\n// ⭑⭑⭑ PHASE C STEP 1")
PNAMES = [('au_pxr_wb', 'resource target, weight on the A$ bulk price (DOLS)'), ('au_pxr_rho', 'resource deflator, own lag'),
          ('au_pxr_b0', 'resource deflator, the A$ bulk-price change'), ('au_pxr_b1', 'resource deflator, the A$ bulk-price change lagged'),
          ('au_pxr_ecm', 'resource deflator, EC'),
          ('au_pxa_wf', 'farm target, weight on the A$ world farm price (DOLS)'), ('au_pxa_wc', 'farm target, weight on the A$ competitor price (DOLS)'),
          ('au_pxa_rho', 'farm deflator, own lag'), ('au_pxa_f0', 'farm deflator, the A$ farm-price change'),
          ('au_pxa_c0', 'farm deflator, the A$ competitor-price change'), ('au_pxa_c1', 'farm deflator, the A$ competitor-price change lagged'),
          ('au_pxa_ecm', 'farm deflator, EC'),
          ('au_pxn_wc', 'non-resource target, weight on the A$ competitor price (DOLS)'), ('au_pxn_wm', 'non-resource target, weight on the A$ all-items commodity price (DOLS)'),
          ('au_pxn_wf', 'non-resource target, weight on the A$ world farm price (DOLS)'), ('au_pxn_rho', 'non-resource deflator, own lag'),
          ('au_pxn_c0', 'non-resource deflator, the A$ competitor-price change'), ('au_pxn_m0', 'non-resource deflator, the A$ commodity-price change'),
          ('au_pxn_f0', 'non-resource deflator, the A$ farm-price change'), ('au_pxn_ecm', 'non-resource deflator, EC')]
PVALS = {'au_pxr_wb': 0.894, 'au_pxr_rho': 0.35, 'au_pxr_b0': 0.63, 'au_pxr_b1': -0.22, 'au_pxr_ecm': 0.095,
         'au_pxa_wf': 0.639, 'au_pxa_wc': 0.320, 'au_pxa_rho': 0.23, 'au_pxa_f0': 0.21, 'au_pxa_c0': 0.52, 'au_pxa_c1': -0.26, 'au_pxa_ecm': 0.40,
         'au_pxn_wc': 0.232, 'au_pxn_wm': 0.077, 'au_pxn_wf': 0.168, 'au_pxn_rho': 0.07, 'au_pxn_c0': 0.22, 'au_pxn_m0': 0.10, 'au_pxn_f0': 0.03, 'au_pxn_ecm': 0.076}
t = rep(t, rel,
        "au_px_wqm      // ROW DF (ruling R427, register §1.-1158): export target, mining VA content (IO bridge mn_x)\n"
        "au_px_wm       // ROW DF (ruling R427, register §1.-1158): export target, imports + net product taxes (IO bridge leak_x)\n"
        "au_px_sqm      // ROW DF (ruling R427, register §1.-1158): export deflator, mining VA inflation (ESTIMATED)\n"
        "au_px_sm       // ROW DF (ruling R427, register §1.-1158): export deflator, import inflation (ESTIMATED)\n",
        f"// [superseded 2026-11-10, PROGRAMME XD ({XDREF})] au_px_wqm au_px_wm au_px_sqm au_px_sm (ROW DF's single export law). The typed laws:\n"
        + ''.join(f"{p:<14} // PROGRAMME XD (row XD1): {d} -- prices.m overwrites (ESTIMATED)\n" for p, d in PNAMES))
t = rep(t, rel,
        "// ⭑ LADDER ROW 2.4a: the pi_x law's five coefficients (au_pac.mod:1457-1462, :3075). Placeholders\n"
        "// only -- prices.m overwrites all five from model_object.json via pprod and asserts each to 1e-12.\n"
        "// Named au_px_wva for w_px_va (Check D substring sweep in prices.m, CONTROL 2.4a-C5).\n"
        "au_rho_px\nau_alpha_px\nau_px_wva\nau_b_sr_px\nau_b_ecm_px\n",
        f"// [superseded 2026-11-10, PROGRAMME XD ({XDREF})] LADDER ROW 2.4a's ported pi_x coefficients au_rho_px au_alpha_px au_px_wva au_b_sr_px au_b_ecm_px.\n")
t = rep(t, rel, "au_px_wqm     = 0.406014;\nau_px_wm      = 0.131705;\nau_px_sqm     = 0.456;\nau_px_sm      = 0.289;\n",
        "// PROGRAMME XD (row XD1) placeholders (the Tier 0 estimates, DESIGN.md §1) -- prices.m overwrites every one.\n"
        + ''.join(f"{p:<14}= {PVALS[p]};\n" for p, _ in PNAMES))
t = rep(t, rel,
        "// ⭑ LADDER ROW 2.4a placeholders -- OVERWRITTEN by prices.m from model_object.json.\n"
        "au_rho_px     = 0.0379;   // = rho_px\n"
        "au_alpha_px   = 0.593;    // = alpha_px\n"
        "au_px_wva     = 0.32;     // = w_px_va    (the VA weight of the export deflator's star; 1 - w on commodity-in-AUD)\n"
        "au_b_sr_px    = 0.5565;   // = b_sr_px    (the short-run pass-through of the oil-in-AUD CHANGE)\n"
        "au_b_ecm_px   = 0.0347;   // = b_ECM_px\n", "")
def law(nm, pre, legs):
    return (f"  [name='AU_PI_{nm}']\n  AU_PI_{nm} = {pre}_rho*AU_PI_{nm}(-1)\n"
            + ''.join(f"           + {p}*({x})\n" for p, x in legs)
            + f"           + (1 - {pre}_rho - " + ' - '.join(p for p, _ in legs) + ")*(au_piss_au + AU_PITAR_DEV)   // the target path (ROW PT1's convention)\n"
            + f"           + {pre}_ecm*(AU_P_{nm}_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_{nm}_L(-1))\n           + res_AU_PI_{nm};\n")
d = lambda v, k=0: f"AU_P_{v}_XD_L - AU_P_{v}_XD_L(-1)" if k == 0 else f"AU_P_{v}_XD_L(-1) - AU_P_{v}_XD_L(-2)"
EQ = (f"""  // ⭑⭑⭑ [X] PROGRAMME XD (row XD1, {XDREF}; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md): THE EXPORT DEFLATORS BY TYPE,
  // matching the volume split -- resource (AU_X_RES, BOP 1400+1450+1500), farm (AU_X_AG, the R412 bundle), non-resource (AU_X_NR). Nominal exports are
  // their sum (identities/model.inc), and AU_P_X_L the aggregate implicit deflator there. [superseded 2026-11-10, PROGRAMME XD] ONE deflator for all
  // three: AU_P_X_STAR_L = AU_P_QNM_L + au_px_wqm*(AU_P_QM_L + AU_PTREND_L - AU_P_QNM_L) + au_px_wm*(AU_P_M_L + AU_P_STAR_L - AU_P_QNM_L) and AU_PI_X's law
  // (ROW DF, R427), which priced iron ore, wheat and education at one price.
  // THE A$ DRIVERS, ABSOLUTE 100 log levels. A world price in A$ = 100 log of the CPI (AU_PQ) + the REAL A$ price, which is the model's own
  // conversion (SP.H5, R368; M9a/M9b): the real US$ price + the real TWI (AU_S_GAP + AU_S_BAR, PERCENT) + 100 x the cross-rate wedge AU_XUSD_W, so
  // AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W = log(the A$ index / the CPI) on history. These levels are therefore EXACTLY 100 log
  // of the nominal A$ prices on history and grow with the CPI on the projection (homogeneous). AU_PCOM_L, AU_PBULK_W and AU_XUSD_W are FRACTION logs,
  // bridged by a visible *100; AU_P_FARM_USD_L (100 log of the real US$ world farm-bundle price, deflated like AU_PCOM_L) is PERCENT. AU_PBULK_W and
  // AU_P_FARM_USD_L are EXOGENOUS (data on history, held at launch). RESIDUAL-FREE; Check H reads them here.
  [name='AU_P_BULK_XD_L']
  AU_P_BULK_XD_L = 100*log(AU_PQ) + 100*(AU_PCOM_L + AU_PBULK_W + AU_XUSD_W) + AU_S_GAP + AU_S_BAR;
  [name='AU_P_COM_XD_L']
  AU_P_COM_XD_L = 100*log(AU_PQ) + 100*(AU_PCOM_L + AU_XUSD_W) + AU_S_GAP + AU_S_BAR;
  [name='AU_P_FARM_XD_L']
  AU_P_FARM_XD_L = 100*log(AU_PQ) + AU_P_FARM_USD_L + 100*AU_XUSD_W + AU_S_GAP + AU_S_BAR;
  [name='AU_P_PCM_XD_L']
  AU_P_PCM_XD_L = AU_P_QNM_L + AU_PCM_AUD_L - AU_PQ_NM_CYC;   // the competitor price in A$ (the non-energy import target's form)
  // THE TARGETS, homogeneous by construction (the weights ESTIMATED by DOLS on these histories, prices.m's XD section; the market VA price takes the
  // rest; each driver enters RELATIVE to AU_P_QNM_L, so a base offset is a constant, carried by df_ols's constant and SP.LD3a's launch rebase): resource exports on the A$ bulk-commodity price; farm exports on the world price of the bundle and the competitor price; non-resource
  // exports (services, manufactures, gold, metals, processed food) on the competitor price, the A$ all-items commodity price and the farm price.
  [name='AU_P_XRES_STAR_L']
  AU_P_XRES_STAR_L = AU_P_QNM_L + au_pxr_wb*(AU_P_BULK_XD_L - AU_P_QNM_L);
  [name='AU_P_XAG_STAR_L']
  AU_P_XAG_STAR_L = AU_P_QNM_L + au_pxa_wf*(AU_P_FARM_XD_L - AU_P_QNM_L) + au_pxa_wc*(AU_P_PCM_XD_L - AU_P_QNM_L);
  [name='AU_P_XNR_STAR_L']
  AU_P_XNR_STAR_L = AU_P_QNM_L + au_pxn_wc*(AU_P_PCM_XD_L - AU_P_QNM_L) + au_pxn_wm*(AU_P_COM_XD_L - AU_P_QNM_L) + au_pxn_wf*(AU_P_FARM_XD_L - AU_P_QNM_L);
  // THE LAWS, %/q, the DF form (homogeneous in the short run: the anchor share loads the target path); every coefficient ESTIMATED; each EC compares
  // ACTUAL levels (the PC0-prime convention); the launch gap is SP.LD3a's add-factor (auspac_baseline.m).
"""
      + law('XRES', 'au_pxr', [('au_pxr_b0', d('BULK')), ('au_pxr_b1', d('BULK', 1))])
      + law('XAG', 'au_pxa', [('au_pxa_f0', d('FARM')), ('au_pxa_c0', d('PCM')), ('au_pxa_c1', d('PCM', 1))])
      + law('XNR', 'au_pxn', [('au_pxn_c0', d('PCM')), ('au_pxn_m0', d('COM')), ('au_pxn_f0', d('FARM'))])
      + "  // THE LEVELS, on AU_P_X_L's convention (net of the star; the level trends at the TARGET, ROW N3.1).\n"
      + ''.join(f"  [name='AU_P_{n}_L']\n  AU_P_{n}_L = AU_P_{n}_L(-1) + (AU_PI_{n} - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;\n" for n in ('XRES', 'XAG', 'XNR')))
t = slice_rep(t, rel, "  // ⭑⭑⭑ [X] LADDER ROW 2.4a (2026-09-03) -- PHASE F: PRODUCTION'S EXPORT-DEFLATOR FAMILY.\n",
              "  AU_P_X_L = AU_P_X_L(-1) + (AU_PI_X - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET\n", EQ)
wr(rel, t); print(f'apply_XD: {rel}')

# ================================================================ prices.m
rel = 'auspac/blocks/prices.m'; t = rd(rel)
t = slice_rep(t, rel, "% ⭑⭑⭑ LADDER ROW 2.4a (2026-09-03) -- PHASE F: PRODUCTION'S EXPORT-DEFLATOR FAMILY [X].\n",
              "pix_std = std(pix(finx)); pxl_rng = max(pxl(finx)) - min(pxl(finx));\n",
f"""% ⭑ [superseded 2026-11-10, PROGRAMME XD ({XDREF})] LADDER ROW 2.4a (2026-09-03) -- PHASE F: PRODUCTION'S EXPORT-DEFLATOR FAMILY [X]
% (PREREG_2_4A_EXPORT_DEFLATOR_FAMILY.md): the ported pi_x law, its star and level, with ROW SP.H2a's data overlay; ROW DF re-estimated it on the IO
% content target. Since programme XD each export type has its own law (the XD section after ROW DF), and AU_P_X_L is the AGGREGATE implicit
% deflator, an IDENTITY of the nominal layer (identities/model.inc: 100 log(AU_EN_X/AU_X) - AU_P_STAR_L - AU_PADJ_X). Its HISTORY stays the 5206
% exports IPD (A2303728F, ROW SP.H2a), accumulated on the AU_P_X_L convention from the first quarter it and AU_PIBAR are finite; AU_PI_X retires.
pix = h2a_pi('ipd_x'); finx = isfinite(pix) & isfinite(Bq);
i0x = find(finx, 1); assert(~isempty(i0x), 'prices PROGRAMME XD: the exports IPD and AU_PIBAR never overlap');
pxl = nan(size(Bq)); pxl(i0x) = 0;
for t = i0x+1:numel(Bq)
    if finx(t), pxl(t) = pxl(t-1) + (pix(t) - Bq(t)) + port_pib.au_piss_au; else, pxl(t) = pxl(t-1); end
end
pxl(~finx) = NaN;
dbase.AU_P_X_L = dseries(pxl, dbase.dates(1), 'AU_P_X_L');
pix_std = std(pix(finx)); pxl_rng = max(pxl(finx)) - min(pxl(finx));
""")
XDSEC = f"""% ---- (4) exports: [superseded 2026-11-10, PROGRAMME XD ({XDREF})] ONE deflator, an EC on the IO content of a dollar of TOTAL exports (au_px_wqm
% mining VA, au_px_wm imports + taxes), the short run on mining VA and import inflation. Each export type now has its own law: the XD section below.
% ======================================================================
% ⭑⭑⭑ PROGRAMME XD (row XD1, {XDREF}; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md): THE EXPORT DEFLATORS BY TYPE, matching
% the volume split -- resource (BOP 1400+1450+1500), farm (the R412 bundle), non-resource (the rest). Each TARGET is the market VA price plus weighted
% A$ driver levels RELATIVE to it, homogeneous by construction, the weights by DOLS (xd_dols, +-2, NW(4)) on these histories; each LAW is the DF form
% (own lag, the drivers' changes, the target path, an EC), estimated by df_ols; the constant (and the resource law's 2009Q2 dummy: the annual iron-ore
% and coal benchmark contracts re-priced in April 2009) estimated and kept OUT of the law. The bars are DESIGN.md §3's, each an assert below.
xd_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
xd_k = str2double(extractBefore(xd_T.date, 'Q'))*4 + str2double(extractAfter(xd_T.date, 'Q')) - 1;
xd_lv = @(col) arrayfun(@(k) h2a_pick(xd_T.(col), xd_k, k), h2a_kr);
% the A$ drivers, ABSOLUTE 100 log levels (prices.mod's four identities, the same series): 100 log CPI + the REAL A$ price (the model's SP.H5/R368
% conversion; on history exactly 100 log of the nominal A$ price), and the competitor price as the market VA price plus PCM relative to it
xd_rw = 100*log(df_g('AU_PQ')) + df_g('AU_S_GAP') + df_g('AU_S_BAR') + 100*df_g('AU_XUSD_W');   % PERCENT + 100 x FRACTION, the bridges visible
xd_drv = struct('BULK', 100*(df_g('AU_PCOM_L') + df_g('AU_PBULK_W')) + xd_rw, ...
                'COM',  100*df_g('AU_PCOM_L') + xd_rw, ...
                'FARM', df_g('AU_P_FARM_USD_L') + xd_rw, ...
                'PCM',  df_qnm + df_g('AU_PCM_AUD_L') - df_g('AU_PQ_NM_CYC'));
% CONTROL XD-C0: the A$ all-items commodity driver IS 100 log of the A$ index on history (AU_PCOM_AUD_L's identity, SP.H5/R368), to 1e-9
xd_c0 = xd_drv.COM - 100*(df_g('AU_PCOM_AUD_L') + log(df_g('AU_PQ'))); xd_c0 = xd_c0(isfinite(xd_c0));
assert(~isempty(xd_c0) && max(abs(xd_c0)) < 1e-9, 'prices PROGRAMME XD (XD-C0): the A$ commodity driver is not the A$ index on history (max %.3e)', max(abs(xd_c0)));
for xd_c = fieldnames(xd_drv)'
    dbase.(['AU_P_' xd_c{{1}} '_XD_L']) = dseries(xd_drv.(xd_c{{1}}), dbase.dates(1), ['AU_P_' xd_c{{1}} '_XD_L']);
end
xd_i93 = find(dbase.dates == dates('1993Q1'), 1); xd_i23 = find(dbase.dates == dates('2023Q4'), 1); xd_i09 = find(dbase.dates == dates('2009Q2'), 1);
assert(~isempty(xd_i93) && ~isempty(xd_i23) && ~isempty(xd_i09), 'prices PROGRAMME XD: 1993Q1 / 2023Q4 / 2009Q2 is not in dbase');
xd_n = numel(df_T); xd_dd = @(x) [NaN; diff(x)];
% name, data column, long-run drivers, short-run legs {{driver, lag}}, long-run and short-run sample ends (NR to 2023Q4: the 2024-26 gold surge is
% composition a fixed-weight target cannot carry, DESIGN.md §1), the dummy quarter, the weight / leg / rho / EC parameter names, the EC t >= 2 bar
xd_spec = {{ ...
  'XRES', 'p_xres', {{'BULK'}},               {{{{'BULK', 0}}, {{'BULK', 1}}}},              xd_n,   xd_n,   xd_i09, {{'au_pxr_wb'}},                           {{'au_pxr_b0', 'au_pxr_b1'}},              'au_pxr_rho', 'au_pxr_ecm', true; ...
  'XAG',  'p_xag',  {{'FARM', 'PCM'}},        {{{{'FARM', 0}}, {{'PCM', 0}}, {{'PCM', 1}}}},  xd_n,   xd_n,   [],     {{'au_pxa_wf', 'au_pxa_wc'}},              {{'au_pxa_f0', 'au_pxa_c0', 'au_pxa_c1'}}, 'au_pxa_rho', 'au_pxa_ecm', true; ...
  'XNR',  'p_xnr',  {{'PCM', 'COM', 'FARM'}}, {{{{'PCM', 0}}, {{'COM', 0}}, {{'FARM', 0}}}},  xd_i23, xd_i23, [],     {{'au_pxn_wc', 'au_pxn_wm', 'au_pxn_wf'}}, {{'au_pxn_c0', 'au_pxn_m0', 'au_pxn_f0'}}, 'au_pxn_rho', 'au_pxn_ecm', false}};
xd_rep = {{sprintf('=== PROGRAMME XD ({XDREF}): the export deflators BY TYPE (DOLS long run +-2, NW(4); df_ols short run; constants and dummies out of the laws) ===')}};
for xd_s = 1:size(xd_spec, 1)
    [xd_nm, xd_col, xd_lr, xd_sr, xd_lre, xd_sre, xd_dq, xd_wn, xd_gn, xd_rn, xd_en, xd_bar] = xd_spec{{xd_s, :}};
    xd_a = 100*log(xd_lv(xd_col));                   % the export price, ABSOLUTE 100 log (the builder's index)
    xd_pi = [NaN; diff(xd_a)]; xd_pl = xd_a - df_psl;  % AU_PI_X<i> (%/q) and AU_P_X<i>_L on the AU_P_X_L convention (the level net of the star)
    % (1) the long run: (price - P_QNM) on (driver_j - P_QNM), DOLS from 1993Q1
    xd_X = cell2mat(cellfun(@(j) xd_drv.(j) - df_qnm, xd_lr, 'UniformOutput', false));
    xd_l = xd_dols(xd_a - df_qnm, xd_X, xd_lr, (xd_i93:xd_lre)', 2);
    xd_w = xd_l.b;
    assert(all(xd_w >= 0) && sum(xd_w) <= 1, 'prices PROGRAMME XD (%s): a long-run weight is outside [0, 1] or they sum above 1: %s', xd_nm, mat2str(xd_w', 4));
    for j = 1:numel(xd_wn), df_set(xd_wn{{j}}, xd_w(j)); end
    xd_star = df_qnm + xd_X*xd_w;                    % the target, ABSOLUTE; no constant (df_ols's constant carries it, SP.LD3a the launch gap)
    xd_gap = df_L(xd_star - df_psl - xd_pl);
    % (2) the short run
    xd_R = df_L(xd_pi) - df_T; xd_legs = zeros(xd_n, numel(xd_sr));
    for j = 1:numel(xd_sr)
        xd_legs(:, j) = xd_dd(xd_drv.(xd_sr{{j}}{{1}})); if xd_sr{{j}}{{2}} == 1, xd_legs(:, j) = df_L(xd_legs(:, j)); end
        xd_R = [xd_R, xd_legs(:, j) - df_T]; %#ok<AGROW>
    end
    xd_R = [xd_R, xd_gap]; xd_nmr = [{{'rho'}}, xd_gn, {{'ecm'}}];
    if ~isempty(xd_dq), xd_R = [xd_R, double((1:xd_n)' == xd_dq)]; xd_nmr = [xd_nmr, {{'dummy'}}]; end
    xd_R = [xd_R, ones(xd_n, 1)]; xd_nmr = [xd_nmr, {{'const'}}];
    st = df_ols(xd_pi - df_T, xd_R, xd_nmr, (df_i94:xd_sre)');
    xd_ke = numel(xd_gn) + 2;                        % the EC's column
    assert(st.b(xd_ke) > 0, 'prices PROGRAMME XD (%s): the EC is wrong-signed (%+.4f, t %.2f)', xd_nm, st.b(xd_ke), st.t(xd_ke));
    if xd_bar, assert(st.t(xd_ke) >= 2, 'prices PROGRAMME XD (%s): the EC t %.2f < 2, the pre-registered bar', xd_nm, st.t(xd_ke)); end
    df_set(xd_rn, st.b(1)); for j = 1:numel(xd_gn), df_set(xd_gn{{j}}, st.b(1 + j)); end; df_set(xd_en, st.b(xd_ke));
    xd_aw = 1 - st.b(1) - sum(st.b(2:1+numel(xd_gn)));
    assert(xd_aw > -0.05 && xd_aw < 1, 'prices PROGRAMME XD (%s): the anchor share %.4f is outside (-0.05, 1)', xd_nm, xd_aw);
    xd_fit = st.b(1)*df_L(xd_pi) + xd_legs*st.b(2:1+numel(xd_gn)) + xd_aw*df_T + st.b(xd_ke)*xd_gap;
    xd_res = df_z(xd_pi - xd_fit);                   % data minus the law: carries the constant and the dummy (out of the law)
    % CONTROL XD-C1: the level accumulator of prices.mod holds on history (AU_P_STAR_L's own law gives the star's change)
    xd_c1 = xd_pl - (df_L(xd_pl) + (xd_pi - df_bq) + df_piss + df_tdev); xd_c1 = max(abs(xd_c1(isfinite(xd_c1))));
    assert(xd_c1 < 1e-9, 'prices PROGRAMME XD (XD-C1, %s): the level does not accumulate its inflation (max %.3e)', xd_nm, xd_c1);
    dbase.(['AU_PI_' xd_nm]) = dseries(xd_pi, dbase.dates(1), ['AU_PI_' xd_nm]);
    dbase.(['AU_P_' xd_nm '_L']) = dseries(xd_pl, dbase.dates(1), ['AU_P_' xd_nm '_L']);
    dbase.(['AU_P_' xd_nm '_STAR_L']) = dseries(xd_star, dbase.dates(1), ['AU_P_' xd_nm '_STAR_L']);
    dbase.(['res_AU_PI_' xd_nm]) = dseries(xd_res, dbase.dates(1), ['res_AU_PI_' xd_nm]);
    xd_rep = [xd_rep, {{sprintf('  [%s] long run (DOLS %s..%s, n %d): %s; market VA %.4f; EG ADF on the residual %.2f (lag %d; MacKinnon 5 %%: -3.34 one driver, -3.74 two, -4.10 three); sd %.4f', ...
        xd_nm, char(dbase.dates(xd_l.first)), char(dbase.dates(xd_l.last)), xd_l.n, strjoin(arrayfun(@(j) sprintf('%s %.4f (t %.1f)', xd_lr{{j}}, xd_w(j), xd_l.t(j)), 1:numel(xd_w), 'UniformOutput', false), ', '), ...
        1 - sum(xd_w), xd_l.adf, xd_l.adf_lag, xd_l.sd)}}]; %#ok<AGROW>
    for j = 1:numel(xd_wn), xd_rep = [xd_rep, {{sprintf('  %-24s = %+.16g   <- ESTIMATED (PROGRAMME XD: DOLS long-run weight on the A$ %s price; NW t %.2f; n %d)', xd_wn{{j}}, xd_w(j), xd_lr{{j}}, xd_l.t(j), xd_l.n)}}]; end %#ok<AGROW>
    xd_rep = [xd_rep, {{df_est(xd_rn, st, 1, sprintf('export deflator %s, own lag', xd_nm))}}]; %#ok<AGROW>
    for j = 1:numel(xd_gn), xd_rep = [xd_rep, {{df_est(xd_gn{{j}}, st, 1 + j, sprintf('the change in the A$ %s price%s', xd_sr{{j}}{{1}}, repmat(', lagged', 1, xd_sr{{j}}{{2}})))}}]; end %#ok<AGROW>
    xd_rep = [xd_rep, {{df_est(xd_en, st, xd_ke, sprintf('EC on the %s target%s', xd_nm, repmat(' (no t >= 2 bar: weakly identified, DISCLOSED)', 1, ~xd_bar)))}}]; %#ok<AGROW>
    if ~isempty(xd_dq), xd_rep = [xd_rep, {{sprintf('    (%s) dummy %s %+.4f (t %.2f), out of the law', xd_nm, char(dbase.dates(xd_dq)), st.b(end-1), st.t(end-1))}}]; end %#ok<AGROW>
    xd_rep = [xd_rep, {{sprintf('    (%s) constant %+.4f (t %.2f), out of the law; anchor share %.4f; residual sd %.3f %%/q', xd_nm, st.b(end), st.t(end), xd_aw, st.sd)}}]; %#ok<AGROW>
end
% CONTROL XD-C2 -- RULE 15: every typed name has an equation in prices.mod AND is in this file's cherrypick list.
for xd_c = {{'AU_PI_XRES', 'AU_P_XRES_L', 'AU_P_XRES_STAR_L', 'AU_PI_XAG', 'AU_P_XAG_L', 'AU_P_XAG_STAR_L', 'AU_PI_XNR', 'AU_P_XNR_L', 'AU_P_XNR_STAR_L', ...
            'AU_P_BULK_XD_L', 'AU_P_COM_XD_L', 'AU_P_FARM_XD_L', 'AU_P_PCM_XD_L'}}
    assert(~isempty(regexp(fileread('prices.mod'), ['\\[name=''' xd_c{{1}} '''\\]'], 'once')), 'prices PROGRAMME XD (XD-C2): %s has no equation in prices.mod', xd_c{{1}});
    assert(numel(strfind(fileread([mfilename('fullpath') '.m']), ['''' xd_c{{1}} ''''])) >= 2, 'prices PROGRAMME XD (XD-C2): %s is not in the cherrypick list (RULE 15)', xd_c{{1}});
end
fprintf('%s\\n', xd_rep{{:}});
"""
t = slice_rep(t, rel, "% ---- (4) exports: EC on the IO content target, short run on mining VA and import inflation\n",
              "    sprintf('    (4) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q (the oil form''s %.3f)', st.b(6), st.t(6), st.sd, std(h2a_res_x(finx)))}];\n",
              XDSEC)
t = rep(t, rel, ", ...\n         1 - pval('au_rho_px') - pval('au_alpha_px') - pval('au_px_sqm') - pval('au_px_sm')];\n", "];   % PROGRAMME XD: (4) retired; the typed laws' anchor shares are asserted in the XD section\n")
t = rep(t, rel, "fprintf('prices ROW DF: anchor shares (1a, 3a, 3b, 3c, 4) %s\\n', mat2str(df_aw, 4));", "fprintf('prices ROW DF: anchor shares (1a, 3a, 3b, 3c) %s\\n', mat2str(df_aw, 4));")
t = rep(t, rel, "df_rep = [df_rep, {sprintf('    anchor shares (1a, 3a, 3b, 3c, 4): %s', mat2str(df_aw, 4))}];\n",
        "df_rep = [df_rep, {sprintf('    anchor shares (1a, 3a, 3b, 3c): %s', mat2str(df_aw, 4))}, xd_rep];   % PROGRAMME XD's lines follow ROW DF's in the report\n")
t = slice_rep(t, rel, "fprintf(fid, '\\n=== LADDER ROW 2.4a (2026-09-03): PHASE F, THE EXPORT-DEFLATOR FAMILY [X] ===\\n');\n",
              "fprintf(fid, '\\n=== M6 STAGE 8 ITEM C: THE BUSINESS-INVESTMENT DEFLATOR PAIR ===\\n');\n",
              f"fprintf(fid, '\\n=== [superseded 2026-11-10, PROGRAMME XD ({XDREF})] LADDER ROW 2.4a: THE EXPORT-DEFLATOR FAMILY [X] -- the typed laws are in the PROGRAMME XD lines above ===\\n');\n"
              "fprintf(fid, '  AU_P_X_L is the aggregate implicit export deflator (identities/model.inc); its history is the 5206 exports IPD: std(100 dlog) %.6e, range(AU_P_X_L) %.6e\\n', pix_std, pxl_rng);\n",
              keep_end=True)
t = rep(t, rel,
        "     ... % ---- LADDER ROW 2.4a: the export-deflator family. RULE 15 -- the three names go in THIS list in the\n"
        "     ... % SAME EDIT as the equations (CONTROL 2.4a-C6 asserts it).\n"
        "     'AU_PI_X', 'AU_P_X_L', 'AU_P_X_STAR_L', ...\n",
        f"     ... % ---- [superseded 2026-11-10, PROGRAMME XD] LADDER ROW 2.4a's 'AU_PI_X', 'AU_P_X_L', 'AU_P_X_STAR_L' (AU_P_X_L is the nominal layer's now).\n"
        f"     ... % ---- PROGRAMME XD (row XD1, {XDREF}): the typed export deflators, their targets and A$ drivers. RULE 15 (CONTROL XD-C2 asserts it).\n"
        "     'AU_PI_XRES', 'AU_P_XRES_L', 'AU_P_XRES_STAR_L', 'AU_PI_XAG', 'AU_P_XAG_L', 'AU_P_XAG_STAR_L', 'AU_PI_XNR', 'AU_P_XNR_L', 'AU_P_XNR_STAR_L', ...\n"
        "     'AU_P_BULK_XD_L', 'AU_P_COM_XD_L', 'AU_P_FARM_XD_L', 'AU_P_PCM_XD_L', ...\n")
wr(rel, t); print(f'apply_XD: {rel}')

# ================================================================ identities layer
rel = 'auspac/simulation/identities/model.inc'; t = rd(rel)
t = rep(t, rel, "[name='AU_EN_X', type='longrun']\nAU_EN_X = AU_X*exp((AU_P_X_L + AU_P_STAR_L + AU_PADJ_X)/100);\n",
        "[name='AU_EN_X_RES', type='longrun']\n"
        f"AU_EN_X_RES = AU_X_RES*exp((AU_P_XRES_L + AU_P_STAR_L + AU_PADJ_XRES)/100);   // PROGRAMME XD ({XDREF}): nominal exports BY TYPE at their own deflators; AU_PADJ_X<i> time-varying on history (= the data), held on the projection\n\n"
        "[name='AU_EN_X_AG', type='longrun']\nAU_EN_X_AG = AU_X_AG*exp((AU_P_XAG_L + AU_P_STAR_L + AU_PADJ_XAG)/100);\n\n"
        "[name='AU_EN_X_NR', type='longrun']\nAU_EN_X_NR = AU_X_NR*exp((AU_P_XNR_L + AU_P_STAR_L + AU_PADJ_XNR)/100);   // its add-factor also carries the chain non-additivity of the residual volume\n\n"
        "[name='AU_EN_X', type='longrun']\n"
        "AU_EN_X = AU_EN_X_RES + AU_EN_X_AG + AU_EN_X_NR;   // PROGRAMME XD: EXACT nominal additivity. [superseded 2026-11-10, PROGRAMME XD] AU_X*exp((AU_P_X_L + AU_P_STAR_L + AU_PADJ_X)/100)\n\n"
        "[name='AU_P_X_L']\n"
        "AU_P_X_L = 100*log(AU_EN_X/AU_X) - AU_P_STAR_L - AU_PADJ_X;   // PROGRAMME XD: the AGGREGATE implicit export deflator (prices.mod's AU_XN_L reads it); the FRACTION log bridged by a visible *100\n")
wr(rel, t); print(f'apply_XD: {rel}')
rel = 'auspac/simulation/identities/endogenous.inc'; t = rd(rel)
t = rep(t, rel, "\tAU_EN_X\n", "\tAU_EN_X\n\tAU_EN_X_RES\n\tAU_EN_X_AG\n\tAU_EN_X_NR\n\tAU_P_X_L\n")
wr(rel, t); print(f'apply_XD: {rel}')
rel = 'auspac/simulation/identities/exogenous.inc'; t = rd(rel)
t = rep(t, rel, "\tAU_PADJ_X\n", "\tAU_PADJ_X\n\tAU_PADJ_XRES\n\tAU_PADJ_XAG\n\tAU_PADJ_XNR\n")
wr(rel, t); print(f'apply_XD: {rel}')

# ================================================================ build_sector_layer.m: the typed nominal histories and their add-factors
rel = 'auspac/data/build_sector_layer.m'; t = rd(rel)
t = rep(t, rel, "for k = 1:7, dbase.(enm{k}) = dseries(EN(:, k), d0, enm{k}); end\n",
        "for k = 1:7, dbase.(enm{k}) = dseries(EN(:, k), d0, enm{k}); end\n"
        f"% ⭐ PROGRAMME XD (row XD1, {XDREF}): nominal exports BY TYPE. Resource (SA BOP current prices) and farm (the bundle's SA nominal) are the data\n"
        "% (data/export_prices_by_type_q.csv); non-resource is AU_EN_X's residual, so the three add up to AU_EN_X EXACTLY. Each AU_PADJ_X<i> is TIME-VARYING on\n"
        "% history (100 log(nominal / volume) - the model's price level; the NR one also carries the residual volume's chain non-additivity), carried flat\n"
        "% beyond the data and held on the projection (the IG7a pattern of AU_PADJ_C).\n"
        "xdT = auspac_cut(readtable(fullfile(root, '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');\n"
        "[xd_tf, xd_lo] = ismember(dq, xdT.date); xd_nres = nan(n, 1); xd_nag = nan(n, 1);\n"
        "xd_nres(xd_tf) = xdT.n_res_sa(xd_lo(xd_tf))/1000; xd_nag(xd_tf) = xdT.n_ag_sa(xd_lo(xd_tf))/1000;   % $m -> $bn\n"
        "XDN = struct('XRES', xd_nres, 'XAG', xd_nag, 'XNR', EN(:, 6) - xd_nres - xd_nag);\n"
        "XDQ = struct('XRES', g('AU_X_RES'), 'XAG', g('AU_X_AG'), 'XNR', g('AU_X_NR')); XDE = struct('XRES', 'AU_EN_X_RES', 'XAG', 'AU_EN_X_AG', 'XNR', 'AU_EN_X_NR');\n"
        "xd_sum = zeros(n, 1);\n"
        "for xd_c = {'XRES', 'XAG', 'XNR'}\n"
        "    xk = xd_c{1}; xpl = g(['AU_P_' xk '_L']) + star;\n"
        "    xpa = 100*log(XDN.(xk)./XDQ.(xk)) - xpl; xf1 = find(isfinite(xpa), 1); xf2 = find(isfinite(xpa), 1, 'last');\n"
        "    assert(~isempty(xf1) && xf2 - xf1 > auspac_min_obs(100), 'build_sector_layer PROGRAMME XD: %s nominal and price overlap in too few quarters', xk);\n"
        "    xpa(1:xf1-1) = xpa(xf1); xpa(xf2+1:end) = xpa(xf2);\n"
        "    dbase.(['AU_PADJ_' xk]) = dseries(xpa, d0, ['AU_PADJ_' xk]);\n"
        "    xen = XDQ.(xk).*exp((xpl + xpa)/100); dbase.(XDE.(xk)) = dseries(xen, d0, XDE.(xk)); xd_sum = xd_sum + xen;\n"
        "    fprintf('build_sector_layer PROGRAMME XD: AU_PADJ_%s time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\\n', xk, char(dq(xf1)), char(dq(xf2)), min(xpa), max(xpa), xpa(end));\n"
        "end\n"
        "xd_ok = isfinite(xd_sum) & isfinite(EN(:, 6)) & isfinite(XDN.XRES) & isfinite(XDN.XAG);\n"
        "assert(nnz(xd_ok) > auspac_min_obs(100) && max(abs(xd_sum(xd_ok) - EN(xd_ok, 6))) < 1e-9*max(abs(EN(xd_ok, 6))), ...\n"
        "       'build_sector_layer PROGRAMME XD: the typed nominal exports do not add up to AU_EN_X on history (max %.3e $bn)', max(abs(xd_sum(xd_ok) - EN(xd_ok, 6))));\n")
wr(rel, t); print(f'apply_XD: {rel}')

# ================================================================ auspac_baseline.m (SP.LD3a's launch rebase) and scenario_bands.m
rel = 'auspac/parity/auspac_baseline.m'; t = rd(rel)
t = rep(t, rel, "              'res_AU_PI_X', 'au_b_ecm_px', 'AU_P_X_STAR_L', '', 'AU_P_X_L';\n",
        f"              'res_AU_PI_XRES', 'au_pxr_ecm', 'AU_P_XRES_STAR_L', '', 'AU_P_XRES_L';   % PROGRAMME XD ({XDREF}): the three typed export laws [superseded: res_AU_PI_X]\n"
        "              'res_AU_PI_XAG', 'au_pxa_ecm', 'AU_P_XAG_STAR_L', '', 'AU_P_XAG_L';\n"
        "              'res_AU_PI_XNR', 'au_pxn_ecm', 'AU_P_XNR_STAR_L', '', 'AU_P_XNR_L';\n")
wr(rel, t); print(f'apply_XD: {rel}')
rel = 'auspac/scenario/scenario_bands.m'; t = rd(rel)
t = rep(t, rel, "'res_AU_PI_C','res_AU_PI_X','res_AU_I_GAP'", "'res_AU_PI_C','res_AU_PI_XRES','res_AU_PI_XAG','res_AU_PI_XNR','res_AU_I_GAP'")
wr(rel, t); print(f'apply_XD: {rel}')
print('apply_XD: DRY RUN -- every anchor found once, nothing written' if DRY else 'apply_XD: APPLIED')
