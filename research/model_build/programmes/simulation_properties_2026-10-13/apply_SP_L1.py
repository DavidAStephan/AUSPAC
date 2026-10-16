#!/usr/bin/env python3
"""apply_SP_L1.py -- ROW SP.L1 (R259/R261, PREREG_SP_L0.md Addenda C-D; register §1.-877): the dwelling host's speeds take their Australian
PAC-consistent estimates, EC 0.05 (95 % interval 0.020..0.080; the ported b0_ih 0.5397 rejected, LR 236) and L1 0.20 (set 0.05..0.30; 0.5665 rejected)
-- FR-BDF 2026 0.11 / 0.19, ECB-BASE 0.096; the accelerator au_ih_ygap_sr stays at the ported 0.218, now labelled CALIBRATED (R261: the AU OLS 2.24 is
mostly the mechanical part, the dwelling-free 2SLS is wrong-signed). model/pf_termpe.m's derived prose follows (Check MF S5: AU_IH becomes the slowest
MCE host). Usage: apply_SP_L1.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_L1: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
M, T = 'blocks/dwelling.m', 'model/pf_termpe.m'
assert 'ROW SP.L1' not in (root / M).read_text(encoding='utf-8'), 'apply_SP_L1: sentinel present'
rep(M, "set_param_value('au_ecm_pac_ih', pprod('b0_ih'));\nset_param_value('au_ih_pac_L1',  L1h_live);   % ROW E1-ih (register 1.-601)",
       "set_param_value('au_ecm_pac_ih', 0.05);   % ⭐ ROW SP.L1 (R259, §1.-877): ESTIMATED, PAC-consistent profile (interval 0.020..0.080; b0_ih 0.5397 rejected, LR 236)\n"
       "set_param_value('au_ih_pac_L1',  0.20);   % ⭐ ROW SP.L1 (R259): ESTIMATED jointly (set 0.05..0.30; the E1-ih value 0.5665 rejected)")
rep(M, "port_ok = abs(pval('au_ecm_pac_ih') - pprod('b0_ih')) < 1e-12 && abs(pval('au_ih_pac_L1') - L1h_live) < 1e-12",
       "port_ok = abs(pval('au_ecm_pac_ih') - 0.05) < 1e-12 && abs(pval('au_ih_pac_L1') - 0.20) < 1e-12")
rep(M, "fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P61 under R3) ====\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   <- b0_ih\\n', 'au_ecm_pac_ih', pval('au_ecm_pac_ih'));\n"
       "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ih_pac_L1', pval('au_ih_pac_L1'), L1h_tag);   % ROW E1-ih (register 1.-601)\n"
       "fprintf(fid, '  %-24s = %+.10f   <- b3_ih on diff(AU_Y_GAP) (aggregate gap change, fraction)\\n', 'au_ih_ygap_sr', pval('au_ih_ygap_sr'));\n",
       "fprintf(fid, '=== estimated (ROW SP.L1, R259 -- PAC-consistent concentrated NLS, h re-minted per grid point, ex-2020/21; grid optimum) ===\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   (95%% LR interval 0.020..0.080; production b0_ih 0.5397 rejected, LR 236)\\n', 'au_ecm_pac_ih', pval('au_ecm_pac_ih'));\n"
       "fprintf(fid, '  %-24s = %+.10f   (95%% LR set 0.05..0.30; the E1-ih value 0.5665 rejected; superseded E1-ih tag: %s)\\n', 'au_ih_pac_L1', pval('au_ih_pac_L1'), L1h_tag);\n"
       "fprintf(fid, '=== CALIBRATED (ROW SP.L1, R261) ===\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   <- b3_ih on diff(AU_Y_GAP), the ported value KEPT (R261): AU OLS 2.24 is mostly the mechanical part\\n', 'au_ih_ygap_sr', pval('au_ih_ygap_sr'));\n"
       "fprintf(fid, '                              (dwellings are inside GDP; predicted bias +1.52); dwelling-free 2SLS -4.45 (t -3.23) wrong-signed ex-2020/21,\\n');\n"
       "fprintf(fid, '                              -0.82 (t -1.44) full sample; ECB-BASE 0.227, FR-BDF 0.49 (SP.L1, evidence/sp_l/sp_l1_simul.txt)\\n');\n"
       "fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P61 under R3) ====\\n');\n")
rep(M, "fprintf(fid, '  au_ecm_pac_ih native %+.10f   ported %+.10f   ratio %.2fx\\n',", "fprintf(fid, '  au_ecm_pac_ih native %+.10f   live %+.10f   ratio %.2fx\\n',")
rep(T, "DERIVED BAND [0.871, 7.471] quarters", "DERIVED BAND [0.962, 9.695] quarters")
rep(T, "% across the six MCE hosts at beta = 0.98 (fastest AU_IH, ec = 0.5397; slowest AU_IB_NM,\n% ec = 0.0700 [ROW SP.K6b (R250): was 0.0960]), so the slow end retains 2.445 % of a terminal error 40 quarters\n"
       "% earlier, and 15.64 % of it 20 quarters earlier; three of the six retain under 1 % at 20 quarters [ROW SP.D4 (R223/R224): was four -- consumption's EC 0.2006 -> 0.12].",
       "% across the six MCE hosts at beta = 0.98 (fastest AU_L_MKT, ec = 0.5034; slowest AU_IH,\n% ec = 0.0500 [ROW SP.L1 (R259): dwellings 0.5397 -> 0.05, from fastest to slowest; the slowest was AU_IB_NM at 0.0700]),\n"
       "% so the slow end retains 5.728 % of a terminal error 40 quarters\n"
       "% earlier, and 23.93 % of it 20 quarters earlier; two of the six retain under 1 % at 20 quarters [ROW SP.L1: was three -- dwellings left that set].")
rep(T, "% still carried into the middle of the window, and at [0.871, 7.471] q it does not.",
       "% still carried into the middle of the window, and at [0.962, 9.695] q it carries much less (the slowest host keeps\n% about a quarter of it 20 quarters back; ROW SP.L1 -- it was 15.64 % at the [0.871, 7.471] q band).")
if DRY: print('apply_SP_L1: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_L1: edited', root / rel)
