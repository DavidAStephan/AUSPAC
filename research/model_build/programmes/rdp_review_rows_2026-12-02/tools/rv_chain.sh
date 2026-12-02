#!/bin/zsh
# rv_chain.sh -- RDP REVIEW ROWS LANDING, part A (register 1.-1236; the principal 2026-12-02: "implement your recommendations in full").
#   A0 checkcode on every edited .m (a parse error in a pilot step costs an hour, feedback 11-18)
#   A1 a WORKSPACE pilot of the batch (fresh sync of the live tree to ~/AUSPAC_devws): the rows' prints, the pilot gate, no tag spent
#   A2 ONE light battery RVL1 in the live tree (BATTERY_FORCE=1: battery_key.py does not hash apply_review_rows.m)
#   A3 the forward walls (W1, W2, W3e), the R0 long-run rows on eighteen arms at T = 200 and T = 400, diffed against IHEL1
#   A4 row FQ's control on the landed joint: the +5 % mining-trend arm's Q200 net foreign assets (row FQ calibrated au_feer_qm 0.186 to make it zero; RV4 kept theta)
# STOPS on: a checkcode error, a workspace pilot that does not pass, a pilot abort, no CONVERGES token, or D3 KILL. One MATLAB at a time; tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02; EV=$P/evidence; WS=$HOME/AUSPAC_devws; TAG=${RV_TAG:-RVL1}
IH=$REPO/research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
git ls-files auspac/ledger | grep -q "/$TAG\." && { say "STOP: tag $TAG is tracked"; exit 1; }
for r in "ROW RV2" "ROW RV3" "ROW RV4" "ROW RV104"; do grep -q "$r" auspac/model/apply_review_rows.m || { say "STOP: $r is not in apply_review_rows.m"; exit 1; }; done
say "RV CHAIN start | joint before $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | $(pmset -g batt | tail -1 | cut -c1-60)"
# ---- A0 checkcode
CC="auspac/model/apply_review_rows.m auspac/model/build_joint_mce.m auspac/model/pf_x_drop.m auspac/blocks/sbar_two_part.m auspac/blocks/financial_anchors.m auspac/blocks/financial.m auspac/data/build_dbase.m auspac/parity/auspac_baseline.m auspac/blocks/fiscal.m auspac/blocks/prices.m auspac/blocks/wages.m auspac/blocks/mining.m"
L=""; for f in ${=CC}; do L="$L,'$REPO/$f'"; done; L=${L#,}
$AUSPAC_MATLAB -batch "fs={$L}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/${TAG}_checkcode.log 2>&1
grep -h "CC ERROR" $EV/${TAG}_checkcode.log | head -10
grep -q "CHECKCODE DONE bad=0" $EV/${TAG}_checkcode.log || { say "STOP: checkcode (read $EV/${TAG}_checkcode.log)"; exit 0; }
say "A0 checkcode: no parse error in $(echo ${=CC} | wc -w | tr -d ' ') files"
# ---- A1 the workspace pilot
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${TAG}_ws_pilot.log 2>&1 )
grep -hE "ROW RV|build_dbase ROW RX1|ROW UF: risk premium|financial_anchors ROW RX1" $EV/${TAG}_ws_pilot.log | sort -u | cut -c1-260
grep -q "PILOT: ABORTED" $EV/${TAG}_ws_pilot.log && { say "STOP: the workspace pilot ABORTED: $(grep -h -B3 'PILOT: ABORTED' $EV/${TAG}_ws_pilot.log | head -8 | cut -c1-300)"; exit 0; }
grep -q "PILOT GATE: ALL PASS" $WS/auspac/gates/pilot_gate_report.txt || { say "STOP: the workspace pilot gate is not ALL PASS: $(grep -h 'FAIL\|WALL' $WS/auspac/gates/pilot_gate_report.txt | head -6 | cut -c1-240)"; exit 0; }
say "A1 workspace pilot PASS -- workspace joint $(git hash-object $WS/auspac/model/consumption_joint.mod | cut -c1-12)"
diff <(grep -v '^\s*//' auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/${TAG}_ws_joint_diff.txt; say "A1 joint diff against the record: $(grep -c '^[<>]' $EV/${TAG}_ws_joint_diff.txt) changed lines"
# ---- A2 the light battery in the live tree
say "LIGHT $TAG start"
BATTERY_FORCE=1 caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null | cut -c1-220
grep -l "PILOT: ABORTED" $EV/$TAG.out auspac/ledger/logs/${TAG}_* 2>/dev/null | head -3 | grep -q . && { say "PILOT ABORTED -- STOP"; exit 0; }
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { say "LIGHT BATTERY DID NOT CONVERGE -- STOP"; exit 0; }
grep -q "D3 KILL" auspac/ledger/$TAG.done 2>/dev/null && { say "D3 KILL -- STOP (the verdict carries the CONVERGES token too): $(grep -h 'D3' auspac/ledger/$TAG.done | head -4 | cut -c1-300)"; exit 0; }
say "joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); $(grep -E '^au_(theta_feer|feer_qm|sp_rho|pq_ygap_sr) =' auspac/model/consumption_joint.mod | cut -c1-40 | tr '\n' ' ')"
grep -h "STALE" auspac/ledger/logs/${TAG}_* 2>/dev/null | sort -u | head -3
python3 auspac/aux/check_three_regime.py 2>&1 | grep "⛔ \(R0\|MCE\|HY\)\|D3:\|THREE-REGIME\|D0\|D1\|D2\|D4\|D5" | head -20 | cut -c1-220
cp auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt
# ---- A3 the forward walls and the long-run rows
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|W3E-R WARN|W3E-R SMALL|^PF GATES" $EV/${TAG}_pf_gates.txt | cut -c1-220
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
cp -n auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report_keep.txt
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/${TAG}_q400_R0.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_q400_R0_report.txt
say "the same at 400 quarters: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
cp $EV/${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $IH/IHEL1_lr_R0_report.txt $EV/${TAG}_lr_R0_report.txt > $EV/${TAG}_lr_diff.txt 2>&1; head -1 $EV/${TAG}_lr_diff.txt
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $IH/IHEL1_q400_R0_report.txt $EV/${TAG}_q400_R0_report.txt > $EV/${TAG}_q400_diff.txt 2>&1; head -1 $EV/${TAG}_q400_diff.txt
# ---- A4 row FQ's control on the landed joint
( cd auspac/model && env EXTRA_ARMS=eps_qm_trend EXTRA_OUT=$EV/${TAG}_qm_trend.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/${TAG}_qm_trend.log 2>&1 )
say "A4 mining trend +5 %, landed joint: $(grep -E '^  AU_NFA_GDP|^  AU_S_BAR' $EV/${TAG}_qm_trend.txt | tr -s ' ' | tr '\n' '|' | cut -c1-220)"
say "RV LANDING CHAIN A END"
