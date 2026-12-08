# Caveat inventory, body of main_rw.tex (sections_rw/), 2026-12-08

Scope: every file in `documentation/rdp/sections_rw/` (W01 to W08; fig_schematic.tex has none). Line numbers are the physical line of the
sentence's first line in the `.tex` file. Appendix D08 has no stable line numbers in this inventory: it is cited by paragraph name.

Type codes: L limitation; N "not measured / decomposed / repeated / tested"; C "carried over from the earlier version" used as justification;
K calibrated or imposed against or without an Australian estimate (disclosure); R response outside a comparator range or not like for like.
Topics: EXP expectations, SUP supply, PAC PAC speeds, PRI prices, CON consumption, INV investment, LAB labour, TRD trade and exchange rate,
FIS fiscal, LR long run, FWD forward-looking regimes, FCT forecasting, REP reproducibility.
Recommendation: KEEP (five-word reason) / POINTER (clause pointing to Section 8.1) / DROP (already in W08 or D08, cited) / MOVE (to a named D file).
"MISSING" in the last column means neither W08 8.1 nor D08 holds the point; whatever is kept or pointed to needs a new home sentence there.

## Rules applied to the recommendations

1. One canonical home per caveat. Where a caveat is stated at the place the reader meets the number (a table note, a result paragraph), that
   is KEEP and every other statement of it is POINTER or DROP.
2. "Carried over from the earlier version" (type C) is DROP or POINTER everywhere except the three canonical places where the term is defined
   and each coefficient's status is tabulated: W02:380 (definition), W04:509 (supply coefficient table), and the per-block provenance tables
   in appendix D. Nothing in the body should use it as the reason for a value without saying what the Australian estimate is.
3. Outside-range statements in W07 (type R) are KEEP where they carry the mechanism or the comparability caveat the reader needs to read
   the table, and are compressed to one clause where the table already marks the response. Their repeats in W01 and W08 are DROP.
4. Contribution-chart commentary that ends "the equation does not explain X" is descriptive, not a caveat in the policy sense. It is listed
   (type L) with POINTER, meaning: compress to a single sentence per equation and move the year-by-year residual narrative to appendix D.

## What W08 Section 8.1 (Uses and Limitations) and D08 already hold

W08 8.1 (W08:42 to 166), by paragraph:
- Uses and evidence (W08:46-58): model judged on long-run tests and comparators; suited to monetary and fiscal paths over 1 to 3 years in R0, as deviations; GDP most trusted; fiscal GDP at upper edge (0.001 above).
- Forward regimes (W08:63-68): quote with regime; deviations from own baseline, never levels; spread is not an uncertainty band.
- Calibrated and imposed coefficients (W08:70-83): speeds estimated (housing, business investment, exports, imports) vs calibrated (consumption, mining, hours, VA price); markup target imposed; price demand term at FR-BDF value and monetary transmission depends on it; consumption balance-sheet weights and real-rate weight calibrated; policy-rule smoothing 0.92 below estimate.
- Responses outside range (W08:85-98): 17 of 60 inside; commodity appreciation 4 vs 1.0 to 1.5 per cent, inflation and rate signs; world demand; imports after appreciation 2x; not recommended for exchange rate, terms of trade, world demand, import prices.
- Forecast accuracy (W08:100-107): not shown to beat benchmarks; unemployment errors 3.5 to 4.8x; baseline a reference path, not a forecast; no level paths.
- Long run (W08:109-122): capital 0.90 of proportional; NFA outside tolerance at quarter 400; standing demand gap; no nominal wage anchor; rule response 1.02 and exogenous neutral rate; not for rule, neutral rate, target or beyond-ten-year paths.
- Not decomposed (W08:124-132): HY real exchange rate; split of cash-rate response to fiscal expansion; appreciation after cost-push; MARTIN differences in imports, output and inflation to exchange rate; unemployment fall at start of baseline.
- Solution and reproducibility (W08:137-150) and Code and data (W08:152-162): one-lead recursion understates MCE by 7 to 12 per cent, order-m solve not through checks, HY not solved that way; one machine; 63 outside files; recalibration not re-run; seeded search not tested on another installation.

D08 (appendix/detail/D08_limitations.tex), by paragraph: Forecast accuracy (upper bound, 43 origins, recursive evaluation cannot be run, policy rule on 2010 to 2022 samples 0.43 to 0.80, earlier-version recursive result, replays are in-sample on an earlier version); Adjustment speeds (which are estimated and calibrated, data prefer slower, complex roots in hours); Supply (NAIRU revised; two structural attempts rejected; production-function parameters on total capital with sensitivity unmeasured; capital 0.90); Investment (standing baseline gaps; mining below target; slow capital traces); Households (calibrated propensities 0.0095, real-rate term, cash-flow terms zero, commodity consumption peaks late); Labour market (second swing; baseline swing in the gap; no real-wage correction; public hiring); Prices (markup imposed; speed calibrated and slower estimate; demand term wrong sign; no relative-price trends; anchoring pointer); Trade and exchange rate (17 of 60; 4 vs 1.0 to 1.5; world demand; imports; no demand term in RER; NFA slow; the TRYM/AUS-M trial; remaining calibrated terms); Policy rule and public finances (smoothing; response just above one; neutral rate exogenous; tools refuse rule changes; interest to no private account; dividend imputation; public capital no supply effect; public deflator offset; resource revenue gap; public investment one quarter late); The model-consistent regime (one-lead recursion, 7 to 12 per cent, no GN for hours, baselines on own calibrations); Reproducibility (one machine, 63 files).

## Inventory

### W01_intro.tex (6 items)

