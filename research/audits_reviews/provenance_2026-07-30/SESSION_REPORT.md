# SESSION REPORT — Provenance guard, i_au forensics, forecast publication
**Final verifier pass. Written 2026-07-27 (repo clock). Deliverable directory `research/audits_reviews/provenance_2026-07-30/`.**

Everything below marked `[stated]` was re-measured by this verifier from the working tree, not
taken from the building agents' returns. `[inferred]` is a reasonable read. `[assumed-absent]`
flags something nothing in the repo addresses.

**THE TREE IS DIRTY AND WAS LEFT DIRTY. NOTHING WAS COMMITTED, STASHED, PUSHED OR BRANCHED.**

---

## 0. Headline

| Quantity | Value | Basis |
|---|---|---|
| Cited estimates with **no reproducing artefact** | **11** | `[stated]` `check_provenance.sh --audit` → `ABSENT-from-corpus total: 11 / 76`, re-run by this verifier |
| Untagged-estimate-claim backlog, pinned | 76 | `[stated]` `BACKLOG_NOW 76 / BACKLOG_PIN 76` |
| `@prov` tags live in `au_pac.mod` today | 0 | `[stated]` `EXEMPT_COUNT 0`, no `TAG_OK` lines on the real file |
| Estimator outputs newly force-tracked | 48 | `[stated]` `git diff --cached --name-only`, 48 `data/pac_blocks/**.txt` paths |
| Leg E verdict on the real file | `WARN`, rc=2 | `[stated]` reproduced verbatim by this verifier |

---

## 1. CONCURRENCY RULE — HELD. No violation.

`[stated]` The three owned paths were **not** edited by this workflow.

| Owned path | Staged by this workflow? | Worktree state | Owner |
|---|---|---|---|
| `dynare/au_pac.mod` | **NO** — `git diff --cached -- dynare/au_pac.mod` is **empty** | modified (+28/−6) | concurrent workflow |
| `research/open project issues.md` | **NO** — staged diff empty | modified (+397/−44) | concurrent workflow |
| `documentation/rdp/**` | **NO** — staged diff empty | 3 files modified | concurrent workflow |

Attribution evidence, beyond the empty staged diffs:

- `[stated]` The unstaged `au_pac.mod` hunks cite `research/sessions_archive/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md`
  and `research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md` — a **different** deliverable directory
  from this workflow's `research/audits_reviews/provenance_2026-07-30/`. They are `theta_nfa` / `nfa_reval` /
  `rho_s` comment corrections, i.e. exactly the "comment corrections" job the brief attributed to
  the concurrent workflow.
- `[stated]` This workflow's entire footprint is staged (`git add -f`): `.gitignore`,
  48 `data/pac_blocks/*.txt`, `dynare/aux/check_provenance.sh`,
  `dynare/aux/check_tier3_sync.sh`, `dynare/aux/provenance_backlog.txt`. Plus two unstaged
  edits it owns: `dynare/run_forecast.m` and `data/FORECASTING_DATA_UPDATE_GUIDE.md`.
- `[stated]` `dynare/check_bk.m` is also modified (+9) and **unstaged** — not this workflow's;
  `[inferred]` it belongs to the concurrent workflow's `rho_s` / A3141 scratch work.

`[stated]` The falsification tests were run against **copies** in the scratchpad via `--check-file`;
`au_pac.mod` was never the target of a write.

---

## 2. INDEPENDENT SPOT-CHECKS

### 2.1 Leg E runs and its verdict reproduces — CONFIRMED

`[stated]` `bash dynare/aux/check_provenance.sh` →

```
BACKLOG_NOW 76
BACKLOG_PIN 76
EXEMPT_COUNT 0
PROVENANCE GUARD: WARN  (untagged backlog unchanged at 76, all @prov tags OK)
RC=2
```

Identical to the builder's reported verdict.

### 2.2 Falsification genuinely fires — CONFIRMED by re-running, not by reading evidence

