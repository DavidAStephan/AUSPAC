#!/usr/bin/env python3
"""sp_m4_handacts_text.py -- ROWS SP.H2b3 + SP.H5F-a + SP.M4 hand acts (text only), after the NO-KILL landing battery SPM4L1 (register §1.-933): the
disclosures (3, 4, 11, 28, 32 and the mining figure) and the paper's hand-typed response numbers in S01, S02, S08, S09, S11 re-read from the SPM4L1 class
table (model 8a4325e931fd). R292 corrects R290's elasticity (0.46 -> 1.14), so the commodity numbers move back toward the SP.H5 record and D2' reopens.
Usage: sp_m4_handacts_text.py <mining mean> <trough> <quarter>. Anchors asserted once."""
import pathlib, sys
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
MM, MT, MQ = sys.argv[1], sys.argv[2], sys.argv[3]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("rate shock's CPI response is 0.05-0.06 pp past the class band (−0.85..−0.86 against −0.80, as of rows SP.H2b/H2b2; −0.85..−0.87 at SP.H5, −0.84 before)",
     "rate shock's CPI response is 0.05-0.07 pp past the class band (−0.85..−0.87 against −0.80, as of rows SP.H2b3/H5F-a/M4; −0.84 before SP.H5)"),
    ("(peak about +0.29 % in R0 and HY and +0.35 % in MCE as of rows SP.H2b/H2b2, §1.-927; at SP.H5 it was +0.69 / +0.85 and the MCE peak was above the "
     "plausibility ceiling 0.72 -- D2' was an OPEN item (R289, §1.-925) and is MET since SP.H2b2 estimated the mining VA price's commodity elasticity on the "
     "annual industry accounts, 1.22 -> 0.46 (R290); GDP rises +0.68..+0.73 %, beyond twice the class band in R0 and MCE);",
     "(peak about +0.60 % in R0 and HY and +0.74 % in MCE as of rows SP.H2b3/H5F-a/M4, §1.-933; the MCE peak is just ABOVE the plausibility ceiling of "
     "3 x the band's 0.24 edge = 0.72 -- the exit test D2' is NOT MET and is an OPEN item (R289; R292): SP.H2b2's elasticity 0.46 (R290), which had met it, "
     "rested on a history double count (§1.-930) and is corrected to 1.14; GDP rises +0.76..+0.83 %, beyond twice the class band in every regime);"),
    ("permanent output-gap trace is about +0.24 % at Q200 in R0 and HY and +0.32 % in MCE (as of rows SP.H2b/H2b2; +0.38 / +0.51 at SP.H5, +0.25 % before)",
     "permanent output-gap trace is about +0.35 % at Q200 in R0 and HY and +0.46 % in MCE (as of rows SP.H2b3/H5F-a/M4; +0.38 / +0.51 at SP.H5, +0.25 % before)"),
    ("mining investment now falls 2.50 % on average over h1..h12 (trough -3.26 % @Q4, R0, as of rows SP.H2c/H3;",
     "mining investment now falls %s %% on average over h1..h12 (trough %s %% @Q%s, R0, as of rows SP.H2b3/H5F-a/M4;" % (MM, MT, MQ)),
    ("per +100 bp the trough is about -0.27 % in R0, -0.36 % in MCE and -0.28 % in HY against a class band of -0.30..-0.12 (as of rows SP.H2b/H2b2)",
     "per +100 bp the trough is about -0.27 % in R0, -0.37 % in MCE and -0.28 % in HY against a class band of -0.30..-0.12 (as of rows SP.H2b3/H5F-a/M4)"),
    ("(R0, record 6780f56a54b5, the SPH2BL1 battery; unchanged at this rounding since 434c34a4c6d8;",
     "(R0, record 8a4325e931fd, the SPM4L1 battery; unchanged at this rounding since 434c34a4c6d8;"),
    ("The mining VA price's commodity elasticity is ESTIMATED on the annual data (R290, §1.-927): 0.46 on impact (ported 1.22, which the archived model "
     "estimated on the bulk EXPORT price, an output price), long-run leverage 0.58 (1.53).",
     "The mining VA price's commodity elasticity is ESTIMATED on the annual data on the regressor as the model uses it in simulation (R292, §1.-930/-933): 1.14 "
     "on impact, not distinguishable from the ported 1.22 (t -0.8). [superseded 2026-10-21] R290's 0.46 rested on a history double count (on history the "
     "commodity growth term equals the level's total change and the trend equals the level). Since rows SP.H5F-a and SP.M4 (§1.-933) the oil and fuel US$ "
     "price histories are real Brent and the 6457 fuel import price in real US$, and the cash rate's level history equals the RBA cash rate (the neutral-rate "
     "anchor carries its decaying path; it was 0.25 %/q below the data in 1993); the nominal exchange rate and the foreign competitor price remain law "
     "histories (row SP.H5F-b parked: the de-drifted data fail wall W3e by 5e-5 on the consumption host)."),
])
rep(R + 'S01_intro.tex', [
    ("raises GDP by about 0.73 per cent in R0 (0.71 in MCE, 0.68 in HY), roughly\ntwice the class band, and leaves an output gap of about $+0.24$ per cent at quarter 200,",
     "raises GDP by about 0.83 per cent in R0 (0.78 in MCE, 0.76 in HY), roughly\ntwo and a half times the class band, and leaves an output gap of about $+0.35$ per cent at quarter 200,"),
    ("consumption rises about 0.29--0.35 per cent; business investment, led by mining, rises about 2.5 per\ncent",
     "consumption rises about 0.60--0.74 per cent; business investment, led by mining, rises about 2.2--2.5 per\ncent"),
])
rep(R + 'S02_overview.tex', [
    ("& GDP (\\%)             & $-0.27$ & $-0.33$ & $-0.34$ & $-0.68$ to $-0.147$", "& GDP (\\%)             & $-0.28$ & $-0.33$ & $-0.34$ & $-0.68$ to $-0.147$"),
    ("& Consumption (\\%)     & $-0.27$ & $-0.36$ & $-0.28$ & $-0.30$ to $-0.12$", "& Consumption (\\%)     & $-0.27$ & $-0.37$ & $-0.28$ & $-0.30$ to $-0.12$"),
    ("& CPI y/y (pp)         & $-0.09$ & $-0.12$ & $-0.12$ & $-0.157$ to $-0.054$", "& CPI y/y (pp)         & $-0.09$ & $-0.13$ & $-0.12$ & $-0.157$ to $-0.054$"),
    ("& Consumption (\\%)     & $+0.11$ & $+0.20$ & $+0.11$ & $-0.75$ to $-0.24$", "& Consumption (\\%)     & $+0.11$ & $+0.19$ & $+0.11$ & $-0.75$ to $-0.24$"),
    ("& GDP (\\%)             & $-0.95$ & $-0.96$ & $-0.95$ & $-1.42$ to $-0.3$", "& GDP (\\%)             & $-0.99$ & $-0.97$ & $-0.98$ & $-1.42$ to $-0.3$"),
    ("& Consumption (\\%)     & $+0.17$ & $-0.09$ & $+0.17$ & $-0.9$ to $0.3$", "& Consumption (\\%)     & $+0.10$ & $-0.07$ & $+0.10$ & $-0.9$ to $0.3$"),
    ("& CPI y/y (pp)         & $-0.86$ & $-0.85$ & $-0.86$ & $-0.8$ to $-0.386$", "& CPI y/y (pp)         & $-0.87$ & $-0.85$ & $-0.86$ & $-0.8$ to $-0.386$"),
    ("& GDP (\\%)             & $+0.73$ & $+0.71$ & $+0.68$ & $0.33$ to $0.35$", "& GDP (\\%)             & $+0.83$ & $+0.78$ & $+0.76$ & $0.33$ to $0.35$"),
    ("& Consumption (\\%)     & $+0.29$ & $+0.35$ & $+0.29$ & above $0.24$", "& Consumption (\\%)     & $+0.60$ & $+0.74$ & $+0.60$ & above $0.24$"),
    ("& Unemployment (pp)    & $-0.04$ & $-0.06$ & $-0.03$ & none", "& Unemployment (pp)    & $-0.05$ & $-0.09$ & $-0.05$ & none"),
    ("lowers GDP by about 0.27 per cent at the trough\nin R0,", "lowers GDP by about 0.28 per cent at the trough\nin R0,"),
    ("and by 0.36 per cent in MCE, just\nbeyond it,", "and by 0.37 per cent in MCE, just\nbeyond it,"),
    ("0.09 percentage points in R0 and 0.12 in MCE and HY, inside the band.", "0.09 percentage points in R0, 0.13 in MCE and 0.12 in HY, inside the band."),
    ("Consumption first rises, by about 0.11 per cent in R0 and HY and 0.20 per cent in MCE, and then dips",
     "Consumption first rises, by about 0.11 per cent in R0 and HY and 0.19 per cent in MCE, and then dips"),
    ("lowers year-ended CPI inflation by about 0.85 to 0.86 percentage points, just", "lowers year-ended CPI inflation by about 0.85 to 0.87 percentage points, just"),
    ("about 0.73 per cent in R0 (0.71 in MCE, 0.68 in HY), roughly twice the class band; the feature\nreference shows an excess on the same side.\n"
     "Consumption rises by about 0.29 per cent in R0 and HY because household income counts the residents' trading gain, and by\n0.35 per cent in MCE (disclosure~4); year-ended CPI",
     "about 0.83 per cent in R0 (0.78 in MCE, 0.76 in HY), roughly two and a half times the class band; the feature\nreference shows an excess on the same side.\n"
     "Consumption rises by about 0.60 per cent in R0 and HY because household income counts the residents' trading gain, and by\n0.74 per cent in MCE, just above "
     "the plausibility ceiling of three times the band's edge (an open item, disclosure~4); year-ended CPI"),
    ("R0 sits inside the class band on 25, MCE on 23 and HY on\n24 (Section~\\ref{sec:properties}).", "R0 sits inside the class band on 26, MCE on 23 and HY on\n24 (Section~\\ref{sec:properties})."),
])
rep(R + 'S08_prices.tex', [
    ("commodity elasticity is estimated each vintage on the annual industry accounts ($0.46$ on impact; the reference's $1.22$ was estimated on\n"
     "the bulk export price, an output price), and its history",
     "commodity elasticity is estimated each vintage on the annual industry accounts ($1.14$ on impact, not distinguishable from the reference's\n"
     "$1.22$), and its history"),
])
rep(R + 'S09_trade.tex', [
    ("& $-3.03$ (Q4)   & $-3.00$ (Q3)   & $-3.02$ (Q3)", "& $-3.02$ (Q4)   & $-3.00$ (Q3)   & $-3.01$ (Q3)"),
    ("& $-0.28$ (Q14)  & $-0.22$ (Q2)   & $-0.28$ (Q2)", "& $-0.28$ (Q14)  & $-0.23$ (Q2)   & $-0.28$ (Q2)"),
    ("& $-0.95$ (Q4)   & $-0.96$ (Q4)   & $-0.95$ (Q4)", "& $-0.99$ (Q4)   & $-0.97$ (Q4)   & $-0.98$ (Q4)"),
    ("& $+0.20$ (Q200) & $+0.22$ (Q66)  & $+0.22$ (Q61)", "& $+0.19$ (Q200) & $+0.21$ (Q66)  & $+0.21$ (Q61)"),
    ("& $-0.61$ (Q11)  & $-0.64$ (Q56)  & $-0.63$ (Q58)", "& $-0.61$ (Q11)  & $-0.63$ (Q56)  & $-0.63$ (Q58)"),
    ("& $+2.36$ (Q200) & $+2.17$ (Q160) & $+2.20$ (Q160)", "& $+2.35$ (Q200) & $+2.11$ (Q160) & $+2.17$ (Q160)"),
    ("& $+1.79$ (Q114) & $+1.81$ (Q160) & $+1.73$ (Q160)", "& $+2.01$ (Q114) & $+2.03$ (Q160) & $+1.94$ (Q160)"),
    ("& $+0.73$ (Q200) & $+0.71$ (Q160) & $+0.68$ (Q160)", "& $+0.83$ (Q200) & $+0.78$ (Q160) & $+0.76$ (Q160)"),
    ("& $-2.14$ (Q200) & $-2.38$ (Q157) & $-2.27$ (Q157)", "& $-2.14$ (Q200) & $-2.49$ (Q154) & $-2.33$ (Q153)"),
    ("Year-ended CPI inflation falls about 0.85 to 0.86 percentage points, just past the band", "Year-ended CPI inflation falls about 0.85 to 0.87 percentage points, just past the band"),
    ("Consumption moves little ($+0.17$ per cent in R0 and HY, $-0.09$ per cent in MCE), since household income carries the real-income",
     "Consumption moves little ($+0.10$ per cent in R0 and HY, $-0.07$ per cent in MCE), since household income carries the real-income"),
    ("and falls slightly in MCE ($-0.11$ per cent), short of a positive band in every regime.", "and falls slightly in MCE ($-0.09$ per cent), short of a positive band in every regime."),
])
rep(R + 'S11_properties.tex', [
    ("INSIDE/OUTSIDE (the SPH3L1 battery, 2026-10-21, model 54b06077eb05)", "INSIDE/OUTSIDE (the SPM4L1 battery, 2026-10-21, model 8a4325e931fd)"),
    ("auspac/ledger/SPH3L1.done                    the record battery's scoreboard D0-D5 (landing tier, 2026-10-21)",
     "auspac/ledger/SPM4L1.done                    the record battery's scoreboard D0-D5 (landing tier, 2026-10-21)"),
    ("LR1-LR5 at T = 200 (the SPH3L1 battery, model 54b06077eb05)", "LR1-LR5 at T = 200 (the SPM4L1 battery, model 8a4325e931fd)"),
    ("the six calibrated legs at 0.5x / 2x (model 54b06077eb05)", "the six calibrated legs at 0.5x / 2x (model 8a4325e931fd)"),
    ("GDP (\\%) & $[-0.68, -0.147]$ & $-0.27$ (Q9) & $-0.33$ (Q8) & $-0.34$ (Q9) \\\\", "GDP (\\%) & $[-0.68, -0.147]$ & $-0.28$ (Q9) & $-0.33$ (Q8) & $-0.34$ (Q9) \\\\"),
    ("& $-0.27$ (Q10) & $-0.36$ (Q17) & $-0.28$ (Q25) \\\\", "& $-0.27$ (Q10) & $-0.37$ (Q17) & $-0.28$ (Q23) \\\\"),
    ("& $-0.09$ (Q7) & $-0.12$ (Q6) & $-0.12$ (Q7) \\\\", "& $-0.09$ (Q7) & $-0.13$ (Q6) & $-0.12$ (Q7) \\\\"),
    ("Output troughs at about $-0.27$ per cent in R0,", "Output troughs at about $-0.28$ per cent in R0,"),
    ("troughs at about $-0.09$ points in R0, $-0.12$ points in\nMCE and $-0.12$ points in HY", "troughs at about $-0.09$ points in R0, $-0.13$ points in\nMCE and $-0.12$ points in HY"),
    ("Of the forty banded cells, 25 lie inside\nthe band in R0, 23 in MCE and 24 in HY.  Two cells lie beyond twice the nearer band edge, the GDP response to a permanent\n"
     "commodity-price rise in R0 and MCE (below).",
     "Of the forty banded cells, 26 lie inside\nthe band in R0, 23 in MCE and 24 in HY.  Three cells lie beyond twice the nearer band edge, the GDP response to a permanent\n"
     "commodity-price rise in each regime (below)."),
    ("Consumption first rises (about $0.11$ per cent in R0 and HY, $0.20$ per cent in MCE) and then dips", "Consumption first rises (about $0.11$ per cent in R0 and HY, $0.19$ per cent in MCE) and then dips"),
    ("lowers GDP by about $0.95$ per cent in R0, $0.96$ per cent in MCE and\n$0.95$ per cent in HY,", "lowers GDP by about $0.99$ per cent in R0, $0.97$ per cent in MCE and\n$0.98$ per cent in HY,"),
    ("so business investment falls $1.15$, $0.84$ and $1.14$ per cent", "so business investment falls $1.17$, $0.85$ and $1.16$ per cent"),
    ("$0.85$ to $0.86$ points in all three regimes, $0.05$ to $0.06$ points beyond the class band's edge of $-0.80$;", "$0.85$ to $0.87$ points in all three regimes, $0.05$ to $0.07$ points beyond the class band's edge of $-0.80$;"),
    ("Consumption moves little ($+0.17$ per cent in R0 and HY, $-0.09$ per cent in MCE), inside a", "Consumption moves little ($+0.10$ per cent in R0 and HY, $-0.07$ per cent in MCE), inside a"),
    ("Dwelling investment falls about $0.30$ per cent in R0 and HY,", "Dwelling investment falls about $0.31$ per cent in R0 and HY,"),
    ("raises business investment by about $2.5$ per cent in every regime and consumption by about $0.29$ per cent in R0 and HY and $0.35$ per cent in MCE, inside\n",
     "raises business investment by about $2.2$ to $2.5$ per cent and consumption by about $0.60$ per cent in R0 and HY and $0.74$ per cent in MCE, inside\n"),
    ("The mining value-added price passes on a little under half of a\ncommodity price change on impact, its elasticity estimated on the annual industry accounts (row SP.H2b2; the archived model's $1.22$ was\n"
     "estimated on the bulk export price); at the archived elasticity MCE consumption rose $0.85$ per cent, above the plausibility ceiling.  GDP rises $0.68$ to $0.73$ per cent, about twice the\n"
     "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.1$ to $2.4$ per cent against a band of $1.0$ to $1.5$.",
     "The mining value-added price's commodity elasticity is estimated on the annual\nindustry accounts ($1.14$ on impact, not distinguishable from the archived model's $1.22$; row SP.H2b3), and MCE consumption lies\n"
     "just above the plausibility ceiling of three times the band's lower edge ($0.72$), an open item (disclosure 4).  GDP rises $0.76$ to $0.83$ per cent, about two and a half times the\n"
     "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.1$ to $2.5$ per cent against a band of $1.0$ to $1.5$."),
    ("and the policy rate rises $0.08$ to $0.14$ points (below the band's $0.12$ in R0 and HY).", "and the policy rate rises $0.11$ to $0.20$ points (just below the band's $0.12$ in HY)."),
    ("and falls slightly in MCE ($-0.11$ per cent) where the class has it rising,", "and falls slightly in MCE ($-0.09$ per cent) where the class has it rising,"),
    ("Its GDP trough of $-0.27$ to\n$-0.34$ per cent", "Its GDP trough of $-0.28$ to\n$-0.34$ per cent"),
    ("in every regime ($-0.27$ to $-0.34$\nagainst", "in every regime ($-0.28$ to $-0.34$\nagainst"),
    ("inflation, at $-0.09$ to $-0.12$ points on the record,", "inflation, at $-0.09$ to $-0.13$ points on the record,"),
    ("($-0.36$ per cent in MCE on the record against", "($-0.37$ per cent in MCE on the record against"),
    ("& $-0.27$ / $-0.33$ / $-0.34$ (Q8--9) \\\\", "& $-0.28$ / $-0.33$ / $-0.34$ (Q8--9) \\\\"),
    ("& $-0.09$ / $-0.12$ / $-0.12$ (year-ended) \\\\", "& $-0.09$ / $-0.13$ / $-0.12$ (year-ended) \\\\"),
    ("& $-0.27$ / $-0.36$ / $-0.28$ \\\\", "& $-0.27$ / $-0.37$ / $-0.28$ \\\\"),
    ("& $-0.95$ / $-0.96$ / $-0.95$ \\\\", "& $-0.99$ / $-0.97$ / $-0.98$ \\\\"),
    ("& $-0.86$ / $-0.85$ / $-0.86$ (year-ended) \\\\", "& $-0.87$ / $-0.85$ / $-0.86$ (year-ended) \\\\"),
    ("& consumption $+0.17$ / $-0.09$ / $+0.17$; business $-1.15$ / $-0.84$ / $-1.14$ \\\\", "& consumption $+0.10$ / $-0.07$ / $+0.10$; business $-1.17$ / $-0.85$ / $-1.16$ \\\\"),
    ("& $+0.73$ / $+0.71$ / $+0.68$ (permanent shock) \\\\", "& $+0.83$ / $+0.78$ / $+0.76$ (permanent shock) \\\\"),
])
