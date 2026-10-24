function sp_dy1_knock2(out)
% sp_dy1_knock2 -- ROW SP.DY1 Tier 0, Addendum B (PREREG_SP_DY1.md): R211's arm set (sp_a_speeds_knob.m's statistics) under post-compile switches
% of the market-hours host's demand-gap leg and the hat-target PAC expectation; plus the hat state's live path beside its expectation on eps_i.
% R0, T = 200, class-table impulses. Diagnostic only. Token 'SP_DY1 KNOCK2: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pn = cellstr(M_.param_names); hat = pn(startsWith(pn, 'h_pac_l_component2_'));
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
imp = @(a) str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
exo = @(a) strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), {',', ' '});
ARMS = {'eps_i', 'eps_g', 'eps_s'};
for a = 1:3, A(a).n = ARMS{a}; A(a).sz = imp(ARMS{a}); e = exo(ARMS{a}); A(a).ex = e(~cellfun(@isempty, e)); end %#ok<AGROW>
p('SP_DY1 KNOCK2 (Tier 0, R0) | consumption_joint.mod %s | %s | impulses: %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
  strjoin(arrayfun(@(x) sprintf('%s %+.4g on {%s}', x.n, x.sz, strjoin(x.ex, '+')), A, 'UniformOutput', false), ' | '));
V = {'control (the record)', {}, {};
     'demand-gap leg au_l_ygap_sr = 0', {'au_l_ygap_sr'}, {0};
     'expected-recovery loading only (h_pac_l_component2_var_AU_L_HAT_lag_1 = 0)', {'h_pac_l_component2_var_AU_L_HAT_lag_1'}, {0};
     sprintf('PE_HAT off (%d h_pac_l_component2_* = 0)', numel(hat)), hat', num2cell(zeros(1, numel(hat)));
     'au_l_ygap_sr = 0 + PE_HAT off', [{'au_l_ygap_sr'}, hat'], num2cell(zeros(1, 1 + numel(hat)))};
T = 200;
for k = 1:size(V, 1)
    M_.params = P0;
    for i = 1:numel(V{k, 2}), ip = find(strcmp(pn, V{k, 2}{i}), 1); assert(~isempty(ip), '%s', V{k, 2}{i}); M_.params(ip) = V{k, 3}{i}; end
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B);
    for a = 1:3
        X = innov0B.data; for e = 1:numel(A(a).ex), ii = find(strcmp(exonB, A(a).ex{e}), 1); assert(~isempty(ii), A(a).ex{e}); X(1, ii) = X(1, ii) + A(a).sz; end
        s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
        S(a).u = s1{'AU_U_GAP'}(rs).data - s0{'AU_U_GAP'}(rs).data; S(a).U = s1{'AU_U'}(rs).data - s0{'AU_U'}(rs).data; %#ok<AGROW>
        S(a).y = 100*(log(s1{'AU_YER'}(rs).data) - log(s0{'AU_YER'}(rs).data));
        S(a).lh = 100*(s1{'AU_L_HAT'}(rs).data - s0{'AU_L_HAT'}(rs).data); S(a).pe = 100*(s1{'pe_l_hat'}(rs).data - s0{'pe_l_hat'}(rs).data);
        yy = @(s) 100*(log(s{'AU_PQ'}((lastB+1):(lastB+40)).data) - log(s{'AU_PQ'}((lastB-3):(lastB+36)).data));
        S(a).cpi = yy(s1) - yy(s0);
        assert(all(isfinite(S(a).u)), 'non-finite u: %s %s', V{k, 1}, A(a).n);
    end
    [~, qm] = max(abs(S(1).u(1:40))); [~, qy] = min(S(1).y(1:40));
    p('\n=== %s ===\n', V{k, 1});
    p('  eps_i: u@Q10 %+.4f | u peak %+.4f @Q%d | u@Q20 %+.4f | GDP trough %+.4f @Q%d | Okun %.3f | CPI y/y trough %+.4f\n', S(1).u(10), S(1).u(qm), qm, S(1).u(20), ...
      S(1).y(qy), qy, S(1).u(qm)/abs(S(1).y(qy)), min(S(1).cpi(4:40)));
    [~, gm] = max(abs(S(2).u(1:40))); [~, gy] = max(S(2).y(1:40));
    p('  eps_g: u peak %+.4f @Q%d | GDP peak %+.4f @Q%d | Okun %.3f\n', S(2).u(gm), gm, S(2).y(gy), gy, S(2).u(gm)/abs(S(2).y(gy)));
    dU = S(3).U(1:40); [pmax, hmax] = max(dU); [pmin, hmin] = min(dU); rat = NaN; if pmax > 0 && pmin < 0, rat = abs(pmin)/pmax; end
    [~, sy] = min(S(3).y(1:20));
    p('  eps_s: lobe first %+.4f @h%d, opposed %+.4f @h%d, ratio %.3f (R198a bar 0.50) | GDP trough %+.4f @Q%d\n', pmax, hmax, pmin, hmin, rat, S(3).y(sy), sy);
    if k == 1
        q = [1 2 3 4 6 8 10 12 14 16 20 24];
        p('  fidelity (eps_i, x100): AU_L_HAT'); p(' %+7.3f', S(1).lh(q)); p('\n                          pe_l_hat'); p(' %+7.3f', S(1).pe(q));
        p('\n                          (Q%s)\n', strjoin(arrayfun(@num2str, q, 'UniformOutput', false), ' Q'));
        [~, qlh] = min(S(1).lh(1:40)); p('  AU_L_HAT trough @Q%d; pe_l_hat > 0 (expected rise) from Q%d\n', qlh, find(S(1).pe(1:40) > 0, 1));
    end
end
M_.params = P0;
p('\nSP_DY1 KNOCK2: DONE\n');
end
