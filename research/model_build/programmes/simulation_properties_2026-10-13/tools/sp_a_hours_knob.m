% sp_a_hours_knob -- PROGRAMME SP Tier 0 (DIAGNOSTIC KNOB, R0, before any prereg): the hours law at the AU estimates (sp_a_hours_law.txt)
% instead of the reference's hand-calibrated 0.70/0.50/0.10. Post-compile parameter switches only; the model files are untouched.
% Reads, per variant: eps_i (class impulse + belief partner) u-gap @Q10 and peak, GDP trough, Okun ratio, CPI y/y trough, the hours-gap
% and market-heads paths @Q6/Q10; eps_g u peak and GDP peak (L1b's side: labour input moved 1.5-2x GDP there); eps_s lobe ratio (item 4,
% db5_6_lobes.py's statistic). CWD = auspac/model; call BY NAME. Token 'SP_A KNOB: DONE'.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'sp_a_hours_knob: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
here = fileparts(mfilename('fullpath')); out = fullfile(fileparts(here), 'evidence', 'sp_a', 'sp_a_hours_knob.txt');
fid = fopen(out,'w');
global M_ options_ %#ok<NUSED>
T = 200;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params;
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));
imp = @(a) str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
exo = @(a) strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), {',',' '});
ARMS = {'eps_i','eps_g','eps_s'};
for a = 1:3, A(a).n = ARMS{a}; A(a).sz = imp(ARMS{a}); A(a).ex = exo(ARMS{a}); A(a).ex = A(a).ex(~cellfun(@isempty, A(a).ex)); end %#ok<SAGROW>
[~, sha] = system('git hash-object consumption_joint.mod');
fprintf(fid,'SP_A KNOB (R0) | %s | consumption_joint.mod %s | impulses: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), strtrim(sha), ...
        strjoin(arrayfun(@(x) sprintf('%s %+.4g on {%s}', x.n, x.sz, strjoin(x.ex, '+')), A, 'UniformOutput', false), ' | '));
V = { 'control (ported 0.70/0.50/0.10)', {} ; ...
      'AU ex-2020/21: rho-lambda 0.7141, alpha 0.0898', {'au_rho_h', 0.8141, 'au_alpha_h_y', 0.0898} ; ...
      'AU full sample: rho-lambda 0.6595, alpha 0.0176', {'au_rho_h', 0.7595, 'au_alpha_h_y', 0.0176} ; ...
      'alpha = 0 (no hours response)', {'au_alpha_h_y', 0} };
for k = 1:size(V,1)
    M_.params = P0; kv = V{k,2};
    for j = 1:2:numel(kv), ip = find(strcmp(M_.param_names, kv{j}), 1); assert(~isempty(ip), '%s', kv{j}); M_.params(ip) = kv{j+1}; end
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = simul_backward_model(initB, T, innov0B);
    for a = 1:3
        X = innov0B.data; for e = 1:numel(A(a).ex), ii = find(strcmp(exonB, A(a).ex{e}), 1); assert(~isempty(ii), A(a).ex{e}); X(1,ii) = X(1,ii) + A(a).sz; end
        s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB));
        S(a).u = s1{'AU_U_GAP'}(rs).data - s0{'AU_U_GAP'}(rs).data; S(a).U = s1{'AU_U'}(rs).data - s0{'AU_U'}(rs).data; %#ok<SAGROW>
        S(a).y = 100*(log(s1{'AU_YER'}(rs).data) - log(s0{'AU_YER'}(rs).data));
        S(a).h = 100*(s1{'AU_H_GAP'}(rs).data - s0{'AU_H_GAP'}(rs).data);
        S(a).n = 100*(log(s1{'AU_N_MKT'}(rs).data) - log(s0{'AU_N_MKT'}(rs).data));
        yy = @(s) 100*(log(s{'AU_PQ'}((lastB+1):(lastB+40)).data) - log(s{'AU_PQ'}((lastB-3):(lastB+36)).data));
        S(a).cpi = yy(s1) - yy(s0);
        assert(all(isfinite(S(a).u)), 'non-finite u: %s %s', V{k,1}, A(a).n);
    end
    [~, qm] = max(abs(S(1).u(1:40))); [~, qy] = min(S(1).y(1:40));
    fprintf(fid,'\n=== %s ===\n', V{k,1});
    fprintf(fid,'  eps_i: u@Q10 %+.4f | u peak %+.4f @Q%d | GDP trough %+.4f @Q%d | Okun %.3f | CPI y/y trough %+.4f | hours gap @Q6/Q10 %+.4f/%+.4f %% | market heads @Q6/Q10 %+.4f/%+.4f %%\n', ...
        S(1).u(10), S(1).u(qm), qm, S(1).y(qy), qy, S(1).u(qm)/abs(S(1).y(qy)), min(S(1).cpi(4:40)), S(1).h(6), S(1).h(10), S(1).n(6), S(1).n(10));
    [~, gm] = max(abs(S(2).u(1:40))); [~, gy] = max(S(2).y(1:40));
    fprintf(fid,'  eps_g: u peak %+.4f @Q%d | GDP peak %+.4f @Q%d | Okun %.3f | hours gap @Q4 %+.4f %%\n', S(2).u(gm), gm, S(2).y(gy), gy, S(2).u(gm)/abs(S(2).y(gy)), S(2).h(4));
    dU = S(3).U(1:40); [pmax, hmax] = max(dU); [pmin, hmin] = min(dU); rat = NaN; if pmax > 0 && pmin < 0, rat = abs(pmin)/pmax; end
    [~, sy] = min(S(3).y(1:20));
    fprintf(fid,'  eps_s: lobe first %+.4f @h%d, opposed %+.4f @h%d, ratio %.3f (R198a bar 0.50) | GDP trough %+.4f @Q%d\n', pmax, hmax, pmin, hmin, rat, S(3).y(sy), sy);
end
fprintf(fid,'\nSP_A KNOB: DONE\n'); fclose(fid); type(out);
