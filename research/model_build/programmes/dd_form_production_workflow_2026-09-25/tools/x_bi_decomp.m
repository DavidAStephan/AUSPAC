% x_bi_decomp -- PHASE P2 (rows X1, X2, X4b): the business-investment response to eps_s, eps_wdr and eps_tp decomposed, R0, T = 200,
% CWD auspac/model. Sizes are the class table's own (ARM lines: eps_s res -9.4165 on res_AU_S_GAP + belief partner, eps_wdr level
% 0.01 on AU_WDR_L, eps_tp 0.25 on res_AU_TP). EXACT identities with closures, the P0.6 idiom:
%   (a) the non-mining host law term by term, cumulated to a level contribution;
%   (b) AU_RKB_GAP by input, each through its AR(1); (c) the relative price of capital AU_RP_K = P_IB + P* - P_QNM - launch, by leg.
% Output: evidence/x_bi_decomp.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'x_bi: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', 'x_bi_decomp.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'x_bi_decomp | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
ARMS = shock_defs('class'); Q = [1 2 4 6 8 12 16 20 30 40];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %8s', qlab{:});
SZ = {'eps_s', -9.4164779; 'eps_wdr', 0.01; 'eps_tp', 0.25};
lag = @(x) [0; x(1:end-1)];
ecm = P('au_ecm_pac_binv'); sig = P('sigma_nm_w'); L1 = P('au_ib_nm_pac_L1'); L2 = P('au_ib_nm_pac_L2');
gn = P('pac_binv_component1_pac_growth_neutrality_correction'); hw = P('au_binv_hat_w'); yg = P('au_binv_ygap'); kq = P('au_binv_kacc');
ri = P('au_rkb_i10y'); ar = P('au_rkb_ar_L1'); fi = P('au_rkb_fisher'); rp = P('au_rkb_rpk'); cg = P('au_rkb_cgk'); ct = P('au_rkb_cit');
fprintf(fid, 'host params: ecm %.4g sigma %.4g L1 %.4g L2 %.4g hat_w %.4g ygap %.4g kacc %.4g | user cost: i10y %.4g AR %.4g fisher %.4g rpk %.4g cgk %.4g cit %.4g\n', ...
        ecm, sig, L1, L2, hw, yg, kq, ri, ar, fi, rp, cg, ct);
for k = 1:size(SZ, 1)
    sh = ARMS(strcmp({ARMS.cert}, SZ{k, 1}) & strcmp({ARMS.arm}, ''));
    s1 = shock_run_arm(sh, SZ{k, 2}, innov0B, exonB, initB, T, lastB);
    a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data; dl = @(v) 100*(log(a(v)) - log(b(v))); dv = @(v) a(v) - b(v);
    row = @(lbl, x) fprintf(fid, '  %-44s%s\n', lbl, sprintf(' %+8.4f', x(Q)));
    fprintf(fid, '\n==== %s (size %.6g)\n%-46s%s\n', SZ{k, 1}, SZ{k, 2}, '', qh);
    row('business investment (IB_M + IB_NM) %', 100*(log(a('AU_IB_M') + a('AU_IB_NM')) - log(b('AU_IB_M') + b('AU_IB_NM'))));
    row('AU_IB_NM %', dl('AU_IB_NM')); row('AU_IB_M %', dl('AU_IB_M')); row('GDP %', dl('AU_YER')); row('consumption %', dl('AU_HH_COR'));
    row('AU_S_GAP (%; negative = appreciation)', dv('AU_S_GAP'));
    % (a) the host law
    dlnib = diff([0; dl('AU_IB_NM')])/100; lnib = dl('AU_IB_NM')/100; rkb = dv('AU_RKB_GAP'); ibo = dv('AU_IB_NM_O');
    t = {'user cost ecm*sigma*RKB_GAP(-2)', ecm*sig*lag(lag(rkb)); 'level gap ecm*(IB_NM_O - lnIB)(-1)', ecm*(lag(ibo) - lag(lnib));
         'own lags', L1*lag(dlnib) + L2*lag(lag(dlnib)); 'PAC expectations', dv('pe_ibnm_o') + hw*dv('pe_ibhat');
         'growth-neutrality', gn*lag(diff([0; ibo])); 'accelerator ygap*dYHAT(-1)', yg*lag(diff([0; dv('AU_YHAT_NM_DEM')]));
         'capital gap kacc*Q_GAP(-1)', kq*lag(dv('AU_Q_GAP')); 'residual', dv('res_AU_IB_NM')};
    fprintf(fid, '  -- (a) AU_IB_NM host, each term cumulated to a level contribution (%%)\n');
    S = zeros(T, 1);
    for j = 1:size(t, 1), c = 100*cumsum(t{j, 2}); S = S + c; row(t{j, 1}, c); end
    row('SUM', S); row('closure', S - dl('AU_IB_NM'));
    row('AU_IB_NM_O (target capacity part) x100', 100*ibo); row('AU_Q_GAP x100', 100*dv('AU_Q_GAP'));
    % (b) the user cost
    f = @(x) filter(1, [1 -ar], x);
    u1 = f(ri*dv('AU_I10Y_GAP')); u2 = f(-fi*(dv('AU_PIBAR') - dv('AU_PITAR_EFF'))); u3 = f(rp*dv('AU_RP_K')/100); u4 = f(-cg*dv('AU_CG_K')); u5 = f(ct*dv('AU_TAU_CIT_GAP')); u6 = f(dv('res_AU_RKB_GAP'));
    fprintf(fid, '  -- (b) AU_RKB_GAP (pp) by input\n');
    row('10-y rate', u1); row('Fisher (anchor)', u2); row('relative price of capital rpk*RP_K/100', u3); row('capital gains -cgk*CG_K', u4); row('CIT', u5); row('residual', u6);
    row('SUM', u1+u2+u3+u4+u5+u6); row('AU_RKB_GAP', rkb); row('AU_I10Y_GAP (%/q)', dv('AU_I10Y_GAP'));
    % (c) the relative price of capital
    fprintf(fid, '  -- (c) AU_RP_K = P_IB_L + P_STAR_L - P_QNM_L (percent log points)\n');
    row('investment-goods price P_IB_L', dv('AU_P_IB_L')); row('P_STAR_L', dv('AU_P_STAR_L')); row('- VA deflator P_QNM_L', -dv('AU_P_QNM_L')); row('AU_RP_K', dv('AU_RP_K'));
end
fprintf(fid, '\nX_BI DECOMP: DONE\n'); fprintf('x_bi -> %s\n', out);
