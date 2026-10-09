<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 17fd2eb | flags:  | written: 2026-10-07 -->
# AUSPAC: is the model ready to deploy as a scenario tool at the RBA? A review

Written 2026-10-07 against the model of record (joint blob 3ccc44b8f675, battery L169A, data to 2026Q2, register state §1.-735).
Read-only: no model file, gate, pin or register entry was changed by this review. Nothing was committed.

Every claim is tagged `[stated]` (read in a file or produced by a tool this review ran), `[inferred]` or `[assumed-absent]`. Parameter
values quoted here were read from `python3 auspac/aux/model_facts.py` (FRESH at review time) or from the files named; a number in a
research record is a pointer, not a value.

## 0. Verdict

**Not ready for deployment as an RBA scenario tool. Ready for supervised, internal, exploratory use by its author or a trained
analyst, with every output read against its disclosure list.** The gap is not primarily one of engineering, which is unusually
strong, but of (i) validation that would survive an RBA model-review panel, (ii) transmission on the shocks the Bank uses most (the
exchange rate and the terms of trade), (iii) a model description that exists outside generated Dynare code, and (iv) portability off
one laptop.

The model's own record agrees with this reading more than its headline does. The repository declares the model "deployment-ready for
scenario work in all three regimes" (`PRODUCTION_READY_DECLARATION_v3.md`, Amendments 2–7). That declaration was taken under the
project's own charter, whose exit tiers are long-run neutrality, class-plausible responses and a complete feature set. It is accurate
on those tiers. It is not the same test as "an institution can take this model, run it on its own machines, explain its equations
to a review panel, and publish scenario results from it". On that test the model fails today on identifiable, mostly fixable items.

| use | verdict | why |
|---|---|---|
| Author-run what-if deviations around the model's own baseline, R0, monetary and fiscal legs, 1–3 years, read with the disclosures | **usable now, GDP only with confidence** | solves, walls tight, tied to the published IRFs, GDP responses inside class bands; consumption and unemployment paths over-respond and may carry a specification double count (§3.2b) |
| The same in MCE/HY (announced, fully credible paths, deviations only) | usable, with the regime named on every number | R0/MCE/HY spread is the honest uncertainty band; HY sits outside the R0/MCE bracket |
| Exchange-rate, terms-of-trade, world-demand or import-price scenarios | **not fit** | commodity→AUD impact undershoot, OPPOSED unemployment sign on an appreciation, wrong consumption sign on an import-price rise, world demand at half the class effect |
| Scenarios about the policy rule, r*, the inflation target, or forward guidance under partial credibility | **not fit** | long-run inflation response below one, no neutral-rate term, price-level-path anchor, no unannounced-surprise option in MCE/HY |
| Baseline forecast of record, or scenarios whose level paths are published | **not fit** | no out-of-sample skill, a launch unemployment swing of +1.3 pp by Q8, recursion fails at every post-2019 origin |
| Nominal, fiscal-sustainability, NFA or deflator paths beyond ~10 years | **not fit** | mean-reverting NFA ratio, Baumol drift, nominal discrepancy absorbs half a VA-price rise |
| Handover to RBA analysts; running on RBA infrastructure | **not ready** | no current equation description; paper describes the archived model; ~120 files hardcode the author's home directory; macOS/zsh-only runners |

## 1. What was reviewed, and how

- Read directly by the reviewer: `CLAUDE.md`, the root and `auspac/` READMEs, the register's current-state header and §2–§4, the
  production-ready declaration and its seven amendments, the published class table (`auspac/probes/class_table_report.txt`), the 28
  scenario disclosures, the scenario README and two example reports, the forecast-evaluation report and look-ahead audit
  (`research/forecasting/forecast_evaluation_2026-10-01/`), the IRF-issues programme's final classification, the comparator-overlay
  summary, the paper's introduction, and the policy-rule, price-target and price-host equations in `auspac/model/consumption_joint.mod`.
- Seven read-only evaluator passes (theory consistency, PAC specification, estimation and identification, solution and computation,
  policy fitness, industry layer, documentation and operability) under the repo's own rubric (`.claude/docs/REVIEW_RUBRIC.md`). Their
  reports were not taken on trust: every claim used in §3–§5 below was either checked by the reviewer against the file cited or is
  marked with the evaluator's own tag. Where two evaluators independently reached the same finding it is marked **(×2)** or **(×3)**.
- Not done: no MATLAB was launched, no battery or scenario was run, no estimate was re-computed. The class-table tally in §3.1 was
  recomputed from the report file by this review; the parameter-provenance split in §3.3 is the look-ahead audit's own count.

## 2. What the model is (facts the verdict rests on)

- A difference-form (dd) PAC model on Dynare 7's native `pac_model` / `pac_target_info` stack: 483 endogenous (74 auxiliaries),
  163 shocks, 785 parameters, ten PAC hosts (consumption, business and dwelling investment, mining, employment, wages, VA prices,
  exports, imports, government). Three expectation regimes: R0 (backward, an insulated belief VAR with frozen h-vectors), MCE (full
  model-consistent, perfect foresight), HY (financial markets forward). `[stated: declaration Amendment 3; auspac/README.md]`
