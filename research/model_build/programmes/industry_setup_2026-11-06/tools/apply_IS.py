#!/usr/bin/env python3
"""apply_IS.py -- programme IS (the 2026-11-06 industry-setup review; register §1.-1139; PREREG_IS.md): rows IS1-IS4 on a tree.
  IS1  the ABS reference year FOUND from the IPDs (auspac/auspac_ref_year.m) in build_sector_layer.m and fiscal.m
  IS2  the non-market IO contents = bridge x per-leg basis factor (auspac/nmk_io_contents.m) in supply.m and fiscal.m; the s_n closure retired
  IS3  AU_YHAT_DOM (the market-gap state's expenditure measure) reads non-resource non-farm exports and loses the mining-inventory gap-share change
  IS4  the non-market gap law's rho_nmk and beta_nmk_c ESTIMATED in supply.m (OLS, NW(4)); fiscal.m reads them from supply's parameter file
Usage: python3 apply_IS.py --root <tree>. Every anchor is asserted exactly once; nothing is written unless every edit applies. The two helper .m files
(auspac/auspac_ref_year.m, auspac/nmk_io_contents.m) are copied from the live tree when --root is a clone."""
import os, shutil, sys
REPO = '/Users/davidstephan/Documents/AUSPAC'
root = sys.argv[sys.argv.index('--root') + 1]
E = {}   # path -> [(old, new)]
def ed(path, old, new): E.setdefault(path, []).append((old, new))
TAG = 'ROW IS%d (programme IS, register §1.-1139)'

# ------------------------------------------------------------------ IS1: build_sector_layer.m
p = 'auspac/data/build_sector_layer.m'
ed(p, """% publishes no quarterly current-price industry VA. The price indices are re-based to the ABS REFERENCE YEAR, which is FOUND, not typed:
% chain-volume components add up exactly in the reference year, so it is the July-June year minimising |GDP - GVA - TLS - SD|.
gp = abs(P.q_gdp - P.q_gva - P.q_tls - P.q_sd) ./ P.q_gdp; best = Inf; ry = NaN;
for y = min(2015, year(pd(end)) - 1):year(pd(end))   % E1 (register 1.-715): the floor moves only when the data end before 2016
    w = (pd >= datetime(y-1, 7, 1)) & (pd <= datetime(y, 6, 30));
    % A2 (register 1.-715, the principal's ruling): under AUSPAC_DATA_END the LATEST complete July-June year, the year a real-time ABS vintage
    % would be referenced to (the final vintage's 2025-26 reference is invisible to a truncated build); unset = the minimum-gap rule, unchanged.
    if sum(w) == 4 && all(isfinite(gp(w))) && (mean(gp(w)) < best || isfinite(auspac_data_end())), best = mean(gp(w)); ry = y; end
end
assert(isfinite(ry), 'build_sector_layer M2: no complete July-June year found in the panel');""",
"""% publishes no quarterly current-price industry VA. The price indices are re-based to the ABS REFERENCE YEAR, which is FOUND, not typed: the year the
% ABS IPDs average 100 (""" + TAG % 1 + """, auspac_ref_year.m; A2 kept under AUSPAC_DATA_END). [superseded 2026-11-06, ROW IS1] the July-June year
% minimising |GDP - GVA - TLS - SD|: chain volumes also add up exactly in the years AFTER the reference year, so it chose 2025-26 on rounding.
gp = abs(P.q_gdp - P.q_gva - P.q_tls - P.q_sd) ./ P.q_gdp;
[ry, ryhow] = auspac_ref_year(pd, gp);
best = mean(gp((pd >= datetime(ry-1, 7, 1)) & (pd <= datetime(ry, 6, 30))));""")
ed(p, "fprintf('build_sector_layer M2: ABS reference year FOUND = %d-%02d (mean additivity gap %.2e of GDP); price indices re-based to 1 over it\\n', ry-1, mod(ry,100), best);",
      "fprintf('build_sector_layer M2: ABS reference year FOUND = %d-%02d by %s (mean additivity gap %.2e of GDP); price indices re-based to 1 over it\\n', ry-1, mod(ry,100), ryhow, best);   % " + TAG % 1)
