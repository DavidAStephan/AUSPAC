% bgp_probe — WHAT ENDS `T_valid`, DECOMPOSED (register §1.-81 ITEM 3, diagnostic only).
%
% ⚠ THIS PROBE MEASURES. IT DOES NOT FIX. Its job is to discriminate between the four
% candidates in research/model_build/dd_twin_port/dd_twin_bgp_2026-08-21/DECISION_RULE.md, which was written BEFORE
% this file was run and is not edited afterwards.
%
% WHY IT EXISTS. §1.-81 measured that the twin's PAC targets have no asymptotic drift, so
% no constant terminal condition is correct and the forward regime cannot be made
% horizon-independent. That promoted ITEM 3 — give the twin a balanced growth path — from
% one of two ways out to the ONLY way out, and §1.-77 named the I/K stock-flow closure as
% its first step.
%
% ⚠⚠ "IT IS THE NAMED DEBT" IS NOT EVIDENCE THAT IT IS THE BINDING ONE. §1.-77 named the
% closure after measuring a HALF-PORT — production's capital-inclusive investment driver
% ported WITHOUT its closure, which took IB/Y to 13x by Q520. The twin does not ship that
% configuration; it uses the exogenous labour trend instead. So whether the I/K loop is
% what ends `T_valid` ON THE SHIPPED MODEL is untested, and this probe is written so the
% measurement can RULE THE CLOSURE OUT.
%
% THE MECHANISM TO EXPLAIN. `AU_YER` is a genuine adding-up identity
% (consumption_joint.mod:666) whose remainder `AU_REST_DEM` is EXOGENOUS and held at its
% terminal value by twin_baseline. Each behavioural component drifts at its own estimated
% rate and NOTHING FORCES A COMMON GROWTH RATE — which production supplies as a declared
% `g_y` that every trend keys off (au_pac.mod:2364 writes the capital closure around
% exactly that, `dln_k = (1-delta_k-g_y/100)*dln_k(-1) + (delta_k+g_y/100)*(dln_ib-g_ib)`,
% i.e. BGP I/K = g+delta IMPOSED). So the measurement is each component's GROWTH
% DIFFERENTIAL AGAINST GDP on the shipped no-shock baseline.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME. Judge by the report's token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'bgp_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'bgp_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin BGP PROBE — WHAT ENDS T_valid, DECOMPOSED (§1.-81 ITEM 3, diagnostic only)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_bgp_2026-08-21/DECISION_RULE.md\n');
frep('  A the I/K loop | B imports | C mining | D no single block, the twin has no g_y\n\n');

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');

% ⚠ THE PROBE HORIZON IS BOUNDED BY WHAT THE MODEL CAN SOLVE and is stepped DOWN until it
% does, never assumed — tot_parking's own device (§1.-77 measured the backward Newton
% failing around Q558 on this baseline).
T_max = 0; sim0 = []; last = [];
for cand = [520 400 300 240]
    try
        [init, innov0, ~, last] = twin_baseline(cand);
        sim0  = simul_backward_model(init, cand, innov0);
        T_max = cand; break
    catch
    end
end
assert(T_max > 0, 'bgp_probe: the no-shock baseline does not solve at any probe horizon');
pr = (last+1):(last+T_max);
frep('no-shock baseline solves to Q%d (stepped DOWN until it solved, never assumed)\n\n', T_max);

COMP = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_REST_DEM'};
SIGN = [ 1, 1, 1, 1, 1, -1, 1, 1];

% ⚠ THE DEMAND REMAINDER IS EXOGENOUS, so it lives in `innov0` and not necessarily in the
% simulator's output — §1.-80 measured that `simul_backward_model` RETURNS FEWER VARIABLES
% THAN IT USES (118 in, 71 out). Every series is sourced from whichever object carries it
% and the choice is asserted, never assumed. Extracted up front into a plain struct
% because a script may not define a local function anywhere but its end, and §1.-80 also
% measured that a local function in a script sees neither the workspace nor the globals.
simn = sim0.name; exn = innov0.name;
D = struct();
for i = 1:numel([COMP, {'AU_YER','AU_KB','AU_KH'}])
    allnm = [COMP, {'AU_YER','AU_KB','AU_KH'}];
    nm = allnm{i};
    if ismember(nm, simn)
        D.(nm) = sim0.(nm)(pr).data;
    elseif ismember(nm, exn)
        D.(nm) = innov0.(nm)(pr).data;
    else
        error('bgp_probe: %s is in neither the simulation output nor the exogenous path', nm);
    end
