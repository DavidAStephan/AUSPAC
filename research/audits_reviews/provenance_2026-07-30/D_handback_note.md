# D — Provenance-Guard: Build Handback Note

**Builder:** provenance-guard implementer subagent. **Date:** 2026-07-27 (deliverable dir
2026-07-30 per orchestrator spec). **No commit performed** (out of scope, per standing hard
rule). Everything below is STAGED (`git add -f`), not committed.

`dynare/au_pac.mod`, `research/open project issues.md`, `documentation/rdp/**` were read-only
throughout — confirmed via `git diff --stat -- dynare/au_pac.mod` (empty) at start and end.

## 1. What changed (staged, uncommitted)

| Path | Status | What |
|---|---|---|
| `.gitignore` | M | Inverted the `*.txt` blanket exclusion for `data/pac_blocks/results_*.txt` / `*_out.txt` / `REPRODUCTION_REPORT*.txt`; removed two now-redundant per-file negation blocks (wage-Phillips, COMFX `data/pac_blocks/` entries — kept the `dynare/`-rooted COMFX negations, different directory); added a force-track negation for the new pin file. |
| `data/pac_blocks/*.txt` (48 files) | A | Newly trackable estimator outputs, force-added by explicit path. **83,724 bytes total**, largest 13,580 B (`results_cpi_erpt_timing.txt`), none >256 KiB. |
| `dynare/aux/check_provenance.sh` | A | New checker: `@prov` tag verification (E1) + set-pinned untagged-claim ratchet (E2). Modes: default check, `--repin`, `--check-file F`, `--audit`. `bash -n` clean. |
| `dynare/aux/check_tier3_sync.sh` | M | Leg E block inserted after Leg D (no precondition added — Leg E remains read-only/standalone-runnable on a dirty tree); `RUNTIME_LEGE` summary line + guidance text added. `bash -n` clean. |
| `dynare/aux/provenance_backlog.txt` | A | Ratchet pin, bootstrapped at **N=76** (measured live count — see §3 for why this differs slightly from the design doc's illustrative N=78). |

## 2. Newly-trackable artefacts (Requirement 1)

48 files / 83,724 bytes (~82 KiB). Verified: `git check-ignore -v` on
`data/pac_blocks/m7_rer_horizon_lp_out.txt` and `results_cpi_erpt_timing.txt` etc. now returns
nothing (not ignored); `data/trend_series.txt`, `data/l2_data_layer.txt`,
`data/abs_rba/download_supply_log.txt` (generated layers/logs) remain ignored — the negation is
anchored on `data/pac_blocks/`, not `data/`. No file >256 KiB. Full list: `git diff --cached
--name-only --diff-filter=A -- data/pac_blocks`.

## 3. Live audit numbers vs. the design doc's illustrative numbers

The design doc (§2.2/§2.4) measured 93 total / 15 suppressed / 78 retained / 12 unverifiable on
2026-07-27. This build's own extraction (same methodology: single physical line, TRAILING
comment only, for the estimate-marker/classification decision — see script header for why the
`@prov`-tag lookup uses a wider "attached contiguous comment block" while classification does
not) measures, on the current `au_pac.mod`:

