% hyb_class_shocks_probe -- ROW 7 (ledger 5.6b, research/model_build/dd_twin_port/lean/ROW_5.6b.md), tag L46P,
% PROBE-ONLY: no `.mod` edit, no battery owed (the 4c-H1/L36P precedent), NO WALL/PIN/
% RATCHET added.
%
% WHAT THIS IS: the HYBRID analogue of auspac/probes/pf_class_shocks_probe.m (ROW 5.6/
% 5.6c). `hyb_monetary_irf.m` is a WALLED, monetary-only HY exhibit (eight sign legs,
% fx_ok, the terminal classification, two `HY` pin writes). Generalising it in place
% would put eight shocks behind walls pinned for one. This is a NEW REPORTING-ONLY probe
% beside it, sweeping EVERY arm of shock_defs('class') (the twelve-arm class comparator)
% through the HYBRID AUSPAC via `pf_solve_ramp` -- reusing `hyb_monetary_irf.m`'s OWN setup
% idiom (compile the hyb model, re-assert options_.dynatol.f/x and simul.maxit after
% EVERY dynare() call -- dynare() resets them -- build the map with pf_map_auspac around
% hyb_monetary_irf.m:181), never inventing a second setup path.
%
% THE 5.6c DIVIDEND, ASSERTED NOT ASSUMED (P2): `pf_solve_ramp.m:63` calls
% `pf_solve_pereq`, which calls `pf_solve_auspac` (pf_solve_pereq.m:87) passing `a`
% UNCHANGED -- so ROW 5.6c's OPTIONAL `a.shape` (declared on the MAP, read at
% pf_solve_auspac.m:135) already reaches the HY solver through the ramp path with NO edit
% to `pf_solve_auspac`, `pf_solve_ramp` or `pf_map_auspac`. eps_ustar arm A (PERMANENT level,
% all quarters) vs arm B (decayed at rho=0.97) must DIFFER once run through this path;
% identical arms would mean the ramp path silently drops the shape.
%
% ⚠ `auspac/model/consumption_joint_hyb.mod` is a GENERATED, GITIGNORED artefact. This
% probe READS AND COMPILES it, and NEVER calls `build_joint_mce` to regenerate it -- the
% file on disk at entry is asserted byte-identical at exit (P5). `hyb_monetary_irf.m`'s
% own C-H8/C-H9/build/restore machinery (which DOES regenerate the hyb variant as part of
% its own contract) is therefore NOT reused here; only its compile/re-assert/map-building
% idiom is.
%
% ⛔ NO PIN IS WRITTEN, NO WALL IS ADDED (P3): `fx_phase_pin.txt` and `fx_q1_pos_pin.txt`
% are read by NOTHING in this file and are asserted git-clean entry to exit.
%
% D-TABLE SERIES: the eleven-leg mapping and unit bridges are pf_class_shocks_probe.m's
% OWN (yhat_au/s_gap/pi_au/pi_c/piQ/i_10y/i_au/ln_C/ln_IB/ln_X/ln_M), reused here
% VERBATIM (that script is a SCRIPT, its local functions cannot be called cross-file --
% the formulas are restated, not the mechanism). The ARM NORMALISATION block (backward
% two-pass sizing via `shock_run_arm`/`shock_base_of` on the BACKWARD model) is likewise
% pf_class_shocks_probe.m's own machinery, reused VERBATIM -- it is model-agnostic (it
% never touches PF or HY), so cloning it here is not a second definition of what a shock
% arm IS, only a second CALLER of the same shared files (shock_defs.m, shock_run_arm.m,
% shock_base_of.m).
%
% P1 (⭐ CONTROL, object-identity VERIFIED not assumed): only FOUR of the eleven D-table
% legs are the SAME VARIABLE under the SAME TRANSFORM as one of hyb_monetary_irf.m's own
% eight legs -- ln_C, ln_IB, pi_au, s_gap. That is checked MECHANICALLY below (a literal
% source-text search of hyb_monetary_irf.m's own construction lines), not asserted from
% memory. i_10y is EXCLUDED: hyb_monetary_irf.m's "term structure" leg is `4*dg('AU_I10Y_GAP')`
% (annualised), this D-table's `i_10y` is the bare `dg('AU_I10Y_GAP')` -- a visible ×4
% bridge, a DIFFERENT transform. yhat_au/GDP is EXCLUDED: hyb_monetary_irf.m's "GDP" leg
% is `lg('AU_YER')` (log-diff of the LEVEL), this D-table's `yhat_au` is
% `100*dgap('AU_Y_GAP',...)` (plain diff of the GAP) -- a DIFFERENT variable AND a
% DIFFERENT transform. Comparing either pair would be an object mismatch, not a control.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the
% path. MATLAB may segfault at teardown after a HY run (§1.-66's own note, hyb_monetary_irf
% .m:35) -- judge by the report token, printed before teardown.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hyb_class_shocks_probe: CWD must be auspac/model');
root = fileparts(pwd);                                     % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'probes', 'hyb_class_shocks_report.txt');

