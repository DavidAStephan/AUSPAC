#!/bin/zsh
# hh3_d0_reads.sh <TAG> -- full battery HHF1 (2026-11-21): the two reads owed after a D0 kill on a household row (programme A3's practice):
#   (1) the R0 long-run probe to 100 years on all eighteen arms in the LIVE tree (MINI_T=400; the battery's own report is put back after);
#   (2) R0 strips through Tier D at T=200, eighteen arms: a null patch (the control), the row's two switches off, and each switch off alone.
# Reads, not walls; one MATLAB at a time; the long-run report of each kept in evidence/a3/landing.
set -u
TAG=${1:?tag}; LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; L=$LIVE/research/model_build/programmes/close_out_2026-11-13/evidence/a3/landing
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
cd $LIVE
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
cp auspac/probes/lr_neutrality_report.txt $L/${TAG}_lr_report_keep.txt
MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $L/${TAG}_q400_R0.log 2>&1
cp auspac/probes/lr_neutrality_report.txt $L/${TAG}_q400_R0_report.txt; cp $L/${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
echo "[$(date '+%H:%M:%S')] Q400 R0: $(grep -h 'LR NEUTRALITY PROBE' $L/${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
one() {   # $1 = strip label, $2 = DEV_SET ('' = the null patch)
  pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
  DEV_SET="$2" DEV_LR_ARMS=$ARMS caffeinate -ims zsh auspac/run_dev.sh ${TAG}S$1 > $L/${TAG}_strip_$1.log 2>&1
  cp $WS/auspac/probes/lr_neutrality_report.txt $L/${TAG}_strip_$1_lr.txt; cp $WS/auspac/probes/class_table_r0_screen.txt $L/${TAG}_strip_$1_ct.txt 2>/dev/null
  echo "[$(date '+%H:%M:%S')] strip $1 ($2): $(tail -1 $L/${TAG}_strip_$1.log | cut -c1-90) | $(sed -n 2p $L/${TAG}_strip_$1_lr.txt | cut -c1-80)"
}
one NULL ""
one HH "au_hh3_on=0,au_hh_np=0"
one NP "au_hh_np=0"
one ST "au_hh3_on=0"
echo "[$(date '+%H:%M:%S')] HH3 D0 READS END ($TAG)"
