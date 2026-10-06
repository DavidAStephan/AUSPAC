<!-- model-sha1: c730f81ac6362e07b03b8def6f9796e2f1f9b1e9 | repo-head: 522789a5 + uncommitted 2026-08-03 weight-closure landing | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02, revised 2026-08-03 -->

# The output-gap identity question in AUSPAC — a briefing for discussion with the ECB-BASE team

*Prepared 2026-08-02; **revised 2026-08-03** after the weight-closure landing
(`research/model_build/accounting_identities/weight_closure_2026-08-02/`) separated and measured `theta_dem`'s remaining
duties — §7 is updated to the rescaled weights and **§10 is the new self-contained statement
of what `theta_dem` is and how big it is**, written to be quotable to colleagues and the
ECB team. Self-contained: covers the original problem, the original fix (where it sits in
the model and why), and the fix adopted 2026-08-02 (where it sits and why). Line numbers
refer to `dynare/au_pac.mod` at the stamped tree; the :34xx-region references drifted by a
few lines at the 2026-08-03 edit — anchor by name, not number. Evidence artefacts:
`research/model_build/expectations_pac/A2_pac_targets_2026-08-01/evidence/gapfix/` and
`research/model_build/accounting_identities/weight_closure_2026-08-02/`.*

*NAMING NOTE (2026-08-02, post-drafting): the realized identity gap `yhat_nm_resid` was
renamed **`yhat_nm_dem`** in the model (and `yhat_nmk_resid` → `yhat_nmk_dem`) — "resid"
wrongly suggested an allocation leftover; the object is the demand-determined identity output
gap, pairing with its accumulator `ln_Q_nm_dem`. This note keeps the old name in the body
below (it matches the archived evidence and the pre-rename history); read `yhat_nm_resid` as
`yhat_nm_dem` throughout when cross-referencing the live model.*

---

## 1. The design question

In the ECB-BASE / ECB-MC family the output gap is an **accounting identity**: GDP is the
primitive (the expenditure aggregate), potential is a trend object, and the gap is derived,
`gap = 100·(log Y − log Y*)`. The gap is never *made* stationary — it *inherits* stationarity
because every expenditure component error-corrects in levels to a target anchored on
potential/trend (OCOR, OITR, OLNN, OMTR, OXTR). Nothing damps the gap directly.

AUSPAC's question was always whether an Australian model in the same family could run the same
configuration — or whether it needed something the ECB models don't have. The final answer
(§5b) is: *it can, with nothing the family lacks — provided the investment accelerator takes
the family's own growth form rather than a gap-level form.* Getting there required measuring
what the family never documents: what actually goes wrong when an accelerator consumes an
undamped gap level (a BK-invisible multiplier-accelerator cycle, §4), and which of the
family's implicit stabilisers carry the load (§6a). The intermediate configuration — a
strengthened demand-to-potential error-correction (`theta_dem` at 0.15) as an explicit
damper — was adopted for a few hours and is retained in §5 as the measured record; the final
model runs `theta_dem = 0.05` in its original modest reconciliation role. That arc, and the
evidence at each step, is the substance of this note.

## 2. The original problem (June 2026): a cumulated demand gap with feedback is explosive on the Australian system

AUSPAC's early architecture made the **gap the behavioural primitive**: a non-mining demand
gap that cumulates content-weighted component demand growth and feeds back into the components
(consumption, investment, employment read the gap; their growth feeds the gap). The literal
ECB configuration — an undamped accumulator, persistence parameter at unity — was tested and
is **explosive on the Australian system**, and this has been re-verified on the current model
(2026-08-01): with `rho_ynm=1.0` [superseded] (counterfactual; live 0.30) the largest
eigenvalue is **1.0173** (a complex pair, ≈79-quarter spiral), and the explosive eigenvector
loads the debt-service-ratio gap (0.485), the Beveridge measurement block (0.380), and the
nominal consumption share (0.319) — a slow debt/consumption-share vortex. Even 0.95 fails
(max|eig| 1.0030). Supply-shock neutrality is destroyed (a +1 % TFP step drives output +2.1 %
at H=200 instead of +1 %). Evidence: `evidence/e2/`, `evidence/gapfix/v_rc_r100_*`.

Why does the same configuration not explode in ECB-MC? Three structural differences we can
now name with confidence:

1. **Their components error-correct in levels to potential-anchored targets**, so the derived
   gap inherits mean reversion. AUSPAC's PAC targets were, until the 2026-08-01 "A2" adoption,
   partly reduced-form stationary auxes rather than potential-anchored cointegrations — the
   inheritance channel was weaker.