# ------------------------------------------------------------------ IS1: fiscal.m
p = 'auspac/blocks/fiscal.m'
ed(p, """d2v_best = Inf; d2v_ry = NaN;
for d2v_y = min(2015, year(d2v_pd(end)) - 1):year(d2v_pd(end))   % E1 (register 1.-715): the floor moves only when the data end before 2016
    d2v_w = (d2v_pd >= datetime(d2v_y-1, 7, 1)) & (d2v_pd <= datetime(d2v_y, 6, 30));
    if sum(d2v_w) == 4 && all(isfinite(d2v_gp(d2v_w))) && (mean(d2v_gp(d2v_w)) < d2v_best || isfinite(auspac_data_end())), d2v_best = mean(d2v_gp(d2v_w)); d2v_ry = d2v_y; end   % A2: build_sector_layer.m's rule
end""", """d2v_ry = auspac_ref_year(d2v_pd, d2v_gp);   % """ + TAG % 1 + """: build_sector_layer.m's rule, ONE function (the IPDs average 100; A2 kept)""")
# ------------------------------------------------------------------ IS2 + IS4: fiscal.m
ed(p, """f5names = {'g_y','rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk', ...
           'w_gc','w_nm_g','w_gi','n_gi'};""", """f5names = {'g_y','rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk', ...
           'w_gc','w_nm_g','w_gi'};   % """ + TAG % 2 + """: n_gi left this port list -- au_n_gi is the IO bridge content x its basis factor, set below""")
ed(p, """assert(f5worst < 1e-12, 'fiscal: TIER B port failed, worst |diff| %.3e on %s', f5worst, f5worstname);""",
      """assert(f5worst < 1e-12, 'fiscal: TIER B port failed, worst |diff| %.3e on %s', f5worst, f5worstname);
is2 = nmk_io_contents(); set_param_value('au_n_gi', is2.gi);   % """ + TAG % 2 + """: the SAME function supply.m calls, so the two blocks agree
assert(abs(pval('au_n_gi') - is2.gi) < 1e-15, 'fiscal ROW IS2: au_n_gi did not land');""")
ed(p, """d8map = {'rho_nmk','au_rho_nmk'; 'beta_nmk_xed','au_beta_nmk_xed'; 'beta_nmk_c','au_beta_nmk_c'; ...""",
      """% """ + TAG % 4 + """: rho_nmk and beta_nmk_c are ESTIMATED in supply.m (run before this block, pilot step 4c) and READ here from its parameter file,
% the build_sector_layer.m pattern for au_kappa_qh; the four others stay production's.
is4_inc = fileread(fullfile('..', 'simulation', 'estimation', 'supply', 'parameter-values.inc'));
is4_val = @(nm) str2double(regexp(is4_inc, ['(?m)^' nm ' = ([-+0-9.eE]+);'], 'tokens', 'once'));
is4_rho = is4_val('au_rho_nmk'); is4_bc = is4_val('au_beta_nmk_c');
assert(isfinite(is4_rho) && isfinite(is4_bc), 'fiscal ROW IS4: au_rho_nmk / au_beta_nmk_c not found in the supply block''s parameter-values.inc');
d8map = {'rho_nmk','au_rho_nmk'; 'beta_nmk_xed','au_beta_nmk_xed'; 'beta_nmk_c','au_beta_nmk_c'; ...""")
ed(p, """    if ismember(d8map{k,1}, bgp_n10b.names), d8src = g_bgp_n10b; else, d8src = pprod_e(d8map{k,1}); end""",
      """    if ismember(d8map{k,1}, bgp_n10b.names), d8src = g_bgp_n10b; elseif strcmp(d8map{k,1}, 'rho_nmk'), d8src = is4_rho; elseif strcmp(d8map{k,1}, 'beta_nmk_c'), d8src = is4_bc; else, d8src = pprod_e(d8map{k,1}); end   % ROW IS4""")
ed(p, """fprintf(fid, '  %-24s = %+.16g   <- production rho_nmk\\n',       'au_rho_nmk',      pval('au_rho_nmk'));""",
      """fprintf(fid, '  %-24s = %+.16g   <- ESTIMATED in supply.m (ROW IS4), read from its parameter file\\n', 'au_rho_nmk', pval('au_rho_nmk'));""")
ed(p, """fprintf(fid, '  %-24s = %+.16g   <- production beta_nmk_c\\n',    'au_beta_nmk_c',   pval('au_beta_nmk_c'));""",
      """fprintf(fid, '  %-24s = %+.16g   <- ESTIMATED in supply.m (ROW IS4), read from its parameter file\\n', 'au_beta_nmk_c', pval('au_beta_nmk_c'));""")

