#!/usr/bin/env python3
"""sp_h5_paper_refresh.py -- ROWS SP.H5 + SP.H5R hand acts (R289, register §1.-925): the paper's HAND-TYPED response numbers in S01, S02, S09 and S11
re-read from the SPH5RL1 class table (auspac/probes/class_table_report.txt, model 434c34a4c6d8) and its scoreboard (auspac/ledger/SPH5RL1.done). The
generated regime table (Check TT) was current; these hand-typed cells were not -- several had drifted since earlier rows (S02's monetary paragraph quoted
a vintage with a −0.38/−0.45/−0.51 GDP trough; S11 an efficiency-shock CPI sign disagreement D3 no longer lists). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]
R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep(R + 'S01_intro.tex', [
    ("commodity-price trend raises GDP by about 0.71 per cent in R0 (0.70 in MCE, 0.66 in HY), roughly\n"
     "twice the class band, and leaves an output gap of about $+0.27$ per cent at quarter 200,",
     "commodity-price trend raises GDP by about 0.86 per cent in R0 (0.81 in MCE, 0.79 in HY), roughly\n"
     "two and a half times the class band, and leaves an output gap of about $+0.38$ per cent at quarter 200,"),
    ("consumption rises about 0.58--0.68 per cent; business investment, led by mining, rises about 2.0--2.2 per\ncent",
     "consumption rises about 0.69--0.85 per cent; business investment, led by mining, rises about 2.1--2.5 per\ncent"),
])

rep(R + 'S02_overview.tex', [
    ("+100 bp policy rate      & GDP (\\%)             & $-0.27$ & $-0.30$ & $-0.33$ & $-0.68$ to $-0.147$ \\\\\n"
     "(one quarter)            & Consumption (\\%)     & $-0.27$ & $-0.35$ & $-0.28$ & $-0.30$ to $-0.12$ \\\\\n"
     "                         & CPI y/y (pp)         & $-0.10$ & $-0.13$ & $-0.13$ & $-0.157$ to $-0.054$ \\\\\n"
     "                         & Unemployment (pp)    & $+0.05$ & $+0.10$ & $+0.07$ & $0.11$ to $0.22$ \\\\",
     "+100 bp policy rate      & GDP (\\%)             & $-0.28$ & $-0.33$ & $-0.34$ & $-0.68$ to $-0.147$ \\\\\n"
     "(one quarter)            & Consumption (\\%)     & $-0.27$ & $-0.37$ & $-0.28$ & $-0.30$ to $-0.12$ \\\\\n"
     "                         & CPI y/y (pp)         & $-0.09$ & $-0.13$ & $-0.12$ & $-0.157$ to $-0.054$ \\\\\n"
     "                         & Unemployment (pp)    & $+0.05$ & $+0.10$ & $+0.06$ & $0.11$ to $0.22$ \\\\"),
    ("(+1\\% of GDP at peak)    & Consumption (\\%)     & $+0.11$ & $+0.20$ & $+0.11$ & $-0.75$ to $-0.24$ \\\\\n"
     "                         & CPI y/y (pp)         & $+0.21$ & $+0.20$ & $+0.20$ & $0.147$ to $0.445$ \\\\",
     "(+1\\% of GDP at peak)    & Consumption (\\%)     & $+0.11$ & $+0.19$ & $+0.11$ & $-0.75$ to $-0.24$ \\\\\n"
     "                         & CPI y/y (pp)         & $+0.21$ & $+0.20$ & $+0.19$ & $0.147$ to $0.445$ \\\\"),
    ("10\\% real appreciation   & GDP (\\%)             & $-0.96$ & $-0.96$ & $-0.95$ & $-1.42$ to $-0.3$ \\\\\n"
     "                         & Consumption (\\%)     & $+0.11$ & $-0.08$ & $+0.11$ & $-0.9$ to $0.3$ \\\\\n"
     "                         & CPI y/y (pp)         & $-0.84$ & $-0.83$ & $-0.83$ & $-0.8$ to $-0.386$ \\\\\n"
     "                         & Unemployment (pp)    & $+0.14$ & $+0.30$ & $+0.14$ & $0.353$ \\\\",
     "10\\% real appreciation   & GDP (\\%)             & $-0.99$ & $-0.96$ & $-0.98$ & $-1.42$ to $-0.3$ \\\\\n"
     "                         & Consumption (\\%)     & $+0.08$ & $-0.07$ & $+0.08$ & $-0.9$ to $0.3$ \\\\\n"
     "                         & CPI y/y (pp)         & $-0.87$ & $-0.85$ & $-0.86$ & $-0.8$ to $-0.386$ \\\\\n"
     "                         & Unemployment (pp)    & $+0.14$ & $+0.29$ & $+0.14$ & $0.353$ \\\\"),
    ("+10\\% commodity prices   & GDP (\\%)             & $+0.71$ & $+0.70$ & $+0.66$ & $0.33$ to $0.35$ \\\\\n"
     "(permanent)              & Consumption (\\%)     & $+0.58$ & $+0.68$ & $+0.58$ & above $0.24$ \\\\\n"
     "                         & CPI y/y (pp)         & $+0.11$ & $+0.11$ & $+0.11$ & $0.01$ to $0.1$ \\\\\n"
     "                         & Unemployment (pp)    & $-0.04$ & $-0.08$ & $-0.04$ & none \\\\",
     "+10\\% commodity prices   & GDP (\\%)             & $+0.86$ & $+0.81$ & $+0.79$ & $0.33$ to $0.35$ \\\\\n"
     "(permanent)              & Consumption (\\%)     & $+0.69$ & $+0.85$ & $+0.69$ & above $0.24$ \\\\\n"
     "                         & CPI y/y (pp)         & $+0.10$ & $+0.11$ & $+0.10$ & $0.01$ to $0.1$ \\\\\n"
     "                         & Unemployment (pp)    & $-0.06$ & $-0.10$ & $-0.05$ & none \\\\"),
    ("lowers GDP by about 0.38 per cent at the trough\nin R0, 0.45 per cent in MCE and 0.51 per cent in HY,",
     "lowers GDP by about 0.28 per cent at the trough\nin R0, 0.33 per cent in MCE and 0.34 per cent in HY,"),
    ("0.39 in MCE and 0.41 in HY, and the real exchange rate appreciates by about 0.58 per cent against 0.88 and\n"
     "0.93; the deeper forward troughs are consistent with that larger financial response.  Consumption falls by\n"
     "more than the class band in every regime (about 0.31, 0.41 and 0.33 per cent), a disclosed excess\n"
     "traced to the real-rate term of the consumption target acting both directly and through its expectation on\n"
     "a persistent rate path (disclosure~11).  The unemployment response is small: about 0.07 percentage points\n"
     "in R0 and 0.10 in HY sit below the class band, and only MCE's 0.13 is inside it, so a monetary unemployment\n"
     "path should be read as a lower bound (disclosure~1).  Year-ended CPI inflation falls by about 0.12\n"
     "percentage points in R0 and 0.16 in MCE, inside the band, and by about 0.17 in HY, just past its edge.",
     "0.39 in MCE and 0.42 in HY, and the real exchange rate appreciates by about 0.50 per cent against 0.81 and\n"
     "0.87; the deeper forward troughs are consistent with that larger financial response.  Consumption falls by\n"
     "about 0.27 per cent in R0 and 0.28 per cent in HY, inside the class band, and by 0.37 per cent in MCE, just\n"
     "beyond it, a miss the archived model shares (disclosure~11).  The unemployment response is small: about\n"
     "0.05 percentage points in R0, 0.10 in MCE and 0.06 in HY, all below the class band, so a monetary\n"
     "unemployment path should be read as a lower bound (disclosure~1).  Year-ended CPI inflation falls by about\n"
     "0.09 percentage points in R0, 0.13 in MCE and 0.12 in HY, inside the band."),
    ("raises GDP by about 1.15 per cent\nat its peak in R0 and 1.14 per cent in MCE and HY, lowers unemployment by about 0.30 percentage points",
     "raises GDP by about 1.20 per cent\nat its peak in R0 and MCE and 1.19 per cent in HY, lowers unemployment by about 0.31 percentage points"),
    ("Consumption first rises, by about 0.11 per cent in R0 and HY and 0.17 per cent in MCE, and then dips",
     "Consumption first rises, by about 0.11 per cent in R0 and HY and 0.19 per cent in MCE, and then dips"),
    ("regime, inside the class band, and lowers year-ended CPI inflation by about 0.84 percentage points, just\n"
     "past the class band's $-0.8$.  Unemployment rises by about 0.14 percentage points in R0 and HY (at\n"
     "quarter 10) and 0.30 in MCE (quarter 4),",
     "regime, inside the class band, and lowers year-ended CPI inflation by about 0.85 to 0.87 percentage points, just\n"
     "past the class band's $-0.8$.  Unemployment rises by about 0.14 percentage points in R0 and HY (at\n"
     "quarters 6 and 10) and 0.29 in MCE (quarter 4),"),
    ("raises the GDP level by\nabout 0.71 per cent in R0 (0.70 in MCE, 0.66 in HY), roughly twice the class band; the feature reference\n"
     "shows the same excess, so the model inherits rather than introduces it.  Consumption rises by about\n"
     "0.58 per cent in R0 because household income counts the residents' trading gain, and year-ended CPI\n"
     "inflation rises by about 0.11 percentage points, a little above the band;",
     "raises the GDP level by\nabout 0.86 per cent in R0 (0.81 in MCE, 0.79 in HY), roughly two and a half times the class band; the feature\n"
     "reference shows an excess on the same side, and converting commodity income to Australian dollars (row SP.H5) adds to it.\n"
     "Consumption rises by about 0.69 per cent in R0 and HY because household income counts the residents' trading gain, and by\n"
     "0.85 per cent in MCE, above the plausibility ceiling of three times the band's edge (an open item, disclosure~4); year-ended CPI\n"
     "inflation rises by about 0.10 to 0.11 percentage points, at or a little above the band;"),
    ("R0 sits inside the class band on 23, MCE on 23 and HY on\n22 (Section~\\ref{sec:properties}).",
     "R0 sits inside the class band on 26, MCE on 23 and HY on\n25 (Section~\\ref{sec:properties})."),
])

rep(R + 'S09_trade.tex', [
    ("Exports (\\%)            & $-3.12$ (Q4)   & $-3.09$ (Q3)   & $-3.11$ (Q3)   & $[-3.55,\\,-2.25]$ \\\\\n"
     "Imports (\\%)            & $+0.31$ (Q14)  & $+0.25$ (Q9)   & $+0.31$ (Q9)  & $[-2.05,\\,1.2]$ \\\\\n"
     "GDP (\\%)                & $-0.96$ (Q4)   & $-0.96$ (Q4)   & $-0.95$ (Q4)   & $[-1.42,\\,-0.30]$ \\\\",
     "Exports (\\%)            & $-3.01$ (Q4)   & $-2.99$ (Q3)   & $-3.00$ (Q3)   & $[-3.55,\\,-2.25]$ \\\\\n"
     "Imports (\\%)            & $-0.28$ (Q14)  & $-0.23$ (Q2)   & $-0.28$ (Q2)   & $[-2.05,\\,1.2]$ \\\\\n"
     "GDP (\\%)                & $-0.99$ (Q4)   & $-0.96$ (Q4)   & $-0.98$ (Q4)   & $[-1.42,\\,-0.30]$ \\\\"),
    ("Exports (\\%)            & $+0.34$ (Q14)  & $+0.33$ (Q6)   & $+0.34$ (Q6)   & $[0.34,\\,0.95]$ \\\\\n"
     "Imports (\\%)            & $+0.20$ (Q200) & $+0.22$ (Q68)  & $+0.21$ (Q65)  & $[0.43,\\,0.565]$ \\\\\n"
     "GDP (\\%)                & $+0.01$ (Q200) & $+0.09$ (Q5)   & $+0.09$ (Q5)   & $[0.105,\\,0.21]$ \\\\\n"
     "Real exchange rate (\\%) & $-0.60$ (Q11)  & $-0.63$ (Q60)  & $-0.62$ (Q63)  & --- \\\\",
     "Exports (\\%)            & $+0.35$ (Q14)  & $+0.34$ (Q7)   & $+0.34$ (Q7)   & $[0.34,\\,0.95]$ \\\\\n"
     "Imports (\\%)            & $+0.19$ (Q200) & $+0.21$ (Q66)  & $+0.20$ (Q61)  & $[0.43,\\,0.565]$ \\\\\n"
     "GDP (\\%)                & $+0.01$ (Q200) & $+0.10$ (Q6)   & $+0.10$ (Q5)   & $[0.105,\\,0.21]$ \\\\\n"
     "Real exchange rate (\\%) & $-0.60$ (Q11)  & $-0.63$ (Q56)  & $-0.62$ (Q59)  & --- \\\\"),
    ("Exports (\\%)            & $+2.25$ (Q200) & $+2.12$ (Q160) & $+2.11$ (Q160) & --- \\\\\n"
     "Imports (\\%)            & $+1.90$ (Q114) & $+1.93$ (Q160) & $+1.84$ (Q160) & --- \\\\\n"
     "GDP (\\%)                & $+0.71$ (Q200) & $+0.70$ (Q160) & $+0.66$ (Q160) & $[0.33,\\,0.35]$ \\\\\n"
     "Real exchange rate (\\%) & $-2.14$ (Q200) & $-2.45$ (Q154) & $-2.31$ (Q153)  & $[-1.5,\\,-1.0]$ \\\\",
     "Exports (\\%)            & $+2.36$ (Q200) & $+2.10$ (Q160) & $+2.16$ (Q160) & --- \\\\\n"
     "Imports (\\%)            & $+2.08$ (Q114) & $+2.10$ (Q160) & $+2.01$ (Q160) & --- \\\\\n"
     "GDP (\\%)                & $+0.86$ (Q200) & $+0.81$ (Q160) & $+0.79$ (Q160) & $[0.33,\\,0.35]$ \\\\\n"
     "Real exchange rate (\\%) & $-2.14$ (Q200) & $-2.52$ (Q153) & $-2.35$ (Q152)  & $[-1.5,\\,-1.0]$ \\\\"),
    ("lowers exports by about 3.1 per cent at the trough in every\n"
     "regime, inside the class band. GDP falls about 1.0 per cent at Q4, also inside. Imports first fall slightly, then rise to about\n"
     "$+0.3$ per cent, inside a band that is split on sign. Year-ended CPI inflation falls about 0.83 to 0.84 percentage points, just past the band",
     "lowers exports by about 3.0 per cent at the trough in every\n"
     "regime, inside the class band. GDP falls about 1.0 per cent at Q4, also inside. Imports fall about 0.2 to 0.3 per cent, inside a\n"
     "band that is split on sign; before row SP.H5, which made an appreciation lower mining cash flow and mining investment in Australian\n"
     "dollars, they rose about 0.3 per cent. Year-ended CPI inflation falls about 0.85 to 0.87 percentage points, just past the band"),
    ("Consumption moves little ($+0.11$ per cent in R0 and HY, $-0.08$ per cent in MCE), since household income carries the real-income",
     "Consumption moves little ($+0.08$ per cent in R0 and HY, $-0.07$ per cent in MCE), since household income carries the real-income"),
    ("raises exports by about 0.34 per cent, at the lower edge of the\n"
     "class band. GDP peaks at about 0.09 per cent at Q5 in MCE and HY,",
     "raises exports by about 0.34 to 0.35 per cent, at the lower edge of the\n"
     "class band. GDP peaks at about 0.10 per cent at Q5 to Q6 in MCE and HY,"),
    ("rise about 0.2 per cent, below the band, as they do in the reference. Business investment falls slightly against a positive band.",
     "rise about 0.2 per cent, below the band, as they do in the reference. Business investment rises slightly in R0 and HY ($+0.07$ per cent)\n"
     "and falls slightly in MCE ($-0.09$ per cent), short of a positive band in every regime."),
])

rep(R + 'S11_properties.tex', [
    ("INSIDE/OUTSIDE (run 2026-10-09 11:03, model 77c2f1ad9268)", "INSIDE/OUTSIDE (the SPH5RL1 battery, 2026-10-20, model 434c34a4c6d8)"),
    ("%%   auspac/ledger/DB5L2.done                     the record battery's scoreboard D0-D5 (landing tier, 2026-10-09)",
     "%%   auspac/ledger/SPH5RL1.done                   the record battery's scoreboard D0-D5 (landing tier, 2026-10-20)"),
    ("LR1-LR5 at T = 200 (run 2026-10-09 11:14, model 77c2f1ad9268)", "LR1-LR5 at T = 200 (the SPH5RL1 battery, model 434c34a4c6d8)"),
    ("the five calibrated legs at 0.5x / 2x (model 77c2f1ad9268)", "the six calibrated legs at 0.5x / 2x (model 434c34a4c6d8)"),
    ("Of the forty banded cells, 23 lie inside\n"
     "the band in R0, 24 in MCE and 20 in HY.  No cell lies beyond twice the nearer band edge.  Of the cells outside, 9 in R0, 10 in MCE and 11\n"
     "in HY are cells on which",
     "Of the forty banded cells, 26 lie inside\n"
     "the band in R0, 23 in MCE and 25 in HY.  Three cells lie beyond twice the nearer band edge, the GDP response to a permanent\n"
     "commodity-price rise in each regime (below).  Of the cells outside, 8 in R0, 9 in MCE and 8\n"
     "in HY are cells on which"),
    ("Consumption first rises (about $0.11$ per cent in R0 and HY, $0.20$ per cent in MCE) and then dips",
     "Consumption first rises (about $0.11$ per cent in R0 and HY, $0.19$ per cent in MCE) and then dips"),
    ("Business investment rises in every regime ($+0.74$, $+0.69$ and $+0.73$ per cent, inside the band;\n"
     "it fell in MCE before row SP.K6b, where the archived model also falls); exports fall by less than the class ($-0.06$ to $-0.21$\n"
     "per cent against $-0.28$ to $-0.83$); and the policy rate rises $0.16$ to $0.23$ points",
     "Business investment rises on impact in every regime ($+0.74$ per cent in R0 and $+0.73$ in HY, inside the band); in MCE a later\n"
     "dip to $-0.70$ per cent at quarter 21 now just exceeds the early rise, so the MCE cell reads outside, on the side where the archived\n"
     "model also falls; exports fall by less than the class ($-0.11$ to $-0.24$\n"
     "per cent against $-0.28$ to $-0.83$); and the policy rate rises $0.15$ to $0.22$ points"),
    ("lowers GDP by about $0.96$ per cent in R0, $0.96$ per cent in MCE and\n"
     "$0.95$ per cent in HY, and exports by about $3.1$ per cent in every regime, inside both bands.  Year-ended CPI inflation falls about\n"
     "$0.83$ to $0.84$ points in all three regimes, $0.03$ to $0.04$ points beyond the class band's edge of $-0.80$;",
     "lowers GDP by about $0.99$ per cent in R0, $0.96$ per cent in MCE and\n"
     "$0.98$ per cent in HY, and exports by about $3.0$ per cent in every regime, inside both bands.  Since row SP.H5 the appreciation also\n"
     "lowers mining cash flow in Australian dollars, so business investment falls $1.17$, $0.85$ and $1.16$ per cent (it fell $0.50$ to $0.56$\n"
     "per cent before).  Year-ended CPI inflation falls about\n"
     "$0.85$ to $0.87$ points in all three regimes, $0.05$ to $0.07$ points beyond the class band's edge of $-0.80$;"),
    ("Consumption moves little ($+0.11$ per cent in R0 and HY, $-0.08$ per cent in MCE), inside a",
     "Consumption moves little ($+0.08$ per cent in R0 and HY, $-0.07$ per cent in MCE), inside a"),
    ("Dwelling investment falls about $0.30$ per cent in R0 and HY, inside the band (it fell $0.73$ per cent, just below it, at the\n"
     "ported dwelling speeds; row SP.L1), and rises $0.33$ per cent in MCE.  The policy rate eases $0.14$ to $0.21$ points,\n"
     "inside its band.  Unemployment rises $0.14$ points in R0 and HY (quarter 10) and $0.30$ points in MCE (quarter 4),",
     "Dwelling investment falls about $0.31$ per cent in R0 and HY, inside the band (it fell $0.73$ per cent, just below it, at the\n"
     "ported dwelling speeds; row SP.L1), and rises $0.31$ per cent in MCE.  The policy rate eases $0.15$ to $0.21$ points,\n"
     "inside its band.  Unemployment rises $0.14$ points in R0 and HY (quarters 6 and 10) and $0.29$ points in MCE (quarter 4),"),
    ("raises GDP by about $0.09$ per cent at quarter 5 in MCE and HY,\n"
     "and in R0 leads at about $+0.03$ per cent in quarter 2,",
     "raises GDP by about $0.10$ per cent at quarters 5 to 6 in MCE and HY,\n"
     "and in R0 leads at about $+0.04$ per cent in quarter 2,"),
    ("Business investment falls slightly ($-0.12$ to\n"
     "$-0.18$ per cent) where the class has it rising; this is one of the model's three standing sign disagreements.",
     "Business investment rises slightly in R0 and HY\n"
     "($+0.07$ per cent), short of the band, and falls slightly in MCE ($-0.09$ per cent) where the class has it rising, one of the model's\n"
     "standing sign disagreements (scoreboard D3)."),
    ("lowers unemployment by about $1.5$ points by quarter 6 in R0\n"
     "and HY and $1.4$ points by quarter 4 in MCE,",
     "lowers unemployment by about $1.5$ points by quarters 4 to 5 in R0\n"
     "and HY and $1.3$ points by quarter 4 in MCE,"),
    ("year-ended CPI inflation rises $0.13$ to $0.15$ points on it, where the class has inflation falling, the second standing sign\n"
     "disagreement.",
     "year-ended CPI inflation falls $0.07$ to $0.09$ points on it, the class sign (it rose $0.13$ to $0.15$ points in an earlier vintage\n"
     "[superseded 2026-10-20], when this was a standing sign disagreement)."),
    ("while unemployment rises by $0.5$ to $0.7$ points in the first quarter.",
     "while unemployment rises by $0.6$ to $0.7$ points within three quarters."),
    ("lowers the policy rate by about $0.43$ to $0.47$ points and raises\n"
     "GDP by $0.44$ per cent in R0 and $0.64$ to $0.79$ per cent in the forward regimes, with business investment up four to six per cent;",
     "lowers the policy rate by about $0.42$ to $0.45$ points and raises\n"
     "GDP by $0.37$ per cent in R0 and $0.47$ to $0.59$ per cent in the forward regimes, with business investment up $1.1$ to $2.6$ per cent;"),
    ("lowers GDP by about $0.04$ per cent in R0 and HY (quarter 12) and $0.09$ per cent in MCE\n"
     "(quarter 9), through business investment ($-0.45$ and $-0.90$ per cent)",
     "lowers GDP by about $0.04$ per cent in R0 and HY (quarter 12) and $0.08$ per cent in MCE\n"
     "(quarter 9), through business investment ($-0.44$ and $-0.87$ per cent)"),
    ("and in MCE it rises where the class has it falling, the third standing sign disagreement,",
     "and in MCE it rises where the class has it falling, a standing sign disagreement (scoreboard D3),"),
    ("raises year-ended CPI inflation by about\n"
     "$0.60$ points by quarter 3 and lowers GDP by only $0.04$ to $0.06$ per cent; unemployment \\emph{falls} by about $0.18$ points,",
     "raises year-ended CPI inflation by about\n"
     "$0.58$ points by quarter 3 and lowers GDP by only about $0.11$ per cent; unemployment \\emph{falls} by about $0.17$ points,"),
    ("raises GDP by about $0.83$ per cent at quarter 2, with imports absorbing about one per cent of their own level and the policy rate\n"
     "rising $0.10$ to $0.12$ points.",
     "raises GDP by about $0.90$ per cent at quarter 2, with imports absorbing about one per cent of their own level and the policy rate\n"
     "rising $0.09$ to $0.15$ points."),
    ("& $-0.27$ / $-0.30$ / $-0.33$ (Q7) \\\\", "& $-0.28$ / $-0.33$ / $-0.34$ (Q8--9) \\\\"),
    ("& $-0.10$ / $-0.13$ / $-0.13$ (year-ended) \\\\", "& $-0.09$ / $-0.13$ / $-0.12$ (year-ended) \\\\"),
    ("& $-0.28$ / $-0.39$ / $-0.31$ \\\\", "& $-0.27$ / $-0.37$ / $-0.28$ \\\\"),
    ("& business $-1.02$ / $-0.74$ / $-1.18$; dwellings $-0.85$ / $-0.76$ / $-0.87$ \\\\",
     "& business $-1.07$ / $-0.83$ / $-1.30$; dwellings $-0.85$ / $-0.76$ / $-0.87$ \\\\"),
    ("& $0.56$ / $0.90$ / $0.95$ appreciation \\\\", "& $0.50$ / $0.81$ / $0.87$ appreciation \\\\"),
    ("& $-0.96$ / $-0.96$ / $-0.95$ \\\\", "& $-0.99$ / $-0.96$ / $-0.98$ \\\\"),
    ("& $-0.84$ / $-0.83$ / $-0.83$ (year-ended) \\\\", "& $-0.87$ / $-0.85$ / $-0.86$ (year-ended) \\\\"),
    ("& consumption $+0.11$ / $-0.08$ / $+0.11$; business $-0.53$ / $-0.57$ / $-0.52$ \\\\",
     "& consumption $+0.08$ / $-0.07$ / $+0.08$; business $-1.17$ / $-0.85$ / $-1.16$ \\\\"),
    ("& $+0.71$ / $+0.70$ / $+0.66$ (permanent shock) \\\\", "& $+0.86$ / $+0.81$ / $+0.79$ (permanent shock) \\\\"),
    ("and arrives in\nquarter 7, inside the one to two years", "and arrives in\nquarter 8 or 9, inside the one to two years"),
    ("Consumption is the excess: at between two-thirds of the GDP response and nearly all of it, rather than half,",
     "Consumption is the excess: at between four-fifths of the GDP response and slightly more than it, rather than half,"),
])