2. **Their country blocks carry no in-country policy rule and close through slow price
   competitiveness** (wp736 §5.1 - convergence horizons of decades). There is no fast
   rate→demand→gap→rate loop to resonate with.
3. **Their trend/gap objects never sit inside a fast feedback loop with an investment
   accelerator** — which, as §4 shows, turned out to be the actual binding constraint in
   AUSPAC, and is invisible until the other two differences are repaired.

## 3. The original fix (two layers, June 2026)

### Layer 1 — the damped proxy (the part we came to regard as the design defect)

`yhat_nm` (au_pac.mod:2370-2378): a stationary AR(1) gap,

```
yhat_nm = rho_ynm*yhat_nm(-1) + (yhat_dom − mining demand + eps_q)      rho_ynm = 0.30 (:1114)
```

where `yhat_dom` is the content-weighted sum of component demand growth. The damping
`rho_ynm=0.30` (half-life ≈ 0.6 quarters) was chosen because it is what passed the
Blanchard-Kahn gates — the eigenvalue sweep behind it is the explosivity record in §2. The
acknowledged cost, documented at the time: the damping *discards part of the cumulative demand
signal*, muting transmission.

### Layer 2 — the F2 upgrade (2026-06-13): the genuine ECB residual gap, built but not fully wired

At the "F2" architecture flip the ECB-MC residual-gap machinery was built **live**:

- `ln_Q_nm_dem` (:3477) — a genuine demand-side **accumulator** (cumulates import-content-
  weighted component demand growth), error-corrected to potential by
  `− theta_dem·yhat_nm_resid(−1)`;
- `yhat_nm_resid` (:3483) — the **undamped identity gap**: demand level minus potential;
- `ln_Q` (:2742) — GDP built bottom-up from sector VA *with the identity gap inside it*;
- `yhat_au = ln_Q − ln_QN` (:2366) — the aggregate gap as a residual identity, exactly the
  ECB-MC form.

So from June 2026 AUSPAC already *had* the ECB identity architecture — **as the realized/
reporting side**. The flip was gated as bit-identical, which meant the behavioural equations
kept reading the damped proxy; re-pointing them was demoted to "cosmetic cleanup (optional)"
and never executed. Five live readers stayed on the proxy: the VA-price and employment target
laws and the price/investment/employment host accelerators — including the big one, the
investment accelerator `b3_ib = 0.69`.

**The measured cost of that seam** (baseline diagnostics, 2026-08-01): under a 100 bp monetary
shock the proxy peaks at **−0.17 %** while the realized identity gap reaches **−0.62 %**
(correlation 0.60). The behavioural core of the model was reacting to roughly a quarter of the
realized gap. This is the "bad design" that motivated the redesign: not that the gap was wrong
— the realized gap was already an identity — but that the equations weren't looking at it.

## 4. The discovery that reframed the problem: the damping was load-bearing for a reason nobody had named

The obvious fix — point the five readers at the identity gap — was built and tested on scratch
clones (2026-08-01). It **passes the formal BK gate and fails economically**: a barely-damped
~55-quarter complex eigenpair appears (modulus 0.9995), the monetary IRF becomes a
multi-decade oscillation, and investment swings ±6.6 %. Lagging all the readers makes it
*worse*, proving the mechanism is loop gain, not timing.

**Diagnosis — a Samuelson multiplier-accelerator loop.** The investment accelerator
`b3_ib=0.69` (scaled ×1.715 by the own-units conversion) now reads a regressor that:
(i) is near-unit-root — the demand accumulator's own root is `1 − theta_dem`, and at the
then-value `theta_dem=0.05` [superseded] that is 0.95, half-life ≈ 13.5 quarters versus the
proxy's 0.6; and (ii) **contains its own dependent variable** — investment growth feeds
`ln_Q_nm_dem` at weight `w_ib·m_ib ≈ 0.087`. Composing the two closes a classic
multiplier-accelerator cycle. The damped proxy was never a cosmetic residue: **`rho_ynm=0.30`
was the load-bearing stabiliser of exactly this loop**, hiding it by shrinking and
de-persisting the regressor the accelerator reads.

Two warnings from this episode that generalise (and are worth sharing with the ECB team):
- **This failure mode is invisible to a Blanchard-Kahn gate.** All the sick variants are
  BK-determinate; the pathology is a stable-but-barely eigenpair. Our acceptance criteria now
  include the eigen-spectrum shape and full H=200 component paths.
- **A headline-peak pin check can pass while the model is sick.** One rejected variant matched
  the aggregate monetary peak to 0.5 % while investment oscillated at ±3–5 % underneath.

## 5. The new fix (adopted 2026-08-02): re-point the readers, move the damping to where it belongs

The redesign has two halves, adopted together after a stability-frontier sweep:

**(a) The five behavioural readers now read the realized identity gap** (own-units
`yhat_nm_resid/w_qn_nm`; target legs lagged, host accelerators contemporaneous — the timing
they were estimated at):

| equation | line | term now |
|---|---|---|
| VA-price target `piQ_hat` | :2180 | `(yhat_nm_resid(-1)/w_qn_nm)·a_pQ_y` |
| employment target `n_hat` | :2291 | `(yhat_nm_resid(-1)/w_qn_nm)·a_n_y` |
| VA-price host | :2308 | `(yhat_nm_resid/w_qn_nm)·b2_pQ` |
| investment host | :2334 | `(yhat_nm_resid/w_qn_nm)·b3_ib` |
| employment host | :2344 | `(yhat_nm_resid/w_qn_nm)·b5_n` |

**(b) `theta_dem` 0.05 → 0.15** (:1546) — the demand-to-potential error-correction becomes the
explicit, disclosed damper of the accelerator loop. The sweep that fixed the value
(`evidence/gapfix/`, four configurations × two timing forms): at 0.05 the ~55q cycle;
at 0.10 a 45.8q pair survives and the employment response goes wrong-signed at Q36 —
rejected; at **0.15 the spectrum is fully real** (top-10 modes, matching the pre-change
baseline shape) with the smallest honest repricing; 0.20 also clean but 19 % shallower.
Long-run supply neutrality is preserved throughout (+0.988 for a +1 % TFP step).

**What deliberately stays on the damped proxy:** the four frozen belief h-vector terms (the
PAC expectations read `yhat_nm(−1)` as a forecast state). The proxy is now a genuine
belief/expectation state — the label its comment always claimed. We did *not* regenerate the
belief system onto the realized gap: that was tested in June 2026 and rejected (it amplifies
the monetary IRF to −1.405 %, a separate, documented decision), and the belief companion also
anchors the model's wage/FX normalisation pins. The cost is a *disclosed* seam: beliefs see a
scaled-down image of the realized gap. This is a deliberate asymmetry — realized dynamics on
the identity, expectations on the insulated proxy — and it is the part of the design we would
most value the ECB team's reaction to.

**Verification of the adoption:** all three regime gates pass (production backward-VAR
including a six-shock non-monetary reversion battery; HYBRID; full-MCE). One drift-guard
adjudication was required: the re-point displaces the HYBRID UIP jumper root by +0.049 % of
its level, tripping a deliberately tight eigenvalue band; the band headroom was re-based
(1e-3 → 1.5e-3 in `dynare/gates/check_bk.m`) to restore the same residual slack, with the
displacement documented as intended. IRF pins regenerated (2026-08-02 vintage): monetary
`yhat_au` trough −0.352 % @Q7 (production), −0.391 (full-MCE), −0.385 (HYBRID); the price-side
response is unchanged (−0.064 %/q @Q4) because Australia's price Phillips is flat — the entire
repricing is real-side. Investment's monetary response deepens from −1.84 % to −4.24 % at peak:
this is the *intended* recovery of the cumulative demand signal the old damping discarded.

## 5b. Final form (adopted 2026-08-02, second pass): the ECB-BASE growth accelerator — and theta_dem returns to 0.05