# ------------------------------------------------------------------ IS2: supply.m
p = 'auspac/blocks/supply.m'
ed(p, """b82p = {'au_n_cnr','n_cnr'; 'au_n_crent','n_crent'; 'au_n_ib','n_ib'; ...
        'au_phi_mcapex_nmk','phi_mcapex_nmk'; 'au_n_ih','n_ih'; 'au_n_xoth','n_xoth'; ...
        'au_n_xres','n_xres'; 'au_n_xag','n_xag'; 'au_w_qn_nmk','w_qn_nmk'};""",
      """b82p = {'au_w_qn_nmk','w_qn_nmk'};   % """ + TAG % 2 + """: the nine contents left this port list (set from the IO bridge just below)""")
ed(p, """for b82r = {'au_n_gi','n_gi'; 'au_w_c','w_c'; 'au_s_crent','s_crent'; 'au_w_ib','w_ib'; ...""",
      """% ⭐ """ + TAG % 2 + """: the non-market contents are the IO bridge's, per purchasers' $ (nmk_io_contents.m). [superseded 2026-11-06, ROW IS2]
% production's values, each the bridge content x the closure scalar s_n = 1.270867, which put every non-government leg +27 % against government.
is2 = nmk_io_contents();
is2map = {'au_n_cnr', is2.cnr; 'au_n_crent', is2.crent; 'au_n_ib', is2.ib; 'au_phi_mcapex_nmk', is2.ibm; 'au_n_ih', is2.ih; ...
          'au_n_gi', is2.gi; 'au_n_xoth', is2.xoth; 'au_n_xres', is2.xres; 'au_n_xag', is2.xag};
for is2i = 1:size(is2map, 1)
    set_param_value(is2map{is2i, 1}, is2map{is2i, 2});
    assert(abs(pval(is2map{is2i, 1}) - is2map{is2i, 2}) < 1e-15, 'supply ROW IS2: %s did not land', is2map{is2i, 1});
end
assert(abs(pval('au_w_nm_g') - is2.g) < 1e-12, 'supply ROW IS2: au_w_nm_g (%.9f) is not the bridge''s n_g (%.9f)', pval('au_w_nm_g'), is2.g);
for b82r = {'au_w_c','w_c'; 'au_s_crent','s_crent'; 'au_w_ib','w_ib'; ...""")
ed(p, """assert(abs(b82Sp + b82farm - b82_w) < 1e-6, ...
    'supply C-A3-2 scale: S_p (%.9f) plus the farm leg (%.9f) does not reproduce au_w_qn_nmk (%.9f)', ...
    b82Sp, b82farm, b82_w);""",
      """% """ + TAG % 2 + """: the SCALE half of C-A3-2 is retired with s_n -- it asserted the closure s_n was built to force (S_p at the typed weights =
% w_qn_nmk); the level is the declared constant's (fiscal.m). The per-leg doubling checks below are unchanged (they hold at any scale).
fprintf('supply ROW IS2: S_p at the typed weights %.6f (w_qn_nmk %.6f; was 1 by the retired s_n closure)\\n', b82Sp + b82farm, b82_w);""")
for nm, src in (('n_cnr', 'n_cnr'), ('n_crent', 'the rent split of n_c'), ('n_ib', 'n_ibx'), ('n_ih', 'n_ih_io'), ('n_xoth', 'n_xoth'), ('n_xres', 'n_xres'), ('n_xag', 'n_xag')):
    ed(p, "fprintf(fid, '  au_%s = %%+.16g   <- production %s\\n', pval('au_%s'));" % (nm, nm, nm),
          "fprintf(fid, '  au_%s = %%+.16g   <- DERIVED: IO bridge %s x the basis factor (nmk_io_contents.m, ROW IS2)\\n', pval('au_%s'));" % (nm, src, nm))
ed(p, "fprintf(fid, '  au_phi_mcapex_nmk = %+.16g   <- production phi_mcapex_nmk (EQUAL to au_n_ib => dln_ib_m cancels)\\n', pval('au_phi_mcapex_nmk'));",
      "fprintf(fid, '  au_phi_mcapex_nmk = %+.16g   <- DERIVED: = au_n_ib, the business-investment content (nmk_io_contents.m, ROW IS2; dln_ib_m cancels)\\n', pval('au_phi_mcapex_nmk'));")
