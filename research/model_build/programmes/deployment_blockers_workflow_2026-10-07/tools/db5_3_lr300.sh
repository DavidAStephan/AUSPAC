#!/bin/zsh
# db5_3_lr300.sh -- after DB5L1's D0 KILL (register §1.-774): the killed row LR4/eps_pibar_perm/MCE/AU_KB_NM at T = 300, on the DB5.3 clone and on
# a copy of the record, DIAGNOSTIC ONLY (the probe downgrades its own token when LR_ARMS/LR_REGIMES are set; it can never become D0).
S=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad
DB=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/deployment_blockers_workflow_2026-10-07; E=$DB/evidence/db5/killed_DB5L1
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$E/lr300${LR_SUFFIX:-}.log; : > $LOG
for pair in ${=LR_PAIRS:-"clone:$S/db5_3_clone/AUSPAC record:$S/db5_3_record"}; do lab=${pair%%:*}; R=${pair#*:}
  for T in 200 300; do
    echo "---- $(date '+%T') $lab T=$T" >> $LOG
    ( cd $R && LR_ARMS=eps_pibar_perm LR_REGIMES=MCE LR_T=$T $M -batch "run('auspac/probes/run_lr_probe.m')" > $E/lr_${lab}_T${T}.log 2>&1 )
    grep "LRROW | LR4 | eps_pibar_perm | MCE | AU_KB_NM\|LRROW | LR4 | eps_pibar_perm | MCE | AU_K \|LR NEUTRALITY PROBE" $R/auspac/probes/lr_neutrality_report.txt | cut -c1-200 >> $LOG
    cp $R/auspac/probes/lr_neutrality_report.txt $E/lr_neutrality_${lab}_T${T}.txt
  done
done
echo "LR300 END $(date '+%T')" >> $LOG
