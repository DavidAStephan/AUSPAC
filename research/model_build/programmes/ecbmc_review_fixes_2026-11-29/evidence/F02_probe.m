% F02_probe -- review 2026-11-29 F02: R0, a one-quarter +1 (%/q) residual on the US inflation gap (res_AU_PI_US_GAP), on the joint in THIS tree
% (CWD = auspac/model of the Tier D workspace). Prints deviations from the no-shock path: the US inflation gap, the US policy-rate gap, the US
% real-rate gap (rate less the inflation gap), the expected real spread AU_PV_FRB and the exchange-rate gap AU_S_GAP (percent; below zero =
% the Australian dollar appreciates). Diagnostic, not scoreable. Token 'F02 PROBE: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'F02_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
ix = find(strcmp(exon, 'res_AU_PI_US_GAP')); assert(numel(ix) == 1);
X1 = innov0.data; X1(1, ix) = X1(1, ix) + 1;
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
d = @(n) s1.(n)(rs).data - s0.(n)(rs).data;
pv = @(n) M_.params(strcmp(M_.param_names, n));
pg = d('AU_PI_US_GAP'); iu = d('AU_I_US') - d('AU_IBAR_US'); fr = d('AU_PV_FRB'); sg = d('AU_S_GAP'); pa = d('AU_PI_AU'); yg = d('AU_Y_GAP'); ig = d('AU_I_GAP');
fprintf('F02 PROBE | joint %s | T=%d | au_alpha_i_us %.4f | +1 %%/q on res_AU_PI_US_GAP at Q1\n', getenv('F02_TAG'), T, pv('au_alpha_i_us'));
fprintf('%5s %12s %12s %14s %12s %12s %12s %12s %12s\n', 'Q', 'dPI_US_GAP', 'dI_US gap', 'dI_US-dPI_US', 'dPV_FRB', 'dS_GAP (%)', 'dPI_AU', 'dY_GAP', 'dI_GAP');
for q = [1 2 3 4 6 8 12 20 40 80]
    fprintf('%5d %+12.6f %+12.6f %+14.6f %+12.6f %+12.6f %+12.6f %+12.6f %+12.6f\n', q, pg(q), iu(q), iu(q)-pg(q), fr(q), sg(q), pa(q), yg(q), ig(q));
end
[~, k] = max(abs(sg));
fprintf('F02 PROBE ROW | %s | alpha %.2f | US real-rate gap Q2 %+.6f | AU_PV_FRB Q1 %+.6f | AU_S_GAP Q1 %+.6f, peak %+.6f at Q%d, sum Q1-Q8 %+.6f (below zero = A$ appreciates)\n', getenv('F02_TAG'), pv('au_alpha_i_us'), iu(2)-pg(2), fr(1), sg(1), sg(k), k, sum(sg(1:8)));
fprintf('F02 PROBE: DONE\n');
