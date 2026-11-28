<!-- model-sha1: 31ac6baf6509575595b99f20dc1c5442fd78db0c | repo-head: e4561e0 | flags:  | written: 2026-11-27 -->
# How FR-BDF, ECB-BASE and ECB-(RE)BASE close: internal balance, external balance and the exchange rate

2026-11-27. Requested by the principal after ruling R489 ("stick to following ecb-base/ausm/emma. Neutral is fixed"), on the question of
why AUSPAC's equilibrium exchange rate carries terms the reference models do not.

**Sources read for this report** (text extracted with `pdftotext`; section, equation and table numbers are the papers' own):
`references/wp736.pdf` (FR-BDF, Lemoine et al. 2019), `references/FR-BDF-update.pdf` (Banque de France WP 1044, May 2026),
`references/ecb-base.pdf` (ECB WP 2315, 2019), `references/ecb-re-base.pdf` (ECB WP 2965, 2024), and, for context,
`references/ecb-mc.pdf` (ECB WP 3119). AUSPAC values are from `python3 auspac/aux/model_facts.py` on joint 31ac6baf6509.
Claims are tagged [stated] (the paper says it, or the model file carries it) or [inferred] (my reading of what the equations imply).

**Two terms used throughout.** *Internal balance*: after a shock, output returns to potential and unemployment to its long-run rate.
*External balance*: net foreign assets settle at a stable share of GDP instead of drifting. A model's *closure* is the set of
mechanisms that deliver the two. With one relative price (the real exchange rate) and one policy rate, the question is which
mechanism is assigned to which balance.

## 1. Summary

1. **None of the three writes a long-run level into its exchange-rate equation, and none needs to, for three different reasons.**
   - **FR-BDF** models the exchange rate of the *euro*, and France cannot move it. The equation is a constant plus an
     interest-parity sum plus an AR(1) residual. Internal balance is restored by the **French price level**: with the nominal rate
     and competitors' prices given, prices rise or fall until the real exchange rate is where demand equals long-run output. The paper
     says this takes about 40 years.
   - **ECB-BASE** holds the real exchange rate at a constant plus 0.042 times the ten-year real rate differential. Internal balance
     is the policy rule's job, with a fixed natural rate. The paper does not show a long run after a permanent demand shift beyond one
     world-demand figure, and it leaves the level of government debt undetermined.
   - **ECB-(RE)BASE** replaces that equation with a one-period forward nominal parity condition that has no level at all. But it
     uses the endogenous exchange rate only for monetary-policy and asset-purchase shocks. Every supply and demand shock in the paper
     is run "with a fixed exchange rate and financial spreads".
2. **External balance is never assigned to the exchange rate.** FR-BDF uses transfer rules that steer each domestic sector's net
   assets to a target, plus households' spending out of income that includes property income. ECB-BASE feeds net foreign assets into
   household interest income, which enters the consumption target. ECB-(RE)BASE leaves those blocks unchanged.
3. **None of the three demonstrates AUSPAC's case**: a small open economy with its own floating currency, an inflation target and a
   fixed neutral rate, hit by a *permanent* shift in public demand, private demand or the terms of trade. FR-BDF's instrument (the
   price level against a given nominal rate) does not exist under a float. ECB-BASE's is the interest rate in a large, fairly closed
   economy. That gap is where AUSPAC's extra terms came from [inferred].

| | FR-BDF | ECB-BASE | ECB-(RE)BASE | AUSPAC (joint 31ac6baf6509) |
|---|---|---|---|---|
| Whose exchange rate | the euro's (effective, and against the dollar) | the euro's (effective) | the euro's (effective) | Australia's |
| Equation | real rate = constant + undiscounted expected sum of real short-rate spreads + AR(1) residual (eq. 105-106) | nominal rate = relative prices + constant + 0.042 x ten-year real rate differential + AR residual (eq. 37-38) | i = i_F + E[s(+1)] - s (eq. 10) | real rate adjusts (0.775) toward FR-BDF's spread discounted at 0.92, around an equilibrium with eight terms |
| Long-run level | the constant | the constant | none: set by the solution's end point | commodity trend, FEER, four calibrated legs, leaky integral |
| Policy rate | euro-area rule; exogenous to French shocks | rule on the inflation gap and the *change* in the output gap; natural rate fixed | the same rule | rule on the inflation gap and the unemployment gap; neutral rate fixed |
| Internal balance | domestic price level (competitiveness) | policy rule and Phillips curves | the same, with forward expectations | policy rule plus the equilibrium exchange rate's legs |
| External balance | sector net-asset rules; households' spending out of income | NFA in household interest income, hence consumption; debt level undetermined | unchanged blocks | growth dilution, NFA in consumption (0.0197), a fiscal rule of FR-BDF's form |
| Permanent demand shifts shown | none (labour efficiency only) | world demand +1 %, exogenous fiscal and external blocks | none with an endogenous exchange rate | all, to 250 years |

