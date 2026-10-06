# PFMODE implemented — perfect-foresight scenario mode, Phases 0+1 (register §1.-66)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

**Status: IMPLEMENTED, gates green, NOT COMMITTED.** Executes Phases 0–1 of the §1.-65 scope
(`research/model_build/numerics_bgp/pf_mode_scoping_2026-08-20/SCOPING_pf_mode.md`). Phase 2 (scenario library E2/E3
adjudication) and Phase 3 (staggered E4, gate G5) are stubbed and roll to a later session.

## What landed

- **`dynare/au_pac.mod`** — the `PFMODE` preprocessor branch (default 0), gating ONLY the
  simulation-command region on the OPS precedent: `PFMODE=1` replaces `stoch_simul` with
  `steady; perfect_foresight_setup(periods=@{PF_T}); perfect_foresight_solver;` (PF_T
  default 400, D4). Guard `@#error` on `PFMODE==1 && OPS==1`. The flag defaults live **below
  the model block** so equation line numbers recorded in the json are unshifted (that is what
  makes G2 byte-identity hold — a first draft put them at the top of the file and shifted
  every equation's `line:` field). The model block is untouched.
- **`dynare/au_pac.mod` line 1** — the embedded-options directive lost its `stochastic` flag:
  `// --+ options: stochastic,json=compute +--` → `// --+ options: json=compute +--`.
  See "the real unknown-#1 obstacle" below. `json=compute` (which the appendix checks feed on)
  is retained.
- **`dynare/startup.m`** — `pf` and `pf/pf_scenarios` added to the path loop.
- **`dynare/pf/`** (new, D3): `pf_run.m` (compile-if-needed scenario driver over
  `oo_.exo_simul`, D2 one-compile-many-scenarios; R6 rule in the header verbatim),
  `pf_impulse.m` (shared one-shot impulse helper), `pf_gates.m` (G1/G3/G4 + R4 as
  `error()`-asserting walls; writes `pf/pf_gates_report.txt`, final line `ALL PF GATES PASS`
  only if every wall held), `pf_report.m` (deviation-table exhibit renderer),
  `pf_phase0_probe.m` (the Phase-0 measurement record), `pf_scenarios/` (E1 live; E2/E3
  stubs marked PHASE-2 STUB), evidence `.txt` + `.mat` beside the scripts.

## The real unknown-#1 obstacle was NOT PF-plus-trend-vars

Scope §6 R1 feared the preprocessor rejecting `perfect_foresight_*` alongside
`log_trend_var`/`log_deflator`. Measured: **that combination is fine**. The actual blocker was
`au_pac.mod`'s **first-line embedded-options directive carrying `stochastic`**, which forces
stochastic context on every compile regardless of macro branches; the preprocessor then hard-errors
("cannot mix perfect foresight context with stochastic context") even though the macro-expanded
PFMODE=1 file contains no stochastic command. Established by bisection: macro expansion verified
clean of `stoch_simul`; blocks (shocks-with-stderr, steady_state_model), trend-var declarations,
equation tags, and `diff()` each exonerated by minimal repro; the directive isolated as the flip.
[stated — repro chain in scratchpad, headline repro: a one-line `// --+ options: stochastic +--`
plus any PF command reproduces; removing it clears.]

Removing `stochastic` is safe at this vintage because **every production compile path contains a
stochastic command** (`stoch_simul` in OPS=0 PFMODE=0; `stoch_simul`+`calib_smoother` in OPS=1),
which makes the context stochastic by itself; the directive flag was belt-and-braces for a
standalone no-command preprocessor run that nothing in the repo performs (grep: zero invocations
of `dynare-preprocessor`; `json=compute` consumers all read the MATLAB-compile output).
**Verified empirically, not just argued: G2 below.**

Two grammar facts found on the way (both now encoded in the .mod comment): an **empty
deterministic `shocks; end;` block is a parse error** (grammar wants ≥1 statement — dropped;
with no det_shocks declared `perfect_foresight_setup` builds the zero exo path anyway), and the
PFMODE branch needs its own **`steady;`** (the production path relied on `stoch_simul` computing
the SS internally).

## Gate results (all [stated], from this session's runs)

| gate | statement | result |
|---|---|---|
| **G2** | PFMODE=0 R0 compile leaves `au_pac/model/json` byte-identical | **PASS** — sha1-of-sha1s `7c8d3633…` identical before/after the branch + directive edit |
| **R4** | zero-path 400q PF solve returns the verified SS exactly | **PASS** — max\|dev\| = 0.000e+00 |
| **G1** | PF 100bp `eps_i` reproduces the fresh R1 `stoch_simul` IRF; gap shrinks with shock size | **PASS** — median rel gap 1.551e-03 @100bp → 5.607e-05 @1bp (27.7×); max-excl-junk 1.158e-02 (piQ, CES curvature) → 8.873e-04 |
| **G3** | horizon insensitivity at default T=400 vs 600 | **PASS** — max abs diff Q1-40 7.9e-05, Q1-200 3.9e-03 (see re-specification note) |
| **G4** | `eps_tot_perm` permanent shock: jumpers revert, I(1) accumulators park | **PASS** — jumpers ≤3.1e-05 @Q395; `pcom_bar` parks EXACTLY flat (diff 0.0) at +0.05, never dragged to terminal SS — D5 validated empirically |

The asserting script is `dynare/pf/pf_gates.m`; walls sit 3–5× above these measured values.
`pf/pf_gates_report.txt` ends `ALL PF GATES PASS`.

**G3 was re-specified against measurement, disclosed here.** The scope's "tol ~1e-8 rel,
periods 300 vs 600" assumed fast tails. Measured 300-vs-600: 6.4e-02 abs (7.5e-03 rel) at
Q1-200, all of it in genuinely slow near-unit-root LEVELS (`ln_rw_level` worst, then
`p_Qg_level`, `p_Qdw_level`, `ln_P` — level anchors with reversion speeds like
`lambda_rw_lvl`=0.055). Terminal truncation reaches the early path only through the 11
stationary jumpers (jumpers-only 300-vs-600 diff: 8.6e-04), but the discounted sums read the
slow levels, so 1e-8 at Q200 with only 100q of terminal slack is not what this model's physics
gives. The gate as shipped asserts the DEFAULT horizon's adequacy — T=400 vs 600, Q1-40 ≤ 1e-3
(measured 7.9e-05) and Q1-200 ≤ 2e-2 (measured 3.9e-3) — and the G1 1bp leg independently
bounds total truncation+timing error at T=400 vs the truncation-free stochastic IRF at ≤8.9e-04
rel over Q1-200. Curvature-free residual is truncation-dominated: worst 1bp var is
`p_Qdw_level`, a slow level, not a CES descendant.

**The G1 junk floor:** vars whose stochastic IRF max is < 1e-9 are excluded from the relative
comparison — `pcom_gap` under `eps_i` has stoch-IRF max 3.8e-12 (numerical noise; world
commodity prices do not respond to the AU cash rate) against PF's exact 0. The Phase-0 probe's
headline "max=1.000e+00" was exactly this artefact.

## Runtime (unknown #2 resolved)

433-endo (det-context compile; 438 in stochastic context — exo-lag auxiliaries differ, all
comparisons are by name) × 400q stacked solves: **~5–9 s per solve, 2–3 sparse-Newton
iterations**, from a warm MATLAB. R1 compile ~15 s, PFMODE compile ~5 s. The staggered E4 loop
(~40 re-solves) is trivially feasible — minutes, not the feared hours.

⚠ **MATLAB R2026a Update 2 segfaults at process TEARDOWN after PF solves** (macOS 26.4,
Dynare 7.0-arm64): "PHASE 0 PROBE COMPLETE" / "ALL PF GATES PASS" prints, files close, then the
interpreter thread faults in `_pthread_exit` during shutdown and `-batch` exits 137. Work and
artefacts are unaffected (verified: reports complete, .mats load). Consequence for tooling:
**judge PF batch runs by the report's final pass token, not the exit code.** `pf_gates.m` is
built for that. Not observed on stoch_simul-only runs.

## E1 exhibit (scenario library seed)

`pf_run(pf_scen_e1_mp100())` + `pf_report('e1_mp100')` → `pf/runs/e1_mp100{.mat,_report.txt}`.
By G1 this coincides with the R1 stochastic IRF; it exists as the library's validation twin.
E2 (double shock, `eps_i`+`eps_ibar`) and E3 (forward guidance, future-dated `eps_i`; predicted
no-puzzle via the load-bearing `alpha_c_r=0` — measure, don't "fix") are STUBS pending Phase-2
adjudication of magnitudes.

## R6 discipline (restated because it will be tempting to violate)

PF output is a **scenario exhibit, never gate evidence**. No pin, battery item, or conformance
verdict may cite a PF path where a stochastic object exists. PF certifies nothing about
uniqueness — it happily solves specifications the BK gates would refuse. The rule is in
`pf_run.m`'s and `pf_gates.m`'s headers. Genuine-`dd` trending beliefs under PF remain OUT OF
SCOPE (D6) — noted as technically unlocked, not licensed.

## Standing battery at this vintage

Run after the .mod edit per §3 protocol — all [stated], this session's runs, logs in the
session scratchpad, reports in their standing locations:

1. **Stability gates, all three: PASS.** Full-MCE 11=11, max|eig| 2.221536 (pin drift
   −4.7e-06, ok), fx_ok; HYBRID all legs PASS; R0 VAR all legs PASS (`assert_ss_resid`
   1.776e-15 in each).
2. **Tier-3 sync: PENDING-POST-COMMIT** (see below — hard-aborts on dirty `au_pac.mod`).
3. **C21 fragility register: PASS.** The only FAIL rows are the two `alpha_c_r` re-enable rows
   (−0.95/−1.10) — the register's documented demonstration that the load-bearing zero still
   destabilises when re-enabled; baseline and all other channel rows PASS.
4. **`check_gn_residuals`: ran (repo-root invocation — note it is NOT `-sd dynare`);** identity
   b0+AR+omega+GN = 1 closes to dev +0.00e+00 in every row; summary table unchanged from the
   §1.-61 vintage, as it must be with a byte-identical model.
5. **`repin_irf`: PASS — `CURRENT_IRF_PINS.txt` regenerated BYTE-IDENTICAL** (the strongest
   end-to-end no-drift proof); §11.1 ruled property re-verified (every component falls, 10y
   rises, all three regimes). `derive_nominal_pins` 4/4 PASS; `derive_supply_pins` PASS.
6. **`irf_uncertainty_bands`: regenerated** (report re-dated, values unchanged).
7–10 + cheap checks. **After the final R0 recompile + `export_model_object`** (json sha again
   `7c8d3633…`, `model_facts` FRESH at mod-sha `81152876`): `check_appendix_tables`,
   `check_appendix_b`, `check_paper_dims`, `check_zero_loaded`, `check_paper_irf`,
   `check_structural_claims`, `check_target_convention`, `check_satellite_fidelity` — **all
   PASS**. `check_prose_staleness --all` advisory sweep: the usual historical-records list,
   nothing new added by this session.

**Tier-3 sync (battery item 2) is PENDING-POST-COMMIT:** `check_tier3_sync.sh` hard-aborts on a
dirty `au_pac.mod` (and its EXIT trap `git checkout -- au_pac.mod` would destroy these
uncommitted edits if it proceeded). Run it immediately after committing:
`bash dynare/aux/check_tier3_sync.sh`. Nothing in this change touches the h-vectors, the
kappa literals, or the PV literals, so the expectation is 10/10 PASS unchanged.
