# SCOPING — a perfect-foresight (PFMODE) simulation mode, family-conformant with ECB-(RE)BASE and FR-BDF

<!-- model-sha1: d80309afd0d0eab4a64b9939ea978bffd9b7bd2d | repo-head: 73a0898 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->
<!-- (HEAD at writing: 20dd1653 + uncommitted §1.-64 deliverables. Scoping only — au_pac.mod untouched this session.) -->

**Status: SCOPE, not implementation.** Follow-on from the §1.-64 architecture deep dive. Every
mechanical claim below about `au_pac.mod` was verified against the live file this session
(line numbers cited); family claims were read first-hand from the PDFs in `references/`.

---

## 0. Why (one paragraph)

Both family MCE implementations are **deterministic**: ECB-(RE)BASE states *"the simulation of
the model uses simulation routines specialized either for backward models if all the
expectations are VAR-based, or relying on the perfect foresight solvers or extended path
simulation routine if some expectations are model-consistent"* (WP2965, implementation
section); FR-BDF 2019 *"the MCE version is solved under perfect foresight"* (wp736 §6.1.2), and
the 2025 update (post TROLL→Matlab-Dynare port) keeps perfect foresight and adds **staggered
expectations** — sequential re-solves as information arrives — rating hybrid+staggered "the
most credible benchmark". AUSPAC is the only family member solving MCE as a stochastic BK
system. That solve is *stricter* (it certifies equilibrium uniqueness; keep it) but it cannot
express the exercises the family actually uses MCE for: **anticipated rate paths,
terminal-rate revisions, forward guidance, staggered information**. A PFMODE gives AUSPAC
those exercises on the same monolith, at near-zero risk to production, and closes the one
"family-unprecedented" gap a reviewer could press on.

## 1. Verified current-state facts the design rests on

All [stated], checked 2026-08-20 against `au_pac.mod` at sha1 `d80309af`:

- **The simulation command is already mode-flagged.** `@#if OPS == 0` → production
  `stoch_simul` (:4251–4253); `@#else` → the OPS Kalman/decomposition branch (:4254–4283),
  with a guard `@#error` for invalid flag combinations (:4247–4249). **OPS is the exact
  precedent for PFMODE**: a flag that switches only the post-`model;` command region, leaving
  the model block byte-identical across modes.
- **No native Dynare model-statement machinery.** Zero `var_model` / `var_expectation_model` /
  `pac_model` / `trend_component_model` statements — the monolith is plain equations plus
  `log_trend_var`/`log_deflator` declarations (79 attached endos). Nothing that is
  solver-specific by construction.
- **Leads exist only in 11 stationary jumpers** (REGIME=1: six `pac_expectation_pac_*` m=1
  recursions + five `pv_*`; REGIME=2: three). Every I(1) accumulator is lag-only. This is the
  decisive feasibility fact for terminal conditions (§3, D5).
- **The model is linear except one construct**: the CES aggregator `ln_QN_nm` (:2482,
  `log(α·exp(...))`). The `exp(-(g_y+pi_ss_au)/100)` terms (:3264, :3267) are exp-of-parameters
  — linear in variables. So PF paths should match order-1 IRFs up to CES curvature (gate G1).
- **The terminal-rate experiment has a native handle**: `ibar` (:2329,
  `ibar = λ·ibar(-1) + (1-λ)·i_ss + eps_ibar`) is the perceived policy anchor, the analogue of
  FR-BDF's expected terminal rate in the §6.4 "double shock".
- **The MCE recursions are exact objects, not approximations, in R1.** The m=1 recursions are
  FR-BDF eq (19)/(23) forms; a PF solve computes their discounted sums exactly. Hybrid R2 (three
  financial jumpers forward, PAC on frozen h-vectors) is precisely FR-BDF's hybrid definition
  (wp736 §6.2: financial PVs forward, rest VAR).

## 2. Design decisions (recommended; D2/D6 need principal ratification)

- **D1 — a `PFMODE` preprocessor flag, default 0, gating only the simulation-command region.**
  `PFMODE=1` replaces the `stoch_simul` at :4252 with `perfect_foresight_setup(periods=@{PF_T});
  perfect_foresight_solver;` (plus an empty deterministic `shocks;` block — paths are injected
  by the driver, D3). Guards, following the OPS precedent: `@#error` on `PFMODE==1 && OPS==1`;
  allow any REGIME (R1 is the family-MCE analogue, R2 the hybrid; R0 permitted as a
  deterministic-simulation sanity mode).
  **The model block is untouched → PFMODE=0 output byte-identical by construction** (verify
  anyway, gate G2).
