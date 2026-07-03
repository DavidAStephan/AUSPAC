## 17. Model properties: impulse responses

The preceding block chapters each closed with a *signature* response — the one impulse that
identifies a block's role. This chapter assembles those signatures into the systematic properties of
the assembled model. Every number quoted here is re-pinned from a fresh compile of the production
model on Dynare 7.0-arm64 / MATLAB R2026a (the 2026-06-28 ground-truth re-pin), and the unit
discipline is the two-class doctrine of §3: real quantities, gaps, growth rates and log-levels are
fraction-class (reported as percent, ×100); inflation and interest rates are percent-class (reported
in percent/quarter, ×1). Every impulse states its shock size, because the magnitudes are linear in it.

The chapter proceeds from the headline outward. §17.1 fixes the solution apparatus, the three
expectation regimes, and long-run neutrality. §17.2 is the headline — the 100bp monetary tightening,
across the VAR / MCE / HYBRID regimes — and §17.3 takes the rest of the conditional responses
(commodity, foreign demand, government spending, cost-push, term premium) in turn. §17.4 turns to the
permanent shocks — the population / NAIRU / hours / TFP supply-side coherence and the permanent
exchange-rate pass-through — and §17.5 reports the unconditional second moments. §17.6 evaluates the
operational forecast mode pseudo-out-of-sample against naive benchmarks, and §17.7 summarises.

### 17.1 Solution apparatus, the three regimes, and neutrality

AU-PAC is a pure gap/deviation system: every endogenous variable is either a stationary deviation
that is zero at steady state, or a trending $I(1)$ level whose detrended companion is zero at steady
state. The steady-state model is analytic and mostly zero — gaps at $0$, nominal anchors at their
pins, growth-rate variables at their balanced-growth drifts — with $\max|\text{static residual at }
\mathrm{dr.ys}| = 4.441\times 10^{-16}$, so there is no numerical SS solve to converge. The model
carries **389 endogenous variables** (343 declared + 46 Dynare auxiliaries), **90 exogenous shocks**
and **632 parameters** (declared as 632 tokens, of which one — `kappa_debt` — is a benign duplicate
declaration; the 2026-06-28 collision fix split the fiscal transfer-rule speed off as
$\kappa_{debt,fiscal}=0.05$, leaving the housing net-equity weight $\kappa_{debt}=0.3$, with the
fiscal block report-only so all headline IRFs are bit-identical to before the fix). These dimensions
supersede the old paper's 373 / 80 / 553.

The same `au_pac.mod` is solved under three expectation regimes, selected by a compile-time switch:

- **VAR (REGIME=0, production).** Purely backward — every present-value object is a frozen companion-VAR
  expansion, no forward jumpers. Stability is the bounded-transition condition $\max|\mathrm{eig}(T)|=1.0$
  (unit roots for the $I(1)$ levels, no explosive mode); responses are propagated from the linearised
  backward transition $T=-J_0^{-1}J_{-1}$ rather than a Blanchard–Kahn decision rule. This is the
  paper's documented end-state, the ECB-BASE-recognisable default.
- **HYBRID (REGIME=2).** Only the three financial-market present values — the term-structure $pv_i$,
  the UIP jumper $pv_{i,uip}$, and the mortgage-rate $pv_{r,lh,gap}$ — are forward; the real-side
  spending blocks and all five PAC adjustment terms stay backward. Blanchard–Kahn determinate with
  $n_{\exp}=n_{\mathrm{fwd}}=3$, $\max|\mathrm{eig}|=1.0870$.
- **full-MCE (REGIME=1).** Every present-value object forward. Determinate with
  $n_{\exp}=n_{\mathrm{fwd}}=11$, $\max|\mathrm{eig}|=1.962$.

