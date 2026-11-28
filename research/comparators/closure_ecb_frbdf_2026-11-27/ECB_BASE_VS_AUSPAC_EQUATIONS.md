<!-- model-sha1: 31ac6baf6509575595b99f20dc1c5442fd78db0c | repo-head: e4561e0 | flags:  | written: 2026-11-28 -->
# ECB-BASE against AUSPAC, equation by equation: what differs in the open-economy blocks and what it does to closure

2026-11-28. A companion to `CLOSURE_REPORT.md` in this folder, written after the principal's objection that "the euro area is less of
a small open economy" is hand-waving. This note replaces that sentence with the equations, estimates and published responses.

**Sources.** ECB-BASE: `references/ecb-base.pdf` (ECB WP 2315), equations 26 to 38, 46 to 48, 56, 67 to 70, Tables D.1, D.5 to D.11,
D.15, D.16, D.20, D.25, D.26, Figures D.3, D.7, D.8, D.9. AUSPAC: `auspac/model/consumption_joint.mod` (joint 31ac6baf6509), values
from `python3 auspac/aux/model_facts.py`. Impulse responses: the digitised ECB-BASE figures and AUSPAC's matched R0 runs in
`research/comparators/comparator_overlays_2026-09-29/glance_irfs.json` (re-run on this joint on 2026-11-28, 0 failed rows).
Tags: [stated] the paper or the model file says it; [inferred] my arithmetic or reading from stated numbers.

## 1. What "small open economy" means here, tested one property at a time

| Property | ECB-BASE | AUSPAC | Same? |
|---|---|---|---|
| Foreign prices, demand and interest rates taken as given | Yes. "ROW variables affect the euro area, but euro area variables do not affect the ROW" (Appendix B, wage-price block); world demand and competitors' prices are exogenous; the foreign rate is the US rate | Yes. World demand `AU_WDR_L`, foreign prices `AU_PCM_F_L` and the US block are exogenous to Australian variables | **Same** |
| Does the home economy set the price of its exports? | Largely yes. Export price target: 0.27 on competitors' prices, 0.73 on home costs (eq. 30, Table D.8) | Largely no. Resource exports (0.516 of exports): 0.90 on the world commodity price. Non-resource: 0.52 on foreign-set prices, 0.48 on the home price | **Different** |
| Are export volumes demand-determined? | Yes, all of them: world demand (unit elasticity) and relative price (-0.54) (eq. 28, Table D.7) | Under half. Non-resource (about 0.44) are; resource and farm exports are supply-set (mining output less domestic use; farm output) | **Different** |
| Does a terms-of-trade shock exist as an income shock? | No commodity export sector; oil enters import prices only | Yes: the commodity price moves export prices, mining investment, national income and the equilibrium exchange rate | **Different** |
| Is the exchange rate endogenous to home conditions? | Only through the ten-year real rate differential (eq. 38); published non-monetary shocks hold it or the external block fixed | Through the expected real rate spread and eight equilibrium terms | **Different** |
| Trade share of GDP | Not reported in the paper (Table D.26 gives only the trade balance, -0.6 % of GDP in the model) | Exports 24.7 %, imports 23.9 % of GDP at launch (2026Q3 baseline, `auspac/scenario/out/EXAMPLE_policy_rate/baseline.csv`) | **Same**, from outside data: section 7 |

So on the textbook criterion (foreign prices and demand taken as given) **ECB-BASE is modelled as a small open economy too**. The
differences that matter are not size. They are who sets export prices, whether export volumes respond to demand, and the commodity
sector. [stated rows; the conclusion inferred]

## 2. The equations side by side

### 2.1 Export volumes
| | ECB-BASE (eq. 28-29, Table D.7) | AUSPAC |
|---|---|---|
| Target | `xx* = c + world demand - 0.5445 (export price - competitors' export price) - 0.0021 t` | Non-resource: `AU_X_NR_O = c + 1 x AU_WDR_L + 0.536 x AU_RER_PQ_GAP - 0.441 x AU_XNR_TR`. Resource: `log((AU_Q_M - domestic use)/...)`. Farm: `log(AU_Q_AG) + c` |
| Relative price used | export deflator over competitors' export prices | competitors' price in AUD over the non-mining value-added price (not the export deflator) |
| Error correction | 0.072 a quarter (s.e. 0.068) | non-resource 0.185; resource 0.722; farm 0.102 |
| Impact of world demand growth | 0.892 in the quarter | 0.301 x the target's change, non-resource only |
| Impact of the exchange rate | 0.197 per 1 % in the quarter (s.e. 0.416) | none directly (`au_x_fx` is 0); through the target |

