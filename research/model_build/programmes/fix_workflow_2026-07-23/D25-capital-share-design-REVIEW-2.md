# Adversarial Review (pass 2) — D25-capital-share-design

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** FAIL — deliverable did not land in the main tree (hard rule 5); + stale line citations.

A prior review (D25-capital-share-design-REVIEW.md, 2026-07-23) passed this item. I concur on the
substance but FAIL it on a concrete deliverable-location defect the prior pass missed.

## Substance — CONFIRMED SOUND (agrees with prior review)
- **Arithmetic reproduces exactly:** gamma_ulc=(1-.45)*.5178=0.2848; gamma_uck=.45*.5178=0.2330;
  gamma_ulc_nm=(1-.35)*.5366=0.3488; gamma_uck_nm=.35*.5366=0.1878; KY_jorg=0.45/0.0255=17.65;
  alpha_net=6.22*0.0255=0.159. All check.
- **alpha_k dead — EVIDENCED, not asserted:** au_pac.log (worktree) "not used in the model" WARNING
  lists `alpha_k`, `gamma_ulc`, `gamma_uck` explicitly. Grep confirms alpha_k in decl + calib + gamma
  comments + 5 `//` history lines only; zero live equations. Central claim holds.
- **g_prod cascade closed:** main-tree line 1133 `g_prod = g_lambdaN` (=0.40); alpha_k not in formula.
- **IRF experiment legitimate:** d25_v3.m is a proper Jacobian T-matrix build (check_bk_var method),
  REGIME=0, jointly perturbing alpha_nm + gamma_ulc_nm + gamma_uck_nm. Baseline yhat_au -0.3388@Q7 /
  ln_Q -0.3659@Q8 matches CURRENT_IRF_PINS.txt. Conclusion (immaterial sensitivity) is robust because
  the division satellite that main has and the worktree lacks is report-only (rides ln_QN_nm_cyc,
  SS=0, recursive) — it cannot alter the monetary IRF.
- **Doctrine on edits:** worktree `git diff --name-only` empty — no au_pac.mod edit, no commit, no
  promotion. Closed items untouched.
- **Self-honest:** report flags the stale levels_ss g_prod formula against itself, and the 0.232-vs-
  0.159 net-share vintage discrepancy. No over-claiming.

## MUST FIX (verdict driver)
**The report does not exist in the main tree.**
`test -f /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/D25-capital-share-design.md`
returns NO. The doc lives only at
`.claude/worktrees/wf_9bc5e37e-5f4-29/research/model_build/programmes/fix_workflow_2026-07-23/D25-capital-share-design.md`.
Hard rule 5 explicitly warns: "use an ABSOLUTE path — this matters if you are working in a git
worktree, so the report lands in the main tree." A human adjudicating from the main tree cannot see
the deliverable. FIX: copy the doc to the main-tree path. (The prior reviewer did not check this.)

## Secondary (worth flagging to the human, not the verdict driver)
1. **Line citations are stale in three directions.** The worktree is on commit c3933e8, BEHIND main
   HEAD 9a295db (lacks the Option 0a division satellite / A1 block). Consequently the report's line
   numbers (366/905/920/1111/2288/2373/2031) match NONE of: current main tree (367/920/921/1126/2344/
   2429/2081) nor the prior review's cited numbers (377/937/1143/2352/2367). All objects/values are
   correct and stable; only the line pointers drift. A Stage-2 pruning executor following these
   numbers would edit the wrong lines. Recommend citing object names, or re-pinning line numbers
   against main HEAD before Stage 2/D27 acts on this doc.
2. **No captured stdout for the experiment deltas.** au_pac.log (preprocessing) exists; no d25_v3
   diary. The -0.003%/-0.007% deltas are asserted from a script that plausibly ran (baseline matches
   pins). Not fabrication; but a one-line `diary` would make them reproducible-on-disk.
3. **g_prod counterfactual** (-0.062%/q on stale g_lambdaN=0.22) — the prior review already flagged
   the exposition here; the conclusion (zero drift cascade today, because alpha_k left the formula)
   is correct. Concur, non-fail.

## Verdict rationale
Substance is correct, honest, and doctrine-clean on edits/promotion. It FAILS on a concrete,
actionable deliverable-location rule (report not in main tree) plus a usability defect (line numbers
that match no live tree). Both are fixable in minutes and neither impugns the analysis.
