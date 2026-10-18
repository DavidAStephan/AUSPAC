#!/usr/bin/env python3
"""sp_h4_handacts_text.py -- ROW SP.H4 hand acts (text only), run after a NO-KILL landing battery: disclosure 2 and paper S07 say that market
total hours carry the Labour Account's relative hours per worker. Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:70]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("(AU_L_MKT = market heads x the AGGREGATE hours per worker -- no market-sector hours data exist)",
     "(AU_L_MKT = market heads x the aggregate hours per worker x the market's RELATIVE hours per worker AU_HMKT_REL_L, from the Labour Account's "
     "hours actually worked by industry, ABS 6150.0.55.003, since row SP.H4 (R277, §1.-914): market hours per worker are 2.7 % above the all-industry "
     "average on 1994Q3-2026Q2 and 3.5 % above at launch, held flat outside the ABS range and at the launch value forward; [superseded 2026-10-18, row "
     "SP.H4] market heads x the AGGREGATE hours per worker -- no market-sector hours data exist)"),
    ("market HEADS are the residual, hours / (trend hours x hours per worker).",
     "market HEADS are the residual, hours / (trend hours x hours per worker x relative hours)."),
])
rep('documentation/rdp/sections/S07_labour.tex', [
    (r"$L^{mkt}_t$ & \texttt{AU\_L\_MKT} & market total hours, the PAC host (market heads $\times$ hours per worker) \\",
     r"$L^{mkt}_t$ & \texttt{AU\_L\_MKT} & market total hours, the PAC host (market heads $\times$ hours per worker $\times$ relative hours) \\"),
    (r"$N^{mkt}_t$ & \texttt{AU\_N\_MKT} & market employment in heads, the residual $L^{mkt}_t / e^{h^{tr}_t + h_t}$ (persons) \\",
     r"$N^{mkt}_t$ & \texttt{AU\_N\_MKT} & market employment in heads, the residual $L^{mkt}_t / e^{h^{tr}_t + h_t + h^{rel}_t}$ (persons) \\"
     "\n"
     r"$h^{rel}_t$ & \texttt{AU\_HMKT\_REL\_L} & market hours per worker relative to all industries (log; exogenous, Labour Account) \\"),
    (r"and market heads are the identity residual $N^{mkt}_t = L^{mkt}_t / e^{h^{tr}_t + h_t}$, so hours per worker move first and heads",
     r"and market heads are the identity residual $N^{mkt}_t = L^{mkt}_t / e^{h^{tr}_t + h_t + h^{rel}_t}$, so hours per worker move first and heads"),
    (r"follow on every class shock, and GDP per hour is procyclical on impact. The",
     r"follow on every class shock, and GDP per hour is procyclical on impact. The history of market hours is the ABS Labour Account's hours actually"
     "\n"
     r"worked in the market industries (all industries less agriculture, mining, public administration, education and health; 6150.0.55.003): $h^{rel}_t$, the"
     "\n"
     r"log ratio of market to all-industry hours per worker, averages $+0.027$ and is $+0.035$ at launch (part-time growth in health and education lowers"
     "\n"
     r"the all-industry average); it also enters trend market hours, so it cancels in the target distance, and it is held at its launch value forward. The"),
])
