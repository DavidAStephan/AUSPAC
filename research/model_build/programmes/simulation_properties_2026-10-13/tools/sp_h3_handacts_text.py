#!/usr/bin/env python3
"""sp_h3_handacts_text.py -- ROWS SP.H2c + SP.H3 hand acts (text only), after the NO-KILL landing battery SPH3L1 (register §1.-928/-929): disclosure 28
(the CPI components and the consumption deflator on data; the nominal expenditure layer at the ABS IPDs) and paper S08 (history provenance; two sentences
stale since §1.-919 and SP.H2b2), S09/S11 (cells that moved at two decimals on SPH3L1). Usage: sp_h3_handacts_text.py <mining mean> <trough> <quarter>."""
import pathlib, sys
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
MM, MT, MQ = sys.argv[1], sys.argv[2], sys.argv[3]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("The government-consumption and public-investment EXPENDITURE prices are still the non-market VA price (row SP.H3). ",
     "Since row SP.H3 (§1.-929) nominal GDP's expenditure components are valued at their ABS 5206 implicit price deflators on history: government "
     "consumption, public investment, business investment and imports through time-varying price add-factors (the consumption one since IG7a), held at "
     "their launch values on the projection, where each moves with the model's own price (the business-investment and import LAWS stay parked, R282/R283; "
     "the government ones remain the non-market VA price law). Since row SP.H2c (§1.-928) the CPI's food and energy components and the consumption deflator "
     "(core inflation's history) are the ABS data (6401 food; energy = 0.50 automotive fuel + 0.35 electricity + 0.15 gas, the reference's estimation "
     "weights; the 5206 HFCE IPD; the quarterly CPI dataflow ended 2025Q3 and the complete monthly CPI's quarterly growth is spliced on), their laws "
     "carrying the gap in residuals on history (food mean +1.1 %/q: food prices outran the market price the law error-corrects to) that are zero in "
     "simulation; the model CPI aggregate's wedge to the data CPI narrowed (sd 0.58 -> 0.32 %/q). "),
    ("mining investment now falls 2.50 % on average over h1..h12 (trough -3.26 % @Q4, R0, as of rows SP.H2b/H2b2;",
     "mining investment now falls %s %% on average over h1..h12 (trough %s %% @Q%s, R0, as of rows SP.H2c/H3;" % (MM, MT, MQ)),
])
rep(R + 'S08_prices.tex', [
    ("estimate and the launch enough to fail a correctness wall of the forward solution, and the rework is open (disclosure 28).",
     "estimate and the launch enough to fail a correctness wall of the forward solution, and they are parked on their laws by ruling (disclosure 28);\n"
     "in nominal GDP they are valued at the ABS deflators through time-varying price add-factors on history (row SP.H3)."),
    ("exchange rate, with no anchor; it carries no error correction and enters the model only through nominal mining value added.",
     "exchange rate, with no anchor; it carries no error correction and enters the model only through nominal mining value added.  Its\n"
     "commodity elasticity is estimated each vintage on the annual industry accounts ($0.46$ on impact; the reference's $1.22$ was estimated on\n"
     "the bulk export price, an output price), and its history, like the dwelling, non-market and farm VA prices', is the industry accounts'\n"
     "deflator (rows SP.H2b, SP.H2b2)."),
    ("$\\mathit{prod}^{pub} = 0$. Wage inflation runs above the target",
     "$\\mathit{prod}^{pub} = 0$. Its history is the non-market value-added deflator of the industry accounts (row SP.H2b); in nominal GDP,\n"
     "government consumption and public investment are valued at their own ABS deflators (row SP.H3). Wage inflation runs above the target"),
    ("which follows the wage-inflation gap (the dwelling block). Energy",
     "which follows the wage-inflation gap (the dwelling block); its history is the dwelling VA deflator of the industry accounts. Energy"),
    ("in the reference and are written out.} Two reporting equations",
     "in the reference and are written out.} The histories of food and energy inflation are the ABS CPI components (energy at the\n"
     "reference's estimation weights: automotive fuel $0.50$, electricity $0.35$, gas $0.15$), and the history of core inflation --- the\n"
     "consumption deflator --- is the household consumption deflator; each law carries the gap to the data in a residual on history that is\n"
     "zero in simulation (row SP.H2c). Two reporting equations"),
])
rep(R + 'S11_properties.tex', [
    ("business investment falls $1.14$, $0.84$ and $1.13$ per cent", "business investment falls $1.15$, $0.84$ and $1.14$ per cent"),
    ("& consumption $+0.17$ / $-0.09$ / $+0.17$; business $-1.14$ / $-0.84$ / $-1.13$ \\\\", "& consumption $+0.17$ / $-0.09$ / $+0.17$; business $-1.15$ / $-0.84$ / $-1.14$ \\\\"),
    ("policy rate eases $0.15$ to $0.20$ points", "policy rate eases $0.15$ to $0.21$ points"),
    ("INSIDE/OUTSIDE (the SPH2BL1 battery, 2026-10-20, model 6780f56a54b5)", "INSIDE/OUTSIDE (the SPH3L1 battery, 2026-10-21, model 54b06077eb05)"),
    ("auspac/ledger/SPH2BL1.done                   the record battery's scoreboard D0-D5 (landing tier, 2026-10-20)",
     "auspac/ledger/SPH3L1.done                    the record battery's scoreboard D0-D5 (landing tier, 2026-10-21)"),
    ("LR1-LR5 at T = 200 (the SPH2BL1 battery, model 6780f56a54b5)", "LR1-LR5 at T = 200 (the SPH3L1 battery, model 54b06077eb05)"),
    ("the six calibrated legs at 0.5x / 2x (model 6780f56a54b5)", "the six calibrated legs at 0.5x / 2x (model 54b06077eb05)"),
])
rep(R + 'S09_trade.tex', [
    ("& $-0.60$ (Q11)  & $-0.64$ (Q57)  & $-0.63$ (Q59)", "& $-0.61$ (Q11)  & $-0.64$ (Q56)  & $-0.63$ (Q58)"),
])