| ID | file:line | gist (12 words) | topic | type | recommendation |
|---|---|---|---|---|---|
| W01-01 | W01:50 | Long-run appreciation is calibrated and larger than comparable models' 1.0 to 1.5 per cent | TRD | R,K | POINTER (reframe motivation, fix 3; W08:93, D08 Trade) |
| W01-02 | W01:65 | Much of the model is imposed or calibrated; four of six speeds calibrated | PAC | K | POINTER (W08:70-74, D08 Adjustment speeds) |
| W01-03 | W01:67 | Responses that differ from comparable models: RER elasticity 0.40, output response to exchange rate | TRD | R | DROP (W08:85-98, W07:231, D08 Trade) |
| W01-04 | W01:70 | Forecasting record against simple benchmarks is mixed | FCT | L | DROP (W08:100-107, D08 Forecast accuracy) |
| W01-05 | W01:80 | Not recommended for exchange rate, terms of trade, world demand, import prices; baseline not forecast | TRD,FCT | L | KEEP (the one-paragraph statement of scope, Table rw_uses) |
| W01-06 | W01:134 | MARTIN comparison is the 2019 version; 2025 survey reports smaller response | TRD,FCT | R | POINTER (W07:493; Table properties_dd_australia) |

### W02_glance.tex (13 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W02-01 | W02:50 | Industry shares are fixed weights, differ slightly from latest data | SUP | C | KEEP (reconciles 11 and 12 per cent) |
| W02-02 | W02:100 | Two speeds estimated, four calibrated; mining and price estimates slower than used | PAC | K | KEEP (canonical home; table of speeds adjacent) |
| W02-03 | W02:191 | Baseline not a forecast because forecast accuracy is mixed | FCT | L | DROP (W08:106; D08 Forecast accuracy) |
| W02-04 | W02:192 | Forward regimes reported only as deviations from baseline | FWD | L | DROP (W08:65) |
| W02-05 | W02:194 | Regimes differ in what is anticipated, not only how forecasts are made | FWD | L | POINTER (W08:67) |
| W02-06 | W02:207 | Figure shows point responses, without uncertainty bands | FCT | N | POINTER (W08:67-68 covers only regime spread) MISSING |
| W02-07 | W02:275 | Neutrality exceptions: non-mining capital, net foreign assets very slow | LR | L | DROP (W08:109-114, D08 Supply, Trade) |
| W02-08 | W02:279 | Reference-path terms act only in scenarios; coefficients cannot be estimated, calibrated | CON,INV | K | POINTER (W05a:507; keep there) MISSING |
| W02-09 | W02:294 | Low explanatory power, serially correlated residuals in three equations | PAC | L | POINTER (Table rw_fit) MISSING |
| W02-10 | W02:301 | Annual series extended with indicators; pandemic quarters dropped or dummied | REP | L | POINTER (App data) MISSING |
| W02-11 | W02:311 | Coefficient policy; significant estimates set aside in three cases | PAC,PRI | K | KEEP (rule behind every later calibration) |
| W02-12 | W02:322 | Markup imposed despite mixed evidence; production parameters carried over | PRI,SUP | C,K | DROP (W08:76-77, D08 Prices; W05a:55 holds the evidence) |
| W02-13 | W02:380 | Earlier version: coefficients tables identify as carried over | SUP | C | KEEP (defines the phrase used everywhere) |

### W03_expectations.tex (20 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W03-01 | W03:34 | Says R0 "used for forecasts and scenarios", at odds with "baseline not a forecast" | FCT | L | POINTER (reword to "projections and scenarios"; W08:106) |
| W03-02 | W03:60 | Perceived laws differ for several variables from the model's own equations | EXP | L | POINTER (D App detail_var_laws) |
| W03-03 | W03:115 | Belief separation adopted because the loop was explosive in the earlier version | EXP | C | POINTER (App reference) |
| W03-04 | W03:117 | We have not repeated the explosiveness test on the present model | EXP | N | POINTER MISSING |
| W03-05 | W03:117 | Cost of separation: agents do not recognise most shocks as such | EXP | L | KEEP (explains belief-VAR responses) |
| W03-06 | W03:128 | Estimation keeps the restrictions of the earlier version | EXP | C | DROP (W03:138 states the rule) |
| W03-07 | W03:138 | Insignificant coefficients keep the carried-over value; rule for adoption | EXP | C,K | KEEP (needed to read Table core_est) |
| W03-08 | W03:147 | Seven coefficients carried over, three rejected by data; demand channel calibrated, IRFs depend | EXP | K,C | KEEP (adjacent estimates table) MISSING from W08/D08 |
| W03-09 | W03:155 | Perceived policy rule differs from the model's, confounding regime comparison | EXP,FWD | L | KEEP (regime comparisons cannot be read without) MISSING |
| W03-10 | W03:172 | Size of every perceived response depends on the calibrated real-rate slope | EXP | K | DROP (W03:147 says it) |
| W03-11 | W03:283 | Four speeds calibrated; consumption and price FR-BDF's; lags carried over | PAC | K,C | DROP (W02:100, W08:72, D08 Adjustment speeds) |
| W03-12 | W03:290 | Joint NLS speeds slower by 1.5 to 2.3; responses not recomputed at them | PAC | N | POINTER MISSING (D08 says only "data prefer slower") |
| W03-13 | W03:304 | GN correction leaves equations not homogeneous in trend growth: standing gap | LR | L | POINTER (App detail_var_gn) MISSING |
| W03-14 | W03:324 | Discount 0.97 carried over; yield weighting differs between R0 and HY | EXP,FWD | C,L | KEEP (part of R0-HY yield gap not expectations) MISSING |
| W03-15 | W03:393 | No eigenvalue stability test for R0; not every response passes tests | FWD,LR | L | POINTER MISSING |
| W03-16 | W03:404 | MCE recursion form carried over from earlier version | FWD | C | DROP (App pac) |
| W03-17 | W03:407 | MCE hours equation not growth-neutral; unmeasured share of larger unemployment response | FWD,LAB | N | POINTER (D08 MCE holds "no GN"; "not measured" is MISSING and partly answered by W07:133) |
| W03-18 | W03:418 | MCE one-lead recursion approximation; 7 to 12 per cent understated; earlier-version 10^-4 comparison | FWD | L | KEEP one sentence (7 to 12 per cent); MOVE rest to D prop_mce (W08:137-144, D08 MCE) |
| W03-19 | W03:452 | Gap persistence 0.775 calibrated, carried over | TRD | C,K | POINTER (W06b:220 is the home) |
| W03-20 | W03:459 | Forward results as deviations only, no bands, regimes compared as implemented, no determinacy claim | FWD | L | KEEP (reporting convention; determinacy MISSING from W08/D08) |

