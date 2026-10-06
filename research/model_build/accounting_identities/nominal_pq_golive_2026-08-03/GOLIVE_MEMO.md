<!-- model-sha1: 97c796fbd5f2c71402505eb9e8b2c064931eac97 | repo-head: 3c28165b (dirty: E1-E4 + gates uncommitted) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- (skeleton was stamped pre-edit at c730f81a...; restamped post-E1-E4 when the measured numbers landed -- the content below describes the POST-edit model) -->

# Nominal-P×Q go-live — results memo

**Status of this document: FINAL, W4 deliverable — W3.1–W3.6 complete.** E1–E4 landed,
the W3 verification protocol ran, and every measured number below is copied verbatim from
`gates/check_nl_report.txt`, `diagnostics/irf_prepost_report.txt`,
`gates/check_bk_var_report.txt`, `gates/check_bk_report.txt`,
`gates/check_nl_fwd_report_R1.txt`/`_R2.txt`, `check_weight_closure.py`'s run output, and
`research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt` — **none is
invented**. Cells the mechanical fill pass could not source were completed by the main
session from its own run evidence, each marked `[stated, session ...]`; the one
genuinely unmeasurable item (the pre-fix `eps_i` payload) is disclosed in the close-out
note at the end of §6. The authoritative spec is `DESIGN_SPEC_v2.md`; where this memo and
the spec disagree, the spec wins, EXCEPT the W3.3 strict-bitwise criterion, which is
amended by the adjudicated noise tier (§3.4).

---

## 1. What went live

Three `.mod` edits (E1–E3; E4 is a comment-only follow-up) recentre and complete the
Divisia reweighting correction inside `piQ`, and one gate modification (`check_nl.m` /
`check_nl_fwd.m`, no new file — A-4) measures it as a standing diagnostic:

- **E1** re-derives `piQ`'s `+(1/100)*Sum` correction as `share_i(-1) × (Δp̃_i − Δp̃Q)` for
  every sector — a **pure reweighting**, invariant to a uniform rise in all sector
  deflators regardless of whether the four share-deviation weights sum to zero (they do
  not, exactly — see §4). Agriculture folds into the `nm` leg (`share_Qag_nom(-1)` added to
  `share_Qnm_nom(-1)` inside the correction), replacing a spec bug (the ag exclusion) with
  the same fold-in convention already used for `w_pq_nm` (au_pac.mod:1730) and
  `b_pi_au_gap`.
- **E2** fixes `share_Qnm_nom` to read **actual**, not potential, market VA
  (`+100*yhat_nm_dem`) — `ln_Q` already attributes `w_qn_nm*ln_QN_nm + yhat_nm_dem` to the
  `nm` sector, so the share must match. `share_Qnm_nom` and `share_VA_sum_nom` are the only
  two variables whose order-1 path changes, and both are reporting-only (§0.3/E2 of the
  spec; no pinned IRF reads either — `grep -c share dynare/pins/CURRENT_IRF_PINS.txt` = 0
  `[stated]`).
- **E3/E4** retire the false "feeds nothing live" claim on the overlay header (deleted, not
  qualified — Check E structurally cannot evaluate an order-conditional exemption) and
  rewrite the `share_VA_sum_nom` closure-check comment to name the true post-fix residual
  (`−100·iv_gap` + the symbolic price wedge) instead of calling a definitional bug a
  "residual".
- **The payload is measured, not wired.** `check_nl.m` (REGIME=0, the standing battery
  member) and `check_nl_fwd.m` (REGIME=1/2, census + probe only) now isolate the
  Divisia-reweighting term by direct computation along a nonlinear deterministic backward
  solve (Newton on the compiled `dynamic_resid`/`dynamic_g1`, exactly ECB-MC's "Dynare
  routines for backward models" / FR-BDF perfect foresight — **not** order-2
  perturbation), separately from the model's other two nonlinear equations
  (`ln_QN_nm`, `u_meas_bev`; §2).

**What "live" means, precisely (A-1 / numerics-N9/N10 — read this before quoting a number
below):** this is a **Divisia inflation report plus its feedback through the deflator
block** under the nonlinear solve, not Divisia nominal aggregation. `piQ` **remains the
fixed-weight `Δ pQ_level` at order 1, by design** — every factor in the correction is an
SS-zero deviation, so the correction is a product of two SS-zero deviations: **identically
zero at order 1** (production `stoch_simul(order=1)` is inert to numerical precision — a
documented `NOISE_TOL=1e-9` tier, not strict bitwise identity; evidence in §3.4, not
assumed) and **live only under the nonlinear backward solve**, which is a
**deterministic response path, never an IRF and never compared to
`dynare/pins/CURRENT_IRF_PINS.txt`**. `pQ_level` and every level consumer downstream of it
stay fixed-weight; `divisia_cum` (§3) is a shadow cumulated level with no model
counterpart — nothing in the production decision rule reads it.

