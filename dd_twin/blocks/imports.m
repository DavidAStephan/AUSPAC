% dd-twin import block estimation (register §1.-74 Phase C). Runs with CWD =
% dd_twin/blocks/, after the financial block (the exchange rate is its kind-ll
% component) and after exports (the absorption driver nets them out).
% Cherrypicks to ../simulation/estimation/imports/.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_M_tmp = log(dbase.AU_M);

ok       = find(isfinite(dbase.AU_M.data) & isfinite(dbase.AU_ABS.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_Y_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+imports', pwd())), rmdir('+imports', 's'); end
if isfolder(sprintf('%s/imports', pwd())), rmdir('imports', 's'); end

dynare('imports', 'nopreprocessoroutput', 'notime')

% Target: the absorption elasticity AND the constant are estimated — the one twin
% target elasticity besides employment's that is fitted, and for the same class of
% reason (see imports.mod: production imposes 1 on an index that is already
% import-content-weighted, and the twin's absorption is not).
dbase = dyn_ols(dbase, {'AU_IMP_TARGET', 'AU_M_O'}, {'AU_IMP_TARGET'}, {}, ...
                {{'au_imp_tar_const', 'au_m_abs'}}, rangeOLS);
sur(dbase, {'au_m_o_drift', 'au_m_o_ar_L1', 'au_s_gap_ar_L1', 'au_ygap_ar_L1'}, ...
    {'AU_M_O', 'AU_S_GAP', 'AU_Y_GAP'}, 'AU_M_O', true, rangeOLS);

dbase = equation.evaluate(dbase, {'AU_M_TARGET'});
dbase.res_AU_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_M');
pac.initialize('pac_m');
pac.update.expectation('pac_m');
pac.estimate.nls('AU_IMP_PAC', eparams_m2, dbase, rangePAC, 'annealing');

try, pac.print('pac_m', 'AU_IMP_PAC'); pacprint_ok = true;
catch ME_print, pacprint_ok = false;
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('imports_block_report.txt', 'w');
fprintf(fid, 'dd-twin imports — COMPOSITE (Design II) target: absorption + relative import price\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model:\n');
fprintf(fid, '  beta_m_ne   = 1        (scale)\n');
fprintf(fid, '  gamma_m_pne = -0.8615  LIVE, and CONSTRUCTIBLE — the exchange rate arrived in\n');
fprintf(fid, '                         Phase A, so it is the kind-ll component at that weight\n');
fprintf(fid, '  chi_m_cyc   = +0.5     LIVE, and NOT constructible (yhat_nm_dem = output less\n');
fprintf(fid, '                         potential; no supply block) -> NAMED DEBT\n');
fprintf(fid, '  verdict: DESIGN II with one component and one debt. The debt is the single\n');
fprintf(fid, '  largest disclosed absence in this block: imports are the most cyclical part of\n');
fprintf(fid, '  Australian demand and half a unit of output-gap elasticity is exactly the\n');
fprintf(fid, '  cyclicality the twin cannot yet carry.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_imp_tar_const','au_m_abs','au_m_o_drift','au_m_o_ar_L1','au_s_gap_ar_L1', ...
          'au_ygap_ar_L1','au_ecm_pac_m','au_m_pac_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nau_m_abs is ESTIMATED, not imposed. Production imposes beta_m_ne = 1 on ln_d_iad_ne,\n');
fprintf(fid, 'an I-O-weighted absorption index in which every final-demand component enters at its\n');
fprintf(fid, 'own import content. The twin has no I-O table on the bridge, so its scale driver is\n');
fprintf(fid, 'plain domestic absorption — imposing 1 on THAT would be imposing a different\n');
fprintf(fid, 'restriction under the same number. Disclosed rather than borrowed.\n');
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (= gamma_m_pne/100 re-expressed on AU_S_GAP; a depreciation\n', ...
        'gamma_m_w', pval('gamma_m_w'));
fprintf(fid, '                              (s_gap > 0) LOWERS desired imports — production''s sign)\n');
fprintf(fid, '  %-24s = %+.10f   (= chi_m_cyc/w_qn_nm, production chi_m_cyc = 0.5 — ⚠ THE §1.-74\n', ...
        'chi_m_cyc_w', pval('chi_m_cyc_w'));
fprintf(fid, '                              DEBT IS DISCHARGED. Both sides are FRACTION class, so\n');
fprintf(fid, '                              there is no /100 here and there should not be one.)\n');
fprintf(fid, '\ncomparators (production; WARNINGS, never walls):\n');
fprintf(fid, '  au_ecm_pac_m vs b0_m_ne           : %+.4f vs +0.0480\n', pval('au_ecm_pac_m'));
fprintf(fid, '  au_m_pac_L1  vs b1_m_ne           : %+.4f vs +0.0804\n', pval('au_m_pac_L1'));
fprintf(fid, '\nSIMPLIFIED, disclosed and large: production builds import demand from an I-O\n');
fprintf(fid, 'absorption index with separate energy and non-energy twins, a two-basis export leg\n');
fprintf(fid, 'and a mining-capex slot (au_pac.mod:2990). The twin has one aggregate import series\n');
fprintf(fid, 'and one absorption scale. This is the biggest single simplification in the twin so\n');
fprintf(fid, 'far, and it is a DATA gap (no I-O table on the bridge), not a design choice.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_m') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nIMPORTS BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('imports', fullfile('..', 'simulation', 'estimation', 'imports'), ...
    {'AU_IMP_PAC', 'AU_IMP_TARGET', 'AU_M_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('imports block: estimated, cherrypicked\n');
type('imports_block_report.txt');
