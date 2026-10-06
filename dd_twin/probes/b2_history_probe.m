% b2_history_probe — ROW B2 (register §1.-392): how much do the scored responses depend on the belief states'
% STARTING VALUE? Production's certified IRFs start every b_* at 0 (make_shock_csvs.m:94-96) and the twin's belief
% histories are zero; the twin's IRFs are DIFFERENCES of two nonlinear simulations, so a starting value enters only
% through the baseline's nonlinearity. This measures that dependence directly, on the B2-applied model.
% CWD CONTRACT: CWD = dd_twin/model, called BY NAME (run_b2_history_probe.m), after the pilot.
% OUTPUT: $C3DRY_OUT/b2_history_probe_report.txt inside the dry run, else probes/b2_history_probe_report_LIVE.txt.
%
% DESIGN: the SAME arm, the SAME scale, run twice -- (Z) from the baseline init, where every AU_BS_* history is 0,
% and (S) from an init whose AU_BS_*(last) is shifted by ONE historical s.d. of its LIVE counterpart (a deliberately
% large, sign-uniform displacement; AU_BS_G_GAP left at 0, the freeze). For each arm the IRF (shocked minus its OWN
% no-shock run) is compared between Z and S on consumption (100*dlog AU_HH_COR), CPI inflation (AU_PI_AU, %/q) and
% the exchange rate (AU_S_GAP): max|IRF_S - IRF_Z| over Q1-40, absolute and relative to max|IRF_Z|.
% CONTROL C1: the S-init no-shock run really starts displaced (dAU_BS_I_GAP at Q1 between the two BASELINES is
% nonzero -- else the shift never reached the model and a small dependence would be vacuous). Arms are unit-free
% (scale 1e-2 on shock_defs' own instrument, NOT the battery's normalisation), so read the RELATIVE column.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'b2_history_probe: CWD must be dd_twin/model');
root = fileparts(pwd);
od = getenv('C3DRY_OUT');
if isempty(od), report = fullfile(root, 'probes', 'b2_history_probe_report_LIVE.txt');
else, report = fullfile(od, 'b2_history_probe_report.txt'); end
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('ROW B2 -- belief-state starting-value sensitivity (research/model_build/dd_twin_port/lean/ROW_B2.md) -- %s\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
T = 60; Q = 40;
[init, innov0, exon, last] = twin_baseline(T);
rs = (last+1):(last+T);
live = {'AU_YHAT_NM','AU_S_GAP','AU_S_GAP_LAG','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP','AU_I_GAP', ...
        'AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_YHAT_US'};
X = init.data; nm = init.name;
P('shift applied to AU_BS_*(%s), one s.d. of the live counterpart over the init window:\n', char(last));
for j = 1:numel(live)
    v = init.(live{j}).data; sdv = std(v(isfinite(v)));
    b = ['AU_BS_' live{j}(4:end)]; k = find(strcmp(nm, b), 1);
    assert(~isempty(k), 'b2_history_probe: %s not in init', b);
    X(end, k) = X(end, k) + sdv;
    P('   %-20s +%.6f\n', b, sdv);
end
init2 = dseries(X, init.dates(1), nm);
z0 = simul_backward_model(init,  T, innov0);
s0 = simul_backward_model(init2, T, innov0);
c1 = abs(s0.AU_BS_I_GAP(rs).data(1) - z0.AU_BS_I_GAP(rs).data(1));
P('C1 the displaced baseline starts displaced: |dAU_BS_I_GAP(Q1)| between the two baselines = %.3e : %s\n', c1, string(c1 > 1e-6));
okall = c1 > 1e-6;
SE = shock_defs('equivalence');
want = {'eps_i', 'eps_c', 'eps_g', 'eps_s', 'eps_ustar'};
legs = {'AU_HH_COR', 'AU_PI_AU', 'AU_S_GAP'};
worst = 0;
for w = 1:numel(want)
    sh = SE(find(strcmp({SE.cert}, want{w}) & [SE.primary], 1));
    sc = 1e-2;
    z1 = shock_run_arm(sh, sc, innov0, exon, init,  T, last);
    s1 = shock_run_arm(sh, sc, innov0, exon, init2, T, last);
    for l = 1:numel(legs)
        if strcmp(legs{l}, 'AU_HH_COR')
            iz = 100*(log(z1.AU_HH_COR(rs).data) - log(z0.AU_HH_COR(rs).data));
            is = 100*(log(s1.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data));
        else
            iz = z1.(legs{l})(rs).data - z0.(legs{l})(rs).data;
            is = s1.(legs{l})(rs).data - s0.(legs{l})(rs).data;
        end
        d = max(abs(is(1:Q) - iz(1:Q))); m = max(abs(iz(1:Q)));
        worst = max(worst, d / max(m, eps));
        P('  %-10s %-10s max|IRF_S - IRF_Z| = %.3e  vs max|IRF_Z| = %.3e  (rel %.2e)\n', sh.cert, legs{l}, d, m, d / max(m, eps));
    end
end
P('worst relative dependence on the belief states'' starting value: %.2e (a one-s.d. displacement of all eleven)\n', worst);
P('B2 HISTORY PROBE: %s\n', ternary(okall, 'RAN (C1 PASS) -- read the numbers', 'C1 FAIL -- the displacement never reached the model'));
fclose(fid); type(report);
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
