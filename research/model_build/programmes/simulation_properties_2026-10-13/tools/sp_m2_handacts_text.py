#!/usr/bin/env python3
"""sp_m2_handacts_text.py -- ROWS SP.M2 + SP.M9 hand acts (text), after the landing battery SPM2L1 (D0 kill ruled converging, R310; register §1.-952..-960):
disclosure 28; the paper's unemployment (S04), housing-tax (S05), company-tax and Taylor-rule passages (S10, the long-run inflation response now above one),
the prose around the regenerated response tables (S10, S11) and the scoreboard's kill sentence (S11). Values: the live model's (policy_block_report,
SPM2L1's class table). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
rep('auspac/scenario/DISCLOSURES.txt', [
    ("corporate leverage and the two credit spreads are reporting-only (no live reader) and keep their law histories (R301).",
     "corporate leverage and the two credit spreads are reporting-only (no live reader) and keep their law histories (R301). Since rows SP.M2 and SP.M9 "
     "(§1.-952..-960): the GST gap is the indirect-tax rate (GST + sales taxes over nominal consumption) less its mean in each tax regime (R304; 2000Q3, "
     "the transition quarter, a one-off), the company-tax gap company tax over corporate operating surplus (R305), land tax and stamp duty rates on the "
     "household residential stock against a statistical trend (R306; the stamp rate is on the STOCK, about 1/turnover smaller than a transaction rate); the "
     "unemployment rate's history is the ABS rate, the u-gap identity carrying a residual on history (R308; up to 0.87 points; the CES base quarter stays "
     "chosen on the identity's gap), and the Taylor rule re-estimated on it is more persistent with a long-run inflation response just above one; two "
     "dwelling-investment long-run rows after a temporary inflation-target shock converge slowly and are disclosed (R310). Business investment keeps its "
     "one-level industry Denton (q/q growth correlation 0.59 with the national-accounts quarterly total; the reconciliation, R307, made the baseline "
     "unsolvable and waits for the capital-stock row, R309)."),
])
rep(R + 'S04_supply.tex', [
    ("Because $\\gap{u}$ is computed from employment and participation, its history is\n"
     "what the identity implies, not the observed unemployment gap; the two agree closely, and the block report prints the difference\n"
     "rather than filtering it away.",
     "Since row SP.M9 the unemployment rate's history is the ABS rate: $\\gap{u}$'s history is the observed rate less the NAIRU, and the\n"
     "identity carries a residual on history for what employment and participation do not account for (up to 0.87 points, standard\n"
     "deviation 0.35; zero in simulation, where the identity determines the gap). The CES base quarter stays chosen on the identity's gap."),
])
rep(R + 'S05_households.tex', [
    ("property-tax and stamp-duty gaps are AR(1) policy levers with persistence 0.9 and 0.95.",
     "property-tax and stamp-duty gaps are AR(1) policy levers with persistence 0.9 and 0.95; their histories are land taxes and stamp duties\n"
     "as rates on the household residential stock, each against a statistical trend (row SP.M2)."),
])
rep(R + 'S10_fiscal_monetary.tex', [
    ("(\\texttt{AU\\_TAU\\_CIT\\_GAP}), also enters the user cost of business capital",
     "(\\texttt{AU\\_TAU\\_CIT\\_GAP}; its history is company tax over corporate operating surplus, and the GST gap's the indirect-tax rate\n"
     "less its mean in each tax regime, row SP.M2), also enters the user cost of business capital"),
    ("with $\\rho_i$ = \\texttt{au\\_taylor\\_rho} $=0.9525$, $\\phi_\\pi$ = \\texttt{au\\_taylor\\_pi\\_r} $=0.0380$",
     "with $\\rho_i$ = \\texttt{au\\_taylor\\_rho} $=0.9615$, $\\phi_\\pi$ = \\texttt{au\\_taylor\\_pi\\_r} $=0.0416$"),
    ("over 1995Q1--2026Q2 ($T=126$), conditional on the unemployment weight ($t=58.40$ and $t=2.82$), and adopted",
     "over 1995Q1--2026Q2 ($T=126$), conditional on the unemployment weight ($t=59.64$ and $t=3.13$), and adopted"),
    ("The free smoothing, 0.9635 (s.e.\\ 0.019), does not distinguish the reference's 0.9576 ($t=+0.31$); the free\n"
     "inflation weight, 0.0448 (s.e.\\ 0.0142), rejects the reference's reduced-form 0.0127 ($t=+2.25$), so the\n"
     "Australian data want a stronger inflation response than the reference carried; the free unemployment\n"
     "weight, $-0.0120$ (s.e.\\ 0.0117), does not distinguish the carried $-0.0273$ ($t=+1.31$).",
     "The free smoothing, 0.9611 (s.e.\\ 0.018), does not distinguish the reference's 0.9576 ($t=+0.20$); the free\n"
     "inflation weight, 0.0423 (s.e.\\ 0.0138), rejects the reference's reduced-form 0.0127 ($t=+2.14$), so the\n"
     "Australian data want a stronger inflation response than the reference carried; the free unemployment\n"
     "weight, $-0.0226$ (s.e.\\ 0.0137), does not distinguish the carried $-0.0273$ ($t=+0.35$).  Since row SP.M9 the\n"
     "rule is estimated on the observed unemployment gap (it was the labour-accounting identity's gap)."),
    ("inflation gap is $\\phi_\\pi/(1-\\rho_i) \\approx 0.80$, below one, and to a sustained unemployment gap\n"
     "$\\phi_u/(1-\\rho_i)\\approx-0.57$ (per cent per quarter per percentage point of unemployment, about\n"
     "$-2.3$ percentage points at an annual rate).",
     "inflation gap is $\\phi_\\pi/(1-\\rho_i) \\approx 1.08$, just above one (0.80 before row SP.M9), and to a sustained\n"
     "unemployment gap $\\phi_u/(1-\\rho_i)\\approx-0.71$ (per cent per quarter per percentage point of unemployment, about\n"
     "$-2.8$ percentage points at an annual rate)."),
    ("Nominal stability does not come\nfrom a Taylor principle but from the price block's price-level anchor,",
     "Nominal stability does not rest on that\nmarginal Taylor principle but on the price block's price-level anchor,"),
    ("A one-quarter 100 basis point rise lowers GDP by about 0.28 per cent in R0,\n"
     "0.32 in MCE and 0.34 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.12 and 0.12\n"
     "percentage points, inside it.  Unemployment rises by about 0.05 percentage points in R0, 0.06 in HY and\n"
     "0.10 in MCE, below the band's 0.11 in every regime;",
     "A one-quarter 100 basis point rise lowers GDP by about 0.29 per cent in R0,\n"
     "0.35 in MCE and 0.36 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.13 and 0.12\n"
     "percentage points, inside it.  Unemployment rises by about 0.05 percentage points in R0, 0.07 in HY and\n"
     "0.105 in MCE, below the band's 0.11 in every regime;"),
    ("In MCE and HY the yield jumps on impact by about 0.39 and 0.42\n"
     "points, above the band by about 0.11 and 0.14,",
     "In MCE and HY the yield jumps on impact by about 0.44 and 0.47\n"
     "points, above the band by about 0.16 and 0.20 (the more persistent rule of row SP.M9),"),
    ("The real exchange rate appreciates by 0.50 to 0.87 per\ncent, inside its band.",
     "The real exchange rate appreciates by 0.50 to 0.96 per\ncent, inside its band."),
    ("by about 1.00 per cent on impact in R0 and 1.20 per cent at the peak (MCE 1.21, HY 1.20), inside the band.",
     "by about 1.00 per cent on impact in R0 and 1.20 per cent at the peak (MCE 1.20, HY 1.19), inside the band."),
    ("Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.19 in MCE,",
     "Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.18 in MCE,"),
    ("The policy rate rises by\n0.16 to 0.22 points at an annual rate,",
     "The policy rate rises by\n0.16 to 0.23 points at an annual rate,"),
    ("Business\ninvestment rises by about 0.74 per cent in R0, 0.69 in MCE and 0.73 in HY, inside the band in every regime (before\n"
     "row SP.K4 it fell in MCE and HY, and before row SP.K6b in MCE; at the records between rows SP.H2 and SP.M10 it fell in MCE\n"
     "again, by about 0.70 per cent, and the slower user cost of row SP.M5 restored the rise).",
     "Business\ninvestment rises by about 0.74 per cent in R0 and 0.73 in HY, inside the band, and falls by about 0.70 per cent in MCE (before\n"
     "row SP.K4 it fell in MCE and HY, and before row SP.K6b in MCE; at the records between rows SP.H2 and SP.M10 it fell in MCE\n"
     "again, the slower user cost of row SP.M5 restored the rise, and the more persistent policy rule of row SP.M9 removed it: an MCE\n"
     "knife-edge, disclosed)."),
    ("and lowers business investment by about 0.34 per cent in R0 and HY and 0.73 in MCE, and GDP by about 0.03 and\n"
     "0.08 per cent; the class has no band for it.",
     "and lowers business investment by about 0.33 per cent in R0 and HY and 0.74 in MCE, and GDP by about 0.03 and\n"
     "0.08 per cent; the class has no band for it."),
    ("which lowers them by about a fifth in R0 (business investment",
     "which lowers them by about a quarter in R0 (business investment"),
])
rep(R + 'S11_properties.tex', [
    ("Output troughs at about $-0.28$ per cent in R0, $-0.32$ per cent in\n"
     "MCE and $-0.34$ per cent in HY, in quarters 8 to 9 and all inside the class band; business investment falls most, troughing at about\n"
     "$-1.05$ per cent in R0, $-0.71$ per cent in MCE and $-1.23$ per cent in HY two to three quarters later (smaller since row SP.M5's slower user cost), with dwelling investment falling about\n"
     "$0.8$ to $0.9$ per cent in every regime by quarter 8.\n"
     "The real exchange rate appreciates by about $0.5$ to $0.9$ per cent by quarter 7 to 8, exports fall about $0.2$ to $0.3$ per cent and imports\n"
     "about $0.38$ to $0.43$ per cent, all inside their bands.  Year-ended CPI inflation troughs at about $-0.09$ points in R0, $-0.12$ points in\n"
     "MCE and $-0.12$ points in HY",
     "Output troughs at about $-0.29$ per cent in R0, $-0.35$ per cent in\n"
     "MCE and $-0.36$ per cent in HY, in quarter 9 and all inside the class band; business investment falls most, troughing at about\n"
     "$-1.09$ per cent in R0, $-0.83$ per cent in MCE and $-1.32$ per cent in HY two to four quarters later (row SP.M5's slower user cost lowered them, the\n"
     "more persistent policy rule of row SP.M9 raised them again), with dwelling investment falling about\n"
     "$0.8$ to $0.9$ per cent in every regime by quarter 8 to 9.\n"
     "The real exchange rate appreciates by about $0.5$ to $1.0$ per cent by quarter 7 to 8, exports fall about $0.2$ to $0.4$ per cent and imports\n"
     "about $0.42$ to $0.46$ per cent, all inside their bands.  Year-ended CPI inflation troughs at about $-0.09$ points in R0, $-0.13$ points in\n"
     "MCE and $-0.12$ points in HY"),
    ("and about $0.39$ and $0.42$ points on impact in MCE and HY, above the class band; against the Australian event-study\n"
     "range of $0.20$ to $0.40$ points, MCE sits at its upper end and HY just above it.",
     "and about $0.44$ and $0.47$ points on impact in MCE and HY, above the class band; against the Australian event-study\n"
     "range of $0.20$ to $0.40$ points, both sit above its upper end (the more persistent rule of row SP.M9)."),
    ("Consumption troughs at about $-0.27$ per cent in R0 and $-0.28$ per cent in HY,\n"
     "inside the band's $-0.30$ edge, and beyond it at $-0.35$ per cent in MCE;",
     "Consumption troughs at about $-0.30$ per cent in R0, at the band's $-0.30$ edge,\n"
     "and beyond it at $-0.31$ per cent in HY and $-0.41$ per cent in MCE;"),
    ("rises about $0.05$ points in R0, $0.10$ points in MCE and $0.06$ points in HY, all below the band of $0.11$ to $0.22$ points",
     "rises about $0.05$ points in R0, $0.105$ points in MCE and $0.07$ points in HY, all below the band of $0.11$ to $0.22$ points"),
    ("every open D0 row is a standing row with a recorded owner and none is new.",
     "every open D0 row is a standing row with a recorded owner; the two newest, dwelling investment after a temporary\n"
     "inflation-target shock in R0 and HY, are inside tolerance at quarter 200 and still converging, and were ruled converging slow-mode rows (R310)."),
    ("The battery returns no kill.", "Apart from those two rows, ruled under R310, the battery returns no kill."),
])