- Solved nonlinearly in levels, without a steady state or balanced-growth path; the forward regimes use a terminal condition derived
  once at 2T = 400 and held fixed. `[stated: auspac/README.md PF sections]`
- Estimated block by block (dyn_ols targets, SUR companions, NLS hosts) on 1995Q1–2026Q2 under rule R89: adopt an Australian estimate
  only when |t| ≥ 1.96, otherwise keep the value ported from the archived model. `[stated: block reports]`
- Record battery L169A: NO KILL; LR1/LR2/LR4 exact at T = 200 in all regimes; LR3 (temporary shocks leave no trace) met under the
  principal's R100 tolerance with 37 slow-mode rows disclosed; guard sweep 26/26. `[stated: declaration Amendment 7]`
- A scenario tool (`auspac/scenario/`) that conditions paths by residual inversion (R0) or whole-path Newton (MCE/HY), ties every
  run to the published IRF table (C-EQ to 1e-9, C-CT), prints bands in R0 only, and prints 28 disclosures on every report; plus an
  optimal-control port in all three regimes. All 13 shipped examples read WALLS PASS on the committed tree. `[stated]`

## 3. Findings

### 3.1 Transmission and impulse responses

Tally of the published class table recomputed by this review from `class_table_report.txt` (40 banded cells per regime):

| regime | INSIDE its class band |
|---|---|
| R0 | 19 / 40 |
| MCE | 24 / 40 |
| HY | 17 / 40 |

The bands are comparators and are warnings by ruling, not blockers. Several are degenerate (single-source, e.g. the exchange-rate
unemployment band 0.353..0.353), so the counts are soft in both directions. **(×2)**

**Monetary transmission is the model's strongest exhibit and is defensible.** On +100 bp for one quarter the GDP trough is −0.54 %
(R0), −0.45 % (MCE), −0.67 % (HY) at Q7–Q9, all inside the class band and in the neighbourhood of MARTIN's published response
(`class_bands.txt` cites MARTIN −0.45; approximate recall, no RBA document is in the repo). Investment, dwellings, exports, imports
and the real exchange rate are inside in all three regimes; timing is right (housing and investment first, unemployment and CPI
lagging). `[stated: class_table_report.txt eps_i block]` Three legs sit outside and are disclosed: consumption (−0.65/−0.42/−0.71 %
against −0.30..−0.12; disclosure 11, the real-rate term "acts twice"), unemployment (+0.29/+0.13/+0.36 pp against +0.11..+0.22;
disclosure 1, an upper bound), and CPI y/y (−0.17/−0.16/−0.19 pp against the class's −0.157..−0.054, though inside the RBA band
quoted in `CLAUDE.md`). **The RBA-band row exists in `class_bands.txt` but the class-table probe records it as "NOT compared"**, so
the "inside the RBA band" statement in disclosure 3 is not scored in the published table. `[stated: class_table_report.txt:709-710]`

**HY is the most contractionary regime and lies outside the R0/MCE bracket** (disclosed at D4). No scenario document says which
regime an RBA user should treat as central. The R0/MCE/HY spread (unemployment +0.13 to +0.36 pp) is the honest uncertainty band and
should be presented as such. **(×2)**

**The R0 ten-year yield does not move on impact of a rate shock** (0.00 pp at Q1; disclosure 20), a property of the insulated belief
VAR, which is a closed item. R0 scenarios therefore cannot speak to term-structure or mortgage-rate pass-through, which an RBA analyst
reads first. MCE/HY give +0.39/+0.34 pp, outside the class band but inside the `CLAUDE.md` event-study band. **(×2)**

