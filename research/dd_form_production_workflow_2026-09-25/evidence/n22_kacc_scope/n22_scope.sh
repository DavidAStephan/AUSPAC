#!/bin/zsh
# N2.2 scoping (MEASUREMENT ONLY, no landing): the eps_pibar_au LR3 family's terminal traces vs lambda_kacc. Tree restored after each.
set -u
cd /Users/davidstephan/Documents/AUSPAC
S=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/2a7d6837-44d2-4d9e-90b5-211a08395bcc/scratchpad
M=/Applications/MATLAB_R2026a.app/bin/matlab
caffeinate -i -w $$ &
for K in 0.10 0.20 0.40; do
  echo "== $(date +%H:%M:%S) kacc $K"
  python3 - "$K" <<'PY'
import sys; K=sys.argv[1]; p='dd_twin/blocks/business_inv.m'; s=open(p).read()
a="set_param_value('au_binv_kacc',    pprod('lambda_kacc'));"; b="abs(pval('au_binv_kacc') - pprod('lambda_kacc')) < 1e-12"
assert s.count(a)==1 and s.count(b)==1
s=s.replace(a,"set_param_value('au_binv_kacc',    %s);   %% N2.2 SCOPING ONLY" % K).replace(b,"abs(pval('au_binv_kacc') - %s) < 1e-12" % K)
open(p,'w').write(s)
PY
  $M -batch "run('dd_twin/run_pilot.m')" > $S/n22_pilot_$K.log 2>&1
  if grep -q "PILOT: ABORTED" $S/n22_pilot_$K.log; then echo "   pilot ABORTED"; git checkout -- dd_twin; continue; fi
  zsh dd_twin/run_unconditional.sh 200 > $S/n22_uncond_$K.log 2>&1
  MINI_ARMS=eps_pibar_au,eps_pop_bar_B,eps_i zsh dd_twin/run_mini.sh n22k$K > /dev/null 2>&1
  cp dd_twin/probes/lr_neutrality_report.txt $S/n22_lr_$K.txt
  grep "LR NEUTRALITY PROBE" $S/n22_lr_$K.txt | tail -1
  git checkout -- dd_twin; rm -f dd_twin/MINI_n22k*.log
done
echo "== $(date +%H:%M:%S) done; model $(git hash-object dd_twin/model/consumption_joint.mod | cut -c1-12)"