All three gates **PASS** under the current calibration (`check_bk_var` for the VAR, `check_bk` for the
two forward regimes). The early diagnosis — that full MCE was *intrinsically catastrophic* on a
trending-`dl` core — is retired: after the two ECB-(RE)BASE-diagnosed fixes documented in the
expectations chapter (demoting the explicit real-rate Euler channel, and normalising the forward-UIP
cumulant), full MCE is bounded, determinate, and gate-passing. Model-consistent expectations survive
in the paper as a *family* of usable configurations, with the VAR shipping as production and the two
forward regimes available for scenario and robustness work.

**Long-run neutrality** is a structural property, not an estimate. Hysteresis is switched off
($\lambda_{hyst}=0$, imposed), and the FX-bearing price-level accumulators are random walks off the
gap manifold whose only monetary-shock contribution is the cumulated stationary RER gap — which, since
$s^{gap}$ is a mean-reverting AR ($\rho_s=0.775$), nets to zero. So under a monetary shock every gap,
growth rate and nominal level reverts to its pre-shock value; permanence enters only through the
orthogonal permanent innovations of §17.4. The growth-neutrality of the five PAC blocks
($b_0+\sum\mathrm{AR}+\omega+\mathrm{GN}=1$) means a permanent change in trend growth passes through
one-for-one, which is what makes the permanent supply shocks of §17.4 reach output 1:1.

### 17.2 Monetary policy transmission (the headline)

Following the wp736 §6.2 protocol, we assess a 100 basis-point annualised cash-rate tightening, which
under the percent-class shock-std doctrine is a $0.25$ quarterly-percentage-point impulse, scaled by
$0.25/\sigma_{\varepsilon^i}\approx 2.26$. The production response is a **moderate** contraction:

$$
\hat y^{au}\ \mathbf{-0.371\%\ @Q7},\qquad
\ln Q\ \mathbf{-0.394\%\ @Q8},\qquad
s^{gap}\ \mathbf{-0.995\%\ @Q5},\qquad
\pi_{au}\ \mathbf{-0.047\ \%/q\ @Q4}.
\tag{17.1}
$$

The 100bp tightening opens an output gap that troughs at **$-0.352\%$ at Q7** and a real-GDP level
that troughs at **$-0.388\%$ at Q8**; the AUD appreciates ($s^{gap}\,-0.995\%$ at Q5); CPI inflation
falls a near-flat **$-0.047\,\%/q$** at Q4 and wage inflation **$-0.147\,\%/q$**; VA-price inflation
falls **$-0.246$ annualised pp** at Q4. The 10-year yield barely moves ($-0.037\,\%/q$ at Q15, against
the $+0.25\,\%/q$ cash-rate impulse): a transitory short-rate shock leaves the long rate almost
unchanged under the expectations hypothesis, with the Fix-C term structure ($a_{1,i}=0.85$ belief-rate
AR, normalised $pv_{i,uip}$) carrying the partial repair. The rate-sensitive spending flows contract
in step — consumption growth $\Delta\ln c\,-0.233\%$ at Q2, business-investment growth
$\Delta\ln i^B\,-0.267\%$ at Q3, housing-investment growth $\Delta\ln i^H\,-0.233\%$ at Q4 —
and employment growth troughs at $-0.081\%$ at Q3. The full set of production-VAR peaks is Table 17.1.

![100bp monetary IRFs, production VAR](paper_artifacts/irf_eps_i_v3.png)

*Figure 17.1 — AU-PAC responses to a 100bp annualised cash-rate tightening
(scale $0.25/\sigma_{\varepsilon^i}\approx 2.26$), production VAR (REGIME=0, $\max|\mathrm{eig}(T)|=1.0$,
purely backward).*

#### Table 17.1 — 100bp monetary tightening, production-VAR peaks

Activity / level / growth-rate rows in % deviation (fraction-class, ×100); inflation and yield rows in
%/quarter (percent-class, ×1); $\pi^Q$ annualised. Peaks read within Q1–Q40.

