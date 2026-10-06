<!-- model-sha1: c730f81ac6362e07b03b8def6f9796e2f1f9b1e9 | repo-head: 522789a | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- NOTE on the stamp: git tip at design time is 3c28165b (weight-closure rescale). model_facts
     --check reports FRESH (mod_sha1 matches the current au_pac.mod); the stamp's repo-head
     records the head at export time, which predates the closure COMMIT but not the .mod change.
     Freshness is judged by mod_sha1, which is authoritative. [stated: model_facts --check run 2026-08-03] -->

# DESIGN_SPEC — Nominal-P×Q go-live (P2b activation driver + overlay audit + verification)

**Role of this document:** the single spec the implementers follow verbatim. Implementers
NEVER run MATLAB/Dynare, NEVER edit `dynare/au_pac.mod`, NEVER commit. Items marked
**MAIN-SESSION-ONLY** are applied by the main session, not by implementers.

**Scope rulings honoured (not re-litigated):** no CES/CET share endogenisation; real GDP
stays fixed-weight; real long-run shares stay pinned; the reference-faithful activation is
the NONLINEAR DETERMINISTIC backward solve (ECB-MC "Dynare routines for backward models" /
FR-BDF perfect foresight), not order-2 perturbation.

---

## 0. Findings from the design read (evidence base)

Every claim below is `[stated]` from the cited line unless marked `[derived]`.

### 0.1 The model's complete nonlinearity census (this changes the June driver's story)

The June driver (`branch_ref_solve_backward_nl.m:40-53`) perturbed only 8 nominal-block
variables and concluded "exactly 1 Jacobian row changes ⇒ gap = the reweighting alone".
That conclusion was **scoped too narrowly even in June**. The current `au_pac.mod` contains
**three** genuinely nonlinear equations:

| eq (tag name) | line | nonlinearity | consequence for the nl−lin gap |
|---|---|---|---|
| `piQ` | au_pac.mod:2461-2470 | product `share_Qi_nom(-1) × Δp_Qi_level` (4 sectors; nm/nmk legs subtract `pi_ss_au`, m/dw legs do not) | **the payload** — the Divisia reweighting |
| `ln_QN_nm` | au_pac.mod:2684 | CES `log(alpha_nm*exp(...)+(1-alpha_nm))` | real-side curvature: contaminates gaps of yhat/potential/everything downstream under any shock that moves K or L |
| `u_meas_bev` | au_pac.mod:3053 | `nairu_rep*exp(100*u_gap/nairu_rep)` | leaf reporting var (BEVERIDGE=2); contaminates only its own gap |

`[derived]` Therefore the correct interpretation is: **gap(nl−lin) = the total order≥2
effect of all three**, and the Divisia payload must be isolated by direct computation (see
W1.6), not by assertion. The June linearity audit's *result* (perturbing shares/deflators
moves exactly the piQ row) remains true and is kept as a scoped sub-check; its
*interpretation text* is corrected.

### 0.2 Trending levels and the steady-state fixed point

