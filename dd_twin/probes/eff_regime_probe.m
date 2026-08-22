% eff_regime_probe — ITEM 2: the terminal-regime `g_prod`, measured BOTH ways and
% PICKED NEITHER (register §1.-82; decision rule pre-registered at
% research/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_item2.md, written before
% this file ran and not edited after).
%
% WHAT IT MEASURES. `opts.trend` extrapolates `AU_EFF_L` at its FULL-SAMPLE mean
% drift. `AU_EFF_L` is the wp1044 Eq-7 BROKEN deterministic trend (breaks 2002Q2 and
% 2008Q3 + COVID level shifts), so that average crosses two structural breaks and
% describes no regime the economy was ever in. The BGP-consistent candidate is the
% TERMINAL regime (post-2008Q3). But §1.-81 measured that on the one like-for-like
% row (`g_y`) the twin's data and production's calibration AGREE to -0.0363 %/q, and
% the terminal regime moves the twin's implied trend growth AWAY from production's.
% That tension was flagged at this probe's first run; §1.-83 then RULED
% (principal-delegated) that the default IS 'terminal'. The probe keeps measuring
% both explicitly, so it remains the ruling's sensitivity record either way.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with parity/ on the path.
% Judge by eff_regime_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'eff_regime_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'eff_regime_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin EFF-REGIME PROBE — ITEM 2, the terminal-regime g_prod (§1.-82, diagnostic only)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_item2.md\n');
frep('⚠ MEASURES BOTH regardless of the shipped default. At this probe''s first run the default\n');
frep('was ''full'' and the choice was flagged; §1.-83 then RULED (principal-delegated) that the\n');
frep('default is ''terminal''. This probe stays the sensitivity record for that ruling.\n\n');

% ---------------------------------------------------- production's own, READ not typed
PJ  = jsondecode(fileread(fullfile(fileparts(root), 'dynare', 'aux', 'model_object.json')));
pv_ = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
g_y_p = pv_('g_y'); g_pop_p = pv_('g_pop');
iLam  = find(strcmp({PJ.param.name}, 'g_lambdaN'), 1);
frep('COMPARATORS (production, read from dynare/aux/model_object.json; WARNINGS never walls):\n');
frep('  g_y      = %.4f %%/q   (IMPOSED as g_prod + g_pop)\n', g_y_p);
frep('  g_prod   = %.4f %%/q   (implied: g_y - g_pop)\n', g_y_p - g_pop_p);
if isempty(iLam)
    frep('  g_lambdaN: NOT in model_object.json — reported absent, not substituted\n\n');
else
    frep('  g_lambdaN = %.4f %%/q  (calibrated; "the three regimes bracket it")\n\n', PJ.param(iLam).value);
end

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');

% ================================ C1: THE OPTION MUST BE INERT WHEN opts.trend IS FALSE
% The shipped default path — every gate and every parity exercise — must be untouched by
% the new option. innov0 under trend=false must be NUMERICALLY IDENTICAL either way.
[~, iv_a] = twin_baseline(40, struct('res_carry','none', 'trend', false, 'eff_regime', 'full'));
[~, iv_b] = twin_baseline(40, struct('res_carry','none', 'trend', false, 'eff_regime', 'terminal'));
c1 = max(abs(iv_a.data(:) - iv_b.data(:)));
frep('C1  INERTNESS CONTROL: trend=false innov0 under ''full'' vs ''terminal'' — max|diff| =\n');
frep('    %.3e (must be EXACTLY 0) : %s\n\n', c1, string(c1 == 0));

% ==================================== THE TWO CONFIGURATIONS, measured symmetrically
% Step-down horizon, tot_parking's own device — never assumed. The sourcing pattern is
% bgp_probe's: simul_backward_model returns fewer variables than it uses (§1.-80), so
% every series comes from whichever of {simulation output, exogenous path} carries it.
COMP = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G'};
SIGN = [ 1, 1, 1, 1, 1, -1, 1];
CFG  = {'full', 'terminal'};
R    = struct();
for c = 1:2
    Tc = 0; simc = []; lastc = []; ivc = [];
    for cand = [400 300 240 160]
        try
            [initc, ivc, ~, lastc] = twin_baseline(cand, struct('res_carry','none', 'trend', true, 'eff_regime', CFG{c}));
            simc = simul_backward_model(initc, cand, ivc);
            Tc = cand; break
        catch
        end
    end
    if Tc == 0
        frep('⚠⚠ the trend-ON baseline under ''%s'' does not solve at any probe horizon.\n', CFG{c});
        frep('That is itself a result and is reported, not worked around.\n');
        frep('\nEFF REGIME PROBE: VOID (a configuration does not solve)\n');
        fclose(fid); type(report); return
    end
    prc = (lastc+1):(lastc+Tc);
    Dc = struct(); nms = simc.name;
    for i = 1:numel(COMP)
        if ismember(COMP{i}, nms), Dc.(COMP{i}) = simc.(COMP{i})(prc).data;
        else, Dc.(COMP{i}) = ivc.(COMP{i})(prc).data; end
    end
    Yc = simc.AU_YER(prc).data;
    % the eff drift this configuration actually used, read back off the projected path
    effp = ivc.AU_EFF_L(prc).data;
    R.(CFG{c}) = struct('T', Tc, 'D', Dc, 'Y', Yc, 'g_eff', mean(diff(effp)), ...
                        'gY', mean(diff(log(Yc(Tc-40:Tc)))));
