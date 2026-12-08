# Cut plan: body (Sections 1-8) from about 97 pages to 65

Measured on `documentation/rdp/main_rw.pdf` (259 pages) with `pdftotext -layout`, 2026-12-08. The body runs from page 6 (Section 1) to the end of page 102 (Section 8.2): **about 97 pages**. Page figures below are fractional (position of one heading to the next), so they are good to about +/-0.2 page. Line ranges refer to `documentation/rdp/sections_rw/<file>` as of today; the executor must re-read the lines before cutting, because paragraph edges move with every edit. Page counts are re-measured after each section (see "Verification").

## 0. Summary and budget

| Section | Now (pp) | Target (pp) | Cut (pp) | Main mechanism |
|---|---|---|---|---|
| 1 Introduction | 2.8 | 2.3 | 0.5 | trim motivation, outline |
| 2 Overview | 8.4 | 6.1 | 2.3 | shocks and estimation paragraphs shortened, 4.1 overlap |
| 3 Expectations | 9.4 | 5.0 | 4.4 | belief-VAR equations, 22-row table, regime algebra to D03 |
| 4 Supply | 9.1 | 5.5 | 3.6 | industry equations, NAIRU, aggregation to D04 |
| 5 PAC equations | 20.1 | 12.9 | 7.2 | contributions figures, caveats, provenance to D05a/D05b |
| 6 Other equations | 21.0 | 13.1 | 7.9 | contributions figures, deflator and fiscal detail to D06a/D06b |
| 7 Properties | 22.4 | 14.3 | 8.1 | minor shocks, euro-area, comparator prose to D07 |
| 8 Conclusion | 3.8 | 2.6 | 1.2 | reproducibility to D08, single caveats home |
| **Total** | **97.0** | **61.7** | **35.3** | |
| Reserve for fixes 2-5 | | +3.0 | | calibration-robustness table (fix 5, about 1.3), unemployment explanation (fix 4, about 0.4), consolidated caveats (fix 2, net about +0.5), motivation rewrite (fix 3, neutral), slack 0.8 |
| **Body after all five fixes** | | **about 64.7** | | inside 60-70, with 5 pages of headroom on the top |

If a section runs over its target, the first reserve is 7.3.3 (MARTIN, target 3.0 can go to 2.4) and 6.4.3 (exchange rate, 2.2 can go to 1.8).

## 1. Rules for every cut

1. A paragraph that leaves the body **moves** to the matching `appendix/detail/D*.tex` section with its `\label`s and `%` provenance comments. It is deleted only when marked "delete: repeats X" below, and then X must say the same thing (the executor diffs the numbers).
2. A figure or table that leaves keeps its `\label`; body text refers to it with the existing `\ref`. A float moved to an appendix needs its `\FloatBarrier` kept at the end of the receiving subsection.
3. Do not touch: `tables/gen_*`, `tables/fig_dd_*`, `tables/tab_s11_auspac_three_regime.tex`, `appendix/gen/`, `appendix/K_comparators.tex`, the "Size" paragraph of `W02_glance.tex` (lines 327-338). A moved `\input{tables/gen_*}` line is allowed; the generated file is not edited.
4. **Phrase-level rules applied everywhere in the body** (they are where much of the length is):
   - "carried over from the earlier version of the model" (counts in body files today: W02 7, W03 12, W04 18, W05a 17, W05b 17, W06a 18, W06b 25, others 5; 119 in all). Replace each justification with the coefficient's source label in the table's Basis column ("Calibrated: FR-BDF", "Calibrated: earlier model", "Estimated") and **one** sentence in 2.6 (after the cut) that says what the earlier-model values are and why they are used, with a pointer to Appendix `app:reference`. Per-equation sentences of the form "X is carried over from the earlier version of the model and rescaled (Appendix ...)" are deleted from the body (the appendix paragraph already says it: delete-repeats D05a/D05b/D06 "Relation to the earlier version" paragraphs and `app:parameters`).
   - Per-equation "Caveats." paragraphs and every "we have not measured / decomposed / repeated" sentence (W03 3, W04 6, W05a 2, W05b 1, W06a 2, W06b 3, W07 6, W08 8; 31 in all) leave the body. They go to the one consolidated caveat home (fix 2): Section 8.1, with the block-by-block detail in `D08_limitations.tex` (which already has Supply, Investment, Households, Labour market, Prices, Trade, Policy rule, MCE paragraphs, so most of the text is "delete: repeats D08 section X" after a number check).
   - "Contributions over history." paragraphs: keep **two sentences** per equation (the one that says what the equation says about the main driver, and the one that names the unexplained residual). The paragraph body and the figure (`fig:rw_contrib_*`) move to a new subsection "Dynamic contributions" in the matching D file.
