% pg_rev_probe -- the resource-revenue gap on the no-shock path (2026-11-21, after row PG; the principal: "explore the falling revenue").
% AU_GOV_DEBT_RES = AU_GOV_DEBT_RES(-1) - AU_REV_RES_GAP falls in a straight line on the R0 no-shock path: AU_REV_RES_GAP sits near +0.82.
% This reads WHY (the two legs, the mining shares of nominal GDP against the reference shares in its law, the share split into volume and
% relative price, the commodity price against its history) and WHAT IT FEEDS (the budget balance, public wealth, the tax gap, their
% resource-only twins and the reference path transfers net out), in two arms: the live model, and au_pg_eff_on = 0 (the law before row PG
% on the SAME launch calibration: indicative, not the record before the row). A read: no wall, no verdict.
% CWD = auspac/model. ENV: PRV_OUT, PRV_T (default 400).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'pg_rev_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('PRV_T')), T = str2double(getenv('PRV_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pv = @(n) M_.params(strcmp(M_.param_names, n));
fid = fopen(getenv('PRV_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'PG REV PROBE | R0 no-shock path | T=%d | stamp %s\n', T, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'law: AU_REV_RES_GAP = 100*au_chi_cit_gos*(AU_GOS_M/AU_YEN - au_gosm_y0) + 100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1) - au_vnm_y0)   [per cent of GDP]\n');
fprintf(fid, 'parameters: au_chi_cit_gos %.5f | au_gosm_y0 %.5f | au_chi_roy_vn %.5f | au_vnm_y0 %.5f\n', pv('au_chi_cit_gos'), pv('au_gosm_y0'), pv('au_chi_roy_vn'), pv('au_vnm_y0'));
jsw = find(strcmp(M_.param_names, 'au_pg_eff_on')); assert(isscalar(jsw) && M_.params(jsw) == 1, 'pg_rev_probe: au_pg_eff_on is not 1 in the live model');
arms = {'LIVE (au_pg_eff_on = 1)', 1; 'SWITCH OFF (au_pg_eff_on = 0, the same launch calibration: INDICATIVE)', 0};
for a = 1:size(arms, 1)
    M_.params(jsw) = arms{a, 2};
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    sim = auspac_simul_bw(initB, T, innov0B);
    G = @(v) prv_get(sim, innov0B, exonB, rs, v, T);
    yen = G('AU_YEN'); yer = G('AU_YER'); vnm = G('AU_VN_M'); gos = G('AU_GOS_M');
    leg1 = 100*pv('au_chi_cit_gos')*(gos./yen - pv('au_gosm_y0'));
    leg2 = 100*pv('au_chi_roy_vn')*(vnm./yen - pv('au_vnm_y0'));          % the law reads this leg one quarter back
    rows = {'AU_REV_RES_GAP', G('AU_REV_RES_GAP'); '  profit-tax leg', leg1; '  royalty leg (same quarter)', leg2; ...
            'AU_GOS_M / AU_YEN', gos./yen; 'AU_VN_M / AU_YEN', vnm./yen; 'AU_COE_M / AU_VN_M', G('AU_COE_M')./vnm; ...
            'AU_Q_M / AU_YER (volume share)', G('AU_Q_M')./yer; 'mining price / GDP deflator', (vnm./G('AU_Q_M'))./(yen./yer); ...
            'AU_P_QM_L - Q1 (per cent)', G('AU_P_QM_L') - prv_first(G('AU_P_QM_L')); 'AU_PADJ_M - Q1 (per cent)', G('AU_PADJ_M') - prv_first(G('AU_PADJ_M')); ...
            '100*log(YEN/YER) - PTREND, - Q1', 100*log(yen./yer) - G('AU_PTREND_L') - prv_first(100*log(yen./yer) - G('AU_PTREND_L')); ...
            'AU_PI_Q_M (per cent a quarter)', G('AU_PI_Q_M'); 'AU_S_GAP (per cent)', G('AU_S_GAP'); 'AU_S_BAR (per cent)', G('AU_S_BAR'); ...
            'AU_PBW_DEV', G('AU_PBW_DEV'); 'AU_PQ_NM_CYC', G('AU_PQ_NM_CYC'); ...
            'AU_PCOM_L', G('AU_PCOM_L'); 'AU_PCOM_BAR', G('AU_PCOM_BAR'); 'AU_PCOM_AUD_EQ', G('AU_PCOM_AUD_EQ'); ...
            'AU_B_G', G('AU_B_G'); 'AU_B_G_RES', G('AU_B_G_RES'); 'AU_W_G_GAP', G('AU_W_G_GAP'); 'AU_W_G_RES', G('AU_W_G_RES'); ...
            'AU_TAU_G_GAP', G('AU_TAU_G_GAP'); 'AU_TAU_G_RES', G('AU_TAU_G_RES'); 'X_AU_TGRREF', G('X_AU_TGRREF'); ...
            'AU_TR_H_FISC', G('AU_TR_H_FISC'); 'AU_GOV_DEBT_RES', G('AU_GOV_DEBT_RES')};
    grid = unique([1 2 4 8 20 40 100 200 300 T]);
    fprintf(fid, '\n== ARM %s | launch %s\n%-32s', arms{a, 1}, char(lastB), 'object'); gl = compose('Q%d', grid); fprintf(fid, ' %10s', gl{:}); fprintf(fid, ' %13s\n', 'd/q last100');
    for k = 1:size(rows, 1)
        x = rows{k, 2}; fprintf(fid, '%-32s', rows{k, 1}); fprintf(fid, ' %10.5f', x(grid)); fprintf(fid, ' %+13.7f\n', (x(T) - x(T-100))/100);
    end
    if a == 1
        % history, from the simulation's own initial block: the gap, the two shares and the A$ equilibrium-rate commodity price the references were set on
        hs = sim.dates(1):lastB;
        H = @(v) sim{v}(hs).data;
        rev = H('AU_REV_RES_GAP'); sg = H('AU_GOS_M')./H('AU_YEN'); sv = H('AU_VN_M')./H('AU_YEN'); pe = H('AU_PCOM_AUD_EQ');
        nh = numel(rev); ok = isfinite(rev) & isfinite(sg) & isfinite(sv) & isfinite(pe); i0 = find(ok, 1); n = nnz(ok);
        fprintf(fid, '\n== HISTORY (the simulation''s initial block, %s to %s; %d quarters with all four series)\n', char(hs(i0)), char(lastB), n);
        fprintf(fid, 'mean over those quarters: AU_REV_RES_GAP %+.4f | AU_GOS_M/AU_YEN %.5f | AU_VN_M/AU_YEN %.5f | AU_PCOM_AUD_EQ %.5f\n', mean(rev(ok)), mean(sg(ok)), mean(sv(ok)), mean(pe(ok)));
        fprintf(fid, 'quarters with AU_REV_RES_GAP > 0: %d of %d; the last quarter it was <= 0: %s\n', nnz(rev(ok) > 0), n, char(hs(find(ok & rev <= 0, 1, 'last'))));
        fprintf(fid, '%-8s %12s %12s %12s %12s\n', 'quarter', 'REV_RES_GAP', 'GOS_M/YEN', 'VN_M/YEN', 'PCOM_AUD_EQ');
        ix = unique([i0:20:nh, nh-8:nh]);
        for k = ix, fprintf(fid, '%-8s %+12.4f %12.5f %12.5f %12.5f\n', char(hs(k)), rev(k), sg(k), sv(k), pe(k)); end
    end
end
M_.params(jsw) = 1;
fprintf(fid, 'PG REV PROBE: DONE\n'); fprintf('PG REV PROBE: DONE\n');

function x = prv_get(sim, innov, exon, rs, v, T)
% a no-shock path by name: an endogenous object from the simulation, an exogenous one from the launch innovations
if any(strcmp(sim.name, v)), x = sim{v}(rs).data; else, assert(any(strcmp(exon, v)), 'pg_rev_probe: %s is neither endogenous nor exogenous', v); x = innov{v}.data(1:T); end
end

function y = prv_first(x)
y = x(1);
end
