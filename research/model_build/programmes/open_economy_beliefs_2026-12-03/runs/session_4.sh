#!/bin/zsh
# runs/session_4.sh -- programme OB (register 1.-1238), RUN-1 SESSION 4 of 6 (runs/QUEUE.md section 7, stages F, G and H at Tier D):
#   F1 OE1's queue (OE1_WINDOW=report, the provisional decision; OE1_REUSE_P1=1: P1 is read from session 1's B7, never redrawn)     64 min
#   G1 OE2's queue (OE2_REUSE_P1=1 from B8; OE2_NULL_FROM_OE1=1: D0 and Q4N are OE1-T0 and OE1-T2null)              24 to 44 min
#      (the OE2 queue runs OE2-W1 ITSELF, +35 min and cap slot 6, only when the W1 set holds OE2.P alone, D2MODE=NONE)
#   H1 OE3-A | H2 OE3-IO | H3 OE3-C | H4 OE3-S | H5 X (C3, C5, K1, K2, the K3 exchange-rate leg) | H7 the null cross-read          31 min
#   About 120 to 175 minutes. Needs session 1's B7 (OE1-P1), B8 (OE2-P1) and C2 (OE3-N) tokens; it does not touch row BV or BV3's evidence.
# Usage:  zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_4.sh
#   It re-runs itself once under ONE 'caffeinate -ims'. Log: evidence/OB_session_4.log (appended; the last line is the token).
#   OB_FROM=<step id> resumes: every step before <id> is CHECKED ONLY (its tokens must be on disk); <id> and the steps after it run.
# Refuses to start if a MATLAB (pgrep -f 'MATLAB_R20[2]6a') or a run_dev.sh is running, if another session holds evidence/.OB_session.lock, if
# 'pmset -g batt' does not say AC Power, or if the record joint is not b7e77fdc54fb. Stops at the first missing token with a 'STOP:' line.
# The last line is 'SESSION 4: DONE' ONLY when every step that ran (or was checked) has its token. Tokens, never exit codes.
# After this session the reader decides two things for session 5: OB_OE2_W1=run|skip (D2, D3 and Q4 read) and OB_OE3_K3=PASS|skip (IO's K3).
set -u
SN=4
REPO=/Users/davidstephan/Documents/AUSPAC
PR=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03
EV=$PR/evidence; WS=$HOME/AUSPAC_devws
if [ "${OB_CAFFEINATED:-0}" != 1 ]; then export OB_CAFFEINATED=1; exec caffeinate -ims /bin/zsh "${0:A}" "$@"; fi
BB=$PR/build/BV; B3=$PR/build/BV3/tools; B1=$PR/build/OE1; B2=$PR/build/OE2; BO3=$PR/build/OE3
RD=$REPO/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence
SL=$EV/OB_session_$SN.log; LOCK=$EV/.OB_session.lock; RECX=b7e77fdc54fb
mkdir -p $EV
say()  { print -r -- "[$(date '+%m-%d %H:%M:%S')] S$SN $*" | tee -a $SL; }
halt() { say "STOP: $*"; say "SESSION $SN: STOPPED (no DONE)"; exit 1; }
show() { [ -f "$1" ] && grep -hE -- "$2" "$1" | cut -c1-230 | sed 's/^/    /' | tee -a $SL; return 0; }
ob_clean() {
  local v; local -a cl; cl=()
  for v in ${(k)parameters[(I)AUSPAC_*]} ${(k)parameters[(I)DEV_*]} ${(k)parameters[(I)MINI_*]} ${(k)parameters[(I)PF_*]} ${(k)parameters[(I)LR_*]} \
           ${(k)parameters[(I)NL5_*]} ${(k)parameters[(I)EXTRA_*]} ${(k)parameters[(I)BV_*]} ${(k)parameters[(I)BV3_*]} ${(k)parameters[(I)OE1_*]} \
           ${(k)parameters[(I)OE2_*]} ${(k)parameters[(I)OE3_*]}; do
    case $v in AUSPAC_MATLAB|AUSPAC_DYNARE) ;; *) cl+=($v); unset $v ;; esac
  done
  OB_CLEARED="${cl[*]:-nothing was set}"
}
ob_clean; cd $REPO || exit 1; source auspac/aux/auspac_env.sh
[ -e $LOCK ] && kill -0 "$(cat $LOCK 2>/dev/null)" 2>/dev/null && halt "another session (pid $(cat $LOCK)) holds $LOCK"
pgrep -f 'MATLAB_R20[2]6a' > /dev/null && halt "a MATLAB is running (one MATLAB at a time)"
pgrep -f 'run_dev[.]sh' > /dev/null && halt "a run_dev.sh is running (one chain per workspace)"
pmset -g batt | head -1 | grep -q "AC Power" || halt "not on AC Power: '$(pmset -g batt | head -1)' (charger in, lid open)"
[ -x "${AUSPAC_MATLAB:-}" ] || halt "AUSPAC_MATLAB is not an executable after auspac_env.sh"
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)
[ "$REC" = $RECX ] || halt "the record joint is $REC, not $RECX: every null and record read of the queue is void"
echo $$ > $LOCK; trap 'rm -f $LOCK' EXIT
OBF=${OB_FROM:-}; GO=1; [ -n "$OBF" ] && GO=0
typeset -a OKS SKS; OKS=(); SKS=()
T0=$SECONDS; CUR=""; ST=0; MK=$EV/.OB_none.start
begin() { CUR=$1; ST=$SECONDS; [ $GO = 0 ] && [ "$1" = "$OBF" ] && GO=1
  if [ $GO = 1 ]; then say "== $1 (about $2 min): $3"; MK=$EV/.OB_S${SN}_$1.start; : > $MK; sleep 1; else say "== $1 CHECK ONLY (before OB_FROM=$OBF): $3"; fi; }
