# AU-PAC Structured Technical Review — Audit Findings

> **Source:** `review-transcript.txt` (Claude Code review session, Fable 5 orchestrator, 2026-07-11).
> **Extraction note:** The six `eval-*` subagent outputs were collapsed in the source transcript
> (each shown only as `Done (N tool uses · … tokens · …)` with `ctrl+o to expand`), so their full
> verbatim text is **not recoverable from that transcript** and is not reproduced here. What follows
> is the orchestrator's **synthesis**, transcribed verbatim. Findings are attributed to the lens(es)
> that raised them via the rubric tags (theory, adjustment-cost, industry, estimation, solution,
> policy) and the confidence tags `[stated]` / `[inferred]` / `[assumed-absent]`.
> To regenerate the per-evaluator detail, re-run the review (`claude --agent orchestrator`) and
> expand each subagent result before it scrolls off, or capture each agent's output to a file.

---

## Scope note

The review's framing anticipated a "polynomial adjustment cost" in the nonlinear-cost sense. The
Opus-tier evaluation established this does not apply: the cost functional is the canonical
Tinsley/FRBUS quadratic-in-the-lag-polynomial form (eq 3.12, `03-methodology.md`), with a linear
Euler equation and closed-form discount root χ. Convexity/nonlinearity risks do not bind. The
genuine risks are specification, identification, and operational-discipline risks — reflected below.

---

## Top 5 Strengths

1. **A self-auditing engineering culture rare for this model class** — machine-checked gates
   (`check_bk`, `check_nl` quadratic-scaling cross-solver validation, `check_pac_restrictions` 10/10,
   vintage reproduction 10/11 exact), ~130 dated audit notes, and a paper that discloses its own
   failures (business-investment rejection, exports instability, COVID-driven forecast skill) rather
   than hiding them. *(all six lenses; [stated])*

2. **Theoretically-derived, algebraically verified PAC machinery** — the m=1 MCE recursions are the
   correct discounted LQ representation (verified end-to-end on two blocks); χ/PV objects verified to
   machine precision (`verify_pac_chi_pv.m`); growth-neutrality and cointegration restrictions
   guarded by a real static checker. The suspected sign inconsistency across blocks is a confirmed
   false alarm. *(adjustment-cost, theory; [stated]/[inferred-by-algebra])*

3. **Exact, analytic accounting closure** — analytic steady state (residual 4.4e-16, no numerical
   solve), GDP=ΣVAs with weights summing to 1 enforced in-model, GDP-E error-corrected to GDP-P with
   the discrepancy surfaced as a named diagnostic, sector flow balance closing via `b_ROW`.
   *(theory, industry; [stated])*

4. **The industry split is genuinely structural in its behavioral equations**, and its demand-routing
   is grounded in a real ABS Leontief bridge (`build_io_bridge.m`, 115-product I-O table) — mining is
   rate-insensitive quasi-rent-driven with explicit time-to-build; non-mining runs a CES user-cost
   FOC; dwellings carry a real mortgage-rate transmission channel; foreign ownership of mining is
   netted in three places. Not share-weighted reporting. *(industry; [stated])*

5. **An internally consistent 3-regime expectations architecture** — one compile-time switch derives
   all PV modes; the frozen VAR-branch h-vectors are analytic closed forms
   `h = w·e′(I−βΦ)⁻¹Φ` off the same companion matrix as the live belief states, i.e. genuine
   VAR-consistent expectations in the FRB/US sense, not curve fits. *(theory, adjustment-cost; [stated])*

---

## Top 5 Weaknesses / Risks (severity × likelihood)

### 1. [Critical — flagged independently by two lenses] The PAC's central empirical warrant is unsupported in-repo

The paper's central empirical warrant for the PAC — "the +1 PV-coefficient restriction was tested for
all five blocks; four pass" (§3.4, Table 3.3) — has no supporting test anywhere in the repo. Every
estimator imposes +1 by subtraction; even the NLS cross-check hardcodes `cpv2_c = 1.0`
(`nls/nls_consumption.mod:26`). The business-investment "rejection" is inferred from a different
symptom (R²=0.183, wrong-signed accelerator), not a failed +1 test.

