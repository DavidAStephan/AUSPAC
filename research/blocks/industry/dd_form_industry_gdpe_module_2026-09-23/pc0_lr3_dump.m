% pc0_lr3_dump -- DIAGNOSIS ONLY. The BUILT PC0-prime model (CWD auspac/model), R0, T = 200, calibration read from rebase_calibration.txt.
% Arm LR3/eps_pibar_au as lr_probe applies it: res_AU_PIBAR + 0.25 in Q1 only. Every endogenous variable's response at Q40/Q100/Q160/Q200,
% ranked by |Q200|, positive-valued variables in 100*log. Plus the actual relative prices (X_L + S - 100 log PQ_NM) and AU_P_STAR_L.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'pc0_lr3_dump.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
X1 = innov0B.data; j = find(strcmp(exonB, 'res_AU_PIBAR'), 1); X1(1, j) = X1(1, j) + 0.25;
s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
en = cellstr(M_.endo_names); Q = [40 100 160 200]; R = nan(numel(en), 4); lg = false(numel(en), 1);
for k = 1:numel(en)
    if ~ismember(en{k}, s0.name), continue, end
    a = s0{en{k}}(rs).data; b = s1{en{k}}(rs).data;
    if all(a > 0) && all(b > 0), R(k, :) = 100*(log(b(Q)) - log(a(Q)))'; lg(k) = true; else, R(k, :) = (b(Q) - a(Q))'; end
end
fprintf(fid, 'pc0_lr3_dump | %s | R0 | LR3 eps_pibar_au (res_AU_PIBAR +0.25, Q1) | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
S = @(s) s{'AU_P_STAR_L'}(rs).data; PQ = @(s) 100*log(s{'AU_PQ_NM'}(rs).data);
fprintf(fid, '\nactual relative prices vs P_QNM (s1 - s0), Q%s\n', sprintf(' %8d', Q));
for nv = {'AU_P_C_L','AU_P_M_L','AU_P_IB_L','AU_P_IH_L','AU_P_X_L','AU_P_EN_L','AU_P_FOOD_L'}
    d = (s1{nv{1}}(rs).data + S(s1) - PQ(s1)) - (s0{nv{1}}(rs).data + S(s0) - PQ(s0)); fprintf(fid, '  %-14s %s\n', nv{1}, sprintf(' %+8.4f', d(Q)));
end
d = 100*log(s1{'AU_PQ'}(rs).data) - PQ(s1) - (100*log(s0{'AU_PQ'}(rs).data) - PQ(s0)); fprintf(fid, '  %-14s %s\n', 'CPI', sprintf(' %+8.4f', d(Q)));
d = 100*log(s1{'AU_W'}(rs).data) - PQ(s1) - (100*log(s0{'AU_W'}(rs).data) - PQ(s0)); fprintf(fid, '  %-14s %s\n', 'W', sprintf(' %+8.4f', d(Q)));
d = S(s1) - S(s0); fprintf(fid, '  %-14s %s\n', 'P_STAR_L', sprintf(' %+8.4f', d(Q)));
d = PQ(s1) - PQ(s0); fprintf(fid, '  %-14s %s\n', '100 log PQ_NM', sprintf(' %+8.4f', d(Q)));
a = abs(R(:, 4)); a(isnan(a)) = -1; [~, o] = sort(a, 'descend');
fprintf(fid, '\nall endogenous, ranked by |Q200| ([L] = 100*log)\n%-28s %s\n', 'variable', sprintf(' %9s', "Q" + string(Q)));
for k = o(1:70)', fprintf(fid, '%-28s %s\n', [en{k} repmat(' [L]', 1, lg(k))], sprintf(' %+9.4f', R(k, :))); end
fprintf(fid, 'DUMP DONE\n');
