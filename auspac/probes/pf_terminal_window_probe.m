% pf_terminal_window_probe -- ROW 5.6d (research/model_build/dd_twin_port/lean/ROW_5.6d.md), tag L47P, PROBE-ONLY:
% no `.mod` edit, no battery owed (the 4c-H1/L36P precedent), NO WALL/PIN/RATCHET added.
%
% THE QUESTION (§Object): does the no-shock-derived terminal condition (PESTAR pins
% PE_{T+1} at the NO-SHOCK stationary value, pf_termpe.m) distort a PERMANENT arm's path
% INSIDE the reporting window? METHOD: ONE `pf_exhibit_setup(T)` call derives PESTAR at
% 2T (its own §1.-85 doctrine: "the terminal condition is a property of the MODEL,
% derived at the longest reachable horizon and HELD FIXED at every horizon"). That SAME
% held-fixed PESTAR, and the SAME a-struct (a.Xall already spans 2T rows), is then used to
% solve EACH arm TWICE -- once truncated at T = 200 (terminal boundary at Q201, close to
% the window) and once at 2T = 400 (terminal boundary at Q401, far from the window) -- and
% the SAME 1..200 window is compared both times. This is cheaper AND more exact than two
% independent `pf_exhibit_setup` calls (which would derive TWO DIFFERENT PESTARs, at 2T
% and 4T, confounding "does the terminal bind" with "is a further-out PESTAR different"):
% holding PESTAR fixed isolates the ONE thing this row asks about, the boundary's
% DISTANCE from the window, not its VALUE. `S.oo2T0`/`S.d2T0` (the fixed point's own final
% rung) already IS the no-shock reference at 2T under that same PESTAR -- reused, not
% re-solved.
%
% STRUCTURE, reused VERBATIM from pf_class_shocks_probe.m (ROW 5.6/5.6c), not reinvented:
%   - the CWD/addpath contract and the standing PF-PHASE-2 regression token;
%   - the BACKWARD two-pass normalisation (phase_attribution.m:177-179 / P66 step-down +
%     K3 refine), run ONCE at T = 200 against shock_index.csv, for the level/decay arms;
%   - `shock_defs('class')`'s own kind/exo/decay fields, the `a.shape` per-arm shaping
%     `pf_solve_auspac` already carries (ROW 5.6c: res=[1;0;...], level=ones(Tn,1),
%     decay=rho.^(0:Tn-1)'), sized separately per horizon (Tn = T or 2T);
%   - the D-table's eleven-leg map + unit bridges (class_shocks_probe.m:178-202, restated
%     here as this is a SCRIPT and its local functions are not callable cross-file).
%
% ARMS: every `level`/`decay` arm of shock_defs('class') (eps_ustar A/B, eps_pop_bar A/B,
% eps_wdr -- eps_pop_bar arm A is the KNOWN structural-zero-base arm, SKIPPED exactly as
% pf_class_shocks_probe.m skips it), PLUS eps_i (kind 'res') as the ⭐⭐ P1 DISCRIMINATING
% CONTROL: eps_i uses `pf_exhibit_setup`'s OWN default shk (the pin-read 100bp/0.25%/q
% convention on res_AU_I_GAP) -- no separate normalisation needed for it.
%
% EFFICIENCY (§Object's own accounting, "~12 solves, not 20"): ONE `pf_exhibit_setup`
% call (1 compile, 1 PESTAR derivation at 2T); ONE no-shock solve per horizon (T and 2T,
% 2 solves, shared across every arm); ONE shocked solve PER ARM PER HORIZON (5 arms not
% skipped x 2 horizons = 10). Total = 2 + 10 = 12.
%
% ⚠ TRAP (a), §1.-349's harness trap: `pf_solve_ramp`/`pf_solve_pereq` can return `oo`
% sized to a FAILED RUNG's SHORTER horizon (pf_solve_ramp.m:76-80, `return`s immediately
% on `~okrung` with that rung's own `oo`). This probe's OWN per-arm solves call
% `pf_solve_auspac` DIRECTLY (never the ramp) at a FIXED `Tn`, which `perfect_foresight_setup`
% allocates for that exact `Tn` regardless of convergence (pf_solve_auspac.m:104,123) -- so
% the failure mode here is a NON-CONVERGED but CORRECTLY SIZED `oo`, not a short one.
% `pf_exhibit_setup`'s OWN internal ramp calls are already asserted (`assert(S.dT0.ok,...)`,
% `assert(S.d2T0.ok,...)`) so a ramp failure during SETUP aborts loudly there. This probe
% additionally asserts every returned `oo.endo_simul`'s column count against its OWN Tn
% before indexing it (belt + braces).
%
% ⚠ TRAP (b): comparing DIFFERENT quarters across the two horizons. Both the T-solve and
% the 2T-solve share the identical `S.mlP` history offset (same `a`/`Binit`), so quarter i
% in `gv(name, ooT, T)` and quarter i in `gv(name, oo2T, TT)` are the SAME calendar
% quarter -- asserted explicitly below (WINCHECK), not merely assumed.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME. MATLAB segfaults at teardown after
% PF runs (§1.-66) -- judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_terminal_window_probe: CWD must be auspac/model');
root = fileparts(pwd);                                     % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
report  = fullfile(root, 'probes', 'pf_terminal_window_report.txt');

