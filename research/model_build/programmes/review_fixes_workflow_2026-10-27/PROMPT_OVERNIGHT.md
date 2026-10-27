<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: 43ad259 | flags:  | written: 2026-10-27 -->
# Overnight prompt — programme RV (paste as the session's first message)

Read research/model_build/programmes/review_fixes_workflow_2026-10-27/WORKFLOW_REVIEW_FIXES.md in full, then
research/audits_reviews/codebase_irf_review_2026-10-27/REVIEW.md §1, §2 and §5. Execute programme RV overnight, as far as it
goes, under these terms:

1. Delegation: for every ruling question RVQ1–RVQ15, take the RECOMMENDED option as a PROVISIONAL ruling, record it in the
   register as provisional under this delegation, and continue. Where the workflow says "measure first", measure first and
   take the option the measurement supports. Do not reopen any closed item in §0 of the workflow; CN1 stays parked.
2. Commits: you may commit at the end of each phase or batch (RV0, RV1L1, RV2AL1, RV2BL1, RV2CL1, each RV3 ruling), one
   commit per landing with the battery token in it, on the current branch. Never push. Never force anything.
3. Batteries: obey §1 and §8 of the workflow exactly — identity key before any tier, no landing battery per row, no examples
   per row, no PHASE examples or full comparator until RV4, one MATLAB at a time under caffeinate -dims, swap logged before
   each T2. If a run exceeds twice its measured budget, read pmset -g log and sysctl vm.swapusage, kill it, restart it alone.
   Every tag unused (git ls-files auspac/ledger first). Judge by report tokens and mtimes, never exit codes.
4. Order: RV0 (all of it, one commit) → RV1 → RV2 batch A → batch B → batch C → RV3 Tier 0s and their provisional rulings →
   if time remains, one RV3 build row the rulings opened, as batch D → do NOT start the RV4 close; leave it for me.
5. On a KILL: revert that row only, run the record pilot, re-screen the batch's survivors, record the kill, move on.
6. Keep working until the list is exhausted or you are blocked on something only I can decide; do not stop to ask. If the
   session rate limit hits, resume from the last register entry when it resets.
7. In the morning leave me, at the top of the register's CURRENT STATE block and in
   research/model_build/programmes/review_fixes_workflow_2026-10-27/MORNING_REPORT.md: what landed (tokens, blobs), what was
   ruled provisionally and on what measurement, what was killed and why, what is left, and the ten numbers that moved most in
   the class table against 1f2de835.
