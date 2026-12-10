#!/bin/zsh
# amr_tierd_queue.sh -- ROW AMR (the AUS-M remainder), queued by the principal 2026-12-10 to start when the post-UGIDC1 queue (the RDP paper's
# runs: PHASE set, glance lines, Appendix G) has finished. Tier D only (design; no landing, no commit): three run_dev.sh calls with DEV_MCE=1
# (R0 T=200 + MCE T=100 class panel against the cached record, plus the R0 LR mini), one per AMR_MODE:
#   null  -- every new weight zero: the CONTROL, must reproduce the record panel (0 cells moved);
#   cons  -- the consumption deflator's mining leg only (au_pc_wmn 0.010275);
#   full  -- plus the business- and dwelling-investment mining and non-market legs.
# Judge each by its 'DEV <label>:' token in the log, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO
H=$REPO/research/model_build/programmes/ausm_ideas_2026-12-01/row_amr
LOG=$H/amr_tierd_queue.log
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
caffeinate -ims -w $$ &
say "AMR QUEUE START | waiting for post_ugidc1_queue.sh"
while pgrep -f post_ugidc1_queue.sh > /dev/null; do sleep 60; done
say "post-UGIDC1 queue finished; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
for M in null cons full; do
  U=${(U)M}
  AMR_MODE=$M DEV_MCE=1 DEV_PATCH=$H/amr_patch.py zsh auspac/run_dev.sh AMR_$U > $H/amr_$M.out 2>&1
  say "$M: $(grep -h "^.*DEV AMR_$U" $H/amr_$M.out | tail -1 | cut -c1-200)"
done
say "AMR QUEUE DONE"
