#!/bin/zsh
S=/private/tmp/claude-501/s/906467884473/scratchpad/lr5
cd /Users/davidstephan/Documents/AUSPAC
for th in 0.30 0.0 0.6748; do
  lab=LR5TH${th//./p}
  DEV_SET="au_theta_feer=$th" DEV_LR_ARMS=eps_wdr_perm,eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm zsh auspac/run_dev.sh $lab > $S/$lab.out 2>&1
  cp ~/AUSPAC_devws/auspac/probes/lr_neutrality_report.txt $S/lr_$lab.txt
  cp ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt $S/ct_$lab.txt 2>/dev/null
done
echo SWEEP DONE