end

% C2 is asserted inside twin_baseline (trailing segment >= 8 bit-equal diffs); reaching
% this line under 'terminal' means it held. Report the two derived rates.
frep('THE DERIVED RATES (read back off each projection — never typed):\n');
frep('  AU_EFF_L drift, ''full''     = %.6f %%/q  (full-sample mean, crosses two breaks)\n', 100*R.full.g_eff);
frep('  AU_EFF_L drift, ''terminal'' = %.6f %%/q  (trailing constant segment, post-2008Q3)\n', 100*R.terminal.g_eff);
frep('  C2 (>=8 bit-equal trailing diffs) asserted inside twin_baseline: HELD\n\n');

frep('SIDE BY SIDE (trend-ON; each configuration''s own last-40 window):\n');
frep('  %-26s %-14s %s\n', '', 'full', 'terminal');
frep('  %-26s Q%-13d Q%d\n', 'solves to', R.full.T, R.terminal.T);
frep('  %-26s %-14.5f %.5f\n', 'GDP growth late (%/q)', 100*R.full.gY, 100*R.terminal.gY);
frep('  %-26s %+-14.4f %+.4f\n', 'gap to production g_y', 100*R.full.gY - g_y_p, 100*R.terminal.gY - g_y_p);
frep('\n  growth differentials vs GDP, late window (%%/q):\n');
frep('  %-14s %-14s %s\n', 'component', 'full', 'terminal');
wf = 0; wt = 0; af = []; at = [];
for i = 1:numel(COMP)
    df = NaN; dt = NaN;
    xf = R.full.D.(COMP{i});     if all(xf > 0), df = mean(diff(log(xf(R.full.T-40:R.full.T)))) - R.full.gY; end
    xt = R.terminal.D.(COMP{i}); if all(xt > 0), dt = mean(diff(log(xt(R.terminal.T-40:R.terminal.T)))) - R.terminal.gY; end
    frep('  %-14s %-14.5f %.5f\n', COMP{i}, 100*df, 100*dt);
    wf = max(wf, abs(df)); wt = max(wt, abs(dt)); af(end+1) = abs(df); at(end+1) = abs(dt); %#ok<SAGROW>
end
frep('  WORST |differential|   %-14.5f %.5f\n', 100*wf, 100*wt);
frep('  MEAN  |differential|   %-14.5f %.5f\n', 100*mean(af), 100*mean(at));

% T_valid on the finer partition, both ways (bgp_probe's own criterion)
bv = [inf inf];
for c = 1:2
    Dc = R.(CFG{c}).D; Yc = R.(CFG{c}).Y;
    for i = 1:numel(COMP)
        sh = SIGN(i) * Dc.(COMP{i}) ./ Yc;
        b = find(abs(sh) > 2*abs(sh(1)) | abs(sh) < 0.5*abs(sh(1)), 1);
        if ~isempty(b), bv(c) = min(bv(c), b); end
    end
end
frep('  T_valid, finer partition   Q%-11d Q%d\n\n', bv(1)-1, bv(2)-1);

frep('THE TENSION, stated for the principal and not adjudicated here:\n');
frep('  the terminal regime is the BGP-consistent choice — a full-sample average across two\n');
frep('  structural breaks describes no regime, least of all the one the economy is heading\n');
frep('  into — but it moves the twin''s implied trend growth AWAY from production''s g_y = %.2f,\n', g_y_p);
frep('  with which the twin''s own DATA agree to -0.0363 %%/q on the one like-for-like row\n');
frep('  (§1.-81; the g_pop/g_prod rows are an OBJECT MISMATCH and are not compared).\n');
frep('  Which question the extrapolation should answer — "the regime the economy is in" or\n');
frep('  "production''s calibration" — was a principal ruling, and §1.-83 RULED IT\n');
frep('  (delegated): opts.eff_regime defaults to ''terminal'', ''full'' kept for\n');
frep('  sensitivity. opts.trend itself stays default-FALSE.\n');
frep('\n⚠ This probe is DIAGNOSTIC. It walls nothing, fixes nothing, flips no default.\n');
frep('\nEFF REGIME PROBE: MEASURED\n');
fclose(fid);
fprintf('eff_regime_probe: report written to %s\n', report);
type(report);
