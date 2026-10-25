#!/bin/zsh
# sp_ld2_clone.sh -- ROW SP.LD2 Tier 0 (PREREG_SP_LD2.md; R342) on the scratch clone: the import-price history families switched back to their LAW, one at
# a time, each through the full pilot + recalibration; YUP and the R0 launch path per variant. Clone only.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_ld2; mkdir -p $EV; LOG=$EV/ld2.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.LD2: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.LD2 START $(date '+%m-%d %H:%M:%S') | live HEAD $(git -C $REPO log --oneline -1 | cut -c1-12)"
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
git -C $C fetch -q $REPO HEAD && git -C $C reset -q --hard FETCH_HEAD || stop "sync"
python3 - "$C/auspac/blocks/prices.m" <<'PY' || stop "patch"
import sys; f=sys.argv[1]; s=open(f,encoding='utf-8').read()
a="pmne(finpm) = h2a_ne(finpm); pme(finpm) = h2a_e(finpm);\n"
b=("ld2 = getenv('AUSPAC_LD2_REVERT');   % ROW SP.LD2 DIAGNOSTIC (clone only): keep the LAW history for a family\n"
   "if ~any(strcmp(ld2, {'ne', 'both'})), pmne(finpm) = h2a_ne(finpm); end\n"
   "if ~any(strcmp(ld2, {'e', 'both'})), pme(finpm) = h2a_e(finpm); end\n"
   "fprintf('prices ROW SP.LD2: import families on data except [%s]\\n', ld2);\n")
assert s.count(a)==1; s=s.replace(a,b); open(f,'w',encoding='utf-8').write(s)
PY
for V in control both ne e; do
  if [ $V = control ]; then unset AUSPAC_LD2_REVERT; else export AUSPAC_LD2_REVERT=$V; fi
  ( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot_$V.log 2>&1 )
  grep -h "ROW SP.LD2" $EV/pilot_$V.log | sort -u | head -1 >> $LOG
  grep -q "PILOT: ABORTED" $EV/pilot_$V.log && { say "[$V] PILOT ABORTED"; grep -A5 "PILOT: ABORTED" $EV/pilot_$V.log | head -6 >> $LOG; continue; }
  ( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal_$V.log 2>&1 )
  say "[$V] $(date '+%H:%M') blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12) | $(grep -h -E '^(YUP_REF|NADD_REF|MUP_REF)=' $C/auspac/parity/rebase_calibration.txt | tr '\n' ' ')"
  ( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('$C/auspac/model'); addpath('$P/tools/launchdiag'); launch_comp" > $EV/launch_$V.log 2>&1 )
  grep -h "^LC AU_\(YER\|HH_COR\|IB_NM\|IH\|X\|M\) " $EV/launch_$V.log | cut -c1-200 | sed "s/^/[$V] /" >> $LOG
done
unset AUSPAC_LD2_REVERT
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.LD2 END $(date '+%H:%M:%S')"
