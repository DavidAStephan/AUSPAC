<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 0ea5a50b | written: 2026-10-25 -->
# PREREG SP.DY4 — Tier 0: the cost-push response (RULING R333, register §1.-1000)

Written 2026-10-25 before any run. DIAGNOSTIC: no model change. **Scope:** R333 named "slow modes and the cost-push response". The slow modes are ALREADY
RULED (R322, §1.-977/-978: slow decaying modes at model-specified roots, every real object settled by Q600 in R0, LR3 kept at T = 200 with the R96 family
pin, disclosed) and are not reopened here; DY4 is the cost-push response.
**The class:** FR-BDF 2019 Fig 5.2.6 (non-mining VA price +1 % for one quarter, rule and FX fixed): GDP −0.47 @Q7, CPI y/y +1.26 @Q2 then −0.55 @Q8,
consumption −0.25 @Q13, unemployment +0.18 @Q12; ECB-BASE D.9 GDP −0.17 @Q7, consumption −0.21 @Q2. **The record** (CSV, arm costpush_1pct_ruleoff,
R0): GDP −0.151 @Q4, CPI y/y +1.22 @Q1, consumption −0.05, employment **+0.19 @Q6 and unemployment −0.16 @Q6 while GDP falls**, the real wage −0.37 @Q2.
## Method (`tools/sp_dy4_cp.m`, R0)
The comparator's arm: variant rulefix_fxfix; a one-quarter residual on res_AU_PQ_NM scaled (two passes) so log AU_PQ_NM is +1 % at Q1 (the comparator's
NORM). (1) GDP split into expenditure contributions at Q1..Q12. (2) The unemployment split and the market-hours host's terms per quarter Q1..Q8 (DY3's
instruments). (3) Attribution switches, each alone: the live hat law's real-wage leg off (au_n_rw set to zero for the run); the price-wage pass-through
read from the paths (VA price, CPI, nominal and real wage). (4) The CPI chain: VA price level vs the consumption deflator at Q1..Q4.
## Bars
C0: the control reproduces the CSV's R0 GDP at Q3/Q4 (−0.135 / −0.151) and unemployment at Q6 (−0.163) to 2e-3 (SP.DY1a in the tree moves the labour
cells; if C0 fails on unemployment only, a record-hat-literals variant is added, as in DY2/DY3). C1: contributions sum to GDP to 1e-6; the u split to 5 %.
No outcome predicted; the real-wage leg is a hypothesis to measure, not a finding.

## Run 1 (evidence/sp_dy4/sp_dy4_cp.txt) — C1 PASS (3e-13); C0: GDP EXACT (−0.135 / −0.151), unemployment at Q6 −0.202 against −0.163 (the labour cell, as
anticipated: SP.DY1a in the tree). **Run 2, per the prereg:** a first variant with the record's hat literals (C0 judged there), and the unemployment path
printed for EVERY variant (run 1 printed it for the control only, so the real-wage switch's labour read was missing).

## Result (run 2, evidence/sp_dy4/sp_dy4_cp.txt) — C0 PASS on the record literals (−0.135 / −0.151 / −0.163, exact); C1 3e-13
**(1) GDP** (control): −0.072 @Q2, −0.135 @Q3, −0.151 @Q4, back to 0 by Q8. Contributions at Q4: exports −0.061 (domestic prices up with the exchange rate
held), consumption −0.022, inventories −0.023, business investment −0.011, imports +0.033. **Normalisation:** a +1 % VA price moves the consumer price
level +0.31 % on impact and +0.57 % at its Q3 peak (CPI y/y peak ≈ +0.55); FR-BDF's figure carries CPI y/y +1.26 — per unit of peak CPI the model's GDP
effect is ≈ −0.27 against FR-BDF's ≈ −0.37, so roughly half of the −0.15 vs −0.47 gap is the shock's smaller reach into consumer prices.
**(2) Unemployment FALLS** (−0.16 @Q6 on the record, −0.20 with SP.DY1a) while GDP falls: market hours +0.26 % @Q6. The host split: the EC turns positive
@Q3–Q4 (+0.075, +0.099) — the hours TARGET rises — and momentum carries it. **Switch: the live hat law's real-wage leg off → u −0.007 @Q6, +0.035 @Q10
(the textbook sign), market hours −0.02 %; GDP unchanged (−0.154).** The product real wage AU_RW_L falls 1.0 % on impact (the VA price leads the sticky
nominal wage) and the CES-derived leg (N1.14b, au_n_rw = −σ(1−ρ)) reads it as cheaper labour. This is the mechanism IR2 cluster B found (§1.-722) and
R198b kept (§1.-757); the class is SPLIT on this sign (ECB-BASE employment RISES on a markup shock, FR-BDF unemployment rises; class_bands.txt:133).
**Theory note (no outcome claimed):** CES labour demand responds to the wage against MARGINAL COST; a markup residual raises the price without raising
marginal cost, so a real wage measured against the actual VA price treats a markup as cheaper labour. A marginal-cost form (the wage against the price
host's cost-based target) would separate the two; it is a different object from DB5.6's target-level form.
