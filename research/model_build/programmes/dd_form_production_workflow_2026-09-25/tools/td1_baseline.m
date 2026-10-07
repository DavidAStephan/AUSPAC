% td1_baseline -- ROW TD1's object measured: the no-shock market demand gap AU_YHAT_NM_DEM (and the u-gap, output gap) on the
% FORECAST baseline (res_carry 'hosts', R95's default) and on the battery's closed baseline ('rebase'), R0, T = 200, CWD auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'td1: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', ['td1_baseline' getenv('TD1_SUFFIX') '.txt']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
fprintf(fid, 'td1_baseline | %s | R0 | model %s | theta_dem %g\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), M_.params(strcmp(M_.param_names, 'au_theta_dem')));
Q = [1 4 8 20 40 80 120 160 200]; qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %8s', qlab{:});
for rc = {'hosts', 'rebase'}
    setenv('AUSPAC_RES_CARRY', rc{1});
    if strcmp(rc{1}, 'rebase'), setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP'))); end
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
    x = @(v) s0{v}(rs).data;
    fprintf(fid, '\n== res_carry %s\n%-34s%s\n', rc{1}, '', qh);
    r = {'AU_YHAT_NM_DEM x100 (/w: market own %)', 100*x('AU_YHAT_NM_DEM')/M_.params(strcmp(M_.param_names, 'au_w_qn_nm')); 'AU_Y_GAP x100', 100*x('AU_Y_GAP'); 'AU_PROP_H_REAL_GAP x100 (R86p)', 100*x('AU_PROP_H_REAL_GAP'); 'AU_U_GAP pp', x('AU_U_GAP'); 'CPI ann %', 4*x('AU_PI_AU')};
    for k = 1:size(r, 1), fprintf(fid, '  %-32s%s\n', r{k, 1}, sprintf(' %+8.3f', r{k, 2}(Q))); end
end
fprintf(fid, '\nTD1 BASELINE: DONE\n'); fprintf('td1 -> %s\n', out);
