#!/usr/bin/env python3
"""apply_NW_ref.py --root <tree> -- row NW's two joint-level corrections (§1.-1124), in row CT's joint patch auspac/model/apply_income_ratio_gap.m:
 (a) the income-reference fix: the wealth law's housing leg reads income net of its no-shock reference, DIS_REP(-1) - X_AU_YHREF(-1), not raw DIS_REP;
 (b) item 5: housing wealth over NOMINAL income, so the housing leg also nets the consumer-to-VA relative price (AU_PH_GAP is real against the VA price,
     income real against the consumer price): rp(-2) - X_AU_PCREF(-1), the same expression and reference the target's real-wealth leg uses, zero on history.
Both behind au_cty_on, the gate auspac_baseline switches off to fill the references, so the all-off path stays the all-on no-shock path.
History: res_AU_WEALTH absorbs the change, res' = res - kappa_nwy*X_AU_YHREF(-1) (the fiscal block's law read raw DIS_REP). Requires apply_NW.py first."""
import sys, pathlib
C = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]); f = C / 'auspac' / 'model' / 'apply_income_ratio_gap.m'
s = f.read_text(encoding='utf-8')
a1 = "n0 = numel(txt); txt = regexprep(txt, '^parameters\\n',"
assert s.count(a1) == 1, 'apply_NW_ref: parameters anchor'
s = s.replace(a1, """anw = 'au_kappa_nwy*AU_YH_DIS_REP(-1)';   % ROW NW (register 1.-1124): the housing leg over nominal income, net of the no-shock references
nwfix = contains(txt, anw);
if nwfix
    assert(numel(strfind(txt, anw)) == 1, 'apply_income_ratio_gap ROW NW: the wealth law''s income term found %d times', numel(strfind(txt, anw)));
    txt = strrep(txt, anw, 'au_kappa_nwy*(au_cty_on*(AU_YH_DIS_REP(-1)-X_AU_YHREF(-1)+(AU_P_C_L(-2)+AU_P_STAR_L(-2)+AU_PADJ_C(-2)-AU_P_QNM_L(-2))/100-X_AU_PCREF(-1)))');
end
""" + a1, 1)
a2 = "db.X_AU_YHREF = dseries(y, db.dates(1), 'X_AU_YHREF'); db.X_AU_PCREF = dseries(rf, db.dates(1), 'X_AU_PCREF');\n"
assert s.count(a2) == 1, 'apply_NW_ref: dbase anchor'
s = s.replace(a2, a2 + """if nwfix   % ROW NW: res_AU_WEALTH RE-COMPUTED from the joint law on history (idempotent: build_joint_pf.m runs this patch on the same dbase again)
    kp = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([^;]+);'], 'tokens', 'once'));
    pr = [kp('au_rho_wlth'), kp('au_kappa_ph'), kp('au_kappa_ihq'), kp('au_kappa_nwy'), kp('au_kappa_debt'), kp('au_kappa_fw'), kp('au_cty_on')];
    assert(all(isfinite(pr)), 'apply_income_ratio_gap ROW NW: a wealth-law parameter not found');
    Lg = @(x) [NaN; x(1:end-1)]; L2 = @(x) [NaN; NaN; x(1:end-2)];
    wg = db.AU_WEALTH_GAP.data; rpd = L2(rp) - Lg(rf);
    lawh = pr(1)*Lg(wg) + (1-pr(1))*(pr(2)*Lg(db.AU_PH_GAP.data) + pr(3)*(log(Lg(db.AU_IH.data)) - Lg(db.AU_IH_O.data)) ...
           - pr(4)*(pr(7)*(Lg(db.AU_YH_DIS_REP.data) - Lg(y) + rpd)) - pr(5)*Lg(db.AU_D2Y_GAP.data) + pr(6)*Lg(db.AU_FWSTOCK_GAP.data));
    rw = wg - lawh; rw(~isfinite(rw)) = 0; db.res_AU_WEALTH = dseries(rw, db.dates(1), 'res_AU_WEALTH');
    fprintf('apply_income_ratio_gap ROW NW: res_AU_WEALTH re-computed on history (sd %.5f; price term on history max |%.2e|)\\n', std(rw), max(abs(rpd(isfinite(rpd) & (1:numel(rpd))' > 2))));
end
""", 1)
f.write_text(s, encoding='utf-8'); print('apply_NW_ref: ok')
