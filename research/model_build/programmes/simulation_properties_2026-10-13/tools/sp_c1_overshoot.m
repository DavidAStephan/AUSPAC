function sp_c1_overshoot(clone_root, out)
% sp_c1_overshoot -- SP.C1 v2 overshoot diagnosis (R0, the v2 clone; DIAGNOSTIC, post-compile parameter switches only).
% (A) EXACT ACCOUNTING of the hours host under eps_g: each term's deviation (shocked - no-shock), cumulated, = its contribution to the
%     deviation of 100*log AU_L_MKT; identity residual printed. Terms: EC, L1, L2, L3, pe_l_o, GN, pe_l_hat, ygap_sr, dy (growth leg), res.
% (B) KNOB: as built; dy = 0; dy halved; EC carried 0.5034 with dy kept; EC 0.5034 and dy 0. For eps_g, eps_c, eps_i: u first peak,
%     the opposite-sign extreme over Q1..Q20 and its quarter, overshoot ratio |opposite| / |first peak|, market heads and GDP at Q8.
% Token 'SP_C1 OVERSHOOT: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(clone_root, 'model')); addpath(clone_root); addpath(fullfile(clone_root, 'parity')); addpath(fullfile(clone_root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pv = @(n) M_.params(strcmp(M_.param_names, n)); T = 200;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
ctab = fileread(fullfile(clone_root, 'probes', 'class_table_report.txt'));
arm = @(a) deal(str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors')), ...
                strtrim(strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ',')));
% ---------------- (A) accounting, as built, eps_g
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0);
[sz, ex] = arm('eps_g'); X = innov0.data; for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); r = (last+1):(last+T); rl = last:(last+T-1);
d = @(n, rr) s1.(n)(rr).data - s0.(n)(rr).data; dlg = @(n, rr) log(s1.(n)(rr).data) - log(s0.(n)(rr).data);
dlogL = 100*(dlg('AU_L_MKT', r) - dlg('AU_L_MKT', rl));
C.EC      = 100*pv('au_ecm_pac_l')*(d('AU_L_TARGET', rl) - dlg('AU_L_MKT', rl));
C.L1      = 100*pv('au_l_pac_L1')*(dlg('AU_L_MKT', rl) - dlg('AU_L_MKT', rl-1));
C.L2      = 100*pv('au_l_pac_L2')*d('AU_DLN_L2', r);
C.L3      = 100*pv('au_l_pac_L3')*d('AU_DLN_L2', rl);
C.pe_l_o  = 100*d('pe_l_o', r);
C.GN      = 100*pv('pac_l_component1_pac_growth_neutrality_correction')*(d('AU_L_O', rl) - d('AU_L_O', rl-1));
C.pe_l_hat= 100*pv('au_l_hat_w')*d('pe_l_hat', r);
C.ygap_sr = 100*pv('au_l_ygap_sr')*d('AU_YHAT_NM_DEM', r);
C.growth  = 100*pv('au_l_dy')*(dlg('AU_Q_NM', r) - dlg('AU_Q_NM', rl));
f = fieldnames(C); tot = zeros(T,1); for k = 1:numel(f), tot = tot + C.(f{k}); end
Q = [1 2 3 4 6 8 10 12 16 20]; ql = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
p('SP_C1 OVERSHOOT (R0, v2 clone %s) | %s\n', clone_root, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('(A) ACCOUNTING, eps_g: CUMULATED contribution to 100*dlog AU_L_MKT (identity residual = level - sum of terms)\n%-12s%s\n', 'term', sprintf('%9s', ql{:}));
for k = 1:numel(f), c = cumsum(C.(f{k})); p('%-12s%s\n', f{k}, sprintf('%+9.4f', c(Q))); end
lev = 100*dlg('AU_L_MKT', r); p('%-12s%s\n', 'L_MKT level', sprintf('%+9.4f', lev(Q))); rs_ = lev - cumsum(tot); p('%-12s%s\n', 'residual', sprintf('%+9.1e', rs_(Q)));
dQ = 100*dlg('AU_Q_NM', r); p('%-12s%s\n', 'Q_NM level', sprintf('%+9.4f', dQ(Q)));
gap = 100*(d('AU_L_TARGET', r) - dlg('AU_L_MKT', r)); p('%-12s%s\n', 'target gap', sprintf('%+9.4f', gap(Q)));
% ---------------- (B) knob
V = {'as built (EC 0.0661, L1 0.0750, dy 0.6730)', {}; 'dy = 0', {'au_l_dy', 0}; 'dy halved (0.3365)', {'au_l_dy', 0.33648}; ...
     'EC 0.5034 (carried), dy 0.6730', {'au_ecm_pac_l', 0.5034}; 'EC 0.5034, dy 0', {'au_ecm_pac_l', 0.5034, 'au_l_dy', 0}; ...
     'EC 0.1281 (the native fit + 1.96 s.e.), dy 0.6730', {'au_ecm_pac_l', 0.1281}; 'EC 0.0971 (native + 1 s.e.), dy 0.6730', {'au_ecm_pac_l', 0.0971}};
p('\n(B) KNOB: u first peak | opposite-sign extreme Q1..Q20 (quarter) | overshoot ratio | heads @Q8 | GDP @Q8\n');
for k = 1:size(V,1)
    M_.params = P0; kv = V{k,2}; for j = 1:2:numel(kv), M_.params(strcmp(M_.param_names, kv{j})) = kv{j+1}; end
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); b0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T);
    p('=== %s\n', V{k,1});
    for a = {'eps_g','eps_c','eps_i'}
        [sz, ex] = arm(a{1}); X = innov0.data; for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end
        b1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
        du = b1.AU_U_GAP(r).data - b0.AU_U_GAP(r).data; u20 = du(1:20); [~, i1] = max(abs(u20(1:6))); pk = u20(i1);
        opp = u20 .* (sign(u20) ~= sign(pk)); [~, io] = max(abs(opp)); ov = u20(io); if sign(ov) == sign(pk), ov = 0; end
        hn = 100*(log(b1.AU_N_MKT(r).data) - log(b0.AU_N_MKT(r).data)); hy = 100*(log(b1.AU_YER(r).data) - log(b0.AU_YER(r).data));
        p('  %-6s u peak %+.4f @Q%d | opposite %+.4f @Q%d | ratio %.2f | heads@Q8 %+.3f | GDP@Q8 %+.3f\n', a{1}, pk, i1, ov, io, abs(ov)/abs(pk), hn(8), hy(8));
    end
end
p('\nSP_C1 OVERSHOOT: DONE\n'); fclose(fid); type(out);
end