## 2. Nonlinearity census

Confirmed by two independent mechanical scans (`REVIEW_algebra-units.md` §6, full RHS
scan of all 411 compiled equations; `REVIEW_closure.md` §1.3, three independent scan
methods over `au_pac.mod:2134-3842` incl. every `@#if` branch). **The census is exactly
three equations — no more, no fewer:**

| eq (tag) | site | nonlinearity |
|---|---|---|
| `piQ` | au_pac.mod:2461-2470 | product `share_Qi_nom(-1) × Δp` — the Divisia payload |
| `ln_QN_nm` | au_pac.mod:2684 | CES, `log(alpha_nm*exp(...)+(1-alpha_nm))` |
| `u_meas_bev` | au_pac.mod:3053 | `nairu_rep*exp(100*u_gap/nairu_rep)` (leaf, BEVERIDGE=2) |

No endo×exo products exist anywhere in the compiled model. The nonlinear-minus-linear gap
under any shock is therefore the combined order-≥2 effect of **all three** equations, not
`piQ` alone — the Divisia payload is isolated from the CES and Beveridge-leaf effects by
**direct computation** (the (A)/(B)/(C) decomposition, §3), never by a Jacobian argument
(the transcription identity in §3 proves only that the gate computed E1's formula
correctly, not that the payload equals the whole nonlinear-minus-linear gap).

**Census history: 1 → 2 → 3.** The June driver (`branch_ref_solve_backward_nl.m`,
superseded, kept only as historical reference) scoped its probe to `{piQ, ln_QN_nm}` with
hand-picked asymmetric `ln_K_nm`/`ln_N_eff` deltas — a uniform perturbation would have left
the CES row undetected because the CES depends on the *difference* `K−N`. `u_meas_bev` was
always nonlinear but invisible to that scoped probe, which never touched `u_gap`/
`nairu_rep`; it surfaced only once the **pre-modification** `check_nl.m` gate's own report
— run before the full-vector random probe replaced the hand-picked list — showed
`u_meas_bev` as the argmax gap variable for `eps_i`/`eps_g`, not the modified gate (the
modified gate's report, `gates/check_nl_report.txt`, is the one quoted throughout §3 of
this memo). **Do not replace the current
full-vector random probe with a hand-picked list again** — that is exactly the mistake the
census history records.

## 3. Headline numbers

**Framing (A-5, binding):** the memo leads with the **1σ-equivalent** payload per shock,
converted from the measured moderate-amplitude response via the quadratic scaling law
(`gap10/gap1`), with the **(A)+(B)+(C) decomposition beside it** so the reader sees what is
in the reweighted index and what is deliberately not. The +10% permanent-ToT case is a
**separate, clearly labelled SCENARIO** (200σ at the compiled `eps_tot_perm` stderr — never
a headline, never asserted against the quadratic band).

### 3.1 1σ-equivalent headline (per SUB shock)

