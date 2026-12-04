#!/bin/zsh
# bv_ws.sh <SET> <ws|hy> -- row BV, runs R7 / R7b (set A) and R8 / R8b (set B) of specs/BV_SPEC.md section 9, on the rv_post.sh part-P2 pattern.
# Everything runs in the Tier D workspace ($AUSPAC_DEV_WS, default ~/AUSPAC_devws); NOTHING in the live tree is written but this programme's evidence/.
# One MATLAB at a time; every step is judged by its TOKEN, never by an exit code; any failed token is a STOP with the line that failed.
#
#   ws  (R7 / R8, about 45 min)
#     W0  preconditions: no MATLAB running, on AC power, the set's files (bv_est_<SET>.json; BV_gen_<SET>/ from bv_gen_scratch.py with 'K-INS <SET>: PASS';
#         BV_literals_<SET>.json with K-PV PASS, K-RKBB PASS or REDERIVE (the provisional decision of 2026-12-03: outside the w window the user-cost
#         literal is re-derived, business_inv.m:56 and rkbb_ship, rather than the set dropped) and the SPECTRAL WALL (radius < 1, the only automatic
#         system wall)), the record's cached R0+MCE dev panel (run R4 fills it)
#     W1  fresh sync of the live auspac/, data/, archive/ into the workspace (as rv_chain.sh A1)
#     W2  in the workspace: apply_bv_generator.py, make_belief_core.py (its five .inc files must equal BV_gen_<SET>/ byte for byte), apply_bv_blocks.py,
#         apply_bv_review_rows.py; K-INS on belief_partner.m (unchanged); checkcode on every edited .m (no parse error)
#     W3  the PILOT (re-mint of the six companions, every block re-estimated): a 'PILOT: ABORTED' at ROW RV104 is repaired ONCE by bv_pin_recut.py (print form
#         only; a numerically different law is a STOP) and the pilot re-run; then 'PILOT GATE: ALL PASS'
#     W4  run_unconditional.sh 200 + Check RC (adoption-rule item 2; moved here from R7b so no later leg runs on a stale launch calibration, memory 11-15)
#     W5  bv_param_diff.py: K-ZERO, K-GN, K-LIT (a FAIL is a STOP; K-GN (a) reports a moved growth-neutrality scalar TRACED to its host's re-estimate
#         and fails only an UNTRACED one); the joint's text diff against the record; Check B (check_belief_fidelity.py) in the workspace, a REPORT
#         (its ratchet moves on adoption; the landing tail re-pins it against the new mint with tools/bv_checkb_repin.py, disclosed)
#     W6  dev_panel R0 (T 200) + MCE (T 100) against the record's cached panel, with paths
#     W7  the forward walls W1, W2, W3e (run_pf_gates_only.m), report freshness checked
#     W8  the eighteen R0 long-run arms at T = 200 and T = 400, each diffed against the record's (RDRL1) reports
#   hy  (R7b / R8b, about 20 min; the same workspace, after 'ws' passed)
#     H1  the class table in all three regimes (run_class_table_probe.m), report freshness checked
#     H2  check_three_regime.py (D1: every standard shock solves; the HY no-shock reference), the eps_i sign legs in R0, MCE and HY (bv_signs.py),
#         class_table_diff3.py against the record
set -u
S=${1:?set: A or B}; PART=${2:?part: ws or hy}
B=$(cd "$(dirname "$0")/.." && pwd); P=$(cd $B/../.. && pwd); REPO=$(cd $P/../../../.. && pwd)
EV=$P/evidence; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; TAG=BV_${S}
RDP=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence
LRDIFF=$REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py
mkdir -p $EV
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
stop() { say "BV WS $S $PART: STOP -- $*"; exit 1; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && stop "a MATLAB is running"
pmset -g batt | head -1 | grep -q "AC Power" || stop "not on AC power ($(pmset -g batt | tail -1 | cut -c1-60)): a long run on battery stalled the 11-30 night"
REC=$(git hash-object auspac/model/consumption_joint.mod)
WSJ=$WS/auspac/model/consumption_joint.mod

if [ "$PART" = ws ]; then
  # ---------------------------------------------------------------- W0
  [ -s $EV/bv_est_$S.json ] || stop "evidence/bv_est_$S.json is absent (run R2)"
  [ -s $EV/BV_gen_$S/belief_core_vals.inc ] && grep -q "K-INS $S: PASS" $EV/BV_gen_$S.out 2>/dev/null || stop "BV_gen_$S/ is absent or its K-INS did not pass (run R3a)"
  [ -s $EV/BV_literals_$S.json ] || stop "evidence/BV_literals_$S.json is absent (run R3)"
  python3 -c "import json,sys; J=json.load(open('$EV/BV_literals_$S.json')); sys.exit(0 if J.get('k_pv')=='PASS' and J.get('krkbb') in ('PASS','REDERIVE') else 1)" \
    || stop "K-PV did not pass, or K-RKBB is FAIL (the re-derived literal misses a wall), for set $S (evidence/BV_companion.txt): not taken to R7/R8"
  python3 -c "import json,sys; J=json.load(open('$EV/BV_literals_$S.json')); sys.exit(0 if J.get('spectral_wall')=='PASS' and float(J['spectral_radius'])<1 else 1)" \
    || stop "set $S fails the SPECTRAL WALL (radius >= 1; evidence/BV_companion.txt): the only automatic system wall, BV_SPEC section 7"
  KRK=$(python3 -c "import json; J=json.load(open('$EV/BV_literals_$S.json')); print('%s %.4f' % (J['krkbb'], float(J.get('rkbb_ship', 0.0442))))")
  RCSV=$WS/devcache/record_${REC:0:12}_R200_M100_R0MCE_all.csv
  [ -s $RCSV ] || stop "no cached record dev panel $RCSV (run R4 first)"
  say "BV WS $S ws START | record ${REC:0:12} | K-RKBB $KRK | $(pmset -g batt | tail -1 | cut -c1-50)"
  # ---------------------------------------------------------------- W1
  rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
  rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
  cmp -s $REPO/auspac/model/consumption_joint.mod $WSJ || stop "the workspace joint is not the record after the sync"
  # ---------------------------------------------------------------- W2
  AL=$EV/${TAG}_apply.log; : > $AL
  python3 $B/apply/apply_bv_generator.py --root $WS --set $S >> $AL 2>&1; grep -q "APPLY apply_bv_generator: DONE" $AL || stop "apply_bv_generator (read $AL)"
  ( cd $WS && AUSPAC_SAT_FILE=$WS/archive/aux/aux_consumption.mod python3 auspac/aux/make_belief_core.py ) >> $AL 2>&1
  for f in belief_core_decl.inc belief_core_vals.inc belief_core_eqns.inc belief_state_decl.inc belief_state_eqns.inc; do
    cmp -s $WS/auspac/blocks/$f $EV/BV_gen_$S/$f || stop "the workspace $f is not BV_gen_$S/$f (the generator did not reproduce the scratch regeneration)"
  done
  python3 $B/apply/apply_bv_blocks.py --root $WS --set $S >> $AL 2>&1; grep -q "APPLY apply_bv_blocks: DONE" $AL || stop "apply_bv_blocks (read $AL)"
  python3 $B/apply/apply_bv_review_rows.py --root $WS --set $S >> $AL 2>&1; grep -q "APPLY apply_bv_review_rows: DONE" $AL || stop "apply_bv_review_rows (read $AL)"
  cmp -s $REPO/auspac/belief_partner.m $WS/auspac/belief_partner.m || stop "K-INS: auspac/belief_partner.m changed in the workspace"
  say "W2 applied: $(grep -c 'wrote\|created' $AL) files; K-INS holds (belief_partner.m unchanged; equation files: $(grep -h "K-INS $S" $EV/BV_gen_$S.out | cut -c1-40))"
  CC="auspac/blocks/consumption.m auspac/blocks/dwelling.m auspac/blocks/business_inv.m auspac/blocks/employment.m auspac/blocks/prices.m auspac/blocks/financial.m auspac/blocks/belief_core_source.m auspac/model/apply_review_rows.m"
  L=""; for f in ${=CC}; do L="$L,'$WS/$f'"; done; L=${L#,}
  caffeinate -ims $AUSPAC_MATLAB -batch "fs={$L}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/${TAG}_checkcode.log 2>&1
  grep -h "CC ERROR" $EV/${TAG}_checkcode.log | head -10
  grep -q "CHECKCODE DONE bad=0" $EV/${TAG}_checkcode.log || stop "checkcode (read $EV/${TAG}_checkcode.log)"
  # ---------------------------------------------------------------- W3
  run_pilot() { ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $1 2>&1 ) }
  PL=$EV/${TAG}_ws_pilot.log; run_pilot $PL
  # run_pilot.m:230-231 prints 'PILOT: ABORTED' and THEN getReport(ME): the assert text FOLLOWS the token, so read the lines after it (-A), and
  # only the law-mismatch assert (apply_review_rows.m:759) is repairable; the pin-count assert (:757) is not.
  if grep -A12 "PILOT: ABORTED" $PL | grep -q "apply_review_rows ROW RV104: the belief law"; then
    say "W3 the pilot aborted at ROW RV104: re-cutting the workspace pin from the pilot's print form, once"
    python3 $B/tools/bv_pin_recut.py --ws $WS > $EV/${TAG}_pin_recut.txt 2>&1; cat $EV/${TAG}_pin_recut.txt | cut -c1-220
    grep -q "PIN RECUT: DONE" $EV/${TAG}_pin_recut.txt || stop "the pin re-cut did not complete (read $EV/${TAG}_pin_recut.txt)"
    PL=$EV/${TAG}_ws_pilot2.log; run_pilot $PL
  fi
  grep -q "PILOT: ABORTED" $PL && stop "the workspace pilot ABORTED: $(grep -h -A8 'PILOT: ABORTED' $PL | head -9 | cut -c1-300 | tr '\n' '|')"
  [ $WS/auspac/gates/pilot_gate_report.txt -nt $AL ] || stop "the pilot gate report was not rewritten by this pilot"
  grep -q "PILOT GATE: ALL PASS" $WS/auspac/gates/pilot_gate_report.txt || stop "the workspace pilot gate is not ALL PASS: $(grep -h 'FAIL\|WALL' $WS/auspac/gates/pilot_gate_report.txt | head -6 | cut -c1-240)"
  python3 $B/tools/bv_pin_recut.py --ws $WS > $EV/${TAG}_pin_check.txt 2>&1; grep -q "PIN RECUT: NOT NEEDED" $EV/${TAG}_pin_check.txt || stop "the pin and the pilot's laws disagree after the pilot (read $EV/${TAG}_pin_check.txt)"
  grep -hE "ROW BV2|ROW 2.2|ROW MC5|ROW MC14|ROW MC15|ROW UF: risk premium|ROW UIP|belief core|C-T16b|C5" $PL | sort -u | cut -c1-260 > $EV/${TAG}_pilot_rows.txt
  git hash-object $WSJ > $EV/${TAG}_ws_joint.sha
  say "W3 workspace pilot PASS -- joint $(cut -c1-12 $EV/${TAG}_ws_joint.sha); row prints in $EV/${TAG}_pilot_rows.txt"
  # ---------------------------------------------------------------- W4
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && zsh auspac/run_unconditional.sh 200 > $EV/${TAG}_recal.log 2>&1 )
  ( cd $WS && python3 auspac/aux/check_rebase_calibration.py ) > $EV/${TAG}_rc.txt 2>&1
  grep -q "CHECK RC: PASS" $EV/${TAG}_rc.txt || stop "Check RC: $(tail -1 $EV/${TAG}_rc.txt | cut -c1-200)"
  say "W4 recalibration + Check RC PASS"
  # ---------------------------------------------------------------- W5
  python3 $B/tools/bv_param_diff.py --set $S --ws $WS > $EV/${TAG}_param_diff.txt 2>&1
  grep -E "^K-(ZERO|GN|LIT):" $EV/${TAG}_param_diff.txt | cut -c1-260
  grep -q "BV PARAM DIFF: DONE" $EV/${TAG}_param_diff.txt || stop "bv_param_diff did not finish (read $EV/${TAG}_param_diff.txt)"
  for k in K-ZERO K-GN K-LIT; do grep -q "^$k: PASS" $EV/${TAG}_param_diff.txt || stop "$k (read $EV/${TAG}_param_diff.txt)"; done
  diff <(grep -v '^\s*//' auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WSJ) > $EV/${TAG}_ws_joint_diff.txt
  say "W5 K-ZERO, K-GN, K-LIT PASS; joint diff against the record: $(grep -c '^[<>]' $EV/${TAG}_ws_joint_diff.txt) changed lines"
  grep -h "TRACED to a host re-estimate" $EV/${TAG}_param_diff.txt | cut -c1-260   # K-GN (a): moved scalars, traced and REPORTED
  mkdir -p $B/tmp; ( cd $WS && TMPDIR=$B/tmp python3 auspac/aux/check_belief_fidelity.py ) > $EV/${TAG}_checkb.txt 2>&1   # its NC4 opens a temp file: keep it in build/BV/tmp
  python3 $B/tools/bv_checkb_repin.py --root $WS > $EV/${TAG}_checkb_repin_dry.txt 2>&1
  grep -q "CHECKB REPIN: DRY RUN DONE" $EV/${TAG}_checkb_repin_dry.txt || stop "the Check B re-pin dry run did not complete (read $EV/${TAG}_checkb_repin_dry.txt)"
  say "W5 Check B in the workspace (a REPORT; re-pinned in the landing tail): $(grep -h '^CHECK B:' $EV/${TAG}_checkb.txt) | $(grep -h 'CHECKB REPIN: DRY RUN DONE' $EV/${TAG}_checkb_repin_dry.txt | cut -c1-160)"
  # ---------------------------------------------------------------- W6
  rm -f $EV/${TAG}_paths.txt
  ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/${TAG}_panel.csv DEV_IMPULSES=$REPO/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= DEV_PATHS=$EV/${TAG}_paths.txt \
      caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/${TAG}_panel.log 2>&1 )
  grep -q "DEV PANEL: DONE" $EV/${TAG}_panel.log || stop "the dev panel did not finish (read $EV/${TAG}_panel.log)"
  python3 auspac/aux/dev_panel_diff.py $RCSV $EV/${TAG}_panel.csv > $EV/${TAG}_panel_diff.txt 2>&1
  say "W6 panel: $(tail -1 $EV/${TAG}_panel_diff.txt | cut -c1-200)"
  # ---------------------------------------------------------------- W7
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 )
  [ $WS/auspac/gates/pf_gates_auspac_report.txt -nt $EV/${TAG}_ws_joint.sha ] || stop "the forward-wall report was not rewritten (a stale report reads as a pass)"
  cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
  say "W7 walls: $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-240)"
  grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|W3E-R WARN|W3E-R SMALL|^PF GATES" $EV/${TAG}_pf_gates.txt | cut -c1-220
  # ---------------------------------------------------------------- W8
  ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
  # run_mini.sh deletes the report before the probe (run_mini.sh:71), so a report present with its CLOSING token and the right horizon was written
  # by this run; the closing line starts '^LR NEUTRALITY PROBE' (line 1, 'dd-form LR NEUTRALITY PROBE ...', does not match the anchor).
  LRR=$WS/auspac/probes/lr_neutrality_report.txt
  lr_ok() { [ -s $LRR ] && grep -q '^LR NEUTRALITY PROBE' $LRR && grep -q "T=$1," $LRR && grep -q 'ARMS (18)' $LRR; }
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/${TAG}_lr_mini.log 2>&1 )
  lr_ok 200 || stop "the R0 long-run mini (T=200, eighteen arms) wrote no complete report (read $EV/${TAG}_lr_mini.log)"
  cp $LRR $EV/${TAG}_lr_R0_report.txt
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/${TAG}_q400_R0.log 2>&1 )
  lr_ok 400 || stop "the R0 long-run mini (T=400, eighteen arms) wrote no complete report (read $EV/${TAG}_q400_R0.log)"
  cp $LRR $EV/${TAG}_q400_R0_report.txt
  python3 $LRDIFF $RDP/RDRL1_lr_R0_report.txt $EV/${TAG}_lr_R0_report.txt > $EV/${TAG}_lr_diff.txt 2>&1
  python3 $LRDIFF $RDP/RDRL1_q400_R0_report.txt $EV/${TAG}_q400_R0_report.txt > $EV/${TAG}_q400_diff.txt 2>&1
  for f in lr_diff q400_diff; do grep -q 'arms: not passing' $EV/${TAG}_$f.txt || stop "lr_diff.py did not read the reports (read $EV/${TAG}_$f.txt)"; done
  say "W8 R0 long run, eighteen arms: Q200 $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_lr_R0_report.txt | tail -1 | cut -c1-150)"
  say "   against RDRL1: $(head -1 $EV/${TAG}_lr_diff.txt | cut -c1-200) | Q400: $(head -1 $EV/${TAG}_q400_diff.txt | cut -c1-200)"
  say "BV WS $S ws: DONE -- read: param_diff, panel_diff, pf_gates (W1/W2/W3e line by line), lr_diff, q400_diff"
  exit 0
