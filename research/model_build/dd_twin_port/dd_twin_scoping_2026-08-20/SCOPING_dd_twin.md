# SCOPING — the DD TWIN: native-ECB-stack parallel model (executes register §1.-68)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cf7116fb | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

**Status: SCOPING COMPLETE, Phase-0 probes RUN. Kill-criteria verdict: NOT TRIPPED — no
reproducible preprocessor/solver failure at any scale tested; proceed to the consumption
pilot.** `au_pac.mod`, the production gates, pins, and the RDP are untouched by this session.
All probe evidence is in `evidence/` beside this file; every probe was judged by its report
token, not its exit code (§1.-66 teardown-segfault discipline). Sources read first-hand this
session: the full Zimic repo (`gitlab.com/srecko/SemiStructDynareBasics`, commit `d0e3468`,
10 files), register §1.-64..68, `STEP1_NATIVE_PAC_CRASH_BISECTION_2026-06-20.md`,
`DYNARE_NATIVE_PAC_ROADMAP_2026-07-03.md`, `pf_mode_scoping_2026-08-20/SCOPING_pf_mode.md`,
and the shipped Dynare 7.0-arm64 sources (`matlab/+pac/`, `matlab/backward/`, `matlab/ols/`,
`cherrypick.m`, `aggregate.m`).

---

## 0. The prior this session corrects

The session prompt (and §1.-68) framed the Path-B closure as "a preprocessor bug at monolith
scale (2026-06-09)". That framing was **already superseded**:
`STEP1_NATIVE_PAC_CRASH_BISECTION_2026-06-20.md` proved the `std::optional` SIGABRT **stale —
not reproducible** on either 6.5 or 7.0 in any faithful isolated form or in the full monolith,
and identified the one genuine failure as a **clean, named, deliberate restriction**: *"a trend
component model may not have leaded or contemporaneous endogenous variables on the RHS"* (the
composite `dln_y_star` form). This session's probes extend that verdict from *preprocessing*
to the **full runtime workflow at scale** — estimation, mint, cherrypick, aggregate,
simulation — which the June bisection never exercised. [stated]

A second prior worth stating plainly: **AUSPAC already runs half the native stack.** The
Tier-2 h-vector regen files (`dynare/aux/aux_consumption.mod` and its five siblings) are
native `var_model` + `pac_model` + `pac.initialize` + `pac.update.expectation` programs, and
the frozen `h_pac_*` literals in `au_pac.mod` are their output. The migration is therefore
not "adopt an unknown toolchain"; it is "move the mint from offline to structural, add the
`trend_component_model`/`dd` layer, and adopt the per-block estimation + `aggregate()`
workflow". [stated]

## 1. Probe 1 — Path-B re-probe at growing scale: ALL PASS, NO KILL

### 1a. The Zimic toy end-to-end on Dynare 7.0-arm64 / MATLAB R2026a — PASS

The canonical workflow runs **verbatim** except for exactly two documented adaptations
(evidence: `probe1a_estimation_leg.log`, `probe1a_forecast_leg.log`, `run_probe1a.m`):

1. **Environment, not API**: Windows path separators (`data\model_data.mat`,
   `[cd,'\simulation\estimation']`) → `/`.
2. **Real 5.5→7.0 API drift, the only one found**: the cherrypicked PAC-expectation equation
   is now tagged (and its LHS variable named) `pac_expectation_pac_<model_name>`; the toy's
   `equation.evaluate(dbase, {'U2_CONSUMPTION_PAC_PE'})` must become
   `equation.evaluate(dbase, {'pac_expectation_pac_consumption'})`.
   (Standalone scripts also need `dynare_config;` after `addpath` before `dseries` is visible.)

Everything else ran as shipped: `dyn_ols` (target OLS), `sur` (trend-component pair),
`pac.initialize`, `pac.update.expectation`, `pac.estimate.nls` (annealing),
`pac.print`, `cherrypick`, `aggregate`, `equation.evaluate`, `checkdatabaseforinversion`,
`calibrateresiduals`, `simul_backward_model` with `solve_algo=14` — all three worked examples
(in-sample forecast, out-of-sample forecast, permanent-shock IRFs). [stated]

### 1b. Two-PAC-block variant — PASS

Built a second PAC block (investment: `U2_OITR` target on `log(U2_YER)`, own
`trend_component_model` **re-declaring the shared common trend** `U2_H_Q_YER400`), estimated
in its own .mod/.m pair, cherrypicked to a separate folder, and `aggregate()`d with the
consumption block + identities (evidence: `investment.mod`, `investment.m`, `run_probe1b.m`,
`probe1b_blocks.log`, `probe1b_joint.log`). Machinery facts established:

