#!/bin/zsh
# bv3_ws_read.sh <label> [edit ...] -- ONE row-BV3 WORKSPACE READ, the D12 pattern (rdp_review_rows_2026-12-02/tools/rv_d12.sh) with BV3's controls
# (specs/BV3_SPEC.md sections 6, 7, 9, 10). Nothing in the live tree is written; evidence goes to evidence/BV3_<label>_*. One MATLAB at a time;
# every step is judged by its token or by a report NEWER than this run's start marker, never by an exit code.
#   edits (each runs build/BV3/tools/bv3_edit_<edit>.py <workspace> <candidates file>; the value comes from the candidates file, OWED required):
#     binv (W1)  pq (W2)  cons (W3)  ih (W6)  hours_k (W4K)  hours_set (W4); several = the joint read W5 (hours_k and hours_set are exclusive)
#   BV3_BASE=record (default): sync the live tree; compare with the RECORD base files (RDRL1 reports, the cached record panel, D0's null paths block).
#   BV3_BASE=bv2: the base row BV re-minted ('bv2' is this build's older name for row BV): sync, apply BV, then read; compare with the B0 base files only.
#     PROVISIONAL DECISION (main session, 2026-12-03): the reads run on the BV base if BV is adopted, else on the record; both paths are built.
#     BV3_BASE_CMD unset (default): build/BV3/tools/bv3_bv_base.sh applies BV's set $BV3_BV_SET (default A) as bv_ws.sh W2 does and must print
#       'BV3 BV BASE: DONE'; a pilot that aborts at ROW RV104 is repaired once by build/BV/tools/bv_pin_recut.py (print form only), as bv_ws.sh W3 does
#       (the assert text is read AFTER the 'PILOT: ABORTED' token, as bv_ws.sh:80; fix round 2).
#     BV3_BASE_CMD='<shell command>' (an override, e.g. the QUEUE's $BVCMD): evaluated with WS exported; judged by its exit status (it has no token).
#   label B0 (BV3_BASE=bv2, no edits): the BV BASE STEP -- writes evidence/BV3_base_{panel.csv,paths.txt,pf_gates.txt,lr_R0_report.txt,
#     q400_R0_report.txt,joint_hash.txt} and keeps the base joint in build/BV3/tmp/base/ for N1. Its pilot must return BV's R7/R8 joint
#     (evidence/BV_<set>_ws_joint.sha) byte for byte when that file exists (N2 against R7): a STOP otherwise.
#   BV3_N2=1: the NULL PILOT first (N2): the unedited workspace's pilot must return the base joint byte for byte (record: the live joint; bv2: the
#     B0 hash, or inside B0 the second pilot must equal the first). Run it inside the FIRST read of each base.
#   BV3_CAND: the candidates file (default evidence/BV3_candidates.txt on the record base, evidence/BV3_candidates_bv2.txt on the BV2 base).
# STOPS: a MATLAB running; a used label; a missing base file; an edit refused; PILOT: ABORTED; the pilot gate not ALL PASS; N2; N1; C-V; the panel
# without its token; a gate or LR report not newer than the start marker; bv3_usign.py or the digest without its DONE token (fix round 2026-12-03:
# 'BV3 WS READ (<label>): DONE' prints only after both). Fix round 2 (2026-12-04): not on AC power; a PF gate report without its final 'PF GATES
# (auspac' line; an LR report without its final '^LR NEUTRALITY PROBE' token, or with fewer than 18 'LRARM | <arm> | R0 | SOLVED' lines (the report
# is kept; an unsolved arm is a model result for WF-2). Then: K1 and clause 5 (bv3_usign.py) and the digest (bv3_digest.py read).
# Scratch (finding BV3.5): only the Tier D workspace $HOME/AUSPAC_devws (auspac/, data/, archive/, as run_dev.sh) and build/BV3/tmp/ (start stamps,
# the kept BV base joint). Nothing else outside the programme folder.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; PR=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; TOOLS=$PR/build/BV3/tools; EV=$PR/evidence
WS=$HOME/AUSPAC_devws; BD=$PR/build/BV3/tmp/base; BKJ=$BD/consumption_joint_bv_base.mod.keep; RD=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence
L=${1:?label}; shift; EDITS=("$@"); BASE=${BV3_BASE:-record}
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm   # rv_chain.sh:51
ARML=( ${(s:,:)ARMS} ); NARMS=${#ARML[@]}   # 18
say() { echo "[$(date '+%m-%d %H:%M:%S')] BV3 $L: $*"; }
halt() { say "STOP: $*"; exit 1; }
# finding BV3.6: clear every model switch and probe variable the calling shell may carry (AUSPAC_LK/IHT/R1_NATIVE/CYX/RKBB/REBASE_*, DEV_PATCH, LR_T, PF_*):
# the blocks, build_joint, auspac_baseline, run_mini.sh and the gates read them. The explicit env settings below are set again per call.
clean_env() { local v; local -a cl; cl=(); for v in ${(k)parameters[(I)AUSPAC_*]} ${(k)parameters[(I)PF_*]} ${(k)parameters[(I)DEV_*]} ${(k)parameters[(I)MINI_*]} ${(k)parameters[(I)LR_*]} ${(k)parameters[(I)NL5_*]}; do case $v in AUSPAC_MATLAB|AUSPAC_DYNARE) ;; *) cl+=$v; unset $v;; esac; done; say "environment cleared: ${cl[*]:-nothing was set}"; }
cd $REPO; clean_env; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && halt "a MATLAB is running"
pmset -g batt | head -1 | grep -q "AC Power" || halt "not on AC power ($(pmset -g batt | tail -1 | cut -c1-60)): a long run on battery stalled the 11-30 night (as bv_ws.sh)"
[ -e $EV/BV3_${L}_ws_pilot.log ] && halt "label $L is used (evidence/BV3_${L}_ws_pilot.log exists)"
case "$WS" in $REPO*) halt "the workspace may not be inside the repository";; esac
mkdir -p $EV $BD $WS/auspac/ledger/logs; MK=$BD/start_${L}.stamp; : > $MK; sleep 1
say "start | base $BASE | edits ${EDITS[*]:-none} | live joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | $(pmset -g batt | tail -1 | cut -c1-60)"
HOSTS=(); for e in "${EDITS[@]}"; do
  case $e in binv) HOSTS+=binv;; pq) HOSTS+=price;; cons) HOSTS+=consumption;; ih) HOSTS+=dwelling;; hours_k) HOSTS+=hours_k;; hours_set) HOSTS+=hours_set;; *) halt "unknown edit $e";; esac