- **93 total single-line `param = value; // ...marker...` claims** (matches design exactly)
- **17 suppressed** by the classification keyword filter (IMPOSED/CALIBRAT/UNIDENTIFIED/PINNED/
  NORMALISAT/TARGET) — design measured 15; small drift, both are real spot-checked correct
  (`sigma_q`, `alpha_s_pi`, `rho_rp_com` all correctly suppressed in this build's list too)
- **76 genuine untagged estimate claims** — the backlog pinned in `provenance_backlog.txt`
- **11 of the 76 are unverifiable against ANY tracked artefact** (data/pac_blocks/, dynare/aux/,
  dynare/paper_artifacts/ — research/ and documentation/ excluded by design) — see §4.
- **0 `@prov` tags exist anywhere in `au_pac.mod` today** (expected — the tag contract is new;
  this build did not, and was told not to, add any tags to the owned file).

Full breakdown, including the value-presence-in-corpus probe for all 76 (with the false-positive
risk cases like `a2_i=0.0` matching 141 unrelated files, exactly the failure mode §2.2 of the
design doc warns about): `research/audits_reviews/provenance_2026-07-30/B_first_audit.txt`.

## 4. The 11 unverifiable claims — the backlog handoff for the owning workflow

These 76-backlog parameters have NO tracked artefact (anywhere under `data/pac_blocks/`,
`dynare/aux/`, `dynare/paper_artifacts/` — post-inversion, 161 files) containing their literal
value. **Do not add `@prov` tags to `au_pac.mod` yourselves until the concurrent workflow
releases the file** — this list is the backlog for that future edit, not an instruction to us:

| Param | Value | au_pac.mod line | Cited in research/documentation |
|---|---|---|---|
| `lambda_i` | 0.9576 | 1136 | 35 files |
| `rho_s_belief` | 0.775 | 1161 | 43 files |
| `beta_i` | 0.0837 | 1177 | 22 files |
| `beta_u` | 0.644 | 1178 | 52 files |
| `lambda_w` | 0.4979 | 1228 | 13 files |
| `n_c` | 0.081823 | 1777 | 2 files |
| `w_pq_nmk` | 0.1849 | 1794 | 37 files |
| `omega_lb` | 0.5188 | 1846 | 11 files |
| `theta_yed` | 0.4286 | 2098 | 10 files |
| `b1_ih` | 0.2910 | 4251 | 12 files |
| `rho_pop` | 0.5579 | 4359 | 10 files |

Note on `lambda_w`: `data/pac_blocks/results_wage_phillips.txt` (the file this whole design
project is named after) exists, is tracked, and is even the FIRST corpus file the checker would
look in — but it records a robustness-subsample fit (`lambda_w = -0.1043`), not the corrected
0.4979 the project actually uses per memory (`lambda_w->0.4979 (dln_prod bug fixed)`, 2026-07-23
fix fleet). The tracked artefact existing is not sufficient; it has to be the RIGHT artefact
recording the RIGHT value — this is exactly the "genuinely reproduced," not merely
"file-exists," standard the guard enforces.

## 5. Falsification results (Requirement 4)

All 8 tests (F1–F4, F3b supplementary, F5–F7) run via `--check-file` against a scratch copy;
`dynare/au_pac.mod` never touched. F1/F2(pre-fix)/F3/F3b/F4 → FAIL (rc=1) as required.
F2(post-fix)/F5/F6/F7 → WARN (rc=2, mapped to PASS by the Leg E wrapper) as required, with F7
byte-identical to F6 (line-number insensitivity confirmed). Full transcript with exact commands,
injected lines, and observed stdout: `research/audits_reviews/provenance_2026-07-30/C_falsification_evidence.txt`.

## 6. Gate semantics confirmed (Requirement 5)

- `dynare/aux/check_provenance.sh` (no args) on the real `au_pac.mod`: `BACKLOG_NOW 76`,
  `BACKLOG_PIN 76`, exit **2** (WARN — backlog unchanged, gate still passes; matches design).
- Injecting a new untagged claim (F4): `NEW_UNTAGGED`, exit **1** (FAIL — ratchet fires on
  genuinely new debt; matches design).
- `--repin` refuses to write if the current set is not a subset of the committed pin — tested
  concretely: appended one new untagged claim (`zz_repin_probe = 0.5555; // ESTIMATED, OLS,
  t=3.0`) to a scratch copy and ran `--repin --check-file` against it. Result: `REPIN REFUSED:
  ... 1 name(s) would be NEW relative to the committed pin: zz_repin_probe`, exit **1**, and
  the real `provenance_backlog.txt` (still `BACKLOG_COUNT 76`) was left untouched. The initial
  bootstrap (empty pin file → 76) is the one case allowed to grow, by construction (no pin
  existed yet to violate).
- Leg E wiring verified via a standalone harness reproducing the exact embedded bash block
  (not by running the full `check_tier3_sync.sh`, per the explicit instruction not to run full
  Tier-3 against a dirty tree): both the default path (WARN → `log_ok "... PASS (with WARN)"`)
  and `AUSPAC_LEGE=0` (skip) behave as designed. Elapsed time: 0s (well under 1s, no Dynare/
  MATLAB invoked).

## 6b. Unplanned live validation: the concurrent workflow edited `au_pac.mod` mid-build

Partway through this build, `git diff --stat -- dynare/au_pac.mod` (previously empty every time
it was checked) started showing a real, unstaged diff (`nfa_reval`/`theta_nfa`/`eps_s` comment
edits, referencing `research/sessions_archive/session_2026-07-30/...`). This was **not** made by this session —
confirmed by `git diff --cached --stat -- dynare/au_pac.mod` staying empty throughout (we never
`git add`ed it) — it is the concurrent workflow that owns the file, editing live as expected per
the task's standing warning. Re-running `check_provenance.sh` (no args) against the file
immediately after showed **`BACKLOG_NOW 76` / `BACKLOG_PIN 76`, exit 2, unchanged** — the
concurrent edits were comment-only prose around existing multi-line equation blocks and did not
touch any bare `param = value;` line, so the guard correctly stayed silent. This is a live,
non-synthetic instance of design measure §4.6.5 ("comment-only edits are inert") firing
correctly under real concurrent editing, not just the constructed F-tests.

## 7. Not done / explicitly out of scope

- No `@prov` tags added to `au_pac.mod` (owned by the concurrent workflow; Requirement 3 is
  READ-ONLY by design).
- No commit (hard rule).
- Full `check_tier3_sync.sh` (Legs A–D + Leg E together) NOT run — tree is dirty outside
  `au_pac.mod`, and the task instruction says not to. Leg E was verified standalone (§6) and via
  every mode of `check_provenance.sh` directly, which is the entirety of what Leg E does (it
  makes no Dynare calls and mutates nothing).
