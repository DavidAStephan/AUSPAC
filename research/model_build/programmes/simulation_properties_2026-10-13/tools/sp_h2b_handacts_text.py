#!/usr/bin/env python3
"""sp_h2b_handacts_text.py -- ROWS SP.H2b + SP.H2b2 hand acts (text only), after the NO-KILL landing battery SPH2BL1 (register §1.-926/-927): the
disclosures (3, 4, 11, 28, 32) and the paper's hand-typed response numbers in S01, S02, S09, S11 re-read from the SPH2BL1 class table, scoreboard (LD1)
and calibrated-leg report (model 6780f56a54b5). Usage: sp_h2b_handacts_text.py <mining mean h1..h12> <trough> <trough quarter> (tools/sp_h5_fx_mining.m
on the record). Anchors asserted once."""
import pathlib, sys
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
MM, MT, MQ = sys.argv[1], sys.argv[2], sys.argv[3]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("rate shock's CPI response is 0.05-0.07 pp past the class band (−0.85..−0.87 against −0.80, as of rows SP.H5/H5R; −0.84 before)",
     "rate shock's CPI response is 0.05-0.06 pp past the class band (−0.85..−0.86 against −0.80, as of rows SP.H2b/H2b2; −0.85..−0.87 at SP.H5, −0.84 before)"),
    ("(peak about +0.69 % in R0 and HY and +0.85 % in MCE as of rows SP.H5/H5R; the MCE peak is ABOVE the plausibility ceiling of 3 x the band's 0.24 edge "
     "= 0.72 -- the exit test D2' is NOT MET and is an OPEN item, ruling R289, §1.-925: the A$ cash-flow and income channels raise the forward-looking "
     "consumption response to a permanent commodity gain; GDP rises +0.79..+0.86 %, beyond twice the class band in every regime);",
     "(peak about +0.29 % in R0 and HY and +0.35 % in MCE as of rows SP.H2b/H2b2, §1.-927; at SP.H5 it was +0.69 / +0.85 and the MCE peak was above the "
     "plausibility ceiling 0.72 -- D2' was an OPEN item (R289, §1.-925) and is MET since SP.H2b2 estimated the mining VA price's commodity elasticity on the "
     "annual industry accounts, 1.22 -> 0.46 (R290); GDP rises +0.68..+0.73 %, beyond twice the class band in R0 and MCE);"),
    ("permanent output-gap trace is about +0.38 % at Q200 in R0 and HY and +0.51 % in MCE (as of rows SP.H5/H5R; +0.25 % before)",
     "permanent output-gap trace is about +0.24 % at Q200 in R0 and HY and +0.32 % in MCE (as of rows SP.H2b/H2b2; +0.38 / +0.51 at SP.H5, +0.25 % before)"),
    ("mining investment now falls 2.50 % on average over h1..h12 (trough -3.26 % @Q4, R0;",
     "mining investment now falls %s %% on average over h1..h12 (trough %s %% @Q%s, R0, as of rows SP.H2b/H2b2; 2.50 / -3.26 at SP.H5;" % (MM, MT, MQ)),
    ("per +100 bp the trough is about -0.27 % in R0, -0.37 % in MCE and -0.28 % in HY against a class band of -0.30..-0.12 (as of rows SP.H5/H5R)",
     "per +100 bp the trough is about -0.27 % in R0, -0.36 % in MCE and -0.28 % in HY against a class band of -0.30..-0.12 (as of rows SP.H2b/H2b2)"),
    ("(R0, record 434c34a4c6d8, the SPH5RL1 battery;", "(R0, record 6780f56a54b5, the SPH2BL1 battery; unchanged at this rounding since 434c34a4c6d8;"),
    ("28. The nominal layer re-bases prices at the vintage's chain-volume reference year (2025-26 now), and the bridge's mining and export price levels drift "
     "far ahead of any plausible data history; nominal shares are reliable near launch only (§1.-725).",
     "28. The nominal layer re-bases prices at the vintage's chain-volume reference year (2025-26 now). Since rows SP.H2a and SP.H2b (§1.-918, §1.-926) the "
     "export, mining, dwellings, non-market and farm VA price histories are DATA (the ABS 5206 IPDs; the SP.P1d industry deflators -- 5204 FY current-price "
     "benchmarks on 5206 volumes, Denton within the year on indicators, the last four quarters extrapolated with the benchmark ratio held), so nominal VA "
     "by sector equals the industry accounts on history; the farm price is the market price plus a time-varying add-factor (agriculture has no price "
     "law), held on the projection. The government-consumption and public-investment EXPENDITURE prices are still the non-market VA price (row SP.H3). "
     "The mining VA price's commodity elasticity is ESTIMATED on the annual data (R290, §1.-927): 0.46 on impact (ported 1.22, which the archived model "
     "estimated on the bulk EXPORT price, an output price), long-run leverage 0.58 (1.53). [superseded 2026-10-20] the bridge's mining and export price "
     "levels drifted far ahead of any plausible data history; nominal shares were reliable near launch only (§1.-725)."),
])