## 2. FR-BDF

### 2.1 The exchange rate
- **Two nominal rates of the euro**: against the dollar and against a basket of 38 currencies (wp736 section 4.8.4). There is no French
  exchange rate. [stated]
- **The equation** (eq. 105-106; 2026 update eq. 94): the real rate of the euro, `xi + p_EA - p_F`, equals a constant plus the
  *undiscounted* expected sum of short-rate spreads less the expected sum of inflation differentials, plus a residual that is AR(1).
  The loading on the parity sum is one, imposed. Estimates (Table 4.8.6): constant 0.15 (s.e. 0.23) for the dollar rate and 0.04
  (0.15) for the effective rate; residual persistence 0.95 and 0.94. [stated]
- **The prices in it are euro-area and US deflators, not French ones.** The expected sums come from the expectations satellite model;
  their policy function (Table 4.8.7) loads the short rate, its anchor, the euro-area output gap and euro-area inflation, and carries
  no entry for the French output gap or French value-added inflation. A French shock therefore does not move the euro. [stated: the
  table's blank entries]
- **Under model-consistent expectations** (eq. 133-134) the sums become forward recursions, `PV(i - ibar) = (i - ibar) + PV(+1)`.
  The constant stays; the level is still not found by a jump. [stated]
- **2026 update**: the same equation, with expectations formed on current-quarter information (section 3.7.5). [stated]

### 2.2 Monetary policy
- The short rate is the three-month Euribor. Its rule (eq. 93) reacts to **euro-area** inflation and the euro-area output gap; "in
  typical simulation applications these two variables are assumed exogenous, this equation in practice reduces to a simple AR(1)"
  (section 4.8.1). [stated]
- "Contrary to closed-economy models, the real interest rate here is exogenous in the long run" (section 2.7). [stated]

### 2.3 Internal balance: the price level
- Section 2.7: "the convergence of demand toward the long run output determines, in our small open economy framework, the long run
  equilibrium of the real exchange rate ... As competitors' prices are exogenous, as well as the nominal exchange rate in the long
  run, the level of the real exchange rate determines the level of the domestic value added price in the long run." [stated]
- Section 5.1: "in the absence of independent monetary policy, the closure of these gaps is only ensured by price-competitiveness
  mechanisms which affect other model dynamics very slowly". The output and inflation gaps "converge toward 0 in around 40 years".
  [stated]
- The mechanism, from the shock descriptions (sections 5.2.3, 5.2.4 and the non-technical summary): excess demand raises
  value-added prices through the Phillips curve; France's real exchange rate, measured as the French value-added price over
  competitors' export prices (Figure 5.1.2), appreciates; net exports fall; the output gap closes and turns negative. After the
  government spending shock GDP "turns negative after 18 quarters"; after the foreign demand shock it turns negative after 24 quarters
  "due to the appreciation of the real effective exchange rate". [stated]
- The fixed nominal rate works against this in the short run: inflation lowers real rates and "slow[s] down convergence" (section
  5.1, citing Nakamura and Steinsson). [stated]
- **So the equilibrium real exchange rate is an outcome, not an equation.** The model finds it with the price level. Nothing about
  demand, commodity prices or foreign assets appears in the exchange-rate equation because the exchange rate is not the variable that
  adjusts. [inferred from the three passages above]
- The wage Phillips curve is vertical in the long run and unemployment returns to an exogenous long-run rate (section 2.3). [stated]

### 2.4 External balance: sector net assets
- Four domestic sectors hold net financial wealth that cumulates their net lending (eq. 120-121); the rest of the world is the
  residual. [stated]
- **Three transfer rules** pull net assets to exogenous targets (eq. 123-125; update eq. 86-88): firms through dividends paid to
  households (target -70 % of annual GDP; -95 % in the update), non-profit bodies (2 %), and the government through social transfers
  (-40 %). Each rule moves at 0.1 toward its own target rate and 0.1 on the gap between net lending and the debt-stabilising level.
  The paper calls them "non-aggressive". [stated]
- **Households have no rule.** Section 5.1: "households' net asset ratio (and consequently of net foreign debt) converges toward its
  steady state ... this convergence is endogenously achieved in FR-BDF and critically depends on the marginal propensity to consume",
  which must exceed `(ibar - g)/ibar`. [stated]
- The channel is income, not wealth: the consumption target is permanent income with a single propensity (eq. 59-60), household
  income includes the return on household wealth (eq. 119), and financial and housing wealth were tried in the target and found
  "insignificant in our estimation on French data" (section 4.6.1, footnote 45). [stated]
- The rules are switched off in forecasts (update, section 3.7.4). [stated]

### 2.5 What the paper simulates
Every demand shock is temporary (persistence 0.9). The only permanent shock is labour efficiency. No permanent shift in public
spending, private demand or the terms of trade is reported. [stated]

## 3. ECB-BASE

### 3.1 The exchange rate
- Derived from ex-ante purchasing power parity and interest parity following Baxter (1994) (eq. 34-37): the real rate equals its
  flexible-price value plus a multiple of the real interest differential. [stated]
- **Estimated equation** (eq. 38, Table D.11): `s = p - p_f + 0.175 - 0.042 (r - r_f)`, with unit price elasticities imposed and `r`
  the ex-ante ten-year real rate (standard error 0.008). The flexible-price real rate is "a constant or a random walk component",
  implemented as the constant plus an autoregressive residual. [stated]
- Two consequences. The nominal rate absorbs relative price levels one for one, so the price level cannot change competitiveness as
  it does in FR-BDF. And the real rate can differ from its constant only while the real long-rate differential is open. [inferred
  from eq. 38]
- In the wage-price satellite the expected rate is "a weighted average of the rational expectation of the exchange rate and its
  trend level" (eq. B.60). [stated]

### 3.2 Monetary policy
`i = 0.8 i(-1) + 0.2 (pibar + rbar) + 0.2 x 1.9 x (inflation gap) + 0.025 x (change in inflation) + 0.5 x (change in the output gap)`
(eq. 48, Table D.15). The natural real rate is calibrated as in the New Area-Wide Model and fixed. The output gap enters only as a
change, so the rule's long run is `i = pibar + rbar + 1.9 x (inflation gap)`. [stated; the long run inferred by dropping the changes]

### 3.3 Internal balance
- By the rule and the Phillips curves. After a permanent 1 % rise in world demand, "the stabilization of the economy is attained
  through reduced real income balances which is a result of elevated prices and interest rates" (section 4.2.3). [stated]
- "All impulse response functions are computed under exogenous fiscal and external blocks" (section 4.2). [stated]
- What the paper does not show: a permanent shift in domestic demand, or any horizon long enough to see whether the output gap
  closes fully. With a fixed natural rate and a real exchange rate tied to a constant, a permanently different real rate can only
  come with a standing inflation gap (0.9 points of real rate per point of inflation gap, from the rule above). [inferred; the paper
  does not discuss it]

### 3.4 External balance
- Net foreign assets cumulate the trade balance plus a residual for net interest and revaluation (eq. 67-68). [stated]
- They enter **household net interest income** (eq. 56, Table D.20: 0.065 per unit of NFA to GDP, standard error 0.058, so not
  significant), which is part of property income, which enters the consumption target with its own propensity alongside financial and
  housing wealth (eq. 5). [stated]
- **Government debt**: "The equations for fiscal variables presented in this paper do not include a debt deviation term ... the
  current model does provide a stationary debt level in steady state, but the level itself is not determined" (section 2.1, footnote
  3). [stated]

