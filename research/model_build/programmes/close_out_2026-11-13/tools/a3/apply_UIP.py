#!/usr/bin/env python3
"""apply_UIP.py --root <tree> -- programme A3, audit 3 finding 11 (ruling R448; design specs/a3/TRADE.md X1).

ROW UIP. R0's exchange-rate present value AU_PV_I_UIP is a frozen literal minted on the REFERENCE's US policy rule, in which the US output gap
was a fraction. Since row RV2.2 the live rule reads the gap in percent with no bridge, so the literal's US leg prices one hundredth of the
rule the model simulates: a US-gap shock moved the R0 exchange rate about a fifth as far as the forward regimes, which price the live rule.
The row adds the missing part of the US leg in gap form:
    + au_uipus_on*au_uip_us_x*(AU_BS_YHAT_US(-1) - X_AU_BSYUSREF)
au_uip_us_x is DERIVED from the live rule's own coefficients, so it cannot go stale when they change:
    the US leg on the live rule, per percent of gap:  -wt*(au_alpha_i_us*M12 + au_beta_i_us*(M22 - 1))
    M22 = 1/(1 - b*0.8954),  M12 = b*au_kappa_pi_us/((1 - b*au_lambda_pi_us)*(1 - b*0.8954)),  wt 0.08, b 0.92 (the literal's own, build_pv_var.m)
    less the part the literal already carries, -0.193823687246/100 (the reference rule's leg under the /100 the literal applies).
At the reference's coefficients (0.5, 0.5) it is -0.191885450374, the design's number; the literal's own loading -0.042706705601 is reproduced
by the split to 1e-12 (dev_patch_tr_uip.py asserts it). 0.8954 is the belief law's own AR (AU_BS_YHAT_US, a literal in the joint).
X_AU_BSYUSREF = AU_BS_YHAT_US(-1): realised on history, the all-terms-off no-shock path on the projection; so history, the residuals, the
exchange-rate estimates and the no-shock path do not move, and only a US-gap shock sees the term. The forward regimes replace the whole
equation (build_joint_mce.m), so MCE and HY are untouched."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_UIP.py')
X = "-(0.08)*(au_alpha_i_us*(0.92*au_kappa_pi_us/((1-0.92*au_lambda_pi_us)*(1-0.92*0.8954)))+au_beta_i_us*(1/(1-0.92*0.8954)-1))+0.193823687246/100"
row = (r"""% ---- ROW UIP (programme A3, audit 3 finding 11; ruling R448). R0's exchange-rate present value is a frozen literal minted on the reference's US
% rule, where the US gap was a fraction; the live rule reads it in percent (row RV2.2), so the literal's US leg priced a hundredth of the rule
% the model simulates. The missing part is added in gap form (X_AU_BSYUSREF = the lagged belief US gap; gate au_uipus_on); its loading is DERIVED
% from the live rule's coefficients. The forward regimes replace this equation, so they do not read the term.
upl = regexp(txt, '\n\tAU_PV_I_UIP =  [^\n]*;', 'match'); assert(numel(upl) == 1, 'apply_review_rows ROW UIP: the AU_PV_I_UIP law occurs %d times', numel(upl)); upl = upl{1};
assert(numel(strfind(upl, 'AU_BS_YHAT_US(-1)/100*0.042706705601')) == 1, 'apply_review_rows ROW UIP: the literal''s US-gap loading is not the one the split was derived from');
assert(numel(strfind(txt, sprintf('\n\tAU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;'))) == 1, 'apply_review_rows ROW UIP: the belief US-gap law is not the AR(0.8954) the loading is derived on');
txt = strrep(txt, upl, [upl(1:end-1) '+au_uipus_on*au_uip_us_x*(AU_BS_YHAT_US(-1)-X_AU_BSYUSREF);']);
""" + g.declare('parameters', ['au_uipus_on', 'au_uip_us_x']) + g.declare('varexo', ['X_AU_BSYUSREF'])
    + g.assign([('au_uipus_on = 1;', 'ROW UIP: the R0 exchange-rate present value prices the live US rule (0: the frozen literal alone)'),
                ('au_uip_us_x = %s;' % X, 'ROW UIP: DERIVED, the live rule US leg per percent of gap less the part the literal carries')]))
hist = ("    assert(any(strcmp(db.name, 'AU_BS_YHAT_US')), 'apply_review_rows ROW UIP: dbase_updated lacks AU_BS_YHAT_US');\n"
        "    upe = db.AU_BS_YHAT_US.data; upx = [NaN; upe(1:end-1)]; upx(~isfinite(upx)) = 0; db.X_AU_BSYUSREF = dseries(upx, db.dates(1), 'X_AU_BSYUSREF');   % ROW UIP: X(t) = AU_BS_YHAT_US(t-1), so the term is zero on history\n"
        "    fprintf('apply_review_rows ROW UIP: reference history written (the lagged belief US gap, last %.6f)\\n', upx(end));\n")
gate = "    jup = find(strcmp(exon, 'X_AU_BSYUSREF'), 1); if ~isempty(jup), gnm{end+1} = 'au_uipus_on'; end   % ROW UIP (programme A3): the literal alone on the reference pass\n"
fill = ("        if ~isempty(jup)   % ROW UIP (programme A3): the lagged belief US gap\n"
        "            eq = sref.AU_BS_YHAT_US.data; X0(:, jup) = eq(ilast + (1:T) - 1);\n"
        "            fprintf('auspac_baseline ROW UIP: X_AU_BSYUSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jup), T, X0(T, jup));\n"
        "        end\n")
# the forward regimes replace the whole AU_PV_I_UIP equation, which leaves the reference exogenous unread there: a declared, unused varexo is a
# Dynare error, so the forward generator drops the declaration where it replaces the equation (the R370 / X_AU_PIWEDGE_L precedent)
f3 = os.path.join(root, 'auspac', 'model', 'build_joint_mce.m'); t3 = open(f3, encoding='utf-8').read()
anc = "    fin.uipline = hitu;\n"
assert t3.count(anc) == 1 and 'X_AU_BSYUSREF' not in t3, 'apply_UIP: build_joint_mce.m anchor (%d) or the row is already there' % t3.count(anc)
t3 = t3.replace(anc, anc +
    "    kxu = find(strcmp(strtrim(lines), 'X_AU_BSYUSREF'));   % ROW UIP (programme A3): the row's one reader is the R0 literal replaced above; a declared, unused varexo is a Dynare error\n"
    "    assert(numel(kxu) <= 1, 'build_joint_mce ROW UIP: expected at most ONE X_AU_BSYUSREF declaration, found %d', numel(kxu)); lines(kxu) = [];\n")
# ... and the by-name exogenous map of the forward solves must be told the drop is legitimate (pf_x_drop.m, R370's list), or pf_map_auspac asserts
f4 = os.path.join(root, 'auspac', 'model', 'pf_x_drop.m'); t4 = open(f4, encoding='utf-8').read()
anc4 = "d = {'X_AU_PIWEDGE_L', 'X_AU_PIWEDGE'};"
assert t4.count(anc4) == 1 and 'X_AU_BSYUSREF' not in t4, 'apply_UIP: pf_x_drop.m anchor (%d) or the row is already there' % t4.count(anc4)
t4 = t4.replace(anc4, "d = {'X_AU_PIWEDGE_L', 'X_AU_PIWEDGE', 'X_AU_BSYUSREF'};   % ROW UIP (programme A3): the reference of the R0 exchange-rate literal's US leg; MCE and HY replace that equation (build_joint_mce.m)\n% [before ROW UIP] the first two:")
g.apply(root, 'UIP', 'X_AU_BSYUSREF', row, hist, gate, fill)
open(f4, 'w', encoding='utf-8').write(t4)
open(f3, 'w', encoding='utf-8').write(t3); print('row UIP: the forward generator drops the unread declaration (%s)' % f3)