Since June: `pQ_level` is TRENDING (piQ base is now `pQ_level - pQ_level(-1)` with no
`+pi_ss_au`, vs June's `+pi_ss_au` form — see `branch_ref_au_pac.diff` vs au_pac.mod:2466);
`pQ_level_nm` carries `+pi_ss_au` in its law (:2322) with the de-drifted mirror
`pQ_level_nm_cyc = pQ_level_nm_cyc(-1) + (Δ pQ_level_nm − pi_ss_au)` (:2331);
`pi_ss_au = 0.625` compiled `[stated: model_facts]`. The `.mod` comments assert the drift
offsets cancel at SS. The driver does not trust this: assertion A1 (below) re-verifies
`max|resid@SS|` mechanically at run time. If A1 fails, the 2026-08-02 trend rework broke
the fixed point and the go-live BLOCKS (W3.4).

`[derived]` Because `pQ_level_nm_cyc` mirrors `pQ_level_nm` exactly, the lift term
`(pQ_level_nm − pQ_level_nm_cyc)` in `pQ_level` (:2184) is **identically zero in
IRF-deviation space** — used in the W2 decomposition below.

### 0.3 Overlay weight census and relation to the closure rescale

The share overlay (au_pac.mod:2768-2804) uses ONLY these parameters `[stated: equations
:2774-2803 + model_facts values]`:

- VA side: `w_qn_m` 0.118, `w_qn_nm` 0.583, `w_qn_nmk` 0.1849, `w_qn_dw` 0.0928,
  `w_qn_ag` 0.0213 — **Σ = 1.0000 exact** `[derived]`
- Trade/expenditure: `w_x` 0.25, `w_m` 0.23, `w_m_ne` 0.95, `w_m_e` 0.05 (Σ=1),
  `w_c` 0.55, `w_ib` 0.13, `w_ih` 0.06, `w_gc` 0.20, `w_gi` 0.04 —
  **w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1.00 exact** `[derived]`
- Via `pQ_level` (:2184): `w_pq_nm` 0.6057, `w_pq_m` 0.1166, `w_pq_nmk` 0.1849,
  `w_pq_dw` 0.0928 — **Σ = 1.0000 exact** `[derived]`

The 2026-08-03 closure rescale changed `m_i`/`n_i` (import/market-content coefficients of
`dln_Q_nm_dem`/`dln_Q_nmk_dem`) only. **None of those appear in the overlay.** The overlay
is therefore untouched by the rescale; the only shared object is `w_qn_nm = 0.583`, which
is simultaneously Check H's closure target and the overlay's nm weight — consistent by
construction. `[derived from check_weight_closure.py:113-151 + overlay equations]`

### 0.4 The VA-sum residual decomposition, re-derived post-rescale

`[derived]` Substituting `ln_Q` (:2766) and `pQ_level` (:2184) into
`share_VA_sum_nom` (:2784-2785), in IRF-deviation space:

```
share_VA_sum_nom = −100·(yhat_nm_dem + iv_gap)                                  // volume part, pp
                 + (w_qn_nm + w_qn_ag − w_pq_nm)·pQ_level_nm                    // = −0.0014·pQ_level_nm
                 + (w_qn_m − w_pq_m)·p_Qm_level                                 // = +0.0014·p_Qm_level
                 + 0·p_Qg_level + 0·p_Qdw_level                                 // nmk, dw wedges exactly 0
                 − (w_pq_m + w_pq_dw)·(pQ_level_nm − pQ_level_nm_cyc)           // = −0.2094·lift ≡ 0 in devs (§0.2)
```

So the `.mod` comment at :2785 ("residual = yhat_nm_dem+iv_gap + w_pq-vs-w_qn wedge") is
**qualitatively right but stale in three details**: it omits the sign and ×100 on the
volume part, and predates the (identically-zero-in-deviations) trend-lift term. See W2.4.

`share_E_sum_nom` (:2803): volume part = 100·(GDP-E recomposition − ln_Q) ≈ 100·sd_gap
class; price part = expenditure-deflator basket minus `pQ_level` (not a partition —
genuinely nonzero wedge). The "~sd_gap" comment remains adequate. `[derived]`

### 0.5 One live comment is now falsifiable-and-arguably-false

au_pac.mod:2771 says the overlay "Feeds nothing live." Since the Divisia hook landed,
`share_Q{nm,m,nmk,dw}_nom(-1)` feed `piQ` (:2467-2470), and `piQ(-1)` feeds the h_pac
expectations (e.g. :2204) — live dynamics. The claim survives only in the order=1 sense
(the product term is identically zero at first order). `check_structural_claims.py`
currently reports "claims checked: 2, unparseable: 2, PASS" `[stated: run 2026-08-03]`, so
this text is evidently not in Check E's parsed grammar — it is protected by luck, not by
the checker. Fix specified at W2.4 (MAIN-SESSION-ONLY).

---

## W1 — Port the P2b driver to `dynare/diagnostics/solve_backward_nl.m`

**File:** `/Users/davidstephan/Documents/AUSPAC/dynare/diagnostics/solve_backward_nl.m`
(new; the June source is `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/branch_ref_solve_backward_nl.m`).

**Invocation:** `/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "solve_backward_nl"`
— resolved via `dynare/startup.m` (diagnostics/ is on the path). Do NOT prefix the
invocation with the subfolder.

### W1.1 Script skeleton and conventions (follow `dynare/gates/check_trend_consistency.m`)

1. Header comment block containing, in this order: purpose; the corrected gap
   interpretation (verbatim from §0.1: gap = Divisia + CES curvature + u_meas_bev, with
   the Divisia payload isolated by direct computation); the concurrency warning ("NEVER
   run concurrently with any gate/pin/diagnostic — this run OWNS dynare/au_pac/ and
   +au_pac/ for its full duration because it COMPILES au_pac itself"); the CWD note
   (runs with CWD=dynare/; report self-locates); the "Report ≠ proof of run" note (header
   stamps timestamp + dims + live weights — re-run if they don't match model_facts); the
   Run line.
2. `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');`
3. `clear oo_ M_;` then `dynare au_pac.mod -DREGIME=0 nograph` — **compiling itself is
   deliberate and kept** (only way to guarantee freshness). Decision: REGIME=0 only; the
   nonlinear backward recursion is only valid for a purely backward model, enforced by A2.
4. **Output is self-locating**: every write goes to
   `fullfile(fileparts(mfilename('fullpath')), 'solve_backward_nl_report.txt')`. Decision:
   self-locating (CLAUDE.md "preferred for new code"), not `'diagnostics/'`-prefix.
5. Reuse `assert_ss_resid` (on the path from gates/) for A1 with `'assert',false` and
   grade it in the driver's own PASS/FAIL block; keep the June direct
   `au_pac.dynamic_resid`/`dynamic_g1` sparse interface (`M_.dynamic_g1_sparse_rowval/
   colval/colptr`) for everything else.

### W1.2 Setup checks

- **A1 (SS fixed point):** `max|dynamic_resid([ys;ys;ys], 0, params, ys)| < 1e-9`.
  ys = `oo_.dr.ys`. (June measured ≈2e-16 pre-trending; the bound leaves room for the
  trending-level arithmetic. If this FAILS, see W3.4 — hard block.)
- **A2 (purely backward):** `max|g1(:, 2n+1:3n)| < 1e-10` at SS.
- Build `T = −(J0\Jm1)`, `R = −(J0\Jexo)` exactly as June (:38) — this IS the production
  order=1 rule.

### W1.3 Linearity audit — REPLACED (the June pnames list is retired)

Three perturbation probes, each evaluated as: recompute `dynamic_g1` at the perturbed
point, `difrows = find(any(|g1p − g1ss| > 1e-9, 2))`, map row → equation name via
`M_.equation_tags` (the `{eq#, 'name', value}` cell; fall back to printing the row index
if a row is untagged).

- **Probe P1 (full-vector, the real audit):** `rng(20260803)`; perturb the ENTIRE
  stacked vector `[ys;ys;ys] + 0.1*randn(3n,1)`. Run TWO independent draws (guards a
  coincidental cancellation). **Expected differing-row set, both draws:**
  `{piQ, ln_QN_nm, u_meas_bev}` — exactly, as a set.
- **Probe P2 (endo×exo cross-terms):** one draw perturbing y as in P1 AND
  `x = 0.1*randn(1,ne)`. Expected set: same as P1 (no endo×exo products are known;
  if new rows appear, they are enumerated and the audit FAILS).
- **Probe P3 (scoped nominal-block probe — the June check, kept and corrected):**
  perturb only `{share_Qm_nom, share_Qnm_nom, share_Qnmk_nom, share_Qdw_nom,
  share_Qag_nom, pQ_level_nm, p_Qm_level, p_Qg_level, p_Qdw_level}` by +0.5 (all three
  time blocks). Expected: **exactly 1 row = `piQ`**. `share_Qag_nom` is included as a
  deliberate negative control (ag is not in the Divisia — deferred P0c); if perturbing it
  changes anything, someone wired ag in without updating this driver.

- **A3 (audit assertion):** P1(both draws), P2 and P3 each match their expected set
  exactly. On mismatch: print every offending row (equation name, line-mapped tag) and
  every differing column as `endo_name[lag|con|led]` (June's format, :51-53), classify
  nothing, FAIL. There is NO allowlist: a new nonlinear equation must come back through
  this spec, not be waved through.

### W1.4 Shock set, impulses, horizon

| shock | impulse (1× arm) | rationale |
|---|---|---|
| `eps_tot_perm` | 10.0 | June headline; permanent ToT — the shock the migration was built for |
| `eps_pcom` | 3.0 | June; transitory commodity cycle |
| `eps_i` | 0.25 | June; monetary — exercises CES-curvature contamination with near-zero Divisia payload (contrast case) |
| `eps_wdr` | 0.01 | NEW. `dln_wdr` (:3247) is fraction-class growth ⇒ 0.01 = a 1% permanent world-demand level shift (ln_wdr is I(1)); exercises trade shares (`share_x_nom`/`share_m_nom`) and the `kappa_xq` CES leg (:2684) — the stress-gate flagged the eps_wdr wedge, so it earns a seat |

Decision: no fiscal shock (adds no new class coverage; keep the table small).
Scaling arm: multiplier `k = 10` (overridable via env var `AUSPAC_NLK`, read with
`getenv`, default 10). Horizon **H = 200** (was 120; aligns with the pin convention and
lets the permanent shocks settle).

### W1.5 The solver (`backsolve` local function)

Exact signature:

```matlab
function Y = backsolve(n, ne, ys, params, rv, cv, cp, jshock, imp, H, T, R, tol, maxit, shockname)
```

Period loop as June (:92-107): warm-start from the linear prediction, Newton on the
contemporaneous block `g1(:, n+1:2n)`. Changes from June:

- `tol = 1e-12` (on `max|resid|`), `maxit = 25` (was 10).
- **Failure is fatal:** if after `maxit` iterations `max|resid| >= tol`, call
  `error('solve_backward_nl: Newton failed — shock %s, period %d, max|resid|=%.3e', ...)`.
  Never silently continue (A4 below is the aggregate record that this never fired).
- After convergence each period, re-evaluate the residual once and assert `< 1e-10`
  (belt-and-braces against a singular last step).

### W1.6 Divisia payload isolation (new; replaces the June interpretation-by-assertion)

For each shock, along the NONLINEAR 1× path, compute explicitly (t = 2..H, in deviation
space where the SS trend nets out — implement on raw path levels minus `ys`, with the
trend subtractions exactly as :2467-2470):

```
divisia_corr(t) = (1/100)*( share_Qnm_nom(t-1) *(Δ pQ_level_nm(t) − pi_ss_au·0)      % deviations: trend already netted
                          + share_Qm_nom(t-1)  * Δ p_Qm_level(t)
                          + share_Qnmk_nom(t-1)* Δ p_Qg_level(t)
                          + share_Qdw_nom(t-1) * Δ p_Qdw_level(t) )
```

(Implementer note: when computed on `Y − ys` deviation paths the `pi_ss_au` subtraction
cancels; when computed on raw `Y` levels it must be applied to the nm and nmk legs exactly
as the equation writes it. Pick deviation paths — simpler and identical. `[derived]`)

Report per shock: `divisia_corr` peak, and `divisia_cum = Σ_t divisia_corr(t)` at H (the
cumulative permanent deflator-level reweighting — this is the number the memo headlines).
Exactness cross-check **A5**: `piQ_gap(t) := piQ_nl(t) − piQ_lin(t)` must satisfy
`max_t | piQ_gap(t) − (Δ pQgap_level(t) + divisia_corr(t)) | < 1e-10` where
`pQgap_level = pQ_level_nl − pQ_level_lin` — i.e. the piQ gap decomposes EXACTLY into the
composite-price gap plus the payload. This replaces "proof by Jacobian" with proof by
identity.

### W1.7 Reported variables

`REPVARS = {piQ, piQ_dom, pi_au, pi_c, yhat_au, yhat_nm_dem, pQ_level, pQ_level_nm,
p_Qm_level, ln_QN_nm, ln_YEN, share_Qm_nom, share_Qnm_nom, share_Qnmk_nom, share_Qdw_nom,
share_x_nom, share_m_nom, share_VA_sum_nom, share_E_sum_nom, i_au, dln_c}` plus the
computed rows `divisia_corr` / `divisia_cum`. Per var: lin peak, nl peak, gap1 peak,
gap_k/gap1 ratio (June format :76-84). Missing var ⇒ FAIL (no silent skip; the June
`continue` is removed).

### W1.8 Quadratic-scaling assertion

- **A6:** for every var in the NOMINAL subset `{piQ, piQ_dom, pQ_level, share_*}` with
  `|gap1 peak| > 1e-8`: `gap_k/gap1 ∈ k²·[0.85, 1.15]` (k=10 ⇒ [85,115]).
- Real-side vars (`yhat_*`, `ln_QN_nm`, `dln_c`, `pi_*`, `i_au`, `ln_YEN`): ratio is
  REPORTED, not asserted (CES third-order contamination is legitimate at the k× arm —
  §0.1). A wildly non-quadratic nominal-block ratio means the correction is not the
  clean second-order object claimed ⇒ FAIL.

### W1.9 Report format + exit behavior

Header line 1: `solve_backward_nl | <datestr> | dims <n>/<ne>/<np> | w_qn_nm=<live M_ value> pi_ss_au=<live> | REGIME=0`.
Then: setup block (A1/A2 numbers), linearity-audit block (P1/P2/P3 row sets, verbatim
equation names), per-shock tables (W1.7), divisia payload block (W1.6), and a final
self-assertion block listing **A1..A6 each as PASS/FAIL with the measured number and the
bound**, ending `OVERALL: PASS` or `OVERALL: FAIL`.
Write the report FIRST, then `error()` if any assertion failed — evidence must survive
the failure. Newton death (W1.5) is the one path that pre-empts the report; its context
goes to the MATLAB log.

### W1.10 Acceptance criteria (for the implementer, before handing to W3)

- File exists at the exact path; `grep` shows self-locating write, no bare-path writes,
  no `cd`, no hardcoded pin values, no reads of `research/`.
- Static review confirms: every assertion listed above present; `error()` on every
  failure path; June's silent-skip patterns removed.
- No MATLAB run by the implementer — first execution happens in W3.

---

## W2 — Post-closure overlay audit + Check H extension

### W2.1 Verdict on overlay↔closure consistency (record in memo)

As §0.3: the overlay's parameter set (`w_qn_*`, `w_pq_*` via pQ_level, `w_c/w_ib/w_ih/
w_gc/w_gi/w_x/w_m/w_m_ne/w_m_e`) is DISJOINT from the rescaled `m_i`/`n_i` set. The
rescale cannot have moved any overlay coefficient; all four partition sums hold exactly
today (§0.3). The overlay is CONSISTENT with the post-rescale closure. `[derived,
re-verified mechanically by W2.2]`

### W2.2 Extend `check_weight_closure.py` — YES (decision), two new checks

**File:** `/Users/davidstephan/Documents/AUSPAC/dynare/aux/check_weight_closure.py`.
Pure python, values from `model_object.json` via the existing `mf` import, hashes from
`.mod` text — no MATLAB. Rationale: the overlay's correctness is exactly the drift class
Check H exists to freeze (weights that must partition, equations whose units-bridge
structure must not silently change), and the guard must hold *by machine* once the
overlay stops being reporting-only in the nonlinear solve.

**Check (i) — overlay weight partitions.** New `check_i(P, tol)` styled on `check_a`,
absolute tolerance (weights are literals; reuse `args.tol`):
1. `w_qn_m + w_qn_nm + w_qn_nmk + w_qn_dw + w_qn_ag = 1`
2. `w_pq_nm + w_pq_m + w_pq_nmk + w_pq_dw = 1`
3. `w_c + w_ib + w_ih + w_gc + w_gi + w_x − w_m = 1`
4. `w_m_ne + w_m_e = 1`
Label: `"overlay partitions  Σw_qn=1, Σw_pq=1, ΣE−w_m=1, Σw_m_split=1"`.

**Check (j) — overlay equation-drift guard.** New pinned-hash dict
`OVERLAY_EQ_HASHES` covering 16 equations: `piQ`, `piQ_dom`, and the 14 overlay equations
`share_Qm_nom … share_E_sum_nom` (:2774-2803). Because `piQ` is MULTI-LINE, add a new
function — do NOT touch `eq_rhs_text` (its behavior is load-bearing for the pinned (h)
hashes):

```python
def eq_rhs_text_block(name):
    """RHS text from the line after [name='NAME'] through the first ';', per-line
    '//'-comment-stripped, whitespace-collapsed to single spaces."""
```

`check_j()` mirrors `check_h()` on the new dict/function. Extend `--print-eq-hashes` to
print both dicts (section-headed). **Pinning protocol:** implementers land the code with
`OVERLAY_EQ_HASHES` values obtained by RUNNING `--print-eq-hashes` against the current
tree — measured, never invented — and note in the docstring that these were pinned at
mod_sha1 `c730f81a…` (this spec's stamp).

Docstring updates: CHECKS section gains (i)/(j); the "8 checks" phrasing anywhere becomes
"10 checks". The pre-commit hook runs the script by exit code — no hook change needed.
`[stated: hook runs the script per CLAUDE.md; count is internal]`

Acceptance: `python3 dynare/aux/check_weight_closure.py` exits 0 printing
`PASS (10/10 checks)`; `--explain` shows the new leg tables; deliberately corrupting one
pinned hash in a scratch copy flips (j) to FAIL.

### W2.3 What the sum residuals SHOULD be (adjudication reference for W3)

- `share_VA_sum_nom`: per §0.4 — dominated by `−100·(yhat_nm_dem + iv_gap)`, plus a
  ±0.0014-weight price wedge between `p_Qm_level` and `pQ_level_nm`; the trend-lift leg is
  identically 0 in deviations. It is NOT ~0 whenever demand-vs-potential wedges are open;
  it must revert wherever `yhat_nm_dem`/`iv_gap` revert and must show **no drift** under
  any transitory shock.
- `share_E_sum_nom`: sd_gap-class + a genuine expenditure-vs-VA deflator wedge; bounded,
  no drift under transitory shocks.
The driver reports both; adjudication is qualitative (bounded/reverting), not a numeric
gate — decision: no assertion on these two in W1, they are diagnostics of model economics,
not of the port.

### W2.4 MAIN-SESSION-ONLY `.mod` comment refreshes (no equation text changes; optional but recommended)

These are comment-only edits; they change `mod_sha1` ⇒ trigger the W3.3 re-export chain.
Check (j) hashes are comment-stripped, so they survive these edits `[derived from
eq_rhs_text semantics]`.

1. **au_pac.mod:2770-2771** — replace "These report the FIRST-ORDER share movement … Feeds
   nothing live." with: "Reporting at order=1 (the Divisia product term in piQ is
   identically zero at first order); the LAGGED shares feed piQ's reweighting correction,
   which is LIVE under the nonlinear backward solve (diagnostics/solve_backward_nl.m).
   Order-1 production unaffected." Rationale: §0.5 — the current text is false in the
   reference-graph sense and unprotected by Check E's grammar.
2. **au_pac.mod:2785 comment** — replace "(~0; residual = yhat_nm_dem+iv_gap +
   w_pq-vs-w_qn wedge)" with "(residual = −100*(yhat_nm_dem+iv_gap) + w_pq-vs-w_qn price
   wedge (±0.0014 legs); trend-lift leg ≡0 in deviations — see
   research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/DESIGN_SPEC.md §0.4)". Rationale: §0.4.
3. NOT in scope: ag joining the Divisia (needs a dedicated ag deflator — stays deferred
   P0c); any equation change; any weight change.

---

## W3 — Verification protocol (main session, strictly serial)

### W3.1 Preconditions

```
git status                                            # dirty tree from implementers is expected; no commits
python3 dynare/aux/model_facts.py --check             # must say FRESH
python3 dynare/aux/check_weight_closure.py            # extended: expect PASS 10/10
python3 dynare/aux/check_structural_claims.py         # expect PASS
```

### W3.2 The run (serial, generous timeouts, never concurrent with anything)

```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "solve_backward_nl"
```
(background + poll the log is fine; up to ~600 s expected — it compiles and runs
stoch_simul irf=200 as part of the dynare call, like every gate.)
Artifact: `dynare/diagnostics/solve_backward_nl_report.txt`, ending `OVERALL: PASS`.

### W3.3 Only if the W2.4 comment edits were applied

Comment-only edits do not change dynamics, but they stale the model object (mod_sha1).
Order matters (memory hazard: export stamps the CURRENT sha over LAST-compile values —
**compile before export**):
1. Apply comment edits → run W3.2 (it compiles, refreshing the build) →
2. `matlab -batch "addpath('dynare/paper'); export_model_object"` from repo root →
3. `python3 dynare/aux/model_facts.py --check` (FRESH) →
4. re-run the two python checkers.

### W3.4 Adjudication

**GO-LIVE SOUND** iff ALL of: A1–A6 PASS; the P1/P2 nonlinear-row set is exactly
`{piQ, ln_QN_nm, u_meas_bev}`; P3 is exactly `{piQ}`; `divisia_corr` is nonzero for
`eps_tot_perm`/`eps_pcom`/`eps_wdr` and near-zero (report the number) for `eps_i`;
`share_VA_sum_nom`/`share_E_sum_nom` paths are bounded and reverting per W2.3;
`check_weight_closure.py` 10/10.

**BLOCKS** (each with the required response):
- A1 fail ⇒ the trending-level rework broke the SS fixed point. STOP; this is a model
  defect, not a driver defect; escalate to the register before anything else.
- A3 unexpected nonlinear row ⇒ an unclassified nonlinearity entered since this spec;
  amend §0.1 + this spec first, never allowlist in the driver.
- Newton death or A6 out of band ⇒ the correction is not behaving as the clean
  second-order object claimed; investigate before any memo number is quoted (try
  `AUSPAC_NLK=5`, band 25·[0.85,1.15], to separate third-order contamination from a bug).
- A5 fail ⇒ the driver's own payload arithmetic disagrees with the model equation —
  driver bug, fix W1.6.

**Standing gate battery: NOT required** for W1+W2 as specced — no `au_pac.mod` equation
or parameter line changes, so BK/stability/Tier-3 are unaffected; the W2.4 edits are
comments only, which likewise cannot move BK. Stated explicitly per the task: skipping
the battery here is a reasoned decision, not an omission. (Anything beyond comment edits
⇒ full §3 battery, no exceptions.)

**Repin: NOT required** — pins record order=1 IRFs, which are bit-identical throughout.

### W3.5 On success

Main session fills the GOLIVE_MEMO.md placeholders from the report, updates
`research/open project issues.md` from `register_entry_draft.md` (register is local-only),
and commits (human decision) with Check E/G/H running at pre-commit.

---

## W4 — Documentation deliverables (implementers create; measured numbers stay placeholders)

### W4.1 `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/GOLIVE_MEMO.md`

Open with the model-sha1 stamp (rerun `model_facts.py --stamp` at write time). Required
sections, placeholders as `⟨TBD:solve_backward_nl_report⟩`:
1. **What went live** — one paragraph: the Divisia piQ hook (already on main, order-1
   inert) + the ported activation driver; what "live" means (nonlinear deterministic
   solve, production order=1 untouched, bit-identical).
2. **Nonlinearity census** — the §0.1 table verbatim, with the June-claim correction
   spelled out.
3. **Headline numbers** (all ⟨TBD⟩): per shock — divisia_corr peak, divisia_cum @H=200,
   piQ/pQ_level/share peaks lin vs nl; the eps_i contrast row.
4. **Overlay↔closure audit verdict** — §0.3/§0.4 summary + "Check H extended to 10
   checks (i: partitions, j: overlay hashes)".
5. **Interpretation & limits** — real GDP stays fixed-weight by ruling; CES curvature
   contaminates real-side gaps (quantified by the eps_i row); ag deferred (P0c);
   u_meas_bev leaf caveat.
6. **Provenance** — report path, mod_sha1 of the run, command lines.

### W4.2 `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/register_entry_draft.md`

Draft text for the register (main session pastes; NEVER edit the register directly).
Contents:
- §1 (open→closed) entry: "Nominal-P×Q activation (P2b): driver ported as
  diagnostics/solve_backward_nl.m, verified ⟨date⟩ — OVERALL PASS, report at
  dynare/diagnostics/solve_backward_nl_report.txt. Order-1 production bit-identical.
  Check H extended to 10 checks (overlay partitions + overlay equation hashes)."
- §3 note: solve_backward_nl is a DIAGNOSTIC, not added to the standing battery
  (order-1 gates cannot see it; rerun after any change touching piQ, the deflator
  levels, the overlay, or the CES).
- §4 (parked) confirmations: ag Divisia leg (P0c) still parked; "cumulative-Σ gate v2
  row" idea — see open questions.
- §5 restatement: no CES/CET; real shares stay pinned; activation = nonlinear
  deterministic solve, not order-2 (so nobody re-chases perturbation).

---

## Decisions table (one line each)

| # | decision | rationale |
|---|---|---|
| D1 | Self-locating report via `mfilename` | CLAUDE.md prefers it; survives future moves |
| D2 | Driver recompiles au_pac itself | only freshness guarantee; owns build dir — serialise |
| D3 | Full-vector random linearity audit replaces pnames list | pnames was stale-by-design; census must be mechanical |
| D4 | No allowlist for nonlinear rows | new nonlinearity must route through spec review |
| D5 | Divisia payload isolated by direct computation + identity check A5 | June's Jacobian argument cannot separate CES curvature |
| D6 | Add `eps_wdr` 0.01; keep June's three impulses | trade-share + kappa_xq coverage; comparability with June |
| D7 | H=200, k=10 (env-overridable) | pin-convention horizon; June-comparable scaling arm |
| D8 | Newton tol 1e-12 / maxit 25 / fatal error() | no silent continuation, per task |
| D9 | Quadratic band asserted on nominal block only | CES third-order legitimately contaminates real side |
| D10 | Extend Check H with (i) partitions + (j) overlay hashes | same drift class Check H exists for; pure python |
| D11 | New `eq_rhs_text_block`, old `eq_rhs_text` untouched | (h) pins are load-bearing; piQ is multi-line |
| D12 | Sum residuals reported, not asserted | they measure model economics, not port correctness |
| D13 | Comment fixes are MAIN-SESSION-ONLY, optional | doctrine: agents never edit the monolith |
| D14 | No standing battery, no repin | zero order-1-visible changes; stated explicitly |

## Open questions (genuinely open — not blocking W1/W2)

1. Should ag get a dedicated deflator and join the Divisia (deferred P0c)? Requires new
   data work; user call on priority.
2. Should the "cumulative-Σ divisia row" become a standing-battery gate v2 line (memory
   note from the closure session), or stay inside this diagnostic? Proposed: stay
   diagnostic until the first production use of the nonlinear solve.
3. Should Check E's grammar learn to parse the reworded :2771 comment (making the
   order-1-inert claim machine-checked), or is the reword alone enough?
4. Memo headline: is 10% permanent ToT the preferred magnitude, or should the memo lead
   with a 1-sd-calibrated impulse (needs the estimated shock sd — a measurement, must
   cite its artefact)?
