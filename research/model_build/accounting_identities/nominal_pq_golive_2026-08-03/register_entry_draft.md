<!-- model-sha1: c730f81ac6362e07b03b8def6f9796e2f1f9b1e9 | repo-head: 3c28165b | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# Register entry draft — Nominal-P×Q go-live

**Status of this document: FINAL — ready to paste.** E1–E4 landed and the W3 verification
protocol ran; every `⟨TO-FILL⟩` marker has been filled from `gates/check_nl_report.txt`,
`diagnostics/irf_prepost_report.txt`, `gates/check_bk_var_report.txt`,
`gates/check_bk_report.txt`, and `check_weight_closure.py`'s run output, and `§5.NN` is
renumbered to the next free slot in `research/open project issues.md` (confirmed tail:
`§5.41`, so this is `§5.42`). Paste this into `research/open project issues.md` (quote the
spaces).

---

## §1 entry (open → closed)

Suggested §1 wording (per spec W4.2, quoted near-verbatim — trim if a shorter form is
needed for the open-items list):

> **Nominal-P×Q activation: `piQ` correction recentred + agriculture folded in +
> `share_Qnm_nom` actual-VA fix (main-session edits E1–E4, `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/DESIGN_SPEC_v2.md`).**
> Payload measured inside the standing gate `gates/check_nl.m` (nonlinearity census now 3:
> `piQ`, `ln_QN_nm`, `u_meas_bev` — was 2, `u_meas_bev` was always nonlinear but invisible
> to the old scoped probe). Order-1 production is inert to numerical precision — a
> documented `NOISE_TOL=1e-9` tier, not strict bitwise identity (`irf_prepost` W3.3,
> amended per E1's new predetermined state; `dynare/pins/CURRENT_IRF_PINS.txt` untouched —
> `grep -c share` = 0). Check H
> (`dynare/aux/check_weight_closure.py`) extended 8 → 10 checks. Verified 2026-08-03,
> reports: `gates/check_nl_report.txt`, `diagnostics/irf_prepost_report.txt`,
> `gates/check_nl_fwd_report_R1.txt`/`_R2.txt`. **Owed post-commit: Tier-3**
> (`bash dynare/aux/check_tier3_sync.sh` — needs a clean tree, standard practice per D12).

## §5.42 — Nominal-P×Q go-live: `piQ` recentred, agriculture folded in, `share_Qnm_nom` fixed, payload measured inside `check_nl` — CLOSED 2026-08-03

**What this closes.** The June `research/sessions_archive/NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md`
Layer-2 activation item. Layer 1 (the share-deviation overlay, the permanent-ToT shock,
the Divisia `piQ` hook) has been on main since before this session — this entry closes the
**activation** of that machinery: the reweighting correction is now algebraically correct
(two bugs fixed) and measured as a standing diagnostic (no new driver file).

**Two `.mod` bugs fixed (both adjudicated 2026-08-03, three adversarial reviews
— `REVIEW_algebra-units.md` REJECT, `REVIEW_numerics.md` REVISE, `REVIEW_closure.md`
REVISE — resolved in `DESIGN_SPEC_v2.md` A-1..A-8):**