5. Estimation detail ("the equation is estimated by NLS with dummies for 2020-21; the profile gives ...", sample and dummy sentences, t-statistics beyond the one in the coefficient table) moves to the D file's existing "Estimation" / "Calibrated speed" paragraph for that equation.

## 2. Section by section

Format: **subsection (file, lines): now -> target pages.** Then what leaves, and where it goes.

### Section 1 Introduction: 2.8 -> 2.3

- **1 Introduction** (W01 5-114): 2.0 -> 1.6. Keep: model in one paragraph, what the paper does, the uses table `tab:rw_uses` (lines 87-113; Section 8 refers to it). Leaves: the paragraph(s) listing individual results and commodity/exchange-rate motivation sentences that fix 3 rewrites anyway (cut to one sentence each; the rewrite replaces them, so the cut and the rewrite are one edit); the sentence-by-sentence summary of Sections 3-7 that 1.2 repeats (delete: repeats 1.2).
- **1.1 Related Models** (115-140): 0.5 -> 0.5. No change.
- **1.2 Outline of the Paper** (141-156): 0.3 -> 0.2. Cut to a single paragraph, no per-section detail.

### Section 2 Overview: 8.4 -> 6.1

- **2 opening and schematic** (W02 6-30; `fig_schematic.tex`): 1.1 -> 0.9. Keep figure. Trim the prose that describes the figure box by box.
- **2.1 Industry Structure** (31-79): 1.5 -> 1.2. Keep `fig_rw_industry` and the two-paragraph description. Leaves: any sentence on how each industry's output is determined (delete: repeats 4.1 lines 45-100, which stays at a shortened 0.8 page; the reader meets it once in 2.1 and once in 4.1 in a different form, so 4.1 keeps only the equations).
- **2.2 Behavioural Equations** (80-143): 1.2 -> 1.0. Keep equation (line 89) and `tab:dd_overview_hosts` (107-143, the six speeds table). Leaves: the closing paragraph on "the remaining behavioural equations" (lines about 138-143) shrinks to two sentences.
- **2.3 Expectations** (144-198): 0.9 -> 0.6. Keep `tab:dd_overview_regimes` (172-188; three rows). Leaves: the paragraph from "The backward-looking regime produces the baseline..." (lines 190-197) is cut to two sentences (delete: repeats 3.5 and 7.5 and the Section 8 statement that the baseline is not a forecast).
- **2.4 How Shocks Propagate** (199-255): 1.6 -> 1.0. Keep headline figure `fig_dd_irf_headline` (209) and the monetary paragraph (211-226). Leaves: "Commodity prices" (227-246) and "Fiscal policy and the external accounts" (247-255) shrink to two sentences each (delete: repeats 7.2.2, 7.2.4). Fix 3 rewrites the commodity paragraph in the same edit.
- **2.5 The Long Run** (256-283): 0.5 -> 0.4. Trim to the three statements the long-run table in 7.4 supports.
- **2.6 Estimation and Size** (284-387): 1.6 -> 1.0. Keep: first paragraph (method), the "Size" paragraph (327-338, untouched), `tab:dd_overview_blocks` (340-371; keep, it is the page that Check I counts relate to). Leaves: the paragraph on the benchmark vintage and annual-series extension (about lines 297-302) -> D04 "Notation, Units and Historical Series"; the long paragraph "Our approach to choosing coefficients" (about 304-324) is cut to its first two sentences, and its list of three set-aside significant estimates moves to 8.1 (the single caveat home, fix 2); "Relation to the earlier version" (373-387) is cut to three sentences and becomes the one place that explains what "carried over" means (see rule 4). Keep all `\label`s at lines 285-286 and 374-379.

