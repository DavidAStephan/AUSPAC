#!/bin/zsh
# a3_strips.sh <TAG> -- programme A3 (2026-11-19): R0 strips of a landed batch on the LIVE record through Tier D (auspac/run_dev.sh), every long-run arm,
# T=200. Each strip switches ONE component of the batch back (a parameter of the generated joint) and keeps the dev loop's long-run report beside its log
# in evidence/a3/landing. A null patch runs first (the control: Tier D against the record it was synced from). A read, not a wall; one MATLAB at a time.
set -u
TAG=${1:?tag}; LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; L=$LIVE/research/model_build/programmes/close_out_2026-11-13/evidence/a3/landing
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
cd $LIVE
one() {   # $1 = strip label, $2 = DEV_SET ('' = the null patch)
  pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
  DEV_SET="$2" DEV_LR_ARMS=$ARMS caffeinate -dims zsh auspac/run_dev.sh ${TAG}S$1 > $L/${TAG}_strip_$1.log 2>&1
  cp $WS/auspac/probes/lr_neutrality_report.txt $L/${TAG}_strip_$1_lr.txt; cp $WS/auspac/probes/class_table_r0_screen.txt $L/${TAG}_strip_$1_ct.txt 2>/dev/null
  echo "[$(date '+%H:%M:%S')] strip $1 ($2): $(tail -1 $L/${TAG}_strip_$1.log | cut -c1-90) | $(sed -n 2p $L/${TAG}_strip_$1_lr.txt | cut -c1-80)"
}
one NULL ""
one INV "au_inv_kn_on=0,au_inv_k_on=0,au_inv_y_on=0"
one PHR "au_alpha_ph_r=-0.1360440740202348"
one GA "au_ga_theta=1.7"
one IKN "au_inv_kn_on=0"
one IQ "au_inv_k_on=0"
one IY "au_inv_y_on=0"
echo "[$(date '+%H:%M:%S')] A3 STRIPS END ($TAG)"
