## 19. Conclusion

This paper has presented AU-PAC, a semi-structural macroeconomic model of the Australian
economy in the FR-BDF / ECB-BASE tradition (Lemoine et al. 2019, wp736; Dubois et al. 2026,
wp1044; Angelini et al. 2025, ECB-MC). It combines polynomial-adjustment-cost (PAC) behavioural
blocks that error-correct toward cointegrating targets with expectations supplied either by an
insulated belief companion (the production VAR regime) or by genuine forward recursions (the
HYBRID and full-MCE regimes). The contribution is not a new estimation method but a faithful
port of a mature euro-area architecture onto the supply side and external structure of a small,
open, net-commodity-exporting economy — and the discipline of saying, block by block, what is
estimated, what is imposed from theory, and what is calibrated because the ~55-year Australian
sample cannot identify it.

This concluding chapter does three things. §19.1 states what AU-PAC contributes. §19.2 collects
the four central substantive findings developed across the body — muted commodity transmission,
the downstream exchange-rate-pass-through (ERPT) asymmetry, the wealth/income consumption arc,
and the four-margin labour-supply coherence. §19.3 sets out the limitations the model discloses
rather than conceals. §19.4 gives the directions that follow. Every number repeated here is the
production-VAR (REGIME=0) value of the body chapters; the units doctrine of §3 applies (real
quantities and gaps in percent, ×100; inflation and rates in percent/quarter, ×1), and every
impulse states its shock size.

### 19.1 What AU-PAC contributes

AU-PAC's contribution is a three-way join that the reference family does not carry in one model.
First, it Australianises the FR-BDF supply side into a **five-way gross-value-added partition**
(mining, non-mining market, non-market public, ownership of dwellings, agriculture; shares
summing to unity), with the full nonlinear-CES PAC engine on the non-mining-market workhorse and
thinner supply or statistical-trend blocks on the other four, closed by the **F2
gap-as-residual** flip $\hat y^{au}_t = \ln Q_t - \ln Q^N_t$ that ties the bottom-up production
aggregate to the expenditure side. Second, it carries the **ECB-MC household income-and-wealth
arc** — a wealth-anchored cointegrating consumption target, three income sources, and a
stock-flow-consistent saving→wealth loop — alongside a granular Australian **housing
credit/transaction complex** (variable-rate mortgage repricing, endogenous debt-service ratio,
leverage, turnover, stamp duty and ownership-transfer costs, net-equity wealth) that is
best-in-class among the comparators. Third, it adds resource-exporter content with no
single-sector euro-area counterpart: a commodity-currency channel, a **permanent Dutch-disease
real-exchange-rate trend** routed through level targets only, forward-PAC mining investment with
a full commodity trend/cycle decomposition, and China (not the US) as the world-demand price
signal. The whole is a pure gap/deviation system — no numerical steady-state solve
($\max|\text{static residual}| = 4.4\times10^{-16}$), long-run neutral by construction
($\lambda_{hyst}=0$), and gate-passing in all three expectation regimes (VAR backward,
$\max|\mathrm{eig}(T)|=1.0$; HYBRID $n_{\exp}=3$, $\max|\mathrm{eig}|=1.087$; full-MCE
$n_{\exp}=11$, $\max|\mathrm{eig}|=1.962$). The compiled model has **389 endogenous variables,
90 exogenous shocks, and 632 parameters**.

The headline transmission case is moderate and money-neutral: a 100 bp cash-rate tightening
($\varepsilon^i$, scale $0.25/\sigma\approx2.26$) troughs the output gap at **−0.371% @Q7** and
real GDP at **−0.394% @Q8**, appreciates the AUD ($s^{gap}$ **−0.995% @Q5**), and lowers CPI only
−0.047 %/q, with all levels reverting to $\approx$0 by Q200. A result in its own right is the regime
ordering of the gap trough — **VAR (−0.371%) < full-MCE (−0.379%) < HYBRID (−0.415%)** — in which
the forward *financial* jumpers amplify transmission. This is the reverse of FR-BDF, where forward
*non-financial* dampening pulls full MCE below the backward VAR; in AU-PAC the real-side
look-through is too weak to overturn the financial amplification, because consumption
error-corrects to an output-driven target and the one forward income object reaches output only
weakly. The production model nonetheless ships the VAR regime byte-identically, the documented
ECB-BASE default.

### 19.2 The central findings

