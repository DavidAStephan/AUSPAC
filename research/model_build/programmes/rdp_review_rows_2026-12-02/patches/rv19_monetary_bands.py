#!/usr/bin/env python3
"""rv19_monetary_bands.py -- ROW RV19 (RDP review D19, comment 274; register 1.-1237). D2 scores the GENERIC class row (the band across the
reference families); the per-regime #REGIME rows stay parsed and unscored (FR-BDF alone, n=1). The two generic monetary rows that came from the
2026-09-02 reads are rebuilt from ONE digitisation, the 2026-09-29 overlay (research/comparators/comparator_overlays_2026-09-29/SUMMARY_peaks.md),
for the ECB families; the FR-BDF and Australian entries are unchanged. Year-ended CPI: ECB-(RE)BASE backward -0.10, backward with UIP MCE -0.17,
full MCE -0.18, hybrid MCE -0.22 (ECB-BASE's -0.34 is ANNUALISED quarterly inflation, not year-ended: excluded) -> -0.22 .. -0.054.
Consumption: ECB-(RE)BASE backward -0.36, with UIP MCE -0.30, full MCE -0.12, hybrid -0.25; ECB-BASE -0.27 / -0.28 -> -0.36 .. -0.12."""
import sys
p = sys.argv[1]; t = open(p).read()
E = [("eps_i          | consumption_pct          | -0.30   | -0.12   | AGREE- | 2.1: ECB, FR-BDF -0.152/-0.171, RSH -0.29, MARTIN contrib -0.145",
      "eps_i          | consumption_pct          | -0.36   | -0.12   | AGREE- | RV19 (RDP review D19, register 1.-1237): ECB families from the 2026-09-29 overlay (ECB-(RE)BASE bwd -0.36, UIP-MCE -0.30, full MCE -0.12, hybrid -0.25; ECB-BASE -0.27/-0.28), FR-BDF -0.152/-0.171, RSH -0.29, MARTIN contrib -0.145 [superseded: -0.30 .. -0.12 from the 2026-09-02 reads]"),
     ("eps_i          | cpi_inflation_yy_pp      | -0.157  | -0.054  | AGREE- | 2.1: FR-BDF -0.054/-0.082, MARTIN -0.105, ECB -0.10...-0.15, DINGO -0.157",
      "eps_i          | cpi_inflation_yy_pp      | -0.22   | -0.054  | AGREE- | RV19 (RDP review D19, register 1.-1237): ECB-(RE)BASE from the 2026-09-29 overlay (bwd -0.10, UIP-MCE -0.17, full MCE -0.18, hybrid MCE -0.22; ECB-BASE's -0.34 is annualised quarterly, excluded), FR-BDF -0.054/-0.082, MARTIN -0.105, DINGO -0.157 [superseded: -0.157 .. -0.054 from the 2026-09-02 reads]")]
for a, b in E:
    assert t.count(a) == 1, a; t = t.replace(a, b)
open(p, 'w').write(t); print('RV19 applied')