| Variable | Peak | Quarter |
|---|---|---|
| Real GDP $\ln Q$ | **−0.388%** | Q8 |
| Output gap $\hat y^{au}$ | **−0.352%** | Q7 |
| CPI inflation $\pi_{au}$ | −0.047 %/q | Q4 |
| VA-price inflation $\pi^Q$ (ann pp) | −0.246 | Q4 |
| Wage inflation $\pi_w$ | −0.147 %/q | Q4 |
| Consumer-price inflation $\pi_c$ | −0.060 %/q | Q4 |
| Consumption growth $\Delta\ln c$ | −0.233% | Q2 |
| Business-inv. growth $\Delta\ln i^B$ | −0.267% | Q3 |
| Housing-inv. growth $\Delta\ln i^H$ | −0.233% | Q4 |
| Employment growth $\Delta\ln n$ | −0.081% | Q3 |
| Exchange rate $s^{gap}$ | **−0.995%** | Q5 |
| 10-year yield $i_{10y}$ | −0.037 %/q | Q15 |

The CPI response is small because the AU CPI-direct Phillips slope is genuinely flat (the slack
coefficient is insignificant); the disinflation that does occur runs through the wage channel — whose
slope, $\kappa_w=34.32$, is the estimated OLS slack slope $0.3432$ ($t=-2.96$,
re-scaled and routed via Fix-C) — and through the FX/import pass-through. This is honest: monetary
disinflation here is modest, the wage-to-CPI leg carrying it rather than a steep activity slope.

The **housing/wealth block** carries the transmission deeper into household balance sheets. Under the
100bp tightening, house prices trough at $ph^{gap}\,-1.224\%$ (Q7), the wealth-gap composite at
$-0.859\%$ (Q18), property-income at $-0.889\%$ (Q11), housing turnover at $-0.692\%$ (Q7), and
household leverage at $d2y^{gap}\,-0.179\%$ (Q9); the user cost of capital rises $+0.078$ (Q1). These
are the variable-rate cash-flow and net-equity-wealth channels that are central to Australian
transmission.

#### 17.2.1 Regime ordering and the forward-amplification verdict

The three regimes give a clean ordering on the monetary gap trough (Table 17.2). The financial-market
forward jumpers **amplify** the contraction: HYBRID, where only those jumpers are forward, is the
deepest ($-0.401\%$); full MCE, which *additionally* makes the real-side present values forward, is a
touch shallower ($-0.386\%$) because the real-side forward-smoothing — agents anticipating the
within-window reversion — partly offsets the financial amplification; and the backward VAR is
shallowest ($-0.352\%$). So the ordering by depth is **VAR $<$ MCE $<$ HYBRID**.

#### Table 17.2 — 100bp monetary IRF by expectation regime

| Variable (peak) | VAR (REGIME=0) | full-MCE (REGIME=1) | HYBRID (REGIME=2) |
|---|---|---|---|
| Output gap $\hat y^{au}$ | **−0.352% @Q7** | −0.379% @Q7 | −0.415% @Q7 |
| Real GDP $\ln Q$ | **−0.388% @Q8** | −0.441% @Q8 | −0.522% @Q16 |
| VA-price infl. $\pi^Q$ (ann pp) | −0.246 @Q4 | −0.062 @Q3 | −0.260 @Q4 |
| Exchange rate $s^{gap}$ | **−0.995% @Q5** | −0.561% | −0.822% |
| BK / $n_{\exp}$ | backward; $\max\lvert\mathrm{eig}\rvert=1.0$ | $11/11$; $1.962$ | $3/3$; $1.0870$ |
| Stability gate | PASS | PASS | PASS |

The economic reading is the financial-jumper channel. The UIP/rate present values price the persistent
expected tightening into a larger AUD appreciation and, via the (now correctly-signed) export-vs-FX
leg, a net-export contraction; in HYBRID that amplification is unopposed. This is where AU-PAC
**diverges from FR-BDF**: there the forward financial variables amplify (which AU-PAC reproduces) but
the forward *non-financial* variables dampen strongly, pulling full MCE *below* the backward VAR. In
AU-PAC the real-side look-through is too weak to overturn the financial amplification — consumption
error-corrects to an output-driven target rather than to a forward present value of income, and the one
forward income object reaches output only weakly — so full MCE stays *above* the VAR. The production
model nonetheless ships VAR, byte-identically, with the bounded forward regimes sitting alongside it.

