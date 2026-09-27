#!/usr/bin/env python3
"""apply_R114_E3r_relabel.py -- the coverage relabel owed at NL4-E3r's landing (R114/R118; register 1.-668), applied by the agent
under the principal's 2026-09-27 instruction. R114: E3 reweights AU_YHAT_DOM/AU_YHAT_NM by REAL launch expenditure shares, a coefficient
change beyond one named first-order approximation, so both rows go PORT -> PARTIAL (R105's rule) and COVERAGE 154 -> 152.
Pre-asserts: supply.mod carries ROW NL4-E3; dd_twin/L163A.done reads NO KILL; each row is PORT exactly once; COVERAGE | 154.
Run from the repo root."""
import pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]; AUX = ROOT / 'dd_twin' / 'aux'
SENT = 'R114 E3r relabel (register 1.-668)'
if 'ROW NL4-E3' not in (ROOT / 'dd_twin' / 'blocks' / 'supply.mod').read_text():
    sys.exit('apply_R114_E3r_relabel: supply.mod does not carry ROW NL4-E3 -- refused')
done = ROOT / 'dd_twin' / 'L163A.done'
if not done.is_file() or 'THREE-REGIME SCOREBOARD: NO KILL' not in done.read_text():
    sys.exit('apply_R114_E3r_relabel: dd_twin/L163A.done missing or not NO KILL -- refused')
why = ("NL4-E3r (register 1.-664, R114/R118): the weights are the REAL launch expenditure shares D_j/AU_YER (au_ldsh_*) and the "
       "IB_M netting the launch IB_M/YER -- a coefficient change beyond one named first-order approximation")
pin = AUX / 'coverage_map_pin.txt'; t = pin.read_text()
if SENT in t: sys.exit('apply_R114_E3r_relabel: already applied')
for row, tgt in (('yhat_dom', 'AU_YHAT_DOM'), ('yhat_nm', 'AU_YHAT_NM')):
    old = f'\n{row} | {tgt} | PORT | '
    if t.count(old) != 1: sys.exit(f'apply_R114_E3r_relabel: {row} is not exactly once a PORT row (found {t.count(old)})')
    t = t.replace(old, f'\n{row} | {tgt} | PARTIAL | ⚖ {SENT}, R105: PARTIAL since {why}. [superseded: PORT] ')
pin.write_text(t)
rp = AUX / 'coverage_pin.txt'; r = rp.read_text()
if r.count('COVERAGE | 154\n') != 1: sys.exit('apply_R114_E3r_relabel: coverage_pin.txt does not read COVERAGE | 154 exactly once')
r = r.replace('COVERAGE | 154\n', f'# {SENT}: 154 -> 152, R114/R105: yhat_dom and yhat_nm (NL4-E3r) are PARTIAL -- launch-share\n'
              '#   reweighting, a coefficient change beyond one named first-order approximation.\nCOVERAGE | 152\n')
rp.write_text(r)
print('apply_R114_E3r_relabel: 2 rows PORT -> PARTIAL; COVERAGE pin 154 -> 152')
out = subprocess.run([sys.executable, str(AUX / 'check_coverage.py')], capture_output=True, text=True, cwd=ROOT).stdout
print('\n'.join(l for l in out.splitlines() if 'COVERAGE =' in l or 'CHECK C' in l))
if 'CHECK C: PASS' not in out: sys.exit('apply_R114_E3r_relabel: Check C did not PASS')