fi

if [ "$PART" = hy ]; then
  [ -s $EV/${TAG}_ws_joint.sha ] && grep -q "^K-LIT: PASS" $EV/${TAG}_param_diff.txt 2>/dev/null || stop "run '$S ws' first (no passed R7 for set $S)"
  [ "$(git hash-object $WSJ)" = "$(cat $EV/${TAG}_ws_joint.sha)" ] || stop "the workspace joint is not the one R7 piloted (something re-synced the workspace): re-run '$S ws'"
  say "BV WS $S hy START | workspace joint $(cut -c1-12 $EV/${TAG}_ws_joint.sha)"
  # ---------------------------------------------------------------- H1
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && export PF_SETUP_CACHE=1 && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/${TAG}_classtab.log 2>&1 )
  [ $WS/auspac/probes/class_table_report.txt -nt $EV/${TAG}_ws_joint.sha ] || stop "the class table did not rewrite its report (read $EV/${TAG}_classtab.log)"
  cp $WS/auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt
  # ---------------------------------------------------------------- H2
  ( cd $WS && python3 auspac/aux/check_three_regime.py ) > $EV/${TAG}_scoreboard.txt 2>&1
  grep -q "THREE-REGIME SCOREBOARD:" $EV/${TAG}_scoreboard.txt || stop "the three-regime scoreboard wrote no verdict line (read $EV/${TAG}_scoreboard.txt)"
  grep -E "D1:|D2':|D3:|INSIDE|⛔|NEW LOSS|REGAINED|KILL" $EV/${TAG}_scoreboard.txt | head -30 | cut -c1-220
  grep -iE "no-shock|noshock|did not converge|not converge|FAILED" $EV/${TAG}_classtab.log | grep -i "HY\|hyb" | sort -u | head -8 | cut -c1-220
  python3 $B/tools/bv_signs.py signs $EV/${TAG}_class_table.txt > $EV/${TAG}_signs.txt 2>&1; cat $EV/${TAG}_signs.txt
  grep -q "^SIGN LEGS: " $EV/${TAG}_signs.txt || stop "bv_signs.py read no sign legs (read $EV/${TAG}_signs.txt)"
  python3 auspac/aux/class_table_diff3.py auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt --top 40 > $EV/${TAG}_diff3.txt 2>&1
  grep -q "^CLASS DIFF3:" $EV/${TAG}_diff3.txt || stop "class_table_diff3.py wrote no summary (read $EV/${TAG}_diff3.txt)"
  head -45 $EV/${TAG}_diff3.txt | cut -c1-160
  grep -q "SIGN LEGS: PASS" $EV/${TAG}_signs.txt || say "K-HY: FAIL -- a sign leg failed (read $EV/${TAG}_signs.txt): the set is not adopted (a verdict, the measurement is complete)"
  say "BV WS $S hy: DONE -- read: scoreboard (D1 and the HY no-shock reference), signs, diff3"
  exit 0
fi
stop "part must be ws or hy"
