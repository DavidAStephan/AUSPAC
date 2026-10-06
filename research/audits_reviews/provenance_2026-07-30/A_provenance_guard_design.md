# A — Provenance-Guard Design (Tier-3 Leg E)

**Author:** provenance-guard designer subagent
**Date:** 2026-07-27 (deliverable dir dated 2026-07-30 per orchestrator spec)
**Repo state:** HEAD `66d4aed` on `main`, tree carries uncommitted work from prior sessions.
**Scope:** design only. **Nothing in this document has been implemented.** No file outside
`research/audits_reviews/provenance_2026-07-30/` was created or modified by this agent.

**Paths owned by a concurrent workflow and NOT touched:** `research/open project issues.md`,
`documentation/rdp/**`, `dynare/au_pac.mod`. All three were read only.

---

## 0. Executive summary

The defect class is: *a number asserted in a comment or the register, cited as an estimate, with no
checked-in artefact reproducing it.* The orchestrator supplied seven instances in ~one week. This
document verifies the proposed mechanical root cause, measures the true size of the problem, and
specifies a guard.

Three measured findings shaped the design and are worth stating up front, because two of them
**contradict the obvious design**:

1. **The root cause is confirmed** — `.gitignore:19-20` excludes `*.txt` and `dynare/*.txt`
   wholesale. 46 of 131 `results_*.txt` estimator outputs under `data/pac_blocks/` are currently
   untracked. Inverting it costs **82 KiB across 48 small text files** — no junk risk. (§1)

2. **Value-presence matching is not a sound verification primitive.** 41 of 93 candidate claims
   carry ≤2 decimal places; the literal string `0.40` appears in 12 tracked artefacts. A checker
   that "verifies" a claim by finding its value somewhere in the corpus would **false-PASS roughly
   half the backlog**. This kills the naive design and forces an explicit-tag contract. (§2.2)

3. **Prose re-citation is the amplifier, not the evidence.** Every one of the 12 residual
   unreproduced values appears in **13 to 68** `research/*.md` and `documentation/*` files, and in
   **zero** estimator-output artefacts. Narrative documents cite each other and manufacture
   apparent corroboration. The verification corpus must therefore **exclude** `research/` and
   `documentation/`. This is precisely the mechanism by which the false ESAT-BVAR attribution to
   0.3432 survived 34 days and by which the 91.5% FEER share went stale. (§2.3)

Design in one line: **the `.gitignore` inversion makes provenance possible; an explicit `@prov` tag
makes it checkable; a set-pinned ratchet makes the existing backlog visible and monotonically
shrinking instead of invisible.**

---

## 1. Verification of the stated root cause

All four orchestrator claims were checked directly. All four hold.

### 1.1 `.gitignore:19-20` — confirmed

```
    18	*.log
    19	*.txt
    20	dynare/*.txt
```

`*.txt` at line 19 is repo-wide. Estimator outputs are `.txt`. They are therefore untracked by
default, and only become tracked when somebody notices and adds a force-track negation by hand.

The file already carries **four separate ad-hoc negation blocks** added reactively as each incident
was discovered — `.gitignore:49-53` (PV hashes, kappa_w cache), `:55-61` (wage-Phillips, added
2026-07-26), `:63-80` (COMFX + m7 outputs, added 2026-07-27). The 2026-07-27 block's own comment
concedes the point:

> *"the repo already force-tracks 99 `results_*` siblings under `data/pac_blocks/`, so this is a
> convention gap, not a policy choice."*

That is the argument for inversion, already written into the repo by a previous session, and acted
on only for the two files that session happened to need.

### 1.2 `results_wage_phillips_constrained.txt` — confirmed untracked until 2026-07-26

```
first commit adding it: 1207ab2  2026-07-26
  "fix(wage+fx+forecast): solve the 0.3432 provenance gap; ..."
```

[stated] The file that is the true source of the 0.3432 wage-slack anchor was not in the repository
until the investigation that went looking for it. For the ~57 days between the estimator run
(`3829d8b`, 2026-05-30) and 2026-07-26, the number existed in the model with no checked-in source —
which is exactly the window in which it was misattributed to an ESAT-BVAR created 34 days after it.

### 1.3 `m7_rer_horizon_lp_out.txt` — confirmed gitignored *today*

```
$ git check-ignore -v data/pac_blocks/m7_rer_horizon_lp_out.txt
.gitignore:19:*.txt	data/pac_blocks/m7_rer_horizon_lp_out.txt

$ git ls-files --error-unmatch data/pac_blocks/m7_rer_horizon_lp_out.txt
error: pathspec ... did not match any file(s) known to git
```

On disk (11,478 B, mtime 2026-07-26 18:18), ignored, untracked. Meanwhile
`dynare/m7_model_vs_data.m` (5,313 B) hard-codes **102 numbers transcribed from it** — six arrays
of 17 horizons each:

```matlab
bs_f  = [0.2030 0.1947 0.0385 ... -0.0328];   % 17 values
ses_f = [0.0799 0.0761 0.0783 ... 0.0516];    % 17
bp_f  = [1.0076 1.5270 1.5793 ... 0.3287];    % 17
bs_i, ses_i, bp_i                              % 17 each
```

Its own header says: *"Writes m7_model_vs_data_out.txt (gitignored)."* [stated] The *output* was
force-tracked at `.gitignore:74`; the *input LP estimates* were not. This is the identical defect,
live and uncorrected at HEAD, on the same M7 object whose "9.2 sigma" claim was already withdrawn
once (orchestrator instance 3).

### 1.4 `results_comfx_news.txt` — confirmed, needed a negation last week

```
added: 21cbf1b  2026-07-27  "fix(forecast+fx): ... retract false NFA claims; ..."
negation at .gitignore:68
```

Third reactive negation block in eight days.

### 1.5 Scale of the tracked/untracked gap

| Measure | Count |
|---|---|
| `results_*.txt` on disk under `data/pac_blocks/` | 131 |
| …of which tracked | 85 |
| …**untracked** | **46** |
| Other estimator `.txt` on disk in that dir | 1 (`m7_rer_horizon_lp_out.txt`) |

---

## 2. Measured size and shape of the claim backlog

`dynare/au_pac.mod` is 4,653 lines.

### 2.1 Raw marker counts (whole file)

| Marker | Lines |
|---|---|
| `t = <number>` | 62 |
| `estimated` | 26 |
| `OLS` | 21 |
| `HAC` | 9 |
| `se` (word) | 8 |
| `R2` / `R^2` | 5 |
| comment lines carrying any estimate marker | **244** |
| comment lines naming a `results_*.txt` artefact | **1** |

That last row is the whole problem in one number: **244 estimate-flavoured comment lines, one
artefact citation.** (The single citation is line 51, the COMFX Phase-A block added 2026-07-26.)

### 2.2 Structured extraction, and why value-matching fails

Restricting to the tractable, deterministic form — a single-line assignment
`param = value;  // comment` whose comment carries an estimate marker — yields **93** claims.

Testing each value against the 113 tracked `.txt` artefacts under `data/pac_blocks/`,
`dynare/aux/`, `dynare/paper_artifacts/`:

| Result | Count |
|---|---|
| value string present somewhere in tracked corpus | 77 |
| value **absent** | 16 |

Then re-running with the 48 files the `.gitignore` inversion would capture added to the corpus:

| Result | Count |
|---|---|
| value absent, **before** inversion | 16 |
| value absent, **after** inversion | **12** |

So the inversion alone retroactively grounds 4 claims. Modest — its real value is prospective.

**But the 77 "found" are not verified.** False-positive probe:

| Value | Tracked files containing that literal string |
|---|---|
| `0.40` | **12** |
| `1.04` | 8 |
| `0.099` | 4 |
| `0.644` | 0 |

And **41 of 93 claims have ≤2 decimal places.** A guard whose PASS criterion is "the value appears
somewhere in the corpus" would pass `g_lambdaN = 0.40` because `0.40` occurs in twelve unrelated
files. That is a guard that certifies provenance it has not established — the same epistemic error
as the defect it is meant to catch, now automated and wearing a green tick.

**Design consequence: value-presence is used only as a NEGATIVE signal (absence ⇒ definitely
unreproduced), never as a positive PASS. Positive verification requires an author-supplied,
machine-checkable tag naming the specific artefact.** (§3)

### 2.3 Where the unreproduced values actually live

The 12 residual values were searched across the whole tree (excluding `.git/`, `.claude/`):

| Value | Param | Files containing it | First hits |
|---|---|---|---|
| `0.1849` | `w_pq_nmk` | **68** | `research/audits_reviews/AUDIT_INDUSTRY_PAC_STRUCTURE_2026-07-04.md`, `research/audits_reviews/AUSPAC_DEEP_REVIEW_2026-07-03.md` |
| `0.9576` | `lambda_i` | 49 | `research/model_build/expectations_pac/EXPECTATIONS_MCE_INVESTIGATION_2026-06-22.md` |
| `0.0837` | `beta_i` | 43 | `research/comparators/AU_DOMESTIC_MODELS_GAP_AUDIT_2026-06-23.md` |
| `0.2910` | `b1_ih` | 23 | `research/sessions_archive/NEXT_STEPS_2026-07-24.md` |
| `0.5579` | `rho_pop` | 21 | `research/sessions_archive/NEXT_STEPS_2026-07-24.md` |
| `0.4979` | `lambda_w` | 21 | `research/sessions_archive/NEXT_STEPS_2026-07-24.md`, `research/open project issues.md` |
| `0.5188` | `omega_lb` | 20 | `documentation/rdp/_inventory/...` |
| `0.4286` | `theta_yed` | 19 | `research/ECBMC_W1_W5_...md` |
| `0.6057` | `w_pq_nm` | 13 | `documentation/AUSPAC_WORKING_PAPER.md` |
| `0.081823` | `n_c` | 10 | `research/blocks/fiscal/NONMARKET_DEMAND_DETERMINED_SCOPING_2026-06-24.md` |

