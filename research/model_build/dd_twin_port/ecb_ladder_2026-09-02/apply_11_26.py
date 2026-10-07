#!/usr/bin/env python3
"""apply_11_26.py -- ROW 11.26 under PRINCIPAL RULING R63 (§1.-443, reopening §1.-200(5)): the wage block's productivity basis becomes
production's LABOUR-AUGMENTING trend, not trend output per worker.

Production (read-only): dln_prod = dln_lambdaN (au_pac.mod:2676), read by rw_gap (:3192), dln_ulc (:2679) and pi_w's (1-lambda_w)*dln_prod.
Auspac today:  AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L = gamma + AU_EFF_L + (AU_LSUP_L - AU_NSUP_L) + CES(log AU_K - AU_ELS_L)   [supply.mod]
             i.e. labour-augmenting efficiency x hours per head PLUS CAPITAL DEEPENING. Under a permanent terms-of-trade gain the capital
             term rises (+0.54 %), the wage block counts it as productivity, and the real product wage falls back where production's holds
             (+1.31 % @Q190) -- the measured cause of row 11.25's last wall (§1.-442).
Auspac after:  AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L    (NEW named identity, supply.mod; efficiency x hours per head, NO capital term)
             read in place of AU_PROD_TR by AU_RW_L, the wage Phillips curve's au_w_prod_sr*diff(.), the wage O-target, and AU_PIW_GAP.
  - Units: all three trend levels are LOG levels (fraction class), as AU_PROD_TR is; no bridge changes.
  - At a balanced growth path the CES term is constant, so d(AU_PROD_LAB) = d(AU_PROD_TR) there: the BGP rates are unchanged by construction;
    in history they differ by capital deepening only, absorbed by each target's estimated constant and residual.
  - AU_PROD_TR stays, as trend output per head (reporting; W3d3's factor print). It gains no new reader.
Guards repointed in the same edit: parity/tot_parking.m WALL T6 (the real product wage vs the productivity object the model IMPOSES) and the PF
gate's W3d3 factor print. Usage: python3 apply_11_26.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); J = lambda *p: os.path.join(R, 'auspac', *p)
EDITS = {
 J('blocks', 'supply.mod'): [
  ("AU_YSTAR_L\nAU_PROD_TR\nAU_U_GAP\nAU_U\n",
   "AU_YSTAR_L\nAU_PROD_TR\nAU_PROD_LAB   // ROW 11.26 (R63): production's labour-augmenting productivity trend (dln_lambdaN analogue), per head\nAU_U_GAP\nAU_U\n"),
  ("  [name='AU_PROD_TR']\n  AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L;\n",
   "  [name='AU_PROD_TR']\n  AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L;\n\n"
   "  // ⭐ ROW 11.26 (2026-09-15, principal ruling R63, §1.-443): production's dln_prod = dln_lambdaN (au_pac.mod:2676) is LABOUR-AUGMENTING\n"
   "  // technology. AU_PROD_TR above adds CAPITAL DEEPENING through the CES; this object keeps efficiency x hours per head and nothing else,\n"
   "  // and is what the wage block reads. Log levels, fraction class; at a BGP its growth equals AU_PROD_TR's (the CES term is constant).\n"
   "  [name='AU_PROD_LAB']\n  AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L;\n"),
 ],
 J('blocks', 'supply.m'): [
  ("     'AU_PROD_TR', 'AU_U_GAP', 'AU_U', 'AU_HD_GAP', ...",
   "     'AU_PROD_TR', 'AU_PROD_LAB', 'AU_U_GAP', 'AU_U', 'AU_HD_GAP', ...   % ROW 11.26: RULE 15, the name in the list in the same edit"),
  ("cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ...",
   "% ⭐ ROW 11.26 (R63): AU_PROD_LAB's HISTORY, from the three trend levels already in dbase, asserted against its own identity.\n"
   "dbase.AU_PROD_LAB = dseries(dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data, dbase.dates(1), 'AU_PROD_LAB');\n"
   "assert(sum(isfinite(dbase.AU_PROD_LAB.data)) > 40, 'supply ROW 11.26: AU_PROD_LAB history empty');\n"
   "cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ..."),
 ],
 J('blocks', 'wages.mod'): [
  ("AU_DPCOM\nAU_PROD_TR\nAU_PIBAR\n", "AU_DPCOM\nAU_PROD_LAB   // ROW 11.26 (R63): [superseded] AU_PROD_TR, trend output per head incl. capital deepening\nAU_PIBAR\n"),
  ("  + au_w_prod_sr*diff(AU_PROD_TR)\n", "  + au_w_prod_sr*diff(AU_PROD_LAB)   // ROW 11.26: production's (1-lambda_w)*dln_prod on the LABOUR-AUGMENTING trend\n"),
  ("  AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_TR - au_wage_tar_const;",
   "  AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const;   // ROW 11.26: production's ln_rw_level nets dln_lambdaN, not capital deepening"),
  ("au_w_prod_tr*AU_PROD_TR(-1) + res_AU_W_O;", "au_w_prod_tr*AU_PROD_LAB(-1) + res_AU_W_O;   // ROW 11.26"),
 ],
 J('blocks', 'wages.m'): [
  ("isfinite(dbase.AU_PROD_TR.data) ...", "isfinite(dbase.AU_PROD_LAB.data) ...   % ROW 11.26"),
  ("dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_TR.data",
   "dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_LAB.data"),
  ("<- (1-lambda_w) on diff(AU_PROD_TR) = dln_prod (the TREND)\\n'", "<- (1-lambda_w) on diff(AU_PROD_LAB) = dln_prod (ROW 11.26: labour-augmenting trend)\\n'"),
  ("fprintf(fid, '\\nAU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_TR - au_wage_tar_const",
   "fprintf(fid, '\\nAU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const"),
 ],
 J('blocks', 'prices.mod'): [
  ("AU_W\nAU_PROD_TR\nAU_RKB_GAP\n", "AU_W\nAU_PROD_LAB   // ROW 11.26 (R63): [superseded] AU_PROD_TR\nAU_RKB_GAP\n"),
  ("  AU_PIW_tmp = 100*(diff(log(AU_W)) - diff(AU_PROD_TR)) - AU_PIBAR + res_AU_PIW_GAP;",
   "  AU_PIW_tmp = 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - AU_PIBAR + res_AU_PIW_GAP;   // ROW 11.26: production's dln_ulc nets dln_lambdaN"),
 ],
 J('blocks', 'prices.m'): [
  ("isfinite(dbase.AU_PROD_TR.data) ...", "isfinite(dbase.AU_PROD_LAB.data) ...   % ROW 11.26"),
 ],
 J('parity', 'tot_parking.m'): [
  ("d_ptr  = sim1.AU_PROD_TR(rs).data - sim0.AU_PROD_TR(rs).data;",
   "% ROW 11.26 (R63): the imposed productivity object is now AU_PROD_LAB (labour-augmenting, production's dln_lambdaN); the wall reads it.\n"
   "d_ptr  = sim1.AU_PROD_LAB(rs).data - sim0.AU_PROD_LAB(rs).data;"),
  ("frep('        dlog P_VA %.6f - dAU_PROD_TR %.6f = %.3e (wall 5e-3) : %s\\n', ...",
   "frep('        dlog P_VA %.6f - dAU_PROD_LAB %.6f = %.3e (wall 5e-3) : %s\\n', ..."),
 ],
 J('gates', 'pf_gates_auspac.m'): [
  ("iPT = find(strcmp(M_.endo_names, 'AU_PROD_TR'), 1);", "iPT = find(strcmp(M_.endo_names, 'AU_PROD_LAB'), 1);   % ROW 11.26: the wage block's productivity object"),
  ("    w3d3(end+1) = struct('nm', 'd(dAU_PROD_TR)', 'v', dp);", "    w3d3(end+1) = struct('nm', 'd(dAU_PROD_LAB)', 'v', dp);"),
 ],
}
n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s: anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if A.apply: open(path, 'w', encoding='utf-8').write(s)
print('%s %d' % ('APPLIED' if A.apply else 'DRY RUN', n))
