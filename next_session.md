# next_session.md — AUSPAC entry point

> Clean entry point (rewritten 2026-06-09; the prior 1176-line running log is in git history and the
> superseded working docs are in `archive/`). Project memory lives in
> `~/.claude/projects/-Users-davidstephan-Documents-AUSPAC/memory/` (loaded each session via `MEMORY.md`).

## What AUSPAC is
An Australian replication of the ECB-BASE / FR-BDF / ECB-MC semi-structural **PAC** (Polynomial Adjustment Cost)
model, in Dynare 7.0 / MATLAB R2026a. Goal: **align with ECB-BASE** — "the ECB-BASE authors should recognize it."
Coefficient policy: **impose theory targets, estimate speeds/short-run dynamics, calibrate only where unidentified**
("nothing calibrated" rule retired 2026-06-07).

## Current state (2026-06-09, on `main`, pushed to origin)
**Three internally-consistent expectation regimes, all bounded / BK-determinate / gate-passing / ECB-faithful:**

| Regime | config | 100bp `eps_i`: `yhat_au` / `s_gap` | gate |
|---|---|---|---|
| VAR (production) | `REGIME=0` (default) | −0.36% / −0.38% | `check_bk_var` |
| O2 (selective MCE) | `REGIME=1 -DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0` | −0.36% / −0.38% | `check_bk` |
| Full MCE | `REGIME=1` | −0.37% / −2.51% | `check_bk` |

This session (commits `6c2cf64` D2, `320ec58` D1, `149bd17` docs) **overturned the prior "full MCE not achievable"
verdict** (full-MCE `s_gap` was −99%). Two ECB-(RE)BASE-diagnosed fixes: **D2** clean one-period UIP jumper
(normalize `pv_i_uip` loading 8.4→1.0 + drop `rho_s`/commodity on the forward path) and **D1** demote the
`alpha_c_r=−0.95` real-rate Euler channel. Production paths are byte-identical (both regime-gated).

**Authoritative docs (root):**
- `THREE_REGIME_EXPECTATIONS_RESULT.md` — ★ the result write-up (regimes, fixes, IRFs, findings, limitations, repro).
- `ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md` — the detailed ECB-(RE)BASE (WP 2965) comparison / diagnosis.
- `dynare/AUSPAC_WORKING_PAPER.{md,tex,pdf}` — the working paper (production VAR-dl model; §4.7 refreshed 2026-06-09).

## Open options / candidate next steps
- **Paper:** fold the 3-regime result into the working paper (a VAR/O2/full-MCE section).
- **`a_c_yh=0.419` (optional, user-gated):** the ECB unit permanent-income elasticity is now BK-safe (P3.4 confirmed).
  Adopting it is an ECB-faithfulness upgrade but deepens the production monetary response ~0.10pp → needs a §4.7 refresh.
  It does **not** add dampening.
- **Genuine MCE dampening (structural):** AUSPAC's permanent-income proxy `yh_ratio_hat` is output-driven, so MCE ≈ VAR
  rather than shallower; true ECB-style dampening would need a permanent-income belief re-architecture (a forward PV that
  looks through temporary shocks).
- **Residual:** full-MCE `nfa_gdp +16%` reverts slowly (trending-dl NFA accumulator; independent of the expectation fixes).

## Toolchain (headless; `matlab` not on PATH)
```
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "check_bk_var"
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd .../dynare -batch "check_bk"   # full MCE
DYN_FLAGS="-DREGIME=1" ... -batch "p0_1_nonmon"   # per-shock scaled IRF peaks (driver)
```
Gates: `dynare/check_bk_var.m` (REGIME=0), `dynare/check_bk.m` (REGIME=1/2: BK + IRF-magnitude bound). Belief regen:
`dynare/aux/build_pv_var.m` (PV objects) and `dynare aux_consumption.mod` → paste `pac_c-parameters.inc` (PAC h-vectors).

## Where the history went
`archive/` holds the superseded session/workplan/investigation docs (NEXT_SESSION_*, NEXT_PROJECT_*, the VAR/MCE/cure
investigations, the ECB-BASE rebuild roadmap, the executed MCE-fix workplan, the industry/levels audits, etc.). The
running narrative of each phase is also in the project memory files.
