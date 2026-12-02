# AUSPAC: A Multi-Industry Semi-Structural Model of the Australian Economy

RDP 2026-XX (abridged)

## Abstract

We document AUSPAC, a quarterly semi-structural model of the Australian
economy in the FR-BDF and ECB-MC tradition. Six
polynomial-adjustment-cost equations, estimated or calibrated block by
block on Australian data, with most adjustment speeds calibrated, sit on
a five-way industry partition that separates mining, non-mining market
output, non-market services, dwellings and agriculture, and are solved
under backward, hybrid and fully model-consistent expectations. A 100
basis-point tightening lowers GDP by 0.31 to 0.34 per cent at its
trough, inside the range of comparable models, and year-ended inflation
by 0.20 to 0.25 percentage points, more than that range. The real
exchange rate adjusts toward the discounted expected real-interest
differential around an equilibrium that follows the commodity-price
trend. A permanent 10 per cent rise in commodity prices therefore
appreciates it by about 4 per cent and raises GDP by about half a per
cent in the long run, both more than comparable models.

**JEL Classification:** C51, C53, E17, E32, E37, E52, F41, Q33\

**Keywords:** semi-structural model; polynomial adjustment costs;
industry disaggregation; model-consistent expectations; commodity
currency; monetary policy transmission; Australian economy

*Abridged version.* This version omits the appendix that reproduces the
block economics of the archived levels model and the generated glossary
of the model’s variables; both are in the full paper.

# Introduction

Australia is a small open commodity-exporting economy with structural
features that are not merely matters of degree but reshape the signs and
channels of macroeconomic transmission. Bulk resources sold at world
prices into a demand cycle dominated by China make up a large share of
its exports, and the real Australian dollar is one of the cleanest
“commodity currencies” among the major floating-rate economies. Mortgage
debt is large and predominantly variable-rate, so changes in the cash
rate pass quickly to household interest payments rather than only
through the slow capital-cost channel that dominates in economies with
fixed-rate mortgage markets. The mining sector that drives the terms of
trade is largely foreign-owned (about 70 per cent in the model’s
accounts) and import-heavy in its capital build-out, which makes it
near-insensitive to domestic interest rates. These properties are not
decorative. They alter the sign of the exchange-rate channel in a
commodity boom (an appreciation crowds out tradeables before it lifts
domestic demand), the relative weight of the cash-flow and the
cost-of-capital channels in monetary transmission, and the first-order
properties of terms-of-trade simulations when mining is treated as an
ordinary competitive industry. A model built for Australian policy
analysis has to carry that structure explicitly, and to carry it in a
form that is transparent enough to be interrogated and audited as the
data evolve.

This paper documents **AUSPAC**, a multi-industry semi-structural
macroeconometric model of the Australian economy built in the tradition
of FR-BDF and its European successors, ECB-BASE and ECB-MC . The design
is a system of long-run targets — cointegrating relationships imposed
from economic theory — and short-run Polynomial-Adjustment-Cost (PAC)
error-correction equations that govern the speed and shape of adjustment
toward those targets, closed by an explicit expectations layer whose
present values feed each forward-looking behavioural equation. Theory
targets are imposed, a coefficient is adopted from an Australian
estimate only when its $`t`$-statistic reaches 1.96, and otherwise the
feature reference’s value is carried and the Australian estimate is
printed against it as an anchor test; error-correction speeds that the
Australian data do not identify are calibrated, each disclosed with the
test against the value it replaces, and the growth-neutrality
corrections are minted by Dynare’s PAC machinery. Most block samples run
from the mid-1990s to 2026Q2, those of the PAC hosts from 1996Q2. The
model of record is simulated in levels from the data without a steady
state, and compiles to 570 endogenous variables (471 declared), 244
exogenous variables and 880 parameters.

## The FR-BDF/ECB-MC lineage and where AUSPAC departs

The PAC framework originates with , whose work at the Federal Reserve
Board also underpins the expectations and adjustment-cost treatment in
FRBUS , the US policy model from which the FR-BDF/ECB-MC family inherits
much of its semi-structural design. Tinsley derived polynomial
adjustment costs as a microfoundation for the AR-distributed-lag
dynamics common in large-scale macroeconometric models: an agent that
minimises a cost function penalising both the deviation from a long-run
target and the cost of adjustment solves for a decision rule that is an
error-correction equation whose lead terms are present values formed
over current beliefs about future states. FR-BDF applied this
architecture to the French economy and showed that a system of such PAC
equations — each with an estimated companion belief VAR supplying
present values — could match French national-accounts dynamics while
preserving the long-run accounting identities that give a model its
coherence as a policy tool. The subsequent update tightened the supply
block and revised the PAC specifications, and several of AUSPAC’s
equations follow its forms: the business-investment host, the
value-added price as a markup over trend unit labour cost, the demand
deflators and the exchange rate.

AUSPAC is a direct adaptation of this architecture. Four structural
choices from the FR-BDF/ECB-MC family carry over: composite targets made
of an $`I(1)`$ trend component and stationary gap components that are
zero on the balanced-growth path; PAC hosts whose growth-neutrality
correction is minted with their expectation terms, here by Dynare’s
native PAC machinery; the companion belief VAR as the default
expectations mechanism; and an error-correcting deflator system that
achieves permanent exchange-rate pass-through at the border while
preserving long-run monetary neutrality. The ECB-BASE paper and the
ECB-MC country blocks contribute the three-regime expectation
architecture
(Section <a href="#sec:intro_contributions" data-reference-type="ref"
data-reference="sec:intro_contributions">1.3</a>) and the form of the
consumption target, which reads households’ non-property income relative
to potential income and their balance-sheet stocks.

The departures from the reference models are all motivated by Australian
economic structure. First, the single-sector production block is
replaced by a five-way value-added disaggregation, because a model with
one aggregate supply block cannot get the signs right in commodity and
terms-of-trade simulations. Second, the equilibrium real exchange rate
follows the commodity-price trend, alongside a trade term in world
demand relative to home supply, while the cyclical gap adjusts toward
FR-BDF’s discounted real-interest differential and carries a
commodity-cycle leg, so that a permanent terms-of-trade gain leaves a
durable real appreciation and raises potential through mining capacity.
Third, the household block is substantially richer than the FR-BDF
residential investment equation: a household account carries three
balance-sheet stocks — liquid assets net of mortgage debt, on which
interest accrues at effective debt and deposit rates that follow the
market rates, illiquid financial assets revalued with equity prices and
the ten-year yield, and housing revalued with house prices — and the
house-price equilibrium capitalises a housing user cost and a stamp-duty
gap. Fourth, the policy rule responds to the unemployment gap rather
than the output gap, following the RBA practice documented in and .

Not every departure is an adaptation to local structure; on a small
number of margins the Australian model carries machinery its references
do not. Its inflation anchor is semi-endogenous, adapting to realised
CPI inflation around the target rather than being fixed, a richer
treatment than FR-BDF and comparable only to ECB-BASE’s filtered
attractor
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). The non-market sector
is demand-determined — its output equals the non-market content of final
demand — with a non-market potential, into whose growth public capital
enters at its cost share, that anchors government consumption on history
and on the no-shock path (in deviations from that path the anchor
follows aggregate potential), against FR-BDF’s statistical trend and
ECB-BASE’s absence of any public/private split
(Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>
and <a href="#sec:dd_fiscal_monetary_ig" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary_ig">10.1.2</a>). And
balanced-growth coherence and long-run neutrality are measured rather
than assumed: on the no-shock projection potential output and
expenditure GDP grow within 0.001 percentage point of the assumed drift
of 0.5537 per cent a quarter (in the balanced-path probe’s latest run,
on an earlier version of the model), permanent supply shocks are scored
on whether they scale GDP one for one at $`T=200`$, and each host’s
growth-neutrality correction is minted with its expectation, where the
references state these properties as assumptions
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). These are reported as structural
differences, not as evidence of superior fit; none of them has been
validated against an Australian moment the references were also fitted
to.

## Relation to the Australian model literature

Two families of models provide the most direct Australian comparators.

**MARTIN** is the RBA’s main full-system macroeconometric model. MARTIN
is an error-correction model with adaptive expectations and a similar
gap/ trend architecture; it carries a single aggregate output gap and no
industry disaggregation. The monetary impulse-response comparison in
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> shows that AUSPAC and MARTIN
agree on the sign and broad magnitude of monetary transmission: a 100
basis-point tightening contracts output by a few tenths of a per cent
within two years, somewhat less in AUSPAC than in MARTIN, while AUSPAC’s
inflation response is about twice MARTIN’s. AUSPAC’s contribution
relative to MARTIN is the explicit PAC microfoundation, the three
interchangeable expectation regimes, and the five-way industry structure
that makes terms-of-trade and commodity simulations internally
consistent.

**The RBA’s DSGE models** provide the micro-founded comparators. They
are used for sign checks on the monetary response — the signs agree, and
AUSPAC’s output trough is shallower than theirs but inside the range the
Bank’s survey of its models reports — and on the exchange-rate and
commodity shocks, where
Section <a href="#sec:properties_dd_australia" data-reference-type="ref"
data-reference="sec:properties_dd_australia">11.5.1</a> reports the
differences: after an appreciation AUSPAC’s output and inflation
responses are larger than the DSGE models’, and its demand components
fall where the multi-sector model’s rise.

AUSPAC sits in the semi-structural tradition alongside these models but
is the only member of the Australian policy model suite to combine PAC
dynamics, estimated on Australian data, with a three-regime expectation
architecture and an explicit five-way supply disaggregation.

## Four contributions

Four technical contributions distinguish AUSPAC from both the reference
FR-BDF/ECB models and the existing Australian model suite.

**First, a five-way gross-value-added supply partition.** The
single-sector FR-BDF production block is disaggregated into five
chain-volume GVA branches whose weights sum to unity: non-mining market
excluding agriculture ($`w^{QN}_{nm} = 0.583`$), mining ($`0.118`$),
non-market public services ($`0.1849`$), ownership of dwellings
($`0.0928`$) and agriculture ($`0.0213`$)
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). Aggregate potential output is a
CES in the total capital stock and effective labour, and the
non-mining-market branch carries its own CES potential in the non-mining
business stock, both at the reference’s non-mining substitution
elasticity $`\sigma = 0.5366`$, imposed. Mining is a capacity-set,
rate-insensitive supply chain whose investment follows the
Australian-dollar commodity price; the non-market sector is
demand-determined; dwellings is a Production-of-Rent quasi-industry; and
agriculture is a weather-driven, near-acyclical carve-out. The output
gap is expenditure GDP less aggregate potential,
$`\hat y_t = \ln Y^E_t - y^*_t`$, and non-mining market value added is
the exact residual of expenditure GDP, so production and expenditure GDP
agree on every path.

**Second, PAC dynamics tested on Australian data.** Each behavioural
block is a Dynare block file estimated on Australian national accounts
data, with the growth-neutrality correction of each PAC host minted by
Dynare’s PAC machinery, imposed rather than tested, as in FR-BDF and
ECB-BASE (Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>). A coefficient is adopted from an
Australian estimate only when its $`t`$-statistic reaches 1.96;
otherwise the feature reference’s value is carried and the native
estimate is printed against it as an anchor test. Where a host’s speed
is fitted, it is fitted on a profile that re-mints the expectation at
every candidate speed. One host’s error-correction speed is estimated in
that way: dwelling investment’s, at 0.15, with a trend in the target gap
of the fit as in FR-BDF 2026, which rejects both the slower speed of a
fit without the trend and the feature reference’s value. The others are
calibrated and disclosed with the native estimates beside them:
consumption’s at 0.12, inside most of its Australian intervals; business
investment’s at 0.07, the top of its Australian interval; mining
investment’s at 0.03, inside its likelihood set where the unconstrained
fit runs to zero; market hours’ at 0.30, inside the native estimate’s
confidence interval; and the value-added price’s at FR-BDF’s 0.05, which
the slower native estimate rejects
(Sections <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>
to <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). The wage Phillips curve takes
ECB-MC’s slack form on the lagged unemployment gap, with calibrated own
lag and consumer-price indexation (`au_w_pac_L1`, `au_w_index`) and a
slope of about 0.18 per cent a quarter per percentage point of the
unemployment gap, the reference’s slope re-expressed on the regressor
the model simulates; the Australian estimate in that form, about 0.22,
falls just short of the adoption threshold. The wage carries no
real-wage level correction, because the real-wage relation is enforced
once, on the price side, where the value-added price is a markup over
trend unit labour cost as in FR-BDF. The policy rule is a
partial-adjustment rule on last quarter’s inflation gap, measured
against the target path, and unemployment gap. Its smoothing ($`0.92`$)
is calibrated, its inflation weight ($`0.0815`$) keeps the long-run
inflation response estimated on Australian data (about $`1.02`$), and
its unemployment weight ($`-0.0273`$) is carried from the reference, in
the spirit of the RBA’s documented unemployment-gap reaction . Estimated
without the quarters at the effective lower bound, the smoothing is
$`0.94`$, whose confidence interval contains the calibrated value.

**Third, three expectation regimes.** The backward joint model is the
forecasting and scenario regime (R0): every expectation is a fixed
linear combination of belief-VAR states and a few current observed
variables, among them the policy rate, and the model is simulated period
by period. A generator writes two forward models from it: a hybrid (HY),
in which the ten-year yield (a forty-quarter average of the
model-consistent policy path) and the exchange rate’s discounted sum of
expected real-interest differentials are forward-looking while the PAC
hosts keep their belief expectations, and full MCE, in which each host’s
expectation block is replaced by an $`m=1`$ forward recursion on its
live target, with its own growth-neutrality term in the four spending
hosts, and permanent income and the expected inflation in the household
real rates are also forward. The forward regimes are solved by perfect
foresight to $`T=200`$ and published as deviations from their own
no-shock paths; no determinacy claim is made for them. Under a
one-quarter 100 basis-point tightening GDP troughs at $`-0.32`$ per cent
in R0 (quarter 9), $`-0.31`$ in MCE (quarter 8) and $`-0.34`$ in HY
(quarter 10), all inside the class band: the three regimes give nearly
the same output response, MCE’s marginally the shallowest and HY’s the
deepest (Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>).

**Fourth, a commodity trend/cycle decomposition.** The total real
exchange rate is the sum of a permanent equilibrium $`\bar{s}`$ and a
stationary gap $`s^{gap}`$. The equilibrium reads the commodity-price
trend in two parts, an immediate one with weight 0.214 and a slower one
that smooths the trend’s movement with a half-life of about three years
(`au_pcib_rho` $`=0.944`$, loading $`0.1856`$), for a long-run
elasticity of about 0.40, plus a trade term in world demand relative to
home effective labour supply in which mining capacity enters at a weight
of 0.186 (`au_feer_qm`). The gap adjusts by partial adjustment, at a
persistence of 0.775, toward FR-BDF’s discounted expected real-interest
differential against the United States, carries a commodity-cycle leg
and an estimated autoregressive risk premium
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). The foreign owners’ share of
mining income is paid out of the commodity export receipts, net of
depreciation, company tax and royalties, and net foreign assets
accumulate the nominal trade balance, so a permanent commodity windfall
does not run down the external position. A permanent 10 per cent rise in
the commodity-price trend appreciates the real exchange rate by about
2.2 per cent on impact and 4.0 per cent in the long run, against a class
band of 1.0 to 1.5. GDP dips about 0.17 per cent by quarter 5 in R0 and
HY before rising to $`+0.46`$ per cent in R0, $`+0.49`$ in MCE and
$`+0.53`$ in HY, above the class band of 0.33 to 0.35. Business
investment, led by mining, rises 2.4 to 2.7 per cent; consumption rises
about 1 per cent, with the public share of the windfall reaching
households through the budget’s transfers; and year-ended CPI inflation,
after a first-quarter rise, falls below baseline in R0 and HY, the
opposite sign to the class band
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

## One model of record, and the feature reference

One point of orientation before the substance. AUSPAC’s model of record
is a difference-form (dd) model built on Dynare’s native PAC stack and
solved under backward, hybrid and fully model-consistent expectations;
it carries the forecasting mode, the scenario and optimal-control tools,
its own estimates, and the three-regime properties of
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>. It was ported block by block
from an earlier levels-form model of the same family, which is frozen as
the *feature reference*: nothing develops it and it is not run. The main
text describes the model of record; the reference’s block economics, as
they stood when the model of record replaced it, are kept verbatim in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a> for the reader who wants the
design history behind a ported coefficient.

## Structure of the paper

The paper is organised in six parts.

Part I (Sections <a href="#sec:dd_overview" data-reference-type="ref"
data-reference="sec:dd_overview">[sec:dd_overview]</a>–<a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>) orients the reader.
Section <a href="#sec:dd_overview" data-reference-type="ref"
data-reference="sec:dd_overview">[sec:dd_overview]</a> describes the
model at a glance — the balanced-growth gap architecture, the five-way
industry partition, the three expectation regimes, and the model’s
dimensions.
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a> sets out the machinery the
rest of the paper relies on: the insulated belief layer, the PAC
framework with its composite targets, and how each of the three regimes
forms the expectation terms.

Part II (Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>
and <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>) covers supply and the labour
market: the five-way potential-output partition and the non-mining
technology, and employment, unemployment and the wage Phillips curve.

Part III
(Sections <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>
and <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>) covers domestic demand:
consumption, the household account and its balance-sheet stocks,
dwelling investment and house prices, and business and mining
investment.

Part IV (Sections <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>
and <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>) covers prices and the open economy:
the value-added price and the deflator system, trade, the external
position, the exchange rate and commodity prices.

Part V
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>) covers policy and
finance: the fiscal block and debt rule, the policy rule, the term
structure and the US block.

Part VI (Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>) presents the model’s properties:
the standard shocks in all three regimes against the class bands,
long-run neutrality, and the comparison with Australian and euro-area
peer models. Section <a href="#sec:conclusion" data-reference-type="ref"
data-reference="sec:conclusion">12</a> concludes.

The appendices give the PAC derivation
(Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>); the model of record’s equations,
variables and parameters with their provenance, generated from the
compiled model
(Appendices <a href="#app:equations" data-reference-type="ref"
data-reference="app:equations">14</a>–<a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>); the data and its constructed
inputs (Appendix <a href="#app:data" data-reference-type="ref"
data-reference="app:data">17</a>); the solution methods and the walls
every battery asserts
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>); the forecast evaluation and the
historical episodes
(Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>); the record of the model’s declaration
(Appendix <a href="#app:record" data-reference-type="ref"
data-reference="app:record">20</a>); and the feature reference
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>).

# The Model at a Glance

<span id="sec:dd_overview" label="sec:dd_overview"></span>

This section orients the reader before the block-by-block detail of
Sections <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>–<a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>: what the model of record
is and how it is built, its gap architecture and five-way industry
partition, its six PAC hosts and principal transmission channels, its
three expectation regimes, its dimensions and headline responses, the
operational modes built on it, and its relation to the archived levels
model it was ported from.

## What the Model Is

AUSPAC is a quarterly semi-structural macroeconometric model of
Australia in the Banque de France FR-BDF and ECB-MC family of PAC models
, written in MATLAB and Dynare . The model of record is the
*difference-form* (*dd*) model in the repository folder `auspac/`. It is
built in two stages, following the ECB’s semi-structural workflow .
First, each behavioural block is estimated on its own, as a Dynare block
file `auspac/blocks/<block>.mod` with its driver: ordinary least squares
for the targets, seemingly unrelated regressions for the auxiliary
belief systems, and non-linear least squares for the PAC hosts, on
Australian quarterly data from the mid-1990s to the June quarter 2026
vintage (samples start between 1993 and 1996, by block and equation; the
block sections report each one). Second, a builder assembles the
estimated equations, the hand-written national-accounts identities and
the expectation terms Dynare’s PAC machinery mints into a single
simulation model, `auspac/model/consumption_joint.mod`, which is what
every regime, probe, scenario and forecast solves.
Table <a href="#tab:dd_overview_blocks" data-reference-type="ref"
data-reference="tab:dd_overview_blocks">[tab:dd_overview_blocks]</a>
lists its blocks.

<div class="center">

<div class="tabular">

@L2.6cmr L10.2cm@ **Block** & **Eqs** & **Behavioural core**\
Consumption & 36 & PAC host: household consumption excluding rent, to a
target on permanent income, the present value of disposable non-property
income, real-rate terms and three household balance-sheet stocks; the
household account that builds those stocks\
Business inv. & 12 & PAC host: non-mining business investment, to a
capital-consistent level plus a belief on the user cost and the market
output gap, and the gap between the capital stock and its desired level\
Dwelling & 13 & PAC host: dwelling investment, to its trend plus a
belief on the sector output gaps and the real rate, less a
dwelling-stock term; house prices\
Mining & 31 & PAC host: mining investment, to an Australian-dollar
commodity cash-flow target, with a capital-stock gap; the
commodity-price laws\
Employment & 10 & PAC host: market total hours, to trend market hours
plus a belief on the market output gap; trend population growth\
Wages & 4 & Nominal wage growth with a wage Phillips term and no
real-wage level correction\
Prices & 68 & PAC host: the non-mining value-added price, a markup over
trend unit labour cost; the CPI and the other deflators\
Exports & 16 & Error-correcting non-resource exports; farm exports;
capacity-set resource exports\
Imports & 7 & Error-correcting imports to an import-content weighted
demand aggregate\
Fiscal & 65 & Government consumption and investment, taxes, transfers,
the debt rule\
Financial & 34 & Policy rule, ten-year rate, real exchange rate and its
equilibrium, user cost, net foreign assets\
Policy & 5 & The adaptive inflation anchor and the policy-side exogenous
paths\
Supply & 64 & Potential output, trend labour inputs, the NAIRU, the
industry layer\
Identities & 81 & Expenditure and production GDP, deflators, incomes,
capital, the external accounts\
Generated & 25 & Written by the builders: expectation terms, composite
targets, growth-neutrality terms\

</div>

</div>

*Note:* Equation counts by block of the compiled model, as rendered in
`documentation/AUSPAC_MODEL_DESCRIPTION.md`.

Throughout the paper a lower-case letter is the log of the corresponding
upper-case level; a hat marks a stationary gap ($`\hat{x}`$); a bar
marks a trend or anchor ($`\bar{x}`$); and a star marks a long-run
target ($`x^{*}`$). The model keeps two unit classes and states every
crossing between them: inflation rates and interest rates are in per
cent per quarter, the unemployment gap is in percentage points and the
real exchange-rate gap is in per cent, while log levels and output-type
gaps are fractions (0.01 is one per cent). The model’s own variable
names (`AU_*`) are given in `typewriter` beside the mathematics where
they first appear, and the full glossary is in
Appendix <a href="#app:variables" data-reference-type="ref"
data-reference="app:variables">15</a>.

## Gaps on a Common Balanced-Growth Path

The model is simulated in levels, launched from the data, and has no
steady state to solve for. Its gap architecture lives in the targets.
Every behavioural host error-corrects to a *composite target*: a
non-stationary trend component, integrated of order one in logs, plus
stationary gap components that are zero on the balanced-growth path.
Aggregate potential output $`y^{N}_t`$ (`AU_YSTAR_L`) is a
constant-elasticity-of-substitution production function in the total
capital stock and effective labour supply (trend labour supply at the
NAIRU, scaled by labour-augmenting efficiency), so capital accumulation
enters potential directly. The output gap is then the distance between
expenditure GDP and that potential,
``` math
\begin{equation}
  \hat{y}_t = \ln Y^{E}_t - y^{N}_t ,
  \label{eq:dd_overview_ygap}
\end{equation}
```
where $`Y^{E}_t`$ (`AU_YER`) is the sum of household consumption,
mining, farm and non-mining business investment, dwelling investment,
exports less imports, public consumption and investment, inventories and
the remaining demand components.

The trend components share one real drift, the sum of labour-augmenting
efficiency growth and labour-supply growth. It is a vintage-dependent
constant (`au_g_y`, about 0.55 per cent a quarter on the 2026Q2
vintage). Each PAC host carries a growth-neutrality correction, written
by the mint, so that a host whose target grows at the common drift grows
with it with no residual drift. On the no-shock projection with trend
drivers extrapolated, the balanced-growth coherence probe measures
potential output growing at 0.5531 per cent a quarter and expenditure
GDP at 0.5533, and every expenditure component within about 0.001
percentage points of the common rate
(`auspac/probes/bgp_coherence_probe_report.txt`).

The nominal side is anchored to the inflation target, 0.625 per cent a
quarter (`au_pi_ss`, 2.5 per cent a year). Perceived trend inflation
$`\bar{\pi}_t`$ (`AU_PIBAR`) adapts to realised CPI inflation around the
target,
``` math
\begin{equation}
  \bar{\pi}_t = \lambda\,\bar{\pi}_{t-1}
     + (1-\lambda)\big[(1-\omega)(\pi^{ss}+\pi^{tar}_t) + \omega\,\pi_{t-1}\big]
     + \varepsilon^{\bar{\pi}}_t ,
  \label{eq:dd_overview_pibar}
\end{equation}
```
with $`\lambda=0.93`$ (`au_lambda_pibar`) and $`\omega=0.3`$
(`au_omega_pibar`), where $`\pi_t`$ is quarterly CPI inflation and
$`\pi^{tar}_t`$ (`AU_PITAR_DEV`) an exogenous deviation of the target.
The value-added price host error-corrects to a markup over trend unit
labour cost, net of capital deepening, as in FR-BDF and EMMA, and
carries FR-BDF’s inflation-anchor term, which makes it homogeneous in a
permanent change of the target (disclosure 60). Inflation is therefore
anchored by the perceived target: it returns to target even with the
policy rule switched off, while the price level keeps the shift a shock
leaves, the base drift of FR-BDF and EMMA (disclosure 17). Long-run
neutrality is measured rather than imposed, by a probe that applies
eighteen permanent and transitory shocks and holds sixteen of them to a
tolerance at the two-hundred-quarter horizon in all three regimes; the
rows that have not settled by then are listed and disclosed with the
long-run results
(Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>).

## Five-Way Industry Partition and Market Value Added as the Demand Residual

Australia is a net commodity exporter whose mining sector is
structurally unlike the rest of the economy: largely foreign-owned,
capital-intensive in its build-out, insensitive to domestic interest
rates and a price-taker on world markets. A single production block
would get the sign of commodity and terms-of-trade scenarios wrong, so
where FR-BDF has one production sector the model partitions gross value
added five ways
(Table <a href="#tab:dd_overview_gva" data-reference-type="ref"
data-reference="tab:dd_overview_gva">[tab:dd_overview_gva]</a>).

<div class="center">

<div class="tabular">

@L3.9cmL1.0cmS\[table-format=1.4\]L8.0cm@ **Sector** & **Code** &
**Weight** & **How value added is set**\
Mining & $`\mathrm{m}`$ & 0.1180 & Supply-determined: capacity that
follows the mining capital stock with time-to-build lags, and effective
labour, plus a utilisation gap driven by world activity\
Non-mining market & $`\mathrm{nm}`$ & 0.5830 & The residual of
expenditure GDP
(equation <a href="#eq:dd_overview_qnm" data-reference-type="ref"
data-reference="eq:dd_overview_qnm">[eq:dd_overview_qnm]</a>); its own
potential is a CES technology in non-mining business capital\
Non-market & $`\mathrm{nmk}`$ & 0.1849 & Its potential plus a demand gap
driven by public and private demand\
Ownership of dwellings & $`\mathrm{dw}`$ & 0.0928 & Proportional to the
lagged dwelling stock ($`\kappa_{qh}=1`$) plus a dwelling gap\
Agriculture & $`\mathrm{ag}`$ & 0.0213 & Effective labour supply plus an
autoregressive gap\
*Total* & & 1.0000 &\

</div>

</div>

*Note:* Weights are `au_w_qn_m`, `au_w_qn_nm`, `au_w_qn_nmk`,
`bc_w_qn_dw` and `au_w_qn_ag` in the compiled model; they scale each
sector’s gap into aggregate-output units and sum to one. $`\kappa_{qh}`$
is `au_kappa_qh`.

The defining closure is on the production side. Expenditure GDP is built
from its components, and non-mining market value added is what remains
once the other four sectors, net product taxes and the statistical
discrepancy are subtracted,
``` math
\begin{equation}
  Q^{\mathrm{nm}}_t = Y^{E}_t - T^{LS}_t - SD_t - Q^{\mathrm{m}}_t - Q^{\mathrm{nmk}}_t - Q^{\mathrm{dw}}_t - Q^{\mathrm{ag}}_t ,
  \label{eq:dd_overview_qnm}
\end{equation}
```
where $`T^{LS}_t`$ (`AU_TLS`) is taxes less subsidies on products, built
from input–output tax contents of each expenditure component, and
$`SD_t`$ (`AU_SD`) is the statistical discrepancy, which is data on
history and zero on the projection. Production and expenditure GDP
therefore agree exactly on any projection, the cycle in market value
added is the cycle in demand net of the supply-determined sectors, and
mining output reaches GDP through its capacity rather than through a
second demand channel. Inventories include a farm stock that holds the
part of a harvest not yet shipped and runs down as it is exported, so a
harvest raises GDP in its quarter rather than being absorbed by market
value added. The non-mining market gap $`\hat{y}^{\mathrm{nm}}_t`$
(`AU_YHAT_NM_DEM`), the weighted distance of market value added from its
own potential, is the demand-pressure measure that the employment, price
and investment hosts read. Nominal value added is built sector by sector
with exact nominal identities, at price indices re-based so that each
sector’s nominal value added equals the ABS current-price accounts on
history, and nominal market value added is the residual of nominal GDP
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>).

## The Behavioural Core: Six PAC Hosts

Six behavioural equations take the PAC form of as implemented in
Dynare’s PAC stack: consumption, non-mining business investment,
dwelling investment, mining investment, market total hours and the
non-mining value-added price
(Table <a href="#tab:dd_overview_hosts" data-reference-type="ref"
data-reference="tab:dd_overview_hosts">[tab:dd_overview_hosts]</a>).
Each *host* $`Y`$ follows
``` math
\begin{equation}
  \Delta\ln Y_t = \alpha\,\big(y^{*}_{t-1}-\ln Y_{t-1}\big)
     + \sum_{j} a_j\,\Delta\ln Y_{t-j}
     + \sum_{k} w_k\, pe_{k,t}
     + \gamma\,\Delta y^{O}_{t-1}
     + \theta' x_t + \varepsilon^{Y}_t ,
  \label{eq:dd_overview_pac}
\end{equation}
```
where $`y^{*}`$ is the composite target, $`\alpha`$ the error-correction
speed, the $`a_j`$ the momentum lags, $`\gamma\,\Delta y^{O}_{t-1}`$ the
growth-neutrality correction on the target’s trend component $`y^{O}`$,
and $`x_t`$ the short-run legs (demand gaps, income and cash-flow terms,
the change in the user cost). Each expectation term is a fixed linear
combination of the lagged states $`z_{t-1}`$ of the block’s own
auxiliary belief VAR,
``` math
\begin{equation}
  pe_{k,t} = h_k'\, z_{t-1} ,
  \label{eq:dd_overview_pe}
\end{equation}
```
with loadings $`h_k`$ (`h_pac_*`) minted by Dynare from the belief VAR’s
coefficients. The kind of each component decides what its expectation
forecasts: the trend component’s *growth* (kind *dd*), a stationary
component’s future levels (kind *ll*), or a level target’s *changes*
(kind *dl*), which is the kind of every stationary gap component of
consumption, business and dwelling investment, market hours and prices,
and of mining investment’s whole target. The belief VARs are estimated
once and are not re-estimated with the model, hence *insulated*: live
general-equilibrium states do not feed back into them, except that the
policy-rate and exchange-rate shocks fire their belief partners
(disclosure 8). Where a belief law stands in for a live equation of the
model, it is written to follow that equation, so that the backward and
forward regimes differ by how expectations are formed rather than by
specification: the consumption, business-investment and hours
expectation terms read the same drivers as their targets, the
business-investment belief system’s user cost loads the policy rate at
the reduced form of the live user-cost law, the hours belief system’s
forcing carries the live target’s market-share bridge, consumption’s
income expectation forecasts the live income leg it stands for, and the
dwelling belief system reads expected rather than realised inflation, as
the dwelling real rates do (disclosures 71, 102, 103 and 107).
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a> sets the machinery out in
full and Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a> derives it.

<div class="center">

<div class="tabular">

@L3.6cmL2.4cmS\[table-format=1.4\]L6.4cm@ **Host** & **Model name** &
**$`\alpha`$** & **Target**\
Consumption & `AU_HH_COR` & 0.1200 & Permanent income, the present value
of disposable non-property income, real-rate legs, three household
balance-sheet stocks and net foreign wealth\
Non-mining business inv. & `AU_IB_NM` & 0.0700 & Capital-consistent
level plus a belief on the user cost and the market output gap, and the
capital-stock gap\
Dwelling investment & `AU_IH` & 0.1500 & Level plus a belief on the
sector output gaps and the real rate, less a dwelling-stock term\
Mining investment & `AU_IB_M` & 0.0300 & Australian-dollar commodity
cash flow plus effective labour (all kind *dl*)\
Market total hours & `AU_L_MKT` & 0.3000 & Trend market hours plus a
belief state on the market sector’s output gap and population growth\
Non-mining VA price & `AU_PQ_NM` & 0.0500 & A markup over trend unit
labour cost, net of capital deepening\

</div>

</div>

*Note:* $`\alpha`$ is `au_ecm_pac_consumption`, `au_ecm_pac_binv`,
`au_ecm_pac_ih`, `au_ecm_pac_mining`, `au_ecm_pac_l` and
`au_ecm_pac_pq`. Consumption’s speed is calibrated at FR-BDF’s value,
inside most of the intervals that Australian estimates give
(disclosure 37); business investment’s is calibrated at the top of its
Australian interval (disclosure 42); dwelling investment’s is the
optimum of its PAC-consistent profile estimated with a linear trend in
the target gap (disclosure 90); mining investment’s is held at 0.03, a
calibration: the native fit of the host, which also adjusts to a
capital-stock gap, is slower and rejects 0.03, but at the native speed
the long-run responses have not settled within the simulation horizon
(disclosure 68); market hours’ is calibrated inside the native
estimate’s 95 per cent interval (disclosure 68); and the value-added
price’s is FR-BDF’s 2026 estimate (disclosure 60).

Around the hosts sit equations without a PAC expectation: the nominal
wage, which grows with the inflation target, last quarter’s CPI
inflation and trend productivity and reads unemployment through a wage
Phillips term, with no real-wage level correction because the real-wage
relation is enforced once, on the price side, through the markup target
(disclosure 60); error-correcting non-resource exports, farm exports and
imports; and government consumption and investment, which follow targets
tied to potential output. The policy rate follows a partial-adjustment
rule on last quarter’s gaps,
``` math
\begin{equation}
  i^{gap}_t = \rho_i\, i^{gap}_{t-1}
     + \phi_\pi\, \big(\pi_{t-1} - \pi^{ss} - \pi^{tar}_{t-1}\big)
     + \phi_u\, u^{gap}_{t-1} + \varepsilon^{i}_t ,
  \label{eq:dd_overview_rule}
\end{equation}
```
where the inflation gap is CPI inflation against the target path, with
$`\rho_i=0.92`$ (`au_taylor_rho`, calibrated; the Australian estimate is
$`0.9615`$), $`\phi_\pi=0.0815`$ (`au_taylor_pi_r`, re-derived so that
the long-run inflation response stays the estimate’s) and
$`\phi_u=-0.0273`$ (`au_taylor_u_r`). Its long-run response to a
sustained inflation gap is about 1.02, above one. With the estimated
smoothing the policy rate stayed high for so long after a tightening
that consumption remained near its trough for a decade, so the
calibration is kept (disclosure 33). Because the rule reads lagged gaps,
the rate does not move in the impact quarter of a non-rate shock
(disclosure 19). The rule carries no neutral-rate term: the neutral rate
is fixed, and none of the models of the class carries an endogenous one
(disclosure 33). The ten-year rate is the expected policy path plus a
term premium.

The real exchange rate is the sum of an equilibrium and a gap. The
equilibrium reads the world commodity-price trend, through a direct part
and a slower part that builds with a half-life of about three years, and
a trade term on world demand relative to home supply, in which a rise in
mining capacity counts at a weight of 0.186 (`au_feer_qm`) rather than
one for one (disclosures 85 and 92). The gap adjusts partially, at the
estimated persistence of 0.775 a quarter (`au_fr_rho`), toward FR-BDF’s
discounted sum of the expected real interest differential against the
United States; it also reads commodity prices relative to their trend,
and it carries a risk premium whose persistence, 0.46 a quarter
(`au_sp_rho`), is estimated on Australian data and which carries the
exchange-rate shock (disclosures 95 and 104). The equilibrium carries no
public-absorption or private-demand term, which no model of the class
carries, and the gap no net-foreign-asset term (disclosures 92 and 98);
the cost is a small standing unemployment gap after a permanent shift in
public or private demand (disclosure 98).

The project’s coefficient policy is to impose theory targets, estimate
speeds and short-run dynamics on Australian data, calibrate only where
the data do not identify a coefficient, and disclose each case. A
coefficient is adopted from an Australian estimate only when its
$`t`$-statistic reaches 1.96. Of the 880 parameters, 95 are classed as
estimated on Australian data, 242 are minted belief loadings, 81 are
launch and normalisation constants re-computed at every vintage and 72
are calibrations; most of the rest are carried from the feature
reference or are switches
(Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>). Each calibration is disclosed
with the test against the estimate it replaces, among them the
error-correction speeds of consumption, business investment, mining
investment, market hours and the value-added price, the policy rule’s
smoothing, the household balance-sheet propensities (disclosure 87) and
the legs of the equilibrium real exchange rate. One theory target is
imposed against Australian data that do not support it: the value-added
price as a markup over trend unit labour cost, with which the price is
not cointegrated (disclosure 60). Each block section reports its own
estimates, their samples and $`t`$-statistics, and the test of each
native estimate against the value it would replace.

## Transmission Channels

The principal channels can be traced from shock to policy feedback.
Shocks enter either as residuals of the behavioural equations (the
policy rate, the exchange-rate risk premium, government consumption, the
value-added price) or as exogenous drivers (world demand, the world
commodity-price trend, population, efficiency, the NAIRU and the
inflation target); the policy-rate and exchange-rate residuals also move
their partners in the belief VARs, so that agents’ forecasts register
the shock. Expectations are carried by three groups of objects: the
present values the financial prices and targets read (the expected
policy path in the ten-year rate, the expected real interest
differential in the exchange rate, the present value of disposable
income in the consumption target; the wage Phillips term reads the
lagged unemployment gap directly); the PAC expectation terms of the six
hosts, equation <a href="#eq:dd_overview_pe" data-reference-type="eqref"
data-reference="eq:dd_overview_pe">[eq:dd_overview_pe]</a>; and the user
cost of capital, which reads a cost of funds weighted between the cash
rate and the ten-year rate, net of anchored inflation, with a risk
premium, the expected capital gain and the company-tax gap, and enters
the business-investment target both directly and through the gap between
the capital stock and its desired level.

The hosts then move expenditure. Consumption responds to disposable
income and its present value, to the real rate deflated by expected
inflation, and to three household balance-sheet stocks: net liquid
assets, which accumulate saving and pay and earn the effective loan and
deposit rates; illiquid financial assets, revalued when bond and equity
yields change; and housing, which moves with house prices. Business
investment responds to the user cost and market demand, dwelling
investment to the real rate, the sector output gaps, house prices and
the dwelling stock, and mining investment to commodity cash flow in
Australian dollars, which falls when the exchange rate appreciates.
Expenditure GDP moves the market value-added residual,
equation <a href="#eq:dd_overview_qnm" data-reference-type="eqref"
data-reference="eq:dd_overview_qnm">[eq:dd_overview_qnm]</a>, and with
it the non-mining demand gap, which drives market hours, and through
them unemployment, and the value-added price. Wages reach prices through
the value-added price’s markup target on trend unit labour cost, and
import prices through the exchange rate; the demand deflators
error-correct on input–output mixes of the value-added price and import
prices, the CPI adds energy, food and rent legs, and the exchange rate
also moves exports and imports directly. The policy rate responds to
last quarter’s inflation and unemployment gaps,
equation <a href="#eq:dd_overview_rule" data-reference-type="eqref"
data-reference="eq:dd_overview_rule">[eq:dd_overview_rule]</a>, and the
loop closes through the ten-year rate, the exchange rate, the user cost,
the household stocks and the consumption target.

Two routes run beside this loop. A permanent rise in the world
commodity-price trend raises mining cash flow and so mining investment
and capacity, and appreciates the real exchange rate through the
commodity terms of its equilibrium. Household income is measured real
after-tax income, which carries the gain in the terms of trade, and the
public share of the gain, collected as company tax and royalties,
reaches households through the budget; measured real income also falls
when imports become dearer. The foreign owners’ share of mining income
is paid out of the commodity export receipts, from the mining surplus
net of company tax, royalties and depreciation, and net foreign assets
accumulate the nominal trade balance net of that income paid abroad
(disclosures 63, 72 and 77). Government consumption raises non-market
value added and public employment in the same quarter, so a large part
of the fiscal unemployment response on impact is public hiring
(disclosure 15).

## Three Expectation Regimes

The same estimated model is solved under three expectation regimes
(Table <a href="#tab:dd_overview_regimes" data-reference-type="ref"
data-reference="tab:dd_overview_regimes">[tab:dd_overview_regimes]</a>).
Regime **R0** is backward: the hosts’ expectations take the belief-VAR
form <a href="#eq:dd_overview_pe" data-reference-type="eqref"
data-reference="eq:dd_overview_pe">[eq:dd_overview_pe]</a>, the
financial present values are computed from perceived laws of motion
started from the live policy-rate gap, the model has no leads, and it is
simulated with Dynare’s backward-model simulator from the data-launched
baseline. R0 is the forecasting and scenario mode, in the tradition of
the ECB-BASE default . Regime **MCE** makes every expectation
model-consistent: a builder rewrites the compiled backward model,
replacing each host’s whole expectation block by one forward recursion
on the composite target,
``` math
\begin{equation}
  pe_t = (1-\alpha)\,\beta\, pe_{t+1} + \alpha\,\big(y^{*}_t - y^{*}_{t-1}\big) ,
  \label{eq:dd_overview_mce}
\end{equation}
```
with $`\alpha`$ the host’s error-correction speed and $`\beta=0.98`$ the
discount factor carried from the feature reference. The four spending
hosts (consumption and mining, business and dwelling investment) add a
growth-neutrality term on last quarter’s growth of their target’s trend,
with a loading of one less the host’s own lags less
$`\alpha/[1-\beta(1-\alpha)]`$ (for consumption, less also its short-run
leg on effective-labour growth); the hours and price hosts carry none
(disclosure 100). The consumption target’s income present value becomes
a forward recursion too, the household real rates read model-consistent
expected inflation in place of the belief, and the wage-slack term reads
the lagged unemployment gap in every regime. Regime **HY** (hybrid)
makes only the financial markets forward: the ten-year rate becomes the
average of the model’s own future policy rates over a forty-quarter
horizon plus the term premium, and the exchange rate’s discounted
real-interest sum becomes a forward recursion, while the hosts keep
their belief-VAR expectations. The exchange-rate gap and the user cost,
which read these objects, become forward-looking through them.

<div class="center">

<div class="tabular">

@L1.5cmL3.6cmL3.6cmL4.6cm@ **Regime** & **Host expectations** &
**Financial markets** & **Solution and publication**\
R0 & Belief VAR & Perceived laws & Backward simulation from the data;
levels and deviations\
MCE & Forward
recursion <a href="#eq:dd_overview_mce" data-reference-type="eqref"
data-reference="eq:dd_overview_mce">[eq:dd_overview_mce]</a> & Forward &
Perfect foresight; deviations from its own no-shock path only\
HY & Belief VAR & Forward & Perfect foresight; deviations from its own
no-shock path only\

</div>

</div>

*Note:* The forward regimes are generated from the backward model by
`auspac/model/build_joint_mce.m`.

The forward regimes are solved by perfect foresight to $`T=200`$, with
the terminal condition derived once at $`2T=400`$, and every response is
the shocked path minus the regime’s own no-shock path. Their no-shock
paths are not forecasts, so they publish only deviations from those
paths, never levels and never bands.[^1] Two further properties of the
forward form are disclosed rather than hidden. The forward
recursion <a href="#eq:dd_overview_mce" data-reference-type="eqref"
data-reference="eq:dd_overview_mce">[eq:dd_overview_mce]</a> is the m=1
form carried from the feature reference, not Dynare’s native order-$`m`$
PAC model-consistent form; on the 100-basis-point response the two
forms’ expectation terms differ by at most about $`10^{-4}`$ per quarter
(disclosure 9). And the hours and price hosts’ forward equations carry
no growth-neutrality term, so their forward no-shock drifts are their
own (disclosures 9 and 100).
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a> develops the regimes and
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a> the solvers.

## Dimensions

The dimensions are the compiled ones Dynare solves. The model of record
compiles to **570 endogenous variables**, of which 471 are declared in
the model file and the rest are 99 preprocessor auxiliaries for lags
beyond the first and for difference operators. The model of record has
**471 equations**, **244 exogenous** variables (the residual of every
behavioural equation and identity that carries one, and the exogenous
drivers) and **880 parameters**, a count that includes the minted belief
loadings and the launch and normalisation constants re-computed at every
data vintage. Dimensions move whenever a block changes, so they are read
from the compiled model and checked against this paragraph by a
pre-commit guard.
Appendix <a href="#app:equations" data-reference-type="ref"
data-reference="app:equations">14</a> lists every equation,
Appendix <a href="#app:variables" data-reference-type="ref"
data-reference="app:variables">15</a> every variable and
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a> every parameter with its value
and provenance.

## Headline Properties

Table <a href="#tab:dd_overview_headline" data-reference-type="ref"
data-reference="tab:dd_overview_headline">[tab:dd_overview_headline]</a>
collects the responses of four standard shocks in the three regimes: a
100-basis-point one-quarter policy-rate tightening, a rise in government
consumption of one per cent of GDP at its peak, a ten per cent real
appreciation of the exchange rate, and a permanent ten per cent rise in
world commodity prices. Every number is read from the published
impulse-response table (`auspac/probes/class_table_report.txt`), which
scores each response against a band spanned by the published models of
the class AUSPAC belongs to, among them FR-BDF, ECB-BASE and
ECB-(RE)BASE . The bands are comparisons, not requirements: a response
outside one is re-verified and disclosed, not tuned back into it.
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> gives the full table, the
remaining shocks and the long-run arms.

<div class="center">

<div class="tabular">

@L3.3cmL2.7cmrrrL2.2cm@ **Shock** & **Variable** & **R0** & **MCE** &
**HY** & **Class band**\
+100 bp policy rate & GDP (%) & $`-0.32`$ & $`-0.31`$ & $`-0.34`$ &
$`-0.68`$ to $`-0.147`$\
(one quarter) & Consumption (%) & $`-0.27`$ & $`-0.25`$ & $`-0.28`$ &
$`-0.30`$ to $`-0.12`$\
& CPI y/y (pp) & $`-0.20`$ & $`-0.25`$ & $`-0.21`$ & $`-0.157`$ to
$`-0.054`$\
& Unemployment (pp) & $`+0.12`$ & $`+0.20`$ & $`+0.12`$ & $`0.11`$ to
$`0.22`$\
Government consumption & GDP (%) & $`+1.24`$ & $`+1.17`$ & $`+1.24`$ &
$`0.855`$ to $`1.24`$\
(+1% of GDP at peak) & Consumption (%) & $`-0.68`$ & $`-0.38`$ &
$`-0.66`$ & $`-0.75`$ to $`-0.24`$\
& CPI y/y (pp) & $`+0.52`$ & $`+0.53`$ & $`+0.52`$ & $`0.147`$ to
$`0.445`$\
& Unemployment (pp) & $`-0.43`$ & $`-0.47`$ & $`-0.43`$ & $`-0.44`$ to
$`-0.19`$\
% real appreciation & GDP (%) & $`-1.32`$ & $`-1.32`$ & $`-1.30`$ &
$`-1.42`$ to $`-0.3`$\
& Consumption (%) & $`-0.31`$ & $`-0.30`$ & $`-0.28`$ & $`-0.9`$ to
$`0.3`$\
& CPI y/y (pp) & $`-0.94`$ & $`-1.09`$ & $`-0.94`$ & $`-0.8`$ to
$`-0.386`$\
& Unemployment (pp) & $`+0.58`$ & $`+0.94`$ & $`+0.57`$ & $`0.353`$\
+10% commodity prices & GDP (%) & $`+0.46`$ & $`+0.49`$ & $`+0.53`$ &
$`0.33`$ to $`0.35`$\
(permanent) & Consumption (%) & $`+1.01`$ & $`+0.94`$ & $`+1.02`$ &
above $`0.24`$\
& CPI y/y (pp) & $`-0.21`$ & $`+0.15`$ & $`-0.21`$ & $`0.01`$ to
$`0.1`$\
& Unemployment (pp) & $`+0.10`$ & $`+0.08`$ & $`+0.10`$ & none\

</div>

</div>

*Note:* Extremum of each response (the shocked path minus the no-shock
path); the forward regimes’ extremum is taken over quarters 1–160, R0’s
over the whole horizon. In R0 the GDP level after the permanent
commodity-price shock is still at its extremum at the
two-hundred-quarter horizon. Unemployment is the rate’s response in
percentage points.

#### Monetary policy.

A 100-basis-point tightening lowers GDP by about 0.32 per cent at the
trough in R0, 0.31 per cent in MCE and 0.34 per cent in HY, and
consumption by about 0.27, 0.25 and 0.28 per cent, all inside their
class bands. The financial response is similar across the regimes: the
ten-year rate rises by about 0.23 percentage points on impact in R0,
0.21 in MCE and 0.22 in HY, and the real exchange rate appreciates by
about 0.87, 0.90 and 0.98 per cent, all inside their class bands.
Unemployment rises by about 0.12 percentage points in R0 and HY and 0.20
in MCE, inside the band. Year-ended CPI inflation falls by about 0.20
percentage points in R0, 0.25 in MCE and 0.21 in HY, beyond the class
band’s edge of $`-0.157`$ in every regime and inside the RBA’s
comparator range of $`-0.10`$ to $`-0.25`$ (MCE at its edge): with the
markup over trend unit labour cost and no wage-side level correction the
price level drifts after a shock, as in FR-BDF and EMMA, which deepens
the inflation response (disclosure 60).

#### Fiscal policy.

Government consumption of one per cent of GDP raises GDP by about 1.24
per cent at its peak in R0 and HY and 1.17 per cent in MCE, inside the
class band, with R0 and HY at its upper edge. Consumption rises briefly
in R0 and HY, by about 0.21 per cent in the second quarter, and then
falls below its no-shock path, by about 0.68 per cent at the trough in
R0, 0.38 in MCE and 0.66 in HY, inside the class band, while the policy
rate rises by about 0.43 percentage points in R0, 0.35 in MCE and 0.42
in HY, above the class band of 0.22 to 0.28. Unemployment falls by about
0.43 percentage points in R0 and HY, inside the band, and 0.47 in MCE,
just beyond its edge of $`-0.44`$; a large part of the fall on impact is
public-sector hiring (disclosure 15). Year-ended CPI inflation rises by
about 0.52 points, above the band’s 0.445 in all three regimes, for the
reason given for the monetary shock (disclosure 60).

#### The exchange rate.

The shock is normalised to a ten per cent appreciation on impact; the
estimated persistence of the risk premium deepens it to about 12.3 per
cent in the second quarter (disclosure 95). GDP falls by about 1.3 per
cent in every regime and consumption by about 0.3 per cent, inside their
class bands. Year-ended CPI inflation falls by about 0.94 percentage
points in R0 and HY and 1.09 in MCE, beyond the class band’s $`-0.8`$,
and unemployment rises by about 0.58 percentage points in R0 and HY and
0.94 in MCE, against a single class point of 0.353. The feature
reference misses both cells on the same side. The policy rate is cut by
about 0.75 percentage points in R0, 0.93 in MCE and 0.73 in HY, beyond
the class band of up to 0.28; the cut scales with the deeper and more
persistent appreciation (disclosure 95).

#### The terms of trade.

A permanent ten per cent rise in commodity prices first lowers GDP a
little in R0 and HY, by about 0.17 per cent in the fifth quarter, as the
appreciation lowers exports and raises imports, and then raises the GDP
level by about 0.46 per cent in R0, 0.49 in MCE and 0.53 in HY, between
1.3 and 1.5 times the upper edge of the class band; the feature
reference shows a larger excess on the same side. The real exchange rate
appreciates by about four per cent in the long run, beyond the peer band
of 1.0 to 1.5 per cent, as the feature reference also does. Consumption
rises by about 1.0 per cent in R0 and HY and 0.94 per cent in MCE,
because household income counts the residents’ trading gain
(disclosure 4). Year-ended CPI inflation first rises by about 0.14
points; in R0 and HY the later disinflation as the appreciation passes
through, about 0.21 points around the eleventh quarter, is the larger
excursion, while in MCE the early rise, 0.15 points, is. Both lie
outside the class band of 0.01 to 0.1. Unemployment rises by about 0.1
percentage points.

Across all forty banded cells of the full table, R0 sits inside the
class band on 20, MCE on 19 and HY on 20
(Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>).

## Forecasting, Scenarios and Optimal Control

Three operational modes are built on the model of record without
changing its equations.

*The forecasting mode* is the ECB-MC operational convention in the
backward regime. Every equation’s residual is inverted on history so
that the model reproduces the data exactly to the launch quarter; the
add-factors are rebased at the launch distance and carried forward;
trend drivers (population, labour supply, efficiency and world demand)
are extrapolated at their own measured drift; and the model is simulated
backward from the launch. The no-shock projection carries a disclosed
launch swing in unemployment that scenarios, which publish deviations,
do not inherit (disclosures 6 and 36). The model’s out-of-sample record
is in Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>.

*The scenario tool* conditions a projection on user-supplied paths in
any of the three regimes. In R0 each path is imposed by inverting that
variable’s own residual quarter by quarter, jointly across paths, and
the policy-rate and exchange-rate paths fire their belief partners, as
the published responses do. In the forward regimes a path is *announced*
at launch and fully credible, the forward-guidance reading; imposed as a
*sequence of unannounced surprises*, each quarter’s value believed fully
only when it arrives, with the announced twin published beside it; or
partially credible, with a fixed weight on the announced path
(disclosure 9). Every scenario is tied to the published table, a
conditioned one-quarter 100-basis-point path having to reproduce the
published policy-rate response to $`10^{-9}`$; the tool refuses a
specification that changes the policy rule or the inflation anchor
(disclosure 33), and prints the standing disclosures, numbered as cited
here, at the foot of every report.

*Optimal control* chooses deviations of the policy rate from its
estimated rule over a control horizon to minimise a discounted quadratic
loss,
``` math
\begin{equation}
  L = \sum_{t=1}^{H}\beta^{t-1}
      \Big[w_\pi\,(\pi^{gap}_t)^2 + w_y\,(\mathrm{act}_t)^2
           + w_{\Delta i}\,(\Delta i_t)^2 + w_i\,(i^{gap}_t)^2\Big],
  \label{eq:dd_overview_loss}
\end{equation}
```
where $`\pi^{gap}`$ is headline CPI inflation against the official
target, $`\mathrm{act}`$ the unemployment or output gap, and
$`\Delta i`$ the change in the cash rate, all annualised. An effective
lower bound on the cash rate and an unemployment floor can be imposed,
which makes the problem a bound-constrained quadratic programme. Because
the model is non-linear in levels, the programme is solved on measured
multipliers (one policy impulse per control quarter through the regime’s
own simulator), the full model is re-run at the optimum, and the
linearisation error is fed back until the plan stops moving. In R0 the
plan is a sequence of policy surprises on the forecast; in MCE and HY it
is announced and fully credible, which is optimal policy under
commitment, and only deviations are published. The tool can optimise
around the forecast or around a scenario, and reports a panel of
alternative mandates, each re-solved to its own fixed point.
Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a> returns to the policy
rule and the tools built on it.

## Relation to the Feature Reference

AUSPAC was first built as a levels-form model of the same family,
`archive/au_pac.mod`, which reached its PAC expectations through belief
vectors computed outside the model and spliced into the model file. The
model of record was ported from it block by block onto Dynare’s native
PAC stack, where each block declares its belief VAR and the loadings are
minted at build time, so that whether any published property depended on
the splice could be tested rather than assumed. The levels model is the
frozen *feature reference*: nothing develops it and it is not run. The
model of record reads the reference’s parameter values for its ported
coefficients and its certified responses for comparison from frozen,
byte-identical copies, and a guard blocks any change to the reference.
The model of record keeps the reference’s economics where they survived
the port—the PAC engine and its composite targets, the five-way industry
partition, the insulated belief layer, the three expectation regimes,
the m=1 forward recursion and the policy rule’s timing—and changes how
they are represented: it is simulated in levels from the data rather
than solved around a closed-form steady state, its expectation terms are
minted rather than spliced, every stationary gap component forecasts
changes rather than levels, and market value added is the exact residual
of demand. It also departs from the reference’s economics where
Australian data or the class’s practice required: the value-added price
is a markup over trend unit labour cost rather than a level anchored to
the target path; the consumption target reads actual disposable income,
household balance-sheet stocks and net foreign wealth; employment is
chosen as total hours; the real exchange rate follows FR-BDF’s
discounted real-interest sum around an equilibrium set by commodity
prices and relative supply; the demand and value-added deflators and
several adjustment speeds are re-estimated on Australian data; and the
external accounts pay the foreign owners of mining out of the commodity
receipts and accumulate the nominal trade balance. None of the
reference’s numbers is a property of the model of record. The
reference’s block economics, as they stood when it was frozen, are kept
in Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a> for the reader who wants the
design history behind a ported coefficient.

# Expectations: the Belief Layer, PAC and Three Regimes

Every behavioural decision in AUSPAC that looks forward does so through
one of two objects. The first is a *belief layer*: a small, fixed vector
autoregression that describes how agents perceive the economy to evolve,
from which the model computes their forecasts. The second is the
polynomial adjustment cost (PAC) form of , as used in FR-BDF and ECB-MC
, which turns those forecasts into the expectation term of an
error-correction equation. This section describes both as the model of
record implements them, and then the three expectation regimes in which
the same joint model is solved: the backward regime R0, in which every
expectation is a belief-layer forecast and which is the forecasting and
scenario mode; full model-consistent expectations (MCE); and a hybrid
(HY) in which financial markets are forward-looking and behavioural
decisions are not. The PAC algebra is collected in
Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a> and the solution methods in
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>; the responses the regimes deliver
are reported in
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>.

Notation follows the rest of the paper. A host’s decision variable is
$`y_t`$ (in logs), its target $`y^{*}_t`$, a belief state $`b^{x}_t`$,
and the stacked lagged states of a belief VAR $`z_{t-1}`$. The model’s
own names are given in `typewriter` the first time an object appears.
Two unit classes coexist: percent-class objects (interest rates,
inflation, the unemployment and exchange-rate belief states) are in per
cent per quarter or percentage points, fraction-class objects (output
gaps, the fiscal gap) are log deviations with $`0.01`$ equal to one per
cent, and every coupling across the classes carries a visible
$`\times100`$ or $`\div100`$ in the equation
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

## The belief layer

#### Perceived laws, realised states.

Each PAC host is estimated in its own block file, and each block
declares an auxiliary structural VAR, `var_model esat_<block>`, whose
equations are the agents’ *perceived* laws of motion. These are not the
laws by which the joint model actually evolves. The block keeps the two
apart deliberately: the perceived laws are used only to compute the
coefficients of the expectation term
(Section <a href="#sec:dd_expectations_pac" data-reference-type="ref"
data-reference="sec:dd_expectations_pac">3.2</a>), while the joint model
carries the realised laws of the same variables — the estimated policy
rule for the cash-rate gap, the Phillips curve for inflation, and so on.
The expectation term of a host is then a fixed linear combination of the
*realised* lagged states,
``` math
\begin{equation}
  \label{eq:dd_expectations_pe}
  pe^{k}_t \;=\; h_k' \, z_{t-1},
\end{equation}
```
where $`h_k`$ is the vector of belief loadings for target component
$`k`$ (the `h_pac_*` parameters) and $`z_{t-1}`$ the lagged values of
the belief VAR’s members as the joint model solves them. The loadings
are computed when the block is built, and are not re-derived when the
live model changes; in that sense the belief layer is *insulated*:
agents use a forecasting rule that is a fixed property of the vintage,
not an equilibrium object . Two kinds of state in $`z_{t-1}`$ are read
through a transformation rather than raw. Where a component’s live
driver differs from the state the companion carries, the loading reads
the live driver: the business-investment and hours expectations read, in
the slot of the non-mining output gap, the non-mining demand gap scaled
by the inverse of the sector’s value-added share and measured against
its no-shock path; and the consumption and dwelling expectations read
expected rather than realised inflation in the slot of the inflation gap
(below). And the business-investment expectation reads its two level
states, the user-cost gap and its own belief component, as deviations
from their values on the no-shock path, so that a standing
relative-price level that the companion would forecast to return to zero
does not become a standing expectation of investment growth
(disclosure 107).

#### The shared belief core.

Every PAC host’s belief VAR except mining’s is the same *shared core*,
ported from the feature reference’s insulated belief VAR
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>), plus the laws of that host’s own
target components (for example, the perceived law of the household
income ratio in the consumption block). The mining host’s companion is
smaller: it carries its own target, the commodity price’s gap, trend and
growth, and the exchange-rate gap, and nothing of the core. The core is
generated from the reference’s compiled object by
`auspac/aux/make_belief_core.py` into
`auspac/blocks/belief_core_eqns.inc`, so its coefficients are the
reference’s, transcribed rather than retyped. Writing
$`b^{\mathrm{nm}}`$, $`b^{\mathrm{m}}`$, $`b^{\mathrm{nmk}}`$ and
$`b^{\mathrm{dw}}`$ for the non-mining market, mining, non-market and
dwellings output gaps (fraction), $`b^{i}`$, $`b^{\pi}`$ and $`b^{u}`$
for the cash-rate, inflation and unemployment gaps (percent), $`b^{us}`$
for the US output gap (percent), $`b^{g}`$ for the fiscal-demand gap
(fraction) and $`b^{s}`$ for the real exchange-rate gap (percent), the
core’s activity and nominal rows are
``` math
\begin{align}
  b^{\mathrm{nm}}_t &= 0.6769\,b^{\mathrm{nm}}_{t-1} - 0.0042\,\bigl(b^{i}_{t-1}-b^{\pi}_{t-1}\bigr)
     + 0.0033\,\frac{b^{us}_{t-1}}{100} + 0.0284\,b^{g}_{t-1} + \varepsilon^{\mathrm{nm}}_t,
     \label{eq:dd_expectations_core_is}\\
  b^{i}_t &= 0.93\,b^{i}_{t-1} + 0.0294\,b^{\pi}_{t-1} - 0.048\,b^{u}_t + \varepsilon^{i}_t,
     \label{eq:dd_expectations_core_rate}\\
  b^{\pi}_t &= 0.2578\,b^{\pi}_{t-1}
     + 5.1182\bigl(0.118\,b^{\mathrm{m}} + 0.6043\,b^{\mathrm{nm}} + 0.1849\,b^{\mathrm{nmk}}
     + 0.0928\,b^{\mathrm{dw}}\bigr)_{t-1} \notag\\
     &\quad + 0.0193\,\bigl(\pi^{m}_{t-1}-\bar{\pi}_{t-1}\bigr)
     + 0.0048\,\bigl(100\,\Delta p^{com}_{t-1}\bigr) + \varepsilon^{\pi}_t,
     \label{eq:dd_expectations_core_pc}\\
  b^{u}_t &= 0.8261\,b^{u}_{t-1}
     + 100\times(-0.1143)\bigl(0.006637\,b^{\mathrm{m}}_t + 0.885216\,b^{\mathrm{nm}}_t
     + 0.108147\,b^{\mathrm{nmk}}_t\bigr) + \varepsilon^{u}_t,
     \label{eq:dd_expectations_core_okun}
\end{align}
```
and its sectoral and external rows are
``` math
\begin{equation}
  \label{eq:dd_expectations_core_closers}
  \begin{aligned}
  b^{\mathrm{m}}_t &= 0.6301\,b^{\mathrm{m}}_{t-1} + 0.0467\,\tfrac{b^{us}_{t-1}}{100} + \varepsilon^{\mathrm{m}}_t, &
  b^{\mathrm{dw}}_t &= 0.945\,b^{\mathrm{dw}}_{t-1} + \varepsilon^{\mathrm{dw}}_t,\\
  b^{\mathrm{nmk}}_t &= 0.2134\,b^{\mathrm{nmk}}_{t-1} + 0.08\,\tfrac{b^{us}_{t-1}}{100} + 0.12\,b^{\mathrm{nm}}_{t-1}
     + \varepsilon^{\mathrm{nmk}}_t, &
  b^{us}_t &= 0.8954\,b^{us}_{t-1} + \varepsilon^{us}_t,\\
  b^{g}_t &= 0.7399\,b^{g}_{t-1} + \varepsilon^{g}_t, &
  b^{s}_t &= 0.775\,b^{s}_{t-1} + \varepsilon^{s}_t,
  \end{aligned}
\end{equation}
```
with a one-period lag copy of each of $`b^{i}`$ and $`b^{s}`$. The
inflation row reads three realised series — imported-goods inflation
$`\pi^{m}`$, the inflation anchor $`\bar{\pi}`$ and commodity-price
growth $`\Delta p^{com}`$ — and in the block companions those three
carry perceived laws of their own (commodity-price growth an AR(1), the
anchor an AR(1) towards the target, and import inflation a law that
loads the change in the exchange-rate belief state through a visible
$`\div100`$). Two features of the system are structural rather than
estimated. The rate row
(<a href="#eq:dd_expectations_core_rate" data-reference-type="ref"
data-reference="eq:dd_expectations_core_rate">[eq:dd_expectations_core_rate]</a>)
loads the *current* belief unemployment gap, and the Okun row
(<a href="#eq:dd_expectations_core_okun" data-reference-type="ref"
data-reference="eq:dd_expectations_core_okun">[eq:dd_expectations_core_okun]</a>)
the current sector gaps with the $`\times100`$ fraction-to-percent
bridge shown, so the contemporaneous matrix is triangular and the system
is solved recursively in one pass; and the activity weights in the
Phillips row are gross value-added shares, with agriculture folded into
the non-mining weight so that the four sum to one, while the Okun
weights are employment-relevance weights over the three sectors with an
employment leg.

#### Provenance of the core.

None of the core’s coefficients is estimated in the model of record; all
are *ported*. In the reference most rows were estimated jointly as a
Normal–inverse-Wishart SUR system on 1993:Q1–2024:Q3, with dedicated
single-equation estimators for the near-acyclical rows; the IS row’s
rate slope was calibrated, the belief rate persistence was set at
$`0.93`$ and the rate row’s other two coefficients were re-fitted
conditional on it; and the reference’s own diagnostics showed that
several of the estimated rows were substantially the prior
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>). The model of record inherits
that classification unchanged. One leg is dropped: the reference’s
Phillips row also read the non-mining value-added deflator’s inflation,
which the model of record’s database does not carry, so the anchor’s
loading in
(<a href="#eq:dd_expectations_core_pc" data-reference-type="ref"
data-reference="eq:dd_expectations_core_pc">[eq:dd_expectations_core_pc]</a>)
is the import-price term’s alone. Two rate laws therefore coexist by
design. The perceived cash-rate persistence is $`0.93`$, the
reference’s. The live rule is
$`\hat{\imath}_t = 0.92\,\hat{\imath}_{t-1} + 0.0815\,(\pi_{t-1}-\pi^{tar}_{t-1}) - 0.0273\,u^{gap}_{t-1}`$,
on lagged gaps and with the inflation gap measured against the target
path: its smoothing is calibrated at $`0.92`$ against an Australian
estimate of $`0.9615`$, whose rate path kept consumption near its trough
for a decade; its inflation coefficient is re-derived so that the
long-run inflation response stays the estimate’s, about $`1.02`$; and
its unemployment coefficient is ported (disclosure 33).

#### The belief states in the joint model.

The core appears in the joint model a second time, as prefixed states
`AU_BS_*` that obey exactly the laws above (generated into
`auspac/blocks/belief_state_eqns.inc`). These states carry the data
histories of the gaps they stand for. In projection no live activity,
rate or unemployment gap enters them: they are driven by their own
innovations and by the three realised series in the inflation row. A
live shock that moves imported-goods inflation (which follows the live
exchange rate), the inflation anchor (which adapts in part to realised
inflation) or commodity-price growth therefore moves the belief
inflation state, and through it the other core states, the two financial
present-value sums and expected inflation; what the layer excludes is
the loop from the live rate and activity gaps back into beliefs. They
are read in three places. First, by the two present-value sums that the
backward regime uses for financial markets: the 10-year present value
(`AU_PV_I`) and the expected real interest-rate spread that drives the
exchange rate (`AU_PV_FRB`). Each is a linear combination of
current-quarter states whose coefficients are closed-form belief-VAR
present values. The 10-year sum’s coefficients are written out by the
builder from the reference’s companion. The exchange-rate sum is the
discounted FR-BDF real-rate differential on the same belief states,
except that its loading on the US output gap is derived in closed form
on the live US policy rule and US inflation law, and it also reads the
realised US inflation gap, a series outside the belief core. The rate
gap both sums load is the *realised* policy-rate gap, not the belief
state, so R0’s long rate and exchange rate follow the rule’s own
response to a shock. The 10-year sum is
``` math
\begin{equation}
  \label{eq:dd_expectations_pvi}
  \hat{\imath}^{10}_t \;=\; 0.03\,\hat{\imath}_t
    + 0.97\,\bigl(0.2062\,\hat{\imath}_t + h_{10}'\,b_t\bigr)
    + \bigl(\bar{\imath}_t - i^{ss}\bigr) + tp_t + \varepsilon^{10}_t,
\end{equation}
```
where $`\hat{\imath}^{10}_t`$ is the 10-year yield gap, the weights
$`0.03`$ and $`0.97`$ date the reference’s discounted sum on last
quarter’s states into the current quarter, $`h_{10}`$ collects the
loadings on the current belief states $`b_t`$ and on the two realised
price series of the inflation row, the neutral rate $`\bar{\imath}_t`$
passes through at one and $`tp_t`$ is the term premium. The current
policy-rate gap therefore enters with a total weight of about $`0.23`$.
The exchange-rate sum is the discounted sum, at $`0.92`$, of the
expected real interest-rate spread over the United States; it loads the
realised policy-rate gap at $`6.24`$ and the current US rate gap at
minus one. Second, the belief inflation state supplies *expected*
inflation in the real rates of the consumption target and of the
dwelling block (the house-price law, the user-cost trend and the
dwelling companion), as $`b^{\pi}_t + w_t`$, where the wedge $`w_t`$ is
the realised inflation gap less the belief state on history and on the
no-shock path in projection. Expected and realised inflation therefore
coincide until a shock moves realised inflation, and then expected
inflation moves only as far as the belief state does (disclosures 102
and 107). Third, the same expected inflation is the state the
consumption and dwelling expectation terms load in the slot of the
inflation gap, so that each expectation forecasts the object its target
reads. The present value of household income in the consumption target
(`AU_PV_YH`) does not read the belief states: it is $`0.5696`$ of the
lagged income ratio plus $`0.4304`$ of a permanent-income state that
smooths the ratio at $`0.95`$
(Section <a href="#sec:dd_households_consumption" data-reference-type="ref"
data-reference="sec:dd_households_consumption">5.1</a>). The fiscal
belief state moves in projection only by its own decay from the launch
quarter, because no published shock fires its innovation.

#### Why the layer is insulated, and what it costs.

The insulation is inherited from the reference, where it was introduced
to break a resonance specific to a small open economy: a belief VAR
whose policy row reproduced the model’s own rule closed the loop from
the rate gap through the exchange-rate present value, the exchange rate,
trade and the output gap back to the rule, and that loop was explosive.
Reading the present values off shadow states that no live rate or
activity gap drives removes the loop while leaving the forecasts
internally coherent. A second benefit is specific to the model of
record: because every R0 expectation is either a fixed linear
combination of realised states or a function of the belief states, the
backward model contains no forward variable at all and is solved period
by period without a terminal condition. The two financial present values
read the realised policy-rate gap of the current quarter, which closes
the loop again through one term; because the rule itself reads lagged
gaps, the rate is predetermined within the quarter, the belief VAR is
unchanged and still insulated, and the model with this term solves in
all three regimes.

The cost is that agents do not perceive most shocks as such. A live
shock moves the realised states, and through
(<a href="#eq:dd_expectations_pe" data-reference-type="ref"
data-reference="eq:dd_expectations_pe">[eq:dd_expectations_pe]</a>) the
PAC expectations one quarter later, but it reaches the belief-state legs
of the financial present values and of expected inflation only as far as
it moves the belief states: directly, when a belief innovation is fired
with it, or indirectly, through the realised price series of the
inflation row. The model fires a belief innovation for two drivers only:
a policy-rate innovation and an exchange-rate innovation are fired
jointly in the live equation and in the belief equation (the *partnered*
convention, the default of the scenario tool and the form of the
published policy-rate and exchange-rate shocks). Every other driver
leaves the belief states to their own laws (disclosure 8), which it
reaches only through the inflation row’s three realised series. The
realised rate gap in the two financial sums carries the rule’s path into
the long rate and the exchange rate whatever the convention; the partner
adds the belief system’s own propagation of the rate shock. Because the
sums read the current quarter, the R0 10-year yield moves in the quarter
of a rate shock.

## The PAC hosts: composite targets, minted loadings and growth neutrality

#### The host equation.

Six behavioural variables are PAC hosts: household consumption,
non-mining business investment, dwelling investment, mining investment,
market total hours and the non-mining value-added price. Each follows
``` math
\begin{equation}
  \label{eq:dd_expectations_host}
  \Delta y_t \;=\; \mathrm{ec}\,\bigl(y^{*}_{t-1} - y_{t-1}\bigr)
    + \sum_{j=1}^{m-1} a_j\,\Delta y_{t-j}
    + pe^{1}_t + \mathrm{GN}\,\Delta x^{1}_{t-1}
    + \sum_{k\ge2} \omega_k\, pe^{k}_t
    + \text{short-run legs} + \varepsilon_t ,
\end{equation}
```
where $`\mathrm{ec}`$ is the error-correction speed, the $`a_j`$ are
momentum lags (so that $`m-1`$ is the number of lags), $`x^{1}`$ is the
target’s trend component, $`\mathrm{GN}`$ the growth-neutrality
correction, the $`pe^{k}`$ are the expectation terms of
(<a href="#eq:dd_expectations_pe" data-reference-type="ref"
data-reference="eq:dd_expectations_pe">[eq:dd_expectations_pe]</a>) and
the $`\omega_k`$ the components’ belief weights. This is the form
Dynare’s PAC machinery writes from a block’s `pac_expectation` call ;
the derivation from the quadratic adjustment cost is in
Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>. The mining host has a single target
component, so its equation carries one expectation term and no
$`\omega_k`$.

#### Composite targets and the three kinds.

The target of each host is a *composite*, declared in the block’s
`pac_target_info`: an $`I(1)`$ trend component plus stationary gap
components, each with an auxiliary name for its expectation and a *kind*
that tells the mint what the agent forecasts. A component of kind `dd`
is a trend in differences: the agent forecasts its future growth. A
component of kind `ll` is a stationary level forecast in levels. A
component of kind `dl` is a level whose expectation forecasts its future
*changes*. The error-correction term always acts on the whole target;
the kinds govern only the expectation term. Every trend component is of
kind `dd`, and every gap component, and the mining host’s single level
target, is of kind `dl`; no host carries a component of kind `ll`.
Table <a href="#tab:dd_expectations_hosts" data-reference-type="ref"
data-reference="tab:dd_expectations_hosts">[tab:dd_expectations_hosts]</a>
lists every host’s components.

<div class="tabular">

@L2.6cmL6.4cmrL2.4cmr@ Host & Target components (kind) & ec & lags
$`a_j`$ & GN\
Consumption & permanent income `AU_HH_OCOR_L` (dd); rate gap,
expected-inflation gap, income ratio (dl) & 0.12 & 0.01 & $`+0.1251`$\
Non-mining bus. inv. & capital-consistent level `AU_IB_NM_O` (dd);
belief hat `AU_IB_NM_HAT` (dl) & 0.07 & 0.33, 0.11 & $`+0.0878`$\
Dwelling inv. & dwelling level `AU_IH_O` (dd); belief hat `AU_IH_HAT`
(dl) & 0.15 & 0.20 & $`+0.0569`$\
Mining inv. & cash-flow target `AU_IB_M_O`, a single component (dl) &
0.03 & 0.1970 & $`+0.2688`$\
Market hours & trend market hours `AU_L_O` (dd); belief hat `AU_L_HAT`
(dl) & 0.30 & 0.40, $`-0.0048`$, 0.0201 & $`-0.0034`$\
Non-mining VA price & markup over trend unit labour cost `AU_PQ_O` (dd);
belief hat `AU_PQ_HAT` (dl) & 0.05 & 0.5847 & $`+0.0343`$\

</div>

*Notes:* ec, lags and GN are the compiled values (`au_ecm_pac_*`,
`au_*_pac_L*`, `pac_*_pac_growth_neutrality_correction`). Every mint
uses the discount factor $`\beta=0.98`$. GN multiplies the lagged growth
of the `dd` component; for the mining host it multiplies the lagged
growth of effective labour. The dwelling speed is the optimum of the
host’s PAC-consistent likelihood profile with a linear target trend in
the fit (95 per cent set $`0.09`$–$`0.22`$) and its lag lies inside that
profile’s set. Consumption’s speed is calibrated at FR-BDF’s value
(disclosure 37), business investment’s at the top of its Australian
PAC-consistent interval with FR-BDF’s lags (disclosure 42), the price
host’s at FR-BDF’s value with its lag estimated conditional on it, the
mining host’s held at a calibrated value with its lag estimated
conditional on it, and the hours host’s speed and first lag are
calibrated. The block sections give each coefficient’s full provenance.

Only the dwelling host’s error-correction speed is estimated on
Australian data in this form; the others are calibrations. Where a block
estimates its host’s speed natively, the native fit printed in the block
report is slower than the carried speed, by a factor of about 1.3 to
2.3, and the mining host’s native speed is zero; the consumption block
carries no native fit. Because the speeds and lags enter the mint, they
also set the loadings $`h_k`$ and the growth-neutrality correction, so
that carried values shape the expectation terms as well as the error
correction.

#### Belief weights and the live target.

A host’s error correction reads its *live* target, while its expectation
term decomposes the *belief* target — the composite the mint sees — into
its components at their belief weights $`\omega_k`$. The two coincide in
the hours and price hosts, whose live targets are the trend component
plus the belief hat at its belief weight (one for hours, $`0.01`$ for
the price host); the hat carries the host’s own drivers. In the two
investment hosts the live target adds a capital-stock term the composite
does not carry: the business-investment target adds a Tobin’s-Q-type
capital gap and the dwelling target subtracts a term in dwelling capital
per unit of effective labour. The consumption host differs most. Its
belief target weights the rate gap and the expected-inflation gap at
$`\mp0.0115`$ and the income ratio at one; its live target replaces the
income ratio by the present value of realised income $`PV^{yh}`$, keeps
the same rate and expected-inflation terms, and adds three lagged
household balance-sheet stocks (net liquid assets, financial assets and
housing) and net foreign debt, level terms the belief target does not
carry. The income expectation closes part of that gap: besides its own
minted loading on the income ratio it loads the lagged deviations of the
ratio and the permanent-income state with coefficients computed from the
joint model, so that it forecasts the live $`PV^{yh}`$ rather than the
companion’s autoregression alone. This split between the
error-correction target and the forecast components is the ECB practice
the block files follow , and it has a consequence for the forward
regimes, discussed in
Section <a href="#sec:dd_expectations_regimes" data-reference-type="ref"
data-reference="sec:dd_expectations_regimes">3.3</a>.

#### Companions that follow the live laws.

Where a companion’s perceived law for a host’s own target differs from
the live equation it stands for, R0 and MCE disagree for a reason that
has nothing to do with expectations: MCE sees the live law and R0 sees
the companion’s. The companions therefore follow the live laws where the
live law is a member of the companion. The business-investment
companion’s user-cost law loads the policy-rate gap and carries the live
law’s own persistence; the hours companion’s hat law is forced through
an estimated Okun map on the unemployment gap, with the bridge from
percentage points to a fraction written out; the dwelling companion’s
hat law reads expected rather than realised inflation, as the live hat
does; and the consumption host’s inflation and income expectations read
the expected inflation and income present value the live target reads
(disclosures 71, 102 and 107).

#### Why the gap components are of kind `dl`.

With the error correction acting on the full target, a level expectation
of a gap (kind `ll`) pulls in the same direction as the error-correction
term on that same gap, so the gap is counted twice. A one-component
check makes the sign mechanical: for a mean-reverting component the
minted own-loading is positive under `ll` and negative under `dl`, and
the ratio of the expectation part to the error-correction part has the
sign of that loading. Kind `dl` is the PAC logic of a level target whose
expectation forecasts the target’s changes, and it removes the double
count. Every gap component in the model is of that kind, and the
own-loadings in
Table <a href="#tab:dd_expectations_hvec" data-reference-type="ref"
data-reference="tab:dd_expectations_hvec">[tab:dd_expectations_hvec]</a>
are all negative, as the kind requires. The full-MCE regime is untouched
by the choice, because that regime replaces the whole belief expectation
block
(Section <a href="#sec:dd_expectations_regimes" data-reference-type="ref"
data-reference="sec:dd_expectations_regimes">3.3</a>).

#### Minted loadings.

The loadings $`h_k`$ are *minted*: Dynare’s `pac.update.expectation`
computes them from the block’s belief VAR, the error-correction speed,
the lags and the discount factor, in the same session that estimates the
block, and the builder carries them into the joint model. There is no
separately stored copy that could drift from the companion that produced
it. The mint reads the speed, the lags, the discount and the companion,
and never the expression the error-correction term is pointed at; all
six minting units reproduce the reference’s frozen loadings to machine
precision on the reference’s own companions, and the loadings are
invariant to the host’s error-correction expression
(`auspac/blocks/step5_belief_layer_report.txt`). The constants of the
trend expectations of consumption, dwelling and business investment, and
of the mining expectation, are set so that the expectation supplies its
share of balanced-path growth.
Table <a href="#tab:dd_expectations_hvec" data-reference-type="ref"
data-reference="tab:dd_expectations_hvec">[tab:dd_expectations_hvec]</a>
reports the largest loadings of each host’s gap components; the full
vectors are listed in section 4 of the model description
(`documentation/AUSPAC_MODEL_DESCRIPTION.md`).

<div class="tabular">

@L4.4cmcL8.0cm@ Component & Kind & Own lagged state; largest other
loadings\
Consumption: rate gap & dl & $`-0.0495`$; non-mining gap $`+0.2491`$,
fiscal gap $`+0.0270`$, unemployment gap $`-0.0106`$\
Consumption: expected-inflation gap & dl & $`-0.1139`$; non-mining gap
$`+0.1620`$, dwellings gap $`+0.0560`$, mining gap $`+0.0289`$\
Consumption: income ratio & dl & $`-0.0257`$; no other companion
loading\
Business inv.: hat & dl & $`-0.0565`$; demand gap $`+0.0120`$, user-cost
gap $`-0.0068`$, rate gap $`-0.0017`$\
Dwelling inv.: hat & dl & $`-0.1044`$; non-mining gap $`+0.0287`$,
dwellings gap $`+0.0101`$, mining gap $`+0.0063`$\
Market hours: hat & dl & $`-0.1340`$; population trend growth
$`+0.3625`$, demand gap $`+0.0097`$, unemployment gap $`-0.0017`$\
VA price: hat & dl & $`-0.0483`$; non-mining gap $`+0.0140`$, dwellings
gap $`+0.0056`$, wage-inflation gap $`+0.0030`$\
Mining: cash-flow target & dl & $`-0.0300`$; commodity trend
$`+0.0235`$, commodity growth $`+0.0168`$, commodity gap $`+0.0110`$\

</div>

*Notes:* Compiled values of the `h_pac_*` parameters
(`documentation/AUSPAC_MODEL_DESCRIPTION.md`, section 4). Units are
those of each state; the unemployment and rate gaps are percent-class,
the output gaps fraction-class. “Demand gap” is the slot of the
non-mining output gap, which those two expectations read as the scaled
non-mining demand gap. The negative own loadings are the signature of
kind `dl`; the mining host’s own loading equals minus its
error-correction speed.

Two properties of these vectors are worth stating. First, because every
companion but mining’s contains the whole shared core, the loadings are
genuinely multivariate: the consumption rate-gap expectation, for
instance, loads the non-mining output gap as well as the rate gap
itself, since the perceived rate row
(<a href="#eq:dd_expectations_core_rate" data-reference-type="ref"
data-reference="eq:dd_expectations_core_rate">[eq:dd_expectations_core_rate]</a>)
responds to the belief unemployment gap and that, through the Okun row,
to activity. Second, the trend components’ expectations load only a
constant and, where the perceived trend law is an autoregression in
growth, the trend’s own lagged growth.

#### Growth neutrality.

On a balanced-growth path the host must grow with its trend, which
requires the coefficients on trend growth in
(<a href="#eq:dd_expectations_host" data-reference-type="ref"
data-reference="eq:dd_expectations_host">[eq:dd_expectations_host]</a>)
to sum to one. Dynare mints the correction $`\mathrm{GN}`$ that restores
the identity together with the loadings, and attaches it to the lagged
growth of the `dd` component
(Table <a href="#tab:dd_expectations_hosts" data-reference-type="ref"
data-reference="tab:dd_expectations_hosts">[tab:dd_expectations_hosts]</a>);
for the mining host, whose single target is a level, it is attached to
the lagged growth of effective labour, the target’s own trend
(Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>). The forward regime carries its own
version of the correction, described below.

## The three expectation regimes

The three regimes are not compile-time branches of one file, as they
were in the reference; they are three models generated from one. The
backward joint model (in `auspac/model/`, the file
`consumption_joint.mod`) is R0. The generator `build_joint_mce.m` parses
it and writes the MCE model (`consumption_joint_mce.mod`) and the HY
model (`consumption_joint_hyb.mod`) by substituting forward forms for
named expectation objects, reading every discount factor from the ported
object rather than typing it.
Table <a href="#tab:dd_expectations_regimes" data-reference-type="ref"
data-reference="tab:dd_expectations_regimes">[tab:dd_expectations_regimes]</a>
summarises which objects change.

<div class="tabular">

@L3.6cmL3.5cmL3.3cmL3.9cm@ Object & R0 (backward) & HY (hybrid) & MCE
(full)\
PAC host expectations (six hosts) & belief loadings on lagged states,
with GN & as R0 & one-lead recursion on the live target; its own GN term
in four hosts\
10-year yield & belief present value on current-quarter states and the
realised rate gap, plus neutral rate and term premium & 40-quarter
average of future cash-rate gaps and neutral rates, plus term premium &
as HY\
Expected real rate spread (exchange rate) & belief present value on
current-quarter states and the realised rate gap & forward recursion,
discount 0.92 & as HY\
Income present value (consumption target) & realised income ratio and a
permanent-income state & as R0 & forward recursion, discount 0.95\
Expected inflation (consumption and dwelling real rates) & belief
inflation state plus a reference wedge & as R0 & model-consistent
inflation\
Solution & period by period, no terminal condition & perfect foresight,
$`T=200`$ & perfect foresight, $`T=200`$\

</div>

*Notes:* Read from the generated files. The wage-slack term is not a
present value in any regime: it reads the lagged unemployment gap
directly. The belief states keep their laws in every regime; in MCE
nothing live reads them.

#### R0: backward, the forecasting mode.

In R0 the PAC expectations
(<a href="#eq:dd_expectations_pe" data-reference-type="ref"
data-reference="eq:dd_expectations_pe">[eq:dd_expectations_pe]</a>) are
belief-layer forecasts, the two financial present-value sums read the
belief states and the realised rate gap of the current quarter, the
income present value reads realised income, and expected inflation in
the real rates is the belief inflation state plus its wedge. The model
has no lead, and Dynare’s `simul_backward_model` solves it quarter by
quarter from the data-launched baseline
`auspac/parity/auspac_baseline.m`, with residuals inverted on history
and carried forward as add-factors. Forecasts run in this regime, as do
scenarios and optimal-control runs that name it; backward expectations
are also the ECB-BASE default . Its stability evidence is measured
reversion and exact long-run neutrality rather than an eigenvalue test
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

#### MCE: the one-lead recursion.

In MCE the whole backward expectation block of each host — every
$`pe^{k}`$ and the minted growth-neutrality term — is replaced by one
forward recursion on the host’s live target,
``` math
\begin{equation}
  \label{eq:dd_expectations_mce}
  \mathrm{PE}_t \;=\; (1-\mathrm{ec})\,\beta\,\mathrm{PE}_{t+1}
    \;+\; \mathrm{ec}\,\bigl(y^{*}_t - y^{*}_{t-1}\bigr), \qquad \beta = 0.98,
\end{equation}
```
the reference’s own full-MCE recursion (`PE_MCE_*` in the generated
file), which the project treats as a closed design choice. Under a
permanent rise $`g`$ in target growth the recursion settles at
$`\mathrm{ec}\,g/[1-\beta(1-\mathrm{ec})]`$, so homogeneity requires a
growth-neutrality loading of its own,
``` math
\begin{equation}
  \label{eq:dd_expectations_mce_gn}
  \mathrm{GN}^{mce} \;=\; 1 - \sum_{j} a_j - \frac{\mathrm{ec}}{1-\beta(1-\mathrm{ec})},
\end{equation}
```
on the lagged growth of the same trend the backward term reads. The four
spending hosts — consumption, business, dwelling and mining investment —
carry it (consumption’s also nets the weight of its wage-bill growth
leg); the hours host carries none, because its trend moves with
non-market employment (disclosure 100); and in the price host the same
condition sets the coefficient of the target-path inflation term, which
the backward value would otherwise double-count. The financial objects
go forward as in HY below, expected inflation in the consumption target
becomes next quarter’s model-consistent inflation and in the dwelling
block the model-consistent expectation formed a quarter earlier
(disclosure 84), and the income present value becomes the forward
recursion
$`PV^{yh}_t = (1-\beta_c)\,\widehat{yh}_t + \beta_c\,PV^{yh}_{t+1}`$
with $`\beta_c=0.95`$. The model is then solved by perfect foresight
over $`T=200`$ quarters with a terminal condition derived once at
$`2T=400`$ (`pf_solve_auspac.m`), every solve walled at a relative
residual of $`10^{-10}`$
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

Equation (<a href="#eq:dd_expectations_mce" data-reference-type="ref"
data-reference="eq:dd_expectations_mce">[eq:dd_expectations_mce]</a>) is
exact for a host with no momentum lag. The shipped hosts have between
one and three lags, for which Dynare’s native PAC form under
model-consistent expectations is of order $`m`$ on the mint’s
components, with `dd` and `dl` components differenced. The two forms
differ for three reasons: the one-lead form forecasts the live target
where the native form forecasts only the mint’s components (the
belief-weight split above), its root ignores the momentum lags, and its
growth-neutrality loading is the closed form
(<a href="#eq:dd_expectations_mce_gn" data-reference-type="ref"
data-reference="eq:dd_expectations_mce_gn">[eq:dd_expectations_mce_gn]</a>)
rather than the minted one. The size of the difference is measured by
substituting both forms along the solved MCE paths; that comparison
bounds the shortcut without re-solving the model under the native form,
so it does not measure its full general-equilibrium effect, and the MCE
columns of every regime table carry it as a caveat (disclosure 9).

#### HY: financial markets forward.

The hybrid regime keeps every PAC host on its belief expectations, and
the income present value and expected inflation in their R0 forms, and
makes the two financial objects forward-looking. The 10-year yield
becomes the expectations-hypothesis average of the model-consistent
cash-rate gap and neutral-rate paths over $`H=40`$ quarters, plus the
term premium. The expected real rate spread becomes the forward
recursion
``` math
\begin{equation}
  \label{eq:dd_expectations_frb}
  PV^{r}_t \;=\; \bigl(\hat{\imath}_t - \hat{\imath}^{us}_t\bigr)
    - \bigl(\pi_{t+1}-\pi^{tar}_{t+1}\bigr) + \hat{\pi}^{us}_{t+1} - \bar{f}_t
    + 0.92\,PV^{r}_{t+1},
\end{equation}
```
the discounted sum of FR-BDF’s real interest-rate differential, where
$`\hat{\imath}^{us}`$ and $`\hat{\pi}^{us}`$ are the US rate and
inflation gaps and the reference flow $`\bar{f}_t`$ makes the sum zero
on history and on the no-shock path, so that the recursion is in gap
form (in R0 the same reference is subtracted from the belief sum
instead). In every regime the real exchange-rate gap adjusts partially
towards minus this gap-form sum,
$`s_t = 0.775\,s_{t-1} - 0.225\,PV^{r}_t + \ldots`$, at the gap law’s
estimated persistence, together with a commodity-cycle leg and a premium
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>; disclosure 95). The business
user cost’s rate leg is three quarters the 10-year yield and one quarter
the cash rate, so it becomes forward-looking through the yield. MCE
carries the same two financial substitutions. The regime is solved by
perfect foresight with a ramp warm start (`pf_solve_ramp.m`).

#### Deviations only.

A forward regime’s no-shock path is not a forecast. Each forward
regime’s no-shock drift is its own: the recursion
(<a href="#eq:dd_expectations_mce" data-reference-type="ref"
data-reference="eq:dd_expectations_mce">[eq:dd_expectations_mce]</a>)
and its growth-neutrality loading differ from the backward hosts’ minted
terms, so the no-shock expectation terms differ in level from the
backward ones; the terminal condition is a fixed point of the regime’s
own drift; and the MCE and HY no-shock paths use different baseline
calibrations (disclosure 9). A difference between a shocked and a
no-shock path solved on the same baseline cancels all of that. Every MCE
and HY result in this paper, and every forward scenario, is therefore
published as a deviation from that regime’s own no-shock path, never as
a level and without uncertainty bands. A conditioned path in a forward
regime is announced at launch and fully believed, or a sequence of
one-quarter surprises each believed when it arrives, or partially
credible, with agents expecting a fixed fraction of the announced path
for the quarters still to come; on a 100 bp rise held four quarters in
MCE the announced and surprise GDP paths differ by at most $`0.03`$
percentage points (disclosure 9). Perfect foresight finds a path; it
does not certify that the path is unique, and no determinacy claim is
made for either forward regime
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

## The regimes compared on a monetary tightening

Table <a href="#tab:dd_expectations_monetary" data-reference-type="ref"
data-reference="tab:dd_expectations_monetary">1</a> reads the response
to a one-quarter 100 bp rise in the cash rate in the three regimes from
the class table; the full comparison across the standard shocks, with
the class bands and their sources, is in
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>. The bands are comparisons, not
requirements.

<div id="tab:dd_expectations_monetary">

| Variable | Class band | R0 | MCE | HY |
|:---|:--:|---:|---:|---:|
| GDP (%) | $`-0.68`$ to $`-0.147`$ | $`-0.32`$ | $`-0.31`$ | $`-0.34`$ |
| Consumption (%) | $`-0.30`$ to $`-0.12`$ | $`-0.27`$ | $`-0.25`$ | $`-0.28`$ |
| Business investment (%) | $`-3.3`$ to $`-0.67`$ | $`-1.34`$ | $`-1.18`$ | $`-1.39`$ |
| Unemployment rate (pp) | $`0.11`$ to $`0.22`$ | $`+0.12`$ | $`+0.20`$ | $`+0.12`$ |
| CPI inflation, year-ended (pp) | $`-0.157`$ to $`-0.054`$ | $`-0.20^{\dagger}`$ | $`-0.25^{\dagger}`$ | $`-0.21^{\dagger}`$ |
| Real exchange rate (%) | $`-2.4`$ to $`-0.4`$ | $`-0.87`$ | $`-0.90`$ | $`-0.98`$ |
| 10-year yield (pp, annualised) | $`0.108`$ to $`0.275`$ | $`+0.23`$ | $`+0.21`$ | $`+0.22`$ |

A 100 bp policy-rate shock in the three regimes (extremum of the
response)

</div>

*Notes:* `auspac/probes/class_table_report.txt`, block `eps_i`; MCE is
the report’s PF column. $`^{\dagger}`$ outside the class band. The
forward regimes’ figures are deviations from their own no-shock paths. A
negative real exchange rate is an appreciation.

The regimes agree on sign everywhere and differ in timing and depth. The
10-year yield jumps in the impact quarter in all three regimes, to about
$`+0.23`$ percentage points in R0, $`+0.21`$ in MCE and $`+0.22`$ in HY,
all inside the class band: in R0 because the belief present value reads
the current rate gap, in the forward regimes because the 40-quarter
average reads the rule’s expected path. The real exchange rate
appreciates by about $`0.9`$ per cent in R0 and MCE and $`1.0`$ per cent
in HY. GDP falls by about $`0.32`$ per cent in R0, $`0.31`$ in MCE and
$`0.34`$ in HY, all inside the class band. HY’s departures from R0 in
the domestic aggregates are small (GDP $`-0.34`$ against $`-0.32`$ per
cent, business investment $`-1.39`$ against $`-1.34`$ per cent); its
largest departure is in the real exchange rate ($`-0.98`$ against
$`-0.87`$ per cent). That HY’s forward financial block, the forward
exchange rate and the forward 10-year yield in the business-investment
user cost, is what deepens it is an inference from the regime’s
construction, not a decomposition. MCE has the shallowest investment
fall and the largest unemployment rise ($`+0.20`$ percentage points,
against $`+0.12`$ in the other two), with the earliest peak. Consumption
and unemployment are inside their class bands in every regime.
Year-ended CPI inflation falls by more than the class band in every
regime, by about $`0.04`$ percentage points beyond its edge in R0,
$`0.09`$ in MCE and $`0.05`$ in HY; the archived reference’s own
response lies outside the band on the same side ($`-0.27`$ percentage
points). The fall runs through the activity term of the market price
law, calibrated to FR-BDF because the Australian estimate is
wrong-signed and unidentified, which is the model’s main monetary
channel to prices (disclosure 3).

## Relation to the feature reference

The model of record keeps the reference’s expectation economics and
changes their machinery
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>). It keeps the insulated belief
VAR with every coefficient, the closed-form belief present values of the
financial objects, the discount factors ($`0.98`$ for the PAC hosts and
$`0.95`$ for permanent income) and the one-lead MCE recursion. It
changes five things. The expectation loadings are minted at build time
inside each block rather than pasted into the model as literals checked
by a synchronisation procedure, and each host’s companion other than
mining’s is the full shared core plus its own target laws, so the
loadings are multivariate. The PAC targets are composites in the dd
form, with an explicit kind per component, and every gap component is
forecast in changes rather than levels, which removes a double count the
level form carries. The regimes are three generated models solved
without a steady state — R0 backward and the forward two by perfect
foresight — rather than one model linearised and gated by Blanchard–Kahn
conditions under a compile-time flag, and the MCE recursion carries a
growth-neutrality loading of its own in four hosts. The backward regime
is brought closer to the live model where a difference from MCE had
nothing to do with expectations: R0’s financial present values read the
realised policy-rate gap of the current quarter, the consumption
target’s income present value reads realised income with a
permanent-income state, real rates are deflated by expected rather than
current inflation, and the companions follow the live laws they stand
for. And the exchange rate reads FR-BDF’s discounted real interest-rate
differential by partial adjustment, rather than the reference’s
calibrated UIP loading on a nominal differential. It drops two things:
the Phillips row’s non-mining deflator leg, which the database cannot
supply, and the reference’s uniqueness certificate for its forward
regimes, for which perfect foresight has no counterpart.

# Supply Side and Potential Output

The supply side of AUSPAC determines three objects that the behavioural
blocks read: potential output, which anchors the output gap and the
long-run levels of the demand components; trend employment and the
NAIRU, which anchor the labour market; and a five-way industry partition
of value added, which ties the production side to expenditure GDP
exactly. Unlike the demand blocks, the supply block contains no
polynomial-adjustment-cost host. Its equations are trend definitions, a
production function, capital accumulation laws, stationary gap processes
and accounting identities. Expectations reach potential output only
indirectly, through the capital stock that the PAC investment hosts of
Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a> accumulate; the supply block
itself is identical in the three expectation regimes. The compiled model
lists sixty-four equations under the supply block; the national-accounts
identities that aggregate value added, which the model description lists
as a separate group, are set out in
Section <a href="#sec:dd_supply_identities" data-reference-type="ref"
data-reference="sec:dd_supply_identities">4.5</a>.

Potential output is a constant-elasticity-of-substitution (CES)
production function in the total capital stock and trend effective
labour, in the FR-BDF tradition . Capital accumulates the model’s own
investment, so potential is endogenous and reads *actual* capital; a
demand shock that moves investment moves potential for a while
(disclosure 22). Labour enters as trend hours times labour efficiency
times the employment rate at the NAIRU. Each of these trends is an
exogenous input built in the data layer and projected in the baseline;
none bends to the cycle.

## Trend Labour Input, the NAIRU and the Unemployment Gap

Let $`n^s_t`$ (`AU_NSUP_L`) be the log of the trend labour force in
persons, $`l^s_t`$ (`AU_LSUP_L`) the log of trend labour supply in hours
(the data layer builds it as $`n^s_t`$ plus log trend hours per head),
and $`e_t`$ (`AU_EFF_L`) the log of labour-augmenting efficiency, a
deterministic trend with breaks. With $`\bar{u}^{e}_t`$ the effective
NAIRU in per cent, trend effective labour $`\ell_t`$ (`AU_ELS_L`) and
trend employment $`n^*_t`$ (`AU_NSTAR_L`) are
``` math
\begin{equation}
\ell_t = l^s_t + e_t + \ln\!\bigl(1 - \bar{u}^{e}_t/100\bigr), \qquad
n^*_t = n^s_t + \ln\!\bigl(1 - \bar{u}^{e}_t/100\bigr),
\label{eq:dd_supply_els}
\end{equation}
```
and trend labour productivity per head is $`e_t + l^s_t - n^s_t`$
(`AU_PROD_LAB`), the object that the wage block’s productivity term and
the value-added price target read
(Sections <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>
and <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). The employment-rate margin is the
exact logarithm, not its linearisation.

The effective NAIRU is the sum of a data trend and a stationary gap:
``` math
\begin{equation}
\bar{u}^{e}_t = \bar{u}_t + \tilde u^*_t, \qquad
\tilde u^*_t = \rho_{u^*}\,\tilde u^*_{t-1} + \varepsilon^{u^*}_t ,
\label{eq:dd_supply_nairu}
\end{equation}
```
where $`\bar{u}_t`$ (`AU_UBAR`) is the full-history two-sided
Hodrick–Prescott trend of the unemployment rate ($`\lambda = 10^5`$) and
$`\tilde u^*_t`$ (`AU_USTAR_GAP`) is the reference’s AR process with
$`\rho_{u^*} = 0.97`$, zero on history. The NAIRU is therefore a trend
of the unemployment rate, not a structural object, and is presented as
such. We built and measured two structural constructions before making
this choice. A wage-Phillips-curve NAIRU estimated as an unobserved
state by maximum likelihood piled up at a near-zero signal-to-noise
ratio and returned a constant, the flatness of the Australian wage
Phillips curve reappearing from another direction. An Okun-identified
NAIRU was degenerate, because the NAIRU re-enters potential through the
employment-rate margin in
<a href="#eq:dd_supply_els" data-reference-type="eqref"
data-reference="eq:dd_supply_els">[eq:dd_supply_els]</a>, so a NAIRU
identified from the output gap has no independent content. A two-sided
trend avoids the end-of-sample bias of a one-sided trailing mean, which
we measured at 0.68 percentage points.

The unemployment gap is an accounting identity rather than an estimated
Okun law. With $`N_t`$ (`AU_N`) total employment and $`\widehat{lfp}_t`$
(`AU_LFP_GAP`) the cyclical participation gap,
``` math
\begin{align}
\hat{u}_t &= 100\,\bigl(1-\bar{u}^{e}_t/100\bigr)\Bigl[1 - \exp\!\bigl(\ln N_t - n^*_t - \phi_{lfp}\,\widehat{lfp}_t\bigr)\Bigr]
  + \varepsilon^{u}_t, \qquad u_t = \bar{u}^{e}_t + \hat{u}_t, \label{eq:dd_supply_ugap}\\
\widehat{lfp}_t &= \rho_{lfp}\,\widehat{lfp}_{t-1} + \alpha_{lfp,u}\,\hat{u}_{t-1}/100 + \varepsilon^{lfp}_t .
  \label{eq:dd_supply_lfp}
\end{align}
```
To first order <a href="#eq:dd_supply_ugap" data-reference-type="eqref"
data-reference="eq:dd_supply_ugap">[eq:dd_supply_ugap]</a> is
$`(1-\bar{u}^e/100)`$ times the reference’s linear form
$`\phi_{lfp}\widehat{lfp} - (\ln N - n^*)`$ in percentage points; the dd
model takes the exact form. Participation responds to lagged slack as a
discouraged-worker effect ($`\rho_{lfp} = 0.85`$,
$`\alpha_{lfp,u} = -0.15`$, $`\phi_{lfp} = 0.5`$, all ported;
$`\phi_{lfp}`$ was estimated in the reference). The history of the
unemployment rate is the ABS rate, so the history of $`\hat{u}`$ is the
observed rate less the NAIRU, and the identity carries a residual on
history for what employment and participation do not account for (at
most 0.87 points, standard deviation 0.35; zero in simulation, where the
identity determines the gap; disclosure 28). The CES base quarter is
chosen on the identity’s gap. The unemployment gap is read by the policy
rule
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>), the price block’s
belief state, household transfers, the participation law
<a href="#eq:dd_supply_lfp" data-reference-type="eqref"
data-reference="eq:dd_supply_lfp">[eq:dd_supply_lfp]</a> and the belief
states behind the PAC expectations; a NAIRU shock is therefore
transmitted both through the employment-rate margin of potential and
through the gap.

The cyclical split of labour input between heads and hours enters
through the employment block
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>). Its host is market total hours,
whose target carries the full cyclical labour requirement. Hours per
worker (`AU_H_GAP`) follow the output gap of the same quarter by their
own law, whose persistence is estimated and whose slope is calibrated at
the data’s point estimate. Market heads are total market hours divided
by trend hours per head, the hours-per-worker gap and the market
sector’s relative hours per worker. The reference’s trend-participation
and trend-hours gaps are ported as equations but deliberately not wired
into $`\ell_t`$: $`l^s_t`$ already carries trend hours, and wiring them
would count hours twice.

## Capital Stocks

Capital is held in billions of chained dollars, as are the investment
flows, so the perpetual-inventory laws carry no unit bridge:
``` math
\begin{align}
K^{B,\mathrm{nm}}_t &= I^{B,\mathrm{nm}}_t + (1-\delta_k)\,K^{B,\mathrm{nm}}_{t-1} + \varepsilon^{KBnm}_t, &
K^{B,\mathrm{ag}}_t &= e^{g^{sc}_t}I^{B,\mathrm{ag}}_t + (1-\delta_k)\,K^{B,\mathrm{ag}}_{t-1} + \varepsilon^{KBag}_t, \nonumber\\
K^B_t &= K^{B,\mathrm{nm}}_t + e^{k^\mathrm{m}_t} + K^{B,\mathrm{ag}}_t + \varepsilon^{KB}_t, &
K^H_t &= I^H_t + (1-\delta_h)\,K^H_{t-1} + \varepsilon^{KH}_t, \qquad K_t = K^B_t + K^H_t,
\label{eq:dd_supply_capital}
\end{align}
```
where $`I^{B,\mathrm{nm}}`$ (`AU_IB_NM`) and $`I^{B,\mathrm{m}}`$
(`AU_IB_M`) are non-mining and mining business investment and $`I^H`$
(`AU_IH`) dwelling investment, each a PAC host of
Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>, and $`I^{B,\mathrm{ag}}`$
(`AU_IB_AG`) is farm business investment, an exogenous path whose stock
is the farm slice of market capital. The farm flow is scaled by
$`e^{g^{sc}_t}`$, the scale factor of
<a href="#eq:dd_supply_gsc" data-reference-type="eqref"
data-reference="eq:dd_supply_gsc">[eq:dd_supply_gsc]</a> below, so that
it grows with the economy’s effective labour after a supply shock. The
business stock is the sum of the non-mining, mining and farm stocks,
with mining capital $`k^\mathrm{m}_t`$ (`AU_KM_L`) the log level
accumulated from the growth law below. The quarterly depreciation rates
$`\delta_k = 0.0134`$ and $`\delta_h = 0.00718`$ are the reference’s
values. On history the business, dwelling and non-mining stocks equal
the published ABS sector capital stocks at every June benchmark
(disclosure 28); the residuals of
<a href="#eq:dd_supply_capital" data-reference-type="eqref"
data-reference="eq:dd_supply_capital">[eq:dd_supply_capital]</a> are
zero in simulation. The total stock $`K_t`$ (`AU_K`) enters aggregate
potential; the non-mining business stock $`K^{B,\mathrm{nm}}_t`$
(`AU_KB_NM`) enters the non-mining-market sector’s potential
(Section <a href="#sec:dd_supply_sectors" data-reference-type="ref"
data-reference="sec:dd_supply_sectors">4.4</a>) and the non-mining
investment target. Mining capital is carried in growth form for the
capacity chain: the de-drifted growth rate
$`\Delta\tilde k^\mathrm{m}_t`$ (`AU_DLN_KM`) is the perpetual-inventory
law linearised around the mining balanced-growth path,
``` math
\begin{equation}
\Delta\tilde k^\mathrm{m}_t = \bigl(1-\delta_\mathrm{m}- g_{km}/100\bigr)\Delta\tilde k^\mathrm{m}_{t-1}
  + \bigl(g_{km}/100 + \delta_\mathrm{m}\bigr)\bigl(\Delta\ln I^{B,\mathrm{m}}_t - g_{km}/100\bigr) + \varepsilon^{km}_t, \qquad
k^\mathrm{m}_t = k^\mathrm{m}_{t-1} + g_{km}/100 + \Delta\tilde k^\mathrm{m}_t ,
\label{eq:dd_supply_km}
\end{equation}
```
with $`\delta_\mathrm{m}= 0.0154`$ (ported) and $`g_{km}`$ the model’s
balanced-growth rate, the RBA’s labour-efficiency growth assumption plus
the derived growth of trend labour supply (0.5537 per cent per quarter
at this vintage). The residual lets mining capital follow the ABS mining
stock on history and is zero in simulation. Mining capital feeds back on
mining investment through a capital-stock gap in the host
(Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>).

## The CES Technology and Potential Output

Potential output $`y^*_t`$ (`AU_YSTAR_L`, log level) is a normalised CES
in total capital and trend effective labour, carried in its exact
nonlinear form:
``` math
\begin{equation}
y^*_t = \ell_t + \gamma_\ell + \frac{\sigma}{\sigma-1}\,
  \ln\!\Bigl[\,1 - \alpha + \alpha\exp\!\Bigl(\frac{\sigma-1}{\sigma}\bigl(\ln K_t - \ell_t\bigr)\Bigr)\Bigr],
\qquad \hat{y}_t = \ln Y_t - y^*_t + \varepsilon^{y}_t ,
\label{eq:dd_supply_ces}
\end{equation}
```
where $`Y_t`$ (`AU_YER`) is expenditure GDP and $`\hat{y}_t`$
(`AU_Y_GAP`) the output gap, a fraction (0.01 is one per cent).
Technology is labour-augmenting: efficiency sits inside $`\ell_t`$, so a
permanent rise in $`e_t`$ raises potential one-for-one once capital has
adjusted, with no capital-deepening overshoot. The substitution
elasticity $`\sigma = 0.5366`$ (`au_ces_sigma`) and the capital share
$`\alpha = 0.35`$ (`au_ces_alpha`) are the reference’s non-mining-market
pair, imposed; the reference’s estimation of $`\sigma`$ on a
domestic-demand deflator is documented in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>. They are not re-estimated in the
dd model, and the separate aggregate labour first-order-condition
estimate is kept only as a comparator. The level constant
$`\gamma_\ell`$ (`au_ces_gamma_l` $`= -2.4698`$ at this vintage) is a
normalisation: it sets capital equal to effective labour, in the CES
units, at a base quarter chosen as the quarter closest to potential, and
it is re-derived from the data at every vintage. The base quarter is
chosen structurally rather than to centre the gap, so the gate’s wall
that the output gap be mean-zero and driftless on history is a genuine
test. The CES identity is re-derived on the data before the model runs,
with a zero maximum discrepancy in the block report, and a separate wall
verifies that <a href="#eq:dd_supply_ces" data-reference-type="eqref"
data-reference="eq:dd_supply_ces">[eq:dd_supply_ces]</a> holds end to
end through the simulation.

Trend productivity per worker is $`y^*_t - n^*_t`$ (`AU_PROD_TR`), a
reporting object. Potential output is read by the household block’s
potential-income measure, the government consumption and investment
targets and the non-market sector’s potential, the inventory identity,
the capital-deepening term of the value-added price target (potential
per unit of effective labour) and the output gap. The gap itself is read
widely: by consumption and dwelling investment, the hours-per-worker
law, the inventory stock, the fiscal block’s tax gaps and balances, and
household financial wealth; the house-price law and the term premium
carry it at a zero loading.

## The Five-Way Industry Partition

Real gross value added is partitioned into mining ($`\mathrm{m}`$), the
non-mining market sector ($`\mathrm{nm}`$), the non-market sector
($`\mathrm{nmk}`$), ownership of dwellings ($`\mathrm{dw}`$) and
agriculture ($`\mathrm{ag}`$). Each sector output $`Q^j_t`$ is a level
in billions of dollars; four are built from a capacity and a stationary
gap, and the non-mining market sector is the residual that makes the
partition add up to expenditure GDP exactly. Each carries an exogenous
add-factor $`a^j_t`$ (`AU_QADJ_*`) that holds history. The sector gaps
carry the measured sector cycle on history, the Hodrick–Prescott cycle
of sector output less its capacity, through residuals that are zero in
simulation (disclosure 28).

#### Mining.

Mining value added is capacity plus a utilisation gap:
``` math
\begin{align}
\ln Q^\mathrm{m}_t &= \hat{q}^\mathrm{m}_t + c^\mathrm{m}_t + (1-\chi_\mathrm{m})\,\bar{q}^\mathrm{m}_t + \chi_\mathrm{m}\,\ell_t + a^\mathrm{m}_t, \qquad
c^\mathrm{m}_t = c^\mathrm{m}_{t-1} + \kappa^{qk}_\mathrm{m}\sum_{j=4}^{16} w_j\,\Delta\tilde k^\mathrm{m}_{t-j}, \label{eq:dd_supply_mining}\\
\hat{q}^\mathrm{m}_t &= \rho_{qm}\,\hat{q}^\mathrm{m}_{t-1} + \psi_{qm}\,\bigl(p^{com}_t - \bar{p}^{com}_t\bigr)
  + \psi_{qm,wd}\,\hat{y}^{us}_{t-1}/100 + \varepsilon^{qm}_t . \label{eq:dd_supply_qmgap}
\end{align}
```
The capacity cycle $`c^\mathrm{m}_t`$ (`AU_QNM_CYC`) cumulates lagged
de-drifted mining capital growth through a time-to-build distribution
with weights $`w_4,\dots,w_{16}`$ summing to one (peak at lag four, mean
lag about 7.8 quarters), at the reproducible-capital elasticity
$`\kappa^{qk}_\mathrm{m}= 0.51`$. The complementary effective-labour leg
carries $`\chi_\mathrm{m}= 0.49 = 1-\kappa^{qk}_\mathrm{m}`$, so capital
and labour enter at constant-returns shares and a permanent rise in
effective labour raises mining output one-for-one at a constant capital
ratio; $`\bar{q}^\mathrm{m}_t`$ (`AU_QM_TREND`) is the exogenous trend
of mining output. Utilisation does not respond to the commodity-price
gap in the short run ($`\psi_{qm} = 0`$, supply-constrained) but is
rationed by world activity ($`\psi_{qm,wd} = 0.1987`$,
$`\rho_{qm} = 0.6352`$). Every coefficient in
<a href="#eq:dd_supply_mining" data-reference-type="eqref"
data-reference="eq:dd_supply_mining">[eq:dd_supply_mining]</a>–<a href="#eq:dd_supply_qmgap" data-reference-type="eqref"
data-reference="eq:dd_supply_qmgap">[eq:dd_supply_qmgap]</a> is ported
from the reference, where the capacity elasticity, the time-to-build
weights and the world-demand loading were estimated
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>); none is re-estimated here.
Mining investment, the PAC host that feeds
<a href="#eq:dd_supply_km" data-reference-type="eqref"
data-reference="eq:dd_supply_km">[eq:dd_supply_km]</a>, is driven by the
commodity price in Australian dollars: the world commodity price
$`p^{com}_t`$ (`AU_PCOM_L`) converted at the real exchange rate. The
world price error-corrects at $`\lambda_{pcom} = 0.1`$ to a driftless
random-walk trend $`\bar{p}^{com}_t`$ (`AU_PCOM_BAR`), around which its
growth follows an AR process driven by the US and China activity gaps;
the permanent terms-of-trade shock moves the trend and the observed
level together. Mining investment is described in
Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>; mining capacity also sets
resource export volumes
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

#### Ownership of dwellings and agriculture.

``` math
\begin{align}
\ln Q^\mathrm{dw}_t &= \hat{y}^\mathrm{dw}_t + \kappa_{qh}\ln K^H_{t-1} + (1-\kappa_{qh})\,\ell_t + a^\mathrm{dw}_t, &
\hat{y}^\mathrm{dw}_t &= \rho_{dw}\,\hat{y}^\mathrm{dw}_{t-1} + \beta_{dw,c}\,\hat{y}^{\mathrm{nm},dem}_{t-1} + \varepsilon^{dw}_t, \nonumber\\
\ln Q^\mathrm{ag}_t &= \ell_t + \hat{y}^\mathrm{ag}_t + a^\mathrm{ag}_t, &
\hat{y}^\mathrm{ag}_t &= \rho_{ag}\,\hat{y}^\mathrm{ag}_{t-1} + \varepsilon^{ag}_t .
\label{eq:dd_supply_dwag}
\end{align}
```
Dwelling services are produced by the dwelling stock alone:
$`\kappa_{qh} = 1`$ is imposed, on the argument that ownership of
dwellings is pure capital with no labour input (the reference used
0.95). The utilisation gap is near-acyclical ($`\rho_{dw} = 0.945`$,
$`\beta_{dw,c} = 0.053`$, ported). Agriculture trends with effective
labour and carries an acyclical weather gap ($`\rho_{ag} = 0.6766`$,
ported).

#### The non-market sector.

Non-market output is its potential plus a demand gap scaled to sector
units; its potential reads lagged aggregate potential and public
capital, and its demand is the non-market content of the expenditure
components, farm investment and farm exports included. Because the
demand gap is measured against the same potential, the potential level
cancels, so non-market output equals its demand content; non-market
potential matters through the anchor of government consumption. Both
belong to the fiscal block
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). The supply block
carries a separate stationary non-market gap state, read by the PAC
expectations, whose law is estimated on Australian data: persistence
$`\rho_{nmk} = 0.136`$, a loading of $`-0.256`$ on the lagged market
demand gap, and the reference’s loading of 0.08 on the US activity gap.

#### The non-mining market sector.

Non-mining market value added $`Q^\mathrm{nm}_t`$ (`AU_Q_NM`) is the
residual of expenditure GDP after net taxes on products $`TLS_t`$, the
statistical discrepancy $`SD_t`$ and the four other sectors. Its
potential is the same CES evaluated on the non-mining business stock and
on the market sector’s share of effective labour, plus a world-demand
capacity leg:
``` math
\begin{align}
Q^\mathrm{nm}_t &= Y_t - TLS_t - SD_t - Q^\mathrm{m}_t - Q^\mathrm{nmk}_t - Q^\mathrm{dw}_t - Q^\mathrm{ag}_t, \label{eq:dd_supply_qnm}\\
q^{N,\mathrm{nm}}_t &= \ell^{mkt}_t + \gamma_\ell + \frac{\sigma}{\sigma-1}\ln\!\Bigl[1-\alpha+\alpha\exp\!\Bigl(\frac{\sigma-1}{\sigma}
  \bigl(\ln K^{B,\mathrm{nm}}_t - \ell^{mkt}_t - k_0\bigr)\Bigr)\Bigr] + \kappa_{xq}\,w^{cap}_t, \label{eq:dd_supply_qnnm}\\
\ell^{mkt}_t &= \ell_t + \bigl(n^{*,mkt}_{t-1} - n^*_{t-1} - \bar{s}^{mkt}_t\bigr), \nonumber\\
\hat{y}^{\mathrm{nm},dem}_t &= w^{QN}_\mathrm{nm}\,\bigl(\ln Q^\mathrm{nm}_t - q^{N,\mathrm{nm}}_t - a^\mathrm{nm}_t\bigr). \label{eq:dd_supply_ynmdem}
\end{align}
```
The market sector’s effective labour $`\ell^{mkt}_t`$ adds to trend
effective labour the lagged log share of trend heads left to the market
sector once mining, non-market and farm heads are taken (the trend
market employment $`n^{*,mkt}`$ of
<a href="#eq:dd_supply_emp" data-reference-type="eqref"
data-reference="eq:dd_supply_emp">[eq:dd_supply_emp]</a> below),
measured from a reference path $`\bar{s}^{mkt}_t`$ that equals the
realised share on history and the no-shock share on a projection. The
term is therefore zero on history and on the baseline, and labour drawn
into the other sectors by a shock lowers market potential. The constant
$`k_0 = -0.8506`$ (`au_ces_kl0_nm`) is the log ratio of the non-mining
business stock to the total stock at the CES base quarter, derived from
the data, so the sector and aggregate production functions share one
normalisation. The world-demand leg reads a smoothed, de-drifted
world-demand level
$`w^{cap}_t = \rho_w w^{cap}_{t-1} + (1-\rho_w)\bar{w}^{dd}_t`$, where
$`\bar{w}^{dd}_t`$ (`AU_WDR_DD_BAR`) is the world-demand level net of
its sample-mean growth (about 1.27 per cent per quarter, a declared
normalisation) on history and its no-shock path on a projection, at
$`\kappa_{xq} = 0.24`$ and $`\rho_w = 0.9`$ (ported); the unsmoothed
form of the leg is carried but switched off by a ported weight of one on
the smoothed form. The leg holds history, but a world-demand shock does
not move the sector’s capacity: world demand is a demand shock in the
model, and its long-run effect runs through exports and the equilibrium
real exchange rate
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>). Aggregate potential
<a href="#eq:dd_supply_ces" data-reference-type="eqref"
data-reference="eq:dd_supply_ces">[eq:dd_supply_ces]</a> carries no
world-demand term either. The non-mining demand gap
$`\hat{y}^{\mathrm{nm},dem}_t`$ (`AU_YHAT_NM_DEM`) is expressed in
GDP-share units through the ported weight $`w^{QN}_\mathrm{nm}= 0.583`$;
it is the slack measure read by the business-investment, employment and
price hosts, the import target and the dwelling and non-market gaps.

#### Sector employment.

Employment in the three leaf sectors is a fixed share of trend
employment, averaged over four quarters, adjusted by an intensity term
in the sector’s output per unit of effective labour:
``` math
\begin{equation}
N^j_t = s^j_n \exp\!\Bigl(\tfrac14\textstyle\sum_{i=0}^{3} n^*_{t-i} + \nu^j_t\Bigr),\quad j\in\{\mathrm{m},\mathrm{nmk},\mathrm{ag}\}, \qquad
N_t = N^{mkt}_t + \sum_j N^j_t, \qquad n^{*,mkt}_t = \ln\!\Bigl(e^{n^*_t} - \sum_j N^j_t\Bigr),
\label{eq:dd_supply_emp}
\end{equation}
```
with
$`\nu^\mathrm{m}_t = n_{q,\mathrm{m}}(\ln Q^\mathrm{m}_t - \ell_t) + a_{3}(\ln I^{B,\mathrm{m}}_t - k^\mathrm{m}_t)`$
plus an add-factor, and an analogous single-term form for the farm
sector. The non-market leaf keeps the ported short-run elasticity on
non-market output per unit of effective labour and adds the remainder to
one on a smoothed value of the same ratio, measured from its reference
path, so non-market heads follow non-market output with a unit long-run
elasticity; the smoothing is estimated on the heads’ history with that
elasticity imposed. The shares $`s^j_n`$ are ABS Labour Account shares,
recomputed at each vintage; the other intensity elasticities are ported.
Market employment $`N^{mkt}_t`$ is total market hours, the PAC host of
Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>, divided by hours per worker; the
host’s target reads trend market hours, built on the market sector’s
trend employment $`n^{*,mkt}_{t-1}`$, so the unemployment identity
<a href="#eq:dd_supply_ugap" data-reference-type="eqref"
data-reference="eq:dd_supply_ugap">[eq:dd_supply_ugap]</a> reads the
exact sum of the four sectors’ heads.

## The Identities that Aggregate Value Added

Expenditure GDP is the sum of household consumption (with a
dwelling-rent correction), the three private business investment flows
(non-mining, mining and farm), dwelling investment, public consumption
and investment, exports less imports, the inventory change and a small
residual demand item. Three of these terms are exogenous levels that the
baseline projects on the trend of effective labour: farm investment,
farm-held inventories and the residual demand item. Each is multiplied
by a common scale factor
``` math
\begin{equation}
e^{g^{sc}_t}, \qquad g^{sc}_t = \bigl(e_t + l^s_t\bigr) - \bigl(e_t + l^s_t\bigr)^{ref},
\label{eq:dd_supply_gsc}
\end{equation}
```
where the reference is the no-shock path of efficiency plus trend labour
supply, so the factor is one on the no-shock path, is untouched by every
other shock and moves these levels one-for-one with a permanent supply
shock. Without it a permanent rise in efficiency or labour supply would
leave three components of demand behind, and the external closure would
have to buy internal balance with a real depreciation. The inventory
change is
$`IV_t = B^\mathrm{m}_t + e^{y^*_t}\iota_t - e^{y^*_{t-1}}\iota_{t-1} + e^{g^{sc}_t}IV^{\mathrm{ag}}_t + (S^{\mathrm{ag}}_t - S^{\mathrm{ag}}_{t-1})`$,
where the inventory stock relative to potential, $`\iota_t`$
(`AU_IV_STOCK`), follows
$`\iota_t = (1-\lambda_{iv})\iota_{t-1} + \psi_{iv}\hat{y}_{t-1}`$
($`\lambda_{iv} = 0.2553`$, $`\psi_{iv} = 0.1978`$, ported),
$`B^\mathrm{m}_t`$ is the mining buffer, mining output less its domestic
and export uses, and $`IV^{\mathrm{ag}}_t`$ (`AU_IV_FARM`) is the ABS
series of farm-held inventories, an exogenous path. The last term holds
the harvest that farm exports have not yet shipped. The in-transit stock
(`AU_S_AGS`)
``` math
\begin{equation}
S^{\mathrm{ag}}_t = (1-\delta_{ags})\,S^{\mathrm{ag}}_{t-1} + Q^\mathrm{ag}_t - c_{x}\,X^{\mathrm{ag}}_t - e^{\ell_t}\bar{s}^{\mathrm{ag}}_t
\label{eq:dd_supply_ags}
\end{equation}
```
takes farm output less the farm value added that farm exports
$`X^{\mathrm{ag}}_t`$ carry ($`c_x`$ is that content per dollar of farm
exports, from the input–output account), measured from a reference path
$`\bar{s}^{\mathrm{ag}}_t`$ that makes it zero on history and on the
baseline, and runs down at the calibrated rate $`\delta_{ags} = 0.48`$ a
quarter. The stock exists because the residual market sector would
otherwise absorb a harvest that is not exported in its quarter, lowering
market output in the harvest quarter; with the stock the harvest raises
GDP by the farm sector’s share and the run-down spreads the adjustment
over the following quarters. The run-down has no use of its own, so the
stock moves the timing of the market sector’s adjustment to a harvest,
not its total. The partition closes through the wedge
``` math
\begin{equation}
Q^{wedge}_t \equiv Y_t - \sum_{j} Q^j_t = TLS_t + SD_t, \qquad
TLS_t = \xi_t \sum_{k} \tau_k D^k_t,
\label{eq:dd_supply_wedge}
\end{equation}
```
where net taxes on products are input–output-weighted shares $`\tau_k`$
of the expenditure components $`D^k_t`$, scaled by an exogenous ratio
$`\xi_t`$; household consumption enters at two rates, split at the rent
line, because rents carry far less product tax than other consumption.
The statistical discrepancy $`SD_t`$ is exogenous and zero on every
projection by design, so the production and expenditure sides agree
exactly in any simulation. The nominal layer mirrors this. Sector
nominal value added is $`V^j_t = Q^j_t\exp(p^j_t/100)`$ with $`p^j_t`$
the sector’s price level in per cent log units (the price block,
Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>); the farm price is a weighted
average of the farm export price and the market price. The sector price
indices are referenced to the ABS reference year found from the data,
the year in which the ABS expenditure deflators average 100, so that
sector nominal value added reproduces ABS current-price value added on
history, and the input–output bridge converts each expenditure
component’s non-market content from basic to purchasers’ prices
component by component. Nominal GDP is real GDP times the
expenditure-weighted deflator; and non-mining market value added is the
residual of nominal GDP, as its real counterpart is of real GDP,
$`V^{NM}_t = Y^N_t(1-s^N_t) - \sum_{j\neq NM} V^j_t - TLS^N_t`$, where
nominal net taxes carry, in addition, the goods-and-services tax gap on
nominal consumption. The discrepancy share $`s^N_t`$ is exogenous: data
on history and, on a projection, the path that reproduces the no-shock
discrepancy, so it does not respond to a shock. The market sector’s
output at its price level stays in the model as the host value added,
and the margin between the two,
$`100(V^{NM}_t/(Q^{NM}_t\exp(p^{NM}_t/100))-1)`$, takes the gap between
the value-added price and the expenditure deflators (disclosure 26).
Nominal GVA is $`\sum_j V^j_t`$ and the GVA deflator is nominal GVA over
real GDP net of the wedge. On the income side, sector compensation is
compensation per employee times the sector’s employees (its heads times
an exogenous employee share), gross operating surplus is value added
less compensation, and income GDP is their sum plus net taxes, so the
income account holds by construction. The mining sector’s gross
operating surplus, net of company tax and royalties, is also the base of
the income paid to the foreign owners of mining
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

The sector probe measures these properties on the model of record. On
the no-shock path the real shares of GDP at the first projection quarter
are 10.6 per cent mining, 54.3 non-mining market, 17.8 non-market, 8.7
dwellings and 2.2 agriculture, with the wedge at 6.4 per cent. Over the
last 40 quarters of a 200-quarter projection GDP grows at 0.55 per cent
per quarter and the sectors at between 0.54 and 0.56 per cent. The
adding-up residual is $`3.4\times10^{-13}`$ billion dollars, the real
and nominal shares sum to one to machine precision, and the discrepancy
is at most $`3\times10^{-16}`$ of GDP on the no-shock path and
$`4.5\times10^{-16}`$ on the sector leak arms, against an enforced wall
of $`10^{-12}`$. The wedge share drifts by $`-0.14`$ percentage points
of GDP over the 200 quarters, all of it in net taxes. Nominal sector
shares of GVA stay within about 1.3 percentage points of their launch
values over the 200 quarters (mining 9.4 per cent at launch and 10.7 at
quarter 200, dwellings 9.8 and 8.5); nominal paths beyond about ten
years remain outside the model’s intended use (disclosure 5).

## Provenance of the Supply Coefficients

Table <a href="#tab:dd_supply_params" data-reference-type="ref"
data-reference="tab:dd_supply_params">2</a> lists the coefficients that
shape potential output and the partition. No coefficient of potential
output itself is estimated on Australian data in the dd form: the
unemployment gap is the identity
<a href="#eq:dd_supply_ugap" data-reference-type="eqref"
data-reference="eq:dd_supply_ugap">[eq:dd_supply_ugap]</a> rather than
an estimated Okun law, and the technology, capacity and gap-process
coefficients are imposed or ported, with the reference’s estimation
history in Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>. Three laws of the sector layer
rest on Australian data. The non-market gap law is estimated by ordinary
least squares with Newey–West standard errors on 126 quarters: its
persistence is 0.136 ($`t = 1.06`$) and its loading on the lagged market
demand gap $`-0.256`$, which rejects the reference’s $`+0.12`$
($`t = -2.89`$) but is not significant against zero ($`t = -1.97`$); we
adopt it under a rule fixed before the estimate. The smoothing of
non-market heads is estimated on the heads’ history with the unit
long-run elasticity imposed. The run-down rate of the in-transit farm
stock is calibrated within the range the data allow but do not pin. The
split of the cyclical labour requirement between heads and hours belongs
to the employment block’s hours-per-worker law
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>). The normalisation constants are
recomputed from the data at every vintage. Under the project’s
coefficient policy the theory restrictions (constant returns in mining
capacity, labour-augmenting technology, $`\kappa_{qh} = 1`$) are
imposed, and the unidentified levels are calibrated and disclosed;
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a> gives every value with its
provenance class.

<div id="tab:dd_supply_params">

| Coefficient | Name | Value | Provenance |
|:---|:---|:---|:---|
| CES substitution elasticity $`\sigma`$ | `au_ces_sigma` | 0.5366 | imposed; reference non-mining value |
| CES capital share $`\alpha`$ | `au_ces_alpha` | 0.35 | imposed; reference non-mining value |
| CES level normalisation $`\gamma_\ell`$ | `au_ces_gamma_l` | $`-2.4698`$ | normalisation, from data each vintage |
| Sector capital ratio at base $`k_0`$ | `au_ces_kl0_nm` | $`-0.8506`$ | normalisation, from data each vintage |
| Business depreciation $`\delta_k`$ | `au_delta_k` | 0.0134 | ported |
| Dwelling depreciation $`\delta_h`$ | `au_delta_h` | 0.00718 | ported |
| Balanced-growth rate $`g_{km}`$ (% per quarter) | `au_g_km` | 0.5537 | derived from trend assumptions |
| World-demand capacity leg $`\kappa_{xq}`$ | `au_kappa_xq` | 0.24 | ported |
| Mining capacity elasticity $`\kappa^{qk}_\mathrm{m}`$ | `au_kappa_qk_m` | 0.51 | ported (estimated in reference) |
| Mining labour leg $`\chi_\mathrm{m}`$ | `au_x_qm_leff` | 0.49 | imposed, $`1-\kappa^{qk}_\mathrm{m}`$ |
| Mining depreciation $`\delta_\mathrm{m}`$ | `au_delta_k_m` | 0.0154 | ported |
| Mining gap persistence $`\rho_{qm}`$ | `au_rho_qm` | 0.6352 | ported |
| Mining gap on world activity $`\psi_{qm,wd}`$ | `au_psi_qm_wd` | 0.1987 | ported |
| Dwelling capital elasticity $`\kappa_{qh}`$ | `au_kappa_qh` | 1 | imposed (reference 0.95) |
| Dwelling gap $`\rho_{dw}`$, $`\beta_{dw,c}`$ | `au_rho_dw`, `au_beta_dw_c` | 0.945, 0.053 | ported |
| Farm weather gap $`\rho_{ag}`$ | `au_rho_ag` | 0.6766 | ported |
| Non-market gap $`\rho_{nmk}`$, market-gap loading | `au_rho_nmk`, `au_beta_nmk_c` | 0.136, $`-0.256`$ | estimated (OLS) |
| Non-market heads smoothing | `au_gn_rho` | 0.95 | estimated |
| In-transit farm stock run-down $`\delta_{ags}`$ | `au_ags_d` | 0.48 | calibrated |
| NAIRU gap persistence $`\rho_{u^*}`$ | `au_rho_ustar` | 0.97 | ported |
| Participation $`\phi_{lfp}`$, $`\rho_{lfp}`$, $`\alpha_{lfp,u}`$ | `au_phi_lfp` etc. | 0.5, 0.85, $`-0.15`$ | ported |
| Non-mining VA weight $`w^{QN}_\mathrm{nm}`$ | `au_w_qn_nm` | 0.583 | ported |
| Inventory $`\lambda_{iv}`$, $`\psi_{iv}`$ | `au_lambda_iv`, `au_psi_iv` | 0.2553, 0.1978 | ported |

Supply-side coefficients in the model of record

</div>

*Notes:* values are the compiled model’s. “Ported” means the archived
reference’s value under the same name; “imposed” a theory restriction or
the reference’s value adopted as a restriction; “derived” computed from
the data layer’s trend projections.
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a> lists every parameter with its
value and provenance class.

## Long-Run Neutrality

The long-run properties are measured by a neutrality probe that runs
eighteen shocks and reads every object at $`T = 200`$, the only horizon
at which a row is scored, requiring that it be inside tolerance and
settled (unchanged to tolerance over the last 40 quarters). Four classes
of wall are scored and a fifth class is reported. LR1 (population, alone
and together with world demand) and LR2 (participation, trend hours, a
permanent one-point fall in the NAIRU, and labour-augmenting efficiency,
alone and together with world demand) require permanent supply shocks to
scale the real economy, at a tolerance of 0.05. Output, potential
output, the capital stocks and investment move by the size of the shock.
Employment moves with the population, participation and NAIRU shocks and
is unchanged after the trend-hours and efficiency shocks. The real wage
is unchanged after the population, participation and NAIRU shocks and
rises one for one after an efficiency shock. The gaps and inflation
return to zero. Consumption and imports are walled when world demand
rises with home supply and only reported after a home-only shock, which
also moves the real exchange rate. LR3 requires temporary shocks to
leave no long-run effect, at a tolerance of 0.01 (0.05 for the
net-foreign-asset ratio); LR4 requires a permanent rise in the inflation
target to leave real variables unchanged, at 0.05. LR5 reports permanent
shifts in world demand and the commodity price without a wall.

In R0 one object fails the LR1 and LR2 walls: the non-mining business
capital stock, on each of the five home-only arms. After a one per cent
permanent rise in population, participation, trend hours or efficiency
it is about 0.91 per cent above its no-shock path at $`T = 200`$, and
after a one-point fall in the NAIRU it is 0.96 per cent against the 1.04
per cent required. When world demand rises together with home population
or efficiency, the stock passes. GDP, potential output, the total
capital stock, investment and employment meet their requirements on
every arm, and the gaps return to zero. The shortfall comes from the
user cost’s relative price of capital goods. A permanent rise in home
supply depreciates the real exchange rate (by about 0.6 per cent after a
one per cent rise in efficiency), which raises the price of capital
goods relative to the market value-added price, and with it the user
cost of non-mining capital; with that leg of the user cost switched off,
the rows pass. We keep the leg, which is the reference’s, and report the
rows as failing. They do not close with a longer horizon: at quarter 400
the stock is still 0.90 per cent above its no-shock path on the four one
per cent arms. The forward regimes, on the probe’s most recent
three-regime run, show the same failing row, with the stock at 0.90 to
0.93 per cent on the one per cent arms. The sector probe shows the same
scaling sector by sector. After a permanent one per cent rise in home
efficiency, sector output at quarter 200 is up 1.00 per cent in the
non-mining market sector and agriculture, 1.01 in dwellings and 0.97 in
the non-market sector, and GDP is up 1.02 per cent; mining output is up
1.29 per cent, because the depreciation raises the Australian-dollar
commodity price that drives mining investment. When the rise in
efficiency is global, so that world demand rises with it, the
equilibrium real exchange rate does not move, and every sector and GDP
rise by one per cent to within 0.002.

On the temporary shocks the failing R0 rows are of three kinds. The
net-foreign-asset ratio is outside its tolerance at $`T = 200`$ after
six of the eight temporary shocks (the policy rate, government spending,
the exchange rate, the inflation belief, the term premium and the cost
push) and still moving after five of them; the largest deviation, 3.8
points of the ratio, follows a ten per cent appreciation. Consumption
and the real wage end 0.011 per cent from their no-shock paths after the
exchange-rate shock, just outside the 0.01 tolerance. After the
government-spending shock the non-mining business capital stock and the
real wage are inside the 0.01 tolerance at $`T = 200`$ but have moved by
more than the tolerance over the last 40 quarters, so the probe counts
them as failing because they have not settled. All of these rows return
inside their tolerance by quarter 400, where the only failing rows are
the five capital rows above. The slow return of net foreign assets is
the cost of an equilibrium real exchange rate with neither a
net-foreign-asset term nor an interest-spread integral (disclosure 98);
transitory shocks also leave slow capital traces (disclosure 13), and
the temporary inflation-target shock’s capital rows converge more slowly
(disclosure 10). The LR4 rows pass in R0, and in all three regimes on
the three-regime run.

Two permanent shocks are reported rather than walled, because a
permanent change in demand composition need not be neutral for the
output gap. A permanent one per cent rise in world demand leaves GDP
0.02 per cent below its no-shock path at quarter 200 in R0, and the
unemployment gap stands at $`+0.004`$ percentage points at 250 years
(disclosure 98); world demand is a demand shock, and the equilibrium
real exchange rate appreciates with it (disclosure 12). Its GDP response
sits below the comparator band of 0.105 to 0.21 per cent in all three
regimes, by between 0.06 and 0.13 percentage points (R0 at the horizon,
the forward regimes at their early peak of about $`+0.04`$ per cent). A
permanent ten per cent rise in the commodity price raises GDP by 0.46
per cent at quarter 200 in R0, with peaks of 0.49 per cent in MCE and
0.53 per cent in HY, above the comparator band of 0.33 to 0.35 per cent
by between 0.11 and 0.18 percentage points; the unemployment gap is
still closing at 250 years, at $`-0.002`$ percentage points (disclosure
98). The response runs through mining investment and capacity, the
resource export volumes that capacity sets, and the residents’ share of
the trading gain in household income
(Sections <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>
and <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

## Responses to Supply Shocks

The class table carries three supply shocks, none with an empirical
comparator band. A permanent one-point fall in the NAIRU raises GDP
gradually to a peak of about $`+1.08`$ per cent around quarter 90 in R0
($`+1.03`$ in MCE and $`+1.09`$ in HY); business and dwelling investment
overshoot on the way (about $`+2.1`$ and $`+2.6`$ per cent at their R0
peaks) as capital catches up with the larger labour input. Because
employment adjusts more slowly than the NAIRU moves, the unemployment
gap opens at about $`+1.04`$ percentage points in R0 ($`+0.94`$ in MCE,
$`+1.04`$ in HY), and the unemployment rate then overshoots its new
level, falling by about 1.19 points at quarter 10 in R0 (1.21 at quarter
7 in MCE, 1.20 at quarter 10 in HY) before settling one point lower. The
initial slack lowers year-ended CPI inflation by about 0.30 points in R0
and HY and 0.24 in MCE, and the policy rate falls by about 0.41 points
(annualised) in R0 and HY and 0.23 in MCE. A permanent one per cent rise
in population, with heads and hours, raises GDP by about 1.02 per cent
by quarter 200 in R0 (peaks of $`+1.00`$ in MCE and $`+1.05`$ in HY);
the new entrants arrive before the jobs, so unemployment rises by about
0.98 points within two quarters in R0 and HY (0.87 in MCE) and then
returns, and dwelling investment peaks at about $`+3.1`$ per cent within
seven quarters. A permanent one per cent rise in labour efficiency
raises GDP to a peak of about $`+1.03`$ per cent around quarter 90 in R0
($`+1.00`$ in MCE, $`+1.03`$ in HY). Unemployment first rises by about
0.19 points in all three regimes before returning, year-ended CPI
inflation falls by about 0.18 points in R0 and HY but rises by about
0.14 points in MCE, and the real exchange rate depreciates by about 0.6
per cent. A transitory demand shock lowers potential slightly for a
while through capital crowd-out by the higher policy rate: a consumption
shock of one per cent of GDP lowers potential by about 0.02 per cent at
quarter 21 in R0 (disclosure 22).

## Disclosed Limitations

The NAIRU is a statistical trend of the unemployment rate with a
stationary process added, not a structural object; both structural
constructions tried were degenerate on Australian data, and the paper
records this as an open debt. The non-mining business capital stock
under-scales after permanent supply shocks, by about nine per cent of
the shock, through the relative price of capital goods in the user cost;
the requirement that would replace one-for-one scaling for this stock
has not been stated, so the rows are reported as failing. Long-run
convergence is slow in places: the net-foreign-asset ratio after several
temporary shocks is still moving at quarter 200 and inside tolerance
only by quarter 400 (disclosure 98), transitory shocks leave slow
capital traces (disclosure 13), and the temporary inflation-target
shock’s capital rows converge more slowly still (disclosure 10).
Permanent demand-composition shocks can leave small standing gaps,
because the policy rule carries no neutral-rate term and the equilibrium
real exchange rate reads neither public absorption nor private demand:
after a permanent rise in public or private demand the unemployment gap
stays slightly negative and inflation slightly above target (disclosures
7 and 98). World demand is a pure demand shock: it does not raise the
market sector’s capacity on a projection and the equilibrium real
exchange rate appreciates with it, so its GDP effect is small and below
the comparator band (disclosure 12); the permanent commodity-price
response is above its band. A farm harvest is held in the in-transit
stock and run down, which moves the market sector’s adjustment to the
harvest into the following quarters without removing it, and a sustained
farm output gap is still absorbed by the other sectors. The market
sector’s margin takes the gap between the value-added price and the
expenditure deflators (disclosure 26), nominal paths beyond about ten
years are outside the model’s intended use (disclosure 5), and a launch
at a non-positive residual demand item cannot be built (disclosure 27).
The sector shares of trend employment and the ported value-added weight
are constants, so structural change in the industry mix appears in a
long projection as sector add-factors rather than as share drift.

## Relation to the Feature Reference

The archived levels model
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>) built aggregate potential
bottom-up, as the value-added-weighted sum of five branch potential
growth rates, and defined the output gap as the residual of a
value-added-weighted GDP build. The dd model keeps the reference’s
economics but changes the architecture. It keeps the non-mining CES pair
$`(\sigma,\alpha)`$, labour-augmenting technology, the mining capacity
ratchet with its time-to-build weights and constant-returns labour leg,
the mining utilisation gap, the farm weather gap, the near-acyclical
dwelling gap, the AR process for the NAIRU gap and the accounting
identity for the unemployment gap, in its exact rather than the
reference’s linearised form. It changes three things. Aggregate
potential is one CES in the total capital stock, which reads the model’s
own investment, and the output gap is simply GDP less potential. Sector
outputs are levels in dollars whose sum with net taxes equals
expenditure GDP exactly, with the non-mining market sector as the
residual and the statistical discrepancy zero on every path, so the
production and expenditure sides cannot drift apart. And the dwelling
capital elasticity is set to one. It drops the random-walk technology
state, the global-productivity composite shock and the exogenous
reconciliation diagnostic: efficiency is a data trend, and
reconciliation is an identity rather than a check.

# Households

Household spending enters AUSPAC through two behavioural hosts: real
consumption excluding rent, and dwelling investment. Both follow the
polynomial-adjustment-cost form of as it is used in FRB/US, FR-BDF and
ECB-MC : the log level of the host error-corrects towards a composite
target, carries its own momentum, and adds an expectation of the
target’s future path
(Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>). This section sets out the two hosts,
their targets and the laws that close them: on the consumption side the
household income ratio, the income-tax (PAYG) gap and a household
account that carries three balance-sheet stocks; on the housing side the
dwelling stock, the house-price gap, its equilibrium and the smoothed
real rate it capitalises. The consumption block of the compiled model
carries thirty-six equations (among them the laws of the shared belief
states that every host’s expectation reads,
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>, and the eight equations of
the household account) and the dwelling block 13. The household
debt-to-income, debt-service, deposit-income and financial-wealth gaps,
and the net-worth gap they add up to, are built in the fiscal and
financial blocks
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>); they are described here
only in so far as they enter the two hosts.

Several terms below are written in *gap form*: a term reads its object
less an exogenous reference that equals the realised object on history
and the object’s own no-shock path on the projection. Such a term is
zero on history and along the no-shock path, so it leaves the estimates,
the launch and the baseline unchanged and acts only on deviations from
the baseline. Each is switched by a parameter that restores the model
without it at zero.
Table <a href="#tab:dd_households_notation" data-reference-type="ref"
data-reference="tab:dd_households_notation">3</a> fixes the notation.
Rate and inflation gaps are in per cent per quarter, so a 100 basis
point move in the annualised policy rate is $`0.25`$; gaps written as
fractions satisfy $`0.01 = 1`$ percentage point. Where an equation mixes
the two classes the bridge is a visible $`/100`$, exactly as in the
Dynare text.

<div id="tab:dd_households_notation">

| Symbol | Model name | Description (units) |
|:---|:---|:---|
| $`C_t`$ | `AU_HH_COR` | Household consumption excluding rent (volume) |
| $`c^{*}_t`$ | `AU_HH_TARGET` | Composite consumption target (log) |
| $`o_t`$ | `AU_HH_OCOR_L` | Household income anchor, the target’s trend component (log) |
| $`Y^{P}_t`$ | `AU_HH_YPOT` | Household potential income (level) |
| $`\tilde{\imath}_t,\ \tilde{\pi}_t`$ | `AU_I_GAP`, `AU_PI_GAP` | Policy-rate and inflation gaps (per cent per quarter) |
| $`\pi^{e}_t`$ | `AU_BS_PI_GAP`, `X_AU_PIWEDGE` | Expected inflation gap in R0 and HY: the belief state plus a reference wedge (per cent per quarter) |
| $`yh_t,\ pv^{yh}_t`$ | `AU_YH_RATIO`, `AU_PV_YH` | Household income ratio to household potential (gap) and its present value |
| $`P_t`$ | `AU_YHP` | Permanent-income state, the smoothed income gap (R0 and HY) |
| $`ynp_t`$ | `AU_HH_YNP` | Real non-property income: after-tax labour income and transfers (log gap) |
| $`\tau^{P}_t`$ | `AU_TAU_PAYG_GAP` | Personal income-tax (PAYG) rate gap on compensation (fraction) |
| $`wt_t,\ tr_t,\ pr_t`$ | `AU_WT_H_REAL_GAP`, … | Real after-tax labour, transfer and property income gaps (fraction) |
| $`nla_t,\ ifa_t,\ ha_t`$ | `AU_HH_NLA`, `AU_HH_IFA`, `AU_HH_HA` | Liquid assets net of debt, illiquid financial assets and housing, each over annual non-property income |
| $`r^{L}_t,\ r^{D}_t`$ | `AU_HH_RL`, `AU_HH_RD` | Effective interest rates on household debt and deposits (per cent per quarter) |
| $`nfd_t`$ | `AU_NFD_L` | Shortfall of net foreign assets from their anchor (per cent of quarterly GDP) |
| $`w_t`$ | `AU_WEALTH_GAP` | Household net-worth gap relative to income (fraction) |
| $`dsr_t,\ dep_t`$ | `AU_DSR_GAP`, `AU_DEP_INC_GAP` | Debt-service and deposit-income gaps (fraction) |
| $`wb_t`$ | `AU_WB_L` | Real labour income relative to trend effective labour (log) |
| $`els_t`$ | `AU_ELS_L` | Effective labour supply, the efficiency-labour trend (log) |
| $`\hat{y}_t`$ | `AU_Y_GAP` | Aggregate output gap (fraction) |
| $`I^{H}_t,\ K^{H}_t`$ | `AU_IH`, `AU_KH` | Dwelling investment and the dwelling stock (volume) |
| $`ih^{*}_t,\ o^{h}_t`$ | `AU_IH_TARGET`, `AU_IH_O` | Dwelling target and its trend anchor (log) |
| $`\hat{\imath h}_t`$ | `AU_IH_HAT` | Belief representation of the target’s stationary part (log) |
| $`ph_t,\ \Delta ph_t`$ | `AU_PH_GAP`, `AU_DLN_PH` | Real house-price gap and its quarterly change (log) |
| $`hd_t`$ | `AU_HD_GAP` | Dwellings-per-capita (housing demand) gap (fraction) |
| $`\tau^{stamp}_t`$ | `AU_TAU_STAMP_GAP` | Stamp-duty rate gap (fraction) |

Notation for the household blocks

</div>

## Consumption

#### The host.

Consumption excluding rent follows
``` math
\begin{align}
\Delta\ln C_t &= pe^{o}_t + \beta^{c}_{0}\bigl(c^{*}_{t-1} - \ln C_{t-1}\bigr) + \beta^{c}_{1}\,\Delta\ln C_{t-1}
  + \gamma^{c}\,\Delta o_{t-1}
  + a_{i}\,pe^{i}_t + a_{\pi}\,pe^{\pi}_t + pe^{yh}_t \notag \\
&\quad + b^{c}_{3}\,\hat{y}_t + \alpha_{wb}\bigl(\Delta wt_{t-1} + \Delta els_{t-1} - \Delta els^{ref}_{t-1}\bigr)
  + \alpha_{dsr}\,\Delta dsr_t + \alpha_{dep}\,\Delta dep_t + \alpha_{tr}\,\Delta tr_{t-1} + \varepsilon^{c}_t ,
\label{eq:dd_households_c_host}
\end{align}
```
where $`\beta^{c}_{0}`$ (`au_ecm_pac_consumption`) is the
error-correction speed, $`\beta^{c}_{1}`$ (`au_hh_cor_pac_L1`) the
momentum lag, each $`pe^{k}_t`$ is the expectation of target component
$`k`$, and $`\gamma^{c}`$ is the growth-neutrality correction minted
with the expectation
(Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>), which removes the drift the trend
component would otherwise inject. The component weights $`a_i`$ and
$`a_\pi`$ are the target’s own loadings, and the income-ratio component
enters at unit weight. Two short-run legs are live: the contemporaneous
output gap, and the lagged growth of after-tax real labour income, so
that a personal income-tax change reaches spending within two quarters
through current after-tax income, without waiting for the target’s error
correction, the current-income channel of ECB-BASE’s hand-to-mouth
households. Labour income enters this leg in growth, not relative to its
trend: $`wt_t`$ is measured against trend effective labour, and the
gap-form term $`\Delta els_{t-1} - \Delta els^{ref}_{t-1}`$ (switch
`au_cwg_on`) adds the trend’s deviation from its no-shock growth back,
so a permanent step in population or participation does not pull
consumption down for a quarter. Three cash-flow legs are written in the
host and carried at zero: the changes in the debt-service and
deposit-income gaps and the lagged change in real transfers. On
Australian data none of them is significant with the sign theory gives
(the debt-service and deposit-income estimates are $`0.0040`$,
$`t = 1.04`$, and $`-0.0018`$, $`t = -0.23`$; the transfers estimate is
$`-0.022`$, $`t = -2.9`$, which rejects the ported $`+0.031`$), so each
is set to zero and disclosed (disclosures 82 and 86). Transfers and
interest still reach consumption, through the income the target reads
and through the household account below. Total consumption including
rent follows from the identity
``` math
\begin{equation}
\Delta\ln C^{tot}_t = \Delta\ln C_t + \chi_{c}\,s_{rent}\bigl(\hat{y}^{\mathrm{dw}}_t - \hat{y}^{\mathrm{dw}}_{t-1}\bigr),
\label{eq:dd_households_c_total}
\end{equation}
```
(`AU_DLN_C`), in which the rent share $`s_{rent}`$ (`au_s_crent`,
0.2176) of consumption moves with the dwelling-services output gap
$`\hat{y}^{\mathrm{dw}}`$ at unit pass-through ($`\chi_c`$,
`au_chi_csup`).

#### The composite target.

The target towards which consumption error-corrects is
``` math
\begin{align}
c^{*}_t &= o_t + pv^{yh}_t + a_{i}\,\tilde{\imath}_t + a_{\pi}\,\pi^{e}_t
  + a_{w}\,w^{ref}_{t-1}
  + \gamma_{n}\bigl(nla_{t-1} - nla^{ref}_{t-1}\bigr) + \gamma_{f}\bigl(ifa_{t-1} - ifa^{ref}_{t-1}\bigr)
  + \gamma_{h}\bigl(ha_{t-1} - ha^{ref}_{t-1}\bigr) \notag \\
&\quad - a_{nfa}\,\frac{nfd_t}{400} .
\label{eq:dd_households_c_target}
\end{align}
```
It has five parts. The first is the income anchor $`o_t`$, an I(1) trend
described below. The second is expected income, $`pv^{yh}_t`$, the
present value of the household income ratio $`yh_t`$ defined with the
auxiliary laws below. It is the FR-BDF form, a present value of income
alone rather than a combination of belief states. In R0 and HY it is
``` math
\begin{equation}
pv^{yh}_t = \omega_{yh}\,yh_{t-1} + (1-\omega_{yh})\,P_{t-1},
\qquad
P_t = \rho_{P}\,P_{t-1} + (1-\rho_{P})\bigl(yh_t - yh^{P,ref}_t\bigr),
\label{eq:dd_households_c_pv}
\end{equation}
```
where $`\omega_{yh} = 0.570`$ is the present-value weight of the
perceived autoregression of the income ratio and $`P_t`$ (`AU_YHP`) is
the household’s estimate of permanent income, the income gap smoothed at
the discount factor of the model-consistent income recursion
($`\rho_P`$, `au_yp_rho` $`= 0.95`$, calibrated). Without $`P_t`$ the
backward present value would treat every change in income as transitory,
while the model-consistent one does not; $`P_t`$ is in gap form. In MCE
$`pv^{yh}_t`$ is the forward recursion
$`pv^{yh}_t = (1-\rho_P)\,yh_t + \rho_P\,pv^{yh}_{t+1}`$
(Section <a href="#sec:dd_expectations_regimes" data-reference-type="ref"
data-reference="sec:dd_expectations_regimes">3.3</a>).

The third part is the real-rate term: the policy-rate gap less expected
inflation, with equal and opposite weights $`a_i = -a_\pi`$
(`au_c_tw_i_live` $`= -0.0115`$), so the target reads the real
policy-rate gap with a semi-elasticity of about $`-0.29`$ per cent per
100 basis points. Expected inflation $`\pi^{e}_t`$ is, in R0 and HY, the
belief layer’s inflation state plus a reference wedge that makes it
equal realised inflation on history and along the no-shock path, and in
MCE next quarter’s inflation; a price spike that the belief layer does
not expect to last therefore does not lower the real rate the target
reads.

The fourth part is household wealth. The target carries three
balance-sheet stocks from the household account below, liquid assets net
of debt, illiquid financial assets and housing, each as a ratio to
annual non-property income and each at a propensity of
$`\gamma_n = \gamma_f = \gamma_h = 0.0095`$ (`au_hh_gn`, `au_hh_gi`,
`au_hh_gh`) a year per unit of annual income, in gap form (switch
`au_hh3_on`). The ABS-based net-worth gap $`w_t`$ — residential land and
dwellings plus financial assets less liabilities (ABS 5232), relative to
disposable income and less a statistical trend, the ECB-BASE definition
— remains the wealth measure on history: the target reads it at its
propensity $`a_w = 0.1`$ (`au_c_w`, not identified and calibrated at the
estimate; disclosure 50) through its reference path $`w^{ref}`$, which
is the measured gap on history and its no-shock path on the projection.
In simulation, therefore, wealth moves consumption only through the
three stocks. The stock propensities are calibrated at the wealth
sensitivity of that net-worth term. The propensities that the Reserve
Bank’s state-panel wealth elasticities imply (0.035 on the two financial
stocks and 0.024 on housing) were tested and are not used: with them the
forward-regime responses of consumption and mining investment to a
permanent commodity-price rise were still moving at the horizon of the
forward-solution checks, because liquid assets net of debt then carry a
slow term into the target that nothing pulls back (disclosure 87).

The fifth part is the household sector’s share of the economy’s external
position: $`nfd_t`$ (`AU_NFD_L`) is the shortfall of net foreign assets
from their anchor, in per cent of quarterly GDP, and the visible
$`/400`$ turns it into a fraction of annual GDP. Its propensity
$`a_{nfa} = 0.0197`$ (`au_c_nfa`) is the stock propensity 0.0095
rescaled from non-property income to GDP, so households treat net
foreign assets as part of one private net-worth aggregate, as AUS-M
does. The term is in gap form and is the consumption half of the model’s
external closure
(Section <a href="#sec:dd_trade_external" data-reference-type="ref"
data-reference="sec:dd_trade_external">9.3</a>; disclosure 93). Personal
income tax enters the target once, through after-tax income in $`yh_t`$;
a separate present-value tax term is written in the target with a zero
coefficient (`au_c_pvtax`), as is a relative-price adjustment to the
wealth term (`au_ctw_on` $`= 0`$). The reference also carried labour,
transfer and property income tilts; they are dropped, so income enters
through the aggregate, as in FR-BDF (disclosure 38).

#### The household account.

The three stocks are built from a household account in the consumption
block, after Muellbauer’s consumption functions. With $`\bar{g}`$ trend
nominal income growth and $`\bar{g}_y`$ its real part,
``` math
\begin{align}
nlf_t &= ynp_t + s_{div}\,pr_t + s_{dw}\,dwh_t + \frac{4\,d_D\,r^{D}_t - 4\,d_L\,r^{L}_t}{100}
  - s_c\bigl(\ln C_t - els_t\bigr) - s_{ih}\bigl(\ln I^{H}_t - els_t\bigr) - s_{sup}\,wt_t , \notag \\
nla_t &= \frac{nla_{t-1}}{1+\bar{g}} - nla_0\bigl(\Delta\ln P^{cpi}_t + \Delta ynp_t + \Delta els_t - \bar{g}_y\bigr) + \frac{nlf_t}{4} , \notag \\
ifa_t &= \frac{ifa_{t-1}}{1+\bar{g}} + ifa_0\bigl(v_e\,\Delta\tilde{\imath}^{coe}_t + v_b\,\Delta\tilde{\imath}^{10}_t - \Delta ynp_t
  - (\Delta els_t - \bar{g}_y)\bigr) + \frac{s_{sup}\,wt_t + s_{imp}\,pr_t}{4} , \notag \\
ha_t &= \frac{(1-\delta_{ha})\,ha_{t-1}}{1+\bar{g}} + ha_0\bigl(\Delta ph_t - \Delta ynp_t - (\Delta els_t - \bar{g}_y)\bigr)
  + \frac{s_{ih}\bigl(\ln I^{H}_t - els_t\bigr)}{4} , \notag \\
r^{L}_t &= r^{L}_{t-1} + k_L\bigl(i^{LH}_t - r^{L}_{t-1}\bigr), \qquad
r^{D}_t = r^{D}_{t-1} + k_D\bigl(\pi^{tar}_t + \tilde{\imath}^{dep}_t - r^{D}_{t-1}\bigr).
\label{eq:dd_households_wealth}
\end{align}
```
The flow into liquid assets net of debt, $`nlf_t`$, is non-property
income plus dividends, the operating surplus of dwellings $`dwh_t`$ and
interest received on deposits, less interest paid on debt, consumption,
household capital formation and employer superannuation contributions.
Liquid assets net of debt are eroded by nominal income growth, with
$`P^{cpi}`$ the consumer price index; illiquid financial assets
accumulate the contributions and part of property income and are
revalued on changes in the cost-of-equity and 10-year yield gaps, with
the equity and bond loadings $`v_e = -0.23128`$ and $`v_b = -0.08938`$
(`au_fw_ve`, `au_fw_vb`) of ECB-MC’s household financial wealth
(disclosure 50); housing is revalued by house prices, depreciates and
accumulates dwelling investment. The two effective rates move towards
the mortgage rate $`i^{LH}`$ and the deposit rate at speeds estimated on
the household account, $`k_L = 0.155`$ and $`k_D = 0.121`$ a quarter
(1993–2024, long-run pass-through imposed at one). The stock ratios at
launch ($`nla_0 = -1.072`$, $`ifa_0 = 5.006`$, $`ha_0 = 8.654`$), the
income and spending shares and the debt and deposit ratios are data
moments of the latest eight quarters. Net interest therefore changes
household net lending and next period’s net wealth rather than the
income the target reads, which is non-property income. The stocks’
histories are their own laws run on the data from zero, so only their
deviations carry information; illiquid assets are treated as real, and
interest on a stock’s own deviation is not carried.

#### The income anchor.

The trend component is
``` math
\begin{align}
o_t &= \kappa^{c}_{0} + a_{y}\,\ln Y^{P}_{t-1} + a_{tg}\,tg^{ref}_t
  - d_{M}\,a_{tgm}\,\ln\!\Bigl(1 + s_{M}\,\frac{M_{t-1}\bigl(e^{(p^{M}_{t-1}-p^{C}_{t-1})/100} - e^{r^{ref}_t}\bigr)}{Y^{P}_{t-1}}\Bigr)
  + \varepsilon^{o}_t , \notag \\
tg_t &= \ln\!\Bigl(1 + s_{res}\,\frac{VN^{\mathrm{m}}_{t-1}/P^{C}_{t-1} - \bar{q}^{\mathrm{m}}_{0}\,Q^{\mathrm{m}}_{t-1}}{Y^{P}_{t-1}}\Bigr),
\label{eq:dd_households_c_anchor}
\end{align}
```
where $`P^{C}_t = \exp\{(p^{C}_t + p^{*}_t + p^{adj,C}_t)/100\}`$ is the
consumption price level built from the model’s 100-times-log price
indices, $`VN^{\mathrm{m}}`$ and $`Q^{\mathrm{m}}`$ are nominal and real
mining value added, $`M`$ is real imports and $`p^{M}`$ the import price
index (`AU_P_M_L`). Its base is household potential income,
``` math
\begin{equation}
Y^{P}_t = e^{y^{*}_t}\Bigl(1 - \phi_{fo}w_{\mathrm{m}}\bigl(e^{\,q^{\mathrm{m}}_{cyc,t} - \kappa_{qk}(els_t - \bar{q}^{\mathrm{m}}_t - c_{els})} - 1\bigr)\Bigr)
  ,
\label{eq:dd_households_c_ypot}
\end{equation}
```
potential output $`e^{y^{*}}`$ net of the foreign-owned share of mining
capacity above its labour-scaled trend ($`\phi_{fo}w_{\mathrm{m}}`$,
`phi_fo_w_qn_m` $`= 0.0826`$). Government spending is not netted from
it, as in FR-BDF and ECB-BASE: netting government’s own (non-market)
output would make a temporary rise in government spending a permanent
income loss, and Australian data do not support it (disclosure 23). The
income elasticity $`a_y`$ (`au_hh_ypot`) is imposed at one, and the
constant $`\kappa^{c}_{0}`$ (`au_consumption_tar_const` $`= -0.6367`$)
is re-estimated with each data vintage as a normalisation.

The term $`tg_t`$ (`AU_TGAIN`) is the public share of the real trading
gain: the share $`s_{res}`$ (`au_tg_res` $`= 0.2196`$), the company-tax
rate on mining surplus plus the royalty rate, of the real income that
mining earns when its price rises relative to consumer prices, measured
against the relative price at launch ($`\bar{q}^{\mathrm{m}}_{0}`$,
`au_tg_rp0` $`= 0.8451`$). The anchor reads it through its reference
path $`tg^{ref}_t`$ (switch `au_trx_on`): the realised term on history,
so that the consumption equation error-corrects on history to the target
it simulates (disclosure 41), and the no-shock path on the projection.
In simulation, therefore, a commodity windfall does not reach the target
through this term. The budget books the public share as company tax and
royalties and returns it through its debt stabiliser, and household
transfers read the whole stabiliser, so the windfall reaches households
once, through the measured income in $`yh_t`$, as in EMMA and AUS-M
(disclosure 77). The residents’ private share, mining owners’ profit,
reaches households as property income: dividends flow into liquid assets
net of debt, and reach the target through that household-account stock
rather than through the income ratio, which reads non-property income
only (disclosure 87). The second logarithm is the import mirror of the
trading gain, in gap form against the no-shock relative price
$`r^{ref}_t`$ (`X_AU_RPREF`); it carries no weight ($`a_{tgm}`$,
`au_c_tgm` $`= 0`$, behind a switch $`d_{M}`$, `au_tgm_on`, equal to
one), because measured real income, deflated by consumer prices, already
counts what cheaper or dearer imports do to household purchasing power.

#### Auxiliary laws.

The income ratio and the income-tax (PAYG) gap that the target reads are
``` math
\begin{equation}
yh_t = ynp_t - yh^{ref}_t - \bigl(\ln Y^{P}_t - els_t - h^{ref}_t\bigr),
\qquad
\tau^{P}_t = \rho_{\tau}\,\tau^{P}_{t-1} + \alpha_{\tau}\,\hat{y}_{t-1} + \varepsilon^{\tau}_t ,
\label{eq:dd_households_c_aux}
\end{equation}
```
with non-property income
$`ynp_t = \ln\bigl[(\omega_l e^{wt_t} + \omega_t e^{tr_t})/(\omega_l + \omega_t)\bigr] + \tau_{np}\,\tau^{P}_t`$.
The income ratio is non-property income relative to household potential,
the output the anchor adds back, which is the form of FR-BDF, ECB-BASE
and ECB-MC: in each the output that divides the ratio is the output
added back, so the long-run target is actual household income
(disclosure 76). The labour-income gap $`wt_t`$ is real after-tax
compensation at consumer prices relative to trend effective labour,
$`wb_t = \ln(COE_t/P^{C}_t) - n^{*}_t - eff_t - lsup_t + nsup_t - c_{wb}`$,
less $`0.4\,\tau^{P}_{t-1}`$; with $`\tau_{np} = -0.3587`$
(`au_dis_tax_np`) on the payable leg, a sustained one-point rise in the
tax gap lowers the income the target reads by 0.70 points in total, the
after-tax scale on labour income (disclosure 39). Both references in
$`yh_t`$ are in gap form, so in simulation $`yh_t`$ is non-property
income’s deviation from its own no-shock path, less the deviation of
household potential from the efficiency-labour trend. The perceived law
of $`yh_t`$, from which the belief companion and the weight
$`\omega_{yh}`$ are formed, is an autoregression at 0.9636. The
income-tax gap is the household income-tax rate on compensation of
employees (ABS 5206) relative to its mean since 1995; its persistence
$`\rho_\tau = 0.776`$ is estimated on it each vintage ($`t = 13.3`$),
and its output-gap loading $`\alpha_\tau = 0.05`$ is the reference’s,
the estimate being insignificant. The block also carries the GST-rate
gap law read by the price block, an AR(1) at 0.9 with no output-gap
loading.

#### Expectations.

In the backward regime R0 each expectation is a fixed linear function of
lagged belief-VAR states,
``` math
\begin{equation}
pe^{k}_t = h_{k,0} + \sum_{j} h_{k,j}\,z_{j,t-1},
\label{eq:dd_households_c_pe}
\end{equation}
```
where $`z`$ collects the shared belief core’s states and the block’s own
three (the growth of the anchor, the income ratio and the income-tax
gap), and the loadings $`h_{k,j}`$ are minted from the insulated belief
VAR (`esat_consumption`) by Dynare’s PAC machinery
(Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>). The anchor is a component
of *kind dd*: its expectation forecasts the anchor’s growth and loads
only on its own lagged growth (loading 0.0094; growth-neutrality
correction $`\gamma^c = 0.125`$). The three stationary components — the
rate gap, the inflation gap and the income ratio — are of *kind dl*:
their expectations forecast the components’ future *changes*, so the
error correction on the full target is the only place a component’s
level acts. The inflation component’s expectation reads the same object
the target reads, the belief inflation gap plus its wedge, in R0 and HY
(disclosure 102).

The income component’s expectation $`pe^{yh}_t`$ is minted, like the
others, on the perceived autoregression of $`yh_t`$, but the target
counts the present value
<a href="#eq:dd_households_c_pv" data-reference-type="eqref"
data-reference="eq:dd_households_c_pv">[eq:dd_households_c_pv]</a>,
which is known a quarter ahead and whose permanent part $`P_t`$ is not
expected to revert. The expectation therefore adds four terms, on the
income gap and on $`P_t`$ at their first and second lags (`au_cyx_*`),
computed from the host’s own PAC weights so that the transitory part of
income is expected to be gone next quarter and its permanent part to
stay; their sum, 0.0257, cancels the minted loading on $`yh_{t-1}`$.
Without them R0 consumption would fall short of the target’s move after
a lasting change in income, where MCE delivers all of it. The terms are
in gap form and are read in R0 and HY only.

In the model-consistent regime (MCE) the whole backward expectation
block of the host — every $`pe^{k}`$ and the growth-neutrality term — is
replaced by the forward recursion of order one on the composite target
and a forward growth-neutrality term,
``` math
\begin{equation}
pe_t = (1-\beta^{c}_{0})\,\beta\,pe_{t+1} + \beta^{c}_{0}\bigl(c^{*}_t - c^{*}_{t-1}\bigr),
\qquad
g^{c} = 1 - \beta^{c}_{1} - \frac{\beta^{c}_{0}}{1-\beta(1-\beta^{c}_{0})} - \alpha_{wb},
\label{eq:dd_households_mce}
\end{equation}
```
where the host adds $`pe_t + g^{c}\,\Delta o_{t-1}`$, $`\beta = 0.98`$
is the discount factor imposed in the block
(`au_beta_discount_consumption`), as in the feature reference, and the
system is solved by perfect foresight
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). The loading $`g^{c}`$ makes the
forward host grow with its anchor on a balanced path (disclosure 100).
In the hybrid regime (HY) financial-market prices are forward-looking
while the PAC hosts keep the belief-VAR expectations of R0. A
component’s kind therefore matters in R0 and HY, not in MCE. The
target’s own forward objects follow the regime: in MCE the income
present value is the forward recursion on $`yh_t`$ and expected
inflation is next quarter’s inflation, while HY keeps the R0 forms of
both.

#### Provenance.

Table <a href="#tab:dd_households_c_prov" data-reference-type="ref"
data-reference="tab:dd_households_c_prov">4</a> sets out the
coefficients that shape the block’s responses. The error-correction
speed is calibrated at 0.12, not the reference’s 0.2006: estimated on
Australian data with the expectation weights re-derived at each
candidate speed (excluding 2020–21), it lies between 0.04 and 0.14 in
every specification tested, and 0.2006 is rejected in all but one. The
value 0.12 sits inside most of those intervals and is FR-BDF’s
(disclosure 37). A sizing regression in the host’s own frame that is not
PAC-consistent reads a slower speed, 0.056; it is not acted on
(disclosure 86). The momentum lag is small (0.01), so consumption’s
dynamics are set almost entirely by the speed and the expectation terms;
the host’s own roots are real, 0.88 and 0.01. In the host’s frame,
excluding 2020–21 ($`T = 115`$), the output-gap leg is estimated at
0.18, which does not reject the 0.08 carried (it is biased upwards,
because consumption is part of output), and the lagged labour-income leg
at 0.10, borderline against the 0.18 carried; both are left. The
real-rate semi-elasticity is a calibration to FR-BDF’s anchor, one of
the calibrated legs whose half and double variants are reported in
disclosure 32.

<div id="tab:dd_households_c_prov">

| Symbol | Model name | Value | Provenance |
|:---|:---|:---|:---|
| $`\beta^{c}_{0}`$ | `au_ecm_pac_consumption` | 0.12 | calibrated inside the Australian estimates (0.04–0.14) |
| $`\beta^{c}_{1}`$ | `au_hh_cor_pac_L1` | 0.01 | ported; not estimable in the block |
| $`a_i = -a_\pi`$ | `au_c_tw_i_live` | $`-0.0115`$ | calibrated to FR-BDF |
| $`\gamma_n,\ \gamma_f,\ \gamma_h`$ | `au_hh_gn`, `au_hh_gi`, `au_hh_gh` | 0.0095 each | calibrated at the wealth sensitivity of the net-worth term (the RBA panel values fail the forward checks) |
| $`a_{nfa}`$ | `au_c_nfa` | 0.0197 | calibrated: the stock propensity rescaled to GDP |
| $`a_w`$ | `au_c_w` | 0.1 | calibrated at the estimate (not identified); reads the reference path |
| $`a_y,\ a_{tg}`$ | `au_hh_ypot`, `au_c_tg` | 1, 1 | imposed |
| $`s_{res}`$ | `au_tg_res` | 0.2196 | estimated with the data (tax and royalty rates); held on its reference path |
| $`s_M`$ | `au_tgm_res` | 0.5146 | calibrated (import-content weight); the term’s loading `au_c_tgm` is zero |
| $`b^{c}_{3}`$ | `b3_c` | 0.08 | calibrated; the host-frame estimate 0.18 does not reject it |
| $`\alpha_{wb}`$ | `alpha_c_wb` | 0.18 | ported; the host-frame estimate is 0.10 |
| $`\alpha_{dsr},\ \alpha_{dep},\ \alpha_{tr}`$ | `au_c_dsr`, `au_c_dep`, `au_c_trwb` | 0, 0, 0 | imposed: no estimate significant with the theory sign |
| $`\omega_{yh},\ \rho_P`$ | `AU_PV_YH`, `au_yp_rho` | 0.570, 0.95 | present-value weight; calibrated smoother |
| $`\tau_{np}`$ | `au_dis_tax_np` | $`-0.3587`$ | derived: the total tax loading is $`-0.70`$ |
| $`k_L,\ k_D`$ | `au_hh_kl`, `au_hh_kd` | 0.155, 0.121 | estimated on the household account (1993–2024) |
| $`\kappa^{c}_{0}`$ | `au_consumption_tar_const` | $`-0.6367`$ | estimated each vintage (normalisation) |

Consumption block: coefficients and provenance

</div>

## Dwelling investment

#### The host.

Dwelling investment follows
``` math
\begin{align}
\Delta\ln I^{H}_t &= pe^{o,h}_t + \beta^{h}_{0}\bigl(ih^{*}_{t-1} - \ln I^{H}_{t-1}\bigr) + \beta^{h}_{1}\,\Delta\ln I^{H}_{t-1}
  + \gamma^{h}\,\Delta o^{h}_{t-1} + w_{\hat{h}}\,pe^{\hat{h}}_t \notag \\
&\quad + b^{h}_{3}\,\Delta\hat{y}_t + \kappa_{pop}\bigl(\Delta pop_t - \bar{g}_{pop}\bigr) + b_{dy}\,\Delta\ln Y_t
  + c_{eg}\,\Delta ph_{t-1} + \varepsilon^{ih}_t ,
\label{eq:dd_households_ih_host}
\end{align}
```
with error-correction speed $`\beta^{h}_{0}`$ (`au_ecm_pac_ih`),
momentum lag $`\beta^{h}_{1}`$ (`au_ih_pac_L1`), an accelerator on the
change in the output gap, population growth relative to its trend rate
$`\bar{g}_{pop}`$ at unit coefficient, a GDP-growth leg whose
coefficient is zero, and a capital-gains momentum leg on last quarter’s
house-price change.

#### The target.

The composite target is
``` math
\begin{equation}
ih^{*}_t = o^{h}_t + w_{\hat{h}}\,\hat{\imath h}_t - \kappa_{k}\bigl(\ln K^{H}_{t-1} - els_{t-1} - k^{ref}_{t-1}\bigr),
\qquad o^{h}_t = \kappa^{h}_{0} + a_{els}\,els_{t-1} + \varepsilon^{o,h}_t ,
\label{eq:dd_households_ih_target}
\end{equation}
```
with $`\hat{\imath h}`$ the belief state of
equation <a href="#eq:dd_households_ih_hat" data-reference-type="eqref"
data-reference="eq:dd_households_ih_hat">[eq:dd_households_ih_hat]</a>
below. The trend anchor scales with effective labour supply $`els`$
(`AU_ELS_L`) at an imposed unit elasticity, not with capital-inclusive
potential output, so that a high dwelling stock cannot raise its own
target through potential. The anchor and the belief state are the two
components the PAC expectation forecasts, the ECB-BASE structure, so the
error correction closes on the object the expectation forecasts. On
Australian data that composite fits as well as a target that adds the
user cost, the dwellings-per-capita gap, the real house-price gap and
the relative price of new dwellings as separate legs, and none of them
is carried: dwellings per head is significant with the wrong sign and
the other three are insignificant (disclosure 34). The user cost enters
instead through the belief state below. The third term is a stock that
rebuilds (switch `au_ihk_on`): the dwelling stock
$`K^{H}_t = I^{H}_t + (1-\delta_h)K^{H}_{t-1}`$ measured against the
efficiency-labour trend, in gap form, at $`\kappa_k = 1.5`$ (`au_ih_k`).
Without it the target is a flow target, and after a period of low
building nothing but depreciation, with a half-life of about 24 years,
would rebuild the stock. The loading is the data’s point value and is
not identified ($`t = -0.83`$); EMMA and AUS-M carry the same feedback
through Tobin’s $`q`$, and FR-BDF and ECB-BASE through income over the
housing stock in the house-price target (disclosure 80). The stock term
enters the error correction only; the expectation forecasts the anchor
and the belief state.

#### Expectations.

The anchor is a component of kind dd (loading 0.0071 on its own lagged
growth; growth-neutrality correction $`\gamma^{h} = 0.0569`$). The
stationary part of the target is the belief state
``` math
\begin{equation}
\hat{\imath h}_t = \rho_{\hat{h}}\,\hat{\imath h}_{t-1}
  + a_{\hat{h},y}\bigl(w_{\mathrm{m}}\hat{q}^{\mathrm{m}} + (w_{\mathrm{nm}}+w_{\mathrm{ag}})\hat{y}^{\mathrm{nm}} + w_{\mathrm{nmk}}\hat{y}^{\mathrm{nmk}}
  + w_{\mathrm{dw}}\hat{y}^{\mathrm{dw}}\bigr)_{t-1}
  + a_{\hat{h},i}\,\tilde{\imath}_{t-1} + a_{\hat{h},\pi}\,\pi^{e}_{t-1} + \varepsilon^{\hat{h}}_t ,
\label{eq:dd_households_ih_hat}
\end{equation}
```
a partial adjustment towards the value-added-weighted sector gaps with
$`\rho_{\hat{h}} + a_{\hat{h},y} = 0.699 + 0.301 = 1`$, a unit long-run
elasticity, and a real-rate pair
$`a_{\hat{h},i} = -a_{\hat{h},\pi} = -0.0156`$. The pair is the dwelling
target’s user cost: FR-BDF, ECB-BASE and ECB-MC carry a real
lending-rate user cost in the target, and on Australian data in
ECB-BASE’s form the user cost enters at $`-1.30`$ on its level
(Newey–West $`t = -1.37`$), so the pair is calibrated at
$`(4/100)\times(-1.2968)\times(1-0.699)`$ to carry $`-1.30`$ per cent of
dwelling investment in the long run per sustained percentage point of
the real cash rate (disclosure 80). The pair is deflated by expected
inflation $`\pi^{e}`$: in R0 and HY the belief layer’s state with a
reference wedge, in gap form, and in MCE the expectation formed in the
previous quarter of the current quarter’s inflation, so a surprise is
not read as expected (disclosures 84 and 107). This component is of kind
dl at unit weight $`w_{\hat{h}}`$; its minted expectation loads mainly
on the lagged belief state ($`-0.104`$) and the non-mining output gap
(0.029). In MCE the expectation block is replaced by the recursion
<a href="#eq:dd_households_mce" data-reference-type="eqref"
data-reference="eq:dd_households_mce">[eq:dd_households_mce]</a> on
$`ih^{*}`$, at the dwelling speed and with the forward growth-neutrality
loading $`1 - \beta^{h}_{1} - \beta^{h}_{0}/(1-\beta(1-\beta^{h}_{0}))`$
on $`\Delta o^{h}_{t-1}`$.

#### Provenance and the anchor test.

Table <a href="#tab:dd_households_ih_prov" data-reference-type="ref"
data-reference="tab:dd_households_ih_prov">5</a> lists the dwelling
coefficients. Two are estimated on Australian data, jointly: the speed
$`\beta^{h}_{0} = 0.15`$ and the momentum lag $`\beta^{h}_{1} = 0.20`$.
The fit is a PAC-consistent profile: at every (speed, lag) pair on a
grid the expectation’s coefficients are re-minted and the host is
re-fitted, excluding 2020–21. Because the target less dwelling
investment trends over the sample, and a fit with no trend reads that
trend as slow adjustment, the fit carries a linear trend in the target
gap as a regressor, as FR-BDF 2026 does; the trend is not part of the
model’s law, and the projection re-bases the target at the launch. The
95 per cent likelihood set for the speed is $`[0.09,\ 0.22]`$ and for
the lag $`[0.05,\ 0.30]`$. The speed without the trend, 0.05, is
rejected (likelihood ratio 8.1), and so is the feature reference’s
0.5397 (likelihood ratio 236). A native least-squares fit of the host
without the trend gives a slower speed, 0.065 (standard error 0.041),
which differs from 0.15 at the 5 per cent level. The accelerator
$`b^{h}_{3}`$ on the change in the output gap stays at the reference’s
0.218, calibrated. Estimated freely it is 2.24, but most of that is the
mechanical link: dwelling investment is part of GDP, and the predicted
bias is about 1.5. On an output measure that excludes dwellings it is
wrong-signed (an instrumental-variables estimate of $`-4.45`$,
$`t = -3.2`$, excluding 2020–21) or, on the full sample, insignificant
($`-0.82`$); the carried value is close to ECB-BASE’s 0.227. At the
estimated speed and lag the host’s own roots are real, 0.80 and 0.25.

<div id="tab:dd_households_ih_prov">

| Symbol | Model name | Value | Provenance |
|:---|:---|:---|:---|
| $`\beta^{h}_{0}`$ | `au_ecm_pac_ih` | 0.15 | estimated, PAC-consistent profile with a target trend in the fit (95% $`[0.09, 0.22]`$) |
| $`\beta^{h}_{1}`$ | `au_ih_pac_L1` | 0.20 | estimated jointly (95% $`[0.05, 0.30]`$) |
| $`b^{h}_{3}`$ | `au_ih_ygap_sr` | 0.2179 | calibrated (the reference’s; the AU estimate is dominated by simultaneity) |
| $`\kappa_{pop},\ b_{dy}`$ | `au_ih_pop`, `au_ih_dy` | 1, 0 | imposed; the GDP-growth leg is carried at zero |
| $`c_{eg}`$ | `au_ih_ceg` | 0.5481 | ported |
| $`w_{\hat{h}}`$ | `au_ih_hat_w` | 1 | imposed (the composite target) |
| $`a_{els}`$ | `au_dwl_scale` | 1 | imposed (unit long-run elasticity) |
| $`\kappa_{k}`$ | `au_ih_k` | 1.5 | calibrated at the data’s point value (not identified) |
| $`\rho_{\hat{h}},\ a_{\hat{h},y}`$ | `au_ih_hat_rho`, `au_ih_hat_y` | 0.699, 0.301 | ported (sum imposed at one) |
| $`a_{\hat{h},i} = -a_{\hat{h},\pi}`$ | `au_ih_hat_i`, `au_ih_hat_pi` | $`-0.0156`$ | calibrated to the Australian user-cost coefficient (not significant) |
| $`\kappa^{h}_{0}`$ | `au_dwl_tar_const` | $`-5.2673`$ | estimated each vintage (normalisation) |
| $`\rho_{ph},\ \lambda_{ph}`$ | `au_rho_ph`, `au_lambda_ph` | 0.5050, 0.1129 | estimated ($`t = 6.8`$ and $`4.4`$; the reference’s speed is rejected) |
| $`\alpha_{ph,r}`$ | `au_alpha_ph_r` | $`-0.47`$ | calibrated between the estimate ($`-0.39`$, not identified) and the reference’s $`-0.83`$ |
| $`\alpha_{ph,hd}`$ | `au_alpha_ph_hd` | 0.5246 | calibrated: the reference’s long-run effect at the estimated speed |
| $`\theta_{uc},\ \theta_{stamp},\ \rho_{uc}`$ | `au_theta_uc`, … | 4, 2, 0.95 | ported |

Dwelling block: coefficients and provenance

</div>

## House prices and the housing user cost

The dwelling block carries the house-price chain. Its history is the ABS
residential property price index from 2003Q3 (extended past 2021 on the
growth of the ABS mean dwelling price), back-chained before then on the
BIS residential property price index for Australia; the gap is the
CPI-deflated level less a linear trend over the window. The real
house-price gap is the accumulation of its change,
$`ph_t = ph_{t-1} + \Delta ph_t`$, and
``` math
\begin{align}
\Delta ph_t &= \rho_{ph}\,\Delta ph_{t-1} + \alpha_{ph,y}\,\hat{y}_{t-1} + \alpha_{ph,r}\,\frac{\tilde{\imath}_{t-1} - \pi^{e}_{t-1}}{100}
  - \lambda_{ph}\bigl(ph_{t-1} - ph^{eq}_{t-1}\bigr) + \alpha_{ph,hd}\,hd_{t-1} + \varepsilon^{ph}_t , \notag \\
ph^{eq}_t &= -\theta_{uc}\,uc^{tr}_{t-1} - \theta_{stamp}\,\tau^{stamp}_{t-1}, \qquad
uc^{tr}_t = \rho_{uc}\,uc^{tr}_{t-1} + (1-\rho_{uc})\,\frac{\tilde{\imath}_{t-1} - \pi^{e}_{t-1}}{100} + \varepsilon^{uc}_t ,
\label{eq:dd_households_ph}
\end{align}
```
so house-price inflation has momentum ($`\rho_{ph} = 0.5050`$), falls
with the real policy rate ($`\alpha_{ph,r} = -0.47`$), rises with a
shortage of dwellings per head ($`\alpha_{ph,hd} = 0.5246`$) and closes
the gap to an equilibrium ($`\lambda_{ph} = 0.1129`$) that capitalises a
smoothed real rate, the housing user cost ($`\theta_{uc} = 4`$,
$`\rho_{uc} = 0.95`$), and the stamp-duty gap ($`\theta_{stamp} = 2`$).
The output-gap loading $`\alpha_{ph,y}`$ is zero. The law’s form is the
feature reference’s. Its persistence and error-correction speed are
estimated on Australian data (1995 on, without 2020–21, $`T = 118`$),
with a constant, a linear trend and a trend that stops in 2003Q3 as
regressors of the fit only, the method used for the dwelling host; the
reference’s speed of 0.184 is rejected ($`t = -2.78`$). The real-rate
loading is not identified on the same fit (a free estimate of $`-0.39`$,
$`t = -1.51`$) and is calibrated at $`-0.47`$, between the estimate and
the reference’s $`-0.83`$ and near the estimate on data to 2019, the
largest loading the block’s acceptance test admits (disclosure 83). The
housing-demand loading is calibrated so that, at the estimated speed, it
keeps the reference’s long-run effect (the fit does not reject it). The
law’s own roots are a complex pair of modulus 0.71. The equilibrium’s
capitalisation and stamp-duty terms are the reference’s, whose
equilibrium carried three further terms that are exactly zero there, so
the chain has no dependence on the fiscal accounts. The real rates in
the law and in the user cost $`uc^{tr}`$ are deflated by expected
inflation, read as in the dwelling belief state: the belief layer’s
state with a wedge in R0 and HY, the expectation formed the quarter
before in MCE. The house-price gap is the linearly de-trended log of a
nominal house-price index deflated by the consumer price index, and its
residual is large by construction: the law closes gaps in years, while
the de-trended series swings over decades.

House prices reach the rest of the model through three routes: the
capital-gains leg of the dwelling host, the housing stock in the
household account
<a href="#eq:dd_households_wealth" data-reference-type="eqref"
data-reference="eq:dd_households_wealth">[eq:dd_households_wealth]</a>,
which they revalue, and the net-worth gap in the fiscal block. The
stamp-duty gap is an AR(1) policy lever with persistence 0.95. The
dwelling-per-capita gap $`hd_t`$ is built in the supply block from
population growth less the growth of the dwelling stock, each against
its trend rate, with persistence $`\rho_{hd} = 0.714`$; it is read by
the house-price law and by the dwelling expectation’s state vector. The
mortgage rate $`i^{LH}`$ (`AU_I_LH`, from the financial block) adjusts
towards the cash rate plus a spread with persistence 0.7917; it drives
the debt-service gap and the effective rate on household debt in the
household account. The block also carries the dwelling value-added
deflator, whose inflation follows the market value-added price’s and
adds a persistent deviation of its own (estimated persistence 0.591;
Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>); the rent component of consumer
prices, the consumption deflator and nominal dwelling value added read
it.

## Key responses

The standard shocks’ responses are those of
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>, read here for the two household
hosts; every MCE and HY number is a deviation from that regime’s own
no-shock path. A 100 basis point one-quarter tightening lowers
consumption by a trough of about $`0.27`$ per cent in R0, $`0.25`$ per
cent in MCE and $`0.28`$ per cent in HY, inside the class band of
$`-0.30`$ to $`-0.12`$ per cent in all three regimes. With the host’s
cash-flow legs at zero, the response builds through the real-rate term,
its expectation, income and the household stocks, and in R0 and HY
reaches its trough after about three years. Dwelling investment falls by
about $`0.93`$ per cent in R0, $`0.92`$ per cent in MCE and $`0.93`$ per
cent in HY, inside the band of $`-2.5`$ to $`-0.64`$ per cent in every
regime, through the user-cost pair in the target, house prices and
output.

On government consumption of 1 per cent of GDP, consumption falls by
about $`0.68`$ per cent in R0, $`0.38`$ per cent in MCE and $`0.66`$ per
cent in HY, inside the band of $`-0.75`$ to $`-0.24`$; in R0 and HY it
first rises briefly (about $`0.21`$ per cent in the second quarter). A
temporary rise in government spending does not lower the consumption
anchor, because household potential income does not net it (disclosure
23). A permanent 10 per cent rise in commodity prices raises consumption
by about $`1.01`$ per cent in R0, $`0.94`$ per cent in MCE and $`1.02`$
per cent in HY, with the peak after 20 to 30 years. That is inside the
one-sided band (at least $`+0.24`$), but about four times the
comparator’s figure, which refers to a five-year horizon: the public
share of the windfall is returned to households through the budget’s
transfers, and the larger long-run response is a stated property of the
model (disclosure 77). A 10 per cent appreciation lowers consumption by
about $`0.31`$, $`0.30`$ and $`0.28`$ per cent in R0, MCE and HY, inside
the band of $`-0.9`$ to $`+0.3`$, while dwelling investment rises by
about $`1.16`$, $`1.36`$ and $`1.14`$ per cent, inside the band of
$`-0.65`$ to $`+3`$, with the policy rate about 0.75 percentage points
lower in R0. After a one-percentage-point cost-push shock to the
non-mining value-added price dwelling investment falls in every regime
($`-0.29`$, $`-0.54`$ and $`-0.29`$ per cent), because the real rate the
dwelling equations read is deflated by expected rather than realised
inflation. After a permanent 1 per cent rise in labour efficiency
consumption rises about $`0.98`$ per cent in R0, $`0.97`$ per cent in HY
and $`0.94`$ per cent in MCE, where it is still rising at the end of the
40-year horizon, beside GDP’s $`1.03`$ per cent in R0, and dwelling
investment overshoots, by about $`2.3`$ per cent in the fourth year in
R0, while the dwelling stock adjusts to the higher efficiency-labour
trend its target reads.

## Disclosed limitations

Five standing properties bear on these blocks. First, several
coefficients that shape the household responses are calibrations, not
estimates: consumption’s error-correction speed sits inside the range
the PAC-consistent Australian estimates span, while a sizing regression
in the host’s frame reads it slower (disclosures 37 and 86); the
dwelling target’s user-cost pair and stock loading are point values the
data do not identify (disclosure 80); and the house-price law’s
real-rate and housing-demand loadings are calibrations at an estimated
speed (disclosure 83). The dwelling speed is estimated with a trend in
the fit, and a native fit without the trend gives a slower speed that
differs from it. Second, the household account’s stock propensities are
calibrated at the wealth sensitivity of the net-worth term, about a
quarter of what the Reserve Bank’s state-panel elasticities imply,
because the larger values leave slow terms in the forward-regime
targets; the stocks’ histories are their laws run from zero, so their
levels are not the ABS balance sheets and only their deviations carry
information (disclosure 87). Third, after a permanent commodity-price
rise the long-run consumption response is several times the comparator’s
five-year figure, and it rests on the budget returning the public share
of the windfall to households; a user who assumes the government keeps
the windfall should not read the consumption response (disclosures 76
and 77). Fourth, the net foreign asset term in the consumption target
closes the external balance only slowly: at the calibrated propensity
net foreign asset deviations decay with a half-life of about 100
quarters, and after a permanent commodity-price rise they are still
moving at the end of the solution horizon (disclosure 93). Fifth, in the
forward regimes the order-one recursion
<a href="#eq:dd_households_mce" data-reference-type="eqref"
data-reference="eq:dd_households_mce">[eq:dd_households_mce]</a> differs
from Dynare’s native order-$`m`$ form, by expectation terms of order
$`10^{-4}`$ per quarter in consumption and less in dwelling investment
on the monetary shock (disclosure 9).

## Relation to the feature reference

The two hosts keep the economics of the feature reference
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>) and many of its coefficients: the
consumption target’s real-rate anchor and its income present value, and
on the housing side the capital-gains momentum term, the belief state’s
income elasticity, the structure of the house-price chain and the anchor
on effective labour supply. What changes is the form. The reference
error-corrected a de-trended (cyclical) consumption level towards an
auto-regressive target in gap form; the model of record simulates
levels, so the consumption target is a log level whose trend is an
explicit income anchor on household potential income, and the PAC
expectation is assembled from components of declared kind (dd for the
anchors, dl for the stationary components). The consumption target reads
the household’s non-property income relative to the potential it adds
back, through an income-only present value with a permanent-income
state, where the reference read a belief present value of a modelled
income ratio with labour, transfer and property tilts; personal income
tax enters once, through after-tax income; wealth enters through three
stocks of a household account, so that net interest changes net lending
and wealth rather than income, and net foreign assets enter as part of
one private net-worth aggregate; the real rate is deflated by expected
inflation; and the public share of a commodity windfall reaches
households through the budget, not through an add-on to the target. The
reference’s debt-service, deposit-income and transfer legs of the host
are written and carried at zero, and its hand-to-mouth host legs,
exactly zero in the reference itself, are not wired. The dwelling target
drops the reference’s housing-specific legs and closes on the object its
expectation forecasts, with a user cost calibrated to Australian data
inside the belief state and a dwelling stock that rebuilds. The dwelling
host’s speed and momentum lag and the house-price law’s persistence and
speed are estimated on Australian data, the consumption speed is a
calibration inside the Australian range, and the other coefficients of
the two hosts are the reference’s or calibrations to it.

# Business Investment

Business investment is the expenditure component most sensitive to the
policy rate in AUSPAC and the flow that accumulates the productive
capital stock read by potential output
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). The model carries it as two
behavioural hosts with different economics. Non-mining business
investment is a polynomial-adjustment-cost (PAC) host whose target is a
capital-demand condition: desired investment scales with effective
labour supply and with the capital part of non-mining market potential,
rises with the gap between the desired and the actual capital stock, and
falls with the user cost of capital. Monetary policy reaches it through
the cash rate and the ten-year yield in the user cost and through the
inflation anchor. Mining investment is a second PAC host whose target is
a commodity cash-flow condition in Australian dollars; it carries no
interest-rate term and adjusts towards both its flow target and the
mining capital stock. Farm business investment is an exogenous path that
scales with efficiency and labour supply. Aggregate business investment
is the sum of the three in chain-volume levels,
$`IB_t = IB^{\mathrm{m}}_t + IB^{\mathrm{nm}}_t + IB^{\mathrm{ag}}_t`$
(`AU_IB` $`=`$ `AU_IB_M` $`+`$ `AU_IB_NM` $`+`$ `AU_IB_AG`, the last
scaled by the exogenous efficiency and labour-supply index), and it is
this sum that the class table scores as “business investment”. Both
hosts follow the PAC form of
Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>: a growth equation that error-corrects
to a composite target, with momentum lags, an expectation of the
target’s future path and short-run legs. In regime R0 the expectation is
the belief-VAR projection with loadings minted by Dynare’s PAC machinery
; in MCE it is replaced by the $`m{=}1`$ forward recursion on the host’s
live target, with a growth-neutrality term on the trend the backward
equation’s own term reads
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>); in HY the investment hosts keep
the belief expectation while the financial block, and therefore the
ten-year yield in the user cost, is forward-looking.

Several terms below are written in *gap form*: each is measured against
a reference series that equals the same term’s value on the model’s
no-shock reference path (and its realised value on history). Such a term
is therefore zero on the baseline and on history and acts only on
deviations from the baseline, so it changes the model’s responses to
shocks without moving the launch, the history or the estimated
equations. We write these references as $`x^{(\cdot)}_t`$.

## Non-mining business investment

#### Notation.

Write $`ib_t = \ln IB^{\mathrm{nm}}_t`$ for the log level of non-mining
business investment (`AU_IB_NM`); $`o_t`$ for the trend component of its
target (`AU_IB_NM_O`) and $`ib^{*}_t`$ for the full target
(`AU_IB_NM_TARGET`); $`\hat{h}_t`$ for the belief component
(`AU_IB_NM_HAT`); $`\ell^{e}_t`$ for log effective labour supply
(`AU_ELS_L`, labour supply plus labour efficiency at the NAIRU);
$`\hat{r}^{k}_t`$ for the user-cost gap (`AU_RKB_GAP`, in percentage
points per quarter) and $`uc_{ss}`$ for the steady-state user cost
(`au_uc_k_ss`, per cent per quarter); $`k_t = \ln K^{\mathrm{nm}}_t`$
for the log non-mining capital stock (`AU_KB_NM`); $`q_t`$ for the
Tobin’s-$`q`$ capital gap (`AU_Q_GAP`); $`\hat{y}^{\mathrm{nm}}_t`$ for
the non-mining demand-growth gap (`AU_YHAT_NM`) and $`\hat{y}^{d}_t`$
for the level non-mining market output gap, the log of non-mining market
output less its potential (`AU_YHAT_NM_DEM` divided by the sector weight
`au_w_qn_nm`); and $`df_t = \ln(C_t + I^{H}_t + G_t + I^{G}_t + X_t)`$
for final demand excluding business investment (summed chain volumes),
whose growth less the balanced-growth rate $`g`$ is the identity
`AU_DF_G`; $`g = \texttt{au\_g\_ib}/100`$ converts the parameter, held
in per cent per quarter, to the log-difference (fraction) units of
$`\Delta df_t`$.

#### Target.

The trend component of the target is effective labour supply with a unit
elasticity plus the capital part of non-mining market potential per unit
of effective labour,
``` math
\begin{equation}
  \label{eq:dd_investment_o}
  o_t \;=\; c_{o} \;+\; \ell^{e}_{t-1}
  \;+\; \kappa_{k}\Bigl[\tfrac{\sigma}{\sigma-1}\ln\Bigl(1-\alpha+\alpha\,
        e^{\frac{\sigma-1}{\sigma}\,(k_{t-1}-\ell^{e}_{t-1}-\kappa_{0})}\Bigr) \;-\; x^{kn}_t\Bigr]
  \;+\; \varepsilon^{o}_t ,
  \qquad \kappa_k = 1,\quad \sigma = 0.5366,\quad \alpha = 0.35 ,
\end{equation}
```
where the constant $`c_o`$ (`au_binv_tar_const`) is re-computed from the
data at each vintage and the unit coefficient on labour
(`au_binv_scale`) is imposed, so desired investment grows with
population, participation, hours and labour efficiency on the balanced
growth path. The bracket is the constant-elasticity-of-substitution
(CES) term of non-mining market potential
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>), evaluated on last quarter’s
stock: $`\sigma`$ (`au_ces_sigma`) is the elasticity of substitution
between capital and labour, $`\alpha`$ (`au_ces_alpha`) the capital
weight and $`\kappa_0`$ (`au_ces_kl0_nm`) the normalisation of the
capital–labour ratio. With it the target scales on output, as FR-BDF and
ECB-BASE scale desired capital, rather than on labour alone, which
carries no capital. Its weight $`\kappa_k`$ (`au_inv_kn`) is imposed at
the references’ unit scale: the data’s free loading, 1.7 with a standard
error of 3.3, does not reject it (disclosure 83). The term is in gap
form ($`x^{kn}`$, `X_AU_KNMREF`).

The target the error correction acts on is the composite the PAC
expectation forecasts, the trend plus the belief component $`\hat{h}`$
of equation <a href="#eq:dd_investment_hat" data-reference-type="eqref"
data-reference="eq:dd_investment_hat">[eq:dd_investment_hat]</a>, which
carries the user cost, plus a stock term on the capital gap,
``` math
\begin{equation}
  \label{eq:dd_investment_target}
  ib^{*}_t \;=\; o_t \;+\; \omega_h\,\hat{h}_t \;+\; \kappa_q\bigl(q_{t-1} - x^{q}_t\bigr),
  \qquad \kappa_q = 0.75 .
\end{equation}
```
The stock term makes the target a stock-adjustment condition: when the
actual non-mining stock falls short of the desired stock (defined in
equation <a href="#eq:dd_investment_q" data-reference-type="eqref"
data-reference="eq:dd_investment_q">[eq:dd_investment_q]</a> with the
user cost inside it), desired investment rises until the stock has
rebuilt. The loading $`\kappa_q`$ (`au_binv_k`) is *calibrated*. The
data’s point estimate is 0.36 with a standard error of 0.46
(right-signed but not identified), and at that value two of the
forward-regime walls fail; the walls admit a window of about 0.71 to
0.83, and 0.75 is the value inside it with the larger smallest wall
margin, within one standard error of the data’s point (disclosure 83).
The term is in gap form ($`x^{q}`$, `X_AU_QREF`).

The PAC expectation is built from the same decomposition of the target,
as in ECB-BASE, whose expectation is the present value of the same
target’s future changes . The first component is the trend $`o_t`$, of
kind `dd` (a trend forecast in differences). The second is the belief
state
``` math
\begin{equation}
  \label{eq:dd_investment_hat}
  \begin{aligned}
  \hat{h}_t \;=\; {} & \rho_{ib}\,\hat{h}_{t-1}
  \;+\; (1-\rho_{ib})\bigl(\hat{y}^{\mathrm{nm}}_{t-1} + \sigma_w\,\hat{r}^{k}_{t-1}\bigr) \\
  & +\; (1-\rho_{ib})\bigl(\hat{y}^{d}_{t-1} - \hat{y}^{\mathrm{nm}}_{t-1} - x^{g}_t\bigr)
  \;+\; \varepsilon^{h}_t ,
  \qquad \rho_{ib} = 0.694,\quad
  \sigma_w \;=\; -\frac{\sigma_{\mathrm{nm}}}{uc_{ss}} \;=\; -0.2169 ,
  \end{aligned}
\end{equation}
```
which partially adjusts toward the non-mining output gap plus the
user-cost term; it is the reference’s target law (`rho_ib_aux_w`)
carried as a member of the block’s belief VAR. The second line, in gap
form ($`x^{g}`$, `X_AU_GNMREF`), replaces the demand-growth gap
$`\hat{y}^{\mathrm{nm}}`$, a filter of demand growth that forgets a
level gap, by the level market output gap $`\hat{y}^{d}`$, the object
the hours companion reads
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>); on the no-shock path the second
line is zero and the belief state reads $`\hat{y}^{\mathrm{nm}}`$. In
the user-cost term $`\sigma_w`$ is `sigma_nm_w`,
$`\sigma_{\mathrm{nm}} = 0.5366`$ is the reference’s CES elasticity of
substitution in the non-mining market sector, and $`uc_{ss} = 2.4739`$.
Dividing the percentage-point gap by the steady-state user cost turns it
into a proportional deviation,
$`\mathrm{d}\ln uc \approx \hat{r}^{k}/uc_{ss}`$, so
$`\sigma_w\hat{r}^{k}`$ is the CES first-order condition
$`-\sigma\,\mathrm{d}\ln uc`$ of with the unit bridge written once, in
the coefficient. This component is of kind `dl`: its expectation
forecasts the future *changes* of $`\hat{h}`$, not its levels.

#### The host.

Non-mining investment growth is
``` math
\begin{equation}
  \label{eq:dd_investment_host}
  \begin{aligned}
  \Delta ib_t \;=\; {} &
    b_0\bigl(ib^{*}_{t-1} - ib_{t-1}\bigr)
    \;+\; b_1\,\Delta ib_{t-1} \;+\; b_2\,\Delta ib_{t-2}
    \;+\; \mathcal{PV}^{o}_t \;+\; \omega_h\,\mathcal{PV}^{h}_t
    \;+\; \phi^{gn}\,\Delta o_{t-1} \\
  & +\; b_3\,\bigl(\Delta df_t - g\bigr)
    \;+\; \lambda_{k}\,q_{t-1}
    \;+\; \varepsilon^{ib}_t ,
  \end{aligned}
\end{equation}
```
with $`b_0 = 0.07`$ (`au_ecm_pac_binv`, calibrated at the top of the
Australian interval), $`b_1 = 0.33`$ and $`b_2 = 0.11`$
(`au_ib_nm_pac_L1`, `au_ib_nm_pac_L2`), the component weight
$`\omega_h = 1`$ (`au_binv_hat_w`, imposed and kept as a named parameter
so that the channel is visible to the gate that reads it), and the
minted growth-neutrality correction $`\phi^{gn} = 0.0878`$ on the
trend’s lagged growth. The two expectation terms are fixed linear
combinations of the lagged states $`z_{t-1}`$ of the block’s belief VAR,
where $`z`$ holds the trend’s growth, the user-cost gap, $`\hat{h}`$ and
fifteen macroeconomic states (sectoral output, policy-rate, inflation,
unemployment, exchange-rate, fiscal, foreign and commodity gaps). The
trend component $`\mathcal{PV}^{o}_t = h^{o\prime} z_{t-1}`$ loads only
its own lagged growth (0.0024) and a constant (0.0026); the constant is
derived from model growth, as one less the host’s own lags, that loading
and $`\phi^{gn}`$, times the balanced-growth rate, so that the term
supplies its share of trend growth on the balanced path. The belief
component is
``` math
\begin{equation}
  \label{eq:dd_investment_pvh}
  \mathcal{PV}^{h}_t \;=\; h^{h}_{0}
  \;+\; h^{h}_{r}\bigl(\hat{r}^{k}_{t-1} - x^{r}_t\bigr)
  \;+\; h^{h}_{h}\bigl(\hat{h}_{t-1} - x^{h}_t\bigr)
  \;+\; h^{h}_{y}\bigl(\hat{y}^{d}_{t-1} - x^{g}_t\bigr)
  \;+\; \textstyle\sum_{j} h^{h}_{j}\,z_{j,t-1},
\end{equation}
```
where the last sum runs over the other states of $`z`$. Two features
matter. First, the output-gap state is read as the belief state reads
it, the level market gap in gap form, so the expectation forecasts the
driver its own target carries. Second, the user-cost gap and the belief
state enter less their values a quarter earlier on the no-shock
reference path ($`x^{r}`$, `X_AU_RKBREF`; $`x^{h}`$, `X_AU_IBHREF`; both
zero on history, so the estimated term and the residual history are
unchanged). A level read would forecast the return of both states to
zero, which on the no-shock path does not happen: the user-cost gap
stands above zero there (Section
<a href="#sec:dd_investment_limits" data-reference-type="ref"
data-reference="sec:dd_investment_limits">6.6</a>). The largest loadings
are on $`\hat{h}`$ itself ($`-0.0565`$), the output gap ($`+0.0120`$),
the user-cost gap ($`-0.0068`$) and the policy-rate gap ($`-0.0017`$);
the full vector is listed in
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>.

The demand leg is FR-BDF 2026’s : $`b_3 = 0.7762`$ (`au_binv_df`) on the
contemporaneous growth of final demand excluding business investment
less the balanced-growth rate, so the leg is zero on the balanced-growth
path; FR-BDF moved to this object from value added to limit the
endogeneity of investment’s own output. It takes the place of FR-BDF
2019’s lagged change of the non-mining demand gap, which Australian data
reject. The coefficient is the full-sample estimate with the history’s
own demand trend ($`t = 2.20`$); it is significant only with 2020–21 in
the sample, and without those quarters no form of the leg is
(disclosure 42). Tobin’s $`q`$ in gap form is
``` math
\begin{equation}
  \label{eq:dd_investment_q}
  q_t \;=\; \ell^{e}_t \;-\; \theta_{kq}\,\frac{\hat{r}^{k}_t}{uc_{ss}} \;-\; k_t \;-\; q_0 ,
  \qquad \lambda_k = 0,\quad \theta_{kq} = 0.8255 ,
\end{equation}
```
desired capital net of its user cost less actual capital, with $`q_0`$
(`au_q_gap_launch`) a re-centring constant that sets the gap to zero at
launch. The loading $`\theta_{kq}`$ (`au_theta_kq`) is the reference’s
$`\sigma_{\mathrm{nm}}/(1-\alpha_{\mathrm{nm}})`$, the long-run
user-cost elasticity of capital implied by the CES technology when
potential output carries capital. The gap reaches investment through the
target, at $`\kappa_q`$ in
equation <a href="#eq:dd_investment_target" data-reference-type="eqref"
data-reference="eq:dd_investment_target">[eq:dd_investment_target]</a>;
the host’s own pull $`\lambda_k`$ (`au_binv_kacc`) is carried at zero,
because the PAC-consistent estimate of the reference’s host pull is
wrong-signed on Australian data ($`-0.035`$, $`t = -2.35`$;
disclosure 42), and a non-zero value would count the stock gap twice.

#### Identities.

The business capital stocks accumulate by perpetual inventory in the
model’s identities, at the common depreciation rate $`\delta = 0.0134`$
per quarter (`au_delta_k`) and in chain-volume levels,
``` math
\begin{equation}
  \label{eq:dd_investment_pim}
  K^{\mathrm{nm}}_t = IB^{\mathrm{nm}}_t + (1-\delta)K^{\mathrm{nm}}_{t-1},
  \qquad
  K^{\mathrm{ag}}_t = IB^{\mathrm{ag}}_t + (1-\delta)K^{\mathrm{ag}}_{t-1},
  \qquad
  K^B_t = K^{\mathrm{nm}}_t + K^{\mathrm{m}}_t + K^{\mathrm{ag}}_t,
\end{equation}
```
with farm investment scaled by the exogenous efficiency and
labour-supply index and the mining stock $`K^{\mathrm{m}}`$ accumulated
in growth form
(Section <a href="#sec:dd_supply_capital" data-reference-type="ref"
data-reference="sec:dd_supply_capital">4.2</a>). Tobin’s $`q`$ and the
capital scale of the target read $`K^{\mathrm{nm}}`$; the business stock
$`K^B`$, with the dwelling stock, forms the total stock
$`K_t = K^B_t + K^H_t`$ that aggregate potential output reads
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). On history each stock equals its
published ABS sector net capital stock at every June benchmark: the
non-mining market sector less farm capital for $`K^{\mathrm{nm}}`$,
mining, farm and dwellings, so that $`K^B`$ equals the ABS market-sector
stock at each benchmark. Between benchmarks each stock follows the
perpetual inventory on the model’s own investment flow at the
depreciation rate the ABS stocks imply for that year, and the
accumulation law’s residual carries the difference from the model’s
depreciation rate; after the last benchmark the stocks run forward at
the model’s rates. The block itself has twelve equations: the two
expectation terms, the host, $`o_t`$, $`ib^{*}_t`$, $`\hat{h}_t`$ and
$`q_t`$, a lag carrier for $`\Delta ib_{t-2}`$, the lagged growth of
aggregate investment, the final-demand identity, and a trend investment
path whose hysteresis leg is a structural zero (the hysteresis loading
is closed at zero), written out so that the zero is asserted against the
compiled model rather than dropped.

## The user cost of capital

The user-cost gap is built in the financial block and is the route by
which interest rates reach the non-mining target, both through the
belief component and through the desired stock in $`q`$. It is a
Jorgenson cost of capital in gap form, with partial adjustment:
``` math
\begin{equation}
  \label{eq:dd_investment_uc}
  \hat{r}^{k}_t \;=\; a_{i}\bigl(w_c\,\hat{\imath}_t + (1-w_c)\,i^{10}_t\bigr) \;+\; \rho_{r}\,\hat{r}^{k}_{t-1}
  \;-\; a_{\pi}\bigl(\bar{\pi}_t - \pi_{ss} - \pi^{tar}_t\bigr)
  \;+\; a_{rp}\,\frac{rp^{k}_t}{100}
  \;-\; a_{cg}\,cg^{k}_t
  \;+\; a_{cit}\,\tau^{cit}_t
  \;+\; \varepsilon^{r}_t ,
\end{equation}
```
where $`\hat{\imath}`$ is the policy-rate gap, $`i^{10}`$ the ten-year
yield gap (`AU_I10Y_GAP`: the present value of the expected short rate
plus the term premium; in R0 the present value reads the live
policy-rate gap with the belief VAR’s weights on the other states, in
MCE and HY it is forward-looking),
$`\bar{\pi}_t - \pi_{ss} - \pi^{tar}_t`$ is the inflation anchor’s
deviation from the effective target (the Fisher term), $`rp^{k}`$ is the
relative price of capital goods, $`cg^{k}`$ the smoothed expected
capital gain on them and $`\tau^{cit}`$ the corporate-income-tax gap
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). The funding rate is a
blend of the short and the long rate at the reference’s cost-of-capital
weights, a quarter on the cash rate and three quarters on the ten-year
yield ($`w_c`$, `au_rkb_wcash`, calibrated). The persistence $`\rho_r`$
(`au_rkb_ar_L1`) is *calibrated* at $`0.891`$, an estimate on the
history in which the real rate is the ten-year indexed bond yield. On
the history in which the business-investment deflator is the ABS
implicit price deflator, the same regression gives a persistence of
$`0.929`$ and a wrong-signed rate leg ($`-0.024`$, $`t = -1.16`$), and
fails the forward stability wall, so the persistence is held. The rate
leg is *imposed* at $`a_i = 1-\rho_r = 0.109`$ (`au_rkb_i10y`), a
long-run gain of exactly one on the funding rate, by the doctrine
already used for the Fisher term. The other four are derived from the
same persistence so that each long-run gain equals the reference’s
static Jorgenson coefficient: $`a_\pi = 1-\rho_r = 0.109`$ gives a gain
of exactly one on the anchor, so a percentage point higher anchor lowers
the real user cost one for one;
$`a_{rp} = (1-\rho_r)\,uc_{ss} = 0.270`$;
$`a_{cg} = (1-\rho_r)(1-\delta) = 0.108`$; and $`a_{cit} = 0.386`$,
$`(1-\rho_r)`$ times the tax-wedge gain $`uc_{ss}/(1-\tau^{cit}_{ss})`$.
A sustained percentage point on the cash rate and the ten-year yield
together therefore raises the user cost by a percentage point in the
long run, and the cash rate reaches it directly as well as through the
ten-year yield’s expected policy path.

The relative price and the capital-gain smoother are
``` math
\begin{equation}
  \label{eq:dd_investment_cg}
  rp^{k}_t \;=\; p^{ib}_t + p^{*}_t - p^{q,\mathrm{nm}}_t - rp_0 ,
  \qquad
  cg^{k}_t \;=\; \rho_{cg}\,cg^{k}_{t-1} + (1-\rho_{cg})\bigl(rp^{k}_t - rp^{k}_{t-1}\bigr),
  \qquad \rho_{cg} = 0.975 ,
\end{equation}
```
where $`p^{ib}`$ and $`p^{q,\mathrm{nm}}`$ are the business-investment
deflator and the non-mining value-added price (`AU_P_IB_L`,
`AU_P_QNM_L`), $`p^{*}`$ is the inflation-target price path
(`AU_P_STAR_L`) and $`rp_0`$ a launch constant. The smoothing speed
$`\rho_{cg}`$ (`au_rho_cg`) is *calibrated*, not estimated: the
Australian data do not identify it, and the model takes ECB-MC’s coded
value , a half-life of about 27 quarters, in place of the reference’s
$`0.85`$, under which a transitory move in value-added prices swung
non-mining investment by about $`\pm1.5`$ per cent (disclosure 10). With
$`\rho_{cg} = 0.975`$, a one-quarter one per cent value-added price
shock with the policy rate and the nominal exchange rate held lowers GDP
by about $`0.08`$ per cent with no overshoot, against FR-BDF’s $`0.47`$
per cent (disclosure 10).[^2] The belief VAR carries its own perceived
law for the user-cost gap, which R0 and HY use to form the investment
expectation. That companion law follows the realised law in
equation <a href="#eq:dd_investment_uc" data-reference-type="eqref"
data-reference="eq:dd_investment_uc">[eq:dd_investment_uc]</a>: its
persistence is the live law’s own, and it loads the policy-rate gap at
the live law’s reduced form, the rate leg times the cash-rate weight
plus the long-rate weight times the ten-year yield’s own loading on the
policy-rate gap (calibrated, and checked against the built model at
every build), so the user cost is no more rate-sensitive in the belief
than in the realised law. The companion does not see the term premium.
The reference’s credit chain (leverage-driven loan and bond spreads) is
not carried.

## Mining investment

#### Target.

Mining investment ($`ib^{\mathrm{m}}_t = \ln IB^{\mathrm{m}}_t`$,
`AU_IB_M`) error-corrects to a target of kind `dl` built from the
commodity cash flow that accrues to reproducible capital and from
effective labour supply,
``` math
\begin{equation}
  \label{eq:dd_investment_m_target}
  o^{\mathrm{m}}_t \;=\; c_{m} \;+\; \theta_{cf}\,(1-s_{rent})\,p^{com,A}_t \;+\; \ell^{e}_t \;+\; \varepsilon^{o,\mathrm{m}}_t ,
  \qquad p^{com,A}_t \;=\; p^{com}_t + \frac{\hat{s}_t + \bar{s}_t}{100} + x^{us}_t ,
  \qquad \theta_{cf} = 1.9898,\quad s_{rent} = 0.5 ,
\end{equation}
```
where $`p^{com,A}`$ (`AU_PCOM_AUD_L`) is the real commodity price in
Australian dollars: the log world commodity-price level $`p^{com}`$
(`AU_PCOM_L`) converted at the total real exchange rate, the gap
$`\hat{s}`$ (`AU_S_GAP`) plus its equilibrium $`\bar{s}`$ (`AU_S_BAR`),
both in per cent, and the US dollar cross-rate wedge $`x^{us}`$
(`AU_XUSD_W`). An appreciation therefore lowers the target as a fall in
world prices does. $`s_{rent}`$ (`au_s_rent_m`) is the share of mining
gross operating surplus that is resource rent to the fixed factor,
$`\theta_{cf}`$ (`au_ibm_cf_load`) is the target’s loading on the
remaining quasi-rent, and the unit elasticity on effective labour
(`au_ibm_leff`) is imposed, as in the reference, so mining capital
deepens with the labour input on the balanced growth path. The product
$`\theta_{cf}(1-s_{rent}) = 0.9949`$ is the target’s elasticity to the
Australian-dollar commodity price. The target carries no interest rate:
the reference found the domestic rate term insignificant and
wrong-signed and set it to zero, so the target has no stationary gap
component.

#### The host.

Mining investment growth is
``` math
\begin{equation}
  \label{eq:dd_investment_m_host}
  \begin{aligned}
  \Delta ib^{\mathrm{m}}_t \;=\; {} &
    b^{\mathrm{m}}_0\bigl(o^{\mathrm{m}}_{t-1} - ib^{\mathrm{m}}_{t-1}\bigr)
    \;+\; b^{\mathrm{m}}_1\,\Delta ib^{\mathrm{m}}_{t-1}
    \;+\; \mathcal{PV}^{\mathrm{m}}_t
    \;+\; \phi^{gn}_{\mathrm{m}}\,\Delta \ell^{e}_{t-1} \\
  & +\; b^{\mathrm{m}}_3\,\Delta p^{com,A}_t
    \;+\; b^{\mathrm{m}}_4\bigl(o^{\mathrm{m}}_{t-1} - k^{\mathrm{m}}_{t-1} - c_{k}\bigr)
    \;+\; \varepsilon^{ib,\mathrm{m}}_t ,
  \end{aligned}
\end{equation}
```
with the flow error-correction speed $`b^{\mathrm{m}}_0 = 0.03`$
(`au_ecm_pac_mining`, calibrated), the momentum lag
$`b^{\mathrm{m}}_1 = 0.197`$ (`au_ib_m_pac_L1`), the contemporaneous
commodity-price leg $`b^{\mathrm{m}}_3 = 0.315`$ (`au_ib_m_pcom_sr`) and
the minted growth-neutrality correction
$`\phi^{gn}_{\mathrm{m}} = 0.2688`$. The growth-neutrality term
multiplies the growth of the target’s trend part, effective labour, not
the change of the whole target: the rest of the target’s change is
Australian-dollar commodity-price and exchange-rate movement, which the
expectation already forecasts. The last term makes the host a stock
adjustment: $`b^{\mathrm{m}}_4 = 0.0544`$ (`au_ib_m_kgap`) loads the
distance of the flow target from the log mining capital stock
$`k^{\mathrm{m}}`$ (`AU_KM_L`), net of the constant $`c_k = -3.672`$
(`au_km_tgap_c`), so mining investment keeps building until capital has
caught up with a permanently higher target. The constant is the history
mean of the target less capital, so the gap is zero on average over the
estimation sample. The expectation is
``` math
\begin{equation}
  \label{eq:dd_investment_m_pv}
  \begin{aligned}
  \mathcal{PV}^{\mathrm{m}}_t \;=\; {} & h_{0} \;+\; h_{o}\,\theta_{cf}(1-s_{rent})\Bigl(p^{com}_{t-1}
      + \frac{\hat{s}_{t-1} + \bar{s}_{t-1}}{100} + \theta_{feer}\,f_{t-1} + \theta_{cib}\,c^{com}_{t-1}\Bigr) \\
    & +\; h_{gap}\,\hat{p}^{com}_{t-1}
    \;+\; h_{bar}\,\bar{p}^{com}_{t-1}
    \;+\; h_{d}\,d^{com}_{t-1}
    \;+\; h_{s}\,\hat{s}_{t-1},
  \end{aligned}
\end{equation}
```
with $`h_o = -0.03`$, $`h_{gap} = 0.0110`$, $`h_{bar} = 0.0235`$,
$`h_d = 0.0168`$ and a negligible loading on the exchange-rate gap
($`h_s = 6.0\times10^{-5}`$), where $`\hat{p}^{com}`$, $`\bar{p}^{com}`$
and $`d^{com}`$ are the commodity-price gap, its trend and its growth
impulse defined below. Under the `dl` form the loading on the lagged
target is exactly minus the error-correction speed, so the expectation
cancels the error correction’s pull on the commodity component and
replaces it with a forecast of that component’s future changes. Only the
commodity component of the target enters that slot: when the whole
trending target entered it the host had no balanced growth path, and the
trend in effective labour reaches the host through the growth-neutrality
correction instead. The constant $`h_0 = -0.00498`$ is the minted
constant plus the term’s share of trend growth, one less the own lag and
$`\phi^{gn}_{\mathrm{m}}`$, times the balanced-growth rate, so the
expectation supplies that share on the balanced path.

The slot reads the equilibrium real exchange rate net of every part the
companion that forecasts the target does not carry. The equilibrium rate
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>) is the sum of an immediate
commodity part, $`-\theta_{rc}(\bar{p}^{com} - p^{com}_0)`$ with
$`\theta_{rc} = 0.214`$, a slower commodity part
$`-\theta_{cib}\,c^{com}`$ ($`\theta_{cib} = 0.1856`$, `au_pcib_theta`,
with $`c^{com}`$ the smoothed change of the commodity trend,
`AU_PCIB_L`) and the trade term $`-\theta_{feer} f`$
($`\theta_{feer} = 0.5895`$, `au_theta_feer`, with $`f`$ the equilibrium
part that moves with world demand net of home supply, `AU_FEER_L`), each
scaled by 100. Adding back the last two leaves the immediate commodity
part alone in the slot.[^3] A permanent move in the trade term or the
slower commodity part therefore reaches mining investment through the
error correction in every regime, as effective labour and the cross rate
do; if the slot read the whole equilibrium rate it would cancel that
pull in R0 and HY, and mining investment there would ignore those moves
while MCE’s responded.

#### Commodity prices and the rest of the block.

The mining block also holds the laws of the world commodity price. The
level returns to a driftless random-walk trend at speed
$`\lambda_{com} = 0.1`$, and its growth impulse is an autoregression
that reads the US and Chinese output gaps:
``` math
\begin{equation}
  \label{eq:dd_investment_pcom}
  \begin{aligned}
  p^{com}_t &= p^{com}_{t-1} + d^{com}_t - \lambda_{com}\bigl(p^{com}_{t-1} - \bar{p}^{com}_{t-1}\bigr) + \varepsilon^{step}_t,
  \qquad
  \bar{p}^{com}_t = \bar{p}^{com}_{t-1} + \varepsilon^{tot,perm}_t,
  \qquad \hat{p}^{com}_t = p^{com}_t - \bar{p}^{com}_t, \\
  d^{com}_t &= \rho_{com}\,d^{com}_{t-1} + b_{us}\,\frac{\hat{y}^{us}_t}{100} + b_{cn}\,\frac{\hat{y}^{cn}_{t-1}}{100} + \varepsilon^{com}_t ,
  \end{aligned}
\end{equation}
```
with $`\rho_{com} = 0.3839`$, $`b_{us} = 0.2895`$ and
$`b_{cn} = 1.0014`$, and with the US and Chinese gaps following their
own autoregressions (persistence 0.8057 and 0.365). The $`/100`$ bridges
convert the percent-class foreign gaps into the fraction-class log
growth. The trend carries no drift: the data-estimated drift of about
one per cent a quarter was significant, but a relative price cannot grow
without bound on a balanced growth path, so the drift is imposed away on
that theory target and history is carried by permanent shocks to the
trend. A shock to the trend alone is news about the equilibrium, which
the observed level follows at $`\lambda_{com}`$; the step shock
$`\varepsilon^{step}`$ moves the observed level itself, and a realised
permanent rise, the class table’s commodity arm, moves both together.
The Chinese gap is zero on history, so its channel opens only when a
scenario shocks it. Mining capital follows a de-drifted
perpetual-inventory law at depreciation $`\delta_{\mathrm{m}} = 0.0154`$
and trend growth $`g_{km}`$, and mining capacity accumulates the capital
growth of four to sixteen quarters earlier with time-to-build weights
that sum to one, scaled by the return to reproducible capital
$`\kappa_{qk} = 0.51`$; capacity is read by the supply side
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). The block’s remaining equations
are the definitions of the cash flow and the capital gap, the lag
carriers of that sum and three foreign price levels (oil, fuel and
foreign manufactures) read by the price block
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). The block has thirty-one
equations.

## Provenance and the anchor tests

Table <a href="#tab:dd_investment_prov" data-reference-type="ref"
data-reference="tab:dd_investment_prov">[tab:dd_investment_prov]</a>
lists the coefficients that matter. The non-mining momentum lags are
ported from the feature reference, which had imported the non-mining set
from FR-BDF after the structural PAC restriction was rejected on
Australian data
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>); its speed is calibrated inside
the Australian interval, its demand leg at its full-sample estimate, its
stock-term loading inside the window the forward-regime walls admit, and
the capital scale of its target is imposed at one. The mining host’s
speed is calibrated, and its momentum lag, commodity-price leg and
stock-adjustment loading are estimated on Australian data with that
speed held. The user-cost law’s persistence is calibrated at an earlier
estimate and its rate leg is imposed at a long-run gain of one. The
target constants are normalisations re-computed each vintage.

Every block report prints, for each carried coefficient its own
estimator can reach, the unconstrained native estimate on the host’s
sample (non-linear least squares, 1996Q2–2026Q2, $`T = 121`$) and its
$`t`$-statistic *against the carried value*. For non-mining investment
the data do not distinguish the error-correction speed from the carried
value ($`0.052`$ against $`0.07`$, $`t = -0.67`$) or the demand leg from
its calibration ($`0.789`$ against $`0.776`$, $`t = +0.05`$), but reject
the first momentum lag (native $`-0.18`$ against $`0.33`$,
$`t = -5.93`$). The lag is held at FR-BDF’s value because the quarterly
series is interpolated from annual data, and the native non-mining fit,
with a negative momentum lag, is not a specification the model could
carry. A PAC-consistent profile, which re-mints the expectation at every
grid point with the lag held at $`0.33`$, puts the Australian interval
for the speed at $`0.002`$ to $`0.070`$ and rejects FR-BDF’s $`0.096`$
(likelihood ratio 8.5); the speed is calibrated at the top of that
interval, nearest FR-BDF.[^4] No trend, step or break enters. Putting
actual output in the target at unit elasticity, the scale FR-BDF and
ECB-BASE use, was tested and not adopted: the data are indifferent, and
the term makes the forward regimes’ neutrality measurement depend on the
terminal horizon (disclosure 42). The capital scale of
equation <a href="#eq:dd_investment_o" data-reference-type="eqref"
data-reference="eq:dd_investment_o">[eq:dd_investment_o]</a> brings the
target to the references’ output scale through the capital part of
potential instead.

For mining the unconstrained fit drives the flow speed to zero
($`0.000`$, standard error $`0.002`$, $`t = -17.3`$ against the
calibrated $`0.03`$), and at so slow a speed the long-run responses are
still moving after fifty years. A likelihood profile in the block’s own
frame, with the commodity-price and capital-stock legs kept, includes
$`0.03`$ in its 95 per cent set with or without a deterministic trend in
the target gap (disclosure 90). The momentum lag, the commodity-price
leg and the stock gap are estimated with the speed held, and none is
significant on that condition ($`t = 0.90`$, $`1.49`$ and $`0.75`$). The
mining speed is therefore a calibration, disclosed as one. The reading
is that the class speeds are a modelling choice the Australian data
dispute for mining and do not identify for non-mining investment.

<div class="tabular">

l l r L3.1cm L4.6cm & Coefficient & Value & Status & Native estimate
(s.e.); $`t`$ vs carried value\
\
$`b_0`$ & `au_ecm_pac_binv` & 0.07 & Calibrated & 0.052 (0.027);
$`-0.67`$, not distinguished\
$`b_1`$ & `au_ib_nm_pac_L1` & 0.33 & Ported & $`-0.177`$ (0.085);
$`-5.93`$, rejected\
$`b_2`$ & `au_ib_nm_pac_L2` & 0.11 & Ported & —\
$`b_3`$ & `au_binv_df` & 0.7762 & Calibrated (full-sample estimate) &
0.789 (0.238); $`+0.05`$\
$`\kappa_q`$ & `au_binv_k` & 0.75 & Calibrated (wall window) & 0.36
(0.46); not identified\
$`\kappa_k`$ & `au_inv_kn` & 1 & Imposed & 1.7 (3.3); not rejected\
$`\lambda_k`$ & `au_binv_kacc` & 0 & Calibrated & PAC-consistent
$`-0.035`$; wrong sign\
$`\theta_{kq}`$ & `au_theta_kq` & 0.8255 & Ported & —\
$`\sigma_w`$ & `sigma_nm_w` & $`-0.2169`$ & Ported ($`-0.5366/2.4739`$)
& —\
$`\rho_{ib}`$ & `rho_ib_aux_w` & 0.694 & Ported & —\
$`\omega_h`$ & `au_binv_hat_w` & 1 & Imposed & —\
unit labour & `au_binv_scale` & 1 & Imposed & —\
\
$`a_i`$ & `au_rkb_i10y` & 0.109 & Imposed ($`1-\rho_r`$) & data history
$`-0.024`$ (0.020)\
$`\rho_r`$ & `au_rkb_ar_L1` & 0.891 & Calibrated & data history
$`0.929`$ (0.029)\
$`w_c`$ & `au_rkb_wcash` & 0.25 & Calibrated (reference) & —\
$`a_\pi,\dots,a_{cit}`$ & `au_rkb_*` & see text & Derived from
$`\rho_r`$ & —\
$`\rho_{cg}`$ & `au_rho_cg` & 0.975 & Calibrated (ECB-MC) & not
identified\
$`\delta`$ & `au_delta_k` & 0.0134 & Ported & —\
\
$`b^{\mathrm{m}}_0`$ & `au_ecm_pac_mining` & 0.03 & Calibrated & 0.000
(0.002); $`-17.3`$, rejected\
$`b^{\mathrm{m}}_1`$ & `au_ib_m_pac_L1` & 0.197 & Estimated, speed held
& 0.071 (0.072); $`-1.75`$, not distinguished\
$`b^{\mathrm{m}}_3`$ & `au_ib_m_pcom_sr` & 0.315 & Estimated, speed held
& 0.260 (0.097); $`-0.57`$, not distinguished\
$`b^{\mathrm{m}}_4`$ & `au_ib_m_kgap` & 0.0544 & Estimated, speed held &
joint fit 0.094\
$`c_k`$ & `au_km_tgap_c` & $`-3.672`$ & Derived (history mean) & —\
$`\theta_{cf}`$ & `au_ibm_cf_load` & 1.9898 & Ported & —\
$`s_{rent}`$ & `au_s_rent_m` & 0.5 & Ported & —\
unit labour & `au_ibm_leff` & 1 & Imposed & —\

</div>

<div class="minipage">

*Notes:* “Ported” values are the feature reference’s, read from its
frozen parameter record; several carry a different name there and are
classed in the provenance table as ported by value. Native estimates are
each block’s own unconstrained non-linear least-squares fit,
1996Q2–2026Q2, $`T = 121`$; “rejected” means more than 1.96 standard
errors from the carried value. The two estimates for $`\kappa_q`$ and
$`\kappa_k`$ are the data’s free loadings in the target (disclosure 83).
The user-cost entries marked “data history” are least-squares estimates
of equation <a href="#eq:dd_investment_uc" data-reference-type="eqref"
data-reference="eq:dd_investment_uc">[eq:dd_investment_uc]</a> on the
data history of its regressors, 1995Q1–2026Q2, and are not carried.
“Estimated, speed held” coefficients are non-linear least-squares
estimates conditional on the calibrated speed. The target constants
$`c_o`$ and $`c_m`$ are launch normalisations and are omitted. Sources:
`auspac/blocks/business_inv_block_report.txt`,
`mining_block_report.txt`, `financial_block_report.txt`;
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>.

</div>

## Key responses

The class table (`auspac/probes/class_table_report.txt`) scores the sum
of mining and non-mining investment. After a 100 basis point one-quarter
tightening, business investment reaches a trough of about $`-1.34`$ per
cent at quarter 15 in R0, $`-1.18`$ per cent at quarter 12 in MCE and
$`-1.39`$ per cent at quarter 15 in HY, inside the class band of
$`-3.3`$ to $`-0.67`$ per cent in all three. Mining investment carries
no rate term but reads the Australian-dollar commodity price, so a
tightening reaches it only through the appreciation; the rest of the
response is the non-mining host’s: the user cost in the belief component
of its target and in the desired stock that the stock term compares with
actual capital, the rate gap in its belief expectation, and the demand
leg as final demand falls. The stock term also shapes the recovery: as
investment falls the stock falls short of the desired stock, and the
target then lifts investment back.

The long-rate channel is large. A 100 basis point term-premium shock,
which moves the ten-year yield directly, lowers business investment by
about $`1.66`$ per cent at quarter 17 in R0, $`1.46`$ per cent at
quarter 14 in MCE and $`1.64`$ per cent at quarter 17 in HY. There is no
class band, but the response is between about 1.7 and 3.5 times the
comparator models’ $`-0.47`$ to $`-0.86`$ per cent per point
(disclosure 83); the stock answers the real user cost through the stock
term, whose loading is held at its calibrated value rather than tuned
toward the comparators. For the same reason a one percentage point rise
in believed trend inflation, which lowers the real user cost through the
Fisher term, raises business investment by about $`3.0`$ per cent in R0
and $`2.8`$ to $`2.9`$ per cent in MCE and HY (no band).

A permanent ten per cent rise in commodity prices raises business
investment by a peak of about $`+2.42`$ per cent in R0, $`+2.43`$ per
cent in MCE and $`+2.66`$ per cent in HY, inside the class band of
$`0.37`$ to $`3`$ per cent in every regime, with a first lobe of about
$`+0.6`$ to $`+0.7`$ per cent within three quarters. The peak, reached
after eight to nine years, is the mining target’s commodity elasticity
working through a slow error correction and the capital-stock term, so
the response builds for most of a decade rather than arriving with the
price. A ten per cent appreciation lowers business investment by about
$`1.3`$ per cent at quarter 4 in all three regimes, inside the class
band.

A permanent one per cent rise in world demand lowers business
investment, by about $`0.14`$ per cent in R0 and $`0.10`$ per cent in
MCE and HY, against a class band of $`+0.165`$ to $`+0.55`$ per cent:
the response is outside the band and of the opposite sign. It is a
consequence of the model’s external closure. World demand is a demand
shock that does not raise domestic capacity, and the trade term of the
equilibrium real exchange rate appreciates with world demand net of home
supply (by about 0.59 per cent; the real exchange rate itself
appreciates by about 0.57 per cent at its largest in each regime), which
lowers the Australian-dollar commodity price that mining investment
reads (disclosure 12). After a temporary rise in government consumption
of one per cent of GDP business investment first rises, by about $`0.6`$
per cent in the first quarter in every regime; in R0 and HY its largest
move is the later fall (about $`-0.9`$ to $`-1.0`$ per cent around
quarter 22), outside the class band of $`+0.58`$ to $`+1.32`$ per cent,
which scores the early lobe, while in MCE the early rise is the largest
move ($`+0.70`$ per cent), inside it.

## Disclosed limitations

#### PAC consistency.

In the PAC form a component forecast in levels and the error correction
on the full target can pull in the same direction on the same shock. The
non-mining host avoids this: its error correction closes on the
composite target the expectation forecasts
(equation <a href="#eq:dd_investment_target" data-reference-type="eqref"
data-reference="eq:dd_investment_target">[eq:dd_investment_target]</a>),
and the belief component is of kind `dl`. The composite fits as well as
a target that reads the user-cost gap directly and keeps the
forward-regime walls passing, which an unsmoothed output gap in the
target did not (disclosure 34). One part of the target has no
expectation component of its own: the stock term, which only the error
correction carries; the capital scale is part of the trend, whose growth
the trend component forecasts from its own lag. And the belief
component’s loadings are minted on a companion whose output-gap state
follows the demand-growth law, although the belief state and its
expectation read the level market gap.

#### Standing gaps on the no-shock path.

On the R0 no-shock path the user-cost gap does not close: it stands at
about $`+0.086`$ after a hundred years, because the equation’s residual
is held at its launch value while the relative price of capital goods
converges on its own price law after the launch, and the small
difference is multiplied about nine times by the equation’s persistence
(disclosure 106). The expectation reads the user-cost gap and the belief
state against their no-shock-path values
(equation <a href="#eq:dd_investment_pvh" data-reference-type="eqref"
data-reference="eq:dd_investment_pvh">[eq:dd_investment_pvh]</a>), so it
does not forecast a return to zero that does not happen; with that read
non-mining investment stands about 0.14 per cent above its target after
a hundred years (disclosure 107). Mining investment stands about 14 per
cent below its target at the same horizon, because the capital-gap
constant $`c_k`$ is the history mean of target less capital, taken over
the mining boom, above the balanced path’s investment-to-capital ratio;
the constant sets mining’s share of investment on the balanced path, and
on the capital law’s own ratio it moved several class responses, so it
is kept and the standing gap disclosed (disclosure 105). Scenarios
publish deviations from the no-shock path, so these levels do not enter
them.

#### Long-run composition of capital.

After a permanent home-only rise in population, participation, hours or
efficiency, total business investment scales one for one but the
non-mining capital stock settles at about 0.90 to 0.93 of its
proportional rise at 200 quarters, in all three regimes
(`auspac/probes/lr_neutrality_report.txt`); when world demand rises with
home supply it reaches about 0.97 to 0.99. These are known long-run
rows, disclosed and pinned open (disclosure 83); removing the stock term
and the capital scale from the target one at a time attributes the
shortfall to the two together.

#### Speeds and slow modes.

No error-correction speed in this area is identified on Australian data
in the form the model carries (disclosure 30 and the tests above).
Capital decays slowly after transitory shocks, with a half-life of about
thirty quarters (disclosure 13), and the inflation-target shocks’
capital rows converge slowly at the published horizon (disclosure 10).
The policy rule has no neutral-rate term, and the equilibrium real
exchange rate closes permanent commodity and world-demand shifts but not
permanent shifts of public or private demand, after which a small gap
stands (disclosure 98).

#### Forward regimes.

In MCE and HY an announced rate rise lowers business investment before
it arrives (about $`-2.1`$ per cent by quarter 16 for a rise announced
for quarter 20, MCE), because the user cost reads the forward ten-year
yield (disclosure 21). The MCE expectation is the hand-rolled $`m{=}1`$
recursion on the live target rather than Dynare’s native order-$`m`$
form; on the monetary response the two forms’ expectation terms differ
by up to $`6.3\times10^{-5}`$ a quarter in business investment and
$`6.2\times10^{-6}`$ in mining (disclosure 9). The forward equations of
both investment hosts carry a growth-neutrality term on the trend their
backward equations’ own terms read (disclosure 100).

#### Episodes.

Replicated from the record’s estimates with the outturns of the drivers
imposed, the model reproduces the 2012 mining-investment unwind in
direction and size (a root-mean-square error of 22.5 per cent against 54
per cent for no change), but under-predicts the 2003–13
mining-investment surge by 62 per cent even with commodity prices
imposed, and without them it has mining investment falling. These are
in-sample replications, not forecasts
(Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>). These replications use a mining host
without the stock adjustment, the Australian-dollar commodity price or
the calibrated speed described above, and the evidence does not say
whether the shortfall lies in the target’s commodity elasticity, in the
speed, or in a channel the block does not carry.

## Relation to the feature reference

The dd block keeps the reference’s economics of non-mining investment: a
CES capital-demand target with the same elasticity, the reference’s
target persistence, the momentum lags it imported from FR-BDF, and the
Tobin’s-$`q`$ gap with its derived user-cost loading. It changes the
form. The target is a composite of a trend in effective labour and the
capital part of market potential (kind `dd`) and a belief component
(kind `dl`) that reads the level market output gap, with Dynare’s minted
expectation in place of the reference’s growth-neutral PAC gain. The
Tobin’s-$`q`$ gap enters the target as a stock term rather than the host
as a pull, and the demand leg is FR-BDF 2026’s final-demand form in
place of the reference’s change of the demand gap. The user cost keeps
the Jorgenson structure (Fisher term, relative-price level, smoothed
capital gain, tax wedge) and the reference’s cash-rate and long-rate
weights, but replaces the cost-of-capital chain and its leverage spreads
with one funding-rate leg whose long-run gain is imposed at one, and
carries the capital-gain smoother at ECB-MC’s 0.975 rather than the
reference’s 0.85. The mining host keeps the reference’s quasi-rent
target, its zero rate elasticity and its commodity-price laws; it reads
the commodity price in Australian dollars, adds a stock-adjustment term,
applies its growth-neutrality correction to the labour trend alone and
holds its speed at a calibrated $`0.03`$ against the reference’s
$`0.1269`$, and is described here rather than with supply and the open
economy. The reference’s version of this section, with its estimation
history and the rejected PAC restriction, is in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>.

# Labour Market and Wages

The labour block of the model of record has two behavioural cores and an
accounting shell around them. Firms choose total hours, their actual
margin: market total hours is a polynomial adjustment cost (PAC) host
that error-corrects towards a desired level built from trend market
hours and a cyclical labour requirement, hours per worker follow the
output gap, and market heads are the residual, total hours divided by
hours per worker. Employment in the non-market, mining and agricultural
industries follows those industries’ output. The nominal wage is set by
a backward-looking Phillips curve in the slack form of ECB-MC , anchored
to the inflation-target path and trend productivity. The model has one
Phillips curve: the real wage is pinned on the price side, where the
market value-added price is a markup over trend unit labour cost
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), so the wage equation carries no
real-wage correction of its own. The shell turns employment into
unemployment through an exact labour-accounting identity against the
NAIRU and a cyclical participation margin, so the unemployment gap that
drives wages and the policy rule is the residual of the employment
block, as in FR-BDF . Trend labour supply, the NAIRU path and potential
output belong to the supply block
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>); this section takes them as given.
The employment block compiles to ten equations and the wage block to
four; the unemployment identities sit in the supply block. Every
equation is listed in Dynare form in
Appendix <a href="#app:equations" data-reference-type="ref"
data-reference="app:equations">14</a>, and every parameter with its
provenance class in
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>.

<div id="tab:dd_labour_notation">

| Symbol | Model name | Description (unit class) |
|:---|:---|:---|
| $`L^{mkt}_t`$ | `AU_L_MKT` | market total hours, the PAC host (market heads $`\times`$ hours per worker $`\times`$ relative hours) |
| $`N^{mkt}_t`$ | `AU_N_MKT` | market employment in heads, the residual $`L^{mkt}_t / e^{h^{tr}_t + h_t + h^{rel}_t}`$ (persons) |
| $`h^{rel}_t`$ | `AU_HMKT_REL_L` | market hours per worker relative to all industries (log; exogenous, Labour Account) |
| $`h_t`$, $`h^{tr}_t`$ | `AU_H_GAP`, `AU_HRS_TR_L` | hours per worker: cyclical gap (fraction) and trend (log) |
| $`n^{*}_t`$ | `AU_L_TARGET` | composite target for market hours (log) |
| $`n^{O}_t`$ | `AU_L_O` | trend component of the target, trend market hours (log) |
| $`\hat{n}_t`$ | `AU_L_HAT` | cyclical component of the target, the “hat” (log deviation) |
| $`L_t`$, $`\mathit{yph}_t`$ | `AU_L_TOT`, `AU_YPH_L` | total hours worked, all industries, and log GDP per hour |
| $`\bar{n}_t`$, $`\bar{n}^{mkt}_t`$ | `AU_NSTAR_(MKT_)L` | trend employment, total and market (log) |
| $`n^{lev}_t`$ | `AU_N_LEVEL` | cyclical employment, $`\ln N_t - \bar{n}_t`$ (fraction) |
| $`\hat{y}_t`$ | `AU_Y_GAP` | aggregate output gap (fraction) |
| $`\hat{y}^{\mathrm{nm},dem}_t`$ | `AU_YHAT_NM_DEM` | non-mining demand gap, a GDP-share contribution (fraction) |
| $`\mathit{rw}_t`$ | `AU_RW_L` | real wage measure: the price target less the market value-added price, minus the markup gap (log deviation) |
| $`d^{pop}_t`$ | `AU_DPOP_BAR` | perceived population-growth deviation |
| $`\tilde{u}_t`$, $`u_t`$ | `AU_U_GAP`, `AU_U` | unemployment gap and rate (percentage points) |
| $`\bar{u}_t`$ | `AU_UBAR_EFF` | effective NAIRU (per cent) |
| $`\hat{l}_t`$ | `AU_LFP_GAP` | cyclical participation gap (fraction) |
| $`W_t`$ | `AU_W` | compensation per employee (level; COE over employees and incorporated owner-managers) |
| $`\pi^{ss}+\pi^{tar}_t`$ | `au_pi_ss`, `AU_PITAR_DEV` | inflation-target path (per cent per quarter) |
| $`\mathit{prod}_t`$ | `AU_PROD_LAB` | trend labour productivity (log) |

Labour block notation

</div>

## Market Employment

#### The target.

The host’s target is the sum of a trending component and a cyclical one,
``` math
\begin{equation}
n^{*}_t = n^{O}_t + \omega\,\hat{n}_t, \qquad
n^{O}_t = c_n + s_n\,\bigl(\bar{n}^{mkt}_{t-1} + h^{tr}_{t-1} + h^{rel}_{t-1}\bigr) + \varepsilon^{O}_t ,
\label{eq:dd_labour_target}
\end{equation}
```
with $`\omega`$ (`au_l_hat_w`) $`= 1`$ by construction. The trend
component $`n^{O}`$ scales one-for-one with trend market hours
(`AU_LSTAR_MKT_L`), trend market employment times trend and relative
hours per worker, read at a lag so that the block stays recursive
against the demand side: the elasticity $`s_n`$ (`au_hrs_scale`) is
imposed at 1, as every other trend target in the model is. Trend hours
per worker are trend labour supply in hours less trend labour supply in
persons. Trend market employment is trend employment net of the three
industries whose employment is modelled separately below,
$`\bar{n}^{mkt}_t = \ln\!\bigl(e^{\bar{n}_t} - N^{\mathrm{m}}_t - N^{\mathrm{nmk}}_t - N^{\mathrm{ag}}_t\bigr)`$,
and trend employment is labour supply at the NAIRU,
$`\bar{n}_t = \ell^{s}_t + \ln(1-\bar{u}_t/100)`$
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). The constant $`c_n`$ is a
normalisation re-computed at each vintage.

The cyclical component is an autoregressive labour-demand state. Its
live law in the joint model is
``` math
\begin{equation}
\hat{n}_t = \rho_n\,\hat{n}_{t-1}
  + \frac{\hat{y}^{\mathrm{nm},dem}_{t} - \rho_n\,\hat{y}^{\mathrm{nm},dem}_{t-1}}{w^{QN}_\mathrm{nm}}
  + a_{rw}\,\mathit{rw}_{t-1}
  + a_{pop}\,d^{pop}_{t-1} + \varepsilon^{\hat{n}}_t ,
\label{eq:dd_labour_hat}
\end{equation}
```
so desired hours move one for one with the market sector’s output gap in
the quarter it opens. The gap is the non-mining demand gap, a
contribution in GDP-share units, divided by the market sector’s
value-added weight $`w^{QN}_\mathrm{nm}`$ (`au_w_qn_nm` $`= 0.583`$,
Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>), so the hours target reads the
output of the sector whose hours it governs rather than the aggregate
gap, which also carries the government output whose hiring the
non-market leaf already counts. Reading the gap in the current quarter
matters for the timing of the monetary response: a target that smoothed
a lagged gap would put desired hours several quarters behind output
(disclosure 46). The hours target carries the full cyclical labour
requirement; the split between hours per worker and heads is made by the
hours-per-worker law below. The real-wage leg $`a_{rw}`$ (`au_n_rw`) is
carried at zero. With the market value-added price a markup over trend
unit labour cost
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>) $`\mathit{rw}`$ is minus the
markup gap, so a non-zero leg would hire into a cost push; a relative
factor-price leg, the wage against marginal cost, makes unemployment
fall after a tightening, and is not carried either. The population leg
carries perceived population growth, itself an AR(1) with persistence
`au_l_dpop_rho` $`= 0.5579`$ ported from the reference’s demeaned
estimate; on history the state is measured by actual rather than trend
population growth, an inherited substitution the block report discloses.

The expectation terms are not formed on
equation <a href="#eq:dd_labour_hat" data-reference-type="eqref"
data-reference="eq:dd_labour_hat">[eq:dd_labour_hat]</a>. The block’s
belief VAR (`var_model esat_l`,
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>) carries a companion law,
$`\hat{n}_t = \rho_n\hat{n}_{t-1} + a_y\,\kappa_{u}\,\tilde{u}_{t-1}/100 + a_{pop}\,d^{pop}_{t-1}`$,
with $`\rho_n + a_y = 1`$ exactly. A VAR equation may read only that
VAR’s members, and the output gap is not one, so the companion’s forcing
is the unemployment gap mapped into an output gap by an Okun projection
$`\kappa_u`$ estimated on history (excluding 2020–21). Because the live
target reads the market sector’s gap, that projection is divided by the
market sector’s value-added weight, so the companion’s target moves as
far as the target the error correction closes on. The loadings minted on
the companion are then applied to the live economy: in the hat’s
expectation term the loading on the belief VAR’s non-mining gap state is
applied to the market sector’s demand gap,
$`\hat{y}^{\mathrm{nm},dem}_{t-1}/w^{QN}_\mathrm{nm}`$, measured from
its no-shock path, the driver the live target reads (disclosure 103).
The term is zero on the no-shock path by construction.

#### The host.

Market hours follow
``` math
\begin{equation}
\begin{aligned}
\Delta\ln L^{mkt}_t = {} & b_0\bigl(n^{*}_{t-1} - \ln L^{mkt}_{t-1}\bigr)
  + b_1\,\Delta\ln L^{mkt}_{t-1} + b_2\,\Delta\ln L^{mkt}_{t-2} + b_3\,\Delta\ln L^{mkt}_{t-3} \\
& + \mathcal{PV}^{O}_t + \gamma^{GN}\,\Delta n^{O}_{t-1} + \omega\,\mathcal{PV}^{\hat{n}}_t
  + b_y\,\hat{y}^{\mathrm{nm},dem}_t + b_q\,\Delta\hat{y}^{\mathrm{nm},dem}_t + \varepsilon^{L}_t ,
\end{aligned}
\label{eq:dd_labour_host}
\end{equation}
```
where $`\Delta\hat{y}^{\mathrm{nm},dem}_t`$ is the change of the
non-mining demand gap, so the short-run growth leg reads the market
sector’s cyclical output rather than its output growth, which on a
permanent efficiency gain would take supply-driven growth for a labour
requirement, and $`\gamma^{GN}`$ is the minted growth-neutrality
correction. Hours per worker follow
$`h_t = \rho_h h_{t-1} + a_h\,\hat{y}_t - \lambda_h(h_{t-1} - h^{*}_{t-1})`$,
where $`h^{*}`$ is the trend-hours deviation, an AR(1) with persistence
0.9, and market heads are the identity residual
$`N^{mkt}_t = L^{mkt}_t / e^{h^{tr}_t + h_t + h^{rel}_t}`$, so hours per
worker move first and heads follow on every class shock, and GDP per
hour is procyclical on impact (disclosure 2). The history of market
hours is the ABS Labour Account’s hours actually worked in the market
industries (all industries less agriculture, mining, public
administration, education and health; 6150.0.55.003): $`h^{rel}_t`$, the
log ratio of market to all-industry hours per worker, averages
$`+0.027`$ and is $`+0.035`$ at launch (part-time growth in health and
education lowers the all-industry average); it also enters trend market
hours, so it cancels in the target distance, and it is held at its
launch value forward. The error correction acts on the full target. The
two expectation terms (`pe_l_o`, `pe_l_hat`) are, in regime R0, fixed
linear combinations $`h'z_{t-1}`$ of the lagged belief-VAR states with
loadings minted by Dynare’s PAC machinery
(Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>) at the block’s discount factor 0.98.
The trend component is of kind *dd*: agents forecast the growth of
$`n^{O}`$. The cyclical component is of kind *dl*: agents forecast the
*changes* of the hat, not its level, so the expectation term does not
pull in the same direction as the error correction on a level the latter
already closes. The deep lags $`b_2, b_3`$ enter as separate regressors
on declared lag states; a third lag state `AU_DLN_L3` is carried but
read by nothing, as in the reference.

In the MCE regime the two belief terms are replaced by the m=1 forward
recursion on the live target,
$`\mathcal{PV}_t = (1-b_0)\,0.98\,\mathcal{PV}_{t+1} + b_0\,\Delta n^{*}_t`$
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>), and the hat’s live leg reads the
market output gap as a deviation from the regime’s own no-shock path.
The growth-neutrality term is not carried there. The other spending
hosts’ forward equations carry one, but on the hours host it would read
the cyclical movement of non-market employment, which trend market hours
net off, as trend growth, and it deepens the fall in unemployment after
a government-spending shock (disclosure 100). The hybrid regime makes
only financial markets forward-looking and keeps the employment host’s
belief expectation.

#### Provenance.

Table <a href="#tab:dd_labour_coef" data-reference-type="ref"
data-reference="tab:dd_labour_coef">7</a> lists the coefficients that
matter. The two deep lags are the reference’s, the reference’s
contemporaneous gap loading is carried to the non-mining demand gap by
its value-added weight, and the target’s autoregression and companion
gap loading are the reference’s values. No error-correction speed of the
hours host is identified on Australian data in this form: the hours data
reject the reference’s speed, and the host’s own speed is calibrated
inside the 95 per cent interval of the hours fit’s estimate (below). The
momentum lag is calibrated at 0.40 (disclosure 35), and the growth leg
is calibrated at 0.231. Conditional on the calibrated speed, the hours
data give the lag 0.445 ($`t = 3.74`$) and the growth leg 0.327
($`t = 1.96`$), excluding 2020–21. The hours-per-worker slope is
calibrated at the Australian point estimate, excluding 2020–21
($`t = 1.93`$), just short of the adoption threshold; the reference’s
hand-calibrated 0.50 is rejected by the same data. The mechanical
classifier behind
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a> leaves some carried speeds
unclassified; the classes in the table are the block reports’.

<div id="tab:dd_labour_coef">

| Coefficient | Model name | Value | Provenance and evidence |
|:---|:---|---:|:---|
| $`b_0`$ | `au_ecm_pac_l` | 0.30 | CALIBRATED inside the native 95 per cent interval; native 0.157 (s.e. 0.102); the reference’s 0.5034 rejected, $`t = -3.39`$ |
| $`b_1`$ | `au_l_pac_L1` | 0.40 | CALIBRATED (a lag of 0.798 makes the host oscillate); native 0.308, $`t = 2.46`$ |
| $`b_2`$ | `au_l_pac_L2` | $`-0.0048`$ | PORTED |
| $`b_3`$ | `au_l_pac_L3` | $`0.0201`$ | PORTED |
| $`b_y`$ | `au_l_ygap_sr` | $`-0.0396`$ | PORTED, divided by the non-mining value-added weight |
| $`b_q`$ | `au_l_dy` | 0.231 | CALIBRATED, on the change of the non-mining demand gap; 0.327 ($`t = 1.96`$) conditional on $`b_0`$ |
| $`\rho_n`$ | `au_l_hat_rho` | 0.743 | PORTED (companion own lag) |
| $`a_y`$ | `au_l_hat_y` | 0.257 | PORTED (the belief companion’s gap loading; the live law reads the gap with unit long-run weight) |
| $`a_h`$ | `au_alpha_h_y` | 0.091 | CALIBRATED at the point estimate on hours per worker ex-2020–21, $`t = 1.93`$ (the reference’s 0.50 rejected) |
| $`\rho_h`$ | `au_rho_h` | 0.823 | ESTIMATED (own lag 0.7228, $`t = 11.93`$, plus the ported $`\lambda_h = 0.1`$) |
| $`a_{rw}`$ | `au_n_rw` | 0 | IMPOSED (the real-wage leg is off) |
| $`a_{pop}`$ | `au_l_hat_pop` | 1 | PORTED (unit loading) |
| $`s_n`$ | `au_hrs_scale` | 1 | IMPOSED (unit trend elasticity; free estimate 0.977) |
| $`\omega`$ | `au_l_hat_w` | 1 | IMPOSED (component weight) |

Market employment: coefficients and provenance

</div>

<div class="minipage">

*Note:* host sample 1996Q2–2026Q2 ($`T = 121`$), target and companion
1995Q1–2026Q2. “Native” is the block’s unconstrained NLS fit on the full
host sample; the $`t`$ of a rejected value is against that value, not
against zero (`employment_block_report.txt`, ANCHOR TEST lines). The
conditional fit holds $`b_0`$ at 0.30 and excludes 2020Q1–2021Q4 with
one free dummy per quarter.

</div>

#### The error-correction speed.

The speed ported from the reference is the coefficient the Australian
data dispute most clearly. The reference’s speed was estimated for
non-mining employment, almost all of employment, while the model’s host
is market total hours, about two-thirds of it. On market total hours the
block’s own unconstrained fit puts the speed at 0.157 with a standard
error of 0.102, and the anchor test rejects the reference’s 0.5034
($`t = -3.39`$). The speed is CALIBRATED at 0.30, inside the 95 per cent
interval of that estimate (disclosures 30 and 68). At the reference’s
speed the model converges, but MCE unemployment after a 10 per cent
appreciation is about three times the comparator; at 0.30, with the
expectation weights re-minted, no unemployment response changes sign.
Reading a lower speed without re-minting the weights turns R0’s monetary
unemployment response negative, and such a read is void because the
weights are a function of the speed. With a momentum lag of 0.798 the
host’s own dynamics have a complex root pair of modulus 0.89, and
unemployment oscillates after every shock; at the calibrated lag of 0.40
and speed of 0.30 the pair has modulus 0.66 and a period of about 13
quarters (disclosure 31), so a response can overshoot once. Two
alternatives were tested and not adopted: a zero lag shrank every
unemployment response two- to threefold, and the hours fit’s own set,
with its very slow speed, let the host accumulate its level terms, so
that unemployment fell after a tightening (disclosure 35).

#### The launch add-factor.

In the forecasting mode the baseline gives the trend component a launch
add-factor: the launch distance $`D_n = n^{*} - \ln L^{mkt}`$ in the
launch quarter is offset on the target’s residual and decays at 0.9 per
quarter, so the host starts at its target and the first-year
unemployment path is driven by the forecast rather than by closing
$`D_n`$ at the host’s speed. The no-shock projection nevertheless
carries a launch swing in the unemployment gap, which an exact
term-by-term trace at five historical launches attributes to the host’s
momentum term, which carries the launch quarter’s observed growth of
hours forward at the lag coefficient; the add-factor is an order of
magnitude smaller, and the hat’s kind *dl* halves the swing (disclosures
6 and 36). Scenarios publish deviations from the no-shock path, so the
swing does not enter them.

## Other Employment, Unemployment, Participation and the NAIRU

#### Employment outside the market host.

Total employment is the sum of four industries,
$`N_t = N^{mkt}_t + N^{\mathrm{nmk}}_t + N^{\mathrm{m}}_t + N^{\mathrm{ag}}_t`$,
and each of the three non-host industries holds its launch share of
trend employment scaled by an output-driven leaf:
``` math
\begin{equation}
N^{j}_t = s^{n}_{j}\,\exp\!\Bigl(\tfrac14\textstyle\sum_{i=0}^{3}\bar{n}_{t-i} + \ell^{j}_t\Bigr), \qquad
\ell^{\mathrm{nmk}}_t = \eta_{\mathrm{nmk}}\,x^{\mathrm{nmk}}_t + (1-\eta_{\mathrm{nmk}})\bigl(\bar{x}^{\mathrm{nmk}}_{t-1} - \bar{x}^{ref}_{t-1}\bigr) + \mathit{adj}^{\mathrm{nmk}}_t ,
\label{eq:dd_labour_leaves}
\end{equation}
```
where
$`x^{\mathrm{nmk}}_t = \ln Q^{\mathrm{nmk}}_t - els_t - \varsigma^{\mathrm{nmk}}_t`$
is non-market output per unit of effective labour supply $`els_t`$, net
of a non-market adjustment state $`\varsigma^{\mathrm{nmk}}`$
(`AU_NMKS`), and
$`\bar{x}^{\mathrm{nmk}}_t = \rho_{gn}\bar{x}^{\mathrm{nmk}}_{t-1} + (1-\rho_{gn})x^{\mathrm{nmk}}_t`$
(`AU_NMK_XS`) its smoothed value, read as a deviation from its reference
path $`\bar{x}^{ref}`$ so that the term is zero on history and on the
baseline. Heads follow a four-quarter average of trend employment, so a
step in the trend labour input reaches them over a year rather than
moving about a third of all heads at once. The short-run elasticity
$`\eta_{\mathrm{nmk}}`$ is the reference’s; the smoothed term carries
the rest of a unit long-run elasticity, so non-market heads end up
moving one for one with non-market output per unit of labour
(single-equation evidence on the heads’ history puts the elasticity near
one at five years). The smoothing $`\rho_{gn}`$ (`au_gn_rho` $`= 0.95`$)
is estimated on a grid with the long-run elasticity imposed. The mining
leaf reads mining output and mining investment relative to the mining
capital stock, the agricultural leaf agricultural output. The shares
(`au_share_n_nmk` 0.307, `au_share_n_m` 0.015, `au_share_n_ag` 0.029)
are re-computed at each vintage; the short-run output elasticities
(`au_n_q_nmk` 0.2538, `au_n_q_m` 0.2414, `au_n_q_ag` 0.25) and the
mining investment loading (`au_a3_nem` 0.1762) are ported. Government
employment therefore follows non-market output, which follows government
demand: a government-consumption shock hires public-sector staff in the
quarter it lands. That channel carries a large part of the model’s
fiscal unemployment impact and has no counterpart in the comparator
models’ government shocks (disclosure 15).

#### Unemployment.

The unemployment gap is the exact labour-accounting identity
``` math
\begin{equation}
\tilde{u}_t = 100\,\Bigl(1-\frac{\bar{u}_t}{100}\Bigr)\Bigl(1 - \exp\bigl(n^{lev}_t - \phi_{lfp}\,\hat{l}_t\bigr)\Bigr)
  + \varepsilon^{\tilde u}_t ,
\qquad u_t = \bar{u}_t + \tilde{u}_t ,
\label{eq:dd_labour_ugap}
\end{equation}
```
which to first order is FR-BDF’s
$`\tilde{u} \approx -n^{lev} + \phi_{lfp}\hat{l}`$ in percentage points.
The discouraged-worker term lets part of a fall in employment leave the
labour force rather than enter unemployment: the participation gap
follows
$`\hat{l}_t = \rho_{l}\,\hat{l}_{t-1} + \alpha_{l,u}\,\tilde{u}_{t-1}/100 + \varepsilon^{l}_t`$,
with the percent-to-fraction bridge written in the equation, and
$`\phi_{lfp}`$ (`au_phi_lfp`) $`= 0.5`$, $`\rho_l`$ (`au_rho_lfp`)
$`= 0.85`$ and $`\alpha_{l,u}`$ (`au_alpha_lfp_u`) $`= -0.15`$ all
ported. Because the participation law reads the lagged gap, the
participation margin does not move in the impact quarter of a shock. The
unemployment gap, not the rate, is what the rest of the model reads: the
wage Phillips curve, the policy rule
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>), household transfers,
the price host’s cyclical target state and the belief expectations.

#### The NAIRU, participation and hours trends.

The effective NAIRU is an exogenous path plus a persistent deviation,
$`\bar{u}_t = \bar{u}^{x}_t + u^{*,gap}_t`$ with
$`u^{*,gap}_t = \rho_{u^*} u^{*,gap}_{t-1} + \varepsilon^{u^*}_t`$ and
`au_rho_ustar` $`= 0.97`$ ported; a reported NAIRU adds the deviation to
the steady-state value `au_u_star_ss` $`= 4.5`$ per cent . The trend
levels of labour supply that enter $`\bar{n}_t`$ are exogenous paths of
the supply block. The model also carries the reference’s trend
participation and trend hours deviations (persistences 0.97 and 0.9);
the second is the $`h^{*}`$ that the hours-per-worker equation of the
market employment subsection reverts to. The trend market employment the
market potential reads
(Section <a href="#sec:dd_supply_sectors" data-reference-type="ref"
data-reference="sec:dd_supply_sectors">4.4</a>) is the same object as
the one in the hours target, so labour that the other sectors take
lowers market potential and the market hours target together.

## Wages

#### The wage Phillips curve.

The wage block is not a PAC host. The reference’s wage equation is a
backward Phillips curve with no forward expectation and no
growth-neutrality term, and the model keeps that architecture: a PAC
encoding of it diverges the perfect-foresight seed at the reference’s
lag, and the price block’s anchor netting needs this block’s indexation
to the inflation-target path. Nominal wage growth is
``` math
\begin{equation}
\begin{aligned}
\Delta\ln W_t = {} & \lambda_w\,\Delta\ln W_{t-1} + \gamma_w\,\frac{\pi^{C}_{t-1}}{100} + (1-\lambda_w-\gamma_w)\,\frac{\pi^{ss}+\pi^{tar}_t}{100} + (1-\lambda_w)\,\Delta\mathit{prod}_t
  - \frac{\kappa_w(1-\beta_w)}{100}\cdot\frac{\tilde{u}_{t-1}}{100} \\
& + \kappa_{ms}\Bigl(\Delta\ln I^{B,\mathrm{m}}_t - \frac{g_{km}}{100} - \Delta k^{\mathrm{m}}_t\Bigr) + \varepsilon^{w}_t ,
\end{aligned}
\label{eq:dd_labour_wage}
\end{equation}
```
``` math
\begin{equation}
\mathit{rw}_t = \underbrace{c_0 + \ln W_t - \mathit{prod}_t - \kappa^{d}_{t-1}}_{\text{price target } p^{O}_t} - \ln P^{Q,\mathrm{nm}}_t .
\label{eq:dd_labour_rw}
\end{equation}
```
The anchor leg reads the inflation-target path, not perceived trend
inflation $`\bar{\pi}_t`$: a shock to the belief has no cost behind it,
so it does not move wages, while a change in the target reaches wages at
once. The history does not choose between the two readings, and survey
measures of inflation expectations fit no better. In the Dynare text the
slack enters as $`\kappa_w\,\texttt{AU\_PV\_U}/100`$ with
$`\texttt{AU\_PV\_U} = (1-\beta_w)\,\tilde{u}_{t-1}/100`$; both bridges
are visible, since the left-hand side is a fraction and the gap is in
percentage points. Here $`\pi^{C}_{t-1} = 100\,\Delta\ln P^{C}_{t-1}`$
is last quarter’s consumer-price inflation (the CPI, ABS 6401). The
price weights $`\lambda_w`$, $`\gamma_w`$ and $`1-\lambda_w-\gamma_w`$
sum to one and the weight on trend productivity is $`1-\lambda_w`$
(dynamic homogeneity). The indexation leg is ECB-BASE’s
($`\delta = 0.14`$ on consumer prices) and FR-BDF 2026’s
($`\beta_1 = 0.25`$ on lagged consumption-price inflation); the
reference, where the CPI weight is estimated at its zero bound, had
none. The real-wage
measure <a href="#eq:dd_labour_rw" data-reference-type="eqref"
data-reference="eq:dd_labour_rw">[eq:dd_labour_rw]</a> is the price
host’s target, trend unit labour cost plus the mean markup $`c_0`$ with
capital deepening $`\kappa^{d}`$ netted
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), less the non-mining value-added
price $`P^{Q,\mathrm{nm}}`$: it is minus the markup gap, and with
compensation per employee over output per person employed it is the log
of the adjusted wage share, as in ECB-BASE, measured from its mean. The
wage’s history is compensation of employees over the number of people it
pays (the national-accounts employee share of employed persons, by
sector, from the Labour Force Survey, which rises from about 0.85 to
0.92 over the sample); per employed person it would carry a
compositional drift of about $`-0.07`$ as self-employment declined, and
the adjusted share trends far less than the unadjusted one ($`+4`$
against $`+12`$ percentage points over 1995–2026, half-life 8 against 26
quarters).

The wage equation carries no real-wage correction: its error corrections
on the change and on the level of the real wage are removed
(`au_w_rw_gap` $`= 0`$, `au_ecm_pac_w` $`= 0`$). The model has one
Phillips curve, this one, and the other side of the wage–price system is
a markup: the one real-wage relation is enforced once, on the price
side, where the market value-added price error-corrects to a markup over
trend unit labour cost, as in FR-BDF and EMMA. The data do support a
wage-side correction, and the price-side relation is not cointegrated on
Australian data; the form is imposed and disclosed (disclosure 60). The
mining-investment spill-over reads mining investment growth relative to
the growth of the mining capital stock, de-drifted so that it adds
nothing to steady-state wage growth. The wage-inflation gap net of trend
productivity,
$`100(\Delta\ln W_t - \Delta\mathit{prod}_t) - (\pi^{ss} + \pi^{tar}_t)`$,
measured against the same target path, is what the price block reads
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>).

#### The slack form.

The slack term is ECB-MC’s: a current, lagged unemployment gap rather
than a belief-discounted present value of expected gaps. The reference’s
wage curve applies $`\kappa_w`$ to the belief VAR’s present value of the
unemployment gap. Carried into this model, that present value would load
the policy rate directly, so wage inflation would fall on a rate shock
before unemployment had moved. ECB-MC’s slack form removes that channel,
and all three regimes carry the same wage equation, backward-looking in
each. The form writes the present value’s current term only,
$`(1-\beta_w)\tilde{u}_{t-1}`$, with the reference’s wage discount
$`\beta_w = 0.98`$, and re-expresses the reference’s slope on that
regressor: the reference’s present value loads the current gap at
0.0633, against 0.02, the weight $`1-\beta_w`$, here, so `au_w_kappa`
$`= 917.03`$ is the reference’s coefficient times $`0.0633/0.02`$. The
direct slope $`\kappa_w(1-\beta_w)/100 \approx 0.183`$ per cent per
quarter of wage growth per percentage point of the unemployment gap
therefore reproduces the reference’s own wage response to unemployment.
It is derived, not fitted. Estimated in the simulated form, with the
other coefficients held, on 1995Q1–2026Q2 excluding 2020Q1–2021Q4, the
slope is 0.219 per cent ($`t = 1.96`$), just short of the adoption
threshold and 0.32 standard errors above the derived value; twelve
variants of the fit give 0.12 to 0.37 and none rejects it (disclosure
91).

#### Provenance.

The own lag $`\lambda_w`$ (`au_w_pac_L1`) $`= 0.14`$ is CALIBRATED at
ECB-BASE’s value. Estimated on Australian data by OLS in the equation’s
own form under dynamic homogeneity on 1995Q1–2026Q2 excluding
2020Q1–2021Q4 (one free dummy per quarter; $`T = 118`$), it is 0.032
($`t = 0.38`$), short of the adoption threshold ($`|t| \geq 1.96`$), and
it rejects the reference’s 0.498 ($`t = -5.56`$); on the full sample it
is 0.388 ($`t = 4.67`$), so the pandemic quarters dominate any estimate
that includes them. The indexation weight $`\gamma_w`$ (`au_w_index`) is
estimated in the same frame with $`\lambda_w`$ held, at 0.233
($`t = 1.90`$); by the rule fixed before the estimate it is CALIBRATED
at ECB-BASE’s 0.14, which the estimate does not reject. The anchor
weight `au_w_anchor` $`= 0.72`$ and the productivity weight
`au_w_prod_sr` $`= 0.86`$ are derived from them. The reference’s slack
coefficient, 289.88, is itself a calibrated, disclosed transform of a
slope the Australian national-accounts wage data do not identify
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>). The reference’s real-wage error
corrections on the change and on the level, the second a closed item,
are re-specified rather than re-opened: the one real-wage relation they
enforced is enforced on the price side. The spill-over loading
`au_wage_mspill` $`= 0.007816`$ is the product of the reference’s
spill-over coefficient and its mining employment share, unrescaled
because the reference’s explicit $`\times 100`$ and this host’s
fractional left-hand side cancel. The block also carries a wage norm,
the log wage level implied by last quarter’s non-mining value-added
price and trend productivity with unit loadings and a constant the block
estimates; no equation reads it, and it serves for reporting only.

#### The anchors.

The real wage is anchored once, by the error correction of the price
host to its markup target: with no wage-level correction and the price
speed at 0.05, the real-wage gap is an AR(1) with root 0.95. The wage
equation itself is a growth equation, and the nominal wage level is not
anchored by this block: it carries a unit root, as the reference’s
anchor law does, and the nominal anchor is the price block’s
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>).

## Key Responses

The class table
(Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>) scores the unemployment rate on
the standard shocks in the three regimes, each response a difference
from the regime’s own no-shock path. A one-quarter 100 basis point
tightening raises unemployment by about 0.12 percentage points at its
peak in R0 (quarter 10), 0.20 in MCE (quarter 6) and 0.12 in the hybrid
regime (quarter 10). The class band is $`+0.11`$ to $`+0.22`$, and all
three regimes lie inside it, R0 close to its lower edge. The feature
reference was outside the same band on the other side. The forward
regime’s larger and earlier response traces to the hours host’s
calibrated speed acting on model-consistent expectations of the target.
A government-consumption shock worth 1 per cent of GDP lowers
unemployment by about 0.43 percentage points at the peak in quarter 4 in
R0 and the hybrid regime, inside the class band of $`-0.44`$ to
$`-0.19`$ but at its edge; in MCE the peak is $`-0.47`$ in quarter 2,
0.03 percentage points beyond the band. Much of the impact comes from
public-sector hiring, a channel the comparators’ government shocks lack
(disclosure 15).

A one-percentage-point cost-push shock to the non-mining value-added
deflator lowers GDP by about 0.15 per cent at the trough in R0 and
raises unemployment by about 0.05 percentage points (quarter 9), 0.12 in
MCE (quarter 5) and 0.06 in the hybrid regime; with the hiring target’s
real-wage leg at zero the response follows output. A 10 per cent
appreciation raises unemployment by about 0.58 percentage points at
quarter 7 in R0 and 0.57 in the hybrid regime, and by 0.94 at quarter 5
in MCE, against a single-valued comparator of 0.35. All three sit
outside it, R0 and the hybrid regime by about 0.2 percentage points and
MCE by about 0.6, or 2.7 times the comparator, on a GDP fall of about
1.3 per cent that is inside its own band. The model’s labour adjustment
to an exchange-rate shock is therefore larger than the comparator’s,
most of all in MCE. On the permanent NAIRU arm, a cut of one percentage
point, the unemployment gap opens by about 1.04 percentage points by
quarter 2 in R0 (0.94 on impact in MCE) because employment adjusts to
its higher trend only gradually, and the unemployment rate’s largest
fall, about 1.19 percentage points at quarter 10 in R0 (1.21 at quarter
7 in MCE), exceeds the NAIRU move, so the rate overshoots before
settling.

## Disclosed Limitations

Unemployment paths are two-lobed on many shocks: a smaller second lobe
of the opposite sign follows the first, about a quarter to a third of
its size on the appreciation, government-spending and consumption arms
in R0 where it was last measured (disclosure 16). Its source has not
been decomposed on the current model; the host’s own complex roots are
one candidate. Unemployment beyond two years should be read with this in
mind.

The other limitations are measurement and provenance. No
error-correction speed in the labour block is identified on Australian
data in this form: the hours speed is calibrated inside the interval of
the hours data’s own estimate, and the reference’s speed it replaces is
rejected (disclosures 30 and 68). The growth leg is calibrated at 0.231
and the momentum lag at 0.40 (disclosure 35). The unemployment response
to an appreciation sits well above its single comparator, most of all in
MCE, and the MCE fiscal response just beyond its band, while
public-sector hiring gives the fiscal response a channel the comparators
lack (disclosure 15). The no-shock projection carries the launch swing
discussed above (disclosures 6 and 36). In MCE the hand-rolled m=1
recursion differs slightly from Dynare’s native order-$`m`$ form;
disclosure 9 records the size of that difference for the employment
host, and the hours host carries no growth-neutrality term there
(disclosure 100). In the wage block, the slack coefficient is the
reference’s re-expressed on the simulated regressor rather than an
Australian estimate adopted by the rule, the wage–price form with no
wage-side correction is imposed against the data (disclosure 60), and
the nominal wage level is unanchored, so no level of the nominal wage
should be read as returning to a pre-shock path.

## Relation to the Feature Reference

The model of record keeps the reference’s employment PAC in its
essentials (the deep lags, the contemporaneous demand-gap leg, the
cyclical target’s autoregression and population loading), its
unemployment-accounting identity with the discouraged-worker term, its
participation and NAIRU laws, and its wage Phillips curve’s slack
coefficient and mining spill-over. It changes the host from non-mining
employment to market total hours, with hours per worker following the
output gap, market heads the residual, and non-market, mining and
agricultural employment following their own output; it reads the market
sector’s output gap in the hours target, in its short-run growth leg and
in the hat’s expectation term, and forces the belief companion by an
estimated Okun map; it calibrates the error-correction speed at 0.30 and
the momentum lag at 0.40; it writes the unemployment identity in exact
rather than linear form; it moves the target’s cyclical component from
kind *ll* to kind *dl*; it carries the real-wage loading at zero; it
removes the wage equation’s real-wage error corrections, enforcing the
real-wage relation on the price side; it calibrates the wage lag at
ECB-BASE’s 0.14 (the Australian estimate, 0.03, is not significant and
rejects the reference’s 0.498) and adds ECB-BASE’s consumer-price
indexation leg (0.14) where the reference had none; it anchors wages on
the inflation-target path; and it replaces the present-value wage slack
with ECB-MC’s current-gap form, re-expressing the reference’s slope on
that regressor. It drops the reference’s four-margin labour-input
accumulation, whose trend paths enter from the supply block as exogenous
levels, and the feedback of the trend-participation state into supply,
which survives only as a reporting state; the trend-hours deviation
feeds only the hours-per-worker equation. The reference’s own section is
reproduced in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>.

# Prices and Deflators

The price block determines the nominal side of the model. One
behavioural host, the non-mining value-added (VA) price, carries the
polynomial-adjustment-cost (PAC) dynamics of
Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>. Most other deflators — non-energy
imports, exports, business and dwelling investment, household
consumption and the energy and food components of the consumer price
index (CPI) — are error-correction laws that read the VA price, import
prices or world prices in Australian dollars, and are accumulated into
price levels. Four carry no error correction: the government deflator is
a cascade from wages, energy import prices are an identity on the
Australian-dollar fuel price, the mining VA deflator follows the
Australian-dollar commodity price, and rents follow the target path and
the dwelling VA price. Headline CPI inflation is a fixed-weight
aggregate of food, energy, rents and a core component, and it is the
inflation the policy rule and the adaptive inflation anchor read
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). The block has
sixty-eight equations.

Two features organise the section. First, the VA price is a markup over
trend unit labour cost, the form of FR-BDF and EMMA : its
error-correction target is compensation per employee over trend labour
productivity, net of capital deepening, plus a constant markup. The
price level is not anchored to a path; after a cost shock that reaches
wages it drifts, as it does in FR-BDF, and nominal stability rests on
the inflation target, FR-BDF’s inflation-anchor term and the policy
rule. Second, the demand and trade deflators follow FR-BDF’s templates
with coefficients estimated on Australian data, and the public deflator
follows FR-BDF’s wage cascade with its wage elasticity calibrated to the
Australian non-market wage share, while the VA host’s long-run form is
imposed against the data and its speed is FR-BDF’s. Both features are
disclosed and discussed below.

Notation follows
Section <a href="#sec:dd_overview" data-reference-type="ref"
data-reference="sec:dd_overview">[sec:dd_overview]</a>. Inflation rates
and the anchors are per cent per quarter; $`\Delta\ln`$ of a price index
is a fraction; the deflator levels written $`P_{j}`$ are $`100\times`$
log levels (per cent); every change of unit class appears as a visible
factor $`1/100`$ or $`100`$ in the equations, as it does in the model.

## The non-mining value-added price host

#### The observable.

The host is the non-mining market VA price, $`P^{Q}_{nm}`$ (`AU_PQ_NM`).
The Australian Bureau of Statistics publishes quarterly industry value
added in chain volumes only, so the model builds its own: annual
current-price industry value added (ABS 5204) is benchmarked to the
quarterly chain volumes (ABS 5206) by Denton’s method, with the
domestic-final-demand deflator as the within-year indicator, and the
market-sector deflator is current-price over chain-volume value added
for GVA less mining, agriculture, the non-market industries and
ownership of dwellings (`data/au_industry_deflators_q.csv`; the last
four quarters are extrapolated until the annual accounts catch up).
Write $`p_t \equiv \ln P^{Q}_{nm,t}`$ and
$`\pi^{Q}_t \equiv 100\,\Delta p_t`$.

#### The target: a markup over trend unit labour cost.

Let $`\pi^{ss}`$ (`au_piss_au`, $`0.625`$ per cent a quarter, about 2.5
per cent a year) be the inflation target and $`\pi^{dev}_t`$
(`AU_PITAR_DEV`) an exogenous deviation of the target from it, zero in
history. The model carries
``` math
\begin{align}
  c_t &= c_{t-1} + \pi^{Q}_t - \pi^{ss} - \pi^{dev}_t, \label{eq:dd_prices_cyc}\\
  o_t &= c_0 + \ln W_t - \mathit{prod}_t - \kappa_{t-1} + \varepsilon^{o}_t, \label{eq:dd_prices_o}\\
  p^{*}_t &= o_t + 0.01\,h_t, \label{eq:dd_prices_target}
\end{align}
```
where $`c_t`$ (`AU_PQ_NM_CYC`) is the cumulated excess of VA-price
inflation over the target, in per cent, which the real exchange rate and
the deflator chain read as the de-drifted VA price; $`o_t`$ (`AU_PQ_O`)
is the long-run price: compensation per employee $`W_t`$ over trend
labour productivity $`\mathit{prod}_t`$ (`AU_PROD_LAB`), in the current
quarter, net of last quarter’s capital deepening $`\kappa_{t-1}`$
(`AU_KDEEP`, potential output per efficiency unit of labour as a
deviation from its reference path), with $`c_0`$ (`au_pq_c0`) the mean
markup over the estimation range and $`\varepsilon^{o}_t`$
(`res_AU_PQ_O`) the target’s residual, which is zero on history and is
not re-based at launch; and $`p^{*}_t`$ (`AU_PQ_TARGET`) adds a
stationary belief component $`h_t`$ (`AU_PQ_HAT`, per cent) through an
imposed unit bridge of exactly $`1/100`$ (`au_pq_hat_tw`). The same
markup gap, $`o_t - p_t`$, is the real-wage gap `AU_RW_L` of
Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>, so one real-wage relation is
enforced once, on the price side, as in FR-BDF and EMMA; the wage
equation carries no real-wage level correction. In the PAC taxonomy of
Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a> the markup target is a trend component
of kind dd and the belief component is of kind dl.

The belief component is the reference’s auxiliary equation for desired
VA-price inflation, carried as an equation:
``` math
\begin{equation}
  h_t = \phi_h\,h_{t-1} + a_{y}\,\hat{y}_{nm,t-1} + a_{i}\,\hat{\imath}_{t-1} + a_{\pi}\,\hat{\pi}_{t-1}
        + a_{u}\,\hat{u}_{t-1}/100 + a_{w}\,\hat{\pi}^{w}_{t-1} + a_{\tau}\,\hat{\tau}^{gst}_{t-1} + \varepsilon^{h}_t,
  \label{eq:dd_prices_hat}
\end{equation}
```
with $`\hat{y}_{nm}`$ the non-mining output gap (`AU_YHAT_NM`),
$`\hat{\imath}`$ the policy-rate gap, $`\hat{\pi}`$ the headline
inflation gap, $`\hat{u}`$ the unemployment gap, $`\hat{\tau}^{gst}`$
the GST-rate gap state and $`\hat{\pi}^{w}`$ the wage-inflation gap at
trend productivity (`AU_PIW_GAP`),
``` math
\begin{equation}
  \hat{\pi}^{w}_t = 100\left(\Delta\ln W_t - \Delta\,\mathit{prod}_t\right) - \left(\pi^{ss} + \pi^{dev}_t\right) + \varepsilon^{w}_t,
  \label{eq:dd_prices_piw}
\end{equation}
```
where $`W`$ is the wage
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>), $`\mathit{prod}`$ trend labour
productivity and $`\pi^{ss}+\pi^{dev}_t`$ the inflation-target path, on
history as in simulation. The coefficients are $`\phi_h = 0.334`$,
$`a_{w} = 0.4367`$, $`a_{y} = 0.043`$, $`a_{i} = -0.021`$,
$`a_{\pi} = 0.007`$ and $`a_{u} = -0.021`$ (`au_pq_hat_*`); the GST
loading $`a_{\tau}`$ is imposed at zero, because a value-added price at
basic prices carries no GST. The wage-inflation gap dominates: firms’
desired prices respond to cost far more than to slack, and the demand
response of desired prices runs mainly through wages.

#### The adjustment equation.

The host is
``` math
\begin{equation}
\begin{aligned}
  \Delta p_t = {} & \mathcal{PV}^{o}_t + 0.01\,\mathcal{PV}^{h}_t
     + b_0\left(p^{*}_{t-1} - p_{t-1}\right) + b_1\,\Delta p_{t-1} + g_{o}\,\Delta o_{t-1} \\
   & + \gamma_{ulc}\,\hat{\pi}^{w}_t/100 + a_{tar}\,\pi^{dev}_t/100 + \theta_{rer}\,q^{eq}_{t-1} + \beta_{y}\,\hat{y}^{dem}_{nm,t}
     + \gamma_{uck}\,\Delta\hat{r}^{K}_t + \varepsilon^{pQ}_t ,
\end{aligned}
\label{eq:dd_prices_host}
\end{equation}
```
where $`b_0`$ (`au_ecm_pac_pq`) is the error-correction speed, $`b_1`$
(`au_pq_pac_L1`) the momentum lag, $`g_o`$ the minted growth-neutrality
correction on the trend component ($`0.034`$), and
$`\mathcal{PV}^{o}_t`$ and $`\mathcal{PV}^{h}_t`$ (`pe_pq_o`,
`pe_pq_hat`) the PAC expectations of the two target components. The term
in $`\pi^{dev}_t`$ is FR-BDF’s inflation-anchor term : its coefficient
$`a_{tar}`$ (`au_pq_pitar`, $`0.382`$) is derived, not estimated, as one
less the lag, the growth-neutrality correction and the expectation’s
loadings on target growth and the anchor, so that the host is exactly
homogeneous in a permanent change of the inflation target. In MCE, where
the expectation is the forward recursion, the same derivation gives a
negative coefficient. The short-run legs are: unit labour cost, through
the wage-inflation gap of
equation <a href="#eq:dd_prices_piw" data-reference-type="eqref"
data-reference="eq:dd_prices_piw">[eq:dd_prices_piw]</a>, a leg imposed
at zero because FR-BDF carries none and the native estimate is
insignificant; the real exchange rate’s gap from its equilibrium,
``` math
\begin{equation}
  q_t = \left(pcm^{aud}_t - c_t\right)/100 , \qquad q^{eq}_t = q_t - \left(\bar{s}_t - \bar{s}^{ref}_t\right)/100 , \label{eq:dd_prices_rer}
\end{equation}
```
the competitors’ import price in Australian dollars (`AU_PCM_AUD_L`, per
cent) against the de-drifted VA price (`AU_RER_PQ_GAP`), net of the move
of the equilibrium real rate $`\bar{s}_t`$ from a reference
$`\bar{s}^{ref}_t`$ that equals it on history and is held at its launch
value on the projection (`AU_RER_PQ_EQ`), so that a permanent move of
the equilibrium rate leaves no permanent constant in this growth law
(disclosure 65); the share-weighted non-mining demand gap
$`\hat{y}^{dem}_{nm,t} = 0.583\left(\ln Q_{nm,t} - Q^{N}_{nm,t} - q^{adj}_{nm,t}\right)`$
(`AU_YHAT_NM_DEM`), log non-mining market output against its CES
potential $`Q^{N}_{nm}`$ (`AU_QN_NM_L`, in logs), net of an exogenous
adjustment term $`q^{adj}_{nm}`$ (`AU_QADJ_NM`), weighted by the
non-mining share $`0.583`$ — a different object from the gap
$`\hat{y}_{nm}`$ of the belief
equation <a href="#eq:dd_prices_hat" data-reference-type="eqref"
data-reference="eq:dd_prices_hat">[eq:dd_prices_hat]</a>, which follows
its own autoregressive law; and the change in the real long-rate gap
$`\hat{r}^{K}`$ (`AU_RKB_GAP`, per cent), the model’s carrier for the
user cost of capital.

#### Expectations.

In regime R0 each PAC expectation is a fixed linear combination of the
lagged states of the block’s auxiliary belief VAR,
$`\mathcal{PV}^{k}_t = h_{k}'z_{t-1}`$, with loadings minted once by
Dynare’s PAC machinery
(Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>). The companion carries the
growth of the path $`o_t`$, the belief state $`h_t`$, the wage-inflation
gap, the sectoral output gaps, the government-spending gap, the rate and
inflation gaps, the unemployment gap, the US output gap, the
exchange-rate gap and its lag, commodity-price growth, the anchor,
import-price inflation and the GST gap. The growth of the markup target
is forecast by a perceived law estimated on the history, an
autoregression with drift, so its expectation $`\mathcal{PV}^{o}`$ loads
only on a constant and on the lagged growth of the target. The
expectation of the belief component is the forecast of its future
*changes* (kind dl). Per percentage point of each state, its largest
loadings are on the lagged belief state ($`-0.048`$) and the
wage-inflation gap ($`0.003`$); the non-mining and dwelling output gaps,
which are log fractions, load $`0.014`$ and $`0.006`$ per unit of the
log gap, that is about $`0.00014`$ and $`0.00006`$ per per cent of the
gap. Each loading is then scaled by the $`1/100`$ bridge. The error
correction on the full target supplies the level pull; the kind-dl form
avoids counting the belief level twice, once in the error correction and
once in its forecast. Because the minted loadings scale with the
error-correction speed, the calibrated speed of $`0.05`$ makes the
expectation terms small. In regime MCE the belief expectation is
replaced by the model-consistent $`m = 1`$ forward recursion on the live
target (Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>); on a monetary shock that
recursion and Dynare’s native model-consistent PAC expectation differ in
the price host by at most about $`5\times10^{-5}`$ a quarter (disclosure
9). In regime HY, in which only financial markets are forward-looking,
the price host keeps its belief-VAR expectation.

#### Provenance.

Table <a href="#tab:dd_prices_host" data-reference-type="ref"
data-reference="tab:dd_prices_host">8</a> lists the host’s coefficients.
The error-correction speed is calibrated at the value of FR-BDF’s 2026
update ; the momentum lag is estimated by non-linear least squares
conditional on the speed and the unit-labour-cost leg, excluding
2020Q1–2021Q4; the unit-labour-cost leg is imposed at zero; the anchor
term is derived as above; the real-exchange-rate leg keeps the
reference’s long-run loading, rescaled by the ratio of the calibrated
speed to the reference’s; the user-cost leg is the reference’s long-run
user-cost pass-through divided by 100, the unit bridge from a per cent
rate to a log-fraction price change; and the belief-equation
coefficients are the reference’s auxiliary-equation values. The demand
leg is calibrated: the Australian estimate is wrong-signed and not
significant, in the reference’s estimation and in the block’s own fit,
so the leg takes FR-BDF’s output-gap coefficient of $`0.09`$ in its
VA-price equation , divided by the non-mining share because the model’s
demand gap is share-weighted (disclosure 3).

<div id="tab:dd_prices_host">

|  | Model name | Value | Provenance | Native fit (s.e.) |
|:---|:---|---:|:---|:---|
| Speed $`b_0`$ | `au_ecm_pac_pq` | 0.05 | calibrated (FR-BDF) | 0.025 (0.010), rejected |
| Lag $`b_1`$ | `au_pq_pac_L1` | 0.585 | estimated | 0.615 (0.056), not rejected |
| ULC leg $`\gamma_{ulc}`$ | `au_pq_ulc_sr` | 0 | imposed | 0.018 (0.023), not rejected |
| Anchor term $`a_{tar}`$ | `au_pq_pitar` | 0.382 | derived | — |
| User cost $`\gamma_{uck}`$ | `au_pq_uck_sr` | 0.001878 | reference ($`/100`$) | — |
| RER leg $`\theta_{rer}`$ | `au_pq_rer` | 0.0013 | reference, rescaled | — |
| Demand $`\beta_y`$ | `au_pq_ygap_sr` | 0.154 | calibrated (FR-BDF) | wrong-signed, n.s. |
| Belief bridge | `au_pq_hat_tw` | 0.01 | imposed (units) | — |
| Belief $`\phi_h`$ | `au_pq_hat_rho` | 0.334 | reference | — |
| Belief $`a_w`$ | `au_pq_hat_w` | 0.4367 | reference | — |

Non-mining VA price host: coefficients and provenance

</div>

<div class="minipage">

*Notes:* Native fit is the block’s non-linear least squares fit of
equation <a href="#eq:dd_prices_host" data-reference-type="eqref"
data-reference="eq:dd_prices_host">[eq:dd_prices_host]</a>, 121
observations, 1996Q2–2026Q2; it is a comparator and is not adopted.
‘Rejected’ means the native estimate differs from the carried value at
the 5 per cent level ($`t`$ against the carried value $`-2.46`$ for
$`b_0`$; $`+0.55`$ for $`b_1`$ and $`+0.79`$ for $`\gamma_{ulc}`$). The
carried lag is the non-linear least squares estimate with $`b_0`$ and
$`\gamma_{ulc}`$ held at their carried values and the pandemic quarters
excluded ($`t = 7.30`$); on the full sample the same conditional fit
gives 0.603 ($`t = 9.33`$). Source:
`auspac/blocks/prices_block_report.txt`.

</div>

#### What the data say about the target and the speed.

The markup form is imposed against the Australian data, and disclosed
(disclosure 60). On the value-added price history the price and trend
unit labour cost are not cointegrated, with the unit vector imposed or
for the pure markup; the markup swings over decades with the non-mining
labour share; and the single-equation error-correction speed is small
under a trend, a break, the GST, COVID dummies or a later start. The
speed is therefore calibrated at FR-BDF’s value. The block’s native fit,
at about half that value, differs from it at the 5 per cent level, so
the calibration makes prices adjust faster to the markup target than the
Australian data alone would. The wage-side real-wage correction, which
the data do support, is dropped, so that the real wage is corrected
once, through prices, as in FR-BDF and EMMA. With no level correction on
the wage, the wage equation is a growth equation with a unit own root;
the price host’s own roots stay inside the unit circle (disclosure 60).
Inflation still returns to the target after any shock, through the
target path the deflator laws read and the inflation-anchor term, even
with the policy rule switched off; the price *level* keeps the shift a
shock leaves (disclosure 17).

## The deflator chain

#### The common form.

Most other deflators follow FR-BDF’s template for a demand deflator : a
partial-adjustment law in per cent with an error correction on an
import-content-weighted mix of the market VA price and import or world
prices, of the general form
``` math
\begin{equation}
  \pi^{j}_t = \rho_j\,\pi^{j}_{t-1} + \alpha_j\,\pi^{Q}_t + \beta_j\,\pi^{M}_t + (1-\rho_j-\alpha_j-\beta_j)\,(\pi^{ss}+\pi^{dev}_t)
    + b^{sr}_j\,\Delta x^{j}_t + b^{ec}_j\left(P^{*}_{j,t-1} - \omega_j P^{\star}_{t-1} - P_{j,t-1}\right) + \varepsilon^{j}_t ,
  \label{eq:dd_prices_family}
\end{equation}
```
with a level accumulator net of the anchor and a single anchor-drift
level,
``` math
\begin{align}
  P_{j,t} &= P_{j,t-1} + \pi^{j}_t - \bar{\pi}_t + \pi^{ss} + \pi^{dev}_t, \label{eq:dd_prices_level}\\
  P^{\star}_t &= P^{\star}_{t-1} + \bar{\pi}_t - \pi^{ss} - \pi^{dev}_t . \label{eq:dd_prices_pstar}
\end{align}
```
The intercept weight on the target path makes each law homogeneous: if
every inflation rate equals the target the law reproduces it. The weight
reads the target rather than the perceived anchor $`\bar{\pi}_t`$,
because a shock to the belief has no cost behind it (disclosure 26).
$`P^{\star}`$ (`AU_P_STAR_L`) cumulates the drift of the adaptive anchor
away from the target, so $`P_{j} + P^{\star}`$ is the actual level of
deflator $`j`$; this is the convention under which the error-correction
terms compare levels net of the anchor, and $`\omega_j`$ is the share of
the target that is written in actual rather than anchor-net levels. The
VA side of each target reads the cumulated VA price
$`P^{Q}_t = P^{Q}_{t-1} + \pi^{Q}_t`$ (`AU_P_QNM_L`). Nominal
expenditure levels are formed from the volume and the deflator level
with a visible bridge, for example
$`\ln M^{N}_t = \ln M_t + P_{M,t}/100`$ (`AU_MN_L`); likewise for
business and dwelling investment, consumption and government
consumption, while the aggregate export deflator is nominal over real
exports. The coefficients of the import, consumption,
business-investment, dwelling-investment and export deflators are
estimated in the pilot on the model’s own history (least squares with
Newey–West errors, 1994Q1–2026Q2; the export deflators’ long-run weights
by dynamic least squares), with a constant that is estimated and kept
out of the law because it measures the relative-price drift of the
sample; a leg that is wrong-signed or not identified is imposed or
calibrated and disclosed (disclosure 61).
Table <a href="#tab:dd_prices_deflators" data-reference-type="ref"
data-reference="tab:dd_prices_deflators">9</a> lists the coefficients.

Where a target less its deflator trended over the sample, a fit without
a trend reads the trend as slow adjustment and biases the speed towards
zero. The fits of the business-investment and non-energy import
deflators therefore carry, as regressors like the constant, a linear
trend and a trend that stops at a break date in the target gap. The form
is that of FR-BDF’s 2026 update , but the break date is Australian:
2011Q3, the end of the first rise in mining prices, where FR-BDF’s
second trend stops in 2008Q3. With the trends the error-correction
speeds are $`0.191`$ ($`t = 4.29`$) and $`0.157`$ ($`t = 3.66`$);
without them they are $`0.012`$ and $`0.018`$. The import-price speed
depends on the kinked form: with a linear trend alone it is $`0.008`$
($`t = 0.5`$), with the break at FR-BDF’s date it is $`0.087`$, and with
a break anywhere from 2010 to 2017 it lies between $`0.12`$ and
$`0.18`$. The trends stay out of the model’s laws, so the projection
holds both relative prices at their launch trend (disclosure 90).

#### Import prices and pass-through at the border.

Non-energy import prices follow
equation <a href="#eq:dd_prices_family" data-reference-type="eqref"
data-reference="eq:dd_prices_family">[eq:dd_prices_family]</a> with the
change in competitors’ prices in Australian dollars,
$`\Delta pcm^{aud}`$, as the short-run driver and the target
``` math
\begin{equation}
  P^{*}_{M^{ne},t} = P^{Q}_t + (1-w_{ne})\left(pcm^{aud}_t - c_t\right),
  \label{eq:dd_prices_mne}
\end{equation}
```
so that in the long run the import price is a blend of the domestic VA
price and the de-drifted foreign competitor price; no target weight
cointegrates on Australian data, so the target keeps the reference’s
weight while the speed and short-run legs are estimated. Border
pass-through is fast: $`0.638`$ of a change in competitors’
Australian-dollar prices reaches non-energy import inflation within the
quarter ($`t = 17.5`$). Energy import prices are an identity on the
price of fuel in Australian dollars, because both histories are the same
ABS index (slope $`1.014`$, $`t = 177`$ on history):
$`\pi^{M^{e}}_t = \pi^{ss} + \pi^{dev}_t + \Delta p^{fuel,aud}_t`$,
where $`p^{fuel,aud}`$ is the de-drifted Australian-dollar fuel price of
Section <a href="#sec:dd_prices_fx" data-reference-type="ref"
data-reference="sec:dd_prices_fx">8.4</a>, so a change in fuel prices
reaches energy import prices in full. Composite import-price inflation
weights the two by the ABS import shares,
$`\pi^{M}_t = w^{M}_{ne}\,\pi^{M^{ne}}_t + w^{M}_{e}\,\pi^{M^{e}}_t`$
with $`w^{M}_{e} = 0.079`$
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

#### Export deflators.

Each export volume has its own deflator — resource, farm and
non-resource — of the form of
equation <a href="#eq:dd_prices_family" data-reference-type="eqref"
data-reference="eq:dd_prices_family">[eq:dd_prices_family]</a>, with the
growth of world prices in Australian dollars in place of the VA and
import legs and inside the homogeneity weight. The resource deflator
reads the bulk-commodity price (the commodity price with the world
bulk-price wedge), the farm deflator the farm and competitors’ prices,
and the non-resource deflator the competitors’, commodity and farm
prices, each with its current and, where estimated, lagged change. Each
error-corrects toward a mix of the market VA price and its world prices,
with long-run weights estimated by dynamic least squares: $`0.902`$ on
the bulk price for resources; $`0.559`$ on farm and $`0.373`$ on
competitors’ prices for farm exports; and $`0.280`$, $`0.103`$ and
$`0.135`$ on competitors’, commodity and farm prices for non-resource
exports, the market VA price taking the rest. The resource and farm
relations pass the Engle–Granger test at the 5 per cent level; the
non-resource relation does not, and its error-correction speed is weakly
identified ($`t = 1.46`$), which is disclosed. The world-price drivers
convert foreign prices at the total real exchange rate onto the market
VA price level, plus a launch constant (`au_xd_lvl`), not onto the CPI
level, so that a permanent change of the inflation target, which moves
the CPI level against the VA price, is not read as a real export-price
gain.

#### Investment and mining deflators.

The business-investment deflator reads VA and import inflation (the
market VA leg FR-BDF’s 2026 update carries) and error-corrects toward a
blend of the VA and import price levels with VA weight $`0.678`$. The
dwelling-investment deflator reads VA inflation, with its import loading
imposed at zero because the estimate is wrong-signed and insignificant,
a VA weight of $`0.9626`$ and its speed calibrated at $`0.07`$ because
none is identified ($`-0.005`$, $`t = -0.71`$, in the unrestricted fit).
FR-BDF and ECB-MC carry a time trend in this target; the model carries
the same trend in the law’s residual on history. The histories of the
dwelling, export, business-investment and import deflators are ABS data
(the imports net of fuel, fuel the ABS SITC 3 index); each law carries
the part of its data its estimated form does not explain in a residual
on history that is zero in simulation, and in nominal GDP the
expenditure components are valued at their own ABS deflators through
price add-factors on history that are held at their launch values on the
projection (disclosure 28).

The mining VA deflator reads the real Australian-dollar commodity price,
``` math
\begin{equation}
  \pi^{Q,m}_t = \rho_{m}\,\pi^{Q,m}_{t-1} + \alpha_{0}\,\Delta p^{com,aud}_t + \alpha_{1}\,\Delta p^{com,aud}_{t-1}
     + (1-\rho_{m}-\alpha_{0}-\alpha_{1})\,\Delta c_t + \varepsilon^{Q,m}_t ,
  \label{eq:dd_prices_mining}
\end{equation}
```
where
$`p^{com,aud}_t = \bar{s}_t + s_t + c_t + 100\,(pcom_t + x^{usd}_t + \tilde{p}^{bw}_t)`$
is the US-dollar commodity index converted at the total real exchange
rate, with the US-dollar cross-rate wedge $`x^{usd}`$ and the deviation
of the world bulk-price wedge $`\tilde{p}^{bw}`$ (`AU_PBW_DEV`),
re-expressed on the de-drifted domestic price; mining VA inflation is
measured in excess of the target path, and the law carries no error
correction (disclosure 56). Its long-run elasticity to the
Australian-dollar commodity price,
$`(\alpha_0+\alpha_1)/(1-\rho_m) = 1.288`$, is imposed at its accounting
value: the resource export deflator’s long-run weight on the bulk price
times commodity-priced mining sales over mining value added in the ABS
input–output table. The annual industry accounts do not reject it
($`t = 1.29`$); the unrestricted estimate is $`1.366`$. The deflator
enters the model through nominal mining value added and the income it
pays. Its history, like the dwelling, non-market and farm VA prices’, is
the industry accounts’ deflator.

#### The government deflator.

The government consumption deflator, which is also the non-market VA
deflator, is a cascade from wages, in FR-BDF’s form :
``` math
\begin{align}
  \pi^{w,nmk}_t &= \rho_{wnmk}\,\pi^{w,nmk}_{t-1} + (1-\rho_{wnmk})\,100\,\Delta\ln W_t + \varepsilon^{wnmk}_t, \label{eq:dd_prices_wnmk}\\
  \pi^{G}_t &= \rho_{pg}\,\pi^{G}_{t-1} + \alpha_{pg}\left(\pi^{w,nmk}_t - \mathit{prod}^{pub} - 100\,\Delta\mathit{prod}_t\right)
     + (1-\rho_{pg}-\alpha_{pg})\,\pi^{Q}_t + \varepsilon^{G}_t, \label{eq:dd_prices_gov}
\end{align}
```
so the price reads the *efficient* public wage: wage inflation less the
growth of the same trend labour productivity the wage equation grows
with. The wage elasticity $`\alpha_{pg} = 0.831`$ is calibrated to the
non-market value-added wage share (compensation over current-price value
added in public administration, education and health, ABS 5204) in place
of FR-BDF’s wage share of French government spending; the rest of the
deflator follows the market VA price; and, as in the reference,
$`\rho_{pg} = 0`$ and the additional public-sector productivity term
$`\mathit{prod}^{pub} = 0`$. With the productivity offset, every
deflator grows at the target rate on the no-shock path once the launch
transition is over, and the nominal shares of GDP settle (disclosure 5).
The offset is imposed against the history: over the block’s 130 quarters
the non-market price outran the market price, and the law’s residual
averages $`+0.21`$ per cent a quarter (naive $`t = 2.28`$), so a
projection starts from a law that under-predicts the public deflator’s
recent growth by that margin (disclosure 89). The same object deflates
Australian government spending, whose input–output non-market content is
smaller than one; the difference is disclosed, not split (disclosure
61). Its history is the non-market value-added deflator of the industry
accounts; in nominal GDP, government consumption and public investment
are valued at their own ABS deflators.

<div id="tab:dd_prices_deflators">

| Deflator | $`\rho_j`$ | $`\alpha_j`$ (VA) | $`\beta_j`$ (imports) | Other short-run legs | $`b^{ec}_j`$ | Long-run target weights |
|:---|---:|---:|---:|:---|---:|:---|
| Non-energy imports | 0.138 | 0.206 | — | competitors (A\$) 0.638 | 0.157 | VA 0.44; competitors (real) 0.56 |
| Business investment | 0.232 | 0.301 | 0.150 | — | 0.191 | VA 0.678; imports 0.322 |
| Dwelling investment | 0.318 | 0.422 | 0 | — | 0.07 | VA 0.9626; imports 0.0374 |
| Consumption | 0.095 | 0.318 | 0.021 | energy 0.046; food 0.095; GST | 0.063 | input–output content (text) |
| Resource exports | 0.358 | — | — | bulk 0.624, lag $`-0.223`$ | 0.076 | bulk 0.902 |
| Farm exports | 0.273 | — | — | farm 0.194; competitors 0.545, lag $`-0.274`$ | 0.406 | farm 0.559; competitors 0.373 |
| Non-resource exports | 0.056 | — | — | competitors 0.218; commodities 0.100; farm 0.032 | 0.075 | competitors 0.280; commodities 0.103; farm 0.135 |
| Government | 0 | 0.169 | — | efficient public wage 0.831 | — | — |

Deflator laws: principal coefficients

</div>

<div class="minipage">

*Notes:* Coefficients of
equations <a href="#eq:dd_prices_family" data-reference-type="eqref"
data-reference="eq:dd_prices_family">[eq:dd_prices_family]</a>,
<a href="#eq:dd_prices_core" data-reference-type="eqref"
data-reference="eq:dd_prices_core">[eq:dd_prices_core]</a> and
<a href="#eq:dd_prices_gov" data-reference-type="eqref"
data-reference="eq:dd_prices_gov">[eq:dd_prices_gov]</a>, estimated in
the pilot except where the text says a leg is imposed, calibrated or
kept from the reference (disclosure 61); the block report prints each
value with its provenance and $`t`$-statistic. The export laws’
world-price legs enter the homogeneity weight; in each target the market
VA price takes the weight the listed prices leave. Energy import prices
are an identity on the Australian-dollar fuel price. Source:
`auspac/blocks/prices_block_report.txt`.

</div>

## Consumer prices

#### The consumption deflator.

Consumption-deflator inflation $`\pi^{C}`$ (`AU_PI_C`) is written in
FR-BDF’s form, with its level error correction on the input–output
sector content of a dollar of consumption:
``` math
\begin{equation}
\begin{aligned}
  \pi^{C}_t = {} & \rho_c\,\pi^{C}_{t-1} + \alpha_c\,\pi^{Q}_t + \beta_c\,\pi^{M}_t + (1-\rho_c-\alpha_c-\beta_c)(\pi^{ss}+\pi^{dev}_t)
    + 100\,a^{sr}_{gst}\left(\Delta\hat{\tau}^{gst}_t - \rho_c\,\Delta\hat{\tau}^{gst}_{t-1}\right) \\
  & + b^{ec}_{c}\Big[\left(1-v_{n}-v_{dw}-v_{m}\right)P^{Q}_{t-1} + v_{n}\left(P_{G,t-1} + P^{\star}_{t-1}\right)
    + v_{dw}\left(P^{dw}_{t-1} + P^{tar}_{t-1}\right) + v_{m}\left(P_{M,t-1} + P^{\star}_{t-1}\right) \\
  & \qquad - P_{C,t-1} - P^{\star}_{t-1} - \kappa_c + 100\,a^{lr}_{gst}\,\hat{\tau}^{gst}_{t-1}\Big]
    + \sum_{k \in \{en,\,food\}} a_{k}\left(\pi^{k}_t - \bar{\pi}_t\right) + \varepsilon^{C}_t ,
\end{aligned}
\label{eq:dd_prices_core}
\end{equation}
```
where $`v_n = 0.080`$, $`v_{dw} = 0.177`$ and $`v_m = 0.229`$ are the
non-market, dwelling and imports-plus-taxes content of a dollar of
consumption from the input–output bridge, the market VA price taking the
rest; the non-market and import levels are written net of the anchor and
$`P^{\star}`$ restores their actual levels; and the dwelling level is
the cumulated dwelling VA price gap $`P^{dw}`$ (`AU_P_QDW_LEVEL`) on the
target-path level $`P^{tar}`$ (`AU_PTREND_L`). The own lag ($`0.095`$),
the VA leg ($`0.318`$), the import leg ($`0.021`$), the speed
($`0.063`$, $`t = 4.06`$) and the energy and food legs ($`0.046`$ and
$`0.095`$) are estimated on the household consumption deflator’s
history. The GST enters twice: its short-run pass-through
$`a^{sr}_{gst} = 0.399`$ is estimated on the GST rate with the 2000Q3
step ($`t = 3.58`$), quasi-differenced at the own lag, and its long-run
pass-through $`a^{lr}_{gst}`$ is imposed at one, because the budget
books the whole gap on nominal consumption. The constant $`\kappa_c`$
(`au_pc_lvl0`) is the consumer-price level gap in the launch quarter,
re-computed from the data each vintage, so the error correction starts
at zero. The energy and food legs make $`\pi^{C}`$ the household
consumption deflator its history already is (the ABS household final
consumption deflator, which contains fuel and food), so households’ real
income, deflated by the consumption deflator, falls when fuel or food
prices rise. Core inflation in the CPI aggregate is $`\pi^{C}`$ less
these two legs, up to a residual, so the CPI, which carries its own
energy and food components, does not count them twice.

#### Headline.

Headline CPI inflation is a fixed-weight aggregate,
``` math
\begin{equation}
  \pi^{au}_t = 0.17\,\pi^{food}_t + 0.07\,\pi^{en}_t + 0.065\,\pi^{rent}_t + 0.695\,\pi^{core}_t ,
  \qquad \pi^{rent}_t = \pi^{ss} + \pi^{dev}_t + \pi^{Q,dw}_t + \varepsilon^{rent}_t ,
  \label{eq:dd_prices_headline}
\end{equation}
```
and the CPI index accumulates it,
$`\Delta\ln P^{cpi}_t = \pi^{au}_t/100 + \varepsilon^{cpi}_t`$
(`AU_PQ`). The rent component is the target path plus the dwelling
VA-price gap $`\pi^{Q,dw}`$ (`AU_PI_Q_DW`), which follows the market VA
price’s excess inflation $`\Delta c_t`$ with an estimated persistence of
its own deviation,
``` math
\begin{equation}
  \pi^{Q,dw}_t - \Delta c_t = \rho_{dw}\left(\pi^{Q,dw}_{t-1} - \Delta c_{t-1}\right) + \phi_{dw}\,\hat{\pi}^{w}_t + \varepsilon^{dw}_t ,
  \label{eq:dd_prices_qdw}
\end{equation}
```
so the dwelling VA price is written relative to the market VA price:
$`\rho_{dw} = 0.591`$ is estimated on that relative series, and the wage
loading $`\phi_{dw}`$ is imposed at zero. A shock to the market price
level therefore leaves the dwelling relative price unchanged, but there
is no level anchor to the market price, which the data do not identify,
so a shock to the dwelling price itself leaves a permanent
relative-price change (disclosure 57). The histories of rents and core
inflation are the ABS CPI components, and that of the dwelling VA price
is the dwelling VA deflator of the industry accounts. Energy and food
each adjust toward a target level,
``` math
\begin{align}
  \pi^{en}_t &= \bar{\pi}_t + \rho_{en}\left(\pi^{en}_{t-1} - \bar{\pi}_t\right)
     + (1-\rho_{en})\left(\Delta P^{*}_{en,t} + \omega_{en}\,\Delta P^{\star}_t - \bar{\pi}_t\right) \nonumber\\
     &\quad + b^{ec}_{en}\left(P^{*}_{en,t-1} - (1-\omega_{en})P^{\star}_{t-1} - P_{en,t-1}\right) + \varepsilon^{en}_t, \label{eq:dd_prices_energy}\\
  \pi^{food}_t &= \bar{\pi}_t + \rho_{f}\left(\pi^{food}_{t-1} - \bar{\pi}_t\right)
     + (1-\rho_{f})\left(\Delta P^{*}_{f,t} - \bar{\pi}_t\right)
     + b^{ec}_{f}\left(P^{*}_{f,t-1} - P^{\star}_{t-1} - P_{f,t-1}\right) + \varepsilon^{food}_t, \label{eq:dd_prices_food}
\end{align}
```
with $`P^{*}_{en} = (1-\omega_{en})P^{Q} + \omega_{en}P_{M^{e}}`$,
$`\omega_{en} = 0.3656`$, $`\rho_{en} = 0.1518`$,
$`b^{ec}_{en} = 0.0317`$; and
$`P^{*}_{f} = P^{Q} + \omega_{f}(p^{oil,aud} - c)`$,
$`\rho_f = 0.3667`$, $`b^{ec}_f = 0.0695`$. The food target’s oil weight
$`\omega_{f}`$ is imposed at zero, so food prices follow the domestic VA
price level.[^5] The histories of food and energy inflation are the ABS
CPI components (energy at the reference’s estimation weights: automotive
fuel $`0.50`$, electricity $`0.35`$, gas $`0.15`$), and the history of
the consumption deflator is the household consumption deflator; each law
carries the gap to the data in a residual on history that is zero in
simulation. Four reporting equations complete the block: tradables and
non-tradables inflation, which split headline inflation, the reference’s
report-only deflator Phillips curve and mining-sector wage inflation;
nothing else in the model reads any of them. The energy-import target
level, a blend of the VA price and the Australian-dollar fuel price, is
also computed but read by no equation, because energy import prices are
an identity on the fuel price.

#### Where CPI inflation comes from.

The weights in
equations <a href="#eq:dd_prices_core" data-reference-type="eqref"
data-reference="eq:dd_prices_core">[eq:dd_prices_core]</a> and
<a href="#eq:dd_prices_headline" data-reference-type="eqref"
data-reference="eq:dd_prices_headline">[eq:dd_prices_headline]</a> fix
the transmission. A change in VA-price inflation reaches the consumption
deflator with weight $`\alpha_c`$ on impact and builds over time through
its error correction, which carries the market VA price directly and,
through the non-market and dwelling contents, the government deflator
and the dwelling VA price, both of which follow the market price; it
reaches energy and food through their targets and rents through the
dwelling VA price. The exchange rate reaches the CPI through import
prices — core through its import leg and the import content of its
target, energy through fuel — and, more slowly, through the
real-exchange-rate leg of the VA host. Demand reaches it through the VA
host’s calibrated demand leg, through wages, which move the markup
target and the belief state, and through rents.

## The nominal exchange rate

The financial block determines the real exchange-rate gap $`s_t`$
(`AU_S_GAP`, per cent, negative an appreciation) around an equilibrium
$`\bar{s}_t`$ (`AU_S_BAR`) led by the commodity-price trend
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). The price block converts it
to a nominal effective level $`e_t`$ (`AU_E_L`, per cent):
``` math
\begin{equation}
  e_t = e_{t-1} + \Delta\left(\bar{s}_t + s_t\right) + \Delta c_t - \Delta pcm^{f}_t + \varepsilon^{e}_t ,
  \qquad pcm^{aud}_t = pcm^{f}_t + e_t ,
  \label{eq:dd_prices_fx}
\end{equation}
```
so the price-deflated real rate $`pcm^{aud}_t - c_t`$ moves one for one
with $`\bar{s}_t + s_t`$: the nominal rate is whatever level makes the
real rate the financial block determines hold against competitors’
prices and the de-drifted domestic VA price, up to a launch constant.
There is no separate purchasing-power-parity correction; the real rate
error-corrects to its equilibrium in the exchange-rate law itself
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). The fuel and oil prices in
Australian dollars are converted in the same real terms,
``` math
\begin{equation}
  p^{fuel,aud}_t = p^{fuel,usd}_t + \bar{s}_t + s_t + 100\,x^{usd}_t + c_t + k_{fuel} ,
  \label{eq:dd_prices_fuel}
\end{equation}
```
the US-dollar level at the total real exchange rate with the US-dollar
cross-rate wedge, re-expressed on the de-drifted domestic price, with a
launch constant $`k_{fuel}`$ (`au_m9b_lvl`); the oil price is converted
identically. A rise in the foreign price level, which the nominal rate
absorbs, therefore leaves the Australian-dollar fuel price, and with it
GDP and consumption, unchanged (disclosure 58). A scenario that
conditions the exchange rate conditions the real gap $`s_t`$, and the
nominal path follows from it and from domestic and foreign prices
(disclosure 14).

## The anchors at launch

A forecast launched from data inherits whatever distance separates each
price from its error-correction target in the launch quarter. In history
that distance is absorbed by the law’s residual; in the projection the
error correction would close it at the law’s speed and inject a burst of
inflation unrelated to any forecast. The data-launched baseline
therefore re-bases the deflator laws: for the non-fuel import,
business-investment, dwelling-investment, the three export and the food
deflators, the launch-quarter error-correction gap is carried by an
add-factor on the law, so each starts with no pull from history.[^6] The
same logic explains why the CPI error correction carries the launch
constant $`\kappa_c`$. The markup target of the VA host is not re-based
at launch.

## Key responses

Table <a href="#tab:dd_prices_responses" data-reference-type="ref"
data-reference="tab:dd_prices_responses">10</a> reports year-ended CPI
inflation on the standard shocks in the three regimes, scored against
the class bands. The bands are comparators, not requirements. On a 100
basis point one-quarter tightening, CPI inflation troughs at $`-0.20`$
percentage points in R0 and $`-0.21`$ in HY, both at the eleventh
quarter, and $`-0.25`$ in MCE at the ninth. All three lie beyond the far
edge of the class band ($`-0.157`$), by $`0.04`$ to $`0.09`$ percentage
points. R0 and HY lie inside the Reserve Bank comparator band of
$`-0.10`$ to $`-0.25`$ percentage points per 100 basis points, and MCE
sits on its far edge. Because the demand leg is calibrated, this
response is partly calibrated: the monetary CPI trough moves nearly in
proportion to the leg, while the real responses barely move (disclosure
32). A 10 per cent appreciation lowers year-ended CPI inflation by about
$`0.94`$ percentage points in R0 and HY and $`1.09`$ in MCE, beyond the
class band’s edge of $`-0.80`$ by $`0.14`$ to $`0.29`$; the reference
model misses the same band on the same side. Government spending of 1
per cent of GDP raises it by about $`0.52`$ to $`0.53`$ percentage
points, above the class band’s upper edge of $`0.445`$ in every regime.
A permanent 10 per cent rise in commodity prices raises quarterly CPI
inflation by about $`0.14`$ percentage points on impact; as the real
exchange rate appreciates, year-ended inflation then falls below
baseline, troughing at about $`-0.21`$ percentage points at the eleventh
quarter in R0 and HY. That later fall is the larger excursion in those
two regimes and has the opposite sign to the class band; in MCE the
early rise, $`0.15`$ at the second quarter, is the larger, just above
the band’s upper edge of $`0.10`$.

A 1 percentage point cost-push shock to the VA price raises quarterly
CPI inflation by about $`0.47`$ percentage points on impact and
year-ended inflation by about $`1.10`$ at the fourth quarter in R0
($`1.06`$ in MCE, $`1.09`$ in HY). The policy rate rises by about
$`0.30`$ percentage points (annualised) in R0 and HY and $`0.27`$ in
MCE, GDP falls by about $`0.15`$ per cent in R0, $`0.18`$ in MCE and
$`0.16`$ in HY after two to two and a half years, and unemployment
rises, by $`0.05`$ percentage points in R0, $`0.12`$ in MCE and $`0.06`$
in HY. The shock feeds wages, and wages move the markup target, so the
price level does not return to a path: a cost-push shock leaves the
price level permanently higher, the base drift of FR-BDF and EMMA
(disclosures 17 and 60).

<div id="tab:dd_prices_responses">

| Shock | R0 | MCE | HY | Class band |
|:---|---:|---:|---:|:---|
| Policy rate $`+100`$ bp (one quarter) | $`-0.196`$ | $`-0.250`$ | $`-0.210`$ | $`-0.157`$ to $`-0.054`$<sup>a</sup> |
| Exchange rate 10% appreciation | $`-0.937`$ | $`-1.090`$ | $`-0.935`$ | $`-0.80`$ to $`-0.386`$ |
| Government consumption $`+1`$% of GDP | $`+0.521`$ | $`+0.534`$ | $`+0.517`$ | $`0.147`$ to $`0.445`$ |
| Commodity prices $`+10`$% permanent<sup>b</sup> | $`-0.208`$ | $`+0.154`$ | $`-0.207`$ | $`0.01`$ to $`0.10`$ |
| VA-price cost push $`+1`$ pp | $`+1.104`$ | $`+1.061`$ | $`+1.093`$ | — |

Year-ended CPI inflation on the standard shocks

</div>

<div class="minipage">

*Notes:* Percentage points, the largest excursion over the response. R0
is the backward regime; MCE and HY are deviations from each regime’s own
no-shock path. (a) The Reserve Bank comparator band for this response is
$`-0.25`$ to $`-0.10`$. (b) Year-ended inflation first rises (quarterly
inflation $`+0.14`$ on impact in each regime) and then falls below
baseline; the table reports whichever excursion is larger. Source:
`auspac/probes/class_table_report.txt`; bands
`auspac/parity/class_bands.txt`. See
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> for the full table.

</div>

## Disclosed limitations

Six standing properties bear on this block. First, the VA price’s markup
over trend unit labour cost is imposed although the Australian price and
trend unit labour cost are not cointegrated, and its speed is FR-BDF’s,
which the block’s native fit rejects (disclosure 60). The price level is
not anchored: after a cost shock it drifts, as in FR-BDF and EMMA, and
the model is not used for questions about price-level drift after a cost
shock (disclosure 17). The inflation-anchor term is derived so that the
host is exactly homogeneous in a permanent change of the inflation
target. Second, the demand leg is calibrated, as above (disclosure 3).
Third, the government deflator’s productivity offset is imposed against
a significant drift in its history (disclosure 89). Fourth, the
exchange-rate leg of a scenario conditions the real gap, and the nominal
rate follows from it and from prices (disclosure 14). Fifth, on the
nominal layer, a VA-price rise passes about $`0.27`$ of itself to the
GDP deflator on impact and $`0.41`$ after, the rest showing as a
market-sector margin (disclosure 26). Sixth, the projection carries none
of the relative-price trends the history shows: the deflator trends of
the fits stay out of the laws (disclosure 90), and the dwelling and
public deflators’ history residuals are not projected. Although every
deflator grows at the target rate in the long run, the known-limitations
note keeps nominal, fiscal-sustainability and deflator paths beyond
about ten years among the uses the model is not fit for (disclosure 5).
In the recursive forecast evaluation, the price block’s re-estimation
fails at every origin from 2019Q2 to 2024Q2, which is why that
evaluation covers pre-COVID origins only
(Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>).

## Relation to the feature reference

The archived levels model
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>) hosted the same non-mining VA
price on a substitute series, with a PAC error correction of its
de-drifted price level toward a belief target for VA-price inflation,
the CES cost-push legs on unit labour cost and the user cost, a
real-exchange-rate error correction and a direct output-gap leg; its
deflators, CPI composition and exchange-rate level are the laws this
block started from. The dd block keeps the reference’s auxiliary belief
equation, without its GST loading, as the stationary component of a
composite target, and the long-run loadings of its real-exchange-rate
and user-cost legs. It replaces the reference’s error correction toward
a price-level path by FR-BDF’s markup over trend unit labour cost, net
of capital deepening, with FR-BDF’s speed and inflation-anchor term and
no short-run unit-labour-cost leg; it reads the real exchange rate as a
gap from its moving equilibrium; and it replaces the reference’s
wrong-signed output-gap leg by FR-BDF’s calibrated value. The
reference’s user-cost object also carries corporate spreads,
depreciation, capital gains and company tax, of which the dd block’s
carrier, the real long-rate gap, carries only part. The deflator chain
keeps the reference’s template and the CPI weights, but its coefficients
are re-estimated on Australian data in FR-BDF’s form: the consumption
deflator error-corrects on the input–output content of consumption,
energy import prices are an identity on the fuel price, exports have
three deflators by type, the mining VA deflator’s commodity elasticity
is its accounting value, the government deflator reads the efficient
wage with the Australian non-market wage share as its elasticity, the
dwelling VA price follows the market VA price, the oil-into-food leg is
removed, imported fuel and oil are converted at the real exchange rate,
and the reference’s purchasing-power-parity correction of the nominal
rate is gone.

# Trade and the Open Economy

Australia is a small open economy whose exports are dominated by
resources sold at world prices and whose exchange rate moves with those
prices. The open-economy side of AUSPAC has five parts: three export
equations, for resource, non-resource and farm exports; an import
equation on an import-content-weighted demand index; a law for the real
exchange rate that adjusts partially towards FR-BDF’s discounted sum of
expected real interest-rate differentials, around an equilibrium real
rate set by the commodity-price trend and by world demand relative to
home supply; a net-foreign-asset (NFA) stock that accumulates the
nominal trade balance less the income paid abroad; and a trend–cycle
model of world commodity prices. No trade equation is a PAC host. All
are growth-form error-correction models (ECMs) without a forward
expectation term, as in the feature reference, so in every regime they
respond to the paths of their drivers alone. The exchange rate is where
expectations enter the block, through the present value of expected real
interest differentials
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>).

Throughout, $`\hat{s}_t`$ (`AU_S_GAP`) is measured in per cent and a
*negative* value is an *appreciation* of the Australian dollar. Log
volumes are fractions, so $`0.01`$ is one per cent. Wherever a per-cent
quantity enters a fraction-class equation the $`/100`$ is written out,
as it is in the model.

## Exports

The exports block (sixteen equations) splits total export volume $`X_t`$
(`AU_X`) into resource exports $`X^{r}_t`$ (`AU_X_RES`), non-resource
exports $`X^{nr}_t`$ (`AU_X_NR`) and farm exports $`X^{ag}_t`$
(`AU_X_AG`), with $`X_t = X^{r}_t + X^{nr}_t + X^{ag}_t`$. The three
carry different input–output contents and respond to different drivers:
resource exports to mining capacity, farm exports to farm output and
non-resource exports to world demand and competitiveness. A single
aggregate equation cannot carry them at once, and would export a
permanent rise in mining capacity only approximately.

#### Non-resource exports.

Writing $`x^{nr}_t = \ln X^{nr}_t`$, the target is
``` math
\begin{equation}
x^{nr*}_t = c_x + \beta^{nr}_{wdr}\, wdr_t + \gamma^{nr}_x\, rer^{pq}_t + \tau_x\, tr^{x}_t
  + \varepsilon^{x*}_t,
\qquad
rer^{pq}_t = \frac{p^{cm,aud}_t - p^{nm,cyc}_t}{100},
\label{eq:dd_trade_xnr_target}
\end{equation}
```
where $`wdr_t`$ (`AU_WDR_L`, exogenous) is the log level of world demand
for Australian exports, $`rer^{pq}_t`$ (`AU_RER_PQ_GAP`) is the
price-deflated real exchange rate and $`tr^{x}_t`$ (`AU_XNR_TR`,
exogenous) is a share trend. The real rate is the Australian-dollar
price of foreign competitors’ goods, $`p^{cm,aud}_t`$ (`AU_PCM_AUD_L`),
relative to the non-mining value-added price measured against the
inflation-target path, $`p^{nm,cyc}_t`$ (`AU_PQ_NM_CYC`), both in
per-cent log units. Non-resource exports therefore ride world demand and
competitiveness, FR-BDF’s form, with no leg on domestic supply: a home
productivity rise reaches them only through the real exchange rate
(disclosure 62). The world-demand loading $`\beta^{nr}_{wdr}`$
(`au_xnr_wdr` $`= 1`$) is a unit elasticity, the reference’s total-basis
loading re-expressed on the non-resource share. The competitiveness
elasticity and the trend are estimated together with the constant by OLS
over 1995Q1–2026Q2, with one dummy per quarter from 2020Q1 to 2021Q4 and
Newey–West errors: `au_xnr_gamma` $`= 0.5357`$ ($`t = 5.82`$, 126
observations), against the reference’s re-expressed $`0.8112`$, and
`au_xnr_tau` $`= -0.4413`$ per 100 quarters on the trend
($`t = -6.80`$), a fall in the share of about 1.8 per cent a year that
is frozen on the projection. The non-resource exports gap is
$`x^{nr*}_t - x^{nr}_t`$ (`AU_X_NR_GAP`), and growth follows the
reference’s growth-form ECM:
``` math
\begin{equation}
\Delta x^{nr}_t = \frac{g_x}{100} + \beta^{x}_{ec}\bigl(x^{nr*}_{t-1} - x^{nr}_{t-1}\bigr)
  + \beta^{x}_{1}\Bigl(\Delta x^{nr}_{t-1} - \frac{g_x}{100}\Bigr) + \beta^{x}_{\Delta}\Bigl(\Delta x^{nr*}_{t} - \frac{g_x}{100}\Bigr)
  + \frac{1}{1-w^{res}_x}\Bigl[\beta^{x}_{us}\frac{\hat{y}^{us}_t}{100} + \beta^{x}_{s}\frac{\hat{s}_t}{100}\Bigr] + \varepsilon^{x}_t .
\label{eq:dd_trade_xnr}
\end{equation}
```
Here $`\hat{y}^{us}_t`$ (`AU_YHAT_US`, per cent) is the US output gap,
which stands in for the foreign cycle, and $`w^{res}_x`$ (`au_w_x_res`
$`= 0.5158`$) is the resource share of exports. The reference’s equation
was written for total exports, so its short-run legs are divided by
$`1-w^{res}_x`$ to act on the non-resource slice. Both legs are zero:
the foreign-cycle leg `au_x_us` is imposed at zero because its estimate
is not significant ($`t = 1.86`$), and the short-run exchange-rate leg
`au_x_fx` is zero, so the exchange rate reaches non-resource exports
through the target alone.

The error-correction speed $`\beta^{x}_{ec}`$, the momentum lag
$`\beta^{x}_{1}`$ and the coefficient $`\beta^{x}_{\Delta}`$ on the
same-quarter change of the target are estimated on Australian data by
ordinary least squares without a constant, in the host’s own form, on
the sample without 2020Q1–2021Q4 (117 observations): `au_ecm_pac_x`
$`= 0.1853`$ (s.e. $`0.0347`$, $`t = 5.33`$), `au_x_pac_L1`
$`= -0.2213`$ ($`t = -2.74`$) and `au_x_do` $`= 0.3007`$ ($`t = 2.91`$).
The speed is significant on each of the three samples the block report
prints (0.1090 on the full range and 0.2025 to 2019Q4), and the
reference’s 0.3749 is rejected on the shipped one ($`t = -5.46`$). The
drift $`g_x`$ (`au_g_x` $`= 0.5537`$ per cent a quarter) is the common
balanced-growth rate and moves with the data vintage. The target-change
term lets world demand reach exports in the quarter it moves.

#### Farm exports.

Farm exports are the input–output-consistent bundle of unprocessed farm
goods and have their own host: a growth-neutral ECM of the form of
equation <a href="#eq:dd_trade_xres" data-reference-type="eqref"
data-reference="eq:dd_trade_xres">[eq:dd_trade_xres]</a> below on a
target that is farm output, $`x^{ag*}_t = \ln Q^{ag}_t + c_{ag}`$
(`AU_X_AG_O`), with the long-run elasticity imposed at one and the two
speeds estimated by OLS without a constant: the impact pass-through
`au_xag_a` $`= 0.3751`$ ($`t = 4.12`$) and the error-correction speed
`au_ecm_xag` $`= 0.1018`$ ($`t = 2.66`$); the constant is the sample
mean of the log ratio of farm exports to farm output (disclosure 52).
Farm exports therefore do not respond directly to the exchange rate or
to world demand. Because they follow farm output with a lag, the part of
a harvest that is not yet shipped is held in a farm stock (`AU_S_AGS`),
the farm value added of the harvest less that of farm exports, which
runs down at `au_ags_d` $`= 0.4805`$ a quarter and enters inventory
investment; a harvest therefore raises GDP in its quarter instead of
displacing market output, and the stock is drawn down as exports catch
up.

#### Resource exports.

Resource exports are set by capacity. Their target is an input–output
identity, not a behavioural loading:
``` math
\begin{equation}
x^{r*}_t = \ln\!\left(\frac{Q^{\mathrm{m}}_t - \xi^{\mathrm{m}}_t\, D^{\mathrm{m}}_t}{\xi^{\mathrm{m}}_t\, mn_{xres}}\right),
\qquad
D^{\mathrm{m}}_t = \sum_{k} mn^{io}_{k}\, Z^{k}_t ,
\label{eq:dd_trade_xres_target}
\end{equation}
```
where $`Q^{\mathrm{m}}_t`$ (`AU_Q_M`) is mining output;
$`D^{\mathrm{m}}_t`$ (`AU_MN_DOM`) is the mining value added embodied in
domestic final demand and in non-resource and farm exports, summed over
the components $`Z^k`$ (household consumption, business, dwelling and
public investment, government consumption, non-resource and farm
exports) at contents $`mn^{io}_k`$ (`au_mnio_*`, derived from the ABS
input–output bridge rows); $`mn_{xres}`$ (`au_mn_xres_c` $`= 0.735062`$,
ported) is the mining content of a dollar of resource exports; and
$`\xi^{\mathrm{m}}_t`$ (`AU_XR_M`) is an exogenous ratio that equates
target and actual at launch. The equation is a growth-neutral ECM:
``` math
\begin{equation}
\Delta x^{r}_t = \Delta x^{r*}_{t-1} + a_{xr}\bigl(\Delta x^{r*}_t - \Delta x^{r*}_{t-1}\bigr)
  + \beta^{xr}_{ec}\bigl(x^{r*}_{t-1} - x^{r}_{t-1}\bigr) + \varepsilon^{xr}_t .
\label{eq:dd_trade_xres}
\end{equation}
```
Its two speeds are estimated on Australian data by OLS without a
constant on 126 quarterly observations: the impact pass-through is
`au_xres_a` $`= 0.8822`$ ($`t = 16.57`$) and the error-correction speed
is `au_ecm_xres` $`= 0.7222`$ ($`t = 7.76`$). The identity makes the
block homogeneous: a permanent rise in mining capacity is exported in
full, and domestic use of mining output crowds resource exports out
one-for-one. Mining output not taken up by final demand or exports
(`AU_BUF_M`) is booked as inventory investment, and it vanishes in the
long run as $`x^r_t`$ reaches its target.

Mining output itself is built in the supply and mining blocks
(Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>
and <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>); the mining output gap
$`\hat{q}^{\mathrm{m}}_t`$ (`AU_QM_GAP`) it contains is one of this
block’s sixteen equations. The gap follows the reference’s law
$`\hat{q}^{\mathrm{m}}_t = \rho_{qm}\hat{q}^{\mathrm{m}}_{t-1} + \psi_{qm}(p^{com}_t - \bar{p}^{com}_t) + \psi^{wd}_{qm}\hat{y}^{us}_{t-1}/100
+ \varepsilon^{qm}_t`$, with `au_rho_qm` $`= 0.6352`$ and `au_psi_qm_wd`
$`= 0.1987`$ ported, the commodity-gap loading `au_psi_qm` $`= 0`$,
which is zero in the reference too and is carried rather than dropped,
and a residual that carries the measured mining cycle on history and is
zero in projection. Because resource exports follow capacity rather than
world demand, the model’s world-demand multiplier is well below the
class’s
(Section <a href="#sec:dd_trade_responses" data-reference-type="ref"
data-reference="sec:dd_trade_responses">9.6</a>). This departure from
ECB-MC’s export equation, which reads world demand one-for-one with no
domestic-supply term , is disclosed (disclosure 12).

## Imports

The imports block (seven equations) carries the reference’s growth-form
ECM on an import-content-weighted demand index. The index is
``` math
\begin{equation}
iad_t = \sum_{k} w^{iad}_{k}\,\ln Z^{k}_t + \varepsilon^{iad}_t,
\qquad k \in \{c,\ ib^{nm},\ ib^{\mathrm{m}},\ ih,\ g,\ x^{r},\ x^{nr},\ x^{ag},\ ig\},
\label{eq:dd_trade_iad}
\end{equation}
```
(`AU_IAD_L`) with weights equal to each final-demand component’s import
content times its share: household consumption $`0.5146`$, non-mining
business investment (which includes farm investment) $`0.1400`$, mining
investment $`0.0372`$, dwelling investment $`0.0475`$, government
consumption $`0.0833`$, exports $`0.1316`$ and public investment
$`0.0457`$ (`w_iad_*`). The export weight is split across resource,
non-resource and farm exports at the input–output bridge’s within-leg
value shares and import contents, $`0.0429`$, $`0.0825`$ and $`0.0062`$,
so a dollar of resource exports carries less import content than a
dollar of the others (disclosure 54). The target and the equation are
``` math
\begin{align}
m^{*}_t &= c_m + \beta_{m}\, iad_t + \gamma^{ne}_m\, rpm^{ne}_t + \gamma^{e}_m\, rpm^{e}_t
  + \chi_m\,\hat{y}^{nm,dem}_{t-1} + \varepsilon^{m*}_t,
\label{eq:dd_trade_m_target}\\
\Delta m_t &= \frac{g_m}{100} + \beta^{m}_{ec}\bigl(m^{*}_{t-1} - m_{t-1}\bigr)
  + \beta^{m}_{1}\Bigl(\Delta m_{t-1} - \frac{g_m}{100}\Bigr) + \bigl(\Delta iad_t - g^{iad}_t\bigr) + \varepsilon^{m}_t ,
\label{eq:dd_trade_m}
\end{align}
```
where $`m_t = \ln M_t`$ (`AU_M`); $`rpm^{ne}_t`$ and $`rpm^{e}_t`$
(`AU_RPM_NE_GAP`, `AU_RPM_E_GAP`) are the non-energy and energy import
prices relative to the non-mining value-added price, each divided by
100; $`\hat{y}^{nm,dem}_t`$ (`AU_YHAT_NM_DEM`) is the non-mining demand
gap; and $`g^{iad}_t`$ (`AU_G_IAD`) is the index’s exogenous history
growth. Demand growth therefore passes into imports one-for-one in the
short run, measured as a deviation from its trend.

The unit long-run elasticity on the index, `au_m_abs` $`= 1`$, is
imposed as a theory target. A free levels regression on the weighted
index returns about $`1.10`$, but the block report notes that this
regression of one integrated log series on another gives a scale, not a
test. The relative-price loadings are derived from the reference’s
import-price elasticities and the energy/non-energy weights:
`au_gamma_m_ne_w` $`= -0.7935`$ and `au_gamma_m_e_w` $`= -0.0150`$. A
dearer import lowers desired imports. The cyclical loading `chi_m_cyc_w`
$`= 0.857633`$ is the reference’s cyclical import coefficient divided by
the non-mining output weight, so that it applies to the non-mining
demand gap. The speed `au_ecm_pac_m` $`= 0.1515`$ and the lag
`au_m_pac_L1` $`= 0.1455`$ are estimated jointly by OLS in the
equation’s form over 1995Q1–2026Q2 ($`T = 124`$) and adopted under the
project’s rule ($`|t| \ge 1.96`$ against zero): the speed at
$`t = 3.59`$ (s.e. $`0.042`$) and the lag at $`t = 2.21`$. The speed
differs from the reference’s $`0.048`$ at the five per cent level
($`t = 2.45`$ against it); the lag cannot be distinguished from the
reference’s $`0.0804`$ ($`t = 0.99`$). The target constant is estimated
by OLS as a normalisation. Two simplifications are disclosed: the energy
import *volume* is folded into one aggregate series, though energy and
non-energy import *prices* are separate and combine at the ABS import
shares (Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>); and there are no within-component
import intensities. The import price also enters household income: the
consumption target reads actual real after-tax income, deflated by a
consumption deflator that carries import prices, so a change in the
terms of trade reaches households through real income
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>; disclosure 49).

## The external position

The external accounts are kept in deviations, as in the reference, and
the NFA stock integrates them. The target-relative trade-balance gap
(`AU_TB_GAP`, per cent of GDP) is the excess of exports over their
target less the excess of imports over theirs, each weighted by its
nominal share, plus a valuation term on resource exports when commodity
prices are above trend and the export receipts that pay the foreign
owners of mining at the equilibrium Australian-dollar commodity price:
``` math
\begin{equation}
\begin{aligned}
tb_t = {} & 100\Bigl[s^{x}_t\bigl(1 - e^{\,x^{*}_t - x_t}\bigr) - s^{m}_t\bigl(1 - e^{\,m^{*}_t - m_t}\bigr)\Bigr]
  + 100\, s^{x}_t\, e^{\,x^{*}_t - x_t}\, w^{res}_x\bigl(1 - e^{\,\bar{p}^{com}_t - p^{com}_t}\bigr) \\
  & + 100\,\phi_{fo}\, w^{qn}_{\mathrm{m}}\bigl(\bar{p}^{com,aud}_t - \bar p^{com,aud}_{norm}\bigr) + \varepsilon^{tb}_t,
\end{aligned}
\label{eq:dd_trade_tb}
\end{equation}
```
where $`s^x_t, s^m_t`$ (`AU_SHE_X`, `AU_SHE_M`) are nominal expenditure
shares and $`x^{*}_t`$ (`AU_X_O`) is the log of the sum of the three
export targets. This gap is reported, but the stock does not accumulate
it. In the current account it is replaced, in deviations from a
reference path that is zero on history and on the no-shock path, by the
nominal trade balance, $`tbn_t = 100\,(s^x_t - s^m_t)`$ (`AU_TBN_GDP`):
``` math
\begin{equation}
tb^{e}_t = tb_t + \bigl(tbn_t - tb_t - tbn^{ref}_t\bigr),
\label{eq:dd_trade_tbeff}
\end{equation}
```
(`AU_TB_EFF`), so that a consumption boom that lowers the nominal trade
balance lowers net foreign assets. The primary-income outflow gap
(`AU_INC_OUT_GAP`) is the income of the foreign owners of mining plus
net interest on the stock:
``` math
\begin{equation}
\begin{aligned}
io_t &= o_t + \bigl(o^{n}_t - o_t - o^{ref}_t\bigr) - \frac{(i_{ss} + tp_{ss})\,\chi_{nfa}}{100}\, f_{t-1} + \varepsilon^{io}_t, \\
o_t &= \phi_{fo}\, w^{qn}_{\mathrm{m}}\Bigl[100\bigl(p^{com,aud}_t - \bar p^{com,aud}_{norm}\bigr) + 100\,\mathit{bw}_t + 100\,\hat{q}^{\mathrm{m}}_t\Bigr], \\
o^{n}_t &= 100\,\phi_{fo}\Bigl[(1-\chi_{cit})\,\frac{GOS^{\mathrm{m}}_t - \delta_{\mathrm{m}}\,P^{k}_t K^{\mathrm{m}}_{t-1}}{Y^{n}_t}
  - \chi_{roy}\,\frac{V^{\mathrm{m}}_{t-1}}{Y^{n}_{t-1}}\Bigr] - \mathit{ct}_t,
\end{aligned}
\label{eq:dd_trade_inc}
\end{equation}
```
where $`p^{com,aud}_t`$ (`AU_PCOM_AUD_EQ`) is the US-dollar commodity
price converted at the equilibrium real exchange rate and the US-dollar
cross-rate wedge, $`\bar{p}^{com,aud}_t`$ (`AU_PCOM_AUD_BAR`) in
equation <a href="#eq:dd_trade_tb" data-reference-type="eqref"
data-reference="eq:dd_trade_tb">[eq:dd_trade_tb]</a> the same conversion
of its trend, and $`\bar p^{com,aud}_{norm}`$ (`au_pcom_aud_norm`) a
launch normalisation; $`\mathit{bw}_t`$ is the deviation of the world
bulk-price wedge from its reference (`AU_PBW_DEV`); and $`o^{n}_t`$
(`AU_OWN_N`) is the foreign owners’ share of the sector layer’s mining
gross operating surplus, net of depreciation of the mining capital stock
$`K^{\mathrm{m}}`$ at `au_delta_k_m` $`= 0.0154`$ a quarter valued at
the investment price $`P^{k}_t`$, of company tax and of royalties, as a
share of nominal GDP. The last term $`\mathit{ct}_t`$ is the foreign
owners’ share of a change in the company-tax rate, which the owners of
capital pay (disclosure 78). The term in brackets, in deviations from a
reference path that is zero on history and on the no-shock path, makes
the outflow follow the owners’ income as the nominal sector accounts
measure it; the commodity-price form $`o_t`$ is kept for the receipts in
$`tb_t`$ and on history. The current-account gap is
$`ca_t = tb^{e}_t - io_t`$ (`AU_CA_GAP`). The NFA ratio $`f_t`$
(`AU_NFA_GDP`, per cent of quarterly GDP) accumulates it, is diluted by
nominal growth and revalues with the total real exchange rate:
``` math
\begin{equation}
f_t = (1-\theta_{nfa})\, f_{t-1} + tb^{e}_t - io_t + \kappa_{rev}\bigl(\hat{s}_t + \bar{s}_t - \hat{s}_{t-1} - \bar{s}_{t-1}\bigr)
  + \varepsilon^{f}_t .
\label{eq:dd_trade_nfa}
\end{equation}
```
On history the external accounts are ABS balance-of-payments data in per
cent of quarterly GDP: $`f_t`$ is net foreign assets less their sample
mean, its anchor their HP trend, and the trade and primary-income gaps
the seasonally adjusted balances less their HP trends. The anchor
(`AU_NFA_BAR`) decays at its own rate, with a residual that carries the
data’s trend on history and is zero in simulation:
``` math
\begin{equation}
\bar{f}_t = \bar{f}_{t-1}\Bigl(1 - \theta_{nfa} + \frac{\chi_{nfa}(i_{ss}+tp_{ss})}{100}\Bigr) + \varepsilon^{\bar f}_t.
\label{eq:dd_trade_nfabar}
\end{equation}
```
Because the export receipts that pay the foreign owners are counted in
$`tb_t`$ and the anchor carries no commodity leg, residents spend only
their own share of a commodity windfall, and a move in the
Australian-dollar commodity price does not by itself drive net foreign
assets down (disclosure 63). The dilution `au_theta_nfa` $`= 0.0118`$ a
quarter is the accounting dilution of a ratio to nominal GDP. The other
coefficients are ported from the reference: `au_chi_nfa_i` $`= 0.5`$,
`au_phi_fo` $`= 0.7`$ (the foreign-owned share of mining), `au_wqn_m`
$`= 0.118`$, `au_nfa_reval` $`= 0.45`$, $`i_{ss} = 1.0491`$ and
$`tp_{ss} = 0.3`$ per cent a quarter. The company-tax and royalty rates
$`\chi_{cit} = 0.1208`$ and $`\chi_{roy} = 0.0988`$ in
equation <a href="#eq:dd_trade_inc" data-reference-type="eqref"
data-reference="eq:dd_trade_inc">[eq:dd_trade_inc]</a>
(`au_chi_cit_gos`, `au_chi_roy_vn`) are the fiscal block’s
resource-revenue rates, the same ones that put the public share of a
commodity gain into government revenue. A gross-national-income gap
(`AU_GNI_GAP`) is reported alongside.

Two forces pull the stock back. The first is the dilution
$`\theta_{nfa}`$, the slow root of the external accounts. The second
runs through households: the shortfall of net foreign assets from their
anchor enters the consumption target inside one private net-worth
aggregate, at the stock propensity `au_c_nfa` $`= 0.0197`$, as in AUS-M
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>; disclosure 93). The
exchange-rate law carries no external-position leg: it was not
identified on Australian data and the Reserve Bank’s small-model
exchange-rate equations carry none (disclosure 92). External balance is
therefore slow. After a permanent commodity rise net foreign assets fall
well below their no-shock path, because the equilibrium real exchange
rate is calibrated on internal balance and external balance is the
residual (Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). After several temporary
shocks the stock is still moving at 250 years in R0: $`+0.95`$ per cent
of quarterly GDP after the government-spending shock, $`-2.39`$ after
the inflation-target shock and $`+0.78`$ after the term-premium shock
(disclosure 98). Fiscal-sustainability and NFA paths beyond about ten
years are listed as not fit for use (`KNOWN_LIMITATIONS`).

## The exchange rate

#### The real gap.

The real exchange rate takes FR-BDF’s form : its level is set by the
discounted sum of expected real interest-rate differentials. We write
that relation as a partial adjustment at the persistence of the Reserve
Bank’s error-correction model of the real rate (Hambur et al., RBA RDP
2015-12; Chapman et al., RBA Bulletin, December 2018), together with a
short-run commodity-cycle leg and a persistent premium. The total real
rate is $`q_t = \hat{s}_t + \bar{s}_t`$; the law is written for the gap
$`\hat{s}_t`$ in per cent, in all three regimes:
``` math
\begin{align}
\hat{s}_t &= \rho_s\,\hat{s}_{t-1} - (1-\rho_s)\,\widetilde{\mathcal{PV}}^{r}_t - \beta^{tot}_s\bigl(p^{com}_t - \bar{p}^{com}_t\bigr) + u^{s}_t ,
\label{eq:dd_trade_sgap}\\
u^{s}_t &= \rho_{u}\, u^{s}_{t-1} + \varepsilon^{s}_t ,
\label{eq:dd_trade_sprem}
\end{align}
```
where $`\widetilde{\mathcal{PV}}^{r}_t`$ (`AU_PV_FRB`) is the expected
real interest differential, discounted and in gap form, and $`u^s_t`$
(`AU_S_PREM`) is the premium. The persistence `au_s_rho` $`=`$
`au_fr_rho` $`= 0.775`$ is set by ruling to match the Reserve Bank’s
estimated speed of adjustment; the free estimate on the gap history is
slower. A higher expected domestic real rate appreciates the currency,
and so does a commodity price above its trend. The commodity-cycle
loading `au_s_tot` $`= 3`$ is the reference’s coefficient carried
through the unit bridges between the fraction-class commodity gap and
the per-cent-class exchange-rate gap: a 10 per cent cyclical commodity
gap appreciates the real rate 0.3 per cent in the quarter. On history
the commodity price and its trend are the same series, so the leg is
zero there and moves only in scenarios: a 10 per cent rise held for
eight quarters appreciates the real rate 0.28 per cent at Q1 and 1.28
per cent at Q9 in R0 (disclosure 104). The premium’s persistence
`au_sp_rho` $`= 0.4598`$ (s.e. $`0.078`$) is estimated by OLS on the
law’s history residual (disclosure 95). The law has no
inflation-differential leg, whose estimate on the real trade-weighted
index has the opposite sign to the reference’s, no external-position leg
(Section <a href="#sec:dd_trade_external" data-reference-type="ref"
data-reference="sec:dd_trade_external">9.3</a>) and no long-rate leg:
the reference’s real long-rate differential is not significant in the
law on Australian data, so term-premium shocks barely move the currency
(disclosures 24 and 92).

#### Expectations: the real interest differential and the belief partner.

In MCE and HY, where financial markets are forward-looking, the sum is
the model-consistent recursion
``` math
\begin{equation}
\widetilde{\mathcal{PV}}^{r}_t = \Bigl[\bigl(\hat{\imath}_t - \hat{\imath}^{us}_t\bigr) - \bigl(\hat{\pi}^{tar}_{t+1} - \hat{\pi}^{us}_{t+1}\bigr)
  - r^{ref}_t\Bigr] + 0.92\,\widetilde{\mathcal{PV}}^{r}_{t+1},
\label{eq:dd_trade_pvfrb}
\end{equation}
```
where $`\hat{\imath}_t`$ (`AU_I_GAP`) is the policy-rate gap,
$`\hat{\imath}^{us}_t = i^{us}_t - \bar\imath^{us}_t`$ the US rate’s
gap, $`\hat{\pi}^{tar}_t`$ (`AU_PI_GAP_TAR`) domestic inflation against
the target path and $`\hat{\pi}^{us}_t`$ (`AU_PI_US_GAP`) the US
inflation gap, all in per cent a quarter, so the sum is in per cent. The
reference flow $`r^{ref}_t`$ (`X_AU_FRBREF`) makes the sum zero on
history and on the regime’s own no-shock path, so the recursion is in
gap form; its terminal condition is the closed form of a flat flow, the
flow’s terminal value divided by $`1-0.92`$
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). The discount 0.92 is the
reference’s. In R0 the same object is a fixed linear combination of this
quarter’s states, whose coefficients are the discounted forecasts of the
reference’s belief companion, written into the equation as literals,
less the US rate’s gap and the sum’s reference path. Four states enter
as their live values: the policy-rate gap, with a loading of 6.24, so
R0’s exchange rate responds to the path the policy rule actually takes,
the US inflation gap, import-price inflation and the cyclical growth of
commodity prices. The remaining states are the insulated belief VAR’s
shadows (the `AU_BS_*` states), among them the US output gap, whose
loading is derived in closed form from the model’s own US rule and
inflation law (disclosure 101).
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a> sets the recursion beside the
model’s other expectation terms. The exchange rate has a belief partner,
$`b^{s}_t = 0.775\, b^{s}_{t-1} + \varepsilon^{bs}_t`$ (`AU_BS_S_GAP`),
which an exchange-rate shock fires together with $`\varepsilon^s_t`$; it
enters the R0 sum and the other belief present values, among them the
ten-year yield’s
(Section <a href="#sec:dd_fiscal_monetary_tenyear" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary_tenyear">10.3.1</a>). Beliefs are
partnered on the policy rate and the exchange rate only (disclosure 8).

#### The equilibrium rate.

The equilibrium real exchange rate $`\bar{s}_t`$ (`AU_S_BAR`) is the
commodity-price trend, in two parts, plus a trade term, world demand
relative to home supply:
``` math
\begin{align}
\bar{s}_t &= -100\,\theta_{rer,com}\bigl(\bar{p}^{com}_t - \bar p^{com}_{norm}\bigr) - 100\,\theta_{pc}\, pc_t
  - 100\,\theta_{feer}\, feer_t,
\label{eq:dd_trade_sbar}\\
pc_t &= \rho_{pc}\, pc_{t-1} + (1-\rho_{pc})\, d^{com}_t, \qquad d^{com}_t = d^{com}_{t-1} + \Delta\bar{p}^{com}_t + \varepsilon^{d}_t,
\label{eq:dd_trade_pcib}\\
feer_t &= \rho_{wd}\, feer_{t-1} + (1-\rho_{wd})\Bigl[\bigl(wdr^{dd}_t - \bar{wdr}^{dd}_t\bigr)
  - \bigl(\ell^{e}_t - q^{\mathrm{m},tr}_t - \bar{\ell}^{e}_t\bigr) - (1-\omega_{qm})\bigl(q^{\mathrm{m},tr}_t - q^{\mathrm{m},ref}_t\bigr)\Bigr].
\label{eq:dd_trade_feer}
\end{align}
```
The first part, $`\theta_{rer,com}`$ (`au_theta_rer_com` $`= 0.214`$,
ported) on the log commodity trend less its sample mean
$`\bar p^{com}_{norm}`$ (`au_pcom_norm`), moves at once. The second,
$`pc_t`$ (`AU_PCIB_L`), smooths the change of the commodity trend since
the launch, $`d^{com}_t`$ (`AU_PCDV_L`, zero on history), at
`au_pcib_rho` $`= 0.944`$, a three-year half-life, with loading
`au_pcib_theta` $`= 0.1856`$. Both are calibrated: the speed because the
forward-solution checks fail at a seven-year half-life, the loading at
the value that returns R0’s unemployment gap to zero in the long run
after a permanent commodity rise. The long-run commodity elasticity of
the real rate is therefore about 0.40, equal to a levels regression of
the real trade-weighted index on commodity prices and below the Reserve
Bank’s published estimates of 0.60 to 0.98 (disclosure 92). The policy
rule is proportional and the neutral rate is not modelled, so this
calibration makes the equilibrium real rate the model’s long-run
clearing device for non-mining demand after a terms-of-trade shift.

The trade term $`feer_t`$ (`AU_FEER_L`) is a fundamental-equilibrium
(FEER) leg. It reads world demand de-drifted by world trend growth,
$`wdr^{dd}_t`$ (`AU_WDR_DD`), relative to domestic effective labour net
of the exogenous mining-output trend,
$`\ell^{e}_t - q^{\mathrm{m},tr}_t`$ (`AU_ELS_L`, `AU_QM_TREND`); their
references $`\bar{wdr}^{dd}_t`$ (`AU_WDR_DD_BAR`) and
$`\bar{\ell}^{e}_t`$ (`AU_ELSQ_BAR`), exogenous, equal them on history
and are held at their launch values on the projection, so the leg is
zero on history and on the no-shock path. The coefficient
`au_theta_feer` $`= 0.5895`$ is *derived*: it is the Marshall–Lerner
condition at internal balance, computed from the trade elasticities the
model carries from the reference, and gives a 0.59 per cent appreciation
per one per cent of world demand; the smoothing `au_rho_wdrcap`
$`= 0.9`$ is ported. Because the leg reads relative supply, a global
productivity rise leaves the real rate unchanged and a home-only one
depreciates it (disclosure 62). The last term reads a step in mining
capacity at a weight of $`\omega_{qm}`$ (`au_feer_qm` $`= 0.186`$), not
one for one, because mining capacity is not the whole economy’s supply;
the weight is calibrated as the value at which long-run net foreign
assets do not move after such a step, and the term is zero on every
standard shock (disclosure 85).

Four further legs are coded in $`\bar{s}_t`$ with zero weight: public
absorption, private demand, a separate world-demand term and a leaky
integral of the policy-rate spread. With non-zero weights they would
also restore internal balance after permanent shifts in public and
private demand; FR-BDF, ECB-BASE, ECB-(RE)BASE and the Reserve Bank’s
small model pose no such shift to their exchange rates, and the model
follows them. The cost is a small standing unemployment gap, with
inflation slightly off target, after a permanent shift in public or
private demand (disclosure 98). These equilibrium legs depart from the
class in a further way: ECB-MC has no exchange rate of its own, and
ECB-BASE’s equilibrium real rate is a constant .

#### The nominal rate.

The nominal effective exchange rate $`e_t`$ (`AU_E_L`, a rise is a
depreciation) is the level at which the price-deflated real rate equals
the real rate of
equation <a href="#eq:dd_trade_sgap" data-reference-type="eqref"
data-reference="eq:dd_trade_sgap">[eq:dd_trade_sgap]</a>:
``` math
\begin{equation}
\Delta e_t = \Delta\bar{s}_t + \Delta\hat{s}_t + \Delta p^{nm,cyc}_t - \Delta p^{cm,f}_t + \varepsilon^{e}_t,
\qquad p^{cm,aud}_t = p^{cm,f}_t + e_t,
\label{eq:dd_trade_e}
\end{equation}
```
with $`p^{cm,f}_t`$ (`AU_PCM_F_L`) the foreign-currency competitor
price, so that $`\Delta rer^{pq}_t = \Delta q_t/100`$: the
price-deflated real rate and the real rate of the exchange-rate law are
one object, up to a launch constant, and $`\bar{s}_t`$ is the level
towards which it converges. The nominal rate carries no separate
purchasing-power-parity correction (disclosure 51). Two consequences are
disclosed. First, a scenario that conditions the exchange rate
conditions the real gap state $`\hat{s}_t`$, and with it the
price-deflated real rate; the nominal path follows from domestic and
foreign prices (disclosure 14). Second, on history $`\hat{s}_t`$ is the
real trade-weighted index the Reserve Bank publishes (table F15) net of
$`\bar{s}_t`$, and $`e_t`$ is the nominal trade-weighted index.

## Commodity prices

World commodity prices (US dollars, log) have a trend and a cycle. The
trend $`\bar{p}^{com}_t`$ (`AU_PCOM_BAR`) is a random walk driven by the
permanent terms-of-trade shock. The level $`p^{com}_t`$ (`AU_PCOM_L`)
returns to it at rate $`\lambda_{com}`$, and its cyclical growth
$`\Delta p^{com,c}_t`$ (`AU_DPCOM`) reads the US cycle and a Chinese
demand gap $`\hat{c}^{cn}_t`$ (`AU_CN_GAP`):
``` math
\begin{equation}
\begin{aligned}
\bar{p}^{com}_t &= \bar{p}^{com}_{t-1} + \varepsilon^{\bar p}_t, \qquad
p^{com}_t = p^{com}_{t-1} + \Delta p^{com,c}_t - \lambda_{com}\bigl(p^{com}_{t-1} - \bar{p}^{com}_{t-1}\bigr) + \varepsilon^{step}_t,\\
\Delta p^{com,c}_t &= \rho_{com}\,\Delta p^{com,c}_{t-1} + b_{us}\frac{\hat{y}^{us}_t}{100} + b_{cn}\frac{\hat{c}^{cn}_{t-1}}{100} + \varepsilon^{com}_t,
\qquad \hat{c}^{cn}_t = \rho_{cn}\,\hat{c}^{cn}_{t-1} + \varepsilon^{cn}_t .
\end{aligned}
\label{eq:dd_trade_pcom}
\end{equation}
```
The step $`\varepsilon^{step}_t`$ lets a permanent shock move the
realised price with its trend in the same quarter, as the class table’s
permanent arm does. All six coefficients are ported from the reference:
`au_lambda_pcom` $`= 0.1`$, `au_rho_pcom` $`= 0.3839`$, `au_b_us_pcom`
$`= 0.2895`$, `au_b_cn_pcom` $`= 1.0014`$ and `au_rho_cn` $`= 0.365`$,
together with the US gap’s own persistence `au_lambda_q_us`
$`= 0.8057`$. Of these, $`\rho_{com}`$, $`b_{cn}`$ and $`\rho_{cn}`$
were estimated in the reference; the others are recorded there without a
stated source. Commodity prices reach the rest of the model through
several channels. The trend moves the equilibrium real rate in its two
parts, and the cycle moves the gap law
(equations <a href="#eq:dd_trade_sgap" data-reference-type="ref"
data-reference="eq:dd_trade_sgap">[eq:dd_trade_sgap]</a>
and <a href="#eq:dd_trade_sbar" data-reference-type="ref"
data-reference="eq:dd_trade_sbar">[eq:dd_trade_sbar]</a>). The level
drives mining investment’s cash-flow target, whose expectation reads the
equilibrium rate’s parts
(Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>). The level also sets the
mining value-added price and the export deflators
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), and through them nominal mining
value added, whose surplus pays the foreign owners
(equation <a href="#eq:dd_trade_inc" data-reference-type="ref"
data-reference="eq:dd_trade_inc">[eq:dd_trade_inc]</a>) and, through
company tax and royalties, the government; the public share of the gain
reaches households through the budget (disclosure 77), and the fuel and
import-price chain carries the rest
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>).

#### The commodity-to-AUD channel.

After a permanent 10 per cent rise in commodity prices the real exchange
rate appreciates 2.25 per cent in the first quarter in R0 (2.28 in MCE,
2.29 in HY), an impact elasticity of about 0.22. Most of the impact is
the first part of the equilibrium rate, which moves at once; the slower
part then adds nearly as much again over the following years, and the
real rate settles about 4.0 per cent stronger. The impact sits at the
lower edge of the 0.22–0.27 range that reduced-form regressions of the
index on commodity prices give on Australian data for the trade-weighted
index; that range is for the nominal index, and the model’s nominal and
real impacts differ by the quarter’s relative inflation. The long-run
appreciation lies well outside the class band of 1.0 to 1.5 per cent, by
about 2.5 percentage points beyond its far edge, and beyond the
reference’s own long-run response of about 2.1 per cent. It is the size
that the internal-balance calibration of the slower part requires, and
it matches the levels regression on Australian data while sitting below
the Reserve Bank’s published long-run elasticities. We therefore
disclose it rather than tune it back into the band.[^7]

## Key responses

Table <a href="#tab:dd_trade_responses" data-reference-type="ref"
data-reference="tab:dd_trade_responses">11</a> reports the three
open-economy shocks of the class table. Responses are peaks, or troughs,
in per cent deviation from the no-shock path, and MCE and HY are
reported as differences from their own no-shock paths. The class bands
are comparisons, not requirements.

<div id="tab:dd_trade_responses">

<table>
<caption>Open-economy responses in the three regimes (peak or trough,
quarter in brackets)</caption>
<thead>
<tr>
<th style="text-align: left;">Variable</th>
<th style="text-align: right;">R0</th>
<th style="text-align: right;">MCE</th>
<th style="text-align: right;">HY</th>
<th style="text-align: left;">Class band</th>
</tr>
</thead>
<tbody>
<tr>
<td colspan="5" style="text-align: left;"><em>Exchange rate: 10%
appreciation on impact</em></td>
</tr>
<tr>
<td style="text-align: left;">Exports (%)</td>
<td style="text-align: right;"><span class="math inline">−1.12</span>
(Q5)</td>
<td style="text-align: right;"><span class="math inline">−1.10</span>
(Q5)</td>
<td style="text-align: right;"><span class="math inline">−1.12</span>
(Q5)</td>
<td style="text-align: left;"><span
class="math inline">[−3.55,  − 2.25]</span></td>
</tr>
<tr>
<td style="text-align: left;">Imports (%)</td>
<td style="text-align: right;"><span class="math inline">+2.43</span>
(Q6)</td>
<td style="text-align: right;"><span class="math inline">+2.35</span>
(Q6)</td>
<td style="text-align: right;"><span class="math inline">+2.46</span>
(Q6)</td>
<td style="text-align: left;"><span
class="math inline">[−2.05, 1.2]</span></td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: right;"><span class="math inline">−1.32</span>
(Q6)</td>
<td style="text-align: right;"><span class="math inline">−1.32</span>
(Q5)</td>
<td style="text-align: right;"><span class="math inline">−1.30</span>
(Q6)</td>
<td style="text-align: left;"><span
class="math inline">[−1.42,  − 0.30]</span></td>
</tr>
<tr>
<td style="text-align: left;">Real exchange rate (%)</td>
<td style="text-align: right;"><span class="math inline">−12.28</span>
(Q2)</td>
<td style="text-align: right;"><span class="math inline">−12.20</span>
(Q2)</td>
<td style="text-align: right;"><span class="math inline">−12.26</span>
(Q2)</td>
<td style="text-align: left;">—</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: right;"></td>
<td style="text-align: right;"></td>
<td style="text-align: right;"></td>
<td style="text-align: left;"></td>
</tr>
<tr>
<td style="text-align: left;">Exports (%)</td>
<td style="text-align: right;"><span class="math inline">+0.27</span>
(Q17)</td>
<td style="text-align: right;"><span class="math inline">+0.26</span>
(Q16)</td>
<td style="text-align: right;"><span class="math inline">+0.27</span>
(Q17)</td>
<td style="text-align: left;"><span
class="math inline">[0.34, 0.95]</span></td>
</tr>
<tr>
<td style="text-align: left;">Imports (%)</td>
<td style="text-align: right;"><span class="math inline">+0.30</span>
(Q200)</td>
<td style="text-align: right;"><span class="math inline">+0.33</span>
(Q140)</td>
<td style="text-align: right;"><span class="math inline">+0.31</span>
(Q160)</td>
<td style="text-align: left;"><span
class="math inline">[0.43, 0.565]</span></td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: right;"><span class="math inline">−0.02</span>
(Q200)</td>
<td style="text-align: right;"><span class="math inline">+0.04</span>
(Q4)</td>
<td style="text-align: right;"><span class="math inline">+0.04</span>
(Q4)</td>
<td style="text-align: left;"><span
class="math inline">[0.105, 0.21]</span></td>
</tr>
<tr>
<td style="text-align: left;">Real exchange rate (%)</td>
<td style="text-align: right;"><span class="math inline">−0.57</span>
(Q88)</td>
<td style="text-align: right;"><span class="math inline">−0.57</span>
(Q43)</td>
<td style="text-align: right;"><span class="math inline">−0.57</span>
(Q55)</td>
<td style="text-align: left;">—</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: right;"></td>
<td style="text-align: right;"></td>
<td style="text-align: right;"></td>
<td style="text-align: left;"></td>
</tr>
<tr>
<td style="text-align: left;">Exports (%)</td>
<td style="text-align: right;"><span class="math inline">+0.86</span>
(Q200)</td>
<td style="text-align: right;"><span class="math inline">+1.01</span>
(Q83)</td>
<td style="text-align: right;"><span class="math inline">+1.10</span>
(Q80)</td>
<td style="text-align: left;">—</td>
</tr>
<tr>
<td style="text-align: left;">Imports (%)</td>
<td style="text-align: right;"><span class="math inline">+2.56</span>
(Q117)</td>
<td style="text-align: right;"><span class="math inline">+2.57</span>
(Q63)</td>
<td style="text-align: right;"><span class="math inline">+2.55</span>
(Q125)</td>
<td style="text-align: left;">—</td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: right;"><span class="math inline">+0.46</span>
(Q200)</td>
<td style="text-align: right;"><span class="math inline">+0.49</span>
(Q75)</td>
<td style="text-align: right;"><span class="math inline">+0.53</span>
(Q87)</td>
<td style="text-align: left;"><span
class="math inline">[0.33, 0.35]</span></td>
</tr>
<tr>
<td style="text-align: left;">Real exchange rate (%)</td>
<td style="text-align: right;"><span class="math inline">−3.99</span>
(Q200)</td>
<td style="text-align: right;"><span class="math inline">−4.07</span>
(Q81)</td>
<td style="text-align: right;"><span class="math inline">−4.01</span>
(Q145)</td>
<td style="text-align: left;"><span
class="math inline">[−1.5,  − 1.0]</span></td>
</tr>
</tbody>
</table>

</div>

Source: `auspac/probes/class_table_report.txt`. MCE is the table’s PF
column. Q200 is the R0 horizon; Q160 in MCE and HY is the forward
window’s boundary. A negative real exchange rate is an appreciation.

*Exchange-rate appreciation.* The class table sets the shock to a 10 per
cent appreciation on impact; the premium’s persistence deepens it to
about 12.3 per cent in the second quarter in every regime. Exports fall
about 1.1 per cent, outside the class band and about 1.1 percentage
points short of its near edge, because only non-resource exports respond
to the exchange rate, through the competitiveness term of their target
at the estimated elasticity and speed; resource exports follow capacity
and farm exports follow farm output. GDP falls about 1.3 per cent,
inside its band. Imports rise about 2.4 per cent, above a band that is
split on sign by about 1.2 percentage points: the relative-price terms
of the import target respond to cheaper imports by more than
import-weighted demand falls. Year-ended CPI inflation falls 0.94
percentage points in R0 and HY and 1.09 in MCE, past the band’s edge of
$`-0.80`$; unemployment rises 0.57 to 0.94 percentage points, above the
class value of 0.35; and the policy rate is cut by 0.73 to 0.93
percentage points, beyond the band’s floor of $`-0.28`$. Consumption
($`-0.28`$ to $`-0.31`$ per cent) and business investment ($`-1.25`$ to
$`-1.34`$ per cent) lie inside their bands.

*World demand.* A permanent one per cent rise in world demand raises
exports by about 0.27 per cent, below the class band’s lower edge of
0.34. The FEER leg appreciates the real exchange rate by about 0.57 per
cent, so the rise is a demand shock that the exchange rate partly
offsets, and resource exports, set by capacity, do not take part. GDP
peaks at about 0.04 per cent at Q4 in MCE and HY, less than half the
band’s lower edge of 0.105 (disclosure 12). In R0 GDP rises about 0.02
per cent in the first quarter and ends about $`-0.02`$ per cent at the
horizon, which the table reports as the larger move. Imports rise about
0.3 per cent, below the band. Business investment falls slightly
($`-0.10`$ to $`-0.14`$ per cent), short of a positive band in every
regime.

*Commodity prices.* A permanent 10 per cent rise in commodity prices
appreciates the real exchange rate by about 2.25 per cent on impact and
about 4.0 per cent in the long run, outside the class band of
$`[-1.5,\,-1.0]`$
(Section <a href="#sec:dd_trade_commodity" data-reference-type="ref"
data-reference="sec:dd_trade_commodity">9.5</a>). Exports first fall, by
about 0.25 to 0.29 per cent around Q3–Q4, as the appreciation crowds out
non-resource exports; they then rise by about 0.9 to 1.1 per cent as
mining capacity builds and is exported in full. GDP first falls in R0
and HY (about $`-0.17`$ per cent at Q5) and then rises to about 0.5 per
cent, beyond the upper edge of the class band; unemployment rises by up
to 0.10 percentage points before it closes. Quarterly CPI inflation
rises 0.14 percentage points in the first quarter in every regime;
year-ended inflation then falls to about $`-0.21`$ percentage points
around Q11 in R0 and HY, while MCE’s largest move is the early rise of
0.15, outside the band of 0.01 to 0.10 in all three. The policy rate
falls slightly in MCE and HY, against a band that has it rising.
Consumption (about $`+1.0`$ per cent) and business investment ($`+2.4`$
to $`+2.7`$ per cent) lie inside their bands.

## Disclosed limitations

The model’s readiness matrix lists exchange-rate, terms-of-trade,
world-demand and import-price scenarios as *not fit*: after a permanent
commodity rise GDP and the real exchange rate lie outside their bands,
and world demand delivers well under the class’s GDP effect
(`auspac/KNOWN_LIMITATIONS.md`). The disclosures that bear on this
section are: world demand below the class GDP effect, from capacity-set
resource exports and the FEER appreciation (12); the exchange-rate leg
of a scenario conditioning the real gap state, not a nominal path (14);
the missing long-rate leg (24); farm exports on farm output (52); the
import index’s export leg (54); the export closure on relative supply
(62); the commodity windfall and net foreign assets (63); the
mining-capacity weight in the equilibrium rate (85); the slower
commodity part and the legs removed from the gap law (92); net foreign
assets in the consumption target (93); FR-BDF’s form of the exchange
rate and its estimated premium (95); the equilibrium legs that carry
zero weight and their cost (98); the US output gap’s loading in the
backward sum (101); and the commodity-cycle leg (104). The trade block’s
error-correction speeds are estimated on Australian data: the
resource-export speeds on an identity-targeted equation the reference
did not have, the farm-export speeds on their own host, and the
non-resource and import speeds in the reference’s form. The exchange
rate’s persistence is set by ruling at the Reserve Bank’s estimate and
its premium’s persistence is estimated; the slower commodity part, its
speed and the mining-capacity weight are calibrated.

## Relation to the feature reference

The dd model keeps the reference’s open-economy architecture, described
in Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>. It keeps growth-form export and
import ECMs; the import-content-weighted demand index with an imposed
unit elasticity; the exchange-rate belief partner; the commodity
trend–cycle laws and the commodity-cycle loading of the exchange rate;
non-resource competitiveness measured as the price-deflated real
exchange rate; and the trade-balance, income-outflow and NFA accounts
with stock error correction. It changes these things. The single export
equation is split into a resource equation, whose target is an
input–output identity on mining output and whose speeds are estimated, a
farm equation on farm output, and a non-resource equation whose
competitiveness elasticity, share trend and speeds are estimated, with
no domestic-supply leg and no foreign-cycle leg. Public investment and
the three export types enter the import index with their own weights.
The real exchange rate adjusts partially, at the Reserve Bank’s
persistence, towards FR-BDF’s discounted expected real interest
differential, with an estimated premium; the reference’s modified
uncovered-interest-parity loading, its inflation-differential leg and
its NFA leg carry no weight, and the nominal rate carries no separate
parity correction. The equilibrium real rate gains a slower commodity
part with a calibrated loading and a world-demand (FEER) leg read
relative to home supply, with a derived coefficient. Net foreign assets
accumulate the nominal trade balance and are diluted at the accounting
rate; the receipts that pay the foreign owners of mining are counted;
the owners are paid from the mining surplus net of depreciation, company
tax and royalties; the anchor’s commodity leg is gone; and households
read the external position in their net worth. It drops the reference’s
real long-rate leg in the exchange-rate law and the reference’s
aggregate export equation, with its domestic-absorption crowd-out, which
the resource identity delivers exactly.

# Fiscal and Monetary Policy

This section sets out the three blocks that close the demand loop
through policy and financial prices. The fiscal block (sixty-five
equations) carries government consumption and investment, public
capital, the general-government accounts with their tax instruments and
the debt-stabilising transfer rule; it also compiles the household
income and wealth chain
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>) and the non-market value-added
chain (Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>), described there. The policy block
(five equations) carries the inflation anchor and the two inflation
gaps; the policy rule is compiled with the financial block (thirty-four
equations), which also carries the ten-year yield and the term premium,
the mortgage, deposit and equity rates, the user cost of business
capital and a small block for United States inflation and interest
rates; its exchange-rate and external-account equations are described
with trade (Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

None of the three is a PAC host. Apart from the exchange rate’s present
values of the rate spread
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>), expectations enter these
blocks in one place, the ten-year yield, which reads a present value of
the policy rate in R0 — the current policy-rate gap and the belief VAR’s
other states — and the model-consistent policy-rate path in the forward
regimes
(Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>,
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). Rates are in per cent per quarter
in the equations and annualised in
Section <a href="#sec:dd_fiscal_monetary_responses" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary_responses">10.4</a>.
Table <a href="#tab:dd_fiscal_monetary_notation" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_notation">12</a> maps the
notation to the model’s names.

<div id="tab:dd_fiscal_monetary_notation">

| Notation | Model name | Description |
|:---|:---|:---|
| $`G_t`$, $`I^G_t`$ | `AU_G`, `AU_IG` | Government consumption and investment (volumes) |
| $`g^{*}_t`$ | `AU_G_O` | Target for $`\ln G_t`$ |
| $`q^{gc}_t`$, $`q^{g}_t`$ | `AU_QN_GC_TARGET`, `AU_QN_G_TARGET` | Potential anchors for $`G`$ and $`I^G`$ (logs) |
| $`k^g_t`$ | `AU_K_G_G` | Public-capital growth relative to trend |
| $`y^\star_t`$, $`\hat{y}_t`$ | `AU_YSTAR_L`, `AU_Y_GAP` | Log potential output; output gap (fraction) |
| $`\gamma_g`$, $`\gamma_y`$ | `au_g_g`, `au_g_y` | Balanced-growth drifts (per cent per quarter) |
| $`\tau^G_t`$ | `AU_TAU_G_GAP` | Net transfer-rate gap of general government (the debt stabiliser) |
| $`b^G_t`$, $`w^G_t`$ | `AU_B_G`, `AU_W_G_GAP` | Government net lending; net-worth gap (ratios to quarterly GDP) |
| $`\mathit{tr}^H_t`$ | `AU_TR_H_REAL_GAP` | Real household transfer-income gap |
| $`Y_t`$, $`Y^n_t`$ | `AU_YER`, `AU_YEN` | Real and nominal GDP |
| $`i_t`$ | `AU_I_GAP` | Policy-rate gap (per cent per quarter) |
| $`\pi_t`$, $`\bar{\pi}_t`$, $`\hat{\pi}_t`$ | $`100\Delta\ln`$`AU_PQ`, `AU_PIBAR`, `AU_PI_GAP` | Headline CPI inflation; its perceived anchor; the gap against it |
| $`\hat{\pi}^{tar}_t`$ | `AU_PI_GAP_TAR` | Inflation gap against the target path (the rule reads it) |
| $`u_t`$ | `AU_U_GAP` | Unemployment gap (percentage points) |
| $`\pi^{tar}_t`$, $`\pi^{e\!f\!f}_t`$ | `AU_PITAR_DEV`, `AU_PITAR_EFF` | Inflation-target deviation; its smoothed effective value |
| $`\bar{\imath}_t`$, $`i^{au}_t`$ | `AU_IBAR`, `AU_I_AU` | Nominal neutral anchor; the policy-rate level |
| $`i^{10}_t`$, $`tp_t`$ | `AU_I10Y_GAP`, `AU_TP_GAP` | Ten-year yield gap; term-premium gap |
| $`i^{lh}_t`$, $`r^{kb}_t`$ | `AU_I_LH`, `AU_RKB_GAP` | Mortgage rate; user cost of business capital (gap) |
| $`\hat{\pi}^{us}_t`$, $`i^{us}_t`$, $`tp^{us}_t`$ | `AU_PI_US_GAP`, `AU_I_US`, `AU_USTP_GAP` | US inflation gap; US policy rate; US term-premium gap |

Notation for the fiscal, policy and financial blocks

</div>

## Fiscal Policy

### Government consumption

Government consumption is treated as a policy instrument with a standard
long-run closure rather than as a behavioural block: it error-corrects
towards a target that keeps the government share of output stable, with
the drift written in percent and bridged to the log-difference by a
visible $`/100`$,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_g}
  \Delta\ln G_t = \frac{\gamma_g}{100} + b_{0,g}\,\bigl(g^{*}_{t-1} - \ln G_{t-1}\bigr)
    + b_{1,g}\,\Bigl(\Delta\ln G_{t-1} - \frac{\gamma_g}{100}\Bigr) + \varepsilon^{g}_t ,
\end{equation}
```
with $`b_{0,g}`$ = `au_ecm_pac_g` and $`b_{1,g}`$ = `au_g_pac_L1`. The
target is a constant plus a potential anchor,
$`g^{*}_t = c_g + s_g\,q^{gc}_t + \varepsilon^{g,o}_t`$ with the unit
long-run elasticity $`s_g`$ = `au_g_share` $`=1`$ imposed. The anchor
cumulates the growth of the potential of the output government
consumption buys, but a change in that potential relative to its
reference path is netted out again, so that in deviations the anchor
follows aggregate potential:
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_gctarget}
  q^{gc}_t = q^{gc}_{t-1} + \chi_{g}\,\Delta y^{\star,\mathrm{nmk}}_t + (1-\chi_{g})\,\Delta y^\star_t
    + \frac{\gamma_g-\gamma_y}{100}
    - \chi_g\,g_k\bigl(\Delta y^{\star,\mathrm{nmk}}_t - \Delta y^\star_t - \bar d^{\,k}_t\bigr),
\end{equation}
```
where $`\Delta y^{\star,\mathrm{nmk}}_t`$ (`AU_YSTAR_NMK_G`) is the
growth of non-market potential,
equation <a href="#eq:dd_fiscal_monetary_ystarnmk" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_ystarnmk">[eq:dd_fiscal_monetary_ystarnmk]</a>
below, $`\chi_g`$ = `au_chi_gnmk` $`=1`$ is a composition weight, not an
elasticity (government consumption is the purchaser of the
government-funded share of non-market output), $`\bar d^{\,k}_t`$
(`X_AU_GKREF`) is the reference path of the non-market wedge in
potential growth, and $`g_k`$ = `au_gk_on` $`=1`$ switches the netting
on. On history and on the no-shock path the anchor therefore cumulates
non-market potential; a shock to public capital, which moves non-market
potential (below), does not raise the anchor for government consumption.
The two drifts are equal, $`\gamma_g = \gamma_y = 0.5537`$ per cent per
quarter, so the drift wedge is zero and the government share of GDP is
constant on the balanced-growth path. The constant $`c_g`$
(`au_fisc_tar_const`) is a launch normalisation re-computed at each
vintage. There is no output-gap leg: government consumption does not
respond to the cycle, and the automatic stabilisers are carried by the
budget and the transfer rule below.

The error-correction speed $`b_{0,g} = 0.05`$ is carried from the
reference’s fiscal-demand rule. The anchor test fits
equation <a href="#eq:dd_fiscal_monetary_g" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_g">[eq:dd_fiscal_monetary_g]</a>
freely by OLS on 1995Q1–2026Q2 ($`T=125`$): the native speed,
$`-0.0013`$ (s.e. 0.0135), is indistinguishable from zero and the data
reject the carried 0.05 at 5 per cent ($`t=-3.81`$ against it). The
speed is therefore a class value the data dispute. The momentum term is
imposed at zero: the reference’s calibrated value gave the equation
complex roots, so that a one-quarter innovation overshot well below
baseline, and the free estimate is $`-0.126`$ (s.e. 0.091), not
distinguishable from zero ($`t=-1.39`$). An innovation $`\varepsilon^g`$
thus decays in the level at the root $`1-b_{0,g}=0.95`$, apart from
movements in the target. The class shock is scaled to 1 per cent of GDP
at its peak, a rise in $`G`$ of about 4.4 per cent.

### Public investment and public capital

Public investment follows the same form towards an anchor that cumulates
aggregate potential growth,
$`q^g_t = q^g_{t-1} + \Delta y^\star_t + (\gamma_g-\gamma_y)/100`$:
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_ig}
  \Delta\ln I^G_t = \frac{\gamma_g}{100} + \rho_{ig}\,\Bigl(\Delta\ln I^G_{t-1} - \frac{\gamma_g}{100}\Bigr)
    + b_{ig}\,\bigl(q^g_{t-1} + c_{ig} - \ln I^G_{t-1}\bigr) + \varepsilon^{ig}_t ,
\end{equation}
```
with $`c_{ig}`$ a launch normalisation. Both speeds are estimated by OLS
in the equation’s own form on Australian data ($`T=126`$): $`b_{ig}`$ =
`au_b_ig` $`=0.435`$ ($`t=4.97`$) and $`\rho_{ig}`$ = `au_rho_ig`
$`=-0.137`$ ($`t=-1.55`$). The fit carries a linear trend in the target
gap, which is significant ($`t=4.53`$; it moves the target 2.29 per cent
a year over the sample) and is left out of the simulated law; without it
the trend is read as slow adjustment and the fitted speed falls to
0.072. The reference’s calibrated momentum is rejected ($`t=-11.16`$
against it), and its pair of complex roots becomes two real roots, 0.64
and $`-0.21`$. Investment accumulates a perpetual-inventory
public-capital stock, written as the growth of the stock relative to the
exogenous trend-growth path $`\gamma^{qn}_t`$ (`AU_G_QNM`, per cent per
quarter):
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_kg}
  k^g_t = \Bigl(1-\delta_{kg}-\frac{\gamma^{qn}_t}{100}\Bigr)\Bigl(k^g_{t-1} + \frac{\gamma^{qn}_{t-1}-\gamma^{qn}_t}{100}\Bigr)
    + \Bigl(\delta_{kg}+\frac{\gamma^{qn}_t}{100}\Bigr)\Bigl(\Delta\ln I^G_t - \frac{\gamma^{qn}_t}{100}\Bigr),
\end{equation}
```
with depreciation $`\delta_{kg}`$ = `au_delta_k_g` $`=0.01229`$ per
quarter (ported). Public capital enters non-market potential at the
capital cost share $`\kappa^g_{qk}`$ = `au_kappa_qk_g` $`=0.1079`$
(ported, imposed): non-market output is measured at cost, so there is no
user-cost condition,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_ystarnmk}
  \Delta y^{\star,\mathrm{nmk}}_t = \mathit{nt}_t + \frac{\gamma_y}{100} + \kappa^g_{qk}\,k^g_{t-1}
    + (1-\kappa^g_{qk})\Bigl(\Delta y^\star_{t-1} - \frac{\gamma_y}{100}\Bigr) + \varepsilon^{y,\mathrm{nmk}}_t ,
\end{equation}
```
where $`\mathit{nt}_t`$ (`AU_NMK_TREND`) is an autoregressive non-market
trend shock with persistence 0.95, zero on history. The level of public
capital also enters the non-market potential level, which cancels out of
non-market value added because that sector is demand-determined
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). A permanent rise in public
investment therefore raises non-market potential, but, by
equation <a href="#eq:dd_fiscal_monetary_gctarget" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_gctarget">[eq:dd_fiscal_monetary_gctarget]</a>,
not the anchor for government consumption. One data limit is disclosed:
public investment is one quarter late in the record database, whose
latest quarter holds the previous quarter’s ABS figure (disclosure 27).

### Taxes, transfers and the debt rule

The general-government sector accounts are ported from the reference in
deviation form, with three corrections that make every flow the budget
books one that a private account pays or receives. The government’s net
transfer-rate gap $`\tau^G`$ follows the debt-stabilising rule of the
FR-BDF net-lending specification , with an automatic stabiliser on the
output gap and a stock leg written inside the smoothing:
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_taug}
  \tau^G_t = (1-\rho_{s1})\,\tau^G_{t-1} - \alpha_{\tau G,y}\,\hat{y}_t + \rho_{s2}\,b^G_t
    + \rho_{s1}\,\kappa_{wG}\,w^G_{t-1} + \varepsilon^{\tau G}_t,
\end{equation}
```
with $`\rho_{s1}`$ = `au_rho_stab_1` $`=0.1`$, $`\rho_{s2}`$ =
`au_rho_stab_2` $`=0.1`$, $`\alpha_{\tau G,y}`$ = `au_tauG_ygap`
$`=0.05`$ and $`\kappa_{wG}`$ = `au_kappa_wG_stab` $`=0.25`$, all
ported. Transfers fall when the output gap rises, when the government
runs a deficit and when its net worth falls; the long-run gain on the
net-worth gap is $`\kappa_{wG}`$, the feedback per quarter is
$`\rho_{s1}\kappa_{wG}=0.025`$, and the rule closes about half of a
deficit within two years (disclosure 74). Government net lending, in
ratio to quarterly nominal GDP, is
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_bg}
  \begin{aligned}
  b^G_t =& -s^{n}_{gx}\Bigl(\frac{G_t+I^G_t}{Y_t\,s^{r}_{gx}} - 1\Bigr) + \alpha_{bG,y}\,\hat{y}_t - \tau^G_t
    + w_c\,\tau^{GST}_t + w_{bG,payg}\,\tau^{PAYG}_t + w_{bG,cit}\,\tau^{CIT}_t + \frac{\mathit{rev}^{res}_t}{100} \\
  &+ \frac{\pi^{tar}_t + i_{ss} + tp_{ss} + i^{G}_t}{100}\,\bigl(w^G_{t-1}+w^G_{ss}\bigr)\frac{Y^n_{t-1}}{Y^n_t}
    - w^G_{ss}\,\frac{\pi^{tar}_t + i_{ss} + tp_{ss}}{100}\,e^{-(\pi_{ss}+\pi^{tar}_t+\gamma_y)/100} + \varepsilon^{bG}_t,
  \end{aligned}
\end{equation}
```
and the net-worth gap accumulates it with the stock diluted by actual
nominal GDP growth,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_wg}
  w^G_t = b^G_t + \bigl(w^G_{t-1}+w^G_{ss}\bigr)\frac{Y^n_{t-1}}{Y^n_t} - w^G_{ss}\,e^{-(\pi_{ss}+\pi^{tar}_t+\gamma_y)/100} + \varepsilon^{wG}_t.
\end{equation}
```
On history the three carry the published accounts: net lending and the
net financial position of general government (ABS 5232, net lending
seasonally adjusted) and transfers as social assistance benefits, each
in ratio to nominal GDP and against the model’s steady states. The
residuals $`\varepsilon^{\tau G}`$, $`\varepsilon^{bG}`$ and
$`\varepsilon^{wG}`$ are zero in simulation; on history they carry
discretionary transfers, the net lending the spending, interest and tax
legs do not cover, and the revaluations and other flows that move the
stock of financial wealth without a transaction.

The spending term charges government consumption and investment in
volumes against their launch volume share $`s^r_{gx}`$ = `au_rs0`
$`=0.268`$, scaled by the launch nominal share $`s^n_{gx}`$ =
`au_she_gx0` $`=0.274`$; both are derived from the data at launch. This
term is the budget’s exact automatic stabiliser on spending: when output
rises with spending unchanged, the spending share falls. The reference’s
separate output-gap leg duplicated it and no private account paid it, so
$`\alpha_{bG,y}`$ = `au_alpha_bG_y` is imposed at zero. The interest
term charges the actual stock at the government’s asset rate $`i^G_t`$,
a smoothed ten-year yield ($`i^G_t = 0.983\,i^G_{t-1} +
0.017\,i^{10}_t`$, `AU_I_G_GAP`), around the ported steady-state rate
$`i_{ss}+tp_{ss} = 1.0491 +
0.3`$ per cent per quarter and steady-state net worth $`w^G_{ss}`$ =
`au_w_G_ss` $`=-0.9`$; the steady-state inflation rate is $`\pi_{ss}`$ =
`au_pi_ss` $`=0.625`$ per cent per quarter. The three revenue legs carry
the ported base shares $`w_c = 0.55`$, $`w_{bG,payg} = 0.47`$ and
$`w_{bG,cit} = 0.2`$. Of the three tax-rate gaps only the household
income-tax gap is a cyclical stabiliser (it rises with the lagged output
gap, in the consumption block). The GST and company-tax gaps carry no
cyclical loading: on their own data the loading is $`-0.016`$
($`t=-1.2`$) for the GST gap, which rejects the reference’s 0.05, and
$`+0.004`$ ($`t=0.04`$), unidentified, for the company-tax gap, so both
loadings are imposed at zero (disclosure 74). The company-tax gap is
then
$`\tau^{CIT}_t = 0.94\,\tau^{CIT}_{t-1} + \alpha_{cit}\,\hat{y}_{t-1} + \varepsilon^{cit}_t`$
with $`\alpha_{cit}`$ = `au_cit_ygap` $`=0`$ (`AU_TAU_CIT_GAP`; its
history is company tax over corporate operating surplus, and the GST
gap’s the indirect-tax rate less its mean in each tax regime). It enters
the user cost of business capital
(Section <a href="#sec:dd_fiscal_monetary_financial" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary_financial">10.3</a>), and a
change in it comes off owners’ income dollar for dollar: resident owners
pay through household property income and the foreign owners of mining
pay the rest (disclosure 78). With these corrections the budget’s
long-run response to a 1 per cent output gap is about 0.44 per cent of
GDP, a little above the 0.3 to 0.4 usually quoted (disclosure 75).

Resource revenue $`\mathit{rev}^{res}_t`$ (`AU_REV_RES_GAP`) is company
tax and royalties on mining operating surplus and mining value added
relative to GDP, with loadings derived at launch from the reference’s
revenue-to-GDP elasticities. A twin of
equations <a href="#eq:dd_fiscal_monetary_taug" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_taug">[eq:dd_fiscal_monetary_taug]</a>–<a href="#eq:dd_fiscal_monetary_wg" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_wg">[eq:dd_fiscal_monetary_wg]</a>
driven by resource revenue alone (`AU_B_G_RES`, `AU_W_G_RES`,
`AU_TAU_G_RES`) isolates the resource-driven part of the stabiliser. The
household transfer leg reads the whole stabiliser, so the public share
of a commodity windfall reaches households once, through measured
transfer income, as the budget pays it out; that is the route in EMMA
and AUS-M (disclosure 77). The leg is
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_trh}
  \mathit{tr}^H_t = \rho_{tr}\,\mathit{tr}^H_{t-1}
    + (1-\rho_{tr})\,\alpha_{tr,\tau G}\,\frac{\tau^G_{t-1}-\tau^{G,res}_{t-1}
      + g_{tr}\bigl(\tau^{G,res}_{t-1}-\bar\tau^{G,res}_{t-1}\bigr)}{\tau^G_{ss}}
    + \alpha_{tr,u}\,\frac{u_{t-1}}{100} + \alpha_{tr,payg}\,\tau^{PAYG}_{t-1} + \varepsilon^{tr}_t ,
\end{equation}
```
the real transfer-income gap, where $`\bar\tau^{G,res}_t`$
(`X_AU_TGRREF`) is the resource part’s reference path and $`g_{tr}`$ =
`au_trx_on` $`=1`$, so the leg reads $`\tau^G`$ in deviations from that
path. Here $`\rho_{tr}=0.5`$ and $`\alpha_{tr,u}=0.3`$ on the
unemployment gap (percentage points, bridged to a fraction) are ported,
and $`\tau^G_{ss}`$ = `au_tau_G_ss` $`=0.065`$. The pass-through
$`\alpha_{tr,\tau G}`$ = `au_alpha_tr_tauG` $`=0.743`$ is derived from
the budget identity so that one budget dollar of the stabiliser is one
dollar of household transfers, at the disposable-income-to-GDP ratio the
income-tax leg uses; the data do not identify it (0.08, $`t=0.6`$, in
the law’s form; disclosure 74). The income-tax leg $`\alpha_{tr,payg}`$
is zero, because households pay the income-tax gap once, through
after-tax income. Transfer income, the stabiliser’s part included,
enters household non-property income, which the consumption target reads
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>); consumption’s own short-run
leg on transfers is imposed at zero. Fiscal consolidation therefore
reaches household spending through income, as the stabiliser recovers
the debt.

The block also computes a sovereign risk premium gap,
$`\mathit{cp}_t = 0.85\,\mathit{cp}_{t-1} -
0.3\,w^G_{t-1} - 0.15\,b^G_{t-1}`$ (`AU_CP_GAP`), but the ten-year yield
does not add it and no equation reads it. The firm, household and
rest-of-world balances are ported with the government’s; the fourth
sector’s steady-state net worth (`au_w_N_ss`) is zero, so its balance is
identically zero. The interest the government pays on its debt is booked
in its own account but paid to no private account; the government’s rate
is a slow average of the ten-year gap, so the omission is small, and it
is disclosed (disclosures 74 and 78).

### The government deflator

The public-services deflator, compiled in the price block, is a
cost-plus rule in FR-BDF’s form: the efficient public wage —
public-sector wage inflation net of public productivity growth and of
trend labour-productivity growth — blended with non-mining value-added
price inflation $`\pi^{Q}_t`$,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_pig}
  \pi^{g}_t = \rho_{pg}\,\pi^{g}_{t-1} + \alpha_{pg}\,\bigl(\pi^{w,\mathrm{nmk}}_t - \mathit{prod}_{pub}
    - g_{e}\,100\,\Delta\mathit{prod}_t\bigr)
    + (1-\rho_{pg}-\alpha_{pg})\,\pi^{Q}_t + \varepsilon^{pg}_t ,
\end{equation}
```
where $`\pi^{w,\mathrm{nmk}}_t`$ (`AU_PI_W_NMK`) is smoothed
economy-wide nominal wage growth, $`\Delta\mathit{prod}_t`$
(`AU_PROD_LAB`) is trend labour-productivity growth and $`g_e`$ =
`au_pg_eff_on` $`=1`$ switches the efficient-wage term on (, equation
92; ECB-BASE likewise makes the public consumption deflator a function
of the public wage and government productivity). Here $`\rho_{pg}=0`$
and $`\mathit{prod}_{pub}=0`$ are ported, and the wage elasticity
$`\alpha_{pg}`$ = `au_alpha_pg` $`=0.831`$ is calibrated to the
Australian non-market value-added wage share (ABS 5204) in place of
FR-BDF’s wage share of French government spending
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). With the productivity offset
every price on both sides of the nominal account grows at the target
rate in the long run, and the nominal shares of GDP settle on the
no-shock path (disclosures 5 and 89). The offset is imposed against the
history: over 1993 to 2026 the non-market price outran the market price,
and the law’s residual averages $`+0.208`$ per cent a quarter on history
($`t=2.28`$), so a forecast starts from a law that under-predicts the
public deflator’s recent growth by that much (disclosure 89). The
deflator feeds the non-market component of the consumption deflator and
deflates public consumption and investment
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>).

## Monetary Policy

### The policy rule

The policy-rate gap follows a partial-adjustment rule on the lagged
inflation gap and the lagged unemployment gap, the MARTIN convention of
leaning against unemployment rather than the output gap :
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_taylor}
  i_t \;=\; \rho_i\,i_{t-1} \;+\; \phi_\pi\,\hat{\pi}^{tar}_{t-1} \;+\; \phi_u\,u_{t-1} \;+\; \varepsilon^i_t ,
\end{equation}
```
with $`\rho_i`$ = `au_taylor_rho` $`=0.92`$, $`\phi_\pi`$ =
`au_taylor_pi_r` $`=0.0815`$ and $`\phi_u`$ = `au_taylor_u_r`
$`=-0.0273`$. The smoothing is calibrated: the Australian estimate,
0.960, gives a policy-rate path that is still well above baseline eight
years after a tightening and keeps consumption near its trough for a
decade (disclosure 33). The inflation weight is re-derived so that the
long-run inflation response is the estimate’s,
$`\phi_\pi/(1-\rho_i) = 1.02`$. Estimated without the quarters at the
effective lower bound, the smoothing is 0.9435 (s.e. 0.020), which does
not reject the calibrated value; adopting that estimate moves the
consumption trough after a tightening out to the fifth and sixth years,
so the model uses the calibration (disclosure 72). The slack leg is
written with a plus sign so that its negative coefficient is visible; a
rise in unemployment lowers the rate. The inflation gap is headline CPI
inflation less the target path,
$`\hat{\pi}^{tar}_t = \pi_t - \pi_{ss} - \pi^{tar}_t`$
(`AU_PI_GAP_TAR`), so a shock to the perceived anchor of
equation <a href="#eq:dd_fiscal_monetary_pibar" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_pibar">[eq:dd_fiscal_monetary_pibar]</a>
is not answered by the rule; the gap against that anchor,
$`\hat{\pi}_t = \pi_t - \bar{\pi}_t`$, stays for its other readers,
chiefly the price block’s target and the backward regimes’ expectation
terms. The history does not separate the two gaps. The level of the
policy rate adds the gap to the effective target deviation and a
slow-moving nominal neutral anchor,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_iau}
  i^{au}_t = \pi^{e\!f\!f}_t + \bar{\imath}_t + i_t, \qquad
  \bar{\imath}_t = 0.985\,\bar{\imath}_{t-1} + 0.015\,i_{ss} + \varepsilon^{\bar\imath}_t ,
\end{equation}
```
where $`i_{ss}`$ = `au_iss_dom` $`=1.0491`$ per cent per quarter and
$`\bar{\imath}_t`$ moves only with its own shock.

#### Provenance.

The smoothing and inflation coefficients are estimated on Australian
data by OLS over 1995Q1–2026Q2 ($`T=126`$), conditional on the
unemployment weight: the smoothing 0.9600 ($`t=59.38`$) and the
inflation weight 0.0407 ($`t=3.07`$), both significant under the
project’s rule that an estimate is adopted only at $`|t|\ge1.96`$. The
smoothing is then calibrated and the inflation weight re-derived from
the estimate, as above. The unemployment weight is carried from the
reference’s structural rule, $`\phi_u = -(1-\lambda_i)\beta_u`$ with its
smoothing $`\lambda_i = 0.9576`$ and slack response $`\beta_u = 0.644`$,
and is one of the model’s calibrated legs. The anchor tests set a free
fit against the reference’s values. The free smoothing, 0.9600
(s.e. 0.018), does not distinguish the reference’s 0.9576 ($`t=+0.14`$);
the free inflation weight, 0.0419 (s.e. 0.0139), rejects the reference’s
reduced-form 0.0127 ($`t=+2.10`$), so the Australian data want a
stronger inflation response than the reference carried; the free
unemployment weight, $`-0.0218`$ (s.e. 0.0139), does not distinguish the
carried $`-0.0273`$ ($`t=+0.39`$). The rule is estimated on the observed
unemployment gap.

#### Long-run properties.

At these values the rule’s long-run response to a sustained inflation
gap is $`\phi_\pi/(1-\rho_i) \approx 1.02`$ (s.e. 0.51), just above one;
the Australian data cannot tell it from one (disclosure 33), and the
estimation chain stops if a calibration takes it to one or below. The
long-run response to a sustained unemployment gap is
$`\phi_u/(1-\rho_i)\approx-0.34`$ per cent per quarter per percentage
point of unemployment, about $`-1.4`$ percentage points at an annual
rate. Both legs read last quarter’s gaps, so the rate does not move in
the impact quarter of a non-rate shock (disclosure 19). The rule carries
no neutral-rate term: $`\bar{\imath}_t`$ does not respond to the
economy. None of the class models carries an endogenous neutral rate
either — ECB-BASE’s is a calibrated constant, FR-BDF’s an exogenous
autoregression and ECB-MC has no rule — and a slow integral of the rate
gap into the neutral rate was tested against sustained government
spending and not adopted: after twenty-five years the rate had not
settled, the adjustment fell on investment and consumption, and a faster
integral overshot (disclosure 70). Nor does the equilibrium real
exchange rate read public absorption: none of the reference models
carries such a term, and a permanent shift in public demand is not posed
to their exchange rates. A permanent rise in public spending therefore
leaves a small standing unemployment gap and inflation slightly above
target in the very long run (disclosure 98). Nominal stability does not
rest on the marginal Taylor principle: with the rule switched off,
inflation still returns to target, because it is anchored by the
perceived target of
equation <a href="#eq:dd_fiscal_monetary_pibar" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_pibar">[eq:dd_fiscal_monetary_pibar]</a>,
by construction (disclosure 72). The scenario tool refuses a
specification that changes the rule or the anchor’s speeds or adds a
neutral-rate path: rule experiments are a modelling decision, not a
scenario field.

#### Expectations of the rule.

Equation <a href="#eq:dd_fiscal_monetary_taylor" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_taylor">[eq:dd_fiscal_monetary_taylor]</a>
has no leads and is the same in all three regimes; what differs is how
other blocks foresee it. In R0 the PAC hosts’ expectations of the rate
come from the insulated belief VAR, with its own perceived law, whose
rate state moves with the rule’s residual (disclosure 8); the ten-year
yield and the exchange rate’s present value read the live policy-rate
gap instead, so they follow the path the rule actually takes (disclosure
67). In MCE every host and the ten-year yield foresee the rule’s actual
path; in HY the yield and the exchange rate do and the PAC hosts keep
their belief expectations. The scenario tool’s optimal-control mode
replaces the rule’s path by a loss-minimising one in each regime.

### The inflation anchor

The anchor adapts slowly to realised inflation around the target,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_pibar}
  \begin{gathered}
  \bar{\pi}_t = \lambda_{\bar\pi}\,\bar{\pi}_{t-1}
    + (1-\lambda_{\bar\pi})\bigl[(1-\omega_{\bar\pi})(\pi_{ss}+\pi^{tar}_t) + \omega_{\bar\pi}\,\pi_{t-1}\bigr] + \varepsilon^{\bar\pi}_t , \\
  \pi^{e\!f\!f}_t = \lambda_{\bar\pi}\,\pi^{e\!f\!f}_{t-1} + (1-\lambda_{\bar\pi})\,\pi^{tar}_t ,
  \end{gathered}
\end{equation}
```
with $`\lambda_{\bar\pi}`$ = `au_lambda_pibar` $`=0.93`$,
$`\omega_{\bar\pi}`$ = `au_omega_pibar` $`=0.30`$ and $`\pi_{ss}=0.625`$
per cent per quarter (2.5 per cent a year, the midpoint of the RBA’s
target band), all ported; the reference carries the same endogenous law.
A target change enters through $`\pi^{tar}_t`$ and reaches the anchor,
the effective target and the rate level through the smoothing
$`\lambda_{\bar\pi}`$. As in the reference, the anchor is not wired to
the neutral rate.

## Financial Conditions

### The ten-year yield

The ten-year yield gap is the expected path of the policy rate plus a
term premium. In R0 the expectation is the belief VAR’s present value of
the policy rate, written out as fixed coefficients with the reference’s
own values and discount 0.97, on this quarter’s states,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_i10y_r0}
  \begin{gathered}
  i^{10}_t = \mathcal{PV}^{i}_t + tp_t + \varepsilon^{10}_t, \\
  \mathcal{PV}^{i}_t = 0.03\,i_t + 0.97\Bigl(0.206\,i_t + \textstyle\sum_k h_k\,z^b_{k,t}\Bigr) + \bigl(\bar{\imath}_t-i_{ss}\bigr),
  \end{gathered}
\end{equation}
```
where $`i_t`$ is the live policy-rate gap, $`z^b_{k,t}`$ are the belief
states (activity gaps, unemployment, inflation, the exchange rate, US
output) and two observed price terms, and the $`h_k`$ are their
present-value loadings (`AU_PV_I`,
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>). Reading the live rate gap
rather than its belief state lets R0’s long rate respond to the path the
rule actually takes after a non-rate shock; the belief VAR itself stays
insulated (disclosure 67). Because the present value reads the current
quarter, the R0 yield moves in the quarter of a rate shock, by
$`0.03+0.97\times0.206\approx0.23`$ of the impulse (disclosure 99). In
MCE and HY the yield is the expectations hypothesis on the
model-consistent path of the policy rate and of the neutral anchor over
forty quarters,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_i10y_fwd}
  i^{10}_t \;=\; \frac{1}{40}\sum_{h=0}^{39} \Bigl(i_{t+h} + \bar{\imath}_{t+h} - i_{ss}\Bigr) \;+\; tp_t \;+\; \varepsilon^{10}_t .
\end{equation}
```

The forty-quarter average of a rate impulse decaying at the own-lag
persistence 0.92 alone is about 0.30 of the impulse, before the rule’s
feedback shortens the path. The term premium is
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_tp}
  tp_t \;=\; \rho_{tp}\,tp_{t-1} \;+\; \beta_{1,tp}\,\hat{y}_{t-1} \;+\; \beta_{2,tp}\,tp^{us}_t \;+\; \varepsilon^{tp}_t ,
\end{equation}
```
with $`\rho_{tp}=0.8807`$, $`\beta_{2,tp}=0.3`$ on the US term-premium
gap (an autoregression at 0.9 moved only by its shock) and the
domestic-cycle leg $`\beta_{1,tp}=0`$, all ported; the reference’s zero
is written out, so the premium moves only on its own or the foreign
shock, and it is held at zero on history. On history the yield gap is
the ten-year yield less the cash-rate anchor and the steady-state term
premium of 0.3 per cent a quarter. The yield is read by the user cost of
business capital, the deposit rate, the cost of equity, the sectors’
asset rates and the revaluation of household financial wealth; the
exchange rate does not read it, so term-premium shocks barely move the
currency (disclosure 24).

### Bank and equity rates

The variable mortgage rate — its history the Reserve Bank’s standard
variable housing rate, and the policy rate’s level history the cash rate
itself — follows the policy-rate level with full long-run pass-through
and a spread,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_ilh}
  i^{lh}_t \;=\; \rho_{lh}\,i^{lh}_{t-1} \;+\; (1-\rho_{lh})\bigl(\omega_{lh}\,i^{au}_t + s_{lh}\bigr) \;+\; \varepsilon^{lh}_t ,
\end{equation}
```
with $`\rho_{lh}=0.7917`$, $`\omega_{lh}=1`$ and $`s_{lh}=0.6183`$ per
cent per quarter, all ported, so about a fifth of a cash-rate change
passes through in the first quarter. The reference’s long-rate leg
carries weight $`1-\omega_{lh}=0`$ and is dropped. The deposit-rate gap
is a smoothed blend, at weight 0.7 on the cash-rate gap and 0.3 on the
ten-year gap with persistence 0.8; its history is the Reserve Bank’s
advertised three-month term deposit rate, so the rate’s moving spread to
the cash rate sits in the history and in the law’s residual. The two
rates reach households through the household account: the average rates
paid on household debt and earned on deposits adjust towards them at
0.155 and 0.121 a quarter, and the interest flows move household net
lending and so the stock of net financial assets that the consumption
target reads
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>). The household debt-service
ratio and the deposit-income gap are computed, but consumption’s
loadings on them are imposed at zero, as neither estimate is significant
or of the theory’s sign; dwelling investment and house prices read the
policy-rate gap less expected inflation rather than the mortgage rate
(Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>). The cost of equity blends the
cash-rate gap (weight 0.15) and the ten-year gap with an autoregressive
equity premium, and household financial wealth revalues on changes in
the ten-year and cost-of-equity gaps (disclosure 43). The model carries
no bank-rate complex beyond these rates; corporate credit spreads and a
leverage gap are computed but no live equation reads them.

### The user cost of business capital

The financial-conditions chain ends in the user cost of non-mining
business capital,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_rkb}
  r^{kb}_t = \beta_{10}\bigl[w_{c}\,i_t + (1-w_{c})\,i^{10}_t\bigr] + \rho_{kb}\,r^{kb}_{t-1} - \beta_{f}\bigl(\bar{\pi}_t - \pi_{ss} - \pi^{e\!f\!f}_t\bigr)
    + \beta_{rp}\,\frac{\mathit{rp}^k_t}{100} - \beta_{cg}\,\mathit{cg}^k_t + \beta_{cit}\,\tau^{CIT}_t + \varepsilon^{kb}_t ,
\end{equation}
```
where $`\mathit{rp}^k_t`$ (`AU_RP_K`) is the relative price of capital
goods and $`\mathit{cg}^k_t`$ (`AU_CG_K`) its smoothed expected capital
gain. The rate leg reads the reference’s weighted cost of debt, a
quarter on the cash-rate gap and three quarters on the ten-year yield
gap ($`w_c`$ = `au_rkb_wcash`, calibrated). The own lag $`\rho_{kb}`$ =
`au_rkb_ar_L1` $`=0.891`$ is calibrated at its OLS estimate on the
earlier history, and the rate leg is imposed at
$`\beta_{10} = 1-\rho_{kb}`$, a long-run gain of exactly one, the
doctrine already used for the anchor leg; the regression’s own rate leg
is $`-0.024`$ ($`t=-1.16`$), wrong-signed and insignificant on the
business-investment deflator’s data history, which the coefficient
policy does not adopt (disclosure 71). The other coefficients are
derived so that each long-run gain equals the reference’s static
identity: $`\beta_f = 1-\rho_{kb} = 0.109`$ gives a gain of exactly one
on the anchor, and $`\beta_{rp}`$, $`\beta_{cg}`$, $`\beta_{cit}`$ are
$`(1-\rho_{kb})`$ times the reference’s gains. The business-investment
companion that forms R0 and HY expectations of the user cost uses this
law’s own persistence and loads the policy-rate gap at the reduced form
of its rate leg, so the backward regimes foresee the user cost the live
law produces. The capital-gain smoother is calibrated at 0.975, ECB-MC’s
coded value, as the data do not identify it (disclosure 10). Because the
user cost reads the ten-year yield, an announced rate rise lowers
business investment before it arrives in the forward regimes (disclosure
21); Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a> describes the investment host.

### United States rates

A small foreign block supplies the US policy rate and inflation that the
exchange rate’s present value reads
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). The US inflation gap is an
autoregression on the lagged US output gap $`\hat{y}^{us}`$
(`AU_YHAT_US`, in per cent, unlike the fraction-class Australian gap
$`\hat{y}_t`$),
$`\hat{\pi}^{us}_t = 0.6529\,\hat{\pi}^{us}_{t-1} + 0.0131\,\hat{y}^{us}_{t-1} + \varepsilon^{\pi,us}_t`$,
around an anchor that reverts at 0.93 to 0.5 per cent a quarter (2 per
cent a year). The US policy rate follows a rule without smoothing around
its own nominal neutral anchor, which reverts at 0.985 to 0.625 per cent
a quarter,
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_ius}
  i^{us}_t \;=\; \bar{\imath}^{us}_t \;+\; \alpha_{us}\,\hat{\pi}^{us}_{t-1} \;+\; \beta_{us}\,\hat{y}^{us}_{t-1} \;+\; \varepsilon^{i,us}_t ,
\end{equation}
```
with $`\beta_{us}`$ = `au_beta_i_us` $`=0.2108`$ estimated in the rule’s
own form on the federal funds rate (126 quarters from 1995Q1, Newey–West
$`t=6.78`$) and $`\alpha_{us}`$ = `au_alpha_i_us` $`=1.5`$ imposed at
the Taylor principle; the regression’s inflation weight ($`-0.085`$,
$`t=-0.78`$) supports neither that value nor the reference’s 0.5, under
which the US real rate fell when US inflation rose (disclosure 99). The
US term-premium gap is the autoregression at 0.9 read by
equation <a href="#eq:dd_fiscal_monetary_tp" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_tp">[eq:dd_fiscal_monetary_tp]</a>.

## Key Responses

Table <a href="#tab:dd_fiscal_monetary_responses" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_responses">13</a> reports the
peak or trough responses to the policy-rate, government-spending and
term-premium shocks from the class table, the forward regimes as
deviations from their own no-shock paths. The class bands are
comparisons with the FR-BDF/ECB family and Australian evidence, not
requirements: a response outside one is re-verified and disclosed, not
tuned.

<div id="tab:dd_fiscal_monetary_responses">

<table>
<caption>Policy, fiscal and term-premium shocks: peak responses by
regime</caption>
<thead>
<tr>
<th style="text-align: left;">Response</th>
<th style="text-align: left;">Class band</th>
<th style="text-align: right;">R0</th>
<th style="text-align: right;">MCE</th>
<th style="text-align: right;">HY</th>
</tr>
</thead>
<tbody>
<tr>
<td colspan="5" style="text-align: left;"><em>Policy rate <span
class="math inline">+100</span> bp for one quarter</em></td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: left;"><span class="math inline">−0.68</span> to
<span class="math inline">−0.15</span></td>
<td style="text-align: right;"><span
class="math inline">−0.32</span></td>
<td style="text-align: right;"><span
class="math inline">−0.31</span></td>
<td style="text-align: right;"><span
class="math inline">−0.34</span></td>
</tr>
<tr>
<td style="text-align: left;">Unemployment rate (pp)</td>
<td style="text-align: left;"><span class="math inline">0.11</span> to
<span class="math inline">0.22</span></td>
<td style="text-align: right;"><span
class="math inline">+0.12</span></td>
<td style="text-align: right;"><span
class="math inline">+0.20</span></td>
<td style="text-align: right;"><span
class="math inline">+0.12</span></td>
</tr>
<tr>
<td style="text-align: left;">CPI inflation, year-ended (pp)</td>
<td style="text-align: left;"><span class="math inline">−0.157</span> to
<span class="math inline">−0.054</span></td>
<td style="text-align: right;"><span
class="math inline">−0.20</span></td>
<td style="text-align: right;"><span
class="math inline">−0.25</span></td>
<td style="text-align: right;"><span
class="math inline">−0.21</span></td>
</tr>
<tr>
<td style="text-align: left;">Ten-year yield (pp)</td>
<td style="text-align: left;"><span class="math inline">0.11</span> to
<span class="math inline">0.28</span></td>
<td style="text-align: right;"><span
class="math inline">+0.23</span></td>
<td style="text-align: right;"><span
class="math inline">+0.21</span></td>
<td style="text-align: right;"><span
class="math inline">+0.22</span></td>
</tr>
<tr>
<td style="text-align: left;">Real exchange rate (%)</td>
<td style="text-align: left;"><span class="math inline">−2.4</span> to
<span class="math inline">−0.4</span></td>
<td style="text-align: right;"><span
class="math inline">−0.87</span></td>
<td style="text-align: right;"><span
class="math inline">−0.90</span></td>
<td style="text-align: right;"><span
class="math inline">−0.98</span></td>
</tr>
<tr>
<td colspan="5" style="text-align: left;"><em>Government consumption
<span class="math inline">+1</span> per cent of GDP</em></td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: left;"><span class="math inline">0.86</span> to
<span class="math inline">1.24</span></td>
<td style="text-align: right;"><span
class="math inline">+1.24</span></td>
<td style="text-align: right;"><span
class="math inline">+1.17</span></td>
<td style="text-align: right;"><span
class="math inline">+1.24</span></td>
</tr>
<tr>
<td style="text-align: left;">Unemployment rate (pp)</td>
<td style="text-align: left;"><span class="math inline">−0.44</span> to
<span class="math inline">−0.19</span></td>
<td style="text-align: right;"><span
class="math inline">−0.43</span></td>
<td style="text-align: right;"><span
class="math inline">−0.47</span></td>
<td style="text-align: right;"><span
class="math inline">−0.43</span></td>
</tr>
<tr>
<td style="text-align: left;">Consumption (%)</td>
<td style="text-align: left;"><span class="math inline">−0.75</span> to
<span class="math inline">−0.24</span></td>
<td style="text-align: right;"><span
class="math inline">−0.68</span></td>
<td style="text-align: right;"><span
class="math inline">−0.38</span></td>
<td style="text-align: right;"><span
class="math inline">−0.66</span></td>
</tr>
<tr>
<td style="text-align: left;">Business investment (%)</td>
<td style="text-align: left;"><span class="math inline">0.58</span> to
<span class="math inline">1.32</span></td>
<td style="text-align: right;"><span
class="math inline">−0.88</span></td>
<td style="text-align: right;"><span
class="math inline">+0.70</span></td>
<td style="text-align: right;"><span
class="math inline">−0.97</span></td>
</tr>
<tr>
<td style="text-align: left;">CPI inflation, year-ended (pp)</td>
<td style="text-align: left;"><span class="math inline">0.147</span> to
<span class="math inline">0.445</span></td>
<td style="text-align: right;"><span
class="math inline">+0.52</span></td>
<td style="text-align: right;"><span
class="math inline">+0.53</span></td>
<td style="text-align: right;"><span
class="math inline">+0.52</span></td>
</tr>
<tr>
<td style="text-align: left;">Policy rate, annual (pp)</td>
<td style="text-align: left;"><span class="math inline">0.22</span> to
<span class="math inline">0.28</span></td>
<td style="text-align: right;"><span
class="math inline">+0.43</span></td>
<td style="text-align: right;"><span
class="math inline">+0.35</span></td>
<td style="text-align: right;"><span
class="math inline">+0.42</span></td>
</tr>
<tr>
<td style="text-align: left;">Ten-year yield (pp)</td>
<td style="text-align: left;">none</td>
<td style="text-align: right;"><span
class="math inline">+0.10</span></td>
<td style="text-align: right;"><span
class="math inline">+0.15</span></td>
<td style="text-align: right;"><span
class="math inline">+0.16</span></td>
</tr>
<tr>
<td colspan="5" style="text-align: left;"><em>Term premium <span
class="math inline">+100</span> bp</em></td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: left;">none</td>
<td style="text-align: right;"><span
class="math inline">−0.19</span></td>
<td style="text-align: right;"><span
class="math inline">−0.15</span></td>
<td style="text-align: right;"><span
class="math inline">−0.19</span></td>
</tr>
<tr>
<td style="text-align: left;">Business investment (%)</td>
<td style="text-align: left;">none</td>
<td style="text-align: right;"><span
class="math inline">−1.66</span></td>
<td style="text-align: right;"><span
class="math inline">−1.46</span></td>
<td style="text-align: right;"><span
class="math inline">−1.64</span></td>
</tr>
</tbody>
</table>

</div>

Peak or trough over the simulation horizon; MCE is the class table’s PF
column. Source: `auspac/probes/class_table_report.txt`, run of
2026-12-01.

#### The policy-rate shock.

A one-quarter 100 basis point rise lowers GDP by about 0.32 per cent in
R0, 0.31 in MCE and 0.34 in HY at the trough, inside the band, with
consumption, business investment and dwelling investment inside theirs.
Unemployment rises by about 0.12 percentage points in R0 and HY and 0.20
in MCE, inside the band, R0 only just; a monetary unemployment path is
best read as a lower bound (disclosure 1). Year-ended CPI inflation
falls by about 0.20, 0.25 and 0.21 percentage points, below the band’s
edge of $`-0.157`$ by 0.04 to 0.09 points in every regime; the feature
reference sits below the band on the same side. The ten-year yield rises
on impact in every regime, by about 0.23 points in R0, 0.21 in MCE and
0.22 in HY, inside its band: in R0 because the present value reads the
current rate gap, in the forward regimes because the yield averages the
persistent policy path
(Section <a href="#sec:dd_fiscal_monetary_tenyear" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary_tenyear">10.3.1</a>). The real
exchange rate appreciates by 0.87 to 0.98 per cent, inside its band.
Exports fall by only about 0.1 per cent, short of the band’s edge of
$`-0.16`$ in all three regimes.

#### The government-spending shock.

A rise in government consumption of 1 per cent of GDP raises GDP by
about 1.0 per cent on impact in every regime and by 1.24 per cent at the
peak in R0 and HY and 1.17 in MCE, inside the band, R0 and HY at its
upper edge. Unemployment falls by about 0.43 percentage points in R0 and
HY, inside the band, and 0.47 in MCE, 0.03 past its edge; most of the
impact-quarter fall is public-sector hiring, a channel the class’s
shocks lack (disclosure 15). Consumption in R0 and HY first rises, by
about 0.21 per cent in the second quarter, and then falls, to troughs of
$`-0.68`$ and $`-0.66`$ per cent more than ten years later; in MCE it
falls without an early rise, to a trough of $`-0.38`$ per cent. All
three troughs are inside the band. The late, deep trough in the backward
regimes follows household income: the stabiliser recovers the debt
slowly, and households pay it through transfers (disclosure 74).
Year-ended CPI inflation rises by about 0.52 percentage points, above
the band’s edge of 0.445 by 0.07 to 0.09 points, and the policy rate by
0.43, 0.35 and 0.42 points at an annual rate, above the band of 0.22 to
0.28 in every regime; the class table attributes the excess to the
rule’s unemployment input. Business investment rises by about 0.6 per
cent in the first quarter in every regime; in MCE its largest move is
that rise, $`+0.70`$ per cent at the third quarter, inside the band,
while in R0 and HY the largest move is a later fall, $`-0.88`$ and
$`-0.97`$ per cent, outside it, as in the feature reference. The real
exchange rate appreciates by 0.49 to 0.60 per cent; exports fall by only
about 0.1 per cent, short of the band’s edge of $`-0.28`$ in every
regime, also as in the reference, and imports rise by 0.71 to 1.00 per
cent, inside their band. The ten-year yield rises by 0.10 to 0.16
points.

#### The term-premium shock.

A 100 basis point term-premium rise moves the yield about one-for-one on
impact and lowers business investment by about 1.66 per cent in R0, 1.46
in MCE and 1.64 in HY, consumption by 0.15 to 0.18 per cent and GDP by
0.19, 0.15 and 0.19 per cent; the class has no band for it. The premium
reaches consumption through household financial wealth, which revalues
on changes of the ten-year yield
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>; disclosure 43). The user cost
passes the long-rate part of its cost of debt through with a long-run
gain of one, and the business-investment companion that forms the
backward regimes’ expectations carries the live law’s persistence, so a
term-premium shock’s slow decay through the user cost is foreseen in R0
and HY as it is in MCE. The policy rate eases by about 0.08 points at an
annual rate and the real exchange rate depreciates by 0.11 to 0.16 per
cent.

## Disclosed Limitations

The rule’s long-run inflation response is only just above one, it has no
neutral-rate term and it reads lagged gaps (disclosures 19 and 33), so
the model is not fit for scenarios about the rule, the neutral rate or
the inflation target; the scenario tool refuses a specification that
changes the rule or the anchor or adds a neutral-rate path (disclosure
33). The slack weight is a calibrated leg without a parameter-fan draw;
halving or doubling it moves the monetary GDP trough and the fiscal
multiplier little (disclosure 32). Nothing in the model makes room for a
permanent rise in public demand, which leaves a small standing
unemployment gap in the very long run (disclosure 98). Nominal,
fiscal-sustainability and external paths beyond about ten years are not
fit for use; on the no-shock path the resource-revenue gap stands above
zero, because its reference mining shares are set at the sample-average
commodity price (disclosure 5). The government-consumption speed is a
class value the data reject. The public deflator’s productivity offset
is imposed against a history in which the public price outran the market
price (disclosure 89). Government interest is paid to no private
account, and there is no dividend imputation in the incidence of company
tax, so residents bear more of a company-tax change than in fact
(disclosure 78). Much of the fiscal unemployment impact is public
hiring, a channel the class’s shocks lack (disclosure 15); the exchange
rate does not read the ten-year yield (disclosure 24), and public
investment is one quarter late in the database (disclosure 27).

## Relation to the Feature Reference

The record keeps the reference’s policy architecture
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>): the MARTIN-form rule on the
unemployment gap, the adaptive inflation anchor term for term, the
general-government sector accounts with the debt-stabilising transfer
rule and its resource-revenue twin, the perpetual-inventory
public-capital stock feeding non-market potential, the cost-plus
government deflator, the term-premium law and the mortgage-rate law, at
the reference’s coefficients except where noted. It changes these
things. The rule’s inflation weight is re-derived from the Australian
estimate, and is larger than the reference’s; its smoothing is
calibrated. Government consumption’s momentum term is imposed at zero
because the data reject the reference’s value and it made the equation
oscillate, and its anchor does not move with public capital. Public
investment’s two speeds are estimated on Australian data. The budget
books only flows a private account pays: the duplicated output-gap leg
and the cyclical loadings of the GST and company-tax gaps are zero, the
stabiliser passes to household transfers dollar for dollar, the public
share of a commodity windfall reaches households through transfers
rather than being netted out, and a change in company tax comes off
owners’ income. The government deflator’s wage term is the efficient
wage, at the Australian non-market wage share. The ten-year yield keeps
the reference’s present-value coefficients in R0, reading the current
policy-rate gap, but is a forty-quarter expectations-hypothesis average
in the forward regimes, and drops the sovereign premium. The user cost
of business capital reads the reference’s weighted cost of debt with a
long-run gain of one in place of the reference’s weighted cost of
capital. The US rule’s inflation response is 1.5 rather than the
reference’s 0.5. The mortgage and deposit rates reach households through
the household account’s interest flows rather than a debt-service leg in
consumption. It drops the reference’s bank-rate complex and leverage
accelerator as live channels: the corporate spreads, the leverage gap
and the sovereign premium are computed but read by nothing.

# Model Properties

This section reports the system-level properties of the model of record:
the tests that certify it and their scoreboard
(Section <a href="#sec:properties:record" data-reference-type="ref"
data-reference="sec:properties:record">11.1</a>); its long-run
neutrality
(Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a>); monetary-policy
transmission
(Section <a href="#sec:properties:monetary" data-reference-type="ref"
data-reference="sec:properties:monetary">11.3</a>); the responses to the
remaining standard shocks
(Section <a href="#sec:properties:other_shocks" data-reference-type="ref"
data-reference="sec:properties:other_shocks">11.4</a>); a comparison
with the Australian model suite and the euro-area PAC family
(Section <a href="#sec:properties:peer" data-reference-type="ref"
data-reference="sec:properties:peer">11.5</a>); and the scenario and
optimal-control tools built on the model
(Section <a href="#sec:properties:optcontrol" data-reference-type="ref"
data-reference="sec:properties:optcontrol">11.6</a>). The corresponding
properties of the archived levels model from which the model of record
was ported, including its impulse-response pins, growth-neutrality
tables and regime-uniqueness certificates, are kept in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>; they describe a different model
and are not repeated here.

Every response quoted below is computed on the joint model whose
compiled text has blob `547db798bba7`, and is read from the class-table
probe (`auspac/probes/class_table_report.txt`) unless another source is
named. Three expectation regimes are reported throughout. *R0* is the
backward regime, in which each PAC expectation is formed by the belief
VAR of Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>; it is the forecasting and
scenario mode. *MCE* is fully model-consistent: every expectation
object, including the six PAC expectation terms, permanent income, the
ten-year rate and the expected real interest-rate spread that sets the
exchange rate, is solved forward under perfect foresight (the wage-slack
term reads the lagged unemployment gap in every regime), the PAC terms
by the $`m=1`$ recursion of
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>. *HY* (hybrid) solves the
financial-market expectations forward and keeps the belief VAR
elsewhere. Every MCE and HY number is the difference between a shocked
solve and that regime’s own no-shock solve; no forward-regime level is
published. Real quantities are percentage deviations from the no-shock
path; the unemployment rate and its gap are in percentage points; the
policy and ten-year rates are in annualised percentage points; CPI
inflation is year-ended, in percentage points. A response is quoted as
its extremum over the probe’s window with the quarter of that extremum
(quarter 1 is the impact quarter), and as its *lead lobe* where a path
changes sign.

## The Model of Record: Tests and Scoreboard

The model of record was declared production-ready in September 2026
against three tiers fixed in advance by the programme’s charter. The
**exact** tier requires that permanent supply shocks move output one for
one in the long run, that a permanent shift of the inflation target
moves inflation one for one and nothing real, and that temporary shocks
leave no long-run trace. The **ballpark** tier requires that every
regime solve the standard shock set, that no response be of implausible
magnitude, and that no sign on which the comparator models agree be
lost. The **features** tier requires every block of the archived levels
model to be ported or to be absent on a stated ground. The comparator
class is FR-BDF , ECB-BASE , ECB-(RE)BASE , ECB-MC and the Reserve
Bank’s own models .[^8]

Every change to the model is tested by one of two batteries before it is
adopted. The light battery, run on each change, has a single wall, that
the no-shock references and the standard shock set solve in R0, MCE and
HY, and it then reads every impulse response against its class band. The
full battery adds the forward-regime correctness walls, the long-run
probe, the anticipation tests, the balanced-growth probe, the comparator
overlays and the calibrated-leg sensitivity exhibit. On the model
described in this paper the light battery passes: the standard shock set
solves in every regime (line D1 of the scoreboard); 20, 19 and 20 of the
40 banded cells lie inside their class band in R0, MCE and HY (D2); and
every class-consensus sign the model does not share is a standing
disagreement, 21 regime–cell pairs in all (D3). The three forward-regime
walls, on independence from the solver’s initial guess, on the reversion
of the forward expectation states and on growth neutrality of the PAC
targets, were run separately on the same model and hold.
Table <a href="#tab:properties_dd_scoreboard" data-reference-type="ref"
data-reference="tab:properties_dd_scoreboard">14</a> reproduces the
scoreboard of the most recent battery that scored all six lines and met
the exit condition on each. It was computed on an earlier version of the
model; where the model described here scores differently, the text says
so.

<div id="tab:properties_dd_scoreboard">

| **Line** | **R0** | **MCE** | **HY** |
|:---|:---|:---|:---|
| D0 exact: population, participation, hours, NAIRU and efficiency (LR1, LR2) | pass | pass | pass |
| D0 exact: permanent inflation-target shift (LR4) | pass | pass | pass |
| D0 exact: temporary shocks (LR3) | pass | pass | pass |
| D1 the standard shock set solves | pass | pass | pass |
| D2 banded cells inside the class band (a disclosure) | 20 of 40 | 20 of 40 | 20 of 40 |
| D2$`'`$ no implausible magnitude | none | none | none |
| D3 class-consensus signs (166 of 174 tests agree) | 1 standing | 5 standing | 2 standing |
| D4 anticipation (ten-year and exchange-rate impacts fall with the announcement horizon) | – | pass | not measured |
| D5 correctness walls (solver, identities, exchange-rate sign and phase, balanced growth) | pass | pass | pass |

The scoreboard of the last battery to meet every line, per expectation
regime

</div>

D0 is scored at quarter 200 and D4 in MCE only. The rows are those of a
battery on an earlier version of the model. On the model described in
this paper the light battery scores D2 at 20, 19 and 20 of 40, flags one
cell on D2$`'`$ and counts 21 standing sign disagreements on D3; the
long-run rows of the most recent full battery are reported in
Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a>.

Two lines of the scoreboard are disclosures rather than tests. The D2
inside count records class conformance; a cell outside its band obliges
a re-check and a stated mechanism, not a retune, and the paragraphs
below give the mechanism for the cells a user meets first. D4’s
regime-ordering clause is also a disclosure, because the class itself is
split on it
(Section <a href="#sec:properties:monetary" data-reference-type="ref"
data-reference="sec:properties:monetary">11.3</a>). On the model
described here the plausibility screen D2$`'`$ flags one cell: in MCE
the policy rate falls $`0.93`$ points after a ten per cent real
appreciation, $`3.3`$ times the far edge of its class band ($`-0.28`$ to
$`0`$). The rule responds to the lagged inflation and unemployment gaps,
and in MCE both are larger after the appreciation than in the other
regimes (year-ended CPI inflation $`-1.09`$ points against $`-0.94`$,
unemployment $`+0.94`$ points against $`+0.58`$ and $`+0.57`$). The
screen judges consumption after a permanent commodity-price rise against
an absolute bar of two per cent, and it lies at about one per cent in
every regime. The model is used for scenario work in all three regimes
with the standing disclosures that every scenario report prints
(`auspac/scenario/DISCLOSURES.txt`, cited below by line number).
Appendix <a href="#app:record" data-reference-type="ref"
data-reference="app:record">20</a> lists the model’s dimensions and the
coefficients it estimates on its own history.

## Long-Run Neutrality

The exact tier is measured by a long-run probe that fires eighteen arms
in each regime and reads every object of interest at quarter 200
(`auspac/probes/lr_neutrality_report.txt`). An object passes when it
lies within its tolerance of the required value at quarter 200 *and* has
settled, meaning it moved by less than the tolerance over the last forty
quarters; an object inside the band but still travelling through it
fails. The tolerance is 0.05 for the supply and target arms (LR1, LR2,
LR4) and 0.01 per cent of the level for the temporary arms (LR3; 0.05
percentage points of quarterly GDP for the net-foreign-asset ratio). The
probe runs only in the full battery, and its most recent run is on a
version of the model that predates the final revisions to the
equilibrium real exchange rate
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>) and to the expectation terms
of the investment and consumption equations; the responses to the
standard shocks in the sections that follow are on the model described
here. Table <a href="#tab:properties_dd_lr" data-reference-type="ref"
data-reference="tab:properties_dd_lr">15</a> reports the GDP and
inflation rows.

<div id="tab:properties_dd_lr">

| **Arm** | **Object** | **Required** | **R0** | **MCE** | **HY** |
|:---|:---|---:|---:|---:|---:|
| LR1 population $`+1`$% (heads, trend heads, trend hours) | GDP (%) | $`+1.000`$ | $`+1.017`$ | $`+1.008`$ | $`+1.016`$ |
| LR2 participation $`+1`$% | GDP (%) | $`+1.000`$ | $`+1.017`$ | $`+1.008`$ | $`+1.016`$ |
| LR2 trend hours per head $`+1`$% | GDP (%) | $`+1.000`$ | $`+1.017`$ | $`+1.008`$ | $`+1.016`$ |
| LR2 labour efficiency $`+1`$% | GDP (%) | $`+1.000`$ | $`+1.018`$ | $`+1.009`$ | $`+1.018`$ |
| LR2 NAIRU $`-1`$ pp, permanent | GDP (%) | $`+1.038`$ | $`+1.055`$ | $`+1.037`$ | $`+1.053`$ |
| LR4 inflation target $`+1`$ pp, permanent | CPI inflation (pp ann.) | $`+1.000`$ | $`+1.000`$ | $`+1.000`$ | $`+1.000`$ |
| LR4 inflation target $`+1`$ pp, permanent | GDP (%) | $`0.000`$ | $`-0.001`$ | $`-0.001`$ | $`-0.002`$ |
| LR3 policy rate $`+100`$ bp, one quarter | GDP (%) | $`0.000`$ | $`+0.001`$ | $`+0.001`$ | $`+0.002`$ |

Long-run neutrality at quarter 200

</div>

Deviation from the no-shock path at quarter 200. Source:
`auspac/probes/lr_neutrality_report.txt`, the most recent run of the
long-run probe (model 662c5b76bc38).

Permanent supply shocks scale GDP one for one in every regime:
population, participation, hours and labour efficiency each move GDP by
between $`+1.008`$ and $`+1.018`$ per cent at quarter 200 against a
required $`+1`$ and a tolerance of 0.05, and the settlement test passes
on every GDP row of those arms. A permanent one-point fall in the NAIRU
raises GDP by $`1.037`$ to $`1.055`$ per cent against a required
$`1.038`$. A permanent one-point rise in the inflation target raises
inflation one for one in all three regimes and leaves GDP within
$`0.002`$ per cent of its no-shock path, the property the target terms
of the policy rule and of the price and wage laws are built to deliver
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). No arm fails to solve.

Over all eighteen arms and three regimes the probe scores 1,119 wall
rows, of which 1,032 pass and 87 fail (disclosure 96). Seventeen of the
failures are on the permanent supply arms. Fifteen are the non-mining
business capital stock, which settles at $`0.90`$ to $`0.94`$ of the
shock in every regime against a required one: the user cost of capital
reads the relative price of capital goods, which moves with the real
exchange rate after a supply shock, so the capital stock does not scale
one for one, and with that leg of the user cost switched off these rows
pass. A requirement that allows for the relative-price movement has not
been stated, so the rows are kept as failures. The other two are exports
after a world-wide efficiency rise, $`+1.06`$ per cent in R0 and HY
against a required one. In the model described here three exogenous
demand levels (rest-of-economy demand, farm investment and farm
inventories) scale with efficiency and labour supply, and R0 exports end
within $`0.01`$ of one at fifty years (disclosure 97); the two rows
belong to the earlier version on which the probe last ran. The remaining
70 failures are on the temporary arms (19 in R0, 19 in MCE and 32 in
HY). Most are capital, export and real-exchange-rate rows inside or near
their tolerance that are still moving at quarter 200, and the largest
are net foreign assets, which return slowly: fifty years after a ten per
cent appreciation they are still $`1.9`$ per cent of quarterly GDP below
their no-shock path in R0 ($`1.0`$ in MCE and $`1.7`$ in HY), and after
a cost-push shock $`1.2`$ to $`2.1`$ per cent above it, in each case
smaller than ten years earlier (disclosures 13 and 96). The exact tier
for temporary shocks is therefore met only in the weaker sense that
these traces are small, disclosed and converging.

Two permanent demand-composition shocks are reported without a wall,
because the policy rule carries no neutral-rate term and so cannot
absorb a permanent shift in the composition of demand (disclosure 7).
The equilibrium real exchange rate reads the commodity-price trend and a
trade term, world demand relative to home effective labour supply
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>), so the room that a permanent
world-demand or commodity-price shift needs is made by the exchange rate
rather than by the rule: in R0 the unemployment gap that either leaves
250 years later is under 0.01 percentage points (disclosure 98). A
permanent shift in public or private demand has no such channel, since
the equilibrium real exchange rate does not read either, and leaves a
small standing unemployment gap and a correspondingly small departure of
inflation from target (disclosure 98). On the class table the permanent
world-demand shock leaves R0 GDP $`0.02`$ per cent below its no-shock
path at quarter 200 and the permanent ten per cent commodity-price rise
leaves it $`0.46`$ per cent above. The R0 no-shock path closes its gaps:
on the record’s own battery the output gap is $`0.004`$ per cent and the
unemployment gap $`0.003`$ points at its horizon. The MCE no-shock path,
solved on its own calibration pair, does not close its unemployment gap
(about $`-0.47`$ points at quarter 200 on the long-run probe’s run),
which is one reason the forward regimes publish only differences from
their own no-shock path (disclosure 9).

## Monetary Policy Transmission

The policy rate follows an inertial rule on last quarter’s inflation and
unemployment gaps (`consumption_joint.mod`, line 2584),
``` math
i^{gap}_t \;=\; \rho_i\, i^{gap}_{t-1} \;+\; \phi_\pi\, \pi^{gap,tar}_{t-1} \;+\; \phi_u\, u^{gap}_{t-1} \;+\; \varepsilon^{i}_t ,
```
where $`i^{gap}`$ (`AU_I_GAP`) is the policy-rate gap and
$`\pi^{gap,tar}`$ (`AU_PI_GAP_TAR`) the gap of quarterly inflation from
the target path, both in per cent per quarter, and $`u^{gap}`$
(`AU_U_GAP`) the unemployment gap in percentage points. The coefficients
are $`\rho_i = 0.92`$ (`au_taylor_rho`), $`\phi_\pi = 0.0815`$
(`au_taylor_pi_r`) and $`\phi_u = -0.0273`$ (`au_taylor_u_r`). The
long-run response to a sustained inflation gap,
$`\phi_\pi/(1-\rho_i) \approx 1.02`$, is just above one, and the rule
has no neutral-rate term (disclosures 19 and 33). The perceived
inflation anchor adapts to realised inflation around the target with
weights $`0.30`$ (`au_omega_pibar`) and $`0.93`$ (`au_lambda_pibar`)
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). The monetary shock is a
$`+25`$ basis point quarterly ($`+100`$ basis points annualised)
innovation to the rule for one quarter, fired together with its
belief-VAR partner so that agents’ beliefs see the same rate path.

<div id="tab:properties_dd_monetary">

| **Variable** | **Class band** | **R0** | **MCE** | **HY** |
|:---|:--:|---:|---:|---:|
| GDP (%) | $`[-0.68, -0.147]`$ | $`-0.32`$ (Q10) | $`-0.31`$ (Q8) | $`-0.34`$ (Q10) |
| Consumption (%) | $`[-0.30, -0.12]`$ | $`-0.27`$ (Q13) | $`-0.25`$ (Q9) | $`-0.28`$ (Q13) |
| Business investment (%) | $`[-3.3, -0.67]`$ | $`-1.34`$ (Q15) | $`-1.18`$ (Q12) | $`-1.39`$ (Q15) |
| Dwelling investment (%) | $`[-2.5, -0.64]`$ | $`-0.93`$ (Q8) | $`-0.92`$ (Q7) | $`-0.93`$ (Q8) |
| Exports (%) | $`[-0.95, -0.16]`$ | $`-0.09`$ (Q10) | $`-0.10`$ (Q10) | $`-0.11`$ (Q10) |
| Imports (%) | $`[-1.52, -0.25]`$ | $`-0.36`$ (Q18) | $`-0.27`$ (Q16) | $`-0.38`$ (Q20) |
| Unemployment rate (pp) | $`[0.11, 0.22]`$ | $`+0.12`$ (Q10) | $`+0.20`$ (Q6) | $`+0.12`$ (Q10) |
| CPI inflation, year-ended (pp) | $`[-0.157, -0.054]`$ | $`-0.20`$ (Q11) | $`-0.25`$ (Q9) | $`-0.21`$ (Q11) |
| Real exchange rate (%, $`-`$ = appreciation) | $`[-2.4, -0.4]`$ | $`-0.87`$ (Q6) | $`-0.90`$ (Q5) | $`-0.98`$ (Q6) |
| Ten-year rate (pp ann.) | $`[0.108, 0.275]`$ | $`+0.23`$ (Q1) | $`+0.21`$ (Q1) | $`+0.22`$ (Q1) |

A $`+100`$ basis point policy-rate shock: extremum and quarter, by
regime

</div>

Extremum over the probe’s window, from
`auspac/probes/class_table_report.txt`; quarter 1 is the impact quarter.
Bands are the class bands of `auspac/parity/class_bands.txt` and are
comparisons, not requirements.

Table <a href="#tab:properties_dd_monetary" data-reference-type="ref"
data-reference="tab:properties_dd_monetary">16</a> gives the response by
regime. Output troughs at $`-0.32`$ per cent in R0, $`-0.31`$ per cent
in MCE and $`-0.34`$ per cent in HY, in quarters 8 to 10 and inside the
class band in every regime. Business investment falls most, by $`1.18`$
to $`1.39`$ per cent in quarters 12 to 15, and dwelling investment by
about $`0.92`$ per cent in quarters 7 and 8; both are inside their
bands. Consumption troughs at $`-0.27`$, $`-0.25`$ and $`-0.28`$ per
cent, inside the band’s $`-0.30`$ edge; the consumption target’s
real-rate term is carried at FR-BDF’s value because the Australian
estimate cannot be distinguished from it, and the consumption equation’s
error-correction speed is calibrated at 0.12 (disclosures 11 and 37).
Unemployment rises $`0.12`$ points in R0 and HY and $`0.20`$ points in
MCE, inside the band of $`0.11`$ to $`0.22`$. The real exchange rate
appreciates $`0.87`$ to $`0.98`$ per cent by quarters 5 and 6 and
imports fall $`0.27`$ to $`0.38`$ per cent, both inside their bands. The
ten-year rate rises $`0.21`$ to $`0.23`$ points on impact, inside the
class band and inside the Australian event-study range of $`0.20`$ to
$`0.40`$ points per 100 basis points; in R0 it is a discounted sum over
the current quarter’s policy-rate gap and belief states, and so moves in
the impact quarter.

Two legs lie outside their bands in every regime. Exports fall only
$`0.09`$ to $`0.11`$ per cent, short of the band’s $`-0.16`$ edge by
$`0.05`$ to $`0.07`$. Year-ended CPI inflation troughs at $`-0.20`$
points in R0, $`-0.25`$ in MCE and $`-0.21`$ in HY, beyond the class
band’s $`-0.157`$ edge by $`0.04`$ to $`0.09`$ points; against the
Reserve Bank comparator range of $`-0.10`$ to $`-0.25`$ points per 100
basis points, R0 and HY lie inside and MCE at its edge. Most of the
monetary transmission to prices runs through the demand leg of the
market price law, which is calibrated to FR-BDF because the Australian
estimate is wrong-signed and not identified (disclosure 3); in the
sensitivity exhibit below, at half and at twice its value the R0 CPI
trough is $`-0.10`$ and $`-0.32`$ points. The deeper inflation response
is disclosed, not tuned.

The three regimes give nearly the same output trough: MCE’s is
marginally the shallowest, R0’s $`0.01`$ points deeper, and the hybrid’s
the deepest, outside the bracket formed by the other two. In FR-BDF 2026
the VAR-based, MCE and hybrid troughs are about $`-0.21`$, $`-0.28`$ and
$`-0.34`$ per cent, so the forward regimes deepen the response; in
ECB-(RE)BASE the full model-consistent response is the shallowest. The
class is split on this point, and the ordering is disclosed rather than
scored. The anticipation tests, which ask that the ten-year and
exchange-rate impacts of an announced rate rise decline with the
announcement horizon, are measured in MCE in the full battery and pass.
Announced rate rises move business investment before they arrive,
because the user cost reads the forward ten-year yield (disclosure 21).

Six coefficients on the transmission path are calibrated rather than
estimated and are carried in a sensitivity exhibit: the price law’s
demand leg ($`0.154`$ on the non-mining demand gap, `au_pq_ygap_sr`),
the capital-gain term in the user cost (`au_rkb_cgk`, whose smoother is
calibrated to ECB-MC’s value; disclosure 10), the rule’s slack weight,
the consumption target’s real-rate term, and two legs of the
exchange-rate gap law that the law in use does not read, the
uncovered-interest-parity loading (`au_s_uip`) and the net-foreign-asset
loading (`au_s_nfa`, set to zero). None is drawn in the parameter fan,
so each is shown at half and twice its value in R0
(`auspac/probes/calibrated_leg_sensitivity_report.txt`). The exhibit is
computed in the full battery, and like the long-run probe its most
recent run is on the earlier version of the model described in
Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a>, so its
shipped-value row differs slightly from the responses quoted above (an
R0 GDP trough of $`-0.30`$ per cent and a CPI trough of $`-0.18`$
points, against $`-0.32`$ and $`-0.20`$). Across the eight variants of
the four active legs the monetary GDP trough ranges from $`-0.28`$ to
$`-0.33`$ per cent and the unemployment peak from $`+0.10`$ to $`+0.11`$
points; the CPI trough ranges from $`-0.10`$ to $`-0.32`$ points, both
ends from the price law’s demand leg, and the real-rate term and the
price demand leg move the GDP trough most. The exchange-rate shock’s GDP
response moves by at most $`0.05`$ per cent in any variant, the fiscal
multiplier by less than $`0.01`$, and the two exchange-rate legs leave
every headline unchanged.

## Responses to Other Shocks

Table <a href="#tab:s11:auspac_three_regime" data-reference-type="ref"
data-reference="tab:s11:auspac_three_regime">17</a> sets every banded
cell of the standard shock set against its class band in the three
regimes. It is generated from the class-table report and guarded against
drift, so no number in it is typed. Of the forty banded cells, 20 lie
inside the band in R0, 19 in MCE and 20 in HY. Of the cells outside, ten
in R0 and HY and nine in MCE are cells on which the archived levels
model is also outside, on the same side of the same band; the model of
record reproduces those misses rather than introducing them. The
farthest from their bands are the policy rate after a ten per cent
appreciation (about three times the band’s edge) and the real exchange
rate after a permanent commodity-price rise (about two and a half times
the edge). Every outside cell has a stated mechanism, and the paragraphs
below give the ones a user meets first.

<div id="tab:s11:auspac_three_regime">

| Shock | Variable | Class band | R0 (VAR) | MCE | Hybrid |
|:---|:---|:--:|---:|---:|---:|
| eps_g | Business inv. (%) | \[0.58, 1.32\] | -0.88$`^{\dagger}`$ | +0.70 | -0.97$`^{\dagger}`$ |
| eps_g | Consumption (%) | \[-0.75, -0.24\] | -0.68 | -0.38 | -0.66 |
| eps_g | CPI inflation y/y (pp) | \[0.147, 0.445\] | +0.52$`^{\dagger}`$ | +0.53$`^{\dagger}`$ | +0.52$`^{\dagger}`$ |
| eps_g | Exports (%) | \[-0.83, -0.28\] | -0.10$`^{\dagger}`$ | -0.08$`^{\dagger}`$ | -0.10$`^{\dagger}`$ |
| eps_g | GDP (%) | \[0.855, 1.24\] | +1.24 | +1.17 | +1.24 |
| eps_g | Imports (%) | \[0.41, 1.13\] | +1.00 | +0.71 | +0.97 |
| eps_g | Policy rate (pp ann.) | \[0.22, 0.28\] | +0.43$`^{\dagger}`$ | +0.35$`^{\dagger}`$ | +0.42$`^{\dagger}`$ |
| eps_g | Unemployment gap (pp) | \[-0.44, -0.19\] | -0.43 | -0.47$`^{\dagger}`$ | -0.43 |
| eps_g | Unemployment (pp) | \[-0.44, -0.19\] | -0.43 | -0.47$`^{\dagger}`$ | -0.43 |
| eps_i | Business inv. (%) | \[-3.3, -0.67\] | -1.34 | -1.18 | -1.39 |
| eps_i | Consumption (%) | \[-0.3, -0.12\] | -0.27 | -0.25 | -0.28 |
| eps_i | CPI inflation y/y (pp) | \[-0.157, -0.054\] | -0.20$`^{\dagger}`$ | -0.25$`^{\dagger}`$ | -0.21$`^{\dagger}`$ |
| eps_i | Dwelling inv. (%) | \[-2.5, -0.64\] | -0.93 | -0.92 | -0.93 |
| eps_i | Exports (%) | \[-0.95, -0.16\] | -0.09$`^{\dagger}`$ | -0.10$`^{\dagger}`$ | -0.11$`^{\dagger}`$ |
| eps_i | GDP (%) | \[-0.68, -0.147\] | -0.32 | -0.31 | -0.34 |
| eps_i | 10-year rate (pp ann.) | \[0.108, 0.275\] | +0.23 | +0.21 | +0.22 |
| eps_i | Imports (%) | \[-1.52, -0.25\] | -0.36 | -0.27 | -0.38 |
| eps_i | Real exchange rate (%) | \[-2.4, -0.4\] | -0.87 | -0.90 | -0.98 |
| eps_i | Unemployment gap (pp) | \[0.11, 0.22\] | +0.12 | +0.20 | +0.12 |
| eps_i | Unemployment (pp) | \[0.11, 0.22\] | +0.12 | +0.20 | +0.12 |
| eps_s | Business inv. (%) | \[-2.6, 1.7\] | -1.29 | -1.34 | -1.25 |
| eps_s | Consumption (%) | \[-0.9, 0.3\] | -0.31 | -0.30 | -0.28 |
| eps_s | CPI inflation y/y (pp) | \[-0.8, -0.386\] | -0.94$`^{\dagger}`$ | -1.09$`^{\dagger}`$ | -0.94$`^{\dagger}`$ |
| eps_s | Dwelling inv. (%) | \[-0.65, 3\] | +1.16 | +1.36 | +1.14 |
| eps_s | Exports (%) | \[-3.55, -2.25\] | -1.12$`^{\dagger}`$ | -1.10$`^{\dagger}`$ | -1.12$`^{\dagger}`$ |
| eps_s | GDP (%) | \[-1.42, -0.3\] | -1.32 | -1.32 | -1.30 |
| eps_s | Imports (%) | \[-2.05, 1.2\] | +2.43$`^{\dagger}`$ | +2.35$`^{\dagger}`$ | +2.46$`^{\dagger}`$ |
| eps_s | Policy rate (pp ann.) | \[-0.28, 0\] | -0.75$`^{\dagger}`$ | -0.93$`^{\dagger}`$ | -0.73$`^{\dagger}`$ |
| eps_s | Unemployment (pp) | \[0.353, 0.353\] | +0.58$`^{\dagger}`$ | +0.94$`^{\dagger}`$ | +0.57$`^{\dagger}`$ |
| eps_tot_perm | Business inv. (%) | \[0.37, 3\] | +2.42 | +2.43 | +2.66 |
| eps_tot_perm | Consumption (%) | \[0.24, $`\infty`$\] | +1.01 | +0.94 | +1.02 |
| eps_tot_perm | CPI inflation y/y (pp) | \[0.01, 0.1\] | -0.21$`^{\dagger}`$ | +0.15$`^{\dagger}`$ | -0.21$`^{\dagger}`$ |
| eps_tot_perm | GDP (%) | \[0.33, 0.35\] | +0.46$`^{\dagger}`$ | +0.49$`^{\dagger}`$ | +0.53$`^{\dagger}`$ |
| eps_tot_perm | Policy rate (pp ann.) | \[0.12, $`\infty`$\] | -0.00$`^{\dagger}`$ | -0.09$`^{\dagger}`$ | -0.16$`^{\dagger}`$ |
| eps_tot_perm | Real exchange rate (%) | \[-1.5, -1\] | -3.99$`^{\dagger}`$ | -4.07$`^{\dagger}`$ | -4.01$`^{\dagger}`$ |
| eps_wdr | Business inv. (%) | \[0.165, 0.55\] | -0.14$`^{\dagger}`$ | -0.10$`^{\dagger}`$ | -0.10$`^{\dagger}`$ |
| eps_wdr | Exports (%) | \[0.34, 0.95\] | +0.27$`^{\dagger}`$ | +0.26$`^{\dagger}`$ | +0.27$`^{\dagger}`$ |
| eps_wdr | GDP (%) | \[0.105, 0.21\] | -0.02$`^{\dagger}`$ | +0.04$`^{\dagger}`$ | +0.04$`^{\dagger}`$ |
| eps_wdr | Imports (%) | \[0.43, 0.565\] | +0.30$`^{\dagger}`$ | +0.33$`^{\dagger}`$ | +0.31$`^{\dagger}`$ |
| eps_wdr | Policy rate (pp ann.) | \[0.06, 0.06\] | +0.01$`^{\dagger}`$ | -0.02$`^{\dagger}`$ | +0.01$`^{\dagger}`$ |
| Inside band |  |  | 20/40 | 19/40 | 20/40 |

dd/PF auspac: standard shocks under three expectation regimes against
the class band

</div>

Extremum of the response over the inner window; $`^{\dagger}`$ outside
the class band; n.s. = the regime refuses the arm. Bands:
`class_bands.txt` v2. MCE uses AUSPAC’s m=1 forward recursion on each
host’s live target (the Hybrid keeps the hosts’ belief expectations),
not Dynare’s native order-$`m`$ PAC/MCE form; on the +100 bp response
the two forms’ expectation terms differ by up to 9.1e-05 per quarter
(consumption, ratio 0.28 to the native term; row DB2.6).

#### Government spending.

A rise in government consumption sized to one per cent of GDP at its
peak raises GDP by $`1.24`$ per cent in R0 and HY and $`1.17`$ per cent
in MCE, in the second quarter and inside the class band of $`0.86`$ to
$`1.24`$. Unemployment falls $`0.43`$ points in R0 and HY and $`0.47`$
points in MCE, the last $`0.03`$ beyond the band’s edge; about
three-quarters of the impact is public-sector hiring, a channel the
class’s spending shocks do not carry (disclosure 15). Imports rise
$`0.71`$ to $`1.00`$ per cent, inside their band. Consumption rises
about $`0.21`$ per cent in the second quarter in R0 and HY and then
falls, troughing at $`-0.68`$ per cent in R0, $`-0.38`$ in MCE and
$`-0.66`$ in HY, inside the class’s late trough of $`-0.24`$ to
$`-0.75`$; permanent income does not net government spending (disclosure
23), and the slow R0 and HY tail is the calibrated persistence of
permanent income ($`0.95`$, `au_yp_rho`). Business investment rises on
impact in every regime (about $`0.6`$ per cent) and in MCE peaks at
$`+0.70`$ per cent in quarter 3, inside the band, but in R0 and HY the
later fall is larger, $`-0.88`$ and $`-0.97`$ per cent around quarters
21 to 23, as the higher policy rate crowds it out; those two cells are
outside a band in which the class has investment rising, as the archived
model’s are. Three legs are outside in every regime. Year-ended CPI
inflation rises $`0.52`$ to $`0.53`$ points, above the band’s $`0.445`$
edge, and the policy rate rises $`0.35`$ to $`0.43`$ points against a
class range of $`0.22`$ to $`0.28`$, as the rule follows the larger
inflation response. Exports fall $`0.08`$ to $`0.10`$ per cent against a
band of $`-0.28`$ to $`-0.83`$, with the real exchange rate appreciating
$`0.49`$ to $`0.60`$ per cent.

#### The exchange rate.

A ten per cent real appreciation lowers GDP by $`1.32`$ per cent in R0
and MCE and $`1.30`$ per cent in HY, inside the band of $`-0.30`$ to
$`-1.42`$. The gap law’s persistence carries the appreciation to about
twelve per cent in the second quarter before it decays. The appreciation
lowers mining cash flow in Australian dollars, and business investment
falls $`1.25`$ to $`1.34`$ per cent, inside its band. Exports fall only
$`1.10`$ to $`1.12`$ per cent, short of the band of $`-2.25`$ to
$`-3.55`$ (the archived model was beyond the band on the other side),
and imports rise $`2.35`$ to $`2.46`$ per cent, about twice the band’s
upper edge of $`1.2`$. Year-ended CPI inflation falls $`0.94`$ points in
R0 and HY and $`1.09`$ points in MCE, $`0.14`$ to $`0.29`$ points beyond
the class band’s edge of $`-0.80`$, as the archived model is. The
pass-through runs through the import deflators and the consumption
deflator, both estimated in FR-BDF’s form on Australian data (disclosure
61), and its second round through the demand leg of the market price law
(disclosure 3). The rule eases $`0.75`$ points in R0, $`0.73`$ in HY and
$`0.93`$ in MCE, beyond the band’s edge of $`-0.28`$ (the MCE cell is
the one D2$`'`$ flag), and unemployment rises $`0.57`$ to $`0.58`$
points in R0 and HY and $`0.94`$ points in MCE against a band that is a
single point estimate of $`0.353`$. Consumption falls $`0.28`$ to
$`0.31`$ per cent, inside a class band that is split in sign. Dwelling
investment falls about $`0.3`$ per cent in the first year and then rises
$`1.14`$ to $`1.36`$ per cent by quarters 14 to 16 as the rule eases and
house prices rise, inside its band. A conditioned exchange-rate leg in a
scenario sets the real exchange-rate gap, not the nominal rate
(disclosure 14).

#### Commodity prices.

The commodity arm is a realised permanent rise: the observed price steps
with its trend. The commodity price is the real US-dollar index, and the
mining cash flow it generates is converted to Australian dollars at the
total real exchange rate (disclosure 4). The equilibrium real exchange
rate appreciates with the commodity trend in two parts, a direct part
with elasticity $`0.214`$ (`au_theta_rer_com`) and a slower part that
builds with a three-year half-life to a further $`0.186`$
(`au_pcib_theta`); the long-run elasticity of $`0.40`$ equals the
model’s own levels regression on the real trade-weighted index and lies
below the Reserve Bank’s published estimates of $`0.60`$ to $`0.98`$
(disclosure 92). The real exchange rate appreciates about $`2.2`$ to
$`2.3`$ per cent on impact and about $`4.0`$ per cent in the long run in
every regime, against a class band of $`1.0`$ to $`1.5`$. A permanent
ten per cent rise raises business investment by $`2.4`$ to $`2.7`$ per
cent and consumption by about one per cent, both inside their bands; the
consumption target reads real after-tax income, which carries the
terms-of-trade gain (disclosures 4 and 49), and the public share of the
gain, which the budget books as company tax and royalties, reaches
households through the budget (disclosures 77 and 79). GDP first dips
about $`0.17`$ per cent by quarter 5 in R0 and HY as the appreciation
lowers exports, and then rises to $`0.46`$ to $`0.53`$ per cent, about
one and a half times the class band of $`0.33`$ to $`0.35`$. The GDP and
exchange-rate bands come from comparators that fire a *temporary*
commodity-price shock against the model’s permanent one, so these are
weak comparisons; the archived model is outside on the same side of
both. Year-ended CPI inflation rises $`0.14`$ points in the impact
quarter and then, in R0 and HY, falls to $`-0.21`$ points by quarter 11
as the appreciation passes through, where the class has inflation rising
($`0.01`$ to $`0.10`$); in MCE the rise, $`0.15`$ points, is the larger
lobe. The policy rate first rises about $`0.05`$ points in every regime;
it then ends close to its no-shock path in R0 and eases $`0.09`$ points
in MCE and $`0.16`$ points in HY, where the class has it rising at least
$`0.12`$. The inflation sign in R0 and HY and the policy-rate sign in
MCE and HY are standing class-sign disagreements (scoreboard D3). The
foreign owners of mining are paid out of the commodity receipts, net of
company tax, royalties and the depreciation of mining capital
(disclosures 77 and 79), and net foreign assets accumulate the nominal
trade balance, which carries the receipts that pay them (disclosure 63).

#### World demand.

A permanent one per cent rise in world demand raises GDP by $`0.04`$ per
cent in quarter 4 in MCE and HY, and in R0 leads at $`+0.02`$ per cent
in the impact quarter before ending $`0.02`$ per cent below its no-shock
path at quarter 200, all below the class band of $`0.105`$ to $`0.21`$.
Exports rise $`0.26`$ to $`0.27`$ per cent, below the band’s lower edge
of $`0.34`$, and imports $`0.30`$ to $`0.33`$ per cent against a band of
$`0.43`$ to $`0.57`$. The shortfall is structural. Resource exports,
about half of all exports, are set by capacity rather than by foreign
demand, a disclosed departure from the class (disclosure 12), and the
real exchange rate appreciates by up to $`0.57`$ per cent in every
regime, its equilibrium having a trade term that reads world demand
relative to home supply, which offsets part of the export gain; world
demand is a pure demand shock, with no spillover to domestic potential
(disclosures 12 and 62). Business investment falls $`0.10`$ to $`0.14`$
per cent where the class has it rising, one of the model’s standing sign
disagreements (scoreboard D3).

#### Supply and anchor shocks.

A permanent one-point fall in the NAIRU lowers unemployment by about
$`1.2`$ points by quarters 7 to 10 in every regime, the policy rate
eases by up to $`0.41`$ points in R0 and HY and $`0.23`$ points in MCE,
and GDP converges to the long-run gain of
Table <a href="#tab:properties_dd_lr" data-reference-type="ref"
data-reference="tab:properties_dd_lr">15</a>. A permanent one per cent
rise in labour efficiency raises GDP to a peak of $`1.00`$ to $`1.03`$
per cent between quarters 90 and 115. Unemployment first rises about
$`0.19`$ points, as output follows the higher productivity only
gradually, and year-ended CPI inflation falls $`0.18`$ points in R0 and
HY, the class sign; in MCE it rises $`0.14`$ points, a standing sign
disagreement (scoreboard D3). A permanent one per cent rise in
population raises GDP by $`1.00`$ to $`1.05`$ per cent and dwelling
investment by $`2.9`$ to $`3.1`$ per cent within seven quarters, while
unemployment rises by $`0.87`$ to $`0.98`$ points in the first two
quarters, as the labour force grows before employment does. A temporary
one-point rise in the perceived inflation anchor, with the target
unchanged, raises GDP by about $`0.3`$ per cent in R0 and HY and
$`0.24`$ per cent in MCE, mainly through business investment, which
rises $`2.8`$ to $`3.0`$ per cent: the user cost of capital deducts the
anchor’s excess over the target, so a higher perceived anchor lowers the
real user cost. Inflation rises $`0.10`$ to $`0.15`$ points and the
policy rate $`0.10`$ to $`0.13`$ points. The rule reads inflation
against the target path rather than against the perceived anchor, so the
model is not suited to studying a de-anchoring of expectations. With the
government-spending arm, this arm carries the largest share of the slow
long-run rows of
Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a>, 30 of the 70
failures on the temporary arms.

#### Term premium, cost-push and demand residuals.

A 100 basis point term-premium shock lowers GDP by $`0.19`$ per cent in
R0 and HY (quarter 14) and $`0.15`$ per cent in MCE (quarter 9), through
business investment ($`-1.46`$ to $`-1.66`$ per cent), whose user cost
reads the ten-year rate, and through household financial wealth, which
is revalued on changes in the ten-year and cost-of-equity yields
(disclosure 43); consumption falls $`0.15`$ to $`0.18`$ per cent.
Dwelling investment rises slightly, $`0.11`$ per cent, where the class
has it falling, a standing sign disagreement (scoreboard D3), and the
exchange-rate gap law has no long-rate leg, so the real exchange rate
moves only as the policy rate eases, depreciating $`0.11`$ to $`0.15`$
per cent (disclosure 24). A one-point cost-push shock to the non-mining
value-added deflator raises year-ended CPI inflation by about $`1.1`$
points by quarter 4 and lowers GDP by $`0.15`$ to $`0.18`$ per cent; the
policy rate rises $`0.27`$ to $`0.30`$ points and unemployment $`0.05`$
to $`0.12`$ points. The real exchange rate appreciates $`0.3`$ to
$`0.6`$ per cent where the class has it depreciating, a standing sign
disagreement: the gap law prices the expected real interest-rate spread,
which the higher policy rate widens. A consumption residual sized to one
per cent of GDP raises GDP by about $`0.90`$ per cent at quarter 2, with
imports absorbing about $`1.2`$ per cent of their own level and the
policy rate rising $`0.28`$ to $`0.30`$ points. No class band is set for
these three shocks.

## Comparison with Peer Models

Two comparisons complement the class bands: one against the published
responses of the Reserve Bank’s model suite and its DSGE models, and one
against the published impulse-response figures of the euro-area PAC
family, re-created in the model at each paper’s own shock size and
closure. Both are comparisons in the sense of the class bands: a
difference obliges a re-check and a disclosure, not a retune.

### The Australian model suite

Table <a href="#tab:properties_dd_australia" data-reference-type="ref"
data-reference="tab:properties_dd_australia">18</a> places the model’s
responses beside the Australian evidence assembled for the deployment
review. The peer numbers are those stated in, or read off the figures
of, the Reserve Bank’s survey of its models , which reports MARTIN and
DINGO, the Bank’s multi-sector DSGE model (Research Discussion Paper
2015-07) and its extension with a housing sector (Research Discussion
Paper 2018-04). Where a figure was read rather than a number stated, the
value is approximate to a gridline.

<div id="tab:properties_dd_australia">

| **Shock and variable** | **Australian models** | **AUSPAC R0 / MCE / HY** |
|:---|:---|:---|
| $`+100`$ bp: GDP (%) | MARTIN $`\approx -0.45`$ (Q3–4); DINGO $`\approx -0.5`$ to $`-0.6`$ (Q6–7); multi-sector DSGE $`-0.6`$ (Q3–4); with housing $`-0.4`$ (Q5); suite range $`-\tfrac14`$ to $`-1`$ after one to two years | $`-0.32`$ / $`-0.31`$ / $`-0.34`$ (Q8–10) |
| $`+100`$ bp: CPI inflation (pp) | MARTIN $`\approx -0.10`$ after six to eight quarters; DINGO $`\approx -0.15`$ after four quarters; suite range $`-\tfrac18`$ to $`-\tfrac12`$ | $`-0.20`$ / $`-0.25`$ / $`-0.21`$ (year-ended) |
| $`+100`$ bp: consumption (%) | MARTIN cash-flow channel $`\approx -0.15`$; multi-sector DSGE $`\approx -0.3`$, about half of GDP | $`-0.27`$ / $`-0.25`$ / $`-0.28`$ |
| $`+100`$ bp: investment (%) | multi-sector DSGE, total $`\approx -3`$; with housing, dwellings $`\approx -2.5`$ | business $`-1.34`$ / $`-1.18`$ / $`-1.39`$; dwellings $`-0.93`$ / $`-0.92`$ / $`-0.93`$ |
| $`+100`$ bp: exchange rate (%) | multi-sector DSGE $`\approx 1.2`$ appreciation on impact; the exchange-rate channel one-quarter to two-thirds of the GDP effect at its peak (MARTIN, DINGO) | $`0.87`$ / $`0.90`$ / $`0.98`$ real appreciation (Q5–6) |
| 10% appreciation: GDP (%) | multi-sector DSGE $`-0.3`$; with housing $`\approx -0.6`$ | $`-1.32`$ / $`-1.32`$ / $`-1.30`$ |
| 10% appreciation: CPI inflation (pp) | multi-sector DSGE $`-0.4`$ annualised on impact; with housing $`\approx -0.8`$ | $`-0.94`$ / $`-1.09`$ / $`-0.94`$ (year-ended) |
| 10% appreciation: consumption and investment (%) | multi-sector DSGE: both rise ($`\approx +0.3`$ and $`+1.7`$ at Q6) | consumption $`-0.31`$ / $`-0.30`$ / $`-0.28`$; business $`-1.29`$ / $`-1.34`$ / $`-1.25`$ |
| $`+10`$% commodity prices: GDP (%) | multi-sector DSGE $`\approx +0.33`$, with housing $`+0.35`$ (both temporary shocks) | $`+0.46`$ / $`+0.49`$ / $`+0.53`$ (permanent shock) |

The model of record against the Australian model suite

</div>

Australian numbers from
`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db4/au_evidence.md`,
Part A, with the page or figure cited there; AUSPAC numbers from the
class-table report on the model described here.

The model’s monetary transmission lies inside the Australian suite on
output and at its deeper end among the point models on inflation. Its
GDP trough of $`-0.31`$ to $`-0.34`$ per cent is shallower than MARTIN’s
and the DSGE models’, inside the survey’s range of a quarter to one per
cent, and arrives in quarters 8 to 10, within the one to two years the
survey reports. Its year-ended CPI response of $`-0.20`$ to $`-0.25`$
points is about twice MARTIN’s and deeper than DINGO’s, inside the
survey’s range of an eighth to a half. Consumption ($`-0.25`$ to
$`-0.28`$ per cent) is close to the multi-sector DSGE model’s and larger
than MARTIN’s cash-flow channel, at about four-fifths of the GDP
response against half in the DSGE model. The model’s monetary real
appreciation, which peaks in quarters 5 and 6, is smaller than the DSGE
model’s impact jump; the survey prints no exchange-rate magnitude for
MARTIN or DINGO, only the channel’s share. On a ten per cent
appreciation the GDP and inflation responses are larger than either DSGE
model’s, and the demand legs disagree with the multi-sector model, in
which consumption and investment both rise. The commodity-price
comparison is not like for like, since both Australian DSGE models fire
a temporary shock. None of these sources prints an unemployment
response, so the model’s unemployment legs are compared with the
euro-area class only.

### The euro-area PAC family

The comparator-overlay exercise re-creates published impulse-response
figures of ECB-BASE, ECB-(RE)BASE, ECB-MC and the two FR-BDF vintages in
the model, at the paper’s shock size and shape, holding the policy rule,
the nominal exchange rate or the fiscal rule fixed wherever the paper
holds them fixed, and overlays the model on the paper’s digitised lines
(`research/comparators/comparator_overlays_2026-09-29/`). On the model
described here the overlays are computed in R0; the standard monetary
experiment, a one-quarter rate rise under the rule, is the class table’s
own and is reported in all three regimes.
Table <a href="#tab:properties_dd_euro" data-reference-type="ref"
data-reference="tab:properties_dd_euro">19</a> collects the headline
comparisons.

<div id="tab:properties_dd_euro">

| **Experiment (paper and figure)** | **Paper** | **AUSPAC** |
|:---|:---|:---|
| $`+100`$ bp, rule on (ECB-(RE)BASE Figs 2–3) | backward $`-0.68`$; hybrid $`-0.59`$; full MCE $`-0.37`$ | $`-0.32`$ / $`-0.31`$ / $`-0.34`$ (R0 / MCE / HY) |
| $`+100`$ bp, rule on (FR-BDF 2026 Fig 4.1.1) | VAR-based $`-0.21`$; hybrid $`-0.34`$; MCE $`-0.28`$ | $`-0.32`$ / $`-0.31`$ / $`-0.34`$ (R0 / MCE / HY) |
| $`+100`$ bp, fiscal rule held (ECB-BASE Fig D.3) | $`-0.53`$ | $`-0.32`$ |
| G $`+1`$% of GDP, decaying 0.9, rates and exchange rate held (FR-BDF 2026 Fig 4.4.1) | $`+0.85`$ (FR-BDF 2019: $`+1.15`$) | $`+1.18`$ |
| World demand $`+1`$% permanent, exchange rate held (ECB-BASE Fig D.8) | $`+0.18`$ | $`+0.06`$ |
| World demand $`+1`$%, decaying 0.9, rates and exchange rate held (FR-BDF 2026 Fig 4.6.1) | $`+0.26`$ (FR-BDF 2019: $`+0.14`$) | $`+0.04`$ |
| Term premium $`+100`$ bp, decaying 0.91, rates and exchange rate held (FR-BDF 2026 Fig 4.2.1) | $`-0.19`$ | $`-0.20`$ |
| Term premium $`+100`$ bp, decaying 0.6 (ECB-BASE Fig D.7) | $`-0.27`$ | $`-0.08`$ |
| Exchange-rate appreciation, rates held (FR-BDF 2026 Fig 4.3.1) | $`-0.98`$ (5.7% on impact) | $`-1.36`$ (10% for eight quarters) |
| Imported fuel $`+10`$% for eight quarters, rates and exchange rate held (FR-BDF 2026 Fig 4.7.1) | $`-0.18`$ | $`-0.02`$ |
| Value-added price $`+1`$%, rates held (FR-BDF 2019 Fig 5.2.6) | $`-0.47`$ | $`-0.29`$ |
| Cost push, fiscal rule held (ECB-BASE Fig D.9) | $`-0.17`$ | $`-0.14`$ |
| Labour efficiency, phased in (FR-BDF 2019 Fig 5.2.7) | $`+0.81`$ at quarter 40 | $`+0.84`$ |

The model against the euro-area PAC family: GDP, extremum within forty
quarters

</div>

Paper lines from `SUMMARY_peaks.md` in the overlay folder; AUSPAC
numbers are R0 from `glance_irfs.json` in the same folder, computed on
the model described here, except the two rows marked R0 / MCE / HY,
which are the class table’s. Every model number is a difference from a
no-shock path solved under the same conditioning.

On the standard monetary experiment the model lies shallower than every
ECB-(RE)BASE response ($`-0.31`$ to $`-0.34`$ against $`-0.37`$ to
$`-0.68`$) and than ECB-BASE’s response with the fiscal rule held, and
deeper than FR-BDF 2026’s VAR-based response, close to its hybrid and
MCE responses. Year-ended CPI inflation, $`-0.20`$ points in R0, lies at
the deep end of ECB-(RE)BASE’s range of $`-0.10`$ to $`-0.22`$ and well
beyond FR-BDF 2026’s $`-0.05`$. Consumption ($`-0.27`$ per cent in R0)
lies inside ECB-(RE)BASE’s range of $`-0.12`$ to $`-0.36`$ and beyond
FR-BDF 2026’s $`-0.17`$; business investment ($`-1.39`$ per cent at
quarter 15 in R0 on the overlay) is about twice FR-BDF 2026’s $`-0.71`$;
and unemployment ($`+0.12`$ points in R0) is close to FR-BDF 2026’s
$`+0.13`$.

On fiscal policy the model’s multiplier with rates and the exchange rate
held is close to FR-BDF 2019’s and exceeds FR-BDF 2026’s. Consumption
first rises, by $`0.34`$ per cent at quarter 5, and turns to $`-0.41`$
per cent by the end of the tenth year, where FR-BDF 2026 ends at
$`-0.15`$; business investment rises $`0.76`$ per cent at quarter 3 and
falls to $`-0.25`$ per cent by quarter 17. On permanent world demand the
model reaches $`+0.06`$ against ECB-BASE’s $`+0.18`$, and on FR-BDF
2026’s decaying shock $`+0.04`$ against $`+0.26`$, the widest gap in the
set: exports reach $`0.34`$ per cent against ECB-BASE’s $`0.95`$, for
the capacity reason given above. The term-premium transmission matches
FR-BDF 2026 on GDP ($`-0.20`$ against $`-0.19`$) but through a
business-investment response more than twice FR-BDF’s ($`-2.07`$ against
$`-0.86`$ per cent), offset by a dwelling response near zero against
FR-BDF’s $`-2.05`$. The user cost’s loading on the ten-year rate, which
carries the business-investment response, is calibrated (`au_rkb_i10y`),
and we do not tune it toward the comparator. Against ECB-BASE’s
faster-decaying term-premium shock the model is well below ($`-0.08`$
against $`-0.27`$). Phased-in productivity reaches $`+0.84`$ at quarter
40 against FR-BDF 2019’s $`+0.81`$. On a cost-push shock with rates and
the exchange rate held, the model’s GDP falls less than FR-BDF 2019’s
($`-0.29`$ against $`-0.47`$), about half of the gap being how far the
shock reaches consumer prices (disclosure 45), and close to ECB-BASE’s
with the fiscal rule held. FR-BDF 2026’s exchange-rate experiment is a
smaller shock than the model’s, so its GDP numbers are not comparable in
level.

An imported-fuel price shock is not the same object for an energy
exporter as for the euro area: in the model it is the import-price and
CPI channel alone, with commodity export prices unchanged. A ten per
cent fuel-price rise held for eight quarters raises year-ended CPI
inflation by $`0.28`$ points in R0, against FR-BDF 2026’s $`0.20`$, but
lowers consumption by only $`0.06`$ per cent against FR-BDF’s $`0.20`$
and leaves GDP almost unchanged, through the import-price real-income
channel in the consumption target and no further energy channel
(disclosure 4). The household real rates in the consumption target and
the housing block deflate the nominal rate by expected inflation rather
than headline inflation, so the fuel-price rise lowers them only as far
as expected inflation rises.

## Scenarios and Optimal-Control Policy

#### Conditional scenarios.

The scenario tool (`auspac/scenario/`) imposes a path on one or more
variables by inverting each variable’s own residual. In R0 the inversion
runs quarter by quarter on the add-factored forecast of record, and both
levels and deviations are published, with diagnostic residual and
parameter fans. In MCE and HY the whole residual path is solved at once
by a Newton iteration on measured responses, and only deviations from
the regime’s own no-shock path are published. Beliefs are partnered on
the policy rate and the exchange rate only; other drivers leave the
belief VAR to its own laws (disclosure 8). Every report carries walls:
each leg must hit its path to $`10^{-9}`$ or better, only the named
residuals may move, and in the forward regimes a conditioned one-quarter
$`+100`$ basis point policy path must reproduce the published monetary
GDP response, which ties every scenario to the model of
Table <a href="#tab:properties_dd_monetary" data-reference-type="ref"
data-reference="tab:properties_dd_monetary">16</a>. A forward-regime
path is either announced at launch and fully credible, the default and
the forward-guidance reading, or a sequence of unannounced surprises,
each believed fully when it arrives, or partially credible, with a fixed
weight on the announced path (disclosure 9); the tool publishes the
announced twin beside a surprise run.

A rise in the policy rate of 100 basis points annualised held for four
quarters lowers GDP by about $`0.40`$ per cent at quarter 11 in R0,
$`0.42`$ per cent at quarter 8 in MCE and $`0.44`$ per cent at quarter
11 in HY (`auspac/scenario/out/EXAMPLE_policy_rate*`). Imposed in MCE as
four quarterly surprises instead, the same rate path lowers GDP by about
$`0.40`$ per cent at quarter 9; the announced path lowers GDP by at most
$`0.03`$ points more, at quarter 4, which measures the forward-guidance
effect of announcing a short rate rise.

#### Optimal-control policy.

The optimal-control tool chooses deviations of the policy rate from the
estimated rule over the first $`H_c`$ quarters to minimise a discounted
quadratic loss in annualised percentage points,
``` math
\mathcal{L} \;=\; \sum_{t=1}^{H_l} \beta^{\,t-1}\Big[\,w_\pi\,(\pi^{cpi}_t-\pi^{tgt}_t)^2 + w_y\,(u^{gap}_t)^2
  + w_{\Delta i}\,(\Delta i_t)^2 + w_i\,(i^{gap}_t)^2\Big],
```
where $`\pi^{cpi}`$ is headline CPI inflation against the official
target and $`\Delta i`$ the change in the cash rate, subject optionally
to a lower bound on the cash rate and a floor on unemployment; after
$`H_c`$ the estimated rule resumes. It ports the loss, constraints,
quadratic programme, mandate panel and audit of the archived model’s
optimal-control mode, but replaces that mode’s steady-state
linearisation, which the model of record does not admit because it is
nonlinear in levels, by measured multipliers: one $`+100`$ basis point
impulse per control quarter through the regime’s own simulator. The
quadratic programme is solved on those multipliers, the full nonlinear
model is re-run at the optimum, and the linear prediction error is fed
back until the plan stops moving; the loss reported is the nonlinear
path’s. In R0 the optimal plan is a sequence of policy surprises on the
forecast of record. In MCE and HY it is announced at launch and fully
credible, so it is optimal policy under commitment; its loss is
evaluated on the R0 forecast plus the regime’s policy deviations, and
only deviations are published. Discretion and rule switching are not
built.

The worked examples (`auspac/scenario/specs/PHASE_OC_EXAMPLE_*`) use
equal weights on inflation, unemployment and the change in the cash
rate, $`\beta = 0.99`$, a 120-quarter loss horizon and sixty control
quarters; the mandate panel re-solves each plan for a balanced-approach
weight on unemployment, an inflation-focused weight and an inertial
weight on the change in the rate, and further examples add a lower bound
on the cash rate and a commodity-price scenario. The examples are
recomputed only with the full battery, and their results are not quoted
here. The standing disclosures print at the foot of every
optimal-control report, as they do for every scenario.

## Relation to the Feature Reference

The archived levels model reported its properties on a different
footing, and Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a> keeps that section verbatim:
impulse responses read from a certified pin file, growth-neutrality
identity residuals, regime-uniqueness (Blanchard–Kahn) certificates for
each regime, a peer table built on its own monetary response, and an
optimal-control mode linearised around its steady state. The model of
record keeps the economics those exhibits measured, namely long-run
neutrality, three expectation regimes, the class comparison and an
optimal-control mode with the same loss and constraints, but changes how
each is measured. Long-run neutrality is a probe of levels at quarter
200 with a settlement test rather than an identity residual; the forward
regimes are solved by perfect foresight and reported as differences from
their own no-shock paths; optimal control runs on measured multipliers
with nonlinear feedback; and the model is judged against its class of
models rather than against the levels model. Agreement with the levels
model is not a test, and the levels model’s responses appear only as a
comparator column inside the class-table probe, which is how the cells
inherited from it are identified in
Section <a href="#sec:properties:other_shocks" data-reference-type="ref"
data-reference="sec:properties:other_shocks">11.4</a>.

# Conclusion

This paper has documented the model of record of AUSPAC, a quarterly
semi-structural macroeconometric model of the Australian economy in the
tradition of FR-BDF and its European successors ECB-BASE and ECB-MC .
Its behavioural core is six polynomial-adjustment-cost hosts —
consumption, non-mining business, dwelling and mining investment, market
hours and the non-mining value-added price — each of which
error-corrects toward a composite target built from trends and gaps and
carries an expectation of that target’s future path
(Sections <a href="#sec:dd_overview" data-reference-type="ref"
data-reference="sec:dd_overview">[sec:dd_overview]</a>
and <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>); exports, imports and
government spending are error-correction equations without an
expectation term, and the wage is a growth equation with a Phillips
term, consumer-price indexation and no real-wage level correction. The
hosts are closed by national-accounts identities, a household account
that carries households’ balance-sheet stocks, a supply block that sets
potential output, the NAIRU and participation, an exchange rate in
FR-BDF’s partial-adjustment form around a commodity-driven equilibrium,
and a policy rule whose smoothing is calibrated and whose inflation
weight keeps the estimated long-run inflation response. Each block is
estimated on its own (OLS for targets, short-run legs and the deflators,
SUR for the belief systems, and nonlinear least squares and likelihood
profiles in the hosts, on samples from the mid-1990s to 2026Q2) and the
blocks are then assembled into one joint model, solved in levels without
a steady state and launched from the 2026Q2 data. The same model runs in
three expectation regimes: a backward regime (R0) in which each host’s
expectation is the forecast of a small belief VAR, which is the
forecasting and scenario mode; a full model-consistent regime (MCE); and
a hybrid (HY) in which financial markets are forward looking and the
rest of the economy is not. The forward regimes are solved by perfect
foresight and publish deviations from their own no-shock paths only
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

The preceding sections describe that model block by block; this section
states what it is fit for, what it is not, and where it should go next.
The statements are those the readiness evidence supports, and each
limitation is cited by the number of the standing disclosure that every
scenario report prints at its foot.

## What the model of record is fit for

The model is judged against its class of models rather than against the
levels model it was ported from
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>), on three tiers: an exact tier
(permanent supply shocks scale output one for one, and the long-run
neutrality properties hold, in every regime), a ballpark tier (its
responses to the standard shocks, scored against the class’s ranges) and
a features tier (the class’s mechanisms are present and live). On the
exact tier permanent population, participation, hours and efficiency
shocks move GDP by between 1.008 and 1.018 per cent per 1 per cent at
quarter 200 and a permanent rise in the inflation target leaves output
where it was, but the probe is not passed in full: of its 1,119 rows 87
fail, among them the non-mining business capital stock, which settles at
0.90 to 0.94 of a supply shock because the user cost reads the relative
price of capital goods, and net foreign assets, which return only slowly
after temporary shocks
(Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a>; disclosures 13
and 96). That probe was last run on a version of the model that differs
from the one described here in its exchange-rate closure and in several
expectation terms, and it has not been repeated on this version, which
has been verified to solve in all three regimes and to pass the
forward-solution walls. On the ballpark tier 20, 19 and 20 of the 40
banded responses lie inside their class bands in R0, MCE and HY.

On the standard monetary experiment, a 100 basis-point tightening of the
cash rate for one quarter, GDP falls by about 0.32 per cent at its
trough in R0, about 0.31 per cent in MCE and about 0.34 per cent in HY,
inside the class band in all three regimes
(`auspac/probes/class_table_report.txt`;
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>). Consumption falls by about
0.27, 0.25 and 0.28 per cent and the unemployment rate rises by about
0.12, 0.20 and 0.12 percentage points, all inside their bands.
Year-ended CPI inflation falls by 0.20, 0.25 and 0.21 percentage points,
beyond the class band’s deep edge of 0.157 by 0.04 to 0.09 points,
though inside the Reserve Bank’s comparator range of 0.10 to 0.25 (MCE
at its edge); most of that response runs through the demand leg of the
market price law, which is calibrated to FR-BDF because the Australian
estimate is wrong-signed (disclosure 3). Exports fall by only 0.09 to
0.11 per cent, short of the band. Those comparisons are warnings to be
read beside the numbers, not requirements the model was tuned to meet.

On that evidence the model is usable now for one kind of work:
deviations from the model’s own baseline, run in R0 by an author who
knows the model, conditioned on monetary and fiscal paths over one to
three years and read with the disclosures; of the paths such a run
produces, the GDP response is the one to hold with most confidence. The
same experiments can be run in MCE and HY, as paths announced at launch
and fully believed, as sequences of unannounced one-quarter surprises or
as partially credible paths with a fixed weight on the announced path
(disclosure 9), provided every number names its regime; the spread
across R0, MCE and HY is the honest measure of the uncertainty that
expectations formation adds. Five uses are *not* supported by the
evidence. Exchange-rate, terms-of-trade, world-demand and import-price
scenarios are not, for the reasons given under the open-economy block
below. Scenarios about the policy rule, the neutral rate or the
inflation target are not, a ruled limit of use, because the rule’s
long-run response to inflation, about 1.02, is only just above one and
the rule carries no neutral-rate term (disclosure 33). A baseline
forecast of record, or any scenario whose level paths are published, is
not, because the model has not been shown to forecast better than simple
benchmarks (Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>). Nominal, fiscal-sustainability,
net-foreign-asset and deflator paths beyond about ten years are not:
every deflator grows at the target rate on the no-shock path, but net
foreign assets return only slowly after shocks, and the budget carries a
standing resource-revenue gap of about 0.8 per cent of GDP, because its
reference mining shares are set at the sample-average commodity price
while the model’s long-run commodity price is its launch trend
(disclosures 5 and 96). And handover to other analysts on other
infrastructure is not yet supported, for the reproducibility reason
given in the next subsection.

## Disclosed limitations

#### The forecast evaluation is unfavourable.

Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a> reports a pre-registered
pseudo-out-of-sample evaluation over the origins 2010–2024, in which
every block is re-estimated on data cut at the origin. In its complete
run, at 42 of the 43 headline origins, the model has a lower
root-mean-square error than an autoregressive benchmark in 6 of 16
variable–horizon cells and is significantly worse in 9; only the cash
rate may be described as forecast better than the benchmark, while
unemployment errors are 2.9 to 4.0 times the benchmark’s and GDP growth
errors 1.5 to 3.5 times. Samples ending in 2019Q2–2021Q4 still cannot be
re-estimated, so post-pandemic forecasts rest on full-sample estimates.
Replayed over four historical episodes with their drivers imposed, the
model reproduces the 2012 mining unwind in direction and size, gets
unemployment right in the global financial crisis while over-predicting
GDP growth, under-predicts the 2003–13 mining-investment surge, and
cannot be launched at the pandemic. Both exercises were run on earlier
versions of the model and have not been repeated on the specification
described here; the episodes are in-sample replications, not forecasts.

#### Few adjustment speeds are identified on Australian data.

Every block report prints, for each carried coefficient its estimator
can reach, the native estimate and its $`t`$-statistic against the
carried value, and a host’s speed is fitted on a profile that re-mints
the expectation at every candidate speed (disclosures 30 and 90). One
host speed is estimated: dwelling investment’s, 0.15 with a 95 per cent
set of 0.09 to 0.22, when the fit carries a trend in the target gap as
FR-BDF 2026 does; it rejects both the slower speed a fit without the
trend gives and the feature reference’s 0.54. Business investment’s
speed is calibrated at 0.07, the top of an Australian interval of 0.002
to 0.070 that excludes FR-BDF’s 0.096; consumption’s at 0.12, inside
most of its Australian intervals of 0.04 to 0.14 (disclosure 37);
mining’s at 0.03, inside its likelihood set, where the unconstrained fit
runs to zero and leaves long-run responses still moving after fifty
years; market hours’ at 0.30, inside the native estimate’s confidence
interval, where the reference’s 0.50 is rejected; and the value-added
price’s at FR-BDF’s 0.05, which the native estimate, about half that,
rejects. Outside the hosts, the speeds of the non-resource export and
import hosts, of public investment, of the business-investment and
non-energy import deflators and of the house-price law are estimated on
Australian data. At the shipped speeds and lags the hours host’s own
dynamics carry a complex root pair of modulus 0.66 and a period of about
thirteen quarters, so its responses can overshoot once, while the price
and dwelling hosts’ roots are real (disclosure 31). The calibrated
speeds should be read as choices of the class that the Australian data
do not settle.

#### The value-added price is a markup the Australian data do not support.

The value-added price host error-corrects toward a markup over trend
unit labour cost, net of capital deepening, the form of FR-BDF and EMMA,
and the wage carries no real-wage level correction, so the real-wage
relation is enforced once, on the price side (disclosure 60). On
Australian data the price and trend unit labour cost are not
cointegrated, so the target is imposed against the data and its
error-correction speed is calibrated. The host carries FR-BDF’s
inflation-anchor term, which makes it homogeneous in a permanent change
of the target. Inflation is anchored by the perceived target: it returns
to target even with the policy rule switched off, while the price level
keeps the shift a shock leaves, the base drift of FR-BDF and EMMA.
Price-level paths are therefore the model’s own and are not tied to the
target path.

#### The household block rests on calibrated propensities.

The consumption target reads non-property income relative to household
potential income, three household balance-sheet stocks and net foreign
assets, and its real rate deflates the nominal rate by expected
inflation (the belief state in R0 and HY, model-consistent inflation in
MCE). The three stocks enter at a common propensity calibrated at the
wealth sensitivity of the net-worth term they replace, because the
larger Australian panel estimates fail the forward-solution checks
(disclosure 87); the real-rate term is carried at FR-BDF’s value, from
which the Australian estimate cannot be distinguished; and the
permanent-income state’s persistence of 0.95 is calibrated, which gives
R0 consumption a slow tail after supply and fiscal shocks. The host’s
cash-flow legs for debt service, deposit income and transfers are
imposed at zero, because no estimate is significant with the theory
sign, so a change in mortgage rates reaches consumption through the
target’s real-rate term and, as a cash-flow effect, only through the
interest that accrues on the household account’s liquid assets net of
debt. After a permanent 10 per cent rise in commodity prices consumption
rises about 1 per cent, with the public share of the windfall reaching
households through the budget’s transfers, some four times the
comparator’s five-year figure.

#### The open-economy block misses its comparators.

The real exchange rate adjusts toward FR-BDF’s discounted expected
real-interest differential around an equilibrium that reads the
commodity-price trend and a trade term
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). A permanent 10 per cent rise
in commodity prices appreciates it by about 2.2 per cent on impact and
4.0 per cent in the long run, against a class band of 1.0 to 1.5; GDP
dips by about 0.17 per cent in R0 and HY before rising to between 0.46
and 0.53 per cent, above the class band of 0.33 to 0.35; year-ended
inflation falls below baseline after its first quarter in R0 and HY, the
opposite sign to the class band; and the policy rate eases in MCE and HY
where the class tightens. A permanent 1 per cent rise in world demand
barely moves GDP (between $`-0.02`$ and $`+0.04`$ per cent, against a
band of 0.105 to 0.21), because the trade term of the equilibrium
appreciates the exchange rate. After a 10 per cent appreciation exports
fall by only about 1.1 per cent, imports rise about 2.4 per cent, and
unemployment rises by 0.57 to 0.94 percentage points against a
comparator of 0.35, all outside their bands, while the policy rate eases
by more than the class. The equilibrium carries no public-absorption or
private-demand term, which no model of the class carries, so a permanent
shift in public or private demand leaves a small standing unemployment
gap and a small departure of inflation from target (disclosure 98).
These are why exchange-rate and terms-of-trade scenarios are not
supported.

#### The forward regimes use a one-lead recursion.

In MCE each PAC host’s belief expectation is replaced by a one-lead
recursion on the host’s live target, in place of Dynare’s native
order-$`m`$ PAC form on the target’s components
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>); HY keeps the hosts’ belief
expectations. The two forms coincide exactly at $`m=1`$ and differ at
the shipped lag orders; on the 100 basis-point response, when last
measured, the difference in the expectation term was at most about
$`10^{-4}`$ per quarter (disclosure 9). The recursion carries its own
growth-neutrality term in the four spending hosts, but not in the hours
host, whose trend moves with non-market employment, so that host’s
forward no-shock drift is its own (disclosure 100). The MCE and HY
no-shock paths are solved on their own calibrations, and on the long-run
probe’s latest run the MCE path had not closed its unemployment gap at
quarter 200; this is one reason the forward regimes publish deviations
from their own no-shock paths and never levels.

#### The model has been reproduced on one machine only.

Every estimate, battery and scenario reported in this paper was produced
on the author’s machine. Machine-specific paths have been removed from
the live code in favour of a single configuration file, but no second
machine has yet built, estimated and run the model from a clean copy, so
the claim that the results reproduce elsewhere is untested. The block
estimators’ nonlinear least squares uses a seeded stochastic search,
which makes the estimates repeatable on the same installation; whether
they are repeatable on a different installation is part of what a
second-machine run would test.

#### Other standing properties.

Five further disclosures matter for any reader of a scenario.
Unemployment’s response to fiscal demand is inside the class band in R0
and HY and 0.03 points beyond it in MCE, and much of its impact is
public-sector hiring (disclosure 15). Unemployment paths remain
two-lobed on several shocks, with a smaller second lobe of the opposite
sign, so unemployment beyond two years should be read with caution
(disclosure 16). Transitory shocks leave slow traces in capital and,
more slowly still, in net foreign assets, which a hundred years after a
ten per cent appreciation remain about half a per cent of quarterly GDP
below their no-shock path in R0 (disclosures 13 and 96). The R0 no-shock
path carries standing gaps a shock does not touch: the business
user-cost gap does not close, because a launch residual offsets a
relative price of capital goods that later moves, which leaves
non-mining investment slightly above its target, and mining investment
settles about 14 per cent under its target because the capital-gap
constant is a history mean taken over the mining boom (disclosures 105
and 106). And the no-shock projection carries a launch swing in the
unemployment gap, which does not enter scenarios because they are
published as deviations from that projection (disclosure 6).

## Development directions

Five directions are open, each tied to a limitation above. The first is
the long run of the capital stocks: a statement of the long-run
requirement for non-mining capital that allows for the relative price of
capital goods, and a treatment of the user cost’s launch residual and
the mining capital-gap constant that ties each to the balanced path
rather than to the launch or the sample mean; the long-run probe should
then be re-run on the specification described here. The second is the
exchange-rate closure. The commodity response is larger than the
class’s, world demand barely moves output, and a permanent shift in
domestic demand leaves a small standing gap; the Australian models that
solve a steady-state model for the terminal real exchange rate, TRYM and
AUS-M, point to a forward solution for internal balance, which in the
forms tried so far reaches it after every well-posed permanent shock in
MCE but has no counterpart in the backward regime. The third is the
calibrated legs on the transmission path — the demand leg of the price
law, the household stock propensities and the capital term in business
investment — each calibrated where the Australian estimate is
wrong-signed, imprecise or fails the forward-solution checks. The fourth
is re-estimation on samples that end after the pandemic, which would
also allow the forecast evaluation to be repeated on the present
specification. The fifth is a reproduction of the whole model on a
second machine, from a clean copy and with the documented configuration,
which is the precondition for handover to analysts who did not build the
model.

AUSPAC is, in the end, an exercise in disciplined fidelity. It carries
the architecture of a mature family of policy models onto Australian
data, keeps the features of that family even where the Australian
estimates would not have produced them, and says so: most adjustment
speeds are calibrated, the value-added price is a markup the Australian
data do not cointegrate, the open-economy responses lie outside the
class’s ranges, the forward regimes use a simplified recursion, and the
model has not been shown to forecast better than simple benchmarks. What
it offers is a coherent, fully documented laboratory for conditional
policy analysis in three expectation regimes, with the identification
status of each result and the disclosures that bear on it stated beside
it. The archived levels model from which it was ported, and the
economics of each of its blocks, are recorded in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>.

# The PAC Framework

This appendix collects the mathematical derivations that underlie the
Polynomial Adjustment Cost (PAC) equations in AUSPAC.
Section <a href="#sec:pac_cost" data-reference-type="ref"
data-reference="sec:pac_cost">13.1</a> states the cost function and
derives the first-order condition.
Section <a href="#sec:pac_weights" data-reference-type="ref"
data-reference="sec:pac_weights">13.2</a> derives the closed-form
present-value weights and states the $`+1`$ coefficient restriction.
Section <a href="#sec:pac_gn" data-reference-type="ref"
data-reference="sec:pac_gn">13.3</a> documents the growth-neutrality
correction. Section <a href="#sec:pac_itols" data-reference-type="ref"
data-reference="sec:pac_itols">13.4</a> describes the iterative OLS
algorithm of the archived reference.
Section <a href="#sec:pac_mce" data-reference-type="ref"
data-reference="sec:pac_mce">13.5</a> derives the $`m=1`$
model-consistent-expectations recursion used in the full-MCE regime.
Section <a href="#sec:pac_hvec" data-reference-type="ref"
data-reference="sec:pac_hvec">13.6</a> documents the $`h`$-vector
construction, in the reference and in the model of record.
Section <a href="#sec:pac_busrej" data-reference-type="ref"
data-reference="sec:pac_busrej">13.7</a> records the business-investment
PAC rejection on Australian data, the calibration the reference adopted
and the form the model of record carries. The notation follows the
FR-BDF convention of and , which this appendix cites for any claim about
the French reference specification; AU-specific departures are stated
explicitly.

The cost function, the present-value weights, the $`+1`$ restriction,
the growth-neutrality correction and the $`m=1`$ recursion
(Sections <a href="#sec:pac_cost" data-reference-type="ref"
data-reference="sec:pac_cost">13.1</a>–<a href="#sec:pac_gn" data-reference-type="ref"
data-reference="sec:pac_gn">13.3</a> and the first part of
Section <a href="#sec:pac_mce" data-reference-type="ref"
data-reference="sec:pac_mce">13.5</a>) apply to both models in this
paper. The implementation details that follow them — the preprocessor
regimes, the frozen $`h`$-vector literals of `au_pac.mod`, the
analytical $`\kappa`$ form of the investment blocks, the iterative OLS
estimates, the Blanchard–Kahn counts and the business-investment
calibration — describe the archived feature reference, and each
subsection says where the model of record differs. The model of record’s
six PAC hosts, their belief companions and its regime builder are
described in
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a> and
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>: each host’s backward expectation
is minted by Dynare’s PAC tools from that host’s own companion, the
hybrid regime keeps those backward expectations, and the full-MCE regime
replaces each host’s expectation by the recursion of
Section <a href="#sec:pac_mce" data-reference-type="ref"
data-reference="sec:pac_mce">13.5</a> on the live target, with a
growth-neutrality loading of its own in four hosts.

## Cost function and first-order condition

An optimising agent minimises the quadratic cost of deviating from a
target $`y^{*}_{t}`$ and of adjusting the decision variable $`y_t`$ up
to order $`m`$:
``` math
\begin{equation}
\label{eq:pac_cost}
C_t = \sum_{i=0}^{\infty} \beta^{i}
  \Big[ \big(y_{t+i} - y^{*}_{t+i}\big)^{2}
        + \sum_{k=1}^{m} b_k
          \big(\Delta^{k} y_{t+i}\big)^{2} \Big],
\end{equation}
```
where $`\beta \in (0,1)`$ is the subjective discount factor, $`b_k > 0`$
are cost coefficients on the $`k`$-th difference of the decision
variable, and $`\Delta^k \equiv (1-L)^k`$ is the $`k`$-th difference
operator. Taking the first-order condition with respect to
$`\Delta y_t`$ and collecting terms yields the PAC error-correction
equation,
``` math
\begin{equation}
\label{eq:pac_foc}
\Delta y_t = a_0\,\big(y^{*}_{t-1} - y_{t-1}\big)
  + \sum_{k=1}^{m-1} a_k\,\Delta y_{t-k}
  + \sum_{i=0}^{\infty} d_i\,\mathbb{E}_t\,\Delta y^{*}_{t+i},
\end{equation}
```
where $`a_0 > 0`$ is the error-correction speed, the $`a_k`$ are
autoregressive lag coefficients, and $`d_i`$ are the discounted weights
on expected target growth. The error-correction term
$`a_0(y^{*}_{t-1}-y_{t-1})`$ restores $`y`$ to its target at speed
$`a_0`$ each quarter; the lag coefficients $`a_k`$ capture inertia in
the adjustment; and the infinite forward sum captures the anticipation
effect: agents accelerate adjustment when they expect the target to
move. This is the specification of (Section 3) and (Section 3.2),
adapted to the AU notation. Every PAC host of the model of record uses
the discount factor $`\beta=0.98`$.

## Present-value weights and the imposed $`+1`$ restriction

The weights $`d_i`$ in <a href="#eq:pac_foc" data-reference-type="eqref"
data-reference="eq:pac_foc">[eq:pac_foc]</a> have the closed form
``` math
\begin{equation}
\label{eq:pac_di}
d_i = \frac{c_y}{c_y + c_{\Delta}}\,\chi^{\,i}, \qquad i = 0,1,2,\ldots,
\end{equation}
```
where $`c_y / (c_y + c_{\Delta})`$ is the ratio of the deviation cost to
the total (deviation plus adjustment) cost, and $`\chi \in (0,1)`$ is
the smallest stable root of the depth-$`m`$ characteristic polynomial
associated with cost <a href="#eq:pac_cost" data-reference-type="eqref"
data-reference="eq:pac_cost">[eq:pac_cost]</a>.[^9] Writing
$`\omega \equiv \sum_{i \ge 0} d_i`$, the geometric-series formula gives
$`\omega = c_y / [(c_y + c_\Delta)(1-\chi)]`$.

The key property of the PAC framework is that the coefficient on the
discounted expectation sum
$`\sum_{i \ge 0} d_i\,\mathbb{E}_t\,\Delta y^{*}_{t+i}`$ in
equation <a href="#eq:pac_foc" data-reference-type="eqref"
data-reference="eq:pac_foc">[eq:pac_foc]</a> is *structurally $`+1`$*:
it is an identity of the cost-minimisation problem, not a free
parameter. Defining the $`\mathcal{PV}`$ operator applied to expected
target growth as
``` math
\begin{equation}
\label{eq:pac_pvop}
\mathcal{PV}_t(\Delta y^{*}) \;\equiv\; \sum_{i=0}^{\infty} d_i\,\mathbb{E}_t\,\Delta y^{*}_{t+i},
\end{equation}
```
the PAC short-run
equation <a href="#eq:pac_foc" data-reference-type="eqref"
data-reference="eq:pac_foc">[eq:pac_foc]</a> can be written compactly as
``` math
\begin{equation}
\label{eq:pac_sr_compact}
\Delta y_t = a_0\,\big(y^{*}_{t-1} - y_{t-1}\big)
  + \sum_{k=1}^{m-1} a_k\,\Delta y_{t-k}
  + (+1)\cdot\mathcal{PV}_t(\Delta y^{*})
  + \mathrm{GN}\cdot\Delta\bar{y}^{*},
\end{equation}
```
where the growth-neutrality correction
$`\mathrm{GN}\cdot\Delta\bar{y}^{*}`$ is defined in
Section <a href="#sec:pac_gn" data-reference-type="ref"
data-reference="sec:pac_gn">13.3</a>. AUSPAC *imposes* the $`+1`$
coefficient as a maintained structural restriction, following the FR-BDF
convention and the ECB-BASE / ECB-MC family . The archived reference
imposed it across its five PAC blocks. In the model of record it holds
in all six hosts in composite form: the expectation of the target’s
trend component enters with coefficient one, and each gap component’s
expectation enters at that component’s weight in the composite target,
so that the expectation of the whole target carries a unit coefficient.
Imposing rather than freely estimating the restriction preserves the
expectation-channel IRFs, which are the primary object of policy
interest: a freely fitted forward weight is neither theory-consistent,
policy-invariant, nor growth-neutral.

Under *VAR-based expectations* (the reference’s REGIME$`=0`$ and the
model of record’s R0), the conditional forecast of the state vector
$`X_{t+i}`$ is $`\Phi^i X_{t-1}`$, where $`\Phi`$ is the companion
matrix of the insulated belief VAR. Substituting
into <a href="#eq:pac_pvop" data-reference-type="eqref"
data-reference="eq:pac_pvop">[eq:pac_pvop]</a> and summing the geometric
series gives
``` math
\begin{equation}
\label{eq:pac_pv_closeform}
\mathcal{PV}_t(\Delta y^{*}) = \sum_{i \ge 0} d_i\,e_{y^*}^{\prime}\,\Phi^i\,X_{t-1}
  = e_{y^*}^{\prime}\,\underbrace{(I - \chi\Phi)^{-1}\chi\Phi}_{\displaystyle\equiv PV_z}\,X_{t-1},
\end{equation}
```
convergent when $`\chi\cdot\max|\mathrm{eig}(\Phi)| < 1`$. The operator
$`PV_z = (I-\chi\Phi)^{-1}\chi\Phi`$ is the present-value resolvent of
the companion; its rows give the discounted-sum projection of each
state. Pre-multiplying by the target-state selector $`e_{y^*}^{\prime}`$
and evaluating at the estimated companion yields the $`h`$-vector
documented in Section <a href="#sec:pac_hvec" data-reference-type="ref"
data-reference="sec:pac_hvec">13.6</a>. In the reference the vector was
evaluated once and frozen as a literal; in the model of record Dynare
evaluates the same object for each component of each host’s composite
target, with the form of the sum set by the component’s kind
(Section <a href="#sec:dd_expectations_pac" data-reference-type="ref"
data-reference="sec:dd_expectations_pac">3.2</a>).

Table <a href="#tab:chi_pv" data-reference-type="ref"
data-reference="tab:chi_pv">[tab:chi_pv]</a> records the reference’s
$`\chi`$ values and operator convergence checks for its five fitting
blocks, reproduced from the independent MATLAB verification
(`verify_pac_chi_pv.m`). The operator matches the truncated geometric
sum $`\sum_{h \ge 1}(\chi\Phi)^h`$ to machine precision (worst case
$`9.4 \times 10^{-16}`$) in every block. The model of record’s
counterpart is the mint reproduction test: its six minting units
reproduce the reference’s frozen loadings bit for bit on the reference’s
own companions, worst absolute difference below $`10^{-16}`$
(`auspac/blocks/step5_belief_layer_report.txt`).

<div class="tabular">

@L2.4cm S\[table-format=1.4\] S\[table-format=1.4\]
S\[table-format=1.2e2\] L2.2cm L2.0cm@ **Block** & $`\chi`$ &
$`\chi\cdot\max|\mathrm{eig}(\Phi)|`$ & operator vs. geometric sum &
**$`\chi`$ re-solved** & **target $`h`$-loading**\
VA price & 0.1736 & 0.1725 & 9.4e-16 & (n/a) & $`+0.2048`$ on
$`\hat{u}`$\
Consumption & 0.0100 & 0.0094 & 6.9e-18 & (n/a) & $`+0.0104`$ on
$`\hat{u}`$\
Employment & 0.3679 & 0.3406 & 5.0e-15 & 0.3680 & $`+0.3502`$ on
$`\hat{n}^S`$\
Housing inv. & 0.2723 & 0.2553 & 1.9e-15 & (n/a) & $`+0.3048`$ on
$`IH^{gap}`$\
Business inv. & 0.5921 & 0.5542 & 8.4e-15 & 0.5921 & $`-0.0029`$ on
$`\hat{q}`$\

</div>

*Notes:* Archived reference. All values from its estimation-side
companion vintage (`results_*.mat`); its production $`h`$-vector
literals in `au_pac.mod` were subsequently regenerated from a later
belief companion
(Section <a href="#sec:pac_hvec" data-reference-type="ref"
data-reference="sec:pac_hvec">13.6</a>), so the individual loadings
differ from those in this table while the operator-faithfulness result
carries over structurally. Consumption $`\chi=0.010`$ is at its lower
clamp; the employment $`\chi`$ re-solve finds $`0.3680`$ from the
characteristic polynomial, matching the stored value to three decimal
places. The verification code is at `archive/gates/verify_pac_chi_pv.m`.

## Growth-neutrality correction

On the balanced growth path the decision variable $`y_t`$ grows at the
same rate $`g`$ as its target $`y^*_t`$. For the error-correction
equation <a href="#eq:pac_foc" data-reference-type="eqref"
data-reference="eq:pac_foc">[eq:pac_foc]</a> to be satisfied identically
on that path, the autoregressive and forward-looking coefficients must
sum to unity:
``` math
\begin{equation}
\label{eq:pac_gn}
b_0 + \sum_{k=1}^{m-1} a_k + \omega = 1,
\end{equation}
```
where $`\omega = \sum_{i \ge 0} d_i`$ is the total weight on expected
target growth, and $`b_0 \equiv a_0`$ is the ECM speed. If the freely
estimated coefficients do not
satisfy <a href="#eq:pac_gn" data-reference-type="eqref"
data-reference="eq:pac_gn">[eq:pac_gn]</a>, a correction term
``` math
\begin{equation}
\label{eq:pac_gn_term}
\mathrm{GN} \equiv 1 - b_0 - \sum_{k=1}^{m-1} a_k - \omega
\end{equation}
```
is added to the short-run equation as a coefficient on the deterministic
trend-growth rate $`\Delta\bar{y}^{*}`$, so that the BGP identity is
restored exactly.[^10] In practice the correction term multiplies the
trend growth rate of the target ($`\Delta\bar{c}^{*}`$,
$`\Delta\bar{n}^{*}`$, etc.) rather than a free residual, so it adds no
free parameter and does not alter the adjustment dynamics around the
BGP.

In the model of record Dynare mints the correction with the loadings and
attaches it to the lagged growth of each host’s trend component (kind
`dd`); the mining host, whose single target is a level of kind `dl`,
attaches it to the lagged growth of effective labour, the target’s own
trend. The compiled corrections are listed in
Table <a href="#tab:dd_expectations_hosts" data-reference-type="ref"
data-reference="tab:dd_expectations_hosts">[tab:dd_expectations_hosts]</a>.
The full-MCE regime carries its own correction, derived in
Section <a href="#sec:pac_mce" data-reference-type="ref"
data-reference="sec:pac_mce">13.5</a>.

In the archived reference the two investment blocks (housing investment
and non-mining business investment) used the growth-neutral analytical
$`\kappa`$ form rather than a frozen literal for their VAR-side
expectation, and the growth-neutrality condition was enforced through
the computed gain:
``` math
\begin{equation}
\label{eq:pac_kappa}
\kappa_{pac} = \frac{b_0(1-\rho_{aux})}{1-(1-b_0)\beta_{pac}\rho_{aux}},
\end{equation}
```
where $`\rho_{aux}`$ is the persistence of the block’s auxiliary
target-state equation and $`\beta_{pac}=0.98`$ is the shared PAC
discount factor. The gain $`\kappa_{pac}`$ ensures that the PAC
expectation term $`\kappa_{pac}(X - \hat{y})`$ goes to zero in the long
run, so investment converges and the capital-stock gap closes. For
non-mining business investment, $`b_0=0.096`$, $`\rho_{ib,aux}=0.694`$,
and $`\beta_{pac}=0.98`$ give $`\kappa_{pac,ib} = 0.0763`$ (as computed
in `au_pac.mod`). For housing investment, $`b_0=0.5397`$,
$`\rho_{ih,aux}=0.699`$, and $`\beta_{pac}=0.98`$ give
$`\kappa_{pac,ih} = 0.2373`$. The model of record has no $`\kappa`$
form: both investment hosts carry minted expectations of their composite
targets.

## Iterative OLS algorithm

The PAC short-run
equation <a href="#eq:pac_sr_compact" data-reference-type="eqref"
data-reference="eq:pac_sr_compact">[eq:pac_sr_compact]</a> contains
$`\mathcal{PV}_t(\Delta y^{*})`$ as a generated regressor: it is a
function of $`\chi`$, which is itself a function of the estimated
coefficients $`a_0, a_k`$. This creates a dependence between the
regressors and the parameters that rules out a single-step OLS
estimation. The archived reference resolved this loop by iterative OLS:

1.  For the block in question, construct a block-specific auxiliary
    VAR(1) carrying the block’s target state and the relevant
    belief-companion states. Seed the PAC coefficients $`a_0`$, $`a_k`$,
    and $`\omega`$ at their reference values.

2.  Solve the depth-$`m`$ characteristic polynomial of the cost
    function <a href="#eq:pac_cost" data-reference-type="eqref"
    data-reference="eq:pac_cost">[eq:pac_cost]</a> for $`\chi`$, the
    smallest real root in $`(0,1)`$.

3.  Evaluate the present-value resolvent
    $`PV_z = (I-\chi\Phi)^{-1}\chi\Phi`$ at the companion $`\Phi`$;
    extract the $`\mathcal{PV}_t(\Delta y^{*})`$ column.

4.  Subtract the structural PV terms — each at coefficient $`+1`$ for
    the demand-gap terms, or at $`-\sigma_{ces}`$ for user-cost terms —
    from the left-hand side.

5.  Regress the adjusted left-hand side on the remaining regressors (own
    lags, contemporaneous gap terms, COVID dummies) by OLS. Retain the
    free-estimated $`a_0`$, $`a_k`$ and the residual standard deviation.

6.  Update $`\chi`$ from the new coefficients and repeat from step 2.

7.  Iterate to convergence: $`\|\beta^{(k)} - \beta^{(k-1)}\|_{\infty} <
      10^{-4}`$.

In the reference all four AU-identified fitting blocks (VA price,
consumption, housing investment, employment) converged in 3–22
iterations. The business investment block converged onto its parameter
clamps, a deeper rejection signal documented in
Section <a href="#sec:pac_busrej" data-reference-type="ref"
data-reference="sec:pac_busrej">13.7</a>.

The reference’s per-block artefacts under
`data/pac_blocks/results_*.txt` are the source of truth for every
reference coefficient quoted in this paper. As a robustness check, three
estimation-side variants accompanied the iterative OLS results. First,
Dynare’s native `pac.estimate.nls` routine was applied to the same block
auxiliary VARs and data for the three core PAC blocks; NLS landed on the
reference values to three decimal places ($`|\Delta b_0| \le 0.006`$)
and kept the ECM speeds in $`(0,1)`$ without the clamps
(`data/pac_blocks/nls/`). Second, Newey–West HAC $`t`$-statistics
(Bartlett kernel, $`L = \lfloor 4(N/100)^{2/9} \rfloor`$) changed no
significance classification from heteroskedasticity-robust standard
errors, with the largest widening in the export speed ($`t`$: 4.6 to
3.6, still strongly significant; `results_hac_tstats.txt`). Third,
pre-COVID (to 2019:Q4) re-runs showed all parameters stable within 0.4
standard errors, with the one disclosed instability in the export ECM
speed (rising from 0.37 to 0.56, 2.3 standard errors, when
border-closure quarters are excluded;
`results_precovid_robustness.txt`).

The model of record does not use iterative OLS. A block that estimates
its host does so by nonlinear least squares in Dynare’s PAC form
(`pac.estimate.nls`), with the expectation computed from the block’s own
companion, and prints the native fit beside the carried value (the
consumption block carries no native fit); most speeds are calibrated
against those native fits, and the block reports
(`auspac/blocks/<block>_block_report.txt`) are the source of every
coefficient of the model of record
(Table <a href="#tab:dd_expectations_hosts" data-reference-type="ref"
data-reference="tab:dd_expectations_hosts">[tab:dd_expectations_hosts]</a>).

Table <a href="#tab:pac_blocks" data-reference-type="ref"
data-reference="tab:pac_blocks">[tab:pac_blocks]</a> summarises the
reference’s five PAC blocks.

<div class="tabular">

@L2.5cm S\[table-format=1.0\] L2.2cm S\[table-format=1.4\]
S\[table-format=1.4\] S\[table-format=1.4\] L2.8cm@ **Block** & $`m`$ &
**Target gap** & $`b_0`$ (ECM) & $`b_1`$ (lag) & $`\chi`$ & **$`+1`$
restriction**\
VA price ($`\hat{\pi}^Q_{nm}`$) & 1 & $`\hat{y}^{nm}`$ & 0.2577 & 0.3037
& 0.1736 & Imposed\
Consumption ($`\Delta\ln c`$) & 1 & $`\hat{y}^{au}`$ & 0.2006 & 0.0100 &
0.0100 & Imposed\
Housing inv. ($`\Delta\ln i^h`$) & 2 & $`\hat{y}^{au}`$ & 0.5397 &
0.2910 & 0.2553 & Imposed\
Employment ($`\Delta\ln n^{nm}`$) & 4 & $`\hat{y}^{nm}`$ & 0.5034 &
0.2391 & 0.3679 & Imposed\
Business inv. ($`\Delta\ln i^b_{nm}`$) & 2 & $`\hat{y}^{nm}`$ & 0.0960 &
0.3300 & 0.5921 & Imposed (Option-1: wp1044 calibration)\

</div>

*Notes:* All blocks share $`\beta_{pac}=0.98`$ (calibrated, subjective
discount factor). The $`\chi`$ values are the smallest stable roots of
the depth-$`m`$ characteristic polynomials, computed from the respective
ECM speed $`b_0`$ and PAC weight $`\omega`$ (consumption $`\chi`$ is at
the lower clamp — see note in text). For the business investment block,
$`b_0=0.096`$, $`b_1=0.33`$, $`b_2=0.11`$, and the demand accelerator
$`b_3=0.69`$ are imported from Table 3.5.13 (Option-1 calibration; the
AU single-equation iterative OLS fails the restriction test, as
documented in
Section <a href="#sec:pac_busrej" data-reference-type="ref"
data-reference="sec:pac_busrej">13.7</a>). The consumption AR lag
$`b_1^c=0.010`$ is at its lower clamp; the raw iterative-OLS estimate is
$`-0.12`$ (negative, hitting the clamp), treated as calibrated. Sources:
`au_pac.mod` parameter assignments; `results_va_price.txt`;
`results_employment.txt`; `results_business_inv_nm.txt`; ; .

## The $`m=1`$ model-consistent-expectations recursion

Under full model-consistent expectations the VAR-branch closed-form
expansion <a href="#eq:pac_pv_closeform" data-reference-type="eqref"
data-reference="eq:pac_pv_closeform">[eq:pac_pv_closeform]</a> is
replaced by a genuine forward recursion. For depth $`m=1`$ the infinite
discounted sum $`\mathcal{PV}_t(\Delta y^{*})`$ satisfies the recursion
``` math
\begin{equation}
\label{eq:pac_mce_rec}
\mathrm{pac}^{y}_t = (1-b_0)\,\beta_{pac}\,\mathrm{pac}^{y}_{t+1}
  + b_0\,\big(\Delta\hat{y}^{*}_t\big),
\end{equation}
```
where $`\mathrm{pac}^{y}_t \equiv \mathcal{PV}_t(\Delta y^*)`$ and the
coefficient $`(1-b_0)\beta_{pac}`$ is derived from the firm’s cost
parameters, not freely estimated.[^11]
Equation <a href="#eq:pac_mce_rec" data-reference-type="eqref"
data-reference="eq:pac_mce_rec">[eq:pac_mce_rec]</a> is the condition
that the optimally chosen present value of expected target growth
satisfies at each date when agents can fully revise their expectations.
It is not derived as an approximation; it is the exact first-order
condition of the depth-$`m=1`$ cost-minimisation problem under perfect
foresight (or its model-consistent-expectations analogue).

#### Growth neutrality of the recursion.

Under a permanent rise $`g`$ in target growth,
(<a href="#eq:pac_mce_rec" data-reference-type="ref"
data-reference="eq:pac_mce_rec">[eq:pac_mce_rec]</a>) settles at
$`\mathrm{pac}^{y} = b_0 g/[1-\beta_{pac}(1-b_0)]`$, so a host with
momentum lags $`a_k`$ passes through
$`\sum_k a_k + b_0/[1-\beta_{pac}(1-b_0)]`$ of $`g`$. Homogeneity
therefore requires a correction on the lagged trend growth of
``` math
\begin{equation}
\label{eq:pac_mce_gn}
\mathrm{GN}^{mce} \;=\; 1 - \sum_{k=1}^{m-1} a_k - \frac{b_0}{1-\beta_{pac}(1-b_0)},
\end{equation}
```
the forward counterpart
of <a href="#eq:pac_gn_term" data-reference-type="eqref"
data-reference="eq:pac_gn_term">[eq:pac_gn_term]</a>.

#### In the model of record.

The generated full-MCE model carries one recursion of the
form <a href="#eq:pac_mce_rec" data-reference-type="eqref"
data-reference="eq:pac_mce_rec">[eq:pac_mce_rec]</a> for each of the six
PAC hosts (`PE_MCE_*`), on the change of the host’s *live* composite
target and at $`\beta_{pac}=0.98`$; it replaces the host’s whole
backward expectation block, minted growth-neutrality term included. The
four spending hosts — consumption, non-mining business investment,
dwelling investment and mining investment — add the
correction <a href="#eq:pac_mce_gn" data-reference-type="eqref"
data-reference="eq:pac_mce_gn">[eq:pac_mce_gn]</a> on the lagged growth
of the trend their backward equation’s own correction reads
(consumption’s also nets the weight of its wage-bill growth leg), and
the hours host carries none (disclosure 100); in the price host the same
condition sets the coefficient of the target-path inflation term in
place of the backward value. The hybrid regime keeps the hosts’ backward
belief expectations and makes only the financial present values forward.
Because the shipped hosts have between one and three momentum lags, the
recursion is a shortcut to Dynare’s native order-$`m`$ MCE form on the
mint’s components; the difference is measured by substitution along the
solved MCE paths and carried as a caveat
(Section <a href="#sec:dd_expectations_regimes" data-reference-type="ref"
data-reference="sec:dd_expectations_regimes">3.3</a>; disclosure 9).

#### In the archived reference.

The order $`m=1`$ was used by the VA-price and consumption blocks and,
in the forward branch, both investment blocks; the same recursion
structure applied to each of the five blocks, with the appropriate
target gap $`\Delta\hat{y}^{*}`$ substituted. For non-mining business
investment and housing investment, the MCE recursion took
$`\hat{y}^* = \ln\ell^{eff,cyc} - \sigma_{nm}\,\widehat{rKB}`$ (the
user-cost-adjusted effective-labour target) and
$`\hat{y}^* = \ln\ell^{eff,cyc}`$ respectively, each going to zero in
the long run so investment converges. The recursion was *hand-rolled* —
written as an explicit Dynare forward-looking equation rather than as a
native `pac_expectation()` block — because a contemporaneous
$`\Delta\ln y^*`$ trend target is architecturally disallowed in the
native Dynare PAC-trend treatment: the native block requires the trend
component to be declared separately, whereas the reference’s target
conflated cyclical and trend contributions into a single exogenous
state.

Under the reference’s full-MCE regime (REGIME$`=1`$) all five recursions
were live jumpers; the Blanchard–Kahn condition counted eleven explosive
roots against eleven forward-looking variables, with
$`\max|\mathrm{eig}|=2.22`$. Under its HYBRID (REGIME$`=2`$) only the
three financial PV objects ($`pv_i`$, $`pv_{i,uip}`$, $`pv_{r,lh,gap}`$)
were forward; the PAC recursions and the income/unemployment PVs
remained VAR-based, with three explosive roots against three
forward-looking variables, $`\max|\mathrm{eig}|=1.09`$
(`archive/gates/check_bk_report_regime{1,2}.txt`). The qualitative
consequence of the forward terms is visible in the reference’s IRF
regime comparison for a 100 basis-point tightening: the output-gap
trough is $`-0.58`$ per cent in the VAR regime (Q9), $`-0.54`$ per cent
under full MCE (Q7) and $`-0.64`$ per cent under HYBRID (Q8)
(`auspac/ported/CURRENT_IRF_PINS.txt`). The model of record makes no
Blanchard–Kahn claim: its forward regimes are solved by perfect
foresight in levels
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

## $`h`$-vector construction

In the archived reference’s production (VAR) regime the closed-form
expression <a href="#eq:pac_pv_closeform" data-reference-type="eqref"
data-reference="eq:pac_pv_closeform">[eq:pac_pv_closeform]</a> was
evaluated once at the frozen belief companion $`\Phi`$ and written
verbatim into `au_pac.mod` as a linear combination of lagged belief
states. The resulting coefficient row vectors are the *$`h`$-vectors*:
``` math
\begin{equation}
\label{eq:hvec_def}
\mathrm{pac\_expectation}_t
  = h_0 + \mathbf{h}^{\prime}\,z_{t-1},
\end{equation}
```
where $`z_{t-1}`$ is the vector of lagged belief states and $`h_0`$ is a
constant. Six $`h`$-vectors were live in the reference: for consumption
(`h_pac_c`), housing investment (`h_pac_ih`), non-mining VA price
(`h_pac_pQ_nm`), non-mining employment (`h_pac_n_nm`), non-mining
business investment (`h_pac_ib_nm`), and mining business investment
(`h_pac_ib_m`). Each loaded between 20 and 23 lagged states, spanning
the four cyclical sector gaps ($`\hat{y}^{nm}`$, $`\hat{q}^m`$,
$`\hat{y}^{nmk}`$, $`\hat{y}^{dw}`$), the belief policy-rate, inflation,
unemployment, US-gap and FX states, the price legs ($`\pi^Q`$,
$`\pi^m`$, $`\Delta\ln p^{com}`$), and each block’s own realised
target-projection state.

The reference’s $`h`$-vectors were *not* hand-set and not separately
estimated. They were machine-generated by the regeneration pipeline
described in and adapted for AUSPAC: Dynare’s `pac.print()` was run on a
per-block auxiliary model file to expand the `pac_expectation()` call as
a linear combination of state variables; `cherrypick()` extracted
simulation-ready equations; and `aggregate()` composed them with the
structural identities into `au_pac.mod`. The pipeline was re-run
whenever the belief companion changed; each regeneration was followed by
a `check_belief_sync` pass confirming that the live and belief rows
agreed on the intended structure. The five VAR-branch PV literals
($`pv_{yh}`$, $`pv_{u,gap}`$, $`pv_i`$, $`pv_{i,uip}`$,
$`pv_{r,lh,gap}`$) were patched from the same belief-companion vintage,
so the two devices were mutually consistent.

Two implementation notes applied to the reference. First, its housing
investment and non-mining business investment blocks carried the *frozen
belief-vintage record* in `tab_hvectors.tex` for documentation, but the
*live* REGIME$`=0`$ expectation for these blocks used the analytical
$`\kappa`$ growth-neutral form
<a href="#eq:pac_kappa" data-reference-type="eqref"
data-reference="eq:pac_kappa">[eq:pac_kappa]</a> rather than the frozen
literal. Second, its consumption $`h`$-vector was evaluated net of the
persistent potential-output anchor
$`(\ln Q^N_{cyc} - \ln Q^N_g - \phi_{fo}\,w^m_{qn}\ln Q^N_{m,cyc})/s^{inc}_{dom}`$
(a growth-neutrality fix applied after the regeneration step; the
divisor is the domestic-income normalisation of
Section <a href="#sec:c_target" data-reference-type="ref"
data-reference="sec:c_target">[sec:c_target]</a>, carried so that the
netting matches the $`\hat{c}`$ base term for term). The netting was
textual only: the own-target-lag loading $`h^{c}_{\hat{c},1}`$ was
exactly zero after the pure-cointegration target of
Section <a href="#sec:c_target" data-reference-type="ref"
data-reference="sec:c_target">[sec:c_target]</a>, so the term was
multiplied by zero.
Table <a href="#tab:hvectors" data-reference-type="ref"
data-reference="tab:hvectors">[tab:hvectors]</a> reproduces the
reference’s full coefficient matrix from `au_pac.mod`.

<div class="tabular">

l \*6S\[table-format=-1.4\] &\
(lr)2-7 *Belief state* $`z_{t-1}`$ & $`c`$ & $`i^h`$ & $`\pi^Q_{nm}`$ &
$`n_{nm}`$ & $`i^b_{nm}`$ & $`i^b_m`$\
Constant & -0.0000 & -0.0000 & -0.0000 & 0.0000 & 0.0000 & 0.0000\
$`\hat{y}^{nm}_{t-1}`$ & 0.0155 & 0.0635 & 0.0734 & 0.1605 & -0.0005 &
0.0000\
$`\hat{q}^m_{t-1}`$ & 0.0031 & 0.0120 & 0.0134 & 0.0000 & -0.0005 &
0.0000\
$`\hat{y}^{nmk}_{t-1}`$& 0.0029 & 0.0125 & 0.0152 & 0.0001 & -0.0009 &
0.0000\
$`\hat{y}^{dw}_{t-1}`$ & 0.0048 & 0.0149 & 0.0139 & -0.0000 & -0.0004 &
0.0000\
$`\hat{\imath}_{t-1}`$ & -0.0013 & -0.0017 & -0.0059 & -0.0003 & -0.0058
& 0.0000\
$`\hat{\imath}_{t-2}`$ & 0.0000 & 0.0000 & 0.0000 & 0.0000 & 0.0000 &
0.0000\
$`\hat{\pi}^{AU}_{t-1}`$ & 0.0005 & 0.0008 & 0.0208 & 0.0003 & -0.0003 &
0.0000\
$`\hat{u}_{t-1}`$ & 0.0080 & 0.0269 & 0.0689 & -0.0015 & 0.1630 &
0.0000\
$`\hat{y}^{US}_{t-1}`$ & 0.0011 & 0.0029 & 0.0019 & 0.0002 & -0.0009 &
0.0000\
$`\hat{g}_{t-1}`$ & 0.0010 & 0.0028 & 0.0018 & 0.0020 & -0.0008 &
0.0000\
$`\hat{s}_{t-1}`$ & -0.0000 & -0.0000 & -0.0001 & 0.0000 & 0.0000 &
0.0000\
$`\hat{s}_{t-2}`$ & 0.0000 & 0.0000 & 0.0002 & -0.0000 & -0.0000 &
0.0000\
\
$`\hat{c}_{t-1}`$ (netted) & 0.0465 & — & — & — & — & —\
$`\hat{\imath}^h_{t-1}`$ & — & 0.1276 & — & — & — & —\
$`\hat{\pi}^Q_{t-1}`$ (level) & — & — & 0.0332 & — & — & —\
$`\hat{n}_{t-1}`$ & — & — & — & 0.3225 & — & —\
$`\widehat{ib}_{nm,t-1}`$ & — & — & — & — & 0.0237 & —\
$`\widehat{ib}_{m,t-1}`$ (cyclical) & — & — & — & — & — & 0.0323\
\
$`\Delta\ln p^{com}_{t-1}`$ & 0.0000 & 0.0000 & 0.0004 & 0.0000 &
-0.0000 & 0.0008\
$`\hat{\pi}^{AU}_{t-1}`$ (piQ aux) & — & — & 0.0000 & — & — & —\
$`\hat{\pi}^w_{t-1}`$ & — & — & 0.0534 & — & — & —\
$`\hat{\tau}^{PAYG}_{t-1}`$ & -0.0286 & — & — & — & — & —\
$`\hat{\tau}^{GST}_{t-1}`$ & — & — & 0.0145 & — & — & —\
$`\hat{\tau}^{CIT}_{t-1}`$ & — & — & — & — & -0.0006 & —\
$`\widehat{rKB}_{t-1}`$ & — & — & — & — & -0.0068 & —\
$`\hat{y}^H_{t-1}`$ (ratio) & 0.1233 & — & — & — & — & —\
$`\Delta\ln N^{bar}_{t-1}`$ (pop) & — & — & — & 0.6944 & — & —\
$`\hat{p}^{com}_{t-1}`$ (gap) & — & — & — & — & — & 0.0006\

</div>

*Notes:* Each column gives the coefficients of the policy-function
equation $`\mathrm{pac\_expectation}_{t} = h'\,z_{t-1}`$ for the
indicated PAC block, where $`z_{t-1}`$ is the belief state vector
(Table <a href="#tab:belief_var_A" data-reference-type="ref"
data-reference="tab:belief_var_A">[tab:belief_var_A]</a>). Coefficients
reported directly from the frozen belief-VAR projection stored in
`archive/au_pac.mod`. All anchor/trend loadings (ibar, pibar_au,
pibar_us, pi_us_gap) are exactly zero (structural: trend anchors
forecast out of the stationary belief gap PV). The $`i^h`$ (housing
investment) and $`i^b_{nm}`$ (non-mining business investment) blocks are
the frozen belief-vintage record; the live REGIME=0 expectation for
these blocks uses the analytical $`\kappa`$ growth-neutral form. For the
consumption block, $`\hat{c}_{t-1}`$ is evaluated net of the persistent
potential-output anchor
$`(\ln Q^N_{cyc} - \ln Q^N_g - \phi_{fo}\,w_m\,\ln Q^N_{m,cyc})/s^{inc}_{dom}`$
(growth-neutrality fix; $`s^{inc}_{dom} = 0.8012`$ is the
domestic-income normalisation, so that the netting matches the
$`\hat{c}`$ base). The loading on this term is exactly zero, so the
netting is textual rather than live. For mining investment,
$`\widehat{ib}_{m,t-1}`$ loads on the cyclical component
$`\theta_{ibm,cf}(1-s^m_{rent})\,\hat{p}^{com}/100`$ only.

#### In the model of record.

The model of record keeps the
form <a href="#eq:hvec_def" data-reference-type="eqref"
data-reference="eq:hvec_def">[eq:hvec_def]</a> but not the pipeline.
Each host’s expectation is declared per component in the block’s
`pac_target_info`, and Dynare’s `pac.update.expectation` mints the
loadings from the block’s own companion, speed, lags and discount in the
session that estimates the block; the builder carries them into the
joint model, so there is no stored literal to synchronise. Every
companion but the mining host’s is the shared belief core plus the
host’s own target laws, so each gap component’s vector can load any
state of the core and of the host’s own laws. Most load many of them,
though some loadings are exactly zero (those on the lagged rate-gap
copy, for example), and the consumption income-ratio component loads
only its own lagged ratio. The trend components load only a constant and
their own lagged growth, and the mining vector loads its target and the
commodity and exchange-rate states. The constants of the consumption,
dwelling, business-investment and mining expectations are derived so
that each expectation supplies its share of balanced-path growth. The
selected loadings are in
Table <a href="#tab:dd_expectations_hvec" data-reference-type="ref"
data-reference="tab:dd_expectations_hvec">[tab:dd_expectations_hvec]</a>
and the full vectors in section 4 of the model description
(`documentation/AUSPAC_MODEL_DESCRIPTION.md`).

## Business-investment PAC rejection on Australian data

Four of the reference’s five PAC blocks estimated cleanly on Australian
data under the imposed $`+1`$ restriction. Business investment alone
rejected the structural PAC form — on both the aggregate non-dwelling
GFCF series and on the cleaner ex-mining (non-mining-market)
reconstruction introduced by the industry split.

#### The structural restriction.

The wp1044 specification delivers four present-value terms with
*structural* (i.e. algebraically fixed) coefficients:
``` math
\begin{equation}
\label{eq:ib_foc}
\Delta\ln I^b_t = \cdots
  + (+1)\,\mathcal{PV}(\Delta\hat{q})
  + (+1)\,\mathcal{PV}(\Delta\bar{q})
  - \sigma_{nm}\,\mathcal{PV}(\Delta\ln\hat{r}_{KB})
  - \sigma_{nm}\,\mathcal{PV}(\Delta\ln\bar{r}_{KB}),
\end{equation}
```
where $`\sigma_{nm}=0.5366`$ is the reference’s non-mining CES
substitution elasticity (estimated; `au_pac.mod` line 1050).[^12] The
wp1044 specification reports $`R^2=0.83`$ on French data with the
restriction imposed.

#### The AU iterative-OLS outcome.

Eleven specification variants were estimated on $`N \approx 121`$
quarterly observations (1993:Q2–2023:Q3). The only variant with a
respectable fit ($`R^2=0.53`$) is the one that *freely estimates* the PV
coefficients (variant v3-A), abandoning the structural restriction
entirely. Under v3-A the free-OLS estimate of the lead coefficient is
$`\widehat{\mathrm{coef}}[\mathcal{PV}(\Delta\hat{q})] = -5.03`$ against
the required $`+1.00`$: wrong sign and $`5 \times`$ wrong magnitude. On
the non-mining (ex-mining) subsample, iterative OLS returns an ECM speed
$`b_0=1.606`$ (explosive, $`t=4.64`$), an implausibly large momentum lag
$`b_1=0.830`$, and a wrong-signed accelerator $`b_3=-0.828`$
($`t=-0.58`$, $`N=121`$), with $`R^2=0.183`$
(`results_business_inv_nm.txt`). The aggregate series is weaker still
($`R^2 \approx 0.09`$, no valid $`\chi`$ root;
`results_business_inv.txt`). An alternative-target test replacing the
value-added gap with a commodity-augmented terms-of-trade target
($`q_{AU} = q + 0.18\ln\mathrm{ToT}`$) produces a lead coefficient near
zero ($`-0.11`$) and does not rescue the structure. Neither component of
AU business investment satisfies the strict restriction: the mining leg
because it is supply- and commodity-driven with no domestic rate
sensitivity (the rate-term OLS coefficient is insignificant, $`t=0.90`$,
and wrong-signed), and the non-mining leg because the forward-looking
first-order condition is itself not supported by the data.

#### The reference’s Option-1 calibration.

The reference adopted the standard small-open-economy convention: import
the deep parameters from the better-identified French specification and
let AU-specific dynamics enter through the surrounding model. Its block
carried the wp1044 Table 3.5.13 values:
``` math
\begin{equation}
\label{eq:ib_option1}
b_{0,ib} = 0.096,\quad b_{1,ib} = 0.33,\quad
b_{2,ib} = 0.11,\quad b_{3,ib} = 0.69,\quad
\omega_{ib} = 0.35,\quad \sigma_{nm} = 0.5366.
\end{equation}
```
The PAC *form* — coefficient $`+1`$ on the VA-growth PV terms,
coefficient $`-\sigma_{nm}`$ on the user-cost PV terms — was preserved
verbatim in the simulation; only the deep parameters were imported.
AU-specific dynamics entered through the AU-estimated belief VAR
propagating into the block’s PAC expectation, the separately estimated
rate-insensitive mining ECM ($`b_{0,ibm}=0.1269`$, $`t=-2.51`$; capacity
ratchet $`\kappa^m_{qk}=0.51`$), the AU-sized shock
($`\varepsilon^{ib,nm}`$ standard deviation $`0.0272`$), and the AU
commodity and FX channels entering via the GDP identity and the
real-WACC user cost. Its desired-investment target was re-anchored to
the exogenous effective-labour trend $`\ell^{eff,cyc}`$, pinning
$`k^*=0`$ and keeping TFP/labour-to-GDP at exactly $`1{:}1`$, and a
Tobin’s-Q capital-stock accelerator,
$`\lambda_{kacc}[(\ln N^{eff} + \ln\lambda^N) - \ln K^{nm}]`$ with
$`\lambda_{kacc}=0.05`$ (calibrated small, the same identification
weakness that drove the PAC rejection), shortened the non-mining
capital-gap half-life from approximately 7.2 to 5.2 years. Under a 100
basis-point policy tightening in its VAR regime the reference’s output
gap troughs at $`-0.58`$ per cent at Q9
(`auspac/ported/CURRENT_IRF_PINS.txt`). The muted rate channel is a
direct consequence of the rejection: the forward-looking investment
first-order condition that would sharpen it is not identified on AU data
and is therefore not imposed.

#### In the model of record.

The model of record re-estimates the non-mining host in its own PAC
form, against a composite target — a capital-consistent trend plus a
belief component that carries the non-mining demand gap and the
user-cost gap — with the expectation minted at each candidate speed. On
that specification the Australian PAC-consistent interval for the speed
is $`0.002`$–$`0.070`$ and FR-BDF’s $`0.096`$ is rejected, so the speed
is calibrated at $`0.07`$, the interval’s top, with FR-BDF’s lags
$`0.33`$ and $`0.11`$ (disclosure 42). The short-run accelerator reads
the growth of final demand excluding business investment at $`0.7762`$;
the Tobin’s-Q pull in the short-run equation is carried at zero, and a
calibrated capital-gap term enters the target instead
(Section <a href="#sec:dd_investment_nm" data-reference-type="ref"
data-reference="sec:dd_investment_nm">6.1</a>). The mining host is a
separate PAC host with a single cash-flow target of kind `dl`
(Section <a href="#sec:dd_investment_m" data-reference-type="ref"
data-reference="sec:dd_investment_m">6.3</a>).

# Equations of the Model of Record

This appendix lists every equation of the model of record by block,
generated from the compiled joint model, so it cannot drift from what is
solved. The feature reference’s equation listing, in closed mathematical
form, is kept in
Appendix <a href="#app:ref_equations" data-reference-type="ref"
data-reference="app:ref_equations">[app:ref_equations]</a>.

Each equation is printed in the model’s own Dynare text, read from the
compiled joint model (`auspac/model/consumption_joint.mod`); a name is
the equation’s left-hand variable, `diff()` is the first difference,
`(-1)` a lag and `(+1)` a lead (leads appear only in the forward
regimes’ variants). Residuals are the `res_` exogenous; identities carry
none. The block’s economics are summarised before its equations;
Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>–<a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a> discuss them.

## CONSUMPTION (36 equations)

Household consumption excluding rent (`AU_HH_COR`) is a PAC host
error-correcting to a composite target: permanent income
(`AU_HH_OCOR_L`, an I(1) trend in logs with the private domestic
potential income `AU_HH_YPOT` behind it: potential output net of the
foreign-owned mining share; government spending is not netted from it,
so a temporary fiscal shock does not lower permanent income), the income
ratio (non-property disposable income over household potential,
`AU_YH_RATIO`, through `AU_PV_YH`; rows A1 and HH3, so the income-tax
gap acts through disposable income and its own present-value leg
`au_c_pvtax` is carried at zero), the rate gap and the
expected-inflation gap, and three lagged household balance-sheet stocks
as level terms (net liquid assets, financial assets and housing, row
HH3, which replace the single wealth gap of row SP.G) (the expectation
of each stationary gap component forecasts its future CHANGES,
`kind dl`, since row DB1.4, §1.-754; the income trend’s forecasts its
growth, `kind dd`); short-run legs read the output gap and the after-tax
real wage bill; the debt-service, deposit-income and transfers legs are
written and carried at zero (rows CF0 and TW0). Each stationary
component carries a minted expectation (`pe_*`) from the insulated
belief VAR (`var_model esat_consumption`).

<div class="flushleft">

(B1) `pe_ocor = h_pac_consumption_component1_constant+h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1))+h_pac_consumption_component1_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1)+h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1)+h_pac_consumption_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1)+h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1)+h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1)+h_pac_consumption_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1)+h_pac_consumption_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1)+h_pac_consumption_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1)+h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1)+h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1)+h_pac_consumption_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1)+h_pac_consumption_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1)+h_pac_consumption_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1)+h_pac_consumption_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1)+h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1)+h_pac_consumption_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1)+h_pac_consumption_component1_var_AU_PI_M_lag_1*AU_PI_M(-1)`\
(B2) `pe_i_gap = h_pac_consumption_component2_constant+diff(AU_HH_OCOR_L(-1))*h_pac_consumption_component2_var_AUX_DIFF_10_lag_1+AU_YH_RATIO(-1)*h_pac_consumption_component2_var_AU_YH_RATIO_lag_1+AU_TAU_PAYG_GAP(-1)*h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1+AU_YHAT_NM(-1)*h_pac_consumption_component2_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_consumption_component2_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_consumption_component2_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_consumption_component2_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_consumption_component2_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1+AU_G_GAP(-1)*h_pac_consumption_component2_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_consumption_component2_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_consumption_component2_var_AU_DPCOM_lag_1+AU_S_GAP(-1)*h_pac_consumption_component2_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1+AU_PIBAR(-1)*h_pac_consumption_component2_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_consumption_component2_var_AU_PI_M_lag_1`\
(B3) `pe_pi_gap = h_pac_consumption_component3_constant+diff(AU_HH_OCOR_L(-1))*h_pac_consumption_component3_var_AUX_DIFF_10_lag_1+AU_YH_RATIO(-1)*h_pac_consumption_component3_var_AU_YH_RATIO_lag_1+AU_TAU_PAYG_GAP(-1)*h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1+AU_YHAT_NM(-1)*h_pac_consumption_component3_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_consumption_component3_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1+h_pac_consumption_component3_var_AU_PI_GAP_lag_1*(au_cei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+AU_PI_GAP(-1)*(1-au_cei_on))+AU_U_GAP(-1)*h_pac_consumption_component3_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_consumption_component3_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1+AU_G_GAP(-1)*h_pac_consumption_component3_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_consumption_component3_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_consumption_component3_var_AU_DPCOM_lag_1+AU_S_GAP(-1)*h_pac_consumption_component3_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1+AU_PIBAR(-1)*h_pac_consumption_component3_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_consumption_component3_var_AU_PI_M_lag_1`\
(B4) `pe_yh = h_pac_consumption_component4_constant+diff(AU_HH_OCOR_L(-1))*h_pac_consumption_component4_var_AUX_DIFF_10_lag_1+AU_YH_RATIO(-1)*h_pac_consumption_component4_var_AU_YH_RATIO_lag_1+AU_TAU_PAYG_GAP(-1)*h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1+AU_YHAT_NM(-1)*h_pac_consumption_component4_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_consumption_component4_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_consumption_component4_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_consumption_component4_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_consumption_component4_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1+AU_G_GAP(-1)*h_pac_consumption_component4_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_consumption_component4_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_consumption_component4_var_AU_DPCOM_lag_1+AU_S_GAP(-1)*h_pac_consumption_component4_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1+AU_PIBAR(-1)*h_pac_consumption_component4_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_consumption_component4_var_AU_PI_M_lag_1+au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2))`\
(B5) `diff(log(AU_HH_COR)) = pe_ocor+au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP+alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))+au_c_dsr*AU_DSR_GAP-au_c_dsr*AU_DSR_GAP(-1)+au_c_dep*AU_DEP_INC_GAP-au_c_dep*AU_DEP_INC_GAP(-1)+au_c_trwb*AU_TR_H_REAL_GAP(-1)-au_c_trwb*AU_TR_H_REAL_GAP(-2)+diff(AU_HH_OCOR_L(-1))*pac_consumption_component1_pac_growth_neutrality_correction+pe_i_gap*au_c_tw_i+pe_pi_gap*au_c_tw_pi+pe_yh*au_c_tw_yh+res_AU_HH_COR`\
(B6) `AU_HH_OCOR_L = res_AU_HH_OCOR+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1))+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)-au_tgm_on*au_c_tgm*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-exp(X_AU_RPREF))/AU_HH_YPOT(-1))`\
(B7) `AU_HH_YPOT = exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*(exp(AU_QNM_CYC-au_ypot_qk*(AU_ELS_L-AU_QM_TREND-au_elsqmt_launch))-1))`\
(B8) `AU_WB_L = log(AU_HH_DIR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_wb_l_launch`\
(B9) `AU_HH_TARGET = AU_HH_OCOR_L+AU_PV_YH+AU_I_GAP*au_c_tw_i_live+(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)*au_c_tw_pi_live+AU_TAU_PAYG_GAP*au_c_pvtax+au_c_w*AU_WEALTH_GAP(-1)-au_nfw_on*au_c_nfa*AU_NFD_L/400+au_hh3_on*(au_hh_gn*(AU_HH_NLA(-1)-X_AU_HHNREF)+au_hh_gi*(AU_HH_IFA(-1)-X_AU_HHIREF)+au_hh_gh*(AU_HH_HA(-1)-X_AU_HHHREF)-au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF))-au_c_w*au_ctw_on*((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1)-AU_P_QNM_L(-1))/100-X_AU_PCREF)`\
(B10) `AU_YH_RATIO = (1-au_cty_on)*(res_AU_YH_RATIO+AU_U_GAP(-1)*a_yh_u/100+AU_YH_RATIO(-1)*rho_yh_aux+a_yh_y*AU_Y_GAP(-1))+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP)`\
(B11) `AU_TAU_PAYG_GAP = res_c_taupayg+AU_TAU_PAYG_GAP(-1)*rho_tau_PAYG+AU_Y_GAP(-1)*alpha_tau`\
(B12) `AU_DLN_C = diff(log(AU_HH_COR))+au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1))`\
(B13) `AU_PV_YH = AU_YH_RATIO(-1)*0.569638212343+AU_BS_YHAT_NM(-1)*0.000000000000-0.000000000000*AU_BS_U_GAP(-1)/100+0.000000000000*AU_BS_YHAT_DW_GAP(-1)+0.000000000000*AU_BS_QM_GAP(-1)+0.000000000000*AU_BS_YHAT_US(-1)/100+0.000000000000*AU_BS_YHAT_NMK_GAP(-1)+0.000000000000*AU_BS_G_GAP(-1)-0.000000000000*AU_BS_I_GAP(-1)+AU_BS_PI_GAP(-1)*0.000000000000-0.000000000000*AU_BS_S_GAP_LAG(-1)/100+0.000000000000*AU_BS_S_GAP(-1)/100+0.000000000000*AU_DPCOM(-1)*100+AU_YHP(-1)*au_yp_on*0.430361787657`\
(B14) `AU_YHP = AU_YHP(-1)*au_yp_rho+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF)`\
(B15) `AU_YHD = AU_YH_RATIO-X_AU_YHPREF`\
(B16) `AU_BS_YHAT_NM = AU_BS_YHAT_NM(-1)*0.6769-0.0042*(AU_BS_I_GAP(-1)-AU_BS_PI_GAP(-1))+AU_BS_YHAT_US(-1)*0.0033/100+AU_BS_G_GAP(-1)*0.0284+res_bs_yhat_nm`\
(B17) `AU_BS_G_GAP = AU_BS_G_GAP(-1)*0.7399+res_bs_g_gap`\
(B18) `AU_BS_S_GAP = AU_BS_S_GAP(-1)*0.775+res_bs_s_gap`\
(B19) `AU_BS_S_GAP_LAG = AU_BS_S_GAP(-1)+res_bs_s_gap_lag`\
(B20) `AU_BS_QM_GAP = AU_BS_QM_GAP(-1)*0.6301+AU_BS_YHAT_US(-1)/100*0.0467+res_bs_qm_gap`\
(B21) `AU_BS_YHAT_NMK_GAP = AU_BS_YHAT_NMK_GAP(-1)*0.2134+AU_BS_YHAT_US(-1)/100*0.08+AU_BS_YHAT_NM(-1)*0.12+res_bs_yhat_nmk_gap`\
(B22) `AU_BS_YHAT_DW_GAP = AU_BS_YHAT_DW_GAP(-1)*0.945+res_bs_yhat_dw_gap`\
(B23) `AU_BS_I_GAP = AU_BS_I_GAP(-1)*0.93+AU_BS_PI_GAP(-1)*0.0294-0.048*AU_BS_U_GAP+res_bs_i_gap`\
(B24) `AU_BS_I_GAP_LAG = AU_BS_I_GAP(-1)+res_bs_i_gap_lag`\
(B25) `AU_BS_PI_GAP = AU_BS_PI_GAP(-1)*0.2578+5.1182*(AU_BS_QM_GAP(-1)*0.118+AU_BS_YHAT_NM(-1)*0.6042999999999999+AU_BS_YHAT_NMK_GAP(-1)*0.1849+AU_BS_YHAT_DW_GAP(-1)*0.0928)+(AU_PI_M(-1)-AU_PIBAR(-1))*0.0193+AU_DPCOM(-1)*100*0.0048+res_bs_pi_gap`\
(B26) `AU_BS_U_GAP = AU_BS_U_GAP(-1)*0.8261+(-11.43)*(AU_BS_QM_GAP*0.006637+AU_BS_YHAT_NM*0.885216+AU_BS_YHAT_NMK_GAP*0.108147)+res_bs_u_gap`\
(B27) `AU_BS_YHAT_US = AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us`\
(B28) `AU_TAU_GST_GAP = res_pq_taugst+AU_TAU_GST_GAP(-1)*au_tau_gst_rho+AU_Y_GAP(-1)*au_tau_gst_y`\
(B29) `AU_HH_YNP = log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP))/(au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax_np`\
(B30) `AU_HH_IFT = AU_WT_H_REAL_GAP*au_hh_ssup+AU_PROP_H_REAL_GAP*au_hh_simp`\
(B31) `AU_HH_RL = AU_HH_RL(-1)+au_hh_kl*(AU_I_LH-AU_HH_RL(-1))`\
(B32) `AU_HH_RD = AU_HH_RD(-1)+au_hh_kd*(AU_PITAR_EFF+AU_I_DEP_GAP-AU_HH_RD(-1))`\
(B33) `AU_HH_NLF = AU_HH_YNP+AU_PROP_H_REAL_GAP*au_hh_sdiv+AU_DWH_REAL*au_hh_sdw+AU_HH_RD*4*au_hh_dd/100-AU_HH_RL*4*au_hh_dl/100-au_hh_sc*(log(AU_HH_COR)-AU_ELS_L)-au_hh_sih*(log(AU_IH)-AU_ELS_L)-AU_WT_H_REAL_GAP*au_hh_ssup`\
(B34) `AU_HH_NLA = AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(diff(log(AU_PQ))+AU_HH_YNP-AU_HH_YNP(-1)+diff(AU_ELS_L)-au_g_y/100)+AU_HH_NLF/4`\
(B35) `AU_HH_IFA = AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+AU_HH_IFT/4`\
(B36) `AU_HH_HA = AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4`\

</div>

## BUSINESS INV (12 equations)

Non-mining business investment (`AU_IB_NM`) error-corrects (since row
SP.K4b, the ECB-BASE PAC structure) to the composite target the
expectation forecasts: the trend `AU_IB_NM_O` (the
capital-stock-consistent level) plus the belief component
`AU_IB_NM_HAT`, which carries the user-cost gap `AU_RKB_GAP` and the
non-mining output gap; the belief hat `AU_IB_NM_HAT` carries the output
gap and the user cost (its expectation forecasts the hat’s future
changes, `kind dl`, row DB1.4; disclosure 34); short-run legs (row
SP.K4, FR-BDF 2026’s form): the growth of final demand excluding
business investment against the balanced-growth rate (`AU_DF_G`, 0.78,
contemporaneous); the Tobin’s-Q-type capital-gap pull `AU_Q_GAP` is
carried at zero (rejected on AU data, disclosure 42). EC is CALIBRATED
at 0.07 (the top of the Australian PAC-consistent interval, rows SP.K6b,
disclosure 42); L1 0.33 and L2 0.11 are FR-BDF 2026’s. The capital
stock, the user cost (with the capital-gains smoother `au_rkb_cgk`) and
the 10-year rate’s role are in the financial and supply blocks.

<div class="flushleft">

(B37) `pe_ibnm_o = h_pac_binv_component1_constant+h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1))+h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1)+h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1)+AU_YHAT_NM(-1)*h_pac_binv_component1_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_binv_component1_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_binv_component1_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_binv_component1_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_binv_component1_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1+AU_S_GAP(-1)*h_pac_binv_component1_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1+AU_G_GAP(-1)*h_pac_binv_component1_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_binv_component1_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_binv_component1_var_AU_DPCOM_lag_1+AU_PIBAR(-1)*h_pac_binv_component1_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_binv_component1_var_AU_PI_M_lag_1`\
(B38) `pe_ibhat = h_pac_binv_component2_constant+diff(AU_IB_NM_O(-1))*h_pac_binv_component2_var_AUX_DIFF_10_lag_1+h_pac_binv_component2_var_AU_RKB_GAP_lag_1*(AU_RKB_GAP(-1)-au_ibr_on*X_AU_RKBREF)+h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*(AU_IB_NM_HAT(-1)-au_ibr_on*X_AU_IBHREF)+h_pac_binv_component2_var_AU_YHAT_NM_lag_1*(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))+AU_I_GAP(-1)*h_pac_binv_component2_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_binv_component2_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_binv_component2_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_binv_component2_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1+AU_S_GAP(-1)*h_pac_binv_component2_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1+AU_G_GAP(-1)*h_pac_binv_component2_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_binv_component2_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_binv_component2_var_AU_DPCOM_lag_1+AU_PIBAR(-1)*h_pac_binv_component2_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_binv_component2_var_AU_PI_M_lag_1`\
(B39) `diff(log(AU_IB_NM)) = pe_ibnm_o+au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+diff(log(AU_IB_NM(-1)))*au_ib_nm_pac_L1+au_ib_nm_pac_L2*AU_DLN_IB1(-1)+diff(AU_IB_NM_O(-1))*pac_binv_component1_pac_growth_neutrality_correction+pe_ibhat*au_binv_hat_w+AU_DF_G*au_binv_df+au_binv_kacc*AU_Q_GAP(-1)+res_AU_IB_NM`\
(B40) `AU_IB_NM_O = res_AU_IB_NM_O+au_binv_tar_const+AU_ELS_L(-1)*au_binv_scale+au_inv_kn_on*au_inv_kn*(au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)))-X_AU_KNMREF)`\
(B41) `AU_IB_NM_TARGET = AU_IB_NM_O+au_binv_hat_w*AU_IB_NM_HAT+au_inv_k_on*au_binv_k*(AU_Q_GAP(-1)-X_AU_QREF)`\
(B42) `AU_DLN_IB1 = diff(log(AU_IB_NM(-1)))`\
(B43) `AU_Q_GAP = AU_ELS_L-AU_RKB_GAP*au_theta_kq/au_uc_k_ss-log(AU_KB_NM)-au_q_gap_launch`\
(B44) `AU_IB_NM_HAT = AU_IB_NM_HAT(-1)*rho_ib_aux_w+(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat+(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF)*au_inv_y_on*(1-rho_ib_aux_w)`\
(B45) `AU_DLN_IB_AGG_L1 = 100*diff(log(AU_IB(-1)))`\
(B46) `AU_DLN_IB_STAR_BAR = AU_Y_GAP*au_hyst_lam*au_kappa_ib_y`\
(B47) `AU_IB_STAR_L = AU_DLN_IB_STAR_BAR+au_g_ib/100+AU_IB_STAR_L(-1)`\
(B48) `AU_DF_G = diff(log(AU_HH_COR+AU_IH+AU_G+AU_IG+AU_X))-au_g_ib/100`\

</div>

## DWELLING (13 equations)

Dwelling investment (`AU_IH`) error-corrects (since row SP.L2, the
ECB-BASE PAC structure) to the composite target its expectation
forecasts: the trend `AU_IH_O` plus the belief component `AU_IH_HAT`,
which reads the sector output gaps and the real rate (the rate gap less
the inflation gap: the user-cost leg of row IHR), less a stock term on
dwelling capital per unit of effective labour (row IHK, `au_ih_k`); the
house price and the new-dwelling relative price are not in the live
target. Short-run legs: the output-gap change (`au_ih_ygap_sr`,
calibrated), population growth and lagged house-price inflation. The
error-correction speed `au_ecm_pac_ih` is set at the optimum of the
host’s PAC-consistent profile with a linear target trend in the fit (row
IHT, 2026-11-22); the first lag `au_ih_pac_L1` is estimated (row SP.L1).
Values are in section 3.

<div class="flushleft">

(B49) `pe_ih_o = h_pac_ih_component1_constant+h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1))+h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1)+h_pac_ih_component1_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1)+AU_YHAT_NM(-1)*h_pac_ih_component1_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_ih_component1_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_ih_component1_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_ih_component1_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_ih_component1_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1+AU_S_GAP(-1)*h_pac_ih_component1_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1+AU_G_GAP(-1)*h_pac_ih_component1_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_ih_component1_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_ih_component1_var_AU_DPCOM_lag_1+AU_PIBAR(-1)*h_pac_ih_component1_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_ih_component1_var_AU_PI_M_lag_1`\
(B50) `pe_ih_hat = h_pac_ih_component2_constant+diff(AU_IH_O(-1))*h_pac_ih_component2_var_AUX_DIFF_10_lag_1+AU_HD_GAP(-1)*h_pac_ih_component2_var_AU_HD_GAP_lag_1+AU_IH_HAT(-1)*h_pac_ih_component2_var_AU_IH_HAT_lag_1+AU_YHAT_NM(-1)*h_pac_ih_component2_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_ih_component2_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1+h_pac_ih_component2_var_AU_PI_GAP_lag_1*((AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)*au_dwei_on+AU_PI_GAP(-1)*(1-au_dwei_on))+AU_U_GAP(-1)*h_pac_ih_component2_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_ih_component2_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1+AU_S_GAP(-1)*h_pac_ih_component2_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1+AU_G_GAP(-1)*h_pac_ih_component2_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_ih_component2_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_ih_component2_var_AU_DPCOM_lag_1+AU_PIBAR(-1)*h_pac_ih_component2_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_ih_component2_var_AU_PI_M_lag_1`\
(B51) `diff(log(AU_IH)) = pe_ih_o+au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+diff(AU_IH_O(-1))*pac_ih_component1_pac_growth_neutrality_correction+pe_ih_hat*au_ih_hat_w+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*(diff(AU_POP_L)-au_g_pop/100)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+res_AU_IH`\
(B52) `AU_IH_O = res_AU_IH_O+au_dwl_tar_const+AU_ELS_L(-1)*au_dwl_scale`\
(B53) `AU_IH_TARGET = AU_IH_O+au_ih_hat_w*AU_IH_HAT-au_ihk_on*au_ih_k*(log(AU_KH(-1))-AU_ELS_L(-1)-X_AU_KHREF)`\
(B54) `AU_IH_HAT = AU_IH_HAT(-1)*au_ih_hat_rho+(AU_QM_GAP(-1)*bc_w_qn_m+AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)+AU_YHAT_NMK_GAP(-1)*bc_w_qn_nmk+AU_YHAT_DW_GAP(-1)*bc_w_qn_dw)*au_ih_hat_y+AU_I_GAP(-1)*au_ih_hat_i+((AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)*au_dwei_on+AU_PI_GAP(-1)*(1-au_dwei_on))*au_ih_hat_pi+res_b_ihhat`\
(B55) `AU_TAU_STAMP_GAP = au_rho_tau_stamp*AU_TAU_STAMP_GAP(-1)+res_AU_TAU_STAMP_GAP`\
(B56) `AU_UC_TREND = au_rho_uc_tr*AU_UC_TREND(-1)+(1-au_rho_uc_tr)*(AU_I_GAP(-1)-((AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)*au_dwei_on+AU_PI_GAP(-1)*(1-au_dwei_on)))/100+res_AU_UC_TREND`\
(B57) `AU_PH_EQ = AU_UC_TREND(-1)*(-au_theta_uc)-AU_TAU_STAMP_GAP(-1)*au_theta_stamp`\
(B58) `AU_DLN_PH = AU_DLN_PH(-1)*au_rho_ph+AU_Y_GAP(-1)*au_alpha_ph_y+(AU_I_GAP(-1)-((AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)*au_dwei_on+AU_PI_GAP(-1)*(1-au_dwei_on)))/100*au_alpha_ph_r-au_lambda_ph*(AU_PH_GAP(-1)-AU_PH_EQ(-1))+AU_HD_GAP(-1)*au_alpha_ph_hd+res_AU_DLN_PH`\
(B59) `AU_PH_GAP = AU_DLN_PH+AU_PH_GAP(-1)`\
(B60) `AU_PI_Q_DW = diff(AU_PQ_NM_CYC)+au_rho_pdw*(AU_PI_Q_DW(-1)-diff(AU_PQ_NM_CYC(-1)))+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW`\
(B61) `AU_P_QDW_LEVEL = AU_PI_Q_DW+AU_P_QDW_LEVEL(-1)`\

</div>

## MINING (31 equations)

Mining investment (`AU_IB_M`) is the host whose whole target is of kind
`dl` (since row DB1.4 the stationary gap components of consumption,
employment, business investment and prices are `dl` too, §1.-754): its
level target `AU_IB_M_O` is a constant plus the commodity cash-flow term
(the world commodity price level times the non-rent share) plus
effective labour, and its single expectation forecasts the target’s
future changes; a short-run leg reads commodity-price growth.

<div class="flushleft">

(B62) `pac_expectation_pac_mining = h_pac_mining_constant+h_pac_mining_var_AU_IB_M_O_lag_1*au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1)+au_ga_on*au_ga_theta*AU_ABS_L(-1)-au_em_on*AU_SEI_L(-1)/100+au_pd_on*au_pd_theta*AU_PDS(-1)-au_wd_on*au_wd_theta*AU_FEERW_L(-1)+au_pcib_theta*AU_PCIB_L(-1))+h_pac_mining_var_AU_PCOM_GAP_lag_1*AU_PCOM_GAP(-1)+h_pac_mining_var_AU_PCOM_BAR_lag_1*AU_PCOM_BAR(-1)+AU_DPCOM(-1)*h_pac_mining_var_AU_DPCOM_lag_1+AU_S_GAP(-1)*h_pac_mining_var_AU_S_GAP_lag_1`\
(B63) `diff(log(AU_IB_M)) = pac_expectation_pac_mining+au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+diff(AU_ELS_L(-1))*pac_mining_pac_growth_neutrality_correction+au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)+au_ib_m_kgap*AU_KM_TGAP(-1)+res_AU_IB_M`\
(B64) `AU_IB_M_O = res_AU_IB_M_O+au_mining_tar_const+au_ibm_cf_load*AU_CF_IBM_GAP+AU_ELS_L*au_ibm_leff`\
(B65) `AU_CF_IBM_GAP = (1-au_s_rent_m)*AU_PCOM_AUD_L`\
(B66) `AU_KM_L = au_g_km/100+AU_DLN_KM+AU_KM_L(-1)`\
(B67) `AU_KM_TGAP = AU_IB_M_O-AU_KM_L-au_km_tgap_c`\
(B68) `AU_YHAT_US = AU_YHAT_US(-1)*au_lambda_q_us+res_AU_YHAT_US`\
(B69) `AU_PCOM_L = AU_PCOM_L(-1)+AU_DPCOM-au_lambda_pcom*(AU_PCOM_L(-1)-AU_PCOM_BAR(-1))+res_AU_PCOM_STEP`\
(B70) `AU_PCOM_BAR = AU_PCOM_BAR(-1)+res_AU_PCOM_BAR`\
(B71) `AU_DPCOM = AU_DPCOM(-1)*au_rho_pcom+AU_YHAT_US*au_b_us_pcom/100+AU_CN_GAP(-1)*au_b_cn_pcom/100+res_AU_PCOM`\
(B72) `AU_CN_GAP = AU_CN_GAP(-1)*au_rho_cn+res_AU_CN`\
(B73) `AU_DLN_KM = (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1)+(au_g_km/100+au_delta_k_m)*(diff(log(AU_IB_M))-au_g_km/100)+res_AU_DLN_KM`\
(B74) `AU_DLN_KM_L1 = AU_DLN_KM(-1)`\
(B75) `AU_DLN_KM_L2 = AU_DLN_KM_L1(-1)`\
(B76) `AU_DLN_KM_L3 = AU_DLN_KM_L2(-1)`\
(B77) `AU_DLN_KM_L4 = AU_DLN_KM_L3(-1)`\
(B78) `AU_DLN_KM_L5 = AU_DLN_KM_L4(-1)`\
(B79) `AU_DLN_KM_L6 = AU_DLN_KM_L5(-1)`\
(B80) `AU_DLN_KM_L7 = AU_DLN_KM_L6(-1)`\
(B81) `AU_DLN_KM_L8 = AU_DLN_KM_L7(-1)`\
(B82) `AU_DLN_KM_L9 = AU_DLN_KM_L8(-1)`\
(B83) `AU_DLN_KM_L10 = AU_DLN_KM_L9(-1)`\
(B84) `AU_DLN_KM_L11 = AU_DLN_KM_L10(-1)`\
(B85) `AU_DLN_KM_L12 = AU_DLN_KM_L11(-1)`\
(B86) `AU_DLN_KM_L13 = AU_DLN_KM_L12(-1)`\
(B87) `AU_DLN_KM_L14 = AU_DLN_KM_L13(-1)`\
(B88) `AU_DLN_KM_L15 = AU_DLN_KM_L14(-1)`\
(B89) `AU_QNM_CYC = AU_QNM_CYC(-1)+au_kappa_qk_m*(AU_DLN_KM_L3(-1)*au_w_ttb4+AU_DLN_KM_L4(-1)*au_w_ttb5+AU_DLN_KM_L5(-1)*au_w_ttb6+AU_DLN_KM_L6(-1)*au_w_ttb7+AU_DLN_KM_L7(-1)*au_w_ttb8+AU_DLN_KM_L8(-1)*au_w_ttb9+AU_DLN_KM_L9(-1)*au_w_ttb10+AU_DLN_KM_L10(-1)*au_w_ttb11+AU_DLN_KM_L11(-1)*au_w_ttb12+AU_DLN_KM_L12(-1)*au_w_ttb13+AU_DLN_KM_L13(-1)*au_w_ttb14+AU_DLN_KM_L14(-1)*au_w_ttb15+au_w_ttb16*AU_DLN_KM_L15(-1))`\
(B90) `AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L`\
(B91) `AU_P_FUEL_USD_L = AU_P_FUEL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_fp+res_AU_P_FUEL_USD_L`\
(B92) `AU_PCM_F_L = AU_PCM_F_L(-1)+au_beta_pcmf_us*(AU_PIBAR_US(-1)-au_piss_us)+100*au_beta_pcmf_com*(AU_PCOM_L(-1)-AU_PCOM_L(-2))+res_AU_PCM_F_L`\

</div>

## EMPLOYMENT (10 equations)

Firms choose total hours: market total hours (`AU_L_MKT`, market heads x
hours per worker) error-corrects to `AU_L_O` (trend market hours) plus
the belief hat `AU_L_HAT` (an AR state on the lagged output gap, the
real wage level and trend population growth; its expectation forecasts
the hat’s changes); three momentum lags and short-run legs on the
non-mining demand gap and the change of the output gap, with the speeds
carried from the earlier heads host (row SP.C, disclosure 35). Hours per
worker (`AU_H_GAP`) follow the output gap and market heads (`AU_N_MKT`)
are the residual, total hours divided by trend hours and hours per
worker. Public and other employment follow their outputs; total
employment, participation and the unemployment identity
`AU_U = AU_UBAR_EFF + AU_U_GAP` give unemployment.

<div class="flushleft">

(B93) `pe_l_o = h_pac_l_component1_constant+h_pac_l_component1_var_AUX_DIFF_10_lag_1*diff(AU_L_O(-1))+h_pac_l_component1_var_AU_L_HAT_lag_1*AU_L_HAT(-1)+h_pac_l_component1_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1)+AU_YHAT_NM(-1)*h_pac_l_component1_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_l_component1_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_l_component1_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_l_component1_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_l_component1_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_l_component1_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_l_component1_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_l_component1_var_AU_YHAT_DW_GAP_lag_1+AU_S_GAP(-1)*h_pac_l_component1_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_l_component1_var_AU_S_GAP_LAG_lag_1+AU_G_GAP(-1)*h_pac_l_component1_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_l_component1_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_l_component1_var_AU_DPCOM_lag_1+AU_PIBAR(-1)*h_pac_l_component1_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_l_component1_var_AU_PI_M_lag_1`\
(B94) `pe_l_hat = h_pac_l_component2_constant+diff(AU_L_O(-1))*h_pac_l_component2_var_AUX_DIFF_10_lag_1+AU_L_HAT(-1)*h_pac_l_component2_var_AU_L_HAT_lag_1+AU_DPOP_BAR(-1)*h_pac_l_component2_var_AU_DPOP_BAR_lag_1+(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))*h_pac_l_component2_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_l_component2_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_l_component2_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_l_component2_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_l_component2_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_l_component2_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_l_component2_var_AU_YHAT_DW_GAP_lag_1+AU_S_GAP(-1)*h_pac_l_component2_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_l_component2_var_AU_S_GAP_LAG_lag_1+AU_G_GAP(-1)*h_pac_l_component2_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_l_component2_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_l_component2_var_AU_DPCOM_lag_1+AU_PIBAR(-1)*h_pac_l_component2_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_l_component2_var_AU_PI_M_lag_1`\
(B95) `diff(log(AU_L_MKT)) = pe_l_o+au_ecm_pac_l*(AU_L_TARGET(-1)-log(AU_L_MKT(-1)))+diff(log(AU_L_MKT(-1)))*au_l_pac_L1+AU_DLN_L2*au_l_pac_L2+AU_DLN_L2(-1)*au_l_pac_L3+diff(AU_L_O(-1))*pac_l_component1_pac_growth_neutrality_correction+pe_l_hat*au_l_hat_w+au_l_ygap_sr*AU_YHAT_NM_DEM+au_l_dy*diff(AU_YHAT_NM_DEM)+res_AU_L_MKT`\
(B96) `AU_L_O = res_AU_L_O+au_hrs_tar_const+au_hrs_scale*AU_LSTAR_MKT_L(-1)`\
(B97) `AU_L_TARGET = AU_L_O+au_l_hat_w*AU_L_HAT`\
(B98) `AU_DLN_L1 = diff(log(AU_L_MKT(-1)))`\
(B99) `AU_DLN_L2 = AU_DLN_L1(-1)`\
(B100) `AU_DLN_L3 = AU_DLN_L2(-1)`\
(B101) `AU_L_HAT = AU_L_HAT(-1)*au_l_hat_rho+au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-AU_YHAT_NM_DEM(-1)*au_l_hat_rho)/au_w_qn_nm+au_n_rw*AU_RW_L(-1))+AU_DPOP_BAR(-1)*au_l_hat_pop+res_b_lhat`\
(B102) `AU_DPOP_BAR = AU_DPOP_BAR(-1)*au_l_dpop_rho+res_b_dpopbar`\

</div>

## WAGES (4 equations)

The nominal wage (`AU_W`) grows with the inflation anchor, trend
productivity and the wage-inflation gap, error-corrects on the real-wage
level (`AU_RW_L`) and reads unemployment through the wage Phillips term
`AU_PV_U`; a mining spill-over leg.

<div class="flushleft">

(B103) `diff(log(AU_W)) = au_w_pac_L1*diff(log(AU_W(-1)))+(au_pi_ss+AU_PITAR_DEV)*au_w_anchor/100+diff(log(AU_PQ(-1)))*au_w_index+diff(AU_PROD_LAB)*au_w_prod_sr-au_w_kappa*AU_PV_U/100-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W`\
(B104) `AU_RW_L = AU_PQ_O-log(AU_PQ_NM)`\
(B105) `AU_W_O = res_AU_W_O+au_wage_tar_const+log(AU_PQ_NM(-1))*au_w_hom+au_w_prod_tr*AU_PROD_LAB(-1)`\
(B106) `AU_PV_U = AU_U_GAP(-1)*0.02000000000000002/100`\

</div>

## PRICES (68 equations)

The non-mining value-added price (`AU_PQ_NM`) error-corrects to
`AU_PQ_O` — the price level net of its cyclical de-trending relative to
the inflation-target path (`AU_PQ_NM_CYC`) — plus the belief hat
`AU_PQ_HAT` (expectation of its changes, `kind dl`, row DB1.4);
short-run legs read the wage-inflation gap (unit labour cost), the
relative-price gap, the non-mining demand gap (the calibrated leg,
disclosure 3) and the user-cost change. The CPI and the other deflators
are built downstream of the VA deflator with import-price and
energy/food/rent legs.

<div class="flushleft">

(B107) `pe_pq_o = h_pac_pq_component1_constant+h_pac_pq_component1_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1))+h_pac_pq_component1_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1)+h_pac_pq_component1_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1)+AU_YHAT_NM(-1)*h_pac_pq_component1_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_pq_component1_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_pq_component1_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_pq_component1_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_pq_component1_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1+AU_G_GAP(-1)*h_pac_pq_component1_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_pq_component1_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_pq_component1_var_AU_DPCOM_lag_1+AU_S_GAP(-1)*h_pac_pq_component1_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1+AU_PIBAR(-1)*h_pac_pq_component1_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_pq_component1_var_AU_PI_M_lag_1+h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1*AU_TAU_GST_GAP(-1)`\
(B108) `pe_pq_hat = h_pac_pq_component2_constant+diff(AU_PQ_O(-1))*h_pac_pq_component2_var_AUX_DIFF_10_lag_1+AU_PIW_GAP(-1)*h_pac_pq_component2_var_AU_PIW_GAP_lag_1+AU_PQ_HAT(-1)*h_pac_pq_component2_var_AU_PQ_HAT_lag_1+AU_YHAT_NM(-1)*h_pac_pq_component2_var_AU_YHAT_NM_lag_1+AU_I_GAP(-1)*h_pac_pq_component2_var_AU_I_GAP_lag_1+AU_I_GAP_LAG(-1)*h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1+AU_PI_GAP(-1)*h_pac_pq_component2_var_AU_PI_GAP_lag_1+AU_U_GAP(-1)*h_pac_pq_component2_var_AU_U_GAP_lag_1+AU_QM_GAP(-1)*h_pac_pq_component2_var_AU_QM_GAP_lag_1+AU_YHAT_NMK_GAP(-1)*h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1+AU_YHAT_DW_GAP(-1)*h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1+AU_G_GAP(-1)*h_pac_pq_component2_var_AU_G_GAP_lag_1+AU_YHAT_US(-1)*h_pac_pq_component2_var_AU_YHAT_US_lag_1+AU_DPCOM(-1)*h_pac_pq_component2_var_AU_DPCOM_lag_1+AU_S_GAP(-1)*h_pac_pq_component2_var_AU_S_GAP_lag_1+AU_S_GAP_LAG(-1)*h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1+AU_PIBAR(-1)*h_pac_pq_component2_var_AU_PIBAR_lag_1+AU_PI_M(-1)*h_pac_pq_component2_var_AU_PI_M_lag_1+AU_TAU_GST_GAP(-1)*h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1`\
(B109) `diff(log(AU_PQ_NM)) = pe_pq_o+au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ_NM(-1)))+au_pq_pac_L1*diff(log(AU_PQ_NM(-1)))+diff(AU_PQ_O(-1))*pac_pq_component1_pac_growth_neutrality_correction+pe_pq_hat*au_pq_hat_tw+AU_PIW_GAP*au_pq_ulc_sr/100+AU_PITAR_DEV*au_pq_pitar/100+au_pq_rer*AU_RER_PQ_EQ(-1)+AU_YHAT_NM_DEM*au_pq_ygap_sr+au_pq_uck_sr*diff(AU_RKB_GAP)+res_AU_PQ_NM`\
(B110) `AU_PQ_O = res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1)`\
(B111) `AU_PQ_TARGET = AU_PQ_O+au_pq_hat_tw*AU_PQ_HAT`\
(B112) `AU_PQ_HAT = AU_PQ_HAT(-1)*au_pq_hat_rho+AU_YHAT_NM(-1)*au_pq_hat_y+AU_I_GAP(-1)*au_pq_hat_i+AU_PI_GAP(-1)*au_pq_hat_pi+AU_U_GAP(-1)/100*au_pq_hat_u+AU_PIW_GAP(-1)*au_pq_hat_w+AU_TAU_GST_GAP(-1)*au_pq_hat_gst+res_b_pqhat`\
(B113) `AU_PIQ_PHIL_REP = au_lambda_yed*AU_PIQ_PHIL_REP(-1)+AU_PIBAR*(1-au_lambda_yed)+AU_Y_GAP(-1)*au_theta_yed+AU_PIW_GAP(-1)*au_gamma_yed_w`\
(B114) `AU_PI_IB = au_rho_pib*AU_PI_IB(-1)+AU_PI_M*au_beta_pib_m+100*diff(log(AU_PQ_NM))*au_alpha_pib+(AU_PITAR_DEV+au_piss_au)*(1-au_rho_pib-au_alpha_pib-au_beta_pib_m)+au_b_ecm_pib*(AU_P_IB_STAR_L(-1)-AU_P_STAR_L(-1)*au_pib_wq-AU_P_IB_L(-1))+res_AU_PI_IB`\
(B115) `AU_P_IB_L = AU_PI_IB+AU_PITAR_DEV+au_piss_au+AU_P_IB_L(-1)-AU_PIBAR`\
(B116) `AU_PI_IH = au_rho_pih*AU_PI_IH(-1)+100*diff(log(AU_PQ_NM))*au_alpha_pih+AU_PI_M*au_beta_pih_m+(AU_PITAR_DEV+au_piss_au)*(1-au_rho_pih-au_alpha_pih-au_beta_pih_m)+au_b_ecm_pih*(AU_P_IH_STAR_L(-1)-AU_P_STAR_L(-1)*au_pih_wq-AU_P_IH_L(-1))+res_AU_PI_IH`\
(B117) `AU_P_IH_L = AU_PI_IH+AU_PITAR_DEV+au_piss_au+AU_P_IH_L(-1)-AU_PIBAR`\
(B118) `AU_P_IH_STAR_L = AU_P_QNM_L*au_pih_wq+(1-au_pih_wq)*AU_P_M_L`\
(B119) `AU_P_C_L = AU_P_C_L(-1)+AU_PITAR_DEV+au_piss_au+AU_PI_C-AU_PIBAR`\
(B120) `AU_PI_XRES = au_pxr_rho*AU_PI_XRES(-1)+au_pxr_b0*(AU_P_BULK_XD_L-AU_P_BULK_XD_L(-1))+au_pxr_b1*(AU_P_BULK_XD_L(-1)-AU_P_BULK_XD_L(-2))+(AU_PITAR_DEV+au_piss_au)*(1-au_pxr_rho-au_pxr_b0-au_pxr_b1)+au_pxr_ecm*(AU_P_XRES_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XRES_L(-1))+res_AU_PI_XRES`\
(B121) `AU_P_XRES_L = AU_PI_XRES+AU_PITAR_DEV+au_piss_au+AU_P_XRES_L(-1)-AU_PIBAR`\
(B122) `AU_P_XRES_STAR_L = AU_P_QNM_L+au_pxr_wb*(AU_P_BULK_XD_L-AU_P_QNM_L)`\
(B123) `AU_PI_XAG = au_pxa_rho*AU_PI_XAG(-1)+au_pxa_f0*(AU_P_FARM_XD_L-AU_P_FARM_XD_L(-1))+au_pxa_c0*(AU_P_PCM_XD_L-AU_P_PCM_XD_L(-1))+au_pxa_c1*(AU_P_PCM_XD_L(-1)-AU_P_PCM_XD_L(-2))+(AU_PITAR_DEV+au_piss_au)*(1-au_pxa_rho-au_pxa_f0-au_pxa_c0-au_pxa_c1)+au_pxa_ecm*(AU_P_XAG_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XAG_L(-1))+res_AU_PI_XAG`\
(B124) `AU_P_XAG_L = AU_PI_XAG+AU_PITAR_DEV+au_piss_au+AU_P_XAG_L(-1)-AU_PIBAR`\
(B125) `AU_P_XAG_STAR_L = AU_P_QNM_L+au_pxa_wf*(AU_P_FARM_XD_L-AU_P_QNM_L)+au_pxa_wc*(AU_P_PCM_XD_L-AU_P_QNM_L)`\
(B126) `AU_PI_XNR = au_pxn_rho*AU_PI_XNR(-1)+(AU_P_PCM_XD_L-AU_P_PCM_XD_L(-1))*au_pxn_c0+au_pxn_m0*(AU_P_COM_XD_L-AU_P_COM_XD_L(-1))+(AU_P_FARM_XD_L-AU_P_FARM_XD_L(-1))*au_pxn_f0+(AU_PITAR_DEV+au_piss_au)*(1-au_pxn_rho-au_pxn_c0-au_pxn_m0-au_pxn_f0)+au_pxn_ecm*(AU_P_XNR_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XNR_L(-1))+res_AU_PI_XNR`\
(B127) `AU_P_XNR_L = AU_PI_XNR+AU_PITAR_DEV+au_piss_au+AU_P_XNR_L(-1)-AU_PIBAR`\
(B128) `AU_P_XNR_STAR_L = AU_P_QNM_L+(AU_P_PCM_XD_L-AU_P_QNM_L)*au_pxn_wc+au_pxn_wm*(AU_P_COM_XD_L-AU_P_QNM_L)+(AU_P_FARM_XD_L-AU_P_QNM_L)*au_pxn_wf`\
(B129) `AU_P_BULK_XD_L = AU_S_BAR+AU_S_GAP+AU_P_QNM_L+au_xd_lvl+100*(AU_PCOM_L+AU_PBULK_W+AU_XUSD_W)`\
(B130) `AU_P_COM_XD_L = au_xd_lvl+AU_S_GAP+AU_S_BAR+AU_P_QNM_L+100*(AU_PCOM_L+AU_XUSD_W)`\
(B131) `AU_P_FARM_XD_L = au_xd_lvl+AU_S_GAP+AU_S_BAR+AU_P_QNM_L+AU_P_FARM_USD_L+100*AU_XUSD_W`\
(B132) `AU_P_PCM_XD_L = AU_P_QNM_L+AU_PCM_AUD_L-AU_PQ_NM_CYC`\
(B133) `AU_P_M_L = AU_PI_M+AU_P_M_L(-1)+AU_PITAR_DEV+au_piss_au-AU_PIBAR`\
(B134) `AU_P_STAR_L = AU_P_STAR_L(-1)+AU_PIBAR-au_piss_au-AU_PITAR_DEV`\
(B135) `AU_MN_L = log(AU_M)+AU_P_M_L/100`\
(B136) `AU_IBN_L = log(AU_IB)+AU_P_IB_L/100`\
(B137) `AU_XN_L = log(AU_X)+AU_P_X_L/100`\
(B138) `AU_CN_L = log(AU_HH_COR)+AU_P_C_L/100`\
(B139) `AU_IHN_L = log(AU_IH)+AU_P_IH_L/100`\
(B140) `AU_PI_AU_TRAD = AU_PI_M*au_delta_trad_pm+AU_PIBAR*(1-au_delta_trad_pm)+au_delta_trad_pcom*(AU_E_L+100*AU_DPCOM-AU_E_L(-1))+AU_S_GAP*au_delta_trad_s`\
(B141) `AU_PI_AU_NONTRAD = (AU_PI_AU-AU_PI_AU_TRAD*au_cpi_trad_w)/(1-au_cpi_trad_w)`\
(B142) `AU_PI_W_NMK = au_rho_wnmk*AU_PI_W_NMK(-1)+100*diff(log(AU_W))*(1-au_rho_wnmk)+res_AU_PI_W_NMK`\
(B143) `AU_PI_G = au_rho_pg*AU_PI_G(-1)+au_alpha_pg*(AU_PI_W_NMK-au_prod_pub-100*diff(AU_PROD_LAB)*au_pg_eff_on)+100*diff(log(AU_PQ_NM))*(1-au_rho_pg-au_alpha_pg)+res_AU_PI_G`\
(B144) `AU_P_QG_L = AU_PI_G+AU_PITAR_DEV+au_piss_au+AU_P_QG_L(-1)-AU_PIBAR`\
(B145) `AU_GN_L = log(AU_G)+AU_P_QG_L/100`\
(B146) `AU_PI_W_M = au_rho_wm*AU_PI_W_M(-1)+100*diff(log(AU_W))*(1-au_rho_wm)+100*au_theta_wm*(diff(log(AU_IB_M))-AU_DLN_KM)+res_AU_PI_W_M`\
(B147) `diff(log(AU_PQ)) = AU_PI_AU/100+res_AU_PQ_C`\
(B148) `AU_PQ_NM_CYC = AU_PQ_NM_CYC(-1)+100*diff(log(AU_PQ_NM))-au_piss_au-AU_PITAR_DEV`\
(B149) `AU_P_QNM_L = AU_P_QNM_L(-1)+100*diff(log(AU_PQ_NM))`\
(B150) `AU_P_IB_STAR_L = AU_P_QNM_L*au_pib_wq+AU_P_M_L*(1-au_pib_wq)`\
(B151) `AU_E_L = AU_PQ_NM_CYC+AU_S_BAR+AU_S_GAP+AU_E_L(-1)+res_AU_E_L-AU_S_GAP(-1)-AU_S_BAR(-1)-AU_PQ_NM_CYC(-1)-(AU_PCM_F_L-AU_PCM_F_L(-1))`\
(B152) `AU_PCM_AUD_L = AU_PCM_F_L+AU_E_L`\
(B153) `AU_P_FUEL_AUD_L = AU_P_FUEL_USD_L+AU_S_GAP+AU_S_BAR+AU_PQ_NM_CYC+100*AU_XUSD_W+au_m9b_lvl`\
(B154) `AU_P_M_NE_STAR_L = AU_P_QNM_L+(AU_PCM_AUD_L-AU_PQ_NM_CYC)*(1-au_pmne_w)`\
(B155) `AU_PI_M_NE = au_pmne_rho*AU_PI_M_NE(-1)+100*diff(log(AU_PQ_NM))*au_pmne_alpha+(AU_PITAR_DEV+au_piss_au)*(1-au_pmne_rho-au_pmne_alpha)+au_pmne_sr*(AU_PCM_AUD_L-AU_PCM_AUD_L(-1))+au_pmne_ecm*(AU_P_M_NE_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_M_NE_L(-1))+res_AU_PI_M_NE`\
(B156) `AU_P_M_NE_L = AU_PI_M_NE+AU_PITAR_DEV+au_piss_au+AU_P_M_NE_L(-1)-AU_PIBAR`\
(B157) `AU_P_M_E_STAR_L = AU_P_QNM_L+au_pme_w*(AU_P_FUEL_AUD_L-AU_PQ_NM_CYC)`\
(B158) `AU_PI_M_E = AU_PITAR_DEV+au_piss_au+AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+res_AU_PI_M_E`\
(B159) `AU_P_M_E_L = AU_PI_M_E+AU_PITAR_DEV+au_piss_au+AU_P_M_E_L(-1)-AU_PIBAR`\
(B160) `AU_PI_Q_M = au_pqm_rho*AU_PI_Q_M(-1)+au_pqm_alpha0*(AU_S_BAR+AU_S_GAP+100*(AU_PCOM_L-AU_PCOM_L(-1))+AU_PQ_NM_CYC-(AU_S_GAP(-1)+AU_S_BAR(-1))+100*(AU_XUSD_W-AU_XUSD_W(-1))-AU_PQ_NM_CYC(-1))+au_pqm_alpha1*(AU_S_BAR(-1)+AU_S_GAP(-1)+AU_PQ_NM_CYC(-1)+100*(AU_PCOM_L(-1)-AU_PCOM_L(-2))-(AU_S_BAR(-2)+AU_S_GAP(-2))+100*(AU_XUSD_W(-1)-AU_XUSD_W(-2))-AU_PQ_NM_CYC(-2))-(AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1))*(au_pqm_alpha1+au_pqm_rho+au_pqm_alpha0-1)+100*au_bw_on*(au_pqm_alpha0*(AU_PBW_DEV-AU_PBW_DEV(-1))+au_pqm_alpha1*(AU_PBW_DEV(-1)-AU_PBW_DEV(-2)))+res_AU_PI_Q_M`\
(B161) `AU_P_QM_L = AU_PI_Q_M+AU_P_QM_L(-1)`\
(B162) `AU_P_OIL_AUD_L = AU_P_OIL_USD_L+AU_S_GAP+AU_S_BAR+100*AU_XUSD_W+AU_PQ_NM_CYC+au_m9b_lvl`\
(B163) `AU_P_EN_STAR_L = AU_P_QNM_L*(1-au_en_omega)+AU_P_M_E_L*au_en_omega`\
(B164) `AU_PI_AU_EN = AU_PIBAR+au_en_rho*(AU_PI_AU_EN(-1)-AU_PIBAR)+(1-au_en_rho)*(AU_P_EN_STAR_L-AU_P_EN_STAR_L(-1)+au_en_omega*(AU_P_STAR_L-AU_P_STAR_L(-1))-AU_PIBAR)+au_en_ecm*(AU_P_EN_STAR_L(-1)-AU_P_STAR_L(-1)*(1-au_en_omega)-AU_P_EN_L(-1))+res_AU_PI_AU_EN`\
(B165) `AU_P_EN_L = AU_PI_AU_EN+AU_PITAR_DEV+au_piss_au+AU_P_EN_L(-1)-AU_PIBAR`\
(B166) `AU_P_FOOD_STAR_L = AU_P_QNM_L+au_food_omega*(AU_P_OIL_AUD_L-AU_PQ_NM_CYC)`\
(B167) `AU_PI_AU_FOOD = AU_PIBAR+au_food_rho*(AU_PI_AU_FOOD(-1)-AU_PIBAR)+(1-au_food_rho)*(AU_P_FOOD_STAR_L-AU_P_FOOD_STAR_L(-1)-AU_PIBAR)+au_food_ecm*(AU_P_FOOD_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_FOOD_L(-1))+res_AU_PI_AU_FOOD`\
(B168) `AU_P_FOOD_L = AU_PI_AU_FOOD+AU_PITAR_DEV+au_piss_au+AU_P_FOOD_L(-1)-AU_PIBAR`\
(B169) `AU_PI_C = au_pc_rho*AU_PI_C(-1)+100*diff(log(AU_PQ_NM))*au_pc_alpha+AU_PI_M*au_pc_sm+(AU_PITAR_DEV+au_piss_au)*(1-au_pc_rho-au_pc_alpha-au_pc_sm)+100*au_gstpt_sr*(diff(AU_TAU_GST_GAP)-au_pc_rho*diff(AU_TAU_GST_GAP(-1)))+au_b_ecm_pc*(AU_P_QNM_L(-1)*(1-au_pc_wn-au_pc_wdw-au_pc_wl)+au_pc_wn*(AU_P_STAR_L(-1)+AU_P_QG_L(-1))+au_pc_wdw*(AU_P_QDW_LEVEL(-1)+AU_PTREND_L(-1))+au_pc_wl*(AU_P_M_L(-1)+AU_P_STAR_L(-1))-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0+100*AU_TAU_GST_GAP(-1)*au_gstpt_lr)+(AU_PI_AU_EN-AU_PIBAR)*au_pc_en+(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food+res_AU_PI_C`\
(B170) `AU_PI_AU_CORE = AU_PI_C-(AU_PI_AU_EN-AU_PIBAR)*au_pc_en-(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food+res_AU_PI_AU_CORE`\
(B171) `AU_PI_AU = AU_PI_AU_FOOD*au_cpi_w_food+AU_PI_AU_EN*au_cpi_w_en+au_cpi_w_rent*AU_PI_AU_RENT+AU_PI_AU_CORE*(1-au_cpi_w_food-au_cpi_w_en-au_cpi_w_rent)`\
(B172) `AU_PI_AU_RENT = AU_PI_Q_DW+AU_PITAR_DEV+au_piss_au+res_AU_PI_AU_RENT`\
(B173) `AU_RER_PQ_GAP = (AU_PCM_AUD_L-AU_PQ_NM_CYC)/100`\
(B174) `AU_RER_PQ_EQ = AU_RER_PQ_GAP-(AU_S_BAR-AU_S_BAR_REF)/100`\

</div>

## EXPORTS (16 equations)

Non-resource exports (`AU_X_NR`) error-correct on their gap to a target
driven by world demand, the real exchange rate and agricultural output;
resource exports are capacity-set from mining capital; the terms of
trade enter through the commodity-price block.

<div class="flushleft">

(B175) `diff(log(AU_X_NR)) = au_g_x/100+au_ecm_pac_x*AU_X_NR_GAP(-1)+au_x_pac_L1*(diff(log(AU_X_NR(-1)))-au_g_x/100)+au_x_do*(diff(AU_X_NR_O)-au_g_x/100)+(AU_YHAT_US*au_x_us/100+AU_S_GAP*au_x_fx/100)/(1-au_w_x_res)+res_AU_X_NR`\
(B176) `AU_X_NR_O = res_AU_X_NR_O+au_exp_tar_const+au_xnr_wdr*AU_WDR_L+AU_RER_PQ_GAP*au_xnr_gamma+au_xnr_tau*AU_XNR_TR`\
(B177) `AU_X_NR_GAP = AU_X_NR_O-log(AU_X_NR)`\
(B178) `diff(log(AU_X_AG)) = diff(AU_X_AG_O(-1))+au_xag_a*(diff(AU_X_AG_O)-diff(AU_X_AG_O(-1)))+au_ecm_xag*AU_X_AG_GAP(-1)+res_AU_X_AG`\
(B179) `AU_X_AG_GAP = AU_X_AG_O-log(AU_X_AG)`\
(B180) `AU_X_AG_O = log(AU_Q_AG)+au_xag_const+res_AU_X_AG_O`\
(B181) `diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1))+au_xres_a*(diff(AU_X_RES_O)-diff(AU_X_RES_O(-1)))+au_ecm_xres*AU_X_RES_GAP(-1)+res_AU_X_RES`\
(B182) `AU_X_RES_GAP = AU_X_RES_O-log(AU_X_RES)`\
(B183) `AU_X_RES_O = log((AU_Q_M-AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c))`\
(B184) `AU_MN_DOM = AU_HH_COR*au_mnio_c+AU_IB*au_mnio_ibx+AU_IH*au_mnio_ih+AU_G*au_mnio_gc+AU_IG*au_mnio_gi+AU_X_NR*au_mnio_xnr+AU_X_AG*au_mnio_xag`\
(B185) `AU_X_O = log(exp(AU_X_RES_O)+exp(AU_X_NR_O)+exp(AU_X_AG_O))`\
(B186) `AU_X_GAP = AU_X_O-log(AU_X)`\
(B187) `AU_BUF_M = AU_Q_M-AU_XR_M*(AU_MN_DOM+AU_X_RES*au_mn_xres_c)`\
(B188) `AU_IB = AU_IB_M+AU_IB_NM+AU_IB_AG*exp(AU_GSC)`\
(B189) `AU_QM_GAP = AU_QM_GAP(-1)*au_rho_qm+(AU_PCOM_L-AU_PCOM_BAR)*au_psi_qm+AU_YHAT_US(-1)*au_psi_qm_wd/100+res_AU_QM_GAP`\
(B190) `AU_XDD = au_xdd_c*(AU_DLN_C-AU_G_QNM/100)+au_xdd_ib*(diff(log(AU_IB))-AU_G_QNM/100)+au_xdd_ih*(diff(log(AU_IH))-AU_G_QNM/100)+au_xdd_g*(diff(log(AU_G))-AU_G_QNM/100)+au_xdd_x*(diff(log(AU_X))-AU_G_QNM/100)`\

</div>

## IMPORTS (7 equations)

Imports (`AU_M`) error-correct to `AU_M_O` (an import-content weighted
demand aggregate with a relative-price term) with the import-adjusted
demand growth as the short-run leg.

<div class="flushleft">

(B191) `diff(log(AU_M)) = au_g_m/100+au_ecm_pac_m*(AU_M_O(-1)-log(AU_M(-1)))+au_m_pac_L1*(diff(log(AU_M(-1)))-au_g_m/100)+diff(AU_IAD_L)-AU_G_IAD+res_AU_M`\
(B192) `AU_M_O = res_AU_M_O+au_imp_tar_const+AU_IAD_L*au_m_abs+AU_RPM_NE_GAP*au_gamma_m_ne_w+AU_RPM_E_GAP*au_gamma_m_e_w+AU_YHAT_NM_DEM(-1)*chi_m_cyc_w`\
(B193) `AU_IAD_L = log(AU_HH_COR)*w_iad_c+w_iad_ibnm*log(AU_IB_NM+AU_IB_AG*exp(AU_GSC))+log(AU_IB_M)*w_iad_ibm+log(AU_IH)*w_iad_ih+log(AU_G)*w_iad_g+log(AU_X_RES)*w_iad_xres+log(AU_X_NR)*w_iad_xnr+log(AU_X_AG)*w_iad_xag+w_iad_ig*log(AU_IG)+res_AU_IAD_L`\
(B194) `AU_IAD_E_L = log(AU_HH_COR)*w_iad_e_c+log(AU_IB_NM+AU_IB_AG*exp(AU_GSC))*w_iad_e_ibnm+log(AU_IB_M)*w_iad_e_ibm+log(AU_IH)*w_iad_e_ih+log(AU_G)*w_iad_e_g+log(AU_X)*w_iad_e_x+log(AU_IG)*w_iad_e_ig+res_AU_IAD_E_L`\
(B195) `AU_RPM_NE_GAP = (AU_P_STAR_L+AU_P_M_NE_L-AU_P_QNM_L)/100`\
(B196) `AU_RPM_E_GAP = (AU_P_STAR_L+AU_P_M_E_L-AU_P_QNM_L)/100`\
(B197) `AU_PI_M = AU_PI_M_NE*au_wm_ne+AU_PI_M_E*au_wm_e`\

</div>

## FISCAL (65 equations)

Government consumption and investment follow targets tied to potential
output; taxes, transfers and the debt rule close the budget; the
stabiliser feedbacks are the ones the comparator can hold fixed.

<div class="flushleft">

(B198) `diff(log(AU_G)) = au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(diff(log(AU_G(-1)))-au_g_g/100)+res_AU_G`\
(B199) `AU_G_O = res_AU_G_O+au_fisc_tar_const+au_g_share*AU_QN_GC_TARGET`\
(B200) `AU_QN_G_TARGET = AU_QN_G_TARGET(-1)+diff(AU_YSTAR_L)+(au_g_g-au_g_y)/100`\
(B201) `diff(log(AU_IG)) = au_g_g/100+au_rho_ig*(diff(log(AU_IG(-1)))-au_g_g/100)+au_b_ig*(AU_QN_G_TARGET(-1)+au_ig_tar_const-log(AU_IG(-1)))+res_AU_IG`\
(B202) `AU_K_G_G = (1-au_delta_k_g-AU_G_QNM/100)*(AU_K_G_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100)+(AU_G_QNM/100+au_delta_k_g)*(diff(log(AU_IG))-AU_G_QNM/100)`\
(B203) `AU_K_G_L = AU_G_QNM/100+AU_K_G_G+AU_K_G_L(-1)`\
(B204) `AU_NMK_TREND = au_rho_nt*AU_NMK_TREND(-1)+res_AU_NMK_TREND`\
(B205) `AU_YSTAR_NMK_G = AU_NMK_TREND+au_g_y/100+AU_K_G_G(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(diff(AU_YSTAR_L(-1))-au_g_y/100)+res_AU_YSTAR_NMK_G`\
(B206) `AU_QN_G_L = AU_QN_G_L(-1)+(diff(log(AU_G))-AU_G_QNM/100)*au_w_gc*au_w_nm_g+(diff(log(AU_IG))-AU_G_QNM/100)*au_w_gi*au_n_gi`\
(B207) `AU_QN_GC_TARGET = (au_g_g-au_g_y)/100+AU_QN_GC_TARGET(-1)+AU_YSTAR_NMK_G*au_chi_gnmk+diff(AU_YSTAR_L)*(1-au_chi_gnmk)-au_chi_gnmk*au_gk_on*(AU_YSTAR_NMK_G-diff(AU_YSTAR_L)-X_AU_GKREF)`\
(B208) `AU_I_F_GAP = AU_I10Y_GAP*(1-au_rho_i_asset)+au_rho_i_asset*AU_I_F_GAP(-1)`\
(B209) `AU_I_G_GAP = AU_I10Y_GAP*(1-au_rho_i_asset)+au_rho_i_asset*AU_I_G_GAP(-1)`\
(B210) `AU_I_H_GAP = AU_I10Y_GAP*(1-au_rho_i_asset)+au_rho_i_asset*AU_I_H_GAP(-1)`\
(B211) `AU_I_N_GAP = AU_I10Y_GAP*(1-au_rho_i_asset)+au_rho_i_asset*AU_I_N_GAP(-1)`\
(B212) `AU_TAU_F_GAP = (1-au_rho_stab_1)*AU_TAU_F_GAP(-1)`\
(B213) `AU_TAU_N_GAP = (1-au_rho_stab_1)*AU_TAU_N_GAP(-1)`\
(B214) `AU_TAU_G_GAP = (1-au_rho_stab_1)*AU_TAU_G_GAP(-1)-AU_Y_GAP*au_tauG_ygap+au_rho_stab_2*AU_B_G+au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1)+res_AU_TAU_G`\
(B215) `AU_B_F = (diff(log(AU_IB))-AU_G_QNM/100)*(-au_w_ib)-AU_TAU_F_GAP+AU_I_F_GAP*au_w_F_ss/100`\
(B216) `AU_B_G = (-au_she_gx0)*((AU_G+AU_IG)/AU_YER/au_rs0-1)+AU_Y_GAP*au_alpha_bG_y-AU_TAU_G_GAP+AU_YEN(-1)*(AU_PITAR_DEV+au_tp_ss+au_i_ss+AU_I_G_GAP)/100*(AU_W_G_GAP(-1)+au_w_G_ss)/AU_YEN-au_w_G_ss*(AU_PITAR_DEV+au_i_ss+au_tp_ss)/100*exp((-(au_pi_ss+AU_PITAR_DEV+au_g_y))/100)+AU_TAU_GST_GAP*au_w_c+AU_TAU_PAYG_GAP*au_w_bG_payg+AU_TAU_CIT_GAP*au_w_bG_cit+AU_REV_RES_GAP/100+res_AU_B_G`\
(B217) `AU_B_H = au_w_c*(AU_Y_GAP-(AU_DLN_C-AU_G_QNM/100))-(diff(log(AU_IH))-AU_G_QNM/100)*au_w_ih+AU_I_H_GAP/100*(-(au_w_F_ss+au_w_G_ss+au_w_N_ss))`\
(B218) `AU_B_N = AU_I_N_GAP*au_w_N_ss/100`\
(B219) `AU_W_F_GAP = AU_B_F+au_rho_wealth_smooth*AU_W_F_GAP(-1)`\
(B220) `AU_W_G_GAP = AU_B_G+AU_YEN(-1)*(AU_W_G_GAP(-1)+au_w_G_ss)/AU_YEN-au_w_G_ss*exp((-(au_pi_ss+AU_PITAR_DEV+au_g_y))/100)+res_AU_W_G`\
(B221) `AU_W_H_GAP = AU_B_H+au_rho_wealth_smooth*AU_W_H_GAP(-1)`\
(B222) `AU_W_N_GAP = AU_B_N+au_rho_wealth_smooth*AU_W_N_GAP(-1)`\
(B223) `AU_B_G_RES = AU_REV_RES_GAP/100-AU_TAU_G_RES+AU_YEN(-1)*(AU_PITAR_DEV+au_tp_ss+au_i_ss+AU_I_G_GAP)/100*AU_W_G_RES(-1)/AU_YEN`\
(B224) `AU_W_G_RES = AU_B_G_RES+AU_YEN(-1)*AU_W_G_RES(-1)/AU_YEN`\
(B225) `AU_TAU_G_RES = (1-au_rho_stab_1)*AU_TAU_G_RES(-1)+au_rho_stab_2*AU_B_G_RES+au_rho_stab_1*au_kappa_wG_stab*AU_W_G_RES(-1)`\
(B226) `AU_TR_H_FISC = au_rho_tr*AU_TR_H_FISC(-1)+(1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss`\
(B227) `AU_B_ROW = (-(AU_B_F+AU_B_G+AU_B_H+AU_B_N))`\
(B228) `AU_REV_RES_GAP = 100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0)`\
(B229) `AU_GOV_DEBT_RES = AU_GOV_DEBT_RES(-1)-AU_REV_RES_GAP`\
(B230) `AU_TAU_CIT_GAP = au_rho_tau_CIT*AU_TAU_CIT_GAP(-1)+AU_Y_GAP(-1)*au_cit_ygap+res_fisc_taucit`\
(B231) `AU_CP_GAP = au_rho_cp*AU_CP_GAP(-1)-AU_W_G_GAP(-1)*au_phi_db-au_phi_df*AU_B_G(-1)`\
(B232) `AU_YF_F = AU_I_F_GAP*au_w_F_ss-AU_TAU_F_GAP`\
(B233) `AU_YF_G = AU_I_G_GAP*au_w_G_ss`\
(B234) `AU_YF_H = AU_TAU_F_GAP+AU_TAU_N_GAP+AU_TAU_G_GAP+AU_I_H_GAP*(-(au_w_F_ss+au_w_G_ss+au_w_N_ss))`\
(B235) `AU_YF_N = AU_I_N_GAP*au_w_N_ss-AU_TAU_N_GAP`\
(B236) `AU_I_DEP_GAP = au_rho_idep*AU_I_DEP_GAP(-1)+(1-au_rho_idep)*((AU_I_AU-au_i_ss-AU_PITAR_EFF)*au_omega_dep+AU_I10Y_GAP*(1-au_omega_dep))+res_AU_I_DEP`\
(B237) `AU_DEP_INC_GAP = AU_DEP_INC_GAP(-1)*au_rho_dep_inc+AU_I_DEP_GAP*(1-au_rho_dep_inc)*au_dep2y_ss+res_AU_DEP_INC`\
(B238) `AU_BLR_HAT = au_rho_blr*AU_BLR_HAT(-1)+(1-au_rho_blr)*(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)+res_AU_BLR`\
(B239) `AU_MAPI_HAT = au_rho_mapi*AU_MAPI_HAT(-1)+AU_PH_GAP*(1-au_rho_mapi)+res_AU_MAPI`\
(B240) `AU_MAPU_HAT = au_rho_mapu*AU_MAPU_HAT(-1)+(1-au_rho_mapu)*(diff(log(AU_IH))-au_g_ih/100)+res_AU_MAPU`\
(B241) `AU_DY_BAR_GAP = AU_DY_BAR_GAP(-1)+res_AU_DY_BAR`\
(B242) `AU_TO_GAP = au_rho_to*AU_TO_GAP(-1)+AU_DLN_PH(-1)*au_a_to_ph-AU_TAU_STAMP_GAP(-1)*au_a_to_stamp-AU_I_GAP(-1)*au_a_to_r/100+res_AU_TO`\
(B243) `AU_D2Y_GAP = au_rho_d2y*AU_D2Y_GAP(-1)+AU_TO_GAP(-1)*au_a_d2y_to+res_AU_D2Y`\
(B244) `AU_WT_H_REAL_GAP = AU_WB_L+AU_TAU_PAYG_GAP(-1)*au_alpha_wth_payg+res_AU_WT_H`\
(B245) `AU_TR_H_REAL_GAP = (1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss+AU_TR_H_REAL_GAP(-1)*au_rho_tr+AU_U_GAP(-1)*au_alpha_tr_u/100+AU_TAU_PAYG_GAP(-1)*au_alpha_tr_payg+res_AU_TR_H`\
(B246) `AU_PROP_H_REAL_GAP = AU_NSUP_L+log(AU_PROP_HR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L-au_prop_launch+res_AU_PROP_H`\
(B247) `AU_S_H_GAP = AU_WT_H_REAL_GAP*au_w_sav_l+AU_TR_H_REAL_GAP*au_w_sav_t+AU_PROP_H_REAL_GAP*au_w_sav_p+AU_TAU_PAYG_GAP*(au_w_sav_t+au_w_sav_l+au_w_sav_p)*au_dis_tax-au_c_share_sav*(log(AU_HH_COR)-AU_HH_OCOR_L)+au_dwi_on*au_w_sav_d*(AU_DWH_REAL-X_AU_DWHREF)`\
(B248) `AU_YH_INC_AGG = log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)+au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_t+au_w_sav_l+au_w_sav_p))`\
(B249) `AU_YH_DIS_REP = log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_t+au_w_sav_l+au_w_sav_p))+AU_TAU_PAYG_GAP*au_dis_tax+au_dwi_on*au_w_sav_d/(au_w_sav_t+au_w_sav_l+au_w_sav_p+au_w_sav_d)*(AU_DWH_REAL-X_AU_DWHREF-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_t+au_w_sav_l+au_w_sav_p))+AU_TAU_PAYG_GAP*au_dis_tax-X_AU_YHDREF))+au_hh_np*(AU_HH_YNP-X_AU_HHYREF-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_t+au_w_sav_l+au_w_sav_p))+AU_TAU_PAYG_GAP*au_dis_tax+au_dwi_on*au_w_sav_d/(au_w_sav_t+au_w_sav_l+au_w_sav_p+au_w_sav_d)*(AU_DWH_REAL-X_AU_DWHREF-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_t+au_w_sav_l+au_w_sav_p))+AU_TAU_PAYG_GAP*au_dis_tax-X_AU_YHDREF))-X_AU_HHDREF))`\
(B250) `AU_DSR_GAP = AU_DSR_GAP(-1)*au_rho_dsr+(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)*(1-au_rho_dsr)*au_d2y_ss+AU_D2Y_GAP*au_kappa_dsr_d2y+res_AU_DSR`\
(B251) `AU_FWSTOCK_GAP = (1-au_theta_fw)*AU_FWSTOCK_GAP(-1)+au_s_fw*AU_S_H_GAP(-1)+AU_Y_GAP(-1)*au_alpha_fw_y+AU_I_GAP(-1)/100*au_alpha_fw_i+au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))+res_AU_FW`\
(B252) `AU_WEALTH_GAP = AU_WEALTH_GAP(-1)*au_rho_wlth+(1-au_rho_wlth)*(AU_PH_GAP(-1)*au_kappa_ph+au_kappa_ihq*(log(AU_IH(-1))-AU_IH_O(-1))-au_kappa_nwy*au_cty_on*(AU_YH_DIS_REP(-1)-X_AU_YHREF(-1)+(AU_P_C_L(-2)+AU_P_STAR_L(-2)+AU_PADJ_C(-2)-AU_P_QNM_L(-2))/100-X_AU_PCREF(-1))-AU_D2Y_GAP(-1)*au_kappa_debt+AU_FWSTOCK_GAP(-1)*au_kappa_fw)+res_AU_WEALTH`\
(B253) `AU_POT_TREND = au_g_y/100+AU_POT_TREND(-1)`\
(B254) `AU_NMK_RESID = AU_NMK_TREND+AU_NMK_RESID(-1)+res_AU_NMK_RESID`\
(B255) `AU_DLN_G_REP = 100*diff(log(AU_G))`\
(B256) `AU_G_DEM_GAP = AU_G_DEM_GAP(-1)+100*(diff(log(AU_G))-au_g_g/100)`\
(B257) `AU_EPS_NMK = AU_YHAT_NMK_GAP-AU_YHAT_NMK_GAP(-1)*au_rho_nmk-AU_YHAT_US*au_beta_nmk_xed/100-AU_YHAT_NM_DEM(-1)*au_beta_nmk_c`\
(B258) `AU_QN_NMK_L = AU_NMK_RESID+AU_K_G_L(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(au_g_y/100+AU_YSTAR_L(-1))+au_g_y*au_kappa_qk_g/100`\
(B259) `AU_YHAT_NMK_DEM = au_yhat_nmkdem_const+AU_Q_NMK_DEM_L-AU_QN_NMK_L*au_w_qn_nmk`\
(B260) `AU_Q_NMK_L = AU_QN_NMK_L+AU_YHAT_NMK_DEM/au_w_qn_nmk`\
(B261) `AU_DLN_Q_NMK = AU_Q_NMK_L-AU_Q_NMK_L(-1)`\
(B262) `AU_GSC = au_gsc_on*(AU_EFF_L+AU_LSUP_L-X_AU_GSCREF)`\

</div>

## FINANCIAL (34 equations)

The policy rate follows a partial-adjustment rule on the lagged
inflation gap and unemployment gap (disclosure 33); the 10-year rate
adds a term premium; the exchange rate gap follows a UIP-type law with
the FEER anchor `AU_S_BAR`, the commodity-price and inflation terms; the
belief partners of the rate and exchange-rate residuals are fired with
them.

<div class="flushleft">

(B263) `AU_I_GAP = AU_I_GAP(-1)*au_taylor_rho+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+AU_U_GAP(-1)*au_taylor_u_r+res_AU_I_GAP`\
(B264) `AU_I10Y_GAP = AU_PV_I+AU_TP_GAP+res_AU_I10Y`\
(B265) `AU_S_GAP = (1-au_frb_on)*(AU_S_GAP(-1)*au_s_rho+AU_S_GAP(-1)*au_s_mom-AU_S_GAP_LAG(-1)*au_s_mom+AU_S_BAR(-1)*au_s_mom-au_s_mom*AU_S_BAR(-2)-100*au_s_uip*AU_PV_I_UIP-(AU_PCOM_L-AU_PCOM_BAR)*au_s_tot+AU_PI_GAP*au_s_pi-au_s_pi*AU_PI_US_GAP-100*au_s_nfa*AU_NFA_GDP(-1)+100*au_s_nfa*AU_NFA_BAR(-1)-100*au_ru_on*(AU_RUX-X_AU_RUREF))+au_frb_on*(AU_S_GAP(-1)*au_fr_rho-(1-au_fr_rho)*au_frs_on*(AU_PV_FRB-X_AU_FRBREF)-(AU_PCOM_L-AU_PCOM_BAR)*au_s_tot*au_stc_on)+AU_S_PREM`\
(B266) `AU_S_PREM = au_frb_on*au_sp_rho*AU_S_PREM(-1)+res_AU_S_GAP`\
(B267) `AU_S_GAP_LAG = AU_S_GAP(-1)`\
(B268) `AU_RKB_GAP = (AU_I_GAP*au_rkb_wcash+AU_I10Y_GAP*(1-au_rkb_wcash))*au_rkb_i10y+AU_RKB_GAP(-1)*au_rkb_ar_L1-au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF)+au_rkb_rpk*AU_RP_K/100-au_rkb_cgk*AU_CG_K+au_rkb_cit*AU_TAU_CIT_GAP+res_AU_RKB_GAP`\
(B269) `AU_PIBAR_US = AU_PIBAR_US(-1)*au_lam_pibarus+au_piss_us*(1-au_lam_pibarus)+res_AU_PIBAR_US`\
(B270) `AU_IBAR = AU_IBAR(-1)*au_lam_ibar_dom+au_iss_dom*(1-au_lam_ibar_dom)+res_AU_IBAR`\
(B271) `AU_IBAR_US = au_lam_ibarus*AU_IBAR_US(-1)+(1-au_lam_ibarus)*au_iss_us+res_AU_IBAR_US`\
(B272) `AU_USTP_GAP = au_rho_ustp*AU_USTP_GAP(-1)+res_AU_USTP_GAP`\
(B273) `AU_PI_US_GAP = AU_PI_US_GAP(-1)*au_lambda_pi_us+AU_YHAT_US(-1)*au_kappa_pi_us+res_AU_PI_US_GAP`\
(B274) `AU_PI_US = AU_PI_US_GAP+AU_PIBAR_US`\
(B275) `AU_I_US = AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)*au_beta_i_us+res_AU_I_US`\
(B276) `AU_S_BAR = 100*(-au_theta_rer_com)*(AU_PCOM_BAR-au_pcom_norm)-100*au_theta_feer*AU_FEER_L-au_ga_theta*100*au_ga_on*AU_ABS_L-100*au_pcib_theta*AU_PCIB_L+au_em_on*AU_SEI_L-au_pd_theta*100*au_pd_on*AU_PDS+au_wd_theta*100*au_wd_on*AU_FEERW_L`\
(B277) `AU_I_AU = AU_PITAR_EFF+AU_I_GAP+AU_IBAR`\
(B278) `AU_I_LH = au_rho_lh*AU_I_LH(-1)+(1-au_rho_lh)*(AU_I_AU*au_omega_lh+au_spread_lh)+res_AU_I_LH`\
(B279) `AU_S_COE_GAP = au_rho_coe*AU_S_COE_GAP(-1)+res_AU_S_COE`\
(B280) `AU_TP_GAP = au_rho_tp*AU_TP_GAP(-1)+AU_Y_GAP(-1)*au_beta1_tp+AU_USTP_GAP*au_beta2_tp+res_AU_TP`\
(B281) `AU_LEV_NFC_GAP = au_rho_lev*AU_LEV_NFC_GAP(-1)+AU_Y_GAP(-1)*au_alpha_lev_y+res_AU_LEV`\
(B282) `AU_I_COE_GAP = AU_S_COE_GAP+au_omega_coe*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_coe)`\
(B283) `AU_NFA_BAR = AU_NFA_BAR(-1)*(1-au_theta_nfa+au_chi_nfa_i*(au_i_ss+au_tp_ss)/100)+res_AU_NFA_BAR`\
(B284) `AU_TB_GAP = 100*(AU_SHE_X*(1-exp(AU_X_GAP))-AU_SHE_M*(1-exp(AU_M_O-log(AU_M))))+100*AU_SHE_X*exp(AU_X_GAP)*au_w_x_res*(1-exp(AU_PCOM_BAR-AU_PCOM_L))+100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)+res_AU_TB_GAP`\
(B285) `AU_INC_OUT_GAP = AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)-(au_i_ss+au_tp_ss)*AU_NFA_GDP(-1)*au_chi_nfa_i/100+res_AU_INC_OUT_GAP`\
(B286) `AU_NFA_GDP = AU_NFA_GDP(-1)+AU_TB_EFF-AU_NFA_GDP(-1)*au_theta_nfa-AU_INC_OUT_GAP+au_nfa_reval*(AU_S_GAP+AU_S_BAR-AU_S_GAP(-1)-AU_S_BAR(-1))+res_AU_NFA_GDP`\
(B287) `AU_CA_GAP = AU_TB_EFF-AU_INC_OUT_GAP`\
(B288) `AU_GNI_GAP = AU_Y_GAP*100+au_w_x_res*100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)*au_w_x-AU_INC_OUT_GAP`\
(B289) `AU_FEER_L = AU_FEER_L(-1)*au_rho_wdrcap+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR)-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF))`\
(B290) `AU_S_LB_GAP = au_rho_lb*AU_S_LB_GAP(-1)+AU_LEV_NFC_GAP(-1)*au_kappa_lev_lb+res_AU_S_LB`\
(B291) `AU_S_BBB_GAP = au_rho_bbb*AU_S_BBB_GAP(-1)+AU_LEV_NFC_GAP(-1)*au_kappa_lev_bbb+res_AU_S_BBB`\
(B292) `AU_RP_K = AU_P_IB_L+AU_P_STAR_L-AU_P_QNM_L-au_rpk_launch`\
(B293) `AU_CG_K = au_rho_cg*AU_CG_K(-1)+(1-au_rho_cg)*(AU_RP_K-AU_RP_K(-1))`\
(B294) `AU_PV_I_UIP = (AU_I_US-AU_IBAR_US)*(-0.080000000000)+AU_BS_G_GAP(-1)*0.253693928187+AU_BS_S_GAP(-1)/100*0.010729372277-AU_BS_S_GAP_LAG(-1)/100*0.038491623043+AU_BS_YHAT_NM(-1)*2.049440936593+AU_BS_QM_GAP(-1)*0.055964094429+AU_BS_YHAT_NMK_GAP(-1)*0.068317768005+AU_BS_YHAT_DW_GAP(-1)*0.114143322430+AU_I_GAP(-1)*0.432276770508+AU_BS_PI_GAP(-1)*0.034114627263-AU_BS_U_GAP(-1)/100*7.892865301408-AU_BS_YHAT_US(-1)/100*0.042706705601-AU_PI_US_GAP(-1)*0.180501838070+(AU_PI_M(-1)-au_pi_ss)*0.000762089630+AU_DPCOM(-1)*100*0.000232911872+au_uipus_on*au_uip_us_x*(AU_BS_YHAT_US(-1)-X_AU_BSYUSREF)`\
(B295) `AU_PV_I = AU_I_GAP*0.03+0.97*(AU_BS_G_GAP*0.184840183326+AU_BS_S_GAP*0.002967893292/100-AU_BS_S_GAP_LAG*0.024559316990/100+AU_BS_YHAT_NM*1.314594692433+AU_BS_QM_GAP*0.035919672713+AU_BS_YHAT_NMK_GAP*0.040829900866+AU_BS_YHAT_DW_GAP*0.106713367904+AU_I_GAP*0.206162049959+AU_BS_PI_GAP*0.019305785109-AU_BS_U_GAP*4.589843851045/100+AU_BS_YHAT_US*0.125890785884/100+(AU_PI_M-au_pi_ss)*0.000461181849+AU_DPCOM*0.0143220683)+1.000000000000*(AU_IBAR-au_iss_dom)`\
(B296) `AU_S_AGS = (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-AU_X_AG*au_ags_cx-exp(AU_ELS_L)*X_AU_AGSREF)`\

</div>

## POLICY (5 equations)

The inflation anchor `AU_PIBAR` adapts to realised inflation at
`au_omega_pibar` / `au_lambda_pibar` around the exogenous target
`AU_PITAR_DEV`; the NAIRU and other policy-side exogenous paths live
here.

<div class="flushleft">

(B297) `AU_I_GAP_LAG = AU_I_GAP(-1)`\
(B298) `AU_PIBAR = AU_PIBAR(-1)*au_lambda_pibar+(1-au_lambda_pibar)*((1-au_omega_pibar)*(au_pi_ss+AU_PITAR_DEV)+100*au_omega_pibar*diff(log(AU_PQ(-1))))+res_AU_PIBAR`\
(B299) `AU_PI_GAP = 100*diff(log(AU_PQ))-AU_PIBAR+res_AU_PI_GAP`\
(B300) `AU_PI_GAP_TAR = 100*diff(log(AU_PQ))-au_pi_ss-AU_PITAR_DEV`\
(B301) `AU_PITAR_EFF = au_lambda_pibar*AU_PITAR_EFF(-1)+(1-au_lambda_pibar)*AU_PITAR_DEV`\

</div>

## SUPPLY (64 equations)

Potential output is a production function with capital in potential;
trend employment, participation and hours; the NAIRU `AU_UBAR_EFF`;
trend productivity `AU_PROD_LAB`; the industry layer (market, mining,
non-market, agriculture) with exact nominal identities; the
commodity-price laws (`AU_PCOM_L` returning to its trend `AU_PCOM_BAR`
at `au_lambda_pcom`).

<div class="flushleft">

(B302) `AU_KB = AU_KB_NM+exp(AU_KM_L)+AU_KB_AG+res_AU_KB`\
(B303) `AU_KH = AU_IH+AU_KH(-1)*(1-au_delta_h)+res_AU_KH`\
(B304) `AU_K = AU_KB+AU_KH`\
(B305) `AU_NSTAR_L = AU_NSUP_L+log(1-AU_UBAR_EFF/100)`\
(B306) `AU_ELS_L = AU_LSUP_L+AU_EFF_L+log(1-AU_UBAR_EFF/100)`\
(B307) `AU_YSTAR_L = AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(1+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_K)-AU_ELS_L))-au_ces_alpha)`\
(B308) `AU_PROD_TR = AU_YSTAR_L-AU_NSTAR_L`\
(B309) `AU_PROD_LAB = AU_EFF_L+AU_LSUP_L-AU_NSUP_L`\
(B310) `AU_U_GAP = 100*(1-AU_UBAR_EFF/100)*(1-exp(AU_N_LEVEL-au_phi_lfp*AU_LFP_GAP))+res_AU_U_GAP`\
(B311) `AU_U = AU_UBAR_EFF+AU_U_GAP`\
(B312) `AU_HD_GAP = diff(AU_POP_L)+AU_HD_GAP(-1)*au_rho_hd-au_g_pop/100-(diff(log(AU_KH))-AU_G_QNM/100)+res_AU_HD_GAP`\
(B313) `AU_KB_NM = AU_IB_NM+AU_KB_NM(-1)*(1-au_delta_k)+res_AU_KB_NM`\
(B314) `AU_KB_AG = AU_IB_AG*exp(AU_GSC)+(1-au_delta_k)*AU_KB_AG(-1)+res_AU_KB_AG`\
(B315) `AU_WDR_DD = AU_WDR_DD(-1)+diff(AU_WDR_L)-AU_G_WORLD/100`\
(B316) `AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1)+(1-au_rho_wdrcap)*AU_WDR_DD_BAR`\
(B317) `AU_QN_NM_L = au_ces_gamma_l+AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF)+au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-(AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF))-au_ces_kl0_nm)))+au_kappa_xq*(AU_WDR_DD*(1-au_chi_wdrcap)+AU_WDR_CAP*au_chi_wdrcap)`\
(B318) `AU_K_DW_G = (1-au_delta_h-AU_G_QNM/100)*(AU_G_QNM(-1)/100+AU_K_DW_G(-1)-AU_G_QNM/100)+(diff(log(AU_IH))-AU_G_QNM/100)*(AU_G_QNM/100+au_delta_h)`\
(B319) `AU_K_DW_USE = AU_K_DW_G+au_chi_csup*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1))`\
(B320) `AU_X_RES_USE = au_eta_xm*diff(AU_QNM_CYC)+au_eta_xm*au_xres_leff*(diff(AU_ELS_L)-diff(AU_QM_TREND))+AU_S_GAP*au_b_xres/100+au_eta_xm*au_chi_xsup*diff(AU_QM_GAP)-AU_XDD*au_chi_xdd/(au_w_x_res*au_w_x*au_mn_xres_c)`\
(B321) `AU_YHAT_AG_GAP = au_rho_ag*AU_YHAT_AG_GAP(-1)+res_AU_YHAT_AG_GAP`\
(B322) `AU_X_AG_USE = diff(log(AU_X_AG))-AU_G_QNM/100`\
(B323) `AU_IAD = diff(AU_IAD_L)-AU_G_IAD`\
(B324) `AU_IAD_E = diff(AU_IAD_E_L)-AU_G_IAD`\
(B325) `AU_Q_NM_DEM_L = AU_Q_NM_DEM_L(-1)+au_w_c*((AU_DLN_C-AU_G_QNM/100)*au_m_cnr+au_s_crent*AU_K_DW_USE*(au_m_crent-au_m_cnr))+au_w_ib*au_m_ib*(diff(log(AU_IB))-AU_G_QNM/100-diff(log(AU_IB_M))*au_w_ib_m)+au_w_ib*diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom+(diff(log(AU_IH))-AU_G_QNM/100)*au_w_ih*au_m_ih+(diff(log(AU_G))-AU_G_QNM/100)*au_w_gc*au_m_g+(diff(log(AU_IG))-AU_G_QNM/100)*au_w_gi*au_m_gi+au_w_x*((diff(log(AU_X))-AU_G_QNM/100)*au_m_xoth+au_w_x_res*AU_X_RES_USE*(au_m_xres-au_m_xoth)+AU_X_AG_USE*au_w_x_ag_val*(au_m_xag-au_m_xoth))-au_w_m*au_phi_msub*(diff(log(AU_M))-AU_G_QNM/100-(AU_IAD*au_w_m_ne+AU_IAD_E*au_w_m_e))-AU_YHAT_NM_DEM(-1)*au_theta_dem+au_w_qn_nm*AU_G_QNM/100`\
(B326) `AU_QNM_ABS = au_rho_abs*AU_QNM_ABS(-1)+(1-au_rho_abs)*(AU_QNM_CYC+au_xres_leff*(AU_ELS_L-AU_QM_TREND-au_qm_els0))`\
(B327) `AU_YHAT_NMK_GAP = AU_YHAT_US*au_beta_nmk_xed/100+AU_YHAT_NMK_GAP(-1)*au_rho_nmk+AU_YHAT_NM_DEM(-1)*au_beta_nmk_c+res_AU_YHAT_NMK_GAP`\
(B328) `AU_YHAT_DW_GAP = AU_YHAT_DW_GAP(-1)*au_rho_dw+AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_YHAT_DW_GAP`\
(B329) `AU_IV_STOCK = (1-au_lambda_iv)*AU_IV_STOCK(-1)+AU_Y_GAP(-1)*au_psi_iv+res_AU_IV_STOCK`\
(B330) `AU_IV_GAP = AU_IV_STOCK-AU_IV_STOCK(-1)`\
(B331) `AU_IV_M = AU_QM_GAP*au_chi_ivm*(au_w_qn_m-au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)+(AU_QNM_CYC+au_xres_leff*(AU_ELS_L-AU_QM_TREND-au_qm_els0))*(au_w_qn_m-au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*au_chi_ivmcap`\
(B332) `AU_IV_L = AU_BUF_M+exp(AU_YSTAR_L)*AU_IV_STOCK-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+exp(AU_GSC)*AU_IV_FARM+AU_IV_AGS`\
(B333) `AU_YHAT_DOM = AU_IV_GAP-AU_IV_GAP(-1)+(AU_DLN_C-AU_G_QNM/100)*au_ldsh_c+(diff(log(AU_IB))-AU_G_QNM/100)*au_ldsh_ibt+(diff(log(AU_IH))-AU_G_QNM/100)*au_ldsh_ih+(diff(log(AU_G))-AU_G_QNM/100)*(1-au_w_nm_g)*au_ldsh_gc+(diff(log(AU_IG))-AU_G_QNM/100)*au_ldsh_gi+au_ldsh_x*(diff(log(AU_X_NR))-AU_G_QNM/100)-(diff(log(AU_M))-AU_G_QNM/100)*au_ldsh_m`\
(B334) `AU_YHAT_NM = AU_YHAT_DOM+AU_YHAT_NM(-1)*au_rho_ynm+AU_EPS_Q-au_ldsh_ibm*(diff(log(AU_IB_M))-AU_G_QNM/100)`\
(B335) `AU_EPS_Q = res_AU_EPS_Q`\
(B336) `AU_N_LEVEL = log(AU_N)-AU_NSTAR_L`\
(B337) `AU_LFP_GAP = au_rho_lfp*AU_LFP_GAP(-1)+AU_U_GAP(-1)*au_alpha_lfp_u/100+res_AU_LFP_GAP`\
(B338) `AU_H_GAP = au_rho_h*AU_H_GAP(-1)+AU_Y_GAP*au_alpha_h_y-au_lambda_h*(AU_H_GAP(-1)-AU_H_STAR_GAP(-1))+res_AU_H_GAP`\
(B339) `AU_H_STAR_GAP = AU_H_STAR_GAP(-1)*au_rhoh_star+res_AU_H_STAR_GAP`\
(B340) `AU_LFP_STAR_GAP = au_lfpstar_rho*AU_LFP_STAR_GAP(-1)+res_AU_LFP_STAR`\
(B341) `AU_DLN_H_STAR = AU_H_STAR_GAP-AU_H_STAR_GAP(-1)`\
(B342) `AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1)+res_AU_USTAR`\
(B343) `AU_UBAR_EFF = AU_USTAR_GAP+AU_UBAR`\
(B344) `AU_NAIRU_REP = AU_USTAR_GAP+au_u_star_ss`\
(B345) `AU_DLN_LFP_STAR = AU_LFP_STAR_GAP-AU_LFP_STAR_GAP(-1)`\
(B346) `AU_DLN_KAGG = (1-au_delta_k-au_g_y/100)*AU_DLN_KAGG(-1)+(au_g_y/100+au_delta_k)*(diff(log(AU_IB))-au_g_ib/100)`\
(B347) `AU_KDW_L = log(AU_KH)`\
(B348) `AU_DLN_YSTAR_DW_REP = AU_K_DW_G(-1)*au_kappa_qh`\
(B349) `AU_YHAT_NONFARM = AU_Y_GAP-AU_YHAT_AG_GAP*au_w_qn_ag`\
(B350) `AU_Q_DIV_L = AU_IV_M+AU_IV_GAP+au_g_y/100+AU_Q_DIV_L(-1)+au_w_c*(AU_DLN_C-au_g_c/100)+au_w_ib*(diff(log(AU_IB))-au_g_ib/100)+au_w_ih*(diff(log(AU_IH))-au_g_ih/100)+au_w_gc*(diff(log(AU_G))-au_g_g/100)+au_w_gi*(diff(log(AU_IG))-au_g_g/100)+au_w_x*(diff(log(AU_X))-au_g_x/100)-au_w_m*(diff(log(AU_M))-au_g_m/100)-AU_IV_GAP(-1)-AU_IV_M(-1)`\
(B351) `AU_Q_NMK_DEM_L = au_w_qn_nmk*log(au_n_cnr*(AU_HH_COR-AU_C_RENT_K)+AU_C_RENT_K*au_n_crent*exp(au_chi_csup*AU_YHAT_DW_GAP)+(AU_IB_NM+AU_IB_AG*exp(AU_GSC))*au_n_ib+AU_IB_M*au_phi_mcapex_nmk+AU_IH*au_n_ih+AU_G*au_w_nm_g+AU_IG*au_n_gi+AU_X_NR*au_n_xoth+AU_X_RES*au_n_xres+AU_X_AG*au_n_xag)`\
(B352) `AU_C_RENT_K = AU_Q_DW*exp((-AU_YHAT_DW_GAP))/au_od_rent`\
(B353) `AU_TILT_CST = (1-au_theta_tilt)*AU_TILT_CST(-1)+au_w_c*(AU_DLN_C-au_g_c/100)*au_o_cst_c+au_w_ib*au_o_cst_ib*(diff(log(AU_IB))-au_g_ib/100-diff(log(AU_IB_M))*au_w_ib_m)+au_phi_mcapex_dom*au_w_ib*diff(log(AU_IB_M))*au_w_ib_m*au_o_cst_ib/au_m_ib+au_w_ih*(diff(log(AU_IH))-au_g_ih/100)*au_o_cst_ib+au_w_gc*(diff(log(AU_G))-au_g_g/100)*au_o_cst_g+au_w_gi*(diff(log(AU_IG))-au_g_g/100)*au_o_cst_ib+au_w_x*(diff(log(AU_X))-au_g_x/100)*au_o_cst_x-au_s_div_cst*(AU_YHAT_NM_DEM(-1)*au_theta_dem+diff(AU_Q_NM_DEM_L))`\
(B354) `AU_TILT_GDS = (1-au_theta_tilt)*AU_TILT_GDS(-1)+au_w_c*(AU_DLN_C-au_g_c/100)*au_o_gds_c+au_w_ib*(diff(log(AU_IB))-au_g_ib/100-diff(log(AU_IB_M))*au_w_ib_m)*au_o_gds_ib+au_o_gds_ib*au_w_ib*diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom/au_m_ib+au_w_ih*(diff(log(AU_IH))-au_g_ih/100)*au_o_gds_ib+au_w_gc*(diff(log(AU_G))-au_g_g/100)*au_o_gds_g+au_w_gi*(diff(log(AU_IG))-au_g_g/100)*au_o_gds_ib+au_w_x*(diff(log(AU_X))-au_g_x/100)*au_o_gds_x-(AU_YHAT_NM_DEM(-1)*au_theta_dem+diff(AU_Q_NM_DEM_L))*au_s_div_gds`\
(B355) `AU_TILT_SVC = (1-au_theta_tilt)*AU_TILT_SVC(-1)+au_w_c*(AU_DLN_C-au_g_c/100)*au_o_svc_c+au_w_ib*(diff(log(AU_IB))-au_g_ib/100-diff(log(AU_IB_M))*au_w_ib_m)*au_o_svc_ib+au_w_ib*diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom*au_o_svc_ib/au_m_ib+au_w_ih*(diff(log(AU_IH))-au_g_ih/100)*au_o_svc_ib+au_w_gc*(diff(log(AU_G))-au_g_g/100)*au_o_svc_g+au_w_gi*(diff(log(AU_IG))-au_g_g/100)*au_o_svc_ib+au_w_x*(diff(log(AU_X))-au_g_x/100)*au_o_svc_x-(AU_YHAT_NM_DEM(-1)*au_theta_dem+diff(AU_Q_NM_DEM_L))*au_s_div_svc`\
(B356) `AU_YHAT_CST_REP = AU_TILT_CST+AU_YHAT_NM_DEM*au_s_div_cst`\
(B357) `AU_YHAT_GDS_REP = AU_TILT_GDS+AU_YHAT_NM_DEM*au_s_div_gds`\
(B358) `AU_YHAT_SVC_REP = AU_TILT_SVC+AU_YHAT_NM_DEM*au_s_div_svc`\
(B359) `AU_YHAT_SAT_SUM_REP = AU_YHAT_GDS_REP+AU_YHAT_CST_REP+AU_YHAT_SVC_REP-AU_YHAT_NM_DEM`\
(B360) `AU_D_IAD_E = AU_IAD_E+AU_D_IAD_E(-1)`\
(B361) `AU_NLEAF_M = au_n_q_m*(log(AU_Q_M)-AU_ELS_L)+au_a3_nem*(log(AU_IB_M)-AU_KM_L)+AU_NADJ_M`\
(B362) `AU_NLEAF_NMK = au_n_q_nmk*(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS)+au_gn_on*(1-au_n_q_nmk)*(AU_NMK_XS(-1)-X_AU_NMKXREF)+AU_NADJ_NMK`\
(B363) `AU_NLEAF_AG = au_n_q_ag*(log(AU_Q_AG)-AU_ELS_L)+AU_NADJ_AG`\
(B364) `AU_DWS = AU_YHAT_DW_GAP+au_rho_dw*AU_DWS(-1)-AU_YHAT_DW_GAP(-1)*au_rho_dw-AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_DWS`\
(B365) `AU_NMKS = AU_YHAT_NMK_GAP+au_rho_nmk*AU_NMKS(-1)-AU_YHAT_NMK_GAP(-1)*au_rho_nmk-AU_YHAT_US*au_beta_nmk_xed/100-AU_YHAT_NM_DEM(-1)*au_beta_nmk_c+res_AU_NMKS`\

</div>

## IDENTITIES (81 equations)

The national-accounts identities: expenditure and production GDP, the
statistical discrepancy (zero on the projection), deflators, incomes,
the capital accumulation, the current account and NFA, and the reporting
objects every probe reads.

<div class="flushleft">

(B366)
*\[long-run\]* `AU_YER = AU_IV_L+AU_IG+AU_G+AU_X+AU_IH+AU_IB_AG*exp(AU_GSC)+AU_IB_NM+AU_HH_COR+AU_IB_M-AU_M+exp(AU_GSC)*AU_REST_DEM+res_AU_YER+AU_C_RDEV`\
(B367)
*\[long-run\]* `AU_ABS = AU_C_RDEV+exp(AU_GSC)*AU_REST_DEM+AU_IV_L+AU_IG+AU_G+AU_IH+AU_IB_AG*exp(AU_GSC)+AU_IB_NM+AU_HH_COR+AU_IB_M+res_AU_ABS`\
(B368) *\[long-run\]* `AU_Y_GAP = log(AU_YER)-AU_YSTAR_L+res_AU_Y_GAP`\
(B369) `AU_PCOM_AUD_L = AU_XUSD_W+AU_PCOM_L+(AU_S_GAP+AU_S_BAR)/100`\
(B370) `AU_PCOM_AUD_BAR = AU_XUSD_W+AU_PCOM_BAR+AU_S_BAR/100`\
(B371) `AU_PCOM_AUD_EQ = AU_XUSD_W+AU_PCOM_L+AU_S_BAR/100`\
(B372)
*\[long-run\]* `AU_COE = AU_W*(AU_N_M*AU_ESH_M+AU_N_NMK*AU_ESH_NMK+AU_N_AG*AU_ESH_AG+AU_N_MKT*AU_ESH_MKT)+res_AU_COE`\
(B373)
*\[long-run\]* `AU_HH_DIR = AU_COE/exp((AU_P_STAR_L+AU_P_C_L+AU_PADJ_C)/100)+res_AU_HH_DIR`\
(B374)
*\[long-run\]* `AU_Q_M = exp(AU_QM_GAP+AU_QNM_CYC+AU_QM_TREND+(AU_ELS_L-AU_QM_TREND)*au_x_qm_leff+AU_QADJ_M)`\
(B375)
*\[long-run\]* `AU_Q_NM = AU_YER-AU_TLS-AU_SD-AU_Q_M-AU_Q_NMK-AU_Q_DW-AU_Q_AG`\
(B376)
*\[long-run\]* `AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM)-AU_QN_NM_L-AU_QADJ_NM)`\
(B377) *\[long-run\]* `AU_Q_NMK = exp(AU_Q_NMK_L+AU_QADJ_NMK)`\
(B378)
*\[long-run\]* `AU_Q_DW = exp(AU_YHAT_DW_GAP+au_kappa_qh*AU_KDW_L(-1)+AU_ELS_L*(1-au_kappa_qh)+AU_QADJ_DW)`\
(B379)
*\[long-run\]* `AU_Q_AG = exp(AU_ELS_L+AU_YHAT_AG_GAP+AU_QADJ_AG)`\
(B380)
*\[long-run\]* `AU_Q_WEDGE = AU_YER-AU_Q_M-AU_Q_NM-AU_Q_NMK-AU_Q_DW-AU_Q_AG`\
(B381)
*\[long-run\]* `AU_PTREND_L = AU_PITAR_DEV+au_piss_au+AU_PTREND_L(-1)`\
(B382)
*\[long-run\]* `AU_VN_M = AU_Q_M*exp((AU_P_QM_L+AU_PTREND_L+AU_PADJ_M)/100)`\
(B383)
*\[long-run\]* `AU_VN_NM_H = AU_Q_NM*exp((AU_P_QNM_L+AU_PADJ_NM)/100)`\
(B384)
*\[long-run\]* `AU_VN_NM = AU_YEN*(1-AU_SDN_S)-AU_VN_M-AU_VN_NMK-AU_VN_DW-AU_VN_AG-AU_TLS_N`\
(B385) *\[long-run\]* `AU_MARGIN_NM = 100*(AU_VN_NM/AU_VN_NM_H-1)`\
(B386)
*\[long-run\]* `AU_VN_NMK = AU_Q_NMK*exp((AU_P_STAR_L+AU_P_QG_L+AU_PADJ_NMK)/100)`\
(B387)
*\[long-run\]* `AU_VN_DW = AU_Q_DW*exp((AU_P_QDW_LEVEL+AU_PTREND_L+AU_PADJ_DW)/100)`\
(B388)
*\[long-run\]* `AU_VN_AG = AU_Q_AG*exp((AU_P_QNM_L*(1-au_w_ag_x)+au_w_ag_x*(AU_P_STAR_L+AU_P_XAG_L)+AU_PADJ_AG)/100)`\
(B389)
*\[long-run\]* `AU_GVAN = AU_VN_AG+AU_VN_DW+AU_VN_NMK+AU_VN_M+AU_VN_NM`\
(B390) *\[long-run\]* `AU_PGVA = AU_GVAN/(AU_YER-AU_Q_WEDGE)`\
(B391) *\[long-run\]* `AU_SH_M = AU_VN_M/AU_GVAN`\
(B392) *\[long-run\]* `AU_SH_NM = AU_VN_NM/AU_GVAN`\
(B393) *\[long-run\]* `AU_SH_NMK = AU_VN_NMK/AU_GVAN`\
(B394) *\[long-run\]* `AU_SH_DW = AU_VN_DW/AU_GVAN`\
(B395) *\[long-run\]* `AU_SH_AG = AU_VN_AG/AU_GVAN`\
(B396)
*\[long-run\]* `AU_EN_C = AU_HH_COR*exp((AU_P_STAR_L+AU_P_C_L+AU_PADJ_C)/100)`\
(B397)
*\[long-run\]* `AU_EN_IB = AU_IB*exp((AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100)`\
(B398)
*\[long-run\]* `AU_EN_IH = AU_IH*exp((AU_P_STAR_L+AU_P_IH_L+AU_PADJ_IH)/100)`\
(B399)
*\[long-run\]* `AU_EN_G = AU_G*exp((AU_P_STAR_L+AU_P_QG_L+AU_PADJ_G)/100)`\
(B400)
*\[long-run\]* `AU_EN_IG = AU_IG*exp((AU_P_STAR_L+AU_P_QG_L+AU_PADJ_IG)/100)`\
(B401)
*\[long-run\]* `AU_EN_X_RES = AU_X_RES*exp((AU_P_STAR_L+AU_P_XRES_L+AU_PADJ_XRES)/100)`\
(B402)
*\[long-run\]* `AU_EN_X_AG = AU_X_AG*exp((AU_P_STAR_L+AU_P_XAG_L+AU_PADJ_XAG)/100)`\
(B403)
*\[long-run\]* `AU_EN_X_NR = AU_X_NR*exp((AU_P_STAR_L+AU_P_XNR_L+AU_PADJ_XNR)/100)`\
(B404) *\[long-run\]* `AU_EN_X = AU_EN_X_NR+AU_EN_X_RES+AU_EN_X_AG`\
(B405) `AU_P_X_L = 100*log(AU_EN_X/AU_X)-AU_P_STAR_L-AU_PADJ_X`\
(B406)
*\[long-run\]* `AU_EN_M = AU_M*exp((AU_P_STAR_L+AU_P_M_L+AU_PADJ_IMP)/100)`\
(B407)
*\[long-run\]* `AU_YEN = AU_YER*(AU_EN_X+AU_EN_IG+AU_EN_G+AU_EN_IH+AU_EN_C+AU_EN_IB-AU_EN_M)/(AU_X+AU_IG+AU_G+AU_IH+AU_HH_COR+AU_IB-AU_M)`\
(B408) *\[long-run\]* `AU_PGDP = AU_YEN/AU_YER`\
(B409) *\[long-run\]* `AU_SHE_C = AU_EN_C/AU_YEN`\
(B410) *\[long-run\]* `AU_SHE_IB = AU_EN_IB/AU_YEN`\
(B411) *\[long-run\]* `AU_SHE_IH = AU_EN_IH/AU_YEN`\
(B412) *\[long-run\]* `AU_SHE_G = AU_EN_G/AU_YEN`\
(B413) *\[long-run\]* `AU_SHE_IG = AU_EN_IG/AU_YEN`\
(B414) *\[long-run\]* `AU_SHE_X = AU_EN_X/AU_YEN`\
(B415) *\[long-run\]* `AU_SHE_M = AU_EN_M/AU_YEN`\
(B416)
*\[long-run\]* `AU_SHE_REST = AU_SHE_M+1-AU_SHE_C-AU_SHE_IB-AU_SHE_IH-AU_SHE_G-AU_SHE_IG-AU_SHE_X`\
(B417)
*\[long-run\]* `AU_N_M = au_share_n_m*exp(AU_NLEAF_M+(AU_NSTAR_L+AU_NSTAR_L(-1)+AU_NSTAR_L(-2)+AU_NSTAR_L(-3))/4)`\
(B418)
*\[long-run\]* `AU_N_NMK = au_share_n_nmk*exp(AU_NLEAF_NMK+(AU_NSTAR_L+AU_NSTAR_L(-1)+AU_NSTAR_L(-2)+AU_NSTAR_L(-3))/4)`\
(B419)
*\[long-run\]* `AU_N_AG = au_share_n_ag*exp(AU_NLEAF_AG+(AU_NSTAR_L+AU_NSTAR_L(-1)+AU_NSTAR_L(-2)+AU_NSTAR_L(-3))/4)`\
(B420) `AU_N_MKT = AU_L_MKT/exp(AU_H_GAP+AU_HRS_TR_L+AU_HMKT_REL_L)`\
(B421) `AU_HRS_TR_L = AU_LSUP_L-AU_NSUP_L`\
(B422)
*\[long-run\]* `AU_LSTAR_MKT_L = AU_HMKT_REL_L+AU_HRS_TR_L+AU_NSTAR_MKT_L`\
(B423) `AU_L_TOT = AU_N*exp(AU_H_GAP+AU_HRS_TR_L)`\
(B424) `AU_YPH_L = log(AU_YER)-log(AU_L_TOT)`\
(B425) *\[long-run\]* `AU_N = AU_N_AG+AU_N_NMK+AU_N_M+AU_N_MKT`\
(B426)
*\[long-run\]* `AU_NSTAR_MKT_L = log(exp(AU_NSTAR_L)-AU_N_M-AU_N_NMK-AU_N_AG)`\
(B427) *\[long-run\]* `AU_TBN_GDP = 100*(AU_SHE_X-AU_SHE_M)`\
(B428)
*\[long-run\]* `AU_C_RDEV = AU_Q_DW*(1-exp((-AU_DWS)))/au_od_rent`\
(B429)
*\[long-run\]* `AU_TLS = AU_XR_TLS*((AU_HH_COR-AU_C_RENT_K)*au_tlsp_cnr+AU_C_RENT_K*au_tlsp_crent+AU_IB*au_tlsp_ibx+AU_IH*au_tlsp_ih+AU_G*au_tlsp_gc+AU_IG*au_tlsp_gi+AU_X*au_tlsp_x+AU_IV_L*au_tlsp_inv)`\
(B430) *\[long-run\]* `AU_SD_GDP = 100*AU_SD/AU_YER`\
(B431)
*\[long-run\]* `AU_TLS_N = AU_XR_TLS*(AU_EN_C*(au_tlsp_cnr+AU_C_RENT_K*(au_tlsp_crent-au_tlsp_cnr)/AU_HH_COR)+AU_EN_IB*au_tlsp_ibx+AU_EN_IH*au_tlsp_ih+AU_EN_G*au_tlsp_gc+AU_EN_IG*au_tlsp_gi+AU_EN_X*au_tlsp_x+AU_PGDP*AU_IV_L*au_tlsp_inv)+AU_TAU_GST_GAP*AU_EN_C`\
(B432) *\[long-run\]* `AU_SD_N = AU_YEN-AU_GVAN-AU_TLS_N`\
(B433) *\[long-run\]* `AU_COE_M = AU_ESH_M*AU_W*AU_N_M`\
(B434) *\[long-run\]* `AU_COE_NMK = AU_ESH_NMK*AU_W*AU_N_NMK`\
(B435) *\[long-run\]* `AU_COE_AG = AU_ESH_AG*AU_W*AU_N_AG`\
(B436) *\[long-run\]* `AU_COE_MKT = AU_ESH_MKT*AU_W*AU_N_MKT`\
(B437) *\[long-run\]* `AU_GOS_M = AU_VN_M-AU_COE_M`\
(B438) *\[long-run\]* `AU_GOS_NM = AU_VN_NM-AU_COE_MKT`\
(B439) *\[long-run\]* `AU_GOS_NMK = AU_VN_NMK-AU_COE_NMK`\
(B440) *\[long-run\]* `AU_GOS_AG = AU_VN_AG-AU_COE_AG`\
(B441)
*\[long-run\]* `AU_GOS_DIST = AU_GOS_NM+AU_GOS_AG+AU_GOS_M*(1-au_phi_fo)`\
(B442)
*\[long-run\]* `AU_VA_DIST = AU_VN_NM+AU_VN_AG+AU_VN_M*(1-au_phi_fo)`\
(B443) *\[long-run\]* `AU_SH_DIST = AU_GOS_DIST/AU_VA_DIST`\
(B444)
*\[long-run\]* `AU_PROPN = AU_VA_DIST*exp(AU_PROPADJ+(AU_SH_DIST-AU_YEN*au_chi_roy_vn*(1-au_phi_fo)*au_ry_on*(AU_VN_M(-1)/AU_YEN(-1)-X_AU_RYREF)/AU_VA_DIST-au_sh_dist0)/au_sh_dist0)-AU_GOS_DIST*(AU_TAU_CIT_GAP-X_AU_CITREF)*au_w_bG_cit*AU_YEN*au_cti_on/(AU_GOS_DIST+au_phi_fo*AU_GOS_M)`\
(B445)
*\[long-run\]* `AU_PROP_HR = AU_PROPN/exp((AU_P_STAR_L+AU_P_C_L+AU_PADJ_C)/100)`\
(B446)
*\[long-run\]* `AU_GDPI_N = AU_TLS_N+AU_GOS_AG+AU_VN_DW+AU_GOS_NMK+AU_GOS_NM+AU_GOS_M+AU_COE_MKT+AU_COE_AG+AU_COE_M+AU_COE_NMK`\

</div>

## GENERATED (25 equations)

Equations written by the pilot’s builders, not by a block file: the PAC
hosts’ expectation terms (`pe_*`, each a linear combination of the
belief VAR’s lagged states with the minted `h_pac_*` loadings), the
composite targets and their non-stationary auxiliaries, and the
growth-neutrality corrections.

<div class="flushleft">

(B447) `AU_TGAIN = log(1+au_tg_res*(AU_VN_M(-1)/exp((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1))/100)-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1))`\
(B448) `AU_HYDEEP = log(AU_HH_YPOT)-AU_ELS_L-X_AU_HYREF`\
(B449) `AU_PCOM_GAP = AU_PCOM_L-AU_PCOM_BAR`\
(B450) `AU_PV_FRB = AU_BS_G_GAP*2.094509348596-AU_BS_S_GAP*0.337781017609/100+AU_BS_S_GAP_LAG*1.211789400674/100+AU_BS_YHAT_NM*12.967013075982-AU_BS_QM_GAP*1.289191363060-AU_BS_YHAT_NMK_GAP*0.786599900937-AU_BS_YHAT_DW_GAP*3.593448582921+AU_I_GAP*6.240296825252+AU_BS_PI_GAP*0.012963261464-AU_BS_U_GAP*94.858752352689/100-AU_BS_YHAT_US*115.088559310983/100-AU_PI_US_GAP*1.820790720503-0.023992028999*(AU_PI_M-au_pi_ss)-AU_DPCOM*0.7332508113-(AU_I_US-AU_IBAR_US)`\
(B451) `AU_PDS = AU_HH_OCOR_L-(au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1))-au_tgm_on*au_c_tgm*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-exp(X_AU_RPREF))/AU_HH_YPOT(-1)))-X_AU_PDREF`\
(B452) `AU_FEERW_L = AU_FEERW_L(-1)*au_rho_wdrcap+(1-au_rho_wdrcap)*((1-au_wdn_on)*(AU_WDR_DD-AU_WDR_DD_BAR)+au_wdn_on*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR)-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF)))`\
(B453) `AU_SPR = au_em_s*AU_I_SYS+AU_I_GAP*(1-au_em_s)-(AU_I_US-AU_IBAR_US)-X_AU_SPREF`\
(B454) `AU_I_SYS = AU_U_GAP(-1)*au_taylor_u_r+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_rho*AU_I_SYS(-1)`\
(B455) `AU_PV_PID = AU_BS_G_GAP(-1)*0.071562680483+AU_BS_S_GAP(-1)*0.040101634678/100-AU_BS_S_GAP_LAG(-1)*0.143864614406/100+AU_BS_YHAT_NM(-1)*0.652924298682+AU_BS_QM_GAP(-1)*0.115550508608+AU_BS_YHAT_NMK_GAP(-1)*0.054426004609+AU_BS_YHAT_DW_GAP(-1)*0.385315463554-AU_I_GAP(-1)*0.023401214297+AU_BS_PI_GAP(-1)*0.010569995831+AU_BS_U_GAP(-1)*0.355721859695/100+AU_BS_YHAT_US(-1)*0.095586534056/100-AU_PI_US_GAP(-1)*0.085398297156+0.001170092152*(AU_PI_M(-1)-au_pi_ss)+AU_DPCOM(-1)*0.0453129969`\
(B456) `AU_RUX = AU_PV_I_UIP*(au_ru_k-au_s_uip)-AU_PV_PID*au_ru_k`\
(B457) `AU_SEI_L = AU_SEI_L(-1)*au_em_lk-AU_SPR*au_em_a-au_em_b*(AU_SPR-AU_SPR(-1))`\
(B458) `AU_NFD_L = AU_NFA_BAR(-1)-AU_NFA_GDP(-1)-X_AU_NFREF`\
(B459) `AU_PCIB_L = AU_PCIB_L(-1)*au_pcib_rho+(1-au_pcib_rho)*AU_PCDV_L`\
(B460) `AU_PCDV_L = AU_PCOM_BAR+AU_PCDV_L(-1)-AU_PCOM_BAR(-1)+res_AU_PCDV_L`\
(B461) `AU_ABS_L = AU_ABS_L(-1)*au_ga_rho+(1-au_ga_rho)*au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF)`\
(B462) `AU_OWN_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+100*au_bw_on*AU_PBW_DEV+100*AU_QM_GAP)`\
(B463) `AU_OWN_N = 100*au_phi_fo*((1-au_chi_cit_gos)*(AU_GOS_M-au_delta_k_m*au_owd_on*exp(AU_KM_L(-1)+(AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100))/AU_YEN-AU_VN_M(-1)*au_chi_roy_vn/AU_YEN(-1))-100*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)*(1-AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M))`\
(B464) `AU_TB_EFF = AU_TB_GAP+au_tbn_on*(AU_TBN_GDP-AU_TB_GAP-X_AU_TBNREF)`\
(B465) `AU_KDEEP = AU_YSTAR_L-AU_ELS_L-X_AU_KDREF`\
(B466) `AU_PIW_GAP = res_AU_PIW_GAP+100*(diff(log(AU_W))-diff(AU_PROD_LAB))-(AU_PITAR_DEV+au_piss_au)`\
(B467) `AU_PBW_DEV = AU_PBULK_W-X_AU_PBWREF`\
(B468) `AU_X = AU_X_RES+AU_X_NR+AU_X_AG`\
(B469) `AU_DWH_REAL = AU_NSUP_L+log(AU_VN_DW)-(AU_P_STAR_L+AU_P_C_L+AU_PADJ_C)/100-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L`\
(B470) `AU_IV_AGS = AU_S_AGS-AU_S_AGS(-1)`\
(B471) `AU_NMK_XS = AU_NMK_XS(-1)*au_gn_rho+(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS)*(1-au_gn_rho)`\

</div>

# Variables of the Model of Record

The glossary of every endogenous variable of the model of record, with
its unit class and defining equation, is generated from the compiled
model and is omitted from this abridged version; it is Appendix C of the
full paper. Percent-class objects (rates, inflations) are in percent per
quarter; fraction-class objects (log deviations, gaps) are fractions,
$`0.01`$ being one per cent
(Appendix <a href="#app:solution:units" data-reference-type="ref"
data-reference="app:solution:units">18.3</a>).

# Parameters of the Model of Record

Every parameter of the model of record with its value and provenance
class, generated from the compiled model and the provenance table
(estimated on Australian data, ported from the reference or the class,
calibrated, a launch normalisation, a minted belief loading, or a typed
switch). A value is never transcribed by hand. Each block report prints
the native estimate against every carried value it can test
(Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>–<a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>).

<div id="tab:dd_parameters">

| Parameter | Value | Provenance class | Data-dep. |
|:---|:---|:---|:---|
| Parameter | Value | Provenance class | Data-dep. |
| `au_ibr_on` | 1 | TYPED/SWITCH | new |
| `au_gsc_on` | 1 | TYPED/SWITCH | new |
| `au_wdn_on` | 1 | TYPED/SWITCH | new |
| `au_stc_on` | 1 | TYPED/SWITCH | new |
| `au_frb_on` | 1 | TYPED/SWITCH | new |
| `au_frs_on` | 1 | TYPED/SWITCH | new |
| `au_fr_rho` | 0.775 | PORTED-BY-VALUE (unverified) | new |
| `au_em_lk` | 0.98 | PORTED-BY-VALUE (unverified) | new |
| `au_sp_rho` | 0.4598265416 | ESTIMATED-AU | new |
| `au_pd_on` | 0 | TYPED/SWITCH | new |
| `au_pd_theta` | 1.06434 | CALIBRATED | new |
| `au_wd_on` | 0 | TYPED/SWITCH | new |
| `au_wd_theta` | 0.100268 | CALIBRATED | new |
| `au_em_s` | 1 | TYPED/SWITCH | new |
| `au_ru_on` | 1 | TYPED/SWITCH | new |
| `au_ru_k` | 0.028125 | CALIBRATED | new |
| `au_em_on` | 1 | TYPED/SWITCH | new |
| `au_em_a` | 0 | TYPED/SWITCH | new |
| `au_em_b` | 0 | CALIBRATED | new |
| `au_nfw_on` | 1 | TYPED/SWITCH | new |
| `au_c_nfa` | 0.0197 | CALIBRATED | new |
| `au_cyx_on` | 1 | TYPED/SWITCH | new |
| `au_cyx_y1` | 0.03508065537 | LAUNCH/NORMALISATION | new |
| `au_cyx_y2` | -0.06835658548 | LAUNCH/NORMALISATION | new |
| `au_cyx_p1` | 0.1106075317 | LAUNCH/NORMALISATION | new |
| `au_cyx_p2` | -0.05164341452 | LAUNCH/NORMALISATION | new |
| `au_ags_on` | 1 | TYPED/SWITCH | new |
| `au_ags_d` | 0.480509 | CALIBRATED | new |
| `au_ags_cx` | 0.5120486728 | LAUNCH/NORMALISATION | new |
| `au_hh3_on` | 1 | TYPED/SWITCH | new |
| `au_hh_np` | 1 | TYPED/SWITCH | new |
| `au_hh_gn` | 0.0095 | CALIBRATED | new |
| `au_hh_gi` | 0.0095 | CALIBRATED | new |
| `au_hh_gh` | 0.0095 | CALIBRATED | new |
| `au_hh_sc` | 1.083 | LAUNCH/NORMALISATION | new |
| `au_hh_sih` | 0.168 | LAUNCH/NORMALISATION | new |
| `au_hh_sdiv` | 0.039 | LAUNCH/NORMALISATION | new |
| `au_hh_simp` | 0.124 | LAUNCH/NORMALISATION | new |
| `au_hh_sdw` | 0.171 | LAUNCH/NORMALISATION | new |
| `au_hh_ssup` | 0.1 | CALIBRATED | new |
| `au_hh_dl` | 2.501 | LAUNCH/NORMALISATION | new |
| `au_hh_dd` | 1.429 | LAUNCH/NORMALISATION | new |
| `au_hh_kl` | 0.155 | ESTIMATED-AU | new |
| `au_hh_kd` | 0.121 | ESTIMATED-AU | new |
| `au_hh_nla0` | -1.072 | LAUNCH/NORMALISATION | new |
| `au_hh_ifa0` | 5.006 | LAUNCH/NORMALISATION | new |
| `au_hh_ha0` | 8.654 | LAUNCH/NORMALISATION | new |
| `au_hh_g` | 0.013 | CALIBRATED | new |
| `au_hh_dep` | 0.002 | CALIBRATED | new |
| `au_dis_tax_np` | -0.3586666667 | LAUNCH/NORMALISATION | new |
| `au_feer_qm_on` | 1 | TYPED/SWITCH | new |
| `au_feer_qm` | 0.186 | UNCLASSIFIED | new |
| `au_inv_y_on` | 1 | TYPED/SWITCH | new |
| `au_inv_k_on` | 1 | TYPED/SWITCH | new |
| `au_binv_k` | 0.75 | PORTED-BY-VALUE (unverified) | new |
| `au_inv_kn_on` | 1 | TYPED/SWITCH | new |
| `au_inv_kn` | 1 | TYPED/SWITCH | new |
| `au_uipus_on` | 1 | TYPED/SWITCH | new |
| `au_uip_us_x` | -0.09745761857 | UNCLASSIFIED | new |
| `au_gk_on` | 1 | TYPED/SWITCH | new |
| `au_cwg_on` | 1 | TYPED/SWITCH | new |
| `au_dwi_on` | 1 | TYPED/SWITCH | new |
| `au_w_sav_d` | 0.1329176963 | UNCLASSIFIED | new |
| `au_ihk_on` | 1 | TYPED/SWITCH | new |
| `au_ih_k` | 1.5 | PORTED-BY-VALUE (unverified) | new |
| `au_ry_on` | 1 | TYPED/SWITCH | new |
| `au_cti_on` | 1 | TYPED/SWITCH | new |
| `au_owd_on` | 1 | TYPED/SWITCH | new |
| `au_trx_on` | 1 | TYPED/SWITCH | new |
| `au_hy_on` | 1 | TYPED/SWITCH | new |
| `au_kd_on` | 1 | TYPED/SWITCH | new |
| `au_own_on` | 1 | TYPED/SWITCH | new |
| `au_tbn_on` | 1 | TYPED/SWITCH | new |
| `au_bw_on` | 1 | TYPED/SWITCH | new |
| `au_cei_on` | 1 | TYPED/SWITCH | new |
| `au_yp_on` | 1 | TYPED/SWITCH | new |
| `au_yp_rho` | 0.95 | CALIBRATED | new |
| `au_pcib_theta` | 0.185552 | CALIBRATED | new |
| `au_pcib_rho` | 0.944 | UNCLASSIFIED | new |
| `au_ga_on` | 0 | TYPED/SWITCH | new |
| `au_ga_theta` | 2.15959 | CALIBRATED | new |
| `au_ga_rho` | 0.9 | CALIBRATED | new |
| `au_ga_sh` | 0.2233 | CALIBRATED | new |
| `au_gn_on` | 1 | TYPED/SWITCH | new |
| `au_gn_rho` | 0.95 | ESTIMATED-AU | new |
| `au_gm_on` | 1 | TYPED/SWITCH | new |
| `au_rkb_wcash` | 0.25 | PORTED-BY-VALUE (unverified) | new |
| `au_c_tgm` | 0 | TYPED/SWITCH | new |
| `au_dwei_on` | 1 | TYPED/SWITCH | new |
| `au_cty_on` | 1 | TYPED/SWITCH | new |
| `au_ctw_on` | 0 | TYPED/SWITCH | new |
| `au_tgm_res` | 0.5146111235 | PORTED-BY-VALUE (unverified) | new |
| `au_tgm_on` | 1 | TYPED/SWITCH | new |
| `au_c_tg` | 1 | TYPED/SWITCH | no |
| `au_tg_res` | 0.2196231544 | ESTIMATED-AU | yes |
| `au_tg_rp0` | 0.8451402223 | LAUNCH/NORMALISATION | yes |
| `au_nlive` | 1 | TYPED/SWITCH | no |
| `au_n_mkt_w` | 1 | TYPED/SWITCH | no |
| `au_n_rw` | 0 | ESTIMATED-AU | yes |
| `a_yh_u` | 0 | ESTIMATED-AU | yes |
| `a_yh_y` | 0 | ESTIMATED-AU | yes |
| `alpha_c_wb` | 0.18 | PORTED | no |
| `alpha_tau` | 0.05 | PORTED | no |
| `au_a3_nem` | 0.1762 | PORTED | no |
| `au_a_d2y_to` | 0.1 | PORTED | no |
| `au_a_to_ph` | 0.5 | PORTED | no |
| `au_a_to_r` | 0.5 | PORTED | no |
| `au_a_to_stamp` | 1.5 | PORTED | no |
| `au_alpha_bG_y` | 0 | CALIBRATED | yes |
| `au_alpha_fw_i` | 0 | PORTED | yes |
| `au_alpha_fw_y` | 0.1 | PORTED | no |
| `au_alpha_h_y` | 0.09126630135 | CALIBRATED | yes |
| `au_alpha_i_us` | 1.5 | CALIBRATED | yes |
| `au_alpha_lev_y` | 0.4971 | PORTED | no |
| `au_alpha_lfp_u` | -0.15 | PORTED | no |
| `au_alpha_pg` | 0.8311605313 | CALIBRATED | yes |
| `au_alpha_ph_hd` | 0.5245542775 | ESTIMATED-AU | yes |
| `au_alpha_ph_r` | -0.47 | ESTIMATED-AU | yes |
| `au_alpha_ph_y` | 0 | PORTED | no |
| `au_alpha_pib` | 0.3009848206 | ESTIMATED-AU | yes |
| `au_alpha_pih` | 0.4215209066 | ESTIMATED-AU | yes |
| `au_alpha_tr_payg` | 0 | CALIBRATED | yes |
| `au_alpha_tr_tauG` | 0.7430367505 | LAUNCH/NORMALISATION | yes |
| `au_alpha_tr_u` | 0.3 | PORTED | no |
| `au_alpha_wth_payg` | -0.4 | PORTED | no |
| `au_b_cn_pcom` | 1.0014 | PORTED | no |
| `au_b_ecm_pc` | 0.06283655197 | ESTIMATED-AU | yes |
| `au_b_ecm_pib` | 0.1910187569 | ESTIMATED-AU | yes |
| `au_b_ecm_pih` | 0.07 | CALIBRATED | no |
| `au_b_ig` | 0.4347943219 | ESTIMATED-AU | yes |
| `au_b_us_pcom` | 0.2895 | PORTED | no |
| `au_b_xres` | 0 | PORTED | no |
| `au_beta1_tp` | 0 | PORTED | no |
| `au_beta2_tp` | 0.3 | PORTED | no |
| `au_beta_dw_c` | 0.053 | PORTED | no |
| `au_beta_fp` | 0.9253 | PORTED | no |
| `au_beta_i_us` | 0.2108464131 | ESTIMATED-AU | yes |
| `au_beta_nmk_c` | -0.2555198152 | ESTIMATED-AU | yes |
| `au_beta_nmk_xed` | 0.08 | PORTED | no |
| `au_beta_pcmf_com` | 0.1 | PORTED | no |
| `au_beta_pcmf_us` | 1 | PORTED | no |
| `au_beta_pib_m` | 0.1502686983 | ESTIMATED-AU | yes |
| `au_beta_pih_m` | 0 | CALIBRATED | yes |
| `au_binv_df` | 0.7762 | UNCLASSIFIED | new |
| `au_binv_hat_w` | 1 | TYPED/SWITCH | no |
| `au_binv_kacc` | 0 | ESTIMATED-AU | yes |
| `au_binv_scale` | 1 | TYPED/SWITCH | no |
| `au_binv_tar_const` | -4.902499194 | LAUNCH/NORMALISATION | yes |
| `au_c_dep` | 0 | CALIBRATED | yes |
| `au_c_dsr` | 0 | CALIBRATED | yes |
| `au_c_pvtax` | 0 | TYPED/SWITCH | new |
| `au_c_share_sav` | 0.826 | PORTED | no |
| `au_c_trwb` | 0 | CALIBRATED | yes |
| `au_c_tw_i` | -0.01145584726 | CALIBRATED | no |
| `au_c_tw_i_live` | -0.01145584726 | CALIBRATED | no |
| `au_c_tw_pi` | 0.01145584726 | UNCLASSIFIED | no |
| `au_c_tw_pi_live` | 0.01145584726 | UNCLASSIFIED | no |
| `au_c_tw_yh` | 1 | TYPED/SWITCH | no |
| `au_c_w` | 0.1 | PORTED | yes |
| `au_ces_alpha` | 0.35 | PORTED-BY-VALUE (unverified) | no |
| `au_ces_gamma_l` | -2.46984952 | ESTIMATED-AU | yes |
| `au_ces_kl0_nm` | -0.8506122986 | ESTIMATED-AU | yes |
| `au_ces_sigma` | 0.5366 | PORTED-BY-VALUE (unverified) | no |
| `au_chi_cit_gos` | 0.1207927349 | LAUNCH/NORMALISATION | yes |
| `au_chi_csup` | 1 | PORTED | no |
| `au_chi_gnmk` | 1 | PORTED | no |
| `au_chi_ivm` | 1 | PORTED | no |
| `au_chi_ivmcap` | 1 | PORTED | no |
| `au_chi_nfa_i` | 0.5 | PORTED | no |
| `au_chi_roy_vn` | 0.09883041949 | LAUNCH/NORMALISATION | yes |
| `au_chi_wdrcap` | 1 | PORTED | no |
| `au_chi_xdd` | 1 | PORTED | no |
| `au_chi_xsup` | 1 | PORTED | no |
| `au_cit_ygap` | 0 | CALIBRATED | yes |
| `au_consumption_tar_const` | -0.6367169056 | LAUNCH/NORMALISATION | yes |
| `au_cpi_trad_w` | 0.35 | PORTED-BY-VALUE (unverified) | no |
| `au_cpi_w_en` | 0.07 | PORTED-BY-VALUE (unverified) | no |
| `au_cpi_w_food` | 0.17 | PORTED-BY-VALUE (unverified) | no |
| `au_cpi_w_rent` | 0.065 | PORTED-BY-VALUE (unverified) | no |
| `au_d2y_ss` | 5.9098 | PORTED | no |
| `au_delta_h` | 0.00718 | PORTED | no |
| `au_delta_k` | 0.0134 | PORTED | no |
| `au_delta_k_g` | 0.01229 | PORTED | no |
| `au_delta_k_m` | 0.0154 | PORTED | no |
| `au_delta_trad_pcom` | 0.15 | PORTED | no |
| `au_delta_trad_pm` | 0.85 | PORTED | no |
| `au_delta_trad_s` | 0.1 | PORTED | no |
| `au_dep2y_ss` | 3.1939 | PORTED | no |
| `au_dis_tax` | -0.39678511 | LAUNCH/NORMALISATION | new |
| `au_dwl_scale` | 1 | TYPED/SWITCH | no |
| `au_dwl_tar_const` | -5.26734662 | LAUNCH/NORMALISATION | yes |
| `au_ecm_pac_binv` | 0.07 | ESTIMATED-AU | yes |
| `au_ecm_pac_consumption` | 0.12 | CALIBRATED | yes |
| `au_ecm_pac_g` | 0.05 | PORTED-BY-VALUE (unverified) | no |
| `au_ecm_pac_ih` | 0.15 | ESTIMATED-AU | yes |
| `au_ecm_pac_l` | 0.3 | CALIBRATED | new |
| `au_ecm_pac_m` | 0.1515060431 | ESTIMATED-AU | yes |
| `au_ecm_pac_mining` | 0.03 | CALIBRATED | yes |
| `au_ecm_pac_pq` | 0.05 | CALIBRATED | yes |
| `au_ecm_pac_w` | 0 | CALIBRATED | yes |
| `au_ecm_pac_x` | 0.1853035248 | ESTIMATED-AU | yes |
| `au_ecm_xag` | 0.1017583881 | ESTIMATED-AU | new |
| `au_ecm_xres` | 0.7221887069 | ESTIMATED-AU | yes |
| `au_elsqmt_launch` | 9.052780035 | LAUNCH/NORMALISATION | yes |
| `au_en_ecm` | 0.0317 | PORTED-BY-VALUE (unverified) | no |
| `au_en_omega` | 0.3656 | PORTED-BY-VALUE (unverified) | no |
| `au_en_rho` | 0.1518 | PORTED-BY-VALUE (unverified) | no |
| `au_eta_xm` | 1 | PORTED | no |
| `au_exp_tar_const` | 3.245915146 | LAUNCH/NORMALISATION | yes |
| `au_fisc_tar_const` | -1.6743985 | LAUNCH/NORMALISATION | yes |
| `au_food_ecm` | 0.0695 | PORTED-BY-VALUE (unverified) | no |
| `au_food_omega` | 0 | CALIBRATED | no |
| `au_food_rho` | 0.3667 | PORTED-BY-VALUE (unverified) | no |
| `au_fw_vb` | -0.08938 | CALIBRATED | new |
| `au_fw_ve` | -0.23128 | CALIBRATED | new |
| `au_g_c` | 0.5536810776 | CALIBRATED | yes |
| `au_g_g` | 0.5536810776 | CALIBRATED | yes |
| `au_g_ib` | 0.5536810776 | CALIBRATED | yes |
| `au_g_ih` | 0.5536810776 | CALIBRATED | yes |
| `au_g_km` | 0.5536810776 | CALIBRATED | yes |
| `au_g_m` | 0.5536810776 | CALIBRATED | yes |
| `au_g_pac_L1` | 0 | CALIBRATED | no |
| `au_g_pop` | 0.35 | PORTED | no |
| `au_g_share` | 1 | TYPED/SWITCH | no |
| `au_g_x` | 0.5536810776 | CALIBRATED | yes |
| `au_g_y` | 0.5536810776 | CALIBRATED | yes |
| `au_gamma_m_e_w` | -0.01499178591 | ESTIMATED-AU | yes |
| `au_gamma_m_ne_w` | -0.7935240865 | ESTIMATED-AU | yes |
| `au_gamma_yed_w` | 0.3 | PORTED | no |
| `au_gosm_y0` | 0.04798711739 | LAUNCH/NORMALISATION | yes |
| `au_gstpt_lr` | 1 | CALIBRATED | new |
| `au_gstpt_sr` | 0.3994415053 | ESTIMATED-AU | new |
| `au_hh_cor_pac_L1` | 0.01 | PORTED-BY-VALUE (unverified) | no |
| `au_hh_ypot` | 1 | TYPED/SWITCH | no |
| `au_hrs_scale` | 1 | TYPED/SWITCH | new |
| `au_hrs_tar_const` | 0.00436612734 | LAUNCH/NORMALISATION | new |
| `au_hyst_lam` | 0 | PORTED | no |
| `au_i_ss` | 1.0491 | PORTED | no |
| `au_ib_m_kgap` | 0.05440391522 | ESTIMATED-AU | new |
| `au_ib_m_pac_L1` | 0.1970299673 | ESTIMATED-AU | yes |
| `au_ib_m_pcom_sr` | 0.3146040316 | ESTIMATED-AU | yes |
| `au_ib_nm_pac_L1` | 0.33 | PORTED-BY-VALUE (unverified) | no |
| `au_ib_nm_pac_L2` | 0.11 | PORTED-BY-VALUE (unverified) | no |
| `au_ibm_cf_load` | 1.9898 | PORTED-BY-VALUE (unverified) | no |
| `au_ibm_leff` | 1 | TYPED/SWITCH | no |
| `au_ig_tar_const` | 0.2514800509 | LAUNCH/NORMALISATION | yes |
| `au_ih_ceg` | 0.5481 | PORTED-BY-VALUE (unverified) | no |
| `au_ih_dy` | 0 | TYPED/SWITCH | no |
| `au_ih_hat_i` | -0.015613472 | CALIBRATED | yes |
| `au_ih_hat_pi` | 0.015613472 | CALIBRATED | yes |
| `au_ih_hat_rho` | 0.699 | PORTED-BY-VALUE (unverified) | no |
| `au_ih_hat_w` | 1 | TYPED/SWITCH | no |
| `au_ih_hat_y` | 0.301 | PORTED-BY-VALUE (unverified) | no |
| `au_ih_pac_L1` | 0.2 | ESTIMATED-AU | yes |
| `au_ih_pop` | 1 | TYPED/SWITCH | no |
| `au_ih_ygap_sr` | 0.2179 | PORTED-BY-VALUE (unverified) | no |
| `au_imp_tar_const` | -0.5264170536 | LAUNCH/NORMALISATION | yes |
| `au_iss_dom` | 1.0491 | PORTED-BY-VALUE (unverified) | no |
| `au_iss_us` | 0.625 | PORTED-BY-VALUE (unverified) | no |
| `au_kappa_debt` | 0.2016 | PORTED | yes |
| `au_kappa_dsr_d2y` | 0.05 | PORTED | no |
| `au_kappa_fw` | 0.5129 | PORTED | yes |
| `au_kappa_ib_y` | 0.06 | PORTED | no |
| `au_kappa_ihq` | 0 | PORTED | yes |
| `au_kappa_lev_bbb` | 0.0191 | PORTED | no |
| `au_kappa_lev_lb` | 0.0115 | PORTED | no |
| `au_kappa_nwy` | 0.6887 | UNCLASSIFIED | new |
| `au_kappa_ph` | 0.6887 | PORTED | yes |
| `au_kappa_pi_us` | 0.0131 | PORTED | no |
| `au_kappa_qh` | 1 | TYPED/SWITCH | no |
| `au_kappa_qk_g` | 0.1079 | PORTED | no |
| `au_kappa_qk_m` | 0.51 | PORTED | no |
| `au_kappa_wG_stab` | 0.25 | PORTED | no |
| `au_kappa_xq` | 0.24 | PORTED | no |
| `au_km_tgap_c` | -3.672111189 | LAUNCH/NORMALISATION | new |
| `au_l_dpop_rho` | 0.5579 | PORTED-BY-VALUE (unverified) | new |
| `au_l_dy` | 0.2313605527 | UNCLASSIFIED | new |
| `au_l_hat_pop` | 1 | TYPED/SWITCH | new |
| `au_l_hat_rho` | 0.743 | PORTED-BY-VALUE (unverified) | new |
| `au_l_hat_w` | 1 | TYPED/SWITCH | new |
| `au_l_hat_y` | 0.257 | PORTED-BY-VALUE (unverified) | new |
| `au_l_pac_L1` | 0.4 | CALIBRATED | new |
| `au_l_pac_L2` | -0.0048 | PORTED-BY-VALUE (unverified) | new |
| `au_l_pac_L3` | 0.0201 | PORTED-BY-VALUE (unverified) | new |
| `au_l_ygap_sr` | -0.03962264151 | UNCLASSIFIED | new |
| `au_lam_ibar_dom` | 0.985 | PORTED-BY-VALUE (unverified) | no |
| `au_lam_ibarus` | 0.985 | PORTED-BY-VALUE (unverified) | no |
| `au_lam_pibarus` | 0.93 | PORTED-BY-VALUE (unverified) | no |
| `au_lambda_h` | 0.1 | PORTED | no |
| `au_lambda_iv` | 0.2553 | PORTED | no |
| `au_lambda_pcom` | 0.1 | PORTED | no |
| `au_lambda_ph` | 0.1129261578 | ESTIMATED-AU | yes |
| `au_lambda_pi_us` | 0.6529 | PORTED | no |
| `au_lambda_pibar` | 0.93 | PORTED | no |
| `au_lambda_q_us` | 0.8057 | PORTED | no |
| `au_lambda_yed` | 0.5 | PORTED | no |
| `au_ldsh_c` | 0.5131994493 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_gc` | 0.2282929284 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_gi` | 0.03987641913 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_ibm` | 0.02823188141 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_ibt` | 0.1515369763 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_ih` | 0.05445049831 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_m` | 0.2418833931 | LAUNCH/NORMALISATION | yes |
| `au_ldsh_x` | 0.1018605578 | LAUNCH/NORMALISATION | yes |
| `au_lfpstar_rho` | 0.97 | PORTED | no |
| `au_lh_anchor` | 1.6674 | UNCLASSIFIED | no |
| `au_m9b_lvl` | -101.0520654 | UNCLASSIFIED | new |
| `au_m_abs` | 1 | TYPED/SWITCH | no |
| `au_m_cnr` | 0.5835930994 | PORTED | no |
| `au_m_crent` | 0.1438065285 | PORTED | no |
| `au_m_g` | 0.3108864565 | PORTED | no |
| `au_m_gi` | 0.6866271889 | PORTED | no |
| `au_m_ib` | 0.6253091593 | PORTED | no |
| `au_m_ih` | 0.7669698624 | PORTED | no |
| `au_m_pac_L1` | 0.1454836544 | ESTIMATED-AU | yes |
| `au_m_xag` | 0.3326069611 | PORTED | no |
| `au_m_xoth` | 0.6456148136 | PORTED | no |
| `au_m_xres` | 0.1761295665 | PORTED | no |
| `au_mining_tar_const` | -5.433432842 | LAUNCH/NORMALISATION | yes |
| `au_mn_xres_c` | 0.735062 | PORTED | no |
| `au_mnio_c` | 0.010275 | UNCLASSIFIED | no |
| `au_mnio_gc` | 0.00617 | PORTED-BY-VALUE (unverified) | no |
| `au_mnio_gi` | 0.020905 | PORTED-BY-VALUE (unverified) | no |
| `au_mnio_ibx` | 0.024843 | PORTED-BY-VALUE (unverified) | no |
| `au_mnio_ih` | 0.01996 | PORTED-BY-VALUE (unverified) | no |
| `au_mnio_xag` | 0.009578 | LAUNCH/NORMALISATION | new |
| `au_mnio_xnr` | 0.059702 | ESTIMATED-AU | yes |
| `au_n_cnr` | 0.09268101196 | LAUNCH/NORMALISATION | yes |
| `au_n_crent` | 0.001526014169 | LAUNCH/NORMALISATION | yes |
| `au_n_gi` | 0.01506971382 | LAUNCH/NORMALISATION | yes |
| `au_n_ib` | 0.01583734903 | LAUNCH/NORMALISATION | yes |
| `au_n_ih` | 0.01227894385 | LAUNCH/NORMALISATION | yes |
| `au_n_q_ag` | 0.25 | PORTED | no |
| `au_n_q_m` | 0.2414 | PORTED | no |
| `au_n_q_nmk` | 0.2538 | PORTED | no |
| `au_n_xag` | 0.005606326374 | LAUNCH/NORMALISATION | new |
| `au_n_xoth` | 0.05870080166 | LAUNCH/NORMALISATION | yes |
| `au_n_xres` | 0.005336947218 | LAUNCH/NORMALISATION | yes |
| `au_nfa_reval` | 0.45 | PORTED | no |
| `au_o_cst_c` | 0.01780933755 | PORTED | no |
| `au_o_cst_g` | 0.0233138142 | PORTED | no |
| `au_o_cst_ib` | 0.2256771615 | PORTED | no |
| `au_o_cst_x` | 0.02629692598 | PORTED | no |
| `au_o_gds_c` | 0.06100255933 | PORTED | no |
| `au_o_gds_g` | 0.02905516757 | PORTED | no |
| `au_o_gds_ib` | 0.07492208396 | PORTED | no |
| `au_o_gds_x` | 0.06618787144 | PORTED | no |
| `au_o_svc_c` | 0.4091047544 | PORTED | no |
| `au_o_svc_g` | 0.2585174747 | PORTED | no |
| `au_o_svc_ib` | 0.3247099139 | PORTED | no |
| `au_o_svc_x` | 0.2982955245 | PORTED | no |
| `au_od_rent` | 0.8115301169 | UNCLASSIFIED | no |
| `au_omega_coe` | 0.15 | PORTED | no |
| `au_omega_dep` | 0.7 | PORTED | no |
| `au_omega_lh` | 1 | PORTED | no |
| `au_omega_pibar` | 0.3 | PORTED | no |
| `au_pc_alpha` | 0.3180853933 | ESTIMATED-AU | new |
| `au_pc_en` | 0.0464701453 | ESTIMATED-AU | new |
| `au_pc_food` | 0.09493226367 | ESTIMATED-AU | new |
| `au_pc_lvl0` | -2.390141789 | LAUNCH/NORMALISATION | yes |
| `au_pc_rho` | 0.09460468712 | ESTIMATED-AU | yes |
| `au_pc_sm` | 0.02081578454 | ESTIMATED-AU | new |
| `au_pc_wdw` | 0.17655 | LAUNCH/NORMALISATION | new |
| `au_pc_wl` | 0.229063 | LAUNCH/NORMALISATION | new |
| `au_pc_wn` | 0.079612 | LAUNCH/NORMALISATION | new |
| `au_pcom_aud_norm` | -0.5369395143 | LAUNCH/NORMALISATION | new |
| `au_pcom_norm` | -1.242987274 | LAUNCH/NORMALISATION | yes |
| `au_pg_eff_on` | 1 | TYPED/SWITCH | new |
| `au_phi_db` | 0.3 | PORTED | no |
| `au_phi_df` | 0.15 | PORTED | no |
| `au_phi_fo` | 0.7 | PORTED | no |
| `au_phi_lfp` | 0.5 | PORTED | no |
| `au_phi_mcapex_dom` | 0.6253091593 | PORTED | no |
| `au_phi_mcapex_nmk` | 0.01583734903 | LAUNCH/NORMALISATION | yes |
| `au_phi_msub` | 1 | PORTED | no |
| `au_phi_w_pdw` | 0 | CALIBRATED | yes |
| `au_pi_ss` | 0.625 | CALIBRATED | no |
| `au_pib_wq` | 0.678 | PORTED | no |
| `au_pih_wq` | 0.9626 | PORTED | no |
| `au_piss_au` | 0.625 | PORTED | no |
| `au_piss_us` | 0.5 | PORTED | no |
| `au_pme_w` | 0.8 | PORTED-BY-VALUE (unverified) | no |
| `au_pmne_alpha` | 0.2062416673 | ESTIMATED-AU | yes |
| `au_pmne_ecm` | 0.1567377033 | ESTIMATED-AU | yes |
| `au_pmne_rho` | 0.138003825 | ESTIMATED-AU | yes |
| `au_pmne_sr` | 0.6379251761 | ESTIMATED-AU | yes |
| `au_pmne_w` | 0.44 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_c0` | 7.75569293 | ESTIMATED-AU | new |
| `au_pq_hat_gst` | 0 | CALIBRATED | yes |
| `au_pq_hat_i` | -0.021 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_pi` | 0.007 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_rho` | 0.334 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_tw` | 0.01 | CALIBRATED | no |
| `au_pq_hat_u` | -0.021 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_w` | 0.4367 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_y` | 0.043 | CALIBRATED | no |
| `au_pq_pac_L1` | 0.5846636937 | ESTIMATED-AU | yes |
| `au_pq_pitar` | 0.3820841307 | LAUNCH/NORMALISATION | new |
| `au_pq_rer` | 0.001299961195 | ESTIMATED-AU | yes |
| `au_pq_uck_sr` | 0.001878 | UNCLASSIFIED | no |
| `au_pq_ulc_sr` | 0 | CALIBRATED | yes |
| `au_pq_ygap_sr` | 0.154373928 | UNCLASSIFIED | no |
| `au_pqm_alpha0` | 1.023674383 | CALIBRATED | yes |
| `au_pqm_alpha1` | -0.02224649101 | CALIBRATED | yes |
| `au_pqm_rho` | 0.2226 | PORTED-BY-VALUE (unverified) | no |
| `au_prod_pub` | 0 | PORTED | no |
| `au_prop_launch` | -4.676316665 | LAUNCH/NORMALISATION | yes |
| `au_psi_iv` | 0.1978 | PORTED | no |
| `au_psi_qm` | 0 | PORTED | no |
| `au_psi_qm_wd` | 0.1987 | PORTED | no |
| `au_pxa_c0` | 0.5452679564 | ESTIMATED-AU | new |
| `au_pxa_c1` | -0.2740660983 | ESTIMATED-AU | new |
| `au_pxa_ecm` | 0.4056870984 | ESTIMATED-AU | new |
| `au_pxa_f0` | 0.193666206 | ESTIMATED-AU | new |
| `au_pxa_rho` | 0.2725326881 | ESTIMATED-AU | new |
| `au_pxa_wc` | 0.3733136265 | ESTIMATED-AU | new |
| `au_pxa_wf` | 0.5588491598 | ESTIMATED-AU | new |
| `au_pxn_c0` | 0.2179053614 | ESTIMATED-AU | new |
| `au_pxn_ecm` | 0.07484412862 | ESTIMATED-AU | new |
| `au_pxn_f0` | 0.03179368913 | ESTIMATED-AU | new |
| `au_pxn_m0` | 0.0998637643 | ESTIMATED-AU | new |
| `au_pxn_rho` | 0.0562477705 | ESTIMATED-AU | new |
| `au_pxn_wc` | 0.2803407809 | ESTIMATED-AU | new |
| `au_pxn_wf` | 0.1347728077 | ESTIMATED-AU | new |
| `au_pxn_wm` | 0.102567822 | ESTIMATED-AU | new |
| `au_pxr_b0` | 0.6237535656 | ESTIMATED-AU | new |
| `au_pxr_b1` | -0.2234254202 | ESTIMATED-AU | new |
| `au_pxr_ecm` | 0.07553767304 | ESTIMATED-AU | new |
| `au_pxr_rho` | 0.3578940777 | ESTIMATED-AU | new |
| `au_pxr_wb` | 0.9021184411 | ESTIMATED-AU | new |
| `au_q_gap_launch` | 0.8516215805 | LAUNCH/NORMALISATION | yes |
| `au_qm_els0` | 9.052780035 | UNCLASSIFIED | yes |
| `au_rho_abs` | 0.9 | PORTED | no |
| `au_rho_ag` | 0.6766 | PORTED | no |
| `au_rho_bbb` | 0.7611 | PORTED | no |
| `au_rho_blr` | 0.9 | PORTED | no |
| `au_rho_cg` | 0.975 | CALIBRATED | yes |
| `au_rho_cn` | 0.365 | PORTED | no |
| `au_rho_coe` | 0.92 | PORTED | no |
| `au_rho_cp` | 0.85 | PORTED | no |
| `au_rho_d2y` | 0.68 | PORTED | no |
| `au_rho_dep_inc` | 0.2897 | PORTED | no |
| `au_rho_dsr` | 0.2897 | PORTED | no |
| `au_rho_dw` | 0.945 | PORTED | no |
| `au_rho_h` | 0.8228272249 | ESTIMATED-AU | yes |
| `au_rho_hd` | 0.714 | PORTED | no |
| `au_rho_i_asset` | 0.983 | PORTED | no |
| `au_rho_idep` | 0.8 | PORTED | no |
| `au_rho_ig` | -0.1368220165 | ESTIMATED-AU | yes |
| `au_rho_lb` | 0.7997 | PORTED | no |
| `au_rho_lev` | 0.934 | PORTED | no |
| `au_rho_lfp` | 0.85 | PORTED | no |
| `au_rho_lh` | 0.7917 | PORTED | no |
| `au_rho_mapi` | 0.85 | PORTED | no |
| `au_rho_mapu` | 0.8 | PORTED | no |
| `au_rho_nmk` | 0.1363537337 | ESTIMATED-AU | yes |
| `au_rho_nt` | 0.95 | PORTED | no |
| `au_rho_pcom` | 0.3839 | PORTED | no |
| `au_rho_pdw` | 0.590576974 | ESTIMATED-AU | yes |
| `au_rho_pg` | 0 | PORTED | no |
| `au_rho_ph` | 0.5049633886 | ESTIMATED-AU | yes |
| `au_rho_pib` | 0.2322149442 | ESTIMATED-AU | yes |
| `au_rho_pih` | 0.318142553 | ESTIMATED-AU | yes |
| `au_rho_qm` | 0.6352 | PORTED | no |
| `au_rho_stab_1` | 0.1 | PORTED | no |
| `au_rho_stab_2` | 0.1 | PORTED | no |
| `au_rho_tau_CIT` | 0.94 | PORTED | no |
| `au_rho_tau_stamp` | 0.95 | PORTED | no |
| `au_rho_to` | 0.75 | PORTED | no |
| `au_rho_tp` | 0.8807 | PORTED | no |
| `au_rho_tr` | 0.5 | PORTED | no |
| `au_rho_uc_tr` | 0.95 | PORTED | no |
| `au_rho_ustar` | 0.97 | PORTED | no |
| `au_rho_ustp` | 0.9 | PORTED | no |
| `au_rho_wdrcap` | 0.9 | PORTED | no |
| `au_rho_wealth_smooth` | 0.98 | PORTED | no |
| `au_rho_wlth` | 0 | PORTED | yes |
| `au_rho_wm` | 0.7056 | PORTED | no |
| `au_rho_wnmk` | 0.1957 | PORTED | no |
| `au_rho_ynm` | 0.3 | PORTED | no |
| `au_rhoh_star` | 0.9 | PORTED-BY-VALUE (unverified) | no |
| `au_rkb_ar_L1` | 0.8907411806 | ESTIMATED-AU | yes |
| `au_rkb_cgk` | 0.1077947513 | LAUNCH/NORMALISATION | yes |
| `au_rkb_cit` | 0.386137525 | LAUNCH/NORMALISATION | yes |
| `au_rkb_fisher` | 0.1092588194 | ESTIMATED-AU | yes |
| `au_rkb_i10y` | 0.1092588194 | CALIBRATED | yes |
| `au_rkb_rpk` | 0.2702962675 | LAUNCH/NORMALISATION | yes |
| `au_rpk_launch` | -0.06072054804 | LAUNCH/NORMALISATION | yes |
| `au_rs0` | 0.2681693475 | LAUNCH/NORMALISATION | yes |
| `au_s_crent` | 0.217552 | PORTED | no |
| `au_s_div_cst` | 0.129752 | PORTED | no |
| `au_s_div_gds` | 0.138829 | PORTED | no |
| `au_s_div_svc` | 0.731419 | PORTED | no |
| `au_s_fw` | 0.0625 | PORTED | no |
| `au_s_mom` | 0.2215124613 | ESTIMATED-AU | new |
| `au_s_nfa` | 0 | CALIBRATED | yes |
| `au_s_pi` | 0 | ESTIMATED-AU | yes |
| `au_s_rent_m` | 0.5 | PORTED | no |
| `au_s_rho` | 0.775 | PORTED-BY-VALUE (unverified) | no |
| `au_s_tot` | 3 | UNCLASSIFIED | no |
| `au_s_uip` | 0.0185 | CALIBRATED | no |
| `au_sh_dist0` | 0.4611150382 | UNCLASSIFIED | yes |
| `au_share_n_ag` | 0.02918777641 | LAUNCH/NORMALISATION | yes |
| `au_share_n_m` | 0.01525473486 | LAUNCH/NORMALISATION | yes |
| `au_share_n_nmk` | 0.3065984157 | LAUNCH/NORMALISATION | yes |
| `au_she_gx0` | 0.2743876716 | LAUNCH/NORMALISATION | yes |
| `au_spread_lh` | 0.6183 | PORTED | no |
| `au_tauG_ygap` | 0.05 | PORTED | no |
| `au_tau_G_ss` | 0.065 | PORTED | no |
| `au_tau_gst_rho` | 0.9 | PORTED-BY-VALUE (unverified) | no |
| `au_tau_gst_y` | 0 | CALIBRATED | yes |
| `au_taylor_pi_r` | 0.08154120483 | ESTIMATED-AU | yes |
| `au_taylor_rho` | 0.92 | CALIBRATED | yes |
| `au_taylor_u_r` | -0.0273056 | CALIBRATED | no |
| `au_theta_dem` | 0 | PORTED | no |
| `au_theta_feer` | 0.5894640047 | UNCLASSIFIED | no |
| `au_theta_fw` | 0.05 | PORTED | no |
| `au_theta_kq` | 0.8255384615 | PORTED | no |
| `au_theta_nfa` | 0.0118 | PORTED | yes |
| `au_theta_rer_com` | 0.214 | PORTED | no |
| `au_theta_stamp` | 2 | PORTED | no |
| `au_theta_tilt` | 0.05 | PORTED | no |
| `au_theta_uc` | 4 | PORTED | no |
| `au_theta_wm` | 0.0013 | PORTED | no |
| `au_theta_yed` | 0.4286 | PORTED | no |
| `au_tlsp_cnr` | 0.096257 | LAUNCH/NORMALISATION | new |
| `au_tlsp_crent` | 0.019415 | LAUNCH/NORMALISATION | new |
| `au_tlsp_gc` | 0.006683 | UNCLASSIFIED | no |
| `au_tlsp_gi` | 0.011075 | UNCLASSIFIED | no |
| `au_tlsp_ibx` | 0.071871 | UNCLASSIFIED | no |
| `au_tlsp_ih` | 0.124604 | UNCLASSIFIED | no |
| `au_tlsp_inv` | -0.030399 | UNCLASSIFIED | no |
| `au_tlsp_x` | 0.012926 | UNCLASSIFIED | no |
| `au_tp_ss` | 0.3 | PORTED | no |
| `au_u_star_ss` | 4.5 | PORTED | no |
| `au_uc_k_ss` | 2.473908 | PORTED | no |
| `au_vnm_y0` | 0.0584830657 | LAUNCH/NORMALISATION | yes |
| `au_w_F_ss` | -7 | PORTED | no |
| `au_w_G_ss` | -0.9 | PORTED | no |
| `au_w_N_ss` | 0 | PORTED | no |
| `au_w_ag_x` | 0.7 | CALIBRATED | new |
| `au_w_anchor` | 0.72 | LAUNCH/NORMALISATION | yes |
| `au_w_bG_cit` | 0.2 | PORTED | no |
| `au_w_bG_payg` | 0.47 | PORTED | no |
| `au_w_c` | 0.55 | PORTED | no |
| `au_w_gc` | 0.2 | PORTED | no |
| `au_w_gi` | 0.04 | PORTED | no |
| `au_w_hom` | 1 | TYPED/SWITCH | no |
| `au_w_ib` | 0.13 | PORTED | no |
| `au_w_ib_m` | 0.21 | PORTED | no |
| `au_w_ih` | 0.06 | PORTED | no |
| `au_w_index` | 0.14 | CALIBRATED | new |
| `au_w_kappa` | 917.0283153 | ESTIMATED-AU | yes |
| `au_w_m` | 0.23 | PORTED | no |
| `au_w_m_e` | 0.07890413636 | ESTIMATED-AU | yes |
| `au_w_m_ne` | 0.9210958636 | ESTIMATED-AU | yes |
| `au_w_nm_g` | 0.577098 | PORTED | no |
| `au_w_pac_L1` | 0.14 | CALIBRATED | yes |
| `au_w_prod_sr` | 0.86 | LAUNCH/NORMALISATION | yes |
| `au_w_prod_tr` | 1 | TYPED/SWITCH | no |
| `au_w_qn_ag` | 0.0213 | PORTED | no |
| `au_w_qn_m` | 0.118 | PORTED | no |
| `au_w_qn_nm` | 0.583 | PORTED | no |
| `au_w_qn_nmk` | 0.1849 | PORTED | no |
| `au_w_rw_gap` | 0 | CALIBRATED | yes |
| `au_w_sav_l` | 0.896 | PORTED | no |
| `au_w_sav_p` | 0.132 | PORTED | no |
| `au_w_sav_t` | 0.154 | PORTED | no |
| `au_w_ttb10` | 0.066238 | PORTED | no |
| `au_w_ttb11` | 0.054789 | PORTED | no |
| `au_w_ttb12` | 0.045141 | PORTED | no |
| `au_w_ttb13` | 0.037077 | PORTED | no |
| `au_w_ttb14` | 0.030377 | PORTED | no |
| `au_w_ttb15` | 0.024836 | PORTED | no |
| `au_w_ttb16` | 0.02027 | PORTED | no |
| `au_w_ttb4` | 0.155344 | PORTED | no |
| `au_w_ttb5` | 0.147789 | PORTED | no |
| `au_w_ttb6` | 0.130844 | PORTED | no |
| `au_w_ttb7` | 0.112481 | PORTED | no |
| `au_w_ttb8` | 0.095147 | PORTED | no |
| `au_w_ttb9` | 0.079667 | PORTED | no |
| `au_w_x` | 0.25 | PORTED | no |
| `au_w_x_ag_val` | 0.040509 | PORTED | no |
| `au_w_x_res` | 0.515788 | PORTED | no |
| `au_wage_mspill` | 0.007816 | UNCLASSIFIED | no |
| `au_wage_tar_const` | -7.747004579 | LAUNCH/NORMALISATION | yes |
| `au_wb_l_launch` | -3.236860614 | LAUNCH/NORMALISATION | yes |
| `au_wm_e` | 0.07890413636 | ESTIMATED-AU | yes |
| `au_wm_ne` | 0.9210958636 | ESTIMATED-AU | yes |
| `au_wqn_m` | 0.118 | PORTED | no |
| `au_x_do` | 0.3007012749 | ESTIMATED-AU | new |
| `au_x_fx` | 0 | ESTIMATED-AU | yes |
| `au_x_pac_L1` | -0.2213160293 | ESTIMATED-AU | yes |
| `au_x_qm_leff` | 0.49 | UNCLASSIFIED | no |
| `au_x_us` | 0 | CALIBRATED | yes |
| `au_xag_a` | 0.3750805178 | ESTIMATED-AU | new |
| `au_xag_const` | -0.7367086311 | LAUNCH/NORMALISATION | new |
| `au_xd_lvl` | 421.2669471 | LAUNCH/NORMALISATION | new |
| `au_xdd_c` | 0.00678095 | UNCLASSIFIED | no |
| `au_xdd_g` | 0.001234 | UNCLASSIFIED | no |
| `au_xdd_ib` | 0.00322959 | UNCLASSIFIED | no |
| `au_xdd_ih` | 0.0011976 | UNCLASSIFIED | no |
| `au_xdd_x` | 0.0149255 | UNCLASSIFIED | no |
| `au_xnr_gamma` | 0.5357392081 | ESTIMATED-AU | yes |
| `au_xnr_tau` | -0.4413075435 | ESTIMATED-AU | new |
| `au_xnr_wdr` | 1 | TYPED/SWITCH | no |
| `au_xres_a` | 0.8822066724 | ESTIMATED-AU | yes |
| `au_xres_leff` | 0.49 | UNCLASSIFIED | no |
| `au_yhat_nmkdem_const` | 0.2328642022 | UNCLASSIFIED | yes |
| `au_ypot_qk` | 0.51 | PORTED-BY-VALUE (unverified) | no |
| `b3_c` | 0.08 | CALIBRATED | yes |
| `bc_w_qn_ag` | 0.0213 | PORTED-BY-VALUE (unverified) | no |
| `bc_w_qn_dw` | 0.0928 | PORTED-BY-VALUE (unverified) | no |
| `bc_w_qn_m` | 0.118 | PORTED-BY-VALUE (unverified) | no |
| `bc_w_qn_nm` | 0.583 | PORTED-BY-VALUE (unverified) | no |
| `bc_w_qn_nmk` | 0.1849 | PORTED-BY-VALUE (unverified) | no |
| `chi_m_cyc_w` | 0.857633 | UNCLASSIFIED | no |
| `h_pac_binv_component1_constant` | 0.002601207814 | MINTED | yes |
| `h_pac_binv_component1_var_AUX_DIFF_10_lag_1` | 0.002367129297 | MINTED | yes |
| `h_pac_binv_component1_var_AU_DPCOM_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_G_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_I_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_PIBAR_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_PI_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_PI_M_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_QM_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_RKB_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_S_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_U_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_YHAT_NM_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component1_var_AU_YHAT_US_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component2_constant` | -1.535278e-07 | MINTED | yes |
| `h_pac_binv_component2_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component2_var_AU_DPCOM_lag_1` | -2.905030735e-06 | MINTED | yes |
| `h_pac_binv_component2_var_AU_G_GAP_lag_1` | 0.000750887452 | MINTED | yes |
| `h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1` | -0.05650644367 | MINTED | yes |
| `h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_binv_component2_var_AU_I_GAP_lag_1` | -0.00169429738 | MINTED | yes |
| `h_pac_binv_component2_var_AU_PIBAR_lag_1` | 3.453276999e-07 | MINTED | yes |
| `h_pac_binv_component2_var_AU_PI_GAP_lag_1` | -7.025061198e-06 | MINTED | yes |
| `h_pac_binv_component2_var_AU_PI_M_lag_1` | -9.968321993e-08 | MINTED | yes |
| `h_pac_binv_component2_var_AU_QM_GAP_lag_1` | -3.206711309e-05 | MINTED | yes |
| `h_pac_binv_component2_var_AU_RKB_GAP_lag_1` | -0.006845946925 | MINTED | yes |
| `h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1` | 4.011698797e-08 | MINTED | yes |
| `h_pac_binv_component2_var_AU_S_GAP_lag_1` | -1.858138512e-08 | MINTED | yes |
| `h_pac_binv_component2_var_AU_U_GAP_lag_1` | 0.0002104151624 | MINTED | yes |
| `h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1` | -9.06492849e-06 | MINTED | yes |
| `h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1` | -8.73900232e-05 | MINTED | yes |
| `h_pac_binv_component2_var_AU_YHAT_NM_lag_1` | 0.01197224482 | MINTED | yes |
| `h_pac_binv_component2_var_AU_YHAT_US_lag_1` | -8.855045194e-08 | MINTED | yes |
| `h_pac_consumption_component1_constant` | 0.004736779637 | MINTED | yes |
| `h_pac_consumption_component1_var_AUX_DIFF_10_lag_1` | 0.009442625571 | MINTED | yes |
| `h_pac_consumption_component1_var_AU_DPCOM_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_G_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_I_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_PIBAR_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_PI_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_PI_M_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_QM_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_S_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_U_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_YHAT_NM_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_YHAT_US_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component1_var_AU_YH_RATIO_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component2_constant` | 0.0001883291812 | MINTED | yes |
| `h_pac_consumption_component2_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component2_var_AU_DPCOM_lag_1` | 0.002960113761 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_G_GAP_lag_1` | 0.02700268898 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component2_var_AU_I_GAP_lag_1` | -0.04949901671 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_PIBAR_lag_1` | -0.0003999395709 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_PI_GAP_lag_1` | 0.004787789847 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_PI_M_lag_1` | 9.861288097e-05 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_QM_GAP_lag_1` | 0.006797880164 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1` | -4.661641627e-05 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_S_GAP_lag_1` | 1.94702108e-05 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component2_var_AU_U_GAP_lag_1` | -0.01064777308 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1` | 0.01052473976 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1` | 0.008952432598 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_YHAT_NM_lag_1` | 0.2491282377 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_YHAT_US_lag_1` | 0.0001462795503 | MINTED | yes |
| `h_pac_consumption_component2_var_AU_YH_RATIO_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component3_constant` | 0.001004588322 | MINTED | yes |
| `h_pac_consumption_component3_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component3_var_AU_DPCOM_lag_1` | 0.01568579278 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_G_GAP_lag_1` | 0.01063736636 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component3_var_AU_I_GAP_lag_1` | -0.002865641854 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_PIBAR_lag_1` | -0.002129183615 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_PI_GAP_lag_1` | -0.1138802017 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_PI_M_lag_1` | 0.0005218422997 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_QM_GAP_lag_1` | 0.0289 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1` | -0.0002486414849 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_S_GAP_lag_1` | 0.000103834848 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component3_var_AU_U_GAP_lag_1` | 0.0003389187462 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1` | 0.05603841269 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1` | 0.02519421527 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_YHAT_NM_lag_1` | 0.1620142939 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_YHAT_US_lag_1` | 0.0001451206993 | MINTED | yes |
| `h_pac_consumption_component3_var_AU_YH_RATIO_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component4_constant` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component4_var_AU_DPCOM_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_G_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component4_var_AU_I_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_PIBAR_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_PI_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_PI_M_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_QM_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_S_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_consumption_component4_var_AU_U_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_YHAT_NM_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_YHAT_US_lag_1` | 0 | MINTED | yes |
| `h_pac_consumption_component4_var_AU_YH_RATIO_lag_1` | -0.02568818709 | MINTED | yes |
| `h_pac_ih_component1_constant` | 0.004075378144 | MINTED | yes |
| `h_pac_ih_component1_var_AUX_DIFF_10_lag_1` | 0.007068392801 | MINTED | yes |
| `h_pac_ih_component1_var_AU_DPCOM_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_G_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_HD_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_IH_HAT_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_I_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_PIBAR_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_PI_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_PI_M_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_QM_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_S_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_U_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_YHAT_NM_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component1_var_AU_YHAT_US_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component2_constant` | 3.512483675e-05 | MINTED | yes |
| `h_pac_ih_component2_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component2_var_AU_DPCOM_lag_1` | 0.0007807714039 | MINTED | yes |
| `h_pac_ih_component2_var_AU_G_GAP_lag_1` | 0.001310272495 | MINTED | yes |
| `h_pac_ih_component2_var_AU_HD_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component2_var_AU_IH_HAT_lag_1` | -0.1043516426 | MINTED | yes |
| `h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_ih_component2_var_AU_I_GAP_lag_1` | -0.004568432003 | MINTED | yes |
| `h_pac_ih_component2_var_AU_PIBAR_lag_1` | -8.266363901e-05 | MINTED | yes |
| `h_pac_ih_component2_var_AU_PI_GAP_lag_1` | 0.001279750878 | MINTED | yes |
| `h_pac_ih_component2_var_AU_PI_M_lag_1` | 2.646390021e-05 | MINTED | yes |
| `h_pac_ih_component2_var_AU_QM_GAP_lag_1` | 0.006282109286 | MINTED | yes |
| `h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1` | -1.172311655e-05 | MINTED | yes |
| `h_pac_ih_component2_var_AU_S_GAP_lag_1` | 6.395411099e-06 | MINTED | yes |
| `h_pac_ih_component2_var_AU_U_GAP_lag_1` | 0.0004240190979 | MINTED | yes |
| `h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1` | 0.01012649019 | MINTED | yes |
| `h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1` | 0.005596432154 | MINTED | yes |
| `h_pac_ih_component2_var_AU_YHAT_NM_lag_1` | 0.02873632695 | MINTED | yes |
| `h_pac_ih_component2_var_AU_YHAT_US_lag_1` | 2.20919772e-05 | MINTED | yes |
| `h_pac_l_component1_constant` | 0.002189691961 | MINTED | new |
| `h_pac_l_component1_var_AUX_DIFF_10_lag_1` | -0.01412518775 | MINTED | new |
| `h_pac_l_component1_var_AU_DPCOM_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_DPOP_BAR_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_G_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_I_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_L_HAT_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_PIBAR_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_PI_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_PI_M_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_QM_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_S_GAP_LAG_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_S_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_U_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_YHAT_DW_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_YHAT_NMK_GAP_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_YHAT_NM_lag_1` | 0 | MINTED | new |
| `h_pac_l_component1_var_AU_YHAT_US_lag_1` | 0 | MINTED | new |
| `h_pac_l_component2_constant` | -3.321541821e-07 | MINTED | new |
| `h_pac_l_component2_var_AUX_DIFF_10_lag_1` | 0 | MINTED | new |
| `h_pac_l_component2_var_AU_DPCOM_lag_1` | 7.847274031e-06 | MINTED | new |
| `h_pac_l_component2_var_AU_DPOP_BAR_lag_1` | 0.362503047 | MINTED | new |
| `h_pac_l_component2_var_AU_G_GAP_lag_1` | 0.0004383630125 | MINTED | new |
| `h_pac_l_component2_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | new |
| `h_pac_l_component2_var_AU_I_GAP_lag_1` | -5.608095831e-05 | MINTED | new |
| `h_pac_l_component2_var_AU_L_HAT_lag_1` | -0.1340074087 | MINTED | new |
| `h_pac_l_component2_var_AU_PIBAR_lag_1` | 1.727177617e-07 | MINTED | new |
| `h_pac_l_component2_var_AU_PI_GAP_lag_1` | 6.415501255e-05 | MINTED | new |
| `h_pac_l_component2_var_AU_PI_M_lag_1` | 3.587289297e-07 | MINTED | new |
| `h_pac_l_component2_var_AU_QM_GAP_lag_1` | 7.121539976e-05 | MINTED | new |
| `h_pac_l_component2_var_AU_S_GAP_LAG_lag_1` | 6.570730031e-08 | MINTED | new |
| `h_pac_l_component2_var_AU_S_GAP_lag_1` | 6.540638855e-09 | MINTED | new |
| `h_pac_l_component2_var_AU_U_GAP_lag_1` | -0.001703729512 | MINTED | new |
| `h_pac_l_component2_var_AU_YHAT_DW_GAP_lag_1` | -4.862212361e-06 | MINTED | new |
| `h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1` | 0.0003263085127 | MINTED | new |
| `h_pac_l_component2_var_AU_YHAT_NM_lag_1` | 0.00973010483 | MINTED | new |
| `h_pac_l_component2_var_AU_YHAT_US_lag_1` | 1.90453456e-06 | MINTED | new |
| `h_pac_mining_constant` | -0.004981922265 | MINTED | yes |
| `h_pac_mining_var_AU_DPCOM_lag_1` | 0.01677370682 | MINTED | yes |
| `h_pac_mining_var_AU_IB_M_O_lag_1` | -0.03 | MINTED | yes |
| `h_pac_mining_var_AU_PCOM_BAR_lag_1` | 0.023459742 | MINTED | yes |
| `h_pac_mining_var_AU_PCOM_GAP_lag_1` | 0.010965197 | MINTED | yes |
| `h_pac_mining_var_AU_S_GAP_lag_1` | 5.979787111e-05 | MINTED | new |
| `h_pac_pq_component1_constant` | 0.002387160929 | MINTED | yes |
| `h_pac_pq_component1_var_AUX_DIFF_10_lag_1` | -0.0008458082112 | MINTED | yes |
| `h_pac_pq_component1_var_AU_DPCOM_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_G_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_I_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_PIBAR_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_PIW_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_PI_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_PI_M_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_PQ_HAT_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_QM_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_S_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_U_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_YHAT_NM_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component1_var_AU_YHAT_US_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component2_constant` | 0.0001031957801 | MINTED | yes |
| `h_pac_pq_component2_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component2_var_AU_DPCOM_lag_1` | 0.001455248353 | MINTED | yes |
| `h_pac_pq_component2_var_AU_G_GAP_lag_1` | 0.0009217308657 | MINTED | yes |
| `h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component2_var_AU_I_GAP_lag_1` | -0.001267725429 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PIBAR_lag_1` | -0.0002125314494 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PIW_GAP_lag_1` | 0.003038387724 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PI_GAP_lag_1` | 0.001873890659 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PI_M_lag_1` | 4.741820124e-05 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PQ_HAT_lag_1` | -0.04828501837 | MINTED | yes |
| `h_pac_pq_component2_var_AU_QM_GAP_lag_1` | 0.002773011283 | MINTED | yes |
| `h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1` | -2.474362304e-05 | MINTED | yes |
| `h_pac_pq_component2_var_AU_S_GAP_lag_1` | 9.241651216e-06 | MINTED | yes |
| `h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_pq_component2_var_AU_U_GAP_lag_1` | 0.000156447728 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1` | 0.005578242611 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1` | 0.002236290166 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_NM_lag_1` | 0.01404260144 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_US_lag_1` | 1.389714689e-05 | MINTED | yes |
| `pac_binv_component1_pac_growth_neutrality_correction` | 0.08783032192 | MINTED | yes |
| `pac_consumption_component1_pac_growth_neutrality_correction` | 0.125050508 | MINTED | yes |
| `pac_ih_component1_pac_growth_neutrality_correction` | 0.05688005887 | MINTED | yes |
| `pac_l_component1_pac_growth_neutrality_correction` | -0.003449176901 | MINTED | new |
| `pac_mining_pac_growth_neutrality_correction` | 0.2688433911 | MINTED | yes |
| `pac_pq_component1_pac_growth_neutrality_correction` | 0.03431051534 | MINTED | yes |
| `phi_fo_w_qn_m` | 0.0826 | UNCLASSIFIED | no |
| `rho_ib_aux_w` | 0.694 | PORTED-BY-VALUE (unverified) | no |
| `rho_tau_PAYG` | 0.7761518513 | ESTIMATED-AU | yes |
| `rho_yh_aux` | 0.9636 | ESTIMATED-AU | yes |
| `sigma_nm_w` | -0.2169037814 | UNCLASSIFIED | no |
| `w_iad_c` | 0.5146111235 | PORTED-BY-VALUE (unverified) | no |
| `w_iad_e_c` | 0.795634385 | PORTED | no |
| `w_iad_e_g` | 0.07818227667 | PORTED | no |
| `w_iad_e_ibm` | 0.01042874207 | UNCLASSIFIED | no |
| `w_iad_e_ibnm` | 0.03923193444 | UNCLASSIFIED | no |
| `w_iad_e_ig` | 0.01281824712 | PORTED | no |
| `w_iad_e_ih` | 0.003261795179 | PORTED | no |
| `w_iad_e_x` | 0.06044261952 | PORTED | no |
| `w_iad_g` | 0.08331894257 | PORTED-BY-VALUE (unverified) | no |
| `w_iad_ibm` | 0.03720617711 | UNCLASSIFIED | no |
| `w_iad_ibnm` | 0.1399660948 | UNCLASSIFIED | no |
| `w_iad_ig` | 0.04573114932 | PORTED-BY-VALUE (unverified) | no |
| `w_iad_ih` | 0.04751761597 | PORTED-BY-VALUE (unverified) | no |
| `w_iad_xag` | 0.006226351375 | LAUNCH/NORMALISATION | new |
| `w_iad_xnr` | 0.08249735491 | LAUNCH/NORMALISATION | new |
| `w_iad_xres` | 0.04292519045 | LAUNCH/NORMALISATION | new |

Parameters of the model of record: value and provenance class

</div>

# Data Sources

## Sourcing policy

All Australian macroeconomic data are drawn from official ABS and RBA
publications. For domestic national accounts, labour market, wages,
prices and industry-supply series, the Australian Bureau of Statistics
(ABS) is the primary and authoritative source: the quarterly national
accounts , the labour force survey , the wage price index , the capital
stock and capital-expenditure surveys , residential property prices ,
and household financial wealth . RBA statistical tables are used for
monetary and financial series — interest rates, exchange rates, credit
aggregates and commodity prices — where the RBA is the publishing body,
and the BIS effective-exchange-rate series is used as the external
cross-check on the real trade-weighted index. Foreign series (the US
output gap, US inflation and interest rates, world demand) are drawn
from US official sources (the Congressional Budget Office, the Bureau of
Economic Analysis and the Bureau of Labor Statistics, through FRED where
it is reachable) and from OECD national accounts and trade statistics.
The principle is to prefer ABS for any series for which ABS publishes an
official seasonally adjusted (SA) quarterly series, and to use another
source only where no ABS equivalent exists or where the series is
inherently foreign. The one Australian exception is the house-price
level before 2003, described below. Where only Original (unadjusted)
data are published — for example, the consumer price index components
(ABS 6401), export price indices (ABS 6457), residential property prices
(ABS 6416), capital stocks (ABS 5204) and balance-of-payments stocks
(ABS 5302) — we use Original data and adopt the appropriate estimation
strategy (year-ended growth forms, Hodrick–Prescott filtering, or level
cointegration) to limit the influence of residual seasonality.

A second principle governs the histories the model is launched from:
each variable’s history is the published data for the concept the model
uses, not a proxy for it. Where the model’s concept has no published
series, the history is constructed from published series and the
construction is stated in
Section <a href="#app:data:vintage" data-reference-type="ref"
data-reference="app:data:vintage">17.3</a>. Where the model fails to fit
the actual data, we recalibrate a coefficient or re-specify the equation
(with dummies or trends in the estimating regression) rather than
substitute a smoother series.

## Sample coverage

The model is estimated block by block on the 2026Q2 data vintage. The
PAC hosts’ nonlinear least-squares fits use 1996:Q2–2026:Q2 (121
quarterly observations after the lags the expectation terms need), with
their targets and belief companions estimated from 1995:Q1. The OLS and
SUR blocks (fiscal, imports, the policy rule, the financial block and
the supply side) use samples ending in 2026:Q2 and beginning in 1995:Q1
(124 to 126 observations); the price block’s deflator laws are estimated
by OLS with Newey–West standard errors on 1994:Q1–2026:Q2 (130
observations). Each block report prints its sample beside every estimate
and, for each coefficient carried from the feature reference that the
block can estimate, the native estimate against the carried value with
its $`t`$-statistic.

The pandemic quarters are treated explicitly. The wage equation, the
house-price law, the non-resource export host and the Okun map that
links the unemployment gap to the output gap are estimated without
2020:Q1–2021:Q4 (117 or 118 observations), and the employment host and
the non-resource export target are estimated with one free dummy for
each quarter of that period. The hours-per-worker response to output is
calibrated at its point estimate on the sample without those quarters.
The policy rule’s smoothing coefficient is calibrated, and its block
report prints the estimate on the sample without the quarters at the
effective lower bound beside it.

The residuals are inverted on 1996:Q4–2026:Q2, the longest span on which
every model variable is observed, and the baseline is launched at the
last observed quarter, 2026:Q2. Quarterly mining and non-mining business
investment are temporal disaggregations of ABS 5204’s annual investment
by industry (GFCF by Industry, Table 64), by the proportional Denton
method with ABS 5625 (Private New Capital Expenditure) as the quarterly
indicator. The capital stocks are perpetual inventories of quarterly
investment that equal ABS 5204’s published net capital stocks (Table 63)
at every June benchmark, 29 in all, the adjustment within each year
being a constant depreciation wedge. Industry input–output bridge
weights are calibrated from the 2021–22 ABS 5209 Input–Output tables
(the latest reference year available at estimation).

House-price data are spliced: the ABS 6416 Residential Property Price
Index for the weighted average of eight capital cities
(series `A83728455L`) provides the level from 2003:Q3 to 2021:Q4, when
the ABS discontinued the quarterly RPPI. After 2021 the series is
extended on the growth of the ABS 6432 mean price of residential
dwellings (`A83728647F`). Before 2003:Q3 the level is back-chained on
the quarterly growth of the BIS residential property price index for
Australia (nominal, from 1970:Q1), the one Australian series not taken
from the ABS or the RBA, because neither publishes a quarterly national
house-price index over that span.[^13]

## The 2026Q2 vintage and its constructed inputs

The blocks read the raw ABS and RBA workbooks through one consolidated
file per frequency (`data/model_data_quarterly.csv` and
`model_data_annual.csv`, written by `build_model_data.m` from a manifest
that names each series’ source) and through a list of derived files
written by named builders; `data/DATA_DICTIONARY.md` lists both and is
generated from the tree, so it cannot drift from what the model reads.
Seven inputs must advance at each vintage
(`auspac/QUARTERLY_UPDATE_PROCEDURE.md`); three of them may end one
quarter before the launch, because the user-cost window they feed may.
Four inputs are constructed rather than downloaded, and each
construction is stated here because it is part of the data:

- *The labour-market series* (unemployment, participation, labour force,
  hours per worker, a non-farm capital stock): quarterly means of the
  monthly ABS 6202 series, hours per worker as mean hours over mean
  employment, and capital as ABS 5204’s all-industries net capital stock
  less agriculture, annual (June) values interpolated linearly and
  continued at the last annual step. Built by
  `data/build_labour_macro_series.py`, which reproduces every committed
  cell.

- *The US output gap*: Congressional Budget Office potential against
  real GDP while that source was reachable (to 2025:Q4); thereafter,
  carried forward with BEA real GDP growth (NIPA series `A191RX`) and
  potential growing at the mean of its last four implied quarterly
  growth rates (`data/build_us_ygap.py`). BEA revises recent quarters at
  every release: rebuilt on a later release, the two carried quarters
  are 0.07 and 0.20 percentage points higher than the values the model
  was estimated on, a vintage difference that is disclosed rather than
  overwritten, because a changed input is a change to the model. At each
  vintage the CBO route is tried first.

- *World demand*: the trade-weighted import volumes of Australia’s
  partners, rebuilt from OECD national accounts and trade statistics and
  BEA, with overlap checks (`data/refresh_wdr_raw.py`,
  `data/build_wdr_observable.py`).

- *The manual launch file* (`data/manual_data_quarterly.csv`): each
  column equals a named ABS, RBA or BLS series exactly (GDP, consumption
  and compensation of employees from ABS 5206; the cash rate and
  ten-year yield as quarterly means of RBA F1.1 and F2.1; headline CPI
  from RBA G1 on the old base; US CPI inflation from BLS `CUSR0000SA0`)
  or is growth-spliced onto its stored history (employment, non-mining
  investment).

The Australian output gap and the trend-growth deviation are filter
constructs, not downloads, and the NAIRU is a two-sided Hodrick–Prescott
trend ($`\lambda=10^{5}`$) of the unemployment rate; the history of the
unemployment gap is the observed rate less that trend.

Several histories are constructed by the pipeline so that they measure
the model’s own concept:

- *Sector prices and nominal value added.* The market sector’s
  value-added deflator is ABS 5204’s annual current-price value added,
  benchmarked by the Denton method on ABS 5206 quarterly volumes. Within
  each published financial year the quarterly path of the market,
  non-market and dwelling deflators is interpolated on a domestic
  indicator (the domestic final demand deflator for the market sector,
  the government consumption deflator for the non-market sector, CPI
  rents for dwellings) rather than on the GDP deflator, whose
  within-year path carries the mining terms of trade; the mining and
  agricultural deflators are interpolated on the RBA’s non-rural and
  rural commodity price indices in Australian dollars. The sector price
  indices are re-based to the ABS reference year found from the
  published implicit price deflators, so each sector’s nominal value
  added equals ABS current-price value added on history.

- *Expenditure and consumer prices.* The business-investment,
  dwelling-investment, import and public-spending deflators are the
  ABS 5206 implicit price deflators, and the fuel import price is the
  ABS 6457 import price index for mineral fuels. The three export prices
  (resource, farm and other exports) are the implicit price indexes of
  the corresponding balance-of-payments credits. The CPI components the
  consumption deflator reads (food, electricity, automotive fuel, gas)
  and CPI rents are the ABS 6401 indices for the eight capital cities;
  non-market wages are the public-sector wage price index.

- *Wages and hours.* The wage is compensation per employee: ABS 5206
  compensation of employees over employees and incorporated
  owner-managers, with each sector’s employee share of employed persons
  taken from the Labour Force Survey’s detailed quarterly tables.
  Market-sector hours are the ABS Labour Account’s hours actually
  worked.

- *The exchange rate.* The nominal exchange rate is the RBA nominal
  trade-weighted index, and the foreign competitor price is the
  trading-partner price level that, with it, makes up the RBA real
  trade-weighted index.

- *Household balance sheets.* The consumption target reads non-property
  income and three household stocks as ratios to annual non-property
  income: liquid assets net of debt, illiquid financial assets and
  housing. Their flows are built from the ABS 5206 household income
  account (Table 20) and the ABS 5232 household balance sheet and
  financial accounts (Tables 33 to 35); each stock’s history is its own
  accumulation law run on those flows from 1995:Q2, so its level is not
  the published balance sheet and only its deviations are read. Housing
  turnover is built from the ABS 6432 dwelling transfers.

- *Gaps and belief states.* The sector output gaps carry the measured
  cycle of each sector’s output less its capacity (a Hodrick–Prescott
  filter with $`\lambda=1600`$), and the belief layer’s states carry the
  data histories of the gaps they forecast, so the launch quarter’s
  expectations are formed on measured, not zero, states.

- *Farm exports*: the unprocessed bundle of the balance-of-payments
  goods credits (cereals, wool, live animals, fruit and vegetables,
  oil-seeds and textile fibres), seasonally adjusted by the model’s own
  two-pass filter rather than X-13, so its last two years revise.

- *Input–output shares*: the bridge contents of each demand component,
  the product-tax rates split at the rent line, and the commodity-priced
  share of mining sales that fixes the mining value-added price’s
  long-run elasticity to commodity prices are read from the ABS 5209
  input–output tables cited in
  Section <a href="#app:data:sample" data-reference-type="ref"
  data-reference="app:data:sample">17.2</a>.

## Known data quality flags

Four properties of the inputs bear on how the estimates and the launch
should be read.

First, the consumer price index components enter as Original series, the
only form in which ABS 6401 publishes them at this level of
disaggregation. The quarterly CPI was discontinued after 2025:Q3; from
then the components, like headline CPI, are extended on the
quarter-on-quarter growth of the quarterly series of the complete
monthly CPI, which agrees with the old series’ growth on their overlap
up to the rounding of its re-referencing.

Second, the source files do not all end in the same quarter. The launch
files reach 2026:Q2, but the mining and dwelling investment, labour and
price inputs that feed the business user cost end a quarter earlier, so
the user-cost regression ends a quarter before the other blocks’
samples; no quarter is filled by assumption. The household balance-sheet
accounts (ABS 5232) also end at 2025:Q4.

Third, the household stocks and the US output gap are constructions, not
published series, as described in
Section <a href="#app:data:vintage" data-reference-type="ref"
data-reference="app:data:vintage">17.3</a>: the stocks’ levels are not
the ABS balance sheets, and the last two quarters of the US output gap
are a carry-forward that BEA’s revisions have since moved.

Fourth, the series inventory in
Table <a href="#tab:data_series" data-reference-type="ref"
data-reference="tab:data_series">[tab:data_series]</a> reproduces an
audit of the estimation and calibration inputs made for the feature
reference, and its notes keep that audit’s flags (trend series where
seasonally adjusted series were intended, a mislabelled income
denominator, files of unrecorded provenance). Those flags describe the
reference’s estimators. The series the model of record reads, with their
sources, spans and readers, are those of the generated data dictionary.
In particular, the table’s note on the long house-price history does not
apply to the model of record, whose house prices before 2003 follow the
BIS residential property price index described in
Section <a href="#app:data:sample" data-reference-type="ref"
data-reference="app:data:sample">17.2</a>.

## Series inventory

Table <a href="#tab:data_series" data-reference-type="ref"
data-reference="tab:data_series">[tab:data_series]</a> lists the 118
series of the June 2026 audit of the estimation and calibration inputs,
organised by domain. The model reads a subset of them, and series the
audit did not cover, through the consolidated files and 45 derived
files; the generated `data/DATA_DICTIONARY.md` lists exactly which, with
each consolidated series’ first and last observation and its readers
(158 consolidated series identifiers, of which 47 are named by a
model-side file or builder, and the rest reach the model through the
consolidated files or a derived file). The table’s columns report the
ABS or RBA series identifier, description, source file and catalogue
reference, the transformation applied before estimation, and the
published series type (Seasonally Adjusted, Original, or Trend). Its
notes flag the instances where the audited type differs from the
intended type, as described in
Section <a href="#app:data:flags" data-reference-type="ref"
data-reference="app:data:flags">17.4</a> above.

<div class="longtable">

L2.3cmL4.2cmL5.0cmL1.8cmL1.0cm

\
Series ID & Description & File / Catalogue & Transform & Type\
\
Series ID & Description & File / Catalogue & Transform & Type\
\

\
A2304402X & Gross domestic product, chain vol. & 5206,
`abs_5206_vol.csv` col 124 & log level, $`\Delta\log`$ & SA\
A2304081W & Households final consumption expenditure & 5206,
`abs_5206_vol.csv` col 87 & $`\Delta\log`$ & SA\
A2304112A & Changes in inventories & 5206, `abs_5206_vol.csv` col 119 &
level & SA\
A2304114F & Exports of goods and services, chain vol. & 5206,
`abs_5206_vol.xlsx` col 121 & log level, $`\Delta\log`$ & SA\
A2304115J & Imports of goods and services, chain vol. & 5206,
`abs_5206_vol.xlsx` col 122 & log level, $`\Delta\log`$ & SA\
A2304080V & General government FCE, chain vol. & 5206,
`abs_5206_vol.xlsx` col 86 & $`\Delta\log`$ & SA\
A2304098T & Private GFCF — dwellings total, chain vol. & 5206,
`abs_5206_vol.xlsx` col 91 & $`\Delta\log`$ & SA\
NAEXKP04AUQ189S$`^{a}`$ & AU total GFCF, chain vol. (OECD/FRED) &
`extended_dataset.csv` & $`0.70\times\Delta\log`$ & SA$`^{a}`$\
NAEXKP06AUQ189S$`^{b}`$ & AU export volume (OECD/FRED) &
`extended_dataset.csv` & (corrupt file) & SA$`^{b}`$\
NAEXKP07AUQ189S$`^{b}`$ & AU import volume (OECD/FRED) &
`extended_dataset.csv` & (corrupt file) & SA$`^{b}`$\
OECDNAEXKP01IXOBSAQ & OECD total real GDP index, SA &
`fred_OECDNAEXKP01IXOBSAQ.csv` & log level, $`\Delta\log`$ & SA\
GDPC1 & US real GDP, chained 2017\$  SA & `abs_rba/fred_gdpc1.csv` & log
level, gap & SA\
A2304223T$`^{c}`$ & Ownership transfer costs (GFCF), Trend & 5206,
`abs_5206_vol.xlsx` col 12 & $`\Delta\log`$ (import ECM) &
Trend$`^{c}`$\
\
A2302915V & Compensation of employees, HH income & 5206 HH income,
col 43 & $`\Delta\log`$, gap & SA\
A2302919C & Social assistance benefits & 5206 HH income, col 52 &
$`\Delta\log`$, gap & SA\
A2302939L & Gross disposable income (GDI) & 5206 HH income, col 75 & log
level & SA\
A2304037L & HH final consumption, current prices & 5206 HH income,
col 76 & log level & SA\
A2302916W & Property income (gross) & 5206 HH income, col 49 & log
level, HP gap & SA\
A2302888X$`^{c}`$ & Compensation (saving-identity, Trend) & 5206 HH
income, col 4 & income share & Trend$`^{c}`$\
A2302887W$`^{c}`$ & Gross mixed income (Trend) & 5206 HH income, col 3 &
income share & Trend$`^{c}`$\
A2302924W & Total social assistance transfers & 5206 HH income, col 58 &
income share & SA\
A2302898C$`^{d}`$ & Total gross income (mislabelled GDI) & 5206 HH
income, col 20 & saving ratio denominator & Trend$`^{d}`$\
A2302912L & Gross disposable income (deposit-to-income ratio) & 5206 HH
income, col 36 & level ratio & Trend\
A83722657A & Financial assets, HH balance sheet & 5232,
`abs_5232_household_balance_sheet.xlsx` & log level, HP gap & Orig.\
A83722680X & Currency and deposits, HH balance sheet & 5232, col 20 &
level ratio & Orig.\
A3407213K & General-govt total financial assets & 5232 GG, col 147 &
net-debt/GDP & Orig.\
A3422327R & General-govt total financial liabilities & 5232 GG, col 213
& net-debt/GDP & Orig.\
BHFDDIT $`\times`$ FILRHLBVS$`^{e}`$ & Household DSR (RBA E2 $`\times`$
F5) & `au_household_dsr_q.csv` & HP gap & Orig.\
\
A2716163R & Mining GVA, chain vol. & 5206 industry,
`abs_5206_industry_gva.xlsx` & log level, gap & SA\
A2716192A & Public admin. GVA, chain vol. & 5206 industry, col (py 155)
& log level, gap & SA\
A2716193C & Education GVA, chain vol. & 5206 industry, col (py 156) &
log level, gap & SA\
A2716194E & Health GVA, chain vol. & 5206 industry, col (py 157) & log
level, gap & SA\
A2529209F & Ownership of dwellings GVA, chain vol. & 5206 industry, col
(py 160) & log level, gap & SA\
A3347284T & Mining net capital stock, chain vol. & 5204,
`abs_5204_net_capital_stock.xlsx` & log level, ratio & Orig. (annual)\
A2422574C & All-industries net capital stock, chain vol. & 5204, col
(py 103) & log level, ratio & Orig. (annual)\
A2422532F & All-industries — dwellings net capital stock & 5204, col
(py 79) & log level, PIM & Orig. (annual)\
A3347277V & Mining GFCF, chain vol. (annual) & 5204,
`abs_5204_gfcf_by_industry.xlsx` col 12 & depreciation rate &
Orig. (annual)\
(15 series) & Non-mining-market GFCF by industry, annual & 5204 T64,
NM_MARKET_COLS & Denton disagg. & Orig. (annual)\
(3 series) & Public-sector compensation, depreciation, capital stock &
5204 T48/T47/T63 & cost-share ratios & Orig. (annual)\
(IOIG) & I-O bridge weights (mining, import content) & 5209.0 I-O tables
& share calibration & NA\
\
A84423043C & Employed total, persons & 6202,
`abs_6202_labour_force.xlsx` col 2 & log level, $`\Delta\log`$ & SA\
A84423050A & Unemployment rate, persons & 6202, col 65 & level, HP
trend/gap & SA\
A84423047L & Labour force total, persons & 6202, col 92 & HP trend
(population proxy) & SA\
A84426277X & Monthly hours worked in all jobs & 6202,
`abs_6202_hours.xlsx` col 2 & log level, $`\Delta\log`$ & SA\
A2713849C & WPI total hourly rates excl. bonuses & 6345,
`abs_6345_wpi.xlsx` col 6 & $`\Delta\log`$ (q/q %) & SA\
A84990050R$`^{c}`$ & Average weekly earnings, persons total & 6302,
`abs_6302_awe.xlsx` col 9 & $`\Delta\log`$ pre-1997Q3 fill &
Trend$`^{c}`$\
(SDMX) & WPI by industry — mining (ABS 6345) &
`abs_6345_wpi_by_industry_mining_total_original.csv` & year-ended growth
& Orig.\
(SDMX) & WPI by sector — public/total (ABS 6345) &
`abs_6345_wpi_sector_public_private_sa.csv` & $`\Delta\log`$ & SA\
(SDMX M19/M28) & Non-market employment & hours (O+P+Q) & Labour Account
Q, `abs_labour_acct_q_nonmarket_OPQ_sa.csv` & $`\Delta\log`$ & SA\
(SDMX M19/M28) & Mining and total employment/hours & Labour Account Q,
`abs_labour_acct_q_mining_total_sa.csv` & $`\Delta\log`$, sector split &
SA\
LRUNTTTTAUQ156S & AU harmonised unemployment rate (OECD/FRED) &
`extended_dataset.csv` & HP trend/cycle (NAIRU) & SA\
LFEMTTTTAUQ647S & AU employment, thousands (OECD/FRED) &
`extended_dataset.csv` & $`\Delta\log`$, HP gap & SA\
ERP Q$`^{f}`$ & Estimated resident population (ABS 3101) &
`abs_3101_erp_q.csv` & log level, slow ratio & Orig.\
\
INDEX 20001 & CPI food and non-alcoholic beverages & 6401,
`abs_6401_cpi_components.csv` & $`\Delta\log`$ (q/q) & Orig.\
INDEX 40081 & CPI automotive fuel & 6401, same file & $`\Delta\log`$ &
Orig.\
INDEX 40055 & CPI electricity & 6401, same file & $`\Delta\log`$ &
Orig.\
INDEX 115524 & CPI gas and other household fuels & 6401, same file &
$`\Delta\log`$ & Orig.\
INDEX 8093745 & Export price index — metalliferous ores & 6457 (ITPI),
`abs_6457_epi_ores_coal.csv` & $`\Delta\log`$ & Orig.\
INDEX 8093751 & Export price index — coal & 6457 (ITPI), same file &
$`\Delta\log`$ & Orig.\
A2303940R & HH final consumption expenditure IPD & 5206 IPD,
`abs_5206_ipd.xlsx` col 7 & log level, ECM target & SA\
A2303729J & Imports of goods and services IPD & 5206 IPD, col 38 & log
level & SA\
A2303730T & GDP implicit price deflator & 5206 IPD, col 39 & log level,
$`\Delta\log`$ & SA\
A2303801R & Imports IPD percentage change & 5206 IPD, col 76 & used as
published (%) & SA\
GRCPAIAD & Commodity price index, A\$ & RBA I2, `rba_i02_commodity.xlsx`
col 2 & $`\Delta\log`$ (mthly$`\to`$qtrly) & Orig.\
GRCPAIUSD & Commodity price index, US\$ & RBA I2, col 4 & $`\Delta\log`$
(RER elasticity) & Orig.\
(3 IPD) & DFD/GNE/GDP IPDs (CES deflator retest) &
`au_domestic_deflators_q.csv` & log level, FOC & SA\
\
A83728455L & RPPI weighted avg. eight capital cities & 6416,
`abs_6416_rppi.csv` col 9 & log level, HP gap, spliced pre-2003 & Orig.\
A83728647F & Mean price of residential dwellings & 6432,
`abs_6432_643201.xlsx` col 37 & chain-linked with RPPI (post-2021) &
Orig.\
A2304098T & Private GFCF dwellings — total & 5206 vol. col 91 (xlsx) &
$`\Delta\log`$ (PIM accumulation) & SA\
A2422532F & All-industries dwellings net capital stock & 5204 col 103
(annual) & PIM anchoring, ratio & Orig. (annual)\
A2302223F / A2303254R & Rent and other dwelling services (CP / CVM) &
5206 HFCE, `abs_5206_hfce.xlsx` & CP/CVM ratio (implicit deflator) & SA\
ph_long$`^{g}`$ & Pre-2003 house-price growth scaffold &
`house_price_history_long.csv` & q/q growth pre-2003Q3 & Unkn.$`^{g}`$\
\
IRLTLT01AUQ156N & AU 10-year govt bond yield (OECD/FRED) &
`extended_dataset.csv` & level (%/quarter $`=`$ annual$`/4`$) & Orig.\
FCMYGBAG10D & AU govt 10-year bond (RBA F2, daily) &
`rba_f2_capital_market_yields.csv` & monthly mean$`\to`$quarterly &
Orig.\
FCMYGBAG2D & AU govt 2-year bond (RBA F2, daily) & same file & monthly
mean$`\to`$quarterly & Orig.\
FXRTWI & Trade-weighted index & RBA F11, `rba_f11_exchange.xls` col 3 &
monthly avg$`\to`$quarterly, log level & Indic.\
FILRHLBVS & Housing loans variable standard (RBA F5) &
`au_mortgage_rate_q.csv` & level (%) & Orig.\
FILRLBWAV & Large business variable weighted avg (RBA F5) &
`au_business_lending_rate_q.csv` & level (%) & Orig.\
FNFYA10M / FNFYBBB10M & NFC corporate spreads A/BBB minus 10y govt (RBA
F3) & `au_corporate_spreads_q.csv` & spread (pp) & Orig.\
DLCACBN & Business credit (RBA D2) & `au_nfc_leverage_q.csv` & log
level, HP gap & Orig.\
\
A2304114F & Exports of goods and services (see also A) & 5206 vol. xlsx
col 121 & log level, $`\Delta\log`$ & SA\
A2304115J & Imports of goods and services (see also A) & 5206 vol. xlsx
col 122 & log level, $`\Delta\log`$ & SA\
OECDNAEXKP01IXOBSAQ & OECD real GDP index (world demand) &
`fred_OECDNAEXKP01IXOBSAQ.csv` & log level (ECM target) & SA\
CHNPRINTO01IXPYM & China industrial production, YoY &
`fred_china_ip_yoy.csv` & HP gap of YoY & Orig.\
(5302)$`^{h}`$ & BoP current account / NIIP / net foreign debt & 5302,
staged files & level ratio (gated) & Orig.$`^{h}`$\
\
A3515959C & Mining capex, total CVM, SA (ABS 5625) &
`abs_5625_07…_capex.xlsx` col 40 & Denton indicator & SA\
A124798317A & Non-mining capex indicator, CVM, SA & same file, col 41 &
Denton indicator & SA\
A3347277V & Mining GFCF annual benchmark (see also C) & 5204 T64, col 12
& annual Denton benchmark & Orig. (annual)\
(15 series) & Non-mining-market GFCF annual (see also C) & 5204 T64 &
annual Denton benchmark & Orig. (annual)\

</div>

**Notes.** Type abbreviations: SA = Seasonally Adjusted; Orig. =
Original (no seasonal adjustment published or applicable); Trend =
Henderson-trend; Indic. = Indicative (RBA exchange-rate designation);
Unkn. = series type unrecorded (provenance gap). $`^{a}`$ Legacy FRED
aggregate; production estimation uses ABS measured split (Denton, ABS
5625/5204). $`^{b}`$ File is a corrupt HTML page; exports and imports
estimation uses ABS 5206 SA columns directly (`A2304114F`, `A2304115J`).
$`^{c}`$ Trend series where SA would be preferred; documented in the
data audit (`data/DATA_DICTIONARY.md`). $`^{d}`$ Mislabelled:
`A2302898C` is total gross income, not GDI; the saving-ratio denominator
is therefore biased upwards. $`^{e}`$ No committed builder script;
intermediate CSV is git-tracked but provenance unverifiable from
committed code. $`^{f}`$ No SA/Trend distinction published for
population stocks. $`^{g}`$ Series origin unrecorded; only q/q growth
rates pre-2003Q3 enter the spliced RPPI series. $`^{h}`$ Staged for the
gated external-debt leg ($`\kappa_{\mathrm{nfa}}=0`$); not consumed in
the current production model.

# Solution and Diagnostics

This appendix states how the model of record is solved in each of its
three expectation regimes, what is tested about each solution, and what
those tests do not establish. It is written as a stability *statement*
rather than a stability *proof*: the model is nonlinear and is never
linearised around a steady state, so the eigenvalue and Blanchard–Kahn
apparatus of the feature reference
(Section <a href="#app:solution:reference" data-reference-type="ref"
data-reference="app:solution:reference">18.4</a>) does not apply to it,
and the evidence is instead the measured behaviour of solved paths under
walls that are asserted on every run.

## Solution method by regime

#### R0 (backward; the forecasting and scenario mode).

The joint model `auspac/model/consumption_joint.mod` is simulated with
Dynare’s `simul_backward_model` (Dynare 7.0 , MATLAB R2026a) from the
data-launched baseline `auspac/parity/auspac_baseline.m`. Every
equation’s residual is inverted on history, so the model reproduces the
data exactly to the launch quarter, 2026:Q2, and the projection starts
in 2026:Q3. The residuals are carried forward as add-factors re-based at
the launch (as in ECB-MC’s operational mode), exogenous trend drivers
(population, labour supply, efficiency and world demand) extrapolate at
their measured drifts, and each quarter is solved as a system of
nonlinear equations given the past. Expectations are the belief layer’s
own forecasts, formed by the insulated belief VAR and the PAC
expectation vectors, so R0 has no forward variables and no terminal
condition. Where an expectation stands for a live equation it reads that
equation’s own variables (the ten-year and uncovered-interest-parity
present values read the live policy-rate gap), so that R0 and MCE differ
in how expectations are formed and not in what they are expectations of.

The baseline closes the distances the data leave at the launch rather
than letting the first quarters of a projection absorb them. The price
laws whose histories are published deflators (business and dwelling
investment, the three export prices, CPI food and non-fuel imports) are
re-based so that each starts at its own target; the fuel price is not,
because its launch quarter carries a genuine spike that the law should
reverse. The real exchange-rate gap is held at its launch value with the
hold decaying at 0.92 a quarter, the employment target carries a launch
add-factor decaying at 0.9 a quarter, and the relative price of capital
goods in the user cost is measured from its launch level. Three
steady-state scalars are then calibrated, at every change to the model,
so that the no-shock path ends at a zero output gap, a zero unemployment
gap and a zero non-mining demand gap at $`T=200`$. Every scenario and
every forecast in this paper is produced in this mode unless its regime
is named.

#### MCE and HY (perfect foresight).

The full model-consistent regime (MCE) and the hybrid regime (HY) are
generated from the same joint model by `auspac/model/build_joint_mce.m`
and solved as perfect-foresight problems over $`T=200`$ quarters:
Dynare’s stacked Newton solver on the whole path, called through
`pf_solve_auspac.m` (MCE) and the ramp solver `pf_solve_ramp.m` (HY),
each with a per-equation fallback. In HY the forward-looking objects are
those of the financial markets: the ten-year yield gap is the average of
the policy-rate and neutral-rate paths over 40 quarters from the current
one, and the exchange rate’s present values (of the policy-rate
differential with the United States, of the real-rate differential and
of the inflation differential) are forward recursions; the behavioural
hosts keep their belief expectations. MCE makes these forward as well
and, in addition, each PAC host’s expectation, the income present value
and the expected inflation in the household and dwelling targets.

The terminal condition is derived once at $`2T=400`$ as a fixed point of
the model’s own drift (two iterations, the last moving it by
$`4\times10^{-7}`$) and held fixed in every shocked and unshocked run. A
flat initial guess diverges under the model’s trend growth, so the
no-shock path is reached by a 50-quarter ramp. The no-shock path of each
regime is solved on its own baseline and every published forward result
is a deviation from it: the forward no-shock level is not a forecast. A
conditioned path is imposed either as announced at launch and fully
believed, or as a sequence of one-quarter surprises
(`auspac/scenario/condition_path_fwd.m`, `condition_path_surprise.m`).

#### The expectation term under perfect foresight.

In the MCE regime each PAC host’s belief expectation is replaced by a
one-lead recursion on the host’s live target,
$`\mathrm{PE}_t=(1-\mathrm{ec})\,\beta\,\mathrm{PE}_{t+1}+\mathrm{ec}\,\Delta
y^{*}_t`$ with $`\beta=0.98`$, in place of Dynare’s native order-$`m`$
PAC/MCE form on the mint’s components. The two forms are the same at
$`m=1`$ exactly and differ at the shipped lag orders, through the
autoregressive roots and through the recursion forecasting the live
target rather than the mint’s composite. The difference was measured on
the monetary shock on an earlier version of the model, before the
forward hosts carried the growth-neutrality term described next
(`auspac/probes/mce_wedge_report.txt`). In that measurement the wedge
was not small for every host, and its main source, for every host but
employment, was the growth-neutrality term, absent from the forward form
in that version; for employment it was the autoregressive roots. The
measurement has not been repeated on the model of record, so the regime
table of Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> may compare regimes that differ
in this respect as well as in what is forward-looking. The forward host
carries its own growth-neutrality term,
$`g = 1 - \sum_j a_j - \mathrm{ec}/\left(1-\beta(1-\mathrm{ec})\right)`$
times the lagged growth of the trend the backward host’s own term reads
(for consumption, less the loading of its wage-bill growth leg), so that
it grows with its anchor on a balanced path. Consumption, mining
investment, non-mining business investment and dwelling investment carry
it; the price host carries the same coefficient on the deviation of the
inflation target, which makes it homogeneous in the target; the
employment host carries none, because its trend nets non-market
employment off trend employment and the term would read a cyclical
movement. The hybrid regime keeps the hosts’ belief expectations.

## What is tested

Every change to the model is certified on a battery. The full battery
runs every wall below; a light battery, used for single changes between
full batteries, asserts that the estimation-side walls hold and that the
no-shock path and every standard shock solve in R0, MCE and HY, and
regenerates and reads the class table, but does not re-run the long-run
probe or the horizon test. The model of record was certified on a light
battery with the forward-regime walls W1 to W3e run on it as well, so
the figures below for those walls are its own; the long-run and horizon
figures are those of the most recent full battery, a few changes
earlier. Three reads cited below come from earlier versions of the model
still: the roots of the backward map and the seven further R0 arms were
measured some weeks before the most recent full battery, and the
shock-scale ladder some weeks before that.

#### Estimation-side walls.

The pilot that estimates the blocks and builds the joint model asserts
thirteen walls before anything is simulated, most of them with a
negative control showing that they can fail. The model with its inverted
residuals must replicate the data on 1996:Q4–2026:Q2 to $`10^{-6}`$ in
log levels (the worst variable, unemployment, is at
$`3\times10^{-10}`$); the GDP identity’s residual must be at rounding; a
zero-residual counterfactual must depart from the data; the minted
expectation loadings must be finite and the loadings carried from the
feature reference must equal its values bit for bit; no declared
expectation component may be loaded at zero; the capital stocks must
equal ABS 5204’s published stocks at every June benchmark; simulated
potential output must equal the CES production function of the simulated
capital stock and effective labour supply; the output gap must be
centred and driftless; the weighted demand index, the nominal anchor and
the dwellings-per-capita scarcity gap must agree between the data bridge
and the compiled model; and the eight purchasers’-price tax contents
must reach the compiled model unchanged.

#### R0: reversion and long-run neutrality.

There is no eigenvalue or Blanchard–Kahn test anywhere in the model of
record (no `stoch_simul`, no `check`). The eigenvalues of the one-step
backward map at the end of the no-shock baseline are read, not walled
(`auspac/probes/system_roots_report.txt`): every root above one belongs
to a level that grows on the baseline (nominal GDP, the price level, the
capital stock, a nominal non-market account), the unit roots are
accumulators that feed nothing back (reporting levels and a residual
debt account), and none loads on a gap or a rate. The stability evidence
for R0 is measured reversion and long-run neutrality. The long-run probe
solves eighteen arms in each of the three regimes to $`T=200`$ and
scores each variable’s level at $`T`$ against its required value and
against its level 40 quarters earlier (a row inside tolerance but still
moving fails). A permanent change in population or labour efficiency
(each alone, and each together with world demand), participation, hours
or the NAIRU should move every real level one-for-one, and a permanent
rise in the inflation target should move every nominal level and leave
every real one unchanged. Of the 1,119 scored rows, 1,032 pass. The
target arm passes in all three regimes. In the permanent supply arms
every level passes except two. The non-mining business capital stock
falls short of its required move in every regime in the population,
participation, hours, efficiency and NAIRU arms, by 7 to 11 per cent of
that move (it ends 0.90 to 0.93 per cent higher after a 1 per cent
shock, against a tolerance of 0.05 percentage points), and settles
within tolerance when world demand moves with the supply shock. Exports
after the joint efficiency and world-demand arm end 1.06 per cent higher
in R0 and HY. The remaining failures are rows after temporary shocks, 19
in R0, 19 in MCE and 32 in HY. Each failing row is pinned and disclosed,
and a new failure stops the battery. Seven further R0 arms that the
class table does not carry (a transitory commodity-price rise, a farm
harvest, the mining gap and trend, the bulk-price wedge, the world farm
price and a trend-growth ramp) are read, not walled
(`auspac/probes/extra_arms_report.txt`). Linearity is stated as the
validity range of a shock-scale ladder in R0, the range of shock sizes
over which the peak GDP response per unit of shock stays within 10 per
cent of the unit shock’s: the policy rate up to $`\pm300`$ bp, a
permanent commodity-price change from $`-10`$ to $`+20`$ per cent, a
permanent world-demand change up to $`\pm4`$ per cent, and government
consumption from 1 to 4 per cent of GDP. The ladder’s commodity-price
falls of 20 and 40 per cent lie outside it. A scenario leg outside these
ranges prints a warning. The ladder was run on an earlier version of the
model (`auspac/probes/scale_ladder_report.txt`).

#### MCE and HY: residual, terminal, horizon, guess independence.

Uniqueness is not tested: a perfect-foresight solve finds a path, not
the set of paths. What is tested: (i) the relative residual of the
solved path on every equation, wall $`10^{-10}`$ (the forward model
solved from its own history reaches $`9\times10^{-15}`$); (ii) the
terminal condition’s fixed point; (iii) horizon insensitivity, the
consumption response at $`T=200`$ against $`2T=400`$, wall $`10^{-3}`$
relative on the reported window (measured $`6\times10^{-6}`$); (iv)
guess independence (wall W1): two solves of the no-shock path from
independent starting paths agree to $`7\times10^{-13}`$ against a wall
of $`10^{-8}`$; (v) reversion of the forward expectation states (W2):
after the transitory policy-rate shock each of the six PAC hosts’
forward expectations falls late in the horizon to less than a hundredth
of its peak (the slowest to $`3\times10^{-3}`$ of it); (vi) permanence
(W3): a permanent 10 per cent rise in the commodity-price trend stays in
the level, flat and undiminished.

#### Growth neutrality of the forward targets (W3e).

A permanent shock to a level must not change a growth rate permanently.
The wall solves the permanent commodity-price arm and its control at
$`T=320`$, measures the deviation of each PAC host’s target growth in
three late windows (around quarters 100, 150 and 200), and estimates the
rate at which it decays. A host passes at a rate up to 0.99288 (a
half-life of 97 quarters); between that and 0.999 it is a warning,
printed and disclosed; at or above 0.999 it fails, unless its late
deviation is below a materiality floor of $`10^{-4}`$ of the shock a
quarter. On the model of record four hosts pass (mining investment,
non-mining business investment, dwelling investment and market hours, at
rates of 0.973 to 0.992); the market price host is a warning, decaying
at 0.996 a quarter; and the consumption host’s deviation does not decay
between the windows around quarters 100 and 150 (a measured rate of
one), so the wall scores it at or above 0.999, but its late deviation is
about 35 times smaller than the floor. The wall’s power is shown on
every run: planted terminal defects and a real permanent change in
commodity-trend growth must make it fire, and they do. The same arm
reports, without a wall, that the long-run elasticity of mining
investment to the commodity price is about 0.59 at quarter 190, against
an imposed elasticity close to one: its error correction is slow, and
the transition is incomplete at that horizon by construction.

#### Negative controls.

Every forward wall is seen to fail somewhere on each run: a permanent
commodity-price shift fails the reversion criterion, a transitory one
fails the permanence criterion, and a solve cut off after three Newton
iterations fails the residual wall.

#### Identities.

The expenditure and production measures of GDP are tied by construction.
The real statistical discrepancy is exogenous and zero on the
projection. The nominal discrepancy’s share of nominal GDP is exogenous
and holds its no-shock path, so nominal market value added is the
residual of nominal GDP and the discrepancy absorbs nothing of a shock;
the difference between the market value-added price and the expenditure
deflators shows instead as a market margin that reaches household income
through the distributable surplus. The nominal identities (the household
and government accounts, the current account and net foreign assets) are
exact accounting, asserted as identity-residual walls by the gate
scripts rather than printed as diagnostics. Value added in the five
sectors (mining, non-mining market, non-market, dwellings, agriculture)
plus taxes less subsidies on products adds exactly to GDP, and each
sector’s nominal value added equals the ABS current-price value added on
history. Market-sector output is the residual of the expenditure measure
of GDP; a guard decomposes it, on every arm and quarter, into the market
sector’s input–output content of each demand component and the terms
that have no input–output column (imports away from their input–output
content, inventories, the farm harvest not yet shipped), so that the
residual is an account and not a plug. The ratio of net foreign assets
to GDP accumulates the nominal trade balance less the income paid
abroad, chiefly to the foreign owners of mining out of the sector
layer’s mining surplus net of company tax and royalties; it is diluted
by nominal growth and revalued when the exchange rate moves. A failure
of any identity wall is a stop, never a comparator.

#### Ties between the tools and the published responses.

Every scenario is tied to the fired shock and the fired shock to the
published class table: a conditioned one-quarter $`+100`$ bp policy-rate
path must equal the directly fired `eps_i` arm to $`10^{-9}`$ (wall
C-EQ), and that arm’s GDP peak must equal the published class-table cell
to its printed precision (C-CT); in a surprise sequence the one-quarter
surprise must equal the announced one-quarter path (C-EQ-S). The class
table (`auspac/probes/class_table_report.txt`) is regenerated by every
battery and scored against the class bands, and the regime table of
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> is generated from it, so no
response number in this paper is typed.

## The units doctrine

Estimation and simulation work in two unit classes. *Percent-class*
objects are measured in percent: inflation and nominal interest rates in
percent per quarter, the unemployment gap in percentage points, the real
exchange-rate gap in per cent, and several price indices and the nominal
exchange rate carried as 100 times their logarithm. *Fraction-class*
objects (most log levels of volumes, the output gaps, the change in
commodity prices) are measured as fractions — a 1 per cent deviation is
the number $`0.01`$ — and are displayed at $`\times100`$ for
readability. The class is a property of each variable, stated in
Appendix <a href="#app:variables" data-reference-type="ref"
data-reference="app:variables">15</a>, and is not read from its name. A
cross-class coupling carries a *visible* $`\times100`$ or $`\div100`$
bridge in the equation: the wage equation divides the unemployment
present value and the inflation anchor by 100, the non-resource export
equation divides the exchange-rate gap by 100, and the unemployment gap
is 100 times a fraction-class employment gap. An implicit rescaling
inside a coefficient is the seam that produced repeated factor-of-100
errors in this project’s history and is not permitted.

## The feature reference’s diagnostics (frozen)

The levels model this model was ported from, `archive/au_pac.mod`, is
frozen and its diagnostics are not re-run. It was compiled under three
regimes selected by a preprocessor flag, linearised around an analytic
steady state, and gated by eigenvalue conditions: a bounded backward
transition in its VAR regime and Blanchard–Kahn order in its hybrid and
full-MCE regimes, with a monetary-IRF sanity bound on each. Its gate
reports, IRF pins and growth-neutrality tables are kept under
`archive/gates`, `archive/pins` and `archive/paper` and are read only
for comparison; none of them is evidence about the model of record.

## What the solution diagnostics do not establish

The walls above verify that each solution is *internally consistent and
well behaved*: residuals at the wall, exact identities, reversion,
long-run neutrality up to the pinned rows, horizon insensitivity, growth
neutrality of the forward targets, and the ties between tools and
published responses. They are silent on three distinct questions. First,
uniqueness of the perfect-foresight paths is not tested; no determinacy
or saddle-path count is claimed, and no stochastic simulation is run.
Second, whether the model’s parameters are identified by the data: the
behavioural coefficients are estimated block by block (nonlinear least
squares for the PAC hosts, OLS and SUR for the rest), not by a system
likelihood, so the rank and order conditions of and are not the
conditions under which the estimates were obtained; identification is
handled at the level of the equation and disclosed parameter by
parameter (estimated, imposed or calibrated;
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>), and every block report prints
the native estimate against each carried value with its $`t`$-statistic.
Third, forecast accuracy:
Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a> reports it, and it is not favourable.
Two limits of the walls themselves should also be read with them: the
growth-neutrality wall scores the targets of the PAC hosts after one
permanent shock, not every equation after every shock, and a change
certified on a light battery has not been re-scored on the long-run
probe until the next full battery.

# Forecast Validation

The responses of
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> characterise the model’s
conditional dynamics and say nothing about forecast accuracy. This
appendix reports what the model of record does as a forecaster, in two
exercises: a pseudo-out-of-sample evaluation over the origins 2010–2024,
and four historical episodes replayed from the record model with the
episode’s drivers imposed. Both are reported with the result that is
unfavourable to the model, and neither is a real-time record: the data
are the final 2026Q2 vintage throughout, so the results are free of the
revision penalty a genuine forecast record carries. Both were run on the
model of record as it stood in October 2026, before the industry layer’s
accounting, the deflators, the external accounts, the house-price law
and the expectations of the backward regime were revised; they have not
been re-run on the present model and are evidence about that earlier
version.

## The pseudo-out-of-sample evaluation

The exercise runs the forecasting mode exactly as production runs it
(R0, the add-factored backward projection from the data-launched
baseline;
Appendix <a href="#app:solution:method" data-reference-type="ref"
data-reference="app:solution:method">18.1</a>) at every origin from
2010Q1 to 2024Q2 and scores GDP year-ended growth, CPI year-ended
inflation, the unemployment rate and the cash rate at horizons
$`h=1,2,4,8`$ against the outturns and against three benchmarks
re-fitted at each origin: no change, an AR with lag order chosen by BIC,
and a small Bayesian VAR. Three tiers differ in what is re-done at each
origin: a fixed tier that re-launches today’s model at the origin (the
most look-ahead), a relaunch tier that also re-fits the baseline’s
steady-state scalars, and the *recursive* tier, pre-registered as the
headline, in which the whole pipeline — the data bridge, every block
re-estimated on data cut at the origin, the joint model rebuilt and
gated — runs in a scratch clone before the forecast. Unemployment and
the cash rate are scored launch-anchored (the observed value at the
origin plus the model’s forecast change) because the model’s own series
are not the observed ones on history; the raw levels are reported as
secondaries and do not change the conclusions. Everything is
pre-registered in
`research/forecasting/forecast_evaluation_2026-10-01/PREREG.md` and
reported in `REPORT.md` beside it.

#### The headline, as pre-registered: incomplete, and not favourable.

Only 25 of the 43 headline origins could be run recursively, all of them
before the pandemic (2010–2017): at every post-pandemic origin the
re-estimated pipeline fails to replicate its own history on the
price-level chain, a defect diagnosed and carried as an open ruling (row
DB4.1). Under the pre-registered claim rules the exercise is therefore
INCOMPLETE and the model *may not be described as forecasting any of the
four variables better than the AR benchmark*. On the 25 origins that
ran, the recursive forecast has a lower root-mean-square error than the
AR benchmark in 3 of the 16 headline cells (significant at 5 per cent in
one, Diebold–Mariano with the small-sample correction), and the AR
benchmark is significantly better in 8; against no change the model is
better in 0 of 16 cells; against the Bayesian VAR in 4. By ruling R200
the 18 headline origins without a recursive run were run on the record’s
estimates (launch at the origin, the baseline’s scalars re-fitted
there); all 18 pass their walls. The resulting 43-origin *composite* is
a coverage statement, not the pre-registered test, because those origins
carry the look-ahead the recursive tier removes: on it the model has a
lower RMSE than the AR in 6 of 16 cells (2 significant) and is
significantly worse in 8; on the 11 post-pandemic origins alone it is
lower in 9 of 16 but significantly so in only one. The post-pandemic
forecasts therefore rest on the full-sample estimates, which is
disclosed: the model is not re-estimated on samples ending 2020–2022.
Unemployment is the weakest variable (RMSE 3.3 to 7.5 times the AR’s at
every horizon), and most of its error at short horizons is a systematic
launch dive: the forecast falls about 0.6 percentage points in the first
quarter and 1.2 by the second while the outturn is unchanged. GDP growth
is 1.5 to 4.6 times worse than the AR at every horizon; CPI inflation is
close to the AR (ratios 1.09 to 1.40, none significant); the cash rate
beats the AR at $`h\geq2`$ but loses to no change at every horizon. The
feature reference gave the same answer on its own evaluations (0 of 6
valid cells against the random walk); the dd evaluation is the larger,
quarterly, recursively re-estimated test of it.

#### The headline re-run on the model of record (2026-10-12): complete.

Row RI.G (register §1.-796, §1.-797) traced the post-pandemic failure to
two lags fitted through the pandemic quarters — the price host’s (2.23
on a sample ending 2022Q2, an explosive value with an implausibly small
standard error) and the wage equation’s — and estimates both with one
free dummy per quarter of 2020Q1–2021Q4, the device the employment host
already used. The recursive pipeline then runs at 47 of the 58 origins
and at 42 of the 43 headline origins, so the pre-registered test is
complete. With the scorer, benchmarks and claim rules unchanged, the
recursive forecast has a lower RMSE than the AR benchmark in 6 of the 16
headline cells (3 significant) and the AR is significantly better in 9;
against no change the model is better in 8 of 16 (no change
significantly better in 7); against the Bayesian VAR in 6. Only the cash
rate may be described as forecast better than the AR (ratios 0.54 to
0.72 at $`h \geq 2`$, significant), and it is also lower than no change
at every horizon though not significantly. Unemployment remains the
weakest variable (2.9 to 4.0 times the AR), and GDP growth is 1.5 to 3.5
times worse. This is not a same-sample comparison with the paragraph
above: the origins differ and the model changed in between. Samples
ending 2019Q2–2021Q4 still cannot be re-estimated.

#### The launch dive, traced.

The first quarters’ unemployment move is the employment host’s momentum
term — about 0.8 times the launch quarter’s observed employment growth,
compounded by the output-growth leg and the belief expectation — while
the error correction towards the employment target pulls the other way
and the launch add-factor is an order of magnitude smaller (row DB4.2,
five historical launches). Since the launch add-factor row (register
§1.-728) the employment target starts at its launch level; the host’s
momentum term remains, and the no-shock projection’s launch swing is a
disclosed property (disclosure 6) that scenarios, published as
deviations, do not carry.

## Four episodes, replayed

A different question is whether the model, given the drivers of an
episode, reproduces its shape. Four episodes were replayed from the
record model launched at the origin — the mining boom (2003Q4, forty
quarters), the global financial crisis (2008Q2, twelve), the mining
unwind (2012Q2, twenty) and the pandemic (2019Q4) — each run twice:
conditioned on the outturn paths of the episode’s drivers (commodity
prices and world demand for the mining episodes; the eight foreign and
fiscal drivers for the crisis) and unconditional, with the policy rule
on and the exchange rate endogenous. These are in-sample replications,
not forecasts: the record’s estimates were fitted on data to 2026Q2.
Table <a href="#tab:oos_episodes" data-reference-type="ref"
data-reference="tab:oos_episodes">21</a> gives the root-mean-square
errors against the no-change benchmark; the per-episode tables with the
AR and Bayesian-VAR benchmarks, the biases and the sign counts are in
`evidence/db4/episodes/SUMMARY.md` under the deployment-blockers
programme folder.

<div id="tab:oos_episodes">

<table>
<caption>Episode replications on the record model: RMSE, conditioned on
the episode’s drivers, against the no-change benchmark (DB4.3;
percentage points, or per cent for the volume series)</caption>
<thead>
<tr>
<th style="text-align: left;">Episode (origin, horizon)</th>
<th style="text-align: left;">Variable</th>
<th style="text-align: right;">Conditioned</th>
<th style="text-align: right;">Unconditional</th>
<th style="text-align: right;">No change</th>
<th style="text-align: right;">Reading</th>
</tr>
</thead>
<tbody>
<tr>
<td style="text-align: left;">Mining unwind (2012Q2, 20)</td>
<td style="text-align: left;">GDP growth (y/y)</td>
<td style="text-align: right;">1.41</td>
<td style="text-align: right;">1.40</td>
<td style="text-align: right;">1.84</td>
<td style="text-align: right;">direction and size reproduced</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">CPI inflation (y/y)</td>
<td style="text-align: right;">0.69</td>
<td style="text-align: right;">1.21</td>
<td style="text-align: right;">0.94</td>
<td style="text-align: right;">beats every benchmark</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">Mining investment (% from launch)</td>
<td style="text-align: right;">22.5</td>
<td style="text-align: right;">28.1</td>
<td style="text-align: right;">54.1</td>
<td style="text-align: right;">the decline reproduced</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">Nominal effective rate (pp from
launch)</td>
<td style="text-align: right;">6.5</td>
<td style="text-align: right;">7.6</td>
<td style="text-align: right;">17.1</td>
<td style="text-align: right;">the depreciation reproduced</td>
</tr>
<tr>
<td style="text-align: left;">Mining boom (2003Q4, 40)</td>
<td style="text-align: left;">GDP growth (y/y)</td>
<td style="text-align: right;">1.76</td>
<td style="text-align: right;">1.51</td>
<td style="text-align: right;">1.42</td>
<td style="text-align: right;">no better than no change</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">Mining investment (% from launch)</td>
<td style="text-align: right;">72.4</td>
<td style="text-align: right;">115.4</td>
<td style="text-align: right;">101.0</td>
<td style="text-align: right;">the surge under-predicted (bias <span
class="math inline">−62</span>); unconditional, it falls</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">Nominal effective rate (pp from
launch)</td>
<td style="text-align: right;">8.9</td>
<td style="text-align: right;">25.7</td>
<td style="text-align: right;">12.5</td>
<td style="text-align: right;">the AUD appreciates too little (bias
<span class="math inline">+3.6</span>)</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">Non-mining market output (%)</td>
<td style="text-align: right;">2.5</td>
<td style="text-align: right;">5.1</td>
<td style="text-align: right;">17.2</td>
<td style="text-align: right;">tracks</td>
</tr>
<tr>
<td style="text-align: left;">GFC (2008Q2, 12; eight drivers)</td>
<td style="text-align: left;">Unemployment rate</td>
<td style="text-align: right;">0.35</td>
<td style="text-align: right;">0.75</td>
<td style="text-align: right;">0.99</td>
<td style="text-align: right;">the model’s strength (bias <span
class="math inline">−0.03</span>)</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">GDP growth (y/y)</td>
<td style="text-align: right;">2.82</td>
<td style="text-align: right;">1.61</td>
<td style="text-align: right;">0.90</td>
<td style="text-align: right;">over-predicted: the domestic collapse is
not in the drivers</td>
</tr>
<tr>
<td style="text-align: left;"></td>
<td style="text-align: left;">Cash rate</td>
<td style="text-align: right;">3.45</td>
<td style="text-align: right;">3.38</td>
<td style="text-align: right;">3.08</td>
<td style="text-align: right;">the rule stays about 3 pp above the
cuts</td>
</tr>
<tr>
<td style="text-align: left;">Pandemic (2019Q4)</td>
<td style="text-align: left;">—</td>
<td colspan="4" style="text-align: left;">cannot launch: the residual
demand component is negative at 2019Q2–2020Q1 launches (evaluation class
3)</td>
</tr>
</tbody>
</table>

</div>

A ten-leg GFC run that also imposed the cash rate and the exchange rate
missed those two legs after the conditioning loop’s iteration cap and is
reported as indicative in the evidence file, not here.

## What the validation evidence supports

Read together, the two exercises support a narrow claim and refute a
broad one. The narrow claim is that the model, given the right drivers,
reproduces the direction and much of the size of a terms-of-trade
unwind, the exchange rate’s path through it, and the labour-market side
of the financial crisis. The broad claim it refutes is that the model is
an unconditional forecasting device: on the pre-registered recursive
test it does not beat no change in any headline cell, its unemployment
forecast dives at launch, and before the two pandemic lags were
estimated with quarterly dummies it could not be re-estimated
recursively at any post-pandemic origin. Two mechanisms in the episodes
are the same two the comparator exhibits flagged at the time: the
commodity-price-to-exchange-rate channel was too weak (the boom’s
appreciation under-predicted) and the mining-investment response to
commodity prices too small, both carried to the principal as blockers B5
in the deployment-blockers programme. The feature reference’s own two
evaluations, frozen under `archive/forecast/`, reached the same verdict
on their smaller samples and are not re-run.

# The Model of Record

This appendix collects the record facts of the model of record: its
dimensions, the estimates it makes on its own history, and the
declaration and amendments it carries
(Section <a href="#sec:properties:record" data-reference-type="ref"
data-reference="sec:properties:record">11.1</a>). Its blocks are
described in Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>–<a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>; the feature reference it
was ported from is kept in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>.

#### Dimensions.

AUSPAC compiles to 570 endogenous variables (471 declared and 99
preprocessor auxiliaries), 244 exogenous shocks and 880 parameters
across thirteen blocks. Model state is queried with
`python3 auspac/aux/model_facts.py <name>`, which answers from the
compiled *dd* model and refuses to answer from a stale model object;
`--prod` queries the *ll* feature reference instead.

#### Estimation on the model’s own history.

The coefficient policy is unchanged from the *ll* form: theory targets
are imposed, speeds and short-run dynamics are estimated, and a
parameter is calibrated only where the data cannot identify it. In the
*dd* model each speed or short-run coefficient was re-estimated on the
model’s own history conditional on the imposed legs of its equation, and
adopted only where its $`t`$-statistic is at least 1.96; otherwise the
ported value is held.
Table <a href="#tab:h:r89" data-reference-type="ref"
data-reference="tab:h:r89">22</a> lists every such decision, read from
the block reports. Three further significant estimates were *refused*
because, adopted, they broke a correctness wall of the exact long-run
tier: a much slower mining-investment error-correction speed and a much
slower non-resource-export speed each left a capital or external stock
outside its long-run tolerance at the 200-quarter horizon, and the
capital-gap feedback on business investment was estimated with the wrong
sign. Each refusal is disclosed (register §1.-602, §1.-604, §1.-613).
Two have since been revisited: the mining-investment speed is now
calibrated between the native estimate and the ported value, and the
non-resource export host’s speeds are estimated in a form that adds the
same-quarter change of its target. The rule has also been departed from
in both directions, each case disclosed: the house-price law’s
error-correction speed is adopted below the threshold because the data
reject the reference’s speed far more decisively, and the speeds of
market hours and the value-added price and the house-price law’s
loadings are calibrated where the data do not identify them or the
class’s practice was preferred to the native estimate. The consumption
host’s speeds, whose regressors are built after its block runs, were
tested after the full pipeline and are not rejected (register §1.-607).

<div id="tab:h:r89">

| Block   | Parameter      | Status              | Live value | Estimate | $`t`$ | Row   |
|:--------|:---------------|:--------------------|-----------:|---------:|------:|:------|
| imports | `au_ecm_pac_m` | adopted             |     0.1515 |   0.1515 |  3.59 | E1-m  |
| imports | `au_m_pac_L1`  | adopted             |     0.1455 |   0.1455 |  2.21 | E1-m  |
| prices  | `au_pq_pac_L1` | adopted             |     0.5847 |   0.5847 |  7.30 | E1-pq |
| wages   | `au_w_pac_L1`  | calibrated (ruling) |     0.1400 |   0.0317 |  0.38 | SP.W1 |
| wages   | `au_w_index`   | calibrated (ruling) |     0.1400 |   0.2334 |  1.90 | SP.W1 |

The dd-form models own estimates under R89: each speed or short-run
coefficient re-estimated on the models history, conditional on the
imposed legs of its equation, adopted if $`|t|\ge1.96`$ and otherwise
held at the ported value, or calibrated by ruling (the wage lag and
indexation, R276).

</div>

#### Comparator responses.

The class bands the declaration is judged against are transcribed from
the reference papers. A fuller dataset — the impulse-response paths of
eighteen comparator models across the eight reference papers, read from
each paper’s charts in one schema with an impact-aligned horizon — is
maintained in `research/comparators/comparator_irfs_2026-09-26/` for
overlay charts of standard shocks.

# The Feature Reference

<span id="app:ref_equations"
label="app:ref_equations"></span><span id="sec:c_target"
label="sec:c_target"></span>

The model of record was ported from a levels-form model of the same
family, `archive/au_pac.mod`, which is frozen as the *feature
reference*. The full paper reproduces, as its Appendix R, the main-text
description of the reference’s blocks (including its consumption
target), its properties and its equation, variable and parameter
appendices, verbatim as they stood before the model of record replaced
it. That material is omitted from this abridged version. Every number in
it is the reference’s, not the record’s.

[^1]: The MCE and HY no-shock paths use different baseline calibration
    pairs (disclosure 9).

[^2]: The smoother is one of the calibrated legs whose sensitivity at
    half and double its value is reported as disclosure 32.

[^3]: The compiled slot also adds back three further legs of the
    equilibrium rate (public absorption, private demand and a
    world-demand correction of the trade term) and nets a leaky spread
    integral; the first three are switched off and the integral receives
    no input in the model of record, so all four are zero.

[^4]: The profile is computed on a flow target without the stock term or
    the capital scale. Evidence:
    `auspac/blocks/business_inv_block_report.txt`; disclosures 30
    and 42.

[^5]: The reference’s commodity-price legs in the food and energy laws
    are structural zeros in the reference and are written out.

[^6]: The adjustment is a forecasting-mode convention of the baseline
    (`auspac/parity/auspac_baseline.m`); it does not enter impulse
    responses, which are deviations from the no-shock path.

[^7]: The class band for this response comes from temporary
    terms-of-trade shocks, so it is a weak comparator for a permanent
    one; the Reserve Bank’s estimates of the long-run elasticity lie
    further from the band than the model does.

[^8]: The declaration and its amendments are
    `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`.
    The scoreboard of
    Table <a href="#tab:properties_dd_scoreboard" data-reference-type="ref"
    data-reference="tab:properties_dd_scoreboard">14</a> is
    `auspac/ledger/ISDL1.done`, recomputed from the battery’s reports by
    `auspac/aux/check_three_regime.py`; the light-battery lines quoted
    in the text are those of the record’s own battery in the same
    folder, and the forward walls are
    `auspac/gates/pf_gates_auspac_report.txt`.

[^9]: For depth $`m=1`$ the characteristic polynomial reduces to
    $`\lambda^2 - (1 + a_0 + \omega)\lambda + a_0 = 0`$, where
    $`\omega \equiv \sum_{i \ge 0} d_i = c_y/(c_y+c_\Delta)\cdot(1-\chi)^{-1}`$.
    The stable root $`\chi`$ is the smaller root of this quadratic. For
    $`m=2`$ the polynomial is degree 3, and for $`m=4`$ it is degree 5;
    in each case $`\chi`$ is the unique real root in $`(0,1)`$.

[^10]: This is the FR-BDF device (, Section 3.2.2; , Section 3.2): “the
    growth-neutrality correction $`[1 - \sum a_k - \sum d_i]\,g`$ on the
    balanced growth path.” ECB-BASE and ECB-MC apply the same correction
    (Adjemian et al. 2024, Sections 2.3–2.4; Angelini et al. 2025,
    p. 14).

[^11]: This derivation follows (Section 3, equation 13) and (Section
    3.2), who show that under $`m=1`$ the PAC recursion reduces to an
    AR(1) in the forward present value. The coefficient
    $`(1-b_0)\beta_{pac}`$ is the product of $`(1-a_0)`$, the fraction
    of the gap not corrected this period, and $`\beta_{pac}`$, the
    discount factor; it lies in $`(0,1)`$ for any speed in $`(0,1)`$.

[^12]: The user-cost PV coefficient is fixed at the CES elasticity by
    the firm’s first-order condition; it is not a free parameter.
    Diagnostics were run at both $`0.5178`$ and $`0.5366`$; the
    rejection is invariant to which value is used.

[^13]: Only quarter-on-quarter growth rates of the BIS index enter the
    spliced series; its level is discarded by the chain-link at 2003:Q3.
    The house-price gap the dwelling block reads is formed in the block
    from the spliced level deflated by the CPI.