% ---- the standing PF PHASE-2 token is load-bearing (E2.1's own precondition, reused) ----
p2tok = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2tok, 'PF PHASE-2 PROBE: PASS'), ...
       ['hyb_class_shocks_probe: PF PHASE-2 PROBE is not at PASS -- a hybrid sweep built on ' ...
        'a terminal condition in question would be a fabricated number']);

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC HY EXHIBIT -- ROW 5.6b (ledger 7, register), tag L46P, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.6b.md. No .mod edit, no battery owed, no wall/pin/ratchet.\n');
frep('every number is a DIFFERENCE (shocked minus no-shock HY path), R9-P doctrine.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
T = 200; Tmax = T;

% ================================================ P5: ENTRY SNAPSHOT (exit-checked below)
hybFile = fullfile(root, 'model', 'consumption_joint_hyb.mod');
[~, shaHybRaw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint_hyb.mod', repo));
shaHybEntry = strtrim(shaHybRaw);
[~, sha1raw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaEntry = strtrim(sha1raw);

% ================================================================ THE PIN-FILE PARSE
pintxt = fileread(pinfile);
t = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once');
assert(~isempty(t), 'hyb_class_shocks_probe: cost-push shock size did not parse from the pin file');
pp_target = str2double(t{1});
UNIT_BRIDGE = 100;                                     % percent -> fraction, VISIBLE (CLAUDE.md)
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tk), 'hyb_class_shocks_probe: eps_i shock size did not parse from the pin file');
eps_i_shock = str2double(tk{1});

% ================================================================== BACKWARD MODEL FIRST
% hyb_monetary_irf.m's own L38A/L38B lesson: auspac_baseline's calibrateresiduals must run
% on the BACKWARD joint model (one residual per equation) -- compile it first, take
% names/baseline, THEN compile the hybrid.
% ⚠ `global` MUST be declared BEFORE the first post-compile options_ reassignment below --
% otherwise the reassignment creates a LOCAL shadow and dynare()'s reset silently survives.
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets every compile)
enames = M_.endo_names; xnames = M_.exo_names;
mlB = M_.maximum_lag;