`[stated]` This verifier wrote its own perturbations (`VERIF_*`, distinct from the builder's
`zz_falsify_*`) against scratch copies. All four legs of the E1 contract plus the E2 ratchet fire:

| Probe | Perturbation | Result |
|---|---|---|
| V0 | unmodified copy | `WARN` rc=2 (no false positive) |
| V1 | `@prov` tag, value absent from artefact | `TAG_FAIL ... value 0.9999123 not found verbatim` **rc=1** |
| V2 | `@prov` → artefact on disk but **untracked** | `TAG_FAIL ... artefact not tracked by git (gitignore trap?)` **rc=1** |
| V3 | new **untagged** estimate claim | `NEW_UNTAGGED zz_verif_c`, `BACKLOG_NOW 77 / PIN 76` **rc=1** |
| V4 | tag value present in artefact but ≠ RHS literal | `TAG_FAIL ... tagged value 0.9730 != assignment RHS literal 0.5555` **rc=1** |

V2 is the load-bearing one: it is the exact defect class (`.gitignore` swallowing the evidence)
that motivated the session, and it fails hard. `[stated]` The V2 probe file was deleted afterwards;
`data/pac_blocks/VERIF_UNTRACKED_PROBE.txt` no longer exists.

### 2.3 The `.gitignore` inversion took — CONFIRMED, with one residual gap

`[stated]` `git check-ignore -v` on a sample of estimator outputs returns **NOT IGNORED**:
`results_okun_nairu.txt`, `m7_rer_horizon_lp_out.txt`, `results_cpi_phillips.txt`,
`results_financial.txt`. Tracked `.txt` under `data/pac_blocks/` went from 100 to **148**.

`[stated]` **Regression check on the two deleted negation blocks.** The inversion *removed*
four explicit per-file negations (`results_wage_phillips.txt`, `results_wage_phillips_constrained.txt`,
`results_comfx_news.txt`, `results_comfx_decay_test.txt`) on the grounds that the blanket rule
supersedes them. Verified individually: all four are still `tracked=YES`, `ignored=no`.
**No regression.** The `dynare/`-rooted COMFX negations were correctly retained (different
directory, not covered by the `data/pac_blocks/` rule).

> **FINDING F1 (residual gap, not a defect in what was built).** `[stated]` The inversion is
> **pattern-anchored**, not directory-anchored: only `results_*.txt`, `*_out.txt` and
> `REPRODUCTION_REPORT*.txt`. Measured — a new estimator output under `data/pac_blocks/` with any
> other name is **still silently gitignored**:
> ```
> summary_foo.txt        .gitignore:19:*.txt   data/pac_blocks/summary_foo.txt
> diag_bar.txt           .gitignore:19:*.txt   data/pac_blocks/diag_bar.txt
> phi_pc_profiles.txt    .gitignore:19:*.txt   data/pac_blocks/phi_pc_profiles.txt
> ```
> This matters now: the tree carries four untracked new estimators
> (`estimate_phi_pc_narrowing{,2,3}.m`, `export_phi_pc_profiles.m`). Their `results_*` outputs are
> captured; any differently-named output they emit is not. `[inferred]` The fix is to invert on the
> directory (`!data/pac_blocks/**/*.txt` plus explicit `*_log.txt` / `*.log` exclusions) rather than
> on three filename stems. Guard E1b would catch it at citation time, but only *after* someone
> writes a `@prov` tag.

### 2.4 `au_pac.mod` not edited by this workflow — CONFIRMED

See §1. `git diff --cached -- dynare/au_pac.mod` empty at verification time, including after the
concurrent workflow's live edits landed.

### 2.5 Forecast round publishes a baseline, no threshold weakened — CONFIRMED

`[stated]` Every hunk of `git diff -- dynare/run_forecast.m` read. Two `assert(...)` calls became
`warning(...)` calls; **all three numeric thresholds are byte-identical**:

- STOP-7 band `[0.67, 1.50]` — unchanged, same comparison `< 0.67 | > 1.50` at line 189.
- STOP-7 aggregate trigger `n_stop7_fail >= 2` — same predicate, consequence changed only.
- STOP-8 bound `11.63` — unchanged, same comparison `gdpg_raw_w1 > 11.63`.

**No bound was raised, loosened, or removed.** `[stated]` Nothing else numeric changed; the other
57 changed lines are the new `FAN PUBLICATION STATUS` front-matter block and comments.

`[stated]` Suppression is real, not cosmetic: at line 325 a failing series hits `continue` and its
P10/P50/P90 rows are never emitted.

`[stated]` `dynare/forecast_round.txt` (Jul 27 14:11) publishes:
- **Section 1 unconditional baseline** — all six series, T+1…T+12. Published.
- **Section 2 scenario** (100bp cuts) — published.
- **Section 3 fans** — CPI and cash rate published; GDP growth and unemployment suppressed
  individually with verbatim reasons in both the front matter and Section 3.

The front-matter block states explicitly: *"The baseline path (Section 1) is unaffected by any
suppression and is always published."*

### 2.6 The four gates cannot have been perturbed — CONFIRMED

`[stated]` The Leg E block in `check_tier3_sync.sh` contains exactly one occurrence of the string
"MATLAB", and it is the words *"MATLAB-free, no Dynare compile"* in a comment. Leg E shells out
only to `check_provenance.sh`, which is Python/git only. `[stated]` No gate pin artefact is
modified: `git status --porcelain` over `dynare/check_bk*.txt` and `dynare/aux/` shows only the
three new/modified provenance files. `[stated]` Full Tier-3 was **not** run (dirty tree) — see
owed items.

---

## 3. WHAT THE GUARD NOW CATCHES

`[stated]` Two arms, wired as **Leg E** of `dynare/aux/check_tier3_sync.sh`, read-only, no
clean-tree precondition, runs in ~0s.

**E1 — positive verification (hard FAIL).** A comment may assert an estimate only with an explicit
`// @prov <repo-relative-artefact> <value>` tag. Four predicates: artefact exists on disk (E1a);
artefact is **tracked by git** (E1b — the gitignore trap); value occurs verbatim in the artefact
(E1c); tagged value equals the assignment's RHS literal (E1d — catches a stale tag after a re-pin).

**E2 — the ratchet (hard FAIL on growth).** The **SET** of untagged estimate-marked parameter names
is pinned in `dynare/aux/provenance_backlog.txt`. Set-pinning rather than count-pinning closes the
fix-one-add-one loophole. `--repin` refuses to write a pin that is not a subset of the committed one
(`[stated]` builder tested this concretely; the design's own escape hatch is a hand edit, which is
visible in review).

**Why value-search is not a PASS criterion.** `[stated]` The design measured that 41 of 93 claims
carry ≤2 dp and `"0.40"` matches 12 unrelated tracked files. This verifier independently reproduced
the same pathology from the other direction: all 11 "absent" values collide with *something* in the
repo's IRF CSVs and RBA yield CSVs (`0.644` → `rba_f2_capital_market_yields.csv`; `0.4979` →
`irf_eps_q_us.csv`), and **none** of those collisions is an estimator reproducing the estimate. The
decision to require an author-supplied tag is vindicated by measurement, not preference.

### 3.1 What it found — the 11 unverifiable estimates

`[stated]` Cited in `au_pac.mod`, absent from every tracked artefact, present only as prose
re-citation in `research/` and `documentation/` (which the corpus deliberately excludes — prose
can never satisfy the guard):

| Parameter | Value | .mod line | Prose citations |
|---|---|---|---|
| `beta_u` | 0.644 | 1178 | 52 |
| `rho_s_belief` | 0.775 | 1161 | 43 |
| `w_pq_nmk` | 0.1849 | 1815 | 37 |
| `lambda_i` | 0.9576 | 1136 | 35 |
| `beta_i` | 0.0837 | 1177 | 22 |
| `lambda_w` | 0.4979 | 1228 | 13 |
| `b1_ih` | 0.2910 | 4273 | 12 |
| `omega_lb` | 0.5188 | 1867 | 11 |
| `theta_yed` | 0.4286 | 2119 | 10 |
| `rho_pop` | 0.5579 | 4381 | 10 |
| `n_c` | 0.081823 | 1798 | 2 |