[stated] Each of these is heavily cited in narrative documents and reproduced by **no** estimator
artefact. `lambda_w = 0.4979` and `rho_pop = 0.5579` are recorded in project memory as *freshly
estimated* in the 2026-07-23 fix fleet; their estimator outputs are among the 46 files `*.txt`
silently dropped.

[inferred] Prose density is anti-correlated with evidentiary value here. A number cited in 68
research files and zero artefacts is not well-supported; it is well-*propagated*. Documents citing
documents is the transmission mechanism for all seven instances in the orchestrator's list.

**Design consequence: the verification corpus is estimator-output artefacts ONLY.
`research/**`, `documentation/**`, and the register are explicitly excluded from the corpus.**
Citing a research note must never satisfy the guard.

### 2.4 The classification suppressor (principal false-positive source)

Some parameters are legitimately `IMPOSED` / `CALIBRATED` / `UNIDENTIFIED` / `PINNED` and their
comments *discuss* estimates in order to explain why estimation was rejected. `sigma_q = 0.0042`
is the type case: CLOSED, IMPOSED, and its comment contains `HAC OLS is 0.0016 (t=0.10)`. Flagging
it as an unreproduced estimate would be wrong and would train the operator to ignore the guard.

Suppressing any claim whose comment carries a classification keyword
(`IMPOSED|CALIBRAT|UNIDENTIFIED|PINNED|NORMALISAT|TARGET`, case-insensitive) splits the 93:

| Bucket | Count |
|---|---|
| CLASSIFIED (suppressed — value is not asserted as an estimate) | **15** |
| genuine estimate-claims | **78** |

Spot-check of the 15 suppressed: `sigma_q` (IMPOSED, CLOSED), `alpha_s_pi` (CLOSED),
`rho_rp_com` ("UNCHANGED VALUE, RELABELLED: UNIDENTIFIED"), `sigma_nm`, `kappa_pi_belief`,
`b3_x`, `phi_lfp`, `b3_ib`. All correctly exempted; several are on the orchestrator's
do-not-re-litigate list. The suppressor works.

---

## 3. Part 1 — Invert the `.gitignore` convention

### 3.1 Exact change

Replace the reactive per-file negation blocks at `.gitignore:55-80` with a **rule**. Insert
immediately after the existing `dynare/*.txt` / `!dynare/paper_irf_peaks.txt` block (i.e. after
line 22), so later specific negations still compose:

```gitignore
# =============================================================================
# ESTIMATOR OUTPUTS ARE EVIDENCE — TRACKED BY DEFAULT (provenance inversion, 2026-07-30)
# =============================================================================
# `*.txt` at line 19 is a build-detritus rule that silently swallowed analyst EVIDENCE.
# Seven load-bearing provenance defects in one week traced to it (see
# research/audits_reviews/provenance_2026-07-30/A_provenance_guard_design.md §1). Estimator OUTPUT is the
# artefact a cited estimate must be reproducible from; it is source, not detritus.
#
# Measured footprint of this block at introduction: 48 files, ~82 KiB, all small plain text.
# Largest single file 13.6 KiB (results_cpi_erpt_timing.txt). No binaries, no generated data
# layers, no logs.
!data/pac_blocks/results_*.txt
!data/pac_blocks/**/results_*.txt
!data/pac_blocks/*_out.txt
!data/pac_blocks/**/*_out.txt
!data/pac_blocks/**/REPRODUCTION_REPORT*.txt

# Build detritus stays excluded even inside data/pac_blocks/ (belt and braces — these are
# NOT re-included by the negations above, which are anchored on results_/_out/REPRODUCTION_).
data/pac_blocks/**/*.log
data/pac_blocks/**/*_log.txt
```

Once this lands, the ad-hoc negations at `.gitignore:60-61` (`results_wage_phillips*.txt`) and
`:68-69` (`results_comfx_*.txt`) become redundant and should be deleted with a comment pointing at
the rule, so the file does not re-accumulate one-offs. **Keep** `:70-80` — those are
`dynare/`-rooted (`m7_feer_diag_out.txt` etc.), a different directory, not covered by this block.

### 3.2 What the change captures — verified by dry run

Enumerated every `.txt` under `data/pac_blocks/` that is currently ignored-and-untracked and would
become trackable. **48 files, 81,908 B total (~80 KiB).**

Largest ten:

| Bytes | File |
|---|---|
| 13,580 | `results_cpi_erpt_timing.txt` |
| 11,478 | `m7_rer_horizon_lp_out.txt` ← the 102-number M7 source |
| 8,168 | `results_phi_pc_narrowing.txt` |
| 6,085 | `results_phi_pc_narrowing2.txt` |
| 5,345 | `results_household_income_block.txt` |
| 2,127 | `results_cpi_components_seasonal.txt` |
| 2,108 | `results_phi_pc_narrowing3.txt` |
| 1,954 | `results_houseprice_usercost.txt` |
| 1,405 | `results_coupling1_toti.txt` |
| 1,291 | `vintage_snapshots/results_imports_dl_CURRENT.txt` |