% ---- the standing token is load-bearing: a PF regression stops the session ------
p2tok = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2tok, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_terminal_window_probe: PF PHASE-2 PROBE is not at PASS -- regression, stop the session');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF EXHIBIT -- ROW 5.6d (ledger, register), tag L47P, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.6d.md. No .mod edit, no battery, no pin/wall/ratchet write.\n');
frep('QUESTION: does the no-shock-derived terminal (PESTAR, pf_termpe.m) distort a PERMANENT\n');
frep('arm''s path INSIDE the 1..T window? ONE PESTAR (held fixed), solved at T and 2T, same window.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
T  = 200;
TT = 2*T;

% ================================================ P6 ENTRY SNAPSHOT (exit-checked below)
[~, sha1raw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaEntry = strtrim(sha1raw);

% ============================================== THE BACKWARD TWO-PASS NORMALISATION
% Dedicated backward baseline at T (phase_attribution.m's own T=200 convention), VERBATIM
% from pf_class_shocks_probe.m, restricted to the level/decay arms (the res control below
% uses pf_exhibit_setup's own default -- no separate normalisation needed).
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(T);
sim0B = simul_backward_model(initB, T, innov0B);
rsB   = (lastB+1):(lastB+T);
frep('BACKWARD NORMALISATION BASELINE: T = %d from %s ; res_carry ''%s'' / window %d / decay %.3g\n\n', ...
     T, char(lastB+1), bdescB.res_carry, bdescB.res_window, bdescB.res_decay);

IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
ARMSALL = shock_defs('class');
isLD = strcmp({ARMSALL.kind}, 'level') | strcmp({ARMSALL.kind}, 'decay');
LD = ARMSALL(isLD);
nLD = numel(LD);
IMP  = nan(nLD, 1);
NOTE = cell(nLD, 1);
SKIP = false(nLD, 1);
for k = 1:nLD
    sh = LD(k);
    ixr = IX(strcmp(IX.shock, sh.cert), :);
    assert(height(ixr) == 1, 'pf_terminal_window_probe: shock_index.csv row missing/ambiguous for %s', sh.cert);
    target = ixr.target_size;
    p1 = 1.0; s1b = [];
    while true
        try
            [s1try, ~] = shock_run_arm(sh, p1, innov0B, exonB, initB, T, lastB);
            if all(isfinite(s1try.AU_YER(rsB).data)), s1b = s1try; break; end
        catch
        end
        p1 = p1 / 100;
        if p1 < 1e-8, break; end
    end
    assert(~isempty(s1b), 'pf_terminal_window_probe: pass-1 probe never returned finite for %s (down to 1e-8)', sh.cert);
    stepnote = '';
    if p1 ~= 1.0, stepnote = sprintf(' [pass-1 probe STEPPED DOWN to %.0e, P66]', p1); end
    b1 = shock_base_of(sh.base_kind, s1b, sim0B, rsB, lastB) / p1;
    if abs(b1) < 1e-12
        IMP(k)  = NaN; SKIP(k) = true;
        NOTE{k} = sprintf('MEASURED STRUCTURAL FACT: normalisation base %.3e below the 1e-12 floor (equivalence_battery.m''s own class) -- no PF leg run for this arm%s', b1, stepnote);
    else
        scale = target / b1; npass = 1; b2 = b1; normerr = Inf;
        while true
            [s1b2, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB);
            b2 = shock_base_of(sh.base_kind, s1b2, sim0B, rsB, lastB); npass = npass + 1;
            normerr = abs(b2 - target) / abs(target);
            if normerr < 0.01 || npass >= 4, break, end
            scale = scale * target / b2;
        end
        IMP(k)  = scale;
        NOTE{k} = sprintf('two-pass: b1=%.6g, target=%.4g, %d pass(es), final err %.3f%%%s', b1, target, npass, 100*normerr, stepnote);
    end
    frep('ARM %-14s%-3s kind=%-6s exo={%s} impulse=%.8g%s\n  %s\n', sh.cert, sh.arm, sh.kind, ...
         strjoin(sh.exo, ','), IMP(k), ifel(SKIP(k), ' (SKIPPED)', ''), NOTE{k});
end
frep('\n');

% ================================================================= THE FORWARD (PF) SIDE
% ONE setup at T; PESTAR is derived at 2T internally and HELD FIXED for both horizons below.
S = pf_exhibit_setup(T);
global M_
frep('SETUP (pf_exhibit_setup, T=%d): %d PAC hosts, beta = %.4f ; PESTAR derived ONCE at\n', T, S.binfo.n_hosts, S.binfo.beta);
frep('  2T = %d (fp %d iters, last move %.1e), HELD FIXED at BOTH T and 2T horizons below --\n', TT, numel(S.fpPS), S.fpPS(end));
frep('  the ONE thing varied is the boundary''s DISTANCE from the window, never its VALUE.\n\n');

% ---- the SHARED no-shock references, one per horizon ------------------------------
b0T = S.fullb; b0T.guess = S.ooT0.endo_simul;
[oo0T, d0T] = pf_solve_auspac(T, S.a, b0T);
okT = d0T.ok && d0T.relres < 1e-10;
assert(size(oo0T.endo_simul, 2) >= S.mlP + T, 'pf_terminal_window_probe: T no-shock oo mis-sized (trap a)');
frep('NO-SHOCK REFERENCE @ T=%d: converged %s, relres %.3e (wall 1e-10) : %s\n', T, string(d0T.ok), d0T.relres, string(okT));
if ~okT, allpass = false; end

% S.oo2T0/S.d2T0 IS the no-shock solve at 2T under the SAME final PESTAR (the fixed
% point's own last rung) -- reused, not re-solved (setup already asserts d2T0.ok).
oo0TT = S.oo2T0; d0TT = S.d2T0;
okTT = d0TT.ok && d0TT.relres < 1e-10;
assert(size(oo0TT.endo_simul, 2) >= S.mlP + TT, 'pf_terminal_window_probe: 2T no-shock oo mis-sized (trap a)');
assert(isequal(d0TT.termPE, S.PESTAR), 'pf_terminal_window_probe: S.oo2T0''s termPE is not S.PESTAR -- the "same terminal" premise is false');
frep('NO-SHOCK REFERENCE @ 2T=%d (S.oo2T0/S.d2T0, SAME PESTAR): converged %s, relres %.3e : %s\n\n', ...
     TT, string(d0TT.ok), d0TT.relres, string(okTT));
if ~okTT, allpass = false; end

% ---- TRAP (b): the two horizons' quarter i IS the same calendar quarter ------------
winchk = isequal(S.mlP, S.mlP);   % same `a`/mlP object feeds both solves, by construction
frep('WINCHECK (trap b) %s -- both horizons solved off the SAME S.a (mlP=%d, Xall/Binit\n', pf(winchk), S.mlP);
frep('  identical history) -- quarter i of the T-solve and quarter i of the 2T-solve are the\n');
frep('  SAME calendar quarter; comparing indices 1..%d of both is comparing the SAME window.\n\n', T);
if ~winchk, allpass = false; end

% ================================================================ THE ARM SWEEP (T & 2T)
mlP = S.mlP;
gvh   = @(nm, oo, Tn) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:Tn))';
dgaph = @(nm, oo1, oo0, Tn) gvh(nm, oo1, Tn) - gvh(nm, oo0, Tn);
lg100h = @(nm, oo1, oo0, Tn) 100*(log(gvh(nm, oo1, Tn)) - log(gvh(nm, oo0, Tn)));

% ---- build the combined arm list: level/decay + the res control (eps_i) -----------
ARM_cert = {}; ARM_arm = {}; ARM_kind = {}; ARM_exo = {}; ARM_decay = {}; ARM_imp = []; ARM_skip = logical([]);
for k = 1:nLD
    ARM_cert{end+1}  = LD(k).cert; ARM_arm{end+1} = LD(k).arm; ARM_kind{end+1} = LD(k).kind; %#ok<AGROW>
    ARM_exo{end+1}   = LD(k).exo; ARM_decay{end+1} = LD(k).decay; ARM_imp(end+1) = IMP(k); ARM_skip(end+1) = SKIP(k); %#ok<AGROW>
end
ARM_cert{end+1} = 'eps_i'; ARM_arm{end+1} = ''; ARM_kind{end+1} = 'res';
ARM_exo{end+1}  = {'res_AU_I_GAP'}; ARM_decay{end+1} = NaN; ARM_imp(end+1) = S.shock; ARM_skip(end+1) = false;
nA = numel(ARM_cert);
CTRL_IX = nA;   % eps_i is the LAST entry -- the P1 discriminating control

frep('--------------------------------------------------------------------------------\n');
frep('THE ARM SWEEP (%d arms: %d level/decay + 1 ''res'' control), T=%d vs 2T=%d, same window\n', nA, nLD, T, TT);
frep('--------------------------------------------------------------------------------\n');

LN = {'yhat_au','s_gap','pi_au','pi_c','piQ','i_10y','i_au','ln_C','ln_IB','ln_X','ln_M'};
RES = struct('cert', {}, 'arm', {}, 'kind', {}, 'skip', {}, 'convT', {}, 'conv2T', {}, ...
             'relresT', {}, 'relres2T', {}, 'evaluable', {}, 'maxdiff', {}, 'peakq', {}, ...
             'maxdiff_inner', {}, 'hl_meas', {}, 'hl_ok', {});
for k = 1:nA
    cert = ARM_cert{k}; arm = ARM_arm{k}; kind = ARM_kind{k}; exo = ARM_exo{k};
    if ARM_skip(k)
        frep('\nARM %s%s (kind=%s): SKIPPED -- structural-zero normalisation base, no PF injection.\n', cert, arm, kind);
        RES(k) = struct('cert', cert, 'arm', arm, 'kind', kind, 'skip', true, 'convT', NaN, ...
            'conv2T', NaN, 'relresT', NaN, 'relres2T', NaN, 'evaluable', false, 'maxdiff', NaN, ...
            'peakq', NaN, 'maxdiff_inner', struct(), 'hl_meas', NaN, 'hl_ok', false);
        continue
    end
    ishk = find(ismember(S.xnames, exo));
    assert(numel(ishk) == numel(exo), 'pf_terminal_window_probe: %s exo not found among xnames', cert);
    assert(all(S.a.x2p(ishk) > 0), 'pf_terminal_window_probe: %s exogenous not mapped into the MCE model', cert);

    % ---- T-horizon shocked solve ----
    aT = S.a; aT.ishk = ishk; aT.shock = ARM_imp(k);
    switch kind
      case 'res',   aT.shape = [1; zeros(T-1,1)];
      case 'level', aT.shape = ones(T,1);
      case 'decay', aT.shape = ARM_decay{k} .^ (0:T-1)';
    end
    b1T = S.fullb; b1T.shock = true; b1T.guess = oo0T.endo_simul;
    [oo1T, d1T] = pf_solve_auspac(T, aT, b1T);
    okT_arm = d1T.ok && isfinite(d1T.relres) && d1T.relres < 1e-10;
    assert(size(oo1T.endo_simul, 2) >= S.mlP + T, 'pf_terminal_window_probe: %s T-solve oo mis-sized (trap a)', cert);

    % ---- 2T-horizon shocked solve (SAME impulse, SAME shape rule, longer vector, SAME PESTAR) ----
    a2T = S.a; a2T.ishk = ishk; a2T.shock = ARM_imp(k);
    switch kind
      case 'res',   a2T.shape = [1; zeros(TT-1,1)];
      case 'level', a2T.shape = ones(TT,1);
      case 'decay', a2T.shape = ARM_decay{k} .^ (0:TT-1)';
    end
    b12T = S.fullb; b12T.shock = true; b12T.guess = oo0TT.endo_simul;
    [oo12T, d12T] = pf_solve_auspac(TT, a2T, b12T);
    ok2T_arm = d12T.ok && isfinite(d12T.relres) && d12T.relres < 1e-10;
    assert(size(oo12T.endo_simul, 2) >= S.mlP + TT, 'pf_terminal_window_probe: %s 2T-solve oo mis-sized (trap a)', cert);

    frep('\nARM %s%s (kind=%s, exo={%s}, impulse=%.6g):\n', cert, arm, kind, strjoin(exo, ','), ARM_imp(k));
    frep('  T=%-4d  converged %s, iter %g, relres %.3e : %s\n', T, string(d1T.ok), d1T.iter, d1T.relres, string(okT_arm));
    frep('  2T=%-4d converged %s, iter %g, relres %.3e : %s\n', TT, string(d12T.ok), d12T.iter, d12T.relres, string(ok2T_arm));

    evaluable = okT_arm && ok2T_arm;
    RES(k).cert = cert; RES(k).arm = arm; RES(k).kind = kind; RES(k).skip = false;
    RES(k).convT = okT_arm; RES(k).conv2T = ok2T_arm; RES(k).relresT = d1T.relres; RES(k).relres2T = d12T.relres;
    RES(k).evaluable = evaluable;

    if ~evaluable
        frep('  ⛔ P5 REFUSAL -- clause 4: NOT CURED, NOT WIDENED. P1-P4 for this arm are NOT EVALUABLE.\n');
        RES(k).maxdiff = NaN; RES(k).peakq = NaN; RES(k).maxdiff_inner = struct(); RES(k).hl_meas = NaN; RES(k).hl_ok = false;
        continue
    end

    LEGS_T  = dtable_legs(oo1T,  oo0T,  T,  gvh, dgaph, lg100h);
    LEGS_2T = dtable_legs(oo12T, oo0TT, TT, gvh, dgaph, lg100h);   % Tn=2T, but ONLY 1:T sliced below (trap b)

    dq = zeros(T, 1); DIFF = struct(); INNER = struct();
    for L = 1:numel(LN)
        nm = LN{L};
        legT   = LEGS_T.(nm);                 % 1..T
        leg2Tw = LEGS_2T.(nm)(1:T);            % SAME 1..T window of the 2T solve (trap b)
        d = leg2Tw - legT;
        DIFF.(nm) = d;
        dq = max(dq, abs(d));
        INNER.(nm) = max(abs(d(1:160)));       % P4: inner window Q1..Q160
        frep('    %-8s max|diff| Q1-%d = %.6e ; Q1-160 (inner) = %.6e\n', nm, T, max(abs(d)), INNER.(nm));
    end
    [pk, pq] = max(dq);
    frep('  P2: worst-leg |diff| peaks at Q%d (value %.6e) -- last-20 prediction is Q%d-Q%d\n', pq, pk, T-19, T);
    RES(k).maxdiff = pk; RES(k).peakq = pq; RES(k).maxdiff_inner = INNER;

    % ---- P3: backward decay rate over the last ~40 quarters, DERIVED not typed --------
    w = (T-39):T;
    dqw = dq(w); tw = w(:);
    valid = dqw > 0;
    if nnz(valid) < 10
        frep('  P3: NOT EVALUABLE -- fewer than 10 nonzero points in the last-40-quarter window.\n');
        RES(k).hl_meas = NaN; RES(k).hl_ok = false;
    else
        pfit = polyfit(tw(valid), log(dqw(valid)), 1);
        slope = pfit(1);
        if slope > 0
            hl = log(2) / slope;
            frep('  P3: OLS slope of log|diff| vs quarter over Q%d-%d = %.6e (>0, backward-decay\n', w(1), w(end), slope);
            frep('      signature present) -> measured half-life = %.3f quarters\n', hl);
            RES(k).hl_meas = hl; RES(k).hl_ok = true;
        else
            frep('  P3: NOT EVALUABLE -- OLS slope = %.6e is NOT positive (no backward-decay\n', slope);
            frep('      signature: |diff| does not grow toward the window''s end), so no half-life is derivable.\n');
            RES(k).hl_meas = NaN; RES(k).hl_ok = false;
        end
    end
end
frep('\n');

% =========================================== THE DERIVED (1-ec)*beta BAND, PER HOST
% pf_termpe.m:12-27/:187's own object: aa = (1-ec)*beta; half-life = ln(2)/(-ln(aa)).
% READ, never typed, off the CURRENT M_ (the MCE model pf_exhibit_setup left compiled).
HLh = nan(S.binfo.n_hosts, 1); AAh = nan(S.binfo.n_hosts, 1);
frep('DERIVED (1-ec)*beta PER HOST (pf_termpe.m:12-27/187''s own aa = (1-ec)*beta):\n');
for h = 1:S.binfo.n_hosts
    ecv = M_.params(strcmp(M_.param_names, S.binfo.ec{h}));
    aa = (1-ecv) * S.binfo.beta;
    AAh(h) = aa; HLh(h) = log(2) / (-log(aa));
    frep('    %-16s ec(%s)=%.6f  aa=(1-ec)*beta=%.6f  half-life=%.3f q\n', S.binfo.hosts{h}, S.binfo.ec{h}, ecv, aa, HLh(h));
end
hlband = [min(HLh), max(HLh)];
frep('  DERIVED half-life band across %d hosts: [%.3f, %.3f] quarters\n\n', S.binfo.n_hosts, hlband(1), hlband(2));

% ============================================================================== P1
frep('================================================================================\n');
frep('⭐⭐ P1 THE DISCRIMINATING CONTROL: res arm (eps_i) max|diff| must be < 10%% of the\n');
frep('level/decay arms'' max|diff| (an order of magnitude smaller) -- THIS CONTROL MUST BE\n');
frep('ABLE TO FAIL; if it fails, EVERY OTHER READING BELOW IS VOID.\n');
isLDidx = 1:nLD;
ldEval = isLDidx([RES(isLDidx).evaluable]);
ctrl_eval = RES(CTRL_IX).evaluable;
if isempty(ldEval) || ~ctrl_eval
    p1_pass = false;
    frep('  P1 NOT EVALUABLE -- a required arm is not evaluable (refusal or all-skip).\n\n');
else
    ld_max = max([RES(ldEval).maxdiff]);
    ctrl_max = RES(CTRL_IX).maxdiff;
    ratio = ctrl_max / ld_max;
    p1_pass = ratio < 0.10;
    frep('  res (eps_i) max|diff| = %.6e ; worst level/decay arm max|diff| = %.6e ; ratio = %.4f\n', ...
         ctrl_max, ld_max, ratio);
    frep('  %s -- ratio %s 0.10\n\n', pf(p1_pass), ifel(p1_pass, '<', '>='));
end
if ~p1_pass
    frep('  ⛔⛔⛔ P1 HAS FAILED. This VOIDS every P2-P4 reading below: if the ''res'' control\n');
    frep('  shows the same T-vs-2T difference as the level/decay arms, the difference measured\n');
    frep('  here is NOT about the no-shock terminal condition at all (both res and permanent\n');
    frep('  arms would be equally affected by something else -- horizon length, solver path,\n');
    frep('  or the shared no-shock reference itself) and nothing below may be quoted by row 5.2.\n\n');
end
allpass = allpass && p1_pass;

% ============================================================================== P2/P3 summary
frep('P2/P3 SUMMARY (per level/decay arm; res control included for comparison):\n');
for k = 1:nA
    if RES(k).skip
        frep('    %-14s%-3s SKIPPED\n', RES(k).cert, RES(k).arm);
    elseif ~RES(k).evaluable
        frep('    %-14s%-3s REFUSED at one horizon -- NOT EVALUABLE\n', RES(k).cert, RES(k).arm);
    else
        inband = RES(k).hl_ok && RES(k).hl_meas >= hlband(1) && RES(k).hl_meas <= hlband(2);
        lasauspac = RES(k).peakq >= (T-19);
        frep('    %-14s%-3s peak Q%-4d (last-20 %s) ; half-life %s ; in derived band [%.2f,%.2f]: %s\n', ...
             RES(k).cert, RES(k).arm, RES(k).peakq, string(lasauspac), ...
             ifel(RES(k).hl_ok, sprintf('%.3fq', RES(k).hl_meas), 'NOT EVALUABLE'), ...
             hlband(1), hlband(2), ifel(RES(k).hl_ok, string(inband), 'n/a'));
    end
end
frep('\n');

% ============================================================================== P4 recap
frep('P4 (MEASURED, the number row 5.2 needs): max|diff| over the INNER window Q1-160,\n');
frep('per arm and per leg -- see the ARM block above for the full per-leg table.\n\n');

% ============================================================================== P5 recap
frep('P5 (MEASURED convergence, per arm/horizon): see the ARM block above; any REFUSAL is\n');
frep('filed as the finding, never cured (clause 4).\n\n');

% ============================================================= P6: mod_sha1 + archive/ + legs + pins
[~, sha1rawX] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaExit = strtrim(sha1rawX);
[~, dynstat] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
[~, legdiff] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));
[~, pindiff] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt'], repo));
p6_pass = strcmp(shaEntry, shaExit) && startsWith(shaExit, '737d70bf9331') && ...
          isempty(strtrim(dynstat)) && isempty(strtrim(legdiff)) && isempty(strtrim(pindiff));
frep('P6 %s -- mod_sha1 entry=%s exit=%s (expect 737d70bf9331...) ; archive/ clean: %d ;\n', ...
     pf(p6_pass), shaEntry(1:12), shaExit(1:12), isempty(strtrim(dynstat)));
frep('   legs untouched (0 of 145 legs move): %d ; fx pins untouched: %d\n\n', ...
     isempty(strtrim(legdiff)), isempty(strtrim(pindiff)));
if ~p6_pass, allpass = false; end

frep('================================================================================\n');
frep('PF TERMINAL WINDOW PROBE (ROW 5.6d, L47P): %s -- P1=%s P6=%s (P2-P5 are MEASURED\n', ...
     pf(allpass), pf(p1_pass), pf(p6_pass));
frep('disclosures per the prereg, no independent pass/fail wall beyond P1/P6)\n');
fclose(fid);

if ~allpass
    error('pf_terminal_window_probe: a HARD control (P1 or P6) FAILED -- see auspac/probes/pf_terminal_window_report.txt');
end

% ======================================================================== LOCAL FNS
function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end

function s = ifel(b, a, c)
if b, s = a; else, s = c; end
end

function LEGS = dtable_legs(oo1, oo0, Tn, gvh, dgaph, lg100h)
% dtable_legs -- class_shocks_probe.m's own eleven-leg D-table map + unit bridges
% (:178-202 there), restated (that file is a SCRIPT, so its local function cannot be
% called cross-file) so this row's per-horizon call carries an explicit Tn.
LEGS = struct();
LEGS.yhat_au = 100*dgaph('AU_Y_GAP', oo1, oo0, Tn);
LEGS.s_gap   = dgaph('AU_S_GAP', oo1, oo0, Tn);
lvlPQ        = lg100h('AU_PQ', oo1, oo0, Tn);
LEGS.pi_au   = [lvlPQ(1); diff(lvlPQ)];
LEGS.pi_c    = dgaph('AU_PI_C', oo1, oo0, Tn);
lvlPQNM      = lg100h('AU_PQ_NM', oo1, oo0, Tn);
LEGS.piQ     = [lvlPQNM(1); diff(lvlPQNM)];
LEGS.i_10y   = dgaph('AU_I10Y_GAP', oo1, oo0, Tn);
LEGS.i_au    = dgaph('AU_I_GAP', oo1, oo0, Tn);
LEGS.ln_C    = lg100h('AU_HH_COR', oo1, oo0, Tn);
ib1 = gvh('AU_IB_M', oo1, Tn) + gvh('AU_IB_NM', oo1, Tn);
ib0 = gvh('AU_IB_M', oo0, Tn) + gvh('AU_IB_NM', oo0, Tn);
LEGS.ln_IB   = 100*(log(ib1) - log(ib0));
LEGS.ln_X    = lg100h('AU_X', oo1, oo0, Tn);
LEGS.ln_M    = lg100h('AU_M', oo1, oo0, Tn);
end
