# A5-pv-literal-guard — Adversarial Review

**Reviewer:** subagent (adversarial review round 2026-07-23)
**Item under review:** A5-pv-literal-guard (D1+D2 repair round)
**Verdict:** PASS

---

## Verification Work Done

All key claims were independently re-derived or spot-checked:

### Hash correctness (re-derived independently)

SHA-256 hashes re-derived from au_pac.mod working tree and from the 9a295db commit
independently (Python, not relying on the implementer's tooling):

| Name | Re-derived hash | Matches pv_literal_hashes.txt |
|---|---|---|
| pv_u_gap | 2fd98b7b... | YES (exact, all 64 hex chars) |
| pv_yh | 54473f14... | YES |
| pv_r_lh_gap | 5c013df3... | YES |
| pv_i | b739e4e3... | YES |
| pv_i_uip | 2d706398... | YES |

Hashes also re-derived from the 9a295db commit directly — bit-identical to current
working tree and to stored pins, confirming the pins were minted from the correct source.

### check_pv_literals.sh executed live

Run against real au_pac.mod: exits 0, 5/5 PASS — confirmed.

### Regex edge case: pv_i vs pv_i_uip

The pattern `^[ \t]*pv_i\s*=` cannot match `pv_i_uip = ...` because `_uip` intervenes
before `\s*=`. Confirmed by independent Python test. No false-positive or cross-match risk.

### Term counts

Re-counted terms (coefficients with `*`) from working-tree au_pac.mod:
pv_u_gap=14, pv_yh=15, pv_r_lh_gap=14, pv_i=15, pv_i_uip=16 — all match the report table.

### gitignore D1 fix

`git check-ignore -v dynare/aux/pv_literal_hashes.txt` returns `.gitignore:50:!dynare/aux/pv_literal_hashes.txt`.
Exception fires correctly. `git status` shows the file as untracked (visible, not silently ignored).
Report correctly attributes the culprit rule to `*.txt` at line 19 (not `dynare/*.txt` at line 20,
which does not match subdirectory paths).

### Bootstrap D2 fix

`os.path.isfile(hashfile)` guard is present in the repin branch at line 140. The fix is
structurally correct: if file is absent, a hardcoded header template is used and the data
lines are written fresh. The normal check mode (lines 169+) has a separate isfile guard
that predates this fix and was already correct.

### au_pac.mod untouched by A5

`git diff -- dynare/au_pac.mod` shows 263 changed lines — all attributable to A6
(var declaration deletions: pv_c_aux, pv_ib_aux, pv_ih_aux, pv_n_aux, pv_piQ_aux,
pv_rKB_aux, and parameter deletions a_ib_pi/a_ib_u/a_ib_y). Zero PV-literal-tagged
lines appear in the diff. Guard correctly passes on the current working tree despite
the A6 changes because PV literal RHS values are unchanged.

### Pre-commit hook integration

Check D fires via `touch_literals` gate (triggered when au_pac.mod is staged). Design is
consistent with Checks A/B/C — all read from working-tree AU path, not from the staged
index. The working-tree-vs-index limitation is pre-existing to A5 and applies equally to
all existing checks; A5 does not introduce a new inconsistency.

Referenced artefacts verified to exist: `patch_pv.m` (EXISTS), `patch_hpac.m` (EXISTS),
`pv_var_hvectors.txt` (EXISTS, tracked).

### Doctrine compliance

- au_pac.mod: NOT modified by A5 (only A6 changes present).
- No commits, no staging.
- No parameter promotion.
- Closed items (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, lambda_rw_lvl) untouched.

---

## Minor Documentation-Only Finding (no functional impact)

The report table column "Actual line" gives pv_u_gap=2706, pv_yh=2842, pv_r_lh_gap=2850,
pv_i=2890, pv_i_uip=2925. The 9a295db commit (which the hashfile says hashes were minted
from) has these lines at 2700, 2836, 2844, 2884, 2919 respectively — all off by exactly 6.

The report qualifies these as "near line N" in the script header and "approximate" elsewhere,
so this is a documentation imprecision rather than an error. Since the extractor uses
name+tag (not line number), there is zero functional impact. Not a finding requiring action.

---

## Issues Found

None actionable. Implementation is correct, verified, and doctrine-compliant.