**The exchange-rate and commodity channel is where the model is weakest, and it is the RBA's most-used shock.**
- On a 10 % appreciation, unemployment is **−0.61 pp at Q16 in R0 and HY** where the archived model gave +0.57: the table itself
  labels this "OPPOSED … AUSPAC-OWN of the worst kind". The path is two-lobed (+0.19 pp at Q2 then −0.61; disclosure 16, the CES
  real-wage hiring leg). A 10 % appreciation that lowers GDP 1.25 % and lowers unemployment in year two is not defensible to an
  Australian audience. `[stated: class_table_report.txt:108-112]` **(×2)**
  **→ DIAGNOSED (DB5.1, §1.-749): the Q16 lobe is carried by the employment hat's real-wage leg. HALVED by DB1.4 (§1.-754: −0.61 → −0.26 pp, ratio 1.33 → 0.73). The class's contemporaneous real-wage form (DB5.6) was built and tested in a clone and NOT adopted (§1.-756/-757: ratio 0.51 against a bar of 0.50; the price shock's employment swing 2.5×); the remaining lobe stays disclosed.**
- The commodity→AUD **impact** elasticity: register §4 item 4.3 records the data estimate at 0.22–0.27 against a model value of
  about 0.019, a ~12× undershoot, with the candidate mechanism rejected. That measurement is from the archived model (July 2026),
  but the dd model ports the same exchange-rate law with the reference's calibrated UIP loading (disclosure 18), so this review
  carries it as `[inferred]` live. **(×3)** The exchange-rate cushion the RBA treats as the terms-of-trade shock absorber is nearly
  absent on impact.
- Terms of trade +10 % permanent: GDP +0.64 % at Q200 against a class band 0.33..0.35, real exchange rate −2.1 % against −1.5..−1,
  CPI +0.11 against 0.01..0.10; the foreign-owned mining income slice over-subtracts in the consumption anchor (F-DH5a, closed as not
  landable); a permanent output-gap trace of about +0.25 %. All disclosed (item 4). `[stated]`
- An imported-fuel price rise with the rate held **raises** consumption (+0.05 %) and dwelling investment (+0.32 %) because the
  consumption real rate reads headline CPI and no import-price income channel exists. The fix was built, worked in scratch, and was
  reverted because it moved the no-shock baseline (IR8.2; parked at §4 4.12). Any commodity or import-price scenario carries the
  wrong consumption sign. `[stated: disclosure 11; register §1.-730]` **(×3)**
- World demand +1 % permanent delivers about half the class's GDP effect (+0.085 % vs +0.105..+0.21) because resource exports are
  capacity-set (a disclosed departure), and business investment responds with the wrong sign (−0.17 vs +0.165..+0.55). A China
  slowdown scenario can only enter through commodity prices. `[stated: class_table_report.txt:283,350; disclosure 12]` **(×2)**

**Fiscal:** the GDP multiplier (+1.15 at peak per 1 % of GDP) is inside the band. Business investment falls (−1.05/−1.06/−1.99 %
against +0.58..+1.32, inherited), unemployment over-responds (−0.49 pp, half of it public-sector hiring, disclosure 15), and the
policy rate rises more than the class (+0.34 vs 0.22..0.28). `[stated: eps_g block]`

### 3.2 Theory and the nominal anchor

- **The price block is anchored to the inflation-target price-level path, not to a unit-labour-cost markup.** Checked by this
  review in the compiled model: the price host error-corrects to `AU_PQ_TARGET = AU_PQ_O + hat`, where `AU_PQ_O` is the log price
  level minus its own cumulated deviation from the target inflation path (`consumption_joint.mod:2560-2567, 2654`); the wage/ULC gap
  enters only as a short-run leg. `[stated]` This is price-level targeting by construction. Its consequences are disclosed (item 17):
  a tightening's price level round-trips (−0.30 % at Q12, +0.11 % at Q28) with CPI inflation overshooting +0.16 pp at Q21; a
  permanent productivity rise lowers inflation in year one and raises it afterwards. An RBA reader will see a disinflation followed by
  a reflation and ask why. The `auspac/README.md` text saying the price target imposes homogeneity in trend ULC describes an earlier
  state. **(×2)**
- **The policy rule's long-run inflation response is below one and it carries no neutral-rate term.** Live values
  (`model_facts.py`): smoothing 0.9525, inflation 0.0380, slack −0.0273 on the rate gap (`consumption_joint.mod:2243`); the implied
  long-run inflation response is 0.038/(1−0.9525) ≈ 0.80, and the inflation gap is measured against an anchor that itself loads
  lagged headline inflation, so the effective response is lower still. The unconstrained Australian fit gives 1.23 but ships only the
  smoothing and inflation legs conditional on the ported slack weight (`policy_block_report.txt:40-49, 84-89`). `[stated]` Nominal
  stability is delivered by the price-level anchor and the slack term, not by the Taylor principle; the rule also reads lagged gaps so
  it does not react in the impact quarter (disclosure 19); and permanent demand-composition shocks leave permanent gaps because there
  is no r* (disclosure 7). The model should not be used for rule-coefficient or neutral-rate experiments without this being stated.
  **(×2)**
- **R0 "partnered" conditioning is a sequence of surprise innovations fed to the belief partner for the policy rate and exchange
  rate only; other drivers leave the belief VAR insulated** (disclosure 8). The choice moves a four-quarter +100 bp hold's GDP trough
  from −0.38 % (naive) to −0.62 % (partnered). MCE/HY paths are announced and fully credible, on different baseline calibration pairs
  (disclosure 9). R0 and the forward regimes are different experiments, and their quantitative differences mix regime and convention.
  **(×2)**
- **Net foreign assets are a mean-reverting ratio, not an accumulation of the current account**: a −θ·NFA leakage and a revaluation
  term sit between ΔNFA and the current-account gap (`consumption_joint.mod:2447, 2450`; evaluator-read, `[stated]`). With the
  government deflator's Baumol drift (disclosure 5) and the nominal discrepancy (disclosure 26), nominal stock and ratio paths are not
  reliable past roughly ten years.
- Long-run neutrality holds where the charter asked: permanent supply shocks scale output 1:1 exactly in every regime; temporary
  shocks leave a slow mode with a ~30-quarter half-life (inside the class's range) and a GDP trace of −0.02 % at Q200. This is a real
  strength relative to the family. `[stated: declaration Amendment 1]`

### 3.2b The PAC specification (the hosts, their speeds, the regimes)

- **The PAC machinery itself is well built** `[stated]`: six composite-target hosts on native Dynare `pac_model`/`pac_target_info`
  (`consumption_joint.mod:2180, 2261, 2357, 2483, 2531, 2561`), h-vectors and growth-neutrality terms re-minted at the speeds in
  use, EC signs and log-against-log targets correct on every host, visible `/100` bridges on the cross-class short-run legs, and a
  generated (not hand-copied) MCE transform certified bit-identical to native Dynare MCE at ar = 0.
- **A candidate specification defect, raised by the PAC evaluator and consistent with the literals this review checked
  `[inferred: derivation; literals stated]`.** The hosts error-correct on the FULL composite target (a deliberate convention, §1.-74,
  chosen because `pac_target_nonstationary` cut transmission ~8×), while the stationary components are declared `kind ll`
  (`blocks/consumption.mod:409-432`), for which Dynare's h-vector forecasts future LEVELS at gain A(1)A(β). In the consumption host
  the rate gap therefore acts through the EC (0.2006 × the target's rate term) and again through the belief expectation
  (h = +0.1416 on `AU_I_GAP(-1)`, `consumption_joint.mod:1254`); a consistent BDT form forecasting target changes would damp rather
  than add. The evaluator's arithmetic puts the over-count at ~2.4× for consumption and ~2.7× for employment, which is the size of the
  disclosed consumption over-response (disclosure 11: −0.65/−0.42/−0.71 % against −0.30..−0.12) and a candidate for part of the
  Okun over-response; the regimes that keep the backward `ll` PAC (R0 and HY) are the over-responders and MCE, which forecasts
  changes, is closest to the band. The archived model's own mining satellite documents the same mechanism and fixed it by forcing
  `dl` (`archive/aux/aux_business_inv_m.mod:238-245`). **This is not confirmed by a run.** The test is cheap: decompose each host's
  Δy on +100 bp into the EC term and Σ weight·`pe_*` quarter by quarter (same sign ⇒ double count); the remedy, if confirmed, is `dl`
  on the gap components or the EC on the nonstationary part, then re-mint and re-score. Because §1.-74 is a ruled convention this is
  a question for the principal, carried here with its test, not a re-litigation. **(×1, but it explains ×3 findings)**
  **→ CONFIRMED by the test (DB1.1–1.3, register §1.-738: S8 consumption +0.66, employment +0.81, business investment +3.05, prices +0.59, mining control −0.19) and REMEDIED by row DB1.4 (§1.-754, battery DB1L1): the seven gap components are `kind dl`; S8 −0.32/−0.22/−0.44 on consumption, employment, prices; business investment +2.40 (partial, R195 (2c), disclosure 34); consumption per +100 bp −0.31/−0.42/−0.34 %.**
- **None of the six EC speeds is identified on Australian data in the dd form.** All six are ported; the native dd NLS estimates are
  4–10× slower (employment 0.051 vs 0.503, dwellings 0.064 vs 0.540, mining 0.013 vs 0.127, business investment 0.024 vs 0.096,
  prices degenerate at 0, consumption not estimated) `[stated: block reports, checked]`. Of the 15 speed and lag coefficients, two
  are dd-estimated, both conditional on the ported EC. The scenario disclosures do not say this; the only mention is a table cell in
  the declaration. **(×2)**
  **→ SHARPENED by DB2.2 (§1.-763): the block reports now carry a t AGAINST the carried value for every testable coefficient; the AU data REJECT the six testable ported EC speeds at 5 % (t −2.2 to −29.5) and three ported lags, and do not distinguish 10 others. The limitations note says so; DB2.4/DB2.5 carry the rejected ports to the principal.**
- **Estimating an AR lag conditional on a fast imposed EC produces oscillating hosts** `[inferred: evaluator's root arithmetic]`:
  employment (ec 0.503, lag 0.798) has a dominant complex root pair of modulus ~0.90 and period ~8 quarters; dwellings ~0.75 and ~8
  quarters. This is a plausible contributor to the two-lobed unemployment paths (disclosure 16), the launch momentum (disclosure 6)
  and the unemployment forecast errors. No block report prints host roots. **(×2, independently from theory and estimation reads)**
- **R0 and MCE are not the same equation family**: the m=1 recursion forecasts changes of the live target, drops the AR lags (exact
  only at ar = 0; the measured wedge on dwellings was 1.3e-2 at ar 0.29 and has not been re-measured at the current 0.57), deletes
  growth neutrality (level offsets of up to −1.6 %), and uses a uniform β = 0.98. The recursion is a closed item; the risk is that
  cross-regime IRF differences mix expectation formation with specification. `[stated: build_joint_mce.m; register §1.-310]`
- The belief target and the live target differ (consumption's belief target loads the income ratio at 1.0, the live target through
  `AU_PV_YH` at 0.15; business investment's belief target carries the output gap, the live one does not), inherited from the
  reference: R0 transmission runs partly through expectations of an object the host never converges to. `[stated]`

### 3.3 Estimation, identification and provenance

- **About 14 % of the 785 joint parameters move with the data; about 48 % are ported from the archived model; the rest are typed,
  switches or frozen companion h-vectors** (the forecast evaluation's own look-ahead audit, `E2_LOOKAHEAD_AUDIT.md §4`). Of the 109
  data-dependent parameters, about 25 are estimated behavioural coefficients; the adopted-on-AU-data behavioural set is roughly a
  dozen (two Taylor legs, two employment legs, the wage and dwelling lags, two resource-export speeds, a few financial terms).
  `[stated]` **(×2)**
- **The slopes that drive monetary scenarios are calibrated, ported or unidentified**: the price host's demand leg is calibrated to
  FR-BDF (0.09) because the AU estimate was wrong-signed and insignificant, and that calibration is what lands the CPI response in
  the RBA band (disclosure 3); the user-cost capital-gain smoother is ECB-MC's 0.975 (disclosure 10); the UIP loading is the
  reference's 0.0185 (disclosure 18); the consumption real-rate term is FR-BDF's anchor, kept by ruling R155 because AU data cannot
  reject it (disclosure 11); the Taylor slack weight is ported (t −1.02 natively); the import EC speed is ported (t 1.87).
  `[stated: block reports, DISCLOSURES.txt]` **(×2)** Calibrating the demand leg to land inside a comparator band sits close to the
  project's own rule against imposing stylised facts; it is disclosed, but a policy user should know the headline disinflation number
  rests on it.
- **The NAIRU is an HP(1e5) filter of the unemployment rate, a "named debt"**; two structural constructions failed and are documented
  (`auspac/README.md`); the u* gap is an exogenous AR(0.97); the CES σ and α are typed. Output-gap and slack conclusions carry no
  standard error. **(×2)**
- **The pandemic treatment is inconsistent across equations**: employment and the hours share are estimated excluding 2020Q1–2021Q4;
  wages, dwellings and the policy rule use the full sample; the ported values come from the archived model's sample. No break or
  rolling-window table exists. `[stated: block reports; assumed-absent for break tests]`
- **Parameter uncertainty is propagated only as a lower bound**: the R0 "parameter" fan draws the six R89-estimated speeds and
  nothing else, so the deviation bands (e.g. GDP −0.62 % with a fan of [−0.67, −0.57] at Q8) will be read as spurious precision.
  `[stated: EXAMPLE_policy_rate/report.txt; scenario/README.md]` **(×2)**
- Strengths worth stating: the adoption rule is mechanical and coded; native-versus-ported comparators are printed per block; the
  stricter test against the anchor is applied; the COVID exclusion where used is explicit with the full-sample comparator shown.

### 3.4 Validation

- **No demonstrated out-of-sample skill.** The pre-registered recursive evaluation (T2) ran at 25 of 43 ex-COVID origins, all
  pre-2018. The model beat AR(BIC) in 3 of 16 headline cells (1 significant; AR significantly better in 8) and **no-change in 0 of
  16** (no-change significantly better in 11). Unemployment RMSE is 3.3–7.5× AR's at every horizon, driven by a systematic launch
  dive (−0.60 pp at h = 1 against an outturn of about zero); GDP growth 1.5–4.6× AR. Conditioning on exogenous outturns does not
  help. `[stated: REPORT.md §1, §4]` The archived model gave the same answer (D26). For a scenario tool the deviations matter more
  than the levels, but the same dynamics generate both, and the conditional run shows no gain.
- **The model cannot be run recursively at any origin from 2019Q2 to 2024Q2**: solver stalls (R130), WALL 1 misses on the exchange
  rate gap, a negative GDP remainder at the launch, and, after the IR4 tool fixes, six of eight post-COVID re-fits whose own no-shock
  paths diverge in prices within 6–12 quarters under every solver (register §1.-727). The one episode that tests the model is the one
  it cannot replay. `[stated]` **(×3)**
- **No historical-episode backtest** (GFC, mining boom and unwind) exists; the 2019–2026 exercise is a Shapley decomposition of
  residual groups that "mostly measures standing wedges". The RBA published-forecast comparison and a real-time-vintage rerun are
  deferred (R158). `[stated: REPORT.md §7, §9; assumed-absent for episode backtests]` **(×2)**
- **The MARTIN comparison is qualitative and in the archived model's paper only**; `class_bands.txt` cites MARTIN numbers for a few
  cells with no retrievable source in the repo (the comparator PDFs are gitignored). There is no side-by-side table of the dd model
  against MARTIN, the RBA SVAR literature or the event-study evidence. `[stated; assumed-absent]`
- **The launch unemployment swing**: the no-shock baseline carries a u-gap of +0.13 pp at Q1 rising to +1.27 pp at Q8 (disclosure 6).
  At historical origins the model's 8-quarter forecast rises of this size were 96.5 % unrealised. It is disclosed as a launch property
  and scenarios publish deviations, but nothing tests whether the state-dependence of a nonlinear model lets the swing contaminate
  the deviations. `[stated: REPORT.md §6]` **(×3)**

### 3.5 Computation, solvers and the baseline

Strengths `[stated]`: the solves are fully nonlinear (no linearisation); the forward regimes assert a relative residual < 1e-10
(observed ~1e-14); the backward solver has a visible fallback chain (default, then solve_algo 9/0/2, with a non-finite check and a
throw); `run_scenario.sh` refuses stale calibration, refuses a class table scored on another model, proves a re-run by report mtime,
and wraps itself in `caffeinate`; failures surface as aborts or refusals rather than stale passes.

Risks:
- **No stability, uniqueness or shock-size validation of the nonlinear system.** There is no Blanchard–Kahn equivalent for the dd
  model (the BK gates exist only for the frozen reference); stability evidence is "it did not diverge plus reversion walls"; the
  examples are single-size shocks. An RBA user running a 300 bp move or a large commodity shock has no stated validity range.
  `[stated; evaluator grep]`
- **Forward-regime deviations rest on a derived terminal condition with an unmeasured horizon sensitivity on the published
  scenarios** (LEG C ≈ 1.2e-4 relative at T = 200 vs 400 on the exhibits; the scenario tool caps H at 160; no T = 300 re-solve of a
  published scenario exists). Probably acceptable at 8–40 quarters, but not shown. `[stated: auspac/README.md; inferred]`
- **The no-shock baseline is usable only to about Q137** by the README's own measurement (demand shares leave a [0.5×, 2×] band;
  the backward Newton fails ~Q558); the theory evaluator notes that text pre-dates the trend-ON default and may be stale, and no
  current T_valid is recorded. Scenarios run T = 200. `[stated; unresolved]`
- **Vintage-update robustness**: short post-COVID re-fits diverge; there is no automated pre-release check beyond a pilot abort and
  Check RC. A future vintage that lands on a bad re-fit has no safe landing. `[stated: register §1.-727]`
- **The guard sweep prints 26 verdicts and never aggregates or exits non-zero**; an empty verdict would pass silently.
  `[stated: run_guard_sweep.sh]`
- **Run times**: R0 scenario ~22 s; MCE 3–9 min; HY optimal control ~40 min; a scenario with bands ~20 min; the fast battery ~1 h on
  an 8 GB laptop that pages and sleeps. Batch-feasible, not interactive. `[stated: scenario/README.md; CLAUDE.md]`

### 3.6 Industry layer and nominal accounting

- "Five industries" means five GVA accounts (mining, non-mining market, non-market, dwellings, agriculture) with exact real adding-up
  and IO content live in three places (resource-export capacity, the non-market demand index, product taxes). Only mining has its
  own PAC investment block and capacity; the non-mining market sector is the expenditure-side residual; there is one market wage, no
  inter-industry purchases matrix and no cross-industry reallocation margin. Sector-specific shocks (construction, manufacturing,
  services) are not expressible. The industry layer should be described as an accounting disaggregation with a structural mining
  block, not as a multi-industry model. `[stated: simulation/identities/model.inc:17-35, 137-140]`
- **The nominal side is the weakest layer**: the nominal statistical discrepancy absorbs about half of a VA-price rise on impact
  (pass-through to the GDP deflator 0.27 on impact, 0.41 after; disclosure 26); mining and export price levels "drift far ahead of
  any plausible data history" and nominal shares are reliable near launch only (disclosure 28); public investment is one quarter
  late in the record database (disclosure 27). Deflator, nominal GDP, revenue and debt-ratio outputs from a five-year scenario are
  unquantified and should be withheld or caveated. **(×2)**
- Labour: half the fiscal unemployment response is public hiring that follows non-market output; the CES real-wage leg hires on a
  cost-push shock so unemployment can fall while GDP falls (disclosures 15–16).

### 3.7 Documentation, handover and portability

- **There is no current description of the model of record's equations outside generated code.** The paper's Appendices B–D list
  the archived model's equations, variables and 735 parameters; sections S03–S10 contain no reference to the dd model; the
  dd-specific text is well under 5 % of the paper. The dd model's equations exist as `consumption_joint.mod` (3,390 lines, one
  comment), the block `.mod` files (well commented) and uncommented `.inc` identities. The July 2026 RBA briefing deck describes the
  archived model. `[stated: documentation evaluator counts; B_equations.tex:18]` **(×3)**
- **The paper carries dead paths and rename damage** after the 2026-10-01/07 moves: 47 references to folders that no longer exist
  (`dd_auspac/`, `dynare/`, the old research path), an appendix that tells the reader to run a tool at a path that does not exist,
  and sentences where "twin" became "AUSPAC" ("It was built as an AUSPAC of the levels-and-levels form"). Check I checks dimensions,
  not paths or prose, so none of this is guarded. `[stated]`
- **`auspac/README.md` is a 2,022-line build diary**: 88 % of it is a chronological bullet log under one "Conventions" heading, and
  its first screen names variables that no longer exist in the compiled model (`model_facts.py` returns not-found for three of them).
  The root README routes new users to it. `[stated]`
- **The register is an audit trail, not a handover record**: 14,235 lines, 727 numbered §1 entries of which the genuinely open set
  is five bullets in the header; 189 ruling IDs with no index; its own standing text still cites `dynare/` paths. `[stated]`
- **Known weaknesses are scattered across four places** (28 scenario disclosures, eight parked §4 items, the incomplete forecast
  evaluation, the data constructions) and are collected in no single document; the forecast result appears in no operator document.
  `[stated]`
- **The two example scenario reports on disk carry 16 disclosure lines against the 28 now in `DISCLOSURES.txt`** (reports run
  2026-10-06, disclosures extended 2026-10-07). Minor, but exactly the staleness class the project names as its dominant failure mode.
  `[stated: this review's count]`
- **Portability**: 117 `.m` and 6 `.sh` files under `auspac/` hardcode `/Users/davidstephan`; the Dynare path is a user path in
  ~125 files; `run_scenario.sh` hardcodes the MATLAB binary and uses macOS-only `stat`; the guard sweep is zsh; no second-machine run
  and no CI exist. `BOOTSTRAP.md` says "edit them for a different machine". `[stated]` **(×2)**
- **Data**: the US output gap is a construction (BEA growth, extrapolated CBO potential) because FRED and CBO are unreachable from the
  author's machine; `labour_macro_series.csv` has no committed builder; the main panel is a hand-maintained CSV. An institution needs
  a scripted path for every input. `[stated: QUARTERLY_UPDATE_PROCEDURE.md]`
- Prose staleness: the advisory sweep finds 1,584 parameter claims disagreeing with the live models (135 against the dd model),
  which is bounded at commit time by Check G but invisible to an outside reader. `[stated: check_prose_staleness.py --all, run today]`

### 3.8 Governance

The decision record is unusually traceable (189 rulings recorded as register headings; agent-taken decisions marked PROVISIONAL;
a commit map across the history rewrite). Two things an institution must be told explicitly: a substantial share of specification
decisions were taken by an AI agent under delegated instructions ("implement what you recommend"), with the principal's rulings
recorded as the agent's paraphrase rather than the principal's own text; and the comparator papers the class bands are scored
against are gitignored, so the bands cannot be re-derived from the repo. `[stated: documentation evaluator; inferred for the share]`

## 4. What is genuinely good, and should be kept

- Candour: 28 owned, guarded, printed disclosures; a pre-registered forecast evaluation that reports its own negative result; a
  register that records reversions and withdrawn rulings. This is better practice than most institutional models.
- Engineering: self-asserting model state (`model_facts.py`), freshness and stale-report guards, ratchet pins, a frozen reference
  under a pre-commit hook, bit-identical re-runs, correctness walls tied to the published IRFs.
- The long-run properties (exact LR1/LR2/LR4 in all three regimes) and the three-regime machinery, which few semi-structural models
  offer.
- The monetary GDP response, the fiscal GDP multiplier and the optimal-control port.

## 5. What would make it deployable: a programme, in order

> The implementable version of this list, in the repo's workflow conventions (phases DB0–DB9, rows, pre-registration, decision rules
> fixed before measurement, batteries, rulings R189+), is
> `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/WORKFLOW_DEPLOYMENT_BLOCKERS.md` (written 2026-10-07).

1. **Write the model description** for the model of record: equations by block generated from `consumption_joint.mod`, variables
   and units, every parameter with provenance (ESTIMATED-AU with t and sample / PORTED / CALIBRATED / TYPED), and the estimation
   samples. Re-target the paper's §3–§10 and Appendices B–G to it or demote them to a historical appendix; fix the 47 dead paths and
   the rename damage; rebuild or withdraw the RBA deck.
2. **One Known-Limitations note** merging the 28 disclosures, the eight parked §4 items, the forecast-evaluation result and the data
   constructions, with a stated regime recommendation and a stated validity range for shock sizes and horizons.
3. **Validation that a review panel would ask for**: the unemployment launch-dive trace and a hump-free baseline; the solver and
   WALL 1 repairs so recursion runs 2019–2024 and the T2 evaluation completes; GFC and mining-boom episode replications fed outturn
   exogenous paths; the RBA published-forecast comparison; a quantitative AUSPAC-versus-MARTIN/SVAR/event-study table; a shock-scale
   ladder per regime; a T = 300 re-solve of one MCE and one HY published scenario.
4. **Transmission repairs on the Australian shocks**: the commodity→AUD impact channel (4.3), the exchange-rate shock's unemployment
   sign, the import-price real-income channel in gap form (4.12), and a stated position on whether the price-level-path anchor is a
   design intent or a debt.
4b. **The PAC double-count test (§3.2b), first**: it is a one-session R0 decomposition, and if it confirms, it may close the
   consumption and part of the unemployment over-response at once and change the answer to item 4. Alongside it: print host roots in
   every block report, add the native-versus-ported EC speeds to the disclosures, and re-measure the m=1 wedge at the current lags.
5. **Uncertainty**: extend the parameter fan beyond the six estimated speeds to the calibrated legs (price demand leg, UIP loading,
   capital-gain smoother, Taylor weights) or publish a sensitivity table for the key multipliers.
6. **Portability and operations**: one config file for the MATLAB and Dynare paths; a second-machine clone-and-run; an operator guide
   (install, timings, machine requirements, vintage update, how to read walls and disclosures, which pins an operator may touch);
   an aggregated guard-sweep verdict; a vintage-update smoke test that runs the no-shock path to H = 160 and asserts bounded prices;
   scripted builders for every data input; a ruling index and a ten-line open-items statement.
7. **Forward regimes**: an unannounced-surprise option (or a partial-credibility blend) so an SMP-style scenario can be run outside R0.

Items 1, 2 and 6 are documentation and engineering and are weeks of work. Items 3–5 and 7 are research and are the ones that decide
whether the model is credible on Australian shocks; they are months, and some may end as permanent disclosures.

## 6. Disagreements and unverified claims

- The PAC double count (§3.2b) is a derivation on checked literals, not a measurement. The project's §1.-74 record says the
  nonstationary-only EC was "economically wrong" because it cut transmission ~8×; the evaluator's reading is that the ~8× may have
  been the double count itself. Only the decomposition settles it. It also bears on R155 (the consumption anchor's value is closed;
  how it is transmitted is not).
- The theory evaluator reads the README's "no BGP, baseline usable to ~Q137" text as stale against the trend-ON default and the
  derived common growth constant (0.5537 %/q on every demand-side growth parameter). This review could not resolve it without a run;
  a current T_valid measurement is the evidence needed.
- The theory evaluator could not confirm the units of the FX law's NFA leg against the reference (a possible 3.4× scale difference).
  Unverified; flagged for the author.
- The evaluators' recollections of MARTIN responses are approximate; no RBA document is in the repo to check them.
- The commodity→AUD ~12× impact undershoot is a July 2026 measurement on the archived model; its carry-over to the dd model is
  inferred from the ported FX law, not re-measured.

## 7. Addendum 2026-10-09 — what the deployment-blockers programme did with each finding (row DB9.4, register §1.-779)

This addendum is the programme's account, not a new review. The re-scored matrix is
`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db9/READINESS_RESCORE.md` (row DB9.5, a fresh-context
read of this review and the evidence only); `auspac/KNOWN_LIMITATIONS.md` §2 now prints that matrix. §0 above is left as written.

| blocker | end state | what was done (register) |
|---|---|---|
| B1 PAC double count | **PARTLY FIXED** | confirmed on four hosts (§1.-738); removed on consumption, employment and prices by switching seven gap components to `kind dl` (DB1.4, §1.-754, declaration Amendment 8); business investment's only halved, left as built by R195 (2c) and disclosed (line 34) |
| B2 identification and provenance | **DISCLOSED** | provenance table and its guard (DB2.1); native-versus-carried tests in every block report — the data reject the six testable ported EC speeds (DB2.2, §1.-763); likelihood profiles (DB2.4, §1.-764); the ports kept and disclosed by R201 (§1.-772); host roots, calibrated-leg sensitivity, the m=1 wedge measured (DB2.3/2.7/2.6) |
| B3 nominal anchor and rule | **RULED LIMIT** | the price-level-path anchor is the design (R196; the ULC alternative loses the anchor, §1.-742); no r* term (R197); the scenario tool refuses rule, anchor and r* changes (§1.-743) |
| B4 validation | **PARTLY FIXED, mostly disclosed** | the launch dive traced (DB4.2); four episodes replicated (DB4.3, §1.-765); Australian evidence table (DB4.4); shock-scale validity ranges (DB4.6); horizon sensitivity (DB4.7); stability statement (DB4.8); the 18 missing headline origins run on the record's estimates (R200, §1.-773). Out-of-sample skill is unchanged: the pre-registered test still reads 3/16 against AR and 0/16 against no change; the RBA published-forecast comparison stays deferred (R158) |
| B5 the Australian shocks | **PARTLY FIXED** | the import-price real-income channel built in gap form and landed (DB5.3, R202/R203, §1.-776; a fuel rise now lowers consumption); the appreciation's opposed unemployment lobe diagnosed and disclosed after the class-form remedy stopped on its bar (DB5.1, DB5.6, R198b); the world-demand investment sign disclosed as a closed ruling's consequence (DB5.4); the commodity→AUD impact undershoot re-measured at 20–35 % (DB5.2) and **open**: R199's build decision falls due now that DB4.3 has confirmed it on the mining boom |
| B6 handover and portability | **PARTLY FIXED** | a generated equation description (DB6.1); the paper re-targeted to the model of record with the levels model kept as Appendix R (DB6.2, §1.-777); a known-limitations note, an operator guide, a manual README, rulings index (DB6.3–6.6); one config file and the path purge (DB7.1); one-verdict guard sweep (DB7.2); vintage smoke test (DB7.3); scripted data builders and a generated data dictionary (DB7.5); repo hygiene (DB7.6). The second-machine run (DB7.4) is parked: no machine was available (R194) |

Also built, outside the six blockers: forward-regime scenarios as a sequence of unannounced surprises beside the announced path (DB8,
§1.-766). Matrix row 6 (nominal, NFA and deflator paths beyond ten years) maps to no blocker and was not addressed. Still not fit and not
ruled a permanent limit — the next programme's first items (READINESS_RESCORE §(d)): forecast skill and post-COVID re-estimation; the
long-horizon nominal paths; the commodity→AUD decision (R199); the appreciation's opposed unemployment lobe; the terms-of-trade GDP and real
exchange rate outside the class and the fuel→dwellings spike (headline-CPI real rates); partial credibility; the second-machine run; the
monetary unemployment under-response.
