#!/usr/bin/env python3
"""sp_h7_handacts_text.py -- ROW SP.H7 hand acts (text only), run after a NO-KILL landing battery: disclosure 30 and paper S07 say that AU_W is
compensation per EMPLOYEE and the real-wage gap the adjusted wage share. Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:70]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("joins the slow-mode family by R278.",
     "joins the slow-mode family by R278. Since row SP.H7 (R277, §1.-915) AU_W is compensation per EMPLOYEE: COE over the people it pays (employees and "
     "owner managers of incorporated enterprises), the national-accounts employee share of employed persons by sector from the LFS (6291.0.55.001 EQ05, "
     "seasonally adjusted by quarter-of-year means; 0.83 of employed persons in 1993, 0.91 at launch). Per employed person it had carried a -0.07 compositional "
     "drift. The real-wage gap is therefore the ADJUSTED wage share (AMECO / ECB-BASE): trend +4.4 pp over 1995-2026 against +12.1 pp for the unadjusted "
     "share, half-life 8 against 26 quarters. On it the wage lag's ex-pandemic estimate is 0.06 (t 0.78) and the indexation 0.17 (t 1.42), both kept "
     "calibrated at 0.14. Sector COE carries each sector's employee share (four exogenous AU_ESH_*, held flat outside the LFS range and at launch forward)."),
])
rep('documentation/rdp/sections/S07_labour.tex', [
    (r"$W_t$ & \texttt{AU\_W} & nominal wage per employee (level) \\",
     r"$W_t$ & \texttt{AU\_W} & compensation per employee (level; COE over employees and incorporated owner-managers) \\"),
    (r"The real wage~\eqref{eq:dd_labour_rw} is the wage deflated by" "\n" r"the non-mining value-added price $P^{Q,\secnm}$ net of trend productivity,",
     r"The real wage~\eqref{eq:dd_labour_rw} is the wage deflated by" "\n"
     r"the non-mining value-added price $P^{Q,\secnm}$ net of trend productivity; with compensation per employee over output per person employed it is" "\n"
     r"the log of the adjusted wage share, as in ECB-BASE. The wage's history is compensation of employees over the number of people it pays (the" "\n"
     r"national-accounts employee share of employed persons, by sector, from the Labour Force survey: 0.83 in 1993, 0.91 at launch); per employed person" "\n"
     r"it would carry a compositional drift of $-0.07$ as self-employment declined, and the adjusted share trends far less than the unadjusted one" "\n"
     r"($+4$ against $+12$ percentage points over 1995--2026, half-life 8 against 26 quarters). It is formed"),
])