ed(p, "fprintf(fid, '  au_n_gi = %+.16g   <- production n_gi. ⛔ Live in the JOINT model via fiscal.mod,\\n', pval('au_n_gi'));",
      "fprintf(fid, '  au_n_gi = %+.16g   <- DERIVED: IO bridge n_gi_io x the basis factor (nmk_io_contents.m, ROW IS2); fiscal.m sets the same. Live in the JOINT model via fiscal.mod,\\n', pval('au_n_gi'));")
ed(p, "fprintf(fid, '   (`Unknown symbol: au_n_gi`). Declared in supply.mod too, and re-asserted, not set.\\n');",
      "fprintf(fid, '   (`Unknown symbol: au_n_gi`). Declared in supply.mod too, and set here from the same function.\\n');")
ed(p, "fprintf(fid, '  Every coefficient below is READ from production''s compiled object, never typed,\\n');",
      "fprintf(fid, '  The contents below are the IO bridge''s per purchasers'' $ (ROW IS2); au_w_qn_nmk is READ from production''s compiled object,\\n');")

# ------------------------------------------------------------------ IS4: supply.m (after the report header, where dbase and fid exist)
ed(p, """fprintf(fid, 'estimation range: %s..%s (DERIVED)\\n\\n', char(rangeOLS(1)), char(rangeOLS(end)));""",
      """fprintf(fid, 'estimation range: %s..%s (DERIVED)\\n\\n', char(rangeOLS(1)), char(rangeOLS(end)));
% ⭐⭐ """ + TAG % 4 + """: THE NON-MARKET GAP LAW'S SPEED AND MARKET LOADING, ESTIMATED (the coefficient rule: production's beta_nmk_c = +0.12 is
% rejected by the dd history). OLS of AU_YHAT_NMK_GAP(t) - beta_nmk_xed*AU_YHAT_US(t)/100 on AU_YHAT_NMK_GAP(t-1) and AU_YHAT_NM_DEM(t-1), no constant
% (HP-cycle gaps), 1995Q1 to the last finite quarter, Newey-West(4) standard errors; beta_nmk_xed stays production's (its joint estimate is t 0.46).
% Adopted when the ported beta_nmk_c is rejected against the estimate at |t| > 2 and 0 <= rho < 1 (PREREG_IS.md, fixed before the run); otherwise
% production's values stay and the result is printed. fiscal.m reads the adopted values from this block's parameter file.
is4_y = dbase.AU_YHAT_NMK_GAP.data; is4_d = dbase.AU_YHAT_NM_DEM.data; is4_u = dbase.AU_YHAT_US.data/100;   % AU_YHAT_US is PERCENT: the /100 visible
is4_q = strings(dbase.nobs, 1); for is4_i = 1:dbase.nobs, is4_q(is4_i) = string(strtrim(char(dbase.dates(is4_i)))); end
is4_t0 = find(is4_q == "1995Q1", 1); assert(~isempty(is4_t0), 'supply ROW IS4: 1995Q1 is not in dbase');
is4_t = (max(is4_t0, 2):dbase.nobs)'; is4_t = is4_t(isfinite(is4_y(is4_t)) & isfinite(is4_y(is4_t-1)) & isfinite(is4_d(is4_t-1)) & isfinite(is4_u(is4_t)));
assert(numel(is4_t) >= auspac_min_obs(100), 'supply ROW IS4: only %d quarters for the non-market gap law', numel(is4_t));
is4_Y = is4_y(is4_t) - pval('au_beta_nmk_xed')*is4_u(is4_t); is4_X = [is4_y(is4_t-1), is4_d(is4_t-1)];
is4_b = is4_X \\ is4_Y; is4_e = is4_Y - is4_X*is4_b; is4_XXi = inv(is4_X'*is4_X); is4_S = (is4_X.*is4_e)'*(is4_X.*is4_e);
for is4_L = 1:4, is4_w = 1 - is4_L/5; is4_G = (is4_X(is4_L+1:end,:).*is4_e(is4_L+1:end))'*(is4_X(1:end-is4_L,:).*is4_e(1:end-is4_L)); is4_S = is4_S + is4_w*(is4_G + is4_G'); end
is4_se = sqrt(diag(is4_XXi*is4_S*is4_XXi)); is4_ta = (is4_b(2) - pprod('beta_nmk_c'))/is4_se(2);
is4_ok = abs(is4_ta) > 2 && is4_b(1) >= 0 && is4_b(1) < 1; is4_msg = 'production kept'; if is4_ok, is4_msg = 'ADOPTED'; end
fprintf('supply ROW IS4: non-market gap law OLS %s..%s (%d q): rho %.4f (NW se %.4f), beta_c %.4f (NW se %.4f; t %.2f vs 0, %.2f vs production %.2f) -> %s\\n', ...
    is4_q(is4_t(1)), is4_q(is4_t(end)), numel(is4_t), is4_b(1), is4_se(1), is4_b(2), is4_se(2), is4_b(2)/is4_se(2), is4_ta, pprod('beta_nmk_c'), is4_msg);
if is4_ok
    set_param_value('au_rho_nmk', is4_b(1)); set_param_value('au_beta_nmk_c', is4_b(2));
    fprintf(fid, '=== ROW IS4 (programme IS, register §1.-1139): the non-market gap law, ESTIMATED -- OLS, NW(4), %d obs; beta_c rejected production''s %.2f at t %.2f ===\\n', numel(is4_t), pprod('beta_nmk_c'), is4_ta);
    fprintf(fid, '  au_rho_nmk               = %+.10f   <- ESTIMATED (NW t %.2f)\\n', pval('au_rho_nmk'), is4_b(1)/is4_se(1));
    fprintf(fid, '  au_beta_nmk_c            = %+.10f   <- ESTIMATED (NW t %.2f vs 0, %.2f vs production)\\n\\n', pval('au_beta_nmk_c'), is4_b(2)/is4_se(2), is4_ta);
end""")

