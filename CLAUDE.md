# CLAUDE.md — AUSPAC

AUSPAC is an Australian replication of the Banque de France **FR-BDF** / ECB-MC family of
semi-structural **polynomial adjustment cost (PAC)** macro models, multi-industry, with a
belief/expectations layer. It is written in **MATLAB + Dynare**. There is no R in this
repository.

> **Model of record (cutover 2026-09-26, register §1.-614/-615):** the **dd-form model** in `dd_twin/`. It has three regimes:
> R0 backward (the forecast mode, `dd_twin/FORECASTING_MODE.md`), HY and full MCE. It was declared in
> `research/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md` (Amendment 1).
> `dynare/au_pac.mod` is the **feature reference**, the ll model the dd-form model was ported from. It stays compiled, gated and guarded,
> and everything below about it still applies when it changes.
> - **Model state:** `python3 dynare/aux/model_facts.py <name>` answers from the dd-form model; add `--prod` for `au_pac.mod`.
> - **Battery for a dd-form change:** `zsh dd_twin/run_mini.sh <TAG>` per row (R97), `zsh dd_twin/run_step_fast.sh <TAG>` per phase or
>   landing, plus `zsh dd_twin/aux/run_guard_sweep.sh`. Judge a pilot by its log (`PILOT: ABORTED`), never by the tracked gate report.
> - **Quarterly vintage update:** `dd_twin/QUARTERLY_UPDATE_PROCEDURE.md`.

> **Correction note (2026-07-26):** every earlier version of this file described AUSPAC as an
> R project and told subagents to recommend `nleqslv` / `rootSolve` / `bvartools` / `rstan`.
> That was wrong from the start — the repo has **zero** `.R` files and ~1,800 `.m` files. If you
> are reading advice anywhere that assumes R, it is stale; the toolchain below is authoritative.

## Toolchain and how to run things

- **MATLAB R2026a**, **Dynare 7.0**. MATLAB is *not* on `PATH` — invoke it as
  `/Applications/MATLAB_R2026a.app/bin/matlab`. Dynare is added inside scripts via
  `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`.
- The model is a single monolith: **`dynare/au_pac.mod`**. Most scripts run as
  `matlab -sd dynare -batch "script_name"` from the repo root.
- **Three expectation regimes**, selected by preprocessor flag: `REGIME=0` backward VAR
  (**production default**), `REGIME=1` full-MCE, `REGIME=2` HYBRID. Non-default regimes are
  selected with the environment variable, e.g.
  `DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"`.
- MATLAB/Dynare runs are slow. Use generous timeouts (up to 600000 ms) or run in the
  background and poll the log.

## dynare/ layout (restructured 2026-07-27)

Top level holds **only** `au_pac.mod` (plus its `au_pac_model_data.csv` companion and
`startup.m`). Everything else is grouped by role:

| folder | what lives there |
|---|---|
| `gates/` | the `check_*` battery, `assert_ss_resid`, `levels_ss`, `gate_all_regimes.sh` + their `*_report.txt` |
| `pins/` | `repin_irf`, `derive_*_pins`, `irf_uncertainty_bands`, `repin_run.sh`, **`CURRENT_IRF_PINS.txt`** |
| `paper/` | RDP figure/table generators (`make_rdp_*`, `export_*`, `gen_*`, `extract_*`) + `paper_artifacts/` |
| `forecast/` | `run_forecast`, the `forecast_*` harness, `D26_oos_harness`, OOS results |
| `diagnostics/` | `c_shock_diag*`, `m7_*`, `v_final_verify_*` and the tracked evidence `.txt` they produce |
| `aux/` | Tier-3 sync machinery (unchanged) |

**Invocation is unchanged.** `matlab -sd dynare -batch "check_bk"` still works: `dynare/startup.m`
runs automatically from the start directory and adds each subfolder to the path. Do not "fix"
call sites by adding subfolders to them.

**The CWD convention is load-bearing.** Scripts run with CWD = `dynare/`, because the Dynare
preprocessor must find `au_pac.mod` there and writes `au_pac/` and `+au_pac/` alongside it. So a
script in a subfolder must **prefix what it writes** and **leave bare what it loads**:

```matlab
fopen('gates/check_bk_report.txt','w')   % WRITE: explicit prefix, resolved from dynare/
load('estimation_data.mat')              % LOAD:  bare, resolved via the MATLAB path
```

Self-locating `fullfile(fileparts(mfilename('fullpath')), 'x.txt')` is also correct and preferred
for new code — it survives future moves.

## Where truth lives

Three classes of claim live in this repo, and they do **not** have the same authority. Mixing
them up is how stale numbers get quoted with confidence — measured 2026-08-01, **561
parameter-value claims** in `research/` and `documentation/` disagree with the compiled model
(reproduce: `python3 dynare/aux/check_prose_staleness.py --all`). Most are legitimate
historical records; the defect is that nothing in the text says which.