The long run is money-neutral in all three regimes: the output gap reverts within the conventional
window, and the real level over several hundred quarters via the slow capital/capacity channel
($\ln Q$ ends $-0.0145\%$ at Q200 in the VAR), with no permanent shift.

### 17.3 Conditional responses to the other shocks

The production VAR's stability gate bounds all the conditional shocks, so the responses below are
production output, not diagnostics. Each is quoted at its policy-relevant scale under the class-consistent
doctrine (a "1pp" quantity shock is $0.01$ in fraction units), and the scale is stated with each.

**10% commodity-price boom** ($\varepsilon^{pcom}$, scale 1.54; Figure 17.2). A slow capacity-export
cycle: real GDP climbs to **$+0.449\%$ at Q40** while the output gap *dips negative early* at
**$-0.132\%$ at Q8** (demand lags the supply build-out). It is inflationary on impact
($\pi_{au}\,+0.140\%$ at Q1, $\pi^Q\,+1.449$ at Q1) and appreciates the AUD sharply
(**$s^{gap}\,-4.131\%$ at Q12**); business-investment growth jumps $\Delta\ln i^B\,+0.689\%$ (Q2). The
terms-of-trade income channel reaches households weakly through property income
($prop_H\,+0.409\%$, the Option-A leg; $ph^{gap}\,+0.270\%$, $wealth^{gap}\,+0.082\%$), as the ABS
estimation finds — small but present, not zero. The large commodity-currency appreciation is a
deliberate commodity-exporter feature, on the high side of external AU-DSGE comparators; we disclose
it as such rather than as a defect.

![10% commodity IRFs](paper_artifacts/irf_eps_pcom_v3.png)

*Figure 17.2 — 10% commodity-price boom ($\varepsilon^{pcom}$, scale 1.54), production VAR.*

**1pp foreign-demand shock** ($\varepsilon^{q\_us}$, scale 0.90; Figure 17.3). Mildly expansionary:
$\ln Q\,+0.059\%$ (Q40), $\hat y^{au}\,+0.043\%$ (Q4), $\pi_{au}\,+0.010\%$,
$\Delta\ln i^B\,+0.047\%$ (Q12). The AUD **depreciates** ($s^{gap}\,-0.528\%$ at Q19): a foreign-demand
expansion raises expected US rates and the rate differential moves against the AUD, the audit-M1 UIP
sign.

![1pp foreign-demand IRFs](paper_artifacts/irf_eps_q_us_v3.png)

*Figure 17.3 — 1pp foreign-demand shock ($\varepsilon^{q\_us}$, scale 0.90), production VAR.*

**1pp government-spending shock** ($\varepsilon^{g}$, scale 3.33; Figure 17.4). Real GDP
**$+0.397\%$ at Q4** with the output gap moving with it ($+0.395\%$ at Q4) and prices essentially
unmoved ($\pi_{au}\,+0.0004\%$). This is a substantially *smaller* multiplier than earlier drafts
reported (which quoted $\ln Q\,+1.49\%$): the demand-determined-non-market rebuild makes a tax-financed
own-production provision a **supply-side** expansion (government output is produced, balanced-budget
netting closes the demand loop), not a large demand multiplier. Consumption is crowded out a little
($\Delta\ln c\,-0.080\%$).

![1pp government-spending IRFs](paper_artifacts/irf_eps_g_v3.png)

*Figure 17.4 — 1pp government-spending shock ($\varepsilon^{g}$, scale 3.33), production VAR.*

**1pp cost-push shock** ($\varepsilon^{pQ\_nm}$, scale 1.43; Figure 17.5). The nominal block lights up:
$\pi_{au}\,+0.819$ (Q1), $\pi_c\,+1.120$ (Q1), $\pi^Q\,+1.045$, $\pi_w\,+0.966$; the AUD depreciates
through the inflation differential ($s^{gap}\,+5.262\%$ at Q2); business-investment growth contracts
sharply ($\Delta\ln i^B\,-2.391\%$ at Q3) and output rises modestly on impact ($\ln Q\,+0.145\%$).