% ==================================== THE BACKWARD TWO-PASS NORMALISATION (arm sizing)
% Dedicated backward baseline at T (pf_class_shocks_probe.m's own T=200 convention -- NOT
% the map-baseline's 2*Tmax span below, so shock_run_arm's 'decay' case, which sizes its
% exponent vector off T, never mismatches the column length it multiplies).
[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(T);
sim0B = simul_backward_model(initB, T, innov0B);
rsB   = (lastB+1):(lastB+T);
frep('BACKWARD NORMALISATION BASELINE: T = %d from %s ; res_carry ''%s'' / window %d / decay %.3g\n', ...
     T, char(lastB+1), bdescB.res_carry, bdescB.res_window, bdescB.res_decay);
frep('(dedicated auspac_baseline(T) call, pf_class_shocks_probe.m''s own T -- NOT the map-\n');
frep('baseline''s 2*Tmax span below, so the ''decay'' arm''s exponent vector never dimension-\n');
frep('mismatches)\n\n');

IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
ARMS = shock_defs('class');
nA = numel(ARMS);
IMP  = nan(nA, 1);
NOTE = cell(nA, 1);
SKIP = false(nA, 1);
for k = 1:nA
    sh = ARMS(k);
    if strcmp(sh.cert, 'eps_pQ_nm')
        IMP(k)  = pp_target / UNIT_BRIDGE;
        NOTE{k} = sprintf('bridged pin shock size (pf_class_shocks_probe.m idiom): %.4g pp /%d = %.6g', ...
                           pp_target, UNIT_BRIDGE, IMP(k));
    else
        ixr = IX(strcmp(IX.shock, sh.cert), :);
        assert(height(ixr) == 1, 'hyb_class_shocks_probe: shock_index.csv row missing/ambiguous for %s', sh.cert);
        target = ixr.target_size;
        % P66 (equivalence_battery.m:96-123), REUSED VERBATIM: step the pass-1 probe down
        % from 1.0 while the host is nonlinear at a unit innovation.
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
        assert(~isempty(s1b), 'hyb_class_shocks_probe: pass-1 probe never returned finite for %s (down to 1e-8)', sh.cert);
        stepnote = '';
        if p1 ~= 1.0, stepnote = sprintf(' [pass-1 probe STEPPED DOWN to %.0e, P66]', p1); end
        b1 = shock_base_of(sh.base_kind, s1b, sim0B, rsB, lastB) / p1;
        if abs(b1) < 1e-12
            IMP(k)  = NaN; SKIP(k) = true;
            NOTE{k} = sprintf('NORMALISATION BASE %.3e BELOW THE 1e-12 FLOOR (equivalence_battery.m''s own class) -- no HY leg run for this arm%s', b1, stepnote);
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
            NOTE{k} = sprintf('two-pass (P66 step-down + K3 refine): b1=%.6g, target=%.4g, %d pass(es), final err %.3f%%%s', ...
                               b1, target, npass, 100*normerr, stepnote);
        end
    end
    frep('ARM %-14s%-3s kind=%-6s exo={%s} impulse=%.8g%s\n  %s\n', sh.cert, sh.arm, sh.kind, ...
         strjoin(sh.exo, ','), IMP(k), ifel(SKIP(k), ' (SKIPPED -- see note)', ''), NOTE{k});
end
frep('\n');

% ============================================================ THE HY MAP-BASELINE
% hyb_monetary_irf.m's OWN order (:161-181): still on the BACKWARD model, build the
% 2*Tmax-span baseline for Binit/Xall, THEN compile the hybrid and map.
[init, innov0, exon, last, bdesc] = auspac_baseline(2*Tmax);
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
assert(~isempty(ishk), 'hyb_class_shocks_probe: res_AU_I_GAP not an exogenous of the backward model');
frep('MAP-BASELINE, READ from auspac_baseline(2*Tmax=%d): res_carry ''%s'' / window %d / decay %.3g,\n', ...
     2*Tmax, bdesc.res_carry, bdesc.res_window, bdesc.res_decay);
frep('   trend %s, eff_regime %s, rest_g %s\n\n', string(bdesc.trend), bdesc.eff_regime, bdesc.rest_g);

Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall  = zeros(2*Tmax, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

% ---- compile the HYBRID (existing, gitignored artefact -- NEVER regenerated) ----
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets every compile)
a0 = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, eps_i_shock);
frep('SETUP (hyb_monetary_irf.m''s own idiom): a0.ishk=%d (res_AU_I_GAP), a0.shock=%.6f (100bp,\n', a0.ishk, a0.shock);
frep('   pin-read); a0.mlP=%d (HY model''s own maximum_lag); a0.ipe empty : %s\n\n', a0.mlP, string(isempty(a0.ipe)));

% ================================================================= THE HY (PF-SOLVE-RAMP) SIDE
mlP = a0.mlP;
gv    = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
dgap  = @(nm, oo1, oo0) gv(nm, oo1) - gv(nm, oo0);
lg100 = @(nm, oo1, oo0) 100*(log(gv(nm, oo1)) - log(gv(nm, oo0)));

% ---- P1 disclosure table: OBJECT-IDENTITY VERIFIED, not assumed --------------------
% Literal source-text search of hyb_monetary_irf.m's own construction lines. A leg is
% marked OBJECT-IDENTICAL only if its exact formula text is found there.
hytxt = fileread(fullfile(root, 'parity', 'hyb_monetary_irf.m'));
idC   = contains(hytxt, "irf.C  = lg('AU_HH_COR');");
idIB  = contains(hytxt, "ibs1 = gv('AU_IB_M', oo1) + gv('AU_IB_NM', oo1);") && ...
        contains(hytxt, "ibs0 = gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0);") && ...
        contains(hytxt, "irf.IB = 100*(log(ibs1) - log(ibs0));");
