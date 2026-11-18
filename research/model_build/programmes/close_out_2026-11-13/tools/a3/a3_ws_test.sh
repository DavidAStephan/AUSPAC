#!/bin/zsh
# a3_ws_test.sh <label> -- programme A3 (2026-11-17; adapted from oi_ws_test.sh): the LANDING FORM of a batch built in the dev workspace, not the live tree.
#   env A3_APPLY="apply_CW.py apply_GK.py ..." (scripts in tools/a3), A3_GATES="au_cwg_on=0,..." (the gap-form rows' switches, for the one-tree no-shock control), A3_PFG=1 (the forward walls at the end), A3_LR=1 (the R0 long-run mini on every level arm).
#   fresh sync, tools/apply_FI.py --root <workspace> [arguments], the workspace pilot, the joint diff against the live joint, the R0 no-shock path with the
#   row's gates on and off in ONE tree (a gap-form row must not move it), row GA's control arm, the R0 + MCE panel against the cached record panel, the
#   sector / input-output / current-account probes. One MATLAB at a time; each leg judged by its token. Evidence: evidence/oi/<label>_*. The arm read at the end is the permanent 10 % commodity rise (the row is zero off mining).
set -u
L=${1:?label}; shift
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/ws; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)
mkdir -p $WS/research/comparators/comparator_overlays_2026-09-29 $WS/devcache
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cp $LIVE/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $WS/research/comparators/comparator_overlays_2026-09-29/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $LIVE/research/$RD ] && { mkdir -p $WS/research/$(dirname $RD); rsync -a --delete --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $LIVE/research/$RD/ $WS/research/$RD/; }
done
: > $EV/${L}_apply.txt; for A in ${=A3_APPLY}; do python3 $P/tools/a3/$A --root $WS >> $EV/${L}_apply.txt 2>&1 || { say "STOP: apply failed ($A)"; tail -5 $EV/${L}_apply.txt; exit 1; }; done
say "$(tail -1 $EV/${L}_apply.txt | cut -c1-220)"
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${L}_pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/${L}_pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT GATE: ALL PASS" $EV/${L}_pilot.log || { say "STOP: the workspace pilot did not pass"; grep -n "rror\|assert" $EV/${L}_pilot.log | tail -5 | cut -c1-300; exit 0; }
grep -h "apply_review_rows ROW \(CW\|GK\|UIP\|IKN\|IQ\|IY\|KD\)\|auspac_baseline ROW \(CW\|GK\|UIP\|IKN\|IQ\|IY\|KD\)\|ROW XT\|ROW GST\|ROW USR\|ROW IGE\|ROW CF0\|REVIEW ROW 1.7b ships\|SET RULE" $EV/${L}_pilot.log | cut -c1-260
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/${L}_joint_diff.txt; say "joint diff: $(grep -c '^[<>]' $EV/${L}_joint_diff.txt) changed lines"
NDV="AU_HH_COR,AU_YER,AU_PROPN,AU_PROP_H_REAL_GAP,AU_OWN_N,AU_TR_H_REAL_GAP,AU_NFA_GDP,AU_INC_OUT_GAP,AU_TAU_G_GAP,AU_S_GAP,AU_PI_AU,AU_U_GAP"
for g in on off; do
  if [ $g = on ]; then S=""; else S="${A3_GATES:-}"; fi
  ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS ND_T=200 ND_VARS=$NDV ND_SET="$S" ND_OUT=$EV/${L}_noshock_$g.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/${L}_noshock_$g.log 2>&1 )
done
say "no-shock path, gates on against off (one tree): $(python3 - <<PY
a=[l.split() for l in open('$EV/${L}_noshock_on.txt') if l.strip() and not l.startswith('#')]; b=[l.split() for l in open('$EV/${L}_noshock_off.txt') if l.strip() and not l.startswith('#')]
out=[]
for x,y in zip(a,b):
    assert x[0]==y[0]
    try: u=[float(v) for v in x[1:]]; w=[float(v) for v in y[1:]]
    except ValueError: continue
    m=max(abs(p-q)/max(1e-9,abs(q)) if abs(q)>1e-3 else abs(p-q) for p,q in zip(u,w))
    out.append('%s %.1e' % (x[0],m))