- **D2 — one compile, many scenarios: a MATLAB driver layer, not per-scenario .mod edits.**
  Compile once with `DYN_FLAGS="-DREGIME=1 -DPFMODE=1"`, then drive scenarios by setting
  `oo_.exo_simul` rows (deterministic shock paths) and calling the Dynare PF solver functions
  in a loop. This is also *required* infrastructure for staggered mode (E4), which is a loop of
  re-solves with information-set updates — FR-BDF's own construction. ⚠ The function-level API
  (`perfect_foresight_setup`/`perfect_foresight_solver` as callable steps on `M_/options_/oo_`)
  must be verified in Dynare 7.0-arm64 in Phase 0; if driving below the .mod level proves
  fragile, fallback is macro-included scenario files — clunkier, same capability.
- **D3 — drivers live in a new `dynare/pf/`** (role-folder convention, 2026-07-27 restructure):
  `pf_run.m` (core: compile-if-needed, inject path, solve, save), `pf_scenarios/` (the E1–E5
  library), `pf_report.m` (paths → % deviations, offline BGP re-trend via the LT growth
  factors). CWD convention applies: **write `pf/...`-prefixed, load bare**.
- **D4 — horizon `PF_T = 400`** to match the IRF/reversion horizon, with the
  horizon-insensitivity gate G3 (300 vs 600) deciding whether it stands.
- **D5 — terminal conditions: terminal steady state, and this is safe here.** Only the 11
  jumper equations reference t+1, and every jumper is a stationary gap object that genuinely
  reverts; the I(1) accumulators never appear with a lead, so their (permanently shifted, after
  permanent shocks) terminal values are never constrained. This is the property that makes PF
  *work* on this model where a naive reading ("unit roots + terminal SS = forced reversion")
  would say it can't. G3 is the empirical check of exactly this argument.
- **D6 — scope of exercises is §5 and nothing more.** In particular this project does NOT
  reopen genuine-`dd` trending beliefs (§1.-64: refuted for the stochastic solve; PF would
  technically tolerate trending targets, but that is a *separate, principal-gated research
  question* — note it as unlocked, do not pursue here).

## 3. Phases

**Phase 0 — feasibility probe (half a day; kill-criteria live here).**
1. Add the PFMODE branch (guarded, sim-command region only).
2. Compile `-DREGIME=1 -DPFMODE=1`. **Unknown #1: the preprocessor accepting
   `perfect_foresight_*` alongside `log_trend_var`/`log_deflator` declarations.** Dynare
   detrends symbolically at preprocessing, so it *should* be solver-agnostic — but this
   specific combination has never been compiled in this repo and Dynare's native-PAC
   preprocessor bug (Path-B record, 2026-06-09) proves monolith-scale preprocessor behaviour
   cannot be assumed from prototypes. If it crashes: minimal-repro + upstream report, and the
   fallback is a PF twin without the LT declarations (they are representation-only; a
   stripped-decoration compile is mechanical) — degraded (reported paths need offline
   re-trending anyway via `pf_report.m`), not fatal.
