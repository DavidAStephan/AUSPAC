#!/usr/bin/env python3
"""sp_h2a_handacts_text.py -- ROW SP.H2a-(IH,X) hand acts (text only), run after a NO-KILL landing battery: disclosure 28 and paper S08 say the dwelling and
export deflator histories are ABS data, and that business investment and imports are not yet (the W3e rework, register §1.-917). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:70]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("nominal shares are reliable near launch only (§1.-725).",
     "nominal shares are reliable near launch only (§1.-725). Since row SP.H2a (R280/R281, §1.-917/-918) the DWELLING and EXPORT deflator histories are the "
     "ABS 5206 implicit price deflators: the laws keep their carried coefficients and their residuals carry the gap to the data on history (mean +1.45 and "
     "-3.0 %/q -- dwelling prices outran, export prices trailed, the anchor path the laws error-correct to); the residuals are zero in simulation. The "
     "BUSINESS-INVESTMENT and IMPORT deflators still run the ported laws on history: on the data their relative-price trends collapse the user-cost OLS's "
     "long-rate leg (0.70 -> 0.16) and move the launch (output add-factor -0.035 -> -0.113), and the forward model then fails wall W3e; a rework is open."),
])
rep('documentation/rdp/sections/S08_prices.tex', [
    ("the dwelling-investment deflator reads both VA and import inflation, with a ported negative import loading, and a VA weight of\n$0.9626$.",
     "the dwelling-investment deflator reads both VA and import inflation, with a ported negative import loading, and a VA weight of\n$0.9626$. "
     "The dwelling and export deflators' histories are the ABS implicit price deflators (5206 Table 5): the laws keep their\n"
     "carried coefficients and carry the gap to the data in their residuals on history, which average $+1.45$ and $-3.0$ per cent a quarter\n"
     "(dwelling prices outran, export prices trailed, the anchor path the laws error-correct to) and are zero in simulation. The\n"
     "business-investment and import deflators still run their laws on history: on the data their relative-price trends move the user-cost\n"
     "estimate and the launch enough to fail a correctness wall of the forward solution, and the rework is open (disclosure 28)."),
])
