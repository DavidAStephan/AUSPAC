#!/bin/zsh
# runs/land_bv.sh -- programme OB (register 1.-1238), LAND batch BV in the LIVE tree (RULINGS_MEMO.md section 4.1; provisional rulings under the
# standing delegation, the principal 2026-12-03: "launch stage 1, land under provisional rulings").
#   L0 preconditions: no MATLAB, AC power, the record joint b7e77fdc54fb, an unused tag
#   L1 BV set A: apply_bv_generator, make_belief_core (the five .inc files cmp-equal to evidence/BV_gen_A/), apply_bv_blocks, apply_bv_review_rows;
#      K-INS (belief_partner.m unchanged against HEAD); checkcode on the eight edited .m files
#   L2 the pilot: gate ALL PASS, the pin check NOT NEEDED, and the joint must be 0fec66756a3e (set A's two workspace pilots, byte for byte)
#   L3 BV3 W1: apply_BV3.py --live <candidates> W1 (au_ecm_pac_binv 0.07 -> 0.08 only; never W2 or W3); checkcode business_inv.m
#   L4 the light battery run_light.sh $TAG (its own pilot, export, recalibration + Check RC, the class table in R0/MCE/HY, check_three_regime);
#      the landed joint must be 3f98640d51d0 (BV3-W1's workspace pilot)
#   L5 the forward walls (run_pf_gates_only), the eighteen R0 long-run arms at Q200 and Q400, lr_diff against RDRL1's reports
# Usage: zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/land_bv.sh   (log: evidence/LAND_BV.log; last line the token)
# LAND_FROM=L3|L4|L5 resumes (the earlier steps' outcomes must already be in the tree). Tokens, never exit codes.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; EV=$P/evidence; B=$P/build
TAG=${LAND_TAG:-OBBVL1}; RD=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence; LOG=$EV/LAND_BV.log
cd $REPO || exit 1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" | tee -a $LOG; }
stop() { say "STOP: $*"; say "LAND BV: STOPPED"; exit 0; }
jh() { git hash-object auspac/model/consumption_joint.mod | cut -c1-12; }
step() { case "${LAND_FROM:-L1}" in L1) return 0;; L3) [[ $1 == L3 || $1 == L4 || $1 == L5 ]];; L4) [[ $1 == L4 || $1 == L5 ]];; L5) [[ $1 == L5 ]];; esac; }
source auspac/aux/auspac_env.sh
say "LAND BV start | tag $TAG | joint $(jh) | LAND_FROM=${LAND_FROM:-L1} | $(pmset -g batt | head -1)"
# ---- L0
pgrep -f 'MATLAB_R20[2]6a' > /dev/null && stop "a MATLAB is running"
pmset -g batt | head -1 | grep -q "AC Power" || stop "not on AC power"
git ls-files auspac/ledger | grep -q "^auspac/ledger/$TAG\." && stop "tag $TAG is already tracked in auspac/ledger"
[ -e auspac/ledger/$TAG.done ] && stop "auspac/ledger/$TAG.done exists"
if step L1; then
  [ "$(jh)" = b7e77fdc54fb ] || stop "the live joint is $(jh), not the record b7e77fdc54fb"
  # ---- L1
  AL=$EV/LAND_BV_apply.log; : > $AL
  python3 $B/BV/apply/apply_bv_generator.py --root $REPO --set A >> $AL 2>&1; grep -q "APPLY apply_bv_generator: DONE" $AL || stop "apply_bv_generator (read $AL)"
  AUSPAC_SAT_FILE=$REPO/archive/aux/aux_consumption.mod python3 auspac/aux/make_belief_core.py >> $AL 2>&1
  for f in belief_core_decl.inc belief_core_vals.inc belief_core_eqns.inc belief_state_decl.inc belief_state_eqns.inc; do
    cmp -s auspac/blocks/$f $EV/BV_gen_A/$f || stop "auspac/blocks/$f is not evidence/BV_gen_A/$f"
  done
  python3 $B/BV/apply/apply_bv_blocks.py --root $REPO --set A >> $AL 2>&1; grep -q "APPLY apply_bv_blocks: DONE" $AL || stop "apply_bv_blocks (read $AL)"
  python3 $B/BV/apply/apply_bv_review_rows.py --root $REPO --set A >> $AL 2>&1; grep -q "APPLY apply_bv_review_rows: DONE" $AL || stop "apply_bv_review_rows (read $AL)"
  git diff --quiet HEAD -- auspac/belief_partner.m || stop "K-INS: auspac/belief_partner.m changed"
  say "L1 applied: $(git status --short auspac archive | wc -l | tr -d ' ') changed paths under auspac/ and archive/; K-INS holds"
  CC="auspac/blocks/consumption.m auspac/blocks/dwelling.m auspac/blocks/business_inv.m auspac/blocks/employment.m auspac/blocks/prices.m auspac/blocks/financial.m auspac/blocks/belief_core_source.m auspac/model/apply_review_rows.m"
  L=""; for f in ${=CC}; do L="$L,'$REPO/$f'"; done; L=${L#,}
  caffeinate -ims $AUSPAC_MATLAB -batch "fs={$L}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/LAND_BV_checkcode.log 2>&1
  grep -q "CHECKCODE DONE bad=0" $EV/LAND_BV_checkcode.log || stop "checkcode (read $EV/LAND_BV_checkcode.log)"
  say "L1 checkcode: no parse error in 8 files"
  # ---- L2
  PL=$EV/LAND_BV_pilot.log
  ( unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $PL 2>&1 )
  grep -q "PILOT: ABORTED" $PL && stop "the pilot ABORTED: $(grep -h -A8 'PILOT: ABORTED' $PL | head -9 | cut -c1-300 | tr '\n' '|')"
  [ auspac/gates/pilot_gate_report.txt -nt $AL ] || stop "the pilot gate report was not rewritten by this pilot"
  grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "the pilot gate is not ALL PASS: $(grep -h 'FAIL\|WALL' auspac/gates/pilot_gate_report.txt | head -6 | cut -c1-240)"
  python3 $B/BV/tools/bv_pin_recut.py --ws $REPO > $EV/LAND_BV_pin_check.txt 2>&1; grep -q "PIN RECUT: NOT NEEDED" $EV/LAND_BV_pin_check.txt || stop "the pin and the pilot's laws disagree (read $EV/LAND_BV_pin_check.txt)"
  [ "$(jh)" = 0fec66756a3e ] || stop "the BV pilot gave joint $(jh), not set A's 0fec66756a3e"
  say "L2 pilot PASS, pin NOT NEEDED, joint 0fec66756a3e = set A's workspace joint"
fi
if step L3; then
  [ "$(jh)" = 0fec66756a3e ] || stop "L3 needs the BV joint 0fec66756a3e (live $(jh))"
  # ---- L3
  python3 $B/BV3/tools/apply_BV3.py --live $EV/BV3_candidates_bv2.txt W1 > $EV/LAND_BV3_apply.log 2>&1
  grep -q "APPLY BV3: DONE" $EV/LAND_BV3_apply.log || stop "apply_BV3 (read $EV/LAND_BV3_apply.log)"
  grep -q "au_ecm_pac_binv" $EV/LAND_BV3_apply.log || stop "apply_BV3 did not name au_ecm_pac_binv"
  grep -qE "au_ecm_pac_pq|au_ecm_pac_consumption" $EV/LAND_BV3_apply.log && stop "apply_BV3 touched a speed other than binv"
  caffeinate -ims $AUSPAC_MATLAB -batch "r=checkcode('$REPO/auspac/blocks/business_inv.m','-id'); bad=0; for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %d %s\n',r(j).line,m); bad=1; end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/LAND_BV3_checkcode.log 2>&1
  grep -q "CHECKCODE DONE bad=0" $EV/LAND_BV3_checkcode.log || stop "checkcode business_inv.m (read $EV/LAND_BV3_checkcode.log)"
  say "L3 BV3 W1 applied (au_ecm_pac_binv 0.08): $(grep -h 'BV3 EDIT' $EV/LAND_BV3_apply.log | tail -2 | cut -c1-160 | tr '\n' '|')"
fi
if step L4; then
  # ---- L4
  say "L4 LIGHT $TAG start"
  BATTERY_FORCE=1 caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/LAND_$TAG.out 2>&1
  cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null | cut -c1-220 | tee -a $LOG
  grep -l "PILOT: ABORTED" $EV/LAND_$TAG.out auspac/ledger/logs/${TAG}_* 2>/dev/null | head -3 | grep -q . && stop "PILOT ABORTED in the light battery"
  grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || stop "LIGHT BATTERY DID NOT CONVERGE (read auspac/ledger/$TAG.done and $EV/LAND_$TAG.out)"
  grep -q "D3 KILL" auspac/ledger/$TAG.done 2>/dev/null && stop "D3 KILL: $(grep -h 'D3' auspac/ledger/$TAG.done | head -4 | cut -c1-300)"
  [ "$(jh)" = 3f98640d51d0 ] || say "NOTE: the landed joint is $(jh), not BV3-W1's workspace joint 3f98640d51d0 (diff it before reading on)"
  say "L4 CONVERGES; joint $(jh); $(grep -E '^au_ecm_pac_binv =|^bc_rho_u_gap =|^bc_lambda_q_us_belief =' auspac/model/consumption_joint.mod | cut -c1-48 | tr '\n' ' ')"
  grep -h "STALE" auspac/ledger/logs/${TAG}_* 2>/dev/null | sort -u | head -3 | tee -a $LOG
  python3 auspac/aux/check_three_regime.py 2>&1 | grep "⛔ \(R0\|MCE\|HY\)\|D3:\|THREE-REGIME\|D0\|D1\|D2\|D4\|D5" | head -20 | cut -c1-220 | tee -a $LOG
  cp auspac/probes/class_table_report.txt $EV/LAND_${TAG}_class_table.txt
fi
if step L5; then
  # ---- L5
  ( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/LAND_${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/LAND_${TAG}_pf_gates.txt
  say "L5 walls (run stamp $(grep -m1 'run stamp' $EV/LAND_${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/LAND_${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
  grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|W3E-R WARN|W3E-R SMALL|^PF GATES" $EV/LAND_${TAG}_pf_gates.txt | cut -c1-220 | tee -a $LOG
  ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
  cp auspac/probes/lr_neutrality_report.txt $EV/LAND_${TAG}_lr_report_keep.txt
  MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/LAND_${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/LAND_${TAG}_lr_R0_report.txt
  say "L5 R0 long run, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/LAND_${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
  MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/LAND_${TAG}_q400_R0.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/LAND_${TAG}_q400_R0_report.txt
  say "L5 the same at 400 quarters: $(grep -h 'LR NEUTRALITY PROBE' $EV/LAND_${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
  cp $EV/LAND_${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
  LRD=$REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py
  python3 $LRD $RD/RDRL1_lr_R0_report.txt $EV/LAND_${TAG}_lr_R0_report.txt > $EV/LAND_${TAG}_lr_diff.txt 2>&1; say "L5 Q200 against RDRL1: $(head -1 $EV/LAND_${TAG}_lr_diff.txt)"
  python3 $LRD $RD/RDRL1_q400_R0_report.txt $EV/LAND_${TAG}_q400_R0_report.txt > $EV/LAND_${TAG}_q400_diff.txt 2>&1; say "L5 Q400 against RDRL1: $(head -1 $EV/LAND_${TAG}_q400_diff.txt)"
fi
say "LAND BV: DONE (L1-L5 tokens found; the tail -- Check B repin, by-hand pins, disclosures, generated records, glance, guard sweep, register -- is the main session's)"