### W04_supply.tex (17 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W04-01 | W04:63 | Industry weights carried over, differ slightly from data shares | SUP | C | DROP (W02:50) |
| W04-02 | W04:110 | Non-additivity of chain-volume aggregates absorbed by market series, size not measured | SUP | N | POINTER (App detail_supply_notation) MISSING |
| W04-03 | W04:138 | CES sigma and alpha carried over, not re-estimated | SUP | C | DROP (W04:509 table section) |
| W04-04 | W04:145 | Non-mining parameters applied to total capital; sensitivity not established | SUP | N | POINTER (D08 Supply holds it; W08 does not) |
| W04-05 | W04:176 | Depreciation rates carried over | SUP | C | DROP (W04:509) |
| W04-06 | W04:198 | Mining-capital linearisation error not measured | SUP | N | POINTER MISSING |
| W04-07 | W04:218 | Mining utilisation ignores commodity price; limits China-slowdown scenarios | SUP,TRD | L | KEEP (scope: China slowdown scenarios) MISSING |
| W04-08 | W04:235 | Dwelling and farm coefficients carried over; kappa_qh imposed | SUP | C | DROP (W04:509) |
| W04-09 | W04:246 | Non-market gap response estimated negative; belief VAR keeps rejected positive 0.12 | SUP,EXP | L | POINTER (W03:147; Table core_est) MISSING |
| W04-10 | W04:275 | World-demand capacity coefficient and smoothing carried over | SUP | C | DROP (W04:509) |
| W04-11 | W04:310 | NAIRU is statistical; structural alternatives failed; end point revised by tenths | SUP,LAB | L | POINTER (D08 Supply) |
| W04-12 | W04:315 | Revision of the industry gaps with the NAIRU not measured | SUP | N | POINTER MISSING |
| W04-13 | W04:361 | Pandemic level shifts imposed: potential output and gaps 2020 to 22 uninformative | SUP | L | KEEP (reader cannot read Figure supply_gap) MISSING |
| W04-14 | W04:429 | Participation coefficients carried over (calibrated in earlier version) | LAB | C | DROP (W04:509) |
| W04-15 | W04:457 | Nominal GDP not benchmarked to ABS; difference not measured | SUP | N | POINTER (W08:122 covers ten-year limit) MISSING |
| W04-16 | W04:492 | Mining capacity falls against trend; attributed to investment shortfall but not decomposed | LR,INV | N | POINTER (D08 Investment) MISSING from W08 "not decomposed" list |
| W04-17 | W04:509 | Most supply coefficients carried over; none of potential output estimated; three estimated | SUP | C,K | KEEP (canonical provenance statement; Table supply_params) |

### W05a_pac.tex (22 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W05a-01 | W05a:52 | Quarterly VA price built from annual current-price data | PRI | L | POINTER (App detail_pq) MISSING |
| W05a-02 | W05a:46 | Price level not tied to a path; drifts after cost shock | PRI,LR | L | DROP (W06a:354, W08:117) |
| W05a-03 | W05a:55 | Australian evidence for stable markup weak; unit root, no cointegration | PRI | K | KEEP (explains imposed target; W02:322 and W08:76 become pointers) |
| W05a-04 | W05a:96 | Coefficients of target stationary component carried over; GST term zeroed | PRI | C | POINTER (App detail_pq) |
| W05a-05 | W05a:144 | Speed calibrated at 0.05; Australian 0.024; sensitivity of CPI trough, +/-10 to 12 per cent | PAC,PRI | K | KEEP (quantifies the choice; W08:72-74 only names it) |
| W05a-06 | W05a:157 | Demand coefficient calibrated at FR-BDF 0.09; exchange-rate and user-cost terms carried over | PRI | K,C | POINTER (W08:78, W07:90 repeat) |
| W05a-07 | W05a:171 | Residual has long swings; equation does not explain them | PRI | L | POINTER (compress; move year narrative to D) |
| W05a-08 | W05a:189 | Momentum fitted partly to interpolation persistence; speed set from outside Australian data | PRI | L | POINTER (D08 Prices) |
| W05a-09 | W05a:242 | Real-wage and relative factor-price terms excluded to keep unemployment sign | LAB | K | KEEP (non-obvious exclusion that shapes unemployment response) |
| W05a-10 | W05a:246 | Perceived population persistence 0.56 carried over | LAB | C | DROP (App detail_l) |
| W05a-11 | W05a:263 | Hours equation omits GN correction in MCE form | FWD,LAB | L | DROP (D08 MCE; W03:407) |
| W05a-12 | W05a:268 | Gap coefficient b_y carried over, not re-estimated | LAB | C,N | POINTER (App detail_l) |
| W05a-13 | W05a:285 | Hours speed calibrated 0.30 vs estimate 0.16; lags carried over; complex roots overshoot | PAC,LAB | K,C | DROP (D08 Adjustment speeds; W08:72-74) |
| W05a-14 | W05a:318 | Baseline carries unemployment swing; second-order scenario effect not measured | LAB | N | KEEP (merge into the fix-4 explanation; D08 Labour holds the first half only) |
| W05a-15 | W05a:344 | Reference-path terms test nothing in history | CON | L | DROP (restated at W05a:507) |
| W05a-16 | W05a:403 | Permanent-income persistence 0.95 calibrated; data cannot tell from unit root | CON | K | KEEP (affects consumption long-run response; cited at W07:316) |
| W05a-17 | W05a:416 | Real-rate weight calibrated to FR-BDF | CON | K | DROP (W08:81, W07:70; sensitivity in D prop_sens) |
| W05a-18 | W05a:428 | Wealth propensity 0.0095 and net-worth weight calibrated | CON | K | DROP (W08:81, D08 Households) |
| W05a-19 | W05a:461 | Debt service, deposit income, transfers zero as insignificant | CON | K | DROP (D08 Households) |
| W05a-20 | W05a:472 | Consumption speed calibrated 0.12 (estimates 0.04 to 0.14); lag carried over; others calibrated | CON,PAC | K,C | DROP (W02:100, W08:72, D08 Adjustment speeds) |
| W05a-21 | W05a:490 | Residual positive 2012 to 18; equation does not explain it | CON | L | POINTER (compress as W05a-07) |
| W05a-22 | W05a:507 | Stock, permanent-income, external terms untestable on history; budget channel untested; overlap not measured | CON | N | KEEP (reader cannot judge windfall channel); overlap MISSING |