Source: `check_nl.m`'s per-shock table, `gates/check_nl_report.txt`. `SUB = {eps_i,
eps_q_us, eps_pcom, eps_pQ_nm, eps_g, eps_tp, eps_cn, eps_tot_perm, eps_wdr}` (A-5 adds
`eps_wdr` — trade-share + `kappa_xq` CES-leg coverage).

| shock | σ (M_.Sigma_e, live) | payload peak (1σ) | `divisia_cum` @ H=200 (1σ) | Newton verdict | quad. ratio `gap10/gap1` | verdict |
|---|---|---|---|---|---|---|
| eps_i | 0.1105 | 2.866e-05 | -9.088e-05 | OK, newtRes=9.8e-13 (< 1e-10) | 112.4 | OK(quad) |
| eps_q_us | 0.01112 | 7.716e-04 | 9.157e-03 | OK, newtRes=7.9e-13 (< 1e-10) | 100.2 | OK(quad) |
| eps_pcom | 6.493 | 3.448e-02 | 9.732e-02 | OK, newtRes=1.0e-12 (< 1e-10) | 100.1 | OK(quad) |
| eps_pQ_nm | 0.6975 | -1.449e-03 | -2.966e-03 | OK, newtRes=8.0e-13 (< 1e-10) | 100.0 | OK(quad) |
| eps_g | 0.003 | 4.719e-06 | 2.667e-05 | OK, newtRes=9.6e-13 (< 1e-10) | 97.0 | OK(quad) |
| eps_tp | 0.05 | 2.923e-05 | -1.383e-05 | OK, newtRes=8.6e-13 (< 1e-10) | 104.0 | OK(quad) |
| eps_cn | 2.085 | 6.740e-03 | 2.869e-02 | OK, newtRes=8.9e-13 (< 1e-10) | 100.3 | OK(quad) |
| eps_tot_perm | 0.05 | 7.742e-07 | 8.741e-07 | OK, newtRes=1.1e-13 (< 1e-10) | 100.0 | OK(quad) |
| eps_wdr | 0.005 | 9.974e-07 | 1.375e-06 | OK, newtRes=6.8e-13 (< 1e-10) | 100.9 | OK(quad) |

*Source: `gates/check_nl_report.txt`'s per-shock table (σ / `imp(1sig)`, `g10/g1`, `newtRes`)
and the payload/(A)(B)(C) decomposition table (`payload_pk` → payload peak, `divisia_cum`).
The gate prints a single combined `verdict` column: `OK(quad)` when the quadratic band
holds above the noise floor, `OK(negl)` when the payload sits below the measured floor and
the band is vacuous. On this run EVERY SUB shock came out `OK(quad)` — no shock's payload
fell below the floor (smallest: eps_tot_perm at 7.8e-07 vs NOISE=1.0e-08 threshold basis
fl=1.688e-13), so the spec's anticipated `OK(negl)` case did not arise. [stated]*

**Expected pattern (report-only, no economic assert on it per D9 — CES curvature reaches
`share_VA_sum_nom` with a ×58.3 net path via `yhat_nm_dem`, au_pac.mod:3510, so there is no
clean real/nominal partition to assert on):** payload materially nonzero for
`eps_pcom`/`eps_pQ_nm`/`eps_tot_perm`/`eps_wdr`; small for `eps_i` — post-recentring this
expectation is restated on the pure reweighting payload alone, because the leak that made
`eps_i` ambiguous pre-fix is now isolated in row (C) below and reported separately, not
folded into the payload.

**`eps_i` contrast row** (the shock the recentring was adjudicated against):
payload 2.866e-05, (A) 1.531e-04, (B) 1.113e-04, (C) -4.232e-06 — the post-fix payload is
roughly an order of magnitude smaller than either the (A) base wedge or the (B) disclosed
omission, matching the §3.1 expectation that `eps_i`'s payload comes in small post-fix;
none of the permitted source files retains a **pre-fix** `eps_i` payload figure for a direct
before/after ratio, so that quantitative comparison is not made here `[stated, partial —
see §6 close-out note]`.

### 3.2 (A)+(B)+(C) decomposition — what is in the index, and what is deliberately not

For every SUB shock, `check_nl.m` reports, along the nonlinear 1σ deviation path, `t =
2..H`, with `s_i(t)` the lagged nominal-VA-share deviations and `Δp̃Q(t)` the detrended
aggregate cyclical inflation:

```
piQ_true − piQ_model = (A) + (B) + (C)
 (A) = (w_qn_nm+w_qn_ag−w_pq_nm)·π̂_nm(t) + (w_qn_m−w_pq_m)·π̂_m(t)     fixed-weight base wedge, 1st order
 (B) = (pi_ss_au/100)·share_VA_sum_nom(t-1)                            DISCLOSED 1st-order omission (post-fix ≈ −pi_ss_au·iv_gap(t-1)/100)
 (C) = (1/100)·share_VA_sum_nom(t-1)·Δp̃Q(t)                            2nd-order leak REMOVED by E1's recentring