- Two `pac_model`s in separate estimation units coexist; h-parameters bake with distinct
  prefixes (`h_pac_consumption_*`, `h_pac_investment_*`).
- `aggregate()` **dedups** the shared exogenous trend across input folders and **resolves
  endo-over-exo conflicts** (each block declares the other blocks' variables exogenous; the
  joint model promotes them correctly — `U2_YER` exo in the investment block, endo in the
  joint model via the identity).
- Joint inverted-residual backward simulation is sane: y-o-y ranges C [−1.18, 1.32],
  I [−2.06, 2.91], Y [−0.48, 1.84] %. [stated]
- Trap for build sessions: `ygrowth`/`qgrowth` must be applied to the full series and windowed
  *after* — windowing first strips the lags and yields NaN (cost this probe one false FAIL).

### 1c. AUSPAC-scale variant — PASS (the monolith-scale suspect is dead)

Generated a single .mod at AUSPAC-like declaration counts: **671 parameters / 339 endo /
339 exo, SIX `trend_component_model`s + SIX `pac_model`s** in dd form with
`transform_unary_ops`, 320 cross-loaded filler gap states (generator:
`gen_scale_mod.py`; model: `scale_generated.mod`). Standalone preprocessor: **exit 0 in
0.13 s**. Full MATLAB compile + all six `pac.initialize`+`pac.update.expectation` mints:
**1.0 s wall**, all six h-vectors and growth-neutrality corrections finite
(`probe1c.log`). [stated]

### Probe-1 verdict

