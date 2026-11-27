function S = pf_exhibit_setup(T, bwfn, shk)
% pf_exhibit_setup — the common setup every §6.2/§6.3/§6.5 PF exhibit needs, factored
% once so the three exhibit scripts cannot drift apart on it. Register §1.-86 (stage 1
% of the roadmap; the §1.-85 configuration reproduced verbatim from pf_phase2_probe).
%
% ⚠ OPTIONAL 3RD ARG `shk` (ROW 5.6, L44P — research/model_build/dd_twin_port/lean/ROW_5.6.md): a struct with
% fields `.name` (an exogenous name, or a cellstr of several — pf_solve_auspac's own
% scalar-broadcast over `a.x2p(a.ishk)` already applies one shock SIZE to every listed
% column, exactly `shock_run_arm`'s multi-exogenous loop) and `.size` (the impulse).
% When `shk` is omitted or empty this whole block is BYTE-IDENTICAL to HEAD: P1 (the
% hard constraint) is that every one of the TEN existing callers, which pass 1 or 2
% args, see EXACTLY today's `S.ishk` (res_AU_I_GAP) and `S.shock` (the pin-read 100bp
% size) — the `isempty(shk)` branch below is that exact code, moved, not rewritten.
% shk generalises ONLY the WHICH/HOW-MUCH of the injection; the WHERE/WHEN is still
% pf_solve_auspac's own Q1-only mechanism (unedited — out of this row's file list), so a
% `level`/`decay`-kind arm run through it is injected as a Q1 impulse of the
% kind-correct normalised size, never as a permanent or decaying path — a shape this
% exhibit does not support without touching pf_solve_auspac.m. That mismatch, and
% whether the shared PESTAR (derived below on the plain no-shock path, ALWAYS —
% shk changes no PESTAR input) still holds under it, is exactly ROW 5.6's open
% question, measured by `pf_class_shocks_probe.m`, never assumed here.
%
% ⚠ THE ORDERING IS LOAD-BEARING: backward simulations must run while the BACKWARD
% model is current in the globals — `simul_backward_model` reads global M_, and after
% the MCE compile M_ has maximum_lead = 1 and is a different model. So an exhibit's
% backward work is passed in as `bwfn`, a function handle called with the partial S
% (init/innov0/exon/last/ishk/shock/T) at exactly the point in the sequence where the
% backward model is compiled and current; its result is returned as S.bw.
%
% WHAT IT DOES, in the phase-2 probe's own order:
%   1. build_joint_mce()               — the MCE variant, GENERATED from the compiled
%                                        backward model (never hand-written)
%   2. compile the backward joint      — AUSPAC's R0, for reference sims
%   3. auspac_baseline(2*T)              — the shared inversion-then-forward baseline, at
%                                        WHATEVER auspac_baseline's defaults now are. The
%                                        resolved options come back as S.bdesc so an exhibit
%                                        REPORTS the baseline it ran instead of typing one.
%                                        [superseded] this line read "opts.trend DEFAULT
%                                        FALSE — the flip is a stacked principal decision,
%                                        NOT taken here"; the flip was ruled at §1.-87 and
%                                        executed at §1.-88, and the line stood five sessions
%                                        past it until §1.-119.
%   4. compile the MCE variant, map it — pf_map_auspac (the §1.-81 both-directions map)
%   5. derive PESTAR ONCE at 2T        — §1.-85's doctrine: the terminal condition is a
%                                        property of the MODEL, derived at the longest
%                                        reachable horizon and HELD FIXED at every
%                                        horizon and in shocked + unshocked runs.
%                                        Deriving it per run measured 10x the wrong way.
%
% Returned struct S:
%   bdesc                       — auspac_baseline's RESOLVED options for this run (res_carry,
%                                 res_window, res_decay, trend, eff_regime, rest_g)
%   binfo, a, PESTAR, fpPS      — transform info, solve map, terminal condition + trace
%   fullb                       — the §1.-85 solve options (derived wall, auxinit,
%                                 termPE = PESTAR); copy and add .shock/.guess per solve
%   init, innov0, exon, last    — the baseline objects (dseries), for backward sims
%   enames, xnames, ishk, shock — backward names, the eps_i analogue column + size
%   ooT0, dT0                   — a converged T-horizon no-shock MCE solve (warm seed)
%   oo2T0, d2T0                 — the 2T no-shock solve AT the fixed point
%   T, mlP
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME. MATLAB segfaults at teardown
% after PF runs (§1.-66) — callers judge by their report token, never the exit code.

