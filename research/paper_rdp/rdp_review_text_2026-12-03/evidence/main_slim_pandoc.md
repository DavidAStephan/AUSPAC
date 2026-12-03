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
rate reprice existing loans without borrowers having to refinance,
whereas in economies with fixed-rate mortgage markets the payment
channel works mainly as households take out new loans or refinance . In
AUSPAC the effective interest rates on household debt and deposits
follow the cash rate gradually, and the change in interest flows reaches
spending through the household account’s net liquid assets rather than
through a separate cash-flow term
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>). The mining sector that drives
the terms of trade is largely foreign-owned (about 70 per cent in the
model’s accounts) and import-heavy in its capital build-out. Its
investment equation in AUSPAC carries no domestic interest-rate term, so
monetary policy reaches mining investment only indirectly, mainly
through the exchange rate; an estimated multi-sector model of the
Australian economy finds a resource-investment response to a tightening
broadly in line with investment elsewhere . These properties are not
decorative. They shape the exchange-rate channel in a commodity boom (an
appreciation crowds out tradeables before higher mining investment and
capacity lift output), the relative weight of the cash-flow and the
cost-of-capital channels in monetary transmission, and the properties of
terms-of-trade simulations, which depend on how mining capacity,
commodity cash flow and its foreign ownership are modelled. A model
built for Australian policy analysis has to carry that structure
explicitly, and to carry it in a form that is transparent enough to be
interrogated and audited as the data evolve.

This paper documents **AUSPAC**, a multi-industry semi-structural
macroeconometric model of the Australian economy built in the tradition
of FR-BDF and its European successors, ECB-BASE and ECB-MC . The design
is a system of long-run targets — relationships imposed from economic
theory, which the Australian data do not always support as cointegrating
— and short-run Polynomial-Adjustment-Cost (PAC) error-correction
equations that govern the speed and shape of adjustment towards those
targets, closed by an explicit expectations layer whose present values
feed each forward-looking behavioural equation. The value-added price is
the main case of a target the data do not clearly support: the
Australian evidence that its markup over trend unit labour cost, net of
capital deepening, the model’s only real-wage level anchor, is
cointegrated is mixed, depending on the lag length and the sample, so
the target is imposed and the inflation responses are conditional on
that imposed specification
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). Theory targets are imposed, a
coefficient is adopted from an Australian estimate only when its
$`t`$-statistic reaches 1.96, and otherwise the feature reference’s
value is carried and the Australian estimate is printed against it as an
anchor test; error-correction speeds that the Australian data do not
identify are calibrated, each disclosed with the test against the value
it replaces, and the growth-neutrality corrections are minted by
Dynare’s PAC machinery. The household and investment blocks also use
other routes, each disclosed where it applies: the household cash-flow
legs are set to zero unless an estimate is significant with the sign
theory gives, rather than held at the reference’s value; new terms the
data do not identify, such as the dwelling target’s user-cost pair and
stock loading, are calibrated at Australian point values; the
consumption speed alone is moved to FR-BDF’s value inside the Australian
range, an exception to the policy; and the mining host’s short-run legs
are carried at conditional estimates below the threshold, because the
reference’s values belong to a specification that fits the Australian
data worse
(Section <a href="#sec:dd_investment_prov" data-reference-type="ref"
data-reference="sec:dd_investment_prov">6.4</a>). Most block samples run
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
preserving long-run monetary neutrality. The ECB-(RE)BASE paper and the
ECB-MC country blocks contribute the three-regime expectation
architecture
(Section <a href="#sec:intro_contributions" data-reference-type="ref"
data-reference="sec:intro_contributions">1.3</a>) and the form of the
consumption target, which reads households’ non-property income relative
to potential income and their balance-sheet stocks.

The departures from the reference models are all motivated by Australian
economic structure. First, the single-sector production block is
replaced by a five-way value-added disaggregation, so that the channels
through which commodity and terms-of-trade shocks work — mining
investment and capacity, resource export volumes, commodity cash flow
and its foreign ownership — are explicit rather than averaged into one
aggregate supply block. Second, the equilibrium real exchange rate
follows the commodity-price trend, alongside a trade term in world
demand relative to home supply, while the cyclical gap adjusts towards
the discounted expected real-interest differential and carries a
commodity-cycle leg, so that a permanent terms-of-trade gain leaves a
durable real appreciation. The gain also lifts mining investment, which
raises potential output through the mining capital stock, part of total
capital in the aggregate production function, while mining capacity,
which accumulates past mining capital growth with time-to-build lags,
sets mining output and resource export volumes. Third, the household
block is substantially richer than the FR-BDF residential investment
equation: a household account carries three balance-sheet stocks —
liquid assets net of mortgage debt, on which interest accrues at
effective debt and deposit rates that follow the market rates, illiquid
financial assets revalued with equity prices and the ten-year yield, and
housing revalued with house prices — and the house-price equilibrium
capitalises a housing user cost and a stamp-duty gap. Fourth, the policy
rule responds to the unemployment gap rather than the output gap,
following the RBA practice documented in and .

Not every departure is an adaptation to local structure; on a small
number of margins the Australian model carries machinery that some of
its references do not. Its inflation anchor is semi-endogenous, adapting
to realised CPI inflation around the target rather than being fixed, a
richer treatment than FR-BDF’s and comparable to the filtered inflation
attractors of ECB-BASE and ECB-MC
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
balanced-growth coherence and long-run neutrality are measured in the
assembled model rather than assumed: on the no-shock projection
potential output and expenditure GDP grow within 0.001 percentage point
of the assumed drift of 0.5537 per cent a quarter (in the balanced-path
probe’s latest run, on an earlier version of the model), and permanent
supply shocks are scored on whether they scale GDP one for one at
$`T=200`$, where the references state these properties as assumptions
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). The growth-neutrality correction
in each host, which imposes the restriction equation by equation, is
inherited from the references rather than a departure: it is minted with
the host’s expectation in R0 and HY, and in MCE the forward recursion
carries its own term in the four spending hosts
(Section <a href="#sec:intro_contributions" data-reference-type="ref"
data-reference="sec:intro_contributions">1.3</a>). The departures in
this paragraph are reported as structural differences, not as evidence
of superior fit; none of them has been validated against an Australian
moment the references were also fitted to.

## Relation to the Australian model literature

Two families of models provide the most direct Australian comparators.

**MARTIN** is the RBA’s main full-system macroeconometric model. Most of
its equations are error-correction equations; inflation expectations are
exogenous, and its policy rule measures spare capacity by the
unemployment gap. It models mining and non-mining investment, and
resource and non-resource exports, separately, but it has no
production-side partition of value added by industry. The monetary
impulse-response comparison in
Section <a href="#sec:properties_dd_australia" data-reference-type="ref"
data-reference="sec:properties_dd_australia">11.5.1</a> shows that
AUSPAC and MARTIN agree on the sign and broad magnitude of monetary
transmission: after a 100 basis-point tightening output falls by a few
tenths of a per cent, somewhat less and later in AUSPAC (after two to
two and a half years) than in MARTIN (after about one year), while
AUSPAC’s inflation response is about twice MARTIN’s. The comparison is
of reported responses: the policy-rate paths behind them are not
matched, so the differences reflect the rate paths as well as the
models’ transmission. AUSPAC’s contribution relative to MARTIN is the
explicit PAC microfoundation, the three interchangeable expectation
regimes, and the five-way production-side partition, which makes the
commodity channels of terms-of-trade simulations explicit.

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

Four technical contributions distinguish AUSPAC from the existing
Australian model suite; where a contribution has a precedent in the
reference models or elsewhere, the precedent is named with it.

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
elasticity $`\sigma = 0.5366`$, imposed. Mining is a capacity-set supply
chain whose investment follows the Australian-dollar commodity price and
carries no direct interest-rate term; the non-market sector is
demand-determined; dwellings is a Production-of-Rent quasi-industry; and
agriculture is a weather-driven, near-acyclical carve-out. The output
gap is expenditure GDP less aggregate potential,
$`\hat y_t = \ln Y^E_t - y^*_t`$, and non-mining market value added is
the exact residual of expenditure GDP, so production and expenditure GDP
agree in real terms on every projection.

**Second, PAC dynamics tested on Australian data.** Each behavioural
block is a Dynare block file estimated on Australian national accounts
data, with the growth-neutrality correction of each PAC host minted by
Dynare’s PAC machinery, imposed rather than tested, as in FR-BDF and
ECB-BASE (Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>). A coefficient is adopted from an
Australian estimate only when its $`t`$-statistic reaches 1.96;
otherwise the feature reference’s value is carried and the native
estimate is printed against it as an anchor test, except where the
reference’s value belongs to a specification that fits worse, as for the
mining host’s three short-run legs, which are carried at their
conditional estimates
(Section <a href="#sec:dd_investment_prov" data-reference-type="ref"
data-reference="sec:dd_investment_prov">6.4</a>). Every native fit of a
host’s speed, whether a likelihood profile or a nonlinear least-squares
fit, re-mints the host’s expectation and its growth-neutrality
correction at every candidate speed, so the intervals and rejections
quoted below compare complete PAC specifications, not regressions with
the expectation held fixed. One host’s error-correction speed is
estimated: dwelling investment’s, at 0.15, from a profile whose fit
carries a linear trend in the target gap, as FR-BDF 2026 does where a
target less its variable trends over the sample. Within that
specification the likelihood ratio rejects the slower speed of a fit
without the trend and the feature reference’s value; it is not a test of
the specification without the trend. The trend is a regressor of the fit
only, on the view that a fit without it reads the sample’s trend as slow
adjustment and biases the speed towards zero: the simulated law carries
no trend, so the projection does not continue the trend in the dwelling
target gap, a forecast’s level path rests on the re-basing of the law at
launch, and deviations from the no-shock path are unaffected. The other
speeds are calibrated and disclosed with the native estimates beside
them: consumption’s at 0.12, inside most of its Australian intervals;
business investment’s at 0.07, the top of its Australian interval;
mining investment’s at 0.03, inside a likelihood set that does not
exclude speeds near zero (the unconstrained fit runs to the zero
boundary), and held there for the model’s convergence (at the native
speed the long-run responses are still moving after fifty years), not
because the data favour it; market hours’ at 0.30, inside the native
estimate’s confidence interval; and the value-added price’s at FR-BDF’s
0.05, which the slower native estimate rejects
(Sections <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>
to <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). The wage Phillips curve takes the
slack form of ECB-MC, which follows in linking wage growth to the
unemployment gap; as in ECB-MC’s model code, though not its published
equation, which reads the current gap, the gap enters lagged one
quarter. Its own lag and consumer-price indexation are calibrated
(`au_w_pac_L1`, `au_w_index`), and its slope of about 0.18 per cent a
quarter per percentage point of the unemployment gap is the feature
reference’s slope re-expressed on the regressor the model simulates; the
Australian estimate in that form, about 0.22, falls just short of the
adoption threshold. The wage carries no real-wage level correction,
because the real-wage relation is enforced once, on the price side,
where the value-added price is a markup over trend unit labour cost as
in FR-BDF. The policy rule is a partial-adjustment rule on last
quarter’s inflation gap, measured against the target path, and
unemployment gap. Its smoothing ($`0.92`$) is calibrated, its inflation
weight ($`0.0815`$) keeps the long-run inflation response estimated on
Australian data (about $`1.02`$), and its unemployment weight
($`-0.0273`$) is carried from the feature reference, in the spirit of
the RBA’s documented unemployment-gap reaction . Estimated without the
quarters at the effective lower bound, the smoothing is $`0.94`$, whose
confidence interval contains the calibrated value.

**Third, three expectation regimes.** AUSPAC carries to Australia the
three expectation configurations that ECB-(RE)BASE and simulations of
FRB/US compare: expectations formed from backward-looking systems
throughout, model-consistent expectations in financial markets only, and
model-consistent expectations throughout. The backward joint model is
the forecasting and scenario regime (R0): every expectation is a fixed
linear combination of belief-VAR states and a few current observed
variables, among them the policy rate, except the present value of
household income in the consumption target, which is formed outside the
belief VAR from the lagged realised income ratio and a permanent-income
state, in R0 and HY alike; the model is simulated period by period. A
generator writes two forward models from it: a hybrid (HY), in which the
ten-year yield (a forty-quarter average of the model-consistent policy
path) and the exchange rate’s discounted sum of expected real-interest
differentials are forward-looking while the PAC hosts keep their belief
expectations (the counterpart of the ECB-(RE)BASE setting in which only
financial markets and the exchange rate are model-consistent, not of the
broader setting that paper calls hybrid), and full MCE, in which each
host’s expectation block is replaced by an $`m=1`$ forward recursion on
its live target, with its own growth-neutrality term in the four
spending hosts, and permanent income and the expected inflation in the
household real rates are also forward. The forward regimes are solved by
perfect foresight to $`T=200`$ and published as deviations from their
own no-shock paths; no determinacy claim is made for them. Under a
one-quarter 100 basis-point tightening GDP troughs at $`-0.32`$ per cent
in R0 (quarter 10), $`-0.31`$ in MCE (quarter 8) and $`-0.34`$ in HY
(quarter 10), all inside the class band: the three regimes give nearly
the same output response, MCE’s marginally the shallowest and HY’s the
deepest (Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>).

**Fourth, a commodity trend/cycle decomposition.** The total real
exchange rate is the sum of a permanent equilibrium $`\bar{s}`$ and a
stationary gap $`s^{gap}`$, a split that the IMF’s policy model for
Australia also makes, with an equilibrium linked to commodity prices
through the terms of trade ; what AUSPAC adds is the equilibrium’s
two-part reading of the commodity-price trend and the specification of
the gap’s dynamics. The equilibrium reads the commodity-price trend in
two parts, an immediate one with weight 0.214 and a slower one that
smooths the trend’s movement with a half-life of about three years
(`au_pcib_rho` $`=0.944`$, loading $`0.1856`$), for a long-run
elasticity of about 0.40, plus a trade term in world demand relative to
home effective labour supply in which the exogenous mining-output trend
enters at a net weight of 0.186 (`au_feer_qm`); capacity built by mining
investment does not enter the equilibrium rate. The gap adjusts by
partial adjustment, at a persistence of 0.775, towards the expected
real-interest differential against the United States, and carries a
commodity-cycle leg and an estimated autoregressive risk premium
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). The differential follows
FR-BDF’s uncovered-interest-parity benchmark but is summed with a
discount, as in , where FR-BDF’s equation sums it undiscounted. The
foreign owners’ share of mining income is paid out of the commodity
export receipts, net of depreciation, company tax and royalties, as an
income debit separate from the trade balance that net foreign assets
accumulate, so the direct accounting effect of a commodity windfall is
that residents keep their own share of it. In simulation net foreign
assets still fall well below their no-shock path after a permanent
commodity rise, and are still falling at quarter 400, because external
balance is the residual of an equilibrium calibrated on internal balance
(Section <a href="#sec:dd_trade_external" data-reference-type="ref"
data-reference="sec:dd_trade_external">9.3</a>). A permanent 10 per cent
rise in commodity prices, in which the commodity-price trend and the
observed world price rise together, appreciates the real exchange rate
by about 2.2 per cent on impact and 4.0 per cent in the long run,
against a class band of 1.0 to 1.5. GDP dips about 0.17 per cent by
quarter 5 in R0 and HY and then rises as mining investment and capacity
build, to $`+0.46`$ per cent at quarter 200 in R0 and to peaks of
$`+0.49`$ per cent in MCE (quarter 75) and $`+0.53`$ per cent in HY
(quarter 87), above the class band of 0.33 to 0.35, whose peer responses
are to temporary shocks
(Section <a href="#sec:properties_dd_australia" data-reference-type="ref"
data-reference="sec:properties_dd_australia">11.5.1</a>). Business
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
market: the five-way value-added partition, aggregate potential output
and the non-mining technology, and employment, unemployment and the wage
Phillips curve.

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
First, each behavioural block is fitted on its own, as a Dynare block
file `auspac/blocks/<block>.mod` with its driver: ordinary least squares
for the targets and non-linear least squares for the PAC hosts, on
Australian quarterly data from the mid-1990s to the June quarter 2026
vintage (samples start between 1993 and 1996, by block and equation; the
block sections report each one). Not every fit is adopted. Some
coefficients are taken from these estimates; others are calibrated, with
the fit kept as a test of the calibration
(Section <a href="#sec:dd_overview_pac" data-reference-type="ref"
data-reference="sec:dd_overview_pac">2.4</a>); the parameters of the
constant-elasticity production technology are imposed at the feature
reference’s values; and the shared core of the auxiliary belief systems
is carried from the feature reference, where it was estimated on data
ending in 2024, rather than re-estimated. The PAC expectation loadings
are then computed from the belief systems and the host parameters, a
calculation rather than a further estimation. Second, a builder
assembles the block equations, the hand-written national-accounts
identities and the expectation terms Dynare’s PAC machinery mints into a
single simulation model, `auspac/model/consumption_joint.mod`. The
backward regime, the probes, the scenarios and the forecasts solve that
file; the two forward regimes solve files generated from it
(Section <a href="#sec:dd_overview_regimes" data-reference-type="ref"
data-reference="sec:dd_overview_regimes">2.6</a>).
Table <a href="#tab:dd_overview_blocks" data-reference-type="ref"
data-reference="tab:dd_overview_blocks">[tab:dd_overview_blocks]</a>
lists its blocks.

<div class="center">

<div class="tabular">

@L2.6cmr L10.2cm@ **Block** & **Eqs** & **Behavioural core**\
Consumption & 36 & PAC host: household consumption (rent at its trend),
to a target on permanent income, the present value of disposable
non-property income, real-rate terms and three household balance-sheet
stocks; the household account that builds those stocks\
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
resource exports that follow mining output\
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
Generated & 25 & Derived objects of the joint build: the exchange-rate
present value, the equilibrium-rate legs, the trading gain,
external-account auxiliaries\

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

The trend components of the spending hosts’ targets share one real
drift, the sum of labour-augmenting efficiency growth and labour-supply
growth. It is a vintage-dependent constant (`au_g_y`, about 0.55 per
cent a quarter on the 2026Q2 vintage). Two targets have a different
trend: the market-hours target follows trend market hours, which grow
with labour supply alone, and the value-added price target carries a
nominal drift. Each PAC host carries a growth-neutrality correction,
written by the mint, so that the host grows with its target’s trend
component with no residual drift. On the backward regime’s no-shock
projection with trend drivers extrapolated, the balanced-growth
coherence probe measures potential output growing at 0.5531 per cent a
quarter and expenditure GDP at 0.5533, and every expenditure component
within about 0.001 percentage points of the common rate, over the last
forty quarters of a four-hundred-quarter projection
(`auspac/probes/bgp_coherence_probe_report.txt`). These figures come
from an earlier build of the model, not the model of record, and from
the backward regime only; the forward regimes treat growth neutrality
differently
(Section <a href="#sec:dd_overview_regimes" data-reference-type="ref"
data-reference="sec:dd_overview_regimes">2.6</a>).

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
labour cost, net of capital deepening, the form of FR-BDF , and carries
FR-BDF’s inflation-anchor term, which makes it homogeneous in a
permanent change of the target (disclosure 60). What ties inflation to
the target is the target terms of the wage and price laws; the perceived
target acts through beliefs and real rates. In the one case tested, a
temporary consumption shock on an earlier version of the model,
inflation returned to target with the policy rule switched off, while
the price level kept the shift the shock left; a permanent shift in
public or private demand leaves a small standing inflation gap
(disclosure 98). Inflation is stabilised but the price level is not, the
distinction draws between inflation targeting and price-level targeting
(disclosure 17); the result is a property of this specification, not one
taken from FR-BDF or EMMA. Long-run neutrality is measured rather than
imposed, by a probe that applies eighteen permanent and transitory
shocks in all three regimes and scores sixteen of them against a
tolerance at the two-hundred-quarter horizon; two permanent demand
shifts are reported without one. Being scored is not passing: the last
three-regime run, on an earlier version of the model, failed 87 of its
1,119 scored rows, and those rows are listed and disclosed with the
long-run results
(Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>). The diagnostics are
tolerance-based evidence on the tested paths, not proof of exact
neutrality or of local stability.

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
`bc_w_qn_dw` and `au_w_qn_ag` in the compiled model. They are fixed
shares of gross value added that sum to one and normalise each sector’s
gap; because expenditure GDP also carries product taxes and the
statistical discrepancy, a weighted gap is not an exact contribution to
GDP. $`\kappa_{qh}`$ is `au_kappa_qh`.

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
therefore agree exactly in real terms on any projection (the nominal
discrepancy’s share of GDP follows a non-zero no-shock path;
Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>), and the cycle in market value
added is the cycle in demand net of the other four sectors: the
supply-determined mining, dwelling and farm output and the partly
demand-determined non-market output. The identity reconciles the two
measures of GDP but does not by itself carry mining capacity into GDP:
with expenditure unchanged, more mining output would lower market value
added one for one. Mining output reaches expenditure GDP through
resource exports, which mining capacity sets, and through a mining
inventory buffer that nets domestic and export uses out of mining
output. Inventories also include a farm stock that holds the part of a
harvest not yet shipped: shipments’ farm content reduces its net
additions, and a separate run-down removes a fixed share (`au_ags_d`,
about $`0.48`$) of the lagged stock each quarter whatever is shipped, so
a harvest raises GDP in its quarter rather than being absorbed by market
value added. On history the market series is total chain-volume gross
value added less the published volumes of the other four sectors, so it
also takes up the non-additivity of chain-volume aggregates away from
their reference year; that discrepancy reaches the measured market gap
and the volume denominator of the market-sector deflator, and its size
has not been measured. Three measures of non-mining market activity
enter the hosts. The non-mining market demand gap
$`\hat{y}^{\mathrm{nm},dem}_t`$ (`AU_YHAT_NM_DEM`) is the distance of
market value added from its own potential, weighted by the sector’s
value-added share. A second gap, `AU_YHAT_NM`, is a filter of demand
growth: each quarter it is the share-weighted growth of the expenditure
components (net of mining investment) against an exogenous trend growth
rate, plus the change in the inventory gap, plus 0.3 of its last value.
The third is the perceived state $`b^{\mathrm{nm}}_t`$ of the belief
layer (Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>), which follows its own law.
The value-added price’s direct demand leg reads
$`\hat{y}^{\mathrm{nm},dem}_t`$; the belief component of the
market-hours target reads it divided by the sector weight; the belief
component of the business-investment target reads the demand-growth
filter on the baseline and the unweighted level gap for deviations from
it; and the belief component of the price target reads the demand-growth
filter. Nominal value added is built sector by sector with exact nominal
identities, at price indices re-based so that each sector’s nominal
value added equals the ABS current-price accounts on history, and
nominal market value added is the residual of nominal GDP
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
and of mining investment’s whole target. The belief VARs are not
re-estimated with the model: their shared core, common to every host but
mining investment, is carried from the feature reference. They are
*insulated* in a specific sense: no live activity, rate or unemployment
gap enters the belief laws directly. Live shocks still reach the beliefs
indirectly, because the belief inflation law reads three realised series
(imported-goods inflation, the inflation anchor and commodity-price
growth); and the policy-rate and exchange-rate innovations are the only
ones fired directly in both the live and the belief equations
(disclosure 8). Where a belief law stands in for a live equation of the
model, it is written to follow that equation: the consumption,
business-investment and hours expectation terms read the same drivers as
their targets (for business investment the alignment is of the input,
not of the perceived law: the output-gap slot is projected under the
belief layer’s own law), the business-investment belief system’s user
cost matches two coefficients of the live user-cost law in R0, its
persistence and its lagged policy-rate loading, within a tolerance (it
carries no term-premium state, and HY’s live ten-year yield is
forward-looking), the hours belief system’s forcing carries the live
target’s market-share bridge, consumption’s income expectation forecasts
the live income leg it stands for, and the dwelling belief system reads
expected rather than realised inflation, as the dwelling real rates do
(disclosures 71, 102, 103 and 107). That alignment does not make the
regimes differ only in how expectations are formed. In the backward and
hybrid regimes the consumption, business-investment and dwelling hosts’
expectation terms forecast their targets’ trend and belief components,
not the whole target their error correction closes on: the capital-stock
gap in the business-investment target, the dwelling-stock term in the
dwelling target, and the three household balance-sheet stocks and net
foreign wealth in the consumption target enter error correction but are
not forecast. The full model-consistent regime forecasts the whole
target, so for those three hosts it changes what is forecast as well as
how. The market-hours and value-added price targets are exactly their
trend and belief components, and mining investment’s whole target is
forecast, so for the other three hosts the full model-consistent regime
changes how the target is forecast, not what is forecast.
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
price’s is FR-BDF’s 2026 estimate, which the slower native fit rejects
(disclosure 60).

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
     + \phi_u\, \hat{u}_{t-1} + \varepsilon^{i}_t ,
  \label{eq:dd_overview_rule}
\end{equation}
```
where the inflation gap is CPI inflation against the target path, with
$`\rho_i=0.92`$ (`au_taylor_rho`, calibrated; the full-sample Australian
estimate is $`0.960`$), $`\phi_\pi=0.0815`$ (`au_taylor_pi_r`,
re-derived so that the long-run inflation response stays the estimate’s)
and $`\phi_u=-0.0273`$ (`au_taylor_u_r`). Its long-run response to a
sustained inflation gap is about 1.02, above one. With the estimated
smoothing the policy rate stays high for longer after a tightening and
consumption recovers more slowly, so the calibration is kept for the
timing of transmission, although the full-sample estimate rejects it at
the 5 per cent level (disclosure 33). Because the rule reads lagged
gaps, the rate does not move in the impact quarter of a non-rate shock
(disclosure 19). The rule carries no neutral-rate term: the neutral rate
is fixed, and none of the models of the class carries an endogenous one
(disclosure 33). The ten-year rate is the expected policy path plus a
term premium.

The real exchange rate is the sum of an equilibrium and a gap. The
equilibrium reads the world commodity-price trend, through a direct part
and a slower part that builds with a half-life of about three years, and
a trade term on world demand relative to home supply, in which a rise in
the exogenous mining-output trend counts at a net weight of 0.186
(`au_feer_qm`) rather than one for one (disclosures 85 and 92). The gap
adjusts partially, with a persistence of 0.775 a quarter (`au_fr_rho`)
carried from the feature reference, towards the negative of the
discounted sum of the expected real interest differential against the
United States, so that a higher expected domestic real rate appreciates
the currency (lowers the gap); it also reads commodity prices relative
to their trend, and it carries a risk premium whose persistence, 0.354 a
quarter (`au_sp_rho`), is estimated on Australian data and which carries
the exchange-rate shock (disclosures 95 and 104). The equilibrium
carries no public-absorption or private-demand term, which no model of
the class carries, and the gap no net-foreign-asset term (disclosures 92
and 98). Net foreign assets therefore feed back only through the
consumption target. The costs are a small standing unemployment gap
after a permanent shift in public or private demand (disclosure 98) and
slow adjustment of the external position: after several temporary shocks
the net-foreign-asset ratio has not settled by the two-hundred-quarter
horizon (Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>).

The project’s coefficient policy is to impose theory targets, estimate
speeds and short-run dynamics on Australian data, calibrate where the
data do not identify a coefficient, and disclose each case. In practice
a value is selected by one of several routes. An Australian estimate is
adopted when its $`t`$-statistic against zero reaches 1.96. A
coefficient on a leg that has no reference value to fall back on is
carried at its Australian estimate even below that threshold,
conditional on any calibrated speed in the same equation, and is
disclosed as weakly identified. So are the mining host’s momentum lag
and commodity-price leg, although they have reference values: the
reference’s values belong to a specification with a faster speed, the
world commodity price and no stock term, which fits the Australian data
worse
(Section <a href="#sec:dd_investment_prov" data-reference-type="ref"
data-reference="sec:dd_investment_prov">6.4</a>). Where an estimate
falls short of the threshold, the coefficient is calibrated either to
the Australian point estimate itself, as for the dwelling user-cost and
stock coefficients, or to an outside value from FR-BDF, ECB-BASE or the
feature reference. And in a few cases a significant estimate is set
aside for a calibration on theoretical grounds or because of how the
simulated model behaves with it, among them the error-correction speed
of the value-added price, the policy rule’s smoothing and the wage-side
real-wage correction. Each calibration is disclosed with a test of the
native estimate against the value it replaces, which asks a different
question from the test against zero; among them are the error-correction
speeds of consumption, business investment, mining investment, market
hours and the value-added price, the policy rule’s smoothing (0.92,
which the full-sample estimate of 0.960 rejects at the 5 per cent level;
Table <a href="#tab:dd_fiscal_monetary_smoothing" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_smoothing">13</a>), the household
balance-sheet propensities (disclosure 87) and the legs of the
equilibrium real exchange rate.
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a> classes each of the model of
record’s 880 parameters by provenance. One theory target is imposed
although the Australian evidence for it is mixed: the value-added price
as a markup over trend unit labour cost, where the evidence that the two
are cointegrated depends on the sample and on the lag length of the test
(disclosure 60). The world commodity-price trend is driftless on the
projection, a balanced-growth restriction on an exogenous driver rather
than a target, since a relative price cannot grow without bound; the
drift estimated on the real US-dollar series is not significant. Each
block section reports its own estimates, their samples and
$`t`$-statistics, and the test of each native estimate against the value
it would replace.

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
differential in the exchange rate, the present value of real
non-property income in the consumption target; the wage Phillips term
reads the lagged unemployment gap directly); the PAC expectation terms
of the six hosts,
equation <a href="#eq:dd_overview_pe" data-reference-type="eqref"
data-reference="eq:dd_overview_pe">[eq:dd_overview_pe]</a>; and the user
cost of capital, which reads a cost of funds weighted between the cash
rate and the ten-year rate, net of anchored inflation, the relative
price of capital goods, the expected capital gain on it and the
company-tax gap, and enters the business-investment target both directly
and through the gap between the capital stock and its desired level.

The hosts then move expenditure. Consumption responds to the present
value of real non-property income (after-tax labour income and
transfers) relative to household potential, to the real rate deflated by
expected inflation, and to three household balance-sheet stocks: net
liquid assets, which accumulate saving, pay and earn the effective loan
and deposit rates and receive property income, so that net interest and
dividends reach consumption through this stock rather than through the
income term; illiquid financial assets, revalued when bond and equity
yields change; and housing, which moves with house prices. Business
investment responds to the user cost and market demand, dwelling
investment to the real rate, the sector output gaps, house prices and
the dwelling stock, and mining investment to commodity cash flow in
Australian dollars, which falls when the exchange rate appreciates.
Expenditure GDP moves the market value-added residual,
equation <a href="#eq:dd_overview_qnm" data-reference-type="eqref"
data-reference="eq:dd_overview_qnm">[eq:dd_overview_qnm]</a>, and with
it the non-mining market demand gap $`\hat{y}^{\mathrm{nm},dem}_t`$,
which drives market hours, and through them unemployment, and enters the
value-added price through a demand leg at FR-BDF’s slope of 0.09 on the
gap’s share-weighted contribution to aggregate output (`au_pq_ygap_sr`).
Wages reach prices through the value-added price’s markup target on
trend unit labour cost, and import prices through the exchange rate; the
demand deflators error-correct on input–output mixes of the value-added
price and import prices, the CPI adds energy, food and rent legs, and
the exchange rate also moves exports and imports directly. The policy
rate responds to last quarter’s inflation and unemployment gaps,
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
(disclosures 63, 72 and 77). Beyond the mining payment, the external
stock earns a fixed return on its level (measured from its sample mean),
which changes as the stock changes but does not respond to interest-rate
shocks, and is revalued when the exchange rate moves. Government
consumption raises non-market value added and public employment in the
same quarter, so a large part of the fiscal unemployment response on
impact is public hiring (disclosure 15).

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
the ECB-BASE default . Regime **MCE** makes the hosts’ expectations, the
financial present values, permanent income and the expected inflation in
the household real rates model-consistent; the adaptive inflation anchor
of equation <a href="#eq:dd_overview_pibar" data-reference-type="eqref"
data-reference="eq:dd_overview_pibar">[eq:dd_overview_pibar]</a> keeps
its backward law in all three regimes and still enters the price laws
and the business user cost. A builder rewrites the compiled backward
model, replacing each host’s whole expectation block by one forward
recursion on the whole composite target, including the stock terms the
backward forecasts leave out,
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
(disclosure 100). In the price host the inflation-anchor coefficient is
re-derived for the recursion, and is negative there; it keeps the host
homogeneous in a permanent change of the inflation target, but it does
not secure growth neutrality in the growth of the markup target or give
MCE the same no-shock drift as R0
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). The consumption target’s income
present value becomes a forward recursion too, the household real rates
read model-consistent expected inflation in place of the belief, and the
wage-slack term reads the lagged unemployment gap in every regime.
Regime **HY** (hybrid) makes only the financial markets forward: the
ten-year rate becomes the average of the model’s own future policy rates
over a forty-quarter horizon plus the term premium, and the exchange
rate’s discounted real-interest sum becomes a forward recursion, while
the hosts keep their belief-VAR expectations. The exchange-rate gap and
the user cost, which read these objects, become forward-looking through
them.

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
PAC model-consistent form; evaluated along the solved MCE path of the
100-basis-point response, on an earlier build that did not yet carry the
MCE growth-neutrality terms, the two forms’ expectation terms differ by
at most about $`10^{-4}`$ per quarter (disclosure 9), an on-path
diagnostic of the expectation terms, not a bound on the difference
between re-solved responses. And the hours and price hosts’ forward
equations carry no growth-neutrality term, so their forward no-shock
drifts are their own (disclosures 9 and 100).
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a> develops the regimes and
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a> the solvers.

## Dimensions

The dimensions are the compiled ones Dynare solves. The model file of
the model of record declares 471 endogenous variables and **471
equations**, one for each. Dynare’s preprocessor adds 99 auxiliary
variables for lags beyond the first and for difference operators, each
with its own defining equation, so the model of record compiles to **570
endogenous variables** and as many equations. The model of record has
**244 exogenous** variables (the residual of every behavioural equation
and identity that carries one, and the exogenous drivers) and **880
parameters**, a count that includes the minted belief loadings and the
launch and normalisation constants re-computed at every data vintage.
Dimensions move whenever a block changes, so they are read from the
compiled model and checked against this paragraph by a pre-commit guard.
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
one-quarter innovation to the policy rule that raises the cash rate by
100 basis points on impact, after which the rule sets the rate; a rise
in government consumption of one per cent of GDP at its peak; a ten per
cent real appreciation of the exchange rate; and a permanent ten per
cent rise in world commodity prices. Every number is read from the
published impulse-response table
(`auspac/probes/class_table_report.txt`), which scores each response
against a band spanned by the published models of the class AUSPAC
belongs to, among them FR-BDF, ECB-BASE and ECB-(RE)BASE . The bands are
comparisons, not requirements: a response outside one is re-verified and
disclosed, not tuned back into it.
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> gives the full table, the
remaining shocks and the long-run arms.

<div class="center">

<div class="tabular">

@L3.3cmL2.7cmrrrL2.2cm@ **Shock** & **Variable** & **R0** & **MCE** &
**HY** & **Class band**\
+100 bp policy rate & GDP (%) & $`-0.32`$ & $`-0.31`$ & $`-0.34`$ &
$`-0.68`$ to $`-0.147`$\
(rule innovation) & Consumption (%) & $`-0.27`$ & $`-0.25`$ & $`-0.28`$
& $`-0.36`$ to $`-0.12`$\
& CPI y/y (pp) & $`-0.20`$ & $`-0.25`$ & $`-0.21`$ & $`-0.22`$ to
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
over the whole horizon, except that R0’s GDP cell for the permanent
commodity-price shock is its level at the two-hundred-quarter horizon;
its own peak, about 0.51 per cent, comes around the ninetieth quarter.
Extrema fall at different quarters across shocks and regimes, and the
class bands come from peer exercises with their own horizons and shock
normalisations, so a cell and its band are not compared at a common
horizon. Unemployment is the rate’s response in percentage points.

#### Monetary policy.

The policy-rule innovation lowers GDP by about 0.32 per cent at the
trough in R0, 0.31 per cent in MCE and 0.34 per cent in HY, and
consumption by about 0.27, 0.25 and 0.28 per cent, all inside their
class bands. The financial response is similar across the regimes: the
ten-year rate rises by about 0.23 percentage points on impact in R0,
0.21 in MCE and 0.22 in HY, and the real exchange rate appreciates by
about 0.87, 0.90 and 0.98 per cent, all inside their class bands.
Unemployment rises by about 0.12 percentage points in R0 and HY and 0.20
in MCE, inside the band. Year-ended CPI inflation falls by about 0.20
percentage points in R0, 0.25 in MCE and 0.21 in HY, inside the class
band in R0 and HY and beyond its edge of $`-0.22`$ in MCE, by 0.03, and
inside the RBA’s comparator range of $`-0.10`$ to $`-0.25`$ (MCE at its
edge). Two features of the price block can contribute to the depth of
that trough, and these results do not separate them: the demand leg of
the value-added price, to whose calibrated slope the trough is sensitive
(Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>), and the wage–price closure, a
markup over trend unit labour cost with no wage-side level correction,
under which the price level does not return after a shock and which
shapes the persistence of the response (disclosure 60). The three
regimes share both features, so the comparison across regimes isolates
neither.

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
hiring in the non-market industries (disclosure 15). Year-ended CPI
inflation rises by about 0.52 points, above the band’s 0.445 in all
three regimes, a peak to which the same two features of the price block
can contribute (disclosure 60).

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
persistent appreciation (disclosure 95). The peers’ appreciations are
not normalised to the same path, and some of them report annualised
rather than year-ended inflation, so these gaps are differences between
the reported exercises rather than evidence that a like-for-like
appreciation is transmitted more strongly in AUSPAC.

#### The terms of trade.

A permanent ten per cent rise in commodity prices first lowers GDP a
little in R0 and HY, by about 0.17 per cent in the fifth quarter, as the
appreciation lowers exports and raises imports, and then raises the GDP
level. In R0 the level is about 0.46 per cent above its no-shock path at
the two-hundred-quarter horizon, after a peak of about 0.51 per cent;
MCE and HY peak at about 0.49 and 0.53 per cent within the first 160
quarters. These are between 1.3 and 1.5 times the upper edge of the
class band, but the band comes from temporary terms-of-trade shocks in
the peer models, so it is a weak comparator for a permanent shock; the
feature reference shows a larger excess on the same side. The real
exchange rate appreciates by about four per cent in the long run, beyond
the peer band of 1.0 to 1.5 per cent, as the feature reference also
does. Consumption rises by about 1.0 per cent in R0 and HY and 0.94 per
cent in MCE, because household income counts the residents’ trading gain
(disclosure 4); the peak comes late, after twenty to thirty years, while
the band’s lower edge is a peer’s response at five years, when
consumption in R0 is about 0.09 per cent above its no-shock path.
Year-ended CPI inflation first rises by about 0.14 points; in R0 and HY
the later disinflation as the appreciation passes through, about 0.21
points around the eleventh quarter, is the larger excursion, while in
MCE the early rise, 0.15 points, is. Both lie outside the class band of
0.01 to 0.1. Unemployment rises by about 0.1 percentage points.

Across the 38 banded cells of the full table, with each response counted
once (the unemployment rate and the unemployment gap move together after
the monetary and fiscal shocks, which leave the NAIRU unchanged, so only
one of the two is scored), R0 and HY sit inside the class band on 19 and
MCE on 18 (Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a>).

## Forecasting, Scenarios and Optimal Control

Three operational modes are built on the model of record without
changing its equations.

*The forecasting mode* is the ECB-MC operational convention in the
backward regime. Every equation’s residual is inverted on history so
that the model reproduces the data exactly to the launch quarter; the
add-factors are rebased at the launch distance and carried forward;
trend labour supply is extrapolated at its measured drift and efficiency
at an assumed rate of productivity growth, while trend heads, world
demand and the mining-capacity trend grow at the common rate those two
imply and population at the model’s trend population growth, so that
world demand grows at the balanced rate on the projection rather than at
its historical drift; and the model is simulated backward from the
launch. The no-shock projection carries a disclosed launch swing in
unemployment that scenarios, which publish deviations, do not inherit
(disclosures 6 and 36). The out-of-sample record of an earlier (October
2026) version of the model is in
Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>; it has not been repeated on this
specification.

*The scenario tool* conditions a projection on user-supplied paths in
any of the three regimes. In R0 each path is imposed by inverting that
variable’s own residual quarter by quarter, jointly across paths, and
the policy-rate and exchange-rate paths fire their belief partners, as
the published responses do. In the forward regimes a path is *announced*
at launch and fully credible, the forward-guidance reading; imposed as a
*sequence of unannounced surprises*, each quarter’s value believed fully
only when it arrives, with the announced twin published beside it; or
partially credible, with a fixed weight on the announced path
(disclosure 9). Every scenario is tied to the published table. A path
that conditions the cash rate on a 100-basis-point rise in the first
quarter only, and leaves the rule to set it from the second quarter on,
must reproduce the GDP and unemployment paths of the directly fired
policy-rule innovation to $`10^{-9}`$; in the forward regimes that
innovation’s GDP trough must also equal the published table’s cell. The
check constrains one date and so tests the rule-driven continuation;
that every supplied path is hit at each of its dates is a separate
check. The tool refuses a specification that changes the policy rule or
the inflation anchor (disclosure 33), and prints the standing
disclosures, numbered as cited here, at the foot of every report.

*Optimal control* chooses deviations of the policy rate from the model’s
policy rule,
equation <a href="#eq:dd_overview_rule" data-reference-type="eqref"
data-reference="eq:dd_overview_rule">[eq:dd_overview_rule]</a>, over a
control horizon to minimise a discounted quadratic loss,
``` math
\begin{equation}
  L = \sum_{t=1}^{H}\beta^{t-1}
      \Big[w_\pi\,(\pi^{gap}_t)^2 + w_y\,(\mathrm{act}_t)^2
           + w_{\Delta i}\,(\Delta i_t)^2 + w_i\,(i^{gap}_t)^2\Big],
  \label{eq:dd_overview_loss}
\end{equation}
```
where $`\pi^{gap}`$ is headline CPI inflation against the official
target, $`\Delta i`$ the change in the cash rate and $`i^{gap}`$ the
cash rate against its neutral level, all in annualised percentage
points, and $`\mathrm{act}`$ the unemployment gap in percentage points
or the output gap in per cent. The deviations are measured from the
model’s rule, whose smoothing is calibrated and whose unemployment
coefficient is carried from the feature reference, not from an estimated
account of the Bank’s behaviour. An effective lower bound on the cash
rate and an unemployment floor can be imposed. On the measured
multipliers each is a linear constraint on the plan as a whole (the
floor bounds a combination of the policy deviations, not a single one),
so the problem is a linearly constrained quadratic programme; in the
levels model the floor is a non-linear path constraint, and both bounds
are checked on the full model at the optimum. Because the model is
non-linear in levels, the programme is solved on multipliers measured
once around the rule path (one policy impulse per control quarter
through the regime’s own simulator), the full model is re-run at the
optimum, and the gap between the non-linear path and the linear
prediction is fed back as an offset until the plan stops moving. The
multipliers are not re-measured as the plan changes, so the converged
plan is optimal for the final quadratic approximation and its path and
loss are the non-linear model’s own, but it is not shown to be locally
optimal for the non-linear simulator; the tool checks that its
non-linear loss is no higher than that of the rule. In R0 the plan is a
sequence of policy surprises on the forecast. In MCE and HY it is
announced and fully credible, optimal policy under commitment in that
sense; in HY only the financial markets price the announced plan,
because the hosts keep their belief-VAR expectations and register each
deviation only when it occurs. Only deviations are published. The tool
can optimise around the forecast or around a scenario, and reports a
panel of alternative mandates, each re-solved to its own fixed point.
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
the target path; the consumption target reads the present value of real
non-property income relative to household potential, household
balance-sheet stocks and net foreign wealth; employment is chosen as
total hours; the real exchange rate follows the discounted expected
real-interest differential around an equilibrium set by commodity prices
and relative supply; the demand and value-added deflators and several
adjustment speeds are re-estimated on Australian data; and the external
accounts pay the foreign owners of mining out of the commodity receipts
and accumulate the nominal trade balance net of that payment, with a
fixed return on the external stock and its revaluation. None of the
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
the same joint model is solved: the backward regime R0, the forecasting
and scenario mode, in which every expectation is a backward-looking
forecast, almost all from the belief layer (the present value of
household income in the consumption target is formed outside it); full
model-consistent expectations (MCE); and a hybrid (HY) in which
financial markets are forward-looking and behavioural decisions are not.
The PAC algebra is collected in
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
carries the realised laws of the same variables — the live policy rule
for the cash-rate gap, the Phillips curve for inflation, and so on. The
expectation term of a host is then a fixed linear combination of the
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
not an equilibrium object . The inputs $`z_{t-1}`$ are the live
variables, not the shadow belief states introduced below (the two
inflation slots described next are the exception), and where the live
law of a slot differs from its perceived law the loading still embodies
the perceived one. Every host’s expectation but the mining host’s, for
example, reads the non-market output gap whose law the supply block
estimates on Australian data, with a lower persistence and an
opposite-signed loading on the market demand gap than the ported row in
the companion
(Section <a href="#sec:dd_supply_sectors" data-reference-type="ref"
data-reference="sec:dd_supply_sectors">4.4</a>); the US and mining
output gaps likewise follow live laws whose coefficients or drivers
differ from their perceived rows. Two kinds of state in $`z_{t-1}`$ are
read through a transformation rather than raw. Where a component’s live
driver differs from the state the companion carries, the loading reads
the live driver: the expectations of the business-investment and hours
belief components read, in the slot of the non-mining output gap, the
demand-growth filter `AU_YHAT_NM` on its no-shock path (a quarter
earlier) plus the deviation from its own no-shock path of the non-mining
market demand gap scaled by the inverse of the sector’s value-added
share, so that deviations are the scaled level gap’s while the level of
the input keeps the filter’s baseline; this aligns the input, not the
companion’s perceived law, which still projects the slot under its own
row; and the consumption and dwelling expectations read expected rather
than realised inflation in the slot of the inflation gap (below). And
the business-investment expectation reads its two level states, the
user-cost gap and its own belief component, as deviations from their
values on the no-shock path, so that a standing relative-price level
that the companion would forecast to return to zero does not become a
standing expectation of investment growth (disclosure 107).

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
reference’s, transcribed rather than retyped. That transcription, and
the reproduction of the reference’s loadings below, are checks of the
port; they are not evidence on how well the inherited laws forecast the
model of record’s own inputs, or on how sensitive the backward regime’s
responses are to keeping them, and neither has been tested on this
build. Writing $`b^{\mathrm{nm}}`$, $`b^{\mathrm{m}}`$,
$`b^{\mathrm{nmk}}`$ and $`b^{\mathrm{dw}}`$ for the non-mining market,
mining, non-market and dwellings output gaps (fraction), $`b^{i}`$,
$`b^{\pi}`$ and $`b^{u}`$ for the cash-rate, inflation and unemployment
gaps (percent), $`b^{us}`$ for the US output gap (percent), $`b^{g}`$
for the fiscal-demand gap (fraction) and $`b^{s}`$ for the real
exchange-rate gap (percent), the core’s activity and nominal rows are
given below. The state $`b^{\mathrm{nm}}`$ is the perceived counterpart
of the live demand-growth filter `AU_YHAT_NM`
(Section <a href="#sec:dd_overview_gva" data-reference-type="ref"
data-reference="sec:dd_overview_gva">2.3</a>), not of the level demand
gap: the expectations load the filter’s lagged value in that slot (with
the substitution above for business investment and hours), and
$`b^{\mathrm{nm}}`$ itself is carried as a shadow state that follows the
core row
<a href="#eq:dd_expectations_core_is" data-reference-type="eqref"
data-reference="eq:dd_expectations_core_is">[eq:dd_expectations_core_is]</a>:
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
Phillips row also read the non-mining value-added deflator’s inflation
against the anchor, at a calibrated loading of $`-0.0002`$; at that size
the leg is immaterial, and the remaining coefficients were not re-fitted
without it, so the anchor’s loading in
(<a href="#eq:dd_expectations_core_pc" data-reference-type="ref"
data-reference="eq:dd_expectations_core_pc">[eq:dd_expectations_core_pc]</a>)
is the import-price term’s alone and the row is a ported specification,
not an estimate of the reduced row. Two rate laws coexist by design. The
perceived cash-rate persistence is $`0.93`$, the reference’s. The live
rule is
$`\hat{\imath}_t = 0.92\,\hat{\imath}_{t-1} + 0.0815\,(\pi_{t-1}-\pi^{ss}-\pi^{tar}_{t-1}) - 0.0273\,\hat{u}_{t-1}`$,
on lagged gaps and with the inflation gap measured against the target
path: its smoothing is calibrated at $`0.92`$ against a full-sample
Australian estimate of $`0.960`$, whose slower rate path delays the
recovery of consumption; its inflation coefficient is re-derived so that
the long-run inflation response stays the estimate’s, about $`1.02`$;
and its unemployment coefficient is ported (disclosure 33). The live
rule is therefore not an Australian estimate as a whole.
Table <a href="#tab:dd_expectations_rules" data-reference-type="ref"
data-reference="tab:dd_expectations_rules">[tab:dd_expectations_rules]</a>
sets the two rules side by side. They differ in more than persistence:
the perceived rule reads the belief inflation gap, measured against the
adaptive anchor, and the current unemployment gap, and its long-run
gains are less than half the live rule’s on inflation and about twice it
on unemployment. Forecasts made with the shared companion price the
perceived rule, and the regime comparisons below do not separate the
effect of this difference from that of model-consistent forecasts; nor
is the perceived rule’s inflation gain a test of the Taylor principle in
the joint model.

<div class="tabular">

@L3.8cmL5.0cmL5.4cm@ & Perceived (belief core) & Live rule\
Smoothing & $`0.93`$, the reference’s & $`0.92`$, calibrated (Australian
estimate $`0.960`$)\
Inflation gap & belief gap $`b^{\pi}_{t-1}`$, against the anchor
$`\bar{\pi}`$ & $`\pi_{t-1}-\pi^{ss}-\pi^{tar}_{t-1}`$, against the
target path\
Inflation coefficient (long-run gain) & $`0.0294`$ ($`0.42`$) &
$`0.0815`$, re-derived ($`1.02`$)\
Unemployment gap & current belief gap $`b^{u}_t`$ & lagged gap
$`\hat{u}_{t-1}`$\
Unemployment coefficient (long-run gain) & $`-0.048`$ ($`-0.69`$) &
$`-0.0273`$, ported ($`-0.34`$)\

</div>

*Notes:* The long-run gain is the coefficient divided by one less the
smoothing, holding the other gap fixed. The perceived rule is
(<a href="#eq:dd_expectations_core_rate" data-reference-type="ref"
data-reference="eq:dd_expectations_core_rate">[eq:dd_expectations_core_rate]</a>);
the live rule is `AU_I_GAP` with `au_taylor_rho`, `au_taylor_pi_r` and
`au_taylor_u_r`.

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
the loop from the live rate and activity gaps back into beliefs. The
belief states are read in three places. First, by the two present-value
sums that the backward regime uses for financial markets: the 10-year
present value (`AU_PV_I`) and the expected real interest-rate spread
that drives the exchange rate (`AU_PV_FRB`). Each is a linear
combination of current-quarter states whose coefficients are closed-form
belief-VAR present values. The 10-year sum’s coefficients are written
out by the builder from the reference’s companion. The exchange-rate sum
is the real-rate differential of FR-BDF’s uncovered-interest-parity
benchmark, discounted as in where FR-BDF sums it undiscounted, on the
same belief states, except that its loading on the US output gap is
derived in closed form on the live US policy rule and US inflation law,
and it also reads the realised US inflation gap, a series outside the
belief core. The rate gap both sums load is the *realised* policy-rate
gap, not the belief state, so R0’s long rate and exchange rate move with
the rule’s realised rate each quarter; the future domestic rate path
they price from it is, however, the belief VAR’s forecast, not the live
rule’s. The 10-year sum is the normalised, infinite-horizon discounted
sum of expected cash-rate gaps,
$`(1-\kappa_{10})\sum_{j\ge0}\kappa_{10}^{j}E^{b}_t\hat{\imath}_{t+j}`$
with $`\kappa_{10}=0.97`$, where $`E^{b}_t`$ is the belief VAR’s
forecast from this quarter’s states; written out,
``` math
\begin{equation}
  \label{eq:dd_expectations_pvi}
  \hat{\imath}^{10}_t \;=\; 0.03\,\hat{\imath}_t
    + 0.97\,\bigl(0.2062\,\hat{\imath}_t + h_{10}'\,b_t\bigr)
    + \bigl(\bar{\imath}_t - i^{ss}\bigr) + tp_t + \varepsilon^{10}_t,
\end{equation}
```
where $`\hat{\imath}^{10}_t`$ is the 10-year yield gap. The first term
is the current quarter’s weight $`1-\kappa_{10}`$; the bracket is the
belief forecast of next quarter’s sum, whose loadings are
$`(1-\kappa_{10})\,e_i'(I-\kappa_{10}\Phi)^{-1}\Phi`$ for the companion
matrix $`\Phi`$ of the belief VAR and the selector $`e_i`$ of its rate
gap. These are the reference’s loadings on last quarter’s states,
re-dated to the current quarter, which is what the weights $`0.03`$ and
$`0.97`$ do. In the bracket the rate slot, whose loading is $`0.2062`$,
reads the realised rate gap, and $`h_{10}`$ collects the loadings on the
other current belief states $`b_t`$ and on the two realised price series
of the inflation row, imported-goods inflation less its steady state and
commodity-price growth; the neutral rate $`\bar{\imath}_t`$ passes
through at one and $`tp_t`$ is the term premium. The current policy-rate
gap therefore enters with a total weight of about $`0.23`$. The
exchange-rate sum is the discounted sum, at $`0.92`$, of the expected
real interest-rate spread over the United States; it loads the realised
policy-rate gap at $`6.24`$ and the current US rate gap at minus one.
The live US rule sets the US rate gap from last quarter’s US inflation
and output gaps with no smoothing, so an independent US rate innovation
has no continuation: the current US rate gap enters once, and the sum
forecasts future US rates through its US inflation and output-gap terms.
Second, the belief inflation state supplies *expected* inflation in the
real rates of the consumption target and of the dwelling block (the
house-price law, the user-cost trend and the dwelling companion), as
$`b^{\pi}_t + w_t`$, where the wedge $`w_t`$ is the realised inflation
gap less the belief state on history and on the no-shock path in
projection. Expected and realised inflation therefore coincide until a
shock moves realised inflation, and then expected inflation moves only
as far as the belief state does (disclosures 102 and 107). The belief
state is formed from last quarter’s states, so in R0 and HY this is an
estimate of the current quarter’s inflation in the consumption target
and of last quarter’s in the dwelling block’s lagged real rates. MCE
uses next quarter’s model-consistent inflation in the consumption target
and, in the dwelling block, the current quarter’s inflation as expected
a quarter earlier
(Section <a href="#sec:dd_expectations_regimes" data-reference-type="ref"
data-reference="sec:dd_expectations_regimes">3.3</a>), so in both places
the regime comparison changes the inflation horizon by one quarter as
well as the forecasting rule. For the consumption target the dating
difference is immaterial to the published responses; for the dwelling
block it has not been measured. Third, the same expected inflation is
the state the consumption and dwelling expectation terms load in the
slot of the inflation gap, so that each expectation forecasts the object
its target reads. The present value of household income in the
consumption target (`AU_PV_YH`) does not read the belief states: it is
$`0.5696`$ of the lagged income ratio plus $`0.4304`$ of a
permanent-income state that smooths the ratio at $`0.95`$
(Section <a href="#sec:dd_households_consumption" data-reference-type="ref"
data-reference="sec:dd_households_consumption">5.1</a>). It is formed
outside the belief layer, in R0 and HY alike, so a sustained change in
realised income reaches the consumption target without passing through
the belief VAR. The fiscal belief state moves in projection only by its
own decay from the launch quarter, because no published shock fires its
innovation.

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
the loop again through one term. Because the rule itself reads lagged
gaps, the rate is predetermined within the quarter and the belief VAR is
unchanged and still insulated; that timing rules out a simultaneous
loop, but not feedback across quarters, through the exchange rate and
trade to the inflation and unemployment gaps that later policy reads.
The evidence on that feedback is not the timing but the measured
reversion of the tested responses and the forward regimes’ solution
checks
(Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a> and
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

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
realised rate gap in the two financial sums carries the rule’s realised
path into the long rate and the exchange rate whatever the convention;
the partner adds the belief system’s own propagation of the rate shock.
The published responses to the policy-rate and exchange-rate shocks
therefore combine the two, and their separate contributions are not
reported here. Because the sums read the current quarter, the R0 10-year
yield moves in the quarter of a rate shock.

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
target, is of kind `dl`; no host carries a component of kind `ll`. In
the mining host the loading minted on the target is applied to a
narrower expression than the target the error correction closes on (the
Australian-dollar cash-flow term without effective labour, the US-dollar
cross-rate wedge and the equilibrium exchange rate’s legs other than its
direct commodity-trend part), so a permanent shift in an omitted term
moves the error correction without being matched in the expectation.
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
correction. For the same reason the direction of the gap between a
carried speed and its native fit does not say how the responses would
change at the native speed: the headline responses have not been
reported at the native speeds with the loadings re-minted on them (at
the native price speed the forward model fails its growth-neutrality
check), so the sensitivity of the headline monetary and commodity
responses to the faster calibrated speeds, including whether the
monetary CPI response would still lie outside its class band, is not
established.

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
data-reference="sec:dd_expectations_regimes">3.3</a>. Host by host, in
R0 and HY the expectation forecasts the trend and belief components
only: the business-investment capital-stock gap, the dwelling-stock
term, and the consumption host’s three household stocks and net foreign
wealth enter error correction but are not forecast; the hours and price
targets are exactly their two components, and the mining host’s whole
target is forecast. In MCE the recursion forecasts the whole live target
of every host.

#### Companions brought closer to the live laws.

Where a companion’s perceived law for a host’s own target differs from
the live equation it stands for, R0 and MCE disagree for a reason that
has nothing to do with expectations: MCE sees the live law and R0 sees
the companion’s. The companions are therefore brought closer to the live
laws where the live law is a member of the companion, without becoming
identical to them. The business-investment companion’s user-cost law
matches two coefficients of the live law in R0, its persistence and its
loading on the lagged policy-rate gap, within a tolerance; it carries no
term-premium state and only propagates the realised lagged user-cost
gap, and it is not HY’s live law, whose ten-year yield is
forward-looking. The hours companion matches the scale of the live hat’s
driver but not its dynamics: the live hat moves with the current market
demand gap scaled by the inverse of the sector’s value-added share,
while the companion’s hat law adjusts partially towards the lagged
unemployment gap mapped through an estimated Okun relation, with the
bridge from percentage points to a fraction written out, and reading the
minted loadings on the scaled live gap does not change the companion
dynamics they were minted on. The dwelling companion’s hat law reads
expected rather than realised inflation, as the live hat does; and the
consumption host’s inflation and income expectations read the expected
inflation and income present value the live target reads
(disclosures 71, 102 and 107). The shared core’s rows remain the ported
laws, which differ from several live laws (above), so the R0–MCE
comparison does not on its own isolate the switch to model-consistent
expectations with the laws used in the forecasts held fixed.

#### Why the gap components are of kind `dl`.

With the error correction acting on the full target, a level expectation
of a gap (kind `ll`) pulls in the same direction as the error-correction
term on that same gap, so the gap is counted twice. A one-component
check makes the sign mechanical: for a mean-reverting component the
minted own-loading is positive under `ll` and negative under `dl`, and
the ratio of the expectation part to the error-correction part has the
sign of that loading. Kind `dl` is the PAC logic of a level target whose
expectation forecasts the target’s changes, and it removes the double
count. Every gap component in the model is of that kind. In a
multivariate companion the sign of the own-loading also depends on the
cross-dynamics, so kind `dl` does not impose it; for these companions
the own-loadings in
Table <a href="#tab:dd_expectations_hvec" data-reference-type="ref"
data-reference="tab:dd_expectations_hvec">[tab:dd_expectations_hvec]</a>
are all negative. The full-MCE regime is untouched by the choice,
because that regime replaces the whole belief expectation block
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
non-mining market demand gap. The own loadings are negative for these
companions, as the one-component case of kind `dl` predicts; the mining
host’s own loading equals minus its error-correction speed.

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

On a balanced-growth path the host must grow with its trend. Dynare
mints the correction $`\mathrm{GN}`$ together with the loadings and
attaches it to the lagged growth of the `dd` component
(Table <a href="#tab:dd_expectations_hosts" data-reference-type="ref"
data-reference="tab:dd_expectations_hosts">[tab:dd_expectations_hosts]</a>);
for the mining host, whose single target is a level, it is attached to
the lagged growth of effective labour, the target’s own trend
(Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a>). In the four spending hosts the
momentum lags, the trend expectation’s loading on the trend’s own lagged
growth (mining has none) and $`\mathrm{GN}`$ together fall short of one,
and an expectation constant supplies the rest. In consumption, dwelling
and business investment the constant of the trend expectation is set to
one less those coefficients, times the model’s balanced-path growth; the
mining expectation’s constant carries the same share of balanced-path
growth beside its level terms. At that drift the growth terms together
deliver the target’s growth. This is coherence at the vintage’s drift,
not homogeneity in trend growth: with the constant fixed, a sustained
change in trend growth within the vintage is met partly by a standing
gap between host and target or by other terms. The mining expectation,
moreover, forecasts its target through the commodity-price and
exchange-rate states its companion carries, not through the live
target’s own Australian-dollar commodity-price term. The forward regime
carries its own version of the correction, described below.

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
are also the ECB-BASE default . Its stability evidence is
tolerance-based, not an eigenvalue test or a local stability result: the
long-run probe checks reversion and neutrality on the tested shock paths
against level and settlement tolerances, and not every row it scores
meets them
(Section <a href="#sec:properties:neutrality" data-reference-type="ref"
data-reference="sec:properties:neutrality">11.2</a> and
Appendix <a href="#app:solution" data-reference-type="ref"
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
file), which the project treats as a closed design choice. Because it
differences the whole live target, MCE changes what is forecast as well
as how. Under a permanent rise $`g`$ in target growth the recursion
settles at $`\mathrm{ec}\,g/[1-\beta(1-\mathrm{ec})]`$, so homogeneity
requires a growth-neutrality loading of its own,
``` math
\begin{equation}
  \label{eq:dd_expectations_mce_gn}
  \mathrm{GN}^{mce} \;=\; 1 - \sum_{j} a_j - \frac{\mathrm{ec}}{1-\beta(1-\mathrm{ec})},
\end{equation}
```
on the lagged growth of the same trend the backward term reads. The four
spending hosts — consumption, business, dwelling and mining investment —
carry it (consumption’s also nets the weight of its wage-bill growth
leg, which in MCE reads effective-labour growth with no reference while
R0 and HY keep its gap form, so the subtraction holds on the no-shock
path as well as on a step in trend growth); the hours host carries none,
because its trend moves with non-market employment and the term would
read cyclical non-market hiring as trend growth (disclosure 100). The
cost is that the MCE hours equation is not growth-neutral at a zero
target gap: with the cyclical terms at zero and hours and their target
growing at a common rate $`g`$, the momentum lags and the recursion
supply about $`1.37\,g`$, so hours keep pace with the target only by
standing above it, in logs, by about $`1.24`$ times the quarterly growth
rate. The offset is common to the shocked and no-shock paths at a given
drift, but it does not make the equation neutral to a change in trend
growth, and how much of the larger MCE unemployment response it accounts
for, as distinct from model-consistent expectations, has not been
measured. The price host carries no separate correction in MCE: the
coefficient of its target-path inflation term is re-derived for the
recursion, and is negative there, so that the host is homogeneous in a
permanent change of the inflation target, which the backward value would
otherwise double-count; it does not secure growth neutrality in the
growth of the markup target, and it does not give the MCE no-shock path
R0’s drift (Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>). The financial objects go forward
as in HY below, expected inflation in the consumption target becomes
next quarter’s model-consistent inflation and in the dwelling block the
model-consistent expectation formed a quarter earlier (disclosure 84),
and the income present value, separately from the consumption host’s PAC
expectation, becomes the forward recursion
$`PV^{yh}_t = (1-\beta_c)\,\widehat{yh}_t + \beta_c\,PV^{yh}_{t+1}`$
with $`\beta_c=0.95`$. MCE does not make every expectation
model-consistent: the adaptive inflation anchor $`\bar{\pi}`$, which
enters the price laws and the business user cost, keeps its backward law
in all three regimes, and the belief states keep their laws, though no
live MCE equation reads them. The model is then solved by perfect
foresight over $`T=200`$ quarters with a terminal condition derived once
at $`2T=400`$ (`pf_solve_auspac.m`), every solve walled at a relative
residual of $`10^{-10}`$
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>).

For a host with no momentum lag, the filter in
(<a href="#eq:dd_expectations_mce" data-reference-type="ref"
data-reference="eq:dd_expectations_mce">[eq:dd_expectations_mce]</a>) is
the exact order-one PAC filter for a common input under the same
conventions; that does not make the implemented expectation terms or
host equations equivalent to the native ones. The shipped hosts have
between one and three lags, for which Dynare’s native PAC form under
model-consistent expectations is of order $`m`$ on the mint’s
components, with `dd` and `dl` components differenced. The two forms
differ for three reasons: the one-lead form forecasts the live target
where the native form forecasts only the mint’s components (the
belief-weight split above, which includes the household balance-sheet
legs of the consumption target and the capital-stock terms of the two
investment targets, and which remains even without momentum lags), its
root ignores the momentum lags, and its growth-neutrality loading is the
closed form
(<a href="#eq:dd_expectations_mce_gn" data-reference-type="ref"
data-reference="eq:dd_expectations_mce_gn">[eq:dd_expectations_mce_gn]</a>)
rather than the minted one. The two forms have been compared only as an
on-path diagnostic, by evaluating both expectation terms along the
solved MCE path of the monetary shock, on an earlier build that predates
the forward growth-neutrality terms; the comparison has not been
repeated on this one. Such a comparison measures an equation-level
discrepancy; it is not a bound on how the responses would change if the
model were re-solved under the native form, which has not been done, and
it does not cover the permanent supply and commodity shocks. The MCE
columns of every regime table carry the shortcut as a caveat
(disclosure 9).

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
    - \bigl(\pi_{t+1}-\pi^{ss}-\pi^{tar}_{t+1}\bigr) + \hat{\pi}^{us}_{t+1} - \bar{f}_t
    + 0.92\,PV^{r}_{t+1},
\end{equation}
```
the discounted sum of the expected real interest-rate differential of
FR-BDF’s uncovered-interest-parity benchmark, which FR-BDF itself sums
undiscounted, where $`\hat{\imath}^{us}`$ and $`\hat{\pi}^{us}`$ are the
US rate and inflation gaps and the reference flow $`\bar{f}_t`$ is the
flow on the regime’s own no-shock path, netted inside the recursion so
that the sum is zero on that path and the recursion is in gap form. R0
centres its sum at another stage and on another object: the
exchange-rate equation subtracts from the completed belief sum that
sum’s own value on history and on R0’s no-shock path, a level offset
rather than a flow. In every regime the real exchange-rate gap adjusts
partially towards minus this gap-form sum,
$`s_t = 0.775\,s_{t-1} - 0.225\,PV^{r}_t + \ldots`$, at the feature
reference’s persistence, held as a calibration (it is not estimated for
this law; free fits on the real trade-weighted index are slower, 0.87 to
0.98), together with a commodity-cycle leg and a premium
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
calibrations (disclosure 9). The difference is in the launch
calibration’s steady-state scalars: MCE measures the hours target’s
belief hat against its own no-shock path, so its scalars are computed on
the model with the hat’s live legs switched off, while R0 and HY share
the default scalars, the same launch and the same calibrations, and HY
differs from R0 only in its forward financial equations and its solution
method. Taking the difference between a shocked and a no-shock path
solved on the same baseline removes these level differences; it does not
remove any effect the baseline has on how a shock is transmitted in a
non-linear model. The reported differences between regimes are
comparisons of the regimes as implemented, not an isolated effect of
expectation formation. Every MCE and HY result in this paper, and every
forward scenario, is therefore published as a deviation from that
regime’s own no-shock path, never as a level and without uncertainty
bands. A conditioned path in a forward regime is announced at launch and
fully believed, or a sequence of one-quarter surprises each believed
when it arrives, or partially credible, with agents expecting a fixed
fraction of the announced path for the quarters still to come; on a
100 bp rise held four quarters in MCE the announced and surprise GDP
paths differ by at most $`0.03`$ percentage points (disclosure 9).
Perfect foresight finds a path; it does not certify that the path is
unique, and no determinacy claim is made for either forward regime
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). Forward-guidance scenarios and
optimal-control plans in those regimes are therefore conditional on the
path the solver returns, and the reported solve accuracy does not show
that they are robust to other solution paths.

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
| Consumption (%) | $`-0.36`$ to $`-0.12`$ | $`-0.27`$ | $`-0.25`$ | $`-0.28`$ |
| Business investment (%) | $`-3.3`$ to $`-0.67`$ | $`-1.34`$ | $`-1.18`$ | $`-1.39`$ |
| Unemployment rate (pp) | $`0.11`$ to $`0.22`$ | $`+0.12`$ | $`+0.20`$ | $`+0.12`$ |
| CPI inflation, year-ended (pp) | $`-0.22`$ to $`-0.054`$ | $`-0.20`$ | $`-0.25^{\dagger}`$ | $`-0.21`$ |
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
construction, not a decomposition; since R0 and HY share their launch
and calibrations, the gap between them reflects the forward financial
equations, including the change in how the 10-year yield weights the
rate path, and the solution method together. MCE has the shallowest
investment fall and the largest unemployment rise ($`+0.20`$ percentage
points, against $`+0.12`$ in the other two), with the earliest peak; the
comparison does not separate the part of that rise due to
model-consistent expectations from the parts due to the MCE hours
equation’s form and to the companion laws (above). Consumption and
unemployment are inside their class bands in every regime. Year-ended
CPI inflation falls inside the class band in R0 and HY and beyond its
edge in MCE, by about $`0.03`$ percentage points; the archived
reference’s own response lies beyond the band on the same side
($`-0.27`$ percentage points). The fall runs through the activity term
of the market price law, calibrated to FR-BDF because the Australian
estimate is wrong-signed and unidentified, which is the model’s main
monetary channel to prices (disclosure 3). The spread across the three
regimes is a sensitivity across the regimes as implemented; it is
neither an isolated effect of expectation formation, nor a measure of
its full uncertainty, nor a statistical uncertainty band.

## Relation to the feature reference

The model of record keeps the reference’s expectation economics and
changes their machinery
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>). It keeps the belief
architecture: the insulated belief VAR with every coefficient but the
negligible Phillips-row leg it drops, closed-form belief present values
for the financial objects (re-dated to current-quarter states, reading
the realised policy-rate gap, and for the exchange rate on a real rather
than a nominal differential), the discount factors ($`0.98`$ for the PAC
hosts and $`0.95`$ for permanent income) and the one-lead MCE recursion.
It changes five things. The expectation loadings are minted at build
time inside each block rather than pasted into the model as literals
checked by a synchronisation procedure, and each host’s companion other
than mining’s is the full shared core plus its own target laws, so the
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
current inflation, and the companions are brought closer to the live
laws they stand for. And the exchange rate reads FR-BDF’s discounted
real interest-rate differential by partial adjustment, rather than the
reference’s calibrated UIP loading on a nominal differential. It drops
two things: the Phillips row’s non-mining deflator leg, whose loading
was negligible, and the reference’s uniqueness certificate for its
forward regimes, for which perfect foresight has no counterpart.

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
NAIRU was degenerate in the form we built: the NAIRU also re-enters
potential through the employment-rate margin in
<a href="#eq:dd_supply_els" data-reference-type="eqref"
data-reference="eq:dd_supply_els">[eq:dd_supply_els]</a>, and the NAIRU
that reconciled the output gap with the unemployment gap collapsed onto
the unemployment rate itself, leaving almost no cycle in either gap. We
have not established whether the collapse comes from the two channels
cancelling, from weak joint identification of the Okun slope and the
NAIRU, or from another feature of that specification. The two-sided
trend is preferred to a one-sided 40-quarter trailing mean, which lags a
trending unemployment rate. It does not remove the end-point problem: at
the last observation it too uses only current and earlier data, and it
is revised as later observations arrive. A preliminary real-time read,
which is not part of the model’s record, suggests that the NAIRU’s
end-point revisions are of the same order as the trailing mean’s
departure from the full-sample trend. How much the sector gaps of
Section <a href="#sec:dd_supply_sectors" data-reference-type="ref"
data-reference="sec:dd_supply_sectors">4.4</a> are revised as data
accumulate has not been measured.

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
$`100(1-\bar{u}^e/100)\bigl[\phi_{lfp}\widehat{lfp} - (\ln N - n^*)\bigr]`$,
the factor 100 converting a fractional deviation of the rate into
percentage points and $`1-\bar{u}^e/100`$ the employment rate at the
NAIRU, which scales the reference’s linear form; the dd model takes the
exact form. Participation responds to lagged slack as a
discouraged-worker effect ($`\rho_{lfp} = 0.85`$,
$`\alpha_{lfp,u} = -0.15`$, $`\phi_{lfp} = 0.5`$, all ported; the
reference calibrated $`\phi_{lfp}`$ and $`\alpha_{lfp,u}`$ small because
the Australian participation cycle is weak in the sample). The weight
$`\phi_{lfp}`$ is a calibrated behavioural coefficient, not an
accounting weight: in simulation, where the residual is zero,
<a href="#eq:dd_supply_ugap" data-reference-type="eqref"
data-reference="eq:dd_supply_ugap">[eq:dd_supply_ugap]</a> is exact for
an implied labour force $`n^s_t + \phi_{lfp}\widehat{lfp}_t`$, so the
discouraged-worker contribution to simulated unemployment rests on that
calibration. The history of the unemployment rate is the ABS rate, so
the history of $`\hat{u}`$ is the observed rate less the NAIRU, and the
identity carries a residual on history for what employment and
participation do not account for (at most 0.87 points, standard
deviation 0.35; zero in simulation, where the identity determines the
gap; disclosure 28). The CES base quarter is chosen on the identity’s
gap. The unemployment gap is read by the policy rule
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
it grows with efficiency and trend labour supply after a supply shock;
it does not move with an isolated change in the NAIRU. The business
stock is the sum of the non-mining, mining and farm stocks, with mining
capital $`k^\mathrm{m}_t`$ (`AU_KM_L`) the log level accumulated from
the growth law below. The quarterly depreciation rates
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
stock on history and is zero in simulation. The linearisation fixes the
loading on investment growth at its balanced-growth value
$`g_{km}/100 + \delta_\mathrm{m}`$, where the exact law’s local loading
is the current investment–capital ratio. On history the residual absorbs
the difference, so the stock is the exact one; on a projection the
approximation error in the timing and size of the mining-capacity
response, for example after a commodity-price shock, has not been
measured. Mining capital feeds back on mining investment through a
capital-stock gap in the host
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
permanent rise in $`e_t`$ raises potential one for one once capital has
adjusted, with no capital-deepening overshoot. The substitution
elasticity $`\sigma = 0.5366`$ (`au_ces_sigma`) and the capital share
$`\alpha = 0.35`$ (`au_ces_alpha`) are the reference’s non-mining-market
pair, imposed; the reference’s estimation of $`\sigma`$ on a
domestic-demand deflator is documented in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>. They are not re-estimated in the
dd model, and the separate aggregate labour first-order-condition
estimate is kept only as a comparator. Applying the non-mining market
pair to total capital, which includes mining and dwelling capital, is an
economic restriction and not only a normalisation: at a given total
stock and effective labour, a dollar of mining, dwelling or non-mining
business capital has the same marginal effect on aggregate potential,
although dwelling services read last quarter’s dwelling stock and mining
capacity follows mining capital through time-to-build lags
(Section <a href="#sec:dd_supply_sectors" data-reference-type="ref"
data-reference="sec:dd_supply_sectors">4.4</a>). The same aggregate
enters the capital-deepening term of the value-added price target
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), and after a permanent
commodity-price rise most of the capital deepening that term sees is
mining and dwelling capital. How sensitive the aggregate output gap, the
commodity and housing responses and the commodity-shock CPI response are
to this restriction has not been established.

The level constant $`\gamma_\ell`$ (`au_ces_gamma_l` $`= -2.4698`$ at
this vintage) is a normalisation. It sits outside the CES bracket and
does not itself rescale the inputs: it is the log of output per unit of
capital at a base quarter, chosen as the quarter in which the identity’s
unemployment gap,
<a href="#eq:dd_supply_ugap" data-reference-type="eqref"
data-reference="eq:dd_supply_ugap">[eq:dd_supply_ugap]</a> without its
residual, is closest to zero. Efficiency is then recovered by inverting
the CES at actual inputs given $`\gamma_\ell`$, which makes capital
equal effective labour (actual hours times that efficiency) in the base
quarter, so that $`\alpha`$ is the output elasticity of capital there in
the CES at actual inputs; $`e_t`$ is a deterministic trend of this
efficiency series. Potential reads trend efficiency and trend labour, so
in <a href="#eq:dd_supply_ces" data-reference-type="eqref"
data-reference="eq:dd_supply_ces">[eq:dd_supply_ces]</a> the ratio of
capital to effective labour is one at the base quarter only as far as
those trends equal their actual values there. Both are re-derived from
the data at every vintage. The base quarter is chosen structurally
rather than to centre the gap. The history of the output gap that the
blocks are estimated on, and that the gate tests, is
<a href="#eq:dd_supply_ces" data-reference-type="eqref"
data-reference="eq:dd_supply_ces">[eq:dd_supply_ces]</a> itself
evaluated on the historical capital stock and trend effective labour,
with no filter and no re-centring. The mean and drift of that history
are nevertheless largely set by the efficiency trend, a least-squares
fit with breaks at fixed dates to the inverted efficiency series, so the
gate’s wall that the output gap be mean-zero and driftless on history
checks the construction for a level or drift error rather than testing
the cycle independently. The CES identity is re-derived on the data
before the model runs, with a zero maximum discrepancy in the block
report, and a separate wall verifies that
<a href="#eq:dd_supply_ces" data-reference-type="eqref"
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
effective labour raises mining output one for one at a constant capital
ratio; $`\bar{q}^\mathrm{m}_t`$ (`AU_QM_TREND`) is the exogenous trend
of mining output. Utilisation does not respond to the commodity-price
gap in the short run ($`\psi_{qm} = 0`$, supply-constrained) but is
rationed by world activity ($`\psi_{qm,wd} = 0.1987`$,
$`\rho_{qm} = 0.6352`$). World activity enters utilisation only through
the lagged US output gap, as in the reference. A slowdown specific to
China moves the commodity price and, through it, mining investment, but
not utilisation directly, and it reaches mining capacity only after the
time-to-build lags; this limits what the model can say about the
near-term mining volume response to a China-specific shock. Every
coefficient in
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
into the other sectors by a shock lowers market potential. Because the
term nets the other sectors’ actual heads, it does so whatever the state
of the labour market: a rise in public employment lowers the market
sector’s potential labour input, with a lag, even when the new hires
come from cyclical unemployment, and so raises measured market slack
pressure for a given market output. Whether the term should instead net
only the other sectors’ heads above their own trend, leaving hires drawn
from cyclical slack outside market potential, is an open design choice;
it carries a material part of the inflation and policy-rate responses to
government spending reported in
Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>. The constant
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
not shift the sector’s capacity directly: world demand is a demand shock
in the model, and its long-run effect runs through exports and the
equilibrium real exchange rate
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>). Aggregate potential
<a href="#eq:dd_supply_ces" data-reference-type="eqref"
data-reference="eq:dd_supply_ces">[eq:dd_supply_ces]</a> carries no
world-demand term either. Both restrictions concern direct effects only:
a world-demand shock can still move market and aggregate potential
indirectly, through the capital stocks that its investment response and
the induced appreciation change, and through the heads the other sectors
draw; the simulations do not establish that these indirect effects are
zero. The leg also treats world demand differently on history and on a
shock. On history its smoothed movements enter market potential, so the
market gap on which the slack coefficients are estimated nets them; on a
projection the leg is held on its no-shock path, so a world-demand shock
passes its full effect on market output into the gap. The estimated
slack coefficients are therefore applied on a shock to gap pressure that
the leg would partly have absorbed on history; how much this matters for
the world-demand responses has not been measured. The non-mining market
demand gap $`\hat{y}^{\mathrm{nm},dem}_t`$ (`AU_YHAT_NM_DEM`) is
expressed in value-added-share units through the ported weight
$`w^{QN}_\mathrm{nm}= 0.583`$, a fixed share of gross value added: a
normalisation, not an exact contribution to GDP; it is the slack measure
read by the business-investment, employment and price hosts, the import
target and the dwelling and non-market gaps.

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
other shock and moves these levels one for one with a permanent shock to
efficiency or trend labour supply. Without it a permanent rise in
efficiency or labour supply would leave three components of demand
behind, and the external closure would have to buy internal balance with
a real depreciation. The factor omits the employment-rate margin of
<a href="#eq:dd_supply_els" data-reference-type="eqref"
data-reference="eq:dd_supply_els">[eq:dd_supply_els]</a>: after a
permanent change in the NAIRU alone, effective labour and farm output
move but the three scaled levels stay on their no-shock paths. The
inventory change is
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
not its total. The two deductions are separate: shipments reduce net
additions to the stock, while the run-down removes a fixed share of the
lagged stock each quarter whatever is shipped, so the stock is not a
literal measure of unshipped output. If farm exports later ship the farm
content of an earlier harvest in full, the run-down in between can leave
the stock below its reference path and lower inventories in the shipment
quarter by more than the shipment alone; whether this occurs depends on
how farm exports respond to a harvest, which the supply block does not
determine. The partition closes through the wedge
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
The statistical discrepancy $`SD_t`$ is exogenous, data on history and
zero on every projection by design, so the production and expenditure
sides agree exactly in any simulation. The nominal layer has the same
structure but not a zero discrepancy, as set out below. Sector nominal
value added is $`V^j_t = Q^j_t\exp(p^j_t/100)`$ with $`p^j_t`$ the
sector’s price level in per cent log units (the price block,
Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>); the farm price is a weighted
average of the farm export price and the market price. The sector price
indices are referenced to the ABS reference year found from the data,
the year in which the ABS expenditure deflators average 100, which fixes
their scale; rebasing does not change their historical profile. Their
histories are built from ABS data: annual current-price benchmarks on
chain-volume value added, interpolated within each financial year on
quarterly indicators, with the quarters beyond the last published
benchmark extrapolated. Sector nominal value added therefore matches the
published financial-year totals, while its quarterly profile within the
year is constructed rather than published. The input–output bridge
converts each expenditure component’s non-market content from basic to
purchasers’ prices component by component. Nominal GDP is real GDP times
the deflator of the included expenditure components, so inventories, the
residual demand item and the rent correction are valued at that basket’s
deflator; nominal GDP is not benchmarked to the ABS current-price
aggregate, and the size of the historical difference between the two has
not been measured. Non-mining market value added is the residual of
nominal GDP, as its real counterpart is of real GDP,
$`V^{NM}_t = Y^N_t(1-s^N_t) - \sum_{j\neq NM} V^j_t - TLS^N_t`$, where
nominal net taxes carry, in addition, the goods-and-services tax gap, an
effective rate on the whole of nominal consumption, rent included, which
is the base on which the consumption deflator passes the gap through,
fully in the long run and partly in the short run
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>); while pass-through is incomplete,
the extra nominal taxes lower residual market value added. The
discrepancy share $`s^N_t`$ is exogenous: data on history and, on a
projection, the path that reproduces the no-shock discrepancy, so it
does not respond to a shock. That path is not zero, so nominal
production GDP, $`Y^N_t(1-s^N_t)`$, differs from nominal expenditure GDP
on the no-shock path by the share $`s^N_t`$, and a shock leaves the
share unchanged. The historical match of the market sector’s nominal
value added comes from this reconciliation of nominal GDP, the other
sectors’ nominal value added, nominal net taxes and the discrepancy, not
from the rebasing of its deflator. The market sector’s output at its
price level stays in the model as the host value added, and the margin
between the two, $`100(V^{NM}_t/(Q^{NM}_t\exp(p^{NM}_t/100))-1)`$, takes
the gap between the value-added price and the expenditure deflators
(disclosure 26). Nominal GVA is $`\sum_j V^j_t`$ and the GVA deflator is
nominal GVA over real GDP net of the wedge. On the income side, sector
compensation is compensation per employee times the sector’s employees
(its heads times an exogenous employee share), gross operating surplus
is value added less compensation, a residual broader than
national-accounts gross operating surplus because it also holds gross
mixed income and other taxes less subsidies on production, and the
property-income law reads that broader residual; income GDP is their sum
plus net taxes, so the income account holds by construction. The mining
sector’s gross operating surplus, net of company tax and royalties, is
also the base of the income paid to the foreign owners of mining
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>).

The sector probe measures these properties on the model of record. On
the no-shock path the real shares of GDP at the first projection quarter
are 10.6 per cent mining, 54.3 non-mining market, 17.8 non-market, 8.7
dwellings and 2.2 agriculture, with the wedge at 6.4 per cent. Over the
last 40 quarters of a 200-quarter projection GDP grows at 0.55 per cent
per quarter and the sectors at between 0.54 and 0.56 per cent. The
adding-up residual is $`3.4\times10^{-13}`$ billion dollars, the real
and nominal shares sum to one to machine precision, and the real
statistical discrepancy is at most $`3\times10^{-16}`$ of GDP on the
no-shock path and $`4.5\times10^{-16}`$ on the sector leak arms, against
an enforced wall of $`10^{-12}`$. The wedge share drifts by $`-0.14`$
percentage points of GDP over the 200 quarters, all of it in net taxes.
Nominal sector shares of GVA stay within about 1.3 percentage points of
their launch values over the 200 quarters (mining 9.4 per cent at launch
and 10.7 at quarter 200, dwellings 9.8 and 8.5); nominal paths beyond
about ten years remain outside the model’s intended use (disclosure 5).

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
($`t = -2.89`$) and is borderline against zero ($`t = -1.97`$). The
market demand gap is in value-added-share units in both models, so the
reference’s loading is on the same scale. We adopt both coefficients of
the law together under a rule fixed before the estimate: the estimates
replace the reference’s values when the reference’s loading is rejected
against the estimate at $`|t| > 2`$ and the persistence lies in
$`[0,1)`$. The rule is a test of the reference’s value, not of
significance against zero, which is why the persistence is carried
although its own $`t`$-statistic is small. The smoothing of non-market
heads is estimated on the heads’ history with the unit long-run
elasticity imposed. The run-down rate of the in-transit farm stock is
calibrated within the range the data allow but do not pin. The split of
the cyclical labour requirement between heads and hours belongs to the
employment block’s hours-per-worker law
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
alone and together with world demand) take one-for-one scaling of the
real economy as the benchmark for permanent supply shocks, at a
tolerance of 0.05. The benchmark is a diagnostic, not a general
neutrality restriction: a home-only supply shock changes relative prices
and the user cost of capital, and a stock that falls short of the
benchmark after a home-only shock can still scale when foreign demand
scales with home supply. Output, potential output, the capital stocks
and investment move by the size of the shock. Employment moves with the
population, participation and NAIRU shocks and is unchanged after the
trend-hours and efficiency shocks. The real wage is unchanged after the
population, participation and NAIRU shocks and rises one for one after
an efficiency shock. The gaps and inflation are required to return to
zero. Consumption and imports are walled when world demand rises with
home supply and only reported after a home-only shock, which also moves
the real exchange rate. LR3 requires temporary shocks to leave no
long-run effect, at a tolerance of 0.01 (0.05 for the net-foreign-asset
ratio); LR4 requires a permanent rise in the inflation target to leave
real variables unchanged, at 0.05. LR5 reports permanent shifts in world
demand and the commodity price without a wall. Passing the tolerance and
settlement checks at $`T = 200`$ is evidence of convergence on the
tested backward path; it does not establish exact long-run neutrality,
nor robustness to the forward regimes’ terminal condition.

In R0 one object fails the LR1 and LR2 walls: the non-mining business
capital stock, on each of the five home-only arms. After a one per cent
permanent rise in population, participation, trend hours or efficiency
it is about 0.91 per cent above its no-shock path at $`T = 200`$, and
after a one-point fall in the NAIRU it is 0.96 per cent against the 1.04
per cent required. When world demand rises together with home population
or efficiency, the stock passes. GDP, potential output, the total
capital stock, investment and employment meet their requirements on
every arm, and the gaps, the market demand gap included, end within the
tolerance of zero without closing exactly. The shortfall comes from the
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
probe counts the net-foreign-asset ratio as failing at $`T = 200`$ after
six of the eight temporary shocks (the policy rate, government spending,
the exchange rate, the inflation belief, the term premium and the cost
push) and still moving after five of them; after the other two it is
also outside its tolerance, but the probe does not count it as failing.
The ratio is measured in per cent of quarterly GDP, and the largest
deviation, 3.8 per cent, follows a ten per cent appreciation.
Consumption and the real wage end 0.011 per cent from their no-shock
paths after the exchange-rate shock, just outside the 0.01 tolerance.
After the government-spending shock the non-mining business capital
stock and the real wage are inside the 0.01 tolerance at $`T = 200`$ but
have moved by more than the tolerance over the last 40 quarters, so the
probe counts them as failing because they have not settled. By quarter
400 the consumption, real-wage and capital rows are back inside their
tolerance and settled, and the probe counts only the five capital rows
above as failing. The net-foreign-asset ratio is not back inside its
tolerance: at quarter 400 it is still outside it after six temporary
shocks (consumption, government spending, the exchange rate, the
inflation belief, the term premium and the cost push), with the largest
deviation 1.2 per cent of quarterly GDP after the appreciation. Each of
these rows shrinks monotonically, by more than half between quarters 200
and 400, which the probe classes as converging rather than failing. The
slow return of net foreign assets is the cost of an equilibrium real
exchange rate with neither a net-foreign-asset term nor an
interest-spread integral (disclosure 98); transitory shocks also leave
slow capital traces (disclosure 13), and the temporary inflation-target
shock’s capital rows converge more slowly (disclosure 10). The LR4 rows
pass in R0, and in all three regimes on the three-regime run.

Two permanent shocks are reported rather than walled, because a
permanent change in demand composition need not be neutral for the
output gap. A permanent one per cent rise in world demand leaves GDP
0.02 per cent below its no-shock path at quarter 200 in R0, and the
unemployment gap stands at $`+0.004`$ percentage points at 50 years
(quarter 200; disclosure 98); world demand is a demand shock, and the
equilibrium real exchange rate appreciates with it (disclosure 12). Its
GDP response peaks early in all three regimes, at about $`+0.04`$ per
cent around quarter four (in R0 before GDP falls below its no-shock
path); compared at that peak, it sits below the comparator band of 0.105
to 0.21 per cent by between 0.06 and 0.07 percentage points. A permanent
ten per cent rise in the commodity price raises GDP by 0.46 per cent at
quarter 200 in R0, with peaks of 0.49 per cent in MCE and 0.53 per cent
in HY, above the comparator band of 0.33 to 0.35 per cent by between
0.11 and 0.18 percentage points; the unemployment gap is still closing
at 50 years (quarter 200), at $`-0.002`$ percentage points (disclosure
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
stationary process added, not a structural object. Both structural
constructions tried were degenerate on Australian data, and the paper
records this as an open debt; the two-sided trend is itself revised at
the end of the sample; a preliminary real-time read, not part of the
model’s record, suggests that the revisions are of the same order as the
trailing mean’s departure from the full-sample trend. The non-mining
business capital stock under-scales after permanent home-only supply
shocks, by about nine per cent of the shock, through the relative price
of capital goods in the user cost, and scales when world demand rises
with home supply; one-for-one scaling is the probe’s benchmark and,
because the requirement that would replace it for this stock after a
home-only shock has not been stated, the rows are reported as failing.
Long-run convergence is slow in places: the net-foreign-asset ratio
after several temporary shocks is still moving at quarter 200 and still
outside its tolerance, though converging, at quarter 400 (disclosures 13
and 98), transitory shocks leave slow capital traces (disclosure 13),
and the temporary inflation-target shock’s capital rows converge more
slowly still (disclosure 10). Permanent demand-composition shocks can
leave small standing gaps, because the policy rule carries no
neutral-rate term and the equilibrium real exchange rate reads neither
public absorption nor private demand: after a permanent rise in public
or private demand the unemployment gap stays slightly negative and
inflation slightly above target (disclosures 7 and 98). World demand is
a pure demand shock: it does not shift the market sector’s capacity
directly on a projection and the equilibrium real exchange rate
appreciates with it, so its GDP effect is small and below the comparator
band (disclosure 12); the permanent commodity-price response is above
its band. A farm harvest is held in the in-transit stock and run down,
which moves the market sector’s adjustment to the harvest into the
following quarters without removing it, and a sustained farm output gap
is still absorbed by the other sectors. The market sector’s margin takes
the gap between the value-added price and the expenditure deflators
(disclosure 26), nominal paths beyond about ten years are outside the
model’s intended use (disclosure 5), and a launch at a non-positive
residual demand item cannot be built (disclosure 27). The sector shares
of trend employment and the ported value-added weight are constants.
Projected industry shares can still change, through the employment
intensities and the sectors’ own output drivers, but structural change
that the sector equations do not capture appears in a long projection as
sector add-factors rather than as share drift. Aggregate potential
applies the non-mining market CES pair to total capital, and the effect
of that restriction on the aggregate gap has not been measured.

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
outputs are levels in dollars whose sum with net taxes and the
statistical discrepancy equals expenditure GDP exactly, with the
non-mining market sector as the residual and the real statistical
discrepancy taken from the data on history and zero on every projection,
so the production and expenditure sides cannot drift apart. And the
dwelling capital elasticity is set to one. It drops the random-walk
technology state, the global-productivity composite shock and the
exogenous reconciliation diagnostic: efficiency is a data trend, and
reconciliation is an identity rather than a check.

# Households

Household spending enters AUSPAC through two behavioural hosts: real
household consumption, which carries rent at its trend, and dwelling
investment. Both follow the polynomial-adjustment-cost form of as it is
used in FRB/US, FR-BDF and ECB-MC : the log level of the host
error-corrects towards a composite target, carries its own momentum, and
adds an expectation of the target’s future path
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
the baseline. For the same reason the historical fit cannot validate
such a term: its coefficient is calibrated, and its effect in a scenario
rests on the calibration evidence stated with it, not on the fit. Each
is switched by a parameter that restores the model without it at zero.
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
| $`C_t`$ | `AU_HH_COR` | Household consumption, rent at its trend (volume) |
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

Consumption, which carries rent at its trend, follows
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
output gap, and the lagged growth of after-tax real labour income, the
current-income channel of ECB-BASE’s hand-to-mouth households. A
personal income-tax change reaches after-tax labour income a quarter
later and this leg the quarter after; the leg is a direct channel beside
the tax change’s route through the income the target reads, not a faster
one. Labour income enters this leg in growth, not relative to its trend:
$`wt_t`$ is measured against trend effective labour, and in R0 and HY
the gap-form term $`\Delta els_{t-1} - \Delta els^{ref}_{t-1}`$ (switch
`au_cwg_on`) adds the trend’s deviation from its no-shock growth back,
so a permanent step in population or participation does not pull
consumption down for a quarter; in MCE the leg reads the trend’s growth
itself (below). Three cash-flow legs are written in the host and carried
at zero: the changes in the debt-service and deposit-income gaps and the
lagged change in real transfers. On Australian data none of them is
significant with the sign theory gives (the debt-service and
deposit-income estimates are $`0.0040`$, $`t = 1.04`$, and $`-0.0018`$,
$`t = -0.23`$; the transfers estimate is $`-0.022`$, $`t = -2.9`$, which
rejects the ported $`+0.031`$), so each is set to zero and disclosed
(disclosures 82 and 86). The rule for these legs is stricter than the
general coefficient policy: a leg is kept only if its estimate is
significant with the sign theory gives, and otherwise set to zero rather
than held at the reference’s value, so the reference’s own non-zero
debt-service and deposit-income loadings are not kept either. The
significant transfers estimate is not adopted because its sign reads as
transfers rising in downturns, not as households spending less when they
are paid. Transfers and interest still reach consumption, through the
income the target reads and through the household account below. Total
consumption including rent is not an expenditure aggregation of rent and
other spending but an adjustment of the host’s growth,
``` math
\begin{equation}
\Delta\ln C^{tot}_t = \Delta\ln C_t + \chi_{c}\,s_{rent}\bigl(\hat{y}^{\mathrm{dw}}_t - \hat{y}^{\mathrm{dw}}_{t-1}\bigr),
\label{eq:dd_households_c_total}
\end{equation}
```
(`AU_DLN_C`), in which the rent share $`s_{rent}`$ (`au_s_crent`,
0.2176) of consumption moves with the dwelling-services output gap
$`\hat{y}^{\mathrm{dw}}`$ at unit pass-through ($`\chi_c`$,
`au_chi_csup`). The host is measured on total household consumption,
imputed rent included, and carries rent at its trend, so its growth
enters at unit weight and the adjustment adds the rent share times the
change in the dwelling-services gap. This measure feeds the demand
indices, not GDP. The expenditure side of GDP adds to the host only the
rent moved by the dwelling-services shock, while dwelling value added
follows the lagged dwelling stock and the whole gap, so the part of the
gap that responds to demand is given up one for one by non-mining market
value added, the residual of the output identity, and moves that
sector’s demand gap.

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
three stocks. The stock propensities are calibrated near the wealth
sensitivity of that net-worth term, not at it: the two terms use
different income denominators and references, and at the launch stock
ratios a 1 per cent rise in all three stocks raises the target by about
0.12 per cent, against 0.1 per cent for a 1 per cent rise in net worth
through the historical term (a common propensity of about 0.0079 would
match it). Larger propensities, 0.035 on the two financial stocks and
0.024 on housing, were tested and are not used. They were derived from
the Reserve Bank’s state-panel wealth elasticities on stock ratios about
1.3 times smaller than the model’s, so on the model’s ratios they
correspond to elasticities about 1.3 times the panel’s. With them the
forward-regime responses of consumption and mining investment to a
permanent commodity-price rise were still moving at the horizon of the
forward-solution checks, because liquid assets net of debt then carry a
slow term into the target that nothing pulls back (disclosure 87). The
panel’s own elasticities, taken on the model’s ratios, were not tested
against those checks. The test is not independent support for the value
carried, and the sensitivity of the monetary and commodity-price
responses to the three propensities, alone or jointly with the model’s
other calibrations, is not reported here.

The fifth part is the household sector’s share of the economy’s external
position: $`nfd_t`$ (`AU_NFD_L`) is the shortfall of net foreign assets
from their anchor, in per cent of quarterly GDP, and the visible
$`/400`$ turns it into a fraction of annual GDP. Its propensity
$`a_{nfa} = 0.0197`$ (`au_c_nfa`) is the stock propensity 0.0095
rescaled from non-property income to GDP, so households treat net
foreign assets as part of one private net-worth aggregate, as AUS-M
does. The term applies that propensity to the whole of the nation’s
shortfall, without separating the part households hold or already count
in their financial assets, so its reading as household wealth is a
modelling choice and its overlap with the three stocks is not measured.
The term is in gap form and is the consumption half of the model’s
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
%% Compiled joint b7e77fdc54fb: AU_HH_IFA and AU_HH_HA carry the deviation from the reference at real trend growth,
%% (1/(1+au_g_y/100) - 1/(1+au_hh_g))*(stock(-1) - X_AU_HH*REF)*au_hh3_on, written here in the equivalent combined form.
ifa_t &= \frac{ifa^{ref}_{t-1}}{1+\bar{g}} + \frac{ifa_{t-1} - ifa^{ref}_{t-1}}{1+\bar{g}_y}
  + ifa_0\bigl(v_e\,\Delta\tilde{\imath}^{coe}_t + v_b\,\Delta\tilde{\imath}^{10}_t - \Delta ynp_t
  - (\Delta els_t - \bar{g}_y)\bigr) + \frac{s_{sup}\,wt_t + s_{imp}\,pr_t}{4} , \notag \\
ha_t &= (1-\delta_{ha})\Bigl(\frac{ha^{ref}_{t-1}}{1+\bar{g}} + \frac{ha_{t-1} - ha^{ref}_{t-1}}{1+\bar{g}_y}\Bigr)
  + ha_0\bigl(\Delta ph_t - \Delta ynp_t - (\Delta els_t - \bar{g}_y)\bigr)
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
The dwelling surplus includes owner-occupiers’ imputed rent, an income
in kind; the spending term’s share is total consumption including rent
(1.083 of non-property income), so the two offset at the launch, but the
term moves with the consumption host, which carries rent only at its
trend, so a deviation of dwelling value added from its path moves the
surplus, and liquid saving, with no matching movement in rent spent.
Liquid assets net of debt are a nominal claim: the ratio is diluted at
trend nominal income growth, and the launch ratio is revalued by the
excess of nominal income growth over trend real growth, with $`P^{cpi}`$
the consumer price index. On the no-shock path the trend inflation in
that bracket is a constant forcing term, beside the trend inflation
already in $`\bar{g}`$; it sets the level of the no-shock path and
cancels from deviations unless trend inflation changes. Illiquid
financial assets and housing are revalued in real terms, so a deviation
of either from its reference is carried over at trend real growth, while
the reference itself, which is the stock on history and its no-shock
path on the projection, is diluted at nominal growth; the switch is the
one that puts the stocks in the target (`au_hh3_on`). Illiquid financial
assets accumulate the contributions and part of property income and are
revalued on changes in the cost-of-equity and 10-year yield gaps, with
the equity and bond loadings $`v_e = -0.23128`$ and $`v_b = -0.08938`$
(`au_fw_ve`, `au_fw_vb`) calibrated in ECB-MC’s form for household
financial wealth (disclosure 50): each is the market-valued equity or
bond share of household financial assets (0.474 and 0.094) divided by
the calibrated level of its yield in per cent per quarter (about 2.05
and 1.05), the revaluation $`\Delta\ln P = -\Delta i/i`$ of a
perpetuity. Because each loading divides by a level in the same unit as
the change it multiplies, the term is already a fraction and needs no
$`/100`$ bridge. Housing is revalued by house prices, depreciates and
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
`phi_fo_w_qn_m` $`= 0.0826`$, the foreign-owned share 0.7 times mining’s
share of output 0.118). The deduction is an approximation: it turns the
proportional excess of mining capacity into a level with mining’s fixed
share of potential, so it equals the foreign-owned share of the excess
in levels only while mining’s benchmark capacity stays at that share of
potential output. Government spending is not netted from it, as in
FR-BDF and ECB-BASE: netting government’s own (non-market) output would
make a temporary rise in government spending lower the consumption
target while household potential and the permanent-income state adjust,
and Australian data do not support it (disclosure 23). The income
elasticity $`a_y`$ (`au_hh_ypot`) is imposed at one, and the constant
$`\kappa^{c}_{0}`$ (`au_consumption_tar_const` $`= -0.6367`$) is
re-estimated with each data vintage as a normalisation.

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
through this term, and the historical fit, which includes the realised
term at unit weight, does not test the transfer channel through which a
simulated windfall reaches households; whether the speed profiles behind
the calibrated consumption speed depend on the term’s presence in the
history is not tested. The budget books the public share as company tax
and royalties and returns it through its debt stabiliser, and household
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
added back (disclosure 76). Potential therefore cancels from the income
part of the target only once the present value has settled, and then the
target tracks a lasting deviation of non-property income from its
no-shock path, not the level of income, since the ratio and the
permanent-income state both net reference paths. During adjustment a
change in household potential passes partly through to the target,
because the anchor reads it in full while the present value offsets only
its weight $`\omega_{yh}`$ of it at once and the rest at the pace of the
permanent-income state; that transitional channel is not separated from
income and transfers in the responses reported here. The labour-income
gap $`wt_t`$ is real after-tax compensation at consumer prices relative
to trend effective labour,
$`wb_t = \ln(COE_t/P^{C}_t) - n^{*}_t - eff_t - lsup_t + nsup_t - c_{wb}`$,
less $`0.4\,\tau^{P}_{t-1}`$; with $`\tau_{np} = -0.3587`$
(`au_dis_tax_np`) on the payable leg, a sustained one-point rise in the
tax gap lowers the income the target reads by 0.70 points in total, the
after-tax scale on labour income (disclosure 39). The total is a
calibration, not a derivation from tax accounting: the lagged leg is the
reference’s 0.4 on labour income, at labour’s weight in the aggregate,
and the payable leg is derived so that the two sum to 0.70. The split
sets the timing, since the payable leg moves non-property income in the
quarter of the tax change and the labour-income leg a quarter later.
Both references in $`yh_t`$ are in gap form, so in simulation $`yh_t`$
is non-property income’s deviation from its own no-shock path, less the
deviation of household potential from the efficiency-labour trend. Both
references equal their realised series on history and their no-shock
paths on the projection, so $`yh_t`$ is identically zero on history and
on the no-shock path, and moves only on a shock; it cannot identify a
persistence. The perceived law of $`yh_t`$, from which the belief
companion and the weight $`\omega_{yh}`$ are formed, is an
autoregression at 0.9636 carried from the feature reference’s companion,
not estimated on the gap-form series. The income-tax gap is the
household income-tax rate on compensation of employees (ABS 5206)
relative to its mean since 1995; its persistence $`\rho_\tau = 0.776`$
is estimated on it each vintage ($`t = 13.3`$), and its output-gap
loading $`\alpha_\tau = 0.05`$ is the reference’s, the estimate being
insignificant. The block also carries the GST-rate gap law read by the
price block, an AR(1) at 0.9 with no output-gap loading.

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
their expectations forecast the components’ future *changes*. Those
forecasts still depend on the components’ current and lagged levels
through the belief law, so a level that the law expects to unwind moves
the forecast change, but a component’s level enters the host directly
only through the error correction on the full target. The inflation
component’s expectation reads the same object the target reads, the
belief inflation gap plus its wedge, in R0 and HY (disclosure 102).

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
a lasting change in income, where MCE delivers all of it. The
cancellation of the sum holds once a lasting change has passed fully
through the permanent-income state; how the four terms treat a temporary
change in income, and the transition after a lasting one, is not shown
here. The terms are in gap form and are read in R0 and HY only.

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
data-reference="app:solution">18</a>). In MCE the labour-income leg
reads the growth of effective labour itself,
$`\alpha_{wb}(\Delta wt_{t-1} + \Delta els_{t-1})`$, with no reference,
and $`g^{c}`$ subtracts its loading. On a balanced path, where the
anchor and effective labour grow at a common rate $`g`$ and $`wt_t`$ is
constant, the momentum lag, the recursion, the growth-neutrality term
and the labour leg together supply
$`\beta^{c}_{1}g + \beta^{c}_{0}g/(1-\beta(1-\beta^{c}_{0})) + g^{c}g + \alpha_{wb}g = g`$,
so the forward host grows with its anchor at a zero target gap, on the
no-shock path and after a permanent step in the trend alike (disclosures
100 and 108). In the hybrid regime (HY) financial-market prices are
forward-looking while the PAC hosts keep the belief-VAR expectations of
R0. A component’s kind therefore matters in R0 and HY, not in MCE. The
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
(disclosure 37). The choice is an exception to the coefficient policy:
no single Australian estimate is adopted, the specifications spanning
that range, and the speed alone is moved, to a benchmark value those
estimates admit, while the momentum lag stays at the reference’s value.
A sizing regression in the host’s own frame that is not PAC-consistent
reads a slower speed, 0.056; it is not acted on (disclosure 86). The
momentum lag is small (0.01), so consumption’s dynamics are set almost
entirely by the speed and the expectation terms; the host’s own roots
are real, 0.88 and 0.01. In the host’s frame, on 1997:Q4–2026:Q2 with
one dummy for each quarter of 2020–21 ($`T = 115`$), the output-gap leg
is estimated at 0.18, which does not reject the 0.08 carried (it is
biased upwards, because consumption is part of output), and the lagged
labour-income leg at 0.10, borderline against the 0.18 carried; both are
left. The real-rate semi-elasticity is a calibration to FR-BDF’s anchor,
one of the calibrated legs whose half and double variants are reported
in disclosure 32.

<div id="tab:dd_households_c_prov">

| Symbol | Model name | Value | Provenance |
|:---|:---|:---|:---|
| $`\beta^{c}_{0}`$ | `au_ecm_pac_consumption` | 0.12 | calibrated inside the Australian estimates (0.04–0.14) |
| $`\beta^{c}_{1}`$ | `au_hh_cor_pac_L1` | 0.01 | ported; not estimable in the block |
| $`a_i = -a_\pi`$ | `au_c_tw_i_live` | $`-0.0115`$ | calibrated to FR-BDF |
| $`\gamma_n,\ \gamma_f,\ \gamma_h`$ | `au_hh_gn`, `au_hh_gi`, `au_hh_gh` | 0.0095 each | calibrated near the wealth sensitivity of the net-worth term (0.12 against 0.1 on log net worth; larger values tested, about 1.3 times the RBA panel’s elasticities on the model’s stock ratios, fail the forward checks) |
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
building nothing but depreciation and trend growth would close the
stock’s shortfall: the shortfall relative to trend, which the term
reads, would decay with a half-life of about 14 years, and the shortfall
in levels with one of about 24 years. The loading is the data’s point
value and is not identified ($`t = -0.83`$); EMMA and AUS-M carry the
same feedback through Tobin’s $`q`$, and FR-BDF and ECB-BASE through
income over the housing stock in the house-price target (disclosure 80).
The stock term enters the error correction only; the expectation
forecasts the anchor and the belief state.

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
elasticity on that index, and a real-rate pair
$`a_{\hat{h},i} = -a_{\hat{h},\pi} = -0.0156`$. The pair is the dwelling
target’s user cost: FR-BDF, ECB-BASE and ECB-MC carry a real
lending-rate user cost in the target, and on Australian data in
ECB-BASE’s form the user cost enters at $`-1.30`$ on its level
(Newey–West $`t = -1.37`$), so the pair is calibrated at
$`(4/100)\times(-1.2968)\times(1-0.699)`$ to move the dwelling target by
$`-1.30`$ per cent in the long run per sustained percentage point of the
annualised real cash rate, holding the sector gaps and the dwelling
stock fixed (disclosure 80). That is the target’s fixed-stock
semi-elasticity, not the long-run response of investment, which is
smaller because the stock term pulls the target back up as the stock
falls, and which depends on how the other drivers adjust. Both dwelling
calibrations use Australian point values, not values from the feature
reference: the stock term is new to this model, and the user cost takes
the form the reference models carry in the target, whose Australian
estimate in ECB-BASE’s form is close to ECB-BASE’s own. The unit
activity elasticity applies to the weighted index, not to a level gap in
non-mining market output: the largest part of the index,
$`\hat{y}^{\mathrm{nm}}`$, is the demand-growth filter `AU_YHAT_NM`
(Section <a href="#sec:dd_overview_gva" data-reference-type="ref"
data-reference="sec:dd_overview_gva">2.3</a>), which forgets a level gap
once demand grows at trend again, so the activity term can fade while
market output stays below potential, and the elasticity does not imply a
sustained response to a lasting shortfall. The pair is deflated by
expected inflation $`\pi^{e}`$: in R0 and HY the belief layer’s state
with a reference wedge, in gap form, and in MCE the expectation formed
in the previous quarter of the current quarter’s inflation, so a
surprise is not read as expected (disclosures 84 and 107). This
component is of kind dl at unit weight $`w_{\hat{h}}`$; its minted
expectation loads mainly on the lagged belief state ($`-0.104`$) and the
non-mining output gap (0.029). In MCE the expectation block is replaced
by the recursion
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
model’s law, and the projection re-bases the target at the launch.
Re-basing removes the level the trend has reached, not its slope, so the
projected error correction runs at a speed estimated on the assumption
that the sample trend in the target gap does not continue. The 95 per
cent likelihood set for the speed is $`[0.09,\ 0.22]`$ and for the lag
$`[0.05,\ 0.30]`$. The speed without the trend, 0.05, is rejected
(likelihood ratio 8.1), and so is the feature reference’s 0.5397
(likelihood ratio 236). A native least-squares fit of the host without
the trend gives a slower speed, 0.065 (standard error 0.041), which
differs from 0.15 at the 5 per cent level. The accelerator $`b^{h}_{3}`$
on the change in the output gap stays at the reference’s 0.218,
calibrated. Estimated freely it is 2.24, but most of that is the
mechanical link: dwelling investment is part of GDP, and the predicted
bias is about 1.5. On an output measure that excludes dwellings it is
wrong-signed (an instrumental-variables estimate of $`-4.45`$,
$`t = -3.2`$, excluding 2020–21) or, on the full sample, insignificant
($`-0.82`$); the carried value is close to ECB-BASE’s 0.227. None of
these fits identifies the structural effect, so the carried value rests
on the reference and on that comparison, not on Australian evidence. At
the estimated speed and lag the host’s own roots are real, 0.80 and
0.25.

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
The output-gap loading $`\alpha_{ph,y}`$ is zero. The equilibrium is the
error-correction target, not the level at which the gap settles: with
the gap’s change at zero the law gives
$`ph = ph^{eq} + (\alpha_{ph,r}/\lambda_{ph})(\tilde{\imath} - \pi^{e})/100 + (\alpha_{ph,hd}/\lambda_{ph})\,hd`$,
so a sustained rise in the real policy-rate gap lowers the settled price
gap by about twice what the capitalisation alone implies, and a
persistent shortage of dwellings per head holds it above the
equilibrium. The law’s form is the feature reference’s. Its persistence
and error-correction speed are estimated on Australian data (1995 on,
without 2020–21, $`T = 118`$), with a constant, a linear trend and a
trend that stops in 2003Q3 as regressors of the fit only, the method
used for the dwelling host; the reference’s speed of 0.184 is rejected
($`t = -2.78`$). The trend that stops in 2003Q3 controls for the splice
of the two price indices; the estimated speed and the rejection are
conditional on that treatment, and the simulated law carries neither
trend. The real-rate loading is not identified on the same fit (a free
estimate of $`-0.39`$, $`t = -1.51`$) and is calibrated at $`-0.47`$,
between the estimate and the reference’s $`-0.83`$ and near the estimate
on data to 2019, the largest loading the block’s acceptance test admits
(disclosure 83). The housing-demand loading is calibrated so that, at
the estimated speed, it keeps the reference’s long-run effect (the fit
does not reject it). The law’s own roots are a complex pair of modulus
0.71. The equilibrium’s capitalisation and stamp-duty terms are the
reference’s, whose equilibrium carried three further terms that are
exactly zero there, so the chain has no dependence on the fiscal
accounts. The real rates in the law and in the user cost $`uc^{tr}`$ are
deflated by expected inflation, read as in the dwelling belief state:
the belief layer’s state with a wedge in R0 and HY, the expectation
formed the quarter before in MCE. The house-price gap is the linearly
de-trended log of a nominal house-price index deflated by the consumer
price index, and its residual is large by construction: the law closes
gaps in years, while the de-trended series swings over decades.

House prices reach the rest of the model through two routes: the
capital-gains leg of the dwelling host and the housing stock in the
household account
<a href="#eq:dd_households_wealth" data-reference-type="eqref"
data-reference="eq:dd_households_wealth">[eq:dd_households_wealth]</a>,
which they revalue. The net-worth gap that the fiscal block builds also
reads them, but the consumption target reads that gap only through its
no-shock path, and the debt-to-income and debt-service gaps that housing
turnover moves reach consumption only through the debt-service leg
carried at zero, so in simulation these are reporting series. The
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
$`-0.36`$ to $`-0.12`$ per cent in all three regimes. With the host’s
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
per cent in HY, with the peak after 20 to 30 years. That peak clears the
one-sided band (at least $`+0.24`$ per cent), but the band’s figure
refers to a five-year horizon, so the comparison does not show how
AUSPAC’s response compares at five years. In AUSPAC the public share of
the windfall is returned to households through the budget’s transfers, a
channel the long-run response depends on; its contribution, against
private dividends and real purchasing power, is not separated here
(disclosure 77). A 10 per cent appreciation lowers consumption by about
$`0.31`$, $`0.30`$ and $`0.28`$ per cent in R0, MCE and HY, inside the
band of $`-0.9`$ to $`+0.3`$, while dwelling investment rises by about
$`1.16`$, $`1.36`$ and $`1.14`$ per cent, inside the band of $`-0.65`$
to $`+3`$, with the policy rate about 0.75 percentage points lower in
R0. After a one-percentage-point cost-push shock to the non-mining
value-added price dwelling investment falls in every regime ($`-0.29`$,
$`-0.54`$ and $`-0.29`$ per cent). The real rate the dwelling equations
read is deflated by expected rather than realised inflation, which can
keep it from falling as inflation rises, but the contributions of that
real rate, activity and house prices to the fall are not decomposed
here, and in MCE, where the shock is known after its first quarter,
expected and realised inflation coincide from then on. After a permanent
1 per cent rise in labour efficiency consumption rises about $`0.98`$
per cent in R0, $`0.97`$ per cent in HY and $`0.94`$ per cent in MCE,
where it is still rising at the end of the 40-year horizon, beside GDP’s
$`1.03`$ per cent in R0, and dwelling investment overshoots, by about
$`2.3`$ per cent in the fourth year in R0, while the dwelling stock
adjusts to the higher efficiency-labour trend its target reads.

## Disclosed limitations

Five standing properties bear on these blocks. First, several
coefficients that shape the household responses are calibrations, not
estimates: consumption’s error-correction speed sits inside the range
the PAC-consistent Australian estimates span, while a sizing regression
in the host’s frame reads it slower (disclosures 37 and 86); the
dwelling target’s user-cost pair and stock loading are Australian point
values the data do not identify (disclosure 80); and the house-price
law’s real-rate and housing-demand loadings are calibrations at an
estimated speed (disclosure 83). The dwelling speed is estimated with a
trend in the fit, and a native fit without the trend gives a slower
speed that differs from it. Second, the household account’s stock
propensities are calibrated near the wealth sensitivity of the net-worth
term, about a third of the financial-stock value and half the housing
value that the Reserve Bank’s state-panel elasticities imply on the
model’s stock ratios. Larger values tested, about 1.3 times the panel’s,
leave slow terms in the forward-regime targets, but the panel’s own
values were not tested against those checks, and how much the headline
responses depend on these calibrations is not reported here. The stocks’
histories are their laws run from zero, so their levels are not the ABS
balance sheets and only their deviations carry information (disclosure
87). Third, after a permanent commodity-price rise the consumption
response peaks decades after the comparator’s five-year horizon, so the
two are not compared at a common horizon, and it is conditional on the
budget returning the public share of the windfall to households, a
channel whose contribution is not separated from private dividends and
real purchasing power; a user who assumes the government keeps the
windfall should not read the consumption response (disclosures 76 and
77). Fourth, the net foreign asset term in the consumption target closes
the external balance only slowly: at the calibrated propensity net
foreign asset deviations decay with a half-life of about 100 quarters,
and after a permanent commodity-price rise they are still moving at the
end of the solution horizon (disclosure 93). Fifth, in MCE, the only
regime that uses it, the order-one recursion
<a href="#eq:dd_households_mce" data-reference-type="eqref"
data-reference="eq:dd_households_mce">[eq:dd_households_mce]</a> differs
from Dynare’s native order-$`m`$ form, by expectation terms of order
$`10^{-4}`$ per quarter in consumption and less in dwelling investment,
evaluated along the solved path of the monetary shock on an earlier
build that did not yet carry the MCE growth-neutrality terms, a
diagnostic rather than a bound on re-solved responses (disclosure 9);
the hybrid regime keeps the belief-VAR expectations of R0 in both hosts.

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
calibration inside the Australian range, the dwelling target’s user-cost
pair and stock loading are calibrated at Australian point values, and
the other coefficients of the two hosts are the reference’s or
calibrations, each with its basis in
Tables <a href="#tab:dd_households_c_prov" data-reference-type="ref"
data-reference="tab:dd_households_c_prov">4</a> and
<a href="#tab:dd_households_ih_prov" data-reference-type="ref"
data-reference="tab:dd_households_ih_prov">5</a>.

# Business Investment

Business investment is the expenditure component most sensitive to the
policy rate in AUSPAC and the flow that accumulates the productive
capital stock read by potential output
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). The model carries it as two
behavioural hosts with different economics. Non-mining business
investment is a polynomial-adjustment-cost (PAC) host whose target is a
capital-demand condition: desired investment scales with effective
labour supply and with the capital part of non-mining market potential
(evaluated on aggregate effective labour), rises with the gap between
the desired and the actual capital stock, and falls with the user cost
of capital. Monetary policy reaches it through the cash rate and the
ten-year yield in the user cost and through the inflation anchor. Mining
investment is a second PAC host whose target is a commodity cash-flow
condition in Australian dollars; it carries no interest-rate term and
adjusts towards both its flow target and the mining capital stock. Farm
business investment is an exogenous path that scales with efficiency and
labour supply. Aggregate business investment is the sum of the three in
chain-volume levels,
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
the demand-growth filter `AU_YHAT_NM`, whose law
Section <a href="#sec:dd_overview_gva" data-reference-type="ref"
data-reference="sec:dd_overview_gva">2.3</a> gives, and
$`\hat{y}^{\mathrm{nm},dem}_t`$ for the non-mining market demand gap
(`AU_YHAT_NM_DEM`), so that
$`\hat{y}^{\mathrm{nm},dem}_t/w^{QN}_{\mathrm{nm}}`$, the gap divided by
the sector weight `au_w_qn_nm`, is the level gap, the log of non-mining
market output less its potential; and
$`df_t = \ln(C_t + I^{H}_t + G_t + I^{G}_t + X_t)`$ for final demand
excluding business investment (summed chain volumes), whose growth less
the balanced-growth rate $`g`$ is the identity `AU_DF_G`;
$`g = \texttt{au\_g\_ib}/100`$ converts the parameter, held in per cent
per quarter, to the log-difference (fraction) units of $`\Delta df_t`$.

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
capital–labour ratio. The term reads aggregate effective labour, whereas
sectoral potential reads effective labour adjusted for the market
sector’s share of employment; the two inputs coincide on history and on
the no-shock path, but a shock that moves employment between sectors
changes sectoral potential directly and does not enter this term. With
it the target scales on output, as FR-BDF and ECB-BASE scale desired
capital, rather than on labour alone, which carries no capital. Its
weight $`\kappa_k`$ (`au_inv_kn`) is imposed at the references’ unit
scale: the data’s free loading, 1.7 with a standard error of 3.3, does
not reject it (disclosure 83). The term is in gap form ($`x^{kn}`$,
`X_AU_KNMREF`).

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
forward-regime walls of
Appendix <a href="#app:solution:walls" data-reference-type="ref"
data-reference="app:solution:walls">18.2</a> fail: the reversion of the
forward expectations (W2), on the value-added price’s expectation, and
the growth neutrality of the forward targets (W3e), on the consumption
host. The walls admit a window of about 0.71 to 0.83, and 0.75 is the
value inside it with the larger smallest wall margin, within one
standard error of the data’s point (disclosure 83). Because these walls
chose the value, their passing at 0.75 is a condition of the choice, not
independent evidence for it. The term is in gap form ($`x^{q}`$,
`X_AU_QREF`).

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
  & +\; (1-\rho_{ib})\bigl(\hat{y}^{\mathrm{nm},dem}_{t-1}/w^{QN}_{\mathrm{nm}} - \hat{y}^{\mathrm{nm}}_{t-1} - x^{g}_t\bigr)
  \;+\; \varepsilon^{h}_t ,
  \qquad \rho_{ib} = 0.694,\quad
  \sigma_w \;=\; -\frac{\sigma_{\mathrm{nm}}}{uc_{ss}} \;=\; -0.2169 ,
  \end{aligned}
\end{equation}
```
which partially adjusts towards the non-mining output gap plus the
user-cost term; it is the reference’s target law (`rho_ib_aux_w`)
carried as a member of the block’s belief VAR. The second line, in gap
form ($`x^{g}`$, `X_AU_GNMREF`), replaces the demand-growth gap
$`\hat{y}^{\mathrm{nm}}`$, a filter of demand growth that forgets a
level gap, by the level market output gap
$`\hat{y}^{\mathrm{nm},dem}/w^{QN}_{\mathrm{nm}}`$, the object the hours
companion reads
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>); on the no-shock path the second
line is zero and the belief state reads $`\hat{y}^{\mathrm{nm}}`$. The
substitution aligns the input, not the law: the block’s belief VAR, on
which the expectation’s loadings are minted, still projects the
output-gap state with its own perceived law
(Section <a href="#sec:dd_expectations_belief" data-reference-type="ref"
data-reference="sec:dd_expectations_belief">3.1</a>), not with a law for
the level gap
(Section <a href="#sec:dd_investment_limits" data-reference-type="ref"
data-reference="sec:dd_investment_limits">6.6</a>). In the user-cost
term $`\sigma_w`$ is `sigma_nm_w`, $`\sigma_{\mathrm{nm}} = 0.5366`$ is
the reference’s CES elasticity of substitution in the non-mining market
sector, and $`uc_{ss} = 2.4739`$. Dividing the percentage-point gap by
the steady-state user cost turns it into a proportional deviation,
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
  \;+\; h^{h}_{y}\bigl(\hat{y}^{\mathrm{nm},dem}_{t-1}/w^{QN}_{\mathrm{nm}} - x^{g}_t\bigr)
  \;+\; \textstyle\sum_{j} h^{h}_{j}\,z_{j,t-1},
\end{equation}
```
where the last sum runs over the other states of $`z`$. Two features
matter. First, the output-gap state is read as the belief state reads
it: the level market gap less $`x^{g}`$, the no-shock path of its
difference from the demand-growth filter, so that on history and on the
no-shock path the input is the filter and in deviations from that path
it is the level gap. The expectation thus reads the driver its own
target carries, although with loadings minted on the companion’s
perceived law for that state rather than on the level gap’s own
dynamics. Second, the user-cost gap and the belief state enter less
their values a quarter earlier on the no-shock reference path
($`x^{r}`$, `X_AU_RKBREF`; $`x^{h}`$, `X_AU_IBHREF`; both zero on
history, so the estimated term and the residual history are unchanged).
A level read would forecast the return of both states to zero, which on
the no-shock path does not happen: the user-cost gap stands above zero
there (Section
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
2019’s lagged change of the non-mining market demand gap, which
Australian data reject. The coefficient is the full-sample estimate with
the history’s own demand trend ($`t = 2.20`$); it is significant only
with 2020–21 in the sample, and without those quarters no form of the
leg is (disclosure 42). Excluding business investment from final demand
removes the mechanical overlap with investment’s own spending, but not
simultaneity through common shocks, and no usable instrument was found
on this sample; the business-investment responses, the early response to
government spending in particular, are conditional on the leg at this
value. Tobin’s $`q`$ in gap form is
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
$`\sigma_{\mathrm{nm}}/(1-\alpha_{\mathrm{nm}})`$, the user-cost
elasticity of the capital–labour ratio that the CES first-order
condition implies at the normalisation point, where capital’s share
equals $`\alpha`$; the belief component’s $`\sigma_w`$ carries the
elasticity $`\sigma`$ of the capital–output ratio instead. The
coefficient sets the desired stock in the stock gap; away from the
normalisation, and once the rest of the block responds, the elasticity
of the capital stock that the block implies need not equal it. The gap
reaches investment through the target, at $`\kappa_q`$ in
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
deviation from the effective target (the Fisher term; the household real
rates are measured differently, deflating the policy-rate gap by an
expected-inflation gap against the perceived anchor with no such term,
so the two real rates differ when the anchor departs from the effective
target), $`rp^{k}`$ is the relative price of capital goods, $`cg^{k}`$
the smoothed expected capital gain on them and $`\tau^{cit}`$ the
corporate-income-tax gap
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
fails the forward stability wall, so the persistence is held. The
investment responses below rest on the calibrated persistence and on the
imposed long-run gain; their sensitivity to either is not reported here.
The rate leg is *imposed* at $`a_i = 1-\rho_r = 0.109`$ (`au_rkb_i10y`),
a long-run gain of exactly one on the funding rate, by the doctrine
already used for the Fisher term. The other four are derived from the
same persistence so that each long-run gain equals the reference’s
static Jorgenson coefficient: $`a_\pi = 1-\rho_r = 0.109`$ gives a gain
of exactly one on the anchor, so a percentage point higher anchor lowers
the real user cost one for one;
$`a_{rp} = (1-\rho_r)\,uc_{ss} = 0.270`$;
$`a_{cg} = (1-\rho_r)(1-\delta) = 0.108`$; and $`a_{cit} = 0.386`$,
$`(1-\rho_r)`$ times the tax-wedge gain $`uc_{ss}/(1-\tau^{cit}_{ss})`$.
The four gains are the coefficients of one level formula, the
reference’s linear Jorgenson user cost in per cent per quarter
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>): the real funding rate plus
depreciation, less $`(1-\delta)`$ times the expected capital gain, plus
$`uc_{ss}/100`$ times the relative price of capital goods and
$`uc_{ss}/(1-\tau^{cit}_{ss})`$ times the tax gap. The last two are the
first-order terms, at the steady state, of scaling the cost by the
relative price of capital goods, as do, and of grossing it up by
$`1/(1-\tau^{cit})`$, as ECB-MC does; the funding-rate, Fisher and
capital-gain legs enter the linear form unscaled. The four gains are
also the exact steady-state derivatives of one multiplicative formula,
the one in which the relative price and the tax wedge are both
normalised at their steady-state values, so the funding-rate gain stays
one; grossing up without that normalisation, as ECB-MC does, would raise
the funding-rate gain to $`1/(1-\tau^{cit}_{ss})`$. A sustained
percentage point on the cash rate and the ten-year yield together
therefore raises the user cost by a percentage point in the long run,
and the cash rate reaches it directly as well as through the ten-year
yield’s expected policy path.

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
where $`p^{ib}`$ (`AU_P_IB_L`) is the business-investment deflator in
the price block’s anchor-net form and $`p^{q,\mathrm{nm}}`$
(`AU_P_QNM_L`) the cumulated non-mining value-added price, both in per
cent; $`p^{*}`$ (`AU_P_STAR_L`) cumulates the drift of the inflation
anchor away from the target, so that $`p^{ib} + p^{*}`$ is the
deflator’s actual level
(Section <a href="#sec:dd_prices_deflators" data-reference-type="ref"
data-reference="sec:dd_prices_deflators">8.2</a>) and $`rp^{k}`$ is one
hundred times the log relative price of capital goods less a launch
constant $`rp_0`$. The smoothing speed $`\rho_{cg}`$ (`au_rho_cg`) is
*calibrated*, not estimated: the Australian data do not identify it, and
the model takes ECB-MC’s coded value , a half-life of about 27 quarters,
in place of the reference’s $`0.85`$, under which a transitory move in
value-added prices swung non-mining investment by about $`\pm1.5`$ per
cent (disclosure 10). On the earlier version of the model on which the
smoother was chosen, with $`\rho_{cg} = 0.975`$, a one-quarter one per
cent value-added price shock with the policy rate and the nominal
exchange rate held lowered GDP by about $`0.08`$ per cent with no
overshoot (disclosure 10); on the version whose responses are reported,
the same experiment, with the nominal rate held over forty quarters,
lowers GDP by about $`0.29`$ per cent at the trough, against FR-BDF’s
$`0.47`$ per cent
(Section <a href="#sec:properties_dd_euro" data-reference-type="ref"
data-reference="sec:properties_dd_euro">11.5.2</a>).[^2] The belief VAR
carries its own perceived law for the user-cost gap, which R0 and HY use
to form the investment expectation. That companion law matches the
realised law in
equation <a href="#eq:dd_investment_uc" data-reference-type="eqref"
data-reference="eq:dd_investment_uc">[eq:dd_investment_uc]</a> in two
coefficients: its persistence is the live law’s own, and it loads the
lagged policy-rate gap at the live law’s R0 reduced form, the rate leg
times the cash-rate weight plus the long-rate weight times the R0
ten-year yield’s loading on the policy-rate gap (calibrated, and checked
against the built model, within a tolerance, at every build). The
companion therefore propagates the realised user-cost gap and a
policy-rate move at the live law’s R0 rates; it does not forecast the
live user cost’s full path. It carries no term-premium state, so it
cannot foresee a premium’s continuing effect on the yield, and in HY,
where the live ten-year yield is forward-looking, the R0 reduced form is
not the live law’s. The reference’s credit chain (leverage-driven loan
and bond spreads) is not carried.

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
Australian-dollar commodity price, the reference’s value. Only the
product enters the model; its split into a quasi-rent loading and a rent
share is the reference’s reading, which holds if a price gain divides
between rent and quasi-rent in the average proportion. The target
carries no interest rate: the reference found the domestic rate term
insignificant and wrong-signed and set it to zero, so the target has no
stationary gap component.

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
      + \frac{\hat{s}_{t-1} + \bar{s}_{t-1}}{100} + \theta_{feer}\,feer_{t-1} + \theta_{pc}\,pc_{t-1}\Bigr) \\
    & +\; h_{gap}\,\hat{p}^{com}_{t-1}
    \;+\; h_{bar}\,\bar{p}^{com}_{t-1}
    \;+\; h_{d}\,\Delta p^{com,c}_{t-1}
    \;+\; h_{s}\,\hat{s}_{t-1},
  \end{aligned}
\end{equation}
```
with $`h_o = -0.03`$, $`h_{gap} = 0.0110`$, $`h_{bar} = 0.0235`$,
$`h_d = 0.0168`$ and a negligible loading on the exchange-rate gap
($`h_s = 6.0\times10^{-5}`$), where $`\hat{p}^{com}`$, $`\bar{p}^{com}`$
and $`\Delta p^{com,c}`$ are the commodity-price gap, its trend and its
growth impulse defined below. Under the `dl` form the loading on the
lagged target is exactly minus the error-correction speed, so the
expectation cancels the error correction’s pull on the commodity
component and replaces it with a forecast of that component’s future
changes. Only the commodity component of the target enters that slot:
when the whole trending target entered it the host had no balanced
growth path, and the trend in effective labour reaches the host through
the growth-neutrality correction instead. The constant
$`h_0 = -0.00498`$ is the minted constant plus the term’s share of trend
growth, one less the own lag and $`\phi^{gn}_{\mathrm{m}}`$, times the
balanced-growth rate, so the expectation supplies that share on the
balanced path.

The slot reads the equilibrium real exchange rate net of every part the
companion that forecasts the target does not carry. The equilibrium rate
(Section <a href="#sec:dd_trade" data-reference-type="ref"
data-reference="sec:dd_trade">9</a>) is the sum of an immediate
commodity part,
$`-\theta_{rer,com}(\bar{p}^{com} - \bar p^{com}_{norm})`$ with
$`\theta_{rer,com} = 0.214`$ (`au_theta_rer_com`), centred on the sample
mean of the commodity-trend history (`au_pcom_norm`), a slower commodity
part $`-\theta_{pc}\,pc`$ ($`\theta_{pc} = 0.1856`$, `au_pcib_theta`,
with $`pc`$, `AU_PCIB_L`, the smooth of the cumulated displacement of
the commodity trend, a level, not of its quarterly growth) and the trade
term $`-\theta_{feer}\, feer`$ ($`\theta_{feer} = 0.5895`$,
`au_theta_feer`, with $`feer`$ the equilibrium part that moves with
world demand net of home supply, `AU_FEER_L`), each scaled by 100.
Adding back the last two leaves the immediate commodity part alone in
the slot.[^3] A permanent move in the trade term or the slower commodity
part therefore reaches mining investment through the error correction in
every regime, as effective labour and the cross rate do; if the slot
read the whole equilibrium rate it would cancel that error-correction
pull in R0 and HY, and those moves would reach mining investment there
only through the stock-adjustment term and the short-run commodity-price
leg, while in MCE the error correction would carry them as well.

#### Commodity prices and the rest of the block.

The mining block also holds the laws of the world commodity price. The
level returns to a driftless random-walk trend at speed
$`\lambda_{com} = 0.1`$, and its growth impulse is an autoregression
that reads the US output gap and a Chinese demand gap:
``` math
\begin{equation}
  \label{eq:dd_investment_pcom}
  \begin{aligned}
  p^{com}_t &= p^{com}_{t-1} + \Delta p^{com,c}_t - \lambda_{com}\bigl(p^{com}_{t-1} - \bar{p}^{com}_{t-1}\bigr) + \varepsilon^{step}_t,
  \qquad
  \bar{p}^{com}_t = \bar{p}^{com}_{t-1} + \varepsilon^{tot,perm}_t,
  \qquad \hat{p}^{com}_t = p^{com}_t - \bar{p}^{com}_t, \\
  \Delta p^{com,c}_t &= \rho_{com}\,\Delta p^{com,c}_{t-1} + b_{us}\,\frac{\hat{y}^{us}_t}{100} + b_{cn}\,\frac{\hat{c}^{cn}_{t-1}}{100} + \varepsilon^{com}_t ,
  \end{aligned}
\end{equation}
```
with $`\rho_{com} = 0.3839`$, $`b_{us} = 0.2895`$ and
$`b_{cn} = 1.0014`$, and with the US and Chinese gaps following their
own autoregressions (persistence 0.8057 and 0.365). The $`/100`$ bridges
convert the foreign gaps, in per cent, into log growth in fractions. The
trend carries no drift: estimated on the real commodity-price series the
model uses, the drift is not significantly different from zero, and a
relative price cannot grow without bound on a balanced growth path, so
zero drift is imposed as a theory target and history is carried by
permanent shocks to the trend. On history the trend equals the observed
level, so every historical price move is a permanent trend shock and the
restriction changes neither the historical trend nor the gap the mining
estimates read; the speed $`\lambda_{com}`$ and the mining companion’s
persistence of the commodity-price gap are the feature reference’s and
are not estimated on Australian data, and whether the mining estimates
hold on a smoother historical trend has not been tested. A shock to the
trend alone is news about the equilibrium, which the observed level
follows at $`\lambda_{com}`$; the step shock $`\varepsilon^{step}`$
moves the observed level itself, and a realised permanent rise, the
class table’s commodity arm, moves both together. The Chinese gap is
zero on history, so its channel opens only when a scenario shocks it;
its loading $`b_{cn}`$ is the feature reference’s estimate, which this
model’s history cannot identify. Mining capital follows a de-drifted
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
series is interpolated from annual data, a reason to discount the native
lag that the data themselves have not tested; no economic restriction or
simulation check applied here rules the native fit out. A PAC-consistent
profile, which re-mints the expectation at every grid point with the lag
held at $`0.33`$, puts the Australian interval for the speed at
$`0.002`$ to $`0.070`$ and rejects FR-BDF’s $`0.096`$ (likelihood ratio
8.5); the speed is calibrated at the top of that interval, nearest
FR-BDF. The interval is conditional on the held lag. It is also computed
on the flow target, without the stock term or the capital scale: that is
the model’s target on history, where both terms are in gap form and
zero, but not the target the model simulates, so $`0.07`$ is the top of
the interval for the flow specification rather than an established bound
for the specification carried.[^4] No trend, step or break enters.
Putting actual output in the target at unit elasticity, the scale FR-BDF
and ECB-BASE use, was tested and not adopted: the data are indifferent,
and the term makes the forward regimes’ neutrality measurement depend on
the terminal horizon (disclosure 42). The capital scale of
equation <a href="#eq:dd_investment_o" data-reference-type="eqref"
data-reference="eq:dd_investment_o">[eq:dd_investment_o]</a> brings the
target to the references’ output scale through the capital part of
potential instead.

For mining, two diagnostics on the same sample point in different
directions. The unconstrained non-linear least-squares fit, with every
coefficient free, drives the flow speed to zero ($`0.000`$, standard
error $`0.002`$) and rejects the calibrated $`0.03`$ by a Wald test
($`t = -17.3`$). A likelihood profile in the block’s own frame, which
re-mints the expectation at every grid point and re-fits the short-run
legs with the commodity-price and capital-stock legs kept, includes
$`0.03`$ in its 95 per cent set with or without a deterministic trend in
the target gap (disclosure 90); its set reaches the lowest speed on its
grid, so it does not exclude a speed near zero either. The Wald
statistic is computed at an estimate on the boundary of the admissible
range, where its standard error is not a reliable guide, so the profile
is the better test of $`0.03`$; neither diagnostic shows that the data
favour $`0.03`$ over slower speeds. The speed is held at $`0.03`$
because at so slow a speed as the native fit’s the long-run responses
are still moving after fifty years: a reason about the model’s
convergence, not evidence from the data. The momentum lag, the
commodity-price leg and the stock gap are estimated with the speed held,
and none is significant on that condition ($`t = 0.90`$, $`1.49`$ and
$`0.75`$). They are carried at those estimates nonetheless, an exception
to the adoption threshold of
Section <a href="#sec:dd_overview_pac" data-reference-type="ref"
data-reference="sec:dd_overview_pac">2.4</a>, on the record’s comparison
of fits: the reference’s values of the speed, the lag and the
commodity-price leg, with no stock term, fit the Australian data worse
in this host than the estimated set, and the stock term has no reference
value. The three are disclosed as weakly identified and the mining speed
as a calibration. The reading is that both speeds are modelling choices:
conditional on the held momentum lag, the Australian data bound the
non-mining speed only loosely, and they do not distinguish the mining
speed from speeds near zero.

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

The class table (`auspac/probes/class_table_report.txt`) scores
aggregate business investment $`IB_t`$, farm investment included, as the
percentage deviation from its own no-shock path. After a 100 basis point
one-quarter tightening, business investment reaches a trough of about
$`-1.34`$ per cent at quarter 15 in R0, $`-1.18`$ per cent at quarter 12
in MCE and $`-1.39`$ per cent at quarter 15 in HY, inside the class band
of $`-3.3`$ to $`-0.67`$ per cent in all three. Mining investment
carries no rate term but reads the Australian-dollar commodity price, so
a tightening reaches it only through the appreciation; farm investment
is exogenous; the rest of the response is the non-mining host’s: the
user cost in the belief component of its target and in the desired stock
that the stock term compares with actual capital, the rate gap in its
belief expectation, and the demand leg as final demand falls. The stock
term also shapes the recovery: as investment falls the stock falls short
of the desired stock, and the target then lifts investment back.

The long-rate channel is large. A 100 basis point term-premium shock,
which moves the ten-year yield directly, lowers business investment by
about $`1.66`$ per cent at quarter 17 in R0, $`1.46`$ per cent at
quarter 14 in MCE and $`1.64`$ per cent at quarter 17 in HY. There is no
class band, but the response is between about 1.7 and 3.5 times the
comparator models’ $`-0.47`$ to $`-0.86`$ per cent per point
(disclosure 83). The user cost reaches the target both through the
belief component and through the desired stock in the stock term; the
reported responses do not separate the two routes, and their sensitivity
to the stock-term loading inside the walls’ window is not reported for
this shock. The loading is held at its calibrated value rather than
tuned towards the comparators. Through the same two routes a one
percentage point rise in believed trend inflation, which lowers the real
user cost through the Fisher term, raises business investment by about
$`3.0`$ per cent in R0 and $`2.8`$ to $`2.9`$ per cent in MCE and HY (no
band).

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
move ($`+0.70`$ per cent), inside it. Each cell is the regime’s own
extremum, whichever lobe that is, so the R0 and HY cells read the late
lobe and the band the early one: they are different lobes, not a
disagreement in sign, and the early rise is the statistic to compare
with the band.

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
follows the belief layer’s perceived law, although the belief state and
its expectation read the level market gap: the input is aligned with the
target, the perceived law is not. The R0 and HY responses do not isolate
the effect of this mismatch, and their differences from MCE combine it
with the effect of model-consistent expectations.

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
is kept and the standing gap disclosed (disclosure 105). The linearised
capital law pins the growth of capital but not a unique balanced-path
ratio of capital to investment, so part of the gap, about one of its
fourteen points, is set by the launch conditions and can differ across
data vintages. Scenarios publish deviations from the no-shock path,
which removes these standing gaps from the published figures but not the
responses’ dependence on the baseline: the no-shock mining share, which
the constant sets, weights mining’s part of the percentage response of
total business investment.

#### Long-run composition of capital.

After a permanent home-only rise in population, participation, hours or
efficiency, total business investment scales one for one but the
non-mining capital stock settles at about 0.90 to 0.93 of its
proportional rise at 200 quarters, in all three regimes
(`auspac/probes/lr_neutrality_report.txt`); when world demand rises with
home supply it reaches about 0.97 to 0.99. These are known long-run
failures, disclosed as such (disclosure 83). Their source is the
relative price of capital goods in the user cost, which a home-only
supply rise raises through a weaker real exchange rate
(Section <a href="#sec:dd_supply_lr" data-reference-type="ref"
data-reference="sec:dd_supply_lr">4.7</a>). The stock term and the
capital scale in the target deepen the shortfall: on an earlier build of
this block it was smaller with the stock term, the capital scale and the
belief component’s level-gap read all removed; removing the level-gap
read alone left it unchanged, and removing either of the other two alone
did not restore the smaller shortfall. Those reads have not been
repeated on the build reported here, and the contributions of the two
terms and of the user cost’s legs have not been decomposed.

#### Speeds and slow modes.

No error-correction speed in this area is precisely determined on
Australian data in the form the model carries (disclosure 30 and the
tests above). Capital decays slowly after transitory shocks, with a
half-life of about thirty quarters (disclosure 13), and the
inflation-target shocks’ capital rows converge slowly at the published
horizon (disclosure 10). The policy rule has no neutral-rate term, and
the equilibrium real exchange rate closes permanent commodity and
world-demand shifts but not permanent shifts of public or private
demand, after which a small gap stands (disclosure 98).

#### Forward regimes.

In MCE and HY an announced rate rise lowers business investment before
it arrives (about $`-2.1`$ per cent by quarter 16 for a rise announced
for quarter 20, MCE), because the user cost reads the forward ten-year
yield (disclosure 21). In HY the anticipation comes from the live yield:
the investment expectation there is the backward companion’s, which
propagates the realised user-cost gap once the yield has moved it but
does not foresee the announced path. The MCE expectation is the
hand-rolled $`m{=}1`$ recursion on the live target rather than Dynare’s
native order-$`m`$ form; along the solved MCE path of the monetary
response, on an earlier build that did not yet carry the MCE
growth-neutrality terms, the two forms’ expectation terms differ by up
to $`6.3\times10^{-5}`$ a quarter in business investment and
$`6.2\times10^{-6}`$ in mining (disclosure 9), an on-path diagnostic
rather than a bound on re-solved responses. The forward equations of
both investment hosts carry a growth-neutrality term on the trend their
backward equations’ own terms read (disclosure 100).

#### Episodes.

The historical replications of
Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a> were run on an earlier specification of
the mining host, without the stock adjustment, the Australian-dollar
commodity price or the calibrated speed described above, so they
describe that specification rather than the host set out in this
section. With the outturns of the drivers imposed, that specification
reproduces the 2012 mining-investment unwind in direction and size (a
root-mean-square error of 22.5 per cent against 54 per cent for no
change), but under-predicts the 2003–13 mining-investment surge by 62
per cent even with commodity prices imposed, and without them it has
mining investment falling. These are in-sample replications, not
forecasts. They do not establish how the host of this section would
perform on the same episodes, and the evidence does not say whether the
shortfall lies in the target’s commodity elasticity, in the speed, or in
a channel the block does not carry.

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
| $`\hat{y}^{\mathrm{nm},dem}_t`$ | `AU_YHAT_NM_DEM` | non-mining market demand gap, a value-added-share contribution (fraction) |
| $`\mathit{rw}_t`$ | `AU_RW_L` | real wage measure: the value-added price target less the value-added price, the negative of the markup gap (price less target; log deviation) |
| $`d^{pop}_t`$ | `AU_DPOP_BAR` | perceived population-growth deviation |
| $`\hat{u}_t`$, $`u_t`$ | `AU_U_GAP`, `AU_U` | unemployment gap and rate (percentage points) |
| $`\bar{u}^{e}_t`$ | `AU_UBAR_EFF` | effective NAIRU (per cent) |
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
component $`n^{O}`$ scales one for one with trend market hours
(`AU_LSTAR_MKT_L`), trend market employment times trend and relative
hours per worker, read at a lag so that the block stays recursive
against the demand side: the elasticity $`s_n`$ (`au_hrs_scale`) is
imposed at 1, as every other trend target in the model is. Trend hours
per worker are trend labour supply in hours less trend labour supply in
persons. Trend market employment is trend employment net of the three
industries whose employment is modelled separately below,
$`\bar{n}^{mkt}_t = \ln\!\bigl(e^{\bar{n}_t} - N^{\mathrm{m}}_t - N^{\mathrm{nmk}}_t - N^{\mathrm{ag}}_t\bigr)`$,
and trend employment is labour supply in persons at the NAIRU,
$`\bar{n}_t = n^{s}_t + \ln(1-\bar{u}^{e}_t/100)`$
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
contribution in value-added-share units, divided by the market sector’s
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
data-reference="sec:dd_prices">8</a>) $`\mathit{rw}`$ is the price
target less the price, the negative of the markup gap: a cost push
lowers $`\mathit{rw}`$, so a leg with the reference’s negative sign
would hire into it; a relative factor-price leg, the wage against
marginal cost, makes unemployment fall after a tightening, and is not
carried either. The population leg carries perceived population growth,
itself an AR(1) with persistence `au_l_dpop_rho` $`= 0.5579`$ ported
from the reference’s demeaned estimate; on history the state is measured
by actual rather than trend population growth, an inherited substitution
the block report discloses.

The expectation terms are not formed on
equation <a href="#eq:dd_labour_hat" data-reference-type="eqref"
data-reference="eq:dd_labour_hat">[eq:dd_labour_hat]</a>. The block’s
belief VAR (`var_model esat_l`,
Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>) carries a companion law,
$`\hat{n}_t = \rho_n\hat{n}_{t-1} + a_y\,\kappa_{u}\,\hat{u}_{t-1}/100 + a_{pop}\,d^{pop}_{t-1}`$,
with $`\rho_n + a_y = 1`$ exactly. A VAR equation may read only that
VAR’s members, and the output gap is not one, so the companion’s forcing
is the unemployment gap mapped into an output gap by an Okun projection,
a least-squares fit of the aggregate output gap $`\hat{y}_t`$ on the
unemployment gap on history (excluding 2020–21). Because the live target
reads the market sector’s gap, the companion’s coefficient $`\kappa_u`$
is that fitted slope divided by the market sector’s value-added weight.
The division makes the companion’s target move as far as the target the
error correction closes on to the extent that the aggregate gap moves
with unemployment as the market sector’s share-weighted contribution
does; the fit does not test that approximation. The loadings minted on
the companion are then applied to the live economy: in the hat’s
expectation term the loading on the belief VAR’s non-mining gap state is
applied to the demand-growth filter `AU_YHAT_NM` on history and on the
no-shock path, and, in deviations from that path, to the deviation of
the market sector’s demand gap,
$`\hat{y}^{\mathrm{nm},dem}_{t-1}/w^{QN}_\mathrm{nm}`$, from its own
no-shock path, the driver the live target reads (disclosure 103). The
adjustment that substitutes the one input for the other is zero on
history and on the no-shock path by construction, so the level of the
input keeps the filter’s baseline.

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
non-mining market demand gap, so the short-run growth leg reads the
market sector’s cyclical output rather than its output growth, which on
a permanent efficiency gain would take supply-driven growth for a labour
requirement, and $`\gamma^{GN}`$ is the minted growth-neutrality
correction. Hours per worker follow
$`h_t = \rho_h h_{t-1} + a_h\,\hat{y}_t - \lambda_h(h_{t-1} - h^{*}_{t-1})`$,
where $`h^{*}`$ is the trend-hours deviation, an AR(1) with persistence
0.9, and market heads are the identity residual
$`N^{mkt}_t = L^{mkt}_t / e^{h^{tr}_t + h_t + h^{rel}_t}`$. Hours per
worker read the current aggregate output gap and total market hours the
current market gap, so heads can move in the impact quarter too, and the
identity alone fixes neither the order in which the two margins move nor
the cyclicality of GDP per hour. The class-shock responses simulated at
a different calibration of this host (momentum lag 0.798) had hours per
worker moving first, heads following and GDP per hour procyclical on
impact (disclosure 2); that ordering is a property of the simulated
paths, not of the identity, and it has not been measured on the
calibration described here. The history of market hours is the ABS
Labour Account’s hours actually worked in the market industries (all
industries less agriculture, mining, public administration, education
and health; 6150.0.55.003): $`h^{rel}_t`$, the log ratio of market to
all-industry hours per worker, averages $`+0.027`$ and is $`+0.035`$ at
launch (part-time growth in health and education lowers the all-industry
average); it also enters trend market hours, which the target reads a
quarter late, so the error-correction distance at $`t`$ carries
$`h^{rel}_{t-2} - h^{rel}_{t-1}`$. That difference stays in the distance
on history; on the projection $`h^{rel}`$ is held at its launch value,
so it cancels there, the launch quarter’s difference being part of the
launch distance that the add-factor below treats. The error correction
acts on the full target. The two expectation terms (`pe_l_o`,
`pe_l_hat`) are, in regime R0, fixed linear combinations $`h'z_{t-1}`$
of the lagged belief-VAR states with loadings minted by Dynare’s PAC
machinery (Appendix <a href="#app:pac" data-reference-type="ref"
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
contemporaneous gap loading is carried to the non-mining market demand
gap by its value-added weight, and the target’s autoregression and
companion gap loading are the reference’s values. No error-correction
speed of the hours host is identified on Australian data in this form:
the hours data reject the reference’s speed, and the host’s own speed is
calibrated inside the 95 per cent interval of the hours fit’s estimate
(below). The momentum lag is calibrated at 0.40 (disclosure 35), and the
growth leg is calibrated at 0.231, the heads equation’s value.
Conditional on the calibrated speed, the hours data give the lag 0.445
($`t = 3.74`$) and the growth leg 0.327 ($`t = 1.96`$ to two decimals,
at the adoption threshold), excluding 2020–21. A significant estimate is
necessary but not sufficient for adoption here: the lag is a round value
inside the 95 per cent interval of its conditional estimate, chosen
because a lag of 0.798 makes the host oscillate (below), and the growth
leg stays at 0.231, which the conditional estimate does not reject. The
hours-per-worker slope is calibrated at the Australian point estimate,
excluding 2020–21 ($`t = 1.93`$), just short of the adoption threshold;
the reference’s hand-calibrated 0.50 is rejected by the same data, so in
this case a sub-threshold Australian estimate replaces a rejected
reference value rather than the reference value being kept. The
mechanical classifier behind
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
| $`b_q`$ | `au_l_dy` | 0.231 | CALIBRATED, on the change of the non-mining market demand gap; 0.327 ($`t = 1.96`$) conditional on $`b_0`$ |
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
swing itself does not appear in them, and because the hours host’s
equation is linear in logs its inherited momentum cancels in that
difference. The swing can still reach a published response through the
model’s non-linear relations, such as the exact unemployment identity
below, which converts a given proportional change in employment into
percentage points at the baseline’s employment rate; the size of that
second-order effect has not been measured.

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
path $`\bar{x}^{ref}`$ (the smoother itself on history, its no-shock
path on the projection) so that the term is zero on history and on the
baseline. Heads follow a four-quarter average of trend employment, so a
step in the trend labour input reaches them over a year rather than
moving about a third of all heads at once. The short-run elasticity
$`\eta_{\mathrm{nmk}}`$ is the reference’s; the smoothed term carries
the rest of a unit long-run elasticity, so non-market heads end up
moving one for one with non-market output per unit of labour
(single-equation evidence on the heads’ history puts the elasticity near
one at five years). The smoothing $`\rho_{gn}`$ (`au_gn_rho` $`= 0.95`$)
is estimated on a grid by least squares on the heads’ history with the
long-run elasticity imposed. Because the centred term is zero on history
for every candidate, that fit uses the uncentred smoother
$`\bar{x}^{\mathrm{nmk}}_t`$, whose path differs across the grid. The
mining leaf reads mining output and mining investment relative to the
mining capital stock, the agricultural leaf agricultural output. The
shares (`au_share_n_nmk` 0.307, `au_share_n_m` 0.015, `au_share_n_ag`
0.029) are re-computed at each vintage; the short-run output
elasticities (`au_n_q_nmk` 0.2538, `au_n_q_m` 0.2414, `au_n_q_ag` 0.25)
and the mining investment loading (`au_a3_nem` 0.1762) are ported. The
non-market industries are public administration and safety, education
and training, and health care and social assistance (ANZSIC divisions O,
P and Q), private providers included. Their employment therefore follows
non-market output, which follows government demand: a
government-consumption shock hires staff in those industries in the
quarter it lands, not necessarily on public payrolls. That channel
carries a large part of the model’s fiscal unemployment impact and has
no counterpart in the comparator models’ government shocks (disclosure
15).

#### Unemployment.

The unemployment gap is the exact labour-accounting identity
``` math
\begin{equation}
\hat{u}_t = 100\,\Bigl(1-\frac{\bar{u}^{e}_t}{100}\Bigr)\Bigl(1 - \exp\bigl(n^{lev}_t - \phi_{lfp}\,\hat{l}_t\bigr)\Bigr)
  + \varepsilon^{u}_t ,
\qquad u_t = \bar{u}^{e}_t + \hat{u}_t ,
\label{eq:dd_labour_ugap}
\end{equation}
```
which to first order is
$`\hat{u}_t \approx 100\,(1-\bar{u}^{e}_t/100)\,(-n^{lev}_t + \phi_{lfp}\hat{l}_t)`$:
the factor 100 converts a fractional deviation of the unemployment rate
into percentage points, and $`1-\bar{u}^{e}_t/100`$ is the employment
rate at the NAIRU. Treating that rate as one gives FR-BDF’s linear form
$`\hat{u} \approx -n^{lev} + \phi_{lfp}\hat{l}`$, with the gaps
expressed in percentage points. The discouraged-worker term lets part of
a fall in employment leave the labour force rather than enter
unemployment: the participation gap follows
$`\hat{l}_t = \rho_{l}\,\hat{l}_{t-1} + \alpha_{l,u}\,\hat{u}_{t-1}/100 + \varepsilon^{l}_t`$,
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
$`\bar{u}^{e}_t = \bar{u}_t + \tilde{u}^*_t`$ with
$`\tilde{u}^*_t = \rho_{u^*} \tilde{u}^*_{t-1} + \varepsilon^{u^*}_t`$
and `au_rho_ustar` $`= 0.97`$ ported. The exogenous path $`\bar{u}_t`$
(`AU_UBAR`) is the two-sided trend of the unemployment rate on history
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>) and is held at its launch value on
the projection, so the baseline unemployment gap that feeds wages and
the policy rule is measured against the launch-quarter value of that
path throughout. A reported NAIRU adds the deviation to the steady-state
value `au_u_star_ss` $`= 4.5`$ per cent ; no equation reads it. The
trend levels of labour supply that enter $`\bar{n}_t`$ are exogenous
paths of the supply block. The model also carries the reference’s trend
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
\Delta\ln W_t = {} & \lambda_w\,\Delta\ln W_{t-1} + \gamma_w\,\frac{\pi_{t-1}}{100} + (1-\lambda_w-\gamma_w)\,\frac{\pi^{ss}+\pi^{tar}_t}{100} + (1-\lambda_w)\,\Delta\mathit{prod}_t
  - \frac{\kappa_w(1-\beta_w)}{100}\cdot\frac{\hat{u}_{t-1}}{100} \\
& + \kappa_{ms}\Bigl(\Delta\ln I^{B,\mathrm{m}}_t - \frac{g_{km}}{100} - \Delta\tilde{k}^{\mathrm{m}}_t\Bigr) + \varepsilon^{w}_t ,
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
$`\texttt{AU\_PV\_U} = (1-\beta_w)\,\hat{u}_{t-1}/100`$; both bridges
are visible, since the left-hand side is a fraction and the gap is in
percentage points. Here $`\pi_{t-1}`$ stands for
$`100\,\Delta\ln P^{cpi}_{t-1}`$, last quarter’s growth of the CPI index
(`AU_PQ`, ABS 6401). It equals the headline inflation $`\pi`$ of
Sections <a href="#sec:dd_overview" data-reference-type="ref"
data-reference="sec:dd_overview">[sec:dd_overview]</a>
and <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a> up to the index residual
$`\varepsilon^{cpi}`$
(Section <a href="#sec:dd_prices_cpi" data-reference-type="ref"
data-reference="sec:dd_prices_cpi">8.3</a>), which does not move in the
model’s impulse responses and on history absorbs the difference between
the published index and the fixed-weight aggregate. The price weights
$`\lambda_w`$, $`\gamma_w`$ and $`1-\lambda_w-\gamma_w`$ sum to one and
the weight on trend productivity is $`1-\lambda_w`$ (dynamic
homogeneity). The indexation leg is ECB-BASE’s ($`\delta = 0.14`$ on
consumer prices) and FR-BDF 2026’s ($`\beta_1 = 0.25`$ on lagged
consumption-price inflation); the reference, where the CPI weight is
estimated at its zero bound, had none. The real-wage
measure <a href="#eq:dd_labour_rw" data-reference-type="eqref"
data-reference="eq:dd_labour_rw">[eq:dd_labour_rw]</a> is the price
host’s target, trend unit labour cost plus the mean markup $`c_0`$ with
capital deepening $`\kappa^{d}`$ netted
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), less the non-mining value-added
price $`P^{Q,\mathrm{nm}}`$: it is the negative of the markup gap, the
real product wage against trend productivity net of capital deepening,
measured from its mean. It is not an accounting wage share, which would
divide compensation by realised output per person employed in the
measured sector, valued at that sector’s own price; the model’s measure
uses trend productivity and the host price. The wage’s history is
compensation of employees over the number of people it pays (the
national-accounts employee share of employed persons, by sector, from
the Labour Force Survey, which rises from about 0.85 to 0.92 over the
sample); per employed person it would carry a compositional drift of
about $`-0.07`$ as self-employment declined. On the wage over the
value-added price and trend productivity, without the capital-deepening
term, the per-employee measure (the concept of ECB-BASE’s adjusted wage
share) trends far less than the per-person one: $`+4`$ against $`+12`$
percentage points over 1995–2026 on a fitted linear trend, and AR(1)
half-lives of 8 against 26 quarters on the demeaned series. Neither
series rejects a unit root in an augmented Dickey–Fuller test with a
constant, so the half-lives describe persistence in the sample and do
not establish reversion. These series are not the markup gap, net of
capital deepening, on which the unit-root tests of
Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a> are run: they omit capital
deepening and are only demeaned, with no trend. That evidence is mixed.

The wage equation carries no real-wage correction: its error corrections
on the change and on the level of the real wage are removed
(`au_w_rw_gap` $`= 0`$, `au_ecm_pac_w` $`= 0`$). The model has one
Phillips curve, this one, and the other side of the wage–price system is
a markup: the one real-wage relation is enforced once, on the price
side, where the market value-added price error-corrects to a markup over
trend unit labour cost, as in FR-BDF. The data do support a wage-side
correction, and the price-side relation is not cointegrated on
Australian data; the form is imposed and disclosed (disclosure 60). The
mining-investment spill-over reads mining investment growth, net of the
balanced-growth rate $`g_{km}`$, relative to the de-drifted growth of
the mining capital stock $`\Delta\tilde{k}^{\mathrm{m}}_t`$
(`AU_DLN_KM`, Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>), which already excludes
$`g_{km}`$. Trend growth is therefore subtracted once: on the
balanced-growth path the bracket is $`g_{km}/100 - g_{km}/100 - 0 = 0`$,
and the leg adds nothing to steady-state wage growth. The wage-inflation
gap net of trend productivity,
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
$`(1-\beta_w)\hat{u}_{t-1}`$, with the reference’s wage discount
$`\beta_w = 0.98`$, and re-expresses the reference’s slope on that
regressor: the reference’s present value loads the current gap at
0.0633, against 0.02, the weight $`1-\beta_w`$, here, so `au_w_kappa`
$`= 917.03`$ is the reference’s coefficient times $`0.0633/0.02`$. The
direct slope $`\kappa_w(1-\beta_w)/100 \approx 0.183`$ per cent per
quarter of wage growth per percentage point of the unemployment gap
therefore matches the reference’s direct loading of wage growth on the
current unemployment-gap state. It does not reproduce the reference’s
wage path after a shock: the reference’s present value also loads the
other belief states, among them the policy rate, and the current-gap
form drops those loadings. The slope is derived, not fitted. Estimated
in the simulated form, with the other coefficients held, on
1995Q1–2026Q2 excluding 2020Q1–2021Q4, the slope is 0.219 per cent
($`t = 1.956`$), just short of the adoption threshold and 0.32 standard
errors above the derived value; twelve variants of the fit give 0.12 to
0.37 and none rejects it (disclosure 91).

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
at ECB-BASE’s 0.14, which the estimate does not reject. The two
calibrations rest on different grounds. For the lag, the data reject the
reference’s value, so it cannot be carried, and they do not identify a
replacement; the lag therefore takes the value of ECB-BASE, whose wage
equation has this form. For the indexation leg, the estimate rejects
neither 0.14 nor the reference’s zero. The leg was added in ECB-BASE’s
form, and the rule adopted when it was added takes the Australian
estimate if it is positive and significant and ECB-BASE’s value
otherwise, rather than the reference’s zero, which is a corner estimate
at the bound. The choice matters for the speed of pass-through: at 0.14,
14 per cent of the price weight in wage growth is on last quarter’s
consumer-price inflation rather than on the target path, so a
consumer-price shock reaches wage growth directly with a one-quarter
lag; at zero it would reach wages only indirectly. The anchor weight
`au_w_anchor` $`= 0.72`$ and the productivity weight `au_w_prod_sr`
$`= 0.86`$ are derived from them. The reference’s slack coefficient,
289.88, is itself a calibrated, disclosed transform of a slope the
Australian national-accounts wage data do not identify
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
host to its markup target, with no wage-level correction. Holding the
target and the price host’s other drivers fixed, the price speed of 0.05
and its momentum lag of 0.585
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>) make the real-wage gap a
second-order process,
$`\mathit{rw}_t = (1 - 0.05 + 0.585)\,\mathit{rw}_{t-1} - 0.585\,\mathit{rw}_{t-2}`$,
with real roots of about 0.83 and 0.70 (disclosure 31). These are
conditional roots of the price host alone, not roots of the coupled
wage–price system, in which lagged consumer-price inflation feeds back
into wage growth and so into the markup target. The wage equation itself
is a growth equation, and the nominal wage level is not anchored by this
block: it carries a unit root, as the reference’s anchor law does, and
the nominal anchor is the price block’s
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
reference was outside the same band on the other side. One plausible
source of the forward regime’s larger and earlier response is the hours
host’s calibrated speed acting on model-consistent expectations of its
target, but that contribution has not been isolated: the regimes also
differ in the hours host’s expectation and growth-neutrality terms, and
in the market demand paths that reach the hours equation, which need not
match where the GDP troughs do. A government-consumption shock worth 1
per cent of GDP lowers unemployment by about 0.43 percentage points at
the peak in quarter 4 in R0 and the hybrid regime, inside the class band
of $`-0.44`$ to $`-0.19`$ but at its edge; in MCE the peak is $`-0.47`$
in quarter 2, 0.03 percentage points beyond the band. Much of the impact
comes from hiring in the non-market industries, a channel the
comparators’ government shocks lack (disclosure 15).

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
MCE, and the MCE fiscal response just beyond its band, while non-market
hiring gives the fiscal response a channel the comparators lack
(disclosure 15). The no-shock projection carries the launch swing
discussed above (disclosures 6 and 36). In MCE the hand-rolled m=1
recursion differs slightly from Dynare’s native order-$`m`$ form;
disclosure 9 records the size of that difference for the employment
host, and the hours host carries no growth-neutrality term there
(disclosure 100). In the wage block, the slack coefficient is the
reference’s re-expressed on the simulated regressor rather than the
Australian estimate ($`t = 1.956`$, just short of the adoption
threshold), the wage–price form with no wage-side correction is imposed
against the data (disclosure 60), and the nominal wage level is
unanchored, so no level of the nominal wage should be read as returning
to a pre-shock path.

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
indexation leg where the reference had none, at ECB-BASE’s 0.14 because
the Australian estimate falls short of the adoption threshold; it
anchors wages on the inflation-target path; and it replaces the
present-value wage slack with ECB-MC’s current-gap form, re-expressing
the reference’s slope on that regressor. It drops the reference’s
four-margin labour-input accumulation, whose trend paths enter from the
supply block as exogenous levels, and the feedback of the
trend-participation state into supply, which survives only as a
reporting state; the trend-hours deviation feeds only the
hours-per-worker equation. The reference’s own section is reproduced in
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
trend unit labour cost, the form of FR-BDF : its error-correction target
is compensation per employee over trend labour productivity, net of
capital deepening, plus a constant markup. The price level is not
anchored to a path; after a cost shock that reaches wages it drifts, as
it does in FR-BDF, and nominal stability rests on the inflation target,
FR-BDF’s inflation-anchor term and the policy rule. Second, the demand
and trade deflators follow FR-BDF’s templates with coefficients
estimated on Australian data, and the public deflator follows FR-BDF’s
wage cascade with its wage elasticity calibrated to the Australian
non-market wage share, while the VA host’s long-run form is imposed
against the data and its speed is FR-BDF’s, faster than the block’s own
estimate within that form. Both features are disclosed and discussed
below.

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
quarterly chain volumes (ABS 5206) by the proportional first-difference
Denton–Cholette method, with the domestic-final-demand deflator as the
within-year indicator: the ratio of quarterly current-price value added
to the chain volume times the indicator is chosen to change as smoothly
as possible from quarter to quarter, subject to the four quarters of
each financial year summing to the published current-price total. The
market-sector deflator is current-price over chain-volume value added
for GVA less mining, agriculture, the non-market industries and
ownership of dwellings (`data/au_industry_deflators_q.csv`). The last
four quarters, after the last published year, keep an earlier
construction that does not use the domestic-final-demand indicator:
there the market sector is the residual of a total interpolated on the
GDP deflator and extrapolated with the benchmark ratio held until the
annual accounts catch up. Within each year the quarterly path is
therefore set by the indicator rather than observed, so the host’s
momentum lag and short-run coefficients are fitted in part to the
indicator’s persistence; the estimates have not been re-fitted on annual
information or with another indicator, and the launch level depends on
how the last four quarters are extended. Write
$`p_t \equiv \ln P^{Q}_{nm,t}`$ and
$`\pi^{Q}_t \equiv 100\,\Delta p_t`$.

#### The target: a markup over trend unit labour cost.

Let $`\pi^{ss}`$ (`au_piss_au`, $`0.625`$ per cent a quarter, about 2.5
per cent a year) be the inflation target and $`\pi^{tar}_t`$
(`AU_PITAR_DEV`) an exogenous deviation of the target from it, zero in
history. The model carries
``` math
\begin{align}
  c_t &= c_{t-1} + \pi^{Q}_t - \pi^{ss} - \pi^{tar}_t, \label{eq:dd_prices_cyc}\\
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
imposed unit bridge of exactly $`1/100`$ (`au_pq_hat_tw`). The target
less the price, $`o_t - p_t`$, the negative of the markup gap, is the
real-wage measure `AU_RW_L` of
Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>, so one real-wage relation is
enforced once, on the price side, as in FR-BDF; the wage equation
carries no real-wage level correction. In the PAC taxonomy of
Appendix <a href="#app:pac" data-reference-type="ref"
data-reference="app:pac">13</a> the markup target is a trend component
of kind dd and the belief component is of kind dl.

The belief component is the reference’s auxiliary equation for desired
VA-price inflation, carried as an equation:
``` math
\begin{equation}
  h_t = \phi_h\,h_{t-1} + a_{y}\,\hat{y}^{\mathrm{nm}}_{t-1} + a_{i}\,\hat{\imath}_{t-1} + a_{\pi}\,\hat{\pi}_{t-1}
        + a_{u}\,\hat{u}_{t-1}/100 + a_{w}\,\hat{\pi}^{w}_{t-1} + a_{\tau}\,\hat{\tau}^{gst}_{t-1} + \varepsilon^{h}_t,
  \label{eq:dd_prices_hat}
\end{equation}
```
with $`\hat{y}^{\mathrm{nm}}`$ the demand-growth filter `AU_YHAT_NM` of
Section <a href="#sec:dd_overview_gva" data-reference-type="ref"
data-reference="sec:dd_overview_gva">2.3</a>, $`\hat{\imath}`$ the
policy-rate gap, $`\hat{\pi}`$ the headline inflation gap, $`\hat{u}`$
the unemployment gap, $`\hat{\tau}^{gst}`$ the GST-rate gap state and
$`\hat{\pi}^{w}`$ the wage-inflation gap at trend productivity
(`AU_PIW_GAP`),
``` math
\begin{equation}
  \hat{\pi}^{w}_t = 100\left(\Delta\ln W_t - \Delta\,\mathit{prod}_t\right) - \left(\pi^{ss} + \pi^{tar}_t\right) + \varepsilon^{pw}_t,
  \label{eq:dd_prices_piw}
\end{equation}
```
where $`W`$ is the wage
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>), $`\mathit{prod}`$ trend labour
productivity and $`\pi^{ss}+\pi^{tar}_t`$ the inflation-target path, on
history as in simulation. The residual $`\varepsilon^{pw}_t`$
(`res_AU_PIW_GAP`, percentage points) is the gap’s own and is zero on
history; it is not the wage equation’s innovation, which reaches the gap
only through $`\Delta\ln W_t`$, so a wage shock is counted once. The
coefficients are $`\phi_h = 0.334`$, $`a_{w} = 0.4367`$,
$`a_{y} = 0.043`$, $`a_{i} = -0.021`$, $`a_{\pi} = 0.007`$ and
$`a_{u} = -0.021`$ (`au_pq_hat_*`); the GST loading $`a_{\tau}`$ is
imposed at zero, because a value-added price at basic prices carries no
GST. The coefficients keep the unit classes in which the reference
defined them: $`h_t`$, the rate gaps and the wage-inflation gap are in
per cent, while the output gap is a log fraction and the unemployment
gap, in percentage points here, is bridged by $`1/100`$ to the
reference’s fraction. A 1 per cent output gap therefore moves $`h_t`$ by
$`0.00043`$ percentage points and a 1 percentage point unemployment gap
by $`-0.00021`$, against $`0.4367`$ for a 1 percentage point
wage-inflation gap. The wage-inflation gap dominates: firms’ desired
prices respond to cost far more than to slack, and the demand response
of desired prices runs mainly through wages.

#### The adjustment equation.

The host is
``` math
\begin{equation}
\begin{aligned}
  \Delta p_t = {} & \mathcal{PV}^{o}_t + 0.01\,\mathcal{PV}^{h}_t
     + b_0\left(p^{*}_{t-1} - p_{t-1}\right) + b_1\,\Delta p_{t-1} + g_{o}\,\Delta o_{t-1} \\
   & + \gamma_{ulc}\,\hat{\pi}^{w}_t/100 + a_{tar}\,\pi^{tar}_t/100 + \theta_{rer}\,q^{eq}_{t-1} + \beta_{y}\,\hat{y}^{\mathrm{nm},dem}_t
     + \gamma_{uck}\,\Delta\hat{r}^{k}_t + \varepsilon^{pQ}_t ,
\end{aligned}
\label{eq:dd_prices_host}
\end{equation}
```
where $`b_0`$ (`au_ecm_pac_pq`) is the error-correction speed, $`b_1`$
(`au_pq_pac_L1`) the momentum lag, $`g_o`$ the minted growth-neutrality
correction on the trend component ($`0.034`$), and
$`\mathcal{PV}^{o}_t`$ and $`\mathcal{PV}^{h}_t`$ (`pe_pq_o`,
`pe_pq_hat`) the PAC expectations of the two target components. The term
in $`\pi^{tar}_t`$ is FR-BDF’s inflation-anchor term : its coefficient
$`a_{tar}`$ (`au_pq_pitar`, $`0.382`$) is derived, not estimated, as one
less the lag, the growth-neutrality correction and the expectation’s
loadings on target growth and the anchor, so that the host is exactly
homogeneous in a permanent change of the inflation target. In R0 those
terms pass through $`0.618`$ of such a change and $`a_{tar}`$ supplies
the rest. In MCE, where the expectation is the forward recursion, the
lag and the recursion pass through more than the whole change, and the
same derivation gives a negative coefficient. The term secures nominal
homogeneity in the target and nothing more: it is distinct from growth
neutrality in the growth of the markup target, which the minted
correction $`g_o`$ provides in R0, and it does not make the host’s
no-shock path the same in the two regimes. The short-run legs are: unit
labour cost, through the wage-inflation gap of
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
(disclosure 65); the share-weighted non-mining market demand gap
$`\hat{y}^{\mathrm{nm},dem}_t = 0.583\left(\ln Q_{nm,t} - Q^{N}_{nm,t} - q^{adj}_{nm,t}\right)`$
(`AU_YHAT_NM_DEM`), log non-mining market output against its CES
potential $`Q^{N}_{nm}`$ (`AU_QN_NM_L`, in logs), net of an exogenous
adjustment term $`q^{adj}_{nm}`$ (`AU_QADJ_NM`), weighted by the
non-mining share $`0.583`$ — a different object from the gap
$`\hat{y}^{\mathrm{nm}}`$ of the belief
equation <a href="#eq:dd_prices_hat" data-reference-type="eqref"
data-reference="eq:dd_prices_hat">[eq:dd_prices_hat]</a>, which follows
its own autoregressive law; and the change in the business user-cost gap
$`\hat{r}^{k}`$ (`AU_RKB_GAP`, per cent) of
equation <a href="#eq:dd_investment_uc" data-reference-type="eqref"
data-reference="eq:dd_investment_uc">[eq:dd_investment_uc]</a>. That
regressor is the composite user cost, not the real long rate: it blends
the cash-rate and ten-year yield gaps net of the inflation anchor and
adds the relative price of capital goods, the expected capital gain on
them and the company-tax gap, so a change in company tax moves it with
rates unchanged, and the VA price feeds back on its own growth through
the relative price of capital goods.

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
data-reference="app:solution">18</a>); along the solved MCE path of a
monetary shock, on an earlier build that did not yet carry the MCE
growth-neutrality terms, that recursion and Dynare’s native
model-consistent PAC expectation differ in the price host by at most
about $`5\times10^{-5}`$ a quarter (disclosure 9), an on-path diagnostic
rather than a bound on re-solved responses. In regime HY, in which only
financial markets are forward-looking, the price host keeps its
belief-VAR expectation.

#### Provenance.

Table <a href="#tab:dd_prices_host" data-reference-type="ref"
data-reference="tab:dd_prices_host">8</a> lists the host’s coefficients.
The error-correction speed is calibrated at the value of FR-BDF’s 2026
update ; the momentum lag is estimated by non-linear least squares
conditional on the speed and the unit-labour-cost leg, excluding
2020Q1–2021Q4; the unit-labour-cost leg is imposed at zero; the anchor
term is derived as above; the real-exchange-rate leg keeps the
reference’s long-run loading, rescaled by the ratio of the calibrated
speed to the reference’s; the user-cost leg takes its coefficient from
the reference’s long-run user-cost pass-through, divided by 100, the
unit bridge from a per cent rate to a log-fraction price change; and the
belief-equation coefficients are the reference’s auxiliary-equation
values. The user-cost coefficient has a different role here from the one
it had in the reference: it multiplies the *change* in the user-cost
gap, and the target carries no user-cost term, so a permanent step in
the user cost moves the price level on impact and the error correction
then pulls it back; the reference’s long-run pass-through becomes a
short-run effect. The demand leg is calibrated: the Australian estimate
is wrong-signed and not significant, in the reference’s estimation and
in the block’s own fit, so the leg takes FR-BDF’s output-gap coefficient
of $`0.09`$ in its VA-price equation . FR-BDF’s regressor is the
whole-economy output gap. The model applies the coefficient, undivided,
to the share-weighted gap $`\hat{y}^{\mathrm{nm},dem}`$, which is the
non-mining market sector’s contribution to the aggregate gap: after
demand shocks that contribution moves nearly one for one with the
whole-economy gap, while the unweighted sector gap moves about one and a
half times as much. The contribution is therefore the regressor that
matches FR-BDF’s, and the calibration targets the response of prices to
economy-wide slack, not to slack in the price-setting sector alone
(disclosures 3 and 108).

<div id="tab:dd_prices_host">

|  | Model name | Value | Provenance | Native fit (s.e.) |
|:---|:---|---:|:---|:---|
| Speed $`b_0`$ | `au_ecm_pac_pq` | 0.05 | calibrated (FR-BDF) | 0.025 (0.010), rejected |
| Lag $`b_1`$ | `au_pq_pac_L1` | 0.585 | estimated | 0.615 (0.056), not rejected |
| ULC leg $`\gamma_{ulc}`$ | `au_pq_ulc_sr` | 0 | imposed | 0.018 (0.023), not rejected |
| Anchor term $`a_{tar}`$ | `au_pq_pitar` | 0.382 | derived | — |
| User cost $`\gamma_{uck}`$ | `au_pq_uck_sr` | 0.001878 | reference ($`/100`$) | — |
| RER leg $`\theta_{rer}`$ | `au_pq_rer` | 0.0013 | reference, rescaled | — |
| Demand $`\beta_y`$ | `au_pq_ygap_sr` | 0.09 | calibrated (FR-BDF) | wrong-signed, n.s. |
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
(disclosure 60). On the value-added price history the evidence that the
price and trend unit labour cost, net of capital deepening, are
cointegrated is mixed: unit-root tests on the markup gap reject at the
border or not according to the lag length and the sample, and do not
reject with the cointegrating vector estimated freely. The markup swings
over decades with the non-mining labour share, and the single-equation
error-correction speed is small under a trend, a break, the GST, COVID
dummies or a later start. The speed is therefore calibrated at FR-BDF’s
value. Within the imposed specification the block’s native fit is about
half that value and differs from it at the 5 per cent level. That
estimate says how fast the markup gap would close if it were the right
gap; it is not itself evidence of error correction, and the comparison
is conditional on the imposed target and unit vector. With the
cointegration evidence mixed, the calibration follows the peer model;
the consequence is that the speed of the model’s only real-wage level
correction, which also scales the minted expectation loadings and the
derived inflation-anchor coefficient, is set from outside the Australian
data. A sensitivity run at the native speed with those loadings and the
anchor coefficient re-derived has not been made. The wage-side real-wage
correction is dropped, so that the real wage is corrected once, through
prices, as in FR-BDF; its level coefficient in the wage equation is
significant, but that coefficient is conditional on the imposed unit
vector and is not a test of cointegration. With no level correction on
the wage, the wage equation is a growth equation with a unit own root;
the price host’s own roots stay inside the unit circle (disclosure 60).
What ties inflation to the official target is the direct target terms:
the target path the wage and the deflator laws read and the price host’s
inflation-anchor term. The perceived target keeps 30 per cent of a
persistent gap between inflation and the target and acts through beliefs
and real rates. Inflation returned to the target with the policy rule
switched off in the one case tested, a temporary consumption shock in R0
on an earlier version of the model, and the price *level* kept the shift
that shock left (disclosure 17). That is not a result for every shock: a
permanent shift in public or private demand leaves a small standing
inflation gap (disclosure 98), which is distinct from the drift of the
price level.

## The deflator chain

#### The common form.

Most other deflators follow FR-BDF’s template for a demand deflator : a
partial-adjustment law in per cent with an error correction on an
import-content-weighted mix of the market VA price and import or world
prices, of the general form
``` math
\begin{equation}
  \pi^{j}_t = \rho_j\,\pi^{j}_{t-1} + \alpha_j\,\pi^{Q}_t + \beta_j\,\pi^{M}_t + (1-\rho_j-\alpha_j-\beta_j)\,(\pi^{ss}+\pi^{tar}_t)
    + b^{sr}_j\,\Delta x^{j}_t + b^{ec}_j\left(P^{*}_{j,t-1} - \omega_j P^{\star}_{t-1} - P_{j,t-1}\right) + \varepsilon^{j}_t ,
  \label{eq:dd_prices_family}
\end{equation}
```
with a level accumulator net of the anchor and a single anchor-drift
level,
``` math
\begin{align}
  P_{j,t} &= P_{j,t-1} + \pi^{j}_t - \bar{\pi}_t + \pi^{ss} + \pi^{tar}_t, \label{eq:dd_prices_level}\\
  P^{\star}_t &= P^{\star}_{t-1} + \bar{\pi}_t - \pi^{ss} - \pi^{tar}_t . \label{eq:dd_prices_pstar}
\end{align}
```
The intercept weight on the target path makes each law homogeneous: if
every inflation rate equals the target the law reproduces it (for the
consumption deflator, whose energy and food legs read the perceived
anchor, the anchor must equal the target too). The weight reads the
target rather than the perceived anchor $`\bar{\pi}_t`$, because a shock
to the belief has no cost behind it (disclosure 26). $`P^{\star}`$
(`AU_P_STAR_L`) cumulates the drift of the adaptive anchor away from the
target, so $`P_{j} + P^{\star}`$ is the actual level of deflator $`j`$;
this is the convention under which the error-correction terms compare
levels net of the anchor, and $`\omega_j`$ is the share of the target
that is written in actual rather than anchor-net levels. The VA side of
each target reads the cumulated VA price
$`P^{Q}_t = P^{Q}_{t-1} + \pi^{Q}_t`$ (`AU_P_QNM_L`). Nominal
expenditure is valued at the actual deflator level, the anchor-net level
plus the anchor drift, plus a price add-factor $`a_{j,t}`$ that holds
each component at its ABS deflator on history and at its launch value on
the projection (disclosure 28), with a visible bridge, for example
$`M^{N}_t = M_t\exp\left[\left(P_{M,t} + P^{\star}_t + a_{M,t}\right)/100\right]`$
(`AU_EN_M`); likewise for consumption, business, dwelling and public
investment, government consumption and the three export types. Nominal
GDP, the nominal expenditure shares and the trade balance in the
external accounts read these valuations. The logs net of the anchor,
such as $`\ln M_t + P_{M,t}/100`$ (`AU_MN_L`), are reporting series that
no equation reads, and the aggregate export deflator is nominal over
real exports, net of the anchor and the add-factor. The coefficients of
the import, consumption, business-investment, dwelling-investment and
export deflators are estimated in the pilot on the model’s own history
(least squares with Newey–West errors, 1994Q1–2026Q2; the export
deflators’ long-run weights by dynamic least squares), with a constant
that is estimated and kept out of the law because it measures the
relative-price drift of the sample; a leg that is wrong-signed or not
identified is imposed or calibrated and disclosed (disclosure 61).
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
$`0.18`$. These speeds are conditional on the trend specification of the
fit. Their $`t`$-statistics measure adjustment within that specification
and do not establish cointegration: the import-price target gap is not
shown to be stationary under any of the trend forms, and no
cointegrating weight is estimated for the non-energy import target. The
trends stay out of the model’s laws, so the simulations apply speeds
fitted with trends to gaps that carry none; how much the medium-run
pass-through of import prices and the response of the relative price of
capital goods, and with it business investment, depend on that choice
has not been measured. On the projection each of the two deflators
corrects towards its target shifted by the launch gap, so it holds its
launch relative price
(Section <a href="#sec:dd_prices_launch" data-reference-type="ref"
data-reference="sec:dd_prices_launch">8.5</a>; disclosure 90).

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
so that in the long run the import price is a blend, with weights
$`w_{ne}`$ and $`1-w_{ne}`$, of the domestic VA price and the competitor
price in Australian dollars on the same trend basis: since
$`P^{Q}_t - c_t`$ is, up to a constant, the level of the
inflation-target path, the target is
$`w_{ne}P^{Q}_t + (1-w_{ne})\left(pcm^{aud}_t + P^{Q}_t - c_t\right)`$,
the competitor price with the target-path level added back. No target
weight cointegrates on Australian data, so the target keeps the
reference’s weight while the speed and short-run legs are estimated.
Border pass-through is fast: $`0.638`$ of a change in competitors’
Australian-dollar prices reaches non-energy import inflation within the
quarter ($`t = 17.5`$). In simulation the foreign competitor price
cancels from that driver, because the nominal exchange rate absorbs it
(Section <a href="#sec:dd_prices_fx" data-reference-type="ref"
data-reference="sec:dd_prices_fx">8.4</a>): the Australian-dollar
competitor price moves with the total real exchange rate and with the
de-drifted VA price, so the $`0.638`$ is a pass-through from the
Australian-dollar index, not from a foreign price shock, and it gives
domestic VA inflation a second direct route into non-energy import
inflation beside the VA leg. Energy import prices are an identity on the
price of fuel in Australian dollars, with a unit slope imposed: on
history the regression of one on the other gives a slope of $`1.014`$
($`t = 177`$ against zero), close to one but, at that precision,
different from it, and the two series differ by a residual on history:
$`\pi^{M^{e}}_t = \pi^{ss} + \pi^{tar}_t + \Delta p^{fuel,aud}_t`$,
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
error-corrects towards a mix of the market VA price and its world
prices, with long-run weights estimated by dynamic least squares:
$`0.902`$ on the bulk price for resources; $`0.559`$ on farm and
$`0.373`$ on competitors’ prices for farm exports; and $`0.280`$,
$`0.103`$ and $`0.135`$ on competitors’, commodity and farm prices for
non-resource exports, the market VA price taking the rest. The resource
and farm relations pass the Engle–Granger test at the 5 per cent level;
the non-resource relation does not. Its error-correction speed,
$`0.075`$, is the Australian estimate, kept although it is weakly
identified and not significant at the 5 per cent level ($`t = 1.46`$),
which is disclosed; because the Engle–Granger test does not support that
relation, the error correction imposes reversion towards a target the
data do not validate. The world-price drivers convert foreign prices at
the total real exchange rate onto the market VA price level, plus a
launch constant (`au_xd_lvl`), not onto the CPI level, so that a change
of the inflation target, which can move the CPI level against the VA
price at least during the transition, does not reach export prices as a
real gain.

#### Investment and mining deflators.

The business-investment deflator reads VA and import inflation (the
market VA leg FR-BDF’s 2026 update carries) and error-corrects towards a
blend of the VA and import price levels with VA weight $`0.678`$. The
dwelling-investment deflator reads VA inflation, with its import loading
imposed at zero because the estimate is wrong-signed and insignificant,
a VA weight of $`0.9626`$ and its speed calibrated at $`0.07`$. The
target gap trends over the sample, so a fit without a trend reads the
trend as slow adjustment, as above: with no trend the estimate is
$`-0.005`$ ($`t = -0.71`$); with a linear or a kinked trend in the fit
it is $`0.05`$ to $`0.08`$, with $`t`$ between $`1.5`$ and $`1.8`$, not
significant, and the calibrated $`0.07`$ lies within that range. FR-BDF
and ECB-MC carry a time trend in this target; the model carries the same
trend in the law’s residual on history. The histories of the dwelling,
export, business-investment and import deflators are ABS data (the
imports net of fuel, fuel the ABS SITC 3 index); each law carries the
part of its data its estimated form does not explain in a residual on
history that is zero in simulation, and in nominal GDP the expenditure
components are valued at their own ABS deflators through price
add-factors on history that are held at their launch values on the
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
value: the resource export deflator’s long-run weight on the bulk price,
$`0.902`$, times the ratio of commodity-priced mining sales outside the
mining division to mining value added, $`1.428`$, from the ABS
input–output tables for 2021–22. It is the direct sales-price
elasticity: it holds sales volumes, the prices of other output,
intermediate purchases and real value added fixed. The annual industry
accounts do not reject it ($`t = 1.29`$); the unrestricted estimate is
$`1.366`$. That regression is a reduced form, which may also pick up
movements in the margins the accounting calculation holds fixed, and it
does not show that the accounting ratio is stable across commodity-price
regimes. The deflator enters the model through nominal mining value
added and the income it pays. Its history, like the dwelling, non-market
and farm VA prices’, is the industry accounts’ deflator.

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
the non-market price outran the market price, and the law’s residual has
a historical sample average of $`+0.21`$ per cent a quarter (naive
$`t = 2.28`$), so on average over the history the law under-predicts the
public deflator’s growth by that margin (disclosure 89). That is a
sample average, not a measured shortfall in the quarters before the
launch, nor a forecast bias after the launch adjustments; neither of
those has been measured separately. The same object deflates Australian
government spending, whose input–output non-market content is smaller
than one; the difference is disclosed, not split (disclosure 61). Its
history is the non-market value-added deflator of the industry accounts;
in nominal GDP, government consumption and public investment are valued
at their own ABS deflators.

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
| Government | 0 | 0.169 | — | efficient wage 0.831 | — | — |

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

Consumption-deflator inflation $`\pi^{C}`$ (`AU_PI_C`), the inflation of
the household final consumption deflator and a different series from
headline CPI inflation $`\pi`$ below, is written in FR-BDF’s form, with
its level error correction on the input–output sector content of a
dollar of consumption:
``` math
\begin{equation}
\begin{aligned}
  \pi^{C}_t = {} & \rho_c\,\pi^{C}_{t-1} + \alpha_c\,\pi^{Q}_t + \beta_c\,\pi^{M}_t + (1-\rho_c-\alpha_c-\beta_c)(\pi^{ss}+\pi^{tar}_t)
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
pass-through $`a^{lr}_{gst}`$ is imposed at one. That is a pricing
assumption, chosen to match the budget, which books the whole gap on
nominal consumption; the booking does not show how much of a GST change
consumers pay, the 2000Q3 estimate identifies only the short-run term,
and the free long-run point is about $`0.76`$. The GST gap moves only on
its own shock, so no standard response depends on the assumption. The
constant $`\kappa_c`$ (`au_pc_lvl0`) is the consumer-price level gap in
the launch quarter, re-computed from the data each vintage, so the error
correction starts at zero. The energy and food legs make $`\pi^{C}`$ the
household consumption deflator its history already is (the ABS household
final consumption deflator, which contains fuel and food), so
households’ real income, deflated by the consumption deflator, falls
when fuel or food prices rise. The two legs are written against the
perceived anchor $`\bar{\pi}_t`$, while the intercept reads the target
path, so the law reproduces the target only when the perceived anchor
also equals it: with the components’ inflation and the other drivers
held, a 1 percentage point rise in the anchor lowers $`\pi^{C}`$ by the
sum of the two legs, $`0.141`$. Writing the legs on the target path was
tried; it shrinks the market-sector margin left by a shock to the
perceived anchor but enlarges the margin left by a change in the target,
so it was not adopted (disclosure 26). Core inflation in the CPI
aggregate is $`\pi^{C}`$ less these two legs, up to a residual, so the
CPI, which carries its own energy and food components, does not count
them twice. Core keeps the rest of the consumption deflator, however,
including the dwelling content of its error-correction target, because
core is the consumption deflator’s and the history of that deflator
includes housing services; re-fitting core without the dwelling price
would not be a change to one equation. The dwelling VA price therefore
reaches headline CPI by two routes that overlap: through the rent
component’s weight of $`0.065`$ and, once the deflator’s error
correction has closed, through core with a loading of about
$`0.695 \times 0.177 = 0.123`$. The dwelling loading in core stands for
the housing services in the consumption deflator, which the rent
component also covers, so the CPI’s long-run exposure to the dwelling
price, about $`0.19`$, is close to three times the rent weight.

#### Headline.

Headline CPI inflation is a fixed-weight aggregate,
``` math
\begin{equation}
  \pi_t = 0.17\,\pi^{food}_t + 0.07\,\pi^{en}_t + 0.065\,\pi^{rent}_t + 0.695\,\pi^{core}_t ,
  \qquad \pi^{rent}_t = \pi^{ss} + \pi^{tar}_t + \pi^{Q,dw}_t + \varepsilon^{rent}_t ,
  \label{eq:dd_prices_headline}
\end{equation}
```
and the CPI index accumulates it,
$`\Delta\ln P^{cpi}_t = \pi_t/100 + \varepsilon^{cpi}_t`$ (`AU_PQ`, the
ABS 6401 CPI on history). Headline inflation $`\pi`$ (`AU_PI_AU`) and
the index $`P^{cpi}`$ are the consumer prices that wages and households’
liquid assets read: the lagged growth of $`P^{cpi}`$ indexes wages
(Section <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>), in estimation as in simulation,
and its growth erodes households’ net liquid assets
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>), while household real income
is deflated by the consumption deflator. The rent component is the
target path plus the dwelling VA-price gap $`\pi^{Q,dw}`$
(`AU_PI_Q_DW`), which follows the market VA price’s excess inflation
$`\Delta c_t`$ with an estimated persistence of its own deviation,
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
each adjust towards a target level,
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
identically. The US-dollar fuel price $`p^{fuel,usd}`$ is itself a real
price: it follows the real commodity index and does not move with the
foreign price level. A rise in the foreign price level, which the
nominal rate absorbs, therefore leaves the Australian-dollar fuel price,
and with it GDP and consumption, unchanged (disclosure 58); a rise in
the real US-dollar fuel price passes through in full. Because $`c_t`$ is
net of the inflation-target path, $`e_t`$ is a level on de-drifted
prices: under a change of the target it is not the published nominal
rate. A scenario that conditions the exchange rate conditions the real
gap $`s_t`$, and the nominal path follows from it and from domestic and
foreign prices (disclosure 14).

## The anchors at launch

A forecast launched from data inherits whatever distance separates each
price from its error-correction target in the launch quarter. In history
that distance is absorbed by the law’s residual; in the projection the
error correction would close it at the law’s speed and inject a burst of
inflation unrelated to any forecast. The data-launched baseline
therefore re-bases the deflator laws: for the non-fuel import,
business-investment, dwelling-investment, the three export and the food
deflators, the launch-quarter error-correction gap is carried by an
add-factor on the law, so each starts with no pull from history.[^6]
Each add-factor is the law’s speed times its launch-quarter gap, with
the sign reversed, and it is held constant for the whole projection
rather than decaying. That is equivalent to shifting the law’s target by
the launch gap for good: each deflator then adjusts towards its launch
relative price, and the historical benchmark does not reassert itself.
The offset is set from the gap in the data, whatever trend produced it;
the trends fitted for the business-investment and import deflators do
not enter it. These behavioural offsets are distinct from the price
add-factors that value nominal expenditure at the ABS deflators
(Section <a href="#sec:dd_prices_deflators" data-reference-type="ref"
data-reference="sec:dd_prices_deflators">8.2</a>). The energy component
of the CPI is not re-based, because its launch quarter carries a
fuel-price spike that the error correction should revert. The same logic
explains why the CPI error correction carries the launch constant
$`\kappa_c`$. The markup target of the VA host is not re-based at
launch, and no add-factor on the host offsets its launch gap: the
distance between the VA price and its full target, including the belief
component, is closed at the host’s speed from the first projection
quarter. How much that adds to near-term inflation in the no-shock
forecast has not been measured; impulse responses do not depend on it.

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
the band’s upper edge of $`0.10`$. The shock is not an export-price
shock alone: the US-dollar oil price follows the commodity index one for
one and the US-dollar fuel price with an elasticity of $`0.9253`$
(`au_beta_fp`), so the shock also raises energy import prices, and
through them the CPI. On the version whose responses are reported, that
fuel channel carries the whole positive impact on CPI inflation: with
fuel decoupled from the commodity step the impact is negative, the
year-ended paths barely differ after the first year in R0, and in MCE
the channel decides the sign of the cell. Whether a permanent step in
the bulk-commodity trend should move fuel prices at all, or fuel should
follow its own oil process, is an open design choice; the comparator
shocks do not say whether they carry such a channel.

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
over trend unit labour cost is imposed although the evidence that the
Australian price and trend unit labour cost are cointegrated is mixed,
and its speed is FR-BDF’s, which the block’s native fit, within the
imposed specification, rejects (disclosure 60). The price level is not
anchored: after a cost shock it drifts, as in FR-BDF and EMMA, and the
model is not used for questions about price-level drift after a cost
shock (disclosure 17). The inflation-anchor term is derived so that the
host is exactly homogeneous in a permanent change of the inflation
target. Second, the demand leg is calibrated, as above (disclosure 3).
Third, the government deflator’s productivity offset is imposed against
a significant drift in its history (disclosure 89). Fourth, the
exchange-rate leg of a scenario conditions the real gap, and the nominal
rate follows from it and from prices (disclosure 14). Fifth, on the
nominal layer, a VA-price rise passes about $`0.27`$ of itself to the
GDP deflator on impact and $`0.41`$ later in the response (disclosure
26). The market-sector margin, residual nominal non-mining market value
added against the sector’s output valued at the host price, is a
separate object, measured apart from those two figures and not their
complement. Because the host anchors a behavioural markup and not the
implicit deflator of residual market value added, adjustment towards the
markup target does not by itself close the accounting labour share or
market gross operating surplus. Sixth, the projection carries none of
the relative-price trends the history shows: the deflator trends of the
fits stay out of the laws (disclosure 90), and the dwelling and public
deflators’ history residuals are not projected. Although every deflator
grows at the target rate in the long run, the known-limitations note
keeps nominal, fiscal-sustainability and deflator paths beyond about ten
years among the uses the model is not fit for (disclosure 5). In the
first run of the recursive forecast evaluation, on an earlier version of
the model, the price block’s re-estimation failed at every post-pandemic
origin; after the price host’s and the wage equation’s lags were
estimated with one dummy per pandemic quarter, the re-run covers 42 of
the 43 headline origins; it fails only at the origins from 2019Q2 to
2021Q4, of which 2021Q4 alone is a headline origin
(Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a>).

## Relation to the feature reference

The archived levels model
(Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>) hosted the same non-mining VA
price on a substitute series, with a PAC error correction of its
de-drifted price level towards a belief target for VA-price inflation,
the CES cost-push legs on unit labour cost and the user cost, a
real-exchange-rate error correction and a direct output-gap leg; its
deflators, CPI composition and exchange-rate level are the laws this
block started from. The dd block keeps the reference’s auxiliary belief
equation, without its GST loading, as the stationary component of a
composite target, and the long-run loadings of its real-exchange-rate
and user-cost legs. It replaces the reference’s error correction towards
a price-level path by FR-BDF’s markup over trend unit labour cost, net
of capital deepening, with FR-BDF’s speed and inflation-anchor term and
no short-run unit-labour-cost leg; it reads the real exchange rate as a
gap from its moving equilibrium; and it replaces the reference’s
wrong-signed output-gap leg by FR-BDF’s calibrated value. The dd block’s
user-cost regressor is the composite user-cost gap of
Section <a href="#sec:dd_investment_uc" data-reference-type="ref"
data-reference="sec:dd_investment_uc">6.2</a>, which keeps the
reference’s relative-price, capital-gain and company-tax terms in gap
form; what it omits is the reference’s leverage-driven chain of
corporate spreads. The deflator chain keeps the reference’s template and
the CPI weights, but its coefficients are re-estimated on Australian
data in FR-BDF’s form: the consumption deflator error-corrects on the
input–output content of consumption, energy import prices are an
identity on the fuel price, exports have three deflators by type, the
mining VA deflator’s commodity elasticity is its accounting value, the
government deflator reads the efficient wage with the Australian
non-market wage share as its elasticity, the dwelling VA price follows
the market VA price, the oil-into-food leg is removed, imported fuel and
oil are converted at the real exchange rate, and the reference’s
purchasing-power-parity correction of the nominal rate is gone.

# Trade and the Open Economy

Australia is a small open economy whose exports are dominated by
resources sold at world prices and whose exchange rate moves with those
prices. The open-economy side of AUSPAC has five parts: three export
equations, for resource, non-resource and farm exports; an import
equation on an import-content-weighted demand index; a law for the real
exchange rate that adjusts partially towards the discounted sum of
expected real interest-rate differentials (FR-BDF’s
uncovered-interest-parity benchmark, summed with a discount as in ),
around an equilibrium real rate set by the commodity-price trend and by
world demand relative to home supply; a net-foreign-asset (NFA) stock
that accumulates the nominal trade balance less the income paid abroad;
and a trend–cycle model of world commodity prices. No trade equation is
a PAC host. All are growth-form error-correction models (ECMs) without a
forward expectation term, as in the feature reference, so in every
regime they respond to the paths of their drivers alone. The exchange
rate is where expectations enter the block, through the present value of
expected real interest differentials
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
resource exports to mining output, farm exports to farm output and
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
is frozen on the projection. The export share and the competitiveness
measure both behave as integrated series, so these $`t`$-statistics are
not a test of the long-run relation: the elasticity rests on the target
residual being stationary. A residual-based test supports that at the
five per cent level when the pandemic quarters are left out and is
borderline when they are included, and the estimated elasticity moves
with the treatment of those quarters. The non-resource exports gap is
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
$`1-w^{res}_x`$ to act on the non-resource slice. Both legs are zero,
and neither keeps the reference’s value. The foreign-cycle leg `au_x_us`
(the reference’s $`0.022`$) is imposed at zero under a rule specific to
this equation, which ships the Australian estimate if $`|t| \ge 2`$ and
zero otherwise, in place of the general fallback to the ported value;
the estimate is not significant ($`t = 1.86`$). The short-run
exchange-rate leg `au_x_fx` (the reference’s $`0.10`$) is set to zero
because the target already carries the real exchange rate, and a level
term in the growth equation would add a second long-run exchange-rate
effect. The exchange rate therefore reaches non-resource exports through
the target alone, through its level and, at the coefficient
$`\beta^{x}_{\Delta}`$ below, through its change in the same quarter.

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
displacing market output. Two deductions are separate: shipments’ farm
content reduces the stock’s net additions, and the run-down removes that
share of the lagged stock each quarter whatever is shipped.

#### Resource exports.

Resource shipments error-correct to a target set by mining output. The
target is an input–output identity, not a behavioural loading:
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
is `au_ecm_xres` $`= 0.7222`$ ($`t = 7.76`$). Because the target is
built from the same quarter’s measured mining output and domestic use,
these coefficients measure how shipments move with measured production
within and across quarters; they do not separate a response to an
exogenous change in capacity from shocks common to production and
shipments, and the simulated timing of resource exports rests on them.

The identity holds exactly in the target, in mining value-added units
after the scaling ratio $`\xi^{\mathrm{m}}_t`$: at given mining output a
rise in the mining content of domestic use lowers the target one for
one, and a permanent rise in mining output not taken up by other uses
raises it in full. Realised shipments approach the target at the two
estimated speeds. The difference is the mining buffer,
$`\mathit{BUF}^{\mathrm{m}}_t = \xi^{\mathrm{m}}_t\, mn_{xres}\,(X^{r*}_t - X^{r}_t)`$
(`AU_BUF_M`), the mining output not taken up by final demand or exports,
which uses the same contents and ratio as the target, is booked as
inventory investment and vanishes in the long run as $`x^r_t`$ reaches
its target.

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
zero in projection. Because resource exports follow mining output rather
than world demand, the model’s world-demand multiplier is well below the
class’s
(Section <a href="#sec:dd_trade_responses" data-reference-type="ref"
data-reference="sec:dd_trade_responses">9.6</a>). This departure from
ECB-MC’s export equation, which reads world demand one for one with no
domestic-supply term , is disclosed (disclosure 12).

## Imports

The imports block (seven equations) carries the reference’s growth-form
ECM on an import-content-weighted demand index. The index is
``` math
\begin{equation}
iad_t = \sum_{k} w^{iad}_{k}\,\ln Z^{k}_t + \varepsilon^{iad}_t,
\qquad k \in \{c,\ ib^{nm+ag},\ ib^{\mathrm{m}},\ ih,\ g,\ x^{r},\ x^{nr},\ x^{ag},\ ig\},
\label{eq:dd_trade_iad}
\end{equation}
```
(`AU_IAD_L`). Each weight is a component’s import content times its
expenditure share, normalised so that the weights sum to one: each is
the component’s share of the imports embodied in final demand. They are
household consumption $`0.5146`$, non-mining business investment
$`0.1400`$, mining investment $`0.0372`$, dwelling investment
$`0.0475`$, government consumption $`0.0833`$, exports $`0.1316`$ and
public investment $`0.0457`$ (`w_iad_*`). The non-mining investment term
$`ib^{nm+ag}`$ is the log of the sum of non-farm non-mining business
investment (`AU_IB_NM`) and farm investment (`AU_IB_AG`, scaled as in
total business investment), so the one weight covers both. The export
weight is split across resource, non-resource and farm exports in
proportion to each leg’s value share times its import content, giving
$`0.0429`$, $`0.0825`$ and $`0.0062`$. Relative to the average export, a
dollar of resource exports carries 0.63 times the import content, a
dollar of farm exports 1.17 times and a dollar of other non-resource
exports 1.41 times (disclosure 54). The target and the equation are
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
100; $`\hat{y}^{nm,dem}_t`$ (`AU_YHAT_NM_DEM`) is the non-mining market
demand gap; $`g_m`$ (`au_g_m` $`= 0.5537`$ per cent a quarter, with the
$`/100`$ written out) is the common balanced-growth rate, the same drift
as exports’; and $`g^{iad}_t`$ (`AU_G_IAD`, exogenous) is the index’s
benchmark growth, a fraction a quarter, so it needs no bridge. Demand
growth therefore passes into imports one for one in the short run,
measured as a deviation from that benchmark. On history $`g^{iad}_t`$ is
a constant, $`0.0075`$ a quarter, not the index’s realised growth, so
the demand term enters the fit. On the projection, and after any shock,
it is set to the balanced-growth rate, $`g^{iad}_t = g_m/100`$; if
imports and the index then grow at that common rate, import growth
equals the drift and the momentum and demand terms are zero, so the
error-correction term, and with it the target gap, is zero with no
residual offset.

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
market demand gap. The speed `au_ecm_pac_m` $`= 0.1515`$ and the lag
`au_m_pac_L1` $`= 0.1455`$ are estimated jointly by OLS in the
equation’s form over 1995Q1–2026Q2 ($`T = 124`$) and adopted under the
project’s rule ($`|t| \ge 1.96`$ against zero): the speed at
$`t = 3.59`$ (s.e. $`0.042`$) and the lag at $`t = 2.21`$. The speed
differs from the reference’s $`0.048`$ at the five per cent level
($`t = 2.45`$ against it); the lag cannot be distinguished from the
reference’s $`0.0804`$ ($`t = 0.99`$). The target constant is estimated
by OLS as a normalisation. These adoptions are conditional. The
$`t`$-tests against zero take the target gap to be stationary: on the
full sample a unit root in the gap is not rejected, because of the years
after 2021, while on the sample to 2019 it is rejected. The lag’s
adoption also rests on the equation having no intercept; with one, which
is significant because history’s mean import growth exceeds the drift,
the lag falls below the adoption threshold. The pandemic quarters do not
decide either coefficient: leaving out or dummying 2020–21 leaves both
adopted. Whether to estimate the equation on the sample to 2019, or to
add an intercept or share term to the target, is an open choice. A
sample ending in 2019 would roughly double the speed and deepen the fall
in GDP after an exchange-rate appreciation. Two simplifications are
disclosed: the energy import *volume* is folded into one aggregate
series, though energy and non-energy import *prices* are separate and
combine at the ABS import shares
(Section <a href="#sec:dd_prices" data-reference-type="ref"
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
it. In the current account it is replaced by the nominal trade balance,
$`tbn_t = 100\,(s^x_t - s^m_t)`$ (`AU_TBN_GDP`), measured against a
reference path $`tbn^{ref}_t`$ (`X_AU_TBNREF`) that equals the
difference $`tbn_t - tb_t`$ on history and on the no-shock path, so that
the bracket below is zero there:
``` math
\begin{equation}
tb^{e}_t = tb_t + \bigl(tbn_t - tb_t - tbn^{ref}_t\bigr),
\label{eq:dd_trade_tbeff}
\end{equation}
```
(`AU_TB_EFF`). With the reference path fixed, $`tb_t`$ cancels and
$`tb^{e}_t = tbn_t - tbn^{ref}_t`$: on history the flow equals the
reported gap, and after a shock it moves with the nominal trade balance,
so that a consumption boom that lowers the nominal trade balance lowers
net foreign assets. The primary-income outflow gap (`AU_INC_OUT_GAP`) is
the income of the foreign owners of mining plus net interest on the
stock:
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
capital pay (disclosure 78). The reference path $`o^{ref}_t`$
(`X_AU_OWNREF`) equals the difference $`o^{n}_t - o_t`$ on history and
on the no-shock path, so the bracket is zero there; with it fixed,
$`o_t`$ cancels and the outflow follows the owners’ income as the
nominal sector accounts measure it, $`o^{n}_t - o^{ref}_t`$, less the
net interest term. The commodity-price form $`o_t`$ is the reported
proxy and what the outflow equals on history. The current-account gap is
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
With the reference paths fixed, the commodity-price terms of $`tb_t`$
and $`o_t`$ cancel from the flows the stock accumulates, which are the
nominal trade balance and the foreign owners’ share of mining income as
the nominal sector accounts measure it; the anchor carries no commodity
leg. The direct accounting effect of a rise in the Australian-dollar
commodity price is therefore the rise in nominal export receipts less
the owners’ share of the higher mining surplus, which is a separate
income debit that does not reduce recorded exports: residents keep only
their own share of the windfall (disclosure 63). The simulated path of
the stock after a commodity shock also carries the appreciation’s effect
on volumes and valuation, the import response and the household
response, and it is not decomposed into those parts here. The dilution
`au_theta_nfa` $`= 0.0118`$ a quarter is the accounting dilution of a
ratio to nominal GDP. The other coefficients are ported from the
reference: `au_chi_nfa_i` $`= 0.5`$, `au_phi_fo` $`= 0.7`$ (the
foreign-owned share of mining), `au_wqn_m` $`= 0.118`$, `au_nfa_reval`
$`= 0.45`$, $`i_{ss} = 1.0491`$ and $`tp_{ss} = 0.3`$ per cent a
quarter. The company-tax and royalty rates $`\chi_{cit} = 0.1208`$ and
$`\chi_{roy} = 0.0988`$ in
equation <a href="#eq:dd_trade_inc" data-reference-type="eqref"
data-reference="eq:dd_trade_inc">[eq:dd_trade_inc]</a>
(`au_chi_cit_gos`, `au_chi_roy_vn`) are the fiscal block’s
resource-revenue rates, the same ones that put the public share of a
commodity gain into government revenue. A gross-national-income gap
(`AU_GNI_GAP`) is reported alongside.

The external accounts are linearised around the sample mean of the
stock, and two level effects are left out. The dilution is fixed at the
balanced-path growth of nominal GDP, so a change in nominal growth does
not change the dilution of the inherited position; diluting at actual
nominal growth makes the no-shock ratio drift without bound. Net income
accrues on the stock’s deviation at a fixed
$`\chi_{nfa}(i_{ss}+tp_{ss})/100`$, about 0.67 per cent a quarter, so a
change in interest rates does not change the return on the inherited
position, which is large and negative. Nominal GDP still moves the flow
ratios, and the stock revalues with the exchange rate. The omitted
effects bear on the size of the stock’s response to monetary and
inflation shocks; the rest of the model reads the stock only through the
consumption target’s net-worth term.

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
well below their no-shock path and are still falling at quarter 400,
because the equilibrium real exchange rate is calibrated on internal
balance and external balance is the residual
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). After several temporary
shocks the stock is still moving at 50 years (Q200) in R0: $`+0.95`$ per
cent of quarterly GDP after the government-spending shock, $`-2.39`$
after the inflation-target shock and $`+0.78`$ after the term-premium
shock, on an earlier version of the model (disclosure 98). At 100 years
(Q400) these rows are still outside their tolerance of 0.05, though
converging, and they are not read beyond that horizon.
Fiscal-sustainability and NFA paths beyond about ten years are listed as
not fit for use (`KNOWN_LIMITATIONS`).

## The exchange rate

#### The real gap.

The real exchange rate takes FR-BDF’s uncovered-interest-parity
benchmark , in which its level is set by the sum of expected real
interest-rate differentials, which FR-BDF leaves undiscounted; AUSPAC
discounts the sum, as in . We write that relation as a partial
adjustment, the form of the Reserve Bank’s error-correction model of the
real rate (Hambur et al., RBA RDP 2015-12; Chapman et al., RBA Bulletin,
December 2018), together with a short-run commodity-cycle leg and a
persistent premium. The total real rate is
$`q_t = \hat{s}_t + \bar{s}_t`$; the law is written for the gap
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
`au_fr_rho` $`= 0.775`$ is the feature reference’s value, carried over
and held as a calibration rather than estimated for this law. Free fits
of the persistence on the real trade-weighted index are slower, from
0.87 on the gap from the equilibrium below to about 0.98, close to a
random walk, on the index with no commodity trend removed. Holding the
reference value keeps the real rate clearly mean-reverting; the
consequence is that the gap adjusts faster than the Australian data
suggest. The belief partner below carries the same value, 0.775, as a
separate coefficient of the belief VAR; it is not evidence for the live
law’s persistence. A higher expected domestic real rate appreciates the
currency, and so does a commodity price above its trend. The
commodity-cycle loading `au_s_tot` $`= 3`$ is the reference’s
coefficient carried through the unit bridges between the fraction-class
commodity gap and the per-cent-class exchange-rate gap: a 10 per cent
cyclical commodity gap appreciates the real rate 0.3 per cent in the
quarter. On history the commodity price and its trend are the same
series, so the leg is zero there and moves only in scenarios: a 10 per
cent rise held for eight quarters appreciates the real rate 0.28 per
cent at Q1 and 1.28 per cent at Q9 in R0 (disclosure 104). For the same
reason every historical commodity move is a trend move, priced through
both commodity parts of the equilibrium rate below; the trend–cycle
split exists only in simulation. The equilibrium loadings were not
fitted to that history, but the levels regression cited in their support
may mix cyclical with persistent co-movement, in a direction that is not
established. The premium’s persistence `au_sp_rho` $`= 0.3544`$
(s.e. $`0.082`$) is estimated by OLS on the law’s history residual, with
the history of the equilibrium rate built from the same two-part law as
the projection (disclosures 95 and 108). That history identifies the
premium’s persistence only, conditional on the gap’s imposed persistence
and on the imposed loadings: the reference flow makes the interest leg
zero on history, and the commodity-cycle leg is zero there. The data do
not support the interest leg: a level-form regression on history rejects
its imposed unit loading at the five per cent level. The loading is
FR-BDF’s theory target and is kept as one. The law has no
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
less the US rate’s gap and the sum’s reference path. The literals are
computed once, by a generator outside Dynare’s PAC machinery, from the
belief VAR’s laws at the discount 0.92; they are not re-derived when the
model is built, but the build checks that the belief laws they were
computed on are unchanged and stops if one has changed, so a change in a
belief law forces the loadings to be recomputed. Four states enter as
their live values: the policy-rate gap, with a loading of 6.24, so R0’s
exchange rate responds to the path the policy rule actually takes, the
US inflation gap, import-price inflation and the cyclical growth of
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
data-reference="sec:dd_fiscal_monetary_tenyear">10.3.1</a>). The partner
carries the same persistence, 0.775, but not the premium, so it does not
reproduce the hump in the live response to an exchange-rate shock; it
enters those present values with small loadings, and the regime
comparisons do not isolate its effect. Beliefs are partnered on the
policy rate and the exchange rate only (disclosure 8).

#### The equilibrium rate.

The equilibrium real exchange rate $`\bar{s}_t`$ (`AU_S_BAR`) is the
commodity-price trend, in two parts, plus a trade term, world demand
relative to home supply:
``` math
\begin{align}
\bar{s}_t &= -100\,\theta_{rer,com}\bigl(\bar{p}^{com}_t - \bar p^{com}_{norm}\bigr) - 100\,\theta_{pc}\, pc_t
  - 100\,\theta_{feer}\, feer_t,
\label{eq:dd_trade_sbar}\\
pc_t &= \rho_{pc}\, pc_{t-1} + (1-\rho_{pc})\, cd^{com}_t, \qquad cd^{com}_t = cd^{com}_{t-1} + \Delta\bar{p}^{com}_t + \varepsilon^{cd}_t,
\label{eq:dd_trade_pcib}\\
feer_t &= \rho_{wd}\, feer_{t-1} + (1-\rho_{wd})\Bigl[\bigl(wdr^{dd}_t - \bar{wdr}^{dd}_t\bigr)
  - \bigl(\ell^{e}_t - q^{\mathrm{m},tr}_t - \bar{\ell}^{e}_t\bigr) - (1-\omega_{qm})\bigl(q^{\mathrm{m},tr}_t - q^{\mathrm{m},ref}_t\bigr)\Bigr].
\label{eq:dd_trade_feer}
\end{align}
```
The first part, $`\theta_{rer,com}`$ (`au_theta_rer_com` $`= 0.214`$,
ported) on the log commodity trend less its sample mean
$`\bar p^{com}_{norm}`$ (`au_pcom_norm`), moves at once. The second,
$`pc_t`$ (`AU_PCIB_L`), smooths $`cd^{com}_t`$ (`AU_PCDV_L`), the
cumulated displacement of the commodity trend, at `au_pcib_rho`
$`= 0.944`$, a three-year half-life, with loading `au_pcib_theta`
$`= 0.1856`$. The displacement is a level, not a quarterly growth rate:
on history it is the log commodity trend less its sample mean and a
centring constant, and in projection it moves one for one with the
trend, so a permanent step in the trend passes through the smooth in
full and adds the whole loading to the long-run elasticity. The history
of the equilibrium rate is built with the same two-part law as the
projection, so a commodity move before the launch and one after it are
priced alike (disclosure 108). Both parameters of the slower part are
calibrated: the speed because the forward-solution checks fail at a
seven-year half-life, the loading at the value that returns R0’s
unemployment gap to zero in the long run after a permanent commodity
rise. The long-run commodity elasticity of the real rate is therefore
about 0.40, close to a levels regression of the real trade-weighted
index on the real US-dollar commodity price, and below the Reserve
Bank’s published estimates of 0.60 to 0.98, which use the terms of trade
as the regressor (disclosure 92). The policy rule is proportional and
the neutral rate is not modelled, so this calibration makes the
equilibrium real rate the model’s long-run clearing device for
non-mining demand after a terms-of-trade shift.

The trade term $`feer_t`$ (`AU_FEER_L`) is a fundamental-equilibrium
(FEER) leg. It reads world demand de-drifted by world trend growth,
$`wdr^{dd}_t`$ (`AU_WDR_DD`), relative to domestic effective labour net
of the exogenous mining-output trend,
$`\ell^{e}_t - q^{\mathrm{m},tr}_t`$ (`AU_ELS_L`, `AU_QM_TREND`); their
references $`\bar{wdr}^{dd}_t`$ (`AU_WDR_DD_BAR`) and
$`\bar{\ell}^{e}_t`$ (`AU_ELSQ_BAR`), exogenous, equal them on history
and are held at their launch values on the projection, so the leg is
zero on history and on the no-shock path. The coefficient
`au_theta_feer` $`= 0.5895`$ is calibrated. It is the real appreciation
that leaves net exports unchanged, at fixed absorption, after a one per
cent rise in world demand, computed with the feature reference’s trade
elasticities:
``` math
\begin{equation}
\theta_{feer} = \frac{w_x\, x^{wd}}{w_x\,\gamma_x - w_m\bigl[w^{ne}_m\gamma^{ne}_m(1-\beta^{ne}_0) + w^{e}_m\gamma^{e}_m\beta^{e}_0\bigr]},
\qquad x^{wd} = \bigl(1 - w^{res}_x - w^{ag}_x\bigr)\beta_x + w^{ag}_x ,
\label{eq:dd_trade_feer_theta}
\end{equation}
```
with the reference’s export and import shares $`w_x = 0.25`$ and
$`w_m = 0.23`$, resource and farm shares of exports $`0.5158`$ and
$`0.10`$, a unit world-demand elasticity $`\beta_x = 1`$ on non-resource
non-farm exports, farm exports credited at the same weight and resource
exports not at all, so $`x^{wd} = 0.4842`$, an export price elasticity
$`\gamma_x = 0.3928`$, import price elasticities
$`\gamma^{ne}_m = -0.8615`$ and $`\gamma^{e}_m = -0.19`$ at weights
$`0.95`$ and $`0.05`$, and long-run pass-throughs
$`1-\beta^{ne}_0 = 0.56`$ and $`\beta^{e}_0 = 0.8`$ of the
Australian-dollar competitor and fuel prices into the relative import
prices. The Marshall–Lerner condition is that the denominator be
positive, so that a depreciation improves net exports. The coefficient
gives a 0.59 per cent appreciation per one per cent of world demand, and
it leaves out the income channel through absorption. The model’s own
trade elasticities differ (the non-resource export elasticity and farm
share of
Section <a href="#sec:dd_trade_exports" data-reference-type="ref"
data-reference="sec:dd_trade_exports">9.1</a>, the import loadings of
Section <a href="#sec:dd_trade_imports" data-reference-type="ref"
data-reference="sec:dd_trade_imports">9.2</a>), and the same formula on
them gives $`0.6748`$; that value shrinks the long-run external
residuals but worsens the long-run response of the real wage to supply
shocks, and the reference value is kept. The smoothing `au_rho_wdrcap`
$`= 0.9`$ is ported. Because the leg reads relative supply, a global
productivity rise leaves the real rate unchanged and a home-only one
depreciates it (disclosure 62).

The last term reads the exogenous trend of mining output,
$`q^{\mathrm{m},tr}_t`$ (`AU_QM_TREND`), against its reference. The
relative-supply leg already subtracts that trend from effective labour,
so net of both a higher trend raises the trade term at a weight of
$`\omega_{qm}`$ (`au_feer_qm` $`= 0.186`$) and appreciates the
equilibrium rate, by about 0.11 per cent per one per cent of the trend.
The weight is below one because mining output is not the whole economy’s
supply. It was calibrated as the value at which long-run net foreign
assets did not move after such a step, and it is not re-set as the rest
of the model changes, so the stock need not stay unmoved after the step
(disclosures 85 and 108). The term is zero on every standard shock.
Capacity built by mining investment raises mining output but not this
trend, so it does not enter the equilibrium rate.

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
price, so that
$`100\,\Delta rer^{pq}_t = \Delta q_t + \varepsilon^{e}_t`$. In
simulation the residual is zero unless a scenario sets it, so the
price-deflated real rate and the real rate of the exchange-rate law are
one object, up to a launch constant, and $`\bar{s}_t`$ is the level
towards which it converges. On history the residual carries the
difference between the measured nominal index and the measured real
index; it is non-zero in almost every quarter, and the two real measures
drift apart by its cumulated sum, about 11 percentage points over
1993–2026, so on history they are not one object. The nominal rate
carries no separate purchasing-power-parity correction (disclosure 51).
Two consequences are disclosed. First, a scenario that conditions the
exchange rate conditions the real gap state $`\hat{s}_t`$, and with it
the price-deflated real rate; the nominal path follows from domestic and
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
(equations <a href="#eq:dd_trade_sgap" data-reference-type="eqref"
data-reference="eq:dd_trade_sgap">[eq:dd_trade_sgap]</a>
and <a href="#eq:dd_trade_sbar" data-reference-type="eqref"
data-reference="eq:dd_trade_sbar">[eq:dd_trade_sbar]</a>). The level
drives mining investment’s cash-flow target, whose expectation reads the
equilibrium rate’s parts
(Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>). The level also sets the
mining value-added price and the export deflators
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), and through them nominal mining
value added, whose surplus pays the foreign owners
(equation <a href="#eq:dd_trade_inc" data-reference-type="eqref"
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
part then adds nearly as much again over the following years. With the
real-rate gap and the trade term held fixed, the two commodity parts
imply a long-run appreciation of $`(0.214 + 0.1856)\times 10`$, about
4.0 per cent. In R0 the simulated rate is about 4.0 per cent stronger at
both Q200 and Q400, so it has settled at that calculation and the gap
and the trade term net to about zero in the long run; R0’s largest
appreciation, also about 4.0 per cent, comes at Q126. In MCE and HY the
4.07 and 4.01 per cent of
Table <a href="#tab:dd_trade_responses" data-reference-type="ref"
data-reference="tab:dd_trade_responses">11</a> are peaks within the
forward window, at Q81 and Q145, and their later path is not reported.
Mining capacity built by the investment that follows the shock does not
offset the appreciation directly, because the equilibrium rate does not
read it (Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). The impact sits at the lower
edge of the 0.22–0.27 range that reduced-form regressions of the index
on commodity prices give on Australian data for the trade-weighted
index; that range is for the nominal index, and the model’s nominal and
real impacts differ by the quarter’s relative inflation. The long-run
appreciation lies well outside the class band of 1.0 to 1.5 per cent, by
about 2.5 percentage points beyond its far edge, and beyond the
reference’s own long-run response of about 2.1 per cent. It is the size
that the internal-balance calibration of the slower part requires. Two
outside comparisons bear on it, and neither validates it independently
of that calibration. It is close to a levels regression of the real
trade-weighted index on the real US-dollar commodity price, whose
residual passes a cointegration test at the five per cent level but
whose error-correction form shows no significant adjustment towards the
long-run relation. It sits below the Reserve Bank’s published long-run
elasticities, which use the terms of trade, a different regressor. We
therefore disclose it rather than tune it back into the band.[^7]

## Key responses

Table <a href="#tab:dd_trade_responses" data-reference-type="ref"
data-reference="tab:dd_trade_responses">11</a> reports the three
open-economy shocks of the class table. Responses are peaks, or troughs,
in per cent deviation from the no-shock path, except that an R0 cell
dated Q200 is the level at the R0 horizon rather than R0’s own extremum,
and MCE and HY are reported as differences from their own no-shock
paths. The class bands are comparisons, not requirements, and several
are measured at shorter horizons or on temporary shocks.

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
column. Q200 is the R0 horizon, and an R0 cell dated Q200 is the level
there, not a peak; Q160 in MCE and HY is the forward window’s boundary.
A negative real exchange rate is an appreciation.

*Exchange-rate appreciation.* The class table sets the shock to a 10 per
cent appreciation on impact; the premium’s persistence deepens it to
about 12.3 per cent in the second quarter in every regime. Exports fall
about 1.1 per cent, outside the class band and about 1.1 percentage
points short of its near edge, because only non-resource exports respond
to the exchange rate directly, through the competitiveness term of their
target at the estimated elasticity and speed; farm exports follow farm
output, and resource exports follow mining output, so the appreciation
reaches them only indirectly. It does so at once through domestic use of
mining output, which at given mining output the resource identity moves
into or out of resource exports, and with a lag through the
Australian-dollar commodity price in the mining-investment target, which
moves mining capacity and so mining output. The table does not separate
these channels. GDP falls about 1.3 per cent, inside its band. Imports
rise about 2.4 per cent, above a band that is split on sign by about 1.2
percentage points: the relative-price terms of the import target respond
to cheaper imports by more than import-weighted demand falls. Year-ended
CPI inflation falls 0.94 percentage points in R0 and HY and 1.09 in MCE,
past the band’s edge of $`-0.80`$; unemployment rises 0.57 to 0.94
percentage points, above the class value of 0.35; and the policy rate is
cut by 0.73 to 0.93 percentage points, beyond the band’s floor of
$`-0.28`$. Consumption ($`-0.28`$ to $`-0.31`$ per cent) and business
investment ($`-1.25`$ to $`-1.34`$ per cent) lie inside their bands.

*World demand.* A permanent one per cent rise in world demand raises
exports by about 0.27 per cent, below the class band’s lower edge of
0.34. The FEER leg appreciates the real exchange rate by about 0.57 per
cent, so the rise is a demand shock that the exchange rate partly
offsets. Resource exports, which follow mining output, have no direct
world-demand response; the appreciation can reach them through the
lagged mining-investment channel above, and the reported responses do
not show how much of the export or GDP response that channel carries.
GDP peaks at about 0.04 per cent at Q4 in MCE and HY, less than half the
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
and HY (about $`-0.17`$ per cent at Q5) and then rises to a peak of
about 0.5 per cent after about 20 years in every regime (Q75 in MCE, Q87
in HY and Q90 in R0), beyond the upper edge of the class band, which
comes from temporary shocks. R0, read to Q200 and Q400, settles at about
0.46 per cent, its cell in the table; whether MCE and HY settle at a
similar level is not shown within their window. Unemployment rises by up
to 0.10 percentage points within the first three years and then closes,
to within 0.003 percentage points in R0 at Q200 and Q400. Quarterly CPI
inflation rises 0.14 percentage points in the first quarter in every
regime; year-ended inflation then falls to about $`-0.21`$ percentage
points around Q11 in R0 and HY, while MCE’s largest move is the early
rise of 0.15, outside the band of 0.01 to 0.10 in all three. The policy
rate falls slightly in MCE and HY, against a band that has it rising.
Consumption peaks at about 1.0 per cent after 20 to 30 years and
business investment at 2.4 to 2.7 per cent after about eight years, both
inside their bands. The consumption band is a one-sided comparator
measured at five years, so being inside it does not show agreement at
that horizon: at five years R0 consumption is up by less than 0.1 per
cent, below the band.

## Disclosed limitations

The model’s readiness matrix lists exchange-rate, terms-of-trade,
world-demand and import-price scenarios as *not fit*: after a permanent
commodity rise GDP and the real exchange rate lie outside their bands,
and world demand delivers well under the class’s GDP effect
(`auspac/KNOWN_LIMITATIONS.md`). The rating concerns the size of these
responses, not whether they can be run. The model runs such scenarios in
all three regimes, conditions the real exchange-rate gap on a stated
path, and traces their transmission through the channels described in
this section; the matrix does not rate the magnitudes fit for
quantitative policy use, and the commodity-shock responses reported
here, including the headline GDP and exchange-rate responses, show the
channels rather than calibrated estimates of their size. The disclosures
that bear on this section are: world demand below the class GDP effect,
from resource exports set by mining output and the FEER appreciation
(12); the exchange-rate leg of a scenario conditioning the real gap
state, not a nominal path (14); the missing long-rate leg (24); farm
exports on farm output (52); the import index’s export leg (54); the
export closure on relative supply (62); the commodity windfall and net
foreign assets (63); the mining-trend weight in the equilibrium rate
(85); the slower commodity part and the legs removed from the gap law
(92); net foreign assets in the consumption target (93); FR-BDF’s form
of the exchange rate and its estimated premium (95); the equilibrium
legs that carry zero weight and their cost (98); the US output gap’s
loading in the backward sum (101); the commodity-cycle leg (104); and
the equilibrium rate’s two-part history, the premium’s estimate and the
FEER coefficient as a calibration (108). The trade block’s
error-correction speeds are estimated on Australian data: the
resource-export speeds on an identity-targeted equation the reference
did not have, the farm-export speeds on their own host, and the
non-resource and import speeds in the reference’s form. The exchange
rate’s persistence is the reference’s value, held as a calibration, and
its premium’s persistence is estimated; the slower commodity part, its
speed, the mining-trend weight and the FEER coefficient are calibrated.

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
The real exchange rate adjusts partially, at the reference’s
persistence, towards the discounted expected real interest differential,
with an estimated premium; the reference’s modified
uncovered-interest-parity loading, its inflation-differential leg and
its NFA leg carry no weight, and the nominal rate carries no separate
parity correction. The equilibrium real rate gains a slower commodity
part with a calibrated loading and a world-demand (FEER) leg read
relative to home supply, with a calibrated coefficient. Net foreign
assets accumulate the nominal trade balance and are diluted at the
accounting rate; the receipts that pay the foreign owners of mining are
counted in the nominal trade balance, and the owners are paid from the
mining surplus net of depreciation, company tax and royalties; the
anchor carries no commodity leg; and households read the external
position in their net worth. It drops the reference’s real long-rate leg
in the exchange-rate law and the reference’s aggregate export equation,
with its domestic-absorption crowd-out, which the resource identity
delivers exactly in the target and, as shipments converge to it, in the
long run; along the adjustment path the mining buffer absorbs part of a
change in domestic use.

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
data-reference="sec:dd_trade_fx">9.4</a>), expectations of future rates
enter these blocks in one place, the ten-year yield, which reads a
present value of the policy rate in R0 — the current policy-rate gap and
the belief VAR’s other states — and the model-consistent policy-rate
path in the forward regimes
(Section <a href="#sec:dd_expectations" data-reference-type="ref"
data-reference="sec:dd_expectations">3</a>,
Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>). The user cost of business capital
also carries an expected capital gain on capital goods, but that term is
a backward-looking smoother of the relative price of capital goods, the
same law in every regime, although the price it smooths can move
differently across regimes. Rates are in per cent per quarter in the
equations and annualised in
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
| $`\hat{u}_t`$ | `AU_U_GAP` | Unemployment gap (percentage points) |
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
the drift written in per cent and bridged to the log-difference by a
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
non-market potential, public capital included; in deviations from the
no-shock path a shock to public capital, which moves non-market
potential (below), does not move the anchor for government consumption.
The two drifts are equal, $`\gamma_g = \gamma_y = 0.5537`$ per cent per
quarter, so the drift wedge is zero and the government share of GDP is
constant on the balanced-growth path. The constant $`c_g`$
(`au_fisc_tar_const`) is a launch normalisation re-computed at each
vintage. There is no output-gap leg, so government consumption has no
direct cyclical response; it can respond indirectly, because in
deviations its target follows aggregate potential, which moves when a
shock changes the capital stock or effective labour supply. The
automatic stabilisers are carried by the budget and the transfer rule
below.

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
at its peak, a rise in $`G`$ of about 4.4 per cent. The scaling matches
the comparators’ fiscal shocks at the peak only: the persistence of the
spending path is set by the class speed the data reject, and it has not
been compared with the persistence of the comparators’ spending paths,
so a difference between the model’s fiscal responses and theirs may
reflect the path of spending as well as its transmission.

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
0.072. The simulated speed is therefore conditional on the historical
trend: the projection carries no such trend, and public investment
returns to its anchor at the speed estimated around it, about six times
the speed of the fit without the trend. How much that choice moves
fiscal responses that involve public investment has not been measured.
The momentum is carried at its point estimate although it is not
significant against zero, an exception to the rule that an estimate is
adopted only at $`|t|\ge1.96`$, made because the alternative, the
reference’s calibrated momentum, is rejected ($`t=-11.16`$ against it);
with the estimate, the reference’s pair of complex roots becomes two
real roots, 0.64 and $`-0.21`$. Investment accumulates a public-capital
stock by perpetual inventory, in a growth-rate form linearised around
the balanced-growth path: the equation tracks the growth of the stock
relative to the exogenous trend-growth path $`\gamma^{qn}_t`$
(`AU_G_QNM`, per cent per quarter),
``` math
\begin{equation}
  \label{eq:dd_fiscal_monetary_kg}
  k^g_t = \Bigl(1-\delta_{kg}-\frac{\gamma^{qn}_t}{100}\Bigr)\Bigl(k^g_{t-1} + \frac{\gamma^{qn}_{t-1}-\gamma^{qn}_t}{100}\Bigr)
    + \Bigl(\delta_{kg}+\frac{\gamma^{qn}_t}{100}\Bigr)\Bigl(\Delta\ln I^G_t - \frac{\gamma^{qn}_t}{100}\Bigr),
\end{equation}
```
with depreciation $`\delta_{kg}`$ = `au_delta_k_g` $`=0.01229`$ per
quarter (ported). The form is a first-order approximation to the
inventory identity, accurate while public investment grows close to
trend; after a large change in public investment the stock it cumulates
departs from the one the exact identity gives. On the projection the
three growth rates in the chain are the same: $`\gamma^{qn}_t`$ is set
to the balanced-growth drift, and the baseline checks that $`\gamma_g`$
and $`\gamma_y`$ equal that drift, so public capital grows with
potential and opens no growth wedge in non-market potential. Public
capital enters non-market potential at the capital cost share
$`\kappa^g_{qk}`$ = `au_kappa_qk_g` $`=0.1079`$ (ported, imposed):
non-market output is measured at cost, so there is no user-cost
condition,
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
not the anchor for government consumption in deviations from the
no-shock path. Non-market potential reaches no other simulated quantity,
so in a scenario a rise in public investment has no direct effect on
simulated supply and works through demand. The growth rate of
equation <a href="#eq:dd_fiscal_monetary_ystarnmk" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_ystarnmk">[eq:dd_fiscal_monetary_ystarnmk]</a>,
which anchors government consumption, and the change in the non-market
potential level, which sets the reported non-market demand gap, come
from separate equations. Differencing the level equation and subtracting
equation <a href="#eq:dd_fiscal_monetary_ystarnmk" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_ystarnmk">[eq:dd_fiscal_monetary_ystarnmk]</a>
leaves $`\kappa^g_{qk}(\gamma^{qn}_{t-1}-\gamma_y)/100`$ plus the
difference between the two equations’ residuals. On the projection
$`\gamma^{qn}`$ is the balanced-growth drift, so the two measures agree
up to their residuals; on history they differ also by the first term.
Because the level cancels out of non-market value added, the difference
reaches only the reported demand gap. One data limit is disclosed:
public investment is one quarter late in the model’s database, whose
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
term is the budget’s automatic stabiliser on spending, exact for the
volume share: when output rises with spending unchanged, the spending
share falls. It leaves out movements of the public deflator relative to
the GDP deflator, which also move the nominal spending share; how much
that omission moves net lending and transfers has not been measured. The
reference’s separate output-gap leg duplicated it and no private account
paid it, so $`\alpha_{bG,y}`$ = `au_alpha_bG_y` is imposed at zero. The
interest term charges the actual stock at the government’s asset rate
$`i^G_t`$, a smoothed ten-year yield ($`i^G_t = 0.983\,i^G_{t-1} +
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
response to a 1 per cent output gap is about 0.44 per cent of GDP
(disclosure 75), once transfers and the income-tax gap have settled,
with the stabiliser’s response to the deficit active but government net
worth and its interest held fixed. It is a conditional semi-elasticity,
not the response of net lending after the debt rule has also moved the
stock; it sits a little above the 0.3 to 0.4 usually quoted, a
comparison that holds only as far as those figures are computed under a
similar fiscal closure.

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
    + \alpha_{tr,u}\,\frac{\hat{u}_{t-1}}{100} + \alpha_{tr,payg}\,\tau^{PAYG}_{t-1} + \varepsilon^{tr}_t ,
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
the law’s form; disclosure 74). The equality holds in the long run: the
leg reads the stabiliser a quarter late and smooths it at $`\rho_{tr}`$,
while net lending books it at once, so for some quarters after a change
household transfers and the budget’s stabiliser differ. The transfers
that the unemployment leg pays households have no counterpart in net
lending,
equation <a href="#eq:dd_fiscal_monetary_bg" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_bg">[eq:dd_fiscal_monetary_bg]</a>.
The income-tax leg $`\alpha_{tr,payg}`$ is zero, because households pay
the income-tax gap once, through after-tax income. Transfer income, the
stabiliser’s part included, enters household non-property income, which
the consumption target reads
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
sector’s balance is only the interest on its steady-state net worth,
$`b^N_t = i^N_t\,w^N_{ss}/100`$ (`AU_B_N`, with $`i^N_t`$ its asset
rate, a smoothed ten-year gap like $`i^G_t`$), and that net worth
(`au_w_N_ss`) is zero, so its balance is identically zero. The interest
the government pays on its debt is booked in its own account but paid to
no private account, so the principle above that every budget flow has a
private counterparty does not extend to interest, including the interest
on deviations of public net worth from its steady state. In a test on an
earlier build of the model, paying this interest to households as
property income left almost every class-table response unchanged, the
government-spending responses among them; the test has not been repeated
on the model described here, and no reference model routes government
interest from one sector to another. The omission is disclosed
(disclosures 74 and 78).

### The government deflator

The public-services deflator, compiled in the price block, is a
cost-plus rule in FR-BDF’s form: the efficient wage — wage inflation,
standing in for the public-sector wage, net of public productivity
growth and of trend labour-productivity growth — blended with non-mining
value-added price inflation $`\pi^{Q}_t`$,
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
and the law’s residual averages $`+0.208`$ per cent a quarter over the
1993–2026 sample ($`t=2.28`$), a historical sample average: it is not a
measured shortfall in the quarters before a launch or a measured bias of
the forecasts after it, neither of which has been estimated (disclosure
89). The choice keeps the nominal shares of public spending in GDP from
rising without limit in long projections; the cost is that a projection
carries none of the historical drift into nominal public spending, so
where that drift persists the model understates it; net lending, which
charges spending in volumes, would not carry the drift in any case. The
size of that effect on the fiscal paths has not been measured. Because
the wage input is the economy-wide wage, the historical residual cannot
be read as a public-sector wage or productivity effect. The deflator
feeds the non-market component of the consumption deflator and deflates
public consumption and investment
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
  i_t \;=\; \rho_i\,i_{t-1} \;+\; \phi_\pi\,\hat{\pi}^{tar}_{t-1} \;+\; \phi_u\,\hat{u}_{t-1} \;+\; \varepsilon^i_t ,
\end{equation}
```
with $`\rho_i`$ = `au_taylor_rho` $`=0.92`$, $`\phi_\pi`$ =
`au_taylor_pi_r` $`=0.0815`$ and $`\phi_u`$ = `au_taylor_u_r`
$`=-0.0273`$. The smoothing is calibrated, an exception to the
coefficient policy: the full-sample Australian estimate, 0.960, differs
from the calibrated value at the 5 per cent level, and is set aside for
the timing of the simulated transmission, not because the data fail to
identify it. At that estimate the policy rate is still well above
baseline eight years after a tightening, and ten years after it
consumption is still about 70 per cent of its trough
(Table <a href="#tab:dd_fiscal_monetary_smoothing" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_smoothing">13</a>; disclosure
33). The inflation weight is re-derived so that the long-run inflation
response is the estimate’s, $`\phi_\pi/(1-\rho_i) = 1.02`$; the
unemployment weight is held at its ported value, so the long-run
unemployment response, $`-0.34`$, is about half the $`-0.68`$ that the
estimated smoothing would give. Estimated without the quarters at the
effective lower bound, the smoothing is 0.9435 (s.e. 0.020), which does
not reject the calibrated value ($`t=1.17`$ against it); adopting that
estimate deepens the troughs after a tightening, delays those of GDP and
consumption by about two quarters, and keeps the policy rate higher for
longer
(Table <a href="#tab:dd_fiscal_monetary_smoothing" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_smoothing">13</a>); the model
uses the calibration (disclosure 72 records the choice). The slack leg
is written with a plus sign so that its negative coefficient is visible;
a rise in unemployment lowers the rate. The inflation gap is headline
CPI inflation less the target path,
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
same rule fitted on the inflation gap against the perceived anchor
rather than the target path gives a smoothing of 0.9615; with the
long-run responses held, the two smoothing values give monetary
responses within 2 per cent of each other. The smoothing is then
calibrated, an exception to the adoption rule, and the inflation weight
re-derived from the estimate, as above. The unemployment weight is
carried from the reference’s structural rule,
$`\phi_u = -(1-\lambda_i)\beta_u`$ with its smoothing
$`\lambda_i = 0.9576`$ and slack response $`\beta_u = 0.644`$, and is
one of the model’s calibrated legs. The anchor tests set a free fit
against the reference’s values. The free smoothing, 0.9600 (s.e. 0.018),
does not distinguish the reference’s 0.9576 ($`t=+0.14`$); the free
inflation weight, 0.0419 (s.e. 0.0139), rejects the reference’s
reduced-form 0.0127 ($`t=+2.10`$), so the Australian data want a
stronger inflation response than the reference carried; the free
unemployment weight, $`-0.0218`$ (s.e. 0.0139), does not distinguish the
carried $`-0.0273`$ ($`t=+0.39`$). The rule is estimated on the
unemployment gap as measured after the fact, the unemployment rate less
a two-sided trend fitted to the whole history, which uses observations
that were not available when rates were set; the anchor tests have not
been repeated on a one-sided or real-time gap.

<div id="tab:dd_fiscal_monetary_smoothing">

|  |  |  |  |  |
|:---|---:|---:|---:|---:|
| Smoothing $`\rho_i`$ | 0.92 | 0.9435 | 0.960 | 0.960 |
|  | calibrated | excluding lower bound | full sample | as estimated |
| GDP, trough (%) | $`-0.324`$ (Q10) | $`-0.367`$ (Q12) | $`-0.414`$ (Q14) | $`-0.405`$ (Q13) |
| Consumption, trough (%) | $`-0.268`$ (Q13) | $`-0.317`$ (Q15) | $`-0.371`$ (Q18) | $`-0.357`$ (Q17) |
| Consumption at Q40 (%) | $`-0.11`$ | $`-0.17`$ | $`-0.26`$ | $`-0.23`$ |
| Business investment, trough (%) | $`-1.345`$ (Q15) | $`-1.627`$ (Q17) | $`-1.925`$ (Q19) | $`-1.847`$ (Q18) |
| Year-ended CPI inflation, trough (pp) | $`-0.196`$ (Q11) | $`-0.220`$ (Q11) | $`-0.243`$ (Q12) | $`-0.240`$ (Q12) |
| Unemployment rate, peak (pp) | $`+0.116`$ (Q10) | $`+0.127`$ (Q10) | $`+0.137`$ (Q11) | $`+0.136`$ (Q11) |
| Policy rate at Q8 (pp, annual) | $`0.48`$ | $`0.61`$ | $`0.71`$ | $`0.69`$ |
| Policy rate at Q16 (pp, annual) | $`0.10`$ | $`0.25`$ | $`0.40`$ | $`0.34`$ |
| Policy rate at Q32 (pp, annual) | $`0.06`$ | $`0.09`$ | $`0.17`$ | $`0.13`$ |
| Long-run inflation response | $`1.02`$ | $`1.02`$ | $`1.02`$ | $`1.02`$ |
| Long-run unemployment response | $`-0.34`$ | $`-0.34`$ | $`-0.34`$ | $`-0.68`$ |

Policy-rate smoothing and the response to a 100 basis point rise

</div>

R0, a one-quarter 100 basis point rise in the policy rate, deviations
from the no-shock path; Q$`n`$ is the quarter of the extremum. In the
first three columns the inflation and unemployment weights are rescaled
so that both long-run responses are those of the calibrated rule; the
last column is the full-sample rule as estimated, with the inflation
weight 0.0407 and the ported unemployment weight. The belief VAR’s
present-value loadings are held at their values under the calibrated
rule. The forward regimes were not simulated.

#### Long-run properties.

At these values the rule’s long-run response to a sustained inflation
gap is $`\phi_\pi/(1-\rho_i) \approx 1.02`$ (s.e. 0.51), just above one;
the Australian data cannot tell it from one (disclosure 33), and the
estimation chain stops if a calibration takes it to one or below. The
long-run response to a sustained unemployment gap is
$`\phi_u/(1-\rho_i)\approx-0.34`$ per cent per quarter per percentage
point of unemployment, about $`-1.4`$ percentage points at an annual
rate. Both legs read last quarter’s gaps, so the policy-rate gap does
not move in the impact quarter of a non-rate shock (disclosure 19). The
level of the policy rate can: by
equation <a href="#eq:dd_fiscal_monetary_iau" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_iau">[eq:dd_fiscal_monetary_iau]</a>
it also moves at once with the effective target deviation and with a
shock to the neutral anchor, and the mortgage rate reads that level
(Section <a href="#sec:dd_fiscal_monetary_mortgage" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary_mortgage">10.3.2</a>). The rule
carries no neutral-rate term: $`\bar{\imath}_t`$ does not respond to the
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
rest on the marginal Taylor principle alone: with the rule switched off,
inflation returned to target in the one case tested, a temporary
consumption shock in R0 on an earlier version of the model, while the
price level kept the shift the shock left (disclosure 72). What ties
inflation to the official target is the target terms in the wage and
price laws; the perceived target of
equation <a href="#eq:dd_fiscal_monetary_pibar" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_pibar">[eq:dd_fiscal_monetary_pibar]</a>
acts through beliefs and real rates. A permanent shift in public or
private demand leaves a small standing inflation gap (disclosure 98).
The scenario tool refuses a specification that changes the rule or the
anchor’s speeds or adds a neutral-rate path: rule experiments are a
modelling decision, not a scenario field.

#### Expectations of the rule.

Equation <a href="#eq:dd_fiscal_monetary_taylor" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_taylor">[eq:dd_fiscal_monetary_taylor]</a>
has no leads and is the same in all three regimes; what differs is how
other blocks foresee it. In R0 the PAC hosts’ expectations of the rate
come from the insulated belief VAR, with its own perceived law, whose
rate state moves with the rule’s residual (disclosure 8). The ten-year
yield and the exchange rate’s present value read the current, realised
live policy-rate gap instead, so they register the rule’s realised path
as it unfolds; but their loadings come from the belief VAR, so they
project that gap forward under the perceived law’s persistence and
feedback, not under the live rule’s (disclosures 33 and 67). In MCE
every host and the ten-year yield foresee the rule’s actual path; in HY
the yield and the exchange rate do and the PAC hosts keep their belief
expectations. The scenario tool’s optimal-control mode replaces the
rule’s path by a loss-minimising one in each regime.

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
A target change enters through $`\pi^{tar}_t`$ in the quarter it occurs.
The effective target moves towards it at the speed
$`1-\lambda_{\bar\pi}`$, and the anchor at
$`(1-\lambda_{\bar\pi})(1-\omega_{\bar\pi})`$ together with realised
inflation; the effective target passes into the level of the policy rate
in the same quarter through
equation <a href="#eq:dd_fiscal_monetary_iau" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_iau">[eq:dd_fiscal_monetary_iau]</a>;
the rule’s inflation gap is measured against the new target at once but
enters the rule a quarter later. As in the reference, the anchor is not
wired to the neutral rate.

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
rather than its belief state lets R0’s long rate respond to the rule’s
realised path after a non-rate shock, although the loadings project that
gap forward under the belief VAR’s law rather than the live rule’s; the
belief VAR itself stays insulated (disclosures 33 and 67). Because the
present value reads the current quarter, the R0 yield moves in the
quarter of a rate shock, by $`0.03+0.97\times0.206\approx0.23`$ of the
impulse (disclosure 99). In MCE and HY the yield is the expectations
hypothesis on the model-consistent path of the policy rate and of the
neutral anchor over forty quarters,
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
doctrine already used for the anchor leg. On the business-investment
deflator’s data history the regression’s own rate leg is $`-0.024`$
($`t=-1.16`$ against zero): wrong-signed, and well below the imposed
coefficient, which that regression rejects. Because the regression also
estimates its own persistence, it does not test the unit long-run gain
itself, which is imposed by that doctrine, not estimated (disclosure
71). The other coefficients are derived so that each long-run gain
equals the reference’s static identity:
$`\beta_f = 1-\rho_{kb} = 0.109`$ gives a gain of exactly one on the
anchor, and $`\beta_{rp}`$, $`\beta_{cg}`$, $`\beta_{cit}`$ are
$`(1-\rho_{kb})`$ times the reference’s gains. The business-investment
companion that forms R0 and HY expectations of the user cost matches two
coefficients of this law in R0, its persistence and its loading on the
lagged policy-rate gap, to within a tolerance; it carries no
term-premium state, and in HY the live law reads a forward-looking
ten-year yield that the companion does not. The capital-gain smoother is
calibrated at 0.975, ECB-MC’s coded value, as the data do not identify
it (disclosure 10). Because the user cost reads the ten-year yield, an
announced rate rise lowers business investment before it arrives in the
forward regimes (disclosure 21);
Section <a href="#sec:dd_investment" data-reference-type="ref"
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
$`t=6.78`$), jointly with a free inflation weight, and $`\alpha_{us}`$ =
`au_alpha_i_us` $`=1.5`$ imposed at the Taylor principle. The free
inflation weight, $`-0.085`$ ($`t=-0.78`$ against zero), is wrong-signed
and rejects both 1.5 and the reference’s 0.5, so the weight is imposed;
the output weight has not been re-estimated with the inflation weight
held at 1.5. Under the reference’s 0.5 the lagged rule raised the US
rate by less than inflation, so a quarter after a US inflation
innovation the US real rate was still below baseline; at 1.5 it is above
it. In the impact quarter the lagged rule leaves the US real rate lower
under either value (disclosure 99). The US term-premium gap is the
autoregression at 0.9 read by
equation <a href="#eq:dd_fiscal_monetary_tp" data-reference-type="eqref"
data-reference="eq:dd_fiscal_monetary_tp">[eq:dd_fiscal_monetary_tp]</a>.

## Key Responses

Table <a href="#tab:dd_fiscal_monetary_responses" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_responses">14</a> reports the
peak or trough responses to the policy-rate, government-spending and
term-premium shocks from the class table, the forward regimes as
deviations from their own no-shock paths. Each cell is the extremum of
the shocked path less the no-shock path, taken over quarters 1 to 160 in
every regime, each solved to quarter 200. The class bands are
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
class="math inline">−0.34</span></td>
<td style="text-align: right;"><span
class="math inline">−0.33</span></td>
<td style="text-align: right;"><span
class="math inline">−0.35</span></td>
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
<td style="text-align: left;"><span class="math inline">−0.22</span> to
<span class="math inline">−0.054</span></td>
<td style="text-align: right;"><span
class="math inline">−0.13</span></td>
<td style="text-align: right;"><span
class="math inline">−0.19</span></td>
<td style="text-align: right;"><span
class="math inline">−0.14</span></td>
</tr>
<tr>
<td style="text-align: left;">Ten-year yield (pp)</td>
<td style="text-align: left;"><span class="math inline">0.11</span> to
<span class="math inline">0.28</span></td>
<td style="text-align: right;"><span
class="math inline">+0.23</span></td>
<td style="text-align: right;"><span
class="math inline">+0.20</span></td>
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
class="math inline">−0.87</span></td>
<td style="text-align: right;"><span
class="math inline">−0.95</span></td>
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
class="math inline">+1.23</span></td>
<td style="text-align: right;"><span
class="math inline">+1.18</span></td>
<td style="text-align: right;"><span
class="math inline">+1.23</span></td>
</tr>
<tr>
<td style="text-align: left;">Unemployment rate (pp)</td>
<td style="text-align: left;"><span class="math inline">−0.44</span> to
<span class="math inline">−0.19</span></td>
<td style="text-align: right;"><span
class="math inline">−0.43</span></td>
<td style="text-align: right;"><span
class="math inline">−0.48</span></td>
<td style="text-align: right;"><span
class="math inline">−0.42</span></td>
</tr>
<tr>
<td style="text-align: left;">Consumption (%)</td>
<td style="text-align: left;"><span class="math inline">−0.75</span> to
<span class="math inline">−0.24</span></td>
<td style="text-align: right;"><span
class="math inline">−0.56</span></td>
<td style="text-align: right;"><span
class="math inline">−0.30</span></td>
<td style="text-align: right;"><span
class="math inline">−0.56</span></td>
</tr>
<tr>
<td style="text-align: left;">Business investment (%)</td>
<td style="text-align: left;"><span class="math inline">0.58</span> to
<span class="math inline">1.32</span></td>
<td style="text-align: right;"><span
class="math inline">+0.84</span></td>
<td style="text-align: right;"><span
class="math inline">−0.77</span></td>
<td style="text-align: right;"><span
class="math inline">−0.98</span></td>
</tr>
<tr>
<td style="text-align: left;">CPI inflation, year-ended (pp)</td>
<td style="text-align: left;"><span class="math inline">0.147</span> to
<span class="math inline">0.445</span></td>
<td style="text-align: right;"><span
class="math inline">+0.32</span></td>
<td style="text-align: right;"><span
class="math inline">+0.37</span></td>
<td style="text-align: right;"><span
class="math inline">+0.32</span></td>
</tr>
<tr>
<td style="text-align: left;">Policy rate, annual (pp)</td>
<td style="text-align: left;"><span class="math inline">0.22</span> to
<span class="math inline">0.28</span></td>
<td style="text-align: right;"><span
class="math inline">+0.35</span></td>
<td style="text-align: right;"><span
class="math inline">+0.30</span></td>
<td style="text-align: right;"><span
class="math inline">+0.34</span></td>
</tr>
<tr>
<td style="text-align: left;">Ten-year yield (pp)</td>
<td style="text-align: left;">none</td>
<td style="text-align: right;"><span
class="math inline">+0.08</span></td>
<td style="text-align: right;"><span
class="math inline">+0.16</span></td>
<td style="text-align: right;"><span
class="math inline">+0.15</span></td>
</tr>
<tr>
<td colspan="5" style="text-align: left;"><em>Term premium <span
class="math inline">+100</span> bp</em></td>
</tr>
<tr>
<td style="text-align: left;">GDP (%)</td>
<td style="text-align: left;">none</td>
<td style="text-align: right;"><span
class="math inline">−0.20</span></td>
<td style="text-align: right;"><span
class="math inline">−0.16</span></td>
<td style="text-align: right;"><span
class="math inline">−0.20</span></td>
</tr>
<tr>
<td style="text-align: left;">Business investment (%)</td>
<td style="text-align: left;">none</td>
<td style="text-align: right;"><span
class="math inline">−1.68</span></td>
<td style="text-align: right;"><span
class="math inline">−1.44</span></td>
<td style="text-align: right;"><span
class="math inline">−1.64</span></td>
</tr>
</tbody>
</table>

</div>

Peak or trough over the simulation horizon; MCE is the class table’s PF
column. Source: `auspac/probes/class_table_report.txt`, run of
2026-12-02.

#### The policy-rate shock.

A one-quarter 100 basis point rise lowers GDP by about 0.32 per cent in
R0, 0.31 in MCE and 0.34 in HY at the trough, inside the band, with
consumption, business investment and dwelling investment inside theirs.
Unemployment rises by about 0.12 percentage points in R0 and HY and 0.20
in MCE, inside the band in every regime, R0 only just (disclosure 1).
Year-ended CPI inflation falls by about 0.20, 0.25 and 0.21 percentage
points, inside the band in R0 and HY and beyond its edge of $`-0.22`$ in
MCE, by 0.03 points; the feature reference lies beyond the band on the
same side. The ten-year yield rises on impact in every regime, by about
0.23 points in R0, 0.21 in MCE and 0.22 in HY, inside its band: in R0
because the present value reads the current rate gap, in the forward
regimes because the yield averages the persistent policy path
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
impact-quarter fall is hiring in the non-market industries, a channel
the class’s shocks lack (disclosure 15). Consumption in R0 and HY first
rises, by about 0.21 per cent in the second quarter, and then falls, to
troughs of $`-0.68`$ and $`-0.66`$ per cent more than ten years later;
in MCE it falls without an early rise, to a trough of $`-0.38`$ per
cent. All three troughs are inside the band. The late, deep trough in
the backward regimes follows household income: the stabiliser recovers
the debt slowly, and households pay it through transfers (disclosure
74). The backward regimes’ troughs come more than ten years after the
shock and are driven by the debt and transfer paths, which beyond about
ten years are not fit for use, so their comparison with the band speaks
to that late tail, not to the size of the fall within the first decade.
Year-ended CPI inflation rises by about 0.52 percentage points, above
the band’s edge of 0.445 by 0.07 to 0.09 points, and the policy rate by
0.43, 0.35 and 0.42 points at an annual rate, above the band of 0.22 to
0.28 in every regime. The class table’s diagnostic names the rule’s
unemployment input as the cause, but that is a tag assigned by the
table’s own rules, not a decomposition of the rate path into the
contributions of its inflation and unemployment inputs, which has not
been made; the attribution, and the comparison with the peers’ rules,
are therefore not established. Business investment rises by about 0.6
per cent in the first quarter in every regime; in MCE its largest move
is that rise, $`+0.70`$ per cent at the third quarter, inside the band,
while in R0 and HY the largest move is a later fall, $`-0.88`$ and
$`-0.97`$ per cent, outside it, as in the feature reference. The real
exchange rate appreciates by 0.49 to 0.60 per cent; exports fall by only
about 0.1 per cent, short of the band’s edge of $`-0.28`$ in every
regime, also as in the reference, and imports rise by 0.71 to 1.00 per
cent, inside their band. The ten-year yield rises by 0.10 to 0.16
points. The business-investment response is biphasic in the class as
well, and its band scores the early rise, the larger lobe in the peer
models; the later fall is a separate lobe the band does not cover. Each
cell of
Table <a href="#tab:dd_fiscal_monetary_responses" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_responses">14</a> reports the
regime’s own extremum, whichever lobe that is, so a late trough outside
the band is a different lobe from the class’s early rise, not a
disagreement in sign; the early rise is the statistic to compare with
the band.

#### The term-premium shock.

A 100 basis point term-premium rise moves the yield about one for one on
impact and lowers business investment by about 1.66 per cent in R0, 1.46
in MCE and 1.64 in HY, consumption by 0.15 to 0.18 per cent and GDP by
0.19, 0.15 and 0.19 per cent; the class has no band for it. The premium
reaches consumption through household financial wealth, which revalues
on changes of the ten-year yield
(Section <a href="#sec:dd_households" data-reference-type="ref"
data-reference="sec:dd_households">5</a>; disclosure 43). The user cost
passes the long-rate part of its cost of debt through with a long-run
gain of one on the funding-rate blend, and so with a gain of three
quarters on the ten-year yield alone. The business-investment companion
that forms the backward regimes’ expectations has no term-premium state:
it propagates only the realised lagged user-cost gap, so R0 and HY do
not foresee the premium’s decay as MCE does. The policy rate eases by
about 0.08 points at an annual rate and the real exchange rate
depreciates by 0.11 to 0.16 per cent.

## Disclosed Limitations

The rule’s long-run inflation response is only just above one, its
smoothing is calibrated below a full-sample estimate that differs from
it significantly
(Table <a href="#tab:dd_fiscal_monetary_smoothing" data-reference-type="ref"
data-reference="tab:dd_fiscal_monetary_smoothing">13</a>), it has no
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
class value the data reject. Public capital has no direct effect on
simulated supply, so a rise in public investment works as a spending
impulse. The public deflator’s productivity offset is imposed against a
history in which the public price outran the market price (disclosure
89). Government interest is paid to no private account, and there is no
dividend imputation in the incidence of company tax, so residents bear
more of a company-tax change than in fact (disclosure 78). Much of the
fiscal unemployment impact is public hiring, a channel the class’s
shocks lack (disclosure 15); the exchange rate does not read the
ten-year yield (disclosure 24), and public investment is one quarter
late in the database (disclosure 27).

## Relation to the Feature Reference

The model keeps the reference’s policy architecture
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
oscillate, and in deviations from the no-shock path its anchor does not
move with public capital. Public investment’s two speeds are estimated
on Australian data. The budget books only flows a private account pays:
the duplicated output-gap leg and the cyclical loadings of the GST and
company-tax gaps are zero, the stabiliser passes to household transfers
dollar for dollar, the public share of a commodity windfall reaches
households through transfers rather than being netted out, and a change
in company tax comes off owners’ income. The government deflator’s wage
term is the efficient wage, at the Australian non-market wage share. The
ten-year yield keeps the reference’s present-value coefficients in R0,
reading the current policy-rate gap, but is a forty-quarter
expectations-hypothesis average in the forward regimes, and drops the
sovereign premium. The user cost of business capital reads the
reference’s weighted cost of debt with a long-run gain of one in place
of the reference’s weighted cost of capital. The US rule’s inflation
response is 1.5 rather than the reference’s 0.5. The mortgage and
deposit rates reach households through the household account’s interest
flows rather than a debt-service leg in consumption. It drops the
reference’s bank-rate complex and leverage accelerator as live channels:
the corporate spreads, the leverage gap and the sovereign premium are
computed but read by nothing.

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
named. The two tables generated from that probe,
Tables <a href="#tab:properties_dd_monetary" data-reference-type="ref"
data-reference="tab:properties_dd_monetary">17</a>
and <a href="#tab:s11:auspac_three_regime" data-reference-type="ref"
data-reference="tab:s11:auspac_three_regime">18</a>, are regenerated
whenever it runs and are on a later revision of the model (blob
`b7e77fdc54fb`), and
Table <a href="#tab:s11:auspac_three_regime" data-reference-type="ref"
data-reference="tab:s11:auspac_three_regime">18</a> scores its cells
against the current set of class bands; where their cells or counts
differ from a figure in the text, the text’s figure is that of blob
`547db798bba7`. Three expectation regimes are reported throughout. *R0*
is the backward regime, in which each PAC expectation is formed by the
belief VAR of
Section <a href="#sec:dd_expectations" data-reference-type="ref"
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
its extremum, its largest deviation in either direction over the probe’s
160-quarter window, with the quarter of that extremum (quarter 1 is the
impact quarter). The extremum is read in the same way in every regime,
and a level at quarter 200 is a separate long-run reading, labelled as
such where it is quoted. Where a path changes sign, its *lead lobe*, its
value in the first quarter in which it reaches a quarter of its
extremum, is also quoted. The class-band test and the class-sign test of
Section <a href="#sec:properties:record" data-reference-type="ref"
data-reference="sec:properties:record">11.1</a> both read the extremum,
so on a path with two lobes they can score the later lobe where the
comparators describe the earlier one.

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
40 banded cells lie inside their class band in R0, MCE and HY (D2),
scored against the earlier set of class bands, before the monetary
shock’s inflation and consumption bands were redrawn from the overlay
digitisation of
Section <a href="#sec:properties_dd_euro" data-reference-type="ref"
data-reference="sec:properties_dd_euro">11.5.2</a> and the two
unemployment-gap rows, which repeat the unemployment rate, became
sign-only; and every class-consensus sign the model does not share is a
standing disagreement, 21 regime–cell pairs in all (D3). The sign test
applies, in every regime, wherever the comparator models agree on a
sign. A disagreement recorded and examined on an earlier battery is
*standing*: it is an accepted exception, disclosed rather than failed,
not a pass of the test. A new disagreement fails the line unless its
lead lobe keeps the class sign or is smaller than the band’s nearer
edge, it is negligible in size, or it is a crossing of the extremum
between two lobes of similar size.[^9] The same test, against the same
class signs, counted eight standing disagreements on the version of the
model behind
Table <a href="#tab:properties_dd_scoreboard" data-reference-type="ref"
data-reference="tab:properties_dd_scoreboard">15</a>. The three
forward-regime walls, on independence from the solver’s initial guess,
on the reversion of the forward expectation states and on growth
neutrality of the PAC targets, were run separately on the same model and
hold. The long-run probe behind D0, the anticipation tests behind D4 and
the balanced-growth probe in D5 run only in the full battery, which has
not been run on the model described here, so those lines are not
verified on it.
Table <a href="#tab:properties_dd_scoreboard" data-reference-type="ref"
data-reference="tab:properties_dd_scoreboard">15</a> reproduces the
scoreboard of the most recent battery that scored all six lines and met
the exit condition on each. It was computed on an earlier version of the
model (blob `55e9c89c230d`), and its verdicts describe that version;
where the model described here scores differently, the text says so.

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
this paper the light battery scores D2 at 20, 19 and 20 of 40 (against
the earlier set of class bands, before two bands were redrawn and two
rows became sign-only), flags one cell on D2$`'`$ and counts 21 standing
sign disagreements on D3; no D0 or D4 verdict has been scored on it. The
long-run rows of the most recent full battery, on a third version of the
model, are reported in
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
described here the plausibility screen D2$`'`$, which counts a response
as implausible when it is more than three times the far edge of its
class band, or when its lead lobe is of the wrong sign against a class
consensus and at least as large as the band’s nearer edge, flags one
cell: in MCE the policy rate falls $`0.93`$ points after a ten per cent
real appreciation, $`3.3`$ times the far edge of its class band
($`-0.28`$ to $`0`$). The cell is not passed; it is carried as a
disclosed exception, and the model is used in MCE with it. The rule,
which is smoothed, responds to last quarter’s gap of quarterly inflation
from the target path and to last quarter’s unemployment gap. The summary
measures of both are larger in MCE after the appreciation than in the
other regimes (the trough in year-ended CPI inflation is $`-1.09`$
points against $`-0.94`$, the peak in unemployment $`+0.94`$ points
against $`+0.58`$ and $`+0.57`$), but these extrema fall in different
quarters, and the contribution of each gap to the trough in the policy
rate has not been decomposed. The screen judges consumption after a
permanent commodity-price rise against an absolute bar of two per cent
instead, because that band has a single edge, one comparator’s response
after five years; consumption peaks at about one per cent in every
regime, twenty to thirty years after the shock. The model is used for
scenario work in all three regimes with the standing disclosures that
every scenario report prints (`auspac/scenario/DISCLOSURES.txt`, cited
below by line number).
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
probe runs in all three regimes only in the full battery, and its most
recent such run is on a version of the model (blob `662c5b76bc38`) that
predates the final revisions to the equilibrium real exchange rate
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>) and to the expectation terms
of the investment and consumption equations. Every long-run figure in
this subsection is from that run unless it is attributed to the model
described here. On the model described here the probe has been run in R0
only (Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>) and no D0 verdict has been scored
in any regime, so whether the verdicts below carry over to it is
untested. The responses to the standard shocks in the sections that
follow are on the model described here.
Table <a href="#tab:properties_dd_lr" data-reference-type="ref"
data-reference="tab:properties_dd_lr">16</a> reports the GDP and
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

On that run, permanent supply shocks scale GDP one for one in every
regime: population, participation, hours and labour efficiency each move
GDP by between $`+1.008`$ and $`+1.018`$ per cent at quarter 200 against
a required $`+1`$ and a tolerance of 0.05, and the settlement test
passes on every GDP row of those arms. A permanent one-point fall in the
NAIRU raises GDP by $`1.037`$ to $`1.055`$ per cent against a required
$`1.038`$. A permanent one-point rise in the inflation target raises
inflation one for one in all three regimes and leaves GDP within
$`0.002`$ per cent of its no-shock path, the property the target terms
of the policy rule and of the price and wage laws are built to deliver
(Section <a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a>). No arm fails to solve.

Over all eighteen arms and three regimes that run scores 1,119 wall
rows, of which 1,032 pass and 87 fail (disclosure 96); the failing rows
that Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a> lists come from the R0 run on the
model described here and are not comparable one for one. Seventeen of
the failures are on the permanent supply arms. Fifteen are the
non-mining business capital stock, which settles at $`0.90`$ to $`0.94`$
of the shock in every regime against a required one: the user cost of
capital reads the relative price of capital goods, which moves with the
real exchange rate after a supply shock, so the capital stock does not
scale one for one, and with that leg of the user cost switched off these
rows pass. A requirement that allows for the relative-price movement has
not been stated, so the rows are kept as failures. The other two are
exports after a world-wide efficiency rise, $`+1.06`$ per cent in R0 and
HY against a required one. In the model described here three exogenous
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
smaller than ten years earlier (disclosure 96). On the model described
here the R0 run puts the same ratio $`3.8`$ per cent of quarterly GDP
below its no-shock path at quarter 200 after the appreciation
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>) and still $`1.2`$ per cent below
at quarter 400, outside its tolerance but converging; read between the
two horizons as a geometric decay, the deviation halves in about 110 to
126 quarters (disclosure 13). The exact tier for temporary shocks is
therefore met only in the weaker sense that these traces are small,
disclosed and converging.

Two permanent demand-composition shocks are reported without a wall,
because the policy rule carries no neutral-rate term and so cannot
absorb a permanent shift in the composition of demand (disclosure 7).
The equilibrium real exchange rate reads the commodity-price trend and a
trade term, world demand relative to home effective labour supply
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>), so the room that a permanent
world-demand or commodity-price shift needs is made by the exchange rate
rather than by the rule: in R0 the unemployment gap that either leaves
50 years later (quarter 200) is under 0.01 percentage points (disclosure
98). A permanent shift in public or private demand has no such channel,
since the equilibrium real exchange rate does not read either, and
leaves a small standing unemployment gap and a correspondingly small
departure of inflation from target (disclosure 98). On the class table
the permanent world-demand shock leaves R0 GDP $`0.02`$ per cent below
its no-shock path at quarter 200 and the permanent ten per cent
commodity-price rise leaves it $`0.46`$ per cent above. The R0 no-shock
path closes its gaps: on the light battery of the model described here
the output gap is $`0.004`$ per cent and the unemployment gap $`0.003`$
points at its horizon. The MCE no-shock path, solved on its own
calibration pair, does not close its unemployment gap (about $`-0.47`$
points at quarter 200 on the long-run probe’s run), which is one reason
the forward regimes publish only differences from their own no-shock
path (disclosure 9).

## Monetary Policy Transmission

The policy rate follows an inertial rule on last quarter’s inflation and
unemployment gaps (`consumption_joint.mod`, line 2585),
``` math
i^{gap}_t \;=\; \rho_i\, i^{gap}_{t-1} \;+\; \phi_\pi\, \pi^{gap,tar}_{t-1} \;+\; \phi_u\, \hat{u}_{t-1} \;+\; \varepsilon^{i}_t ,
```
where $`i^{gap}`$ (`AU_I_GAP`) is the policy-rate gap and
$`\pi^{gap,tar}`$ (`AU_PI_GAP_TAR`) the gap of quarterly inflation from
the target path, both in per cent per quarter, and $`\hat{u}`$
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
belief-VAR partner, so that the live rule and agents’ beliefs register
the same innovation; after it, the beliefs project the surprise under
the perceived law’s own persistence and feedback, not under the live
rule’s (disclosure 33).

<div id="tab:properties_dd_monetary">

| **Variable** | **Class band** | **R0** | **MCE** | **HY** |
|:---|:--:|---:|---:|---:|
| GDP (%) | $`[-0.68, -0.147]`$ | $`-0.34`$ (Q10) | $`-0.33`$ (Q8) | $`-0.35`$ (Q11) |
| Consumption (%) | $`[-0.36, -0.12]`$ | $`-0.30`$ (Q14) | $`-0.32`$ (Q10) | $`-0.31`$ (Q15) |
| Business investment (%) | $`[-3.3, -0.67]`$ | $`-1.38`$ (Q15) | $`-1.16`$ (Q12) | $`-1.41`$ (Q16) |
| Dwelling investment (%) | $`[-2.5, -0.64]`$ | $`-0.93`$ (Q8) | $`-0.89`$ (Q7) | $`-0.93`$ (Q8) |
| Exports (%) | $`[-0.95, -0.16]`$ | $`-0.10`$ (Q10) | $`-0.10`$ (Q11) | $`-0.11`$ (Q11) |
| Imports (%) | $`[-1.52, -0.25]`$ | $`-0.40`$ (Q19) | $`-0.31`$ (Q16) | $`-0.40`$ (Q20) |
| Unemployment rate (pp) | $`[0.11, 0.22]`$ | $`+0.12`$ (Q10) | $`+0.20`$ (Q6) | $`+0.12`$ (Q10) |
| CPI inflation, year-ended (pp) | $`[-0.22, -0.054]`$ | $`-0.13`$ (Q11) | $`-0.19`$ (Q9) | $`-0.14`$ (Q11) |
| Real exchange rate (%, $`-`$ = appreciation) | $`[-2.4, -0.4]`$ | $`-0.87`$ (Q6) | $`-0.87`$ (Q5) | $`-0.95`$ (Q6) |
| Ten-year rate (pp ann.) | $`[0.108, 0.275]`$ | $`+0.23`$ (Q1) | $`+0.20`$ (Q1) | $`+0.22`$ (Q1) |

A $`+100`$ basis point policy-rate shock: extremum and quarter, by
regime

</div>

Extremum over the probe’s window, from
`auspac/probes/class_table_report.txt`; quarter 1 is the impact quarter.
Bands are the class bands of `auspac/parity/class_bands.txt` and are
comparisons, not requirements.

Table <a href="#tab:properties_dd_monetary" data-reference-type="ref"
data-reference="tab:properties_dd_monetary">17</a> gives the response by
regime. Output troughs at $`-0.32`$ per cent in R0, $`-0.31`$ per cent
in MCE and $`-0.34`$ per cent in HY, in quarters 8 to 10 and inside the
class band in every regime. Business investment falls most, by $`1.18`$
to $`1.39`$ per cent in quarters 12 to 15, and dwelling investment by
about $`0.92`$ per cent in quarters 7 and 8; both are inside their
bands. Consumption troughs at $`-0.27`$, $`-0.25`$ and $`-0.28`$ per
cent, inside the band’s $`-0.36`$ edge; the consumption target’s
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

Exports lie outside their band in every regime: they fall only $`0.09`$
to $`0.11`$ per cent, short of the band’s $`-0.16`$ edge by $`0.05`$ to
$`0.07`$. Year-ended CPI inflation troughs at $`-0.20`$ points in R0,
$`-0.25`$ in MCE and $`-0.21`$ in HY. The class band runs from FR-BDF’s
$`-0.054`$ to ECB-(RE)BASE’s $`-0.22`$, its ECB-(RE)BASE readings taken
from the same digitisation as the overlays of
Section <a href="#sec:properties_dd_euro" data-reference-type="ref"
data-reference="sec:properties_dd_euro">11.5.2</a>, so R0 and HY lie
inside it and MCE beyond its edge by $`0.03`$ points. Against the
Reserve Bank comparator range of $`-0.10`$ to $`-0.25`$ points per 100
basis points, R0 and HY lie inside and MCE at its edge; the Reserve Bank
survey’s range of an eighth to a half of a percentage point
(Section <a href="#sec:properties_dd_australia" data-reference-type="ref"
data-reference="sec:properties_dd_australia">11.5.1</a>) reaches deeper,
and all three regimes lie inside it. Most of the monetary transmission
to prices runs through the demand leg of the market price law, which is
calibrated to FR-BDF because the Australian estimate is wrong-signed and
not identified (disclosure 3); in the sensitivity exhibit below, at half
and at twice its value the R0 CPI trough is $`-0.10`$ and $`-0.32`$
points. The deeper inflation response is disclosed, not tuned.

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

Six coefficients on the transmission path are set rather than estimated
and are carried in a sensitivity exhibit: the price law’s demand leg
(`au_pq_ygap_sr`, $`0.154`$ on the non-mining market demand gap in the
version on which the exhibit ran; the model of record applies FR-BDF’s
$`0.09`$, Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), the capital-gain term in the user
cost (`au_rkb_cgk`, derived from the user cost’s persistence and the
depreciation rate,
Section <a href="#sec:dd_investment_uc" data-reference-type="ref"
data-reference="sec:dd_investment_uc">6.2</a>; the expected gain it
multiplies is smoothed at a rate calibrated to ECB-MC’s, disclosure 10),
the rule’s slack weight, the consumption target’s real-rate term, and
two legs of the exchange-rate gap law that the law in use does not read,
the uncovered-interest-parity loading (`au_s_uip`) and the
net-foreign-asset loading (`au_s_nfa`, set to zero). None is drawn in
the parameter fan, so each is shown at half and twice its value in R0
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
every headline unchanged. The exhibit varies these six coefficients one
at a time and does not vary policy smoothing or the calibrated
adjustment speeds of the PAC equations, so its ranges do not bound the
model’s sensitivity to its calibration as a whole.

## Responses to Other Shocks

Table <a href="#tab:s11:auspac_three_regime" data-reference-type="ref"
data-reference="tab:s11:auspac_three_regime">18</a> sets every banded
cell of the standard shock set against its class band in the three
regimes. It is generated from the class-table report and guarded against
drift, so no number in it is typed. Of the forty banded cells, 20 lie
inside the band in R0, 19 in MCE and 20 in HY, scored on the earlier set
of class bands described in
Section <a href="#sec:properties:record" data-reference-type="ref"
data-reference="sec:properties:record">11.1</a>; the table scores its
cells against the current set, in which the two unemployment-gap cells
are sign-only. Of the cells outside, ten in R0 and HY and nine in MCE
are cells on which the archived levels model is also outside, on the
same side of the same band; the model of record reproduces those misses
rather than introducing them. Measured as multiples of the band’s far
edge, the largest overshoots in the band’s own direction are the policy
rate after a ten per cent appreciation (about three times the edge in
MCE), and the real exchange rate after a permanent commodity-price rise
and MCE unemployment after the appreciation, whose band is a single
point (each about two and a half times). Cells of the opposite sign to a
band that lies wholly on one side of zero, such as business investment
after a spending rise and CPI inflation after a permanent
commodity-price rise, both in R0 and HY, depart from the class in kind
rather than in size and are not ranked with them. Because the band test
reads each response’s extremum, whatever the horizon of the comparator’s
number, a cell on a path with two lobes can be scored on a different
lobe from the one its band describes, and a peak decades out can be read
against a comparator’s response after a few years; such cases are named
where they arise. Every outside cell has a stated mechanism, and the
paragraphs below give the ones a user meets first.

<div id="tab:s11:auspac_three_regime">

| Shock | Variable | Class band | R0 (VAR) | MCE | Hybrid |
|:---|:---|:--:|---:|---:|---:|
| eps_g | Business inv. (%) | \[0.58, 1.32\] | +0.84 | -0.77$`^{\dagger}`$ | -0.98$`^{\dagger}`$ |
| eps_g | Consumption (%) | \[-0.75, -0.24\] | -0.56 | -0.30 | -0.56 |
| eps_g | CPI inflation y/y (pp) | \[0.147, 0.445\] | +0.32 | +0.37 | +0.32 |
| eps_g | Exports (%) | \[-0.83, -0.28\] | -0.09$`^{\dagger}`$ | -0.09$`^{\dagger}`$ | -0.08$`^{\dagger}`$ |
| eps_g | GDP (%) | \[0.855, 1.24\] | +1.23 | +1.18 | +1.23 |
| eps_g | Imports (%) | \[0.41, 1.13\] | +1.01 | +0.74 | +0.99 |
| eps_g | Policy rate (pp ann.) | \[0.22, 0.28\] | +0.35$`^{\dagger}`$ | +0.30$`^{\dagger}`$ | +0.34$`^{\dagger}`$ |
| eps_g | Unemployment (pp) | \[-0.44, -0.19\] | -0.43 | -0.48$`^{\dagger}`$ | -0.42 |
| eps_i | Business inv. (%) | \[-3.3, -0.67\] | -1.38 | -1.16 | -1.41 |
| eps_i | Consumption (%) | \[-0.36, -0.12\] | -0.30 | -0.32 | -0.31 |
| eps_i | CPI inflation y/y (pp) | \[-0.22, -0.054\] | -0.13 | -0.19 | -0.14 |
| eps_i | Dwelling inv. (%) | \[-2.5, -0.64\] | -0.93 | -0.89 | -0.93 |
| eps_i | Exports (%) | \[-0.95, -0.16\] | -0.10$`^{\dagger}`$ | -0.10$`^{\dagger}`$ | -0.11$`^{\dagger}`$ |
| eps_i | GDP (%) | \[-0.68, -0.147\] | -0.34 | -0.33 | -0.35 |
| eps_i | 10-year rate (pp ann.) | \[0.108, 0.275\] | +0.23 | +0.20 | +0.22 |
| eps_i | Imports (%) | \[-1.52, -0.25\] | -0.40 | -0.31 | -0.40 |
| eps_i | Real exchange rate (%) | \[-2.4, -0.4\] | -0.87 | -0.87 | -0.95 |
| eps_i | Unemployment (pp) | \[0.11, 0.22\] | +0.12 | +0.20 | +0.12 |
| eps_s | Business inv. (%) | \[-2.6, 1.7\] | -1.13 | -1.17 | -1.09 |
| eps_s | Consumption (%) | \[-0.9, 0.3\] | -0.34 | -0.38 | -0.31 |
| eps_s | CPI inflation y/y (pp) | \[-0.8, -0.386\] | -0.71 | -0.84$`^{\dagger}`$ | -0.71 |
| eps_s | Dwelling inv. (%) | \[-0.65, 3\] | +0.87 | +0.94 | +0.85 |
| eps_s | Exports (%) | \[-3.55, -2.25\] | -0.97$`^{\dagger}`$ | -0.94$`^{\dagger}`$ | -0.96$`^{\dagger}`$ |
| eps_s | GDP (%) | \[-1.42, -0.3\] | -1.17 | -1.19 | -1.14 |
| eps_s | Imports (%) | \[-2.05, 1.2\] | +2.10$`^{\dagger}`$ | +1.98$`^{\dagger}`$ | +2.10$`^{\dagger}`$ |
| eps_s | Policy rate (pp ann.) | \[-0.28, 0\] | -0.53$`^{\dagger}`$ | -0.70$`^{\dagger}`$ | -0.51$`^{\dagger}`$ |
| eps_s | Unemployment (pp) | \[0.353, 0.353\] | +0.51$`^{\dagger}`$ | +0.85$`^{\dagger}`$ | +0.50$`^{\dagger}`$ |
| eps_tot_perm | Business inv. (%) | \[0.37, 3\] | +2.39 | +2.47 | +2.74 |
| eps_tot_perm | Consumption (%) | \[0.24, $`\infty`$\] | +0.97 | +0.96 | +0.99 |
| eps_tot_perm | CPI inflation y/y (pp) | \[0.01, 0.1\] | +0.15$`^{\dagger}`$ | +0.15$`^{\dagger}`$ | +0.15$`^{\dagger}`$ |
| eps_tot_perm | GDP (%) | \[0.33, 0.35\] | +0.48$`^{\dagger}`$ | +0.49$`^{\dagger}`$ | +0.52$`^{\dagger}`$ |
| eps_tot_perm | Policy rate (pp ann.) | \[0.12, $`\infty`$\] | -0.15$`^{\dagger}`$ | -0.08$`^{\dagger}`$ | -0.14$`^{\dagger}`$ |
| eps_tot_perm | Real exchange rate (%) | \[-1.5, -1\] | -3.98$`^{\dagger}`$ | -4.01$`^{\dagger}`$ | -3.97$`^{\dagger}`$ |
| eps_wdr | Business inv. (%) | \[0.165, 0.55\] | -0.14$`^{\dagger}`$ | -0.09$`^{\dagger}`$ | -0.10$`^{\dagger}`$ |
| eps_wdr | Exports (%) | \[0.34, 0.95\] | +0.28$`^{\dagger}`$ | +0.27$`^{\dagger}`$ | +0.27$`^{\dagger}`$ |
| eps_wdr | GDP (%) | \[0.105, 0.21\] | +0.04$`^{\dagger}`$ | +0.04$`^{\dagger}`$ | +0.04$`^{\dagger}`$ |
| eps_wdr | Imports (%) | \[0.43, 0.565\] | +0.29$`^{\dagger}`$ | +0.32$`^{\dagger}`$ | +0.30$`^{\dagger}`$ |
| eps_wdr | Policy rate (pp ann.) | \[0.06, 0.06\] | -0.01$`^{\dagger}`$ | -0.02$`^{\dagger}`$ | -0.01$`^{\dagger}`$ |
| Inside band |  |  | 22/38 | 19/38 | 21/38 |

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
three-quarters of the impact is hiring in the non-market industries, a
channel the class’s spending shocks do not carry (disclosure 15).
Imports rise $`0.71`$ to $`1.00`$ per cent, inside their band.
Consumption rises about $`0.21`$ per cent in the second quarter in R0
and HY and then falls, troughing at $`-0.68`$ per cent in R0, $`-0.38`$
in MCE and $`-0.66`$ in HY, inside the class’s late trough of $`-0.24`$
to $`-0.75`$; permanent income does not net government spending
(disclosure 23), and the slow R0 and HY tail is the calibrated
persistence of permanent income ($`0.95`$, `au_yp_rho`). Business
investment rises on impact in every regime (about $`0.6`$ per cent) and
in MCE peaks at $`+0.70`$ per cent in quarter 3, inside the band, but in
R0 and HY the later fall is larger, $`-0.88`$ and $`-0.97`$ per cent
around quarters 21 to 23, as the higher policy rate crowds it out. The
class band describes the comparators’ early rise; their later fall,
which is smaller, is not banded. Because the band test reads the
extremum, the R0 and HY cells are scored on the later fall and lie
outside the band, as the archived model’s do, although their early rise
has the class’s sign. Three legs are outside in every regime. Year-ended
CPI inflation rises $`0.52`$ to $`0.53`$ points, above the band’s
$`0.445`$ edge, and the policy rate rises $`0.35`$ to $`0.43`$ points
against a class range of $`0.22`$ to $`0.28`$. The rule reads both the
inflation and the unemployment gaps, and the class table’s tag naming
the unemployment input is a rule of the table, not a decomposition; how
much of the excess each input accounts for has not been measured.
Exports fall $`0.08`$ to $`0.10`$ per cent against a band of $`-0.28`$
to $`-0.83`$, with the real exchange rate appreciating $`0.49`$ to
$`0.60`$ per cent. The fall is small because resource exports, about
half of the total, follow mining output less its domestic use and do not
read the exchange rate, so the appreciation reaches exports through the
non-resource part alone (disclosure 12). The same structure is
consistent with the export responses falling short of their bands after
the policy-rate, exchange-rate and world-demand shocks as well, though
no decomposition by shock has been made.

#### The exchange rate.

A ten per cent real appreciation lowers GDP by $`1.32`$ per cent in R0
and MCE and $`1.30`$ per cent in HY, inside the band of $`-0.30`$ to
$`-1.42`$. The shock is sized to a ten per cent appreciation in the
impact quarter and enters through the exchange-rate risk premium, which
is itself persistent: in the second quarter the premium still adds part
of the shock while the gap law’s own persistence ($`0.775`$) carries the
impact appreciation forward, and together, before the response of
interest rates, they take the appreciation to about twelve per cent
before it decays. The appreciation lowers mining cash flow in Australian
dollars, and business investment falls $`1.25`$ to $`1.34`$ per cent,
inside its band. Exports fall only $`1.10`$ to $`1.12`$ per cent, short
of the band of $`-2.25`$ to $`-3.55`$ (the archived model was beyond the
band on the other side), and imports rise $`2.35`$ to $`2.46`$ per cent,
about twice the band’s upper edge of $`1.2`$. Year-ended CPI inflation
falls $`0.94`$ points in R0 and HY and $`1.09`$ points in MCE, $`0.14`$
to $`0.29`$ points beyond the class band’s edge of $`-0.80`$, as the
archived model is. The pass-through runs through the import deflators
and the consumption deflator, both estimated in FR-BDF’s form on
Australian data (disclosure 61), and its second round through the demand
leg of the market price law (disclosure 3). The rule eases $`0.75`$
points in R0, $`0.73`$ in HY and $`0.93`$ in MCE, beyond the band’s edge
of $`-0.28`$ (the MCE cell is the one that D2$`'`$ flags), and
unemployment rises $`0.57`$ to $`0.58`$ points in R0 and HY and $`0.94`$
points in MCE against a band that is a single point estimate of
$`0.353`$. Consumption falls $`0.28`$ to $`0.31`$ per cent, inside a
class band that is split in sign. Dwelling investment falls about
$`0.3`$ per cent in the first year and then rises $`1.14`$ to $`1.36`$
per cent by quarters 14 to 16 as the rule eases and house prices rise,
inside its band. A conditioned exchange-rate leg in a scenario sets the
real exchange-rate gap, not the nominal rate (disclosure 14).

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
cent and consumption by about one per cent, both inside their bands,
though the consumption band has a single edge, one comparator’s response
after five years, against which the model’s peak decades out is read;
the consumption target reads real after-tax income, which carries the
terms-of-trade gain (disclosures 4 and 49), and the public share of the
gain, which the budget books as company tax and royalties, reaches
households through the budget (disclosures 77 and 79). GDP first dips
about $`0.17`$ per cent by quarter 5 in R0 and HY as the appreciation
lowers exports, and then rises, to peaks of $`0.49`$ per cent in MCE and
$`0.53`$ per cent in HY and to $`0.46`$ per cent at quarter 200 in R0,
above the class band of $`0.33`$ to $`0.35`$. That band is the two
Australian DSGE models’ responses to a *temporary* commodity-price
shock, and the exchange-rate band is the multi-sector model’s response
to the same temporary shock
(Section <a href="#sec:properties_dd_australia" data-reference-type="ref"
data-reference="sec:properties_dd_australia">11.5.1</a>). Neither is a
response to a permanent rise, so a reading above them does not show that
the model transmits a common shock more strongly; the archived model is
outside on the same side of both. Year-ended CPI inflation rises
$`0.14`$ points in the impact quarter, a rise that comes through the
fuel price, which the commodity index moves
(Section <a href="#sec:dd_prices" data-reference-type="ref"
data-reference="sec:dd_prices">8</a>), and then, in R0 and HY, falls to
$`-0.21`$ points by quarter 11 as the appreciation passes through, where
the class has inflation rising ($`0.01`$ to $`0.10`$); in MCE the rise,
$`0.15`$ points, is the larger lobe. The policy rate first rises about
$`0.05`$ points in every regime and then eases where the class has it
rising at least $`0.12`$: by $`0.09`$ points in MCE and $`0.16`$ points
in HY, and by a similar amount in R0 before it returns close to its
no-shock path by quarter 200. The inflation sign in R0 and HY and the
policy-rate sign in every regime are standing class-sign disagreements
(scoreboard D3). The foreign owners of mining are paid out of the
commodity receipts, net of company tax, royalties and the depreciation
of mining capital (disclosures 77 and 79). Net foreign assets accumulate
the nominal trade balance less the owners’ share of measured mining
income, a separate income debit, so the direct accounting effect is that
residents keep their own share of the windfall (disclosure 63); in
simulation net foreign assets still fall well below their no-shock path
and are still falling at quarter 400, because external balance is the
residual of an equilibrium calibrated on internal balance
(Section <a href="#sec:dd_trade_external" data-reference-type="ref"
data-reference="sec:dd_trade_external">9.3</a>).

#### World demand.

A permanent one per cent rise in world demand raises GDP by $`0.04`$ per
cent in quarter 4 in MCE and HY, and in R0 leads at $`+0.02`$ per cent
in the impact quarter before ending $`0.02`$ per cent below its no-shock
path at quarter 200, all below the class band of $`0.105`$ to $`0.21`$.
Exports rise $`0.26`$ to $`0.27`$ per cent, below the band’s lower edge
of $`0.34`$, and imports $`0.30`$ to $`0.33`$ per cent against a band of
$`0.43`$ to $`0.57`$. The shortfall is structural. Resource exports,
about half of all exports, are follow mining output rather than foreign
demand, a disclosed departure from the class (disclosure 12), and the
real exchange rate appreciates by up to $`0.57`$ per cent in every
regime, its equilibrium having a trade term that reads world demand
relative to home supply, which offsets part of the export gain; world
demand is a pure demand shock, with no direct effect on domestic
potential, though it can move aggregate and market potential indirectly,
through investment and the appreciation as the capital stocks respond
(disclosures 12 and 62). Business investment falls $`0.10`$ to $`0.14`$
per cent where the class has it rising, one of the model’s standing sign
disagreements (scoreboard D3).

#### Supply and anchor shocks.

A permanent one-point fall in the NAIRU lowers unemployment by about
$`1.2`$ points by quarters 7 to 10 in every regime, the policy rate
eases by up to $`0.41`$ points in R0 and HY and $`0.23`$ points in MCE,
and GDP converges to the long-run gain of
Table <a href="#tab:properties_dd_lr" data-reference-type="ref"
data-reference="tab:properties_dd_lr">16</a>. A permanent one per cent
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
has it falling, a standing sign disagreement (scoreboard D3). The
exchange-rate gap law has no long-rate leg, so the shock reaches the
real exchange rate only through the expected real interest-rate spread,
which moves with the policy rate and with expected inflation; the real
exchange rate depreciates $`0.11`$ to $`0.15`$ per cent (disclosure 24).
A one-point cost-push shock to the non-mining value-added deflator
raises year-ended CPI inflation by about $`1.1`$ points by quarter 4 and
lowers GDP by $`0.15`$ to $`0.18`$ per cent; the policy rate rises
$`0.27`$ to $`0.30`$ points and unemployment $`0.05`$ to $`0.12`$
points. The real exchange rate appreciates $`0.3`$ to $`0.6`$ per cent
where the class has it depreciating, a standing sign disagreement. The
gap law prices the expected real interest-rate spread: the higher policy
rate widens it, all else equal, and higher expected inflation narrows
it, and the responses reported here do not show which dominates or how
much of the appreciation the policy rate accounts for. A consumption
residual sized to one per cent of GDP raises GDP by about $`0.90`$ per
cent at quarter 2, with imports absorbing about $`1.2`$ per cent of
their own level and the policy rate rising $`0.28`$ to $`0.30`$ points.
No class band is set for these three shocks.

## Comparison with Peer Models

Two comparisons complement the class bands: one against the published
responses of the Reserve Bank’s model suite and its DSGE models, and one
against the published impulse-response figures of the euro-area PAC
family, re-created in the model at each paper’s own shock size and
closure. Both are comparisons in the sense of the class bands: a
difference obliges a re-check and a disclosure, not a retune.

### The Australian model suite

Table <a href="#tab:properties_dd_australia" data-reference-type="ref"
data-reference="tab:properties_dd_australia">19</a> places the model’s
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
| $`+100`$ bp: CPI inflation (pp) | MARTIN $`\approx -0.10`$ after six to eight quarters; DINGO $`\approx -0.15`$ after four quarters (both year-ended, trimmed mean); suite range $`-\tfrac18`$ to $`-\tfrac12`$ | $`-0.20`$ / $`-0.25`$ / $`-0.21`$ (year-ended, headline) |
| $`+100`$ bp: consumption (%) | MARTIN cash-flow channel $`\approx -0.15`$; multi-sector DSGE $`\approx -0.3`$, about half of GDP | $`-0.27`$ / $`-0.25`$ / $`-0.28`$ |
| $`+100`$ bp: investment (%) | multi-sector DSGE, total $`\approx -3`$; with housing, dwellings $`\approx -2.5`$ | business $`-1.34`$ / $`-1.18`$ / $`-1.39`$; dwellings $`-0.93`$ / $`-0.92`$ / $`-0.93`$ |
| $`+100`$ bp: exchange rate (%) | multi-sector DSGE $`\approx 1.2`$ appreciation on impact; the exchange-rate channel one-quarter to two-thirds of the GDP effect at its peak (MARTIN, DINGO) | $`0.87`$ / $`0.90`$ / $`0.98`$ real appreciation (Q5–6) |
| 10% appreciation: GDP (%) | multi-sector DSGE $`-0.3`$; with housing $`\approx -0.6`$ | $`-1.32`$ / $`-1.32`$ / $`-1.30`$ |
| 10% appreciation: CPI inflation (pp) | multi-sector DSGE $`-0.4`$ annualised on impact; with housing $`\approx -0.8`$ annualised on impact | $`-0.94`$ / $`-1.09`$ / $`-0.94`$ (year-ended trough) |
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
cent. It comes later than theirs: counting the impact quarter as
quarter 1, it falls in quarter 8 in MCE and quarter 10 in R0 and HY, at
the end of the second year and early in the third, against the earlier
quarters reported for each Australian model in
Table <a href="#tab:properties_dd_australia" data-reference-type="ref"
data-reference="tab:properties_dd_australia">19</a>; the survey quotes
its range after one to two years and does not date a trough. Its
year-ended headline CPI response of $`-0.20`$ to $`-0.25`$ points is
about twice MARTIN’s and deeper than DINGO’s, whose responses are
year-ended trimmed-mean inflation, and inside the survey’s range of an
eighth to a half. That range reaches deeper than the Reserve Bank
comparator range of $`-0.10`$ to $`-0.25`$ used in
Section <a href="#sec:properties:monetary" data-reference-type="ref"
data-reference="sec:properties:monetary">11.3</a>, at whose edge MCE
lies. Consumption ($`-0.25`$ to $`-0.28`$ per cent) is close to the
multi-sector DSGE model’s and larger than MARTIN’s cash-flow channel, at
about four-fifths of the GDP response against half in the DSGE model.
The model’s monetary real appreciation, which peaks in quarters 5 and 6,
is smaller than the DSGE model’s impact jump; the survey prints no
exchange-rate magnitude for MARTIN or DINGO, only the channel’s share.
On a ten per cent appreciation the GDP response is larger than either
DSGE model’s; the inflation responses are not on a common basis, since
the DSGE models report annualised quarterly inflation on impact and the
model’s figure is the trough in year-ended inflation. The demand legs
disagree with the multi-sector model, in which consumption and
investment both rise. The commodity-price comparison is not like for
like, since both Australian DSGE models fire a temporary shock. None of
these sources prints an unemployment response, so the model’s
unemployment legs are compared with the euro-area class only.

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
data-reference="tab:properties_dd_euro">20</a> collects the headline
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
| Value-added price $`+1`$% for one quarter, rates and exchange rate held (FR-BDF 2019 Fig 5.2.6) | $`-0.47`$ | $`-0.29`$ |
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
FR-BDF 2026’s $`-0.17`$. The corresponding monetary class bands draw on
these same ECB-(RE)BASE readings of inflation and consumption. Business
investment ($`-1.39`$ per cent at quarter 15 in R0 on the overlay’s
measure, the sum of mining and non-mining business investment, against
$`-1.34`$ per cent on the class table’s aggregate) is about twice FR-BDF
2026’s $`-0.71`$; and unemployment ($`+0.12`$ points in R0) is close to
FR-BDF 2026’s $`+0.13`$.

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
FR-BDF’s $`-2.05`$. The shock reaches the user cost through its funding
rate, a blend that weights the ten-year rate at three-quarters and the
cash rate at one-quarter (`au_rkb_wcash`, calibrated). The loading on
that blend (`au_rkb_i10y`) is imposed at one minus the user cost’s
persistence, so that the long-run pass-through from the blend is one,
and the impact loading on the ten-year rate is therefore about $`0.08`$;
neither is tuned towards the comparator. The loading sets how far the
shock moves the user cost, not how strongly investment answers it, which
depends on the business-investment equation
(Section <a href="#sec:dd_investment_nm" data-reference-type="ref"
data-reference="sec:dd_investment_nm">6.1</a>). Against ECB-BASE’s
faster-decaying term-premium shock the model is well below ($`-0.08`$
against $`-0.27`$). Phased-in productivity reaches $`+0.84`$ at quarter
40 against FR-BDF 2019’s $`+0.81`$. On FR-BDF 2019’s cost-push shock, a
one-quarter residual in the value-added price equation that raises the
price one per cent on impact, with the policy rate and the nominal
exchange rate held over the forty quarters plotted, the model’s GDP
falls less than FR-BDF 2019’s ($`-0.29`$ against $`-0.47`$); on the
decomposition of disclosure 45, made on an earlier version of the model,
about half of the gap is how far the shock reaches consumer prices. The
smaller fall reported in
Section <a href="#sec:dd_investment_uc" data-reference-type="ref"
data-reference="sec:dd_investment_uc">6.2</a> for a shock of the same
form and conditioning is also from an earlier version of the model. On
ECB-BASE’s cost-push shock, which raises annualised GDP-deflator
inflation by one point with the policy rule on, the exchange rate free
and the fiscal rule held, the model’s GDP fall is close to ECB-BASE’s.
FR-BDF 2026’s exchange-rate experiment is a smaller shock than the
model’s, so its GDP numbers are not comparable in level.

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
data-reference="tab:properties_dd_monetary">17</a>. A forward-regime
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
model’s policy rule over the first $`H_c`$ quarters to minimise a
discounted quadratic loss in annualised percentage points,
``` math
\mathcal{L} \;=\; \sum_{t=1}^{H_l} \beta^{\,t-1}\Big[\,w_\pi\,(\pi^{cpi}_t-\pi^{tgt}_t)^2 + w_y\,(\hat{u}_t)^2
  + w_{\Delta i}\,(\Delta i_t)^2 + w_i\,(i^{gap}_t)^2\Big],
```
where $`\pi^{cpi}`$ is headline CPI inflation against the official
target and $`\Delta i`$ the change in the cash rate, subject optionally
to a lower bound on the cash rate and a floor on unemployment; after
$`H_c`$ the model’s policy rule resumes. It ports the loss, constraints,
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
credible. The forward model is solved around the regime’s own no-shock
path, and the policy deviations it yields are added to the R0 forecast;
that composed path is the one on which the multipliers are measured, the
plan is optimised, the loss is scored and the lower bound and
unemployment floor are checked, and only deviations are published. The
composed path is not itself a forward-looking equilibrium launched from
the forecast, so the plan is optimal policy under commitment only to
first order, in so far as the regime’s responses to policy do not depend
on the path around which they are solved. Discretion and rule switching
are not built.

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
error-corrects towards a composite target built from trends and gaps and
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
potential output, the NAIRU and participation, an exchange rate that
adjusts partially towards the discounted expected real-interest
differential around a commodity-driven equilibrium, and a policy rule
whose smoothing is calibrated and whose inflation weight keeps the
estimated long-run inflation response. Each block is estimated on its
own (OLS for targets, short-run legs and the deflators, SUR for the
belief systems, and nonlinear least squares and likelihood profiles in
the hosts, on samples from the mid-1990s to 2026Q2) and the blocks are
then assembled into one joint model, solved in levels without a steady
state and launched from the 2026Q2 data. The same model runs in three
expectation regimes: a backward regime (R0) in which each host’s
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
inside the class band in R0 and HY and beyond its deep edge of 0.22 in
MCE, by 0.03 points, and inside the Reserve Bank’s comparator range of
0.10 to 0.25 (MCE at its edge); most of that response runs through the
demand leg of the market price law, which is calibrated to FR-BDF
because the Australian estimate is wrong-signed (disclosure 3). Exports
fall by only 0.09 to 0.11 per cent, short of the band. Those comparisons
are warnings to be read beside the numbers, not requirements the model
was tuned to meet.

On that evidence the model is usable now for one kind of work:
deviations from the model’s own baseline, run in R0 by an author who
knows the model, conditioned on monetary and fiscal paths over one to
three years and read with the disclosures. Of the paths such a run
produces, the GDP responses to the standard monetary and fiscal
experiments are the best supported, inside their class bands in every
regime; but after a fiscal expansion GDP sits near the top of its band
in R0 and HY while inflation and the policy rate rise by more than
theirs, so a fiscal path that differs from the standard experiment
should be read with that policy feedback in mind. The same experiments
can be run in MCE and HY, as paths announced at launch and fully
believed, as sequences of unannounced one-quarter surprises or as
partially credible paths with a fixed weight on the announced path
(disclosure 9), provided every number names its regime; the spread
across R0, MCE and HY measures the sensitivity of a result to the
regimes as implemented, which differ in more than how expectations are
formed, and is neither an isolated effect of expectation formation nor a
statistical uncertainty band. Five uses are *not* supported by the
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
every block is re-estimated on data cut at the origin. In its re-run,
which applies the pre-registered scorer to a revised model and so is not
the original pre-registered test, at 42 of the 43 headline origins, the
model has a lower root-mean-square error than an autoregressive
benchmark in six of 16 variable–horizon cells and is significantly worse
in nine; only the cash rate may be described as forecast better than the
benchmark, while unemployment errors are 2.9 to 4.0 times the
benchmark’s and GDP growth errors 1.5 to 3.5 times. Origins
2019Q2–2021Q4 still cannot be re-estimated, so no recursive launch
exists during the pandemic. Replayed over four historical episodes with
their drivers imposed, the model reproduces the 2012 mining unwind in
direction and size, gets unemployment right in the global financial
crisis while over-predicting GDP growth, under-predicts the 2003–13
mining-investment surge, and cannot be launched at the pandemic. Both
exercises were run on earlier versions of the model and have not been
repeated on the specification described here; the episodes are in-sample
replications, not forecasts.

#### Few adjustment speeds are identified on Australian data.

Every block report prints, for each carried coefficient its estimator
can reach, the native estimate and its $`t`$-statistic against the
carried value, and every native fit of a host’s speed re-mints the
expectation and its growth-neutrality correction at every candidate
speed (disclosures 30 and 90). One host speed is estimated: dwelling
investment’s, 0.15 with a 95 per cent set of 0.09 to 0.22, when the fit
carries a trend in the target gap as FR-BDF 2026 does; within that
specification it rejects both the slower speed a fit without the trend
gives and the feature reference’s 0.54, and the trend, a regressor of
the fit only, is not carried into the simulated law. Business
investment’s speed is calibrated at 0.07, the top of an Australian
interval of 0.002 to 0.070 that excludes FR-BDF’s 0.096; consumption’s
at 0.12, inside most of its Australian intervals of 0.04 to 0.14
(disclosure 37); mining’s at 0.03, inside a likelihood set that does not
exclude speeds near zero, while the unconstrained fit runs to the zero
boundary, where its Wald rejection of 0.03 is not a reliable guide, so
the evidence is mixed and the value is held for the model’s convergence
(at the native speed long-run responses are still moving after fifty
years), not because the data favour it; market hours’ at 0.30, inside
the native estimate’s confidence interval, where the feature reference’s
0.50 is rejected; and the value-added price’s at FR-BDF’s 0.05, which
the native estimate, about half that, rejects. Outside the hosts, the
speeds of the non-resource export and import hosts, of public
investment, of the business-investment and non-energy import deflators
and of the house-price law are estimated on Australian data. At the
shipped speeds and lags the hours host’s own dynamics carry a complex
root pair of modulus 0.66 and a period of about thirteen quarters, so
its responses can overshoot once, while the price and dwelling hosts’
roots are real (disclosure 31). The calibrated speeds should be read as
choices of the class that the Australian data do not settle.

#### The value-added price is a markup the Australian data do not clearly support.

The value-added price host error-corrects towards a markup over trend
unit labour cost, net of capital deepening, the form of FR-BDF and EMMA,
and the wage carries no real-wage level correction, so the real-wage
relation is enforced once, on the price side (disclosure 60). On
Australian data the evidence that the price and trend unit labour cost
are cointegrated is mixed, so the target is imposed and its
error-correction speed is calibrated. The host carries FR-BDF’s
inflation-anchor term on the deviation of the official target, and the
wage indexes most of its growth to the official target path, so the
wage–price block is homogeneous in a permanent change of the target.
Those direct terms carry the official target into wage and price
setting. The perceived target, which adapts to realised CPI inflation
and keeps 30 per cent of any persistent gap between inflation and the
target, acts instead through beliefs, real rates and user costs. In an
experiment with the policy rule switched off, run on an earlier version
of the model, inflation returned to target over a 200-quarter simulation
after a temporary consumption shock while the price level kept the shift
the shock left, the base drift of FR-BDF and EMMA (disclosure 17); that
experiment covers one transitory shock and does not establish reversion
after every shock. A permanent shift in public or private demand leaves
inflation slightly above an unchanged target (disclosure 98), a standing
inflation gap rather than base drift. Price-level paths are therefore
the model’s own and are not tied to the target path.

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
sign. The cash rate therefore reaches consumption through the target’s
real-rate term, which reads the policy rate, and a change in mortgage
rates reaches it only as a cash-flow effect, through the interest that
accrues on the household account’s liquid assets net of debt, which
enter the target with a lag at the common calibrated propensity. After a
permanent 10 per cent rise in commodity prices consumption rises about 1
per cent, with the public share of the windfall reaching households
through the budget’s transfers, some four times the comparator’s
five-year figure.

#### The open-economy block misses its comparators.

The real exchange rate adjusts towards the discounted expected
real-interest differential around an equilibrium that reads the
commodity-price trend and a trade term
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>). A permanent 10 per cent rise
in commodity prices appreciates it by about 2.2 per cent on impact and
4.0 per cent in the long run, against a class band of 1.0 to 1.5; GDP
dips by about 0.17 per cent in R0 and HY and then rises, to 0.46 per
cent at quarter 200 in R0 and to peaks of 0.49 and 0.53 per cent at
quarters 75 and 87 in MCE and HY, above the class band of 0.33 to 0.35,
whose peer responses are to temporary shocks; year-ended inflation falls
below baseline after its first quarter in R0 and HY, the opposite sign
to the class band; and the policy rate eases in MCE and HY where the
class tightens. A permanent 1 per cent rise in world demand barely moves
GDP (between $`-0.02`$ and $`+0.04`$ per cent, against a band of 0.105
to 0.21), because the trade term of the equilibrium appreciates the
exchange rate. After a 10 per cent appreciation exports fall by only
about 1.1 per cent, imports rise about 2.4 per cent, and unemployment
rises by 0.57 to 0.94 percentage points against a comparator of 0.35,
all outside their bands, while the policy rate eases by more than the
class. The equilibrium carries no public-absorption or private-demand
term, which no model of the class carries, so a permanent shift in
public or private demand leaves a small standing unemployment gap and a
small departure of inflation from target (disclosure 98). These are why
exchange-rate and terms-of-trade scenarios are not supported.

#### The full model-consistent regime uses a one-lead recursion.

In MCE each PAC host’s belief expectation is replaced by a one-lead
recursion on the host’s live target, in place of Dynare’s native
order-$`m`$ PAC form on the target’s components
(Appendix <a href="#app:solution" data-reference-type="ref"
data-reference="app:solution">18</a>); HY keeps the hosts’ belief
expectations. The two forms coincide exactly at $`m=1`$ and differ at
the shipped lag orders. Evaluated along the solved MCE path of the 100
basis-point response, on an earlier build that did not yet carry the MCE
growth-neutrality terms, the difference in the expectation term was at
most about $`10^{-4}`$ per quarter (disclosure 9); that is an on-path
diagnostic of the expectation terms, not a bound on the difference
between re-solved responses. The recursion carries its own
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
hiring in the non-market industries (disclosure 15). Unemployment paths
remain two-lobed on several shocks, with a smaller second lobe of the
opposite sign, so unemployment beyond two years should be read with
caution (disclosure 16). Transitory shocks leave slow traces in capital
and, more slowly still, in net foreign assets, which a hundred years
after a ten per cent appreciation remain about 1.2 per cent of quarterly
GDP below their no-shock path in R0, outside the long-run tolerance
though converging (disclosures 13 and 96). The R0 no-shock path carries
standing gaps a shock does not touch: the business user-cost gap does
not close, because a launch residual offsets a relative price of capital
goods that later moves, which leaves non-mining investment slightly
above its target, and mining investment settles about 14 per cent under
its target because the capital-gap constant is a history mean taken over
the mining boom (disclosures 105 and 106). And the no-shock projection
carries a launch swing in the unemployment gap, which does not enter
scenarios because they are published as deviations from that projection
(disclosure 6).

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
domestic demand leaves a small standing gap. TRYM and AUS-M, the
Australian models that solve a steady-state model for the terminal real
exchange rate, point to a forward solution for internal balance. A trial
of that closure, which is not part of the model described here, was
built for MCE only, on an earlier version of the model. It solves for
the step in the equilibrium real exchange rate that sets the
unemployment gap to zero at the end of the solution horizon, so internal
balance is imposed as a terminal condition rather than reached by the
simulated paths, although the gap stayed close to zero when the solution
was extended. It was tried on permanent shocks to commodity prices,
world demand and home efficiency, and reported for a permanent rise in
public spending; a permanent shift in private demand was not posed. It
leaves net foreign assets unsettled, two hosts do not pass the
growth-neutrality check of the forward targets under it, and it has no
counterpart in the backward regime. The third is the calibrated legs on
the transmission path — the demand leg of the price law, the household
stock propensities and the capital term in business investment — each
calibrated where the Australian estimate is wrong-signed, imprecise or
fails the forward-solution checks. The fourth is the forecast
evaluation. The full-sample estimates already run to 2026Q2, several of
them excluding 2020 and 2021, and later data vintages would lengthen the
post-pandemic window; what the evaluation itself needs is every block
made estimable on samples that end inside the pandemic, 2019Q2 to
2021Q4, which the recursive evaluation cannot yet re-estimate, and the
evaluation then repeated on the present specification, re-estimating at
each historical origin. The fifth is a reproduction of the whole model
on a second machine, from a clean copy and with the documented
configuration, which is the precondition for handover to analysts who
did not build the model.

AUSPAC is, in the end, an exercise in disciplined fidelity. It carries
the architecture of a mature family of policy models onto Australian
data, keeps the features of that family even where the Australian
estimates would not have produced them, and says so: most adjustment
speeds are calibrated, the value-added price is a markup the Australian
data do not clearly support, several open-economy responses lie outside
the class’s ranges, against comparators that are not always like for
like, the full model-consistent regime uses a simplified recursion, and
the model has not been shown to forecast better than simple benchmarks.
What it offers is a coherent, fully documented laboratory for
conditional policy analysis in three expectation regimes, with the
identification status of each result and the disclosures that bear on it
stated beside it. The archived levels model from which it was ported,
and the economics of each of its blocks, are recorded in
Appendix <a href="#app:reference" data-reference-type="ref"
data-reference="app:reference">21</a>.

# The PAC Framework

This appendix collects the mathematical derivations that underlie the
Polynomial Adjustment Cost (PAC) equations in AUSPAC.
Section <a href="#sec:pac_cost" data-reference-type="ref"
data-reference="sec:pac_cost">13.1</a> states the cost function and the
decision rule it implies.
Section <a href="#sec:pac_weights" data-reference-type="ref"
data-reference="sec:pac_weights">13.2</a> derives the present-value
weights and states the $`+1`$ coefficient restriction.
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
analytical $`\kappa`$ form of three of its blocks, the iterative OLS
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
growth-neutrality loading of its own in four hosts. In consumption that
loading also subtracts the coefficient of the host’s labour-income
growth leg, which in MCE reads effective-labour growth with no
reference, so the leg supplies its share of trend growth on the no-shock
path as well as on a step in trend growth; R0 and HY keep the leg in gap
form. In R0 and HY the expectation forecasts the trend and belief
components only, while the error correction closes on the live target,
which in three hosts adds level terms the expectation does not forecast:
the capital-stock gap in business investment, the dwelling-stock term in
dwelling investment, and the household stocks and net foreign wealth in
consumption.

## Cost function and decision rule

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
operator. The first-order (Euler) condition with respect to $`y_t`$
links $`y_t`$ to its own lags, to the target and to expected future
changes in $`y`$. Selecting the stable solution of that condition
eliminates the leads and yields the PAC decision rule, written in
error-correction form,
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
data-reference="eq:pac_foc">[eq:pac_foc]</a> follow from the solved
problem. For order $`m=1`$ (a cost on the first difference only, so that
the rule has no momentum lags) the Euler equation
of <a href="#eq:pac_cost" data-reference-type="eqref"
data-reference="eq:pac_cost">[eq:pac_cost]</a> has the characteristic
polynomial
$`\beta b_1\lambda^2 - (1 + b_1 + \beta b_1)\lambda + b_1 = 0`$, whose
roots are a stable $`\lambda \in (0,1)`$ and $`1/(\beta\lambda)`$.
Selecting the stable root gives $`a_0 = 1-\lambda`$ and
``` math
\begin{equation}
\label{eq:pac_di}
d_i = a_0\,\big[\beta(1-a_0)\big]^{i}, \qquad i = 0,1,2,\ldots,
\end{equation}
```
so the weight on current target growth is the error-correction speed
itself, and later weights decline at the discount $`\beta(1-a_0)`$. For
$`m>1`$ the rule has $`m-1`$ momentum lags and the weights combine the
$`m`$ stable roots of a polynomial of degree $`2m`$: they are no longer
a single geometric sequence, and Dynare’s PAC tools compute them from
the speed, the lags and $`\beta`$ .[^10] Writing
$`\omega \equiv \sum_{i \ge 0} d_i`$ for the total weight on expected
target growth, the depth-one
weights <a href="#eq:pac_di" data-reference-type="eqref"
data-reference="eq:pac_di">[eq:pac_di]</a> give
$`\omega = a_0/[1-\beta(1-a_0)]`$.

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
so that the expectation of the composite carries a unit coefficient. In
R0 and HY that composite is the forecast part of the target, its trend
and belief components, not the whole live target, which in business
investment, dwelling investment and consumption also carries level terms
that enter the error correction only; growth neutrality is a separate
condition (Section <a href="#sec:pac_gn" data-reference-type="ref"
data-reference="sec:pac_gn">13.3</a>). Imposing rather than freely
estimating the restriction preserves the expectation-channel IRFs, which
are the primary object of policy interest: a freely fitted forward
weight is neither theory-consistent, policy-invariant, nor
growth-neutral.

Under *VAR-based expectations* (the reference’s REGIME$`=0`$ and the
model of record’s R0), expectations are formed from the state vector
$`X_{t-1}`$ of the insulated belief VAR, whose companion matrix is
$`\Phi`$, so the forecast of $`X_{t+i}`$ is $`\Phi^{i+1} X_{t-1}`$. When
target growth is an element of the state, picked out by the selector
$`e_{y^*}`$, substituting the depth-one
weights <a href="#eq:pac_di" data-reference-type="eqref"
data-reference="eq:pac_di">[eq:pac_di]</a>
into <a href="#eq:pac_pvop" data-reference-type="eqref"
data-reference="eq:pac_pvop">[eq:pac_pvop]</a> and summing the geometric
series gives
``` math
\begin{equation}
\label{eq:pac_pv_closeform}
\mathcal{PV}_t(\Delta y^{*}) = \sum_{i \ge 0} d_i\,e_{y^*}^{\prime}\,\Phi^{i+1}\,X_{t-1}
  = a_0\,e_{y^*}^{\prime}\,\Phi\,(I - \delta\Phi)^{-1}\,X_{t-1},
  \qquad \delta \equiv \beta(1-a_0),
\end{equation}
```
convergent when $`\delta\cdot\max|\mathrm{eig}(\Phi)| < 1`$. When the
state holds the target’s level rather than its growth, the forecasts are
differenced before they are summed, and for $`m>1`$ the weights are not
geometric; Dynare’s PAC tools treat both cases . Evaluating the row
vector that multiplies $`X_{t-1}`$ at the estimated companion yields the
$`h`$-vector documented in
Section <a href="#sec:pac_hvec" data-reference-type="ref"
data-reference="sec:pac_hvec">13.6</a>. In the reference the vector was
evaluated once and frozen as a literal; in the model of record Dynare
evaluates the same object for each component of each host’s composite
target, with the form of the sum set by the component’s kind
(Section <a href="#sec:dd_expectations_pac" data-reference-type="ref"
data-reference="sec:dd_expectations_pac">3.2</a>).

The reference’s estimation code evaluated a different operator,
$`PV_z \equiv (I-\chi\Phi)^{-1}\chi\Phi = \sum_{h \ge 1}(\chi\Phi)^h`$,
at the root $`\chi`$ of the footnote above. It carries neither the
prefactor $`a_0`$ nor the discount $`\beta(1-a_0)`$
of <a href="#eq:pac_pv_closeform" data-reference-type="eqref"
data-reference="eq:pac_pv_closeform">[eq:pac_pv_closeform]</a>, so it is
the reference’s estimation device, not the present value defined
by <a href="#eq:pac_pvop" data-reference-type="eqref"
data-reference="eq:pac_pvop">[eq:pac_pvop]</a>.
Table <a href="#tab:chi_pv" data-reference-type="ref"
data-reference="tab:chi_pv">[tab:chi_pv]</a> records the reference’s
$`\chi`$ values and convergence checks of this operator for its five
fitting blocks, reproduced from the independent MATLAB verification
(`verify_pac_chi_pv.m`). The operator matches the truncated geometric
sum $`\sum_{h \ge 1}(\chi\Phi)^h`$ to machine precision (worst case
$`9.4 \times 10^{-16}`$) in every block. That check compares two
evaluations of the same one-based operator; it does not test the
operator’s timing or scaling against the
weights <a href="#eq:pac_di" data-reference-type="eqref"
data-reference="eq:pac_di">[eq:pac_di]</a>. The model of record’s
counterpart is the mint reproduction test: its six minting units
reproduce the reference’s frozen loadings bit for bit on the reference’s
own companions, worst absolute difference below $`10^{-16}`$
(`auspac/blocks/step5_belief_layer_report.txt`). That test checks the
port of the loadings; their derivation from the decision rule rests on
Dynare’s implementation.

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
data-reference="sec:pac_hvec">13.6</a>), so the loadings in this table,
which come from the estimation operator $`PV_z`$, differ from those
literals both in companion vintage and in operator; the reproduction
result concerns $`PV_z`$ only. Consumption $`\chi=0.010`$ is not an
unconstrained root: the iterative loop’s raw momentum-lag estimate
($`-0.12`$) was held at the lower bound $`0.010`$ of its clamp, the
forward weight $`\omega`$ is set to zero, and with $`\omega=0`$ the
smaller root of the reference’s polynomial equals the lag coefficient.
The employment $`\chi`$ re-solve finds $`0.3680`$ from the
characteristic polynomial, matching the stored value to three decimal
places. The geometric-sum column compares two evaluations of the same
one-based operator; it is not a test against the
weights <a href="#eq:pac_di" data-reference-type="eqref"
data-reference="eq:pac_di">[eq:pac_di]</a>. The verification code is at
`archive/gates/verify_pac_chi_pv.m`.

## Growth-neutrality correction

On the balanced growth path the decision variable $`y_t`$ grows at the
same rate $`g`$ as its target $`y^*_t`$, and the lagged gap
$`y^{*}_{t-1} - y_{t-1}`$ is zero, so the error-correction term drops
out. For the decision
rule <a href="#eq:pac_foc" data-reference-type="eqref"
data-reference="eq:pac_foc">[eq:pac_foc]</a> to be satisfied identically
on that path, the momentum-lag and forward-looking coefficients must sum
to unity:
``` math
\begin{equation}
\label{eq:pac_gn}
\sum_{k=1}^{m-1} a_k + \omega = 1,
\end{equation}
```
where $`\omega = \sum_{i \ge 0} d_i`$ is the total weight on expected
target growth. The error-correction speed $`a_0`$ does not enter; it is
written $`b_0`$ below, as in the block tables. Since the coefficients do
not in general satisfy <a href="#eq:pac_gn" data-reference-type="eqref"
data-reference="eq:pac_gn">[eq:pac_gn]</a>, a correction term
``` math
\begin{equation}
\label{eq:pac_gn_term}
\mathrm{GN} \equiv 1 - \sum_{k=1}^{m-1} a_k - \omega
\end{equation}
```
is added to the short-run equation as a coefficient on the deterministic
trend-growth rate $`\Delta\bar{y}^{*}`$, so that the BGP identity is
restored exactly.[^11] In practice the correction term multiplies the
trend growth rate of the target ($`\Delta\bar{c}^{*}`$,
$`\Delta\bar{n}^{*}`$, etc.) rather than a free residual, so it adds no
free parameter. It leaves the adjustment around the balanced growth path
unchanged only where the trend growth it multiplies does not respond to
shocks. Where the trend component itself moves, the correction carries
part of the response: in the model of record the market-hours trend nets
non-market employment, which moves with public spending; the non-mining
investment trend reads the accumulated capital stock; the market-price
trend reads the wage level; and the consumption trend reads households’
potential income.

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

In the archived reference three blocks (housing investment, non-mining
business investment and non-mining employment) used the growth-neutral
analytical $`\kappa`$ form rather than a frozen literal for their
VAR-side expectation, and the growth-neutrality condition was enforced
through the computed gain:
``` math
\begin{equation}
\label{eq:pac_kappa}
\kappa_{pac} = \frac{b_0(1-\rho_{aux})}{1-(1-b_0)\beta_{pac}\rho_{aux}},
\end{equation}
```
where $`\rho_{aux}`$ is the persistence of the block’s auxiliary
target-state equation and $`\beta_{pac}=0.98`$ is the shared PAC
discount factor. The expectation term is $`\kappa_{pac}(X - \hat{y})`$,
where $`X`$ is the long-run value of the block’s auxiliary target and
$`\hat{y}`$ the target state. The gain scales this forecast term; the
term vanishes in the long run only if the auxiliary gap $`X - \hat{y}`$
closes, and its vanishing does not by itself establish that the
capital-stock gap closes, which also requires a stable system and a
long-run investment flow consistent with the desired stock. For
non-mining business investment, $`b_0=0.096`$, $`\rho_{ib,aux}=0.694`$,
and $`\beta_{pac}=0.98`$ give $`\kappa_{pac,ib} = 0.0763`$ (as computed
in `au_pac.mod`). For housing investment, $`b_0=0.5397`$,
$`\rho_{ih,aux}=0.699`$, and $`\beta_{pac}=0.98`$ give
$`\kappa_{pac,ih} = 0.2373`$. The model of record has no $`\kappa`$
form: all six hosts carry minted expectations of their composite
targets.

## Iterative OLS algorithm

The PAC short-run
equation <a href="#eq:pac_sr_compact" data-reference-type="eqref"
data-reference="eq:pac_sr_compact">[eq:pac_sr_compact]</a> contains
$`\mathcal{PV}_t(\Delta y^{*})`$ as a generated regressor: in the
reference it is a function of $`\chi`$, which is itself a function of
the estimated momentum-lag coefficients $`a_k`$ and of $`\omega`$. This
creates a dependence between the regressors and the parameters that
rules out a single-step OLS estimation. The archived reference resolved
this loop by iterative OLS:

1.  For the block in question, construct a block-specific auxiliary
    VAR(1) carrying the block’s target state and the relevant
    belief-companion states. Seed the PAC coefficients $`a_0`$, $`a_k`$,
    and $`\omega`$ at their reference values.

2.  Solve the reference’s root polynomial (the footnote to
    equation <a href="#eq:pac_di" data-reference-type="eqref"
    data-reference="eq:pac_di">[eq:pac_di]</a>) for $`\chi`$, the
    smallest real root in $`(0,1)`$.

3.  Evaluate the operator $`PV_z = (I-\chi\Phi)^{-1}\chi\Phi`$ at the
    companion $`\Phi`$, take its row for the target-growth state
    ($`e_{y^*}^{\prime}PV_z`$) and apply that row to each quarter’s
    state vector $`X_{t-1}`$ to form the regressor series
    $`\mathcal{PV}_t(\Delta y^{*})`$; where the state holds the target’s
    level, its forecasts are differenced first.

4.  Subtract the structural PV terms — each at coefficient $`+1`$ for
    the demand-gap terms, or at $`-\sigma_{ces}`$ for user-cost terms —
    from the left-hand side.

5.  Regress the adjusted left-hand side on the remaining regressors (own
    lags, contemporaneous gap terms, COVID dummies) by OLS. Retain the
    freely estimated $`a_0`$, $`a_k`$ and the residual standard
    deviation.

6.  Update $`\chi`$ from the new coefficients and repeat from step 2.

7.  Iterate to convergence: $`\|\beta^{(k)} - \beta^{(k-1)}\|_{\infty} <
      10^{-4}`$.

In the reference the iterative loops of four of the five fitting blocks
(VA price, consumption, housing investment, employment) converged
numerically in 3–22 iterations. Numerical convergence is not
identification. The consumption loop converged only with damping and
with its momentum lag held at the lower bound of its clamp, and its
forward weight is set to zero, so its fit identifies the
error-correction speed conditional on those constraints, not the lag.
The model of record carries the clamped consumption lag ($`0.010`$)
unchanged, since its consumption block has no native estimator, but no
$`\chi`$: its loadings are minted from its companion, the speed, the lag
and the discount. The business investment block converged onto its
parameter clamps, a deeper rejection signal documented in
Section <a href="#sec:pac_busrej" data-reference-type="ref"
data-reference="sec:pac_busrej">13.7</a>.

The reference’s per-block artefacts under
`data/pac_blocks/results_*.txt` are the source of truth for every
reference coefficient quoted in this paper. As a robustness check, three
estimation-side variants accompanied the iterative OLS results. First,
Dynare’s native `pac.estimate.nls` routine was applied to the same block
auxiliary VARs and data for three blocks (consumption, employment and
housing investment). NLS moved the ECM speeds by at most $`0.006`$ from
the iterative-OLS estimates ($`|\Delta b_0| \le 0.006`$) and kept them
in $`(0,1)`$ without the bound on the speed binding; it also returned
the negative, insignificant consumption momentum lag that the iterative
loop had clamped. The comparison held the block-VAR present-value
regressors fixed at the values computed from the iterative loop’s
converged $`\chi`$, so it tests the estimator of the speeds and lags,
not the $`\chi`$ machinery (`data/pac_blocks/nls/`). Second, Newey–West
HAC $`t`$-statistics (Bartlett kernel,
$`L = \lfloor 4(N/100)^{2/9} \rfloor`$) changed no significance
classification from heteroskedasticity-robust standard errors, with the
largest widening in the export speed ($`t`$: 4.6 to 3.6, still strongly
significant; `results_hac_tstats.txt`). Third, pre-COVID (to 2019:Q4)
re-runs showed all parameters stable within 0.4 standard errors, with
the one disclosed instability in the export ECM speed (rising from 0.37
to 0.56, 2.3 standard errors, when border-closure quarters are excluded;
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
  + b_0\,\Delta y^{*}_t,
\end{equation}
```
where $`\mathrm{pac}^{y}_t \equiv \mathcal{PV}_t(\Delta y^*)`$ and the
coefficient $`(1-b_0)\beta_{pac}`$ is derived from the firm’s cost
parameters, not freely estimated.[^12]
Equation <a href="#eq:pac_mce_rec" data-reference-type="eqref"
data-reference="eq:pac_mce_rec">[eq:pac_mce_rec]</a> is the forward form
of the present value in the depth-one decision rule, with the
weights <a href="#eq:pac_di" data-reference-type="eqref"
data-reference="eq:pac_di">[eq:pac_di]</a>, and it differences the full
target, trend included. For a rule without momentum lags it holds
exactly at each date under perfect foresight (or model-consistent
expectations). For a rule with momentum lags it is not the higher-order
PAC expectation, whose weights combine several roots
(Section <a href="#sec:pac_weights" data-reference-type="ref"
data-reference="sec:pac_weights">13.2</a>); it is then a shortcut.

#### Growth neutrality of the recursion.

Because the recursion differences the full target, a permanent rise
$`g`$ in target growth reaches it, and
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
data-reference="eq:pac_gn_term">[eq:pac_gn_term]</a>. The correction
makes the implemented one-lead rule growth-neutral; it does not turn the
recursion into the higher-order PAC expectation of a host with momentum
lags.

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
Because the model’s hosts have between one and three momentum lags, the
recursion is a shortcut to Dynare’s native order-$`m`$ MCE form on the
mint’s components; the difference is measured by substitution along the
solved MCE paths and carried as a caveat
(Section <a href="#sec:dd_expectations_regimes" data-reference-type="ref"
data-reference="sec:dd_expectations_regimes">3.3</a>; disclosure 9).

#### In the archived reference.

The reference’s full-MCE regime replaced all six of its PAC expectations
— consumption, VA price, housing investment, non-mining business
investment, non-mining employment and mining investment — by recursions
of the form <a href="#eq:pac_mce_rec" data-reference-type="eqref"
data-reference="eq:pac_mce_rec">[eq:pac_mce_rec]</a>, each at the
block’s own speed and on the change of the block’s own target, written
$`\hat{y}^{*}`$, whatever the block’s depth in
Table <a href="#tab:pac_blocks" data-reference-type="ref"
data-reference="tab:pac_blocks">[tab:pac_blocks]</a>. The order $`m=1`$
here is that of the recursion; it is not the table’s depth column. For
non-mining business investment and housing investment, the MCE recursion
took $`\hat{y}^* = \ln\ell^{eff,cyc} - \sigma_{nm}\,\widehat{rKB}`$ (the
user-cost-adjusted effective-labour target) and
$`\hat{y}^* = \ln\ell^{eff,cyc}`$ respectively, each a cyclical target
that returns to zero in the long run. The recursion was *hand-rolled* —
written as an explicit Dynare forward-looking equation rather than as a
native `pac_expectation()` block — because a contemporaneous
$`\Delta\ln y^*`$ trend target is architecturally disallowed in the
native Dynare PAC-trend treatment: the native block requires the trend
component to be declared separately, whereas the reference’s target
conflated cyclical and trend contributions into a single exogenous
state.

Under the reference’s full-MCE regime (REGIME$`=1`$) all six recursions
were live jumpers. Together with the three financial PV objects
($`pv_i`$, $`pv_{i,uip}`$, $`pv_{r,lh,gap}`$) and the income and
unemployment PVs ($`pv_{yh}`$, $`pv_{u,gap}`$) they make eleven
forward-looking variables, and the Blanchard–Kahn condition counted
eleven explosive roots against them, with $`\max|\mathrm{eig}|=2.22`$.
Under its HYBRID (REGIME$`=2`$) only the three financial PV objects
($`pv_i`$, $`pv_{i,uip}`$, $`pv_{r,lh,gap}`$) were forward; the PAC
recursions and the income/unemployment PVs remained VAR-based, with
three explosive roots against three forward-looking variables,
$`\max|\mathrm{eig}|=1.09`$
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

In the archived reference’s production (VAR) regime the present
value <a href="#eq:pac_pvop" data-reference-type="eqref"
data-reference="eq:pac_pvop">[eq:pac_pvop]</a>, in Dynare’s form
(equation <a href="#eq:pac_pv_closeform" data-reference-type="eqref"
data-reference="eq:pac_pv_closeform">[eq:pac_pv_closeform]</a> at depth
one), was evaluated once at the frozen belief companion $`\Phi`$ and
written verbatim into `au_pac.mod` as a linear combination of lagged
belief states. The resulting coefficient row vectors are the
*$`h`$-vectors*:
``` math
\begin{equation}
\label{eq:hvec_def}
\mathrm{pac\_expectation}_t
  = h_0 + \mathbf{h}^{\prime}\,z_{t-1},
\end{equation}
```
where $`z_{t-1}`$ is the vector of lagged belief states and $`h_0`$ is a
constant. Six $`h`$-vectors were generated for the reference: for
consumption (`h_pac_c`), housing investment (`h_pac_ih`), non-mining VA
price (`h_pac_pQ_nm`), non-mining employment (`h_pac_n_nm`), non-mining
business investment (`h_pac_ib_nm`), and mining business investment
(`h_pac_ib_m`). Three of them (consumption, VA price and mining
investment) were live in the VAR and hybrid regimes; the housing,
non-mining business investment and employment blocks ran the $`\kappa`$
form <a href="#eq:pac_kappa" data-reference-type="eqref"
data-reference="eq:pac_kappa">[eq:pac_kappa]</a> instead, and their
vectors were regenerated with the others as dormant records. Each
literal in `au_pac.mod` had between 20 and 23 lagged-state slots,
spanning the four cyclical sector gaps ($`\hat{y}^{nm}`$, $`\hat{q}^m`$,
$`\hat{y}^{nmk}`$, $`\hat{y}^{dw}`$), the belief policy-rate, inflation,
unemployment, US-gap and FX states, the price legs ($`\pi^Q`$,
$`\pi^m`$, $`\Delta\ln p^{com}`$), and each block’s own realised
target-projection state. Not every slot carried a non-zero loading: the
mining vector, for example, loaded only four of its slots.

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
investment, non-mining business investment and employment vectors were
documentation only: the *live* REGIME$`=0`$ expectation for these blocks
used the analytical $`\kappa`$ growth-neutral form
<a href="#eq:pac_kappa" data-reference-type="eqref"
data-reference="eq:pac_kappa">[eq:pac_kappa]</a> rather than the frozen
literal. The two are not equivalent: the $`\kappa`$ form reads only the
block’s own target state and the drivers of its auxiliary target
equation, with fixed coefficients, not the companion forecast of the
whole belief state, so those columns of
Table <a href="#tab:hvectors" data-reference-type="ref"
data-reference="tab:hvectors">[tab:hvectors]</a> do not reproduce the
expectations that ran. Second, its consumption $`h`$-vector was
evaluated net of the persistent potential-output anchor
$`(\ln Q^N_{cyc} - \ln Q^N_g - \phi_{fo}\,w^m_{qn}\ln Q^N_{m,cyc})/s^{inc}_{dom}`$
(a growth-neutrality fix applied after the regeneration step; the
divisor is the domestic-income normalisation of
Section <a href="#sec:c_target" data-reference-type="ref"
data-reference="sec:c_target">[sec:c_target]</a>, carried so that the
netting matches the $`\hat{c}`$ base term for term). The netting was
textual only: the own-target-lag loading $`h^{c}_{\hat{c},1}`$ of the
frozen literal was exactly zero after the pure-cointegration target of
Section <a href="#sec:c_target" data-reference-type="ref"
data-reference="sec:c_target">[sec:c_target]</a>, so the term was
multiplied by zero and the netting did not affect the expectation that
ran. Table <a href="#tab:hvectors" data-reference-type="ref"
data-reference="tab:hvectors">[tab:hvectors]</a> prints a selection of
the slots, and it comes from an earlier belief-companion vintage than
the frozen literals in `au_pac.mod`: several of its entries differ from
those literals, among them the consumption own-target-lag entry
($`0.0465`$), which is zero in the frozen literal. The table documents
the structure of the vectors, not the coefficients that ran. Its units
are the reference’s: there the unemployment gap $`\hat{u}`$ is a
fraction-class log employment deviation, in which one percentage point
is $`0.01`$, so the non-mining business-investment column’s $`0.1630`$
on $`\hat{u}_{t-1}`$ adds about $`0.0016`$ to the expectation term per
point of unemployment, in a column the reference’s live equation did not
use.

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

Four of the reference’s five PAC blocks gave admissible fits on
Australian data under the imposed $`+1`$ restriction. Business
investment alone gave no usable fit in the structural PAC form — on both
the aggregate non-dwelling GFCF series and on the cleaner ex-mining
(non-mining-market) reconstruction introduced by the industry split.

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
substitution elasticity (estimated; `au_pac.mod` line 1050).[^13] The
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
$`b_0=1.606`$ ($`t=4.64`$), outside the unit interval in which a PAC
speed lies, so the gap would be more than closed each quarter; large
momentum lags $`b_1=0.830`$ and $`b_2=0.561`$; and a wrong-signed
accelerator $`b_3=-0.828`$ ($`t=-0.58`$, $`N=121`$), with $`R^2=0.183`$
(`results_business_inv_nm.txt`). The fitted error-correction equation is
not itself explosive: with both lags its roots lie inside the unit
circle, and the adjustment oscillates. The aggregate series is weaker
still ($`R^2 \approx 0.09`$, no valid $`\chi`$ root;
`results_business_inv.txt`). These are comparisons of fit across the
reference’s estimation runs, not a statistical test of the four
restrictions: the v3-A estimate is quoted here without its standard
error, no restricted counterpart of v3-A on the same series, sample and
target is reported, and the missing root on the aggregate fit shows the
restricted form to be inadmissible there rather than testing it. An
alternative-target test replacing the value-added gap with a
commodity-augmented terms-of-trade target
($`q_{AU} = q + 0.18\ln\mathrm{ToT}`$) produces a lead coefficient near
zero ($`-0.11`$) and does not rescue the structure. Neither component of
AU business investment satisfies the strict restriction: the mining leg
because it is supply- and commodity-driven with no domestic rate
sensitivity (the rate-term OLS coefficient is insignificant, $`t=0.90`$,
and wrong-signed), and the non-mining leg because these fits do not
support the forward-looking decision rule.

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
mining ECM, which carried no direct interest-rate term (speed
$`b_{0,ibm}=0.1269`$, the negative of the coefficient on the lagged
deviation of mining investment from its trend, whose $`t`$-statistic is
$`-2.51`$; capacity ratchet $`\kappa^m_{qk}=0.51`$), the AU-sized shock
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
(`auspac/ported/CURRENT_IRF_PINS.txt`). That is an aggregate response;
it does not isolate the investment rate channel. The Australian fits
explain why the deep parameters were imported, but they do not show that
the channel was weak: the simulation kept the restricted form, with its
$`+1`$ and $`-\sigma_{nm}`$ present-value loadings, so the reference’s
monetary response cannot be attributed to omitting the restriction.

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
regimes’ variants). Residuals are the `res_` exogenous: on history they
carry what an equation does not explain, and in simulation they are zero
unless a scenario sets them. A few identities and accumulation laws
carry one as well (the statistical discrepancy of expenditure GDP among
them), which reconciles them with the published accounts on history. The
block’s economics are summarised before its equations;
Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>–<a href="#sec:dd_fiscal_monetary" data-reference-type="ref"
data-reference="sec:dd_fiscal_monetary">10</a> discuss them.

## CONSUMPTION (36 equations)

Household consumption (`AU_HH_COR`, total consumption, imputed and paid
rent included) is a PAC host error-correcting to a composite target:
permanent income (`AU_HH_OCOR_L`, an I(1) trend in logs with the private
domestic potential income `AU_HH_YPOT` behind it: potential output net
of the foreign-owned mining share; government spending is not netted
from it, so a temporary fiscal shock does not lower permanent income),
the income ratio (non-property disposable income over household
potential, `AU_YH_RATIO`, through `AU_PV_YH`; rows A1 and HH3, so the
income-tax gap acts through disposable income and its own present-value
leg `au_c_pvtax` is carried at zero), the rate gap and the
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
(B35) `AU_HH_IFA = AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+AU_HH_IFT/4+(AU_HH_IFA(-1)-X_AU_HHIREF)*au_hh3_on*(1/(1+au_g_y/100)-1/(1+au_hh_g))`\
(B36) `AU_HH_HA = AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4+(AU_HH_HA(-1)-X_AU_HHHREF)*(1/(1+au_g_y/100)-1/(1+au_hh_g))*au_hh3_on*(1-au_hh_dep)`\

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

Mining investment (`AU_IB_M`) error-corrects to a single level target
`AU_IB_M_O`: a constant plus the cash-flow term (the non-rent share of
the Australian-dollar commodity price `AU_PCOM_AUD_L`, which carries the
real exchange rate and the US-dollar cross-rate wedge) plus effective
labour. The target is one component of kind `dl`, so its single
expectation forecasts the target’s future changes; the loading minted on
the target is applied to a narrower expression, the cash-flow term
without effective labour, the cross-rate wedge and the legs of the
equilibrium real exchange rate other than its direct commodity-trend
part. Short-run legs read the growth of the Australian-dollar commodity
price and the lagged gap between the target and the mining capital
stock.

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

Firms choose total hours: market total hours (`AU_L_MKT`, market heads
times hours per worker) error-correct to `AU_L_O` (trend market hours)
plus the belief component `AU_L_HAT`, which reads the current and lagged
non-mining market demand gap, scaled to the sector by its value-added
weight, and trend population growth (its real-wage leg is carried at
zero; its expectation forecasts the component’s changes); three momentum
lags and short-run legs on the level and the change of the non-mining
demand gap; the error-correction speed and the first lag are calibrated
and the two deeper lags are carried from the earlier equation in heads.
Hours per worker (`AU_H_GAP`) follow the output gap and market heads
(`AU_N_MKT`) are the residual, total hours divided by trend hours and
hours per worker. Public and other employment follow their outputs;
total employment, participation and the unemployment identity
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

The nominal wage (`AU_W`) grows with lagged wage growth, the official
inflation-target path, lagged consumer-price inflation (indexation) and
trend productivity growth, and reads unemployment through the wage
Phillips term `AU_PV_U` (the lagged unemployment gap); both real-wage
correction terms, on the level of the real wage `AU_RW_L` and on its
change, are carried at zero, because the real-wage relation is enforced
on the price side; a mining spill-over leg reads mining-investment
growth net of its trend.

<div class="flushleft">

(B103) `diff(log(AU_W)) = au_w_pac_L1*diff(log(AU_W(-1)))+(au_pi_ss+AU_PITAR_DEV)*au_w_anchor/100+diff(log(AU_PQ(-1)))*au_w_index+diff(AU_PROD_LAB)*au_w_prod_sr-au_w_kappa*AU_PV_U/100-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W`\
(B104) `AU_RW_L = AU_PQ_O-log(AU_PQ_NM)`\
(B105) `AU_W_O = res_AU_W_O+au_wage_tar_const+log(AU_PQ_NM(-1))*au_w_hom+au_w_prod_tr*AU_PROD_LAB(-1)`\
(B106) `AU_PV_U = AU_U_GAP(-1)*0.02000000000000002/100`\

</div>

## PRICES (68 equations)

The non-mining value-added price (`AU_PQ_NM`) error-corrects to
`AU_PQ_O`, the markup over trend unit labour cost (the wage over trend
labour productivity) net of lagged capital deepening, plus the belief
component `AU_PQ_HAT`, which reads the wage-inflation gap with the
lagged output, rate, inflation and unemployment gaps (its expectation
forecasts its changes, kind `dl`); short-run legs read the deviation of
the inflation target, the lagged real-exchange-rate term, the non-mining
demand gap (calibrated) and the change in the user cost, while the
direct wage-inflation-gap leg is carried at zero. `AU_PQ_NM_CYC` is a
separate object, the cumulated excess of value-added inflation over the
official target, used in relative prices. The CPI and the other
deflators are built downstream of the VA deflator with import-price and
energy/food/rent legs. Mining wage inflation (`AU_PI_W_M`) is a
reporting series read by no equation; its spill-over regressor is not
de-drifted, so on the balanced path it stands slightly above aggregate
wage inflation.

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

Exports have three parts. Non-resource exports (`AU_X_NR`) error-correct
on their gap to a target driven by world demand, the real exchange rate
and a linear share trend held at its last value on the projection
(`AU_XNR_TR`); farm exports (`AU_X_AG`) follow farm output; resource
exports (`AU_X_RES`) follow mining output net of its domestic use, an
input-output identity; the terms of trade enter through the
commodity-price block.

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
`AU_GOV_DEBT_RES` is a reporting tracker, the cumulated resource-revenue
gap without interest or the stabiliser’s return to households, read by
no equation; the resource sub-account the stabiliser acts on is
separate. The sector property-income flows (`AU_YF_*`) are reporting
series too.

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
(B232) `AU_YF_F = AU_I_F_GAP*au_w_F_ss/100-AU_TAU_F_GAP`\
(B233) `AU_YF_G = AU_I_G_GAP*au_w_G_ss/100`\
(B234) `AU_YF_H = AU_I_H_GAP/100*(-(au_w_F_ss+au_w_G_ss+au_w_N_ss))+AU_TAU_F_GAP+AU_TAU_N_GAP+AU_TAU_G_GAP`\
(B235) `AU_YF_N = AU_I_N_GAP*au_w_N_ss/100-AU_TAU_N_GAP`\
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
inflation gap and unemployment gap; the 10-year rate adds a term
premium. The real exchange-rate gap adjusts partially towards the
negative of the discounted expected real interest differential with the
United States (`AU_PV_FRB`, in gap form, listed with the derived objects
at the end of this appendix), with a commodity-cycle term and an
autoregressive risk premium (`AU_S_PREM`); `AU_S_BAR` is the equilibrium
component of the total real exchange rate. The earlier UIP-type law,
with its direct equilibrium-rate, inflation and external-position terms,
is kept behind a switch that is off; the UIP present value
`AU_PV_I_UIP`, `AU_PV_PID` and `AU_RUX` feed only that branch. The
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

Equations added by the joint model’s build that belong to no single
block file: the exchange-rate present value the gap law reads
(`AU_PV_FRB`) and the switched-off UIP branch’s partners (`AU_PV_PID`,
`AU_RUX`); the legs of the equilibrium real exchange rate (`AU_PCIB_L`,
`AU_PCDV_L`, `AU_ABS_L`, `AU_PDS`, `AU_FEERW_L`, `AU_SEI_L`, `AU_SPR`)
and the policy rule’s systematic part `AU_I_SYS`; the trading gain
`AU_TGAIN`, the foreign-owner and external-account auxiliaries, and a
few reference-netted gaps and accounting identities. The PAC hosts’
expectation terms (`pe_*`) and composite targets are listed in their
host blocks, and the growth-neutrality corrections are terms of the host
equations.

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
| `au_fr_rho` | 0.775 | PORTED | new |
| `au_em_lk` | 0.98 | CALIBRATED | new |
| `au_sp_rho` | 0.3544026773 | ESTIMATED-AU | new |
| `au_pd_on` | 0 | TYPED/SWITCH | new |
| `au_pd_theta` | 1.06434 | CALIBRATED | new |
| `au_wd_on` | 0 | TYPED/SWITCH | new |
| `au_wd_theta` | 0.100268 | CALIBRATED | new |
| `au_em_s` | 1 | TYPED/SWITCH | new |
| `au_ru_on` | 1 | TYPED/SWITCH | new |
| `au_ru_k` | 0.028125 | CALIBRATED | new |
| `au_em_on` | 1 | TYPED/SWITCH | new |
| `au_em_a` | 0 | RESTRICTION | new |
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
| `au_binv_k` | 0.75 | CALIBRATED | new |
| `au_inv_kn_on` | 1 | TYPED/SWITCH | new |
| `au_inv_kn` | 1 | RESTRICTION | new |
| `au_uipus_on` | 1 | TYPED/SWITCH | new |
| `au_uip_us_x` | -0.09745761857 | DERIVED-FROM-ESTIMATE | new |
| `au_gk_on` | 1 | TYPED/SWITCH | new |
| `au_cwg_on` | 1 | TYPED/SWITCH | new |
| `au_dwi_on` | 1 | TYPED/SWITCH | new |
| `au_w_sav_d` | 0.1329176963 | CALIBRATED | new |
| `au_ihk_on` | 1 | TYPED/SWITCH | new |
| `au_ih_k` | 1.5 | CALIBRATED | new |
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
| `au_pcib_rho` | 0.944 | CALIBRATED | new |
| `au_ga_on` | 0 | TYPED/SWITCH | new |
| `au_ga_theta` | 2.15959 | CALIBRATED | new |
| `au_ga_rho` | 0.9 | CALIBRATED | new |
| `au_ga_sh` | 0.2233 | CALIBRATED | new |
| `au_gn_on` | 1 | TYPED/SWITCH | new |
| `au_gn_rho` | 0.95 | ESTIMATED-AU | new |
| `au_gm_on` | 1 | TYPED/SWITCH | new |
| `au_rkb_wcash` | 0.25 | CALIBRATED | new |
| `au_c_tgm` | 0 | RESTRICTION | new |
| `au_dwei_on` | 1 | TYPED/SWITCH | new |
| `au_cty_on` | 1 | TYPED/SWITCH | new |
| `au_ctw_on` | 0 | TYPED/SWITCH | new |
| `au_tgm_res` | 0.5146111235 | CALIBRATED | new |
| `au_tgm_on` | 1 | TYPED/SWITCH | new |
| `au_c_tg` | 1 | RESTRICTION | no |
| `au_tg_res` | 0.2196231544 | LAUNCH/NORMALISATION | yes |
| `au_tg_rp0` | 0.8451402223 | LAUNCH/NORMALISATION | yes |
| `au_nlive` | 1 | TYPED/SWITCH | no |
| `au_n_mkt_w` | 1 | RESTRICTION | no |
| `au_n_rw` | 0 | RESTRICTION | yes |
| `a_yh_u` | 0 | TYPED/SWITCH | yes |
| `a_yh_y` | 0 | TYPED/SWITCH | yes |
| `alpha_c_wb` | 0.18 | PORTED | no |
| `alpha_tau` | 0.05 | PORTED | no |
| `au_a3_nem` | 0.1762 | PORTED | no |
| `au_a_d2y_to` | 0.1 | PORTED | no |
| `au_a_to_ph` | 0.5 | PORTED | no |
| `au_a_to_r` | 0.5 | PORTED | no |
| `au_a_to_stamp` | 1.5 | PORTED | no |
| `au_alpha_bG_y` | 0 | RESTRICTION | yes |
| `au_alpha_fw_i` | 0 | RESTRICTION | yes |
| `au_alpha_fw_y` | 0.1 | PORTED | no |
| `au_alpha_h_y` | 0.09126630135 | CALIBRATED | yes |
| `au_alpha_i_us` | 1.5 | CALIBRATED | yes |
| `au_alpha_lev_y` | 0.4971 | PORTED | no |
| `au_alpha_lfp_u` | -0.15 | PORTED | no |
| `au_alpha_pg` | 0.8311605313 | CALIBRATED | yes |
| `au_alpha_ph_hd` | 0.5245542775 | CALIBRATED | yes |
| `au_alpha_ph_r` | -0.47 | CALIBRATED | yes |
| `au_alpha_ph_y` | 0 | PORTED | no |
| `au_alpha_pib` | 0.3009848206 | ESTIMATED-AU | yes |
| `au_alpha_pih` | 0.4215209066 | ESTIMATED-AU | yes |
| `au_alpha_tr_payg` | 0 | RESTRICTION | yes |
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
| `au_beta_pih_m` | 0 | RESTRICTION | yes |
| `au_binv_df` | 0.7762 | UNCLASSIFIED | new |
| `au_binv_hat_w` | 1 | TYPED/SWITCH | no |
| `au_binv_kacc` | 0 | RESTRICTION | yes |
| `au_binv_scale` | 1 | TYPED/SWITCH | no |
| `au_binv_tar_const` | -4.902499194 | LAUNCH/NORMALISATION | yes |
| `au_c_dep` | 0 | RESTRICTION | yes |
| `au_c_dsr` | 0 | RESTRICTION | yes |
| `au_c_pvtax` | 0 | RESTRICTION | new |
| `au_c_share_sav` | 0.826 | PORTED | no |
| `au_c_trwb` | 0 | RESTRICTION | yes |
| `au_c_tw_i` | -0.01145584726 | CALIBRATED | no |
| `au_c_tw_i_live` | -0.01145584726 | CALIBRATED | no |
| `au_c_tw_pi` | 0.01145584726 | UNCLASSIFIED | no |
| `au_c_tw_pi_live` | 0.01145584726 | UNCLASSIFIED | no |
| `au_c_tw_yh` | 1 | TYPED/SWITCH | no |
| `au_c_w` | 0.1 | CALIBRATED | yes |
| `au_ces_alpha` | 0.35 | PORTED-BY-VALUE (unverified) | no |
| `au_ces_gamma_l` | -2.46984952 | LAUNCH/NORMALISATION | yes |
| `au_ces_kl0_nm` | -0.8506122986 | LAUNCH/NORMALISATION | yes |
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
| `au_cit_ygap` | 0 | RESTRICTION | yes |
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
| `au_ecm_pac_binv` | 0.07 | CALIBRATED | yes |
| `au_ecm_pac_consumption` | 0.12 | CALIBRATED | yes |
| `au_ecm_pac_g` | 0.05 | PORTED | no |
| `au_ecm_pac_ih` | 0.15 | ESTIMATED-AU | yes |
| `au_ecm_pac_l` | 0.3 | CALIBRATED | new |
| `au_ecm_pac_m` | 0.1515060431 | ESTIMATED-AU | yes |
| `au_ecm_pac_mining` | 0.03 | CALIBRATED | yes |
| `au_ecm_pac_pq` | 0.05 | CALIBRATED | yes |
| `au_ecm_pac_w` | 0 | RESTRICTION | yes |
| `au_ecm_pac_x` | 0.1853035248 | ESTIMATED-AU | yes |
| `au_ecm_xag` | 0.1017583881 | ESTIMATED-AU | new |
| `au_ecm_xres` | 0.7221887069 | ESTIMATED-AU | yes |
| `au_elsqmt_launch` | 9.052780035 | LAUNCH/NORMALISATION | yes |
| `au_en_ecm` | 0.0317 | PORTED-BY-VALUE (unverified) | no |
| `au_en_omega` | 0.3656 | PORTED-BY-VALUE (unverified) | no |
| `au_en_rho` | 0.1518 | PORTED-BY-VALUE (unverified) | no |
| `au_eta_xm` | 1 | PORTED | no |
| `au_exp_tar_const` | 3.225367193 | LAUNCH/NORMALISATION | yes |
| `au_fisc_tar_const` | -1.6743985 | LAUNCH/NORMALISATION | yes |
| `au_food_ecm` | 0.0695 | PORTED-BY-VALUE (unverified) | no |
| `au_food_omega` | 0 | RESTRICTION | no |
| `au_food_rho` | 0.3667 | PORTED-BY-VALUE (unverified) | no |
| `au_fw_vb` | -0.08938 | CALIBRATED | new |
| `au_fw_ve` | -0.23128 | CALIBRATED | new |
| `au_g_c` | 0.5536810776 | CALIBRATED | yes |
| `au_g_g` | 0.5536810776 | CALIBRATED | yes |
| `au_g_ib` | 0.5536810776 | CALIBRATED | yes |
| `au_g_ih` | 0.5536810776 | CALIBRATED | yes |
| `au_g_km` | 0.5536810776 | CALIBRATED | yes |
| `au_g_m` | 0.5536810776 | CALIBRATED | yes |
| `au_g_pac_L1` | 0 | RESTRICTION | no |
| `au_g_pop` | 0.35 | PORTED | no |
| `au_g_share` | 1 | TYPED/SWITCH | no |
| `au_g_x` | 0.5536810776 | CALIBRATED | yes |
| `au_g_y` | 0.5536810776 | CALIBRATED | yes |
| `au_gamma_m_e_w` | -0.01499178591 | LAUNCH/NORMALISATION | yes |
| `au_gamma_m_ne_w` | -0.7935240865 | LAUNCH/NORMALISATION | yes |
| `au_gamma_yed_w` | 0.3 | PORTED | no |
| `au_gosm_y0` | 0.05219352991 | LAUNCH/NORMALISATION | yes |
| `au_gstpt_lr` | 1 | RESTRICTION | new |
| `au_gstpt_sr` | 0.3994415053 | ESTIMATED-AU | new |
| `au_hh_cor_pac_L1` | 0.01 | PORTED-BY-VALUE (unverified) | no |
| `au_hh_ypot` | 1 | TYPED/SWITCH | no |
| `au_hrs_scale` | 1 | TYPED/SWITCH | new |
| `au_hrs_tar_const` | 0.00436612734 | LAUNCH/NORMALISATION | new |
| `au_hyst_lam` | 0 | PORTED | no |
| `au_i_ss` | 1.0491 | PORTED | no |
| `au_ib_m_kgap` | 0.05497476689 | ESTIMATED-AU | new |
| `au_ib_m_pac_L1` | 0.1969039487 | ESTIMATED-AU | yes |
| `au_ib_m_pcom_sr` | 0.3152772322 | ESTIMATED-AU | yes |
| `au_ib_nm_pac_L1` | 0.33 | PORTED | no |
| `au_ib_nm_pac_L2` | 0.11 | PORTED | no |
| `au_ibm_cf_load` | 1.9898 | PORTED | no |
| `au_ibm_leff` | 1 | TYPED/SWITCH | no |
| `au_ig_tar_const` | 0.2514800509 | LAUNCH/NORMALISATION | yes |
| `au_ih_ceg` | 0.5481 | PORTED | no |
| `au_ih_dy` | 0 | TYPED/SWITCH | no |
| `au_ih_hat_i` | -0.015613472 | CALIBRATED | yes |
| `au_ih_hat_pi` | 0.015613472 | CALIBRATED | yes |
| `au_ih_hat_rho` | 0.699 | PORTED | no |
| `au_ih_hat_w` | 1 | TYPED/SWITCH | no |
| `au_ih_hat_y` | 0.301 | PORTED | no |
| `au_ih_pac_L1` | 0.2 | ESTIMATED-AU | yes |
| `au_ih_pop` | 1 | PORTED | no |
| `au_ih_ygap_sr` | 0.2179 | PORTED | no |
| `au_imp_tar_const` | -0.5089133768 | LAUNCH/NORMALISATION | yes |
| `au_iss_dom` | 1.0491 | PORTED-BY-VALUE (unverified) | no |
| `au_iss_us` | 0.625 | PORTED-BY-VALUE (unverified) | no |
| `au_kappa_debt` | 0.2016 | CALIBRATED | yes |
| `au_kappa_dsr_d2y` | 0.05 | PORTED | no |
| `au_kappa_fw` | 0.5129 | CALIBRATED | yes |
| `au_kappa_ib_y` | 0.06 | PORTED | no |
| `au_kappa_ihq` | 0 | RESTRICTION | yes |
| `au_kappa_lev_bbb` | 0.0191 | PORTED | no |
| `au_kappa_lev_lb` | 0.0115 | PORTED | no |
| `au_kappa_nwy` | 0.6887 | LAUNCH/NORMALISATION | new |
| `au_kappa_ph` | 0.6887 | CALIBRATED | yes |
| `au_kappa_pi_us` | 0.0131 | PORTED | no |
| `au_kappa_qh` | 1 | TYPED/SWITCH | no |
| `au_kappa_qk_g` | 0.1079 | PORTED | no |
| `au_kappa_qk_m` | 0.51 | PORTED | no |
| `au_kappa_wG_stab` | 0.25 | PORTED | no |
| `au_kappa_xq` | 0.24 | PORTED | no |
| `au_km_tgap_c` | -3.672111189 | LAUNCH/NORMALISATION | new |
| `au_l_dpop_rho` | 0.5579 | PORTED | new |
| `au_l_dy` | 0.2313605527 | CALIBRATED | new |
| `au_l_hat_pop` | 1 | PORTED | new |
| `au_l_hat_rho` | 0.743 | PORTED | new |
| `au_l_hat_w` | 1 | TYPED/SWITCH | new |
| `au_l_hat_y` | 0.257 | PORTED | new |
| `au_l_pac_L1` | 0.4 | CALIBRATED | new |
| `au_l_pac_L2` | -0.0048 | PORTED | new |
| `au_l_pac_L3` | 0.0201 | PORTED | new |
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
| `au_m9b_lvl` | -97.21662599 | LAUNCH/NORMALISATION | new |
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
| `au_mnio_xnr` | 0.059702 | LAUNCH/NORMALISATION | yes |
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
| `au_od_rent` | 0.8115301169 | LAUNCH/NORMALISATION | no |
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
| `au_phi_w_pdw` | 0 | RESTRICTION | yes |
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
| `au_pq_hat_gst` | 0 | RESTRICTION | yes |
| `au_pq_hat_i` | -0.021 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_pi` | 0.007 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_rho` | 0.334 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_tw` | 0.01 | CALIBRATED | no |
| `au_pq_hat_u` | -0.021 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_w` | 0.4367 | PORTED-BY-VALUE (unverified) | no |
| `au_pq_hat_y` | 0.043 | CALIBRATED | no |
| `au_pq_pac_L1` | 0.5943476024 | ESTIMATED-AU | yes |
| `au_pq_pitar` | 0.3752382219 | LAUNCH/NORMALISATION | new |
| `au_pq_rer` | 0.001299961195 | LAUNCH/NORMALISATION | yes |
| `au_pq_uck_sr` | 0.001878 | UNCLASSIFIED | no |
| `au_pq_ulc_sr` | 0 | RESTRICTION | yes |
| `au_pq_ygap_sr` | 0.09 | CALIBRATED | yes |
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
| `au_qm_els0` | 9.052780035 | LAUNCH/NORMALISATION | yes |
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
| `au_rho_wlth` | 0 | RESTRICTION | yes |
| `au_rho_wm` | 0.7056 | PORTED | no |
| `au_rho_wnmk` | 0.1957 | PORTED | no |
| `au_rho_ynm` | 0.3 | PORTED | no |
| `au_rhoh_star` | 0.9 | PORTED-BY-VALUE (unverified) | no |
| `au_rkb_ar_L1` | 0.8907411806 | CALIBRATED | yes |
| `au_rkb_cgk` | 0.1077947513 | LAUNCH/NORMALISATION | yes |
| `au_rkb_cit` | 0.386137525 | LAUNCH/NORMALISATION | yes |
| `au_rkb_fisher` | 0.1092588194 | LAUNCH/NORMALISATION | yes |
| `au_rkb_i10y` | 0.1092588194 | CALIBRATED | yes |
| `au_rkb_rpk` | 0.2702962675 | LAUNCH/NORMALISATION | yes |
| `au_rpk_launch` | -0.06072054804 | LAUNCH/NORMALISATION | yes |
| `au_rs0` | 0.2681693475 | LAUNCH/NORMALISATION | yes |
| `au_s_crent` | 0.217552 | PORTED | no |
| `au_s_div_cst` | 0.129752 | PORTED | no |
| `au_s_div_gds` | 0.138829 | PORTED | no |
| `au_s_div_svc` | 0.731419 | PORTED | no |
| `au_s_fw` | 0.0625 | PORTED | no |
| `au_s_mom` | 0.2371980233 | ESTIMATED-AU | new |
| `au_s_nfa` | 0 | CALIBRATED | yes |
| `au_s_pi` | 0 | RESTRICTION | yes |
| `au_s_rent_m` | 0.5 | PORTED | no |
| `au_s_rho` | 0.775 | PORTED | no |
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
| `au_tau_gst_y` | 0 | RESTRICTION | yes |
| `au_taylor_pi_r` | 0.08154120483 | DERIVED-FROM-ESTIMATE | yes |
| `au_taylor_rho` | 0.92 | CALIBRATED | yes |
| `au_taylor_u_r` | -0.0273056 | CALIBRATED | no |
| `au_theta_dem` | 0 | PORTED | no |
| `au_theta_feer` | 0.5894640047 | CALIBRATED | no |
| `au_theta_fw` | 0.05 | PORTED | no |
| `au_theta_kq` | 0.8255384615 | PORTED | no |
| `au_theta_nfa` | 0.0118 | LAUNCH/NORMALISATION | yes |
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
| `au_vnm_y0` | 0.06270199599 | LAUNCH/NORMALISATION | yes |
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
| `au_w_kappa` | 917.0283153 | LAUNCH/NORMALISATION | yes |
| `au_w_m` | 0.23 | PORTED | no |
| `au_w_m_e` | 0.07890413636 | UNCLASSIFIED | yes |
| `au_w_m_ne` | 0.9210958636 | UNCLASSIFIED | yes |
| `au_w_nm_g` | 0.577098 | PORTED | no |
| `au_w_pac_L1` | 0.14 | CALIBRATED | yes |
| `au_w_prod_sr` | 0.86 | LAUNCH/NORMALISATION | yes |
| `au_w_prod_tr` | 1 | TYPED/SWITCH | no |
| `au_w_qn_ag` | 0.0213 | PORTED | no |
| `au_w_qn_m` | 0.118 | PORTED | no |
| `au_w_qn_nm` | 0.583 | PORTED | no |
| `au_w_qn_nmk` | 0.1849 | PORTED | no |
| `au_w_rw_gap` | 0 | RESTRICTION | yes |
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
| `au_wm_e` | 0.07890413636 | UNCLASSIFIED | yes |
| `au_wm_ne` | 0.9210958636 | UNCLASSIFIED | yes |
| `au_wqn_m` | 0.118 | PORTED | no |
| `au_x_do` | 0.3007012749 | ESTIMATED-AU | new |
| `au_x_fx` | 0 | RESTRICTION | yes |
| `au_x_pac_L1` | -0.2213160293 | ESTIMATED-AU | yes |
| `au_x_qm_leff` | 0.49 | UNCLASSIFIED | no |
| `au_x_us` | 0 | RESTRICTION | yes |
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
| `bc_w_qn_ag` | 0.0213 | PORTED | no |
| `bc_w_qn_dw` | 0.0928 | PORTED | no |
| `bc_w_qn_m` | 0.118 | PORTED | no |
| `bc_w_qn_nm` | 0.583 | PORTED | no |
| `bc_w_qn_nmk` | 0.1849 | PORTED | no |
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
| `h_pac_mining_constant` | -0.004981641225 | MINTED | yes |
| `h_pac_mining_var_AU_DPCOM_lag_1` | 0.01677259331 | MINTED | yes |
| `h_pac_mining_var_AU_IB_M_O_lag_1` | -0.03 | MINTED | yes |
| `h_pac_mining_var_AU_PCOM_BAR_lag_1` | 0.023459742 | MINTED | yes |
| `h_pac_mining_var_AU_PCOM_GAP_lag_1` | 0.01096463158 | MINTED | yes |
| `h_pac_mining_var_AU_S_GAP_lag_1` | 5.979505898e-05 | MINTED | new |
| `h_pac_pq_component1_constant` | 0.002344356671 | MINTED | yes |
| `h_pac_pq_component1_var_AUX_DIFF_10_lag_1` | -0.0008458053928 | MINTED | yes |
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
| `h_pac_pq_component2_constant` | 0.0001037438883 | MINTED | yes |
| `h_pac_pq_component2_var_AUX_DIFF_10_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component2_var_AU_DPCOM_lag_1` | 0.0014732861 | MINTED | yes |
| `h_pac_pq_component2_var_AU_G_GAP_lag_1` | 0.0009391929329 | MINTED | yes |
| `h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1` | 0 | MINTED | no |
| `h_pac_pq_component2_var_AU_I_GAP_lag_1` | -0.001276661234 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PIBAR_lag_1` | -0.0002139743515 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PIW_GAP_lag_1` | 0.003044666768 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PI_GAP_lag_1` | 0.001888862708 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PI_M_lag_1` | 4.79841302e-05 | MINTED | yes |
| `h_pac_pq_component2_var_AU_PQ_HAT_lag_1` | -0.04828414593 | MINTED | yes |
| `h_pac_pq_component2_var_AU_QM_GAP_lag_1` | 0.002808905861 | MINTED | yes |
| `h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1` | -2.509214805e-05 | MINTED | yes |
| `h_pac_pq_component2_var_AU_S_GAP_lag_1` | 9.415139097e-06 | MINTED | yes |
| `h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1` | 0 | MINTED | yes |
| `h_pac_pq_component2_var_AU_U_GAP_lag_1` | 0.0001565964797 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1` | 0.005609451836 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1` | 0.002263636518 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_NM_lag_1` | 0.01427096957 | MINTED | yes |
| `h_pac_pq_component2_var_AU_YHAT_US_lag_1` | 1.402485678e-05 | MINTED | yes |
| `pac_binv_component1_pac_growth_neutrality_correction` | 0.08783032192 | MINTED | yes |
| `pac_consumption_component1_pac_growth_neutrality_correction` | 0.125050508 | MINTED | yes |
| `pac_ih_component1_pac_growth_neutrality_correction` | 0.05688005887 | MINTED | yes |
| `pac_l_component1_pac_growth_neutrality_correction` | -0.003449176901 | MINTED | new |
| `pac_mining_pac_growth_neutrality_correction` | 0.2689186513 | MINTED | yes |
| `pac_pq_component1_pac_growth_neutrality_correction` | 0.03147395546 | MINTED | yes |
| `phi_fo_w_qn_m` | 0.0826 | UNCLASSIFIED | no |
| `rho_ib_aux_w` | 0.694 | PORTED | no |
| `rho_tau_PAYG` | 0.7761518513 | ESTIMATED-AU | yes |
| `rho_yh_aux` | 0.9636 | UNCLASSIFIED | yes |
| `sigma_nm_w` | -0.2169037814 | UNCLASSIFIED | no |
| `w_iad_c` | 0.5146111235 | PORTED-BY-VALUE (unverified) | no |
| `w_iad_e_c` | 0.795634385 | PORTED | no |
| `w_iad_e_g` | 0.07818227667 | PORTED | no |
| `w_iad_e_ibm` | 0.01042874207 | LAUNCH/NORMALISATION | no |
| `w_iad_e_ibnm` | 0.03923193444 | LAUNCH/NORMALISATION | no |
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
(ABS 5302) — we use Original data. Year-ended growth forms,
Hodrick–Prescott filtering and level cointegration limit the influence
of residual seasonality on relationships in levels and year-ended
changes, but not on the one-quarter changes that several equations read;
the treatment of the consumer price series, which enter as quarterly
inflation, is set out in
Section <a href="#app:data:flags" data-reference-type="ref"
data-reference="app:data:flags">17.4</a>.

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
PAC hosts’ full-sample native nonlinear least-squares fits, which the
block reports print beside the carried values, use 1996:Q2–2026:Q2 (121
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
effective lower bound beside it. Several of the fits that select or
check a carried coefficient use a sample other than the host’s
full-sample window, and the block reports or their evidence files print
each: the dwelling host’s speed profile and its accelerator check, and
the value-added price host’s fit for its momentum lag, exclude
2020:Q1–2021:Q4; the consumption host-frame regressions run on
1997:Q4–2026:Q2 with one dummy for each quarter of 2020–21; and the
business-investment demand coefficient that is carried is significant
only when those quarters are included.

The residuals are inverted on 1996:Q4–2026:Q2, the longest span on which
every model variable has a complete history, and the baseline is
launched at the last quarter of that span, 2026:Q2. A complete history
is not a direct quarterly observation of every series: several histories
are constructed, as described below and in
Section <a href="#app:data:vintage" data-reference-type="ref"
data-reference="app:data:vintage">17.3</a>, and in the four quarters
after the latest annual benchmark (June 2025) the quarterly industry
investment series and the sector deflators are extrapolated on their
quarterly indicators and the capital stocks accumulate that investment,
so the launch state and the investment equations’ latest observations
rest partly on those extensions. Quarterly mining and non-mining
business investment are temporal disaggregations of ABS 5204’s annual
investment by industry (GFCF by Industry, Table 64), by the proportional
first-difference Denton–Cholette method with ABS 5625 (Private New
Capital Expenditure) as the quarterly indicator. The capital stocks are
perpetual inventories of quarterly investment that equal ABS 5204’s
published net capital stocks (Table 63) at every June benchmark, 29 in
all, the adjustment within each year being a constant depreciation
wedge. Industry input–output bridge weights are calibrated from the
2021–22 ABS 5209 Input–Output tables (the latest reference year
available at estimation).

House-price data are spliced: the ABS 6416 Residential Property Price
Index for the weighted average of eight capital cities
(series `A83728455L`) provides the level from 2003:Q3 to 2021:Q4, when
the ABS discontinued the quarterly RPPI. After 2021 the series is
extended on the growth of the ABS 6432 mean price of residential
dwellings (`A83728647F`). The mean price is an average over the whole
dwelling stock, so it moves with the composition of the stock as well as
with prices, and the extension is not the same measure as the index it
continues. How sensitive the house-price law’s estimates, and the launch
values of the house-price gap and its change, are to that change of
measure has not been measured. Before 2003:Q3 the level is back-chained
on the quarterly growth of the BIS residential property price index for
Australia (nominal, series `Q:AU:N:628`, from 1970:Q1), the one
Australian series not taken from the ABS or the RBA, because neither
publishes a quarterly national house-price index over that span.[^14]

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

The Australian output gap is log expenditure GDP less CES potential, in
which efficiency is a least-squares broken deterministic trend (breaks
in 2002Q2 and 2008Q3, with a pandemic level shift) of the efficiency
implied by inverting the CES at actual inputs, not a filter; the
trend-growth deviation is a filter construct; and neither is a download.
The NAIRU is a two-sided Hodrick–Prescott trend ($`\lambda=10^{5}`$) of
the unemployment rate; the history of the unemployment gap is the
observed rate less that trend. The rate filtered and the rate observed
are the same series, the ABS Labour Force Survey’s seasonally adjusted
unemployment rate (the quarterly mean of the monthly ABS 6202 series);
the OECD harmonised rate in the series inventory is an input of the
feature reference and is not read.

Several histories are constructed by the pipeline so that they measure
the model’s own concept:

- *Sector prices and nominal value added.* The market sector’s
  value-added deflator is ABS 5204’s annual current-price value added,
  benchmarked by the proportional first-difference Denton–Cholette
  method on ABS 5206 quarterly volumes. Within each published financial
  year the quarterly path of the market, non-market and dwelling
  deflators is interpolated on a domestic indicator (the domestic final
  demand deflator for the market sector, the government consumption
  deflator for the non-market sector, CPI rents for dwellings) rather
  than on the GDP deflator, whose within-year path carries the mining
  terms of trade; the mining and agricultural deflators are interpolated
  on the RBA’s non-rural and rural commodity price indices in Australian
  dollars. The sector price indices are re-based to the ABS reference
  year found from the published implicit price deflators. Each sector’s
  nominal value added therefore matches the published financial-year
  totals; its quarterly profile within the year is interpolated on the
  indicators above, the quarters past the last published benchmark are
  extrapolated, and the re-basing fixes only the scale.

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
  trade-weighted index. That price level is not sourced separately: it
  is recovered from the two indices and the Australian consumer price
  index (the nominal index times the CPI, over the real index), and its
  history is taken net of a trend at the steady-state foreign inflation
  rate.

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
up to the rounding of its re-referencing. Their quarterly changes are
used without further seasonal adjustment, in estimation, in the CPI
aggregate and at the launch. Tested for a fixed quarterly pattern over
the estimation sample, headline CPI inflation and food inflation show
none that is significant, while electricity and gas inflation show a
strong one. The energy price law’s coefficients are carried from the
feature reference, and re-fitting the law with quarterly dummies barely
moves them, so the pattern sits in the law’s historical residual, the
launch quarter’s included, rather than in its coefficients; the
estimated energy leg of the consumption deflator also barely moves when
quarterly dummies are added. The pattern therefore bears on the
projection’s launch state, through energy and so headline inflation,
but, to first order, not on responses reported as deviations from a
no-shock path, in which the residuals are common to both paths.

Second, the source files do not all end in the same quarter. The launch
files reach 2026:Q2. The mining and dwelling investment, labour and
price inputs that feed the business user cost may end a quarter earlier,
and the user-cost regression then ends a quarter before the other
blocks’ samples; in the 2026Q2 vintage they reach 2026:Q2, and the
regression uses 1995:Q1–2026:Q2. Some inputs end earlier and are carried
flat from their last observation to the launch quarter: the household
balance-sheet gaps (net worth, from the ABS 5232 accounts, and the
debt-to-income and financial-asset ratios, from RBA table E2), the
land-tax and stamp-duty rates on the residential stock, and the
government’s net lending and net financial position (ABS 5232) from
2025:Q4; and the housing-turnover gap from 2026:Q1, the last quarter of
the dwelling transfers that is complete. Their values in the quarters to
the launch are therefore assumptions, not data. The consumption target
reads the net-worth gap as a historical reference, so in 2026:Q1 and
2026:Q2 that reference is the 2025:Q4 value.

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
denominator, files of unrecorded provenance, a corrupt download). Those
flags describe the reference’s estimators: a search of the tree finds no
file of the model of record, and no builder of the inputs it reads, that
takes an observation from a series under the trend, mislabelled-income,
unrecorded-provenance or corrupt-download flags, and the generated data
dictionary lists none of them as read. The household ratios the pipeline
forms itself, the net-worth, debt-service and deposit-income ratios, are
formed on seasonally adjusted gross disposable income (`A2302939L`), and
the debt-to-income and financial-asset ratios are the RBA’s published
table E2 ratios on its own income measure; none is formed on the
mislabelled total gross income or on Trend income; the NAIRU is filtered
from the ABS unemployment rate, not from the OECD harmonised rate;
export and import volumes are the seasonally adjusted ABS 5206 series,
and nothing is read from the OECD extract that the corrupt-download note
concerns; and house prices before 2003 follow the BIS residential
property price index described in
Section <a href="#app:data:sample" data-reference-type="ref"
data-reference="app:data:sample">17.2</a>, not the long history of
unrecorded origin in the table. The note that the balance-of-payments
stocks are not consumed does not apply to the model of record, which
reads ABS 5302 for the history of net foreign assets. The flags do bear
on some carried coefficients: the model of record carries coefficients
that the reference’s estimators fitted, some of them on flagged inputs,
and which carried coefficients rest on a flagged input has not been
traced. One candidate is the long-run housing-demand loading of the
house-price law, which is held at the reference’s long-run value and so
at an estimate made on the reference’s house-price history. The series
the model of record reads, with their sources, spans and readers, are
those of the generated data dictionary.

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
data-reference="app:data:flags">17.4</a> above. In the ABS 5204 workbook
the builders read, the all-industries net capital stock (`A2422574C`) is
column 113 and the dwellings net capital stock (`A2422532F`) column 103,
counting from zero. The table’s capital-stock panel gives these two
series the audit’s locators, 103 and 79, which are wrong: column 103
holds the dwellings stock and column 79 public administration and
safety; the housing panel’s column 103 for the dwellings stock is right.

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
in 2026:Q3. On the projection every residual is set to zero except the
add-factors that re-base the projection at the launch (as in ECB-MC’s
operational mode), which the next paragraph lists; exogenous trend
drivers (population, labour supply, efficiency and world demand)
extrapolate at their measured drifts, and each quarter is solved as a
system of nonlinear equations given the past. Expectations are the
belief layer’s own forecasts, formed by the insulated belief VAR and the
PAC expectation vectors, so R0 has no forward variables and no terminal
condition. Where an expectation stands for a live equation it reads that
equation’s own variables (the ten-year and uncovered-interest-parity
present values read the live policy-rate gap), so that R0 and MCE differ
in how expectations are formed and not in what they are expectations of.

The baseline closes the distances the data leave at the launch rather
than letting the first quarters of a projection absorb them. The target
of each real demand component (household consumption, mining, non-mining
business and dwelling investment, non-resource and farm exports,
imports, and public consumption and investment) carries a constant
add-factor equal to the component’s average distance from its target
over the last 12 quarters of history, less the launch output gap, which
is removed from all of them uniformly. The price laws whose histories
are published deflators (business and dwelling investment, the three
export prices, CPI food and non-fuel imports) are re-based so that each
starts at its own target; the fuel price is not, because its launch
quarter carries a genuine spike that the law should reverse. The real
exchange-rate gap is held at its launch value with the hold decaying at
0.92 a quarter, the employment target carries a launch add-factor
decaying at 0.9 a quarter, and the relative price of capital goods in
the user cost is measured from its launch level. No other behavioural
equation carries an add-factor, so the labour market, the other prices,
the policy rate and the exchange rate beyond its decaying hold follow
the model’s own dynamics. Separately, the price add-factors that value
nominal expenditure at the ABS deflators and the sector output
add-factors that hold the value-added partition to its history are held
at their launch values on the projection
(Sections <a href="#sec:dd_prices_deflators" data-reference-type="ref"
data-reference="sec:dd_prices_deflators">8.2</a>
and <a href="#sec:dd_supply_sectors" data-reference-type="ref"
data-reference="sec:dd_supply_sectors">4.4</a>); they are valuation and
measurement terms, not residuals of the deflator laws or of any
behavioural equation. Three steady-state scalars are then calibrated, at
every change to the model, so that the no-shock path ends at a zero
output gap, a zero unemployment gap and a zero non-mining demand gap at
$`T=200`$: a uniform shift of every real demand target, an add-factor on
the employment target and a shift of the level of non-mining market
potential. On the version of the model described here they lower every
real demand target by 2.7 per cent, lower the employment target by 0.05
per cent and raise market potential by 0.3 per cent. The three zero gaps
at $`T=200`$ are therefore targets of this calibration, not evidence
that the no-shock path converges; the shock-response and long-run tests
below score deviations from that path, not its end point. Every scenario
and every forecast in this paper is produced in this mode unless its
regime is named.

#### MCE and HY (perfect foresight).

The full model-consistent regime (MCE) and the hybrid regime (HY) are
generated from the same joint model by `auspac/model/build_joint_mce.m`
and solved as perfect-foresight problems over $`T=200`$ quarters:
Dynare’s stacked Newton solver on the whole path, called through
`pf_solve_auspac.m` (MCE) and the ramp solver `pf_solve_ramp.m` (HY),
each with a per-equation fallback. In HY the forward-looking objects are
those of the financial markets: the ten-year yield gap is the average of
the policy-rate and neutral-rate paths over 40 quarters from the current
one, and the discounted expected real interest differential that the
exchange-rate law reads is a forward recursion,
equation <a href="#eq:dd_trade_pvfrb" data-reference-type="eqref"
data-reference="eq:dd_trade_pvfrb">[eq:dd_trade_pvfrb]</a> (the
generated files also carry forward recursions for the switched-off
uncovered-interest-parity branch’s policy-rate and inflation
differentials, which no live equation reads); the behavioural hosts keep
their belief expectations. MCE makes these forward as well and, in
addition, each PAC host’s expectation, the income present value and the
expected inflation in the household and dwelling targets.

The terminal condition is derived once at $`2T=400`$ as a fixed point of
the model’s own drift (two iterations, the last moving it by
$`4\times10^{-7}`$) and held fixed in every shocked and unshocked run.
It sets the value of each PAC host’s forward expectation in the quarter
after the horizon, and that value is taken from the no-shock path and
not adjusted after a permanent shock, with one exception: in the
long-run test’s permanent inflation-target arm the value-added price
host’s terminal expectation is shifted, in closed form, by the change in
its target’s drift. The forward present values take their own fixed
point on the solved path in that quarter: the income present value
equals the solved income ratio, the uncovered-interest-parity present
value equals the settled policy-rate differential, and the exchange
rate’s expected real-spread sum equals its settled flow discounted. Only
the present value of the inflation differential is set to zero there.
Every other variable that enters with a lead beyond the horizon (the
policy-rate path in the ten-year yield’s 40-quarter average among them)
is held at its own value in the last solved quarter of each run. These
terminal values therefore follow the shocked path. A flat initial guess
diverges under the model’s trend growth, so the no-shock path is reached
by a 50-quarter ramp. The no-shock path of each regime is solved on its
own baseline and every published forward result is a deviation from it:
the forward no-shock level is not a forecast. A conditioned path is
imposed either as announced at launch and fully believed, or as a
sequence of one-quarter surprises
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
(for consumption, less the loading of its wage-bill growth leg, which in
MCE reads the growth of effective labour itself rather than its
deviation from the no-shock path and so supplies that share of trend
growth on every path), so that it grows with its anchor on a balanced
path. Consumption, mining investment, non-mining business investment and
dwelling investment carry it; the price host carries the same
coefficient on the deviation of the inflation target, which makes it
homogeneous in the target; the employment host carries none, because its
trend nets non-market employment off trend employment and the term would
read a cyclical movement. The hybrid regime keeps the hosts’ belief
expectations.

## What is tested

Every change to the model is certified on a battery. The full battery
runs every wall below; a light battery, used for single changes between
full batteries, asserts that the estimation-side walls hold and that the
no-shock path and every standard shock solve in R0, MCE and HY, and
regenerates and reads the class table, but does not re-run the long-run
probe or the horizon test. The model of record was certified on a light
battery with the forward-regime walls W1 to W3e run on it as well, so
the figures below for those walls are its own; the long-run and horizon
figures, including the long-run pass count, are those of the most recent
full battery, a few changes earlier, and have not been repeated on the
model of record. Three reads cited below come from earlier versions of
the model still: the roots of the backward map and the seven further R0
arms were measured some weeks before the most recent full battery, and
the shock-scale ladder some weeks before that.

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
debt account), and none loads on a gap or a rate that another equation
reads. The map is read in the coordinates in which the model carries its
variables, with prices and wages in levels. The price level’s own root,
one plus the baseline’s quarterly inflation rate, is the mode under
which a proportional shift of the price level persists, as it does after
a temporary shock; the read names only each root’s largest eigenvector
loadings, so it does not show how the wage level and the other nominal
levels load on that root, and it is not a test of nominal neutrality.
The stability evidence for R0 is measured reversion and long-run
neutrality. The long-run probe solves eighteen arms in each of the three
regimes to $`T=200`$ and scores each variable’s level at $`T`$ against
its required value and against its level 40 quarters earlier (a row
inside tolerance but still moving fails). The required value depends on
the shock and the variable, and some variables are reported without
being scored. After a permanent 1 per cent rise in population,
participation, trend hours per head or labour efficiency, potential and
actual GDP, the capital stocks, business, dwelling and public
investment, public consumption and non-market output must move one for
one, and after a permanent one-point fall in the NAIRU they must move by
the implied rise in employment. Employment in heads must move with them
after the population, participation and NAIRU shocks and must not move
after the hours and efficiency shocks. Every gap, inflation rate and
interest rate must return to baseline, and unemployment to the new
NAIRU. Two real-wage measures are scored. The real wage relative to
trend labour productivity, the term on which the wage equation
error-corrects, must be unchanged in every supply arm. Compensation per
employee deflated by the non-mining value-added price must be unchanged
after the population, participation and NAIRU shocks and must rise one
for one after the efficiency shock; after the hours shock it is reported
and not scored, because trend productivity per employee includes hours
per head. Household consumption and imports are reported and not scored
when the shock falls on the home economy alone, and are scored, with
exports, when world demand moves with population or efficiency. A
permanent rise in the inflation target must raise inflation and the
nominal policy rate by the same amount and leave the real levels, the
gaps and the real policy rate unchanged; the price and wage levels are
reported and not scored. After a temporary shock the real levels, both
real-wage measures, the real exchange rate, exports, the capital–output
ratio, the output gap, the non-mining market demand gap, the
unemployment rate and its gap, and the ratios of net foreign assets and
government net worth to GDP must return to baseline, within a tolerance
scaled to the row’s peak response; the price and wage levels, inflation
and the policy rate are reported and not scored, because a temporary
shock may leave the price level permanently shifted. The permanent
world-demand and commodity-price arms are reported only. Of the 1,119
scored rows, 1,032 pass. The target arm passes in all three regimes. In
the permanent supply arms every scored row passes except those of two
variables. The non-mining business capital stock falls short of its
required move in every regime in the population, participation, hours,
efficiency and NAIRU arms, by 7 to 11 per cent of that move (it ends
0.90 to 0.93 per cent higher after a 1 per cent shock, against a
tolerance of 0.05 percentage points), and settles within tolerance when
world demand moves with the supply shock. Exports after the joint
efficiency and world-demand arm end 1.06 per cent higher in R0 and HY.
The remaining failures are rows after temporary shocks, 19 in R0, 19 in
MCE and 32 in HY. Each failing row is pinned and disclosed, and a new
failure stops the battery. Seven further R0 arms that the class table
does not carry (a transitory commodity-price rise, a farm harvest, the
mining gap and trend, the bulk-price wedge, the world farm price and a
trend-growth ramp) are read, not walled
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
terminal condition’s fixed point; (iii) horizon insensitivity, the MCE
consumption response to the transitory policy-rate shock at $`T=200`$
against $`2T=400`$ over the first 100 quarters, wall $`10^{-3}`$
relative (measured $`6\times10^{-6}`$), which is not run in HY or on a
permanent shock; (iv) guess independence (wall W1): two solves of the
no-shock path from independent starting paths agree to
$`7\times10^{-13}`$ against a wall of $`10^{-8}`$; (v) reversion of the
forward expectation states (W2): after the transitory policy-rate shock
each of the six PAC hosts’ forward expectations falls late in the
horizon to less than a hundredth of its peak (the slowest to
$`3\times10^{-3}`$ of it); (vi) permanence (W3): a permanent 10 per cent
rise in the commodity-price trend stays in the level, flat and
undiminished.

#### Growth neutrality of the forward targets (W3e).

A permanent shock to a level must not change a growth rate permanently.
The wall solves the permanent commodity-price arm and its control at
$`T=320`$, measures the deviation of each PAC host’s target growth in
three late windows (around quarters 100, 150 and 200), and estimates the
rate at which it decays. For each window it takes the largest absolute
deviation from the start of that window to the end of the last one; the
ratio of each envelope to the one before it, 50 quarters earlier, is
converted to a rate per quarter, and the larger of the two rates is
scored. A deviation that settles at a non-zero value therefore reads a
rate of one. A host passes at a rate up to 0.99288 (a half-life of 97
quarters); between that and 0.999 it is a warning, printed and
disclosed; at or above 0.999 it fails, unless its late deviation is
below a materiality floor of $`10^{-4}`$ of the shock a quarter. On the
model of record four hosts pass (mining investment, non-mining business
investment, dwelling investment and market hours, at rates of 0.973 to
0.992); the market price host is a warning, decaying at 0.996 a quarter;
and the consumption host’s deviation does not decay between the windows
around quarters 100 and 150 (a measured rate of one), so the wall scores
it at or above 0.999, but its late deviation is about 35 times smaller
than the floor. The floor is applied only to hosts at or above 0.999: a
host that passes on its rate has its late deviation printed but not
tested against a size, and a rate below the bar over these windows shows
that the deviation is shrinking, not that its limit is zero. For the
consumption host the test shows that the deviation is small under the
floor, not that it vanishes. The wall’s power is shown on every run:
planted terminal defects and a real permanent change in commodity-trend
growth must make it fire, and they do. The same arm reports, without a
wall, a long-run elasticity of mining investment to the commodity price
of about 0.59 at quarter 190, measured against the shock to the world
commodity-price trend. The imposed elasticity, close to one, applies
instead to the Australian-dollar commodity price in the mining target,
which rises by less than the world price when the exchange rate
appreciates, so the comparison mixes that appreciation with the slow
error correction of mining investment towards its target. It does not by
itself measure how far the transition is from complete at that horizon;
the elasticity against the Australian-dollar price and the target’s own
response on that path are not reported.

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
sector’s nominal value added matches the ABS current-price
financial-year totals on history, with an interpolated quarterly profile
within the year and with the quarters past the last published benchmark
extrapolated (Appendix <a href="#app:data" data-reference-type="ref"
data-reference="app:data">17</a>). Market-sector output is the residual
of the expenditure measure of GDP; a guard decomposes it, on every arm
and quarter, into the market sector’s input–output content of each
demand component and the terms that have no input–output column (imports
away from their input–output content, inventories, the farm harvest not
yet shipped), so that the residual is an account and not a plug. The
ratio of net foreign assets to GDP accumulates the nominal trade balance
less the income paid abroad, chiefly to the foreign owners of mining out
of the sector layer’s mining surplus net of company tax and royalties;
it is diluted by nominal growth and revalued when the exchange rate
moves. A failure of any identity wall is a stop, never a comparator.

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
data-reference="sec:properties">11</a> is generated from it, so the
response numbers in those two tables are not typed. The tie C-CT checks
one of their cells against the scenario tool; response figures quoted
elsewhere in the text are transcribed from the runs they cite and are
not covered by these ties.

## The units doctrine

Estimation and simulation work in two unit classes. *Percent-class*
objects are measured in per cent: inflation and nominal interest rates
in per cent a quarter, the unemployment gap in percentage points, the
real exchange-rate gap in per cent, and several price indices and the
nominal exchange rate carried as 100 times their logarithm.
*Fraction-class* objects (most log levels of volumes, the output gaps,
the change in commodity prices) are measured as fractions — a 1 per cent
deviation is the number $`0.01`$ — and are displayed at $`\times100`$
for readability. The class is a property of each variable, stated in
Appendix <a href="#app:variables" data-reference-type="ref"
data-reference="app:variables">15</a>, and is not read from its name. A
cross-class coupling carries a *visible* $`\times100`$ or $`\div100`$
bridge in the equation: the wage equation divides the unemployment
present value and the inflation anchor by 100, the non-resource export
equation divides the exchange-rate gap by 100, and the unemployment-gap
identity weights a participation-adjusted employment ratio by the
employment rate at the NAIRU, so that higher employment lowers
unemployment, and then multiplies the resulting fractional deviation of
the unemployment rate by 100 to express it in percentage points
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>). An implicit rescaling inside a
coefficient is the usual source of factor-of-100 errors, and the rule is
that a coupling does not use one. Two coefficients do not meet the rule:
the dwelling target’s real-rate pair includes the factor $`4/100`$ that
turns a rate in per cent a quarter into an annual fraction
(Section <a href="#sec:dd_households_dwelling" data-reference-type="ref"
data-reference="sec:dd_households_dwelling">5.2</a>), and the non-mining
value-added price’s loading on the change in the business user-cost gap
includes the division by 100
(Section <a href="#sec:dd_prices_host" data-reference-type="ref"
data-reference="sec:dd_prices_host">8.1</a>). Both factors are stated
where the equations are described, and folding them into the coefficient
changes no response, but neither bridge can be seen in the equation
itself.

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
long-run neutrality up to the pinned rows, horizon insensitivity of one
response, growth neutrality of the forward targets, and the ties between
tools and published responses. They are silent on three distinct
questions. First, uniqueness of the perfect-foresight paths is not
tested; no determinacy or saddle-path count is claimed, and no
stochastic simulation is run. Second, whether the model’s parameters are
identified by the data: the behavioural coefficients are estimated block
by block (nonlinear least squares for the PAC hosts, OLS and SUR for the
rest), not by a system likelihood, so the rank and order conditions of
and are not the conditions under which the estimates were obtained;
identification is handled at the level of the equation and disclosed
parameter by parameter (estimated, imposed or calibrated;
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a>), and every block report prints
the native estimate against each carried value with its $`t`$-statistic.
For the PAC hosts the standard errors, $`t`$-statistics and likelihood
profiles are conditional on the estimated belief laws that generate the
expectation terms: the sampling uncertainty of the belief-law estimates
is not carried into them, so an estimate close to the adoption threshold
of $`|t|=1.96`$ may be less precise than its $`t`$-statistic suggests.
Third, forecast accuracy:
Appendix <a href="#app:oos" data-reference-type="ref"
data-reference="app:oos">19</a> reports it, and it is not favourable.
Three limits of the walls themselves should also be read with them: the
growth-neutrality wall scores the targets of the PAC hosts after one
permanent shock, not every equation after every shock; the horizon test
covers one transitory shock in one forward regime, so the sensitivity of
the permanent-shock responses, and of the long-run rows scored at
quarter 200, to the terminal condition is not tested; and a change
certified on a light battery has not been re-scored on the long-run
probe until the next full battery.

# Forecast Validation

The responses of
Section <a href="#sec:properties" data-reference-type="ref"
data-reference="sec:properties">11</a> characterise the model’s
conditional dynamics and say nothing about forecast accuracy. This
appendix reports how an earlier version of the model performed as a
forecaster, in two exercises: a pseudo-out-of-sample evaluation over the
origins 2010–2024, and four historical episodes replayed from that
version with the episode’s drivers imposed. Both are reported with the
result that is unfavourable to the model, and neither is a real-time
record: the data are the final 2026Q2 vintage throughout, so the results
are free of the revision penalty a genuine forecast record carries. Both
were run on the model of record as it stood in October 2026, before the
industry layer’s accounting, the deflators, the external accounts, the
house-price law and the expectations of the backward regime were
revised. They have not been re-run on the specification this paper
describes, so they are evidence about that earlier version and about the
design the two share, not a measure of how the present specification
forecasts; every result below carries that scope.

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
gated — runs in a scratch clone before the forecast. The recursive tier
re-computes from the data to the origin everything the pipeline filters
or estimates: the bridge’s series, every trend and gap filter (the
two-sided Hodrick–Prescott trend that defines the NAIRU is re-run on the
unemployment rate to the origin, so the launch gap is an end-point
estimate), the normalisations and launch shares, the drift rates and the
blocks’ own regressions. At one origin, a run in which every later
observation in the dated CSV input files was scaled by a constant gave a
bit-identical build and forecast (workbook inputs and undated files were
not perturbed). The recursive tier does not re-compute the coefficients
carried from the feature reference, which were estimated on that model’s
full sample, the shared belief core and the other frozen
belief-companion coefficients, the 2021–22 input–output weights or the
capital shares fixed at their 2025 values; these are held at their
full-sample values at every origin. Nor does it undo pre-processing done
before the pipeline runs: the temporal disaggregation of annual mining
investment on its annual benchmarks, the seasonal adjustment of world
demand and the house-price splice. The observations themselves are the
final vintage. The evaluation therefore measures accuracy with the
estimation sample cut at each origin; it does not measure feasible
real-time performance. Unemployment and the cash rate are scored
launch-anchored (the observed value at the origin plus the model’s
forecast change) because, in the version evaluated, the model’s
unemployment rate was reconstituted from its labour-market identities
and its cash rate carried a small deterministic wedge, so neither
equalled the observed series at the origin; the raw levels are reported
as secondaries and do not change the conclusions. The headline sample is
the 43 origins whose eight-quarter outcome window does not touch 2020–21
(2010Q1–2017Q4 and 2021Q4–2024Q2), and the pre-registration counts the
headline complete when at least 39 of them run. Everything is
pre-registered in
`research/forecasting/forecast_evaluation_2026-10-01/PREREG.md` and
reported in `REPORT.md` beside it.

#### The headline, as pre-registered: incomplete, and not favourable.

Only 25 of the 43 headline origins could be run recursively, all of them
before the pandemic (2010–2017). At the seven earlier origins without a
run the backward solver stalled. At every post-pandemic origin the
re-estimated pipeline failed to replicate its own history: at the first
two narrowly, on the exchange-rate gap, and at the later ones with the
backward solver stalling in the re-fit or the replication (at the one
origin diagnosed, on the price-level chain), a defect taken up in the
re-run below. Under the pre-registered claim rules the exercise is
therefore INCOMPLETE and the model *may not be described as forecasting
any of the four variables better than the AR benchmark*. On the 25
origins that ran, the recursive forecast has a lower root-mean-square
error than the AR benchmark in three of the 16 headline cells
(significant at 5 per cent in one, Diebold–Mariano with the small-sample
correction), and the AR benchmark is significantly better in eight;
against no change the model is better in none of the 16 cells; against
the Bayesian VAR in four. As a coverage check, the 18 headline origins
without a recursive run (the 11 post-pandemic ones and seven earlier
ones) were run on that version’s full-sample estimates (launch at the
origin, the baseline’s scalars re-fitted there); all 18 pass their
walls. The resulting 43-origin *composite* is a coverage statement, not
the pre-registered test, because those origins carry the look-ahead the
recursive tier removes: on it the model has a lower RMSE than the AR in
six of 16 cells (two significant) and is significantly worse in eight;
on the 11 post-pandemic origins alone it is lower in nine of 16 but
significantly so in only one. In this first run, then, the forecasts at
the post-pandemic origins rest on full-sample estimates, not on
estimates cut at the origin. Unemployment is the weakest variable (RMSE
3.3 to 7.5 times the AR’s at every horizon), and most of its error at
short horizons is a systematic launch dive: the forecast falls about 0.6
percentage points in the first quarter and 1.2 by the second while the
outturn is unchanged. GDP growth is 1.5 to 4.6 times worse than the AR
at every horizon; CPI inflation is close to the AR (ratios 1.09 to 1.40,
none significant); the cash rate beats the AR at $`h\geq2`$ but loses to
no change at every horizon. The feature reference gave the same answer
on its own evaluations (none of six valid cells against the random
walk); this evaluation is the larger, quarterly, recursively
re-estimated test of it.

#### The headline re-run on a revised model: complete coverage.

The post-pandemic failure was traced to two lags fitted through the
pandemic quarters — the price host’s (2.23 on a sample ending 2022Q2, an
explosive value with an implausibly small standard error) and the wage
equation’s — and both were then estimated with one free dummy per
quarter of 2020Q1–2021Q4, the device the employment host already used.
The recursive pipeline then runs at 47 of the 58 origins and at 42 of
the 43 headline origins. The 11 origins that fail are 2019Q2–2021Q4,
which fail at the re-fitting stage of the pipeline; the one headline
origin among them is 2021Q4. Each origin’s forecast comes from its own
pipeline, re-estimated on data to that origin, so these failures remove
those origins and change no forecast scored at another. One carried
value does stand in for an estimate: on samples ending 2022Q1–2024Q2 the
wage lag’s estimate without the pandemic quarters falls just short of
the adoption threshold, so those origins forecast with the value carried
from the feature reference, not with the value the model adopts on the
full sample. The re-run meets the pre-registered coverage rule, but it
is not the pre-registered test itself: the pre-registration allows a fix
to the evaluation harness followed by a re-run of the whole tier, not a
change to the model’s estimation after results exist, so the re-run
applies the pre-registered scorer, benchmarks and claim rules to a
revised model. With those unchanged, the recursive forecast has a lower
RMSE than the AR benchmark in six of the 16 headline cells (three
significant) and the AR is significantly better in nine; against no
change the model is better in eight of 16 (no change significantly
better in seven); against the Bayesian VAR in six. Only the cash rate
may be described as forecast better than the AR (ratios 0.54 to 0.72 at
$`h \geq 2`$, significant), and it is also lower than no change at every
horizon though not significantly. Unemployment remains the weakest
variable (2.9 to 4.0 times the AR), and GDP growth is 1.5 to 3.5 times
worse. This is not a same-sample comparison with the paragraph above:
the 42 origins add ten of the 11 post-pandemic headline origins (all but
2021Q4) and seven earlier ones to the 25, and the model changed in
between. Neither run includes a recursive launch at the origins of
2019Q2–2021Q4, so neither shows how the model would have forecast when
re-estimated and launched during the pandemic or at the start of the
inflation surge in 2021.

#### The launch dive, traced on the same version.

A decomposition of that version’s no-shock projection at five historical
launches attributes the first quarters’ unemployment move to the
employment host’s momentum term — whose coefficient in that version was
0.8 on the launch quarter’s observed growth of market employment —
compounded by the output-growth leg and the belief expectation, while
the error correction towards the employment target pulls the other way
at four of the five launches and the launch add-factor is an order of
magnitude smaller. The trace decomposes that version’s host, which chose
market employment. The host of
Section <a href="#sec:dd_labour_employment" data-reference-type="ref"
data-reference="sec:dd_labour_employment">7.1</a> chooses market total
hours with a smaller momentum coefficient
(equation <a href="#eq:dd_labour_host" data-reference-type="eqref"
data-reference="eq:dd_labour_host">[eq:dd_labour_host]</a>), and its
launch swing has not been decomposed in the same way, so the trace does
not size the present launch swing. The employment target starts at its
launch level, and the no-shock projection’s launch swing is a disclosed
property (disclosure 6) that scenarios, published as deviations, do not
carry.

## Four episodes, replayed

A different question is whether the model, given the drivers of an
episode, reproduces its shape. Four episodes were set up on the October
2026 version launched at the origin — the mining boom (2003Q4, forty
quarters), the global financial crisis (2008Q2, twelve), the mining
unwind (2012Q2, twenty) and the pandemic (2019Q4) — each to be run
twice: conditioned on the outturn paths of the episode’s drivers
(commodity prices and world demand for the mining episodes; the eight
foreign and fiscal drivers for the crisis) and unconditional, with the
policy rule on and the exchange rate endogenous. Three episodes give
that comparison; the pandemic launch could not be built, because the
residual component of demand is negative in the data at launches from
2019Q2 to 2020Q1. These are in-sample replications, not forecasts: that
version’s estimates were fitted on data to 2026Q2. The mining-investment
equation, among others, has been re-specified since, so the two mining
episodes describe the earlier equation and are design history for the
present one. Table <a href="#tab:oos_episodes" data-reference-type="ref"
data-reference="tab:oos_episodes">22</a> gives the root-mean-square
errors against the no-change benchmark; the per-episode tables with the
AR and Bayesian-VAR benchmarks, the biases and the sign counts are in
`evidence/db4/episodes/SUMMARY.md` under the deployment-blockers
programme folder.

<div id="tab:oos_episodes">

<table>
<caption>Episode replications on the October 2026 version of the model:
RMSE, conditioned on the episode’s drivers and unconditional, against
the no-change benchmark (percentage points, or per cent for the volume
series)</caption>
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
<td style="text-align: right;">over-predicted; conditioning worsens the
fit; cause not isolated</td>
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
<td colspan="4" style="text-align: left;">not run: the residual demand
component is negative in the data at 2019Q2–2020Q1 launches</td>
</tr>
</tbody>
</table>

</div>

A ten-leg GFC run that also imposed the cash rate and the exchange rate
missed those two legs after the conditioning loop’s iteration cap and is
reported as indicative in the evidence file, not here.

## What the validation evidence supports

Read together, the two exercises, both on the October 2026 version,
support a narrow claim and refute a broad one. The narrow claim is that
that version, given the right drivers, reproduces the direction and much
of the size of a terms-of-trade unwind and the exchange rate’s path
through it, and tracks unemployment through the financial crisis; in the
same crisis run, conditioning on the drivers makes the GDP-growth fit
worse than the unconditional run, the cause of the GDP miss is not
isolated, and the policy rate stays well above the cuts. The broad claim
the exercises refute is that the model is an unconditional forecasting
device: on the pre-registered recursive test as first run it beats no
change in none of the headline cells, in the re-run on the revised model
only the cash rate is forecast better than the AR benchmark, its
unemployment forecast dives at launch, and before the two pandemic lags
were estimated with quarterly dummies it could not be re-estimated
recursively at any post-pandemic origin. Two mechanisms in the episodes
are the same two the comparator exhibits flagged at the time: the
commodity-price-to-exchange-rate channel was too weak (the boom’s
appreciation under-predicted) and the mining-investment response to
commodity prices too small, both recorded then as open design questions.
Both belong to the earlier mining specification, which had no stock
adjustment, read the world rather than the Australian-dollar commodity
price and ran at a different speed, so they describe that specification
and not the host of
Section <a href="#sec:dd_investment" data-reference-type="ref"
data-reference="sec:dd_investment">6</a>. Nor is the present model’s
long-run real appreciation after a permanent commodity shock a
like-for-like test of the boom’s nominal exchange-rate path. The feature
reference’s own two evaluations, frozen under `archive/forecast/`,
reached the same verdict on their smaller samples and are not re-run.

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
preprocessor auxiliaries), 244 exogenous variables (the residuals of the
equations that carry one and the exogenous drivers and paths, such as
the statistical discrepancy, so not a count of distinct shocks) and 880
parameters across thirteen blocks. Model state is queried with
`python3 auspac/aux/model_facts.py <name>`, which answers from the
compiled *dd* model and refuses to answer from a stale model object;
`--prod` queries the *ll* feature reference instead.

#### Estimation on the model’s own history.

The coefficient policy is unchanged from the *ll* form: theory targets
are imposed, speeds and short-run dynamics are estimated, and a
parameter is calibrated only where the data cannot identify it. In the
*dd* model the speeds and short-run coefficients were re-estimated on
the model’s own history conditional on the imposed legs of each
equation, under a rule that adopts an estimate only where its
$`t`$-statistic is at least 1.96 and otherwise holds the ported value.
Table <a href="#tab:h:r89" data-reference-type="ref"
data-reference="tab:h:r89">23</a> lists that re-estimation’s decisions
for the import, price and wage hosts, read from the block reports: the
estimates adopted under the rule, and the two wage coefficients that are
calibrated by ruling against their estimates; it is not a list of every
coefficient’s status, which
Appendix <a href="#app:parameters" data-reference-type="ref"
data-reference="app:parameters">16</a> gives by provenance class and
each block report prints with its native estimate and $`t`$-statistic.
Three further estimates were *refused*, on two different grounds. A much
slower mining-investment error-correction speed and a much slower
non-resource-export speed, each significant against zero on the fits of
the time, left a capital or external stock outside its long-run
tolerance at the 200-quarter horizon, which breaks a correctness wall of
the exact long-run tier. The capital-gap feedback on business investment
was estimated with the wrong sign, significantly different from its
calibrated value, which points to its regressor rather than to the
feedback; it was refused on that ground, not on a long-run wall. Each
refusal is disclosed. The two speeds were revisited later. The
mining-investment speed is calibrated between the native estimate and
the ported value; on the current fit the native estimate is close to
zero and is not significant against zero, and its large $`t`$-statistic
is against the calibrated value, so the current fit gives no estimate
that clears the threshold. The non-resource export host’s speeds are
estimated in a form that adds the same-quarter change of its target. The
house-price law’s persistence and error-correction speed are estimated
and adopted under the rule, each well above the threshold; the speed
also differs significantly from the reference’s, a separate test. The
rule has been departed from in both directions, each case disclosed. The
mining-investment host’s lag, commodity-price and capital-gap
coefficients are estimated conditional on its calibrated speed and kept
although none reaches the threshold. The speeds of market hours and the
value-added price, and the house-price law’s loadings, are calibrated
where the data do not identify them or the class’s practice was
preferred to the native estimate, and the demand coefficient of
non-mining business investment is held at an earlier full-sample
estimate, from which the current fit does not differ significantly, and
classed as calibrated. The consumption host’s speeds, whose regressors
are built after its block runs, were tested after the full pipeline and
are not rejected.

<div id="tab:h:r89">

| Block   | Parameter      | Status              | Live value | Estimate | $`t`$ | Row   |
|:--------|:---------------|:--------------------|-----------:|---------:|------:|:------|
| imports | `au_ecm_pac_m` | adopted             |     0.1515 |   0.1515 |  3.59 | E1-m  |
| imports | `au_m_pac_L1`  | adopted             |     0.1455 |   0.1455 |  2.21 | E1-m  |
| prices  | `au_pq_pac_L1` | adopted             |     0.5943 |   0.5943 |  7.62 | E1-pq |
| wages   | `au_w_pac_L1`  | calibrated (ruling) |     0.1400 |   0.0316 |  0.38 | SP.W1 |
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

[^4]: Evidence: `auspac/blocks/business_inv_block_report.txt`;
    disclosures 30 and 42.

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
    data-reference="tab:properties_dd_scoreboard">15</a> is
    `auspac/ledger/ISDL1.done`, recomputed from the battery’s reports by
    `auspac/aux/check_three_regime.py`; the light-battery lines quoted
    in the text are those of the record’s own battery in the same
    folder, and the forward walls are
    `auspac/gates/pf_gates_auspac_report.txt`.

[^9]: By shock, the 21 pairs are: after the cost-push shock, the real
    exchange rate in every regime; after the permanent commodity-price
    rise, the policy rate in every regime and CPI inflation and dwelling
    investment in R0 and HY; after the term-premium shock, dwelling
    investment in every regime; after the permanent rise in world
    demand, business investment in every regime, GDP in R0 and the
    policy rate in MCE; and after the rise in labour efficiency, CPI
    inflation in MCE and the ten-year rate in MCE and HY. Two of them,
    R0’s GDP after the world-demand rise and R0’s policy rate after the
    commodity-price rise, were scored on R0’s level at quarter 200; read
    at R0’s own extremum, its GDP has the class’s sign and its policy
    rate eases, as in the forward regimes.

[^10]: The archived reference’s estimation code used a different scalar.
    Its $`\chi`$ is the smallest root in $`(0,1)`$ of
    $`\chi^{m+1} - (1 + \sum_k b_k + \omega)\chi^{m} + \sum_{k=1}^{m}\big(\sum_{j \ge k} b_j\big)\chi^{m-k} = 0`$,
    where $`b_1,\ldots,b_m`$ here denote the block’s momentum-lag
    coefficients (as in
    Table <a href="#tab:pac_blocks" data-reference-type="ref"
    data-reference="tab:pac_blocks">[tab:pac_blocks]</a>, not the cost
    coefficients of <a href="#eq:pac_cost" data-reference-type="eqref"
    data-reference="eq:pac_cost">[eq:pac_cost]</a>), $`m`$ is their
    number and $`\omega`$ is the block’s forward weight
    (`data/pac_helpers/solve_pac_chi_exact.m`). The polynomial contains
    neither the error-correction speed nor $`\beta`$, so this $`\chi`$
    is not the discount $`\beta(1-a_0)`$
    of <a href="#eq:pac_di" data-reference-type="eqref"
    data-reference="eq:pac_di">[eq:pac_di]</a>. The reference used it
    only to discount the generated regressor of its iterative OLS
    (Section <a href="#sec:pac_itols" data-reference-type="ref"
    data-reference="sec:pac_itols">13.4</a>). The depth column $`m`$ of
    Table <a href="#tab:pac_blocks" data-reference-type="ref"
    data-reference="tab:pac_blocks">[tab:pac_blocks]</a> does not follow
    one convention: for the VA-price, consumption and
    business-investment rows it counts the momentum lags passed to this
    root solver, and for the housing and employment rows it is one more
    than that count.

[^11]: This is the FR-BDF device (, Section 3.2.2; , Section 3.2): “the
    growth-neutrality correction $`[1 - \sum a_k - \sum d_i]\,g`$ on the
    balanced growth path.” ECB-BASE and ECB-MC apply the same correction
    (Adjemian et al. 2024, Sections 2.3–2.4; Angelini et al. 2025,
    p. 14).

[^12]: This derivation follows (Section 3, equation 13) and (Section
    3.2), who show that under $`m=1`$ the PAC recursion reduces to an
    AR(1) in the forward present value. The coefficient
    $`(1-b_0)\beta_{pac}`$ is the product of $`(1-a_0)`$, the fraction
    of the gap not corrected this period, and $`\beta_{pac}`$, the
    discount factor; it lies in $`(0,1)`$ for any speed in $`(0,1)`$.

[^13]: The user-cost PV coefficient is fixed at the CES elasticity by
    the firm’s first-order condition; it is not a free parameter.
    Diagnostics were run at both $`0.5178`$ and $`0.5366`$; the
    rejection is invariant to which value is used.

[^14]: Only quarter-on-quarter growth rates of the BIS index enter the
    spliced series; its level is discarded by the chain-link at 2003:Q3.
    The house-price gap the dwelling block reads is formed in the block
    from the spliced level deflated by the CPI, less a linear trend
    fitted over the model’s history; it is not the Hodrick–Prescott gap
    that the series inventory’s transformation column records for the
    feature reference.
