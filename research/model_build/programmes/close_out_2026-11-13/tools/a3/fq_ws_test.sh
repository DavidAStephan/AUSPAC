#!/bin/zsh
# fq_ws_test.sh -- ROW FQ (audit 2 finding C1; spec specs/a3/FQ.md): the row built in the dev workspace (a fresh sync of the live tree), the
# workspace pilot, the joint diff, the R0 no-shock path with the switch on and off in one tree, the R0 + MCE dev panel against the cached record
# panel, and the mining-trend extra arm at four weights (EXTRA_SET au_feer_qm=...; 1 = the model before the row). A READ: nothing in the live
# tree is written but the evidence folder. One MATLAB at a time.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/fq; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
# the record's panel on THIS tree (the cached one predates row DW2's MCE form and the DW2L1 launch calibration, under the same R0 joint hash)
( cd $WS && source auspac/aux/auspac_env.sh && cd auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/record_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/record_panel.log 2>&1 )
say "record panel on the live tree: $(grep -c 'DEV PANEL: DONE' $EV/record_panel.log) done"
A3_FQ_W=0 python3 $P/tools/a3/apply_FQ.py --root $WS > $EV/apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/apply.txt; exit 1; }
say "$(tail -1 $EV/apply.txt | cut -c1-200)"
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT GATE: ALL PASS" $EV/pilot.log || { say "STOP: the workspace pilot did not pass"; grep -n "rror\|assert" $EV/pilot.log | tail -5 | cut -c1-300; exit 0; }
grep -h "ROW FQ\|REVIEW ROW GA: X_AU_GAREF" $EV/pilot.log | sort -u | cut -c1-200
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/joint_diff.txt; say "joint diff: $(grep -c '^[<>]' $EV/joint_diff.txt) changed lines"
NDV="AU_FEER_L,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_YER,AU_HH_COR,AU_PI_AU,AU_U_GAP,AU_ABS_L"
for g in on off; do
  if [ $g = on ]; then S=""; else S="au_feer_qm_on=0"; fi
  ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS ND_T=200 ND_VARS=$NDV ND_SET="$S" ND_OUT=$EV/noshock_$g.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/noshock_$g.log 2>&1 )
done
say "no-shock path, switch on against off: $(python3 - <<PY
a=[l.split() for l in open('$EV/noshock_on.txt') if l.strip() and not l.startswith('#')]; b=[l.split() for l in open('$EV/noshock_off.txt') if l.strip() and not l.startswith('#')]
m=0.0
for x,y in zip(a,b):
    try: m=max(m,max(abs(float(p)-float(q)) for p,q in zip(x[1:],y[1:])))
    except ValueError: pass
print('largest difference %.2e over %d lines' % (m, len(a)))
PY
)"
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/R0_MCE_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/panel.log 2>&1 )
say "panel: $(grep -c 'DEV PANEL: DONE' $EV/panel.log) done"
python3 $WS/auspac/aux/dev_panel_diff.py $EV/record_panel.csv $EV/R0_MCE_panel.csv > $EV/panel_diff.txt 2>&1; say "$(tail -1 $EV/panel_diff.txt)"
for W in 1 0.5 0.25 0; do
  ( cd $WS/auspac/model && env EXTRA_ARMS=eps_qm_trend EXTRA_SET="au_feer_qm=$W" EXTRA_OUT=$EV/qm_trend_w$W.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/qm_trend_w$W.log 2>&1 )
  say "mining trend +5 %, weight $W: $(grep -E 'AU_NFA_GDP|AU_S_BAR|AU_X_NR ' $EV/qm_trend_w$W.txt | tr -s ' ' | cut -c1-140 | tr '\n' '|')"
done
say "FQ WS TEST END"
