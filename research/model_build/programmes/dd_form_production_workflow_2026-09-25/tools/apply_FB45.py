#!/usr/bin/env python3
"""apply_FB45.py -- ROWS FB.4 and FB.5 (register 1.-617), the PF harness cost rows (workflow FC3).

FB.4 (reporting only; the path must be BYTE-IDENTICAL): pf_solve_auspac counts EVERY Newton step it takes -- Dynare's own iterations on each
terminal fixed-point pass, the row-11.15 dead-zone polish steps and the R1 device's steps -- into d.newton (and d.r1 for R1 alone);
pf_solve_pereq's d.iter becomes the SUM of those per-burst totals instead of k*inner (which under-reported: bursts take 2 steps at
inner = 1).

FB.5 (OPT-IN, default OFF): PF_R1_LAST=1 runs the R1 step only on the pass about to leave the terminal fixed-point loop (its pre-R1
boundary move already <= 1e-14, or the pass cap), instead of on every pass. Landed switched ON only if the harness shows the returned
path equal to the 1e-10 correctness wall and the R1 count falls.

Usage: python3 apply_FB45.py --root <auspac dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'auspac'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW FB.4/FB.5 (register 1.-617)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_FB45: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_FB45: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_FB45: edited {rel} ({len(pairs)} anchors)')


MOVE = """
function fpmv = fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA)
% """ + SENT + """: the worst terminal boundary move, VERBATIM from the loop body (so PF_R1_LAST can read it before R1).
fpmv = 0;
if ~isempty(iyhT), fpmv = abs(oo.endo_simul(iyhD, end-1) - oo.endo_simul(iyhT, end)) / max(1, abs(oo.endo_simul(iyhD, end-1))); end
if ~isempty(ilaux)
    fpmv = max([fpmv; abs(oo.endo_simul(ilsrc, end-1) - oo.endo_simul(ilaux, end)) ./ max(1, abs(oo.endo_simul(ilsrc, end-1)))]);
end
if ~isempty(ipuT), pt = ipuL*(oo.endo_simul(ipuU, end-1) - oo.exo_simul(end-1, ipuX))/100 - oo.endo_simul(ipuA, end-1); fpmv = max(fpmv, abs(pt - oo.endo_simul(ipuT, end))/max(1, abs(pt))); end
end
"""

edit('model/pf_solve_auspac.m', [
    ("ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT); pu_tau0 = NaN; pu_g0 = NaN;",
     "nnewt = 0; nr1 = 0; r1last = strcmp(getenv('PF_R1_LAST'), '1');   % " + SENT + ": every Newton step counted; FB.5 switch\n"
     "ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT); pu_tau0 = NaN; pu_g0 = NaN;", 1, 'counters'),
    ("oo = perfect_foresight_solver(M_, options_, oo);\n\n% ---- ROW 11.15 R1",
     "oo = perfect_foresight_solver(M_, options_, oo);\n"
     "if isfield(oo.deterministic_simulation, 'iterations'), nnewt = nnewt + oo.deterministic_simulation.iterations; end   % " + SENT + "\n\n% ---- ROW 11.15 R1", 1, 'Dynare iterations'),
    ("        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \\ resp, size(yyp));\n        npolish = kp;",
     "        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \\ resp, size(yyp));\n        npolish = kp; nnewt = nnewt + 1;   % " + SENT, 1, 'polish step'),
    ("if all(isfinite(oo.endo_simul(:)))\n    yyp = oo.endo_simul(:, a.mlP+(1:Tn));\n    [resp, Jp] = perfect_foresight_problem(",
     "% " + SENT + " FB.5: with PF_R1_LAST=1 the R1 step is skipped on a pass whose boundary is still moving (it is discarded by the next pass).\n"
     "fb5_skip = r1last && kfp < (1 + 40*hasfp) && fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA) > 1e-14;\n"
     "if ~fb5_skip && all(isfinite(oo.endo_simul(:)))\n    yyp = oo.endo_simul(:, a.mlP+(1:Tn));\n    [resp, Jp] = perfect_foresight_problem(", 1, 'R1 guard'),
    ("    if all(isfinite(resp))\n        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \\ resp, size(yyp));\n    end\nend\nntermfp = kfp;",
     "    if all(isfinite(resp))\n        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \\ resp, size(yyp));\n        nnewt = nnewt + 1; nr1 = nr1 + 1;   % " + SENT + "\n    end\nend\nntermfp = kfp;", 1, 'R1 count'),
    ("d.termfp = ntermfp;\n", "d.termfp = ntermfp;\nd.newton = nnewt; d.r1 = nr1;   % " + SENT + ": every Newton step this call took; R1 steps alone\n", 1, 'report'),
])
p = R / 'model/pf_solve_auspac.m'; t = p.read_text(); p.write_text(t.rstrip('\n') + '\n' + MOVE); print('apply_FB45: appended fb5_move')

edit('model/pf_solve_pereq.m', [
    ("nfloor = 0;   % ROW 10.2r: consecutive bursts at the floor\n",
     "nfloor = 0;   % ROW 10.2r: consecutive bursts at the floor\nitsum = 0; r1sum = 0;   % " + SENT + ": the TRUE cumulative Newton count\n", 1, 'init'),
    ("    d.iter_burst = d.iter;\n    d.iter       = k * inner;\n",
     "    d.iter_burst = d.iter;\n"
     "    % " + SENT + " FB.4: k*inner under-reported (a burst also takes the R1 and polish steps; measured 2 per burst at inner = 1).\n"
     "    itsum = itsum + d.newton; r1sum = r1sum + d.r1;\n"
     "    d.iter       = itsum;  d.r1_total = r1sum;\n", 1, 'honest count'),
])
print('apply_FB45: done')
