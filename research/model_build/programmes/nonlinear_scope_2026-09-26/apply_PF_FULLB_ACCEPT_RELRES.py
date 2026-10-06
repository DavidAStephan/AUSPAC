#!/usr/bin/env python3
"""apply_PF_FULLB_ACCEPT_RELRES.py -- HARNESS FIX for the principal, the companion of apply_HY_ACCEPT_RELRES.py (register 1.-652).
pf_exhibit_setup.m's SEED ramps already judge a rung on the correctness wall (ROW N1.6d, `seedopt.accept_relres = 1e-10`, "DEFAULT
ON"), but the solve options it hands every PF exhibit and the PF gate, `S.fullb`, do not. Under NL4-E1 the PF gate's W1 control
ramp `pf_solve_ramp(T, S.a, S.fullb)` (MCE) stalls on the same stopping-rule false negative and returns a 39-quarter path, and the
gate ABORTS indexing Q1-100 (E1r_gates_only.log). With `accept_relres` on S.fullb (tested in a scratch clone of the E1 build) the
gate reads ALL WALLS PASS, W3E-R PASS (HH_COR 0.99210).

The option acts ONLY on a rung the stall rule would fail AND whose relres < 1e-10 (the same wall every exhibit gates d.relres on);
maxit, dynatol and every wall are untouched; on the record every rung already converges, so it is byte-identical there.

Edits: dd_twin/model/pf_exhibit_setup.m, the two `S.fullb = struct(...)` lines (the cache-hit branch and the compute branch).
Sentinel refuses a second run. Run from the repo root:
    python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_PF_FULLB_ACCEPT_RELRES.py [--root <dd_twin dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'fullb accept_relres (register 1.-652)'
p = R / 'model' / 'pf_exhibit_setup.m'
t = p.read_text()
if SENT in t:
    sys.exit('apply_PF_FULLB_ACCEPT_RELRES: pf_exhibit_setup.m already carries the sentinel')
a1 = "        S.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR);\n"
a2 = "\nS.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR);\n"
if t.count(a1) != 1 or t.count(a2) != 1:
    sys.exit(f'apply_PF_FULLB_ACCEPT_RELRES: anchors found {t.count(a1)}/{t.count(a2)} times, expected 1/1')
t = t.replace(a1, "        S.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR,'accept_relres',1e-10);   % " + SENT + "\n")
t = t.replace(a2, "\nS.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR,'accept_relres',1e-10);   % " + SENT + ": as seedopt (N1.6d)\n")
p.write_text(t)
print('apply_PF_FULLB_ACCEPT_RELRES: edited model/pf_exhibit_setup.m (2 lines)')