### Section 3 Expectations: 9.4 -> 5.0 (proposal below)

**Proposed reorder inside Section 3 (answers "heavy equations before any behavioural equation").** Section 3 is currently belief-VAR algebra first (3.1-3.3, 5.7 pages), PAC framework afterwards (3.4-3.5). Reorder to: 3.1 *The PAC form of an equation* (from 3.4, lines 200-247 only: the one generic equation 217-232 and the sentence on targets), 3.2 *The belief VAR* (prose, states table, one figure), 3.3 *Three expectation regimes*. All the heavy material (system equations, 22-row estimates, present-value derivations, MCE recursions) goes to D03. The section ends at about 5 pages and contains four displayed equations. A less invasive variant: keep the current numbering and only cut. The reorder is cheap because sections are separately labelled (`sec:rw_var_est`, `sec:rw_var_irf`, `sec:rw_var_regimes` are referenced from elsewhere; they stay). **Recommend the reorder.** Ahead of it, a one-page "what the belief VAR is for" is already in 2.3, so the reader has the overview before the algebra.

- **3 opening** (W03 16-42): 0.5 -> 0.3.
- **3.1 Specification of the Belief VAR** (43-122): 1.7 -> 0.9. Keep: one paragraph on what the VAR contains, equation (54) only if it is the compact form (otherwise cut), a short list of states. Leaves: `\input{tables/gen_belief_core_system}` (line 71) and "The core equations" (65-95) -> D03 "The Belief VAR in VAR Form" (D03 lines 10-41, which already holds the system; delete: repeats); "Equation-specific additions" (96-104) -> D03 "Where the Perceived Laws Differ" (lines 42-92); "How beliefs are kept separate" (105-122) -> D03 "The Belief States and Their Separation" (93-126, delete: repeats).
- **3.2 Estimation of the Belief VAR** (123-161): 2.3 -> 0.7. Keep: the adoption rule in three sentences and the numbers "ten of 22 coefficients estimated". Leaves: `\input{tables/gen_belief_core_estimates}` (136; the 22-row table) -> D03 "Estimation of the Belief VAR" (D03 lines 127-150); paragraphs 138-149 (which coefficients are kept, which are rejected by the data) -> the same D03 subsection; the paragraph on the perceived versus actual policy rule (150-160) -> D03 "The Perceived and Actual Cash-rate Rules" (151-195; delete: repeats once the 0.72/1.02 numbers are checked). Keep one small table: the **ten estimated coefficients** only, built by selecting rows at the `\input` site is not allowed (generated), so instead keep the 22-row table in D03 and put a four-line prose summary in the body.
- **3.3 Impulse Responses of the Belief VAR** (162-199): 0.9 -> 0.5. Keep `fig:rw_core_irf_rate` (179). `fig:rw_core_irf_world` (194) moves to D03 after "Where the Perceived Laws Differ"; sentence about the demand channel stays.
- **3.4 From Beliefs to PAC Expectations** (200-347): 2.0 -> 1.5. Keep: "The PAC equation" (209-232, one equation), a two-sentence "Targets" paragraph. Leaves: `tab:dd_expectations_hosts` (247-298, composite targets and GN table; overlaps `tab:dd_overview_hosts`) -> D03 "Targets, Adjustment Speeds and Expectation Weights" (196); "Expectation weights and growth neutrality" (299-307) -> D03 (284-343, delete: repeats); "Present values in financial markets" (308-339, equation 313) -> D03 "The Financial Present Values" (345-387); "Expected inflation and expected income" (340-347) -> same.
- **3.5 Three Expectation Regimes** (348-470): 2.0 -> 1.3. Keep `tab:dd_expectations_regimes` (356-387, the regime table), and one paragraph each for R0, MCE, HY with no more than one equation (the MCE one-lead recursion, line 399; the HY equation 444 goes). Leaves: the order-m remarks and the growth-neutrality derivation in "The model-consistent regime" (396-439) -> D03 "The Model-consistent Recursion" (388-453, delete: repeats); "Reporting results in the forward-looking regimes" (458-470) -> 7.5 (it is the R9-P rule and is already stated there; delete: repeats 7.5 and 8.1).

