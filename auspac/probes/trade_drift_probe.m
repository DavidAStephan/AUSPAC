% trade_drift_probe — step (ii) opening move: WHAT CARRIES THE TRADE-PAIR DRIFT
% (register §1.-83; decision rule pre-registered at
% research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_step_ii.md, written before
% this file ran and not edited after).
%
% ⚠ THIS PROBE MEASURES. IT FIXES NOTHING. §1.-82 removed the commodity drift and the
% trade pair became the binding trend-ON blocks (AU_M +0.248 / AU_X +0.238 %/q against
% GDP). "What carries the import drift" has been NAMED, UNRESOLVED since §1.-81. The
% decomposition here is IDENTITY-ANCHORED: on a residual-free projection each trade
% target's drift is EXACTLY the sum of its declared terms, so the attribution is
% arithmetic, not narrative, and control C1 is that the identity closes to fp.
%
% Runs under shipped defaults: opts.trend TRUE here (this is a trend-ON question),
% opts.eff_regime defaulting to 'terminal' per the §1.-83 ruling, and — since the
% §1.-84 step-1 flip on the ygap_carrier_probe evidence — opts.wdr_window 'bgp'
% (production's g_world = g_y restriction on AUSPAC's own derived rate) and
% opts.rest_growth 'bgp'. The interim 'half2' window ruling held for one probe cycle
% and remains a sensitivity mode. STAGE 3 below is the standing sensitivity record.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.
% Judge by trade_drift_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'trade_drift_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'trade_drift_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC TRADE-DRIFT PROBE — step (ii): what carries the trade-pair drift (§1.-83)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_step_ii.md\n');
frep('  A output-gap drift (potential/actual coherence) | B index/composition | C FX gap | D host-side\n');
frep('baseline: trend-ON at shipped defaults (eff_regime ''terminal'' §1.-83; wdr_window ''bgp'' +\n');
frep('rest_growth ''bgp'' — §1.-84 step 1, flipped on the pre-registered ygap_carrier rule)\n\n');

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');

