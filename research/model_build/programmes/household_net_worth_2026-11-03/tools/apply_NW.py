#!/usr/bin/env python3
"""apply_NW.py --root <clone> -- ROW NW (principal 2026-11-03: "do the net worth built from ABS data like ECB-Base").
The consumption target's wealth leg becomes ECB-BASE household wealth (WP 2315 eqs 59-61: gross housing wealth + financial assets - liabilities) as a ratio
to disposable income, the homogeneous form of ECB-BASE eq 5 (propensities sum to one):
  law     AU_WEALTH_GAP = s_g*(AU_PH_GAP(-1) - AU_YH_DIS_REP(-1)) + s_f*AU_FWSTOCK_GAP(-1) - s_l*AU_D2Y_GAP(-1) + res_AU_WEALTH
          shares of ABS 5232 T35 household wealth, last 4 quarters: s_g 0.6887 s_f 0.5129 s_l 0.2016 (sum 1); no smoother (rho 0), no flow leg (kappa_ihq 0)
  history ABS 5232 T35 + 5206 (build_household_nw_q.py -> data/household_nw_q.csv, nw_gap) replaces RBA E2's wealth_gap; residual = data minus the law
  weight  au_c_w 0.100: the Tier 0 estimate in the model's own form (evidence/nw_est.txt, t 0.74: NOT identified, calibrated at the estimate, disclosed);
          beta_cp offset keeps the G7 reference sum (beta_cp is not in the live target since SP.E), the row CW pattern.
fiscal.mod gains one parameter, au_kappa_nwy (default 0 = the record law), the housing leg's income denominator. Run on a CLONE only."""
import sys, shutil, subprocess, pathlib
C = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]); A = C / 'auspac' / 'blocks'; HERE = pathlib.Path(__file__).resolve().parent
assert (C / '.git').is_dir() and ('scratchpad' in str(C) or '--live' in sys.argv), 'apply_NW: --root must be a scratchpad clone, or pass --live (a landing)'
SG, SF, SL, AW = 0.6887, 0.5129, 0.2016, 0.100
def edit(p, pairs):
    s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, f'apply_NW: anchor found {s.count(a)} times in {p.name}: {a[:70]!r}'
        s = s.replace(a, b)
    p.write_text(s, encoding='utf-8')
# 1. data
shutil.copy(HERE / 'build_household_nw_q.py', C / 'data' / 'build_household_nw_q.py')
r = subprocess.run([sys.executable, str(C / 'data' / 'build_household_nw_q.py'), '--root', str(C)], capture_output=True, text=True)
assert 'HOUSEHOLD NW: DONE' in r.stdout, r.stdout + r.stderr
# 2. fiscal.mod: the law and the parameter
edit(A / 'fiscal.mod', [
  ('au_rho_wlth au_kappa_ph au_kappa_ihq au_kappa_debt au_kappa_fw au_kappa_nfa', 'au_rho_wlth au_kappa_ph au_kappa_ihq au_kappa_debt au_kappa_fw au_kappa_nfa au_kappa_nwy'),
  ('au_kappa_fw = 0.5; au_kappa_nfa = 0.0;', 'au_kappa_fw = 0.5; au_kappa_nfa = 0.0; au_kappa_nwy = 0;   // ROW NW: the housing leg over income; 0 = the record law, set in fiscal.m'),
  ("""                                   + au_kappa_ihq*(log(AU_IH(-1)) - AU_IH_O(-1))
""", """                                   + au_kappa_ihq*(log(AU_IH(-1)) - AU_IH_O(-1))
                                   - au_kappa_nwy*AU_YH_DIS_REP(-1)   // ROW NW: gross housing wealth as a ratio to disposable income (ECB-BASE eq 59, homogeneous eq 5)
"""),
  ('REPORTING-ONLY -- AU_YH_DIS_REP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).',
   '[superseded by rows CT and NW] AU_YH_DIS_REP is read by the consumption target (AU_YH_RATIO, row CT, R404) and by the wealth law (row NW).')])
# 3. fiscal.m: weights after the port, the ABS history, both law replicas
f = A / 'fiscal.m'
port = "assert(f7worst < 1e-12, 'fiscal STEP F: port failed, worst |diff| %.3e on %s', f7worst, f7worstname);\n"
edit(f, [
  (port, port + f"set_param_value('au_rho_wlth', 0); set_param_value('au_kappa_ph', {SG}); set_param_value('au_kappa_ihq', 0); set_param_value('au_kappa_nwy', {SG}); "
               f"set_param_value('au_kappa_fw', {SF}); set_param_value('au_kappa_debt', {SL});   % ROW NW: ECB-BASE household wealth, ABS 5232 T35 shares (last 4 q)\n"),
  ("""             + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) ...   % STEP G3: the x100 removed
             - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1));""",
   """             + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) ...   % STEP G3: the x100 removed
             - pval('au_kappa_nwy')*yhd(t-1) ...   % ROW NW
             - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1));"""),
  ("m1a_d = struct('d2y', m1a_c('d2y_gap'), 'dsr', m1a_c('dsr_gap'), 'fw', m1a_c('fw_gap'), 'wlt', m1a_c('wealth_gap'));\n",
   "m1a_d = struct('d2y', m1a_c('d2y_gap'), 'dsr', m1a_c('dsr_gap'), 'fw', m1a_c('fw_gap'), 'wlt', m1a_c('wealth_gap'));\n"
   "% ROW NW: the wealth gap is ECB-BASE household wealth over disposable income from ABS 5232 T35 + 5206 (data/household_nw_q.csv), replacing RBA E2's\n"
   "nw_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'household_nw_q.csv'), 'TextType', 'string'), 'household_nw_q.csv');\n"
   "nw_k = str2double(extractBefore(nw_T.date, 'Q'))*4 + str2double(extractAfter(nw_T.date, 'Q')) - 1;\n"
   "m1a_d.wlt = arrayfun(@(k) h2a_pick(nw_T.nw_gap, nw_k, k), m1a_kr);\n"),
  ("""                + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1)));""",
   """                + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) - pval('au_kappa_nwy')*yhd(t-1) - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1)));   % ROW NW""")])
# 4. consumption.m: the weight
edit(A / 'consumption.m', [("""for k = 1:size(g7map,1)
    port.(g7map{k,2}) = pprod(g7map{k,1});
end
""", """for k = 1:size(g7map,1)
    port.(g7map{k,2}) = pprod(g7map{k,1});
end
port.au_c_w = """ + str(AW) + """;   % ROW NW: the Tier 0 estimate on ABS household wealth, the model's own form (t 0.74, not identified; calibrated at the estimate)
port.beta_cp = port.beta_cp + pprod('a_c_w') - port.au_c_w;   % keeps the G7 reference sum; beta_cp is not in the live target (SP.E)
""")])
print('apply_NW: ok')
