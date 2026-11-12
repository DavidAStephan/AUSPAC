function [pes, tbl] = pf_termpe(binfo, Y, mlP, Tn, mode)
% pf_termpe — AUSPAC's PF TERMINAL CONDITION for the forward expectation states,
% derived from the model's own no-shock path. Register §1.-81.
%
%   [pes, tbl] = pf_termpe(binfo, Y, mlP, Tn)          % mode 'own' (DEFAULT since row 4b-M5)
%   [pes, tbl] = pf_termpe(binfo, Y, mlP, Tn, 'typed') % the pre-4b-M5 two-rate classifier, kept as a CONTROL
%   [pes, tbl] = pf_termpe(binfo, Y, mlP, Tn, 'tail')  % the 2026-08-30-retired tail estimate, comparison only
%   tbl        = pf_termpe('--last')                   % the LAST table computed, refused or not (band instrument)
%
% THE OBJECT. `build_joint_mce` rewrites every PAC host to production's m=1 recursion
%
%     PE_t = (1-ec)*beta*PE_{t+1} + ec*(TARGET_t - TARGET_{t-1})
%
% whose forward solution is  PE_t = sum_k ((1-ec)*beta)^k * ec * dTARGET_{t+k}.  §1.-80
% pinned PE_{T+1} = 0. That is the correct terminal condition for a STATIONARY target and
% the wrong one here: AUSPAC is in dd/LEVELS space and its targets DRIFT (§1.-72 — no
% balanced growth path), so for a target growing at g the stationary expectation is
%
%     PE* = ec*g / (1 - (1-ec)*beta)
%
% and a wrong terminal value decays backward at (1-ec)*beta per quarter.
%
% ⛔ [SUPERSEDED 2026-08-24 by commit 764c55ae (§1.-157); CAUGHT 2026-09-07, ladder row 5.6f,
% register §1.-354] this sentence continued: "which at beta = 0.98 and AUSPAC's own estimated
% speeds is slow — half-lives of 4 to 14 quarters, so at the slow end a terminal error is still
% 13% of itself 40 quarters earlier."
%
% ⭐⭐ IT WAS TRUE WHEN IT WAS WRITTEN. At cdcb0908 (2026-08-21, §1.-81) this file's own
% consumption_joint_mce.mod carried TEN PE hosts on AUSPAC's ESTIMATED ec speeds, whose
% slowest was au_ecm_pac_g = 0.0283618. That band is [4.26, 14.15] quarters and the slow end
% keeps 14.1 % of a terminal error over forty quarters — "4 to 14", and 13 % for 14.1 %.
% It stopped being true at 764c55ae, which RE-PINNED the ec speeds to production's values and
% cut the host set from ten to six IN ONE COMMIT. Nothing re-read this paragraph for three
% weeks; §1.-350's terminal-window probe is what finally compared it to the model.
% ⭐ THE RE-PIN WAS A FACTOR-OF-THREE MOVE AT THE SLOW END, NOT A NUDGE: on today's parameters
% a 14-quarter half-life needs ec = 0.028882, which is below every MCE HOST's ec; across all
% ten au_ecm_pac_* (four of which are no longer MCE hosts) the band tops out at 34.310 q -- the wage host, au_ecm_pac_w = 0 since programme WP3 (the wage law is no longer a PAC host, so only beta discounts it);
% among the non-zero speeds it is 9.695 q at the dwelling, government-consumption and market VA price hosts (au_ecm_pac_ih, _g and _pq, all 0.05); it was 15.268 q at the IMPORTS host (au_ecm_pac_m 0.0249) from row SP.M8
% [superseded 2026-10-24, row SP.H2aR5: on the import-price data the speed re-estimates at 0.128], and 9.989 q before [superseded 2026-10-22, row SP.M8]. So the old MCE band cannot be recovered by a re-count of hosts — it needs the old SPEEDS.
% ⚠ SO THE DEFECT IS NOT A SLIP IN THE ARITHMETIC — IT IS THAT A CORRECT SENTENCE WENT ON
% STANDING AFTER THE NUMBERS UNDER IT MOVED, which is the failure mode CLAUDE.md names as this
% project's dominant one. That is why the replacement below is CHECKED rather than merely
% corrected: PHASE 6 RE-ESTIMATES THESE SAME ec SPEEDS, so a fresh constant typed here would
% be one re-pin away from repeating it exactly.
%
% ⭐ WHAT IT ACTUALLY IS. NEVER TYPED TWICE: CHECK MF's S5 (check_mce_form.py) re-derives this
% band from the GENERATED consumption_joint_mce.mod's own PE_MCE_ recursion lines and FAILS if
% the numbers written here drift from it — which is what makes them safe to write down at all
% while Phase 6 re-estimates the very ec speeds they are made of.
%
%     half-life = ln(2) / (-ln((1-ec)*beta))   —   DERIVED BAND [1.839, 13.682] quarters
%
% across the six MCE hosts at beta = 0.98 (fastest AU_L_MKT, ec = 0.3000; slowest AU_IB_M, ec = 0.0300
% [REVIEW ROWS 3.4 and 1.5, register 1.-1169, 2026-11-11: the hours host 0.5034 -> 0.30 and the mining host 0.1269 -> 0.03; before them the slowest was AU_PQ_NM at 0.0500, tied with AU_IH]),
% so the slow end retains 13.180 % of a terminal error 40 quarters
% earlier, and 36.30 % of it 20 quarters earlier; one of the six retain under 1 % at 20 quarters [ROW SP.L1: was three -- dwellings left that set; the market VA price host left it on 2026-11-08].
%
% ⚠ THE RE-PIN ALSO SHORTENED THE REACH, AND WHAT THAT COSTS §1.-81 IS NOT SETTLED HERE.
% MEASURED at §1.-81 on the converged T=80 path: every one of the ten PE states is dragged
% essentially to zero by its own terminal quarter (|PE_T - PE*|/|PE*| between 0.89 and 1.18
% across the ten hosts), so the mis-specification is real and visible inside the window, not
% confined to the last few quarters. THAT MEASUREMENT WAS SOUND AT ITS VINTAGE and is not
% touched. What changed is the OTHER half of the argument: at [4.26, 14.15] q an error at T
% still carried into the middle of the window, and at [1.839, 13.682] q it carries less (the slowest host keeps
% about a third of it 20 quarters back; it was about a quarter at the [0.962, 9.695] q band before review rows 3.4 and 1.5; ROW SP.L1 -- it was 15.64 % at the [0.871, 7.471] q band).
% ⛔ AND "REACH" HERE IS ONLY THE RECURSION'S OWN EIGENVALUE (1-ec)*beta — a PE error also
% reaches the window through the LEVEL equations the host feeds, which this arithmetic cannot
% see. So how far inside the window an error of §1.-81's SIZE is actually visible under the
% re-pinned speeds is OPEN, filed as ladder row 5.6g, and asserted in neither direction here.
% ⚠ [VINTAGE] "ten PE states" is §1.-81's host count. The live build_joint_mce rewrites SIX
% (derived, consumption_joint_mce.mod); the 0.89-1.18 ratio has not been re-measured on them.
%
% ⚠ WHAT IT IS *NOT*. It is NOT why the 2T solve failed — that was an absolute
% convergence wall below the double-precision floor (`pf_solve_auspac`'s header). §1.-80
% named the terminal condition by elimination and the elimination was wrong. It is fixed
% here because it is wrong, not because it was the blocker.
%
% ⚠ g IS MEASURED, NEVER TYPED, and it is measured from THAT HOST'S OWN TARGET on the
% AUSPAC's own no-shock baseline — the §1.-70 pinning doctrine ("pin to the model's own
% sustained moments") applied to a boundary condition.
%
% INPUTS   binfo  from build_joint_mce (hosts, ec parameter names, target names, beta,
%                 and since row 4b-M5 the TREND HALF each host's GN term names: binfo.trend)
%          Y      a converged no-shock endo_simul, ny x (mlP+Tn+mldP)
% OUTPUTS  pes    terminal PE, ordered as find(startsWith(M_.endo_names,'PE_MCE_'))
%          tbl    per-host record, for the report
%
% ⭐⭐⭐ ROW 4b-M5 (2026-09-03, register §1.-292 measurement / §1.-293 landing; T18) — g IS THE
% DRIFT OF EACH HOST's OWN TREND HALF, AND THE REFUSAL TESTS THAT A SUSTAINED DRIFT EXISTS.
%
% WHAT WAS WRONG WITH THE TYPED RATES, MEASURED (probes/pf_price_host_rate_probe_report.txt):
%   * the price target AU_PQ_TARGET's drift on the shipped no-shock path is 1.3509e-2/q — its
%     TREND HALF AU_PQ_O's to 4.7e-7, sustained across four windows (spread 0.02) — and sits
%     ABOVE both typed rates (gR 5.560e-3, gN 1.181e-2; p = 1.27). Moving the price host's
%     terminal pin to gP = au_pi_ss/100, gR or 0 moved that drift by 1e-17: the drift is the
%     JOINT MODEL's on the SHIPPED BASELINE (54 % of its excess over pi_ss is the PF transform
%     on that baseline, 83 % goes with the carried residuals as a set, 19 % with the omega_pibar
%     loop, 17 % survives a residual-free path), NOT the instrument's. Referred up (§8 R9).
%   * so the typed classifier was pinning PE* to a rate the path does not sustain — the price
%     host 12.6 % LOW (1.181e-2 for 1.351e-2) and employment 45.9 % HIGH (5.560e-3 for the
%     AU_NSTAR_L trend's 3.810e-3; T18's original case) — and it REFUSED row 2.2's 1.518e-2
%     (L22B) for sitting near NEITHER typed rate, which is not a statement about PE*'s safety.
% WHAT IT IS NOW. build_joint_mce reads, off each compiled host, the argument of its
% growth-neutrality term `pac_<x>_growth_neutrality_correction*diff(<TREND>(-1))` — the
% target's trend half (AU_HH_OCOR_L, AU_IB_M_O, AU_IB_NM_O, AU_IH_O, AU_N_O, AU_PQ_O), the
% object production itself declares the host must grow with. g = that half's drift over the
% classifier's own early window (unchanged: 25-50 % of the path). The refusal (pf_own_rate,
% a PURE function with its own self-test) has two walls, both PINNED and printed every run:
%   GAP WALL     |gObs - gOwn| < 0.45*au_pi_ss/100   the gap half carries no drift. ⚠ THE WIDTH IS
%                THE OLD WALL's, UNCHANGED (0.45*(gN-gR) = 0.45*au_pi_ss/100); the CENTRE is now
%                the host's own named rate. Not a wider wall (§1.-249).
%   SPREAD WALL  the trend half's drift over windows 13-25 / 38-50 / 63-75 % agrees to within
%                spread/|mean| < 0.30 — a constant terminal condition EXISTS. This is the hazard
%                the typed test was standing in for. Derivation of 0.30 in pf_own_rate's header.
% The typed rates gR / gN and p = (gObs-gR)/(gN-gR) are STILL COMPUTED AND REPORTED on every
% row: p is what the band instrument (pf_spiral_present, §1.-248) reads, and the price host's
% p is the number the nominal-anchor ruling (R9) is about. They no longer decide the pin.
% ⚖ §1.-248(4) ("pf_termpe's OWN 0.45 CLASSIFIER IS NOT TO BE CHANGED") was the boundary of THAT
% stage's authorisation (the band instrument). It is SUPERSEDED for this change by ledger row
% 4b-M5's acceptance ("classify the price host on its own target law", §1.-290) and the
% principal's session instruction of 2026-09-03; recorded at §1.-293, not assumed.
% ⚠ THE REFUSAL NOW COMES AFTER EVERY HOST IS TABLED (the old one threw at the first host, so
% later rows were never printed), and the table survives in pf_termpe('--last') so the band
% instrument can still read p on a refused path.
%
% [superseded 2026-09-03, row 4b-M5 — kept as mode 'typed', a CONTROL that must reproduce the
% pre-4b-M5 lines byte-for-byte] ⭐⭐⭐ STRUCTURAL MODE (2026-08-30) — DEFAULT ON. `g` FROM THE
% MODEL'S BALANCED GROWTH PATH, NOT FROM THE PATH'S TAIL, AND THE OLD MODE IS RETAINED FOR
% COMPARISON. ⛔ WHY THE TAIL MEASUREMENT IS CIRCULAR, MEASURED NOT ARGUED. `g` was the mean
% drift over the LAST 20 quarters -- the part of the path that has drifted FURTHEST from
% balanced growth. On the 2T = 400 no-shock path the price target's tail drift was ~2.9e-3
% while its balanced value was ~1.155e-2, so PE* was pinned FOUR TIMES TOO SMALL, which drags
% the path down, which lowers the tail drift, which lowers PE* again. ⭐ THE BALANCED RATE IS
% MEASURED AND EXACT ON THE NO-SHOCK PATH. AU_ELS_L -- effective labour supply -- drifts at a
% constant rate with a four-window spread of 0.00. A NOMINAL host adds au_pi_ss/100. ⛔ THE
% FIRST VERSION OF THIS COMMENT CALLED AU_ELS_L "EXOGENOUS" AND CHECK T REFUTED IT: its closure
% reaches the endogenous AU_UBAR_EFF and AU_USTAR_GAP. The derivation needs a constant drift ON
% THE NO-SHOCK PATH, which the assert tests at run time. ⚠ CLASSIFICATION WAS MEASURED AND
% ASSERTED, NOT HARDCODED BY NAME: each host's own drift, read in an EARLY window (25-50 % of
% the path), had to sit unambiguously nearer g_real or g_real + pi_ss.
global M_
persistent LASTTBL
if nargin >= 1 && (ischar(binfo) || isstring(binfo)) && strcmp(char(binfo), '--last')
    pes = LASTTBL; tbl = LASTTBL; return;
