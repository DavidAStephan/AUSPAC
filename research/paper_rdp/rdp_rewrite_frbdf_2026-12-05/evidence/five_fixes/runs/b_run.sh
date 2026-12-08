#!/bin/zsh
# b_run.sh <label> [ENV=VAL ...] -- five-fixes RUN B: one Tier D invocation (auspac/run_dev.sh) from the repo root, ONE MATLAB at a time.
# Copies the Tier D log(s), the R0 screen (Phase 1) and the variant csv(s) (Phase 2) into logs/. Judge by the DEV ... DONE token.
cd /Users/davidstephan/Documents/AUSPAC
O=research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs/logs; mkdir -p $O
L=$1; shift
echo "=== $L $(date '+%H:%M:%S') $*" >> $O/b_chain.txt
env "$@" caffeinate -ims zsh auspac/run_dev.sh $L > $O/$L.out 2>&1
tail -3 $O/$L.out >> $O/b_chain.txt
[ -f ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt ] && grep -q "DEV_MCE=1" <<< "$*" || cp ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt $O/${L}_r0_screen.txt
LG=$(ls -t ~/AUSPAC_devws/auspac/ledger/logs/DEV_${L}_*.log | head -1); cp ${LG%.log}* $O/ 2>/dev/null
echo "=== $L END $(date '+%H:%M:%S')" >> $O/b_chain.txt
