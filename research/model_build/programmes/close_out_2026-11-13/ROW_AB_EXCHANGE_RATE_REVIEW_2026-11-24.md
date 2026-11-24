<!-- model-sha1: 9d23c01c7b5d12797b152fd7948d1d51a1267b1b | repo-head: 33b76c4 | flags:  | written: 2026-11-24 -->

# Row AB: a review of the exchange-rate equation and how it closes the model

The principal, 2026-11-24, before any landing of row AB: "take a step back and think very hard about the exchange rate equation and how it is
closing the model, especially in the context of our disaggregated industry model". This note reads the joint model
(`auspac/model/consumption_joint.mod`, line numbers below), the register for rulings, and five R0 runs made for it
(`evidence/a3/rv/inv_r0_F0_null.txt`, `F1_ab`, `F2_lab`, `F3_nmk`; the candidate is `tools/a3/rv_ab3_patch.py` at loading 0.273 and
speed 0.944, WITHOUT the indexation change). Nothing under `auspac/` was edited.

## 1. How the model closes [stated, from the equations]

- **The real exchange rate is modelled directly; the nominal rate is a residual.** `AU_E_L` (line 2980) accumulates the changes of
  `AU_S_GAP + AU_S_BAR` plus the home price cycle less the foreign price. Competitiveness (`AU_RER_PQ_GAP`, line 3049) is therefore the real
  rate itself: home inflation never changes it. The price-level channel that closes FR-BDF, ECB-BASE and ECB-MC is absent by design
  (register §1.-516; rows 11.14, N3.3).
- **The gap `AU_S_GAP` (line 2668) is stationary** (own lag 0.775 plus momentum; the interest-rate present value; the commodity gap; the
  inflation differential; a foreign-asset leg of 0.0001125). Its long-run gain on a standing policy-rate gap is about 0.8 % of appreciation
  per point (annual) [inferred from the live run: a standing +0.15 point rate gap sits beside -0.12 % of gap net of the foreign-asset leg].
- **The equilibrium `AU_S_BAR` (line 2698) is three feed-forward legs:** the commodity trend at the ported elasticity 0.214; world demand
  against home supply (`AU_FEER_L`, loading derived by Marshall-Lerner, `auspac/blocks/feer_theta.m`, row N4.2); public absorption
  (`AU_ABS_L`, row GA, calibrated by a rule).
- **Foreign assets do not constrain it.** `AU_NFA_GDP` (line 2737) is stationary by dilution (0.025 a quarter less the income term) and
  its feedback on the gap is negligible. So the equilibrium rate has ONE job: internal balance.
- **Internal balance is a non-mining condition.** Market employment follows the non-mining demand gap (`AU_L_HAT`, line 2833, on
  `AU_YHAT_NM_DEM`, line 3589); mining and non-market employment follow their own outputs (lines 3541, 3544); resource and farm exports are
  supply-determined (lines 3085-3091). Only non-resource exports (elasticity 0.536 on the real rate, line 3070) and imports (-0.79 on the
  relative import price, line 3121) switch. The wage law is anchored on the target and the price law marks up on unit labour cost, so a
  standing gap gives a standing inflation deviation, not an accelerating one, and the rule has no integral. Nothing but the equilibrium
  rate can clear a permanent shift in demand for non-mining output.
- **Which permanent shocks are covered.** On the standing long-run report (`auspac/probes/lr_neutrality_report.txt`, HHF2, R0, Q200) every
  permanent arm ends with an unemployment gap inside 0.008 pp, EXCEPT the commodity arm, -0.043 pp, which the probe prints as REPORT with no
  bar. On the record RVL1 it is -0.064 pp (the steeper wage slope). The commodity leg is the one hole, and W3e is the only wall that sees it.

## 2. What a permanent +10 % commodity rise does, R0, year 100 [stated]

| | Live | Candidate |
|---|---|---|
| GDP | +0.71 % | +0.52 % |
| Mining value added | +3.9 % | +3.3 % |
| Non-mining market value added | +0.32 % | +0.07 % |
| Consumption | +0.88 % | +1.06 % |
| Mining investment | +7.7 % | +6.5 % |
| Non-mining business investment | -0.13 % | +0.41 % |
| Resource exports | +4.7 % | +4.1 % |
| Non-resource exports | -1.3 % | -2.3 % |
| Imports | +2.1 % | +2.7 % |
| Real exchange rate, gap plus equilibrium | -2.4 % | -4.2 % |
| A$ commodity price | +7.6 % | +5.8 % |
| Unemployment gap | -0.064 pp | 0.000 pp |
| Policy rate, annual | +0.15 pp | 0.00 |
| Inflation, annual | +0.06 pp | 0.00 |
| Trade balance, share of GDP | +0.68 pp | +0.26 pp |

Employment under the candidate: mining +0.80 % (1.5 % of employment), non-market +0.49 % (31 %), market non-mining -0.26 % (64.5 %), total
unchanged. [inferred] This is the textbook pattern: the income is spent largely on non-tradable services (the non-market sector's output
follows consumption and public spending, both up), and the real appreciation moves labour there out of the trade-exposed market sector.

## 3. Checks against evidence

- **The total long-run elasticity of the real rate to the commodity price is 0.42 under the candidate and 0.24 live** (gap plus
  equilibrium over 10 %). Evidence in the repository: 0.404 (se 0.021, static OLS) on the model's own exchange-rate series 1993-2026
  (`research/model_build/programmes/rba_exchange_rate_2026-11-05/evidence/beer_t0.txt`; at 0.214 the gap on history is not stationary, ADF
  -1.84 / -2.35); 0.198 and 0.195 on BIS effective rates from 1964 (register, the 2026-08-11 addendum, "CORROBORATED. Do not move it").
  [inferred] the longer sample includes two decades before the float.