end
if nargin < 5 || isempty(mode), mode = 'own'; end
if strcmp(mode, 'structural'), mode = 'typed'; end   % the pre-4b-M5 name, accepted, [superseded]
assert(any(strcmp(mode, {'own', 'typed', 'tail'})), 'pf_termpe: unknown mode ''%s''', mode);
ipe = find(startsWith(M_.endo_names, 'PE_MCE_'));
pes = zeros(numel(ipe), 1);
% ⛔ the initialiser must carry EVERY field the assignment below sets, or MATLAB refuses with
% "Subscripted assignment between dissimilar structures" -- which is exactly how g_tail/mode
% failed on their first run. ⭐ §1.-248 added `p`, `gObs`, `gR`, `gN` (purely additive reporting);
% row 4b-M5 adds `gOwn`, `trend`, `gapdrift`, `spread`, `spreadR4`, `late`, `fourT`, `fourR`,
% `dist_typed`, `cls_typed`, `refused`, `msg`. ⚠ FOUR NORMALISATIONS TRAVEL IN THIS TABLE, EACH
% LABELLED (trap 40): `gObs`/`gOwn`/`gR`/`gN` are DRIFTS in log points per quarter; `p` is a
% FRACTION OF THE GAP between the typed rates; `dist` is |gObs-gOwn| normalised to the GAP WALL
% (`dist_typed` the old min-distance normalised to the same width); `spread` is a RATIO of the
% trend half's window drifts. They are not interchangeable.
tbl = struct('host', {}, 'ec', {}, 'g', {}, 'pestar', {}, 'pe_T_zeroterm', {}, ...
             'g_tail', {}, 'mode', {}, 'dist', {}, 'cls', {}, ...
             'p', {}, 'gObs', {}, 'gR', {}, 'gN', {}, ...
             'gOwn', {}, 'trend', {}, 'gapdrift', {}, 'spread', {}, 'spreadR4', {}, 'late', {}, ...
             'fourT', {}, 'fourR', {}, 'dist_typed', {}, 'cls_typed', {}, 'refused', {}, 'msg', {});