Median ~800 B. The remaining 38 are 350–1,300 B each. Full list of 46 `results_*` names is
reproducible with the enumerator in §7 step 1.

### 3.3 What it deliberately does NOT capture

Checked and **excluded by design** — these are generated data layers or logs, not estimator
evidence, and all are currently untracked:

| File | Bytes | Why excluded |
|---|---|---|
| `data/trend_series.txt` | 1,745 | generated data layer (rebuilt by builders) |
| `data/l2_data_layer.txt` | 1,547 | generated data layer |
| `data/trend_efficiency.txt` | 1,876 | generated data layer |
| `data/abs_rba/download_supply_log.txt` | 2,672 | download log |
| `data/pac_blocks/nls/results_*_nls_log.txt` | — | `*_log.txt` — run log, excluded by the belt-and-braces rule |

The negations are anchored on `data/pac_blocks/`, not on `data/`, precisely so the `data/*.txt`
generated layers stay out. `dataset.csv` (`.gitignore:39`) and `*.mat`, `*.png`, `fred_*.csv` are
untouched.

**Residual risk [inferred]:** an estimator that writes a large table (e.g. a full simulation dump)
under a `results_*.txt` name would now be committed. Mitigation: the Leg E script emits a WARN if
any newly-tracked provenance artefact exceeds 256 KiB, so growth is noticed at commit time rather
than after it is in history.

### 3.4 Why this is a precondition, not the fix

The inversion moves the backlog from 16 unreproduced to 12 (§2.2) — it does not close it, and it
cannot, because a tracked artefact that nobody links to a parameter still leaves the link
unasserted. Tracking makes provenance *possible*; §4 makes it *checked*.

---

## 4. Part 2 — The checker

### 4.1 What is not attempted

A full natural-language parse of `au_pac.mod` comments is not achievable and is not attempted.
Line 1134 (`sigma_q`) is a single comment of ~1,900 characters containing eight numeric
quantities, three bracketed intervals, two document references and a rejected alternative. No
regex adjudicates that. The design does not try.

### 4.2 The contract: an explicit `@prov` tag

New or edited estimate comments must carry a machine-readable tag. Format, chosen to match the
repo's existing `// belief-companion VAR-PV literal` tag idiom:

```
// @prov <artefact-path> <value> [| free-text note]
```

Concrete, using the case the project already repaired by hand:

```matlab
lambda_w = 0.4979;   // wage-Phillips PAC speed. ESTIMATED, iterative OLS, 1993Q2+.
                     // @prov data/pac_blocks/results_wage_phillips.txt 0.4979
```

Rules:
- `<artefact-path>` is repo-relative and MUST be tracked by git.
- `<value>` MUST appear verbatim in that artefact.
- Multiple tags per parameter are allowed (a value assembled from two estimators).
- The tag may sit on the assignment line or any comment line in the contiguous comment block
  attached to it.

Why a tag rather than inference: it converts an unfalsifiable prose attribution into a **falsifiable
assertion the author is on record making**. The 0.3432 defect was not a missing file — it was a
confident wrong attribution that nothing could contradict. A tag can be contradicted.

### 4.3 Leg E1 — TAGGED claims (hard FAIL)

For every `@prov` tag:

| Check | Failure mode |
|---|---|
| E1a | artefact path exists |
| E1b | artefact is tracked (`git ls-files --error-unmatch`) — catches the exact `.gitignore` trap |
| E1c | `<value>` occurs verbatim in the artefact (`grep -F`) |
| E1d | `<value>` equals the assignment's actual RHS literal — catches drift between re-pinned value and stale tag |

Any failure ⇒ **FAIL**. Zero false positives by construction: every element was written by the
author as an explicit claim. E1d is the guard against the *stale* variant of the defect class
(orchestrator instance 4, the 91.5% FEER share) — a re-pin that updates the parameter but not the
tag fails immediately.

### 4.4 Leg E2 — UNTAGGED claims (set-pinned ratchet)

Extractor, deliberately narrow and deterministic:

```perl
/^\s*([A-Za-z_]\w*)\s*=\s*([-+]?[0-9]*\.?[0-9]+(?:[eE][-+]?[0-9]+)?)\s*;\s*(\/\/.*)?$/
```

then require an estimate marker in the comment
(`t\s*=|\bse\b|HAC|estimat|OLS|\bR2\b|IV|2SLS|N\s*=`, case-insensitive), then drop any claim whose
comment carries a classification keyword
(`IMPOSED|CALIBRAT|UNIDENTIFIED|PINNED|NORMALISAT|TARGET`) — §2.4, measured to suppress 15 and
retain 78.

The surviving set of **parameter names** is compared against a committed pin file.

**Pin the SET of names, not the count.** A count-only ratchet has a live loophole: fix one claim,
add one new untagged claim, count is unchanged, regression invisible. Pinning names closes it —
any name not in the pinned set is a NEW untagged claim and fails; names disappearing from the set
are progress.