Re-reading WP 2315 (§6a below) changed the ending. ECB-BASE's own solution to running an
identity gap beside an active policy rule is that **its accelerators consume GDP growth, not
the gap level** — and AUSPAC's `b3_ib=0.69` was in fact *estimated on a growth gap* (the
Δ(df) regressor; the level application was a documented repurposing). We therefore tested the
exact family form: `b3_ib` on the lagged **change** of the identity gap, with `theta_dem`
rolled back to its original 0.05. Result (`evidence/gapfix/v_gf_005_*`): the
multiplier-accelerator loop is removed **at source** — all-real spectrum at θ=0.05, no
structural damping addition needed — and the monetary response lands at **−0.372 % @Q8**,
within 3 % of the pre-redesign profile (vs −0.352 for the level form at θ=0.15). The
transmission mix shifts from investment (−1.47 vs the level form's −4.24) toward employment
(−0.80 vs −0.60). This configuration is adopted; the level-form §5 stands as the record of
the intermediate step and of *why* the loop exists.

**The final position for the ECB discussion is therefore stronger than §6's earlier
statement:** AUSPAC now runs the output gap as an identity over a VA-content demand
accumulator, with the investment accelerator in the family's own growth form and
`theta_dem = 0.05` doing only what it always did (long-run demand-to-potential and
demand-to-VA reconciliation). **No structural device without an ECB counterpart remains in
the gap architecture.** What AUSPAC adds to the family's knowledge is the negative result:
we *measured* what happens if you put the accelerator on the gap level instead (§4) — a
BK-invisible ~14-year cycle — which is presumably why FRB/US and ECB-BASE use the growth
form, though WP 2315 never says so. That is now question 2.

## 6. What this means in ECB-BASE terms, and questions for the team

The §2–§5 comparison used ECB-MC's country blocks, which are the wrong limit case in one
respect: union members have **no own policy rule**, so their identity gap never meets fast
rate–demand feedback. The sharper comparator is **ECB-BASE itself** (WP 2315, the euro-area-
wide model): it has an (effectively) identity gap **and** an active domestic Taylor rule
**and** investment accelerators — precisely AUSPAC's configuration — and it is stable. We
re-read the paper (2026-08-02) to establish exactly how. Cites are WP 2315 pages.

### 6a. How ECB-BASE runs the AUSPAC configuration without a theta_dem

- **Potential and gap.** Potential is a Cobb-Douglas production-function object over
  exogenous trends, reading **actual capital** but trend labour inputs (eq 39–41, pp. 29-30 —
  the same convention AUSPAC uses). The gap itself is *estimated in a satellite* (WAPRO, a
  Kalman-filter state-space block) and treated as exogenous-consistent in the main model
  (App B.4, pp. 79-85); in simulation it moves one-for-one with aggregate demand against the
  exogenous potential — effectively an identity gap.
- **Policy.** An active Taylor-type rule on the 3-month rate reacting to the inflation gap,
  the change in inflation, and the **change** in the output gap — a speed-limit term, not the
  gap level (eq 48, pp. 36-37).
- **The accelerators consume GROWTH, not the gap level.** Business investment carries
  `theta^ib·Δy(−1)` with **theta^ib calibrated at 0.5** (FRB/US convention, eq 14, pp. 18-19);
  residential carries de-trended GDP growth (pp. 19-20). Both regressors are stationary *by
  construction*. **No behavioural equation in ECB-BASE reads an undamped gap LEVEL** — which
  is exactly the object our multiplier-accelerator loop ran through (`b3_ib` on the level).
- **No theta_dem analog exists** (searched: demand block, WAPRO, closing conditions). What
  substitutes for it is the **Base-VAR expectations discipline**: every PAC expectation comes
  from a VAR whose long-run attractor for the output gap is **hard-pinned at zero**
  (App A.2, eq A.13, pp. 64-65) — so every agent's expected target path embeds gap closure.
  The demand-to-potential pull that AUSPAC implements *mechanically in the realized dynamics*
  (`theta_dem`), ECB-BASE implements *in the expectations layer*. Additional dampers: the
  financial block's premia/spreads load positively on the expected gap (eq 51/53, pp. 38-39),
  and permanent-income/fiscal/trade targets are all tied to potential or trend.
- **Stability evidence is asserted, not spectral**: the paper reports convergence to the BGP
  and hump-shaped IRFs, but **no eigenvalue analysis anywhere** — our near-unit complex-pair
  failure mode would be invisible in their reported diagnostics too.

**How to state AUSPAC's position now (final form, §5b):** the output gap is an identity over
a VA-content demand accumulator; the pQ/employment readers consume it directly, and the
investment accelerator consumes its lagged change — the family's own growth convention, which
also matches `b3_ib`'s estimation pedigree (the level-gap alternative is unidentified on AU
data: t = −0.14, `evidence/gapfix/b3ib_levelgap_results.txt`). `theta_dem = 0.05` retains
only its original long-run reconciliation duties. The intermediate level-form configuration
(readers on the gap level, `theta_dem` raised to 0.15 as the loop damper) is retained in §5
as the measured record of WHY the family's growth convention is load-bearing.

**A scoped alternative worth tabling with the team:** re-specifying the investment SR term to
the ECB-BASE growth form (`theta·Δy(−1)`, calibrated) would remove the loop at source and
could allow `theta_dem` to fall back toward 0.05. We have not adopted this — it trades an
estimated-on-AU-data object for a calibrated import — but it is the natural experiment if the
team argues the growth form is the family's load-bearing choice.

**Questions we want to put to the ECB-BASE team:**
1. Does ECB-MC/ECB-BASE exhibit near-unit *complex* pairs (endogenous investment cycles) in
   its spectrum, and do you monitor spectrum shape as an acceptance criterion, or only
   determinacy and IRF sanity? (Our failure mode was BK-invisible.)
2. **Confirming our reading of WP 2315:** your accelerators consume GDP *growth* (business:
   `theta^ib·Δy(−1)` at the calibrated 0.5; residential: de-trended Δy), never a gap *level*.
   Was a gap-level accelerator ever tried and rejected — and if so, did you observe the
   multiplier-accelerator cycle we found (a barely-damped ~14-year complex pair)? Or is the
   growth form inherited from FRB/US without that experiment?
