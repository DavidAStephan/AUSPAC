<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: 43ad259 | flags:  | written: 2026-10-27 -->
# Prompt for the next session — Programme RV, phase RV0

Read `research/model_build/programmes/review_fixes_workflow_2026-10-27/WORKFLOW_REVIEW_FIXES.md` §0–§2 and the source review
`research/audits_reviews/codebase_irf_review_2026-10-27/REVIEW.md` §1–§2 and §5. Then:

1. Confirm the record is still 1f2de835 (`python3 auspac/aux/model_facts.py --check`) and the tree is clean. If a landing has
   happened since, re-read the review's line numbers against the live files before editing (the review cites 2026-10-27 lines).
2. Open the register entry `§1.-NNNN [dd-form production] RV0 — text, guards and instruments (no model change)` and the ledger Phase RV.
3. Do RV0.1–RV0.6 as one batch: a coder makes the edits from the list; a verifier reads the diff against the list and against the
   review before anything is committed. `BATTERY_CHECK_ONLY=1 zsh auspac/run_step_fast.sh RV0X` must report no battery owed; the
   guard sweep must PASS with the three new guards and their selftests; Check G on the diff.
4. Hand the diff to the principal with the §6 ruling table (RVQ1–RVQ15) as the questions for phase RV1/RV2; do not start RV1.2 or any
   RV2 row before RVQ1/RVQ2 are answered or the delegation is restated for them.