# ------------------------------------------------------------------ IS3: supply.m (launch shares and C-E3 reconstruct on AU_X_NR; no AU_IV_M)
ed(p, """    'IH', dbase.AU_IH.data, 'G', dbase.AU_G.data, 'IG', dbase.AU_IG.data, 'X', dbase.AU_X.data, ...""",
      """    'IH', dbase.AU_IH.data, 'G', dbase.AU_G.data, 'IG', dbase.AU_IG.data, 'X', dbase.AU_X_NR.data, ...   % ROW IS3: the non-resource non-farm slice""")
ed(p, "e3dX   = e3dg(dbase.AU_X.data)    - e3gQ;", "e3dX   = e3dg(dbase.AU_X_NR.data) - e3gQ;   % ROW IS3 (programme IS, register §1.-1139)")
ed(p, "e3dIV  = [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_M.data)];   % ROW FS3 (R414, register §1.-1136): AU_IV_AG retired",
      "e3dIV  = [NaN; diff(dbase.AU_IV_GAP.data)];   % ROW IS3 (programme IS, register §1.-1139): AU_IV_M left AU_YHAT_DOM (ROW FS3 retired AU_IV_AG)")

# ------------------------------------------------------------------ IS3: supply.mod
p = 'auspac/blocks/supply.mod'
ed(p, """              + au_ldsh_x*(diff(log(AU_X)) - AU_G_QNM/100)
              - au_ldsh_m*(diff(log(AU_M)) - AU_G_QNM/100)
              + (AU_IV_GAP - AU_IV_GAP(-1))
              + (AU_IV_M   - AU_IV_M(-1));""", """              + au_ldsh_x*(diff(log(AU_X_NR)) - AU_G_QNM/100)
              - au_ldsh_m*(diff(log(AU_M)) - AU_G_QNM/100)
              + (AU_IV_GAP - AU_IV_GAP(-1));
  // ⭐ ROW IS3 (programme IS, register §1.-1139): the market-gap state's expenditure measure reads NON-RESOURCE NON-FARM exports (au_ldsh_x is now the
  // launch AU_X_NR/AU_YER share) and loses the mining-inventory gap-share change AU_IV_M - AU_IV_M(-1), which is not in GDP (mining inventories are
  // AU_BUF_M in AU_IV_L): resource and farm exports are mining and farm value added, netted here as mining capex already is in AU_YHAT_NM -- the
  // AU_IV_AG class ROW FS3 removed. [superseded 2026-11-06, ROW IS3] au_ldsh_x*(diff(log(AU_X)) - AU_G_QNM/100) + (AU_IV_M - AU_IV_M(-1)).""")
ed(p, """  //   identity would DOUBLE-COUNT the farm and mining cycles. Both stay where production puts
  //   them, in the expenditure-GROWTH object AU_YHAT_DOM below.""", """  //   identity would DOUBLE-COUNT the farm and mining cycles. Both stay where production puts
  //   them, in the expenditure-GROWTH object AU_YHAT_DOM below. [superseded 2026-11-06: ROW FS3 retired iv_ag; ROW IS3 took AU_IV_M out of
  //   AU_YHAT_DOM -- it is read only by the reporting AU_Q_DIV_L now]""")

