# CLAUDE.md — AUSPAC

AUSPAC is an Australian replication of the Banque de France **FR-BDF** / ECB-MC family of
semi-structural **polynomial adjustment cost (PAC)** macro models, multi-industry, with a
belief/expectations layer. It is written in **MATLAB + Dynare**. There is no R in this
repository.

## ONE MODEL: the dd-form model in `auspac/`

**AUSPAC has one model: the dd-form model in `auspac/`.** It is the model of record since the cutover of 2026-09-26 (register
§1.-614/-615), declared production-ready in `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`
(Amendments 1–5). It was called the "dd-twin" while it was built as a twin of the older model, in `dd_twin/`; it was renamed to
`auspac/` on 2026-10-07 (register §1.-735). Records written before then say `dd_twin/…`, `twin_baseline.m` and so on: read those as
`auspac/…`, `auspac_baseline.m` (every `twin` in a model file or identifier became `auspac`). Research record names keep `dd_twin`.

**The earlier ll-form model is ARCHIVED in `archive/`** (it was `dynare/` until 2026-10-01, register §1.-714). `archive/au_pac.mod` is
**not a second model**: it is the **frozen feature reference** the dd model was ported from (§1.-695). Nothing develops it, its battery
is not run, and Check FZ blocks any change to it without an UNFREEZE ruling. Production does not run code from `archive/`:
- the dd model reads the reference's two record files from **frozen copies in `auspac/ported/`** (`model_object.json`, the ported
  parameter values its blocks read; `CURRENT_IRF_PINS.txt`, the certified IRFs its comparator columns read). Check FZ holds each copy
  byte-identical to its original in `archive/aux/` and `archive/pins/`;
- the tools production uses every day live in `auspac/aux/`: `model_facts.py`, Check G `check_prose_staleness.py`, Check I
  `check_paper_dims.py`, Check P `check_paper_irf.py`, Check F `check_paper_pins.py`, Check FZ `check_frozen_reference.py`;
- a few guards and probes READ the reference's text for comparison (`archive/au_pac.mod`, the `archive/aux/aux_*.mod` satellites), read-only.
The paper's §4–§10 still describe the reference. Its material is collected in the last section of this file, "The archived feature
reference". Older register entries and research records say `dynare/…`: read those paths as `archive/…` (history is not rewritten).
Dead dd experiments are in `archive/auspac_experiments/`; battery markers (`<TAG>.done`, `.blockcheck`) are in `auspac/ledger/`.

> - **Model state:** `python3 auspac/aux/model_facts.py <name>` answers from the dd model (`--prod` for the frozen reference).
> - **Testing a change, the default order (2026-11-05):** design iterations go through **Tier D first**, `DEV_SET="p=v,..."` or
>   `DEV_PATCH=x.py` `zsh auspac/run_dev.sh <label>` (~2.5 min: R0 class panel + R0 LR against the live record, no clone/pilot/recalibration; add `DEV_MCE=1` for R0 + MCE, ~4 min;
>   `auspac/BATTERY_TIERS.md`, `research/model_build/programmes/dev_loop_2026-11-05/DESIGN.md`). Only a candidate that Tier D supports goes to the
>   screen (`run_screen.sh` in a clone, ~30 min, the pilot and PF walls; a ONE-ROW batch skips it, R417) and then the landing battery, once per batch. Tier D never re-estimates and has no HY
>   or PF walls: those, and re-estimated coefficients, are seen at the screen. Run its null control after every landing.
> - **Battery for a change:** `zsh auspac/run_mini.sh <TAG>` per row (R97), `zsh auspac/run_step_fast.sh <TAG>` per phase or
>   landing, plus `zsh auspac/aux/run_guard_sweep.sh`. Judge a pilot by its log (`PILOT: ABORTED`), never by the tracked gate report.
> - **Forecasting:** `auspac/FORECASTING_MODE.md` (R0, add-factored); **quarterly vintage update:** `auspac/QUARTERLY_UPDATE_PROCEDURE.md`.
> - **Scenarios:** `zsh auspac/scenario/run_scenario.sh <spec.json>` in all three regimes (`"regime"` R0 / MCE / HY). The forward two
>   condition announced, fully credible paths and publish deviations from their own no-shock path only, no levels (R9-P; §1.-697).
> - **Optimal control:** the same shell with a spec carrying `"tool": "optcontrol"` (`auspac/scenario/optcontrol_run.m`, §1.-712): the
>   frozen reference's `forecast_optcontrol.m` loss, ELB/u-floor QP and mandate panel on measured multipliers, in all three regimes
>   (forward = commitment, deviations only), around the forecast or a scenario (`"scenario"` legs, §1.-713). Examples
>   `auspac/scenario/specs/PHASE_OC_EXAMPLE_*.json`; Check SCN S6. The `EXAMPLE_*` specs (list the folder; three R0, four MCE and one HY on 2026-10-27) are the bands-free LANDING set (about 15–20 min); the `PHASE_*` specs (band twins, optimal control) are regenerated at a phase close (DB0.5, `auspac/BATTERY_TIERS.md` §4).

