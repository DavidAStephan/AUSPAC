#!/usr/bin/env python3
"""rv17_r0_own_extremum.py -- ROW RV17 (RDP review D17, comment 215; register 1.-1237): class_table_probe.m scores R0 on ITS OWN extremum over the
window W (as MCE and HY are scored), never on the Q200 level when the certificate's peak is late; the Q200 level is kept beside it as 'lr'.
Applied to the LIVE probe after the RDRL1 landing tail (an instrument change must not ride in a model battery)."""
import sys
p = sys.argv[1]; t = open(p).read()
a = "            if ph_un, cref = clr; tref = x(end); qused = HC;\n            else,     cref = cp;  [~, tq] = max(abs(x)); tref = x(tq); qused = cq;\n            end\n"
b = ("            % ROW RV17 (RDP review 2026-12-02, comment 215, D17; register 1.-1237): R0 is scored on ITS OWN extremum over the window W, as MCE and HY are, whatever\n"
     "            % the certificate's peak quarter; the Q200 level is kept as 'lr' (a long-run read, the D0 probe's business). [superseded: when the certificate peaked\n"
     "            % late (ph_un) R0 was scored at x(end), its Q200 LEVEL, so D3 compared a long-run level with the other regimes' peaks: the pinned R0 eps_wdr GDP\n"
     "            % disagreement was that artefact and R0 eps_tot_perm's policy-rate disagreement was hidden by it]\n"
     "            [~, tq] = max(abs(x(1:W))); tref = x(tq);\n"
     "            if ph_un, cref = clr; qused = tq;\n"
     "            else,     cref = cp;  qused = cq;\n"
     "            end\n")
assert t.count(a) == 1, 'anchor'; t = t.replace(a, b)
a2 = "            if ph_un, tqq = NaN; else, tqq = tq; end\n"
assert t.count(a2) == 1, 'anchor 2'; t = t.replace(a2, "            tqq = tq;   % ROW RV17: AUSPAC's own argmax in every case [superseded: NaN when ph_un]\n")
a3 = "'cert', cref, 'certq', cq, 'has_csv', true, 'boundary', false, 'tq', tqq, 'lead', lv0, 'leadq', lq0);"
assert t.count(a3) == 1, 'anchor 3'; t = t.replace(a3, "'cert', cref, 'certq', cq, 'has_csv', true, 'boundary', (tq==W), 'tq', tqq, 'lead', lv0, 'leadq', lq0, 'lr', x(end));")
a4 = "'cert', NaN, 'certq', NaN, 'has_csv', false, 'boundary', (tq==W), 'tq', tq, 'lead', lv0, 'leadq', lq0);"
assert t.count(a4) == 1, 'anchor 4'; t = t.replace(a4, a4[:-2] + ", 'lr', x(end));")
open(p, 'w').write(t); print('RV17 applied to', p)
