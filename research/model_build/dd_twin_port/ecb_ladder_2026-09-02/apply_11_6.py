#!/usr/bin/env python3
"""apply_11_6.py -- ledger row 11.6: the class table must BUILD the hybrid model it scores,
not inherit whatever the previous script left on disk (2026-09-13, register §1.-414).

THE DEFECT, MEASURED. `class_table_probe.m` compiles `consumption_joint_hyb.mod` and never
regenerates it. The only script that writes that file is `hyb_monetary_irf.m`
(`build_joint_mce(struct('mode','hybrid','fin',true))`), which runs LAST inside `run_pf_battery.m`
-- a different MATLAB process, earlier in `run_step.sh`. So the HY column of the D2/D3 instrument
scores whatever hybrid model the previous leg happened to leave behind.

⛔ ROW 8.1 MET THE LOUD VERSION: the PF battery aborted before `hyb_monetary_irf` ran, the stale
hybrid file lacked 8.1's three new exogenous, and `pf_map_auspac` handed `pf_solve_auspac:127` a zero
index -- an opaque `Index in position 2 is invalid` (§1.-412).
⛔⛔ THE SILENT VERSION IS WORSE AND IS NOT HYPOTHETICAL: a COEFFICIENT-ONLY change leaves every
name list identical, so nothing throws and the HY column simply scores THE PREVIOUS MODEL. That is
a wrong number rather than a stop -- the Check-J family -- in the instrument the programme's exit
criterion is read off.

THE FIX is to remove the coupling rather than to detect it: the probe calls the same builder
`hyb_monetary_irf` calls, with the same arguments, and PRINTS the provenance it built. An mtime
assert was considered and rejected -- it would make the probe depend on file timestamps, which is
a weaker fact than the bytes it can generate for itself.

⚠ NOT A BEHAVIOUR CHANGE WHERE THE CHAIN WAS INTACT: when the PF battery has just run, the builder
is deterministic in its arguments, so the regenerated file is byte-identical to the inherited one
and every HY number is unchanged. The change is that the probe no longer DEPENDS on that.

CONTROL (MATLAB-free, runs after the edit): in the edited file the `build_joint_mce` hybrid call
must appear exactly once and BEFORE the `dynare('consumption_joint_hyb', ...)` compile, and the
compile must still appear exactly once.
"""
import os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
F = os.path.join(ROOT, 'auspac', 'probes', 'class_table_probe.m')

COMPILE = "dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');\n"

NEW = """% ⭐⭐⭐ ROW 11.6 (2026-09-13, register §1.-414): THIS PROBE BUILDS THE HYBRID MODEL IT SCORES.
% Until this row it compiled whatever `consumption_joint_hyb.mod` was on disk, and the only writer
% of that file is hyb_monetary_irf.m -- LAST inside run_pf_battery.m, a different MATLAB process,
% an earlier leg of run_step.sh. So the HY column of the D2/D3 instrument scored whatever the
% previous leg left behind. Row 8.1 met the LOUD form (the PF battery aborted, the stale file
% lacked 8.1's three new exogenous, and pf_map_auspac handed pf_solve_auspac:127 a zero index).
% ⛔ The SILENT form is worse: a COEFFICIENT-ONLY change leaves every name list identical, so
% nothing throws and this column simply scores THE PREVIOUS MODEL -- a wrong number, not a stop.
% ⇒ the coupling is REMOVED rather than detected: same builder, same arguments as the exhibit's,
% and the provenance is printed so the file this column scored is a fact in the report.
bHybCT = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
frep('HY MODEL BUILT HERE (row 11.6; NOT inherited): mode=%s pac=%d fin.on=%d fin.H=%d\\n', ...
     bHybCT.mode, bHybCT.pac, bHybCT.fin.on, bHybCT.fin.H);
""" + COMPILE


def main():
    with open(F, encoding='utf-8') as h:
        t = h.read()
    n = t.count(COMPILE)
    assert n == 1, 'apply_11_6: hybrid compile found %d times, expected 1' % n
    assert 'build_joint_mce' not in t, 'apply_11_6: class_table_probe already calls build_joint_mce'
    if '--check' in sys.argv:
        print('apply_11_6 --check: anchor unique, no existing builder call -- ready')
        return
    t = t.replace(COMPILE, NEW)
    # ---- control
    ib = t.index('bHybCT = build_joint_mce(')
    ic = t.index(COMPILE)
    nb = t.count('build_joint_mce(struct(')
    ok = (nb == 1) and (ib < ic) and (t.count(COMPILE) == 1)
    print('CONTROL builder calls=%d, builder before compile=%s, compiles=%d -> %s'
          % (nb, ib < ic, t.count(COMPILE), 'PASS' if ok else 'FAIL'))
    assert ok, 'apply_11_6: control FAILED -- nothing written'
    with open(F, 'w', encoding='utf-8') as h:
        h.write(t)
    print('apply_11_6: wrote %s' % F)


if __name__ == '__main__':
    main()