`[inferred]` The prose-citation counts are the amplifier the design doc describes: `beta_u=0.644` is
asserted 52 times across the paper and research notes and reproducible from nothing. `[stated]`
Several of these (`lambda_w=0.4979`, `rho_pop=0.5579`, `b1_ih=0.2910`) were **produced by
estimation runs recorded in project memory in the last fortnight** — so the estimates are real; it
is the *artefact retention* that failed.

> **FINDING F2 (qualifies the denominator, not the headline).** `[stated]` The extractor's
> `EST_MARKER` regex alternative `IV` is case-insensitive and **not word-bounded**, so it matches
> the substring `iv` anywhere — `live`, `positive`, `derivative`, `activation`, `effective` all
> match. Measured: with a word-bounded, case-sensitive `\bIV\b`, the backlog is **28**, not 76;
> **48 of the 76 pinned names qualify only via this substring collision** (e.g. `lambda_i`, whose
> ⚠ **[SUPERSEDED — FINAL-VERIFIER CORRECTION 2026-07-27]** both figures in this paragraph are wrong.
> Measured post-fix: the backlog is **34**, not 28, and **42** (not 48) of the 76 pinned names
> qualified only via the collision. 48 is the count over *all* 890 assignment claims that lose the
> marker; 6 of those were tagged/exempt/classified and were never pinned. Inflation factor is
> **2.24×** (76/34), not ~2.7× (which was 76/28). See `research/model_build/ll_production/consolidate_2026-07-30/SESSION_REPORT.md` V-1.
> whole comment is `// live policy-rule rate persistence`). The direction of the error is
> conservative — over-inclusion means more parameters are ratcheted, never fewer — but it inflates
> the reported backlog ~2.7× and will cause spurious `NEW_UNTAGGED` FAILs on future parameters
> whose comments merely contain "live" or "positive". 5 of the 11 headline unverifiables
> (`lambda_i`, `rho_s_belief`, `beta_i`, `n_c`, `w_pq_nmk`) are in the loose-only set — though all
> 11 are, on inspection, genuine estimates, so **the headline count of 11 stands**.

> **FINDING F3 (minor, `--audit` reporting only).** `[stated]` `CORPUS_PREFIXES` is
> `data/pac_blocks/`, `dynare/aux/`, `dynare/paper_artifacts/`. It **omits ~30 tracked estimator
> outputs rooted at `dynare/`** (`m7_feer_diag_out.txt`, `a_comfx_activate_measure.txt`,
> `results_forecast_eval_mh.txt`, `CURRENT_IRF_PINS.txt`, …). `[stated]` This does **not** weaken
> E1: `check_tag()` resolves any repo-relative path and applies no corpus restriction, so a
> `@prov` tag pointing at `dynare/m7_feer_diag_out.txt` works today. The narrowness affects only
> `--audit`'s informational present-in-corpus probe. `[stated]` Verified it does not deflate the
> headline: none of the 11 is reproduced in those files (only coincidental digit collisions).

> **FINDING F4 (coverage, not defect).** `[stated]` There are **zero** `@prov` tags in
> `au_pac.mod` today. In production Leg E is currently a **pure ratchet**; the E1 arm has no live
> coverage and is exercised only synthetically. `[inferred]` The first real tag should be added as
> part of retiring the first backlog entry, so E1 gets a production exercise before it is relied on.

---

## 4. THE `i_au` FORENSIC VERDICT

**Verdict: DIAGNOSED AND CLOSED. The on-disk `i_au` is WRONG.** `[stated]` It is cash rate ÷ 16 —
a re-introduced double-`/4`. The pre-existing series (cash ÷ 4) was correct.

