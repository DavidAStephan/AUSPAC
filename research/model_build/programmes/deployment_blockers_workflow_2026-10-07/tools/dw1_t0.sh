#!/bin/zsh
# dw1_t0.sh -- ROW DW1 Tier 0 (PREREG_DW1.md): the dwelling real rates' deflator, two candidates (VE belief expected inflation, VX
# CPI ex-energy) on SCRATCH CLONES whose generated joint is edited in three equations (probe-only; no pilot), against the live record.
# Arms per tree: comp:oil_10pct_8q_ruleoff (R0) and class:eps_i (R0) through ir_probe. Score: dw1_score.py. Judge by STAMP tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/dw1
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$DB/evidence/dw1; mkdir -p $EV; LOG=$EV/t0_chain.log; : > $LOG
echo "DW1 T0 START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> $LOG
rm -rf $SCR; mkdir -p $SCR
for V in VE VX; do
  C=$SCR/$V/AUSPAC; mkdir -p $C/archive $C/research/comparators
  rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
  cp $REPO/archive/au_pac.mod $C/archive/; cp -R $REPO/archive/aux $C/archive/aux
  rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/comparators/comparator_overlays_2026-09-29 $C/research/comparators/
  python3 - $C/auspac/model/consumption_joint.mod $V <<'EOF' >> $LOG
import sys
p, V = sys.argv[1], sys.argv[2]; s = open(p).read()
if V == 'VE': lag = 'AU_BS_PI_GAP(-1)'; now = 'AU_BS_PI_GAP'
else:
    lag = '((AU_PI_GAP(-1)-au_cpi_w_en*(AU_PI_AU_EN(-1)-AU_PIBAR(-1)))/(1-au_cpi_w_en))'
    now = '((AU_PI_GAP-au_cpi_w_en*(AU_PI_AU_EN-AU_PIBAR))/(1-au_cpi_w_en))'
R = [("(1-au_rho_uc_tr)*(AU_I_GAP(-1)-AU_PI_GAP(-1))/100", f"(1-au_rho_uc_tr)*(AU_I_GAP(-1)-{lag})/100"),
     ("+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r", f"+(AU_I_GAP(-1)-{lag})/100*au_alpha_ph_r"),
     ("(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-AU_PI_GAP/100-AU_DLN_PH(-1)*au_c_eg_h", f"(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-{now}/100-AU_DLN_PH(-1)*au_c_eg_h")]
for o, n in R:
    assert s.count(o) == 1, o; s = s.replace(o, n)
open(p, 'w').write(s); print(V, 'joint edited in 3 equations')
EOF
  (cd $C && git init -q . 2>/dev/null)
done
echo "clones ready $(date '+%H:%M:%S')" >> $LOG
for T in live VE VX; do
  if [ $T = live ]; then MD=$REPO/auspac/model; else MD=$SCR/$T/AUSPAC/auspac/model; fi
  for A in "comp:oil_10pct_8q_ruleoff" "class:eps_i"; do
    tag="dw1_${T}_${A#*:}"
    ( cd $MD && IRP_ARM="$A" IRP_TAG="$tag" $M -batch "addpath('$DYN'); dynare_config; addpath('$MD'); addpath('$DB/tools'); ir_probe" > $EV/${tag}.log 2>&1 )
    echo "$(date '+%H:%M:%S') $tag: $(tail -1 $DB/evidence/probe/$tag/STAMP.txt 2>/dev/null)" >> $LOG
  done
done
python3 $DB/tools/dw1_score.py >> $LOG 2>&1
echo "DW1 T0 END $(date '+%H:%M:%S')" >> $LOG
