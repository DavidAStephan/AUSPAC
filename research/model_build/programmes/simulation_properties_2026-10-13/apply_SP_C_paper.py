#!/usr/bin/env python3
"""apply_SP_C_paper.py -- ROW SP.C hand act: the paper's labour section (S07) describes the hours host (R212, register §1.-813).
Anchors asserted once; refuses a second run (sentinel ROW SP.C in S07)."""
import pathlib, sys
f = pathlib.Path(__file__).resolve().parents[4] / 'documentation' / 'rdp' / 'sections' / 'S07_labour.tex'
s = f.read_text(encoding='utf-8'); assert 'row SP.C' not in s, 'refusing a second run'
R = [
("The labour block of the model of record has two behavioural cores and an accounting shell around them. Market employment is a\n"
 "polynomial adjustment cost (PAC) host that error-corrects towards a desired level built from trend employment and a cyclical\n"
 "labour-demand state; employment in the non-market, mining and agricultural industries follows those industries' output.",
 "The labour block of the model of record has two behavioural cores and an accounting shell around them. Firms choose total hours,\n"
 "their actual margin: market total hours is a polynomial adjustment cost (PAC) host that error-corrects towards a desired level built\n"
 "from trend market hours and a cyclical labour requirement, hours per worker follow the output gap, and market heads are the residual,\n"
 "total hours divided by hours per worker (row SP.C of the development record, ruling R212). Employment in the non-market, mining and\n"
 "agricultural industries follows those industries' output."),
("$N^{mkt}_t$ & \\texttt{AU\\_N\\_MKT} & market employment, the PAC host (persons) \\\\\n"
 "$\\tgt{n}_t$ & \\texttt{AU\\_N\\_TARGET} & composite employment target (log) \\\\\n"
 "$n^{O}_t$ & \\texttt{AU\\_N\\_O} & trend component of the target (log) \\\\\n"
 "$\\gap{n}_t$ & \\texttt{AU\\_N\\_HAT} & cyclical component of the target, the ``hat'' (log deviation) \\\\\n",
 "$L^{mkt}_t$ & \\texttt{AU\\_L\\_MKT} & market total hours, the PAC host (market heads $\\times$ hours per worker) \\\\\n"
 "$N^{mkt}_t$ & \\texttt{AU\\_N\\_MKT} & market employment in heads, the residual $L^{mkt}_t / e^{h^{tr}_t + h_t}$ (persons) \\\\\n"
 "$h_t$, $h^{tr}_t$ & \\texttt{AU\\_H\\_GAP}, \\texttt{AU\\_HRS\\_TR\\_L} & hours per worker: cyclical gap (fraction) and trend (log) \\\\\n"
 "$\\tgt{n}_t$ & \\texttt{AU\\_L\\_TARGET} & composite target for market hours (log) \\\\\n"
 "$n^{O}_t$ & \\texttt{AU\\_L\\_O} & trend component of the target, trend market hours (log) \\\\\n"
 "$\\gap{n}_t$ & \\texttt{AU\\_L\\_HAT} & cyclical component of the target, the ``hat'' (log deviation) \\\\\n"
 "$L_t$, $\\mathit{yph}_t$ & \\texttt{AU\\_L\\_TOT}, \\texttt{AU\\_YPH\\_L} & total hours worked, all industries, and log GDP per hour \\\\\n"),
("  + a_y\\,(1-\\theta_h)\\,\\gap{y}_{t-1}\n", "  + a_y\\,\\gap{y}_{t-1}\n"),
("so in the long run desired employment moves with $(1-\\theta_h)$ times the output gap and with $-\\sigma$ times the real wage.",
 "so in the long run desired hours move one for one with the output gap and with $-\\sigma$ times the real wage."),
("\\Delta\\ln N^{mkt}_t = {} & b_0\\bigl(\\tgt{n}_{t-1} - \\ln N^{mkt}_{t-1}\\bigr)\n"
 "  + b_1\\,\\Delta\\ln N^{mkt}_{t-1} + b_2\\,\\Delta\\ln N^{mkt}_{t-2} + b_3\\,\\Delta\\ln N^{mkt}_{t-3} \\\\\n",
 "\\Delta\\ln L^{mkt}_t = {} & b_0\\bigl(\\tgt{n}_{t-1} - \\ln L^{mkt}_{t-1}\\bigr)\n"
 "  + b_1\\,\\Delta\\ln L^{mkt}_{t-1} + b_2\\,\\Delta\\ln L^{mkt}_{t-2} + b_3\\,\\Delta\\ln L^{mkt}_{t-3} \\\\\n"),
("  + b_y\\,\\gap{y}^{\\secnm,dem}_t + b_q\\,\\Delta\\ln Q^{\\secnm}_t + \\varepsilon^{N}_t ,\n",
 "  + b_y\\,\\gap{y}^{\\secnm,dem}_t + b_q\\,\\Delta\\gap{y}_t + \\varepsilon^{L}_t ,\n"),
("where $Q^{\\secnm}$ is market gross value added (\\texttt{AU\\_Q\\_NM}) and $\\gamma^{GN}$ the minted growth-neutrality correction.",
 "where $\\Delta\\gap{y}_t$ is the change of the aggregate output gap (the growth leg read market GVA growth before row SP.C; on a\n"
 "permanent efficiency gain that leg took supply-driven growth for a labour requirement, so it now reads the gap) and $\\gamma^{GN}$\n"
 "the minted growth-neutrality correction. Hours per worker follow $h_t = \\rho_h h_{t-1} + a_h\\,\\gap{y}_t - \\lambda_h(h_{t-1} - h^{*}_{t-1})$\n"
 "and market heads are the identity residual $N^{mkt}_t = L^{mkt}_t / e^{h^{tr}_t + h_t}$, so hours per worker move first and heads\n"
 "follow on every class shock, and GDP per hour is procyclical on impact."),
("$b_0$ & \\texttt{au\\_ecm\\_pac\\_n} & 0.5034 & PORTED; native NLS 0.047 (s.e.\\ 0.023), $t$ against the port $-19.7$ \\\\\n"
 "$b_1$ & \\texttt{au\\_n\\_pac\\_L1} & 0.798 & ESTIMATED ex-2020--21 (R153), HELD (R195); native 0.192, $t$ vs.\\ held $-11.5$ \\\\\n"
 "$b_2$ & \\texttt{au\\_n\\_pac\\_L2} & $-0.0048$ & PORTED \\\\\n"
 "$b_3$ & \\texttt{au\\_n\\_pac\\_L3} & $0.0201$ & PORTED \\\\\n"
 "$b_y$ & \\texttt{au\\_n\\_ygap\\_sr} & $-0.0396$ & PORTED, divided by the non-mining value-added weight \\\\\n"
 "$b_q$ & \\texttt{au\\_n\\_dy} & 0.231 & ESTIMATED ex-2020--21 (R153), HELD (R195); native 0.441, $t$ vs.\\ held $+1.84$ \\\\\n"
 "$\\rho_n$ & \\texttt{au\\_n\\_hat\\_rho} & 0.743 & PORTED (companion own lag) \\\\\n"
 "$a_y$ & \\texttt{au\\_n\\_hat\\_y} & 0.257 & PORTED (companion gap loading) \\\\\n"
 "$\\theta_h$ & \\texttt{au\\_theta\\_h} & 0.323 & ESTIMATED on hours per worker ex-2020--21, $t = 2.05$ (R138) \\\\\n",
 "$b_0$ & \\texttt{au\\_ecm\\_pac\\_l} & 0.5034 & CARRIED from the heads host by the set rule (R214); the hours fit's own 0.091 has $t = 1.26$ \\\\\n"
 "$b_1$ & \\texttt{au\\_l\\_pac\\_L1} & 0.798 & CARRIED (the heads host's held value); hours fit 0.241, $t = 2.01$ \\\\\n"
 "$b_2$ & \\texttt{au\\_l\\_pac\\_L2} & $-0.0048$ & PORTED \\\\\n"
 "$b_3$ & \\texttt{au\\_l\\_pac\\_L3} & $0.0201$ & PORTED \\\\\n"
 "$b_y$ & \\texttt{au\\_l\\_ygap\\_sr} & $-0.0396$ & PORTED, divided by the non-mining value-added weight \\\\\n"
 "$b_q$ & \\texttt{au\\_l\\_dy} & 0.231 & CARRIED, now on the change of the output gap; hours fit 1.25, $t = 2.90$ \\\\\n"
 "$\\rho_n$ & \\texttt{au\\_l\\_hat\\_rho} & 0.743 & PORTED (companion own lag) \\\\\n"
 "$a_y$ & \\texttt{au\\_l\\_hat\\_y} & 0.257 & PORTED (companion gap loading) \\\\\n"
 "$a_h$ & \\texttt{au\\_alpha\\_h\\_y} & 0.090 & ESTIMATED on hours per worker ex-2020--21, $t = 1.98$ (the retired 0.50 at $t = -9.0$) \\\\\n"
 "$\\rho_h$ & \\texttt{au\\_rho\\_h} & 0.821 & ESTIMATED (own lag 0.7215, $t = 11.9$, plus the ported $\\lambda_h = 0.1$) \\\\\n"),
("participation and trend hours deviations (persistences 0.97 and 0.9) and a cyclical hours gap that responds to the output gap\n"
 "(\\texttt{au\\_alpha\\_h\\_y} 0.5, \\texttt{au\\_rho\\_h} 0.7, \\texttt{au\\_lambda\\_h} 0.1), all ported; none of these states is read\n"
 "by a behavioural equation. The hours margin reaches behaviour only through $\\theta_h$ in the employment target.",
 "participation and trend hours deviations (persistences 0.97 and 0.9). The cyclical hours gap is live since row SP.C: it is the\n"
 "hours-per-worker equation of the market employment subsection, and market heads are total hours divided by trend hours and it."),
]
for a, b in R:
    n = s.count(a); assert n == 1, ('anchor %dx' % n, a[:80]); s = s.replace(a, b)

