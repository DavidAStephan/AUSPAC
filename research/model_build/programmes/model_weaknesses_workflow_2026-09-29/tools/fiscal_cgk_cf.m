% fiscal_cgk_cf -- scratch R0: does the user-cost capital-gains leg drive business investment's fiscal sign?
% G +1% of GDP decaying 0.9 (the probe's fisc_1pct_rho09_ruleoff), rate and S_GAP fixed, and the same with rule on (endo).
assert(isfile(fullfile(pwd,'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
fid = fopen(fullfile(getenv('SCR'), 'fiscal_cgk_cf_report.txt'),'w'); P = @(varargin) fprintf(fid, varargin{:});
global M_ options_
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
[init, innov0, exon, last, ~] = auspac_baseline(T);
rs = (last+1):(last+T);
s00 = simul_backward_model(init, T, innov0); L = last+1;
dG = 0.01 / (s00.AU_G(L).data / s00.AU_YER(L).data);
ecm = pv('au_ecm_pac_g'); L1 = pv('au_g_pac_L1');
p = dG*0.9.^((1:T)'-1); e = p - [0; p(1:end-1)]; olg = e + ecm*[0; p(1:end-1)] - L1*[0; e(1:end-1)];
iG = find(strcmp(exon,'res_AU_G'));
RF = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
H = [1 2 3 4 6 8 10 12 16 20];
CASES = {'rate+FX fixed', RF; 'rate+FX fixed, cgk=0', [RF {'au_rkb_cgk',0}]; 'endo', {}; 'endo, cgk=0', {'au_rkb_cgk',0}};
for c = 1:size(CASES,1)
    M_.params = P0; kv = CASES{c,2};
    for i = 1:2:numel(kv), M_.params(strcmp(M_.param_names, kv{i})) = kv{i+1}; end
    s0 = simul_backward_model(init, T, innov0);
    X = innov0.data; X(1:T,iG) = X(1:T,iG) + olg;
    s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
    d = @(v) s1{v}(rs).data - s0{v}(rs).data; dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
    P('\n=== %s\n%-18s', CASES{c,1}, 'h'); P('%7d', H); P('\n');
    rows = {'GDP %', dl('AU_YER'); 'G %', dl('AU_G'); 'IB_NM %', dl('AU_IB_NM'); 'PQ_NM level %', dl('AU_PQ_NM'); ...
            'P_IB level %', d('AU_P_IB_L'); 'RP_K', d('AU_RP_K'); 'CG_K', d('AU_CG_K'); 'RKB_GAP', d('AU_RKB_GAP'); 'Q_GAP', d('AU_Q_GAP')};
    for r = 1:size(rows,1), x = rows{r,2}; P('%-18s', rows{r,1}); P('%+7.3f', x(H)); P('\n'); end
    x = dl('AU_IB_NM'); [mx, ix] = max(x(1:40)); [mn, in] = min(x(1:40));
    P('IB_NM max %+.3f @Q%d, min %+.3f @Q%d\n', mx, ix, mn, in);
end
P('\nFISCAL_CGK_CF: DONE\n'); fclose(fid);
