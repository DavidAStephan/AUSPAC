<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: 522789a5 (model_facts --check echoes head=fd87bb6, a dead pre-history-rewrite SHA -- see MEMO preamble) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# PATCH C — `kappa_xq`: literal → derived GE fixed point (`dynare/au_pac.mod`)

**Companion to `MEMO_kappa_xq_consistency.md`. DO NOT APPLY IN THIS WORKFLOW.** Both
`old_string`s below were byte-verified against the working tree this session
(`sed -n` re-read, exact match, count 1 each). Per repo doctrine an agent never edits
`au_pac.mod` directly — this is the Edit-ready spec for the human/sanctioned implementer.

```
+==============================================================================================+
|  GATING CONDITIONS -- ALL required, in order, before this patch may be applied.              |
|  None are satisfied as of this writing. Applying with <D_GE_XQ> unresolved is a hard error.  |
|------------------------------------------------------------------------------------------------|
|  0. <D_GE_XQ> MEASURED, not guessed. D = w_qn_nm - |two-point gain| of the CUMULATIVE-gap    |
|     arbiter (Sigma_{t=0..200} yhat_nm_dem(t) under a permanent eps_wdr shock, monotone in    |
|     kappa_xq -- MEMO Sec 7). The stale 2026-06 D=0.1928 is a sanity band, NOT a value.        |
|     Confirm which statistic dynare/gates/check_trend_consistency.m actually reports (MEMO    |
|     Sec 7) before reusing its KX| rows for this solve.                                       |
|  1. Register re-read at execution time -- research/open project issues.md -- for any new     |
|     ruling on kappa_xq, the gap identity (register Sec 1.-4), or workstream A's rescale.      |
|  2. Stress-gate eps_wdr row measured BEFORE and AFTER, cumulative-gap metric, PLUS a          |
|     reported eps_gprod row (dln_wdr carries eps_gprod too, :3235, which also hits             |
|     ln_lambdaN_LR at :2879). Requires SPEC_B's eps_wdr row to be pinned as the cumulative      |
|     statistic with stated H(=200) and shock size before this gate counts as executed.         |
|  3. Full register Sec 3 gate battery: all three BK gates serialised (check_bk_var REGIME=0,   |
|     check_bk HYBRID, DYN_FLAGS="-DREGIME=1" check_bk full-MCE), Tier-3 check_tier3_sync.sh    |
|     (clean tree), C21 fragility register, check_gn_residuals.                                 |
|  4. Repin: repin_irf (AUSPAC_PIN_VINTAGE set) + derive_nominal_pins / derive_supply_pins +     |
|     irf_uncertainty_bands. kappa_xq is MP-exogenous (zero under eps_i, :1530-1531 comment) --  |
|     any monetary pin movement is a RED FLAG, not a repin, and blocks the patch.                |
|  5. Tooling regen: dynare/aux/comment_inventory.json pins decl_text 'kappa_xq = 0.1125;' at   |
|     :11594-11599 -- regenerate explicitly (no pre-commit check covers this file; core.hooksPath|
|     -> .githooks/, checks A-G, none of which cover comment_inventory.json).                    |
|  6. If workstream A's m_x rescale has landed by then, this patch must be re-verified against   |
|     the POST-RESCALE m_x = 0.3387846973 (the eight-leg factor 0.9853892210, NOT the six-leg    |
|     0.9801116 -- MEMO Sec 3) before <D_GE_XQ> is solved, since re-measuring D on the wrong m_x |
|     vintage would re-import the same closure error into kappa_xq.                              |
+==============================================================================================+
```

## Assignment-order constraint (load-bearing)

`kappa_xq` is currently assigned at `au_pac.mod:1532`, BEFORE its formula inputs are
assigned (`w_x` `:1597`, `m_x` `:1606`, `w_qn_nm` `:1650`, `w_x_res` `:1699`, `w_x_ag`
`:1700`). A derived expression at `:1532` would read unset parameters (Dynare executes
parameter assignments in file order). The assignment must move below `:1700`. Hence a
two-edit patch: Edit 1 deletes the stale literal in place (leaving a pointer comment, not a
dangling gap), Edit 2 inserts the derived assignment after the `w_x_ag` line.

Verified this pass (independent re-check of `SPEC_C_kappa_xq_feer.md`'s math-review
appendix claim): `kappa_xq`'s only readers are `:2584` and `:2672` (declaration `:621`,
assignment `:1532`, `model_facts.py kappa_xq` → "3 further live-code line(s)": the two
readers plus one comment-adjacent reference); nothing between `:1532` and `:1700` reads it;
no `@#if` gating in the `:1520-1710` span. The relocation is safe.

## Edit 1 of 2 — remove the stale literal, leave the relocation pointer

`old_string` re-verified byte-exact against the working tree at `au_pac.mod:1530-1532`
this session (`sed -n '1528,1533p' dynare/au_pac.mod`, exact match):

```
old_string:
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) raises market potential.
// ln_wdr is MP-exogenous => zero under eps_i => monetary bit-identical.
kappa_xq = 0.1125;

new_string:
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) raises market potential.
// ln_wdr is MP-exogenous => zero under eps_i => monetary bit-identical.
// kappa_xq assignment MOVED below w_x_ag (:1700 block): the derived form reads w_x, m_x, w_x_res, w_x_ag, w_qn_nm,
// all of which are assigned after this point (assignment order is load-bearing for parameter expressions).
```

## Edit 2 of 2 — insert the derived assignment after `w_x_ag`

`old_string` re-verified byte-exact against the working tree at `au_pac.mod:1699-1700` this
session (`sed -n '1696,1702p' dynare/au_pac.mod`, exact match):