![1pp cost-push IRFs](paper_artifacts/irf_eps_pQ_nm_v3.png)

*Figure 17.5 — 1pp cost-push shock ($\varepsilon^{pQ\_nm}$, scale 1.43), production VAR.*

**100bp term-premium shock** ($\varepsilon^{tp}$, scale 5.00; Figure 17.6). Passes one-for-one into the
long yield ($i_{10y}\,+0.250$ at Q1) and contracts the rate-sensitive real side:
$\ln Q\,-0.254\%$ (Q9), $\hat y^{au}\,-0.195\%$ (Q7), $\Delta\ln i^B\,-0.573\%$ (Q4),
$s^{gap}\,-1.315\%$ (Q6). It is the cleanest illustration of the WACC/term-structure leg in isolation.

![100bp term-premium IRFs](paper_artifacts/irf_eps_tp_v3.png)

*Figure 17.6 — 100bp term-premium shock ($\varepsilon^{tp}$, scale 5.00), production VAR.*

A consolidated output view across the headline shocks is given in the overview panel,
`paper_artifacts/irf_overview_output_v3.png` (Figure 17.7).

The housing/fiscal-property block adds two further signatures worth recording. A **house-price shock**
($\varepsilon^{ph}$, $1\sigma=0.0162$) traces the wealth$\to$consumption$\to$GDP arc:
$ph^{gap}\,+2.156\%$ (Q2) $\to$ $wealth^{gap}\,+0.660\%$ (Q6) $\to$ $\ln C\,+0.219\%$ (Q9) $\to$
$\ln Q\,+0.071\%$ (Q4). A **+1pp stamp-duty shock** ($\varepsilon^{stamp}=0.01$) capitalises into
house prices and propagates through the same arc with the opposite sign: $ph^{gap}\,-1.721\%$ (Q8),
$wealth^{gap}\,-0.739\%$, $\ln C\,-0.407\%$ (Q24), with turnover falling sharply ($to^{gap}\,-4.694\%$).
Both arcs are order-1 and modest, consistent with the weak-but-present AU wealth-MPC estimates.

### 17.4 Permanent shocks: supply-side coherence and exchange-rate pass-through

The conditional shocks above are all transitory — gaps that revert. The model is also designed to be
coherent under *permanent* supply-side shocks, which is the test the growth-neutral PAC construction
exists to pass. Table 17.3 reports the long-run GDP response to each permanent supply margin.

#### Table 17.3 — Permanent supply shocks: long-run GDP response (production VAR)

| Permanent shock | Long-run $\ln Q$ | Per-capita / verdict |
|---|---|---|
| +1% population ($\varepsilon^{pop\_bar}$) | **+0.991%** (ratio 0.991) | per-capita $\approx$0; 1:1 $\checkmark$ |
| −1pp NAIRU ($\varepsilon^{u^*}$, $\rho\to1$) | **+1.05%** (emprate +0.0105) | enters effective labour supply $\checkmark$ |
| +1% trend hours ($\varepsilon^{h^*}$, $\rho\to1$) | **+1.000%** | intensive margin 1:1 $\checkmark$ |
| +1% participation ($\varepsilon^{lfp^*}$) | scales to potential | $\checkmark$ |
| +1 s.d. TFP ($\varepsilon^{gprod}$) | **+1.068%** | Harrod-neutral, $\approx$1:1 $\checkmark$ |
| +1 s.d. labour-aug TFP ($\varepsilon^{\lambda_N,LR}$) | +0.099% | permanent $\checkmark$ |