go()    { [ $GO = 1 ]; }
want()  { local f=$1 t; shift; [ -f "$f" ] || halt "$CUR: $f is absent"; for t in "$@"; do grep -qF -- "$t" "$f" || halt "$CUR: no '$t' in ${f:t}"; done; }
wantE() { local f=$1 t; shift; [ -f "$f" ] || halt "$CUR: $f is absent"; for t in "$@"; do grep -qE -- "$t" "$f" || halt "$CUR: no line matching /$t/ in ${f:t}"; done; }
fresh() { go || return 0; local f; for f in "$@"; do { [ -f "$f" ] && [ "$f" -nt "$MK" ]; } || halt "$CUR: ${f:t} was not written by this run (absent, or not newer than the step's start)"; done; }
nofail(){ local f=$1 p=$2; [ -f "$f" ] || halt "$CUR: $f is absent"; grep -qE -- "$p" "$f" && halt "$CUR: '$(grep -m1 -E -- "$p" "$f" | cut -c1-180)' in ${f:t}"; return 0; }
aside() { go || return 0; local f d=$EV/superseded/$(date +%Y%m%d_%H%M%S)_S${SN}_$CUR
  for f in "$@"; do if [ -e "$f" ]; then mkdir -p $d; mv "$f" $d/ && say "$CUR: an earlier output moved aside: ${f:t} -> superseded/${d:t}/"; fi; done; return 0; }
ok()    { OKS+=($CUR); say "== $CUR: every token found ($(( (SECONDS-ST)/60 )) min)"; }
skip()  { SKS+=("$CUR ($*)"); say "== $CUR SKIPPED BY RULE: $*"; }
finish(){ [ $GO = 1 ] || halt "OB_FROM=$OBF names no step of session $SN"; say "steps with every token: ${OKS[*]:-none}"
  local s; for s in $SKS; do say "skipped by rule: $s"; done; say "SESSION $SN: DONE ($(( (SECONDS-T0)/60 )) min)"; exit 0; }
