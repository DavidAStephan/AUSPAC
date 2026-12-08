function [init, innov0, exon, last, desc] = auspac_baseline(T, opts)
%
% ⚠⚠ FIFTH OUTPUT `desc` (§1.-119), PURELY ADDITIVE — every existing four-output call site is
% untouched. It returns the options THIS CALL ACTUALLY RESOLVED (`res_carry`, `res_window`,
% `res_decay`, `trend`, `eff_regime`, `rest_g`), so a report can describe the baseline it ran
% instead of typing one. THE REASON IT EXISTS: `monetary_irf.m` and `cutover_package.m` each
% printed "all residuals zero except the shock" — true from §1.-72, FALSE from §1.-118, when
% `res_carry` = 'hosts' became the default eighty lines below a comment still reading
% `DEFAULT 'none'`. Both reports kept saying it because the convention is INERT for an exercise
% that differences two simulations, so no number moved and no wall fired. A typed description of
% a default is a claim nothing collects on; a returned one cannot go stale.
% auspac_baseline — the common setup every parity exercise needs: invert the
% residuals on history, then build a no-shock forward baseline of T quarters in
% which the exogenous LEVEL variables are held at their terminal values and every
% residual is zero. An exercise then copies innov0, perturbs one column, and
% differences the two simulations.
%
% ⚠⚠⚠ OPTIONAL SECOND ARGUMENT `opts.trend` (DEFAULT TRUE since §1.-87; was FALSE
% §1.-81..86 — see the ruling note below), added at §1.-81 ITEM 3
% step (i). MEASURED by `probes/trend_probe.m`: holding every exogenous at its terminal
% value means AUSPAC's projection carries **NO TREND GROWTH IN ANY EXOGENOUS DRIVER** —
% `AU_NSUP_L`, `AU_LSUP_L`, `AU_EFF_L` and `AU_WDR_L` all grow at EXACTLY 0.000e+00 on the
% projection against measured historical drifts of 0.447 / 0.380 / 0.316 / 1.064 %/q.
% So there is no population growth, no efficiency growth and no world demand growth in
% any forward baseline this function has ever produced, and "AUSPAC has no balanced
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
% published (`research/model_build/dd_twin_port/dd_twin_trend_flip_2026-08-22/`). The history of the default:
% built FALSE at §1.-81 (the trend-ON nominal spiral was the recorded blocker);
% blocker removed by §1.-84's step (ii) (d(Y_GAP) +0.00019 %/q, inflation acceleration
% +0.00006); flip memo `research/model_build/dd_twin_port/dd_twin_trend_default_2026-08-22/DECISION_MEMO.md`.
% `opts.trend = false` remains available and is the SENSITIVITY mode (the stationary
% baseline), no longer the default. §1.-78's one-change-at-a-time lesson is why the
% flip travelled through a checkpoint rather than a session side effect.
%
% Runs with CWD = auspac/model/ (the joint model's json lookups are CWD-relative).
% Every date is DERIVED: blocks arrive with different vintages (mining investment
% ends a quarter before the consumption panel) and a hardcoded terminal date would
% launch an experiment off a row of NaNs.
%
% Runs with CWD = auspac/model/ (the joint model's json lookups are CWD-relative).
% Every date is DERIVED: blocks arrive with different vintages (mining investment
% ends a quarter before the consumption panel) and a hardcoded terminal date would
% launch an experiment off a row of NaNs.

global M_ options_

root = fileparts(pwd);                                    % auspac/

% ⭐ ROW N1.0b / R69 (register §1.-465): `blocks/` ON THE PATH, ONCE, HERE — NOT AT THE CALL SITES.
% The R69 guard below calls `auspac_bgp_rate`, which lives in auspac/blocks/. Only `run_pilot` adds
% that folder; every other launcher of this function (run_lr_probe, pf_exhibit_setup, monetary_irf,
% the gates) lists the folders IT needs, so the guard aborted with "Undefined function
% 'auspac_bgp_rate'" the first time the probe ran. ⛔ Fixing that by adding a line to each launcher is
% the move CLAUDE.md names as wrong — it multiplies the call sites and the next launcher forgets.
% Self-locating from THIS file, so it survives a move and fixes every caller at once.
if isempty(which('auspac_bgp_rate'))
    addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'blocks'));
end
assert(~isempty(which('auspac_bgp_rate')), ...
       'auspac_baseline: auspac_bgp_rate is not on the path and auspac/blocks/ does not supply it');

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
dbase{'res_AU_L_MKT'}  = [];   % ROW IG5: the market host's residual
dbase{'res_AU_PQ_NM'}     = [];
% ⭑⭑⭑ PQ1: the CPI law's residual. It MUST be deleted here or calibrateresiduals never solves
% for it, and the joint model launches with a CPI that does not fit its own history -- on a
% variable AU_PIBAR, AU_PI_GAP and therefore the policy rule all read.
dbase{'res_AU_PQ_C'}   = [];
dbase{'res_AU_I10Y'}   = [];
dbase{'res_AU_S_GAP'}  = [];
dbase{'res_AU_W'}      = [];
dbase{'res_AU_X_NR'}   = [];   % ROW IG3 (register 1.-545): the split's two host residuals
dbase{'res_AU_X_RES'}  = [];
dbase{'res_AU_X_AG'}   = [];   % ROW FS3 (R414, register §1.-1136): the farm export host's residual, solved by the inversion
dbase{'res_AU_M'}      = [];
dbase{'res_AU_G'}      = [];
dbase{'res_AU_U_GAP'}  = [];
dbase{'res_AU_KB'}     = [];   % §1.-76: the two capital accumulation identities
dbase{'res_AU_KH'}     = [];
dbase{'res_AU_HD_GAP'} = [];   % §1.-96: the scarcity-gap identity
% §1.-91: the evaluate list is FACTORED — auspac/pe_eval_names.m is the one copy
% (pilot_gate.m reads the same function). Extend THAT list when a block gains a
% pac_target_info component; the §1.-90 attempt died at calibrateresiduals because
% the hardcoded copies did not track the component set.
dbase = equation.evaluate(dbase, pe_eval_names());
dbase = dbase(dates('1994Q1'):dbase.dates(end));

% ⭐⭐⭐ ROW N1.0b / R69 (register §1.-465): THE TREND DRIFTS ARE DERIVED FROM **THIS** DBASE, NOT
% FROM `dbase_full`. Measured 2026-09-19: `:107` below re-binds `dbase` to the inversion window and
% `:110` merges the residuals, which start at `firstinv+2`, so `dbase_full` begins 1996Q4 — and the
% projection was deriving every trend drift THERE. `AU_LSUP_L` reads 0.377618 %/q on this slice and
% 0.381016 on that one, so AUSPAC's BGP was 0.556016 while `auspac_bgp_rate` (the build-time source
% the block builders use) returned 0.552618. ⛔ A TREND'S DRIFT MUST NOT DEPEND ON WHEN THE
% RESIDUALS BEGIN. Deriving here makes build time and baseline time the same number by
% construction, which is what R69's "DERIVE, NEVER TYPE" actually requires — and the assert after
% the derivation loop below checks it rather than assuming it.
% DIAGNOSIS ONLY (row N4.1, 2026-09-22): a hand-edited SCRATCH copy of the joint model (r0_supply_diag's R0D_MOD) may declare a state the pipeline never
% built a history for. AUSPAC_SCRATCH_ZERO_FILL=1 starts such a state at ZERO on the whole sample; without the variable this function is unchanged.
if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')
    zf = setdiff(M_.endo_names(1:M_.orig_endo_nbr), dbase.name);
    for kz = 1:numel(zf), dbase.(zf{kz}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), zf{kz}); fprintf('auspac_baseline: SCRATCH zero-fill %s\n', zf{kz}); end
end
dbase_trend = dbase;

mv   = intersect(dbase.name, [M_.endo_names; M_.exo_names]);
obs  = all(isfinite(dbase{mv{:}}.data), 2);
last     = dbase.dates(find(obs, 1, 'last'));
% FORECAST EVALUATION T0/T1 ONLY (register §1.-715): AUSPAC_LAUNCH=<YYYYQn> launches at an EARLIER observed quarter of THIS dbase. The
% inversion, the rebase windows and every launch value then stop at it; dbase_trend (the AU_EFF_L / AU_LSUP_L drifts, R69) keeps the
% whole history on purpose -- those tiers hold today's trends, which is what makes them diagnostics. Unset = unchanged.
envl = strtrim(getenv('AUSPAC_LAUNCH'));
if ~isempty(envl)
    ql = dates(envl); assert(ql <= last && obs(dbase.dates == ql), 'auspac_baseline: AUSPAC_LAUNCH=%s is not an observed quarter on or before %s', envl, char(last));
    last = ql; fprintf('auspac_baseline: AUSPAC_LAUNCH -- launch moved to %s (trend drifts still from the whole dbase)\n', envl);
end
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