### Section 4 Supply: 9.1 -> 5.5

The section is a list of equations by industry; the target keeps the production function, potential output, the gaps and the balanced-growth statement, because the PAC equations refer to them.

- **4 opening** (W04 19-44): 0.5 -> 0.3.
- **4.1 The Industry Structure** (45-116): 1.6 -> 0.8. Keep `gen_supply_partition` (75) and three sentences. Leaves: "Mining", "The non-mining market sector", "The other industries" (80-100) -> delete: repeats 2.1 and 4.2; equation (101) stays only if 4.2 does not restate it.
- **4.2 Technology, Factor Demands and Capital** (117-281): 2.2 -> 1.3. Keep "The production function" (121-149), "Factor demands" (150-159), "Capital stocks" equation (164). Leaves: "Mining output" (201-224), "Ownership of dwellings and agriculture" (225-242), "The non-market sector" (243-254), "The non-mining market sector" (255-281) -> D04 "Capital Stocks and Mining Capacity" (131-152) and "The Non-mining Market Sector's Potential" (153-198); body keeps a one-line description of each and the labels.
- **4.3 Trend Labour Input** (282-338): 0.8 -> 0.5. Keep the trend labour equation (290) and one sentence on the NAIRU. Leaves: "The NAIRU" (301-320), "Employment by industry" (321-338) -> D04 "The NAIRU and the Labour Trends" (199-265).
- **4.4 Potential Output, Gaps and Aggregation** (339-461): 2.0 -> 1.3. Keep "The output gap" (343-375, `fig_rw_supply_gap` at 376), "The unemployment gap" (421-436). Leaves: "Two measures of demand pressure" (378-420) -> D04 "The Non-mining Market Sector's Potential" ("The share weight", 192-198; delete: repeats once checked); "Aggregation" (437-461) -> D04 "Expenditure GDP, the Exogenous Demand Levels and Inventories" (266-328).
- **4.5 Long-run Output and the Balanced-growth Path** (462-504): 0.7 -> 0.5. Keep equation (468) and conclusion; trim derivation sentences to D04 "Normalisation of the Production Function" (75-130).
- **4.6 The Supply Coefficients** (505-528): 1.3 -> 0.8. Keep the paragraph (which coefficients are calibrated and why: one place). `\input{tables/gen_supply_params}` (523) -> D04 "Notation, Units and Historical Series" (8-74); body keeps a three-line summary of calibrated and estimated counts.

### Section 5 The PAC equations: 20.1 -> 12.9

Each PAC subsection keeps: Target (equation, two to four sentences), Short-run equation (equation, two to four sentences), `Estimates` (the coefficient table `gen_est_*` and one sentence on the calibrated/estimated status), two sentences of contributions, and nothing else. The nine contributions figures leave the body for D05a/D05b/D06a as new subsections "Dynamic Contributions" (labels `fig:rw_contrib_pq, _l, _c, _ib, _ibm, _ih, _w, _x, _m` kept). Net saving of this single move is about 5.7 pages.