## 4. ECB-(RE)BASE

- **Exchange rate** (eq. 10): `i = i_F + E[s(+1)] - s`, a one-period nominal parity condition under model-consistent expectations. It
  replaces ECB-BASE's estimated equation (footnote 3). There is no constant, no real-rate term and no long-run level; the level is
  whatever is consistent with the path returning to the baseline. "Foreign markets are assumed to be exogenous ... Any exchange rate
  response is triggered by domestic interest rate changes." [stated; the remark on the level inferred]
- **Everything else in the closure is ECB-BASE's.** Table 1 lists trade, government, the monetary rule, wealth, net foreign assets and
  the accounting closure as blocks with no expectations, unchanged across the four settings. [stated]
- **Where the forward exchange rate is actually used.** Monetary policy shocks are shown with the fully endogenous model and again
  with the exchange rate exogenous; asset purchases use it too. For supply shocks: "The following exercises are conducted only with one
  simulation modality, namely with a fixed exchange rate and financial spreads" (section 3.3). For demand shocks: "conducted only with
  a fixed exchange rate and financial spreads" (section 3.4). That covers productivity, oil, public consumption, private consumption,
  business investment and world demand. [stated]
- So the paper never shows the forward parity condition finding a new level after a real shock, temporary or permanent. [stated by
  omission]
- On the balanced growth path the domestic and foreign short rates are equal (3.2 % a year, Table 3) and every gap in the rule is
  zero. [stated]

**ECB-MC**, for completeness: exchange rates and foreign interest rates "are given as assumptions. The paths for those variables are
not determined by ECB-MC" (Appendix A). Its published elasticities hold the policy rule, the exchange rate and the fiscal rule fixed,
and note that "no fiscal rule is active to stabilize the debt ratio". Full-model responses are left to a companion paper. [stated]

