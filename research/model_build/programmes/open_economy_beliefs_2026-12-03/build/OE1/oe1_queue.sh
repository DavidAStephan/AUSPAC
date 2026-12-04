#!/bin/zsh
# oe1_queue.sh -- programme OB, row OE1 (register 1.-1238; specs/OE1_SPEC.md section 9): the READS, ONE MATLAB AT A TIME, in order:
#   CC  checkcode on the three OE1 .m files (a parse error costs a run)
#   P1  oe1_probe.m in the block frame (CWD auspac/blocks, read-only): self-check, S1-S5, S2d, controls; its token fixes the pairs
#   T0  the null on b7e77fdc54fb: DEV_MCE=1, no edit, 18 long-run arms, own DEV_PATHS
#   T1a the rule-A (c) pair | T1b the rule-B (c) pair (skipped, and said so, if P1 prints the same pair) | T1c the (b2) pair -- each its own run_dev.sh call
#   T1d the planted RVT6 pair (read from RVT6.out, the record of 12-02), DEV_SKIP_LR=1: the positive control
#   T2  MINI_T=400, R0, 18 arms: T2null, T2a (rule-A pair), T2b (rule-B pair, if T1b ran); lr_diff against T2null
#   then lr_diff of each T1 against T0, the section 9 assertions (oe1_asserts.py) and K7 (oe1_k7.py) into evidence/.
# The pairs are READ from P1's token, never typed. Nothing in the live tree is written (P1 reads a temporary copy of the dbase under build/OE1/tmp/; Tier D runs in the
# workspace). Tokens, never exit codes. W1 (the workspace pilot) is oe1_w1.sh, run after this queue.
# ENV: OE1_WINDOW (default report, the PROVISIONAL DECISION of 2026-12-03: the probe reads the in-window dates of the S2d set, marks them, and K10
#      FIRES on them; OE1_WINDOW=stop is the spec's original stop, no token); OE1_REUSE_P1=1 (switch Q-a, runs/QUEUE.md section 4) skips P1 when
#      evidence/OE1_probe.txt carries 'OE1 PROBE: DONE', is newer than oe1_probe.m, was written on record b7e77fdc54fb and under the same OE1_WINDOW
#      (CC still runs: 1 min); OE1_ALLOW_BATTERY=1 runs off AC.
# The last line 'OE1 QUEUE END' is printed ONLY when every run that should have run has its DONE token and artefacts and the assertions read
# ALL PASS and the RVT6 positive control PASSES; otherwise the last line is 'OE1 QUEUE NO END: <what>' (an incomplete artefact is not a
# measurement, and a failed control voids the reads it controls).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$P/build/OE1; EV=$P/evidence
WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; RVE=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence
RVQ=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02/tools/rv_queue1.sh; LRD=$REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py
mkdir -p $EV; QL=$EV/OE1_queue.log
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" | tee -a $QL; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
pgrep -f 'run_dev[.]sh' > /dev/null && { say "STOP: a run_dev.sh is running (one chain per workspace)"; exit 1; }
if ! pmset -g batt | grep -q "AC Power"; then [ "${OE1_ALLOW_BATTERY:-0}" = 1 ] || { say "STOP: not on AC power: $(pmset -g batt | tail -1 | cut -c1-80) (plug in, or OE1_ALLOW_BATTERY=1)"; exit 1; }; fi
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)
[ "$REC" = b7e77fdc54fb ] || { say "STOP: the record joint is $REC, not b7e77fdc54fb: the spec's null and predictions are void"; exit 1; }
ARMS=$(grep -m1 '^ARMS=' $RVQ | cut -d= -f2); [ $(echo $ARMS | tr ',' '\n' | grep -c .) = 18 ] || { say "STOP: ARMS did not read 18 arms from $RVQ:15"; exit 1; }
export OE1_WINDOW=${OE1_WINDOW:-report}
case $OE1_WINDOW in report|stop) ;; *) say "STOP: OE1_WINDOW must be report or stop, not '$OE1_WINDOW'"; exit 1;; esac
say "OE1 QUEUE start | record $REC | $(pmset -g batt | tail -1 | cut -c1-60) | OE1_WINDOW=$OE1_WINDOW (report = the provisional decision of 2026-12-03) | OE1_REUSE_P1=${OE1_REUSE_P1:-0}"
MISS=()   # what is missing at the end: a non-empty list means no END token
# ---------------------------------------------------------------- CC
CCF=($B/oe1_probe.m $B/oe1_identity.m $B/oe1_noshock.m); L=""; for f in $CCF; do L="$L,'$f'"; done; L=${L#,}
rm -f $EV/OE1_checkcode.log
caffeinate -ims $AUSPAC_MATLAB -batch "fs={$L}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/OE1_checkcode.log 2>&1
grep -h "CC ERROR" $EV/OE1_checkcode.log | head -10 | tee -a $QL
grep -q "CHECKCODE DONE bad=0" $EV/OE1_checkcode.log || { say "STOP: checkcode (read $EV/OE1_checkcode.log)"; exit 1; }
say "CC: no parse error in the three OE1 .m files"
# ---------------------------------------------------------------- P1
REUSED=0
if [ "${OE1_REUSE_P1:-0}" = 1 ] && grep -q '^OE1 PROBE: DONE' $EV/OE1_probe.txt 2>/dev/null; then
  # Q-a: reuse only a probe output that is newer than the probe's code, written on this record, and under this OE1_WINDOW (stamp-checked)
  if [ $EV/OE1_probe.txt -nt $B/oe1_probe.m ] && grep -q "model-sha1: $REC" $EV/OE1_probe.txt && grep -q "; OE1_WINDOW=$OE1_WINDOW\$" $EV/OE1_probe.txt; then
    REUSED=1; say "P1 REUSED (OE1_REUSE_P1=1): $EV/OE1_probe.txt (written $(stat -f '%Sm' $EV/OE1_probe.txt); newer than oe1_probe.m; record $REC; OE1_WINDOW=$OE1_WINDOW)"
  else
    say "STOP: OE1_REUSE_P1=1 but $EV/OE1_probe.txt is older than oe1_probe.m, or not on record $REC, or not under OE1_WINDOW=$OE1_WINDOW: re-run P1 (unset OE1_REUSE_P1)"; exit 1
  fi
fi
if [ $REUSED = 0 ]; then
  MARK=$EV/.OE1_P1_start; : > $MARK
  ( cd auspac/blocks && caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B'); oe1_probe" > $EV/OE1_P1.log 2>&1 )
  [ $EV/OE1_probe.txt -nt $MARK ] || { say "STOP: P1 did not write evidence/OE1_probe.txt (read $EV/OE1_P1.log)"; exit 1; }
fi
grep -E "SELF-CHECK|IDENTITY: STEP INSIDE" $EV/OE1_probe.txt | cut -c1-200 | tee -a $QL
TOK=$(grep -h '^OE1 PROBE: DONE' $EV/OE1_probe.txt | tail -1)
[ -n "$TOK" ] || { say "STOP: P1 has no DONE token (self-check failed, or the S2d window stop: read $EV/OE1_probe.txt and RUNLIST block P1)"; exit 1; }
say "P1: $TOK"; grep -hE "^K(1|2|3|9|10):|^OE1 VERDICT|PLACEBO|PLANTED|    dated" $EV/OE1_probe.txt | cut -c1-220 | tee -a $QL
kv() { echo "$TOK" | tr ' ' '\n' | grep "^$1=" | cut -d= -f2; }
PA=$(kv pairA); PB=$(kv pairB); PB2=$(kv pairB2)
for v in "$PA" "$PB" "$PB2"; do [[ "$v" =~ '^[0-9]+[.][0-9]+,[0-9]+[.][0-9]+$' ]] || { say "STOP: a pair did not parse from the token ($v)"; exit 1; }; done
CTL_S=$(grep -m1 'DEV_SET au_ecm_pac_m:' $RVE/RVT6.out | sed 's/.*-> //'); CTL_L=$(grep -m1 'DEV_SET au_m_pac_L1:' $RVE/RVT6.out | sed 's/.*-> //')
[ -n "$CTL_S" ] && [ -n "$CTL_L" ] || { say "STOP: the planted RVT6 pair did not read from $RVE/RVT6.out"; exit 1; }
# ---------------------------------------------------------------- the record's cached panel (so every DEV_PATHS file holds ONE panel)
RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv
if [ ! -s $RCSV ]; then
  say "no cached record panel: warming it (no DEV_PATHS)"; DEV_MCE=1 DEV_SKIP_LR=1 caffeinate -ims zsh auspac/run_dev.sh OE1_WARM > $EV/OE1_WARM.out 2>&1
fi
[ -s $RCSV ] || { say "STOP: no cached record panel $RCSV"; exit 1; }
# ---------------------------------------------------------------- Tier D
outlog() { grep -o 'log /[^ ]*\.log' $1 | tail -1 | cut -c5-; }
LRW=$WS/auspac/probes/lr_neutrality_report.txt
lrcopy() {   # $1 label, $2 marker. The workspace LR report is TRACKED and re-synced from the live tree (rsync -a keeps the live file's older mtime),
             # so a crashed mini would leave the RECORD's report there: copy it only if it was rewritten after this run's marker.
  if [ -s $LRW ] && [ $LRW -nt $2 ]; then cp $LRW $EV/$1_lr_report.txt; else MISS+=("$1:lr_report_not_rewritten"); say "$1: the LR report was NOT rewritten by this run (not copied)"; fi
}
dev() {   # $1 label; the rest: env assignments. DEV_MCE route, one variant, its own paths file.
  local L=$1; shift; rm -f $EV/${L}_paths.txt $EV/${L}_lr_report.txt $EV/${L}_panel.csv $EV/${L}_lr_mini.log
  local MK=$EV/.${L}_start; : > $MK
  env "$@" DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/${L}_paths.txt caffeinate -ims zsh auspac/run_dev.sh $L > $EV/$L.out 2>&1
  local O=$(outlog $EV/$L.out)
  [ -n "$O" ] && cp ${O%.log}_v1.csv $EV/${L}_panel.csv 2>/dev/null
  grep -q "DEV $L: DONE" $EV/$L.out || MISS+=("$L:no_DONE")
  grep -q "did not finish" $EV/$L.out && MISS+=("$L:panel_did_not_finish")   # run_dev.sh prints DONE even after a variant's panel failed
  [ -s $EV/${L}_panel.csv ] || MISS+=("$L:no_panel_csv")
  if ! grep -q "DEV_SKIP_LR=1" <<< "$*"; then
    [ -n "$O" ] && cp ${O%.log}_lr_v1.log $EV/${L}_lr_mini.log 2>/dev/null; lrcopy $L $MK
  fi
  say "$L: $(grep -E "record dev panel|DEV PANEL DIFF:|LR NEUTRALITY|DEV $L: (DONE|STOP)|did not finish|FAILED" $EV/$L.out | cut -c1-170 | tr '\n' '|')"
}
dev OE1_T0
# T0 is the CONTROL every later read is scored against: a T0 without its DONE, its cached record panel, its panel or its LR report stops the queue
grep -q "DEV OE1_T0: DONE" $EV/OE1_T0.out && grep -q "record dev panel CACHED" $EV/OE1_T0.out && [ -s $EV/OE1_T0_panel.csv ] && [ -s $EV/OE1_T0_paths.txt ] && [ -s $EV/OE1_T0_lr_report.txt ] \
  || { say "STOP: the null T0 (the control) did not finish with its cached record panel, panel, paths and LR report (read $EV/OE1_T0.out): nothing after it can be scored"; exit 1; }
dev OE1_T1a DEV_SET="au_ecm_pac_m=${PA%,*},au_m_pac_L1=${PA#*,}"
# T1B records whether T1b ran IN THIS QUEUE (the later steps test the flag, not a file an earlier queue may have left). On a skip every T1b/T2b
# artefact of an earlier queue is deleted, so oe1_asserts.py (which tests for OE1_T1b.out) cannot read an old T1b or T2b as this run's.
if [ "$PB" = "$PA" ]; then T1B=0; rm -f $EV/OE1_T1b*(N) $EV/OE1_T2b*(N) $EV/.OE1_T1b_start(N) $EV/.OE1_T2b_start(N); say "T1b SKIPPED: P1 printed the same pair for rules A and B ($PA); earlier T1b/T2b artefacts deleted"
else T1B=1; dev OE1_T1b DEV_SET="au_ecm_pac_m=${PB%,*},au_m_pac_L1=${PB#*,}"; fi
dev OE1_T1c DEV_SET="au_ecm_pac_m=${PB2%,*},au_m_pac_L1=${PB2#*,}"
dev OE1_T1d DEV_SKIP_LR=1 DEV_SET="au_ecm_pac_m=$CTL_S,au_m_pac_L1=$CTL_L"
t2() {    # $1 label; the rest: env assignments. Phase 1 (R0 class table + the R0 mini at T = 400, 18 arms).
  local L=$1; shift; rm -f $EV/${L}_mini.log $EV/${L}_lr_report.txt
  local MK=$EV/.${L}_start; : > $MK
  env "$@" MINI_T=400 DEV_LR_ARMS=$ARMS caffeinate -ims zsh auspac/run_dev.sh $L > $EV/$L.out 2>&1
  local O=$(outlog $EV/$L.out); [ -n "$O" ] && cp ${O%.log}_lr.log $EV/${L}_mini.log 2>/dev/null
  grep -q "DEV $L: DONE" $EV/$L.out || MISS+=("$L:no_DONE")
  lrcopy $L $MK
  say "$L: $(grep -E "LR NEUTRALITY|DEV $L: (DONE|STOP)|FAILED" $EV/$L.out | cut -c1-170 | tr '\n' '|')"
}
t2 OE1_T2null
if [ -s $EV/OE1_T2null_lr_report.txt ]; then   # T2null is the Q400 control: without it T2a/T2b cannot be scored, so they are not run
  t2 OE1_T2a DEV_SET="au_ecm_pac_m=${PA%,*},au_m_pac_L1=${PA#*,}"
  [ $T1B = 1 ] && t2 OE1_T2b DEV_SET="au_ecm_pac_m=${PB%,*},au_m_pac_L1=${PB#*,}"
else
  say "T2a/T2b NOT RUN: the Q400 null T2null has no fresh LR report (read $EV/OE1_T2null.out)"; MISS+=("T2a,T2b:not_run_no_T2null")
fi
# ---------------------------------------------------------------- the reads
for L in OE1_T1a OE1_T1b OE1_T1c; do [ -s $EV/${L}_lr_report.txt ] && python3 $LRD $EV/OE1_T0_lr_report.txt $EV/${L}_lr_report.txt > $EV/${L}_lr_diff.txt 2>&1 && say "clause 4 Q200 $L: $(head -1 $EV/${L}_lr_diff.txt)"; done
for L in OE1_T2a OE1_T2b; do [ -s $EV/${L}_lr_report.txt ] && python3 $LRD $EV/OE1_T2null_lr_report.txt $EV/${L}_lr_report.txt > $EV/${L}_lr_diff.txt 2>&1 && say "clause 4 Q400 $L: $(head -1 $EV/${L}_lr_diff.txt)"; done
python3 $LRD $RVE/RDRL1_q400_R0_report.txt $EV/OE1_T2null_lr_report.txt > $EV/OE1_T2null_vs_record_q400.txt 2>&1; say "T2null against the record's Q400 report (a sanity read only): $(head -1 $EV/OE1_T2null_vs_record_q400.txt)"
PAIRS=(--pair T1a=$PA --pair T1c=$PB2 --pair T1d=$CTL_S,$CTL_L); [ $T1B = 1 ] && PAIRS+=(--pair T1b=$PB)
python3 $B/oe1_asserts.py --ev $EV --arms $ARMS $PAIRS > $EV/OE1_asserts.txt 2>&1; say "$(tail -1 $EV/OE1_asserts.txt)"
grep -q '^OE1 ASSERTS: ALL PASS' $EV/OE1_asserts.txt || MISS+=("asserts:$(tail -1 $EV/OE1_asserts.txt | tr ' ' '_' | cut -c1-80)")
CANDS=(--cand T1a=$EV/OE1_T1a_paths.txt --cand T1c=$EV/OE1_T1c_paths.txt); [ $T1B = 1 ] && CANDS+=(--cand T1b=$EV/OE1_T1b_paths.txt)
rm -f $EV/OE1_K7.txt
python3 $B/oe1_k7.py --null $EV/OE1_T0_paths.txt $CANDS --control T1d=$EV/OE1_T1d_paths.txt --panel-null $EV/OE1_T0_panel.csv --panel-control $EV/OE1_T1d_panel.csv --out $EV/OE1_K7.txt > $EV/OE1_K7.out 2>&1
grep -hE "^K7 |^CONTROL RVT6" $EV/OE1_K7.txt 2>/dev/null | cut -c1-220 | tee -a $QL
grep -q '^K7 T1a' $EV/OE1_K7.txt 2>/dev/null || MISS+=("K7:no_K7_T1a_line(read_OE1_K7.out)")
grep -qE '^CONTROL RVT6 .*-> PASS$' $EV/OE1_K7.txt 2>/dev/null || MISS+=("K7:the_RVT6_positive_control_did_not_PASS")
if [ ${#MISS} -eq 0 ]; then say "OE1 QUEUE END (next: oe1_w1.sh, RUNLIST block W1)"
else say "OE1 QUEUE NO END: ${MISS[*]} (a missing artefact or a failed control: read each named run before W1)"; exit 1; fi