### 4.1 Root cause — verified at line level by this verifier

`[stated]` `data/build_from_manual.m:24`:

```matlab
i_au_raw       = M.au_cash_rate/16;   % cash /16 (build_dataset /4 then prepare /4 -- model scale)
```

against, **in the same file, ten lines later**:

```matlab
i_10y_raw      = M.au_10y/4;          % 10y annualised -> quarterly
```

`[stated]` And against `data/prepare_estimation_data.m:61`, the *other* builder, which states the
opposite convention explicitly:

```matlab
i_au_raw    = T_base.au_irate;   % column is ALREADY quarterly (cash/4, build_dataset.m);
                                 % extra /4 removed 2026-07-03 (deep-review M7.6 / Gotcha A)
```

`[stated]` `build_from_manual.m` was written 2026-07-01, one day **before** commit `0c89118`
(2026-07-03) retired the double-`/4` from `prepare_estimation_data.m`, and it is the builder that
actually wrote the on-disk file on 2026-07-25 20:07. The correction was applied to one builder and
not the other.

### 4.2 Wrongness is settled four ways

`[stated]` (i) `i_au × 16` reproduces the RBA F1.1 cash target exactly (min 0.10, max 7.50,
mean 4.03 % p.a.). (ii) Purely internal: `i_10y` in the same file is on `/4`, so the file implies a
3.81 pp 10y–cash spread. (iii) The discrepancy decomposes exactly — 0.5049 × 0.98149 / 4 = 0.123888
vs measured sd 0.123850 (0.03 %), a pure scalar 4. (iv) The manual CSV's 2026Q1 cash 3.796667 / 16
= 0.2372917 = the measured last value to 6 dp.

`[stated]` Level-vs-change is **refuted** (ar1 = 0.9810, sd(diff) = 0.0242 — it is a level).
A sample-window story is **refuted** (both panels start 1993Q2).

`[stated]` The requested `git show` was impossible: `estimation_data.mat` is gitignored
(`.gitignore:47:*.mat`), verified. The comparison was reconstructed from the builders, the tracked
raw CSVs, and the committed report. `[inferred]` This is itself an instance of the session's core
defect class — the evidence layer was not retained.

### 4.3 Blast radius — at-risk parameters

**Committed structural model parameters at risk: ZERO.** `[stated]` Verified by this verifier:
`grep -rn --include='*.m' "i_au" data/` returns only the two builders themselves,
`prepare_l2_data_extras.m` (which reads `T_base.au_irate` from `dataset.csv`, **not**
`estimation_data.mat`), and `make_rdp_decompositions.m` (which reads `L2.i_au_trend`, a different
object). **No estimator reads `i_au` from `estimation_data.mat`.** The two cash-rate estimators
read `dataset.csv`.

**At-risk artefacts — the residual-replay family. REAL.** `[stated]` `dynare/forecast_obsmap.m:23`
maps `'i_au' -> 'eps_i'`, so every consumer of the replay path inherits the scale error:

- `dynare/run_forecast.m` (all three modes) and `dynare/forecast_round.txt`
- `dynare/D26_oos_harness.m` — OOS calibration rows, i.e. the `c_i = 1.1647` cash-rate fan
  calibration currently published in `forecast_round.txt`
- `run_ops_layer` / the OPS artefacts
- `dynare/results_forecast_eval_mh.csv` — the yardstick STOP-7 tests against

`[stated]` These artefacts were regenerated *after* the bad build, so they carry the error.
`[inferred]` The published cash-rate fan in today's `forecast_round.txt` is therefore built on a
mis-scaled `eps_i` replay and should not be quoted until the rebuild lands.

**Recommendation: FIX-AND-REGENERATE.** `[inferred]` One-line change at
`data/build_from_manual.m:24` (`/16` → `/4`), rebuild `estimation_data.mat`, re-run the
residual-replay family. `[stated]` A ratified detector already exists and simply was never pointed
at this file: `forecast_currentvintage.m:122-126`'s units guard **fails** on the current file
(0.7975 vs `i_ss` 1.0491) and **passes** on the ×4 correction (0.0426).

