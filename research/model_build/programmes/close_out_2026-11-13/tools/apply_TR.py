#!/usr/bin/env python3
"""apply_TR.py --root <tree> [--rows TR,C2] [--ga <value>] -- batch TR (programme CO, 2026-11-15 night; the principal: "we need to continue
working towards a completed, ready to use model, dont pause for review"; the decision put to the principal the same evening with a
recommendation to land).

ROW TR (audit 2, finding F3). The budget pays the public share of a commodity windfall (company tax and royalties) out through its stabiliser, but
the household transfer law nets the resource-driven part of the stabiliser out (AU_TAU_G_GAP - AU_TAU_G_RES, ported), and the consumption target
carries an add-on instead (review row 1.4) that scales consumption by the gain over POTENTIAL OUTPUT, about 55 cents in the dollar; the rest of the
booked payout reaches no account. EMMA and AUS-M return a public windfall through the budget's instrument and so through measured household income;
FR-BDF's, ECB-BASE's and ECB-MC's consumption targets carry measured income only. The row: transfers read the WHOLE stabiliser and the target's
add-on is held on its reference path. GAP FORM (X_AU_TGRREF, the resource-driven stabiliser, and X_AU_TGXREF, the add-on: the realised series on
history, the all-terms-off no-shock path on the projection; gate au_trx_on), so history, the estimates and the no-shock path do not move.

ROW C2 (audit 2, finding C2). The foreign owners' income is paid on the mining surplus NET of depreciation (au_delta_k_m x the mining capital stock
at the business-investment price), as EMMA and AUS-M pay owners. Switch au_owd_on. The owners' reference path is filled from the same equation.

ROW GA4 (--ga). au_ga_theta re-calibrated under row GA's own rule on this batch's landing form, if the control calls for it.

Every anchor is asserted. Refuses without --root; refuses if already applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_TR.py --root <tree> [--rows TR,C2] [--ga <value>]  (REFUSED: no --root)')
root = a[1]; ga = None; rows = ['TR', 'C2']
if '--ga' in a: ga = a[a.index('--ga') + 1]; float(ga)
if '--rows' in a: rows = [r for r in a[a.index('--rows') + 1].split(',') if r]
assert set(rows) <= {'TR', 'C2'} and rows, 'rows are TR and C2'
f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
if 'ROW TR ' in t1 or 'ROW C2 ' in t1 or 'X_AU_TGXREF' in t2: sys.exit('REFUSED: batch TR is already applied')

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_TR %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

anc = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
row_tr = r"""% ---- ROW TR (audit 2, finding F3; register 1.-1179). The budget pays the public share of a commodity windfall (company tax and royalties) out through
% its stabiliser, but the household transfer law netted the resource-driven part of the stabiliser out (AU_TAU_G_GAP - AU_TAU_G_RES, ported) and the
% consumption target carried an add-on instead (review row 1.4), which scales consumption by the gain over POTENTIAL OUTPUT: about 55 cents in the dollar,
% the rest of the booked payout reaching no account. EMMA and AUS-M return a public windfall through the budget's instrument, so through measured household
% income; the reference models' consumption targets carry measured income only. Transfers now read the WHOLE stabiliser and the target's add-on is held on
% its reference path. Gap form (X_AU_TGRREF, the resource-driven stabiliser, and X_AU_TGXREF, the add-on: the realised series on history, the all-terms-off
% no-shock path on the projection; gate au_trx_on), so history, the estimates and the no-shock path do not move.
atr = '(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss'; assert(numel(strfind(txt, atr)) == 2, 'apply_review_rows ROW TR: the netted stabiliser must occur twice (AU_TR_H_FISC and AU_TR_H_REAL_GAP)');
assert(~isempty(regexp(txt, 'AU_TR_H_FISC =  [^\n]*\(AU_TAU_G_GAP\(-1\)-AU_TAU_G_RES\(-1\)\)/au_tau_G_ss', 'once')) && ~isempty(regexp(txt, 'AU_TR_H_REAL_GAP =  [^\n]*\(AU_TAU_G_GAP\(-1\)-AU_TAU_G_RES\(-1\)\)/au_tau_G_ss', 'once')), 'apply_review_rows ROW TR: the netted stabiliser is not on the two transfer lines');
txt = strrep(txt, atr, '(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss');
atg = 'log(1+au_tg_res*(AU_VN_M(-1)/exp((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1))/100)-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1))';
assert(numel(strfind(txt, ['+au_c_tg*' atg])) == 1, 'apply_review_rows ROW TR: the target''s trading-gain term');
itg = strfind(txt, ['+au_c_tg*' atg]); ltg = txt(find(txt(1:itg) == newline, 1, 'last')+1:itg); assert(startsWith(strtrim(ltg), 'AU_HH_OCOR_L ='), 'apply_review_rows ROW TR: the term is not on the AU_HH_OCOR_L line');
txt = strrep(txt, ['+au_c_tg*' atg], '+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)');
itg = strfind(txt, '+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)'); etg = itg + find(txt(itg:end) == newline, 1) - 1;   % the newline that ends the AU_HH_OCOR_L line
txt = [txt(1:etg-1) newline newline sprintf('\t[blockname='''',name=''AU_TGAIN'']') newline sprintf('\tAU_TGAIN =  ') atg ';' txt(etg:end)];
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_TGAIN\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_TGAIN not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_trx_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_trx_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_TGRREF\n\tX_AU_TGXREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_TGRREF / X_AU_TGXREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_trx_on = 1;   // ROW TR: household transfers read the whole budget stabiliser and the target''s trading-gain add-on is held on its reference path, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_trx_on not assigned');
"""
row_c2 = r"""% ---- ROW C2 (audit 2, finding C2; register 1.-1179). The foreign owners' income (ROW CO8.E1) was paid on the mining surplus GROSS of depreciation. It is paid
% on the surplus net of depreciation: au_delta_k_m times the mining capital stock of the quarter before at the business-investment price (EMMA's and AUS-M's
% owners are paid out of income net of depreciation). Switch au_owd_on (0 restores the gross form). The owners' reference path is filled from this equation.
aod = '(1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));'; assert(numel(strfind(txt, aod)) == 1, 'apply_review_rows ROW C2: the owners'' income term');
iod = strfind(txt, aod); lod = txt(find(txt(1:iod) == newline, 1, 'last')+1:iod); assert(startsWith(strtrim(lod), 'AU_OWN_N ='), 'apply_review_rows ROW C2: the term is not on the AU_OWN_N line');
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_delta_k_m\s*=\s*[-0-9.eE+]+\s*;', 'once')), 'apply_review_rows ROW C2: au_delta_k_m is not a numeric literal in the joint');
txt = strrep(txt, aod, '(1-au_chi_cit_gos)*(AU_GOS_M-au_owd_on*au_delta_k_m*exp(AU_KM_L(-1)+(AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100))/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_owd_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_owd_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_owd_on = 1;   // ROW C2: the foreign owners are paid on the mining surplus net of depreciation (0: gross, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_owd_on not assigned');
"""
t1 = sub(t1, anc, (row_tr if 'TR' in rows else '') + (row_c2 if 'C2' in rows else '') + anc, 'row text')
if 'C2' in rows:   # the owners' history carries the same depreciation term (the reference is the realised difference)
    old = "    vy = db.AU_VN_M.data./db.AU_YEN.data; on = 100*pp(1)*((1 - pp(4))*db.AU_GOS_M.data./db.AU_YEN.data - pp(5)*[NaN; vy(1:end-1)]);"
    new = ("    assert(all(ismember({'AU_KM_L', 'AU_P_IB_L', 'AU_P_STAR_L', 'AU_PADJ_IB'}, db.name)), 'apply_review_rows ROW C2: dbase_updated lacks the mining capital stock or the business-investment price');\n"
           "    odg = [pv('au_owd_on') pv('au_delta_k_m')]; assert(all(isfinite(odg)), 'apply_review_rows ROW C2: au_owd_on or au_delta_k_m is not a numeric literal in the joint');\n"
           "    odp = odg(1)*odg(2)*[NaN; exp(db.AU_KM_L.data(1:end-1))].*exp((db.AU_P_IB_L.data + db.AU_P_STAR_L.data + db.AU_PADJ_IB.data)/100);   % ROW C2: mining depreciation at the business-investment price\n"
           "    vy = db.AU_VN_M.data./db.AU_YEN.data; on = 100*pp(1)*((1 - pp(4))*(db.AU_GOS_M.data - odp)./db.AU_YEN.data - pp(5)*[NaN; vy(1:end-1)]);")
    t1 = sub(t1, old, new, 'owners history')
if 'TR' in rows:   # the two references: the realised series, so both terms are zero on history
    old = "    db.AU_YHD = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_YHD');"
    new = ("    assert(all(ismember({'AU_TAU_G_RES', 'AU_VN_M', 'AU_P_C_L', 'AU_P_STAR_L', 'AU_PADJ_C', 'AU_Q_M', 'AU_HH_YPOT'}, db.name)), 'apply_review_rows ROW TR: dbase_updated lacks the resource stabiliser or a leg of the trading-gain term');\n"
           "    trv = @(n) str2double(regexp(txt, ['(?<![A-Za-z0-9_])' n '\\s*=\\s*([-0-9.eE+]+)\\s*;'], 'tokens', 'once')); trl = @(x) [NaN; x(1:end-1)];\n"
           "    trp = [trv('au_chi_cit_gos') + trv('au_chi_roy_vn'), trv('au_tg_rp0')]; assert(all(isfinite(trp)), 'apply_review_rows ROW TR: a trading-gain parameter is not a numeric literal in the joint');\n"
           "    tgx = log(1 + trp(1)*(trl(db.AU_VN_M.data)./exp((trl(db.AU_P_C_L.data) + trl(db.AU_P_STAR_L.data) + trl(db.AU_PADJ_C.data))/100) - trp(2)*trl(db.AU_Q_M.data))./trl(db.AU_HH_YPOT.data)); tgx(~isfinite(tgx)) = 0;\n"
           "    trr = db.AU_TAU_G_RES.data; trr(~isfinite(trr)) = 0;   % ROW TR: the references are the realised series, so both terms are zero on history\n"
           "    db.AU_TGAIN = dseries(tgx, db.dates(1), 'AU_TGAIN'); db.X_AU_TGXREF = dseries(tgx, db.dates(1), 'X_AU_TGXREF'); db.X_AU_TGRREF = dseries(trr, db.dates(1), 'X_AU_TGRREF');\n"
           "    fprintf('apply_review_rows ROW TR: reference histories written (trading-gain term last %.6f, resource stabiliser last %.6f)\\n', tgx(end), trr(end));\n" + old)
    t1 = sub(t1, old, new, 'TR history fill')
    old = "    jag = find(strcmp(exon, 'X_AU_AGSREF'), 1); if ~isempty(jag), gnm{end+1} = 'au_ags_on'; end"
    new = ("    jtx = find(strcmp(exon, 'X_AU_TGXREF'), 1); jtr = find(strcmp(exon, 'X_AU_TGRREF'), 1); if ~isempty(jtx), gnm{end+1} = 'au_trx_on'; end   % ROW TR (register 1.-1179): transfers and the target's add-on take the forms before the row on the reference pass\n" + old)
    t2 = sub(t2, old, new, 'gate')
    old = "        if ~isempty(jag)   % REVIEW ROW CO7: farm output less the farm content of farm exports, over trend efficiency, the same quarter"
    new = ("        if ~isempty(jtx)   % ROW TR (register 1.-1179): the target's trading-gain term and the resource-driven stabiliser, the same quarter\n"
           "            assert(~isempty(jtr), 'auspac_baseline ROW TR: X_AU_TGXREF without X_AU_TGRREF');\n"
           "            tq = sref.AU_TGAIN.data; X0(:, jtx) = tq(ilast + (1:T)); rq = sref.AU_TAU_G_RES.data; X0(:, jtr) = rq(ilast + (1:T));\n"
           "            fprintf('auspac_baseline ROW TR: X_AU_TGXREF and X_AU_TGRREF filled from the all-terms-off no-shock path (Q1 %.6f / %.6f, Q%d %.6f / %.6f)\\n', X0(1, jtx), X0(1, jtr), T, X0(T, jtx), X0(T, jtr));\n"
           "        end\n" + old)
    t2 = sub(t2, old, new, 'fill')
if ga is not None:
    import re
    m = re.findall(r"      'au_ga_theta = ([0-9.]+);   // REVIEW ROW GA: CALIBRATED[^\n]*\n", t1)
    assert len(m) == 1, 'apply_TR GA4: the au_ga_theta line occurs %d times' % len(m)
    i = t1.index("      'au_ga_theta = %s;   // REVIEW ROW GA: CALIBRATED" % m[0]); j = t1.index('\n', i); line = t1[i:j]
    assert '\\n\' ...' in line, 'apply_TR GA4: the line does not end as expected'
    newline_ = line.replace("au_ga_theta = %s;" % m[0], "au_ga_theta = %s;" % ga).replace("\\n' ...", "; ROW GA4: re-calibrated on the model of batch TR [superseded] %s (ROW GA3)\\n' ..." % m[0])
    t1 = t1[:i] + newline_ + t1[j:]
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('apply_TR: rows %s in %s and %s%s' % (','.join(rows), f1, f2, '' if ga is None else '; au_ga_theta = %s (row GA4)' % ga))