rep(R + 'S01_intro.tex', [
    ("raises GDP by about 0.86 per cent in R0 (0.81 in MCE, 0.79 in HY), roughly\ntwo and a half times the class band, and leaves an output gap of about $+0.38$ per cent at quarter 200,",
     "raises GDP by about 0.73 per cent in R0 (0.71 in MCE, 0.68 in HY), roughly\ntwice the class band, and leaves an output gap of about $+0.24$ per cent at quarter 200,"),
    ("consumption rises about 0.69--0.85 per cent; business investment, led by mining, rises about 2.1--2.5 per\ncent",
     "consumption rises about 0.29--0.35 per cent; business investment, led by mining, rises about 2.5 per\ncent"),
])

rep(R + 'S02_overview.tex', [
    ("& GDP (\\%)             & $-0.28$ & $-0.33$ & $-0.34$ & $-0.68$ to $-0.147$", "& GDP (\\%)             & $-0.27$ & $-0.33$ & $-0.34$ & $-0.68$ to $-0.147$"),
    ("& Consumption (\\%)     & $-0.27$ & $-0.37$ & $-0.28$ & $-0.30$ to $-0.12$", "& Consumption (\\%)     & $-0.27$ & $-0.36$ & $-0.28$ & $-0.30$ to $-0.12$"),
    ("& CPI y/y (pp)         & $-0.09$ & $-0.13$ & $-0.12$ & $-0.157$ to $-0.054$", "& CPI y/y (pp)         & $-0.09$ & $-0.12$ & $-0.12$ & $-0.157$ to $-0.054$"),
    ("& Consumption (\\%)     & $+0.11$ & $+0.19$ & $+0.11$ & $-0.75$ to $-0.24$", "& Consumption (\\%)     & $+0.11$ & $+0.20$ & $+0.11$ & $-0.75$ to $-0.24$"),
    ("& GDP (\\%)             & $-0.99$ & $-0.96$ & $-0.98$ & $-1.42$ to $-0.3$", "& GDP (\\%)             & $-0.95$ & $-0.96$ & $-0.95$ & $-1.42$ to $-0.3$"),
    ("& Consumption (\\%)     & $+0.08$ & $-0.07$ & $+0.08$ & $-0.9$ to $0.3$", "& Consumption (\\%)     & $+0.17$ & $-0.09$ & $+0.17$ & $-0.9$ to $0.3$"),
    ("& CPI y/y (pp)         & $-0.87$ & $-0.85$ & $-0.86$ & $-0.8$ to $-0.386$", "& CPI y/y (pp)         & $-0.86$ & $-0.85$ & $-0.86$ & $-0.8$ to $-0.386$"),
    ("& GDP (\\%)             & $+0.86$ & $+0.81$ & $+0.79$ & $0.33$ to $0.35$", "& GDP (\\%)             & $+0.73$ & $+0.71$ & $+0.68$ & $0.33$ to $0.35$"),
    ("& Consumption (\\%)     & $+0.69$ & $+0.85$ & $+0.69$ & above $0.24$", "& Consumption (\\%)     & $+0.29$ & $+0.35$ & $+0.29$ & above $0.24$"),
    ("& Unemployment (pp)    & $-0.06$ & $-0.10$ & $-0.05$ & none", "& Unemployment (pp)    & $-0.04$ & $-0.06$ & $-0.03$ & none"),
    ("lowers GDP by about 0.28 per cent at the trough\nin R0,", "lowers GDP by about 0.27 per cent at the trough\nin R0,"),
    ("and by 0.37 per cent in MCE, just\nbeyond it,", "and by 0.36 per cent in MCE, just\nbeyond it,"),
    ("0.09 percentage points in R0, 0.13 in MCE and 0.12 in HY, inside the band.", "0.09 percentage points in R0 and 0.12 in MCE and HY, inside the band."),
    ("Consumption first rises, by about 0.11 per cent in R0 and HY and 0.19 per cent in MCE, and then dips",
     "Consumption first rises, by about 0.11 per cent in R0 and HY and 0.20 per cent in MCE, and then dips"),
    ("lowers year-ended CPI inflation by about 0.85 to 0.87 percentage points, just", "lowers year-ended CPI inflation by about 0.85 to 0.86 percentage points, just"),
    ("about 0.86 per cent in R0 (0.81 in MCE, 0.79 in HY), roughly two and a half times the class band; the feature\n"
     "reference shows an excess on the same side, and converting commodity income to Australian dollars (row SP.H5) adds to it.\n"
     "Consumption rises by about 0.69 per cent in R0 and HY because household income counts the residents' trading gain, and by\n"
     "0.85 per cent in MCE, above the plausibility ceiling of three times the band's edge (an open item, disclosure~4); year-ended CPI",
     "about 0.73 per cent in R0 (0.71 in MCE, 0.68 in HY), roughly twice the class band; the feature\n"
     "reference shows an excess on the same side.\n"
     "Consumption rises by about 0.29 per cent in R0 and HY because household income counts the residents' trading gain, and by\n"
     "0.35 per cent in MCE (disclosure~4); year-ended CPI"),
    ("R0 sits inside the class band on 26, MCE on 23 and HY on\n25 (Section~\\ref{sec:properties}).", "R0 sits inside the class band on 25, MCE on 23 and HY on\n24 (Section~\\ref{sec:properties})."),
])

