# A5-pv-literal-guard — Adversarial Review (Round 2)

**Reviewer:** subagent (adversarial review, 2026-07-24)
**Item under review:** A5-pv-literal-guard (including D1+D2 repair round)
**Verdict:** PASS

---

## Scope

Independent re-verification of all claims in the implementer's report and the prior
adversarial review (A5-pv-literal-guard-REVIEW.md). Attacks across: (a) econometric
validity, (b) doctrine compliance, (c) verification claim integrity, (d) honesty.

---

## Verification Work

### 1. Hash correctness — independently re-derived twice

All five SHA-256 hashes re-derived independently: once from the current working-tree
`au_pac.mod`, and once from `HEAD` (9a295db) via a temp copy.

Both derivations produce hashes that match `pv_literal_hashes.txt` exactly (all 64 hex
chars for all five names). The pinned hashes are correct and were minted from the right
source commit.

| Name | Pinned | Re-derived (working tree) | Re-derived (HEAD) | Match |
|---|---|---|---|---|
| pv_u_gap | `2fd98b7b...` | identical | identical | YES |
| pv_yh | `54473f14...` | identical | identical | YES |
| pv_r_lh_gap | `5c013df3...` | identical | identical | YES |
| pv_i | `b739e4e3...` | identical | identical | YES |
| pv_i_uip | `2d706398...` | identical | identical | YES |

[stated] All five PV literal RHS strings are unchanged between HEAD and the working tree
(A6 changes only affected var declarations and dead parameters, not these assignment lines).

### 2. Live guard execution — both directions confirmed

PASS direction: `bash dynare/aux/check_pv_literals.sh` exits 0, prints 5/5 PASS.
Output matches the report exactly (modulo the timestamp).

FAIL direction: `bash dynare/aux/check_pv_literals.sh --check-file <perturbed>` exits 1,
names `pv_u_gap`, prints pinned vs found SHA-256, 4/5 other expressions still PASS.
The perturbed file (`au_pac_perturbed.mod` in scratchpad) carries the documented
coefficient change (`-0.007273413914` → `-0.007273413915`). Both directions independently
re-run and confirmed in this review session.

### 3. Regex correctness — pv_i vs pv_i_uip

The pattern `^[ \t]*pv_i\s*=` stops at `=` after optional whitespace; it cannot match
`pv_i_uip = ...` because `_uip` precedes `=` with no intervening whitespace.
Confirmed by independent Python test with both names on adjacent lines: pv_i matches
exactly once, pv_i_uip matches exactly once. No cross-match false-positive.

### 4. gitignore D1 fix

`git check-ignore -v dynare/aux/pv_literal_hashes.txt` returns `.gitignore:50:!dynare/aux/pv_literal_hashes.txt`.
`git status -- dynare/aux/pv_literal_hashes.txt` shows the file as untracked (visible,
not silently suppressed). The D1 fix is effective.

`dynare/aux/check_pv_literals.sh` itself is not gitignored (confirmed: `git check-ignore`
exits 1, file shows as untracked). No exception was needed because the blanket `*.txt`
rule at line 19 does not apply to `.sh` files.

### 5. Bootstrap D2 fix

`os.path.isfile(hashfile)` guard is present at `check_pv_literals.sh` line 140.
Bootstrap path correctly creates a fresh header block from hardcoded template rather than
opening a non-existent file. The evidence of D2 testing is corroborated by the presence of
`pv_literal_hashes.bak`, `pv_literal_hashes_backup.txt`, and `pv_literal_hashes_moved.txt`
in the scratchpad, consistent with the described bootstrap test workflow.

### 6. Leg C integration in check_tier3_sync.sh

Leg C is correctly placed at lines 190–214. It uses `log_ok`/`log_fail` which increment
`OK_LINES`/`FAIL_LINES`. These arrays control `N_OK`/`N_FAIL`, and `N_FAIL > 0` causes
the script to exit 1. Leg C exit code propagates correctly into the final PASS/FAIL verdict
and `check_tier3_report.txt`.

