M2 SHARED-CORE PROOF — executed end to end on `dwelling`, measured, and REVERTED 2026-08-26.
Workflow: research/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md. Instrument: Check B.

WHAT WAS PROVEN (the recipe works, and these are the numbers):
  STATES PRESENT   1.1%  ->  82.4% of production's h_pac_ih_* weight
  right-signed        1  ->  4 loadings
  ih_hat           absent -> present at 2.58x production (49.3% of the block's weight)
  yhat_nm          SIGN FIXED  (-0.001651 wrong-signed -> +0.195159)
  pi_au_gap        SIGN FIXED  (-0.11 -> +0.40)
  WALL 6 channel   8.158e-04 -> 4.417   (three orders of magnitude, from near-dead to loaded)
  PILOT GATE: ALL PASS

WHY IT WAS REVERTED (Check B's acceptance, applied to my own work):
  REPRODUCED  1.13% -> 0.00%   no loading landed within 2x (ih_hat 2.58, yhat_nm 3.02)
  wrong-signed states ROSE 0 -> 1   (AU_U_GAP flipped)
The overshoot is consistent with AU_Y_GAP standing in for yhat_nm while yhat_nmk_gap and
yhat_dw_gap are unbuilt, so the aggregate carries weight production splits four ways — M3 content.
Landing it would have left Check B red on a half-finished port, which is exactly the
"guards that are always red" problem this session was asked to fix.

*.ported = the working sources. The recipe they encode is Stage 2 of the workflow.
