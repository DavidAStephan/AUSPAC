% build_sector_layer -- STAGE M1 (register 1.-510): the HISTORY of the five sector value-added levels, their add-factors and the wedge to GDP.
% RUN BY run_pilot AFTER THE LAST BLOCK, because it reads series every block writes (AU_QNM_CYC mining, AU_Q_NMK_L fiscal, the supply gaps).
% Reads data/sector_va_panel.csv (ABS 5206 T6, built by data/build_sector_va_panel.m) and auspac/data/dbase_updated.mat; writes back to it.
% ⛔ NOTHING IS ESTIMATED OR TYPED: au_kappa_qh and au_w_qn_nm are READ from the compiled production model, as the supply block reads them.
here = fileparts(mfilename('fullpath')); root = fileparts(here);
dbase = dseries(fullfile(here, 'dbase_updated.mat'));
P = auspac_cut(readtable(fullfile(fileparts(root), 'data', 'sector_va_panel.csv'), 'TextType', 'string'), 'sector_va_panel.csv');   % E1 (register 1.-715)
PJ = jsondecode(fileread(fullfile(fileparts(root), 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
wnm = pprod('w_qn_nm');
% ROW IG4 (register 1.-548): kappa_qh is the SUPPLY block's compiled value (IMPOSED 1), read from its cherrypicked parameter file -- one source, not production's 0.95
kq4 = regexp(fileread(fullfile(root, 'simulation', 'estimation', 'supply', 'parameter-values.inc')), 'au_kappa_qh = ([-+0-9.eE]+);', 'tokens', 'once');
assert(~isempty(kq4), 'build_sector_layer ROW IG4: au_kappa_qh not found in the supply block''s parameter-values.inc'); kqh = str2double(kq4{1});
n = dbase.nobs; d0 = dbase.dates(1);
% the panel's quarter, as a dseries date string, -> row of dbase
pd = datetime(P.date, 'InputFormat', 'yyyy-MM-dd'); pq = string(year(pd)) + "Q" + string(quarter(pd));
dq = strings(n, 1); for i = 1:n, dq(i) = string(strtrim(char(dbase.dates(i)))); end
[tf, loc] = ismember(dq, pq);
assert(sum(tf) >= auspac_min_obs(120), 'build_sector_layer: only %d dbase quarters found in the ABS panel', sum(tf));
col = @(nm) local_col(P.(nm), tf, loc, n) / 1000;                 % $m -> $bn, the units of AU_YER
QM = col('q_mining'); QNM = col('q_market'); QNMK = col('q_nonmarket'); QDW = col('q_dwellings'); QAG = col('q_ag');
g = @(nm) dbase.(nm).data;
lag1 = @(x) [NaN; x(1:end-1)];
lawM   = g('AU_QNM_CYC') + g('AU_QM_TREND') + (1 - pprod('kappa_qk_m'))*(g('AU_ELS_L') - g('AU_QM_TREND')) + g('AU_QM_GAP');   % the labour leg at 1-kappa_qk_m (= au_x_qm_leff, READ)
lawNM  = g('AU_QN_NM_L') + g('AU_YHAT_NM_DEM')/wnm;
if any(strcmp(dbase.name, 'AU_Q_NMK_L')), lawNMK = g('AU_Q_NMK_L'); else, lawNMK = log(QNMK); fprintf('build_sector_layer: PRE-FISCAL PASS (ROW NL5-D1) -- AU_QADJ_NMK placeholder, the final pass overwrites\n'); end   % ROW NL5-D1: AU_Q_NMK_L is fiscal's OWN compiled output, absent on the cold pre-fiscal-pass dbase
lawDW  = kqh*lag1(g('AU_KDW_L')) + (1-kqh)*g('AU_ELS_L') + g('AU_YHAT_DW_GAP');
lawAG  = g('AU_ELS_L') + g('AU_YHAT_AG_GAP');
S = {'AU_Q_M', QM, lawM, 'AU_QADJ_M'; 'AU_Q_NM', QNM, lawNM, 'AU_QADJ_NM'; 'AU_Q_NMK', QNMK, lawNMK, 'AU_QADJ_NMK'; ...
     'AU_Q_DW', QDW, lawDW, 'AU_QADJ_DW'; 'AU_Q_AG', QAG, lawAG, 'AU_QADJ_AG'};
% ROW DP5 (R142, register 1.-683) CONTROL C-DP5: build_dbase.m put AU_Q_NM on the dbase for the employment block (PILOT 7b); the
% layer's series (the same panel column) must equal it wherever both are finite, or the host was estimated on a different object.
if any(strcmp(dbase.name, 'AU_Q_NM'))
    qpre5 = dbase.AU_Q_NM.data; ok5 = isfinite(qpre5) & isfinite(QNM);
    assert(sum(ok5) >= auspac_min_obs(100) && max(abs(qpre5(ok5) - QNM(ok5))) < 1e-10, 'build_sector_layer ROW DP5 C-DP5: the pre-block AU_Q_NM (build_dbase) differs from the layer''s (max %.3e over %d q)', max(abs(qpre5(ok5) - QNM(ok5))), sum(ok5));
    fprintf('build_sector_layer ROW DP5 C-DP5: pre-block AU_Q_NM = the layer''s to %.1e over %d quarters\n', max(abs(qpre5(ok5) - QNM(ok5))), sum(ok5));
end
tot = zeros(n, 1);
fprintf('build_sector_layer: sector | finite quarters | add-factor first/last | its slope over the last 40 q (%%/q; ~0 means the LAW carries the sector''s trend)\n');
for k = 1:size(S, 1)
    q = S{k, 2}; adj = log(q) - S{k, 3}; ok = isfinite(adj);
    q(~ok) = NaN; adj(~ok) = NaN;
    assert(sum(ok) >= auspac_min_obs(100), 'build_sector_layer: %s has only %d finite quarters', S{k, 1}, sum(ok));
    dbase.(S{k, 1}) = dseries(q,   d0, S{k, 1});
    dbase.(S{k, 4}) = dseries(adj, d0, S{k, 4});
    i1 = find(ok, 1); i2 = find(ok, 1, 'last'); sl = 100*(adj(i2) - adj(max(i1, i2-40)))/min(40, i2-i1);
    fprintf('  %-9s %3d  adj %+9.5f .. %+9.5f   slope %+8.4f\n', S{k, 1}, sum(ok), adj(i1), adj(i2), sl);
    tot = tot + q;
end
wedge = g('AU_YER') - tot;
dbase.AU_Q_WEDGE = dseries(wedge, d0, 'AU_Q_WEDGE');
okw = isfinite(wedge); i2 = find(okw, 1, 'last');
fprintf('  wedge (GDP - five sectors): %.3f $bn = %.3f %% of GDP at %s; sample range %.2f .. %.2f %% of GDP\n', wedge(i2), 100*wedge(i2)/dbase.AU_YER.data(i2), ...
        char(dbase.dates(i2)), 100*min(wedge(okw)./dbase.AU_YER.data(okw)), 100*max(wedge(okw)./dbase.AU_YER.data(okw)));
assert(all(wedge(okw)./dbase.AU_YER.data(okw) > 0.02 & wedge(okw)./dbase.AU_YER.data(okw) < 0.12), ...
       'build_sector_layer: GDP - GVA is outside 2..12 %% of GDP somewhere -- units or a wrong sector column');
% ===================================================================================== STAGE M2 (register 1.-511): THE EXACT NOMINAL LAYER
% History of every M2 identity, computed with the SAME formulas as simulation/identities/model.inc (they are residual-free, so the pilot gate's
% replication wall checks this file against that one). ⛔ Sector PRICES are the model's own deflator laws (principal's decision 2): the ABS
% publishes no quarterly current-price industry VA. The price indices are re-based to the ABS REFERENCE YEAR, which is FOUND, not typed: the year the
% ABS IPDs average 100 (ROW IS1 (programme IS, register §1.-1139), auspac_ref_year.m; A2 kept under AUSPAC_DATA_END). [superseded 2026-11-06, ROW IS1] the July-June year
% minimising |GDP - GVA - TLS - SD|: chain volumes also add up exactly in the years AFTER the reference year, so it chose 2025-26 on rounding.
gp = abs(P.q_gdp - P.q_gva - P.q_tls - P.q_sd) ./ P.q_gdp;
[ry, ryhow] = auspac_ref_year(pd, gp);
best = mean(gp((pd >= datetime(ry-1, 7, 1)) & (pd <= datetime(ry, 6, 30))));
refq = string(year(pd((pd >= datetime(ry-1, 7, 1)) & (pd <= datetime(ry, 6, 30))))) + "Q" + string(quarter(pd((pd >= datetime(ry-1, 7, 1)) & (pd <= datetime(ry, 6, 30)))));
rw = ismember(dq, refq); assert(sum(rw) == 4, 'build_sector_layer M2: the reference year is not inside dbase');
fprintf('build_sector_layer M2: ABS reference year FOUND = %d-%02d by %s (mean additivity gap %.2e of GDP); price indices re-based to 1 over it\n', ry-1, mod(ry,100), ryhow, best);   % ROW IS1 (programme IS, register §1.-1139)
piss = pprod('pi_ss_au'); ptr = nan(n, 1); ptr(1) = 0; tdev = g('AU_PITAR_DEV');
for t = 2:n, ptr(t) = ptr(t-1) + piss + tdev(t); end
dbase.AU_PTREND_L = dseries(ptr, d0, 'AU_PTREND_L');
star = g('AU_P_STAR_L');
PL = struct('M', g('AU_P_QM_L') + ptr, 'NM', g('AU_P_QNM_L'), 'NMK', g('AU_P_QG_L') + star, 'DW', g('AU_P_QDW_LEVEL') + ptr, ...
            'C', g('AU_P_C_L') + star, 'IB', g('AU_P_IB_L') + star, 'IH', g('AU_P_IH_L') + star, 'X', g('AU_P_X_L') + star, 'IMP', g('AU_P_M_L') + star);
fn = fieldnames(PL); PA = struct();
for k = 1:numel(fn)
    m = mean(PL.(fn{k})(rw)); assert(isfinite(m), 'build_sector_layer M2: price level %s is not finite over the reference year', fn{k});
    PA.(fn{k}) = -m; dbase.(['AU_PADJ_' fn{k}]) = dseries(-m*ones(n, 1), d0, ['AU_PADJ_' fn{k}]);
end
% ⭐ ROW DV (R403, register §1.-1113): AU_VN_DW no longer adds AU_P_STAR_L, the belief's cumulated gap to the target, which left dwellings the one nominal VA price on the
% belief. Its HISTORY goes into a TIME-VARYING AU_PADJ_DW (the IG7a pattern of AU_PADJ_C), so AU_VN_DW is unchanged on history; the projection holds it at launch.
assert(all(isfinite(star)), 'build_sector_layer ROW DV: AU_P_STAR_L is not finite on the whole sample');
PA.DW = PA.DW - mean(star(rw)) + star; dbase.AU_PADJ_DW = dseries(PA.DW, d0, 'AU_PADJ_DW');
% ROW IG7a (register 1.-568) IG7a-D: the consumption deflator's HISTORY is the ABS HFCE IPD (A2303940R), so AU_PADJ_C is TIME-VARYING there,
% carried backward from its first finite value and forward from its last; the projection holds it (exogenous levels are held).
% It reaches only the nominal reporting layer (AU_EN_C and its sums) and the household-income identity, which build_dbase built on the
% same series, so that identity holds exactly on history.
[hd_ig7, hv_ig7] = get_series('A2303940R'); hk_ig7 = year(hd_ig7)*4 + quarter(hd_ig7) - 1;
dk_ig7 = zeros(n, 1); for i = 1:n, dk_ig7(i) = str2double(extractBefore(dq(i), 'Q'))*4 + str2double(extractAfter(dq(i), 'Q')) - 1; end
ipd_ig7 = nan(n, 1); [tf_ig7, lo_ig7] = ismember(dk_ig7, hk_ig7); ipd_ig7(tf_ig7) = hv_ig7(lo_ig7(tf_ig7));
pa_ig7 = 100*log(ipd_ig7/100) - PL.C; f1_ig7 = find(isfinite(pa_ig7), 1); f2_ig7 = find(isfinite(pa_ig7), 1, 'last');
assert(~isempty(f1_ig7) && f2_ig7 - f1_ig7 > auspac_min_obs(100), 'build_sector_layer ROW IG7a: the HFCE IPD and the consumption price overlap in too few quarters');
pa_ig7(1:f1_ig7-1) = pa_ig7(f1_ig7); pa_ig7(f2_ig7+1:end) = pa_ig7(f2_ig7);
PA.C = pa_ig7; dbase.AU_PADJ_C = dseries(pa_ig7, d0, 'AU_PADJ_C');
fprintf('build_sector_layer ROW IG7a-D: AU_PADJ_C time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\n', char(dq(f1_ig7)), char(dq(f2_ig7)), min(pa_ig7), max(pa_ig7), pa_ig7(end));
% ⭐ ROW SP.H2b (register §1.-926): agriculture has no price LAW; its VA price history is the SP.P1d agriculture deflator through a TIME-VARYING
% add-factor AU_PADJ_AG on the market price (the IG7a pattern of AU_PADJ_C): 100*log defl_agriculture - its reference-year mean - AU_P_QNM_L, carried
% flat beyond the data and held on the projection, where the farm price moves with the market price. [superseded 2026-10-20, row SP.H2b] VN_AG
% priced at the market deflator (AU_PADJ_NM).
h2b_T = auspac_cut(readtable(fullfile(root, '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), 'au_industry_deflators_q.csv');
[h2b_tf, h2b_lo] = ismember(dq, h2b_T.date); h2b_ag = nan(n, 1); h2b_ag(h2b_tf) = 100*log(h2b_T.defl_agriculture(h2b_lo(h2b_tf)));
assert(all(isfinite(h2b_ag(rw))), 'build_sector_layer ROW SP.H2b: the agriculture deflator does not cover the reference year');
% ⭐ REVIEW ROW 1.6 (R434 delegation, register §1.-1169; first review A5): the farm VA price's REFERENCE is a mix of the farm export deflator
% (AU_P_XAG_L + AU_P_STAR_L, programme XD) and the market VA price, at the export share of farm production au_w_ag_x = 0.70 (CALIBRATED: ABARES puts
% the exported share of Australian agricultural production at about 70 per cent), so a world farm-price move lands in FARM nominal VA and not in
% the market sector's residual. The add-factor still makes the history the agriculture deflator exactly. Where the export deflator has no history
% the reference is the market price. [superseded] the market VA price alone (PL.NM).
r16_w = 0.70; r16_x = g('AU_P_XAG_L') + g('AU_P_STAR_L'); r16_ref = (1 - r16_w)*PL.NM + r16_w*r16_x; r16_ref(~isfinite(r16_x)) = PL.NM(~isfinite(r16_x));
fprintf('build_sector_layer REVIEW ROW 1.6: farm VA price reference = %.2f x the farm export deflator + %.2f x the market VA price (%d quarters with the export deflator)\n', r16_w, 1 - r16_w, nnz(isfinite(r16_x)));
pa_ag = h2b_ag - mean(h2b_ag(rw)) - r16_ref; f1_ag = find(isfinite(pa_ag), 1); f2_ag = find(isfinite(pa_ag), 1, 'last');
assert(~isempty(f1_ag) && f2_ag - f1_ag > auspac_min_obs(100), 'build_sector_layer ROW SP.H2b: the agriculture deflator and the market price overlap in too few quarters');
pa_ag(1:f1_ag-1) = pa_ag(f1_ag); pa_ag(f2_ag+1:end) = pa_ag(f2_ag);
PL.AG = r16_ref; PA.AG = pa_ag; dbase.AU_PADJ_AG = dseries(pa_ag, d0, 'AU_PADJ_AG');
% ⭐ ROW SP.H3 (register §1.-929, audit H3): the nominal EXPENDITURE layer on the ABS 5206 implicit price deflators. Government consumption and public
% investment were priced at the non-market VA price, business investment and imports at their LAW levels (parked on the laws, R282/R283); each now
% reads a TIME-VARYING add-factor on history = 100*log IPD - its reference-year mean - the model's price level, carried flat beyond the data and held on
% the projection (the IG7a pattern of AU_PADJ_C). The laws are untouched; only this layer reads the add-factors. [superseded 2026-10-20, row SP.H3]
% constant add-factors (AU_PADJ_NMK for G and IG).
h3_T = auspac_cut(readtable(fullfile(root, '..', 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string'), 'abs_expenditure_deflators_q.csv');
[h3_tf, h3_lo] = ismember(dq, h3_T.date);
PL.G = PL.NMK; PL.IG = PL.NMK;
for h3_c = {{'G', 'ipd_g', 'AU_PADJ_G'}, {'IG', 'ipd_ig', 'AU_PADJ_IG'}, {'IB', 'ipd_ib', 'AU_PADJ_IB'}, {'IMP', 'ipd_m', 'AU_PADJ_IMP'}}
    h3 = h3_c{1}; h3_l = nan(n, 1); h3_l(h3_tf) = 100*log(h3_T.(h3{2})(h3_lo(h3_tf)));
    assert(all(isfinite(h3_l(rw))), 'build_sector_layer ROW SP.H3: %s does not cover the reference year', h3{2});
    h3_pa = h3_l - mean(h3_l(rw)) - PL.(h3{1}); h3_f1 = find(isfinite(h3_pa), 1); h3_f2 = find(isfinite(h3_pa), 1, 'last');
    assert(~isempty(h3_f1) && h3_f2 - h3_f1 > auspac_min_obs(100), 'build_sector_layer ROW SP.H3: %s and the model price overlap in too few quarters', h3{2});
    h3_pa(1:h3_f1-1) = h3_pa(h3_f1); h3_pa(h3_f2+1:end) = h3_pa(h3_f2);
    PA.(h3{1}) = h3_pa; dbase.(h3{3}) = dseries(h3_pa, d0, h3{3});
    fprintf('build_sector_layer ROW SP.H3: %s time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\n', h3{3}, char(dq(h3_f1)), char(dq(h3_f2)), min(h3_pa), max(h3_pa), h3_pa(end));
end
fprintf('build_sector_layer ROW SP.H2b: AU_PADJ_AG time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\n', char(dq(f1_ag)), char(dq(f2_ag)), min(pa_ag), max(pa_ag), pa_ag(end));
px = @(f) exp((PL.(f) + PA.(f))/100);
VN = [QM.*px('M'), QNM.*px('NM'), QNMK.*px('NMK'), QDW.*px('DW'), QAG.*px('AG')]; vnm = {'AU_VN_M','AU_VN_NM','AU_VN_NMK','AU_VN_DW','AU_VN_AG'};
for k = 1:5, dbase.(vnm{k}) = dseries(VN(:, k), d0, vnm{k}); end
gvan = sum(VN, 2); dbase.AU_GVAN = dseries(gvan, d0, 'AU_GVAN'); dbase.AU_PGVA = dseries(gvan ./ (g('AU_YER') - wedge), d0, 'AU_PGVA');
shn = {'AU_SH_M','AU_SH_NM','AU_SH_NMK','AU_SH_DW','AU_SH_AG'};
for k = 1:5, dbase.(shn{k}) = dseries(VN(:, k) ./ gvan, d0, shn{k}); end
EN = [g('AU_HH_COR').*px('C'), g('AU_IB').*px('IB'), g('AU_IH').*px('IH'), g('AU_G').*px('G'), g('AU_IG').*px('IG'), g('AU_X').*px('X'), g('AU_M').*px('IMP')];
enm = {'AU_EN_C','AU_EN_IB','AU_EN_IH','AU_EN_G','AU_EN_IG','AU_EN_X','AU_EN_M'};
for k = 1:7, dbase.(enm{k}) = dseries(EN(:, k), d0, enm{k}); end
% ⭐ PROGRAMME XD (row XD1, register §1.-1166): nominal exports BY TYPE. Resource (SA BOP current prices) and farm (the bundle's SA nominal) are the data
% (data/export_prices_by_type_q.csv); non-resource is AU_EN_X's residual, so the three add up to AU_EN_X EXACTLY. Each AU_PADJ_X<i> is TIME-VARYING on
% history (100 log(nominal / volume) - the model's price level; the NR one also carries the residual volume's chain non-additivity), carried flat
% beyond the data and held on the projection (the IG7a pattern of AU_PADJ_C).
xdT = auspac_cut(readtable(fullfile(root, '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
[xd_tf, xd_lo] = ismember(dq, xdT.date); xd_nres = nan(n, 1); xd_nag = nan(n, 1);
xd_nres(xd_tf) = xdT.n_res_sa(xd_lo(xd_tf))/1000; xd_nag(xd_tf) = xdT.n_ag_sa(xd_lo(xd_tf))/1000;   % $m -> $bn
XDN = struct('XRES', xd_nres, 'XAG', xd_nag, 'XNR', EN(:, 6) - xd_nres - xd_nag);
XDQ = struct('XRES', g('AU_X_RES'), 'XAG', g('AU_X_AG'), 'XNR', g('AU_X_NR')); XDE = struct('XRES', 'AU_EN_X_RES', 'XAG', 'AU_EN_X_AG', 'XNR', 'AU_EN_X_NR');
xd_sum = zeros(n, 1);
for xd_c = {'XRES', 'XAG', 'XNR'}
    xk = xd_c{1}; xpl = g(['AU_P_' xk '_L']) + star;
    xpa = 100*log(XDN.(xk)./XDQ.(xk)) - xpl; xf1 = find(isfinite(xpa), 1); xf2 = find(isfinite(xpa), 1, 'last');
    assert(~isempty(xf1) && xf2 - xf1 > auspac_min_obs(100), 'build_sector_layer PROGRAMME XD: %s nominal and price overlap in too few quarters', xk);
    xpa(1:xf1-1) = xpa(xf1); xpa(xf2+1:end) = xpa(xf2);
    dbase.(['AU_PADJ_' xk]) = dseries(xpa, d0, ['AU_PADJ_' xk]);
    xen = XDQ.(xk).*exp((xpl + xpa)/100); dbase.(XDE.(xk)) = dseries(xen, d0, XDE.(xk)); xd_sum = xd_sum + xen;
    fprintf('build_sector_layer PROGRAMME XD: AU_PADJ_%s time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\n', xk, char(dq(xf1)), char(dq(xf2)), min(xpa), max(xpa), xpa(end));
end
xd_ok = isfinite(xd_sum) & isfinite(EN(:, 6)) & isfinite(XDN.XRES) & isfinite(XDN.XAG);
assert(nnz(xd_ok) > auspac_min_obs(100) && max(abs(xd_sum(xd_ok) - EN(xd_ok, 6))) < 1e-9*max(abs(EN(xd_ok, 6))), ...
       'build_sector_layer PROGRAMME XD: the typed nominal exports do not add up to AU_EN_X on history (max %.3e $bn)', max(abs(xd_sum(xd_ok) - EN(xd_ok, 6))));
idn = sum(EN(:, 1:6), 2) - EN(:, 7); idr = g('AU_HH_COR') + g('AU_IB') + g('AU_IH') + g('AU_G') + g('AU_IG') + g('AU_X') - g('AU_M');
yen = idn .* g('AU_YER') ./ idr; dbase.AU_YEN = dseries(yen, d0, 'AU_YEN'); dbase.AU_PGDP = dseries(yen ./ g('AU_YER'), d0, 'AU_PGDP');
she = {'AU_SHE_C','AU_SHE_IB','AU_SHE_IH','AU_SHE_G','AU_SHE_IG','AU_SHE_X','AU_SHE_M'}; SHE = EN ./ yen;
for k = 1:7, dbase.(she{k}) = dseries(SHE(:, k), d0, she{k}); end
% ⭐⭐ CONTROL C-SHE (ROW NL5-D2v, R104), GATED to the FINAL pass (ROW NL5-D1): at PRE-pass time fiscal's
% parameter-values.inc still holds the PREVIOUS pilot run's au_she_gx0 (or a placeholder on a cold checkout) --
% fiscal has not run YET this pilot, so the lockstep would fail on every pre-pass rather than test anything.
if ~strcmp(getenv('AUSPAC_LAYER_PASS'), 'pre')
c_she_ein = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};
c_she_ok = true(n, 1);
for c_she_k = 1:numel(c_she_ein), c_she_ok = c_she_ok & isfinite(g(c_she_ein{c_she_k})); end
c_she_ok(2:end) = c_she_ok(2:end) & c_she_ok(1:end-1); c_she_ok(1) = false;
c_she_t1 = find(c_she_ok, 1, 'last');
assert(~isempty(c_she_t1), 'build_sector_layer C-SHE: no finite fiscal window recomputed');
c_she_fis = regexp(fileread(fullfile(root, 'simulation', 'estimation', 'fiscal', 'parameter-values.inc')), 'au_she_gx0 = ([-+0-9.eE]+);', 'tokens', 'once');
assert(~isempty(c_she_fis), 'build_sector_layer C-SHE: au_she_gx0 not found in the fiscal block''s parameter-values.inc');
c_she_val = str2double(c_she_fis{1});
c_she_id = dbase.AU_SHE_G.data(c_she_t1) + dbase.AU_SHE_IG.data(c_she_t1);
assert(abs(c_she_val - c_she_id) < 1e-10, ...
    'build_sector_layer C-SHE (ROW NL5-D2v): fiscal.m''s au_she_gx0 (%.12f) does not equal (AU_SHE_G+AU_SHE_IG) at its own e7t1 (%s, %.12f)', ...
    c_she_val, char(dbase.dates(c_she_t1)), c_she_id);
fprintf('build_sector_layer C-SHE (ROW NL5-D2v): au_she_gx0 %.12f == SHE_G+SHE_IG(%s) %.12f (diff %.3e)\n', c_she_val, char(dbase.dates(c_she_t1)), c_she_id, abs(c_she_val-c_she_id));
else
fprintf('build_sector_layer C-SHE: skipped on the PRE-FISCAL PASS (ROW NL5-D1) -- fiscal has not run yet this pilot, so parameter-values.inc is stale\n');
end
dbase.AU_SHE_REST = dseries(1 - sum(SHE(:, 1:6), 2) + SHE(:, 7), d0, 'AU_SHE_REST');
dbase.AU_TBN_GDP = dseries(100*(SHE(:, 6) - SHE(:, 7)), d0, 'AU_TBN_GDP');   % PHASE F (2026-09-22): the nominal trade balance, percent of nominal GDP
iL = find(isfinite(gvan) & isfinite(yen), 1, 'last');
fprintf('  at %s: nominal VA shares  mining %.3f | market %.3f | non-market %.3f | dwellings %.3f | farm %.3f   (sum %.12f)\n', char(dbase.dates(iL)), VN(iL, :)./gvan(iL), sum(VN(iL, :)./gvan(iL)));
fprintf('  at %s: implicit deflators  GVA %.4f | GDP(E) %.4f  (1 = the reference year)   nominal GDP(E) %.1f $bn vs real %.1f\n', char(dbase.dates(iL)), gvan(iL)/(dbase.AU_YER.data(iL)-wedge(iL)), yen(iL)/dbase.AU_YER.data(iL), yen(iL), dbase.AU_YER.data(iL));
fprintf('  (ROW SP.H2b) the export (SP.H2a) and mining, dwellings, non-market and farm (SP.H2b) VA price histories are DATA; the nominal expenditure layer values government consumption, public investment, business investment and imports at their ABS 5206 IPDs through time-varying add-factors (SP.H3; their laws run underneath, R282/R283). [superseded 2026-10-20] the model-law mining and export price LEVELS ran far ahead of the data. AU_P_QM_L %+.0f, AU_P_X_L %+.0f log points since 1993.\n', dbase.AU_P_QM_L.data(iL), dbase.AU_P_X_L.data(iL));
% ===================================================================================== STAGES M3/M4 (register 1.-512): SECTOR EMPLOYMENT
% The three Leontief leaves in LEVELS, centred on the LAUNCH WINDOW (the last 12 finite quarters -- the 'rebase' doctrine: a level normalisation
% is taken at launch), the sector employment levels, market employment as the residual, and production's four-sector composite gap.
% ROW IG5 (register 1.-553) IG5-D: the heads are ABS DATA (build_dbase); the shares are the SUPPLY block's compiled values (read from its parameter file, one
% source); each leaf's HISTORY is the level its head implies, and its add-factor AU_NADJ_* is TIME-VARYING on history (it carries the
% care-economy and farm trends the Leontief leg does not), held at its launch value on the projection (exogenous levels are held).
% The SHARES: the launch-window (last 12 finite quarters) mean of each head's share of AU_N -- DATA, generated into the identities block's
% parameter files below (TP): no supply-block equation reads them since the composite retired (lesson: a parameter lives where its READER is).
lw = @(v) mean(v(find(isfinite(v), 12, 'last')));
sh = struct('M', lw(g('AU_N_M')./g('AU_N')), 'NMK', lw(g('AU_N_NMK')./g('AU_N')), 'AG', lw(g('AU_N_AG')./g('AU_N')));
assert(all(isfinite([sh.M sh.NMK sh.AG])) && numel([sh.M sh.NMK sh.AG]) == 3, 'build_sector_layer IG5-D: a sector share is not a finite scalar');
els = g('AU_ELS_L'); nst = g('AU_NSTAR_L');
% ⭐ REVIEW ROW 3.3 (register §1.-1169; first review L3): the sector heads read the FOUR-QUARTER AVERAGE of trend heads (identities/model.inc), so the
% leaves are built on the same average and the head identities hold on history exactly. [superseded] nst itself.
r33 = nst; r33(4:end) = (nst(4:end) + nst(3:end-1) + nst(2:end-2) + nst(1:end-3))/4; r33(1:3) = NaN; nst = r33;
raw = struct('M', pprod('n_q_m')*(log(QM) - els) + pprod('a3_nem')*(log(g('AU_IB_M')) - g('AU_KM_L')), 'NMK', pprod('n_q_nmk')*(log(QNMK) - els), 'AG', pprod('n_q_ag')*(log(QAG) - els));
fl = fieldnames(raw); LEAF = struct();
for k = 1:numel(fl)
    x = raw.(fl{k}); okx = find(isfinite(x)); assert(numel(okx) >= auspac_min_obs(100), 'build_sector_layer M3: leaf %s has only %d finite quarters', fl{k}, numel(okx));
    LEAF.(fl{k}) = log(g(['AU_N_' fl{k}])/sh.(fl{k})) - nst;   % the head identity AU_N_i = share*exp(NSTAR + LEAF) holds on history EXACTLY
    adj = LEAF.(fl{k}) - x; fa = find(isfinite(adj), 1); adj(1:fa-1) = adj(fa);   % time-varying on history; the first finite value backwards
    dbase.(['AU_NADJ_' fl{k}])  = dseries(adj, d0, ['AU_NADJ_' fl{k}]);
    dbase.(['AU_NLEAF_' fl{k}]) = dseries(LEAF.(fl{k}), d0, ['AU_NLEAF_' fl{k}]);
end
nmkt = g('AU_N_MKT'); iN = find(isfinite(nmkt), 1, 'last');   % ROW IG5: market employment is DATA (build_dbase); the composite AU_N_LEVEL_AGG is RETIRED
sum5 = nmkt + g('AU_N_M') + g('AU_N_NMK') + g('AU_N_AG') - g('AU_N'); k5 = isfinite(sum5); assert(max(abs(sum5(k5))) < 1e-12, 'build_sector_layer IG5: the four heads do not add to AU_N on history');
fprintf('build_sector_layer IG5 at %s: employment (m)  mining %.3f | non-market %.3f | farm %.3f | market %.3f | total %.3f (ABS shares)\n', ...
        char(dbase.dates(iN)), dbase.AU_N_M.data(iN), dbase.AU_N_NMK.data(iN), dbase.AU_N_AG.data(iN), nmkt(iN), dbase.AU_N.data(iN));
% ===================================================================================== ROW IG0 (register 1.-529): THE DISCREPANCY ACCOUNT
% (a) the identities block's PARAMETER FILES, GENERATED from the bridge (never typed): aggregate() reads simulation/identities/parameters.inc
%     and parameter-values.inc like any cherrypicked block's. pilot_gate WALL 13 asserts the compiled values equal tls_weights().
tw = tls_weights();
TP = {'au_tlsp_cnr', tw.cnr; 'au_tlsp_crent', tw.crent; 'au_tlsp_ibx', tw.ibx;   % ROW IS7 (programme IS batch C, ruling R416, register §1.-1142; review M4)
      'au_tlsp_ih', tw.ih; 'au_tlsp_gc', tw.gc; 'au_tlsp_gi', tw.gi; 'au_tlsp_x', tw.x; 'au_tlsp_inv', tw.inv};
% ROW IG3 (register 1.-545): AU_Q_M's effective-labour leg au_x_qm_leff was declared in this model ONLY through the export block (its target read it);
% the export split took the mining leg out of that target, so the identities block declares the parameter itself -- READ, 1 - kappa_qk_m, as exports.m sets it.
TP = [TP; {'au_x_qm_leff', 1 - pprod('kappa_qk_m')}];
% ROW IGDW (register 1.-552): OD VA per $ of rent = dw_c / s_crent_val, READ from the bridge (dw_cnr must be 0: all dwellings VA in consumption is rent).
bw = @(nm) str2double(regexp(fileread(fullfile(root, '..', 'data', 'io_bridge_coefficients.csv')), ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
assert(bw('dw_cnr') == 0 && bw('s_crent_val') > 0, 'build_sector_layer IGDW: dw_cnr ~= 0 -- dw_c/s_crent_val is no longer the rent content');
TP = [TP; {'au_od_rent', bw('dw_c')/bw('s_crent_val')}];
% ⭐ CONTROL C-A3-3a (ROW NL2-A3): supply.mod's au_od_rent must equal the identities value
% computed here, to 1e-12 relative -- one source (the IO bridge), not two independently typed
% numbers. supply's LIVE compiled value is read the SAME way kq4 (au_kappa_qh) is above: from its
% own cherrypicked parameter file, not from model_object.json (which may be a different regime's
% compile, or fiscal's -- the LAST block's -- by the time this script runs).
odr_m = regexp(fileread(fullfile(root, 'simulation', 'estimation', 'supply', 'parameter-values.inc')), 'au_od_rent = ([-+0-9.eE]+);', 'tokens', 'once');
assert(~isempty(odr_m), 'build_sector_layer C-A3-3a: au_od_rent not found in the supply block''s parameter-values.inc');
odr_supply = str2double(odr_m{1});
odr_id = bw('dw_c')/bw('s_crent_val');
assert(abs(odr_supply - odr_id)/abs(odr_id) < 1e-12, ...
    'build_sector_layer C-A3-3a: supply.mod''s au_od_rent (%.12f) does not equal the identities value dw_c/s_crent_val (%.12f)', odr_supply, odr_id);

% ⭐⭐ CONTROL C-A3-3b (ROW NL2-A3), TWO HALVES, BOTH AFTER odr_id/odr_supply ARE DEFINED
% (an earlier draft placed this before the au_od_rent TP entry above and read undefined names --
% moved here, below 3a, rather than hoisting 3a's variables past their own computation).
% (i) AU_C_RENT_K = AU_Q_DW*exp(-AU_YHAT_DW_GAP)/au_od_rent holds over every quarter the supply
%     block wrote it (this file's OWN AU_Q_DW, from the sector loop above), with the exp(+YDW)
%     power arm (the wrong sign inside the exponent) required to FAIL by > 1e-6.
crk = g('AU_C_RENT_K'); ydw3a = g('AU_YHAT_DW_GAP'); qdw3a = dbase.AU_Q_DW.data;   % NOT g(): g captured dbase BY VALUE at :22, before the sector loop wrote AU_Q_DW
crk_law = qdw3a.*exp(-ydw3a)/odr_id;
crk_ok  = isfinite(crk) & isfinite(crk_law);
assert(sum(crk_ok) >= auspac_min_obs(100), 'build_sector_layer C-A3-3b: AU_C_RENT_K has only %d finite quarters', sum(crk_ok));
crk_d = crk(crk_ok) - crk_law(crk_ok);
assert(max(abs(crk_d)) < 1e-12, 'build_sector_layer C-A3-3b: AU_C_RENT_K does not satisfy its own identity (max %.3e)', max(abs(crk_d)));
crk_pow = qdw3a.*exp(ydw3a)/odr_id;
crk_pd  = crk(crk_ok) - crk_pow(crk_ok);
assert(max(abs(crk_pd)) > 1e-6, ...
    'build_sector_layer C-A3-3b power arm DID NOT FAIL (max %.3e): the sign inside the exponent has no power', max(abs(crk_pd)));
% (ii) THE TWO PANEL READS ARE LOCKED (closes ROW NL2-A3's supply.m defect: supply.m cannot read
%     dbase.AU_Q_DW -- build_sector_layer runs LAST -- so it re-reads sector_va_panel.csv itself;
%     this asserts that re-read reconstructs to THIS file's independently-aligned AU_Q_DW, via the
%     AU_C_RENT_K supply.m actually saved: QDW_supply = AU_C_RENT_K*au_od_rent*exp(YDW)).
qdw_recon = crk .* odr_supply .* exp(ydw3a);
lock_ok = isfinite(qdw3a) & isfinite(qdw_recon);
assert(sum(lock_ok) >= auspac_min_obs(100), 'build_sector_layer C-A3-3b (lock): only %d quarters to compare', sum(lock_ok));
lock_rel = abs(qdw3a(lock_ok) - qdw_recon(lock_ok)) ./ abs(qdw3a(lock_ok));
assert(max(lock_rel) < 1e-12, ...
    'build_sector_layer C-A3-3b (lock): dbase.AU_Q_DW does not match supply''s own history (AU_C_RENT_K*au_od_rent*exp(YDW)) (max rel %.3e) -- the two sector_va_panel.csv reads have diverged', ...
    max(lock_rel));
fprintf('build_sector_layer C-A3-3 (ROW NL2-A3): au_od_rent supply==identities to %.3e; AU_C_RENT_K identity max %.3e (power arm %.3e); panel-read lock max rel %.3e\n', ...
    abs(odr_supply - odr_id), max(abs(crk_d)), max(abs(crk_pd)), max(lock_rel));
TP = [TP; {'au_share_n_m', sh.M; 'au_share_n_nmk', sh.NMK; 'au_share_n_ag', sh.AG}];
TP = [TP; {'au_w_ag_x', r16_w}];   % REVIEW ROW 1.6: the export share of farm production in the farm VA price reference (CALIBRATED 0.70)
TP = [TP; {'au_phi_fo', pprod('phi_fo')}];   % ROW IG7c2 (register 1.-575): the foreign-owned mining share, READ (financial.mod ports the same value; one source, production)   % ROW IG5-D (register 1.-553): ABS DATA shares, READ here, one source
dbase.AU_C_RDEV = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_C_RDEV');   % 0 on history: AU_DWS is 0 there
idd = fullfile(root, 'simulation', 'identities');
fp = fopen(fullfile(idd, 'parameters.inc'), 'w'); fprintf(fp, 'parameters %s ;\n', strjoin(TP(:, 1)', ' ')); fclose(fp);
fv = fopen(fullfile(idd, 'parameter-values.inc'), 'w'); for k = 1:size(TP, 1), fprintf(fv, '%s = %.16g;\n', TP{k, 1}, TP{k, 2}); end; fclose(fv);
% (b) the histories, by the SAME formulas as simulation/identities/model.inc (all residual-free; law = history, trap 2)
ivl = g('AU_IV_L'); ygdp = g('AU_YER');
crs = crk ./ g('AU_HH_COR');   % ROW IS7 (programme IS batch C, ruling R416, register §1.-1142; review M4): the rent share of consumption (real), also used for the nominal leg
i0s = find(isfinite(crs), 1); crs(1:i0s-1) = crs(i0s);   % AU_C_RENT_K has no 1993Q1: its first finite share carried back, so AU_TLS keeps its span (PREREG_ISB Addendum F)
dem = tw.cnr*g('AU_HH_COR').*(1 - crs) + tw.crent*g('AU_HH_COR').*crs + tw.ibx*g('AU_IB') + tw.ih*g('AU_IH') + tw.gc*g('AU_G') + tw.gi*g('AU_IG') + tw.x*g('AU_X') + tw.inv*ivl;
qtls = col('q_tls'); xr = qtls ./ dem;
dbase.AU_XR_TLS = dseries(xr, d0, 'AU_XR_TLS');
tls = xr .* dem; sd = wedge - tls;
dbase.AU_TLS = dseries(tls, d0, 'AU_TLS'); dbase.AU_SD = dseries(sd, d0, 'AU_SD'); dbase.AU_SD_GDP = dseries(100*sd ./ ygdp, d0, 'AU_SD_GDP');
% ⭐ ROW AU2.F2 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): AU_TLS_N carries the GST gap on nominal consumption (simulation/identities/model.inc: + AU_TAU_GST_GAP*AU_EN_C), so its history does too (law = history). AU_XR_TLS is NOT changed: it is the REAL ratio, fitted above
% to the real ABS series (qtls ./ dem), and AU_TLS is real; the nominal AU_TLS_N is derived from it and so absorbs the term here, and the nominal discrepancy AU_SD_N = AU_YEN - AU_GVAN - AU_TLS_N (and AU_SDN_S) take the
% opposite sign on history (the income account still closes: AU_GDPI_N carries tlsn). AU_TAU_GST_GAP is built by prices.m (PILOT 7c, before both passes of this file, finite from the first quarter) and is a FRACTION.
gst_f2 = g('AU_TAU_GST_GAP'); assert(all(isfinite(gst_f2(isfinite(xr)))), 'build_sector_layer ROW AU2.F2: AU_TAU_GST_GAP is not finite wherever AU_XR_TLS is -- prices.m (PILOT 7c) must run before this file');
tlsn = xr .* ((tw.cnr*(1 - crs) + tw.crent*crs).*EN(:, 1) + tw.ibx*EN(:, 2) + tw.ih*EN(:, 3) + tw.gc*EN(:, 4) + tw.gi*EN(:, 5) + tw.x*EN(:, 6) + tw.inv*ivl .* (yen ./ ygdp)) + gst_f2 .* EN(:, 1);   % ROW AU2.F2: + the GST gap on nominal consumption, as the identity
dbase.AU_TLS_N = dseries(tlsn, d0, 'AU_TLS_N'); dbase.AU_SD_N = dseries(yen - gvan - tlsn, d0, 'AU_SD_N');
% ROW IOC2 (R397, register §1.-1101): on history the share IS the data discrepancy, so AU_VN_NM's residual form returns the data and the margin is 0.
dbase.AU_SDN_S = dseries((yen - gvan - tlsn) ./ yen, d0, 'AU_SDN_S'); dbase.AU_VN_NM_H = dseries(VN(:, 2), d0, 'AU_VN_NM_H'); dbase.AU_MARGIN_NM = dseries(zeros(size(yen)), d0, 'AU_MARGIN_NM');
% ROW SP.H7 (register §1.-915): AU_W is COE per EMPLOYEE, so sector COE = AU_W x heads x the sector's employee share (as the joint identities).
wg = g('AU_W'); cm = wg .* dbase.AU_N_M.data .* g('AU_ESH_M'); cn = wg .* dbase.AU_N_NMK.data .* g('AU_ESH_NMK'); ca = wg .* dbase.AU_N_AG.data .* g('AU_ESH_AG'); ck = wg .* nmkt .* g('AU_ESH_MKT');
dbase.AU_COE_M = dseries(cm, d0, 'AU_COE_M'); dbase.AU_COE_NMK = dseries(cn, d0, 'AU_COE_NMK'); dbase.AU_COE_AG = dseries(ca, d0, 'AU_COE_AG'); dbase.AU_COE_MKT = dseries(ck, d0, 'AU_COE_MKT');
gm = VN(:, 1) - cm; gnm = VN(:, 2) - ck; gnk = VN(:, 3) - cn; gag = VN(:, 5) - ca;
dbase.AU_GOS_M = dseries(gm, d0, 'AU_GOS_M'); dbase.AU_GOS_NM = dseries(gnm, d0, 'AU_GOS_NM'); dbase.AU_GOS_NMK = dseries(gnk, d0, 'AU_GOS_NMK'); dbase.AU_GOS_AG = dseries(gag, d0, 'AU_GOS_AG');
gdpi = cm + cn + ca + ck + gm + gnm + gnk + VN(:, 4) + gag + tlsn; dbase.AU_GDPI_N = dseries(gdpi, d0, 'AU_GDPI_N');
% ROW IG7c2 (register 1.-575): distributable GOS and the distributed share. AU_PROPADJ is TIME-VARYING on history (the ABS property income over the model's
% distributable GOS), carried backward and forward, held at launch on the projection -- so AU_PROPN = exp(AU_PROPADJ)*AU_GOS_DIST holds exactly.
gdist = gnm + gag + (1 - pprod('phi_fo'))*gm; dbase.AU_GOS_DIST = dseries(gdist, d0, 'AU_GOS_DIST');
okd = isfinite(gdist); assert(all(gdist(okd) > 0), 'build_sector_layer ROW IG7c: distributable GOS is not positive somewhere');
vadist = VN(:, 2) + VN(:, 5) + (1 - pprod('phi_fo'))*VN(:, 1); dbase.AU_VA_DIST = dseries(vadist, d0, 'AU_VA_DIST');
shd = gdist ./ vadist; dbase.AU_SH_DIST = dseries(shd, d0, 'AU_SH_DIST'); sh0 = shd(find(isfinite(shd), 1, 'last'));
assert(isfinite(sh0) && sh0 > 0.05 && sh0 < 0.95, 'build_sector_layer ROW IG7c2: the launch profit share %.4f is implausible', sh0);
TP = [TP; {'au_sh_dist0', sh0}];   % the launch profit share, READ -- the identities TP files are REWRITTEN whole (aggregate reads one parameters line)
fp = fopen(fullfile(idd, 'parameters.inc'), 'w'); fprintf(fp, 'parameters %s ;\n', strjoin(TP(:, 1)', ' ')); fclose(fp);
fv = fopen(fullfile(idd, 'parameter-values.inc'), 'w'); for k = 1:size(TP, 1), fprintf(fv, '%s = %.16g;\n', TP{k, 1}, TP{k, 2}); end; fclose(fv);
padj7 = log(g('AU_PROPN') ./ vadist) - (shd - sh0)/sh0; f1p = find(isfinite(padj7), 1); f2p = find(isfinite(padj7), 1, 'last');
assert(~isempty(f1p) && f2p - f1p > auspac_min_obs(100), 'build_sector_layer ROW IG7c: property income and distributable GOS overlap in too few quarters');
padj7(1:f1p-1) = padj7(f1p); padj7(f2p+1:end) = padj7(f2p); dbase.AU_PROPADJ = dseries(padj7, d0, 'AU_PROPADJ');
fprintf('build_sector_layer ROW IG7c: property income / distributable GOS %.3f at %s (history range %.3f..%.3f), held on the projection\n', exp(padj7(f2p)), char(dq(f2p)), exp(min(padj7)), exp(max(padj7)));
iT = find(isfinite(sd) & isfinite(tlsn), 1, 'last'); okT = isfinite(tls) & isfinite(ygdp);
assert(sum(okT) >= auspac_min_obs(100), 'build_sector_layer IG0: only %d finite quarters of AU_TLS', sum(okT));
assert(all(tls(okT) ./ ygdp(okT) > 0.03 & tls(okT) ./ ygdp(okT) < 0.10), 'build_sector_layer IG0: taxes less subsidies outside 3..10 %% of GDP somewhere -- units or the wrong column');
assert(max(abs(tls(okT) - qtls(okT))) < 1e-9*max(qtls(okT)), 'build_sector_layer IG0: the AU_TLS law does not reproduce the ABS series it was inverted from');
assert(max(abs(yen(iT) - gdpi(iT) - (yen(iT) - gvan(iT) - tlsn(iT)))) < 1e-9*yen(iT), 'build_sector_layer IG0: GDP(I) + SD_N ~= GDP(E) -- the income account does not close');
fprintf(['build_sector_layer IG0 at %s: TLS %.3f %% of GDP (tax ratio AU_XR_TLS %.4f; IO weights cnr %.4f crent %.4f ibx %.4f ih %.4f gc %.4f gi %.4f x %.4f inv %.4f)\n' ...
         '  discrepancy AU_SD %.3f $bn = %.3f %% of GDP (history range %.2f .. %.2f %%); nominal SD_N %.3f %% of GDP(E); GOS share of nominal GVA %.3f\n'], ...
        char(dbase.dates(iT)), 100*tls(iT)/ygdp(iT), xr(iT), tw.cnr, tw.crent, tw.ibx, tw.ih, tw.gc, tw.gi, tw.x, tw.inv, sd(iT), 100*sd(iT)/ygdp(iT), ...
        100*min(sd(okT)./ygdp(okT)), 100*max(sd(okT)./ygdp(okT)), 100*(yen(iT) - gvan(iT) - tlsn(iT))/yen(iT), (gm(iT) + gnm(iT) + gnk(iT) + VN(iT, 4) + gag(iT))/gvan(iT));

% ⭐ CONTROL SP.N1-P1(b)/(c) (R352, register §1.-1043; PREREG_SP_NK.md): the sector gaps now carry the measured cycle, the add-factors the trend, and the ADDING-UP is untouched. (b) |YER - TLS - SD - sum_k Q_k|/YER <= 1e-12 on
% every quarter and AU_Q_WEDGE = TLS + SD (AU_Q_k are the ABS panel/1000, AU_SD the ABS wedge less the tax identity: ABS data, so they equal the record -- offline tools/sp_nk_mirror.py compares them to the BEFORE dbase to 0.0);
% kappa_qh equals the literal 1 build_dbase.m used for the dwelling capacity (the cycle was cut against that capacity); AU_DWS / AU_NMKS / AU_C_RDEV are 0 on history. (c) the add-factors are TREND-LIKE: the sd of the quarterly
% change of AU_QADJ_k is below that of the gap it was split from (M, NM, DW, AG; NMK keeps its demand-built object -- the scope's risk 6); the T1 values (N1 alone: sd(dQADJ) M 0.0020 NM 0.0010 DW 0.0013 AG 0.0050) are PRINTED
% beside, not asserted +-10 %: in the batch with SP.KS the capacities differ, so they are not the right reference. AUSPAC_N1_GAPS=0 skips.
if ~strcmp(getenv('AUSPAC_N1_GAPS'), '0')
    n1l_ok = isfinite(ygdp) & isfinite(tls) & isfinite(sd) & isfinite(tot);
    n1l_add = max(abs(ygdp(n1l_ok) - tls(n1l_ok) - sd(n1l_ok) - tot(n1l_ok)) ./ ygdp(n1l_ok)); n1l_wd = max(abs(wedge(n1l_ok) - tls(n1l_ok) - sd(n1l_ok)) ./ ygdp(n1l_ok));
    assert(sum(n1l_ok) >= auspac_min_obs(100) && n1l_add <= 1e-12 && n1l_wd <= 1e-12, 'build_sector_layer SP.N1 (P1b): the adding-up breaks (|YER-TLS-SD-sumQ|/YER %.3e, |WEDGE-TLS-SD|/YER %.3e)', n1l_add, n1l_wd);
    assert(kqh == 1, 'build_sector_layer SP.N1 (P1): kappa_qh = %g, but build_dbase.m cut the dwelling cycle against the literal 1', kqh);
    n1l_z = [max(abs(dbase.AU_NMKS.data), [], 'omitnan'), max(abs(dbase.AU_DWS.data), [], 'omitnan')];
    assert(all(n1l_z < 1e-12), 'build_sector_layer SP.N1 (P1d): AU_NMKS / AU_DWS are not 0 on history (%.2e / %.2e)', n1l_z);
    n1l_ds = @(x) std(diff(x(isfinite(x))));
    n1l_g = {'M', dbase.AU_QADJ_M.data, g('AU_QM_GAP'); 'NM', dbase.AU_QADJ_NM.data, g('AU_YHAT_NM_DEM')/wnm; 'DW', dbase.AU_QADJ_DW.data, g('AU_YHAT_DW_GAP'); 'AG', dbase.AU_QADJ_AG.data, g('AU_YHAT_AG_GAP')};
    n1l_r = zeros(1, 4);
    for n1l_k = 1:4
        n1l_r(n1l_k) = n1l_ds(n1l_g{n1l_k, 2});
        % M, NM and AG have an order of magnitude of margin (Tier 0); DW's margin is thin (0.0013 against ~0.0018) and moves with SP.KS's KH, so it is PRINTED, not asserted
        if n1l_k ~= 3, assert(n1l_r(n1l_k) < n1l_ds(n1l_g{n1l_k, 3}), 'build_sector_layer SP.N1 (P1c): sd(d AU_QADJ_%s) %.5f is not below the gap''s own sd(d gap) %.5f -- the add-factor still carries the cycle', n1l_g{n1l_k, 1}, n1l_r(n1l_k), n1l_ds(n1l_g{n1l_k, 3})); end
    end
    fprintf('build_sector_layer SP.N1 (P1b/c): adding-up %.1e, wedge identity %.1e; sd(d AU_QADJ) M %.4f NM %.4f DW %.4f AG %.4f vs the gaps'' own %.4f %.4f %.4f %.4f (Tier 0 N1-alone 0.0020/0.0010/0.0013/0.0050; record 0.0215/0.0140/0.0024/0.0613)\n', ...
        n1l_add, n1l_wd, n1l_r, n1l_ds(n1l_g{1, 3}), n1l_ds(n1l_g{2, 3}), n1l_ds(n1l_g{3, 3}), n1l_ds(n1l_g{4, 3}));
end

% ⭐⭐ CONTROL C3 (ROW NL5-D1, the layer lockstep): the PRE-FISCAL pass (run_pilot.m step 6y) and the
% FINAL pass (step 6z, after fiscal) must compute an IDENTICAL layer -- the five series this row's
% pre-pass exists to provide, and the two identities parameter files this pass writes whole (above).
dd_pass = getenv('AUSPAC_LAYER_PASS');
c3_sidecar = fullfile(here, 'nl5_prepass_layer.mat');
c3_series = {'AU_YEN','AU_SHE_G','AU_SHE_IG','AU_GOS_M','AU_VN_M'};
if strcmp(dd_pass, 'pre')
    c3_vals = struct();
    for c3_k = 1:numel(c3_series), c3_vals.(c3_series{c3_k}) = dbase.(c3_series{c3_k}).data; end
    c3_hash_params = dd_sha1(fullfile(idd, 'parameters.inc'));
    c3_hash_pvals  = dd_sha1(fullfile(idd, 'parameter-values.inc'));
    save(c3_sidecar, 'c3_vals', 'c3_hash_params', 'c3_hash_pvals');
    fprintf('build_sector_layer C3 (ROW NL5-D1): PRE-FISCAL PASS -- saved %s\n', c3_sidecar);
elseif strcmp(dd_pass, 'final')
    assert(isfile(c3_sidecar), 'build_sector_layer C3: the PRE-FISCAL PASS sidecar is missing at the FINAL pass');
    c3_pre = load(c3_sidecar);
    for c3_k = 1:numel(c3_series)
        c3_nm = c3_series{c3_k}; c3_a = c3_pre.c3_vals.(c3_nm); c3_b = dbase.(c3_nm).data;
        assert(isequal(isfinite(c3_a), isfinite(c3_b)), ...
            'build_sector_layer C3: %s NaN pattern differs between the pre-fiscal and final layer passes', c3_nm);
        c3_ok = isfinite(c3_a); c3_scale = max(1, max(abs(c3_a(c3_ok))));
        assert(max(abs(c3_a(c3_ok) - c3_b(c3_ok))) <= 1e-12*c3_scale, ...
            'build_sector_layer C3: %s differs between the pre-fiscal and final layer passes by more than 1e-12*scale', c3_nm);
    end
    assert(strcmp(dd_sha1(fullfile(idd, 'parameters.inc')), c3_pre.c3_hash_params), ...
        'build_sector_layer C3: identities parameters.inc hash differs between the pre-fiscal and final layer passes');
    assert(strcmp(dd_sha1(fullfile(idd, 'parameter-values.inc')), c3_pre.c3_hash_pvals), ...
        'build_sector_layer C3: identities parameter-values.inc hash differs between the pre-fiscal and final layer passes');
    c3_qadj = dbase.AU_QADJ_NMK.data; c3_qadj_ok = isfinite(c3_qadj);
    assert(max(abs(c3_qadj(c3_qadj_ok))) > 1e-8, ...
        'build_sector_layer C3: AU_QADJ_NMK looks like the PRE-FISCAL placeholder (max|x| too small) -- the FINAL pass must see the real AU_Q_NMK_L');
    delete(c3_sidecar);
    fprintf('build_sector_layer C3 (ROW NL5-D1): FINAL PASS -- five series + two identities-file hashes match the pre-fiscal pass; AU_QADJ_NMK placeholder did not survive (max|x| %.4e); sidecar deleted\n', max(abs(c3_qadj(c3_qadj_ok))));
else
    fprintf('build_sector_layer C3: skipped (standalone)\n');
end
dbase.save(fullfile(here, 'dbase_updated'), 'mat');
fprintf('build_sector_layer: M1 (sector levels + wedge), M2 (the exact nominal layer) and M3/M4 (sector employment + the composite gap) written to dbase_updated\n');

function v = local_col(x, tf, loc, n)
v = nan(n, 1); v(tf) = double(x(loc(tf)));
end

function h = dd_sha1(path)   % ROW NL5-D1: the auspac_baseline.m / unconditional_close.m MessageDigest idiom, SHA-1
fid = fopen(path, 'rb'); bytes = fread(fid, Inf, '*uint8'); fclose(fid);
md = java.security.MessageDigest.getInstance('SHA-1'); md.update(bytes);
h = sprintf('%02x', typecast(md.digest(), 'uint8'));
end