> **FINDING F5.** `[assumed-absent]` Nothing in the repo runs the `forecast_currentvintage.m`
> units guard against `estimation_data.mat` at build time. `[inferred]` Wiring it into
> `build_from_manual.m` as a post-write assertion would have caught this on 2026-07-25 and is
> cheaper than any of the four forensic routes used to diagnose it after the fact.

---

## 5. WHAT THE FORECAST ROUND NOW PUBLISHES

`[stated]` Fan **publication** is now separated from fan **acceptance**. Previously a single failing
fan threw a fatal `assert` before the report-writing section ever ran, so `dynare/forecast_round.txt`
sat as a stale artefact (Jul 26 20:39) that predated the hard-stop code and had never been produced
by it. The round now always completes (exit 0) and always writes the report.

This round (`dynare/forecast_round.txt`, Jul 27 14:11):

| Item | Status |
|---|---|
| Section 1 — unconditional baseline (6 series, T+1…T+12) | **PUBLISHED** |
| Section 2 — 100bp-cut scenario | **PUBLISHED** |
| CPI inflation fan | **PUBLISHED** (STOP-7 ratios 0.73 / 0.91 / 1.11 / 1.30, PASS) |
| Cash rate fan | **PUBLISHED** (1.33 / 1.08 / 0.86 / 0.93, PASS) — but see §4.3 |
| Real GDP growth fan | **SUPPRESSED** — raw 80% width 13.18 pp > 11.63 pp (STOP-8); also no OOS row |
| Unemployment rate fan | **SUPPRESSED** — ratios 1.17 / 0.84 / 0.87 / **2.47**, outside [0.67, 1.50] (STOP-7) |

`[stated]` Suppressions are disclosed twice — an unmissable front-matter block above Section 1, and
per-series in Section 3 — and the code emits an explicit
*"NO DENSITY FAN IS PUBLISHED THIS ROUND"* line if all four ever fail together.

> **FINDING F6 (disclosure gap, from §4).** `[inferred]` The published cash-rate fan's calibration
> `c_i = 1.1647` derives from the OOS harness, which sits inside the `i_au` blast radius. The report
> discloses fan *acceptance* honestly but says nothing about the *input scale defect*. Until the
> rebuild lands, the cash-rate fan should carry a caveat or be suppressed.

---

## 6. WHAT WAS LEFT DIRTY

`[stated]` Staged (`git add -f`, **not committed**): `.gitignore`; 48 `data/pac_blocks/**.txt`;
`dynare/aux/check_provenance.sh`; `dynare/aux/check_tier3_sync.sh`;
`dynare/aux/provenance_backlog.txt`.

`[stated]` Unstaged, owned by this workflow: `dynare/run_forecast.m`;
`data/FORECASTING_DATA_UPDATE_GUIDE.md`; `dynare/forecast_round.txt` (regenerated).

`[stated]` Unstaged, owned by the **concurrent** workflow — do not sweep:
`dynare/au_pac.mod`; `research/open project issues.md`; `documentation/rdp/**`; `dynare/check_bk.m`.

