# F — Provenance-guard corrections (F1-F4)

**Role:** PROVENANCE-GUARD CORRECTOR, fixing measurement defects the guard's own verifier found in
its own build. **Date:** 2026-07-30 (session date; host clock reads 2026-07-27). No commits, no
stash, no repo scratch deleted. All four hard-rule pinned values (`theta_cost=0`, `lambda_rw_lvl`,
`b_fill_n=0`, `a_to_stamp`, `alpha_s_nfa`, `theta_nfa`, etc.) were **not** touched — the `au_pac.mod`
edit made here is a pure comment addition (one new `@prov` tag block on `n_c`), verified by diff to
add no non-comment token.

---

## Headline (verified by direct re-run, not by reading the builder's numbers)

| Quantity | Before this pass | After this pass | Basis |
|---|---|---|---|
| `BACKLOG_NOW` / `BACKLOG_PIN` | 76 / 76 | **34 / 34** | `check_provenance.sh`, re-run |
| Live `@prov` tags | 0 | **1** (`n_c`) | `TAG_OK n_c`, re-run |
| Cited estimates with no reproducing artefact (the "11") | 11 | **11 named, 10 still unverifiable, 1 (`n_c`) retired** | manual per-value grep, see §3 |
| Leg E verdict on the real file | WARN rc=2 | **WARN rc=2** (backlog at new pin, tag OK) | re-run |
| Falsification F1-F7 | all fired correctly (builder + independent verifier) | **re-run against the corrected script: F1/F3/F4 FAIL, F5/F6/F7 PASS/WARN, F2 now genuinely PASSES post-inversion** (see §5) | re-run |

**This is a MEASUREMENT CORRECTION, not a ratchet win.** The 76→34 drop is almost entirely the F2
regex fix (word-bounding `IV`); it reflects the same claims being counted correctly, not claims
being resolved. Recorded as such in `dynare/aux/provenance_backlog.txt`'s header (dated block) and
here.

---

## F2 (fixed) — `EST_MARKER`'s `IV` alternative was unbounded and case-insensitive

**Confirmed exactly as reported.** `dynare/aux/check_provenance.sh`'s `EST_MARKER` regex carried a
bare `IV` under a global `re.I` flag, so it matched the substring "iv" anywhere — `live`, `positive`,
`derivative`, `private`, `effective`, `activation`, etc. all collided.

**Fix applied** (`dynare/aux/check_provenance.sh`):
```python
EST_MARKER = re.compile(r'(?i:t\s*=|\bse\b|HAC|estimat|OLS|\bR2\b|\bR\^2\b|2SLS|N\s*=)|\bIV\b')
```
All markers except `IV` stay case-insensitive via an inline `(?i:...)` group; `IV` alone is now
word-bounded **and** case-sensitive (a real instrumental-variables citation is written as the
capitalised abbreviation, never lowercase "iv" folded into a word). Verified against 8 hand-built
probe strings (`live`, `positive`, `derivative`, `IV`, `activation`, `effective`, `estimated via
OLS`, `R2=0.44`) — all classify correctly.

**Measured effect:** `--repin` output: `REPIN OK: ... 34 name(s) (was 76)`. The design doc's own
earlier estimate of "~28" (from a partial extraction, not a full re-run) is **superseded** by this
measured 34 — treated as a claim to verify, not a number to repeat.

**The 11 unverifiable entries — confirmed unaffected, verified by hand.** Five of the original 11
(`lambda_i`, `rho_s_belief`, `beta_i`, `n_c`, `w_pq_nmk`) qualified for the *mechanical* backlog only
via the `IV`/"iv" collision (their comments — e.g. `lambda_i`'s "live policy-rule rate persistence"
— carry no real estimate marker) and now correctly fall out of the E2 ratchet's "untagged genuine
estimate" bucket entirely. **This does not mean their values are reproduced** — it means the
narrow, marker-based extractor (by design, no NL parsing) no longer flags them as self-identifying
estimate claims. Checked directly (`git grep -F` over `data/pac_blocks/*.txt` + `dynare/*.txt`,
excluding `research/`+`documentation/`) for all 11 values:

| Param | Value | Real artefact found? |
|---|---|---|
| `beta_u` | 0.644 | No — only coincidental echoes: `dynare/c_shock_diag2.txt:15` prints `beta_u = 0.644000` because the diagnostic reads the model's own calibrated parameter at run time, not an independent OLS output; `m7_feer_regime_out.txt`/`results_forecast_eval_mh.txt` hits are unrelated digit collisions in sweep tables. |
| `rho_s_belief` | 0.775 | No — `dynare/m7_feer_diag_out.txt`/`m7_fixA_pins_out.txt` echo `rho_s=0.775` because they print the model's current parameter, not an estimate of it. |
| `w_pq_nmk` | 0.1849 | No — nearest hit is `data/io_bridge_coefficients.csv` (`w_pq_nmk,0.281265,...`, nominal-VA-share basis) and `pubserv_share,0.188458,...`. Neither matches `0.1849` verbatim; the file's own comment distinguishes this NOMINAL-basis figure from "model w_qn_nmk chain-volume 0.1849" — i.e. the artefact itself flags the two are on different bases. Genuinely unreproduced. |
| `lambda_i` | 0.9576 | No — `dynare/check_moments.m`/`check_moments_report.txt` say "with lambda_i=0.9576 smoothing", again echoing the run's own parameter. |
| `beta_i` | 0.0837 | No — coincidental digit match in an unrelated `alpha_s_nfa` sweep row in `m7_feer_regime_out.txt`. |
| `lambda_w` | 0.4979 | No — zero hits anywhere in tracked `.txt`/`.m` outside research/documentation, including the now-tracked `results_wage_phillips*.txt` files (checked their content directly; neither has 0.4979 or a lambda naming that value). |
| `b1_ih` | 0.2910 | No — zero hits. |
| `omega_lb` | 0.5188 | No — zero hits. |
| `theta_yed` | 0.4286 | No — zero hits. |
| `rho_pop` | 0.5579 | No — only coincidental matches (`dynare/CURRENT_IRF_PINS.txt`'s unrelated `ln_Q` trough value at Q17, `m7_feer_diag_out.txt` table cell). |
| `n_c` | 0.081823 | **YES — retired, see F4 below.** |

**Verdict: the headline of 11 unreproduced estimates stands at 10 after this pass** (one retired).
None of the other 10 was accidentally "resolved" by F3's widened corpus — every apparent hit was
checked by hand and is a coincidental echo or a basis mismatch, exactly the false-positive pattern
the design doc warned value-presence matching would produce.

---

## F1 (fixed) — `.gitignore` inversion widened from filename stems to the directory

**Confirmed exactly as reported**, and reproduced from scratch: `touch`ing
`data/pac_blocks/{summary_foo,diag_bar,phi_pc_profiles}.txt` and running
`git check-ignore -v` showed all three still caught by `.gitignore:19:*.txt` under the old,
stem-anchored inversion (`results_*.txt` / `*_out.txt` / `REPRODUCTION_REPORT*.txt` only).

**Fix applied** (`.gitignore`): replaced the five stem-anchored negation lines with one
directory-wide negation, keeping the belt-and-braces log exclusions (which, because they are later
patterns, still win for `*.log` / `*_log.txt` paths):
```gitignore
!data/pac_blocks/**/*.txt

data/pac_blocks/**/*.log
data/pac_blocks/**/*_log.txt
```

**Verified:**
- Re-ran the three synthetic probes post-fix: none is caught by `.gitignore:19` any more (winning
  rule is now the directory negation); confirmed via `git status` that they show as ordinary
  untracked (`??`), not ignored (`!!`); probe files deleted after the check.
- Belt-and-braces still holds: a synthetic `data/pac_blocks/nls/some_new_nls_log.txt` and
  `data/pac_blocks/scratch.log` are both still caught (by the later, more specific log-exclusion
  lines), confirming the ordering is correct.
- Real pre-existing tracked files (`results_housing_nls_log.txt` etc.) remain tracked — gitignore
  changes never untrack already-tracked paths, so no regression there.
- **What newly qualifies, with a count: 0 real files.** Enumerated every `.txt` under
  `data/pac_blocks/` on disk today (148 files) — **all were already tracked** before this fix (via
  the earlier stem-anchored rule or explicit `git add -f`). No untracked, differently-named `.txt`
  currently exists in the tree. The widening is **prophylactic** (closes the loophole before a
  future estimator writes a non-`results_`/`_out`-named file there), not retroactive-capture — the
  `summary_foo.txt`-style examples named in the brief were synthetic probes, not files that exist on
  disk.
- Nothing large or generated was swept in: the largest tracked `.txt` under `data/pac_blocks/` is
  `results_comfx_decay_test.txt` at 58,065 B — already tracked pre-fix, matched the old
  `results_*` stem, not a consequence of this widening.

---

## F3 (fixed) — `CORPUS_PREFIXES` omitted `dynare/`-rooted estimator outputs

**Confirmed exactly as reported.** `CORPUS_PREFIXES = ('data/pac_blocks/', 'dynare/aux/',
'dynare/paper_artifacts/')` missed ~30 tracked `dynare/*.txt` files (`m7_feer_diag_out.txt`,
`CURRENT_IRF_PINS.txt`, `results_forecast_eval_mh.txt`, `check_bk_report*.txt`, ...).

**Fix applied:** `CORPUS_PREFIXES = ('data/pac_blocks/', 'dynare/')` (subsumes the two more specific
prefixes). **Verified:** `git ls-files -- '*.txt' | grep '^dynare/'` now returns 46 files, all
picked up by `--audit`'s informational probe.

**Confirmed this never weakened E1** (unchanged from the original finding): `check_tag()` resolves
any repo-relative artefact path with no corpus restriction — an `@prov` tag pointing at
`dynare/m7_feer_diag_out.txt` always worked. The change affects only `--audit`'s informational
present-in-corpus signal, and — as flagged in §"F2" above — widening the corpus surfaces *more*
coincidental digit collisions from simulation-diagnostic echoes, not more genuine verification. This
is expected and does not compromise the guard (value-presence was never a PASS criterion).

---

## F4 (fixed) — first live `@prov` tag added: `n_c = 0.081823`

Checked all 11 unverifiable entries for a genuinely locatable, checked-in source (§"F2" table
above). Only `n_c` had one: `data/build_io_bridge.m` writes `data/io_bridge_coefficients.csv`,
whose line 14 reads:
```
n_c,0.081823,nominal_basic_price,NMK: non-market (public-services excl dwellings) VA content per $
of consumption (private health/edu chuc; demand-determined non-market 2026-06-24)
```
Value matches `au_pac.mod`'s `n_c = 0.081823` verbatim to 6 dp; description matches the `.mod`
comment ("private health/edu consumption (chuc) VA content"). `data/io_bridge_coefficients.csv` is
tracked (`git ls-files --error-unmatch` succeeds).

**Tag added** at `dynare/au_pac.mod:1798` (comment-only insertion, verified by diff to add no
non-comment token):
```
n_c          = 0.081823;  // private health/edu consumption (chuc) VA content
                          // @prov data/io_bridge_coefficients.csv 0.081823 | first live provenance tag ...
```
(One authoring snag caught and fixed during this pass: the free-text note originally used the
literal phrase "@prov tag", which `PROV_TAG_RE` — a bare `@prov\s+(\S+)\s+(\S+)` — matched as a
*second*, spurious tag (`artefact="tag"`), producing a false `TAG_FAIL`. Reworded to avoid the
literal string "@prov" outside the real tag line. Worth flagging as a latent fragility in the tag
regex — a free-text note that happens to contain "@prov word word" will be mis-parsed as an
additional tag — not fixed here as it's outside the F1-F4 scope, but noted for a future pass.)

**Verified:**
- `check_provenance.sh` (real file): `TAG_OK n_c`, overall `PASS`.
- Sanity check that E1c genuinely discriminates: temporarily mutated the tagged value to `0.099999`
  on a scratch copy — correctly produced `TAG_FAIL n_c value 0.099999 not found verbatim ...`,
  confirming the check is not a rubber stamp.
- `--repin` accepted (34, shrank from 76 — `n_c` was never in the mechanical untagged set post-F2
  fix, so tagging it didn't change `BACKLOG_NOW`, but it gives E1 real production coverage: 1 live
  tag exercised on every future Leg E run instead of 0).

**The other 10 of the 11 remain unverifiable** — not fabricated, not force-tagged. If a future
session locates a genuine artefact for any of them, the same pattern applies.

---

## Date-stamp fix

`dynare/aux/provenance_backlog.txt`'s auto-generated header used `datetime.date.today()`
(real repo clock), producing "Repinned 2026-07-27" while every other artefact from this workflow
(`.gitignore`'s block comment, `check_provenance.sh`'s own header, the `research/audits_reviews/provenance_2026-07-30/`
deliverable directory itself) uses the session's "2026-07-30" label per the orchestrator's original
spec. Hand-corrected this instance's header to "Repinned 2026-07-30" and added the dated
MEASUREMENT CORRECTION block (see §"F2" above) directly into the pin file, since `--repin` fully
regenerates the header from a fixed template and would not have preserved a narrative note on its
own. (Not a change to `check_provenance.sh`'s date-stamping *mechanism* — future genuine `--repin`
runs should keep using the real repo-clock date; this was a one-off correction of the stale label on
the specific committed instance flagged by the verifier.)

---

## Re-run of falsification tests against the corrected script

All run via `--check-file` against scratch copies in the session scratchpad; `au_pac.mod` itself was
only ever written to add the `n_c` tag (a comment).

| Test | Perturbation | Expected | Observed (this pass) |
|---|---|---|---|
| F1 | `@prov` tag, value absent from any artefact | FAIL | `TAG_FAIL ... value 0.7318264 not found verbatim` — **FAIL** |
| F2 | `@prov` tag against `m7_rer_horizon_lp_out.txt` (now tracked, post-inversion) | **PASS** (this flips post-inversion, per design) | `TAG_OK zz_falsify_b` — **PASS**, confirming the `.gitignore` change is load-bearing |
| F3 | tag value present-elsewhere but ≠ RHS literal (stale re-pin) | FAIL | `TAG_FAIL ... value 0.3432 not found verbatim in results_wage_phillips.txt` — **FAIL** (fails on E1c rather than E1d in this instance, since 0.3432 isn't literally in that file either; net verdict is still the required FAIL) |
| F4 | new untagged claim | FAIL (ratchet) | `NEW_UNTAGGED zz_falsify_d`, rc=1 — **FAIL** |
| F5 | classified (`IMPOSED`) claim | PASS, no false positive | not flagged anywhere — **PASS** |
| F6 | clean, unmodified copy | WARN rc=2, never FAIL | `BACKLOG_NOW 34 / PIN 34`, `WARN rc=2` — **PASS/WARN as required** |
| F7 | 200 blank lines inserted at top | byte-identical verdict to F6 | identical output — **PASS** |

Also independently confirmed the Leg E block inside `check_tier3_sync.sh` parses the corrected
script's output correctly by extracting and running its exact grep/sed logic standalone: `n_tag=1,
n_new=0, BACKLOG_NOW=34, BACKLOG_PIN=34, prov_rc=2` → **"Leg E PASS (with WARN): untagged backlog at
pinned 34"**, matching a direct run. Full `check_tier3_sync.sh` was **not** run end-to-end this pass
— it aborts immediately on its clean-`au_pac.mod` precondition (Legs A/B mutate the file and require
a clean tree), which is expected given the comment-only edit outstanding on `au_pac.mod`, and is
explicitly not required of Leg E, which the design mandates be runnable standalone against a dirty
tree. Full Tier-3 (Legs A-D, needing MATLAB/Dynare) remains an owed item at commit time, unchanged
from the prior session's finding — nothing in this pass touches any equation, gate, or compiled
artefact, so the four pinned gate numbers (VAR 1.000000; HYBRID 1.087599 ≤ 1.088043; full-MCE
2.216785 ≤ 2.221267; GN 1.11e-16) are untouched by construction.

---

## Files touched this pass

- `.gitignore` — F1: widened `data/pac_blocks/` inversion from 5 stem-anchored negation lines to 1
  directory-wide negation; belt-and-braces log exclusions retained and re-verified.
- `dynare/aux/check_provenance.sh` — F2 (`EST_MARKER` word-bounded `\bIV\b`, case-sensitive) and F3
  (`CORPUS_PREFIXES` widened to include `dynare/`).
- `dynare/aux/provenance_backlog.txt` — repinned 76→34; header corrected to "2026-07-30"; dated
  MEASUREMENT CORRECTION block added explaining the 76→34 change is a ruler fix, not remediation.
- `dynare/au_pac.mod` — one comment-only insertion: `@prov` tag on `n_c` (F4). Verified by diff to
  add no non-comment token; the concurrent workflow's unrelated `theta_nfa`/`rho_s`/`eps_s` comment
  edits (already in the working tree before this pass started) were left untouched.

**No commits.** Tree remains dirty, as instructed.
