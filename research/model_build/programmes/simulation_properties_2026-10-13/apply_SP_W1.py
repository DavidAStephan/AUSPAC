#!/usr/bin/env python3
"""apply_SP_W1.py -- ROW SP.W1 (R276, PREREG_SP_W1.md; register §1.-909): the wage lag CALIBRATED at 0.14 and a consumer-price indexation leg
gamma_w * (pi_CPI(-1) - pibar)/100 (FR-BDF 2026 beta1 0.25, ECB-BASE 0.14), gamma re-estimated each pilot (OLS, lambda held, ex-2020/21; adopted iff
positive and |t| >= 1.96, else 0.14). Dynamic homogeneity kept: au_w_anchor = 1 - lambda - gamma. Usage: apply_SP_W1.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_W1: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
B, M = 'blocks/wages.mod', 'blocks/wages.m'
assert 'ROW SP.W1' not in (root / B).read_text(encoding='utf-8'), 'apply_SP_W1: sentinel present'
rep(B, "AU_PIBAR\nAU_IB_M\nAU_DLN_KM\n", "AU_PIBAR\nAU_PQ      // ROW SP.W1 (R276): the CPI, read by the indexation leg\nAU_IB_M\nAU_DLN_KM\n")
rep(B, "au_w_anchor\nau_w_rw_gap\n", "au_w_anchor\nau_w_index   // ROW SP.W1 (R276): consumer-price indexation\nau_w_rw_gap\n")
rep(B, "au_w_anchor  = 0.5021;\n", "au_w_anchor  = 0.5021;\nau_w_index   = 0;\n")
rep(B, "  + au_w_anchor*AU_PIBAR/100\n",
       "  + au_w_anchor*AU_PIBAR/100\n"
       "  + au_w_index*diff(log(AU_PQ(-1)))   // ⭐ ROW SP.W1 (R276, §1.-909): CPI indexation gamma*(pi_CPI(-1))/100 with au_w_anchor = 1-lambda-gamma (homogeneity)\n")
rep(M, "port_ok = true;\nfor fn = fieldnames(port_w)', port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12; end",
       "% ⭐ ROW SP.W1 (R276, register §1.-909): lambda_w CALIBRATED at 0.14 (the ex-2020/21 OLS above is printed, not used) and a CPI-indexation leg\n"
       "% gamma_w*(pi_CPI(-1) - pibar)/100, re-estimated here every pilot by OLS in the same frame with lambda held (ex-2020Q1-2021Q4); adopted iff\n"
       "% positive and |t| >= 1.96, else ECB-BASE's 0.14. Homogeneity: au_w_anchor = 1 - lambda - gamma; au_w_prod_sr = 1 - lambda.\n"
       "lam_c = 0.14;\n"
       "xI = (100*(log(dbase.AU_PQ(rangeOLS-1).data) - log(dbase.AU_PQ(rangeOLS-2).data)) - dbase.AU_PIBAR(rangeOLS).data)/100;\n"
       "yI = dlw(rangeOLS) - nomW(rangeOLS) - impW - lam_c*(dlw(rangeOLS-1) - nomW(rangeOLS));\n"
       "kI = isfinite(yI) & isfinite(xI) & ~covW(:);\n"
       "gI = xI(kI) \\ yI(kI); eI = yI(kI) - xI(kI)*gI; tI = gI / sqrt(((eI'*eI)/(nnz(kI) - 1))/(xI(kI)'*xI(kI)));\n"
       "if gI > 0 && abs(tI) >= 1.96, gam_w = gI; gTag = sprintf('ESTIMATED (ROW SP.W1, R276: OLS with lambda 0.14 held, ex-2020Q1-2021Q4, t %.2f, T %d)', tI, nnz(kI));\n"
       "else, gam_w = 0.14; gTag = sprintf('CALIBRATED at ECB-BASE''s 0.14 (ROW SP.W1, R276: the OLS %+.4f, t %.2f, is not adopted)', gI, tI); end\n"
       "port_w.au_w_pac_L1 = lam_c; port_w.au_w_anchor = 1 - lam_c - gam_w; port_w.au_w_prod_sr = 1 - lam_c; port_w.au_w_index = gam_w;\n"
       "for fn = {'au_w_pac_L1', 'au_w_anchor', 'au_w_prod_sr', 'au_w_index'}, set_param_value(fn{1}, port_w.(fn{1})); end\n"
       "wTag = sprintf('CALIBRATED 0.14 (ROW SP.W1, R276; the ex-2020Q1-2021Q4 OLS %+.4f, t %.2f; full-sample %+.4f, t %.2f)', bW, tW, bWf, tWf);\n"
       "port_ok = true;\nfor fn = fieldnames(port_w)', port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12; end")
rep(M, "fprintf(fid, '  %-24s = %+.10f   <- derived: 1 - au_w_pac_L1 (dynamic homogeneity, gamma_w = 0) on AU_PIBAR/100  [%%/q -> fraction]\\n', 'au_w_anchor', pval('au_w_anchor'));",
       "fprintf(fid, '  %-24s = %+.10f   <- derived: 1 - au_w_pac_L1 - au_w_index (dynamic homogeneity) on AU_PIBAR/100  [%%/q -> fraction]\\n', 'au_w_anchor', pval('au_w_anchor'));\n"
       "fprintf(fid, '  %-24s = %+.10f   <- %s, on diff(log(AU_PQ(-1))) = pi_CPI(-1)/100 (FR-BDF 0.25, ECB-BASE 0.14)\\n', 'au_w_index', pval('au_w_index'), gTag);")
if DRY: print('apply_SP_W1: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_W1: edited', root / rel)
