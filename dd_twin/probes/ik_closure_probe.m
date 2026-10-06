% ik_closure_probe — step (ii) step 2: THE I/K CLOSURE, MEASURED NOT WRITTEN
% (register §1.-84; decision rule pre-registered at
% research/model_build/dd_twin_port/dd_twin_step_ii_2026-08-21/DECISION_RULE_step2.md, written before this
% file and not edited after).
%
% §1.-77 named the I/K stock-flow closure as a debt; §1.-81 ruled it could not be the
% FIRST step because production's form (`au_pac.mod:2364`) needs the common trend `g`
% the twin did not have. Step 1 supplied it. THE HYPOTHESIS, stated so it can fail:
% the twin's EXACT PIM identities self-close once the investment flows grow at a
% settled g — K -> I/(g_lvl+delta) asymptotically, so I/K -> g_lvl+delta with NO new
% equation — and porting production's log-linearised `:2364` would REPLACE an exact
% identity with its own approximation (§1.-77's half-port lesson pointed the other
% way). If the bands below hold, the closure debt is PAID BY MEASUREMENT.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with parity/ on the path.
% Judge by ik_closure_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ik_closure_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'ik_closure_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin I/K CLOSURE PROBE — step (ii) step 2 (§1.-84, diagnostic only)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_step_ii_2026-08-21/DECISION_RULE_step2.md\n');
frep('hypothesis: the EXACT PIM self-closes at I/K = g_lvl + delta once step 1 supplies g;\n');
frep('production''s au_pac.mod:2364 log-linearised form is then NOT ported.\n\n');

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');

dk = pval('au_delta_k'); dh = pval('au_delta_h');
NAMES = {'AU_IB_M','AU_IB_NM','AU_IH','AU_KB','AU_KH'};
CFG   = {struct('trend', true), struct('trend', false)};
CDESC = {'trend-ON (shipped bgp,bgp)', 'trend-OFF (the control: ratios must settle at ~delta alone, S1.-82)'};
STEPS = {[400 300 240 160], [520 400 300 240]};
RES   = struct();
for c = 1:2
    Tc = 0; simc = []; ivc = []; lastc = [];
    for cand = STEPS{c}
        try
            [initc, ivc, ~, lastc] = twin_baseline(cand, CFG{c});
            simc = simul_backward_model(initc, cand, ivc);
            Tc = cand; break
        catch
        end
    end
    if Tc == 0
        frep('⚠⚠ %s does not solve at any probe horizon — VOID.\n\nIK CLOSURE PROBE: VOID\n', CDESC{c});
        fclose(fid); type(report); return
    end
    prc = (lastc+1):(lastc+Tc);
    D = struct();
    for i = 1:numel(NAMES)
        assert(ismember(NAMES{i}, simc.name), 'ik_closure_probe: %s missing from simulation output', NAMES{i});
        D.(NAMES{i}) = simc.(NAMES{i})(prc).data;
    end
    if CFG{c}.trend
        jE = find(strcmp(ivc.name, 'AU_EFF_L'), 1); jL = find(strcmp(ivc.name, 'AU_LSUP_L'), 1);
        gstar = (ivc.data(2, jE) - ivc.data(1, jE)) + (ivc.data(2, jL) - ivc.data(1, jL));
    else
        gstar = 0;   % the trend-OFF projection carries no trend growth by construction
    end
    g_lvl = exp(gstar) - 1;
    % ⚠ THE VISIBLE /1000 BRIDGE (two-unit-classes doctrine): the capital stocks are
    % carried in $bn (README, the dynatol scale argument) while the investment flows
    % are $m. This probe's FIRST run omitted it and the trend-OFF control caught the
    % exact 1000x — VOID'd, recorded, not deleted (run stamp 18:57:23).
    rb = (D.AU_IB_M + D.AU_IB_NM)/1000 ./ D.AU_KB;
    rh = D.AU_IH/1000 ./ D.AU_KH;
    w  = (Tc-40):Tc;
    mv = @(r, ix) max(r(ix)) - min(r(ix));
    settled_b = mv(rb, Tc-99:Tc) < mv(rb, 1:100)/4;
    settled_h = mv(rh, Tc-99:Tc) < mv(rh, 1:100)/4;
    tb = dk + g_lvl; th = dh + g_lvl;
    eb = mean(rb(w))/tb - 1; eh = mean(rh(w))/th - 1;
    RES.(sprintf('c%d', c)) = struct('T', Tc, 'g_lvl', g_lvl, 'rb', mean(rb(w)), 'rh', mean(rh(w)), ...
                                     'eb', eb, 'eh', eh, 'sb', settled_b, 'sh', settled_h);
    frep('%s — solves to Q%d; late window last 40 quarters\n', CDESC{c}, Tc);
    frep('  g_lvl (path-derived) = %.6f/q; targets: delta_k+g = %.6f, delta_h+g = %.6f\n', g_lvl, tb, th);
    frep('  (IB_M+IB_NM)/KB late = %.6f  (Q1 %.6f)  vs target: rel gap %+7.4f  settled: %s\n', ...
         mean(rb(w)), rb(1), eb, string(settled_b));
    frep('  IH/KH          late = %.6f  (Q1 %.6f)  vs target: rel gap %+7.4f  settled: %s\n\n', ...
         mean(rh(w)), rh(1), eh, string(settled_h));
end

frep('THE VERDICT, read through the PRE-REGISTERED rule and nothing else\n');
on = RES.c1; off = RES.c2;
ctrl = abs(off.eb) <= 0.10 && abs(off.eh) <= 0.10 && off.sb && off.sh;
frep('  CONTROL (trend-OFF at ~delta, settled): %s\n', string(ctrl));
p2a = abs(on.eb) <= 0.10; p2b = abs(on.eh) <= 0.10; p2c = on.sb && on.sh;
frep('  P-2a business ratio within 10%% of delta_k+g : %s (%+.4f)\n', string(p2a), on.eb);
frep('  P-2b dwelling ratio within 10%% of delta_h+g : %s (%+.4f)\n', string(p2b), on.eh);
frep('  P-2c both ratios settled (last 100q < quarter of first 100q movement) : %s\n', string(p2c));
if ~ctrl
    frep('  ⚠ THE CONTROL FAILED — the probe''s own arithmetic is suspect; no verdict may be read.\n');
    frep('\nIK CLOSURE PROBE: VOID\n');
elseif p2a && p2b && p2c
    frep('  VERDICT: the exact PIM + the common trend ARE the closure. The §1.-77 debt is\n');
    frep('  PAID BY MEASUREMENT; production''s :2364 log-linearised form is NOT ported.\n');
    frep('\nIK CLOSURE PROBE: MEASURED\n');
else
    frep('  VERDICT: a band failed — the ratio settles somewhere other than delta+g (or has\n');
    frep('  not settled). ATTRIBUTE before any port; :2364 is not a patch.\n');
    frep('\nIK CLOSURE PROBE: MEASURED\n');
end
fclose(fid);
fprintf('ik_closure_probe: report written to %s\n', report);
type(report);
