#!/usr/bin/env python3
"""apply_FI.py --root <tree> [--rows CT,GI] -- batch FI (programme CO, 2026-11-16; the principal: "Go" on the two fiscal income-flow rows).

ROW CT (the fiscal flow-of-funds audit of 2026-11-14, item 5). The budget books a change in company tax (au_w_bG_cit*AU_TAU_CIT_GAP of GDP) and no
private account pays it: after a company-tax RISE the budget improves, its stabiliser raises household transfers and consumption rises. The row makes
owners pay: resident owners out of household property income (AU_PROPN), in proportion to their share of the distributable surplus, and the foreign
owners of mining out of their income (AU_OWN_N), the rest. FR-BDF lowers dividends with firms' after-tax net lending; EMMA and AUS-M pay owners after
company tax. GAP FORM (X_AU_CITREF: the realised tax gap on history, the no-shock path on the projection; gate au_cti_on).

ROW GI (the same audit, item 4). The budget pays interest on its debt and the country earns interest on its net foreign assets, and neither reaches a
private account. Private net financial assets are national less government, so the private sector's net interest income is what the budget pays plus
what the country earns abroad (AU_PINT, a fraction of GDP, a new identity built from the two interest terms the model already books). It is paid to
households as property income. FR-BDF pays households a rate on their own net financial wealth. GAP FORM (X_AU_PINTREF: the realised term on history,
the all-terms-off no-shock path on the projection; gate au_gi_on).

Both rows leave history, the estimates and the no-shock path where they are. Every anchor is asserted. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_FI.py --root <tree> [--rows CT,GI]  (REFUSED: no --root)')
root = a[1]; rows = ['CT', 'GI']
if '--rows' in a: rows = [r for r in a[a.index('--rows') + 1].split(',') if r]
assert set(rows) <= {'CT', 'GI'} and rows, 'rows are CT and GI'
f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
if 'ROW CT ' in t1 or 'ROW GI ' in t1 or 'X_AU_CITREF' in t2 or 'X_AU_PINTREF' in t2: sys.exit('REFUSED: batch FI is already applied')
assert 'ROW C2 ' in t1, 'apply_FI: batch TR (row C2) must be applied first: row CT edits the owners\' line as row C2 leaves it'

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_FI %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

anc = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
head = r"""% ---- BATCH FI (register 1.-1181): two income flows the budget or the external account books and no private account paid or received.
fpl = regexp(txt, '\n\tAU_PROPN =  [^\n]*;', 'match'); assert(numel(fpl) == 1, 'apply_review_rows BATCH FI: the AU_PROPN line occurs %d times', numel(fpl));
fsr = 'AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M)';   % the resident owners' share of the distributable surplus
"""
row_ct = r"""% ---- ROW CT. A change in company tax (au_w_bG_cit*AU_TAU_CIT_GAP of GDP in the budget) is paid by owners: resident owners out of household property
% income, in proportion to their share of the distributable surplus, and the foreign owners of mining out of their income, the rest. Before the row no
% account paid it, so a company-tax rise RAISED consumption through the budget's stabiliser. Gap form (X_AU_CITREF: the realised tax gap on history, the
% no-shock path on the projection; gate au_cti_on), so history, the estimates and the no-shock path do not move.
fct = 'au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)';
fpl = regexp(txt, '\n\tAU_PROPN =  [^\n]*;', 'match', 'once'); txt = strrep(txt, fpl, [fpl(1:end-1) ' - AU_YEN*' fct '*' fsr ';']);
fon = '-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));'; assert(numel(strfind(txt, fon)) == 1, 'apply_review_rows ROW CT: the end of the owners'' income line');
ion = strfind(txt, fon); lon = txt(find(txt(1:ion) == newline, 1, 'last')+1:ion); assert(startsWith(strtrim(lon), 'AU_OWN_N ='), 'apply_review_rows ROW CT: the term is not on the AU_OWN_N line');
txt = strrep(txt, fon, [fon(1:end-1) '-100*' fct '*(1-' fsr ');']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cti_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cti_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_CITREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_CITREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_cti_on = 1;   // ROW CT: a change in company tax is paid by owners, residents out of property income and the foreign owners of mining out of theirs, gap form (0: paid by no account, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cti_on not assigned');
"""
row_gi = r"""% ---- ROW GI. The budget pays interest on its debt and the country earns interest on its net foreign assets; neither reached a private account. Private
% net financial assets are national less government, so private net interest income (AU_PINT, a fraction of GDP) is the budget's interest term with its
% sign reversed plus the external account's interest term; it is paid to households as property income. A deficit financed at home returns its interest
% to households, one financed abroad does not. Gap form (X_AU_PINTREF: the realised term on history, the all-terms-off no-shock path on the projection;
% gate au_gi_on), so history, the estimates and the no-shock path do not move.
fgv = '(AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN-au_w_G_ss*(au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*exp((-(AU_PITAR_DEV+au_g_y+au_pi_ss))/100)';
assert(numel(strfind(txt, fgv)) == 1, 'apply_review_rows ROW GI: the budget''s interest term occurs %d times', numel(strfind(txt, fgv)));
igv = strfind(txt, fgv); lgv = txt(find(txt(1:igv) == newline, 1, 'last')+1:igv); assert(startsWith(strtrim(lgv), 'AU_B_G ='), 'apply_review_rows ROW GI: the interest term is not on the AU_B_G line');
fnf = '-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100'; assert(numel(strfind(txt, fnf)) == 1, 'apply_review_rows ROW GI: the external account''s interest term');
inf_ = strfind(txt, fnf); lnf = txt(find(txt(1:inf_) == newline, 1, 'last')+1:inf_); assert(startsWith(strtrim(lnf), 'AU_INC_OUT_GAP ='), 'apply_review_rows ROW GI: the term is not on the AU_INC_OUT_GAP line');
fpl = regexp(txt, '\n\tAU_PROPN =  [^\n]*;', 'match', 'once');
txt = strrep(txt, fpl, [fpl(1:end-1) ' + AU_YEN*au_gi_on*(AU_PINT-X_AU_PINTREF);' newline newline sprintf('\t[blockname='''',name=''AU_PINT'']') newline sprintf('\tAU_PINT =  ') '-(' fgv ')+AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100/100;']);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_PINT\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_PINT not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_gi_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gi_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_PINTREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_PINTREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_gi_on = 1;   // ROW GI: households receive the private sector''s net interest income (what the budget pays on its debt plus what the country earns abroad), gap form (0: received by no account, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gi_on not assigned');
"""
t1 = sub(t1, anc, head + (row_ct if 'CT' in rows else '') + (row_gi if 'GI' in rows else '') + anc, 'row text')
# the references on history: the realised series, so both terms are zero there
old = "    assert(all(ismember({'AU_TAU_G_RES', 'AU_VN_M', 'AU_P_C_L', 'AU_P_STAR_L', 'AU_PADJ_C', 'AU_Q_M', 'AU_HH_YPOT'}, db.name)), 'apply_review_rows ROW TR: dbase_updated lacks the resource stabiliser or a leg of the trading-gain term');"
new = ""
if 'CT' in rows:
    new += ("    assert(any(strcmp(db.name, 'AU_TAU_CIT_GAP')), 'apply_review_rows ROW CT: dbase_updated lacks the company-tax gap');\n"
            "    ctx = db.AU_TAU_CIT_GAP.data; ctx(~isfinite(ctx)) = 0; db.X_AU_CITREF = dseries(ctx, db.dates(1), 'X_AU_CITREF');   % ROW CT: the reference is the realised gap, so the term is zero on history\n"
            "    fprintf('apply_review_rows ROW CT: reference history written (company-tax gap last %.6f)\\n', ctx(end));\n")
if 'GI' in rows:
    new += ("    assert(all(ismember({'AU_I_G_GAP', 'AU_PITAR_DEV', 'AU_W_G_GAP', 'AU_YEN', 'AU_NFA_GDP'}, db.name)), 'apply_review_rows ROW GI: dbase_updated lacks a leg of the two interest terms');\n"
            "    giv = @(n) str2double(regexp(txt, ['(?<![A-Za-z0-9_])' n '\\s*=\\s*([-0-9.eE+]+)\\s*;'], 'tokens', 'once')); gil = @(x) [NaN; x(1:end-1)];\n"
            "    gip = [giv('au_i_ss') giv('au_tp_ss') giv('au_w_G_ss') giv('au_g_y') giv('au_pi_ss') giv('au_chi_nfa_i')]; assert(all(isfinite(gip)), 'apply_review_rows ROW GI: a parameter of the interest terms is not a numeric literal in the joint');\n"
            "    gir = (db.AU_I_G_GAP.data + gip(1) + gip(2) + db.AU_PITAR_DEV.data)/100;\n"
            "    gix = -(gir.*(gil(db.AU_W_G_GAP.data) + gip(3)).*gil(db.AU_YEN.data)./db.AU_YEN.data - gip(3)*(gip(1) + gip(2) + db.AU_PITAR_DEV.data)/100.*exp(-(db.AU_PITAR_DEV.data + gip(4) + gip(5))/100)) + gil(db.AU_NFA_GDP.data)*gip(6)*(gip(1) + gip(2))/100/100;\n"
            "    gix(~isfinite(gix)) = 0;   % ROW GI: the reference is the realised term, so the property-income add-on is zero on history\n"
            "    db.AU_PINT = dseries(gix, db.dates(1), 'AU_PINT'); db.X_AU_PINTREF = dseries(gix, db.dates(1), 'X_AU_PINTREF');\n"
            "    fprintf('apply_review_rows ROW GI: reference history written (private net interest income, fraction of GDP, last %.6f)\\n', gix(end));\n")
t1 = sub(t1, old, new + old, 'history fill')
# the references on the projection
old = "    jag = find(strcmp(exon, 'X_AU_AGSREF'), 1); if ~isempty(jag), gnm{end+1} = 'au_ags_on'; end"
new = ""
if 'CT' in rows: new += "    jci = find(strcmp(exon, 'X_AU_CITREF'), 1); if ~isempty(jci), gnm{end+1} = 'au_cti_on'; end   % ROW CT (register 1.-1181): company tax is paid by no account on the reference pass\n"
else: new += "    jci = [];\n"
if 'GI' in rows: new += "    jpn = find(strcmp(exon, 'X_AU_PINTREF'), 1); if ~isempty(jpn), gnm{end+1} = 'au_gi_on'; end   % ROW GI (register 1.-1181): private net interest income reaches no account on the reference pass\n"
else: new += "    jpn = [];\n"
t2 = sub(t2, old, new + old, 'gate')
old = "        if ~isempty(jag)   % REVIEW ROW CO7: farm output less the farm content of farm exports, over trend efficiency, the same quarter"
new = ("        if ~isempty(jci)   % ROW CT (register 1.-1181): the company-tax gap, the same quarter\n"
       "            cq = sref.AU_TAU_CIT_GAP.data; X0(:, jci) = cq(ilast + (1:T));\n"
       "            fprintf('auspac_baseline ROW CT: X_AU_CITREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jci), T, X0(T, jci));\n"
       "        end\n"
       "        if ~isempty(jpn)   % ROW GI (register 1.-1181): private net interest income, the same quarter\n"
       "            pq = sref.AU_PINT.data; X0(:, jpn) = pq(ilast + (1:T));\n"
       "            fprintf('auspac_baseline ROW GI: X_AU_PINTREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jpn), T, X0(T, jpn));\n"
       "        end\n" + old)
t2 = sub(t2, old, new, 'fill')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('apply_FI: rows %s in %s and %s' % (','.join(rows), f1, f2))