idPI  = contains(hytxt, "lvlP   = lg('AU_PQ');") && contains(hytxt, "irf.PI = [lvlP(1); diff(lvlP)];");
idS   = contains(hytxt, "irfS = dg('AU_S_GAP');") && contains(hytxt, "irf.S  = runres(1).irfS;");
idGV  = contains(hytxt, 'oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:');
idLG  = contains(hytxt, '100*(log(gv(nm, oo1)) - log(gv(nm, oo0)))');
idDG  = contains(hytxt, 'gv(nm, oo1) - gv(nm, oo0)');
p1_id_ok = idC && idIB && idPI && idS && idGV && idLG && idDG;
frep('P1 OBJECT-IDENTITY DISCLOSURE (VERIFIED against hyb_monetary_irf.m''s own source text,\n');
frep('  never assumed) -- shared gv/lg/dg construction found : %s/%s/%s\n', string(idGV), string(idLG), string(idDG));
frep('  ln_C  (AU_HH_COR, 100*log-diff)              : source line found = %s -> OBJECT-IDENTICAL\n', string(idC));
frep('  ln_IB (AU_IB_M+AU_IB_NM, 100*log-diff of sum) : source lines found = %s -> OBJECT-IDENTICAL\n', string(idIB));
frep('  pi_au (AU_PQ, [level Q1; diff(log-diff) after])  : source lines found = %s -> OBJECT-IDENTICAL\n', string(idPI));
frep('  s_gap (AU_S_GAP, plain diff)                  : source lines found = %s -> OBJECT-IDENTICAL\n', string(idS));
frep('  i_10y EXCLUDED: hyb_monetary_irf.m''s ''term structure'' leg is 4*dg(''AU_I10Y_GAP'')\n');
frep('    (annualised, x4 bridge); this D-table''s i_10y is the bare dg(''AU_I10Y_GAP'') -- a\n');
frep('    DIFFERENT transform on the SAME variable, not comparable without re-deriving the bridge.\n');
frep('  yhat_au/GDP EXCLUDED: hyb_monetary_irf.m''s ''GDP'' leg is lg(''AU_YER'') (log-diff of the\n');
frep('    LEVEL); this D-table''s yhat_au is 100*dgap(''AU_Y_GAP'',...) (plain diff of the GAP) --\n');
frep('    a DIFFERENT VARIABLE and a DIFFERENT TRANSFORM.\n\n');
if ~p1_id_ok, allpass = false; end

% ---- the SHARED no-shock reference: arm-independent, via pf_solve_ramp -------------
opt = struct('tolmode', 'relative', 'auxinit', true);
a0 = pf_emref_attach(a0, T, opt);   % ROW EM (register §1.-1206): the integral's references from the HY EM-off no-shock path at this horizon (pf_emref_attach)
[oo0, d0] = pf_solve_ramp(T, a0, opt);
okBase = d0.ok && d0.relres < 1e-10;
frep('NO-SHOCK REFERENCE (shared across all %d arms, via pf_solve_ramp): converged %s,\n', nA, string(d0.ok));
frep('  relres %.3e (wall 1e-10) : %s\n\n', d0.relres, string(okBase));
if ~okBase, allpass = false; end
% clause 4 / P4: if the ramp itself never reached T, oo0 carries a SHORTER horizon's array
% (whichever rung it died at) -- indexing it at mlP+(1:T) below would be an out-of-bounds
% crash, not a measurement. STOP here rather than let that happen: nothing downstream (every
% arm differences against oo0) can be computed safely.
if isfield(d0, 'rampfail')
    frep('⛔ NO-SHOCK REFERENCE never reached T=%d (ramp died at rung T=%d, modes: %s).\n', ...
         T, d0.rampfail, strjoin(cellstr(d0.rungmodes), ' -> '));
    frep('   STOPPING -- no arm can be safely differenced against a wrong-horizon baseline.\n\n');
    fclose(fid);
    error('hyb_class_shocks_probe: no-shock reference ramp REFUSED at T=%d -- see report', d0.rampfail);
end

% ================================================================ THE TWELVE-ARM SWEEP
frep('--------------------------------------------------------------------------------\n');
frep('THE TWELVE-ARM SWEEP (peak over Q1-%d, and Q1 itself, D-table series --\n', T);
frep('pf_class_shocks_probe.m''s eleven-leg map+bridges, reused verbatim; solved via\n');
frep('pf_solve_ramp, hyb_monetary_irf.m:201-202''s own construction)\n');
frep('--------------------------------------------------------------------------------\n');

