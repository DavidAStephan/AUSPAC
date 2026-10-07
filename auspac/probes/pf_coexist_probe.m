% pf_coexist_probe — PASS 28 (rule DECISION_RULE_P28.md, PRE-REGISTERED).
% THE TWO STOPPING RULES COEXIST: is the mixture harmless, and is TOL_REL still load-bearing?
%
% §1.-117 adopted the per-equation rule on pf_solve_ramp — THREE call sites — and deliberately
% left pf_solve_auspac's ~20 direct call sites on the infinity-norm rule. The driver records what
% that leaves open: "the battery passes with the mixture, which is a fact about this battery and
% not a proof the mixture is harmless." And §3(3): opt.maxit routes every negative control to the
% LEGACY path by design, so NO CONTROL HAS EVER FIRED UNDER THE PER-EQUATION RULE.
%
% ⚠ THIS DOES NOT EXTEND THE RULE. "Rewrite sixteen call sites" is a re-pinning pass and the
% staging is itself a ruling (§1.-116). The answerable question that decides the same thing is
% narrower: IS `options_.dynatol.f` — i.e. TOL_REL — ACTUALLY BINDING AT ANY LIVE LEGACY SOLVE?
% If Newton reaches its own floor everywhere shipped, the wall determines no published number and
% extending the rule is a no-op there.
%
% THE DISCRIMINATOR is absres/dynatol.f, the §1.-111 diagnostic, VALIDATED at §1.-121 where it
% separated pf_legb_probe leg C (1.098 — wall-bound, and the per-equation rule cured it) from leg
% D (2.483 — never reached the wall, not cured). Near/above 1 = the wall decided when Newton
% stopped. Far below 1 = Newton overshot it and landed at its own floor.
%
% ⚠ THE 0.5 CUT IS A LABEL, NOT A WALL (rule §0.2). No verdict turns on 0.49 vs 0.51; the ratios
% are printed so a reader can re-cut them.
%
% DIAGNOSE ONLY. No default, wall, tolerance or call site moves; no battery item is re-run.
% CWD = auspac/model/, called BY NAME through run_pf_coexist_probe.m. Judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_coexist_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_coexist_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF COEXIST PROBE (PASS 28; rule DECISION_RULE_P28.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; RELWALL = 1e-10; BINDCUT = 0.5;
REF_NOSHOCK = 5.026e-15;    % the shipped §6.2 no-shock relres (pf_monetary_irf_report.txt)

S = pf_exhibit_setup(T, []);

% ---------------------------------------------------------------- the live legacy solves
% Each is a solve the battery actually ships, run through pf_solve_auspac — the SAME object the
% exhibits call. Named so a reader can find the call site.
% ⚠⚠⚠ THE SEEDS ARE PART OF THE SOLVE AND THE FIRST DRAFT OMITTED THEM. Run 1 of this probe
% called pf_solve_auspac COLD at T = 200 and DIVERGED (err. = NaN for 148 iterations) — §1.-88's
% recorded trap, "cold flat guesses DIVERGE trend-ON". Not one of the exhibits does that: every
% live legacy solve is WARM-STARTED, and the warm start is as much a part of "the shipped
% configuration" as the tolerance is. A probe that reproduces the CALL but not the SEED is not
% measuring the shipped object. Each leg below names its call site and copies its construction.
b0 = S.fullb;  b0.guess = S.ooT0.endo_simul;                     % pf_monetary_irf.m:164
[oo0, d0chk] = pf_solve_auspac(T, S.a, b0);
b1 = S.fullb;  b1.shock = true;
if d0chk.ok, b1.guess = oo0.endo_simul; end                      % pf_monetary_irf.m:166
b100 = S.fullb; b100.guess = S.ooT0.endo_simul(:, 1:S.mlP+100+S.a.mldP);   % pf_gates_auspac.m:53
[oo100, d100chk] = pf_solve_auspac(100, S.a, b100);
bW = S.fullb;
if d100chk.ok, bW.guess = pf_grow_continue(oo100.endo_simul, S.mlP, 100, T, S.a.mldP); end
LEGS = { 'S6.2 no-shock  T=200', T,   b0     % warm from the ramped seed
         'S6.2 shocked   T=200', T,   b1     % warm from the converged no-shock
         'S6.5 gate      T=100', 100, b100   % warm from the setup's own path, truncated
         'S6.5 grown     T=200', T,   bW  }; % warm from the T=100 solve, grown

frep('§1 IS THE INFINITY-NORM WALL BINDING AT ANY LIVE LEGACY SOLVE?\n');
frep('  Every field printed for EVERY solve (§1.-115: an item that needs four solves must not\n');
frep('  print one). ratio = absres/dynatol.f; BINDING means the WALL decided when Newton stopped.\n\n');
frep('  %-22s %6s %6s %12s %12s %12s %9s  %s\n', ...
     'solve', 'ok', 'iter', 'dynatol.f', 'absres', 'relres', 'ratio', 'verdict');
nbind = 0; nlive = 0; R1 = struct();
for k = 1:size(LEGS,1)
    [~, d] = pf_solve_auspac(LEGS{k,2}, S.a, LEGS{k,3});
    r = d.absres / d.tolf;
    bind = isfinite(r) && r >= BINDCUT;
    nlive = nlive + 1; if bind, nbind = nbind + 1; end
    R1(k).name = LEGS{k,1}; R1(k).relres = d.relres; R1(k).ratio = r; R1(k).bind = bind; R1(k).ok_inf = d.ok;
    frep('  %-22s %6s %6d %12.3e %12.3e %12.3e %9.3f  %s\n', LEGS{k,1}, string(d.ok), d.iter, ...
         d.tolf, d.absres, d.relres, r, vstr(bind, "BINDING", "floor"));
end
k1_ok = abs(R1(1).relres - REF_NOSHOCK) / REF_NOSHOCK < 0.5;
frep('\n  K1 REPRODUCTION — the no-shock solve vs the shipped §6.2 record %.3e: %.3e : %s\n', ...
     REF_NOSHOCK, R1(1).relres, string(k1_ok));
if ~k1_ok
    frep('\nPF COEXIST PROBE: VOID — K1 did not reproduce; nothing is concluded from this run\n');
    fclose(fid); fprintf('pf_coexist_probe: report written to %s\n', report); type(report); return
end

% ---------------------------------------------------------------- LEG 2: the per-equation rule
frep('\n§2 DOES THE PER-EQUATION RULE MOVE THEM? (pereq = 0, run to the fixed point — what the\n');
frep('  live ramped path passes). CLAUSE 10: worse than LEG 1 by more than ONE ORDER = regression.\n\n');
% ⚠ `pereq_mode` AND `ok` ARE PRINTED BECAUSE RUN 1 SHOWED THEM DISAGREEING WITH `relres`.
% The grown T = 200 leg came back ok = FALSE under the per-equation rule at a relres BIT-IDENTICAL
% to the legacy path's, which is §1.-116's "a STALLED Newton can be a finished, correct solve".
% That matters far beyond a curiosity: `pf_gates_auspac.m:58` computes `okw1solve = dC.ok && dW.ok
% && ...`, so a gate reads `d.ok` — and an extension that flips the flag without moving the
% number would fail a gate for a reason that is not an accuracy loss. Inferring which flag it was
% would be a guess; it is printed.
frep('  %-22s %6s %6s %14s %7s %12s %12s %11s  %s\n', 'solve', 'ok', 'dynok', 'pereq_mode', 'outer', 'relres(pereq)', 'relres(inf)', 'factor', 'clause 10');
worst = 0; worst_leg = ''; nreg = 0; nflip = 0; flipleg = '';
for k = 1:size(LEGS,1)
    o = LEGS{k,3}; o.pereq = 0;
    [~, d2] = pf_solve_pereq(LEGS{k,2}, S.a, o);
    f = d2.relres / R1(k).relres;
    reg = isfinite(f) && f > 10;
    if reg, nreg = nreg + 1; end
    if isfinite(f) && f > worst, worst = f; worst_leg = LEGS{k,1}; end
    dynok = NaN; if isfield(d2,'dynare_ok'), dynok = d2.dynare_ok; end
    frep('  %-22s %6s %6s %14s %7d %12.3e %12.3e %11.3g  %s\n', LEGS{k,1}, string(d2.ok), ...
         string(dynok), d2.pereq_mode, d2.outer, d2.relres, R1(k).relres, f, vstr(reg, "REGRESSION", "pass"));
    if ~isequal(d2.ok, R1(k).ok_inf)
        nflip = nflip + 1; flipleg = LEGS{k,1};
    end
end

% ---------------------------------------------------------------- LEG 3: the control gap
frep('\n§3 THE NEGATIVE-CONTROL COVERAGE GAP (driver §3(3)). opt.maxit routes a control to the\n');
frep('  LEGACY path BY DESIGN (pf_solve_ramp.m:45), which is what PRESERVES it — and is why no\n');
frep('  control has ever fired under the per-equation rule. Both halves are run here.\n\n');
nc = S.fullb; nc.shock = true; nc.maxit = 3;   %% COLD BY DESIGN: pf_monetary_irf.m's
%% own restated control — a warm-started control converges in 3 iterations and cannot fire (§1.-56).
[~, dA] = pf_solve_auspac(T, S.a, nc);
a_fires = ~(dA.relres < RELWALL);
frep('  (a) SHIPPED control, legacy path, maxit = 3   : relres %.3e >= %.0e — FIRES : %s\n', ...
     dA.relres, RELWALL, string(a_fires));
ncp = S.fullb; ncp.shock = true; ncp.pereq = 0; ncp.outer_max = 1;   %% COLD, same reason
[~, dB] = pf_solve_pereq(T, S.a, ncp);
b_fires = ~(dB.relres < RELWALL);
frep('  (b) PER-EQUATION analogue, outer_max = 1      : relres %.3e >= %.0e — FIRES : %s\n', ...
     dB.relres, RELWALL, string(b_fires));
frep('      (mode %s, outer %d — a NON-CONVERGED verdict is relative to its budget)\n', ...
     dB.pereq_mode, dB.outer);

% ---------------------------------------------------------------- the verdict
frep('\n§4 WHAT THIS MEASURES, AND WHAT IT DOES NOT\n');
frep('  - %d of %d live legacy solves are WALL-BOUND (ratio >= %.1f).\n', nbind, nlive, BINDCUT);
if nbind == 0
    frep('    => TOL_REL is NOT determining any of these shipped numbers: Newton reaches its own\n');
    frep('       floor before the wall is consulted. Extending the per-equation rule to them would\n');
    frep('       be a NO-OP, and TOL_REL is retirable AS FAR AS THESE SOLVES GO.\n');
else
    frep('    => TOL_REL IS load-bearing: the mixture decides a shipped number. Named, not fixed.\n');
end
if nflip > 0
    frep('  - ⛔⛔ %d solve(s) FLIP THE `ok` FLAG under the per-equation rule at an UNCHANGED relres\n', nflip);
    frep('    (worst: %s). `pf_gates_auspac.m:58` computes okw1solve = dC.ok && dW.ok, so A GATE READS\n', flipleg);
    frep('    `d.ok`. AN EXTENSION WOULD THEREFORE FAIL A GATE WITHOUT LOSING ANY ACCURACY — the\n');
    frep('    numbers are identical and the STATUS means a different thing on the two paths. That is\n');
    frep('    the real cost of extending, and it is not visible in any residual.\n');
else
    frep('  - No solve flips its `ok` flag under the per-equation rule.\n');
end
frep('  - CLAUSE 10: %d regression(s); worst factor %.3g%s.\n', nreg, worst, ...
     vstr(~isempty(worst_leg), " at " + string(worst_leg), ""));
frep('  - CONTROL GAP: legacy control fires = %s; per-equation analogue fires = %s.\n', ...
     string(a_fires), string(b_fires));
if b_fires
    frep('    => THE GAP IS CLOSABLE: outer_max = 1 gives a per-equation control that visibly fails,\n');
    frep('       so a future extension need not ship without one. NOT adopted here — adding a\n');
    frep('       control to a battery item is a battery change and belongs with the extension.\n');
else
    frep('    => THE GAP IS CONFIRMED: no per-equation configuration tried here fails visibly, so an\n');
    frep('       extension would ship a wall nobody has seen fire. That is the §1.-56 problem and it\n');
    frep('       would BLOCK the extension, not merely qualify it.\n');
end
frep('  ⚠ LIMITS. Four solves, not twenty: these are representative of the exhibit/gate class, and\n');
frep('    say NOTHING about the staged-attribution or ladder legs, which are pinned historical\n');
frep('    records. The 0.5 cut is a LABEL (ratios printed). NOTHING IS ADOPTED — the staging of a\n');
frep('    solver-wide change is itself a ruling (§1.-116) and stays with the principal.\n');

if k1_ok && a_fires
    frep('\nPF COEXIST PROBE: MEASURED — %d of %d live solves wall-bound; control gap %s\n', ...
         nbind, nlive, vstr(b_fires, "CLOSABLE", "CONFIRMED"));
else
    frep('\nPF COEXIST PROBE: VOID — the shipped negative control did not fire\n');
end
fclose(fid);
fprintf('pf_coexist_probe: report written to %s\n', report);
type(report);

% ---- local: a verdict word. MATLAB has no logical*string, and the first draft used one.
function w = vstr(flag, yes, no)
if flag, w = string(yes); else, w = string(no); end
end
