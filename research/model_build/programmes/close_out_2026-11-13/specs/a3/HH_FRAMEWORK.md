<!-- model-sha1: 78f8eede4933cb42e362f067d3f4b17c3f9f7566 | repo-head: 0f8cc97 | flags:  | written: 2026-11-19 -->
# The household consumption / income / net-lending framework: a design review

Asked by the principal on 2026-11-19: "let's spend some more time on the design of the consumption/income framework. make sure it is all
adding up, proper net lending accounting, make sure we aren't imposing any coefficients, calibrations without thinking hard about it".
The principal's design principle, the same day: consumption on NON-PROPERTY income plus wealth (the Muellbauer form); interest paid and
received change household net lending and so next period's wealth; nominal interest is not real income.

A REVIEW AND A PROPOSAL. Nothing is built. Three inventories sit beside this note in `evidence/a3/hh/`: `INVENTORY_MODEL.md` (every
equation and about 130 parameters of the block, each classed and sourced), `INVENTORY_DATA.md` (ABS 5206 Table 20 and 5232 as an account,
script `tools/a3/hh_account_data.py`), and the reference-model read summarised in section 3. The model inventory was read from the working
tree while battery FQL1 ran (row FQ's seven joint lines are not in this block).

## 1. What the model does now [stated unless tagged]

**The target.** `AU_HH_TARGET` = a constant + log household potential income (unit weight, imposed) + a present value of the income
ratio (0.57 on last quarter's ratio, 0.43 on a slow average, discount 0.95) + a real-rate term (-0.0115 per %/q) + 0.1 x the wealth gap.
The income ratio is `AU_YH_DIS_REP`: after-tax labour income, transfers, property income RECEIVABLE and the dwelling surplus, over household
potential. So the form is FR-BDF's (total disposable income, unit coefficient) with a wealth term added.

**Three income measures that do not agree** (`INVENTORY_MODEL.md` Part 3 iv):
- `AU_YH_INC_AGG` and `AU_YH_DIS_REP` use the weights 0.896 / 0.154 / 0.132 NORMALISED to sum to one (0.758 / 0.130 / 0.112), the
  dwelling leg at 0.101.
- `AU_S_H_GAP`, the saving gap, uses the same weights RAW (sum 1.182; 1.315 with the dwelling leg at 0.133) against a consumption share
  of 0.826. The income gaps are after-tax log gaps, so their weights should sum to one: a uniform 1 % rise in every income and in
  consumption moves the saving flow by 1.315 - 0.826 = 0.49 % of income where the identity gives 1 - 0.826 = 0.17 %. The saving gap
  over-reads income by a factor of about 2.8 on a balanced move. [stated equation; the reading is mine]
- Interest paid, dwelling investment and every outlay other than consumption are in none of the three.

**Two household balances that do not talk.** `AU_S_H_GAP` -> `AU_FWSTOCK_GAP` -> `AU_WEALTH_GAP` -> the target (the chain above). And
`AU_B_H` (:3140, the flow-of-funds block: 0.55 x the consumption gap's change, 0.06 x dwelling investment growth, a rate term) ->
`AU_W_H_GAP`, and the rest-of-world balance as the residual of the four sectors. `AU_B_H` reads no income or saving object and neither
chain reads the other. Net lending in the accounting sense (saving less capital formation plus capital transfers) is in neither.

**The wealth stock is not an accumulation identity.** `AU_FWSTOCK_GAP` = 0.95 x itself + 0.0625 x the saving gap + 0.1 x the output gap +
two revaluation terms. The 5 % decay is "stationarity + BK safety", the output-gap term is "procyclical", the flow weight is 1/16 from
"financial wealth about 16 times quarterly GDP": three ported numbers, none an estimate or a stated data ratio. Dwelling investment is not
subtracted, so what cumulates is saving, not net lending.

**A debt block nothing reads.** `AU_DSR_GAP` and `AU_DEP_INC_GAP` are read only by the consumption host, at coefficients 0 (row CF0).
`AU_DY_BAR_GAP`, `AU_BLR_HAT`, `AU_MAPI_HAT`, `AU_MAPU_HAT` are read by no equation. `AU_D2Y_GAP` follows housing turnover at a calibrated
0.1 ("unestimable") and reaches the wealth gap at -0.2016. `AU_TGAIN` is computed and multiplied by zero.

**How much of the block is estimated.** On the consumption host and target ONE coefficient is an estimate in a block: the target's
constant. The rest: error-correction speed 0.12 (calibrated, R223, AU range 0.04 to 0.14), own lag 0.01 (a clamp), output gap 0.08
(calibrated, R380; IV 0.165, t 1.28), labour-income change 0.18 (ported from FR-BDF's update), transfers 0.031 (derived from it), the
real-rate term (ported), wealth 0.1 (t 0.74), the debt-service and deposit legs 0 (row CF0), unit income elasticity (imposed, theory),
the permanent-income discount 0.95 (calibrated). The register's own summary (disclosure 38): the short-run legs "were re-estimated ...
and none is identified on Australian data". Stale tags found on the way are listed in section 6.

## 2. What the data say (`INVENTORY_DATA.md`)

- **The ABS income account closes** to $1-2m in every quarter since 1959Q3: a complete account can be carried exactly.
- **The weights are 1959-2026 means.** Labour (compensation of employees + gross mixed income) 0.896, secondary income 0.154, property
  income receivable 0.132, consumption 0.826. The latest eight quarters: 0.883, 0.166, 0.180, 0.839. "Transfers" is ALL secondary income
  receivable; social assistance alone is 0.10.
- **Property income receivable is 18 % of disposable income, and more than half of it is imputed:** interest 5.1 %, dividends 3.0 %,
  imputed interest 9.8 % (apparently superannuation fund earnings attributed to households [inferred]). In the model the whole 18 % moves
  one for one with distributed profits and enters the consumption target as income.
- **Net interest paid** is 3.7 % of disposable income (payable 9.1, of which dwellings 7.4; receivable 5.5); range 0.6 % (1993) to 7.8 % (2008).
- **Stocks:** loans 7.1 times quarterly disposable income, currency and deposits 4.35, net worth 41. The model's 5.91 is a regression
  slope, not a ratio; its 3.19 is the 2009-2019 mean.
- **Net lending:** capital account 3.3 % of income, financial account 6.9 %, the gap is errors and omissions. Household gross fixed capital
  formation is NOT in the repo's files (needed: ABS 5206 household capital account).
- **What moves wealth:** of the average quarterly rise in financial net worth since 2006 (16.8 % of quarterly income), revaluation is 10.0,
  errors and omissions 4.0, net lending 2.7.

## 3. What the reference models and the Australian literature do

| | FR-BDF | ECB-BASE / ECB-MC | Williams (2010), Muellbauer form, Australia |
|---|---|---|---|
| Income in the target | total disposable, unit coefficient imposed (eq. 59, p. 54) | permanent labour, transfer, property: 0.545 / 0.271 / 0.107, estimated, summing to one with wealth (eq. 5, Table D.1) | NON-PROPERTY disposable income, because property income "is distorted by inflation" |
| Wealth in the target | none (insignificant on French data) | housing + net financial, 0.078 | three parts: net liquid assets 0.20, illiquid financial 0.01 (imposed), housing 0.06 |
| Interest paid | netted in one return on net wealth | netted into property income; no debt stock | not in income; debt is inside net liquid assets |
| Net lending -> wealth | dW = net lending (eq. 120) | NFW = NFW(-1) x revaluation + (Y - C - IH) (eqs 60-62; MC code pp. 79-80) | stocks from data |
| Direct cash-flow term | none | none | tested, dropped as contradictory (as row CF0 found here) |
| Inflation correction | none | none | the reason for the income definition |

RBA's MARTIN (read second-hand): consumption on total disposable income and net wealth, coefficients summing to one, plus the real cash
rate; wealth follows asset prices and credit, not accumulated saving. [unverified at source]

Two facts to hold together. (a) None of the three reference models does what the principal proposes; the standing instruction of
2026-11-15 ("targets follow the reference models") therefore does not settle this block, and the references disagree among themselves.
(b) The one specification of this family shown to be ESTIMABLE on Australian data is the Muellbauer form (Williams: speed 0.23 a quarter,
significant wealth terms), while this model's present form has one estimated coefficient. The identification failure may be the
specification, not the data. [inferred; section 5 tests it]

## 4. Why the choice matters for the model's properties [inferred, arithmetic]

- **The cash-flow channel.** Net nominal debt is about 2.8 times quarterly income. A sustained 1 pp rise in rates drains 0.7 % of annual
  income a year from net liquid assets. At a propensity of 0.1 to 0.2 on net liquid assets (Williams; Muellbauer's cross-country range)
  consumption is 0.07 to 0.14 % lower after one year and falling further until lower consumption restores saving. In today's wiring the
  same shock moves consumption 0.04 % in the long run.
- **[REFUTED by the options sweep of 2026-11-19, `evidence/a3/hh/options/OPTIONS_TABLE.txt`: with property income and the dwelling surplus out of the target's income the commodity arm's consumption is unchanged in R0 (+0.889) and higher in MCE (+0.801 against +0.755). The route is not property income.]** The commodity arm, as first inferred: consumption after a 10 % commodity rise is +0.89 / +0.75 / +0.82 %, over the plausibility bar (D2' NOT MET,
  accepted under R442). Its route is residents' mining income entering property income, 11 % of the target's income, at unit elasticity.
  In the Muellbauer form profits reach households as dividends (3 % of income) and as equity and superannuation wealth, at a propensity of
  a few cents. This is the same design question, not a separate one.
- **Inflation.** With property income out of the income measure, a rise in nominal rates that only compensates for inflation is not read
  as income.

## 5. Proposal: decide the form on Australian estimates, in three stages

**Stage 1, the account (no behaviour, no model change).** One household account on history, line for line with ABS 5206 Table 20 and
5232: non-property income; property income split into dividends, interest received, interest paid, imputed; the dwelling surplus;
disposable income; consumption; saving; capital formation; net lending; and the balance sheet in the three Muellbauer parts (net liquid
assets = deposits less debt; illiquid financial assets; housing) with revaluation as the stated residual. Identities asserted to the
dollar. Needs the household capital account added to `data/abs_rba/`. Common to every option below.

**Stage 2, the estimates (outside the model, Tier 0).** On that account, the same sample and the same COVID treatment, estimate three
candidate consumption functions and report every coefficient with its standard error, stability over sub-samples, and a test against the
anchor it would replace: (i) the present form (total disposable income + one wealth gap); (ii) the ECB form (three incomes + total wealth,
summing to one); (iii) the Muellbauer form (non-property income + three wealth parts + the real rate). Variants to settle by test, not
by assumption: compulsory superannuation contributions in or out of non-property income (they are in compensation of employees but go
straight to illiquid assets); a credit-conditions shift on the housing propensity (Williams) or none; the permanent-income horizon.

**Stage 3, the build (only after a ruling on stage 2).** The chosen target in the PAC machinery; ONE net-lending identity that both
cumulates into household wealth and is the household leg of the sector balances (replacing `AU_S_H_GAP` and `AU_B_H`); stocks as
accumulation identities with revaluation; the unread debt block removed or put to work. Dev tier, the forward walls (the consumption host
of W3e has been near its bar), then a battery.

**What would stay imposed, to be argued one by one at stage 3:** the unit long-run income elasticity (homogeneity; every model here imposes
it); the discount in permanent income; anything stage 2 shows the data cannot identify, each with its test printed.

## 6. Housekeeping found by the inventory (facts; not fixed)

- `consumption_block_report.txt` prints `b3_c`, `au_c_w`, `rho_yh_aux` and five others under "PORTED" though their values are overrides.
- `fiscal_block_report.txt` tags six wealth loadings "<- production" though they are overrides; the ABS 5232 wealth shares 0.6887 /
  0.5129 / 0.2016 are typed, no line computes them.
- DISCLOSURES line 38 quotes the wealth loading as 0.1193; the model has 0.1 (line 50 is right). Line 11 says household income carries
  the import mirror of the trading gain; that term is multiplied by zero.
- `auspac_structure_pin.txt:180` lists `au_c_tg` as an expected zero; it is 1.
- `rho_yh_aux` 0.9636 and two zeros are typed in `auspac/auspac_income_rho_lookup.m` as estimates; no block runs the regression. [unverified]
