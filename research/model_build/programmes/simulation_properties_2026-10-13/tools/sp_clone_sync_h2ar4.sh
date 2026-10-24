#!/bin/zsh
# sp_clone_sync_h2ar4.sh -- bring the scratch clone to the live record after SP.H2aR4 landed: reset to its SPL4 HEAD, apply SP.H2aR4 and its report fix,
# pilot (from its LOG), recalibration, require the live blob (efa3266c...), commit in the clone as SPH2AR4.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$P/evidence/sp_h2ar5/clone_sync.log; mkdir -p $(dirname $LOG); : > $LOG
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
echo "sync start $(date '+%H:%M:%S') | clone $(git -C $C log --oneline -1)" >> $LOG
if ! grep -q "ROW SP.H2aR4" $C/auspac/blocks/financial.m; then python3 $P/apply_SP_H2aR4.py --root $C/auspac >> $LOG 2>&1 || { echo "STOP apply H2aR4" >> $LOG; exit 1; }; fi   # the screen chain may have left it committed
python3 $P/apply_SP_H2aR4b.py --root $C/auspac >> $LOG 2>&1 || { echo "STOP apply H2aR4b" >> $LOG; exit 1; }
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $(dirname $LOG)/sync_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $(dirname $LOG)/sync_pilot.log && { echo "STOP pilot aborted" >> $LOG; exit 1; }
( cd $C && zsh auspac/run_unconditional.sh 200 > $(dirname $LOG)/sync_recal.log 2>&1 )
B=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); L=$(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)
echo "clone blob $B | live $L" >> $LOG; [ "$B" = "$L" ] || { echo "STOP blob differs" >> $LOG; exit 1; }
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH2AR4b >/dev/null 2>&1)
echo "sync done $(date '+%H:%M:%S') | clone $(git -C $C log --oneline -1)" >> $LOG