```
old_string:
w_x_res     = 0.513;    // resource (mining) share of total exports by gross value
w_x_ag      = 0.10;     // F8 (2026-07-04 Stage 5): rural/agriculture share of total exports; ln_x_eq tracks ln_Q_ag at this weight (drought->exports)

new_string:
w_x_res     = 0.513;    // resource (mining) share of total exports by gross value
w_x_ag      = 0.10;     // F8 (2026-07-04 Stage 5): rural/agriculture share of total exports; ln_x_eq tracks ln_Q_ag at this weight (drought->exports)
// kappa_xq DERIVED (weight-closure 2026-08-02; moved from the trade-coefficient block above for assignment order):
// exact GE fixed point kappa_xq = A/(w_qn_nm - D): A = w_x*m_x*(1-w_x_res-w_x_ag)*beta_x is the permanent eps_wdr
// export-demand VA content (MODEL_HISTORY_AND_FINDINGS.md "Export-capacity into market potential"); D = <D_GE_XQ>
// is the MEASURED induced demand per unit of potential, D = w_qn_nm - |two-point gain| where the gain is the slope
// of the CUMULATIVE gap SUM_{t=0..200} yhat_nm_dem under permanent eps_wdr (the end-of-horizon level is forced to 0
// by theta_dem for ANY kappa_xq and identifies nothing -- MEMO Sec 7). D is GE-measured: income second-rounds via
// the potential-anchored ib_hat/c_hat targets AND the capital-into-potential loop (ln_QN_nm -> ib_hat -> K ->
// ln_QN_nm); re-measure D whenever m_x/w_qn_nm/w_x_res/w_x_ag or the ib anchor changes. CALIBRATED-DISCLOSED, not
// an estimate. See research/model_build/accounting_identities/weight_closure_2026-08-02/MEMO_kappa_xq_consistency.md.
kappa_xq = w_x * m_x * (1 - w_x_res - w_x_ag) * beta_x / (w_qn_nm - <D_GE_XQ>);
```

**`<D_GE_XQ>` is a placeholder token, not applicable syntax.** It must be replaced by a
literal numeric value before this edit is ever applied — Dynare will not parse `<D_GE_XQ>`.

**Fallback variant** (if parameter-expression assignment proves fragile under the
preprocessor or `export_model_object`): keep a numeric literal at the same relocated
position, `kappa_xq = <solved value>;`, with the identical formula comment plus the
literal's input vintage stated inline. The Check-G-visible disclosure comment is the
non-negotiable part; the expression form is the preferred part, not a requirement.

## Post-patch sanity checks (to run once `<D_GE_XQ>` is resolved, before commit)

1. `kappa_xq` recomputed from the new expression must reproduce the solved value used to
   fix `<D_GE_XQ>` (tautological but catches transcription errors in the literal fallback).
2. `python3 dynare/aux/model_facts.py kappa_xq` post-regen must show the assignment site at
   its new line number and the correct formula text in `decl_text`.
3. `python3 dynare/aux/find_dead_names.py` — confirm the relocation did not orphan any name
   between `:1532` (old site) and `:1700` (new site); hand-verify any survivor per doctrine.
4. Monetary-pin bit-identity (gate 4 above) — `kappa_xq` is MP-exogenous, so `eps_i` pins
   must not move; if they do, treat it as a wiring defect in the relocation, not a repin.

## Sequencing (human/orchestrator only; this agent never runs MATLAB)

1. Resolve `<D_GE_XQ>` via the workstream-B cumulative-gap two-point solve (gating
   condition 0).
2. Re-read the register (gating condition 1).
3. Apply Edit 1 and Edit 2 to `dynare/au_pac.mod`.
4. Regenerate `dynare/aux/model_object.json`
   (`matlab -batch "addpath('dynare/paper'); export_model_object"`, repo root,
   compile-free, gate-concurrency-exempt).
5. Regenerate `dynare/aux/comment_inventory.json` (gating condition 5).
6. Full register §3 gate battery (gating condition 3), repin (gating condition 4).
7. If workstream A's rescale has landed, re-run the stress gate regardless of whether
   `kappa_xq` itself moved — the demand-side leg `w_x*m_x` moves under A's rescale while the
   potential-side leg `w_qn_nm*kappa_xq` does not, so the wedge changes even holding
   `kappa_xq` fixed.
8. Commit (human only) with this patch + `MEMO_kappa_xq_consistency.md` + regenerated
   `model_object.json` + `comment_inventory.json` + the stress-gate report together.

## Citation index

`dynare/au_pac.mod:1530-1532` (Edit 1 site), `:1699-1700` (Edit 2 site), `:1529` (beta_x),
`:1597` (w_x), `:1606` (m_x), `:1650` (w_qn_nm), `:2584`/`:2672` (readers), `:621`
(declaration). `dynare/aux/comment_inventory.json:11594-11599` (stale pin to regenerate).
`research/model_build/accounting_identities/weight_closure_2026-08-02/MEMO_kappa_xq_consistency.md` (derivation this patch
implements). `.githooks/pre-commit` (checks A-G, none covering `comment_inventory.json`,
verified live this session via `git config --get core.hooksPath` → `.githooks`,
`ls .githooks/pre-commit` → present/executable).

## Evidence discipline

Both `old_string`s: [stated], re-verified byte-exact against the working tree this session
(independent of `SPEC_C_kappa_xq_feer.md`'s own prior verification). The derived-expression
formula and its exactness argument: [stated], re-read from the cited equations. `<D_GE_XQ>`
is explicitly [unmeasured] — resolving it requires MATLAB runs excluded from this workflow.