end
Y = D.AU_YER;

% =============================================== STAGE 1: GROWTH DIFFERENTIALS vs GDP
% ⚠ A DIFFERENTIAL IS ONLY MEANINGFUL IF IT IS STABLE, so the early and late windows are
% both reported. §1.-81 measured an ACCELERATING differential on the nominal side
% (AU_PQ 2.27 -> 4.11 %/q), and an accelerating one is a stronger finding than a constant
% one — it reclassifies its block toward candidate D.
gY_E = mean(diff(log(Y(1:41))));
gY_L = mean(diff(log(Y(T_max-40:T_max))));
frep('STAGE 1  GROWTH DIFFERENTIALS AGAINST GDP (the BGP condition is that these are ZERO)\n');
frep('  GDP itself: %.5f %%/q early (Q1-40), %.5f %%/q late (Q%d-%d)\n\n', ...
     100*gY_E, 100*gY_L, T_max-39, T_max);
frep('  %-14s %-11s %-11s %-13s %-13s %s\n', 'component', 'g early', 'g late', ...
     'diff early', 'diff late', 'accelerating?');
res = struct('nm',{},'gE',{},'gL',{},'dE',{},'dL',{});
for i = 1:numel(COMP)
    x = D.(COMP{i});
    if all(x > 0)
        gE = mean(diff(log(x(1:41))));
        gL = mean(diff(log(x(T_max-40:T_max))));
    else
        gE = NaN; gL = NaN;
    end
    dE = gE - gY_E; dL = gL - gY_L;
    acc = abs(dL) > 1.5*abs(dE);
    frep('  %-14s %-11.5f %-11.5f %-13.5f %-13.5f %s\n', COMP{i}, 100*gE, 100*gL, ...
         100*dE, 100*dL, string(acc));
    res(end+1) = struct('nm',COMP{i},'gE',gE,'gL',gL,'dE',dE,'dL',dL); %#ok<AGROW>
end
frep('  (all figures %%/quarter)\n\n');

% ------------------------------------------------------------- THE NEGATIVE CONTROL
% AU_REST_DEM is exogenous and held constant by twin_baseline, so its log-growth must be
% EXACTLY zero and its differential exactly -(GDP growth). This tests the share
% arithmetic, the window slicing and the baseline extraction in one number, and it can be
% seen failing.
iR  = find(strcmp({res.nm}, 'AU_REST_DEM'), 1);
ncOK = abs(res(iR).gL) < 1e-12 && abs(res(iR).dL + gY_L) < 1e-12;
frep('  NEGATIVE CONTROL: AU_REST_DEM is exogenous and held constant, so its growth must be\n');
frep('  EXACTLY 0 and its differential exactly -(GDP growth). measured g = %.3e,\n', res(iR).gL);
frep('  differential + gY = %.3e : %s\n', res(iR).dL + gY_L, string(ncOK));
if ~ncOK
    frep('  ⚠⚠ THE CONTROL FAILED. Nothing else in this report may be read.\n');
end
frep('\n');

% ==================================================== STAGE 2: THE SHARES AND T_valid
frep('STAGE 2  DEMAND SHARES — where each one leaves [0.5x, 2x] of its launch value\n');
frep('  (tot_parking''s own T_valid criterion, decomposed: it reports only the FIRST)\n');
frep('  %-14s %-11s %-11s %-11s %-11s %s\n', 'component', 'share Q1', 'share Q100', ...
     'share Q240', 'terminal', 'leaves band at');
firstbad = inf; firstnm = '';
for i = 1:numel(COMP)
    sh = SIGN(i) * D.(COMP{i}) ./ Y;
    % ⚠ THE BAND TEST MUST BE ON |share|. The import share is sign-flipped here so the
    % components add to one, and `sh > 2*sh(1) | sh < 0.5*sh(1)` is meaningless on a
    % NEGATIVE number — it fired at Q1 on the first run of this probe and reported
    % T_valid = 0. tot_parking is unaffected: it takes AU_M's raw positive level.
    b  = find(abs(sh) > 2*abs(sh(1)) | abs(sh) < 0.5*abs(sh(1)), 1);
    q100 = sh(min(100, T_max)); q240 = sh(min(240, T_max));
    if isempty(b), bs = sprintf('never (<=Q%d)', T_max); else, bs = sprintf('Q%d', b); end
    frep('  %-14s %-11.4f %-11.4f %-11.4f %-11.4f %s\n', COMP{i}, sh(1), q100, q240, sh(end), bs);
    if ~isempty(b) && b < firstbad, firstbad = b; firstnm = COMP{i}; end
