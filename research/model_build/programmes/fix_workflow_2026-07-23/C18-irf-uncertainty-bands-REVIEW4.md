# C18-irf-uncertainty-bands — Adversarial Review (Round 3 repair review)

**Reviewer:** adversarial econometrics + repo-doctrine
**Date:** 2026-07-24
**Verdict:** PASS
**Scope:** the implementer's Round 3 change is documentation-only — it corrects the kappa_w draw
median/mean that Round 2 mis-stated. Band numbers were NOT re-run.

---

## What was checked

### 1. The core Round 3 math claim (the whole point of this round) — CORRECT [stated]

Draw formula: `X = 351.7 * max(0, 1 + 1.117*Z)`, `Z~N(0,1)`, rel_se = 0.2003/0.1793 = 1.1171.

Re-derived analytically and confirmed by 2M-sample Monte Carlo:
- **Median = 351.7** (empirical 351.55). Round 3 correct; Round 2's ~484 was wrong. Since
  P(X=0)=Φ(−1/1.117)=0.1854 < 0.5, the CDF crosses 0.5 in the positive branch at Z=0 ⇒ X=351.7.
- **Mean ≈ 391–393** (empirical 391.4; analytic 351.7·[Φ(0.895)+1.117·φ(0.895)] = 351.7·1.1132 = 391.5).
  Round 3 correct; Round 2's ~450 was wrong.
- **P(X=0)=18.5%** (empirical 0.1854) — matches.
- **Range/99th pct ≈ 1264** (empirical 1263.9) — matches the "~1200 / 99th pct ~1266" claim.

Round 2 did conflate the skew's effect on the mean with an effect on the median. Round 3's correction is
sound, and the Round 1 "median ≈ 351.7" statement it restores was correct.

### 2. Doctrine compliance — PASS [stated]
- No commits/staging. Worktree `git status` shows only untracked files. Worktree on its own branch.
- No `au_pac.mod` edit in the worktree. (Main tree's `M au_pac.mod` is a pre-existing modification from
  other workflow items — not attributable to C18.)
- No coefficient promotion: kappa_w=351.7 is only perturbed for a diagnostic; production value read from
  `M_.params` and asserted. Closed items untouched.
- Script copied to `dynare/`: md5 of both copies identical (`82713ed9...`) — verified, not asserted.

### 3. Band numbers / internal consistency — PASS [stated]
- yhat Q7 width 0.0350 (rel 10.3%); pi Q4 width 0.0729 (rel 129.5%); u Q7 width 0.0107 (rel 10.1%) —
  all match report's 0.035/~10%, 0.073/~130%, 0.011/~10%.
- Pin −0.339% lies between p16 (−0.3592) and p84 (−0.3242) ⇒ "inside band" correct; p50 (−0.3390)
  coincidence honestly flagged as mechanical.
- Shock normalization `sc=0.25/stdv_eps_i` matches `CURRENT_IRF_PINS.txt` convention line verbatim.
  Baseline recompute −0.3388% matches pinned −0.339% @Q7. pi_au p50 −0.0563 %/q @Q4 ≈ pin −0.058 %/q.

### 4. Honesty — PASS [stated]
`.txt` header line 2 explicitly discloses band numbers are from the original 23-Jul 18:51 run with "doc
corrected Round 3 (24-Jul)". No `.mat` present, consistent with a docs-only edit — report does not
falsely claim a re-run. Shortcuts all disclosed with correct tags.

---

## Minor issues (non-blocking, not MUST-FIX)

1. **Cosmetic arithmetic shorthand.** Report line 98 / script lines 47,206 write the mean as
   "351.7×[Φ(0.895)+1.117×φ(0.895)] = 351.7×1.117 ≈ 393". The bracket is 1.1132, not 1.117 (rel_se); the
   "= 351.7×1.117" step is a numerical near-coincidence, not an identity. Landing value (~391–393) is
   correct. Cleaner: "≈ 351.7×1.113 ≈ 392".

2. **Deliverable `.mat` line slightly stale.** Report md §Deliverable lists
   `irf_uncertainty_bands_results.mat` as an output, but no `.mat` exists in the worktree report dir
   (docs-only round, never regenerated). A reader following the deliverable list won't find it. Not a
   correctness issue.

3. **Pre-existing, out of Round 3 scope (logged only):** kappa_w rel_se (1.117) is from a raw OLS slope
   (0.1793) that differs from the ESAT-BVAR production slope (0.3432); omega_lh delta-method uses SE(a2)
   only; kappa_c_gn not reminted. All already disclosed. Honest limitations, not defects introduced now.

---

## Verdict rationale

The single change this round (median/mean correction) is mathematically correct and empirically
confirmed. Doctrine clean (no commits, no mod edits, no promotion). Verification claims (script
md5-identity, pin-inside-band, band widths) are evidenced, not asserted; honesty disclosures accurate.
The two minor issues are cosmetic/staleness, not actionable defects warranting a fail. **PASS.**
