% eff_regime_probe — ITEM 2: the terminal-regime `g_prod`, measured BOTH ways and
% PICKED NEITHER (register §1.-82; decision rule pre-registered at
% research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_item2.md, written before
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
PJ  = jsondecode(fileread(fullfile(fileparts(root), 'dd_twin', 'ported', 'model_object.json')));
pv_ = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
g_y_p = pv_('g_y'); g_pop_p = pv_('g_pop');
iLam  = find(strcmp({PJ.param.name}, 'g_lambdaN'), 1);
frep('COMPARATORS (production, read from dd_twin/ported/model_object.json; WARNINGS never walls):\n');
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
% ⭐ 'rba' JOINED THIS LIST 2026-08-31 (principal's ruling, research/blocks/supply/rba_prod_2026-08-31/).
% §1.-107's rule, quoted in this file's own lineage: A PINNED LEG MUST PIN EVERY OPTION THAT
% GAINS A DEFAULT. 'rba' is now the shipped default, so the sensitivity record MUST cover it
% or it stops describing the shipped path. The loop is generalised over numel(CFG) rather
% than hardcoded at 2, so the next mode costs one list entry.
CFG  = {'full', 'terminal', 'rba'};
R    = struct();
for c = 1:numel(CFG)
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
frep('THE RATES (read back off each projection — never typed, INCLUDING the imposed one):\n');
frep('  AU_EFF_L drift, ''full''     = %.6f %%/q  (full-sample mean, crosses two breaks)\n', 100*R.full.g_eff);
frep('  AU_EFF_L drift, ''terminal'' = %.6f %%/q  (trailing constant segment, post-2008Q3)\n', 100*R.terminal.g_eff);
frep('  AU_EFF_L drift, ''rba''      = %.6f %%/q  (IMPOSED: RBA long-run 0.7 %%%%/yr) <-- SHIPPED\n', 100*R.rba.g_eff);
frep('  C2 (>=8 bit-equal trailing diffs) asserted inside twin_baseline: HELD\n');
frep('  ⭐ CONTROL: the imposed rate must read back EXACTLY 0.175000 %%/q, and the two derived\n');
frep('  modes must be UNCHANGED by the new default — if a sensitivity mode moved, the option\n');
frep('  is overriding what it is supposed to leave alone.\n');
frep('    rba reads back 0.175000 : %s\n', string(abs(100*R.rba.g_eff - 0.175) < 1e-9));
frep('    full/terminal distinct from rba and from each other : %s\n\n', ...
     string(abs(R.full.g_eff-R.rba.g_eff) > 1e-9 && abs(R.terminal.g_eff-R.rba.g_eff) > 1e-9));

frep('SIDE BY SIDE (trend-ON; each configuration''s own last-40 window):\n');
hdr = '  %-26s'; for c = 1:numel(CFG), hdr = [hdr ' %-14s']; end
frep([hdr '\n'], '', CFG{:});
row = @(lab, v) frep(['  %-26s' repmat(' %-14.5f', 1, numel(CFG)) '\n'], lab, v{:});
Tc_ = cell(1,numel(CFG)); gY_ = cell(1,numel(CFG)); gp_ = cell(1,numel(CFG));
for c = 1:numel(CFG)
    Tc_{c} = R.(CFG{c}).T; gY_{c} = 100*R.(CFG{c}).gY; gp_{c} = 100*R.(CFG{c}).gY - g_y_p;
end
frep(['  %-26s' repmat(' Q%-13d', 1, numel(CFG)) '\n'], 'solves to', Tc_{:});
row('GDP growth late (%/q)', gY_);
row('gap to production g_y', gp_);
frep('\n  growth differentials vs GDP, late window (%%/q):\n');
frep([hdr '\n'], 'component', CFG{:});
W = zeros(1,numel(CFG)); A = zeros(numel(COMP), numel(CFG));
for i = 1:numel(COMP)
    vv = cell(1,numel(CFG));
    for c = 1:numel(CFG)
        Rc = R.(CFG{c}); x = Rc.D.(COMP{i}); dd = NaN;
        if all(x > 0), dd = mean(diff(log(x(Rc.T-40:Rc.T)))) - Rc.gY; end
        vv{c} = 100*dd; W(c) = max(W(c), abs(dd)); A(i,c) = abs(dd);
    end
    frep(['  %-26s' repmat(' %-14.5f', 1, numel(CFG)) '\n'], COMP{i}, vv{:});
end
row('WORST |differential|', num2cell(100*W));
row('MEAN  |differential|', num2cell(100*mean(A,1)));

% T_valid on the finer partition, both ways (bgp_probe's own criterion)
bv = inf(1, numel(CFG));
for c = 1:numel(CFG)
    Dc = R.(CFG{c}).D; Yc = R.(CFG{c}).Y;
    for i = 1:numel(COMP)
        sh = SIGN(i) * Dc.(COMP{i}) ./ Yc;
        b = find(abs(sh) > 2*abs(sh(1)) | abs(sh) < 0.5*abs(sh(1)), 1);
        if ~isempty(b), bv(c) = min(bv(c), b); end
    end
end
bvc = num2cell(bv - 1);   % ⚠ MATLAB forbids chained indexing on a call — num2cell(x){:} is a
                          % syntax error, not a style point. Assign, then expand.
frep(['  %-26s' repmat(' Q%-13d', 1, numel(CFG)) '\n\n'], 'T_valid, finer partition', bvc{:});

frep('THE TENSION, stated for the principal and not adjudicated here:\n');
frep('  the terminal regime is the BGP-consistent choice — a full-sample average across two\n');
frep('  structural breaks describes no regime, least of all the one the economy is heading\n');
frep('  into — but it moves the twin''s implied trend growth AWAY from production''s g_y = %.2f,\n', g_y_p);
frep('  with which the twin''s own DATA agree to -0.0363 %%/q on the one like-for-like row\n');
frep('  (§1.-81; the g_pop/g_prod rows are an OBJECT MISMATCH and are not compared).\n');
frep('  Which question the extrapolation should answer — "the regime the economy is in" or\n');
frep('  "production''s calibration" — was a principal ruling, and §1.-83 RULED IT\n');
frep('  (delegated): opts.eff_regime then defaulted to ''terminal'', ''full'' kept for\n');
frep('  sensitivity; §1.-221 (2026-08-31) re-ruled the shipped default to ''rba''.\n');
frep('  opts.trend itself stays default-FALSE.\n');
frep('\n⚠ This probe is DIAGNOSTIC. It walls nothing, fixes nothing, flips no default.\n');
frep('\nEFF REGIME PROBE: MEASURED\n');
fclose(fid);
fprintf('eff_regime_probe: report written to %s\n', report);
type(report);
