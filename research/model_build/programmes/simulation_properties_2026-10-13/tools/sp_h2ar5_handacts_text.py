#!/usr/bin/env python3
"""sp_h2ar5_handacts_text.py -- ROW SP.H2aR5 hand acts (text), after SPH2AR5L1 (NO KILL; D0 24 -> 8; D2' MET; register §1.-988..-990): the import
deflator histories on data (S08), the imports speeds and the NFA long-run rows (S09), and the prose around the regenerated tables (S10, S11), every value
read off SPH2AR5L1's class table and LR report. Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
rep(R + 'S08_prices.tex', [
 ("The dwelling, export and (since row SP.H2aR4) business-investment deflators' histories are the ABS implicit price deflators (5206 Table 5):",
  "The dwelling, export, business-investment (row SP.H2aR4) and import (row SP.H2aR5; non-fuel net of fuel, fuel the 6457 SITC-3 index) deflators'\nhistories are ABS data:"),
 ("import deflators still run their laws on history (with them on data the forward solution fails a correctness wall); on the business-investment\n"
  "deflator's data the user cost's rate leg estimates wrong-signed, so the user cost is calibrated at its earlier estimates (disclosure 28);",
  "on the business-investment\ndeflator's data the user cost's rate leg estimates wrong-signed, so the user cost is calibrated at its earlier estimates, and on the import\n"
  "deflators' data the import speed re-estimates at 0.128 (disclosure 28);"),
])
rep(R + 'S09_trade.tex', [
 ("The speed \\texttt{au\\_ecm\\_pac\\_m} $= 0.0249$ and the lag \\texttt{au\\_m\\_pac\\_L1} $= 0.145$\n"
  "are estimated by OLS in the equation's form over 1995Q1--2026Q2 ($T = 124$) and adopted under the project's rule ($|t| \\ge 1.96$ against\n"
  "zero): the speed at $t = 1.96$ (s.e.\\ $0.0127$), a knife-edge adoption, and the lag at $t = 2.09$.",
  "The speed \\texttt{au\\_ecm\\_pac\\_m} $= 0.128$ and the lag \\texttt{au\\_m\\_pac\\_L1} $= 0.146$\n"
  "are estimated by OLS in the equation's form over 1995Q1--2026Q2 ($T = 124$) and adopted under the project's rule ($|t| \\ge 1.96$ against\n"
  "zero): the speed at $t = 3.51$ (s.e.\\ $0.036$) and the lag at $t = 2.20$, on the import-price data history (row SP.H2aR5; on the earlier\n"
  "law history the speed was a knife-edge $0.0249$, $t = 1.96$)."),
 ("returns slowly: on a 10 per cent appreciation it is $-0.20$ per cent of GDP at $T/2$ and $-0.01$ at $T = 200$ in R0,",
  "returns slowly: on a 10 per cent appreciation it is $-0.25$ per cent of GDP at $T/2$ and $-0.03$ at $T = 200$ in R0,"),
 ("After a temporary inflation-target shock the ratio is still\n$+0.75$ to $+0.79$ per cent of GDP at $T = 200$ in every regime and converging, a standing open long-run row that the slower\n"
  "import speed of row SP.M8 made slower (ruling R315).",
  "After a temporary inflation-target shock the ratio is\n$+0.08$ per cent of GDP at $T = 200$ in R0 and about $+0.19$ to $+0.20$ in MCE and HY, converging (it was $+0.75$ to $+0.79$\n"
  "when the import speed was $0.0249$, ruling R315; row SP.H2aR5 restored the faster speed on data)."),
 ("about 33 to 34 per cent of GDP lower at $T = 200$ in all three regimes, while the income-outflow gap settles near $+0.84$ per cent of\nquarterly GDP.",
  "about 33 to 35 per cent of GDP lower at $T = 200$ in all three regimes, while the income-outflow gap settles near $+0.85$ per cent of\nquarterly GDP."),
])
rep(R + 'S10_fiscal_monetary.tex', [
 ("lowers GDP by about 0.28 per cent in R0,\n0.33 in MCE and 0.35 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.12 and 0.12\npercentage points",
  "lowers GDP by about 0.28 per cent in R0,\n0.34 in MCE and 0.36 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.13 and 0.13\npercentage points"),
 ("The real exchange rate appreciates by 0.50 to 0.97 per\ncent, inside its band.", "The real exchange rate appreciates by 0.50 to 0.96 per\ncent, inside its band."),
 ("by about 1.00 per cent on impact in R0 and 1.19 per cent at the peak (MCE 1.20, HY 1.19), inside the band.",
  "by about 1.00 per cent on impact in R0 and 1.20 per cent at the peak in every regime, inside the band."),
 ("Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.19 in MCE,", "Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.18 in MCE,"),
 ("The policy rate rises by\n0.16 to 0.24 points at an annual rate,", "The policy rate rises by\n0.16 to 0.23 points at an annual rate,"),
 ("investment rises by about 0.74 per cent in R0, 0.71 in MCE and 0.73 in HY, inside the band (before",
  "investment rises by about 0.75 per cent in R0, 0.72 in MCE and 0.74 in HY, inside the band (before"),
 ("0.57 in MCE, and GDP by about 0.02 and\n0.07 per cent;", "0.56 in MCE, and GDP by about 0.02 and\n0.07 per cent;"),
])
rep(R + 'S11_properties.tex', [
 ("Output troughs at about $-0.28$ per cent in R0, $-0.33$ per cent in\nMCE and $-0.35$ per cent in HY, in quarter 9 and all inside the class band;",
  "Output troughs at about $-0.28$ per cent in R0, $-0.34$ per cent in\nMCE and $-0.36$ per cent in HY, in quarters 8 to 9 and all inside the class band;"),
 ("$-1.06$ per cent in R0, $-0.65$ per cent in MCE and $-1.23$ per cent in HY three to four quarters later",
  "$-1.06$ per cent in R0, $-0.65$ per cent in MCE and $-1.22$ per cent in HY three to four quarters later"),
 ("exports fall about $0.2$ to $0.4$ per cent and imports\nabout $0.42$ to $0.47$ per cent, all inside their bands.  Year-ended CPI inflation troughs at about $-0.09$ points in R0, $-0.12$ points in\nMCE and $-0.12$ points in HY",
  "exports fall about $0.2$ to $0.4$ per cent and imports\nabout $0.44$ to $0.49$ per cent, all inside their bands.  Year-ended CPI inflation troughs at about $-0.09$ points in R0, $-0.13$ points in\nMCE and $-0.13$ points in HY"),
 ("Two legs sit outside their bands in some regimes and are disclosed (with MCE business investment, just short of its band, above).  Consumption\n"
  "troughs at about $-0.30$ per cent in R0, inside the band's $-0.30$ edge, and just beyond it in HY ($-0.303$) and at $-0.40$ per cent in MCE;",
  "Two legs sit outside their bands in some regimes and are disclosed (with MCE business investment, just short of its band, above).  Consumption\n"
  "troughs at about $-0.29$ per cent in R0 and $-0.30$ per cent in HY, inside the band's $-0.30$ edge, and beyond it at $-0.40$ per cent in MCE;"),
 ("Of the cells outside, 8 in R0, 8 in MCE and 9\nin HY are cells", "Of the cells outside, 8 in each regime are cells"),
 ("raises GDP by about $1.19$ per\ncent in R0 and HY and $1.20$ per cent in MCE,", "raises GDP by about $1.20$ per\ncent in every regime,"),
 ("Business investment rises in every regime ($+0.74$ per cent in R0, $+0.71$ in MCE and $+0.73$ in HY,",
  "Business investment rises in every regime ($+0.75$ per cent in R0, $+0.72$ in MCE and $+0.74$ in HY,"),
 ("Exports fall by less than the class ($-0.11$ to $-0.25$\nper cent against $-0.28$ to $-0.83$); and the policy rate rises $0.16$ to $0.24$ points",
  "Exports fall by less than the class ($-0.11$ to $-0.23$\nper cent against $-0.28$ to $-0.83$); and the policy rate rises $0.16$ to $0.23$ points"),
 ("A ten per cent real appreciation lowers GDP by about $0.91$ per cent in R0, $0.90$ per cent in MCE and\n$0.91$ per cent in HY, and exports by about $3.0$ per cent",
  "A ten per cent real appreciation lowers GDP by about $1.16$ per cent in R0, $1.11$ per cent in MCE and\n$1.15$ per cent in HY, and exports by about $2.9$ per cent"),
 ("so business investment falls $1.15$, $0.85$ and $1.15$ per cent", "so business investment falls $1.18$, $0.83$ and $1.17$ per cent"),
 ("$0.84$ to $0.86$ points in all three regimes, $0.04$ to $0.06$ points beyond the class band's edge of $-0.80$;",
  "$0.87$ to $0.90$ points in all three regimes, $0.07$ to $0.10$ points beyond the class band's edge of $-0.80$;"),
 ("Consumption moves little ($+0.10$ per cent in R0 and HY, $-0.07$ per cent in MCE), inside a",
  "Imports now rise, by about $0.6$ per cent (they fell $0.4$ per cent while the import deflators ran their laws on history; row SP.H2aR5).\n"
  "Consumption moves little ($+0.07$ per cent in R0 and HY, $+0.08$ per cent in MCE), inside a"),
 ("Dwelling investment falls about $0.31$ per cent in R0 and HY, inside the band", "Dwelling investment falls about $0.35$ per cent in R0 and HY, inside the band"),
 ("and rises $0.31$ per cent in MCE.  The policy rate eases $0.16$ to $0.21$ points,", "and rises $0.36$ per cent in MCE.  The policy rate eases $0.17$ to $0.24$ points,"),
 ("Unemployment rises $0.13$ points in R0 and HY (quarters 6 and 10) and $0.27$ points in MCE (quarter 4),",
  "Unemployment rises $0.15$ points in R0 and HY (quarters 4 to 6) and $0.34$ points in MCE (quarter 4),"),
 ("raises business investment by about $2.2$ to $2.3$ per cent and consumption by about $0.60$ per cent in R0 and HY and $0.74$ per cent in MCE, inside",
  "raises business investment by about $1.9$ to $2.3$ per cent and consumption by about $0.54$ per cent in R0 and HY and $0.69$ per cent in MCE, inside"),
 ("just above the plausibility ceiling of three times the band's lower edge ($0.72$), an open item (disclosure 4).  GDP rises $0.72$ to $0.78$ per cent, about two and a quarter times the\n"
  "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.2$ to $2.6$ per cent",
  "below the plausibility ceiling of three times the band's lower edge ($0.72$) since row SP.H2aR5 --- the open item of rows SP.H2b3 to SP.H2aR4\n"
  "closes (disclosure 4).  GDP rises $0.79$ to $0.87$ per cent, about two and a half times the\n"
  "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.1$ to $2.6$ per cent"),
 ("and the policy rate rises $0.13$ to $0.24$ points, inside the band.", "and the policy rate rises $0.16$ to $0.29$ points, inside the band."),
 ("raises GDP by about $0.10$ per cent at quarter 6 in MCE and HY,", "raises GDP by about $0.09$ per cent at quarter 5 in MCE and HY,"),
 ("Exports rise about $0.34$ per\ncent, at the band's lower edge, and imports about $0.20$ per cent against a band of $0.43$ to $0.57$.",
  "Exports rise about $0.32$ to $0.33$ per\ncent, just below the band's lower edge of $0.34$, and imports about $0.19$ to $0.22$ per cent against a band of $0.43$ to $0.57$."),
 ("and falls slightly in MCE ($-0.09$ per cent) where the class has it rising,", "and falls slightly in MCE ($-0.07$ per cent) where the class has it rising,"),
 ("every open D0 row is a standing row with a recorded owner; the newest, dwelling investment (R310) and the external slow mode --- net\n"
  "foreign assets, the real exchange rate and the government-wealth gap (R315) --- after a temporary inflation-target shock, and MCE capital\n"
  "after a permanent target shift (1.1 times its tolerance), are still converging at quarter 200 and were ruled converging slow-mode rows.",
  "every open D0 row is a standing row with a recorded owner (eight since row SP.H2aR5, which healed sixteen --- among them the external slow\n"
  "mode of ruling R315 and most of the capital family after a temporary inflation-target shock); the remaining rows are converging slow-mode rows."),
 ("Apart from those rows, ruled under R310 and R315, the battery returns no kill.", "Apart from those rows, the battery returns no kill."),
])
print('sp_h2ar5_handacts_text: DONE')
