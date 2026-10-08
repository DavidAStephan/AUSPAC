#!/bin/zsh
# waits for the DB4.1 T1 fill to end (one MATLAB at a time), then runs the DB5.3 clone chain
DB=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
until grep -q "DB41 T1 FILL END" $DB/evidence/db4/db41_T1/chain.log 2>/dev/null; do sleep 20; done
caffeinate -i zsh $DB/tools/db5_3_clone.sh