| Condition | Verdict |
|---|---|
| a name present that is NOT in the pin | **FAIL** — new untagged estimate claim |
| set == pin | **WARN** — backlog listed, count printed, gate passes |
| set ⊂ pin (strictly smaller) | **PASS** + loud `RATCHET:` notice to run `--repin` |

### 4.5 Why WARN on the backlog and FAIL only on new claims

78 pre-existing untagged claims. An immediate hard FAIL makes Tier-3 unusable on the first commit
after landing, so it gets disabled, and the guard's measured value goes to zero — the failure mode
the orchestrator named. The ratchet gives the property that actually matters: **the backlog can
only shrink.** Each commit is required not to make it worse, and the count is printed at every
commit so it stays visible rather than becoming ambient.

### 4.6 False-positive strategy, stated explicitly

A guard that cries wolf gets disabled. Seven concrete measures:

1. **No NL parsing.** Only single-line `param = value; // comment`. Multi-line prose blocks are
   never parsed for claims.
2. **Value-presence is never a PASS criterion.** Measured: 41/93 claims ≤2 dp; `0.40` matches 12
   files (§2.2). Absence is used only as a negative signal in the §7 read-only audit; the gate
   itself verifies tags, not values-in-the-wild.
3. **Classification suppressor.** 15 IMPOSED/CALIBRATED/UNIDENTIFIED claims exempted, verified to
   include `sigma_q`, `alpha_s_pi`, `rho_rp_com` (§2.4).
4. **Keyed on parameter NAME, not line number.** Unrelated edits to `au_pac.mod` shift every line
   number; they must not fire the guard. Same principle as `check_pv_literals.sh`, which
   deliberately extracts by equation name.
5. **Comment-only edits are inert.** The pin stores names; rewording a comment does not change the
   set (unless it adds or removes an estimate marker, which is a real state change).
6. **Corpus excludes `research/**` and `documentation/**`.** Prose cannot satisfy a tag (§2.3).
7. **Explicit exemption escape hatch.** `// @prov-exempt <reason>` records a deliberate
   non-provenanced value on the record and drops it from the set. Abusable, therefore counted and
   printed separately in the summary so exemption growth is as visible as backlog.

### 4.7 Speed

No Dynare, no MATLAB. One `perl` pass over a 4,653-line file, ≤78 `git ls-files` calls, ≤78
`grep -F` over files averaging <1 KiB. **Estimated well under 1 s** [inferred — not benchmarked,
since the script is not built]. The prototype extraction runs performed for this document each
returned in well under a second on the real file.

---

## 5. Part 3 — Wiring as Tier-3 Leg E

`dynare/aux/check_tier3_sync.sh` (330 lines) currently runs Leg A (h_pac regen, 6 Dynare compiles),
Leg B (kappa_c_gn regen, 1 compile), Leg C (PV-literal hashes, no MATLAB), Leg D (kappa_w lambda
drift). Leg E follows the Leg C pattern — a fast, MATLAB-free, pin-file guard delegated to its own
script.

### 5.1 New file `dynare/aux/check_provenance.sh`

```
dynare/aux/check_provenance.sh                 # check — PASS/WARN/FAIL
dynare/aux/check_provenance.sh --repin         # rewrite the backlog pin (ratchet down only)
dynare/aux/check_provenance.sh --check-file F  # run against a specific .mod (falsification, §6)
dynare/aux/check_provenance.sh --audit         # read-only full report incl. untagged + value probe
```

`--check-file` is copied deliberately from `check_pv_literals.sh:29-30`, where it exists for
perturbation tests. It is what lets §6 falsify the guard **without editing `au_pac.mod`**, which
the concurrent workflow owns.

### 5.2 Pin file `dynare/aux/provenance_backlog.txt`

Force-tracked, exactly like its three siblings (`pv_literal_hashes.txt`,
`kappa_w_lambda_cache.txt`, `kappa_c_gn_regen.txt`):

```gitignore
!dynare/aux/provenance_backlog.txt
```

Format — header explaining regeneration (matching `pv_literal_hashes.txt` house style), then one
sorted parameter name per line:

```
# provenance_backlog.txt — pinned SET of au_pac.mod parameters carrying an UNTAGGED estimate claim.
# Ratchet: this list may only SHRINK. A name here = known debt. A name NOT here that the scanner
# finds = a NEW untagged estimate claim = Leg E FAIL.
# Regenerate (after genuinely reducing the backlog): dynare/aux/check_provenance.sh --repin
# Guard: dynare/aux/check_provenance.sh, Leg E of check_tier3_sync.sh.
# Pinned 2026-07-30 at N=78.
BACKLOG_COUNT 78
a_c_yh
alpha_prop_y
b1_c
...
```

`--repin` refuses to write a pin larger than the committed one; growing the backlog requires
deleting the line by hand, which shows up in review.

### 5.3 Leg E block in `check_tier3_sync.sh`