3. **Also confirming:** we find no demand-to-potential EC device in ECB-BASE; the pull comes
   from the Base-VAR expectations whose gap attractor is hard-pinned at zero (App A.13). Do
   you regard that attractor-pinning as *load-bearing for demand-side stability* — i.e.
   would ECB-BASE remain non-cyclical if expectations were frozen or the attractor freed?
   (Our `theta_dem` is the mechanical substitute for exactly this discipline, because our
   belief layer is deliberately frozen.)
4. Your published equations carry the companion expectation as unrolled terms over the state
   vector — when your realized-gap definition changes, do you re-estimate/regenerate the
   companion, and how do you handle the transition risk we call the "belief seam"? (We froze
   the expectation side deliberately; the June 2026 test of making beliefs consistent with the
   realized law amplified the monetary response ~3.6×.)
5. We ended up adopting your growth form (§5b) after measuring the level form's cycle — but
   the AU data cannot rank the two (the level-gap re-estimation is fully insignificant,
   t = −0.14, and 0.69's own regression was on a growth gap). Is there euro-area evidence
   behind the family's growth convention beyond FRB/US inheritance — e.g. was a level form
   ever estimated and rejected on EA data?
6. Your short-run closure accepts `Y^d ≠ Y^s` with hours-per-worker as the reconciliation
   margin and equality only in the long run (eq B.72-73), and there is no economy-wide
   statistical-discrepancy variable. We carry an explicit report-only discrepancy
   (`sd_gap`, §7 below) that peaks at the size of the output gap itself under monetary
   shocks. Do you track the implied E-vs-P divergence in simulation, and how large is it?

## 7. Demand vs value-added: how AUSPAC reconciles the two, and what it costs under simulation

A natural ECB question: our identity gap is built over a *demand* accumulator — but demand
(expenditure) and value-added are not the same object. How different are they, and does the
difference contaminate the identity design?

**How the reconciliation is built.** AUSPAC resolves demand≠VA *at source*: the demand
accumulator `ln_Q_nm_dem` weights each expenditure component by its **domestic VA content**
(post-2026-08-03 rescale: `m_c=0.528, m_ib=m_ih=0.661, m_g=0.295, m_x=0.339` — these are now
*derived* parameters, raw 2021-22 I-O pins × a closure factor, no longer free literals) —
import content is stripped *before* cumulation, so the behavioural identity gap is a
VA-content demand gap, not a gross-expenditure gap. Gross-expenditure GDP exists as a
parallel *report-only* reconciliation layer: `ln_Q_E` error-corrects to production GDP
`ln_Q`, and `sd_gap = yhat_E − yhat_au` is the model's statistical discrepancy. No
behavioural equation reads `yhat_E` or `sd_gap` (verified against the reader graph).

*Revision 2026-08-03:* the content-closure wedge this section originally listed as a
residual seam (Σ wᵢ·mᵢ = 0.5948 vs w_qn_nm = 0.5830 [superseded]; the non-market mirror was
worse, 0.1714 vs 0.1849 [superseded] — the nᵢ contents were 24.5 % too small) is **retired:
the closure now holds by construction** (S = 0.583000000000, rel. resid 1e-13), enforced
three ways — a MATLAB-free checker (`dynare/aux/check_weight_closure.py`, with an
equation-hash guard against silent drift of the demand equations), a hard assert inside the
`check_identities` gate, and pre-commit Check H. Derivation and audit trail:
`research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md`. **One residual seam remains: the
`theta_dem` error-correction itself — see §10 for exactly what it now does and how big it
is.** (One honest caveat carried on the register: the two retired wedges were
opposite-signed, which suggests some VA is misallocated across the market/non-market
boundary in the I-O bridge; the by-construction PASS hides that signal, so it stays a
documented open question rather than a solved one.)

**Measured under simulation** (saved REGIME=0 build, H=200; script + results in
`evidence/gapfix/wedge_*`):

| shock | max\|sd_gap\| | @Q | H=40 | H=200 | max\|sd\|/max\|yhat_au\| |
|---|---|---|---|---|---|
| 100bp monetary | 0.352 % | Q13 | +0.197 | +0.001 | **0.999** |
| permanent +1 % TFP | 0.060 % | Q14 | +0.012 | −0.001 | 0.945 |
| fiscal (1pp G) | 0.175 % | Q11 | +0.004 | −0.000 | 0.440 |

So: **at business-cycle frequency the two gap measures genuinely diverge** — under the
monetary shock the discrepancy peaks at the same size as the output gap itself, because
expenditure-GDP at gross weights double-counts the import content the production side strips
(GDP-E trough −0.71 % vs GDP-P −0.40 %). This is a *real measurement statement*, not a defect:
it is precisely why the behavioural identity gap had to be content-weighted rather than
gross-expenditure — a gross-expenditure gap would overstate demand pressure ~2:1 under
rate shocks. **At long horizons there is no leak**: under the permanent TFP shock both GDP
measures converge to the +1 % level within 0.001 % of each other by H=200 — the
content-closure mismatch does not accumulate, because `theta_dem` re-anchors the demand level
to potential while the E-side EC re-anchors expenditure GDP to production GDP.

**ECB-BASE's version of the same problem:** they also live with short-run demand ≠ supply —
"the demand-supply equality is only imposed in the long-run" (WP 2315 eq B.72-73, p. 86-87) —
with **hours per worker as the short-run reconciliation margin** and no economy-wide
statistical-discrepancy variable (only local devices: an income-side residual GOSMIN, fiscal
items held as shares of potential). So AUSPAC's `sd_gap` layer is *more explicit* than the
family's, not less: we measure the E-vs-P divergence they leave implicit. Question 6 in §6
asks them for their number.

**Relation to the identity-gap issue:** the two designs are the same device applied twice.
`theta_dem` is what makes the *demand* accumulator cointegrate with *potential* (the
stabilisation question of §4–5); the same term is what keeps the *demand* level cointegrated
with *value-added* in the long run (the reconciliation question here). Worth stating to the
ECB team, since their models never need it: in a single-economy national-accounts setup
expenditure ≡ GDP by construction, whereas AUSPAC's bottom-up multi-sector VA build makes
the equivalence an *error-corrected property* rather than an identity. The measured answer
is that the property holds exactly where it must (long run) and deviates exactly where the
data says it should (cycle frequency, import double-counting). *Revision 2026-08-03:* the
duty split is now cleaner than "one parameter, both duties" — the **static** part of the
reconciliation (a uniform expansion of demand mapping to exactly its VA-share of potential)
is by construction and no longer touches `theta_dem` at all; what `theta_dem` retains is the
**dynamic** residual: draining the per-trend wedges that arise because component anchors are
heterogeneous (§10, duty 2).

## 8. One-page chronology

| date | event | where in the model |
|---|---|---|
| ≤2026-06 | Gap as damped behavioural primitive; accumulator config explosive on AU (DSR/nominal-share vortex) | `yhat_nm` :2370, `rho_ynm` :1114 |
| 2026-06-13 | **F2**: ECB residual-gap machinery built live — demand accumulator + identity gap + `theta_dem` EC; GDP bottom-up; `yhat_au` identity. Readers left on the proxy ("cosmetic cleanup, optional") | `ln_Q_nm_dem` :3477, `yhat_nm_resid` :3483, `ln_Q` :2742, `yhat_au` :2366 |
| 2026-06-14 | Belief-regen to realized law tested → −1.405 % → rejected, user-ratified. Frozen-belief seam documented | belief block :2118 ff. |
| 2026-08-01 | A2 adoption: PAC targets become potential-anchored cointegrations (consumption OCOR-form, investment capital-inclusive OITR-form) — repairs the component-EC inheritance channel | `c_hat` :2223, `ib_hat` :2234 |
| 2026-08-01 | Deep-dive: reader map (5 live readers), re-point tested → multiplier-accelerator diagnosis; theta sweep; `rho_ynm=1.0` [superseded] counterfactual re-confirmed dead (live 0.30) | evidence `gapfix/` |
| 2026-08-02 | Adoption pass 1: 5 readers → identity gap (levels); `theta_dem` 0.05→0.15; gates 3/3; pins repinned | :2180, :2291, :2308, :2344, :1546 |
| 2026-08-02 | **Adoption pass 2 (final)**: ib accelerator → ECB-BASE GROWTH form (`b3_ib·Δresid(−1)`, matching its estimation pedigree); `theta_dem` back to 0.05; pQ/n level re-points kept; gates + repin re-run | ib host (:~2334), :1546, b3_ib comment (:~4493) |
| 2026-08-03 | **Weight-closure landing**: mᵢ/nᵢ become DERIVED (raw I-O pins × 0.98539 / × 1.24515), Σwᵢmᵢ = w_qn_nm exact by construction + triple-guarded (checker / `check_identities` assert / pre-commit Check H); `theta_dem=0` stress gate built and first-run (exactly +5 unit roots appear; per-trend wedge matrix measured); `theta_dem`'s duties separated — see §10. Full battery re-passed (BK 3/3, identities, provenance) | `m_*` :~1602, `n_*` :~1786, `gates/check_trend_consistency.m`, `aux/check_weight_closure.py` |

## 9. Addendum (2026-08-02, evening — post-drafting): the third family answer, and the pQ/n loop-gain frontier

Two same-day follow-ups sharpen §6's taxonomy; full records in
`COMPARATOR_CODE_CROSSCHECK_2026-08-02.md` and `evidence/gapfix/pqn_loopgain_sweep.txt`.

**(a) PEER-B is a third family answer, not a near-neighbour.** A full read of the Australian
Treasury PEER-B EViews release (`references/peerb/`) shows its output gap `ygap` has **zero
behavioural readers** — no demand-side level error-corrects to potential anywhere (government
demand ECs to *actual* GDP), and the only live potential object is the trend growth rate as
drift. PEER-B stabilises entirely through the unemployment-gap→wage→policy chain. The family
taxonomy is therefore: **ECB-BASE** disciplines a live gap in expectations (the pinned
attractor); **AUSPAC** disciplines a live gap mechanically (`theta_dem` + growth-form
accelerator); **peer AU models never let a gap into behaviour at all** (report-only /
exogenous-HP potential). This strengthens question 3: attractor-pinning and `theta_dem` are
the only two *in-behaviour* disciplines in the set, one per model that needs one.

**(b) The pQ/n level readers are measured loop-safe.** An eigen-sensitivity sweep of the
four remaining level readers (a_pQ_y, a_n_y, b2_pQ, b5_n; REGIME=0, per-point Jacobian +
eig + H=200 IRF) finds the price-side readers stability-inert even at 16–23× (flat Phillips
⇒ ~zero loop gain), the employment target the only live single direction (a 35q pair at
modulus 0.9884 at 6×), and the §4-class pathology re-emerging only with **all four readers
jointly at ~8× theory-signed magnitude** (modulus 0.9990, 31.4q, condensing into the same
DSR/u_meas eigenvector family as every prior instability). With ib on the growth form, no
plausible re-estimation re-opens the loop. The asymmetry flagged at the end of §5 —
realized-dynamics readers as our substitute for your expectations discipline — thus carries
a measured safety margin, which we can now quote in the discussion.

## 10. What `theta_dem` is, exactly — the post-landing statement (2026-08-03)

*This section is the self-contained answer to "what does `theta_dem` do in the current
model", written after the 2026-08-03 weight-closure landing separated and measured each of
its duties. It uses the live variable names (`yhat_nm_dem`, `ln_Q_nm_dem`). Evidence:
`research/model_build/accounting_identities/weight_closure_2026-08-02/` (specs, checker dry-runs, gate reports) and
`dynare/diagnostics/theta_dem_magnitude.m` (the simulation numbers below).*

### 10.1 Where it sits — two terms, nowhere else

`theta_dem = 0.05` appears in exactly one live behavioural place, the market demand
accumulator's growth equation, with a mirrored twin in the non-market block:

```
dln_Q_nm_dem  = [VA-content-weighted component demand growth] − theta_dem·yhat_nm_dem(−1)     + BGP offset
dln_Q_nmk_dem = [non-market-content demand growth]            − theta_dem_nmk·yhat_nmk_dem(−1) + BGP offset
```

where `yhat_nm_dem = ln_Q_nm_dem − w_qn_nm·ln_QN_nm` is the identity output gap (demand-VA
level minus the potential contribution). No behavioural equation reads `theta_dem` anywhere
else: the price, employment, and investment equations consume the *gap* (levels for pQ/n,
the lagged change for the investment accelerator), never the EC term. The only other
occurrences are the report-only division-satellite tilts, which inherit `(1−theta_dem)` as
an AR root by construction.

So the plain-language statement is: **each quarter, market demand growth is pulled down
(up) by 5 % of last quarter's standing gap between the cumulated demand level and
potential.** That is the entire mechanism.

### 10.2 What it does — three duties, now separated and measured

**Duty 1 — covering for aggregation inconsistency: RETIRED (2026-08-03).** Until the
closure landing, the adding-up between the demand weights and the VA share did not hold
(market Σwᵢmᵢ = 0.5916 vs 0.583 [superseded]; non-market 0.1714 vs 0.1849 [superseded]) —
so *every* permanent shock mechanically injected a phantom wedge into the identity gap that
`theta_dem` then had to drain. The contents are now derived parameters and the closure is
exact (1e-13) and triple-guarded. `theta_dem` no longer compensates for any accounting
defect. This matters for the ECB conversation: the parameter can no longer be dismissed as
a patch over a calibration error.

**Duty 2 — draining the residual trend wedges: the real economics, now measured per trend.**
Component demand targets anchor to heterogeneous trends (exports to world demand,
consumption to permanent income net of foreign-owned mining, government to potential), so a
*non-uniform* permanent shock still moves the demand-content sum and the potential
contribution by different amounts — a genuine, GE-determined wedge that something must
reconcile. The new stress gate (`check_trend_consistency`: solve, set
`theta_dem = theta_dem_nmk = 0`, re-solve, H=200 permanent-shock IRFs) measures exactly
what `theta_dem` is left to drain, per trend (settled `yhat_nm_dem` per +1 % shock,
θ=0 counterfactual):

| permanent shock | wedge without theta_dem | with theta_dem = 0.05 |
|---|---|---|
| labour-augmenting productivity | −0.096 % | → 0 (settled-zero) |
| global productivity composite | −0.109 % | → 0 |
| population level | −0.095 % | → 0 |
| world demand | **−0.0125 %** | → 0 |
| permanent ToT (+10 %) | +0.37 % (still drifting @Q200) | slow drain |
| permanent nominal FX | ≈ 0 | ≈ 0 |

Two lessons in that table. First, the wedges are **small relative to the shocks** —
`theta_dem` is reconciling residuals of order 0.1 %, not steering the economy. Second,
**first-round algebra badly over-predicts them**: the arithmetic said the world-demand
wedge should be −0.032; the GE measurement says −0.0125 and non-monotone, because RER and
income feedbacks do most of the reconciliation. That measurement is what killed the
proposal to re-derive `kappa_xq` as a closure-consistent parameter — the wedge it would
have addressed barely exists in general equilibrium.

**Duty 3 — anchoring the unit roots: irreducible in this architecture.** With
`theta_dem = 0` the model still solves and nothing explodes — exactly **+5 unit roots**
appear (the two severed demand-potential cointegrations plus the three satellite tilts) and
the identity gaps become random walks around potential. In a backward-expectations model
there is no transversality condition to rule that out, and AUSPAC's belief layer is
deliberately frozen (§5), so the anchor must be mechanical. This is the duty that can never
go to zero — only the *size* of what flows through it (duty 2) can shrink.

### 10.3 Magnitude — measured, not asserted

From `dynare/diagnostics/theta_dem_magnitude.m` (H=5000 stochastic simulation, production
REGIME=0, post-rescale build, 2026-08-03):

- **Coefficient:** 0.05/quarter. Through the EC channel alone, a standing gap closes with a
  **half-life of ~13.9 quarters** — each quarter gives back 5 % of the gap.
- **In simulation:** std(`yhat_nm_dem`) = 2.25 %; the EC flow term
  `−theta_dem·yhat_nm_dem(−1)` has std **0.113 %/q**, which is **17 % of the std of
  quarterly demand growth** (0.66 %/q) — a **variance share of ~3 %**. Non-market mirror:
  std 0.039 %/q, ~27 % of its (much smaller) growth std. Largest single-quarter pull over
  5000 quarters: 0.47 %/q.
- **Under a 100 bp monetary shock:** demand growth peaks at 0.30 %/q in Q3; the EC term
  peaks at **0.068 %/q in Q11** — a fifth of the size, eight quarters later. It contributes
  nothing to the impact response; it shapes the give-back tail.

So the honest answer to "is it small?" is: **small in the sense that matters for
transmission — negligible at impact, ~3 % of demand-growth variance, incapable of shaping
any IRF peak — but not vestigial: it is the entire long-run demand-to-potential
reconciliation channel, and switching it off leaves five unit roots and permanent 0.1–0.4 %
wedges after trend shocks.**

### 10.4 The one-paragraph version for the ECB team

`theta_dem = 0.05` is AUSPAC's mechanical implementation of the demand-to-potential pull
that ECB-BASE obtains from its expectations layer (the Base-VAR attractor hard-pinned at a
zero gap, App A.13) and that PEER-B obtains by never letting a gap into behaviour at all.
AUSPAC needs the mechanical form because its belief layer is deliberately frozen and its
bottom-up multi-sector VA build makes demand ≡ value-added an error-corrected property
rather than a national-accounts identity. As of the 2026-08-03 closure landing it no longer
covers for any accounting inconsistency (the weight closure is exact by construction and
guarded in CI); what remains is the economics: it drains measured per-trend residual wedges
of ≤0.11 % (supply trends) to 0.37 % (permanent ToT) with a 14-quarter half-life,
contributes ~3 % of the variance of quarterly demand growth in simulation, and is
absent from every shock's impact response. Its coefficient is calibrated, disclosed, and —
after the stress-gate measurement — deliberately *not* being tuned further: at 0.05 it is
below any business-cycle mechanism and above the zero that would leave the demand
accumulators un-anchored.