### 2.2 Export prices
| | ECB-BASE (eq. 30, Table D.8) | AUSPAC |
|---|---|---|
| Target | `xxd* = c + cxdex + 0.7317 (kappa_x mxd + (1 - kappa_x) py - cxdex)`: 0.27 competitors, 0.73 home and import costs | Resource `AU_P_XRES_STAR_L`: 0.902 bulk commodity price in AUD, 0.098 home price. Non-resource `AU_P_XNR_STAR_L`: 0.280 competitors, 0.103 commodity, 0.135 farm, 0.482 home price |
| Error correction | 0.085 | 0.076 (resource), 0.075 (non-resource) |
| Impact | 0.95 on home price growth, 0.12 on foreign prices, 0.22 on import prices | resource 0.62 on the bulk price in the quarter |

A 1 % depreciation therefore raises ECB-BASE's export price in euro by about 0.27 % plus the import-cost part, and lowers its
foreign-currency price by up to 0.73 %: the euro area gains price competitiveness and sells more. In AUSPAC it raises the AUD price of
resource exports by 0.90 % with no change in the foreign-currency price or in volume: the gain is income, not competitiveness.
[inferred from the target weights]

### 2.3 Import volumes
| | ECB-BASE (eq. 26-27, Table D.5) | AUSPAC |
|---|---|---|
| Target | `m* = c + import-weighted demand - 1.1663 (non-energy import price - GDP deflator)` | `AU_M_O = c + 1 x AU_IAD_L - 0.794 x (non-energy import price gap) - 0.015 x (energy)` |
| Error correction | 0.084 (s.e. 0.063) | 0.152 |
| Impact of demand growth | 1.69 | 1 (the growth of import-weighted demand) |
| Exports in import demand | yes, weight not reported | yes: resource, non-resource and farm exports each with an import content |

### 2.4 Import prices and pass-through
| | ECB-BASE (eq. 31-33, Tables D.9, D.10) | AUSPAC |
|---|---|---|
| Border price target | Extra-area: 0.58 competitors, 0.12 energy, 0.30 home price. Intra-area: 0.55 extra-area price, 0.45 home price | Non-energy: 0.56 foreign price in AUD, 0.44 home price. Energy: 0.80 fuel in AUD |
| Long-run exchange-rate pass-through at the border | 0.70 extra-area; about 0.39 intra-area | 0.56 non-energy; about 0.58 for all imports |
| Speed | error correction 0.053; impact 0.17 on competitors' prices | error correction 0.157; impact 0.638 |
| Consumer prices | target `(1 - w) py + w pm`, `w` the import content (eq. 46), not reported; the satellite's weight on home inflation is 0.81 | long-run weight on import prices 0.229; impact 0.021 |
| Long-run pass-through to consumer prices | not computable from the paper | about 0.13 (0.229 x 0.58) |

Pass-through at the border is of the same order in the two models (0.56 to 0.70 in the long run). AUSPAC's is faster. [stated
weights; products inferred]

### 2.5 The exchange rate
| | ECB-BASE (eq. 38, Table D.11) | AUSPAC |
|---|---|---|
| Object | nominal effective rate; unit elasticities to home and foreign prices imposed, so the real rate is what is modelled | the real rate (`AU_S_GAP + AU_S_BAR`); the nominal rate absorbs relative prices |
| Interest parity | 0.042 x the ten-year real rate differential (s.e. 0.008) | partial adjustment (0.775) toward the expected real short-rate spread, discounted at 0.92, loading 1 |
| Equilibrium | a constant (0.175) plus an autoregressive residual | commodity trend (0.214), FEER (0.589), four calibrated legs, a leaky integral |
| Term premium | moves the rate: +100 bp gives +4.0 % on impact (Figure D.7) | does not: +0.07 % at most |

