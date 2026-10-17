#!/bin/zsh
# sp_p0_t0.sh -- ROW SP.P0 Tier 0 (PREREG_SP_P0.md, Addendum A): a scratch copy (the clone recipe), the pilot run with a snapshot of
# data/dbase_updated.mat taken immediately BEFORE the price block (step 7c), then sp_p0_pacnls on that snapshot, in ONE MATLAB at a time.
# Judge by the token 'SP_P0 PACNLS: DONE' in evidence/sp_p/sp_p0_pacnls.txt and its mtime, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spp0; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_p; mkdir -p $EV; LOG=$EV/sp_p0_t0.log; : > $LOG
echo "SP_P0 T0 START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod)" >> $LOG
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 - $C/auspac/run_pilot.m <<'PY' >> $LOG 2>&1 || { echo "SP_P0 T0: STOP -- could not patch run_pilot.m" >> $LOG; exit 1; }
import sys; f = sys.argv[1]; s = open(f).read(); a = "    prices;\n"
assert s.count(a) == 1, 'anchor'
s = s.replace(a, "    copyfile(fullfile(root, 'data', 'dbase_updated.mat'), fullfile(root, 'data', 'dbase_pre_prices.mat'));   % SP.P0 scratch snapshot\n" + a)
open(f, 'w').write(s); print('patched run_pilot.m: snapshot before prices')
PY
echo "---- $(date '+%H:%M:%S') pilot in the scratch copy" >> $LOG
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/sp_p0_pilot.log 2>&1 )
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { echo "SP_P0 T0: STOP -- scratch pilot gate not ALL PASS" >> $LOG; exit 1; }
[ -f $C/auspac/data/dbase_pre_prices.mat ] || { echo "SP_P0 T0: STOP -- no snapshot" >> $LOG; exit 1; }
cp $C/auspac/data/dbase_updated.mat $C/auspac/data/dbase_post_pilot.mat; cp $C/auspac/data/dbase_pre_prices.mat $C/auspac/data/dbase_updated.mat
echo "---- $(date '+%H:%M:%S') Tier 0 on the pre-prices snapshot | scratch joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)" >> $LOG
caffeinate -i $M -batch "addpath('$P/tools'); sp_p0_pacnls('$EV/sp_p0_pacnls.txt', '$C/auspac')" >> $LOG 2>&1
echo "SP_P0 T0 END $(date '+%H:%M:%S')" >> $LOG
