# Session note — landing order and rule-1 attribution (S0)

**Session** 2026-07-27 (calendar 2026-07-26) · **HEAD at time of writing** `4e3d4db`, tree clean at
session start apart from the untracked scratch/diagnostic scripts listed below (no tracked file
modified; `dynare/au_pac.mod` untouched). **Step executed:** S0 only, per the adjudicator's landing
order. S1, S2/S3, and any FIX-A authorisation are explicitly **not** implemented in this step and
must not be inferred from this note.

## 0. What S0 is

S0 is not a code or `.mod` change. It is the record, made explicit before any landing step touches
a file, that **rule 1's separation requirement — no two IRF-moving changes may land in the same
cycle without clean attribution — is satisfied *vacuously* this cycle**, because nothing landing in
S1–S3 moves an IRF, a gate value, or a pin.

## 1. The adjudication, condensed to disposition

Three items were ruled on this session (full rationale in the three deliverables below; not
reproduced here):

| Item | Disposition | What it contributes to the landing set |
|---|---|---|
| **A — COMFX (§4.3 / C16)** | STAY-OFF-ESTIMATED | Comments (K5 retirement, corrected 0.0624→0.22–0.27 comparator, object-identity warning) **plus one provably-inert parameter value**: `beta_s_news` `0.0395 → 0.1829` inside `@#if COMFX == 1` (default `COMFX=0`, so the preprocessor excises it — zero-delta at default, proof required in S3). `rho_rp_com` stays `0.35`, relabelled UNIDENTIFIED with a mandatory `[0.35, 0.90]` sensitivity band on any future activation. |
| **B — M7 / FEER (REGIME=0 medium-horizon)** | DEFER-WITH-SCOPE | Comments only. FIX-A (`alpha_s_nfa*(...)` → `(1-rho_s)*alpha_s_nfa*(...)` in the `PVMODE_iuip==0` branch of `[name='s_gap']`) is adjudicated correct on the merits but **does not land this cycle** — it is a T2-failing re-calibration under §5.18 precedent, gated on principal sign-off, the four NOT-MEASURED blocks, and A's §9 diagnosis landing first. Kept on file, exact, one-line. The false "REPORTING-ONLY / zero IRF" claims at `au_pac.mod:1438` and `:3094` are retired as comment-only corrections (the NFA leg carries 63.3% of the Q13 commodity appreciation in REGIME=0 and is not inert) — this lands unconditionally but is still comment-only, no value or structure changes. |
| **C — Shock scales / forecast fan** | Fix-root-cause, unblock behind a device fix | **Touches no `.mod` file at all.** All changes are in MATLAB harness/config code (`run_forecast.m`, `D26_oos_harness.m`, `forecast_backtest_divisions.m`, `forecast_backtest_industry.m`, `repin_irf.m` comment correction) and none is landing under S0 — S0 records the separation property, it does not execute C's single-sourcing or regeneration steps. |

## 2. Why the separation requirement is satisfied vacuously

Rule 1 exists to stop two IRF-moving changes from landing in the same cycle and confounding gate
attribution — i.e., if `check_bk` (HYBRID, 0.000444 of headroom) moved, which of two simultaneous
changes caused it would be ambiguous. That rule has force only when **two or more** candidate
changes are actually IRF-moving in the same landing cycle.

This cycle, after adjudication, **zero** of the three items contribute an IRF-moving change:

- A's contribution (`beta_s_news` value change) sits inside `@#if COMFX == 1` and `COMFX` defaults
  to `0`. At the default, the preprocessor excises the entire block containing both the declaration
  and the assignment before Dynare ever sees it. The change is provably inert — S3's acceptance
  test is an **empty pin diff** at `COMFX=0`, which is the only configuration that lands.
- B's contribution is prose (register/comment corrections) only. FIX-A — the one change in the
  entire three-item review that **would** have been IRF-moving (it edits a live equation term in
  `[name='s_gap']`, REGIME=0) — is the item explicitly **deferred**, not landed.
- C's contribution touches zero `.mod` files. Its device fixes live in forecast-harness MATLAB code
  outside the DSGE block and outside this landing cycle's scope as executed (S0 only).

