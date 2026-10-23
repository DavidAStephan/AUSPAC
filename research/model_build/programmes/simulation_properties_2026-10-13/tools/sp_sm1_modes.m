function sp_sm1_modes(out)
% sp_sm1_modes -- ROW SP.SM1 Tier 0 (PREREG_SP_SM1.md; DIAGNOSTIC, the live record, no model change): the slow modes behind the open LR rows.
% R0: the compiled backward model linearised on its own no-shock path at Q200 (Dynare 7 dynamic_g1 on [y(t-1); y(t); y(t+1)]), A = -J0\J(-1),
% eig(A) = (lambda, V); the LR3 eps_pibar_au arm (res_AU_PIBAR +0.25 at Q1, the class table's size) projected d(200) = V c; per mode its share of
% each open-row object (the lr_probe objects written as linear functionals of d). Bars C0 (reproduce the LR report) and C1 (the projection and
% the linear propagation A^40 d(160) ~ d(200)). Token 'SP_SM1 MODES: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_SM1 MODES (Tier 0, R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; j = find(strcmp(exonB, 'res_AU_PIBAR'), 1); assert(~isempty(j), 'sp_sm1: res_AU_PIBAR not exogenous');
X(1, j) = X(1, j) + 0.25; s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
s0 = consumption_joint.dynamic_set_auxiliary_series(s0, M_.params); s1 = consumption_joint.dynamic_set_auxiliary_series(s1, M_.params);
en = cellstr(M_.endo_names); n = M_.endo_nbr; xn = cellstr(M_.exo_names);
Y0 = NaN(T+1, n); Y1 = NaN(T+1, n);   % row q+1 = quarter q (row 1 = the last history quarter)
for i = 1:n
    a0 = s0{en{i}}.data; a1 = s1{en{i}}.data; Y0(:, i) = a0(end-T:end); Y1(:, i) = a1(end-T:end);
end
p('endogenous %d (orig %d); non-finite at Q199/Q200 in the no-shock path: %d\n', n, M_.orig_endo_nbr, nnz(~isfinite(Y0(end-1:end, :))));
% ---- the linearisation at Q200 (and Q100 for the spectrum check)
ss = zeros(n, 1); if isfield(oo_, 'steady_state') && numel(oo_.steady_state) == n, ss = oo_.steady_state; end
[A, ~, nzlead] = companion(T, Y0, innov0B, exonB, xn, ss, n);
[A100, ~, ~] = companion(100, Y0, innov0B, exonB, xn, ss, n);
p('C-LEAD: nonzero lead-block Jacobian entries %d (a backward model must have 0)\n', nzlead);
[V, D] = eig(A); lam = diag(D); lam100 = eig(A100);
md = abs(lam); hl = log(0.5) ./ log(md);
p('spectrum @Q200: |lambda| >= 1-1e-6: %d | 0.99..1: %d | 0.95..0.99: %d | max |lambda| %.6f (@Q100 %.6f)\n', nnz(md >= 1-1e-6), nnz(md >= 0.99 & md < 1-1e-6), ...
  nnz(md >= 0.95 & md < 0.99), max(md), max(abs(lam100)));
% ---- the arm's deviation and the objects
d = (Y1 - Y0)';   % n x (T+1)
iv = @(v) find(strcmp(en, v), 1);
W = struct();
for v = {'AU_X','AU_G','AU_IG','AU_HH_COR','AU_K','AU_KB_NM','AU_YER','AU_IH'}
    w = zeros(n, 1); w(iv(v{1})) = 100 / Y0(end, iv(v{1})); W.(v{1}) = w;
end
w = zeros(n, 1); ib = Y0(end, iv('AU_IB_M')) + Y0(end, iv('AU_IB_NM')); w(iv('AU_IB_M')) = 100/ib; w(iv('AU_IB_NM')) = 100/ib; W.AU_IB = w;
for v = {'AU_YSTAR_L','AU_Q_NMK_L'}, w = zeros(n, 1); w(iv(v{1})) = 100; W.(v{1}) = w; end
w = zeros(n, 1); w(iv('AU_K')) = 100 / Y0(end, iv('AU_K')); w(iv('AU_YSTAR_L')) = -100; W.K_over_YSTAR = w;
w = zeros(n, 1); w(iv('AU_S_GAP')) = 1; w(iv('AU_S_BAR')) = 1; W.RER = w;
w = zeros(n, 1); w(iv('AU_NFA_GDP')) = 1; W.AU_NFA_GDP = w;
w = zeros(n, 1); w(iv('AU_W_G_GAP')) = 100; W.AU_W_G_GAP = w;
ob = fieldnames(W); no = numel(ob); val = zeros(no, 1);
for k = 1:no, val(k) = W.(ob{k})' * d(:, end); end
% C0: against lr_neutrality_report.txt's R0 eps_pibar_au rows (log objects linearised at Q200 -- the report uses exact logs)
ref = struct('AU_NFA_GDP', 0.7455, 'RER', -0.0396, 'AU_X', -0.0195, 'AU_IB', -0.0255);
c0 = true; p('\nC0 (vs lr_neutrality_report R0 eps_pibar_au @Q200):');
for f = fieldnames(ref)', k = find(strcmp(ob, f{1})); ok = abs(val(k) - ref.(f{1})) < 1e-3; c0 = c0 && ok; p(' %s %+.4f (report %+.4f) %d |', f{1}, val(k), ref.(f{1}), ok); end
p(' => C0 %s\n', string(c0));
% C1: the STATE block (variables entering lagged: nonzero columns of J(-1)); eig(A) = eig(A(S,S)) plus zeros. d(200) = A(:,S) d_S(199)
% one step on; d_S(199) = Vs c; mode i's contribution to object k = (w_k' A(:,S) Vs(:,i)) c_i.
nanv = find(any(~isfinite(d(:, end-41:end)), 2)); p('non-finite deviation series (Q159..Q200): %d %s\n', numel(nanv), strjoin(en(nanv(1:min(10,end)))', ', '));
[~, Jm, ~] = companion(T, Y0, innov0B, exonB, xn, ss, n); S = find(any(Jm ~= 0, 1)); S = setdiff(S, nanv);
Ass = A(S, S); [Vs, Ds] = eig(Ass); lam = diag(Ds); md = abs(lam); hl = log(0.5) ./ log(md);
p('states %d; cond(Vs) %.2e; slow state spectrum |lambda| >= 0.95: %d\n', numel(S), cond(Vs), nnz(md >= 0.95));
dS = d(S, end-1); cc = Vs \ dS; r1 = norm(Vs*cc - dS) / norm(dS);
B = A(:, S); B(nanv, :) = 0;
dp = A^40 * d(:, end-40); dp(nanv) = 0; rel = zeros(no, 1); one = zeros(no, 1);
for k = 1:no, rel(k) = abs(W.(ob{k})' * dp - val(k)) / max(abs(val(k)), 1e-12); one(k) = abs(W.(ob{k})' * B * dS - val(k)) / max(abs(val(k)), 1e-12); end
p('C1: state projection residual %.2e (bar 1e-8) | one-step A d(199) vs d(200) max relative miss %.3f | A^40 d(160) vs d(200) max relative miss %.3f (bar 0.10) => C1 %s\n', ...
  r1, max(one), max(rel), string(r1 < 1e-8 && max(rel) < 0.10));
p('   A^40 miss per object: '); for k = 1:no, p('%s %.3f ', ob{k}, rel(k)); end; p('\n');
CT = zeros(no, numel(S)); for k = 1:no, CT(k, :) = real((W.(ob{k})' * B * Vs) .* cc.'); end
val1 = sum(CT, 2); p('identity: max |sum_i contrib - one-step object| %.2e\n', max(abs(val1 - cellfun(@(f) W.(f)' * B * dS, ob))));
sc = sum(abs(CT) ./ max(abs(val1), 1e-12), 1);
[~, o] = sort(sc, 'descend'); used = false(numel(S), 1);
p('\n=== modes ranked by their share of the %d open-row objects at Q200 (conjugate pairs merged; share = contribution / object) ===\n', no);
p('%-4s %-22s %8s %7s | %s\n', '#', 'lambda', '|lambda|', 'hl(q)', strjoin(cellfun(@(s) sprintf('%9s', s(1:min(9,end))), ob', 'UniformOutput', false), ' '));
nrep = 0;
for t = o
    if used(t), continue, end
    pr = find(abs(lam - conj(lam(t))) < 1e-10 & ~used); pr = unique([t; pr(:)]); used(pr) = true;
    sh = sum(CT(:, pr), 2) ./ val1;
    nrep = nrep + 1; if nrep > 14, break, end
    p('%-4d %+.5f%+.5fi %8.5f %7.1f |', nrep, real(lam(t)), abs(imag(lam(t))), md(t), hl(t));
    for k = 1:no, p(' %9.3f', sh(k)); end
    vv = abs(Vs(:, t)); yS = abs(Y0(end, S))'; scl = ones(numel(S), 1); lv = yS > 10; scl(lv) = 100 ./ yS(lv); vv = vv .* scl;
    vv(S > M_.orig_endo_nbr) = 0; [~, oo] = sort(vv, 'descend');
    p(' | %s\n', strjoin(en(S(oo(1:8)))', ', '));
end
ur = md >= 1-1e-6; p('\nUNIT-ROOT share of each object''s Q200 deviation (|lambda| >= 1-1e-6, %d roots): ', nnz(ur));
for k = 1:no, p('%s %+.3f ', ob{k}, sum(CT(k, ur)) / val1(k)); end; p('\n');
p('objects @Q200: '); for k = 1:no, p('%s %+.4f ', ob{k}, val(k)); end; p('\n');
p('SP_SM1 MODES: DONE\n');
end

function [A, Jm, nzlead] = companion(q, Y0, innov0B, exonB, xn, ss, n)
global M_ %#ok<GVMIS>
x = zeros(numel(xn), 1); Xd = innov0B.data;
for k = 1:numel(exonB), jj = find(strcmp(xn, exonB{k}), 1); if ~isempty(jj), x(jj) = Xd(q, k); end, end
y3 = [Y0(q, :)'; Y0(q+1, :)'; Y0(q+1, :)'];
g1 = consumption_joint.dynamic_g1(y3, x, M_.params, ss, M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr);
g1 = full(g1); Jm = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jp = g1(:, 2*n+1:3*n); nzlead = nnz(Jp);
A = -J0 \ Jm;
end
