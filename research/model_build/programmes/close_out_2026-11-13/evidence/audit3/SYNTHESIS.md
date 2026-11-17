# Audit 3: the other blocks, read for this week's defect classes and against the reference models (2026-11-17)

<!-- model-sha1: 76ed80cb5fc7d0199f22db172600a4cbe6a87a76 | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Asked for by the principal on 2026-11-17: "do another audit of the other blocks of the model to see if anything else looks off. im
particularly interested in other equations that might have the same issues as you have uncovered in the last few days and/or equations
that have very diffrerent target variables structures/PAC structure compared to ECB/FRBDF, as well as anything else that looks off".

Five read-only reviewers (no MATLAB; the model is the light record IHKL1, joint 76ed80cb5fc7). Their reports, as received:
`A1_consumption_and_labour.md`, `A2_investment_and_prices.md`, `B_stocks_and_level_memory.md`, `C_trade_fx_financial.md`,
`D_fiscal_supply_accounts.md`. The main session spot-checked the equations and parameter values behind items 1 to 9 below against
the joint [stated]; the sizes are the reviewers' arithmetic [inferred], not model runs. Nothing here has been tested in the model.

## Ranked, across the five reports

| # | Finding | Class | Block | Size (reviewer's arithmetic) | Known? | First test |
|---|---|---|---|---|---|---|
| 1 | The non-mining "output gap" state `AU_YHAT_NM` is a filter of demand GROWTH with persistence 0.3 (ported): it forgets a level gap in about two quarters. It is the only activity term in the business-investment target, part of the dwelling one, and is read by the backward regimes' expectations of every PAC block. | level memory (the housing-scarcity defect) | supply / investment | business investment has no lasting level relation to output | symptom only (§1.-1001; R355 filed a re-specification) | Tier D: a level gap in the two companion laws |
| 2 | Non-mining business capital does not rebuild: a flow target on trend labour, the stock term wired at zero. | stock-flow (the dwelling defect) | investment | -0.11 % at year 25 after +100 bp; potential lowered for a decade | R248 dropped the term on a wrong-signed estimate (on a gap that mixes in the user cost); FR-BDF and ECB-BASE have no stock term, but their targets scale on ACTUAL output | data: the pure stock gap, as for dwellings; then Tier D |
| 3 | The business-investment target scales on trend labour, which carries no capital; FR-BDF and ECB-BASE scale on actual value added. | target structure | investment | long-run capital response to the user cost 0.54, against 0.83 on capital-inclusive output | actual output was tested and broke wall W3e (disclosure 42); the 35 % shortfall is new | Tier D: capital-inclusive market potential in deviation form |
| 4 | Only non-resource exports (41 % of volume) read the exchange rate; resource and farm exports follow output with no price term. The non-resource target has no market-share trend (every reference has one) and its speed is unstable (0.016 to 0.05). | target structure; a speed on a ported target | trade | total exports -0.14 % per 1 % appreciation at two years, against -0.5 to -0.6 in FR-BDF | sizes disclosed (line 69); the decomposition and the missing trend are new | re-fit the target with a free elasticity and a trend |
| 5 | The debt stabiliser carries a debt-LEVEL term the references do not: transfers are clawed back about 2.6 times as hard as under FR-BDF's rule, on a complex root (period 49 quarters). All ported. | target structure | fiscal | after +1 % of GDP spending: transfers -0.54 to -0.72 pp against FR-BDF's -0.27; likely part of consumption falling after government spending | line 74 says only "about half within two years" | Tier D: the debt-level loading at 0.05 |
| 6 | The price target's capital-deepening term uses WHOLE-economy capital (dwellings 39 %, mining and farm 16 %) at coefficient 1; FR-BDF's reads market capital at 1/sigma. | target structure | prices | +1 % of total capital in dwellings or mining lowers the market price target 0.35 %; matters more now that the dwelling stock moves | form disclosed (lines 60, 72); the capital object and coefficient are not | Tier D: market capital over sigma |
| 7 | Consumption's short-run legs read gaps whose TREND steps: after a +1 % population rise consumption falls 0.27 % at Q2 in R0 and HY and rises in MCE. | anything else | consumption | sign difference between regimes on labour-supply arms | no | Tier D: the legs on actual growth less trend growth |
| 8 | Government investment's law has complex roots (0.9 +- 0.2i): an impulse overshoots threefold and undershoots by 31 %. The same pair was removed from government consumption earlier (§1.-587). | anything else | fiscal | probably the government-investment sign cells of recent landings | no | Tier D: the own-lag at zero |
| 9 | The real wage has no live reader: labour demand has no real-wage term (FR-BDF 0.53, ECB-BASE 1). The three zeros are disclosed, but no standard shock moves the wage, so nothing shows it. | target structure | labour | a wage rise lowers no hiring | zeros disclosed (60, 67, 68); the missing wage arm is new | an extra arm on the wage residual |
| 10 | Public capital's only effect is to raise the government-consumption target; sustained public investment induces consumption spending and no supply. | accounting | fiscal / supply | +1 % of GDP public investment: +0.54 % of GDP induced consumption spending | no | a sustained public-investment scenario |
| 11 | R0's UIP present value carries the US output gap through a unit bridge the live US rule dropped (row RV2.2): a US shock moves the A$ about a quarter as much in R0 as in the forward regimes. | unit bridge | exchange rate | +0.075 % against +0.29 % per 1 % US gap | no; no probe shocks the US gap | Tier D R0 against MCE on the US gap |
| 12 | Loadings kept at ported impact values while the speed beside them was re-estimated: the US-gap term in non-resource exports (long run 7.5 times larger), the debt-service and deposit terms in consumption, GST pass-through (long run 0.86). | loading against speed (the house-price defect) | trade / consumption / prices | each small | no | include each in its block's regression |
| 13 | Row DW's first form left the stabiliser's transfers and the tax leg outside the new scaling. | accounting | household income | 4 to 11 % slips | FIXED before landing | n/a |

Also noted, small or reporting-only: the housing-wealth leg nets household income, so a permanent income rise lowers the consumption
target 0.07 %; household debt is not a stock; the growth-neutrality constants (known, CO6); the wage Phillips slope below the
references (known); the import deflator's impact pass-through above its long run; public investment priced at the consumption
deflator; mining capital returns on a slow cycle; the unread sector financial accounts; four provenance labels that disagree.

## Checked and found sound (by the reviewers)

Mining capital and capacity; the fiscal stock; inventories and farm stocks; every price level has a level correction; the unit bridges
outside item 11; the exchange rate's response to the policy rate (inside FR-BDF's range, so it is not why exports are small); import
elasticities; the consumption target's form and rate loading (FR-BDF's); the wage law's form (FR-BDF's); gross mixed income (inside
the labour leg, ECB-BASE's convention).

## Where two reviewers disagree

Item 2. One reviewer ranks it first (the dwelling defect exactly); the other calls it not a defect against the references, which
have no stock term either. Both are right about the facts: the stock does not rebuild, and FR-BDF and ECB-BASE get their stock-flow
consistency from a target on ACTUAL output (item 3), which AUSPAC tested and could not carry past wall W3e. Items 1 to 3 are one
question: what ties business investment to the level of output and capital.
