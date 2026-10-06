#!/usr/bin/env python3
"""apply_11_24.py -- ROW 11.24 (harness): A FLOOR IS A STALL. pf_solve_pereq's run-to-fixed-point mode (target 0, the ramp's setting) labels a
relres JITTERING AT THE DOUBLE-PRECISION FLOOR NON-CONVERGED, because round-off jitter between bursts exceeds the 0.1 % stall band, so the
STALLED rule never fires and pf_solve_ramp truncates the path (measured on scratch at §1.-437: rampfail 325/400 at relres 1.49e-15 and 9.24e-16).
Three consecutive bursts below 1e-14 (§1.-112's 1e-14..1e-15 boundary; four orders under every 1e-10 correctness wall) are STALLED, with
d.floorstall = true. A no-op for any solve that STALLs or converges normally. Extracted verbatim from apply_10_2r.py's pereq edit.
Usage: python3 apply_11_24.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); M = lambda f: os.path.join(R, 'dd_twin', 'model', f)
EDITS = {
 M('pf_solve_pereq.m'): [
  ("""    if k >= 3 && abs(prev_rel - d.relres) <= 1e-3 * abs(prev_rel)
        d.pereq_mode = 'STALLED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end""",
   """    if k >= 3 && abs(prev_rel - d.relres) <= 1e-3 * abs(prev_rel)
        d.pereq_mode = 'STALLED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end
    % ⭐ ROW 10.2r (2026-09-15): A FLOOR IS A STALL. MEASURED (scratch diag102): run-to-fixed-point ramps (target 0) at 2T = 400 ended
    % NON-CONVERGED at relres 1.49e-15 and 9.24e-16 -- the double-precision floor -- because round-off JITTER between bursts exceeds the 0.1 %
    % stall band, so the rule above never fires and the ramp truncates the path (rampfail 325/400). Three consecutive bursts below 1e-14
    % (the boundary §1.-112 measured between 1e-14 and 1e-15; four orders under every 1e-10 correctness wall) are the same measurement.
    if d.relres < 1e-14, nfloor = nfloor + 1; else, nfloor = 0; end
    if nfloor >= 3
        d.pereq_mode = 'STALLED'; d.floorstall = true; d.outer = k; d.hist = hist; d.pereq = target; return
    end"""),
  ("""prev_rel = Inf;\n""", """prev_rel = Inf;\nnfloor = 0;   % ROW 10.2r: consecutive bursts at the floor\n"""),
 ],
}
n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s: anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if A.apply: open(path, 'w', encoding='utf-8').write(s)
print('%s %d' % ('APPLIED' if A.apply else 'DRY RUN', n))
