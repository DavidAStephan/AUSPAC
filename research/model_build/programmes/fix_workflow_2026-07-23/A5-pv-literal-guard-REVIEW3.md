# A5-pv-literal-guard — Adversarial Review (Round 3)

**Reviewer:** adversarial subagent
**Date:** 2026-07-24
**Verdict:** PASS

---

## What Was Reviewed

Five files in the working tree (two new, three modified) implementing a SHA-256 checksum
guard on the five VAR-PV companion literal expressions in `dynare/au_pac.mod`:

- `dynare/aux/check_pv_literals.sh` (new)
- `dynare/aux/pv_literal_hashes.txt` (new)
- `dynare/aux/check_tier3_sync.sh` (modified — Leg C)
- `.githooks/pre-commit` (modified — Check D)
- `.gitignore` (modified — D1 exception)

---

## Verification Results

### Hash correctness

All five SHA-256 hashes were independently recomputed by extracting the RHS of each
`pv_NAME = <RHS>; // belief-companion VAR-PV literal` line via the same regex logic as
the guard script, and comparing against `pv_literal_hashes.txt`:

| Equation | Pinned hash (first 16) | Independent result |
|---|---|---|
| `pv_u_gap` | `2fd98b7bbf500369` | MATCH |
| `pv_yh` | `54473f14440fcefa` | MATCH |
| `pv_r_lh_gap` | `5c013df33e7a816f` | MATCH |
| `pv_i` | `b739e4e3ddc21051` | MATCH |
| `pv_i_uip` | `2d7063982eae7eef` | MATCH |

Live run of `bash dynare/aux/check_pv_literals.sh` exits 0 (5/5 PASS). [stated, re-verified]

### Perturbation test

Independently perturbed `pv_u_gap`'s first coefficient from `-0.007273413914` to
`-0.007273413915` in a scratchpad copy. Guard correctly:

- exits 1
- names `pv_u_gap` as the failing equation
- prints pinned hash `2fd98b7bbf500369...` vs found `7248139a5add9a51...`
- directs to the regeneration pipeline

Four unperturbed expressions pass. [stated by implementer, independently verified]

### D1 gitignore fix

`git check-ignore -v dynare/aux/pv_literal_hashes.txt` shows the exception at
`.gitignore:50`, not the `*.txt` blanket at line 19. `git add --dry-run` succeeds without
`-f`. [stated, verified]

### D2 bootstrap fix

Moved `pv_literal_hashes.txt` aside; ran `--repin`. Exits 0 and creates the file from
scratch. Hash values produced are **bit-identical** to the original. The generated header
is a shorter 4-line template (hardcoded), not the rich multi-paragraph header in the
committed version — this is expected behaviour and documented in the script. [stated,
verified with independent test]

### Leg C wiring (check_tier3_sync.sh)

Git diff confirms Leg C is inserted between Leg B and the report section. Reads `$PV_GUARD`
executable; propagates exit code into `log_ok`/`log_fail` counters that feed
`check_tier3_report.txt`. Non-mutating. [stated, verified from diff]

### Check D wiring (.githooks/pre-commit)

Git diff confirms Check D is inserted after Checks A/B/C. Gated on `touch_literals`
(same condition as Checks A/B/C — fires when `dynare/au_pac.mod` is staged). Reads working
tree `AU` (consistent with the pre-existing hook design for all other checks). Degrades
gracefully: if `check_pv_literals.sh` or `pv_literal_hashes.txt` are missing, adds a
warning rather than blocking. [stated, verified from diff]

### au_pac.mod untouched by A5

`git diff HEAD -- dynare/au_pac.mod` shows only A6-item changes (variable/parameter
declarations, unrelated equations). No PV literal lines are modified. [stated, verified]

### Doctrine compliance

- No commits: HEAD is still `9a295db`. [verified]
- No staged changes. [verified]
- Closed items (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, lambda_rw_lvl): not
  referenced in any A5 diff. [verified]
- No parameter values changed or promoted. [verified]

---

## Issues Found

### A. Report table line numbers are incorrect [minor, non-functional]

The report table at section "The Five Guarded Expressions" states actual lines as
`2706, 2842, 2850, 2890, 2925`. These are wrong:

- Working tree actual: `2666, 2802, 2810, 2850, 2885`
- Committed at 9a295db: `2700, 2836, 2844, 2884, 2919`
- Original brief reference: `~2700, ~2836, ~2844, ~2884, ~2919`

The KEY NUMBERS in the implementer handoff summary are correct (`2666, 2802, 2810, 2850,
2885`). The report note says "verified against 9a295db tree with A6 working-tree changes
overlaid" but the numbers match neither tree. Since extraction is by equation NAME+TAG (not
line number), this has no functional consequence — it is a documentation inaccuracy only.
[inferred] The A6 changes shifted lines further than the report table reflects.

### B. Gitignore comment says "force-tracked" [minor documentation nit]

The comment at `.gitignore:49` reads "force-tracked; analogous to kappa_c_gn_regen.txt /
pv_var_hvectors.txt". Those two files are committed; `pv_literal_hashes.txt` is currently
untracked (git status shows `??`). The D1 fix makes it gitignore-exempt so `git add`
without `-f` works, but "force-tracked" overstates its current status. No functional impact.

### C. Bootstrap replaces rich header with 4-line template [cosmetic]

When `--repin` runs and `pv_literal_hashes.txt` does not exist, it creates the file with a
minimal 4-line hardcoded header, discarding the richer 35-line header present in the current
file. The data lines (hashes) are identical. This is not a bug — it is expected behaviour
and the D2 description in the report is accurate. Noted only for completeness.

---

## Claims Not Verified (scope limitations)

- Full Tier-3 run with AUSPAC_TIER3=1 was not executed (requires ~5 min MATLAB; not needed
  to verify Leg C wiring which is confirmed by diff inspection and logic).
- `check_belief_sync.m` Tier-2 numerical comparison was not re-run (pre-existing; max|Δ|=0
  is claimed as prior context, not new to A5).

---

## Conclusion

All stated verification claims are substantiated. The guard correctly catches the
stale-paste class that motivated the item (kappa_c_gn incident pattern). Line number
inaccuracies in the report table are cosmetic and non-functional. No actionable bugs.
Doctrine compliance is clean.

**Verdict: PASS**