RES = struct('cert',{},'arm',{},'kind',{},'ok',{},'iter',{},'relres',{},'conv',{},'legs',{},'skip',{});
for k = 1:nA
    sh = ARMS(k);
    if SKIP(k)
        frep('\nARM %s%s (kind=%s, exo={%s}): SKIPPED -- structural-zero normalisation base\n', ...
             sh.cert, sh.arm, sh.kind, strjoin(sh.exo, ','));
        frep('  (equivalence_battery.m''s own class; see the ARM note above). No HY solve for this arm.\n');
        RES(k) = struct('cert', sh.cert, 'arm', sh.arm, 'kind', sh.kind, 'ok', NaN, 'iter', NaN, ...
                         'relres', NaN, 'conv', NaN, 'legs', struct(), 'skip', true);
        continue
    end
    a_arm = a0;
    a_arm.ishk  = find(ismember(xnames, sh.exo));
    assert(numel(a_arm.ishk) == numel(sh.exo), 'hyb_class_shocks_probe: %s exo not found among xnames', sh.cert);
    % clause 4: a silently-dropped exogenous would inject a ZERO shock and report a clean
    % solve on nothing -- caught here as a loud failure, never a quiet skip.
    assert(all(a0.x2p(a_arm.ishk) > 0), ...
           'hyb_class_shocks_probe: %s exogenous not mapped into the HY model (x2p=0)', sh.cert);
    a_arm.shock = IMP(k);
    % ROW 5.6c's a.shape, forwarded through pf_solve_ramp -> pf_solve_pereq -> pf_solve_auspac
    % UNCHANGED (P2's own claim, tested below via eps_ustar arm A vs B).
    switch sh.kind
      case 'res',   a_arm.shape = [1; zeros(T-1,1)];
      case 'level', a_arm.shape = ones(T,1);
      case 'decay', a_arm.shape = sh.decay .^ (0:T-1)';
      otherwise
        error('hyb_class_shocks_probe: unknown shock kind %s', sh.kind);
    end
    b1 = opt; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
    [oo1, d1] = pf_solve_ramp(T, a_arm, b1);
    conv = d1.ok && isfinite(d1.relres) && d1.relres < 1e-10;

    % clause 4 / P4: a ramp that dies before reaching T returns oo1 AT THE FAILED RUNG'S
    % SHORTER HORIZON, not at T -- indexing mlP+(1:T) against it is an out-of-bounds crash,
    % not a measurement (hit on the first run of this probe, arm eps_c). REFUSED is reported
    % as the finding; the D-table legs are simply NOT COMPUTABLE for this arm, never patched
    % by truncating the window or raising maxit.
    fbk = '';
    if isfield(d1, 'rampfail')
        frep('\nARM %s%s (kind=%s, exo={%s}, impulse=%.6g): RAMP REFUSED at rung T=%d\n', ...
             sh.cert, sh.arm, sh.kind, strjoin(sh.exo, ','), IMP(k), d1.rampfail);
        frep('  (rung modes: %s) -- oo1 is at the FAILED rung''s shorter horizon.\n', strjoin(cellstr(d1.rungmodes), ' -> '));
        % ⭐⭐⭐ LEDGER ROW 7.4 (2026-09-12, driver §4 Phase 7): THE FALLBACK ROUTE, AND IT IS
        % ROW 5.6i's OWN CELL R2, NOT A NEW IDEA AND NOT A CURE.
        %
        % 5.6i (§1.-3xx, research/model_build/dd_twin_port/lean/ROW_5.6i.md) crossed SEED x SOLVER on exactly this refusal
        % and MEASURED the branch: the operative factor is the SEED `pf_solve_ramp` builds for its
        % own rung 100 -- `pf_grow_continue`d from the rung-50 SHOCKED solve -- and `pf_solve_pereq`
        % is EXONERATED. Its cell R2 (the ramp's own solver, given a CONVERGED no-shock path as the
        % seed) converged at `relres 8.140e-16`, the same fixed point R4 reaches.
        % ⛔ THE RAMP DISCARDS `opt.guess` UNCONDITIONALLY (pf_solve_ramp.m:55), which is why the
        %    `b1.guess = oo0.endo_simul` set above never reached the solver on this path. The
        %    fallback calls `pf_solve_pereq` DIRECTLY so that seed is actually used.
        % ⚠ WHAT THIS IS NOT. It is NOT a tolerance change, a `maxit` raise or a window truncation
        %   -- clause 4 forbids all three and none is used here; `o.pereq = 0` is the ramp's own
        %   setting, copied, so the stopping rule is identical. It is NOT applied to any arm that
        %   converges: the branch is reached only after the ramp has already refused, so every
        %   other arm's numbers are byte-identical to HEAD's and that is assertable.
        % ⚠ AND THE CELL IS LABELLED. A number produced by a different route than its neighbours
        %   must SAY so, or the table quietly mixes two objects -- so every leg from this path is
        %   tagged FALLBACK-SEED in the report and in RES(k).route.
        frep('  ROW 7.4 FALLBACK (row 5.6i cell R2): retrying ONCE via pf_solve_pereq DIRECTLY at\n');
        frep('  T=%d with the CONVERGED no-shock path as the seed -- the ramp discards opt.guess\n', T);
        frep('  (pf_solve_ramp.m:55), which is why the seed set above never reached the solver.\n');
        frep('  No tolerance, maxit or window is changed; o.pereq = 0 is the ramp''s own setting.\n');
        if ~d0.ok
            frep('  ⛔ NOT ATTEMPTED: the no-shock reference did not converge, so there is no seed.\n');
            d1.fb = struct('tried', false);
        else
            b2 = opt; b2.shock = true; b2.pereq = 0; b2.guess = oo0.endo_simul;
            [oo1b, d1b] = pf_solve_pereq(T, a_arm, b2);
            okfb = any(strcmp(d1b.pereq_mode, {'CONVERGED', 'STALLED'}));
            frep('  FALLBACK: pereq_mode %s, iter %g, relres %.3e => %s\n', ...
                 d1b.pereq_mode, d1b.iter, d1b.relres, ifel(okfb, 'ACCEPTED', 'STILL REFUSED'));
            if okfb && isfinite(d1b.relres) && d1b.relres < 1e-10
                oo1 = oo1b; d1 = d1b; d1.ok = true; conv = true;
                fbk = 'FALLBACK-SEED';
                frep('  ⇒ the arm is SOLVED by the fallback route and every leg below is tagged\n');
                frep('    %s. It is a DIFFERENT ROUTE from the other arms'' and is not silently mixed.\n', fbk);
            end
        end
    end
    if isfield(d1, 'rampfail') && isempty(fbk)
        frep('  D-table legs (which need index mlP+(1:%d)) are NOT COMPUTABLE for this arm.\n', T);
        frep('  REFUSED, not cured (clause 4) -- no leg is fabricated from a wrong-horizon array.\n');
        RES(k) = struct('cert', sh.cert, 'arm', sh.arm, 'kind', sh.kind, 'ok', false, 'iter', NaN, ...
                         'relres', NaN, 'conv', false, 'legs', struct(), 'skip', false);
        continue
    end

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

    frep('\nARM %s%s (kind=%s, exo={%s}, impulse=%.6g): converged %s, iter %g, relres %.3e : %s%s\n', ...
         sh.cert, sh.arm, sh.kind, strjoin(sh.exo, ','), IMP(k), string(d1.ok), d1.iter, d1.relres, string(conv), ...
         ifel(isempty(fbk), '', ['   [ROUTE: ' fbk ']']));
    if isfield(d1, 'rampfail') && isempty(fbk)
        frep('  ⚠ RAMP FAILED at rung T=%d (rungmodes: %s) -- REFUSAL, not raised, clause 4\n', ...
             d1.rampfail, strjoin(cellstr(d1.rungmodes), ' -> '));
    elseif isfield(d1, 'rungmodes')
        frep('  rung modes: %s\n', strjoin(cellstr(d1.rungmodes), ' -> '));
    end
    % TRAP 4 (copied verbatim from pf_class_shocks_probe.m): a "peak" landing on the LAST
    % quarter is the window edge, not a turning point.
    nb = 0;
    for L = 1:numel(LN)
        v = LEGS.(LN{L}); [~, qq] = max(abs(v));
        if qq == numel(v), nb = nb + 1; end
    end
    if nb > 0
        frep('  ⚠ %d of %d legs peak AT Q%d, the LAST quarter: that is the WINDOW BOUNDARY, not a\n', nb, numel(LN), numel(LEGS.(LN{1})));
        frep('  turning point -- the response has not turned by the horizon. NOT quotable as a peak\n');
        frep('  in a D-table (trap 4). Expected on permanent arms; reported, not cured.\n');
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

% ============================================================= P1: eps_i vs hyb_monetary_irf
hy_report_txt = fileread(fullfile(root, 'parity', 'hyb_monetary_irf_report.txt'));
CMP = {'consumption', 'ln_C'; 'business inv', 'ln_IB'; 'prices (pi)', 'pi_au'; 'exchange rate', 's_gap'};
p1_pass = true; p1_worst = 0;
frep('P1 ⭐ CONTROL -- eps_i''s D-table legs vs hyb_monetary_irf_report.txt''s own numbers,\n');
frep('  the FOUR object-identical legs verified above (same variable, same transform):\n');
i_ei = find(strcmp({RES.cert}, 'eps_i'), 1);
if isempty(i_ei) || RES(i_ei).skip || isempty(fieldnames(RES(i_ei).legs))
    p1_pass = false;
    frep('  NOT EVALUABLE -- eps_i arm absent, skipped, or REFUSED (no legs computed)\n\n');
else
    for r = 1:size(CMP, 1)
        [pk_hy, q_hy] = parse_hybmon_leg(hy_report_txt, CMP{r,1});
        v = RES(i_ei).legs.(CMP{r,2});
        [~, q_me] = max(abs(v)); pk_me = v(q_me);
        dabs = abs(pk_me - pk_hy);
        ok = dabs < 1e-4;
        if dabs > p1_worst, p1_worst = dabs; end
        frep('    %-14s hyb_monetary_irf %+9.4f @Q%-3d | this probe %+9.6f @Q%-3d | |diff| %.3e : %s\n', ...
             CMP{r,2}, pk_hy, q_hy, pk_me, q_me, dabs, pf(ok));
        if ~ok, p1_pass = false; end
    end
    frep('P1 %s -- worst |diff| = %.3e (wall 1e-4). A miss here means different physics on the\n', pf(p1_pass), p1_worst);
    frep('  one shock that already has a walled HY exhibit -- the generalisation would be WRONG,\n');
    frep('  reported loudly, never tuned toward.\n\n');
end
if ~p1_pass, allpass = false; end

% ================================================= P2: eps_ustar arm A vs arm B DIFFER
iA = find(strcmp({RES.cert},'eps_ustar') & strcmp({RES.arm},'A'), 1);
iB = find(strcmp({RES.cert},'eps_ustar') & strcmp({RES.arm},'B'), 1);
frep('P2 ⭐ -- the 5.6c shape reaches the HY solver THROUGH pf_solve_ramp: eps_ustar arm A\n');
frep('  (level, all %d quarters) against arm B (decay at rho=0.97) must DIFFER:\n', T);
if isempty(iA) || isempty(iB) || RES(iA).skip || RES(iB).skip || ...
   isempty(fieldnames(RES(iA).legs)) || isempty(fieldnames(RES(iB).legs))
    p2_pass = false;
    frep('  NOT EVALUABLE (an arm is absent, skipped, or REFUSED -- no legs computed)\n\n');
else
    fn = fieldnames(RES(iA).legs); dmax = 0;
    for r = 1:numel(fn)
        av = RES(iA).legs.(fn{r}); bv = RES(iB).legs.(fn{r});
        dmax = max(dmax, max(abs(av(:) - bv(:))));
    end
    p2_pass = dmax > 0;
    frep('  max |ARM A path - ARM B path| over all %d D-table legs = %.6e\n', numel(fn), dmax);
    if p2_pass
        frep('  P2 PASS -- the shapes are carried through pf_solve_ramp; the collapse pf_class_\n');
        frep('  shocks_probe.m found under L44P (before 5.6c) is NOT reproduced on the HY path.\n\n');
    else
        frep('  ⛔ P2 FAIL -- the two arms are BYTE-IDENTICAL on the HY path: pf_solve_ramp is\n');
        frep('  dropping a.shape somewhere between here and pf_solve_auspac. MEASURED, not cured.\n\n');
    end
end
if ~p2_pass, allpass = false; end

% ==================================================================== P3: NO NEW SURFACE
[~, pinbefore] = system(sprintf('cd %s && git --no-pager status --porcelain -- auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt', repo));
p3_pass = isempty(strtrim(pinbefore));
frep('P3 ⛔ %s -- fx_phase_pin.txt / fx_q1_pos_pin.txt byte-identical (git status clean),\n', pf(p3_pass));
frep('  NEITHER is opened for writing anywhere in this file (grep-verifiable: no fopen call\n');
frep('  on either path in hyb_class_shocks_probe.m) : %d\n\n', p3_pass);
if ~p3_pass, allpass = false; end

% =================================================== P4 (⚠ MEASURED, not predicted): per-arm
frep('P4 (⚠ MEASURED, not predicted -- a refusal here is the FINDING, never cured, clause 4):\n');
for k = 1:nA
    if RES(k).skip
        frep('    %-14s%-3s kind=%-6s SKIPPED (structural-zero normalisation base, no HY run)\n', ...
             RES(k).cert, RES(k).arm, RES(k).kind);
    else
        frep('    %-14s%-3s kind=%-6s %s (relres %.3e)\n', RES(k).cert, RES(k).arm, RES(k).kind, ...
             ifel(RES(k).conv, 'CONVERGED', 'REFUSED'), RES(k).relres);
    end
end
frep('  (no pass/fail wall on this line -- P4 is a disclosure, not a control)\n\n');

% ============================================================= P5: mod hashes + archive/ + legs
[~, shaHybRawX] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint_hyb.mod', repo));
shaHybExit = strtrim(shaHybRawX);
[~, sha1rawX] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaExit = strtrim(sha1rawX);
[~, dynstat] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
[~, legdiff] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));
p5_hyb_ok = strcmp(shaHybEntry, shaHybExit);
p5_auspac_ok = strcmp(shaEntry, shaExit) && startsWith(shaExit, '737d70bf9331');
p5_pass = p5_hyb_ok && p5_auspac_ok && isempty(strtrim(dynstat)) && isempty(strtrim(legdiff));
frep('P5 %s -- consumption_joint_hyb.mod hash entry=%s exit=%s (byte-identical, NEVER\n', pf(p5_pass), shaHybEntry(1:12), shaHybExit(1:12));
frep('  regenerated) : %d ; consumption_joint.mod (the standing mod_sha1) entry=%s exit=%s\n', ...
     p5_hyb_ok, shaEntry(1:12), shaExit(1:12));
