#!/usr/bin/env python3
"""apply_DW.py --root <tree> -- row DW (programme CO, batch OI, 2026-11-16; audit-2 finding F5 = A2; the principal: "imputed rents to households
is in the household income account spreadsheet from national accounts").

ROW DW. The household income the consumption target reads (AU_YH_INC_AGG) aggregates labour, transfer and property income, and the gross operating
surplus of dwellings owned by persons (imputed and actual rent net of costs) reached no household account, while rent is inside the consumption the
target explains. In ABS 5206 Table 20 that surplus is 13 % of gross disposable income (A2303373F over A2302939L, SA), about the size of property
income. The row adds it as a fourth leg: AU_DWH_REAL, the model's dwelling value added (AU_VN_DW) at consumption prices over the same real trend
as the property leg, weighted au_w_sav_d, the data's share over the last eight quarters, against the three ported weights. Its deviations enter
DISPOSABLE income (AU_YH_DIS_REP, which the consumption target reads; a first form scaled the pre-tax aggregate only: audit 3, D5) at the share s = w_d/(w_l+w_t+w_p+w_d), the existing legs at 1-s, and the saving gap at w_d (consumption already counts
the rent). GAP FORM (X_AU_DWHREF and X_AU_YHDREF: the realised leg and the realised aggregate on history, the all-terms-off no-shock path on the
projection; gate au_dwi_on), so history, the estimates and the no-shock path do not move: the consumption block stays estimated on the three-leg
income measure. Every anchor is asserted. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_DW.py --root <tree>  (REFUSED: no --root)')
root = a[1]
f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
if 'ROW DW ' in t1 or 'X_AU_DWHREF' in t2: sys.exit('REFUSED: row DW is already applied')
assert 'X_AU_CITREF' in t1 and 'X_AU_CITREF' in t2, 'apply_DW: row CT must be applied first (the anchors below are its lines)'

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_DW %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

anc = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
row = r"""% ---- ROW DW (register 1.-1182; audit-2 finding F5 = A2). The gross operating surplus of dwellings owned by persons reached no household account,
% while rent is inside the consumption the target explains; ABS 5206 Table 20 puts it at 13 % of gross disposable income. A fourth income leg,
% AU_DWH_REAL (dwelling value added at consumption prices over the property leg's real trend), weighted au_w_sav_d: the data's share over the last
% eight quarters, read here from the raw workbook. Gap form (X_AU_DWHREF, X_AU_YHDREF; gate au_dwi_on): history, the estimates and the no-shock
% path do not move. The leg enters DISPOSABLE income as a whole: its deviations are (1-s) x the three-leg disposable income (wages, transfers
% with the stabiliser's part, property income and the tax leg, all scaled alike) + s x the dwelling leg. A first form scaled the pre-tax aggregate
% only and left the stabiliser's add-back and the tax leg unscaled (audit 3, part D, finding 5; register 1.-1184).
dwf = fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'data', 'abs_rba', 'abs_5206_household_income.xlsx');
assert(isfile(dwf), 'apply_review_rows ROW DW: the household income account workbook is missing: %s', dwf);
dwc = readcell(dwf, 'Sheet', 'Data1'); dwid = string(dwc(10, :)); dwj = find(dwid == "A2303373F", 1); dwg = find(dwid == "A2302939L", 1);
assert(~isempty(dwj) && ~isempty(dwg), 'apply_review_rows ROW DW: A2303373F or A2302939L is not in Table 20');
dwa = dwc(11:end, dwj); dwb = dwc(11:end, dwg); dwn = cellfun(@(x) isnumeric(x) && isscalar(x), dwa) & cellfun(@(x) isnumeric(x) && isscalar(x), dwb);
dwr = cell2mat(dwa(dwn))./cell2mat(dwb(dwn)); dwr = dwr(isfinite(dwr)); assert(numel(dwr) >= 8, 'apply_review_rows ROW DW: fewer than eight quarters of the dwelling share');
dww = mean(dwr(end-7:end)); assert(dww > 0.05 && dww < 0.25, 'apply_review_rows ROW DW: the dwelling share %.4f is implausible', dww);
fprintf('apply_review_rows ROW DW: au_w_sav_d = %.6f (GOS of dwellings owned by persons over gross disposable income, ABS 5206 A2303373F / A2302939L SA, mean of the last eight quarters)\n', dww);
dwl = regexp(txt, '\n\tAU_YH_DIS_REP =  [^\n]*;', 'match'); assert(numel(dwl) == 1, 'apply_review_rows ROW DW: the AU_YH_DIS_REP line occurs %d times', numel(dwl)); dwl = dwl{1};
dwh = [newline sprintf('\t') 'AU_YH_DIS_REP =  ']; assert(startsWith(dwl, dwh), 'apply_review_rows ROW DW: the AU_YH_DIS_REP line has another head');
dwx = dwl(numel(dwh)+1:end-1); dws = 'au_dwi_on*au_w_sav_d/(au_w_sav_p+au_w_sav_l+au_w_sav_t+au_w_sav_d)';
txt = strrep(txt, dwl, [dwh dwx ' + ' dws '*((AU_DWH_REAL-X_AU_DWHREF)-(' dwx '-X_AU_YHDREF));' newline newline sprintf('\t[blockname='''',name=''AU_DWH_REAL'']') newline ...
      sprintf('\t') 'AU_DWH_REAL =  log(AU_VN_DW)-(AU_P_C_L+AU_P_STAR_L+AU_PADJ_C)/100-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L;']);
sgl = regexp(txt, '\n\tAU_S_H_GAP =  [^\n]*;', 'match'); assert(numel(sgl) == 1, 'apply_review_rows ROW DW: the AU_S_H_GAP line occurs %d times', numel(sgl));
txt = strrep(txt, sgl{1}, [sgl{1}(1:end-1) '+au_dwi_on*au_w_sav_d*(AU_DWH_REAL-X_AU_DWHREF);']);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_DWH_REAL\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_DWH_REAL not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_dwi_on\n\tau_w_sav_d\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_dwi_on / au_w_sav_d not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_DWHREF\n\tX_AU_YHDREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: the ROW DW references not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_dwi_on = 1;   // ROW DW: household income counts the operating surplus of dwellings owned by persons, gap form (0: it reaches no account, the form before the row)\n') ...
      sprintf('au_w_sav_d = %.12g;   // ROW DW: CALIBRATED from data, GOS of dwellings owned by persons over gross disposable income (ABS 5206 A2303373F / A2302939L, SA, mean of the last eight quarters)\n', dww) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: the ROW DW parameters not assigned');
"""
t1 = sub(t1, anc, row + anc, 'row text')
old = "    assert(any(strcmp(db.name, 'AU_TAU_CIT_GAP')), 'apply_review_rows ROW CT: dbase_updated lacks the company-tax gap');"
new = ("    assert(all(ismember({'AU_VN_DW', 'AU_P_C_L', 'AU_P_STAR_L', 'AU_PADJ_C', 'AU_NSTAR_L', 'AU_EFF_L', 'AU_LSUP_L', 'AU_NSUP_L', 'AU_YH_DIS_REP'}, db.name)), 'apply_review_rows ROW DW: dbase_updated lacks a leg of the dwelling income or disposable income');\n"
       "    dwx = log(db.AU_VN_DW.data) - (db.AU_P_C_L.data + db.AU_P_STAR_L.data + db.AU_PADJ_C.data)/100 - db.AU_NSTAR_L.data - db.AU_EFF_L.data - db.AU_LSUP_L.data + db.AU_NSUP_L.data;\n"
       "    dwq = dwx; dwq(~isfinite(dwq)) = 0; db.AU_DWH_REAL = dseries(dwx, db.dates(1), 'AU_DWH_REAL'); db.X_AU_DWHREF = dseries(dwq, db.dates(1), 'X_AU_DWHREF');   % ROW DW: the realised leg, so the term is zero on history\n"
       "    yhq = db.AU_YH_DIS_REP.data; yhq(~isfinite(yhq)) = 0; db.X_AU_YHDREF = dseries(yhq, db.dates(1), 'X_AU_YHDREF');   % ROW DW: realised disposable income on the three legs (law = history, ROW NL4-E1)\n"
       "    fprintf('apply_review_rows ROW DW: reference histories written (dwelling leg last %.6f, three-leg disposable income last %.6f)\\n', dwx(find(isfinite(dwx), 1, 'last')), yhq(find(yhq ~= 0, 1, 'last')));\n")
t1 = sub(t1, old, new + old, 'history fill')
old = "    jci = find(strcmp(exon, 'X_AU_CITREF'), 1); if ~isempty(jci), gnm{end+1} = 'au_cti_on'; end"
new = ("    jdw = find(strcmp(exon, 'X_AU_DWHREF'), 1); jyi = find(strcmp(exon, 'X_AU_YHDREF'), 1); if ~isempty(jdw), gnm{end+1} = 'au_dwi_on'; end   % ROW DW (register 1.-1182): the dwelling surplus reaches no household account on the reference pass\n")
t2 = sub(t2, old, new + old, 'gate')
old = "        if ~isempty(jci)   % ROW CT (register 1.-1181): the company-tax gap, the same quarter"
new = ("        if ~isempty(jdw)   % ROW DW (register 1.-1182): the dwelling income leg and three-leg disposable income, the same quarter\n"
       "            assert(~isempty(jyi), 'auspac_baseline ROW DW: X_AU_DWHREF is compiled without X_AU_YHDREF');\n"
       "            dq = sref.AU_DWH_REAL.data; X0(:, jdw) = dq(ilast + (1:T)); yq = sref.AU_YH_DIS_REP.data; X0(:, jyi) = yq(ilast + (1:T));\n"
       "            fprintf('auspac_baseline ROW DW: X_AU_DWHREF and X_AU_YHDREF filled from the all-terms-off no-shock path (Q1 %.6f / %.6f)\\n', X0(1, jdw), X0(1, jyi));\n"
       "        end\n" + old)
t2 = sub(t2, old, new, 'fill')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('apply_DW: row DW in %s and %s' % (f1, f2))
