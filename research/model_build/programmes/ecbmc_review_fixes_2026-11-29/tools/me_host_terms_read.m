% me_host_terms_read -- READ (register 1.-1232; review finding 2): which balanced-path terms of the business-investment and dwelling hosts ROW MC14's
% constants do not count. R0 no-shock path, Q400, each term x100 (percent a quarter). CWD = auspac/model. Writes evidence/ME_host_terms_read.txt.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, ~, last] = auspac_baseline(T); s0 = auspac_simul_bw(init, T, innov0);
P = @(n) M_.params(strcmp(M_.param_names, n)); x = @(v) s0{v}((last-4):(last+T)).data; q = 5 + T; L = @(v, k) v(q-k);
fid = fopen(fullfile(root, '..', 'research', 'model_build', 'programmes', 'ecbmc_review_fixes_2026-11-29', 'evidence', 'ME_host_terms_read.txt'), 'w');
pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
pr('ME host terms read | R0 no-shock path, quarter 400, 100 x each term of the host equation | stamp %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
ib = log(x('AU_IB_NM')); o = x('AU_IB_NM_O'); tg = x('AU_IB_NM_TARGET');
V = {'dlog AU_IB_NM', ib(q)-ib(q-1); 'ec*(TARGET(-1)-ib(-1))', P('au_ecm_pac_binv')*(L(tg,1)-L(ib,1)); 'L1*dlog(-1)', P('au_ib_nm_pac_L1')*(ib(q-1)-ib(q-2)); 'L2*AU_DLN_IB1(-1)', P('au_ib_nm_pac_L2')*L(x('AU_DLN_IB1'),1); ...
     'pe_ibnm_o', L(x('pe_ibnm_o'),0); '  of which constant', P('h_pac_binv_component1_constant'); '  of which own growth', P('h_pac_binv_component1_var_AUX_DIFF_10_lag_1')*(o(q-1)-o(q-2)); ...
     'GN*dO(-1)', P('pac_binv_component1_pac_growth_neutrality_correction')*(o(q-1)-o(q-2)); 'hat_w*pe_ibhat', P('au_binv_hat_w')*L(x('pe_ibhat'),0); '  of which constant', P('au_binv_hat_w')*P('h_pac_binv_component2_constant'); ...
     '  of which own growth', P('au_binv_hat_w')*P('h_pac_binv_component2_var_AUX_DIFF_10_lag_1')*(o(q-1)-o(q-2)); '  of which HAT level', P('au_binv_hat_w')*P('h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1')*L(x('AU_IB_NM_HAT'),1); ...
     '  of which RKB level', P('au_binv_hat_w')*P('h_pac_binv_component2_var_AU_RKB_GAP_lag_1')*L(x('AU_RKB_GAP'),1); 'df*AU_DF_G', P('au_binv_df')*L(x('AU_DF_G'),0); 'kacc*Q_GAP(-1)', P('au_binv_kacc')*L(x('AU_Q_GAP'),1); ...
     'TARGET - O (hat and q-gap legs)', L(tg,1)-L(o,1); 'AU_IB_NM_HAT', L(x('AU_IB_NM_HAT'),1); 'AU_RKB_GAP', L(x('AU_RKB_GAP'),1); 'AU_Q_GAP - X_AU_QREF', L(x('AU_Q_GAP'),1) - L(x('X_AU_QREF'),1)};
pr('---- AU_IB_NM\n'); for k = 1:size(V,1), pr('  %-34s %+10.5f\n', V{k,1}, 100*V{k,2}); end
ih = log(x('AU_IH')); oh = x('AU_IH_O'); th = x('AU_IH_TARGET'); yer = log(x('AU_YER'));
W = {'dlog AU_IH', ih(q)-ih(q-1); 'ec*(TARGET(-1)-ih(-1))', P('au_ecm_pac_ih')*(L(th,1)-L(ih,1)); 'L1*dlog(-1)', P('au_ih_pac_L1')*(ih(q-1)-ih(q-2)); 'pe_ih_o', L(x('pe_ih_o'),0); ...
     'GN*dO(-1)', P('pac_ih_component1_pac_growth_neutrality_correction')*(oh(q-1)-oh(q-2)); 'hat_w*pe_ih_hat', P('au_ih_hat_w')*L(x('pe_ih_hat'),0); 'dy*dlog YER', P('au_ih_dy')*(yer(q)-yer(q-1)); 'ceg*AU_DLN_PH(-1)', P('au_ih_ceg')*L(x('AU_DLN_PH'),1); ...
     'ygap_sr*dY_GAP', P('au_ih_ygap_sr')*(L(x('AU_Y_GAP'),0)-L(x('AU_Y_GAP'),1)); 'pop*(dPOP - g_pop)', P('au_ih_pop')*(L(x('AU_POP_L'),0)-L(x('AU_POP_L'),1)-P('au_g_pop')/100)};
pr('---- AU_IH\n'); for k = 1:size(W,1), pr('  %-34s %+10.5f\n', W{k,1}, 100*W{k,2}); end
pr('ME READ: DONE\n'); fclose(fid);
