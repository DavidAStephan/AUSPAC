<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# External review of the RDP (2026-12-02): triage for the model

Source: `documentation/rdp/feedback-auspac-a-multi-industry-semi-structural-model-of-t-2026-12-02.md` (5 overall points, 358 comments:
75 major, 283 minor; 97 are presentation only). The reviewer read the abridged paper, not the code, so **every claim about an equation is
a pointer to check in the compiled model, not a finding**. Index of all comments: `evidence/comment_index.json`.

Scope the principal set (2026-12-02): modelling, empirical and technical issues. Paper-only edits (wording, typos, citations, labels)
are skipped for now.

## What the review says that matters for the model

**A. The evidence is not on the published build** (overall point 1; comments 1, 2, 7, 8, 9, 11, 28, 117, 151). The paper's scoreboard
is ISDL1, its long-run table is UFF1, its balanced-growth and m=1 wedge figures are older still, and the headline responses are IHEL1.
The reviewer is right and the fix is runs, not words: a full battery on the model that will be published, the balanced-growth and wedge
probes re-run, and a horizon check (T against 2T) for the forward permanent-shock responses that the paper headlines.
This is the phase close the principal deferred to a settled model (2026-11-14); it belongs after any batch this review produces.

**B. Calibration sensitivity on the current build** (overall point 4; 14, 19, 26, 67, 93, 99, 140, 172, 173, 174, 201, 270). The
reviewer's sharpest empirical point: the price-demand slope `au_pq_ygap_sr` is the main channel from policy to CPI, is calibrated,
and its sensitivity was measured on an old build. Same for policy smoothing (0.92 against 0.9435 excluding the lower-bound quarters),
the price speed (0.05 against a native 0.025), the stock-gap loading, the wealth propensities and the demand accelerator.
None of this needs a model change: Tier D reads on the current build. Speeds also set the minted loadings, so a speed needs the screen
(a re-mint), not Tier D.

**C. Possible equation defects** (to verify in `consumption_joint.mod` before anything else): rent inside or outside `AU_HH_COR`
(38) and rent counted twice in headline CPI (203); units in fiscal property income (41); the mining wage spill-over subtracting trend
growth twice (103); the anchor-drift terms in nominal valuation and the user cost (32, 188); three trend-growth constants in the
public-capital chain (202); a wage leg in the dwelling VA deflator that breaks relative-price neutrality (244); the user cost entering
at two elasticities and a tax-wedge gain inconsistent with the unit rate gain (235, 331); the MCE growth-neutrality terms of consumption
(30) and hours (57); nominal against real dilution in the household stocks (105); government interest with no private counterparty
(127); the hard-coded loadings in the ten-year present value (104); the live rule's inflation gap (216); the NFA term and household
saving (300); the dwelling surplus in liquid saving (321); the linearised mining capital law (191, 242); oil and fuel tied one for one
to the bulk commodity index (98); cyclical public hiring lowering market potential (255); one CES pair applied to all capital (47).

**D. Empirical support** (42, 97, 134, 204, 284, 306: speeds fitted around trends the projection drops; 175, 206, 296: no stationarity
test behind three error-correction targets; 254, 173, 198: the pandemic quarters; 70: seasonality of the quarterly CPI inputs; 141: the
two-sided HP unemployment gap in the rule; 181: the constructed quarterly VA deflator; 239: the house-price splice; 58, 119: the mining
and non-mining speed evidence; 85, 111, 180, 221, 279: the exchange-rate law has no content on history and the equilibrium's commodity
elasticity differs between history and projection; 115: generated-regressor uncertainty).

**E. Comparisons that are not like for like** (overall point 3; 12, 18, 56, 59, 74, 131, 132, 231, 274). Permanent commodity shock
against temporary peer shocks; an R0 quarter-200 value beside forward-regime peaks; class bands that appear not to contain the overlay
values said to span them (274, a possible defect in `class_bands.txt`).

**F. What the regime comparison isolates** (overall point 2; 3, 6, 11, 16, 53, 68, 100, 116, 224). R0, HY and MCE differ in more than
the forecasting rule: the belief companions follow different laws from the live targets (hours, business investment, policy rule,
exchange rate), MCE forecasts target legs the backward hosts do not, and the inflation horizon differs. Mostly a claim to narrow in the
paper; the model question is whether any companion law is *wrong* rather than deliberately insulated.

**G. What the industry split buys** (overall point 3; 113): no exhibit shows a sign an aggregate model would get wrong. Strips of the
permanent commodity arm (slow exchange-rate leg off, mining-capacity transmission off) answer it at Tier D.

**H. Provenance ledger** (overall point 4; 10): `au_ecm_pac_binv` printed ESTIMATED-AU and `au_pq_ygap_sr` UNCLASSIFIED, against the
text. A defect in the generated provenance table's inputs.

## What is not taken up, and why

- Paper-only comments (the principal's instruction).
- Forecast validation (2 in part, 22, 31, 33, 118, 178): the standing priority is properties, not forecasting.
- Rulings the principal has confirmed recently and that the review adds no new test to: no wage-side level correction (R423, R494;
  comments 52, 264 are noted, not re-opened); the insulated belief core (closed list); `au_binv_k` 0.75 (R499) and `au_yp_rho` 0.95
  (R501), which are *read* for sensitivity under B but not re-decided; the exchange-rate closure (R489 to R493), where D's stationarity
  read is a check to disclose, not a re-opening.
- Determinacy of the forward regimes (43): the dd model has no steady state to linearise at; the stability statement stands. Noted.

## The workflow

Model 547db798bba7 is not edited by it. One MATLAB session at a time; everything else in parallel.

1. **Verify (ten agents in parallel, read-only, no MATLAB).** One per model area. Each reads its comments in full and checks every
   equation claim against the compiled model, the block reports and the data builders. Verdict per comment: MODEL-DEFECT,
   DESIGN-CHOICE-RULED (with the ruling), TEST-NEEDED, EMPIRICAL-CHECK-NEEDED, PAPER-ONLY or REVIEWER-MISREAD, with file:line evidence
   and, for a defect or test, the Tier D edit that would settle it.
2. **Sensitivity reads (one runner, serial, alongside step 1).** Tier D on the current build against its null control: the B list and
   the G strips, at most twelve runs. Output: one table of GDP, consumption, CPI, unemployment and exchange-rate extrema per variant.
3. **Test the candidates (one runner, serial).** For each verified defect or needed test of high importance, at most ten: a
   `DEV_PATCH` or `DEV_SET` against the null, R0 and MCE where the claim is about MCE.
4. **Empirical reads (one runner, serial).** At most six cheap checks from D that need no re-estimation of a block: stationarity of the
   three target residuals and of the historical exchange-rate gap, seasonality of the quarterly CPI inputs, the import fit without
   2020-21.
5. **Adjudicate.** A synthesis memo of ruling questions, each carrying its test, then an independent check of every number in it
   against the run logs.

Stops there. After the principal's rulings: one light battery for the batch, then the full battery (A) as the phase close, then the
paper's numbers.
