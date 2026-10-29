function cons_rule_cf(out)
% cons_rule_cf -- DIAGNOSTIC COUNTERFACTUAL, no model change: how much of R0 consumption's slow return after +100 bp is the policy rule's
% persistence? The class table's eps_i arm, R0, T = 200, re-solved with the rule's smoothing au_taylor_rho at the record value and at 0.90
% and 0.85, the long-run responses held (au_taylor_pi_r and au_taylor_u_r scaled by (1 - rho)/(1 - rho_record)). Token 'CONS RULE CF: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('CONS RULE CF (R0, diagnostic) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); ix = @(n) find(strcmp(pn, n), 1); P0 = M_.params;
r0 = P0(ix('au_taylor_rho')); pi0 = P0(ix('au_taylor_pi_r')); u0 = P0(ix('au_taylor_u_r'));
p('record rule: rho %.4f, pi %.4f, u %.4f (long-run inflation response %.2f)\n', r0, pi0, u0, pi0/(1 - r0));
T = 200; q = [4 8 12 16 24 32 40 60 80 100];
p('\n%-34s %s\n', 'quarter', sprintf(' %7d', q));
for rho = [r0 0.90 0.85]
    M_.params = P0; sc = (1 - rho)/(1 - r0);
    M_.params(ix('au_taylor_rho')) = rho; M_.params(ix('au_taylor_pi_r')) = pi0*sc; M_.params(ix('au_taylor_u_r')) = u0*sc;
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
    X = innov0B.data; for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + 0.25; end
    s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
    rr = 4*(g1('AU_I_GAP') - g0('AU_I_GAP')); cc = 100*(log(g1('AU_HH_COR')) - log(g0('AU_HH_COR'))); yy = 100*(log(g1('AU_YER')) - log(g0('AU_YER')));
    pp = 4*(g1('AU_PI_GAP') - g0('AU_PI_GAP'));
    [cm, ic] = min(cc(1:120));
    p('rho %.4f  policy rate pp ann          %s\n', rho, sprintf(' %+7.3f', rr(q)));
    p('rho %.4f  consumption %%               %s   trough %+.3f @Q%d\n', rho, sprintf(' %+7.3f', cc(q)), cm, ic);
    p('rho %.4f  GDP %%                       %s\n', rho, sprintf(' %+7.3f', yy(q)));
    p('rho %.4f  inflation gap pp ann         %s\n\n', rho, sprintf(' %+7.3f', pp(q)));
end
M_.params = P0; p('CONS RULE CF: DONE\n');
end
