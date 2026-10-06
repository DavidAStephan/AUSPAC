<!-- model-sha1: c730f81ac6362e07b03b8def6f9796e2f1f9b1e9 | model_facts --check: FRESH (verified 2026-08-03) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- DESIGN_SPEC_v2 — revision of DESIGN_SPEC.md after three adversarial math reviews
     (REVIEW_algebra-units.md REJECT; REVIEW_numerics.md REVISE; REVIEW_closure.md REVISE)
     and the binding MAIN-SESSION ADJUDICATION A-1..A-8. This document is SELF-CONTAINED:
     implementers follow it verbatim and never need v1. -->

# DESIGN_SPEC v2 — Nominal-P×Q go-live (payload activation in `check_nl`, overlay repair + audit, verification)

**Role of this document:** the single spec the implementers follow verbatim. Implementers
NEVER run MATLAB/Dynare, NEVER edit `dynare/au_pac.mod`, NEVER commit. Items in
"## Main-session .mod edits" are applied by the main session ONLY, as literal text
replacements.

**Scope rulings honoured (not re-litigated):** no CES/CET share endogenisation; real GDP
stays fixed-weight Divisia; real long-run shares stay pinned; the reference-faithful
activation is the NONLINEAR DETERMINISTIC backward solve (ECB-MC "Dynare routines for
backward models" / FR-BDF perfect foresight), not order-2 perturbation.

**What changed from v1 (one paragraph):** the three reviews established that (i) `piQ` as
wired discards a *first-order* Divisia composition term and carries a same-order
gap×inflation leak inside its correction; (ii) `share_Qnm_nom` uses potential, not actual,
market VA; (iii) the ag exclusion was a spec bug, not a data deferral; (iv) v1's W1
duplicated the tracked, passing gates `dynare/gates/check_nl.m` / `check_nl_fwd.m` with a
contradictory census constant; (v) the impulse table was not σ-normalised (the June ToT
impulse is 200σ); (vi) v1's check (j) would have pinned the defects. The adjudication
(A-1..A-8) resolves all six: three `.mod` edits (E1–E3 below) recentre the correction,
fold ag in, and fix the nm share; `piQ` remains fixed-weight at order 1 BY DESIGN with the
omitted first-order term a **disclosed omission**; W1 becomes a *modification* of
`check_nl.m`/`check_nl_fwd.m`; impulses are σ-framed with the 10% ToT case relabelled a
SCENARIO; Check H's extension pins hashes only *after* the fixes.

---

## 0. Evidence base (settled results — cited, not re-derived; per A-8)

Every claim is `[stated]` from the cited source unless marked `[derived]`. Results the
reviewers independently CONFIRMED are marked ✔✔ and must be cited downstream, never
re-derived.

### 0.1 The nonlinearity census ✔✔

Three genuinely nonlinear equations, confirmed by the spec's design read and by two
independent mechanical scans (REVIEW_algebra-units §6 over all 411 compiled RHS strings;
REVIEW_closure §1.3 by three scan methods over `au_pac.mod:2134-3842`, all `@#if`
branches):

| eq (tag) | site | nonlinearity |
|---|---|---|
| `piQ` | au_pac.mod:2461-2470 | product `share_Q*_nom(-1) × Δp` (the payload) |
| `ln_QN_nm` | au_pac.mod:2684 | CES `log(alpha_nm*exp(...)+(1-alpha_nm))` |
| `u_meas_bev` | au_pac.mod:3053 | `nairu_rep*exp(100*u_gap/nairu_rep)` (leaf, BEVERIDGE=2) |

No endo×exo products exist. **The census is `{piQ, ln_QN_nm, u_meas_bev}` — exactly.**
The nonlinear−linear gap under any shock is the total order≥2 effect of all three; the
Divisia payload is isolated by direct computation (W1.M10), never by assertion.

### 0.2 Trend mechanism ✔✔ (corrected attribution — closure-N2)

`au_pac.mod:2055-2061` declares `log_trend_var(log_growth_factor = 0) LT_RW` (carrying
`p_Qm_level`, `p_Qdw_level`) and `log_trend_var(log_growth_factor = pi_ss_au) LT_P`
(carrying `p_Qg_level`, `pQ_level_nm`, `pQ_level`, …). **Dynare detrends the model
itself**: the generated files (`dynare/+au_pac/dynamic_resid.m`, piQ row) are the
stationary system, every `LT_P` lag is rewritten with a `−pi_ss_au` offset, and the
hand-written `− pi_ss_au` on the nm/nmk legs cancels it — all four Divisia legs iterate as
**plain first differences of detrended levels**. The nm/nmk-vs-m/dw asymmetry in the
`.mod` text is exactly the LT_P-vs-LT_RW split, and is CORRECT. `[stated: au_pac.mod:2055-2061 +
generated dynamic_resid.m; REVIEW_algebra §0, REVIEW_closure B1]`

Consequently: **the driver must NEVER subtract `pi_ss_au` itself** (v1's raw-levels branch
is deleted — it would inject `−0.00625·share` per nm/nmk leg per period, the same order as
the payload). Deviation paths and raw solved paths are the identical numbers because
`ys = 0` for every variable in the correction (`steady_state_model`, au_pac.mod:4010-4230;
`max|static resid @ dr.ys| = 4.441e-16`, `dynare/gates/check_trend_consistency_report.txt`).
If the SS check ever fails, the suspects are the `log_deflator` declarations and the
`steady_state_model` block — not hand-written offsets.

Also settled ✔✔: `pQ_level_nm_cyc` (:2331) obeys `d(t)=d(t−1)` for
`d = pQ_level_nm_cyc − pQ_level_nm` with no shock loading — the lift term in `pQ_level`
(:2184) is identically zero in deviations, **path-by-path, including on the nonlinear
path** (REVIEW_closure §1.2). `d` is also an exact unit root, which makes
`max_t|d|` on the nonlinear path the direct unit-root drift diagnostic (W1.M8).

### 0.3 Overlay weight census — CORRECTED (closure-B4)

Overlay weights and partitions (values `[stated: model_facts]`; sums `[derived]`):
`w_qn_{m,nm,nmk,dw,ag}` = 0.118/0.583/0.1849/0.0928/0.0213, Σ = 1 to ≤1.2e-16 (NOT
bit-exact: 0.9999999999999999 — closure-N3); `w_pq_{nm,m,nmk,dw}` = 0.6057/0.1166/0.1849/
0.0928, Σ = 1.0 exactly; `w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1.0`; `w_m_ne+w_m_e = 1.0`.

The 2026-08-03 closure rescale moved `m_i`/`n_i` only, and none of those appear in the
overlay (`[stated]`: none of `m_c, m_ib, m_ih, m_g, m_x, n_c, n_ib, n_ih, n_x` occurs in
:2774-2803). The overlay is therefore untouched by the rescale. **But the shared-object
statement in v1 was FALSE**: Check H (`check_weight_closure.py:113-151`, checks a/b) and
the overlay share **eight parameters** — `{w_c, w_ib, w_ih, w_gc, w_gi, w_x, w_qn_nm,
w_qn_nmk}` — not just `w_qn_nm`. The closure `S = Σ_j w_j·m_j = w_qn_nm` has two sides: a
future closure repair executed on the *expenditure weights* (legitimate at an ABS basket
re-base) would keep Check H green while breaking the E-side partition
`w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1`. That two-sided exposure — not v1's "only shared
object" claim — is the true rationale for check (i). This corrected statement propagates
to the memo (W4.1 §4) and the register draft (W4.2).

### 0.4 The VA-sum decomposition ✔✔ and the exact-Divisia gap

Confirmed independently by both technical reviews. In deviation space, PRE-fix:

```
share_VA_sum_nom = −100·(yhat_nm_dem + iv_gap)                        // volume part, pp
                 + (w_qn_nm + w_qn_ag − w_pq_nm)·pQ_level_nm          // = −0.0014·p̃nm
                 + (w_qn_m − w_pq_m)·p_Qm_level                       // = +0.0014·p_Qm
                 + 0·p_Qg_level + 0·p_Qdw_level
                 − (w_pq_m + w_pq_dw)·lift                            // lift ≡ 0 (§0.2)
```

POST-fix (E2 adds `+100*yhat_nm_dem` to `share_Qnm_nom`): the volume part reduces to
`−100·iv_gap` — inventories carry no nominal share. `[derived; both reviews]`

**Exact five-sector Divisia vs the model (post-E1/E2/E3), the decomposition W1 reports:**
with `s_i := share_Qi_nom` (pp), `π̂_i` the detrended sector inflations, `π̄̂ :=` detrended
aggregate inflation (`Δp̃Q`), and ag riding `p̃nm`:

```
piQ_true − piQ_model = (A) + (B) + (C), where
 (A) = (w_qn_nm+w_qn_ag−w_pq_nm)·π̂_nm + (w_qn_m−w_pq_m)·π̂_m     fixed-weight base wedge   [1st order, wedges ±0.0014]
 (B) = (pi_ss_au/100)·share_VA_sum_nom(−1)                        DISCLOSED first-order omission (A-1);
                                                                  post-E2 ≈ −pi_ss_au·iv_gap(−1)
 (C) = (1/100)·share_VA_sum_nom(−1)·π̄̂(t)                         2nd-order leak REMOVED from the
                                                                  correction by E1's recentring
```

`[derived: REVIEW_algebra §2 pre-fix form + recentring algebra; W1.M10 measures all three]`
The E1 recentring makes the in-model correction a **pure reweighting** — identically zero
under a uniform rise of all sector deflators, whatever the weights sum to
(`Σ s_i(Δp_i − Δp̄) = Σ s_i Δp_i − (Σ s_i)Δp̄`; the subtracted common term is exactly (C)).

### 0.5 What `piQ` is, and is not (A-1 ruling — binding)

**piQ REMAINS the fixed-weight `Δ pQ_level` at order 1 BY DESIGN.** Wiring the omitted
first-order term (B) would be a live dynamic change (order-1 IRFs move ⇒ full battery +
repin + belief-layer implications) and is NOT adopted now. The term is instead a
**disclosed omission**: named in the `.mod` comment (E1), measured in the gate report
(W1.M10), and stated in the memo next to the payload (W4.1). `divisia_cum` is a shadow
level with no model counterpart — `pQ_level` and every level consumer stay fixed-weight
(numerics-N10); the deliverable is a *Divisia inflation report plus its feedback through
the deflator block*, not Divisia nominal aggregation. The `share_*_nom(-1) → piQ →
pi_m_ne/pi_m_e/pi_ib/pi_ih/pi_x → p_*_level → share_*_nom` loop (numerics 0.g) means the
correction is a closed feedback loop under the nonlinear solve — the memo states this.

### 0.6 Compiled-dims convention (A-8)

The compiled model object reports **411 endo / 93 exo / 642 param** (411 = originals +
auxiliary variables created by the preprocessor; CLAUDE.md's "410" is the pre-aux
convention). Wherever a gate or memo prints dims, print the compiled 411 with the note
"(incl. preprocessor aux vars; 410 original convention per CLAUDE.md)". `[stated:
model_facts build line "411 endo / 93 exo / 642 param"]`

---

## Main-session .mod edits (MAIN-SESSION-ONLY; literal old-text → new-text)

Doctrine: an agent never edits `au_pac.mod`. The main session applies these as **exact
literal replacements** (old text below copied verbatim from the current file, mod_sha1
`c730f81a…`; leading whitespace is a single TAB on every line). Order of application:
E1, E2, E3, E4 (any order is safe; apply all four in one pass, then run W3).

All four edits preserve: SS = 0 for every touched variable (every factor of every product
remains an SS-zero deviation), the order-1 Jacobian at the SS (each new term's derivative
carries an SS-zero cofactor), and therefore **order-1 production bit-identity** — verified
mechanically in W3 step 3, not assumed. `[derived; REVIEW_closure §1.5 SS verification]`

### E1 — `piQ`: recentred correction (A-1) + ag fold-in (A-3) + disclosed-omission comment

**OLD** (au_pac.mod:2461-2470):

```
	[blockname='',name='piQ']
	// DIVISIA GDP deflator: current-nominal-share-weighted sector VA inflation (vs the fixed w_pq_* composite). The
	// +(1/100)*Sum term is the reweighting correction (LAGGED nominal-VA-share deviation x sector VA inflation): it is
	// SECOND-ORDER (deviation x deviation) => identically zero at order=1 (production bit-identical), live at order>=2.
	// Each Divisia diff subtracts the constant trend so it is the CYCLICAL sector inflation (SS=0).
	piQ =  (pQ_level - pQ_level(-1))
	      + (1/100)*( share_Qnm_nom(-1) *(pQ_level_nm - pQ_level_nm(-1) - pi_ss_au)
	                + share_Qm_nom(-1)  *(p_Qm_level  - p_Qm_level(-1))
	                + share_Qnmk_nom(-1)*(p_Qg_level  - p_Qg_level(-1) - pi_ss_au)
	                + share_Qdw_nom(-1) *(p_Qdw_level - p_Qdw_level(-1)) );
```

**NEW**:

```
	[blockname='',name='piQ']
	// DIVISIA REWEIGHTING REPORT on the fixed-weight GDP deflator: base = D pQ_level (the w_pq_* composite);
	// the +(1/100)*Sum term is the RECENTRED reweighting correction -- LAGGED nominal-VA-share deviation x
	// (sector cyclical inflation MINUS aggregate cyclical inflation). Recentring (2026-08-03) makes the
	// correction a PURE reweighting: invariant to a uniform rise in all sector deflators even though the four
	// share-deviation weights need not sum to zero. Agriculture folds into the nm leg (ag VA rides pQ_level_nm,
	// the same fold-in convention as share_Qag_nom and the belief-gap combination in b_pi_au_gap).
	// Every factor is an SS-zero deviation => each product is SECOND-ORDER: identically zero at order=1
	// (production bit-identical), live under the nonlinear backward solve (gates/check_nl.m payload block).
	// DISCLOSED OMISSION (adjudicated 2026-08-03): relative to the exact five-sector Divisia
	// Sum_i S_i(-1)*pi_i, piQ omits (i) the FIRST-ORDER composition term (pi_ss_au/100)*share_VA_sum_nom(-1)
	// (post-overlay-fix this reduces to the inventories slice: iv_gap carries no nominal share) and (ii) the
	// w_qn-vs-w_pq fixed-weight base wedge. Wiring (i) would be a live order-1 dynamic change (battery+repin)
	// and is deliberately NOT adopted: piQ stays the FIXED-WEIGHT deflator at order 1 BY DESIGN.
	// gates/check_nl.m measures both omissions beside the payload ((A)/(B)/(C) decomposition).
	// Each Divisia diff subtracts the constant trend so it is the CYCLICAL sector inflation (SS=0); Dynare's
	// log_deflator detrending consumes these offsets in the generated files.
	piQ =  (pQ_level - pQ_level(-1))
	      + (1/100)*( (share_Qnm_nom(-1) + share_Qag_nom(-1))*((pQ_level_nm - pQ_level_nm(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qm_nom(-1)  *((p_Qm_level  - p_Qm_level(-1))            - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qnmk_nom(-1)*((p_Qg_level  - p_Qg_level(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qdw_nom(-1) *((p_Qdw_level - p_Qdw_level(-1))           - (pQ_level - pQ_level(-1) - pi_ss_au)) );
```

Notes for the main session: (a) the common subtrahend `(pQ_level - pQ_level(-1) - pi_ss_au)`
detrends to `Δp̃Q` (SS=0) under LT_P — every product remains SS-zero × SS-zero;
(b) the comment deliberately quotes **no numeric parameter values** (Check G-safe) and
makes no "feeds nothing live"-class claim (Check E-safe — it asserts liveness, the
direction Check E cannot falsify); (c) do not introduce a helper endo var for the common
term — it would change dims.

### E2 — `share_Qnm_nom`: actual, not potential, market VA (A-2)

**OLD** (au_pac.mod:2777):

```
	share_Qnm_nom  = 100*w_qn_nm *(ln_QN_nm - ln_Q) + w_qn_nm *(pQ_level_nm - pQ_level);
```

**NEW**:

```
	share_Qnm_nom  = 100*w_qn_nm *(ln_QN_nm - ln_Q) + 100*yhat_nm_dem + w_qn_nm *(pQ_level_nm - pQ_level);   // +100*yhat_nm_dem (fix 2026-08-03): ln_Q attributes w_qn_nm*ln_QN_nm + yhat_nm_dem to this sector, so the share must use ACTUAL market VA, not potential; yhat_nm_dem has SS=0 => share SS=0 preserved
```

**Consequences, stated honestly (A-2):** the order-1 IRFs of `share_Qnm_nom` and
`share_VA_sum_nom` CHANGE — this is the intended bug fix, and both are reporting-only
variables (readers: `share_Qnm_nom(-1)` enters `piQ` only inside the SS-zero product,
Jacobian entry 0 at SS; `share_VA_sum_nom` has no reader). Core dynamics are unchanged.
`dynare/pins/CURRENT_IRF_PINS.txt` carries **no** `share_*` line (`grep -c share` = 0,
verified 2026-08-03 `[stated]`), so no pinned IRF moves. W3 nevertheless runs the full
register §3 battery plus a mechanical pre/post bit-identity comparison of `oo_.irfs`
excluding exactly the two expected-to-change families.

### E3 — overlay header comment: retire the false "Feeds nothing live" (A-7 / v1-§0.5)

**OLD** (au_pac.mod:2768-2773):

```
	// === NOMINAL P*Q OVERLAY (reporting-only, bit-identical) =========================================
	// Endogenous nominal VA & trade SHARE DEVIATIONS as leaf reporting vars: share_i = w_i*(nom_i - nom_GDP),
	// nom_i = (real volume) + (deflator level) in logs, nom_GDP = ln_Q + pQ_level. These report the FIRST-ORDER share
	// movement (how the nominal composition reweights when relative prices/volumes move). Feeds nothing live.
	// UNITS: volume levels are FRACTION-class (log) -> x100 to pp; price levels are PERCENT-class -> already pp. So
	// each share-dev (pp) = 100*w_i*(vol_i - ln_Q) + w_i*(price_i - pQ_level).
```

**NEW**:

```
	// === NOMINAL P*Q OVERLAY (order-1 inert: bit-identical at order=1) ===============================
	// Endogenous nominal VA & trade SHARE DEVIATIONS: share_i = w_i*(nom_i - nom_GDP),
	// nom_i = (real volume) + (deflator level) in logs, nom_GDP = ln_Q + pQ_level. These report the FIRST-ORDER share
	// movement (how the nominal composition reweights when relative prices/volumes move). The LAGGED VA shares
	// feed piQ's reweighting correction -- a product of SS-zero deviations: identically zero at order=1
	// (production bit-identical), LIVE under the nonlinear backward solve (gates/check_nl.m).
	// UNITS: volume levels are FRACTION-class (log) -> x100 to pp; price levels are PERCENT-class -> already pp. So
	// each share-dev (pp) = 100*w_i*(vol_i - ln_Q) + w_i*(price_i - pQ_level).
```

Check E semantics check `[stated]`: Check E currently reports `claims checked: 2,
unparseable: 2, PASS`; the OLD "Feeds nothing live." is unparsed (protected by luck). The
NEW text removes the falsifiable feeds-nothing claim entirely rather than qualifying it —
per the closure review's Q3 ruling, Check E structurally cannot evaluate an
order-conditional exemption, so the claim is deleted, not grammared. **Ruling recorded: do
not extend Check E's grammar for this** (the machine guard for order-1 inertness is
`check_nl`'s census, not prose parsing).

### E4 — `share_VA_sum_nom` comment: post-fix "residual" wording (A-7 / W2.4-2)

**OLD** (au_pac.mod:2784-2785):

```
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check (~0; residual = yhat_nm_dem+iv_gap + w_pq-vs-w_qn wedge)
```

**NEW**:

```
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero); NOT ~0 while iv_gap is open
```

(The pre-fix `yhat_nm_dem` component was a definitional omission in `share_Qnm_nom`, not
economics — after E2 it is gone, and the comment no longer calls a bug a residual. No
numeric values quoted ⇒ Check G-safe.)

**Out of scope, explicitly:** wiring omission (B) into `piQ` (ruled out now, A-1); a
dedicated ag deflator (P0c stays parked — and note it would require a *coordinated* change
to `w_pq_nm` (which was set `+0.0035` at au_pac.mod:1730 precisely to carry ag's price
slice) and to check (i), not just a new series); an inventories nominal share leg
(`share_iv_nom`) — see Open questions; any weight change.

---

## W1 — Payload activation as a MODIFICATION of `dynare/gates/check_nl.m` (+ `check_nl_fwd.m`)

**No new driver file.** v1's `diagnostics/solve_backward_nl.m` is retired unbuilt (A-4):
`check_nl.m` already contains the compile, `assert_ss_resid`, the backward assert, the
same `T = −(J0\Jm1)` / `R = −(J0\Jexo)` construction, the same Newton `backsolve`, the
quadratic 10×/1× band, and the report-then-assert structure. One census, one `backsolve`,
one report. The June driver (`branch_ref_solve_backward_nl.m`) is superseded by this
modification and is kept only as historical reference in `research/`.

Implementers edit the two gate files directly (they are `.m` gates, not the monolith —
allowed). Every write stays prefixed/self-locating per the CWD doctrine.

### W1.M1 — header comment rewrite (`check_nl.m:1-18`)

Replace the header's purpose text so it records: (a) the corrected gap interpretation —
gap(nl−lin) = Divisia payload + CES curvature + u_meas_bev, with the payload isolated by
direct computation, never by Jacobian argument; (b) the census history 1 → 2 → 3 (2026-08-03:
`u_meas_bev` was always nonlinear but invisible to the old scoped probe — the probe never
touched `u_gap`/`nairu_rep`, while the gate's own report showed `u_meas_bev` as the argmax
gap variable for `eps_i`/`eps_g`); (c) the concurrency warning (owns `dynare/au_pac/` +
`+au_pac/` — never run concurrently with any gate/pin/diagnostic); (d) "a gate report is
not proof the gate ran" — header stamps timestamp + dims + live `w_qn_nm`/`pi_ss_au`;
(e) the Run line unchanged.

### W1.M2 — named census set (replaces the bare count)

**Current** (`check_nl.m:21-22`):
```matlab
EXPECT_NLROWS = 2;
e = getenv('NL_ROWS'); if ~isempty(e), EXPECT_NLROWS = str2double(e); end
```
**Change to:**
```matlab
NLSET = {'piQ','ln_QN_nm','u_meas_bev'};   % the complete census (2026-08-03; two independent mechanical scans)
EXPECT_NLROWS = numel(NLSET);
e = getenv('NL_ROWS'); if ~isempty(e), EXPECT_NLROWS = str2double(e); end
```
The audit assertion compares the **set of equation names** against `NLSET` (order-free),
not just the count; on mismatch print every offending row via the existing `eqname`
helper (which already uses the correct plural field `M_.equations_tags` with an `isfield`
guard — numerics-N1's `M_.equation_tags` singular was a v1 spec typo, not a gate bug).
There is NO allowlist: a new nonlinear equation must come back through spec review.

### W1.M3 — probe replacement (`check_nl.m:49-61`)

The scoped `pn`/`pd` probe (current lines 50-61, including the asymmetric K/N deltas) is
replaced by four probes. **Preserve the hard-won lesson as a comment on P1**: "the old
scoped probe needed ASYMMETRIC ln_K_nm/ln_N_eff deltas because the CES depends on the
DIFFERENCE K−N; a uniform delta left the CES row undetected. The random full-vector probe
moves K−N generically — do not replace it with a hand-picked list again."

- **P1 (full-vector, the real audit):** `rng(20260803)`; TWO independent draws × TWO
  scales (0.1 and 0.01): `yp = [ys;ys;ys] + scale*randn(3*n,1)` (each time block perturbed
  independently). Guard (closure-N5): if `any(~isfinite(g1p(:)))`, halve the scale and
  retry (≤5 times), record the final scale in the report — the two `exp()` rows can
  overflow. Differing rows: `find(any(abs(g1p−g1ss) > 1e-9, 2))`. **Expected set, every
  draw and every scale: `NLSET` exactly.** Identity of the set across the two scales is
  the evidence for the census (two draws at one scale test only draw noise).
- **P2 (endo×exo):** one draw perturbing y as P1 (scale 0.1) AND `x = 0.1*randn(1,ne)`.
  Expected set: `NLSET` (no endo×exo products exist; new rows ⇒ FAIL, enumerated).
- **P3 (scoped nominal-block probe):** perturb
  `{share_Qm_nom, share_Qnm_nom, share_Qnmk_nom, share_Qdw_nom, pQ_level_nm, p_Qm_level,
  p_Qg_level, p_Qdw_level}` by +0.5 in all three time blocks. Expected: exactly `{piQ}`.
  Comment to add (closure §1.4): a uniform 3-block perturbation zeroes every `Δp̃` at the
  perturbed point, so the `piQ` row moves via the **price columns**
  (`∂piQ/∂p_i(t) = share(-1)/100`), not the share columns — a future "improvement" that
  perturbs a single block changes what is being tested; don't.
- **P4 (ag positive control — inverts v1's negative control, A-3):** perturb
  `share_Qag_nom` ALONE by +0.5 in all three time blocks. Expected **after E1**: exactly
  `{piQ}` (ag's lagged share is now a live Divisia weight). If the set is empty, the E1
  fold-in is not compiled in — FAIL with the message "ag fold-in absent: apply
  main-session edit E1 (DESIGN_SPEC_v2)".
- **N5 lead-check at perturbed points (numerics-N5):** at every P1/P2 perturbed point also
  assert `max|g1p(:, 2n+1:3n)| < 1e-10` — the SS-only backward check misses an SS-zero
  product at a lead; two lines.

### W1.M4 — `backsolve` upgrades (`check_nl.m:118-134`)

Current code (quoted for the implementer):
```matlab
function [Y, maxres] = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,H,T,R)
    Y = repmat(ys,1,H); maxres = 0;
    for t=1:H
        x = zeros(1,ne); if t==1, x(j)=imp; end
        if t==1, ylag = ys; else, ylag = Y(:,t-1); end
        yt = ys + T*(ylag-ys); if t==1, yt = yt + R(:,j)*imp; end
        rfin = Inf;
        for it=1:12
            r = au_pac.dynamic_resid([ylag; yt; ys], x, params, ys);
            rfin = max(abs(r));
            if rfin < 1e-12, break; end
            g1 = full(au_pac.dynamic_g1([ylag; yt; ys], x, params, ys, rv,cv,cp));
            yt = yt - g1(:,n+1:2*n) \ r;
        end
        maxres = max(maxres, rfin); Y(:,t) = yt;
    end
end
```
Changes:
1. Signature gains `tol` (callers pass 1e-12; the floor measurement passes 1e-14);
   `maxit = 25` (was 12).
2. **Off-by-one fix (numerics-N3):** after the inner loop, evaluate the residual ONCE at
   the accepted `yt` and use *that* value for `maxres` — the current code reports the
   pre-update residual when `maxit` is exhausted (the post-convergence figure was fine,
   the exhaust path was not).
3. **Finiteness:** if `any(~isfinite(yt))`, abort the shock immediately, return
   `maxres = Inf` (caller handles — M5).

### W1.M5 — Newton death is an evidence-preserving FAIL (numerics-N4)

Per shock: if `backsolve` returns `maxres >= 1e-10` (or `Inf`), set the row verdict
`NEWTON-FAIL (period-level detail in log)`, set `newt_ok = false`, and **continue to the
next shock**. The gate's existing aggregate-then-assert structure (report written at :111,
`assert` at :113) already guarantees the report survives; keep it. No `error()` mid-run.

### W1.M6 — horizon, floor measurement (numerics-B4)

`H = 200` (was 120; pin-convention horizon, lets permanent shocks settle). Because the
model carries exact unit roots (`max|eig(T)| = 1.000000`, `check_bk_var_report.txt`) that
integrate Newton error without decay, the negligibility threshold must be **measured, not
assumed**:
- Re-run ONE shock (`eps_pcom`, the largest measured payload) at 1σ with `tol = 1e-14`;
  `fl = max_t |gap1(τ=1e-12) − gap1(τ=1e-14)|` over all variables. Report `fl`.
- **Assert `NOISE >= 10*fl`** (with `NOISE = 1e-8` as today). If this fails, the
  instruction in the report is "lower τ or add one iterative-refinement Newton step" —
  do not widen NOISE.

### W1.M7 — conditioning row

Report `1/rcond(J0ss)` (and `rc = rcond(J0ss)`) in the header block — one line; `J0ss` is
already formed at :45. This is the multiplier on Newton-tolerance error injection.

### W1.M8 — standing unit-root drift row (numerics-B4.3)

Per shock, on the NONLINEAR 1σ path: `drift = max_t |Ynl1(i_cyc,t) − Ynl1(i_nm,t)|` where
`i_cyc/i_nm` index `pQ_level_nm_cyc` / `pQ_level_nm` (deviations; both `ys = 0`). By §0.2
this is identically zero in exact arithmetic, so whatever it measures IS the unit-root
numerical drift. Report per shock + max; sanity assert `< 1e-6` (loose; the measured floor
`fl` is the fine diagnostic).

### W1.M9 — linear-arm-vs-production cross-check (numerics-N6)

`stoch_simul(order=1, irf=200)` (au_pac.mod:4660) has already computed 1σ order-1 IRFs.
For `eps_i` (1σ): assert `max_t |Ylin1(v,t) − oo_.irfs.([v '_eps_i'])(t)| < 1e-9` for
`v ∈ {piQ, pQ_level, yhat_au}` over `t = 1..200`; report the measured max. This ties the
gate's linear arm to the production decision rule — the evidence behind every
"bit-identical" claim.

### W1.M10 — payload block: `divisia_corr` + the (A)/(B)/(C) decomposition

For each SUB shock, along the NONLINEAR 1σ deviation path (`Ynl1`, already `− ys`; §0.2:
plain first differences, NEVER subtract `pi_ss_au`), for `t = 2..H`:

```matlab
DpQ   = pQ(t) − pQ(t−1);                                  % aggregate cyclical inflation, Δp̃Q
payload(t) = (1/100)*( (s_nm(t−1)+s_ag(t−1))*(Dp_nm(t) − DpQ)
                     + s_m(t−1)  *(Dp_m(t)  − DpQ)
                     + s_nmk(t−1)*(Dp_g(t)  − DpQ)
                     + s_dw(t−1) *(Dp_dw(t) − DpQ) );     % the recentred correction, transcribed from E1
A(t) = (w_qn_nm+w_qn_ag−w_pq_nm)*Dp_nm(t) + (w_qn_m−w_pq_m)*Dp_m(t);   % weights read LIVE from M_.params
B(t) = (pi_ss_au/100) * s_VA_sum(t−1);                    % the DISCLOSED first-order omission
C(t) = (1/100) * s_VA_sum(t−1) * DpQ;                     % the leak the recentring removed
```

Report per shock: `payload` peak; `divisia_cum = Σ_t payload(t)` at H; peaks and
cumulative sums of A, B, C. Nothing hardcoded: all weights and `pi_ss_au` from
`M_.params` via name lookup.

**Transcription identity (honestly labelled — algebra §9.1):**
`max_t | (piQ_nl − piQ_lin)(t) − (Δ pQgap_level(t) + payload_nl(t)) | < 1e-10`, where
`pQgap_level = pQ_level_nl − pQ_level_lin`. This holds identically for whatever legs the
gate transcribes — it proves the gate transcribed E1 correctly, NOT that E1 is the right
equation. The correctness evidence is the (A)/(B)/(C) decomposition against the exact
five-sector Divisia, which the report prints beside the payload.

**Expectations (report-only, no economic assert — v1's D12 retained and now consistent):**
payload nonzero for `eps_pcom`/`eps_pQ_nm`/`eps_tot_perm`/`eps_wdr`; small for `eps_i`
(post-recentring the old closure-N7 objection is resolved: the leak that made `eps_i`
ambiguous is now in C, reported separately). `share_VA_sum_nom`/`share_E_sum_nom` paths:
reported, bounded/reverting adjudication is qualitative (they measure model economics, not
gate correctness) — and note `share_E_sum_nom`'s price wedge contains the
`share_m_nom`-vs-`ln_MN` import-deflator inconsistency (overlay uses
`w_m_ne*p_M_ne_level + w_m_e*p_M_e_level`; the nominal hub `ln_MN` uses `p_M_level`, an
independent accumulator) — named in the report as a known wedge component (algebra §9.3;
see Open questions).

### W1.M11 — shock subset and σ framing (A-5)

`SUB` (current :65) gains `'eps_wdr'` (trade-share + `kappa_xq` CES-leg coverage — the
closure-stress session flagged the eps_wdr wedge):
```matlab
SUB = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp','eps_cn','eps_tot_perm','eps_wdr'};
```
All impulses remain **1σ and 10σ**, σ read live via `stdv = sqrt(diag(M_.Sigma_e))`
(already at :67). The report's per-shock rows print the impulse in BOTH raw units and σ
(here trivially 1σ/10σ) — the memo quotes 1σ-equivalent payloads only.

### W1.M12 — the permanent-ToT SCENARIO block (A-5)

A separate, clearly-delimited report section:
```
--- NONLINEAR DETERMINISTIC SCENARIO: permanent +10% ToT ---
impulse: eps_tot_perm = +10.0 raw  (= 10% permanent commodity-price level; = 200 sigma at
the compiled stderr 0.05, printed live)  -- NOT an IRF; NOT comparable to CURRENT_IRF_PINS
```
Run `backsolve` at raw impulse 10.0 with Newton-death caught per M5 (a divergence here is
a reported scenario outcome, `newt_ok` untouched — the scenario is exempt from the
quadratic band, which a 200σ impulse would fail by design via cubic terms). Report the
payload block for the scenario, plus the 1σ-equivalent conversion
`payload_1σ ≈ payload_scenario × (σ/10)²` quoted WITH the measured `gap10/gap1` ratio from
the standard arms as the evidence the quadratic law holds at moderate amplitude. The memo
leads with the 1σ-equivalent number and shows the scenario beside it, labelled in both
percent and σ.

### W1.M13 — verdict mechanics and report

- The existing per-shock verdict logic (:83-91) is retained: `OK(negl)` iff
  `max|G10| < NOISE`, `OK(quad)` iff `ratio ∈ [80,120]`, else `CHECK` → `fo_ok=false`.
  v1's separate nominal-subset assertion "A6" is **dropped** (numerics-B5: the
  real/nominal partition does not exist — the CES reaches `share_VA_sum_nom` with a ×58.3
  net gain via `yhat_nm_dem = ln_Q_nm_dem − w_qn_nm·ln_QN_nm − …` (:3510) and
  `pQ_level_nm`'s `b2_pQ` leg; the argmax-based band is variable-agnostic and already
  correct). v1's D9 rationale ("nominal block clean of CES curvature") is struck.
- Header line prints: datestr, dims per §0.6 convention, live `w_qn_nm`, `pi_ss_au`,
  `1/rcond(J0ss)`, REGIME.
- New report sections in order: census block (P1×2×2 / P2 / P3 / P4 row-name sets),
  floor row (`fl`, NOISE, pass), drift rows (M8), lin-vs-irfs row (M9), per-shock table
  (existing format + payload/A/B/C columns or a second table), scenario block (M12),
  final PASS/FAIL line listing every component flag.
- Report write stays `fopen('gates/check_nl_report.txt','w')` (already prefixed);
  write-then-assert order retained.

### W1.M14 — `check_nl_fwd.m` (scope: census + probe only)

- `EXPECT_NLROWS` 2 → 3 via the same `NLSET` mechanism (:16).
- Probe (:38-42) replaced by P1 (two draws × two scales, finiteness guard) with the same
  named-set assertion. P3/P4 and the payload/scenario blocks are NOT added — the payload
  is a REGIME=0 production-side diagnostic; the fwd gate's job is census + PF correctness.
- Drive-by CWD fix: :109 writes `check_nl_fwd_report_%s.txt` bare (lands in `dynare/`,
  violating the prefix doctrine); change to `sprintf('gates/check_nl_fwd_report_%s.txt',rtag)`.
- Run under BOTH `REGIME=2` and `REGIME=1` in W3.

### W1.M15 — acceptance criteria (implementer, static review before W3)

- Both gate files modified in place; no new solver file exists; exactly one `backsolve`.
- `grep` confirms: prefixed/self-locating writes only; no hardcoded weight or pin values
  (all read from `M_.params`/`M_.Sigma_e`); no `pi_ss_au` subtraction anywhere in the
  payload arithmetic; no `cd`; no reads of `research/`.
- Every assert routes through the aggregate flags → single end `assert` after the report
  is written. No `error()` inside the shock loop.
- No MATLAB run by the implementer — first execution is W3.

---

## W2 — Check H extension (`dynare/aux/check_weight_closure.py`): fix first, pin second (A-6)

Pure python; values from `model_object.json` via the existing `mf` import; hashes from
`.mod` text (structure only, never values). The pre-existing 8 checks (a)–(h) are NOT
touched and must keep passing throughout.

### W2.1 — check (i): overlay partitions + cross-basis wedges

New `check_i(P, tol)` styled on `check_a`, **absolute** tolerance (weights are
hand-rounded literals; the existing `--tol` flag is relative for (a)/(b) — document the
dual semantics in the `--tol` help string and in each label; closure-N3):

1. `w_qn_m + w_qn_nm + w_qn_nmk + w_qn_dw + w_qn_ag = 1` (measured today: dev ≤ 1.2e-16)
2. `w_pq_nm + w_pq_m + w_pq_nmk + w_pq_dw = 1` — **flag as a HARD SS REQUIREMENT** in the
   label and `--explain` text (numerics-N8): the `LT_P` trend cancels in `pQ_level`
   (:2184) iff this sum is 1, and `model(balanced_growth_test_tol=1e6)` (:2134) disables
   Dynare's own symbolic BGP test, so nothing else catches a break; A1/SS would fail hard.
3. `w_c + w_ib + w_ih + w_gc + w_gi + w_x − w_m = 1` — rationale: the two-sided closure
   exposure of §0.3 (a repair on the expenditure side keeps (a)/(b) green).
4. `w_m_ne + w_m_e = 1`
5. Cross-basis wedge legs (closure-N4 + A-6), fixed bounds (constants, not `--tol`):
   `|(w_qn_nm + w_qn_ag) − w_pq_nm| ≤ 0.005`, `|w_qn_m − w_pq_m| ≤ 0.005`,
   `|w_qn_nmk − w_pq_nmk| ≤ 0.005`, `|w_qn_dw − w_pq_dw| ≤ 0.005`, AND the
   equal-and-opposite identity `((w_qn_nm + w_qn_ag) − w_pq_nm) + (w_qn_m − w_pq_m) = 0`
   (abs ≤ 1e-9). `--explain` cites au_pac.mod:1730 (design intent: `w_pq_nm` carries ag's
   price slice) — the bound formalises a rule that is today only a comment, and it is the
   invariant that keeps the §0.4 price wedge equal-and-opposite (today ±0.0014, cannot
   false-fire at 0.005).

### W2.2 — check (j): overlay equation-drift guard, pinned POST-fix

New dict `OVERLAY_EQ_HASHES` over **16 equations**: `piQ`, `piQ_dom`, `share_Qm_nom`,
`share_Qnm_nom`, `share_Qnmk_nom`, `share_Qdw_nom`, `share_Qag_nom`, `share_VA_sum_nom`,
`share_x_nom`, `share_m_nom`, `share_c_nom`, `share_ib_nom`, `share_ih_nom`,
`share_g_nom`, `share_ig_nom`, `share_E_sum_nom`.

**Extractor — new function; `eq_rhs_text` is NOT touched** (its behaviour is load-bearing
for the pinned (h) hashes; its two targets are single-line equations for which it is
valid — add a comment saying exactly that and that it is INVALID for multi-line/comment-
preceded equations, numerics-N7):

```python
def eq_rhs_text_block(name):
    """Equation text for [name='NAME']: starting at the line AFTER the tag line, strip
    '//' comments from each line FIRST, then accumulate stripped text until it contains
    the terminating ';' (a ';' inside a comment must never terminate the scan);
    whitespace-collapse to single spaces. Returns None if the tag is absent."""
```

`check_j()` iterates the dict: extraction failure (None), empty block, or a block that
does not contain both the equation name and an `'='` ⇒ **FAIL loudly** (never hash a
degenerate block — measured today, `piQ_dom`'s preamble comment at :2474 contains a `';'`
and a raw-first scan yields two comment lines and no equation; and the OLD single-line
`eq_rhs_text` returns the EMPTY STRING for both `piQ` and `piQ_dom`).

**Pinning protocol — fix first, pin second (A-6):** implementers land the code with every
value set to the sentinel `"PENDING-MAIN-SESSION-EDIT-E1-E4"`. On the pre-fix tree the
script therefore prints, for check (j):
`FAIL — hashes pending: apply DESIGN_SPEC_v2 main-session edits E1-E4, then run
--print-eq-hashes and paste the measured values` — and exits 1 while (a)–(i) still pass
(9/10). The main session pins measured values only AFTER E1–E4 are applied (W3 step 6).
Hashes are measured by running `--print-eq-hashes`, never invented; the docstring records
the pin-time mod_sha1.

### W2.3 — housekeeping

- `--print-eq-hashes` prints both dicts, section-headed (`(h)` then `(j)`).
- Docstring CHECKS section gains (i)/(j); every "8 checks" phrasing becomes "10 checks";
  the shared-parameter statement is written per §0.3 (eight parameters, two-sided
  closure). The pre-commit hook runs the script by exit code — no hook change.
- Acceptance (post-pin): `python3 dynare/aux/check_weight_closure.py` exits 0 printing
  `PASS (10/10 checks)`; `--explain` shows the (i) leg tables incl. the BGP rationale;
  editing a **comment** near `piQ_dom` does NOT change its (j) hash; editing an equation
  token DOES; corrupting one pinned hash in a scratch copy flips (j) to FAIL.

---

## W3 — Verification protocol (main session, strictly serial; per A-2)

Never run two MATLAB/Dynare jobs concurrently (shared `dynare/au_pac/` build dir).
Generous timeouts (≤600000 ms) or background+poll.

### W3.0 — preconditions

```
git status                                          # dirty from implementers is expected; NO commits
python3 dynare/aux/model_facts.py --check           # FRESH
python3 dynare/aux/check_weight_closure.py          # EXPECTED: FAIL 9/10 — (j) pending-sentinel message (pre-fix by design)
python3 dynare/aux/check_structural_claims.py       # PASS
python3 dynare/aux/check_prose_staleness.py --all   # advisory sweep (closure-N8); Check G blocks at commit on ADDED lines —
                                                    # mark deliberate historical quotes [superseded]; stamp new docs via model_facts.py --stamp
```

### W3.1 — pre-edit IRF baseline

Implementers deliver a small script `dynare/diagnostics/irf_prepost.m` (new diagnostic;
mode via env var `IRF_PREPOST_MODE`, values `save`/`compare`; report + baseline `.mat`
self-locating via `fullfile(fileparts(mfilename('fullpath')), ...)`; it compiles
`au_pac.mod -DREGIME=0 nograph`, which runs the .mod's own `stoch_simul(irf=200)`, then
saves/compares `oo_.irfs`).

```
IRF_PREPOST_MODE=save /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"
```
Artifact: `dynare/diagnostics/irf_prepost_baseline.mat`.

### W3.2 — apply the main-session .mod edits

Main session applies E1, E2, E3, E4 as literal replacements. (Doctrine: no agent touches
the monolith.)

### W3.3 — bit-identity comparison (the A-2 evidence)

```
IRF_PREPOST_MODE=compare /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"
```
Adjudication, hard-coded in the script: identical field sets; every `oo_.irfs` field
**bitwise identical** (`isequal`) EXCEPT fields prefixed `share_Qnm_nom_` and
`share_VA_sum_nom_`, which MUST differ (E2 is a bug fix to those two reporting variables)
— their new peaks are reported. ANY other nonzero difference ⇒ FAIL ⇒ revert the edits and
stop (the edits were constructed to be order-1 inert; a diff means a transcription error).
Also confirm (already verified 2026-08-03, re-run for the record):
```
grep -c "share" dynare/pins/CURRENT_IRF_PINS.txt    # expect 0 — no pinned IRF can move
```

### W3.4 — refresh the model object (compile-before-export hazard)

The compile in W3.3 already refreshed the build; export must follow a compile, never
precede one (export stamps the CURRENT mod sha over LAST-compile values):
```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare/paper'); export_model_object"   # from repo root
python3 dynare/aux/model_facts.py --check           # FRESH
```

### W3.5 — pin check (j), close Check H

```
python3 dynare/aux/check_weight_closure.py --print-eq-hashes   # measure post-fix hashes
# paste the (j) section values into OVERLAY_EQ_HASHES (replacing the sentinels), then:
python3 dynare/aux/check_weight_closure.py                     # PASS (10/10 checks)
python3 dynare/aux/check_structural_claims.py                  # PASS (E3 removed the false claim)
```

### W3.6 — the battery (register §3; full, because E1/E2 are equation changes)

Strictly serial, in this order:

```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"                      # REGIME=0
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"                          # HYBRID
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"   # full-MCE — run ALL THREE
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl"                          # the modified gate — headline run
REGIME=2 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl_fwd"
REGIME=1 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl_fwd"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare'); check_gn_residuals"        # from REPO ROOT (per its header)
```
Plus: the C21 fragility register script (local-only under `research/`, per register §3).
**Repin is NOT run**: order-1 IRFs are bit-identical (proved by W3.3, which is stronger
than a repin diff); if a repin is nevertheless performed later, set the vintage env var
(known hazard: `repin_irf` silently back-dates the pin vintage when it is unset).
**Tier-3 (`bash dynare/aux/check_tier3_sync.sh`) requires a clean tree** (it git-mutates
and restores) ⇒ runs POST-COMMIT, per established practice; note it as owed in the
register entry.

Expected artifacts: `gates/check_bk_var_report.txt`, `gates/check_bk_report.txt` (×2
regimes), `gates/check_nl_report.txt` (ending PASS with the new blocks),
`gates/check_nl_fwd_report_R2.txt` / `_R1.txt` (now correctly in `gates/`),
`diagnostics/irf_prepost_report.txt`, the GN report.

### W3.7 — adjudication

**GO-LIVE SOUND** iff ALL of:
- W3.3 clean (bitwise identity outside the two expected families; pins untouched);
- all three BK gates PASS;
- `check_nl` OVERALL PASS with: census set = `{piQ, ln_QN_nm, u_meas_bev}` at both scales
  and both draws; P2 same; P3 = `{piQ}`; P4 = `{piQ}`; transcription identity < 1e-10;
  `NOISE ≥ 10·fl`; drift rows < 1e-6; lin-vs-`oo_.irfs` < 1e-9; every SUB shock
  `OK(negl)`/`OK(quad)`; Newton max residual < 1e-10 on the standard arms;
- both `check_nl_fwd` regimes PASS;
- `check_weight_closure.py` PASS 10/10; `check_structural_claims.py` PASS;
- payload nonzero for `eps_pcom`/`eps_pQ_nm`/`eps_tot_perm`/`eps_wdr` (reported values,
  no numeric gate); scenario block either converged or its Newton-death is investigated
  before the memo quotes any scenario number.

**BLOCKS:**
- SS residual fail (any gate) ⇒ model defect: suspects are the `log_deflator`
  declarations / `steady_state_model` (§0.2), NOT hand-written offsets; escalate to the
  register; STOP.
- Unexpected census row ⇒ an unclassified nonlinearity entered; amend §0.1 + this spec;
  never allowlist in the gate.
- W3.3 non-clean ⇒ revert E1–E4, diagnose the transcription, reapply.
- Transcription identity fail ⇒ gate-side payload arithmetic bug (fix M10, not the .mod).
- `NOISE < 10·fl` ⇒ lower τ / add refinement step; never widen NOISE.

### W3.8 — on success

Main session fills the memo placeholders from `gates/check_nl_report.txt`, pastes the
register entry (register is local-only), and commits (human decision) with Checks E/G/H
firing at pre-commit; then runs Tier-3 post-commit.

---

## W4 — Documentation deliverables (implementers write; measured numbers stay `⟨TBD:check_nl_report⟩`)

### W4.1 — `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/GOLIVE_MEMO.md`

Open with a fresh `model_facts.py --stamp`. Sections:

1. **What went live** — the recentred, ag-inclusive Divisia reweighting correction in
   `piQ` + the fixed `share_Qnm_nom` + the payload measurement inside the standing gate
   `check_nl`. What "live" means: a *Divisia inflation report plus its feedback through
   the deflator block* under the nonlinear deterministic backward solve; production
   order=1 is untouched and bit-identical (W3.3 evidence); `pQ_level` and every level
   consumer remain fixed-weight — this is NOT Divisia nominal aggregation (numerics-N10).
   The nonlinear path is a **deterministic response path**, never called an IRF, never
   compared to `CURRENT_IRF_PINS.txt` (numerics-N9).
2. **Nonlinearity census** — the §0.1 table verbatim, census history 1→2→3, and the
   June-driver correction (gap = payload + CES + u_meas_bev, payload isolated by direct
   computation).
3. **Headline numbers** — LEADS with the 1σ payloads per shock (peak + `divisia_cum`),
   with the **(A)+(B)+(C) decomposition beside the payload** so the reader sees what is in
   the index and what is deliberately not (A-1): (A) base wedge, (B) the disclosed
   first-order omission (post-fix ≈ the inventories slice), (C) the leak the recentring
   removed. The +10% permanent-ToT case appears beside it, explicitly labelled
   "nonlinear deterministic SCENARIO, impulse +10% = 200σ (compiled stderr, quoted live)",
   with the 1σ-equivalent conversion and the measured quadratic ratio as evidence.
   `eps_i` contrast row included.
4. **Overlay↔closure audit verdict** — §0.3 as corrected: overlay untouched by the m/n
   rescale; **eight shared parameters** with Check H; two-sided closure exposure; "Check H
   extended to 10 checks (i: partitions + cross-basis wedges incl. the Σw_pq SS
   requirement, j: overlay equation hashes pinned post-fix)".
5. **Interpretation & limits** — real GDP stays fixed-weight by ruling; piQ stays
   fixed-weight at order 1 by design (disclosed omission, measured size quoted); CES
   curvature contaminates all gaps incl. the nominal block (×58.3 net path into
   `share_VA_sum_nom` — do not claim a clean real/nominal split); ag folded in via the
   `pQ_level_nm` imputation (dedicated ag deflator = P0c, parked, requires a coordinated
   `w_pq_nm` change); inventories carry no nominal share (the (B) residual);
   `share_m_nom`-vs-`ln_MN` import-deflator wedge named; `u_meas_bev` leaf caveat;
   unit-root drift + measured noise floor quoted.
6. **Provenance** — report paths, mod_sha1 of the run, dims per §0.6 convention, exact
   command lines.

### W4.2 — `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/register_entry_draft.md`

- §1 entry (open→closed): "Nominal-P×Q activation: piQ correction recentred + ag folded
  in + share_Qnm_nom actual-VA fix (main-session edits E1-E4, DESIGN_SPEC_v2); payload
  measured inside gates/check_nl.m (census 3: piQ, ln_QN_nm, u_meas_bev); order-1
  production bit-identical (irf_prepost, pins untouched); Check H → 10 checks. Verified
  ⟨date⟩, reports: gates/check_nl_report.txt, diagnostics/irf_prepost_report.txt. Owed
  post-commit: Tier-3."
- §3 note: the payload/scenario blocks live inside `check_nl` (standing battery member) —
  re-run after any change touching piQ, the deflator levels, the overlay, or the CES.
  `divisia_cum` is NOT promoted to a gate row (rulings: it is a cumulated second-order
  object exposed to unit-root accumulation; the standing gate row is the drift diagnostic
  `max_t|pQ_level_nm_cyc − pQ_level_nm|` instead).
- §4 (parked): P0c ag dedicated deflator (with the coordinated-`w_pq_nm` caveat);
  `share_iv_nom` inventories leg; `share_m_nom`-vs-`ln_MN` deflator alignment.
- §5 restatements (do-not-re-chase): no CES/CET; real shares pinned; activation =
  nonlinear deterministic solve, not order-2; **piQ fixed-weight at order 1 by design —
  the omitted first-order term is disclosed, adjudicated 2026-08-03, do not re-wire
  without battery+repin**; Check E grammar NOT to be extended for the overlay comment
  (ruling recorded at E3).

---

## Review resolutions (A-7: every blocking and non-blocking item, one row each)

Dispositions: **ADOPTED** (implemented as specified above), **ADOPTED-AS-ADJUDICATED**
(implemented per the binding A-ruling, which may differ from the reviewer's preferred
remedy), **REBUTTED** (with the algebra/reason).

| # | review | item | disposition |
|---|---|---|---|
| 1 | algebra B1 | piQ omits the first-order term `(pi_ss_au/100)·share_VA_sum_nom(-1)` | ADOPTED-AS-ADJUDICATED (A-1): NOT wired — piQ stays fixed-weight at order 1 by design; legs recentred (E1); term becomes a disclosed omission in the .mod comment, the gate's (B) row, and memo §3/§5 |
| 2 | algebra B2 | `share_Qnm_nom` uses potential nm VA; missing `+100*yhat_nm_dem` | ADOPTED (A-2): edit E2; consequences stated; W3.3 bit-identity + full battery; pins confirmed share-free |
| 3 | algebra B3 | ag exclusion unjustified; P3 negative control entrenches it | ADOPTED (A-3): E1 folds `share_Qag_nom(-1)` into the nm leg; probe P4 is the inverted positive control; P0c stays parked |
| 4 | algebra B4 | W1 duplicates check_nl/check_nl_fwd with contradictory EXPECT_NLROWS | ADOPTED (A-4): W1 is now a modification of both gates; no new file; one census (named set), one backsolve |
| 5 | algebra B5 | impulses not σ-normalised; A6 near-vacuous | ADOPTED (A-5): all impulses σ-framed via live `M_.Sigma_e` (M11); v1's A6 dropped for the existing argmax band (M13); memo leads 1σ-equivalent; ToT = SCENARIO (M12) |
| 6 | algebra B6 | check (j) would pin the defects; extractor ambiguous; (i) misses the cross-basis invariant | ADOPTED (A-6): sentinel-then-pin protocol (W2.2); strip-//-first extractor with name+'=' assert; equal-and-opposite wedge identity + bounds in (i).5 |
| 7 | algebra §9.1 | A5 "proof by identity" oversold — tests transcription only | ADOPTED: relabelled "transcription identity" (M10); correctness evidence = the (A)/(B)/(C) decomposition against the exact 5-sector Divisia |
| 8 | algebra §9.2 | W1.6 implementer note right for an unstated reason | ADOPTED: §0.2 states the log_deflator mechanism and cites the generated dynamic_resid piQ row; raw-levels branch deleted |
| 9 | algebra §9.3 | `share_m_nom` vs `ln_MN` use different import deflators | ADOPTED (named, not fixed now): flagged in the gate report as a known `share_E_sum_nom` wedge component, memo §5, register §4 parked item |
| 10 | algebra §9.4 | dims 410 vs compiled 411 mismatch | ADOPTED (A-8): §0.6 convention stated wherever dims print |
| 11 | algebra §9.5 | :2771 reword also unparseable — claim stays unguarded | ADOPTED: E3 deletes the falsifiable claim rather than qualifying it; ruling recorded: no Check E grammar work (the census in check_nl is the machine guard) |
| 12 | algebra §9.6 | W2.4-2 would enshrine a bug as a "residual" | ADOPTED: E4 written POST-E2 — residual = −100·iv_gap + symbolic wedge, no numerics in the comment |
| 13 | algebra §9.7 | A1 bound 1e-9 is a third invented number | ADOPTED: gate keeps `assert_ss_resid` at its documented 1e-6 (static); the dynamic residual at `[ys;ys;ys]` is reported with the same 1e-6 bound (measured ~4.4e-16) — no third number (also closure-N1) |
| 14 | algebra §10.1 | OQ1: fold ag now, P0c parked | ADOPTED (= A-3) |
| 15 | algebra §10.2 | OQ2: cumulative-Σ gate row — not yet; natural home check_nl | ADOPTED: payload lives in check_nl; `divisia_cum` not promoted (register §3 note) |
| 16 | algebra §10.3 | OQ3: structural predicate in Check H, not Check E prose parsing | PARTIALLY ADOPTED: check (j) hashes freeze the piQ/overlay structure (the drift class); the fuller "SS-zero-factor product" predicate is not built — the check_nl census asserts the same fact dynamically each run |
| 17 | algebra §10.4 | OQ4: lead 1σ; report (A)+(B)+(C) beside divisia_cum | ADOPTED (= A-5 + M10) |
| 18 | numerics B1 | check_nl exists, does ~85% of W1; contradictory census | ADOPTED (A-4): fold-in chosen (their option a); the asymmetric-K/N lesson preserved verbatim as a P1 comment (M3) |
| 19 | numerics B2 | correction not mean-invariant — gap×inflation leak, mid-payload size | ADOPTED (A-1): E1 recentres via `Δp_i − Δp̃Q` (their "minimal exact fix"); leak becomes the measured (C) row |
| 20 | numerics B3 | ag omission is a spec bug; P3 control must invert | ADOPTED (A-3): E1 + P4 |
| 21 | numerics B4 | assertion floor unmeasured; exact unit roots integrate Newton error | ADOPTED: `1/rcond(J0)` row (M7); τ=1e-14 floor measurement with `NOISE ≥ 10·fl` assert (M6); drift row `max_t|cyc−nm|` per shock (M8); maxit 25 (their refinement-step alternative satisfied by the tighter loop + final-residual fix) |
| 22 | numerics B5 | "nominal block clean of CES" false (×58.3 amplifier); A6 vs D12 contradiction | ADOPTED: v1 A6 + D9 struck entirely (M13); the sum residuals are never asserted on; the CES-reach fact goes in memo §5 |
| 23 | numerics B6 | eps_tot_perm 10.0 = 200σ; k-arm 2000σ; designed-in false FAIL | ADOPTED (A-5): standard arms at 1σ/10σ; 10% ToT isolated as the band-exempt SCENARIO (M12) with dual percent/σ labelling |
| 24 | numerics N1 | `M_.equation_tags` doesn't exist (plural + isfield) | ADOPTED: v1 spec typo; the gates' existing `eqname` helper is the required mechanism (M2) |
| 25 | numerics N2 | raw-levels branch injects −0.00625·share per leg | ADOPTED: branch deleted; §0.2 states the true reason (ys=0 + log_deflator substitution) and forbids any `pi_ss_au` subtraction in the gate (also closure B1) |
| 26 | numerics N3 | post-convergence assert dead; reported Newton residual off by one | ADOPTED: M4.2 — final residual evaluated at the accepted `yt` for both report and flags |
| 27 | numerics N4 | fatal error() destroys the report for all shocks | ADOPTED: M5 — per-shock NEWTON-FAIL verdict, aggregate-then-assert retained |
| 28 | numerics N5 | SS-only lead-check misses SS-zero products at a lead | ADOPTED: M3 — `max|Jp1| < 1e-10` asserted at every P1/P2 perturbed point |
| 29 | numerics N6 | nothing ties the linear arm to the production rule | ADOPTED: M9 — `Ylin` vs `oo_.irfs` at 1σ for eps_i, tol 1e-9 (looser than their 1e-12: QZ-vs-LU paths differ by O(cond·u); measured value reported) |
| 30 | numerics N7 | eq_rhs_text silently empty for piQ/piQ_dom; strip-order trap | ADOPTED: W2.2 — new `eq_rhs_text_block` strip-first + name/'=' assert + FAIL on empty; `eq_rhs_text` untouched but its validity limits documented |
| 31 | numerics N8 | Σw_pq = 1 is a hard SS requirement (BGP test disabled) | ADOPTED: (i).2 label + `--explain` rationale (W2.1) |
| 32 | numerics N9 | nonlinear path is a deterministic response, not an IRF | ADOPTED: report + memo wording (W4.1 §1); never compared to pins |
| 33 | numerics N10 | divisia_cum is a shadow level; "replacing fixed weights" overstates | ADOPTED: framing corrected in §0.5 and memo §1/§5 |
| 34 | numerics OQ1-4 | ag now / no gate row yet, drift row instead / reword only / 1σ headline | ADOPTED: all four rulings implemented (A-3, W4.2 §3, E3, A-5) |
| 35 | closure B1 | raw-levels branch wrong — Dynare already consumed the trend | ADOPTED (same as numerics N2): branch deleted; generated `dynamic_resid.m:67` cited in §0.2; gate computes plain first differences only |
| 36 | closure B2 | potential-VA share ⇒ live mis-weighted Divisia weight + leak split | ADOPTED (A-2 + A-1): E2 preferred-fix wording adopted almost verbatim; their optional `share_iv_nom` NOT adopted now (open question; (B) discloses the iv slice instead); their battery + pins-check caveat implemented at W3.3/W3.6 |
| 37 | closure B3 | extractor terminates inside a comment; piQ_dom trips today | ADOPTED (A-6): strip-first order mandated; name+'=' assertion; acceptance test on piQ_dom |
| 38 | closure B4 | "only shared object is w_qn_nm" false — eight parameters | ADOPTED: §0.3 corrected; propagated to memo §4 and register draft |
| 39 | closure N1 | A1 defined on two objects (static vs dynamic) | ADOPTED: both checks named separately, same 1e-6 bound (see row 13) |
| 40 | closure N2 | trend cancellation mis-attributed; A1-failure narrative misdirects | ADOPTED: §0.2 rewritten; W3.7 escalation names the true suspects |
| 41 | closure N3 | "Σ=1 exact" false in FP; --tol relative-vs-absolute trap | ADOPTED: §0.3 quotes the measured 1.2e-16 deviation; dual tol semantics documented in the flag help and labels (W2.1) |
| 42 | closure N4 | cross-basis wedge unbounded — the drift Check H cannot see | ADOPTED: (i).5 with 0.005 bounds + :1730 citation (W2.1) |
| 43 | closure N5 | P1 unit-blind, Inf/NaN-unguarded, single-scale | ADOPTED: finiteness + halve-and-retry + two scales, set identity across scales (M3) |
| 44 | closure N6 | census corroborated mechanically | ADOPTED (A-8): §0.1 cites both scans as `[stated]`; downstream cites, never re-derives |
| 45 | closure N7 | "eps_i near-zero" expectation doesn't follow under the leak | ADOPTED: post-recentring the expectation is restated on the pure payload; leak reported separately as (C); no economic assert (M10) |
| 46 | closure N8 | Check G missing from preconditions | ADOPTED: W3.0 advisory sweep + [superseded] instruction + stamp discipline |
| 47 | closure Q1 | ag: fix B2 first, then bounded approximation; P0c coordinated-w_pq caveat | ADOPTED: sequencing honoured (E1+E2 together); the coordinated-`w_pq_nm` caveat recorded in W4.2 §4 |
| 48 | closure Q2 | no gate-v2 row for divisia_cum | ADOPTED (register §3 note) |
| 49 | closure Q3 | reword only; delete the claim; record the no-grammar ruling | ADOPTED: E3 + ruling in W4.2 §5 |
| 50 | closure Q4 | keep the 10% headline (1σ ≈ solver noise) | ADOPTED-AS-ADJUDICATED (A-5): the memo LEADS with the 1σ-equivalent quoted via the measured quadratic ratio (which sidesteps the direct-1σ noise-floor concern — the number is measured at moderate amplitude and converted), with the 10% scenario presented beside it in both percent and σ; closure's noise-floor point is honoured by M6's measured floor rather than by leading with 200σ |
| 51 | closure §1.6 | "no BK gates needed" correct for v1's scope, escape clause binds if .mod changes | ADOPTED: E1/E2 are equation changes ⇒ W3.6 runs the FULL battery, exactly per the escape clause |

---

## Decisions table (v2)

| # | decision | rationale |
|---|---|---|
| D1 | No new driver file; modify check_nl/check_nl_fwd | A-4; one census, one backsolve, one report; staleness doctrine |
| D2 | piQ stays fixed-weight at order 1; omission DISCLOSED, measured, never wired silently | A-1; wiring = battery + repin + belief implications |
| D3 | Recentred legs `(Δp_i − Δp̃Q)` + ag fold-in in one .mod edit | A-1/A-3; pure reweighting, still SS-zero × SS-zero, bit-identical |
| D4 | Named census set `{piQ, ln_QN_nm, u_meas_bev}`, no allowlist | corrected census (✔✔); new nonlinearity routes through spec review |
| D5 | Payload isolated by direct computation + transcription identity + (A)/(B)/(C) | Jacobian argument cannot separate CES curvature; identity alone proves only transcription |
| D6 | Impulses σ-framed; 10% ToT = SCENARIO, band-exempt, dual-labelled | A-5; 200σ must never be headlined or asserted quadratic |
| D7 | H=200 with measured noise floor + drift row + rcond | numerics-B4; unit roots integrate Newton error — measure, don't assume |
| D8 | Newton death = evidence-preserving per-shock FAIL | numerics-N4; report survives |
| D9 | Sum residuals reported, never asserted; no real/nominal "clean" claim | numerics-B5; CES reaches the nominal block ×58.3 |
| D10 | Check H → 10 checks; (j) pinned only post-fix via sentinels | A-6; a guard must not freeze defects or fire on the repair |
| D11 | New `eq_rhs_text_block` (strip-first); `eq_rhs_text` untouched | (h) pins load-bearing; piQ/piQ_dom multi-line |
| D12 | Full register §3 battery + bitwise irf_prepost; NO repin; Tier-3 post-commit | E1/E2 are equation changes (escape clause); bit-identity is the stronger evidence; Tier-3 needs a clean tree |
| D13 | .mod edits are MAIN-SESSION-ONLY literal replacements | doctrine: agents never edit the monolith |
| D14 | Comments quote no numeric values; feeds-nothing claims deleted not qualified | Check G / Check E survivability |

## Open questions (genuinely open — none blocks W1–W4)

1. **`share_iv_nom` inventories leg** (closure-B2's optional extra): adding
   `share_iv_nom = 100*iv_gap` to the overlay and `share_VA_sum_nom` would make the
   closure check's "~0" literally true and shrink the disclosed omission (B) to the price
   wedge alone. One more equation + dims change + battery. Worth bundling with the next
   .mod-touching change?
2. **`share_m_nom` vs `ln_MN` import-deflator alignment** (algebra §9.3): re-point the
   overlay to `p_M_level`, or document the wedge permanently? Needs a look at
   `def_p_M_level`'s accumulator before deciding.
3. **Does `eps_wdr` stay in `SUB` permanently**, or drop after the first verified run if
   its payload proves negligible? (Cost: one shock × two arms per gate run.)
4. **P0c (dedicated ag deflator)** stays parked; if ever activated it requires the
   coordinated `w_pq_nm`/check-(i) change (closure Q1) — record kept in W4.2 §4 so the
   scope is not underestimated later.