- **5 opening** (W05a 1-35): 0.3 -> 0.3.
- **5.1 Non-mining VA Price** (W05a 36-194): 2.9 -> 1.8. Leaves: "Estimates" paragraph's diagnostic-simulation sentences ("In a diagnostic simulation at the Australian estimate ... about 10 per cent deeper ...", lines 148-158) -> D07 "Sensitivity to Calibrated Coefficients" (D07 248-311; this is also the home for fix 5, so the numbers are not lost); the sentences on beta_y and on the rer/user-cost coefficients "carried over" (160-166) -> D05a "The calibrated speed and the other coefficients" (121-159; delete: repeats); "Contributions over history" (167-186) -> two sentences, figure (180-186) -> D05a new "Dynamic contributions"; "Caveats" (188-194) -> D08 "Prices" (85-95; delete: repeats; the interpolated-data point stays as one clause in the Estimates sentence).
- **5.2 Market Hours** (195-326): 2.8 -> 1.8. Leaves: parts of "Target" (209-249) on trend hours and perceived population -> D05a "Trend market hours" (204), "Perceived population growth" (219); "Estimates" detail (279-296) to D05a "The calibrated speed and momentum lag" (224-242); contributions paragraph and figure (297-316) as above; "Caveats" (317-326) -> D08 "Labour market" (72-84).
- **5.3 Household Consumption** (327-511): 4.3 -> 2.7. Leaves: lines 348-437 ("Target", 90 lines) cut to the target equation plus one paragraph per component (permanent income, wealth, real rate); the description of the household account, the wealth propensities, the trading gain and the income-tax gap -> D05a "The household account", "The wealth propensities", "Household potential income and the trading gain", "The income ratio and the income-tax gap" (309-462; delete: repeats once checked); estimation detail (466-485) -> D05a "The calibrated speed" (504-518); contributions (486-505) as above; "Caveats" (506-511) -> D08 "Households" (59-71).
- **5.4 Non-mining Business Investment** (W05b 13-231): 4.1 -> 2.6. Leaves: "The User Cost of Capital" (102-140) cut to the equation and three sentences, the rest -> D05b "The Coefficients of the User Cost", "The Relative Price of Capital Goods", "The User Cost in the Belief VAR", "The User-cost Gap on the Baseline" (71-151; delete: repeats); "Estimates" prose (176-193) to D05b "Estimation" (152-212); "What Drove Non-mining Investment" (194-216) -> two sentences, figure to D05b; "Caveats" (217-231) -> D08 "Investment" (52-58).
- **5.5 Mining Investment** (232-351): 2.5 -> 1.6. Leaves: "The Long-run Target" (250-266) keep, short; "Estimates" (302-319) -> D05b "The Adjustment Speed" (377-391); "What Drove Mining Investment" (320-340), figure (333) -> D05b "Mining Investment on the Baseline" (392-405); "Caveats" (341-351) -> D08.
- **5.6 Dwelling Investment** (352-501): 3.2 -> 2.1. Leaves: "House Prices" (406-427) cut to the equation and two sentences, the rest -> D05b "House Prices" (460-498; delete: repeats); "Estimates" (452-470) -> D05b "Estimation" (514-567); "What Drove Dwelling Investment" (471-493) as above; "Caveats" (494-501) -> D08.

### Section 6 The other equations: 21.0 -> 13.1