say "SESSION $SN START | record $REC | $(pmset -g batt | tail -1 | cut -c1-60) | environment cleared: $OB_CLEARED | OB_FROM=${OBF:-none}"

# =================================================================================================== preconditions (session 1's tokens)
CUR=pre
wantE $EV/OE1_probe.txt '^OE1 PROBE: DONE form=' "model-sha1: $RECX" '; OE1_WINDOW=report$'
[ $EV/OE1_probe.txt -nt $B1/oe1_probe.m ] || halt "pre: OE1_probe.txt is older than oe1_probe.m: OE1_REUSE_P1 would refuse; re-run session 1 from B7"
[ "$(tail -1 $EV/OE2_P1_estimates.txt 2>/dev/null)" = "OE2 PROBE: DONE" ] || halt "pre: OE2_P1_estimates.txt does not end 'OE2 PROBE: DONE' (session 1 B8)"
[ $EV/OE2_P1_estimates.txt -nt $EV/OE1_probe.txt ] || halt "pre: OE1-P1 is newer than OE2-P1 (interaction I-6): re-run session 1 from B8"
want $EV/oe3_dev_N.log "OE3 DEV: DONE (N)"
[ -s $WS/devcache/record_${RECX}_R200_M100_R0MCE_all.csv ] || say "NOTE: the record cache is gone: OE1's queue warms it (OE1_WARM, about 16 min more)"

# =================================================================================================== stage F
begin F1 64 "OE1's queue: CC, P1 REUSED, T0 (the control), T1a-T1d, T2null, T2a(, T2b), the assertions, K7"
if go; then
  aside $EV/OE1_queue.out
  OE1_WINDOW=report OE1_REUSE_P1=1 caffeinate -ims zsh $B1/oe1_queue.sh > $EV/OE1_queue.out 2>&1
fi
show $EV/OE1_queue.out "STOP|P1 REUSED|T1b SKIPPED|^\[.*OE1_T0:|clause 4|OE1 ASSERTS|^K7 |CONTROL RVT6|QUEUE END|NO END"
fresh $EV/OE1_queue.out; wantE $EV/OE1_queue.out '\] OE1 QUEUE END \('
ok

# =================================================================================================== stage G
begin G1 44 "OE2's queue: C0, P1 REUSED, theta, devset, P2, D0 and Q4N from OE1, D1, D2 (if owed), FQ, D3, Q4"
if go; then
  aside $EV/OE2_queue.out
  OE2_REUSE_P1=1 OE2_NULL_FROM_OE1=1 caffeinate -ims zsh $B2/tools/oe2_queue.sh > $EV/OE2_queue.out 2>&1
fi
show $EV/OE2_queue.out "STOP|INCOMPLETE|P1 REUSED|FROM OE1|D1 CONTROL|LRCHECK|D2|row FQ|Q200 against|Q400 against|^\[.*W1|OE2 QUEUE"
fresh $EV/OE2_queue.out; wantE $EV/OE2_queue.out '\] OE2 QUEUE: DONE$'
grep -qE '^\[.*\] W1: .*\(theta [-0-9.]+, K7 ' $EV/OE2_queue.out && { want $EV/OE2W1_w1.log "OE2 W1 OE2W1: DONE"; say "G1: the OE2 queue ran OE2-W1 itself (OE2.P alone): cap slot 6 used"; }
ok

# =================================================================================================== stage H
for s in A IO C; do
  case $s in A) id=H1 ;; IO) id=H2 ;; C) id=H3 ;; esac
  begin $id 8 "OE3-$s (Tier D MCE, eighteen long-run arms, the pcdv patch)"
  if go; then aside $EV/OE3_$s.out $EV/oe3_dev_$s.log; caffeinate -ims zsh $BO3/tools/oe3_dev.sh $s > $EV/oe3_dev_$s.log 2>&1; fi
  show $EV/oe3_dev_$s.log "STOP|DONE"
  fresh $EV/oe3_dev_$s.log; want $EV/oe3_dev_$s.log "$s DONE:" "OE3 DEV: DONE ($s)"
  ok
