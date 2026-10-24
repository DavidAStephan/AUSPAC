function sp_dy1a_read(out, R)
% sp_dy1a_read -- ROW SP.DY1a row walls (PREREG_SP_DY1a.md) on the tree R (an auspac/ folder): R0, T = 200, class-table impulses.
% W-R211: eps_i u peak, u@Q10, u@Q20 all > 0. W-S8: S8 = sum_{Q1..8} pe-part / sum_{Q1..8} EC-part of the hat component (DB1.2's definition:
% pe-part = au_l_hat_w * d pe_l_hat, EC-part = au_ecm_pac_l * au_l_hat_w * d AU_L_HAT(-1)) <= 0 on eps_i, eps_g, eps_s. Reports R211's arm set and the
% fidelity paths. Token 'SP_DY1a READ: DONE' and a verdict line 'SP_DY1a WALLS: PASS|KILL'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_DY1a READ (R0) | tree %s | consumption_joint.mod %s | %s\n', R, strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
hh = pn(startsWith(pn, 'h_pac_l_component2_var_')); p('hat loadings:'); for i = 1:numel(hh), v = Pv(hh{i}); if abs(v) > 1e-6, p(' %s %+.4g', strrep(hh{i}, 'h_pac_l_component2_var_', ''), v); end, end; p('\n');
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
imp = @(a) str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
exo = @(a) strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), {',', ' '});
ARMS = {'eps_i', 'eps_g', 'eps_s'};
for a = 1:3, A(a).n = ARMS{a}; A(a).sz = imp(ARMS{a}); e = exo(ARMS{a}); A(a).ex = e(~cellfun(@isempty, e)); end %#ok<AGROW>
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T); rl = lastB:(lastB+T-1);
s0 = auspac_simul_bw(initB, T, innov0B); ok = true; s8 = zeros(1, 3);
for a = 1:3
    X = innov0B.data; for e = 1:numel(A(a).ex), ii = find(strcmp(exonB, A(a).ex{e}), 1); assert(~isempty(ii), A(a).ex{e}); X(1, ii) = X(1, ii) + A(a).sz; end
    s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    S(a).u = s1{'AU_U_GAP'}(rs).data - s0{'AU_U_GAP'}(rs).data; S(a).U = s1{'AU_U'}(rs).data - s0{'AU_U'}(rs).data; %#ok<AGROW>
    S(a).y = 100*(log(s1{'AU_YER'}(rs).data) - log(s0{'AU_YER'}(rs).data));
    yy = @(s) 100*(log(s{'AU_PQ'}((lastB+1):(lastB+40)).data) - log(s{'AU_PQ'}((lastB-3):(lastB+36)).data)); S(a).cpi = yy(s1) - yy(s0);
    pe = Pv('au_l_hat_w')*(s1{'pe_l_hat'}(rs).data - s0{'pe_l_hat'}(rs).data);
    ec = Pv('au_ecm_pac_l')*Pv('au_l_hat_w')*(s1{'AU_L_HAT'}(rl).data - s0{'AU_L_HAT'}(rl).data);
    s8(a) = sum(pe(1:8)) / sum(ec(1:8));
    if a == 1, lh = 100*(s1{'AU_L_HAT'}(rs).data - s0{'AU_L_HAT'}(rs).data); pp = 100*pe; end
    assert(all(isfinite(S(a).u)), 'non-finite u on %s', A(a).n);
end
[~, qm] = max(abs(S(1).u(1:40))); [~, qy] = min(S(1).y(1:40));
p('eps_i: u@Q10 %+.4f | u peak %+.4f @Q%d | u@Q20 %+.4f | GDP trough %+.4f @Q%d | Okun %.3f | CPI y/y trough %+.4f\n', S(1).u(10), S(1).u(qm), qm, S(1).u(20), ...
  S(1).y(qy), qy, S(1).u(qm)/abs(S(1).y(qy)), min(S(1).cpi(4:40)));
[~, gm] = max(abs(S(2).u(1:40))); [~, gy] = max(S(2).y(1:40));
p('eps_g: u peak %+.4f @Q%d | GDP peak %+.4f @Q%d | Okun %.3f\n', S(2).u(gm), gm, S(2).y(gy), gy, S(2).u(gm)/abs(S(2).y(gy)));
dU = S(3).U(1:40); [pmax, hmax] = max(dU); [pmin, hmin] = min(dU); rat = NaN; if pmax > 0 && pmin < 0, rat = abs(pmin)/pmax; end
[~, sy] = min(S(3).y(1:20));
p('eps_s: lobe first %+.4f @h%d, opposed %+.4f @h%d, ratio %.3f (R198a bar 0.50) | GDP trough %+.4f @Q%d\n', pmax, hmax, pmin, hmin, rat, S(3).y(sy), sy);
q = [2 4 6 8 10 12 14 16 20 24];
p('fidelity eps_i x100 (Q%s): AU_L_HAT', strjoin(arrayfun(@num2str, q, 'UniformOutput', false), ' Q')); p(' %+7.3f', lh(q)); p(' | pe-part'); p(' %+7.4f', pp(q)); p('\n');
w1 = S(1).u(qm) > 0 && S(1).u(10) > 0 && S(1).u(20) > 0; ok = ok && w1;
p('W-R211 (eps_i u peak, Q10, Q20 all > 0): %s\n', string(w1));
w2 = all(s8 <= 0); ok = ok && w2;
p('W-S8 (S8 <= 0): eps_i %+.4f | eps_g %+.4f | eps_s %+.4f => %s\n', s8(1), s8(2), s8(3), string(w2));
if ok, p('SP_DY1a WALLS: PASS\n'), else, p('SP_DY1a WALLS: KILL\n'), end
p('SP_DY1a READ: DONE\n');
end
