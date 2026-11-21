#!/usr/bin/env python3
"""apply_HH3L.py --root <tree> -- ROW HH3, THE LANDING FORM (ruling R458, the principal, 2026-11-20: "Land the passing design provisionally";
the design tested as NPLOW in evidence/a3/hh/hh3v2/: walls/NPLOW_pf_gates.txt, NPLOW.csv, NPLOW_lr_R0_report.txt; LOG.md 2026-11-20).

The household account and three balance-sheet stocks of the stock-flow design (the prototype apply_HH3.py v2, its equations unchanged), and
two switches, both ON:
  au_hh3_on  the consumption target reads the three stocks (liquid assets net of debt, illiquid financial assets, housing) in place of the
             wealth gap, each at 0.0095 a year per unit of annual non-property income (today's wealth sensitivity: the RBA state-panel values
             0.035 / 0.035 / 0.024 fail forward wall W3e on the consumption and mining hosts, LOG.md 2026-11-20 13:15 to 15:55)
  au_hh_np   disposable income, as the target and the wealth gap read it, is NON-PROPERTY income: property income and the dwelling surplus
             out (the prototype's switched AU_YH_DIS_REP is exactly AU_HH_YNP, since AU_YH_INC_AGG is read by AU_YH_DIS_REP alone)

GAP FORM (rows CT / RY / DW; a3_gap_row.py): every switched term reads an object less a reference that is the realised object on history and
the all-terms-off no-shock path on the projection, so history, the estimates and the no-shock path do not move, and the switches at zero are
the model before the row. The prototype switched the terms in levels, which moved the no-shock path (the wealth gap's no-shock contribution
left the target); in deviations from the own no-shock path the two forms are the same:
  target    + au_c_w*AU_WEALTH_GAP(-1)  ->  + au_c_w*AU_WEALTH_GAP(-1) + au_hh3_on*( gn*(NLA(-1)-XN) + gi*(IFA(-1)-XI) + gh*(HA(-1)-XH)
                                                                                   - au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF) )
  income    AU_YH_DIS_REP = D  ->  D + au_hh_np*( (AU_HH_YNP-X_AU_HHYREF) - (D-X_AU_HHDREF) )
The row's six references are filled from a SECOND pass, the record's own no-shock path (see `late` below), not the all-terms-off pass.
STATED LIMIT: the account objects' history is their own law evaluated on the data (law = history, so the replication holds), started at
zero where their inputs begin (1995Q2): their LEVELS are not the ABS balance sheets (read them as differences from the no-shock path); a
history launched from the balance sheets themselves is a later row. Interest on the stock's own deviation is not carried
(the r = g approximation on the deviation). Refuses without --root; refuses if applied."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_HH3L.py')
NEW = ['AU_HH_YNP', 'AU_HH_IFT', 'AU_HH_RL', 'AU_HH_RD', 'AU_HH_NLF', 'AU_HH_NLA', 'AU_HH_IFA', 'AU_HH_HA']
ZREF = ['X_AU_HHNREF', 'X_AU_HHIREF', 'X_AU_HHHREF', 'X_AU_HHYREF']
REFS = ZREF + ['X_AU_HHWREF', 'X_AU_HHDREF']
PAR = [('au_hh3_on', '1', 'ROW HH3 (R458): 1 = the consumption target reads the three household stocks in place of the wealth gap, gap form (0: the form before the row)'),
       ('au_hh_np', '1', 'ROW HH3 (R458): 1 = disposable income is NON-PROPERTY income (property income and the dwelling surplus out), gap form (0: the form before the row)'),
       ('au_hh_gn', '0.0095', 'ROW HH3: propensity on liquid assets net of debt over annual income (CALIBRATED at the wealth sensitivity before the row; the RBA state-panel values fail wall W3e)'),
       ('au_hh_gi', '0.0095', 'ROW HH3: propensity on illiquid financial assets (CALIBRATED as au_hh_gn; the RBA state-panel 0.035 fails wall W3e)'),
       ('au_hh_gh', '0.0095', 'ROW HH3: propensity on housing (CALIBRATED as au_hh_gn; the RBA state-panel 0.024 fails wall W3e)'),
       ('au_hh_sc', '1.083', 'ROW HH3: consumption over non-property income (data share, latest eight quarters)'),
       ('au_hh_sih', '0.168', 'ROW HH3: household capital formation over non-property income (data share, ABS 5232 Table 33)'),
       ('au_hh_sdiv', '0.039', 'ROW HH3: dividends over non-property income (data share)'),
       ('au_hh_simp', '0.124', 'ROW HH3: imputed interest over non-property income (data share); accrues to illiquid assets'),
       ('au_hh_sdw', '0.171', 'ROW HH3: the dwelling surplus over non-property income (data share)'),
       ('au_hh_ssup', '0.10', 'ROW HH3: employer contributions to illiquid assets over labour income (CALIBRATED, the statutory rate)'),
       ('au_hh_dl', '2.501', 'ROW HH3: household liabilities over ANNUAL non-property income, 2026Q2 (ABS 5232 Table 35)'),
       ('au_hh_dd', '1.429', 'ROW HH3: currency and deposits over annual non-property income, 2026Q2'),
       ('au_hh_kl', '0.155', 'ROW HH3: ESTIMATED speed of the effective rate on liabilities toward the mortgage rate (s.e. 0.023; long run one imposed)'),
       ('au_hh_kd', '0.121', 'ROW HH3: ESTIMATED speed of the effective rate on deposits toward the deposit rate (s.e. 0.026, on the cash rate; long run one imposed)'),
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
TGT = ("+au_c_w*AU_WEALTH_GAP(-1)+au_hh3_on*(au_hh_gn*(AU_HH_NLA(-1)-X_AU_HHNREF)+au_hh_gi*(AU_HH_IFA(-1)-X_AU_HHIREF)+au_hh_gh*(AU_HH_HA(-1)-X_AU_HHHREF)"
       "-au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF))")
row = (r"""% ---- ROW HH3 (ruling R458, the principal 2026-11-20; the household framework review, tools/a3/apply_HH3L.py). The household account and three
% balance-sheet stocks as model objects; the consumption target reads the stocks (au_hh3_on) and disposable income is non-property income
% (au_hh_np), both in GAP FORM (references X_AU_HH*REF): history, the estimates and the no-shock path do not move.
% Stated limit: the account objects carry a zero history (deviation objects; their levels are not data-launched).
h3t = regexp(txt, '\n\tAU_HH_TARGET =  [^\n]*;', 'match'); assert(numel(h3t) == 1, 'apply_review_rows ROW HH3: the AU_HH_TARGET line occurs %d times', numel(h3t)); h3t = h3t{1};
assert(count(h3t, '+au_c_w*AU_WEALTH_GAP(-1)') == 1, 'apply_review_rows ROW HH3: the target''s wealth term is not the form the row was written for');
txt = strrep(txt, h3t, strrep(h3t, '+au_c_w*AU_WEALTH_GAP(-1)', '""" + TGT + r"""'));
h3d = regexp(txt, '\n\tAU_YH_DIS_REP =  [^\n]*;', 'match'); assert(numel(h3d) == 1, 'apply_review_rows ROW HH3: the AU_YH_DIS_REP line occurs %d times', numel(h3d)); h3d = h3d{1};
h3h = [newline sprintf('\t') 'AU_YH_DIS_REP =  ']; assert(startsWith(h3d, h3h) && count(h3d, 'X_AU_YHDREF') == 1, 'apply_review_rows ROW HH3: the AU_YH_DIS_REP line is not row DW''s form');
h3r = regexp(txt, '\n\t(\w+) =  [^\n]*[^\w]AU_YH_INC_AGG[^\w]', 'tokens'); h3r = cellfun(@(c) c{1}, h3r, 'UniformOutput', false);
assert(isequal(unique(h3r), {'AU_YH_DIS_REP'}), 'apply_review_rows ROW HH3: AU_YH_INC_AGG is read outside AU_YH_DIS_REP (the income switch was written for one reader): %s', strjoin(h3r, ', '));
h3x = h3d(numel(h3h)+1:end-1);
txt = strrep(txt, h3d, [h3h h3x ' + au_hh_np*((AU_HH_YNP-X_AU_HHYREF)-(' h3x '-X_AU_HHDREF));']);
h3w = regexp(txt, '\n\tAU_WEALTH_GAP =  [^\n]*;', 'match'); assert(numel(h3w) == 1, 'apply_review_rows ROW HH3: the AU_WEALTH_GAP line occurs %d times', numel(h3w));
for h3v = {'AU_WT_H_REAL_GAP', 'AU_TR_H_REAL_GAP', 'AU_PROP_H_REAL_GAP', 'AU_DWH_REAL', 'AU_I_DEP_GAP', 'AU_I_LH', 'AU_DLN_PH', 'AU_I_COE_GAP', 'AU_I10Y_GAP', 'AU_PQ', 'AU_PITAR_EFF', 'AU_ELS_L'}
    assert(~isempty(regexp(txt, ['\n\t' h3v{1} '\n'], 'once')), 'apply_review_rows ROW HH3: %s is not declared in the joint', h3v{1});