> **Correction note (2026-07-26):** every earlier version of this file described AUSPAC as an
> R project and told subagents to recommend `nleqslv` / `rootSolve` / `bvartools` / `rstan`.
> That was wrong from the start — the repo has **zero** `.R` files and ~1,800 `.m` files. If you
> are reading advice anywhere that assumes R, it is stale; the toolchain below is authoritative.

## How the model is built and run

- **MATLAB R2026a**, **Dynare 7.0**. MATLAB is *not* on `PATH` — invoke it as
  `/Applications/MATLAB_R2026a.app/bin/matlab`. Dynare is added inside scripts via
  `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`.
- **Blocks, then one joint model.** `auspac/blocks/<block>.mod` + `<block>.m` estimate each behavioural block (ECB/Zimic workflow:
  dyn_ols targets, SUR companions, PAC NLS hosts); `auspac/run_pilot.m` chains bridge → mint → estimate → aggregate → gate, and
  `auspac/model/build_joint.m` writes the simulation model **`auspac/model/consumption_joint.mod`** (generated, tracked).
  `auspac/README.md` carries the layout and the block-level traps.
- **Three expectation regimes.** **R0** (backward) simulates `consumption_joint.mod` with `simul_backward_model` from the
  data-launched baseline `auspac/parity/auspac_baseline.m`; it is the forecast and scenario mode. **MCE** (full model-consistent) and
  **HY** (hybrid: financial markets forward) are generated from it by `auspac/model/build_joint_mce.m` (`consumption_joint_mce.mod`,
  `consumption_joint_hyb.mod`) and solved by perfect foresight (`pf_exhibit_setup.m`, `pf_solve_auspac.m`, `pf_solve_ramp.m`,
  `pf_solve_pereq.m`). The forward regimes publish differences from their own no-shock path only (R9-P).
- **CWD contract.** The joint model and every gate, probe and scenario run with CWD = `auspac/model/`; block estimation with CWD =
  `auspac/blocks/`. Call scripts BY NAME with their folder on the path, never via `run()`, which changes the working directory.
- **Judge a run by its report token, never the exit code.** MATLAB R2026a segfaults at teardown after a `-batch` error and sometimes
  after success (§1.-66): read the lines ABOVE "Abnormal termination" before calling it a crash.
- **The published IRFs** are `auspac/probes/class_table_report.txt` (all three regimes, scored against
  `auspac/parity/class_bands.txt`); Check TT regenerates the paper's regime table from it.
- MATLAB/Dynare runs are slow (a landing battery is 45–55 minutes, `auspac/BATTERY_TIERS.md` §1; a forward scenario 3–9 minutes). Use generous timeouts or run in the
  background and poll the log. The Mac sleeps after a minute idle: wrap long runs in `caffeinate -ims` (the principal, 2026-11-19: the screen may turn off during a run, so no `-d`; `-s` holds system sleep only on AC power, and `-i` alone does not hold a lid-closed sleep: keep the charger in and the lid open).

## Where truth lives