rep(R + 'S09_trade.tex', [
    ("& $-3.01$ (Q4)   & $-2.99$ (Q3)   & $-3.00$ (Q3)", "& $-3.03$ (Q4)   & $-3.00$ (Q3)   & $-3.02$ (Q3)"),
    ("& $-0.28$ (Q14)  & $-0.23$ (Q2)   & $-0.28$ (Q2)", "& $-0.28$ (Q14)  & $-0.22$ (Q2)   & $-0.28$ (Q2)"),
    ("& $-0.99$ (Q4)   & $-0.96$ (Q4)   & $-0.98$ (Q4)", "& $-0.95$ (Q4)   & $-0.96$ (Q4)   & $-0.95$ (Q4)"),
    ("& $+0.35$ (Q14)  & $+0.34$ (Q7)   & $+0.34$ (Q7)", "& $+0.35$ (Q14)  & $+0.34$ (Q6)   & $+0.35$ (Q7)"),
    ("& $+0.19$ (Q200) & $+0.21$ (Q66)  & $+0.20$ (Q61)", "& $+0.20$ (Q200) & $+0.22$ (Q66)  & $+0.22$ (Q61)"),
    ("& $+0.01$ (Q200) & $+0.10$ (Q6)   & $+0.10$ (Q5)", "& $+0.01$ (Q200) & $+0.10$ (Q6)   & $+0.10$ (Q6)"),
    ("& $-0.60$ (Q11)  & $-0.63$ (Q56)  & $-0.62$ (Q59)", "& $-0.60$ (Q11)  & $-0.64$ (Q57)  & $-0.63$ (Q59)"),
    ("& $+2.36$ (Q200) & $+2.10$ (Q160) & $+2.16$ (Q160)", "& $+2.36$ (Q200) & $+2.17$ (Q160) & $+2.20$ (Q160)"),
    ("& $+2.08$ (Q114) & $+2.10$ (Q160) & $+2.01$ (Q160)", "& $+1.79$ (Q114) & $+1.81$ (Q160) & $+1.73$ (Q160)"),
    ("& $+0.86$ (Q200) & $+0.81$ (Q160) & $+0.79$ (Q160)", "& $+0.73$ (Q200) & $+0.71$ (Q160) & $+0.68$ (Q160)"),
    ("& $-2.14$ (Q200) & $-2.52$ (Q153) & $-2.35$ (Q152)", "& $-2.14$ (Q200) & $-2.38$ (Q157) & $-2.27$ (Q157)"),
    ("Year-ended CPI inflation falls about 0.85 to 0.87 percentage points, just past the band",
     "Year-ended CPI inflation falls about 0.85 to 0.86 percentage points, just past the band"),
    ("Consumption moves little ($+0.08$ per cent in R0 and HY, $-0.07$ per cent in MCE), since household income carries the real-income",
     "Consumption moves little ($+0.17$ per cent in R0 and HY, $-0.09$ per cent in MCE), since household income carries the real-income"),
    ("GDP peaks at about 0.10 per cent at Q5 to Q6 in MCE and HY,", "GDP peaks at about 0.10 per cent at Q6 in MCE and HY,"),
    ("and falls slightly in MCE ($-0.09$ per cent), short of a positive band in every regime.", "and falls slightly in MCE ($-0.11$ per cent), short of a positive band in every regime."),
])

