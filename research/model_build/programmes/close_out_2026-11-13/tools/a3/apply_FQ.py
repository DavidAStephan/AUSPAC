#!/usr/bin/env python3
"""apply_FQ.py --root <tree> -- ROW FQ (audit 2 finding C1; the principal 2026-11-19, "ok, get started" on the next-steps list after R455).
THE EQUILIBRIUM REAL EXCHANGE RATE READS MINING CAPACITY AT A WEIGHT, NOT AT ONE.

THE DEFECT. Row XC (R429a, register 1.-1161) gave the FEER the fundamental
    (AU_WDR_DD - AU_WDR_DD_BAR) - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR)
where AU_QM_TREND detrends home supply (on history AU_ELSQ_BAR = AU_ELS_L - AU_QM_TREND; on every no-shock path the bracket is zero). So
AU_QM_TREND does two jobs: the trend the relative-supply term is measured against, and mining capacity (AU_Q_M reads it at 1 - au_x_qm_leff
= 0.51). A step in mining capacity therefore enters the FEER one for one, as if the whole economy's relative supply had moved: +5 % mining
trend appreciates the equilibrium rate 0.589 x 5 = 2.95 % (audit 2, FINDINGS.md C1). No class-table arm moves AU_QM_TREND; the extra arm
eps_qm_trend does, and the -11.7 % of GDP net foreign assets the register measured (1.-1174) is it.

THE ROW. One gap-form term in the FEER line:
    ... - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR) - au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND - X_AU_QMREF)
X_AU_QMREF is AU_QM_TREND's own path on history and on the projection (the row BW idiom: auspac_baseline copies the exogenous's projection),
so the term is zero on history, on every no-shock path and on every arm that does not shift mining capacity: the class table cannot move.
On a mining-capacity step the FEER now reads it at au_feer_qm (1 before the row). Switch au_feer_qm_on (0 = the model before the row);
au_feer_qm from the environment A3_FQ_W (default 0: the FEER reads relative supply only, the external-balance effect of more resource
exports is left to the trade balance and the net-foreign-asset leg). Every object is FRACTION class (log levels)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_FQ.py')
W = os.environ.get('A3_FQ_W', '0'); float(W)

row = (r"""% ---- ROW FQ (audit 2 finding C1; register entry of the landing). The FEER's relative-supply term is measured against AU_QM_TREND, which is
% also mining capacity, so a mining-capacity step entered the equilibrium rate one for one. A gap-form term reads the step at au_feer_qm instead
% (X_AU_QMREF: AU_QM_TREND's own path, so the term is zero on history, on every no-shock path and on every arm that leaves mining capacity alone; gate au_feer_qm_on).
fql = regexp(txt, '\n\tAU_FEER_L =  [^\n]*;', 'match'); assert(numel(fql) == 1, 'apply_review_rows ROW FQ: the AU_FEER_L line occurs %d times', numel(fql)); fql = fql{1};
assert(endsWith(fql, '-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR));'), 'apply_review_rows ROW FQ: the FEER line is not the form the row was written for');
txt = strrep(txt, fql, [fql(1:end-2) '-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF));']);
""" + g.declare('parameters', ['au_feer_qm_on', 'au_feer_qm']) + g.declare('varexo', ['X_AU_QMREF'])
    + g.assign([('au_feer_qm_on = 1;', 'ROW FQ: the FEER reads a mining-capacity step at au_feer_qm, gap form (0: at one, the form before the row)'),
                ('au_feer_qm = %s;' % W, "ROW FQ: the FEER's weight on a mining-capacity step (0: relative supply only; the resource-export effect runs through the trade balance and net foreign assets)")]))
hist = ("    assert(any(strcmp(db.name, 'AU_QM_TREND')), 'apply_review_rows ROW FQ: dbase_updated lacks the mining capacity trend');\n"
        "    db.X_AU_QMREF = dseries(db.AU_QM_TREND.data, db.dates(1), 'X_AU_QMREF');   % ROW FQ: the mining trend's own history, so the row's term is zero there\n"
        "    fprintf('apply_review_rows ROW FQ: reference history written (the mining capacity trend, last %.6f)\\n', db.AU_QM_TREND.data(end));\n")
gate = "    % ROW FQ (audit 2 C1): X_AU_QMREF is set BEFORE innov0 is built (above), so the reference pass sees it; it needs no gate\n"
fill = "        % ROW FQ (audit 2 C1): X_AU_QMREF is the exogenous's own projection, set before innov0, not filled from the reference pass\n"
g.apply(root, 'FQ', 'X_AU_QMREF', row, hist, gate, fill)
# The reference is set where the projection's exogenous matrix is final and BEFORE innov0 (the reference pass simulates innov0). Row BW's idiom
# (the gate block, after innov0) would leave the reference pass reading the launch value: harmless for BW's flat wedge, NOT for a trending
# exogenous (first workspace test, evidence/a3/fq/fq_check.log: the no-shock path drifted through every reference the pass fills).
f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
a = "\ninnov0 = dseries(X0, last+1, exon);\n"
assert t2.count(a) == 1, 'apply_FQ: the first innov0 line occurs %d times' % t2.count(a)
t2 = t2.replace(a, "\njfq = find(strcmp(exon, 'X_AU_QMREF'), 1); if ~isempty(jfq), X0(:, jfq) = X0(:, strcmp(exon, 'AU_QM_TREND')); "
                "fprintf('auspac_baseline ROW FQ: X_AU_QMREF = the mining trend''s own projection (Q1 %.6f, Q%d %.6f)\\n', X0(1, jfq), T, X0(T, jfq)); end"
                "   % ROW FQ (audit 2 C1): before innov0, so the reference pass reads it" + a)
open(f2, 'w', encoding='utf-8').write(t2)
print('row FQ: the reference set before innov0 in', f2)
