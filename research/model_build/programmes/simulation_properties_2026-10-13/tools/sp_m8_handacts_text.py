#!/usr/bin/env python3
"""sp_m8_handacts_text.py -- ROWS SP.M8 + SP.LA1 + SP.L4 hand acts (SP.LA1 = audit item L1; named SP.L1 until §1.-970) (text), after the landing battery SPM8L1 (D0 kill ruled converging, R315;
register §1.-961..-969): disclosure 28 (the capital stocks anchored at June 2025, the imports knife-edge adoption, the 10-year gap against the
model's anchor, the external block on data, the slower external mode); disclosure 33 and the paper's 'below one' sentences (stale since row SP.M9,
missed at SPM2L1's hand acts); the user cost (S06, S10), the imports speeds and the external accounts (S09), the prose around the regenerated
response tables (S10, S11), the scoreboard's kill sentence (S11) and the shock count (183 -> 184, res_AU_NFA_BAR). Values: the live model's
(model_facts, financial/imports block reports, SPM8L1's class table, lr_neutrality and calibrated-leg reports). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("unsolvable and waits for the capital-stock row, R309).",
     "unsolvable and waits for the capital-stock row, R309). Since rows SP.M8, SP.LA1 and SP.L4 (§1.-961..-969): the business, dwelling and "
     "non-mining capital stocks keep their exact perpetual-inventory identity but are anchored at June 2025 to their own ABS 5204 sector stocks and "
     "back-cast by the identity's inverse (R311; the first-quarter levels move by factors 0.74, 1.23 and 1.37), and on that history the imports "
     "error-correction speed estimates at t 1.96 and is adopted under R89, a knife-edge (0.048 -> 0.025, not distinguishable from the carried value; "
     "lag 0.080 -> 0.145); the 10-year yield gap's history is measured against the cash-rate anchor plus the steady-state term premium (R312), and the "
     "user-cost law re-estimated on it is slower (persistence 0.89, long-run gain on the 10-year yield 0.62); the external block's history is ABS "
     "5302 data in per cent of quarterly GDP -- net foreign assets (less their mean) against their own HP trend, the trade and primary-income balances "
     "against theirs (R313 reopened R36; R314). The slower imports leave the temporary inflation-target shock's external slow mode slower to unwind "
     "(R0 net foreign assets +0.75 per cent of GDP at quarter 200, still converging; ruled converging and disclosed, R315)."),
    ("33. The policy rule is AU_I_GAP = 0.9525·AU_I_GAP(−1) + 0.0380·AU_PI_GAP(−1) − 0.0273·AU_U_GAP(−1): its long-run response to a sustained "
     "inflation gap is 0.038/(1−0.9525) ≈ 0.80 (below one), to the unemployment gap −0.57 pp per pp (the slack weight is ported),",
     "33. The policy rule is AU_I_GAP = 0.9615·AU_I_GAP(−1) + 0.0416·AU_PI_GAP(−1) − 0.0273·AU_U_GAP(−1) (since row SP.M9, §1.-956; it was 0.9525 "
     "and 0.0380): its long-run response to a sustained inflation gap is 0.0416/(1−0.9615) ≈ 1.08 (just above one; 0.80 before), to the "
     "unemployment gap −0.71 pp per pp (the slack weight is ported),"),
    ("so nominal stability comes from the price-level anchor (line 17) and the slack term, not from a Taylor principle.",
     "so nominal stability rests on the price-level anchor (line 17) and the slack term, not on that marginal Taylor principle."),
])

rep(R + 'S06_investment.tex', [
    ("(Section~\\ref{sec:dd_supply}).\nThe block itself has eleven equations:",
     "(Section~\\ref{sec:dd_supply}).\nOn history each stock keeps the identity exactly but is anchored at June 2025, the last benchmark year, to its own\n"
     "ABS sector stock (business to the market sector, dwellings, non-mining to the non-mining market sector) and run back by the\n"
     "identity's inverse (row SP.M8); before it, one anchor in the first quarter on total capital times fixed 2025 shares.\n"
     "The block itself has eleven equations:"),
    ("data identify are estimated by OLS on the financial block's 1995Q1--2026Q2 range, on a history whose real\n"
     "rate is the Reserve Bank's ten-year indexed bond yield (row SP.M5; before it, the ten-year yield less\n"
     "realised inflation): $a_i = 0.242$ (\\texttt{au\\_rkb\\_i10y}, $t = 7.49$) and $\\rho_r = 0.668$\n"
     "(\\texttt{au\\_rkb\\_ar\\_L1}, $t = 16.07$), a long-run gain of about $0.73$ on the ten-year yield.",
     "data identify are estimated by OLS on the financial block's 1995Q1--2026Q2 range, on a history whose real\n"
     "rate is the Reserve Bank's ten-year indexed bond yield (row SP.M5; before it, the ten-year yield less\n"
     "realised inflation) and whose yield gap is measured against the cash-rate anchor plus the steady-state term premium\n"
     "(row SP.LA1): $a_i = 0.068$ (\\texttt{au\\_rkb\\_i10y}, $t = 3.88$) and $\\rho_r = 0.891$\n"
     "(\\texttt{au\\_rkb\\_ar\\_L1}, $t = 35.74$), a long-run gain of about $0.62$ on the ten-year yield (0.73 before row SP.LA1)."),
    ("reference's static Jorgenson coefficient: $a_\\pi = 1-\\rho_r = 0.332$ gives a gain of exactly one\n"
     "on the anchor, so a percentage point higher anchor lowers the real user cost one for one;\n"
     "$a_{rp} = (1-\\rho_r)\\,uc_{ss} = 0.822$; $a_{cg} = (1-\\rho_r)(1-\\delta) = 0.328$; and\n"
     "$a_{cit} = 1.174$,",
     "reference's static Jorgenson coefficient: $a_\\pi = 1-\\rho_r = 0.109$ gives a gain of exactly one\n"
     "on the anchor, so a percentage point higher anchor lowers the real user cost one for one;\n"
     "$a_{rp} = (1-\\rho_r)\\,uc_{ss} = 0.270$; $a_{cg} = (1-\\rho_r)(1-\\delta) = 0.108$; and\n"
     "$a_{cit} = 0.386$,"),
    ("weights them about 0.75 and 0.25, and the estimated long-run gain, 0.73, sits close to the long-rate\nweight alone,",
     "weights them about 0.75 and 0.25, and the estimated long-run gain, 0.62, sits below the long-rate\nweight alone,"),
    ("$a_i$ & \\texttt{au\\_rkb\\_i10y} & 0.242 & Estimated (OLS) & $t = 7.49$ against zero \\\\\n"
     "$\\rho_r$ & \\texttt{au\\_rkb\\_ar\\_L1} & 0.668 & Estimated (OLS) & $t = 16.07$ against zero \\\\",
     "$a_i$ & \\texttt{au\\_rkb\\_i10y} & 0.068 & Estimated (OLS) & $t = 3.88$ against zero \\\\\n"
     "$\\rho_r$ & \\texttt{au\\_rkb\\_ar\\_L1} & 0.891 & Estimated (OLS) & $t = 35.74$ against zero \\\\"),
    ("reaches a trough of about $-0.99$ per cent at quarter~11 in R0, about $-0.71$ per cent in MCE\n"
     "and about $-1.16$ per cent in HY, all three inside the class band of $-3.3$ to $-0.67$ per cent\n"
     "(before row SP.K4 $-1.75$, $-1.75$ and $-2.67$).",
     "reaches a trough of about $-1.06$ per cent at quarter~12 in R0 and about $-1.23$ per cent in HY, inside\n"
     "the class band of $-3.3$ to $-0.67$ per cent, and about $-0.65$ per cent in MCE, just short of it\n"
     "(before row SP.K4 $-1.75$, $-1.75$ and $-2.67$; at the previous record $-1.09$, $-0.83$ and $-1.32$)."),
])

rep(R + 'S09_trade.tex', [
    ("The speed \\texttt{au\\_ecm\\_pac\\_m} $= 0.048$ and the lag \\texttt{au\\_m\\_pac\\_L1} $= 0.0804$\n"
     "are ported. Both have anchor tests in the block report, by joint OLS in the equation's form over 1995Q1--2026Q2 ($T = 124$). For the\n"
     "speed the native estimate is $0.0222$ (s.e.\\ $0.0119$), insignificant against zero ($t = 1.87$) and below the carried value with\n"
     "$t = -2.17$, so the data reject the carried speed at 5 per cent while not identifying a replacement under the project's adoption\n"
     "rule ($|t| \\ge 1.96$ against zero). For the lag the native $0.149$ (s.e.\\ $0.069$) cannot be distinguished from the carried value\n"
     "($t = +1.00$). The import speed is therefore one of the ported error-correction speeds the data reject\n"
     "(\\texttt{KNOWN\\_LIMITATIONS}; disclosure~30 for the PAC hosts).",
     "The speed \\texttt{au\\_ecm\\_pac\\_m} $= 0.0249$ and the lag \\texttt{au\\_m\\_pac\\_L1} $= 0.145$\n"
     "are estimated by OLS in the equation's form over 1995Q1--2026Q2 ($T = 124$) and adopted under the project's rule ($|t| \\ge 1.96$ against\n"
     "zero): the speed at $t = 1.96$ (s.e.\\ $0.0127$), a knife-edge adoption, and the lag at $t = 2.09$. Neither can be distinguished from the\n"
     "carried values $0.048$ and $0.0804$ ($t = -1.82$ and $+0.93$ against them). The speed crossed the rule when the capital stocks were\n"
     "anchored to their own sector stocks (row SP.M8; it was $t = 1.85$ before) and is now the slowest of the ten PAC\n"
     "error-correction speeds (disclosure~28)."),
    ("Its anchor (\\texttt{AU\\_NFA\\_BAR}) moves with the commodity-price trend through the same foreign-ownership channel:",
     "On history (row SP.L4) the external accounts are ABS balance-of-payments data in per cent of quarterly GDP: $f_t$ is net foreign\n"
     "assets less their sample mean, its anchor their HP trend, and the trade and primary-income gaps the seasonally adjusted balances less\n"
     "their HP trends, so the exchange rate reads the cyclical deviation of net foreign assets from their trend (at launch about $-19$ per\n"
     "cent of quarterly GDP; before the row the gap was zero on history). Its anchor (\\texttt{AU\\_NFA\\_BAR}) moves with the commodity-price\n"
     "trend through the same foreign-ownership channel, with a residual that carries the data's trend on history and is zero in simulation:"),
    ("returns slowly: on a 10 per cent appreciation it is $-0.13$ per cent of GDP at $T/2$ and $-0.02$ at $T = 200$ in R0, which passes\n"
     "the probe's tolerance (disclosure~13 gives a half-life of about 30 quarters for these rows). On the policy-rate arm the MCE and HY\n"
     "rows lie outside the probe's tolerance at $T = 200$ (about $+0.18$ per cent of GDP) and are still moving. This is a standing open\n"
     "long-run row. A permanent 10 per cent rise in the commodity-price trend leaves the NFA ratio about 42 per cent of GDP lower at\n"
     "$T = 200$ in all three regimes, while the income-outflow gap settles near $+1.07$ per cent of quarterly GDP.",
     "returns slowly: on a 10 per cent appreciation it is $-0.20$ per cent of GDP at $T/2$ and $-0.01$ at $T = 200$ in R0, which passes\n"
     "the probe's tolerance (disclosure~13 gives a half-life of about 30 quarters for these rows); on the policy-rate arm it is inside the\n"
     "tolerance at $T = 200$ in R0 and MCE and converging in HY ($-0.05$). After a temporary inflation-target shock the ratio is still\n"
     "$+0.75$ to $+0.79$ per cent of GDP at $T = 200$ in every regime and converging, a standing open long-run row that the slower\n"
     "import speed of row SP.M8 made slower (ruling R315). A permanent 10 per cent rise in the commodity-price trend leaves the NFA ratio\n"
     "about 33 to 34 per cent of GDP lower at $T = 200$ in all three regimes, while the income-outflow gap settles near $+0.84$ per cent of\n"
     "quarterly GDP."),
    ("the reference's direct comparator (a long-run loading of 0.050, standard error 0.050), CALIBRATED: the NFA gap is identically zero on the\n"
     "model's history, so its own data cannot identify the coefficient.",
     "the reference's direct comparator (a long-run loading of 0.050, standard error 0.050), CALIBRATED: the NFA gap was identically zero on the\n"
     "model's history when the loading was set (row RI.J), so its own data could not identify the coefficient; since row SP.L4 the gap's history\n"
     "is data and the loading is kept."),
])

rep(R + 'S10_fiscal_monetary.tex', [
    ("so the premium moves only on its own or the foreign shock and is zero on history.",
     "so the premium moves only on its own or the foreign shock and is zero on history.  On history the yield gap is\n"
     "the ten-year yield less the cash-rate anchor and the steady-state term premium of 0.3 per cent a quarter (row SP.LA1; before it,\n"
     "less its own sample mean), so it averages about $-0.25$ and is $-0.15$ at launch."),
    ("(row SP.M5): $\\beta_{10}$ = \\texttt{au\\_rkb\\_i10y} $=0.242$ ($t=7.49$) and $\\rho_{kb}$ = \\texttt{au\\_rkb\\_ar\\_L1}\n"
     "$=0.668$ ($t=16.07$), a long-run gain on the ten-year yield of 0.729.",
     "(row SP.M5) and the yield gap against the cash-rate anchor plus the steady-state term premium (row SP.LA1):\n"
     "$\\beta_{10}$ = \\texttt{au\\_rkb\\_i10y} $=0.068$ ($t=3.88$) and $\\rho_{kb}$ = \\texttt{au\\_rkb\\_ar\\_L1}\n"
     "$=0.891$ ($t=35.74$), a long-run gain on the ten-year yield of 0.62 (0.73 before row SP.LA1)."),
    ("of about 0.75 on the long rate and 0.25 on the cash rate; the estimated gain sits close to the\nlong-rate weight alone (block report).",
     "of about 0.75 on the long rate and 0.25 on the cash rate; the estimated gain sits below the\nlong-rate weight alone (block report)."),
    ("derived so that each long-run gain equals the reference's static identity: $\\beta_f = 1-\\rho_{kb} = 0.332$",
     "derived so that each long-run gain equals the reference's static identity: $\\beta_f = 1-\\rho_{kb} = 0.109$"),
    ("A one-quarter 100 basis point rise lowers GDP by about 0.29 per cent in R0,\n"
     "0.35 in MCE and 0.36 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.13 and 0.12\n"
     "percentage points, inside it.  Unemployment rises by about 0.05 percentage points in R0, 0.07 in HY and\n"
     "0.105 in MCE, below the band's 0.11 in every regime;",
     "A one-quarter 100 basis point rise lowers GDP by about 0.28 per cent in R0,\n"
     "0.32 in MCE and 0.35 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.12 and 0.12\n"
     "percentage points, inside it.  Unemployment rises by about 0.05 percentage points in R0, 0.06 in HY and\n"
     "0.10 in MCE, below the band's 0.11 in every regime;"),
    ("The real exchange rate appreciates by 0.50 to 0.96 per\ncent, inside its band.",
     "The real exchange rate appreciates by 0.50 to 0.97 per\ncent, inside its band."),
    ("by about 1.00 per cent on impact in R0 and 1.20 per cent at the peak (MCE 1.20, HY 1.19), inside the band.",
     "by about 1.00 per cent on impact in R0 and 1.19 per cent at the peak (MCE 1.20, HY 1.19), inside the band."),
    ("Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.18 in MCE,",
     "Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.19 in MCE,"),
    ("The policy rate rises by\n0.16 to 0.23 points at an annual rate,",
     "The policy rate rises by\n0.16 to 0.24 points at an annual rate,"),
    ("investment rises by about 0.74 per cent in R0 and 0.73 in HY, inside the band, and falls by about 0.70 per cent in MCE (before\n"
     "row SP.K4 it fell in MCE and HY, and before row SP.K6b in MCE; at the records between rows SP.H2 and SP.M10 it fell in MCE\n"
     "again, the slower user cost of row SP.M5 restored the rise, and the more persistent policy rule of row SP.M9 removed it: an MCE\n"
     "knife-edge, disclosed).",
     "investment rises by about 0.74 per cent in R0, 0.71 in MCE and 0.73 in HY, inside the band (before\n"
     "row SP.K4 it fell in MCE and HY, and before row SP.K6b in MCE; at the records between rows SP.H2 and SP.M10 it fell in MCE\n"
     "again, the slower user cost of row SP.M5 restored the rise, the more persistent policy rule of row SP.M9 removed it and the\n"
     "record of rows SP.M8, SP.LA1 and SP.L4 restored it: an MCE knife-edge, disclosed)."),
    ("and lowers business investment by about 0.33 per cent in R0 and HY and 0.74 in MCE, and GDP by about 0.03 and\n"
     "0.08 per cent; the class has no band for it.  The user cost passes less of the yield since row SP.M5 (a\n"
     "long-run gain of 0.73, was 0.91, and a slower adjustment), which lowers them by about a quarter in R0 (business investment\n"
     "$-0.44$ per cent at the previous record; the 1.1 per cent this paragraph quoted was older still).",
     "and lowers business investment by about 0.22 per cent in R0 and HY and 0.56 in MCE, and GDP by about 0.02 and\n"
     "0.06 per cent; the class has no band for it.  The user cost passes less of the yield since rows SP.M5 and SP.LA1 (a\n"
     "long-run gain of 0.62, was 0.91 and then 0.73, and a slower adjustment), which lowers them by about half in R0 (business investment\n"
     "$-0.44$ per cent before row SP.M5; the 1.1 per cent this paragraph once quoted was older still)."),
    ("The rule's long-run inflation response is below one, it has no neutral-rate term and it reads lagged gaps",
     "The rule's long-run inflation response is only just above one (1.08 since row SP.M9), it has no neutral-rate term and it reads lagged gaps"),
    ("draw; at half and twice each calibrated leg the monetary GDP peak ranges from $-0.34$ to $-0.46$ per cent",
     "draw; at half and twice each calibrated leg the monetary GDP peak ranges from $-0.24$ to $-0.35$ per cent"),
])

rep(R + 'S11_properties.tex', [
    ("Output troughs at about $-0.29$ per cent in R0, $-0.35$ per cent in\n"
     "MCE and $-0.36$ per cent in HY, in quarter 9 and all inside the class band; business investment falls most, troughing at about\n"
     "$-1.09$ per cent in R0, $-0.83$ per cent in MCE and $-1.32$ per cent in HY two to four quarters later (row SP.M5's slower user cost lowered them, the\n"
     "more persistent policy rule of row SP.M9 raised them again), with dwelling investment falling about",
     "Output troughs at about $-0.28$ per cent in R0, $-0.32$ per cent in\n"
     "MCE and $-0.35$ per cent in HY, in quarter 9 and all inside the class band; business investment falls most, troughing at about\n"
     "$-1.06$ per cent in R0, $-0.65$ per cent in MCE and $-1.23$ per cent in HY three to four quarters later ($-1.09$, $-0.83$ and $-1.32$ at the\n"
     "previous record; the MCE trough now sits $0.02$ short of the band's $-0.67$ edge), with dwelling investment falling about"),
    ("exports fall about $0.2$ to $0.4$ per cent and imports\n"
     "about $0.42$ to $0.46$ per cent, all inside their bands.  Year-ended CPI inflation troughs at about $-0.09$ points in R0, $-0.13$ points in\n"
     "MCE and $-0.12$ points in HY in quarters 6 to 7,",
     "exports fall about $0.2$ to $0.4$ per cent and imports\n"
     "about $0.42$ to $0.47$ per cent, all inside their bands.  Year-ended CPI inflation troughs at about $-0.09$ points in R0, $-0.12$ points in\n"
     "MCE and $-0.12$ points in HY in quarters 6 to 7,"),
    ("Two legs sit outside their bands in some regimes and are disclosed.  Consumption troughs at about $-0.30$ per cent in R0, at the band's $-0.30$ edge,\n"
     "and beyond it at $-0.31$ per cent in HY and $-0.41$ per cent in MCE;",
     "Two legs sit outside their bands in some regimes and are disclosed (with MCE business investment, just short of its band, above).  Consumption\n"
     "troughs at about $-0.30$ per cent in R0, inside the band's $-0.30$ edge, and just beyond it in HY ($-0.303$) and at $-0.40$ per cent in MCE;"),
    ("rises about $0.05$ points in R0, $0.105$ points in MCE and $0.07$ points in HY, all below the band of $0.11$ to $0.22$ points",
     "rises about $0.05$ points in R0, $0.10$ points in MCE and $0.06$ points in HY, all below the band of $0.11$ to $0.22$ points"),
    ("to $-0.35$ per cent, the unemployment peak from $+0.04$ to $+0.06$ points and the year-ended CPI trough from $-0.07$ to $-0.15$ points;",
     "to $-0.35$ per cent, the unemployment peak from $+0.04$ to $+0.06$ points and the year-ended CPI trough from $-0.07$ to $-0.14$ points;"),
    ("commodity-price rise in each regime (below).  Of the cells outside, 8 in R0, 9 in MCE and 8\nin HY are cells",
     "commodity-price rise in each regime (below).  Of the cells outside, 8 in R0, 8 in MCE and 9\nin HY are cells"),
    ("raises GDP by about $1.20$ per\ncent in R0 and MCE and $1.19$ per cent in HY,",
     "raises GDP by about $1.19$ per\ncent in R0 and HY and $1.20$ per cent in MCE,"),
    ("Business investment rises on impact in every regime ($+0.74$ per cent in R0 and $+0.73$ in HY, inside the band); in MCE a later\n"
     "dip to $-0.70$ per cent at quarter 21 now just exceeds the early rise, so the MCE cell reads outside, on the side where the archived\n"
     "model also falls; exports fall by less than the class ($-0.11$ to $-0.24$\n"
     "per cent against $-0.28$ to $-0.83$); and the policy rate rises $0.16$ to $0.22$ points against a class range of $0.22$ to $0.28$ (inside only in MCE), a",
     "Business investment rises in every regime ($+0.74$ per cent in R0, $+0.71$ in MCE and $+0.73$ in HY, inside the band; MCE's later dip,\n"
     "which outweighed the early rise at the previous record, no longer does at this one, a disclosed knife-edge).\n"
     "Exports fall by less than the class ($-0.11$ to $-0.25$\n"
     "per cent against $-0.28$ to $-0.83$); and the policy rate rises $0.16$ to $0.24$ points against a class range of $0.22$ to $0.28$ (inside only in MCE), a"),
    ("A ten per cent real appreciation lowers GDP by about $0.99$ per cent in R0, $0.97$ per cent in MCE and\n"
     "$0.98$ per cent in HY, and exports by about $3.0$ per cent in every regime, inside both bands.",
     "A ten per cent real appreciation lowers GDP by about $0.91$ per cent in R0, $0.90$ per cent in MCE and\n"
     "$0.91$ per cent in HY, and exports by about $3.0$ per cent in every regime, inside both bands."),
    ("so business investment falls $1.17$, $0.85$ and $1.16$ per cent", "so business investment falls $1.15$, $0.85$ and $1.15$ per cent"),
    ("Year-ended CPI inflation falls about\n"
     "$0.85$ to $0.87$ points in all three regimes, $0.05$ to $0.07$ points beyond the class band's edge of $-0.80$;",
     "Year-ended CPI inflation falls about\n"
     "$0.84$ to $0.86$ points in all three regimes, $0.04$ to $0.06$ points beyond the class band's edge of $-0.80$;"),
    ("The policy rate eases $0.15$ to $0.21$ points,\ninside its band.  Unemployment rises $0.14$ points in R0 and HY (quarters 6 and 10) and $0.29$ points in MCE (quarter 4),",
     "The policy rate eases $0.16$ to $0.21$ points,\ninside its band.  Unemployment rises $0.13$ points in R0 and HY (quarters 6 and 10) and $0.27$ points in MCE (quarter 4),"),
    ("raises business investment by about $2.2$ to $2.5$ per cent", "raises business investment by about $2.2$ to $2.3$ per cent"),
    ("GDP rises $0.76$ to $0.83$ per cent, about two and a half times the\n"
     "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.1$ to $2.5$ per cent against a band of $1.0$ to $1.5$.",
     "GDP rises $0.72$ to $0.78$ per cent, about two and a quarter times the\n"
     "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.2$ to $2.6$ per cent against a band of $1.0$ to $1.5$."),
    ("and the policy rate rises $0.11$ to $0.20$ points (just below the band's $0.12$ in HY).",
     "and the policy rate rises $0.13$ to $0.24$ points, inside the band."),
    ("every open D0 row is a standing row with a recorded owner; the two newest, dwelling investment after a temporary\n"
     "inflation-target shock in R0 and HY, are inside tolerance at quarter 200 and still converging, and were ruled converging slow-mode rows (R310).",
     "every open D0 row is a standing row with a recorded owner; the newest, dwelling investment (R310) and the external slow mode --- net\n"
     "foreign assets, the real exchange rate and the government-wealth gap (R315) --- after a temporary inflation-target shock, and MCE capital\n"
     "after a permanent target shift (1.1 times its tolerance), are still converging at quarter 200 and were ruled converging slow-mode rows."),
    ("Apart from those two rows, ruled under R310, the battery returns no kill.",
     "Apart from those rows, ruled under R310 and R315, the battery returns no kill."),
])

rep(R + 'S12_conclusion.tex', [
    ("because the rule's long-run response to inflation is below one and carries no neutral-rate term",
     "because the rule's long-run response to inflation is only just above one and carries no neutral-rate term"),
])
rep('documentation/rdp/main.tex', [("490 endogenous variables, 183 shocks and 782 parameters", "490 endogenous variables, 184 shocks and 782 parameters")])
rep(R + 'S01_intro.tex', [("183 exogenous variables and 782 parameters.", "184 exogenous variables and 782 parameters.")])
rep(R + 'S02_overview.tex', [("\\textbf{183 exogenous} variables", "\\textbf{184 exogenous} variables")])
rep('documentation/rdp/appendix/H_record.tex', [("183 exogenous shocks and 782 parameters", "184 exogenous shocks and 782 parameters")])
print('sp_m8_handacts_text: DONE')
