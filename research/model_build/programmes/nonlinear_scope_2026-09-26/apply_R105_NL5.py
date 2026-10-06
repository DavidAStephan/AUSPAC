#!/usr/bin/env python3
"""apply_R105_NL5.py -- R105's owed PARTIAL relabel for NL5-D1/D3 (register 1.-625, 1.-633; PREREG_NL5_RELAND.md hand acts).
A pin change for the principal to run AFTER the NL5 phase battery L158A lands D1 + D3.

R105: a de-linearised row that ALSO changes a coefficient or adds a term is PARTIAL, not PORT-EXACT, and the COVERAGE ratchet is
re-pinned down by exactly those rows with the reason recorded. The three rows:
  rev_res_gap  AU_REV_RES_GAP  NL5-D3: resource revenue on AU_GOS_M/AU_YEN and AU_VN_M/AU_YEN with DERIVED chi' = chi/s_vn0
               and launch constants (production: chi_cit_gdp/chi_roy_gdp on the log commodity price)
  w_G_res      AU_W_G_RES      NL5-D1: its own stock leg AU_B_G_RES, interest on the resource stock at the actual rate, exact
               nominal-GDP dilution (production: the erosion factor exp(-(g_y+pi_ss)/100), no interest leg)
  tau_G_res    AU_TAU_G_RES    NL5-D1: its stabiliser reads AU_B_G_RES directly (production: the folded law)
COVERAGE 157 -> 154 (coverage_pin.txt), reason recorded in both pins. Check C then re-run.

Pre-asserts: fiscal.mod carries the ROW NL5-D1 and ROW NL5-D3 sentinels; dd_twin/L158A.done exists and reads NO KILL; each row is
currently PORT (anchor once); coverage_pin reads COVERAGE | 157.
Run from the repo root:  python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_R105_NL5.py"""
import pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]; AUX = ROOT / 'dd_twin' / 'aux'
SENT = 'R105 NL5 relabel (PREREG_NL5_RELAND)'
fm = (ROOT / 'dd_twin' / 'blocks' / 'fiscal.mod').read_text()
if 'ROW NL5-D1' not in fm or 'ROW NL5-D3' not in fm:
    sys.exit('apply_R105_NL5: fiscal.mod does not carry both NL5-D1 and NL5-D3 -- the rows have not landed; refused')
done = ROOT / 'dd_twin' / 'L158A.done'
if not done.is_file() or 'THREE-REGIME SCOREBOARD: NO KILL' not in done.read_text():
    sys.exit('apply_R105_NL5: dd_twin/L158A.done is missing or does not read NO KILL -- refused')

REASON = {
    'rev_res_gap': "NL5-D3 (register 1.-632): EXACT resource revenue on AU_GOS_M/AU_YEN and AU_VN_M(-1)/AU_YEN(-1) with DERIVED chi' = chi/s_vn0 and launch constants -- a coefficient change beyond one approximation",
    'w_G_res': 'NL5-D1 (register 1.-631): its own stock leg AU_B_G_RES, interest on the resource stock at the ACTUAL rate, exact nominal-GDP dilution -- an added term',
    'tau_G_res': 'NL5-D1 (register 1.-631): the stabiliser reads AU_B_G_RES directly -- an added object in the law',
}
pin = AUX / 'coverage_map_pin.txt'; t = pin.read_text()
if SENT in t:
    sys.exit('apply_R105_NL5: coverage_map_pin.txt already carries the sentinel')
for row, why in REASON.items():
    tgt = {'rev_res_gap': 'AU_REV_RES_GAP', 'w_G_res': 'AU_W_G_RES', 'tau_G_res': 'AU_TAU_G_RES'}[row]
    old = f'\n{row} | {tgt} | PORT | '
    if t.count(old) != 1:
        sys.exit(f'apply_R105_NL5: {row} is not exactly once a PORT row (found {t.count(old)})')
    t = t.replace(old, f'\n{row} | {tgt} | PARTIAL | ⚖ {SENT}, R105: PARTIAL since {why}. [superseded: PORT] ')
pin.write_text(t)
rp = AUX / 'coverage_pin.txt'; r = rp.read_text()
if r.count('COVERAGE | 157\n') != 1:
    sys.exit('apply_R105_NL5: coverage_pin.txt does not read COVERAGE | 157 exactly once')
r = r.replace('COVERAGE | 157\n', f'# {SENT}: 157 -> 154, R105 (register 1.-625): rev_res_gap (NL5-D3), w_G_res and tau_G_res (NL5-D1)\n'
              '#   are PARTIAL -- each changes a coefficient or adds a term beyond one named first-order approximation.\n'
              'COVERAGE | 154\n')
rp.write_text(r)
print('apply_R105_NL5: 3 rows PORT -> PARTIAL; COVERAGE pin 157 -> 154')
out = subprocess.run([sys.executable, str(AUX / 'check_coverage.py')], capture_output=True, text=True, cwd=ROOT).stdout
print('\n'.join(l for l in out.splitlines() if 'COVERAGE =' in l or 'S3' in l or 'CHECK C' in l or 'S1' in l))
if 'CHECK C: PASS' not in out:
    sys.exit('apply_R105_NL5: Check C did not PASS -- if S1 says the inventory was stale, it was regenerated: re-run Check C and commit it')