frep('  (expect 737d70bf9331...) : %d ; archive/ clean : %d ; equivalence_legs.csv/\n', ...
     p5_auspac_ok, isempty(strtrim(dynstat)));
frep('  biphasic_legs.csv untouched (0 of 145 legs move) : %d\n\n', isempty(strtrim(legdiff)));
if ~p5_pass, allpass = false; end

frep('================================================================================\n');
frep(['HY CLASS SHOCKS PROBE (ROW 5.6b, L46P): %s -- P1=%s P2=%s P3=%s P5=%s ' ...
      '(P4 disclosure above)\n'], pf(allpass), pf(p1_pass), pf(p2_pass), pf(p3_pass), pf(p5_pass));
fclose(fid);

if ~allpass
    error('hyb_class_shocks_probe: one or more controls FAILED -- see auspac/probes/hyb_class_shocks_report.txt');
end

% ======================================================================== LOCAL FNS
function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end

function s = ifel(b, a, c)
if b, s = a; else, s = c; end
end

function [pk, pq] = parse_hybmon_leg(txt, name)
% parse_hybmon_leg -- scrapes hyb_monetary_irf.m's OWN print line
%   "  <name>       <peak> <unit>    @Q<q>       <cert> ..."
% (hyb_monetary_irf.m's frep format string at :410, restated as a regex since that file
% is a SCRIPT and its formatting cannot be called cross-file).
pat = ['\n\s*' regexptranslate('escape', name) '\s+([-+][0-9.]+)\s+\S+\s+@Q(\d+)'];
tok = regexp(txt, pat, 'tokens', 'once');
assert(~isempty(tok), sprintf('parse_hybmon_leg: could not parse leg %s from hyb_monetary_irf_report.txt', name));
pk = str2double(tok{1}); pq = str2double(tok{2});
end
