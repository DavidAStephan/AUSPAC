% f3_t0 -- ROW F3 Tier 0 (derived from l1_t0.m): the Taylor rule under R89, override on the record (R0, T = 200, CWD auspac/model): the G host's momentum, measured by PARAMETER OVERRIDE on the compiled
% record (a Tier 0 scan, not the build). Configs: RECORD (au_g_pac_L1 0.85, au_ecm_pac_g 0.05), CAND (au_g_pac_L1 0, the one
% pre-registered change), SENS (au_g_pac_L1 0, au_ecm_pac_g 0.10 = 1 - FR-BDF's rho 0.9; a sensitivity, never the candidate).
% For each: the eps_g arm normalised as the class table (g_gdp_pk two-pass) -> class legs, argmax over Q1-160, early lobe;
% the eps_i arm (100 bp, 0.25 on res_AU_I_GAP + res_bs_i_gap) -> GDP / business investment / CPI y/y; the three LR arms
% (population B, efficiency, inflation target) -> AU_G and GDP at Q100/Q160/Q200 against their required values.
% ⚠ Override only: history residuals and the belief companions are the record's; the build (apply_F1.py) re-derives them.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'f3_t0: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', 'f3_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
fprintf(fid, 'f3_t0 | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
CFG = {'RECORD', P0(ip('au_taylor_rho')), P0(ip('au_taylor_pi_r')), P0(ip('au_taylor_u_r')); 'R89 CONDITIONAL (u_r imposed)', 0.95042, 0.03494, P0(ip('au_taylor_u_r'))};
ARMS = shock_defs('class'); shg = ARMS(strcmp({ARMS.cert}, 'eps_g')); shi = ARMS(strcmp({ARMS.cert}, 'eps_i'));
yy4 = @(q) arrayfun(@(t) sum(q(max(1,t-3):t)), (1:numel(q))');
LRA = {'eps_pop_bar_B', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 0.01, 1.0; 'eps_eff_bar', {'AU_EFF_L'}, 0.01, 1.0; 'eps_pibar_perm', {'AU_PITAR_DEV'}, 0.25, 0};
for c = 1:size(CFG, 1)
    M_.params = P0; M_.params(ip('au_taylor_rho')) = CFG{c, 2}; M_.params(ip('au_taylor_pi_r')) = CFG{c, 3}; M_.params(ip('au_taylor_u_r')) = CFG{c, 4};
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
    fprintf(fid, '\n==== %s: au_taylor_rho %.5f au_taylor_pi_r %.5f au_taylor_u_r %.5f (override; rho, pi_r, u_r; belief companions NOT re-minted)\n', CFG{c, 1}, CFG{c, 2}, CFG{c, 3}, CFG{c, 4});
    % ---- eps_g, class normalisation
    p1 = 1.0;
    while true
        try, [s1, ~] = shock_run_arm(shg, p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1.AU_YER(rs).data)), break, end, catch, end
        p1 = p1/100; assert(p1 > 1e-8);
    end
    sc = p1/shock_base_of(shg.base_kind, s1, s0, rs, lastB);
    for pass = 1:4
        s1 = shock_run_arm(shg, sc, innov0B, exonB, initB, T, lastB); bb = shock_base_of(shg.base_kind, s1, s0, rs, lastB);
        if abs(bb - 1) < 0.01, break, end, sc = sc/bb;
    end
    a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data; dl = @(v) 100*(log(a(v)) - log(b(v))); dv = @(v) a(v) - b(v);
    G = dl('AU_G'); [gmx, qx] = max(G); [gmn, qn] = min(G);
    fprintf(fid, '  eps_g impulse %.5g (base %.4f); G path peak %+.3f %% @Q%d, trough %+.3f %% @Q%d (undershoot %.1f %% of peak)\n', sc, bb, gmx, qx, gmn, qn, max(0, -100*gmn/gmx));
    Lg = {'gdp_pct', dl('AU_YER'), '+0.855..+1.24 AGREE+'; 'business_investment_pct', 100*(log(a('AU_IB_M')+a('AU_IB_NM')) - log(b('AU_IB_M')+b('AU_IB_NM'))), '+0.58..+1.32 SPLIT';
          'imports_pct', dl('AU_M'), '+0.41..+1.13 AGREE+'; 'cpi_inflation_yy_pp', yy4(diff([0; dl('AU_PQ')])), '+0.147..+0.445 AGREE+';
          'policy_rate_ann_pp', 4*dv('AU_I_GAP'), '+0.22..+0.28 AGREE+'; 'unemployment_rate_pp', dv('AU_U'), '-0.44..-0.19 AGREE-';
          'consumption_pct', dl('AU_HH_COR'), '-0.75..-0.24 SPLIT'; 'exports_pct', dl('AU_X'), '-0.83..-0.28 AGREE-'};
    for k = 1:size(Lg, 1)
        x = Lg{k, 2}; xx = x(1:160); [~, q] = max(abs(xx)); [mxp, qp] = max(xx); [mnn, qm] = min(xx);
        fprintf(fid, '  eps_g %-24s %-22s argmax %+8.4f @Q%-3d | max %+8.4f @Q%-3d min %+8.4f @Q%-3d\n', Lg{k, 1}, Lg{k, 3}, xx(q), q, mxp, qp, mnn, qm);
    end
    % ---- eps_i, 100 bp
    s2 = shock_run_arm(shi, 0.25, innov0B, exonB, initB, T, lastB); a2 = @(v) s2{v}(rs).data; dl2 = @(v) 100*(log(a2(v)) - log(b(v)));
    Li = {'gdp_pct', dl2('AU_YER'); 'business_investment_pct', 100*(log(a2('AU_IB_M')+a2('AU_IB_NM')) - log(b('AU_IB_M')+b('AU_IB_NM'))); ...
          'cpi_inflation_yy_pp', yy4(diff([0; dl2('AU_PQ')])); 'unemployment_rate_pp', s2.AU_U(rs).data - b('AU_U'); 'policy_rate_ann_pp', 4*(s2.AU_I_GAP(rs).data - b('AU_I_GAP')); 'employment_pct', dl2('AU_N')};
    for k = 1:size(Li, 1), x = Li{k, 2}(1:160); [~, q] = max(abs(x)); fprintf(fid, '  eps_i %-24s argmax %+8.4f @Q%d\n', Li{k, 1}, x(q), q); end
    % ---- the three LR arms (levels), AU_G and GDP at Q100 / Q160 / Q200
    for k = 1:size(LRA, 1)
        X1 = innov0B.data;
        for e = 1:numel(LRA{k, 2}), j = find(strcmp(exonB, LRA{k, 2}{e}), 1); X1(:, j) = X1(:, j) + LRA{k, 3}; end
        s3 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB)); a3 = @(v) s3{v}(rs).data;
        gY = 100*(log(a3('AU_YER')) - log(b('AU_YER')));
        gU = a3('AU_U_GAP') - b('AU_U_GAP'); gN = 100*(log(a3('AU_N')) - log(b('AU_N')));
        fprintf(fid, '  LR %-15s u-gap pp Q100 %+8.4f Q160 %+8.4f Q200 %+8.4f | employment %% Q100 %+8.4f Q160 %+8.4f Q200 %+8.4f | GDP %% Q200 %+8.4f\n', LRA{k, 1}, gU([100 160 200]), gN([100 160 200]), gY(200));
    end
end
fprintf(fid, '\nF3 T0: DONE\n'); fprintf('f3_t0 -> %s\n', out);
function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
