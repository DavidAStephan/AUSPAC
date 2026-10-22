#!/usr/bin/env python3
"""sp_m1bd_handacts_text.py -- ROWS SP.M1b + SP.M1d + SP.M10 hand acts (text only), after the NO-KILL landing battery SPM1BL1 (register §1.-938..-944):
disclosure 28 (history provenance); paper S10 (the three government equations carry their history residuals; the accounts', deposits' histories), S05
(deposit income; the house-price level's source). The shock count is a separate edit (Check I). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]; R = 'documentation/rdp/sections/'
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
rep('auspac/scenario/DISCLOSURES.txt', [
    ("Deposits, the deposit rate and the government accounts remain law histories (rows SP.M1b and a deposit-rate download).",
     "Since rows SP.M1b, SP.M1d and SP.M10 (§1.-938..-944): the government's net lending (ABS 5232, seasonally adjusted by a moving seasonal) and net "
     "financial position are data, with a revaluation residual in the net-worth identity and residuals in the net-lending accounting and the transfer rule "
     "(R294/R295; net lending's residual averages -5.9 % of quarterly GDP: the model's spending, interest and tax legs imply a stronger balance than published); "
     "the transfer instrument is social assistance / GDP; the deposit rate is the RBA's ADVERTISED 3-month term deposit rate (its moving spread to the cash "
     "rate sits in the history) and deposit income the 5206 interest-receivable ratio less an HP trend (R296/R297; the law and the data disagree in kind on "
     "history, residual mean +0.58 pp); before 2003Q3 the house-price level is back-chained on the BIS Australian index, replacing an undocumented backcast "
     "(R298; BIS's source note for that segment could not be read). The tax-ratio gaps (company tax, GST) remain law histories."),
])
rep(R + 'S10_fiscal_monetary.tex', [
    ("    + \\rho_{s1}\\,\\kappa_{wG}\\,w^G_{t-1},\n\\end{equation}",
     "    + \\rho_{s1}\\,\\kappa_{wG}\\,w^G_{t-1} + \\varepsilon^{\\tau G}_t,\n\\end{equation}"),
    ("    - w^G_{ss}\\,\\frac{\\pi^{tar}_t + i_{ss} + tp_{ss}}{100}\\,e^{-(\\pi_{ss}+\\pi^{tar}_t+\\gamma_y)/100},\n  \\end{aligned}",
     "    - w^G_{ss}\\,\\frac{\\pi^{tar}_t + i_{ss} + tp_{ss}}{100}\\,e^{-(\\pi_{ss}+\\pi^{tar}_t+\\gamma_y)/100} + \\varepsilon^{bG}_t,\n  \\end{aligned}"),
    ("  w^G_t = b^G_t + \\bigl(w^G_{t-1}+w^G_{ss}\\bigr)\\frac{Y^n_{t-1}}{Y^n_t} - w^G_{ss}\\,e^{-(\\pi_{ss}+\\pi^{tar}_t+\\gamma_y)/100}.\n\\end{equation}\n",
     "  w^G_t = b^G_t + \\bigl(w^G_{t-1}+w^G_{ss}\\bigr)\\frac{Y^n_{t-1}}{Y^n_t} - w^G_{ss}\\,e^{-(\\pi_{ss}+\\pi^{tar}_t+\\gamma_y)/100} + \\varepsilon^{wG}_t.\n\\end{equation}\n"
     "On history the three carry the published accounts (row SP.M1b): net lending and the net financial position of general government (ABS 5232,\n"
     "net lending seasonally adjusted) and transfers as social assistance benefits, each in ratio to nominal GDP and against the model's steady\n"
     "states. The residuals $\\varepsilon^{\\tau G}$, $\\varepsilon^{bG}$ and $\\varepsilon^{wG}$ are zero in simulation; on history they carry discretionary\n"
     "transfers, the net lending the spending, interest and tax legs do not cover, and the revaluations and other flows that move the stock of\n"
     "financial wealth without a transaction.\n"),
    ("smoothed blend, at weight 0.7 on the cash-rate gap and 0.3 on the ten-year gap with persistence 0.8, and\nfeeds the deposit-income offset in consumption.",
     "smoothed blend, at weight 0.7 on the cash-rate gap and 0.3 on the ten-year gap with persistence 0.8, and\nfeeds the deposit-income offset in consumption. "
     "Its history is the Reserve Bank's advertised three-month term deposit rate (row SP.M1d), so the\nrate's moving spread to the cash rate sits in the history and in the law's residual."),
])
rep(R + 'S05_households.tex', [
    ("of their own data, and transfer income is real social assistance benefits (rows SP.M1a and SP.M1c); each law carries the gap to the\ndata in a residual on history that is zero in simulation.",
     "of their own data, deposit income is household interest receivable in ratio to disposable income against the same kind of trend,\n"
     "and transfer income is real social assistance benefits (rows SP.M1a, SP.M1c and SP.M1d); each law carries the gap to the\ndata in a residual on history that is zero in simulation."),
    ("The dwelling block carries the house-price and user-cost chain. The real house-price gap is the accumulation of its change,",
     "The dwelling block carries the house-price and user-cost chain. Its history is the ABS residential property price index from 2003\n"
     "(extended past 2021 on the ABS mean dwelling price), back-chained before 2003 on the BIS index for Australia (row SP.M10); the gap\n"
     "is the CPI-deflated level less a linear trend over the window. The real house-price gap is the accumulation of its change,"),
])
