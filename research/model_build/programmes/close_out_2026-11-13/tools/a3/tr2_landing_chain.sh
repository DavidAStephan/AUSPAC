#!/bin/zsh
# tr2_landing_chain.sh -- BATCH TR2 (rulings R465 and R466: ROW IBD, ROW PMT, ROW IGT, ROW IHT). Applies tools/a3/apply_IBD.py and apply_TR2.py to the
# LIVE tree, asserts the three edited block files are byte-identical to the ones the workspace test passed, then ONE light battery (auspac/run_light.sh TR2L1), then the forward walls
# alone, then the R0 long-run rows on eighteen arms (a read: the light battery does not run D0). The landing tail and the paperwork are separate.
# One MATLAB at a time; every leg judged by its token, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$REPO/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/tr2; TAG=TR2L1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
git ls-files --error-unmatch auspac/ledger/$TAG.done > /dev/null 2>&1 && { say "STOP: tag $TAG is tracked"; exit 1; }
grep -q "ROW IBD\|ROW PMT" auspac/blocks/prices.m && { say "STOP: the batch is already in the live tree"; exit 1; }
cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report_keep.txt; cp auspac/probes/class_table_report.txt $EV/${TAG}_class_table_record.txt
cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates_record.txt
python3 $P/tools/a3/apply_IBD.py --root $REPO && python3 $P/tools/a3/apply_TR2.py --root $REPO || { say "STOP: apply failed on the live tree"; exit 1; }
for f in prices fiscal dwelling; do [ "$(git hash-object auspac/blocks/$f.m)" = "$(grep " $f.m$" $EV/tested_blocks.sha | cut -d' ' -f1)" ] || { say "STOP: the live $f.m differs from the tested workspace copy"; exit 1; }; done
say "applied; prices.m, fiscal.m and dwelling.m are byte-identical to the tested ones"
say "LIGHT $TAG start"
caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { say "LIGHT BATTERY DID NOT CONVERGE -- WALLS NOT RUN"; exit 0; }
say "LIGHT OK; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); the forward walls alone"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "W3E-R WITNESS \(|W3E-R WARN" $EV/${TAG}_pf_gates.txt | cut -c1-220
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
say "screen reader: $(python3 auspac/aux/screen_w3e_read.py $EV/${TAG}_pf_gates.txt $EV/${TAG}_pf_gates_record.txt 2>&1 | tail -1 | cut -c1-260)"
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
cp $EV/${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
say "the record's long-run report restored (the R0 read is in evidence)"
say "TR2 LANDING CHAIN END"
