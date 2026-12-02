#!/bin/zsh
# rv_post.sh -- RDP review, after the RDRL1 landing tail (register 1.-1237). One MATLAB at a time; tokens, never exit codes.
#   P1 the INSTRUMENT rows on the landed record: RV17 (class_table_probe.m scores R0 on its own extremum) and RV19 (the two monetary class bands from
#      one digitisation); the class table re-run in all three regimes on the SAME joint; the scoreboard read; the D3 changes listed (the re-pin is by hand)
#   P2 D12, A READ: the PAC speeds at their native fits (au_ecm_pac_pq 0.0251, au_ecm_pac_binv 0.052) in the Tier D workspace with the PILOT (re-mint, au_pq_rer
#      re-derived by its own formula), the R0 + MCE dev panel against the record's (cached by a DEV_MCE null), and the forward walls. Nothing in the live tree.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02; EV=$P/evidence; WS=$HOME/AUSPAC_devws
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
# ---- P1
cp auspac/probes/class_table_report.txt $EV/RDRL1_class_table_before_RV17.txt
python3 $P/patches/rv17_r0_own_extremum.py auspac/probes/class_table_probe.m
python3 $P/patches/rv19_monetary_bands.py auspac/parity/class_bands.txt
$AUSPAC_MATLAB -batch "r=checkcode('$REPO/auspac/probes/class_table_probe.m','-id'); m={r.message}; bad=any(startsWith(m,'Parse error')|contains(m,'Invalid')); fprintf('CC bad=%d\n',bad)" > $EV/RV17_cc.log 2>&1
grep -q "CC bad=0" $EV/RV17_cc.log || { say "STOP: class_table_probe.m checkcode"; exit 1; }
( export PF_SETUP_CACHE=1; caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/RV17_classtab.log 2>&1 )
[ auspac/probes/class_table_report.txt -nt $EV/RDRL1_class_table_before_RV17.txt ] || { say "STOP: the class table did not rewrite"; exit 1; }
cp auspac/probes/class_table_report.txt $EV/RV17_class_table.txt
python3 auspac/aux/check_three_regime.py > $EV/RV17_scoreboard.txt 2>&1
grep -E "D1:|D2':|D3:|INSIDE|⛔|NEW LOSS|REGAINED|KILL" $EV/RV17_scoreboard.txt | head -30 | cut -c1-220
python3 auspac/aux/class_table_diff3.py $EV/RDRL1_class_table_before_RV17.txt auspac/probes/class_table_report.txt --top 40 | cut -c1-160
say "P1 DONE"
# ---- P2 D12: the record's R0 + MCE panel cached by a DEV_MCE null on the landed record
DEV_MCE=1 DEV_SKIP_LR=1 caffeinate -ims zsh auspac/run_dev.sh NULLM_RDRL1 > $EV/NULLM_RDRL1.out 2>&1
say "MCE null on RDRL1: $(grep -E 'DEV PANEL DIFF:|DONE' $EV/NULLM_RDRL1.out | cut -c1-150 | tr '\n' '|')"
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); RCSV=$(ls $WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv 2>/dev/null)
[ -n "$RCSV" ] || { say "STOP: no cached record panel for $REC"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
python3 - <<PY
import re
p='$WS/auspac/blocks/prices.m'; t=open(p).read(); a="'au_ecm_pac_pq', 0.05, ..."; assert t.count(a)==1; open(p,'w').write(t.replace(a,"'au_ecm_pac_pq', 0.0250956065, ...   % D12 READ (workspace only): the native fit"))
p='$WS/auspac/blocks/business_inv.m'; t=open(p).read()
for a,b in [("set_param_value('au_ecm_pac_binv', 0.07);","set_param_value('au_ecm_pac_binv', 0.0519664331);   % D12 READ (workspace only): the native fit"),("port_ok = abs(pval('au_ecm_pac_binv') - 0.07) < 1e-12","port_ok = abs(pval('au_ecm_pac_binv') - 0.0519664331) < 1e-12")]:
    assert t.count(a)==1, a; t=t.replace(a,b)
open(p,'w').write(t); print('D12 workspace edits applied')
PY
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/D12_ws_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/D12_ws_pilot.log && { say "D12 STOP: the workspace pilot ABORTED: $(grep -h -A4 'PILOT: ABORTED' $EV/D12_ws_pilot.log | head -6 | cut -c1-250)"; exit 0; }
grep -q "PILOT GATE: ALL PASS" $WS/auspac/gates/pilot_gate_report.txt || { say "D12 STOP: the workspace pilot gate"; exit 0; }
say "D12 workspace pilot PASS; $(grep -E '^(au_ecm_pac_pq|au_ecm_pac_binv|au_pq_rer) =' $WS/auspac/model/consumption_joint.mod | cut -c1-40 | tr '\n' ' ')"
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/D12_panel.csv DEV_IMPULSES=$REPO/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= DEV_PATHS=$EV/D12_paths.txt \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/D12_panel.log 2>&1 )
grep -q "DEV PANEL: DONE" $EV/D12_panel.log || { say "D12 STOP: the panel did not finish"; exit 0; }
python3 auspac/aux/dev_panel_diff.py $RCSV $EV/D12_panel.csv > $EV/D12_panel_diff.txt 2>&1; say "D12 $(tail -1 $EV/D12_panel_diff.txt)"
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/D12_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/D12_pf_gates.txt
say "D12 walls: $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/D12_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
say "RV POST END"
