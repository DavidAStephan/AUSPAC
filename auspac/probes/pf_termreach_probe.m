% pf_termreach_probe -- LADDER ROW 5.6g (research/model_build/dd_twin_port/lean/ROW_5.6g.md), tag L53P, PROBE-ONLY:
% no `.mod` edit, no battery owed, NO WALL/PIN/RATCHET added.
%
% THE QUESTION (CLOSE_THE_AUDIT §3 Tier B, filed at §1.-354): HOW FAR INSIDE THE WINDOW is a
% terminal PE error of §1.-81's SIZE actually visible, under the RE-PINNED ec speeds?
% ⛔ `pf_termpe.m` answers only for the recursion's OWN eigenvalue (1-ec)*beta -- derived band
% [0.871, 5.722] q, Check MF S5. **A PE error also reaches the window through the LEVEL
% equations the host feeds, and no half-life arithmetic can see that route.** This probe
% measures BOTH, on the same paths.
%
% METHOD. ONE `pf_exhibit_setup(T)` per horizon derives PESTAR at 2T and holds it fixed
% (§1.-85's doctrine). Two NO-SHOCK solves at that horizon, identical but for the terminal:
%     ARM A  termPE = PESTAR      -- the correct condition (pf_termpe.m, row 4b-M5's 'own')
%     ARM B  termPE = 0           -- §1.-80's condition, i.e. §1.-81's ERROR, injected on purpose
% B - A is then the propagated terminal error, and it is read on the PE states (the recursion
% route) AND on the level/observable legs (the route the arithmetic cannot see).
%
% ⭐⭐ REPORTED OVER A WINDOW AND TESTED FOR INVARIANCE, NEVER AT ONE QUARTER (trap §6.1, the
% lesson §1.-358 paid twice). "Reach" is reported as D = T+1-q, the number of quarters BACK FROM
% THE BOUNDARY at which the error first exceeds a tolerance, at FOUR tolerances so no single
% typed constant carries the verdict -- and the whole grid is recomputed at a SECOND horizon.
% If D is not invariant across horizons, the depth is a property of the run and not quotable.
%
% ⭐ THE SIZE IS MEASURED, NOT ASSERTED. §1.-81 measured |PE_T - PE*|/|PE*| in [0.89, 1.18] over
% ten hosts. Arm B's realised ratio is computed per host and printed; if it falls outside that
% band the injected error is NOT §1.-81's size and the row says so rather than quoting a depth.
%
% ⛔ ONE HORIZON PER PROCESS (trap §6.6). `pf_exhibit_setup` compiles TWICE per call (backward,
% then MCE), so calling it for two horizons in one session would be four compiles in one MATLAB
% -- the shape that contaminated M_ at §1.-358. The horizon is read from AUSPAC_TERMREACH_T and
% each run writes a stamped, gitignored .mat; `pf_termreach_join.m` then does the invariance
% comparison in a THIRD process. M4's own shape, not a new one.
%
% USAGE:
%   AUSPAC_TERMREACH_T=200 matlab -sd auspac/model -batch "run('../probes/pf_termreach_probe.m')"
%   AUSPAC_TERMREACH_T=300 matlab -sd auspac/model -batch "run('../probes/pf_termreach_probe.m')"
%   matlab -sd auspac/model -batch "run('../probes/pf_termreach_join.m')"
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME. MATLAB segfaults at teardown after PF runs
% (§1.-66) -- judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_termreach_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));   % run_pf_battery.m:8's own line
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
report = fullfile(root, 'probes', 'pf_termreach_report.txt');

p2tok = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2tok, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_termreach_probe: PF PHASE-2 PROBE is not at PASS -- regression, stop the session');