### W05b_pac.tex (18 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W05b-01 | W05b:98 | Persistence rho_ib carried over | INV | C | DROP (App detail_ib) |
| W05b-02 | W05b:124 | User-cost coefficients calibrated or imposed; funding coefficient wrong sign; investment trough sensitivity | INV | K | KEEP (investment responses rest on it) MISSING from W08/D08 Investment |
| W05b-03 | W05b:185 | Lags FR-BDF's, carried over; data reject first; interpolation reason untested | INV | C,N | POINTER (Table dd_investment_prov) MISSING |
| W05b-04 | W05b:187 | Demand coefficient calibrated at estimate significant only with pandemic; kappa_q calibrated for stability | INV | K | POINTER (Table dd_investment_prov) MISSING |
| W05b-05 | W05b:196 | Annual growth volatile; residual large | INV | L | POINTER (compress) |
| W05b-06 | W05b:218 | Demand term not protected from simultaneity; no instrument; early fiscal response conditional | INV | L | KEEP (qualifies fiscal investment response) MISSING |
| W05b-07 | W05b:220 | User-cost gap does not close; capital rises 0.90 of proportional | INV,LR | L | DROP (D08 Investment, Supply; W08:109-112) |
| W05b-08 | W05b:239 | Mining interest-rate term zero from earlier version; target carried over | INV | C | DROP (App detail_ibm) |
| W05b-09 | W05b:305 | Mining speed 0.03 calibrated; data near zero; held for long-run convergence | PAC,INV | K | POINTER (W08:73, D08 Adjustment speeds; the convergence reason is MISSING) |
| W05b-10 | W05b:313 | Three mining estimates insignificant yet used; commodity elasticity carried over | INV | K,C | POINTER (Table rw_est_mining) |
| W05b-11 | W05b:324 | Equation does not explain peak of boom; residual 32 and 38 points | INV | L | POINTER (compress) |
| W05b-12 | W05b:342 | Mining settles 14 per cent below target (boom-mean constant); replays on earlier specification | INV,FCT | L | DROP (D08 Investment, Forecast accuracy) |
| W05b-13 | W05b:399 | Dwelling real-rate coefficient calibrated to a t = -1.37 estimate | INV | K | POINTER (Table dd_households_ih_prov) |
| W05b-14 | W05b:419 | House prices: some coefficients calibrated, equilibrium carried over | INV | K,C | POINTER (same table) |
| W05b-15 | W05b:455 | Dwelling speed estimated on assumption sample trend does not continue; without trend 0.065 rejects 0.15 | PAC,INV | K | KEEP (qualifies "estimated"; D08 lists 0.15 as estimated) MISSING |
| W05b-16 | W05b:463 | Stock coefficient insignificant; accelerator carried over, not Australian evidence | INV | K,C | POINTER (same table) |
| W05b-17 | W05b:472 | Error correction and residual offset; target calls for more building | INV | L | POINTER (compress) |
| W05b-18 | W05b:495 | Filter forgets a shortfall; house-price residual large by construction | INV | L | POINTER (D prop_ih) |