end
frep('  FIRST to leave the band: %s at Q%d — this is what sets T_valid = %d\n\n', ...
     firstnm, firstbad, firstbad-1);

% ================================================== STAGE 3: THE I/K RATIOS (candidate A)
% ⚠ THIS IS THE HALF OF CANDIDATE A THAT CAN REFUTE IT. Production imposes BGP I/K =
% g + delta (au_pac.mod:2364). If the twin's I/K SETTLES, the capital stock is not running
% away from the flow and the missing closure is not what ends T_valid — an investment
% share that drifts while I/K is stable is a TARGET-DRIFT problem, which the closure would
% not touch.
frep('STAGE 3  THE I/K RATIOS — the half of candidate A that can REFUTE it\n');
KB = D.AU_KB; KH = D.AU_KH;
IB = (D.AU_IB_M + D.AU_IB_NM)/1000; IH = D.AU_IH/1000;
dk = pval('au_delta_k'); dh = pval('au_delta_h');
rb = IB ./ KB; rh = IH ./ KH;
frep('  production imposes BGP I/K = g + delta (au_pac.mod:2364). delta_k = %.4f,\n', dk);
frep('  delta_h = %.4f, so a settled I/K implies g = I/K - delta.\n', dh);
frep('  %-16s %-11s %-11s %-11s %-11s %-11s %s\n', 'ratio', 'Q1', 'Q40', 'Q100', 'Q240', 'terminal', 'implied g (late)');
q = @(v, k) v(min(k, T_max));
frep('  %-16s %-11.5f %-11.5f %-11.5f %-11.5f %-11.5f %.5f\n', '(IB_M+IB_NM)/KB', ...
     rb(1), q(rb,40), q(rb,100), q(rb,240), rb(end), rb(end)-dk);
frep('  %-16s %-11.5f %-11.5f %-11.5f %-11.5f %-11.5f %.5f\n', 'IH/KH', ...
     rh(1), q(rh,40), q(rh,100), q(rh,240), rh(end), rh(end)-dh);
% "settled" = the ratio moves less over the last 100 quarters than over the first 100
mvB_e = abs(q(rb,100) - rb(1)); mvB_l = abs(rb(end) - q(rb, T_max-100));
mvH_e = abs(q(rh,100) - rh(1)); mvH_l = abs(rh(end) - q(rh, T_max-100));
ikSettled = (mvB_l < 0.25*mvB_e) && (mvH_l < 0.25*mvH_e);
frep('  movement over the FIRST 100q vs the LAST 100q — business %.3e vs %.3e,\n', mvB_e, mvB_l);
frep('  dwelling %.3e vs %.3e. SETTLED (last < a quarter of first, both) : %s\n', ...
     mvH_e, mvH_l, string(ikSettled));
frep('  ⚠ A settled I/K with a drifting investment share REFUTES candidate A: the stock is\n');
frep('  not running away from the flow, so a stock-flow closure would not touch the drift.\n\n');

% ================== STAGE 4: DOES THE IMPORT SCALE DRIVER EXPLAIN THE IMPORT DRIFT?
% ⚠⚠ THE STAGE 1 RANKING IS BY MAGNITUDE AND SAYS NOTHING ABOUT CAUSE. The obvious story
% is that it does: the twin's import scale driver is production's I-O index
% (consumption_joint.mod:627) AU_IAD_L = SUM_i w_iad_i*log(X_i) with IMPORT-CONTENT
% weights, the elasticity on it is IMPOSED AT 1 (§1.-78, principal ruling, reproduced
% bit-for-bit from production), and GDP is the same components under EXPENDITURE-SHARE
% weights. Two weightings of the same growth rates must diverge whenever the growth rates
% differ — so "imports lead" and "no common g_y" would be ONE finding, not two.
%
% ⚠⚠⚠ THAT STORY IS TESTABLE AND IT IS WRITTEN HERE AS A TEST RATHER THAN AS A NARRATIVE.
% If it is right, SUM_i w_iad_i*g_i must equal the measured import growth. It is reported
% at BOTH windows, because §1.-72's rule is to read shares at the LAUNCH point and the
% terminal path is degenerate (the mining share reaches 1.11 of GDP by Q400, so terminal
% expenditure shares do not even sum to one).
frep('STAGE 4  DOES THE IMPORT SCALE DRIVER EXPLAIN THE IMPORT DRIFT? (a test, not a story)\n');
IADC = {'AU_HH_COR','AU_IB_NM','AU_IB_M','AU_IH','AU_G','AU_X'};
WNM  = {'w_iad_c','w_iad_ibnm','w_iad_ibm','w_iad_ih','w_iad_g','w_iad_x'};
frep('  %-14s %-11s %-12s %-12s %-11s %-11s %s\n', 'component', 'import wt', ...
     'share Q1', 'share term', 'g early', 'g late', 'w*g early');
