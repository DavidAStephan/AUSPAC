% mi7_remeasure -- ROW MI7b's premise, re-measured on the record (R0, T = 40, CWD auspac/model). MI7_SCOPE.md §2's table was measured
% at L116B, BEFORE IG2 made market GVA the residual (AU_Q_NM = AU_YER - TLS - SD - Q_M - Q_NMK - Q_DW - Q_AG). For a +1 % temporary
% sector supply gap (farm / dwellings / non-market, one-quarter residual on the gap state), print GDP, each sector's VA ($bn and %),
% the wedge (AU_YER - sum VA) and its share, and the u-gap, Q1..Q8. If the wedge does not move, R90's theta device (an error-correction
% of the WEDGE SHARE) cannot see a supply gap, and MI7b as ruled cannot meet its bars.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'mi7: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 40; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', 'mi7_remeasure.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
fprintf(fid, 'mi7_remeasure | %s | R0 | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
Q = 1:8; qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %9s', qlab{:}); SEC = {'AU_Q_NM', 'AU_Q_NMK', 'AU_Q_M', 'AU_Q_DW', 'AU_Q_AG'};
for arm = {'res_AU_YHAT_AG_GAP', 'res_AU_YHAT_DW_GAP', 'res_AU_YHAT_NMK_GAP'}
    j = find(strcmp(exonB, arm{1}), 1); assert(~isempty(j), '%s not exogenous', arm{1});
    X1 = innov0B.data; X1(1, j) = X1(1, j) + 0.01;
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data; dl = @(v) 100*(log(a(v)) - log(b(v))); dv = @(v) a(v) - b(v);
    row = @(lbl, x) fprintf(fid, '  %-34s%s\n', lbl, sprintf(' %+9.4f', x(Q)));
    fprintf(fid, '\n==== %s +0.01 at Q1\n%-36s%s\n', arm{1}, '', qh);
    row('GDP %', dl('AU_YER')); row('GDP $bn', dv('AU_YER'));
    sv = zeros(T, 1);
    for k = 1:numel(SEC), row([SEC{k} ' $bn'], dv(SEC{k})); sv = sv + dv(SEC{k}); end
    row('sum of sector VA $bn', sv); row('wedge $bn (GDP - sum VA)', dv('AU_YER') - sv); row('AU_TLS $bn', dv('AU_TLS'));
    w1 = (a('AU_YER') - sum(cell2mat(cellfun(@(v) a(v), SEC, 'UniformOutput', false)), 2))./a('AU_YER');
    w0 = (b('AU_YER') - sum(cell2mat(cellfun(@(v) b(v), SEC, 'UniformOutput', false)), 2))./b('AU_YER');
    row('wedge share pp', 100*(w1 - w0)); row('u-gap pp', dv('AU_U_GAP'));
end
fprintf(fid, '\nMI7 REMEASURE: DONE\n'); fprintf('mi7 -> %s\n', out);