**→ Next step:** add a free-PV-coefficient variant to `estimate_pac_consumption.m` and
`estimate_pac_business_inv_nm.m`, report a Wald/LR statistic against H₀: coef = 1. Expected result if
the paper's narrative is right: consumption fails to reject ≈1; business investment rejects. If
consumption rejects too, Table 3.3 must be rewritten.

### 2. [Critical, scoped to mode 3] Optimal-control tool fails its own loss-ranking audit

The optimal-control policy tool's own committed self-audit prints
`loss(optimal) <= loss(baseline): NO -- BUG` (2461.9 vs 147.1) with a 58% "optimal" cash-rate peak —
unfit to show a policymaker, and distinct from the acknowledged stale-vintage baseline issue.

**→ Next step:** re-run `forecast_optcontrol.m` on a fresh jump-off (the `forecast_currentvintage.m`
chain). If the loss-ranking violation persists, audit the u-floor inequality rows in the `quadprog`
call (~lines 279–282) — a correctly-posed convex QP cannot lose to a feasible baseline.

### 3. [Major, likelihood ≈ certain] Uncorrected generated-regressor bias in all headline t-stats

All reported t-statistics on the headline speeds carry uncorrected generated-regressor bias (PV terms
from a 36–64-parameter first-stage block VAR, HP gaps, χ co-determined in the outer loop, all treated
as data), which the repo itself admits (`report_hac_tstats.m:25-28`) — compounded by system-level
moment mismatches (`check_moments`: yhat_au 2.14×, s_gap 3.80×) that per-equation OLS structurally
cannot see.

**→ Next step:** bootstrap the two-stage chain (re-draw `build_block_var.m` + final OLS jointly) for
`b0_c` and `b0_n`; expect materially wider SEs; report next to the HAC column. Separately decide
whether shock-std calibration stays per-equation doctrine or gets a joint minimum-distance pass
against `check_moments` targets.

### 4. [Major] The flagship mining-capex spillover is netted to zero by architecture

The flagship Australian mechanism the disaggregation exists to capture — mining-capex spillover into
non-mining activity — is netted to zero by architecture (`au_pac.mod:3146,3162` subtract
`w_ib_m·dln_ib_m` before applying I-O weights; only the 17.4% import leakage survives), there is no
cross-industry factor mobility anywhere, and only 1 of 5 industries has a true production function.
Disclosed in a research memo, not the paper.

**→ Next step:** extract the mining-GFCF column from `io_tables_australia.xlsx` via
`build_io_bridge.m`, wire the domestic-content fraction into `dln_Q_nm_dem` with its own multiplier,
and re-run the 2003–2012 historical decomposition — expect a visibly non-zero mining-boom services
contribution; if it's negligible, the zero-multiplier design is vindicated and should be stated in
the paper as scope.

### 5. [Major, high likelihood of future silent breakage] The verification chain is hand-operated and drifting

The verification chain is strong in design but hand-operated and drifting: Dynare SS verification
globally disabled (`options_.steadystate.nocheck=1`, :4196) with the replacement in only 5/127 driver
scripts; the nonlinear-gate evidence is gitignored and its documented default (`EXPECT_NLROWS=1`)
would fail as shipped; the committed `check_bk_report.txt` is REGIME=1 output though read as the
HYBRID default; h-vectors/`kappa_c_gn` minted 2026-06-20 vs `b0_c` re-pinned 2026-07-03; 132
hardcoded absolute paths; no CI.

**→ Next step:** (i) shared `assert_ss_resid` helper called from every driver; (ii) commit per-regime
gate reports instead of `git checkout --` reverting them; (iii) regenerate h-vectors + GN corrections
at current pins and add the `b0+ΣAR+ω+GN=1` sum and a `b0∈(0,1)` assertion to
`check_pac_restrictions.m` — expected result: bit-identical regenerated values if no drift occurred;
any diff is a live bug found cheaply.

---

## Cross-cutting tensions

