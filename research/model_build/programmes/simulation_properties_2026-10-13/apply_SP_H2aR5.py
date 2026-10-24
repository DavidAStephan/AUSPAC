#!/usr/bin/env python3
"""apply_SP_H2aR5.py -- ROW SP.H2aR5 (PROVISIONAL RULING R327, register §1.-988/-989; PREREG_SP_H2aR5.md): the IMPORT deflator histories on data
(apply_SP_H2a.py --overlay-only --families M: non-fuel = the 5206 imports IPD net of fuel at the model's weights, fuel = the 6457 SITC-3 index; no trend
terms) and the pf_termpe.m prose Check MF reads (S5g): on the data history the imports error-correction speed re-estimates at 0.128 (t 3.51, R89), so
the slowest of the ten au_ecm_pac_* is no longer imports. Usage: apply_SP_H2aR5.py [--root <auspac>] [--dry] [--prose-only]."""
import sys, pathlib, subprocess
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; PROSE = '--prose-only' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2aR5: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
rep('model/pf_termpe.m', "the band tops out at 15.268 q -- since ROW SP.M8 the IMPORTS\n% host, not an MCE host (au_ecm_pac_m 0.0249, adopted under R89 at t 1.96 on the re-anchored capital history; it was\n% 9.989 q [superseded 2026-10-22, row SP.M8]).",
        "the band tops out at 9.695 q -- since ROW SP.H2aR5 the dwelling and\n% government-consumption hosts (au_ecm_pac_ih and _g, both 0.05); it was 15.268 q at the IMPORTS host (au_ecm_pac_m 0.0249) from row SP.M8\n% [superseded 2026-10-24, row SP.H2aR5: on the import-price data the speed re-estimates at 0.128], and 9.989 q before [superseded 2026-10-22, row SP.M8].")
if DRY: print('apply_SP_H2aR5: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2aR5: edited', root / rel)
if not PROSE:
    a = [sys.executable, str(HERE / 'apply_SP_H2a.py'), '--root', str(root), '--overlay-only', '--families', 'M'] + (['--dry'] if DRY else [])
    r = subprocess.run(a, capture_output=True, text=True); print(r.stdout.strip() or r.stderr.strip()); assert r.returncode == 0
