#!/usr/bin/env python3
"""apply_RY.py --root <tree> -- row RY (programme CO, batch OI, 2026-11-16; the principal: "tackle the open items").

ROW RY, the rest of review row 1.3 (audit-2 finding F4, its royalties part, = A9). Residents' share of the mining surplus reached household
property income gross of royalties, while the budget books the royalties (AU_REV_RES_GAP) and, since row TR, pays them to households through
transfers, so the residents' royalties were counted twice. The row takes the residents' share of the CHANGE in royalties out of the distributable
share that sets the payout (AU_PROPN), so property income moves with the surplus net of royalties. Company tax is NOT netted again: the payout ratio
already nets average company tax and row CT pays a change in it (FINDINGS.md, the re-read of 2026-11-15). GAP FORM (X_AU_RYREF: the realised
royalty base AU_VN_M(-1)/AU_YEN(-1) on history, the all-terms-off no-shock path on the projection; gate au_ry_on), so history, the estimates and
the no-shock path do not move. Every anchor is asserted. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_RY.py --root <tree>  (REFUSED: no --root)')
root = a[1]
f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
if 'ROW RY ' in t1 or 'X_AU_RYREF' in t2: sys.exit('REFUSED: row RY is already applied')
assert 'X_AU_CITREF' in t1 and 'X_AU_CITREF' in t2, 'apply_RY: row CT must be applied first (row RY edits the property-income line as row CT leaves it)'

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_RY %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

anc = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
row = r"""% ---- ROW RY (register 1.-1182; the rest of review row 1.3, audit-2 finding F4's royalties part). Residents' share of the mining surplus reached
% household property income gross of royalties, which the budget books and pays to households through transfers: counted twice. The residents'
% share of the change in royalties comes out of the distributable share that sets the payout. Gap form (X_AU_RYREF: the realised royalty base on
% history, the no-shock path on the projection; gate au_ry_on), so history, the estimates and the no-shock path do not move.
rpo = '(AU_SH_DIST - au_sh_dist0)/au_sh_dist0'; assert(numel(strfind(txt, rpo)) == 1, 'apply_review_rows ROW RY: the payout term occurs %d times', numel(strfind(txt, rpo)));
irp = strfind(txt, rpo); lrp = txt(find(txt(1:irp) == newline, 1, 'last')+1:irp); assert(startsWith(strtrim(lrp), 'AU_PROPN ='), 'apply_review_rows ROW RY: the payout term is not on the AU_PROPN line');
txt = strrep(txt, rpo, '(AU_SH_DIST - au_ry_on*(1-au_phi_fo)*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-X_AU_RYREF)*AU_YEN/AU_VA_DIST - au_sh_dist0)/au_sh_dist0');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ry_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ry_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_RYREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_RYREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ry_on = 1;   // ROW RY: residents'' property income moves with their share of the mining surplus net of royalties, gap form (0: gross of royalties, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ry_on not assigned');
"""
t1 = sub(t1, anc, row + anc, 'row text')
old = "    assert(any(strcmp(db.name, 'AU_TAU_CIT_GAP')), 'apply_review_rows ROW CT: dbase_updated lacks the company-tax gap');"
new = ("    assert(all(ismember({'AU_VN_M', 'AU_YEN'}, db.name)), 'apply_review_rows ROW RY: dbase_updated lacks the mining value added or nominal GDP');\n"
       "    ryx = [NaN; db.AU_VN_M.data(1:end-1)./db.AU_YEN.data(1:end-1)]; ryf = find(isfinite(ryx), 1); assert(~isempty(ryf), 'apply_review_rows ROW RY: no finite royalty base on history');\n"
       "    ryx(~isfinite(ryx)) = ryx(ryf);   % ROW RY: the reference is the realised base, so the term is zero on history (the first quarter has no lag and is never evaluated)\n"
       "    db.X_AU_RYREF = dseries(ryx, db.dates(1), 'X_AU_RYREF');\n"
       "    fprintf('apply_review_rows ROW RY: reference history written (royalty base, mining VA over GDP a quarter earlier, last %.6f)\\n', ryx(end));\n")
t1 = sub(t1, old, new + old, 'history fill')
old = "    jci = find(strcmp(exon, 'X_AU_CITREF'), 1); if ~isempty(jci), gnm{end+1} = 'au_cti_on'; end"
new = "    jry = find(strcmp(exon, 'X_AU_RYREF'), 1); if ~isempty(jry), gnm{end+1} = 'au_ry_on'; end   % ROW RY (register 1.-1182): residents' property income gross of royalties on the reference pass\n"
t2 = sub(t2, old, new + old, 'gate')
old = "        if ~isempty(jci)   % ROW CT (register 1.-1181): the company-tax gap, the same quarter"
new = ("        if ~isempty(jry)   % ROW RY (register 1.-1182): the royalty base, mining value added over nominal GDP a quarter earlier\n"
       "            rq = sref.AU_VN_M.data./sref.AU_YEN.data; X0(:, jry) = rq(ilast + (0:T-1));\n"
       "            fprintf('auspac_baseline ROW RY: X_AU_RYREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jry), T, X0(T, jry));\n"
       "        end\n" + old)
t2 = sub(t2, old, new, 'fill')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('apply_RY: row RY in %s and %s' % (f1, f2))