### 2.6 Policy rule
| | ECB-BASE (eq. 48, Table D.15) | AUSPAC |
|---|---|---|
| Rule | `i = 0.8 i(-1) + 0.2 (3.2) + 0.2 x 1.9 x inflation gap + 0.025 x change in inflation + 0.5 x change in output gap` | `i gap = 0.92 x lag + 0.0815 x inflation gap(-1) - 0.0273 x unemployment gap(-1)` |
| Long run of the rule | rate gap = 1.9 x inflation gap. No level of slack | rate gap = 1.02 x inflation gap - 0.34 x unemployment gap |
| Neutral rate | fixed | fixed |

In ECB-BASE a standing output gap costs the rule nothing: only inflation matters in its long run. With a long-run response of 1.9
the real rate rises 0.9 points per point of standing inflation gap. In AUSPAC the long-run response to inflation is 1.02 (0.0815 /
0.08), so the real rate rises only 0.02 points per point of inflation gap; the unemployment term does the rest. **AUSPAC's rule can
sustain a higher real rate only with a standing unemployment gap; ECB-BASE's can do it with a standing inflation gap.** [inferred
from the stated coefficients]

### 2.7 Net foreign assets and consumption
| | ECB-BASE | AUSPAC |
|---|---|---|
| Accumulation | `NFA - NFA(-1) = trade balance + residual` (eq. 67); the residual on interest spreads and prices | `AU_NFA_GDP` cumulates the trade balance less net income outflow, less 0.0118 x the lagged level, plus revaluation |
| Link to spending | NFA to household net interest income, 0.065 (s.e. 0.058, eq. 56); property income 0.107 and wealth 0.078 in the consumption target (Table D.1) | `au_c_nfa` 0.0197 on the NFA shortfall in the consumption target; household stock loadings 0.0095 |
| Fiscal | no debt term; debt level undetermined | a tax rule on the deficit and debt at 0.1 and 0.1 |

Neither model has a strong external anchor. ECB-BASE's is statistically zero.

## 3. What the published responses show

All from ECB-BASE's own figures and AUSPAC's matched R0 runs (same shock size and conventions; fiscal rule held as the paper does).

| Shock | Variable | ECB-BASE | AUSPAC |
|---|---|---|---|
| Policy rate +100 bp (Fig. D.3) | exchange rate, peak | +1.74 % at Q9 | +1.04 % at Q8 |
| | exports, peak | -0.39 % | -0.09 % |
| | exports per 1 % of appreciation | -0.22 | -0.09 |
| | imports | -0.73 % at Q6 (demand falls) | -0.40 % at Q20 |
| | GDP, peak | -0.53 % at Q7 | -0.31 % at Q10 |
| Term premium +100 bp (Fig. D.7) | exchange rate, Q1 | +4.00 % | 0.00 % |
| | exports, Q1 | -0.80 % (0.20 per 1 %) | 0.00 % |
| | consumer price inflation, Q1, annualised | -0.75 pp (about 4.7 % of the appreciation in one quarter) | +0.01 pp |
| World demand +1 %, permanent, nominal rate held (Fig. D.8) | exports, Q1 / Q20 | +0.89 / +0.95 % | +0.11 / +0.34 % |
| | imports, Q1 / Q20 | +0.56 / +0.43 % | +0.03 / +0.17 % |
| | GDP, Q4 / Q20 | +0.18 / +0.17 % | +0.05 / +0.04 % |
| | employment, Q20 | +0.06 % | +0.02 % |
| | inflation, Q20 | +0.034 pp and rising | +0.013 pp and falling |
| | policy rate, Q20 | +0.061 pp and rising | +0.032 pp |

AUSPAC's own exchange-rate experiment, a 10 % nominal appreciation held for eight quarters with the rule off (the FR-BDF 2026
convention): exports -1.31 % at Q8 (0.13 per 1 %), imports +2.29 % (0.23 per 1 %), year-ended CPI inflation -1.01 pp at Q8, GDP
-1.29 %. ECB-BASE publishes no exchange-rate shock.