% ⚠ EVERY SOLVE HERE RUNS ON tolmode 'relative' SINCE §1.-95 (rule
% research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE_RS2.md). `dynatol.f` is the
% STOPPING rule in the model's own units; the CORRECTNESS test is `d.relres`, which each
% exhibit reports and gates on. The 'derived' mode is kept for pf_phase2_probe's PINNED
% staged-attribution record only — see the long note there.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_exhibit_setup: CWD must be auspac/model');
global M_

S = struct();
S.T = T;

% ---- 1. the transform (generated, never hand-written) ---------------------------
S.binfo = build_joint_mce();

% ---- 2./3. the backward side and the shared baseline ----------------------------
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
% ROW N1.6h (register §1.-501): THIS setup serves the MCE variant, whose employment target is REFERENCED -- its no-shock path is the legs-OFF
% model, so it takes the legs-OFF calibration pair. ⚠ S.bw (an exhibit's backward work) therefore runs on that pair too; every exhibit
% DIFFERENCES a shocked run against its own baseline, so a constant add-factor cancels. HY maps from its OWN auspac_baseline call (default pair).
rbset0 = getenv('AUSPAC_REBASE_SET'); setenv('AUSPAC_REBASE_SET', 'ref'); rbsetC = onCleanup(@() setenv('AUSPAC_REBASE_SET', rbset0));
[S.init, S.innov0, S.exon, S.last, S.bdesc] = auspac_baseline(2*T);
clear rbsetC
S.enames = M_.endo_names; S.xnames = M_.exo_names;

% ---- the exogenous shock: DEFAULT (nargin<3 or shk empty) is BYTE-IDENTICAL TO HEAD ---
% (P1, ROW 5.6): the pin file's own shock convention, READ never typed (100bp eps_i =
% 0.25 %/q), baked into res_AU_I_GAP. `shk` (optional) OVERRIDES name+size only.
if nargin < 3, shk = []; end
if isempty(shk)
    root   = fileparts(pwd);
    pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
    tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
    assert(~isempty(tk), 'pf_exhibit_setup: shock convention not found in the pin file');
    S.shock = str2double(tk{1});
    S.ishk  = find(strcmp(S.xnames, 'res_AU_I_GAP'));
    assert(~isempty(S.ishk), 'pf_exhibit_setup: res_AU_I_GAP not an exogenous of the joint model');
    % ROW B1b: the belief partner of the IMPULSE (production's shared eps_i). S.ishk stays the LIVE column alone
    % because pf_e2_e3's TR/E2 anchor-path residuals ride on it, and production's eps_ibar path does not enter
    % the belief VAR; every IMPULSE site fires [S.ishk(:); S.ibs(:)]'.
    S.ibs = find(ismember(S.xnames, belief_partner('res_AU_I_GAP')));
    assert(numel(S.ibs) == 1, 'pf_exhibit_setup ROW B1b: res_bs_i_gap not an exogenous of the joint model');
else
    assert(isstruct(shk) && isfield(shk, 'name') && isfield(shk, 'size'), ...
           'pf_exhibit_setup: shk must be a struct with fields .name and .size');
    nm     = cellstr(shk.name);
    S.ishk = find(ismember(S.xnames, nm));
    assert(numel(S.ishk) == numel(nm), ...
           'pf_exhibit_setup: shk.name not fully found among the joint model''s exogenous');
    S.shock = shk.size;
    S.ibs = setdiff(find(ismember(S.xnames, belief_partner(nm))), S.ishk);   % ROW B1b: partners not already named
end

% ---- the exhibit's backward work, run while the backward model is current -------
S.bw = [];
if nargin >= 2 && ~isempty(bwfn)
    S.bw = bwfn(S);
end

mlB   = M_.maximum_lag;
Binit = zeros(numel(S.enames), mlB);
for i = 1:numel(S.enames), Binit(i,:) = S.init{S.enames{i}}(S.last-mlB+1:S.last).data; end
Xall  = zeros(2*T, numel(S.xnames));
for j = 1:numel(S.xnames), Xall(:,j) = S.innov0{S.xnames{j}}.data; end

% ---- 4. the MCE variant, compiled and mapped ------------------------------------
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 1, 'pf_exhibit_setup: the MCE variant did not compile with leads');
assert(M_.maximum_lag == mlB, 'pf_exhibit_setup: maximum_lag moved between the two models');
S.a   = pf_map_auspac(S.enames, S.xnames, S.init, S.last, Binit, Xall, [S.ishk(:); S.ibs(:)], S.shock);   % ROW B1b
% ⚠ a COLUMN, deliberately (verifier read, ROW B1b): pf_class_shocks_probe.m's CONTROL C0 compares a fresh
% pf_exhibit_setup(T,[],shk) map with a clone whose ishk is find(ismember(S0.xnames, exo)) -- a column -- by
% isequaln, so a row here would fail that control on shape alone. pf_solve_auspac only INDEXES with a.ishk.
S.mlP = S.a.mlP;

