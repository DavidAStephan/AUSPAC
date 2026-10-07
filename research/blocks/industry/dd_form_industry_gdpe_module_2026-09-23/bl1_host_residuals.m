% bl1_host_residuals -- DIAGNOSIS ONLY. The model of record's HISTORY host residuals (the baseline's own calibrateresiduals inversion,
% copied from auspac_baseline.m:86-139) over the launch window: are the Q1 no-shock jumps the zeroed launch residuals?
assert(isfile(fullfile(pwd, 'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'bl1_host_residuals.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
for r = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_N_MKT','res_AU_PQ_NM','res_AU_PQ_C','res_AU_I10Y','res_AU_S_GAP','res_AU_W','res_AU_X_NR','res_AU_X_RES','res_AU_M','res_AU_G','res_AU_U_GAP','res_AU_KB','res_AU_KH','res_AU_HD_GAP'}
    dbase{r{1}} = [];
end
dbase = equation.evaluate(dbase, pe_eval_names()); dbase = dbase(dates('1994Q1'):dbase.dates(end));
mv = intersect(dbase.name, [M_.endo_names; M_.exo_names]); obs = all(isfinite(dbase{mv{:}}.data), 2);
last = dbase.dates(find(obs, 1, 'last')); firstinv = max(dates('1995Q1'), dbase.dates(find(obs, 1, 'first')));
[dbase, info] = checkdatabaseforinversion(dbase(firstinv:last), M_); [res, ~] = calibrateresiduals(dbase(firstinv+2:last), info, M_);
H = {'res_AU_IH','AU_IH'; 'res_AU_IB_NM','AU_IB_NM'; 'res_AU_IB_M','AU_IB_M'; 'res_AU_HH_COR','AU_HH_COR'; 'res_AU_X_NR','AU_X_NR'; 'res_AU_M','AU_M'; 'res_AU_G','AU_G'};
fprintf(fid, 'bl1_host_residuals | launch %s | host residual (log-growth units, x100 = %%) over the last 8 quarters, the 12-q mean, and actual growth %%\n', char(last));
for k = 1:size(H, 1)
    r = res{H{k,1}}.data; x = dbase{H{k,2}}.data; g = 100*[NaN; diff(log(x))]; n = numel(r); m = numel(g);
    fprintf(fid, '%-14s res x100: %s | 12q mean %+7.3f\n', H{k,1}, sprintf(' %+7.3f', 100*r(n-7:n)), 100*mean(r(n-11:n)));
    fprintf(fid, '%-14s growth %%: %s\n', H{k,2}, sprintf(' %+7.3f', g(m-7:m)));
end
fprintf(fid, 'DONE\n');