3. Solve the unanticipated 100bp `eps_i` (E1). Measure: convergence, iterations, wall time
   (**unknown #2**: 438 endo × 400 periods ≈ 175k stacked unknowns; sparse Newton should be
   fine; measure, don't assume). Run gates G1/G3/G4.
4. Verdict + runtime note → decide Phase 1.

**Phase 1 — harden (one session).** Driver layer (D2/D3), G-gates as asserting scripts (not
prints — the §1.-2 lesson: a report is not proof the gate ran), the full §3 battery once (the
.mod was edited, however guarded), R0 recompile after any PFMODE compile (same artefact trap as
the REGIME=1 gate, CLAUDE.md ⚠), register entry.

**Phase 2 — the scenario library (§5, E2–E3).**

**Phase 3 — staggered mode (E4) + exhibits.** The loop: at each quarter t, re-solve PF from t
with the information set updated (shock path revealed progressively), splice realized period-t
outcomes, advance. Convergence gate G5. Exhibits mirror FR-BDF update Fig 6.4.6–6.4.7 and the
WP2965 §3 step-by-step regime comparison. RDP section is a separate, later decision.

## 4. Gates

| gate | statement | kind |
|---|---|---|
| **G1** | PF path for unanticipated 100bp `eps_i` (R1, PFMODE=1) matches the R1 `stoch_simul` IRF. Expected: near machine precision on all-linear variables; CES-curvature deviation only, shrinking ∝ shock size (verify with 1bp: relative gap → 0). A gap that does NOT shrink = a real defect (wrong shock timing convention, terminal artifact, solver failure). | correctness WALL |
| **G2** | `PFMODE=0` compile leaves `au_pac/model/json` byte-identical to current production. | correctness WALL |
| **G3** | Paths over Q1–200 invariant (tol ~1e-8 rel) to `PF_T` 300 vs 600. Kills terminal-condition artifacts; empirically validates D5. | correctness WALL |
| **G4** | Jumpers revert; I(1) levels bounded (temporary shocks) / park (permanent shocks — `eps_tot_perm`, `eps_pop_bar` twins of the stochastic pin behaviour, cf. §1.-47 anchor parking). | correctness WALL |
| **G5** | Staggered path → PF path as the information lag → 0 (all-at-once revelation reproduces E1/E2 exactly). | correctness WALL |
| G6 | E3 magnitudes vs family: FR-BDF's no-forward-guidance-puzzle shape (wp736 §6.3), WP2965's dampening signature. | comparator (WARNING only, per the 2026-08-18 ruling) |

**The G1 nuance worth writing down now:** `stoch_simul` IRFs are *unanticipated-at-impact by
construction*; a PF solve with the shock in period 1 is "revealed at simulation start" — the
same information structure. These coincide for a linear model. G1 is therefore also the test
that the PF shock-injection convention is right; get G1 green before trusting any anticipated
experiment, because E2/E3 have no stochastic twin to check against.

## 5. Scenario library (the point of the whole thing)

| id | exercise | family precedent | AUSPAC handle |
|---|---|---|---|
| **E1** | unanticipated 100bp policy shock | both papers' baseline | `eps_i` path; the G1 validation twin |
| **E2** | "double shock": current rate + expected terminal rate revision | FR-BDF update §6.4 (their headline 2022–25 exercise) | `eps_i` + `eps_ibar` paths |
| **E3** | forward guidance: announced future rate path / k-quarter peg | wp736 §6.3; the "no forward-guidance puzzle" claim both papers make | future-dated `eps_i` sequence. AUSPAC prediction [inferred]: no puzzle, same reason as the family — `alpha_c_r = 0` (no direct real-rate Euler leg), the §1.-64-documented load-bearing zero |
| **E4** | staggered/hybrid-staggered information | FR-BDF update §6.4.3 ("most credible benchmark") | Phase-3 loop; optionally fed real market-implied paths as they do |
| E5 (optional) | historical scenario under alternative expectations (COVID/inflation-surge style) | WP2965 §3 | needs the OPS smoother's shock extraction as input — a genuine OPS+PF composition question, defer |

## 6. Risks, unknowns, traps

- **R1 (unknown #1): preprocessor acceptance of PF + trend-vars.** Phase-0 item 2. Fallback
  documented there. This is the only genuine feasibility risk.
- **R2: CES Newton behaviour under large shocks.** E2/E3 paths are big (300bp terminal
  revisions in FR-BDF's exercise). If Newton stalls: Dynare homotopy options exist; also
  `linear_approximation` option for PF exists as a diagnostic bound. Measure in Phase 0 with
  ×10 shocks.
- **R3: runtime** (unknown #2). Measure before designing the staggered loop (E4 = T re-solves;
  if one solve is 5 min, staggered over 40 quarters is 3+ hours — background-run territory,
  fine; if 30 min, redesign toward shorter re-solve horizons).
- **R4: `options_.steadystate.nocheck` interaction** (:4243–4245 sets it for some
  REGIME/PVMODE combos) — PF must start from the *verified* zero SS; assert `oo_.steady_state`
  max|.| ≈ 0 in the driver rather than trusting nocheck silence.
- **R5 traps, inherited and standing:** `DYN_FLAGS` REPLACES the whole flag string — always
  pass REGIME and PFMODE together. A PFMODE compile overwrites `dynare/au_pac/` build artefacts
  → **recompile R0 before the appendix checks / ending the session** (the §1.-64 session hit
  and handled the identical trap for the R1 gate). Never `*/` in .mod comments (Check M/N).
  Scripts: write prefixed, load bare (CWD convention).
- **R6: scope discipline.** PF will happily solve things the stochastic gates would refuse
  (that is partly its value and wholly its danger — it certifies nothing about uniqueness).
  PFMODE results are **scenario exhibits, never gate evidence**: no pin, no battery item, no
  conformance verdict may cite a PF path where a stochastic object exists. Write this into
  `pf_run.m`'s header.

## 7. Deliverable and constraints (for the implementing session)

- Implementation lives in: the PFMODE branch (:4247–4283 region, guarded), `dynare/pf/`
  (drivers + gates + scenario library), gate evidence `.txt` beside the scripts, a register
  entry, memory update.
- **Full §3 battery once** after the .mod edit (guarded or not, that is the protocol), then R0
  recompile.
- Mark claims `[stated]`/`[inferred]`; every family-number comparison is a **comparator**
  (warning), every G1–G5 is a **wall**.
- Out of scope, explicitly: genuine-`dd` trending beliefs under PF (separate question, D6);
  the RDP section (later decision); E5 (OPS composition, defer); any change to the stochastic
  gate battery or the three regimes' standing.