### W06a_other.tex (31 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W06a-01 | W06a:29 | Employment elasticity about one-quarter, carried over | LAB | C | DROP (App detail_wages) |
| W06a-02 | W06a:36 | Fiscal unemployment fall is non-market hiring, absent in comparators | LAB,FIS | R | DROP (D08 Labour; held at W07:302) |
| W06a-03 | W06a:56 | Participation coefficients carried over | LAB | C | DROP (App detail_wages) |
| W06a-04 | W06a:86 | Anchor is the target; data do not choose between it and perceived trend | LAB,PRI | K | POINTER (App detail_wages) |
| W06a-05 | W06a:91 | Wage slack slope derived, not estimated; free estimate t < 2 does not reject | LAB | K | KEEP (Table est_wages: "none freely estimated") MISSING from W08 calibrated list and D08 Labour |
| W06a-06 | W06a:98 | Mining spill-over coefficient carried over | LAB | C | DROP (App detail_wages) |
| W06a-07 | W06a:101 | No real-wage level correction; price relation not cointegrated; limitation accepted | LAB,LR | L | DROP (W08:116-117, D08 Labour, D08 Prices) |
| W06a-08 | W06a:108 | Own lag and indexation calibrated at ECB-BASE value; estimates reject neither | LAB | K | KEEP (table adjacency) |
| W06a-09 | W06a:124 | Equation does not account for weak wages 2013 to 2016 | LAB | L | POINTER (compress) |
| W06a-10 | W06a:174 | Export trend frozen; Engle-Granger rejects only narrowly | TRD | L | POINTER (App detail_trade) |
| W06a-11 | W06a:192 | Earlier-version export terms zero; data reject 0.37 | TRD | C | DROP (App detail_trade) |
| W06a-12 | W06a:225 | Resource export coefficients do not separate capacity from common shocks; timing rests on them | TRD | L | KEEP (explains simulated export timing) MISSING |
| W06a-13 | W06a:229 | Resource exports follow mining output so world-demand response below comparators | TRD | R | DROP (W08:96, W07:282) |
| W06a-14 | W06a:236 | Export equation describes medium-term path; residual large | TRD | L | POINTER (compress) |
| W06a-15 | W06a:275 | Import price and cyclical coefficients derived from earlier version; step dummy since 2022 | TRD | C | POINTER (App detail_trade) |
| W06a-16 | W06a:288 | Import speed 0.30 vs 0.11 insignificant; unit root rejected only at ten per cent | TRD | L | POINTER (App detail_trade) |
| W06a-17 | W06a:294 | Energy import volume not modelled; import intensity fixed within component | TRD | L | POINTER MISSING |
| W06a-18 | W06a:298 | Import residual positive; model does not explain faster growth | TRD | L | POINTER (compress) |
| W06a-19 | W06a:330 | Commodity process coefficients carried over; every move treated as permanent, not tested on smoother trend | TRD,LR | C,N | KEEP (bears on commodity experiment) MISSING |
| W06a-20 | W06a:354 | Price level not anchored; drifts after cost shock | PRI,LR | L | KEEP once (nominal anchor; W05a:46 DROP; W08:117 holds wages) |
| W06a-21 | W06a:376 | Wrong-signed or unidentified deflator coefficients imposed or calibrated | PRI | K | DROP (W02:311) |
| W06a-22 | W06a:411 | Speeds estimated with trends applied to gaps without; pass-through effect not measured | PRI,TRD | N | POINTER MISSING |
| W06a-23 | W06a:426 | Import-price long-run weight carried over; none cointegrates | PRI | C | POINTER (App detail_prices) |
| W06a-24 | W06a:437 | Non-resource export deflator fails Engle-Granger; insignificant speed kept | PRI | L | POINTER (App detail_prices) |
| W06a-25 | W06a:441 | Dwelling deflator import coefficient zero; speed calibrated | PRI | K | DROP (App detail_prices) |
| W06a-26 | W06a:444 | Mining deflator elasticity imposed at accounting value | PRI | K | POINTER (App detail_prices) |
| W06a-27 | W06a:452 | Public deflator wage elasticity calibrated; productivity offset imposed against history, 0.21 per quarter | PRI,FIS | K | DROP (D08 Policy rule and public finances) |
| W06a-28 | W06a:480 | Consumption deflator reproduces target only if perceived trend equals it | PRI | L | POINTER (App detail_prices) |
| W06a-29 | W06a:485 | GST long-run pass-through imposed at one; free estimate 0.76 | PRI,FIS | K | POINTER (App detail_prices) |
| W06a-30 | W06a:492 | CPI weights carried over | PRI | C | DROP (App detail_prices) |
| W06a-31 | W06a:528 | Demand reaches CPI through calibrated demand term | PRI | K | DROP (W08:78) |

### W06b_other.tex (38 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W06b-01 | W06b:29 | Neutral rate exogenous, as in comparable models | FIS,LR | L | DROP (W08:118-119, D08 Policy rule) |
| W06b-02 | W06b:65 | Perceived-inflation parameters carried over | PRI | C | DROP (App detail_policy) |
| W06b-03 | W06b:69 | Smoothing calibrated at 0.92; estimate 0.96; GDP trough 0.43 vs 0.34 | FIS | K | KEEP the quantification only (W08:81-82, D08 Policy rule name it) |
| W06b-04 | W06b:80 | Unemployment coefficient carried over; free estimate does not reject | FIS | C,K | POINTER (W07:804) MISSING from W08/D08 |
| W06b-05 | W06b:84 | Estimates use two-sided unemployment gap, not real-time | FIS,FCT | L | POINTER MISSING |
| W06b-06 | W06b:87 | Response to inflation just above one; Taylor principle only on full sample | FIS,FCT | L | DROP (W08:118, D08 Forecast accuracy, W07:47) |
| W06b-07 | W06b:90 | Stability test on earlier version; no claim of determinacy in forward regimes | FWD | N | POINTER MISSING |
| W06b-08 | W06b:132 | Term-premium coefficients, including zero, carried over | FIS | C | DROP (App detail_term) |
| W06b-09 | W06b:146 | Mortgage-rate spread, persistence carried over | FIS | C | DROP (App detail_term) |
| W06b-10 | W06b:155 | Debt-service and deposit effects zero; no bank-lending channel | CON,FIS | K,L | POINTER (D08 Households holds zeros; no-bank-lending MISSING) |
| W06b-11 | W06b:164 | US rule inflation coefficient imposed, wrong-sign estimate | FIS | K | POINTER (App detail_term) |
| W06b-12 | W06b:214 | Discount 0.92 carried over | TRD | C | DROP (W03:333) |
| W06b-13 | W06b:220 | Gap persistence 0.775 calibrated (earlier version); free 0.87 | TRD | K,C | KEEP (drives open-economy responses) MISSING from W08/D08 |
| W06b-14 | W06b:223 | At 0.87 GDP trough 21 per cent deeper; four long-run tests fail | TRD,LR | K | KEEP (part of W06b-13) MISSING |
| W06b-15 | W06b:230 | Unit interest-differential coefficient imposed though earlier-version regression rejected it | TRD | K | POINTER MISSING |
| W06b-16 | W06b:238 | Commodity-cycle coefficient carried over | TRD | C | DROP (App detail_fx) |
| W06b-17 | W06b:245 | No inflation-differential, NFA or ten-year terms in exchange-rate equation | TRD | L | DROP (D08 Trade, last paragraph; W06b:484) |
| W06b-18 | W06b:271 | Slower commodity part calibrated for internal balance | TRD | K | KEEP (canonical home for the 4 per cent; W01:50, W07:234 point here) |
| W06b-19 | W06b:276 | Long-run elasticity 0.40 below Reserve Bank estimates 0.59 to 0.60 | TRD | R | KEEP once (here); DROP W01:68, W07:587 |
| W06b-20 | W06b:287 | Smoothing parameter rho_wd carried over | TRD | C | DROP (App detail_fx) |
| W06b-21 | W06b:293 | feer coefficient 0.59 calibrated on earlier trade elasticities; own give 0.67, fails nine tests | TRD | K,C | POINTER (D08 Trade lists "coefficient on feer") |
| W06b-22 | W06b:299 | Mining-trend weight calibrated, unidentified; zero in standard shocks | TRD | K | POINTER (D08 Trade) |
| W06b-23 | W06b:305 | RER ignores public and private demand: standing unemployment gap; follows comparators | TRD,LR | L | DROP (W08:116-117, D08 Trade) |
| W06b-24 | W06b:357 | Government speed 0.05 carried over though free estimate rejects it; b1 imposed zero | FIS | K,C | KEEP (sets persistence of fiscal shock) MISSING |
| W06b-25 | W06b:367 | Persistence of spending path not compared with comparators | FIS | N | POINTER MISSING |
| W06b-26 | W06b:378 | Public-investment trend omitted in simulation; effect not measured | FIS | N | POINTER MISSING |
| W06b-27 | W06b:384 | Public capital depreciation and weight carried over | FIS | C | DROP (App detail_fiscal) |
| W06b-28 | W06b:387 | Public investment has no direct supply effect in scenario | FIS | L | DROP (D08 Policy rule and public finances) |
| W06b-29 | W06b:405 | Transfer-rule coefficients carried over | FIS | C | DROP (App detail_fiscal) |
| W06b-30 | W06b:411 | Spending term omits public-deflator movements; effect not measured | FIS | N | POINTER MISSING |
| W06b-31 | W06b:417 | No cyclical response in GST and company-tax gaps (insignificant) | FIS | K | POINTER (App detail_fiscal) |
| W06b-32 | W06b:425 | Resource revenue rates derived from earlier version | FIS | C | POINTER (D08 Policy rule: standing resource gap) |
| W06b-33 | W06b:429 | Transfer pass-through 0.743 derived because data do not identify it | FIS | K | POINTER (App detail_fiscal) |
| W06b-34 | W06b:436 | Interest on public debt paid to no private sector | FIS | L | DROP (D08 Policy rule and public finances) |
| W06b-35 | W06b:439 | Sovereign risk premium computed but feeds nothing | FIS | L | POINTER MISSING |
| W06b-36 | W06b:455 | Foreign ownership 70 per cent and shares carried over | FIS | C | DROP (App detail_accounts) |
| W06b-37 | W06b:473 | NFA accounts linearised; two omissions bear on response size | LR,FIS | N | POINTER MISSING |
| W06b-38 | W06b:480 | NFA return very slow; no NFA term in RER; not fit beyond ten years | LR | L | DROP (W08:114, 121-122; D08 Trade) |

