% F01_probe -- review 2026-11-29 F01: R0, +10 % permanent commodity rise (eps_tot_perm: res_AU_PCOM_BAR and res_AU_PCOM_STEP, one-quarter
% residual of log(1.10)), on the joint in THIS tree (CWD = auspac/model of the Tier D workspace). Prints the deviation from the no-shock path
% of mining investment, its target, the expectation term and the A$ commodity price. Diagnostic, not scoreable. Token 'F01 PROBE: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'F01_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = str2double(getenv('F01_T')); if ~isfinite(T), T = 400; end
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
ix = find(ismember(exon, {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'})); assert(numel(ix) == 2);
X1 = innov0.data; X1(1, ix) = X1(1, ix) + log(1.10);
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
d = @(n) s1.(n)(rs).data - s0.(n)(rs).data; dl = @(n) log(s1.(n)(rs).data) - log(s0.(n)(rs).data);
pv = @(n) M_.params(strcmp(M_.param_names, n));
th = pv('au_ibm_cf_load')*(1 - pv('au_s_rent_m'));
ib = dl('AU_IB_M'); o = d('AU_IB_M_O'); pe = d('pac_expectation_pac_mining'); pa = d('AU_PCOM_AUD_L'); pl = d('AU_PCOM_L'); km = d('AU_KM_L'); pc = d('AU_PCIB_L');
fprintf('F01 PROBE | joint %s | T=%d | theta_ibm %.4f | au_pcib_theta %.6f | au_theta_rer_com %.4f\n', getenv('F01_TAG'), T, th, pv('au_pcib_theta'), pv('au_theta_rer_com'));
fprintf('%5s %12s %12s %12s %14s %12s %12s %10s %12s\n', 'Q', 'dlnIB_M', 'dIB_M_O', 'IB_M-O', 'd pac_expect', 'dPCOM_AUD', 'dPCOM_L', 'dPCIB_L', 'IB_M/(th*dP)');
for q = [1 4 8 20 40 80 120 160 200 300 400]
    if q > T, continue, end
    fprintf('%5d %+12.6f %+12.6f %+12.6f %+14.3e %+12.6f %+12.6f %+10.6f %+12.4f\n', q, ib(q), o(q), ib(q)-o(q), pe(q), pa(q), pl(q), pc(q), ib(q)/(th*pl(q)));
end
fprintf('F01 PROBE ROW | %s | Q%d | IB_M share of the cash-flow shift %+.4f | target share %+.4f | expectation term %+.3e | dlnKM %+.6f\n', getenv('F01_TAG'), T, ib(T)/(th*pl(T)), o(T)/(th*pl(T)), pe(T), km(T));
ug = d('AU_U_GAP'); pi = d('AU_PI_AU');
fprintf('F01 PROBE UGAP | %s | au_pcib_theta %.6f | AU_U_GAP (pp) Q200 %+.6f  Q%d %+.6f  mean of the last 40 quarters %+.6f | AU_PI_AU (%%/q) Q200 %+.6f  mean of the last 40 quarters %+.6f\n', getenv('F01_TAG'), pv('au_pcib_theta'), ug(min(200,T)), T, ug(T), mean(ug(T-39:T)), pi(min(200,T)), mean(pi(T-39:T)));
fprintf('F01 PROBE: DONE\n');
