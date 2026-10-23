function sp_sm1_decay(out)
% sp_sm1_decay -- ROW SP.SM1 Tier 0, the replacement measurement (PREREG_SP_SM1.md, deviation of 20:30): the LR3 eps_pibar_au arm (res_AU_PIBAR
% +0.25 at Q1) at T = 600 in R0; each open-row object at Q100..Q600 and its effective root Q400->Q600; and the slow SIMPLE eigenvalues of the state
% block linearised at Q200 with their null-space loadings. Objects as lr_probe.m's lr_obj (exact logs). Token 'SP_SM1 DECAY: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_SM1 DECAY (Tier 0, R0, T = 600) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 600;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; j = find(strcmp(exonB, 'res_AU_PIBAR'), 1); X(1, j) = X(1, j) + 0.25;
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
rs = (lastB+1):(lastB+T); g0 = @(v) s0{v}(rs).data; g1 = @(v) s1{v}(rs).data;
dl = @(v) 100*(log(g1(v)) - log(g0(v))); dv = @(v) g1(v) - g0(v);
O = {'AU_X', dl('AU_X'), 0.01; 'AU_G', dl('AU_G'), 0.01; 'AU_IG', dl('AU_IG'), 0.01; 'AU_HH_COR', dl('AU_HH_COR'), 0.01; 'AU_K', dl('AU_K'), 0.01;
     'AU_KB_NM', dl('AU_KB_NM'), 0.01; 'AU_YER', dl('AU_YER'), 0.01; 'AU_IH', dl('AU_IH'), 0.01;
     'AU_IB', 100*(log(g1('AU_IB_M') + g1('AU_IB_NM')) - log(g0('AU_IB_M') + g0('AU_IB_NM'))), 0.01;
     'AU_YSTAR_L', 100*dv('AU_YSTAR_L'), 0.01; 'AU_Q_NMK_L', 100*dv('AU_Q_NMK_L'), 0.01; 'K_over_YSTAR', dl('AU_K') - 100*dv('AU_YSTAR_L'), 0.01;
     'RER', dv('AU_S_GAP') + dv('AU_S_BAR'), 0.01; 'AU_NFA_GDP', dv('AU_NFA_GDP'), 0.05; 'AU_W_G_GAP', 100*dv('AU_W_G_GAP'), 0.05;
     'AU_Y_GAP (pp)', 100*dv('AU_Y_GAP'), NaN; 'AU_U_GAP (pp)', dv('AU_U_GAP'), NaN; 'AU_I_AU (pp ann)', 4*dv('AU_I_AU'), NaN; 'AU_PI_AU (pp ann)', 4*dv('AU_PI_AU'), NaN;
     'real rate (pp ann)', 4*(dv('AU_I_AU') - dv('AU_PI_AU')), NaN; 'AU_RKB_GAP', dv('AU_RKB_GAP'), NaN; 'AU_PQ (%)', dl('AU_PQ'), NaN};
Q = [100 160 200 300 400 500 600];
p('C0: Q200 vs lr_neutrality_report R0: AU_NFA_GDP %+.4f (+0.7455), RER %+.4f (-0.0396), AU_X %+.4f (-0.0195), AU_IB %+.4f (-0.0255)\n', ...
  O{14,2}(200), O{13,2}(200), O{1,2}(200), O{9,2}(200));
p('\n%-18s', 'object'); qh = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); p(' %10s', qh{:}); p(' | %8s %8s %s\n', 'root', 'hl(q)', 'verdict (tol)');
for k = 1:size(O, 1)
    x = O{k, 2}; p('%-18s', O{k, 1}); p(' %+10.5f', x(Q)); r = NaN; h = NaN;
    if sign(x(400)) == sign(x(600)) && x(400) ~= 0, r = (x(600)/x(400))^(1/200); h = log(0.5)/log(r); end
    tol = O{k, 3}; v = 'report';
    if ~isnan(tol)
        if abs(x(600)) < tol/10, v = 'settled by Q600';
        elseif abs(x(600)/x(400)) > 0.9, v = 'LEVELS OFF (permanent?)';
        else, v = 'still decaying'; end
    end
    p(' | %8.5f %8.1f %s (%g)\n', r, h, v, tol);
end
% slow SIMPLE eigenvalues of the state block linearised at Q200, with null-space loadings
s0f = consumption_joint.dynamic_set_auxiliary_series(s0, M_.params);
en = cellstr(M_.endo_names); n = M_.endo_nbr; xn = cellstr(M_.exo_names);
Y = NaN(2, n); for i = 1:n, a = s0f{en{i}}.data; Y(:, i) = a(end-T+199:end-T+200); end
x = zeros(numel(xn), 1); Xd = innov0B.data; for k = 1:numel(exonB), jj = find(strcmp(xn, exonB{k}), 1); if ~isempty(jj), x(jj) = Xd(200, k); end, end
ss = zeros(n, 1); if isfield(oo_, 'steady_state') && numel(oo_.steady_state) == n, ss = oo_.steady_state; end
g = full(consumption_joint.dynamic_g1([Y(1, :)'; Y(2, :)'; Y(2, :)'], x, M_.params, ss, M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm = g(:, 1:n); J0 = g(:, n+1:2*n); A = -J0 \ Jm; S = find(any(Jm ~= 0, 1)); As = A(S, S); lam = eig(As);
[~, o] = sort(abs(lam), 'descend'); p('\nslow eigenvalues of the state block @Q200 (|lambda| >= 0.97), multiplicity and null-space loadings (orig endogenous, level vars scaled to %%):\n');
done = [];
for t = o'
    l = lam(t); if abs(l) < 0.97, break, end
    if any(abs(done - l) < 1e-7), continue, end
    m = nnz(abs(lam - l) < 1e-7); done(end+1) = l; %#ok<AGROW>
    [~, sv, vv] = svd(As - l*eye(numel(S))); vn = vv(:, end); nul = nnz(diag(sv) < 1e-9 * sv(1));
    sc = abs(vn); yS = abs(Y(2, S))'; lv = yS > 10; sc(lv) = sc(lv) .* 100 ./ yS(lv); sc(S > M_.orig_endo_nbr) = 0; [~, oo] = sort(sc, 'descend');
    p('  %+.6f%+.6fi |%.6f| hl %7.1f q  mult %d  geo %d | %s\n', real(l), imag(l), abs(l), log(0.5)/log(abs(l)), m, nul, strjoin(en(S(oo(1:6)))', ', '));
end
p('SP_SM1 DECAY: DONE\n');
end
