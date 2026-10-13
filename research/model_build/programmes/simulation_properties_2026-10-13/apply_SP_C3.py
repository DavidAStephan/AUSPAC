#!/usr/bin/env python3
"""apply_SP_C3.py -- ROW SP.C stage C3 (R212; register §1.-805..-812): the guards and pins that key on the employment host's NAMES follow the
N -> L rename (the PAC host is market total hours AU_L_MKT; heads AU_N_MKT are the identity residual). Names only: no guard's rule, bar or
ratchet direction changes. Run AFTER apply_SP_C1.py / apply_SP_C2.py / apply_SP_C1v3.py have landed on the tree.
Usage: python3 apply_SP_C3.py [--root <repo root>] [--dry]. Anchors asserted once; refuses a second run (sentinel ROW SP.C3)."""
import sys, re, pathlib
HERE = pathlib.Path(__file__).resolve().parent
repo = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3]
DRY = '--dry' in sys.argv; EDITS = {}
def load(rel):
    if rel not in EDITS: EDITS[rel] = (repo / rel).read_text(encoding='utf-8')
    return EDITS[rel]
def rep(rel, old, new, count=1):
    s = load(rel); n = s.count(old); assert n == count, 'apply_SP_C3: %s: anchor %dx (want %d): %r' % (rel, n, count, old[:90]); EDITS[rel] = s.replace(old, new)
assert 'ROW SP.C1' in load('auspac/blocks/employment.mod'), 'apply_SP_C3: SP.C1 has not landed on this tree'
T = 'research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/'
assert 'ROW SP.C3' not in load(T + 'host_roots.py'), 'apply_SP_C3: sentinel present -- refusing a second run'

rep(T + 'host_roots.py', " ('employment', 'au_ecm_pac_n', ['au_n_pac_L1', 'au_n_pac_L2', 'au_n_pac_L3'], 2531, 'employment'),",
    " ('employment', 'au_ecm_pac_l', ['au_l_pac_L1', 'au_l_pac_L2', 'au_l_pac_L3'], 2531, 'employment'),   # ROW SP.C3: the host is market total hours (R212)")
rep('auspac/aux/check_belief_fidelity.py', "    ('n_nm',   'AU_N_MKT',  'employment',          DORMANT, 'REGIME=0 runs kappa_pac_n, au_pac.mod:2250; ROW IG5: AUSPAC host is MARKET employment'),",
    "    ('n_nm',   'AU_L_MKT',  'employment',          DORMANT, 'REGIME=0 runs kappa_pac_n, au_pac.mod:2250; ROW IG5: AUSPAC host is MARKET employment; ROW SP.C3: market TOTAL HOURS since R212'),")
rep('auspac/aux/check_belief_fidelity.py', "    'AU_N_HAT': 'n_hat',", "    'AU_L_HAT': 'n_hat',   # ROW SP.C3: the hours host's hat carries production's n_hat")
rep('auspac/aux/check_minted_loadings.py', "'AU_N_HAT': 'f'", "'AU_L_HAT': 'f'")
rep('auspac/aux/kappa_live_comparator.py', "mint='AU_N_HAT')", "mint='AU_L_HAT')   # ROW SP.C3")
rep('auspac/aux/phase6_estimation_table.py', "'au_ecm_pac_n': 'employment'", "'au_ecm_pac_l': 'employment'")
rep(T + 'make_dd_model_description.py', "'AU_N_': 'employment',", "'AU_N_': 'employment', 'AU_L_': 'employment',")
# the pins: name columns only (the prose columns are history)
C = 'auspac/aux/coverage_map_pin.txt'
rep(C, "n_hat | AU_N_TARGET | SUBST |", "n_hat | AU_L_TARGET | SUBST | ROW SP.C3 (R212): the target is now market TOTAL HOURS' --")
rep(C, "pac_expectation_pac_n_nm | pe_n_o+pe_n_hat | PARTIAL |", "pac_expectation_pac_n_nm | pe_l_o+pe_l_hat | PARTIAL | ROW SP.C3: renamed with the hours host --")
for k in ('1', '2', '3'):
    s = load(C); m = re.search(r'^dln_n_%s \| AU_DLN_N%s \| PORT \|' % (k, k), s, re.M); assert m, 'apply_SP_C3: coverage dln_n_%s' % k
    EDITS[C] = s[:m.start()] + 'dln_n_%s | AU_DLN_L%s | PORT | ROW SP.C3: the lag chain of the HOURS host --' % (k, k) + s[m.end():]
rep(C, "h_gap | AU_H_GAP | PORT |", "h_gap | AU_H_GAP | PORT | ⭐ ROW SP.C1 (R212): LIVE since SP.C -- heads are hours / (trend hours x exp(AU_H_GAP)); ESTIMATED (a 0.090, rho 0.82), the 'nothing reads' text below is history --")
rep('auspac/aux/identity_history_pin.txt', "NOEVAL | pe_n_hat   | - | employment belief component", "NOEVAL | pe_l_hat   | - | employment (hours host) belief component")
rep('auspac/aux/identity_history_pin.txt', "NOEVAL | pe_n_o     | - | employment belief component", "NOEVAL | pe_l_o     | - | employment (hours host) belief component")
rep('auspac/aux/minted_loadings_pin.txt', "employment_c1:AU_N_HAT", "employment_c1:AU_L_HAT")
if DRY: print('apply_SP_C3: DRY -- all anchors found; %d files: %s' % (len(EDITS), ', '.join(sorted(EDITS)))); sys.exit(0)
for rel, s in EDITS.items(): (repo / rel).write_text(s, encoding='utf-8'); print('apply_SP_C3: edited', repo / rel)
