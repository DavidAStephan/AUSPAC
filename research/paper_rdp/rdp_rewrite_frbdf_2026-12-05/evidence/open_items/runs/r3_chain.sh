#!/bin/zsh
# R3 chain: dev_panel MCE (T=100, eps_i and eps_s) in the clone, first the model of record's one-lead build, then the order-m build.
H="$(cd "$(dirname "$0")" && pwd)"; C=$H/clone
zsh $H/run_clone.sh panel M1REC 0 > $H/logs/R3_chain.txt 2>&1
cp $C/auspac/model/consumption_joint_mce.mod $H/logs/R3_mce_m1.mod
echo "m1 build vs tracked: $(git -C $C diff --quiet -- auspac/model/consumption_joint_mce.mod && echo IDENTICAL || echo DIFFERS)" >> $H/logs/R3_chain.txt
zsh $H/run_clone.sh panel ORDERM 1 >> $H/logs/R3_chain.txt 2>&1
cp $C/auspac/model/consumption_joint_mce.mod $H/logs/R3_mce_orderm.mod
echo "R3 CHAIN DONE $(date)" >> $H/logs/R3_chain.txt
