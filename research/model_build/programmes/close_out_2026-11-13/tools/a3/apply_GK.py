#!/usr/bin/env python3
"""apply_GK.py --root <tree> -- programme A3, audit 3 finding 10 (2026-11-17; ruling R448).

ROW GK. The government-consumption target AU_QN_GC_TARGET cumulates non-market potential growth AU_YSTAR_NMK_G, of which au_kappa_qk_g is
PUBLIC-CAPITAL growth, and aggregate potential excludes public capital: so a rise in public investment raised the government-consumption
target (about 0.54 % of GDP of induced consumption spending per 1 % of GDP of sustained public investment, the audit's arithmetic) and
nothing else. FR-BDF and ECB-BASE tie government consumption to long-run output and carry no public-capital channel. The row makes the
target's DEVIATIONS follow aggregate potential growth: the wedge between non-market and aggregate potential growth is held on its reference
path (X_AU_GKREF: realised on history, the all-terms-off no-shock path on the projection; switch au_gk_on). History, the estimates and the
no-shock path do not move. Public capital then has no effect on demand or supply, as in the references (disclosed)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_GK.py')
row = (r"""% ---- ROW GK (programme A3, audit 3 finding 10; ruling R448). The government-consumption target cumulated non-market potential growth, of which
% au_kappa_qk_g is public-capital growth, while aggregate potential excludes public capital: public investment raised the government-consumption
% target and nothing else. The target's deviations now follow aggregate potential growth (FR-BDF, ECB-BASE: government consumption tied to long-run
% output): the wedge between the two growth rates is held on its reference path. Gap form (X_AU_GKREF; gate au_gk_on).
gkl = regexp(txt, '\n\tAU_QN_GC_TARGET =  [^\n]*;', 'match'); assert(numel(gkl) == 1, 'apply_review_rows ROW GK: the AU_QN_GC_TARGET line occurs %d times', numel(gkl)); gkl = gkl{1};
assert(contains(gkl, 'AU_YSTAR_NMK_G*au_chi_gnmk') && contains(gkl, 'diff(AU_YSTAR_L)*(1-au_chi_gnmk)'), 'apply_review_rows ROW GK: the target line is not the form the row was written for');
txt = strrep(txt, gkl, [gkl(1:end-1) '-au_gk_on*au_chi_gnmk*(AU_YSTAR_NMK_G-diff(AU_YSTAR_L)-X_AU_GKREF);']);
""" + g.declare('parameters', ['au_gk_on']) + g.declare('varexo', ['X_AU_GKREF'])
    + g.assign([('au_gk_on = 1;', 'ROW GK: the government-consumption target follows aggregate potential in deviations (0: non-market potential, public capital included, the form before the row)')]))
hist = ("    assert(all(ismember({'AU_YSTAR_NMK_G', 'AU_YSTAR_L'}, db.name)), 'apply_review_rows ROW GK: dbase_updated lacks a leg of the potential-growth wedge');\n"
        "    gkx = db.AU_YSTAR_NMK_G.data - [NaN; diff(db.AU_YSTAR_L.data)]; gkx(~isfinite(gkx)) = 0; db.X_AU_GKREF = dseries(gkx, db.dates(1), 'X_AU_GKREF');   % ROW GK: the realised wedge, so the term is zero on history\n"
        "    fprintf('apply_review_rows ROW GK: reference history written (non-market less aggregate potential growth, last %.6f)\\n', gkx(end));\n")
gate = "    jgk = find(strcmp(exon, 'X_AU_GKREF'), 1); if ~isempty(jgk), gnm{end+1} = 'au_gk_on'; end   % ROW GK (programme A3): the target cumulates non-market potential on the reference pass\n"
fill = ("        if ~isempty(jgk)   % ROW GK (programme A3): the wedge between non-market and aggregate potential growth, the same quarter\n"
        "            gq = sref.AU_YSTAR_NMK_G.data; ysq = sref.AU_YSTAR_L.data; X0(:, jgk) = gq(ilast + (1:T)) - (ysq(ilast + (1:T)) - ysq(ilast + (1:T) - 1));\n"
        "            fprintf('auspac_baseline ROW GK: X_AU_GKREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jgk), T, X0(T, jgk));\n"
        "        end\n")
g.apply(root, 'GK', 'X_AU_GKREF', row, hist, gate, fill)