Three classes of claim live in this repo, and they do **not** have the same authority. Mixing
them up is how stale numbers get quoted with confidence — measured 2026-08-01, **561
parameter-value claims** in `research/` and `documentation/` disagreed with the compiled model
(reproduce: `python3 auspac/aux/check_prose_staleness.py --all`). Most are legitimate
historical records; the defect is that nothing in the text says which.

| class | authoritative source | prose status |
|---|---|---|
| **Model state** — parameter values, equations, dimensions, wiring, active flags | the compiled model | **never authoritative** |
| **Measurements** — t-stats, elasticities, OOS scores | the estimator artefact the claim cites | pointer only; no artefact ⇒ `[unverified]` |
| **Rulings** — open/closed, what is ruled out and why, scope | the register (below) | **authoritative** — a decision has no other home |

**The rule: read the register for verdicts, never for values.**

**Look model state up, don't grep for it.** `auspac/aux/model_facts.py` answers from the
compiled model object and **refuses to answer when that object is stale**, which grepping the
`.mod` cannot do:

```
python3 auspac/aux/model_facts.py kappa_w        # value + assignment sites + build flags
python3 auspac/aux/model_facts.py --like alpha_s # search
python3 auspac/aux/model_facts.py --check        # freshness only
python3 auspac/aux/model_facts.py --stamp        # front matter for a new doc
```

It reads `auspac/aux/auspac_model_object.json` (the dd model's compiled object; `model_facts.py --check` prints the live
counts, do not hand-maintain them), freshness-checked against `auspac/model/consumption_joint.mod` and written by the battery's
export leg (`$AUSPAC_MATLAB -batch "addpath('auspac/aux'); export_auspac_model_object"` from the repo root, after `source auspac/aux/auspac_env.sh`). `--prod` answers from the
frozen reference's object instead (its copy `auspac/ported/model_object.json`, byte-identical to `archive/aux/model_object.json`).

**Investigation protocol.** 1. Start from the model — `model_facts` for values, the `.mod` for
equations; cite `file:line`. 2. *Then* the register, for rulings only. 3. A measurement in prose
is a pointer — follow it to its artefact or mark it `[unverified]`. 4. Never derive model state
from a summary, including memory and previous session reports. 5. Open new research documents
with a `model-sha1` stamp (`model_facts.py --stamp`) so staleness is visible at read time.

**Check G** (`auspac/aux/check_prose_staleness.py`, pre-commit) enforces this on the lines a
commit *adds*: a line written today quoting a superseded value is a new error, while a line
written in June quoting June's value is history and is never touched. Mark a deliberate
historical quote `[superseded]`. `--all` gives an advisory full-repo sweep that never blocks. Since 2026-09-29 (§1.-696) it judges
each name against the model that owns it: the dd-form object (`auspac/aux/auspac_model_object.json`) for dd names, the frozen
reference's `model_object.json` for ll names, and file or line scope for the 16 names both compile. Check I scopes the paper's
dimension claims the same way, and pre-commit **Check PD** runs Checks TT, U and RDP-H whenever the paper or the class table is
staged, so the dd model's numbers in the paper are gated at commit time, not only in the sweep.

## Start here: the register

**`research/open project issues.md`** (note the spaces — quote it in shell) is the single
living record of what is open, what is waiting on a calendar, what checks to run, and what is
closed and must not be re-chased. Read it before proposing work. It supersedes the retired
dated `NEXT_STEPS_<date>.md` rollover; do not create a new dated register. Per the taxonomy
above, it is authoritative for **rulings**, not for parameter values.

Its **§3.0** is the dd model's standing battery (a mini per row, the fast battery per phase, the guard sweep). The
old §3 items 1–10 belong to the frozen reference and are listed in the last section.

## Hard rules

- **Never commit, push, branch, or stash unless the user asks.** The human commits. Subagents
  in particular must leave the tree dirty and report.
- **Closed items — do not re-litigate** (each has a documented verdict in the register §5):
  `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`,
  `b_fill_n=0`, `a_to_stamp=1.50`, the imposed +1 PV restriction, the insulated belief VAR,
  and the hand-rolled m=1 MCE recursion. `alpha_c_r=0` is **load-bearing**.
