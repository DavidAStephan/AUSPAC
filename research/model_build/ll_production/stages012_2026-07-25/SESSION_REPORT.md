# SESSION REPORT — 2026-07-25 evening (Stages 0–2 + doctrine adjudication + final verification)

**Verifier:** final-verifier agent (highest tier), independent spot-checks re-run, not copied
from stage reports. Evidence discipline: `[stated]` = directly verified against a file/run this
session; `[inferred]` = reasonable read; `[assumed-absent]` = nothing addresses it.

**Tree state at close: DIRTY, deliberately.** HEAD `e6cfa91` (main, pushed). 17 tracked files
modified + new untracked deliverables. **No commit, no push was made** — the human commits.

---

## 1. The doctrine ruling (Q3 adjudication) — the session's centrepiece

**Ruling** `[stated — research/model_build/ll_production/stages012_2026-07-25/Q3_doctrine_ruling.md]`: AUSPAC pins
transmission normalisation constants to the **belief companion's own sustained/long-run
moments** (the agents' forecasting model), because that is the only pinning space that is
deterministic, shock-mix-free, and regime-invariant. Realised live-simulation moments are
**diagnostics** whose divergence is documented as a consequence — never used as a pinning
target. Verdict on both parked flags: **keep + keep**.

**Rationale (compressed):**
- The realised-space alternative is a shock-mix projection, not a structural constant:
  kappa_w's implied repin ranged [188.7, 408.9] straddling the current 351.7 in both
  directions; the leave-one-out shock-set band [33.53, 42.01] already contains the 34.32
  target; adding the wage curve's own shock (eps_w) flips the discrepancy's sign (30.34).
- For sigma_q the realised space is self-contradictory: the trough metric says 1.90x while the
  only long-run metric defined for both systems (DC gain) says zero (the live model is exactly
  LR-neutral, the companion is not), and the metric is undefined under REGIME=1 where sigma_q
  is inert.
- The "never impose a stylized fact against a significant estimate" precedent does not bind:
  the estimate (0.3432) sits in the numerator under either convention, neither convention
  reproduces it in the estimator's own multivariate space, and the whole gap is ~0.21 s.e.
- Mixed rulings are arithmetically excluded (companion-kappa_w + trough-sigma_q collapses
  lambda_companion −42%, fails Leg D ~1.7x, forces kappa_w→606; realised+realised is a joint
  fixed point solvable only inside a full belief regen whose h-loading effects dominate and
  oppose the first-order deltas). keep+keep is the unique zero-contradiction cell, selected on
  doctrine, not convenience.
- Family precedent `[inferred]`: FR-BDF/ECB-MC normalise inside the auxiliary-VAR expectations
  system and treat full-model IRFs as validation, not calibration targets.

## 2. kappa_w outcome — deltas vs predictions

**Outcome: KEEP, kappa_w = 351.7** (no numeral change anywhere in the model).

Independent re-verification this session `[stated]`:
- Ran `diag_pv_u_scale` myself: `LAMBDA_EXACT = 0.09800361` == cache (D1 rel dev 0), and
  351.7 × 0.09800361 = **34.467870**, rel gap **0.00431** < 0.01 band (D2 OK). One coherent
  convention across literal / cache / Leg D; grep confirms **no orphaned hard-coded 351.7**
  remains in executable code (`diag_pv_u_scale.m` parses `au_pac.mod`; `_regime.m` reads
  `M_.params`; remaining literals are prose in the legacy-offset note, intended).
- Predicted vs actual pin deltas: predicted "all CURRENT_IRF_PINS entries bit-identical, all
  three regimes"; actual `git diff dynare/CURRENT_IRF_PINS.txt` = **empty** `[stated]`. Match.
- Cache numeric fields byte-identical as predicted (`kappa_w_literal=351.7`,
  `lambda_companion=0.09800361`, `lambda_corr=0.665915`, `kappa_w_effective_now=34.467870`,
  `kappa_w_calib_offset=0.00431`); only the closing prose paragraph changed to ADJUDICATED-KEEP,
  and a second `--cache` run was a no-op `[stated — landing report, cache file re-read]`.
- Rejected fixed-point repin **kappa_w\* = 315.771717** is recorded in the cache and the .mod
  comment precisely so it is not re-derived.

## 3. sigma_q outcome — no banked value, by design

**Outcome: KEEP, sigma_q = 0.0042 — and KEEP not BANK.** Under the doctrine the IRF trough is
not a target at any future regen either, so there is **no banked value**; banking the trough
fixed point 0.00799017 would encode the rejected doctrine. What IS recorded, and where
`[stated — all re-read this session]`:
- `dynare/au_pac.mod` L1066 comment: the old "OPEN: metric ambiguity" sentence replaced by the
  CLOSED paragraph — LR\*=0.3250% re-described as a **belief-internal consistency target**
  (live DC gain is exactly 0, so LR\* has no live counterpart); trough-matching rejected with
  the full arithmetic (0.00799017 / 1.90x / undefined under REGIME=1 / Leg D fail ~1.7x /
  kappa_w→606 / h-loading −14..−29% dominance); **Leg D admissible band
  sigma_q ∈ [0.004163, 0.004294]**. Verified against the ruling text: matches.
- `research/open project issues.md` §5.11 (full ruling record) and the §2 belief-regen rider
  (added this session): at any future regen, re-derive sigma_q from the regenerated companion's
  own sustained-gap inversion, never from a realised moment.

## 4. Stage-0 closures

`[stated — both files re-read]`
- `research/paper_rdp/PAPER_REPIN_BACKLOG_2026-06-19.md`: dated RETIRED/DO-NOT-WORK banner; supersession
  stated accurately (target markdown paper frozen at `35e1409` 2026-07-19, dims 373/80/553;
  live paper is `documentation/rdp/` at 405/92/657; per-section re-pin approach superseded by
  single-source `repin_irf.m`). Accurate.
- `research/MODEL_HISTORY_AND_FINDINGS.md`: orientation header now carries **no hardcoded IRF
  number** — pointers to `dynare/CURRENT_IRF_PINS.txt` and the current five-gate roster, plus a
  dated de-hardcoding note. Historical body untouched (the ~−0.34% figures further down are
  inside the dated historical log, which is the file's declared purpose). Accurate.
- `NEXT_STEPS_2026-07-25` reference sweep: only the deliberately-exempt
  `long_horizon_2026-07-25/{A2,A3,B3}` point-in-time reports still cite the old name. Correct.
- Recorded in the register as new §5.13.

## 5. Stage-2 outcome — the honest OOS headline

Register item 4.7 (u_gap externally evaluable) **closed as §5.12**: measured unemployment
(`u_meas_rep` ← ABS 6202 `A84423050A` minus full-history HP(1e5) NAIRU) is now the 11th
residual-replay observable, controlled by `eps_n_nm`, in the **production** forecast mode.

**Honest headline** `[stated — dynare/results_forecast_eval_mh.txt + D26_oos_results.txt
re-grepped]`: the model **loses to a random walk on measured unemployment by 5–8x RMSE at
h=1,2,4 in both schemes** (quarterly m/RW 6.08 / 7.58 / 5.29; annual 5.94 / 5.13). The
apparent h=8 win (0.90 quarterly / 0.89 annual) is an add-factor artefact that **reverses to a
loss (1.59 / 1.50) at rho_af=0**. There is no horizon with genuine unemployment forecast
skill. Root cause is structural: the replay-implied `eps_n_nm` sd is 0.0926 = **19.1x its
declared stderr** (max 39.3 s.d.) — the employment block cannot reconcile ABS unemployment
with the other ten observables. Legacy-4 comparability: same-panel A/B 5/16 → 6/16 beats-RW
(the old 12/16 was a different 127-obs/2024Q4 panel, not like-for-like).

Appendix G spot-check `[stated — full file read]`: u-columns cite measured-data benchmarks;
every 10-obs vs 11-obs and 127-obs vs 132-obs comparison is explicitly labelled (header
comment, §"comparability", table headers); the h=8 artefact and the constant-NAIRU sensitivity
(6.75/8.40/5.90/0.81) are reported; no unlabelled vintage mixing found.

**Still open from Stage-2** (now a §1 register item): `run_forecast.m` and
`forecast_currentvintage.m` (pre-existing splice bug) still publish URATE off the free-drifting
u_gap, and the published URATE fan draws `eps_n_nm` from its ~19x-too-narrow declared stderr.
Flagged, not fixed.

## 6. Gates and builds

- **BK gates NOT re-run by this verifier, and correctly so** `[stated]`: the last full battery
  ran on `au_pac.mod` blob `a301c53…`, and the working blob is still `a301c53…` (hash-object
  re-checked); no BK-relevant file (`.mod`, gate scripts) changed since. Battery numbers cited:
  R0 VAR max|eig| = **1.000000** PASS; R2 HYBRID **1.087599** ≤ 1.088043 PASS; R1 full-MCE
  **2.216785** ≤ 2.221267, n_exp = 11 = nsfwrd, PASS; GN sums 5/5 = 1.0 to max dev 1.1e-16;
  `repin_irf` pin diff = 0 lines; nominal probe 4/4, supply probe PASS; C21 fragility register
  byte-identical (its FAILs are the known pre-existing fragile channels, unchanged).
- **Leg D re-run independently this session** `[stated]`: PASS (numbers in §2 above).
- **RDP PDF rebuilt once via `documentation/rdp/build.sh`** `[stated]`: Build successful;
  fresh log `_build_logs/build_20260725T202711.log` grepped — **zero "undefined" hits** (no
  undefined references/citations). Remaining warnings are pre-existing overfull-hbox cosmetics.
- au_pac.mod working diff verified **comment-only** (sigma_q CLOSED paragraph + kappa_w
  ADJUDICATED-KEEP lines; 4 insertions / 1 deletion, no numeral changed) `[stated]`.

## 7. Register updates made this session (by the verifier)

In `research/open project issues.md`: Last-updated line → `e6cfa91`, tree-DIRTY, commit owed;
Current-status block → tonight's re-verified gate numbers + Tier-3-owed note; §1 rewritten
(tree not clean; owed items; scratch-file disposition; new open item for the un-migrated
forecast publishers; 0.3432 provenance item retained); §2 5206-vintage trigger gained the
explicit belief-regen riders (kappa_pi_belief Phase-2; sigma_q no-banked-value doctrine note +
Leg D band; kappa_w companion-only re-pin rule); §5.4 marked numbers-superseded-by-§5.12;
new §5.13 (Stage-0 closures). §5.11/§5.12 (written by earlier stages) verified accurate against
the ruling and the results files — no correction needed.

## 8. OWED / genuinely open

1. **Human commit** of the dirty tree (17 modified + untracked keepers: `forecast_obsmap.m`,
   `data/build_u_meas_rep_observable.m`, `stages012_2026-07-25/` deliverables; scratch debris
   `dynare/q1_kappa_w_*.m`, `dynare/s2_proof_oneorigin_u_obs.m`, `scratchpad/` — human's call,
   nothing reads them). Note: `dynare/estimation_data.mat` (10→11 fields) and
   `dynare/D26_oos_results.txt` are gitignored `[inferred from git status]` — the 11-field
   panel is reproducible via `build_u_meas_rep_observable.m`, which must be committed.
2. **Four-leg Tier-3** (`check_tier3_sync.sh`) on the clean tree at commit time — it
   git-mutates the tree, so it could not be run tonight; Leg D was verified standalone.
3. **Forecast publishers** (`run_forecast.m`, `forecast_currentvintage.m` + splice bug) and the
   too-tight URATE fan — §1 register item.
4. **0.3432 wage-slack anchor provenance** — reproduced by no checked-in results file
   (estimators span 0.0657–0.3220); survives the doctrine ruling; §1 register item.
5. CLAUDE.md still claims an R codebase `[stated — stale, per orchestrator context]`; not
   touched this session (out of scope).

**Ending state: tree dirty, as required. No commit, no push, no branch was made.**