% ⚠⚠ `opts.res_carry` / `opts.res_decay` (§1.-105, rule DECISION_RULE_H.md). **DEFAULT 'rebase' SINCE ROW N1.12 (§1.-492, ratified R74)**.
% [superseded 2026-09-21] the default was 'hosts' from §1.-118 to §1.-492 — see the ruling note at the foot of this block, which is where the history
% lives. [superseded] this line read "DEFAULT 'none', and with the default this function is
% BIT-IDENTICAL to what it was before the option existed" from §1.-105 to §1.-118; it was left
% standing by the flip and corrected at §1.-119, eighty lines above the assignment it contradicted.
%
% WHAT THE OPTION IS FOR, and it is a measurement, not a preference. `target_level_probe`
% measured each block's error-correction gap AT THE LAUNCH QUARTER — target minus log(actual),
% which IS that block's target-equation residual — and they are not small: mining +0.7108 (its
% target sits at 2.04x actual mining investment), imports -0.2439, ib_nm -0.2293, government
% -0.1949, dwelling +0.1336, exports +0.1242, consumption +0.0370. Zeroing those residuals from
% Q1 does not hold the economy where the data left it; it TELEPORTS every target to its fitted
% value and the projection is then the model walking to its own internal fixed point. Shifting
% the seven target CONSTANTS by minus those launch gaps takes the projection's mean AU_Y_GAP
% from +0.06330 to +0.01235 — so roughly four fifths of the §1.-103 "+6 % boom" is LAUNCH
% DISEQUILIBRIUM, not model dynamics.
%
% ⚠ THIS IS A BASELINE-CONSTRUCTION CHOICE AND IT OVERRIDES NO ESTIMATE. That is exactly what
% distinguishes it from FINDINGS_D's option B-a, which proposed moving the estimated constants
% themselves.
%   'none'    every residual zero from Q1 — the SENSITIVITY mode. [superseded] it was the
%             default and the shipped convention from §1.-105 to §1.-117.
%   'targets' the O-target residuals (res_*_O and res_AU_HH_OCOR) carried from their terminal
%             value; every other residual still zero
%   'hosts_real'  the PAC host residuals EXCLUDING the nominal pair `res_AU_W` and `res_AU_PQ_NM`
%             (§1.-109, rule DECISION_RULE_P7.md). ⚠ IT IS A WORKAROUND FOR AN UNPAID DEBT, NOT A
%             PAYMENT OF ONE. PASS 6 measured that under the full 'hosts' carry the PF residual
%             blows up on `AU_W_O` @Q397-400 and `AU_PQ_O` @Q400 — the WAGE-PRICE LOOP, at the end
%             of a 400-quarter horizon — with |R| rising 5.5e4x while the scale moves 1.9x, so it
%             is conditioning and not a normalisation artefact. That loop carries **D3, the
%             disclosed nominal-level unit root**: wages are homogeneous in prices and prices in
%             wages, and nothing pins the nominal LEVEL. Carrying `res_AU_W`/`res_AU_PQ_NM` FOREVER
%             injects a permanent nominal drift into a system with no nominal anchor.
%   'hosts'   the PAC HOST residuals carried instead. ⚠ THIS IS THE ONE THE ARITHMETIC POINTS
%             AT and the distinction is not cosmetic: each O-target series on the database is
%             the FITTED value of its own target regression, so `calibrateresiduals` returns
%             res_*_O ~ 0 and carrying it buys nothing. The launch disequilibrium is absorbed
%             in HISTORY by the host residual — a target sitting above actual shows up as a
%             persistently negative res_AU_* in the host — so the host residual is where it
%             lives. Which of these actually closes the level is MEASURED, not assumed.
%   'all'     every residual carried from its terminal value
% ⭑⭑⭑ `opts.res_decay` — **DEFAULT 1.0, AND RULED EXPLICITLY BY THE PRINCIPAL ON 2026-08-23**
% (§1.-120; memo research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md §5). It applies
% geometrically: a carried residual enters quarter k at `carried * res_decay^k`, so
% `res_decay < 1` reads the launch disequilibrium as something the economy CLOSES rather than
% something it keeps forever. ⚠ IT WAS 1.0 BY DEFAULT AND NOT BY DECISION from §1.-105 to
% §1.-119 — rule H's decay legs H4/H5 (0.99 / 0.95) were MEASURED at §1.-105 and never put to
% anyone. A default that has never been ruled is the §1.-105 pattern, and this chain spent
% THIRTEEN passes on the last one.
% THE RULING, and it is an ECONOMIC judgement rather than a fit statistic: 1.0 says the launch
% gap is a STANDING feature of the economy the model does not represent, so a forward exercise
% should keep it. That is the conservative choice for a LEVEL exhibit and it is what WALL T7
% passes on.
% ⚠ NAMED AND UNMEASURED, recorded so it is a debt and not a shrug: the model's own
% error-correction terms assert the economy DOES close these gaps, which argues the carry should
% decay at EACH BLOCK'S OWN EC SPEED rather than at any chosen constant. Nothing has measured
% that variant. H4/H5's constant-decay legs are NOT it — they impose one rate on ten blocks
% whose measured EC speeds run 0.0284 (AU_G) to 0.0790 (AU_IH).
% ⚠⚠ AND CAVEAT 3 SURVIVES EITHER WAY: the convention hard-codes a fitted mis-specification into
% every forward exercise. Decay bounds how long it is carried; it does not remove it.
%
% ⚠ `opts.res_window` (**DEFAULT 12 SINCE §1.-118**; `res_window = 1` is the terminal value
% alone. [superseded] the default was 1 from §1.-105 to §1.-117, where this line read
% "so the option is bit-identical when unused" — corrected at §1.-119).
% A TERMINAL RESIDUAL IS ONE DRAW, and shipping a default off one quarter is the
% fragility this repo calls its dominant failure mode — rule H disclosed the weakness and rule K
% pays it. With `res_window = W` the carried value is the TRAILING W-QUARTER MEAN of that
% residual, which is the block's standing disequilibrium rather than its last realisation.
%
% ⚠ THE COST, DISCLOSED: a carried residual hard-codes a fitted mis-specification into every
% forward exercise. It is inert for any exercise that DIFFERENCES two simulations (parity 1, the
% shock IRFs — the residual cancels), and decisive only for the LEVEL, which is the one thing
% WALL T7 reads. Do not read a change in T7 under this option as a change in the model.
% [superseded] §1.-107..§1.-117 — kept because it is the record of the second of three kills,
% and because §1.-114 VOIDED its LEG B measurement (4.417e-16 under §1.-112's TOL_REL re-pin).
% It read: "THE DEFAULT IS 'none', AND IT IS THERE BY A SECOND KILL" — §1.-107 PASS 4, rule
% DECISION_RULE_N.md clause 7. The flip to 'hosts'/res_window = 12 was re-attempted after rules L
% and M corrected §1.-106's mis-attribution, and the re-attempt fixed what §1.-106 broke: the
% pinned trend-OFF leg was pinned (pf_phase2_probe.m:128) and its staged-attribution rows came out
% BIT-IDENTICAL to the pre-flip record. WALL T7 read -0.00507 (PASS), parity 2 and the cutover
% package ALL WALLS PASS, PILOT GATE ALL PASS, PF phase-0 PASS, PF E2/E3 ALL WALLS PASS, and PF
% LEG C actually IMPROVED (1.177e-04 -> 7.539e-05).
% ⚠ IT WAS KILLED ON **LEG B**, the PF SOLUTION-ACCURACY wall: the stacked Newton converges to a
% relative residual of 5.153e-10 against a 1e-10 correctness wall (absolute 3.607e-09 against a
% derived 2.582e-08 — the ABSOLUTE test passes; only the RELATIVE one fails, in 4 iterations).
% That is the §1.-95 distinction doing its job: dynatol.f is a STOPPING rule and d.relres is the
% CORRECTNESS test, and under the carried residuals the solve stops before correctness is reached.
% Whether a tighter STOPPING rule closes it is measured separately (probes/pf_legb_tol_probe.m) and
% is NOT assumed here.
% [superseded] "`opts.res_carry = 'hosts'` remains available and is what every level exhibit
% should pass explicitly until the ship question is settled" — the ship question WAS settled, by
% the principal, at §1.-118; 'hosts' is no longer something a caller passes, it is the default.
% ⭑⭑⭑ THE DEFAULT IS 'hosts' SINCE §1.-118 (rule DECISION_RULE_P23.md), EXECUTING THE PRINCIPAL'S
% DECISION_RULE_H.md CLAUSE 1 RULING of 2026-08-23 — course (a), reserved at §1.-105 before the
% answer was known and honoured by ten passes.
% [superseded] the default was 'none' from §1.-105 to §1.-117, held there by THREE kills, and all
% three are accounted for by measurement rather than argument: §1.-106's was MIS-ATTRIBUTED (rules
% L/M -- the live PF path DOES take the convention; what broke was pf_phase2_probe's unpinned
% trend-OFF leg, now pinned at :135); §1.-107's was LEG B, VOID on the current harness (§1.-114
% measured 4.417e-16 under §1.-112's TOL_REL re-pin); and §1.-115's K5 was the SHOCKED solves
% stalling against an INFINITY-NORM stopping rule while their relres was 1.346e-11, INSIDE the
% 1e-10 correctness wall -- §1.-95's debt, PAID at §1.-117 by the per-equation rule on the ramp.
% ⚠ THE CAVEAT THAT TRAVELS WITH IT (§1.-114(6)): the passing point is NOT robust. Legs C and D of
% pf_legb_probe are small perturbations of it -- a PESTAR derived at 2T = 520, or at T = 200.
% [superseded] "and NEITHER CONVERGES. The shipped configuration works; the neighbourhood is thin"
% -- true from §1.-114 to §1.-120, measured under the INFINITY-NORM stopping rule.
% ⭑⭑ THE CAVEAT IS HALVED BY MEASUREMENT AT §1.-121, NOT RETIRED. `pf_legb_probe`'s two
% perturbations were re-measured under the per-equation rule §1.-117 adopted on the ramped path:
%   LEG C (a `PESTAR` derived at 2T = 520 instead of 400) NOW CONVERGES — ok=false/201 iterations/
%     1.143e-11 becomes ok=true/4 iterations/4.635e-16, with absres/dynatol.f = 0.141, i.e. Newton
%     OVERSHOT its wall and landed at its own floor. Its old failure WAS a stopping-rule failure
%     (ratio 1.098, wall-bound) and the per-equation rule is the right medicine for exactly that.
%   LEG D (LEG B against ITS OWN fixed point at T = 200) DOES NOT — bit-identical to the §1.-114
%     record in every field (false / 201 / 2.534e-09 / 6.293e-09 / 4.322e-11 / AU_HH_OCOR_L @Q200).
%     Its ratio is 2.483: the residual never got UNDER the stopping wall at all, so it is not a
%     solve stopping early but one failing to descend within `outer_max`. A different object, and
%     §1.-115's lesson is why the two were never predicted to move together.
% SO: the shipped configuration works, ONE named neighbour now works, and the per-run
% fixed-point route at T = 200 still does not. Rules DECISION_RULE_P26/P27.md.
res_carry = 'rebase';
% ⚖⭐⭐⭐ ROW N1.6d (2026-09-21, register §1.-492; PROVISIONAL, principal-visible): THE DEFAULT IS NOW 'rebase', THE CLOSED BASELINE.
% [superseded] 'hosts' (ruled §1.-118/§1.-120, DECISION_RULE_H), still available as AUSPAC_RES_CARRY=hosts / opts.res_carry='hosts'.
% THE PRINCIPAL'S DIRECTION, 2026-09-20/21: two properties must hold -- the unconditional solve closes gaps, and a permanent productivity
% shock functions properly in every regime -- "in both cases". MEASURED, they are COUPLED: a labour market that responds to demand
% (production's own employment target, au_pac.mod:2199) cannot sit on a baseline that holds a -4.7 % demand gap FOR EVER -- with the
% demand leg wired in, 'hosts' parks the u-gap at +2.16 pp and the policy rate at -5.4 pp (annual). 'hosts' carries host RESIDUALS, which
% park a level at target + r/ecm -- unrelated to today's ratio -- and carries them on the cyclical hosts too (its u-gap -0.98 pp, FX gap +33 %).
% 'rebase' re-bases each real demand TARGET at its launch-window distance, removes the launch output gap uniformly, carries NOTHING on the
% cyclical/nominal hosts, and takes two steady-state-consistency scalars CALIBRATED so the no-shock solve ENDS at zero gaps.
% ⭐ AUSPAC_RES_CARRY (2026-09-18, the principal's minimal check): a DIAGNOSTIC override, read HERE so every
% caller -- R0, HY, and pf_exhibit_setup's MCE baseline (which calls auspac_baseline(2*T) "at WHATEVER
% auspac_baseline's defaults now are") -- picks it up without threading opts through call sites. UNSET =>
% the default above ('rebase' since ROW N1.6d; [superseded] 'hosts', RV1.7). Set to 'none' => the pure-model sensitivity that
% FORECASTING_MODE.md names, which is what separates "the parked baseline gaps are add-factors BY
% CONSTRUCTION" from "the model does not close".
% ⚠ AN EXPLICIT opts.res_carry STILL WINS: a caller that ASKED for a convention must never be silently
% overridden by the environment. That is why this sits ABOVE the isfield branch, not below it.
envrc = getenv('AUSPAC_RES_CARRY');
if ~isempty(envrc), res_carry = envrc; end
if isfield(opts, 'res_carry')
    res_carry = opts.res_carry;
    assert(any(strcmp(res_carry, {'none', 'targets', 'hosts', 'hosts_real', 'all', 'rebase'})), ...
           'auspac_baseline: opts.res_carry must be ''none'', ''targets'', ''hosts'', ''hosts_real'', ''all'' or ''rebase''');
end
assert(any(strcmp(res_carry, {'none', 'targets', 'hosts', 'hosts_real', 'all', 'rebase'})), ...
       'auspac_baseline: res_carry (incl. AUSPAC_RES_CARRY) must be ''none'', ''targets'', ''hosts'', ''hosts_real'', ''all'' or ''rebase''; got ''%s''', res_carry);
res_decay = 1.0;
% ⭐ AUSPAC_RES_DECAY (2026-09-18, the principal in session: "decay add factors to zero if u need them
% for the solve"). Read HERE for the same reason as AUSPAC_RES_CARRY above -- every caller, including
% pf_exhibit_setup's MCE baseline, picks it up with no call-site edit; an explicit opts.res_decay wins.
% ⚠ THE DEFAULT 1.0 IS ITSELF A PRINCIPAL RULING (§1.-120, 2026-08-23). This override exists because
% res_carry='none' will not solve at all in the forward regimes (ROW N1.5: pf_exhibit_setup's terminal
% seed does not converge), so decaying the add-factors is the only route to a long run that is the PURE
% MODEL while the LAUNCH is still data-consistent and inside the solver's basin.
envrd = getenv('AUSPAC_RES_DECAY');
if ~isempty(envrd), res_decay = str2double(envrd); end
if isfield(opts, 'res_decay')
    res_decay = opts.res_decay;
    assert(isscalar(res_decay) && isfinite(res_decay) && res_decay >= 0 && res_decay <= 1, ...
           'auspac_baseline: opts.res_decay must be a scalar in [0, 1]');
end
assert(isscalar(res_decay) && isfinite(res_decay) && res_decay >= 0 && res_decay <= 1, ...
       'auspac_baseline: res_decay (incl. AUSPAC_RES_DECAY) must be a scalar in [0, 1]; got %g', res_decay);
% ⚠ 12 IS CHOSEN BY A RULE FIXED BEFORE ITS RUN (§1.-106 step A, rule DECISION_RULE_K.md): the
% LARGEST trailing window that passes WALL T7, not the one with the smallest |mean|. Measured ladder
% (res_window_probe_report.txt §1, res_carry = 'hosts', res_decay = 1.0): window 1 -> T7 -0.00749,
% 4 -> -0.01174 (FAILS), 8 -> -0.00653, 12 -> -0.00507.
% [superseded] the default was 1 from §1.-105 to §1.-117. Carrying one quarter's realisation is the
% one-draw fragility rule H disclosed as its own weakness; a 12-quarter trailing mean is the block's
% STANDING disequilibrium, and max|carried| falls 4.967e-02 -> 2.516e-02 with it.
res_window = 12;
if isfield(opts, 'res_window')
    res_window = opts.res_window;
    assert(isscalar(res_window) && res_window == round(res_window) && res_window >= 1, ...
           'auspac_baseline: opts.res_window must be a positive integer number of quarters');
end
% ⭐⭐⭐ ROW N1.6b (2026-09-20): res_carry = 'rebase' -- THE LAUNCH-REBASED BASELINE. OPT-IN ONLY; every other mode is untouched.
% MEASURED NEED (auspac/probes/r0_supply_diag.m §1c, R0, pure model 'none'): the target constants are 1995-2026 SAMPLE MEANS of
% ratios that TRENDED over the sample, so the pure model's steady state is the AVERAGE economy of those thirty years, not today's --
% from launch, mining investment moves +54 %, non-mining investment -26 %, government -16 %, exports +15 %, imports -20 % relative to
% potential, and the +2 % parked output gap is only the NET of those swings. 'hosts' (the ruled default) carries the host RESIDUAL,
% which parks a level at target + r/ecm -- unrelated to today's ratio -- and carries it on the CYCLICAL hosts too (N, W, PQ), which
% is why its u-gap parks at -0.98 pp and its FX gap at +36 %. NEITHER convention lets the gaps CLOSE around today's economy.
% 'rebase' holds each REAL DEMAND component at its launch-window mean distance D_j from its own target -- the add-factor that does
% it is ecm_j * D_j, since the host reads ecm_j*(T(-1) - log X(-1)) -- and carries NOTHING on the cyclical/nominal hosts, so the
% labour market, prices, the policy rate and the exchange rate are the PURE model and must close on their own.
nmshift = 0;   % ROW N1.6b: set inside the rebase block, applied to init at the end of the function
tgtshift = cell(0, 2);   % ROW BL1b (register 1.-570): each 'T' target's launch STATE shift, applied to init at the end (the pqshift pattern)
ntshift = 0;   % R184 (row IR6.2): the employment target's launch-state shift under AUSPAC_REBASE_NTGT_DECAY (ON by default, rho 0.9; =0 disables)
mup = 0;       % ROW IG2 (register 1.-539): MUP, the market-potential steady-state scalar -- READ inside the rebase block, applied with the AU_SD block below
if strcmp(res_carry, 'rebase')
    % {residual, host, target, mode, ecm/const}. mode 'T': the add-factor sits on the TARGET's own residual and equals D_j, so EVERY
    % reader of the target sees the structural level (AU_TB_GAP is DEFINED from AU_X_GAP and AU_M_O - log(AU_M): a HOST add-factor
    % left both parked, the trade gap -3.9, NFA running away and the FX gap at +18 % -- measured, first draft of this mode).
    % mode 'H': no target residual exists (AU_IG), so the host carries ecm*D, since it reads ecm*(T(-1) - log X(-1)).
    RB = {'res_AU_HH_OCOR','AU_HH_COR','AU_HH_TARGET',   'T','',''; ...
          'res_AU_IB_M_O', 'AU_IB_M',  'AU_IB_M_O',      'T','',''; ...
          'res_AU_IB_NM_O','AU_IB_NM', 'AU_IB_NM_TARGET','T','',''; ...
          'res_AU_IH_O',   'AU_IH',    'AU_IH_TARGET',   'T','',''; ...
          'res_AU_X_NR_O', 'AU_X_NR',  'AU_X_NR_O',      'T','',''; ...   % ROW IG3: NON-RESOURCE only -- the resource target must carry NO add-factor
          'res_AU_X_AG_O', 'AU_X_AG',  'AU_X_AG_O',      'T','',''; ...   % ROW FS3 (R414, register §1.-1136): the farm export share at launch (no buffer reads this target)
          'res_AU_M_O',    'AU_M',     'AU_M_O',         'T','',''; ...
          'res_AU_G_O',    'AU_G',     'AU_G_O',         'T','',''; ...
          'res_AU_IG',     'AU_IG',    'AU_QN_G_TARGET', 'H','au_b_ig','au_ig_tar_const'};
    % AUSPAC_REBASE_WINDOW (default = res_window, 12 q): the window the distance is averaged over. MEASURED: at 12 q the components still
    % migrate after rebasing (non-mining investment -12.6 %, dwellings -11 %) because both ROSE through the window, so its mean sits
    % well below the launch quarter. A short window holds today's composition; a long one averages the cycle. It is a CHOICE, printed.
    rbw = res_window; if ~isempty(getenv('AUSPAC_REBASE_WINDOW')), rbw = str2double(getenv('AUSPAC_REBASE_WINDOW')); end
    assert(isscalar(rbw) && rbw == round(rbw) && rbw >= 1, 'auspac_baseline rebase: AUSPAC_REBASE_WINDOW must be a positive integer');
    wfirst = last - (rbw - 1);
    % AUSPAC_REBASE_YGAP=1: remove the launch-window mean OUTPUT GAP from every real demand target UNIFORMLY, so the rebased targets sum
    % to POTENTIAL rather than to launch GDP. Without it the composition is frozen at launch ratios and AU_Y_GAP simply stays at its
    % launch value for ever -- nothing in the model closes a LEVEL output gap (§1.-487: every stabiliser is proportional).
    ybar = 0;
    if ~strcmp(getenv('AUSPAC_REBASE_YGAP'), '0'), ybar = mean(dbase_full{'AU_Y_GAP'}(wfirst:last).data); end   % ROW N1.6d: ON by default; '0' disables
    % AUSPAC_REBASE_NMDEM=1: re-centre the demand-gap accumulator at launch. AU_YHAT_NM_DEM launches at an ARBITRARY level (-3.8 %; its
    % history "trends -10.85 pp", §1.-188) yet is read as a GAP by employment, prices, imports and the dwelling/non-market gaps.
    % ⭐ DONE ON THE LAUNCH STATE, NOT ON A PARAMETER. A first draft shifted au_yhat_nmdem_const in the in-memory model; MEASURED, it closed
    % R0 and left MCE/HY with AU_YHAT_NM_DEM at -2.6 % and the u-gap at -0.18 pp -- pf_exhibit_setup calls this function on the BASE model
    % and THEN compiles the MCE variant from file, so an in-memory parameter never reaches the forward regimes. AU_Q_NM_DEM_L is the
    % ACCUMULATOR (it reads its own lag), so shifting its history by a constant shifts the whole projection, in every regime, through init.
    % ⚠ SUPERSEDED BY ROW N1.6c (register §1.-490): the accumulator is now centred at the DATA stage (build_dbase, AUSPAC_NMDEM_NORM default
    % 'launch'), so this launch-time shift is NOT NEEDED and should stay OFF. ⛔ AND I WITHDRAW THE EXPLANATION I FIRST WROTE HERE. When this
    % shift was ON, pf_exhibit_setup's terminal seed refused in MCE and I recorded that a +3.8 % jump was "outside the ramp's basin". THAT WAS
    % NEVER TESTED. The identical refusal then appeared with the accumulator centred at the data stage and NO launch shift at all, and it was
    % ROW N1.2b's stall-rule mislabel: with PF_SEED_ACCEPT_RELRES=1e-10 the seed is accepted at relres 2.0e-14, a correct solve.
    nmshift = 0;
    if strcmp(getenv('AUSPAC_REBASE_NMDEM'), '1')
        nm0 = mean(dbase_full{'AU_YHAT_NM_DEM'}(wfirst:last).data); nmshift = -nm0 + ybar;
        fprintf('auspac_baseline rebase: AU_Q_NM_DEM_L / AU_YHAT_NM_DEM launch state shifted by %+.6f (launch-window mean AU_YHAT_NM_DEM %+.6f)\n', nmshift, nm0);
    end
    % AUSPAC_REBASE_YUP / AUSPAC_REBASE_NADD: the two STEADY-STATE-CONSISTENCY scalars, CALIBRATED by auspac/probes/unconditional_close.m so that the
    % NO-SHOCK solve ENDS at AU_Y_GAP = 0 and AU_U_GAP = 0. WHY TWO SCALARS AND NOT A LAUNCH RULE: launch is not a steady state -- mining
    % investment falls ~11 % in 20 q as the commodity gap closes, dwellings and non-mining capital correct -- so targets rebased AT launch
    % cannot sum to potential in the long run, and NOTHING in the model closes a LEVEL output gap (every stabiliser is proportional, §1.-487).
    % YUP raises every real demand target uniformly (log points); NADD is an add-factor on the employment target's own residual.
    % ⭐ ROW N1.6d: the two scalars are READ, NEVER TYPED -- from auspac/parity/rebase_calibration.txt, which unconditional_close.m WRITES
    % with the hash of the model it calibrated on. The environment wins when set (that is how unconditional_close itself iterates).
    % ⚠ STALENESS IS THIS PROJECT'S DOMINANT FAILURE MODE: a calibration made on a DIFFERENT model is reported LOUDLY on every call. It is a
    % warning, not an error, because every row moves the model and stale scalars cost only exactness of closure, never correctness of a
    % DIFFERENCED experiment; auspac/aux/check_rebase_calibration.py makes it a guard.
    yup = 0; nadd = 0; calsrc = 'none (no calibration file: the closed baseline will NOT close exactly)';
    calf = fullfile(root, 'parity', 'rebase_calibration.txt');
    if isfile(calf)
        ctx = fileread(calf);
        ty = regexp(ctx, 'YUP=([-+0-9.eE]+)', 'tokens', 'once'); tn = regexp(ctx, 'NADD=([-+0-9.eE]+)', 'tokens', 'once');
        th = regexp(ctx, 'model_md5=([0-9a-f]+)', 'tokens', 'once');
        assert(~isempty(ty) && ~isempty(tn) && ~isempty(th), 'auspac_baseline rebase: %s is malformed', calf);
        yup = str2double(ty{1}); nadd = str2double(tn{1});
        tm = regexp(ctx, '(?m)^MUP=([-+0-9.eE]+)', 'tokens', 'once'); if ~isempty(tm), mup = str2double(tm{1}); end   % ROW IG2: absent on a pre-IG2 file -> 0
        % ROW N1.6h (register §1.-501): AUSPAC_REBASE_SET=ref selects the legs-OFF pair -- the MCE variant's baseline (its employment target is
        % REFERENCED, so its no-shock path is the au_nlive = 0 model). Set by pf_exhibit_setup around ITS call; R0 and HY use the default pair.
        if strcmp(getenv('AUSPAC_REBASE_SET'), 'ref')
            tyr = regexp(ctx, 'YUP_REF=([-+0-9.eE]+)', 'tokens', 'once'); tnr = regexp(ctx, 'NADD_REF=([-+0-9.eE]+)', 'tokens', 'once');
            assert(~isempty(tyr) && ~isempty(tnr), 'auspac_baseline rebase: AUSPAC_REBASE_SET=ref but %s carries no YUP_REF/NADD_REF -- re-run unconditional_close.m', calf);
            yup = str2double(tyr{1}); nadd = str2double(tnr{1});
            tmr = regexp(ctx, '(?m)^MUP_REF=([-+0-9.eE]+)', 'tokens', 'once'); if ~isempty(tmr), mup = str2double(tmr{1}); end
        end
        mdc = java.security.MessageDigest.getInstance('MD5'); fidm = fopen(fullfile(root, 'model', 'consumption_joint.mod'), 'r');
        mdc.update(fread(fidm, Inf, '*uint8')); fclose(fidm); hnow = sprintf('%02x', typecast(mdc.digest(), 'uint8'));
        if strcmp(hnow, th{1}), calsrc = 'rebase_calibration.txt (model hash MATCHES)';
        else, calsrc = 'rebase_calibration.txt ⚠ STALE -- calibrated on a DIFFERENT consumption_joint.mod; re-run auspac/probes/unconditional_close.m'; end
    end
    if ~isempty(getenv('AUSPAC_REBASE_YUP')),  yup  = str2double(getenv('AUSPAC_REBASE_YUP'));  calsrc = 'environment'; end
    if ~isempty(getenv('AUSPAC_REBASE_NADD')), nadd = str2double(getenv('AUSPAC_REBASE_NADD')); calsrc = 'environment'; end
    if ~isempty(getenv('AUSPAC_REBASE_MUP')),  mup  = str2double(getenv('AUSPAC_REBASE_MUP'));  calsrc = 'environment'; end
    assert(isfinite(mup), 'auspac_baseline rebase: AUSPAC_REBASE_MUP / MUP must be numeric');
    if strcmp(getenv('AUSPAC_REBASE_SET'), 'ref'), calsrc = [calsrc ' -- the REF (legs-OFF, MCE) pair']; end
    fprintf('auspac_baseline rebase: scalars from %s\n', calsrc);
    assert(isfinite(yup) && isfinite(nadd), 'auspac_baseline rebase: AUSPAC_REBASE_YUP / AUSPAC_REBASE_NADD must be numeric');
    ybar = ybar - yup;
    if nadd ~= 0
        jn = find(strcmp(exon, 'res_AU_L_O'), 1); assert(~isempty(jn), 'auspac_baseline rebase: res_AU_L_O is not an exogenous of the compiled model');
        X0(:, jn) = X0(:, jn) + nadd;
    end
    fprintf('auspac_baseline ROW N1.6b res_carry=rebase: window %d q, uniform target shift = %+.6f (launch gap removed, +YUP %+.6f), NADD %+.6f\n', rbw, -ybar, yup, nadd);
    for k = 1:size(RB,1)
        jr = find(strcmp(exon, RB{k,1}), 1);
        assert(~isempty(jr), 'auspac_baseline rebase: %s is not an exogenous of the compiled model', RB{k,1});
        tgt = dbase_full{RB{k,3}}(wfirst:last).data;
        if ~isempty(RB{k,6}), tgt = tgt + M_.params(strcmp(M_.param_names, RB{k,6})); end
        D = mean(log(dbase_full{RB{k,2}}(wfirst:last).data) - tgt);
        assert(isfinite(D), 'auspac_baseline rebase: no finite launch-window distance for %s', RB{k,2});
        % ⭐ ROW N1.6f (2026-09-21, register §1.-492): STOCK-FLOW-CONSISTENT REBASE for the hosts that accumulate an explicit stock.
        % MEASURED: at launch non-mining investment is 84.7 against a balanced-growth flow of (delta+g)/(1+g)*K = 68.5 -- 24 % ABOVE it, an
        % investment boom in the launch data. Rebasing the FLOW target at the recent mean then contradicts Tobin's Q, which is normalised to
        % the LAUNCH STOCK: two anchors for one stock, and the model rests between them with AU_Q_GAP parked at -0.055 pushing investment
        % below its own target for ever (-13 % against potential) -- which is also what drives non-mining potential away from aggregate
        % potential and keeps AU_YHAT_NM_DEM and AU_Y_GAP 0.65 % apart. Theory derives the flow target FROM the stock (FR-BDF builds its
        % investment target from desired capital): on a balanced growth path K = I + (1-delta)*K(-1) gives I = (delta+g)/(1+g)*K.
        % So for these hosts D is set so the target AT LAUNCH equals that flow for the LAUNCH stock; delta and g are READ from the model.
        % ⛔ MEASURED AND REJECTED AS A DEFAULT (same session): it drops investment 21 % AT LAUNCH, which is a launch RECESSION (u-gap +0.58 pp at
        % Q20, policy rate -2.4 pp annual), leaves AU_Q_GAP parked on the OTHER side (+0.095) and the demand gap at +1.5 %. The diagnosis of two
        % conflicting anchors stands; this resolution of it does not. Kept as an OPT-IN (AUSPAC_REBASE_STOCKFLOW=1) so the measurement is repeatable.
        SF = {'AU_IB_NM','AU_KB_NM','au_delta_k'; 'AU_IH','AU_KH','au_delta_h'};
        isf = find(strcmp(SF(:,1), RB{k,2}), 1);
        if ~isempty(isf) && strcmp(getenv('AUSPAC_REBASE_STOCKFLOW'), '1')   % ⛔ OPT-IN, OFF BY DEFAULT -- see the measured note below
            dlt = M_.params(strcmp(M_.param_names, SF{isf,3})); gq = M_.params(strcmp(M_.param_names, 'au_g_y'))/100;
            assert(isscalar(dlt) && isscalar(gq), 'auspac_baseline rebase: %s / au_g_y not compiled', SF{isf,3});
            Klast = dbase_full{SF{isf,2}}(last).data; Tlast = dbase_full{RB{k,3}}(last).data;
            Dsf = log((dlt + gq)/(1 + gq)*Klast) - Tlast;
            fprintf('  %-14s STOCK-FLOW: launch stock %s = %.2f -> balanced-growth flow %.3f (actual %.3f); D %+8.4f replaces the window mean %+8.4f\n', ...
                    RB{k,2}, SF{isf,2}, Klast, (dlt+gq)/(1+gq)*Klast, dbase_full{RB{k,2}}(last).data, Dsf, D);
            D = Dsf;
        end
        D = D - ybar;   % the uniform cyclical removal (ON by default since ROW N1.6d; AUSPAC_REBASE_YGAP=0 disables -- comment corrected RV1.7)
        if strcmp(RB{k,4}, 'T'), af = D; else, af = M_.params(strcmp(M_.param_names, RB{k,5})) * D; end
        % RV1.6 (2026-10-27): the convention, stated. The launch STATE carries the full add-factor af (tgtshift, applied at the launch quarter
        % t = 0) and the projection's add-factor decays FROM it, so Q1 (t = 1) carries af*rho: one decay step after the launch, consistent.
        % The exchange-rate hold below uses rho^(h-1) because it has NO launch-state shift: its Q1 value must carry the whole hold.
        X0(:, jr) = X0(:, jr) + af * (res_decay .^ (1:T)');
        fprintf('  %-14s D = %+8.4f  mode %s  add-factor = %+.6f on %s\n', RB{k,2}, D, RB{k,4}, af, RB{k,1});
        if strcmp(RB{k,4}, 'T') && ~strcmp(getenv('AUSPAC_REBASE_TGTSHIFT'), '0'), tgtshift(end+1, :) = {RB{k,3}, af}; end   %#ok<AGROW> ROW BL1b (register 1.-570): ON by default; '0' disables
    end
    % ROW CO-RB (programme CO, register 1.-1174, 2026-11-14): the real-wage re-base (ROW RW1/RW1c, its launch-state shift ROW L3) and the price-target
    % re-base (ROW RW1b) are DELETED. Both were guarded on the exogenous AU_RW_REB, which row WP3 (R423/R424) retired because a launch re-base
    % shifts the markup gap's zero; neither had run since. Reviving either is a ruling, so the absence is asserted, not assumed.
    assert(isempty(find(strcmp(exon, 'AU_RW_REB'), 1)), 'auspac_baseline ROW CO-RB: AU_RW_REB is compiled again -- its launch re-bases were deleted (register 1.-1174); restore them by ruling, not by accident');
    % ⭐⭐ ROW SP.LD2a (R343, register §1.-1021; PREREG_SP_LD2a.md): the NON-FUEL IMPORT-PRICE STAR joins the launch rebase. On the data (SP.H2aR5) the
    % non-fuel import price sits ~56 % below its ported star -- the relative price trends down and the star carries no trend; the history's law residual
    % absorbs the gap, so zeroed at the launch the EC term lifted non-fuel import inflation to +5.6 %/q and imports collapsed (SP.LD2, §1.-1020). The star
    % has no residual (an identity), so the HOST carries the add-factor, as res_AU_IG does ('H' mode): -ecm * G with G the LAUNCH-QUARTER EC gap
    % (RW1c's convention). OUTSIDE the demand loop: YUP must not move a price law. AUSPAC_REBASE_PMNE=0 disables it.
    jpm = find(strcmp(exon, 'res_AU_PI_M_NE'), 1);
    if ~isempty(jpm) && ~strcmp(getenv('AUSPAC_REBASE_PMNE'), '0')
        Gm = dbase_full{'AU_P_M_NE_STAR_L'}(last).data - dbase_full{'AU_P_STAR_L'}(last).data - dbase_full{'AU_P_M_NE_L'}(last).data;
        assert(isfinite(Gm), 'auspac_baseline ROW SP.LD2a: no finite launch-quarter non-fuel import-price EC gap');
        afm = -M_.params(strcmp(M_.param_names, 'au_pmne_ecm')) * Gm; X0(:, jpm) = X0(:, jpm) + afm;
        fprintf('  %-14s G = %+8.4f  the non-fuel import-price star rebase (ROW SP.LD2a, launch quarter): add-factor %+.6f on res_AU_PI_M_NE\n', 'AU_P_M_NE_L', Gm, afm);
    end
    % ⭐⭐ ROW SP.LD3a (R344, register §1.-1024; PREREG_SP_LD3.md): the SAME rule for the other price laws whose history is data and whose star carries no
    % trend (SP.LD3 measured their launch gaps: business investment +33.5, dwellings -43.6, exports +20.2, CPI food -18.6 log points; the
    % projected inflation jumped 2-5 %/q). FUEL is NOT re-based (v2): its launch quarter carries a real +38 % spike that the EC should revert. Each law carries -ecm*G on its own residual, G = STAR - w*P_STAR - P at the LAUNCH quarter. AUSPAC_REBASE_PLAWS=0 disables.
    if ~strcmp(getenv('AUSPAC_REBASE_PLAWS'), '0')
        PL = {'res_AU_PI_IB', 'au_b_ecm_pib', 'AU_P_IB_STAR_L', 'au_pib_wq', 'AU_P_IB_L';
              'res_AU_PI_IH', 'au_b_ecm_pih', 'AU_P_IH_STAR_L', 'au_pih_wq', 'AU_P_IH_L';
              'res_AU_PI_XRES', 'au_pxr_ecm', 'AU_P_XRES_STAR_L', '', 'AU_P_XRES_L';   % PROGRAMME XD (register §1.-1166): the three typed export laws [superseded: res_AU_PI_X]
              'res_AU_PI_XAG', 'au_pxa_ecm', 'AU_P_XAG_STAR_L', '', 'AU_P_XAG_L';
              'res_AU_PI_XNR', 'au_pxn_ecm', 'AU_P_XNR_STAR_L', '', 'AU_P_XNR_L';
              'res_AU_PI_AU_FOOD', 'au_food_ecm', 'AU_P_FOOD_STAR_L', '', 'AU_P_FOOD_L'};
        for kpl = 1:size(PL, 1)
            jpl = find(strcmp(exon, PL{kpl, 1}), 1); assert(~isempty(jpl), 'auspac_baseline ROW SP.LD3a: %s is not exogenous', PL{kpl, 1});
            wpl = 1; if ~isempty(PL{kpl, 4}), wpl = M_.params(strcmp(M_.param_names, PL{kpl, 4})); end
            Gpl = dbase_full{PL{kpl, 3}}(last).data - wpl*dbase_full{'AU_P_STAR_L'}(last).data - dbase_full{PL{kpl, 5}}(last).data;
            assert(isfinite(Gpl), 'auspac_baseline ROW SP.LD3a: no finite launch-quarter EC gap for %s', PL{kpl, 5});
            afpl = -M_.params(strcmp(M_.param_names, PL{kpl, 2})) * Gpl; X0(:, jpl) = X0(:, jpl) + afpl;
            fprintf('  %-14s G = %+8.4f  the price-law star rebase (ROW SP.LD3a, launch quarter): add-factor %+.6f on %s\n', PL{kpl, 5}, Gpl, afpl, PL{kpl, 1});
        end
    end
    % ⭐⭐ ROW RK (2026-11-22): THE RELATIVE PRICE OF CAPITAL GOODS IN THE USER COST IS RE-BASED AT THE LAUNCH -- the SP.LD2a / SP.LD3a rule. AU_RP_K is centred on the
    % FIRST history quarter (financial.m, au_rpk_launch) and capital goods have cheapened since: at the launch it reads about -50 log points. The user-cost
    % history is data and does not carry that level, so the law's history residual absorbs it. Zeroed at the launch, the term au_rkb_rpk*AU_RP_K/100 pulled
    % AU_RKB_GAP from -0.07 to -1.17 within five years (steady-state user cost 2.47 % a quarter) and the business-investment target up 0.25 log points.
    % The host carries the add-factor -au_rkb_rpk*AU_RP_K(launch)/100, so only the CHANGE of the relative price from the launch moves the user cost.
    % OUTSIDE the demand loop. AUSPAC_REBASE_RPK=0 disables it.
    jrk = find(strcmp(exon, 'res_AU_RKB_GAP'), 1);
    if ~isempty(jrk) && ~strcmp(getenv('AUSPAC_REBASE_RPK'), '0')
        Grk = dbase_full{'AU_RP_K'}(last).data;
        assert(isfinite(Grk), 'auspac_baseline ROW RK: no finite launch-quarter AU_RP_K');
        afrk = -M_.params(strcmp(M_.param_names, 'au_rkb_rpk')) * Grk/100; X0(:, jrk) = X0(:, jrk) + afrk;
        fprintf('  %-14s G = %+8.4f  the relative price of capital goods re-based at the launch (ROW RK): add-factor %+.6f on res_AU_RKB_GAP\n', 'AU_RP_K', Grk, afrk);
    end
    % ⭐⭐ ROW SP.LD5a (R346, register §1.-1031; PREREG_SP_LD5a.md): THE LAUNCH REAL EXCHANGE RATE IS HELD, DECAYING (v2, R347) -- the SP.LD2a/LD3a rule and the RBA's forecast
    % convention (the exchange rate unchanged). On the real-TWI history the gap is ~ -22.5 at the launch; zeroed at the launch it decayed at rho_s 0.775 and
    % the A$ fell ~17 % in six quarters (SP.LD4, §1.-1030). Two constant add-factors: (1-rho_s)*S_GAP_launch on res_AU_S_GAP (the gap holds its launch
    % value absent shocks) and lambda_ppp*G_ppp on res_AU_E_L (the PPP leg's launch gap). AUSPAC_REBASE_RER=0 disables.
    if ~strcmp(getenv('AUSPAC_REBASE_RER'), '0')
        jsg = find(strcmp(exon, 'res_AU_S_GAP'), 1); jel = find(strcmp(exon, 'res_AU_E_L'), 1);
        assert(~isempty(jsg) && ~isempty(jel), 'auspac_baseline ROW SP.LD5a: res_AU_S_GAP / res_AU_E_L not exogenous');
        Gsg = dbase_full{'AU_S_GAP'}(last).data;
        Gpp = dbase_full{'AU_PCM_AUD_L'}(last).data - dbase_full{'AU_PQ_NM_CYC'}(last).data - dbase_full{'AU_S_BAR'}(last).data;
        assert(isfinite(Gsg) && isfinite(Gpp), 'auspac_baseline ROW SP.LD5a: no finite launch-quarter exchange-rate gap');
        afsg = (1 - M_.params(strcmp(M_.param_names, 'au_s_rho')))*Gsg; afel = 0; jlp = strcmp(M_.param_names, 'au_lambda_ppp'); if any(jlp), afel = M_.params(jlp)*Gpp; end   % ROW RX1 (R409): no PPP leg in the nominal law -> no PPP add-factor
        dcy = 0.92 .^ ((1:size(X0, 1))' - 1);   % v2 (R347): the hold DECAYS at 0.92 a quarter (half-life ~8 q, the RBA forecast horizon); the long run is the model's own
        X0(:, jsg) = X0(:, jsg) + afsg*dcy; X0(:, jel) = X0(:, jel) + afel*dcy;
        fprintf('  %-14s G = %+8.4f  the real exchange rate held, decaying 0.92 (ROW SP.LD5a v2): add-factor at Q1 %+.6f on res_AU_S_GAP; PPP gap %+.4f, add-factor %+.6f on res_AU_E_L\n', 'AU_S_GAP', Gsg, afsg, Gpp, afel);
    end
    % ⭐ R184 (register §1.-728, row IR6.2): THE FORECASTING MODE'S DEFAULT, rho = 0.9 (unset = 0.9; AUSPAC_REBASE_NTGT_DECAY=0 = OFF, the
    % pre-row behaviour, kept as a sensitivity). Measured at IR6.1 (R171): T0 unemployment RMSE h1-h4 halves, IRFs within 0.8 % of a peak; the
    % momentum term (0.80 x the launch quarter's employment growth) still moves the first quarter (DISCLOSURES line 6).
    % IR6.1's design note: AUSPAC_REBASE_NTGT_DECAY=rho
    % (0 < rho <= 1) gives the EMPLOYMENT target a LAUNCH add-factor that closes the launch distance D_n = AU_L_TARGET - log AU_N_MKT at the
    % launch quarter and decays at rho per quarter (af*rho^h on res_AU_L_O), with the launch STATE shifted as BL1b does, so the host starts
    % at its target and the first-year unemployment path is driven by the forecast, not by closing D_n at 0.503/q (IR2.B2). It must DECAY:
    % NADD, calibrated by unconditional_close on the same residual, pins the terminal state, so a permanent add-factor would be undone by
    % the next re-fit. A forecasting-mode convention (R74/R145): measured at IR6.1, landed as the default under R184 (row IR6.2).
    nenv = getenv('AUSPAC_REBASE_NTGT_DECAY'); if isempty(nenv), nenv = '0.9'; end   % R184: ON by default
    if ~strcmp(strtrim(nenv), '0')
        nrho = str2double(nenv);
        assert(isfinite(nrho) && nrho > 0 && nrho <= 1, 'auspac_baseline IR6.1: AUSPAC_REBASE_NTGT_DECAY must be in (0, 1]');
        jno = find(strcmp(exon, 'res_AU_L_O'), 1); assert(~isempty(jno), 'auspac_baseline IR6.1: res_AU_L_O is not exogenous');
        Dn = dbase_full{'AU_L_TARGET'}(last).data - log(dbase_full{'AU_L_MKT'}(last).data);
        assert(isfinite(Dn), 'auspac_baseline IR6.1: no finite launch distance D_n');
        ntshift = -Dn;
        X0(:, jno) = X0(:, jno) + ntshift * (nrho .^ (1:T)');
        fprintf('  %-14s D_n = %+8.4f  employment-target launch add-factor %+.6f decaying at %.3f/q on res_AU_L_O (R184; =0 disables)\n', 'AU_L_MKT', Dn, ntshift, nrho);
    end
    % CANDIDATE (B) (follow-ups 2026-12-08, register 1.-1244; NOT LANDED): THE UNEMPLOYMENT-IDENTITY RESIDUAL HELD AT ITS LAUNCH VALUE, DECAYING AT
    % ITS OWN MEASURED PERSISTENCE. R308 put the ABS rate on history and the identity's difference in res_AU_U_GAP (supply.m:280), zero in simulation.
    % That residual is 100(N/LF)[exp((1-au_phi_lfp)*AU_LFP_GAP) - 1] plus a ~0.01 pp employment-source term: the identity (consumption_joint.mod:3491)
    % counts half the participation gap, the data's labour force (build_dbase.m:526/:871, NSUP_L + LFP_GAP = log LF) all of it. Zeroed at Q1 it moved
    % the unemployment rate by minus its launch value in one quarter (-0.23 pp at the 2026Q2 launch; positive at every launch tested). Carried as
    % G*rho^h, h = 1..T (Q1 = the AR(1) one-step forecast), rho the OLS AR(1) without a constant of the inverted residual up to the launch.
    % AUSPAC_REBASE_UGAP=0 disables it (the pre-candidate baseline); AUSPAC_REBASE_UGAP_RHO=<r> overrides the decay (sensitivity only).
    if ~strcmp(getenv('AUSPAC_REBASE_UGAP'), '0')
        jug = find(strcmp(exon, 'res_AU_U_GAP'), 1); assert(~isempty(jug), 'auspac_baseline UGAP: res_AU_U_GAP is not an exogenous of the compiled model');
        Gug = dbase_full{'res_AU_U_GAP'}(last).data; assert(isfinite(Gug), 'auspac_baseline UGAP: no finite launch-quarter u-gap identity residual');
        rhu = dbase_full{'res_AU_U_GAP'}(firstinv+2:last).data; rhu = rhu(isfinite(rhu));
        assert(numel(rhu) >= 40, 'auspac_baseline UGAP: only %d finite quarters of the inverted u-gap residual', numel(rhu));
        rug = (rhu(1:end-1)'*rhu(2:end)) / (rhu(1:end-1)'*rhu(1:end-1));
        if ~isempty(getenv('AUSPAC_REBASE_UGAP_RHO')), rug = str2double(getenv('AUSPAC_REBASE_UGAP_RHO')); end
        assert(isfinite(rug) && rug >= 0 && rug < 1, 'auspac_baseline UGAP: the residual''s AR(1) %g is not in [0, 1)', rug);
        X0(:, jug) = X0(:, jug) + Gug * (rug .^ (1:T)');
        fprintf('  %-14s G = %+8.4f  the u-gap identity residual held, decaying at its own AR(1) %.4f (%d q): add-factor at Q1 %+.6f on res_AU_U_GAP\n', 'AU_U_GAP', Gug, rug, numel(rhu), Gug*rug);
    end
    % ROW RW1c STAGE 2 (pre-registered): MEASURED AND DROPPED -- the wage host's launch-window residual is POSITIVE (+0.0037), so carrying it
    % raised wage growth and worsened the u-gap hump (+0.85 -> +0.87 pp) and the investment dip (-2.03 -> -2.16 %%). Not built (register 1.-560).
end
if ~strcmp(res_carry, 'none') && ~strcmp(res_carry, 'rebase')
    isres = startsWith(exon, 'res_');
    switch res_carry
      case 'targets'
        sel = isres & (endsWith(exon, '_O') | strcmp(exon, 'res_AU_HH_OCOR'));
      case {'hosts', 'hosts_real'}
        % The PAC host residuals, named explicitly rather than inferred: 'not a target
        % residual' would also sweep in the identity and state-law residuals, which are a
        % different object (res_AU_YER closes the demand identity; res_AU_Y_GAP the gap
        % definition) and carrying those would move the accounting, not the disequilibrium.
        hosts = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X_NR','res_AU_X_RES','res_AU_X_AG', ...   % ROW FS3 (R414, register §1.-1136)
                 'res_AU_M','res_AU_G','res_AU_L_MKT','res_AU_PQ_NM','res_AU_W', ...
                 ... % ⭑⭑⭑ PQ1 — AND THIS ONE IS CARRIED FOR A DIFFERENT REASON THAN THE OTHERS,
                 ... % WHICH IS WHY IT IS COMMENTED SEPARATELY RATHER THAN APPENDED SILENTLY.
                 ... % The nine above carry a LAUNCH DISEQUILIBRIUM. res_AU_PQ_C carries a
                 ... % STRUCTURAL WEDGE that is RULED OPEN: §1.-245(7) ruled the
                 ... % expenditure-vs-value-added gap between ABS DFD IPD and production's
                 ... % pQ_level_nm PERMANENT and unclosable on Australian quarterly data. It is
                 ... % measurable: over 1993Q1-2025Q4 the CPI grows 0.6631 %/q and dfd_ipd
                 ... % 0.5796 %/q, a +0.0834 %/q wedge, which lands as a +0.0232 %/q mean in this
                 ... % residual and a +0.0684 %/q long-run CPI-inflation equivalent once the
                 ... % 1/(1-rho_pc) multiplier is applied. Zeroing it in projection would assert
                 ... % the wedge closes, which the ruling says it does not.
                 ... % ⛔⛔ AND THE JUSTIFICATION I FIRST WROTE HERE WAS WRONG. IT READ: "PREREG
                 ... % CONTROL A runs the BGP coherence probe WITHOUT this entry and predicts the
                 ... % transition wall BREAKS by >= 0.05 %/q." ⭐ THAT CONTROL CANNOT DISCRIMINATE,
                 ... % and reading the code says so without running anything: bgp_coherence_probe.m:83
                 ... % calls auspac_baseline with res_carry='none', so the BGP probe carries NO
                 ... % residual at all and never reaches this list. Its three walls passed at
                 ... % 0.013/0.022/0.020 with NOTHING carried, which is consistent with the carry
                 ... % being irrelevant to them rather than with my prediction.
                 ... % ⭐ WHY THE STEADY STATE IS ACTUALLY SAFE — the reason that always held, and it
                 ... % is arithmetic, not this carry: (1-omega_pc)*(w_c_nm_core+w_c_nmk_core)+omega_pc
                 ... % = 1 EXACTLY, and AU_PI_M's mean is pi_ss_au BY CONSTRUCTION
                 ... % (belief_core_dbase.m:112-125). CONTROL PQ1-D asserts the first at 1e-12.
                 ... % ⭑ WHAT THE CARRY ACTUALLY CHANGES, per this file's own note above: a carried
                 ... % residual is INERT for any exercise that DIFFERENCES two simulations (every
                 ... % parity IRF -- it cancels) and decisive ONLY for the LEVEL, which is what WALL
                 ... % T7 reads. So this entry is a LEVEL-exhibit choice and nothing else.
                 ... % ⭑ IT IS KEPT ON THE DOCTRINE, NOT ON MY REFUTED ARITHMETIC: the nine residuals
                 ... % above are carried because a launch gap is "a STANDING feature of the economy
                 ... % the model does not represent" (the principal's DECISION_RULE_H.md clause 1
                 ... % ruling, §1.-118/§1.-120). res_AU_PQ_C carries the expenditure-vs-value-added
                 ... % wedge that §1.-245(7) rules PERMANENT and unclosable on AU quarterly data —
                 ... % the same kind of object. Zeroing it would assert the wedge closes, which the
                 ... % ruling says it does not. ⚠ Its measured size is +0.024272 %/q (PQ1-G).
                 ... % ⚠ opts.pq1_control_a below still drops it, and remains useful as a LEVEL
                 ... % sensitivity switch — which is the only thing it was ever able to test.
                 'res_AU_PQ_C'};
        % ⭐⭐⭐ PREREG CONTROL A — A NAMED SWITCH, NOT A RELAXED GUARD (driver §6). Setting
        % opts.pq1_control_a = true DROPS res_AU_PQ_C from the carry set and nothing else. Its
        % ONLY purpose is to make the justification for carrying it FALSIFIABLE: the PREREG
        % predicts that without the carry the BGP transition wall BREAKS by >= 0.05 %/q (point
        % estimate 0.0684, from the +0.024272 %/q residual mean and 1/(1-au_pc_rho)).
        % ⛔ IF THIS CONTROL PASSES, THE ARITHMETIC IS WRONG AND THE CARRY MUST BE REMOVED --
        % not kept. That is the whole point of writing it down before running it.
        if isfield(opts, 'pq1_control_a') && opts.pq1_control_a
            hosts = setdiff(hosts, {'res_AU_PQ_C'}, 'stable');
            fprintf('⚠ PQ1 CONTROL A ACTIVE: res_AU_PQ_C is NOT carried.\n');
        end
        if strcmp(res_carry, 'hosts_real')
            % ⚠ The NOMINAL pair dropped — see the D3 note above. Named, never inferred from a
            % pattern: `res_AU_PQ_NM` and `res_AU_W` are the two hosts whose loop has no nominal anchor.
            hosts = setdiff(hosts, {'res_AU_W', 'res_AU_PQ_NM'}, 'stable');
        end
        sel = ismember(exon, hosts);
      otherwise
        sel = isres;
    end
    assert(any(sel), 'auspac_baseline: opts.res_carry selected no residual');
    jj = find(sel);
    dk = res_decay .^ (1:T)';
    % The trailing window is DERIVED from the inversion's own range, never a typed date, and it is
    % asserted rather than silently truncated: a window longer than the inverted history would
    % quietly become "whatever history there was", which is not the object the option names.
    wfirst = last - (res_window - 1);
    assert(wfirst >= firstinv + 2, ...
           'auspac_baseline: opts.res_window = %d reaches before the inverted range', res_window);
    Wres = Xterm(wfirst:last).data;
    for k = 1:numel(jj)
        X0(:, jj(k)) = mean(Wres(:, jj(k))) * dk;
    end
end
if opts.trend
    % The genuine trend drivers, and only those. Each is a LOG LEVEL, so a linear
    % extrapolation in the log IS a constant growth rate. The drift is DERIVED from the
    % same history the inversion above uses — never typed, and never read from production.
    %
    % ⚠ `opts.eff_regime` (§1.-82 ITEM 2; DEFAULT 'rba' since §1.-221 — the RBA's
    % imposed 0.7 %/yr. 'terminal' was the default RULED at §1.-83, principal-delegated
    % "implement what you recommend" on the ITEM 2 measurement, and stays a sensitivity mode):
    % `AU_EFF_L` is the wp1044 Eq-7 BROKEN deterministic trend (breaks 2002Q2 / 2008Q3
    % + COVID level shifts), so its full-sample mean drift averages ACROSS the breaks
    % and describes no regime the economy was ever in; the projection extrapolates the
    % TERMINAL regime instead — the trailing constant-diff segment of the series' own
    % history (post-2008Q3, 0.1442 %/q), DERIVED never typed (the diff of a
    % deterministic broken trend is a step function, so the terminal segment is
    % bit-constant and the assertion below can be seen failing if the series ever
    % stops being one). A DISCLOSED CALIBRATION, and the cost is disclosed with it:
    % AUSPAC's implied trend growth moves BELOW production's g_y = 0.75 (measured
    % side by side in probes/eff_regime_probe_report.txt and
    % research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_item2.md — GDP-ON
    % 0.636 vs 0.779, worst differential 0.373 vs 0.248, finer T_valid Q183 vs Q73).
    % 'full' is kept as an option for sensitivity, not as a shipped path. The option
    % is INERT unless opts.trend is true.
    % ⭐⭐⭐ `'rba'` (2026-08-31, PRINCIPAL'S RULING — research/blocks/supply/rba_prod_2026-08-31/): the
    % long-run productivity assumption is IMPOSED at the RBA's own 0.7 %/yr = 0.175 %/q,
    % replacing a rate derived from AUSPAC's history. This is a DISCLOSED CALIBRATION with
    % an INSTITUTIONAL CITATION, and CLAUDE.md's coefficient policy is the warrant: a long-run
    % growth rate is a theory/assumption target, not a speed (§1.-219 imposed au_emp_scale = 1
    % on the same reasoning). ⛔ IT DOES NOT IMPOSE A STYLISED FACT AGAINST AN ESTIMATE: 0.175
    % sits BETWEEN AUSPAC's own candidates and NEAREST the shipped one --
    %   terminal 0.1491 (0.60 %/yr, the post-GFC regime, 67 of the last 70 quarters)
    %   RBA      0.1750 (0.70 %/yr)  <-- +0.0259 pp/q from shipped, toward the institution
    %   full     0.3710 (1.48 %/yr, contaminated by a 1993-2002 surge of 3.56 %/yr)
    %   production g_prod 0.4000 (1.60 %/yr)
    % ⛔ THE VALUE IS TYPED AND THAT IS CORRECT. The "DERIVED never typed" discipline in this
    % function governs ESTIMATES; an imposed institutional assumption MUST be typed. It is
    % typed ONCE, here, with its citation, and asserted below.
    % ⛔ HISTORY IS UNTOUCHED — AU_EFF_L's history is data (a broken deterministic trend) and
    % stays data. Only the PROJECTION drift changes, which is `wdr_window = 'bgp'`'s own
    % doctrine: history is data, the projection is the BGP.
    % 'terminal' (§1.-83) and 'full' remain as SENSITIVITY modes, unchanged.
    G_PROD_RBA = 0.175 / 100;          % 0.7 %/yr, RBA long-run productivity assumption
    effreg = 'rba';
    if isfield(opts, 'eff_regime')
        effreg = opts.eff_regime;
        assert(any(strcmp(effreg, {'full', 'terminal', 'rba'})), ...
               'auspac_baseline: opts.eff_regime must be ''full'', ''terminal'' or ''rba''');
    end
    % ⚠ `opts.wdr_window` (§1.-83 STAGE 3; DEFAULT 'half2' — RULED §1.-84 under the
    % session delegation "read and implement", disclosed as delegated in
    % research/model_build/dd_twin_port/dd_twin_step_ii_2026-08-21/DECISION_RULE.md and one line to flip):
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
    % 'bgp' the projection's AU_WDR_L carries AUSPAC's OWN derived common rate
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
               'auspac_baseline: opts.wdr_window must be ''full'', ''half2'' or ''bgp''');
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
               'auspac_baseline: opts.rest_growth must be ''flat'' or ''bgp''');
    end
    % ⚠ `opts.nsup_mode` (BGP1, register §1.-223 follow-up; DEFAULT 'bgp' — RULED 2026-08-31,
    % the principal's "one g_y* everywhere" package): the projection extends AU_NSUP_L (trend
    % HEADS) at the SAME derived rate as AU_LSUP_L (trend HOURS), so hours-per-head and
    % participation are CONSTANT in the long run and per-head trend productivity equals the
    % imposed per-hour rate. The full-sample alternative ('sample', the pre-BGP1 behaviour)
    % projects the sample's participation rise (+0.4485 vs 0.3810 %/q) forward for 190
    % quarters, which is bounded above economically and put the price/wage system's
    % AU_PROD_TR at 0.096 %/q against the RBA's 0.175 (bgp_split_probe, 2026-08-31).
    nsupmode = 'bgp';
    if isfield(opts, 'nsup_mode')
        nsupmode = opts.nsup_mode;
        assert(any(strcmp(nsupmode, {'sample', 'bgp'})), ...
               'auspac_baseline: opts.nsup_mode must be ''sample'' or ''bgp''');
    end
    % ⚠ `opts.qm_trend_mode` (BGP2, PREREG_BGP2_ONE_RATE.md; DEFAULT 'bgp' — RULED 2026-08-31,
    % "everything grows at our assumed pop+prody rates"): the projection extends AU_QM_TREND
    % at g_y* = g_EFF + g_LSUP, so the export target's capacity leg trends at the SAME rate as
    % the rest of the economy. 'sample' keeps the history-ramp slope (production's g_qm = 0.75,
    % which is production's OWN g_y and coheres only with production's BGP, not AUSPAC's).
    % The HISTORY ramp is untouched (the wdr_window precedent: projection rate, not history).
    qmmode = 'bgp';
    if isfield(opts, 'qm_trend_mode')
        qmmode = opts.qm_trend_mode;
        assert(any(strcmp(qmmode, {'sample', 'bgp'})), ...
               'auspac_baseline: opts.qm_trend_mode must be ''sample'' or ''bgp''');
    end
    % ⚠ `opts.wdr_dedrift_mode` (S1, Stage 2, PREREG_S1_WDR_SEAM.md; DEFAULT 'bgp' — the
    % Stage-2 ladder's S1 repair, executing the M8A hand-off): the varexo AU_G_WORLD is the
    % world-demand de-drift rate supply.mod's AU_WDR_DD subtracts (%/q; it replaced the
    % parameter au_g_world). Its HISTORY is the sample-mean normalisation (1.2994, untouched
    % — the 28×-harm fence, FINDINGS_BGP_TRENDS.md §3); under 'bgp' the PROJECTION carries
    % g_y* = g_EFF(effreg) + g_LSUP — production's g_world = g_y restriction (au_pac.mod:1198;
    % dln_wdr = g_world + eps_wdr, :2956, nets the de-drift to ZERO absent shocks) on the
    % AUSPAC's own derived rate, the SAME sum AU_WDR_L's 'bgp' projection carries, so the
    % cancellation is exact and AU_WDR_CAP stops ramping (the measured −0.74 %/q blend drift,
    % −0.178 %/q on sector potential — bgp_sector_seam_probe, §1.-227). 'sample' holds the
    % terminal history constant — the pre-S1 behaviour, kept as the failing control (NC-S1).
    % INERT unless opts.trend is true (trend-OFF holds every exo at terminal, = 'sample').
    wdrded = 'bgp';
    if isfield(opts, 'wdr_dedrift_mode')
        wdrded = opts.wdr_dedrift_mode;
        assert(any(strcmp(wdrded, {'sample', 'bgp'})), ...
               'auspac_baseline: opts.wdr_dedrift_mode must be ''sample'' or ''bgp''');
    end
    % ⚠ `opts.iad_dedrift_mode` (S2, Stage 2, PREREG_S2_IAD_SEAM.md; DEFAULT 'bgp' — the
    % principal's same-day ruling "IAD repair now, disclose rise"): the varexo AU_G_IAD is
    % the IAD de-drift rate (FRACTION/q, the 0.0075 unit class — a DIFFERENT class from
    % AU_G_WORLD's %/q; supply.mod's AU_IAD/AU_IAD_E and imports.mod's flow leg read it,
    % replacing three retired 0.0075 parameters). Its HISTORY is production's g_y/100
    % (paired with the IADv/IADE history recursion, seam-asserted in supply.m/imports.m);
    % under 'bgp' the PROJECTION carries g_y* = g_EFF(effreg) + g_LSUP AND AU_IAD_E_L (a
    % varexo level with no law) is EXTENDED at the same rate — the paired half that makes
    % AU_IAD_E exactly 0 on the projection, production's own property (au_pac.mod:2993/
    % :2996 de-drift each component at its own g_j, so iad = iad_e = 0 absent shocks).
    % ⚠ DISCLOSED (the ruling): repairing the IAD objects EXPOSES the hardcoded-g_qnm
    % non-homogeneity in AU_Q_NM_DEM_L, so the walled VA pair RISES ≈ 0.034 → ~0.05 —
    % attributed, not hidden; that non-homogeneity was then repaired at S10 (the block
    % below). 'sample' holds both at terminal (the pre-S2 behaviour, the failing control).
    % INERT unless opts.trend is true.
    iadded = 'bgp';
    if isfield(opts, 'iad_dedrift_mode')
        iadded = opts.iad_dedrift_mode;
        assert(any(strcmp(iadded, {'sample', 'bgp'})), ...
               'auspac_baseline: opts.iad_dedrift_mode must be ''sample'' or ''bgp''');
    end
    % ⚠ `opts.qnm_dedrift_mode` (S10, Stage 2, PREREG_S10_ONE_RATE.md; DEFAULT 'bgp' — the
    % principal's one-rate packet, ruled 2026-08-31): the varexo AU_G_QNM is the demand
    % identity's ONE de-drift/READD rate (%/q, AU_G_WORLD's class — every reader keeps its
    % /100 bridge; it replaced the retired parameter au_g_qnm AND the seven per-leg 0.75
    % constants inside AU_Q_NM_DEM_L; since T4 (§1.-235) the B_F/B_G/B_H fiscal flow
    % de-drifts read it too). Its HISTORY is production's g_qnm = 0.75
    % (paired with build_dbase's QDEM recursion, seam-asserted in supply.m together with
    % the one-rate premise across all 8 production g_j); under 'bgp' the PROJECTION carries
    % g_y* = g_EFF(effreg) + g_LSUP, so the identity is homogeneous on the projection and
    % VA grows at g* by algebra — the READD non-homogeneity (+0.0379 %/q of spurious VA
    % growth: (0.75−g*)·(w_qn_nm−Σw·m)/100, §1.-229(2)) is gone, and AU_YHAT_NM_DEM's
    % +0.0205 projection drift (PB-7) goes with it. 'sample' holds the terminal history
    % constant — the pre-S10 behaviour, kept as the failing control (NC-S10).
    % INERT unless opts.trend is true.
    qnmded = 'bgp';
    if isfield(opts, 'qnm_dedrift_mode')
        qnmded = opts.qnm_dedrift_mode;
        assert(any(strcmp(qnmded, {'sample', 'bgp'})), ...
               'auspac_baseline: opts.qnm_dedrift_mode must be ''sample'' or ''bgp''');
    end
    gder = struct();                       % per-series derived drifts, in loop order
    % ⚠ AU_QM_TREND joined this list at P64 (rule P64 §4(2)). It is the mining-capacity
    % TREND the export target reads at w_x_res, and P64 pass 1 declared it an ENDOGENOUS
    % deterministic state — so it climbed at g_qm/100 under trend-OFF while every driver
    % here was held flat, putting a counterpart-free 0.387 %/q drift into that target and
    % breaking the PINNED trend-OFF PF leg (§1.-85 row 5; the §1.-82/§1.-84 class, and
    % §1.-107's rule that a pinned leg must pin every option that gains a default). As an
    % exogenous its drift is DERIVED below from its own history like the rest — that
    % history is a deterministic g_qm ramp, so mean(diff(h)) IS g_qm/100, never typed.
    % AU_LSUP_L is derived FIRST: AU_NSUP_L under nsup_mode='bgp' and AU_WDR_L under
    % wdr_window='bgp' both read gder.AU_LSUP_L (order asserted at each use).
    TRENDS = {'AU_LSUP_L', 'AU_NSUP_L', 'AU_EFF_L', 'AU_WDR_L', 'AU_QM_TREND'};
    for k = 1:numel(TRENDS)
        j = find(strcmp(exon, TRENDS{k}), 1);
        assert(~isempty(j), 'auspac_baseline: %s is not an exogenous of the joint model', TRENDS{k});
        % ⭐ ROW N1.0b / R69: THE TWO BGP TRENDS derive from `dbase_trend` — see the note beside its
        % assignment — and ONLY those two, deliberately. R69's correction is worth 0.0034 %%/q and is
        % about the BGP sum; it has no business re-basing the window any OTHER trend is derived on.
        % ⚠ THE HAZARD IS LATENT, NOT LIVE, AND THE DISTINCTION IS THE POINT. `AU_WDR_L` under
        % `wdr_window` 'half2'/'full' takes `h(floor(end/2):end)` of whatever `h` it is handed, so a
        % wider `h` SILENTLY REDEFINES WHAT "TRAILING HALF" MEANS — measured on this dbase, world
        % demand 0.818388 -> 1.012762 %%/q, a 24 %% rise. Those are RULED objects (§1.-83/-84) and
        % re-basing one is a separate decision with its own measurement owed. ⛔ It is NOT live
        % today: `wdrwin` DEFAULTS TO 'bgp' at :471, under which AU_WDR_L reads gder.AU_EFF_L +
        % gder.AU_LSUP_L and this exception changes nothing. (The prose at :443 still says the
        % default is 'half2'. It is STALE — the code says 'bgp'. I believed the comment over the
        % code for one diagnostic cycle; that is the trap this repo names as its dominant failure.)
        % ⚠ `AU_NSUP_L` ('bgp') and `AU_QM_TREND` ('bgp') need no exception — they READ gder.AU_LSUP_L
        % and gder.AU_EFF_L, so they follow the corrected rates automatically.
        if any(strcmp(TRENDS{k}, {'AU_EFF_L', 'AU_LSUP_L'}))
            h = dbase_trend{TRENDS{k}}.data;
        else
            h = dbase_full{TRENDS{k}}.data;
        end
        h = h(isfinite(h));
        assert(numel(h) > 8, 'auspac_baseline: %s has too little history to derive a drift', TRENDS{k});
        g = mean(diff(h));
        if strcmp(TRENDS{k}, 'AU_EFF_L') && strcmp(effreg, 'rba')
            g = G_PROD_RBA;                      % IMPOSED, not derived (see the block above)
            assert(abs(g - 0.00175) < 1e-15, ...
                   'auspac_baseline: the RBA productivity assumption is no longer 0.175 %%/q');
        end
        if strcmp(TRENDS{k}, 'AU_EFF_L') && strcmp(effreg, 'terminal')
            d1 = diff(h);
            gT = d1(end);
            ibad = find(abs(d1 - gT) > 1e-10, 1, 'last');
            if isempty(ibad), runlen = numel(d1); else, runlen = numel(d1) - ibad; end
            assert(runlen >= 8, ['auspac_baseline: AU_EFF_L''s trailing diff is constant for ' ...
                   'only %d quarters — it is no longer a deterministic broken trend and the ' ...
                   'terminal-regime derivation does not apply'], runlen);
            g = gT;
        end
        if strcmp(TRENDS{k}, 'AU_NSUP_L') && strcmp(nsupmode, 'bgp')
            % heads track hours (see the nsup_mode block above): the SAME derived g_LSUP,
            % never a typed number.
            assert(isfield(gder, 'AU_LSUP_L'), ...
                   'auspac_baseline: AU_NSUP_L must be derived after AU_LSUP_L');
            g = gder.AU_LSUP_L;
        end
        if strcmp(TRENDS{k}, 'AU_QM_TREND') && strcmp(qmmode, 'bgp')
            % the capacity ramp grows at AUSPAC's own g_y* (see the qm_trend_mode block above)
            assert(isfield(gder, 'AU_EFF_L') && isfield(gder, 'AU_LSUP_L'), ...
                   'auspac_baseline: AU_QM_TREND must be derived after AU_EFF_L and AU_LSUP_L');
            g = gder.AU_EFF_L + gder.AU_LSUP_L;
        end
        if strcmp(TRENDS{k}, 'AU_WDR_L')
            switch wdrwin
                case 'half2'
                    % The trailing half of the SAME per-series history `h` above — the
                    % probe's STAGE 3 formed this via an init-window ratio and disclosed
                    % a 2.775e-04/q impurity; deriving it here removes it.
                    h2 = h(floor(end/2):end);
                    assert(numel(h2) > 8, 'auspac_baseline: AU_WDR_L''s trailing half is too short to derive a drift');
                    g = mean(diff(h2));
                case 'bgp'
                    % g_y* = g_EFF(effreg) + g_LSUP, both ALREADY DERIVED above in this
                    % loop (order asserted): production's g_world = g_y restriction on
                    % AUSPAC's own derived rate.
                    assert(isfield(gder, 'AU_EFF_L') && isfield(gder, 'AU_LSUP_L'), ...
                           'auspac_baseline: AU_WDR_L must be derived after AU_EFF_L and AU_LSUP_L');
                    g = gder.AU_EFF_L + gder.AU_LSUP_L;
            end
        end
        gder.(TRENDS{k}) = g;
        X0(:, j) = Xterm(last).data(j) + g * (1:T)';
    end
    % ⭐⭐⭐ ROW N1.6e (2026-09-21, register §1.-492): THE POPULATION LEVEL GROWS ON THE PROJECTION. AU_POP_L was NOT in the list above, so it was
    % held FLAT while AU_NSUP_L and AU_LSUP_L (heads and hours of the same people) kept growing -- history 0.39 %/q, the last 12 q 0.55, the
    % projection 0.00. It has exactly TWO readers and both were hit: AU_HD_GAP = rho*HD(-1) + diff(AU_POP_L) - au_g_pop/100 - (...) read "no
    % population growth against a 0.35 %/q norm" FOR EVER, and parked at -(au_g_pop/100)/(1-au_rho_hd) = -0.0035/0.286 = -1.22 % -- MEASURED
    % -1.23 % -- which parks the house-price gap at -6 % and the wealth gap at -6 %; and the dwelling-investment host reads
    % au_ih_pop*diff(AU_POP_L) RAW, a permanent negative push. ⭐ THE RATE IS THE MODEL'S OWN COMPILED DE-DRIFT, au_g_pop, READ never typed --
    % N1.0b / R69's lesson: a projection drift that differs from the equation's de-drift IS a parked gap, by construction.
    jpop = find(strcmp(exon, 'AU_POP_L'), 1); igp = find(strcmp(M_.param_names, 'au_g_pop'), 1);
    if ~isempty(jpop) && ~isempty(igp)
        gder.AU_POP_L = M_.params(igp)/100;
        X0(:, jpop) = Xterm(last).data(jpop) + gder.AU_POP_L * (1:T)';
    end
    % ⭐⭐⭐ ROW N1.0b / R69 (register §1.-464/-465) — BUILD TIME AND BASELINE TIME CANNOT DIVERGE,
    % AND NOTHING USED TO CHECK IT. The compiled `au_g_*` are set by the block builders from
    % `auspac_bgp_rate`; the projection extends the trends from `gder` just above. Those are two
    % encodings of the SAME rate, they never met, and for seven weeks the constant sat at
    % production's 0.75 while the extrapolation ran at ~0.556. `AU_K_DW_G`'s fixed point is
    % `growth(AU_IH) - de-drift`, so the disagreement parked it at -0.0019 and that CONSTANT entered
    % the accumulating `AU_Q_NM_DEM_L` every quarter — a linear drift by construction, and the whole
    % of the baseline's non-closure (ROW_N1.5.md / N1.6).
    % ⚠ It reads the dbase THIS function derived from, so the two cannot differ by sample. The
    % `terminal` regime has no `auspac_bgp_rate` counterpart and is skipped rather than approximated.
    if any(strcmp(effreg, {'rba', 'full'}))
        if strcmp(effreg, 'rba'), r69reg = 'rba'; else, r69reg = 'derived'; end
        r69proj = 100 * (gder.AU_EFF_L + gder.AU_LSUP_L);
        r69rate = auspac_bgp_rate(dbase_trend, r69reg);
        assert(abs(r69rate - r69proj) < 1e-12, ...
               ['auspac_baseline (ROW N1.0b / R69): auspac_bgp_rate returns %.9f %%/q but this ' ...
                'projection extends the trends at %.9f %%/q. They must be the same routine''s ' ...
                'answer — auspac_bgp_rate exists to reproduce THIS recipe exactly.'], r69rate, r69proj);
        r69par = M_.params(strcmp(M_.param_names, 'au_g_y'));
        assert(abs(r69par - r69proj) < 1e-10, ...
               ['auspac_baseline (ROW N1.0b / R69): the COMPILED au_g_y is %.9f %%/q but this ' ...
                'projection extends the trends at %.9f %%/q. THAT DISAGREEMENT IS THE DEFECT R69 ' ...
                'RULES OUT. The constants are set at BUILD time by the block builders, so re-run ' ...
                'the pilot rather than patching M_.params here: a runtime mutation is wiped by ' ...
                'the next dynare() call.'], r69par, r69proj);
        % ROW RV202 (RDP review 2026-12-02, comment 202; register 1.-1236): au_g_g, the public-capital chain's trend growth, is the same rate by value only;
        % assert it, so a change to one constant that leaves the other stops here instead of opening kappa*(g_g - g_qn) in non-market potential growth.
        r69gg = M_.params(strcmp(M_.param_names, 'au_g_g'));
        if ~isempty(r69gg)
            assert(abs(r69gg - r69proj) < 1e-10, 'auspac_baseline (R69, RV202): the COMPILED au_g_g is %.9f %%/q but the projection extends the trends at %.9f %%/q; re-run the pilot', r69gg, r69proj);
        end
    end
    if strcmp(wdrded, 'bgp')
        % The de-drift RATE series (see the wdr_dedrift_mode block above). A RATE, not a
        % log level: the column is set to the constant 100·g_y* (%/q — supply.mod divides
        % by 100, the visible bridge), NOT ramped like the TRENDS levels above. g_y* is the
        % SAME derived sum AU_WDR_L's own projection used, so diff(AU_WDR_L) − AU_G_WORLD/100
        % nets to zero on the projection by construction — asserted, not assumed (C2).
        j = find(strcmp(exon, 'AU_G_WORLD'), 1);
        assert(~isempty(j), 'auspac_baseline: AU_G_WORLD is not an exogenous of the joint model');
        assert(isfield(gder, 'AU_EFF_L') && isfield(gder, 'AU_LSUP_L'), ...
               'auspac_baseline: AU_G_WORLD must be set after AU_EFF_L and AU_LSUP_L are derived');
        X0(:, j) = 100 * (gder.AU_EFF_L + gder.AU_LSUP_L);
        assert(strcmp(wdrwin, 'bgp') == false || ...
               abs(X0(1, j)/100 - gder.AU_WDR_L) < 1e-15, ...
               'auspac_baseline: the de-drift rate does not match AU_WDR_L''s own projection rate');
    end
    if strcmp(iadded, 'bgp')
        % The IAD de-drift RATE series and its PAIRED level (see the iad_dedrift_mode
        % block above). AU_G_IAD is FRACTION/q — set to g_y* directly, NO ×100 (the
        % 0.0075 unit class; AU_G_WORLD above is the %/q class and carries the ×100 —
        % the two lines differ deliberately and this comment is the visible bridge note).
        assert(isfield(gder, 'AU_EFF_L') && isfield(gder, 'AU_LSUP_L'), ...
               'auspac_baseline: AU_G_IAD must be set after AU_EFF_L and AU_LSUP_L are derived');
        giad = gder.AU_EFF_L + gder.AU_LSUP_L;
        j = find(strcmp(exon, 'AU_G_IAD'), 1);
        assert(~isempty(j), 'auspac_baseline: AU_G_IAD is not an exogenous of the joint model');
        X0(:, j) = giad;
        % ⭐ ROW MI6 (2026-09-22, register 1.-522): AU_IAD_E_L IS NO LONGER PROJECTED HERE. [superseded] it read "a varexo log level with no law,
        % extended at the SAME rate, so diff(AU_IAD_E_L) − AU_G_IAD = 0 exactly on the projection" -- TRUE of the old varexo, and that extension
        % is exactly what made AU_IAD_E inert in every IRF while production's iad_e moved. It is now an EQUATION (imports.mod), so the MODEL
        % determines it and a projection here would over-determine it. AU_G_IAD above is still the de-drift rate both indices are read against.
        assert(isempty(find(strcmp(exon, 'AU_IAD_E_L'), 1)), ...
               'auspac_baseline ROW MI6: AU_IAD_E_L is still an EXOGENOUS of the joint model -- the imports.mod equation did not reach it');
    end
    if strcmp(qnmded, 'bgp')
        % The demand identity's ONE de-drift/READD rate (see the qnm_dedrift_mode block
        % above). A RATE, not a log level: the column is the constant 100·g_y* (%/q —
        % supply.mod's readers divide by 100, the visible bridge; AU_G_WORLD's line class,
        % NOT AU_G_IAD's fraction class). g_y* is the SAME derived sum every 'bgp' trend
        % above uses, so each leg's (dln − AU_G_QNM/100) nets to ~0 and the READD re-adds
        % w_qn_nm·g*/100 — homogeneity by construction.
        assert(isfield(gder, 'AU_EFF_L') && isfield(gder, 'AU_LSUP_L'), ...
               'auspac_baseline: AU_G_QNM must be set after AU_EFF_L and AU_LSUP_L are derived');
        j = find(strcmp(exon, 'AU_G_QNM'), 1);
        assert(~isempty(j), 'auspac_baseline: AU_G_QNM is not an exogenous of the joint model');
        X0(:, j) = 100 * (gder.AU_EFF_L + gder.AU_LSUP_L);
    end
    if strcmp(restg, 'bgp')
        j = find(strcmp(exon, 'AU_REST_DEM'), 1);
        assert(~isempty(j), 'auspac_baseline: AU_REST_DEM is not an exogenous of the joint model');
        lvl = Xterm(last).data(j);
        assert(isfinite(lvl) && lvl > 0, 'auspac_baseline: AU_REST_DEM terminal level must be positive to grow geometrically');
        X0(:, j) = lvl * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)');
        jf = find(strcmp(exon, 'AU_IV_FARM'), 1);   % ROW FS3 (R414, register §1.-1136): farm inventories take AU_REST_DEM's own rule -- the record carried them INSIDE it
        if ~isempty(jf), lvf = Xterm(last).data(jf); assert(isfinite(lvf), 'auspac_baseline ROW FS3: AU_IV_FARM has no launch value'); X0(:, jf) = lvf * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)'); end
        jb = find(strcmp(exon, 'AU_IB_AG'), 1);   % ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF, exogenous, at AU_IV_FARM's rule (the launch value at trend growth)
        if ~isempty(jb), lvb = Xterm(last).data(jb); assert(isfinite(lvb) && lvb > 0, 'auspac_baseline ROW M2(a): AU_IB_AG has no positive launch value'); X0(:, jb) = lvb * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)'); end
    end
else
    % ⭐ ROW N1.0 (2026-09-17, register §1.-459): THE TREND-OFF BASELINE'S DE-DRIFT RATES ARE ALIGNED WITH ITS FLAT DRIVERS.
    % Every trend driver is held at its terminal value above, so the rate each de-drift subtracts must be ZERO. Before this row
    % the three rate series kept their HISTORICAL constants (AU_G_QNM 0.75 %/q), the only code setting them being inside
    % `if opts.trend`, and the demand gap AU_YHAT_NM_DEM drifted +1.0e-3/q on this baseline (+0.425 @Q400, scratch n10_drift.m):
    % the adding-up defect §1.-220 names. Trend-ON is untouched (this branch runs only when opts.trend is false).
    for rn = {'AU_G_QNM', 'AU_G_WORLD', 'AU_G_IAD'}
        j = find(strcmp(exon, rn{1}), 1);
        assert(~isempty(j), 'auspac_baseline ROW N1.0: %s is not an exogenous of the joint model', rn{1});
        X0(:, j) = 0;
    end
end

% ⭐ ROW IG2 (register 1.-539): THE DISCREPANCY IS ZERO ON THE PROJECTION, IN EVERY res_carry MODE. AU_SD is exogenous (history = the ABS
% discrepancy) and market GVA is the demand residual, so AU_SD = 0 makes GDP(E) = sum GVA + TLS exact. The LAUNCH discrepancy moves into the
% market LEVEL: AU_QADJ_NM rises by log((Q_NM + SD)/Q_NM) at launch, so the GAP (market GVA against its potential) does not jump. MUP (rebase
% mode only, READ from rebase_calibration.txt, calibrated by unconditional_close.m) re-bases market potential so the no-shock market gap
% ENDS closed -- measured need: the rebase removes the launch output gap from the demand targets but not the market's own level (§1.-538).
% No assert on a model that still carries AU_SD as endogenous: the sector probe's ENFORCED discrepancy wall (Check SEC S5) is the guard.
% ⭐ ROW IG3 (register 1.-545): the IO ratios' PROJECTION is the EXACT launch ratio (the history carries it smoothed), so the resource target
% equals resource exports at launch and both buffers are 0 there. READ through io_content_weights(), the one definition build_dbase.m uses.
jxm = find(strcmp(exon, 'AU_XR_M'), 1);
if ~isempty(jxm)   % the history carries the EXACT ratio, so its last value IS the launch ratio: recomputed here and ASSERTED equal (a stale dbase fails)
    iw3 = io_content_weights(); L3 = @(v) dbase_full{v}(last).data;
    dom3 = iw3.mn.c*L3('AU_HH_COR') + iw3.mn.ibx*L3('AU_IB') + iw3.mn.ih*L3('AU_IH') + iw3.mn.gc*L3('AU_G') + iw3.mn.gi*L3('AU_IG') + iw3.mn.xoth*L3('AU_X_NR') + iw3.mn.xag*L3('AU_X_AG');   % ROW FS3 (R414, register §1.-1136)
    xm3 = L3('AU_Q_M')/(dom3 + iw3.mn.xres*L3('AU_X_RES'));
    assert(isfinite(xm3) && abs(xm3 - L3('AU_XR_M')) < 1e-9, 'auspac_baseline ROW IG3: the launch IO ratio %.9f is not the history''s last value %.9f', xm3, L3('AU_XR_M'));
    X0(:, jxm) = xm3;
    fprintf('auspac_baseline ROW IG3: the mining IO ratio held at its EXACT launch value %.6f\n', xm3);
end
jsd = find(strcmp(exon, 'AU_SD'), 1);
if ~isempty(jsd)
    jqn = find(strcmp(exon, 'AU_QADJ_NM'), 1); assert(~isempty(jqn), 'auspac_baseline ROW IG2: AU_QADJ_NM is not an exogenous of the joint model');
    sdl = dbase_full{'AU_SD'}(last).data; qnl = dbase_full{'AU_Q_NM'}(last).data;
    assert(isfinite(sdl) && isfinite(qnl) && qnl > 0 && qnl + sdl > 0, 'auspac_baseline ROW IG2: no finite launch AU_SD / AU_Q_NM');
    X0(:, jsd) = 0;
    X0(:, jqn) = X0(:, jqn) + log((qnl + sdl)/qnl) + mup;
    fprintf('auspac_baseline ROW IG2: AU_SD -> 0 on the projection (launch %.4f $bn into the market level, AU_QADJ_NM %+.6f) and MUP %+.6f\n', sdl, log((qnl + sdl)/qnl), mup);
elseif mup ~= 0
    error('auspac_baseline ROW IG2: a MUP is set but AU_SD is not an exogenous of this model -- the calibration belongs to an IG2 model');
end

% ROW IOC2 (R397, register §1.-1101): the nominal discrepancy SHARE on the projection, READ from sdn_share_path.txt (the no-shock fixed point, sdn_share_path.m) when that file is on this
% model and this launch; otherwise the launch share is held and the line below says so (Check RC guards the file; a held share leaves a no-shock margin, a differenced experiment is unmoved).
jsn = find(strcmp(exon, 'AU_SDN_S'), 1);
if ~isempty(jsn)
    sl = dbase_full{'AU_SDN_S'}(last).data; assert(isfinite(sl), 'auspac_baseline ROW IOC2: no finite launch AU_SDN_S');
    X0(:, jsn) = sl; spf = fullfile(root, 'parity', 'sdn_share_path.txt'); srcS = 'launch share HELD: no path file';
    if isfile(spf)
        st = fileread(spf); tm = regexp(st, 'model_md5=([0-9a-f]{32})', 'tokens', 'once'); tl = regexp(st, 'launch=(\S+)', 'tokens', 'once');
        mdB = java.security.MessageDigest.getInstance('MD5'); fB = fopen(fullfile(root, 'model', 'consumption_joint.mod'), 'r'); mdB.update(fread(fB, Inf, '*uint8')); fclose(fB);
        if strcmp(tm{1}, sprintf('%02x', typecast(mdB.digest(), 'uint8'))) && strcmp(tl{1}, char(last))
            tv = regexp(st, '(?m)^S=(\S+)$', 'tokens'); sv = cellfun(@(c) str2double(c{1}), tv); n3 = min(numel(sv), size(X0, 1));
            X0(1:n3, jsn) = sv(1:n3); X0(n3+1:end, jsn) = sv(n3); srcS = 'sdn_share_path.txt';
        else, srcS = 'launch share HELD: the path file is on another model or launch'; end
    end
    fprintf('auspac_baseline ROW IOC2: AU_SDN_S from %s (launch %.5f)\n', srcS, sl);
end

jfq = find(strcmp(exon, 'X_AU_QMREF'), 1); if ~isempty(jfq), X0(:, jfq) = X0(:, strcmp(exon, 'AU_QM_TREND')); fprintf('auspac_baseline ROW FQ: X_AU_QMREF = the mining trend''s own projection (Q1 %.6f, Q%d %.6f)\n', X0(1, jfq), T, X0(T, jfq)); end
jgs = find(strcmp(exon, 'X_AU_GSCREF'), 1); if ~isempty(jgs), X0(:, jgs) = X0(:, strcmp(exon, 'AU_EFF_L')) + X0(:, strcmp(exon, 'AU_LSUP_L')); fprintf('auspac_baseline ROW XN: X_AU_GSCREF = efficiency + labour supply on their own projection (Q1 %.6f, Q%d %.6f)\n', X0(1, jgs), T, X0(T, jgs)); end   % ROW XN (A3, register §1.-1214): set BEFORE innov0, as row FQ's reference; it needs no gate
jpd = find(strcmp(exon, 'X_AU_PDREF'), 1); if ~isempty(jpd), X0(:, jpd) = X0(:, strcmp(exon, 'res_AU_HH_OCOR')); fprintf('auspac_baseline ROW UF: X_AU_PDREF = the consumption target''s own residual projection (Q1 %.6f, Q%d %.6f)\n', X0(1, jpd), T, X0(T, jpd)); end   % ROW UF (register §1.-1210): AU_PDS is the target's shift net of its no-shock path, so the reference is the residual's own projection (as ROW FQ); an exercise perturbs res_AU_HH_OCOR, never this column   % ROW FQ (audit 2 C1): before innov0, so the reference pass reads it
innov0 = dseries(X0, last+1, exon);

init = dbase_mod(firstobservedperiod(dbase_mod):last);
for kts = 1:size(tgtshift, 1)   % ROW BL1b: the host reads TARGET(-1) at Q1 -- the launch state carries the add-factor, as the projection does
    init{tgtshift{kts,1}} = dseries(init{tgtshift{kts,1}}.data + tgtshift{kts,2}, init.dates(1), tgtshift{kts,1});
end
if ~isempty(tgtshift)   % ROW BL1b: the AUXILIARY lags Dynare built from the targets (e.g. AUX_ENDO_LAG = AU_IB_M_O(-1)) must move with them --
    % the backward simulator rebuilds them, the PF harness reads them from init (measured: PF phase-0 LEG 4 failed 8.5 on AU_KB without this)
    init = feval([M_.fname '.dynamic_set_auxiliary_series'], init, M_.params);
end
if ntshift ~= 0   % R184 (row IR6.2): the employment target's launch STATE carries the add-factor (BL1b's pattern, whole history so no diff jumps)
    for ntv = {'AU_L_O', 'AU_L_TARGET'}
        init{ntv{1}} = dseries(init{ntv{1}}.data + ntshift, init.dates(1), ntv{1});
    end
    init = feval([M_.fname '.dynamic_set_auxiliary_series'], init, M_.params);
end
if nmshift ~= 0   % ROW N1.6b (rebase + AUSPAC_REBASE_NMDEM): the accumulator's launch level, shifted on the STATE so every regime inherits it
    for nmv = {'AU_Q_NM_DEM_L', 'AU_YHAT_NM_DEM'}
        init{nmv{1}} = dseries(init{nmv{1}}.data + nmshift, init.dates(1), nmv{1});
    end
end

% ⭐ ROW DB5.3 (R202, register §1.-772): THE IMPORT-INCOME TERM's REFERENCE. X_AU_RPREF(t) is the reference log import-to-consumer relative price
% of quarter t-1 (apply_import_income_gap.m). On the projection it is THIS baseline's own no-shock path, read from one backward simulation with
% the term switched OFF (au_tgm_on = 0): with the reference equal to that path the term is exactly zero along it, so the term-ON no-shock path
% IS that path (C-Q1 = 0 by construction) and a scenario that leaves this column alone reads only its own relative-price deviation. A forward
% model loaded in M_ cannot be simulated backward: the column then keeps the launch value and the caller is told (diagnostic probes only;
% pf_exhibit_setup and fwd_setup call this function on the base model).
% ⭐ ROW DW1 (register §1.-784) GENERALISES THE FILL: every gap-form term's reference is read from ONE simulation with EVERY such term off
% (au_tgm_on and au_dwei_on): that all-off path is the all-on no-shock path by construction. Separate fills would each read a path that
% still carries the other term (C-Q1 would then fail by the other term's effect). X_AU_PIWEDGE(t) = AU_PI_GAP - AU_BS_PI_GAP of quarter t,
% X_AU_PIWEDGE_L(t) the same of t-1 (apply_dwelling_expected_inflation.m).
jrp = find(strcmp(exon, 'X_AU_RPREF'), 1); jpw = find(strcmp(exon, 'X_AU_PIWEDGE'), 1); jpl = find(strcmp(exon, 'X_AU_PIWEDGE_L'), 1);
jyh = find(strcmp(exon, 'X_AU_YHREF'), 1); jpc = find(strcmp(exon, 'X_AU_PCREF'), 1);   % ROW CT (R404)
jgn = find(strcmp(exon, 'X_AU_NMKXREF'), 1); jgm = find(strcmp(exon, 'X_AU_NMSREF'), 1); jga = find(strcmp(exon, 'X_AU_GAREF'), 1); jse = find(strcmp(exon, 'X_AU_SPREF'), 1); jnr = find(strcmp(exon, 'X_AU_NFREF'), 1);   % REVIEW ROW GM (register §1.-1170): the market share of trend heads, the reference of quarter t-1
if ~isempty(jrp) || ~isempty(jpl)   % R367 (register §1.-1059): keyed on the LAGGED wedge, the one the joint still reads
    gnm = {}; if ~isempty(jrp), gnm{end+1} = 'au_tgm_on'; end; if ~isempty(jgm), gnm{end+1} = 'au_gm_on'; end; if ~isempty(jgn), gnm{end+1} = 'au_gn_on'; end; if ~isempty(jga), gnm{end+1} = 'au_ga_on'; end; if ~isempty(jpl), gnm{end+1} = 'au_dwei_on'; end; if ~isempty(jyh), gnm{end+1} = 'au_cty_on'; gnm{end+1} = 'au_ctw_on'; end
    jbw = find(strcmp(exon, 'X_AU_PBWREF'), 1); if ~isempty(jbw), X0(:, jbw) = X0(:, strcmp(exon, 'AU_PBULK_W')); end   % REVIEW ROW BW (register 1.-1173): the reference is the bulk wedge's own projection, so its deviation is zero on the no-shock path
    jtb = find(strcmp(exon, 'X_AU_TBNREF'), 1); if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end; assert(isempty(jse) == isempty(jnr), 'auspac_baseline ROW EM: one reference without the other'); if ~isempty(jse), gnm{end+1} = 'au_em_on'; gnm{end+1} = 'au_nfw_on'; end; jru = find(strcmp(exon, 'X_AU_RUREF'), 1); if ~isempty(jru), gnm{end+1} = 'au_ru_on'; end   % REVIEW ROW TB (register 1.-1173): off on the reference pass
    jfr = find(strcmp(exon, 'X_AU_FRBREF'), 1); if ~isempty(jfr), gnm{end+1} = 'au_frs_on'; end   % ROW UF (register §1.-1210): the FR-BDF sum off on the reference pass
    jow = find(strcmp(exon, 'X_AU_OWNREF'), 1); if ~isempty(jow), gnm{end+1} = 'au_own_on'; end   % ROW CO8.E1: off on the reference pass
    if ~isempty(jpw), gnm{end+1} = 'au_cei_on'; end   % REVIEW ROW 4.1: the consumption target's expected-inflation deflator, off on the reference pass
    jkd = find(strcmp(exon, 'X_AU_KDREF'), 1); if ~isempty(jkd), gnm{end+1} = 'au_kd_on'; end   % REVIEW ROW KD: the capital-deepening term is off on the reference pass
    jhy = find(strcmp(exon, 'X_AU_HYREF'), 1); if ~isempty(jhy), gnm{end+1} = 'au_hy_on'; end   % ROW A1 (register 1.-1178): the income ratio's potential term is off on the reference pass
    jtx = find(strcmp(exon, 'X_AU_TGXREF'), 1); jtr = find(strcmp(exon, 'X_AU_TGRREF'), 1); if ~isempty(jtx), gnm{end+1} = 'au_trx_on'; end   % ROW TR (register 1.-1179): transfers and the target's add-on take the forms before the row on the reference pass
    jry = find(strcmp(exon, 'X_AU_RYREF'), 1); if ~isempty(jry), gnm{end+1} = 'au_ry_on'; end   % ROW RY (register 1.-1182): residents' property income gross of royalties on the reference pass
    jkh = find(strcmp(exon, 'X_AU_KHREF'), 1); if ~isempty(jkh), gnm{end+1} = 'au_ihk_on'; end   % ROW IHK (candidate): a flow target on the reference pass
    jdw = find(strcmp(exon, 'X_AU_DWHREF'), 1); jyi = find(strcmp(exon, 'X_AU_YHDREF'), 1); if ~isempty(jdw), gnm{end+1} = 'au_dwi_on'; end   % ROW DW (register 1.-1182): the dwelling surplus reaches no household account on the reference pass
    jcw = find(strcmp(exon, 'X_AU_DELSREF'), 1); if ~isempty(jcw), gnm{end+1} = 'au_cwg_on'; end   % ROW CW (programme A3): the wage leg reads the gap's change on the reference pass
    jgk = find(strcmp(exon, 'X_AU_GKREF'), 1); if ~isempty(jgk), gnm{end+1} = 'au_gk_on'; end   % ROW GK (programme A3): the target cumulates non-market potential on the reference pass
    jup = find(strcmp(exon, 'X_AU_BSYUSREF'), 1); if ~isempty(jup), gnm{end+1} = 'au_uipus_on'; end   % ROW UIP (programme A3): the literal alone on the reference pass
    jkn = find(strcmp(exon, 'X_AU_KNMREF'), 1); if ~isempty(jkn), gnm{end+1} = 'au_inv_kn_on'; end   % ROW IKN (programme A3): the scale is trend efficiency labour alone on the reference pass
    jiq = find(strcmp(exon, 'X_AU_QREF'), 1); if ~isempty(jiq), gnm{end+1} = 'au_inv_k_on'; end   % ROW IQ (programme A3): a flow target on the reference pass
    jbr = find(strcmp(exon, 'X_AU_RKBREF'), 1); jbh = find(strcmp(exon, 'X_AU_IBHREF'), 1); assert(isempty(jbr) == isempty(jbh), 'auspac_baseline ROW IBR: one reference without the other'); if ~isempty(jbr), gnm{end+1} = 'au_ibr_on'; end   % ROW IBR (register 1.-1234): pe_ibhat reads the raw levels on the reference pass
    jiy = find(strcmp(exon, 'X_AU_GNMREF'), 1); if ~isempty(jiy), gnm{end+1} = 'au_inv_y_on'; end   % ROW IY (programme A3): the companions read the demand-growth state alone on the reference pass
    % ROW FQ (audit 2 C1): X_AU_QMREF is set BEFORE innov0 is built (above), so the reference pass sees it; it needs no gate
    jh3 = find(strcmp(exon, 'X_AU_HHNREF'), 1); if ~isempty(jh3), gnm{end+1} = 'au_hh3_on'; gnm{end+1} = 'au_hh_np'; end   % ROW HH3 (R458): the target reads the wealth gap and disposable income keeps property income on the reference pass
    jci = find(strcmp(exon, 'X_AU_CITREF'), 1); if ~isempty(jci), gnm{end+1} = 'au_cti_on'; end   % ROW CT (register 1.-1181): company tax is paid by no account on the reference pass
    jpn = [];
    jag = find(strcmp(exon, 'X_AU_AGSREF'), 1); if ~isempty(jag), gnm{end+1} = 'au_ags_on'; end   % REVIEW ROW CO7: the in-transit farm stock is off on the reference pass
    jyp = find(strcmp(exon, 'X_AU_YHPREF'), 1); if ~isempty(jyp), X0(:, jyp) = 0; end   % REVIEW ROW 2.3: the income ratio is a gap on the projection, so its reference there is zero
    if any(strcmp(M_.param_names, 'au_yp_on')), gnm{end+1} = 'au_yp_on'; end   % REVIEW ROW 2.3 (register 1.-1172): the permanent-income term is off on the reference pass, as the income-ratio gap it reads is
    if any(strcmp(M_.param_names, 'au_cyx_on')), gnm{end+1} = 'au_cyx_on'; end   % ROW CO2 (programme CO, register 1.-1174): the income-expectation correction is off on the reference pass, as au_yp_on is; its state AU_YHD reads the same X_AU_YHPREF (zero on the projection), so there is no fill of its own
    ign = zeros(1, numel(gnm));
    for g = 1:numel(gnm), ii = find(strcmp(M_.param_names, gnm{g}), 1); assert(~isempty(ii), 'auspac_baseline ROW DB5.3/DW1: reference column without its gate %s', gnm{g}); ign(g) = ii; end
    if M_.maximum_lead == 0
        p0g = M_.params(ign); M_.params(ign) = 0;
        try
            sref = auspac_simul_bw(init, T, innov0);
        catch errref
            M_.params(ign) = p0g; rethrow(errref);
        end
        M_.params(ign) = p0g;
        ilast = find(sref.dates == last, 1); assert(~isempty(ilast), 'auspac_baseline ROW DB5.3: the reference simulation does not carry the launch quarter');
        if ~isempty(jrp)
            rpp = (sref.AU_P_M_L.data - sref.AU_P_C_L.data)/100;
            X0(:, jrp) = rpp(ilast + (0:T-1));                 % X(t) = RP_noshock(t-1), t = 1..T; X(1) = the realised launch value
            fprintf('auspac_baseline ROW DB5.3: X_AU_RPREF filled from the term-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jrp), T, X0(T, jrp));
        end
        if ~isempty(jpl)
            wd = sref.AU_PI_GAP.data - sref.AU_BS_PI_GAP.data;
            if ~isempty(jpw), X0(:, jpw) = wd(ilast + (1:T)); end; X0(:, jpl) = wd(ilast + (0:T-1));   % R367: X_AU_PIWEDGE no longer declared
            fprintf('auspac_baseline ROW DW1: X_AU_PIWEDGE_L filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jpl), T, X0(T, jpl));
        end
        if ~isempty(jyh)   % ROW CT (R404)
            yd = sref.AU_YH_DIS_REP.data; X0(:, jyh) = yd(ilast + (1:T));
            rr = (sref.AU_P_C_L.data + sref.AU_P_STAR_L.data + sref.AU_PADJ_C.data - sref.AU_P_QNM_L.data)/100; X0(:, jpc) = rr(ilast + (0:T-1));
        end
        if ~isempty(jga)   % REVIEW ROW GA (register §1.-1171): government consumption over its target, the same quarter
            gg = log(sref.AU_G.data) - sref.AU_G_O.data; X0(:, jga) = gg(ilast + (1:T));
            fprintf('auspac_baseline REVIEW ROW GA: X_AU_GAREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jga), T, X0(T, jga));
        end
        if ~isempty(jse)   % ROW EM (R471, register §1.-1206): the spread of quarter t and NFA's gap to its anchor of quarter t-1, on the all-terms-off no-shock path
            spq = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data);
            if any(strcmp(M_.param_names, 'au_em_s'))   % ROW EU (R475, register §1.-1208): the spread the row reads, the rule's rate AU_I_SYS at weight au_em_s
                eus = M_.params(strcmp(M_.param_names, 'au_em_s')); spq = eus*sref.AU_I_SYS.data + (1 - eus)*sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data);
            end
            X0(:, jse) = spq(ilast + (1:T));
            if ~isempty(jru)   % ROW EU: the UIP increment's driver on the all-terms-off no-shock path, so the increment is zero on that path
                rux = sref.AU_RUX.data; X0(:, jru) = rux(ilast + (1:T));
                fprintf('auspac_baseline ROW EU: X_AU_RUREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jru), T, X0(T, jru));
            end
            nfq = sref.AU_NFA_BAR.data - sref.AU_NFA_GDP.data; X0(:, jnr) = nfq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW EM: X_AU_SPREF and X_AU_NFREF filled from the all-terms-off no-shock path (Q1 %.6f / %.4f, Q%d %.6f / %.4f)\n', X0(1, jse), X0(1, jnr), T, X0(T, jse), X0(T, jnr));
            if ~isempty(jfr)   % ROW UF (register §1.-1210): the FR-BDF belief sum of quarter t on the all-terms-off no-shock path, so the sum term is zero on that path
                frs = sref.AU_PV_FRB.data; X0(:, jfr) = frs(ilast + (1:T));
                fprintf('auspac_baseline ROW UF: X_AU_FRBREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jfr), T, X0(T, jfr));
            end
        end
        if ~isempty(jtb)   % REVIEW ROW TB (register 1.-1173): the nominal trade balance less the target-distance object, the same quarter
            tq = sref.AU_TBN_GDP.data - sref.AU_TB_GAP.data; X0(:, jtb) = tq(ilast + (1:T));
            fprintf('auspac_baseline REVIEW ROW TB: X_AU_TBNREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jtb), T, X0(T, jtb));
        end
        if ~isempty(jow)   % ROW CO8.E1: the owners' income on the nominal layer less the gap object, the same quarter
            oq = sref.AU_OWN_N.data - sref.AU_OWN_GAP.data; X0(:, jow) = oq(ilast + (1:T));
            fprintf('auspac_baseline ROW CO8.E1: X_AU_OWNREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jow), T, X0(T, jow));
        end
        if ~isempty(jkd)   % REVIEW ROW KD (register 1.-1173): potential output per efficiency unit of labour, the same quarter
            kq = sref.AU_YSTAR_L.data - sref.AU_ELS_L.data; X0(:, jkd) = kq(ilast + (1:T));
            fprintf('auspac_baseline REVIEW ROW KD: X_AU_KDREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jkd), T, X0(T, jkd));
        end
        if ~isempty(jhy)   % ROW A1 (register 1.-1178): household potential over the efficiency-labour trend, the same quarter
            hq = log(sref.AU_HH_YPOT.data) - sref.AU_ELS_L.data; X0(:, jhy) = hq(ilast + (1:T));
            fprintf('auspac_baseline ROW A1: X_AU_HYREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jhy), T, X0(T, jhy));
        end
        if ~isempty(jtx)   % ROW TR (register 1.-1179): the target's trading-gain term and the resource-driven stabiliser, the same quarter
            assert(~isempty(jtr), 'auspac_baseline ROW TR: X_AU_TGXREF without X_AU_TGRREF');
            tq = sref.AU_TGAIN.data; X0(:, jtx) = tq(ilast + (1:T)); rq = sref.AU_TAU_G_RES.data; X0(:, jtr) = rq(ilast + (1:T));
            fprintf('auspac_baseline ROW TR: X_AU_TGXREF and X_AU_TGRREF filled from the all-terms-off no-shock path (Q1 %.6f / %.6f, Q%d %.6f / %.6f)\n', X0(1, jtx), X0(1, jtr), T, X0(T, jtx), X0(T, jtr));
        end
        if ~isempty(jry)   % ROW RY (register 1.-1182): the royalty base, mining value added over nominal GDP a quarter earlier
            rq = sref.AU_VN_M.data./sref.AU_YEN.data; X0(:, jry) = rq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW RY: X_AU_RYREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jry), T, X0(T, jry));
        end
        if ~isempty(jkh)   % ROW IHK (candidate): the log dwelling stock a quarter earlier
            kq = log(sref.AU_KH.data) - sref.AU_ELS_L.data; X0(:, jkh) = kq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW IHK: X_AU_KHREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jkh), T, X0(T, jkh));
        end
        if ~isempty(jdw)   % ROW DW (register 1.-1182): the dwelling income leg and three-leg disposable income, the same quarter
            assert(~isempty(jyi), 'auspac_baseline ROW DW: X_AU_DWHREF is compiled without X_AU_YHDREF');
            dq = sref.AU_DWH_REAL.data; X0(:, jdw) = dq(ilast + (1:T)); yq = sref.AU_YH_DIS_REP.data; X0(:, jyi) = yq(ilast + (1:T));
            fprintf('auspac_baseline ROW DW: X_AU_DWHREF and X_AU_YHDREF filled from the all-terms-off no-shock path (Q1 %.6f / %.6f)\n', X0(1, jdw), X0(1, jyi));
        end
        if ~isempty(jcw)   % ROW CW (programme A3): the lagged change of the efficient-labour trend
            eq = sref.AU_ELS_L.data; X0(:, jcw) = eq(ilast + (1:T) - 1) - eq(ilast + (1:T) - 2);
            fprintf('auspac_baseline ROW CW: X_AU_DELSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jcw), T, X0(T, jcw));
        end
        if ~isempty(jgk)   % ROW GK (programme A3): the wedge between non-market and aggregate potential growth, the same quarter
            gq = sref.AU_YSTAR_NMK_G.data; ysq = sref.AU_YSTAR_L.data; X0(:, jgk) = gq(ilast + (1:T)) - (ysq(ilast + (1:T)) - ysq(ilast + (1:T) - 1));
            fprintf('auspac_baseline ROW GK: X_AU_GKREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jgk), T, X0(T, jgk));
        end
        if ~isempty(jup)   % ROW UIP (programme A3): the lagged belief US gap
            eq = sref.AU_BS_YHAT_US.data; X0(:, jup) = eq(ilast + (1:T) - 1);
            fprintf('auspac_baseline ROW UIP: X_AU_BSYUSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jup), T, X0(T, jup));
        end
        if ~isempty(jkn)   % ROW IKN (programme A3): the CES capital term of market potential a quarter earlier
            ikp = @(n) M_.params(strcmp(M_.param_names, n)); iks = ikp('au_ces_sigma'); ika = ikp('au_ces_alpha'); ik0 = ikp('au_ces_kl0_nm'); assert(numel([iks ika ik0]) == 3, 'auspac_baseline ROW IKN: a CES parameter not found');
            kq = iks/(iks-1)*log(1 - ika + ika*exp((iks-1)/iks*(log(sref.AU_KB_NM.data) - sref.AU_ELS_L.data - ik0))); X0(:, jkn) = kq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW IKN: X_AU_KNMREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jkn), T, X0(T, jkn));
        end
        if ~isempty(jiq)   % ROW IQ (programme A3): the q gap a quarter earlier
            qq = sref.AU_Q_GAP.data; X0(:, jiq) = qq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW IQ: X_AU_QREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jiq), T, X0(T, jiq));
        end
        if ~isempty(jbr)   % ROW IBR (register 1.-1234): the user-cost gap and the investment companion a quarter earlier
            bq = sref.AU_RKB_GAP.data; X0(:, jbr) = bq(ilast + (0:T-1)); bq = sref.AU_IB_NM_HAT.data; X0(:, jbh) = bq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW IBR: X_AU_RKBREF and X_AU_IBHREF filled from the all-terms-off no-shock path (Q1 %.6f %.6f, Q%d %.6f %.6f)\n', X0(1, jbr), X0(1, jbh), T, X0(T, jbr), X0(T, jbh));
        end
        if ~isempty(jiy)   % ROW IY (programme A3): the level market gap less the demand-growth state, a quarter earlier
            iyw = M_.params(strcmp(M_.param_names, 'au_w_qn_nm')); assert(numel(iyw) == 1, 'auspac_baseline ROW IY: au_w_qn_nm not found');
            gq = sref.AU_YHAT_NM_DEM.data/iyw - sref.AU_YHAT_NM.data; X0(:, jiy) = gq(ilast + (0:T-1));
            fprintf('auspac_baseline ROW IY: X_AU_GNMREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jiy), T, X0(T, jiy));
        end
        % ROW FQ (audit 2 C1): X_AU_QMREF is the exogenous's own projection, set before innov0, not filled from the reference pass
        % ROW HH3 (R458): its six references are filled LAST, from a second pass (below, before the final innov0)
        if ~isempty(jci)   % ROW CT (register 1.-1181): the company-tax gap, the same quarter
            cq = sref.AU_TAU_CIT_GAP.data; X0(:, jci) = cq(ilast + (1:T));
            fprintf('auspac_baseline ROW CT: X_AU_CITREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jci), T, X0(T, jci));
        end
        if ~isempty(jpn)   % ROW GI (register 1.-1181): private net interest income, the same quarter
            pq = sref.AU_PINT.data; X0(:, jpn) = pq(ilast + (1:T));
            fprintf('auspac_baseline ROW GI: X_AU_PINTREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jpn), T, X0(T, jpn));
        end
        if ~isempty(jag)   % REVIEW ROW CO7: farm output less the farm content of farm exports, over trend efficiency, the same quarter
            cxa = M_.params(strcmp(M_.param_names, 'au_ags_cx')); assert(numel(cxa) == 1, 'auspac_baseline ROW CO7: au_ags_cx not found');
            aq = (sref.AU_Q_AG.data - cxa*sref.AU_X_AG.data) ./ exp(sref.AU_ELS_L.data); X0(:, jag) = aq(ilast + (1:T));
            fprintf('auspac_baseline REVIEW ROW CO7: X_AU_AGSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jag), T, X0(T, jag));
        end
        if ~isempty(jgn), gq = sref.AU_NMK_XS.data; X0(:, jgn) = gq(ilast + (0:T-1)); end   % REVIEW ROW GN: the smoothed non-market output of quarter t-1
        if ~isempty(jgm)   % REVIEW ROW GM
            gs = sref.AU_NSTAR_MKT_L.data - sref.AU_NSTAR_L.data; X0(:, jgm) = gs(ilast + (0:T-1));
            fprintf('auspac_baseline REVIEW ROW GM: X_AU_NMSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jgm), T, X0(T, jgm));
        end
        if ~isempty(jh3)   % ROW HH3 (R458): the record's own no-shock path (every other reference filled, only this row's two switches off)
            ih3 = [find(strcmp(M_.param_names, 'au_hh3_on'), 1), find(strcmp(M_.param_names, 'au_hh_np'), 1)]; assert(numel(ih3) == 2, 'auspac_baseline ROW HH3: a switch is not compiled');
            p0h = M_.params(ih3); M_.params(ih3) = 0; h3T = T;
            try
                sh3 = auspac_simul_bw(init, T, dseries(X0, last+1, exon));
            catch errh3   % FIX 1 (full battery HHF1, 2026-11-21): past the share path's length row IOC2 HOLDS AU_SDN_S, the on-model path leaves the balanced path and no solver reaches Q700
                if ~(exist('n3', 'var') && strcmp(srcS, 'sdn_share_path.txt') && n3 < T), M_.params(ih3) = p0h; rethrow(errh3); end
                h3T = n3;
                try
                    sh3 = auspac_simul_bw(init, h3T, dseries(X0(1:h3T, :), last+1, exon));
                catch errh3b
                    M_.params(ih3) = p0h; rethrow(errh3b);
                end
                fprintf('auspac_baseline ROW HH3: the second pass does NOT solve to Q%d; solved to Q%d (the share path''s length), and the six references beyond it continue on the all-terms-off path, joined at Q%d\n', T, h3T, h3T);
            end
            M_.params(ih3) = p0h; ih3l = find(sh3.dates == last, 1); assert(~isempty(ih3l), 'auspac_baseline ROW HH3: the second pass does not carry the launch quarter');
            h3s = {'AU_HH_NLA', 'X_AU_HHNREF'; 'AU_HH_IFA', 'X_AU_HHIREF'; 'AU_HH_HA', 'X_AU_HHHREF'; 'AU_WEALTH_GAP', 'X_AU_HHWREF'};
            for h3k = 1:4, h3q = sh3.(h3s{h3k, 1}).data; X0(1:h3T, strcmp(exon, h3s{h3k, 2})) = h3q(ih3l + (0:h3T-1)); end
            h3q = sh3.AU_HH_YNP.data; X0(1:h3T, strcmp(exon, 'X_AU_HHYREF')) = h3q(ih3l + (1:h3T)); h3q = sh3.AU_YH_DIS_REP.data; X0(1:h3T, strcmp(exon, 'X_AU_HHDREF')) = h3q(ih3l + (1:h3T));
            if h3T < T   % FIX 1, the continuation: the all-terms-off path's object, shifted to join the second pass at Q(h3T); a PF caller reads no row beyond its own horizon
                h3c = [h3s, {0; 0; 0; 0}; {'AU_HH_YNP', 'X_AU_HHYREF', 1; 'AU_YH_DIS_REP', 'X_AU_HHDREF', 1}];
                for h3k = 1:6
                    h3q = sref.(h3c{h3k, 1}).data; h3j = strcmp(exon, h3c{h3k, 2}); h3o = ilast + h3c{h3k, 3};
                    X0(h3T+1:T, h3j) = h3q(h3o + (h3T:T-1)) + (X0(h3T, h3j) - h3q(h3o + h3T - 1));
                end
            end
            fprintf('auspac_baseline ROW HH3: six references filled from the record''s own no-shock path, a second pass (wealth gap Q2 %.6f, non-property income Q%d %.6f)\n', X0(2, strcmp(exon, 'X_AU_HHWREF')), T, X0(T, strcmp(exon, 'X_AU_HHYREF')));
        end
        innov0 = dseries(X0, last+1, exon);
    else
        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded -- X_AU_RPREF held at its launch value %.6f (no backward reference simulation)\n', X0(1, jrp)); end
        if ~isempty(jpl), fprintf('auspac_baseline ROW DW1: a forward model is loaded -- X_AU_PIWEDGE(_L) held at their launch values (no backward reference simulation)\n'); end
    end
end

% THE RESOLVED DESCRIPTION (§1.-119). Built from the variables the body actually used, at the
% end of the body, so it cannot describe anything other than this call. `eff_regime` and `rest_g`
% are only resolved inside `if opts.trend`, so they are reported as 'n/a' when trend is off —
% stating "the option did not apply" rather than quoting a default that never ran.
desc = struct('res_carry', res_carry, 'res_window', res_window, 'res_decay', res_decay, ...
              'trend', opts.trend, 'eff_regime', 'n/a', 'rest_g', 'n/a', 'nsup_mode', 'n/a', ...
              'qm_trend_mode', 'n/a', 'wdr_dedrift_mode', 'n/a', 'iad_dedrift_mode', 'n/a', ...
              'qnm_dedrift_mode', 'n/a');
desc.residuals = residuals;   % ROW DH6.2 (register 1.-675): the inverted residual HISTORY, for the scenario tool's DIAGNOSTIC bootstrap fan; changes no number
if opts.trend
    desc.eff_regime = effreg;
    desc.rest_g     = restg;
    desc.nsup_mode  = nsupmode;
    desc.qm_trend_mode = qmmode;
    desc.wdr_dedrift_mode = wdrded;
    desc.iad_dedrift_mode = iadded;
    desc.qnm_dedrift_mode = qnmded;
end
end