### W07_properties.tex (46 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W07-01 | W07:29 | Peaks over 160 quarters; plotted horizon 40 or 80 so peak may lie beyond | LR | L | KEEP (reading the figures and tables) |
| W07-02 | W07:32 | Outside-range responses flagged with mechanism; model not recalibrated | R | R | KEEP once (statement of policy) |
| W07-03 | W07:47 | Rule response just above one; neutral rate exogenous | FIS | L | DROP (W08:118-119; W06b:87) |
| W07-04 | W07:70 | Real-rate term at FR-BDF value; consumption speed calibrated | CON | K | DROP (W08:73, 81) |
| W07-05 | W07:78 | Exports fall 0.09 to 0.11, outside range; structure of resource exports | TRD | R | KEEP (mechanism for outside-range result) |
| W07-06 | W07:85 | MCE unemployment 0.23 marginally above range | LAB,FWD | R | KEEP (compress to a clause; table marks it) |
| W07-07 | W07:89 | Price effect via output-gap term calibrated; estimate wrong sign | PRI | K | DROP (W08:78, W05a:157) |
| W07-08 | W07:140 | HY real-exchange-rate difference attributed without decomposition; spread not an uncertainty band | FWD | N | DROP (W08:125-127, 67-68) |
| W07-09 | W07:147 | Six transmission-path coefficients calibrated; sensitivity bounds; speeds toward estimates move up to a third | PAC,K | K | KEEP (the sensitivity result; fix 5 builds on it) |
| W07-10 | W07:191 | Appreciation: GDP slightly beyond largest comparable; imports 2.7x range; exports | TRD | R | KEEP (mechanism); DROP repeat W08:93-98 |
| W07-11 | W07:201 | CPI 0.12 beyond; cash rate 2.8x; comparisons not on common basis | TRD | R | KEEP (common-basis caveat) |
| W07-12 | W07:209 | Unemployment 1.08 in MCE judged implausible; hours equation; not recommended for FX | TRD,LAB | R | KEEP (it is the evidence for the scope limit) |
| W07-13 | W07:231 | Commodity RER 2.7x range; comparator is temporary-shock DSGE; weak comparison | TRD | R | KEEP (weak-comparison caveat) |
| W07-14 | W07:241 | GDP 1.4 to 1.5 times comparator; not like for like | TRD | R | KEEP (same caveat; merge with W07-13) |
| W07-15 | W07:251 | Consumption peaks decades out vs five-year comparator; NFA still falling | CON,LR | R | KEEP one clause; DROP rest (D08 Households) |
| W07-16 | W07:263 | CPI and cash-rate sign differ from comparators; dwelling investment sign | TRD | R | KEEP (sign differences); DROP repeat W08:93-95 |
| W07-17 | W07:271 | World demand GDP below range; structural; business investment sign differs | TRD | R | KEEP (mechanism); DROP repeat W08:96 |
| W07-18 | W07:293 | Fiscal multiplier 0.001 above range edge | FIS | R | KEEP as a clause; reword (W08:56-58 DROP) |
| W07-19 | W07:302 | Fiscal unemployment 0.03 beyond range; non-market hiring channel absent in comparators | LAB,FIS | R | KEEP (mechanism) |
| W07-20 | W07:307 | Imports, exports, business investment partly outside range after fiscal shock | FIS | R | POINTER (Table s11) |
| W07-21 | W07:316 | Consumption path reflects calibrated permanent-income persistence 0.95 | CON | K | KEEP (ties to W05a-16) |
| W07-22 | W07:318 | Business investment recorded outside range though early rise same sign | FIS | R | KEEP (method note) |
| W07-23 | W07:326 | Cash rate 0.07 above range; split between gaps not measured | FIS | N | DROP (W08:125-127) |
| W07-24 | W07:334 | Comparable models give no range for cost-push; sign agreement only | PRI | R | POINTER (App detail_prop_sign); DROP at W07:361, 382 |
| W07-25 | W07:343 | RER appreciation vs ECB-BASE depreciation; channels not decomposed | TRD | N | DROP (W08:127) |
| W07-26 | W07:360 | Funding weight calibrated | INV | K | DROP (W05b:124) |
| W07-27 | W07:372 | Dwelling investment sign differs; belief VAR has no term premium variable | INV,EXP | R | POINTER (App detail_prop_sign) |
| W07-28 | W07:391 | MCE inflation response opposite in sign to FR-BDF and ECB-(RE)BASE | PRI | R | KEEP (clause) |
| W07-29 | W07:416 | Marking on unrounded value; 19, 17, 19 of 38 inside; three-fold departures; sign-change cases | R | R | KEEP once (method); W08:88-90 uses a different count (60), see notes |
| W07-30 | W07:424 | Peak over forty years can compare a later movement with a short-run comparator | R | L | KEEP (with W07-29) |
| W07-31 | W07:478 | DSGE comparisons not on a common basis; no unemployment response in sources | R | R | KEEP (comparability) |
| W07-32 | W07:493 | MARTIN responses are 2019 version, larger than 2025 survey | R | R | POINTER (merge with W01:134) |
| W07-33 | W07:518 | Imports differ from MARTIN; source not analysed | TRD | N | DROP (W08:128-129) |
| W07-34 | W07:533 | Larger responses to depreciation not analysed by equation | TRD | N | DROP (W08:128-129) |
| W07-35 | W07:590 | Elasticity table cannot attribute trade differences; no like-for-like parameters | TRD | N | POINTER MISSING |
| W07-36 | W07:651 | Unemployment 4.45 to 4.06 not decomposed; main source of forecast errors | LAB,FCT | N | KEEP (fix 4 target; replace by the explanation) ; W08:131 DROP |
| W07-37 | W07:666 | NFA does not converge; contributions not measured separately | LR | N | POINTER (W08:114; D08 Trade) |
| W07-38 | W07:692 | Price and nominal wage levels not anchored | LR | L | DROP (W08:116-117) |
| W07-39 | W07:698 | 55 of 1,119 long-run tests fail | LR | L | KEEP (scorecard; adjacent table) |
| W07-40 | W07:733 | Capital stock 0.91 to 0.93 of shock, three-quarters from relative price of capital goods | LR | L | DROP (W08:110-112, D08 Supply); keep table |
| W07-41 | W07:740 | NFA slow after temporary shocks; no NFA term in RER; demand-shift gap; MCE baseline gap -0.45 | LR | L | DROP (W08:114-117, D08 Trade) |
| W07-42 | W07:777 | R0 scenarios report bands; forward regimes none; levels produced but not recommended | FCT,FWD | L | KEEP (scope of tool) |
| W07-43 | W07:780-783 | Sentence broken: "...no uncertainty bands are computed. start and fully credible" (see notes) | FWD | L | KEEP and FIX (restore "A path there can be announced at the") |
| W07-44 | W07:804 | Rule smoothing calibrated, unemployment coefficient carried over; not an estimate of Bank's behaviour | FIS | K,C | POINTER (W08:81-82) |
| W07-45 | W07:809 | Optimal plan for quadratic approximation, commitment to first order; no discretion or rule switching | FIS | L | KEEP (scope of tool) MISSING |
| W07-46 | W07:770 | Baseline not offered as a forecast | FCT | L | DROP (W08:106) |

