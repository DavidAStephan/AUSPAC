# Change Plan — implementing AUDIT_FINDINGS.md (2026-07-11)

> **STATUS: COMPLETE (2026-07-11, branch `orchestator`).** All items C1–C6 implemented, each
> reviewed and signed off by `change-reviewer`, committed individually:
> C1 dd3e1d3 · C2 7416fc0 · C3 16816e7 · C4 ea06911 · C5 ad2fef1/C5b 8efce6e · C6 3b9fedd.
> C5's regen found a live drift bug (`kappa_c_gn` +18.3%), fixed in C5b per the audit's own
> prescription. Deferred items below remain deferred. See final summary in session log.

Source: `.claude/docs/AUDIT_FINDINGS.md` (Fable 5 orchestrator synthesis, 2026-07-11).
Tooling note for all implementers: **this codebase is MATLAB + Dynare** (`dynare/*.mod`, `*.m`
estimators), *not* R — despite the project CLAUDE.md's R framing. Use MATLAB/Dynare conventions.

Dispatch order below is dependency order. One change per dispatch; `change-reviewer` signs off
before the next dispatch.

---

## C1 — Free-coefficient +1 PV restriction test (Finding 1, **Critical**, double-flagged)

- **What changes:** Add a free-PV-coefficient variant to `estimate_pac_consumption.m` and
  `estimate_pac_business_inv_nm.m`; report a Wald/LR statistic against H₀: PV coef = 1. Also note
  the hardcoded `cpv2_c = 1.0` at `nls/nls_consumption.mod:26` (document, don't necessarily unpin).
  Output: a committed test report (per-block statistic + p-value) suitable for rewriting Table 3.3.
- **Why:** Audit Finding 1 — "The PAC's central empirical warrant is unsupported in-repo"; the
  4-of-5-pass claim in §3.4/Table 3.3 has no supporting test anywhere.
- **Depends on:** nothing. Runs first — it's diagnostic (new test code + report), doesn't alter
  model pins, and its result determines whether later narrative/paper work is needed.
- **Implementer:** `impl-estimation-identification` (estimation-code change; the PAC *form* itself
  is not changing — audit confirmed the quadratic Tinsley form is sound).
- **Done when:** both estimators run the nested test, statistics printed/committed, existing
  restricted estimates bit-unchanged.

## C2 — Fix optimal-control loss-ranking bug (Finding 2, **Critical**, scoped to mode 3)

- **What changes:** Re-run `forecast_optcontrol.m` on a fresh jump-off via the
  `forecast_currentvintage.m` chain. If `loss(optimal) <= loss(baseline): NO -- BUG` persists,
  audit the u-floor inequality rows in the `quadprog` call (~lines 279–282) — a correctly-posed
  convex QP cannot lose to a feasible baseline.
- **Why:** Audit Finding 2 — the tool's own committed self-audit fails (2461.9 vs 147.1, 58% cash
  peak); unfit for policy use.
- **Depends on:** nothing (independent of estimation chain). Sequenced second; parallel-safe in
  principle but dispatched serially per workflow.
- **Implementer:** `impl-solution-computation` (Dynare/MATLAB solver code).
- **Done when:** self-audit prints `loss(optimal) <= loss(baseline): YES` on a fresh jump-off, or
  the QP mis-specification is identified and fixed with the check passing.

## C3 — Bootstrap SEs for generated-regressor bias (Finding 3, **Major**, likelihood ≈ certain)

- **What changes:** Bootstrap the two-stage chain (re-draw `build_block_var.m` + final OLS jointly)
  for `b0_c` and `b0_n`; report bootstrap SEs next to the HAC column in `report_hac_tstats.m`
  output. Do **not** change point estimates or pins.
- **Why:** Audit Finding 3 — uncorrected generated-regressor bias in all headline t-stats
  (admitted at `report_hac_tstats.m:25-28`).
- **Depends on:** C1 (both touch the same estimator chain; land the +1 test first so the bootstrap
  harness can optionally cover the free-coefficient variant too).