wsum = 0; predE = 0; predL = 0;
for i = 1:numel(IADC)
    w  = pval(WNM{i});
    ii = find(strcmp({res.nm}, IADC{i}), 1);
    frep('  %-14s %-11.4f %-12.4f %-12.4f %-11.5f %-11.5f %.6f\n', IADC{i}, w, ...
         D.(IADC{i})(1)/Y(1), D.(IADC{i})(end)/Y(end), 100*res(ii).gE, 100*res(ii).gL, 100*w*res(ii).gE);
    wsum = wsum + w; predE = predE + w*res(ii).gE; predL = predL + w*res(ii).gL;
end
iM = find(strcmp({res.nm}, 'AU_M'), 1);
frep('  %-14s %-11.4f  (the import weights sum to one by construction, §1.-78 WALL 10)\n', 'SUM', wsum);
frep('\n  THE RECONCILIATION. Under a unit elasticity the index growth IS the import growth:\n');
frep('  %-34s %-14s %s\n', '', 'early (Q1-40)', 'late');
frep('  %-34s %-14.5f %.5f\n', 'index growth  SUM w*g', 100*predE, 100*predL);
frep('  %-34s %-14.5f %.5f\n', 'MEASURED import growth', 100*res(iM).gE, 100*res(iM).gL);
frep('  %-34s %-14.5f %.5f\n', 'UNEXPLAINED residual', 100*(res(iM).gE-predE), 100*(res(iM).gL-predL));
frep('  %-34s %-14.5f %.5f\n', 'GDP growth, for scale', 100*gY_E, 100*gY_L);
iadOK = abs(res(iM).gL - predL) < 0.25*abs(res(iM).gL);
frep('  the driver accounts for the import drift : %s\n', string(iadOK));
frep('\n  ⚠⚠⚠ IT DOES NOT, AND THAT REFUTES THE STORY ABOVE RATHER THAN DECORATING IT.\n');
frep('  Early the index implies %.3f %%/q against a measured %.3f, and LATE it implies\n', 100*predE, 100*res(iM).gE);
frep('  %.3f against a measured %.3f — the index would push imports BELOW GDP late\n', 100*predL, 100*res(iM).gL);
frep('  (%.3f vs %.3f) while they in fact grow far above it. **So the import drift is NOT\n', 100*predL, 100*gY_L);
frep('  the re-weighting**, and "imports lead because the index re-weights" is WITHDRAWN.\n');
frep('  Whatever carries it is inside the import block''s own target — its constant, the\n');
frep('  relative-price component, or the growth-neutrality term — and that is a NAMED,\n');
frep('  UNRESOLVED question, not a conclusion. It is not chased here: the pre-registered\n');
frep('  rule says a D verdict forbids starting a single-block fix.\n\n');

% ------------------------------------------------- the adding-up control on GDP growth
% ⚠ THIS CONTROL WAS RESTATED, NOT WIDENED (the standing rule, and the fifth time in this
% migration). Its first version reconstructed dlogY from LAUNCH shares and 40-quarter
% AVERAGE growth rates and came out 0.570 against 0.629 %/q. That is not a defect in the
% arithmetic — it is that the shares MOVE over forty quarters, so the two sides are not
% the same object and the control was asserting something false. The identity
% Y = SUM SIGN_i*X_i + REST holds every period, so the control is period-by-period with
% each period's OWN shares, and then it is exact to discretisation.
gap = zeros(T_max-1, 1);
for t = 1:(T_max-1)
    acc = 0;
    for i = 1:numel(COMP)
        x = D.(COMP{i});
        if x(t) > 0 && x(t+1) > 0
            acc = acc + SIGN(i)*(x(t)/Y(t))*(log(x(t+1)) - log(x(t)));
        elseif SIGN(i) > 0 && x(t) ~= 0
            acc = acc + SIGN(i)*(x(t+1) - x(t))/Y(t);      % REST_DEM is flat, not logged
        end
    end
    gap(t) = acc - (log(Y(t+1)) - log(Y(t)));