- **The "+1 restriction" gap is one problem seen from two angles — and I am confident it is the same
  problem.** `eval-adjustment-cost` flagged "no nested test found despite the 4-of-5-pass claim"
  `[assumed-absent]`; `eval-estimation-identification` then located the direct evidence (coefficient
  hardcoded =1.0 in the NLS harness) `[stated]`. Per the rubric, independent double-flagging elevates
  this to the review's highest-confidence finding. Note this is not the anticipated "polynomial order
  × industries over-parameterizes against quarterly data" tension — the order is 1 everywhere. The
  real estimation-side compounding is different: depth-2/3 AR lags + generated PV regressors on N≈121
  per equation, with the one theory-testing restriction imposed rather than tested.

- **Built-but-not-validated disaggregation.** Industry lens: ~100–130 split-specific parameters,
  mostly calibrated, one true production function among five industries. Policy lens: `varobs`
  contains 10 aggregates and zero industry series; no sectoral forecast validation exists, and the
  backtest window (2015–2023) excludes the mining boom and GFC — precisely the episodes a
  multi-industry AU model should win on. Combined: the industry structure is real in the equations but
  currently carries no demonstrated empirical payoff.

- **The 3-regime architecture's coherence is maintained by manual discipline**, and each lens found a
  different seam: production REGIME=0 is belief-blind to 85 of 92 shocks with no runtime warning
  (theory); REGIME=1 silently reduces every PAC to a first-order forward operator, discarding
  estimated lag structure (adjustment-cost); the committed BK evidence is for the non-default regime
  (solution); regime-choice guidance exists only inline for tax/wage scenarios (policy). Individually
  each is disclosed somewhere; jointly they mean "which regime answers which question" is tribal
  knowledge.

- **Vintage/artifact drift is systemic, not local:** stale `check_moments` prose vs its own table,
  stale `check_nl` default, paper claiming a results file is empty that isn't, h-vector/pin date
  mismatches. All symptoms of one cause — a hand-maintained estimate→pin→gate→paper chain with no
  automated enforcement.

---

## Verdict

AU-PAC is a genuine structural effort, not an aggregate model with cosmetic disaggregation — the
industries have authentically different behavioral equations, the demand-routing rests on a real ABS
input-output bridge, the accounting closes to machine precision, and the PAC/expectations machinery
is correctly derived and unusually well self-audited. But it is best described today as an excellent
aggregate semi-structural model with a **partially-realized industry layer whose flagship mechanism is
switched off**: the mining-capex spillover nets to zero by design, factor mobility is absent, four of
five industries are reduced-form modules, and nothing at the industry level has been
forecast-validated. On the adjustment-cost side, the machinery is sound but the model's central
empirical claim — that the PAC restriction was tested and passes — is not currently supported by
anything in the repository, and the one block that visibly fails it is the
monetary-transmission-critical one, running on a foreign-calibrated speed. For policy use: baseline
forecasting and standard monetary scenarios are usable-with-caveats; the optimal-control mode is
not-ready (self-flagged bug); tax/structural/ToT scenarios require regime-switching discipline the
tooling doesn't enforce. I hedge on the size of the specific biases (generated-regressor SE
understatement, order-1 compositional ceiling under large ToT shocks — both unquantified in-repo), but
not on the overall call: a serious advance in construction and honesty, roughly one validation
campaign short of being the multi-industry advance it aims to be.

---

## What would most change this verdict

1. **The free-coefficient +1 restriction test, per block, with test statistics** (or the original
   artifact behind Table 3.3, if it exists outside the repo). If 4 of 5 genuinely pass, the PAC
   edifice's warrant is restored at full strength; if not, the model reads as
   ECM-with-forward-correction and the paper's framing must change.

2. **An industry-level pseudo-out-of-sample backtest spanning 2003–2012 and the GFC** (mining VA,
   non-mining-market VA added to the evaluated set). This is the single piece of evidence that would
   move the disaggregation from "structurally real" to "empirically earning its keep" — or license
   simplifying it.

3. **A regenerated, internally consistent artifact chain at current parameter pins** — h-vectors,
   `kappa_c_gn`, per-regime gate reports, nonlinear-gate evidence committed — proving no vintage
   drift. This costs little, and if everything regenerates bit-identical it removes the largest
   cheap-to-fix discount currently applied to every committed number.
