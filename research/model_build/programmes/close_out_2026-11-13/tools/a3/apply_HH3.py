#!/usr/bin/env python3
"""apply_HH3.py --root <tree> -- ROW HH3, A PROTOTYPE for the DEV WORKSPACE (the household framework review; spec specs/a3/HH_STAGE3.md; the
principal, 2026-11-19: "transfers first then test the others"). NOT A LANDING FORM: the new states' history is zero, so it is for reads only.

It builds the household account and the three balance-sheet stocks of the design as model objects, and two switches, both OFF by default:
  au_hh3_on  the consumption target reads the three stocks (liquid assets net of debt, illiquid financial assets, housing) in place of the wealth gap
  au_hh_np   the target's income measure is non-property income (property income and the dwelling surplus out of it)
With both off the six new variables are REPORTING objects that nothing reads: the "accounting only" path, which must leave every response unchanged.

V2 (2026-11-20; v1 kept as apply_HH3_v1.py, its test in evidence/a3/hh/hh3/). Three errors of v1 found by its own long-run read:
  (a) the stocks' denominator read the inflation GAP (AU_PI_GAP, net of trend inflation) while the interest flows read nominal rates, so a
      permanent rise in trend inflation raised interest paid with no matching erosion of net debt: v1 failed fourteen super-neutrality rows
      (consumption -0.46 % at 50 years). V2 reads TOTAL inflation, diff(log(AU_PQ)), and the deposit rate in nominal form (gap + AU_PITAR_EFF).
  (b) v1 applied the 4-quarter pass-throughs 0.583 / 0.622 as PERMANENT levels; a stock's effective rate must reach the market rate in the long
      run (stock-flow consistency, imposed). V2 carries two effective rates, AU_HH_RL and AU_HH_RD, adjusting at ESTIMATED speeds (long run one
      imposed; stage-1 account, 1993-2024: liabilities on the standard variable mortgage rate 0.155 s.e. 0.023, deposits on the cash rate 0.121
      s.e. 0.026; freed, the long runs read 0.79 and 0.69 on 1993-2024, 0.98 and 0.63 on 2000-2024).
  (c) v1 eroded ILLIQUID assets by inflation as if they were nominal claims, so a fall in the price level (an appreciation) raised real wealth and
      turned consumption's response positive. V2 treats them as real assets (their value moves with prices; revaluation by the ECB-MC rate terms).
      Stated limit: the superannuation funds' own deposits and bonds are nominal; not split.
Stated approximation kept: interest on the stock's own deviation (i0 x dB) is not carried (the r = g approximation on the deviation).

New endogenous (all in deviation-ready form; the stocks are ratios to ANNUAL non-property income):
  AU_HH_YNP  log non-property income (after-tax labour income and transfers) relative to trend
  AU_HH_IFT  transactions in illiquid financial assets over quarterly income: employer contributions (a share of labour income) + imputed interest
  AU_HH_NLF  the flow into liquid assets net of debt over quarterly income: non-property income + dividends + the dwelling surplus + interest
             received - interest paid - consumption - household capital formation - contributions  (net lending = AU_HH_NLF + AU_HH_IFT)
  AU_HH_NLA  = AU_HH_NLA(-1)/(1+g) - NLA0*(nominal income growth) + AU_HH_NLF/4            no revaluation: deposits and loans are nominal
  AU_HH_IFA  = AU_HH_IFA(-1)/(1+g) + IFA0*(revaluation - nominal income growth) + AU_HH_IFT/4
  AU_HH_HA   = AU_HH_HA(-1)*(1-dep)/(1+g) + HA0*(real house-price growth - real income growth) + capital formation/4
Nominal income growth is real non-property income growth plus the inflation gap: inflation erodes net debt through the denominator.
Every share and stock ratio is a data moment of the stage-1 account (ABS 5206 Table 20, 5232 Tables 33 to 35, latest eight quarters / 2026Q2);
the two interest pass-throughs are ESTIMATED there (effective rates on the mortgage and cash rates, 4-quarter changes: 0.583 s.e. 0.033, 0.622 s.e.
0.061); CALIBRATED and to disclose: the contribution share 0.10 (the statutory rate; compensation is not split in Table 20), the housing
depreciation 0.002 a quarter, trend nominal growth 0.013 a quarter (the 2000-2019 mean), and the three propensities (spec section 3)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_HH3.py')
NEW = ['AU_HH_YNP', 'AU_HH_IFT', 'AU_HH_RL', 'AU_HH_RD', 'AU_HH_NLF', 'AU_HH_NLA', 'AU_HH_IFA', 'AU_HH_HA']
REFS = ['X_AU_HHNREF', 'X_AU_HHIREF', 'X_AU_HHHREF']
PAR = [('au_hh3_on', '0', 'ROW HH3 (prototype): 1 = the consumption target reads the three household stocks in place of the wealth gap'),
       ('au_hh_np', '0', 'ROW HH3: 1 = the target reads NON-PROPERTY income (property income and the dwelling surplus out of the income measure)'),
       ('au_hh_gn', '0.035', 'ROW HH3: propensity on liquid assets net of debt over annual income (CALIBRATED; the data reject 0.15, spec section 3)'),
       ('au_hh_gi', '0.035', 'ROW HH3: propensity on illiquid financial assets (CALIBRATED from the RBA state-panel elasticity 0.12 on equities, 0.01 on superannuation)'),
       ('au_hh_gh', '0.024', 'ROW HH3: propensity on housing (CALIBRATED: the RBA state-panel elasticity 0.16 over housing at 6.7 times income)'),
       ('au_hh_sc', '1.083', 'ROW HH3: consumption over non-property income (data share, latest eight quarters)'),
       ('au_hh_sih', '0.168', 'ROW HH3: household capital formation over non-property income (data share, ABS 5232 Table 33)'),
       ('au_hh_sdiv', '0.039', 'ROW HH3: dividends over non-property income (data share)'),
       ('au_hh_simp', '0.124', 'ROW HH3: imputed interest over non-property income (data share); accrues to illiquid assets'),
       ('au_hh_sdw', '0.171', 'ROW HH3: the dwelling surplus over non-property income (data share)'),
       ('au_hh_ssup', '0.10', 'ROW HH3: employer contributions to illiquid assets over labour income (CALIBRATED, the statutory rate)'),
       ('au_hh_dl', '2.501', 'ROW HH3: household liabilities over ANNUAL non-property income, 2026Q2 (ABS 5232 Table 35)'),
       ('au_hh_dd', '1.429', 'ROW HH3: currency and deposits over annual non-property income, 2026Q2'),
       ('au_hh_kl', '0.155', 'ROW HH3 v2: ESTIMATED speed of the effective rate on liabilities toward the mortgage rate (s.e. 0.023; long run one imposed)'),
       ('au_hh_kd', '0.121', 'ROW HH3 v2: ESTIMATED speed of the effective rate on deposits toward the deposit rate (s.e. 0.026, on the cash rate; long run one imposed)'),
       ('au_hh_nla0', '-1.072', 'ROW HH3: liquid assets net of debt over annual non-property income, 2026Q2'),
       ('au_hh_ifa0', '5.006', 'ROW HH3: illiquid financial assets over annual non-property income, 2026Q2'),
       ('au_hh_ha0', '8.654', 'ROW HH3: residential land and dwellings over annual non-property income, 2026Q2'),
       ('au_hh_g', '0.013', 'ROW HH3: trend nominal income growth a quarter (CALIBRATED, the 2000-2019 mean)'),
       ('au_hh_dep', '0.002', 'ROW HH3: depreciation of the housing stock a quarter (CALIBRATED)')]
EQ = [('AU_HH_YNP', 'log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP))/(au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax'),
      ('AU_HH_IFT', 'au_hh_ssup*AU_WT_H_REAL_GAP+au_hh_simp*AU_PROP_H_REAL_GAP'),
      ('AU_HH_RL', 'AU_HH_RL(-1)+au_hh_kl*(AU_I_LH-AU_HH_RL(-1))'),
      ('AU_HH_RD', 'AU_HH_RD(-1)+au_hh_kd*(AU_I_DEP_GAP+AU_PITAR_EFF-AU_HH_RD(-1))'),
      ('AU_HH_NLF', 'AU_HH_YNP+au_hh_sdiv*AU_PROP_H_REAL_GAP+au_hh_sdw*AU_DWH_REAL+4*au_hh_dd*AU_HH_RD/100-4*au_hh_dl*AU_HH_RL/100'
                    '-au_hh_sc*(log(AU_HH_COR)-AU_ELS_L)-au_hh_sih*(log(AU_IH)-AU_ELS_L)-au_hh_ssup*AU_WT_H_REAL_GAP'),
      ('AU_HH_NLA', 'AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(AU_HH_YNP-AU_HH_YNP(-1)+diff(log(AU_PQ)))+AU_HH_NLF/4'),
      ('AU_HH_IFA', 'AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1)))+AU_HH_IFT/4'),
      ('AU_HH_HA', 'AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1)))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4')]
eqm = ' ...\n       '.join("newline newline sprintf('\\t[blockname='''',name=''%s'']') newline sprintf('\\t') '%s =  %s;'" % (n, n, e) for n, e in EQ)
TGT = "+(1-au_hh3_on)*au_c_w*AU_WEALTH_GAP(-1)+au_hh3_on*(au_hh_gn*(AU_HH_NLA(-1)-X_AU_HHNREF)+au_hh_gi*(AU_HH_IFA(-1)-X_AU_HHIREF)+au_hh_gh*(AU_HH_HA(-1)-X_AU_HHHREF))"
row = (r"""% ---- ROW HH3 (PROTOTYPE for the dev workspace; the household framework review, specs/a3/HH_STAGE3.md). The household account and three
% balance-sheet stocks as model objects; the consumption target reads the stocks under au_hh3_on and non-property income under au_hh_np (both 0
% by default: reporting objects only). Not a landing form: the new states' history is zero.
h3t = regexp(txt, '\n\tAU_HH_TARGET =  [^\n]*;', 'match'); assert(numel(h3t) == 1, 'apply_review_rows ROW HH3: the AU_HH_TARGET line occurs %d times', numel(h3t)); h3t = h3t{1};
assert(count(h3t, '+au_c_w*AU_WEALTH_GAP(-1)') == 1, 'apply_review_rows ROW HH3: the target''s wealth term is not the form the row was written for');
txt = strrep(txt, h3t, strrep(h3t, '+au_c_w*AU_WEALTH_GAP(-1)', '""" + TGT + r"""'));
h3a = regexp(txt, '\n\tAU_YH_INC_AGG =  [^\n]*;', 'match'); h3b = regexp(txt, '\n\tAU_YH_DIS_REP =  [^\n]*;', 'match'); assert(numel(h3a) == 1 && numel(h3b) == 1, 'apply_review_rows ROW HH3: an income line is missing');
assert(count(h3a{1}, 'au_w_sav_p') == 2 && count(h3b{1}, 'au_w_sav_p') == 3 && count(h3b{1}, ' + au_dwi_on*au_w_sav_d/') == 1, 'apply_review_rows ROW HH3: the income lines are not the form the row was written for');
txt = strrep(txt, h3a{1}, strrep(h3a{1}, 'au_w_sav_p', '(1-au_hh_np)*au_w_sav_p'));
txt = strrep(txt, h3b{1}, strrep(strrep(h3b{1}, 'au_w_sav_p', '(1-au_hh_np)*au_w_sav_p'), ' + au_dwi_on*au_w_sav_d/', ' + (1-au_hh_np)*au_dwi_on*au_w_sav_d/'));
h3w = regexp(txt, '\n\tAU_WEALTH_GAP =  [^\n]*;', 'match'); assert(numel(h3w) == 1, 'apply_review_rows ROW HH3: the AU_WEALTH_GAP line occurs %d times', numel(h3w));
for h3v = {'AU_WT_H_REAL_GAP', 'AU_TR_H_REAL_GAP', 'AU_PROP_H_REAL_GAP', 'AU_DWH_REAL', 'AU_I_DEP_GAP', 'AU_I_LH', 'AU_DLN_PH', 'AU_I_COE_GAP', 'AU_I10Y_GAP', 'AU_PQ', 'AU_PITAR_EFF', 'AU_ELS_L'}
    assert(~isempty(regexp(txt, ['\n\t' h3v{1} '\n'], 'once')), 'apply_review_rows ROW HH3: %s is not declared in the joint', h3v{1});
