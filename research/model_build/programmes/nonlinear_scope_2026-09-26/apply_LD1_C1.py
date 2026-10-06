#!/usr/bin/env python3
"""apply_LD1_C1.py -- ROW LD1, candidate C1: the LR5 `eps_tot_perm` REPORT arm (N4.1 idiom).
Spec: SPEC_LD1.md sec1 candidate C1 / sec5 item 2 ("Tier 0 + C1 (a REPORT arm)"), beside this file.

WHAT THIS DOES (NO MODEL CHANGE -- it touches only the probe and its checker, never a .mod file):
  1. dd_twin/probes/lr_probe.m: adds ONE new arm, 'eps_tot_perm' (LR5, kind='res', exo=res_AU_PCOM_BAR,
     size=log(1.10)), immediately after the existing 'eps_wdr_perm' addA line (lr_probe.m:135), and
     folds it into the SAME REPORT-only `case` arm of `walls_for` that 'eps_wdr_perm' already uses
     (lr_probe.m:591) so the new arm produces ONLY 'report'-class rows -- no wall, no change to the
     993 wall-row count `lr_pin.txt`'s ROWS ratchet carries.
  2. dd_twin/aux/check_lr_neutrality.py: adds a one-line LD1 DISCLOSURE (AU_Y_GAP / AU_U_GAP / AU_I_AU
     @Q200, all three regimes), placed immediately after the existing N4.1 disclosure block it mirrors.

VERIFIED BEFORE WRITING (read, not assumed -- see the report this apply script's caller returns):
  - lr_probe.m's `addA` / kind='res' machinery (lr_probe.m:487-494 `shape_of`): kind='res' fires the
    ENTIRE shock size as a ONE-QUARTER innovation (shape = [1; zeros(T-1,1)]) into the named exogenous
    column of the R0 backward panel (or the MCE/HY exogenous map). consumption_joint.mod:2250 --
    `AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR` -- is a DRIFTLESS random walk (no mean-reversion,
    no decay term), so a single Q1 residual innovation of size log(1.10) is EXACTLY a permanent level
    shift of AU_PCOM_BAR by log(1.10), i.e. +10% in level terms. This is the SAME machinery that already
    fires eps_i / eps_s / eps_pibar_au ('res' kind) elsewhere in the SAME arm table, and the SAME shock
    shock_defs.m:70-72 already certifies (there with impulse=0.1, the class table's own rounding, not
    log(1.10) -- see the T0 probe's own K0 control, which reproduces THAT certified impulse exactly and
    keeps the two sizes visibly distinct rather than silently rescaling one to the other).
  - the `case 'eps_wdr_perm'` REPORT-only branch of `walls_for` (lr_probe.m:591-592): it does not read
    `a.id` inside the branch body, so merging 'eps_tot_perm' into the SAME `case` produces EXACTLY the
    same REPORT-only row set for the new arm (Q, G, R plus the extra external/level objects), with NO
    further code needed.
  - GREP SWEEP for any arm-count / arm-list assert or pin this new REPORT arm could break (spec's own
    instruction: extend, never loosen). Searched: dd_twin/aux/*.py, dd_twin/probes/*.m, dd_twin/run_mini.sh,
    dd_twin/aux/check_three_regime.py, dd_twin/aux/lr_pin.txt.
      * dd_twin/aux/check_lr_neutrality.py:254 -- the ONLY other 'eps_wdr_perm'/'LR5' hit outside
        lr_probe.m itself; it is the N4.1 disclosure line this apply script mirrors for LD1 (item 2
        above), not a count/list assert.
      * dd_twin/aux/lr_pin.txt carries `ROWS | 993` (a WALL-row ratchet, ratcheted by --repin, a HAND
        action the battery never runs) and per-row `LR_OPEN`/`LR_VAL`/`LR_REF` lines keyed on
        (wall, arm, regime, object) tuples for arms that ALREADY have wall rows. Since the new arm
        contributes ONLY 'report'-class rows (see `walls_for` above), it adds ZERO wall rows, so
        `ROWS | 993` needs NO change and no new arm/regime tuple needs a pin entry. Not extended,
        because there is nothing of its class to extend.
      * dd_twin/run_mini.sh's MINI_ARMS default list (`eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm`)
        does not name 'eps_wdr_perm' either, and is an OPT-IN allowlist (unlisted arms are simply not
        run by the mini battery) rather than a count assert -- nothing to extend.
      * check_three_regime.py: no 'eps_wdr_perm' / 'LR5' hit at all.
      * check_lr_neutrality.py's `R96_ARMS = ('eps_pibar_au','eps_ustar_B','eps_i','eps_g')` (an
        UNRELATED slow-mode ratchet family, register §1.-591) does not name 'eps_wdr_perm' or
        'eps_tot_perm' either; out of scope for this row.

Usage: python3 apply_LD1_C1.py [--root <AUSPAC repo root>] [--apply]   (dry run by default; --apply writes)
"""
import os
import sys

