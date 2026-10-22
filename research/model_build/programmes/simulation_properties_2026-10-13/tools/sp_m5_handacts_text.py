#!/usr/bin/env python3
"""sp_m5_handacts_text.py -- ROWS SP.M5 + SP.FIX1 + SP.M7 hand acts (text), after the NO-KILL landing battery SPM5L1 (register §1.-945..-951): disclosure 28
(history provenance: the real rate, the US block, R303, R301); the paper's user-cost passages (S06, S10: the re-estimated coefficients and the long-run-gain
argument, which the new estimate reverses) and S10's prose around the regenerated response table. Values are the live model's (model_facts, SPM5L1's
class table). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
rep('auspac/scenario/DISCLOSURES.txt', [
    ("The tax-ratio gaps (company tax, GST) remain law histories.",
     "The tax-ratio gaps (company tax, GST) remain law histories. Since rows SP.M5 and SP.M7 (§1.-945..-951): the user cost's real rate is the RBA 10-year "
     "INDEXED bond yield (R300; a 5-quarter hole, 2013Q3-2014Q3, filled from the 10-year yield less market economists' expectations) instead of the 10-year "
     "yield less REALISED inflation, and the user-cost law re-estimated on it is slower (persistence 0.67, was 0.23) with a long-run gain of 0.73 on the "
     "10-year rate (was 0.91); the US policy rate is the effective federal funds rate, US inflation the CPI, the US term premium the NY Fed ACM estimate, the "
     "US anchors at their steady states (R302); Australia's term premium, for which there is no data, is held at zero on history with its residual carrying "
     "the US premium's drive (R303); corporate leverage and the two credit spreads are reporting-only (no live reader) and keep their law histories (R301)."),
])
rep(R + 'S06_investment.tex', [
    ("data identify are estimated by OLS on the financial block's 1995Q1--2026Q2 range:\n"
     "$a_i = 0.703$ (\\texttt{au\\_rkb\\_i10y}, $t = 5.37$) and $\\rho_r = 0.228$\n"
     "(\\texttt{au\\_rkb\\_ar\\_L1}, $t = 2.69$), a long-run gain of about $0.91$ on the ten-year yield.",
     "data identify are estimated by OLS on the financial block's 1995Q1--2026Q2 range, on a history whose real\n"
     "rate is the Reserve Bank's ten-year indexed bond yield (row SP.M5; before it, the ten-year yield less\n"
     "realised inflation): $a_i = 0.242$ (\\texttt{au\\_rkb\\_i10y}, $t = 7.49$) and $\\rho_r = 0.668$\n"
     "(\\texttt{au\\_rkb\\_ar\\_L1}, $t = 16.07$), a long-run gain of about $0.73$ on the ten-year yield."),
    ("reference's static Jorgenson coefficient: $a_\\pi = 1-\\rho_r = 0.772$ gives a gain of exactly one",
     "reference's static Jorgenson coefficient: $a_\\pi = 1-\\rho_r = 0.332$ gives a gain of exactly one"),
    ("$a_{rp} = (1-\\rho_r)\\,uc_{ss} = 1.910$; $a_{cg} = (1-\\rho_r)(1-\\delta) = 0.762$; and\n"
     "$a_{cit} = 2.728$, $(1-\\rho_r)$ times the tax-wedge gain $uc_{ss}/(1-\\tau^{cit}_{ss})$. The single\n"
     "long-rate leg proxies both the long and the short funding rate: the reference's cost of capital\n"
     "carries a cash-rate leg as well, so a long-run gain above the reference's long-rate weight is\n"
     "what a single estimated proxy should deliver.",
     "$a_{rp} = (1-\\rho_r)\\,uc_{ss} = 0.822$; $a_{cg} = (1-\\rho_r)(1-\\delta) = 0.328$; and\n"
     "$a_{cit} = 1.174$, $(1-\\rho_r)$ times the tax-wedge gain $uc_{ss}/(1-\\tau^{cit}_{ss})$. The single\n"
     "long-rate leg stands for both the long and the short funding rate; the reference's cost of capital\n"
     "weights them about 0.75 and 0.25, and the estimated long-run gain, 0.73, sits close to the long-rate\n"
     "weight alone, so the cash rate reaches the user cost only through the ten-year yield's expected\n"
     "policy path."),
])
rep(R + 'S10_fiscal_monetary.tex', [
    ("are estimated on Australian data by OLS from 1995Q1: $\\beta_{10}$ = \\texttt{au\\_rkb\\_i10y} $=0.703$\n"
     "($t=5.37$) and $\\rho_{kb}$ = \\texttt{au\\_rkb\\_ar\\_L1} $=0.228$ ($t=2.69$), a long-run gain on the\n"
     "ten-year yield of 0.911.  The reference's user cost read a weighted cost of capital\n"
     "with weights of about 0.75 on the long rate and 0.25 on the cash rate; the single long-rate leg proxies\n"
     "both, so its gain exceeds the reference's long-rate weight (block report).  The other coefficients are\n"
     "derived so that each long-run gain equals the reference's static identity: $\\beta_f = 1-\\rho_{kb} = 0.772$",
     "are estimated on Australian data by OLS from 1995Q1, the real rate measured by the ten-year indexed bond yield\n"
     "(row SP.M5): $\\beta_{10}$ = \\texttt{au\\_rkb\\_i10y} $=0.242$ ($t=7.49$) and $\\rho_{kb}$ = \\texttt{au\\_rkb\\_ar\\_L1}\n"
     "$=0.668$ ($t=16.07$), a long-run gain on the ten-year yield of 0.729.  The reference's user cost read a weighted cost\n"
     "of capital with weights of about 0.75 on the long rate and 0.25 on the cash rate; the estimated gain sits close to the\n"
     "long-rate weight alone (block report).  The other coefficients are\n"
     "derived so that each long-run gain equals the reference's static identity: $\\beta_f = 1-\\rho_{kb} = 0.332$"),
    ("A one-quarter 100 basis point rise lowers GDP by about 0.27 per cent in R0,\n"
     "0.30 in MCE and 0.33 in HY, inside the band, and year-ended CPI inflation by about 0.10, 0.13 and 0.13\n"
     "percentage points, inside it.  Unemployment rises by about 0.05 percentage points in R0, 0.07 in HY and\n"
     "0.10 in MCE, below the band's 0.11 in every regime;",
     "A one-quarter 100 basis point rise lowers GDP by about 0.28 per cent in R0,\n"
     "0.32 in MCE and 0.34 in HY, inside the band, and year-ended CPI inflation by about 0.09, 0.12 and 0.12\n"
     "percentage points, inside it.  Unemployment rises by about 0.05 percentage points in R0, 0.06 in HY and\n"
     "0.10 in MCE, below the band's 0.11 in every regime;"),
    ("The real exchange rate appreciates by 0.56 to 0.95 per\ncent, inside its band.",
     "The real exchange rate appreciates by 0.50 to 0.87 per\ncent, inside its band."),
    ("by about 1.00 per cent on impact in R0 and 1.20 per cent at the peak (MCE 1.20, HY 1.19), inside the band.",
     "by about 1.00 per cent on impact in R0 and 1.20 per cent at the peak (MCE 1.21, HY 1.20), inside the band."),
    ("Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.20 in MCE,",
     "Consumption first rises, by about 0.11 per cent in R0 and HY and\n0.19 in MCE,"),
    ("The policy rate rises by\n0.16 to 0.23 points at an annual rate,",
     "The policy rate rises by\n0.16 to 0.22 points at an annual rate,"),
    ("(before\nrow SP.K4 it fell in MCE and HY, and before row SP.K6b in MCE).",
     "(before\nrow SP.K4 it fell in MCE and HY, and before row SP.K6b in MCE; at the records between rows SP.H2 and SP.M10 it fell in MCE\nagain, by about 0.70 per cent, and the slower user cost of row SP.M5 restored the rise)."),
    ("A 100 basis point term-premium rise moves the yield about one-for-one on impact\n"
     "and lowers business investment by about 1.1 per cent and GDP by about 0.12 per cent in every regime; the\n"
     "class has no band for it.",
     "A 100 basis point term-premium rise moves the yield about one-for-one on impact\n"
     "and lowers business investment by about 0.34 per cent in R0 and HY and 0.73 in MCE, and GDP by about 0.03 and\n"
     "0.08 per cent; the class has no band for it.  The user cost passes less of the yield since row SP.M5 (a\n"
     "long-run gain of 0.73, was 0.91, and a slower adjustment), which lowers them by about a fifth in R0 (business investment\n"
     "$-0.44$ per cent at the previous record; the 1.1 per cent this paragraph quoted was older still)."),
])
