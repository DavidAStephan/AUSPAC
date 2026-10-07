% pf_class_shocks_probe -- ROW 5.6 (research/model_build/dd_twin_port/lean/ROW_5.6.md), tag L44P, PROBE-ONLY: no
% `.mod` edit, no battery owed (the 4c-H1/L36P precedent), NO WALL/PIN/RATCHET added.
%
% WHAT THIS IS: pf_monetary_irf.m is a WALLED, monetary-only PF exhibit (fx_ok, the
% fx_phase ratchet, two pin writes). Generalising it in place would put eight shocks
% behind walls pinned for one. Instead this is a NEW REPORTING-ONLY probe beside it,
% sweeping EVERY arm of shock_defs('class') (the twelve-arm class comparator, ROW 5.1)
% through the FORWARD (PF/MCE) auspac, using the pf_exhibit_setup.m OPTIONAL 3RD ARG this
% row built (P1: byte-identical to HEAD when omitted -- the ten existing callers are
% untouched). R9-P doctrine: every number here is a DIFFERENCE (shocked minus no-shock),
% baseline disclosed, never a level.
%
% ⚠⚠⚠ THE SHOCK SHAPE THIS PROBE CAN INJECT IS WHATEVER pf_solve_auspac.m ALREADY
% SUPPORTS, UNEDITED (out of this row's file list): a SINGLE Q1 innovation, added once
% to `oo.exo_simul(a.mlP+1, a.x2p(a.ishk))` (pf_solve_auspac.m:129-131). pf_exhibit_setup's
% new `shk` arg generalises WHICH exogenous (one name or several, applied identically --
% pf_solve_auspac's own scalar broadcast already gives shock_run_arm's multi-exogenous
% loop for free) and HOW MUCH, never WHEN. So a `res`-kind arm (eps_i, eps_c, eps_s,
% eps_pibar_au, eps_g, eps_tot_perm, eps_pQ_nm) is injected in the SAME shape it is
% NORMALISED in -- a one-quarter innovation -- and pass 2 is a faithful PF analogue of
% the certified shock. A `level`/`decay`-kind arm (eps_ustar x2, eps_pop_bar x2, eps_wdr)
% is NORMALISED on its TRUE permanent/decaying shape (the backward two-pass below,
% phase_attribution.m:177-179's own machinery, reproduces `shock_run_arm`'s real 'level'
% kind switch), then INJECTED as a Q1-only impulse of that computed size -- because a
% permanent/decaying exogenous PATH is a shape this exhibit does not support without
% touching pf_solve_auspac.m. §Object's own words: "PESTAR is derived ONCE on the no-shock
% path, so a PERMANENT shock's own terminal condition is not the one it is solved
% against." Whether THAT mismatch (or the shape mismatch disclosed here) manifests as a
% refusal is MEASURED below, never assumed, and never cured by widening anything
% (clause 4) -- a refusal on these five arms is itself the row's finding.
%
% D-TABLE SERIES: the eleven-leg mapping and unit bridges are class_shocks_probe.m's OWN
% (yhat_au/s_gap/pi_au/pi_c/piQ/i_10y/i_au/ln_C/ln_IB/ln_X/ln_M; :178-202 there), reused
% here VERBATIM (translated from that script's backward dseries objects to this one's
% forward PF `oo.endo_simul` matrices via the same `gv`/log-diff idiom pf_monetary_irf.m
% uses) -- not reinvented. class_shocks_probe.m is a SCRIPT, not a function file, so its
% local functions cannot be called cross-file; the formulas are restated, not the
% mechanism (no new auspac-name map, no new unit bridge).
%
% EFFICIENCY, PROVEN NOT ASSUMED: pf_map_auspac.m stores `ishk`/`shock` on the returned
% map and uses them for NOTHING else (e2p/x2p/auxIdx/eqvars/Xall/Binit are built before
% and do not read them) -- so cloning `S0.a` and overriding `.ishk`/`.shock` is IDENTICAL
% to a fresh `pf_exhibit_setup(T, [], shk)` call with the same T. CONTROL C0 below proves
% this by running BOTH for eps_i and asserting `isequaln`, so the other eleven arms use
% the cheap clone rather than eleven more full dynare recompiles + PESTAR derivations
% (which do not depend on shk at all: PESTAR's ramp/fp solves never set opt.shock).
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the
% path. MATLAB segfaults at teardown after PF runs (§1.-66) -- judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_class_shocks_probe: CWD must be auspac/model');
root = fileparts(pwd);                                     % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'probes', 'pf_class_shocks_report.txt');

% ---- the standing token is load-bearing: a PF regression stops the session ------
p2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_class_shocks_probe: PF PHASE-2 PROBE is not at PASS -- regression, stop the session');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-auspac PF EXHIBIT -- ROW 5.6 (ledger, register), tag L44P, PROBE-ONLY.\n');
frep('rule: research/model_build/dd_twin_port/lean/ROW_5.6.md. No .mod edit, no battery owed, no wall/pin/ratchet.\n');
frep('every number is a DIFFERENCE (shocked minus no-shock PF path), R9-P doctrine.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
T = 200;

% ================================================ P1: ENTRY SNAPSHOT (P5/P6 exit-checked)
[~, sha1raw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaEntry = strtrim(sha1raw);

% ================================================================ THE PIN-FILE PARSE
% eps_pQ_nm's own bridged shock size, class_shocks_probe.m's idiom restated (that script
% is a SCRIPT, its local `parse_pin_shocksize` cannot be called cross-file -- same regex,
% same pin line, no literal fallback).
pintxt = fileread(pinfile);
t = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once');
assert(~isempty(t), 'pf_class_shocks_probe: cost-push shock size did not parse from the pin file');
pp_target = str2double(t{1});
UNIT_BRIDGE = 100;                                     % percent -> fraction, VISIBLE (CLAUDE.md)

% ================================================== THE BACKWARD TWO-PASS NORMALISATION
% Dedicated backward baseline at T (phase_attribution.m:75-93's own T=200 convention --
% NOT pf_exhibit_setup's internal 2T span, so shock_run_arm's 'decay' case, which sizes
% its exponent vector off T, never mismatches Xall's row count).
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(T);
sim0B = simul_backward_model(initB, T, innov0B);
rsB   = (lastB+1):(lastB+T);
frep('BACKWARD NORMALISATION BASELINE: T = %d from %s ; res_carry ''%s'' / window %d / decay %.3g\n', ...
     T, char(lastB+1), bdescB.res_carry, bdescB.res_window, bdescB.res_decay);
frep('(dedicated auspac_baseline(T) call, phase_attribution.m''s own T -- NOT pf_exhibit_setup''s\n');
frep('internal 2T span, so the ''decay'' arm''s exponent vector never dimension-mismatches)\n\n');

IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
ARMS = shock_defs('class');
nA = numel(ARMS);
IMP  = nan(nA, 1);
NOTE = cell(nA, 1);
SKIP = false(nA, 1);         % structural-zero-base arms (equivalence_battery.m's own class)
for k = 1:nA
    sh = ARMS(k);
    if strcmp(sh.cert, 'eps_pQ_nm')
        IMP(k)  = pp_target / UNIT_BRIDGE;
        NOTE{k} = sprintf('bridged pin shock size (class_shocks_probe.m idiom): %.4g pp /%d = %.6g', ...
                           pp_target, UNIT_BRIDGE, IMP(k));
    else
        ixr = IX(strcmp(IX.shock, sh.cert), :);
        assert(height(ixr) == 1, 'pf_class_shocks_probe: shock_index.csv row missing/ambiguous for %s', sh.cert);
        target = ixr.target_size;
        % ⚠ P66 (equivalence_battery.m:96-123), REUSED VERBATIM, not reinvented: the pass-1
        % PROBE scale steps down from 1.0 when the host is nonlinear at a unit innovation
        % (measured on eps_g's res_AU_G -- the backward Newton dies inside Dynare rather
        % than returning a flag). Step down by 100x until finite, base measured PER UNIT
        % probe. A smaller probe is BETTER conditioned, not worse -- pass 2 rescales to the
        % certified target either way.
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
        assert(~isempty(s1b), 'pf_class_shocks_probe: pass-1 probe never returned finite for %s (down to 1e-8)', sh.cert);
        stepnote = '';
        if p1 ~= 1.0, stepnote = sprintf(' [pass-1 probe STEPPED DOWN to %.0e, P66]', p1); end
        b1 = shock_base_of(sh.base_kind, s1b, sim0B, rsB, lastB) / p1;   % per-UNIT probe
        if abs(b1) < 1e-12
            IMP(k)  = NaN; SKIP(k) = true;
            NOTE{k} = sprintf('⛔ NORMALISATION BASE %.3e BELOW THE 1e-12 FLOOR (equivalence_battery.m''s own class) -- MEASURED STRUCTURAL FACT (predicted for eps_pop_bar arm A by shock_defs.m''s own comment), no PF leg run for this arm%s', b1, stepnote);
        else
            % up to four refinement passes (equivalence_battery.m's own bound), stop at 1% (K3)
            scale = target / b1; npass = 1; b2 = b1; normerr = Inf;
            while true
                [s1b2, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB);
                b2 = shock_base_of(sh.base_kind, s1b2, sim0B, rsB, lastB); npass = npass + 1;
                normerr = abs(b2 - target) / abs(target);
                if normerr < 0.01 || npass >= 4, break, end
                scale = scale * target / b2;
            end
            IMP(k)  = scale;
            NOTE{k} = sprintf('two-pass (phase_attribution.m:177-179 / equivalence_battery.m''s P66 step-down + K3 refine): b1=%.6g, target=%.4g, %d pass(es), final err %.3f%%%s', ...
                               b1, target, npass, 100*normerr, stepnote);
        end
    end
    frep('ARM %-14s%-3s kind=%-6s exo={%s} impulse=%.8g%s\n  %s\n', sh.cert, sh.arm, sh.kind, ...
         strjoin(sh.exo, ','), IMP(k), ifel(SKIP(k), ' (SKIPPED -- see note)', ''), NOTE{k});
end
frep('\n');

% ================================================================= THE FORWARD (PF) SIDE
S0 = pf_exhibit_setup(T);              % ONE full compile + PESTAR derivation (default shk)
global M_ options_
frep('SETUP (via pf_exhibit_setup, default shk -- P1 runtime check below): %d PAC hosts,\n', S0.binfo.n_hosts);
frep('  beta = %.4f ; PESTAR derived ONCE at 2T = %d (fp %d iters, last move %.1e), held FIXED\n', ...
     S0.binfo.beta, 2*T, numel(S0.fpPS), S0.fpPS(end));
frep('  in EVERY arm below -- ROW 5.6''s own open question, never re-derived per arm.\n\n');

% ---- P1 (⭐ HARD CONSTRAINT): default shk reproduces TODAY's res_AU_I_GAP + pin size ----
pintk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
exp_shock = str2double(pintk{1});
exp_ishk  = find(strcmp(S0.xnames, 'res_AU_I_GAP'));
p1_runtime = isequal(S0.ishk, exp_ishk) && S0.shock == exp_shock;
% textual: the CURRENT (edited) file must still contain HEAD's three default-block
% statements VERBATIM (whitespace/indentation aside) inside the isempty(shk) branch --
% moved, not rewritten. Built from HEAD's own text so a future HEAD move cannot go stale
% silently: the three statements are read off HEAD, then searched for (indent-agnostic)
% in the working file.
[~, headtxt] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/model/pf_exhibit_setup.m', repo));
esc  = @(s) regexptranslate('escape', s);
tok3 = regexp(headtxt, ['(S\.shock = str2double\(tk\{1\}\);)\s*\n\s*' ...
    '(S\.ishk\s*=\s*find\(strcmp\(S\.xnames, ''res_AU_I_GAP''\)\);)\s*\n\s*' ...
    '(assert\([^\n]*res_AU_I_GAP not an exogenous of the joint model[^\n]*\);)'], 'tokens', 'once');
assert(~isempty(tok3), 'pf_class_shocks_probe: P1 textual anchor not found in HEAD''s pf_exhibit_setup.m');
curtxt = fileread(fullfile(root, 'model', 'pf_exhibit_setup.m'));
pat3 = ['\n\s*' esc(tok3{1}) '\s*\n\s*' esc(tok3{2}) '\s*\n\s*' esc(tok3{3})];
p1_textual = ~isempty(regexp(curtxt, pat3, 'once'));
p1_pass = p1_runtime && p1_textual;
frep('P1 %s -- default (no shk) S.ishk=%d (expect %d), S.shock=%.6f (expect %.6f) [runtime %s];\n', ...
     pf(p1_pass), S0.ishk, exp_ishk, S0.shock, exp_shock, string(p1_runtime));
frep('   HEAD''s five default-block lines found VERBATIM inside the new file''s isempty(shk)\n');
frep('   branch (textual %s) -- moved, not rewritten. The other nine callers are not\n', string(p1_textual));
frep('   independently re-run here (NOT BUILDABLE within one probe''s scope); this is the\n');
frep('   structural guarantee clause 3''s P1 rests on: the code path they hit is untouched.\n\n');
if ~p1_pass, allpass = false; end

% ---- the SHARED no-shock reference: arm-independent (opt.shock unset) --------------
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
okBase = d0.ok && d0.relres < 1e-10;
frep('NO-SHOCK REFERENCE (shared across all %d arms): converged %s, relres %.3e (wall 1e-10) : %s\n\n', ...
     nA, string(d0.ok), d0.relres, string(okBase));
if ~okBase, allpass = false; end

% ---- CONTROL C0: the clone-vs-fresh-call equivalence, proven not assumed -----------
ix_i = find(strcmp({ARMS.cert}, 'eps_i'), 1);
shk_i = struct('name', {ARMS(ix_i).exo}, 'size', IMP(ix_i));
S_fresh = pf_exhibit_setup(T, [], shk_i);
a_clone = S0.a;
a_clone.ishk  = find(ismember(S0.xnames, ARMS(ix_i).exo));
a_clone.shock = IMP(ix_i);
c0_pass = isequaln(S_fresh.a, a_clone);
frep('C0 %s -- pf_exhibit_setup(T,[],shk) FRESH for eps_i == S0.a cloned+overridden\n', pf(c0_pass));
frep('   (isequaln on the whole map struct): %d. Proves the other 10 arms below may use\n', c0_pass);
frep('   the cheap clone (pf_map_auspac.m stores ishk/shock and uses them for nothing else).\n\n');
if ~c0_pass, allpass = false; end

% ================================================================ THE TWELVE-ARM SWEEP
mlP = S0.mlP;
gv    = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
dgap  = @(nm, oo1, oo0) gv(nm, oo1) - gv(nm, oo0);
lg100 = @(nm, oo1, oo0) 100*(log(gv(nm, oo1)) - log(gv(nm, oo0)));

frep('--------------------------------------------------------------------------------\n');
frep('THE TWELVE-ARM SWEEP (peak over Q1-%d, and Q1 itself, D-table series --\n', T);
frep('class_shocks_probe.m''s eleven-leg map+bridges, reused verbatim)\n');
frep('--------------------------------------------------------------------------------\n');

RES = struct('cert',{},'arm',{},'kind',{},'ok',{},'iter',{},'relres',{},'conv',{},'legs',{},'skip',{});
for k = 1:nA
    sh = ARMS(k);
    if SKIP(k)
        frep('\nARM %s%s (kind=%s, exo={%s}): SKIPPED -- structural-zero normalisation base\n', ...
             sh.cert, sh.arm, sh.kind, strjoin(sh.exo, ','));
        frep('  (equivalence_battery.m''s own class; see the ARM note above). No PF injection.\n');
        RES(k) = struct('cert', sh.cert, 'arm', sh.arm, 'kind', sh.kind, 'ok', NaN, 'iter', NaN, ...
                         'relres', NaN, 'conv', NaN, 'legs', struct(), 'skip', true);
        continue
    end
    a_arm = S0.a;
    a_arm.ishk  = find(ismember(S0.xnames, sh.exo));
    assert(numel(a_arm.ishk) == numel(sh.exo), 'pf_class_shocks_probe: %s exo not found among xnames', sh.cert);
    % clause 4: a silently-dropped exogenous (present in the backward model, absent
    % from the MCE model's own exogenous set) would inject a ZERO shock and report a
    % clean solve on nothing -- caught here as a loud failure, never a quiet skip.
    assert(all(S0.a.x2p(a_arm.ishk) > 0), ...
           'pf_class_shocks_probe: %s exogenous not mapped into the MCE model (x2p=0)', sh.cert);
    a_arm.shock = IMP(k);
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
    [oo1, d1] = pf_solve_auspac(T, a_arm, b1);
    conv = d1.ok && isfinite(d1.relres) && d1.relres < 1e-10;

    irf_Y    = 100*dgap('AU_Y_GAP', oo1, oo0);
    irf_S    = dgap('AU_S_GAP', oo1, oo0);
    lvlPQ    = lg100('AU_PQ', oo1, oo0);
    irf_PIau = [lvlPQ(1); diff(lvlPQ)];
    irf_PICc = dgap('AU_PI_C', oo1, oo0);
    lvlPQNM  = lg100('AU_PQ_NM', oo1, oo0);
    irf_piQ  = [lvlPQNM(1); diff(lvlPQNM)];
    irf_I10Y = dgap('AU_I10Y_GAP', oo1, oo0);
    irf_IAU  = dgap('AU_I_GAP', oo1, oo0);
    irf_lnC  = lg100('AU_HH_COR', oo1, oo0);
    ib1 = gv('AU_IB_M', oo1) + gv('AU_IB_NM', oo1);
    ib0 = gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0);
    irf_lnIB = 100*(log(ib1) - log(ib0));
    irf_lnX  = lg100('AU_X', oo1, oo0);
    irf_lnM  = lg100('AU_M', oo1, oo0);

    LEGS = struct('yhat_au', irf_Y, 's_gap', irf_S, 'pi_au', irf_PIau, 'pi_c', irf_PICc, ...
                  'piQ', irf_piQ, 'i_10y', irf_I10Y, 'i_au', irf_IAU, 'ln_C', irf_lnC, ...
                  'ln_IB', irf_lnIB, 'ln_X', irf_lnX, 'ln_M', irf_lnM);
    LN = fieldnames(LEGS);

    frep('\nARM %s%s (kind=%s, exo={%s}, impulse=%.6g): converged %s, iter %g, relres %.3e : %s\n', ...
         sh.cert, sh.arm, sh.kind, strjoin(sh.exo, ','), IMP(k), string(d1.ok), d1.iter, d1.relres, string(conv));
    if d1.ok == 0 && isfield(oo1, 'deterministic_simulation')
        frep('  ⚠ Newton status=0 (NOT converged): iter=%g hit maxit=%g, oo.deterministic_simulation.error=%.4e\n', ...
             d1.iter, options_.simul.maxit, oo1.deterministic_simulation.error);
        frep('  (pf_resid_auspac''s OWN relres above is a DIFFERENT metric and can read small while\n');
        frep('  Dynare''s own status is 0 -- MEASURED as-is, maxit never raised to cure it, clause 4)\n');
    end
    if ~strcmp(sh.kind, 'res')
        frep('  ⚠ kind=%s NORMALISED on its TRUE shape (backward two-pass) but INJECTED as a\n', sh.kind);
        frep('  Q1-only PF impulse (pf_solve_auspac.m''s only mechanism) -- shape mismatch DISCLOSED,\n');
        frep('  not cured. CONVERGED/REFUSED here is MEASURED, per P3, never gated.\n');
    end
    for L = 1:numel(LN)
        nm = LN{L}; v = LEGS.(nm);
        [~, q] = max(abs(v)); pk = v(q); q1 = v(1);
        frep('    %-8s peak %+11.6f @Q%-3d  Q1 %+11.6f\n', nm, pk, q, q1);
    end
    RES(k) = struct('cert', sh.cert, 'arm', sh.arm, 'kind', sh.kind, 'ok', d1.ok, 'iter', d1.iter, ...
                     'relres', d1.relres, 'conv', conv, 'legs', LEGS, 'skip', false);
end
frep('\n');

% ================================================================ P2: RES ARMS CONVERGE
isres = strcmp({RES.kind}, 'res');
p2_pass = all([RES(isres).conv]);
frep('P2 %s -- every ''res'' arm converges under the SHARED terminal condition (relres < 1e-10):\n', pf(p2_pass));
for k = find(isres)
    frep('    %-14s%-3s iter %-4g relres %.3e : %s\n', RES(k).cert, RES(k).arm, RES(k).iter, RES(k).relres, string(RES(k).conv));
end
frep('\n');
if ~p2_pass, allpass = false; end

% ============================================================= P3: LEVEL/DECAY, MEASURED
isld = ~isres;
frep('P3 (⚠ MEASURED, not predicted -- a refusal here is the FINDING, never cured):\n');
for k = find(isld)
    if RES(k).skip
        frep('    %-14s%-3s kind=%-6s SKIPPED (structural-zero normalisation base, no PF run)\n', ...
             RES(k).cert, RES(k).arm, RES(k).kind);
    else
        frep('    %-14s%-3s kind=%-6s %s (relres %.3e)\n', RES(k).cert, RES(k).arm, RES(k).kind, ...
             ifel(RES(k).conv, 'CONVERGED', 'REFUSED'), RES(k).relres);
    end
end
frep('  (no pass/fail wall on this line -- P3 is a disclosure, not a control)\n\n');

% ---- C2 (⭐ NEGATIVE CONTROL, AND IT FIRES): a shape-blind injection collapses two
% DIFFERENT shocks into one. eps_ustar arm A is a PERMANENT level shift; arm B is the SAME
% shift DECAYED at production's rho_ustar = 0.97 (shock_defs.m: arm B exists precisely to
% "measure the size of the convention mismatch"). Under a Q1-only injection they cannot
% differ. If their PF paths are IDENTICAL, the exhibit is not running either shock, and no
% level/decay number in this report is that shock's PF response.
iA = find(strcmp({RES.cert},'eps_ustar') & strcmp({RES.arm},'A'), 1);
iB = find(strcmp({RES.cert},'eps_ustar') & strcmp({RES.arm},'B'), 1);
frep('C2 ⭐ NEGATIVE CONTROL -- eps_ustar arm A (level) against arm B (decay at rho=0.97):\n');
if isempty(iA) || isempty(iB) || RES(iA).skip || RES(iB).skip
    frep('   NOT EVALUABLE (an arm is absent or skipped)\n\n');
else
    fn = fieldnames(RES(iA).legs); dmax = 0;
    for r = 1:numel(fn)
        a = RES(iA).legs.(fn{r}); b = RES(iB).legs.(fn{r});
        dmax = max(dmax, max(abs(a(:) - b(:))));
    end
    frep('   max |ARM A path - ARM B path| over all %d D-table legs = %.3e\n', numel(fn), dmax);
    if dmax == 0
        frep('   ⛔ C2 FIRES: the two arms are BYTE-IDENTICAL. A permanent shift and a decaying\n');
        frep('   one must not produce the same path, so the level/decay arms are NOT DELIVERABLE:\n');
        frep('   every such number here answers a Q1 BLIP, not the certified shock.\n');
        frep('   ⚠ READ THIS CONTROL CORRECTLY -- IT IS A TAUTOLOGY CHECK, NOT A MEASUREMENT OF\n');
        frep('   pf_solve_auspac. This probe never forwards sh.kind/sh.decay to the PF side, so A\n');
        frep('   and B are handed IDENTICAL structs and identity is forced by THIS PROBE''S OWN\n');
        frep('   DESIGN. C2 would still fire after pf_solve_auspac gained multi-quarter injection,\n');
        frep('   unless the probe were also taught to forward the shape. The shape-blindness\n');
        frep('   itself is a [stated] CODE FACT at pf_solve_auspac.m:129-131 (Q1-only injection),\n');
        frep('   not an inference from this line. ⇒ row 5.6c is TWO edits: multi-quarter injection\n');
        frep('   in pf_solve_auspac.m AND this probe forwarding kind/decay.\n\n');
    else
        frep('   C2 does not fire: the arms differ, so the injection carries their shapes.\n\n');
    end
end

% ============================================= P4 (⭐ CONTROL): eps_i vs pf_monetary_irf
pmi_txt = fileread(fullfile(root, 'parity', 'pf_monetary_irf_report.txt'));
CMP = {'consumption', 'ln_C'; 'business inv', 'ln_IB'; 'prices (pi)', 'pi_au'; 'exchange rate', 's_gap'};
p4_pass = true; p4_worst = 0;
frep('P4 ⭐ CONTROL -- eps_i''s D-table legs vs pf_monetary_irf_report.txt''s own numbers,\n');
frep('  the FOUR object-identical shared legs (same variable, same transform):\n');
i_ei = find(strcmp({RES.cert}, 'eps_i'), 1);
for r = 1:size(CMP, 1)
    [pk_pmi, q_pmi] = parse_pfmon_leg(pmi_txt, CMP{r,1});
    v = RES(i_ei).legs.(CMP{r,2});
    [~, q_me] = max(abs(v)); pk_me = v(q_me);
    dabs = abs(pk_me - pk_pmi);
    ok = dabs < 1e-4;
    if dabs > p4_worst, p4_worst = dabs; end
    frep('    %-14s pf_monetary_irf %+9.4f @Q%-3d | this probe %+9.6f @Q%-3d | |diff| %.3e : %s\n', ...
         CMP{r,2}, pk_pmi, q_pmi, pk_me, q_me, dabs, pf(ok));
    if ~ok, p4_pass = false; end
end
frep('P4 %s -- worst |diff| = %.3e (wall 1e-4). A miss here means the generalised path gives\n', pf(p4_pass), p4_worst);
frep('  different physics on the one shock that already has a walled exhibit -- the\n');
frep('  generalisation would be WRONG, reported loudly, never tuned toward.\n\n');
if ~p4_pass, allpass = false; end

% ==================================================================== P5: NO NEW SURFACE
[~, pin1] = system(sprintf('cd %s && git --no-pager status --porcelain -- auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt', repo));
p5_pass = isempty(strtrim(pin1));
frep('P5 %s -- fx_phase_pin.txt / fx_q1_pos_pin.txt byte-identical (git status clean): %d\n\n', pf(p5_pass), p5_pass);
if ~p5_pass, allpass = false; end

% ============================================================= P6: mod_sha1 + dynare/ + legs
[~, sha1rawX] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaExit = strtrim(sha1rawX);
[~, dynstat] = system(sprintf('cd %s && git --no-pager status --porcelain -- dynare', repo));
[~, legdiff] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));
p6_pass = strcmp(shaEntry, shaExit) && startsWith(shaExit, '737d70bf9331') && ...
          isempty(strtrim(dynstat)) && isempty(strtrim(legdiff));
frep('P6 %s -- mod_sha1 entry=%s exit=%s (expect 737d70bf9331...) ; dynare/ clean: %d ;\n', ...
     pf(p6_pass), shaEntry(1:12), shaExit(1:12), isempty(strtrim(dynstat)));
frep('   equivalence_legs.csv/biphasic_legs.csv untouched (0 of 145 legs move): %d\n\n', isempty(strtrim(legdiff)));
if ~p6_pass, allpass = false; end

frep('================================================================================\n');
frep('PF CLASS SHOCKS PROBE (ROW 5.6, L44P): %s -- P1=%s C0=%s P2=%s P4=%s P5=%s P6=%s (P3 disclosure)\n', ...
     pf(allpass), pf(p1_pass), pf(c0_pass), pf(p2_pass), pf(p4_pass), pf(p5_pass), pf(p6_pass));
fclose(fid);

if ~allpass
    error('pf_class_shocks_probe: one or more controls FAILED -- see auspac/probes/pf_class_shocks_report.txt');
end

% ======================================================================== LOCAL FNS
function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end

function s = ifel(b, a, c)
if b, s = a; else, s = c; end
end

function [pk, pq] = parse_pfmon_leg(txt, name)
% parse_pfmon_leg -- scrapes pf_monetary_irf.m's OWN print line
%   "  <name>       <peak> <unit>    @Q<q>       <cert> ..."
% (pf_monetary_irf.m's frep format string, restated as a regex since that file is a
% SCRIPT and its formatting cannot be called cross-file).
pat = ['\n\s*' regexptranslate('escape', name) '\s+([-+][0-9.]+)\s+\S+\s+@Q(\d+)'];
tok = regexp(txt, pat, 'tokens', 'once');
assert(~isempty(tok), sprintf('parse_pfmon_leg: could not parse leg %s from pf_monetary_irf_report.txt', name));
pk = str2double(tok{1}); pq = str2double(tok{2});
end
