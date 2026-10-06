% nairu_reanchor_probe — D1 pay session step 1 (register §1.-92; rule pre-registered
% in research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/DECISION_RULE.md). Does a NAIRU that
% ABSORBS the commodity boom's labour-market shift rescue the §1.-90-killed state-port
% configuration's shocked path? Runs against the RE-APPLIED port (the joint model must
% carry AU_YH_RATIO). CWD = dd_twin/model; judge by the report token only.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nairu_reanchor_probe: CWD must be dd_twin/model');
root = fileparts(pwd);
report = fullfile(root, 'probes', 'nairu_reanchor_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin NAIRU RE-ANCHOR PROBE — D1 step 1 (§1.-92)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
assert(any(strcmp(M_.endo_names, 'AU_YH_RATIO')), ...
    'nairu_reanchor_probe: the joint model does not carry AU_YH_RATIO — the port is not applied');

ec_m  = pval('au_ecm_pac_mining');
T     = ceil(20 + log(1e-5)/log(1 - ec_m));           % T_ec, as tot_parking derives it
shock = log(1 + 10/100);                              % tot_parking's +10% convention
[init, innov0, exon, last] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
ishk = find(strcmp(exon, 'res_AU_PCOM'));  iub = find(strcmp(exon, 'AU_UBAR'));
assert(~isempty(ishk) && ~isempty(iub), 'nairu_reanchor_probe: res_AU_PCOM / AU_UBAR not exogenous');
ugap0 = sim0.AU_U_GAP(rs).data;  ubar0 = innov0.data(:, iub);
P = struct('init', init, 'innov0', innov0, 'exon', {exon}, 'last', last, 'T', T, ...
           'ishk', ishk, 'iub', iub, 'shock', shock);
frep('horizon T = T_ec = %d; shock +10%% permanent commodity log level @Q1 (tot_parking convention)\n', T);

% LEG 1 — reproduce the kill (no override)
[~, T1] = nrp_solve(P, ubar0);
frep('\nLEG 1 (no override): shocked path solvable horizon on the ladder = Q%d of %d\n', T1, T);
premise = T1 < T;
if ~premise
    frep('  the ported shocked path SOLVES the full horizon — premise absent.\n');
    frep('\nNAIRU RE-ANCHOR PROBE: PREMISE ABSENT\n'); fclose(fid); type(report); return
end
frep('  (§1.-90 measured the death @Q312; the ladder reports the largest rung that solves)\n');

% LEG 2 — the re-anchored NAIRU, damped fixed-point on the slack gap
lam = 0.7; ub = ubar0; maxpass = 12;
frep('\nLEG 2 (UBAR re-anchored, lambda = %.1f):\n', lam);
frep('  pass | solved to | max|dU_GAP| (pp) | terminal UBAR override (pp) | terminal Y_GAP\n');
hist = nan(maxpass, 3); conv = false; k = 0;
for k = 1:maxpass
    [sk, Tk] = nrp_solve(P, ub);
    if Tk == 0, frep('  pass %2d: no rung solves — iteration defective\n', k); break, end
    rk   = (last+1):(last+Tk);
    dug  = sk.AU_U_GAP(rk).data - ugap0(1:Tk);
    dpad = [dug; repmat(dug(end), T-Tk, 1)];
    hist(k,:) = [Tk, max(abs(dug)), ub(end) - ubar0(end)];
    frep('  %4d | Q%-8d | %.4f | %+.4f | %+.5f\n', k, Tk, max(abs(dug)), ub(end)-ubar0(end), sk.AU_Y_GAP(rk(end)).data);
    if Tk == T && max(abs(dug)) < 0.01, conv = true; break, end
    ub = ub + lam * dpad;
end
ctrl_ok = k >= 3 && all(isfinite(hist(1:3,2))) && hist(3,2) < hist(1,2);
frep('\nCONTROL — max|dU_GAP| FALLS over the first three passes (the override machinery\n');
frep('  demonstrably closes the slack it targets) : %s\n', string(ctrl_ok));
solved_full = any(hist(:,1) == T);
frep('\nsolvable-horizon trajectory: %s\n', mat2str(hist(isfinite(hist(:,1)),1)'));
if conv && premise && ctrl_ok
    frep('\nNAIRU RE-ANCHOR PROBE: SUBSTRATE STATED\n');
elseif premise && ctrl_ok && ~solved_full
    frep('\nNAIRU RE-ANCHOR PROBE: SUBSTRATE REFUTED\n');
elseif ~ctrl_ok
    frep('\nNAIRU RE-ANCHOR PROBE: RUN DOES NOT STAND (control)\n');
else
    frep('\nNAIRU RE-ANCHOR PROBE: INCONCLUSIVE\n');
end
fclose(fid); type(report);

function [s, Th] = nrp_solve(P, ub)
% solve the shocked path under a UBAR override, stepping the horizon down on death
X1 = P.innov0.data; X1(1, P.ishk) = X1(1, P.ishk) + P.shock; X1(:, P.iub) = ub;
s = []; Th = 0;
for cand = unique(min([P.T 330 312 300 280 240 200 160 120], P.T), 'stable')
    try
        s = simul_backward_model(P.init, cand, dseries(X1(1:cand, :), P.last+1, P.exon));
        Th = cand; break
    catch
    end
end
end
