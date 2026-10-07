#!/usr/bin/env python3
"""db046_equality.py -- rows DB0.4 / DB0.6(ii): compare the trimmed landing-tier reports against the untrimmed ones snapshotted from
battery RN2 (evidence/db0/db046_before/). Equality set (the workflow's): pf_phase2 -- the PASS token, LEG C's wall line, the
terminal-condition fixed-point line, the p-table rows; hyb -- the RUN A and RUN D lines, every C-H* verdict line, the fx_ok wall line,
the E2.6 leg lines, the FX_PHASE_PIN lines, the final HYB PARITY token. Then the full non-stamp diff is printed for disclosure."""
import pathlib, re, sys, difflib
R = pathlib.Path(__file__).resolve().parents[5]
B = R/'research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db0/db046_before'
STAMP = re.compile(r'run stamp|mtime|wall = [\d.]+ s')
def lines(p): return [l for l in p.read_text(errors='replace').splitlines() if not STAMP.search(l)]
def pick(ls, pats): return [l for l in ls if any(re.search(x, l) for x in pats)]
SETS = {
 'pf_phase2_report.txt': (R/'auspac/probes/pf_phase2_report.txt',
   [r'^PF PHASE-2 PROBE: ', r'worst relative difference', r'terminal-condition fixed point', r'^\s+AU_\S+\s+\S+\s+[-+0-9.]+\s+[-+0-9.]+\s+[-+0-9.]+\s+[-+0-9.]+', r'LIVE SEED', r'LEG C HORIZON INSENSITIVITY']),
 'hyb_monetary_irf_report.txt': (R/'auspac/parity/hyb_monetary_irf_report.txt',
   [r'^\s+RUN [AD]:', r'^\s+C-H\d+\s*:', r'^WALL fx_ok', r'FX_PHASE_PIN', r'^HYB PARITY', r'^\s+(leg|E2\.6)', r'^\s+[A-Z_]+\s+\|.*sign']),
}
ok = True
for name, (live, pats) in SETS.items():
    a = lines(B/name); b = lines(live)
    sa, sb = pick(a, pats), pick(b, pats)
    same = sa == sb
    print(f'== {name}: equality set {len(sa)} vs {len(sb)} lines -> {"IDENTICAL" if same else "DIFFER"}')
    if not same:
        for l in difflib.unified_diff(sa, sb, 'before', 'after', lineterm='', n=0): print('   ', l)
    ok &= same
    d = list(difflib.unified_diff(a, b, 'before(non-stamp)', 'after(non-stamp)', lineterm='', n=0))
    print(f'   full non-stamp diff: {sum(1 for l in d if l[:1] in "+-" and not l.startswith(("+++","---")))} changed line(s)')
    for l in d[:80]: print('   ', l[:160])
print('DB0.4/DB0.6 EQUALITY:', 'PASS' if ok else 'FAIL'); sys.exit(0 if ok else 1)