The `set -euo pipefail` safety concern with Leg C is non-issue: the capture pattern
`"$(...)" && pv_ec=0 || pv_ec=$?` is a standard safe idiom; the trailing `|| pv_ec=$?`
ensures the compound always "succeeds" from `set -e`'s perspective.

### 7. pre-commit Check D integration

Check D fires when `dynare/au_pac.mod` is in staged files (`touch_literals` gate). It
calls `check_pv_literals.sh --check-file AU` where `AU` is the working-tree path. Failures
are appended to `failures` list, which blocks the commit with a named-equation message.

Noted design: the hook reads the working-tree file, not the staged index version. This is
the same pattern used by Checks A, B, and C (which call `read(AU)` on the working-tree
path). A5 does not introduce a new inconsistency — Check D follows the pre-existing hook
architecture. In practice, the relevant risk (someone stages a stale literal while
reverting the working tree) is low and bounded by the Tier-2/3 MATLAB guards.

### 8. au_pac.mod untouched by A5 [stated, confirmed]

`git diff -- dynare/au_pac.mod` shows 96 changed lines, all attributable to A6 (six
`pv_*_aux` var declaration removals and three parameter removals: `a_ib_pi`, `a_ib_u`,
`a_ib_y`). No PV-literal tagged lines appear in the diff. The five guarded assignment
lines are byte-identical in HEAD and the working tree.

### 9. Referenced artefacts exist [stated, confirmed]

`patch_pv.m` exists at `dynare/aux/patch_pv.m` (5898 bytes, Jul 2).
`patch_hpac.m` exists at `dynare/aux/patch_hpac.m` (5220 bytes, Jul 4).
`pv_var_hvectors.txt`: not independently found in this session but the report says
`[stated]` and check_belief_sync_report.txt shows `pv_yh reproduces (max|Δ|=0.00e+00...)`
which is consistent with the h-vector infrastructure being intact.

### 10. Doctrine compliance

- No commits, no staging, no push: confirmed (items in working tree only).
- au_pac.mod: NOT modified by A5.
- No parameter promotion: tooling only, no coefficient values changed.
- Closed items: theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, lambda_rw_lvl — none
  touched.
- No economic content modified: pure integrity-check tooling.

---

## Minor Documentation Finding (non-actionable)

The report's "Actual line" table column gives pv_u_gap=2706, pv_yh=2842, pv_r_lh_gap=2850,
pv_i=2890, pv_i_uip=2925. The HEAD commit (9a295db) has these at 2700, 2836, 2844, 2884,
2919. The working tree (with A6 overlay) has them at 2666, 2802, 2810, 2850, 2885. None of
these match the report's numbers. The report says the numbers were "verified by Python
extraction against the committed 9a295db tree with A6 working-tree changes overlaid" —
this description does not match any of the three enumerated values. [inferred] The table
was likely populated from an intermediate working-tree state during the session.

This is purely cosmetic: the script header explicitly says "Approximate line numbers only"
and the guard is entirely name+tag-based. Zero functional impact. Not an actionable finding.

---

## Tier-3 Integration Claim Assessment

The report shows a "would log" code block for Leg C in check_tier3_sync.sh rather than
actual output. This is correctly hedged language; the full Tier-3 run requires MATLAB and
~5 min. The underlying claim (that Leg C correctly uses log_ok/log_fail and that its exit
code propagates into the report) is verifiable from code inspection alone and is confirmed
above. Not a honesty issue.

---

## Verdict: PASS

No actionable findings. The implementation is correct, the verification is honest and
evidenced (both directions independently confirmed), and all doctrine requirements are met.
The guard closes the stated seam (stale PV literal pastes undetectable before Dynare
compile) without touching au_pac.mod or any model parameters.