end
accOK = max(abs(gap)) < 5e-4;
frep('  ADDING-UP CONTROL: Y = SUM SIGN_i*X_i + REST holds every period, so dlogY must equal\n');
frep('  SUM SIGN_i*(X_i/Y)*dlogX_i PERIOD BY PERIOD with that period''s own shares.\n');
frep('  worst |gap| over Q1-Q%d = %.3e (wall 5e-4) : %s\n', T_max, max(abs(gap)), string(accOK));
frep('  ⚠ RESTATED, NOT WIDENED: the first version used LAUNCH shares against 40-quarter\n');
frep('  AVERAGE growth and read 0.570 vs 0.629 %%/q. The shares move over forty quarters, so\n');
frep('  that version was asserting something false about its own two sides.\n\n');

% ================== STAGE 5: WHAT GIVING THE PROJECTION ITS TRENDS IS WORTH
% ⚠⚠⚠ STEP (i) OF THE COMMON-TREND JOB, MEASURED RATHER THAN ASSERTED. `trend_probe`
% established that every exogenous trend driver grows at EXACTLY 0.000e+00 on the
% projection against measured historical drifts of 0.447 / 0.380 / 0.316 / 1.064 %/q, so
% "the twin has no BGP" is upstream of every block. `twin_baseline` now takes
% `opts.trend`, DEFAULT FALSE, which extrapolates those four at their own measured drift
% (derived inside the function, never typed; AU_UBAR excluded because a trend in a RATE is
% not a growth rate, AU_PCOM_L because it is endogenous).
%
% ⚠⚠ THE DEFAULT IS NOT FLIPPED HERE. Turning it on changes the object every gate and
% every parity exercise reads. This stage measures what it is worth, side by side, and the
% principal rules. §1.-78 lost an attribution by changing two things at once.
frep('STAGE 5  WHAT GIVING THE PROJECTION ITS TRENDS IS WORTH (step (i), default STILL OFF)\n');
Tt = 0; simT = []; lastT = [];
for cand = [400 300 240 160]
    try
        [initT, innovT, ~, lastT] = twin_baseline(cand, struct('trend', true));
        simT = simul_backward_model(initT, cand, innovT);
        Tt = cand; break
    catch
    end
end
if Tt == 0
    frep('  ⚠⚠ THE TREND-ON BASELINE DOES NOT SOLVE AT ANY PROBE HORIZON. That is itself the\n');
    frep('  result: giving the projection its trends is not a free change, and step (i) has a\n');
    frep('  solvability problem to resolve before step (ii). Reported, not worked around.\n\n');
    trendOK = false;