### W08_conclusion.tex (14 items)

| ID | file:line | gist | topic | type | recommendation |
|---|---|---|---|---|---|
| W08-01 | W08:24 | Headline results quoted without caveat; within comparator range | FCT | L | KEEP (no change; verify wording against fix 3) |
| W08-02 | W08:32 | Third result: commodity-price appreciation 4 per cent, GDP rises | TRD | R | POINTER (conflicts with W08:93-98; fix 3 reframe) |
| W08-03 | W08:46 | Long-run test not all passed; not tuned to other models | LR | L | KEEP (home) |
| W08-04 | W08:53 | Fiscal GDP at upper edge (0.001) | FIS | R | DROP (W07:293 holds; reword) |
| W08-05 | W08:70 | Calibrated and imposed coefficients | PAC | K | KEEP (home); extend with wage slope, government speed, exchange-rate persistence, user cost |
| W08-06 | W08:85 | Outside comparator range; 17 of 60 | TRD | R | KEEP (home); shorten, W07 holds detail |
| W08-07 | W08:100 | Forecast accuracy | FCT | L | KEEP (home) |
| W08-08 | W08:109 | Long-run properties hold only approximately | LR | L | KEEP (home) |
| W08-09 | W08:124 | Responses not decomposed; unemployment fall at start of baseline | N | N | KEEP (home); delete the baseline-unemployment sentence after fix 4 |
| W08-10 | W08:137 | MCE one-lead recursion; 7 to 12 per cent | FWD | L | KEEP (home) |
| W08-11 | W08:146 | Reproducibility: one machine, until rebuilt on second | REP | L | DROP (repeats at W08:159-162; merge) |
| W08-12 | W08:152 | Code and data availability; 63 files; seeded search | REP | L | KEEP (home; merge with W08-11) |
| W08-13 | W08:172 | Six next steps repeat the limitations | all | L | POINTER (shorten to one line each; point to the limitation) |
| W08-14 | W08:178 | TRYM/AUS-M trial on earlier version left NFA unsettled | TRD | C | DROP (D08 Trade final paragraph holds it) |