**Muted commodity transmission to domestic demand.** Australia is a net commodity exporter, so
the terms of trade are textbook the dominant driver of the cycle. AU-PAC reproduces the
*direction* but finds the transmission to *domestic demand* genuinely weak — a substantive
result, not a residual error. A 10% commodity boom ($\varepsilon^{pcom}$, scale 1.54) raises real
GDP only **+0.449% by Q40** on a slow capacity-driven climb, with the output gap *dipping*
negative early ($\hat y^{au}$ **−0.132% @Q8**, demand lagging the supply build), an inflationary
impact ($\pi_{au}$ +0.140 %/q, $\pi^Q$ +1.449 ann.pp), a sharp AUD appreciation ($s^{gap}$
**−4.131% @Q12**), and a mining-capex jump ($\Delta\ln i^B$ +0.689). The household arc is faint
(property income +0.409%, $\ln C$ via wealth small). Three estimated facts carry it: the mining
supply chain is thin, rate-insensitive ($\sigma_{ibm}=0$) and ~80% foreign-owned
($\phi_{fo}=0.70$, so the windfall leaks abroad); the household terms-of-trade income channel is
present but tiny (the rebuilt Option-A leg, $\alpha_{prop,com}=0.01$ on $pcom^{level}$ — "present
and empirically small," not the earlier draft's "dead"); and the fiscal windfall is saved rather
than spent (corporate-tax revenue loads on the commodity gap, $\chi\approx0.24$, $t=3.8$, but
discretionary spending does not, $t=-1.1$). This agrees in sign and roughly-half-size with
RBA-DSGE (RDP 2015-07), and AU-PAC adds the explicit *why*.

**Downstream-of-the-border ERPT asymmetry.** The best-known Australian price fact — low
pass-through of the exchange rate to consumer prices — is located in AU-PAC *downstream of the
dock*, not at it. A permanent +1σ depreciation ($\varepsilon^{e\_perm}$) passes through at Q200
**0.571** to non-energy import prices, **0.805** to energy imports, and **0.688** to export
prices — fast and near-complete at the border — but only **0.143** to consumer prices (via the
$\omega_{pc}=0.23$ import weight) and **0.025** to domestic value-added prices (the
$\theta_{rer}=0.0067$ VA-price↔real-RER speed). The result is real-neutral ($\ln Q$, $s^{gap}$,
$\hat y^{au}$ revert to $\approx$0). This carries the documented low-*consumer*-ERPT stylised fact
without the earlier model's pathology of zero *border* pass-through, and it is the mechanism
behind the commodity muting: the AUD appreciation in a boom barely lowers consumer prices and so
delivers little real-income gain.

**The wealth/income consumption arc.** The household block was restructured most heavily of all,
placing wealth and three income sources in the I(1) cointegrating target (the ECB-MC `DE_HH_OCOR`
form) so that wealth carries a genuine long-run marginal propensity to consume, with the
permanent-income elasticity restored to its ECB unit-elastic value ($a_{c,yh}=0.419$, replacing
the earlier 0.10 that was wrongly thought to break Blanchard–Kahn) and a stock-flow-consistent
saving→wealth loop closing the balance-sheet identity. The arc is live but modest, consistent
with weak-but-present Australian wealth-MPC estimates: a house-price shock ($\varepsilon^{ph}$,
$1\sigma=0.0162$) traces wealth_gap **+0.66% @Q6** → $\ln C$ **+0.22% @Q9** → $\ln Q$ **+0.071%
@Q4**, and a +1 pp stamp-duty rise capitalises into house prices with the opposite sign (house
−1.72%, wealth −0.74%, $\ln C$ −0.41% @Q24). No reference model carries mortgage turnover or
mortgage-equity-withdrawal, and only PEER-A separates a single housing-wealth aggregate.

**Labour-supply coherence.** The four-margin **effective labour supply** — population,
participation, hours, and the NAIRU entering through the employment-rate factor $(1-u^*)$ — makes
the model coherent under permanent supply shocks, the test the growth-neutral PAC construction
exists to pass. A permanent +1% population raises GDP exactly 1:1 (**+0.991%**, per-capita $\approx$0,
no employment double-count and no spurious Okun/rate response); a −1 pp NAIRU lifts GDP
**+1.05%** through effective supply (the additive NAIRU shifter and the wage-Phillips $u^*$ leg
both removed); +1% trend hours gives exactly **+1.000%**; and, with Harrod-neutral
labour-augmenting productivity ($k^*\to0$), a +1 s.d. TFP innovation reaches GDP $\approx$1:1
(**+1.068%**) rather than over-accumulating capital. These four margins anchor the supply side
without disturbing the nominal block.

### 19.3 Disclosed limitations

The model's credibility rests on naming what it cannot cleanly identify. **Borderline
cointegration:** the Engle–Granger ADF statistics on all four AU-estimated deflator ECMs are
borderline (−1.84 to −2.77 against the conventional −3.4 threshold), because the ~55-year
foreign-price trend prevents the data from separating the long-run weights; AU-PAC therefore
*imposes* the FR-BDF cointegrating weights and *estimates* only the load-bearing ECM speeds and
short-run pass-throughs — strongly significant except the borderline export speed, retained under
the OLS-over-calibration convention. **Calibration wedges:** the household commodity loading
($\alpha_{prop,com}=0.01$) rests on a weak/insignificant ABS estimate; the commodity-currency
loading $\beta_{s,tot}=0.0003$ is held at a calibrated working value, well below its large,
significant data point ($+0.107$, $t=6.7$), deliberately to avoid double-counting the UIP
appreciation; the belief–live policy-rate detune (live $\lambda_i=0.9576$ versus belief
$a_{1,i}=0.85$) buys bounded resonance at the cost of a still-*partial* term-structure repair
($i_{10y}$ moves only −0.037 in the headline tightening); and several slow-moving labour-supply
trends are calibrated against RBA/Treasury anchors rather than freshly estimated. **Offline
levels steady state:** the model runs in pure deviation form, so its balanced-growth *levels* and
great ratios are reconstructed offline rather than solved in-model — the native trending-target
(`dl`) solve remains upstream-blocked, and the `ll`→`dd` conversion infrastructure is built
bit-identically but not yet turned on. **The $\alpha_k$ gross-vs-net wedge:** the legacy
gross-VA capital share ($\alpha_k=0.45$) is inconsistent with the net-accumulation share (~0.232)
the two $K/Y$ closures imply; $\alpha_k$ is now a retained-but-superseded single-sector legacy
object (the live CES capital share is $\alpha_{nm}=0.35$, and productivity enters Harrod-neutral
with $k^*\to0$), but a coordinated supply-block recalibration to reconcile the two shares — which
cascades into the TFP and growth drifts — is still outstanding. Finally, the European
reference-model gap audit (the W1–W9 work packages) covered FR-BDF / ECB-MC / ECB-BASE but did
not systematically benchmark the AU peers MARTIN / peer AU models, so that comparison is on signs
and structure, not on like-for-like estimated IRFs; and AU business investment structurally
*rejects* the wp1044 PAC restriction even on a clean ex-mining series, so its deep parameters are
borrowed from the better-identified French economy with AU dynamics entering through the
surrounding model.

### 19.4 Directions

Two structural frontiers dominate the agenda. The first is the **nominal $P\cdot Q$ migration**:
moving the expenditure aggregates off fixed shares onto endogenous nominal $P\cdot Q$ aggregation,
with first-class nominal lines ($\ln Y^{EN}$, $\ln C^N$, $\ln I^{BN}$, …) already carried as a
report-only overlay reconciled to GDP-E = GDP-P at machine precision — the endogenous-share
turn-on is the next step. The second is the **in-model levels (`dl`) conversion**: the `ll`→`dd`
de-drift infrastructure exists bit-identically through its scaffolding phases, but the live
trending-target solve is blocked because the PAC targets load the trending potential accumulator
$\ln Q^N$; restructuring those targets into clean I(1) components would let the native forward-PAC
operator run the exact discounted recursion and bridge AU-PAC to the project's stated end-state, a
genuine ECB-MC trending-target model. Around these sit the supporting refinements: reconciling the
$\alpha_k$ capital-share wedge in a coordinated supply pass; sharpening the deflator cointegrations
through longer or instrumented identification; pinning the commodity-income and DSR→consumption
loadings on better data and microdata moments; a channel-decomposition exercise of the
Mulqueeney-et-al. (2025) type, now that the cash-flow and wealth chains are structural; and adding
the omitted self-employed sector. None is load-bearing for the present results, all of which trace
to the live production model under its VAR default and to a committed re-pin artifact.

AU-PAC is, in the end, an exercise in disciplined fidelity: it imports a mature PAC architecture,
adapts it to the structural facts of a commodity-exporting open economy, and is candid about the
boundary between what the Australian data identify and what it borrows or calibrates. Its central
claims — muted commodity transmission, a downstream ERPT asymmetry, a modest but coherent
wealth/income arc, and a labour-supply block that responds 1:1 to permanent supply — are stated
with their estimation status attached, which is what makes them usable.