# the provenance paragraph: replaced between two fixed markers
s0 = s.index("autoregression and gap loading are the reference's companion values. Two coefficients are estimated on Australian data:")
s1 = s.index("leaves it, the derived real-wage loading and the rescaled gap leg unclassified; the classes in the table are the block reports'.")
s1 += len("leaves it, the derived real-wage loading and the rescaled gap leg unclassified; the classes in the table are the block reports'.")
s = s[:s0] + ("autoregression and gap loading are the reference's companion values. The hours host's own speeds are not identified as a set: its\n"
 "joint non-linear least-squares fit on market total hours, excluding 2020Q1--2021Q4, gives an error-correction speed of 0.091 with\n"
 "$t = 1.26$, so by the set rule (ruling R214) the heads host's whole set is carried over (disclosure 35). An earlier build that\n"
 "adopted an identified set on market GVA growth overshot after demand shocks and reversed the policy-rate sign of a permanent\n"
 "efficiency gain. The hours-per-worker slope is estimated on Australian data excluding 2020--21 ($t = 1.98$) and replaces the\n"
 "reference's hand-calibrated 0.50, which the same data reject (disclosure 2). The mechanical classifier behind\n"
 "Appendix~\\ref{app:parameters} leaves the carried speeds and the derived real-wage loading unclassified; the classes in the table\n"
 "are the block reports'.") + s[s1:]
if '--dry' in sys.argv: print('DRY ok'); sys.exit(0)
f.write_text(s, encoding='utf-8'); print('edited', f)