root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
if '--root' in sys.argv:
    root = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
DD = os.path.join(root, 'dd_twin')
APPLY = '--apply' in sys.argv
SENT = 'ROW LD1'


def edit(rel, pairs, sent=True):
    p = os.path.join(DD, rel)
    s = open(p, encoding='utf-8').read()
    assert SENT not in s, '%s already carries LD1 -- refusing to re-apply' % rel
    for old, new in pairs:
        n = s.count(old)
        assert n == 1, '%s: anchor found %d times (expected 1): %r' % (rel, n, old[:160])
        s = s.replace(old, new)
    assert (not sent) or SENT in s, '%s: the edit did not carry the sentinel' % rel
    if APPLY:
        open(p, 'w', encoding='utf-8').write(s)
        print('apply_LD1_C1: WROTE', rel)
    else:
        print('apply_LD1_C1: DRY RUN ok --', rel, '(%d anchor(s) matched exactly once)' % len(pairs))


# ================================================================ 1. dd_twin/probes/lr_probe.m
edit('probes/lr_probe.m', [
    # 1a. the new arm, immediately after the existing eps_wdr_perm addA (lr_probe.m:135)
    ("A = addA(A, 'eps_wdr_perm', 'LR5', {'AU_WDR_L'}, 'level', 0.01, NaN, 'world demand +1 % PERMANENT (ROW N4.1: REPORT rows only, no wall)');\n",
     "A = addA(A, 'eps_wdr_perm', 'LR5', {'AU_WDR_L'}, 'level', 0.01, NaN, 'world demand +1 % PERMANENT (ROW N4.1: REPORT rows only, no wall)');\n"
     "% ROW LD1 (2026-09-26, SPEC_LD1.md candidate C1): a PERMANENT commodity-price-TREND shock, the N4.1 idiom applied to LD1's own class (§1.-635's\n"
     "% inherited long-run non-neutrality on eps_tot_perm). No wall of the charter covers it either -- every row is REPORT, same as eps_wdr_perm above.\n"
     "% res_AU_PCOM_BAR is a DRIFTLESS random walk (consumption_joint.mod:2250), so a single Q1 'res' innovation of log(1.10) is EXACTLY a permanent\n"
     "% +10%% level shift of AU_PCOM_BAR -- the SAME size shock_defs.m:70-72 certifies with impulse=0.1 (that instrument's own rounding of log(1.10)).\n"
     "A = addA(A, 'eps_tot_perm', 'LR5', {'res_AU_PCOM_BAR'}, 'res', log(1.10), NaN, 'commodity-price TREND +10 % PERMANENT (ROW LD1: REPORT rows only, no wall)');\n"),
    # 1b. fold the new arm into the SAME REPORT-only branch eps_wdr_perm already uses (lr_probe.m:591)
    ("  case 'eps_wdr_perm'   % ROW N4.1: REPORT every gap, rate, level and external object; nothing is walled\n",
     "  case {'eps_wdr_perm', 'eps_tot_perm'}   % ROW N4.1 / ROW LD1: REPORT every gap, rate, level and external object; nothing is walled\n"),
])

# ================================================================ 2. dd_twin/aux/check_lr_neutrality.py
edit('aux/check_lr_neutrality.py', [
    ("        L.append('  ⚖ N4.1 DISCLOSURE (no wall): world demand +1 % PERMANENT leaves at Q200 -- ' + ' | '.join(cells))\n",
     "        L.append('  ⚖ N4.1 DISCLOSURE (no wall): world demand +1 % PERMANENT leaves at Q200 -- ' + ' | '.join(cells))\n"
     "    # ⚖ ROW LD1 (2026-09-26): the permanent commodity-price-trend arm is REPORT-only (no wall); its headline gaps are PRINTED here so the\n"
     "    # disclosure travels with every D0 read, mirroring N4.1 exactly (same three objects, same regimes, same Q200 read).\n"
     "    nld1 = {k: R['rows'][k] for k in R['rows'] if k[0] == 'LR5' and k[1] == 'eps_tot_perm' and k[3] in ('AU_Y_GAP', 'AU_U_GAP', 'AU_I_AU')}\n"
     "    if nld1:\n"
     "        cells = []\n"
     "        for rg in regs:\n"
     "            got = {k[3]: v['devT'] for k, v in nld1.items() if k[2] == rg}\n"
     "            if got:\n"
     "                cells.append('%s Y-gap %+.3f / u-gap %+.3f pp / rate %+.3f' % (rg, got.get('AU_Y_GAP', float('nan')), got.get('AU_U_GAP', float('nan')), got.get('AU_I_AU', float('nan'))))\n"
     "        L.append('  ⚖ LD1 DISCLOSURE (no wall): commodity-price trend +10 % PERMANENT leaves at Q200 -- ' + ' | '.join(cells))\n"),
])

print('apply_LD1_C1: %s' % ('DONE (WROTE)' if APPLY else 'DONE (DRY RUN -- rerun with --apply to write)'))