**The one permanent demand shock ECB-BASE publishes does not close.** Twenty quarters after a permanent 1 % rise in world demand,
with the exchange rate held, GDP is still +0.17 %, employment +0.06 %, and inflation and the policy rate are both still rising. The
paper shows no later horizon. [stated: Figure D.8, digitised]

## 4. How each difference bears on closure

1. **Export pricing (2.2) decides what a real appreciation can do.** Crowding out a permanent rise in demand needs net exports to fall.
   In ECB-BASE an appreciation cuts all export volumes (0.54 in the long run, on a price that is 0.73 home-set) and raises imports
   (1.17). In AUSPAC it cuts non-resource export volumes only (0.536 on 0.44 of exports, about 0.24 for the total) and raises imports
   by less (0.79 on a border price that moves 0.56, about 0.44). Per 1 % of real appreciation, long run and holding everything else
   fixed: AUSPAC's net exports fall by about 0.247 x 0.24 + 0.239 x 0.44 = **0.16 % of GDP**. So offsetting a 1 % of GDP demand shift by
   this channel alone needs about a 6 % real appreciation. The calibrated legs deliver 2.1 % after public spending and 1.1 % after
   private demand, so other channels (import content of the shift itself, investment, income) carry most of it. The matching figure
   for ECB-BASE needs its trade shares, which the paper does not report. [inferred arithmetic on stated elasticities]
2. **Supply-set resource exports (2.1) remove half of exports from the adjustment.** They respond to the exchange rate only through
   mining investment and capital, slowly. This is why AUSPAC's exports respond to +1 % world demand by 0.34 % at Q20 against
   ECB-BASE's 0.95 %, and why the exchange rate has to move further for a given crowding-out.
3. **The commodity price is a shock ECB-BASE cannot be asked about.** A permanent terms-of-trade rise raises income and mining
   investment with no fall in competitiveness-driven demand; something must appreciate the currency to restore balance. ECB-BASE's
   equation has no such term because the euro area has no such shock. AUS-M and EMMA carry terms-of-trade terms for this reason
   (`CLOSURE_REPORT.md`, section 1).
4. **The rule (2.6) decides whether a standing gap can substitute for the exchange rate.** ECB-BASE can hold a permanently higher real
   rate with a small standing inflation gap (0.9 per point). AUSPAC's rule, with a long-run inflation response of 1.02, cannot: it
   needs a standing unemployment gap, which then feeds wages and prices. AUSPAC measured this: without the legs and the integral, a
   permanent 1 % of GDP shift in public spending leaves an unemployment gap of -0.077 pp at 250 years
   (`research/model_build/programmes/export_level_nfa_2026-11-27/evidence/XB2.txt`).
5. **The exchange-rate equation (2.5) is where the two meet.** ECB-BASE's real rate can move permanently only if the ten-year real
   differential stays open, which its rule permits (point 4). AUSPAC's spread term is discounted and its rule does not hold a real
   differential open, so its equilibrium has to move instead, and that is what the legs do.
6. **Pass-through (2.4) is not the difference.** Border pass-through is similar (0.56 against 0.70 in the long run).

## 5. What follows, and what does not

- The claim "the euro area is less open" is **not supported by anything in the ECB-BASE paper** and is withdrawn as an explanation.
- The supported statement is narrower: ECB-BASE closes a permanent demand shift, to the extent it does, through **demand-determined,
  home-priced exports and a rule that tolerates a standing inflation gap**. AUSPAC has neither: half its exports are supply-set and
  world-priced, and its rule's long-run inflation response is 1.02.
- Two candidate changes that would move AUSPAC toward the reference without terms in the exchange rate, each a design question for the
  principal and neither tested:
  (a) the rule's long-run inflation response (1.02 against ECB-BASE's 1.9, calibrated from the New Area-Wide Model): a stronger
  response lets a real rate differential stay open, which is how ECB-BASE's exchange rate finds a new level;
  (b) the relative price in the non-resource export target: ECB-BASE uses the export deflator against competitors' export prices,
  AUSPAC the home value-added price against import competitors' prices.
  Before either, the reads in section 6.

