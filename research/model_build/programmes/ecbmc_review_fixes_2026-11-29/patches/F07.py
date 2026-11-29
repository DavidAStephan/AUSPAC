#!/usr/bin/env python3
"""review 2026-11-29 F07 -- wages: the level error correction and the anchor.

Run as:  python3 F07.py <path to a joint .mod>     (edits the generated joint text in place)

Two independent legs, chosen by environment variables so that one script serves every Tier D variant:
  F07_ECM    = <number>   au_ecm_pac_w, the speed of the wage LEVEL correction on AU_RW_L(-1) (FRACTION-class gap, desired minus actual market
                          VA price = the real product wage against trend productivity). Record: 0 (IMPOSED, ruling R423, register 1.-1153).
                          WP1's free estimate is 0.125 (NW t -3.4). 'off' leaves the line alone.
  F07_ANCHOR = pibar      the 0.72 anchor reads the learned expectation AU_PIBAR (%/q, PERCENT class, bridge /100 kept visible) instead of the
                          official target path (reverses the wage leg of row WT, rulings R400/R401, register 1.-1109 to 1.-1111).
               target     (default) leaves the anchor on the target path.
Homogeneity is untouched by either leg: au_w_pac_L1 + au_w_anchor + au_w_index = 0.14 + 0.72 + 0.14 = 1.
DEFAULT = NO EDIT (F07_ECM=off, F07_ANCHOR=target): Tier D (evidence/F07a..F07d) does NOT support landing either leg as a joint-text edit.
  F07_ECM=0.125: R0 IRFs and LR rows fine, but the R0 no-shock reference ends at AU_U_GAP -0.82 pp at Q200 (record -0.03) and the MCE set-up
  never reached its 2T seed (MATLAB died after 26 min; record 4.5 min). The level correction needs the PILOT (wages.m: au_ecm_pac_w estimated
  free, a constant consistent with the price host's long-run AU_RW_L, the history of res_AU_W rebuilt) and the recalibration.
  F07_ANCHOR=pibar: applies and runs; it is a design choice (R401), not a long-run defect: LR4 passes either way.
"""
import os, sys

p = sys.argv[1]
t = open(p).read()
ecm = os.environ.get('F07_ECM', 'off').strip()
anchor = os.environ.get('F07_ANCHOR', 'target').strip()
assert anchor in ('target', 'pibar'), f'F07: F07_ANCHOR must be target or pibar, got {anchor!r}'

def once(old, new, what):
    global t
    n = t.count(old)
    assert n == 1, f'F07: anchor for {what} matches {n} times (expected exactly 1): {old!r}'
    t = t.replace(old, new)
    print(f'F07: {what}')

# the wage equation must be the record's, so that both legs act on the form they were tested on
WAGE_HEAD = 'diff(log(AU_W)) =  au_w_pac_L1*diff(log(AU_W(-1)))+au_w_anchor*(au_pi_ss+AU_PITAR_DEV)/100+au_w_index*diff(log(AU_PQ(-1)))'
WAGE_EC = '-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+'
assert t.count(WAGE_HEAD) == 1, 'F07: the wage equation head is not the record form'
assert t.count(WAGE_EC) == 1, 'F07: the wage equation does not carry the level-correction term exactly once'

if ecm.lower() != 'off':
    v = float(ecm)                      # fail loudly on a non-number
    assert 0 <= v <= 0.5, f'F07: au_ecm_pac_w = {v} is outside 0..0.5'
    once('\nau_ecm_pac_w = 0;\n',
         f'\nau_ecm_pac_w = {ecm};   // review 2026-11-29 F07: the wage LEVEL correction on AU_RW_L(-1) back ON (record 0, imposed by R423 against '
         f'WP1\'s free estimate 0.125, NW t -3.4); ECB-MC anchors the wage level. Reverses R423\'s wage leg\n',
         f'au_ecm_pac_w: 0 -> {ecm}')

if anchor == 'pibar':
    once(WAGE_HEAD,
         'diff(log(AU_W)) =  au_w_pac_L1*diff(log(AU_W(-1)))+au_w_anchor*AU_PIBAR/100+au_w_index*diff(log(AU_PQ(-1)))',
         'wage anchor: (au_pi_ss+AU_PITAR_DEV)/100 -> AU_PIBAR/100')
    # the comment goes at the end of the equation's line (review 2026-11-29 F07)
    once('+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W;',
         '+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W;   // review 2026-11-29 F07: the 0.72 anchor reads the learned '
         'expectation AU_PIBAR (%/q, /100 bridge) as ECB-MC\'s DE_EHIC, not the official target; reverses row WT\'s wage leg (R401)',
         'wage equation comment')

if ecm.lower() == 'off' and anchor == 'target':
    print('F07: NO EDIT by default (status needs_pilot; set F07_ECM and/or F07_ANCHOR to test a variant)')
open(p, 'w').write(t)
print(f'F07: done (F07_ECM={ecm}, F07_ANCHOR={anchor})')