So the separation requirement — "no two IRF-moving changes land together" — is met not because the
landing order carefully staggered two live changes, but because **the count of IRF-moving changes
landing this cycle is zero**. That is what "satisfied vacuously" means here: the antecedent of the
rule (≥2 IRF-moving candidates in-cycle) is false, so the rule imposes no constraint and there is
nothing to stagger or attribute.

This also means the mandatory three-gate re-run instruction attached to S1 elsewhere in the landing
order (because the 91.5% figure sits inline on the `s_gap` equation's trailing comment, so it is not
a strictly gate-free comment change) is a **precautionary** re-run against a comment-adjacency risk,
not a response to any expected gate movement. No gate value is predicted to move as a result of any
change landing this session. This note does not itself run those gates — it records the disposition
that governs whether/when they must be run in S1/S3.

## 3. The one deferred change (FIX-A), stated once for the record

Location: `dynare/au_pac.mod`, `[name='s_gap']`, `PVMODE_iuip==0` branch (cite the branch — B's own
report notes the line number drifted during M6, so pin the anchor to the branch condition, not a
line number).

```
- alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
```
becomes
```
- (1 - rho_s) * alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
```

No parameter value, new parameter, variable, state, equation, or units bridge is added — this is a
pure coefficient-scaling edit to an existing term. Effective magnitude if/when authorised:
`alpha_s_nfa_eff = 0.002 * (1 - 0.775) = 0.00045` in REGIME=0 (a level elasticity of 0.200 pp per
pp-of-GDP, matching what `PVMODE_iuip==1` already delivers).

**Gating on landing, not on this note:** four preconditions (principal sign-off on the
re-calibration classification and on moving the two RDP headline numbers; the four NOT-MEASURED
blocks measured first; A's §9/binding-constraint diagnosis done first; lands alone, own commit,
full battery, STOP if `check_bk` (HYBRID) moves at all from `1.087599`). None of the four is
satisfied by this step. FIX-A is not implemented, scheduled inline, or partially applied by S0.

## 4. Confirmation of starting state (measured, not asserted)

```
$ git status --short   # 2026-07-27, before any landing step
?? data/pac_blocks/estimate_comfx_decay_test.m
?? data/pac_blocks/m7_rer_horizon_lp.m
?? dynare/a_comfx_activate_measure.m
?? dynare/c_shock_diag.m
?? dynare/c_shock_diag2.m
?? dynare/c_shock_diag3.m
?? dynare/c_shock_diag4.m
?? dynare/m7_feer_diag.m
?? dynare/m7_feer_regime.m
?? dynare/m7_fixA_pins.m
?? dynare/m7_lobe_check.m
?? dynare/m7_model_vs_data.m
?? research/sessions_archive/session_2026-07-27/

$ git log -1 --oneline
4e3d4db fix(pins): emit per-regime commodity pins with a falsification-tested sign guard -- closes the M6 root cause

$ git diff --stat
(empty)
```

`dynare/au_pac.mod` has zero tracked modifications and appears in no untracked list. All untracked
files are analysts' diagnostic/estimation scripts (A's, B's, C's supporting evidence, per their
respective deliverables' "Artifacts and reproduction" sections) plus this session's `research/`
deliverables directory. No gate battery is required by this step: S0 makes no `.mod` edit, no
declared-stderr change, and no pin change of any kind.

## 5. Landing status after this step

| Step | Status |
|---|---|
| S0 (this note) | **DONE** — separation property recorded, FIX-A deferral recorded |
| S1 (A comments + B comments, incl. `au_pac.mod:1438`/`:3094` REPORTING-ONLY retraction) | not executed |
| S3 (A's inert `beta_s_news` value + `rho_rp_com` relabel) | not executed |
| C's device fixes (rho_af single-sourcing, regeneration, cumulating add-factor, OOS-skill confirmation) | not executed |
| FIX-A | deferred, not authorised, precondition (1)–(4) unmet |

## 6. Sources

- `research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md` — COMFX Phase-A full report (§4.3/C16)
- `research/sessions_archive/session_2026-07-27/B_m7_feer.md` — M7/FEER full report
- `research/sessions_archive/session_2026-07-27/C_shock_scales.md` — shock-scale/forecast-fan full report
- `research/open project issues.md` — register, §4.3, §5.17 (COMFX), §5.18 (M6 wiring-vs-value rule), §5.19 (pin coverage)
- Adjudicator ruling, this session (verbatim in the dispatch that produced this note; not separately filed)