Inserted after Leg D (after line 288), before the summary. Matching house idiom exactly —
`log_ok`/`log_fail`, `t0=$(date +%s)`, `RUNTIME_*="$(elapsed $t0)s"`, `|| true` around the
delegated call so `set -e` does not kill the script:

```bash
# ============================================================
# LEG E: provenance guard (estimate claims -> checked-in artefact)
# ============================================================
# Fast, MATLAB-free, no Dynare compile. Guards the defect class documented in
# research/audits_reviews/provenance_2026-07-30/A_provenance_guard_design.md:
#   a number asserted in a comment as an ESTIMATE with no artefact reproducing it.
# E1 (hard): every @prov tag resolves to a TRACKED artefact containing that exact value,
#            and the tagged value matches the parameter's actual RHS literal.
# E2 (ratchet): the SET of untagged estimate claims may not grow. Existing backlog WARNs.
echo ""
echo "---- Leg E: provenance guard (check_provenance.sh) ----"
t0=$(date +%s)
PROV_GUARD="$AUXDIR/check_provenance.sh"
if [ "${AUSPAC_LEGE:-1}" -eq 0 ]; then
    log_ok "Leg E SKIPPED (AUSPAC_LEGE=0)"
elif [ ! -x "$PROV_GUARD" ]; then
    log_fail "Leg E ABORTED: $PROV_GUARD not found or not executable"
else
    set +e
    "$PROV_GUARD" > "$AUXDIR/check_tier3_provenance.log" 2>&1
    prov_rc=$?
    set -e
    n_tag=$(grep -c '^TAG_OK '   "$AUXDIR/check_tier3_provenance.log" 2>/dev/null || echo 0)
    n_new=$(grep -c '^NEW_UNTAGGED ' "$AUXDIR/check_tier3_provenance.log" 2>/dev/null || echo 0)
    n_bkl=$(sed -n 's/^BACKLOG_NOW  *//p'  "$AUXDIR/check_tier3_provenance.log" | tail -1)
    n_pin=$(sed -n 's/^BACKLOG_PIN  *//p'  "$AUXDIR/check_tier3_provenance.log" | tail -1)
    case "$prov_rc" in
      0) log_ok "Leg E PASS: $n_tag @prov tags resolve to tracked artefacts; \
untagged backlog ${n_bkl:-?}/${n_pin:-?} (no new claims)"
         if [ "${n_bkl:-0}" -lt "${n_pin:-0}" ]; then
            log_ok "  RATCHET: backlog shrank ${n_pin}->${n_bkl}. Run check_provenance.sh --repin and commit the pin."
         fi
         ;;
      2) log_ok "Leg E PASS (with WARN): untagged backlog at pinned ${n_bkl:-?} — see check_tier3_provenance.log"
         ;;
      *) log_fail "Leg E FAIL: provenance guard rejected (rc=$prov_rc) — see check_tier3_provenance.log"
         [ "${n_new:-0}" -gt 0 ] && log_fail "  $n_new NEW untagged estimate claim(s): add // @prov <artefact> <value>"
         log_fail "  Broken @prov tags: value missing from artefact, artefact untracked (check .gitignore),"
         log_fail "  or tagged value != the parameter's RHS literal (stale tag after a re-pin)."
         ;;
    esac
fi
RUNTIME_LEGE="$(elapsed $t0)s"
echo "  Leg E elapsed: $RUNTIME_LEGE"
```

Exit-code contract: `0` clean, `2` WARN-only (backlog at pin), `1` FAIL. Leg E maps `2` to PASS so
the ratchet does not block commits.

Summary block additions (alongside lines 301-304 and the guidance at 316-321):

```bash
printf 'Leg E (provenance) elapsed:   %s\n' "${RUNTIME_LEGE:-n/a}"
```
```bash
printf '  Leg E (provenance): FAIL = a NEW untagged estimate claim, or a broken @prov tag.\n'
printf '    Fix by adding  // @prov <repo-relative-artefact> <value>  and committing the artefact.\n'
printf '    Pre-existing untagged claims WARN only and are pinned in provenance_backlog.txt;\n'
printf '    that pin may only shrink (check_provenance.sh --repin).\n'
```

### 5.4 Preconditions Leg E does NOT inherit

Legs A/B mutate `au_pac.mod` and therefore require a clean working tree
(`check_tier3_sync.sh:50-55`). **Leg E is strictly read-only** and must not add any precondition —
it should remain runnable standalone against a dirty tree, which is what makes the §7 read-only
audit possible while the concurrent workflow holds `au_pac.mod`.

---

## 6. Part 4 — Falsification test

*"A guard that has never failed proves nothing"* — the project's own lesson from Leg D and the M6
sign guard. The guard must be demonstrated to fire before it is trusted.

**Constraint: `dynare/au_pac.mod` must not be edited.** Every test below therefore runs on a
**copy** via `--check-file`, which is exactly why that flag is in the interface (§5.1).

Setup — a scratch copy, unambiguously named:

```bash
cp dynare/au_pac.mod /tmp/auspac_prov_falsify.mod
```

