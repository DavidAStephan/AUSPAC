#!/bin/zsh
# rv_queue1.sh -- RDP review rows (register 1.-1236): the Tier D reads after RVT2, ONE MATLAB at a time, each against the cached record panel (RVT0).
#   RVT3  D6  market-sector capital deepening (patch rv6, zero-fill for the new identity state), R0 + MCE, all 18 LR arms
#   FQ    D4  the mining-trend arm at au_theta_feer live (0.67477) and two au_feer_qm weights -> row FQ's rule (Q200 NFA zero), linear
#   RVT4  D4  au_theta_feer live + the recalibrated au_feer_qm, R0 + MCE, all 18 LR arms
#   RVT5  D9  household stock propensities at the stated basis 0.0079, R0 + MCE, all 18 LR arms (a sensitivity read, no change proposed)
#   RVT6  D11 the import ECM proxy at the pre-2020 fit (speed 0.3278, lag 0.0971), R0 + MCE, all 18 LR arms (sizes option b)
# READS ONLY: nothing in the live tree is written but this programme's evidence folder. Tokens, never exit codes.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; P=$LIVE/research/model_build/programmes/rdp_review_rows_2026-12-02; EV=$P/evidence; WS=$HOME/AUSPAC_devws
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $LIVE; source auspac/aux/auspac_env.sh
while pgrep -f 'run_dev.sh RVT2' > /dev/null; do sleep 20; done
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
dev() {   # $1 label; the rest: env assignments
  local L=$1; shift
  env "$@" DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/${L}_paths.txt caffeinate -ims zsh auspac/run_dev.sh $L > $EV/$L.out 2>&1
  cp $WS/auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_report.txt 2>/dev/null
  say "$L: $(grep -E "DEV PANEL DIFF:|LR NEUTRALITY|DEV $L: (DONE|STOP)|did not finish|FAILED" $EV/$L.out | cut -c1-170 | tr '\n' '|')"
}
dev RVT3 AUSPAC_SCRATCH_ZERO_FILL=1 DEV_PATCH=$P/patches/rv6_market_deepening.py
# ---- D4: row FQ's rule at the live theta
TH=0.674773791065510
cp $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod; rsync -a $LIVE/auspac/parity/ $WS/auspac/parity/; rsync -a $LIVE/auspac/probes/ $WS/auspac/probes/
for W in 0.186 0; do
  ( cd $WS/auspac/model && env EXTRA_ARMS=eps_qm_trend EXTRA_SET="au_theta_feer=$TH,au_feer_qm=$W" EXTRA_OUT=$EV/FQ_qm_trend_w$W.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/FQ_qm_trend_w$W.log 2>&1 )
  say "mining trend +5 %, theta $TH, weight $W: $(grep -E '^  AU_NFA_GDP|^  AU_S_BAR' $EV/FQ_qm_trend_w$W.txt | tr -s ' ' | tr '\n' '|' | cut -c1-200)"
done
QM=$(python3 - <<PY
def q200(f):
    for l in open(f):
        if l.strip().startswith('AU_NFA_GDP'): return float(l.split()[-1])
a, b = q200('$EV/FQ_qm_trend_w0.186.txt'), q200('$EV/FQ_qm_trend_w0.txt')
w = 0.186 - a*(0.186 - 0.0)/(a - b)   # linear in the weight (row FQ: exactly linear)
print('%.4f' % w)
PY
)
say "row FQ's rule at the live theta: au_feer_qm = $QM (Q200 NFA zero on the +5 % mining-trend arm, linear in the weight)"
( cd $WS/auspac/model && env EXTRA_ARMS=eps_qm_trend EXTRA_SET="au_theta_feer=$TH,au_feer_qm=$QM" EXTRA_OUT=$EV/FQ_qm_trend_w$QM.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/FQ_qm_trend_w$QM.log 2>&1 )
say "control at $QM: $(grep -E '^  AU_NFA_GDP' $EV/FQ_qm_trend_w$QM.txt | tr -s ' ' | cut -c1-200)"
echo $QM > $EV/FQ_weight.txt
dev RVT4 DEV_SET="au_theta_feer=$TH,au_feer_qm=$QM"
dev RVT5 DEV_SET="au_hh_gn=0.0079,au_hh_gi=0.0079,au_hh_gh=0.0079"
dev RVT6 DEV_SET="au_ecm_pac_m=0.3278,au_m_pac_L1=0.0971"
say "RV QUEUE 1 END"
