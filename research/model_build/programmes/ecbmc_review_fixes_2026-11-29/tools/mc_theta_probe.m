% mc_theta_probe.m -- ROW MC1 (register 1.-1222): row AB's calibration rule for au_pcib_theta on the netted mining slot. R0, a permanent +10 % commodity
% rise (res_AU_PCOM_BAR and res_AU_PCOM_STEP, one quarter of log(1.10)), T = 400; the rule: the unemployment gap's deviation from the no-shock path is
% zero on average over Q361-Q400. Runs on the joint in THIS tree (CWD = auspac/model of the Tier D workspace, the batch-A patched joint), for each value
% in MC_THETAS (comma separated). A READ: writes nothing. Token 'MC THETA PROBE: DONE'. STALE launch calibration (Tier D): confirm after the landing pilot.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'mc_theta_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 400; th = str2double(strsplit(getenv('MC_THETAS'), ',')); assert(all(isfinite(th)) && ~isempty(th));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
ip = find(strcmp(M_.param_names, 'au_pcib_theta')); assert(numel(ip) == 1);
fprintf('MC THETA PROBE | alpha_i_us %.2f | g_km %.6f | slot netted: %d\n', M_.params(strcmp(M_.param_names, 'au_alpha_i_us')), M_.params(strcmp(M_.param_names, 'au_g_km')), contains(fileread('consumption_joint.mod'), 'au_pcib_theta*AU_PCIB_L(-1)'));
for k = 1:numel(th)
    M_.params(ip) = th(k);
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T);
    s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
    ix = find(ismember(exon, {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'})); assert(numel(ix) == 2);
    X1 = innov0.data; X1(1, ix) = X1(1, ix) + log(1.10);
    s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
    d = @(n) s1.(n)(rs).data - s0.(n)(rs).data; ug = d('AU_U_GAP'); pi = d('AU_PI_AU'); ib = log(s1.AU_IB_M(rs).data) - log(s0.AU_IB_M(rs).data); o = d('AU_IB_M_O');
    fprintf('MC THETA ROW | au_pcib_theta %.6f | AU_U_GAP (pp) Q200 %+.6f  Q400 %+.6f  mean Q361-Q400 %+.6f | AU_PI_AU (%%/q) mean Q361-Q400 %+.6f | mining investment Q400 %+.6f, its target %+.6f\n', ...
            th(k), ug(200), ug(400), mean(ug(361:400)), mean(pi(361:400)), ib(400), o(400));
end
fprintf('MC THETA PROBE: DONE\n');
