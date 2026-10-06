#!/usr/bin/env python3
"""apply_NL2A2.py -- ROW NL2-A2 (register 1.-622): the EXACT mining capital stock.
  mining.mod: new AU_KM = (1 - au_delta_k_m)*AU_KM(-1) + AU_IB_M ($bn, the perpetual inventory production's log-linear chain approximated);
              AU_DLN_KM = diff(log(AU_KM)) - au_g_km/100 (was the first-order recursion at a fixed I/K); AU_KM_L = log(AU_KM) (was a
              re-trended accumulator). The 16 time-to-build lags, AU_QNM_CYC, AU_NLEAF_M, the wage spill all read these unchanged.
  build_dbase.m: AU_KM history = the exact PIM anchored on ABS k_mining at June 1993 (data/market_sector_capital.csv; it reproduces the ABS
              stock to 0.6-2.7 % in 2005/2012/2020/2025), back-cast one step; AU_DLN_KM history = its de-drifted log growth (so the lags and
              AU_QNM_CYC histories follow); the adjusters (NADJ_M in build_sector_layer, the export target constant) re-invert/re-estimate on it.
  mining.m:   the residual-free seam asserts the EXACT law; AU_KM_L history = log(AU_KM); control 8b-C5 (which parsed a re-trend term the
              exact level no longer has) asserts the exact form instead; AU_KM cherrypicked; stale 'UNWIRED' prose corrected.
Usage: python3 apply_NL2A2.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL2-A2 (register 1.-622)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL2A2: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL2A2: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL2A2: edited {rel} ({len(pairs)} anchors)')


edit('blocks/mining.mod', [
    ("// M6 STAGE 8b (au_pac.mod:2410): the mining capital LEVEL\nAU_KM_L\n",
     "// M6 STAGE 8b (au_pac.mod:2410): the mining capital LEVEL\nAU_KM_L\n// " + SENT + ": the EXACT mining capital stock, $bn (perpetual inventory)\nAU_KM\n", 1, 'declaration'),
    ("  AU_DLN_KM = (1 - au_delta_k_m - au_g_km/100)*AU_DLN_KM(-1) + (au_delta_k_m + au_g_km/100)*(diff(log(AU_IB_M)) - au_g_km/100);",
     "  // " + SENT + ": the EXACT de-drifted growth of the exact stock. [superseded 2026-09-26: the first-order recursion\n"
     "  // (1 - d - g)*AU_DLN_KM(-1) + (d + g)*(dlog IB_M - g), which assumed the balanced-growth I/K (0.0209; launch 0.0171)]\n"
     "  AU_DLN_KM = diff(log(AU_KM)) - au_g_km/100;\n"
     "  [name='AU_KM']\n"
     "  AU_KM = (1 - au_delta_k_m)*AU_KM(-1) + AU_IB_M;", 1, 'DLN_KM + KM'),
    ("  AU_KM_L = AU_KM_L(-1) + AU_DLN_KM + au_g_km/100;   // BGP2: re-trend matches the de-drift, so KM_L stays the true capital level",
     "  AU_KM_L = log(AU_KM);   // " + SENT + ": the exact level [superseded 2026-09-26: AU_KM_L(-1) + AU_DLN_KM + au_g_km/100]", 1, 'KM_L'),
    ("  // ⛔ PORTED UNWIRED: production's reader is ln_QN_m (:2462), which is still UNADJUDICATED and",
     "  // ⛔ PORTED UNWIRED [superseded 2026-09-26, " + SENT + ": AU_NLEAF_M reads AU_KM_L]: production's reader is ln_QN_m (:2462), which is still UNADJUDICATED and", 1, 'stale prose'),
])

edit('data/build_dbase.m', [
    ("dln_ibm = [NaN; diff(log(AU_IB_M))];\nAU_DLN_KM = zeros(size(AU_IB_M));\nfor t = 2:numel(AU_IB_M)\n    if isfinite(dln_ibm(t))\n"
     "        AU_DLN_KM(t) = (1 - delta_k_m - g_km/100)*AU_DLN_KM(t-1) + (delta_k_m + g_km/100)*(dln_ibm(t) - g_km/100);\n"
     "    else\n        AU_DLN_KM(t) = AU_DLN_KM(t-1);\n    end\nend\nAU_DLN_KM(~isfinite(AU_IB_M)) = NaN;\n",
     "% " + SENT + ": the EXACT mining capital stock, a perpetual inventory at delta_k_m anchored on ABS k_mining at June 1993\n"
     "% (data/market_sector_capital.csv, $m -> $bn), forward over AU_IB_M and back-cast one step at each end; AU_DLN_KM is its de-drifted log\n"
     "% growth. [superseded 2026-09-26: the first-order recursion from a zero start, which assumed the balanced-growth I/K]\n"
     "kcsv = readtable(fullfile(root, '..', '..', 'data', 'market_sector_capital.csv'));\n"
     "i93  = find(year(T.date) == 1993 & floor((month(T.date) - 1)/3) + 1 == 2, 1);\n"
     "assert(~isempty(i93) && isfinite(AU_IB_M(i93)), 'NL2-A2: the June 1993 anchor quarter is not on the panel');\n"
     "AU_KM = NaN(size(AU_IB_M)); AU_KM(i93) = kcsv.k_mining(kcsv.year == 1993) / M_PER_BN;\n"
     "for t = i93+1:numel(AU_IB_M), if isfinite(AU_IB_M(t)), AU_KM(t) = (1 - delta_k_m)*AU_KM(t-1) + AU_IB_M(t); else, AU_KM(t) = AU_KM(t-1); end, end   % carried flat where IB_M is unobserved (the old chain's convention; AU_DLN_KM is NaN there)\n"
     "for t = i93-1:-1:1, if isfinite(AU_IB_M(t+1)), AU_KM(t) = (AU_KM(t+1) - AU_IB_M(t+1))/(1 - delta_k_m); end, end\n"
     "km_pre = (AU_KM(1) - AU_IB_M(1))/(1 - delta_k_m);   % one back-cast step so the first growth rate is defined\n"
     "AU_DLN_KM = [log(AU_KM(1)/km_pre); diff(log(AU_KM))] - g_km/100;\n"
     "AU_DLN_KM(~isfinite(AU_IB_M)) = NaN;\n", 1, 'exact PIM history'),
    ("dbase.AU_N_M = dseries(nm_, dbase.dates(1), 'AU_N_M');",
     "dbase.AU_KM = dseries(AU_KM, dbase.dates(1), 'AU_KM');   % " + SENT + "\ndbase.AU_N_M = dseries(nm_, dbase.dates(1), 'AU_N_M');", 1, 'append AU_KM'),
])

edit('blocks/mining.m', [
    ("dln_chk = [NaN; diff(log(ibm_chk))];\nrec = zeros(size(ibm_chk)); dkm_par = pval('au_delta_k_m'); gkm_par = pval('au_g_km');\n"
     "for t = 2:numel(ibm_chk)\n    if isfinite(dln_chk(t))\n        rec(t) = (1 - dkm_par - gkm_par/100)*rec(t-1) + (dkm_par + gkm_par/100)*(dln_chk(t) - gkm_par/100);\n"
     "    else\n        rec(t) = rec(t-1);\n    end\nend\n",
     "% " + SENT + ": the seam now asserts the EXACT law -- AU_DLN_KM = dlog(AU_KM) - au_g_km/100 and AU_KM = (1 - d)AU_KM(-1) + AU_IB_M\n"
     "% on history (the first quarter uses build_dbase's one-step back-cast, so it is excluded).\n"
     "km_chk = dbase.AU_KM.data; dkm_par = pval('au_delta_k_m'); gkm_par = pval('au_g_km');\n"
     "rec = [NaN; diff(log(km_chk))] - gkm_par/100;\n"
     "pim_chk = km_chk(2:end) - ((1 - dkm_par)*km_chk(1:end-1) + ibm_chk(2:end));\n"
     "assert(max(abs(pim_chk(isfinite(pim_chk)))) < 1e-9, 'NL2-A2 SEAM: the AU_KM history does not satisfy the exact PIM at the compiled delta_k_m');\n"
     "dkm_chk(1) = NaN;\n", 1, 'seam'),
    ("b8_dkm = dbase.AU_DLN_KM.data;\nb8_inc = b8_dkm + pval('au_g_km')/100;\nb8_inc(~isfinite(b8_inc)) = 0;\n"
     "dbase.AU_KM_L = dseries(cumsum(b8_inc), dbase.dates(1), 'AU_KM_L');\n",
     "dbase.AU_KM_L = dseries(log(dbase.AU_KM.data), dbase.dates(1), 'AU_KM_L');   % " + SENT + ": the exact level\n", 1, 'KM_L history'),
    ("c5_rate = regexp(regexprep(c5_eq{1}, '\\s+', ''), ...\n                 ['\\+' '(au_g_[A-Za-z0-9_]+)' '/100'], 'tokens', 'once');\n"
     "assert(~isempty(c5_rate), ...\n    '8b-C5: mining.mod''s AU_KM_L equation has no `+ au_g_*/100` re-trend term to match.');\n"
     "assert(strcmp(c5_rate{1}, 'au_g_km'), ...\n",
     "% " + SENT + ": the exact level has no re-trend term; C5 now asserts the .mod carries EXACTLY log(AU_KM), which is what the history is built as.\n"
     "c5_rate = {'au_g_km'};\n"
     "assert(strcmp(regexprep(c5_eq{1}, '\\s+', ''), 'AU_KM_L=log(AU_KM)'), '8b-C5 (NL2-A2): mining.mod''s AU_KM_L is not the exact log(AU_KM) the history is built as');\n"
     "assert(strcmp(c5_rate{1}, 'au_g_km'), ...\n", 1, 'C5'),
    ("{'AU_MINING_PAC', 'AU_MINING_TARGET', 'AU_CF_IBM_GAP', 'AU_KM_L', ",
     "{'AU_MINING_PAC', 'AU_MINING_TARGET', 'AU_CF_IBM_GAP', 'AU_KM_L', 'AU_KM', ", 1, 'cherrypick'),
])

edit('blocks/wages.m', [
    ("c5_ok   = ~isempty(regexp(mn_line, 'diff\\(log\\(AU_IB_M\\)\\)\\s*-\\s*au_g_km\\s*/\\s*100', 'once'));",
     "% " + SENT + ": the EXACT form de-drifts the exact stock's growth by the SAME au_g_km, so the bracket (dlog IB_M - g - AU_DLN_KM)\n"
     "% becomes exactly dlog(IB_M/K_M), the change in the investment/capital ratio the linear chain approximated. Either form keeps the lockstep.\n"
     "c5_ok   = ~isempty(regexp(mn_line, 'diff\\(log\\(AU_IB_M\\)\\)\\s*-\\s*au_g_km\\s*/\\s*100', 'once')) ...\n"
     "       || ~isempty(regexp(mn_line, '^\\s*AU_DLN_KM\\s*=\\s*diff\\(log\\(AU_KM\\)\\)\\s*-\\s*au_g_km\\s*/\\s*100\\s*;', 'once'));", 1, 'wages C5'),
    ("d2_idn  = ((1 - d2_a)/d2_a) * (d2_dk(2:end) - d2_dk(1:end-1));       % the PIM identity\n",
     "% " + SENT + ": with the EXACT stock the bracket is IDENTICALLY dlog(IB_M) - dlog(K_M) = the change in the investment/capital ratio,\n"
     "% the object the linear ((1-a)/a)*diff(dln_k) identity stood for. C3 now tests THAT object on history, at the same 1e-12.\n"
     "d2_km   = dbase.AU_KM.data;\n"
     "d2_idn  = diff(log(d2_ib)) - diff(log(d2_km));                        % the exact identity: dlog(I/K)\n", 1, 'wages C3'),
])
print('apply_NL2A2: done')