The four-margin coherence is the payoff of the effective-labour-supply rebuild. A permanent +1%
population raises GDP one-for-one ($+0.991\%$) with per-capita output unchanged — no double-count and
no spurious Okun/rate response. A −1pp permanent reduction in the NAIRU raises the employment rate by
$+0.0105$ (the $(1-u^*)$ effective-supply correction) and lifts GDP $+1.05\%$, with the additive NAIRU
shifter and the wage-Phillips $u^*$ leg both removed. A permanent +1% in trend hours raises GDP
exactly $+1.000\%$ on the intensive margin. And, because productivity is labour-augmenting
(Harrod-neutral, $\lambda_N$, with the desired capital–output ratio $k^*\to0$), a +1 s.d. TFP innovation
reaches GDP $\approx 1{:}1$ ($+1.068\%$) rather than over-accumulating capital. All four margins are
real — they raise potential output — and none disturbs the nominal block.

#### 17.4.1 Permanent exchange-rate pass-through

The price-bearing levels are random-walk accumulators off the gap manifold, driven by a permanent
depreciation shock $\varepsilon^{e\_perm}$ orthogonal to the monetary shock. Pass-through is the
price-level move at Q200 divided by the permanent FX move (normaliser $e^{level}=0.01000$ at Q200, a
+1% permanent depreciation); the ratios are normalisation-invariant. Table 17.4 reports them.

#### Table 17.4 — Permanent FX pass-through (+1% permanent depreciation, $\varepsilon^{e\_perm}$, @Q200)

| Price level | Level @Q200 | **Pass-through** |
|---|---|---|
| Import (non-energy) $p^{M,ne}$ | +0.00571 | **0.571** |
| Energy import $p^{M,e}$ | +0.00805 | **0.805** |
| Export $p^{X}$ | +0.00688 | **0.688** |
| VA price (non-mining) $pQ_{nm}$ | +0.00025 | **0.025** |
| **Consumer $p^{C}$** | +0.00143 | **0.143** |

**Border ERPT is fast and near-complete** — energy 0.805, export 0.688, non-energy import 0.571 — and
pass-through is genuinely low only at the consumer (0.143) and on domestic value added (0.025). Both
low numbers are mechanical consequences of AU-validated structural shares: the consumer figure is the
import weight $\omega_{pc}=0.23$ in the consumption deflator, and the VA figure is the very slow
real-RER ECM speed $\theta_{rer}=0.0067$ operating on a domestic-content aggregate. Real-neutrality is
confirmed: $\ln Q$, $s^{gap}$ and $\hat y^{au}$ are all $\approx 0$ at Q200; only the nominal levels
move permanently. The four ECM *speeds* and *short-run* pass-throughs are AU-estimated and
(bar the borderline export speed) strongly significant, but the *long-run cointegrating weights* are
FR-BDF-anchored where the ~55-year foreign-price trend leaves the Engle–Granger ADF statistics
borderline; the magnitudes should be read with that imposition in mind. (The consumer figure is 0.143
in the current re-pin, slightly below the 0.151 of earlier drafts.)

A second permanent channel is the **Dutch-disease RER trend**. A permanent terms-of-trade shock
($\varepsilon^{tot\_perm}$, $1\sigma=0.05$) is real-neutral on the GDP *level* ($\ln Q\approx 0$ at
Q200) but carries a **permanent real-exchange-rate appreciation** ($s^{gap}=+0.0725$ at Q200, via the
$s^{bar}$ permanent-FX trend, $\theta_{rer,com}=0.107$). The Dutch-disease effect thus shows as a
permanent relative-price / RER shift, not a permanent output loss — the resource-reallocation
mechanism captured at the price margin.

### 17.5 Stochastic moments

Run under the production VAR at $N=20{,}000$ (2000-period burn-in, fixed seed), the model's
unconditional standard deviations track the data to order one for the central real and nominal
variables (Table 17.5). The simulated-to-data ratios are: output gap 1.76, consumption growth 1.02,
business-investment growth 1.72, CPI inflation 1.33, wage inflation 0.79, US output gap 0.99. Two
ratios are deliberately off unity and are disclosed as properties, not bugs: the cash rate (3.12,
reflecting $\sigma_{\varepsilon^i}=0.1105$ smoothed by $\lambda_i=0.9576$) and the exchange-rate gap
(4.08), which carries the deliberately UIP-calibrated FX variance. The 10-year yield (0.61) is
correspondingly low because the tamed Fix-C beliefs damp long-rate variance. COVID inflates the data
standard deviations throughout, which biases the ratios downward in level. The agriculture carve-out
is innocuous: $\mathrm{std}(\hat y^{au})=1.835\approx\mathrm{std}(\hat y^{nonfarm})=1.831$ (farm
weather adds only 0.004).

