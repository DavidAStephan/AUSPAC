#!/bin/zsh
# runs/session_5.sh -- programme OB (register 1.-1238), RUN-1 SESSION 5 of 6 (runs/QUEUE.md section 7): the OE rows' workspace reads.
#   F2 OE1-W1, the workspace pilot of P1's form (cap slot 3), with N1/K5 inside           55 min   when B7's token says form=c or form=b2
#   G2 OE2-W1, the workspace pilot of the provisional W1 set (cap slot 6)                 35 min   when OB_OE2_W1=run (+9 when the set holds OE2.T)
#   H6 OE3-W, IO's forward walls (no pilot, outside the cap)                              25 min   when OB_OE3_K3=PASS and K1, K2, C2, C3, C5 hold
#   About 115 to 125 minutes. Needs session 4's F1, G1 and H5 tokens.
# The two reader's decisions are REQUIRED (no default), read after session 4 (QUEUE.md stages G and H):
#   OB_OE2_W1=run|skip   run: a set that passed D2, D3 and Q4, or one holding OE2.P (OE2 RUNLIST W1); skipped when the OE2 queue already ran it
#   OB_OE3_K3=PASS|skip  PASS: the adjudicated D3-class sign read of IO and its K3 exchange-rate leg (oe3_walls.sh requires it); an IO pass is
#                        FOR THE PRINCIPAL, never a provisional landing (OE3_SPEC K5)
#   They are written to evidence/OB_session5_decisions.txt, which session 6 reads.
# Usage:  OB_OE2_W1=run OB_OE3_K3=skip zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_5.sh
#   It re-runs itself once under ONE 'caffeinate -ims'. Log: evidence/OB_session_5.log (appended; the last line is the token).
#   OB_FROM=<step id> resumes: every step before <id> is CHECKED ONLY (its tokens must be on disk); <id> and the steps after it run.
# Refuses to start if a MATLAB (pgrep -f 'MATLAB_R20[2]6a') or a run_dev.sh is running, if another session holds evidence/.OB_session.lock, if
# 'pmset -g batt' does not say AC Power, or if the record joint is not b7e77fdc54fb. Stops at the first missing token with a 'STOP:' line.
# The last line is 'SESSION 5: DONE' ONLY when every step that ran (or was checked) has its token. Tokens, never exit codes.
set -u
SN=5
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
capled() { local f; local -a r; r=()
  for f in $EV/BV_A_ws_pilot.log $EV/BV_B_ws_pilot.log $EV/OE1_W1_pilot.log $EV/OE2W1_ws_pilot.log $EV/OE2W1NP_ws_pilot.log $EV/OE2W1M_ws_pilot.log $EV/BV3_*_ws_pilot.log(N); do
    [ -e $f ] && r+=(${f:t:r}); done
  CAPN=${#r}; say "cap ledger (QUEUE.md section 3): $CAPN of 6 workspace-pilot reads used (${r[*]:-none})"; }

# =================================================================================================== the reader's decisions and session 4's tokens
CUR=pre
D_OE2=${OB_OE2_W1:-}; D_OE3=${OB_OE3_K3:-}
[[ $D_OE2 == (run|skip) ]] || halt "set OB_OE2_W1=run|skip (the reader's decision on OE2-W1 after D2, D3 and Q4; QUEUE.md G2)"
[[ $D_OE3 == (PASS|skip) ]] || halt "set OB_OE3_K3=PASS|skip (the adjudicated K3 read of OE3-IO; QUEUE.md H6)"
wantE $EV/OE1_queue.out '\] OE1 QUEUE END \('
wantE $EV/OE2_queue.out '\] OE2 QUEUE: DONE$'
want $EV/oe3_dev_X.log "OE3 DEV: DONE (X)"
go && print -r -- "$(date '+%Y-%m-%d %H:%M') OB_OE2_W1=$D_OE2 OB_OE3_K3=$D_OE3" >> $EV/OB_session5_decisions.txt
capled

# =================================================================================================== F2 OE1-W1
TOK=$(grep -h '^OE1 PROBE: DONE' $EV/OE1_probe.txt | tail -1); FORM=$(print -r -- $TOK | tr ' ' '\n' | grep '^form=' | cut -d= -f2)
begin F2 55 "OE1-W1: apply form $FORM, the pilot, K8 identity, Check RC, N1/K5, the panel, the walls"
if [[ $FORM != (c|b2) ]]; then skip "P1's token says form=$FORM: no form for W1 to apply"
else
  if go; then aside $EV/OE1_W1.out; caffeinate -ims zsh $B1/oe1_w1.sh > $EV/OE1_W1.out 2>&1; fi
  show $EV/OE1_W1.out "STOP|OE1c|PILOT GATE|OE1 IDENTITY|CHECK RC|OE1 K5|WALL|W1 END|NO END|fail=ii"
  fresh $EV/OE1_W1.out; wantE $EV/OE1_W1.out '\] OE1 W1 END$'
  ok
fi

# =================================================================================================== G2 OE2-W1
begin G2 35 "OE2-W1: apply the provisional W1 set, the pilot, Check RC, the panel, the walls, the long run, FQ's control"
W1A=$(source $EV/OE2_devset.env 2>/dev/null; print -r -- "${W1_ARGS:-}")
if [ $D_OE2 = skip ]; then skip "OB_OE2_W1=skip (the reader's decision after D2, D3 and Q4)"
elif [ -z "$W1A" ]; then skip "OE2_devset.env carries no provisional W1 set (W1_ARGS empty)"
elif [ -e $EV/OE2W1_ws_pilot.log ] && [ $EV/OE2W1_ws_pilot.log -nt $EV/.OB_S4_G1.start ] && grep -qE '^\[.*\] W1: .*\(theta [-0-9.]+, K7 ' $EV/OE2_queue.out; then
  say "G2: the OE2 queue already ran OE2-W1 in session 4 (the OE2.P-alone case): its token is checked, nothing is re-run"
  want $EV/OE2W1_w1.log "OE2 W1 OE2W1: DONE"; ok
else
  [[ " $W1A " == *" --m-form c "* ]] && ! grep -qE '\] OE1 W1 END$' $EV/OE1_W1.out 2>/dev/null && say "G2 NOTE: the W1 set holds OE2.M in form (c) and OE1-W1 has no END: the spec orders a conditional W1 after OE1-W1"
  if go; then
    aside $EV/OE2W1.out
    ( source $EV/OE2_devset.env; caffeinate -ims zsh $B2/tools/oe2_w1.sh OE2W1 "$W1_ARGS" "${W1_FQSET:-}" "$W1_THETA" ) > $EV/OE2W1.out 2>&1
  fi
  show $EV/OE2W1_w1.log "STOP|INCOMPLETE|APPLY OE2|PILOT GATE|CHECK RC|WALL|LRCHECK|DONE"
  fresh $EV/OE2W1_w1.log; want $EV/OE2W1_w1.log "OE2 W1 OE2W1: DONE"
  ok
fi

# =================================================================================================== H6 OE3-W
begin H6 25 "OE3-W: IO's forward walls (run_pf_gates_only on the patched joint; no pilot)"
if [ $D_OE3 = skip ]; then skip "OB_OE3_K3=skip (K3 not adjudicated PASS)"
elif ! grep -q "; K1 PASS; K2 PASS" $EV/OE3_IO_vsN_lr_diff.txt 2>/dev/null; then skip "K1 or K2 is not PASS for IO: OE3-W is not owed ($(grep -h '^OE3 LR DIFF' $EV/OE3_IO_vsN_lr_diff.txt 2>/dev/null | cut -c1-160))"
elif ! grep -q "OE3-X K3 exchange-rate leg (IO): PASS" $EV/OE3_X_controls.txt 2>/dev/null; then skip "IO's K3 exchange-rate leg is not PASS in OE3_X_controls.txt: OE3-W is not owed"
else
  if go; then aside $EV/oe3_walls.log; OE3_K3=PASS caffeinate -ims zsh $BO3/tools/oe3_walls.sh > $EV/oe3_walls.log 2>&1; fi
  show $EV/oe3_walls.log "STOP|controls read|K4|WALL|OE3-W"
  fresh $EV/oe3_walls.log; want $EV/oe3_walls.log "OE3-W: DONE"; wantE $EV/oe3_walls.log 'OE3-W K4: (PASS|KILL)'
  say "H6: an IO pass is FOR THE PRINCIPAL, never a provisional landing (OE3_SPEC K5)"
  ok
fi
capled
say "NEXT: session_6.sh (row BV3's remaining OWED reads within the cap, QUEUE.md stage I)"
finish