- **6 opening** (W06a 1-9): 0.1 -> 0.1.
- **6.1 Wages and the Rest of the Labour Market** (W06a 10-137): 3.7 -> 2.4. Leaves: "Employment outside the market sector" (20-45) and "Unemployment and participation" (46-64) cut to two sentences each; detail -> D06a (11-71, delete: repeats); "Estimates" (107-118) keep table `gen_est_wages` (117); "Contributions to wage growth" (119-136), figure `fig:rw_contrib_w` (129) -> D06a new "Dynamic contributions".
- **6.2 External Trade and Commodity Prices** (138-340): 5.4 -> 3.2. Keep: export and import equations in short form, tables `gen_est_exports` (234) and `gen_est_imports` (296) and the commodity-price paragraph (313-340) at about 0.4 page. Leaves: "Exports" (152-250, 100 lines) cut to 60: long-run relation detail and farm/resource exports -> D06a "Non-resource exports: the long-run relation", "...adjustment coefficients", "Farm and resource exports" (152-211); "Imports" (251-312) cut to 40: the demand-index and step-in-target detail -> D06a (212-263); figures `fig:rw_contrib_x` (243), `fig:rw_contrib_m` (305) -> D06a.
- **6.3 The Deflator Chain and Consumer Prices** (341-545): 3.6 -> 2.0. Keep "The common form" (357-380) and `tab:dd_prices_deflators` (381-417). Leaves: "Import prices and pass-through at the border" (418-434), "Export, investment and mining deflators" (435-447), "The government deflator" (448-459) -> D06a "Import and export deflators", "Investment deflators", "The mining value-added deflator", "The government deflator" (316-390; delete: repeats once numbers checked); "The consumption deflator" (460-489) and "Headline CPI" (490-517) cut to the equation and three sentences each; "Pass-through to consumer prices" (518-545) cut to two sentences.
- **6.4 The Financial Block** (W06b 5-329): 4.9 -> 3.2.
  - **6.4.1 Policy Rule** (23-103): 1.1 -> 0.7. Keep rule equation and the smoothing statement (calibrated 0.92, estimate disclosed). Leaves: coefficient and timing discussion -> D06b "The Policy Rule" (54-155; delete: repeats).
  - **6.4.2 Term Structure** (104-168): 1.0 -> 0.7. Keep ten-year yield; "Bank and equity rates" (141-159) and "United States rates" (160-168) -> D06b (156-226).
  - **6.4.3 Exchange Rate** (169-329): 2.5 -> 1.8. Keep the gap, equilibrium rate and nominal rate equations (three equations, short paragraphs; this is the structure the motivation rewrite of fix 3 points at). Leaves: coefficient discussion on the trade term and mining-trend weight (about 249-311) -> D06b "The coefficient on the trade term", "The weight on the mining trend" (284-322; delete: repeats).
- **6.5 Fiscal Policy** (330-442): 2.4 -> 1.4. 6.5.1 and 6.5.2 (340-390) cut to two sentences each (detail -> D06b 353-437); 6.5.3 "Taxes, Transfers and the Debt Rule" (391-442) 1.8 -> 0.9: keep the debt rule equation and the tax-rate sentence; the rest -> D06b "Tax rates and the cyclical response", "Resource revenue and household transfers", "Other sector balances" (475-527).
- **6.6 Accounting Framework** (443-497): 0.7 -> 0.4. "The current account" and "Net foreign assets" cut to one paragraph; -> D06b "The Income Accounts and the External Balance" (528-635).
- **6.7 Trends and Exogenous Processes** (498-545): 0.8 -> 0.4. -> D06b "Trends and Exogenous Processes" (636-674; delete: repeats).

### Section 7 Properties: 22.4 -> 14.3

