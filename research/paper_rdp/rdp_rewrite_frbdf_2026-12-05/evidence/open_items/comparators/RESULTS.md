# Appendix K: the six 'not recorded' range ends

Method: read class_bands.txt and make_comparator_table.py; followed the D file
(research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/D_cross_model_irf_comparison.md, which class_bands.txt cites as 'D §1/§2'),
the digitised comparator files in research/comparators/comparator_irfs_2026-09-26/, the register (grep of 0.275, 0.108) and git history.
`git log -S` finds all six values first in commit a9283a8eb (2026-09-03, file then dd_twin/parity/class_bands.txt, lines 26, 34, 47, 58); none was edited since.
No web search was run: the digitised csvs already hold the published figures. Full table: sources.tsv.

| shock / variable | end | verdict |
|---|---|---|
| eps_g exports | low -0.83 | FR-BDF 2019 -0.8257 at Q19 (WP 736 Fig 5.2.4 p.113); ECB-MC NL -0.841 at Q16 (Fig 13 p.68) also rounds near it |
| eps_g exports | high -0.28 | FR-BDF 2026 -0.2811 at Q19 (Fig 4.4.1 p.102) |
| eps_tot_perm GDP | low 0.33 | RSH, RDP 2015-07 Fig 6 p.38, 0.3333 at Q2 |
| eps_tot_perm GDP | high 0.35 | DINGO, RDP 2018-04 App B Fig B1 p.51, text 'around 0.35 per cent' (digitised 0.342) |
| eps_i exports | low -0.95 | NOT ESTABLISHED. No model publishes it. Probably a slip from the ECB-MC GDP range (-0.50..-0.95) in the same table row [inferred] |
| eps_i 10-y yield | high 0.275 | NOT ESTABLISHED as a published value. It is the archived reference's own R1 response (+0.275); published neighbours are ECB 0.27 and FR-BDF 2019 hybrid 0.2757 |

So four ends can be sourced; two cannot, and printing a model for them would be false. The paper should say so (see below).

## Why the generator printed 'not recorded'
attribute() needs a number in the row's source text. These rows say '2.2: FR-BDF, ECB-MC' and '2.4: RSH, DINGO' with no figures; the 10-y row has no ECB number equal to 0.275; the exports row has no -0.95.

## How make_comparator_table.py should read the fix (not edited)
Option A (smallest, no code change): put the numbers in the source text of the four sourceable rows in class_bands.txt (last field only; the other readers use only fields 1-4 and the last), e.g.
- eps_g | exports_pct: `2.2: FR-BDF 2019 -0.826 (Q19), FR-BDF 2026 -0.281 (Q19), ECB-MC -0.59...-0.84 (Q16)`. attribute() then returns 'FR-BDF (2019)' for -0.83 (round(-0.826,2) = -0.83) and 'FR-BDF (2026)' for -0.28. Avoid 'Q19' printed as '@Q19' (clean() strips it either way).
- eps_tot_perm | gdp_pct: `2.4: RSH +0.33 (Fig 6), DINGO +0.35 (Fig B1), TEMPORARY shocks ...`. Note clean() removes 'R\d+' tokens, so write 'RSH' not 'R5'; the figure numbers 6 and B1 do not equal an end.
Option B (code): read sources.tsv. Load it once in build() keyed (shock, leg, 'low'|'high'), and in the loop replace
`who = attribute(e, texts) or single_source(src)` with
`who = attribute(e, texts) or single_source(src) or SRC.get((shock, leg, 'low' if e is lo else 'high'))`
(use an index, not `is`, since lo can equal hi), taking the column `source_model_print` that must be one of the nice names in MODELS ('FR-BDF (2019)', 'FR-BDF (2026)', 'RBA multi-sector DSGE', 'DINGO'). The TSV supplied has prose in the model column; reduce it to those names before use. Do not add the tsv to the sweep without making --check read it too.
For the other two ends no source name should be printed: either leave 'not recorded' and add a footnote, or (better) have the principal rule on the band itself. If rebuilt from the repo's own published values the eps_i exports low end would be -0.56 (FR-BDF 2026 Hybrid) and the 10-y high end 0.28 (ECB-(RE)BASE digitised 0.2837) or 0.27 (as read in D). That is a band change, reached by ruling, not by me.

## Not done
No web confirmation (not needed: values are in the repo's digitised files). Digitised values are chart reads; only RDP 2018-04's 0.35 is a printed text value.