### F1 — Value not in any artefact (the core defect) → expect FAIL

Append to the copy a claim citing a value no artefact contains:

```matlab
zz_falsify_a = 0.7318264;  // ESTIMATED, HAC OLS 1993Q2+, t=4.11
                           // @prov data/pac_blocks/results_wage_phillips.txt 0.7318264
```

`0.7318264` was chosen to be absent from the tree (7 dp, verified absent by the §2 probe method).
Expect `FAIL`, reason "value not found in artefact".

### F2 — Artefact exists but is UNTRACKED (the `.gitignore` trap) → expect FAIL

Tag against the file this whole design is about, **before** the inversion lands:

```matlab
zz_falsify_b = 0.2030;  // ESTIMATED, LP h=0, HAC
                        // @prov data/pac_blocks/m7_rer_horizon_lp_out.txt 0.2030
```

`0.2030` **is** genuinely in that file (it is `bs_f(1)`). Pre-inversion this must **FAIL** on E1b
(untracked). Post-inversion, with the file committed, the identical line must **PASS**. This single
test falsifies the guard *and* demonstrates the `.gitignore` change is load-bearing — the strongest
test in the set.

### F3 — Stale tag after re-pin → expect FAIL

```matlab
zz_falsify_c = 0.4979;  // @prov data/pac_blocks/results_wage_phillips.txt 0.3432
```

Value present in the artefact, artefact tracked, but tag value ≠ RHS literal. Must FAIL on E1d.
This is the 91.5%-FEER-share defect (instance 4) in miniature.

### F4 — New untagged claim → expect FAIL (ratchet)

```matlab
zz_falsify_d = 0.1234;  // ESTIMATED, OLS, t=2.9
```

Name `zz_falsify_d` is not in `provenance_backlog.txt` ⇒ NEW ⇒ FAIL.

### F5 — Classification suppressor → expect PASS (no false positive)

```matlab
zz_falsify_e = 0.1234;  // IMPOSED. Unrestricted HAC OLS gives 0.0016 (t=0.10); not data support.
```

Estimate markers present but classified ⇒ suppressed ⇒ must **PASS**. This is the `sigma_q`
pattern and is the test that the guard does not cry wolf.

### F6 — Clean baseline → expect PASS/WARN, never FAIL

```bash
dynare/aux/check_provenance.sh --check-file /tmp/auspac_prov_falsify.mod   # unmodified copy
```

Must return rc=2 (WARN, backlog at pin) and **not** rc=1. Establishes no spurious FAIL on HEAD.

### F7 — Line-number insensitivity → expect PASS

Insert 200 blank lines at the top of the copy. Verdict must be byte-identical to F6, proving the
name-keyed extraction (§4.6 measure 4).

**Acceptance:** F1–F4 FAIL, F5–F7 PASS, and after deleting the injected lines the copy returns to
the F6 verdict. Record the actual observed rc and message for each in the build's evidence note.
Then `rm /tmp/auspac_prov_falsify.mod`.

---

## 7. Part 5 — Build recipe

**The implementer must NOT edit `dynare/au_pac.mod`, `research/open project issues.md`, or
`documentation/rdp/**`.** Step 3 is READ-ONLY: findings are reported, not fixed.

### Step 0 — Preconditions
Confirm `dynare/au_pac.mod` is unmodified by you (`git diff --stat`) and that the concurrent
workflow still holds it. Note current gates for later comparison: VAR `1.000000`;
HYBRID `1.087599 <= 1.088043`; full-MCE `2.216785 <= 2.221267`; GN `1.11e-16`.
**No Dynare run is required by any step here** — Leg E needs no compile, so the serialisation
constraint on `dynare/au_pac/` is not engaged.

### Step 1 — Land the `.gitignore` inversion (§3)
1. Enumerate what will be captured, before changing anything:
   ```bash
   for f in $(find data/pac_blocks -name '*.txt' | sort); do
     git ls-files --error-unmatch "$f" >/dev/null 2>&1 || \
       { git check-ignore -q "$f" && stat -f'%z %N' "$f"; }
   done
   ```
   Expect **48 files, ~82 KiB**. If materially larger, stop and re-scope — something new is
   writing bulk output under a `results_*` name.
2. Apply the §3.1 block. Delete the now-redundant `.gitignore:60-61` and `:68-69` negations,
   leaving a pointer comment. **Keep `:70-80`** (`dynare/`-rooted, different directory).
3. `git add -f` the 48 files **by explicit path** — never `git add -A` (it would sweep scratch
   artefacts, per the standing warning).
4. Re-run the enumerator: it must now print nothing.

### Step 2 — Build `check_provenance.sh` (§4, §5.1)
Implement E1 and E2 plus `--repin`, `--check-file`, `--audit`. Emit the machine-readable lines
Leg E greps for: `TAG_OK <param>`, `TAG_FAIL <param> <reason>`, `NEW_UNTAGGED <param>`,
`BACKLOG_NOW <n>`, `BACKLOG_PIN <n>`. Exit `0`/`2`/`1` per §5.3.

