#!/bin/zsh
# runs/session_6.sh -- programme OB (register 1.-1238), RUN-1 SESSION 6 of 6 (runs/QUEUE.md section 7, stage I): row BV3's remaining OWED
#   workspace reads, in the cap order of QUEUE.md section 3, within the six workspace-pilot reads, on the base session 3 chose
#   (evidence/OB_bv3_base.txt).
#   BV2 base:    W1 binv, W2 pq, W5 (joint), W3 cons, W6 ih, W4K hours_k, W4 hours_set; B0 (50 min, one more cap slot) runs first if it has not
#   record base: W1 binv, W5 (joint), W3 cons, W6 ih, W4K hours_k, W4 hours_set, W2 pq (the W3e positive control, last); the first record read
#                carries N2 (55 min instead of 45)
#   then, only when OB_OE2_W1NP=run and a cap slot is free: OE2-W1NP, the attribution repeat without OE2.P (35 min).
#   A read runs only when its CANDIDATE line says OWED (W5: only when OB_W5_EDITS names two or more hosts that survived alone, the reader's call).
#   A read whose pilot log already exists is CHECKED, never re-run, so the session can be run again after a deferral.
#   The time budget is OB_BUDGET minutes (default 180): a read that would end past it is DEFERRED, and the last line is then
#   'SESSION 6: NOT DONE -- deferred ...' (run the session again). Needs session 5's 'SESSION 5: DONE' (OE2-W1's slot is then known).
# Options: OB_W5_EDITS="binv pq"   the hosts of the joint read W5 (each OWED; two or more)
#          OB_SKIP_READS="W3 W6"   reads the reader drops (for example after a read that stopped on a model result); each is listed
#          OB_OE2_W1NP=run         the OE2 attribution repeat, only with a free slot
# Usage:  zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_6.sh
#   It re-runs itself once under ONE 'caffeinate -ims'. Log: evidence/OB_session_6.log (appended; the last line is the token). No OB_FROM: the
#   session is idempotent instead.
# Refuses to start if a MATLAB (pgrep -f 'MATLAB_R20[2]6a') or a run_dev.sh is running, if another session holds evidence/.OB_session.lock, if
# 'pmset -g batt' does not say AC Power, or if the record joint is not b7e77fdc54fb. Stops at the first missing token with a 'STOP:' line.
# The last line is 'SESSION 6: DONE' ONLY when every step that ran (or was checked) has its token and nothing was deferred. Tokens, never exit codes.
set -u
SN=6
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
[ -z "${OB_FROM:-}" ] || halt "session 6 takes no OB_FROM: it is idempotent (a read that ran is checked, not re-run); run it again without OB_FROM"
echo $$ > $LOCK; trap 'rm -f $LOCK' EXIT
typeset -a OKS SKS DEFER; OKS=(); SKS=(); DEFER=()
T0=$SECONDS; CUR=""; ST=0; MK=$EV/.OB_none.start; GO=1
begin() { CUR=$1; ST=$SECONDS; say "== $1 (about $2 min): $3"; MK=$EV/.OB_S${SN}_$1.start; : > $MK; sleep 1; }
go()    { [ $GO = 1 ]; }
want()  { local f=$1 t; shift; [ -f "$f" ] || halt "$CUR: $f is absent"; for t in "$@"; do grep -qF -- "$t" "$f" || halt "$CUR: no '$t' in ${f:t}"; done; }
wantE() { local f=$1 t; shift; [ -f "$f" ] || halt "$CUR: $f is absent"; for t in "$@"; do grep -qE -- "$t" "$f" || halt "$CUR: no line matching /$t/ in ${f:t}"; done; }
fresh() { local f; for f in "$@"; do { [ -f "$f" ] && [ "$f" -nt "$MK" ]; } || halt "$CUR: ${f:t} was not written by this run (absent, or not newer than the step's start)"; done; }
aside() { local f d=$EV/superseded/$(date +%Y%m%d_%H%M%S)_S${SN}_$CUR
  for f in "$@"; do if [ -e "$f" ]; then mkdir -p $d; mv "$f" $d/ && say "$CUR: an earlier output moved aside: ${f:t} -> superseded/${d:t}/"; fi; done; return 0; }
