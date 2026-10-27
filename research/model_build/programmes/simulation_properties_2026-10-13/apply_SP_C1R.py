#!/usr/bin/env python3
"""apply_SP_C1R.py -- RULING R353 (principal, 2026-10-27, register §1.-1046; PREREG_SP_NK.md Addendum A/B): supply ROW SP.C1's hours-per-worker slope on the
output gap, which SP.KS's ABS-anchored capital stocks move from +0.0891 (t 1.96, on R89's bar) to +0.0913 (t 1.93), is CALIBRATED AT THE DATA's OWN POINT
ESTIMATE and disclosed when 1.90 <= t < 1.96 (and the retired 0.50 is still rejected); t >= 1.96 stays ESTIMATED; t < 1.90 (or a non-positive slope) still STOPS
for the principal -- R353 decided this case, not a looser rule. Usage: apply_SP_C1R.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_C1R: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
F = 'blocks/supply.m'
assert 'RULING R353' not in (root / F).read_text(encoding='utf-8'), 'apply_SP_C1R: sentinel present'
rep(F, "assert(abs(spc1_ta) >= 1.96 && spc1_a > 0, ['supply ROW SP.C1: the hours-per-worker slope on the output gap is %+.4f (t %.2f): not adoptable under R89. ' ...\n"
       "       'STOP for the principal (PREREG_SP_C1.md §1.2) -- the reference''s 0.50 is rejected (t -8.8) and must not return.'], spc1_a, spc1_ta);\n",
       "% ⚖ RULING R353 (principal, 2026-10-27, register §1.-1046): at 1.90 <= t < 1.96 the slope is CALIBRATED AT THE DATA's OWN POINT ESTIMATE and disclosed (SP.KS's\n"
       "% ABS-anchored capital stocks took it from +0.0891, t 1.96, to +0.0913, t 1.93); t >= 1.96 stays ESTIMATED; below 1.90, or a non-positive slope, still STOPS.\n"
       "spc1_cal = abs(spc1_ta) < 1.96;\n"
       "assert(spc1_a > 0 && abs(spc1_ta) >= 1.90 && abs((spc1_a - 0.5)/spc1_se(3)) >= 1.96, ['supply ROW SP.C1: the hours-per-worker slope on the output gap is %+.4f (t %.2f): not adoptable under R89, ' ...\n"
       "       'below R353''s calibration floor (t 1.90). STOP for the principal (PREREG_SP_C1.md §1.2) -- the reference''s 0.50 is rejected (t -8.8) and must not return.'], spc1_a, spc1_ta);\n"
       "if spc1_cal, fprintf('supply ROW SP.C1: R353 -- t %.2f < 1.96: au_alpha_h_y CALIBRATED at the data''s point estimate %+.4f (disclosed)\\n', spc1_ta, spc1_a); end\n")
rep(F, "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.C1, R89: OLS on the dd history ex-2020Q1-2021Q4, t %.2f; t vs the retired 0.50 %+.2f)\\n', 'au_alpha_h_y', pval('au_alpha_h_y'), spc1_ta, (spc1_a - 0.5)/spc1_se(3));\n",
       "if spc1_cal   % R353: the provenance tag says CALIBRATED when the t is below R89's bar\n"
       "    fprintf(fid, '  %-24s = %+.10f   <- CALIBRATED (R353, §1.-1046: the data''s own OLS point estimate on the dd history ex-2020Q1-2021Q4, t %.2f < 1.96; t vs the retired 0.50 %+.2f)\\n', 'au_alpha_h_y', pval('au_alpha_h_y'), spc1_ta, (spc1_a - 0.5)/spc1_se(3));\n"
       "else\n"
       "    fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.C1, R89: OLS on the dd history ex-2020Q1-2021Q4, t %.2f; t vs the retired 0.50 %+.2f)\\n', 'au_alpha_h_y', pval('au_alpha_h_y'), spc1_ta, (spc1_a - 0.5)/spc1_se(3));\n"
       "end\n")
rep(F, "fprintf('supply ROW SP.C1: hours per worker ESTIMATED ex-2020Q1-2021Q4: a %+.4f (t %.2f;",
       "spc1_lab = 'ESTIMATED'; if spc1_cal, spc1_lab = 'CALIBRATED (R353)'; end\nfprintf('supply ROW SP.C1: hours per worker %s ex-2020Q1-2021Q4: a %+.4f (t %.2f;")
rep(F, "        spc1_a, spc1_ta, (spc1_a - 0.5)/spc1_se(3), spc1_r, spc1_tr, pval('au_rho_h'), pval('au_lambda_h'), numel(spc1_y));",
       "        spc1_lab, spc1_a, spc1_ta, (spc1_a - 0.5)/spc1_se(3), spc1_r, spc1_tr, pval('au_rho_h'), pval('au_lambda_h'), numel(spc1_y));")
if DRY: print('apply_SP_C1R: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_C1R: edited', root / rel)