done
[[ " ${EDITS[*]} " == *" hours_k "* && " ${EDITS[*]} " == *" hours_set "* ]] && halt "hours_k and hours_set are exclusive"
# ---- the base files (each read compares with its own base's files only)
if [ "$BASE" = record ]; then
  [ "$L" = B0 ] && halt "B0 is the BV2 base step (BV3_BASE=bv2)"
  CAND=${BV3_CAND:-$EV/BV3_candidates.txt}; BJ=$REPO/auspac/model/consumption_joint.mod; BH=$(git hash-object $BJ)
  BCSV=$WS/devcache/record_${BH:0:12}_R200_M100_R0MCE_all.csv; BPATHS=$EV/BV3_D0_paths.txt:1/2
  for f in $BCSV $EV/BV3_D0_paths.txt $RD/RDRL1_lr_R0_report.txt $RD/RDRL1_q400_R0_report.txt $RD/RDRL1_pf_gates.txt; do [ -s $f ] || halt "record base file missing: $f"; done
elif [ "$BASE" = bv2 ]; then
  CAND=${BV3_CAND:-$EV/BV3_candidates_bv2.txt}; BVS=${BV3_BV_SET:-A}; [[ $BVS == (A|B) ]] || halt "BV3_BV_SET must be A or B"
  if [ -n "${BV3_BASE_CMD:-}" ]; then BCMD=$BV3_BASE_CMD; BDEF=0; else BCMD="BV3_BV_SET=$BVS zsh $TOOLS/bv3_bv_base.sh"; BDEF=1; fi
  if [ "$L" = B0 ]; then
    [ ${#EDITS[@]} -eq 0 ] || halt "B0 takes no edits"
  else
    BJ=$BKJ; BCSV=$EV/BV3_base_panel.csv; BPATHS=$EV/BV3_base_paths.txt:1/1
    for f in $BJ $BCSV $EV/BV3_base_paths.txt $EV/BV3_base_lr_R0_report.txt $EV/BV3_base_q400_R0_report.txt $EV/BV3_base_pf_gates.txt $EV/BV3_base_joint_hash.txt; do [ -s $f ] || halt "BV2 base file missing (run B0 first): $f"; done
    BH=$(git hash-object $BJ); [ "$BH" = "$(cat $EV/BV3_base_joint_hash.txt)" ] || halt "the kept base joint is not B0's"
  fi
else
  halt "BV3_BASE must be record or bv2"
fi
[ ${#EDITS[@]} -eq 0 ] || [ -s $CAND ] || halt "no candidates file $CAND (run P1 --p2 first)"
# ---- sync, base step
sync_ws() {
  rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
  rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
  if [ "$BASE" = bv2 ]; then
    ( export WS; eval "$BCMD" ) > $EV/BV3_${L}_bv2_apply.log 2>&1; rc=$?
    if [ $BDEF = 1 ]; then grep -q "BV3 BV BASE: DONE" $EV/BV3_${L}_bv2_apply.log || halt "bv3_bv_base.sh: $(grep -h 'BV3 BV BASE: STOP' $EV/BV3_${L}_bv2_apply.log | tail -1) (read $EV/BV3_${L}_bv2_apply.log)"
    else [ $rc -eq 0 ] || halt "BV3_BASE_CMD failed (read $EV/BV3_${L}_bv2_apply.log)"; fi
  fi
}
run_pilot1() {   # $1 = log path; the rsync keeps the live gate report's (older) mtime, and it is deleted first so only this pilot's report can pass
  rm -f $WS/auspac/gates/pilot_gate_report.txt
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $1 2>&1 )
}
pilot() {   # $1 = log path
  run_pilot1 $1
  # the BV path: bv_ws.sh W3's one print-form re-cut, then the pilot again. run_pilot.m:231 prints 'PILOT: ABORTED' and THEN getReport(ME), so the
  # assert text FOLLOWS the token (-A, as bv_ws.sh:80); only the law-mismatch assert (apply_review_rows.m:759) is repairable, the pin-count one (:757) is not
  if [ "$BASE" = bv2 ] && grep -A12 "PILOT: ABORTED" $1 | grep -q "apply_review_rows ROW RV104: the belief law"; then
    python3 $PR/build/BV/tools/bv_pin_recut.py --ws $WS > ${1%.log}_pin_recut.txt 2>&1
    grep -q "PIN RECUT: DONE" ${1%.log}_pin_recut.txt || halt "the BV pin re-cut after an RV104 abort did not complete (read ${1%.log}_pin_recut.txt)"
    say "the pilot aborted at ROW RV104: the workspace pin re-cut once (print form only); pilot again"; mv $1 ${1%.log}_rv104.log; run_pilot1 $1
  fi
  grep -q "PILOT: ABORTED" $1 && halt "the workspace pilot ABORTED: $(grep -h -B3 'PILOT: ABORTED' $1 | head -6 | cut -c1-250 | tr '\n' ' ')"
  [ $WS/auspac/gates/pilot_gate_report.txt -nt $MK ] || halt "the pilot gate report is not newer than this run's start (stale)"
  grep -q "PILOT GATE: ALL PASS" $WS/auspac/gates/pilot_gate_report.txt || halt "the pilot gate is not ALL PASS: $(grep -h 'FAIL\|WALL' $WS/auspac/gates/pilot_gate_report.txt | head -4 | cut -c1-200 | tr '\n' ' ')"
}
sync_ws
if [ "${BV3_N2:-0}" = 1 ]; then
  pilot $EV/BV3_${L}_n2_pilot.log; N2H=$(git hash-object $WS/auspac/model/consumption_joint.mod)
  if [ "$L" = B0 ]; then echo "N2 first pilot of the unedited BV2 workspace: ${N2H:0:12} (B0's main pilot must equal it)" > $EV/BV3_${L}_n2.txt
  else
    if [ "$N2H" = "$BH" ]; then echo "N2 the unedited workspace's pilot returns the base joint ${BH:0:12} byte for byte: PASS" > $EV/BV3_${L}_n2.txt
    else echo "N2 STOP: the unedited workspace's pilot returns ${N2H:0:12}, the base is ${BH:0:12}" > $EV/BV3_${L}_n2.txt; halt "$(cat $EV/BV3_${L}_n2.txt)"; fi
  fi
  say "$(cat $EV/BV3_${L}_n2.txt)"
fi
# ---- edits, pilot, N1 and C-V
for e in "${EDITS[@]}"; do python3 $TOOLS/bv3_edit_$e.py $WS $CAND >> $EV/BV3_${L}_edits.txt 2>&1 || halt "edit $e refused: $(tail -1 $EV/BV3_${L}_edits.txt)"; done
[ ${#EDITS[@]} -eq 0 ] || say "edits applied: $(grep -h 'BV3 EDIT:' $EV/BV3_${L}_edits.txt | grep -v anchor | cut -c1-200 | tr '\n' ' ')"
pilot $EV/BV3_${L}_ws_pilot.log; cp $WS/auspac/gates/pilot_gate_report.txt $EV/BV3_${L}_pilot_gate.txt
WH=$(git hash-object $WS/auspac/model/consumption_joint.mod); say "workspace pilot PASS; joint ${WH:0:12}"
if [ "$L" = B0 ]; then
  if [ "${BV3_N2:-0}" = 1 ]; then
    if [ "$WH" = "$N2H" ]; then echo "N2 two pilots of the unedited BV2 workspace return the same joint ${WH:0:12}: PASS" >> $EV/BV3_${L}_n2.txt
    else echo "N2 STOP: the two pilots differ (${N2H:0:12} vs ${WH:0:12})" >> $EV/BV3_${L}_n2.txt; halt "$(tail -1 $EV/BV3_${L}_n2.txt)"; fi
  fi
  if [ -s $EV/BV_${BVS}_ws_joint.sha ]; then   # N2 against BV's own read: the BV base this row reads is the one BV's R7/R8 read
    if [ "$WH" = "$(cat $EV/BV_${BVS}_ws_joint.sha)" ]; then echo "N2 B0's pilot returns BV's R7/R8 joint (evidence/BV_${BVS}_ws_joint.sha) ${WH:0:12} byte for byte: PASS" >> $EV/BV3_${L}_n2.txt
    else echo "N2 STOP: B0's pilot returns ${WH:0:12}, BV's read of set $BVS returned $(cut -c1-12 $EV/BV_${BVS}_ws_joint.sha) (a BV apply step missing from BV3_BASE_CMD?)" >> $EV/BV3_${L}_n2.txt; halt "$(tail -1 $EV/BV3_${L}_n2.txt)"; fi
    say "$(tail -1 $EV/BV3_${L}_n2.txt)"
  fi
  cp $WS/auspac/model/consumption_joint.mod $BKJ; echo $WH > $EV/BV3_base_joint_hash.txt
  diff <(grep -v '^\s*//' $REPO/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/BV3_B0_joint_diff_vs_record.txt
  say "B0: the BV2 base joint kept (${WH:0:12}); $(grep -c '^[<>]' $EV/BV3_B0_joint_diff_vs_record.txt) changed lines against the record"
else
  python3 $TOOLS/bv3_digest.py n1 $BJ $WS/auspac/model/consumption_joint.mod ${HOSTS[@]} > $EV/BV3_${L}_n1.txt 2>&1
  grep -q "BV3 N1: PASS" $EV/BV3_${L}_n1.txt || halt "N1: a line other than the host's speed, h and GN moved (read $EV/BV3_${L}_n1.txt)"
  grep -q "BV3 C-V: PASS" $EV/BV3_${L}_n1.txt || halt "C-V: the host's h vector did not move (the voided parameter-only read)"
  say "N1 and C-V PASS: $(grep -E '^  au_' $EV/BV3_${L}_n1.txt | tr -s ' ' | tr '\n' ';' | cut -c1-220)"
fi
# ---- the dev panel, R0 + MCE, with paths
rm -f $EV/BV3_${L}_paths.txt
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/BV3_${L}_panel.csv DEV_IMPULSES=$REPO/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= DEV_PATHS=$EV/BV3_${L}_paths.txt \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/BV3_${L}_panel.log 2>&1 )
grep -q "DEV PANEL: DONE" $EV/BV3_${L}_panel.log || halt "the dev panel did not finish (read $EV/BV3_${L}_panel.log)"
if [ "$L" = B0 ]; then
  REC=$(git hash-object $REPO/auspac/model/consumption_joint.mod | cut -c1-12); RC=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv
  [ -s $RC ] && python3 auspac/aux/dev_panel_diff.py $RC $EV/BV3_${L}_panel.csv > $EV/BV3_${L}_panel_diff_vs_record.txt 2>&1 && say "B0 against the record: $(tail -1 $EV/BV3_${L}_panel_diff_vs_record.txt)"
else
  python3 auspac/aux/dev_panel_diff.py $BCSV $EV/BV3_${L}_panel.csv > $EV/BV3_${L}_panel_diff.txt 2>&1; say "panel: $(tail -1 $EV/BV3_${L}_panel_diff.txt)"
fi
# ---- the forward walls
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/BV3_${L}_pfg.log 2>&1 )
[ $WS/auspac/gates/pf_gates_auspac_report.txt -nt $MK ] || halt "the PF gate report is not newer than this run's start (stale; read $EV/BV3_${L}_pfg.log)"
# fix round 2: a fresh but PARTIAL report (a crash after the report was opened) is not a measurement; the final line (pf_gates_auspac.m:879-884) must be there
grep -q '^PF GATES (auspac' $WS/auspac/gates/pf_gates_auspac_report.txt || halt "the PF gate report has no final 'PF GATES (auspac, ...)' line (a run cut short; read $EV/BV3_${L}_pfg.log)"
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/BV3_${L}_pf_gates.txt
say "walls (stamp $(grep -m1 'run stamp' $EV/BV3_${L}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/BV3_${L}_pf_gates.txt | tr -s ' ' | tr '\n' '|')"
# ---- the eighteen R0 long-run arms at Q200 and at Q400 (rv_chain.sh:53, :55), in the workspace
for TT in 200 400; do
  SUF=lr_R0_report; [ $TT = 400 ] && SUF=q400_R0_report
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=$TT caffeinate -ims zsh auspac/run_mini.sh BV3${L}T$TT > $EV/BV3_${L}_${SUF%_report}.log 2>&1 )
  # fix round 2: the probe writes its HEADER ('dd-form LR NEUTRALITY PROBE -- Phase N0', lr_probe.m:76) first and its TOKEN last (lr_probe.m:485,
  # '^LR NEUTRALITY PROBE ...'): a report cut short carries the header only, so the token is required at the start of a line
  [ $WS/auspac/probes/lr_neutrality_report.txt -nt $MK ] && grep -q '^LR NEUTRALITY PROBE' $WS/auspac/probes/lr_neutrality_report.txt || halt "the R0 long-run report at T=$TT is missing, stale or cut short (no final 'LR NEUTRALITY PROBE' line)"
  cp $WS/auspac/probes/lr_neutrality_report.txt $EV/BV3_${L}_${SUF}.txt; touch $MK   # the Q400 report must be newer than the Q200 copy
  ML=( $WS/auspac/ledger/logs/MINI_BV3${L}T${TT}_*.log(Nom[1]) )   # run_mini.sh writes MATLAB's output there; kept for the digest's calibration read
  if [ ${#ML[@]} -eq 1 ]; then cp $ML[1] $EV/BV3_${L}_${SUF%_report}_matlab.log; else say "note: no MATLAB log of the T=$TT mini in $WS/auspac/ledger/logs (the digest prints it missing)"; fi
  # fix round 2: every one of the eighteen arms must have SOLVED in R0 (an unsolved arm prints only 'LRARM | <arm> | R0 | ABSENT' and no LRROW, so the
  # digest would never see it). The report is kept as evidence above; the digest also counts a base arm the read did not solve as NEWLY NOT SOLVED.
  NS=$(grep -c 'LRARM | [^|]* | R0 | SOLVED' $EV/BV3_${L}_${SUF}.txt)
  [ $NS -eq $NARMS ] || halt "the R0 long-run report at T=$TT shows $NS of $NARMS arms SOLVED (not solved: $(grep -h 'LRARM | [^|]* | R0 | ABSENT' $EV/BV3_${L}_${SUF}.txt | awk -F'|' '{printf "%s", $2}' | tr -s ' ')); a model result for WF-2, kept in $EV/BV3_${L}_${SUF}.txt"
  say "R0 long run T=$TT: $(grep -h 'LR NEUTRALITY PROBE' $EV/BV3_${L}_${SUF}.txt | tail -1 | cut -c1-150)"
done
# ---- B0 writes the BV2 base files; a read is digested
if [ "$L" = B0 ]; then
  for s in panel.csv paths.txt pf_gates.txt lr_R0_report.txt q400_R0_report.txt; do cp $EV/BV3_B0_$s $EV/BV3_base_$s; done
  say "B0: the BV2 base files written (evidence/BV3_base_*); now re-run P1 and P2 on the BV2 workspace (RUNLIST BV3-P1b, BV3-P2b)"
else
  python3 $TOOLS/bv3_usign.py $BPATHS $EV/BV3_${L}_paths.txt:1/1 > $EV/BV3_${L}_usign.txt 2>&1; say "$(grep -E '^K1 \(|^CLAUSE 5:' $EV/BV3_${L}_usign.txt | tr '\n' ' ')"
  grep -q "BV3 USIGN: DONE" $EV/BV3_${L}_usign.txt && ! grep -q "STOP" $EV/BV3_${L}_usign.txt || halt "bv3_usign.py did not finish or stopped: $(grep -h -m2 'STOP' $EV/BV3_${L}_usign.txt | cut -c1-200 | tr '\n' ' ') (read $EV/BV3_${L}_usign.txt)"
  python3 $TOOLS/bv3_digest.py read $L --base $BASE --hosts ${(j:,:)HOSTS} > $EV/BV3_${L}_digest.txt 2>&1; say "digest: $(tail -1 $EV/BV3_${L}_digest.txt)"
  grep -q "BV3 DIGEST ($L): DONE" $EV/BV3_${L}_digest.txt || halt "the digest did not finish (read $EV/BV3_${L}_digest.txt)"
fi
say "BV3 WS READ ($L): DONE"
