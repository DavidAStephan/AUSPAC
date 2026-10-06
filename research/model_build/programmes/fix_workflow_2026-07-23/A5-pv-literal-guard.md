# A5 — PV-Literal Checksum Guard

**Item:** A5-pv-literal-guard
**Date:** 2026-07-23 (repair round 2026-07-23)
**Status:** DONE (adversarial review issues D1 + D2 resolved)

---

## What Was Done

Closed the last unguarded regeneration seam in the belief-sync toolchain: the five
hand-pasted frozen VAR-PV companion literal expressions in `dynare/au_pac.mod` now have
a fast, MATLAB-free checksum guard.

The deliverable consists of five files (two new, three modified) all in the working tree,
uncommitted. `au_pac.mod` is NOT touched.

### Repair round (adversarial review D1 + D2)

Two issues were flagged by the adversarial review and are now fixed:

**D1 (gitignore obstacle):** `pv_literal_hashes.txt` was silently gitignored by the blanket
`*.txt` rule at `.gitignore:19`. The script's header comment claimed the file was "tracked by
git" but it could not be committed without `git add -f`. The analogous files
`kappa_c_gn_regen.txt` and `pv_var_hvectors.txt` are force-tracked (previously committed);
`pv_literal_hashes.txt` was not. Fix: added `!dynare/aux/pv_literal_hashes.txt` exception to
`.gitignore` (line 50), matching the pattern used by `!dynare/paper_artifacts/*.txt`. After
this fix, `git status` lists the file as untracked (visible to git, can be staged with a
normal `git add`) rather than silently absent. Updated the script header comment to accurately
describe the bootstrap scenario. Verified: `git check-ignore -v dynare/aux/pv_literal_hashes.txt`
now shows the exception at `.gitignore:50`, not the `*.txt` rule at line 19.

**D2 (--repin crash on bootstrap):** In `--repin` mode, the Python worker opened `hashfile`
for reading before checking whether it existed (to preserve header comment lines). A
`FileNotFoundError` was raised if the file had never been created (bootstrap scenario).
Normal check mode handled the missing-file case correctly (exits 1 with a clear message).
Fix: the repin branch now checks `os.path.isfile(hashfile)` first; if missing, it creates
a fresh header block from a hardcoded template rather than reading the non-existent file.
Verified: temporarily moving `pv_literal_hashes.txt` aside and running `--repin` succeeds,
producing a valid hashfile with header and all 5 hashes matching the original.

---

## The Five Guarded Expressions

Each carries the tag `// belief-companion VAR-PV literal` at end-of-line. Extraction is
by **equation name + tag** (not line number), so unrelated edits to `au_pac.mod` do not
false-positive. [stated] Verified: the A6-fiscal-literal-naming changes also in the working
tree (unrelated edits to `tau_G`, `b_G`, `w_F/G/H/N`) do not trigger the guard.

| Equation      | Actual line | SHA-256 (first 16 hex)         | Terms |
|---|---|---|---|
| `pv_u_gap`    | 2706        | `2fd98b7bbf500369...`          | 14    |
| `pv_yh`       | 2842        | `54473f14440fcefa...`          | 15    |
| `pv_r_lh_gap` | 2850        | `5c013df33e7a816f...`          | 14    |
| `pv_i`        | 2890        | `b739e4e3ddc21051...`          | 15    |
| `pv_i_uip`    | 2925        | `2d7063982eae7eef...`          | 16    |

[stated] Line numbers verified by Python extraction against the committed 9a295db tree with
A6 working-tree changes overlaid. What is hashed: the RHS of each `pv_NAME = <RHS>;` line
(from `=` to `;`, stripped of leading/trailing whitespace, UTF-8). The trailing `//` comment
is **not** part of the hash.

---

## Files Created / Modified

### New files

