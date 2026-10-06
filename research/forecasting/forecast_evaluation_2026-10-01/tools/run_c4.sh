#!/bin/zsh
# run_c4.sh ORIGIN -- CONTROL C4 (PREREG §9): T2 at ORIGIN on the real data and on a copy whose post-ORIGIN observations are x1.37.
set -u
O=${1:-2017Q4}
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/e89b6c86-858e-4907-a701-40f64d212f8c/scratchpad
python3 $FE/tools/make_perturbed_data.py $O $SCR/C4_data_$O
cp $SCR/C4_perturbation_$O.txt $FE/runs/controls/ 2>/dev/null || { mkdir -p $FE/runs/controls; cp $SCR/C4_perturbation_$O.txt $FE/runs/controls/; }
FE_KEEP=1 zsh $FE/tools/run_origin.sh T2 $O $FE/runs/controls/C4_real_$O
FE_KEEP=1 FE_TAG=_pert FE_DATA=$SCR/C4_data_$O zsh $FE/tools/run_origin.sh T2 $O $FE/runs/controls/C4_pert_$O
python3 $FE/tools/check_c4.py $O $SCR/fe_clones/T2_${O}/AUSPAC $SCR/fe_clones/T2_${O}_pert/AUSPAC $FE/runs/controls/C4_real_$O $FE/runs/controls/C4_pert_$O | tee $FE/runs/controls/C4_$O.txt