## Counts

Items by section and by recommendation (counted from the tables above; items that carry a combined recommendation are counted under the first word):

| section | items | KEEP | POINTER | DROP/MOVE | MISSING-flagged |
|---|---|---|---|---|---|
| W01 | 6 | 1 | 3 | 2 | 0 |
| W02 | 13 | 4 | 5 | 4 | 4 |
| W03 | 20 | 7 | 9 | 4 | 9 |
| W04 | 17 | 3 | 8 | 6 | 8 |
| W05a | 22 | 6 | 7 | 9 | 2 |
| W05b | 18 | 3 | 11 | 4 | 6 |
| W06a | 31 | 5 | 14 | 12 | 5 |
| W06b | 38 | 6 | 16 | 16 | 13 |
| W07 | 46 | 26 | 7 | 13 | 2 |
| W08 | 14 | 9 | 2 | 3 | 0 |
| total | 225 | 70 | 82 | 73 | 49 |

## Caveats missing from both W08 8.1 and D08 (marked MISSING above), grouped

Estimation and method (none are in W08 or D08):
1. No uncertainty bands on any point response (W02:207, W03:459, W07:777). W08:67-68 says only that the regime spread is not a band.
2. R0 has no eigenvalue stability test; forward regimes make no determinacy claim (W03:393, W03:459, W06b:90).
3. Belief VAR: demand channel calibrated and IRFs depend on it; seven coefficients carried over, three rejected; perceived rule differs (0.72 vs 1.02) so regime comparison is confounded; separation test not repeated on the present model (W03:117, 147, 155).
4. Joint NLS speeds slower by 1.5 to 2.3 and responses not recomputed (W03:290). D08 says only that data prefer slower speeds.
5. HY and R0 ten-year yield use different weightings (W03:324).
6. Fit: low explanatory power, serial correlation (W02:294); data handling, interpolated annual series, pandemic treatment (W02:301, W05a:52, W05b:185).

Supply and PAC (none in W08; some in D08 Supply):
7. Chain-volume non-additivity, mining linearisation error, nominal GDP benchmark, industry-gap revision with NAIRU: all "not measured" (W04:110, 198, 315, 457).
8. Pandemic level shifts imposed so 2020 to 22 potential output and gaps are uninformative (W04:361). China-specific slowdown not represented (W04:218).
9. Dwelling-investment speed is estimated only on the assumption the sample trend does not continue; without it 0.065 rejects 0.15 (W05b:455). Hours equation: unmeasured second-order effect of the baseline swing (W05a:318).
10. User-cost block of non-mining investment (funding-rate coefficient wrong-signed, persistence calibrated, sensitivity up to a third) and the investment simultaneity problem (W05b:124, 218). W08 lists consumption, price and rule coefficients but not these.
11. Wage slack slope derived, not estimated; government-spending speed carried over against a rejecting estimate; exchange-rate gap persistence 0.775 against a free 0.87 and its long-run test failures (W06a:91, W06b:357, W06b:220). None is on the W08 calibrated list, and the third drives the open-economy responses.
12. Fiscal and trade not-measured items: public-investment trend, deflator omission in net lending, spending persistence vs comparators, energy import volume, import-price trend pass-through, commodity trend treated as permanent, NFA linearisation, sovereign premium unused (W06b:367, 378, 411, 439, 473; W06a:294, 330, 411).
13. Optimal-control tool is for a quadratic approximation and first-order commitment only (W07:809).
14. Elasticity table cannot attribute trade differences to parameters (W07:590).

## Count of repeated phrases (grep over sections_rw/, comment lines excluded)

"we have not measured / decomposed / repeated / tested / analysed / established / compared / re-estimated", "has / have not been tested / measured", "carried over", "earlier version": W01 1, W02 7, W03 14, W04 23, W05a 18, W05b 18, W06a 20, W06b 28, W07 7, W08 8. Total 144 occurrences. The densest are W06b, W04 and W06a: these are the blocks where "carried over from the earlier version" does the justifying.

## Notes the fixers need

1. W07:780-783 is broken because line 782 is a `%` comment that swallowed the sentence fragment "A path there can be announced at the". Restore it after the comment lines (the comment lines 781-782 stay, the fragment moves to its own text line). Do not edit the % comment text, only separate the fragment from it.
2. W03:34 calls R0 the regime "we use for forecasts" while W02:191, W07:770 and W08:106 say the baseline is not a forecast. Reword to "projections".
3. W03:407 says it has not measured how much of the MCE unemployment response is the hours-equation GN omission; W07:133-135 already shows nearly 90 per cent of the extra rise comes from the hours equation's expectation form. These are different tests, so keep the sentence but cross-reference, or it reads as unaware of W07.
4. W08:88-90 counts 60 responses (three shocks, 20 each, three regimes) with 17 inside; W07:418 counts 38 responses per regime with 19, 17, 19 inside (all shocks with ranges). Both can be right but the paper never says the two bases differ; add one clause in W07:416.
5. W08:131-132 ("fall in unemployment ... not decomposed for the present hours equation") and W07:651-653 and D08 Labour and W08:185-187 (Next Steps) all state the same open item: after fix 4 these four collapse into one explanation in W07 and a one-line pointer.
6. W08:32-35 states the commodity result as the "third result" while W08:93-98 and W01:50 say the same response is outside the comparator range and the model is not recommended for it. This is the fix-3 conflict; W08:32-35 and W01:46-51 are the two places to reframe.
7. Total candidate caveat items: see Counts. Of 225 items, 70 are KEEP, 82 POINTER and 73 DROP or MOVE; 49 items are flagged MISSING from both W08 8.1 and D08 and need one consolidated sentence in D08 (or W08 list) before the body copies are cut.