% ---- 5. PESTAR, derived once at 2T and held fixed everywhere --------------------
% ⚠ RAMPED since §1.-88: under the trend-ON default a cold flat guess at T = 200
% DIVERGES (measured — see pf_solve_ramp); the ramp reaches the same solution at
% floor residuals.
% ⚡ FAST BATTERY (2026-09-17; memory project_fast_battery_design_2026_09_17): an EXACT disk cache of step 5's three solves,
% active only under PF_SETUP_CACHE=1. The key hashes every numeric input those solves consume -- M_.fname, M_.params, the map's
% Binit / Xall / Xbase / x2p / e2p / ipe, T, and the bytes of consumption_joint.mod + consumption_joint_mce.mod -- so ANY model,
% parameter, baseline or horizon change is a MISS. A HIT prints its key. Solves are deterministic, so a hit returns the bytes a
% recompute would (the fast-battery equality control measures that against a full battery). Unset => byte-identical to before.
% ROW EM (programme SW, register §1.-1206): the exchange-rate integral's references must be the MCE path's own (pf_emref_attach). Step 5
% is solved with the two EM gates OFF; its 2T fixed-point path then fills X_AU_SPREF / X_AU_NFREF, and is an exact no-shock solution of
% the EM-ON model under the same PESTAR. The wage-slack reference is fixed first (pf_uref_auspac keys on a.Xbase, which the attach changes).
emOn = all(ismember({'X_AU_SPREF', 'X_AU_NFREF'}, M_.exo_names));
if emOn && any(strcmp(M_.exo_names, 'X_AU_UREF')) && (~isfield(S.a, 'uref') || isempty(S.a.uref)), S.a.uref = pf_uref_auspac(S.a); end
cacheOn = strcmp(getenv('PF_SETUP_CACHE'), '1');
if cacheOn
    md = java.security.MessageDigest.getInstance('SHA-1');
    md.update(uint8(M_.fname)); md.update(typecast(double(M_.params(:)), 'uint8'));
    % ROW RV1.5 (2026-10-27): + auxIdx/auxVal (lag-2 auxiliaries read history the 1-column Binit does not carry) and the env settings that
    % change the solves the cache stands for. More key = more misses, never a false hit.
    for fld = {'Binit','Xall','Xbase','x2p','e2p','ipe','auxIdx','auxVal'}
        if isfield(S.a, fld{1}), md.update(typecast(double(S.a.(fld{1})(:)), 'uint8')); end
    end
    md.update(typecast(double(T), 'uint8'));
    for ev = {'AUSPAC_UREF_MULT', 'PF_SEED_ACCEPT_RELRES', 'PF_R1_LAST'}, md.update(uint8(['|' ev{1} '=' getenv(ev{1})])); end   % ROW RV1.5
    for fn = {'consumption_joint.mod', 'consumption_joint_mce.mod'}
        fidc = fopen(fn{1}, 'r'); bytes = fread(fidc, Inf, '*uint8'); fclose(fidc); md.update(bytes);
    end
    % ROW CO-W1 (programme CO, register 1.-1174, 2026-11-13): + the SOLVER's own bytes. The key hashed every numeric input and no code, so a
    % changed terminal treatment in pf_solve_auspac (this row) would have been a false HIT on solves made under the old one.
    for fn = {'pf_solve_auspac', 'pf_solve_ramp', 'pf_solve_pereq', 'pf_grow_continue', 'pf_termpe'}
        wfn = which(fn{1}); if isempty(wfn), continue; end
        fidc = fopen(wfn, 'r'); bytes = fread(fidc, Inf, '*uint8'); fclose(fidc); md.update(bytes);
    end
    ckey = sprintf('%02x', typecast(md.digest(), 'uint8'));
    cdir = fullfile(pwd, 'pf_setup_cache'); if ~isfolder(cdir), mkdir(cdir); end
    cfile = fullfile(cdir, ['setup_' ckey(1:16) '.mat']);
    if isfile(cfile)
        C = load(cfile);
        S.ooT0 = C.ooT0; S.dT0 = C.dT0; S.oo2T0 = C.oo2T0; S.d2T0 = C.d2T0; S.fpPS = C.fpPS;
        S.PESTAR = S.d2T0.termPE;
        S.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR,'accept_relres',1e-10);   % fullb accept_relres (register 1.-652)
        fprintf('pf_exhibit_setup: CACHE HIT %s (T=%d) -- step 5 solves loaded, not recomputed\n', ckey(1:16), T);
        if emOn, S.a = pf_emref_attach(S.a, 2*T, [], S.oo2T0.endo_simul); end   % ROW EM: the cached step 5 is the EM-off path
        return
    end
    fprintf('pf_exhibit_setup: CACHE MISS %s (T=%d) -- computing step 5\n', ckey(1:16), T);
