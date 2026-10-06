# NEXT SESSION — implement PFMODE: perfect-foresight solves in AUSPAC (register §1.-65)

<!-- model-sha1: d80309afd0d0eab4a64b9939ea978bffd9b7bd2d | repo-head: 20dd1653 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Implement the perfect-foresight simulation mode scoped at
**`research/model_build/numerics_bgp/pf_mode_scoping_2026-08-20/SCOPING_pf_mode.md`** — read that document FIRST and in
full; it carries the design (D1–D6), gates (G1–G6), scenario library (E1–E5), risks (R1–R6) and
kill criteria. This prompt is the execution order, not a restatement. Then read register
§1.-65 and §1.-64 (`research/open project issues.md` — quote the spaces in shell). Verify the
repo state before assuming anything: this doc was written at HEAD `20dd1653` with the
§1.-64/§1.-65 deliverables **uncommitted**; check `git log --oneline -3` and the register's top
entries to see what has landed since.

## Mission

Phases 0 and 1 of the scope: add the `PFMODE` preprocessor branch, prove feasibility, harden
with asserting gates, run the standing battery once, leave the tree dirty for the human to
commit. Phases 2–3 (scenario library E2–E3, staggered E4) ONLY if Phase 0–1 are green and time
permits — they are separable and can roll to another session.

## Execution order

1. **Phase 0 probe.** Add the `PFMODE` flag (default 0) gating ONLY the simulation-command
   region of `dynare/au_pac.mod` (:4247–4283 at the stamped sha — re-locate by content, line
   numbers drift; the `@#if OPS == 0` block is the anchor and the precedent). `PFMODE=1`:
   `perfect_foresight_setup(periods=400); perfect_foresight_solver;` + empty deterministic
   `shocks;` block. Add the guard `@#error` for `PFMODE==1 && OPS==1`. The model block is
   UNTOUCHED — if you find yourself editing anything above the shocks/command region, stop:
   you have left the scope.
2. Compile: `DYN_FLAGS="-DREGIME=1 -DPFMODE=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd
   dynare -batch "..."` — **unknown #1 resolves here**: the preprocessor has never been asked
   for `perfect_foresight_*` alongside `log_trend_var`/`log_deflator` in this repo. If it
   crashes: build the minimal repro, document it, and CHECKPOINT — the stripped-LT fallback
   (scope §3 Phase-0 item 2) is a principal decision, do not take it unilaterally.
3. Solve E1 (unanticipated 100bp `eps_i`, one-period, injected via `oo_.exo_simul` from a
   MATLAB driver — D2). Measure wall time and iterations (**unknown #2**). Run:
   - **G1 (keystone):** PF path must match the fresh R1 `stoch_simul` IRF — re-run the R1 IRF
     yourself, do not read numbers from any doc (a gate report is not proof the gate ran; pin
     values live in `dynare/pins/CURRENT_IRF_PINS.txt`, never hardcode them). The model is
     linear except the CES aggregator (`ln_QN_nm`), so expect near-exact agreement; verify the
     residual gap SHRINKS with a 1bp shock. A non-shrinking gap = defect (shock-timing
     convention or terminal artifact). G1 must be green before anything else proceeds.
   - **G3:** horizon insensitivity, `periods` 300 vs 600, paths over Q1–200 invariant.
   - **G4:** jumpers revert; run one permanent shock (`eps_tot_perm` or `eps_pop_bar`) and
     confirm I(1) accumulators PARK rather than being dragged to terminal SS — this validates
     the D5 argument (only the 11 stationary jumpers carry leads) empirically.
4. **Phase 1 harden.** `dynare/pf/` per D3: `pf_run.m` (compile-if-needed, inject, solve,
   save; header carries the R6 rule verbatim), `pf_gates.m` (G1–G4 as `error()`-asserting
   checks writing `pf/pf_gates_report.txt`), scenario stubs. CWD convention: **write
   `pf/...`-prefixed, load bare**, or self-locate via `mfilename('fullpath')`.
5. **Battery + cleanup.** The .mod was edited, however guarded → run the full register §3
   battery once (all three BK gates, tier3 needs a clean tree — coordinate with the human if
   the tree carries uncommitted §1.-64/65 files; G2 of the scope = `PFMODE=0` compile leaves
   `au_pac/model/json` unchanged). **Recompile R0 last** — every PFMODE/REGIME=1 compile
   overwrites `dynare/au_pac/` and the appendix checks read those artefacts (items 7–8 fail
   spuriously otherwise; the §1.-64 session hit and handled exactly this).
6. **Record.** Findings doc `research/pf_mode_implementation_<date>/` with a
   `model_facts.py --stamp` header; register entry §1.-66 (insert ABOVE the current top entry
   — newest first); memory file + MEMORY.md line. Claims marked
   `[stated]`/`[inferred]`/`[unverified]`.

## Hard rules (violations are session failures)

- **NEVER commit, push, branch, or stash** — leave the tree dirty and report.
- **PF output is scenario exhibits, NEVER gate evidence** (R6): no pin, battery item, or
  conformance verdict may cite a PF path where a stochastic object exists. PF certifies
  nothing about uniqueness — it will solve specifications the BK gates would refuse.
- **Genuine-`dd` trending beliefs under PF are OUT OF SCOPE** (D6) — refuted for the
  stochastic solve at §1.-64; PF tolerating them is noted, not licensed. Do not experiment.
- G1–G5 are correctness WALLS (a failure is a stop); family-magnitude comparisons are
  comparators (disclose, never tune — 2026-08-18 ruling).
- Closed items stay closed: `alpha_c_r=0` is load-bearing (it is also the predicted reason E3
  shows no forward-guidance puzzle — measure, don't "fix").

## Traps (all have bitten before)

- `DYN_FLAGS` **REPLACES** the whole flag string — always pass REGIME and PFMODE together.
- MATLAB is not on PATH: `/Applications/MATLAB_R2026a.app/bin/matlab`, `-sd dynare`, generous
  timeouts (600000 ms) or background + poll.
- Never write `*/` inside a `.mod` comment (blinds Checks M/N).
- `options_.steadystate.nocheck` is set for some REGIME/PVMODE combos — assert
  `max|oo_.steady_state| ≈ 0` in the driver yourself (R4).
- Check E fires when `au_pac.mod` is staged; the PFMODE branch adds no structural comments,
  keep it that way.
- If anything here contradicts the compiled model, the model wins: `python3
  dynare/aux/model_facts.py <name>` for values, never grep, never prose.

## Checkpoints (pause for the principal)

Preprocessor rejection of PF+trend-vars (fallback is a design fork); Newton non-convergence
that homotopy doesn't fix; runtime that makes E4 infeasible as designed (>~15 min/solve); any
G1 gap that does not shrink with shock size; any temptation to touch the model block.
