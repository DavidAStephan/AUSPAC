% phase_attribution — closing DRIVER CRITERION 1 for the twenty-five legs `shock_battery`
% returned as UNATTRIBUTED — NEW FINDING.
%
% Rules: `DECISION_RULE_P41.md` built it; **`DECISION_RULE_P42.md` fixed it**. Both
% pre-registered, neither edited after its run.
%
% ⛔⛔ WHAT P41's VERSION GOT WRONG, AND WHY THE FIX IS STRUCTURAL RATHER THAN CAREFUL.
% P41 decomposed a linear filter into its own terms INCLUDING the autoregressive lag — and on
% FIFTEEN of sixteen legs the lag WON (`au_u_rho*AU_U_GAP(-1)` 83.2 %,
% `au_taylor_rho*AU_I_GAP(-1)` 96.1 %). The instrument then printed "its phase is a DERIVED
% CONSEQUENCE of `au_u_rho*AU_U_GAP(-1)`'s phase", which says THIS LEG PEAKS LATE BECAUSE IT
% PEAKED LATE LAST QUARTER. A restatement, not an attribution.
% ⚠⚠ AND P41's OWN (M) GUARD COULD NOT SEE IT. (M) fires when NO contributor reaches 50 %;
% here one reached 96 % — maximally confident and maximally uninformative. **A SHARE THRESHOLD
% CANNOT DISTINGUISH A SOURCE FROM A PROPAGATION MECHANISM**; only the equation's structure can.
% Third instance in this chain of a device meant to remove one wall's influence re-creating it
% somewhere else (§1.-111, §1.-116, §1.-117).
%
% THE FIX, TWO PARTS.
%
% (1) CONVOLUTION FORM. For `y_t = rho*y_{t-1} + sum_j c_j*x_{j,t}` started from `y_0 = 0` — true
%     here, because every path is a DIFFERENCE of two simulations that coincide before Q1 — the
%     solution is exactly
%             y_t = sum_{k>=0} rho^k * sum_j c_j * x_{j,t-k}
%     so each DRIVER's contribution is its own discounted convolution, and THESE SUM TO y_t
%     EXACTLY with no own-lag term at all. The autoregression does not vanish; it sits INSIDE
%     each driver's weight as rho^k, which is where it belongs — it shapes WHEN the driver
%     arrives, and the driver decides WHAT arrives. Still an exact identity, so the self-assert
%     survives and is STRONGER (it must now hold over the whole horizon, not one quarter).
%
% (2) THE CLOSURE IS FOLLOWED TRANSITIVELY, which is §1.-125's ACTUAL device. §1.-125 did not
%     stop at one level: it classified on a DERIVED REFERENCE CLOSURE — the README's words are
%     "a component whose derived reference closure reaches an AUSPAC PAC host". So each dominant
%     driver is decomposed in turn until the chain terminates at an AUSPAC PAC HOST or an
%     EXOGENOUS, and the attribution is the TERMINAL's own already-ruled verdict, reached by a
%     computed path.
%
% ⚠⚠⚠ THE NODE TABLE IS HAND-TRANSCRIBED FROM THE COMPILED MODEL, WHICH IS THE PASS-31 FAILURE
% MODE ("a typed classification INSIDE AN INSTRUMENT is this repo's dominant failure mode
% wearing a lab coat"). THE MITIGATION IS STRUCTURAL, NOT CARE: every node asserts that its own
% decomposition reproduces its own left-hand side, over the full horizon, against a floor
% DERIVED from the solver. A MIS-TRANSCRIBED NODE FAILS ITS OWN IDENTITY CHECK AND STOPS THE
% RUN. A wrong table cannot pass silently.
%
% ⭑⭑ AND THE WALL IS DERIVED, NOT TYPED — P42's FIRST VERSION USED A FLAT 1e-8 RELATIVE WALL
% AND IT FIRED ON A NODE THAT WAS CORRECT (rule P43 §0). `auspac_baseline` pins `dynatol.f = 1e-9`,
% an ABSOLUTE Newton tolerance (§1.-73), so each simulation satisfies every equation only to
% ~1e-9 and a node amplifies that by its own coefficient scale K. `AU_PI_GAP` carries a 100x
% unit bridge (%/q against a log level), K = 101, floor ~2e-7 — and its measured error is
% 8.7e-08. THE SAME 8.7174e-08 APPEARED UNDER THREE DIFFERENT SHOCKS, which is what identified
% it: three arms cannot share an error to five significant figures unless it comes from the one
% thing they share, the BASELINE solve. §1.-81's own device, applied in the other direction —
% there, an ABSOLUTE wall below the fp floor was replaced by a derived one; here, a RELATIVE
% wall below the SOLVER floor is.
% ⚠ THE WALL KEEPS ITS TEETH: a dropped x100, a wrong sign or a missing term is wrong by an
% O(1) fraction of the terms — ~1e-2 here, FIVE ORDERS above the derived floor.
%
% THE CLASSES, and the two that make this non-vacuous:
%   (I)  IDENTITY-INHERITED   shape 1/2; the chain reaches a terminal, whose ruled verdict IS
%                             the attribution
%   (H)  HOST — UPSTREAM      shape 3; the TARGET itself peaks after the certified quarter
%   (H)  HOST — SPEED         shape 3; the target is in time and the host is not
%   (S)  SIGN, LOCALISED      a tier-1 miss carried by one named, opposite-signed component
%   (M)  MULTI-SOURCE         ⛔ NOT LOCALISED — no contributor reaches the pre-registered bar
%   (O)  OPEN CHAIN           ⛔ the closure did not terminate within the hop limit
% ⭑ (M) AND (O) ARE THE POINT. A classifier that cannot say "I did not localise it" attributes
% everything and measures nothing. Both bars are fixed in the rules, before the run.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path. Judge by
% phase_attribution_report.txt's final token, never the exit code.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'phase_attribution: CWD must be auspac/model');
root    = fileparts(pwd);
repo    = fileparts(root);
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
report  = fullfile(root, 'parity', 'phase_attribution_report.txt');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC STAGE 1b — MEASURED ATTRIBUTION for the legs shock_battery left UNATTRIBUTED\n');
frep('rules DECISION_RULE_P41.md (built it) + DECISION_RULE_P42.md (fixed it), both\n');
frep('pre-registered and neither edited after its run\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

global options_
BAR    = 0.50;    % rule P41 §3, fixed before the run and NOT moved
MAXHOP = 6;       % rule P42 K3: a chain that does not terminate in six hops is (O) OPEN
T      = 200;
IX     = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');

[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
frep('\nbaseline: T = %d from %s ; res_carry ''%s'' / window %d / decay %.3g ; trend %s\n', ...
     T, char(last+1), bdesc.res_carry, bdesc.res_window, bdesc.res_decay, string(bdesc.trend));

% ================================================== RULE P43-A: THE FALSIFIER, RUN FIRST
% ⛔ THE SOLVER ACCOUNT IN P43 §0 IS AN INFERENCE FROM THREE IDENTICAL NUMBERS, AND §1.-107 SAYS
% THAT IS NOT ENOUGH: "a DIAGNOSTIC MUST REPRODUCE THE FAILURE before it may explain it." So the
% claim is measured directly, on the BASELINE path alone with NO differencing. If the account is
% right this single number is of the same order as the shared error the three arms carry. If it
% comes back at MACHINE PRECISION the account is WRONG, the derived floor below is unwarranted,
% and rule P43 K3 voids this whole rule and sends the node back to P42's K2.
b_pi   = sim0.AU_PI_GAP(rs).data;
b_lp   = 100*log(sim0.AU_PQ(rs).data);
b_infl = diff([100*log(sim0.AU_PQ(last).data); b_lp]);
b_res  = max(abs(b_infl - sim0.AU_PIBAR(rs).data - b_pi));
b_floor = 2 * 101 * options_.dynatol.f;
frep('\nP43-A — THE FALSIFIER, MEASURED BEFORE THE DERIVED FLOOR IS TRUSTED:\n');
frep('  the BASELINE path''s OWN AU_PI_GAP identity residual, no differencing:\n');
frep('    max |100*diff(log(AU_PQ)) - AU_PIBAR - AU_PI_GAP| over Q1-%d = %.4e\n', T, b_res);
frep('  the solver''s own absolute Newton tolerance dynatol.f              = %.1e\n', options_.dynatol.f);
frep('  amplified by this node''s coefficient scale K = 101 (the %%/q vs log-level\n');
frep('    100x unit bridge), two solves                                   = %.4e\n', b_floor);
frep('  ACCOUNT HOLDS (residual is solver-sized, not machine-precision)  : %s\n', ...
     string(b_res > 1e-12 && b_res < 1e-5));
frep('  ⚠ If this had come back at machine precision, rule P43 K3 VOIDS the derived floor\n');
frep('    below and the AU_PI_GAP node goes back to being treated as mis-transcribed.\n');

% ---- THE LEGS THIS PASS OWES AN ATTRIBUTION, transcribed from shock_battery's own ledger.
% (shock, arm, certified column, tiers missed) — the arm tag matters (rule P41 §0.3).
OWED = {
 'eps_c',        '',  'gdp_pct',                 '2'
 'eps_c',        '',  'exports_pct',             '2'
 'eps_c',        '',  'imports_pct',             '2'
 'eps_c',        '',  'unemployment_rate_pp',    '2'
 'eps_c',        '',  'unemployment_gap_pp',     '2'
 'eps_c',        '',  'policy_rate_ann_pp',      '2'
 'eps_c',        '',  'policy_rate_qtr_pp',      '2'
 'eps_s',        '',  'gdp_pct',                 '2'
 'eps_s',        '',  'dwelling_investment_pct', '12'
 'eps_s',        '',  'exports_pct',             '2'
 'eps_s',        '',  'imports_pct',             '2'
 'eps_s',        '',  'unemployment_rate_pp',    '2'
 'eps_s',        '',  'unemployment_gap_pp',     '2'
 'eps_s',        '',  'policy_rate_ann_pp',      '2'
 'eps_s',        '',  'policy_rate_qtr_pp',      '2'
 'eps_pibar_au', '',  'dwelling_investment_pct', '12'
 'eps_pibar_au', '',  'policy_rate_ann_pp',      '12'
 'eps_pibar_au', '',  'policy_rate_qtr_pp',      '12'
 'eps_ustar',    'A', 'imports_pct',             '12'
 'eps_pop_bar',  'B', 'unemployment_rate_pp',    '12'
 'eps_pop_bar',  'B', 'unemployment_gap_pp',     '12'
 'eps_wdr',      '',  'exports_pct',             '2'
 'eps_wdr',      '',  'unemployment_rate_pp',    '2'
 'eps_wdr',      '',  'unemployment_gap_pp',     '2'
 'eps_wdr',      '',  'policy_rate_ann_pp',      '2'
};

% ---- the certified column -> AUSPAC NODE the chain starts at, and its shape
START = { 'gdp_pct',                 'AU_YER',    1
          'unemployment_rate_pp',    'AU_U_GAP',  2
          'unemployment_gap_pp',     'AU_U_GAP',  2
          'policy_rate_ann_pp',      'AU_I_GAP',  2
          'policy_rate_qtr_pp',      'AU_I_GAP',  2
          'exports_pct',             'AU_X',      3
          'imports_pct',             'AU_M',      3
          'dwelling_investment_pct', 'AU_IH',     3 };

S = shock_defs();
tally = struct('I',0,'H_up',0,'H_sp',0,'S',0,'M',0,'O',0);
MLIST = {}; OLIST = {}; TERM = {};
worst_resid = 0;

for k = 1:size(OWED,1)
    shname = OWED{k,1}; arm = OWED{k,2}; leg = OWED{k,3}; tiers = OWED{k,4};
    is = find(strcmp(START(:,1), leg), 1);
    node0 = START{is,2}; shape = START{is,3};

    % --- locate the arm in the SHARED table (never a second copy — rule P41 §1)
    ix = find(strcmp({S.cert}, shname) & strcmp({S.arm}, arm), 1);
    assert(~isempty(ix), 'phase_attribution: no arm %s/%s in shock_defs', shname, arm);
    sh = S(ix);

    % --- reproduce the battery's own normalisation, from the SHARED helpers
    ixr = IX(strcmp(IX.shock, shname), :);
    [s1, ~] = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    [s1, ~] = shock_run_arm(sh, ixr.target_size / b1, innov0, exon, init, T, last);

    C  = readtable(fullfile(csvdir, [shname '.csv'])); C = C(C.regime == 0, :);
    cv = C.(leg); [~, cq] = max(abs(cv)); cp = cv(cq);

    frep('\n\n--------------------------------------------------------------------------------\n');
    frep('%s%s / %s   [tiers %s missed]\n', shname, tagof(arm), leg, tiers);
    frep('--------------------------------------------------------------------------------\n');
    frep('  certified %+11.6f @Q%d\n', cp, cq);

    if shape == 3
        % ================================================ SHAPE 3: a PAC host over a target
        [tgt, ecn, arn] = host_meta(node0);
        x  = 100*(log(s1{node0}(rs).data) - log(sim0{node0}(rs).data));
        [~, tq] = max(abs(x)); tp = x(tq);
        [gp, gq, tab] = decomp_target(s1, sim0, rs, tgt);
        frep('  auspac      %+11.6f @Q%d\n', tp, tq);
        frep('  SHAPE 3 — the PAC host %s over its composite target %s.\n', node0, tgt);
        frep('  §1.-125''s device: does the lateness live UPSTREAM, in the target''s own\n');
        frep('  components, or in the HOST''s estimated speed?\n');
        frep('    target %s peaks %+11.6f @Q%d ; certified host quarter Q%d ; auspac host Q%d\n', ...
             tgt, gp, gq, cq, tq);
        frep('    host EC speed %.4f, AR lag %.4f (READ from the compiled model)\n', ...
             pval(ecn), pval(arn));
        frep('  the target decomposed EXACTLY at ITS OWN peak quarter Q%d:\n', gq);
        [dom, dsh, domvar] = print_shares(fid, tab, BAR);
        if isempty(dom)
            cls = 'M';
            frep('\n  ⛔ → (M) MULTI-SOURCE. No target component reaches the %.0f %% bar fixed in rule\n', 100*BAR);
            frep('    P41 §3 before this ran. NOT LOCALISED and NOT claimed as attributed.\n');
        elseif contains(tiers, '1')
            cls = 'S';
            iD = find(strcmp(tab(:,1), dom), 1);
            frep('\n  ⭑ TIER-1 SIGN, LOCALISED: the dominant target component is %s at %.1f %% of the\n', dom, 100*dsh);
            frep('    target response, carrying sign %+d against a certified host sign %+d.\n', ...
                 sign(tab{iD,2}), sign(cp));
            frep('    AUSPAC''s %s target carries exactly the components listed above and NO\n', node0);
            frep('    channel of the opposing sign. The ones production uses to oppose them are\n');
            frep('    the MEASURED-ABSENT ones already on the ledger.\n');
        elseif gq > cq
            cls = 'H_up';
            frep('\n  → (H) HOST — UPSTREAM. The TARGET itself peaks at Q%d, AFTER the certified host\n', gq);
            frep('    quarter Q%d, so the lateness is ALREADY IN THE FORCING and is not the host''s\n', cq);
            frep('    estimated speed. Dominant target component: %s (%.1f %%).\n', dom, 100*dsh);
        else
            cls = 'H_sp';
            frep('\n  → (H) HOST — SPEED. The target peaks at Q%d, at or before the certified host\n', gq);
            frep('    quarter Q%d, and the host still peaks at Q%d. The lateness is the host''s own\n', cq, tq);
            frep('    estimated EC speed %.4f and AR lag %.4f — a §1.-125 (A)-shaped result, and the\n', ...
                 pval(ecn), pval(arn));
            frep('    same ruling applies: an estimated speed is NOT re-tuned toward a certified\n');
            frep('    quarter (⛔ "never impose a stylised fact against a significant estimate").\n');
            frep('    Dominant target component: %s (%.1f %%).\n', dom, 100*dsh);
        end
        if ~isempty(domvar), TERM{end+1} = domvar; end %#ok<SAGROW>
        tally = bump(tally, cls);
        if strcmp(cls,'M'), MLIST{end+1} = sprintf('%s%s / %s', shname, tagof(arm), leg); end %#ok<SAGROW>
        continue
    end

    % ============================================ SHAPE 1 / SHAPE 2: follow the closure
    [x0, q0] = node_path(node0, s1, sim0, rs);
    tp = x0(q0);
    if shape == 1
        tp = 100*(log(s1.AU_YER(rs).data(q0)) - log(sim0.AU_YER(rs).data(q0)));
    end
    if strcmp(leg, 'policy_rate_ann_pp'), tp = 4*tp; end
    frep('  auspac      %+11.6f @Q%d\n', tp, q0);
    frep('  THE DERIVED REFERENCE CLOSURE, followed from %s until it reaches a auspac PAC HOST\n', node0);
    frep('  or an EXOGENOUS (rule P42 §2; max %d hops):\n\n', MAXHOP);

    node = node0; q = q0; hops = 0; cls = ''; chain = {node0};
    while true
        [tab, resid, eqtxt, Knode] = node_decomp(node, s1, sim0, rs, q);
        if isempty(tab)                                     % terminal reached
            cls = 'I'; break
        end
        % ⭑ THE FLOOR IS DERIVED FROM THE SOLVER, NOT TYPED (rule P43 §1, executing §1.-81's
        % own device in the other direction: a RELATIVE wall below the solver's achievable
        % accuracy is not a wall either). `dynatol.f` is an ABSOLUTE Newton tolerance, so each
        % of the two simulations satisfies every equation only to ~that, and a node amplifies
        % it by its own coefficient scale K. Two solves, differenced, hence the 2.
        nfloor = max(2 * Knode * options_.dynatol.f, 1e-12);
        worst_resid = max(worst_resid, resid / nfloor);
        % ⭑ THE SELF-ASSERT, AND IT IS AN ASSERT RATHER THAN AN OBSERVATION (§1.-131). Every
        % node here is an EXACT identity in the compiled model; a decomposition that does not
        % reproduce it means the NODE TABLE IS MIS-TRANSCRIBED and no result from this run may
        % be read as a model fact. Rule P42 K2.
        assert(resid <= nfloor, ['phase_attribution: node %s does NOT reproduce its own ' ...
               'left-hand side (max ABS resid %.3e over the horizon, against a DERIVED floor ' ...
               'of %.3e = 2 * K(%.4g) * dynatol.f(%.1e)). ⛔ STOP AND DIAGNOSE — rule P43 K2 ' ...
               'names NO cause: the node may be mis-transcribed, or the floor derivation may ' ...
               'be wrong. Proceeding without a diagnosis, or raising the floor without one, ' ...
               'is what is forbidden.'], node, resid, nfloor, Knode, options_.dynatol.f);
        frep('    [hop %d] %-12s  %s\n', hops+1, node, eqtxt);
        frep(['             decomposed at its own peak quarter Q%d (abs identity residual %.2e ' ...
              'against a\n             DERIVED floor %.2e = 2*K(%.4g)*dynatol.f(%.1e), i.e. %.1f %% of it):\n'], ...
             q, resid, nfloor, Knode, options_.dynatol.f, 100*resid/nfloor);
        [dom, dsh, domvar] = print_shares(fid, tab, BAR);
        if isempty(dom)
            cls = 'M'; break
        end
        [xd, qd] = node_path(domvar, s1, sim0, rs);          %#ok<ASGLU>
        frep('             → %s dominates at %.1f %%; it peaks @Q%d against this node''s Q%d,\n', ...
             domvar, 100*abs(dsh), qd, q);
        frep('               so the AR-implied phase lag AT THIS HOP is %+d quarter(s) — MEASURED,\n', q - qd);
        frep('               not asserted (rule P42 §3).\n\n');
        node = domvar; q = qd; hops = hops + 1; chain{end+1} = node; %#ok<SAGROW>
        if hops >= MAXHOP, cls = 'O'; break, end
    end

    switch cls
      case 'I'
        [verdict, prov] = terminal_verdict(node);
        TERM{end+1} = node; %#ok<SAGROW>
        frep('    TERMINAL: %s\n', node);
        frep('\n  → (I) IDENTITY-INHERITED, chain %s.\n', strjoin(chain, ' -> '));
        frep('    Every hop is an EXACT identity or an exact AR convolution, so this leg''s phase\n');
        frep('    is a DERIVED CONSEQUENCE of %s''s and is NOT an independent parity dimension.\n', node);
        frep('    It must not be counted as a separate failure.\n');
        switch prov
          case 'RULING'
            frep('    THE ATTRIBUTION IS THE TERMINAL''S OWN §1.-125 PHASE RULING: %s\n', wrapt(verdict, 74, 4));
          case 'DEBT'
            frep('    ⚠ THE TERMINAL CARRIES A DISCLOSED DEBT OR A NAMED OBJECT DIFFERENCE, ⛔ NOT A\n');
            frep('      PHASE RULING — do not read it as one: %s\n', wrapt(verdict, 74, 6));
          case 'GAP'
            frep('    ⚠⚠ THE TERMINAL IS A AUSPAC PAC HOST WITH **NO PHASE RULING AT ALL**, which is a\n');
            frep('      REAL GAP and is reported as one: %s\n', wrapt(verdict, 74, 6));
        end
      case 'M'
        frep('\n  ⛔ → (M) MULTI-SOURCE at node %s. No driver reaches the %.0f %% bar fixed in rule\n', node, 100*BAR);
        frep('    P41 §3 before this ran. The share table above IS the measurement, and it says\n');
        frep('    the response is genuinely spread. NOT claimed as attributed.\n');
        MLIST{end+1} = sprintf('%s%s / %s  (stopped at %s)', shname, tagof(arm), leg, node); %#ok<SAGROW>
      case 'O'
        frep('\n  ⛔ → (O) OPEN CHAIN. Did not terminate within %d hops (rule P42 K3). Reported as\n', MAXHOP);
        frep('    open rather than truncated — a truncated chain presented as a closure is the\n');
        frep('    laundering the rules forbid.\n');
        OLIST{end+1} = sprintf('%s%s / %s', shname, tagof(arm), leg); %#ok<SAGROW>
    end
    tally = bump(tally, cls);
end

% ==================================================================== the summary
frep('\n\n================================================================================\n');
frep('SUMMARY — the twenty-five legs, classified from computed decompositions\n');
frep('================================================================================\n');
frep('  (I)  IDENTITY-INHERITED  — the closure reached a terminal                : %d\n', tally.I);
frep('  (H)  HOST — UPSTREAM     — the target itself peaks late                  : %d\n', tally.H_up);
frep('  (H)  HOST — SPEED        — the target is in time, the host is not        : %d\n', tally.H_sp);
frep('  (S)  SIGN, LOCALISED     — carried by one opposite-signed component      : %d\n', tally.S);
frep('  ⛔ (M) MULTI-SOURCE       — NOT LOCALISED, no driver reaches %.0f %%        : %d\n', 100*BAR, tally.M);
frep('  ⛔ (O) OPEN CHAIN         — did not terminate in %d hops                   : %d\n', MAXHOP, tally.O);
frep('\n  worst node identity residual, AS A FRACTION OF ITS OWN DERIVED FLOOR = %.1f %%\n', 100*worst_resid);
frep('  ⭑ THE FLOOR IS DERIVED FROM THE SOLVER, NOT TYPED (rule P43 §1). `auspac_baseline` pins\n');
frep('    dynatol.f = %.1e, an ABSOLUTE Newton tolerance (§1.-73), so each of the two solves\n', options_.dynatol.f);
frep('    satisfies every equation only to ~that, and a node amplifies it by its own coefficient\n');
frep('    scale K. ⚠ P42''s first version used a FLAT 1e-8 RELATIVE wall and it FIRED ON A NODE\n');
frep('    THAT WAS CORRECT (AU_PI_GAP, K = 101 from the 100x %%/q-vs-log-level unit bridge). It is\n');
frep('    coded as an ASSERT, not an observation (§1.-131), and it keeps its teeth: a dropped\n');
frep('    x100, a wrong sign or a missing term is wrong by an O(1) fraction of the terms — FIVE\n');
frep('    ORDERS above this floor.\n');

% ---- ⭑ where the chains actually LAND. This is the pass's headline.
frep('\n  WHERE THE CLOSURES TERMINATE — and this is the result that matters most:\n');
frep('  ⚠ READ THE PROVENANCE LABEL. Only a [§1.-125 PHASE RULING] is an adjudicated phase\n');
frep('    verdict. A [DISCLOSED DEBT] is a named limitation and a [NO PHASE RULING] is a GAP —\n');
frep('    neither closes a leg, and P43''s version wrongly banner-ed both as ruled (P44 §1.1).\n');
U = unique(TERM);
nruled = 0;
cnt = cellfun(@(u) sum(strcmp(TERM, u)), U);
[~, o] = sort(cnt, 'descend');
for i = o(:)'
    [vv, pp] = terminal_verdict(U{i});
    LAB = struct('RULING', '[§1.-125 PHASE RULING]', ...
                 'DEBT',   '[DISCLOSED DEBT / OBJECT DIFFERENCE — ⛔ NOT a phase ruling]', ...
                 'GAP',    '[NO PHASE RULING — a real gap]');
    if strcmp(pp,'RULING'), nruled = nruled + cnt(i); end
    frep('    %-14s %2d chain(s)   %s\n', U{i}, cnt(i), LAB.(pp));
    frep('      %s\n', wrapt(vv, 72, 6));
end
frep('\n  CHAINS LANDING ON AN ACTUAL §1.-125 PHASE RULING: %d of %d localised.\n', nruled, nloc0(tally));
if ~isempty(MLIST)
    frep('\n  THE (M) LEGS — decomposed and NOT localised. A MEASURED result, not an unexamined one:\n');
    for q = 1:numel(MLIST), frep('    %s\n', MLIST{q}); end
end
if ~isempty(OLIST)
    frep('\n  THE (O) LEGS — the closure did not terminate:\n');
    for q = 1:numel(OLIST), frep('    %s\n', OLIST{q}); end
end
frep('\n  ⛔ WHAT THIS DOES NOT DO. It attributes PHASE and SIGN. It does NOT close the\n');
frep('     MAGNITUDE gap and does not try to: 81 of 83 tier-3 comparators sit outside the\n');
frep('     reference band and AUSPAC ships with NO BLOCKING TEST THAT ITS RESPONSES ARE THE\n');
frep('     RIGHT SIZE (§1.-120). It changes NO wall, NO estimate and NO default — every number\n');
frep('     is arithmetic over paths the battery already produced.\n');
frep('\n');
nloc = tally.I + tally.H_up + tally.H_sp + tally.S;
frep('PHASE ATTRIBUTION: %d of %d LOCALISED (I %d / H-up %d / H-speed %d / S %d); %d MULTI-SOURCE; %d OPEN\n', ...
     nloc, size(OWED,1), tally.I, tally.H_up, tally.H_sp, tally.S, tally.M, tally.O);
fclose(fid);
fprintf('phase_attribution: report written to %s\n', report);
type(report);


% ===================================================================== local functions
% ⚠ A MATLAB SCRIPT'S LOCAL FUNCTION DOES NOT SEE THE SCRIPT'S WORKSPACE (§1.-131). Every one
% of these takes what it needs as an argument.

function s = tagof(arm)
if isempty(arm), s = ''; else, s = [' (ARM ' arm ')']; end
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

function y = convolve_ar(rho, x)
% y_t = sum_{k>=0} rho^k x_{t-k}: the EXACT solution of y_t = rho*y_{t-1} + x_t from y_0 = 0.
y = zeros(size(x));
for t = 1:numel(x)
    if t == 1, y(t) = x(t); else, y(t) = rho*y(t-1) + x(t); end
end
end

function y = lag1(x)
y = [0; x(1:end-1)];
end

function [x, q] = node_path(name, s1, s0, rs)
% The DEVIATION path of a node, in the units its own equation is written in, and its peak
% quarter. AU_YER is the one node read in logs (the demand identity is in levels, but the
% leg published against it is a % deviation).
switch name
  case {'AU_YER','AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_N','AU_PQ','AU_W'}
    x = 100*(log(s1{name}(rs).data) - log(s0{name}(rs).data));
  otherwise
    x = s1{name}(rs).data - s0{name}(rs).data;
end
[~, q] = max(abs(x));
end

% ---------------------------------------------------------------- THE NODE TABLE
% ⚠⚠⚠ HAND-TRANSCRIBED FROM auspac/model/consumption_joint.mod, WITH LINE NUMBERS, AND EVERY
% ENTRY IS SELF-ASSERTED BY THE CALLER. See the header: a mis-transcribed node fails its own
% identity check and stops the run, which is the only defence against the PASS-31 hazard that
% does not rely on my care.
function [tab, resid, eqtxt, K] = node_decomp(name, s1, s0, rs, q)
% K is the node's own COEFFICIENT SCALE — the sum of |coefficients| it applies to simulated
% paths — used by the caller to DERIVE this node's identity floor from the solver's own
% dynatol.f (rule P43 §1). Computed here, never typed at the call site.
tab = {}; resid = 0; eqtxt = ''; K = 1;
switch name

  case 'AU_YER'
    % AU_YER = AU_HH_COR+AU_IB_M+AU_IB_NM+AU_IH+AU_X-AU_M+AU_G+AU_REST_DEM+res_AU_YER  (:855)
    % AU_REST_DEM is exogenous and res_AU_YER is zero on BOTH runs, so both cancel in the
    % difference and the seven behavioural components must sum EXACTLY.
    eqtxt = 'AU_YER = C+IB_M+IB_NM+IH+X-M+G+IG+IV_L+REST+res   (identities/model.inc; +IG at row 1.2a, +IV_L at row 1.2b)';
    NM = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L'};
    SG = [        +1,       +1,        +1,     +1,    +1,    -1,   +1,    +1,        +1];
    dY = s1.AU_YER(rs).data - s0.AU_YER(rs).data;
    D  = zeros(numel(dY), numel(NM));
    for i = 1:numel(NM)
        D(:,i) = SG(i) * (s1{NM{i}}(rs).data - s0{NM{i}}(rs).data);
    end
    resid = max(abs(sum(D,2) - dY));                 % ABSOLUTE (rule P43 §1)
    K = numel(NM);                                  % unit-weighted components (9 since row 1.2b)
    tab = [NM(:), num2cell(D(q,:)'), num2cell(D(q,:)'/dY(q)), NM(:)];

  case 'AU_Y_GAP'
    % AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP   (:861); res zero on both runs
    eqtxt = 'AU_Y_GAP = log(AU_YER) - AU_YSTAR_L   (:861)';
    dg = s1.AU_Y_GAP(rs).data - s0.AU_Y_GAP(rs).data;
    a  = log(s1.AU_YER(rs).data)   - log(s0.AU_YER(rs).data);
    b  = -(s1.AU_YSTAR_L(rs).data  - s0.AU_YSTAR_L(rs).data);
    resid = max(abs(a + b - dg));                    % ABSOLUTE (rule P43 §1)
    K = 2;                                          % two unit-weighted log-level terms
    tab = {'log(AU_YER)   [demand]',      a(q), a(q)/dg(q), 'AU_YER'
           '-AU_YSTAR_L   [potential]',   b(q), b(q)/dg(q), 'AU_YSTAR_L'};

  case 'AU_U_GAP'
    % ⭑⭑⭑ M6 STAGE 3, GATE G4 — THIS NODE WAS REWRITTEN BECAUSE THE EQUATION IT
    % DECOMPOSES WAS RETIRED, AND THE RETIREMENT BROKE THIS INSTRUMENT FIRST.
    % [superseded] the reduced-form Okun node:
    %     AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP   [AR-convolved]
    %     c = convolve_ar(pval('au_u_rho'), -pval('au_okun')*dy);
    % ⚠ THE FAILURE MODE IS WORTH RECORDING: retiring au_u_rho/au_okun from supply.mod
    % made pval() throw here, and PHASE ATTRIBUTION ABORTED on a run whose pilot gate was
    % ALL PASS. Driver §6 trap 8 — "when a stage renames or retires a state, grep the
    % guards for it" — names exactly this, and it was still missed until the battery ran.
    %
    % AU_U_GAP is now production's accounting identity (au_pac.mod:2684), so there is NO
    % own lag and NO convolution: the own-lag propagation moved into AU_LFP_GAP, which is
    % its own node's business. Two CONTEMPORANEOUS sources:
    %     AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP )
    %     AU_N_LEVEL = log(AU_N) - AU_NSTAR_L
    % ⭑ AU_NSTAR_L differences to zero between the two runs, so the employment term is carried
    % entirely by log(AU_N). It is written out anyway, because a term dropped for being zero in
    % THIS experiment is a term nobody checks in the next.
    % ⭐⭐ AND THAT FORESIGHT HAS NOW PAID. This note used to justify the zero by saying
    % "AU_NSTAR_L is exogenous". M6 STAGE 7 STEP K made that FALSE: AU_NSTAR_L reads AU_UBAR_EFF,
    % which carries the ENDOGENOUS AU_USTAR_GAP (production's u_star_gap, au_pac.mod:2714).
    % The CONCLUSION still holds — AU_USTAR_GAP is identically zero on history and no CERTIFIED
    % shock fires res_AU_USTAR — but it holds for a NUMERICAL reason now, not a STRUCTURAL one,
    % and the day a NAIRU shock joins the certified set `dns` stops being zero. ⭑ The code
    % already computes it, which is the whole reason the term was written out.
    eqtxt = ['AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP )   (au_pac.mod:2684)' ...
             '  [identity, contemporaneous]'];
    du  = s1.AU_U_GAP(rs).data    - s0.AU_U_GAP(rs).data;
    dn  = log(s1.AU_N(rs).data)   - log(s0.AU_N(rs).data);
    dns = s1.AU_NSTAR_L(rs).data  - s0.AU_NSTAR_L(rs).data;
    dl  = s1.AU_LFP_GAP(rs).data  - s0.AU_LFP_GAP(rs).data;
    phi = pval('au_phi_lfp');
    % ⭐ MULTI-INDUSTRY STAGE M4 (register 1.-512) RE-TRANSCRIBED 2026-09-22 (battery L113A aborted HERE, resid 1.3e-01 -- the first battery to
    % score M4): AU_U_GAP = 100*( -((1-au_nsec)*AU_N_LEVEL + au_nsec*AU_N_LEVEL_AGG) + au_phi_lfp*AU_LFP_GAP ), with
    % AU_N_LEVEL_AGG = au_nmkt_share*AU_N_LEVEL + sum_i au_share_n_i*AU_NLEAF_i. The host's gap keeps weight (1-nsec) + nsec*nmkt_share; the
    % three sector leaves enter as ONE term (they are read from sector output, not from an AUSPAC PAC host, so the chain stops there).
    % ROW IG5 (register 1.-553): the composite is RETIRED -- AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ), AU_N the sum of the
    % industries' employment. The sector leaves reach it THROUGH AU_N, so the leaf term is zero by construction and kept as a visible row.
    % ROW NL3-B1: the gap is EXACT, U = 100(1-ub/100)(1-exp(X)), X = N_LEVEL - phi*LFP_GAP. Exact two-run split with the secant
    % slope m = (e^X1 - e^X0)/(X1 - X0): du = -100(1-ub1/100)m[(dn-dns) - phi*dl] - (1-e^X0)(ub1-ub0). Leg c is the NAIRU scale.
    ub0 = s0.AU_UBAR_EFF(rs).data;  ub1 = s1.AU_UBAR_EFF(rs).data;
    X0  = s0.AU_N_LEVEL(rs).data - phi*s0.AU_LFP_GAP(rs).data;
    dX  = (dn - dns) - phi*dl;
    m   = exp(X0);  nz = abs(dX) > 1e-12;  m(nz) = (exp(X0(nz) + dX(nz)) - exp(X0(nz)))./dX(nz);
    a   = -100 * (1 - ub1/100) .* m .* (dn - dns);
    c   = -(1 - exp(X0)) .* (ub1 - ub0);
    b   =  100 * (1 - ub1/100) .* m * phi .* dl;
    resid = max(abs(a + b + c - du));               % ABSOLUTE (rule P43 §1)
    K = 100 + 100*abs(phi);                         % the node's own coefficient scale
    eqtxt = ['AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP)), AU_N = sum of the industries (ROW NL3-B1; ROW IG5 retired the M4 composite)' ...
             '  [identity, contemporaneous]'];
    tab = {'employment gap (exact, secant)  [the sum]',  a(q), a(q)/du(q), 'AU_N'
           'NAIRU scale (1-u*/100)', c(q), c(q)/du(q), 'AU_UBAR_EFF'
           '+100*phi_lfp*AU_LFP_GAP [participation]',  b(q), b(q)/du(q), 'AU_LFP_GAP'};

  case 'AU_I_GAP'
    % AU_I_GAP = au_taylor_rho*AU_I_GAP(-1) + au_taylor_pi_r*AU_PI_GAP(-1)
    %          + au_taylor_u_r*AU_U_GAP(-1)                  (:660)   [AR-convolved]
    % ⚠ P42's comment AND its report string both cited :666 for this node. :666 is AU_PIBAR;
    % AU_I_GAP's equation is at :660. P43 fixed the comment and LEFT THE REPORT STRING WRONG —
    % the fix landed where no reader looks. All five nodes now cite the EQUATION line, verified
    % against the file (rule P44 §1.2).
    eqtxt = ['AU_I_GAP = rho*AU_I_GAP(-1) + pi_r*AU_PI_GAP(-1) + u_r*AU_U_GAP(-1)   (:660)' ...
             '  [AR-convolved]'];
    di  = s1.AU_I_GAP(rs).data  - s0.AU_I_GAP(rs).data;
    dp  = s1.AU_PI_GAP(rs).data - s0.AU_PI_GAP(rs).data;
    du  = s1.AU_U_GAP(rs).data  - s0.AU_U_GAP(rs).data;
    rho = pval('au_taylor_rho');
    cp  = convolve_ar(rho, pval('au_taylor_pi_r') * lag1(dp));
    cu  = convolve_ar(rho, pval('au_taylor_u_r')  * lag1(du));
    resid = max(abs(cp + cu - di));                  % ABSOLUTE (rule P43 §1)
    K = (abs(pval('au_taylor_pi_r')) + abs(pval('au_taylor_u_r'))) / max(1 - rho, eps);
    tab = {'au_taylor_pi_r*AU_PI_GAP(-1) [inflation gap]', cp(q), cp(q)/di(q), 'AU_PI_GAP'
           'au_taylor_u_r*AU_U_GAP(-1)   [unemployment gap]', cu(q), cu(q)/di(q), 'AU_U_GAP'};

  case 'AU_PI_GAP'
    % AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR + res_AU_PI_GAP   (:669); res zero both runs
    eqtxt = 'AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR   (:669)';
    dg = s1.AU_PI_GAP(rs).data - s0.AU_PI_GAP(rs).data;
    lp = 100*(log(s1.AU_PQ(rs).data) - log(s0.AU_PQ(rs).data));
    a  = diff([0; lp]);                                  % the deviation in QUARTERLY inflation
    b  = -(s1.AU_PIBAR(rs).data - s0.AU_PIBAR(rs).data);
    resid = max(abs(a + b - dg));                    % ABSOLUTE (rule P43 §1)
    % ⭑ K = 101 IS WHY THIS NODE AND NO OTHER FIRED P42's ASSERT. The 100x unit bridge
    % (%/q against a log level) amplifies the solver's own 1e-9 residual to ~1e-7.
    K = 100 + 1;
    tab = {'100*diff(log(AU_PQ)) [CPI inflation]', a(q), a(q)/dg(q), 'AU_PQ'
           '-AU_PIBAR            [the target]',    b(q), b(q)/dg(q), 'AU_PIBAR'};

  % ---- TERMINALS: AUSPAC's own PAC hosts, and the exogenous/supply nodes. Returning an
  % empty table is what stops the recursion, and it is the whole terminal definition.
  case {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_N','AU_PQ','AU_W', ...
        'AU_YSTAR_L','AU_PIBAR','AU_REST_DEM'}
    tab = {};

  otherwise
    error(['phase_attribution: %s is not in the node table and is not a declared terminal. ' ...
           'Rule P42 K4 FORBIDS adding one after seeing where a chain lands — record it as ' ...
           'an OPEN CHAIN instead.'], name);
end
end

function [v, prov] = terminal_verdict(name)
% ⚠⚠⚠ THE PROVENANCE LABEL IS THREE-WAY, AND THAT IS A CORRECTION (rule P44 §1.1). P43's version
% carried a BOOLEAN `ruled` defaulting to TRUE, so `AU_PIBAR` and `AU_YSTAR_L` printed under a
% "[§1.-125 RULED]" banner. §1.-125 RULED FOUR PAC-HOST PHASE LEGS AND NOTHING ELSE. What those
% two carry is a NAMED OBJECT DIFFERENCE and a DISCLOSED DEBT (D1) — neither is a phase ruling,
% and labelling them as one is a FALSE PROVENANCE CLAIM INSIDE AN INSTRUMENT: the exact class
% §1.-119 exists because of, committed by me one instrument later.
%   'RULING'   a §1.-125 phase ruling genuinely applies
%   'DEBT'     a disclosed debt or a named object difference — NOT a phase ruling
%   'GAP'      an AUSPAC PAC host with NO phase ruling at all — a real gap, reported as one
% ⚠ THIS TABLE CITES ALREADY-PUBLISHED RULINGS. It does not classify model structure — that is
% what the decomposition above does — so it is a citation, not the PASS-31 hazard. A host with
% NO ruling is reported as having none, which is a real and reportable outcome.
prov = 'RULING';
switch name
  case 'AU_HH_COR'
    v = ['§1.-125 (C) — consumption phase is UNREACHABLE at any host speed in the ' ...
         'auspac-to-production range. RULED and RED, and it MUST NOT be demoted on "the forcing ' ...
         'is late": its target does peak late (Q28) but the lateness is dominated by a ' ...
         'component whose derived closure reaches AU_HH_OCOR_L at 86.1 %, which is the same ' ...
         'estimated-speed fact restated one equation upstream.'];
  case 'AU_PQ'
    v = ['§1.-125 (C) — the price peak is UNREACHABLE at any speed in range. RULED and RED ' ...
         '(derived closure to AU_PQ_O, 99.9 %). Carries AU_PIW_GAP at production''s dominant ' ...
         'price loading a_pQ_w = 0.4367 — DRIVERLESS until P50 (register §1.-138) gave it the ' ...
         'realized law 100*(dlogW - dPROD_TR) - AU_PIBAR; CHECK X now PASSES on it.'];
  case 'AU_IB_NM'
    v = ['§1.-125 (A) SPEED-EXPLAINED — S-3: the certified quarter is reachable at ' ...
         'au_ecm_pac_binv ~0.0848, recorded as a sized opportunity and NOT chased.'];
  case 'AU_IH'
    v = ['§1.-125 (A) SPEED-EXPLAINED — S-3: reachable at au_ecm_pac_ih ~0.1827. Magnitude: ' ...
         'the a_ih_ph / a_ih_pnew house-price legs are MEASURED ABSENT AND PERMANENT (§1.-96).'];
  case 'AU_IB_M'
    v = ['mining investment, a SIMPLE kind=dl target (sigma_ibm = 0, §1.-72). No §1.-125 phase ' ...
         'ruling exists for it — parity 1 aggregates it into business investment.'];
    prov = 'GAP';
  case {'AU_X','AU_M'}
    v = ['a auspac PAC host with NO §1.-125 phase ruling: parity 1 does not carry trade, and ' ...
         '§1.-100 adjudicated production''s trade blocks NOT PAC blocks, so no certified ' ...
         'per-block phase verdict was ever owed. THIS IS A REAL GAP, reported as one.'];
    prov = 'GAP';
  case 'AU_G'
    v = ['AUSPAC''s fiscal host. Its target AU_G_O = au_fisc_tar_const + ' ...
         'au_g_share*log(AU_YER(-1)) is a SHARE RULE on lagged GDP, so it moves WITH GDP ' ...
         'against production''s COUNTERcyclical phi_g = -0.1. No phase ruling exists.'];
    prov = 'GAP';
  case 'AU_N'
    v = ['the employment host. §1.-99 KILLED its population leg at K7 on a perceived ' ...
         'persistence of 0.9863, above the MEASURED kind-ll ceiling. No phase ruling exists.'];
    prov = 'GAP';
  case 'AU_W'
    v = 'the wage host. No §1.-125 phase ruling exists.';
    prov = 'GAP';
  case 'AU_YSTAR_L'
    prov = 'DEBT';
    v = ['POTENTIAL OUTPUT — an exogenous-driven supply terminal (CES over AU_K and AU_ELS_L). ' ...
         '⚠⚠ A chain landing here lands on D1: AUSPAC''s NAIRU is gap-identified and ' ...
         'therefore CIRCULAR, and this is PRODUCTION''S defect as much as AUSPAC''s. ' ...
         'DISCLOSED, ships, and NOT fixed here.'];
  case 'AU_PIBAR'
    prov = 'DEBT';
    v = ['the inflation target — an AR with an indexation term on lagged actual CPI ' ...
         'inflation (au_lambda_pibar, au_omega_pibar), not production''s own exogenous ' ...
         'pibar_au process. A named object difference.'];
  case 'AU_REST_DEM'
    prov = 'DEBT';
    v = 'the demand remainder — exogenous, grown at the derived BGP rate (§1.-84).';
  otherwise
    v = 'no verdict recorded'; prov = 'GAP';
end
end

function [tgt, ecn, arn] = host_meta(host)
switch host
  % ⚠ P64 (rule P64 §4(1)): trade is production's growth-form ECM, not a PAC host, so the
  % composite AU_X_TARGET / AU_M_TARGET are GONE — their stationary legs now sit inside the
  % structural O-objects, which are what the hosts error-correct to. SHAPE 3 is unchanged:
  % the target still decomposes, into the legs production itself wrote.
  case 'AU_X',  tgt = 'AU_X_O';       ecn = 'au_ecm_pac_x';  arn = 'au_x_pac_L1';
  case 'AU_M',  tgt = 'AU_M_O';       ecn = 'au_ecm_pac_m';  arn = 'au_m_pac_L1';
  case 'AU_IH', tgt = 'AU_IH_TARGET'; ecn = 'au_ecm_pac_ih'; arn = 'au_ih_pac_L1';
  otherwise, error('phase_attribution: %s is not a SHAPE-3 host', host);
end
end

function [gp, gq, tab] = decomp_target(s1, s0, rs, tgt)
% Each composite target is a LINEAR sum of an O-target and weighted gap components, read
% straight off the compiled model. The weights are pval'd from the LIVE M_, never typed.
switch tgt
  % P64: production's own export target (au_pac.mod:2960) — world demand, mining capacity,
  % competitiveness. AU_QM_TREND is deterministic (identical across runs) and contributes
  % exactly zero to any shock decomposition, so the capacity leg is read off AU_QNM_CYC.
  case 'AU_X_O'
    P = {'AU_WDR_L', 'au_x_wdr_eff'; 'AU_QNM_CYC', 'au_w_x_res'; 'AU_RER_PQ_GAP', 'au_gamma_x'};   % ROW 3.5: the competitiveness LEVEL
  % P64: production's own import target (au_pac.mod:3007) — the import-content-weighted
  % absorption index, competitiveness, and the output gap at production's (-1) timing.
  case 'AU_M_O'
    P = {'AU_IAD_L', 'au_m_abs'; 'AU_RPM_NE_GAP', 'au_gamma_m_ne_w'; 'AU_RPM_E_GAP', 'au_gamma_m_e_w'; 'AU_Y_GAP', 'chi_m_cyc_w'};   % ROW 3.5m
  % ⭑⭑⭑ M6 STAGE 7 STEP B — REPOINTED. The live dwelling target no longer SUBSTITUTES
  % AU_I_GAP for production's uc_h_gap, and it no longer omits the house-price leg:
  %   AU_IH_TARGET = AU_IH_O + au_ih_uc*AU_UC_H_GAP + a_ih_hd_w*AU_HD_GAP + au_ih_ph*AU_PH_GAP
  % ⛔ THIS NODE ABORTED THE WHOLE PHASE-ATTRIBUTION RUN on the first STEP B pass, because it
  % pval'd the RETIRED a_ih_uc_w. That is §1.-192's class EXACTLY -- an instrument hardcoding a
  % parameter name a port retires -- and §6 trap 7 names the remedy in as many words: WHEN A
  % STAGE RENAMES OR RETIRES A STATE, GREP THE GUARDS FOR IT. I did not, and the battery found
  % it, which is the same way §1.-192 found its three.
  % ⚠ THE DECOMPOSITION IS NOW THREE-WAY, NOT TWO: a node that silently kept two legs would
  % under-attribute the target's movement and the shortfall would land in the residual column.
  case 'AU_IH_TARGET'
    P = {'AU_IH_O', ''; 'AU_IH_HAT', 'au_ih_hat_w'};   % R367 (register §1.-1059): the LIVE target AU_IH_O + au_ih_hat_w*AU_IH_HAT (R263-R266); [superseded] the STEP B four-leg law
end
dg = s1{tgt}(rs).data - s0{tgt}(rs).data;
[~, gq] = max(abs(dg)); gp = dg(gq);
d = zeros(size(P,1), 1); lbl = P(:,1);
for i = 1:size(P,1)
    w = 1;
    if ~isempty(P{i,2}), w = pval(P{i,2}); lbl{i} = sprintf('%s*%s', P{i,2}, P{i,1}); end
    d(i) = w * (s1{P{i,1}}(rs).data(gq) - s0{P{i,1}}(rs).data(gq));
end
% A target component is NOT a chain node — the closure below it is the block's own, which the
% SHAPE-3 branch reports through the target/host peak comparison instead.
tab = [lbl(:), num2cell(d), num2cell(d / dg(gq)), repmat({''}, size(P,1), 1)];
end

function [dom, dsh, domvar] = print_shares(fid, tab, BAR)
% Print the FULL share table always — an attribution that shows only its winner cannot be
% checked — then apply the pre-registered bar.
sh = cell2mat(tab(:,3));
for i = 1:size(tab,1)
    fprintf(fid, '               %-46s %+13.6f  %+7.1f %%\n', tab{i,1}, tab{i,2}, 100*sh(i));
end
[m, im] = max(abs(sh));
if m >= BAR, dom = tab{im,1}; dsh = sh(im); domvar = tab{im,4};
else,        dom = '';        dsh = NaN;    domvar = ''; end
end

function s = wrapt(t, w, ind)
words = strsplit(strtrim(t)); s = ''; ln = '';
for i = 1:numel(words)
    if isempty(ln), cand = words{i}; else, cand = [ln ' ' words{i}]; end
    if numel(cand) > w && ~isempty(ln)
        s = [s ln newline repmat(' ', 1, ind)]; ln = words{i};
    else
        ln = cand;
    end
end
s = [s ln];
end

function n = nloc0(t)
n = t.I + t.H_up + t.H_sp + t.S;
end

function t = bump(t, cls)
switch cls
  case 'I',    t.I    = t.I + 1;
  case 'H_up', t.H_up = t.H_up + 1;
  case 'H_sp', t.H_sp = t.H_sp + 1;
  case 'S',    t.S    = t.S + 1;
  case 'M',    t.M    = t.M + 1;
  case 'O',    t.O    = t.O + 1;
end
end
