#!/bin/zsh
# rvx_w3e_bisect.sh -- DIAGNOSTIC, no live change. RVXL1 (the owed landing battery for R375/R376/R379/R380/R381) KILLED at D5 on PF wall W3e:
# W3E-R neutrality FAIL on AU_HH_COR (rho1 0.99818 > 0.99288) and AU_IH (rho2 1.00000), every host PASS on the record (RVGL1, 3915c7383beb).
# Bisect by parameter switches in a scratch clone (the MCE variant is generated from consumption_joint.mod by build_joint_mce, so a value edit
# in the clone's joint reaches the wall): V1 R381 off (au_pc_en = au_pc_food = 0, the AU_PI_C/AU_PI_AU_CORE equations revert exactly);
# V2 R380 off (b3_c 0.0265); V3 R376 off (au_taylor_rho 0.961496); V4 R379 off (au_l_pac_L1 0.798 with the h_pac_l vectors and GN constant of
# 097dee14's joint). None off => R375 (a timing change, not parameter-switchable). run_pf_gates_only per variant; judge by 'WALL W3e :'.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rvx_w3e; C=$SCR/AUSPAC
EV=$P/evidence/rvx/w3e_bisect; mkdir -p $EV; LOG=$EV/bisect.log; : > $LOG
say() { echo "$*" >> $LOG; }
rm -rf $SCR; mkdir -p $C/archive
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
J=$C/auspac/model/consumption_joint.mod; cp $J $SCR/live_joint.mod
setp() { python3 - "$J" "$@" <<'PY'
import sys, re
f = sys.argv[1]; t = open(f).read()
for kv in sys.argv[2:]:
    k, v = kv.split('=', 1)
    t2, n = re.subn(r'^%s = [-+0-9.eE]+;' % re.escape(k), '%s = %s;' % (k, v), t, flags=re.M)
    assert n == 1, 'param %s: %d matches' % (k, n); t = t2
open(f, 'w').write(t)
PY
}
V4=($(sed -E 's/^([A-Za-z0-9_]+) = ([-+0-9.eE]+);$/\1=\2/' $P/evidence/rvx/v4_r379_off_params.txt))
for V in V1 V2 V3 V4; do
  cp $SCR/live_joint.mod $J
  case $V in
    V1) setp au_pc_en=0 au_pc_food=0 ;;
    V2) setp b3_c=0.0265 ;;
    V3) setp au_taylor_rho=0.9614959988949645 ;;
    V4) setp $V4 ;;
  esac || { say "$V: param edit FAILED"; continue; }
  say "---- $V $(date '+%H:%M:%S') | joint $(git hash-object $J) | swap $(sysctl -n vm.swapusage)"
  rm -f $C/auspac/gates/pf_gates_auspac_report.txt
  ( cd $C && PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/$V.log 2>&1 )
  cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/${V}_pf_gates_report.txt 2>/dev/null
  grep -h "PF GATES: ABORTED" $EV/$V.log >> $LOG
  grep -h "^    AU_[A-Z_]* *ec .*rho1\|WALL W3e" $EV/${V}_pf_gates_report.txt >> $LOG
done
cp $SCR/live_joint.mod $J; say "W3E BISECT END $(date '+%H:%M:%S')"
