# Consumption weak against FR-BDF / ECB-BASE: diagnosis (2026-10-30, R0, diagnostic only, no model change)

<!-- model-sha1: 51a51d2294e9c10746b5d98ddcd65847d7b389ee | repo-head: 81243ee | flags:  | written: 2026-10-30 -->

Run: the comparator arms probe in R0 on the eight Glance arms with COMPARM_DUMP (dump/), decomposed by tools/cons_shock_decomp.py
(cons_shock_decomp.txt; C0 sum-of-parts error <= 1e-8 on every arm).

Ratios are AUSPAC's consumption peak over the paper's, then AUSPAC's GDP peak over the paper's (glance_irfs.json):

| shock | consumption | GDP |
|---|---|---|
| monetary | 0.53-0.97 | 0.4-1.5 |
| productivity | 1.07 | 0.94 |
| government spending | 0.39 | 1.00 |
| foreign demand | 0.12-0.42 | 0.6-0.9 |
| exchange rate | 0.27 | 2.2 |
| oil | 0.10 | ~0 |
| price markup | 0.20-0.24 | 0.4-0.8 |
| term premium | ~0 | 0.03-0.3 |

1. The target's income anchor is POTENTIAL output, log AU_HH_YPOT(-1) (consumption_joint.mod:2201/2210). Cyclical income reaches the
   target only through the belief PV AU_PV_YH (loading 0.048 on the non-mining gap). Its expectation pe_yh is NEGATIVE after a temporary
   demand shock, because beliefs expect the gap to close: -0.14 at Q12 on government spending. Demand shocks therefore move consumption
   mainly through the short-run legs:
   - the output gap, b3_c 0.0265;
   - the lagged change of the after-tax real wage bill, 0.18.
   Government spending: GDP +1.15 %, consumption +0.11 % (output-gap leg +0.087, wage-bill leg +0.06, expectations -0.13 at Q8).
   FR-BDF has consumption +0.34 at Q1.
2. No real-income channel from the price level. Oil (P_C +0.08 %), markup (P_C +0.48 %) and the currency (P_C -2.5 %) hit consumption only
   through the transitory wage-bill CHANGE. With the rule off, the real-rate legs RAISE the target when inflation rises: markup target
   +0.35 on impact, oil +0.22. Markup: consumption -0.05 against -0.21..-0.25. Oil: -0.02 against -0.23. The oil pass-through to consumer
   prices is itself small (P_C +0.08 % for a 10 % oil rise) [inferred to matter; not checked against the papers' CPI response].
3. The appreciation raises the real wage bill (+1.2 %) and expected income (pe_yh +0.55 at Q20) while GDP falls 2.1 %, so consumption
   barely falls (-0.17 at Q20 against FR-BDF -0.68).
4. No long-rate channel: the real-rate anchor reads the policy rate only, so a term-premium shock reaches consumption through GDP alone.
5. The hand-to-mouth legs are not wired. The reference had them at exactly zero (S05).
6. Monetary and productivity are in line: the real-rate anchor and the potential-income anchor are the channels the target does have.

## The four options, tried in order (2026-10-30, lean; nothing landed)

1. **Current-income leg** (tools/cons_htm_tier0.m, evidence/cons_opt1/; the SP.D2 frame at the record speeds):
   - ex-2020-21, dWT(t) +0.07 (t 0.64) and dYD(t) -0.003 (t -0.04); IV is noise. On the full sample both are significantly NEGATIVE
     (pandemic income support). 0.3 is rejected ex-COVID by OLS, which if anything overstates the term. NOT identified; NOT built.
   - The output-gap leg b3_c: OLS ex-COVID 0.216 (t 1.91), IV 0.165 (t 1.28); live 0.0265.
   - Screen at 0.165 (parameter switch, valid: the short-run legs are outside the h-vector; evidence/cons_screen/):
     - overshoots: spending 2.0x FR-BDF (+0.68), exchange rate 4x, monetary 2x, foreign demand 1-7x;
     - it is a level term in a growth equation, so b/ec ~ 1.4 x the gap reaches the consumption level;
     - interpolating, about 0.08 would match spending. That would be a calibration, not an estimate.
2. **Long-rate leg** (same tool):
   - without a constant, the 10y gap level was t -12 (spurious: the residual has a mean of +0.008/q);
   - with a constant, only the 10y LEVEL survives, ex-COVID: -0.0074 (t -5.2), and -0.0062 (t -3.2) with a trend; the spread and the real
     10y are not significant;
   - the implied +100 bp effect (about -1.3 % on the consumption level) is about 10x the papers. Fragile; NOT built.
3. **Oil / price pass-through**: CPI passes oil through (+0.30 pp year-ended against FR-BDF +0.25), but household income is deflated by
   AU_P_C_L. The principal ruled that deflator, not the CPI (§1.-557(3)). AU_P_C_L is the CPI's CORE component (AU_PI_AU_CORE = AU_PI_C):
   no food (0.17) and no energy (0.07), so oil and food never cut real income (P_C +0.08 % against CPI +0.30 % on oil). The fix that respects
   the ruling is to make the consumption deflator a true HFCE deflator (energy and food components). That is a price-block restructure,
   NOT built.
4. **Income anchor (potential -> actual income)**: not tried; it waits on the decisions above.