- **Peers.** The class band for this cell is 1.0 to 1.5 % (`auspac/parity/class_bands.txt`: a DSGE's TEMPORARY rise). The candidate prints
  -4.41 % (R0) and -4.27 % (MCE) in the dev loop: the scoreboard's "implausible" line for this cell is 3 x 1.5 = 4.5 %, a margin of 0.09.
- **Timing.** R0 GDP is -0.28 % at year 2 (-0.16 live), unemployment +0.10 pp, year-ended CPI -0.25 pp; MCE GDP -0.06 %. The peers and the
  2003-2011 episode show an expansion. [inferred] The cause is on the demand side, not in the rate: R0 consumption is +0.13 % at year 5
  against +1.06 % in the long run.

## 4. Weaknesses of the candidate as built

1. **The loading is a knife-edge calibration.** It is right only for the present demand side and for one regime (R0 exact, MCE about
   +0.005 pp), and no wall would catch it going stale except W3e.
2. **The speed (three-year half-life) is calibrated,** and in the forward regime a foreseen gradual appreciation is a predictable return
   (about 0.6 % a year at the start). The jump version (plain 0.46) is arbitrage-consistent and passes the walls, with twice the early
   contraction.
3. **History and projection disagree.** The two new states are zero on history, so the equilibrium rate has the ported elasticity before
   the launch and more than twice that after it. Re-basing the history (and re-estimating the gap law on it) is a programme of its own.
4. **The CPI indexation is a second row.** Every wall run carried it; whether the closure alone passes W3e is not measured.
5. **Permanent private-demand shifts are not covered** by any leg (a use limit of the feed-forward design; the integral alternative was
   measured and set aside on 2026-09-22, register §1.-516).

## 5. Against the RBA's two small-model papers (the principal's question, 2026-11-24)

Read from the papers' own text (RDP 2000-05, Beechey et al, section 3.2 and Table 2; RDP 2005-11, Stone et al, section 2.2 and Table 2).
Both are one equilibrium-correction equation for the CPI-based real TWI on the terms of trade and the real short-rate differential.

| | RDP 2000-05 | RDP 2005-11 | AUSPAC live | Candidate |
|---|---|---|---|---|
| Sample | 1985Q1-1999Q3 | 1985Q1-2005Q1, a dummy for 1999-2002 | calibrated / ported | |
| Long-run driver | terms of trade, goods and services | terms of trade, goods | commodity-price trend, plus world-demand and public-absorption legs | the same |
| Long-run elasticity | 0.977 (se 0.136) | 0.629 (t 4.9) | 0.214 on the commodity price | 0.487 (total with the gap 0.42) |
| Speed of correction, a quarter | 0.484 | 0.324 | 0.225 (gap persistence 0.775) | the same; the slow part at a 3-year half-life |
| Impact response | 1.29 on the change in the terms of trade (overshoots) | 0.607 on the change in commodity prices | 0.214 on a trend move; 0.03 on a temporary one | the same on impact |
| Real rate differential, long run | 1.2 % per point | 1.8 % per point | about 0.8 [inferred] | the same |
| Net foreign liabilities | insignificant, dropped | not in the equation | a negligible leg | the same |
| Output-gap or demand term | none | none | none | none |

[inferred] In commodity-price terms the papers' long-run elasticities are about 0.3 to 0.5, IF about half to 0.6 of a commodity-price
move reaches the terms of trade (the model's resource share of exports is 0.516; this conversion is an assumption, not an estimate).
RDP 2005-11's footnote 15 says the commodity price in levels fits slightly better than the terms of trade and gives no coefficient.
Both papers find that the rate OVERSHOOTS in the short run; the candidate's slow second part builds the other way.

### 5b. The 2018 Bulletin article (Chapman, Jääskelä and Smith, "A Forward-looking Model of the Australian Dollar", Table B1)

An equilibrium-correction model of the real TWI in two forms: BASELINE (observed goods terms of trade, real policy-rate differential with
the G3) and FORWARD-LOOKING (the Bank's eight-quarter-ahead forecast of the terms of trade, three relative yield-curve factors).

| | 1986Q3-2018Q3 baseline | 1986Q3-2018Q3 forward | 2003Q1-2018Q3 baseline | 2003Q1-2018Q3 forward |
|---|---|---|---|---|
| Speed of correction, a quarter | 0.21 | 0.34 | 0.22 | 0.60 |
| Long-run elasticity, terms of trade | 0.60 | 0.90 (on the forecast) | 0.46 | 0.68 (on the forecast) |
| Real policy-rate differential | 1.54 (10 % level) | yield-curve factors | 1.93 (not significant) | yield-curve factors |
| Short run: change in the terms of trade | 0.09 (not significant) | 0.45 on the forecast's change | 0.00 | 0.35 on the forecast's change |
| Short run: change in the CRB commodity index | 0.20 | 0.19 | 0.15 | 0.09 (10 % level) |
| Adjusted R2 | 0.48 | 0.49 | 0.77 | 0.85 |

[stated] The article: the rate follows the EXPECTED terms of trade more closely than the observed one, and returns to equilibrium faster
when expectations are used; before 2003 the "forecast" is a constructed three-quarter average. [inferred] A permanent move of the commodity
TREND is a move of the expected terms of trade, so the forward columns are the relevant comparison for the candidate: about half of the
response on impact (0.35 to 0.45 against 0.68 to 0.90) and the rest inside a year or two (34 to 60 % a quarter). The candidate has the
same impact share (2.3 of 4.2 %) and then takes a three-year half-life. AUSPAC's gap speed 0.225 equals this article's baseline speed.

