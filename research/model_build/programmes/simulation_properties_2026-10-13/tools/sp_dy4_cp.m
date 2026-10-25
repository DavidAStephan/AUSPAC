function sp_dy4_cp(out)
% sp_dy4_cp -- ROW SP.DY4 Tier 0 (PREREG_SP_DY4.md; R333): the cost-push arm (comparator costpush_1pct_ruleoff: variant rulefix_fxfix, a one-quarter
% residual on res_AU_PQ_NM scaled so log AU_PQ_NM is +1 % at Q1), R0, T = 200: GDP contributions; the real-wage-leg switch; the unemployment split.
% Token 'SP_DY4 CP: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_DY4 CP (Tier 0, R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
VAR = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
BASE = fileread('/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_dy1a/clone/base_joint.mod');
tk = regexp(BASE, '^(h_pac_l_component2_\w+) = ([^;]+);', 'tokens', 'lineanchors'); HAT = {}; for i = 1:numel(tk), HAT = [HAT, {tk{i}{1}, str2double(tk{i}{2})}]; end %#ok<AGROW>
SW = {'record hat literals (dd9b5b93; C0 judged here)', HAT; 'control (rulefix_fxfix)', {}; 'real-wage leg of the live hat law off (au_n_rw zeroed)', {'au_n_rw', 0}};
T = 200; Cn = {'AU_HH_COR', 'AU_IB_M', 'AU_IB_NM', 'AU_IH', 'AU_X', 'AU_M', 'AU_G', 'AU_IG', 'AU_IV_L', 'AU_REST_DEM', 'AU_C_RDEV'};
sg = ones(1, numel(Cn)); sg(strcmp(Cn, 'AU_M')) = -1; q = [1 2 3 4 6 8 10 12];
for k = 1:size(SW, 1)
    M_.params = P0; kv = [VAR, SW{k, 2}];
    for i = 1:2:numel(kv), ip = find(strcmp(pn, kv{i}), 1); assert(~isempty(ip), 'sp_dy3: %s', kv{i}); M_.params(ip) = kv{i+1}; end
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B);
    g0 = @(v) s0{v}(rs).data; Y0 = g0('AU_YER'); j = find(strcmp(exonB, 'res_AU_PQ_NM'), 1); assert(~isempty(j), 'res_AU_PQ_NM not exogenous');
    sc = 0.01;
    for pass = 1:2
        X = innov0B.data; X(1, j) = X(1, j) + sc; s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
        r1 = log(g1('AU_PQ_NM')) - log(g0('AU_PQ_NM')); sc = sc*0.01/r1(1);
    end
    X = innov0B.data; X(1, j) = X(1, j) + sc; s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
    r1 = 100*(log(g1('AU_PQ_NM')) - log(g0('AU_PQ_NM')));
    dlg = 100*(log(g1('AU_YER')) - log(Y0)); dy = 100*(g1('AU_YER') - Y0)./Y0;
    p('\n=== %s === (impulse %.5g; VA price level %% Q1..Q4 %+.3f %+.3f %+.3f %+.3f)\n', SW{k, 1}, sc, r1(1:4));
    p('%-12s', 'Q'); p(' %8d', q); p('\n%-12s', 'GDP %'); p(' %+8.3f', dlg(q)); p('\n');
    tot = zeros(T, 1);
    for i = 1:numel(Cn)
        cc = sg(i)*100*(g1(Cn{i}) - g0(Cn{i}))./Y0; tot = tot + cc;
        if max(abs(cc(1:20))) > 1e-3, p('%-12s', Cn{i}); p(' %+8.3f', cc(q)); p('\n'); end
    end
    tot = tot + 100*(s1{'res_AU_YER'}(rs).data - s0{'res_AU_YER'}(rs).data)./Y0;
    p('C1: max |sum - dGDP| / max |dGDP| = %.2e\n', max(abs(tot(1:40) - dy(1:40)))/max(abs(dy(1:40))));
    du0 = g1('AU_U_GAP') - g0('AU_U_GAP'); el = 100*(log(g1('AU_L_MKT')) - log(g0('AU_L_MKT'))); p('u pp Q1..Q12 %s\nmarket hours %% Q1..Q12 %s\n', sprintf(' %+.3f', du0(1:12)), sprintf(' %+.3f', el(1:12)));
    if k == 1
 p('C0 (CSV R0 costpush_1pct_ruleoff: GDP -0.135 @Q3, -0.151 @Q4; u -0.163 @Q6): %+.3f / %+.3f / %+.3f -> %s\n', dlg(3), dlg(4), du0(6), ...
          string(abs(dlg(3) + 0.135) < 2e-3 && abs(dlg(4) + 0.151) < 2e-3 && abs(du0(6) + 0.163) < 2e-3));
        pc = 100*(log(g1('AU_PQ')) - log(g0('AU_PQ'))); pq = 100*(log(g1('AU_PGDP')) - log(g0('AU_PGDP'))); wn = 100*(log(g1('AU_W')) - log(g0('AU_W'))); rw = 100*(g1('AU_RW_L') - g0('AU_RW_L'));
        p('prices Q1..Q8 (%% level): VA %s\n  CPI(PC) %s\n  GDP defl %s\n  nominal wage %s\n  AU_RW_L x100 %s\n', sprintf(' %+.3f', r1(1:8)), sprintf(' %+.3f', pc(1:8)), sprintf(' %+.3f', pq(1:8)), sprintf(' %+.3f', wn(1:8)), sprintf(' %+.3f', rw(1:8)));
        du = g1('AU_U_GAP') - g0('AU_U_GAP'); ub = g0('AU_UBAR_EFF')/100; N0 = g0('AU_N');
        sM = g0('AU_N_MKT')./N0; sK = g0('AU_N_NMK')./N0; sMi = g0('AU_N_M')./N0; sA = g0('AU_N_AG')./N0;
        xL = 100*(log(g1('AU_L_MKT')) - log(g0('AU_L_MKT'))); xH = g1('AU_H_GAP') - g0('AU_H_GAP');
        xT = (g1('AU_HRS_TR_L') - g0('AU_HRS_TR_L')) + (g1('AU_HMKT_REL_L') - g0('AU_HMKT_REL_L'));
        xK = 100*(log(g1('AU_N_NMK')) - log(g0('AU_N_NMK'))); xMi = 100*(log(g1('AU_N_M')) - log(g0('AU_N_M'))); xA = 100*(log(g1('AU_N_AG')) - log(g0('AU_N_AG')));
        xS = g1('AU_NSTAR_L') - g0('AU_NSTAR_L'); xP = g1('AU_LFP_GAP') - g0('AU_LFP_GAP');
        kk = -(1 - ub)*100;
        U = [kk.*sM.*xL/100, kk.*sM.*(-xH), kk.*sM.*(-xT), kk.*(sK.*xK + sMi.*xMi + sA.*xA)/100, kk.*(-xS), kk.*(-0.5*xP)];
        nm = {'mkt_hours', 'hours_per_w', 'mkt_other', 'other_heads', 'trend_heads', 'particip'};
        qq = 1:8; p('\nunemployment split (pp), Q1..Q8\n%-12s', 'du'); p(' %+8.4f', du(qq)); p('\n');
        for i = 1:numel(nm), p('%-12s', nm{i}); p(' %+8.4f', U(qq, i)); p('\n'); end
        p('%-12s', 'residual'); p(' %+8.4f', du(qq) - sum(U(qq, :), 2)); p('\n');
        lL = log(g1('AU_L_MKT')) - log(g0('AU_L_MKT')); tg = g1('AU_L_TARGET') - g0('AU_L_TARGET'); dYg = g1('AU_Y_GAP') - g0('AU_Y_GAP'); lg = @(x) [0; x(1:end-1)];
        dl2 = g1('AU_DLN_L2') - g0('AU_DLN_L2'); lo = g1('AU_L_O') - g0('AU_L_O');
        H = struct('EC', Pv('au_ecm_pac_l')*(lg(tg) - lg(lL)), 'MOM', Pv('au_l_pac_L1')*(lg(lL) - lg(lg(lL))), 'L23', Pv('au_l_pac_L2')*dl2 + Pv('au_l_pac_L3')*lg(dl2), ...
          'YSR', Pv('au_l_ygap_sr')*(g1('AU_YHAT_NM_DEM') - g0('AU_YHAT_NM_DEM')), 'DY', Pv('au_l_dy')*(dYg - lg(dYg)), 'PE_O', g1('pe_l_o') - g0('pe_l_o'), ...
          'PE_HAT', Pv('au_l_hat_w')*(g1('pe_l_hat') - g0('pe_l_hat')), 'GN', Pv('pac_l_component1_pac_growth_neutrality_correction')*(lg(lo) - lg(lg(lo))));
        hf = fieldnames(H); hs = zeros(T, 1); p('\nmarket-hours host terms per quarter (x100 log points), Q1..Q8\n%-12s', 'dlog L_MKT'); dLL = lL - lg(lL); p(' %+8.4f', 100*dLL(qq)); p('\n');
        for i = 1:numel(hf), x = H.(hf{i}); hs = hs + x; p('%-12s', hf{i}); p(' %+8.4f', 100*x(qq)); p('\n'); end
        p('%-12s', 'rest'); p(' %+8.4f', 100*(dLL(qq) - hs(qq))); p('\n');
        p('%-12s', 'Y_GAP pp'); yg = 100*(g1('AU_Y_GAP') - g0('AU_Y_GAP')); p(' %+8.4f', yg(qq)); p('\n');
    end
end
M_.params = P0; p('\nSP_DY4 CP: DONE\n');
end