| class | authoritative source | prose status |
|---|---|---|
| **Model state** — parameter values, equations, dimensions, wiring, active flags | the compiled model | **never authoritative** |
| **Measurements** — t-stats, elasticities, OOS scores | the estimator artefact the claim cites | pointer only; no artefact ⇒ `[unverified]` |
| **Rulings** — open/closed, what is ruled out and why, scope | the register (below) | **authoritative** — a decision has no other home |

**The rule: read the register for verdicts, never for values.**

**Look model state up, don't grep for it.** `dynare/aux/model_facts.py` answers from the
compiled model object and **refuses to answer when that object is stale**, which grepping the
`.mod` cannot do:

```
python3 dynare/aux/model_facts.py kappa_w        # value + assignment sites + build flags
python3 dynare/aux/model_facts.py --like alpha_s # search
python3 dynare/aux/model_facts.py --check        # freshness only
python3 dynare/aux/model_facts.py --stamp        # front matter for a new doc
```

It reads `dynare/aux/model_object.json` (740 params / 438 endo / 93 exo — do not hand-maintain this
count; `model_facts.py --check` prints the live one), regenerated by
`matlab -batch "addpath('dynare/paper'); export_model_object"` from the repo root (the script
lives in `dynare/paper/` since the restructure and asserts CWD = repo root). That exporter does **not** compile,
solve, or touch `dynare/au_pac/`, so it is exempt from the never-run-gates-concurrently hazard.

**Investigation protocol.** 1. Start from the model — `model_facts` for values, the `.mod` for
equations; cite `file:line`. 2. *Then* the register, for rulings only. 3. A measurement in prose
is a pointer — follow it to its artefact or mark it `[unverified]`. 4. Never derive model state
from a summary, including memory and previous session reports. 5. Open new research documents
with a `model-sha1` stamp (`model_facts.py --stamp`) so staleness is visible at read time.

**Check G** (`dynare/aux/check_prose_staleness.py`, pre-commit) enforces this on the lines a
commit *adds*: a line written today quoting a superseded value is a new error, while a line
written in June quoting June's value is history and is never touched. Mark a deliberate
historical quote `[superseded]`. `--all` gives an advisory full-repo sweep that never blocks.

## Start here: the register

**`research/open project issues.md`** (note the spaces — quote it in shell) is the single
living record of what is open, what is waiting on a calendar, what checks to run, and what is
closed and must not be re-chased. Read it before proposing work. It supersedes the retired
dated `NEXT_STEPS_<date>.md` rollover; do not create a new dated register. Per the taxonomy
above, it is authoritative for **rulings**, not for parameter values.

Its §3 is the **standing gate battery** to run after any parameter or data change:

1. All three stability gates — `check_bk_var` (REGIME=0), `check_bk` (HYBRID), and
   `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE). **Run all three**: the full-MCE report once
   went 30 days stale across two promotion cycles.
2. `bash dynare/aux/check_tier3_sync.sh` — four legs (h_pac regen, kappa_c_gn, PV-literal
   hashes, kappa_w lambda drift). Requires a **clean tree**; it git-mutates and restores.
3. `research/fix_workflow_2026-07-23/C21_fragility_register_run.m` — fragility register.
4. `check_gn_residuals` — growth-neutrality identity, and the single source for the RDP's GN
   tables.
5. `repin_irf` — regenerates `dynare/pins/CURRENT_IRF_PINS.txt` end to end; follow with
   `derive_nominal_pins` / `derive_supply_pins`, which independently re-derive and `error()`
   on divergence.
6. `irf_uncertainty_bands` — the C18 fan.
7. `python3 dynare/aux/check_appendix_tables.py` — the Appendix C/D bijection against
   `model_object.json` (9 checks). MATLAB-free, but it belongs in the battery rather than with
   the cheap checks below: it is the **consumer side** of `export_model_object`, so it goes
   stale on exactly the events this battery exists to catch. Regenerate with
   `make_appendix_tables.py`. It was found four-checks-failing on 2026-08-06 with 58 parameters
   missing from the published appendix.
8. `python3 dynare/aux/check_appendix_b.py` — Appendix B coverage/naming bijection against the
   compiled equation list (same consumer-side coupling as item 7; backlog ratchet in
   `documentation/rdp/_inventory/appendix_b_backlog.txt`). Coverage and naming only — it
   cannot see wrong maths inside a correctly-named entry.
9. `python3 dynare/aux/check_paper_dims.py` — Check I, RDP dimension claims vs
   `model_object.json` (also pre-commit, fires on staged RDP `.tex` or `au_pac.mod`).
10. `python3 dynare/aux/check_zero_loaded.py` — **Check J**, the zero-loaded-live-channel guard.
    Same consumer-side coupling as items 7–8 (it reads `model_object.json`), and it belongs in
    the battery rather than with the cheap checks because a companion regen is exactly the event
    that can leave a state wired but weightless. See the fuller note below.

Six further MATLAB-free checks, cheap enough to run any time:
`python3 dynare/aux/check_paper_irf.py` (**Check P**, the paper-IRF guard — pre-commit, fires on
staged `S11_properties.tex` / `tab_s11_regime_comparison.tex` or `CURRENT_IRF_PINS.txt`. Checks the
RDP's monetary-IRF numbers against the pin file from an **explicit claim registry**, so it has no
false positives and an unguarded claim shows up as a visible registry gap rather than silence.
Built 2026-08-18 after §11.1's whole regime table was found a vintage behind — output-gap troughs
−0.535/−0.489/−0.527 against a live −0.336/−0.325/−0.342 — under a note claiming every row was read
from the pin file. Check F reads the pin file's *provenance*, Check G *parameter values*, Check I
*dimensions*; **none reads an IRF number in prose**, which is how it survived every guard);
`python3 dynare/aux/check_structural_claims.py` (also enforced as pre-commit **Check E**);
`python3 dynare/aux/find_dead_names.py` (declared-but-unreferenced names; **hand-verify every
survivor** — it reported 43 `h_pac_*` false positives before it learned to shield families that
are referenced by regex in `patch_hpac.m`);
`python3 dynare/aux/check_zero_loaded.py` (**Check J**, the zero-loaded-live-channel guard — see
below);
`python3 dynare/aux/check_target_convention.py` (**Check M**, the ECM-target naming guard — see
below);
`python3 dynare/aux/check_satellite_fidelity.py` (**Check N**, the satellite-vs-live guard — see
below); and
`python3 dynare/aux/check_prose_staleness.py --all` (advisory sweep of parameter claims in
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
("ECM target naming") and `research/otarget_rename_scoping_2026-08-13/`.

**A wrong SIGN passes every magnitude gate.** The production-VAR pin carried a 100bp tightening
*depreciating* the AUD (`s_gap` +0.745 % @Q20) across several re-pin cycles while both forward
regimes appreciated — magnitude sane, IRF reverting, nominal block in band, only the sign wrong,
and nothing tested it. `check_bk_var` and `check_bk` now both carry an `fx_ok` leg asserting
`s_gap < 0` on the monetary shock in all three regimes (`s_gap < 0` = appreciation).

⚠ **Running the REGIME=1 gate LAST leaves the build artefacts in MCE state, and two battery items
read them.** `DYN_FLAGS="-DREGIME=1" check_bk` recompiles, overwriting `dynare/au_pac/model/json/`
with the full-MCE variant (417 equations, no belief-VAR `b_*` block). Battery items 7 and 8 —
`check_appendix_tables.py` (4.8) and `check_appendix_b.py` (B1/B4) — read that JSON, not
`model_object.json`, so they then fail *spuriously*: B1 reports an equation count ~14 short of
`endo` and B4 reports twelve `b_*` orphans. **Following the documented battery order reproduces
this exactly** (gates are item
1, the appendix checks items 7–8). Fix is not to adjudicate the findings — recompile the
production regime first: `matlab -sd dynare -batch "addpath('<dynare>/matlab'); dynare au_pac.mod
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
matlab -batch "cd data; build_from_manual"                # -> 132 obs, 1993Q2-2026Q1
matlab -batch "run('data/build_u_meas_rep_observable.m')" # -> 11th observable + nairu_bar.mat
```
`dynare/{estimation_data,estimation_meta,nairu_bar}.mat` are gitignored and unrecoverable from git.
`prepare_estimation_data.m` now refuses to overwrite a longer panel.

A comment in `au_pac.mod` asserting **"X feeds nothing live"** or **"is reporting-only"** is a
falsifiable claim about the reference graph, not commentary. Two have already been wrong. It is now
checked mechanically by `dynare/aux/check_structural_claims.py`, wired into the pre-commit hook as
**Check E** (fires whenever `au_pac.mod` is staged; fast, MATLAB-free). The test is transitive: a
claim fails only if the variable's reader closure reaches a *dynamic* variable — a pure reporting
closure is fine, which is why `ln_IB`/`ln_IH` correctly pass.

`dynare/pins/CURRENT_IRF_PINS.txt` is the authoritative IRF record. Never hardcode pin values into
scripts or doc headers — read them from the pin file. Hardcoded baselines have silently
decoupled from the model at least three times.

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
  ECB-(RE)BASE / peer AU models — exist to make you **double-check a result and disclose it**.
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

- **Two unit classes.** *Percent* (`%/q`: `i_gap`, `pi_*`, `b_i_gap`, `p_*_level`) and
  *fraction* (log-deviation, `0.01 = 1pp`: `u_gap`, `yhat_nm`, `s_gap`, `b_u_gap`). Any
  cross-class coupling needs a **visible** `/100` or `*100` bridge in the equation — implicit
  coefficient rescales are the seam that has caused repeated 100× errors.
- **Data sourcing:** ABS for all Australian series, FRED only for foreign. Builders read raw
  files; estimators read through `get_series`.
- **Evidence discipline:** mark claims `[stated]` (directly supported by code or a run),
  `[inferred]`, or `[assumed-absent]`. Never present an inference with the confidence of a
  stated fact. If you cannot find something, say so rather than assuming what "should" be
  there by FR-BDF/ECB convention.
- **Staleness is this project's dominant failure mode.** A superseded tool that still runs is
  a hazard; one that checks itself against the authoritative artefact is not. When you supersede
  something, either delete it or make it self-asserting.
- Research deliverables go in `research/<topic>_<date>/`; the paper is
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