**NO KILL.** No preprocessor or solver failure reproduces at toy, two-block, or AUSPAC
declaration scale on 7.0-arm64, through the full runtime workflow. The one real wall remains
the *named architectural restriction* (no contemporaneous endogenous on a
`trend_component_model` target RHS) — and the twin's design routes around it **by
construction**: per-block O-targets with their own trends, never the composite `ln_QN`
(exactly the June workflow plan's faithful-targets note). Nothing to report upstream; no
principal checkpoint tripped.

## 2. Probe 2 — h-vector cross-validation: two encodings closed (§1.-67 pattern)

Three legs, all in the scratchpad (no repo mutation); evidence `run_probe2.m`,
`au_consumption_dd_est.mod`, `probe2.log`, `probe2_leg{A,B,C}*.txt`.

**Leg A — the ll mint reproduces the frozen literals EXACTLY.** Re-ran a copy of
`aux_consumption.mod` (the production 23-equation gap-space `var_model` companion) on 7.0:
all **24 `h_pac_c_*` coefficients equal the frozen `au_pac.mod` literals to 0.0e+00** —
bit-identical. The native machinery at this Dynare vintage IS the machinery that minted
production's frozen vectors; there is no machinery seam to reconcile. [stated]

**Leg B — the dd mint (trending target).** Re-ran a copy of `aux_consumption_dd.mod`
(2-state cointegrated `{c_star, c_bel}` `trend_component_model` companion):
GN correction **0.0719** (finite), h-vector = **0.9181 on `c_star(-1)`** and exactly zero on
everything else, including the belief-EC state. (The 2026-06-20 record quotes 0.0608/0.929 —
that is companion-parameter vintage drift since the June sync, not machinery drift;
both sane. [inferred from the param-sync history])

**Leg C — the same dd form ESTIMATED on the manual panel (the new machinery test).** Built
`AU_COR` (= `au_consumption_cvm`, ABS HH FCE cvm — the same series class production's `b0_c`
was estimated on), target driver real labour income `au_coe/au_cpi` (elasticity **imposed**
at 1 per coefficient policy; constant estimated), trend observable = trailing 40q mean of
dlog GDP (probe-only construction, disclosed), 133 obs 1993Q1–2026Q1 through a direct
`readtable`→`dseries` bridge. Results:

| object | native dd estimate | production analogue | reading |
|---|---|---|---|
| target-trend ECM (SUR) | −0.912 (t=−7.4) | — | target reverts to trend growth fast |
| PAC EC speed (NLS) | **0.1313** (t=1.91) | `b0_c` = 0.2006 | same order; **different object** (trending O-target vs stationary `c_hat` gap) — not a defect, the reconciliation item |
| PAC AR leg (NLS) | −0.086 (t=−0.99) | `b1_c` = 0.0100 | both ≈0 |
| h trend loading | **0.9316** | leg B mint 0.9181 | two independent encodings (calibrated mint vs estimated block) agree to ~1.5% — the §1.-67-style closure |
| GN correction | 0.1407 | `kappa_c_gn` = 0.0608-class | same construct, estimated vs minted vintage |

**The reconciliation (the probe's deliverable).** Differences that are the dd extension
*doing its job*: the expectation mass moves onto the trend state (~0.92–0.93, twice,
independently); the GN correction is finite and native (vs the ll form's hand-patched
`kappa_c_gn`); the belief-EC state correctly gets zero forward weight. Differences that
**would be red flags and did not occur**: non-finite GN, wrong-signed trend loading, discount
drift, h-mass on non-driver states. The difference that is **structural and is the design
question**: the frozen ll vector carries the gap-transmission content — `i_gap(-1)` −0.00202,
`yh_ratio_hat(-1)` +0.1130, `tau_PAYG_gap(-1)` −0.0372, `yhat_nm(-1)` +0.0163 — and the dd
vector is **gap-blind by family design** (ECB-BASE's expectation is over the trend; cyclical
transmission enters the host). Dropping that content silently would mute consumption's
forward monetary channel (measured 2026-06-21: hybrid peak −0.4368% → ~−0.42% or shallower)
and fail IRF parity. Where it must go in the twin is §5. [stated]

## 3. Twin architecture

- **Folder: `dd_twin/` at repo root** (recommended over `dynare/dd/`). The §1.-68 boundary is
  then *physical*: nothing under `dynare/` changes, the production battery can never read twin
  artefacts, and a twin compile can never overwrite `dynare/au_pac/` build products (the
  REGIME=1-gate artefact trap class). The twin gets its own CWD convention: everything runs
  from `dd_twin/` root, per the Zimic layout. Needs its own `.gitignore` stanza (track
  `*.mod/*.m/*.inc` + evidence; ignore per-block `+<block>/`, `<block>/` build dirs) — write it
  with the pilot, and note `research/**` is already tracked by default (`!research/**`) so the
  evidence trail needs no `git add -f`.
- **Layout** (per the canonical workflow):
  ```
  dd_twin/
    data/                    build_dbase.m — the dseries bridge (shared infra, see below)
    blocks/                  <block>.mod + <block>.m estimation pairs (Zimic consumption.m idiom)
    simulation/
      estimation/<block>/    cherrypicked .inc per block (generated, tracked — they carry the estimates)
      identities/            hand-written identities .inc (endogenous/exogenous/model)
    model/                   aggregate()d joint .mod + its build script (generated, tracked)
    parity/                  parity exercises + evidence vs the certified ll answers
    gates/                   twin gate scripts (§6 list)
  ```
- **Data layer — scope once, use twice** (with the inversion-forecasting memo): one builder,
  `dd_twin/data/build_dbase.m`, read-only over the existing panel chain
  (`data/manual_data_quarterly.csv` + the built `dynare/estimation_data.mat` objects),
  emitting a saved dseries database. Probe 2 leg C is its proof of concept (133 obs to
  2026Q1). The estimation data path itself is not disturbed (the dyn_ols/dseries migration of
  the ll estimators was assessed 2026-08-20 and rejected as churn — that verdict stands for
  production; the twin reads *through* the bridge).
- **Naming — hybrid, adjudicate at the pilot review.** Recommendation: adopt the ECB
  *workflow grammar* unconditionally (per-block files, `O`-minted targets via `rename=` tags,
  `res_*` residuals, `.inc` identities — a Zimic-literate reader navigates the twin by shape),
  and keep AUSPAC's *economic names* for AU-specific states (belief states, industry gaps).
  Full AWM-style keys (`AU_HH_COR`) are the maximal-shareability option; note the O-target
  rename was CLOSED NEG **for the ll model** because it flattened 7 EC-target conventions —
  in the twin every PAC target is a genuine trending O-object, so the semantic-flattening
  objection dissolves *for the PAC blocks only*; non-PAC EC targets keep their conventions.
  This is a named decision for the principal at the consumption-pilot review; not blocking.

## 4. Block migration order (each with its parity exercise)

| # | block | why this position | parity exercise vs certified ll |
|---|---|---|---|
| 0 | **consumption pilot** | Probe 2 extends; carries the belief-layer feasibility probe (§5) | monetary-IRF consumption leg, E2 consumption ranking, GN identity |
| 1 | **mining** | ALREADY `dl` (the one ECB-MC-form block in production) — nearest to native | permanent-ToT parking (the §1.-67 exhibit path exists) |
| 2 | remaining PACs: `ih`, `ib_nm`, `ib_m`, `n_nm`, `pQ_nm` | mechanical repetition of the pilot pattern | per-block standard-shock battery responses |
| 3 | trade | the paused Phase-5 blocker (trending `ln_wdr` → I(2)) has a native answer: `trend_component_model` on the wdr trend | trade legs of the standard battery |
| 4 | financial/FX | R2-analogue jumpers move to PF; `fx_ok` sign leg ports as-is | monetary IRF `s_gap<0`, 10y +20..40bp comparator |
| 5 | fiscal | small, calibrated | E2 fiscal legs |
| 6 | **belief layer LAST** | the known hard part; §5 checkpoint gates it | full monetary IRF per regime-analogue + E2/E3 + §11.1 ruled property |

## 5. The belief layer (the scoping question with the most design content) — CHECKPOINT

Production: per-block **insulated gap-space belief VAR** (the 23-eq `esat_consumption`
class), frozen h literals in the monolith, Tier-3 Leg A guarding the splice. The native stack
offers three constructs; the design choice is which carries the gap-transmission content
probe 2 showed the dd form drops:

- **Design I — family-literal (gap-blind expectation + host-side gap regressors).**
  `trend_component_model` target, cyclical transmission only via host regressors (`b2_c`-class
  legs). This is what ECB-BASE actually is. **Measured cost (2026-06-21 bracketing): mutes the
  forward monetary channel** — it would move the certified IRFs and fail parity as scoped.
  Only viable if the parity doctrine is renegotiated. NOT recommended.
- **Design II — composite target (`pac_target_info`): RECOMMENDED.** Target declared as
  `kind dd` trend component + `kind ll` gap components over a **`var_model`** companion
  carrying both (the roadmap Item-2 constraints, re-verified against the 7.0 sources: composite
  targets require a `var_model` — not a `trend_component_model` — auxiliary, and every
  component must be a companion member). Keeps the gap-loaded expectation (parity-consistent)
  AND mints native GN treatment per component. The insulation property survives **by
  construction** — a `var_model` auxiliary is a separate declared block, not the realized live
  laws, which is exactly what "insulated" means today. Open issues to resolve at the pilot:
  (i) `pac_target_info` has never been compiled in this repo — the pilot carries it as its own
  feasibility probe (same kill-criteria discipline as Phase 0); (ii) the `c_hat` legs that are
  NOT companion members (the documented wealth/income seam) either join the companion or stay
  outside the declared target — partial adoption is legitimate; (iii) how the I(1) trend state
  enters a `var_model` companion (differenced state vs cointegrated pair) — the old R0
  failure (belief companion blowing up on trending states) lives exactly here, and the
  `{c_star, c_bel}` cointegrated-pair idiom from the dd mint is the candidate answer.
- **Design III — hand-rolled carryover** (freeze twin h-vectors offline exactly as today).
  Always available as fallback; zero design risk, zero shareability gain for the layer, keeps
  the frozen-literal drift class Tier-3 exists to police.

**Per the session prompt this is a standing principal checkpoint: no belief-layer build
until the design (II recommended, I and III as fallbacks) is ratified.** The consumption
pilot's `pac_target_info` probe is designed to inform exactly that decision.

## 6. Parity doctrine (the cutover wall, G1-pattern)

**Exercise set the twin must reproduce against the CERTIFIED ll model** (minimum):

1. The standard-shock battery (`research/comparators/standard_shocks_2026-08-19` set).
2. The monetary 100bp IRF per regime-analogue: twin-R0 (backward) vs ll-R0 `stoch_simul`
   IRF; twin-PF vs ll-R1/R2 — anchored through the §1.-66 G1 chain (ll R1 stoch ≈ ll PF,
   measured 1.55e-3 rel @100bp, so the twin needs no stochastic MCE solve to be compared).
3. E2 double shock + E3 forward guidance (the §1.-67 PF exhibits), including the regime
   ranking flips and the no-FG-puzzle shape.
4. The §11.1 ruled property (components fall + 10y rises on tightening).
5. GN identity (a `check_gn_residuals` analogue), PF zero-path, jumper reversion + I(1)
   parking (the §1.-66 gate constructions port directly).

**Provisional tolerance walls** (from the §1.-66 G1 measurements — curvature-sized, not
zero; principal ratifies at cutover): twin-R0 vs ll-R0 **1e-2 relative on peak responses,
sign and peak-quarter exact** (both are backward VAR solves; differences are pure form
change); twin-PF vs ll forward regimes **5e-2 relative on peaks** (adds m>1 native-MCE lag
corrections and dd-form GN differences to the 1.55e-3 curvature floor), adjudicated per-block
with every miss disclosed. These are correctness WALLS in the twin's gates; the empirical
comparator bands (RBA CPI band, AU 10y event-study band, family magnitudes) stay WARNINGS
per the 2026-08-18 ruling.

**The twin's post-cutover gate list (written now so the certificate loss is a documented
trade, not an erosion):** the frozen parity record (evidence, not re-run); backward-R0
stability (max|eig| ≤ 1 + reversion — replaces BK for R0, which needs none); PF gates
(zero-path exact, T400-vs-T600 horizon walls, jumper reversion, permanent-shock parking);
`fx_ok` sign leg in all regime-analogues; SANE magnitude + nominal walls; GN identity;
unit-class bridge visibility; the consumer-side python checks re-pointed at the twin's model
object (appendix bijections, zero-loaded ratchet, target-convention ratchet). **Retired with
the migration**: Tier-3 Leg A and the frozen-literal drift class — `pac.update.expectation`
runs at build time, so the splice it guards no longer exists; Check N's satellite-fidelity
question collapses into "the companion is declared in the model" for every block that adopts
Design II. **Lost and accepted (§1.-68)**: the R1/R2 BK uniqueness certificate; PF certifies
existence only, anchored by the parity record to the last certified ll vintage.

## 7. Estimation plan (which of the 16 estimators' jobs move)

- **The six PAC hosts → `pac.estimate.nls`** (proven on AU data, probe 2 leg C; the manual
  calls NLS "much preferable", the roadmap's Item-1 direction). Fix the RNG seed in every
  estimation script — annealing is stochastic and the twin's estimates must be reproducible.
- **PAC target equations → `dyn_ols`** with the elasticities IMPOSED and constants estimated
  (leg C pattern — this is the coefficient policy expressed natively: impose targets,
  estimate speeds, disclose calibrations).
- **Trend/ECM companion pairs → `sur`** (proven, legs 1a/1b/2C).
- **The belief companions (ESAT-BVAR Bayesian refits) STAY CUSTOM.** `dyn_ols`/`sur` are
  classical; Dynare's own manual (§4.27.4) says joint Bayesian PAC estimation is not
  feasible. The two-step remains: ESAT-BVAR (existing MATLAB layer) estimates the companion,
  the `var_model` declaration carries the values, `pac.update.expectation` mints at build.
  Same division of labour as today, minus the frozen-literal transplant.
- **Non-PAC structural equations**: move to `dyn_ols` where they are plain OLS forms; keep the
  existing estimator scripts where they encode AUSPAC-specific priors/instruments. Decide
  per-estimator at each block's migration, recorded in the twin's trail.
- **"Same estimates" across the form change means:** numerical identity ONLY for
  form-invariant objects (target elasticities, companion persistences, discount);
  host speeds change *object* (EC speed on a trending O-target vs on the stationary `c_hat`
  gap — leg C measured 0.1313 vs 0.2006, same order, different thing, disclosed). Parity is
  adjudicated at the IRF/property level (§6), never by forcing coefficient equality —
  the never-impose-against-a-significant-estimate rule applies to the twin's own estimates.

## 8. Register, docs, and traps

- The twin's evidence trail lives under the main register (twin entries flagged `[dd-twin]`);
  this folder is entry §1.-69's evidence. RDP implications (a twin/migration section, the
  eventual cutover rewrite) are NOTED, not executed — later decision, per the prompt.
- **Traps for the build sessions**, measured this session: judge every PF/native run by report
  token, never exit code; `dynare_config` before standalone `dseries`; `ygrowth`-then-window;
  the 7.0 PAC-expectation tag rename (1a); `aggregate()` needs the per-block folders to exist
  (cherrypick creates them); `dynare('<joint>')` inside a driver can clear workspace
  variables — reload the database after it (the diag script pattern); MATLAB is not on PATH
  (`/Applications/MATLAB_R2026a.app/bin/matlab -batch`, generous timeouts, background+poll).

## 9. Checkpoints for the principal (standing, from the session prompt)

1. **Phase-0 kill verdict: NOT TRIPPED** — no decision forced; consumption pilot may proceed.
2. **Belief-layer design** (§5): Design II recommended; ratify before the belief-layer build.
   The pilot's `pac_target_info` probe informs it.
3. **Naming hybrid** (§3): ratify at the consumption-pilot review.
4. **Parity tolerance walls** (§6): provisional values stand until ratified at cutover.
5. Anything touching the production model remains out of bounds without explicit direction.
