% e1_host_read -- DESIGN READ (register 1.-1232/-1233, issue E): the business-investment host's terms and a few levels at Q400 of the R0 no-shock path.
% CWD = auspac/model of the tree it is run in (the dev workspace for a patched joint). Prints only. E1REF = 1 subtracts the patch's references.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, ~, last] = auspac_baseline(T); s0 = auspac_simul_bw(init, T, innov0);
P = @(n) M_.params(strcmp(M_.param_names, n)); x = @(v) s0{v}((last-4):(last+T)).data; q = 5 + T; L = @(v, k) v(q-k);
r1 = 0; r2 = 0; if any(strcmp(M_.param_names, 'au_e_rkbref')), r1 = P('au_e_rkbref'); r2 = P('au_e_ibhref'); end
ib = log(x('AU_IB_NM')); o = x('AU_IB_NM_O'); tg = x('AU_IB_NM_TARGET'); hw = P('au_binv_hat_w');
fprintf('E1 READ | references %.6f %.6f | stamp %s\n', r1, r2, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
for qq = [1 20 60 200 400]
    k = 5 + qq;
    fprintf('E1 Q%-3d ib-TARGET %+8.4f %% | 100*hat_w*pe_ibhat %+8.5f | HAT %+8.4f %% | RKB_GAP %+8.5f | log IB_NM %.6f | log KB_NM %.6f | log YER %.6f | log IB_M %.6f | U_GAP %+7.4f | Y_GAP %+8.5f\n', qq, ...
        100*(ib(k)-tg(k)), 100*hw*s0{'pe_ibhat'}(last+qq).data, 100*s0{'AU_IB_NM_HAT'}(last+qq).data, s0{'AU_RKB_GAP'}(last+qq).data, ib(k), log(s0{'AU_KB_NM'}(last+qq).data), log(s0{'AU_YER'}(last+qq).data), ...
        log(s0{'AU_IB_M'}(last+qq).data), s0{'AU_U_GAP'}(last+qq).data, s0{'AU_Y_GAP'}(last+qq).data);
end
fprintf('E1 Q400 dlog IB_NM %+.5f | ec*(TARGET-ib)(-1) %+.5f | HAT level leg %+.5f | RKB level leg %+.5f (x100)\n', 100*(ib(q)-ib(q-1)), 100*P('au_ecm_pac_binv')*(L(tg,1)-L(ib,1)), ...
    100*hw*P('h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1')*(L(x('AU_IB_NM_HAT'),1)-r2), 100*hw*P('h_pac_binv_component2_var_AU_RKB_GAP_lag_1')*(L(x('AU_RKB_GAP'),1)-r1));
fprintf('E1 READ: DONE\n');