end
txt = strrep(txt, h3w{1}, [h3w{1} """ + eqm + r"""]);
""" + g.declare('var', NEW) + g.declare('parameters', [p for p, _, _ in PAR]) + g.declare('varexo', REFS)
       + g.assign([('%s = %s;' % (p, v), c) for p, v, c in PAR]))
hist = ("    for h3n = {" + ', '.join("'%s'" % n for n in NEW + REFS) + "}   % ROW HH3 (prototype): the new objects' history is zero (a reads-only build)\n"
        "        db.(h3n{1}) = dseries(zeros(db.nobs, 1), db.dates(1), h3n{1});\n"
        "    end\n"
        "    fprintf('apply_review_rows ROW HH3: six household-account objects and three references written with a zero history (prototype)\\n');\n")
gate = "    jh3 = find(strcmp(exon, 'X_AU_HHNREF'), 1); if ~isempty(jh3), gnm{end+1} = 'au_hh3_on'; end   % ROW HH3 (prototype): the target reads the wealth gap on the reference pass\n"
fill = ("        if ~isempty(jh3)   % ROW HH3 (prototype): the three stocks a quarter earlier, from the reference pass\n"
        "            h3s = {'AU_HH_NLA', 'X_AU_HHNREF'; 'AU_HH_IFA', 'X_AU_HHIREF'; 'AU_HH_HA', 'X_AU_HHHREF'};\n"
        "            for h3k = 1:3, h3q = sref.(h3s{h3k, 1}).data; X0(:, strcmp(exon, h3s{h3k, 2})) = h3q(ilast + (0:T-1)); end\n"
        "            fprintf('auspac_baseline ROW HH3: the three stock references filled from the reference pass (liquid Q%d %.4f, illiquid %.4f, housing %.4f)\\n', T, X0(T, strcmp(exon, 'X_AU_HHNREF')), X0(T, strcmp(exon, 'X_AU_HHIREF')), X0(T, strcmp(exon, 'X_AU_HHHREF')));\n"
        "        end\n")
g.apply(root, 'HH3', 'X_AU_HHNREF', row, hist, gate, fill)
