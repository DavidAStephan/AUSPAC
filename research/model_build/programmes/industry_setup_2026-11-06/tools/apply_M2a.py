#!/usr/bin/env python3
"""apply_M2a.py -- row M2(a) (ruling R418, register §1.-1146; DESIGNS_FOR_PRINCIPAL.md §10; PREREG_ISB.md Addendum M, the four choices as recommended):
agriculture leaves the non-mining market investment host and its capital stock, as it already left market VA and hours (FS3).
  (1) the quarterly farm GFCF history: data/build_farm_gfcf_q.py (ABS 5204 T64 FY totals, Denton PFD on farm GVA) -> data/farm_gfcf_q.csv, read
      by build_dbase.m as AU_IB_AG ($bn); AU_IB_NM = the ABS non-mining series MINUS AU_IB_AG
  (2) AU_IB_AG is EXOGENOUS in the joint, projected by the baseline at AU_IV_FARM's rule (FS3: the launch value at trend growth)
  (3) AU_IB keeps it (AU_IB = AU_IB_M + AU_IB_NM + AU_IB_AG), and so do AU_YER, AU_ABS (identities) and AU_REST_DEM's history; AU_IB_NM's PAC host
      is re-estimated on the ex-farm series by the pilot; the capital stocks follow the flows: AU_KB_NM ex-farm (the SP.KS June benchmarks are
      ABS k_nonmining_market MINUS the farm stock), a farm stock AU_KB_AG = (1 - au_delta_k)*AU_KB_AG(-1) + AU_IB_AG + res_AU_KB_AG on ABS T63's
      farm net capital stock, AU_KB = AU_KB_NM + exp(AU_KM_L) + AU_KB_AG + res_AU_KB (so AU_K and aggregate potential keep farm capital)
  (4) every DEMAND reader of AU_IB_NM reads AU_IB_NM + AU_IB_AG at the unchanged weights (the non-mining content): the two import-adjusted
      demand indices, the market-output demand AU_Q_NMK_DEM_L and its history in supply.m
The class-table and LR business-investment legs read AU_IB (they read AU_IB_M + AU_IB_NM, which is now ex-farm); the IO-account check's
investment leg reads AU_IB - AU_IB_M when the dump carries AU_IB.
Usage: python3 apply_M2a.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T = 'ROW M2(a) (ruling R418, register §1.-1146; review M2)'
IBX = '(AU_IB_NM + AU_IB_AG)'

# ------------------------------------------------------------------ build_dbase.m
p = 'auspac/data/build_dbase.m'
ed(p, "AU_IB_NM   = T.au_nm_investment_cvm / M_PER_BN;      % $m -> $bn\n",
      "AU_IB_NM   = T.au_nm_investment_cvm / M_PER_BN;      % $m -> $bn\n"
      "% ⭐ " + T + ": farm GFCF leaves the non-mining market flow (market VA and hours exclude farm since FS3). AU_IB_AG = data/farm_gfcf_q.csv\n"
      "% (ABS 5204 T64 FY totals, Denton PFD on farm GVA: there is no quarterly ABS farm GFCF; chain volumes are not additive, so the subtraction is an\n"
      "% approximation, disclosed). [superseded 2026-11-07, ROW M2(a)] AU_IB_NM included agriculture (about 13 % of it in 1995, 4.2 % in 2025).\n"
      "M2F = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'farm_gfcf_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'farm_gfcf_q.csv');\n"
      "m2k = str2double(extractBefore(M2F.TIME_PERIOD, 5))*4 + str2double(extractAfter(M2F.TIME_PERIOD, '-Q')) - 1;\n"
      "AU_IB_AG = align_on(m2k, M2F.ib_ag_cvm, mk) / M_PER_BN;\n"
      "m2_nm0 = AU_IB_NM; assert(all(isfinite(AU_IB_AG(isfinite(m2_nm0)))), 'build_dbase ROW M2(a): farm GFCF is missing where AU_IB_NM is finite');\n"
      "AU_IB_NM = AU_IB_NM - AU_IB_AG;\n"
      "m2f = find(isfinite(m2_nm0), 1); m2l = find(isfinite(m2_nm0), 1, 'last');\n"
      "fprintf('build_dbase ROW M2(a): farm GFCF out of AU_IB_NM -- share %.1f %% at %d, %.1f %% at launch; AU_IB_NM ex-farm %.2f -> %.2f $bn\\n', ...\n"
      "    100*AU_IB_AG(m2f)/m2_nm0(m2f), m2f, 100*AU_IB_AG(m2l)/m2_nm0(m2l), AU_IB_NM(m2f), AU_IB_NM(m2l));\n")
ed(p, "AU_KB   = pim_stock_end(AU_IB_M + AU_IB_NM, delta_k, m8_v('k_market'), m8_a, (1 - sh_dw)*kabs_q);\n",
      "AU_KB   = pim_stock_end(AU_IB_M + AU_IB_NM + AU_IB_AG, delta_k, m8_v('k_market'), m8_a, (1 - sh_dw)*kabs_q);   % " + T + ": k_market keeps farm, so its flow does\n")
ed(p, "ks_on = ~strcmp(getenv('AUSPAC_KS_STOCKS'), '0'); ks_KM = nan(size(AU_IB_M));\n",
      "ks_on = ~strcmp(getenv('AUSPAC_KS_STOCKS'), '0'); ks_KM = nan(size(AU_IB_M));\n"
      "% ⭐ " + T + ": the farm net capital stock (ABS 5204 T63, at each June, from data/farm_gfcf_q.csv) is a FOURTH SP.KS stock, and the non-mining market\n"
      "% benchmark is ABS k_nonmining_market MINUS it (the flow AU_IB_NM is ex-farm above). AU_KB = AU_KB_NM + KM + AU_KB_AG, still ABS k_market at every June.\n"
      "% The AUSPAC_KS_STOCKS=0 control path does not build the farm stock (AU_KB_AG stays NaN there).\n"
      "AU_KB_AG = nan(size(AU_IB_M));\n"
      "m2kj = ~ismissing(M2F.k_ag_june) & isfinite(double(M2F.k_ag_june)); m2ky = str2double(extractBefore(M2F.TIME_PERIOD(m2kj), 5)); m2kv = double(M2F.k_ag_june(m2kj));\n"
      "m8_C.k_ag = nan(height(m8_C), 1); [m2in, m2loc] = ismember(m8_C.year, m2ky); m8_C.k_ag(m2in) = m2kv(m2loc(m2in));\n"
      "m8_C.k_nm_exag = m8_C.k_nonmining_market - m8_C.k_ag;\n")
ed(p, "    ks_cols = {'k_nonmining_market', 'k_dwellings', 'k_mining'}; ks_flow = {AU_IB_NM, AU_IH, AU_IB_M}; ks_dlt = {delta_k, delta_h, pprod('delta_k_m')};\n"
      "    ks_stk = cell(1, 3); ks_bq = cell(1, 3); ks_bn = cell(1, 3); ks_by = cell(1, 3);\n"
      "    for ks_j = 1:3\n",
      "    ks_cols = {'k_nm_exag', 'k_dwellings', 'k_mining', 'k_ag'}; ks_flow = {AU_IB_NM, AU_IH, AU_IB_M, AU_IB_AG}; ks_dlt = {delta_k, delta_h, pprod('delta_k_m'), delta_k};   % " + T + "\n"
      "    ks_stk = cell(1, 4); ks_bq = cell(1, 4); ks_bn = cell(1, 4); ks_by = cell(1, 4);\n"
      "    for ks_j = 1:4\n")
ed(p, "    AU_KB_NM = ks_stk{1}; AU_KH = ks_stk{2}; ks_KM = ks_stk{3};\n    AU_KB = AU_KB_NM + ks_KM; AU_K = AU_KB + AU_KH;\n",
      "    AU_KB_NM = ks_stk{1}; AU_KH = ks_stk{2}; ks_KM = ks_stk{3}; AU_KB_AG = ks_stk{4};\n    AU_KB = AU_KB_NM + ks_KM + AU_KB_AG; AU_K = AU_KB + AU_KH;   % " + T + ": + the farm stock\n")
ed(p, "    ks_names = {'AU_KB_NM', 'AU_KH', 'AU_KM'}; ks_dev = zeros(1, 3); ks_agr = zeros(1, 3);\n    for ks_j = 1:3\n",
      "    ks_names = {'AU_KB_NM', 'AU_KH', 'AU_KM', 'AU_KB_AG'}; ks_dev = zeros(1, 4); ks_agr = zeros(1, 4);\n    for ks_j = 1:4\n")
ed(p, "    ks_agg = max(abs(AU_KB - AU_KB_NM - ks_KM), [], 'omitnan');\n",
      "    ks_agg = max(abs(AU_KB - AU_KB_NM - ks_KM - AU_KB_AG), [], 'omitnan');   % " + T + "\n")
ed(p, "    kabs_q, AU_IB_M + AU_IB_NM + AU_IH, delta_k, delta_h,", "    kabs_q, AU_IB_M + AU_IB_NM + AU_IB_AG + AU_IH, delta_k, delta_h,")
ed(p, "AU_REST_DEM = AU_YER - AU_HH_COR - AU_IB_M - AU_IB_NM - AU_IH - AU_X + AU_M - AU_G - AU_IG;\n",
      "AU_REST_DEM = AU_YER - AU_HH_COR - AU_IB_M - AU_IB_NM - AU_IB_AG - AU_IH - AU_X + AU_M - AU_G - AU_IG;   % " + T + ": farm GFCF stays out of the remainder\n")
ed(p, "AU_IAD_L = iadw.c   *log(AU_HH_COR) + iadw.ibnm*log(AU_IB_NM) + iadw.ibm*log(AU_IB_M) ...\n",
      "AU_IAD_L = iadw.c   *log(AU_HH_COR) + iadw.ibnm*log(AU_IB_NM + AU_IB_AG) + iadw.ibm*log(AU_IB_M) ...   % " + T + ": farm GFCF at the non-mining content\n")
ed(p, "AU_IAD_E_L = iadw.e.c   *log(AU_HH_COR) + iadw.e.ibnm*log(AU_IB_NM) + iadw.e.ibm*log(AU_IB_M) ...\n",
      "AU_IAD_E_L = iadw.e.c   *log(AU_HH_COR) + iadw.e.ibnm*log(AU_IB_NM + AU_IB_AG) + iadw.e.ibm*log(AU_IB_M) ...\n")
ed(p, "AU_IB = AU_IB_M + AU_IB_NM;                          % total business investment",
      "AU_IB = AU_IB_M + AU_IB_NM + AU_IB_AG;               % total business investment (" + T + ": + farm)")
ed(p, "         'AU_X_RES', 'AU_X_NR', 'AU_MN_DOM', 'AU_XR_M', 'AU_BUF_M', 'AU_X_RES_O', 'AU_X_RES_O_EST'};",
      "         'AU_X_RES', 'AU_X_NR', 'AU_MN_DOM', 'AU_XR_M', 'AU_BUF_M', 'AU_X_RES_O', 'AU_X_RES_O_EST', 'AU_IB_AG', 'AU_KB_AG'};")
ed(p, "                 AU_X_RES AU_X_NR AU_MN_DOM AU_XR_M AU_BUF_M AU_X_RES_O AU_X_RES_O_EST], q1, names);",
      "                 AU_X_RES AU_X_NR AU_MN_DOM AU_XR_M AU_BUF_M AU_X_RES_O AU_X_RES_O_EST AU_IB_AG AU_KB_AG], q1, names);   % " + T)

# ------------------------------------------------------------------ the blocks
p = 'auspac/blocks/exports.mod'
ed(p, "AU_IB_M\nAU_IB_NM\nAU_IH\nAU_G\n", "AU_IB_M\nAU_IB_NM\nAU_IB_AG   // " + T + ": farm GFCF, exogenous (data/farm_gfcf_q.csv), a foreign read\nAU_IH\nAU_G\n")
ed(p, "  AU_IB = AU_IB_M + AU_IB_NM;\n", "  // " + T + ": total business investment keeps farm GFCF. [superseded 2026-11-07] AU_IB_M + AU_IB_NM\n  AU_IB = AU_IB_M + AU_IB_NM + AU_IB_AG;\n")
p = 'auspac/blocks/imports.mod'
ed(p, "AU_HH_COR\nAU_IB_NM\nAU_IB_M\nAU_IH\n", "AU_HH_COR\nAU_IB_NM\nAU_IB_AG   // " + T + ": farm GFCF, a foreign read\nAU_IB_M\nAU_IH\n")
ed(p, "w_iad_ibnm*log(AU_IB_NM)", "w_iad_ibnm*log(" + IBX + ")")
ed(p, "w_iad_e_ibnm*log(AU_IB_NM)", "w_iad_e_ibnm*log(" + IBX + ")")
p = 'auspac/blocks/supply.mod'
ed(p, "AU_HD_GAP\nAU_KB_NM\nAU_WDR_DD\n", "AU_HD_GAP\nAU_KB_NM\nAU_KB_AG   // " + T + ": the farm capital stock\nAU_WDR_DD\n")
ed(p, "AU_IB_M\nAU_IB_NM\nAU_IH\nAU_NSUP_L\n", "AU_IB_M\nAU_IB_NM\nAU_IB_AG   // " + T + ": farm GFCF, exogenous, a foreign read\nAU_IH\nAU_NSUP_L\n")
ed(p, "res_AU_KB_NM\n", "res_AU_KB_NM\nres_AU_KB_AG   // " + T + "\n")
ed(p, "  AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB;\n",
      "  // " + T + ": + the farm stock, so AU_K (aggregate potential) keeps farm capital. [superseded 2026-11-07] AU_KB_NM + exp(AU_KM_L) + res_AU_KB\n"
      "  AU_KB = AU_KB_NM + exp(AU_KM_L) + AU_KB_AG + res_AU_KB;\n")
ed(p, "  AU_KB_NM = (1 - au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM;\n",
      "  AU_KB_NM = (1 - au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM;\n\n"
      "  // " + T + ": the farm capital stock, the AU_KB_NM law on the farm flow (history: build_dbase.m's SP.KS fourth stock on ABS T63; the\n"
      "  // residual carries the depreciation wedge between benchmarks, zero in projection).\n"
      "  [name='AU_KB_AG']\n  AU_KB_AG = (1 - au_delta_k)*AU_KB_AG(-1) + AU_IB_AG + res_AU_KB_AG;\n")
ed(p, "      + au_n_ib*AU_IB_NM + au_phi_mcapex_nmk*AU_IB_M + au_n_ih*AU_IH\n",
      "      + au_n_ib*" + IBX + " + au_phi_mcapex_nmk*AU_IB_M + au_n_ih*AU_IH   // " + T + ": farm GFCF at the non-mining content\n")
p = 'auspac/blocks/supply.m'
ed(p, "dbase.AU_IB_NM.data", "(dbase.AU_IB_NM.data + dbase.AU_IB_AG.data)", 6)
ed(p, "     'AU_KB_NM', 'AU_WDR_DD', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A\n",
      "     'AU_KB_NM', 'AU_KB_AG', 'AU_WDR_DD', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A; " + T + ": AU_KB_AG\n")

# ------------------------------------------------------------------ the identities layer and the baseline
p = 'auspac/simulation/identities/model.inc'
ed(p, "AU_IB_M + AU_IB_NM + AU_IH", "AU_IB_M + AU_IB_NM + AU_IB_AG + AU_IH", 2)
p = 'auspac/simulation/identities/exogenous.inc'
ed(p, "\tAU_XUSD_W\n", "\tAU_XUSD_W\n\tAU_IB_AG\n")
p = 'auspac/parity/auspac_baseline.m'
ed(p, "        if ~isempty(jf), lvf = Xterm(last).data(jf); assert(isfinite(lvf), 'auspac_baseline ROW FS3: AU_IV_FARM has no launch value'); X0(:, jf) = lvf * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)'); end\n",
      "        if ~isempty(jf), lvf = Xterm(last).data(jf); assert(isfinite(lvf), 'auspac_baseline ROW FS3: AU_IV_FARM has no launch value'); X0(:, jf) = lvf * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)'); end\n"
      "        jb = find(strcmp(exon, 'AU_IB_AG'), 1);   % " + T + ": farm GFCF, exogenous, at AU_IV_FARM's rule (the launch value at trend growth)\n"
      "        if ~isempty(jb), lvb = Xterm(last).data(jb); assert(isfinite(lvb) && lvb > 0, 'auspac_baseline ROW M2(a): AU_IB_AG has no positive launch value'); X0(:, jb) = lvb * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)'); end\n")

# ------------------------------------------------------------------ the instruments that read business investment
p = 'auspac/parity/shock_legs.m'
ed(p, "dib = @(s1, s0) 100*(log(s1.AU_IB_M(rs).data + s1.AU_IB_NM(rs).data) ...\n                   - log(s0.AU_IB_M(rs).data + s0.AU_IB_NM(rs).data));\n",
      "% " + T + ": total business investment is AU_IB (mining + non-mining ex-farm + farm). [superseded 2026-11-07] AU_IB_M + AU_IB_NM, which is now ex-farm.\n"
      "dib = @(s1, s0) 100*(log(s1.AU_IB(rs).data) - log(s0.AU_IB(rs).data));\n")
ed(p, " 'business_investment_pct',        'AU_IB_M+AU_IB_NM',  @(a,b) dib(a,b)\n", " 'business_investment_pct',        'AU_IB',             @(a,b) dib(a,b)\n")
p = 'auspac/probes/lr_probe.m'
ed(p, "    unit = '%';  ok = has('AU_IB_M','AU_IB_NM');\n    if ok, x = 100*(log(P1.AU_IB_M + P1.AU_IB_NM) - log(P0.AU_IB_M + P0.AU_IB_NM)); end\n",
      "    unit = '%';  ok = has('AU_IB');   % " + T + ": AU_IB keeps farm; AU_IB_M + AU_IB_NM is ex-farm\n    if ok, x = dl('AU_IB'); end\n")
ed(p, "VARS = {'AU_YER','AU_YSTAR_L','AU_N','AU_K','AU_KB_NM','AU_HH_COR','AU_IB_M','AU_IB_NM',", "VARS = {'AU_YER','AU_YSTAR_L','AU_N','AU_K','AU_KB_NM','AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IB',")
p = 'auspac/probes/io_account_probe.m'
ed(p, "V = {'AU_YER','AU_HH_COR','AU_C_RENT_K','AU_IB_M','AU_IB_NM',", "V = {'AU_YER','AU_HH_COR','AU_C_RENT_K','AU_IB_M','AU_IB_NM','AU_IB',")
p = 'auspac/aux/check_io_account.py'
ed(p, "'ibnm': x['AU_IB_NM'],", "'ibnm': (x['AU_IB'] - x['AU_IB_M']) if 'AU_IB' in x else x['AU_IB_NM'],")

p = 'auspac/parity/tot_parking.m'   # found by the first light run (ISEL2: the pilot's T5b wall is STALE on a new identity component, as it says)
ed(p, "REF_EXOG = {'AU_REST_DEM'};   % exogenous — contributes zero to the difference by construction\n",
      "REF_EXOG = {'AU_REST_DEM', 'AU_IB_AG'};   % exogenous — contributes zero to the difference by construction (AU_IB_AG: farm GFCF, ROW M2(a), R418, register §1.-1146)\n")

p = 'auspac/gates/pilot_gate.m'   # found by the second light run (ISEL3: WALL 7 leg (c) benchmarked KB_NM on k_nonmining_market, which keeps farm)
ed(p, 'ks7_KB = dbase.AU_KB.data; ks7_KH = dbase.AU_KH.data; ks7_KN = dbase.AU_KB_NM.data; ks7_KM = ks7_KB - ks7_KN;\n',
      'ks7_KB = dbase.AU_KB.data; ks7_KH = dbase.AU_KH.data; ks7_KN = dbase.AU_KB_NM.data; ks7_KA = dbase.AU_KB_AG.data; ks7_KM = ks7_KB - ks7_KN - ks7_KA;   % ROW M2(a) (R418, register §1.-1146): AU_KB = KB_NM + KM + the farm stock\n    ks7_rA = residuals.res_AU_KB_AG.data;   % ROW M2(a) (R418, register §1.-1146)\n')
ed(p, '    ks7_bi = ks7_bi(ks7_fb); ks7_Cb = ks7_C(ks7_fb, :);\n',
      "    ks7_bi = ks7_bi(ks7_fb); ks7_Cb = ks7_C(ks7_fb, :);\n    % ROW M2(a) (R418, register §1.-1146): the farm net capital stock (ABS 5204 T63, data/farm_gfcf_q.csv) at each June; KB_NM's benchmark is k_nonmining_market MINUS it\n    ks7_F = readtable(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'data', 'farm_gfcf_q.csv'), 'CommentStyle', '#', 'TextType', 'string');\n    ks7_Fj = isfinite(double(ks7_F.k_ag_june)); ks7_Fy = str2double(extractBefore(ks7_F.TIME_PERIOD(ks7_Fj), 5)); ks7_Fv = double(ks7_F.k_ag_june(ks7_Fj));\n    [ks7_Fin, ks7_Floc] = ismember(ks7_Cb.year, ks7_Fy); assert(all(ks7_Fin), 'pilot_gate WALL 7 (ROW M2(a) (R418, register §1.-1146)): a June benchmark year has no farm stock');\n    ks7_kag = ks7_Fv(ks7_Floc);\n")
ed(p, '    ks7_lv = [max(abs(ks7_KN(ks7_bi) - ks7_Cb.k_nonmining_market/1000)), max(abs(ks7_KH(ks7_bi) - ks7_Cb.k_dwellings/1000)), ...\n              max(abs(ks7_KB(ks7_bi) - ks7_Cb.k_market/1000)), max(abs(ks7_KM(ks7_bi) - ks7_Cb.k_mining/1000))];\n',
      '    ks7_lv = [max(abs(ks7_KN(ks7_bi) - (ks7_Cb.k_nonmining_market - ks7_kag)/1000)), max(abs(ks7_KH(ks7_bi) - ks7_Cb.k_dwellings/1000)), ...\n              max(abs(ks7_KB(ks7_bi) - ks7_Cb.k_market/1000)), max(abs(ks7_KM(ks7_bi) - ks7_Cb.k_mining/1000)), max(abs(ks7_KA(ks7_bi) - ks7_kag/1000))];   % ROW M2(a) (R418, register §1.-1146): KB_NM ex-farm; + the farm stock\n')
ed(p, "KB(k_market) %.2e  KM(KB-KB_NM vs k_mining) %.2e| (wall 1e-9 $bn) : %s\\n'",
      "KB(k_market) %.2e  KM(KB-KB_NM-KB_AG vs k_mining) %.2e  KB_AG(farm) %.2e| (wall 1e-9 $bn) : %s\\n'")
ed(p, "    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post)))];   % ROW RV2.3: res_AU_KB is the two-stock identity's residual\n    ks7_oka = all(ks7_a(1:2) < 1e-9) && ks7_a(3) < 1e-6;\n",
      "    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post))), max(abs(ks7_rA(ks7_post)))];   % ROW RV2.3: res_AU_KB is the stock identity's residual; ROW M2(a) (R418, register §1.-1146): + res_AU_KB_AG\n    ks7_oka = all(ks7_a([1 2 4]) < 1e-9) && ks7_a(3) < 1e-6;\n")
ed(p, "max|res_AU_KB| (RV2.3 identity, wall 1e-6) %.2e (walls 1e-9 / 1e-6) : %s\\n', ...\n",
      "max|res_AU_KB| (RV2.3 identity, wall 1e-6) %.2e  max|res_AU_KB_AG| %.2e (walls 1e-9 / 1e-6) : %s\\n', ...\n")
ed(p, '    ks7_sp = zeros(1, 3); ks7_ny = 0;\n',
      '    ks7_sp = zeros(1, 4); ks7_ny = 0;\n')
ed(p, '        ks7_sp = max(ks7_sp, [max(ks7_wN) - min(ks7_wN), max(ks7_wH) - min(ks7_wH), max(ks7_wM) - min(ks7_wM)]); ks7_ny = ks7_ny + 1;\n',
      '        ks7_wA = ks7_rA(ks7_s) ./ ks7_KA(ks7_lg);   % ROW M2(a) (R418, register §1.-1146)\n        ks7_sp = max(ks7_sp, [max(ks7_wN) - min(ks7_wN), max(ks7_wH) - min(ks7_wH), max(ks7_wM) - min(ks7_wM), max(ks7_wA) - min(ks7_wA)]); ks7_ny = ks7_ny + 1;\n')
ed(p, "res_AU_KB per KB(-1) (RV2.3 identity) %.2e (wall 1e-9) : %s\\n', ks7_ny, ks7_sp, string(ks7_okb));\n",
      "res_AU_KB per KB(-1) (RV2.3 identity) %.2e  KB_AG %.2e (wall 1e-9) : %s\\n', ks7_ny, ks7_sp, string(ks7_okb));\n")

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw, n in edits:
        c = t.count(old); assert c == n, '%s: anchor found %d times (want %d): %r' % (path, c, n, old[:100]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_M2a: %-42s %2d edits' % (path, len(E[path])))
print('apply_M2a: DONE')
