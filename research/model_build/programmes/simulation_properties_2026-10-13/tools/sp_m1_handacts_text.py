#!/usr/bin/env python3
"""sp_m1_handacts_text.py -- ROWS SP.M3 + SP.M1a + SP.M1c hand acts (text only), after the NO-KILL landing battery SPM1L1 (register §1.-934..-937): disclosure 28
(history provenance) and paper S05 / S10 (the household balance sheet's and the mortgage rate's histories). Numbers are added by a second pass if the battery
moves any quoted cell. Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
rep('auspac/scenario/DISCLOSURES.txt', [
    ("(row SP.H5F-b parked: the de-drifted data fail wall W3e by 5e-5 on the consumption host).",
     "(row SP.H5F-b parked: the de-drifted data fail wall W3e by 5e-5 on the consumption host). Since rows SP.M3, SP.M1a and SP.M1c (§1.-934..-937) the "
     "mortgage rate's history is the RBA F5 standard variable housing rate (it overstates the rate borrowers paid after about 2010; the level gap sits in "
     "the law's residual), the household debt, debt-service, financial-wealth and net-worth gaps are the RBA E2 / ABS 5206 ratios less an HP(1600) trend "
     "of their own data (R293; the debt-service ratio rebuilt from 5206 interest payable over disposable income, replacing a file of disputed provenance; "
     "the steady states and coefficients unchanged), and household transfer income is real social assistance benefits less the economy's real trend, "
     "re-centred at launch (the property-income convention). Deposits, the deposit rate and the government accounts remain law histories (rows SP.M1b and "
     "a deposit-rate download)."),
])
rep(R + 'S05_households.tex', [
    ("financial blocks (Section~\\ref{sec:dd_fiscal_monetary}); it is described here only in so far as it enters the two hosts.",
     "financial blocks (Section~\\ref{sec:dd_fiscal_monetary}); it is described here only in so far as it enters the two hosts. Its history is\n"
     "data: the debt-to-income, debt-service, financial-wealth and net-worth gaps are the Reserve Bank and ABS ratios less a statistical trend\n"
     "of their own data, and transfer income is real social assistance benefits (rows SP.M1a and SP.M1c); each law carries the gap to the\n"
     "data in a residual on history that is zero in simulation."),
])
rep(R + 'S10_fiscal_monetary.tex', [
    ("The variable mortgage rate follows the policy-rate level with full long-run pass-through and a spread,",
     "The variable mortgage rate --- its history the Reserve Bank's standard variable housing rate (row SP.M3), and the policy rate's level\n"
     "history the cash rate itself (row SP.M4) --- follows the policy-rate level with full long-run pass-through and a spread,"),
])
