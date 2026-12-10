#!/bin/zsh
# amr_landing_queue.sh -- ROW AMR (the AUS-M remainder) LANDING, the principal 2026-12-10: "do the AUS-M remainder row after the queue finishes".
# Tier D (12-10, DEV_AMR_NULL/CONS/FULL) supported the full row: the null control moved 0 of 403 cells. The row is written into the prices block
# (prices.mod: the five IO-bridge weights + two first-quarter constants, the consumption EC target and both investment targets; prices.m: the DF section sets
# them, rebuilds the two investment targets' history, CONTROLS AMR-C1..C3). This queue waits for the Appendix G out-of-sample run (its T1 clones copy the
# live tree's joint and database, which the battery rewrites), then:
#   (0) checkcode on prices.m, the edited file against HEAD's: any NEW message is printed; a parse error stops the queue;
#   (1) the light battery (R418), tag AMRL1, on the main tree.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO
H=$REPO/research/model_build/programmes/ausm_ideas_2026-12-01/row_amr
LOG=$H/amr_landing_queue.log
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
source $REPO/auspac/aux/auspac_env.sh
caffeinate -ims -w $$ &
say "AMR LANDING QUEUE START | waiting for oos_after_amr.sh (Appendix G T1)"
while pgrep -f oos_after_amr.sh > /dev/null || pgrep -f oos_t1_chain.sh > /dev/null; do sleep 60; done
say "OOS finished: $(tail -2 research/forecasting/forecast_evaluation_2026-10-01/runs/rw_oos/batch.log | tr '\n' ' ' | cut -c1-200)"
# (0) checkcode, new messages only (line numbers stripped)
git show HEAD:auspac/blocks/prices.m > $SCR/prices_head.m
"$AUSPAC_MATLAB" -batch "a=checkcode('$SCR/prices_head.m','-id'); b=checkcode('auspac/blocks/prices.m','-id'); fa=string({a.id})+\": \"+string({a.message}); fb=string({b.id})+\": \"+string({b.message}); [~,ib]=setdiff(fb,fa); fprintf('CHECKCODE prices.m: %d messages (HEAD %d); NEW:\n', numel(b), numel(a)); for k=ib', fprintf('  L%d %s\n', b(k).line, fb(k)); end; fprintf('CHECKCODE DONE\n');" > $H/amr_checkcode.out 2>&1
grep -q "CHECKCODE DONE" $H/amr_checkcode.out || { say "STOP: checkcode did not finish (read amr_checkcode.out)"; exit 1; }
say "$(grep -A12 '^CHECKCODE prices.m' $H/amr_checkcode.out | tr '\n' '|' | cut -c1-600)"
if grep -A40 '^CHECKCODE prices.m' $H/amr_checkcode.out | grep -qi "parse\|invalid\|SYNER\|ENDCT\|NOPAR\|EOFER"; then say "STOP: checkcode reports a parse error in prices.m"; exit 1; fi
# (1) the light battery
say "L: run_light.sh AMRL1 start"
zsh auspac/run_light.sh AMRL1 > $H/AMRL1_light.out 2>&1
say "L: $(grep -h '^LIGHT VERDICT\|^LIGHT AMRL1' auspac/ledger/logs/AMRL1.light.txt 2>/dev/null | tail -3 | tr '\n' '|' | cut -c1-400)"
say "AMR LANDING QUEUE DONE"
