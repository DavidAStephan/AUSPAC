#!/bin/zsh
# bv3_d0.sh -- BV3-D0 (record base only; specs/BV3_SPEC.md sections 6 PL1/PL1b and 9): ONE Tier D sweep, DEV_MCE=1, two variants against the CACHED
# record panel: variant 1 the NULL (au_ecm_pac_l=0.30, the compiled value) and variant 2 the PLANT (au_ecm_pac_l=0.05, parameter only: void as
# economics, a plant for the unemployment-sign reader). DEV_PATHS collects two blocks, null then plant; block 1 is the record base's paths for K1.
# Then bv3_usign.py: PL1 (plant vs null) must FIRE, the null against itself must NOT FIRE, PL1b (R378's fall planted on the null) must FIRE.
# Tokens, never exit codes. One MATLAB at a time. 'BV3 D0: DONE' prints ONLY when every control holds (fix round 2026-12-03, finding BV3.4):
# run_dev.sh's token, two path blocks (bv3_usign.py asserts the count), each of the three reader outputs ends 'BV3 USIGN: DONE' with no STOP line,
# the null against itself DOES NOT FIRE and PL1b FIRES. PL1 not firing while PL1b fires is a REPORT, not a stop (spec section 6).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; PR=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; TOOLS=$PR/build/BV3/tools; EV=$PR/evidence; WS=$HOME/AUSPAC_devws
say() { echo "[$(date '+%m-%d %H:%M:%S')] BV3 D0: $*"; }
# finding BV3.6: clear every model switch, Tier D and probe variable the calling shell may carry (AUSPAC_LK/IHT/R1_NATIVE/CYX/RKBB/REBASE_*, DEV_PATCH,
# LR_T, PF_*): run_dev.sh and the blocks read them, so a stray one would build or read a model other than the record's
clean_env() { local v; local -a cl; cl=(); for v in ${(k)parameters[(I)AUSPAC_*]} ${(k)parameters[(I)PF_*]} ${(k)parameters[(I)DEV_*]} ${(k)parameters[(I)MINI_*]} ${(k)parameters[(I)LR_*]} ${(k)parameters[(I)NL5_*]}; do case $v in AUSPAC_MATLAB|AUSPAC_DYNARE) ;; *) cl+=$v; unset $v;; esac; done; say "environment cleared: ${cl[*]:-nothing was set}"; }
cd $REPO; clean_env; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
pmset -g batt | head -1 | grep -q "AC Power" || { say "STOP: not on AC power ($(pmset -g batt | tail -1 | cut -c1-60)): a long run on battery stalled the 11-30 night (as bv_ws.sh)"; exit 1; }
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)
[ -s $WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv ] || { say "STOP: no cached record panel for $REC (run_dev.sh would append the record's paths as a third block)"; exit 1; }
[ -e $EV/BV3_D0.out ] && { say "STOP: evidence/BV3_D0.out exists (D0 ran); move it aside to re-run"; exit 1; }
mkdir -p $EV; rm -f $EV/BV3_D0_paths.txt
say "start | record $REC | $(pmset -g batt | tail -1 | cut -c1-60)"
DEV_MCE=1 DEV_SKIP_LR=1 DEV_SWEEP="au_ecm_pac_l=0.30;au_ecm_pac_l=0.05" DEV_PATHS=$EV/BV3_D0_paths.txt caffeinate -ims zsh auspac/run_dev.sh BV3D0 > $EV/BV3_D0.out 2>&1
grep -q "DEV BV3D0: DONE" $EV/BV3_D0.out || { say "STOP: run_dev.sh did not finish (read $EV/BV3_D0.out)"; exit 1; }
say "$(grep -E 'DEV_SET|DEV PANEL DIFF' $EV/BV3_D0.out | cut -c1-140 | tr '\n' '|')"
python3 $TOOLS/bv3_usign.py $EV/BV3_D0_paths.txt:1/2 $EV/BV3_D0_paths.txt:2/2 > $EV/BV3_D0_PL1.txt 2>&1
python3 $TOOLS/bv3_usign.py $EV/BV3_D0_paths.txt:1/2 $EV/BV3_D0_paths.txt:1/2 > $EV/BV3_D0_null.txt 2>&1
python3 $TOOLS/bv3_usign.py $EV/BV3_D0_paths.txt:1/2 $EV/BV3_D0_paths.txt:1/2 --plant > $EV/BV3_D0_PL1b.txt 2>&1
for f in PL1 null PL1b; do say "$f: $(grep -E '^K1 \(|STOP' $EV/BV3_D0_$f.txt | tr '\n' ' ')"; done
for f in PL1 null PL1b; do   # a reader STOP (block count, a missing row) or a crash: no verdict was read
  grep -q "STOP" $EV/BV3_D0_$f.txt && { say "STOP: bv3_usign.py stopped on $f: $(grep -h -m2 'STOP' $EV/BV3_D0_$f.txt | cut -c1-200 | tr '\n' ' ')"; exit 1; }
  grep -q "BV3 USIGN: DONE" $EV/BV3_D0_$f.txt || { say "STOP: bv3_usign.py did not finish on $f (read $EV/BV3_D0_$f.txt)"; exit 1; }
done
grep -q "K1 (R0+MCE): DOES NOT FIRE" $EV/BV3_D0_null.txt || { say "STOP: the reader fires on the null against itself"; exit 1; }
grep -q "K1 (R0+MCE): FIRES" $EV/BV3_D0_PL1b.txt || { say "STOP: PL1b does not fire -- the reader has no power"; exit 1; }
grep -q "K1 (R0+MCE): FIRES" $EV/BV3_D0_PL1.txt || say "REPORT (not a stop): PL1 does not fire but PL1b does -- the Tier D plant was too weak (spec section 6)"
say "BV3 D0: DONE"
