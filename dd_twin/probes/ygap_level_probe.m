% ygap_level_probe — step 1 of the §1.-103 ruling (rule DECISION_RULE_D.md, pre-registered):
% WHICH DEMAND BLOCK CARRIES THE +6 % OUTPUT-GAP LEVEL the no-shock projection parks at?
% The §1.-84 identity-anchored decomposition applied to the LEVEL over Q1..200 instead of the
% drift over a late window. Report-only; backward model; CWD = dd_twin/model, called BY NAME.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ygap_level_probe: CWD must be dd_twin/model');
root = fileparts(pwd);
report = fullfile(root, 'probes', 'ygap_level_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin Y_GAP LEVEL DECOMPOSITION (§1.-103 step 1; rule DECISION_RULE_D.md, pre-registered)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
COMP = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_REST_DEM'};
SIGN = [1 1 1 1 1 -1 1 1];
T = 200; ADDWALL = 5e-3;
cfgs = {struct('trend', true), struct('trend', false)}; cname = {'trend-ON (shipped default)', 'trend-OFF'};
verdict = '';
for c = 1:2
    [init, iv, ~, last] = twin_baseline(T, cfgs{c});
    sim = simul_backward_model(init, T, iv(last+1:last+T));
    prc = (last):(last+T);                      % include the launch quarter
    getv = @(nm) local_getv(nm, sim, iv, prc);
    Y = getv('AU_YER'); YS = getv('AU_YSTAR_L'); YG = getv('AU_Y_GAP');
    dY = diff(log(Y)); dYS = diff(YS);
    tt = 2:numel(Y);
    frep('=== %s ===\n', cname{c});
    frep('  launch Y_GAP %+.4f -> Q%d Y_GAP %+.4f (change %+.4f); cumulative log growth Q1..%d: actual %+.4f, potential %+.4f, excess %+.4f\n', ...
         YG(1), T, YG(end), YG(end)-YG(1), T, sum(dY), sum(dYS), sum(dY)-sum(dYS));
    frep('  (potential mean growth %.4f %%/q; actual %.4f %%/q; Q1-20 actual %.4f %%/q)\n', ...
         100*mean(dYS), 100*mean(dY), 100*mean(dY(1:20)));
    recon = zeros(numel(dY), 1); contrib = zeros(numel(COMP), 1); own = zeros(numel(COMP), 1); sh0 = zeros(numel(COMP),1);
    for i = 1:numel(COMP)
        Xi = getv(COMP{i}); dXi = diff(log(Xi)); si = SIGN(i) * Xi(tt) ./ Y(tt);
        recon = recon + si .* dXi;
        contrib(i) = sum(si .* (dXi - dYS));
        own(i) = (log(Xi(end)) - log(Xi(1))) - (YS(end) - YS(1));
        sh0(i) = SIGN(i) * Xi(1) / Y(1);
    end
    addgap = abs(sum(recon) - sum(dY));
    frep('  adding-up control: |reconstructed - actual cumulative log GDP| = %.3e (wall %.0e) : %s\n', addgap, ADDWALL, string(addgap < ADDWALL));
    frep('  %-14s %8s %14s %14s %9s\n', 'component', 'share0', 'contrib (lp)', 'own lvl vs Y*', 'carrier?');
    gapchg = sum(dY) - sum(dYS);
    for i = 1:numel(COMP)
        frep('  %-14s %8.4f %+14.4f %+14.4f %9s\n', COMP{i}, sh0(i), 100*contrib(i), 100*own(i), string(contrib(i) >= gapchg/3));
    end
    frep('  sum of contributions %+.4f lp vs actual-minus-potential %+.4f lp\n', 100*sum(contrib), 100*gapchg);
    if c == 1
        carriers = COMP(contrib >= gapchg/3);
        if isempty(carriers), verdict = 'BROAD-BASED (no block >= 1/3)'; else, verdict = strjoin(carriers, '+'); end
        frep('  P-D1 demand UP (excess > 0 and potential growth in (0.4,0.7) %%/q): %s\n', string(gapchg > 0 && 100*mean(dYS) > 0.4 && 100*mean(dYS) < 0.7));
        frep('  P-D2 no single block >= 1/3: %s\n', string(isempty(carriers)));
        ir = find(strcmp(COMP, 'AU_REST_DEM'));
        frep('  P-D3 AU_REST_DEM contribution < 0.5 lp: %s (%+.4f)\n', string(abs(100*contrib(ir)) < 0.5), 100*contrib(ir));
        if addgap >= ADDWALL, verdict = 'VOID (adding-up)'; end
    end
    frep('\n');
end
frep('YGAP LEVEL PROBE: MEASURED — carrier %s\n', verdict);
fclose(fid); type(report);

function v = local_getv(nm, sim, iv, prc)
if any(strcmp(sim.name, nm))
    v = sim{nm}(prc).data;
else
    v = iv{nm}(prc).data;
end
end
