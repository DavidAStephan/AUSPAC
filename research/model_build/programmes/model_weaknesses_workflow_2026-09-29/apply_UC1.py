#!/usr/bin/env python3
"""apply_UC1.py -- ROW UC1 (MW4.1, R151 + R152, PREREG_UC1.md, register §1.-704): the user cost's capital-gains smoothing speed
au_rho_cg 0.85 -> 0.975, ECB-MC's coded smoother (WP3119 code appendix, DE_HGPDR, PDF p.70), a CLASS CALIBRATION of a speed the AU
data do not identify (evidence/mw2/mw21_rho_cg_profile.txt). The long-run weight au_rkb_cgk = (1 - ar)(1 - delta_k) is unchanged.
  A blocks/financial.m   : the provenance comment; r24c_rho (production's value) -> r24c_rho_prod; a new line sets r24c_rho = 0.975 with its source.
  B blocks/financial.m   : the C7 provenance assert reads r24c_rho_prod; a new assert pins r24c_rho to the R152 value.
  C blocks/financial.m   : the block report's provenance label for au_rho_cg.
  D blocks/financial.mod : the declaration comment and the placeholder comment say what sets the value now.
Every anchor asserted exactly once; a sentinel refuses a second run; E0 and the Check T phrase scan run before any write.
Usage: apply_UC1.py [--root <dd_twin dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
SENT = 'ROW UC1'
F = {'m': root / 'blocks' / 'financial.m', 'mod': root / 'blocks' / 'financial.mod'}
T = {k: p.read_text() for k, p in F.items()}
if any(SENT in t for t in T.values()): sys.exit('apply_UC1: REFUSED -- sentinel present (already applied)')
E = {
 'm': [
  ("% later asserts r24c_rho == pprod('rho_cg') once PJf exists.\n",
   "% later asserts r24c_rho_prod == pprod('rho_cg') once PJf exists (ROW UC1: r24c_rho itself is now the R152 class value).\n"),
  ("r24c_rho   = h24c_tp0('rho_cg');      % au_pac.mod:1236, CALIBRATED-DISCLOSED\n",
   "r24c_rho_prod = h24c_tp0('rho_cg');   % au_pac.mod:1236, production's CALIBRATED-DISCLOSED value, kept for the C7 provenance assert\n"
   "r24c_rho   = 0.975;                   % ROW UC1 (MW4.1, R151 + R152, register 1.-704): ECB-MC's coded smoother (WP3119 code appendix,\n"
   "                                      % DE_HGPDR, PDF p.70), a CLASS CALIBRATION -- the AU data do not identify rho_cg (research/\n"
   "                                      % model_weaknesses_workflow_2026-09-29/evidence/mw2/mw21_rho_cg_profile.txt). Production's 0.85\n"
   "                                      % made a one-quarter VA-price move swing non-mining investment -1.4 %/+1.7 % (register 1.-513).\n"),
  ("fprintf(fid, '  %-16s = %+.10f   <- READ (CALIBRATED-DISCLOSED in production, au_pac.mod:1236)\\n', 'au_rho_cg', pval('au_rho_cg'));\n",
   "fprintf(fid, '  %-16s = %+.10f   <- CALIBRATED (ROW UC1, R152: ECB-MC class value, WP3119 p.70; AU data do not identify it; production''s %.2f)\\n', 'au_rho_cg', pval('au_rho_cg'), r24c_rho_prod);\n"),
  ("assert(r24c_rho == pprod('rho_cg'), 'ROW 2.4c (C7): the history''s rho_cg is not production''s');\n",
   "assert(r24c_rho_prod == pprod('rho_cg'), 'ROW 2.4c (C7): the value read as production''s rho_cg is not production''s');\n"
   "assert(r24c_rho == 0.975, 'ROW UC1 (R152): rho_cg is not the class value 0.975');\n"),
 ],
 'mod': [
  ("// ---- LADDER ROW 2.4c: au_rho_cg = rho_cg READ (CALIBRATED-DISCLOSED in production, au_pac.mod:1236);\n",
   "// ---- LADDER ROW 2.4c: au_rho_cg = rho_cg, SET in financial.m (ROW UC1, R152: ECB-MC's class value 0.975; production's 0.85, au_pac.mod:1236);\n"),
  ("au_rho_cg    = 0.85;      // placeholder; SET by financial.m from pprod('rho_cg') and asserted ==\n",
   "au_rho_cg    = 0.85;      // placeholder; SET by financial.m to 0.975 (ROW UC1, R152: ECB-MC's class calibration; production's 0.85 kept for provenance)\n"),
 ],
}
for k, ed in E.items():
    for old, new in ed:
        n = T[k].count(old)
        if n != 1: sys.exit(f'apply_UC1: REFUSED -- anchor found {n}x in {F[k].name}: {old[:80]!r}')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for ed in E.values():
    for _, new in ed:
        if BAD.search(new): sys.exit('apply_UC1: REFUSED -- a new line carries a Check T claim phrase')
print('apply_UC1: E0 PASS -- 4 + 2 anchors found exactly once; no Check T phrase in the new text')
if dry: sys.exit(0)
for k, ed in E.items():
    for old, new in ed: T[k] = T[k].replace(old, new, 1)
    F[k].write_text(T[k])
print('apply_UC1: applied to ' + ', '.join(str(p) for p in F.values()))