## 6. Not established here
- **ECB-BASE's import contents** (the weights in its import demand and its consumer-price target) are not in the paper.
- **ECB-BASE's response beyond 20 quarters** to any permanent shock is not published.
- **AUSPAC's response with ECB-BASE's rule coefficients** has not been run. It is a Tier D read (minutes).
- The per-1 % ratios in section 3 divide peak responses that occur at different quarters; they are orders of magnitude, not
  elasticities.

## 7. Outside data (added 2026-11-28; a research agent's reads, each from the source named, none from the two models)

| | Euro area | Australia | Source |
|---|---|---|---|
| Exports of goods and services, % of GDP | 27.3 / 27.4 / 27.7 (2017 / 2018 / 2019), 27.9 (2025), **extra-area only** | 21.3 / 21.9 / 24.2 (2017 / 2018 / 2019), 26.8 (2023) | Eurostat `bop_gdp6_q` (EA20, extra-area partner); World Bank WITS country profiles |
| Imports of goods and services, % of GDP | 23.3 / 23.8 / 24.6, 24.8 (2025), extra-area only | 21.0 / 21.8 / 22.0, 22.4 (2023) | the same |
| Export invoicing | 60.0 % of extra-area goods exports in euro (2025) | 88.9 % of merchandise exports in US dollars, 8.8 % in Australian dollars (2023-24) | ECB, The international role of the euro, June 2026, Table 1; ABS, Export and import invoice currencies 2023-24 |
| Import invoicing | 53.1 % of extra-area goods imports in euro (2025) | 55.7 % US dollars, 31.9 % Australian dollars | the same |
| Composition | not a commodity exporter | resources 58.9 % of exports, services 20.9 %, rural 11.0 %, manufactured 7.6 % | RBA, Composition of the Australian economy snapshot, as at 3 November 2026 |
| Pass-through to import prices, 1 year | 0.30 total imports; extra-area deflator 0.45 to 0.68 by study, about 0.3 since 2008 on the time-varying estimate | about 0.8, three-quarters of it within a quarter | ECB Occasional Paper 241 (2020), Table 1, and Economic Bulletin 3/2020; Chung, Kohler and Lewis, RBA Bulletin, September 2011 |
| Pass-through to consumer prices | 0.01 to 0.04 after four quarters | about 0.1 over about three years (0.02 in the first year) | the same |

What this adds:
- **Openness is the same.** Extra-area trade is 27 to 28 % of euro-area GDP for exports and 23 to 25 % for imports; Australia's is 21
  to 27 % and 21 to 22 %. The trade share cannot explain any difference in closure. [stated from the sources]
- **Invoicing matches the export-price equations.** 60 % of euro-area exports are priced in euro and 89 % of Australia's in US
  dollars: ECB-BASE's 0.73 home-cost weight and AUSPAC's 0.90 world-price weight on resource exports describe the same fact.
- **The euro-area counterpart of AUSPAC's 0.16 % of GDP.** With extra-area shares of 0.277 and 0.246, an export response of about 0.38
  (0.5445 on a relative price that moves about 0.7) and an import response of about 0.89 (1.2668 on a border price that moves 0.70):
  about 0.277 x 0.38 + 0.246 x 0.89 = **0.32 % of GDP per 1 % of real appreciation, twice AUSPAC's**. The same trade share does about
  twice the crowding out, because all exports respond and imports are more price-elastic. [inferred; it ignores the import-cost part
  of ECB-BASE's export price and uses 2019 shares]
- **Two of AUSPAC's own numbers sit away from the Australian evidence** and are worth a look in their own right: its long-run border
  pass-through is 0.56 against the RBA's 0.8 (and MARTIN's one-for-one), and its consumer-price pass-through 0.13 against about 0.1.
  The first lowers the import response to the exchange rate and so raises the appreciation needed for a given crowding out. [stated
  comparison; the consequence inferred]
- Not found by the agent: euro-area consumer-price pass-through at three years; Australia's trade shares for 2024 and 2025 from a
  primary source; the split of resource exports by commodity from DFAT.