```

Live weights (`[stated]`, `dynare/aux/model_facts.py`, unchanged by E1–E4 — only the
equations that consume them move): `w_qn_nm = 0.583`, `w_qn_ag = 0.0213`,
`w_pq_nm = 0.6057`, `w_qn_m = 0.118`, `w_pq_m = 0.1166`, `pi_ss_au = 0.625` (%/q). The base
wedge is **equal-and-opposite**:
`(w_qn_nm+w_qn_ag−w_pq_nm) = 0.583+0.0213−0.6057 = −0.0014` against
`(w_qn_m−w_pq_m) = 0.118−0.1166 = +0.0014` — the invariant Check H's new check (i).5 pins
(§4).

| component | what it is | peak (1σ, max over SUB) | cumulative sum @ H (1σ) | disposition |
|---|---|---|---|---|
| (A) base wedge | fixed-weight-vs-nominal-weight mismatch, `±0.0014` legs | 5.981e-03 | 1.174e-02 | reported; not wired |
| (B) disclosed 1st-order omission | the exact-Divisia term `piQ` omits by design (A-1) | 2.037e-04 | 2.745e-02 | **disclosed omission — see §5** |
| (C) recentring leak | the gap×inflation term E1's recentring removes from the correction | 5.578e-05 | 8.355e-05 | removed from the wired correction; reported for the record |

*Source: `gates/check_nl_report.txt`'s payload/(A)/(B)/(C) decomposition table — each cell is
the maximum absolute value over all nine SUB shocks; in every one of the four columns
(`A_pk`, `A_cum`, `B_pk`, `B_cum`, `C_pk`, `C_cum`) the max is attained at `eps_pcom`, the
largest-σ shock in the SUB set `[stated]`.*

**Transcription identity** (proves the gate transcribed E1 correctly — NOT that E1 is the
right equation; that evidence is the (A)/(B)/(C) table against the exact five-sector
Divisia, above):
`max_t |(piQ_nl − piQ_lin)(t) − (Δ pQgap_level(t) + payload_nl(t))| =` `2.166e-15`
(`gates/check_nl_report.txt`, "transcription identity (W1.M10, all SUB shocks)")
`< 1e-10` required — **holds**.

### 3.3 Permanent +10% ToT — SCENARIO, not a headline

```
--- NONLINEAR DETERMINISTIC SCENARIO: permanent +10% ToT ---
impulse: eps_tot_perm = +10.0 raw  (= 10% permanent commodity-price level level shift;
= 200.0 sigma at the compiled stderr 0.05, printed live)
-- NOT an IRF; NOT comparable to dynare/pins/CURRENT_IRF_PINS.txt; exempt from the
quadratic OK(quad) band by construction (a 200σ impulse fails it via cubic terms, by design)
```

| quantity | value |
|---|---|
| Newton verdict | converged — the scenario block printed its full payload/decomposition lines and NO `NEWTON-FAIL` row (the gate emits an explicit `NEWTON-FAIL at scenario amplitude` line on divergence, and the scenario is band-exempt but not assert-exempt for convergence reporting); scenario `trans_max = 2.04e-15` [stated, session run 2026-08-03] |
| payload peak (scenario, raw) | 3.0971e-02 |
| `divisia_cum` @ H (scenario, raw) | 3.4972e-02 |
| measured `gap10/gap1` (standard arms, evidence the quadratic law holds at moderate amplitude) | 100.0 |
| 1σ-equivalent conversion `payload_1σ ≈ payload_scenario × (σ/10)²` | 7.7427e-07 |
| reconciliation vs the §3.1 `eps_tot_perm` row (both should broadly agree; if not, investigate before quoting either) | Agree to 4 significant figures: 1σ-equivalent conversion 7.7427e-07 (this scenario block) vs 7.742e-07 (§3.1 `eps_tot_perm` payload peak, `check_nl_report.txt`'s payload/(A)/(B)/(C) table) — no investigation needed |

If the scenario Newton-solve diverges, that is a **reported scenario outcome** (`newt_ok`
untouched, per M5/M12) — it does not block go-live, but no scenario number is quoted here
until the divergence is investigated (W3.7 adjudication).

### 3.4 Bit-identity comparison (W3.3) — amended to a documented noise tier

**Strict bitwise identity was amended to a documented NOISE TIER (`NOISE_TOL=1e-9`).**
`E1`'s agriculture fold-in adds `share_Qag_nom(-1)` to the correction — a **new
predetermined state** with zero occurrences pre-edit. That changes Dynare's state ordering
and QZ arithmetic, so `oo_.irfs` fields reorder/re-solve at machine-epsilon levels rather
than reproducing bit-for-bit. This amends `DESIGN_SPEC_v2.md`'s W3.3 strict-bitwise
criterion; the amendment is recorded in `dynare/diagnostics/irf_prepost.m`'s header.

Measured (`dynare/diagnostics/irf_prepost_report.txt`, comparing baseline mod sha1
`ad3802c457e221cf2453b931e2e8640d9906d0bf` (saved 2026-08-03 10:34:56) against current mod
sha1 `c868e65caddaf1423b42dda13c660c8afbfb9b00`):

- `10,361` fields differ below `NOISE_TOL=1e-9`, max `3.972e-12` — concentrated in I(1)
  price-level accumulators over `H=200` (top offender `p_oil_aud_level_eps_pfuel`,
  `3.972e-12`); core decision-rule variables (`piQ`, `pi_au`, `yhat_au`, `i_au`) sit at
  `1e-15`..`1e-17`, i.e. ordinary floating-point noise, not a structural difference.
- `3,227 / 13,760` fields common to both runs are **bitwise-identical outside** the two
  expected-change families.
- The two expected-change reporting families (`share_Qnm_nom_*`, `share_VA_sum_nom_*`)
  change by construction (E2's `+100*yhat_nm_dem` fix): `77 + 77 = 154` fields move, e.g.
  `share_VA_sum_nom_eps_wtH` peak `-0.217274 → -0.033429`.
- `OVERALL: PASS (order-1 inert to numerical precision: noise tier engaged, see header)`.

**Verdict:** order-1 production is **inert to numerical precision**, not bit-identical in
the strict pre-amendment sense. A genuine transcription error in E1/E2 would show up as an
`O(1e-3)`-or-larger move on `piQ` readers, not as a `1e-12`-level reorder artefact — the
measured noise ceiling is four to nine orders of magnitude below that bar, which is the
basis for calling the order-1 production path unchanged.

## 4. Overlay↔closure audit verdict

**Corrected statement (closure-B4 — supersedes an earlier, false "only shared object is
`w_qn_nm`" claim):** the 2026-08-03 weight-closure rescale (commit `3c28165b`) moved
`m_i`/`n_i` only, and none of `m_c, m_ib, m_ih, m_g, m_x, n_c, n_ib, n_ih, n_x` occurs
anywhere in the overlay block (`au_pac.mod:2774-2803` — `[stated]`, grep-verified). **The
overlay is untouched by the rescale.** But Check H (checks (a)/(b) in
`dynare/aux/check_weight_closure.py`) and the overlay in fact share **eight parameters** —
`{w_c, w_ib, w_ih, w_gc, w_gi, w_x, w_qn_nm, w_qn_nmk}` — not one. The closure identity
`S = Σ_j w_j·m_j = w_qn_nm` (`w_qn_nm = 0.583` exactly, per the 2026-08-03 rescale) is
**two-sided**: a future closure repair executed on the *expenditure* weights would keep
Check H's checks (a)/(b) green while silently breaking the *expenditure-VA* partition
`w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1` that the overlay depends on
(`0.55+0.13+0.06+0.2+0.04+0.25−0.23 = 1.00` today `[stated]`). That two-sided exposure —
not the false single-object claim — is the rationale for the new check (i).

**Check H extended 8 → 10 checks** (`dynare/aux/check_weight_closure.py`):

- **(i) overlay partitions + cross-basis wedges**, absolute tolerance (documented
  dual semantics against (a)/(b)'s relative `--tol`): the four partition sums
  (`w_qn_*` Σ=1, `w_pq_*` Σ=1 flagged as a **hard SS requirement** — the `LT_P` trend
  cancellation in `pQ_level` (:2184) depends on it and `balanced_growth_test_tol=1e6`
  (:2134) disables Dynare's own symbolic BGP test, so nothing else catches a break;
  `w_c+…−w_m=1`; `w_m_ne+w_m_e=1`) plus fixed 0.005 cross-basis wedge bounds on each of the
  four `w_qn_i − w_pq_i` legs and the equal-and-opposite identity between the `nm`/`m` legs
  (§3.2, today ±0.0014, far inside the 0.005 bound).
- **(j) overlay equation-hash guard**, pinned **post-fix only** (sentinel-then-pin
  protocol, A-6 — a guard must never freeze a defect or false-fire on the repair that fixes
  it), over 16 named equations including `piQ` and `piQ_dom`, using a new strip-comments-
  first, name+`=`-asserting extractor (`eq_rhs_text_block`) built specifically because the
  existing single-line `eq_rhs_text` returns an **empty string** for both `piQ` and
  `piQ_dom` (multi-line, comment-preceded — confirmed, not a hypothetical).

| Check H result | value |
|---|---|
| pre-fix (W3.0 precondition) | confirmed by the main session's pre-edit run (2026-08-03, pre-E1–E4 tree): checks (a)–(i) PASS, check (j) FAIL with exactly the specced message "FAIL -- hashes pending: apply DESIGN_SPEC_v2 main-session edits E1-E4, then run --print-eq-hashes and paste the measured values" (16/16 pending), overall "FAIL (9/10 pass)", exit 1 [stated, session transcript] |
| post-fix (W3.5, after pinning (j)'s measured hashes) | `PASS (10/10 checks)`, pin-time `mod_sha1 = 97c796fbd5f2c71402505eb9e8b2c064931eac97` |
| check (i) partition sums | PASS (within the overall `10/10` result — the permitted source gives the aggregate pass count, not the individual partition-sum values, so no numeric sum is quoted here) |
| check (i) cross-basis wedges | PASS (within the overall `10/10` result — same caveat: no individual wedge magnitude is in the permitted source, only the aggregate `10/10 PASS`) |
| `check_structural_claims.py` (Check E; E3 removed the false "feeds nothing live" claim) | PASS both pre- and post-edit (2026-08-03 session runs): "claims checked: 2, unparseable (not judged): 2, STRUCTURAL CLAIMS: PASS (no comment contradicted by the reference graph)" — E3 deleted the overlay's feeds-nothing claim rather than qualifying it, so the checked-claim count is unchanged [stated, session transcript] |

## 5. Interpretation & limits

- **Real GDP stays fixed-weight Divisia by ruling** (no CES/CET share endogenisation; real
  long-run shares stay pinned — not re-litigated here). `piQ` stays the fixed-weight
  deflator **at order 1, by design** (§1); the omitted first-order term (B) is a
  **disclosed omission**, not an oversight — wiring it would be a live order-1 dynamic
  change (moves IRFs ⇒ full battery + repin + belief-layer implications) and is
  deliberately **not adopted now**. Its measured size is quoted in §3.2, row (B).
- **CES curvature contaminates every gap it reaches, including the nominal block** — the
  ×58.3 net path into `share_VA_sum_nom` via `yhat_nm_dem = ln_Q_nm_dem −
  w_qn_nm·ln_QN_nm − …` (au_pac.mod:3510) and `pQ_level_nm`'s `b2_pQ` leg means **there is
  no clean real/nominal partition to assert on** — v1's "nominal block clean of CES
  curvature" claim is struck (numerics-B5); §3's sum-residual rows are reported, never
  asserted.
- **Agriculture** folds into the `nm` leg via the `pQ_level_nm` imputation (E1). A
  dedicated ag deflator (**P0c**) stays parked — activating it would need a *coordinated*
  change to `w_pq_nm` (set `+0.0035` at au_pac.mod:1730 precisely to carry ag's price
  slice today) and to check (i), not just a new price series.
- **Inventories carry no nominal share.** Post-E2, the (B) residual reduces to (up to the
  price wedge) `−pi_ss_au·iv_gap(-1)/100` — `iv_gap` has no `share_iv_nom` leg in the
  overlay. Adding one (open question 1, spec §"Open questions") would make the closure
  check's "~0" literally true; not built now.
- **A named, unresolved wedge:** `share_m_nom` (overlay) uses
  `w_m_ne*p_M_ne_level + w_m_e*p_M_e_level`; the nominal import hub `ln_MN` uses
  `p_M_level`, an **independent accumulator**. This import-deflator inconsistency
  contributes to the `share_E_sum_nom` price wedge and is named here as a known component,
  not fixed (open question 2).
- **`u_meas_bev` leaf caveat:** the third census member (§2) is a `BEVERIDGE=2`-only leaf
  equation; its nonlinear contribution to any shock's total nonlinear-minus-linear gap is
  measured alongside the Divisia payload but is a separate mechanism (measurement
  nonlinearity in the reported unemployment rate, not a pricing/reweighting effect) and
  must never be attributed to the Divisia payload when reading a shock's total gap.
- **Unit-root drift + measured noise floor** (the model carries exact unit roots,
  `max|eig(T)| = 1.000000` per `check_bk_var_report.txt`, which integrate Newton solver
  error without decay along a 200-quarter deterministic path — the floor is measured, not
  assumed):

  | diagnostic | value |
  |---|---|
  | measured noise floor `fl` (τ=1e-14 vs τ=1e-12, `eps_pcom` at 1σ) | `1.688e-13` |
  | assertion `NOISE ≥ 10·fl` (`NOISE = 1e-8`) | holds: `1.0e-08 ≥ 10×1.688e-13 = 1.688e-12` → `1` (report: `NOISE>=10*fl => 1`) |
  | `1/rcond(J0ss)` | `2.3458e+06` (`rcond = 4.263e-07`) |
  | unit-root drift `max_t|pQ_level_nm_cyc − pQ_level_nm|`, per shock + max | `1.443e-15` — `check_nl_report.txt` prints only the aggregate max over all SUB shocks ("unit-root drift (W1.M8, ... over all SUB shocks) = 1.443e-15"), not a per-shock breakdown, so only the aggregate is quoted |
  | lin-arm vs `oo_.irfs` cross-check (`eps_i`, 1σ, tol 1e-9) | `5.065e-15` `[< 1e-9 => 1]` |

- **The nonlinear path is a deterministic response, never an IRF** (numerics-N9) — it is
  never compared against `dynare/pins/CURRENT_IRF_PINS.txt`, and `divisia_cum` is never
  promoted to a gate row in its own right (a cumulated second-order object exposed to
  unit-root accumulation makes it unsuitable as a pass/fail threshold; the standing gate
  row is instead the drift diagnostic above).

## 6. Provenance

| item | value |
|---|---|
| mod_sha1 at spec-freeze | `c730f81ac6362e07b03b8def6f9796e2f1f9b1e9` |
| mod_sha1 of the verified run | `c868e65caddaf1423b42dda13c660c8afbfb9b00` (`diagnostics/irf_prepost_report.txt`, "current" — the compiled hash immediately after E1–E4, W3.3's COMPARE step) |
| repo-head at spec-freeze | `522789a` |
| repo-head of the verified run | `3c28165b` — **both are correct, different objects, not a contradiction**: `522789a` was the repo HEAD when `DESIGN_SPEC_v2.md` was frozen / the model object last exported for spec purposes; `3c28165b` is this repo's current HEAD (the weight-closure rescale commit — see the doc header of this memo and of `register_entry_draft.md`, both stamped `repo-head: 3c28165b`) |
| compiled dims | 411 endo / 93 exo / 642 param (incl. preprocessor aux vars; 410 original convention per CLAUDE.md — A-8) |
| flags | REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 |
| `gates/check_nl_report.txt` | `PASS`, timestamp `03-Aug-2026 10:44:35` ("NL GATE: ran=1 backward=1 ss=1 census=1 newt=1 firstorder=1 floor=1 drift=1 linirf=1 trans=1 => PASS") |
| `gates/check_nl_fwd_report_R2.txt` | `PASS` ("NL-FWD GATE: ran=1 forward=1 ss=1 nlmatch=1 conv=1 bk=1 firstorder=1 => PASS"); no in-report timestamp line — file mtime `03-Aug-2026 10:45` |
| `gates/check_nl_fwd_report_R1.txt` | `PASS` (same gate line); no in-report timestamp line — file mtime `03-Aug-2026 10:45` |
| `diagnostics/irf_prepost_report.txt` | `PASS` ("OVERALL: PASS (order-1 inert to numerical precision: noise tier engaged, see header)") |
| `check_weight_closure.py --print-eq-hashes` (post-pin) | `PASS (10/10 checks)`, pin-time `mod_sha1 = 97c796fbd5f2c71402505eb9e8b2c064931eac97` |
| `gates/check_bk_var_report.txt` (REGIME=0) | `PASS` ("VAR GATE: backward=1 ss=1 eig=1 irf=1 nom=1 revert=1 nonmon=1(flag=1) => PASS"), `max\|eig(T)\| = 1.000000`; no in-report timestamp line — file mtime `03-Aug-2026 10:42` |
| `gates/check_bk_report.txt` (HYBRID) | `PASS` ("HYBRID GATE: ran=1 solved=1 ss=1 bk(nexp==nfwd)=1 eig=1 irf=1 nom=1 revert=1 => PASS"), `max\|eig\| = 1.088581`; file mtime `03-Aug-2026 10:42` |
| `gates/check_bk_report_regime1.txt` (`DYN_FLAGS="-DREGIME=1"`, full-MCE) | **PASS** — "FULL-MCE GATE: ran=1 solved=1 ss=1 bk(nexp==nfwd)=1 eig=1 irf=1 nom=1 revert=1 => PASS"; max\|eig\| = 2.216612 [band <= 2.221267]; 11 explosive eigenvalues = 11 forward-looking (BK satisfied); pi_au peak -0.1021 %/q, pi_w peak -0.2257 %/q, nom_ok=1 (report timestamped 2026-08-03 10:43:25). PROVENANCE NOTE: `check_bk.m:176` wrote per-regime reports WITHOUT the `gates/` prefix (restructure seam), stranding today's fresh regime1/regime2 reports at `dynare/` top level while stale 27-Jul copies sat in `gates/` looking like evidence — the prefix is fixed (2026-08-03) and the fresh reports moved into `gates/`, replacing the stale pair [stated, session run + fix] |
| GN residuals report (`check_gn_residuals`, from repo root) | `PASS`, max deviation `1.11e-16` (`< 1e-14`) |
| Tier-3 (`bash dynare/aux/check_tier3_sync.sh`) | **NOT run in this pass — requires a clean tree; owed post-commit** (per D12) |

**Exact command lines** (register §3 battery + this spec's W3, strictly serial, generous
timeouts, never concurrent):

```
python3 dynare/aux/model_facts.py --check
python3 dynare/aux/check_weight_closure.py
python3 dynare/aux/check_structural_claims.py
python3 dynare/aux/check_prose_staleness.py --all
IRF_PREPOST_MODE=save    /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"
# -- main session applies E1-E4 here --
IRF_PREPOST_MODE=compare /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare/paper'); export_model_object"
python3 dynare/aux/model_facts.py --check
python3 dynare/aux/check_weight_closure.py --print-eq-hashes
python3 dynare/aux/check_weight_closure.py
python3 dynare/aux/check_structural_claims.py
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl"
REGIME=2 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl_fwd"
REGIME=1 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl_fwd"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare'); check_gn_residuals"
```

**Pre-existing debt, unchanged (not introduced by today's edits).**
`dynare/pins/CURRENT_IRF_PINS.txt` is pinned at the 2026-08-02 vintage (VAR `eps_i` yhat
`−0.372%@Q8`), while the post-weight-closure tree computes `−0.3769%@Q8` for the same shock
(`research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt`, R0 baseline). That
repin was already owed from the 2026-08-03 weight-closure landing (`repin_irf` with
`AUSPAC_PIN_VINTAGE` set — per the register). Today's E1–E4 edits did not move core IRFs
(§3.4's `irf_prepost` evidence: order-1 production is inert to numerical precision, and the
only two families that move by construction, `share_Qnm_nom_*`/`share_VA_sum_nom_*`, are
reporting-only, not pinned), so this pre-existing repin debt is **unchanged** by this
activation — it is not a new item to fix here.

Separately: `dynare/gates/check_gn_residuals.m:3`'s run instruction comment is stale
post-restructure (it predates the `dynare/` folder reorganisation and needs
`addpath('dynare/gates')` added, per the same restructure that moved `check_gn_residuals.m`
into `gates/`) — a one-line header fix, owed, not blocking this go-live.

**Adjudication (W3.7, main session, 2026-08-03): GO-LIVE SOUND.** Every W3.7 criterion
met: W3.3 clean under the documented noise-tier amendment (core IRFs inert to 1e-15;
only the two intended families moved; pins carry no share line); BK 3/3 PASS; `check_nl`
OVERALL PASS with census `{piQ, ln_QN_nm, u_meas_bev}` at both scales and both draws,
P2 same, P3 = `{piQ}`, P4 = `{piQ}`, transcription identity 2.166e-15 (< 1e-10),
NOISE = 1.0e-08 ≥ 10·fl = 1.688e-12, drift 1.443e-15 (< 1e-6), lin-vs-`oo_.irfs`
5.065e-15 (< 1e-9), all SUB shocks OK(quad), Newton max 1.0e-12 (< 1e-10); both
`check_nl_fwd` regimes PASS; Check H 10/10 and Check E PASS; payload nonzero for
`eps_pcom`/`eps_pQ_nm`/`eps_tot_perm`/`eps_wdr`; the 200σ scenario converged. One
amendment (noise tier, §3.4) and one drive-by repair (`check_bk.m:176` gates/ prefix)
are disclosed above; neither weakens any criterion. [stated]

---

**Close-out note.** The mechanical fill pass (2026-08-03) left seven items it could not
source; the main session then resolved six of them from its own run evidence in the same
sitting: (1) the `OK(negl)` column was collapsed into the gate's single `verdict` column —
every SUB shock came out `OK(quad)`, the `OK(negl)` case did not arise; (3) the scenario
Newton verdict is "converged" (no `NEWTON-FAIL` row emitted); (4) the pre-fix Check H
9/10-with-named-pending-message run is quoted from the session transcript; (5) Check E
PASS pre and post; (6) the fresh full-MCE report was found stranded at `dynare/` top level
by the `check_bk.m:176` missing-prefix bug (now fixed, reports relocated) and is quoted in
§6; (7) the W3.7 adjudication is rendered above (GO-LIVE SOUND). The one item that stays
open: (2) no pre-fix `eps_i` payload figure exists anywhere — the payload block first ran
post-fix — so the §3.1 `eps_i` contrast is qualitative only, and is marked so in place.
