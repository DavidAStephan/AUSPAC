#!/bin/zsh
# mc_w3e_strips.sh -- v2: strips on the R0 joint (pf_exhibit_setup regenerates the MCE joint from it, so v1, which edited the MCE joint, was VACUOUS). DIAGNOSTIC (2026-11-30): which batch-A piece takes W3e's negative control under its floor at MCL1? Parameter strips on the generated
# MCE joint only (the R0 launch stays MCL1's: a read, not a measurement of record). The MCE joint is restored at the end. One MATLAB at a time.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence; M=$REPO/auspac/model/consumption_joint.mod
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
cp $M $EV/MCL1_r0_joint.keep; cp auspac/gates/pf_gates_auspac_report.txt $EV/MCL1_pf_gates.keep
strip() { # label, sed expression
  cp $EV/MCL1_r0_joint.keep $M; sed -i '' -E "$2" $M; echo "[$(date '+%H:%M:%S')] strip $1: $(diff $EV/MCL1_r0_joint.keep $M | grep -c '^>') line(s) changed"
  ( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/MCS2_$1.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/MCS2_$1_pf_gates.txt
  grep -E "run stamp|WALL W1 |WALL W2 |WALL W3e|W3E-R WARN|W3E-R WITNESS-NEG|W3E-R WITNESS \(v2" $EV/MCS2_$1_pf_gates.txt | cut -c1-330
}
strip THETA 's/^au_pcib_theta = 0\.16923;/au_pcib_theta = 0.185552;/'
strip TAXNP 's/^au_dis_tax_np = -0\.3586666666666666;/au_dis_tax_np = -0.3967851099830795;/'
strip GKM 's/^au_g_km = 0\.5536810775594332;/au_g_km = 0.5508253677238478;/'
cp $EV/MCL1_r0_joint.keep $M; cp $EV/MCL1_pf_gates.keep auspac/gates/pf_gates_auspac_report.txt; echo "[$(date '+%H:%M:%S')] MCE joint and gate report restored: $(git hash-object $M | cut -c1-12)"
