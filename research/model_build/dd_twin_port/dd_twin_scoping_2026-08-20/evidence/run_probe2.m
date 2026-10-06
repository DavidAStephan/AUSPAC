% run_probe2.m — Probe 2: h-vector cross-validation, three legs.
%  A: re-mint the production ll companion (aux_consumption.mod copy) and dump the
%     h_pac_c_* vector for diff against the frozen au_pac.mod literals.
%  B: re-mint the dd companion (aux_consumption_dd.mod copy) — dd h-vector + GN.
%  C: estimate the AU consumption block in the canonical Zimic dd form on the
%     manual panel (dseries bridge + dyn_ols + sur + pac.estimate.nls).
% Judge by report tokens, never exit codes (§1.-66 teardown-segfault trap).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');

%% Leg A — ll companion re-mint
try
    fprintf('=== PROBE2 LEG A: ll companion mint (aux_consumption copy) ===\n');
    dynare('aux_consumption', 'nopreprocessoroutput', 'notime');
    idx = find(startsWith(M_.param_names, 'h_pac_c_'));
    fid = fopen('probe2_legA_hvec.txt', 'w');
    for i = idx(:)'
        fprintf(fid, '%s = %.16f\n', M_.param_names{i}, M_.params(i));
    end
    fclose(fid);
    fprintf('LEG A: %d h_pac_c_* params dumped\n', numel(idx));
    fprintf('PROBE2_LEG_A: PASS\n');
catch ME
    fprintf('PROBE2_LEG_A: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end

%% Leg B — dd companion re-mint
try
    fprintf('=== PROBE2 LEG B: dd companion mint (aux_consumption_dd copy) ===\n');
    dynare('aux_consumption_dd', 'nopreprocessoroutput', 'notime');
    idx = find(startsWith(M_.param_names, 'h_pac_c_') | contains(M_.param_names, 'pac_c_') & contains(M_.param_names, 'growth_neutrality'));
    fid = fopen('probe2_legB_hvec.txt', 'w');
    for i = 1:numel(M_.param_names)
        nm = M_.param_names{i};
        if startsWith(nm, 'h_pac_c_') || contains(nm, 'growth_neutrality')
            fprintf(fid, '%s = %.16f\n', nm, M_.params(i));
        end
    end
    fclose(fid);
    fprintf('PROBE2_LEG_B: PASS\n');
catch ME
    fprintf('PROBE2_LEG_B: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end

%% Leg C — AU dd block estimated on the manual panel
try
    fprintf('=== PROBE2 LEG C: AU dd block on the manual panel ===\n');
    % dseries bridge from data/manual_data_quarterly.csv (read-only)
    T = readtable('/Users/davidstephan/Documents/AUSPAC/data/manual_data_quarterly.csv');
    d1 = T.date(1);
    q1 = dates(sprintf('%dQ%d', year(d1), floor((month(d1)-1)/3)+1));
    AU_COR = T.au_consumption_cvm;            % ABS HH FCE cvm (same series class as production b0_c source)
    AU_DIR = T.au_coe ./ T.au_cpi;            % real labour income (COE deflated by CPI) — probe-only driver, disclosed
    AU_GDP = T.au_gdp_cvm;
    % Trend-growth observable: trailing 40q mean of dlog GDP (probe-only construction, disclosed)
    dlgdp = [NaN; diff(log(AU_GDP))];
    AU_TRG = NaN(size(dlgdp));
    for t = 2:numel(dlgdp)
        w = max(2, t-39):t;
        AU_TRG(t) = mean(dlgdp(w), 'omitnan');
    end
    dbase = dseries([AU_COR AU_DIR AU_TRG], q1, {'AU_COR','AU_DIR','AU_TRG'});
    dbase.AU_COR_tmp = dbase.AU_COR;
    fprintf('bridge: %d obs %s..%s\n', dbase.nobs, char(dbase.dates(1)), char(dbase.dates(end)));

    rangeExtVar = dates('1995Q1'):dates('2026Q1');
    rangeOLS    = dates('1995Q1'):dates('2026Q1');
    rangePAC    = dates('1996Q2'):dates('2026Q1');

    if isfolder(sprintf('%s/+au_consumption_dd_est', pwd())), rmdir('+au_consumption_dd_est','s'); end
    if isfolder(sprintf('%s/au_consumption_dd_est', pwd())), rmdir('au_consumption_dd_est','s'); end
    dynare('au_consumption_dd_est', 'nopreprocessoroutput', 'notime')

    % Target OLS (constant only; elasticity imposed at 1)
    dbase = dyn_ols(dbase, {'AU_OCOR_TARGET', 'AU_OCOR', 'exp'}, {'AU_OCOR_TARGET'}, {}, {{'tar_const_c_au'}}, rangeOLS);

    % SUR of the extended trend-component pair
    sur(dbase, M_.param_names(1:2), {'AU_OCOR', 'AU_TRG'}, 'AU_OCOR', true, rangeExtVar);

    % PAC NLS
    dbase.res_AU_COR = dseries(nan(dbase.nobs,1), dbase.dates(1), 'res_AU_COR');
    pac.initialize('pac_c_au');
    pac.update.expectation('pac_c_au');
    pac.estimate.nls('AU_CONSUMPTION_PAC', eparams_au, dbase, rangePAC, 'annealing');
    pac.print('pac_c_au', 'AU_CONSUMPTION_PAC');

    fid = fopen('probe2_legC_results.txt', 'w');
    fprintf(fid, 'AU dd-form consumption block, estimated on manual panel %s..%s\n', char(dbase.dates(1)), char(dbase.dates(end)));
    for i = 1:numel(M_.param_names)
        fprintf(fid, '%s = %.16f\n', M_.param_names{i}, M_.params(i));
    end
    fclose(fid);
    fprintf('PROBE2_LEG_C: PASS\n');
catch ME
    fprintf('PROBE2_LEG_C: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
fprintf('PROBE2 done\n');