Tenv = getenv('AUSPAC_TERMREACH_T');
assert(~isempty(Tenv), 'pf_termreach_probe: set AUSPAC_TERMREACH_T (one horizon per process)');
Tthis = str2double(Tenv);
report = fullfile(root, 'probes', sprintf('pf_termreach_report_T%d.txt', Tthis));
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF TERMINAL REACH -- ROW 5.6g, tag L53P, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.6g.md. No .mod edit, no battery, no pin/wall/ratchet write.\n');
frep('QUESTION: how far inside the window is a terminal PE error of §1.-81''s SIZE visible under\n');
frep('the re-pinned speeds -- through the LEVEL equations, not only through (1-ec)*beta?\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

[~, shaRaw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaEntry = strtrim(shaRaw);

TOLS  = [1e-8 1e-6 1e-4 1e-2];
% ⭐⭐⭐ A SECOND, SCALE-FREE GRID. The PE states peak at ~1e-3 and AU_YER at ~1e+1, so a reach
% comparison at a FIXED ABSOLUTE tolerance across them is a magnitude comparison wearing a reach
% test's clothes. RTOLS asks the same question of each object AGAINST ITS OWN PEAK -- "when does
% the error exceed x % of what it ever reaches for this object" -- which no scale difference can
% manufacture. Both grids are reported; the ORDERING claim is made on the relative one.
RTOLS = [1e-4 1e-3 1e-2 1e-1];
HORIZ = Tthis;
% ⭐ THE LEG NAMES ARE shock_legs.m's OWN (parity/shock_legs.m:71-86), not invented here -- an
% invented name silently 'skips' and would shrink the measurement without saying so.
% ⚠ AU_U and AU_U_GAP ARE ONE DATUM, NOT TWO: consumption_joint.mod:2684 has
% AU_U = AU_UBAR_EFF + AU_U_GAP, and the trend is unshocked here, so B-A is identical on both.
% Kept because they are shock_legs.m's own legs, but they must never be counted as two.
LEGS  = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_IH','AU_X','AU_M','AU_U','AU_U_GAP', ...
         'AU_I_GAP','AU_S_GAP','AU_PQ'};
G = [];

for hh = 1:numel(HORIZ)
    T = HORIZ(hh);
    S = pf_exhibit_setup(T);
    mlP = S.mlP;
    gv  = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
    frep('%s\n', repmat('=', 1, 94));
    frep('HORIZON T = %d  (pf_exhibit_setup: %d PAC hosts, beta = %.4f, PESTAR derived once at 2T)\n', ...
         T, S.binfo.n_hosts, S.binfo.beta);
    frep('%s\n', repmat('=', 1, 94));

    bA = S.fullb;                 bA.guess = S.ooT0.endo_simul;
    [ooA, dA] = pf_solve_auspac(T, S.a, bA);
    bB = S.fullb; bB.termPE = zeros(numel(S.PESTAR), 1); bB.guess = S.ooT0.endo_simul;
    [ooB, dB] = pf_solve_auspac(T, S.a, bB);
    frep('ARM A (termPE = PESTAR)   converged %d, relres %.3e\n', dA.ok, dA.relres);
    frep('ARM B (termPE = 0, §1.-80) converged %d, relres %.3e\n', dB.ok, dB.relres);
    assert(dA.ok && dB.ok, 'pf_termreach_probe: an arm did not converge at T = %d -- refuse, do not report', T);

    % ---- C1 THE NULL ARM: the SAME terminal in both must give a diff at the solver floor ----
    bC = S.fullb; bC.termPE = S.PESTAR(:); bC.guess = S.ooT0.endo_simul;
    [ooC, dC] = pf_solve_auspac(T, S.a, bC);
    ctrl = max(max(abs(ooC.endo_simul - ooA.endo_simul)));
    frep('C1 NULL ARM (termPE = PESTAR again): max|C-A| over the whole array = %.3e\n', ctrl);

    % ---- the SIZE of the injected error, per host, against §1.-81's [0.89, 1.18] --------
    pes = S.PESTAR(:);
    % ⛔ §1.-81's OBJECT IS THE LAST *SOLVED* QUARTER, NOT THE IMPOSED TERMINAL COLUMN. Its own
    % words (pf_termpe.m:60-64): "every one of the ten PE states is DRAGGED essentially to zero by
    % its own terminal quarter". `oo.endo_simul(:,end)` is ASSIGNED by pf_solve_auspac:173-177 --
    % reading it back would make the ratio |0-PE*|/|PE*| = 1 identically, arithmetic wearing a
    % measurement's clothes. The last solved quarter is mlP+T, and it is free to be anything.
    % Caught at the verifier read; the first version of this block read `end`.
    peLast_B = ooB.endo_simul(S.a.ipe, mlP+T);
    peLast_A = ooA.endo_simul(S.a.ipe, mlP+T);
    ratio  = abs(peLast_B - pes) ./ max(abs(pes), realmin);
    ratioA = abs(peLast_A - pes) ./ max(abs(pes), realmin);
    frep('\nINJECTED ERROR SIZE at the LAST SOLVED QUARTER (mlP+T), §1.-81''s own object:\n');
    frep('  |PE_T - PE*| / |PE*|   (§1.-81 measured [0.89, 1.18] on TEN hosts at the OLD speeds)\n');
    for h = 1:numel(pes)
        frep('    %-16s PE* = %+.6e   arm B ratio = %.4f   arm A ratio = %.4f\n', ...
             S.binfo.hosts{h}, pes(h), ratio(h), ratioA(h));
    end
    frep('    arm B band over hosts = [%.4f, %.4f]  <- the measurement\n', min(ratio), max(ratio));
    frep('    arm A band over hosts = [%.4f, %.4f]  <- the CORRECT terminal, for contrast\n\n', ...
         min(ratioA), max(ratioA));
    % C1b: the terminal really is applied where this probe thinks it is. CAN FAIL.
    c1b = max(abs(ooB.endo_simul(S.a.ipe, end))) + max(abs(ooA.endo_simul(S.a.ipe, end) - pes));
    frep('  C1b TERMINAL PLACEMENT (can fail): |PE_{end}(B)| + |PE_{end}(A) - PE*| = %.3e (wall 1e-12)\n\n', c1b);

    % ---- REACH: D = T+1-q, quarters BACK FROM THE BOUNDARY, at four tolerances ----------
    reach  = @(v) arrayfun(@(tl) local_reach(v, tl, T), TOLS);
    reachR = @(v) arrayfun(@(tl) local_reach(v / max(max(abs(v)), realmin), tl, T), RTOLS);
    frep('REACH D = T+1-q, quarters back from the boundary at which |B-A| first exceeds tol.\n');
    frep('  D = 0 means the FINAL quarter itself does not clear the tolerance (so there is no\n');
    frep('  contiguous exceeding tail at all) -- NOT the same as "never exceeds anywhere".\n');
    frep('  D = %d means visible from the very first window quarter.\n', T);
    frep('  %-16s %10s %10s %10s %10s   max|B-A|\n', 'object', '1e-8', '1e-6', '1e-4', '1e-2');
    peD = nan(numel(pes), numel(TOLS)); peDR = nan(numel(pes), numel(RTOLS));
    peRec = nan(numel(pes), 1); AA = nan(numel(pes), 1);
    for h = 1:numel(pes)
        v = ooB.endo_simul(S.a.ipe(h), mlP+(1:T))' - ooA.endo_simul(S.a.ipe(h), mlP+(1:T))';
        peD(h, :) = reach(v); peDR(h, :) = reachR(v);
        frep('  PE %-13s %10d %10d %10d %10d   %.3e\n', S.binfo.hosts{h}, peD(h,:), max(abs(v)));
        % ⭐ C2 THE RECURSION PREDICTION, AND IT CAN FAIL. PE_t = (1-ec)*beta*PE_{t+1} + ..., so a
        % terminal error of -PE* decays backward EXACTLY as PES*aa^k with aa = (1-ec)*beta. Read
        % over the last 40 quarters, where the error is above the solver floor.
        ecv = M_.params(strcmp(M_.param_names, S.binfo.ec{h}));
        aa  = (1 - ecv) * S.binfo.beta;
        AA(h) = aa;
        kk  = (0:39)';
        pred = abs(pes(h)) * aa .^ kk;
        meas = abs(v(end - kk));
        use  = pred > 1e-12;
        peRec(h) = max(abs(meas(use) - pred(use)) ./ pred(use));
    end
    frep('\n  C2 THE RECURSION''S OWN PREDICTION, MEASURED AGAINST THE PATH IT CLAIMS TO DESCRIBE\n');
    frep('     |PE(B)-PE(A)| at k quarters back vs |PE*|*((1-ec)*beta)^k, k = 0..39.\n');
    frep('     ⛔ NOT a pass/fail wall -- a DISCRIMINATING MEASUREMENT. If the homogeneous decay\n');
    frep('     described the difference, the recursion route would be the whole story. It does not,\n');
    frep('     BECAUSE THE TARGET PATH ITSELF MOVES: the level equations feed back into the target,\n');
    frep('     so PE(B)-PE(A) is not the homogeneous solution of its own recursion.\n');
    for h = 1:numel(pes)
        frep('     %-16s max relative error over k = %.3e\n', S.binfo.hosts{h}, peRec(h));
    end
    frep('     worst host = %.3e\n', max(peRec));
    frep('\n  REACH ON THE SCALE-FREE GRID (|B-A| as a fraction of that object''s OWN peak)\n');
    frep('  %-16s %10s %10s %10s %10s\n', 'object', '1e-4', '1e-3', '1e-2', '1e-1');
    for h = 1:numel(pes)
        frep('  PE %-13s %10d %10d %10d %10d\n', S.binfo.hosts{h}, peDR(h,:));
    end
    D = nan(numel(LEGS), numel(TOLS)); DR = nan(numel(LEGS), numel(RTOLS));
    maxd = nan(numel(LEGS), 1); nskip = 0;
    for k = 1:numel(LEGS)
        if isempty(find(strcmp(M_.endo_names, LEGS{k}), 1))
            frep('  %-16s ABSENT from AUSPAC -- skipped\n', LEGS{k}); nskip = nskip + 1; continue;
        end
        v = gv(LEGS{k}, ooB) - gv(LEGS{k}, ooA);
        D(k, :) = reach(v); DR(k, :) = reachR(v); maxd(k) = max(abs(v));
        frep('  %-16s %10d %10d %10d %10d   %.3e\n', LEGS{k}, D(k,:), maxd(k));
    end
    for k = 1:numel(LEGS)
        if ~isnan(DR(k,1)), frep('  %-16s %10d %10d %10d %10d   (scale-free)\n', LEGS{k}, DR(k,:)); end
    end
    frep('\n');
    g.T = T; g.D = D; g.legs = LEGS; g.peD = peD;
    g.hosts = S.binfo.hosts; g.ctrl = ctrl; g.maxd = maxd; g.nskip = nskip;
    g.peDR = peDR; g.DR = DR; g.RTOLS = RTOLS; g.peRec = peRec; g.pemax = max(abs(pes));
    g.AA = AA; g.c1b = c1b; g.ratio = ratio; g.ratioA = ratioA;
    % ⭐⭐⭐ THE EIGENVALUE'S OWN PREDICTED SCALE-FREE REACH, per host: the k at which aa^k = rtol.
    % This is what pf_termpe.m's half-life band asserts, expressed in the SAME units as the
    % measured peDR -- so the two routes are compared without a scale difference doing the work.
    g.peDRpred = log(RTOLS) ./ log(AA);
    frep('\n  ⭐ EIGENVALUE-PREDICTED scale-free reach k = ln(rtol)/ln((1-ec)*beta), vs MEASURED:\n');
    frep('  %-16s %8s %-26s %-26s\n', 'host', 'aa', 'predicted k (1e-4..1e-1)', 'measured (1e-4..1e-1)');
    for h = 1:numel(pes)
        frep('  %-16s %8.4f  %6.1f %6.1f %6.1f %6.1f    %6d %6d %6d %6d\n', ...
             S.binfo.hosts{h}, AA(h), g.peDRpred(h,:), peDR(h,:));
    end
    frep('  over-run ratio (measured / predicted), per host and tolerance:\n');
    ovr = peDR ./ g.peDRpred;
    for h = 1:numel(pes)
        frep('  %-16s %6.2f %6.2f %6.2f %6.2f\n', S.binfo.hosts{h}, ovr(h,:));
    end
    g.ovr = ovr;
    frep('  band over hosts x tolerances = [%.2f, %.2f]\n', min(ovr(:)), max(ovr(:)));
    if hh == 1, G = g; else, G(hh) = g; end
end

[~, shaRaw2] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
same = strcmp(shaEntry, strtrim(shaRaw2));
frep('P6 ENTRY/EXIT: consumption_joint.mod %s byte-identical: %d\n', shaEntry(1:12), same);
frep('%s\n', repmat('=', 1, 94));
tok = (G.ctrl < 1e-10) && same && G.nskip == 0 && G.c1b < 1e-12;
frep('PF TERMINAL REACH T=%d: C1 null arm %.3e | C1b terminal placement %.3e | legs skipped %d | source unchanged %d\n', ...
     G.T, G.ctrl, G.c1b, G.nskip, same);
frep('PF TERMINAL REACH (T=%d): %s\n', G.T, ternstr(tok, 'PASS', 'FAIL'));
fclose(fid);
G.TOLS = TOLS;
save(fullfile(root, 'probes', sprintf('pf_termreach_T%d.mat', G.T)), '-struct', 'G');
disp(fileread(report));

function D = local_reach(v, tl, T)
% D = T+1-q, where q is the EARLIEST window quarter from which |v| exceeds tl AND STAYS
% exceeded to the end of the window. The "stays" clause is the point: a terminal error grows
% toward the boundary, so a CONTIGUOUS TAIL is its signature, while an isolated early spike is
% not reach and must not be counted as it. D = 0 means never visible.
    ex = abs(v) > tl;
    if ~ex(end), D = 0; return; end          % not even the last quarter clears the tolerance
    q = find(~ex, 1, 'last') + 1;            % first quarter of the contiguous exceeding tail
    if isempty(q), q = 1; end
    D = T + 1 - q;
end

function s = ternstr(c, a, b)
    if c, s = a; else, s = b; end
end