- **7 opening** (W07 13-37): 0.5 -> 0.4.
- **7.1 Monetary Policy** (38-163): 2.6 -> 2.2. Keep `fig_dd_irf_one_monetary` (64) and table `tab:properties_dd_monetary` (102-163). Leaves: prose on regime-by-regime peaks beyond one paragraph -> D07 "The Monetary Policy Experiment" (10-36; delete: repeats once checked).
- **7.2 Other Shocks** (164-402): 9.0 -> 4.1.
  - Opening (164-181): 0.2 -> 0.2.
  - 7.2.1 Exchange Rate (182-220): 1.3 -> 0.7. Keep figure (189). Open-economy responses are **not** changed (fix 3 scope); only prose that restates each of the 20 numbers goes to D07 "Responses That Differ in Sign" (82-92).
  - 7.2.2 Commodity Prices (221-268): 1.6 -> 0.8. Keep figure (229).
  - 7.2.3 World Demand (269-289): 1.0 -> 0.5. Keep figure (277), cut to a half page.
  - 7.2.4 Government Consumption (290-329): 1.3 -> 0.8. Keep figure (300).
  - 7.2.5 Cost-push Shock (330-355): 0.5 -> 0.3; figure (338) stays (small) or goes to D07 if page tight.
  - 7.2.6 Term Premium (356-377): 1.2 -> 0.3: text two sentences; figure `fig_dd_irf_one_term_prem` (365) -> D07 "Peak Responses to the Policy Rate, Government Consumption and Term Premium Shocks" (37-81).
  - 7.2.7 Labour Efficiency (378-402): 1.9 -> 0.5: text two sentences; figure `fig_dd_irf_one_tfp` (386) -> D07 "Further Shocks" (212-247).
- **7.3 Comparison with Other Models** (403-637): 8.0 -> 5.4.
  - 7.3.1 Comparator Ranges (411-432): 0.4 -> 0.3. Keep `tab:s11:auspac_three_regime` (431, generated). Sources of each range -> D07 "The Comparator Ranges and Their Sources" (93-130).
  - 7.3.2 Australian Model Suite (433-483): 0.5 -> 0.4. Keep table `tab:properties_dd_australia` (443).
  - 7.3.3 MARTIN (484-567): 4.1 -> 3.0. Keep monetary-policy figures `fig:rw_martin_mp_agg` (507), `_mp_comp` (521), and `fig:rw_martin_fx` (535) with a short paragraph each (501-546). Leaves: `fig:rw_martin_hpfix` (547) and `fig:rw_martin_hpflex` (560) and their paragraph (543-567) shortened to three sentences -> D07 "The Euro-area Comparison" is the wrong home; use a new D07 subsection "MARTIN: House-price Shocks" (new).
  - 7.3.4 Euro-area PAC Family (568-580): 1.2 -> 0.5. Keep one paragraph; detail -> D07 "The Euro-area Comparison" (400-494; delete: repeats).
  - 7.3.5 Key Parameters and Elasticities (581-637): 1.7 -> 1.1. Keep table `tab:rw_elasticities` (595-637) trimmed; paragraph (581-594) two sentences.