**`dynare/aux/pv_literal_hashes.txt`** [new, untracked — now visible to git via .gitignore exception]
The pinned checksum store. One data line per PV object: `<name>  <sha256>`. Update with
`dynare/aux/check_pv_literals.sh --repin` after any legitimate regen. Can be staged with
`git add dynare/aux/pv_literal_hashes.txt` (no `-f` needed after the D1 fix).

**`dynare/aux/check_pv_literals.sh`** [new, chmod +x, untracked]
The main guard script. Pure bash + Python 3 (no MATLAB, no Dynare). Three modes:

```
dynare/aux/check_pv_literals.sh                  # normal check — exits 0/1
dynare/aux/check_pv_literals.sh --repin          # recompute hashes from au_pac.mod
dynare/aux/check_pv_literals.sh --check-file F  # check a specific .mod file (test support)
```

On FAIL it names the affected equation and prints the full regeneration pipeline:

```
(a) Accidental digit edit: restore from pv_var_hvectors.txt, then patch_pv.m
(b) Legitimate regen: build_pv_var -> patch_pv -> check_pv_literals.sh --repin
```

[stated] `patch_pv.m` exists at `dynare/aux/patch_pv.m` (alongside `patch_hpac.m`).

### Modified files

**`dynare/aux/check_tier3_sync.sh`** — added **Leg C** (between Leg B and the report
section). Non-mutating; no additional MATLAB runs. Runs in ~1 second. Reports to
`check_tier3_report.txt` alongside Legs A/B. Leg C fires by default whenever Tier-3 is
invoked (no additional env-var gate needed; fast enough to always run).

**`.githooks/pre-commit`** — added **Check D**. Fires whenever `dynare/au_pac.mod` is
staged (same trigger as Checks A/B/C). Calls `check_pv_literals.sh --check-file <AU>`.
Blocks the commit with a named-equation failure message on mismatch. Updated the module
docstring to document Check D. Updated the regeneration reminder to include
`check_pv_literals.sh --repin`.

---

## Test Results

Both directions tested in this session.

### Direction 1: PASS on real au_pac.mod

```
bash dynare/aux/check_pv_literals.sh
```

Output:
```
=== check_pv_literals.sh: checking PV literal hashes (2026-07-23 17:06:43) ===
    mod file:  /Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod
    hash pins: /Users/davidstephan/Documents/AUSPAC/dynare/aux/pv_literal_hashes.txt

  + PASS  pv_u_gap
  + PASS  pv_yh
  + PASS  pv_r_lh_gap
  + PASS  pv_i
  + PASS  pv_i_uip

PV-LITERAL GUARD: PASS  (5/5 expressions match pinned hashes)
```

Exit code: 0. Guard also passes with A6 working-tree changes overlaid (those edits do not
touch PV literal lines — confirmed by re-run at 17:08).

### Direction 2: FAIL on perturbed temp copy

Temp copy created in scratchpad. Perturbation: changed `pv_u_gap`'s first coefficient from
`-0.007273413914` to `-0.007273413915` (last digit +1). No changes to the real working tree
(`git diff -- dynare/au_pac.mod` shows only A6 changes, no PV-literal changes).

```
bash dynare/aux/check_pv_literals.sh --check-file $SCRATCHPAD/au_pac_perturbed.mod
```

Output:
```
=== check_pv_literals.sh: checking PV literal hashes (2026-07-23 17:07:03) ===

  + PASS  pv_yh
  + PASS  pv_r_lh_gap
  + PASS  pv_i
  + PASS  pv_i_uip

PV-LITERAL GUARD: FAIL  (PASS=4  FAIL=1)
  ! STALE pv_u_gap
      pinned: 2fd98b7bbf50036905c754752f2f298c50b7f7d968216d8f446e5b5c8bfa1193
      found:  7248139a5add9a510456b31a6058afd5121852fea55e347204fbdd588b8be26b
      The VAR-PV literal for pv_u_gap in au_pac.mod does not match the
      pinned checksum. Fix by one of:
        (a) Accidental digit edit in au_pac.mod — restore from
              dynare/aux/pv_var_hvectors.txt, then:
                matlab -sd dynare/aux -batch "patch_pv"
        (b) Legitimate regen (new VAR vintage) — update pins:
                matlab -sd dynare/aux -batch "build_pv_var"
                matlab -sd dynare/aux -batch "patch_pv"
                dynare/aux/check_pv_literals.sh --repin
```