% C0 — §1.-84 INERTNESS CONTROL (the rule's P1, the control that can visibly fail):
% the new wdr_window option must not touch the trend-OFF path, which every gate and
% parity exercise reads. innov0 under trend=false must be NUMERICALLY IDENTICAL under
% 'full' vs 'half2'. Written to the report BEFORE the assert so a failure is visible
% in the artefact, then asserted so nothing downstream runs on a contaminated path.
[~, iv_w1] = auspac_baseline(40, struct('res_carry','none', 'trend', false, 'wdr_window', 'full'));
[~, iv_w2] = auspac_baseline(40, struct('res_carry','none', 'trend', false, 'wdr_window', 'half2'));
c0 = max(abs(iv_w1.data(:) - iv_w2.data(:)));
frep('C0  §1.-84 INERTNESS: trend=false innov0, ''full'' vs ''half2'' — max|diff| = %.3e (must be EXACTLY 0) : %s\n\n', ...
     c0, string(c0 == 0));
assert(c0 == 0, 'trade_drift_probe: wdr_window is NOT inert under trend=false — revert the wiring');

Tt = 0; sim = []; last = []; iv = [];
for cand = [400 300 240 160]
    try
        [init, iv, ~, last] = auspac_baseline(cand, struct('res_carry','none', 'trend', true));
        sim = simul_backward_model(init, cand, iv);
        Tt = cand; break
    catch
    end
end
if Tt == 0
    frep('⚠⚠ the trend-ON baseline does not solve at any probe horizon under the shipped\n');
    frep('defaults. VOID per the pre-registered rule; reported, not worked around.\n');
    frep('\nTRADE DRIFT PROBE: VOID\n'); fclose(fid); type(report); return
end
pr = (last+1):(last+Tt);
frep('trend-ON baseline solves to Q%d; late window = last 40 quarters\n\n', Tt);

% Sourcing pattern per §1.-80: simul_backward_model returns fewer variables than it
% uses, so each series comes from whichever of {simulation output, exogenous path}
% carries it, asserted rather than assumed.
NEED = {'AU_M_O','AU_IAD_L','AU_S_GAP','AU_Y_GAP','AU_X_O','AU_WDR_L','AU_QNM_CYC', ...
        'AU_M','AU_X','AU_YER','AU_YSTAR_L','AU_K','AU_ELS_L','AU_M_O','AU_X_O','AU_REST_DEM', ...
        'AU_PQ','AU_PI_GAP','AU_PIBAR','AU_I_GAP','AU_I10Y_GAP','AU_U_GAP','AU_YHAT_US'};
D = struct(); simn = sim.name; exn = iv.name;
for i = 1:numel(NEED)
    nm = NEED{i};
    if ismember(nm, simn),     D.(nm) = sim.(nm)(pr).data;
    elseif ismember(nm, exn),  D.(nm) = iv.(nm)(pr).data;
    else, error('trade_drift_probe: %s is in neither the simulation output nor the exogenous path', nm);
    end
end
w  = (Tt-40):Tt;                          % late window (indices into the projection)
dr = @(x) mean(diff(x(w)));               % mean drift over the late window, per quarter
% lagged-driver drift: the target reads X(-1), so its drift contribution over the same
% window is the driver's drift one quarter earlier — identical for a settled drift, and
% using the shifted window keeps C1 an IDENTITY rather than an approximation.
drL = @(x) mean(diff(x(w-1)));

% ---------------------------------------------------------------- the upstream objects
gY  = dr(log(D.AU_YER)); gYs = dr(D.AU_YSTAR_L); gK = dr(log(D.AU_K)); gE = dr(D.AU_ELS_L);
frep('UPSTREAM OBJECTS (late window, %%/q where logged):\n');
frep('  gY (actual GDP)        %+9.5f\n', 100*gY);
frep('  gYstar (potential)     %+9.5f\n', 100*gYs);
frep('  d(AU_Y_GAP)            %+9.5f   (= gY - gYstar by identity; measured %+9.5f)\n', ...
     100*(gY-gYs), 100*dr(D.AU_Y_GAP));
frep('  g(AU_K)                %+9.5f\n', 100*gK);
frep('  g(AU_ELS_L)            %+9.5f\n', 100*gE);
frep('  g(AU_WDR_L)            %+9.5f\n', 100*dr(D.AU_WDR_L));
frep('  d(AU_S_GAP)            %+9.5f\n\n', 100*dr(D.AU_S_GAP));

% C2 — the standing baseline-extraction control, RESTATED at §1.-84 step 1 (eighth
% instance of restate-not-widen): its first form asserted AU_REST_DEM's drift is
% EXACTLY 0, which was true while REST was held flat and became false BY DESIGN when
% rest_growth='bgp' shipped — a control asserting something false about its own
% subject. Restated onto both halves of the same question: (a) AU_YHAT_US is still
% held flat, so its measured drift must be EXACTLY 0 (the original extraction/window
% arithmetic test, on a subject whose premise still holds); (b) AU_REST_DEM's dlog
% must reproduce the wired geometric rate (the projection's own EFF+LSUP increments)
% to 1e-12 — the wiring itself is the control's new subject.
c2a = dr(D.AU_YHAT_US);
jE2 = find(strcmp(iv.name, 'AU_EFF_L'), 1); jL2 = find(strcmp(iv.name, 'AU_LSUP_L'), 1);
gstar_path = (iv.data(2, jE2) - iv.data(1, jE2)) + (iv.data(2, jL2) - iv.data(1, jL2));
c2b = max(abs(diff(log(D.AU_REST_DEM)) - gstar_path));
frep('C2a AU_YHAT_US drift = %.3e (flat exogenous; must be EXACTLY 0) : %s\n', c2a, string(c2a == 0));
frep('C2b AU_REST_DEM dlog vs wired g* — max|diff| = %.3e (wall 1e-12) : %s\n\n', c2b, string(c2b < 1e-12));
c2 = double(~(c2a == 0 && c2b < 1e-12));   % 0 iff both legs hold (verdict gate below)

% ------------------------------------------------- IMPORTS: the exact decomposition
am  = pval('au_m_abs'); gmw = pval('gamma_m_w'); cmw = pval('chi_m_cyc_w');
tM  = dr(D.AU_M_O);            % P64: the O-object IS the target
cIAD = am*dr(D.AU_IAD_L);      % P64: production's timing — CONTEMPORANEOUS, not lagged cS = gmw*dr(D.AU_S_GAP); cYG = cmw*dr(D.AU_Y_GAP);
gapM = tM - (cIAD + cS + cYG);
frep('IMPORTS  d(AU_M_O) = %+9.5f %%/q, decomposed (identity):\n', 100*tM);
frep('  %-34s %+9.5f   (share %+6.2f)\n', 'au_m_abs * d(AU_IAD_L)', 100*cIAD, cIAD/tM);
frep('  %-34s %+9.5f   (share %+6.2f)\n', 'gamma_m_w * d(AU_S_GAP)',    100*cS,   cS/tM);
frep('  %-34s %+9.5f   (share %+6.2f)\n', 'chi_m_cyc_w * d(AU_Y_GAP)',  100*cYG,  cYG/tM);
frep('  C1(M) identity gap = %.3e (wall 1e-12 on %%/q scale) : %s\n', ...
     100*abs(gapM), string(abs(gapM) < 1e-14));
frep('  block vs target: g(AU_M) = %+9.5f vs target drift %+9.5f, wedge %+9.5f\n', ...
     100*dr(log(D.AU_M)), 100*tM, 100*(dr(log(D.AU_M)) - tM));
frep('  the non-index drift = %+9.5f, of which the OUTPUT GAP carries %+6.2f\n\n', ...
     100*(tM - cIAD), cYG/max(abs(tM - cIAD), realmin)*sign(tM - cIAD));

% ------------------------------------------------- EXPORTS: the exact decomposition
axw = pval('au_x_wdr_eff'); gxw = pval('gamma_x_w'); awr = pval('au_w_x_res');   % P64
tX  = dr(D.AU_X_O);            % P64: the O-object IS the target
cWDR = axw*dr(D.AU_WDR_L); cSx = gxw*dr(D.AU_S_GAP); cQC = awr*dr(D.AU_QNM_CYC);   % P64: contemporaneous + the capacity leg
gapX = tX - (cWDR + cSx + cQC);
frep('EXPORTS  d(AU_X_O) = %+9.5f %%/q, decomposed (identity):\n', 100*tX);
frep('  %-34s %+9.5f   (share %+6.2f)\n', 'au_x_wdr_eff * d(AU_WDR_L)', 100*cWDR, cWDR/tX);
  frep('  %-34s %+9.5f   (share %+6.2f)\n', 'au_w_x_res * d(AU_QNM_CYC)', 100*cQC, cQC/tX);
frep('  %-34s %+9.5f   (share %+6.2f)\n', 'gamma_x_w * d(AU_S_GAP)',    100*cSx,  cSx/tX);
frep('  C1(X) identity gap = %.3e : %s\n', 100*abs(gapX), string(abs(gapX) < 1e-14));
frep('  block vs target: g(AU_X) = %+9.5f vs target drift %+9.5f, wedge %+9.5f\n\n', ...
     100*dr(log(D.AU_X)), 100*tX, 100*(dr(log(D.AU_X)) - tX));

% ============================================================ the verdict, by the rule
frep('THE VERDICT, read through the PRE-REGISTERED rule and nothing else\n');
c1ok = abs(gapM) < 1e-14 && abs(gapX) < 1e-14;
if ~c1ok || c2 ~= 0
    frep('  VOID — a control failed; nothing else in this report may be read.\n');
else
    nonIndex = tM - cIAD;
    fires = {};
    if abs(cYG) >= 0.5*abs(nonIndex), fires{end+1} = sprintf(['A (the OUTPUT GAP carries %.0f%%%% of the ' ...
        'non-index import drift) — the fix is potential/actual COHERENCE, upstream of the import block'], 100*cYG/nonIndex); end
    if abs(cIAD) >= 0.5*abs(tM), fires{end+1} = 'B (the index carries >= half the total) — recurse into the components'; end
    if abs(cS) >= 0.5*abs(nonIndex), fires{end+1} = 'C (the FX gap carries >= half the non-index drift)'; end
    wM = dr(log(D.AU_M)) - tM; wX = dr(log(D.AU_X)) - tX;
    if abs(wM) > 0.5*abs(dr(log(D.AU_M)) - gY) || abs(wX) > 0.5*abs(dr(log(D.AU_X)) - gY)
        fires{end+1} = 'D (a block-vs-own-target wedge dominates its differential) — host-side';
    end
    if isempty(fires), fires{end+1} = 'NONE OF THE PRE-REGISTERED SIGNATURES — report as such, do not improvise'; end
    for i = 1:numel(fires), frep('  FIRES: %s\n', fires{i}); end
    frep('  PX check (exports are their own economics): WDR term share of X-target drift = %+6.2f\n', cWDR/tX);
end
% ================= STAGE 2: THE NOMINAL CHAIN BEHIND THE S_GAP DRIFT (part b, P1-P3)
% A drifting S_GAP cannot be primitive: au_s_rho < 1, so a sustained drift requires the
% RATE GAP itself to drift, which requires the Taylor rule to keep raising it, which
% requires INFLATION TO ACCELERATE. Rule and predictions pre-registered in
% DECISION_RULE_step_ii_b.md BEFORE this stage ran.
frep('\nSTAGE 2  THE NOMINAL CHAIN (part b; predictions pre-registered)\n');
piq  = 100*diff(log(D.AU_PQ));               % quarterly inflation, %/q
dpi  = mean(diff(piq(w(2:end)-1)));          % its own drift = acceleration
frep('  quarterly inflation at window start/end: %+8.4f -> %+8.4f %%/q\n', piq(w(2)), piq(end));
frep('  inflation ACCELERATION (drift of the inflation rate)  %+9.5f %%/q per q\n', dpi);
frep('  d(AU_PI_GAP)   %+9.5f    d(AU_PIBAR)    %+9.5f\n', dr(D.AU_PI_GAP), dr(D.AU_PIBAR));
frep('  d(AU_I_GAP)    %+9.5f    d(AU_I10Y_GAP) %+9.5f\n', dr(D.AU_I_GAP), dr(D.AU_I10Y_GAP));
frep('  d(AU_U_GAP)    %+9.5f pp/q (Okun off the drifting Y_GAP)\n', dr(D.AU_U_GAP));
srho = pval('au_s_rho'); suip = pval('au_s_uip');
implied_di10y = (1 - srho)*abs(dr(D.AU_S_GAP))/suip;
% P3 is pure equation arithmetic (native units on both sides — S_GAP fraction-class,
% I10Y percent-class; au_s_uip carries the coupling, so no /100 belongs here).
frep('  P3 arithmetic: S_GAP law implies d(I10Y_GAP) = (1-%.4f)*|%.6f|/%.4f = %+9.6f;\n', ...
     srho, dr(D.AU_S_GAP), suip, implied_di10y);
frep('     measured %+9.6f, ratio %.3f (pre-registered band: sign + factor ~1.5)\n', ...
     dr(D.AU_I10Y_GAP), dr(D.AU_I10Y_GAP)/implied_di10y);
p1 = dpi > 0; p3 = dr(D.AU_I10Y_GAP) > 0 && abs(dr(D.AU_I10Y_GAP)/implied_di10y - 1) < 0.5;
frep('  P1 inflation accelerates : %s     P3 sign+order : %s\n', string(p1), string(p3));
if p1 && p3
    frep('  CHAIN CONFIRMED: Y_GAP drift -> U_GAP %+.4f pp/q -> wage Phillips -> accelerating\n', dr(D.AU_U_GAP));
    frep('  prices -> Taylor -> I10Y -> S_GAP. The S_GAP drift is a SYMPTOM; candidate A\n');
    frep('  (potential/actual coherence) is the ROOT even though C fired bigger by direct share.\n');
else
    frep('  ⚠ THE CHAIN IS NOT CONFIRMED — the pre-registered story is refuted; attribute\n');
    frep('  before any further move. Nothing downstream of this line may assume it.\n');
end

% ==== STAGE 3: THE WDR WINDOW — shipped 'half2' (§1.-84 ruling) vs 'full' sensitivity
% At this probe's FIRST run the shipped default was the FULL window; this stage was the
% sensitivity that measured the second-half alternative and the window was FLAGGED FOR
% THE PRINCIPAL (no declared break structure — unlike AU_EFF_L — so no terminal segment
% is derivable and ANY window is a naked calibration). §1.-84 then RULED
% (session-delegated "read and implement"; research/model_build/dd_twin_port/dd_twin_step_ii_2026-08-21/
% DECISION_RULE.md) that the default is 'half2', DERIVED INSIDE auspac_baseline from its
% own per-series window — and the SAME session's step 1 (DECISION_RULE_step1.md)
% SUPERSEDED the window question: production imposes g_world = g_y (au_pac.mod:1198),
% so the shipped default is now 'bgp' (AUSPAC's own derived common rate), flipped on
% the ygap_carrier_probe evidence. This stage stays the sensitivity record, through
% the OPTION itself — no in-probe path surgery, hence no window impurity at all.
% ⚠ HISTORY, kept because the register cites it (§1.-83, seventh instance of
% restate-not-widen): the first version of this stage read the RAW DATA FILE and got
% 1.299 %/q against the baseline's actual 1.092 — window mismatch 1; its restated
% control then caught that `init` spans the JOINTLY-observed window while auspac_baseline
% derives from PER-SERIES windows (2.775e-04/q apart) — window mismatch 2. Those two
% catches are WHY the half2 derivation now lives in auspac_baseline and not here.
frep('\nSTAGE 3  THE WDR EXTRAPOLATION — shipped ''bgp'' (§1.-84 step 1) vs ''full'' sensitivity\n');
jw  = find(strcmp(iv.name, 'AU_WDR_L'), 1);
assert(~isempty(jw), 'trade_drift_probe: AU_WDR_L not exogenous');
g_ship = iv.data(2, jw) - iv.data(1, jw);      % the shipped path's own increment, exact
% The 'full' path may not solve as far as the shipped one — it gets its OWN step-down.
% (First version of this loop failed at Q300 with the §1.-73 undefined-function
% signature = a Newton failure surfacing through Dynare's broken failure-reporting path.)
ok3 = false;
for T3 = [Tt 240 160 120]
    try
        [~, iv3] = auspac_baseline(T3, struct('res_carry','none', 'trend', true, 'wdr_window', 'full'));
        sim3 = simul_backward_model(init, T3, iv3);
        ok3 = true; break
    catch
    end
end
if ~ok3
    frep('  ⚠ the WDR-''full'' sensitivity baseline does not solve at any probe horizon — reported.\n');
else
    g_full = iv3.data(2, jw) - iv3.data(1, jw);
    frep('  g(WDR) shipped %.5f %%/q | ''full'' %.5f %%/q (each path''s own increment,\n', ...
         100*g_ship, 100*g_full);
    frep('  exact; ratio %.4f — both derived inside auspac_baseline, no in-probe derivation)\n', ...
         g_ship/g_full);
    pr3 = (last+1):(last+T3);
    w3  = (T3-40):T3;  dr3 = @(x) mean(diff(x(w3)));
    G2 = struct();
    for i = 1:numel(NEED)
        nm = NEED{i};
        if ismember(nm, sim3.name), G2.(nm) = sim3.(nm)(pr3).data;
        else, G2.(nm) = iv3.(nm)(pr3).data; end
    end
    frep('  ''full'' solves to Q%d (shipped Q%d); late-window drifts, %%/q:\n', T3, Tt);
    frep('  %-24s %-12s %s\n', '', 'shipped(bgp)', 'full');
    rows = {'gY', @(S,f) f(log(S.AU_YER)); 'gYstar', @(S,f) f(S.AU_YSTAR_L); ...
            'd(AU_Y_GAP)', @(S,f) f(S.AU_Y_GAP); 'd(AU_S_GAP)', @(S,f) f(S.AU_S_GAP); ...
            'd(AU_M_O)', @(S,f) f(S.AU_M_O); 'd(AU_X_O)', @(S,f) f(S.AU_X_O); ...
            'g(AU_M)', @(S,f) f(log(S.AU_M)); 'g(AU_X)', @(S,f) f(log(S.AU_X))};
    for r = 1:size(rows,1)
        frep('  %-24s %+-12.5f %+.5f\n', rows{r,1}, 100*rows{r,2}(D, dr), 100*rows{r,2}(G2, dr3));
    end
    frep('  ⚠ The window remains a CALIBRATION WITHOUT a derivable terminal regime; the §1.-84\n');
    frep('  ruling was DELEGATED, is disclosed at the point of default in auspac_baseline, and is\n');
    frep('  one line to flip. This table is its standing sensitivity record.\n');
end

frep('\n⚠ This probe is DIAGNOSTIC. It walls nothing and fixes nothing; any change it\n');
frep('motivates is its own staged, measured change. R6 stands; production untouched.\n');
frep('\nTRADE DRIFT PROBE: MEASURED\n');
fclose(fid);
fprintf('trade_drift_probe: report written to %s\n', report);
type(report);