#### Table 17.5 — Unconditional std ratios, simulated vs data (production VAR, $N=20{,}000$)

| Variable | Class | sim std | data std | ratio |
|---|---|---|---|---|
| $\hat y^{au}$ | F (×100) | 1.83 | 1.04 | 1.76 |
| $\Delta\ln c$ | F (×100) | 1.81 | 1.78 | 1.02 |
| $\Delta\ln i^B$ | F (×100) | 4.79 | 2.79 | 1.72 |
| $\pi_{au}$ | P (×1) | 0.79 | 0.60 | 1.33 |
| $\pi_w$ | P (×1) | 0.91 | 1.16 | 0.79 |
| $i_{au}$ | P (×1) | 0.41 | 0.13 | 3.12 |
| $i_{10y}$ | P (×1) | 0.32 | 0.53 | 0.61 |
| $\hat y^{us}$ | F (×100) | 1.87 | 1.88 | 0.99 |
| $s^{gap}$ | F (×100) | — | — | 4.08 |

### 17.6 Pseudo-out-of-sample forecast evaluation

The model's operational forecast mode — the production VAR regime, a residual-replay jump-off and
add-factor decay $\rho_{af}=0.5$, coefficients held fixed at their full-sample values — is evaluated
in a recursive pseudo-out-of-sample exercise over 36 expanding-window origins, 2015Q1–2023Q4, on the
1993Q2–2024Q4 vintage (`results_forecast_eval_mh.txt`, `forecast_backtest_mh.m`). At each origin the
model forecasts $h=1,2,4,8$ quarters ahead and is scored against a random walk and an AR(1) with
intercept *re-fit at each origin* on data through the origin; because COVID dominates several target
quarters, every cell is reported both for the full origin set and excluding the 2020Q1–2021Q4
jump-offs. GDP growth is not itself among the ten forecast observables, so consumption growth
$\Delta\ln c$ is the observable-space real-activity growth measure; the cash-rate RMSE is annualised
(×4).

#### Table 17.6 — Recursive pseudo-OOS RMSE ratios, model vs benchmarks (ratio < 1 = model wins)

| Variable | $h$ | $N$ | RMSE | vs RW | vs AR(1) | $N$ exC | vs RW exC | vs AR(1) exC |
|---|---|---|---|---|---|---|---|---|
| $\pi_{au}$ (% q/q) | 1 | 36 | 0.63 | 0.81 | 0.96 | 28 | 1.17 | 0.98 |
| | 2 | 36 | 0.78 | 0.96 | 1.13 | 28 | 1.16 | 1.12 |
| | 4 | 36 | 0.78 | 0.91 | 1.10 | 28 | 0.94 | 1.07 |
| | 8 | 32 | 0.79 | 0.76 | 1.09 | 24 | 0.79 | 1.02 |
| $\hat y^{au}$ (pp) | 1 | 36 | 1.77 | 1.10 | 1.25 | 28 | 2.45 | 1.98 |
| | 2 | 36 | 2.38 | 1.11 | 1.40 | 28 | 1.15 | 1.19 |
| | 4 | 36 | 2.49 | 1.07 | 1.46 | 28 | 1.20 | 1.31 |
| | 8 | 32 | 2.87 | 1.00 | 1.59 | 24 | 1.22 | 1.46 |
| $i_{au}$ (ann. pp) | 1 | 36 | 0.07 | 0.81 | 0.80 | 28 | 0.59 | 0.58 |
| | 2 | 36 | 0.15 | 0.94 | 0.92 | 28 | 0.69 | 0.68 |
| | 4 | 36 | 0.30 | 1.05 | 1.02 | 28 | 0.93 | 0.91 |
| | 8 | 32 | 0.47 | 0.95 | 0.88 | 24 | 1.24 | 1.19 |
| $\Delta\ln c$ (% q/q) | 1 | 36 | 3.32 | 0.71 | 0.72 | 28 | 1.62 | 1.21 |
| | 2 | 36 | 3.09 | 0.66 | 0.70 | 28 | 1.07 | 1.03 |
| | 4 | 36 | 3.05 | 0.68 | 0.73 | 28 | 0.98 | 0.99 |
| | 8 | 32 | 3.21 | 0.68 | 0.65 | 24 | 0.97 | 0.98 |

