#!/usr/bin/env python3
"""apply_11_12.py -- ROW 11.12 (scheduled at 9.3, §1.-423): the 10-year rate becomes a CLASS-TABLE leg, so the two banded i10y rows
(class_bands.txt: eps_i/i10y_ann_pp FR-BDF 0.108..0.275 with #REGIME rows; i10y_ann_pp@AU 0.20..0.40) finally have a cell to score.
CLASS-TABLE ONLY: shock_legs.m's LEGS table is shared with the equivalence battery, which reads certificate columns, and the certificate
carries no 10-year column -- so the leg is appended inside class_table_probe.m, never to shock_legs.m. Object = monetary_irf.m's own
class-band scoring (`x = 4*auspac_i10y_peak`, annualised pp from AU_I10Y_GAP in %/q). P1 is restated: shock_legs' legs must be the table's
PREFIX and every extra leg must be on the explicit CT_ONLY list (a guard that an unintended leg cannot ride in). The R0 leg loop reads a
certificate column only when the certificate HAS it. Also adds the leg's label to make_auspac_regime_table.py. ⚠ Moves D2's denominator ONCE.
Usage: python3 apply_11_12.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
CT = os.path.join(REPO, 'auspac', 'probes', 'class_table_probe.m')
TT = os.path.join(REPO, 'auspac', 'aux', 'make_auspac_regime_table.py')
E_CT = [
("[LEGS0, SHADOW0] = shock_legs(rs0);\n",
 "[LEGS0, SHADOW0] = shock_legs(rs0);\n"
 "% ⭐ ROW 11.12 (2026-09-14): CLASS-TABLE-ONLY legs, appended here and NEVER to shock_legs.m (shared with the equivalence battery, whose\n"
 "% certificate has no 10-year column). The object is monetary_irf.m's own class-band scoring: 4*AU_I10Y_GAP, annualised pp.\n"
 "CT_ONLY = {'i10y_ann_pp'};\n"
 "LEGS0(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rs0).data - b.AU_I10Y_GAP(rs0).data)};\n"),
("        if HASCSV(k)\n            C = CTAB{k}; cv = C.(cname); HC = height(C);",
 "        if HASCSV(k) && ismember(cname, CTAB{k}.Properties.VariableNames)   % ROW 11.12: a CT_ONLY leg has no certificate column\n            C = CTAB{k}; cv = C.(cname); HC = height(C);"),
("[LEGSf, SHADOWf] = shock_legs(rsF);\n",
 "[LEGSf, SHADOWf] = shock_legs(rsF);\n"
 "LEGSf(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rsF).data - b.AU_I10Y_GAP(rsF).data)};   % ROW 11.12, CT_ONLY\n"),
("p1_pass = isequal(p1_names, LEGNAMES) && ~isempty(p1_battery_names) && ...",
 "% ROW 11.12: shock_legs' legs must be the table's PREFIX, and every extra leg must be on CT_ONLY (no unintended leg can ride in).\n"
 "p1_pass = numel(LEGNAMES) >= numel(p1_names) && isequal(p1_names(:), LEGNAMES(1:numel(p1_names))) && ...\n"
 "          all(ismember(LEGNAMES(numel(p1_names)+1:end), CT_ONLY)) && ~isempty(p1_battery_names) && ..."),
]
E_TT = [("    'policy_rate_ann_pp': 'Policy rate (pp ann.)', 'real_exchange_rate_pct': 'Real exchange rate (\\\\%)',\n}",
         "    'policy_rate_ann_pp': 'Policy rate (pp ann.)', 'real_exchange_rate_pct': 'Real exchange rate (\\\\%)',\n    'i10y_ann_pp': '10-year rate (pp ann.)',   # ROW 11.12\n}")]
def run(path, edits, ap):
    s = open(path, encoding='utf-8').read(); n = 0
    for a, b in edits:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:60])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if ap: open(path, 'w', encoding='utf-8').write(s)
    return n
ap = '--apply' in sys.argv
n = run(CT, E_CT, ap) + run(TT, E_TT, ap)
print('%s %d' % ('APPLIED' if ap else 'DRY RUN', n))