1. **`piQ`'s correction was not mean-invariant and carried a same-order leak.** The
   pre-fix form `share_i(-1) × Δp_i` moves under a uniform rise in *all* sector deflators
   even when the weights don't sum to zero, and embeds a second-order `share_VA_sum_nom(-1)
   × Δp̄Q` term inside what was meant to be a pure reweighting. **E1 recentres every leg to
   `share_i(-1) × (Δp̃_i − Δp̃Q)`** — invariant to a uniform deflator rise by construction
   (`Σ s_i(Δp_i−Δp̄) = Σ s_i Δp_i − (Σs_i)Δp̄`, the subtracted common term exactly cancelling
   the leak). The now-isolated leak is reported as decomposition row (C), not silently
   folded into the payload.
2. **Agriculture was excluded from the correction with no stated reason** (a spec bug, not
   a data deferral — `w_pq_nm` was set `+0.0035` at `au_pac.mod:1730` specifically to carry
   ag's price slice on the fixed-weight side, but nothing carried it on the nominal-share
   side). **E1 folds `share_Qag_nom(-1)` into the `nm` leg** — the same convention already
   used for `w_pq_nm` and `b_pi_au_gap`. The gate's positive-control probe P4 (perturb
   `share_Qag_nom` alone, expect exactly `{piQ}` to move) replaces v1's negative control,
   which had entrenched the exclusion as if it were a tested absence.
3. **`share_Qnm_nom` read *potential*, not actual, market VA.** `ln_Q` already attributes
   `w_qn_nm·ln_QN_nm + yhat_nm_dem` to the `nm` sector, so the nominal share must track the
   same object. **E2 adds `+100*yhat_nm_dem`.** Both variables whose order-1 path this
   changes (`share_Qnm_nom`, `share_VA_sum_nom`) are reporting-only — no pinned IRF reads
   either (verified, `grep -c share dynare/pins/CURRENT_IRF_PINS.txt` = 0) — so no repin was
   triggered; the full register §3 battery was nevertheless run in full because E1/E2 are
   equation changes (the escape clause in the standing "no BK gates needed for
   reporting-only edits" convention).

**Recentring, not new information (A-1 ruling — do not re-litigate):** the exact
five-sector Divisia differs from the model's `piQ` by three terms, `(A)+(B)+(C)`: (A) the
fixed-weight-vs-nominal-weight base wedge (`±0.0014`, equal-and-opposite between the `nm`
and `m` legs — an existing, small, structural feature of the `w_qn_*` vs `w_pq_*` split,
unrelated to E1); (B) a genuine first-order composition term
`(pi_ss_au/100)·share_VA_sum_nom(-1)`, which post-E2 reduces to (up to the price wedge)
`−pi_ss_au·iv_gap(-1)/100` — inventories carry no nominal share; (C) the second-order leak
E1's recentring removes from the wired correction. **`piQ` deliberately stays the
fixed-weight `Δ pQ_level` at order 1** — wiring (B) would be a live order-1 dynamic change
(moves IRFs, needs a full battery + repin + belief-layer follow-through) and was **not
adopted**. It is instead a **disclosed omission**: named in the `.mod` comment (E1), sized
in `check_nl.m`'s (B) row every run, and stated beside the payload in the go-live memo.
**Do not re-propose wiring (B) without the full battery + repin.**

**Recentring rescale interaction — none.** The 2026-08-03 weight-closure rescale (commit
`3c28165b`, `m_i×0.985389.../n_i×1.245148...`) moved parameters that **do not appear in the
overlay at all** (`m_c, m_ib, m_ih, m_g, m_x, n_c, n_ib, n_ih, n_x` — none occurs in
`au_pac.mod:2774-2803`, grep-verified). The overlay and this activation are **untouched**
by that rescale. What Check H and the overlay *do* share is **eight parameters** —
`{w_c, w_ib, w_ih, w_gc, w_gi, w_x, w_qn_nm, w_qn_nmk}` — not the single `w_qn_nm` object a
prior (uncommitted) draft of this work claimed. **That "only shared object is `w_qn_nm`"
claim was FALSE and is corrected here, not carried forward.** The two-sided exposure this
creates — a future closure repair on the *expenditure* weights would keep Check H's
existing checks (a)/(b) green while silently breaking the overlay's
`w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1` partition — is the reason Check H gained a check
guarding that partition explicitly (below), not a reason to distrust the 2026-08-03 rescale
itself (which remains independently verified, `§` weight-closure entry).

**Gate/checker upgrades (no new driver file — A-4; June's
`branch_ref_solve_backward_nl.m` is superseded and kept only as historical reference):**

- `dynare/gates/check_nl.m` (REGIME=0, standing battery member) and `check_nl_fwd.m`
  (REGIME=1/2) gain: a **named nonlinearity census** `{piQ, ln_QN_nm, u_meas_bev}` (was a
  bare count of 2 — `u_meas_bev` was always nonlinear but the old scoped probe never
  touched `u_gap`/`nairu_rep`) with no allowlist — a new nonlinear equation must come back
  through spec review, not be silently admitted; a full-vector random perturbation probe at
  two independent draws × two scales replacing the hand-picked asymmetric-`K`/`N` probe
  (preserved as a comment: a uniform delta leaves the CES row undetected because it depends
  on the *difference* `K−N` — do not reintroduce a hand-picked list); an endo×exo probe; a
  scoped nominal-block probe (expect exactly `{piQ}`); the ag positive-control probe P4
  (expect exactly `{piQ}` post-fix — a regression alarm on E1 itself: an empty set means the
  fold-in did not compile); a measured Newton noise floor (`τ=1e-14` vs `τ=1e-12`) with
  `NOISE ≥ 10·fl` asserted instead of assumed (the model carries exact unit roots,
  `max|eig(T)|=1.000000`, which integrate Newton error without decay over the 200-quarter
  horizon); a standing unit-root drift row; a linear-arm-vs-`oo_.irfs` cross-check tying the
  gate to the production decision rule; the `(A)/(B)/(C)` payload decomposition (§ above)
  computed by direct measurement, never asserted by Jacobian argument; and a
  clearly-delimited, band-exempt +10% permanent-ToT **SCENARIO** block (200σ at the compiled
  `eps_tot_perm` stderr — explicitly not an IRF, not compared to
  `CURRENT_IRF_PINS.txt`, not asserted against the quadratic band a 200σ impulse fails by
  construction). Newton non-convergence is now a per-shock evidence-preserving `FAIL`
  (report survives for every other shock), not a fatal `error()`.
- `dynare/aux/check_weight_closure.py` gains two checks, **8 → 10**: **(i)** overlay
  partition sums (`w_qn_*`Σ=1, `w_pq_*`Σ=1 — flagged as a hard steady-state requirement,
  since `au_pac.mod:2134`'s `balanced_growth_test_tol=1e6` disables Dynare's own symbolic
  BGP test and nothing else would catch a break; the expenditure partition; the import
  split) plus fixed cross-basis wedge bounds (`0.005`) and the equal-and-opposite `nm`/`m`
  wedge identity, at absolute tolerance (documented as a distinct semantics from (a)/(b)'s
  relative `--tol`); **(j)** a 16-equation overlay hash guard, using a new
  comment-stripping, name-and-`=`-asserting extractor built because the existing
  single-line extractor returns an **empty string** for both `piQ` and `piQ_dom`
  (multi-line, comment-preceded — confirmed, not hypothetical). **(j) is pinned only after
  E1–E4 land** (sentinel-then-pin — a guard must never freeze a defect or false-fire on the
  fix that repairs it); pre-fix the checker reports `FAIL 9/10` with an explicit
  pending-sentinel message, not a silent pass.

**Verification (register §3 battery, run in full because E1/E2 are equation changes):**
all three BK gates (`check_bk_var` REGIME=0, `check_bk` HYBRID, `-DREGIME=1` full-MCE);
`check_nl` (headline run) and `check_nl_fwd` under both REGIME=1/2; a new pre/post-edit
`oo_.irfs` comparison (`dynare/diagnostics/irf_prepost.m`) — **amended from a strict
bitwise assertion to a documented `NOISE_TOL=1e-9` tier** (`DESIGN_SPEC_v2.md` W3.3;
amendment recorded in `irf_prepost.m`'s header): E1's agriculture fold-in adds
`share_Qag_nom(-1)` as a new predetermined state, so Dynare's state ordering/QZ arithmetic
reorders and 10,361 fields differ at machine-eps levels (max `3.972e-12`; core variables
`piQ`/`pi_au`/`yhat_au`/`i_au` at `1e-15`..`1e-17`) outside the two expected-to-change
reporting families (`share_Qnm_nom_*`, `share_VA_sum_nom_*`, 77+77 fields, changed by
construction per E2); `check_gn_residuals`; `check_structural_claims.py`
(now PASS cleanly — E3 deleted the false "feeds nothing live" claim on the overlay header
rather than trying to qualify it, since Check E structurally cannot evaluate an
order-conditional exemption — **ruling recorded: do not extend Check E's grammar for
this**, the machine guard for order-1 inertness is `check_nl`'s census, not prose parsing).

**Battery outcome (2026-08-03):** E1–E4 landed; `irf_prepost` PASS (noise tier, mechanism
stated above — order-1 inert to numerical precision, not strict-bitwise); BK 3/3 PASS (R0
`max|eig|=1.000000`, R2 `max|eig|=1.088581`, in band; `gates/check_bk_var_report.txt`,
`gates/check_bk_report.txt`); `check_nl` PASS, first live payload run (census `{piQ,
ln_QN_nm, u_meas_bev}`; 1σ payloads: `eps_pcom` 3.448e-02 peak, `eps_cn` 6.740e-03, `eps_i`
2.866e-05, `eps_tot_perm` 7.742e-07; recentring leak (C) now 2–3 orders of magnitude below
the payload; +10% ToT scenario payload peak 3.0971e-02, `divisia_cum` 3.4972e-02, quoted as
a 200σ scenario, **not** an IRF); `check_nl_fwd` R2+R1 PASS; Check H 10/10 (16 hashes
pinned at `mod_sha1 97c796fbd5f2c71402505eb9e8b2c064931eac97`); GN residuals PASS, max
deviation `1.11e-16` (`< 1e-14`); C21 baselines healthy, counterfactual walls unchanged
(`research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt`).

**Owed / post-commit:** Tier-3 (`bash dynare/aux/check_tier3_sync.sh`, needs a clean tree,
standard practice, not a defect of this change); the repin debt from the weight-closure
session is **unchanged** by this activation (`CURRENT_IRF_PINS.txt` still at the
2026-08-02 vintage, `eps_i` yhat `−0.372%@Q8`, vs the post-closure tree's `−0.3769%@Q8`;
today's edits did not move core IRFs, per the `irf_prepost` evidence above); a one-line
`check_gn_residuals.m:3` header fix (stale run instruction post-restructure — needs
`addpath('dynare/gates')` too); RDP/Check F debt unchanged.

## §3 note — standing battery addition

`check_nl`'s payload/(A)(B)(C)/scenario blocks are now part of the standing gate the same
way `check_bk`/`check_gn_residuals` are — **re-run `check_nl` after any change touching
`piQ`, any deflator level (`p_Qm_level`, `p_Qg_level`, `p_Qdw_level`, `pQ_level_nm`), the
nominal overlay, or the CES (`ln_QN_nm`)**, not only after a nominal-block-specific change,
since the census is variable-agnostic. `divisia_cum` (the cumulated payload level) is
**deliberately not** promoted to its own gate row: it is a cumulated second-order object
exposed to unit-root accumulation over a 200-quarter horizon and would make a poor
pass/fail threshold; the standing gate row for unit-root health is instead the drift
diagnostic `max_t|pQ_level_nm_cyc − pQ_level_nm|`, which is identically zero in exact
arithmetic (§0.2, `DESIGN_SPEC_v2.md`) and therefore a direct read of numerical drift.

## §4 (parked) — three items, none started

- **P0c — dedicated agriculture deflator.** Ag currently rides `pQ_level_nm` (E1's
  fold-in). Building a genuine ag deflator series would let ag exit the `nm` leg cleanly,
  but **requires a *coordinated* change to `w_pq_nm`** (set `+0.0035` at
  `au_pac.mod:1730` specifically to carry ag's price slice under the current fold-in) **and
  to Check H's check (i)** — not just a new data series. Do not scope this as "add a
  series"; scope it as "re-derive the fixed-weight basis and the closure bounds together."
- **`share_iv_nom` — an inventories nominal-share leg.** Would make the overlay's closure
  check (`share_VA_sum_nom ≈ 0`) literally true post-E2 instead of `≈ −100·iv_gap`, and
  would shrink the disclosed omission (B) to the price wedge alone. One new equation, a
  dims change, and the full battery. Candidate to bundle with the next `.mod`-touching
  change to this block rather than run standalone.
- **`share_m_nom` vs `ln_MN` import-deflator alignment.** The overlay's `share_m_nom` uses
  `w_m_ne*p_M_ne_level + w_m_e*p_M_e_level`; the nominal import hub `ln_MN` uses
  `p_M_level`, an independent accumulator. Contributes to the `share_E_sum_nom` price
  wedge. Needs a look at `def_p_M_level`'s accumulator before deciding whether to
  re-point the overlay or simply document the wedge permanently — not decided either way
  yet.

## §5 restatements (do-not-re-chase — these are closed rulings, not open questions)

- **No CES/CET share endogenisation.** FR-BDF/ECB-MC endogenous shares are a
  nominal/accounting effect; real GDP stays fixed-weight Divisia. Not re-litigated by this
  or any future nominal-P×Q work.
- **Real long-run shares stay pinned.** The activation touches only the *nominal* overlay
  and `piQ`'s reweighting correction, never the real-side fixed weights.
- **The reference-faithful activation is the nonlinear deterministic backward solve**
  (ECB-MC "Dynare routines for backward models" / FR-BDF perfect foresight) — **not**
  order-2 perturbation. This was true before this session and remains true; the gate
  modification implements exactly this, inside the existing `check_nl`/`check_nl_fwd`
  machinery, with no new driver file.
- **`piQ` stays fixed-weight at order 1, by design.** The omitted first-order term is a
  disclosed omission, adjudicated 2026-08-03 (A-1), sized every `check_nl` run. **Do not
  wire it without a full battery + repin + a look at the belief-layer implications** — it
  is a live order-1 dynamic change, not a reporting fix.
- **Check E's grammar is not to be extended for the overlay comment.** The E3 edit deletes
  the falsifiable "feeds nothing live" claim rather than qualifying it with an
  order-conditional exemption Check E cannot evaluate; the machine guard for order-1
  inertness is `check_nl`'s equation census, not prose parsing. Ruling recorded at E3 in
  `DESIGN_SPEC_v2.md`.