end
if emOn   % ROW EM: step 5 with the EM gates OFF, restored on every exit path
    iem = find(ismember(M_.param_names, {'au_em_on', 'au_nfw_on', 'au_ru_on', 'au_frs_on'})); em0 = M_.params(iem); M_.params(iem) = 0;
    emC = onCleanup(@() pes_em_restore(iem, em0));
    fprintf('pf_exhibit_setup ROW EM: step 5 solved with au_em_on = au_nfw_on = 0 (the forward reference path)\n');
end
% ⭐ ROW N1.6c (2026-09-20, register §1.-490): PF_SEED_ACCEPT_RELRES -- OPT-IN, the seed ramps judge a rung on the CORRECTNESS wall, exactly as
% ROW N1.2b (§1.-458) already does for pf_uref_auspac's reference ramp. UNSET => this call is byte-identical to before. MEASURED NEED: under
% auspac_baseline's 'rebase' mode with the demand-gap accumulator centred, the seed "did not converge" with its last rungs at residuals of
% ~1e-10..1e-11 -- N1.2b's pathology (pf_solve_pereq's stall rule labelling a CORRECT rung non-converged), not a wrong solution.
% ⛔ NOTHING IS WIDENED: the value is the SAME 1e-10 wall every exhibit gates d.relres on; maxit and dynatol are untouched.
seedopt = struct('tolmode','relative','auxinit',true,'accept_relres',1e-10);   % ROW N1.6d: DEFAULT ON, as N1.2b made it for pf_uref_auspac's ramp
if ~isempty(getenv('PF_SEED_ACCEPT_RELRES')), seedopt.accept_relres = str2double(getenv('PF_SEED_ACCEPT_RELRES')); end
if strcmp(getenv('PF_SEED_ACCEPT_RELRES'), 'off'), seedopt = rmfield(seedopt, 'accept_relres'); end   % the pre-N1.6d behaviour, for a control
[S.ooT0, S.dT0] = pf_solve_ramp(T, S.a, seedopt);
fprintf('pf_exhibit_setup: T seed ok=%d relres=%.3e%s\n', S.dT0.ok, S.dT0.relres, ternary_pes(isfield(S.dT0,'rampfail'), ' RAMPFAIL', ''));
assert(S.dT0.ok, 'pf_exhibit_setup: the seed solve for the terminal condition did not converge');
% ⚠ the fp's 2T seed must itself be RAMPED: a single 200-quarter grow-continuation
% (T -> 2T) is too far under trend-ON (measured — the fp's first solve failed on it;
% the same path chained in <=100-quarter steps solves in 8 iterations per rung).
[oo2Tseed, d2Tseed] = pf_solve_ramp(2*T, S.a, seedopt);
fprintf('pf_exhibit_setup: 2T seed ok=%d relres=%.3e\n', d2Tseed.ok, d2Tseed.relres);
assert(d2Tseed.ok, 'pf_exhibit_setup: the 2T ramp seed did not converge');
pstarOpt = struct('tolmode','relative','auxinit',true, 'guess', oo2Tseed.endo_simul);
[S.oo2T0, S.d2T0, S.fpPS] = pf_solve_fp(2*T, S.a, pstarOpt, S.binfo, 1e-4, 40);
assert(S.d2T0.ok, 'pf_exhibit_setup: the terminal-condition fixed point did not converge');
S.PESTAR = S.d2T0.termPE;
S.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR,'accept_relres',1e-10);   % fullb accept_relres (register 1.-652): as seedopt (N1.6d)
if cacheOn
    ooT0 = S.ooT0; dT0 = S.dT0; oo2T0 = S.oo2T0; d2T0 = S.d2T0; fpPS = S.fpPS; %#ok<NASGU>
    save(cfile, 'ooT0', 'dT0', 'oo2T0', 'd2T0', 'fpPS', '-v7.3');
    fprintf('pf_exhibit_setup: CACHE STORED %s\n', ckey(1:16));
end
if emOn   % ROW EM: gates back on, references from the EM-off 2T path
    clear emC
    S.a = pf_emref_attach(S.a, 2*T, [], S.oo2T0.endo_simul);
end
end

function pes_em_restore(iem, em0)
global M_
M_.params(iem) = em0;
end

function s = ternary_pes(c, a, b)
if c, s = a; else, s = b; end
end
