# NEXT SESSION — family solution-stack mechanics: PFWEE staggered (Phase 3), E5 history-replay, ELB scoping (register §1.-68 when worked)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cf7116fb | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Follow-on from §1.-66/§1.-67 (PFMODE + Phase 2). The spec-level family comparison is
exhausted; these are the remaining SOLUTION-STACK mechanics. Read first, in full:
`research/model_build/numerics_bgp/pf_mode_scoping_2026-08-20/SCOPING_pf_mode.md` (Phase 3 = E4/G5; E5 deferral),
register §1.-65..67, and the §1.-67 findings
(`research/model_build/numerics_bgp/pf_phase2_and_jumper_validation_2026-08-20/`). Verify repo state (`git log
--oneline -3`) before assuming anything.

## Mission (in order; 1 and 2 are the session; 3 is scope-only; 4-5 are notes)

### 1. Phase 3 staggered expectations via NATIVE PFWEE — not a hand-rolled loop

FR-BDF's staggered mode (update §6.4.3, "the most credible benchmark") = sequential PF
re-solves as information arrives. Dynare 7.0-arm64 ships this natively:
`perfect_foresight_with_expectation_errors_setup/solver` (verified present 2026-08-20,
`matlab/perfect-foresight-models/`; the solver signature carries homotopy +
marginal-linearization support across informational periods — machinery a bespoke loop
would have to reinvent). **Decision to execute: use PFWEE for E4 unless it fails on the
monolith; the hand-rolled re-solve-and-splice loop is the fallback, not the plan.**

- Probe: PFWEE on the PFMODE=1 R1 compile with a trivial two-period information structure;
  the unknown is monolith-scale behaviour, same class as the §1.-66 unknown #1 — and note
  that unknown #1's blocker was NOT the expected suspect; bisect before believing any error.
- **G5 (WALL, from the 1.-65 scope): staggered path → plain PF path as the information lag
  → 0** (all-at-once revelation must reproduce E1/E2 exactly). Get G5 green before any
  staggered exhibit.
- E4 exhibit: the E2 double shock revealed progressively (FR-BDF fig 6.4.6-6.4.7 shape);
  optionally the market-implied-path variant. Runtime is a non-issue (~6 s/solve, §1.-66).
- Drivers in `dynare/pf/` per the standing conventions (write prefixed, load bare).

### 2. E5 — history under alternative expectation regimes (the WP2965 §3 signature)

The one family exhibit AUSPAC still cannot produce: re-run an episode (inflation surge
2021-23 is the family's choice) under VAR vs hybrid vs MCE expectations. Both prerequisite
layers now exist; this session composes them:

- Extract the historical structural shock sequence with the OPS layer (REGIME=0 only — the
  OPS guard is load-bearing). `matlab -sd dynare -batch` with OPS=1; the smoother output is
  the shock history.
- Replay under R1/R2 **with agents surprised each quarter — that is PFWEE (item 1), not
  plain PF**: all-revealed-at-start is the wrong information structure for history. Item 1
  is therefore a dependency; do not start E5 before G5 is green.
- ⚠ ADJUDICATION POINT, do not skip: the smoothed shocks are an R0-conditional object —
  replaying them under R1/R2 is a cross-regime composition. That is what WP2965 does too,
  but say so explicitly in the findings, and check sensitivity where cheap (e.g. the
  monetary-shock subset vs the full set). A regime-dependent shock history presented as
  regime-free is an object mismatch of the §1.-49 class.
- Exhibit: per-regime paths of pi_au / yhat_au / i_au over the episode vs data. R6 applies
  with full force: these are EXHIBITS. No pin, no conformance verdict.

### 3. ELB / occasionally-binding constraints — SCOPE ONLY, principal-gated

PF unlocks `mcp`-tagged constraints (`perfect_foresight_mcp_problem.m` ships); the
stochastic order-1 solve never can. Family-relevant (both institutions ran 2020-21
constrained). **But an `mcp` tag lives in the MODEL BLOCK — the first PF feature that would
touch shared equations.** Scope the design that preserves the §1.-66 G2 byte-identity
guarantee (a PFMODE-guarded tag vs a sim-region rule swap vs a separate guarded policy-rule
variant), enumerate gates, DO NOT IMPLEMENT. Touching the model block without the principal
is the same checkpoint class as the §1.-65 stripped-LT fallback.

### 4-5. Notes only (write into the findings doc, no work)

Extended path (`ep/` ships): the other half of WP2965's "PF or extended path" — value is
narrow (nonlinear stochastic fans) given the stochastic solve exists; park unless a fan
exhibit is wanted. NLS-with-annealing PAC estimation (`pac.estimate.nls`): estimation-
mechanics difference vs the iterative-OLS fixed point; only relevant if a PAC block is
reopened for other reasons — never re-estimate settled coefficients for parity's sake.

## Hard rules (violations are session failures)

- **NEVER commit/push/branch/stash** — leave dirty, report. `git add -f` will be needed for
  any new `dynare/pf/*.txt` evidence when the human commits (blanket ignore).
- **R6**: PF/PFWEE output is scenario exhibit, NEVER gate evidence — for the PRODUCTION ll
  model, unchanged. **D6 is superseded (§1.-68, principal ruling, 2026-08-20):** genuine-dd
  is now a directed program — but it lives in the PARALLEL DD TWIN
  (`research/sessions_archive/NEXT_SESSION_dd_twin_scoping.md`), never in this session's work on the
  production model. Items 1-2 here (PFWEE, E5) serve BOTH tracks: build them on production
  PFMODE as specified; the twin will reuse them.
- `au_pac.mod` is expected UNTOUCHED in items 1-2 (drivers only). If any item seems to need
  a model-block edit, that is item-3 territory: stop and checkpoint.
- No battery unless the .mod changes. If any REGIME=1/PFMODE compile runs (it will),
  **recompile R0 before ending the session** and re-verify `model_facts --check`.

## Traps (all have bitten)

- MATLAB not on PATH; `-sd dynare`; one MATLAB at a time; generous timeouts, background+poll.
- **MATLAB segfaults at teardown after PF-family solves** — judge runs by the report's final
  pass token, never the exit code (§1.-66).
- `DYN_FLAGS`/flag strings REPLACE, not append — pass REGIME and PFMODE together.
- OPS=1 is REGIME=0-only (`@#error` guard) — the E5 extraction and replay are DIFFERENT
  compiles; never try to combine flags.
- PFWEE call signatures: read the shipped headers, not the manual from memory — 7.0 API.
- `check_gn_residuals` is a repo-root invocation (not `-sd dynare`) if it comes up.
- Never write `*/` in a .mod comment (Checks M/N); Check E fires when au_pac.mod is staged.

## Checkpoints (pause for the principal)

PFWEE preprocessor/solver rejection at monolith scale after a genuine bisection; any
temptation to touch the model block (item 3 is scope-only); the E5 cross-regime adjudication
if the sensitivity check shows the composition is doing real work; any G5 gap that does not
vanish under all-at-once revelation.