- **Pinning doctrine** (ruled 2026-07-25): transmission normalisation constants pin to the
  belief companion's own sustained/long-run moments. Realised live-simulation moments are
  diagnostics, never pinning targets.
- **Coefficient policy:** impose theory targets, estimate speeds and short-run dynamics,
  calibrate only where unidentified — and disclose when you calibrate.
- **Never impose a stylised fact against a significant estimate** (lesson, 2026-06-14).
- **Comparator bands are WARNINGS, not blockers** (ruled 2026-08-18). The empirical comparator
  bands — the RBA year-ended-CPI band `−0.10..−0.25 pp`, the AU event-study 10y band
  `+20..40 bp per +100 bp`, and any family-magnitude range quoted from FR-BDF / ECB-BASE /
  ECB-(RE)BASE — exist to make you **double-check a result and disclose it**.
  They do **not** stop an implementation, and a result outside one is not a defect by that fact
  alone. Landing outside a band obliges you to: re-verify the number, say plainly that it sits
  outside and by how much, and record why the model produces it. It does not oblige you to tune
  the model back into the band — doing so against an estimate would violate the rule above.
  ⚠ **This does NOT extend to the gate walls, which DO block:** `check_bk*`'s SANE magnitude
  (`|yhat_au|<2%`, `|s_gap|<5%`) and nominal bounds (`pi_au<0.15`, `pi_w<0.50`), reversion,
  the FX sign/phase legs, BK determinacy, identity residuals, and every ratchet pin
  (`EIG_PIN`, `zero_loaded_pin`, `pv_literal_hashes`, `target_convention_pin`). Those are
  correctness assertions, not empirical comparisons; a failure there is a stop.
  **Test for which kind you are looking at:** does a gate script compute a pass/fail flag from
  it? If yes it is a wall; if it is only *printed beside* a number (as `repin_irf.m` prints the
  RBA band) it is a comparator.

## Conventions

- **Two unit classes.** *Percent* and *fraction* (log-deviation, `0.01 = 1 %`). Any cross-class coupling needs a
  **visible** `/100` or `*100` bridge in the equation — implicit coefficient rescales are the seam that has caused
  repeated 100× errors. ⚠ **The two models differ on the gaps:** in the dd model (`auspac/`) `AU_U_GAP` (pp) and
  `AU_S_GAP` (%) are PERCENT, with `AU_I_GAP` and `AU_PI_*` (%/q); `AU_Y_GAP`, `AU_YHAT_*`, `AU_DPCOM` and most log levels
  are FRACTION -- but `_L` is not a class marker: `AU_E_L`, `AU_PCM_F_L` and `AU_PCM_AUD_L` are PERCENT-class levels. In the archived reference `u_gap`, `s_gap`, `yhat_nm`, `b_u_gap` are fraction and `i_gap`, `pi_*`,
  `b_i_gap`, `p_*_level` percent. Check the class with `model_facts.py` and the variable's own equation, never by analogy
  across the two models (row RV0.1, 2026-10-27).
- **Data sourcing:** ABS for all Australian series, FRED only for foreign. Builders read raw
  files; estimators read through `get_series`.
- **Evidence discipline:** mark claims `[stated]` (directly supported by code or a run),
  `[inferred]`, or `[assumed-absent]`. Never present an inference with the confidence of a
  stated fact. If you cannot find something, say so rather than assuming what "should" be
  there by FR-BDF/ECB convention.
- **Staleness is this project's dominant failure mode.** A superseded tool that still runs is
  a hazard; one that checks itself against the authoritative artefact is not. When you supersede
  something, either delete it or make it self-asserting.
- Research deliverables go in `research/<group>/<topic>_<date>/` (groups by model area: `research/README.md`; old paths: `research/PATH_MAP.tsv`); the paper is
  `documentation/rdp/` (native LaTeX, built with `documentation/rdp/build.sh`).

## Review subagents