*RMSE column = model RMSE, full origin set, in the units shown. "exC" columns exclude the
2020Q1–2021Q4 jump-offs (forecast targets may still fall in COVID quarters).*

The verdict is competitive-with-naive rather than dominant, and the pattern is informative. On the
full origin set the model beats the random walk in 12 of 16 variable–horizon cells — most clearly
for inflation at longer horizons (0.76 at $h=8$, mean reversion to the anchor doing the work; the
equation-level one-step check in `results_forecast_eval.txt` shows the same sign, the estimated CPI
Phillips beating both RW and AR(1)) and for the cash rate at short horizons —
but the recursively re-fit AR(1) is the harder benchmark (8 of 16). The output gap is the disclosed
weak spot: $\hat y^{au}$ is so persistent that the random walk is a strong forecaster, and the
residual-replay/add-factor forecast never beats either benchmark at any horizon. The COVID caveat
cuts both ways: the striking full-sample consumption-growth ratios ($\approx 0.7$ at every horizon)
are earned mostly at COVID jump-offs, where the model's mean reversion beats mechanical
extrapolation of extreme quarters, and ex-COVID they collapse to parity — while one-step inflation
skill ex-COVID flips *against* the model (1.17 vs RW). The honest reading is that the model's
forecast value lies in multi-step inflation and rate paths and in scenario coherence, not in
out-forecasting simple benchmarks one quarter ahead.

### 17.7 Summary of model properties

The assembled model has five properties. (1) **Monetary transmission is moderate and money-neutral**:
a 100bp tightening troughs at $\hat y^{au}\,-0.371\%$ (Q7) / $\ln Q\,-0.394\%$ (Q8), with the AUD
appreciating $-0.995\%$, a near-flat CPI ($-0.047\,\%/q$, the wage channel carrying the disinflation),
a small 10-year-yield move ($-0.037\,\%/q$), and reversion to the balanced-growth path with no
permanent shift. (2) **The regime ordering is itself a result**: VAR $<$ MCE $<$ HYBRID
($-0.371\% < -0.386\% < -0.402\%$), the forward financial jumpers *amplifying* the contraction — the
reverse of FR-BDF's net dampening, because AU-PAC's real-side look-through is too weak to overturn the
financial amplification; all three regimes are bounded and gate-passing. (3) **The conditional
responses are production-grade and correctly signed**: a slow commodity capacity-export cycle
($\ln Q\,+0.449\%$ at Q40, AUD $-4.131\%$), a mildly expansionary foreign-demand shock with the AUD
depreciating, a modest supply-side government multiplier ($+0.397\%$, down from the old $+1.49\%$ after
the demand-determined-non-market rebuild), a sharp cost-push nominal response, and a one-for-one
term-premium pass-through. (4) **The permanent supply margins are coherent**: population, NAIRU, hours
and TFP all reach GDP $\approx 1{:}1$, and permanent exchange-rate pass-through is fast at the border
(0.57–0.81), low at the consumer (0.143) and on domestic VA (0.025), and real-neutral, with a
permanent Dutch-disease RER trend on a permanent terms-of-trade move. (5) **The second moments track
the data to order one** for the central variables, with the deliberately calibrated FX and cash-rate
variances disclosed. Every magnitude traces to the live model under its production VAR default and to
a committed re-pin artifact.