# ------------------------------------------------------------------ IS3: build_dbase.m (the export split is built BEFORE the YDOM history)
p = 'auspac/data/build_dbase.m'
BLOCK = """BG3  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'abs_bop_goods_exports_cvm_2026q2.csv'), 'TextType', 'string', 'Delimiter', ','), 'abs_bop_goods_exports_cvm_2026q2.csv');
bk3  = @(s) str2double(extractBefore(s, 5))*4 + str2double(extractAfter(s, 6)) - 1;   % '2026-Q1' -> the qkey of 2026Q1
xr3  = zeros(numel(mk), 1);
for it3 = [1400 1450 1500]
    r3 = BG3.DATA_ITEM == it3 & ~ismissing(BG3.OBS_VALUE);
    assert(sum(r3) > 100, 'build_dbase ROW IG3: BOP item %d has only %d observations', it3, sum(r3));
    xr3 = xr3 + align_on(bk3(BG3.TIME_PERIOD(r3)), BG3.OBS_VALUE(r3), mk);
end
AU_X_RES = xr3 / M_PER_BN;                          % $m -> $bn, NaN wherever any of the three items is missing
AU_X_NR  = AU_X - AU_X_RES - AU_X_AG;   % ROW FS3 (R414, register §1.-1136): non-resource NON-FARM exports
"""
ed(p, BLOCK, "% [moved 2026-11-06, ROW IS3 (programme IS, register §1.-1139)] the AU_X_RES / AU_X_NR construction is above, before the AU_YHAT_DOM history reads it\n")
ed(p, """d5 = struct();
for f = {'lambda_iv','psi_iv','chi_ivag','chi_ivm','chi_ivmcap','w_qn_ag','ag_xag_c', ...""",
      "% ⭐ ROW IS3 (programme IS, register §1.-1139): the resource / non-resource export split (ROW IG3, unchanged), built here so AU_YHAT_DOM can read it\n"
      + BLOCK + "dXNR = dl(AU_X_NR);\n" + """d5 = struct();
for f = {'lambda_iv','psi_iv','chi_ivag','chi_ivm','chi_ivmcap','w_qn_ag','ag_xag_c', ...""")
ed(p, """    'IG', AU_IG, 'X', AU_X, 'M', AU_M, 'IB_M', AU_IB_M, 'YER', AU_YER));   % ROW NL4-E3 (R101(d)/R114):""",
      """    'IG', AU_IG, 'X', AU_X_NR, 'M', AU_M, 'IB_M', AU_IB_M, 'YER', AU_YER));   % ROW IS3: X = the non-resource non-farm slice. ROW NL4-E3 (R101(d)/R114):""")
ed(p, """            + e3.x  *fin(dX(t)  - m5.g_x/100) ...
            - e3.m  *fin(dM(t)  - m5.g_m/100) ...
            + (IVG(t) - IVG(t-1)) + (IVM(t) - IVM(t-1));""", """            + e3.x  *fin(dXNR(t) - m5.g_x/100) ...
            - e3.m  *fin(dM(t)  - m5.g_m/100) ...
            + (IVG(t) - IVG(t-1));   % ROW IS3 (programme IS, register §1.-1139): non-resource non-farm exports; AU_IV_M out (it stays in AU_Q_DIV_L)""")

# ------------------------------------------------------------------ IS3: ydom_launch_shares.m (documentation of the X field)
p = 'auspac/ydom_launch_shares.m'
ed(p, "% L: a struct with numeric COLUMN fields HH_COR, IB, IH, G, IG, X, M, IB_M, YER -- the nine dbase",
      "% L: a struct with numeric COLUMN fields HH_COR, IB, IH, G, IG, X, M, IB_M, YER (ROW IS3, register §1.-1139: both callers pass X = AU_X_NR, the\n% non-resource non-farm exports AU_YHAT_DOM reads, so s.x = au_ldsh_x is that slice's share) -- the nine dbase")

# ------------------------------------------------------------------ apply (all or nothing)
new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw in edits:
        c = t.count(old); assert c == 1, '%s: anchor found %d times: %r' % (path, c, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_IS: %-40s %2d edits' % (path, len(E[path])))
if os.path.abspath(root) != REPO:
    for h in ('auspac/auspac_ref_year.m', 'auspac/nmk_io_contents.m'):
        shutil.copy(os.path.join(REPO, h), os.path.join(root, h)); print('apply_IS: copied', h)
print('apply_IS: DONE')
