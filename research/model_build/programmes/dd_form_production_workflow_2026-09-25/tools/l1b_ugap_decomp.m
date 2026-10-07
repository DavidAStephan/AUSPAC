% l1b_ugap_decomp -- ROW L1b: the Okun over-response decomposed, R0, T = 200, CWD auspac/model. Arms eps_g (class normalisation
% g_gdp_pk) and eps_i (0.25 on res_AU_I_GAP + belief partner). EXACT identities, each with its closure:
%   AU_U_GAP = 100*(au_phi_lfp*AU_LFP_GAP - AU_N_LEVEL) + res ;  AU_N_LEVEL = log(AU_N) - AU_NSTAR_L ;  AU_N = N_MKT + N_M + N_NMK + N_AG
% so d u-gap = 100*phi*dLFP - 100*sum_k (N_k0/N0)*dlog N_k  (to first order; the closure line prints the exact residual), and the
% output side: dY_GAP (aggregate) against the MARKET and NON-MARKET output it contains. Output: evidence/<L1B_TAG>.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'l1b: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; tag = getenv('L1B_TAG'); if isempty(tag), tag = 'l1b_ugap_decomp'; end
out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', [tag '.txt']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'l1b_ugap_decomp | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
ARMS = shock_defs('class'); Q = [1 2 3 4 6 8 12 16 20];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %8s', qlab{:});
for arm = {'eps_g', 'eps_i'}
    sh = ARMS(strcmp({ARMS.cert}, arm{1}) & strcmp({ARMS.arm}, ''));
    if strcmp(arm{1}, 'eps_g')
        p1 = 1.0;
        while true
            try, s1 = shock_run_arm(sh, p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1.AU_YER(rs).data)), break, end, catch, end
            p1 = p1/100; assert(p1 > 1e-8);
        end
        sc = p1/shock_base_of(sh.base_kind, s1, s0, rs, lastB);
        for pass = 1:4
            s1 = shock_run_arm(sh, sc, innov0B, exonB, initB, T, lastB); bb = shock_base_of(sh.base_kind, s1, s0, rs, lastB);
            if abs(bb - 1) < 0.01, break, end, sc = sc/bb;
        end
    else
        sc = 0.25; s1 = shock_run_arm(sh, sc, innov0B, exonB, initB, T, lastB);
    end
    a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data; dl = @(v) 100*(log(a(v)) - log(b(v))); dv = @(v) a(v) - b(v);
    row = @(lbl, x) fprintf(fid, '  %-46s%s\n', lbl, sprintf(' %+8.4f', x(Q)));
    fprintf(fid, '\n==== %s (impulse %.6g)\n%-48s%s\n', arm{1}, sc, '', qh);
    row('GDP %', dl('AU_YER')); row('AU_Y_GAP x100 (aggregate; read by the market target)', 100*dv('AU_Y_GAP'));
    row('AU_YHAT_NM_DEM x100 (market demand gap)', 100*dv('AU_YHAT_NM_DEM'));
    row('non-market output AU_Q_NMK %', dl('AU_Q_NMK')); row('government consumption AU_G %', dl('AU_G'));
    % employment by industry: contribution to dlog N = (N_k0/N0) * dlog N_k
    N0 = b('AU_N'); ks = {'AU_N_MKT', 'AU_N_NMK', 'AU_N_M', 'AU_N_AG'}; tot = zeros(T, 1);
    fprintf(fid, '  -- employment, contribution to 100*dlog AU_N (share at the baseline path)\n');
    for k = 1:numel(ks)
        bk = b(ks{k}); c = (bk./N0).*dl(ks{k}); tot = tot + c; row(sprintf('%s (share %.3f) %%-contribution', ks{k}, bk(1)/N0(1)), c);
    end
    row('SUM', tot); row('100*dlog AU_N', dl('AU_N'));
    row('AU_N_MKT % (own)', dl('AU_N_MKT')); row('AU_N_NMK % (own)', dl('AU_N_NMK'));
    row('AU_N_HAT x100 (market target''s cyclical leg)', 100*dv('AU_N_HAT')); row('AU_N_TARGET x100', 100*dv('AU_N_TARGET'));
    % the u-gap identity
    phi = P('au_phi_lfp'); u1 = 100*phi*dv('AU_LFP_GAP'); u2 = -100*dv('AU_N_LEVEL'); u3 = dv('res_AU_U_GAP');
    fprintf(fid, '  -- AU_U_GAP = 100*(%.2f*LFP_GAP - N_LEVEL) + res\n', phi);
    row('participation leg 100*phi*dLFP_GAP', u1); row('employment leg -100*dN_LEVEL', u2); row('residual', u3); row('SUM', u1+u2+u3); row('AU_U_GAP (pp)', dv('AU_U_GAP'));
    row('trend employment AU_NSTAR_L x100 (moves N_LEVEL too)', 100*dv('AU_NSTAR_L'));
    row('hours gap AU_H_GAP x100 (not in the u-gap)', 100*dv('AU_H_GAP'));
    g = dl('AU_YER'); u = dv('AU_U_GAP'); [~, qg] = max(abs(g(1:40))); [~, qu] = max(abs(u(1:40)));
    fprintf(fid, '  Okun ratio at the extrema: u %+.4f @Q%d / GDP %+.4f @Q%d = %.3f pp per %%\n', u(qu), qu, g(qg), qg, u(qu)/g(qg));
end
fprintf(fid, '\nL1b DECOMP: DONE\n'); fprintf('l1b -> %s\n', out);
