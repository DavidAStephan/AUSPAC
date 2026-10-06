# D.2c: draft text for the principal (apply after D.2a)

Written for: the principal, who applies it by hand. The permission check reserves edits to CLAUDE.md and to the repository's model-state
tools for you (register §1.-614).

## 1. CLAUDE.md: replace the opening paragraph and add a "Model of record" block after it

> AUSPAC is an Australian semi-structural **polynomial adjustment cost (PAC)** macro model in the Banque de France **FR-BDF** / ECB-MC
> family, multi-industry, with a belief/expectations layer, written in **MATLAB + Dynare**.
>
> **Model of record (cutover 2026-09-26, register §1.-614):** the dd-form model in `dd_twin/`. It has three regimes: R0 backward (the
> forecast mode, `dd_twin/FORECASTING_MODE.md`), HY and full MCE. It was declared in
> `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md` (Amendment 1).
> `dynare/au_pac.mod` is the **feature reference**, the ll model the dd-form model was ported from. It stays compiled, gated and guarded.
>
> - **Model state:** `python3 dynare/aux/model_facts.py <name>` answers from the dd-form model; add `--prod` for `au_pac.mod`.
> - **Battery for a dd-form change:** `zsh dd_twin/run_step_fast.sh <TAG>` (full) or `zsh dd_twin/run_mini.sh <TAG>` (per row, R97), plus
>   `zsh dd_twin/aux/run_guard_sweep.sh`.
> - **Quarterly vintage update:** `dd_twin/QUARTERLY_UPDATE_PROCEDURE.md`.

The rest of CLAUDE.md (the production toolchain, the §3 battery, Checks E–P) stays as written, and applies when `au_pac.mod` changes.

## 2. Register §3: prepend

> **§3.0 (cutover 2026-09-26): the dd-form model's standing battery.** After any change to `dd_twin/`:
> - one mini per row (`run_mini.sh`; any LR FAIL reverts the row, R97);
> - one full battery per phase (`run_step_fast.sh`), with the landing hand acts: the lr and three-regime re-pins, the parity re-freeze,
>   the §11 table (`make_twin_regime_table.py`), README §6.2, and the sector probe;
> - the guard sweep (`run_guard_sweep.sh`).
>
> Judge a pilot by its log (`PILOT: ABORTED`), never by the tracked gate report. Items 1–10 below remain the battery for **`au_pac.mod`**
> (the feature reference).

## 3. D.2b: decided, no change

Checks G (prose staleness), I (paper dimensions) and P (paper IRF pins) **keep guarding the paper and prose that describe `au_pac.mod`**.
The RDP still describes it until RDP1 re-subjects the paper to the dd-form model. The dd-form model's paper-facing numbers are already
guarded by Checks TT (§11 table), U (README §6.2 pins), T (twin claims) and Check I's twin window. Re-pointing G/I/P wholesale now would
flag the 36 production claims Check I correctly guards (its own header warns against exactly that). The re-point belongs to RDP1.
