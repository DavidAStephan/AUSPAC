#!/usr/bin/env python3
"""Review row 1.0, live apply: a REALISED permanent commodity-price rise as the class arm.
 - mining.mod: AU_PCOM_L gains res_AU_PCOM_STEP, a level-step residual (zero on history and in every other use), so the observed price can
   move WITH its trend (gap zero) instead of following trend news at lambda; AU_PCM_F_L reads the lagged change of the observed level.
 - mining.m: the residual's zero history.
 - shock_defs.m, lr_probe.m: eps_tot_perm fires res_AU_PCOM_BAR AND res_AU_PCOM_STEP.
Usage: python3 apply_row_1_0.py <repo root>"""
import sys, os
root = sys.argv[1]
def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p, encoding='utf-8').read()
    for old, new, n in pairs:
        assert t.count(old) == n, f'{rel}: anchor count {t.count(old)} != {n}: {old[:80]}'
        t = t.replace(old, new)
    open(p, 'w', encoding='utf-8').write(t); print('edited', rel)
edit('auspac/blocks/mining.mod', [
 ('res_AU_PCOM\nres_AU_PCOM_BAR\n',
  'res_AU_PCOM\nres_AU_PCOM_STEP   // REVIEW ROW 1.0 (2026-11-10, register §1.-1168): a step of the OBSERVED price level; zero on history, fired with res_AU_PCOM_BAR for a REALISED permanent rise\nres_AU_PCOM_BAR\n', 1),
 ('  AU_PCOM_L = AU_PCOM_L(-1) + AU_DPCOM - au_lambda_pcom*(AU_PCOM_L(-1) - AU_PCOM_BAR(-1));',
  '  AU_PCOM_L = AU_PCOM_L(-1) + AU_DPCOM - au_lambda_pcom*(AU_PCOM_L(-1) - AU_PCOM_BAR(-1)) + res_AU_PCOM_STEP;   // REVIEW ROW 1.0: the level step', 1),
 ('             + au_beta_pcmf_com*100*AU_DPCOM(-1)\n',
  '             + au_beta_pcmf_com*100*(AU_PCOM_L(-1) - AU_PCOM_L(-2))   // REVIEW ROW 1.0: the observed level change. [superseded] 100*AU_DPCOM(-1), the same series on history\n', 1)])
# prices.mod's AU_PI_AU_TRAD (reporting only) is LEFT on 100*AU_DPCOM: prices.m's control R26-C4 asserts that text (A10L1 aborted on it).
edit('auspac/blocks/mining.m', [
 ("dbase.res_AU_CN = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_CN');",
  "dbase.res_AU_CN = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_CN');\ndbase.res_AU_PCOM_STEP = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_PCOM_STEP');   % REVIEW ROW 1.0: zero on history", 1)])
edit('auspac/parity/shock_defs.m', [
 ("        {'res_AU_PCOM_BAR'}, 'lr_AU_PCOM_L', NaN, ...",
  "        {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'}, 'lr_AU_PCOM_L', NaN, ...   % REVIEW ROW 1.0 (register §1.-1168): a REALISED rise -- the trend AND the observed level step together. [superseded] the trend alone (news)", 1)])
edit('auspac/probes/lr_probe.m', [
 ("A = addA(A, 'eps_tot_perm', 'LR5', {'res_AU_PCOM_BAR'}, 'res', log(1.10), NaN, 'commodity-price TREND +10 % PERMANENT (ROW LD1: REPORT rows only, no wall)');",
  "A = addA(A, 'eps_tot_perm', 'LR5', {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'}, 'res', log(1.10), NaN, 'commodity price +10 % PERMANENT, REALISED: trend and observed level (ROW LD1: REPORT rows only, no wall; review row 1.0)');", 1)])
