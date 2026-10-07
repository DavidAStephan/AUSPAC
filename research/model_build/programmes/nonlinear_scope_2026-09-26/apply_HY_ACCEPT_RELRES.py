#!/usr/bin/env python3
"""apply_HY_ACCEPT_RELRES.py -- HARNESS FIX for the principal (register 1.-650; the §1.-95/R4-4 class: a STOPPING rule read as the
CORRECTNESS test). The HY perfect-foresight ramps in three battery harnesses gain the OPT-IN `accept_relres = 1e-10` that row N1.2b
(§1.-458) built into pf_solve_ramp and that pf_uref_auspac.m (N1.2b) and pf_exhibit_setup.m (N1.6d, "DEFAULT ON") already use.

WHY (measured, e1_hy_diag_E1.txt): under NL4-E1 the HY no-shock reference reaches relres 1.82e-14 -- a CORRECT solution, four orders
inside the 1e-10 wall -- but pf_solve_pereq's stall rule labels the rung NON-CONVERGED, the ramp SPLITs to rampfail, and lr_probe's
`okH = ~rampfail && d.ok && relres < 1e-10` marks the whole HY regime unsolved (every HY arm ABSENT; the NL4-E1 revert, §1.-648).
Route A (the same ramp with accept_relres 1e-10) converges (relres 5.08e-14) and route B (Newton seeded from the R0 path) converges
(6.26e-14). On the record (e1_hy_diag_REC.txt) every route converges and no rung is ever accepted by the option, so the edit is
byte-identical there: accept_relres acts ONLY on a rung the stall rule would otherwise fail AND whose relres < 1e-10.

Edits (each anchor exactly once; sentinel refuses a second run):
  probes/lr_probe.m           the HY reference/fallback opt (:331)
  probes/class_table_probe.m  the HY reference/fallback opt (:410)
  parity/hyb_monetary_irf.m   the HY exhibit opt (:216) -- NOT ncOpt (:244), the negative control keeps the legacy maxit path
Run from the repo root:  python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_HY_ACCEPT_RELRES.py [--root <auspac dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'HY accept_relres (register 1.-650)'
EDITS = [
    ('probes/lr_probe.m', "opt = struct('tolmode', 'relative', 'auxinit', true);\n[oo0h, d0h] = pf_solve_ramp(T, a0h, opt);",
     "opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);   % " + SENT + ": rungs judged on the correctness wall (N1.2b/N1.6d)\n[oo0h, d0h] = pf_solve_ramp(T, a0h, opt);"),
    ('probes/class_table_probe.m', "opt = struct('tolmode', 'relative', 'auxinit', true);\n[oo0hy, d0hy] = pf_solve_ramp(T, a0h, opt);",
     "opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);   % " + SENT + ": rungs judged on the correctness wall (N1.2b/N1.6d)\n[oo0hy, d0hy] = pf_solve_ramp(T, a0h, opt);"),
    ('parity/hyb_monetary_irf.m', "    opt = struct('tolmode','relative','auxinit',true);",
     "    opt = struct('tolmode','relative','auxinit',true,'accept_relres',1e-10);   % " + SENT + ": rungs judged on the correctness wall (N1.2b/N1.6d)"),
]
for rel, old, new in EDITS:
    p = R / rel; t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_HY_ACCEPT_RELRES: {rel} already carries the sentinel')
    n = t.count(old)
    if n != 1:
        sys.exit(f'apply_HY_ACCEPT_RELRES: {rel}: anchor found {n} times, expected 1')
    p.write_text(t.replace(old, new))
    print(f'apply_HY_ACCEPT_RELRES: edited {rel}')
print('apply_HY_ACCEPT_RELRES: DONE -- byte-identical on any model whose HY rungs already converge; the next battery measures it')
