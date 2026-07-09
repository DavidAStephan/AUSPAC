# The AU-PAC Model: A Semi-Structural Macroeconomic Model for Australia

## David Stephan

## Abstract

AU-PAC is a semi-structural macroeconomic model for Australia in the FR-BDF tradition
(Lemoine et al. 2019; Dubois et al. 2026), combining theory-imposed long-run targets with
Polynomial-Adjustment-Cost (PAC) short-run dynamics and an explicit expectations satellite.
It is built as a pure gap / de-drift system — every variable is either a stationary deviation
that is zero at steady state or a trending $I(1)$ level with a de-trended companion — so
growth- and money-neutrality follow by construction ($\lambda_{hyst}=0$). The model contains
**405 endogenous variables, 92 exogenous shocks and 668 parameters**, and is estimated
equation-by-equation on Australian quarterly data, with long-run coefficients imposed from
theory and adjustment speeds and short-run dynamics estimated; parameters are calibrated only
where the data cannot identify them, and each case is disclosed. Three expectation regimes are
selected at compile time: a purely backward **VAR** belief companion — the production default,
denoted VAR (REGIME=0, production), with $\max|\mathrm{eig}|=1.0$ — a **full model-consistent
expectations** regime (REGIME=1), and a **HYBRID** regime (REGIME=2) in which only the
financial-market jumpers are forward; all three pass the Blanchard-Kahn gate. The
model's defining departure from its single-sector antecedent is a five-way gross-value-added
partition — mining, non-mining market, demand-determined non-market, dwellings and agriculture
— that lets a commodity boom expand the foreign-owned, import-intensive, rate-insensitive
mining sector differently from the domestic economy, with the output gap closed as a
production/demand residual. Around this supply core the model carries a four-margin effective
labour supply (population, NAIRU, participation, hours) with TFP feeding GDP one-for-one; a
labour-market **vacancy / Beveridge buffer-stock block** in which vacancies measure unmet
labour demand and vacancy-filling frictions can hold that excess demand off the unemployment
rate, giving the model a genuine matching margin and a mechanism to keep unemployment above
its floor.

Around this supply and matching core sit the model's transmission blocks: an ECB-MC
wealth-and-income consumption arc; a housing credit and transaction block
(leverage, turnover, debt-service, stamp-duty and ownership-transfer costs, net-equity wealth);
commodity trend/cycle decomposition with a permanent Dutch-disease real-exchange-rate trend;
and an FR-BDF two-step error-correction deflator system. The wage-Phillips block is estimated
using average earnings per employee (AENA): CPI-indexation is insignificant and drops out
($\gamma_w=0$), and slack enters only through the present value of the unemployment gap at an
effective slope of about $0.644$ %/q per one-point gap ($\kappa_w=351.7$ on the PV scale). A
100bp cash-rate tightening produces, in the production regime VAR (REGIME=0), an output-gap
trough of **$-0.339\%$ @Q7** (real GDP $-0.366\%$ @Q8, AUD a damped $-0.627\%$ @Q6), with the
forward regimes amplifying transmission; long-run money-neutrality holds. Permanent exchange-rate pass-through is fast at
the border but low at the consumer (**$0.143$**), locating Australia's weak FX-to-CPI
transmission downstream of the dock, and the commodity-to-domestic-demand channel remains
genuinely muted. The model ships with an FRB/US-style optimal-control forecast mode that solves
for the loss-minimising cash-rate path subject to the effective lower bound and an unemployment
floor.