`.claude/agents/` holds a review fleet — `codebase-scanner` (Haiku, mechanical inventory),
six `eval-*` evaluators (theory consistency, adjustment cost on Opus, industry
disaggregation, estimation/identification, solution/computation, policy validation), matching
`impl-*` implementers, `change-reviewer`, and two orchestrators. The shared output contract is
`.claude/docs/REVIEW_RUBRIC.md`.

Run a full review with `claude --agent orchestrator`, then ask for what you want reviewed.
For most day-to-day work an orchestrated workflow with tiered models (cheap models for
mechanical edits, strong models for the maths and adjudication, and an independent verification
pass at the end) has been the more productive pattern — see the session reports under
`research/` for worked examples.

## The archived feature reference (`archive/`)

Everything in this section describes `archive/au_pac.mod`, the ll model the dd model was ported from, **archived in `archive/`
since 2026-10-01 (register §1.-714; it was `dynare/`, and every path below was re-pointed)**. **It is FROZEN (2026-09-29,
register §1.-695):** Check FZ (`auspac/aux/check_frozen_reference.py`) pins it, its `aux_*.mod` satellites, `build_pv_var.m`,
`model_object.json` and `CURRENT_IRF_PINS.txt` (and their copies in `auspac/ported/`); the pre-commit hook blocks any change to them unless `AUSPAC_UNFREEZE=1.-NNN`
cites a register entry whose heading contains UNFREEZE. None of what follows is owed routinely; it applies again only after such a
ruling. Its own pre-commit guards (Checks A–F and K–N) still fire if a frozen file is staged under an unfreeze.

### How the reference was run

- The reference is a single monolith: **`archive/au_pac.mod`**. Most scripts run as
  `matlab -sd archive -batch "script_name"` from the repo root.
- **Three expectation regimes**, selected by preprocessor flag: `REGIME=0` backward VAR
  (its default), `REGIME=1` full-MCE, `REGIME=2` HYBRID. Non-default regimes are
  selected with the environment variable, e.g.
  `DYN_FLAGS="-DREGIME=1" matlab -sd archive -batch "check_bk"`.

- Its object `archive/aux/model_object.json` (now frozen) was regenerated by
  `matlab -batch "addpath('archive/paper'); export_model_object"` from the repo root (the script asserts CWD = repo root). That
  exporter does **not** compile, solve, or touch `archive/au_pac/`, so it was exempt from the never-run-gates-concurrently hazard.

### archive/ layout (restructured 2026-07-27; moved from dynare/ 2026-10-01)

Top level holds **only** `au_pac.mod` (plus its `au_pac_model_data.csv` companion and
`startup.m`). Everything else is grouped by role:

| folder | what lives there |
|---|---|
| `gates/` | the `check_*` battery, `assert_ss_resid`, `levels_ss`, `gate_all_regimes.sh` + their `*_report.txt` |
| `pins/` | `repin_irf`, `derive_*_pins`, `irf_uncertainty_bands`, `repin_run.sh`, **`CURRENT_IRF_PINS.txt`** |
| `paper/` | RDP figure/table generators (`make_rdp_*`, `export_*`, `gen_*`, `extract_*`) + `paper_artifacts/` |
| `forecast/` | `run_forecast`, the `forecast_*` harness, `D26_oos_harness`, OOS results |
| `diagnostics/` | `c_shock_diag*`, `m7_*`, `v_final_verify_*` and the tracked evidence `.txt` they produce |
| `aux/` | Tier-3 sync machinery and the reference's own guards (Checks E, J, K, M, N, weight closure, generator constants) |
| `auspac_experiments/` | abandoned dd experiments (`M2*_killed`, `M2*_bak`), moved out of `auspac/` on 2026-10-01 |

**Invocation (after an UNFREEZE only).** `matlab -sd archive -batch "check_bk"` works: `archive/startup.m`
runs automatically from the start directory and adds each subfolder to the path. Do not "fix"
call sites by adding subfolders to them.

**The CWD convention is load-bearing.** Scripts run with CWD = `archive/`, because the Dynare
preprocessor must find `au_pac.mod` there and writes `au_pac/` and `+au_pac/` alongside it. So a
script in a subfolder must **prefix what it writes** and **leave bare what it loads**:

```matlab
fopen('gates/check_bk_report.txt','w')   % WRITE: explicit prefix, resolved from archive/
load('estimation_data.mat')              % LOAD:  bare, resolved via the MATLAB path
```

Self-locating `fullfile(fileparts(mfilename('fullpath')), 'x.txt')` is also correct and preferred
for new code — it survives future moves.

### Its battery and guards

Its §3 lists the **gate battery for `au_pac.mod`**. Since the freeze (§1.-695) it is owed only after an UNFREEZE ruling, on the changed reference; the dd-form model's own battery is §3.0 (mini per row, fast battery per phase, guard sweep). The items, for that case:

1. All three stability gates — `check_bk_var` (REGIME=0), `check_bk` (HYBRID), and
   `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE). **Run all three**: the full-MCE report once
   went 30 days stale across two promotion cycles.
2. `bash archive/aux/check_tier3_sync.sh` — four legs (h_pac regen, kappa_c_gn, PV-literal
   hashes, kappa_w lambda drift). Requires a **clean tree**; it git-mutates and restores.
3. `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m` — fragility register.
4. `check_gn_residuals` — growth-neutrality identity, and the single source for the RDP's GN
   tables.
5. `repin_irf` — regenerates `archive/pins/CURRENT_IRF_PINS.txt` end to end; follow with
   `derive_nominal_pins` / `derive_supply_pins`, which independently re-derive and `error()`
   on divergence.
6. `irf_uncertainty_bands` — the C18 fan.
7. `python3 archive/aux/check_appendix_tables.py` — the Appendix C/D bijection against
   `model_object.json` (9 checks). MATLAB-free, but it belongs in the battery rather than with
   the cheap checks below: it is the **consumer side** of `export_model_object`, so it goes
   stale on exactly the events this battery exists to catch. Regenerate with
   `make_appendix_tables.py`. It was found four-checks-failing on 2026-08-06 with 58 parameters
   missing from the published appendix.
8. `python3 archive/aux/check_appendix_b.py` — Appendix B coverage/naming bijection against the
   compiled equation list (same consumer-side coupling as item 7; backlog ratchet in
   `documentation/rdp/_inventory/appendix_b_backlog.txt`). Coverage and naming only — it
   cannot see wrong maths inside a correctly-named entry.
9. `python3 auspac/aux/check_paper_dims.py` — Check I, RDP dimension claims vs
   `model_object.json` (also pre-commit, fires on staged RDP `.tex` or `au_pac.mod`).
10. `python3 archive/aux/check_zero_loaded.py` — **Check J**, the zero-loaded-live-channel guard.
    Same consumer-side coupling as items 7–8 (it reads `model_object.json`), and it belongs in
    the battery rather than with the cheap checks because a companion regen is exactly the event
    that can leave a state wired but weightless. See the fuller note below.

Six further MATLAB-free checks, cheap enough to run any time:
`python3 auspac/aux/check_paper_irf.py` (**Check P**, the paper-IRF guard — pre-commit, fires on
staged `S11_properties.tex` / `tab_s11_regime_comparison.tex` or `CURRENT_IRF_PINS.txt`. Checks the
RDP's monetary-IRF numbers against the pin file from an **explicit claim registry**, so it has no
false positives and an unguarded claim shows up as a visible registry gap rather than silence.
Built 2026-08-18 after §11.1's whole regime table was found a vintage behind — output-gap troughs
−0.535/−0.489/−0.527 against a live −0.336/−0.325/−0.342 — under a note claiming every row was read
from the pin file. Check F reads the pin file's *provenance*, Check G *parameter values*, Check I
*dimensions*; **none reads an IRF number in prose**, which is how it survived every guard);
`python3 archive/aux/check_structural_claims.py` (also enforced as pre-commit **Check E**);
`python3 archive/aux/find_dead_names.py` (declared-but-unreferenced names; **hand-verify every
survivor** — it reported 43 `h_pac_*` false positives before it learned to shield families that
are referenced by regex in `patch_hpac.m`);
`python3 archive/aux/check_zero_loaded.py` (**Check J**, the zero-loaded-live-channel guard — see
below);
`python3 archive/aux/check_target_convention.py` (**Check M**, the ECM-target naming guard — see
below);
`python3 archive/aux/check_satellite_fidelity.py` (**Check N**, the satellite-vs-live guard — see
below); and
`python3 auspac/aux/check_prose_staleness.py --all` (advisory sweep of parameter claims in
prose — the blocking form is pre-commit **Check G**, which judges only the lines a commit
*adds*, so historical records are never touched).

**A channel can be wired, pass every gate, and still be multiplied by zero.** This happened three
times in two days — `uc_h_gap` (built, then multiplied by `a_ih_uc = 0`), `beta1_tp` (never
estimated, shipped inert), and `b_s_gap` (the FX belief state, loaded 1:16,700 against
`b_yhat_nm` in `pv_i_uip`). **Nothing in the battery inspected relative magnitude**, because a
dead channel destabilises nothing and so passes every stability, reversion and identity test
trivially. `check_zero_loaded.py` (**Check J**, 2026-08-10) closes that: Section 1 sweeps the ten
frozen `h_pac_*`/`pv_*` expectation vectors for states weightless in *every* vector they appear in
(same-unit-class comparison — a percent-vs-fraction comparison would be a 100× category error);
Section 2 ratchets the set of exactly-zero compiled parameters so a newly-zeroed one must be
justified when it is introduced. Both are **ratchets, not thresholds**: `zero_loaded_verdicts.txt`
carries an `EXPECTED`/`OPEN` verdict per state and `zero_loaded_pin.txt` pins the zero set, so the
guard fails on the *next* case rather than restating the known ones. Verified against all three
historical cases. Its stated limit: a loading ratio is not a variance contribution, so it catches
"the coefficient is orders of magnitude too small" and **not** "the coefficient is fine but the
state never moves".

**Tier-3 Leg A checks the SPLICE, not the SPECIFICATION.** Leg A verifies that the h-vector in
`au_pac.mod` matches what the satellite *currently produces*. **Nothing verified that the satellite
matches the live model.** Those are different questions, and for seven weeks only the first had a
guard: the mining companion modelled its target as AR(0.694) toward `+A*pcom_gap` while the live map
was `A*pcom_level`, an **opposite-signed** loading, and a permanent terms-of-trade *gain* was making
GDP permanently *lower*. Leg A passed 10/10 throughout. `check_satellite_fidelity.py` (**Check N**,
2026-08-13) closes it: S1 shared parameter names must hold the same value in satellite and
`au_pac.mod` (Check K's doctrine generalised to the six satellites — it catches the `rho_pcomgap`
0.745-vs-0.90 class); S2 every driver of a live PAC target must be a state the companion carries,
ratcheted because satellites are legitimately simplified; S3 parameters declared but read by no
equation. ⚠ **Its stated limit: set membership is not specification equivalence.** A companion
holding all the right states can still load them with the wrong sign — S2 would have caught F1
(the trend states were absent) but cannot catch a sign error among states that are all present.

**`find_dead_names.py` and Dynare answer different questions.** The tool asks "is this name
mentioned in any of 391 sources?", so a comment or estimator mention counts as liveness; Dynare asks
"does an equation read it?". It reports 0 dead parameters against Dynare's ~99, and the `h_pac_*`
family shield — added to suppress 43 false positives — is exactly what hides the genuinely unread
ones. **Check N S3 recomputes Dynare's question from the `.mod`**, MATLAB-free, and ratchets it.

**Nothing knew what an ECM target was.** A 2026-08-13 pass proposing ECB-MC's `O`-prefix rename
counted 10 error-correction targets across 2 conventions off a grep. The model carries **25 across
7** — the grep missed the eight `_star_level` price targets (it searched for `_star`) and the
`_bar`/`_star_gap` anchors (target on the *right* of the minus, because the term is negated).
`check_target_convention.py` (**Check M**, 2026-08-13) closes that. Section 1 asserts `_hat` is
**bijective with the six PAC blocks** in both directions, so `X_hat` reliably means "has a belief
satellite, a frozen h-vector, a `kappa_*_gn` term and a Tier-3 Leg A obligation". Section 2 is a
ratchet over `target_convention_pin.txt`, which carries a hand-adjudicated `EC`/`EC-UNS`/`NOT-EC`
verdict per candidate — detection is deliberately over-inclusive and false positives are
adjudicated once rather than filtered heuristically. **The rename itself was rejected**: the
`O`-prefix flattens seven semantic classes into one, and it is a consequence of ECB-MC's variable
names being AWM database keys, not a design insight. See `research/AU_PAC_MODEL_RATIONALE.md`
("ECM target naming") and `research/model_build/expectations_pac/otarget_rename_scoping_2026-08-13/`.

**A wrong SIGN passes every magnitude gate.** The production-VAR pin carried a 100bp tightening
*depreciating* the AUD (`s_gap` +0.745 % @Q20) across several re-pin cycles while both forward
regimes appreciated — magnitude sane, IRF reverting, nominal block in band, only the sign wrong,
and nothing tested it. `check_bk_var` and `check_bk` now both carry an `fx_ok` leg asserting
`s_gap < 0` on the monetary shock in all three regimes (`s_gap < 0` = appreciation).

⚠ **Running the REGIME=1 gate LAST leaves the build artefacts in MCE state, and two battery items
read them.** `DYN_FLAGS="-DREGIME=1" check_bk` recompiles, overwriting `archive/au_pac/model/json/`
with the full-MCE variant (417 equations, no belief-VAR `b_*` block). Battery items 7 and 8 —
`check_appendix_tables.py` (4.8) and `check_appendix_b.py` (B1/B4) — read that JSON, not
`model_object.json`, so they then fail *spuriously*: B1 reports an equation count ~14 short of
`endo` and B4 reports twelve `b_*` orphans. **Following the documented battery order reproduces
this exactly** (gates are item
1, the appendix checks items 7–8). Fix is not to adjudicate the findings — recompile the
production regime first: `matlab -sd archive -batch "addpath('<dynare>/matlab'); dynare au_pac.mod
-DREGIME=0 nograph"`. Hit 2026-08-13.