## 5. What this means for AUSPAC

**Why the references have short exchange-rate equations** [inferred from sections 2 to 4]:
- In FR-BDF the exchange rate is not the adjusting variable. The price level is.
- In ECB-BASE the interest rate is, in an economy where trade is a small share of demand, and the long run after permanent demand
  shifts is not examined.
- In ECB-(RE)BASE the level comes from the solution, and the paper avoids the question by fixing the exchange rate for real shocks.

**Why AUSPAC could not copy either backward form directly** [inferred, with AUSPAC's own measurements]:
- AUSPAC models the real exchange rate, and its nominal rate absorbs relative prices one for one, as in ECB-BASE's eq. 38
  (`research/model_build/programmes/exchange_rate_closure_2026-11-24/stages/S6.md`, section 2). FR-BDF's price-level channel is
  therefore closed by construction, as it must be under a float with an inflation target.
- AUSPAC's rule, `i gap = 0.92 x lag + 0.0815 x inflation gap - 0.0273 x unemployment gap`, has a fixed neutral rate like ECB-BASE's.
  With a constant equilibrium exchange rate as well, a permanent demand shift leaves a standing gap. Measured in R0 with the four
  calibrated legs and the integral off: an unemployment gap of -0.077, -0.041 and -0.066 pp at 250 years after permanent shifts in
  public spending (1 % of GDP), private demand (1 %) and the commodity price (10 %)
  (`research/model_build/programmes/export_level_nfa_2026-11-27/evidence/XB2.txt`, on the model before row XN). [stated]
- A standing unemployment gap means standing off-target inflation under this rule, and the forward wall W3e fails on that: it failed
  with a gap of -0.009 pp when the FRB/US term was tried (register section 1.-1214). [stated for that case; inferred for the
  no-closure case]

**What AUSPAC already shares with the references** [stated from the model]:
- FR-BDF's parity term (real, loading one), with ECB-BASE's kind of damping.
- A fiscal rule of FR-BDF's form at FR-BDF's two speeds (`au_rho_stab_1` and `au_rho_stab_2`, both 0.1).
- Net foreign assets in consumption (`au_c_nfa` 0.0197), the channel ECB-BASE, EMMA and AUS-M all use for external balance.

**Routes that stay inside R489** (neutral rate fixed; follow ECB-BASE, AUS-M, EMMA):
1. **Forward regimes on ECB-(RE)BASE's eq. 10 with no equilibrium terms.** In the dev workspace it restored internal balance in
   every run with no level specified (`stages/S8.md`, section 6). Built in the live tree at row UF's first attempt, it failed W3e:
   net foreign assets had not settled inside the solve horizon (`auspac/model/build_joint_mce.m`, ROW UF notes). The references'
   answer to slow foreign assets is the income or wealth link to consumption. AUSPAC's own test of that link is discouraging on the
   level and mildly encouraging on the speed (`stages/S3E.md`, EM2 results, R0, on the integral closure of the time): at a loading of
   0.10 NFA still ended -8, -12 and -14 % of quarterly GDP after the commodity, public and private shifts (the prediction of 2 % was
   MISSED), but its movement over the last 20 quarters to Q400 fell from 0.13 / 0.12 / 0.04 to 0.04 / 0.05 / 0.00.
2. **R0 on the reference form** (a constant plus the commodity term, as AUS-M and EMMA carry terms-of-trade terms). This accepts the
   standing gaps above, or takes R0's level from the forward model's solved long run, the idea behind AUS-M's rate expected 40 quarters
   ahead.
3. **Keep the legs** and disclose them as AUSPAC's own device for a case the reference papers do not cover.

A sensible first read is route 1's test: does eq. 10 pass W3e in MCE and HY with a stronger wealth link, given that W3e asks for the
path to have stopped moving, not for NFA to be back at zero? It needs no change to the live model until it passes.

**Correction to an earlier statement of mine in the session.** I told the principal that S3E "held NFA within 2 % of quarterly GDP on
every permanent arm" at a loading of 0.10. That sentence is S3E's pre-registered PREDICTION, which the run missed; the figures above
are the result.

## 6. Limits of this report
- I read the papers' text and tables, not model code: there is no FR-BDF or ECB-BASE source tree in the repository.
- For ECB-BASE, how fully the output gap closes after a permanent demand shift is my inference from its rule and exchange-rate
  equation; the paper does not report it.
- I did not read FR-BDF's trade equations in detail, so the size of its price-competitiveness channel is not quantified here.
- EMMA and AUS-M are covered only by the earlier programme's reads (`stages/S3E.md`, `stages/S6.md`, `stages/S8.md`), not re-read today.
- The page numbers of quotations are not given; section, equation and table numbers are.