rep(R + 'S11_properties.tex', [
    ("INSIDE/OUTSIDE (the SPH5RL1 battery, 2026-10-20, model 434c34a4c6d8)", "INSIDE/OUTSIDE (the SPH2BL1 battery, 2026-10-20, model 6780f56a54b5)"),
    ("auspac/ledger/SPH5RL1.done                   the record battery's scoreboard D0-D5 (landing tier, 2026-10-20)",
     "auspac/ledger/SPH2BL1.done                   the record battery's scoreboard D0-D5 (landing tier, 2026-10-20)"),
    ("LR1-LR5 at T = 200 (the SPH5RL1 battery, model 434c34a4c6d8)", "LR1-LR5 at T = 200 (the SPH2BL1 battery, model 6780f56a54b5)"),
    ("the six calibrated legs at 0.5x / 2x (model 434c34a4c6d8)", "the six calibrated legs at 0.5x / 2x (model 6780f56a54b5)"),
    ("GDP (\\%) & $[-0.68, -0.147]$ & $-0.28$ (Q9) & $-0.33$ (Q8) & $-0.34$ (Q9) \\\\", "GDP (\\%) & $[-0.68, -0.147]$ & $-0.27$ (Q9) & $-0.33$ (Q8) & $-0.34$ (Q9) \\\\"),
    ("& $-0.27$ (Q10) & $-0.37$ (Q17) & $-0.28$ (Q22) \\\\", "& $-0.27$ (Q10) & $-0.36$ (Q17) & $-0.28$ (Q25) \\\\"),
    ("& $-0.19$ (Q9) & $-0.32$ (Q7) & $-0.34$ (Q8) \\\\", "& $-0.19$ (Q9) & $-0.32$ (Q7) & $-0.35$ (Q8) \\\\"),
    ("& $-0.41$ (Q10) & $-0.40$ (Q12) & $-0.45$ (Q14) \\\\", "& $-0.40$ (Q10) & $-0.40$ (Q12) & $-0.44$ (Q14) \\\\"),
    ("& $-0.09$ (Q7) & $-0.13$ (Q6) & $-0.12$ (Q7) \\\\", "& $-0.09$ (Q7) & $-0.12$ (Q6) & $-0.12$ (Q7) \\\\"),
    ("Output troughs at about $-0.28$ per cent in R0,", "Output troughs at about $-0.27$ per cent in R0,"),
    ("imports\nabout $0.40$ to $0.45$ per cent", "imports\nabout $0.40$ to $0.44$ per cent"),
    ("troughs at about $-0.09$ points in R0, $-0.13$ points in\nMCE and $-0.12$ points in HY", "troughs at about $-0.09$ points in R0, $-0.12$ points in\nMCE and $-0.12$ points in HY"),
    ("Of the forty banded cells, 26 lie inside\n"
     "the band in R0, 23 in MCE and 25 in HY.  Three cells lie beyond twice the nearer band edge, the GDP response to a permanent\n"
     "commodity-price rise in each regime (below).",
     "Of the forty banded cells, 25 lie inside\n"
     "the band in R0, 23 in MCE and 24 in HY.  Two cells lie beyond twice the nearer band edge, the GDP response to a permanent\n"
     "commodity-price rise in R0 and MCE (below)."),
    ("Consumption first rises (about $0.11$ per cent in R0 and HY, $0.19$ per cent in MCE) and then dips",
     "Consumption first rises (about $0.11$ per cent in R0 and HY, $0.20$ per cent in MCE) and then dips"),
    ("and the policy rate rises $0.15$ to $0.22$ points", "and the policy rate rises $0.16$ to $0.22$ points"),
    ("lowers GDP by about $0.99$ per cent in R0, $0.96$ per cent in MCE and\n$0.98$ per cent in HY,", "lowers GDP by about $0.95$ per cent in R0, $0.96$ per cent in MCE and\n$0.95$ per cent in HY,"),
    ("so business investment falls $1.17$, $0.85$ and $1.16$ per cent", "so business investment falls $1.14$, $0.84$ and $1.13$ per cent"),
    ("$0.85$ to $0.87$ points in all three regimes, $0.05$ to $0.07$ points beyond the class band's edge of $-0.80$;",
     "$0.85$ to $0.86$ points in all three regimes, $0.05$ to $0.06$ points beyond the class band's edge of $-0.80$;"),
    ("Consumption moves little ($+0.08$ per cent in R0 and HY, $-0.07$ per cent in MCE), inside a",
     "Consumption moves little ($+0.17$ per cent in R0 and HY, $-0.09$ per cent in MCE), inside a"),
    ("Dwelling investment falls about $0.31$ per cent in R0 and HY,", "Dwelling investment falls about $0.30$ per cent in R0 and HY,"),
    ("The policy rate eases $0.15$ to $0.21$ points,", "The policy rate eases $0.15$ to $0.20$ points,"),
    ("raises business investment by about $2.5$ per cent in R0,\n$2.1$ per cent in MCE and $2.4$ per cent in HY and consumption by about $0.69$ per cent in R0 and HY and $0.85$ per cent in MCE, inside\n"
     "their bands; household income counts the residents' trading gain (disclosure 4).  The commodity price is the real US-dollar index, and the\n"
     "cash flow and income it generates are converted to Australian dollars (since row SP.H5), which raises these responses; MCE consumption now exceeds\n"
     "the plausibility ceiling of three times the band's lower edge ($0.72$), an open item (disclosure 4).  GDP rises $0.79$ to $0.86$ per cent, about two and a half times the\n"
     "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.1$ to $2.5$ per cent against a band of $1.0$ to $1.5$.",
     "raises business investment by about $2.5$ per cent in every regime and consumption by about $0.29$ per cent in R0 and HY and $0.35$ per cent in MCE, inside\n"
     "their bands; household income counts the residents' trading gain (disclosure 4).  The commodity price is the real US-dollar index, and the\n"
     "cash flow and income it generates are converted to Australian dollars (row SP.H5).  The mining value-added price passes on a little under half of a\n"
     "commodity price change on impact, its elasticity estimated on the annual industry accounts (row SP.H2b2; the archived model's $1.22$ was\n"
     "estimated on the bulk export price); at the archived elasticity MCE consumption rose $0.85$ per cent, above the plausibility ceiling.  GDP rises $0.68$ to $0.73$ per cent, about twice the\n"
     "class band of $0.33$ to $0.35$, and the real exchange rate appreciates $2.1$ to $2.4$ per cent against a band of $1.0$ to $1.5$."),
    ("and the policy rate rises $0.12$ to $0.22$ points.  The anchor's", "and the policy rate rises $0.08$ to $0.14$ points (below the band's $0.12$ in R0 and HY).  The anchor's"),
    ("raises GDP by about $0.10$ per cent at quarters 5 to 6 in MCE and HY,", "raises GDP by about $0.10$ per cent at quarter 6 in MCE and HY,"),
    ("and falls slightly in MCE ($-0.09$ per cent) where the class has it rising,", "and falls slightly in MCE ($-0.11$ per cent) where the class has it rising,"),
    ("Its GDP trough of $-0.28$ to\n$-0.34$ per cent", "Its GDP trough of $-0.27$ to\n$-0.34$ per cent"),
    ("& $-0.28$ / $-0.33$ / $-0.34$ (Q8--9) \\\\", "& $-0.27$ / $-0.33$ / $-0.34$ (Q8--9) \\\\"),
    ("& $-0.09$ / $-0.13$ / $-0.12$ (year-ended) \\\\", "& $-0.09$ / $-0.12$ / $-0.12$ (year-ended) \\\\"),
    ("& $-0.27$ / $-0.37$ / $-0.28$ \\\\", "& $-0.27$ / $-0.36$ / $-0.28$ \\\\"),
    ("& $-0.99$ / $-0.96$ / $-0.98$ \\\\", "& $-0.95$ / $-0.96$ / $-0.95$ \\\\"),
    ("& $-0.87$ / $-0.85$ / $-0.86$ (year-ended) \\\\", "& $-0.86$ / $-0.85$ / $-0.86$ (year-ended) \\\\"),
    ("& consumption $+0.08$ / $-0.07$ / $+0.08$; business $-1.17$ / $-0.85$ / $-1.16$ \\\\", "& consumption $+0.17$ / $-0.09$ / $+0.17$; business $-1.14$ / $-0.84$ / $-1.13$ \\\\"),
    ("& $+0.86$ / $+0.81$ / $+0.79$ (permanent shock) \\\\", "& $+0.73$ / $+0.71$ / $+0.68$ (permanent shock) \\\\"),
    ("Unemployment\nrises about $0.06$ points in R0 and $0.09$ points in HY, below the band of $0.11$ to $0.22$ points, and $0.13$ points in MCE, inside it; a",
     "Unemployment\nrises about $0.05$ points in R0, $0.10$ points in MCE and $0.06$ points in HY, all below the band of $0.11$ to $0.22$ points (MCE's was $0.13$, inside it, in an earlier vintage [superseded 2026-10-20]); a"),
    ("in every regime ($-0.28$ to $-0.34$\nagainst", "in every regime ($-0.27$ to $-0.34$\nagainst"),
    ("inflation, at $-0.09$ to $-0.13$ points on the record,", "inflation, at $-0.09$ to $-0.12$ points on the record,"),
    ("($-0.35$ per cent in MCE on the record against", "($-0.36$ per cent in MCE on the record against"),
    ("unemployment smaller ($+0.05$, $+0.10$ and $+0.07$ points in", "unemployment smaller ($+0.05$, $+0.10$ and $+0.06$ points in"),
])