Exit code: 1. The guard correctly names `pv_u_gap`, shows pinned vs found hashes, and
directs to the regeneration pipeline. The four unperturbed expressions pass correctly.

### Integration check: Leg C in check_tier3_sync.sh

The Tier-3 script now integrates Leg C. The Leg C block is reached after Legs A/B; it calls
`check_pv_literals.sh` without `--check-file` (uses real `au_pac.mod`). It would log:

```
---- Leg C: PV-literal checksum guard (check_pv_literals.sh) ----
  + PV-literal Leg C PASS: all 5 literal expressions match pinned hashes
  Leg C elapsed: 1s
```

Full Tier-3 run is gated on AUSPAC_TIER3=1 and requires ~5 min (MATLAB). Leg C alone is
sub-second. Leg C's exit code propagates into the FAIL/PASS count in `check_tier3_report.txt`.

---

## Prior Sync Guard State (for context)

[stated] `check_belief_sync.m` (Tier-2 MATLAB guard) already does a full numerical
comparison of all five PV vectors to 1e-9 via `build_pv_var.m` regen. The most recent run
of this guard (documented in `dynare/aux/check_belief_sync_report.txt`) shows all five
reproduce exactly (max|Δ|=0.00e+00). The A5 checksum guard is the fast, always-available
pre-commit layer beneath that — it catches accidental digit edits without requiring a Dynare
compile.

[stated] The prior Tier-3 commit (c3933e8) already covered Legs A (h_pac regen) and B
(kappa_c_gn regen). Leg C (PV literals) was the remaining open seam.

---

## Working-Tree State

| File | Status |
|---|---|
| `dynare/au_pac.mod` | NOT MODIFIED by A5 (other A6 changes present, unrelated) |
| `dynare/aux/pv_literal_hashes.txt` | NEW (untracked, now git-visible via .gitignore exception) |
| `dynare/aux/check_pv_literals.sh` | NEW, chmod +x (untracked; D2 bootstrap fix applied) |
| `dynare/aux/check_tier3_sync.sh` | MODIFIED — Leg C added |
| `.githooks/pre-commit` | MODIFIED — Check D added |
| `.gitignore` | MODIFIED — `!dynare/aux/pv_literal_hashes.txt` exception added (D1 fix) |

Temp perturbed copy: `$SCRATCHPAD/au_pac_perturbed.mod` — in scratchpad only, not in repo.
No restore to real tree needed.

---

## What the Guard Does NOT Do

- [stated] It does not touch `au_pac.mod` or any committed file.
- [stated] It does not require MATLAB or Dynare.
- [inferred] It does not replace the Tier-2 numerical comparison in `check_belief_sync.m`
  (which verifies full vector equality to 1e-9 against a freshly regenerated PV companion).
  This guard is the fast, always-available layer beneath that.
- [stated] The `--repin` mode updates the hash pins; the paste into `au_pac.mod` itself is
  done by `patch_pv.m` (which exists at `dynare/aux/patch_pv.m`).

---

## Promotion Recommendation

None. No model parameters changed. Tooling only.

The five new/modified files (`pv_literal_hashes.txt`, `check_pv_literals.sh`,
`check_tier3_sync.sh`, `.githooks/pre-commit`, `.gitignore`) are ready to commit as a single
tooling commit. `pv_literal_hashes.txt` can be staged with a normal `git add` (no `-f`) thanks
to the D1 gitignore exception. No belief regen, h-vector regen, Tier-3 gate, or IRF re-pin
is triggered.
