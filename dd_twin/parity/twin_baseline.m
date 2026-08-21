function [init, innov0, exon, last] = twin_baseline(T, opts)
% twin_baseline — the common setup every parity exercise needs: invert the
% residuals on history, then build a no-shock forward baseline of T quarters in
% which the exogenous LEVEL variables are held at their terminal values and every
% residual is zero. An exercise then copies innov0, perturbs one column, and
% differences the two simulations.
%
% ⚠⚠⚠ OPTIONAL SECOND ARGUMENT `opts.trend` (DEFAULT TRUE since §1.-87; was FALSE
% §1.-81..86 — see the ruling note below), added at §1.-81 ITEM 3
% step (i). MEASURED by `probes/trend_probe.m`: holding every exogenous at its terminal
% value means the twin's projection carries **NO TREND GROWTH IN ANY EXOGENOUS DRIVER** —
% `AU_NSUP_L`, `AU_LSUP_L`, `AU_EFF_L` and `AU_WDR_L` all grow at EXACTLY 0.000e+00 on the
% projection against measured historical drifts of 0.447 / 0.380 / 0.316 / 1.064 %/q.
% So there is no population growth, no efficiency growth and no world demand growth in
% any forward baseline this function has ever produced, and "the twin has no balanced
% growth path" (§1.-72, §1.-81 verdict D) is UPSTREAM OF EVERY BLOCK: nothing pulls the
% blocks along a common trend because there is no trend in the projection to be pulled
% along.
%
% With `opts.trend = true` the genuine trend drivers are extrapolated at their OWN
% measured historical drift — DERIVED inside this function from the same history the
% inversion uses, never typed. They are log levels, so a linear extrapolation in the log
% is a constant growth rate.
%
% ⚠ `AU_UBAR` IS DELIBERATELY EXCLUDED and that is not an oversight. It is a RATE in pp,
% not a log level, and its historical drift is -0.0326 pp/q (real — Australian
% unemployment fell from ~11% to ~4% over the sample). Extrapolating that for 400
% quarters puts the NAIRU at -9%. A trend in a rate is not a growth rate.
% `AU_PCOM_L` is excluded because it is ENDOGENOUS (`consumption_joint.mod:503`) and
% already follows its own law.
%
% ⚠⚠ THE DEFAULT IS NOW TRUE — RULED BY THE PRINCIPAL AT §1.-87 (2026-08-22) and
% executed as its own session with the full battery re-run and the before/after
% published (`research/dd_twin_trend_flip_2026-08-22/`). The history of the default:
% built FALSE at §1.-81 (the trend-ON nominal spiral was the recorded blocker);
% blocker removed by §1.-84's step (ii) (d(Y_GAP) +0.00019 %/q, inflation acceleration
% +0.00006); flip memo `research/dd_twin_trend_default_2026-08-22/DECISION_MEMO.md`.
% `opts.trend = false` remains available and is the SENSITIVITY mode (the stationary
% baseline), no longer the default. §1.-78's one-change-at-a-time lesson is why the
% flip travelled through a checkpoint rather than a session side effect.
%
% Runs with CWD = dd_twin/model/ (the joint model's json lookups are CWD-relative).
% Every date is DERIVED: blocks arrive with different vintages (mining investment
% ends a quarter before the consumption panel) and a hardcoded terminal date would
% launch an experiment off a row of NaNs.
%
% Runs with CWD = dd_twin/model/ (the joint model's json lookups are CWD-relative).
% Every date is DERIVED: blocks arrive with different vintages (mining investment
% ends a quarter before the consumption panel) and a hardcoded terminal date would
% launch an experiment off a row of NaNs.

global M_ options_

root = fileparts(pwd);                                    % dd_twin/

% dynatol.f is an ABSOLUTE residual tolerance and the demand identity is written on
% cvm levels of order 1e5, so 1e-12 is below the double-precision floor there and the
% Newton cannot converge — see the long note in gates/pilot_gate.m (§1.-73). It only
% ever appeared to work while the model was recursive.
options_.dynatol.f = 1e-9;
options_.dynatol.x = 1e-12;
options_.simul.maxit = 200;

dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
dbase{'res_AU_HH_COR'} = [];
dbase{'res_AU_IB_M'}   = [];
dbase{'res_AU_IB_NM'}  = [];
dbase{'res_AU_IH'}     = [];
dbase{'res_AU_N'}      = [];
dbase{'res_AU_PQ'}     = [];
dbase{'res_AU_I10Y'}   = [];
dbase{'res_AU_S_GAP'}  = [];
dbase{'res_AU_W'}      = [];
dbase{'res_AU_X'}      = [];
dbase{'res_AU_M'}      = [];
dbase{'res_AU_G'}      = [];
dbase{'res_AU_U_GAP'}  = [];
dbase{'res_AU_KB'}     = [];   % §1.-76: the two capital accumulation identities
dbase{'res_AU_KH'}     = [];
dbase = equation.evaluate(dbase, {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'AU_I_GAP_LAG', ...
                                  'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
                                  'AU_IB_NM_TARGET', ...
                                  'pe_ih_o', 'pe_ih_igap', 'AU_IH_TARGET', ...
                                  'pac_expectation_pac_w', ...
                                  'pe_pq_o', 'pe_pq_piw', 'pe_pq_igap', 'AU_PQ_TARGET', ...
                                  'pe_x_o', 'pe_x_s', 'AU_X_TARGET', ...
                                  'pe_m_o', 'pe_m_s', 'pe_m_ygap', 'AU_M_TARGET', ...
                                  'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', 'pe_pq_ygap', ...
                                  'pac_expectation_pac_g', 'AU_U'});
dbase = dbase(dates('1994Q1'):dbase.dates(end));

mv   = intersect(dbase.name, [M_.endo_names; M_.exo_names]);
obs  = all(isfinite(dbase{mv{:}}.data), 2);
last     = dbase.dates(find(obs, 1, 'last'));
firstinv = max(dates('1995Q1'), dbase.dates(find(obs, 1, 'first')));

[dbase, info]     = checkdatabaseforinversion(dbase(firstinv:last), M_);
[residuals, ~]    = calibrateresiduals(dbase(firstinv+2:last), info, M_);

dbase_full = merge(dbase, residuals);
all_vars   = [setdiff(M_.exo_names, residuals.name); M_.endo_names];
dbase_mod  = dbase{all_vars{:}};

exon  = M_.exo_names;
Xterm = dbase_full{exon{:}};
X0    = repmat(Xterm(last).data, T, 1);
X0(:, startsWith(exon, 'res_')) = 0;

if nargin < 2, opts = struct(); end
if ~isfield(opts, 'trend'), opts.trend = true; end   % §1.-87 ruling: trend-ON default
if opts.trend
    % The genuine trend drivers, and only those. Each is a LOG LEVEL, so a linear
    % extrapolation in the log IS a constant growth rate. The drift is DERIVED from the
    % same history the inversion above uses — never typed, and never read from production.
    %
    % ⚠ `opts.eff_regime` (§1.-82 ITEM 2; DEFAULT 'terminal' — RULED at §1.-83,
    % principal-delegated "implement what you recommend" on the ITEM 2 measurement):
    % `AU_EFF_L` is the wp1044 Eq-7 BROKEN deterministic trend (breaks 2002Q2 / 2008Q3
    % + COVID level shifts), so its full-sample mean drift averages ACROSS the breaks
    % and describes no regime the economy was ever in; the projection extrapolates the
    % TERMINAL regime instead — the trailing constant-diff segment of the series' own
    % history (post-2008Q3, 0.1442 %/q), DERIVED never typed (the diff of a
    % deterministic broken trend is a step function, so the terminal segment is
    % bit-constant and the assertion below can be seen failing if the series ever
    % stops being one). A DISCLOSED CALIBRATION, and the cost is disclosed with it:
    % the twin's implied trend growth moves BELOW production's g_y = 0.75 (measured
    % side by side in probes/eff_regime_probe_report.txt and
    % research/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_item2.md — GDP-ON
    % 0.636 vs 0.779, worst differential 0.373 vs 0.248, finer T_valid Q183 vs Q73).
    % 'full' is kept as an option for sensitivity, not as a shipped path. The option
    % is INERT unless opts.trend is true.
    effreg = 'terminal';
    if isfield(opts, 'eff_regime')
        effreg = opts.eff_regime;
        assert(any(strcmp(effreg, {'full', 'terminal'})), ...
               'twin_baseline: opts.eff_regime must be ''full'' or ''terminal''');
    end
    % ⚠ `opts.wdr_window` (§1.-83 STAGE 3; DEFAULT 'half2' — RULED §1.-84 under the
    % session delegation "read and implement", disclosed as delegated in
    % research/dd_twin_step_ii_2026-08-21/DECISION_RULE.md and one line to flip):
    % `AU_WDR_L`'s history carries a world-trade regime change its halves measure at
    % ~2× (full 1.092 vs trailing-half ~0.758 %/q), and unlike `AU_EFF_L` it has NO
    % declared break structure — so no terminal segment is derivable and ANY window is
    % a NAKED CALIBRATION, this one included. The projection extrapolates the TRAILING
    % HALF of the per-series history (derived below, never typed): the full-sample
    % mean asserts the pre-GFC trade boom recurs forever, and §1.-83 measured that
    % two thirds of the trend-ON output-gap drift — and with it the nominal spiral —
    % was that assertion (d(Y_GAP) +0.118 → +0.040, d(S_GAP) −19.8 → −7.2). COST
    % DISCLOSED: trend-ON GDP growth falls to ~0.564 %/q, further below production's
    % g_y = 0.75 (a comparator, never a wall). 'full' is kept for sensitivity, not as
    % a shipped path. The option is INERT unless opts.trend is true.
    % ⚠ `'bgp'` (§1.-84 step 1, superseding the window question for the DEFAULT):
    % production IMPOSES `g_world = g_y` (`au_pac.mod:1198` — "world-demand /
    % non-resource-export drift = BGP"; `dln_wdr = g_world + eps_wdr`, `:2956`, so
    % history's faster world-trade growth rides SHOCKS — §1.-82's pcom device). Under
    % 'bgp' the projection's AU_WDR_L carries the twin's OWN derived common rate
    % g_y* = g_EFF(effreg) + g_LSUP — the restriction is production's and cited, the
    % RATE is derived in-function, never typed. DISCLOSED IMPOSITION: the export
    % share stops drifting BY CONSTRUCTION, which is what a BGP requires and exactly
    % what a world-trade forecast is not. 'half2'/'full' are the measured-history
    % sensitivity modes (trade_drift_probe STAGE 3 is the standing record).
    % DEFAULT 'bgp': flipped on the PRE-REGISTERED rule in DECISION_RULE_step1.md
    % after ygap_carrier_probe read green (2026-08-21 18:52 — C0 exact 0; under
    % (bgp,bgp) d(AU_Y_GAP) = +0.00019 %/q, worst component differential 0.0003,
    % inflation acceleration 0.00006 — the projection's first common trend).
    wdrwin = 'bgp';
    if isfield(opts, 'wdr_window')
        wdrwin = opts.wdr_window;
        assert(any(strcmp(wdrwin, {'full', 'half2', 'bgp'})), ...
               'twin_baseline: opts.wdr_window must be ''full'', ''half2'' or ''bgp''');
    end
    % ⚠ `opts.rest_growth` (§1.-84 step 1): AU_REST_DEM is a raw cvm LEVEL in the GDP
    % identity with no block behind it; held FLAT its share decays toward zero and it
    % drags actual GDP below potential forever — the OFFSETTING common-trend violator
    % (measured contribution ≈ −0.017 %/q, ygap_carrier_probe STAGE 1). Under 'bgp'
    % it grows GEOMETRICALLY at the same g_y* (a raw level, so constant growth is
    % exp(g), not the log-level linear extrapolation the TRENDS loop applies).
    % 'flat' preserved for sensitivity. INERT unless opts.trend is true.
    % DEFAULT 'bgp': flipped with wdr_window on the same pre-registered rule.
    restg = 'bgp';
    if isfield(opts, 'rest_growth')
        restg = opts.rest_growth;
        assert(any(strcmp(restg, {'flat', 'bgp'})), ...
               'twin_baseline: opts.rest_growth must be ''flat'' or ''bgp''');
    end
    gder = struct();                       % per-series derived drifts, in loop order
    TRENDS = {'AU_NSUP_L', 'AU_LSUP_L', 'AU_EFF_L', 'AU_WDR_L'};
    for k = 1:numel(TRENDS)
        j = find(strcmp(exon, TRENDS{k}), 1);
        assert(~isempty(j), 'twin_baseline: %s is not an exogenous of the joint model', TRENDS{k});
        h = dbase_full{TRENDS{k}}.data;
        h = h(isfinite(h));
        assert(numel(h) > 8, 'twin_baseline: %s has too little history to derive a drift', TRENDS{k});
        g = mean(diff(h));
        if strcmp(TRENDS{k}, 'AU_EFF_L') && strcmp(effreg, 'terminal')
            d1 = diff(h);
            gT = d1(end);
            ibad = find(abs(d1 - gT) > 1e-10, 1, 'last');
            if isempty(ibad), runlen = numel(d1); else, runlen = numel(d1) - ibad; end
            assert(runlen >= 8, ['twin_baseline: AU_EFF_L''s trailing diff is constant for ' ...
                   'only %d quarters — it is no longer a deterministic broken trend and the ' ...
                   'terminal-regime derivation does not apply'], runlen);
            g = gT;
        end
        if strcmp(TRENDS{k}, 'AU_WDR_L')
            switch wdrwin
                case 'half2'
                    % The trailing half of the SAME per-series history `h` above — the
                    % probe's STAGE 3 formed this via an init-window ratio and disclosed
                    % a 2.775e-04/q impurity; deriving it here removes it.
                    h2 = h(floor(end/2):end);
                    assert(numel(h2) > 8, 'twin_baseline: AU_WDR_L''s trailing half is too short to derive a drift');
                    g = mean(diff(h2));
                case 'bgp'
                    % g_y* = g_EFF(effreg) + g_LSUP, both ALREADY DERIVED above in this
                    % loop (order asserted): production's g_world = g_y restriction on
                    % the twin's own derived rate.
                    assert(isfield(gder, 'AU_EFF_L') && isfield(gder, 'AU_LSUP_L'), ...
                           'twin_baseline: AU_WDR_L must be derived after AU_EFF_L and AU_LSUP_L');
                    g = gder.AU_EFF_L + gder.AU_LSUP_L;
            end
        end
        gder.(TRENDS{k}) = g;
        X0(:, j) = Xterm(last).data(j) + g * (1:T)';
    end
    if strcmp(restg, 'bgp')
        j = find(strcmp(exon, 'AU_REST_DEM'), 1);
        assert(~isempty(j), 'twin_baseline: AU_REST_DEM is not an exogenous of the joint model');
        lvl = Xterm(last).data(j);
        assert(isfinite(lvl) && lvl > 0, 'twin_baseline: AU_REST_DEM terminal level must be positive to grow geometrically');
        X0(:, j) = lvl * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)');
    end
end

innov0 = dseries(X0, last+1, exon);

init = dbase_mod(firstobservedperiod(dbase_mod):last);
end
