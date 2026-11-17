#!/usr/bin/env python3
"""apply_IHK.py --root <tree> [--psi <value>] -- row IHK (programme CO, 2026-11-16 night), a CANDIDATE for the principal: NOT landed.

ROW IHK, dwelling stock feedback. The dwelling-investment target is a FLOW target (a trend plus a cyclical state). After a period of low building
nothing pulls investment above trend to rebuild the stock: the stock returns only as the shortfall depreciates (0.72 % a quarter, a half-life of
about 24 years), the housing-scarcity state reads the GROWTH gap between population and the stock (it forgets a level shortfall at 0.714 a quarter),
and building responds to rising house prices, not to high ones. That tail is what the forward wall W2 reads when the dwelling response is made
larger (row IHR alone: 1.047e-02 against the bar 1e-2). The row adds a stock term to the target, in gap form:

    AU_IH_TARGET = AU_IH_O + au_ih_hat_w*AU_IH_HAT - au_ihk_on*au_ih_k*(log(AU_KH(-1)) - AU_ELS_L(-1) - X_AU_KHREF)

The stock is measured against the efficiency-labour trend the trend target scales on (a first form measured it against a fixed path and
held the stock back after a PERMANENT supply rise: Check SEC S3, dwellings +0.39 against 0.85..1.15). X_AU_KHREF is the realised value of that ratio a quarter earlier on history and the no-shock path on the projection, so history, the estimates and the
no-shock path do not move. au_ih_k is CALIBRATED: the data's point value (the model's ECM plus the de-trended stock per head: -0.083 a quarter,
t -0.83, over a speed of 0.05 to 0.08) is about 1.5 and is not identified; EMMA and AUS-M carry the feedback through Tobin's q (rents over the
stock), FR-BDF and ECB-BASE through income over the housing stock in the house-price target. Every anchor is asserted. Refuses without --root."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_IHK.py --root <tree> [--psi <value>]  (REFUSED: no --root)')
root = a[1]; psi = a[a.index('--psi') + 1] if '--psi' in a else '1.5'; float(psi)
f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
if 'ROW IHK ' in t1 or 'X_AU_KHREF' in t2: sys.exit('REFUSED: row IHK is already applied')
assert 'X_AU_CITREF' in t1 and 'X_AU_CITREF' in t2, 'apply_IHK: row CT must be applied first (the anchors below are its lines)'

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_IHK %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

anc = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
row = r"""% ---- ROW IHK (candidate, programme CO 2026-11-16 night). The dwelling-investment target is a flow target: after a period of low building nothing
% rebuilds the stock but depreciation. A stock term in the target, gap form (X_AU_KHREF: the realised log stock a quarter earlier on history, the
% no-shock path on the projection; gate au_ihk_on), so history, the estimates and the no-shock path do not move. au_ih_k CALIBRATED, not identified.
ikl = regexp(txt, '\n\tAU_IH_TARGET =  [^\n]*;', 'match'); assert(numel(ikl) == 1, 'apply_review_rows ROW IHK: the AU_IH_TARGET line occurs %d times', numel(ikl));
txt = strrep(txt, ikl{1}, [ikl{1}(1:end-1) '-au_ihk_on*au_ih_k*(log(AU_KH(-1))-AU_ELS_L(-1)-X_AU_KHREF);']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ihk_on\n\tau_ih_k\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ihk_on / au_ih_k not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_KHREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_KHREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ihk_on = 1;   // ROW IHK: the dwelling-investment target carries the dwelling stock, gap form (0: a flow target, the form before the row)\n') ...
      sprintf('au_ih_k = @@PSI@@;   // ROW IHK: CALIBRATED, the target''s loading on the log dwelling stock (the data''s point value about 1.5, not identified)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: the ROW IHK parameters not assigned');
""".replace('@@PSI@@', psi)
t1 = sub(t1, anc, row + anc, 'row text')
old = "    assert(any(strcmp(db.name, 'AU_TAU_CIT_GAP')), 'apply_review_rows ROW CT: dbase_updated lacks the company-tax gap');"
new = ("    assert(all(ismember({'AU_KH', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW IHK: dbase_updated lacks the dwelling stock or the efficiency-labour trend');\n"
       "    khx = [NaN; log(db.AU_KH.data(1:end-1)) - db.AU_ELS_L.data(1:end-1)]; khf = find(isfinite(khx), 1); assert(~isempty(khf), 'apply_review_rows ROW IHK: no finite dwelling stock on history');\n"
       "    khx(~isfinite(khx)) = khx(khf); db.X_AU_KHREF = dseries(khx, db.dates(1), 'X_AU_KHREF');   % ROW IHK: the realised stock a quarter earlier, so the term is zero on history\n"
       "    fprintf('apply_review_rows ROW IHK: reference history written (log dwelling stock over the efficiency-labour trend a quarter earlier, last %.6f)\\n', khx(end));\n")
t1 = sub(t1, old, new + old, 'history fill')
old = "    jci = find(strcmp(exon, 'X_AU_CITREF'), 1); if ~isempty(jci), gnm{end+1} = 'au_cti_on'; end"
new = "    jkh = find(strcmp(exon, 'X_AU_KHREF'), 1); if ~isempty(jkh), gnm{end+1} = 'au_ihk_on'; end   % ROW IHK (candidate): a flow target on the reference pass\n"
t2 = sub(t2, old, new + old, 'gate')
old = "        if ~isempty(jci)   % ROW CT (register 1.-1181): the company-tax gap, the same quarter"
new = ("        if ~isempty(jkh)   % ROW IHK (candidate): the log dwelling stock a quarter earlier\n"
       "            kq = log(sref.AU_KH.data) - sref.AU_ELS_L.data; X0(:, jkh) = kq(ilast + (0:T-1));\n"
       "            fprintf('auspac_baseline ROW IHK: X_AU_KHREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jkh), T, X0(T, jkh));\n"
       "        end\n" + old)
t2 = sub(t2, old, new, 'fill')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('apply_IHK: row IHK (au_ih_k %s) in %s and %s' % (psi, f1, f2))
