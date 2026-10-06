#!/usr/bin/env python3
"""apply_R105.py -- RULING R105 (the principal, 2026-09-26): a sixth Check C relation, PORT-EXACT.

PORT-EXACT = production's equation and production's coefficients, with ONE named first-order approximation replaced by its exact form (the
linearisation programme, register 1.-620). It COUNTS in COVERAGE: the twin reproduces production's economic object more faithfully, not less.
A row that also changes a coefficient or adds a term (e.g. fiscal rev_res_gap / tau_G_res / w_G_res under NL5-D1/D3: derived chi',
interest on the resource stock) is PARTIAL instead, and the COVERAGE ratchet is re-pinned down by exactly those rows, reason recorded.

Edits (each anchor asserted exactly once; a sentinel refuses a second run):
  check_coverage.py      COVERAGE counts PORT + PORT-EXACT; PORT-EXACT printed on its own line; the sum control knows the class
  port_order_map.py      PORT-EXACT is DONE and AVAIL, like PORT
  audit_port_claims.py   docstring note only: PORT-EXACT rows are NOT coefficient-audited here (an exact form can absorb production's
                         coefficient names, e.g. AU_KDW_L = log(AU_KH)); the row's own controls (pilot asserts, Check H) audit them
  coverage_map_pin.txt   ln_K_dw -> PORT-EXACT (NL1-A1, landed); u_gap -> PORT-EXACT only if NL3-B1 is in the tree
then regenerates coverage_inventory.csv and runs Check C.
Run from the repo root:  python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_R105.py"""
import pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]; AUX = ROOT / 'dd_twin' / 'aux'
SENT = 'R105 (register 1.-625)'
def edit(p, pairs):
    t = p.read_text()
    if SENT in t: sys.exit(f'apply_R105: {p.name} already carries the sentinel')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_R105: {p.name}: anchor for {what} found {n} times, expected 1')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_R105: edited {p.name} ({len(pairs)} anchors)')

edit(AUX / 'check_coverage.py', [
    ("  S3 RATCHET     COVERAGE (relation=PORT) may not FALL; UNADJUDICATED may not RISE.",
     "  S3 RATCHET     COVERAGE (relation=PORT or PORT-EXACT) may not FALL; UNADJUDICATED may not RISE.\n"
     "  ⭑ PORT-EXACT    a SIXTH relation, " + SENT + ": production's equation and coefficients with ONE named first-order\n"
     "                 approximation replaced by its exact form (the linearisation programme). COUNTED in COVERAGE.", 'docstring'),
    ("    port = sum(r['relation'] == 'PORT' for r in rows)",
     "    port = sum(r['relation'] in ('PORT', 'PORT-EXACT') for r in rows)   # " + SENT + ": PORT-EXACT counts\n"
     "    pex  = sum(r['relation'] == 'PORT-EXACT' for r in rows)", 'port count'),
    ("    P(f'  S4 ⭑ COVERAGE = {port}/{n} = {100.0*port/n:.1f} %   (relation=PORT ONLY)')",
     "    P(f'  S4 ⭑ COVERAGE = {port}/{n} = {100.0*port/n:.1f} %   (relation=PORT, incl. {pex} PORT-EXACT -- " + SENT + ")')", 'print'),
    ("{'PORT','UNADJUDICATED','ABSENT'}", "{'PORT','PORT-EXACT','UNADJUDICATED','ABSENT'}", 'sum-control vocabulary'),
])
edit(AUX / 'port_order_map.py', [
    ("DONE = {'PORT', 'DDFORM', 'MINT'}", "DONE = {'PORT', 'PORT-EXACT', 'DDFORM', 'MINT'}   # " + SENT, 'DONE'),
    ("AVAIL = {'PORT', 'DDFORM'}", "AVAIL = {'PORT', 'PORT-EXACT', 'DDFORM'}   # " + SENT, 'AVAIL'),
])
edit(AUX / 'audit_port_claims.py', [
    ("        if rel != 'PORT':\n            continue",
     "        if rel != 'PORT':   # " + SENT + ": PORT-EXACT rows are audited by their own row controls, not here (an exact form can\n"
     "            continue        # absorb production's coefficient names, e.g. AU_KDW_L = log(AU_KH))", 'audit filter'),
])
pin = AUX / 'coverage_map_pin.txt'; t = pin.read_text()
if SENT in t: sys.exit('apply_R105: coverage_map_pin.txt already carries the sentinel')
old = 'ln_K_dw | AU_KDW_L | PORT | '
assert t.count(old) == 1, 'ln_K_dw row'
t = t.replace(old, 'ln_K_dw | AU_KDW_L | PORT-EXACT | ' + SENT + ', ROW NL1-A1 (register 1.-621/-624): AU_KDW_L = log(AU_KH), the EXACT PIM of the '
              'same stock at the same delta_h, replaces the first-order accumulator below. [superseded text follows] ')
b1 = 'ROW NL3-B1' in (ROOT / 'dd_twin' / 'blocks' / 'supply.mod').read_text()
if b1:
    old = 'u_gap | AU_U_GAP | PORT | '
    assert t.count(old) == 1, 'u_gap row'
    t = t.replace(old, 'u_gap | AU_U_GAP | PORT-EXACT | ' + SENT + ', ROW NL3-B1: 100(1-u*/100)(1-exp(N_LEVEL - phi_lfp*LFP_GAP)), the exact '
                  'form of the same accounting identity; production\'s coefficients (phi_lfp) unchanged. [superseded text follows] ')
pin.write_text(t); print(f'apply_R105: coverage_map_pin.txt: ln_K_dw -> PORT-EXACT' + ('; u_gap -> PORT-EXACT' if b1 else '; u_gap left PORT (NL3-B1 not in the tree)'))
subprocess.run([sys.executable, str(AUX / 'make_coverage_inventory.py')], check=True, cwd=ROOT)
r = subprocess.run([sys.executable, str(AUX / 'check_coverage.py')], cwd=ROOT, capture_output=True, text=True)
print('\n'.join(l for l in r.stdout.splitlines() if 'COVERAGE' in l or 'SUM CONTROL' in l or 'CHECK C' in l or l.startswith('  !')))
sys.exit(r.returncode)