done
begin H4 6 "OE3-S the spread probe in R0 for N, IO and C (C2 is a control: a FAIL stops S)"
if go; then aside $EV/oe3_dev_S.log $EV/OE3_S_N.txt $EV/OE3_S_IO.txt $EV/OE3_S_C.txt; caffeinate -ims zsh $BO3/tools/oe3_dev.sh S > $EV/oe3_dev_S.log 2>&1; fi
show $EV/oe3_dev_S.log "STOP|^.*S (N|IO|C):|DONE"
fresh $EV/oe3_dev_S.log; want $EV/oe3_dev_S.log "OE3 DEV: DONE (S)"
for x in N IO C; do want $EV/OE3_S_$x.txt "OE3-S C2 ($x): PASS" "PROBE OE3-S-$x: DONE"; done
ok
begin H5 1 "X: the comparisons; C3 and C5 are controls (a FAIL stops X), K1, K2 and the K3 exchange-rate leg are verdicts"
if go; then aside $EV/oe3_dev_X.log $EV/OE3_X_controls.txt; caffeinate -ims zsh $BO3/tools/oe3_dev.sh X > $EV/oe3_dev_X.log 2>&1; fi
show $EV/oe3_dev_X.log "STOP|controls|DONE"
fresh $EV/oe3_dev_X.log $EV/OE3_X_controls.txt; want $EV/oe3_dev_X.log "OE3 DEV: DONE (X)"; want $EV/OE3_X_controls.txt "OE3-X: DONE"; want $EV/OE3_R.txt "OE3 RULE DECOMP (N): DONE"
show $EV/OE3_X_controls.txt "C3|C5|OE3 LR DIFF|K3 exchange-rate leg"
ok
begin H7 0 "the null cross-read: OE1-T0's panel against OE3-N's (MATLAB-free; expect 0 sign and about 0 move)"
if go; then aside $EV/OB_null_T0_vs_OE3N.txt; python3 auspac/aux/dev_panel_diff.py $EV/OE1_T0_panel.csv $EV/OE3_N_panel.csv > $EV/OB_null_T0_vs_OE3N.txt 2>&1; fi
fresh $EV/OB_null_T0_vs_OE3N.txt; wantE $EV/OB_null_T0_vs_OE3N.txt '^DEV PANEL DIFF: [0-9]'; show $EV/OB_null_T0_vs_OE3N.txt '^DEV PANEL DIFF: [0-9]'
ok

# =================================================================================================== what session 5 needs (reads, not steps)
TOK=$(grep -h '^OE1 PROBE: DONE' $EV/OE1_probe.txt | tail -1); FORM=$(print -r -- $TOK | tr ' ' '\n' | grep '^form=' | cut -d= -f2)
say "for session 5: OE1 form=$FORM -> OE1-W1 $([[ $FORM == (c|b2) ]] && echo 'OWED (cap slot 3; form c runs even when K10 fires: the principal needs its walls)' || echo 'not owed')"
show $EV/OE2_devset.txt "^W1|ADOPTION|kept OUT"
say "for session 5: OE2-W1 needs OB_OE2_W1=run (a set that passed D2, D3 and Q4, or one holding OE2.P) or OB_OE2_W1=skip"
show $EV/OE3_IO_vsN_lr_diff.txt '^OE3 LR DIFF'; show $EV/OE3_IO_signlegs.txt 'K3 exchange-rate leg'
say "for session 5: OE3-W needs OB_OE3_K3=PASS (the adjudicated D3-class sign read of IO and its K3 leg) or OB_OE3_K3=skip; an IO pass is FOR THE PRINCIPAL"
finish
