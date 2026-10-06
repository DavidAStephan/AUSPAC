# C20-fiscal-benchmark — Adversarial Review

**Reviewer verdict: FAIL** (two concrete, actionable issues; the substantive conclusion is nonetheless sound)

**Date:** 2026-07-23
**Item report reviewed:** `.claude/worktrees/wf_9bc5e37e-5f4-23/research/model_build/programmes/fix_workflow_2026-07-23/C20-fiscal-benchmark.md`

---

## What checks out (accept)

- **Data-rejection numbers are accurate [stated].** rho_g OLS=-0.1921 (t=-2.3), b0_g=0.0017 (t=0.1),
  phi_g=+0.0056 (t=1.6, wrong sign), EG t=0.45 vs critical -2.9 — all verified verbatim against
  `data/pac_blocks/results_govt_ec.txt` (R2=0.054, n=142). The "closed conclusion — cannot estimate your
  way out" framing is correct.
- **No unauthorized param edits.** rho_g=0.85, phi_g=-0.1, b0_g=0.05 are untouched
  (au_pac.mod:1394-1396). `git diff` on those literals returns nothing. The au_pac.mod diff present in the
  working tree is from a DIFFERENT item (A6-fiscal-literal-naming: alpha_tauG_y/alpha_bG_y/
  rho_wealth_smooth), not from C20. No coefficient promotion. Closed items untouched.
- **Baseline grid cells reproduce exactly.** Independent re-derivation of the analytical AR+EC block
  matches: (0.85, 0.05) -> Q4=0.394, peak=0.720, peakQ=6; (0.85, 0.10) -> Q4=0.339, peak=0.578, peakQ=4.
  Both are exact matches to Tables 4.1/4.2. The RETAIN-baseline / no-promotion recommendation is
  doctrine-correct and well reasoned.
- **Anchors sourced.** Q4 +0.39% [stated] at AUSPAC_MODEL_EVALUATION_2026-07-12.md:60; peak 0.72 and the
  "rebuild from an indefensible 1.49" and the beta_u "overstating fiscal multipliers" caveat all [stated]
  at AUSPAC_DEEP_REVIEW_2026-07-03.md:64/84/176. chi_g components (w_gc=0.20, m_g=0.299821,
  w_iad_ne_g=0.106, w_m=0.23) confirmed in au_pac.mod.

## Concrete issues (must fix / cannot pass as-is)

### 1. [MUST FIX] Report not written to the main tree — violates HARD RULE 5
The report exists ONLY at the worktree path. The main tree
`/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/` has NO `C20-fiscal-benchmark.md`.
HARD RULE 5 explicitly requires an ABSOLUTE path into the main tree "this matters if you are working in a
git worktree, so the report lands in the main tree." Peer items in this same workflow (A6, B9, D26, …)
correctly landed in the main tree; C20 did not. Net effect: the human adjudicator working the main tree
never sees this report. Re-write it to the main-tree absolute path.

### 2. [MUST FIX / numeric] GE anchor ratios are unreconcilable with the stated chi_g
Report + KEY NUMBERS assert GE_Q4=13.3x and GE_peak=22.7x. But with the report's own chi_g=0.0356:
0.394 / 0.0356 = **11.1x** (not 13.3) and 0.720 / 0.0356 = **20.2x** (not 22.7). No consistent base
reproduces 13.3/22.7 (0.394/13.3=0.0296; 0.720/22.7=0.0317 — neither equals chi_g). These are asserted
numbers that do not follow from the report's own arithmetic.
MITIGATION: the error is **inert** — the GE ratio cancels in the ratio-scaling
`scaled_M = raw_M/raw_M(baseline) * Dynare_anchor` that pins the grid, so the grid table and the
recommendation are unaffected. But a KEY NUMBER that cannot be re-derived is a correctness defect and
should be either corrected or dropped.

## Softer concerns (not independently fail-worthy, but note)

- **Circular "in range" verdict.** The AU evidence window (impact 0.30-0.55, peak 0.50-0.80) is [inferred]
  from generic "Bernanke-Mihov-style VAR" priors, not any locally-sourced AU number. The report is honest
  about this (Caveat 1, labels it [inferred]), but the window is effectively reverse-engineered around the
  pre-existing +0.39/+0.72, so "baseline lands IN RANGE" is close to tautological. RBA_mon_transmission.pdf
  is present in references/ and was not examined; peerb.pdf was asserted-checked but not evidenced with a
  page read in-session. The brief's "search references/ for identified AU fiscal-multiplier estimates" was
  only partially executed. This is a genuinely hard, possibly-blocked sub-task (no AU multiplier table may
  exist in-repo) — an honest "blocked: no primary AU multiplier number locally sourceable" would have been
  fully acceptable; the report gets most of the way there but then leans on the [inferred] window to
  manufacture a positive verdict.
- **Precision over-claim.** Sources state "+0.39" and "peak ~0.7 / 0.72"; the report promotes these to
  "+0.394" (three decimals) as if [stated]. Minor.
- **(0.95, 0.08) cell does not reproduce.** My re-derivation gives peak≈0.858 vs report 0.768 (baseline and
  conservative-alt cells reproduce exactly, so the recommendation is unaffected; the off-diagonal
  high-rho/low-b0 cells appear sensitive to the EC-lag convention).

## Bottom line
Econometrically honest and doctrine-clean on the load-bearing points (data rejection accurate, no edits, no
promotion, correct RETAIN conclusion). Fails on (1) a hard-rule file-location violation that hides the
report from the adjudicator and (2) an asserted KEY NUMBER (GE ratios) that cannot be re-derived. Both are
cheap to fix; neither overturns the RETAIN-baseline recommendation.