print('; '.join(out))
PY
)"
mkdir -p $EV/${L}_gsus
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS COMPARM_ONLY=fisc_1pct_sustained_endo COMPARM_REGIMES=R0 COMPARM_OUTDIR=$EV/${L}_gsus COMPARM_SUFFIX=ws caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); comparator_arms_probe_x" > $EV/${L}_gsus/run.log 2>&1 )
say "control on this form: year-25 GDP $(python3 -c "
import csv
for r in csv.DictReader(open('$EV/${L}_gsus/auspac_ddform_ws.csv')):
    if r['h']=='99' and r['variable']=='gdp': print(r['value'])")"
rm -f $EV/${L}_paths_R0_MCE.txt
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/${L}_R0_MCE_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    DEV_PATHS=$EV/${L}_paths_R0_MCE.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/${L}_panel.log 2>&1 )
say "panel: $(grep -c 'DEV PANEL: DONE' $EV/${L}_panel.log) done"
python3 $WS/auspac/aux/dev_panel_diff.py $WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv $EV/${L}_R0_MCE_panel.csv > $EV/${L}_panel_diff.txt 2>&1; say "$(tail -1 $EV/${L}_panel_diff.txt)"
caffeinate -dims zsh auspac/run_sector_probe.sh > $EV/${L}_sector_probe.log 2>&1
say "$(python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-220)"; say "$(python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-220)"; say "$(python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-200)"
V="AU_REV_RES_GAP,AU_OWN_N,AU_TR_H_REAL_GAP,AU_PROP_H_REAL_GAP,AU_YH_DIS_REP,AU_NFA_GDP,log:AU_VN_M,log:AU_GOS_M,log:AU_PROPN,log:AU_HH_COR,log:AU_YER,AU_DWH_REAL,AU_YH_INC_AGG,AU_S_H_GAP,log:AU_VN_DW"
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS IV_TAG=$L IV_T=120 IV_Q="1 4 8 20 40 80 120" IV_EXO="res_AU_PCOM_BAR:0.1,res_AU_PCOM_STEP:0.1" IV_VARS="$V" IV_OUT=$EV/${L}_pcom_arm.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$P/tools'); irf_vars" > $EV/${L}_pcom_arm.log 2>&1 )
say "permanent commodity arm (+10 %, R0): consumption $(grep 'AU_HH_COR' $EV/${L}_pcom_arm.txt | cut -c27-110)"
if [ "${A3_PFG:-0}" = 1 ]; then
  ( cd $WS && env PF_SETUP_CACHE=1 caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates_workspace.txt
  say "forward walls (workspace): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS \(v2|^PF GATES' $EV/${L}_pf_gates_workspace.txt | tr '\n' '|' | cut -c1-420)"
  say "W3e by host (EVERY host; the ruling opens the price host only):"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
fi
if [ "${A3_LR:-0}" = 1 ]; then
  ( cd $WS && MINI_REGIMES=R0 MINI_ARMS=${A3_LR_ARMS:-eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar,eps_eff_wdr,eps_s,eps_pibar_perm,eps_tot_perm,eps_i,eps_g} caffeinate -dims zsh auspac/run_mini.sh A3WS_${L} > $EV/${L}_lr_mini.log 2>&1 )
  cp $WS/auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_R0_report.txt 2>/dev/null
  say "R0 long-run mini: $(grep -h 'LR NEUTRALITY PROBE' $EV/${L}_lr_mini.log | tail -1 | cut -c1-170)"; grep -hE "FAIL" $EV/${L}_lr_mini.log | grep "Q(T)" | sort -u | cut -c1-160
fi
say "WS TEST END ($L)"
