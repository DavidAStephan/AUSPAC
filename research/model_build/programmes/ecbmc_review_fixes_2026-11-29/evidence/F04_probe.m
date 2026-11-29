% F04_probe -- review 2026-11-29 F04: R0, on the joint in THIS tree (CWD = auspac/model of the Tier D workspace).
% (1) the NO-SHOCK path: dwelling investment against its target and against efficiency labour, at several quarters;
% (2) a population LEVEL step (+1 %, the LR arm eps_pop_bar_B) and (3) a permanent +0.1 pp/q change in population GROWTH
%     (AU_POP_L, AU_NSUP_L, AU_LSUP_L ramp together): deviations of log(AU_IH) - AU_IH_TARGET and of log(AU_IH) - AU_ELS_L.
% Diagnostic, not scoreable. Token 'F04 PROBE: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'F04_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 400;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
pv = @(n) M_.params(strcmp(M_.param_names, n));
tag = getenv('F04_TAG');
gap = @(s) 100*(log(s.AU_IH(rs).data) - s.AU_IH_TARGET(rs).data);
iel = @(s) 100*(log(s.AU_IH(rs).data) - s.AU_ELS_L(rs).data);
kel = @(s) 100*(log(s.AU_KH(rs).data) - s.AU_ELS_L(rs).data);
gih = @(s) 100*(log(s.AU_IH(rs).data) - log(s.AU_IH(rs-1).data));
Q = [1 2 4 8 20 40 100 200 400];
fprintf('F04 PROBE | joint %s | T=%d | au_ih_pop %.3f au_g_pop %.4f au_ecm_pac_ih %.3f\n', tag, T, pv('au_ih_pop'), pv('au_g_pop'), pv('au_ecm_pac_ih'));
fprintf('(1) NO-SHOCK PATH (percent): IH-target gap, IH growth, log IH - ELS (change since Q1), log KH - ELS (change since Q1), AU_HD_GAP x100, AU_Y_GAP x100\n');
g0 = gap(s0); i0 = iel(s0); k0 = kel(s0); d0 = gih(s0); h0 = 100*s0.AU_HD_GAP(rs).data; y0 = 100*s0.AU_Y_GAP(rs).data;
for q = Q
    fprintf('F04 NOSHOCK %s Q%-4d gap %+10.5f  dlogIH %+9.5f  IH/ELS %+10.5f  KH/ELS %+10.5f  HD_GAP %+9.5f  Y_GAP %+9.5f\n', tag, q, g0(q), d0(q), i0(q)-i0(1), k0(q)-k0(1), h0(q), y0(q));
end
fprintf('F04 NOSHOCK LEVEL %s | 100*(log IH - ELS) Q1 %+.5f Q400 %+.5f | 100*(log KH - ELS) Q1 %+.5f Q400 %+.5f\n', tag, i0(1), i0(T), k0(1), k0(T));
ix = cellfun(@(n) find(strcmp(exon, n)), {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'});
X1 = innov0.data; X1(:, ix) = X1(:, ix) + 0.01;
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
X2 = innov0.data; X2(:, ix) = X2(:, ix) + 0.001*(1:T)';
s2 = auspac_simul_bw(init, T, dseries(X2, last+1, exon), [2 9 0]);
fprintf('(2) population LEVEL +1 %% and (3) population GROWTH +0.1 pp/q for ever: deviations from the no-shock path (percent)\n');
g1 = gap(s1) - g0; i1 = iel(s1) - i0; g2 = gap(s2) - g0; i2 = iel(s2) - i0; k2 = kel(s2) - k0; k1 = kel(s1) - k0;
l1 = 100*(log(s1.AU_IH(rs).data) - log(s0.AU_IH(rs).data));
for q = Q
    fprintf('F04 ARMS %s Q%-4d LEVEL: dlogIH %+9.5f gap %+9.5f KH/ELS %+9.5f | GROWTH: gap %+9.5f IH/ELS %+9.5f KH/ELS %+9.5f\n', tag, q, l1(q), g1(q), k1(q), g2(q), i2(q), k2(q));
end
fprintf('F04 PROBE: DONE\n');