⚠ **A gate report is not proof the gate ran.** Two scripts died silently at the 2026-07-27
restructure while their committed reports sat on disk looking like evidence
(`run_ops_layer.m`, `gates/check_pac_restrictions.m`; both fixed, sweep closed — register
§1.-2). The gate reports carry no model-hash stamp, so re-run rather than trust one whose
provenance you cannot date.

**Rebuilding the estimation panel:** use MANUAL mode. `data/manual_data_quarterly.csv` is the only
source reaching **2026Q1**; `dataset.csv`/`extended_dataset.csv` stop at 2025Q4 and
`trend_series.mat` caps the fetch path at 2024Q4.
```
$AUSPAC_MATLAB -batch "cd data; build_from_manual"               # -> 132 obs, 1993Q2-2026Q1
$AUSPAC_MATLAB -batch "run('data/build_u_meas_rep_observable.m')" # -> 11th observable + nairu_bar.mat
```
`archive/{estimation_data,estimation_meta,nairu_bar}.mat` are gitignored and unrecoverable from git.
`prepare_estimation_data.m` now refuses to overwrite a longer panel.

A comment in `au_pac.mod` asserting **"X feeds nothing live"** or **"is reporting-only"** is a
falsifiable claim about the reference graph, not commentary. Two have already been wrong. It is now
checked mechanically by `archive/aux/check_structural_claims.py`, wired into the pre-commit hook as
**Check E** (fires whenever `au_pac.mod` is staged; fast, MATLAB-free). The test is transitive: a
claim fails only if the variable's reader closure reaches a *dynamic* variable — a pure reporting
closure is fine, which is why `ln_IB`/`ln_IH` correctly pass.

`archive/pins/CURRENT_IRF_PINS.txt` is the authoritative IRF record. Never hardcode pin values into
scripts or doc headers — read them from the pin file. Hardcoded baselines have silently
decoupled from the model at least three times.
