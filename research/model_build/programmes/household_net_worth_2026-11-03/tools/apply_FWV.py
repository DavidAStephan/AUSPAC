#!/usr/bin/env python3
"""apply_FWV.py --root <tree> [--live] -- ROW FWV (the principal 2026-11-03: "try the financial wealth calibration"): household financial wealth revalued
on yield CHANGES, the ECB-MC form (DE_HH_FWN = DE_HH_FWN(-1)*(0.593 + 0.0666*Y10(-1)/Y10 + 0.1622*CB(-1)/CB + 0.1782*COE(-1)/COE) + B9N), in gap form:
  dlog P_j = -dY_j / Y_j, so the FW law gains  au_fw_ve*d(AU_I_COE_GAP) + au_fw_vb*d(AU_I10Y_GAP)  and the short-rate LEVEL leg (au_alpha_fw_i -0.675) goes to 0.
CALIBRATED (neither form is identified on AU data, §1.-1124), every input sourced:
  market-valued weights of household financial assets: ABS 5232 T35 (last 4 q) shares 0.1950, super 0.5165, securities 0.0008; super's allocation APRA
  (March 2025, via ASFA's July 2025 statistics): listed equities 0.54, fixed income 0.18 -> equity w_e = 0.1950 + 0.5165*0.54 = 0.47391,
  bonds w_b = 0.0008 + 0.5165*0.18 = 0.09377 (deposits, cash, property and other do not revalue, ECB-MC's constant share);
  yield levels (%/q, the gaps' unit, so the ratio is a fraction with no /100): 10-year = the model's steady-state rate au_i_ss 1.0491; cost of equity =
  au_i_ss + the RBA's long-run equity risk premium ~4 % p.a. (RBA Bulletin June 2019) = 2.0491.
  au_fw_ve = -0.47391/2.0491 = -0.23128; au_fw_vb = -0.09377/1.0491 = -0.08938. Contemporaneous changes, ECB-MC's timing (Y(-1)/Y)."""
import sys, pathlib
C = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]); A = C / 'auspac' / 'blocks'
assert (C / '.git').is_dir() and ('scratchpad' in str(C) or '--live' in sys.argv), 'apply_FWV: a scratchpad clone, or --live'
VE, VB = -0.23128, -0.08938
def edit(p, pairs):
    s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, f'apply_FWV: anchor found {s.count(a)} times in {p.name}: {a[:70]!r}'
        s = s.replace(a, b)
    p.write_text(s, encoding='utf-8')
edit(A / 'fiscal.mod', [
  ('\nAU_I10Y_GAP\n', '\nAU_I10Y_GAP\nAU_I_COE_GAP   // ROW FWV: the cost of equity (financial block), read by the FW revaluation\n'),
  ('au_kappa_nfa au_kappa_nwy', 'au_kappa_nfa au_kappa_nwy au_fw_ve au_fw_vb'),
  ('au_kappa_nwy = 0;', 'au_kappa_nwy = 0; au_fw_ve = 0; au_fw_vb = 0;'),
  ("""                 + au_alpha_fw_i*(AU_I_GAP(-1)/100)
""", """                 + au_alpha_fw_i*(AU_I_GAP(-1)/100)
                 + au_fw_ve*(AU_I_COE_GAP - AU_I_COE_GAP(-1)) + au_fw_vb*(AU_I10Y_GAP - AU_I10Y_GAP(-1))   // ROW FWV: ECB-MC revaluation on yield changes, both in %/q over levels in %/q
""")])
f = A / 'fiscal.m'
s = f.read_text(encoding='utf-8')
setnw = "set_param_value('au_kappa_debt', 0.2016);"
assert s.count(setnw) == 1, 'apply_FWV: row NW not on this tree'
edit(f, [
  ("assert(~isempty(f7t0) && f7t1 > f7t0 + 8, 'fiscal STEP F: no usable window for the household chain');\n",
   "assert(~isempty(f7t0) && f7t1 > f7t0 + 8, 'fiscal STEP F: no usable window for the household chain');\n"
   "E2.AU_I_COE_GAP = dbase.AU_I_COE_GAP.data; E2.AU_I_COE_GAP(~isfinite(E2.AU_I_COE_GAP)) = 0;   % ROW FWV: read AFTER the window (it does not move it), gaps outside the data at 0\n"),
  (setnw, setnw + f"\nset_param_value('au_alpha_fw_i', 0); set_param_value('au_fw_ve', {VE}); set_param_value('au_fw_vb', {VB});   % ROW FWV: the ECB-MC revaluation, calibrated (apply_FWV.py)"),
  ("""            + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100);""",
   """            + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100) ...
            + pval('au_fw_ve')*(E2.AU_I_COE_GAP(t) - E2.AU_I_COE_GAP(t-1)) + pval('au_fw_vb')*(E2.AU_I10Y_GAP(t) - E2.AU_I10Y_GAP(t-1));   % ROW FWV"""),
  ("""    m1a_rf(t) = fws(t) - ((1-pval('au_theta_fw'))*fws(t-1) + pval('au_s_fw')*shg(t-1) + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100));""",
   """    m1a_rf(t) = fws(t) - ((1-pval('au_theta_fw'))*fws(t-1) + pval('au_s_fw')*shg(t-1) + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100) ...
                + pval('au_fw_ve')*(E2.AU_I_COE_GAP(t) - E2.AU_I_COE_GAP(t-1)) + pval('au_fw_vb')*(E2.AU_I10Y_GAP(t) - E2.AU_I10Y_GAP(t-1)));   % ROW FWV""")])
print('apply_FWV: ok')