if strcmp(mode, 'own')
    assert(isfield(binfo, 'trend') && numel(binfo.trend) == binfo.n_hosts, ...
        ['pf_termpe: mode ''own'' needs binfo.trend (the trend half each host''s GN term names) -- ' ...
         'rebuild with the row 4b-M5 build_joint_mce']);
end
% the typed rates, computed ONCE per call and reported on every row (they decide the pin only
% in mode 'typed')
iELS = find(strcmp(M_.endo_names, 'AU_ELS_L'), 1);
assert(~isempty(iELS), ...
    ['pf_termpe: AU_ELS_L is not in the MCE model, so AUSPAC''s real balanced growth rate ' ...
     'cannot be read (it anchors the REPORTED typed rates and the band instrument''s p).']);
dE = diff(Y(iELS, mlP+(1:Tn)));
gR = mean(dE);
assert(std(dE) < 1e-9, ...
    ['pf_termpe: AU_ELS_L''s drift is NOT constant (std %.3e), so it is no longer a clean trend and ' ...
     'cannot anchor the typed rates. Re-derive before trusting p.'], std(dE));
pss = M_.params(strcmp(M_.param_names, 'au_pi_ss'));
gN  = gR + pss/100;
gap = abs(gN - gR);
refusals = {};
for k = 1:binfo.n_hosts
    pv = sprintf('PE_MCE_%s', binfo.hosts{k});
    iP = find(strcmp(M_.endo_names, pv), 1);
    iT = find(strcmp(M_.endo_names, binfo.target{k}), 1);
    ec = M_.params(strcmp(M_.param_names, binfo.ec{k}));
    tgt = Y(iT, mlP+(1:Tn));
    dT  = diff(tgt);
    K   = min(20, numel(dT));
    g_tail = mean(dT(end-K+1:end));                 % the OLD, self-referential estimate
    % the typed-rate diagnostics (the pre-4b-M5 classifier's numbers), on every row
    w    = round(0.25*Tn):round(0.50*Tn);
    gObs = mean(dT(w(w <= numel(dT))));
    if abs(gObs - gR) <= abs(gObs - gN), cls_typed = 'REAL'; g_typed = gR; else, cls_typed = 'NOMINAL'; g_typed = gN; end
    dist_typed = min(abs(gObs-gR), abs(gObs-gN)) / (0.45*gap);
    p = (gObs - gR)/(gN - gR);
    r = struct('gOwn', NaN, 'trend', '', 'gapdrift', NaN, 'spread', NaN, 'spreadR4', NaN, 'late', NaN, ...
               'fourT', [], 'fourR', [], 'refused', false, 'msg', '');
    switch mode
        case 'own'
            iR = find(strcmp(M_.endo_names, binfo.trend{k}), 1);
            assert(~isempty(iR), 'pf_termpe: trend half %s of host %s is not in the MCE model', binfo.trend{k}, binfo.hosts{k});
            dR = diff(Y(iR, mlP+(1:Tn)));
            o  = pf_own_rate(dT, dR, Tn, pss);
            g  = o.gOwn; gdist = o.dist; gcls = 'OWN';
            r.gOwn = o.gOwn; r.trend = binfo.trend{k}; r.gapdrift = o.gapdrift; r.spread = o.spread;
            r.spreadR4 = o.spreadR4; r.late = o.late; r.fourT = o.fourT; r.fourR = o.fourR;
            r.refused = ~o.ok; r.msg = o.msg;
            % the margin line, printed on SUCCESS too (§1.-228's doctrine): the driver greps
            % 'pf_termpe: AU_PQ_NM' in every <TAG>_pf.log
            fprintf(['pf_termpe: %s (%s) gObs %+.4e own %+.4e [%s] -> %s (gap-drift %.3f of the wall, ' ...
                     'spread %.3f/%.2f; typed p %+.5f, nearest typed %s at %.3f of the wall)\n'], ...
                    binfo.hosts{k}, binfo.target{k}, gObs, o.gOwn, binfo.trend{k}, ...
                    tern(o.ok, 'OWN', 'REFUSED'), o.dist, o.spread, o.SPRW, p, cls_typed, dist_typed);
            if ~o.ok
                refusals{end+1} = sprintf(['host %s (target %s, trend half %s): %s\n  DRIFT PROFILE target [%s] trend [%s] ' ...
                                           '(windows 13-25/38-50/63-75/87-99 %%); late 75-95 %% %+.4e; tail 20q %+.4e; typed p %+.5f'], ...
                                          binfo.hosts{k}, binfo.target{k}, binfo.trend{k}, o.msg, ...
                                          sprintf('%+.4e ', o.fourT), sprintf('%+.4e ', o.fourR), o.late, o.tail, p); %#ok<AGROW>
            end
        case 'typed'
            % [superseded 2026-09-03] the pre-4b-M5 classifier, VERBATIM in its logic: a CONTROL
            % that must reproduce the old lines on the old inputs.
            [g, gdist, gcls] = pf_bgp_drift_typed(dT, Tn, binfo.hosts{k}, binfo.target{k}, gR, gN, gap);
        otherwise
            g = g_tail; gdist = NaN; gcls = 'tail';
    end
    aa  = (1-ec)*binfo.beta;
    ps  = ec*g/(1-aa);
    j   = find(ipe == iP, 1);
    assert(~isempty(j), 'pf_termpe: %s is not in the PE index set', pv);
    pes(j) = ps;
    tbl(end+1) = struct('host', binfo.hosts{k}, 'ec', ec, 'g', g, 'pestar', ps, ...
                        'pe_T_zeroterm', Y(iP, mlP+Tn), 'g_tail', g_tail, 'mode', mode, ...
                        'dist', gdist, 'cls', gcls, ...
                        'p', p, 'gObs', gObs, 'gR', gR, 'gN', gN, ...
                        'gOwn', r.gOwn, 'trend', r.trend, 'gapdrift', r.gapdrift, 'spread', r.spread, ...
                        'spreadR4', r.spreadR4, 'late', r.late, 'fourT', r.fourT, 'fourR', r.fourR, ...
                        'dist_typed', dist_typed, 'cls_typed', cls_typed, 'refused', r.refused, 'msg', r.msg); %#ok<AGROW>
end
LASTTBL = tbl;
if ~isempty(refusals)
    % the profile is printed INTO the error so a failing battery run is itself the measurement
    error(['pf_termpe REFUSED (own-rate classifier, row 4b-M5): PE* must not be pinned by this route until ' ...
           'understood. %d host(s):\n%s'], numel(refusals), strjoin(refusals, newline));
end

% ---- [superseded 2026-09-03, row 4b-M5] the typed two-rate classifier, kept as mode 'typed' ----
    function [g, dist, cls] = pf_bgp_drift_typed(dT, Tn, hostnm, tgtnm, gR, gN, gap)
        w   = round(0.25*Tn):round(0.50*Tn);
        gObs = mean(dT(w(w <= numel(dT))));
        if abs(gObs - gR) <= abs(gObs - gN), g = gR; else, g = gN; end
        if g == gR, cls = 'REAL'; else, cls = 'NOMINAL'; end
        dist = min(abs(gObs-gR), abs(gObs-gN)) / (0.45*gap);
        fprintf('pf_termpe: %s (%s) gObs %+.4e -> %s (distance %.3f of the 0.45 wall, p %.5f)\n', ...
                hostnm, tgtnm, gObs, cls, dist, (gObs - gR)/(gN - gR));
        if ~(min(abs(gObs-gR), abs(gObs-gN)) < 0.45*gap)
            wins = [0.10 0.25; 0.25 0.50; 0.50 0.75; 0.75 0.95];
            prof = '';
            for wi = 1:size(wins,1)
                ww = round(wins(wi,1)*Tn):round(wins(wi,2)*Tn);
                ww = ww(ww >= 1 & ww <= numel(dT));
                prof = sprintf('%s  [%3.0f-%3.0f%%%%] %+.4e', prof, 100*wins(wi,1), 100*wins(wi,2), mean(dT(ww)));
            end
            error(['pf_termpe: host %s (target %s): early-window drift (%.4e) is near NEITHER the real BGP ' ...
                   'rate (%.4e) nor the nominal one (%.4e). Classification unsafe; PE* must not be pinned by ' ...
                   'this route until understood. DRIFT PROFILE:%s  [tail 20q] %+.4e'], ...
                  hostnm, tgtnm, gObs, gR, gN, prof, mean(dT(end-min(19,numel(dT)-1):end)));
        end
    end
    function s = tern(c, a, b)
        if c, s = a; else, s = b; end
    end
end