### Step 3 — First audit run: READ-ONLY
```bash
dynare/aux/check_provenance.sh --audit > research/audits_reviews/provenance_2026-07-30/B_first_audit.txt
```
Bootstrap the pin from this run (`--repin`), expected `BACKLOG_COUNT 78`. Force-add
`dynare/aux/provenance_backlog.txt` with its `.gitignore` negation.

**Report, do not fix.** The audit will name the 12 unreproduced values from §2.3 and ~78 untagged
claims in `au_pac.mod`. **Do not add `@prov` tags to `au_pac.mod`** — that file is owned. Write the
findings to `research/audits_reviews/provenance_2026-07-30/B_first_audit.txt` and hand the tagging backlog to the
orchestrator for scheduling once the concurrent workflow releases the file.

### Step 4 — Falsification (§6)
Run F1–F7 against `/tmp/auspac_prov_falsify.mod`. Record observed rc + message per test in
`research/audits_reviews/provenance_2026-07-30/C_falsification_evidence.txt`. **Do not proceed to Step 5 until
F1–F4 have been observed to FAIL** — an unfalsified guard is not wired in.

Note F2 has a pre/post-inversion pair: if Step 1 has already landed, temporarily test the untracked
branch using a scratch copy of the artefact at an untracked path rather than by reverting
`.gitignore`.

### Step 5 — Wire Leg E (§5.3)
Add the Leg E block after Leg D, the `RUNTIME_LEGE` summary line, and the guidance text. Confirm
Leg E adds **no** precondition and does not touch the clean-tree check at lines 50-55.

### Step 6 — Verify the gate still behaves
```bash
AUSPAC_TIER3=1 dynare/aux/check_tier3_sync.sh          # full, serialised
AUSPAC_LEGE=0 AUSPAC_TIER3=1 dynare/aux/check_tier3_sync.sh   # Leg E disabled — must be unchanged
```
Legs A–D verdicts and the four gate numbers must be **identical** to Step 0. Leg E must not perturb
them; it compiles nothing. Confirm Leg E elapsed is <1 s in the summary block.

### Step 7 — Hand back
Leave a note listing: the 48 newly-tracked artefacts, the pinned backlog count, the falsification
evidence file, and the untagged-claim list for `au_pac.mod` awaiting the owning workflow.
**No commit** — committing is out of scope per the standing hard rule.

---

## 8. Evidence register

| # | Claim | Class | Basis |
|---|---|---|---|
| 1 | `.gitignore:19-20` excludes `*.txt`, `dynare/*.txt` | [stated] | file read |
| 2 | 46 of 131 `results_*.txt` untracked | [stated] | `git ls-files` vs `ls` |
| 3 | `results_wage_phillips_constrained.txt` first tracked in `1207ab2`, 2026-07-26 | [stated] | `git log --diff-filter=A` |
| 4 | `m7_rer_horizon_lp_out.txt` ignored by `.gitignore:19`, untracked, on disk | [stated] | `git check-ignore -v`, `git ls-files` |
| 5 | `m7_model_vs_data.m` hard-codes 102 numbers (6×17) from it | [stated] | file read |
| 6 | `results_comfx_news.txt` first tracked in `21cbf1b`, 2026-07-27 | [stated] | `git log --diff-filter=A` |
| 7 | 244 estimate-marked comment lines; 1 names a `results_*.txt` | [stated] | grep counts |
| 8 | 93 single-line estimate-marked assignments | [stated] | perl extraction |
| 9 | 16 values absent from tracked corpus; 12 after inversion | [stated] | `grep -F` over 113 / 161 files |
| 10 | 41/93 claims ≤2 dp; `0.40` matches 12 tracked files | [stated] | measured probe |
| 11 | 12 backlog values appear in 10–68 `research/`+`documentation/` files, 0 artefacts | [stated] | recursive grep excl. `.git`, `.claude` |
| 12 | Classification suppressor: 15 suppressed / 78 retained | [stated] | perl extraction |
| 13 | Inversion captures 48 files, 81,908 B | [stated] | dry-run enumerator |
| 14 | Leg E runtime <1 s | [inferred] | prototype passes returned sub-second; script not built |
| 15 | `--check-file` precedent exists for perturbation tests | [stated] | `check_pv_literals.sh:29-30,75` |
| 16 | No estimator writes bulk output under `results_*` today | [stated] | max observed 13.6 KiB |
| 17 | Whether any *other* `.mod`/`.m` file carries untagged estimate claims | [assumed-absent] | scope was `au_pac.mod` only; `dynare/*.m` not scanned |

**Scope limits.** Only `dynare/au_pac.mod` was scanned for claims; the register and
`documentation/rdp/**` are owned by the concurrent workflow and were read but not audited. The
78/12 figures are for `au_pac.mod` alone and are a **lower bound** on the project-wide backlog —
`dynare/m7_model_vs_data.m`'s 102 transcribed numbers are themselves untagged estimate claims that
this scanner's `au_pac.mod` scope does not count.