ok()    { OKS+=($CUR); say "== $CUR: every token found ($(( (SECONDS-ST)/60 )) min)"; }
skip()  { SKS+=("$CUR ($*)"); say "== $CUR SKIPPED BY RULE: $*"; }
say "SESSION $SN START | record $REC | $(pmset -g batt | tail -1 | cut -c1-60) | environment cleared: $OB_CLEARED | W5=${OB_W5_EDITS:-none} skip=${OB_SKIP_READS:-none} W1NP=${OB_OE2_W1NP:-no} budget=${OB_BUDGET:-180}"
capled() { local f; local -a r; r=()
  for f in $EV/BV_A_ws_pilot.log $EV/BV_B_ws_pilot.log $EV/OE1_W1_pilot.log $EV/OE2W1_ws_pilot.log $EV/OE2W1NP_ws_pilot.log $EV/OE2W1M_ws_pilot.log $EV/BV3_*_ws_pilot.log(N); do
    [ -e $f ] && r+=(${f:t:r}); done
  CAPN=${#r}; say "cap ledger (QUEUE.md section 3): $CAPN of 6 workspace-pilot reads used (${r[*]:-none})"; }
owed() { grep -qE "^CANDIDATE [|] [a-z_]+ [|] $1 [|] OWED [|]" $2 2>/dev/null; }
bvdone() { grep -qF "BV WS $1 ws: DONE" $EV/BV_$1_ws.out 2>/dev/null && grep -qF "BV WS $1 hy: DONE" $EV/BV_$1_hy.out 2>/dev/null && grep -q "^BV BASE CHECK $1: ELIGIBLE" $EV/OB_bv_base_check_$1.txt 2>/dev/null; }

# =================================================================================================== preconditions
CUR=pre
[ -s $EV/OB_bv3_base.txt ] || halt "pre: no evidence/OB_bv3_base.txt (session 3 chooses the base)"
read -r BASE BS < $EV/OB_bv3_base.txt; BS=${BS:-}
grep -q "SESSION 5: DONE" $EV/OB_session_5.log 2>/dev/null || halt "pre: session 5 has not ended DONE (OE2-W1's cap slot must be known first)"
if [ "$BASE" = bv2 ]; then
  [[ $BS == (A|B) ]] || halt "pre: OB_bv3_base.txt names no BV set"
  bvdone $BS || halt "pre: BV's read of set $BS is not complete and ELIGIBLE (BV WS $BS ws/hy DONE, OB_bv_base_check_$BS.txt): the BV base is not proven"
  CAND=$EV/BV3_candidates_bv2.txt; P2L=$EV/bv3_p2_bv2.log; ORDER=(W1 W2 W5 W3 W6 W4K W4)
elif [ "$BASE" = record ]; then
  want $EV/bv3_d0.log "BV3 D0: DONE"          # build nit: a record read uses D0's paths; D0's own token is required, not only its file
  CAND=$EV/BV3_candidates.txt; P2L=$EV/bv3_p2.log; ORDER=(W1 W5 W3 W6 W4K W4 W2)
else halt "pre: OB_bv3_base.txt says '$BASE'"; fi
want $P2L "BV3 P2: DONE (6 hosts"; want $CAND "BV3 CANDIDATES: DONE"
[ $CAND -nt $P2L ] || halt "pre: ${CAND:t} is older than ${P2L:t} (a candidates file from an earlier P2)"
say "base: $BASE${BS:+ set $BS} | OWED: $(grep -hE '^CANDIDATE [|] [a-z_]+ [|] [A-Z0-9]+ [|] OWED' $CAND | awk -F'|' '{printf "%s ", $3}')"
typeset -A EDIT; EDIT=(W1 binv W2 pq W3 cons W6 ih W4K hours_k W4 hours_set)
BUDGET=${OB_BUDGET:-180}
fits() { (( (SECONDS - T0) / 60 + $1 <= BUDGET )); }

b0run() {
  begin B0 50 "BV3-B0 the BV base step (pilot, N2 against BV's R7/R8 joint), before the first BV-base read"
  aside $EV/bv3_B0.log $EV/BV3_B0_*(N)
  BV3_BASE=bv2 BV3_BV_SET=$BS BV3_N2=0 caffeinate -ims zsh $B3/bv3_ws_read.sh B0 > $EV/bv3_B0.log 2>&1
  show $EV/bv3_B0.log "STOP|N2|B0|walls|R0 long run|DONE"
  fresh $EV/bv3_B0.log; want $EV/bv3_B0.log "BV3 WS READ (B0): DONE"; wantE $EV/BV3_B0_n2.txt "^N2 B0's pilot returns BV's R7/R8 joint .*: PASS$"
  local x; for x in panel.csv paths.txt pf_gates.txt lr_R0_report.txt q400_R0_report.txt joint_hash.txt; do [ -s $EV/BV3_base_$x ] || halt "B0: no evidence/BV3_base_$x"; done
  ok
}

# =================================================================================================== the reads, in the cap order
for L in $ORDER; do
  CUR=$L
  if [[ " ${OB_SKIP_READS:-} " == *" $L "* ]]; then skip "OB_SKIP_READS names it (the reader dropped it)"; continue; fi
  if [ $L = W5 ]; then
    if [ -z "${OB_W5_EDITS:-}" ]; then skip "OB_W5_EDITS is unset: W5 is owed only when two or more hosts survive alone (the reader's call)"; continue; fi
    E=(${=OB_W5_EDITS}); (( ${#E} >= 2 )) || halt "W5: OB_W5_EDITS must name two or more edits"
  else
    if ! owed $L $CAND; then skip "not OWED in ${CAND:t}"; continue; fi
    E=($EDIT[$L])
  fi
  if [ -e $EV/BV3_${L}_ws_pilot.log ]; then     # the read ran in session 3 or in an earlier session 6: its tokens are checked, nothing is re-run
    grep -qF "BV3 WS READ ($L): DONE" $EV/bv3_$L.log 2>/dev/null || halt "$L ran (BV3_${L}_ws_pilot.log exists) and did not finish: read evidence/bv3_$L.log; to drop it, OB_SKIP_READS='$L'"
    want $EV/BV3_${L}_digest.txt "BV3 DIGEST ($L): DONE"; OKS+=("$L(checked)"); say "== $L: ran earlier; its tokens are on disk"; continue
  fi
  NB0=0; if [ $BASE = bv2 ]; then
    if [ -e $EV/BV3_B0_ws_pilot.log ]; then grep -qF "BV3 WS READ (B0): DONE" $EV/bv3_B0.log 2>/dev/null || halt "B0 ran and did not finish: read evidence/bv3_B0.log"
    else NB0=1; fi
  fi
  N2=0; [ $BASE = record ] && [ -z "$(print -l $EV/BV3_W*_n2.txt(N))" ] && N2=1
  capled
  if (( CAPN + 1 + NB0 > 6 )); then skip "DROPPED by the cap: $CAPN of 6 used, this read needs $(( 1 + NB0 )) (QUEUE.md section 3 lists what is lost)"; continue; fi
  M=$(( 45 + 10*N2 + 50*NB0 ))
  # a deferred read keeps its place in the cap order: every later read waits for the next run of this session too
  if ! fits $M; then DEFER+=($L "(and every read after it in the order)"); say "== $L DEFERRED: about $M min would end past the $BUDGET-min budget"; break; fi
  (( NB0 )) && b0run
  begin $L $(( 45 + 10*N2 )) "BV3-$L (${E[*]}) on the $BASE base$([ $N2 = 1 ] && echo ', N2 inside (the first read of the record base)')"
  CUR=$L; aside $EV/bv3_$L.log $EV/BV3_${L}_*(N)
  typeset -a EVS; EVS=(BV3_BASE=$BASE); [ $BASE = bv2 ] && EVS+=(BV3_BV_SET=$BS); [ $N2 = 1 ] && EVS+=(BV3_N2=1)
  env $EVS caffeinate -ims zsh $B3/bv3_ws_read.sh $L $E > $EV/bv3_$L.log 2>&1
  show $EV/bv3_$L.log "STOP|N2|N1 and C-V|walls|R0 long run|digest|DONE"
  show $EV/BV3_${L}_digest.txt "^walls|^CLAUSE 4|NEWLY|^K1|CLAUSE 5"
  fresh $EV/bv3_$L.log $EV/BV3_${L}_digest.txt
  want $EV/bv3_$L.log "BV3 WS READ ($L): DONE"; want $EV/BV3_${L}_digest.txt "BV3 DIGEST ($L): DONE"
  wantE $EV/BV3_${L}_panel_diff.txt '^DEV PANEL DIFF:'
  [ $N2 = 1 ] && wantE $EV/BV3_${L}_n2.txt ': PASS$'
  ok
done

# =================================================================================================== the OE2 attribution repeat (only with a free slot)
CUR=OE2W1NP
if [ "${OB_OE2_W1NP:-}" = run ]; then
  NOP=$(source $EV/OE2_devset.env 2>/dev/null; print -r -- "${W1_ARGS_NOP:-}")
  capled
  if [ -z "$NOP" ]; then skip "OE2_devset.env carries no W1_ARGS_NOP"
  elif ! grep -qF "OE2 W1 OE2W1: DONE" $EV/OE2W1_w1.log 2>/dev/null; then skip "OE2-W1 has no DONE: the repeat attributes nothing"
  elif [ -e $EV/OE2W1NP_ws_pilot.log ]; then want $EV/OE2W1NP_w1.log "OE2 W1 OE2W1NP: DONE"; OKS+=("OE2W1NP(checked)")
  elif (( CAPN + 1 > 6 )); then skip "DROPPED by the cap ($CAPN of 6 used)"
  elif ! fits 35; then DEFER+=(OE2W1NP); say "== OE2W1NP DEFERRED: past the $BUDGET-min budget"
  else
    begin OE2W1NP 35 "OE2-W1NP, the attribution repeat without OE2.P"
    aside $EV/OE2W1NP.out
    ( source $EV/OE2_devset.env; caffeinate -ims zsh $B2/tools/oe2_w1.sh OE2W1NP "$W1_ARGS_NOP" "${W1_FQSET_NOP:-}" "$W1_THETA_NOP" ) > $EV/OE2W1NP.out 2>&1
    show $EV/OE2W1NP_w1.log "STOP|INCOMPLETE|WALL|DONE"
    fresh $EV/OE2W1NP_w1.log; want $EV/OE2W1NP_w1.log "OE2 W1 OE2W1NP: DONE"; ok
  fi
fi
capled
say "steps with every token: ${OKS[*]:-none}"
for s in $SKS; do say "skipped by rule: $s"; done
if (( ${#DEFER} )); then say "SESSION $SN: NOT DONE -- deferred by the $BUDGET-min budget: ${DEFER[*]}; run session_6.sh again"; exit 2; fi
say "SESSION $SN: DONE ($(( (SECONDS-T0)/60 )) min)"
exit 0