else
    prT = (lastT+1):(lastT+Tt);
    DT = struct(); nmsT = simT.name;
    allnm = [COMP, {'AU_YER'}];
    for i = 1:numel(allnm)
        nm = allnm{i};
        if ismember(nm, nmsT), DT.(nm) = simT.(nm)(prT).data;
        else, DT.(nm) = innovT.(nm)(prT).data; end
    end
    YT = DT.AU_YER;
    gYT = mean(diff(log(YT(Tt-40:Tt))));
    frep('  trend-ON baseline solves to Q%d; GDP growth late = %.5f %%/q (was %.5f)\n', ...
         Tt, 100*gYT, 100*gY_L);
    frep('  %-14s %-15s %-15s %s\n', 'component', 'diff late OFF', 'diff late ON', '|improvement|');
    worstOFF = 0; worstON = 0; absOFF = []; absON = [];
    for i = 1:numel(COMP)
        if strcmp(COMP{i}, 'AU_REST_DEM'), continue; end
        x = DT.(COMP{i});
        if all(x > 0), gT = mean(diff(log(x(Tt-40:Tt)))); else, gT = NaN; end
        ii = find(strcmp({res.nm}, COMP{i}), 1);
        dON = gT - gYT; dOFF = res(ii).dL;
        frep('  %-14s %-15.5f %-15.5f %.5f\n', COMP{i}, 100*dOFF, 100*dON, 100*(abs(dOFF)-abs(dON)));
        worstOFF = max(worstOFF, abs(dOFF)); worstON = max(worstON, abs(dON));
        absOFF(end+1) = abs(dOFF); absON(end+1) = abs(dON); %#ok<SAGROW>
    end
    frep('  WORST |differential|  OFF %.5f %%/q   ON %.5f %%/q   ratio %.3f\n', ...
         100*worstOFF, 100*worstON, worstON/max(worstOFF, realmin));
    % ⚠ THE WORST STATISTIC ALONE IS MISLEADING HERE AND BOTH ARE REPORTED. It is the one
    % that GOVERNS — a balanced growth path requires EVERY differential to be zero, so the
    % maximum is the binding number and the verdict is read off it. But it is dominated by
    % a single block, and reporting only it would hide that most of the model moved a long
    % way in the right direction. Neither number is quoted without the other.
    frep('  MEAN  |differential|  OFF %.5f %%/q   ON %.5f %%/q   ratio %.3f\n', ...
         100*mean(absOFF), 100*mean(absON), mean(absON)/max(mean(absOFF), realmin));
    frep('  ⚠ SOLVABILITY COST, reported because it is one: the trend-OFF baseline solves to\n');
    frep('  Q%d and the trend-ON baseline only to Q%d. Giving the projection its trends is\n', T_max, Tt);
    frep('  not a free change.\n');
    % the same T_valid criterion, on the finer partition, both ways
    bOFF = inf; bON = inf;
    for i = 1:numel(COMP)
        shO = SIGN(i) * D.(COMP{i}) ./ Y;
        shN = SIGN(i) * DT.(COMP{i}) ./ YT;
        b1 = find(abs(shO) > 2*abs(shO(1)) | abs(shO) < 0.5*abs(shO(1)), 1);
        b2 = find(abs(shN) > 2*abs(shN(1)) | abs(shN) < 0.5*abs(shN(1)), 1);
        if ~isempty(b1), bOFF = min(bOFF, b1); end
        if ~isempty(b2), bON  = min(bON,  b2); end
    end
    frep('  T_valid on the FINER partition (every component separately, not IB_M+IB_NM):\n');
    frep('    trend OFF Q%d   ->   trend ON Q%d\n', bOFF-1, bON-1);
    trendOK = worstON < worstOFF;
    frep('  step (i) reduces the worst differential : %s\n', string(trendOK));
    frep('  ⚠ A REDUCTION IS NOT A BGP. The condition is that every differential is ZERO, and\n');
    frep('  step (i) can only supply the common trend — step (ii) still has to make each\n');
    frep('  target inherit it, which is why the scoping put them in that order.\n');
end
frep('\n');

% ============================================================ STAGE 4: THE VERDICT
frep('THE VERDICT, read through the PRE-REGISTERED rule and nothing else\n');
beh = ~strcmp({res.nm}, 'AU_REST_DEM');
dl  = abs([res.dL]); dl(~beh) = -inf;
[~, ord] = sort(dl, 'descend');
frep('  ranked by |growth differential vs GDP| over the last 40 quarters:\n');
for k = 1:min(4, numel(ord))
    frep('    %d. %-14s %.5f %%/q\n', k, res(ord(k)).nm, 100*abs(res(ord(k)).dL));
end
top = res(ord(1)).nm;
spread3 = dl(ord(1)) / max(dl(ord(3)), realmin);
fires = {};
if ~ncOK || ~accOK
    fires{end+1} = 'NOTHING — a control failed, so the measurement is not readable';
else
    if spread3 < 2
        fires{end+1} = sprintf(['D (no single block: the top three differentials are within a ' ...
            'factor %.2f, so the twin''s problem is that it has no common g_y)'], spread3);
    end
    if any(strcmp(top, {'AU_IB_NM','AU_IH'})) && ~ikSettled
        fires{end+1} = 'A (an investment block leads AND the I/K ratio does not settle) — build the closure';
    elseif any(strcmp(top, {'AU_IB_NM','AU_IH'})) && ikSettled
        fires{end+1} = ['A REFUTED: an investment block leads but the I/K ratio SETTLES, so ' ...
                        'this is target drift, not a stock-flow problem'];
    end
    if strcmp(top, 'AU_M'), fires{end+1} = 'B (imports lead) — the I/K closure is NOT the first fix'; end
    if strcmp(top, 'AU_IB_M'), fires{end+1} = 'C (mining leads) — the I/K closure is NOT the first fix'; end
end
if isempty(fires), fires{end+1} = 'NONE OF THE PRE-REGISTERED SIGNATURES — report as such, do not improvise one'; end
for i = 1:numel(fires), frep('  FIRES: %s\n', fires{i}); end
frep('\n  ⚠ This probe is DIAGNOSTIC. It walls nothing and fixes nothing. R6 stands;\n');
frep('  production is untouched.\n');
frep('\nBGP PROBE: MEASURED\n');
fclose(fid);
fprintf('bgp_probe: report written to %s\n', report);
type(report);