- **Implementer:** `impl-estimation-identification`.
- **Done when:** bootstrap SE column produced for `b0_c`, `b0_n`; report committed.
- **Deferred sub-decision (user call, per audit):** whether shock-std calibration stays
  per-equation doctrine or gets a joint minimum-distance pass against `check_moments` targets.
  Not implemented without user direction.

## C4 — Wire mining-capex domestic-content spillover (Finding 4, **Major**)

- **What changes:** Extract the mining-GFCF column from `io_tables_australia.xlsx` via
  `build_io_bridge.m`; wire the domestic-content fraction into `dln_Q_nm_dem` (currently
  `au_pac.mod:3146,3162` subtract `w_ib_m·dln_ib_m` before I-O weights, netting the spillover to
  zero) with its own multiplier; re-run the 2003–2012 historical decomposition.
- **Why:** Audit Finding 4 — the flagship mining-capex→non-mining spillover is netted to zero by
  architecture; only 17.4% import leakage survives.
- **Depends on:** C1–C3 conceptually independent, but this is the one **structural model change**
  in the plan, so it lands after the diagnostic/estimation items and **before** any h-vector
  regeneration (C5) and validation (C6).
- **Implementer:** `impl-industry-disaggregation`.
- **Done when:** spillover channel live and gated, `check_bk`/identities pass, 2003–2012 historical
  decomposition re-run. If the contribution is negligible, revert to zero-multiplier and record
  that as vindicated scope (paper note) — that outcome also counts as done.

## C5 — Harden the verification chain (Finding 5, **Major**, silent-breakage risk)

- **What changes:** (i) shared `assert_ss_resid` helper called from every driver (Dynare SS check
  is globally disabled at `au_pac.mod:4196`, replacement in only 5/127 drivers); (ii) commit
  per-regime gate reports (BK, nonlinear gate) instead of reverting them — fix the stale
  `EXPECT_NLROWS=1` default and the REGIME=1 `check_bk_report.txt` pin mismatch; (iii) regenerate
  h-vectors + `kappa_c_gn` at current pins and add `b0+ΣAR+ω+GN=1` and `b0∈(0,1)` assertions to
  `check_pac_restrictions.m`. (132 hardcoded paths / CI: **deferred** — mechanical, large-radius,
  not audit-critical.)
- **Why:** Audit Finding 5 — hand-operated, drifting verification chain.
- **Depends on:** C4 (h-vectors/gate reports must be regenerated *after* the last structural
  change, or they'd immediately re-drift).
- **Implementer:** `impl-solution-computation`.
- **Done when:** helper wired, per-regime reports committed, regenerated h-vectors compared to
  pins — bit-identical ⇒ no drift; any diff is a live bug to surface, not silently overwrite.

## C6 — Industry-level backtest spanning mining boom + GFC (verdict-changer #2)

- **What changes:** Extend the pseudo-out-of-sample backtest to 2003–2012 and the GFC, adding
  mining VA and non-mining-market VA to the evaluated set (currently `varobs` = 10 aggregates,
  zero industry series; window 2015–2023).
- **Why:** Cross-cutting "built-but-not-validated disaggregation" + verdict item 2 — the single
  piece of evidence that would move the disaggregation to "empirically earning its keep".
- **Depends on:** C4 (backtest must evaluate the model *with* the spillover decision made) and C5
  (validated against a drift-free artifact chain).
- **Implementer:** `impl-validation-testing`.
- **Done when:** backtest runs over 2003–2012 incl. industry series, results committed and
  comparable to the 2015–2023 aggregate results.

---

## Deferred (with reasons)

- **Joint minimum-distance shock-std calibration** (Finding 3 tail): design decision only the user
  can make — changes estimation doctrine.
- **132 hardcoded absolute paths + CI setup** (Finding 5 tail): mechanical hygiene, large diff
  radius, no bearing on audit correctness; recommend a separate housekeeping pass.
- **Regime-choice guidance doc** (cross-cutting #3): documentation task; cheap, but out of scope
  for code implementers — can be folded into the paper pass after C1 decides Table 3.3's fate.

## Post-plan re-audit

After C1–C6: re-run `eval-adjustment-cost` and `eval-estimation-identification` (and
`eval-policy-validation` for C6) from the review project to confirm the findings are resolved.
