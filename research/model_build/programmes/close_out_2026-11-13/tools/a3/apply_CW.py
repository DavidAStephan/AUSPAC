#!/usr/bin/env python3
"""apply_CW.py --root <tree> -- programme A3, audit 3 finding 7 (2026-11-17; ruling R448; design specs/a3/CL.md F7).

ROW CW. Consumption's short-run wage-and-transfer leg reads the CHANGE of AU_WT_H_REAL_GAP, real after-tax labour income over the
efficient-labour trend AU_ELS_L. When the trend steps (a permanent rise in population, participation, trend hours or efficiency, a fall in
trend unemployment) the gap falls by the step although no income fell, and consumption fell 0.27 % at Q2 in R0 and HY while it rose in MCE.
FR-BDF 2026 eq. 35 reads real wage-and-transfer growth less a smooth trend growth; ECB-BASE eq. 7 actual income growth. The row adds the
trend's own change back, less its reference path: the leg reads actual real labour-income growth less the trend growth of the no-shock path.
X_AU_DELSREF is the trend's lagged change (realised on history, the all-terms-off no-shock path on the projection; switch au_cwg_on).
AU_ELS_L reads only exogenous variables, so every temporary shock leaves the term at zero: those responses do not change at all."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_CW.py')
row = (r"""% ---- ROW CW (programme A3, audit 3 finding 7; ruling R448). The consumption host's wage-and-transfer leg read the change of a gap whose TREND steps
% on a permanent labour-supply or efficiency shock, so consumption fell although no income fell. The leg now reads actual real labour-income growth
% less the trend growth of the no-shock path (FR-BDF 2026 eq. 35: growth less a smooth trend growth): the trend's own change is added back, less its
% reference. Gap form (X_AU_DELSREF = the lagged change of AU_ELS_L; gate au_cwg_on). AU_ELS_L reads only exogenous variables, so on every temporary
% shock the term is zero.
cwl = regexp(txt, '\n\tdiff\(log\(AU_HH_COR\)\) =  [^\n]*;', 'match'); assert(numel(cwl) == 1, 'apply_review_rows ROW CW: the AU_HH_COR host occurs %d times', numel(cwl)); cwl = cwl{1};
cwo = 'alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))'; assert(numel(strfind(cwl, cwo)) == 1, 'apply_review_rows ROW CW: the wage leg occurs %d times in the host', numel(strfind(cwl, cwo)));
txt = strrep(txt, cwl, strrep(cwl, cwo, 'alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))'));
""" + g.declare('parameters', ['au_cwg_on']) + g.declare('varexo', ['X_AU_DELSREF'])
    + g.assign([('au_cwg_on = 1;', 'ROW CW: the consumption wage leg nets the trend step (0: the change of the gap, the form before the row)')]))
hist = ("    assert(any(strcmp(db.name, 'AU_ELS_L')), 'apply_review_rows ROW CW: dbase_updated lacks AU_ELS_L');\n"
        "    cwe = db.AU_ELS_L.data; cwx = [NaN; NaN; cwe(2:end-1) - cwe(1:end-2)]; cwx(~isfinite(cwx)) = 0; db.X_AU_DELSREF = dseries(cwx, db.dates(1), 'X_AU_DELSREF');   % ROW CW: X(t) = ELS(t-1) - ELS(t-2), so the term is zero on history\n"
        "    fprintf('apply_review_rows ROW CW: reference history written (the lagged change of AU_ELS_L, last %.6f)\\n', cwx(end));\n")
gate = "    jcw = find(strcmp(exon, 'X_AU_DELSREF'), 1); if ~isempty(jcw), gnm{end+1} = 'au_cwg_on'; end   % ROW CW (programme A3): the wage leg reads the gap's change on the reference pass\n"
fill = ("        if ~isempty(jcw)   % ROW CW (programme A3): the lagged change of the efficient-labour trend\n"
        "            eq = sref.AU_ELS_L.data; X0(:, jcw) = eq(ilast + (1:T) - 1) - eq(ilast + (1:T) - 2);\n"
        "            fprintf('auspac_baseline ROW CW: X_AU_DELSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jcw), T, X0(T, jcw));\n"
        "        end\n")
g.apply(root, 'CW', 'X_AU_DELSREF', row, hist, gate, fill)
