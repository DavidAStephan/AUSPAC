#!/usr/bin/env python3
"""apply_A1.py --root <tree> [--ga <value>] -- batch A1 (programme CO, audit 2 follow-up, 2026-11-15; the principal: "implement what you
recommend on those decisions. on target variables, when in doubt, refer to ECB/FRBDF models for their targets").

ROW A1. The consumption target is FR-BDF's c* = a0 + PV(yH - ybar) + ybar + a1*(real-rate gap) (wp736 eq. 59-60; the 2023 update eq. 33-34;
ECB-BASE eq. B.45 and ECB-MC's DE_HH_EDIR have the same form on potential output): the present value of the ratio of real household disposable
income to long-run output, plus that long-run output. AUSPAC adds back household potential AU_HH_YPOT but takes the income ratio's legs from the
efficiency-labour trend AU_ELS_L, so the target moved with (log AU_HH_YPOT - AU_ELS_L) on top of actual income. The ratio now subtracts
AU_HYDEEP, that difference as a deviation from its reference path: the ratio is to the object that is added back, and the long-run target is
actual income. GAP FORM (X_AU_HYREF: the realised term on history, the all-terms-off no-shock path on the projection; gate au_hy_on), so the
host's history, its estimates and the no-shock path do not move. Two files: auspac/model/apply_review_rows.m, auspac/parity/auspac_baseline.m.

ROW GA3 (--ga). au_ga_theta re-calibrated under row GA's own rule (GDP back on its no-shock path 25 years after a sustained rise in government
consumption; control arm fisc_1pct_sustained_endo, R0, exchange rate free), read on the LANDING FORM of this batch.

Every anchor is asserted exactly once. Refuses without --root; refuses if already applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_A1.py --root <tree> [--ga <value>]  (REFUSED: no --root)')
root = a[1]; ga = None
if '--ga' in a: ga = a[a.index('--ga') + 1]; float(ga)
f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
if 'ROW A1' in t1 or 'X_AU_HYREF' in t2: sys.exit('REFUSED: row A1 is already applied')

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_A1 %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

# ---- apply_review_rows.m: the joint-level edit, placed before ROW CO7 (after ROW KD, whose pattern it follows)
anc = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
row = r"""% ---- ROW A1 (audit 2, register 1.-1178). The consumption target is FR-BDF's c* = a0 + PV(yH - ybar) + ybar + a1*(real-rate gap) (wp736 eq. 59-60;
% ECB-BASE eq. B.45 and ECB-MC's DE_HH_EDIR have the same form on potential output): the present value of the RATIO of real household disposable
% income to long-run output, plus that long-run output. The add-back is household potential AU_HH_YPOT, but the income ratio's legs are taken from the
% efficiency-labour trend AU_ELS_L (AU_WB_L, AU_PROP_H_REAL_GAP), so the target moved with (log AU_HH_YPOT - AU_ELS_L), capital per efficiency unit and
% the foreign-owned mining correction, on top of actual income. The ratio now subtracts AU_HYDEEP, that difference as a deviation from its reference
% path, so the ratio is to the object that is added back and the long-run target is actual income. Gap form (X_AU_HYREF: the realised term on history;
% the all-terms-off no-shock path on the projection; gate au_hy_on), so the host's target history, its estimates and the no-shock path do not move.
ahy = '+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF);'; assert(numel(strfind(txt, ahy)) == 1, 'apply_review_rows ROW A1: the income-ratio term');
ihy = strfind(txt, ahy); lhy = txt(find(txt(1:ihy) == newline, 1, 'last')+1:ihy); assert(startsWith(strtrim(lhy), 'AU_YH_RATIO ='), 'apply_review_rows ROW A1: the term is not on the AU_YH_RATIO line');
txt = strrep(txt, ahy, ['+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP);' newline newline ...
      sprintf('\t[blockname='''',name=''AU_HYDEEP'']') newline sprintf('\tAU_HYDEEP =  log(AU_HH_YPOT)-AU_ELS_L-X_AU_HYREF;')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_HYDEEP\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_HYDEEP not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_hy_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_hy_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_HYREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_HYREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_hy_on = 1;   // ROW A1: the household income ratio is taken from household potential, the object the target adds back (FR-BDF form), gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_hy_on not assigned');
"""
t1 = sub(t1, anc, row + anc, 'row text')
# the reference history: the realised term, so AU_HYDEEP is zero on history
old = "    db.AU_YHD = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_YHD');"
new = ("    assert(all(ismember({'AU_HH_YPOT', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW A1: dbase_updated lacks AU_HH_YPOT or AU_ELS_L');\n"
       "    hyx = log(db.AU_HH_YPOT.data) - db.AU_ELS_L.data; hyx(~isfinite(hyx)) = 0;   % ROW A1: the reference is the realised series, so AU_HYDEEP is zero on history\n"
       "    db.AU_HYDEEP = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_HYDEEP'); db.X_AU_HYREF = dseries(hyx, db.dates(1), 'X_AU_HYREF');\n"
       "    fprintf('apply_review_rows ROW A1: reference history written (household potential over the efficiency-labour trend, last %.4f)\\n', hyx(end));\n" + old)
t1 = sub(t1, old, new, 'history fill')
if ga is not None:
    old = "      'au_ga_theta = 1.2;   // REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target; ROW GA2: re-calibrated on row FC1''s closure\\n' ..."
    new = ("      'au_ga_theta = %s;   // REVIEW ROW GA: CALIBRATED (not identified on history); %%%% of real appreciation per 1 %%%% of GDP of government consumption above target; ROW GA3: re-calibrated on the model of batches AU2 and A1 [superseded] 1.2 (ROW GA2)\\n' ..." % ga)
    t1 = sub(t1, old, new, 'GA3')
# ---- auspac_baseline.m: the gate off on the reference pass, the reference filled from it
old = "    jag = find(strcmp(exon, 'X_AU_AGSREF'), 1); if ~isempty(jag), gnm{end+1} = 'au_ags_on'; end"
new = ("    jhy = find(strcmp(exon, 'X_AU_HYREF'), 1); if ~isempty(jhy), gnm{end+1} = 'au_hy_on'; end   % ROW A1 (register 1.-1178): the income ratio's potential term is off on the reference pass\n" + old)
t2 = sub(t2, old, new, 'gate')
old = "        if ~isempty(jag)   % REVIEW ROW CO7: farm output less the farm content of farm exports, over trend efficiency, the same quarter"
new = ("        if ~isempty(jhy)   % ROW A1 (register 1.-1178): household potential over the efficiency-labour trend, the same quarter\n"
       "            hq = log(sref.AU_HH_YPOT.data) - sref.AU_ELS_L.data; X0(:, jhy) = hq(ilast + (1:T));\n"
       "            fprintf('auspac_baseline ROW A1: X_AU_HYREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jhy), T, X0(T, jhy));\n"
       "        end\n" + old)
t2 = sub(t2, old, new, 'fill')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('apply_A1: row A1 in %s and %s%s' % (f1, f2, '' if ga is None else '; au_ga_theta = %s (row GA3)' % ga))