end
txt = strrep(txt, h3w{1}, [h3w{1} """ + eqm + r"""]);
""" + g.declare('var', NEW) + g.declare('parameters', [p for p, _, _ in PAR]) + g.declare('varexo', REFS)
       + g.assign([('%s = %s;' % (p, v), c) for p, v, c in PAR]))
pv = dict((p, v) for p, v, _ in PAR)
# HISTORY = THE LAW (found by the first workspace pilot, evidence/a3/hh/hh3L/run1/pilot.log: WALL 1 replication 0.80 against 1e-6 with zero
# histories, since the replication simulates the objects from their laws while their references held zeros). Each object's history is its
# own law evaluated on the data, recursively, wherever its inputs are finite (0 before: several inputs start 1995Q2); each reference is the
# object's history (a quarter earlier where the term reads a lag), so every switched term is zero on history and the replication holds.
hist = ("    h3need = {'AU_WEALTH_GAP', 'AU_WT_H_REAL_GAP', 'AU_TR_H_REAL_GAP', 'AU_TAU_PAYG_GAP', 'AU_PROP_H_REAL_GAP', 'AU_DWH_REAL', 'AU_I_LH', 'AU_I_DEP_GAP', 'AU_PITAR_EFF', 'AU_HH_COR', 'AU_ELS_L', 'AU_IH', 'AU_PQ', 'AU_I_COE_GAP', 'AU_I10Y_GAP', 'AU_DLN_PH', 'AU_YH_DIS_REP'};\n"
        "    assert(all(ismember(h3need, db.name)), 'apply_review_rows ROW HH3: dbase_updated lacks %%s', strjoin(h3need(~ismember(h3need, db.name)), ', '));\n"
        "    h3p = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([^;]+);'], 'tokens', 'once')); h3c = cellfun(h3p, {'au_w_sav_l', 'au_w_sav_t', 'au_dis_tax', 'au_fw_ve', 'au_fw_vb'});\n"
        "    assert(all(isfinite(h3c)), 'apply_review_rows ROW HH3: a law parameter is not a literal in the joint');\n"
        "    h3d = @(n) db.(n).data; h3n0 = db.nobs; h3l = @(x) [NaN; x(1:end-1)];\n"
        "    h3y = log((h3c(1)*exp(h3d('AU_WT_H_REAL_GAP'))+h3c(2)*exp(h3d('AU_TR_H_REAL_GAP')))/(h3c(1)+h3c(2)))+h3d('AU_TAU_PAYG_GAP')*h3c(3); h3y(~isfinite(h3y)) = 0;\n"
        "    h3i = %(au_hh_ssup)s*h3d('AU_WT_H_REAL_GAP')+%(au_hh_simp)s*h3d('AU_PROP_H_REAL_GAP'); h3i(~isfinite(h3i)) = 0; h3yd = db.AU_YH_DIS_REP.data; h3yd(~isfinite(h3yd)) = 0;\n"
        "    h3rl = zeros(h3n0, 1); h3rd = zeros(h3n0, 1); h3a = zeros(h3n0, 1); h3b = zeros(h3n0, 1); h3h = zeros(h3n0, 1);\n"
        "    h3ilh = h3d('AU_I_LH'); h3idp = h3d('AU_I_DEP_GAP') + h3d('AU_PITAR_EFF');\n"
        "    for h3t = 2:h3n0, h3v = h3rl(h3t-1) + %(au_hh_kl)s*(h3ilh(h3t) - h3rl(h3t-1)); if isfinite(h3v), h3rl(h3t) = h3v; end; h3v = h3rd(h3t-1) + %(au_hh_kd)s*(h3idp(h3t) - h3rd(h3t-1)); if isfinite(h3v), h3rd(h3t) = h3v; end; end\n"
        "    h3f = h3y + %(au_hh_sdiv)s*h3d('AU_PROP_H_REAL_GAP') + %(au_hh_sdw)s*h3d('AU_DWH_REAL') + 4*%(au_hh_dd)s*h3rd/100 - 4*%(au_hh_dl)s*h3rl/100 ...\n"
        "        - %(au_hh_sc)s*(log(h3d('AU_HH_COR')) - h3d('AU_ELS_L')) - %(au_hh_sih)s*(log(h3d('AU_IH')) - h3d('AU_ELS_L')) - %(au_hh_ssup)s*h3d('AU_WT_H_REAL_GAP'); h3f(~isfinite(h3f)) = 0;\n"
        "    h3pq = [NaN; diff(log(h3d('AU_PQ')))]; h3ce = h3d('AU_I_COE_GAP'); h3tb = h3d('AU_I10Y_GAP'); h3ph = h3d('AU_DLN_PH'); h3ih = log(h3d('AU_IH')) - h3d('AU_ELS_L');\n"
        "    for h3t = 2:h3n0\n"
        "        h3dy = h3y(h3t) - h3y(h3t-1);\n"
        "        h3v = h3a(h3t-1)/(1+%(au_hh_g)s) - (%(au_hh_nla0)s)*(h3dy + h3pq(h3t)) + h3f(h3t)/4; if isfinite(h3v), h3a(h3t) = h3v; end\n"
        "        h3v = h3b(h3t-1)/(1+%(au_hh_g)s) + %(au_hh_ifa0)s*(h3c(4)*(h3ce(h3t) - h3ce(h3t-1)) + h3c(5)*(h3tb(h3t) - h3tb(h3t-1)) - h3dy) + h3i(h3t)/4; if isfinite(h3v), h3b(h3t) = h3v; end\n"
        "        h3v = h3h(h3t-1)*(1-%(au_hh_dep)s)/(1+%(au_hh_g)s) + %(au_hh_ha0)s*(h3ph(h3t) - h3dy) + %(au_hh_sih)s*h3ih(h3t)/4; if isfinite(h3v), h3h(h3t) = h3v; end\n"
        "    end\n"
        "    h3o = {'AU_HH_YNP', h3y; 'AU_HH_IFT', h3i; 'AU_HH_RL', h3rl; 'AU_HH_RD', h3rd; 'AU_HH_NLF', h3f; 'AU_HH_NLA', h3a; 'AU_HH_IFA', h3b; 'AU_HH_HA', h3h; ...\n"
        "           'X_AU_HHNREF', [0; h3a(1:end-1)]; 'X_AU_HHIREF', [0; h3b(1:end-1)]; 'X_AU_HHHREF', [0; h3h(1:end-1)]; 'X_AU_HHYREF', h3y; 'X_AU_HHDREF', h3yd};\n"
        "    for h3k = 1:size(h3o, 1), db.(h3o{h3k, 1}) = dseries(h3o{h3k, 2}, db.dates(1), h3o{h3k, 1}); end   %% ROW HH3: history = the law; each reference = its object (a quarter earlier where read at a lag)\n"
        "    h3g = h3l(db.AU_WEALTH_GAP.data); h3g0 = find(isfinite(h3g), 1); assert(~isempty(h3g0), 'apply_review_rows ROW HH3: no finite wealth gap on history');\n"
        "    h3g(~isfinite(h3g)) = h3g(h3g0); db.X_AU_HHWREF = dseries(h3g, db.dates(1), 'X_AU_HHWREF');   %% ROW HH3: the realised wealth gap a quarter earlier, so the term is zero on history\n"
        "    fprintf('apply_review_rows ROW HH3: eight account objects written from their laws on history (last: liquid net %%.4f, illiquid %%.4f, housing %%.4f, non-property income %%.6f); six references\\n', h3a(end), h3b(end), h3h(end), h3y(end));\n") % pv
gate = ("    jh3 = find(strcmp(exon, 'X_AU_HHNREF'), 1); if ~isempty(jh3), gnm{end+1} = 'au_hh3_on'; gnm{end+1} = 'au_hh_np'; end   % ROW HH3 (R458): "
        "the target reads the wealth gap and disposable income keeps property income on the reference pass\n")
fill = "        % ROW HH3 (R458): its six references are filled LAST, from a second pass (below, before the final innov0)\n"
# THE SECOND PASS (found by the workspace test, evidence/a3/hh/hh3L/term_probe.txt): the all-terms-off pass is NOT the record's no-shock path
# in the wealth gap. Row CT's wealth law reads X_AU_YHREF(-1), whose launch-quarter value is its HISTORY definition (disposable income less
# the income ratio), so the record's no-shock path carries a one-quarter wealth-gap term at Q1 (1.95e-3) that the all-off pass does not.
# Earlier gap rows read nothing downstream of it. Row HH3 reads the wealth gap and the stocks, so its references come from the record's own
# no-shock path: every other row on (every other reference filled), only au_hh3_on and au_hh_np off. Then the row's terms are zero on the
# no-shock path by construction.
late = ("        if ~isempty(jh3)   % ROW HH3 (R458): the record's own no-shock path (every other reference filled, only this row's two switches off)\n"
        "            ih3 = [find(strcmp(M_.param_names, 'au_hh3_on'), 1), find(strcmp(M_.param_names, 'au_hh_np'), 1)]; assert(numel(ih3) == 2, 'auspac_baseline ROW HH3: a switch is not compiled');\n"
        "            p0h = M_.params(ih3); M_.params(ih3) = 0; h3T = T;\n"
        "            try\n"
        "                sh3 = auspac_simul_bw(init, T, dseries(X0, last+1, exon));\n"
        "            catch errh3   % FIX 1 (full battery HHF1, 2026-11-21): past the share path's length row IOC2 HOLDS AU_SDN_S, the on-model path leaves the balanced path and no solver reaches Q700\n"
        "                if ~(exist('n3', 'var') && strcmp(srcS, 'sdn_share_path.txt') && n3 < T), M_.params(ih3) = p0h; rethrow(errh3); end\n"
        "                h3T = n3;\n"
        "                try\n"
        "                    sh3 = auspac_simul_bw(init, h3T, dseries(X0(1:h3T, :), last+1, exon));\n"
        "                catch errh3b\n"
        "                    M_.params(ih3) = p0h; rethrow(errh3b);\n"
        "                end\n"
        "                fprintf('auspac_baseline ROW HH3: the second pass does NOT solve to Q%d; solved to Q%d (the share path''s length), and the six references beyond it continue on the all-terms-off path, joined at Q%d\\n', T, h3T, h3T);\n"
        "            end\n"
        "            M_.params(ih3) = p0h; ih3l = find(sh3.dates == last, 1); assert(~isempty(ih3l), 'auspac_baseline ROW HH3: the second pass does not carry the launch quarter');\n"
        "            h3s = {'AU_HH_NLA', 'X_AU_HHNREF'; 'AU_HH_IFA', 'X_AU_HHIREF'; 'AU_HH_HA', 'X_AU_HHHREF'; 'AU_WEALTH_GAP', 'X_AU_HHWREF'};\n"
        "            for h3k = 1:4, h3q = sh3.(h3s{h3k, 1}).data; X0(1:h3T, strcmp(exon, h3s{h3k, 2})) = h3q(ih3l + (0:h3T-1)); end\n"
        "            h3q = sh3.AU_HH_YNP.data; X0(1:h3T, strcmp(exon, 'X_AU_HHYREF')) = h3q(ih3l + (1:h3T)); h3q = sh3.AU_YH_DIS_REP.data; X0(1:h3T, strcmp(exon, 'X_AU_HHDREF')) = h3q(ih3l + (1:h3T));\n"
        "            if h3T < T   % FIX 1, the continuation: the all-terms-off path's object, shifted to join the second pass at Q(h3T); a PF caller reads no row beyond its own horizon\n"
        "                h3c = [h3s, {0; 0; 0; 0}; {'AU_HH_YNP', 'X_AU_HHYREF', 1; 'AU_YH_DIS_REP', 'X_AU_HHDREF', 1}];\n"
        "                for h3k = 1:6\n"
        "                    h3q = sref.(h3c{h3k, 1}).data; h3j = strcmp(exon, h3c{h3k, 2}); h3o = ilast + h3c{h3k, 3};\n"
        "                    X0(h3T+1:T, h3j) = h3q(h3o + (h3T:T-1)) + (X0(h3T, h3j) - h3q(h3o + h3T - 1));\n"
        "                end\n"
        "            end\n"
        "            fprintf('auspac_baseline ROW HH3: six references filled from the record''s own no-shock path, a second pass (wealth gap Q2 %.6f, non-property income Q%d %.6f)\\n', X0(2, strcmp(exon, 'X_AU_HHWREF')), T, X0(T, strcmp(exon, 'X_AU_HHYREF')));\n"
        "        end\n")
g.apply(root, 'HH3', 'X_AU_HHNREF', row, hist, gate, fill)
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
ANC_LATE = "        innov0 = dseries(X0, last+1, exon);\n    else\n"
assert t2.count(ANC_LATE) == 1, 'apply_HH3L: the final innov0 anchor occurs %d times' % t2.count(ANC_LATE)
open(f2, 'w', encoding='utf-8').write(t2.replace(ANC_LATE, late + ANC_LATE))
print('row HH3: the second-pass fill inserted before the final innov0 in', f2)
