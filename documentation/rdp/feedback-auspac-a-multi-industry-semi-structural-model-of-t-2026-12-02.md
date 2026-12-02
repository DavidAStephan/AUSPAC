# AUSPAC: A Multi-Industry Semi-Structural Model of the Australian Economy

**Date**: 12/2/2026, 1:22:42 PM
**Domain**: Economics
**Taxonomy**: academic/research_paper
**Filter**: Active comments

---

## Overall Feedback

Here are some initial reactions from a close read of the manuscript, focusing on how the empirical evidence, structural decompositions, and technical derivations support the paper's conclusions about AUSPAC's policy readiness.

**Certification coverage of the published build**

A central question for readers assessing whether the model of record meets its declared standards is the version gap across the certification exhibits in Section 11. Section 11.1 reproduces an all-pass scoreboard from an earlier build, and Section 11.2 reports 87 long-run failures from a subsequent build (`662c5b76bc38`), whereas the headline impulse responses come from build `547db798bba7`, which has been checked only against the light battery and selected forward-solution walls.

Although the text notes these build differences, the intervening revisions to the exchange-rate closure and to spending expectations bear directly on the slow capital and external adjustment that the omitted long-run tests examine. Solving the standard shock set confirms solvability rather than compliance with the exact long-run criteria. Running the existing full battery on the frozen published build and consolidating passes, failures, waivers, and unrun tests into a single version-specific scoreboard would tie the readiness assessment directly to the model documented in the text.

**Isolating expectations formation across regimes**

Readers examining the three-regime comparisons may ask whether the spread across R0, HY, and MCE cleanly isolates expectations formation. In Section 3.3, moving between regimes changes more than the forecasting rule: HY replaces the discounted belief-based yield with a forty-quarter average, while MCE applies a one-lead recursion to live targets that include terms absent from some belief targets.

Subtracting each regime's own no-shock path removes baseline level differences, yet in a nonlinear model it does not remove how the response depends on that baseline or its calibration. Similarly, evaluating the native PAC expectation along an already-solved MCE path does not establish what happens once the system is re-solved. Interpreting the regime spread in the Conclusion as uncertainty attributable to expectations formation alone therefore goes beyond what the comparison separates. For the headline monetary experiment, holding baseline calibrations and target coverage fixed where possible, switching forecast rules in stages, and re-solving with the native higher-order PAC form would isolate these effects; otherwise, presenting the spread as sensitivity to the three regime designs as implemented would keep the claim aligned with the exercise.

**Evaluating the industry partition in the commodity experiment**

The Introduction motivates the five-way value-added partition on the grounds that a single production block would get the signs wrong in commodity and terms-of-trade simulations. In Sections 4 and 9, however, the analysis demonstrates that the five sectors reconcile and traces the channels operating within AUSPAC, rather than showing that the sectoral treatment reverses any sign relative to an aggregate specification.

A related point arises in the peer comparisons. The Abstract frames the larger GDP and real exchange-rate responses to a permanent 10 per cent commodity-price rise as differences from comparable models, even though Section 11.4 notes that the peer shocks are temporary and Table 11 places R0's quarter-200 GDP response alongside forward-regime peaks. Using the existing temporary commodity arm at matched shock paths, policy closures, and horizons would provide a direct peer comparison. For the permanent arm, switching off the slow exchange-rate leg and mining-capacity transmission separately—while preserving the accounting identities—and showing how resource exports, inventories, and non-mining activity contribute to GDP would clarify what the industry split adds.

**Calibration provenance and monetary-transmission sensitivity**

In Appendix 16, two key calibrated parameters appear under classifications that do not match the main text: the calibrated non-mining investment speed (`au_ecm_pac_binv`) is labelled `ESTIMATED-AU`, and the calibrated price-demand slope (`au_pq_ygap_sr`) is left `UNCLASSIFIED`. That inconsistency obscures which transmission dynamics are grounded in Australian data.

This distinction bears directly on the paper's endorsed one-to-three-year conditional policy use. Section 11.3 identifies the imported price-demand slope as the principal conduit from a tightening to CPI, and varying it on an earlier build shifts the R0 inflation trough from $-0.10$ to $-0.32$ percentage points while GDP moves much less. Reconciling the provenance ledger with the block estimates would sharpen transparency on this point. Replacing the inactive-switch checks with current-build sensitivity tests—varying the price-demand slope and price adjustment speed jointly, alongside plausible alternatives to policy smoothing and the wall-constrained spending coefficients—and reporting which GDP, consumption, and CPI findings survive over the endorsed horizon would anchor the usage guidance.

**Reconciling the PAC derivation with the compiled hosts**

Finally, the mathematical derivation in Appendix 13 does not yet audit the restriction implemented in the compiled model. In Section 13.2, the scalar present-value expression begins at index zero and carries a scaling factor, whereas the printed matrix resolvent begins at the first power of the companion matrix and omits that factor. In Section 13.3, the growth-neutrality sum includes the error-correction speed without showing what lagged level gap would make it contribute along a balanced-growth path, unlike the forward derivation in Section 13.5.

Matching archived loadings confirms numerical reproduction of prior code rather than the claimed link from the quadratic cost function to the six compiled hosts. Deriving the operator with explicit timing, component weights, and momentum lags, independently reproducing the compiled loadings and growth-neutrality correction for one implemented higher-order host, and stating where the unit coefficient applies only to the forecast components rather than to the full live target would complete the analytical audit.

**Status**: [Pending]

---

## Detailed Comments (358)

### 1. Exact-tier neutrality is unverified on the published build

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The probe runs only in the full battery, and its most recent run is on a
version of the model that predates the final revisions to the
equilibrium real exchange rate
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>) and to the expectation terms
of the investment and consumption equations

**Feedback**:
The paper does not consistently distinguish long-run neutrality results from earlier builds from the D0 verdicts for the published build. Solving in all three regimes and passing the forward-solution checks do not establish neutrality at the quarter-200 scoring horizon.

- **Section 11.2 and Table 15:** The reported 200-quarter scaling results and the tally of 87 failures out of 1,119 rows come from a specification that predates the final changes to the equilibrium real exchange rate and to the investment and consumption expectation terms. These changes affect channels relevant to the capital and net-foreign-asset tests: the exchange-rate closure enters the explanations for both capital under-scaling and slow net-foreign-asset convergence. The newer R0 export result is useful, but it does not establish settlement, the HY result or the status of the other rows.
- **Section 11.1 and Table 14:** The D0 passes appear to record an earlier version’s results. The reported non-mining business capital stock fails LR1/LR2 on the five home-only supply shocks in R0, with the same failing row reported in the forward regimes; several R0 LR3 rows also fail or have not settled. The current light battery does not test D0, so it is unclear whether the production-ready declaration’s exact-tier certification still applies to the published build.
- **Overview, supply discussion and fitness-for-use conclusion:** The build used for the separately reported R0 results is not identified, so it is unclear whether GDP scaling and inflation-target neutrality have been reproduced even in R0. The supply discussion reports that non-mining business capital is still only 0.90 per cent above its no-shock path at quarter 400 on the four one per cent arms, then cites the same failing row in the latest three-regime run. It is unclear whether those runs used the same specification and calibration. The balanced-growth run is explicitly identified as older, but the build behind the forward capital-stock results and the LR4 passes is not identified there.

Identify the build and regime behind each reported neutrality result and state explicitly which D0 verdicts, if any, are verified for the published build. A comparable neutrality run on that build, or a sensitivity check, would show which earlier quarter-200 verdicts carry over; without such evidence, distinguish the earlier results from current-build verdicts that remain unverified.

---

### 2. Validation evidence predates the published build

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Both were run on the
model of record as it stood in October 2026, before the industry layer’s
accounting, the deflators, the external accounts, the house-price law
and the expectations of the backward regime were revised; they have not
been re-run on the present model and are evidence about that earlier
version.

**Feedback**:
Validation on an earlier specification does not establish how the published model performs. Please make that distinction explicit wherever these results are cited.

- Forecast evaluation (Section 2 and Appendix 19): Section 2 attributes the out-of-sample record to the model of record, but Appendix 19 limits the evidence to the October 2026 specification. R0’s expectations and other forecast equations have since changed, so neither the GDP and unemployment shortfalls nor the favourable cash-rate result in the re-run establishes how the current forecasting specification performs.
- Mining episode replications: The runs omit the Australian-dollar commodity price, stock adjustment and calibrated speed now used in the mining investment host. Treat them as design history unless the episodes are reproduced on the published build under the stated conditioning paths.
- Balanced-growth check: The finding that potential output and expenditure GDP grow within 0.001 percentage point of the assumed drift of 0.5537 per cent a quarter comes from an earlier build. It does not establish that degree of coherence for the published specification.

Identify the build and scope of each result where it is cited, and reserve claims about the published specification for checks or exercises reproduced on that build.

---

### 3. Regime comparisons do not isolate expectation formation

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> and its growth-neutrality loading differ from the backward hosts’ minted
terms, so the no-shock expectation terms differ in level from the
backward ones; the terminal condition is a fixed point of the regime’s
own drift; and the MCE and HY no-shock paths use different baseline
calibrations (disclosure 9). A difference between a shocked and a
no-shock path solved on the same baseline cancels all of that.

**Feedback**:
Subtracting each regime’s own no-shock path removes its baseline level, but not the effect that baseline conditions may have on shock transmission in a non-linear model. The reported differences are valid comparisons of the regimes as implemented; they do not isolate the effect of expectation formation alone.

- **Baseline comparisons (disclosure 9):** The statement that subtraction ‘cancels all of that’ is incorrect as a claim about shock responses. The paper says that MCE and HY use different baseline calibrations but does not identify what differs. The MCE unemployment gap of about $-0.47$ percentage points at quarter 200 illustrates the issue on the earlier long-run probe; it does not establish the gap or the size of any baseline effect for the model of record.
- **Monetary comparison of HY and R0:** HY retains R0’s behavioural expectations, but it is unclear whether launch inputs and baseline calibrations unrelated to the financial substitutions are held fixed. HY’s deeper GDP trough ($-0.34$ versus $-0.32$ per cent), business-investment trough ($-1.39$ versus $-1.34$ per cent) and larger real appreciation ($-0.98$ versus $-0.87$ per cent) therefore do not by themselves identify the joint effect of the financial substitutions, which include a change in how the ten-year yield weights the rate path. This is separate from the caveat that the yield and exchange-rate channels have not been decomposed.
- **Scope of ‘fully model-consistent’:** MCE replaces the explicit forecast terms but retains the adaptive trend-inflation belief in the business user cost. Its order-one PAC recursion also changes the target and lag structure relative to the native PAC formulation and forecasts parts of the live target that the backward PAC expectations omit. The similarity of the reported responses is therefore a property of the implemented regimes, not evidence that changing expectation formation alone has little effect. The native higher-order PAC formulation is not among the solved regimes, and comparing expectation terms along the solved MCE path does not show how re-solving under the native formulation would change the responses.

Identify what differs between the MCE and HY baseline calibrations and clarify whether the R0–HY monetary comparison holds launch inputs and unrelated calibrations fixed. Qualify the description of MCE to reflect what is replaced and what is retained. In the conclusion, describe the spread across R0, MCE and HY as sensitivity across the implemented regimes, not as an isolated effect of expectation formation, a measure of its full uncertainty, or a statistical uncertainty band.

---

### 4. The stated coefficient policy does not match practice

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The project’s coefficient policy is to impose theory targets, estimate
speeds and short-run dynamics on Australian data, calibrate only where
the data do not identify a coefficient, and disclose each case. A
coefficient is adopted from an Australian estimate only when its
$`t`$-statistic reaches 1.96.

**Feedback**:
The model-wide coefficient policy is too categorical: the stated $|t|\geq1.96$ threshold, fallback to the archived feature reference and restriction of calibration to unidentified coefficients do not account for all the reported choices. A test against zero and an anchor test against a carried value answer different questions; neither, on its own, explains which coefficients enter the model.

- **Policy smoothing and the price-host speed.** Policy smoothing is lowered from 0.9615 to 0.92 partly because the estimated smoothing leaves consumption near its trough for a decade after a tightening, although the estimate excluding effective-lower-bound quarters is compatible with 0.92. The price host retains a speed of 0.05 despite rejection by the native fit, whose estimate of about 0.025 is statistically distinguishable from zero, even though the historical evidence for the markup relation is weak. These decisions are disclosed, but show that simulated responses and structural judgement also govern selection.
- **Mining investment.** The unconstrained fit rejects the calibrated speed of 0.03, but a separate likelihood profile admits it, and the slower native speed leaves responses unsettled at the simulation horizon. The block also appears to carry three coefficients as conditionally estimated despite reporting $t$-statistics against zero of 0.90, 1.49 and 0.75. Distinguish the evidence for retaining the speed from the criteria for carrying the estimates conditional on it.
- **Wage slope and non-market gap law.** The wage slope is reported at $t=1.96$ but described as below the cutoff. The non-market gap loading is reported at $t=-1.97$ but described as insignificant against zero and adopted, and the estimated non-market persistence is carried with $t=1.06$. Unrounded statistics, different critical values or different nulls may reconcile the apparent threshold discrepancies, but the paper does not establish which criteria governed these decisions.
- **Fallback values.** The wage lag is calibrated to ECB-BASE, not to the archived feature reference. The dwelling user-cost and stock coefficients, net-worth propensity and hours-per-worker slope are calibrated to Australian point estimates that do not meet the threshold. These are appropriately classified as calibrations, but they are not instances of retaining the feature-reference value.

Revise the policy statement in the Introduction and the overview to describe how values are actually selected: specify the null and cutoff for the adoption screen, distinguish it from the anchor test, explain how conditional estimates are treated, and state when Australian point estimates, external benchmarks or reference values are used for calibration and when simulation criteria or structural judgement take precedence.

---

### 5. Scope of the open-economy readiness restriction

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The model’s readiness matrix lists exchange-rate, terms-of-trade,
world-demand and import-price scenarios as *not fit*: after a permanent
commodity rise GDP and the real exchange rate lie outside their bands,

**Feedback**:
The paper reports open-economy simulations but does not make clear which uses, if any, the readiness evidence supports. Being able to run a scenario and explain its transmission is not the same as establishing that its magnitudes are reliable for quantitative policy use.

- Abstract and Introduction: The headline GDP and real exchange-rate responses to the commodity-price shock are presented without noting that the readiness matrix rates terms-of-trade scenarios as *not fit*. The rating and the simulated responses are not contradictory, but internal accounting consistency and plausible transmission channels do not establish readiness for policy use.
- Conclusion: The blanket statement that exchange-rate and terms-of-trade scenarios are ‘not supported’ can be read as a restriction on the tool, although the paper explicitly documents conditioning on exchange-rate paths in R0. Departures from comparator responses raise a concern about quantitative policy use; they do not show that the tool cannot run those paths or establish which uses are unsupported. The standing unemployment and inflation gaps cited immediately before the restriction arise after a different class of shocks: permanent shifts in public or private demand.
- Motivation for the five-way partition: The evidence shows distinct transmission channels, but it does not establish which signs a comparable single-sector model would get wrong. Departures from peer responses do not settle that question.

State the readiness qualification where the headline commodity-shock magnitudes are introduced, and clarify what illustrative or operational uses, if any, the rating permits, distinguishing those uses from the scenarios the tool can run.

---

### 6. PAC forecasts and live targets are not the same

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Where a belief law stands in for a live equation of the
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

**Feedback**:
The paper conflates the full live target used for error correction with the composite forecast by the PAC block in R0 and HY. The live target includes household wealth and the separate stock-adjustment terms in non-mining business and dwelling investment, but the backward PAC block does not directly forecast those terms. Full MCE uses the full live target in its recursion, so it changes what the hosts forecast as well as how they forecast it.

- Behavioural-core overview and Solution and Diagnostics appendix: the claim that the regimes differ only in how expectations are formed is incorrect for the PAC hosts. In particular, R0 omits both investment stock gaps from the forecast even though they enter error correction; MCE forecasts the full targets, including those gaps.
- Non-mining business investment, including the target description, the ‘PAC consistency’ paragraph and the BUSINESS INV appendix header: R0 and HY forecast the trend and the belief component $\hat{h}$, which carries the user cost, not the separate capital-stock gap. The reference-adjusted $q$ gap is active in the error-correction target in B41 at the calibrated loading of 0.75 in every regime. Only the separate direct pull in B39 is set to zero (disclosure 42). The statement that the stock term enters only through error correction is true in R0 and HY, not in MCE, where changes in that term also enter the single recursion on the full live target.
- Dwelling investment, including the target discussion, the recap and the DWELLING appendix entry: in R0 and HY, B49 and B50 forecast only the trend anchor `AU_IH_O` and the cyclical belief state `AU_IH_HAT`. The stock term on dwelling capital per unit of effective labour (`au_ih_k`, row IHK) enters error correction through `AU_IH_TARGET` in B51 and B53. It remains in error correction in every regime; only MCE also includes it in the forecast target.
- CONSUMPTION appendix entry: the minted stationary components in R0 and HY are the rate gap, the expected-inflation gap and the income ratio. The three household wealth-stock deviations enter the live error-correction target but have no separate minted expectations, and the backward PAC block does not directly forecast the balance-sheet or net-foreign-debt terms.
- PAC derivation: the compact equation uses the same $y^*$ for error correction and for the forecast, but in R0 and HY the $+1$ coefficient applies to the belief composite, not in general to the whole live target. The dwelling-stock term, for example, affects error correction on shocked paths without being forecast by the backward PAC block. The unit coefficient therefore does not by itself establish that the implemented equations satisfy the same-target restriction in the compact derivation. Growth neutrality is a separate condition.

Distinguish the live error-correction target from the PAC forecast composite for each affected host and regime, and carry that distinction through the overview, the block descriptions and appendix synopses, and the statement of the unit restriction.

---

### 7. Certification status leaves the long-run figures off the model of record

**Importance**: Major
**Category**: Evidence
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The model of record was certified on a light
battery with the forward-regime walls W1 to W3e run on it as well, so
the figures below for those walls are its own; the long-run and horizon
figures are those of the most recent full battery, a few changes
earlier.

**Feedback**:
The certification evidence does not establish that the model of record reproduces the reported long-run neutrality and horizon-test results. The solution appendix dates those figures to an earlier full battery; the light battery and the additional forward-regime checks do not repeat those tests. The main-text neutrality discussion does not consistently identify which build supports its results. The scenario warnings also use shock-scale thresholds measured on an earlier build, whose applicability to the current model is not established.

---

### 8. Finite-horizon tests do not establish exact neutrality

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Forecasts run in this regime, as do
scenarios and optimal-control runs that name it; backward expectations
are also the ECB-BASE default . Its stability evidence is measured
reversion and exact long-run neutrality rather than an eigenvalue test

**Feedback**:
The neutrality probe checks selected responses against level and settlement tolerances at quarter 200, and some responses fail. It provides evidence about reversion on the paths tested, not proof of exact long-run neutrality or local stability.

- Long-Run Neutrality: The temporary-shock arms did not meet the stated exact-tier criteria in the reported run: 70 rows failed (19 in R0, 19 in MCE and 32 in HY). The cited net foreign asset deviations at quarter 200 were 20 to 42 times their level tolerance, and in R0 the ratio was outside tolerance after six of eight temporary shocks. Shrinking deviations are evidence of reversion, but do not show that the responses were within tolerance or had settled over the final 40 quarters.
- Model overview: Distinguish the sixteen of eighteen shocks subject to pass criteria from those that actually pass. In R0, at least eleven of those sixteen shocks have a failing row at quarter 200. Not all failures reflect slow convergence: non-mining business capital still falls short of proportional scaling at quarter 400 on all five home-only permanent supply arms. The paper attributes this persistent shortfall to the relative-price channel in the user cost, not to slow convergence.
- R0 and the belief layer: The phrase ‘exact long-run neutrality’ overstates the stability evidence. The fact that the model solves with the realised policy-rate gap feeding back through the two financial present values does not establish local stability of the full backward system with that feedback in place.

Revise these passages to distinguish which arms were tested from which failed, and persistent under-scaling from slow reversion. State plainly that the temporary arms did not meet the exact-tier criteria in the reported run, and describe the R0 diagnostics as tolerance-based evidence on the tested paths rather than as exact neutrality or a local stability result.

---

### 9. Terminal sensitivity of forward permanent-shock responses

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The terminal condition is derived once at $`2T=400`$ as a fixed point of
the model’s own drift (two iterations, the last moving it by
$`4\times10^{-7}`$) and held fixed in every shocked and unshocked run. A
flat initial guess diverges under the model’s trend growth, so the
no-shock path is reached by a 50-quarter ramp. The no-shock path of each
regime is solved on its own baseline and every published forward result
is a deviation from it: the forward no-shock level is not a forecast.

**Feedback**:
The paper does not establish whether the reported forward responses to permanent shocks are insensitive to the terminal treatment. This matters particularly for the neutrality tests, which are scored at quarter 200, the end of the forward solve. Slow convergence makes the question relevant but does not itself establish terminal bias.

- **Terminal boundary (Appendix 18):** The terminal condition is derived once at $2T=400$ as a fixed point of the model’s drift and is said to be held fixed in every shocked and unshocked run. It is unclear which forward variables are fixed, whether their terminal values incorporate the changed long-run levels implied by each permanent shock or are reused unchanged from the no-shock solve, and how the post-horizon inputs to the 40-quarter yield are constructed. A common terminal drift can be consistent with different long-run levels, but growth rates and stationary ratios are not necessarily invariant to permanent shocks. Subtracting the no-shock path does not demonstrate that the boundary is compatible with the shocked path.
- **Solver residual (Section 3.3):** The relative residual tolerance of $10^{-10}$ checks the accuracy of the solution under the imposed boundary condition, not whether the responses over the published window are insensitive to the terminal horizon.
- **Horizon check (Appendix 18):** The consumption comparison at $T=200$ and $2T=400$ reports a relative discrepancy of $6\times10^{-6}$ against a tolerance of $10^{-3}$, but does not identify the shock, the regime or regimes, or the quarters compared. A small discrepancy for consumption does not rule out sensitivity elsewhere, including in the headline MCE and HY GDP responses to the permanent commodity-price rise.

Please specify what is fixed at the boundary, clarify whether and how the terminal values and post-horizon yield inputs account for permanent shocks, and identify the shock, regime(s) and comparison window in the existing consumption check. Report horizon or boundary comparisons for the relevant permanent-shock paths in MCE and HY, including GDP after the commodity-price rise and the neutrality results scored at quarter 200.

---

### 10. Parameter provenance labels do not match the block descriptions

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> | `au_dwl_scale` | 1 | TYPED/SWITCH | no |
| `au_dwl_tar_const` | -5.26734662 | LAUNCH/NORMALISATION | yes |
| `au_ecm_pac_binv` | 0.07 | ESTIMATED-AU | yes |
| `au_ecm_pac_consumption` | 0.12 | CALIBRATED | yes |
| `au_ecm_pac_g` | 0.05 | PORTED-BY-VALUE (unverified) | no |
| `au_ecm_pac_ih` | 0.15 | ESTIMATED-AU | yes |

**Feedback**:
The generated parameter inventory appears to label several calibrations, restrictions, normalisations and derived coefficients as estimates or ported values, while leaving some entries unclassified. A coefficient can depend on Australian data without being fitted in the form used by the model. The current labels make the headline count of 95 Australian estimates difficult to interpret as a count of fitted parameters.

- **Investment speeds and stock-gap loadings.** `au_ecm_pac_binv` is labelled `ESTIMATED-AU`, but 0.07 is a calibration at the upper end of the Australian likelihood-profile interval; the unconstrained estimate is 0.052. Dwelling investment is identified as the only PAC host whose speed is estimated rather than calibrated. Both `au_binv_k` (0.75) and `au_ih_k` (1.5) are labelled `PORTED-BY-VALUE (unverified)`, but they are distinct calibrations: the business loading is selected within the range that passes the forward-regime checks, whereas the dwelling loading uses a weakly identified Australian point estimate.
- **Monetary policy and wages.** `au_taylor_pi_r` is labelled `ESTIMATED-AU`, but the compiled short-run weight is rescaled to preserve the fitted long-run inflation response after policy smoothing is calibrated at 0.92. Likewise, `au_w_kappa` is labelled `ESTIMATED-AU`, but 917.03 is derived by rescaling the feature-reference coefficient to the lagged unemployment-gap regressor. The Australian fit gives a slope of 0.219 per cent per quarter per percentage point of slack, against the carried 0.183, and is not adopted.
- **User cost of capital.** `au_rkb_ar_L1` is labelled `ESTIMATED-AU` but is calibrated to an earlier Australian estimate. The Fisher coefficient `au_rkb_fisher` (`ESTIMATED-AU`) and the funding-rate coefficient `au_rkb_i10y` (`CALIBRATED`) are both set to $1-\rho_r$ to impose unit long-run gains. The other formula-derived legs, including `au_rkb_cgk` and `au_rkb_cit`, are labelled `LAUNCH/NORMALISATION` rather than distinguished as derived coefficients.
- **Equilibrium real exchange rate.** `au_pcib_rho`, `au_feer_qm` and `au_theta_feer` are left `UNCLASSIFIED`. The direct commodity-trend loadings already have provenance classes; the missing labels concern the persistence of the slower component, which governs the timing of the appreciation, and the weights governing the separate contribution of the trade term.
- **House prices.** Both loadings are labelled `ESTIMATED-AU`, but the household block describes them as calibrations. The real-rate loading `au_alpha_ph_r` is set at −0.47, between the weakly identified Australian estimate of −0.39 and the feature-reference value. The housing-demand loading `au_alpha_ph_hd` is set to preserve the feature reference’s long-run effect at the newly estimated adjustment speed.
- **Zero restrictions and CES normalisations.** `au_n_rw` and `au_binv_kacc` are labelled `ESTIMATED-AU` but are restrictions carried at zero. `au_ces_gamma_l` and `au_ces_kl0_nm` carry the same label but are base-quarter normalisations recomputed at each data vintage, not estimates of the difference-form model’s potential-output coefficients.

Correct these provenance labels in the classifier, distinguishing fitted coefficients from data-dependent calibrations, restrictions, normalisations and derived or rescaled values. Regenerate the inventory and update the headline counts from the corrected classes.

---

### 11. The PAC diagnostic does not bound impulse-response differences

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The size of the difference is measured by
substituting both forms along the solved MCE paths; that comparison
bounds the shortcut without re-solving the model under the native form,
so it does not measure its full general-equilibrium effect, and the MCE
columns of every regime table carry it as a caveat (disclosure 9).

**Feedback**:
Evaluating the one-lead and native PAC formulas on the same solved monetary-shock path measures an equation-level discrepancy. It does not bound how prices, quantities or policy would respond if the joint model were re-solved with native PAC expectations.

- Section 3.3 and Appendix 13.5: ‘Full MCE’ describes how forecasts are formed, not an exact model-consistent solution of the estimated higher-order PAC rules. The shipped hosts have one to three momentum lags. The $m=1$ recursion ignores those lags in its root, forecasts the live target rather than the components used by Dynare’s native order-$m$ form, and changes the growth-neutrality correction. The monetary-path comparison also leaves the approximation error unquantified for permanent supply and commodity shocks.
- Model overview and Appendix 18: The main text reads as though the maximum difference of about $10^{-4}$ per quarter was measured on the model of record. Appendix 18 says the comparison predates the forward growth-neutrality terms, was not repeated on the current build, and did not find a small wedge for every host. The reported magnitudes therefore do not establish a bound for the current specification. It is unclear whether the main-text figures isolate the expectation terms while the appendix comparison includes the growth-neutrality difference.
- Regime tables: On the 100 basis-point monetary path, the consumption discrepancy reaches $9.1\times10^{-5}$ in quarterly log growth, or 28 per cent of the native expectation term (row DB2.6). That ratio is not a comparison with the host’s quarterly growth response, and the absolute discrepancies are not scaled to those responses. The GDP troughs are close in the regimes actually run, and unemployment responds more strongly in the implemented MCE regime; the diagnostic does not establish whether either finding would survive under native PAC, or how much the consumption response would change.

State which build and terms each comparison covers, clarifying whether the growth-neutrality difference is included, and present the reported magnitudes as on-path diagnostics only, not as bounds on re-solved impulse responses.

---

### 12. Commodity-shock GDP gain is not established as a long-run effect

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The real
exchange rate adjusts toward the discounted expected real-interest
differential around an equilibrium that follows the commodity-price
trend. A permanent 10 per cent rise in commodity prices therefore
appreciates it by about 4 per cent and raises GDP by about half a per
cent in the long run, both more than comparable models.

**Feedback**:
The Abstract presents the roughly half-per-cent GDP gain from a permanent 10 per cent rise in commodity prices as a settled long-run effect that exceeds those of comparable models. The reported figures are finite-horizon statistics: 0.46 per cent at quarter 200 in R0, and peaks of 0.49 per cent in MCE and 0.53 per cent in HY within quarters 1–160. They do not establish the limiting GDP gain, its ordering across regimes or its long-run ranking against peers.

- Abstract: The commodity-linked exchange-rate equilibrium explains the durable appreciation of about 4 per cent, which has a separate basis in the calibrated equilibrium terms. The appreciation initially weighs on GDP in R0 and HY; the paper attributes the later GDP gain to mining investment and capacity, resource exports and residents’ trading gains.
- Overview and Table 11: The reported GDP figures exceed the class band of 0.33 to 0.35 per cent by 0.11 to 0.18 percentage points, or reach about 1.3 to 1.5 times its upper edge. That is a comparison of the published figures. The overview does not state the horizon or response measure behind the GDP band, and the five-year horizon cited for the consumption comparator does not establish either. The forward peaks appear to show that GDP exceeds the band at some point, not that it remains above it in the long run.
- Long-run diagnostics: The neutrality probe reports the commodity shock without enforcing a settlement criterion. W3e measures decay in target growth, not convergence of GDP or mining investment in levels.

Revise the GDP headline wherever it appears to identify the R0 endpoint and the forward-regime peaks and their windows. In the Abstract, distinguish the channels behind the later GDP gain from the initial drag of appreciation. Describe the comparison as one of reported responses unless settled results measured on a comparable basis support a long-run ranking.

---

### 13. Policy-rate shocks and conditioned paths are conflated

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Every scenario is tied to the published table, a
conditioned one-quarter 100-basis-point path having to reproduce the
published policy-rate response to $`10^{-9}`$; the tool refuses a
specification that changes the policy rule or the inflation anchor

**Feedback**:
The paper does not consistently distinguish a one-quarter policy-rule innovation from a constraint on the cash-rate path. The distinction matters because the rule can keep the rate away from baseline after the innovation ends; forcing it back to baseline would generally require further innovations.

- Scenario parity checks: The overview says a conditioned path must reproduce the published policy-rate response to $10^{-9}$, while the forward-regime description gives $10^{-9}$ as the tolerance for hitting the supplied path and says the check must reproduce the published monetary GDP response. Neither description says which cash-rate dates are constrained. Matching the impact rate and then releasing it tests the rule-driven continuation; imposing the full published rate trajectory tests whether the tool can recover a supplied path. The tolerance alone does not distinguish these checks.
- Class-table monetary comparison: The opening calls the experiment a one-quarter rise in the cash rate, but the `eps_i` identifier and the explanation of the ten-year yield response point to a one-off policy-rule innovation that raises the cash rate by 100 basis points on impact, with the rule setting subsequent rates. That experiment and a rate forced back to baseline after one quarter imply different expected rate paths and are not interchangeable in comparisons with other models.
- Four-quarter example: The announced and surprise runs can impose the same first four cash rates yet produce different rate paths after release.

Specify which dates each parity check constrains, what governs the rate after the constrained window, and which response is checked. Use the same distinction when describing what lasts one quarter in the class-table shock and what is held fixed in the four-quarter example.

---

### 14. What explains the larger CPI responses?

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Year-ended CPI inflation falls by about 0.20
percentage points in R0, 0.25 in MCE and 0.21 in HY, beyond the class
band’s edge of $`-0.157`$ in every regime and inside the RBA’s
comparator range of $`-0.10`$ to $`-0.25`$ (MCE at its edge): with the
markup over trend unit labour cost and no wage-side level correction the
price level drifts after a shock, as in FR-BDF and EMMA, which deepens
the inflation response

**Feedback**:
The reported results establish that AUSPAC’s year-ended CPI response exceeds the class band, but they do not separate the contributions of the calibrated demand leg and the imposed wage–price specification to the response or to its excess over the band. The two mechanisms are compatible: slack can feed directly into value-added prices through the demand leg, while the markup target and the absence of wage-side level correction can shape the persistence of the response. A lasting price-level shift determines cumulative inflation over the adjustment, not the size of the largest four-quarter change.

- **Overview and fiscal summary (Section 2):** The monetary CPI troughs are 0.20, 0.25 and 0.21 percentage points below baseline in R0, MCE and HY, respectively—0.04 to 0.09 points beyond the class band’s edge of $-0.157$, but within the RBA range of $-0.10$ to $-0.25$ (MCE at its edge). The overview attributes the deeper trough to price-level drift and invokes the same explanation for the fiscal CPI peak. The three regimes share the same wage–price specification, so comparing them does not isolate its effect on either extremum. The paper also identifies the same specification in a comparator, so its presence alone does not explain the excess over the band.
- **Regime comparison, monetary sensitivity and conclusion (Sections 3 and 11 and the conclusion):** The demand leg is calibrated to FR-BDF because the Australian estimate is wrong-signed and not identified. Halving and doubling the coefficient in the earlier-build R0 runs gives year-ended CPI troughs of $-0.10$ and $-0.32$ percentage points. This shows sensitivity to the coefficient, not that the leg accounts for most of the response in the current model or explains why the trough exceeds the band.
- **Comparison with the feature reference:** The archived model’s CPI fall is larger despite its level-anchored value-added price. That is not a controlled comparison and does not separate the effect of the demand leg from that of the wage–price specification.
- **Wage and price blocks (disclosure 60):** The Australian data support the omitted wage-side correction, do not support cointegration under the imposed price-side markup relation, and reject the calibrated price adjustment speed in the reported native fit. The headline responses are therefore conditional on the chosen closure and speed; they do not show how much of the monetary or fiscal CPI excess comes from assigning the level correction to prices or from the speed at which prices adjust.

Is there separate evidence for the claim that the demand leg accounts for most of the current model’s monetary CPI response, or evidence from alternative wage–price specifications that isolates the effect of the closure and its speed? If not, describe the two mechanisms as possible contributors, report the earlier-build sensitivity as such, and avoid attributing the depth of the monetary trough or the height of the fiscal peak to price-level drift alone.

---

### 15. Commodity receipts and net foreign asset accumulation

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Because the export receipts that pay the foreign owners are counted in
$`tb_t`$ and the anchor carries no commodity leg, residents spend only
their own share of a commodity windfall, and a move in the
Australian-dollar commodity price does not by itself drive net foreign
assets down (disclosure 63).

**Feedback**:
The commodity-windfall discussion does not consistently distinguish export receipts from the external flow that accumulates into net foreign assets (NFA). Paying foreign mining owners out of those receipts does not reduce recorded exports: it is a separate income debit that reduces the addition to NFA. The fact that receipts help fund the payout does not establish whether NFA rise or fall after the shock.

- External position, Section 9.3: The explanation incorrectly attributes the offset to the commodity-receipts term in the reported trade-balance gap $tb_t$. With the reference paths held fixed, $tb_t$ cancels from the effective flow, leaving $tb^e_t=tbn_t-tbn_t^{\mathrm{ref}}$, and $o_t$ cancels from the mining-income part of the outflow, leaving $o^n_t-o^{\mathrm{ref}}_t$. The relevant flows are thus the reference-adjusted nominal trade balance and the foreign owners’ share of measured mining income, not the commodity-price terms in $tb_t$ or $o_t$. The cancellation does not invalidate the accounting mechanism: any offset to higher foreign mining income comes through the nominal trade balance, not through the reported proxy.
- Fourth contribution in the introduction: The claim that a permanent commodity windfall does not run down the external position conflicts with Section 9.3, which reports that NFA fall well below their no-shock path as the equilibrium real exchange rate is calibrated for internal balance and external balance is the residual. The introductory claim can be reconciled with that result only if it refers to the direct accounting effect of paying foreign owners, not the full simulated response. Section 9.3 gives neither the size of the decline nor evidence that it has settled; the household section says NFA are still moving at the solution horizon.
- Feature-reference comparison and Section 11’s commodity-shock account: Both repeat the introduction’s omission of the foreign mining-income debit. The transmission overview gives the correct distinction: the flow is the nominal trade balance net of mining income paid abroad. Counting export receipts does not also record payouts to foreign owners, which are net of depreciation, company tax and royalties (disclosures 77 and 79).
- Equation listing, B284 and B286–B287: B284 shows volume terms, a cyclical commodity-price adjustment and a foreign-ownership trend term, but B286–B287 use `AU_TB_EFF`, not `AU_TB_GAP`. It is unclear from B284 how the residents’ share of a permanent commodity-price gain enters the nominal trade balance used to accumulate NFA. B284 alone establishes neither its inclusion nor its omission; the question turns on the definition of `AU_TB_EFF`.

Trace the effective flow through `AU_TB_EFF` and the foreign mining-income debit, and use that account consistently in the introduction, the feature-reference comparison and the commodity-shock discussion. Distinguish the accounting offset from the simulated NFA decline and from the household consumption effect, which is conditional on the public share of the windfall being returned through transfers rather than saved by government.

---

### 16. Perceived laws and actual PAC inputs are not clearly distinguished

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> These are not the
laws by which the joint model actually evolves. The block keeps the two
apart deliberately: the perceived laws are used only to compute the
coefficients of the expectation term
(Section2246<a href="#sec:dd_expectations_pac" data-reference-type="ref"
data-reference="sec:dd_expectations_pac">3.2</a>), while the joint model
carries the realised laws of the same variables — the estimated policy
rule for the cash-rate gap, the Phillips curve for inflation, and so on.
The expectation term of a host is then a fixed linear combination of the
*realised* lagged states,

**Feedback**:
The paper does not consistently distinguish the perceived laws used to compute the PAC loadings at build time from the lagged inputs to which those loadings are applied in R0 and HY. Calling the inputs ‘realised’ is not enough: the joint model also evolves separate `AU_BS_*` shadow states, and live and shadow inputs need not register the same shocks.

- **Non-market slack (Sections 3 and 4):** Section 3 gives the ported law used both to compute the loadings and to evolve the shadow state, with persistence 0.2134 and a market-gap coefficient of \(+0.12\). Section 4 says that PAC expectations read the separately estimated supply-block gap, with persistence 0.136 and a coefficient of \(-0.256\) on the lagged market demand gap, which rejects the carried value. The two states therefore respond in opposite directions to their respective market-gap drivers. This is consistent with insulated beliefs if the ported law supplies the forecast coefficients and the estimated state supplies the lagged input, but the paper does not identify which hosts, if any, use that state in place of the shadow state.
- **Interpretation of the R0–MCE comparison:** The overview overstates how closely the companions follow the live laws. The companion used to compute the backward consumption loadings retains the ported non-market row, and the mining utilisation and US activity-gap laws also differ from their live counterparts. These differences are consistent with a deliberately insulated belief core, but the comparison does not isolate forecast formation with the underlying laws held fixed. The reported responses do not establish how much these particular differences contribute.
- **Other PAC inputs (Section 3):** The consumption and dwelling inflation slots read belief inflation plus a reference wedge, whereas the business-investment and hours activity slots read a scaled live market-demand gap. These examples make the distinction between the companion law and the actual input consequential.
- **Implied innovation (Appendix 14, B257):** The equation defines `AU_EPS_NMK` as an implied innovation but does not show what determines it in projection or which state supplies the non-market PAC input. The ported belief law has different coefficients and US-gap timing. It remains unclear whether the estimated law supplies a realised input to the minted loadings, affects a belief state, or serves only as a diagnostic.

For each affected slot, identify the companion law used to compute the loading and the actual lagged input. In particular, specify which hosts, if any, read the estimated non-market gap rather than the shadow state, and clarify what determines the B257 innovation in projection or whether it is diagnostic only. Qualify the overview’s account of what the regime comparison isolates accordingly.

---

### 17. Ballpark-tier exit conditions and exceptions are unclear

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The model of record was declared production-ready in September 2026
against three tiers fixed in advance by the programme’s charter. The
**exact** tier requires that permanent supply shocks move output one for
one in the long run, that a permanent shift of the inflation target
moves inflation one for one and nothing real, and that temporary shocks
leave no long-run trace. The **ballpark** tier requires that every
regime solve the standard shock set, that no response be of implausible
magnitude, and that no sign on which the comparator models agree be
lost. The **features** tier requires every block of the archived levels
model to be ported or to be absent on a stated ground.

**Feedback**:
The charter’s ballpark tier requires the standard shocks to solve in every regime, no loss of a class-consensus sign and no implausible response magnitude. The current model’s light-battery pass establishes solvability, but it does not establish whether the sign and magnitude criteria are met or whether departures have been accepted as exceptions.

- D3 (signs): The earlier full-battery scoreboard appears to count eight standing sign disagreements while reporting that every line met its exit condition. The current build has 21 such regime–cell pairs, but calling them ‘standing’ does not establish that they qualify as exceptions or that D3 passes. The aggregate counts do not show which current disagreements are inherited or whether the same sign tests were applied to both builds.
- D2′ (magnitude): The current build’s MCE policy-rate cut of $0.93$ percentage points after a ten per cent real appreciation triggers the plausibility screen. Continued scenario use with disclosures does not establish whether this response fails the criterion or has been accepted as an exception.

State the pass and exception rules for D3 and D2′, clarify whether the same sign tests were applied to both builds, and identify which disagreements are inherited and which findings, if any, were accepted as exceptions in each build. Explain what the earlier certification establishes for the current build, separately from the light-battery solvability result.

---

### 18. Commodity-shock benchmarks are not like for like

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The GDP and
exchange-rate bands come from comparators that fire a *temporary*
commodity-price shock against the model’s permanent one, so these are
weak comparisons; the archived model is outside on the same side of
both.

**Feedback**:
The abstract’s claim that the GDP gain and real appreciation are ‘both more than comparable models’ goes beyond the evidence presented. The reported AUSPAC responses stand, but comparing a permanent commodity-price rise with temporary peer shocks does not establish that AUSPAC would produce larger responses to the same shock.

- GDP: The class band of $0.33$–$0.35$ per cent appears to match the two Australian DSGE responses that the paper identifies as coming from temporary shocks: about $+0.33$ per cent in the multi-sector model and $+0.35$ per cent in the version with housing. If those figures supply the band, the numerical excess does not establish stronger transmission under a common shock. The AUSPAC figures also mix horizons: the quarter-200 response in R0 and peaks in the forward regimes.
- Real exchange rate: The comparator note identifies the band as coming from temporary terms-of-trade shocks. The reference to the Reserve Bank’s long-run elasticity estimates does not establish how AUSPAC compares under a matched permanent shock.

Qualify the abstract’s comparison accordingly. Clarify whether the temporary Australian DSGE results supply the GDP band; if it instead comes from permanent-shock comparisons, identify that source so readers can assess the headline claim.

---

### 19. Policy-rate smoothing is an exception to the calibration rule

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The smoothing and inflation coefficients are estimated on Australian
data by OLS over 1995Q1–2026Q2 ($`T=126`$), conditional on the
unemployment weight: the smoothing 0.9600 ($`t=59.38`$) and the
inflation weight 0.0407 ($`t=3.07`$), both significant under the
project’s rule that an estimate is adopted only at $`|t|\ge1.96`$. The
smoothing is then calibrated and the inflation weight re-derived from
the estimate, as above.

**Feedback**:
The choice of $0.92$ for policy-rate smoothing is not simply a response to weak identification. It reflects both sensitivity to the estimation sample and a deliberate choice about the timing of monetary transmission. The provenance discussion should reconcile this choice with the overview’s statement that coefficients are calibrated only where the data do not identify them.

- Full-sample fit: The full-sample evidence distinguishes the adopted $0.92$ from the estimate of about $0.96$ at the paper’s threshold, but the text does not report the corresponding test against the specifically cited estimate of $0.9615$. It instead motivates the calibration by noting that the simulated rate path at the estimated persistence keeps consumption near its trough for a decade. Holding inflation and unemployment feedback fixed, smoothing of $0.92$ halves the cumulative own-lag contribution of an equal-sized rate innovation relative to $0.96$.
- Fit excluding effective-lower-bound quarters: The estimate of $0.9435$ (s.e. $0.020$) does not reject $0.92$. The paper reports that using $0.9435$ shifts the consumption trough after a tightening into the fifth and sixth years, but does not show how it changes the magnitudes of the GDP, consumption and CPI troughs or how those responses compare with the class bands.

Present $0.92$ explicitly as an exception to the stated calibration rule, distinguish what the two fits imply from the choice based on simulated timing, and show how the lower-bound-excluded estimate affects those troughs and class-band comparisons. In explaining the calibration, make clear that re-deriving the inflation coefficient preserves the long-run inflation gain, whereas holding the ported unemployment coefficient fixed does not preserve the long-run unemployment gain.

---

### 20. Inflation reversion is not established by the anchor alone

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The value-added price host error-corrects to a markup over trend unit
labour cost, net of capital deepening, as in FR-BDF and EMMA, and
carries FR-BDF’s inflation-anchor term, which makes it homogeneous in a
permanent change of the target (disclosure 60). Inflation is therefore
anchored by the perceived target: it returns to target even with the
policy rule switched off, while the price level keeps the shift a shock
leaves, the base drift of FR-BDF and EMMA (disclosure 17).

**Feedback**:
The paper conflates three distinct properties: homogeneity in the official inflation target, the role of adaptive inflation beliefs in transmission, and convergence of CPI inflation back to target. Convergence is a joint-model result; neither target homogeneity nor the adaptive anchor establishes it on its own.

- Section 8’s claim that inflation returns to target ‘after any shock’ is too broad. The supply and policy sections report that a permanent rise in public or private demand can leave inflation slightly above an unchanged official target, with a small negative unemployment gap. The policy rule has no neutral-rate term, and the equilibrium real exchange rate reads neither public absorption nor private demand (disclosures 7 and 98). Homogeneity in the target and reversion after transitory shocks do not imply exact reversion after a permanent demand shift. Nor is a standing inflation gap price-level base drift: with base drift, inflation returns to target but the price level retains the shift left by the shock, as in FR-BDF and EMMA.
- The policy section’s claim that inflation returns to target with the rule switched off ‘by construction’ is not established by the adaptive anchor. At a fixed point, the anchor retains 30 per cent of any persistent CPI inflation gap. The rule-off result may hold for disturbances that leave no sustained inflationary pressure, but the numerical evidence supports it only for the policy closure, shocks and horizon tested. A general convergence claim would need a separate stability argument.
- The overview and conclusion attribute reversion to perceived trend inflation, $\bar{\pi}_t$. The wage anchor and the common deflator law’s homogeneity intercept read the official target path directly, and the value-added price host’s explicit homogeneity term reads the official target deviation. The adaptive anchor instead affects transmission through beliefs, user costs and the deflator system’s level representation. Those roles do not establish that it is what brings inflation back to target.

Revise the nominal-anchoring account to distinguish the direct official-target terms from the adaptive belief channels. State the policy closure, disturbances and horizon tested in the rule-off exercise, clarifying which shocks disclosure 17 covers and how that evidence relates to disclosure 72. Limit the reversion claim to the evidence unless a separate stability argument is provided, and distinguish it from both standing inflation gaps after permanent demand shifts and price-level base drift.

---

### 21. Scope of exactness of the order-one PAC recursion

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Equation (<a href="#eq:dd_expectations_mce" data-reference-type="ref"
data-reference="eq:dd_expectations_mce">[eq:dd_expectations_mce]</a>) is
exact for a host with no momentum lag. The shipped hosts have between
one and three lags, for which Dynare’s native PAC form under
model-consistent expectations is of order $`m`$ on the mint’s
components, with `dd` and `dl` components differenced.

**Feedback**:
Removing the momentum lags makes the PAC forecast filter order one. The recursion is exact at $m=1$ for the same target changes under the same conventions, but that does not make the implemented expectation terms or host equations equivalent.

- Section 3.3: The one-lead MCE recursion forecasts changes in the live target, whereas Dynare’s native PAC form forecasts changes in the declared components. The dwelling-stock adjustment enters the live dwelling-investment target but is omitted from the native components, a difference that remains even without momentum lags.
- Appendix 18: The same target distinction applies to the household balance-sheet terms in consumption and to the stock terms in non-mining business and dwelling investment. Equivalence of the full host equations would also require matching the growth-neutrality treatment; order one does not establish that the corrections agree.
- Conclusion, disclosure 9: The reported difference of about $10^{-4}$ per quarter is a difference in the expectation term measured along the solved MCE paths for the 100 basis-point monetary shock. It does not bound how much the impulse responses would change if the model were re-solved with the native form.

Qualify each exactness claim as a statement about the order-one filter for a common input under the same conventions, not about equivalence of the full implementations, and keep the along-path comparison distinct from any claim about re-solved responses.

---

### 22. Information cut-off for recursive forecasts

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Three tiers differ in what is re-done at each
origin: a fixed tier that re-launches today’s model at the origin (the
most look-ahead), a relaunch tier that also re-fits the baseline’s
steady-state scalars, and the *recursive* tier, pre-registered as the
headline, in which the whole pipeline — the data bridge, every block
re-estimated on data cut at the origin, the joint model rebuilt and
gated — runs in a scratch clone before the forecast.

**Feedback**:
The recursive evaluation says that the pipeline was rerun on data cut at each forecast origin, but it does not fully specify what information went into the inputs at each launch. Possible look-ahead from observations or releases after the origin is distinct from using revised observations from the final 2026Q2 vintage.

- NAIRU and initial unemployment gaps: Was the two-sided Hodrick–Prescott filter ($\lambda=10^5$) rerun after cutting the unemployment data at each origin, or was a trend fitted to the full 2026Q2 history simply truncated? In the latter case, observations dated after launch could affect the initial unemployment gap and thus the interpretation of the out-of-sample results.
- Shared belief core: Was the ported core held fixed even at forecast origins before the end of its estimation sample? If so, its coefficients could carry information from beyond those origins.
- Other constructed inputs: Were annual benchmarks and detrending rebuilt using only observations and releases available at each origin, or did the forecasts reuse final-vintage benchmarks or full-window detrending? Reuse could introduce information that was not available at launch.

Please document the information cut-off at each origin and distinguish what was reconstructed from what was carried over, separately from the use of revised final-vintage observations. As written, the evaluation does not establish feasible real-time forecast performance.

---

### 23. Estimation summaries overstate what was fitted

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> First, each behavioural block is estimated on its own, as a Dynare block
file `auspac/blocks/<block>.mod` with its driver: ordinary least squares
for the targets, seemingly unrelated regressions for the auxiliary
belief systems, and non-linear least squares for the PAC hosts, on
Australian quarterly data from the mid-1990s to the June quarter 2026
vintage (samples start between 1993 and 1996, by block and equation; the
block sections report each one).

**Feedback**:
The estimation summaries blur the distinction between fitting or testing a coefficient on Australian data and using that estimate in the model of record.

- **Overview, two-stage build:** The wording implies that the auxiliary belief systems are re-estimated by SUR on the June 2026 vintage. As Section 3 explains, the shared core used by five of the six PAC hosts is ported without re-estimation from the archived model, whose SUR sample ended in 2024Q3. Computing the PAC expectation loadings from the companions and the adopted host parameters is a separate step, not a separate estimation. The PAC fits themselves include both adopted conditional estimates and diagnostic estimates that are not used in the model.
- **Conclusion, estimation recap:** In addition to implying a fresh SUR fit, the recap does not make clear that the CES technology parameters are imposed at reference values, not estimated by OLS. The PAC hosts are fitted and tested on Australian data, but only the dwelling-investment error-correction speed is adopted from a current estimate; the other five are calibrated.
- **Relation to the Australian model literature:** ‘PAC dynamics, estimated on Australian data’ overstates the evidence. Some PAC coefficients are fitted to Australian data, but that description does not extend to the five calibrated speeds, the ported shared belief core or the computed expectation loadings.

Revise the three summaries to distinguish the current-vintage estimates actually adopted from diagnostic fits, ported belief coefficients, imposed CES parameters, calibrated speeds and computed loadings. Date the archived SUR fit separately and qualify the comparison with the Australian model suite accordingly.

---

### 24. Neutrality tests need shock-specific scoring rules

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A permanent change in population or labour efficiency
(each alone, and each together with world demand), participation, hours
or the NAIRU should move every real level one-for-one, and a permanent
rise in the inflation target should move every nominal level and leave
every real one unchanged. Of the 1,119 scored rows, 1,032 pass. The
target arm passes in all three regimes. In the permanent supply arms
every level passes except two.

**Feedback**:
The neutrality probe is described in blanket terms, but the required response and whether a variable is scored depend on the shock. Without those distinctions, readers cannot tell what the pass count or failure list establishes.

- Solution and Diagnostics, permanent supply shocks: The statement that ‘every real level’ must move one for one is incorrect. Employment should remain unchanged after efficiency and trend-hours shocks, and the real wage should remain unchanged after population, participation and NAIRU shocks. Consumption and imports are reported but not scored on the home-only arms. The 1,032 passes out of 1,119 scored rows must therefore be read against the shock-specific benchmarks and scoring coverage, not the blanket rule.
- Long-Run Neutrality, LR1 and LR2: The criteria do not identify the real-wage measure being scored or say whether it is tested after a trend-hours shock and, if so, against what benchmark. The model’s wage is compensation per employee and its trend productivity term includes hours per head, so unchanged employment in heads does not imply unchanged real compensation per employee.
- Long-Run Neutrality, LR3: The statement that temporary shocks leave no long-run effect is too broad. A temporary shock can permanently shift nominal price levels even after inflation returns to baseline. The failure list does not tell readers which nominal levels were tested and passed and which were excluded.

State the neutrality benchmarks by shock and variable, distinguishing scored rows from those only reported. Identify the real-wage measure and clarify whether it is scored after a trend-hours shock and, if so, against what benchmark. For LR3, specify which variables must revert and distinguish nominal levels that passed from those excluded.

---

### 25. The VAR resolvent does not match the defined PAC present value

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Under *VAR-based expectations* (the reference’s REGIME$`=0`$ and the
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

**Feedback**:
The appendix does not establish that the printed VAR resolvent or the loadings it is meant to produce follow from the stated PAC weights and forecast timing.

- In `eq:pac_pv_closeform`, the displayed operator omits the cost-share prefactor and sums from power one rather than zero. Writing $\kappa=c_y/(c_y+c_\Delta)$, the printed sum with forecasts $\Phi^i X_{t-1}$ gives $\kappa(I-\chi\Phi)^{-1}$. If the intended forecast is of $X_{t+i}$ conditional on information at $t-1$, the exponent is $i+1$ and the operator is $\kappa\Phi(I-\chi\Phi)^{-1}$. Neither generally equals the displayed $(I-\chi\Phi)^{-1}\chi\Phi$. This leaves the mapping from the stated weights to the minted loadings unverified; it does not establish an implementation error.
- The numerical comparison with the truncated series $\sum_{h\geq1}(\chi\Phi)^h$ checks two evaluations of the same one-based operator, not whether its timing and scaling match the stated $d_i$. Likewise, reproducing the archived loadings on the archived companions checks the port, not whether those loadings follow from the PAC first-order condition.

Clarify the forecast dates and derive the corresponding operator from the stated weights, including the cost-share prefactor. Distinguish verification against the defined PAC present value from the geometric-series and port-reproduction checks.

---

### 26. The FR-BDF slack coefficient needs a comparable regressor

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> so the leg takes FR-BDF's output-gap coefficient of $`0.09`$ in its
VA-price equation , divided by the non-mining share because the model's
demand gap is share-weighted (disclosure 3).

**Feedback**:
Dividing FR-BDF’s coefficient of $0.09$ by AUSPAC’s non-mining market share of $0.583$ preserves a loading of $0.09$ on AUSPAC’s unweighted non-mining market gap, not on its aggregate output gap. This is a valid unit conversion for the sectoral gap, but it does not establish that the sectoral gap measures the same slack as the FR-BDF regressor. The distinction matters because the paper identifies this calibrated term as its main channel from monetary policy to prices.

- **Monetary CPI sensitivity (Section 11):** Halving and doubling the coefficient in the earlier model gives R0 CPI troughs of $-0.10$ and $-0.32$ percentage points, respectively. This shows that CPI is sensitive to the coefficient, but not whether using the undivided $0.09$ would bring the model of record’s trough inside the class band.
- **Interpretation of the CPI excess (Section 8):** The trough moves nearly in proportion to the demand coefficient while the real responses barely move. This shows the importance of the demand term within the chosen specification; it does not separately quantify the effect of the wage–price specification.
- **Definition of the demand gap (Section 8):** If most of a demand change falls on the residual market sector, its gap can move appreciably more than the aggregate gap. Whether the calibration gives a stronger price response to comparable slack depends on which gap FR-BDF uses and how the monetary shock moves the two AUSPAC gaps. The rescaling alone does not show how much this term contributes to the larger CPI response.

Identify the slack measure underlying FR-BDF’s $0.09$, clarify whether the calibration is meant to match the response to slack in the price-setting sector or to economy-wide slack, and explain why the chosen mapping is appropriate before interpreting the excess over the class band.

---

### 27. Balanced growth at the reference drift is not growth neutrality

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On a balanced-growth path the host must grow with its trend, which
requires the coefficients on trend growth in
(<a href="#eq:dd_expectations_host" data-reference-type="ref"
data-reference="eq:dd_expectations_host">[eq:dd_expectations_host]</a>)
to sum to one. Dynare mints the correction $`\mathrm{GN}`$ that restores
the identity together with the loadings

**Feedback**:
The stated sum-to-one condition does not describe the implemented R0 growth accounting in the investment hosts. Their growth loadings fall short of one, and a fixed expectation intercept supplies the remainder at the vintage’s assumed drift. This establishes coherence at that drift, not a unit marginal response to a sustained change in trend growth within the same vintage.

- Non-mining business investment: the momentum lags, the lagged trend-growth loading ($0.0024$) and the growth-neutrality correction $\phi^{gn}$ sum to about $0.530$, not one. The trend-expectation intercept ($0.0026$) supplies the remaining contribution at the reference drift. With that intercept held fixed, the equation is not homogeneous in trend growth. The balanced-growth probe therefore verifies coherence at the assumed drift; it does not establish that the host can track a different sustained growth rate without a standing target gap or a contribution from other terms.
- Mining investment: the momentum and growth-correction coefficients sum to about $0.466$, and the expectation intercept supplies the remaining share at the calibrated drift. This correction does not make the equation neutral to an arbitrary change in effective-labour growth at fixed coefficients, and the permanent level-shock tests do not establish neutrality to a change in trend growth. The expectation also forecasts only the commodity-price and exchange-rate components represented in its companion, not the full Australian-dollar commodity-price term in the live target.

Revise the general growth-neutrality statement to show how the loadings and intercept deliver baseline growth in each host, distinguish that accounting from neutrality to a change in drift, and qualify the description of what the mining expectation forecasts.

---

### 28. R0 neutrality results do not reconcile

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Over all eighteen arms and three regimes the probe scores 1,119 wall
rows, of which 1,032 pass and 87 fail (disclosure 96). Seventeen of the
failures are on the permanent supply arms.

**Feedback**:
The long-run neutrality summaries appear to report different R0 results, but it is unclear whether they refer to different runs or apply different scoring rules.

- Temporary shocks: the supply section appears to enumerate ten distinct R0 failures, whereas the earlier three-regime full battery reports 19 in R0 (19 in MCE and 32 in HY). The system section reports 87 failures out of 1,119 scored rows across all three regimes, with 1,032 passes and 17 failures on the permanent supply arms (disclosure 96).
- Permanent supply shocks: the supply section identifies only non-mining business capital as failing. The solution appendix also reports an export failure on the joint efficiency and world-demand arm, with exports ending 1.06 per cent higher in R0 and HY. The appendix dates these figures to an earlier full battery, but the supply section does not establish which run its account describes.
- Overview: ‘sixteen of eighteen’ counts shock arms subject to tolerances, not arms that pass every test.

Please identify the run behind each summary and clarify whether differences in model build, scored objects or settlement criteria explain the discrepancies. Distinguish the number of arms tested from the number that pass every test.

---

### 29. Historical chain-volume reconciliation is unclear

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The defining closure is on the production side. Expenditure GDP is built
from its components, and non-mining market value added is what remains
once the other four sectors, net product taxes and the statistical
discrepancy are subtracted,

**Feedback**:
The model’s production and expenditure GDP add up exactly by construction, but the underlying chain-volume series are not generally additive outside their reference period. The machine-precision reconciliation checks that the model implements the identity; it does not establish agreement with an independently measured non-mining volume series or show how historical non-additivity is handled.

- Industry partition and market slack: Any chain-linking discrepancy not captured by a separate adjustment can enter residual non-mining market value added and hence `AU_YHAT_NM_DEM`, the gap that drives prices, investment and hours. It is unclear whether the residual demand item and the historical statistical discrepancy absorb the non-additivity before that gap is constructed. The description of the residual is also incorrect in referring only to supply-determined output: the calculation subtracts demand-determined non-market output as well.
- Market-sector deflator: It is unclear whether the historical volume denominator is a separately chain-linked market-sector aggregate or a residual obtained by subtracting published industry chain volumes from total GVA. If it is a residual, non-additivity can introduce a time-varying discrepancy into the denominator and affect the measured markup, particularly when mining’s relative price shifts. The simulated residual identity does not establish how this historical denominator was constructed.

Clarify how the historical volume series and discrepancy adjustments feed into residual market value added, measured slack and the deflator denominator, distinguishing that reconciliation from exact adding-up on projections. Correct the description of the production residual to include demand-determined non-market output.

---

### 30. MCE consumption growth correction falls short on the baseline

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> g^{c} = 1 - \beta^{c}_{1} - \frac{\beta^{c}_{0}}{1-\beta(1-\beta^{c}_{0})} - \alpha_{wb},

**Feedback**:
The displayed MCE consumption correction subtracts $\alpha_{wb}=0.18$ even though the reference-adjusted labour-income leg contributes no growth on a balanced no-shock path. With detrended after-tax labour income $wt_t$ constant and effective-labour growth equal to its reference, $\Delta wt_{t-1}+\Delta els_{t-1}-\Delta els^{\mathrm{ref}}_{t-1}=0$, as in the displayed host equation and its compiled counterpart. At a zero target gap, the momentum lag, forward recursion and growth-neutrality term therefore supply only $0.82g$, leaving a shortfall of $\alpha_{wb}g$, where $g$ is the anchor’s growth rate. At the stated drift, if no other term supplies an offset, error correction would need a standing target–consumption gap of about 0.8 per cent. Consumption could then grow with its anchor, but not at a zero target gap.

Clarify how baseline growth is achieved in the implemented MCE host: does another term offset the shortfall, or does error correction act on a standing target gap? In the household equation, the regime overview, the PAC appendix and the solution diagnostics, distinguish baseline growth neutrality from neutrality to a change in effective-labour growth relative to a fixed reference. With `au_cwg_on` switched on, the subtraction can offset the labour-income leg’s contribution in the latter calculation, but it does not account for the missing growth on the reference path itself.

---

### 31. Unclear coverage of the recursive forecast evaluation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The recursive pipeline then runs at 47 of the 58 origins
and at 42 of the 43 headline origins, so the pre-registered test is
complete. With the scorer, benchmarks and claim rules unchanged, the
recursive forecast has a lower RMSE than the AR benchmark in 6 of the 16
headline cells (3 significant) and the AR is significantly better in 9;

**Feedback**:
The forecast account does not reconcile which origins were eligible, which could be run recursively, and which contributed to each set of scores. Without that distinction, it is difficult to compare the initial and rerun benchmark results or assess the cash-rate claim.

- **Headline rerun:** The pipeline runs at 47 of 58 origins and 42 of 43 headline origins. The paper does not identify the 43 eligible origins, the one that remained missing, or the pre-registered coverage rule under which 42 runs count as complete. This matters for the cash-rate claim because 11 consecutive origins still could not be run recursively, but only one appears to fall within the headline sample.
- **Conclusion:** It is unclear whether all forecasts contributing to the scores for the 42 headline origins used coefficients estimated only on data through their respective origins. Did the failed re-estimations for samples ending in 2019Q2–2021Q4 affect the scored run, or only later forecasts? If any full-sample fits entered the scores, those forecasts used a different information set from the one specified for the evaluation.
- **Initial evaluation:** Only 25 of the 43 headline origins ran recursively, all in 2010–2017. If the 11 post-pandemic origins are a subset of the 43 headline origins, seven of the 18 initial headline failures fall outside that subset. The initial and rerun recursive benchmark results therefore need to be read against their respective sets of origins.
- **Price-block discussion:** The statement that re-estimation failed at every origin from 2019Q2 to 2024Q2 needs to be reconciled with the rerun. The reason for the failures is not clear from the price-block discussion: failures on samples ending in 2019 cannot be explained solely by fitting lags through the pandemic quarters. The recursive record does not show how AUSPAC would have performed when re-estimated and launched during the 2021–23 inflation surge and disinflation. That limitation concerns launch origins, not necessarily the dates covered by forecasts from earlier launches.

Please reconcile the two runs origin by origin: identify headline eligibility, the estimation cut-off, the reason for any recursive failure, any full-sample substitute, and which scores, if any, used each forecast. State the pre-registered coverage rule that makes the rerun complete and distinguish the recursive scores from any scores that include full-sample substitutes.

---

### 32. Anchor drift in nominal expenditure valuation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Nominal
expenditure levels are formed from the volume and the deflator level
with a visible bridge, for example
$`\ln M^{N}_t = \ln M_t + P_{M,t}/100`$ (`AU_MN_L`); likewise for
business and dwelling investment, consumption and government
consumption, while the aggregate export deflator is nominal over real
exports.

**Feedback**:
Section 8 defines the actual deflator level as $P_{j,t}+P^{\star}_t$, but the displayed nominal expenditure conversions use the stored, anchor-net level $P_{j,t}$ alone. The two valuations differ whenever cumulative anchor drift is non-zero, so the displayed conversions do not by themselves establish how expenditure is valued in the nominal accounts.

- Section 8 and Appendix 14, B135–B139: the displayed nominal import identity omits $P^{\star}_t$. In B135, nominal import growth less real import growth therefore differs from `AU_PI_M` by minus the anchor–target inflation gap, after conversion to common units. The same omission affects the business-investment, consumption excluding rent and dwelling-investment conversions; the government-consumption bridge likewise uses the stored deflator alone.
- Appendix 14, B195–B196: the import-demand relative prices restore `AU_P_STAR_L`, but this does not establish which price is used for nominal import valuation. The household purchasing-power measure and the business user cost also restore the drift, and the household consumption price explicitly restores a price add-factor as well.
- Nominal GDP and related ratios: the displayed bridges do not establish whether downstream identities restore the drift before forming these aggregates. The LR4 results for real variables do not resolve that accounting question.

Please distinguish the anchor-net reporting series from the valuations used in nominal GDP, related ratios and the external accounts. State the valuation convention consistently and identify where `AU_P_STAR_L` and any price add-factors enter.

---

### 33. Re-run changes the model after seeing results yet is called the pre-registered test

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> and estimates both with one
free dummy per quarter of 2020Q1–2021Q4, the device the employment host
already used. The recursive pipeline then runs at 47 of the 58 origins
and at 42 of the 43 headline origins, so the pre-registered test is
complete.

**Feedback**:
The re-run meets the reported coverage requirement after changing how the price and wage lags are estimated. Retaining the pre-registered scorer, benchmarks and claim rules does not by itself establish that the revised estimation pipeline was covered by the registration. Unless the protocol allowed this change, the favourable cash-rate result is evidence from a modified-model re-run, not a result of the original pre-registered test.

---

### 34. Headline CPI and consumption-deflator notation overlap

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The energy and food legs make $`\pi^{C}`$ the household
consumption deflator its history already is (the ABS household final
consumption deflator, which contains fuel and food), so households’ real
income, deflated by the consumption deflator, falls when fuel or food
prices rise.

**Feedback**:
The paper uses $\pi^C$ for two different series: the labour section identifies it as headline CPI inflation (ABS 6401), while the price block uses it for household consumption-deflator inflation (`AU_PI_C`) and denotes headline CPI inflation by $\pi^{au}$. This overlap makes it difficult to tell which price series the equations use.

- Wage indexation: B103 uses `diff(log(AU_PQ(-1)))`, the lagged growth of `AU_PQ`. If `AU_PQ` is the headline CPI level, B103 agrees with the labour section. If it is a different index, the wage response to import-price and exchange-rate shocks need not follow the stated CPI channel. The distinction matters for wage–price feedback because the two indices respond differently to food, energy and dwelling prices.
- Liquid-asset erosion: B34 uses `diff(log(AU_PQ))`. It agrees with the household-account equation if `AU_PQ` has the same growth rate as headline CPI. If it is a different deflator, the difference between its inflation rate and CPI inflation changes the liquid-asset ratio and, through it, the consumption target.

Use distinct notation for headline CPI and the consumption deflator, define `AU_PQ` and `AU_PI_C` in those terms, and state explicitly which series is used for wage indexation in estimation and simulation and for liquid-asset erosion in B34.

---

### 35. Baseline for forward optimal control is unclear

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> In R0 the optimal plan is a sequence of policy surprises on the
forecast of record. In MCE and HY it is announced at launch and fully
credible, so it is optimal policy under commitment; its loss is
evaluated on the R0 forecast plus the regime’s policy deviations, and
only deviations are published. Discretion and rule switching are not
built.

**Feedback**:
The optimal-control subsection says that MCE and HY losses are scored on the R0 forecast plus policy deviations generated around a different baseline. It does not say whether that same path is used to optimise the plan or to check feasibility. The baseline affects both the loss being minimised and which plans satisfy the optional cash-rate lower bound and unemployment floor.

Full credibility establishes commitment to the announced plan within MCE or HY, but it does not establish that the plan is optimal for a forward equilibrium starting from the forecast used to score it. In a nonlinear model, policy responses may depend on the baseline.

Please state which path is used to optimise the plan, which is used to score the loss, and whether the bounds are checked on the path the forward model solves or on the path used for scoring. If the scored path is not itself a forward equilibrium, qualify the claim of optimality under commitment accordingly.

---

### 36. PAC depth, roots and horizon weights are not reconciled

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs rework
**Status**: [Pending]

**Quote**:
> The weights $`d_i`$ in <a href="#eq:pac_foc" data-reference-type="eqref"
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
data-reference="eq:pac_cost">[eq:pac_cost]</a>.[^9]

**Feedback**:
The PAC appendix does not make clear how adjustment depth, momentum lags and discounting determine the roots and horizon weights. As written, the geometric weights, the exact no-lag recursion and the archived calculations are not clearly distinguished.

- **Geometric weights:** The single-root formula is presented for general depth $m$, although higher-order adjustment can involve several stable modes. Even in the standard quadratic problem with a first-difference adjustment cost, the impact weight on target growth is the solved error-correction speed, not the deviation-cost share. The appendix does not establish the restrictions under which the displayed weights follow from the cost problem.
- **One-lead recursion and growth neutrality:** Section 3 limits the recursion’s exactness to hosts without momentum lags. Subtracting the lag weights gives the exact balanced-growth correction for the implemented one-lead rule; it does not derive the higher-order PAC expectation. The appendix blurs that distinction, and the archived table also seems to use a different depth convention: some reported lag counts do not equal $m-1$.
- **Archived roots:** It is unclear whether the archived $\chi$ is an undiscounted characteristic root or the discounted root used in the present-value resolvent. The archived value-added price row appears to report $m=1$ and $\chi=0.1736$, whereas the displayed recursion gives $0.98(1-0.2577)=0.727454$; the row also has a non-zero momentum lag. If the depth-one rows follow the no-lag recursion, their $b_0$ values imply present-value discounts of about $0.728$ for value-added prices and $0.783$ for consumption, rather than the apparent entries of $0.174$ and $0.010$. Whether this is a numerical inconsistency depends on how the archived polynomial uses $\omega$ and how the consumption clamp enters the calculation.
- **Footnote 9:** It is unclear which characteristic polynomial is being described and how its stable root $\chi$ relates to $(1-b_0)\beta_{\mathrm{pac}}$. The coupled definitions at $m=1$ can determine a root, but whether the stated degrees and uniqueness claims apply at higher orders depends on the polynomial and the restrictions imposed.

Please state the lag and discount conventions, show when the geometric weights follow from the cost problem, and distinguish the exact no-lag result from the growth-neutrality correction for the implemented rule. Identify the polynomial in Footnote 9 and the conditions for its higher-order claims, and explain the archived depth and root entries, including the role of $\omega$ and the clamp. In particular, clarify whether the two uses of $m=1$ refer to different specifications or whether the one-lead recursion approximates the archived calculation.

---

### 37. Unreconciled long-run net foreign asset results

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the largest
are net foreign assets, which return slowly: fifty years after a ten per
cent appreciation they are still $`1.9`$ per cent of quarterly GDP below
their no-shock path in R0 ($`1.0`$ in MCE and $`1.7`$ in HY), and after
a cost-push shock $`1.2`$ to $`2.1`$ per cent above it

**Feedback**:
The paper gives two materially different R0 net foreign asset deviations at quarter 200 after a 10 per cent appreciation, without making clear whether the runs or the ratio units differ.

- Section 11.2 reports net foreign assets 1.9 percentage points of quarterly GDP below the no-shock path on the older full-battery run. The deviation is shrinking over the reported interval, but at quarter 200 it is still 38 times the LR3 tolerance, so the row fails the exact test.
- Section 4 reports a deviation of 3.8 points of the ratio at the same horizon. The caveat in Section 11.2 identifies the older full battery but does not establish which run produced the Section 4 figure. That provenance matters because the revisions affect the external adjustment being tested. The reported 100-quarter half-life also does not explain Section 4’s quarter-400 result if applied as a constant decay rate.

Please identify the run, shock and ratio units behind each figure, state the quarter-200 result and settlement verdict for each run, and clarify how the reported half-life should be read alongside the quarter-400 result.

---

### 38. Inconsistent treatment of rent in household consumption

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B429)
*\[long-run\]*`AU_TLS = AU_XR_TLS*((AU_HH_COR-AU_C_RENT_K)*au_tlsp_cnr+AU_C_RENT_K*au_tlsp_crent+AU_IB*au_tlsp_ibx+AU_IH*au_tlsp_ih+AU_G*au_tlsp_gc+AU_IG*au_tlsp_gi+AU_X*au_tlsp_x+AU_IV_L*au_tlsp_inv)`\
(B430) *\[long-run\]*`AU_SD_GDP = 100*AU_SD/AU_YER`\
(B431)
*\[long-run\]*`AU_TLS_N = AU_XR_TLS*(AU_EN_C*(au_tlsp_cnr+AU_C_RENT_K*(au_tlsp_crent-au_tlsp_cnr)/AU_HH_COR)+AU_EN_IB*au_tlsp_ibx+AU_EN_IH*au_tlsp_ih+AU_EN_G*au_tlsp_gc+AU_EN_IG*au_tlsp_gi+AU_EN_X*au_tlsp_x+AU_PGDP*AU_IV_L*au_tlsp_inv)+AU_TAU_GST_GAP*AU_EN_C`\

**Feedback**:
The household section defines `AU_HH_COR` as consumption excluding rent, but the product-tax and non-market demand equations treat rent as a component of it. The distinction matters for what the host models and how consumption is allocated and valued.

- Non-market demand (B351–B352): B351 subtracts the trend rent defined in B352 before applying the non-rent demand weight. If `AU_HH_COR` already excludes all rent, this subtracts rent from a rent-free series and affects the allocation of value added between non-market services and the residual non-mining market sector.
- Product taxes (B429 and B431): Both identities apply the rent tax rate to a portion carved out of `AU_HH_COR`. If the host includes baseline rent, the split is coherent but the household definition is misleading. If the host excludes all rent, the identities incorrectly reclassify part of non-rent consumption at the rent rate instead of applying it to a separate rental base.
- Consumption growth, expenditure GDP and nominal valuation: The household section constructs total consumption growth by adding only a dwelling-services gap correction. The separate `AU_C_RDEV` term in expenditure GDP is consistent with the host including baseline rent but excluding its cyclical adjustment. The distinction also determines what B396 values at the consumption deflator.

Clarify whether the series used to estimate `AU_HH_COR` includes baseline rent or excludes all rent, and reconcile the household definition with the consumption-growth correction, the rent adjustment in expenditure GDP, the nominal valuation in B396, the product-tax split and the non-market demand bridge.

---

### 39. Convergence does not establish non-linear optimality

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Because
the model is non-linear in levels, the programme is solved on measured
multipliers (one policy impulse per control quarter through the regime’s
own simulator), the full model is re-run at the optimum, and the
linearisation error is fed back until the plan stops moving. In R0 the
plan is a sequence of policy surprises on the forecast; in MCE and HY it
is announced and fully credible, which is optimal policy under
commitment, and only deviations are published.

**Feedback**:
A plan that stops changing in the feedback loop is not necessarily locally optimal for the non-linear simulator. If the feedback corrects only the projected paths and leaves the policy multipliers fixed, the quadratic programme can reproduce the non-linear path at convergence while still using the wrong marginal responses for the non-linear first-order conditions, including those for any binding constraints. A nearby feasible plan could therefore lower the simulated loss even though the iteration has converged and the reported loss is evaluated on the non-linear path.

Please clarify whether the policy multipliers are remeasured as the plan changes, and distinguish local optimality for the non-linear simulator from optimality for the final quadratic approximation when describing the converged plan, including the claim of optimal policy under commitment in MCE and HY.

---

### 40. Non-market potential growth and level are not reconciled

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B205) `AU_YSTAR_NMK_G = AU_NMK_TREND+au_g_y/100+AU_K_G_G(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(diff(AU_YSTAR_L(-1))-au_g_y/100)+res_AU_YSTAR_NMK_G`

**Feedback**:
It is unclear whether the non-market potential growth rate in B205, which B207 uses to anchor government consumption, is the change in the non-market potential level in B258, which B259 uses to measure slack. Taking the first difference of B258 and subtracting B205 gives $\kappa[\texttt{AU\_G\_QNM}_{t-1}-\texttt{au\_g\_y}]/100$ plus the B254 residual less the B205 residual. The two measures therefore agree only if these terms are both zero or offset one another. Please reconcile the equations algebraically and clarify whether that condition holds both on history and on the no-shock path, where the paper says non-market potential anchors government consumption.

---

### 41. Missing unit conversions in fiscal property income

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B232) a0`AU_YF_F = AU_I_F_GAP*au_w_F_ss-AU_TAU_F_GAP`\
(B233) a0`AU_YF_G = AU_I_GAP*au_w_G_ss`\
(B234) a0`AU_YF_H = AU_TAU_F_GAP+AU_TAU_N_GAP+AU_TAU_G_GAP+AU_I_H_GAP*(-(au_w_F_ss+au_w_G_ss+au_w_N_ss))`\
(B235) a0`AU_YF_N = AU_I_N_GAP*au_w_N_ss-AU_TAU_N_GAP`

**Feedback**:
B232, B234 and B235 mix units: they combine interest-rate gaps multiplied by stock weights with fiscal flows expressed as fractions, but omit the `/100` conversion used for the same interest terms in the corresponding balance equations B215, B217 and B218. B215 makes the inconsistency particularly clear: it divides the identical firm interest term by 100 before combining it with the identical tax gap. Relabelling the property-income series as percentage-point flows would not fix the error, because the fiscal terms enter unchanged.

Apply the `/100` bridge to the interest terms in B232, B234 and B235, and clarify whether the affected series are used in simulation or only for reporting, since that determines whether the correction changes model results or only reported figures.

---

### 42. Deflator speeds depend on trends omitted from simulation

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> With the trends the error-correction
speeds are $`0.191`$ ($`t = 4.29`$) and $`0.157`$ ($`t = 3.66`$);
without them they are $`0.012`$ and $`0.018`$. The import-price speed
depends on the kinked form

**Feedback**:
The error-correction speeds in Table 9 are estimated with kinked historical relative-price trends that the projection does not extrapolate. Without those trends, the business-investment speed falls from $0.191$ to $0.012$ and the non-energy import speed from $0.157$ to $0.018$. The import estimate appears particularly sensitive to the trend specification: it is $0.008$ with a linear trend alone and $0.157$ with the 2011Q3 kink. The reported $t$-statistics measure adjustment conditional on the fitted specification; they do not establish cointegration, and the paper reports no cointegrating weight for the non-energy import target.

Please describe the Table 9 speeds as conditional on the historical trend specifications and qualify what the estimates establish about the projected strength of error correction. In particular, it remains unclear how sensitive medium-run import-price pass-through and the response of the relative price of capital goods, and hence investment dynamics, are to using these speeds in simulation.

---

### 43. Forward regimes used for policy work without determinacy evidence

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> Perfect foresight finds a path; it
does not certify that the path is unique, and no determinacy claim is
made for either forward regime

**Feedback**:
The forward-guidance scenarios and commitment plans are conditional on the paths returned by the perfect-foresight solver. The paper explicitly leaves determinacy open, and the reported solve accuracy does not establish that these policy results are robust to alternative solution paths. The policy rule’s long-run inflation coefficient of about $1.02$ does not, on its own, show that either regime is close to indeterminacy.

---

### 44. Frozen and live coefficients in the archived $h$-vector table

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Two implementation notes applied to the reference. First, its housing
investment and non-mining business investment blocks carried the *frozen
belief-vintage record* in `tab_hvectors.tex` for documentation, but the
*live* REGIME$`=0`$ expectation for these blocks used the analytical
$`\kappa`$ growth-neutral form
<a href="#eq:pac_kappa" data-reference-type="eqref"
data-reference="eq:pac_kappa">[eq:pac_kappa]</a> rather than the frozen
literal.

**Feedback**:
The archived $h$-vector table does not clearly distinguish coefficients retained for documentation from the coefficients or formulas that actually ran.

- **Consumption:** The table appears to report 0.0465 on the netted own-target lag $\hat{c}_{t-1}$, but both the text and the table note say that the loading was exactly zero. If 0.0465 was used in the archived equation, subtracting the potential-output anchor affected the expectation term; if the live loading was zero, the netting had no effect.
- **Housing and non-mining business investment:** The opening calls all six frozen vectors live, and the table presents them as policy-function coefficients. Yet the implementation note says that these two blocks executed the analytical $\kappa$ growth-neutral forms in $\mathrm{REGIME}=0$, not the frozen vectors. The appendix does not establish whether the tabulated columns reproduce the expectations that actually ran.

Label the vintage and live status of each affected column. For the two investment blocks, clarify whether the frozen vectors are equivalent to the executed $\kappa$ forms or are for documentation only. For consumption, reconcile the 0.0465 entry with the stated zero by identifying which coefficient was frozen, which was used in the archived equation, and whether the netting affected the expectation.

---

### 45. Reliability of HP-filtered gaps at forecast launch

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A two-sided
trend avoids the end-of-sample bias of a one-sided trailing mean, which
we measured at 0.68 percentage points.

**Feedback**:
The comparison with a one-sided trailing mean does not establish that the two-sided Hodrick–Prescott (HP) trend gives a less biased NAIRU estimate at forecast launch. At the final observation, the HP estimate uses only current and earlier data and can be revised as later observations arrive.

- NAIRU comparison: Without a stated benchmark and information set, it is unclear whether the reported 0.68 percentage points measures endpoint bias, a difference between filters or a subsequent revision. Revisions matter for the launch-date unemployment gap, which feeds the lagged policy rule.
- Out-of-sample evaluation: The key distinction is whether the trend was recomputed using only data available at each launch. Interior estimates from a single full-history fit would incorporate later unemployment observations.
- Sector output gaps: The trailing-mean comparison does not quantify how sensitive the sector gaps (HP-filtered with $\lambda=1600$) are to the addition of later observations. Their histories are used to initialise the belief states, so revisions matter for interpreting expectations at launch.

Define the benchmark and information set behind the 0.68-point figure, clarify whether the NAIRU trend was recomputed at each forecast origin using only observations available at that launch, and report how much the launch-date NAIRU and sector gaps change when later observations are added, or qualify the claims about their reliability if those revisions have not been measured.

---

### 46. Net foreign asset convergence after an appreciation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> All of these rows return
inside their tolerance by quarter 400, where the only failing rows are
the five capital rows above. The slow return of net foreign assets is
the cost of an equilibrium real exchange rate with neither a
net-foreign-asset term nor an interest-spread integral (disclosure 98)

**Feedback**:
The reported R0 path of net foreign assets after a 10 per cent appreciation is difficult to reconcile with the LR3 pass at quarter 400. Whether the figures agree depends on the dates, units and model runs behind them, and on what the reported half-life measures.

- Section 4 versus the conclusion’s standing limitations (disclosures 13 and 96): Section 4 says all temporary-shock rows are within tolerance by quarter 400, including the net foreign asset ratio, whose tolerance is 0.05. The conclusion reports that after 100 years (quarter 400) net foreign assets are still about 0.5 per cent of quarterly GDP below the R0 no-shock path. If the ratio and reporting scale are the same, that shortfall is ten times the tolerance and cannot be a pass on the same run.
- Households (disclosure 93): It is unclear whether the roughly 100-quarter half-life describes this response. If the 3.8-point deviation after the appreciation is measured at quarter 200 in the same units as the 0.05 tolerance, constant decay at that half-life would leave about 0.95 points at quarter 400, still above tolerance. The figures could be consistent if the half-life describes a different experiment, a later phase or only one component of the adjustment.

Clarify when the 3.8-point deviation was measured, give the probe’s ratio definition and reporting scale, and identify the model run behind each figure so readers can compare the quarter-400 shortfall with the LR3 verdict in the same units. Specify which experiment, phase or component the half-life describes.

---

### 47. Aggregate potential treats all capital alike

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The substitution elasticity $`\sigma = 0.5366`$ (`au_ces_sigma`) and the capital share $`\alpha = 0.35`$ (`au_ces_alpha`) are the reference’s non-mining-market
pair, imposed;

**Feedback**:
The aggregate CES applies the non-mining market capital share $\alpha = 0.35$ and substitution elasticity $\sigma = 0.5366$ to total capital. At a given total stock and effective labour input, an extra dollar of mining, dwelling or non-mining business capital has the same marginal effect on aggregate potential. This is an economic restriction, not just a change in architecture from branch-weighted potential or an accounting inconsistency.

- Aggregate slack: Holding expenditure GDP and effective labour fixed, new dwelling or mining capital can lower the aggregate output gap before it raises the corresponding sector’s capacity. Dwelling services use last quarter’s stock, and mining capacity responds with time-to-build lags. The reported responses do not show how sensitive measured slack is to this restriction when shocks change the composition of investment.
- Commodity and housing simulations: It is unclear how much the timing mismatch matters for consumption, dwelling investment and other equations that read aggregate slack rather than the non-mining market gap in the commodity-price simulation. Mining and dwelling investment also affect the capital-deepening term in the value-added price target on a different timetable from sector output. Capital deepening can lower that target independently of import-price pass-through, but its contribution to the reported commodity-shock CPI response is not quantified.

Explain why the non-mining CES pair is appropriate for the broader capital aggregate, beyond explaining how the CES is normalised. Show how sensitive the aggregate output gap and the commodity and housing responses are to this restriction, and quantify the contribution of the capital-deepening channel to the commodity-shock CPI response.

---

### 48. World-demand growth on the forecast and balanced-growth paths

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> trend drivers (population, labour supply, efficiency and world demand)
are extrapolated at their own measured drift; and the model is simulated
backward from the launch.

**Feedback**:
The paper does not clearly distinguish world demand’s historical de-drifting normalisation from its projected growth rate, leaving it unclear how the projected path is consistent with the reported common growth rate.

- Forecasting mode: The text says world demand is extrapolated at its own measured drift, but Section 4 gives 1.27 per cent per quarter as a historical de-drifting normalisation, not necessarily as the projection rate. It is unclear how the extrapolated trend enters the export and equilibrium real exchange-rate equations. If those equations do not remove the drift differential relative to domestic supply, the common-growth result may depend on whether the balanced-growth probe uses the same baseline construction as the operational forecast.
- Non-resource exports: Once the estimated export-share trend is frozen, it is not clear how the target grows at the common drift of 0.5537 per cent per quarter, given its unit elasticity to world demand. If the probe projects world demand at 1.27 per cent per quarter and the competitiveness term has no trend, setting the export equation’s drift to 0.5537 does not prevent exports from eventually growing faster than GDP. The relevant comparison is between the projected paths of world demand and competitiveness, not between the historical mean and the export equation’s drift parameter alone.

Please clarify which world-demand and competitiveness paths enter the relevant equations in the operational forecast and the balanced-growth probe, whether the two use the same baseline construction, and how the target’s growth reconciles with the common drift once the export-share trend is frozen.

---

### 49. Historical mining replays test an earlier specification

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Replicated from the record’s estimates with the outturns of the drivers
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

**Feedback**:
The historical mining replays do not establish how the current mining-investment equation performs. The specification used in the replays lacked the capital-stock adjustment, the Australian-dollar commodity-price input and the calibrated error-correction speed of 0.03 used in the headline commodity-price simulations. This matters because mining investment and capacity help drive the above-band GDP response to a permanent commodity-price rise.

- Section 6, ‘Episodes’: The opening can be read as attributing the historical fit to the model of record, although the paragraph later identifies the earlier specification. The 2012 unwind was reproduced in direction and size (RMSE of 22.5 per cent against 54 per cent for no change), but the 2003–13 surge was underpredicted by 62 per cent even with commodity prices imposed; without them, mining investment fell. These are in-sample replications, not forecasts. Neither result establishes how the current host would perform, and the shortfall does not distinguish between the target’s commodity elasticity, the adjustment speed and a missing channel.
- Appendix 19, ‘What the validation evidence supports’: The finding that mining investment responded too weakly to commodity prices is likewise evidence about the earlier specification. It is unclear whether the underprediction of the boom’s nominal appreciation carries over. The current model’s 4 per cent long-run real appreciation after a permanent commodity-price shock is not a like-for-like test of the boom’s nominal exchange-rate path.

Identify the earlier specification when introducing and interpreting the replays in both places, and attribute the reported investment and exchange-rate findings to that exercise rather than to the current model.

---

### 50. Which historical output gap does the check test?

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> and
it is re-derived from the data at every vintage. The base quarter is
chosen structurally rather than to centre the gap, so the gate’s wall
that the output gap be mean-zero and driftless on history is a genuine
test.

**Feedback**:
The evidential weight of the historical mean-zero and no-drift check depends on which output-gap series it tests and how that series was constructed.

- Supply section: Choosing the CES base quarter using the unemployment gap does not itself force the output gap to be mean-zero or driftless. But that choice alone does not establish that the check is independent of how the slopes and breaks in the historical efficiency trend $e_t$ were selected, or of the residual included in the supply equation.
- Data appendix: The appendix calls the Australian output gap a ‘filter construct’, whereas the main text defines `AU_Y_GAP` as log expenditure GDP less CES potential, plus a residual. It is unclear whether the filtered series is the historical aggregate gap used in estimation or an auxiliary series. If the residual reconciles the raw CES gap with a separately filtered history, the gap used in estimation could differ from the raw CES gap.

Please identify the historical series used for estimation and the one used for the check, stating whether the latter includes the historical residual. Clarify whether the residual reconciles the CES gap to a filtered series, and explain how the selection of the efficiency slopes and breaks and the base-quarter normalisation bear on the check’s independence.

---

### 51. Active and legacy exchange-rate present values are not distinguished

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B265) `AU_S_GAP = (1-au_frb_on)*(AU_S_GAP(-1)*au_s_rho+AU_S_GAP(-1)*au_s_mom-AU_S_GAP_LAG(-1)*au_s_mom+AU_S_BAR(-1)*au_s_mom-au_s_mom*AU_S_BAR(-2)-100*au_s_uip*AU_PV_I_UIP

**Feedback**:
The financial synopsis and solution appendix do not clearly distinguish the present value used by the active exchange-rate gap law from other present values that are defined or mentioned.

- Financial block, B265 and B294: The header incorrectly attributes the old branch’s direct equilibrium-rate and inflation terms to the active law. B265 instead adjusts the gap towards the negative of the discounted expected real-interest differential, centred by `X_AU_FRBREF`, with a commodity-cycle term and a risk premium. Inflation enters through the differential, while `AU_S_BAR` sets the equilibrium component of the total real exchange rate. B294 defines the old branch’s UIP present value, not `AU_PV_FRB`, whose definition is not shown in this block.
- Solution appendix, HY: The appendix lists three forward recursions—for the US policy-rate differential, the real-rate differential and the inflation differential—but Section 3 shows only the discounted real-interest differential entering the gap law. Are the nominal-rate and inflation recursions components of that sum, computed but unused by the law, or separate inputs? These readings imply different specifications unless the component recursions reproduce Section 3’s timing, discounting and reference-flow adjustment.

Correct the Financial block header and point readers to the definition of `AU_PV_FRB`, identifying B294 as the legacy UIP present value. In the solution appendix, trace the forward recursion that actually feeds the gap law and clarify the role, if any, of the nominal-rate and inflation recursions.

---

### 52. Introduction: targets described as cointegrating relations

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The design
is a system of long-run targets — cointegrating relationships imposed
from economic theory — and short-run Polynomial-Adjustment-Cost (PAC)
error-correction equations that govern the speed and shape of adjustment
toward those targets

**Feedback**:
The Introduction does not distinguish cointegration imposed in the model from cointegration supported by the Australian data. The distinction matters for the non-mining value-added price: the model uses the markup over trend unit labour cost as its sole real-wage level anchor, although the paper reports that this relation is not cointegrated in the historical data. The inflation responses are therefore conditional on that imposed price-side specification.

---

### 53. Business-investment forecasts use a different gap law

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> which partially adjusts toward the non-mining output gap plus the
user-cost term; it is the reference’s target law (`rho_ib_aux_w`)
carried as a member of the block’s belief VAR. The second line, in gap
form ($`x^{g}`$, `X_AU_GNMREF`), replaces the demand-growth gap

**Feedback**:
The backward non-mining business-investment expectation reads the same baseline-relative level market gap as the live target, but its loading is computed from a belief VAR that projects that slot under a demand-growth-gap law. Substituting the live gap aligns the input to the forecast, not the law that governs its projected path.

- Section 6, live law for $\hat h_t$: the reference-adjusted level market gap drives the live equation, whereas the companion used to compute the loadings projects a demand-growth gap. The two laws are therefore not the same, as the later limitations paragraph acknowledges.
- Section 6, expectation equation: applying the minted loading to the level gap does not establish that the expectation forecasts changes in the live target under a perceived law for that level gap.
- Overview and belief-layer discussion: the claim that the companion follows the live equation holds for the choice of input, not for the assumed dynamics. Scaling the gap by the inverse of the sector’s value-added share and measuring it against its no-shock path does not change the companion’s transition law.

Make this distinction explicit where the live substitution is introduced and qualify the regime comparison accordingly: the reported responses do not isolate the effect of the mismatch in R0 and HY, or the effect of adopting model-consistent expectations under otherwise matched target dynamics.

---

### 54. Backward forecasts do not follow the live policy rule

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> In R0 the PAC hosts’ expectations of the rate
come from the insulated belief VAR, with its own perceived law, whose
rate state moves with the rule’s residual (disclosure 8); the ten-year
yield and the exchange rate’s present value read the live policy-rate
gap instead, so they follow the path the rule actually takes

**Feedback**:
Registering the same policy surprise or using the current realised policy-rate gap does not make a backward forecast follow the future path of the live rule.

- Expectations of the rule (Section 10.2): It is incorrect to say that the R0 ten-year yield and exchange-rate present value ‘follow the path the rule actually takes’. Both use the current realised rate gap as it evolves, but project future rates under perceived laws, not under the live rule’s feedback on future inflation and unemployment. Realised price inputs can still affect those forecasts indirectly. HY and MCE, by contrast, use the model-consistent future policy path for these financial objects.
- Monetary Policy Transmission (Section 11.3): The one-quarter $+25$ basis point quarterly innovation ($+100$ basis points annualised) is fired in both the live rule and the belief VAR, so both register the same surprise. It is incorrect to say that agents’ beliefs therefore ‘see the same rate path’: the perceived and live rules differ in persistence, feedback weights and timing. This matters for PAC expectations in both R0 and HY.

Revise the two passages to distinguish the shared innovation and the current realised input from the subsequent projections under the perceived and live laws.

---

### 55. Non-mining demand gaps are not clearly distinguished

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> value added. The non-mining market gap $`\hat{y}^{\mathrm{nm}}_t`$
(`AU_YHAT_NM_DEM`), the weighted distance of market value added from its
own potential, is the demand-pressure measure that the employment, price
and investment hosts read.

**Feedback**:
The paper does not consistently distinguish the live demand-growth filter `AU_YHAT_NM`, the share-weighted level gap `AU_YHAT_NM_DEM` and the perceived state $b^{\mathrm{nm}}_t$. These objects enter different channels, so the distinction matters for tracing how a persistent demand shift feeds into the price target and propagates through the investment companion.

- Overview and Section 8: The overview uses $\hat{y}^{\mathrm{nm}}_t$ for the share-weighted level gap and presents it as the demand-pressure measure read by all three hosts. This is misleading for prices: the direct demand leg reads the weighted level gap, but the value-added price target’s belief component reads the growth-based gap directly. The hours target removes the sector weight from the level gap.
- Sections 6 and 3: Section 6 reuses $\hat{y}^{\mathrm{nm}}_t$ for the demand-growth filter without specifying its transition law. The live investment target uses that filter on the baseline but uses the unweighted level gap for deviations from it. Section 3 gives the law for $b^{\mathrm{nm}}_t$ but does not establish how that perceived state relates to `AU_YHAT_NM`.

Use distinct notation for the three objects, state the transition law for `AU_YHAT_NM` alongside the definitions of the level gap and perceived state, and clarify how the perceived state relates to the live filter. Identify which object enters each price, investment and hours channel, with its scaling and, for the live investment target, the distinction between the baseline and deviations from it.

---

### 56. Commodity shock: peaks versus settled responses

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> After a permanent 10 per cent rise in commodity prices the real exchange
rate appreciates 2.25 per cent in the first quarter in R0 (2.28 in MCE,
2.29 in HY), an impact elasticity of about 0.22. Most of the impact is
the first part of the equilibrium rate, which moves at once; the slower
part then adds nearly as much again over the following years, and the
real rate settles about 4.0 per cent stronger.

**Feedback**:
The headline results for the permanent commodity-price shock do not distinguish simulated peaks or end-of-window readings from settled long-run responses.

- Real exchange rate: The 4.0 per cent appreciation is described as settled, but Table 11 appears to report extrema. R0 reaches its extremum at Q200, the reporting boundary, while MCE and HY reach theirs earlier. Those readings do not establish whether the simulated rates remain near 4.0 per cent late in the projection. The two commodity-trend loadings imply a direct equilibrium appreciation of roughly 4 per cent with other channels held fixed, but that calculation excludes the exchange-rate gap and the relative-supply term, through which mining capacity can affect the total response.
- GDP: The reported 0.46 per cent increase in R0 is the Q200 reading, whereas 0.49 per cent in MCE and 0.53 per cent in HY are peaks within the forward regimes’ reporting window. These figures should not all be labelled as converged long-run effects.

Distinguish the direct equilibrium calculation from the simulated total appreciation. For each regime, state when the simulated extremum occurs and clarify whether the rate remains near 4.0 per cent late in the projection. Label the accompanying GDP figures as a Q200 reading or a within-window peak, as appropriate.

---

### 57. The MCE hours equation is not growth-neutral at a zero target gap

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> carry it (consumption’s also nets the weight of its wage-bill growth
leg); the hours host carries none, because its trend moves with
non-market employment (disclosure 100); and in the price host the same
condition sets the coefficient of the target-path inflation term

**Feedback**:
Omitting the growth-neutrality correction avoids treating cyclical non-market hiring as trend growth, but it leaves the MCE hours equation short of the paper’s zero-gap growth-neutrality condition.

- Expectations section (Section 3.3): With the cyclical terms inactive and hours and their target both growing at a constant rate $g$, the momentum lags and forward expectation contribute about $1.371g$. Hours can therefore grow at the target rate only with a log-level gap of about $1.24$ times the quarterly growth rate. The paper does not establish how much the omission, as distinct from the move to model-consistent expectations, contributes to the larger MCE unemployment responses.
- Labour market section: Subtracting the no-shock path removes a common level offset, but does not restore neutrality to a change in trend growth.

Quantify the zero-gap growth discrepancy and the implied level offset where the omission is explained, and clarify how much of the larger MCE unemployment responses can be attributed to that choice rather than to model-consistent expectations.

---

### 58. Conflicting evidence on the mining adjustment speed

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs rework
**Status**: [Pending]

**Quote**:
> For mining the unconstrained fit drives the flow speed to zero
($`0.000`$, standard error $`0.002`$, $`t = -17.3`$ against the
calibrated $`0.03`$), and at so slow a speed the long-run responses are
still moving after fifty years. A likelihood profile in the block’s own
frame, with the commodity-price and capital-stock legs kept, includes
$`0.03`$ in its 95 per cent set with or without a deterministic trend in
the target gap (disclosure 90).

**Feedback**:
The evidence on the calibrated mining flow adjustment speed of 0.03 is mixed. The native fit puts the speed at $0.000$ (standard error $0.002$) and strongly rejects 0.03 in a Wald comparison ($t=-17.3$), yet the reported 95 per cent likelihood set includes 0.03 even without a deterministic trend in the target gap. Without reconciling these diagnostics, it is difficult to judge how much weight to give either result: the Wald rejection alone does not establish that the Australian data dispute 0.03, and profile inclusion does not establish broad empirical support for the speed that shapes the commodity response.

- Business Investment, ‘Provenance and the anchor tests’: both results are reported, and the profile retains the commodity-price and capital-stock terms, but it is unclear whether the no-trend profile and the native fit use the same sample, which coefficients are held fixed or re-fitted, whether the PAC expectations are re-minted, and how the speed is constrained and inference handled at or near the zero-speed boundary. The separately disclosed standing flow gap also affects the baseline investment share; it is not just a reporting offset.
- ‘Four contributions’ and the conclusion’s discussion of adjustment speeds: both summaries report that 0.03 is in the profile set and that the unconstrained fit runs to zero, but omit the strong native rejection. At the near-zero native speed the long-run responses are still moving after fifty years. That is a reason to retain the calibration, not evidence that the data favour 0.03.

Set out the two diagnostics side by side, clarify where their methods differ and how those differences bear on their interpretation, and revise both summaries to reflect the mixed evidence and distinguish it from the convergence rationale for retaining 0.03.

---

### 59. Headline table: extremum metric undermines the commodity comparisons

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Extremum of each response (the shocked path minus the no-shock
path); the forward regimes’ extremum is taken over quarters 1–160, R0’s
over the whole horizon. In R0 the GDP level after the permanent
commodity-price shock is still at its extremum at the
two-hundred-quarter horizon.

**Feedback**:
The headline commodity-shock comparison appears to put AUSPAC’s consumption peaks after 20–30 years beside a five-year benchmark. The reported fourfold difference therefore does not establish a larger response at a common horizon. For GDP, R0’s 0.46 per cent is the quarter-200 response, while the forward entries are extrema over quarters 1–160. The claim of a larger long-run GDP gain depends on whether the R0 response has settled and whether the comparator figures measure the same long-run object.

---

### 60. The CES intercept does not normalise the input ratio

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The level constant
$`\gamma_\ell`$ (`au_ces_gamma_l` $`= -2.4698`$ at this vintage) is a
normalisation: it sets capital equal to effective labour, in the CES
units, at a base quarter chosen as the quarter closest to potential, and
it is re-derived from the data at every vintage.

**Feedback**:
The supply section incorrectly attributes the equality of capital and effective labour in the base quarter to $\gamma_\ell$. In both the displayed aggregate CES and compiled equation B307, `au_ces_gamma_l` sits outside the CES bracket: it shifts log potential output without changing the input ratio $K_t/e^{\ell_t}$.

Clarify whether and where the inputs are rescaled to make that ratio one in the base quarter. Any such rescaling must be built into the data or applied elsewhere before the inputs enter B307. Distinguish this from the role of the output intercept: without input normalisation, $\alpha=0.35$ is the CES distribution parameter, not necessarily the base-quarter output elasticity of capital. This distinction matters for interpreting both the technology and the capital-demand elasticity derived using that share.

---

### 61. FEER weights the mining-output trend, not built capacity

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The last term reads a step in mining
capacity at a weight of $`\omega_{qm}`$ (`au_feer_qm` $`= 0.186`$), not
one for one, because mining capacity is not the whole economy’s supply;
the weight is calibrated as the value at which long-run net foreign
assets do not move after such a step, and the term is zero on every
standard shock (disclosure 85).

**Feedback**:
The paper describes the FEER’s $0.186$ weight as applying to mining capacity, but the equations apply it to `AU_QM_TREND`, the exogenous mining-output trend, not to `AU_QNM_CYC`, the capacity built through mining investment. This distinction matters for interpreting the commodity-price response.

- Section 9.4 and the overview: the description of the weighted state as mining capacity is incorrect. A commodity-price rise raises mining capacity and potential output, and the capacity build-out can affect exports, but it does not enter the FEER directly.
- B289: with the adjustment switched on and the reference paths held fixed, a higher exogenous mining-output trend enters the trade leg with an appreciating sign, opposite to a rise in effective labour supply.
- B452: when both `au_wdn_on` and `au_feer_qm_on` are on, the $0.186$ weight likewise applies to `AU_QM_TREND`, not to `AU_QNM_CYC`, which is built from lagged mining investment.
- Commodity-price results: the reported long-run appreciation of about 4 per cent is close to the effect of the two commodity-trend terms alone. The current wording invites readers to expect the investment-driven capacity expansion to offset part of that appreciation and leaves them unsure how large the offset is at the reported horizon. The equations show no direct offset through this term.

Please name the weighted state and explain its sign in the FEER discussion, and revise the overview and the interpretation of the 4 per cent response so neither implies a direct offset from investment-built mining capacity.

---

### 62. Belief-state inputs and partnered monetary shocks

**Importance**: Suggestion
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The core appears in the joint model a second time, as prefixed states
`AU_BS_*` that obey exactly the laws above (generated into
`auspac/blocks/belief_state_eqns.inc`). These states carry the data
histories of the gaps they stand for. In projection no live activity,
rate or unemployment gap enters them: they are driven by their own
innovations and by the three realised series in the inflation row.

**Feedback**:
The published R0 monetary experiment combines a live policy innovation with a direct innovation in the shadow belief system. Its responses therefore include both the reaction to the realised rate path and propagation through the assigned belief innovation. The extract does not separately quantify those effects, and the wedge that matches expected to realised inflation on history does not independently validate the resulting expectations revision.

---

### 63. The backward market-gap input retains a baseline term

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B38) `pe_ibhat = h_pac_binv_component2_constant+diff(AU_IB_NM_O(-1))*h_pac_binv_component2_var_AUX_DIFF_10_lag_1+h_pac_binv_component2_var_AU_RKB_GAP_lag_1*(AU_RKB_GAP(-1)-au_ibr_on*X_AU_RKBREF)+h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*(AU_IB_NM_HAT(-1)-au_ibr_on*X_AU_IBHREF)+h_pac_binv_component2_var_AU_YHAT_NM_lag_1*(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))

**Feedback**:
The paper gives two different descriptions of the market-gap input to the backward expectations. Subtracting the no-shock difference between the level and demand-growth gaps is not the same as subtracting the no-shock level gap itself: the first leaves the baseline demand-growth gap in the input. The two readings coincide only if that baseline gap is zero, so the distinction matters when reconstructing expectations in levels.

- **Non-mining business investment (B38, B44 and `eq:dd_investment_pvh`):** B38 applies the expectation loading to `AU_YHAT_NM(-1) + au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm - AU_YHAT_NM(-1) - X_AU_GNMREF)`. B44 adds the same switched adjustment to the demand-growth gap in the target’s belief law, leaving that law unchanged on the no-shock path. With the switch on, B38 therefore reads the unweighted level gap’s deviation from baseline **plus** the baseline demand-growth gap. The latter cancels in shocked-minus-baseline comparisons of the input, but remains when the expectation is evaluated in levels.
- **Section 3:** The description of the input as the level gap less its own no-shock value does not match the substitution in B38. That description is correct for the shocked-minus-baseline difference in the input, not for the input in levels.
- **Market hours (B94):** The hours expectation uses the same substitution, switch and reference series as B38. On the no-shock path the reference subtraction zeros the adjustment, not the full input, which retains the baseline value of `AU_YHAT_NM`. Toggling `au_inv_y_on` alone also changes the gap entering the hours expectation, so it is not an investment-only sensitivity test.

Please confirm which reference the model of record uses and align the descriptions of B38, B44 and B94 with the shared substitution, distinguishing what remains in levels from what cancels in deviations.

---

### 64. The user-cost companion matches only part of the live law

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The belief VAR carries its own perceived
law for the user-cost gap, which R0 and HY use to form the investment
expectation. That companion law follows the realised law in
equation <a href="#eq:dd_investment_uc" data-reference-type="eqref"
data-reference="eq:dd_investment_uc">[eq:dd_investment_uc]</a>: its
persistence is the live law’s own, and it loads the policy-rate gap at
the live law’s reduced form, the rate leg times the cash-rate weight
plus the long-rate weight times the ten-year yield’s own loading on the
policy-rate gap (calibrated, and checked against the built model at
every build), so the user cost is no more rate-sensitive in the belief
than in the realised law.

**Feedback**:
The business-investment companion matches the live user-cost law’s persistence and its direct loading on the current cash-rate gap in R0. Those coefficient matches do not establish that the companion forecasts the full live user-cost path.

- Term-premium shock: The claim that R0 and HY foresee the shock’s slow decay as MCE does is not supported. The companion reads the realised lagged user-cost gap and uses the live law’s persistence, but it has no term-premium state with which to forecast the premium’s continuing effect on the yield, even in R0. Similar investment troughs do not establish that the regimes anticipate the same user-cost path. The stated unit long-run gain on the long-rate component is also incorrect: the gain is one on the funding-rate blend and 0.75 on the ten-year yield alone, holding other inputs fixed.
- User-cost specification and announced-rate example: HY retains the R0 companion, but the live ten-year yield uses a 40-quarter model-consistent average of the cash-rate path. The R0 coefficient check therefore establishes neither an equivalent match in HY nor a bound on the user cost’s response to a policy shock. The announced-rate example shows anticipation through the live financial block, not that the companion itself forecasts that movement.

Limit the matching claim to the documented R0 coefficients, distinguish the companion’s propagation of the lagged user-cost gap from the live yield’s response in each example, and correct the yield-only gain in the term-premium discussion.

---

### 65. Solution appendix: which residuals carry forward?

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Every
equation’s residual is inverted on history, so the model reproduces the
data exactly to the launch quarter, 2026:Q2, and the projection starts
in 2026:Q3. The residuals are carried forward as add-factors re-based at
the launch (as in ECB-MC’s operational mode), exogenous trend drivers
(population, labour supply, efficiency and world demand) extrapolate at
their measured drifts, and each quarter is solved as a system of
nonlinear equations given the past.

**Feedback**:
The R0 solution appendix overstates which historical residuals carry forward into the forecast. The deflator, unemployment and capital-stock sections explicitly set some historical equation residuals to zero in projection. The deflator section separately retains launch price add-factors for nominal valuation; these are not the residuals used to fit the deflator equations on history.

---

### 66. Mining coefficients below the adoption threshold

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The momentum lag, the commodity-price
leg and the stock gap are estimated with the speed held, and none is
significant on that condition ($`t = 0.90`$, $`1.49`$ and $`0.75`$). The
mining speed is therefore a calibration, disclosed as one. The reading
is that the class speeds are a modelling choice the Australian data
dispute for mining and do not identify for non-mining investment.

**Feedback**:
The mining-investment host uses three Australian estimates from a fit conditional on the calibrated flow adjustment speed: the momentum lag ($t=0.90$), the short-run commodity-price coefficient ($t=1.49$) and the capital-stock adjustment loading ($t=0.75$). All three fall below the stated adoption threshold of $|t|\geq 1.96$.

- Mining-investment provenance: the text reports the weak individual significance of all three coefficients, and the table appears to classify them as conditional estimates. The text explains why the flow adjustment speed is calibrated, but not why the other three point estimates are used.
- Introduction, second PAC contribution and model overview: each states the threshold without qualifying it for these coefficients. The Introduction and the PAC contribution also say that the feature reference’s value is carried when the threshold is not met.

Clarify what selection rule or exception permits these three conditional estimates to be used, and refer to that explanation where the adoption rule is summarised.

---

### 67. Stock-gap calibration and its effect on investment

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The loading $`\kappa_q`$ (`au_binv_k`) is *calibrated*. The
data’s point estimate is 0.36 with a standard error of 0.46
(right-signed but not identified), and at that value two of the
forward-regime walls fail; the walls admit a window of about 0.71 to
0.83, and 0.75 is the value inside it with the larger smallest wall
margin, within one standard error of the data’s point (disclosure 83).

**Feedback**:
The business-investment target’s stock-gap loading, \(\kappa_q\), is weakly identified: the Australian estimate is 0.36 (standard error 0.46), while the model uses 0.75, selected using the forward-regime solution checks. Those checks show that the calibrated specification meets the selection criteria; they do not independently validate its convergence or neutrality.

- Term-premium response: The stock term transmits changes in the user cost to investment, but the reported results do not isolate how much of the large response comes through the stock gap rather than through the direct user-cost effect on the investment target. Not tuning to the comparator responses does not establish that the reported peak is robust to the choice of 0.75 within the admissible range of 0.71–0.83.
- Forward-regime checks: The extract says that two checks fail at the Australian point estimate of 0.36 but does not name them, so it is unclear which reported neutrality passes depend on the calibration.

Identify the two checks that fail at 0.36 and distinguish the passes used to select the loading from independent evidence. Show how sensitive the term-premium response is across the admissible range, distinguishing the stock-gap contribution from the direct user-cost effect on the target.

---

### 68. The hours companion does not match the live target dynamics

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The companions therefore follow the live laws where the
live law is a member of the companion. The business-investment
companion’s user-cost law loads the policy-rate gap and carries the live
law’s own persistence; the hours companion’s hat law is forced through
an estimated Okun map on the unemployment gap, with the bridge from
percentage points to a fraction written out; the dwelling companion’s
hat law reads expected rather than realised inflation, as the live hat
does; and the consumption host’s inflation and income expectations read
the expected inflation and income present value the live target reads
(disclosures 71, 102 and 107).

**Feedback**:
The market-hours companion matches the scale of the live market-gap driver, not its dynamics. The live and belief targets have the same components and weights, but their cyclical components follow different laws:

- The live hours target responds one for one to the current market output gap, measured as the non-mining demand gap divided by the sector’s value-added weight.
- The belief companion used to compute the R0 and HY loadings partially adjusts to a lagged unemployment gap mapped through an estimated Okun relationship, with the conversion from percentage points to a fraction.

Distinguish these two laws explicitly: applying the minted loadings to the rescaled live market gap does not change the companion dynamics used to compute them. Qualify the interpretation of the larger, earlier MCE unemployment response accordingly: the R0–MCE comparison does not on its own isolate the effect of switching to model-consistent expectations while holding fixed the target dynamics used in the forecasts.

---

### 69. Unclear scope of Table 22

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The coefficient policy is unchanged from the *ll* form: theory targets
are imposed, speeds and short-run dynamics are estimated, and a
parameter is calibrated only where the data cannot identify it. In the
*dd* model each speed or short-run coefficient was re-estimated on the
model’s own history conditional on the imposed legs of its equation, and
adopted only where its $`t`$-statistic is at least 1.96; otherwise the
ported value is held.
Table <a href="#tab:h:r89" data-reference-type="ref"
data-reference="tab:h:r89">22</a> lists every such decision, read from
the block reports.

**Feedback**:
The declaration states a model-wide rule for re-estimating and adopting speeds and short-run coefficients and says that Table 22 lists ‘every such decision’. The table appears to cover a narrower set of rulings ‘under R89’, as its caption indicates. This leaves it unclear whether the table records those rulings or explains how the current model’s short-run coefficients were selected.

- Mining investment and house prices: Table 22 does not appear to account for the estimated house-price persistence or for the mining investment lag, commodity-price leg and stock-gap loading. The investment block reports the three mining coefficients as estimated conditional on the calibrated speed despite $|t|<1.96$, so it is unclear how they are treated under the stated adoption rule.
- Non-mining business investment: The table also appears to omit the demand coefficient, which the block carries at its full-sample estimate of 0.7762 ($t=2.20$) but classifies as calibrated.

State exactly which decisions Table 22 covers and clarify how the omitted estimates and calibrations are treated under the stated rule.

---

### 70. Seasonal treatment of quarterly CPI inputs is unclear

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Where only Original (unadjusted)
data are published — for example, the consumer price index components
(ABS 6401), export price indices (ABS 6457), residential property prices
(ABS 6416), capital stocks (ABS 5204) and balance-of-payments stocks
(ABS 5302) — we use Original data and adopt the appropriate estimation
strategy (year-ended growth forms, Hodrick–Prescott filtering, or level
cointegration) to limit the influence of residual seasonality.

**Feedback**:
The sourcing policy does not establish how seasonality is handled when Original (unadjusted) price series feed equations that use one-quarter inflation. Year-ended growth can cancel a fixed seasonal pattern, but that does not address the quarterly changes used here. Neither level cointegration nor Hodrick–Prescott filtering establishes that the changes used in estimation or at forecast launch are free of residual seasonality.

- Headline CPI: It is unclear whether the quarterly histories used by the policy rule, adaptive inflation anchor and wage indexation are seasonally adjusted. If those histories retain seasonal variation, it could affect the fitted coefficients and the inflation input at launch. The wage equation separately identifies its indexation regressor as ABS headline CPI, so the wage estimate is implicated only if that regressor itself retains material seasonality.
- CPI components: The data inventory appears to list Original ABS 6401 food, automotive fuel, electricity and gas indices and quarter-to-quarter log differencing, but no further seasonal adjustment. It is unclear whether seasonal effects are removed or modelled before fitting the quarterly food and energy equations, forming their launch residuals or aggregating the components. If seasonal variation remains, it could affect the fitted dynamics, the component equations’ residuals and the launch state, and could feed through headline CPI to the policy rule, inflation anchor and wage indexation.

Please state how the headline and component histories are treated for seasonality in estimation, aggregation and at launch, and identify where, if anywhere, unadjusted quarter-to-quarter seasonal variation remains.

---

### 71. Unclear grounds for refusing estimates

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Three further significant estimates were *refused*
because, adopted, they broke a correctness wall of the exact long-run
tier: a much slower mining-investment error-correction speed and a much
slower non-resource-export speed each left a capital or external stock
outside its long-run tolerance at the 200-quarter horizon, and the
capital-gap feedback on business investment was estimated with the wrong
sign.

**Feedback**:
The declaration groups refusals based on different evidence under the claim that three significant estimates failed a long-run check.

- Mining-investment speed: the current unrestricted estimate of 0.000 (s.e. 0.002) is not significant against zero. Its large $t$-statistic rejects the calibrated value of 0.03, not zero, while a separate likelihood profile includes 0.03 in its 95 per cent set. The reported $t$-statistic therefore does not establish that the estimate cleared the adoption threshold before failing the long-run check.
- Direct business-investment capital-gap term: the stated reason for refusing the estimate is its wrong sign, not a documented breach of the 200-quarter tolerance.

Clarify which fit and null support calling the refused mining speed ‘significant’. If the declaration refers to an earlier fit, report its estimate and null so readers can tell whether it cleared the adoption threshold before failing the long-run check. Distinguish the wrong-sign refusal from refusals based on the 200-quarter check.

---

### 72. Exchange-rate attributions are not established by the reported responses

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Dwelling investment rises slightly, $`0.11`$ per cent, where the class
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
which the higher policy rate widens.

**Feedback**:
The reported nominal policy-rate and year-ended CPI responses do not establish how the discounted expected real interest-rate spread moves. That depends on the quarterly paths of nominal rates and expected inflation and on their timing, not on their extrema.

- Cost-push shock: The higher nominal policy rate contributes towards appreciation, all else equal, but the reported rate increase and year-ended CPI rise do not establish even the sign of the discounted spread, let alone how much the policy-rate increase accounts for the 0.3 to 0.6 per cent appreciation when the comparator models show a depreciation. This is particularly unclear in HY and MCE, where the exchange-rate recursion subtracts next quarter’s model-consistent inflation. The attribution may be more plausible in R0, where expected inflation is formed differently, but the reported extrema do not establish it there either.
- Term-premium shock: The absence of a direct long-yield term does not establish that policy easing is the only source of the 0.11 to 0.15 per cent depreciation. The shock can also alter the inflation outlook that enters the expected real-rate spread.

Qualify both attributions to distinguish the direction of the nominal policy-rate contribution, all else equal, from what the reported responses establish about the spread and the resulting exchange-rate movement.

---

### 73. Forward growth neutrality: which target is differenced?

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Under a permanent rise $`g`$ in target growth,
(<a href="#eq:pac_mce_rec" data-reference-type="eqref"
data-reference="eq:pac_mce_rec">[eq:pac_mce_rec]</a>) settles at
$`\mathrm{pac}^{y} = b_0 g/[1-\beta_{pac}(1-b_0)]`$, so a host with
momentum lags $`a_k`$ passes through
$`\sum_k a_k + b_0/[1-\beta_{pac}(1-b_0)]`$ of $`g`$. Homogeneity
therefore requires a correction on the lagged trend growth of

**Feedback**:
The appendix’s growth-neutrality calculation requires the recursion to difference the full target, as in Section 3, but the appendix’s recursion displays $\Delta\hat{y}^{*}_t$. If the hat denotes a stationary gap, that input does not change when only trend growth rises, and the recursion contributes none of the growth the derivation subtracts. The issue is which target the appendix’s recursion represents, not the calculation for the full target.

---

### 74. Comparable horizons and shock normalisations

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> *Note:* Extremum of each response (the shocked path minus the no-shock
path); the forward regimes’ extremum is taken over quarters 1–160, R0’s
over the whole horizon. In R0 the GDP level after the permanent
commodity-price shock is still at its extremum at the
two-hundred-quarter horizon.

**Feedback**:
Some headline comparisons appear to mix horizons or different points on the response path. The forward commodity GDP figures are extrema, not demonstrated long-run levels; the consumption peak is compared with a five-year figure; and the fiscal investment comparison can pair AUSPAC’s later decline with peers’ early rise. The monetary comparison also needs to distinguish a one-quarter innovation from a rate path constrained to last one quarter. These distinctions affect the interpretation of the class-band comparisons.

---

### 75. Inherited belief laws are not validated on current inputs

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The core is
generated from the reference’s compiled object by
`auspac/aux/make_belief_core.py` into
`auspac/blocks/belief_core_eqns.inc`, so its coefficients are the
reference’s, transcribed rather than retyped.

**Feedback**:
Reproducing the archived belief loadings on their original companions verifies that the port is faithful. It does not establish how well the inherited laws forecast on the model of record’s inputs, or how sensitive the backward-regime responses are to retaining those coefficients.

- Belief-core specification: the difference-form model drops a regressor from the core’s inflation equation without re-estimating the remaining coefficients, and several of the original estimates were largely driven by the prior. The uncertainty concerns the robustness of the expectation and financial-market channels in the current model, not whether the archived model is run.
- Inputs to the forecasts: the fit of the inherited laws to redefined inputs is unclear, particularly where a forecast loading is applied to the new demand-residual market gap. The port check does not show whether those input changes materially affect the forecasts.

Distinguish the port check from evidence on predictive fit and robustness in the current model. Clarify what is known about whether the redefined inputs materially affect forecasts and how sensitive the backward-regime responses are to retaining the inherited coefficients.

---

### 76. Belief insulation and lagged policy feedback

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The two financial present values
read the realised policy-rate gap of the current quarter, which closes
the loop again through one term; because the rule itself reads lagged
gaps, the rate is predetermined within the quarter, the belief VAR is
unchanged and still insulated, and the model with this term solves in
all three regimes.

**Feedback**:
The lagged policy rule prevents contemporaneous feedback into the cash rate, but it does not establish the stability of the feedback restored by the live-rate input. The rate can still move the exchange rate and trade, changing the inflation and unemployment gaps that feed into later policy decisions. The reported reversion on tested paths is separate evidence about that feedback; it does not follow from the timing of the rule or from a successful finite-horizon solve.

---

### 77. Treatment of investment income on the external stock

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The foreign owners’ share of mining income
is paid out of the commodity export receipts, from the mining surplus
net of company tax, royalties and depreciation, and net foreign assets
accumulate the nominal trade balance net of that income paid abroad

**Feedback**:
The external-account summaries do not make clear whether net interest and other investment income on outstanding foreign assets and liabilities enter net foreign asset (NFA) accumulation separately from payments to foreign mining owners.

- In the overview, the transmission discussion names only the nominal trade balance and the mining payment, and the comparison with the feature reference mentions accumulation of the nominal trade balance. If other stock-related income is held on its reference path, omitted from shock dynamics, or does not respond to shocks, that restriction qualifies the claim that a permanent commodity windfall does not run down the external position.
- In the trade section’s comparison with the feature reference, the summary lists the trade balance, dilution and foreign mining income, but does not say whether a change in outstanding external assets and liabilities feeds back into non-mining investment income. If that feedback is absent, the reported NFA convergence is conditional on that closure.
- In the solution and diagnostics appendix, the identity check verifies the model’s accounting, including dilution and exchange-rate revaluation. If net interest and other investment income on the existing stock are omitted, the check does not establish that the model captures the external-income channel of interest-rate shocks.

Clarify which income flows enter NFA accumulation beyond the mining payouts, distinguishing whether income changes as the outstanding stocks change from whether the returns on those stocks respond to shocks.

---

### 78. US rule: imposed Taylor weight strongly rejected; output weight's conditioning unclear

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> with $`\beta_{us}`$ = `au_beta_i_us` $`=0.2108`$ estimated in the rule’s
own form on the federal funds rate (126 quarters from 1995Q1, Newey–West
$`t=6.78`$) and $`\alpha_{us}`$ = `au_alpha_i_us` $`=1.5`$ imposed at
the Taylor principle; the regression’s inflation weight ($`-0.085`$,
$`t=-0.78`$) supports neither that value nor the reference’s 0.5

**Feedback**:
The US policy-rule regression strongly rejects the numerical inflation weights under discussion: the reported estimate and $t$-statistic imply approximate statistics of $-14.5$ against the imposed 1.5 and $-5.4$ against the reference’s 0.5. It is also unclear whether the carried output-gap coefficient of 0.2108 was estimated conditional on 1.5 or jointly with the unrestricted inflation coefficient. If it came from the unrestricted fit, its reported significance does not establish the output-gap coefficient under the imposed rule, which feeds into the exchange-rate present value.

---

### 79. Option-1 PAC restrictions and rate transmission

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Under a 100
basis-point policy tightening in its VAR regime the reference’s output
gap troughs at $`-0.58`$ per cent at Q9
(`auspac/ported/CURRENT_IRF_PINS.txt`). The muted rate channel is a
direct consequence of the rejection: the forward-looking investment
first-order condition that would sharpen it is not identified on AU data
and is therefore not imposed.

**Feedback**:
The Option-1 account conflates rejection of the PAC restriction in the Australian fit with omission of that restriction from the archived simulation. The estimation results explain why the calibration was imported, but they do not establish that this choice muted the investment rate channel.

- **Archived specification:** The account says the simulation retained the structural present-value loadings of $+1$ on value-added growth and $-\sigma_{nm}$ on user cost, then attributes muted transmission to not imposing the first-order condition that defines those loadings. Rejecting the restriction in estimation is compatible with retaining it in a calibrated simulation; the simulated response therefore cannot be explained by its omission. If the final sentence refers to a different restriction, specify which one.
- **Transmission evidence:** After a 100 basis-point tightening in the archived VAR regime, the output gap troughs at $-0.58$ per cent at Q9 (`auspac/ported/CURRENT_IRF_PINS.txt`). This is an aggregate response, and the paper’s GDP benchmarks are not a like-for-like test of the investment mechanism. The trough neither shows that the investment rate channel was weak nor isolates the effect of the PAC restriction on that channel.

Distinguish what the Australian fit rejected from what the archived simulation imposed. If you retain the claim of muted transmission, state the counterfactual against which the channel is judged weak and show how the comparison isolates the effect of the investment restriction.

---

### 80. The rent adjustment is not an expenditure identity

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Total consumption including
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

**Feedback**:
The household section incorrectly describes the equation for total consumption growth (`AU_DLN_C`, B12) as an accounting identity. It is a gap-based rent adjustment, not an aggregation of rental and non-rental consumption. The distinction matters for how non-rent demand shocks and dwelling-stock shocks enter GDP.

- **Expenditure:** The equation gives non-rent consumption growth unit weight. With rent volume fixed, a first-order aggregation would instead weight non-rent growth by the non-rent expenditure share, \(1-s_{rent}\). At the stated unit pass-through, the equation implies to first order that rent volume grows with non-rent consumption plus the change in the dwelling-services utilisation gap. It does not directly capture rent growth from a larger dwelling stock.
- **Production:** Before add-factors, ownership-of-dwellings value added grows with the lagged dwelling stock plus the change in the utilisation gap. Outside the common balanced-growth path, non-rent consumption and the dwelling stock can respond differently to a shock. Exact GDP adding-up neither restores the omitted rent channel nor tests whether the two measures reconcile: any mismatch is absorbed by residual non-mining market value added and can affect its demand gap.

Describe B12 as a gap-based adjustment rather than an expenditure aggregation identity, and make the implied weights, the different growth drivers and the consequence for residual market value added explicit.

---

### 81. External position: what the reference paths zero out

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> This gap is reported, but the stock does not accumulate
it. In the current account it is replaced, in deviations from a
reference path that is zero on history and on the no-shock path, by the
nominal trade balance, $`tbn_t = 100\,(s^x_t - s^m_t)`$ (`AU_TBN_GDP`):
``` math
\begin{equation}
tb^{e}_t = tb_t + \bigl(tbn_t - tb_t - tbn^{ref}_t\bigr),
\label{eq:dd_trade_tbeff}
\end{equation}
```

**Feedback**:
The external-account equations do not unambiguously specify what is zero on history and on the no-shock path. If it is the bracketed adjustments, the references must equal $tbn_t-tb_t$ and $o^n_t-o_t$, respectively, on those paths. If the references themselves are zero, the nominal measures replace the gap and proxy outright, which would not generally retain the primary-income proxy on history as described.

---

### 82. GENERATED synopsis misdescribes the listed equations

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Equations written by the pilot’s builders, not by a block file: the PAC
hosts’ expectation terms (`pe_*`, each a linear combination of the
belief VAR’s lagged states with the minted `h_pac_*` loadings), the
composite targets and their non-stationary auxiliaries, and the
growth-neutrality corrections.

**Feedback**:
The GENERATED synopsis incorrectly attributes the PAC hosts’ `pe_*` equations, composite targets and growth-neutrality corrections to B447–B471. Those 25 rows instead list derived objects, including financial present values such as the exchange-rate present value (`AU_PV_FRB`), the trading gain (`AU_TGAIN`), external-account auxiliaries and accounting identities. The model overview appears to repeat the same classification, making it unclear where to find the PAC terms in the equation inventory.

Revise the synopsis and the overview to describe B447–B471 accurately, and point readers to the blocks that list the PAC forecasts and to the host equations in which the growth-neutrality corrections are embedded.

---

### 83. NFA still moving at 250 years vs. back in tolerance by quarter 400

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> After several temporary
shocks the stock is still moving at 250 years in R0: $`+0.95`$ per cent
of quarterly GDP after the government-spending shock, $`-2.39`$ after
the inflation-target shock and $`+0.78`$ after the term-premium shock
(disclosure 98).

**Feedback**:
The reported R0 NFA deviations after temporary government-spending and term-premium shocks are difficult to reconcile across sections. The supply section says both are back within the 0.05 tolerance by quarter 400, but the external-position subsection reports deviations of $+0.95$ and $+0.78$ per cent of quarterly GDP at quarter 1,000. It is not clear whether the two accounts use the same model run, shock specifications and units, or whether the paths return within tolerance and subsequently leave it.

---

### 84. Behavioural core: sign of the exchange-rate adjustment

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The gap adjusts partially, at the
estimated persistence of 0.775 a quarter (`au_fr_rho`), toward FR-BDF’s
discounted sum of the expected real interest differential against the
United States; it also reads commodity prices relative to their trend,
and it carries a risk premium whose persistence, 0.46 a quarter
(`au_sp_rho`), is estimated on Australian data and which carries the
exchange-rate shock (disclosures 95 and 104).

**Feedback**:
The overview reverses the sign of the exchange-rate adjustment. With the paper’s domestic-minus-US definition, the gap adjusts towards the negative of the discounted expected real-rate differential. Holding the other drivers fixed, a higher differential lowers the gap, which denotes an appreciation.

---

### 85. Equilibrium rate has different commodity elasticity on history and projection

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The second,
$`pc_t`$ (`AU_PCIB_L`), smooths the change of the commodity trend since
the launch, $`d^{com}_t`$ (`AU_PCDV_L`, zero on history), at
`au_pcib_rho` $`= 0.944`$, a three-year half-life, with loading
`au_pcib_theta` $`= 0.1856`$.

**Feedback**:
The historical equilibrium removes the commodity trend with a loading of 0.214, whereas the projected long-run loading is about 0.40. If the reported levels regression identifies a cointegrating elasticity near 0.40 for the same commodity trend, the historical exchange-rate gap would retain a non-stationary component. The numerical agreement with that regression does not establish that the historical gap is stationary or that the estimated adjustment and risk-premium dynamics are robust to the historical decomposition.

---

### 86. Ambiguous reference in the exchange-rate present value

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the discounted sum of FR-BDF’s real interest-rate differential, where
$`\hat{\imath}^{us}`$ and $`\hat{\pi}^{us}`$ are the US rate and
inflation gaps and the reference flow $`\bar{f}_t`$ makes the sum zero
on history and on the no-shock path, so that the recursion is in gap
form (in R0 the same reference is subtracted from the belief sum
instead).

**Feedback**:
The exchange-rate present value is centred at different stages across regimes: HY and MCE subtract a quarterly reference flow inside the recursion, whereas R0 subtracts an offset after forming the belief sum. Calling this the ‘same reference’ in Section 3 is ambiguous: subtracting the current quarterly flow once would not generally centre the R0 sum.

- Section 3: Is the R0 offset the discounted value of the HY reference-flow path or R0’s own no-shock belief present value? The two need not coincide.
- Section 9.4: The forward recursion identifies $r^{ref}_t$ (`X_AU_FRBREF`) as the flow that centres the sum on history and on the regime’s own no-shock path, and gives the flat-flow terminal value by dividing the terminal flow by $1-0.92$. This does not specify the offset subtracted from the completed R0 sum.

Define the reference in each regime and state whether R0 subtracts its own no-shock belief present value or an offset derived from the forward reference-flow path. If it is the latter, specify the transformation.

---

### 87. PAC estimation samples are not distinguished by fit

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The model is estimated block by block on the 2026Q2 data vintage. The
PAC hosts’ nonlinear least-squares fits use 1996:Q2–2026:Q2 (121
quarterly observations after the lags the expectation terms need), with
their targets and belief companions estimated from 1995:Q1. The OLS and
SUR blocks (fiscal, imports, the policy rule, the financial block and
the supply side) use samples ending in 2026:Q2 and beginning in 1995:Q1
(124 to 126 observations); the price block’s deflator laws are estimated
by OLS with Newey–West standard errors on 1994:Q1–2026:Q2 (130
observations).

**Feedback**:
The 1996Q2–2026Q2 window of 121 observations describes the full-sample native PAC fits, not all the fits used to select or check the coefficients carried in the model. The appendix’s account of pandemic treatment therefore needs to distinguish individual fits, not just blocks.

- Consumption: both the speed profile and the host-frame regressions exclude 2020–21. The reported host-frame count of 115 observations does not follow from dropping eight quarters from the stated 121-observation sample.
- Dwelling investment: the profile used to fit the carried speed and momentum lag excludes 2020–21, as does the accelerator check.
- Value-added price: the conditional fit used to estimate the carried momentum lag excludes 2020–21.
- Business investment: by contrast, the carried demand coefficient is significant only when 2020–21 is included.

Label the 121-observation window as the full-sample native window, report the effective sample and pandemic treatment for each of these fits, and reconcile the reported 115 observations for the consumption host-frame regressions.

---

### 88. VA price: wage innovation counted twice as written

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> trend productivity (`AU_PIW_GAP`),
``` math
\begin{equation}
  \hat{\pi}^{w}_t = 100\left(\Delta\ln W_t - \Delta\,\mathit{prod}_t\right) - \left(\pi^{ss} + \pi^{dev}_t\right) + \varepsilon^{w}_t,
  \label{eq:dd_prices_piw}
\end{equation}
```
where $`W`$ is the wage

**Feedback**:
The wage-inflation gap in `eq:dd_prices_piw` adds a residual denoted $\varepsilon^w_t$ after converting wage growth to per cent. The wage equation uses the same symbol for the innovation already included in log wage growth, and the labour section defines the gap without an extra residual. As written, the equations do not distinguish a separate price-block residual in percentage points from a second entry for the wage shock. The distinction matters because the lagged gap feeds the desired-price state even though the contemporaneous unit-labour-cost coefficient is zero.

---

### 89. Binding clamps and identification in the archived consumption fit

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Consumption $`\chi=0.010`$ is at its lower
clamp; the employment $`\chi`$ re-solve finds $`0.3680`$ from the
characteristic polynomial, matching the stored value to three decimal
places.

**Feedback**:
The archived consumption fit’s numerical convergence does not establish empirical identification. The appendix does not make clear which constraints bind or what the fit identifies conditional on them.

- Present-value root: Is the reported $\chi=0.010$ the unconstrained characteristic root, or was it substituted by the lower clamp? If the clamp changes the root, the archived present-value weights are not those implied by the stated root formula. The table appears not to report an independent re-solve for consumption, and reproducing the archived loadings on the archived companions does not establish whether the current consumption build inherits the clamp.
- Iterative OLS: The text counts consumption among the four ‘AU-identified’ blocks that converged in 3–22 iterations, while contrasting them with business investment, which converged onto its clamps. Yet consumption’s momentum lag is reported as a boundary calibration and its present-value coefficient also appears to be clamped. The label leaves unclear which consumption coefficients are identified conditional on those constraints.

Distinguish the unconstrained and carried values of the root and momentum lag, state which clamps bind and clarify whether the current consumption build inherits the root clamp. In the convergence discussion, separate numerical convergence from empirical identification and state which consumption coefficients, if any, the archived fit identifies conditional on the constraints.

---

### 90. Deflator rebasing after launch is unclear

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The data-launched baseline
therefore re-bases the deflator laws: for the non-fuel import,
business-investment, dwelling-investment, the three export and the food
deflators, the launch-quarter error-correction gap is carried by an
add-factor on the law, so each starts with no pull from history.[^6] The
same logic explains why the CPI error correction carries the launch
constant $`\kappa_c`$. The markup target of the VA host is not re-based
at launch.

**Feedback**:
The paper explains how rebasing cancels inherited error-correction gaps at launch, but not whether it changes the benchmark to which the deflators subsequently adjust.

- In ‘The anchors at launch’, the add-factors for non-fuel imports, business and dwelling investment, the three export deflators and food are described only at launch. A fixed add-factor shifts the error-correction benchmark for the projection; a decaying one allows the original benchmark to reassert itself. The distinction matters for projected deflator levels.
- For the business-investment and non-energy import deflators, omitting the fitted trends prevents their extrapolation but does not by itself hold relative prices at their launch trend levels, as stated in disclosure 90. The displayed laws do not show whether the fitted launch values are retained as offsets in the behavioural target gaps. The nominal valuation add-factors do not establish that those targets are rebased.

Clarify how each behavioural launch offset is set and whether it is held fixed or decays after launch. Distinguish these offsets from the nominal valuation add-factors and the omitted fitted trends, and state whether the fitted launch values enter the two target gaps.

---

### 91. Reported NAIRU definition conflicts with the HP-trend effective NAIRU

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The effective NAIRU is an exogenous path plus a persistent deviation,
$`\bar{u}_t = \bar{u}^{x}_t + u^{*,gap}_t`$ with
$`u^{*,gap}_t = \rho_{u^*} u^{*,gap}_{t-1} + \varepsilon^{u^*}_t`$ and
`au_rho_ustar` $`= 0.97`$ ported; a reported NAIRU adds the deviation to
the steady-state value `au_u_star_ss` $`= 4.5`$ per cent .

**Feedback**:
The extract does not specify how the historical HP trend is extended beyond the launch quarter. That projection rule matters for the baseline unemployment gap that feeds wages and the policy rate. The separate reporting series anchored at 4.5 per cent does not establish how the effective NAIRU is projected.

---

### 92. The backward ten-year yield is not reproducible

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> where $`\hat{\imath}^{10}_t`$ is the 10-year yield gap, the weights
$`0.03`$ and $`0.97`$ date the reference’s discounted sum on last
quarter’s states into the current quarter, $`h_{10}`$ collects the
loadings on the current belief states $`b_t`$ and on the two realised
price series of the inflation row, the neutral rate $`\bar{\imath}_t`$
passes through at one and $`tp_t`$ is the term premium.

**Feedback**:
The displayed R0 yield equation does not give enough information to reconstruct its present value from the belief VAR.

- Cash-rate weights: the equation makes the total direct loading of about $0.23$ checkable, but it does not specify the horizon, discounting, normalisation or forecast dates needed to derive the inner loading of $0.2062$ or verify the $0.03/0.97$ split. The 40-quarter average used in HY and MCE is a different construction and does not verify the R0 coefficients.
- Price inputs: the belief inflation equation reads three realised series, but the yield equation displays only the belief vector and does not name the two realised price series it loads directly. Holding the other yield inputs fixed, it is therefore unclear which current price movements enter the yield directly and which affect it only later through belief inflation.

Please give the dated, normalised R0 present-value formula, identifying the two realised price inputs and specifying the forecast dates, horizon and discounting. Show how the formula yields the $0.2062$ loading and the $0.03/0.97$ split.

---

### 93. Sensitivity exhibit omits key calibrations and uses an older model

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> Six coefficients on the transmission path are calibrated rather than
estimated and are carried in a sensitivity exhibit: the price law’s
demand leg ($`0.154`$ on the non-mining demand gap, `au_pq_ygap_sr`),
the capital-gain term in the user cost (`au_rkb_cgk`, whose smoother is
calibrated to ECB-MC’s value; disclosure 10), the rule’s slack weight,
the consumption target’s real-rate term, and two legs of the
exchange-rate gap law that the law in use does not read

**Feedback**:
The exhibit’s reported GDP range covers one-at-a-time changes to four active coefficients in an earlier R0 model, not robustness to calibration choices in the model of record. In particular, it omits policy smoothing, whose alternative value the paper reports materially changes the persistence of the consumption response, and the calibrated PAC speeds. The provenance of `au_rkb_cgk` also differs across sections: Section 6 derives the coefficient on the capital-gain term from user-cost persistence and depreciation; the separately calibrated quantity is the capital-gain smoother.

---

### 94. Inflation effect of the unrebased VA target

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> the launch-quarter error-correction gap is carried by an
add-factor on the law, so each starts with no pull from history.[^6] The
same logic explains why the CPI error correction carries the launch
constant $`\kappa_c`$. The markup target of the VA host is not re-based
at launch.

**Feedback**:
The launch procedure leaves the value-added (VA) price host’s imposed markup target unrebased, but the paper does not establish whether the inherited gap materially affects the near-term no-shock CPI forecast. The host corrects towards the full target, including its belief component, and VA-price inflation feeds through the deflator chain. The specified markup relation is not cointegrated on Australian data, and the host adjusts faster than the native estimate supports. The exception may therefore leave a source of forecast inflation of the kind that rebasing removes from the other deflators, although the price-growth equation’s add-factor may offset it.

Please report the launch-quarter distance to the full VA target and show how much it contributes to near-term inflation in the no-shock forecast after accounting for any offset from the price-growth equation’s launch add-factor.

---

### 95. Import growth benchmarks are not defined

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> m^{*}_t &= c_m + \beta_{m}\, iad_t + \gamma^{ne}_m\, rpm^{ne}_t + \gamma^{e}_m\, rpm^{e}_t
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

**Feedback**:
The import ECM does not specify how $g_m$ and $g^{iad}_t$ are constructed or how they relate on the projection. These details determine whether the demand-growth term enters the fit and whether imports can grow at the target’s rate without a standing target gap or a residual offset.

- Projected balanced growth: If imports and the demand index grow at a common rate $g$ and the residual is zero, the target gap is zero only if $(1-\beta^m_1)(g-g_m/100)=g-g^{iad}_t$. The reported convergence of expenditure growth rates does not establish that this condition holds or show how the demand-growth benchmark is treated after a shock.
- Estimation sample: If $g^{iad}_t$ is realised index growth, the unit-coefficient term $\Delta iad_t-g^{iad}_t$ vanishes throughout the sample. If it is trend growth, the term generally enters the fit.
- Units in B191: B193 constructs `AU_IAD_L` from log levels, so subtracting `AU_G_IAD` directly is correct if it is already in log-fraction units. If it is stored in per cent per quarter, B191 needs a visible `/100` conversion. The equations do not establish which applies, and residual inversion can mask a constant scaling discrepancy on history, so historical fit does not settle the question.

Define both benchmarks and their units in the import section, state how they are set in estimation and on projection (including after a shock), and show whether the demand-growth term vanishes in the fit and on the projected balanced path, and whether the zero-gap condition holds.

---

### 96. Impact timing of the policy-rate gap and cash-rate level

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Both legs read last quarter’s gaps, so the rate does not move in
the impact quarter of a non-rate shock (disclosure 19). The rule carries
no neutral-rate term: $`\bar{\imath}_t`$ does not respond to the
economy.

**Feedback**:
The lagged policy rule governs the policy-rate gap, not the nominal cash-rate level. With the rule innovation unchanged, the gap cannot move on impact, but the level can: B277 adds the effective target deviation and the nominal neutral anchor separately to the gap. The statement in the overview and policy discussion that the rate does not move on impact after a non-rate shock is therefore too broad.

- Inflation-target change: B301 updates the smoothed effective target deviation $\pi^{\mathrm{eff}}_t$ in the quarter the target changes, and B277 adds it directly to the cash-rate level, not through the neutral anchor. The perceived-inflation filter in B298 is separate and is not wired to the neutral rate; the neutral anchor in the yield equations does not explain how the target enters the cash rate. Nor do the two inflation filters establish the timing of the full cash-rate response: B300 measures inflation against the new, unfiltered target in the same quarter, but B263 feeds that gap into the rule only one quarter later. Wages and prices also have terms that read the new target directly. These timing differences matter for the real-rate transition, which the reported LR4 long-run neutrality result does not establish.
- Neutral-anchor shock and mortgage pricing: a shock that moves the nominal neutral anchor can change the cash-rate level on impact even if the policy-rate gap is unchanged. B278 reads the cash-rate level, not the gap, so the distinction also matters for mortgage rates.

Qualify the impact claim so that it applies only to the gap when the rule innovation is unchanged, and use the B277 rate-level identity in the policy and inflation-anchor discussion to distinguish the contemporaneous level terms from the subsequent gap-rule feedback and identify which rate the mortgage equation reads.

---

### 97. Dwelling investment speed depends on a trend omitted from simulation

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> One host’s error-correction speed is estimated in
that way: dwelling investment’s, at 0.15, with a trend in the target gap
of the fit as in FR-BDF 2026, which rejects both the slower speed of a
fit without the trend and the feature reference’s value.

**Feedback**:
The dwelling investment speed of $0.15$ is estimated conditional on a deterministic trend in the target gap that the simulated law omits. The PAC-consistent fit without the trend gives $0.05$. The likelihood ratio of $8.1$ rejects $0.05$ as the speed within the trend-augmented specification; it does not reject the no-trend specification itself. Rebasing the target at launch absorbs the initial level discrepancy but does not account for continuing drift, so the historical fit alone does not establish that the trend-conditional speed applies in projection. State exactly what the likelihood-ratio test rejects and explain why the $0.15$ speed is carried into the rebased law without the trend.

---

### 98. Oil and fuel prices hard-wired to the bulk commodity index

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> (B90) `AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L`\
(B91) `AU_P_FUEL_USD_L = AU_P_FUEL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_fp+res_AU_P_FUEL_USD_L`

**Feedback**:
The headline commodity-price shock is not an export-price-only experiment. The same world commodity index moves the US-dollar oil price one for one and also enters the foreign fuel and manufactures price equations, with a lag for manufactures. Since the energy-import deflator follows the Australian-dollar fuel price, the initial CPI rise reflects a shock with an import-price channel as well as an export-price channel. The reported responses do not establish how much of the initial rise comes from that channel or whether the comparator shocks include it.

---

### 99. Calibrated PAC speeds all lean faster than the Australian data

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> Only the dwelling host’s error-correction speed is estimated on
Australian data in this form; the others are calibrations. Where a block
estimates its host’s speed natively, the native fit printed in the block
report is slower than the carried speed, by a factor of about 1.3 to
2.3

**Feedback**:
The sensitivity of the headline monetary and commodity responses to the faster calibrated PAC speeds remains unclear. The non-mining investment and hours speeds exceed their native point estimates but lie within the reported intervals; the price speed is rejected by its native fit, while the mining diagnostics give conflicting results. Since the speeds also determine the belief loadings and growth-neutrality terms, the direction of these differences does not establish their effect on the responses. In particular, the reported comparisons do not establish whether the monetary CPI response would still fall outside the class band at slower speeds with the PAC terms recomputed.

---

### 100. Perceived and live policy rules differ beyond persistence

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Two rate laws therefore coexist by
design. The perceived cash-rate persistence is $`0.93`$, the
reference’s. The live rule is
$`\hat{\imath}_t = 0.92\,\hat{\imath}_{t-1} + 0.0815\,(\pi_{t-1}-\pi^{tar}_{t-1})

**Feedback**:
The perceived and live cash-rate rules differ materially in more than persistence. Holding unemployment fixed, their long-run nominal-rate gains on their respective inflation gaps are $0.42$ and $1.02$. Holding inflation fixed, their long-run unemployment gains are $-0.69$ and $-0.34$; the perceived rule responds to current unemployment, whereas the live rule responds to lagged unemployment. These deliberate differences affect forecasts that use the shared companion, but the regime comparisons do not isolate their contribution from the effect of imposing model-consistent forecasts. Nor is the perceived rule’s inflation gain a Taylor-principle test of the joint model.

Compare the two rules side by side, making clear which inflation gap each uses and reporting the unemployment timing and conditional long-run gains. In introducing the live rule, qualify the description of it as estimated on Australian data: its persistence is calibrated, its inflation coefficient is chosen to preserve the estimated long-run gain, and its unemployment coefficient is ported.

---

### 101. The supply scale factor omits the NAIRU margin

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> where the reference is the no-shock path of efficiency plus trend labour
supply, so the factor is one on the no-shock path, is untouched by every
other shock and moves these levels one-for-one with a permanent supply
shock.

**Feedback**:
The supply scale factor tracks efficiency and trend hours supply, $e_t+l^s_t$, not effective labour as defined in the supply block: it omits the employment-rate term $\ln(1-\bar{u}^e_t/100)$.

- Expenditure GDP identities: The claim that the factor scales the three demand items one for one after a permanent supply shock is too broad. An isolated permanent NAIRU cut raises effective labour and farm output but does not scale farm investment, farm-held inventories or the residual demand item.
- Capital Stocks: The statement that farm investment grows with effective labour after a supply shock is incorrect. After an isolated NAIRU cut, farm investment remains on its no-shock path even though effective labour rises.

In both passages, state that the factor scales the affected items with efficiency and trend labour supply, not with an isolated change in the NAIRU.

---

### 102. Unemployment rate and gap use the same symbol

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The policy-rate gap follows a partial-adjustment rule on the lagged
inflation gap and the lagged unemployment gap, the MARTIN convention of
leaning against unemployment rather than the output gap :

**Feedback**:
Both displayed equations use $u_{t-1}$, although $u_t$ denotes the unemployment rate in the supply and labour sections and the accompanying prose identifies the regressor as the unemployment gap. The distinction matters when unemployment is at the NAIRU or the NAIRU itself changes.

- Policy rule: $u_{t-1}$ is a notation error; Section 2 writes the same rule with $u^{\mathrm{gap}}_{t-1}$. Read literally, the displayed rule would imply a non-zero policy-rate gap even when unemployment is at the NAIRU and inflation is at target.
- Household transfers: the equation uses the rate symbol, but the prose describes a gap in percentage points divided by 100. The two regressors imply different direct transfer responses to a change in the NAIRU, so the description leaves it unclear which input the model uses.

Reserve $u_t$ for the unemployment rate and use a distinct symbol for the gap. Use $u^{\mathrm{gap}}_{t-1}$ in the policy rule, and clarify which input the transfer equation uses; if it is the gap as stated in the prose, write that term as $\alpha_{tr,u}u^{\mathrm{gap}}_{t-1}/100$.

---

### 103. Mining wage spill-over subtracts trend growth twice

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> & + \kappa_{ms}\Bigl(\Delta\ln I^{B,\mathrm{m}}_t - \frac{g_{km}}{100} - \Delta k^{\mathrm{m}}_t\Bigr) + \varepsilon^{w}_t ,

**Feedback**:
The displayed wage equation subtracts the mining growth drift twice: it subtracts $g_{km}/100$ from investment growth and then subtracts $\Delta k^{\mathrm{m}}_t$, which Section 4 defines as actual log capital growth and therefore already includes that drift. When investment and capital both grow at the common balanced-growth rate, the printed bracket is $-g_{km}/100$, not zero. B103 instead subtracts the de-drifted capital-growth series `AU_DLN_KM`. Use the de-drifted notation $\Delta\tilde{k}^{\mathrm{m}}_t$ in the displayed equation, identify it as `AU_DLN_KM`, and show that the corrected bracket is $g_{km}/100-g_{km}/100-0=0$ on the balanced-growth path.

---

### 104. Financial present values use hard-coded literals outside the parameter set

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B450) `AU_PV_FRB = AU_BS_G_GAP*2.094509348596-AU_BS_S_GAP*0.337781017609/100+AU_BS_S_GAP_LAG*1.211789400674/100+AU_BS_YHAT_NM*12.967013075982

**Feedback**:
The belief-based loadings in B450, including the $6.24$ loading on the live Australian policy-rate gap, are numeric literals rather than declared parameters. The equation makes their values visible, and the text identifies the source of the US output-gap loading, but the parameter inventory does not establish how the full vector is derived or whether it is regenerated when its inputs change.

---

### 105. Unclear deflation convention in the household stock equations

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> ifa_t &= \frac{ifa_{t-1}}{1+\bar{g}} + ifa_0\bigl(v_e\,\Delta\tilde{\imath}^{coe}_t + v_b\,\Delta\tilde{\imath}^{10}_t - \Delta ynp_t
  - (\Delta els_t - \bar{g}_y)\bigr) + \frac{s_{sup}\,wt_t + s_{imp}\,pr_t}{4} , \notag \\
ha_t &= \frac{(1-\delta_{ha})\,ha_{t-1}}{1+\bar{g}} + ha_0\bigl(\Delta ph_t - \Delta ynp_t - (\Delta els_t - \bar{g}_y)\bigr)
  + \frac{s_{ih}\bigl(\ln I^{H}_t - els_t\bigr)}{4} , \notag

**Feedback**:
The household stock equations use nominal trend income growth to carry forward lagged stock ratios, but the revaluation terms do not follow a clear common deflation convention. This matters because the carry-over factor governs how quickly a shock to wealth dies out.

- Illiquid financial assets and housing: the equations use real revaluations but dilute lagged stock differences by nominal rather than real income growth. The revaluation terms act on fixed launch ratios, so even when real asset prices are unchanged they do not offset the extra dilution of a carried stock difference. Holding other inputs fixed, deviations therefore decay faster than under real-income scaling.
- Liquid assets net of debt: with the CPI in levels as described, trend inflation enters both the nominal carry-over factor and the separate CPI adjustment applied to the launch ratio. That separate adjustment is a baseline forcing term: it cancels in deviations from the baseline when trend inflation is unchanged.

State the nominal or real basis for the carry-over and revaluation terms, and show which terms affect the baseline and which govern the decay of shocked deviations. Clarify whether the faster decay of illiquid financial and housing wealth deviations is an intended modelling assumption or a consequence of how the ratios are constructed.

---

### 106. Provenance of dwelling-investment calibrations

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On
Australian data that composite fits as well as a target that adds the
user cost, the dwellings-per-capita gap, the real house-price gap and
the relative price of new dwellings as separate legs, and none of them
is carried: dwellings per head is significant with the wrong sign and
the other three are insignificant (disclosure 34). The user cost enters
instead through the belief state below.

**Feedback**:
The dwelling target’s user-cost pair in the belief state and its dwelling-stock loading are calibrated at Australian point estimates that fall below the adoption threshold. Both shape the simulated dwelling-investment response, but neither is well identified by the Australian fits or presented as a statistically supported estimate of the simulated coefficient.

- Dwelling block and Introduction: Both calibrations use Australian point values rather than the feature-reference fallback described in the Introduction. The stated coefficient policy does not explain when such an exception is made.
- Household section, ‘Relation to the feature reference’: The recap incorrectly describes these coefficients as inherited from, or calibrated to, the archived model. They are calibrated to Australian point estimates.

Correct the recap and explain why the Australian point values were used for these two calibrations instead of the stated fallback.

---

### 107. Mortgage cash-flow transmission is slower than the Introduction suggests

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Mortgage
debt is large and predominantly variable-rate, so changes in the cash
rate pass quickly to household interest payments rather than only
through the slow capital-cost channel that dominates in economies with
fixed-rate mortgage markets.

**Feedback**:
The Introduction suggests a faster, more direct link from the cash rate to household spending than AUSPAC implements. Pass-through to the posted mortgage rate is not the same as pass-through to the rate households actually pay, and the reported consumption response does not isolate the effect of changes in interest payments and receipts.

- Bank and equity rates (including equation B278): holding the spread and innovations fixed, about 21 per cent of a cash-rate move reaches the posted variable mortgage rate on impact, but only about 3.2 per cent reaches the effective debt rate. For a sustained cash-rate step, the two adjustments deliver about 22 per cent of the eventual effective-rate change by the fourth quarter and half only after about eight quarters.
- Consumption host and household account: the direct debt-service and deposit-income coefficients are zero, and net interest is excluded from the non-property income measure in the target. Changes in interest payments and receipts instead affect net lending and reach the consumption target through lagged net liquid assets, at a calibrated propensity of 0.0095.
- Conclusion, household block: the statement that mortgage rates reach consumption through the target’s separate real-rate term is incorrect. That term reads the policy rate, not the mortgage rate.

Qualify the Introduction’s claim about rapid pass-through by distinguishing the posted and effective debt rates and tracing the lagged liquid-wealth route to spending. Correct the description of the real-rate term in the Conclusion. Neither the calibrated propensity nor the timing or size of the aggregate consumption trough establishes the speed or relative importance of the cash-flow contribution compared with the real-rate and capital-cost channels, labour income or asset revaluations.

---

### 108. Consumption: basis for matching wealth sensitivities

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The ABS-based net-worth gap $`w_t`$ — residential land and
dwellings plus financial assets less liabilities (ABS 5232), relative to
disposable income and less a statistical trend, the ECB-BASE definition
— remains the wealth measure on history: the target reads it at its
propensity $`a_w = 0.1`$ (`au_c_w`, not identified and calibrated at the
estimate; disclosure 50) through its reference path $`w^{ref}`$, which
is the measured gap on history and its no-shock path on the projection.
In simulation, therefore, wealth moves consumption only through the
three stocks. The stock propensities are calibrated at the wealth
sensitivity of that net-worth term.

**Feedback**:
The claimed match between the three stock propensities of 0.0095 and the historical net-worth coefficient of 0.1 is not reproducible from the stated calibration. The terms use different income denominators and measure wealth against different references, and the paper does not identify the common wealth change or response measure used to establish the match. This matters because the three stock terms, not the historical net-worth term, govern the simulated domestic wealth response.

---

### 109. Which commodity innovation drives the impact results?

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> does not run down the external position. A permanent 10 per cent rise in
the commodity-price trend appreciates the real exchange rate by about
2.2 per cent on impact and 4.0 per cent in the long run, against a class
band of 1.0 to 1.5. GDP dips about 0.17 per cent by quarter 5 in R0 and
HY before rising to $`+0.46`$ per cent in R0, $`+0.49`$ in MCE and
$`+0.53`$ in HY, above the class band of 0.33 to 0.35.

**Feedback**:
The description of the commodity shock does not fully identify the experiment behind the reported impact responses. The business investment section identifies the class-table shock as a simultaneous rise in the trend and observed world commodity price. A trend-only innovation instead leaves the observed world price unchanged on impact, absent other innovations, opening a commodity-price gap and changing the direct impulse to mining cash flow.

---

### 110. Trading-gain term: fitted on history, inert in simulation

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The anchor reads it through its reference
path $`tg^{ref}_t`$ (switch `au_trx_on`): the realised term on history,
so that the consumption equation error-corrects on history to the target
it simulates (disclosure 41), and the no-shock path on the projection.

**Feedback**:
The historical target includes the realised public trading gain at unit weight as well as recorded transfers, but the direct trading-gain term is held at its no-shock path in commodity scenarios. Historical fit under that specification therefore does not validate the transfer channel through which the simulated public windfall reaches households. The sensitivity of the evidence for the calibrated consumption speed to the historical trading-gain term is not established.

---

### 111. Exchange-rate law has no empirical content on history

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The premium’s persistence
`au_sp_rho` $`= 0.4598`$ (s.e. $`0.078`$) is estimated by OLS on the
law’s history residual (disclosure 95). The law has no
inflation-differential leg, whose estimate on the real trade-weighted
index has the opposite sign to the reference’s

**Feedback**:
The historical fit of the exchange-rate gap law does not identify its discounted real-interest-differential or commodity-cycle response: the reference adjustment makes the former regressor zero on history, and the observed commodity price equals its trend there. The OLS estimate of 0.4598 identifies persistence in the residual conditional on the imposed gap persistence of 0.775; it does not validate either economic loading used in the simulations.

---

### 112. Real-wage persistence omits price momentum

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The real wage is anchored once, by the error correction of the price
host to its markup target: with no wage-level correction and the price
speed at 0.05, the real-wage gap is an AR(1) with root 0.95. The wage
equation itself is a growth equation, and the nominal wage level is not
anchored by this block:

**Feedback**:
The price host supplies the only direct level correction for the real wage, but its error-correction speed of 0.05 does not imply the AR(1) root of 0.95 stated in the labour section. That root applies only if the markup target and other price drivers are held fixed and the price momentum lag is omitted.

- Labour section and `eq:dd_prices_host`: The AR(1) claim is incorrect under the displayed price law. Even with the target and other drivers fixed, retaining the momentum coefficient of 0.5847 (0.585 rounded) gives a second-order gap equation with characteristic polynomial $r^2-(1-0.05+0.5847)r+0.5847$ and roots of about 0.83 and 0.70. These are conditional roots, not roots of the coupled wage–price system, in which lagged CPI inflation feeds back into wages and hence into the markup target.
- Inflation anchoring: The claim that inflation returns to target after any shock is too broad, since the paper reports standing deviations after permanent demand shifts.

Replace the AR(1) claim with the conditional second-order calculation, distinguish it from the dynamics of the coupled system, and qualify the inflation-reversion claim to exclude those permanent demand shifts.

---

### 113. The commodity-shock sign claim is not established

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The departures from the reference models are all motivated by Australian
economic structure. First, the single-sector production block is
replaced by a five-way value-added disaggregation, because a model with
one aggregate supply block cannot get the signs right in commodity and
terms-of-trade simulations.

**Feedback**:
The paper makes a strong case for modelling mining separately, but the reported comparisons do not establish that a single aggregate supply block would get the signs wrong in commodity and terms-of-trade simulations. They show what AUSPAC’s channels produce jointly, not which signs depend on the industry partition.

- Introduction and reported responses: The opening discussion says Australian economic structure alters the sign of the exchange-rate channel in a commodity boom. AUSPAC’s GDP response shows an early decline in R0 and HY followed by a gain, but the later response has the same sign as the reported comparator band. Differences in the reported inflation responses do not isolate the effect of the partition either.
- Lineage and industry overview: Both passages make the categorical claim without identifying which response would reverse sign, at what horizon, or under what restriction on industry structure. The discussion explains why mining capacity, commodity cash flow and foreign ownership matter, but does not compare otherwise similar specifications with and without the sectoral mechanism, holding apart the effects of the exchange-rate, investment and income specifications.
- Abstract and limits on use: The comparisons do not establish that AUSPAC’s signs are empirically correct. The abstract’s commodity-price responses are results for the specified model, and reporting them is consistent with ruling out operational use of those scenarios.

Describe the transmission channels that the partition makes explicit rather than claiming it is necessary to obtain the reported signs. If you retain the stronger claim, identify the response, horizon and restriction under which the sign reverses, and support it with a comparison of otherwise similar specifications that makes clear which commodity, trade and income channels the aggregate version retains.

---

### 114. Resource export targets versus realised shipments

**Importance**: Major
**Category**: Presentation
**Fix effort**: Needs rework
**Status**: [Pending]

**Quote**:
> The identity makes the
block homogeneous: a permanent rise in mining capacity is exported in
full, and domestic use of mining output crowds resource exports out
one-for-one. Mining output not taken up by final demand or exports
(`AU_BUF_M`) is booked as inventory investment, and it vanishes in the
long run as $`x^r_t`$ reaches its target.

**Feedback**:
The paper blurs an exact allocation in the resource-export target with the adjustment of realised shipments. The distinction matters because mining capacity can set the target without determining how quickly shipments reach it.

- Resource exports: The one-for-one displacement applies to the target in mining-value-added units after applying the scaling ratio, not to gross export volumes. A permanent increase in mining capacity is exported in full in those units only to the extent that other uses do not rise. The description of `AU_BUF_M` as mining output left after all uses does not establish whether the buffer uses the same weights and scaling ratio as the target, as it must for the residual to vanish when exports reach that target.
- Relation to the feature reference: The claim that the resource identity delivers the archived model’s domestic-absorption crowd-out exactly overstates what the identity enforces. At fixed mining output, the inventory buffer can absorb a change in domestic use while shipments adjust. Exact allocation in the target therefore does not establish that realised resource exports, or aggregate exports, reproduce the archived model’s crowd-out along the adjustment path.
- Trade overview: Clarify that the ECM description applies to resource shipments. As written, ‘capacity-set’ could mean either a direct supply law or a capacity-based target for a separate ECM, leaving it unclear whether shipments have adjustment dynamics beyond the mining capital and capacity lags.

Present the scaled target, the estimated shipment ECM and the inventory buffer together. State what holds exactly in the target, clarify whether the buffer uses the same weights and scaling ratio, and distinguish the adjustment path from the long run, when realised shipments converge to the target. Qualify the comparison with the archived model accordingly.

---

### 115. Block-level t-statistics ignore generated-regressor uncertainty

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the
behavioural coefficients are estimated block by block (nonlinear least
squares for the PAC hosts, OLS and SUR for the rest), not by a system
likelihood, so the rank and order conditions of and are not the
conditions under which the estimates were obtained;

**Feedback**:
The PAC-host inference does not state whether uncertainty from estimated belief laws is propagated into the reported standard errors and likelihood profiles. Re-minting the loadings at each candidate speed or lag captures their dependence on those host parameters, but does not by itself account for uncertainty in the belief-law estimates. The distinction matters when a PAC-host estimate is assessed against the $|t|=1.96$ adoption threshold.

---

### 116. R0 'expected inflation' is a nowcast, not the MCE object

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Second, the belief inflation state supplies *expected*
inflation in the real rates of the consumption target and of the
dwelling block (the house-price law, the user-cost trend and the dwelling
companion), as $`b^{\pi}_t + w_t`$, where the wedge $`w_t`$ is
the realised inflation gap less the belief state on history and on the
no-shock path in projection.

**Feedback**:
The consumption real-rate comparison changes the inflation horizon as well as the forecasting rule. R0 and HY use a wedge-adjusted belief state for current-quarter inflation, whereas MCE uses next quarter’s inflation. The dwelling block is different: its MCE input is a forecast of current-quarter inflation formed in the preceding quarter. The consumption comparison therefore does not isolate the effect of changing the forecasting rule at a common horizon.

---

### 117. Provenance of the balanced-growth figures

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Each PAC host carries a growth-neutrality correction, written
by the mint, so that a host whose target grows at the common drift grows
with it with no residual drift. On the no-shock projection with trend
drivers extrapolated, the balanced-growth coherence probe measures
potential output growing at 0.5531 per cent a quarter

**Feedback**:
The precise balanced-growth figures do not establish that the current model of record meets the stated tolerance in all three expectation regimes.

- Model vintage: The Introduction attributes the result to an earlier build: on the no-shock path, potential output and expenditure GDP grew within 0.001 percentage point of the assumed drift of 0.5537 per cent per quarter. The overview gives numerically consistent rates of 0.5531 per cent for potential output and 0.5533 per cent for expenditure GDP without repeating that qualification. The model-of-record sector probe corroborates growth of roughly 0.55 per cent per quarter but does not verify the 0.001-percentage-point tolerance for both measures.
- Expectation regime: The overview does not identify which regime produced those rates. R0 and HY retain the minted growth-neutrality corrections; MCE replaces them and treats the hours and price hosts differently from the four spending hosts.

Wherever the precise figures appear, identify the build, regime and variables measured, and distinguish that probe result from what the current-build sector probe and the MCE corrections establish.

---

### 118. The GFC replay does not isolate the cause of the GDP miss

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> <td style="text-align: left;">GDP growth (y/y)</td>
<td style="text-align: right;">2.82</td>
<td style="text-align: right;">1.61</td>
<td style="text-align: right;">0.90</td>
<td style="text-align: right;">over-predicted: the domestic collapse is
not in the drivers</td>

**Feedback**:
Table 21’s attribution of the GFC GDP growth over-prediction to a domestic downturn missing from the imposed drivers appears stronger than the replay supports. Comparing the conditioned and unconditional runs cannot distinguish omitted domestic disturbances from inaccurate propagation of the imposed foreign or fiscal paths.

- Table 21: Conditioning on the eight foreign and fiscal paths worsens the GDP growth fit by RMSE relative to the unconditional run; it does not establish why GDP growth is over-predicted.
- Validation summary: The conditioned run fits unemployment better than the unconditional run, but fits GDP growth worse and still misses the cash-rate cuts. The labour-market finding should be read alongside those misses.

Report what the two runs show for GDP growth, unemployment and the cash rate, and leave the cause of the GDP miss open unless it is tested separately.

---

### 119. Non-mining speed evidence depends on the retained lag

**Importance**: Major
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the first momentum lag (native $`-0.18`$ against $`0.33`$,
$`t = -5.93`$). The lag is held at FR-BDF’s value because the quarterly
series is interpolated from annual data, and the native non-mining fit,
with a negative momentum lag, is not a specification the model could
carry. A PAC-consistent profile, which re-mints the expectation at every
grid point with the lag held at $`0.33`$, puts the Australian interval
for the speed at $`0.002`$ to $`0.070`$ and rejects FR-BDF’s $`0.096`$

**Feedback**:
The evidence on the non-mining investment speed is conditional on retaining FR-BDF’s first momentum lag of 0.33, a value the native fit strongly rejects (native estimate $-0.18$, $t=-5.93$). The paper does not establish why the native specification is inadmissible.

- First momentum lag: Interpolating annual data to quarterly frequency is a reason to discount the native estimate, but it does not show why temporal disaggregation favours retaining a positive lag. The paper identifies neither an economic restriction nor a failed simulation check that rules out the native specification.
- Speed profile and identification: With the lag fixed at 0.33, the profile admits a wide range of speeds, $[0.002, 0.070]$, but rejects FR-BDF’s 0.096 (likelihood ratio 8.5) and places the 0.07 calibration at the upper end of the reported set. The claim that the Australian data ‘do not identify’ the speed conflates limited precision with an inability to distinguish among values. The profile does not establish how tightly the data constrain the speed when the lag can vary.

State the criterion or simulation check that justifies retaining the 0.33 lag, and qualify the interval and the identification claim as conditional on that choice.

---

### 120. Scope of the historical match to ABS sector accounts

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The sector price
indices are referenced to the ABS reference year found from the data,
the year in which the ABS expenditure deflators average 100, so that
sector nominal value added reproduces ABS current-price value added on
history, and the input–output bridge converts each expenditure
component’s non-market content from basic to purchasers’ prices
component by component.

**Feedback**:
The claim that nominal sector value added exactly matches the ABS current-price accounts throughout history is too broad. Rebasing fixes the scale of a price index; it does not change its historical profile or establish a quarter-by-quarter match to published nominal values.

- Data appendix: The published benchmarks are annual. The within-year quarterly profiles are constructed using indicators, and the latest four quarters of the non-mining market series are extrapolated. These constructed values should not be presented as published quarterly observations.
- Supply section and model overview: Distinguish non-mining market value added calculated as price times volume using the host deflator from the residual measure. Any exact historical match for the residual depends on reconciling nominal GDP, the other sectors’ nominal value added, net product taxes and the statistical discrepancy, not on rebasing the host deflator.

Revise the historical-match claims to state what matches the published annual benchmarks, what is interpolated or extrapolated at quarterly frequency, and how the residual nominal market measure is reconciled separately from the price-times-volume measure.

---

### 121. The hours host’s contribution to the MCE unemployment peak is not isolated

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> R0 close to its lower edge. The feature
reference was outside the same band on the other side. The forward
regime’s larger and earlier response traces to the hours host’s
calibrated speed acting on model-consistent expectations of the target.

**Feedback**:
The monetary-shock comparison shows that unemployment peaks earlier and higher in MCE, but it does not establish how much of that difference comes from the market-hours host.

- Section 7 attributes the difference to the calibrated hours adjustment speed acting on model-consistent expectations. The speed is common across regimes. MCE rewrites the hours expectation and omits its growth-neutrality term, while changes to expectations elsewhere can alter the demand paths feeding the hours equation. The hours host responds to non-mining market slack, not aggregate GDP, so similar GDP troughs do not establish that it faces similar slack in each regime.
- The regime comparison reports that MCE has the shallowest output and investment falls but the largest and earliest unemployment peak ($+0.20$ percentage points, against $+0.12$ in R0 and HY). The GDP and unemployment extrema generally occur in different quarters. Moreover, the comparison with Dynare’s native PAC form evaluates the expectation terms along the existing MCE path rather than re-solving the model, so it does not establish how sensitive the unemployment response is to the order-one shortcut.

Present the hours-expectations channel as a plausible explanation rather than an established attribution unless the contribution of the hours specification can be separated from changes in its inputs and elsewhere in the model.

---

### 122. Basis for the supported use, especially fiscal paths and GDP

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On that evidence the model is usable now for one kind of work:
deviations from the model’s own baseline, run in R0 by an author who
knows the model, conditioned on monetary and fiscal paths over one to
three years and read with the disclosures; of the paths such a run
produces, the GDP response is the one to hold with most confidence.

**Feedback**:
The evidence is stronger for treating the standard R0 GDP responses as plausible than for ranking GDP as the most reliable output across one- to three-year scenarios. In the reported fiscal experiment, GDP appears to be at the upper end of its peer range, while both inflation and the endogenous cash-rate response appear to exceed theirs. This leaves the robustness of fiscal GDP to the policy feedback unresolved, particularly for fiscal paths that differ from the standard experiment.

---

### 123. Conditioning of the FR-BDF cost-push comparison

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Phased-in productivity reaches $`+0.84`$ at quarter
40 against FR-BDF 2019’s $`+0.81`$. On a cost-push shock with rates and
the exchange rate held, the model’s GDP falls less than FR-BDF 2019’s
($`-0.29`$ against $`-0.47`$), about half of the gap being how far the
shock reaches consumer prices (disclosure 45), and close to ECB-BASE’s
with the fiscal rule held.

**Feedback**:
The conditioning behind the 0.29 per cent GDP fall and the attribution to CPI pass-through is not clear. The overlay row appears to list only a rate hold, while the prose also says the exchange rate is held. Section 6 reports a 0.08 per cent fall for a one-quarter, 1 per cent value-added price shock with the policy rate and nominal exchange rate held, against the same FR-BDF 2019 benchmark. The two AUSPAC results may come from different experiments, but their reported shock paths and conditioning do not establish what distinguishes them.

---

### 124. Business-investment speed interval comes from a different target specification

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The profile is computed on a flow target without the stock term or
    the capital scale. Evidence:
    `auspac/blocks/business_inv_block_report.txt`; disclosures 30
    and 42.

**Feedback**:
The 0.002–0.070 likelihood interval used to justify the non-mining investment speed comes from a flow target that omits the stock-gap term and CES capital scale, both of which enter the simulated target. Thus 0.07 is the upper endpoint for the restricted specification, not an established upper endpoint for the specification used in the model.

---

### 125. Balanced-growth drift in mining wage inflation

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B146) `AU_PI_W_M = au_rho_wm*AU_PI_W_M(-1)+100*diff(log(AU_W))*(1-au_rho_wm)+100*au_theta_wm*(diff(log(AU_IB_M))-AU_DLN_KM)+res_AU_PI_W_M`

**Feedback**:
In B146, the mining-wage spill-over subtracts de-drifted capital growth (`AU_DLN_KM`), which is zero on the balanced-growth path, from raw mining-investment growth, which is $g_{km}/100$. The regressor therefore retains the common growth rate rather than vanishing. With a non-zero loading, a stable own lag and no offset in the projected residual, this would leave mining wage inflation persistently different from aggregate wage inflation.

Please clarify whether the loading is active, whether the projected residual offsets the term, and whether the sectoral equation is intended to be growth-neutral, as the aggregate wage spill-over is described as being. Does the mining wage series enter the nominal accounts, or is it only used for reporting?

---

### 126. User cost: imposed rate leg is rejected by the data, not just unsupported

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the rate leg is imposed at
$`\beta_{10} = 1-\rho_{kb}`$, a long-run gain of exactly one, the
doctrine already used for the anchor leg; the regression’s own rate leg
is $`-0.024`$ ($`t=-1.16`$), wrong-signed and insignificant on the
business-investment deflator’s data history, which the coefficient
policy does not adopt (disclosure 71).

**Feedback**:
The reported $t=-1.16$ tests the user-cost rate coefficient against zero, not against the imposed value of 0.109. Using the Section 6 standard error of 0.020, the estimate of $-0.024$ is about 6.6 standard errors below the carried coefficient. This is strong evidence against that numerical value in the reported regression, not simply a failure to distinguish the estimate from zero. The regression estimates persistence at 0.929, whereas the model uses 0.891 from the indexed-yield history, so this comparison does not itself test the unit long-run gain restriction.

---

### 127. Government interest has no private counterparty

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The interest the government pays on its debt is booked
in its own account but paid to no private account; the government’s
rate is a slow average of the ten-year gap, so the omission is small,
and it is disclosed (disclosures 74 and 78).

**Feedback**:
Government interest is booked in the public accounts but credited to no private account. The slow adjustment of the government borrowing rate does not establish that the omitted receipts are small or that they have little effect on transfers and consumption.

- Fiscal accounts (disclosures 74 and 78): Even with the rate gap at zero and nominal GDP growing at its baseline rate, net lending includes interest on the deviation of public net worth at about 1.35 per cent per quarter, before scaling by the ratio of lagged to current nominal GDP. This omission qualifies the opening claim that every budget flow has a private counterparty.
- Government-spending response (disclosure 74): The late consumption troughs in R0 and HY depend on debt and transfer paths beyond ten years, where the paper cautions against using the model for fiscal-sustainability analysis. The debt stabiliser feeds into household transfers, but it is unclear how much the unmatched interest flow affects the depth or timing of the troughs, or whether the comparison with the class band is sensitive to it.

Quantify the unmatched flow, including interest on deviations in public net worth, and clarify its implications for transfers and the depth, timing and class-band comparison of the late consumption troughs. Where those effects are not established, qualify the interpretation rather than inferring that the omission is small from the slow rate adjustment.

---

### 128. Dwelling belief state reads the demand-growth gap rejected elsewhere

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B54) `AU_IH_HAT = AU_IH_HAT(-1)*au_ih_hat_rho+(AU_QM_GAP(-1)*bc_w_qn_m+AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)+AU_YHAT_NMK_GAP(-1)*bc_w_qn_nmk+AU_YHAT_DW_GAP(-1)*bc_w_qn_dw)*au_ih_hat_y

**Feedback**:
The dwelling target's unit long-run activity elasticity applies to its weighted input index, not to a persistent level gap in non-mining market output. B54 uses `AU_YHAT_NM` for the largest component of that index, but Section 6.1 describes it as a demand-growth filter that forgets a level gap. The dwelling activity term can therefore fade while market output remains below potential; the unit elasticity in Section 5.2 does not imply a sustained response to that shortfall.

---

### 129. Incorrect description of the price target

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The non-mining value-added price (`AU_PQ_NM`) error-corrects to
`AU_PQ_O` — the price level net of its cyclical de-trending relative to
the inflation-target path (`AU_PQ_NM_CYC`) — plus the belief hat
`AU_PQ_HAT` (expectation of its changes, `kind dl`, row DB1.4);
short-run legs read the wage-inflation gap (unit labour cost), the
relative-price gap, the non-mining demand gap (the calibrated leg,
disclosure 3) and the user-cost change.

**Feedback**:
The appendix’s PRICES synopsis conflates the trend markup target with the de-drifted price accumulator and misstates how wage inflation enters the price equation.

- `AU_PQ_O` is the markup over trend unit labour cost, net of lagged capital deepening. `AU_PQ_NM_CYC` is a separate accumulator of value-added price inflation in excess of the official inflation target and is used in relative-price calculations.
- The wage-inflation gap is incorrectly listed as an active direct short-run driver: its direct coefficient is set to zero. Wage inflation still enters the target through the belief component `AU_PQ_HAT`.

Revise the synopsis to distinguish the two price objects and the active belief-state wage channel from the zero direct loading.

---

### 130. Is the income ratio $yh_t$ in gap form or not?

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> AU_YH_RATIO = (1-au_cty_on)*(res_AU_YH_RATIO+AU_U_GAP(-1)*a_yh_u/100+AU_YH_RATIO(-1)*rho_yh_aux+a_yh_y*AU_Y_GAP(-1))+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP)

**Feedback**:
It is unclear how the historical and no-shock references for the household income ratio are constructed. If both subtractions in $yh_t$ remove the realised series on history, as the general definition of gap form suggests, the historical ratio is identically zero and cannot identify the reported AR(1) persistence of $0.9636$. If the unadjusted ratio is non-zero on the no-shock path, the income-expectation adjustment, which uses reference-subtracted states, can offset the minted loading on deviations but not its contribution from the reference path. The distinction matters for which income series enters the historical target and for the scope of the claimed cancellation.

---

### 131. Appreciation comparisons do not isolate domestic transmission

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The shock is normalised to a ten per cent appreciation on impact; the
estimated persistence of the risk premium deepens it to about 12.3 per
cent in the second quarter (disclosure 95).

**Feedback**:
AUSPAC’s real appreciation is 10 per cent on impact but deepens to about 12.3 per cent in quarter 2 in every regime. The comparisons do not establish that peers face an equivalent exchange-rate path, so the reported gaps may reflect differences in the path as well as in domestic transmission. Matching only the peak or the cumulative appreciation would still leave differences in timing.

- Australian DSGE comparison: The table does not establish the peers’ shock normalisation, persistence or source of appreciation. The CPI comparison also appears to put an annualised impact response beside AUSPAC’s year-ended extremum. The larger GDP and inflation responses, and the contrast with the multi-sector model in which consumption and investment both rise, describe differences between the reported exercises rather than isolating differences in transmission.
- Class bands: It is unclear whether the comparator appreciations follow similar paths after impact. If they are smaller or shorter-lived, the gaps in CPI, unemployment and policy-rate responses cannot be attributed to stronger transmission for a like-for-like appreciation.

Unless the exchange-rate paths and, for CPI, the inflation measures are shown to be comparable, describe the gaps as differences between the reported exercises, not as evidence of stronger domestic transmission.

---

### 132. Band comparisons mix horizons for unsettled commodity responses

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> GDP first falls in R0
and HY (about $`-0.17`$ per cent at Q5) and then rises to about 0.5 per
cent, beyond the upper edge of the class band; unemployment rises by up
to 0.10 percentage points before it closes.

**Feedback**:
The commodity-shock band comparison for consumption appears to compare AUSPAC peaks at 20–30 years with a one-sided benchmark measured at five years, so an in-band result does not establish agreement at five years. Separately, the R0 GDP figure is the response at quarter 200 and the MCE and HY figures are peaks; these do not establish a common settled long-run effect. The unemployment response can be effectively back to baseline even though the gap is reported as still closing at 250 years.

---

### 133. Mislabelled income series may bias household ratios

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> $`^{d}`$ Mislabelled:
`A2302898C` is total gross income, not GDI; the saving-ratio denominator
is therefore biased upwards. $`^{e}`$ No committed builder script;
intermediate CSV is git-tracked but provenance unverifiable from
committed code.

**Feedback**:
The use of total gross income in place of disposable income is documented for the saving ratio, but it is unclear whether `A2302898C` also enters the historical net-worth gap or the launch ratios used in the household account. If it does, detrending or subtracting the no-shock path would not necessarily remove the effect of the wrong denominator.

---

### 134. Fast public-investment speed rests on a trend the model drops

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The fit carries a linear trend in the target
gap, which is significant ($`t=4.53`$; it moves the target 2.29 per cent
a year over the sample) and is left out of the simulated law; without it
the trend is read as slow adjustment and the fitted speed falls to
0.072.

**Feedback**:
The simulated speed of 0.435 is about six times the no-trend estimate of 0.072. Estimating adjustment around a historical trend and omitting that trend from projections can be coherent, but the reported estimates do not establish whether the faster speed remains appropriate once the trend is removed. The implication for fiscal responses involving public investment is therefore uncertain.

---

### 135. Identification of the non-market employment smoother

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (`AU_NMK_XS`) its smoothed value, read as a deviation from its reference
path $`\bar{x}^{ref}`$ so that the term is zero on history and on the
baseline. Heads follow a four-quarter average of trend employment, so a
step in the trend labour input reaches them over a year rather than
moving about a third of all heads at once. The short-run elasticity
$`\eta_{\mathrm{nmk}}`$ is the reference’s; the smoothed term carries
the rest of a unit long-run elasticity, so non-market heads end up
moving one for one with non-market output per unit of labour
(single-equation evidence on the heads’ history puts the elasticity near
one at five years). The smoothing $`\rho_{gn}`$ (`au_gn_rho` $`= 0.95`$)
is estimated on a grid with the long-run elasticity imposed.

**Feedback**:
It is unclear what identifies the non-market employment smoothing parameter $\rho_{gn}$ (`au_gn_rho` = 0.95) in the historical grid search with unit long-run elasticity imposed. The sector employment discussion says the smoother is estimated on the history of non-market employment, but in the displayed labour-block equation the lagged smoother enters only as a deviation from its reference path and is zero on history. If the reference is recomputed to match the smoother at each grid point, the term is zero throughout the historical sample for every candidate, so the employment fit cannot distinguish among them. Clarify whether the grid search instead used the uncentred smoother or held a separately constructed reference fixed, and explain how the historical fit can vary across candidates.

---

### 136. Lineage: growth-neutrality framed as a departure, later as shared

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> permanent supply shocks are scored
on whether they scale GDP one for one at $`T=200`$, and each host’s
growth-neutrality correction is minted with its expectation, where the
references state these properties as assumptions

**Feedback**:
The lineage paragraph groups the construction of the PAC growth-neutrality correction with the simulation checks presented as departures. Elsewhere, the paper treats the correction as an inherited restriction implemented through Dynare in R0 and HY. MCE replaces the minted terms and handles growth neutrality differently across hosts. The distinction matters: imposing the restriction in individual equations is not the same as testing balanced growth and neutrality in the assembled model.

---

### 137. Wage calibrations depart from the stated fallback rule

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> it calibrates the wage lag at
ECB-BASE’s 0.14 (the Australian estimate, 0.03, is not significant and
rejects the reference’s 0.498) and adds ECB-BASE’s consumer-price
indexation leg (0.14) where the reference had none

**Feedback**:
Neither ex-pandemic wage estimate meets the stated adoption threshold of $|t|\geq 1.96$, yet both coefficients are calibrated at ECB-BASE’s 0.14 rather than carried from the archived feature reference. The wage block discloses both choices, but the rule stated in the introduction does not explain the exception.

- Own lag: the Australian estimate of about 0.03 is not significant against zero, but it does reject the archived lag of 0.498.
- CPI indexation: the Australian estimate of 0.233 ($t=1.90$), conditional on the calibrated wage lag, rejects neither ECB-BASE’s 0.14 nor the archived value of zero at the stated threshold. Naming ECB-BASE as the source therefore does not explain why 0.14 was chosen over zero under a rule said to have been fixed in advance.

Explain the ruling under which an external benchmark takes precedence over the archived specification, distinguishing the evidence against the archived lag from the choice between the two indexation values.

---

### 138. Two unemployment series both feed HP trends without reconciliation

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> LRUNTTTTAUQ156S & AU harmonised unemployment rate (OECD/FRED) &
`extended_dataset.csv` & HP trend/cycle (NAIRU) & SA\
LFEMTTTTAUQ647S & AU employment, thousands (OECD/FRED) &

**Feedback**:
The historical input to the NAIRU (`AU_UBAR`) is not clear. The appendix appears to label the OECD harmonised unemployment rate ‘HP trend/cycle (NAIRU)’ and the ABS rate ‘HP trend/gap’. Section 4 identifies ABS as the source of observed unemployment but does not distinguish the roles of the two filtered series. If the OECD rate supplies the trend and the ABS rate supplies observed unemployment, the historical slack regressor is a cross-series gap rather than the HP cycle of the ABS rate.

---

### 139. Non-resource export EC speed below the stated adoption threshold

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The resource and farm
relations pass the Engle–Granger test at the 5 per cent level; the
non-resource relation does not, and its error-correction speed is weakly
identified ($`t = 1.46`$), which is disclosed.

**Feedback**:
It is unclear whether the non-resource export deflator uses the Australian speed estimate with $t=1.46$ or a carried or calibrated value. Adopting that estimate would fall short of the stated 1.96 rule. Separately, the Engle–Granger test does not establish cointegration for the DOLS price mix, so a positive speed would impose reversion towards a target that the reported test does not validate.

---

### 140. VA-price speed overrides a significant native estimate

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> Second, the demand and trade deflators follow FR-BDF’s templates
with coefficients estimated on Australian data, and the public deflator
follows FR-BDF’s wage cascade with its wage elasticity calibrated to the
Australian non-market wage share, while the VA host’s long-run form is
imposed against the data and its speed is FR-BDF’s.

**Feedback**:
The VA-price calibration at 0.05 appears to be rejected by the block’s native fit, which reports a speed of 0.025. The lack of evidence for cointegration makes calibration defensible and the native estimate is not necessarily a reliable alternative. The policy nevertheless leaves unclear when a peer-model calibration can supersede the archived specification. Since the speed governs the model’s only real-wage level correction and enters the PAC expectation and inflation-anchor coefficients, the extract does not establish how sensitive the headline CPI responses are to this choice.

---

### 141. Policy rule: estimated on ex-post two-sided HP unemployment gap

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> unemployment weight, $`-0.0218`$ (s.e. 0.0139), does not distinguish the
carried $`-0.0273`$ ($`t=+0.39`$). The rule is estimated on the observed
unemployment gap.

**Feedback**:
The unemployment-gap anchor test uses an ex-post measure: the ABS unemployment rate less the full-history, two-sided HP trend. The non-rejection of the carried coefficient is therefore conditional on a gap that incorporates observations unavailable when rates were set. The supplied results do not establish whether that non-rejection is robust to a real-time or one-sided gap; nor do they establish the direction of any resulting change in the slack or smoothing estimate.

---

### 142. Target change moving CPI against VA price conflicts with neutrality

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The world-price drivers
convert foreign prices at the total real exchange rate onto the market
VA price level, plus a launch constant (`au_xd_lvl`), not onto the CPI
level, so that a permanent change of the inflation target, which moves
the CPI level against the VA price, is not read as a real export-price
gain.

**Feedback**:
It is unclear whether the CPI moves relative to the market value-added price only during the transition to a higher inflation target or remains displaced in the long run. A lasting shift in $P^{\mathrm{CPI}}/P^{Q}$ would qualify the claim that LR4 leaves real variables unchanged, even if the export-price conversion prevents it from affecting that channel. The reported LR4 pass does not establish whether this ratio was tested or had returned to baseline.

---

### 143. Unclear provenance of the live exchange-rate persistence

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The persistence `au_s_rho` $`=`$
`au_fr_rho` $`= 0.775`$ is set by ruling to match the Reserve Bank’s
estimated speed of adjustment; the free estimate on the gap history is
slower.

**Feedback**:
The paper does not establish whether the live exchange-rate gap persistence of $0.775$ (`au_fr_rho`) was estimated for AUSPAC’s adjustment law or adopted from a different specification. An estimate from a different error-correction equation does not by itself establish the same persistence for AUSPAC’s gap.

- Section 9 says that `au_s_rho` = `au_fr_rho` = $0.775$ was set by ruling to match a Reserve Bank estimate and that the free fit on AUSPAC’s gap history implies slower adjustment. It neither quantifies the difference nor reports a test against the imposed value, leaving the evidence for carrying it in the live equation unclear.
- Sections 2 and 3 call the live persistence ‘estimated’. That is compatible with adopting an estimate from elsewhere, but the wording does not distinguish that from estimating it for the live law. The ported $0.775$ in the belief VAR is a separate shadow-state coefficient and does not establish the provenance of the live parameter.
- Appendix 16 appears to classify `au_fr_rho` as `PORTED-BY-VALUE (unverified)`, without explaining how that label relates to the estimate and the ruling described in the text.

Clarify where the live value was estimated and how it was selected, distinguish it explicitly from the belief-VAR coefficient, and make the descriptions consistent across the text and appendix. Report the free AUSPAC estimate and the test against $0.775$, or state explicitly if the carried value was not estimated for the live law.

---

### 144. Growth-neutrality corrections can affect adjustment

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> is added to the short-run equation as a coefficient on the deterministic
trend-growth rate $`\Delta\bar{y}^{*}`$, so that the BGP identity is
restored exactly.[^10] In practice the correction term multiplies the
trend growth rate of the target ($`\Delta\bar{c}^{*}`$,
$`\Delta\bar{n}^{*}`$, etc.) rather than a free residual, so it adds no
free parameter and does not alter the adjustment dynamics around the
BGP.

**Feedback**:
The claim that the growth-neutrality correction leaves adjustment dynamics unchanged does not generally hold for the model of record. The correction adds no free parameter, but it multiplies lagged target-trend growth, which can itself respond to shocks.

- Backward market hours: a government-spending shock changes non-market employment and thus the trend market-hours anchor. The non-zero correction therefore contributes to the hours response.
- Non-mining business investment: the target trend depends on the capital stock accumulated from past investment, so the correction feeds changes in capital back into investment growth.
- Forward market hours: the labour section reports that including the correction would deepen the unemployment response to a fiscal shock.

Qualify the appendix’s claim by distinguishing the correction’s role in restoring the balanced-growth identity from its effect on adjustment when target-trend growth moves in response to a shock.

---

### 145. FEER coefficient derivation is not stated in reproducible form

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> `au_theta_feer` $`= 0.5895`$ is *derived*: it is the Marshall–Lerner
condition at internal balance, computed from the trade elasticities the
model carries from the reference, and gives a 0.59 per cent appreciation
per one per cent of world demand;

**Feedback**:
The Marshall–Lerner condition is a sign restriction, not a formula for the FEER coefficient of 0.5895. The extract does not state the balance equation solved for that coefficient or the trade elasticities and any weights used. The coefficient’s effect on world-demand simulations is reported, but its derivation cannot be reproduced from the text.

---

### 146. Data flags: user-cost sample end conflicts with reported samples

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The launch
files reach 2026:Q2, but the mining and dwelling investment, labour and
price inputs that feed the business user cost end a quarter earlier, so
the user-cost regression ends a quarter before the other blocks’
samples; no quarter is filled by assumption.

**Feedback**:
The effective end date of the business user-cost regression is inconsistent across sections. The data-quality flag implies 2026Q1, whereas the business-investment provenance notes appear to date the user-cost ‘data history’ estimates through 2026Q2. If these dates refer to different input histories, or to the available data window rather than the observations used in the regression, that distinction matters for reproducing the reported estimates and anchor tests.

---

### 147. Employment synopsis misstates the live hours equation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Firms choose total hours: market total hours (`AU_L_MKT`, market heads x
hours per worker) error-corrects to `AU_L_O` (trend market hours) plus
the belief hat `AU_L_HAT` (an AR state on the lagged output gap, the
real wage level and trend population growth; its expectation forecasts
the hat’s changes); three momentum lags and short-run legs on the
non-mining demand gap and the change of the output gap, with the speeds
carried from the earlier heads host (row SP.C, disclosure 35).

**Feedback**:
The EMPLOYMENT synopsis misstates which gaps the market-hours equations read and which coefficients were carried over from the earlier employment-in-heads equation.

- B101: The live cyclical target `AU_L_HAT` reads both the current and lagged non-mining market demand gap, scaled to sector units, not just a lagged output gap. The real-wage coefficient is zero.
- B95: Both short-run output terms use the non-mining demand gap: one reads its level and the other its change.
- Coefficient provenance: The error-correction speed (0.30) and first momentum lag (0.40) are calibrated, not inherited from the earlier heads host. Only the two deeper momentum lags are ported.

Revise the synopsis to match B101, B95 and the employment provenance table.

---

### 148. Competitor prices cancel out of the AUD import-price driver

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B151) `AU_E_L = AU_PQ_NM_CYC+AU_S_BAR+AU_S_GAP+AU_E_L(-1)+res_AU_E_L-AU_S_GAP(-1)-AU_S_BAR(-1)-AU_PQ_NM_CYC(-1)-(AU_PCM_F_L-AU_PCM_F_L(-1))`\
(B152) `AU_PCM_AUD_L = AU_PCM_F_L+AU_E_L`

**Feedback**:
The reported 0.638 coefficient measures pass-through from the Australian-dollar competitor-price index, not from an independent foreign manufactures price shock. In B151–B152, holding the exchange-rate residual fixed, the foreign-price change cancels against the nominal exchange-rate adjustment. The simulated short-run import-price driver therefore responds directly to excess domestic VA inflation and changes in the real exchange rate. This gives domestic VA inflation a second direct route into non-energy import inflation, alongside the explicit VA inflation term; its contribution to the reported CPI responses is not separately identified.

---

### 149. Conflicting column references for dwelling capital stock

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A3347284T & Mining net capital stock, chain vol. & 5204,
`abs_5204_net_capital_stock.xlsx` & log level, ratio & Orig. (annual)\
A2422574C & All-industries net capital stock, chain vol. & 5204, col
(py 103) & log level, ratio & Orig. (annual)\
A2422532F & All-industries — dwellings net capital stock & 5204, col
(py 79) & log level, PIM & Orig. (annual)\

**Feedback**:
The data inventory appears to give two Python column numbers for the same annual ABS 5204 dwelling net capital stock series, `A2422532F`: 79 in the capital-stock panel and 103 in the housing panel. The capital-stock panel also assigns column 103 to the all-industries total, `A2422574C`. The repeated series identifier makes the intended benchmark clear, but the appendix identifies no distinct workbook layout that would reconcile the two locators, so readers cannot tell which series the perpetual-inventory build actually reads.

Please check the series-to-column mapping in the workbook the build reads and reconcile the inventory entries in both panels.

---

### 150. Direct and indirect effects of world demand on potential output

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The leg holds history, but a world-demand shock does not move the sector’s capacity: world demand is a demand shock in the
model, and its long-run effect runs through exports and the equilibrium
real exchange rate

**Feedback**:
The model rules out a direct effect of world demand on potential output in the projection, but that restriction does not establish that potential is unchanged after a world-demand shock.

- Section 4.4, non-mining market capacity: holding the explicit world-demand term on its no-shock path rules out a direct shift. The CES still uses actual non-mining capital and effective labour that can change with employment in other sectors. The text does not establish whether these indirect channels leave market potential unchanged in the simulation.
- Section 11.4, world-demand response: ‘no spillover to domestic potential’ is too broad. World demand does not enter aggregate potential directly, but the shock moves investment, and the induced appreciation can affect mining investment and thus the actual capital stock used to calculate aggregate potential. The reported investment response does not establish whether the net effect on potential is negligible or zero, and the GDP response at quarter 200 does not establish its sign or size.

Qualify both statements as restrictions on direct effects and distinguish those restrictions from what the simulations establish about indirect changes in market and aggregate potential.

---

### 151. W3e: Decay versus a small persistent deviation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The wall solves the permanent commodity-price arm and its control at
$`T=320`$, measures the deviation of each PAC host’s target growth in
three late windows (around quarters 100, 150 and 200), and estimates the
rate at which it decays. A host passes at a rate up to 0.99288 (a
half-life of 97 quarters); between that and 0.999 it is a warning,
printed and disclosed; at or above 0.999 it fails, unless its late
deviation is below a materiality floor of $`10^{-4}`$ of the shock a
quarter.

**Feedback**:
The description of W3e does not make clear whether the test distinguishes a return to zero from a small non-zero deviation in target growth.

- Rate criterion: It is unclear whether a passing decay rate distinguishes convergence to zero from convergence to a non-zero target-growth deviation.
- Consumption host: The measured decay rate is one between the windows around quarters 100 and 150, but the host is exempted because its late deviation is about 1/35 of the materiality floor. This shows that the deviation is small under the stated tolerance, not that it vanishes. The result does not distinguish a small persistent change in target growth from numerical or finite-window effects. If the deviation persists, its effect on the target level depends on how long it lasts.

Please explain how the decay rate is estimated from the three windows and clarify whether the size of the late deviation is checked separately for hosts that pass on the rate criterion.

---

### 152. Equation appendix: residuals on accounting identities

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Each equation is printed in the model’s own Dynare text, read from the
compiled joint model (`auspac/model/consumption_joint.mod`); a name is
the equation’s left-hand variable, `diff()` is the first difference,
`(-1)` a lag and `(+1)` a lead (leads appear only in the forward
regimes’ variants). Residuals are the `res_` exogenous; identities carry
none.

**Feedback**:
The equation appendix says identities carry no residuals, but the unemployment identity and several capital accumulation laws include historical reconciliation residuals. These residuals are set to zero in simulation; they are not absent from the equations used to reproduce the history.

---

### 153. Income anchor: scaling the mining deduction

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Y^{P}_t = e^{y^{*}_t}\Bigl(1 - \phi_{fo}w_{\mathrm{m}}\bigl(e^{\,q^{\mathrm{m}}_{cyc,t} - \kappa_{qk}(els_t - \bar{q}^{\mathrm{m}}_t - c_{els})} - 1\bigr)\Bigr)
  ,
\label{eq:dd_households_c_ypot}
\end{equation}
```
potential output $`e^{y^{*}}`$ net of the foreign-owned share of mining
capacity above its labour-scaled trend ($`\phi_{fo}w_{\mathrm{m}}`$,
`phi_fo_w_qn_m` $`= 0.0826`$).

**Feedback**:
The household potential-income deduction uses a fixed mining share of aggregate potential to convert the proportional capacity gap into a level. It equals the foreign-owned share of the actual excess over the labour-scaled mining benchmark only if that benchmark equals the fixed share of aggregate potential whenever the gap is non-zero. The supply equations do not impose that equality, even if it holds at launch.

---

### 154. Inputs to the policy-rate plausibility flag

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On the model
described here the plausibility screen D2$`'`$ flags one cell: in MCE
the policy rate falls $`0.93`$ points after a ten per cent real
appreciation, $`3.3`$ times the far edge of its class band ($`-0.28`$ to
$`0`$). The rule responds to the lagged inflation and unemployment gaps,
and in MCE both are larger after the appreciation than in the other
regimes (year-ended CPI inflation $`-1.09`$ points against $`-0.94`$,
unemployment $`+0.94`$ points against $`+0.58`$ and $`+0.57`$).

**Feedback**:
The reported extrema are consistent with a deeper MCE rate cut after an appreciation, but do not establish what drives it. The policy rule reads lagged quarterly CPI inflation, not year-ended inflation, and the unemployment peaks occur at different dates across regimes. Neither comparison shows how the lagged gaps contribute to the rate trough once policy smoothing is taken into account.

---

### 155. Inflation-target homogeneity is not growth neutrality

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The term
in $`\pi^{dev}_t`$ is FR-BDF’s inflation-anchor term : its coefficient
$`a_{tar}`$ (`au_pq_pitar`, $`0.382`$) is derived, not estimated, as one
less the lag, the growth-neutrality correction and the expectation’s
loadings on target growth and the anchor, so that the host is exactly
homogeneous in a permanent change of the inflation target.

**Feedback**:
The price host’s inflation-target coefficient preserves homogeneity under a permanent change in the inflation target. That is distinct from growth neutrality under an arbitrary change in markup-target growth or from maintaining the same no-shock drift across regimes.

- Price-host adjustment equation and Section 3: In R0, the lag, the minted growth-neutrality correction and the relevant expectation terms contribute a combined loading of about 0.618 under a permanent inflation-target change, before the explicit target-path coefficient $a_{tar}=0.382$ brings the total to one. In MCE, there is no separate minted correction, and the recalculated target-path coefficient offsets a combined loading of about 1.31. Section 3’s general statement that the minted correction makes the trend-growth coefficients sum to one does not distinguish this regime-specific accounting from maintaining the baseline drift.
- Three Expectation Regimes: The absence of a separate growth-neutrality term does not have the same implication for hours and prices. In MCE, the recalculated price-host coefficient preserves nominal target homogeneity without necessarily aligning the price host’s no-shock path with R0’s. The absence of a separate correction therefore does not establish a loss of nominal homogeneity.

Show the R0 and MCE loadings in the price-host discussion, and qualify the statements in Section 3 and the regime overview to make clear what the target-path coefficient preserves and what it does not guarantee.

---

### 156. The price host reads the composite user cost, not the real long rate

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> $`\hat{y}_{nm}`$ of the belief
equation <a href="#eq:dd_prices_hat" data-reference-type="eqref"
data-reference="eq:dd_prices_hat">[eq:dd_prices_hat]</a>, which follows
its own autoregressive law; and the change in the real long-rate gap
$`\hat{r}^{K}`$ (`AU_RKB_GAP`, per cent), the model’s carrier for the
user cost of capital.

**Feedback**:
Section 8 misidentifies `AU_RKB_GAP` as the real long-rate gap. The price host reads the change in the composite business user-cost gap defined in Section 6.2 (`eq:dd_investment_uc`). The ten-year yield is only one input.

- **Adjustment equation:** The user cost blends the cash rate and the ten-year yield, adjusts for anchored inflation, and includes the relative price of capital goods, expected capital gains and the company-tax gap. A change in the company-tax gap can therefore move the price regressor even if the long rate is unchanged. The relative-price term also feeds the value-added price back into its own adjustment equation.
- **Relation to the feature reference:** What the current user-cost measure omits is the archived model’s leverage-driven spread chain, not the non-rate terms listed above.

Correct both descriptions to identify the regressor as the change in the composite user-cost gap, and distinguish its retained inputs from the omitted spread chain.

---

### 157. The balanced-growth condition counts the error-correction speed separately

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> For the error-correction
equation <a href="#eq:pac_foc" data-reference-type="eqref"
data-reference="eq:pac_foc">[eq:pac_foc]</a> to be satisfied identically
on that path, the autoregressive and forward-looking coefficients must
sum to unity:

**Feedback**:
The appendix counts the error-correction speed $b_0$ separately from the expectation’s growth weight. But in the model of record, $b_0$ multiplies the lagged gap $y^*_{t-1}-y_{t-1}$, which is zero on an on-target balanced-growth path. Both the MCE growth-neutrality correction and the reported business-investment expectation constant are consistent with omitting a separate $b_0$ term.

Please derive the balanced-growth condition from the timing in the displayed host equation and show how the appendix’s restriction maps to it. A current-target convention could justify a separate $b_0$ if the gap equals one period of trend growth on that path, but only if the expectation weight then excludes the current target-growth term to avoid counting it twice.

---

### 158. World-demand capacity leg differs between history and shocks

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The leg holds history, but a world-demand shock does not move the
sector’s capacity: world demand is a demand shock in the model, and its
long-run effect runs through exports and the equilibrium real exchange
rate

**Feedback**:
The market slack measure treats world demand differently in the historical fit and in shock simulations. On history, smoothed deviations in world demand enter market potential; in a scenario, that component of potential stays on its no-shock path. The historical fit therefore does not by itself establish that the estimated slack coefficients apply to the additional gap pressure generated by holding this capacity component fixed. It is unclear how material that distinction is for the world-demand responses.

---

### 159. Business investment: evidence for structural rejection

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The only variant with a
respectable fit ($`R^2=0.53`$) is the one that *freely estimates* the PV
coefficients (variant v3-A), abandoning the structural restriction
entirely. Under v3-A the free-OLS estimate of the lead coefficient is
$`\widehat{\mathrm{coef}}[\mathcal{PV}(\Delta\hat{q})] = -5.03`$ against
the required $`+1.00`$: wrong sign and $`5 \times`$ wrong magnitude.

**Feedback**:
The Australian fits support a practical decision not to use the restricted estimates, but do not establish a statistical rejection of the four PAC present-value restrictions. The estimate of $-5.03$ against the imposed $+1$ is reported without uncertainty, and no restricted counterpart to v3-A is identified with the same dependent series, sample, target and other regressors. The invalid root on the aggregate fit is evidence of inadmissibility, not a test of the coefficient restrictions.

---

### 160. Does the nominal layer really mirror the zero real discrepancy?

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> is exogenous: data
on history and, on a projection, the path that reproduces the no-shock
discrepancy, so it does not respond to a shock. The market sector’s
output at its price level stays in the model as the host value added

**Feedback**:
Exact nominal agreement before allowing for the statistical discrepancy is not established by the stated closure. The residual equation gives nominal production GDP, including net product taxes, as $Y^N_t(1-s^N_t)$, so it equals nominal expenditure GDP only if $s^N_t=0$. The projection rule makes the share invariant to shocks but does not state whether it is zero on the no-shock path. It is also unclear whether the reported sector-probe discrepancy is this nominal wedge or a numerical residual from an adding-up check.

---

### 161. Unclear coverage of the scored business-investment series

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The class table (`auspac/probes/class_table_report.txt`) scores the sum
of mining and non-mining investment. After a 100 basis point one-quarter
tightening, business investment reaches a trough of about $`-1.34`$ per
cent at quarter15 in R0, $`-1.18`$ per cent at quarter12 in MCE and
$`-1.39`$ per cent at quarter15 in HY, inside the class band of
$`-3.3`$ to $`-0.67`$ per cent in all three.

**Feedback**:
The business-investment series scored in `auspac/probes/class_table_report.txt` is described in two ways. Even if farm investment is unchanged by the monetary shock, including it changes the baseline denominator and therefore the percentage response.

- The Business Investment section opens by identifying the scored series as `AU_IB`, which includes scaled farm investment: B188 defines it as `AU_IB_M+AU_IB_NM+AU_IB_AG*exp(AU_GSC)`.
- ‘Key responses’ instead describes the scored series as the sum of mining and non-mining investment, which could mean just the two behavioural hosts. It is therefore unclear which series underlies the reported troughs after a one-quarter 100 basis point tightening: $-1.34$ per cent at quarter 15 in R0, $-1.18$ per cent at quarter 12 in MCE and $-1.39$ per cent at quarter 15 in HY, all reported as within the class band of $-3.3$ to $-0.67$ per cent.

Clarify which series is scored and which baseline denominator is used for the percentage responses, and use that definition consistently when reporting them.

---

### 162. Transfer leg pays households flows the budget does not book

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The pass-through
$`\alpha_{tr,\tau G}`$ = `au_alpha_tr_tauG` $`=0.743`$ is derived from
the budget identity so that one budget dollar of the stabiliser is one
dollar of household transfers, at the disposable-income-to-GDP ratio the
income-tax leg uses;

**Feedback**:
The one-for-one pass-through of the stabiliser is a calibration of the eventual response, not a quarter-by-quarter accounting identity: the household equation lags and smooths the stabiliser, while net lending books it immediately. The household equation also includes a separate unemployment-linked transfer term with no explicit counterpart in the displayed net-lending equation. It is not clear whether either difference is reconciled elsewhere in the accounts.

---

### 163. Description of the backward map's unit roots looks incomplete

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> every root above one belongs
to a level that grows on the baseline (nominal GDP, the price level, the
capital stock, a nominal non-market account), the unit roots are
accumulators that feed nothing back (reporting levels and a residual
debt account), and none loads on a gap or a rate.

**Feedback**:
It is unclear how the earlier backward-map diagnostic classifies the nominal wage–price level. The wage level enters the markup target, and the paper reports that shocks can leave a lasting price-level shift. Those observations do not establish a unit eigenvalue of the joint map: a common nominal shift may leave gaps unchanged, and its classification can depend on the coordinates used. The description of unit roots as reporting accumulators alone does not establish how this nominal mode was treated.

---

### 164. Data flags: several launch-period inputs are in fact assumed

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the stocks’ levels are not
the ABS balance sheets, and the last two quarters of the US output gap
are a carry-forward that BEA’s revisions have since moved.

**Feedback**:
The treatment of the ABS-based net-worth gap between 2025Q4 and the 2026Q2 launch is not established. The consumption target reads this gap as a measured historical reference, but the ABS 5232 accounts end two quarters before launch. The three model-generated wealth stocks are separate objects, so their construction does not establish what values enter the historical reference in those final quarters.

---

### 165. Incorrect scaling of the unemployment gap

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> which to first order is FR-BDF’s
$`\tilde{u} \approx -n^{lev} + \phi_{lfp}\hat{l}`$ in percentage points.
The discouraged-worker term lets part of a fall in employment leave the
labour force rather than enter unemployment: the participation gap
follows

**Feedback**:
The first-order conversion from the employment and participation gaps to the unemployment gap must distinguish the factor of $100$ that converts a fractional unemployment-rate deviation into percentage points from the employment-rate multiplier at the NAIRU. The exact identity already includes both factors and is unaffected.

- Labour block: the stated first-order comparison with FR-BDF is missing the multiplier $100(1-\bar u_t/100)$. With employment and participation gaps expressed as log fractions, the correct approximation is $\tilde{u}_t \approx 100(1-\bar u_t/100)(-n^{lev}_t + \phi_{lfp}\hat{l}_t)$. Even after converting units, the comparison as written requires the additional approximation of treating the employment rate at the NAIRU as one.
- Supply block: the factor of $100$ can be read as implicit in ‘in percentage points’, but it should be shown separately from the employment-rate multiplier. The linearisation in percentage points is $100(1-\bar{u}^e/100)[\phi_{lfp}\widehat{lfp}-(\ln N-n^*)]$.
- Appendix 18.3 (units doctrine): it is incorrect to say that the unemployment gap is $100$ times a fraction-class employment gap. The exact identity uses a participation-adjusted employment ratio, weights it by the employment rate at the NAIRU and makes higher employment lower unemployment, all else equal. The factor of $100$ converts the resulting fractional unemployment-rate deviation, not the log employment gap.

Please make the full linearisation explicit in both blocks and revise the units discussion to distinguish the unit conversion from the accounting identity.

---

### 166. Unclear adoption rule for the non-market gap coefficients

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> persistence is 0.136 ($`t = 1.06`$) and its loading on the lagged market
demand gap $`-0.256`$, which rejects the reference’s $`+0.12`$
($`t = -2.89`$) but is not significant against zero ($`t = -1.97`$); we
adopt it under a rule fixed before the estimate.

**Feedback**:
The stated coefficient-by-coefficient adoption rule, $|t|\geq 1.96$, does not explain why both OLS estimates are carried in the live non-market gap law.

- Persistence: The live law appears to carry the estimate of $0.136$ even though its reported $t=1.06$ falls below the adoption threshold.
- Lagged market-demand gap: The loading of $-0.256$ rejects the reference value of $+0.12$ ($t=-2.89$). The reported $t=-1.97$ against zero also clears the stated numerical threshold, yet the text calls the estimate insignificant against zero. A separate finite-sample critical value could explain that description.

Please distinguish the selection rule from the significance tests: state which nulls and critical values were used, clarify whether the rule fixed before estimation applies to the whole equation or only to the market-gap loading, and explain why the persistence estimate is retained.

---

### 167. No-shock gap closure is tuned, not measured

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Three
steady-state scalars are then calibrated, at every change to the model,
so that the no-shock path ends at a zero output gap, a zero unemployment
gap and a zero non-mining demand gap at $`T=200`$.

**Feedback**:
The three zero gaps at the R0 no-shock endpoint are calibration targets, not independent evidence of convergence. The reported growth-rate and shock-response probes test different properties, but the appendix does not identify the three scalars or quantify their adjustments, so it is unclear how much those diagnostics depend on the calibration.

---

### 168. Zeroing the cash-flow legs departs from the stated adoption rule

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the transfers estimate is
$`-0.022`$, $`t = -2.9`$, which rejects the ported $`+0.031`$), so each
is set to zero and disclosed (disclosures 82 and 86). Transfers and
interest still reach consumption

**Feedback**:
The zero restriction on the direct transfer term is not accounted for by the paper’s stated adoption rule. The Australian estimate is significant against zero but has the opposite sign to the ported value of $+0.031$; the block imposes zero rather than adopting either coefficient. The block gives a theory-sign rationale, but the general policy does not explain when that rationale leads to a zero restriction rather than retention of a benchmark value. For debt service and deposit income, it is not clear whether imposing zero changes the archived coefficients.

---

### 169. Attribution of the fiscal policy-rate overshoot

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Year-ended CPI inflation rises by about 0.52 percentage points, above
the band’s edge of 0.445 by 0.07 to 0.09 points, and the policy rate by
0.43, 0.35 and 0.42 points at an annual rate, above the band of 0.22 to
0.28 in every regime; the class table attributes the excess to the
rule’s unemployment input.

**Feedback**:
The reported extrema show that the fiscal policy-rate response exceeds the class band in all three regimes, but they do not establish why. The rule smooths its response to the lagged quarterly inflation gap and the lagged unemployment gap, so each input’s contribution at the rate peak depends on its path, not on its separate extremum. The reported year-ended CPI peak is not the rule’s inflation regressor.

- Section 10, government-spending shock: The annualised policy rate rises by 0.43, 0.35 and 0.42 percentage points, against a class band of 0.22 to 0.28. The text attributes the excess to the rule’s unemployment input, but the reported responses do not establish that attribution.
- Section 11, government spending: The text instead points to the larger inflation response: year-ended CPI inflation rises by 0.52 to 0.53 percentage points, above the band’s upper edge of 0.445. Inflation is a plausible contributor, but falling unemployment also pushes the rate up, and the reported peaks do not isolate either contribution.

Is there a decomposition, a policy-rule counterfactual or comparator-rule evidence supporting the attribution? A decomposition along the simulated quarterly paths, accounting for smoothing, could distinguish the two direct contributions at the rate peak. That would explain AUSPAC’s response, not by itself its excess over the class band. Qualify the peer comparison unless there is evidence on how the comparator rules and responses differ.

---

### 170. The scope of belief-layer insulation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The belief VARs are estimated
once and are not re-estimated with the model, hence *insulated*: live
general-equilibrium states do not feed back into them, except that the
policy-rate and exchange-rate shocks fire their belief partners

**Feedback**:
The overview overstates what is insulated. The shadow-state equations exclude direct feedback from the live domestic rate, activity and unemployment gaps, but the belief inflation equation reads realised import inflation, the adaptive inflation anchor and commodity-price growth. Live shocks can therefore move belief states even when no belief innovation is fired.

- In the shared core, the realised policy-rate gap can reach belief inflation through the exchange rate and import prices, while live activity can reach it through CPI inflation and the adaptive anchor. Belief inflation then feeds back into the live model, so insulation removes a particular feedback route rather than severing the connection between live gaps and beliefs.
- In the description of fixed forecasting rules, applying fixed PAC loadings to live inputs does not re-estimate the perceived laws of motion. The shared core’s coefficients are ported, not estimated in the model of record.

Use ‘insulated’ consistently to mean that the live gaps do not enter the shadow-state equations directly. Distinguish the indirect feedback through the inflation equation from the policy-rate and exchange-rate innovations, which are the only innovations fired directly in both the live and belief equations.

---

### 171. Long-window extremum compared with horizon-specific bands

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> but in R0 and HY the
later fall is larger, $`-0.88`$ and $`-0.97`$ per cent around quarters
21 to 23, as the higher policy rate crowds it out; those two cells are
outside a band in which the class has investment rising, as the archived
model’s are.

**Feedback**:
Some of the in-band scores in Table 17 appear to compare different features of the response paths. After the fiscal shock, investment initially rises by about 0.6 per cent in every regime, but R0 and HY are scored on their larger later troughs against a band that describes the early rise. The commodity-consumption comparison likewise puts AUSPAC’s multi-decade peak against a five-year comparator. These scores describe the reported extrema, not agreement at a common horizon or on the same lobe.

---

### 172. User-cost persistence and rate leg: chosen against the data

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The persistence $`\rho_r`$
(`au_rkb_ar_L1`) is *calibrated* at $`0.891`$, an estimate on the
history in which the real rate is the ten-year indexed bond yield. On
the history in which the business-investment deflator is the ABS
implicit price deflator, the same regression gives a persistence of
$`0.929`$ and a wrong-signed rate leg ($`-0.024`$, $`t = -1.16`$), and
fails the forward stability wall, so the persistence is held.

**Feedback**:
The extract does not show how sensitive the non-mining investment response to monetary and term-premium shocks is to the user-cost calibration. The ABS-deflator fit is compatible with the carried persistence of $0.891$, but its funding-rate coefficient is negative and imprecise; the model instead imposes a unit long-run gain. The uncertainty concerns both the speed of pass-through at that gain and the strength of pass-through under a different gain.

---

### 173. Demand leg adopted on pandemic-driven, simultaneous estimate

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The coefficient is the full-sample estimate with the history’s
own demand trend ($`t = 2.20`$); it is significant only with 2020–21 in
the sample, and without those quarters no form of the leg is
(disclosure 42).

**Feedback**:
The evidence for the contemporaneous demand accelerator is sensitive to the inclusion of 2020–21. Excluding business investment from final demand removes the direct mechanical overlap, but not possible simultaneity or co-movement driven by common shocks. The paper discloses the loss of significance outside those quarters, but the reported results do not show how sensitive the business-investment responses, particularly the initial fiscal response, are to a weaker accelerator.

---

### 174. Simulation checks and calibration sensitivity

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The stock propensities are calibrated at the wealth
sensitivity of that net-worth term. The propensities that the Reserve
Bank’s state-panel wealth elasticities imply (0.035 on the two financial
stocks and 0.024 on housing) were tested and are not used: with them the
forward-regime responses of consumption and mining investment to a
permanent commodity-price rise were still moving at the horizon of the
forward-solution checks, because liquid assets net of debt then carry a
slow term into the target that nothing pulls back (disclosure 87).

**Feedback**:
Some calibrations were selected partly because they pass the model’s response checks. Those checks establish behaviour under the selected values, not independent support for them. The paper does not show whether the small spread in monetary GDP troughs across regimes is robust to plausible joint changes in the wealth, investment stock-gap and hours calibrations, or whether slower convergence alone accounts for some rejected alternatives.

---

### 175. Cointegration not tested for non-resource export target

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The competitiveness
elasticity and the trend are estimated together with the constant by OLS
over 1995Q1–2026Q2, with one dummy per quarter from 2020Q1 to 2021Q4 and
Newey–West errors: `au_xnr_gamma` $`= 0.5357`$ ($`t = 5.82`$, 126
observations), against the reference’s re-expressed $`0.8112`$,

**Feedback**:
The reported Newey–West $t$-statistic does not by itself establish that the non-resource export competitiveness elasticity is a statistically supported long-run coefficient. The extract does not establish whether the export share and competitiveness series are stationary after the deterministic terms are removed or, if they are integrated, whether the target residual is stationary and the inference is valid for that specification. The significant second-stage adjustment coefficient does not settle either question.

---

### 176. Consumption speed: calibration choice versus stated coefficient policy

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The error-correction
speed is calibrated at 0.12, not the reference’s 0.2006: estimated on
Australian data with the expectation weights re-derived at each
candidate speed (excluding 2020–21), it lies between 0.04 and 0.14 in
every specification tested, and 0.2006 is rejected in all but one. The
value 0.12 sits inside most of those intervals and is FR-BDF’s

**Feedback**:
The consumption speed of 0.12 is empirically benchmarked, but its selection is not accounted for by the stated coefficient policy. The PAC-consistent profiles mostly reject the archived value of 0.2006 and generally accommodate 0.12; that evidence does not establish which, if any, Australian estimate met the adoption criterion or how 0.12 was preferred to other admissible speeds. The separate estimate of 0.056 comes from a sizing regression without PAC-consistent re-minting and does not resolve the selection question.

---

### 177. The one-lead PAC recursion is MCE-only

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Fifth, in the
forward regimes the order-one recursion
<a href="#eq:dd_households_mce" data-reference-type="eqref"
data-reference="eq:dd_households_mce">[eq:dd_households_mce]</a> differs
from Dynare’s native order-$`m`$ form, by expectation terms of order
$`10^{-4}`$ per quarter in consumption and less in dwelling investment
on the monetary shock (disclosure 9).

**Feedback**:
The simplified $m=1$ PAC host recursion applies only to MCE. HY makes only the financial block forward-looking and retains the R0 belief-VAR expectations for all six PAC hosts.

- Household limitations: The reference to both forward regimes is incorrect. The difference from Dynare’s native order-$m$ form on the monetary shock (of order $10^{-4}$ per quarter in consumption and smaller in dwelling investment; disclosure 9) applies only to MCE. HY retains the backward expectations for both hosts.
- Conclusion: The closing summary also incorrectly attributes the simplified recursion to both forward regimes. Its blanket statement about open-economy band misses also appears too broad: GDP and consumption after an appreciation are within their reported bands, whereas CPI inflation after an appreciation and GDP after a permanent commodity-price rise are outside theirs.

State in both passages that only MCE uses the simplified recursion, and qualify the conclusion to reflect the mixed open-economy comparisons.

---

### 178. Episode coverage: pandemic launch did not run

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> <td style="text-align: left;">Pandemic (2019Q4)</td>
<td style="text-align: left;">—</td>
<td colspan="4" style="text-align: left;">cannot launch: the residual
demand component is negative at 2019Q2–2020Q1 launches (evaluation class
3)</td>

**Feedback**:
The episode summary says all four episodes were run twice, but the pandemic row indicates that the 2019Q4 launch could not be built. The exercise therefore yielded three completed conditioned–unconditional comparisons and one launch failure.

---

### 179. Mining deflator’s accounting elasticity

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Its long-run elasticity to the
Australian-dollar commodity price,
$`(\alpha_0+\alpha_1)/(1-\rho_m) = 1.288`$, is imposed at its accounting
value: the resource export deflator’s long-run weight on the bulk price
times commodity-priced mining sales over mining value added in the ABS
input–output table. The annual industry accounts do not reject it
($`t = 1.29`$); the unrestricted estimate is $`1.366`$.

**Feedback**:
The price-block description gives the formula for the mining value-added deflator’s calibrated elasticity, $(\alpha_0+\alpha_1)/(1-\rho_m)=1.288$, but does not provide enough information to reproduce it or make clear what it measures. This matters because the elasticity determines how Australian-dollar commodity prices feed into nominal mining value added.

- Accounting calibration: The resource export deflator’s long-run weight on the bulk price, multiplied by the ratio of commodity-priced mining sales to mining value added, measures the direct sales-price contribution, not an all-in accounting elasticity. The calculation holds sales volumes, other output prices, intermediate purchases and real value added fixed.
- Annual industry accounts: The unrestricted estimate of $1.366$ does not reject the calibration ($t=1.29$) and supports the chosen value on average, but it does not establish that the accounting ratio is stable across commodity-price regimes. It is unclear whether the regression isolates the same direct contribution or also captures movements in the margins held fixed in the accounting calculation.

Report the ABS input–output vintage and the numerical inputs used to obtain $1.288$, including commodity-priced mining sales and mining value added. State what the calculation holds fixed and clarify whether the unrestricted annual regression estimates the same effect.

---

### 180. Commodity trend equals price on history; cycle leg untested

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On history
the commodity price and its trend are the same series, so the leg is
zero there and moves only in scenarios: a 10 per cent rise held for
eight quarters appreciates the real rate 0.28 per cent at Q1 and 1.28
per cent at Q9 in R0 (disclosure 104).

**Feedback**:
The commodity trend–cycle split distinguishes shocks in simulation, but it does not separate permanent from transitory movements in the historical price series. If the equilibrium exchange-rate loadings were fitted or calibrated to co-movement using that series as the trend, the resulting elasticity may reflect cyclical as well as persistent co-movement. The reported material does not establish whether that happened or in which direction it would affect the elasticity.

---

### 181. Sensitivity to the constructed quarterly value-added deflator

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> annual
current-price industry value added (ABS 5204) is benchmarked to the
quarterly chain volumes (ABS 5206) by Denton’s method, with the
domestic-final-demand deflator as the within-year indicator, and the
market-sector deflator is current-price over chain-volume value added

**Feedback**:
The market value-added price host is fitted to a quarterly deflator whose within-year movements are not directly observed. The annual benchmarks constrain the Denton construction but do not independently identify the quarterly price path, which is informed by the domestic final demand deflator. The paper does not establish how much the results depend on that construction.

- Within-year benchmarking: The choice of indicator may affect the estimated momentum lag and the short-run demand and cost coefficients. It is unclear whether the carried momentum lag or the native fit’s rejection of the calibrated error-correction speed is robust to a different quarterly indicator.
- End-of-sample extrapolation: The final four quarters are extrapolated, including the observation used to initialise the forecast’s markup gap. The sensitivity of that gap to the way the series is extended is not established.

Please clarify whether the price-host estimates and the rejection of the calibrated speed are robust to a different within-year indicator, and how sensitive the launch markup gap is to the end-of-sample extrapolation.

---

### 182. Units and target definitions in the displayed laws

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Trend market employment is trend employment net of the three
industries whose employment is modelled separately below,
$`\bar{n}^{mkt}_t = \ln\!\bigl(e^{\bar{n}_t} - N^{\mathrm{m}}_t - N^{\mathrm{nmk}}_t - N^{\mathrm{ag}}_t\bigr)`$,
and trend employment is labour supply at the NAIRU,
$`\bar{n}_t = \ell^{s}_t + \ln(1-\bar{u}_t/100)`$

**Feedback**:
Several displayed laws need to be read consistently with the model’s unit definitions. Trend employment requires labour supply in persons, and the first-order unemployment identity retains the factor $100(1-\bar u/100)$ on fraction-class gaps. The wage spill-over is growth-neutral only if the capital-growth term is de-drifted (or drift is removed elsewhere). In the forward real-rate sum, subtracting the target deviation alone also requires the constant target to be absorbed by the reference flow.

---

### 183. Energy and food legs read the anchor, against the paper's doctrine

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The own lag ($`0.095`$),
the VA leg ($`0.318`$), the import leg ($`0.021`$), the speed
($`0.063`$, $`t = 4.06`$) and the energy and food legs ($`0.046`$ and
$`0.095`$) are estimated on the household consumption deflator’s
history.

**Feedback**:
The food and energy terms introduce a direct perceived-inflation effect into the consumption deflator even though its intercept is anchored to the official target. Holding current component inflation and the other regressors fixed, a one-percentage-point rise in $\bar\pi_t$ lowers $\pi^C_t$ by 0.141 percentage points. Core CPI nets out those terms contemporaneously, but the consumption deflator still affects household real income and can transmit the effect later through its lag and level correction. Thus the stated target-reproduction property requires the perceived anchor to equal the target as well as the inflation inputs to equal it.

---

### 184. WAGES synopsis misstates the drivers of wage growth

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The nominal wage (`AU_W`) grows with the inflation anchor, trend
productivity and the wage-inflation gap, error-corrects on the real-wage
level (`AU_RW_L`) and reads unemployment through the wage Phillips term
`AU_PV_U`; a mining spill-over leg.

**Feedback**:
The WAGES synopsis does not match the active terms in B103. It incorrectly describes real-wage error correction as active: both real-wage correction coefficients are set to zero, and the real-wage relation is enforced on the price side, as the main text states. The synopsis also conflates the official inflation-target path with the adaptive anchor `AU_PIBAR` and lists the separate wage-inflation gap that feeds the price block as a driver of wages. B103 instead includes lagged wage growth and lagged CPI indexation.

Revise the synopsis to name the official inflation-target path, lagged wage growth and lagged CPI indexation, and to state that both real-wage correction terms are inactive.

---

### 185. The shock score counts unemployment twice

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> | eps_g | Unemployment gap (pp) | \[-0.44, -0.19\] | -0.43 | -0.47$`^{\dagger}`$ | -0.43 |
| eps_g | Unemployment (pp) | \[-0.44, -0.19\] | -0.43 | -0.47$`^{\dagger}`$ | -0.43 |
| eps_i | Business inv. (%) | \[-3.3, -0.67\] | -1.34 | -1.18 | -1.39 |

**Feedback**:
Table 17 appears to count the same unemployment response twice for each of the fiscal and monetary shocks. Neither shock changes the NAIRU path, so the unemployment rate and gap have identical responses and are judged against identical bands. Counting each response once gives 18 of 38 in all three regimes: the reported one-cell difference comes from counting MCE’s fiscal unemployment miss twice.

---

### 186. Optimal control in HY is not commitment for most private agents

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> In R0 the
plan is a sequence of policy surprises on the forecast; in MCE and HY it
is announced and fully credible, which is optimal policy under
commitment, and only deviations are published.

**Feedback**:
The optimal-control deviations are measured from the model's adopted policy rule, not from a fully estimated reaction function. Smoothing is calibrated at 0.92 rather than the Australian estimate of 0.9615, the unemployment coefficient is ported, and the inflation coefficient is re-derived to preserve the estimated long-run response. The resulting deviations therefore measure departures from the model's rule, not from an independently estimated account of Bank behaviour.

---

### 187. Public capital’s role in the baseline and in scenarios

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On history and on the no-shock path the anchor therefore cumulates
non-market potential; a shock to public capital, which moves non-market
potential (below), does not raise the anchor for government consumption.

**Feedback**:
The paper does not clearly distinguish public capital’s role in anchoring government consumption on historical and no-shock paths from its possible direct effect on supply in scenarios.

- Government consumption and public investment: Public capital enters non-market potential, which anchors government consumption on historical and no-shock paths. In deviations, however, the anchor follows aggregate potential, and non-market potential cancels out of realised non-market output. Public capital is also absent from the aggregate CES. The equations shown therefore do not establish a direct productive effect in scenarios. This matters for interpreting a rise in public investment as anything more than a spending impulse with indirect effects on supply.
- Relation to the Feature Reference: The statement that the government-consumption anchor ‘does not move with public capital’ appears to apply only to direct feedback in deviations from the no-shock path, not to the historical or baseline anchor.

Qualify that statement and clarify whether any other equation transmits changes in public capital directly to simulated supply.

---

### 188. Anchor drift mislabelled in the user cost

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> \begin{equation}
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
(`AU_P_STAR_L`) and $`rp_0`$ a launch constant.

**Feedback**:
The business-investment user-cost subsection incorrectly identifies $p^{*}_t$ (`AU_P_STAR_L`) as the inflation-target price path. As the price block explains, `AU_P_STAR_L` accumulates the difference between perceived trend inflation and the effective target. The displayed relative-price equation is correct: adding this accumulated difference puts the investment deflator on the same valuation basis as the value-added price. Adding the inflation-target price path instead would make the relative price drift even when the two deflators grow at the same rate. Please keep the equation and correct the accompanying definition to match the price block, explaining why the adjustment is added.

---

### 189. Development: evidence for the proposed FX closure

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> exchange-rate closure. The commodity response is larger than the
class’s, world demand barely moves output, and a permanent shift in
domestic demand leaves a small standing gap; the Australian models that
solve a steady-state model for the terminal real exchange rate, TRYM and
AUS-M, point to a forward solution for internal balance, which in the
forms tried so far reaches it after every well-posed permanent shock in
MCE but has no counterpart in the backward regime.

**Feedback**:
The trial exchange-rate closure does not distinguish between internal balance imposed as a terminal condition and the relevant gaps converging and settling along the simulated MCE paths. The claim about ‘every well-posed permanent shock’ is also hard to assess without knowing which shocks qualified, particularly whether the trials included the permanent domestic-demand shifts that motivate the change.

---

### 190. The markup gap is not an accounting wage share

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> less the non-mining value-added
price $`P^{Q,\mathrm{nm}}`$: it is minus the markup gap, and with
compensation per employee over output per person employed it is the log
of the adjusted wage share, as in ECB-BASE, measured from its mean. The
wage’s history is compensation of employees over the number of people it
pays

**Feedback**:
The model’s markup gap is a trend-adjusted wage-cost measure, not generally a mean-centred accounting wage share. The wage equation’s real-wage measure (the negative of the markup gap) compares the real product wage with trend productivity adjusted for capital deepening, whereas the accounting share uses realised output per employed person.

- Wage-share drift and persistence: The reported drift of $+4$ versus $+12$ percentage points over 1995–2026 and half-lives of 8 versus 26 quarters compare the adjusted and unadjusted shares; they do not by themselves characterise the model’s markup gap. Does the eight-quarter half-life use the same series and treatment of deterministic trends as the cointegration test? Without that distinction, it is difficult to interpret the half-life alongside the reported lack of cointegration.
- Non-mining market value added: The gap uses the host price rather than residual nominal market GVA, and trend productivity rather than realised sector output per worker. The valuation margin $100(V^{NM}_t/(Q^{NM}_t\exp(p^{NM}_t/100))-1)$ (disclosure 26), as well as differences in compensation and employment coverage, matters when comparing the gap with the measured non-mining labour share.

Define the model gap and the two accounting shares separately, and identify the series and detrending convention used for the reported drift and half-lives, clarifying whether they match those used in the cointegration test.

---

### 191. Linearised mining capital law leaves the capital–investment ratio unpinned

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B73) `AU_DLN_KM = (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1)+(au_g_km/100+au_delta_k_m)*(diff(log(AU_IB_M))-au_g_km/100)+res_AU_DLN_KM`\
(B74) `AU_DLN_KM_L1 = AU_DLN_KM(-1)`

**Feedback**:
With the mining-capital residual set to zero, B66 and B73 pin down growth but not a unique balanced-growth capital–investment ratio. If de-drifted capital growth returns to zero, the limiting log ratio $k^{\mathrm{m}}-ib^{\mathrm{m}}$ equals its launch value plus about 47 times launch de-drifted capital growth. Because the investment host compares its target with this stock, the reported 14 per cent baseline shortfall may reflect the launch conditions as well as the history-mean constant $c_k$, and may vary across vintages.

---

### 192. 'No response number typed' sits uneasily with stale-run caveats

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> and that arm’s GDP peak must equal the published class-table cell
to its printed precision (C-CT); in a surprise sequence the one-quarter
surprise must equal the announced one-quarter path (C-EQ-S).

**Feedback**:
The class-table generation and the C-CT check appear to support a narrower guarantee than ‘no response number in this paper is typed’. C-CT checks one monetary-shock GDP cell, and the stated generation process covers the class table and the regime table derived from it. This does not establish the provenance or currency of response figures reported elsewhere, including figures explicitly drawn from earlier runs or specifications.

---

### 193. Series inventory: audit flags also bear on ported coefficients

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Those flags describe the
reference’s estimators. The series the model of record reads, with their
sources, spans and readers, are those of the generated data dictionary.

**Feedback**:
The distinction between the archived input audit and the current data dictionary leaves one provenance question unresolved: which coefficients still used by the model of record, if any, were estimated using flagged inputs? The paper identifies inherited estimates in the shared belief core and the mining capacity block, among others, but does not establish which of those estimates are affected by the audit flags. The current-series inventory does not by itself trace that link.

---

### 194. Mining’s live target and backward forecast are conflated

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Mining investment (`AU_IB_M`) is the host whose whole target is of kind
`dl` (since row DB1.4 the stationary gap components of consumption,
employment, business investment and prices are `dl` too, §1.-754): its
level target `AU_IB_M_O` is a constant plus the commodity cash-flow term
(the world commodity price level times the non-rent share) plus
effective labour, and its single expectation forecasts the target’s
future changes; a short-run leg reads commodity-price growth.

**Feedback**:
The mining synopsis conflates the host’s single declared `dl` component with the narrower expression used by the backward expectation’s own-target loading. The declaration describes what is forecast (future changes), but does not identify exactly what enters that loading.

- Composite-target discussion and B62: The mining entry appears to identify the declared component with the input to its own-target loading in R0 and HY. In B62, the loading named for `AU_IB_M_O` multiplies a narrower commodity cash-flow expression: it excludes effective labour and the US-dollar cross-rate wedge and strips out the trade and slow commodity legs of the equilibrium real exchange rate. Permanent shifts in the omitted terms can therefore still affect the flow error correction without being cancelled by that loading.
- MINING synopsis, B63–B65: The cash-flow driver is incorrectly described as the world commodity price. B64–B65 use the Australian-dollar commodity price, which includes the real exchange rate. B63 uses growth in the same converted price in its short-run term and also includes a separate capital-stock adjustment, which the synopsis omits. The equations agree with the main text; it is the appendix prose that obscures the exchange-rate channel and leaves out the stock feedback.

Revise the composite-target discussion and the MINING synopsis to distinguish the single `dl` declaration from the narrower B62 input, naming the terms excluded from the own-target slot. In the synopsis, identify the Australian-dollar price as the driver of both the live cash-flow target and the short-run growth term, and describe the separate capital-stock adjustment.

---

### 195. Hours block: adoption rule applied unevenly across coefficients

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The momentum lag is calibrated at 0.40 (disclosure 35), and the growth leg
is calibrated at 0.231. Conditional on the calibrated speed, the hours
data give the lag 0.445 ($`t = 3.74`$) and the growth leg 0.327
($`t = 1.96`$), excluding 2020–21.

**Feedback**:
The hours block exposes an exception to the stated coefficient-selection policy. The conditional momentum-lag estimate of 0.445 clears the significance threshold, but the model uses 0.40. This is consistent with significance being necessary rather than sufficient for adoption, but the reported oscillation at a lag of 0.798 does not explain the choice of 0.40 over 0.445. For the growth leg, the reported $t = 1.96$ does not establish whether the unrounded statistic clears the threshold, and the basis for the 0.231 calibration is not evident in the block. The hours-per-worker slope is explicitly calibrated, not adopted as an estimate, but setting it at the sub-threshold Australian point estimate after rejecting the reference value shows that the stated fallback to the reference is not universal.

---

### 196. GDP-deflator pass-through does not measure the market-sector margin

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Fifth, on the
nominal layer, a VA-price rise passes about $`0.27`$ of itself to the
GDP deflator on impact and $`0.41`$ after, the rest showing as a
market-sector margin (disclosure 26). Sixth, the projection carries none
of the relative-price trends the history shows:

**Feedback**:
In the price-block limitations (disclosure 26), ‘the rest’ incorrectly suggests that the market-sector margin is the arithmetic complement of GDP-deflator pass-through. The margin compares residual nominal non-mining market value added with the sector’s output valued at the host price; the aggregate pass-through estimates of $0.27$ on impact and $0.41$ ‘after’ do not measure that difference. The price host anchors a behavioural markup, not the implicit deflator of residual nominal market value added. The two can diverge, so adjustment towards the host’s markup target does not establish convergence of the accounting labour share or market gross operating surplus.

Remove ‘the rest’, specify the horizon for the $0.41$ estimate, and clarify whether the margin response was measured separately from the two valuations. If it was, report its size and persistence under the standard shocks separately from GDP-deflator pass-through.

---

### 197. Reference-path terms in consumption and investment

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Several terms below are written in *gap form*: a term reads its object
less an exogenous reference that equals the realised object on history
and the object’s own no-shock path on the projection. Such a term is
zero on history and along the no-shock path, so it leaves the estimates,
the launch and the baseline unchanged and acts only on deviations from
the baseline.

**Feedback**:
The reference-path construction separates historical fit from the empirical support for some scenario responses. In consumption, deviations of the three constructed asset stocks affect projections but are zero on history; in non-mining investment, the capital-gap deviation enters on the same basis. The historical fits therefore cannot validate these marginal effects. The calibration evidence and any historical tests with references fixed before the episode need to be distinguished from fit obtained using references set to outturns.

---

### 198. Demand coefficients and quarterly identification

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Estimated freely it is 2.24, but most of that is the
mechanical link: dwelling investment is part of GDP, and the predicted
bias is about 1.5. On an output measure that excludes dwellings it is
wrong-signed (an instrumental-variables estimate of $`-4.45`$,
$`t = -3.2`$, excluding 2020–21) or, on the full sample, insignificant
($`-0.82`$); the carried value is close to ECB-BASE’s 0.227.

**Feedback**:
The reported demand regressions do not identify a common structural demand effect. The dwelling accelerator changes sign in the alternative instrumental-variables fit, whose identifying assumptions are not given here; excluding business investment from final demand removes direct accounting overlap, but not simultaneity, and the coefficient is significant only with the pandemic quarters included. Interpolated investment data also limit what native quarterly lag estimates can establish.

---

### 199. Symbol $d^{com}$ and the commodity normalisation change meaning across sections

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The first part, $`\theta_{rer,com}`$ (`au_theta_rer_com` $`= 0.214`$,
ported) on the log commodity trend less its sample mean
$`\bar p^{com}_{norm}`$ (`au_pcom_norm`), moves at once.

**Feedback**:
Section 6 centres the immediate commodity term at a launch value, whereas the equilibrium equation centres it at the sample mean. Unless these constants coincide or the mining expectation’s intercept offsets the difference, the two descriptions imply different expectation levels. The slow commodity and trade terms can still cancel exactly, so the discrepancy concerns the level remaining in the mining expectation, not the cancellation itself.

---

### 200. Scope of the capital-scaling benchmark

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The long-run properties are measured by a neutrality probe that runs
eighteen shocks and reads every object at $`T = 200`$, the only horizon
at which a row is scored, requiring that it be inside tolerance and
settled (unchanged to tolerance over the last 40 quarters). Four classes
of wall are scored and a fifth class is reported.

**Feedback**:
One-for-one scaling of every capital stock is a diagnostic benchmark, not a general neutrality restriction for home-only supply shocks that change relative prices and the user cost of capital.

- Supply-side disclosed limitations: The roughly nine per cent shortfall in non-mining business capital applies to permanent home-only supply shocks. The mechanism runs through the depreciation after a home-only shock, which changes the relative price of capital goods and hence the user cost. In R0, the stock passes the neutrality test when world demand rises alongside home population or efficiency.
- Long-run neutrality probe: Passing the tolerance and settlement checks at $T=200$ is evidence of reversion on the tested path. It does not establish exact long-run neutrality or robustness to the forward terminal condition.

Distinguish the home-only failures from the matched world-demand results when reporting the probe and summarising the limitations. Present one-for-one stock scaling as the probe’s benchmark, and distinguish the conditional capital response to a home-only shock from the evidence on homogeneity when foreign demand scales too.

---

### 201. Fiscal shock persistence set by a data-rejected speed

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> thus decays in the level at the root $`1-b_{0,g}=0.95`$, apart from
movements in the target. The class shock is scaled to 1 per cent of GDP
at its peak, a rise in $`G`$ of about 4.4 per cent.

**Feedback**:
Peak normalisation alone does not establish that the fiscal shocks behind the comparator bands are similarly persistent. With the spending target held fixed, the carried speed of $0.05$ gives the direct spending response a half-life of about 13.5 quarters; the reported Australian fit rejects that speed, and movements in the target can alter the actual path. Without comparable spending profiles or a persistence sensitivity, the peak responses cannot separate differences in fiscal transmission from differences in the path of spending.

---

### 202. Three different trend-growth constants in the public-capital chain

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Investment accumulates a perpetual-inventory
public-capital stock, written as the growth of the stock relative to the
exogenous trend-growth path $`\gamma^{qn}_t`$ (`AU_G_QNM`, per cent per
quarter):

**Feedback**:
Balanced growth in the public-capital chain depends on how $\gamma_g$, $\gamma_y$ and the projection path for $\gamma^{qn}_t$ are set. If aggregate potential grows at $\gamma_y/100$, public investment tends to grow at $\gamma_g/100$; if $\gamma^{qn}_t$ settles at a different rate from $\gamma_g$, the resulting capital-growth gap shifts non-market potential growth and hence the baseline government-consumption anchor. The reported common-drift result suggests numerical consistency, but the supplied equations do not establish how the three rates are aligned in the model of record.

---

### 203. Possible double counting of rents in headline CPI

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Core inflation in the CPI aggregate is $`\pi^{C}`$ less
these two legs, up to a residual, so the CPI, which carries its own
energy and food components, does not count them twice.

**Feedback**:
Headline CPI may count rental-price exposure twice: the dwelling value-added price enters both the separate rent component and the consumption deflator used as a proxy for core CPI.

- Consumer prices: The core calculation removes the direct food and energy terms but makes no corresponding adjustment for dwelling content. Holding the other price drivers fixed, the two routes imply a long-run CPI-level loading of about $0.065 + 0.695\times0.177 = 0.188$ on the dwelling price, rather than the explicit rent weight of $0.065$ alone. This is not a full-model elasticity, but it leaves unclear what non-rent CPI costs the dwelling-price loading in core is intended to capture.
- Equations B169–B172: B170 strips out the explicit food and energy terms but leaves the effect of the dwelling value-added price in B169’s error-correction target if `au_pc_wdw` is non-zero. B171 then combines core with the separate rent component, which B172 links to dwelling value-added inflation.

Please clarify, given the carried dwelling weight and how the consumption-deflator proxy is calibrated to CPI core, whether the two routes duplicate rental exposure or capture distinct costs, and what non-rent costs the core loading is intended to represent.

---

### 204. Fitted trends and projected adjustment speeds

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Because the target less dwelling
investment trends over the sample, and a fit with no trend reads that
trend as slow adjustment, the fit carries a linear trend in the target
gap as a regressor, as FR-BDF 2026 does; the trend is not part of the
model’s law, and the projection re-bases the target at the launch.

**Feedback**:
The adopted dwelling-investment and deflator adjustment speeds are conditional on trends used in estimation but not continued in projection. Launch rebasing can absorb a level difference, not a continuing slope, and the reported speeds are sensitive to these trend choices and to the import-price break date. This limits what the fits establish about projected error correction, separately from the directly estimated impact pass-through at the border.

---

### 205. Costs of omitting the external closure are understated

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The equilibrium carries no
public-absorption or private-demand term, which no model of the class
carries, and the gap no net-foreign-asset term (disclosures 92 and 98);
the cost is a small standing unemployment gap after a permanent shift in
public or private demand (disclosure 98).

**Feedback**:
The exchange-rate overview describes the standing unemployment gap but leaves out a separate consequence of the external closure: slow adjustment of net foreign assets. In R0 the net-foreign-asset ratio misses its tolerance at quarter 200 after six of eight temporary shocks, with a deviation of 3.8 points of the ratio after an appreciation. These misses are inside tolerance by quarter 400. They are distinct from the standing slack after permanent demand shifts and persist despite the net-foreign-asset feedback through consumption.

---

### 206. Adopting the import speed on a t-test against zero is fragile

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The unit long-run elasticity on the index, `au_m_abs` $`= 1`$, is
imposed as a theory target. A free levels regression on the weighted
index returns about $`1.10`$, but the block report notes that this
regression of one integrated log series on another gives a scale, not a
test.

**Feedback**:
The evidence for adopting the import adjustment speed is conditional on the imposed long-run target. The reported $t$-statistic of 3.59 clears the paper’s selection threshold, but the subsection does not establish that the full target gap is stationary. If the gap is integrated under the no-adjustment null, the conventional cutoff does not have its usual interpretation. The free levels slope of 1.10 does not resolve this, because it is not a test of the full target, which also contains relative prices and a cyclical term.

---

### 207. Export and import volume series marked as corrupt files

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> NAEXKP06AUQ189S$`^{b}`$ & AU export volume (OECD/FRED) &
`extended_dataset.csv` & (corrupt file) & SA$`^{b}`$\
NAEXKP07AUQ189S$`^{b}`$ & AU import volume (OECD/FRED) &
`extended_dataset.csv` & (corrupt file) & SA$`^{b}`$

**Feedback**:
The appendix appears to flag the OECD export and import volume entries as ‘(corrupt file)’ without indicating whether the build excludes them, replaces them with the listed ABS 5206 series, or uses them for part of the history. Because `extended_dataset.csv` is also listed for other inputs, it matters whether the flag concerns only these two series or the shared file.

---

### 208. Farm stock runs down independently of shipments

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The stock exists because the residual market sector would otherwise
absorb a harvest that is not exported in its quarter, lowering market
output in the harvest quarter; with the stock the harvest raises GDP by
the farm sector’s share and the run-down spreads the adjustment over
the following quarters.

**Feedback**:
The in-transit farm stock is not a literal measure of unshipped output. Section 4.5 specifies two distinct deductions: the farm content of current exports reduces net additions to the stock, while a fixed share of the lagged stock runs down each quarter independently of shipments, reducing inventory investment without a matching expenditure use.

- Section 4.5: If a later shipment exports the full farm content of an earlier harvest increase, the intervening mechanical run-down can leave a negative stock deviation and reduce inventories in the shipment quarter by more than the shipment alone would imply. Whether this occurs in the model depends on how farm exports respond to harvest shocks, a link the supply block does not establish.
- Model overview: It is incorrect to say the stock runs down as the harvest is exported. The separate run-down is 48 per cent of the lagged stock each quarter. The harvest-quarter cushioning is consistent with the equation: the unshipped harvest raises inventories and GDP in that quarter, delaying rather than eliminating the offset in residual market value added.
- Trade section: The statement that the stock is drawn down as exports catch up likewise conflates the shipment deduction with the separate quarterly run-down at `au_ags_d` $= 0.4805$. The stock can absorb the unshipped harvest on arrival without preventing later adjustment in residual market output.

Revise the overview and trade descriptions to distinguish the two deductions, and explain in Section 4.5 how they affect the paths of inventories and residual market output after a harvest. Keep the possibility of a negative stock deviation conditional on the farm export response.

---

### 209. More than one restriction is imposed against the data

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> One theory target is
imposed against Australian data that do not support it: the value-added
price as a markup over trend unit labour cost, with which the price is
not cointegrated (disclosure 60).

**Feedback**:
The overview singles out the value-added markup target, but the model also imposes zero drift on the world commodity-price trend despite a significant positive drift estimate. That is a balanced-growth restriction on an exogenous driver, not a second unsupported cointegrating target. The distinction matters because the commodity trend drives both the equilibrium exchange rate and mining investment.

---

### 210. The backward income forecast sits outside the belief VAR

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the backward regime R0, in which every
expectation is a belief-layer forecast and which is the forecasting and
scenario mode; full model-consistent expectations (MCE); and a hybrid
(HY) in which financial markets are forward-looking and behavioural
decisions are not.

**Feedback**:
The descriptions of R0 in ‘Four contributions’ and at the start of Section 3 overstate the scope of the belief VAR. In both R0 and HY, the income present value in the consumption target combines the lagged realised income ratio with a separate lagged permanent-income state, rather than reading the shared belief VAR. A sustained change in realised income can therefore reach the target without propagating through that VAR. Revise both descriptions to make this exception explicit, and clarify in Section 3 that MCE replaces the income forecast separately from the consumption host’s PAC expectation.

---

### 211. Nominal GDP imputes prices for omitted expenditure

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B406)
*\[long-run\]*`AU_EN_M = AU_M*exp((AU_P_STAR_L+AU_P_M_L+AU_PADJ_IMP)/100)`\
(B407)
*\[long-run\]*`AU_YEN = AU_YER*(AU_EN_X+AU_EN_IG+AU_EN_G+AU_EN_IH+AU_EN_C+AU_EN_IB-AU_EN_M)/(AU_X+AU_IG+AU_G+AU_IH+AU_HH_COR+AU_IB-AU_M)`\
(B408) *\[long-run\]*`AU_PGDP = AU_YEN/AU_YER`\

**Feedback**:
B407 implicitly values inventories, residual demand and the separate rent correction at the deflator of the included expenditure basket. Matching the included components to their ABS deflators does not establish that the resulting nominal GDP matches the ABS current-price aggregate. It is not clear whether that aggregate is independently benchmarked or whether the valuation convention leaves a historical discrepancy.

---

### 212. Reference's long-run user-cost pass-through now enters only in changes

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the user-cost leg is the reference’s long-run
user-cost pass-through divided by 100, the unit bridge from a per cent
rate to a log-fraction price change

**Feedback**:
The provenance describes the coefficient as a long-run user-cost pass-through, but in AUSPAC it multiplies $\Delta\hat r^K_t$. A permanent step in the user cost stops contributing directly once the change has passed, and the price target contains no direct user-cost term. The description therefore needs to distinguish the source of the coefficient from the effect it has in this specification; the unit conversion alone does not preserve a long-run level effect.

---

### 213. Two different causes given for non-mining capital shortfall

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> These are known long-run rows, disclosed and pinned open (disclosure083); removing the stock term
and the capital scale from the target one at a time attributes the
shortfall to the two together.

**Feedback**:
The investment section does not report the outcome of either individual switch-off, so it does not establish how the stock term and the CES capital scale together account for the non-mining capital shortfall. The supply section identifies the relative price of capital goods as a source of the higher user cost, which still enters the investment target through the belief component when the stock term is switched off.

---

### 214. NFA linearised around sample mean omits large level effects

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> On history the external accounts are ABS balance-of-payments data in per
cent of quarterly GDP: $`f_t`$ is net foreign assets less their sample
mean, its anchor their HP trend, and the trade and primary-income gaps
the seasonally adjusted balances less their HP trends.

**Feedback**:
The external account’s fixed dilution and net-interest coefficients omit two direct effects that can be first order at a non-zero inherited NFA position: changes in nominal GDP growth on the stock-to-GDP ratio, and changes in effective returns on existing external positions on net interest income. Nominal GDP still affects the flow ratios, and the stock has a separate exchange-rate revaluation term, so these channels are not absent altogether. The size of the omitted effects is not established here, which limits what the monetary and inflation-shock simulations can say about NFA.

---

### 215. Which response sign does the scoreboard test?

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> inflation is year-ended, in percentage points. A response is quoted as
its extremum over the probe’s window with the quarter of that extremum
(quarter 1 is the impact quarter), and as its *lead lobe* where a path
changes sign.

**Feedback**:
The D3 sign count is hard to interpret for responses that change sign: the section does not say whether it scores the lead lobe or the largest excursion, or whether the AUSPAC and comparator signs are taken over comparable windows. Fiscal business investment illustrates why this matters: it initially rises in line with the comparator, but the later fall is larger in R0 and HY.

---

### 216. Live rule's inflation gap omits the steady-state target

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> $`\hat{\imath}_t = 0.92\,\hat{\imath}_{t-1} + 0.0815\,(\pi_{t-1}-\pi^{tar}_{t-1}) - 0.0273\,u^{gap}_{t-1}`$,
on lagged gaps and with the inflation gap measured against the target
path

**Feedback**:
The live policy rule in Section 3 omits the steady-state inflation target from its displayed inflation gap. Since $\pi^{tar}_t$ is defined as a deviation from $\pi^{ss}$, the printed gap is 0.625 percentage points too high when inflation is on target. This conflicts with the correctly centred rule in the overview; it affects the implied level of the rate gap, not the reported long-run inflation gain.

---

### 217. GDP comparison horizons for the LR5 shocks

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A permanent one per cent rise in world demand leaves GDP
0.02 per cent below its no-shock path at quarter 200 in R0, and the
unemployment gap stands at $`+0.004`$ percentage points at 250 years
(disclosure 98); world demand is a demand shock, and the equilibrium
real exchange rate appreciates with it (disclosure 12). Its GDP response
sits below the comparator band of 0.105 to 0.21 per cent in all three
regimes, by between 0.06 and 0.13 percentage points (R0 at the horizon,
the forward regimes at their early peak of about $`+0.04`$ per cent).

**Feedback**:
The LR5 world-demand comparison does not establish that the GDP responses are below the peer band on a like-for-like basis. It reports quarter-200 GDP for R0 and early peaks for MCE and HY, without identifying the statistic underlying the peer band or establishing that the R0 endpoint is its corresponding extremum. Different dates are compatible with an extremum comparison, but a negative endpoint alone does not rule out an earlier R0 peak inside the band.

---

### 218. Optimal-control constraints and solution checks

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> where $`\pi^{gap}`$ is headline CPI inflation against the official
target, $`\mathrm{act}`$ the unemployment or output gap, and
$`\Delta i`$ the change in the cash rate, all annualised. An effective
lower bound on the cash rate and an unemployment floor can be imposed,
which makes the problem a bound-constrained quadratic programme.

**Feedback**:
In the multiplier approximation, an unemployment floor generally constrains a combination of policy controls, rather than placing a simple bound on one rate choice. In the levels model it is a non-linear path constraint. The loss also needs distinct units for rate terms and activity gaps. A plan that stops changing after multiplier updates does not by itself establish full-model feasibility or constrained optimality over the stated credible paths.

---

### 219. Okun-NAIRU 'degeneracy' argument is not demonstrated

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> An Okun-identified
NAIRU was degenerate, because the NAIRU re-enters potential through the
employment-rate margin in
<a href="#eq:dd_supply_els" data-reference-type="eqref"
data-reference="eq:dd_supply_els">[eq:dd_supply_els]</a>, so a NAIRU
identified from the output gap has no independent content.

**Feedback**:
The NAIRU's appearance in both the unemployment gap and potential output does not by itself make the Okun-based construction degenerate. With a fixed Okun slope and CES normalisation, the resulting equation can still determine the NAIRU locally unless the two terms' sensitivities to it cancel. The paper does not establish whether the reported degeneracy arose from that cancellation, weak joint identification of the slope and the NAIRU, or another feature of the specification that was tested.

---

### 220. Launch-anchoring rationale conflicts with exact replication of history

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Unemployment and
 the cash rate are scored launch-anchored (the observed value at the
origin plus the model’s forecast change) because the model’s own series
are not the observed ones on history; the raw levels are reported as
secondaries and do not change the conclusions.

**Feedback**:
It is unclear why launch anchoring changes the forecasts scored for unemployment and the cash rate. If the evaluated model’s launch levels equal the observations used for scoring, the anchored and raw forecasts coincide. The appendix evaluates an earlier specification, so the current model’s exact historical replication does not settle whether the distinction reflects an earlier launch discrepancy or a difference between the modelled and scored series.

---

### 221. Imposing zero commodity drift against a significant estimate

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The trend carries no drift: the data-estimated drift of about
one per cent a quarter was significant, but a relative price cannot grow
without bound on a balanced growth path, so the drift is imposed away on
that theory target and history is carried by permanent shocks to the
trend.

**Feedback**:
It is unclear whether the headline commodity-shock responses are sensitive to how the historical commodity trend is constructed. Absorbing the estimated drift into historical innovations need not affect the mining estimates if it leaves the trend and gap series unchanged. If the zero-drift restriction also affects the historical decomposition or the fitted companion dynamics, the likelihood profile with and without a trend in the investment target gap does not establish robustness to that choice.

---

### 222. Policy rule: smoothing estimate reported as 0.960 here, 0.9615 elsewhere

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The smoothing is calibrated: the Australian estimate,
0.960, gives a policy-rate path that is still well above baseline eight
years after a tightening and keeps consumption near its trough for a
decade (disclosure 33).

**Feedback**:
Sections 2 and 3 report an Australian smoothing estimate of 0.9615, whereas the policy section reports 0.9600 and attributes the same prolonged consumption response to that estimate. With the reported inflation weight of 0.0407, the two values imply long-run inflation responses of about 1.06 and 1.02, respectively. The policy section’s estimates are consistent with the calibrated rule’s gain of about 1.02, but it is unclear whether 0.9615 belongs to a different fit and which estimate was used in the simulation motivating the calibration.

---

### 223. Commodity consumption comparison uses different horizons

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A permanent 10 per cent rise in commodity prices raises consumption
by about $`1.01`$ per cent in R0, $`0.94`$ per cent in MCE and $`1.02`$
per cent in HY, with the peak after 20 to 30 years. That is inside the
one-sided band (at least $`+0.24`$), but about four times the
comparator’s figure, which refers to a five-year horizon: the public
share of the windfall is returned to households through the budget’s
transfers, and the larger long-run response is a stated property of the
model (disclosure 77).

**Feedback**:
The commodity-price comparison sets AUSPAC’s consumption peaks after 20–30 years against a peer response of $0.24$ per cent at five years. Both are useful benchmarks, but the comparison does not establish how AUSPAC performs at the same horizon.

- Household responses: after a permanent 10 per cent rise in commodity prices, the peaks of $+1.01$ per cent in R0, $+0.94$ per cent in MCE and $+1.02$ per cent in HY are about four times the peer figure. That ratio shows neither whether AUSPAC’s response is larger at five years nor how much the models’ long-run responses differ. It also does not identify how much of any difference is due to transfer recycling.
- Headline Properties: the consumption row does not identify the horizon mismatch. Its one-sided benchmark (‘above $0.24$’) cannot show how much more consumption rises at a common horizon.
- Trade and the Open Economy, Key responses: the peak of about $+1.0$ per cent clears the reported lower bound, but the ‘inside the band’ statement does not establish that AUSPAC clears it at year five.
- Household limitations (disclosures 76 and 77): the long-run response is conditional on the budget returning the public share of the windfall to households. The results do not isolate the contribution of those transfers from private dividends or changes in real purchasing power.

Label the horizons wherever the figures are compared and distinguish the later peaks from any five-year comparison, which would require AUSPAC’s response at year five. Describe transfer recycling as a channel in AUSPAC, not as an explanation of the reported fourfold ratio.

---

### 224. Exchange-rate belief partner does not follow the live AR(2)

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The exchange rate has a belief partner,
$`b^{s}_t = 0.775\, b^{s}_{t-1} + \varepsilon^{bs}_t`$ (`AU_BS_S_GAP`),
which an exchange-rate shock fires together with $`\varepsilon^s_t`$;

**Feedback**:
The partnered belief state shares the live exchange-rate gap’s persistence of 0.775 but omits the persistent premium through which the live shock enters. It therefore does not reproduce the premium-driven hump in the live response. Because this shadow state enters R0’s financial present values, the mismatch matters when interpreting regime comparisons, although the reported responses do not isolate its effect from other channels.

---

### 225. Paper roadmap conflates industry GVA and potential output

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Part II (Sections <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>
and <a href="#sec:dd_labour" data-reference-type="ref"
data-reference="sec:dd_labour">7</a>) covers supply and the labour
market: the five-way potential-output partition and the non-mining
technology, and employment, unemployment and the wage Phillips curve.

**Feedback**:
The Part II roadmap misidentifies the five-way industry split as a partition of potential output. The model of record partitions realised GVA and computes aggregate potential separately from a single CES function of total capital and trend effective labour. The bottom-up aggregation of branch potential growth rates belongs to the archived model.

---

### 226. Rate forecasts in the R0 exchange-rate sum

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The exchange-rate sum is the discounted sum, at $`0.92`$, of the
expected real interest-rate spread over the United States; it loads the
realised policy-rate gap at $`6.24`$ and the current US rate gap at
minus one.

**Feedback**:
In the R0 real-interest-rate spread discounted at $0.92$, the realised Australian policy-rate gap has a loading of about $+6.24$, while the current US rate gap has a loading of $-1$. The latter accounts for the current US rate, but does not by itself show whether the sum captures any persistence in an independent US rate innovation.

- Exchange-rate discussion: R0 updates the domestic input with the realised policy-rate gap each quarter, but the forecast from that input is belief-based, not the future path implied by the live Australian policy rule.
- Equation B450: the US output and inflation terms could account for future US rate movements predictable from those states. If the current US rate gap has predictive content beyond them because the US rule carries it forward independently, the discounted foreign leg would ordinarily include that continuation too. The passage does not show the US policy law or the mapping needed to tell whether it does.

Clarify how the US policy law maps into the R0 sum and whether it implies any continuation of an independent US rate innovation. Distinguish the realised rate inputs from the future paths forecast from them.

---

### 227. Reference block count and BK root count do not reconcile

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The order $`m=1`$ was used by the VA-price and consumption blocks and,
in the forward branch, both investment blocks; the same recursion
structure applied to each of the five blocks

**Feedback**:
The extract does not fully account for the archived reference’s forward structure. It names four blocks before referring to five recursions; employment appears to be the fifth from elsewhere in the paper. Even counting all five recursions, the three named financial present values and the income and unemployment present values gives ten identifiable forward objects, whereas the reported full-MCE diagnostic counts eleven. The objects listed in the extract therefore do not by themselves explain the reported count.

---

### 228. Fiscal semi-elasticity holds government net worth fixed

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> With these corrections the budget’s
long-run response to a 1 per cent output gap is about 0.44 per cent of
GDP, a little above the 0.3 to 0.4 usually quoted (disclosure 75).

**Feedback**:
The reported response of 0.44 per cent of GDP to a 1 per cent output gap is reproducible as a conditional semi-elasticity: transfers and personal income tax are allowed to settle, the transfer rule’s contemporaneous deficit feedback is active, and government net worth and interest are held fixed. Calling it the budget’s ‘long-run response’ is misleading: it is not the net-lending response after the debt rule has also adjusted the stock through its net-worth feedback.

Label the 0.44 figure as conditional and state what adjusts and what is held fixed. Qualify the comparison with the quoted 0.3–0.4 range: it depends on whether the benchmark is computed under an equivalent fiscal closure, including whether it incorporates contemporaneous deficit feedback.

---

### 229. Real rates use different inflation references across blocks

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B268) `AU_RKB_GAP = (AU_I_GAP*au_rkb_wcash+AU_I10Y_GAP*(1-au_rkb_wcash))*au_rkb_i10y+AU_RKB_GAP(-1)*au_rkb_ar_L1-au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF)

**Feedback**:
The business and household real-rate terms use different inflation references. The business user cost includes a Fisher adjustment for `AU_PIBAR` relative to `au_pi_ss + AU_PITAR_EFF`. In R0 and HY, the household equations instead subtract an expected inflation gap referenced to `AU_PIBAR` from `AU_I_GAP`, without that adjustment. These are distinct measures when the perceived anchor diverges from the effective target. That distinction matters for interpreting belief shocks, although it does not imply that household real rates are unchanged after such a shock.

---

### 230. Market Employment: scale of the Okun projection

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A VAR equation may read only that
VAR’s members, and the output gap is not one, so the companion’s forcing
is the unemployment gap mapped into an output gap by an Okun projection
$`\kappa_u`$ estimated on history (excluding 2020–21). Because the live
target reads the market sector’s gap, that projection is divided by the
market sector’s value-added weight, so the companion’s target moves as
far as the target the error correction closes on.

**Feedback**:
It is unclear which output gap the Okun projection was fitted to and whether the displayed $\kappa_u$ already incorporates the division by the market share. Dividing by 0.583 recovers the live target’s gap only if the fitted series is the share-weighted market demand gap, not the aggregate output gap or the unweighted market gap.

---

### 231. CPI comparisons use different horizons and measures

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> | 10% appreciation: GDP (%) | multi-sector DSGE $`-0.3`$; with housing $`\approx -0.6`$ | $`-1.32`$ / $`-1.32`$ / $`-1.30`$ |
| 10% appreciation: CPI inflation (pp) | multi-sector DSGE $`-0.4`$ annualised on impact; with housing $`\approx -0.8`$ | $`-0.94`$ / $`-1.09`$ / $`-0.94`$ (year-ended) |
| 10% appreciation: consumption and investment (%) | multi-sector DSGE: both rise ($`\approx +0.3`$ and $`+1.7`$ at Q6) | consumption $`-0.31`$ / $`-0.30`$ / $`-0.28`$; business $`-1.29`$ / $`-1.34`$ / $`-1.25`$ |

**Feedback**:
Table 18 appears to compare the multi-sector DSGE’s annualised impact CPI response to a ten per cent appreciation with AUSPAC’s year-ended extremum, without separately specifying the convention for the housing extension. The figures as presented do not establish that AUSPAC’s inflation response is larger than either DSGE model’s on a common basis. The monetary row likewise does not specify the peers’ inflation convention, so it is unclear whether the ‘about twice MARTIN’s’ comparison is like for like.

---

### 232. Iterative OLS: extracting the VAR forecast regressor

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> 3.  Evaluate the present-value resolvent
    $`PV_z = (I-\chi\Phi)^{-1}\chi\Phi`$ at the companion $`\Phi`$;
    extract the $`\mathcal{PV}_t(\Delta y^{*})`$ column.

4.  Subtract the structural PV terms — each at coefficient $`+1`$ for
    the demand-gap terms, or at $`-\sigma_{ces}`$ for user-cost terms —
    from the left-hand side.

**Feedback**:
Step 3 conflates the present-value matrix with the forecast series used in step 4. Under the column-state convention, if target growth is a state, its forecast loadings come from the corresponding row of $PV_z$, which is applied to the dated state vector. A column is appropriate only after transposing the loadings or assembling the evaluated forecasts by date. If the state contains the target level instead, the procedure also needs to account for differencing its forecasts.

---

### 233. The cost-push response does not isolate the dwelling real-rate channel

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> After a one-percentage-point cost-push shock to the
non-mining value-added price dwelling investment falls in every regime
($`-0.29`$, $`-0.54`$ and $`-0.29`$ per cent), because the real rate the
dwelling equations read is deflated by expected rather than realised
inflation.

**Feedback**:
Deflating the nominal rate by expected rather than realised inflation can limit a fall in the real rate after a cost-push shock, but that alone does not explain why dwelling investment falls in all three regimes ($-0.29$, $-0.54$ and $-0.29$ per cent).

- Across regimes, the reported investment responses do not show how the real-rate input moved relative to baseline or how much it contributed alongside activity and house prices.
- In MCE, expected and realised inflation can differ on impact if the shock is a surprise, but they coincide once the shock is known under perfect foresight. The dwelling host also forecasts the full target path, so the larger fall of 0.54 per cent does not establish how much is due to the inflation-timing convention.

Support the attribution by showing the real-rate paths and their contributions alongside those of activity and house prices, or by reporting a comparison that changes only the inflation measure. Without such evidence, qualify the explanation.

---

### 234. Business investment: stability of the reported ECM

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On
the non-mining (ex-mining) subsample, iterative OLS returns an ECM speed
$`b_0=1.606`$ (explosive, $`t=4.64`$), an implausibly large momentum lag
$`b_1=0.830`$, and a wrong-signed accelerator $`b_3=-0.828`$
($`t=-0.58`$, $`N=121`$), with $`R^2=0.183`$
(`results_business_inv_nm.txt`).

**Feedback**:
The reported ECM speed and momentum lag, taken on their own, imply damped oscillations rather than explosion: the complex roots have modulus $\sqrt{0.830}\approx0.911$. If ‘explosive’ refers to a root of the full non-mining specification, that root is not reported.

---

### 235. User cost: tax-wedge gain inconsistent with unit rate gain

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> $`a_{cg} = (1-\rho_r)(1-\delta) = 0.108`$; and $`a_{cit} = 0.386`$,
$`(1-\rho_r)`$ times the tax-wedge gain $`uc_{ss}/(1-\tau^{cit}_{ss})`$.

**Feedback**:
The claim that the user-cost gains reproduce the reference’s static Jorgenson coefficients cannot be checked from the gap equation alone. The underlying level formula, benchmark relative price and treatment of the tax wedge determine whether the unit funding-rate and Fisher gains, the capital-gain coefficient and the reported corporate-tax gain are derivatives of the same specification.

---

### 236. Quarterly benchmark for the VA price observable

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The Australian Bureau of Statistics publishes quarterly industry value
added in chain volumes only, so the model builds its own: annual
current-price industry value added (ABS 5204) is benchmarked to the
quarterly chain volumes (ABS 5206) by Denton’s method, with the
domestic-final-demand deflator as the within-year indicator, and the
market-sector deflator is current-price over chain-volume value added
for GVA less mining, agriculture, the non-market industries and
ownership of dwellings (`data/au_industry_deflators_q.csv`; the last
four quarters are extrapolated until the annual accounts catch up).

**Feedback**:
The construction of the quarterly non-mining market value-added deflator does not specify which movements the Denton adjustment preserves or how the annual nominal totals constrain the quarterly series. Benchmarking nominal flows against chain volumes multiplied by the domestic-final-demand deflator can be equivalent to benchmarking prices directly, but only with a corresponding objective and annual constraints. The specification matters because the resulting within-year price movements enter the PAC host’s inflation and markup-gap regressors.

---

### 237. Which model explains the unemployment launch swing?

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The first quarters’ unemployment move is the employment host’s momentum
term — about 0.8 times the launch quarter’s observed employment growth,
compounded by the output-growth leg and the belief expectation — while
the error correction towards the employment target pulls the other way
and the launch add-factor is an order of magnitude smaller (row DB4.2,
five historical launches).

**Feedback**:
The five-launch trace in the October forecast appendix is not clearly distinguished from the five-launch trace cited in Section 7. The two passages describe different momentum terms, so it is unclear whether the appendix supports the diagnosis for the current model.

- October forecast appendix (row DB4.2): the trace attributes the unemployment swing to momentum of about 0.8 times observed employment growth in the launch quarter, compounded by the output-growth leg and the belief expectation. Error correction pulls the other way, and the launch add-factor is an order of magnitude smaller. Is 0.8 the lag coefficient in an earlier build or a measured contribution from the decomposition?
- Section 7: the current host applies a coefficient of 0.40 to launch-quarter market total-hours growth in the first forecast quarter. The earlier trace does not establish the size of the current launch swing or how much of it is due to momentum rather than the other terms in the hours equation.

Identify the model build behind each trace and clarify whether these are separate decompositions. If the diagnosis is meant to apply to the current launch swing, cite the decomposition for the current market-hours equation.

---

### 238. Consumption’s income input is too broadly described

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The hosts then move expenditure. Consumption responds to disposable
income and its present value, to the real rate deflated by expected
inflation, and to three household balance-sheet stocks: net liquid
assets, which accumulate saving and pay and earn the effective loan and
deposit rates; illiquid financial assets, revalued when bond and equity
yields change; and housing, which moves with house prices.

**Feedback**:
The consumption target’s income term is the present value of real non-property income (after-tax labour income and transfers) relative to household potential. Net interest and mining dividends enter the target through net liquid assets in the household account, not through the income ratio or its present value. This distinction matters for tracing how monetary tightening and commodity-price windfalls affect consumption.

- **Transmission Channels:** ‘Disposable income and its present value’ overstates the income channel by presenting disposable income itself as a separate input alongside its present value.
- **Relation to the Feature Reference:** ‘Actual disposable income’ misidentifies the income term and blurs the distinction between it and the balance-sheet stocks listed alongside it.

In both passages, describe the income input as the present value of real non-property income relative to household potential, and identify net liquid assets as the route for net interest and mining dividends.

---

### 239. Sensitivity to the post-2021 house-price splice

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> House-price data are spliced: the ABS 6416 Residential Property Price
Index for the weighted average of eight capital cities
(series `A83728455L`) provides the level from 2003:Q3 to 2021:Q4, when
the ABS discontinued the quarterly RPPI. After 2021 the series is
extended on the growth of the ABS 6432 mean price of residential
dwellings (`A83728647F`).

**Feedback**:
Linking growth rates at the switch from the ABS 6416 Residential Property Price Index (`A83728455L`) to the ABS 6432 mean dwelling price (`A83728647F`) avoids a level jump due solely to different index bases, but does not establish that the two measures track the same price changes. The mean can move with the mix of dwellings as well as with prices, so the extension may not measure the same concept as the earlier index.

The house-price law retains the post-2021 observations and includes a trend term ending at the 2003 splice, but the reported estimates do not show how sensitive the fitted dynamics are to the later switch. The extension also feeds into the launch values of the house-price gap and its momentum. Please show how sensitive both the estimated dynamics and those launch values are to the change in measure.

---

### 240. Nominal and fuel conversions rely on unstated de-drifting conventions

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the US-dollar level at the total real exchange rate with the US-dollar
cross-rate wedge, re-expressed on the de-drifted domestic price, with a
launch constant $`k_{fuel}`$ (`au_m9b_lvl`); the oil price is converted
identically. A rise in the foreign price level, which the nominal rate
absorbs, therefore leaves the Australian-dollar fuel price, and with it
GDP and consumption, unchanged (disclosure 58).

**Feedback**:
The stated fuel-price invariance needs a qualification about what the foreign price shock moves. The competitiveness conversion offsets a rise in $pcm^f$ through $e_t$, but the fuel equation does not read $e_t$ and would pass through a rise in $p_t^{fuel,usd}$, other inputs held fixed. The paper does not say whether that fuel input is normalised to exclude the general foreign price movement or is simply held fixed for the shock in question. Likewise, because $c_t$ removes domestic target inflation, interpreting $e_t$ as a nominal path under a change in the inflation target depends on how $pcm^f$ is normalised or how the nominal path is recovered.

---

### 241. 'Every variable observed' at launch vs extrapolated series

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The residuals are inverted on 1996:Q4–2026:Q2, the longest span on which
every model variable is observed, and the baseline is launched at the
last observed quarter, 2026:Q2. Quarterly mining and non-mining business
investment are temporal disaggregations of ABS 5204’s annual investment
by industry (GFCF by Industry, Table 64), by the proportional Denton
method with ABS 5625 (Private New Capital Expenditure) as the quarterly
indicator.

**Feedback**:
The residual-inversion window is a span of complete model histories, not one in which every series is directly observed at quarterly frequency. The non-mining value-added price is extrapolated over its final four quarters, sectoral investment is temporally disaggregated, capital stocks between benchmarks are constructed, and the household balance-sheet states are model-generated. The distinction matters at launch, where extrapolated values help set initial conditions, and for the investment anchor tests, which are conditional on the constructed quarterly history.

---

### 242. Linearised mining capital law uses a BGP investment–capital ratio

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> Mining capital is carried in growth form for the
capacity chain: the de-drifted growth rate
$`\Delta\tilde k^\mathrm{m}_t`$ (`AU_DLN_KM`) is the perpetual-inventory
law linearised around the mining balanced-growth path,

**Feedback**:
The mining capital law fixes the investment loading at its balanced-growth value of about $0.021$, whereas the exact law’s local loading is $I_t/K_t$. If that ratio differs materially from the benchmark along the no-shock path while investment responds, the timing or size of the mining-capacity response could differ under exact accumulation. The reported 14 per cent gap between investment and its target does not establish that the investment–capital ratio is away from its benchmark, and the extract does not quantify the approximation error in the commodity simulation.

---

### 243. Overview assigns all regimes to the backward file

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Second, a builder assembles the
estimated equations, the hand-written national-accounts identities and
the expectation terms Dynare’s PAC machinery mints into a single
simulation model, `auspac/model/consumption_joint.mod`, which is what
every regime, probe, scenario and forecast solves.

**Feedback**:
The overview identifies `consumption_joint.mod` as the file every regime solves. It is the R0 simulation file and the source for HY and MCE, which solve separate generated files with different expectation equations.

---

### 244. Dwelling VA deflator's undisclosed wage leg breaks relative-price neutrality

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B60) `AU_PI_Q_DW = diff(AU_PQ_NM_CYC)+au_rho_pdw*(AU_PI_Q_DW(-1)-diff(AU_PQ_NM_CYC(-1)))+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW`\
(B61) `AU_P_QDW_LEVEL = AU_PI_Q_DW+AU_P_QDW_LEVEL(-1)`

**Feedback**:
B60 includes a wage-inflation term not mentioned in the dwelling-deflator description. If `au_phi_w_pdw` is non-zero and a shock leaves a non-zero cumulative productivity-adjusted wage-inflation gap, the inflation differential can return to zero while the dwelling-to-market VA price ratio remains shifted. The extract does not establish whether the coefficient is active or whether the neutrality probe checks this price ratio.

---

### 245. Phillips-row leg dropped although VA deflator is in the database

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> One leg is dropped: the reference’s
Phillips row also read the non-mining value-added deflator’s inflation,
which the model of record’s database does not carry, so the anchor’s
loading in

**Feedback**:
The stated data reason for dropping non-mining value-added inflation from the belief Phillips row is unclear: Section 8 describes constructing that inflation series for the price host. It is not clear whether the missing input is the specific series used in the archived companion or whether the constructed series is unsuitable for that role. Dropping the regressor without refitting also leaves a ported specification, not an estimate of the reduced row; the effect of that change on the belief forecasts is not reported in the extract.

---

### 246. Unsupported claim that monetary unemployment is a lower bound

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Unemployment rises by about 0.12 percentage points in R0 and HY and 0.20
in MCE, inside the band, R0 only just; a monetary unemployment path is
best read as a lower bound (disclosure 1).

**Feedback**:
The basis and scope of the lower-bound interpretation are unclear from the reported results. Being near the lower edge of the class band does not establish that the model understates the unemployment effect of a tightening. It is also unclear whether the qualification applies to R0 and HY or to all three regimes.

---

### 247. End-of-sample Trend series used as model inputs

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A2304223T$`^{c}`$ & Ownership transfer costs (GFCF), Trend & 5206,
`abs_5206_vol.xlsx` col 12 & $`\Delta\log`$ (import ECM) &
Trend$`^{c}`$

**Feedback**:
It is unclear how much the model’s estimates and launch values depend on ABS Trend observations. The appendix appears to use Trend inputs for the import error-correction model and for some household ratios. The implications depend on which observations enter the build, how any pandemic-period gaps are handled, and whether the deposit-to-income ratio combines an original balance-sheet stock with Trend income before the launch moments are calculated.

---

### 248. Feature-reference summary overstates what the belief layer keeps

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> It keeps the insulated belief
VAR with every coefficient, the closed-form belief present values of the
financial objects, the discount factors ($`0.98`$ for the PAC hosts and
$`0.95`$ for permanent income) and the one-lead MCE recursion.

**Feedback**:
The retention claim is too broad. The shared belief core is ported, but the paper also says that the Phillips row drops the non-mining deflator term, leaving only the import-price term’s loading on the inflation anchor. The financial present values retain their closed-form belief architecture, not their exact specification: both now read the realised policy-rate gap, and the exchange-rate sum uses a discounted real-rate differential rather than the reference’s nominal differential.

---

### 249. Domestic price input to the competitor index

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> - *The exchange rate.* The nominal exchange rate is the RBA nominal
  trade-weighted index, and the foreign competitor price is the
  trading-partner price level that, with it, makes up the RBA real
  trade-weighted index.

**Feedback**:
The data description does not establish whether the competitor-price series is a separately sourced foreign price index or a price ratio recovered from the two trade-weighted indices. Those indices alone identify only the foreign-to-Australian price ratio; recovering a foreign price index from them requires the matching Australian price series. The distinction matters for reproducing the level and growth regressors in the import-price equation.

---

### 250. Standing baseline gaps do enter deviation responses

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the constant sets mining’s share of investment on the balanced path, and
on the capital law’s own ratio it moved several class responses, so it
is kept and the standing gap disclosed (disclosure0105). Scenarios
publish deviations from the no-shock path, so these levels do not enter
them.

**Feedback**:
Reporting deviations removes the standing target gaps from the reported figures, but it does not make the responses independent of the baseline. The paper reports that changing the mining capital-gap constant moved several class responses. The no-shock mining share also weights the mining component of the percentage response of total business investment, which matters when interpreting the mining-led commodity-price response.

---

### 251. Fiscal investment may be scored on different parts of the response

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> <td style="text-align: left;">Business investment (%)</td>
<td style="text-align: left;"><span class="math inline">0.58</span> to
<span class="math inline">1.32</span></td>
<td style="text-align: right;"><span
class="math inline">−0.88</span></td>

**Feedback**:
The fiscal business-investment comparison appears to score the late R0 and HY troughs against a positive peer band for the early rise. Unless the peer figures are the largest movements in either direction over comparable horizons, this comparison does not establish that crowding-out dominates in AUSPAC but not in the peer models.

- Table 13 reports the later R0 and HY troughs ($-0.88$ and $-0.97$ per cent) against a band of $+0.58$ to $+1.32$ per cent. All three regimes initially show crowding-in, with investment rising by about 0.6 per cent in the first quarter, near the band’s lower edge. The sign contrast reflects which part of the response dominates, not whether investment initially rises.
- The investment section describes the band as scoring the early rise. MCE’s early peak of $+0.70$ per cent in quarter 3 is inside the band, but the reported figures do not establish whether the early R0 and HY peaks are inside it. The larger R0 and HY declines around quarters 21–23 are informative in their own right, but counting them as misses in the aggregate score requires a like-for-like comparison.

Clarify whether the peer figures are early peaks or the largest movements in either direction, and over what horizons. Compare the same statistic across the three regimes and the peers, and revise the flags and aggregate score if they mix early peaks with late troughs.

---

### 252. Income anchor: potential output drives the R0 target in transition

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The income ratio is non-property income relative to household potential,
the output the anchor adds back, which is the form of FR-BDF, ECB-BASE
and ECB-MC: in each the output that divides the ratio is the output
added back, so the long-run target is actual household income
(disclosure 76).

**Feedback**:
Household potential cancels from the income component of the R0 and HY consumption target in the long run, but not during adjustment. Holding non-property income and effective labour fixed, a step in log household potential passes about 41 per cent through to the target in the following quarter, after the smoother's first update. Since capital accumulation moves potential after a commodity shock, this is a separate transitional channel from income and transfers. Its contribution to the reported consumption response is not established.

---

### 253. Zeroed export short-run legs depart from stated coefficient rule

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Both legs are zero:
the foreign-cycle leg `au_x_us` is imposed at zero because its estimate
is not significant ($`t = 1.86`$), and the short-run exchange-rate leg
`au_x_fx` is zero, so the exchange rate reaches non-resource exports
through the target alone.

**Feedback**:
It is unclear whether setting `au_x_us` and `au_x_fx` to zero preserves the feature reference’s coefficients or constitutes an exception to the stated fallback rule. The $t = 1.86$ reported for `au_x_us` explains why the Australian estimate was not adopted, but does not establish that zero was the reference value. The extract does not give the reference value or the basis for the zero restriction on `au_x_fx`. That restriction removes the separate exchange-rate gap term, not the contemporaneous response through the change in the export target.

---

### 254. Imports ECM fit keeps the pandemic quarters other blocks exclude

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The speed `au_ecm_pac_m` $`= 0.1515`$ and the lag
`au_m_pac_L1` $`= 0.1455`$ are estimated jointly by OLS in the
equation’s form over 1995Q1–2026Q2 ($`T = 124`$) and adopted under the
project’s rule ($`|t| \ge 1.96`$ against zero)

**Feedback**:
The sensitivity of the adopted import adjustment speed and lag to 2020–21 is unknown. The reported sample appears to include those quarters, with no pandemic controls described. The lag’s $t$-statistic of 2.21 is close to the adoption threshold, and the estimated speed is more than three times the carried alternative. The reported fit does not show whether either adoption decision would change if those quarters were excluded or controlled for.

---

### 255. Cyclical public hiring lowers market potential

**Importance**: Major
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> measured from a reference path $`\bar{s}^{mkt}_t`$ that equals the
realised share on history and the no-shock share on a projection. The
term is therefore zero on history and on the baseline, and labour drawn
into the other sectors by a shock lowers market potential.

**Feedback**:
Fiscal scenarios reduce the labour input to non-mining market potential when non-market employment rises, regardless of how much cyclical unemployment is available. This reallocation enters market potential with a lag and raises measured market slack pressure for a given level of market output. Its contribution to the reported fiscal inflation and policy-rate responses is unclear, as is how sensitive those responses are to allowing public hires to draw on cyclical slack without reducing the market sector’s potential labour input.

---

### 256. Mislabelled loading on the ten-year yield

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The user cost’s loading on the ten-year rate, which
carries the business-investment response, is calibrated (`au_rkb_i10y`),
and we do not tune it toward the comparator.

**Feedback**:
The term-premium comparison incorrectly describes `au_rkb_i10y` as a separately calibrated loading on the ten-year yield. It is the coefficient on the blended funding rate, imposed at $a_i=1-\rho_r$ to give unit long-run pass-through from that blend. The ten-year share is separately calibrated through `au_rkb_wcash`, so the direct impact loading on the yield is $0.109\times0.75\approx0.082$.

Correct the attribution and distinguish the transmission channel from the size of the response. The loading shows how the shock reaches the user cost, but does not by itself explain why investment responds so strongly: the change in user cost enters both the investment target’s belief component and its capital-stock term.

---

### 257. Units of the financial-wealth revaluation loadings unclear

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> with
the equity and bond loadings $`v_e = -0.23128`$ and $`v_b = -0.08938`$
(`au_fw_ve`, `au_fw_vb`) of ECB-MC’s household financial wealth
(disclosure 50)

**Feedback**:
The unit conversion in the illiquid-asset revaluation law is not explicit. Changes in the yield gaps, stated in per cent per quarter, enter a bracket with log-fraction income changes and no visible conversion factor. The coefficients may already incorporate the conversion, but their stated provenance does not establish the implied fractional revaluation per annualised percentage point.

---

### 258. Exchange-rate shock: why appreciation deepens

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A ten per cent real appreciation lowers GDP by $`1.32`$ per cent in R0
and MCE and $`1.30`$ per cent in HY, inside the band of $`-0.30`$ to
$`-1.42`$. The gap law’s persistence carries the appreciation to about
twelve per cent in the second quarter before it decays.

**Feedback**:
The explanation for the second-quarter peak conflates persistence in the exchange-rate gap with persistence in the risk premium. The gap’s own lag coefficient of 0.775 carries part of the impact appreciation forward but cannot deepen it on its own. The overview attributes the deepening to the persistent risk premium that carries the shock, though other feedbacks may also contribute. This matters because the shock is normalised on impact, not at its peak.

---

### 259. Market demand: mining growth in the drift adjustment

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B325) `AU_Q_NM_DEM_L = AU_Q_NM_DEM_L(-1)+au_w_c*((AU_DLN_C-AU_G_QNM/100)*au_m_cnr+au_s_crent*AU_K_DW_USE*(au_m_crent-au_m_cnr))+au_w_ib*au_m_ib*(diff(log(AU_IB))-AU_G_QNM/100-diff(log(AU_IB_M))*au_w_ib_m)+au_w_ib*diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom+(diff(log(AU_IH))-AU_G_QNM/100)*au_w_ih*au_m_ih+(diff(log(AU_G))-AU_G_QNM/100)*au_w_gc*au_m_g+(diff(log(AU_IG))-AU_G_QNM/100)*au_w_gi*au_m_gi+au_w_x*((diff(log(AU_X))-AU_G_QNM/100)*au_m_xoth+au_w_x_res*AU_X_RES_USE*(au_m_xres-au_m_xoth)+AU_X_AG_USE*au_w_x_ag_val*(au_m_xag-au_m_xoth))-au_w_m*au_phi_msub*(diff(log(AU_M))-AU_G_QNM/100-(AU_IAD*au_w_m_ne+AU_IAD_E*au_w_m_e))-AU_YHAT_NM_DEM(-1)*au_theta_dem+au_w_qn_nm*AU_G_QNM/100`

**Feedback**:
B325 subtracts the common drift from aggregate investment growth but uses raw mining investment growth to adjust for domestic content. If the two content weights differ, this adds a recurring increment to the accumulator even when both investment series grow at the common rate. It is unclear whether that increment is part of the intended trend or is offset before the construction, goods and services tilts are reported.

---

### 260. Balanced-growth drift is not common to all hosts

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The trend components share one real drift, the sum of labour-augmenting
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

**Feedback**:
The overview presents effective-labour growth as common to all PAC target trends. The market-hours target follows trend market hours, without the efficiency term, and the value-added price target has a nominal drift. The reported probe covers potential output, GDP and expenditure components, not those two hosts.

---

### 261. Speed calibrations lean on fits the paper elsewhere calls void

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> market hours’ at 0.30, inside the native estimate’s
confidence interval; and the value-added price’s at FR-BDF’s 0.05, which
the slower native estimate rejects

**Feedback**:
It is unclear whether the native fits used to assess the market-hours and value-added price speeds re-mint the PAC expectation loadings and growth-neutrality correction as the speed varies. If those terms are held fixed, the reported interval and rejection apply to the conditional regressions, not to comparisons between fully re-minted PAC specifications.

---

### 262. Sign convention for the real-wage measure and the markup gap conflicts

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> | $`\mathit{rw}_t`$ | `AU_RW_L` | real wage measure: the price target less the market value-added price, minus the markup gap (log deviation) |

**Feedback**:
The labour notation table appears to use the convention that $o_t-p_t$ is the negative of the markup gap, whereas the prices section calls $o_t-p_t$ the markup gap itself. Both sections define `AU_RW_L` with the same sign; the inconsistency is in the label. The claim that activating the real-wage leg would raise desired hours after a cost push also depends on the sign of $a_{rw}$: a rise in $p_t$ at a fixed target lowers $o_t-p_t$, so it raises desired hours through the lagged leg only if $a_{rw}<0$.

---

### 263. Monetary GDP trough timing is overstated

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The model’s monetary transmission lies inside the Australian suite on
output and at its deeper end among the point models on inflation. Its
GDP trough of $`-0.31`$ to $`-0.34`$ per cent is shallower than MARTIN’s
and the DSGE models’, inside the survey’s range of a quarter to one per
cent, and arrives in quarters 8 to 10, within the one to two years the
survey reports.

**Feedback**:
The claim that all three AUSPAC GDP troughs occur within two years is incorrect. Counting the impact quarter as quarter 1, the troughs occur in Q8 in MCE, Q9 in R0 and Q10 in HY, so HY’s trough comes more than two years after impact. The reported falls of 0.31 to 0.34 per cent are within the survey’s magnitude range of a quarter to one per cent, but the survey’s wording ‘after one to two years’ does not itself establish a range of trough dates. State the trough quarters under the same impact-quarter convention and separate the agreement in magnitudes from the timing comparison: on the quarter labels reported in Table 18, AUSPAC’s troughs appear later than those of the individual Australian models listed.

---

### 264. Cointegration evidence for wage and price sides looks contradictory

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> On the value-added price history the price and trend
unit labour cost are not cointegrated, with the unit vector imposed or
for the pure markup; the markup swings over decades with the non-mining
labour share

**Feedback**:
It is unclear what the reported support for wage-side real-wage correction establishes about the markup gap. The labour section defines `AU_RW_L` as the adjusted markup gap with the opposite sign and describes wage-side terms in both its change and its level. Evidence for the change term would not establish cointegration. For the level term, the relevant details are which gap was tested, under what specification, and whether the test supports cointegration or only a coefficient conditional on imposing the relation.

---

### 265. Indirect effects on resource exports

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> *Exchange-rate appreciation.* The class table sets the shock to a 10 per
cent appreciation on impact; the premium’s persistence deepens it to
about 12.3 per cent in the second quarter in every regime. Exports fall
about 1.1 per cent, outside the class band and about 1.1 percentage
points short of its near edge, because only non-resource exports respond
to the exchange rate, through the competitiveness term of their target
at the estimated elasticity and speed; resource exports follow capacity
and farm exports follow farm output.

**Feedback**:
The trade-response narratives treat the absence of a direct effect on resource exports as if it ruled out an indirect one. An appreciation lowers the Australian-dollar commodity price in the mining-investment target and can depress mining investment, lowering mining capacity and resource exports with a lag.

- Exchange-rate appreciation: Only non-resource exports respond directly through competitiveness. That does not mean the aggregate export trough reflects only the non-resource response: resource exports follow mining capacity, which the appreciation can also affect.
- World demand: Resource exports have no direct world-demand response, but the appreciation of about 0.57 per cent through the FEER leg can affect them via the same lagged channel. The reported aggregate responses do not show how much this channel contributes or how much of the GDP response is attributable to the exchange-rate offset.

Qualify both passages as statements about direct effects and trace the lagged resource-export channel without assigning it a magnitude the reported responses do not establish.

---

### 266. Unemployment 'identity' carries an estimated coefficient

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Participation responds to lagged slack as a
discouraged-worker effect ($`\rho_{lfp} = 0.85`$,
$`\alpha_{lfp,u} = -0.15`$, $`\phi_{lfp} = 0.5`$, all ported;
$`\phi_{lfp}`$ was estimated in the reference).

**Feedback**:
The scope of the unemployment accounting identity depends on how the participation state maps into the labour force. In simulation, where the residual is zero, the equation is exact for an implied labour force with $\ln LF_t^{\mathrm{model}}=n_t^s+0.5\,\widehat{\mathrm{lfp}}_t$. The paper does not establish whether that mapping follows from the construction of the participation gap or is an estimated behavioural restriction, a distinction that matters when interpreting the discouraged-worker contribution to simulated unemployment.

---

### 267. Public investment: momentum falls below the adoption cutoff

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> with $`c_{ig}`$ a launch normalisation. Both speeds are estimated by OLS
in the equation’s own form on Australian data ($`T=126`$): $`b_{ig}`$ =
`au_b_ig` $`=0.435`$ ($`t=4.97`$) and $`\rho_{ig}`$ = `au_rho_ig`
$`=-0.137`$ ($`t=-1.55`$). The fit carries a linear trend in the target
gap, which is significant ($`t=4.53`$; it moves the target 2.29 per cent
a year over the sample) and is left out of the simulated law; without it
the trend is read as slow adjustment and the fitted speed falls to
0.072. The reference’s calibrated momentum is rejected ($`t=-11.16`$
against it), and its pair of complex roots becomes two real roots, 0.64
and $`-0.21`$.

**Feedback**:
The public-investment law appears to carry the Australian momentum estimate of $-0.137$, although its reported $|t|=1.55$ falls below the stated adoption cutoff of 1.96. The reported roots are consistent with using that estimate, but the separate rejection of the reference value does not establish whether $-0.137$ is a calibration or an exception to the adoption rule.

---

### 268. Government deflator: productivity offset conflicts with history and wage label

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> The offset is imposed against the
history: over 1993 to 2026 the non-market price outran the market price,
and the law’s residual averages $`+0.208`$ per cent a quarter on history

**Feedback**:
The government-deflator law removes the historical tendency for non-market prices to rise faster than market prices once the projection settles. The paper discloses the average residual of about 0.21 percentage points per quarter, but does not quantify what omitting that drift implies for projected nominal public spending and debt. The wage input is explicitly a smoothed economy-wide series, so the historical residual does not by itself identify a public-sector wage or productivity effect.

---

### 269. Netting non-market output does not imply a permanent income loss

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Government spending is not netted from
it, as in FR-BDF and ECB-BASE: netting government’s own (non-market)
output would make a temporary rise in government spending a permanent
income loss, and Australian data do not support it (disclosure 23).

**Feedback**:
The stated permanent income loss does not follow from netting non-market output from household potential income in the equations shown. If the same netted $Y^P$ enters both the income anchor and the income ratio, a temporary fall in $Y^P$ changes the consumption target during adjustment, but the effect fades as the income smoother catches up. The loss vanishes if household potential income and non-market output both return to their no-shock paths.

Clarify whether ‘permanent’ means a loss in the long-run limit or one that persists over the simulation horizon. If you mean a long-run loss, identify the separate mechanism or different netting specification that sustains it; otherwise, describe the effect as transitional.

---

### 270. Sensitivity to household wealth propensities is unclear

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> | $`\gamma_n,\ \gamma_f,\ \gamma_h`$ | `au_hh_gn`, `au_hh_gi`, `au_hh_gh` | 0.0095 each | calibrated at the wealth sensitivity of the net-worth term (the RBA panel values fail the forward checks) |

**Feedback**:
The forward commodity-price check explains why the larger panel-implied wealth propensities were not adopted, but it does not show how much the chosen calibration changes the consumption responses.

- Consumption coefficient table: The common propensity of 0.0095 appears to be anchored to a net-worth coefficient that is itself weakly identified. The forward commodity response was still moving at the test horizon, but that does not establish how sensitive the monetary or commodity-price consumption responses are to the calibration, including in R0, which has no terminal condition.
- Household limitations: Describing 0.0095 as ‘about a quarter’ of the panel-implied values is misleading: it is about 27 per cent of the financial-stock value but about 40 per cent of the housing value. The reported reason for rejecting the larger values is slow adjustment in net liquid assets after a commodity-price shock. That check does not establish whether the headline monetary responses are sensitive to the lower housing or illiquid-financial-asset propensities.

Report the two ratios separately and clarify what is known about the sensitivity of consumption to these calibrations, distinguishing the housing and illiquid-financial-asset propensities from the slow net-liquid-asset adjustment.

---

### 271. Slack re-expression matches only one partial derivative of the reference

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the reference’s present value loads the current gap at
0.0633, against 0.02, the weight $`1-\beta_w`$, here, so `au_w_kappa`
$`= 917.03`$ is the reference’s coefficient times $`0.0633/0.02`$. The
direct slope $`\kappa_w(1-\beta_w)/100 \approx 0.183`$ per cent per
quarter of wage growth per percentage point of the unemployment gap
therefore reproduces the reference’s own wage response to unemployment.

**Feedback**:
The rescaling matches the reference’s direct wage-growth loading on the unemployment-gap state, not its dynamic wage response to a shock. The lagged-gap rule drops the other state loadings in the reference’s present value, including the direct policy-rate channel identified in this subsection. The coefficient match alone does not establish that the two specifications generate the same wage path.

---

### 272. Transmission: the capital-goods price in user cost

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> and the user
cost of capital, which reads a cost of funds weighted between the cash
rate and the ten-year rate, net of anchored inflation, with a risk
premium, the expected capital gain and the company-tax gap, and enters
the business-investment target both directly and through the gap between
the capital stock and its desired level.

**Feedback**:
The transmission overview omits the relative price of capital goods from the user cost. Its level enters separately from expected capital gains and explains why non-mining capital falls short of one-for-one scaling after permanent domestic supply shocks when world demand is unchanged.

---

### 273. Unit bridges on slack terms in the h_t law look inverted

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The coefficients are $`\phi_h = 0.334`$,
$`a_{w} = 0.4367`$, $`a_{y} = 0.043`$, $`a_{i} = -0.021`$,
$`a_{\pi} = 0.007`$ and $`a_{u} = -0.021`$ (`au_pq_hat_*`); the GST
loading

**Feedback**:
The scaling of the two slack coefficients in the $h_t$ equation is not reconciled with the paper’s unit convention. As written, a 1 per cent non-mining output gap contributes 0.00043 percentage points to $h_t$, and a 1 percentage point unemployment gap contributes −0.00021 percentage points, compared with 0.4367 percentage points for a 1 percentage point wage-inflation gap. Whether these are the intended relative sensitivities depends on the units in which the ported coefficients were defined; the missing or explicit factors of 100 alone do not establish a scaling error.

---

### 274. Class bands appear inconsistent with the comparators said to span them

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Year-ended CPI inflation, $`-0.20`$ points in R0, lies at
the deep end of ECB-(RE)BASE’s range of $`-0.10`$ to $`-0.22`$ and well
beyond FR-BDF 2026’s $`-0.05`$.

**Feedback**:
The abstract’s comparison with the range of peer inflation responses appears broader than the class band supports. All three AUSPAC responses fall below the reported CPI band of $-0.157$ to $-0.054$ percentage points, but R0 and HY lie within the $-0.22$ to $-0.10$ range reported for ECB-(RE)BASE in the overlay. The overlay’s deepest consumption response likewise appears to fall outside the consumption band. Unless the bands use a different set of variants or a different response definition, it is unclear why those overlay values do not enter the bands.

---

### 275. Employment scenarios and the launch swing

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The no-shock projection nevertheless
carries a launch swing in the unemployment gap, which an exact
term-by-term trace at five historical launches attributes to the host’s
momentum term, which carries the launch quarter’s observed growth of
hours forward at the lag coefficient; the add-factor is an order of
magnitude smaller, and the hat’s kind *dl* halves the swing (disclosures
6 and 36). Scenarios publish deviations from the no-shock path, so the
swing does not enter them.

**Feedback**:
Subtracting the no-shock path removes the common launch swing from the reported scenario, but does not establish that it leaves the unemployment response unchanged. If a shock changes neither participation nor the NAIRU, the exact unemployment identity still converts a given proportional employment change into percentage points using the baseline employment rate. The trace attributes the swing on the baseline; it does not show how much inherited hours momentum affects the scenario response.

---

### 276. Overlay business-investment trough attributed to R0 is the HY figure

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> lies inside ECB-(RE)BASE’s range of $`-0.12`$ to $`-0.36`$ and beyond
FR-BDF 2026’s $`-0.17`$; business investment ($`-1.39`$ per cent at
quarter 15 in R0 on the overlay) is about twice FR-BDF 2026’s $`-0.71`$

**Feedback**:
The monetary overlay reports a quarter-15 business-investment trough of $-1.39$ per cent in R0, but the class-table results and the business-investment section give $-1.34$ per cent for R0 and $-1.39$ per cent for HY, both at quarter 15. If ‘on the overlay’ denotes a separate R0 run, that distinction is not apparent from the description of the standard monetary experiment. Either figure supports the comparison of roughly twice the benchmark.

---

### 277. Mining price elasticity and commodity scenarios

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> $`s_{rent}`$ (`au_s_rent_m`) is the share of mining
gross operating surplus that is resource rent to the fixed factor,
$`\theta_{cf}`$ (`au_ibm_cf_load`) is the target’s loading on the
remaining quasi-rent, and the unit elasticity on effective labour
(`au_ibm_leff`) is imposed, as in the reference, so mining capital
deepens with the labour input on the balanced growth path. The product
$`\theta_{cf}(1-s_{rent}) = 0.9949`$ is the target’s elasticity to the
Australian-dollar commodity price.

**Feedback**:
The equation stipulates a mining target elasticity of 0.9949, but a constant average resource-rent share does not by itself justify scaling a log-price coefficient by that share. That interpretation requires a restriction on the marginal allocation of price gains. Separately, the Chinese activity coefficient cannot be identified from a history in which its regressor is zero; its provenance matters for interpreting China-driven scenarios.

---

### 278. Dwelling user cost: target effect versus investment response

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> target’s user cost: FR-BDF, ECB-BASE and ECB-MC carry a real
lending-rate user cost in the target, and on Australian data in
ECB-BASE’s form the user cost enters at $`-1.30`$ on its level
(Newey–West $`t = -1.37`$), so the pair is calibrated at
$`(4/100)\times(-1.2968)\times(1-0.699)`$ to carry $`-1.30`$ per cent of
dwelling investment in the long run per sustained percentage point of
the real cash rate (disclosure 80).

**Feedback**:
The calibration gives a long-run effect of about $-1.30$ per cent on the dwelling-investment target per sustained percentage-point rise in the annualised real cash rate, holding sector gaps, the dwelling stock and other drivers fixed. It is not the long-run response of investment itself. In MCE, if only the stock is allowed to adjust, the host’s other contributions are unchanged and the paths return to common growth, investment and the stock move proportionately. The stock feedback then attenuates the investment response to about $-1.30/(1+1.5)=-0.52$ per cent. Label the $-1.30$ per cent figure as the fixed-stock target semi-elasticity and distinguish both conditional effects from the full-model long-run response, which depends on how the other drivers adjust.

---

### 279. Defence of the 4 per cent appreciation leans on its own calibration

**Importance**: Major
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> It is the size
that the internal-balance calibration of the slower part requires, and
it matches the levels regression on Australian data while sitting below
the Reserve Bank’s published long-run elasticities.

**Feedback**:
The calibration explains why the model produces a roughly 4 per cent long-run appreciation, but the empirical support is harder to assess from the information shown. It is unclear whether the levels regression establishes a stable long-run relationship after accounting for the series’ time-series properties, or whether the Reserve Bank benchmarks use the same exchange-rate and commodity-price measures. Those distinctions matter if the benchmarks are meant to validate the size of the response independently of the calibration.

---

### 280. Different labour inputs in the CES terms

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The bracket is the constant-elasticity-of-substitution
(CES) term of non-mining market potential
(Section <a href="#sec:dd_supply" data-reference-type="ref"
data-reference="sec:dd_supply">4</a>), evaluated on last quarter’s
stock: $`\sigma`$ (`au_ces_sigma`) is the elasticity of substitution
between capital and labour, $`\alpha`$ (`au_ces_alpha`) the capital
weight and $`\kappa_0`$ (`au_ces_kl0_nm`) the normalisation of the
capital–labour ratio. With it the target scales on output, as FR-BDF and
ECB-BASE scale desired capital, rather than on labour alone, which
carries no capital.

**Feedback**:
The non-mining investment trend reuses the functional form of the capital term in non-mining market potential, but evaluates it using aggregate effective labour rather than market-share-adjusted effective labour. The two inputs coincide on the no-shock path. If a shock reallocates employment across sectors and moves the market employment share away from its reference path, the share adjustment enters sectoral potential directly but does not enter the investment trend’s CES term directly.

Please make this distinction in both the business investment overview and the explanation of the CES bracket in the investment target.

---

### 281. Public capital: status of the inventory approximation

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Investment accumulates a perpetual-inventory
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
capital cost share

**Feedback**:
The public-capital recursion is a growth-rate approximation to perpetual inventory, not an exact change of variables. For large public-investment changes, cumulating the modelled growth rates need not recover the stock implied by the exact inventory identity, which matters when interpreting the response of non-market potential.

---

### 282. State count and 'full matrix' claim do not match the table

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Each loaded between 20 and 23 lagged states, spanning
the four cyclical sector gaps ($`\hat{y}^{nm}`$, $`\hat{q}^m`$,
$`\hat{y}^{nmk}`$, $`\hat{y}^{dw}`$), the belief policy-rate, inflation,
unemployment, US-gap and FX states, the price legs ($`\pi^Q`$,
$`\pi^m`$, $`\Delta\ln p^{com}`$)

**Feedback**:
The archived h-vector table does not appear to account for the stated 20–23 states per vector. Excluding the constant, the housing, employment and mining columns appear to have 14, 15 and 15 numbered state slots respectively, even counting entries printed as zero. Adding the four omitted anchor slots that the notes explicitly declare zero still leaves those columns below 20. The prose also names import-price inflation $\pi^m$, but the table does not appear to identify its loading or say that it is zero. It is therefore unclear whether the stated range refers to companion dimension or to the slots in the reported coefficient vectors.

---

### 283. Net-worth route for house prices may be inert in simulation

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> House prices reach the rest of the model through three routes: the
capital-gains leg of the dwelling host, the housing stock in the
household account
<a href="#eq:dd_households_wealth" data-reference-type="eqref"
data-reference="eq:dd_households_wealth">[eq:dd_households_wealth]</a>,
which they revalue, and the net-worth gap in the fiscal block.

**Feedback**:
It is unclear whether the fiscal-block net-worth gap provides a third transmission route for house-price shocks. The consumption target reads only its no-shock reference path in simulations, so transmission beyond the two documented routes requires another equation to use the live gap.

---

### 284. House-price speed identified off trends absent from the simulated law

**Importance**: Minor
**Category**: Substance
**Fix effort**: Needs new work
**Status**: [Pending]

**Quote**:
> Its persistence and error-correction speed are
estimated on Australian data (1995 on, without 2020–21, $`T = 118`$),
with a constant, a linear trend and a trend that stops in 2003Q3 as
regressors of the fit only, the method used for the dwelling host; the
reference’s speed of 0.184 is rejected ($`t = -2.78`$).

**Feedback**:
The estimated house-price adjustment speed and the rejection of 0.184 are conditional on a trend break dated at the BIS–ABS index splice. Controlling for that splice is reasonable, but it is unclear how sensitive the speed is to its treatment or how well the conditional estimate carries over to the simulated law, which omits the trend terms and retains the ported user-cost and stamp-duty equilibrium.

---

### 285. Unclear search window for forward-regime extrema

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Peak or trough over the simulation horizon; MCE is the class table’s PF
column. Source: `auspac/probes/class_table_report.txt`, run of
2026-12-01.

#### The policy-rate shock.

A one-quarter 100 basis point rise lowers GDP by about 0.32 per cent in
R0, 0.31 in MCE and 0.34 in HY at the trough, inside the band, with
consumption, business investment and dwelling investment inside theirs.

**Feedback**:
Table 13’s note appears to conflate the simulation horizon with the search window for peaks and troughs. The overview says the class table searches quarters 1–160 for MCE and HY, although both are solved to quarter 200, and uses the full horizon for R0. Table 13 cites the same report, but its note does not distinguish these windows.

---

### 286. Non-mining stock shortfall vs zero market gap and exact market output

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> When world demand rises together with home population
or efficiency, the stock passes. GDP, potential output, the total
capital stock, investment and employment meet their requirements on
every arm, and the gaps return to zero.

**Feedback**:
It is unclear whether the claim that the gaps return to zero includes the share-weighted non-mining market demand gap. On the home-only efficiency arm, non-mining output rises by 1.00 per cent and the capital stock by about 0.91 per cent, but the sector’s potential also depends on its effective-labour share. Those figures alone do not establish whether the market demand gap closes or merely lies within the probe’s tolerance.

---

### 287. Consumption expectations: dl levels do act outside the EC term

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The three stationary components — the
rate gap, the inflation gap and the income ratio — are of *kind dl*:
their expectations forecast the components’ future *changes*, so the
error correction on the full target is the only place a component’s
level acts.

**Feedback**:
In R0 and HY, a kind-dl expectation forecasts future changes, but the forecast still depends on current or lagged levels: the income term, for example, has a minted loading of $-0.0257$ on $yh_{t-1}$ before the add-ons. The distinction matters when a shock leaves a persistent shift that the belief law forecasts will unwind. The income add-ons address this for income; it is not clear whether the weighted rate and inflation expectations leave any corresponding residual contribution to consumption growth after the permanent shocks.

---

### 288. Identities: GST gap applied to all nominal consumption

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> `AU_TLS_N = AU_XR_TLS*(AU_EN_C*(au_tlsp_cnr+AU_C_RENT_K*(au_tlsp_crent-au_tlsp_cnr)/AU_HH_COR)+AU_EN_IB*au_tlsp_ibx+AU_EN_IH*au_tlsp_ih+AU_EN_G*au_tlsp_gc+AU_EN_IG*au_tlsp_gi+AU_EN_X*au_tlsp_x+AU_PGDP*AU_IV_L*au_tlsp_inv)+AU_TAU_GST_GAP*AU_EN_C`

**Feedback**:
The GST term in (B431) applies the gap to all of `AU_EN_C`, without the rent split used for the input–output tax term. This can be consistent if `AU_TAU_GST_GAP` is an effective rate on the same consumption aggregate. The extract does not establish whether it is, or whether the consumption deflator uses a consistent base. If a GST scenario raises nominal product taxes without a corresponding increase in nominal expenditure, the difference lowers residual market value added and operating surplus, other things equal.

---

### 289. Kind dl: the sign check is specific to the companion

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A one-component
check makes the sign mechanical: for a mean-reverting component the
minted own-loading is positive under `ll` and negative under `dl`, and
the ratio of the expectation part to the error-correction part has the
sign of that loading. Kind `dl` is the PAC logic of a level target whose
expectation forecasts the target’s changes, and it removes the double
count. Every gap component in the model is of that kind, and the
own-loadings in
Table <a href="#tab:dd_expectations_hvec" data-reference-type="ref"
data-reference="tab:dd_expectations_hvec">[tab:dd_expectations_hvec]</a>
are all negative, as the kind requires.

**Feedback**:
The scalar sign check does not establish that `dl` requires a negative own-loading in a multivariate belief VAR. The reported own-loadings appear to be negative for AUSPAC’s particular companions; forecasting changes rather than levels does not impose that sign.

---

### 290. Exports: where farm output enters the target

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Non-resource exports (`AU_X_NR`) error-correct on their gap to a target
driven by world demand, the real exchange rate and agricultural output;
resource exports are capacity-set from mining capital; the terms of
trade enter through the commodity-price block.

**Feedback**:
The agricultural-output channel into the non-resource export target is not traceable in the equations shown. B176 does not explicitly read `AU_Q_AG`, and the definition of `AU_XNR_TR` is not supplied here. B180 shows a direct link from `AU_Q_AG` to the separate farm export target, not to the non-resource target. It remains unclear whether `AU_XNR_TR` carries the stated link or whether farm output affects non-resource exports only through indirect feedback.

---

### 291. Cite Svensson for base drift and distinguish the FR-BDF and EMMA mechanisms

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Inflation is therefore
anchored by the perceived target: it returns to target even with the
policy rule switched off, while the price level keeps the shift a shock
leaves, the base drift of FR-BDF and EMMA (disclosure 17).

**Feedback**:
Consider citing Lars E.O. Svensson’s Price Level Targeting vs. Inflation Targeting: A Free Lunch? for the distinction between inflation returning to target and the price level returning to its previous path. Then report the result with the policy rule switched off as an AUSPAC finding. Lemoine et al.’s FR-BDF ties the long-run domestic value-added price level to external prices and the exchange rate, while Bullen et al.’s EMMA explicitly requires a monetary policy rule to stabilise inflation in the long run. Neither is a direct precedent for the combined AUSPAC result as stated. ([nber.org](https://www.nber.org/papers/w5719))

---

### 292. US real-rate rationale depends on the horizon

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> with $`\beta_{us}`$ = `au_beta_i_us` $`=0.2108`$ estimated in the rule’s
own form on the federal funds rate (126 quarters from 1995Q1, Newey–West
$`t=6.78`$) and $`\alpha_{us}`$ = `au_alpha_i_us` $`=1.5`$ imposed at
the Taylor principle; the regression’s inflation weight ($`-0.085`$,
$`t=-0.78`$) supports neither that value nor the reference’s 0.5, under
which the US real rate fell when US inflation rose (disclosure 99).

**Feedback**:
The rationale for raising the US inflation coefficient from 0.5 to 1.5 depends on the response being compared. For an isolated inflation innovation, the lagged rule leaves the impact US real-rate response negative under either coefficient, although the discounted sum entering the forward exchange-rate block switches sign. The real-rate response to a sustained inflation-gap increase also switches sign once policy has adjusted. The passage does not identify which experiment underlies the reported fall.

---

### 293. Consumption: Income forecast correction across lags

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The income component’s expectation $`pe^{yh}_t`$ is minted, like the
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

**Feedback**:
The reported coefficient sum verifies that the R0 and HY income forecast corrections offset the minted term after a permanent income shift has fully passed through to the smoother. It does not verify how the correction treats temporary income movements or the transition after a permanent shift: the four lagged inputs differ along those paths, and the discussion does not give the individual weights or their mapping from the PAC forecast.

---

### 294. Wage slack: t = 1.96 meets the stated adoption rule

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> In the wage block, the slack coefficient is the
reference’s re-expressed on the simulated regressor rather than an
Australian estimate adopted by the rule, the wage–price form with no
wage-side correction is imposed against the data (disclosure 60)

**Feedback**:
The reported wage-slack statistic of $t=1.96$ does not show whether the estimate fell short of the stated $|t|\geq 1.96$ threshold. The unrounded statistic may be just below the cutoff, as the text indicates. If it is at or above the cutoff, the estimate clears the significance screen, even if there are other grounds for retaining the reference slope.

---

### 295. Overstated claim that R0 mining would 'ignore' equilibrium-rate moves

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A permanent move in the trade term or the
slower commodity part therefore reaches mining investment through the
error correction in every regime, as effective labour and the cross rate
do; if the slot read the whole equilibrium rate it would cancel that
pull in R0 and HY, and mining investment there would ignore those moves
while MCE’s responded.

**Feedback**:
Reading the whole equilibrium exchange rate in the R0 and HY expectation slot would cancel the flow error-correction channel for the trade term and the slower commodity component, not eliminate their effect on mining investment. The stock-adjustment term still reads the full target with coefficient $b^{\mathrm{m}}_4=0.0544$, and changes in the Australian-dollar commodity price still enter the short-run leg. The equations establish a loss of one transmission channel, not the size of the resulting difference from MCE.

---

### 296. Native speed comparison relies on standard inference without cointegration

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The block’s native fit,
at about half that value, differs from it at the 5 per cent level, so
the calibration makes prices adjust faster to the markup target than the
Australian data alone would.

**Feedback**:
The native estimate of about $0.025$ is a comparison conditional on fitting the markup error-correction specification, not evidence that the data identify a positive adjustment speed. The reported test against $0.05$ answers a different question from a test of no error correction. Given the reported lack of cointegration evidence, the claim that the data imply slower adjustment should be limited to the imposed specification.

---

### 297. Resource-debt tracker ignores interest, growth and the stabiliser

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B228) `AU_REV_RES_GAP = 100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0)`\
(B229) `AU_GOV_DEBT_RES = AU_GOV_DEBT_RES(-1)-AU_REV_RES_GAP`

**Feedback**:
Despite its name, `AU_GOV_DEBT_RES` in B229 is a signed cumulative sum of resource-revenue gaps measured against each period’s GDP, not an outstanding debt-to-GDP ratio. It includes neither interest nor the stabiliser’s return of the windfall to households; those enter the separate resource sub-account in B223–B225. A sustained non-zero revenue gap therefore makes B229 trend even if the fiscal stock stabilises. The extract does not establish whether B229 is diagnostic only or is used elsewhere.

---

### 298. Data inventory: HP or linear house-price gap?

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> A83728455L & RPPI weighted avg. eight capital cities & 6416,
`abs_6416_rppi.csv` col 9 & log level, HP gap, spliced pre-2003 & Orig.\
A83728647F & Mean price of residential dwellings & 6432,
`abs_6432_643201.xlsx` col 37 & chain-linked with RPPI (post-2021) &
Orig.\

**Feedback**:
The housing inventory appears to list an HP gap for the residential property price index, whereas Section 5 defines the modelled house-price gap as the CPI-deflated log index less a linear trend. If both gaps are constructed, the inventory does not distinguish the HP series from the gap used to fit and initialise the house-price equation.

---

### 299. Supply provenance: units of the reference slope

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The non-market gap law is estimated by ordinary
least squares with Newey–West standard errors on 126 quarters: its
persistence is 0.136 ($`t = 1.06`$) and its loading on the lagged market
demand gap $`-0.256`$, which rejects the reference’s $`+0.12`$
($`t = -2.89`$) but is not significant against zero ($`t = -1.97`$); we
adopt it under a rule fixed before the estimate.

**Feedback**:
The anchor test for the non-market gap law appears to test whether the slope on the share-weighted market demand gap equals the literal reference value of $+0.12$. It is unclear whether the archived live equation used the same regressor scale. If the archived gap differs only by being unweighted, the equivalent null is $0.12/0.583 \approx 0.206$. The distinction affects the interpretation of the reported test, although this rescaling would not reverse the rejection.

---

### 300. NFA term may double-count household saving

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Its propensity
$`a_{nfa} = 0.0197`$ (`au_c_nfa`) is the stock propensity 0.0095
rescaled from non-property income to GDP, so households treat net
foreign assets as part of one private net-worth aggregate, as AUS-M
does.

**Feedback**:
The wealth interpretation of the net foreign asset term depends on how it overlaps with the household stocks. The target applies the rescaled household-stock propensity to the national net foreign asset gap, without showing how much of that position is attributable to households or already reflected in their financial claims. Saving can move both variables, but that alone does not demonstrate double counting. The term’s role in external closure is clear; its interpretation as additional household net worth is not established by the accounts shown here.

---

### 301. Export responses fall short of band in nearly every shock

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> as the rule follows the larger inflation response. Exports fall $`0.08`$
to $`0.10`$ per cent against a band of $`-0.28`$ to $`-0.83`$, with the
real exchange rate appreciating $`0.49`$ to $`0.60`$ per cent.

**Feedback**:
Table 17 appears to show a recurring export undershoot: for every shock with an export band, the reported response is smaller in magnitude than the class range in all three regimes. The appreciation after the spending shock helps explain the direction of that export response, but not why it is small relative to the class. Capacity-set resource exports could help explain the pattern, although the reported aggregate extrema do not establish a common mechanism or identify an exchange-rate elasticity.

---

### 302. Mining utilisation reads only the US gap

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Utilisation does not respond to the commodity-price
gap in the short run ($`\psi_{qm} = 0`$, supply-constrained) but is
rationed by world activity ($`\psi_{qm,wd} = 0.1987`$,
$`\rho_{qm} = 0.6352`$).

**Feedback**:
Mining utilisation has only one direct activity driver: the lagged US output gap. A China-specific slowdown can move commodity prices and mining investment, but not utilisation directly; the resulting change in mining capital reaches capacity only after a time-to-build lag. This limits what the model can say about the near-term mining volume response to a China-specific demand shock, even if the US gap is a reasonable proxy for the common global cycle.

---

### 303. Production closure: how mining output reaches GDP

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> where $`T^{LS}_t`$ (`AU_TLS`) is taxes less subsidies on products, built
from input–output tax contents of each expenditure component, and
$`SD_t`$ (`AU_SD`) is the statistical discrepancy, which is data on
history and zero on the projection. Production and expenditure GDP
therefore agree exactly on any projection, the cycle in market value
added is the cycle in demand net of the supply-determined sectors, and
mining output reaches GDP through its capacity rather than through a
second demand channel.

**Feedback**:
The residual identity reconciles the two measures of GDP; it does not determine how GDP responds to higher mining capacity. With expenditure and the other terms fixed, additional mining output reduces non-mining market value added one for one. The expenditure-side link comes from capacity-set resource exports and the mining inventory buffer, which nets domestic and export uses out of mining output.

---

### 304. Resource-export pass-through likely reflects measurement simultaneity

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Its two speeds are estimated on Australian data by OLS without a
constant on 126 quarterly observations: the impact pass-through is
`au_xres_a` $`= 0.8822`$ ($`t = 16.57`$) and the error-correction speed
is `au_ecm_xres` $`= 0.7222`$ ($`t = 7.76`$).

**Feedback**:
The resource-export regression estimates historical adjustment to an accounting target built from contemporaneous mining output and other uses, but it does not separately identify the shipment response to an exogenous increase in mining capacity. Its large $t$-statistics do not distinguish capacity-led adjustment from common production and shipment shocks. This matters for the simulated timing of resource exports and the mining inventory buffer, even though the long-run allocation is set by the target identity.

---

### 305. W3e: Which commodity price defines the elasticity?

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The same arm
reports, without a wall, that the long-run elasticity of mining
investment to the commodity price is about 0.59 at quarter 190, against
an imposed elasticity close to one: its error correction is slow, and
the transition is incomplete at that horizon by construction.

**Feedback**:
The comparison of the quarter-190 elasticity of 0.59 with the near-unit coefficient does not by itself establish incomplete adjustment. The coefficient applies to the mining investment target’s response to the Australian-dollar commodity price. If 0.59 is measured against the world-price shock, it also reflects the exchange-rate appreciation; even with the same price denominator, the comparison needs to distinguish the investment response from the target response on that path.

---

### 306. Dwelling deflator speed: no-trend fit despite paper's own bias argument

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> a VA weight of $`0.9626`$ and its speed calibrated at $`0.07`$ because
none is identified ($`-0.005`$, $`t = -0.71`$, in the unrestricted fit).
FR-BDF and ECB-MC carry a time trend in this target; the model carries
the same trend in the law’s residual on history.

**Feedback**:
The evidence that the dwelling-investment deflator’s error-correction speed is unidentified depends on how the fit treats any trend in the target gap. The reported estimate of $-0.005$ ($t=-0.71$) does not specify whether the fit allowed for such a trend. If the gap trended and the fit omitted it, the paper’s own analysis of the other deflators suggests that the near-zero estimate may reflect the specification rather than weak adjustment.

---

### 307. Units doctrine contradicted by coefficients that embed bridges

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> and the unemployment gap
is 100 times a fraction-class employment gap. An implicit rescaling
inside a coefficient is the seam that produced repeated factor-of-100
errors in this project’s history and is not permitted.

**Feedback**:
The stated rule that cross-class conversions appear explicitly in the equation does not match two documented cases: the VA-price user-cost coefficient incorporates a division by 100, and the dwelling real-rate coefficient incorporates $4/100$. Both conversions are disclosed, so the issue is the scope of the audit rule, not a demonstrated scaling error. The business-investment user-cost ratio is different: its numerator and denominator use the same rate units.

---

### 308. House prices: equilibrium versus sustained-rate response

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> so house-price inflation has momentum ($`\rho_{ph} = 0.5050`$), falls
with the real policy rate ($`\alpha_{ph,r} = -0.47`$), rises with a
shortage of dwellings per head ($`\alpha_{ph,hd} = 0.5246`$) and closes
the gap to an equilibrium ($`\lambda_{ph} = 0.1129`$) that capitalises a
smoothed real rate, the housing user cost ($`\theta_{uc} = 4`$,
$`\rho_{uc} = 0.95`$), and the stamp-duty gap ($`\theta_{stamp} = 2`$).

**Feedback**:
The stated house-price equilibrium is the error-correction target, not necessarily the level at which the price gap settles. Holding the dwelling shortage and stamp duty fixed, a sustained rise in the real policy-rate gap lowers the settled price gap by about twice as much as the capitalisation coefficient alone implies: the conditional coefficient is $-4-0.47/0.1129\approx-8.16$, rather than $-4$. A persistent dwelling shortage likewise shifts the settled price away from the target.

---

### 309. Lineage: mining capacity and aggregate potential

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Second, the equilibrium real exchange rate
follows the commodity-price trend, alongside a trade term in world
demand relative to home supply, while the cyclical gap adjusts toward
FR-BDF’s discounted real-interest differential and carries a
commodity-cycle leg, so that a permanent terms-of-trade gain leaves a
durable real appreciation and raises potential through mining capacity.

**Feedback**:
The last clause conflates two supply channels. Mining investment raises aggregate potential through the mining capital stock, which enters total capital in the CES. The separate time-to-build capacity state drives mining output and resource export volumes; it does not enter aggregate potential directly.

---

### 310. Consumption deflator: basis for full GST pass-through

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The GST enters twice: its short-run pass-through
$`a^{sr}_{gst} = 0.399`$ is estimated on the GST rate with the 2000Q3
step ($`t = 3.58`$), quasi-differenced at the own lag, and its long-run
pass-through $`a^{lr}_{gst}`$ is imposed at one, because the budget
books the whole gap on nominal consumption.

**Feedback**:
Booking the full GST-rate gap on nominal consumption does not determine how much of a GST change consumers pay through higher prices. Unit long-run pass-through in the consumption-deflator target is a separate pricing assumption; the estimate using the 2000Q3 step applies only to the short-run term.

---

### 311. Commodity trend displacement and growth impulse are conflated

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The second,
$`pc_t`$ (`AU_PCIB_L`), smooths the change of the commodity trend since
the launch, $`d^{com}_t`$ (`AU_PCDV_L`, zero on history), at
`au_pcib_rho` $`= 0.944`$, a three-year half-life, with loading
`au_pcib_theta` $`= 0.1856`$.

**Feedback**:
The slow commodity term in the equilibrium real exchange rate smooths the cumulative change in the commodity-price trend since launch, not a quarterly growth impulse. A permanent step in the trend changes the cumulative displacement without directly moving the growth impulse, so the two states are not interchangeable.

- Equilibrium exchange rate and Business Investment: $d^{com}_t$ is used for both the cumulative trend displacement (`AU_PCDV_L`) and the stationary growth impulse (`AU_DPCOM`). The Commodity prices subsection already denotes the latter by $\Delta p^{com,c}_t$.
- Mining investment: the phrase ‘smoothed change of the commodity trend’ can be read as a smoothed quarterly growth rate. Equations B459–B460 instead show that `AU_PCIB_L` smooths the cumulative displacement. A permanent level shift therefore survives the filter and contributes the full $0.1856$ to the long-run exchange-rate elasticity, consistent with the reported total of about $0.40$. The ambiguity is in the description, not in the equations or the reported elasticity.

Use distinct symbols for the two states and describe `AU_PCIB_L` consistently as smoothing the cumulative displacement of the commodity-price trend since launch.

---

### 312. Non-market employment and government purchases

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Government
employment therefore follows non-market output, which follows government
demand: a government-consumption shock hires public-sector staff in the
quarter it lands. That channel carries a large part of the model’s
fiscal unemployment impact and has no counterpart in the comparator
models’ government shocks (disclosure 15).

**Feedback**:
The model’s direct hiring effect is an increase in non-market industry employment, not necessarily an increase in public payrolls. Likewise, the wage share used in the deflator is for non-market value added, not government purchases. The paper acknowledges the latter mismatch; the reported public-price residual makes it relevant when interpreting nominal fiscal projections.

---

### 313. Scope of expectations in the financial block

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> None of the three is a PAC host. Apart from the exchange rate’s present
values of the rate spread
(Section <a href="#sec:dd_trade_fx" data-reference-type="ref"
data-reference="sec:dd_trade_fx">9.4</a>), expectations enter these
blocks in one place, the ten-year yield, which reads a present value of
the policy rate in R0 — the current policy-rate gap and the belief VAR’s
other states — and the model-consistent policy-rate path in the forward
regimes

**Feedback**:
The claim that expectations enter only through the ten-year yield and the exchange-rate spread is too broad. The business user cost also includes a separate expected capital-gain term. Its backward-looking smoothing rule is unchanged across regimes, although the relative capital-goods price that feeds it can differ.

---

### 314. Rees, Smith and Hall estimate a sizeable mining investment response

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The mining sector that drives the terms of
trade is largely foreign-owned (about 70 per cent in the model’s
accounts) and import-heavy in its capital build-out, which makes it
near-insensitive to domestic interest rates.

**Feedback**:
Consider qualifying the claim in light of Rees, Smith and Hall’s A Multi‐sector Model of the Australian Economy. In their estimated model, a monetary tightening that raises the cash rate by 100 basis points on impact reduces resource investment by about 3 per cent at its trough, broadly in line with investment elsewhere in the economy, and lowers mining value added with a lag. Distinguish the absence of a direct interest-rate term in AUSPAC’s mining investment equation from the broader claim that the sector scarcely responds to domestic monetary policy. ([onlinelibrary.wiley.com](https://onlinelibrary.wiley.com/doi/10.1111/1475-4932.12259))

---

### 315. Zero steady-state net worth does not imply a zero sector balance

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The firm, household and
rest-of-world balances are ported with the government’s; the fourth
sector’s steady-state net worth (`au_w_N_ss`) is zero, so its balance is
identically zero.

**Feedback**:
Zero steady-state net worth does not by itself imply an identically zero flow balance. In the displayed stock-accumulation form, setting the steady-state stock to zero removes benchmark terms but leaves the balance and lagged stock deviations. The stated result therefore depends on a separate restriction in the relevant sector’s flow equation or on how that balance is defined; neither is shown here.

---

### 316. Nominal rate: the residual qualifies the real-rate identity

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> \Delta e_t = \Delta\bar{s}_t + \Delta\hat{s}_t + \Delta p^{nm,cyc}_t - \Delta p^{cm,f}_t + \varepsilon^{e}_t,
\qquad p^{cm,aud}_t = p^{cm,f}_t + e_t,
\label{eq:dd_trade_e}
\end{equation}
```
with $`p^{cm,f}_t`$ (`AU_PCM_F_L`) the foreign-currency competitor
price, so that $`\Delta rer^{pq}_t = \Delta q_t/100`$: the
price-deflated real rate and the real rate of the exchange-rate law are
one object, up to a launch constant, and $`\bar{s}_t`$ is the level
towards which it converges.

**Feedback**:
The two real-rate measures differ only by a launch constant on paths where the nominal-rate residual is zero in every subsequent quarter. Otherwise their difference also includes the accumulated residual, in common units. The identity therefore does not by itself establish equivalence on the separately measured historical paths.

---

### 317. Market Employment: relative hours in the target gap

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The history of market
hours is the ABS Labour Account’s hours actually worked in the market
industries (all industries less agriculture, mining, public
administration, education and health; 6150.0.55.003): $`h^{rel}_t`$, the
log ratio of market to all-industry hours per worker, averages
$`+0.027`$ and is $`+0.035`$ at launch (part-time growth in health and
education lowers the all-industry average); it also enters trend market
hours, so it cancels in the target distance, and it is held at its
launch value forward.

**Feedback**:
Relative hours cancel in the target distance only when unchanged across the two dates. The target uses $h^{\mathrm{rel}}_{t-1}$, while actual market hours use $h^{\mathrm{rel}}_t$, so the gap retains their difference on history and potentially at launch. The cancellation holds once both dates use the fixed launch value.

---

### 318. Business-investment unemployment loading looks out of scale

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> $`\hat{u}_{t-1}`$ & 0.0080 & 0.0269 & 0.0689 & -0.0015 & 0.1630 &
0.0000\

**Feedback**:
The archived non-mining business-investment column appears to put a +0.1630 loading on lagged unemployment. If the archived vector takes the gap in percentage points and enters the log-growth equation without further scaling, a one-percentage-point increase would add 0.163 to the expectation term, holding the other states fixed. The table does not establish that those units apply to this frozen vector, which the live archived equation did not use.

---

### 319. Monetary results: two dates for the R0 GDP trough

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> | **Variable** | **Class band** | **R0** | **MCE** | **HY** |
|:---|:--:|---:|---:|---:|
| GDP (%) | $`[-0.68, -0.147]`$ | $`-0.32`$ (Q10) | $`-0.31`$ (Q8) | $`-0.34`$ (Q10) |
| Consumption (%) | $`[-0.30, -0.12]`$ | $`-0.27`$ (Q13) | $`-0.25`$ (Q9) | $`-0.28`$ (Q13) |
| Business investment (%) | $`[-3.3, -0.67]`$ | $`-1.34`$ (Q15) | $`-1.18`$ (Q12) | $`-1.39`$ (Q15) |

**Feedback**:
Table 16 appears to date the R0 GDP trough to Q10, whereas ‘Four contributions’ puts it in quarter 9. Both accounts give the same trough depth and agree on the MCE and HY dates, so a uniform shift in quarter numbering would not explain the difference.

---

### 320. Spending term is real, not nominal, so 'exact' overstates it

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> term is the budget’s exact automatic stabiliser on spending: when output
rises with spending unchanged, the spending share falls. The reference’s
separate output-gap leg duplicated it and no private account paid it, so

**Feedback**:
The spending term captures the denominator effect exactly for the model’s volume-share measure, but not for government spending as a share of nominal GDP. Scaling the volume share by the launch nominal share leaves out changes in the relative deflator for public consumption and investment. Those changes can affect the nominal spending share at first order, so the term’s exactness is limited to the volume measure; the effect of the omitted price channel on net lending and transfers is not established.

---

### 321. Household account: dwelling surplus and liquid saving

**Importance**: Major
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The flow into liquid assets net of debt, $`nlf_t`$, is non-property
income plus dividends, the operating surplus of dwellings $`dwh_t`$ and
interest received on deposits, less interest paid on debt, consumption,
household capital formation and employer superannuation contributions.

**Feedback**:
It is unclear whether the dwelling operating surplus entering liquid saving includes imputed rent from owner-occupied housing. The spending term uses consumption excluding rent, and no offset for imputed rent is visible. If the surplus includes a shock-responsive imputed component, it could move liquid wealth and the consumption target without a corresponding cash receipt.

---

### 322. Fiscal consumption trough beyond the use horizon

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Consumption in R0 and HY first rises, by
about 0.21 per cent in the second quarter, and then falls, to troughs of
$`-0.68`$ and $`-0.66`$ per cent more than ten years later; in MCE it
falls without an early rise, to a trough of $`-0.38`$ per cent. All
three troughs are inside the band. The late, deep trough in the backward
regimes follows household income: the stabiliser recovers the debt
slowly, and households pay it through transfers (disclosure 74).

**Feedback**:
The class-band comparison uses R0 and HY consumption troughs reached more than ten years after the shock, so it does not establish how large the decline is within the first decade. The ten-year caveat applies to fiscal-sustainability paths, not necessarily to real consumption responses, but the distinction matters here: the late troughs are attributed to debt-stabilising transfers, whose response remains in household income after subtracting the no-shock path.

---

### 323. Historical residual is not a forecast bias

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The offset is imposed against the history: over the block’s 130 quarters
the non-market price outran the market price, and the law’s residual
averages $`+0.21`$ per cent a quarter (naive $`t = 2.28`$), so a
projection starts from a law that under-predicts the public deflator’s
recent growth by that margin (disclosure 89).

**Feedback**:
The mean residual measures the unadjusted government-deflator equation’s average historical shortfall. It does not establish a shortfall of the same size in the quarters before launch or show that it carries over to projected inflation after any launch add-factors.

- Prices and Deflators reports a mean of $+0.21$ percentage points per quarter over 130 quarters (naive $t = 2.28$).
- Fiscal and Monetary Policy reports a mean of $+0.208$ percentage points per quarter over 1993–2026 ($t = 2.28$).

In both passages, label the figure as a historical sample average and distinguish it from any separately measured pre-launch shortfall or operational forecast bias after launch adjustments.

---

### 324. Timing of the consumption host’s PAYG channel

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> enters at unit weight. Two short-run legs are live: the contemporaneous
output gap, and the lagged growth of after-tax real labour income, so
that a personal income-tax change reaches spending within two quarters
through current after-tax income, without waiting for the target’s error
correction, the current-income channel of ECB-BASE’s hand-to-mouth
households.

**Feedback**:
The PAYG example suggests that the short-run labour-income leg reaches spending before error correction does. A tax change in quarter $t$ enters labour income in $t+1$ and the short-run regressor in $t+2$. The separate contemporaneous PAYG term in non-property income reaches spending through the target’s error correction in $t+2$ in R0 and HY, and in $t+1$ through the current-income component of the MCE recursion. The labour-income leg is a separate direct channel, not a faster one.

---

### 325. ‘Farthest from band’ ranking omits the sign-reversed cells

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The
farthest from their bands are the policy rate after a ten per cent
appreciation (about three times the band’s edge) and the real exchange
rate after a permanent commodity-price rise (about two and a half times
the edge). Every outside cell has a stated mechanism

**Feedback**:
The phrase ‘farthest from their bands’ appears to refer to same-sign overshoots measured as multiples of a band edge, not to an overall ranking of departures. That distinction matters: the reported R0 and HY business-investment extrema after a fiscal expansion are negative against an entirely positive band, as are the R0 and HY CPI extrema after a permanent commodity-price rise. The two highlighted overshoots are informative, but their multiples do not establish that they are the largest departures across the table.

---

### 326. Archived PAC gain and stock convergence

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> where $`\rho_{aux}`$ is the persistence of the block’s auxiliary
target-state equation and $`\beta_{pac}=0.98`$ is the shared PAC
discount factor. The gain $`\kappa_{pac}`$ ensures that the PAC
expectation term $`\kappa_{pac}(X - \hat{y})`$ goes to zero in the long
run, so investment converges and the capital-stock gap closes.

**Feedback**:
The archived PAC gain scales the forecast term; the term vanishes only if the underlying auxiliary gap closes. Its disappearance does not establish capital-stock convergence, which also requires stability and consistency between the long-run investment flow and the desired stock.

---

### 327. Import-weight description and farm-investment attribution are unclear

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> with weights equal to each final-demand component’s import
content times its share: household consumption $`0.5146`$, non-mining
business investment (which includes farm investment) $`0.1400`$, mining
investment $`0.0372`$, dwelling investment $`0.0475`$

**Feedback**:
The mapping from the import weights to the underlying demand series is not fully specified. The weights sum to 0.9999 at the reported precision, consistent with normalised import-content weights rather than raw import contents multiplied by expenditure shares. The 0.1400 weight includes farm investment, but the index lists only $ib^{nm}$, and Section 6 defines `AU_IB_NM` separately from `AU_IB_AG`. It is therefore unclear whether the index reads a broader investment aggregate or applies the combined weight to non-farm investment alone.

---

### 328. The import-price target mixes different level conventions

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
>   P^{*}_{M^{ne},t} = P^{Q}_t + (1-w_{ne})\left(pcm^{aud}_t - c_t\right),
  \label{eq:dd_prices_mne}
\end{equation}
```
so that in the long run the import price is a blend of the domestic VA
price and the de-drifted foreign competitor price; no target weight
cointegrates on Australian data, so the target keeps the reference’s
weight while the speed and short-run legs are estimated.

**Feedback**:
The prose describes the non-energy import-price target as a blend of prices on different trend bases. The equation itself puts them on a common basis: net of the official target-price path, the target blends two de-drifted prices; in the displayed level units, the foreign competitor price has the official target-price path added back.

---

### 329. Record appendix block and exogenous counts differ from Section 2

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> AUSPAC compiles to 570 endogenous variables (471 declared and 99
preprocessor auxiliaries), 244 exogenous shocks and 880 parameters
across thirteen blocks.

**Feedback**:
The record appendix labels all 244 exogenous variables as shocks. Section 2’s count also includes exogenous paths, such as the statistical discrepancy, which is fixed at zero in projections. The compiled count is therefore not a count of distinct shock innovations.

---

### 330. Employment timing and impact productivity

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Hours per worker follow
$`h_t = \rho_h h_{t-1} + a_h\,\hat{y}_t - \lambda_h(h_{t-1} - h^{*}_{t-1})`$,
where $`h^{*}`$ is the trend-hours deviation, an AR(1) with persistence
0.9, and market heads are the identity residual
$`N^{mkt}_t = L^{mkt}_t / e^{h^{tr}_t + h_t + h^{rel}_t}`$, so hours per
worker move first and heads follow on every class shock, and GDP per
hour is procyclical on impact (disclosure 2).

**Feedback**:
The employment equations do not establish that hours per worker move before market heads. In R0, hours per worker respond to the current aggregate output gap, while total market hours respond to the current market gap. Market heads therefore adjust in the same quarter unless the two effects cancel in the employment identity. Nor does that identity establish that GDP per hour is procyclical on impact (disclosure 2).

If the reported ordering describes the simulated responses, clarify whether ‘move first’ means that hours per worker peak earlier or that they adjust more on impact. Present the timing and productivity claims as findings from the simulated responses, if supported, rather than as implications of the identity.

---

### 331. User cost enters the non-mining target at two different elasticities

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The dd block keeps the reference’s economics of non-mining investment: a
CES capital-demand target with the same elasticity, the reference’s
target persistence, the momentum lags it imported from FR-BDF, and the
Tobin’s-$`q`$ gap with its derived user-cost loading.

**Feedback**:
The interpretation of $\theta_{kq}=\sigma/(1-\alpha)$ as a long-run capital elasticity is local to the CES normalisation. In the nonlinear target, the elasticity of the capital-scale term with respect to capital varies with the capital–labour ratio. The fixed coefficient governs desired capital in the stock gap; it is not generally the elasticity of the capital stock implied by the full investment block.

---

### 332. PAC appendix: the Euler equation and the decision rule

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> where $`\beta \in (0,1)`$ is the subjective discount factor, $`b_k > 0`$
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

**Feedback**:
Equation `eq:pac_foc` is the solved PAC decision rule, not the direct first-order condition. Even for $m=1$, the Euler equation contains $\mathbb{E}_t\Delta y_{t+1}$. The derivation omits the step that eliminates this lead by selecting the admissible solution.

---

### 333. Supply comparison: when the discrepancy is zero

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Sector
outputs are levels in dollars whose sum with net taxes equals
expenditure GDP exactly, with the non-mining market sector as the
residual and the statistical discrepancy zero on every path, so the
production and expenditure sides cannot drift apart.

**Feedback**:
The real statistical discrepancy is zero on projections, not by construction on history. The model takes it from the historical data, and exact historical reconciliation includes it alongside the five sectors’ value added and net product taxes.

---

### 334. Post-pandemic re-estimation is not specified

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The fourth
is re-estimation on samples that end after the pandemic, which would
also allow the forecast evaluation to be repeated on the present
specification.

**Feedback**:
The fourth development direction does not distinguish the proposed re-estimation from work already reported: most block samples end in 2026Q2, and several of those fits exclude 2020–21. Please clarify which blocks, if any, need a later data vintage with a longer post-pandemic window or a different treatment of the pandemic quarters. Does repeating the forecast evaluation require those additional observations or changes in treatment, or does it simply require rerunning the recursive evaluation on the present specification, with re-estimation at the historical forecast origins?

---

### 335. Stock-gap half-life ignores trend growth

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Without it the target is a flow target, and after a period of low
building nothing but depreciation, with a half-life of about 24 years,
would rebuild the stock.

**Feedback**:
The 24-year half-life applies to the dwelling-stock shortfall in levels, not to the stock gap relative to trend that enters the target. Once investment has returned to its baseline path, the relative shortfall decays by $(1-\delta_h)/(1+g)$ per quarter. At the model’s depreciation and trend growth rates, its half-life is about 14 years.

---

### 336. Two different RBA comparator ranges for the inflation response

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Its year-ended CPI response of $`-0.20`$ to $`-0.25`$
points is about twice MARTIN’s and deeper than DINGO’s, inside the
survey’s range of an eighth to a half.

**Feedback**:
The paper reports two Australian benchmarks for the year-ended CPI response to a 100 basis point tightening without establishing how they relate. The overview gives $-0.10$ to $-0.25$ percentage points and places MCE at the edge; the Australian-suite comparison gives a survey range of $-0.125$ to $-0.50$, within which MCE lies. Both ranges contain the reported AUSPAC responses, but they give different readings of how close MCE is to the boundary. The distinction depends on which models and inflation measures each range covers.

---

### 337. NLS robustness claim conflicts with clamps and with later rejections

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> NLS landed on the
reference values to three decimal places ($`|\Delta b_0| \le 0.006`$)
and kept the ECM speeds in $`(0,1)`$ without the clamps

**Feedback**:
The archived NLS comparison does not substantiate the claimed three-decimal agreement: the reported bound $|\Delta b_0|\leq 0.006$ permits differences of several thousandths, and the three tested blocks are not identified in the robustness paragraph. This limits what can be inferred about sensitivity to the archived clamps. The later fits of the model of record use different specifications and are not a direct contradiction.

---

### 338. Scope of operating surplus in the income identities

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (B437) *\[long-run\]*`AU_GOS_M = AU_VN_M-AU_COE_M`\
(B438) *\[long-run\]*`AU_GOS_NM = AU_VN_NM-AU_COE_MKT`\
(B439) *\[long-run\]*`AU_GOS_NMK = AU_VN_NMK-AU_COE_NMK`\
(B440) *\[long-run\]*`AU_GOS_AG = AU_VN_AG-AU_COE_AG`\
(B441)
*\[long-run\]*`AU_GOS_DIST = AU_GOS_NM+AU_GOS_AG+AU_GOS_M*(1-au_phi_fo)`\

**Feedback**:
B437–B441 use value added less employee compensation as the surplus base for the property-income law. That residual can include gross mixed income and net taxes on production other than product taxes, so it is broader than gross operating surplus in the national-accounts sense. Is that broader residual intended as a proxy for distributable income? The distinction affects the interpretation of the property-income channel, not whether income GDP adds up.

---

### 339. Tax-gap pass-through of 0.70 looks small against mechanical scale

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> less $`0.4\,\tau^{P}_{t-1}`$; with $`\tau_{np} = -0.3587`$
(`au_dis_tax_np`) on the payable leg, a sustained one-point rise in the
tax gap lowers the income the target reads by 0.70 points in total, the
after-tax scale on labour income (disclosure 39).

**Feedback**:
The reported 0.70 PAYG pass-through is consistent with the displayed coefficients if labour accounts for about 85 per cent of the non-property income aggregate at the evaluation point. It is unclear whether this value is a reduced-form calibration or is intended to reproduce mechanical tax accounting. Under proportional taxation of compensation, holding gross compensation and transfers fixed, the mechanical log-income response would instead use the labour share divided by one minus the average tax rate. The basis for splitting the modelled effect between the lagged labour-income term and the contemporaneous payable term is also unclear; that split affects the timing of consumption.

---

### 340. Auxiliary laws: scope of the income cancellation

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> with non-property income
$`ynp_t = \ln\bigl[(\omega_l e^{wt_t} + \omega_t e^{tr_t})/(\omega_l + \omega_t)\bigr] + \tau_{np}\,\tau^{P}_t`$.
The income ratio is non-property income relative to household potential,
the output the anchor adds back, which is the form of FR-BDF, ECB-BASE
and ECB-MC: in each the output that divides the ratio is the output
added back, so the long-run target is actual household income
(disclosure 76).

**Feedback**:
The cancellation explains why the income component of the target tracks a lasting deviation in real non-property income once the present value settles. It does not establish equality with actual income in levels: the ratio contains reference paths, and the backward permanent-income smoother subtracts a further reference.

---

### 341. Pre-2003 house-price source listed as unknown, against BIS claim

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> 5206 HFCE, `abs_5206_hfce.xlsx` & CP/CVM ratio (implicit deflator) & SA\
ph_long$`^{g}`$ & Pre-2003 house-price growth scaffold &
`house_price_history_long.csv` & q/q growth pre-2003Q3 & Unkn.$`^{g}`$

**Feedback**:
The pre-2003Q3 house-price splice is not traceable to a specific BIS series from the appendix row. Section 5 identifies the BIS residential property price index for Australia, but the row lists only the intermediate CSV and appears to leave seasonal adjustment unspecified. This is not a contradiction, but the exact input and its seasonal treatment matter for reproducing the quarterly house-price fit.

---

### 342. Negative $t$ on a positive mining ECM speed

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> the separately estimated
rate-insensitive mining ECM ($`b_{0,ibm}=0.1269`$, $`t=-2.51`$; capacity
ratchet $`\kappa^m_{qk}=0.51`$)

**Feedback**:
The reference reports a positive mining adjustment speed of $0.1269$ alongside $t=-2.51$. Those signs are compatible if the statistic tests a negative loading on the actual-minus-target gap, or if it tests the positive speed against a higher non-zero benchmark. The reported pair does not establish which interpretation applies, so it is unclear what the estimate rejects.

---

### 343. Precedents for the three expectation regimes

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Four technical contributions distinguish AUSPAC from both the reference
FR-BDF/ECB models and the existing Australian model suite.

**Feedback**:
The three expectation regimes are presented as a distinguishing architectural feature, but both ECB-(RE)BASE and FRB/US provide precedents for these configurations.

- ECB-(RE)BASE already compares a VAR-based baseline, a setting in which the exchange rate and long-term interest rates use model-consistent expectations while PAC equations retain VAR-based expectations, and a fully model-consistent setting. The closest counterpart to AUSPAC’s HY is the ECB paper’s financial and exchange-rate setting, not the broader setting it labels ‘Hybrid’.
- Hebden et al.’s FRB/US simulations use all three configurations described here: VAR-based expectations throughout, model-consistent expectations only in financial markets, and model-consistent expectations throughout.

Consider framing the third contribution as AUSPAC’s Australian implementation of these regimes rather than as a novel architecture. In doing so, consider citing Adjemian et al.’s [ECB-(RE)BASE: Heterogeneity in expectation formation and macroeconomic dynamics](https://www.ecb.europa.eu/pub/pdf/scpwps/ecb.wp2965~44698f6a53.en.pdf), identifying the corresponding ECB configuration for HY, and citing Hebden et al.’s [How Robust Are Makeup Strategies to Key Alternative Assumptions?](https://www.federalreserve.gov/econres/feds/files/2020069pap.pdf#page=14) alongside the ECB lineage already acknowledged.

---

### 344. MARTIN comparison: 'within two years' and agreement framing

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> agree on the sign and broad magnitude of monetary transmission: a 100
basis-point tightening contracts output by a few tenths of a per cent
within two years, somewhat less in AUSPAC than in MARTIN, while AUSPAC’s
inflation response is about twice MARTIN’s.

**Feedback**:
It is unclear from the extract whether the MARTIN comparison matches the duration and normalisation of the tightening as well as its 100-basis-point size. If the two policy-rate paths differ materially in persistence, the difference in output troughs reflects the rate paths as well as the models’ transmission mechanisms.

---

### 345. Energy-import identity: unit slope rejected by the reported t

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Energy import prices are an identity on the
price of fuel in Australian dollars, because both histories are the same
ABS index (slope $`1.014`$, $`t = 177`$ on history):

**Feedback**:
The historical regression does not establish exact one-for-one fuel-price pass-through. If the reported $t=177$ tests against zero, the implied standard error is 0.0057 and the statistic against the imposed unit slope is about 2.44, above the paper’s 1.96 benchmark. The discrepancy is economically small, but the two regression series cannot be identical as used in the fit, even if both are constructed from the same ABS index.

---

### 346. House-price speed is not a below-threshold adoption

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The rule has also been departed from
in both directions, each case disclosed: the house-price law’s
error-correction speed is adopted below the threshold because the data
reject the reference’s speed far more decisively, and the speeds of
market hours and the value-added price and the house-price law’s
loadings are calibrated where the data do not identify them or the
class’s practice was preferred to the native estimate.

**Feedback**:
The declaration incorrectly describes the house-price error-correction speed as a below-threshold adoption. The dwelling block reports an adopted speed of 0.1129 with $t=4.4$ against zero, above the 1.96 threshold. Rejecting the archived speed tests a different null and does not make the adoption an exception to the rule. Correct the declaration to reflect the reported fit and keep the two tests distinct.

---

### 347. Sector weights sum to one but GDP includes a tax wedge

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> *Note:* Weights are `au_w_qn_m`, `au_w_qn_nm`, `au_w_qn_nmk`,
`bc_w_qn_dw` and `au_w_qn_ag` in the compiled model; they scale each
sector’s gap into aggregate-output units and sum to one.

**Feedback**:
The partition note appears to describe fixed, GVA-normalised weights as conversions into expenditure-GDP units. Section 4 also calls the weighted market gap a measure in ‘GDP-share units’, although its weight is 0.583 and the sector probe reports a market share of expenditure GDP of about 0.543 in the first projection quarter. This is a normalisation, not an exact GDP contribution. It does not by itself imply a calibration error where a coefficient divides out the same weight.

---

### 348. Imports: export weights and per-dollar import content

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> (`AU_IAD_L`) with weights equal to each final-demand component’s import
content times its share: household consumption $`0.5146`$, non-mining
business investment (which includes farm investment) $`0.1400`$, mining
investment $`0.0372`$, dwelling investment $`0.0475`$, government
consumption $`0.0833`$, exports $`0.1316`$ and public investment
$`0.0457`$ (`w_iad_*`). The export weight is split across resource,
non-resource and farm exports at the input–output bridge’s within-leg
value shares and import contents, $`0.0429`$, $`0.0825`$ and $`0.0062`$,
so a dollar of resource exports carries less import content than a
dollar of the others (disclosure 54).

**Feedback**:
The reported export weights do not establish the per-dollar import-content ranking. Each weight combines an export category’s value share with its import intensity, so the weights compare equal proportional changes in export volumes. The claim that resource exports use fewer imports per dollar than both other categories depends on the underlying input–output intensities, which are not reported separately here.

---

### 349. Government consumption can respond indirectly to the cycle

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> on. On history and on the no-shock path the anchor therefore cumulates
non-market potential; a shock to public capital, which moves non-market
potential (below), does not raise the anchor for government consumption.
The two drifts are equal, $`\gamma_g = \gamma_y = 0.5537`$ per cent per
quarter, so the drift wedge is zero and the government share of GDP is
constant on the balanced-growth path. The constant $`c_g`$
(`au_fisc_tar_const`) is a launch normalisation re-computed at each
vintage. There is no output-gap leg: government consumption does not
respond to the cycle, and the automatic stabilisers are carried by the
budget and the transfer rule below.

**Feedback**:
The absence of an output-gap term rules out a direct cyclical response, not an indirect one. Relative to the no-shock path, the government consumption target follows aggregate potential, which can move when demand shocks affect investment and hence the actual capital stock.

---

### 350. Declared versus compiled counts in Dimensions

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The dimensions are the compiled ones Dynare solves. The model of record
compiles to **570 endogenous variables**, of which 471 are declared in
the model file and the rest are 99 preprocessor auxiliaries for lags
beyond the first and for difference operators. The model of record has
**471 equations**, **244 exogenous** variables (the residual of every
behavioural equation and identity that carries one, and the exogenous
drivers) and **880 parameters**, a count that includes the minted belief
loadings and the launch and normalisation constants re-computed at every
data vintage.

**Feedback**:
The Dimensions paragraph mixes two counting conventions. The 471 equations match the 471 declared endogenous variables; the 99 preprocessor auxiliaries each add a defining equation, bringing the preprocessed equation and endogenous-variable counts to 570.

---

### 351. Attribute the value-added price equation to Lemoine et al.’s FR-BDF, not EMMA

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The value-added price host error-corrects to a markup over trend unit
labour cost, net of capital deepening, as in FR-BDF and EMMA, and
carries FR-BDF’s inflation-anchor term, which makes it homogeneous in a
permanent change of the target (disclosure 60).

**Feedback**:
Consider attributing the value-added price error-correction equation to Lemoine et al.’s The FR-BDF Model and an Assessment of Monetary Policy Transmission in France. Its target depends on efficiency-adjusted hourly labour costs and the marginal product of capital, and its adjustment equation includes an exogenous trend-inflation term. By contrast, Bullen et al.’s The Treasury Macroeconometric Model of Australia: Modelling Approach derives an equilibrium value-added price from marginal cost but applies error correction to the price of local sales, not to the value-added price itself. ([banque-france.fr](https://www.banque-france.fr/system/files/2023-04/wp736_0.pdf))

---

### 352. Revise the MARTIN description using Ballantyne et al.

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> MARTIN
is an error-correction model with adaptive expectations and a similar
gap/ trend architecture; it carries a single aggregate output gap and no
industry disaggregation.

**Feedback**:
Consider citing Ballantyne et al. (2019), MARTIN Has Its Place: A Macroeconometric Model of the Australian Economy, and revising the comparison. The paper confirms that most equations use error correction, but it treats inflation expectations as exogenous and uses the unemployment gap, rather than an output gap, as the measure of spare capacity in the policy rule. MARTIN also models mining and non-mining investment separately and distinguishes resource from non-resource exports. The narrower distinction is that MARTIN lacks AUSPAC’s five-way production-side value-added partition, not that it has no industry detail. ([rba.gov.au](https://www.rba.gov.au/publications/rdp/2019/2019-07/full.html))

---

### 353. Credit Galí, Smets and Wouters for the unemployment-gap term

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The wage Phillips curve takes
ECB-MC’s slack form on the lagged unemployment gap, with calibrated own
lag and consumer-price indexation (`au_w_pac_L1`, `au_w_index`) and a
slope of about 0.18 per cent a quarter per percentage point of the
unemployment gap, the reference’s slope re-expressed on the regressor
the model simulates; the Australian estimate in that form, about 0.22,
falls just short of the adoption threshold.

**Feedback**:
Consider crediting Galí, Smets and Wouters (2012), whom ECB-MC explicitly follows in linking the unemployment gap to wage setting. ECB-MC’s equation (47) uses the contemporaneous unemployment gap alongside expected wage inflation and a wage-gap term. Describe the lagged-gap specification as AUSPAC’s adaptation, and show which ECB-MC country coefficient and conversion yield the quarterly slope of about 0.18. ([nber.org](https://www.nber.org/books-and-chapters/nber-macroeconomics-annual-2011-volume-26/unemployment-estimated-new-keynesian-model))

---

### 354. Supply limitations: fixed weights and changing shares

**Importance**: Minor
**Category**: Presentation
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The sector shares of trend employment and the ported value-added weight
are constants, so structural change in the industry mix appears in a
long projection as sector add-factors rather than as share drift.

**Feedback**:
Fixed trend-employment shares and a fixed value-added weight do not prevent persistent changes in projected industry shares. Employment intensities and sector-specific output drivers can change those shares without changes in add-factors. The limitation concerns shifts not captured by the sector equations, rather than changes in the projected industry mix generally.

---

### 355. Credit Galí for discounting and FR-BDF for the UIP benchmark

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> The gap adjusts by partial adjustment, at a
persistence of 0.775, toward FR-BDF’s discounted expected real-interest
differential against the United States, carries a commodity-cycle leg
and an estimated autoregressive risk premium

**Feedback**:
Consider citing Jordi Galí’s *Uncovered Interest Parity, Forward Guidance and the Exchange Rate* for the discounted real-interest differential. Equation (35) derives a geometrically discounted sum of expected future real-interest differentials, whereas FR-BDF’s exchange-rate equation uses an undiscounted sum. This distinction lets you credit FR-BDF for the uncovered interest parity benchmark without attributing AUSPAC’s partial adjustment, commodity-cycle term or risk-premium specification to Galí. ([crei.cat](https://crei.cat/wp-content/uploads/2021/02/gali_jmcb2021-1.pdf))

---

### 356. ECB-MC also uses a filtered inflation attractor

**Importance**: Minor
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Its inflation anchor is semi-endogenous, adapting to realised
CPI inflation around the target rather than being fixed, a richer
 treatment than FR-BDF and comparable only to ECB-BASE’s filtered
attractor

**Feedback**:
Consider citing Angelini et al. (2025) and dropping ‘only’. Equation (37) of the ECB-MC paper also updates a persistent inflation attractor using the policy target and lagged realised inflation. The distinction is that ECB-MC uses GDP-deflator inflation, whereas AUSPAC uses CPI inflation. ([ecb.europa.eu](https://www.ecb.europa.eu/pub/research/authors/profiles/elena-angelini.et.html))

---

### 357. Distinguish AUSPAC’s exchange-rate decomposition from the IMF’s Australia: Selected Issues

**Importance**: Major
**Category**: Evidence
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> **Fourth, a commodity trend/cycle decomposition.** The total real
exchange rate is the sum of a permanent equilibrium $`\bar{s}`$ and a
stationary gap $`s^{gap}`$.

**Feedback**:
Consider citing the IMF’s 2017 Australia: Selected Issues. Its Australian policy model already splits the bilateral real exchange rate into an equilibrium trend and a cyclical gap, and links the trend to equilibrium metals prices through the terms of trade. The contribution here can be stated more precisely as AUSPAC’s immediate and smoothed commodity-price effects and its specification of the gap dynamics, rather than the trend–gap split itself. ([imf.org](https://www.imf.org/-/media/files/publications/cr/2017/cr1743.pdf#page=57))

---

### 358. Temper the fixed-rate comparison in light of Ringo’s US mortgage-payment evidence

**Importance**: Minor
**Category**: Substance
**Fix effort**: Quick fix
**Status**: [Pending]

**Quote**:
> Mortgage
debt is large and predominantly variable-rate, so changes in the cash
rate pass quickly to household interest payments rather than only
through the slow capital-cost channel that dominates in economies with
fixed-rate mortgage markets.

**Feedback**:
Consider tempering the claim about fixed-rate markets in light of Daniel R. Ringo’s Inframarginal Borrowers and the Mortgage Payment Channel of Monetary Policy. Even in the predominantly fixed-rate US market, policy shocks change aggregate mortgage payments as households take out new loans or refinance, and Ringo’s estimates suggest that this is a primary channel for household consumption. The effect builds over time, so the distinction worth retaining is that Australian variable-rate loans reprice quickly without borrowers having to refinance. ([federalreserve.gov](https://www.federalreserve.gov/econres/feds/inframarginal-borrowers-and-the-mortgage-payment-channel-of-monetary-policy.htm))

---
