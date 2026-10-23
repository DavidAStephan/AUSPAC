#!/usr/bin/env python3
"""sp_h2ar4_handacts_text.py -- ROW SP.H2aR4 hand acts (text), after SPH2AR4L1 (NO KILL; register §1.-985..-987): the user cost now CALIBRATED at the
record's coefficients (S06, S10: text and the parameter table), the business-investment deflator history on data (S08), and the regenerated table's moved
values in prose (S10 monetary MCE GDP 0.33; the term-premium shock 0.57 / 0.07; S11). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
rep(R + 'S06_investment.tex', [
 ("The two coefficients that the\ndata identify are estimated by OLS on the financial block's 1995Q1--2026Q2 range, on a history whose real\n"
  "rate is the Reserve Bank's ten-year indexed bond yield (row SP.M5; before it, the ten-year yield less\n"
  "realised inflation) and whose yield gap is measured against the cash-rate anchor plus the steady-state term premium\n"
  "(row SP.LA1): $a_i = 0.068$ (\\texttt{au\\_rkb\\_i10y}, $t = 3.88$) and $\\rho_r = 0.891$\n"
  "(\\texttt{au\\_rkb\\_ar\\_L1}, $t = 35.74$), a long-run gain of about $0.62$ on the ten-year yield (0.73 before row SP.LA1).",
  "The two remaining coefficients are\nCALIBRATED (row SP.H2aR4): $a_i = 0.068$ (\\texttt{au\\_rkb\\_i10y}) and $\\rho_r = 0.891$ (\\texttt{au\\_rkb\\_ar\\_L1}), a long-run gain of\n"
  "about $0.62$ on the ten-year yield --- the values estimated by OLS on the earlier history (real rate the ten-year indexed bond yield,\n"
  "row SP.M5; yield gap against the cash-rate anchor plus the steady-state term premium, row SP.LA1; $t = 3.88$ and $35.74$).  Since the\n"
  "business-investment deflator's history is the ABS implicit price deflator, whose relative price of capital trends down about 0.4 per cent\n"
  "a quarter, the same regression gives a wrong-signed rate leg ($-0.023$) and a model that fails the forward stability wall, so the\n"
  "coefficients are held at their earlier estimates and disclosed (disclosure 28)."),
 ("$a_i$ & \\texttt{au\\_rkb\\_i10y} & 0.068 & Estimated (OLS) & $t = 3.88$ against zero \\\\\n"
  "$\\rho_r$ & \\texttt{au\\_rkb\\_ar\\_L1} & 0.891 & Estimated (OLS) & $t = 35.74$ against zero \\\\",
  "$a_i$ & \\texttt{au\\_rkb\\_i10y} & 0.068 & Calibrated & earlier OLS ($t = 3.88$); on the data history $-0.023$ \\\\\n"
  "$\\rho_r$ & \\texttt{au\\_rkb\\_ar\\_L1} & 0.891 & Calibrated & earlier OLS ($t = 35.74$); on the data history $0.928$ \\\\"),
])
rep(R + 'S10_fiscal_monetary.tex', [
 ("The rate leg and the own lag\nare estimated on Australian data by OLS from 1995Q1, the real rate measured by the ten-year indexed bond yield\n"
  "(row SP.M5) and the yield gap against the cash-rate anchor plus the steady-state term premium (row SP.LA1):\n"
  "$\\beta_{10}$ = \\texttt{au\\_rkb\\_i10y} $=0.068$ ($t=3.88$) and $\\rho_{kb}$ = \\texttt{au\\_rkb\\_ar\\_L1}\n"
  "$=0.891$ ($t=35.74$), a long-run gain on the ten-year yield of 0.62 (0.73 before row SP.LA1).",
  "The rate leg and the own lag\nare calibrated at their OLS estimates on the earlier history (row SP.H2aR4; the real rate the ten-year indexed bond yield, row SP.M5,\n"
  "the yield gap against the cash-rate anchor plus the steady-state term premium, row SP.LA1):\n"
  "$\\beta_{10}$ = \\texttt{au\\_rkb\\_i10y} $=0.068$ ($t=3.88$ there) and $\\rho_{kb}$ = \\texttt{au\\_rkb\\_ar\\_L1}\n"
  "$=0.891$, a long-run gain on the ten-year yield of 0.62.  On the business-investment deflator's data history the same regression\n"
  "turns the rate leg wrong-signed ($-0.023$), which the coefficient policy does not adopt."),
 ("lowers GDP by about 0.28 per cent in R0,\n0.32 in MCE and 0.35 in HY,", "lowers GDP by about 0.28 per cent in R0,\n0.33 in MCE and 0.35 in HY,"),
 ("by about 0.22 per cent in R0 and HY and 0.56 in MCE, and GDP by about 0.02 and\n0.06 per cent;", "by about 0.22 per cent in R0 and HY and 0.57 in MCE, and GDP by about 0.02 and\n0.07 per cent;"),
])
rep(R + 'S11_properties.tex', [("Output troughs at about $-0.28$ per cent in R0, $-0.32$ per cent in", "Output troughs at about $-0.28$ per cent in R0, $-0.33$ per cent in")])
rep(R + 'S08_prices.tex', [
 ("The dwelling and export deflators' histories are the ABS implicit price deflators (5206 Table 5):",
  "The dwelling, export and (since row SP.H2aR4) business-investment deflators' histories are the ABS implicit price deflators (5206 Table 5):"),
 ("The\nbusiness-investment and import deflators still run their laws on history: on the data their relative-price trends move the user-cost\n"
  "estimate and the launch enough to fail a correctness wall of the forward solution, and they are parked on their laws by ruling (disclosure 28);",
  "The\nimport deflators still run their laws on history (with them on data the forward solution fails a correctness wall); on the business-investment\n"
  "deflator's data the user cost's rate leg estimates wrong-signed, so the user cost is calibrated at its earlier estimates (disclosure 28);"),
])
