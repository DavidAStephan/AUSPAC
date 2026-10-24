function sp_dy2_tp(out)
% sp_dy2_tp -- ROW SP.DY2 Tier 0 (PREREG_SP_DY2.md; R333): the term-premium arm tp_100bp_rho091_ruleoff exactly as comparator_arms_probe builds it
% (variant rulefix_fxfix; res_AU_TP open-loop on 0.25*0.91^(t-1) through the inverse AR filter), R0, T = 200. GDP split into its expenditure
% contributions; channel switches; paths. Diagnostic. Token 'SP_DY2 TP: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_DY2 TP (Tier 0, R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
VAR = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
FISC = {'au_tauG_ygap',0,'au_rho_stab_2',0,'au_kappa_wG_stab',0,'au_tau_gst_y',0,'au_cit_ygap',0,'alpha_tau',0,'au_alpha_tr_u',0,'au_alpha_tr_tauG',0,'au_alpha_tr_payg',0};
BASE = fileread('/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_dy1a/clone/base_joint.mod');
tk = regexp(BASE, '^(h_pac_l_component2_\w+) = ([^;]+);', 'tokens', 'lineanchors'); HAT = {}; for i = 1:numel(tk), HAT = [HAT, {tk{i}{1}, str2double(tk{i}{2})}]; end %#ok<AGROW>
assert(numel(tk) == 19, 'sp_dy2: expected 19 record hat literals, found %d', numel(tk));
SW = {'record hat literals (dd9b5b93 exactly; C0 is judged here)', HAT;
      'control (the provisional record 0b94a213, rulefix_fxfix)', {};
      'user cost off (au_rkb_i10y = 0)', {'au_rkb_i10y', 0};
      'deposit channel off (au_omega_dep = 1)', {'au_omega_dep', 1};
      'sector asset-rate gaps frozen (au_rho_i_asset = 1)', {'au_rho_i_asset', 1};
      'fiscal feedback off (FISC)', FISC;
      'all four off', [{'au_rkb_i10y', 0, 'au_omega_dep', 1, 'au_rho_i_asset', 1}, FISC]};
T = 200; t = (1:T)'; Cn = {'AU_HH_COR', 'AU_IB_M', 'AU_IB_NM', 'AU_IH', 'AU_X', 'AU_M', 'AU_G', 'AU_IG', 'AU_IV_L', 'AU_REST_DEM', 'AU_C_RDEV'};
sg = ones(1, numel(Cn)); sg(strcmp(Cn, 'AU_M')) = -1;
for k = 1:size(SW, 1)
    M_.params = P0; kv = [VAR, SW{k, 2}];
    for i = 1:2:numel(kv), ip = find(strcmp(pn, kv{i}), 1); assert(~isempty(ip), 'sp_dy2: %s', kv{i}); M_.params(ip) = kv{i+1}; end
    rho_tp = Pv('au_rho_tp'); pth = 0.25*0.91.^(t-1); ol = pth - rho_tp*[0; pth(1:end-1)];
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B);
    X = innov0B.data; j = find(strcmp(exonB, 'res_AU_TP'), 1); assert(~isempty(j), 'res_AU_TP not exogenous'); X(1:T, j) = X(1:T, j) + ol;
    s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    g0 = @(v) s0{v}(rs).data; g1 = @(v) s1{v}(rs).data;
    Y0 = g0('AU_YER'); dy = 100*(g1('AU_YER') - Y0)./Y0; dlg = 100*(log(g1('AU_YER')) - log(Y0));
    ib = 100*(log(g1('AU_IB_M') + g1('AU_IB_NM')) - log(g0('AU_IB_M') + g0('AU_IB_NM')));
    [~, qy] = min(dlg(1:40)); [~, qb] = min(ib(1:40));
    p('\n=== %s ===\n', SW{k, 1});
    p('GDP trough %+.4f %% @Q%d | Q6 %+.4f | business investment trough %+.4f %% @Q%d | consumption min %+.4f | dwellings min %+.4f\n', dlg(qy), qy, dlg(6), ib(qb), qb, ...
      min(100*(log(g1('AU_HH_COR')) - log(g0('AU_HH_COR')))), min(100*(log(g1('AU_IH')) - log(g0('AU_IH')))));
    if k <= 2 || k == size(SW, 1)
        tot = zeros(T, 1); p('contributions (pp of GDP) at Q6 / at the trough Q%d:', qy);
        for i = 1:numel(Cn), cc = sg(i)*100*(g1(Cn{i}) - g0(Cn{i}))./Y0; tot = tot + cc; if max(abs(cc(1:40))) > 1e-4, p(' %s %+.4f / %+.4f |', Cn{i}, cc(6), cc(qy)); end, end
        rr = 100*(s1{'res_AU_YER'}(rs).data - s0{'res_AU_YER'}(rs).data)./Y0; tot = tot + rr;
        p('\nC1: max |sum - dGDP| / max |dGDP| = %.2e\n', max(abs(tot(1:40) - dy(1:40)))/max(abs(dy(1:40))));
    end
    if k <= 2
        q = [1 2 4 6 8 12 16 20 24];
        i10 = 4*(g1('AU_I10Y_GAP') - g0('AU_I10Y_GAP')); rkb = 100*(g1('AU_RKB_GAP') - g0('AU_RKB_GAP'));
        p('paths (Q%s)\n', strjoin(arrayfun(@num2str, q, 'UniformOutput', false), ' Q'));
        p('  10y gap pp ann     '); p(' %+7.3f', i10(q)); p('\n  AU_RKB_GAP x100     '); p(' %+7.3f', rkb(q));
        p('\n  business inv %%      '); p(' %+7.3f', ib(q)); p('\n  GDP %%               '); p(' %+7.3f', dlg(q)); p('\n');
        p('params: au_rkb_i10y %.4f, au_rkb_ar_L1 %.4f (long-run %.3f), au_omega_dep %.2f, au_rho_idep %.2f, au_rho_i_asset %.3f, au_rho_tp %.4f\n', ...
          Pv('au_rkb_i10y'), Pv('au_rkb_ar_L1'), Pv('au_rkb_i10y')/(1 - Pv('au_rkb_ar_L1')), Pv('au_omega_dep'), Pv('au_rho_idep'), Pv('au_rho_i_asset'), rho_tp);
        g0q = dlg(qy); if k == 1, c0 = abs(dlg(qy) + 0.029) < 2e-3 && abs(ib(qb) + 0.263) < 2e-3; p('C0 (CSV R0: GDP -0.029 @Q25, IB -0.263 @Q21): %s\n', string(c0)); end
    end
    if k == size(SW, 1), p('C2: all-off |GDP| max %.4f vs control trough %.4f (%.1f %%)\n', max(abs(dlg(1:40))), abs(g0q), 100*max(abs(dlg(1:40)))/abs(g0q)); end
end
M_.params = P0; p('\nSP_DY2 TP: DONE\n');
end