⚠ `[stated]` **A bare `git add -A` would sweep the concurrent workflow's in-flight edits plus
untracked scratch.** Scratch this verifier created lives only in the session scratchpad
(`.../scratchpad/VERIF_falsify.mod`, `V1.mod`…`V4.mod`) — **outside the repo**, nothing to clean.
Pre-existing untracked repo scratch (not this session's): `dynare/*_SCRATCH.{m,mod}`,
`dynare/*_m7fixa.*`, `dynare/b4_phi_pc_mindist.m`, `data/pac_blocks/estimate_phi_pc_narrowing*.m`.

---

## 7. OWED ITEMS

1. **Full Tier-3 was not run** (`[stated]`, dirty tree). Leg E verified standalone. Owed: run
   `check_tier3_sync.sh` at commit time and confirm A–E all report, with the four gates
   (VAR 1.000000; HYBRID 1.087599 ≤ 1.088043; full-MCE 2.216785 ≤ 2.221267; GN 1.11e-16).
2. **F1** — widen the `.gitignore` inversion from three filename stems to the directory.
3. **F2** — word-bound `EST_MARKER`'s `IV` alternative (`\bIV\b`, case-sensitive), then `--repin`.
   Expect the backlog to fall 76 → ~28. This is a *correction*, not a ratchet win; note it as such
   in the pin file so it is not read as progress.
4. **F3** — add `dynare/` (or an explicit artefact list) to `CORPUS_PREFIXES`.
5. **F4** — add the first real `@prov` tag so E1 gets production exercise.
6. **`i_au` FIX-AND-REGENERATE** — `build_from_manual.m:24` `/16` → `/4`; rebuild
   `estimation_data.mat`; re-run `D26_oos_harness`, `run_ops_layer`, `run_forecast`. **F5**: wire
   the `forecast_currentvintage.m:122-126` units guard in as a post-write assertion.
7. **F6** — caveat or suppress the cash-rate fan until (6) lands.
8. `[stated]` **Date-stamp inconsistency**: `provenance_backlog.txt` says *"Repinned 2026-07-27"*
   (repo clock) while the deliverable directory and the in-code comments say 2026-07-30. Cosmetic;
   pick one before committing.
9. `[assumed-absent]` `estimation_data.mat` is gitignored, so `git show` cannot reconstruct a data
   vintage. Consider a tracked checksum/summary sidecar — the same defect class this session's
   guard exists to prevent, one layer down.

---

# REGISTER UPDATES OWED

> Recorded here rather than applied. **The concurrent workflow owns
> `research/open project issues.md`** and this workflow did not touch it. Apply in one pass.

**R1 — NEW SECTION: Provenance guard (Leg E) landed, uncommitted.**
`dynare/aux/check_provenance.sh` + `provenance_backlog.txt`, wired as Leg E of
`check_tier3_sync.sh`. E1 = hard FAIL on any broken `@prov` tag (artefact missing / **untracked** /
value not verbatim / value ≠ RHS literal). E2 = set-pinned ratchet on untagged estimate claims.
Read-only, no compile, no clean-tree precondition, ~0s. Current verdict `WARN` rc=2 at 76/76.
Independently falsified 4/4 by the final verifier (value-absent, untracked-artefact, new-untagged,
stale-tag — all rc=1) plus a clean-baseline no-false-positive check.

**R2 — HEADLINE: 11 cited estimates have no reproducing artefact.**
`beta_u` 0.644 (52 prose citations), `rho_s_belief` 0.775 (43), `w_pq_nmk` 0.1849 (37),
`lambda_i` 0.9576 (35), `beta_i` 0.0837 (22), `lambda_w` 0.4979 (13), `b1_ih` 0.2910 (12),
`omega_lb` 0.5188 (11), `theta_yed` 0.4286 (10), `rho_pop` 0.5579 (10), `n_c` 0.081823 (2).
Reproducible from nothing; cited only as prose. The guard's corpus excludes `research/` and
`documentation/` by design, so prose can never close these.

**R3 — `.gitignore` inversion: estimator outputs are evidence.** `*.txt` blanket exclusion
overridden for `data/pac_blocks/results_*.txt`, `*_out.txt`, `REPRODUCTION_REPORT*.txt`.
48 files / ~82 KiB newly force-tracked (100 → 148 tracked `.txt` under `data/pac_blocks/`).
Two reactive per-file negation blocks (wage-Phillips 2026-07-26, COMFX 2026-07-27) retired as
redundant — **verified all four files remain tracked and un-ignored**. `dynare/`-rooted COMFX
negations retained (different directory).
**Residual gap (F1):** the rule is pattern-anchored, so a differently-named estimator output under
`data/pac_blocks/` is still silently ignored (measured: `summary_foo.txt`, `diag_bar.txt`,
`phi_pc_profiles.txt` all hit `.gitignore:19`). Widen to the directory.

**R4 — CORRECTION owed to the backlog figure (F2).** `EST_MARKER`'s `IV` alternative is
case-insensitive and unbounded, matching the substring `iv` in `live` / `positive` / `derivative` /
`activation`. 48 of the 76 pinned names qualify **only** via this collision; a word-bounded
`\bIV\b` gives 28. The headline 11 is unaffected (all 11 are genuine estimates). When fixed, record
the 76 → ~28 drop as a **measurement correction, not a ratchet win**.
⚠ **[SUPERSEDED — FINAL-VERIFIER CORRECTION 2026-07-27]** measured post-fix: **42** of 76 (not 48),
and the corrected backlog is **34** (not 28). The recommendation itself — record it as a measurement
correction, not a ratchet win — was carried out and stands.

**R5 — `i_au` DATA DEFECT: DIAGNOSED AND CLOSED (fix not yet applied).**
On-disk `i_au` in `estimation_data.mat` is cash ÷ 16 — a re-introduced double-`/4`. Root cause
`data/build_from_manual.m:24`, written 2026-07-01, one day before `0c89118` (2026-07-03) retired
that convention from `prepare_estimation_data.m`; the fix was applied to one builder only, and
`build_from_manual.m` is the builder that wrote the file on 2026-07-25 20:07. Settled four ways,
including one purely internal (`i_10y` in the same file is on `/4`).
**Blast radius on committed structural parameters: ZERO** (verified — no estimator reads `i_au`
from `estimation_data.mat`; the two cash-rate estimators read `dataset.csv`).
**Blast radius on the residual-replay family: REAL** — `forecast_obsmap.m:23` (`i_au`→`eps_i`),
`run_forecast`, `D26_oos_harness`, `run_ops_layer`, `results_forecast_eval_mh.csv`.
**Action: FIX-AND-REGENERATE**, and wire `forecast_currentvintage.m:122-126`'s units guard
(fails 0.7975 vs `i_ss` 1.0491 today; passes 0.0426 corrected) in as a post-write assertion.

**R6 — Forecast publication separated from fan acceptance.** `run_forecast.m`'s STOP-8 and
aggregate STOP-7 `assert`s became `warning`s; **all thresholds byte-identical and verified
unchanged** (`[0.67,1.50]`, `n_stop7_fail>=2`, `11.63`). Failing fans are suppressed individually;
the baseline always publishes. `dynare/forecast_round.txt` (previously a stale Jul 26 artefact that
predated the hard-stop code) now regenerates: baseline + scenario + CPI and cash-rate fans
published; GDP-growth (STOP-8, 13.18 pp > 11.63 pp) and unemployment (STOP-7, ratio 2.47 at h=8)
suppressed with verbatim disclosure in new front matter.
**Caveat owed (F6):** the published cash-rate fan's `c_i = 1.1647` comes from the OOS harness,
which is inside the `i_au` blast radius. Caveat or suppress until R5 lands.

**R7 — Concurrency rule held.** This workflow edited none of `dynare/au_pac.mod`,
`research/open project issues.md`, `documentation/rdp/**`. Verified: staged diff empty on all three
at every checkpoint, including after the concurrent workflow's `theta_nfa` / `rho_s` comment
corrections landed mid-session. Falsification ran on scratchpad copies via `--check-file`; the real
`.mod` was never a write target.

**R8 — Tree left dirty, nothing committed.** Staged: `.gitignore`, 48 `data/pac_blocks/**.txt`,
3 `dynare/aux/` files. Unstaged (ours): `run_forecast.m`, `FORECASTING_DATA_UPDATE_GUIDE.md`,
`forecast_round.txt`. Unstaged (concurrent workflow's — do not sweep): `au_pac.mod`, the register,
`documentation/rdp/**`, `dynare/check_bk.m`. ⚠ **Do not `git add -A`.** Full Tier-3 owed at commit
time.