- **7.4 Long-run Properties** (638-758): 1.4 -> 1.5 (hold: the long-run table `tab:properties_dd_lr`, 703-758, stays). 7.4.1 convergence (643-686, figure 659) 0.4 -> 0.4; 7.4.2 neutrality (687-758) 1.0 -> 1.1 (room for fix 4's unemployment-fall explanation next to the baseline figure: allowed +0.3 from the reserve). Leaves: detail on the 55 failing tests -> D07 "Long-run Neutrality Tests" (139-211; already there).
- **7.5 Scenarios and Optimal Control** (759-823): 1.0 -> 0.7. Fix the broken sentence at lines 780-783 (the text "no uncertainty bands are computed." is followed, after lines 781-782, by "start and fully credible, ..." which lost its subject; restore a sentence such as "In the forward-looking regimes a path can be announced at the start and fully credible, which is the default ..." after verifying against `D07 495-568`, where the same paragraph exists). Leaves: the loss function equation (line about 797-803) and parameter list -> D07 "The Baseline, Scenarios and Optimal Control" (495-568; delete: repeats); keep one sentence on the example results.

### Section 8 Conclusion: 3.8 -> 2.6

Section 8.1 becomes the **single home for caveats** (fix 2), so it must stay about 1.5 pages, as a numbered list of limits, each with a pointer to its D08 paragraph.

- **8 opening and four results** (W08 6-41): 0.6 -> 0.5. Results 3 and 4 (commodity prices, industry structure) are restated in the fix-3 reframe; keep each as one sentence.
- **8.1 Uses and Limitations** (42-168): 1.9 -> 1.5. Keep "Calibrated and imposed" (70-84; the one list of calibrated coefficients that the robustness table of fix 5 hangs on), "Responses outside the range" (85-99), "Forecast accuracy" (100-108), "Long-run properties that hold approximately" (109-123). Leaves: "Responses we have not decomposed" (124-136) -> D08 "The model-consistent regime" (147-163; keep one clause); "Solution method and reproducibility" (137-151) and "Code and data availability" (152-168, 63 input files, byte-for-byte rebuild) -> D08 "Reproducibility" (164-174) with the sentence "no second machine has built the model" kept in body as one sentence in the Forecast/limits list.
- **8.2 Next Steps** (169-198): 1.3 -> 0.6. Cut the six directions to six one-line items; the discussion of each (TRYM/AUS-M trial, order-m PAC) -> D08.

## 3. Priorities check against the brief

- Estimation detail and coefficient provenance: rule 4, rule 5, and the Estimates paragraphs in 5.1-5.6, 6.1, 6.2, 6.4.
- "Contributions over history": all nine figures out, two sentences kept each (about 5.7 pages).
- Full belief-VAR listing and 22-row table: out of Section 3 to D03 (3.1, 3.2: about 3.4 pages).
- Comparator-by-comparator prose in Section 7: 7.3.1, 7.3.4, 7.3.5 (about 2.7 pages).
- Reproducibility in Section 8: to D08 (about 0.7 page).
- Kept: overview (Section 2), each equation's target and short-run equation, one coefficient table per PAC equation (`gen_est_pq/l/consumption/binv/mining/ih`), headline IRFs (7.1, 7.2.1-7.2.4), MARTIN comparison (7.3.3), long-run table (7.4.2).

## 4. Order of execution, and verification

Do the sections in this order, each as one editor pass followed by a build: **3, 4, 5, 6, 7, 8, 2, 1** (Section 2 and 1 last because they hold the pointer sentences that the other cuts create). Before each pass, the editor runs `git diff --stat` on the D files so that moved text is added to the appendix **before** it is removed from the body.

After each section: (a) `documentation/rdp/build.sh`, no undefined references or duplicate labels (`grep -c "undefined" main_rw.log`); (b) page span re-measured with the `pdftotext` heading scan used for this plan and written to `evidence/five_fixes/plan/pages_after_<section>.txt`; (c) numbers moved are checked identical by diff of the extracted numeric tokens of the removed block against the added block; (d) guard sweep (Checks G, I, P, TT, U, RDP-H, CONTRIB-FIGS; `Check PD` fires if the paper or class table is staged) because several guards read body sentences. Two checks to watch specifically: the contributions figures (CHECK CONTRIB-FIGS reads `contrib_manifest.txt` and the figure files, not the section they sit in, so moving them should not trip it; confirm) and the "Size" paragraph (untouched).

Total check at the end: body = pages from "1 Introduction" to the end of "8.2 Next Steps"; must be 60-70 after fixes 2-5 are in. Expected 64-65.

## 5. Risks

1. Some appendix paragraphs are less complete than the body paragraphs they would replace (the "delete: repeats" cases). Where the number diff shows a loss, the body paragraph moves instead of being deleted.
2. The D files grow by about 33 pages (appendix goes from 259 to about 290); this is intended.
3. Line numbers are as of 2026-12-08 and shift after any edit; the executor works from paragraph headings and labels, and uses the lines only to find the start.
4. Fix 4 and fix 5 both write into 7.4 and the calibrated-coefficients list; schedule them after Section 7 and Section 8 passes so the reserve is spent where measured.
