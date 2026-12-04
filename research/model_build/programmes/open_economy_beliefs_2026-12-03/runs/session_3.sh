#!/bin/zsh
# runs/session_3.sh bv2 <A|B> | record -- programme OB (register 1.-1238), RUN-1 SESSION 3 of 6 (runs/QUEUE.md section 7, stage E): row BV3's
#   speed profiles and candidates on the base the BV read left (PROVISIONAL DECISION 2026-12-03: the BV-re-minted base if BV is adopted, else the
#   record; both paths are built), then business investment's workspace read when the candidates file marks it OWED.
#   bv2 <S>: E1 P2b + P1b IN the workspace BV's R7/R8 left (41) | E2 B0, the BV base step (pilot, cap slot 4; 50) | E3 W1 binv (cap slot 5; 45)
#            -> about 136 minutes. Run it STRAIGHT AFTER session 1 (set A) or session 2 (set B): the workspace joint must still be R7/R8's.
#   record:  E1r D0 (12) | E2r P2 + the candidate rule (40) | E3r W1 binv with N2 (cap slot; 55) -> about 107 minutes.
#   E2/E3 (E3r) run only when 'CANDIDATE | binv | W1 | OWED' is in the candidates file; every other OWED read waits for session 6 (QUEUE.md
#   section 3: its cap slot is decided only after OE2-W1's). The chosen base is written to evidence/OB_bv3_base.txt for session 6.
#   bv2 needs evidence/OB_bv_base_check_<S>.txt ELIGIBLE (recomputed here). record while a set is ELIGIBLE needs OB_BASE_NOTE='<the reason the
#   line-by-line read overrode it>', written beside the base.
# Usage:  zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_3.sh bv2 A    (or: ... session_3.sh record)
#   It re-runs itself once under ONE 'caffeinate -ims'. Log: evidence/OB_session_3.log (appended; the last line is the token).
#   OB_FROM=<step id> resumes: every step before <id> is CHECKED ONLY (its tokens must be on disk); <id> and the steps after it run.
# Refuses to start if a MATLAB (pgrep -f 'MATLAB_R20[2]6a') or a run_dev.sh is running, if another session holds evidence/.OB_session.lock, if
# 'pmset -g batt' does not say AC Power, or if the record joint is not b7e77fdc54fb. Stops at the first missing token with a 'STOP:' line.
# The last line is 'SESSION 3: DONE' ONLY when every step that ran (or was checked) has its token. Tokens, never exit codes.
set -u
SN=3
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
say "SESSION $SN START | record $REC | $(pmset -g batt | tail -1 | cut -c1-60) | environment cleared: $OB_CLEARED | OB_FROM=${OBF:-none} | args: $*"

bvbase() {
  local S=$1 F=$EV/OB_bv_base_check_$1.txt
  python3 - "$EV" "$S" "$RD" > $F 2>&1 <<'PY'
import json, os, re, sys
ev, S, rd = sys.argv[1:4]; res = []
def txt(d, n):
    try: return open(os.path.join(d, n), encoding='utf-8', errors='replace').read()
    except OSError: return None
def chk(n, ok, w=''): res.append((n, bool(ok), w))
e = txt(ev, f'bv_est_{S}.json'); chk(f'B3 set {S} has an ESTIMATED coefficient', e is not None and '"status": "ESTIMATED"' in e)
g = txt(ev, f'BV_gen_{S}.out'); chk(f'B4 K-INS {S}: PASS and BV GEN SCRATCH {S}: DONE', g is not None and f'K-INS {S}: PASS' in g and f'BV GEN SCRATCH {S}: DONE' in g)
try:
    J = json.load(open(os.path.join(ev, f'BV_literals_{S}.json')))
    chk('B6 K-PV: PASS', J.get('k_pv') == 'PASS')
    chk(f'B6 K-RKBB {S}: PASS or REDERIVE (provisional decision 2026-12-03)', J.get('krkbb') in ('PASS', 'REDERIVE'), J.get('krkbb'))
    chk(f'B6 SPECTRAL WALL {S}: PASS (radius < 1)', J.get('spectral_wall') == 'PASS' and float(J.get('spectral_radius', 9)) < 1, J.get('spectral_radius'))
except Exception as x: chk(f'B6 BV_literals_{S}.json readable', False, str(x))
p = txt(ev, 'BV_plant_i10y.txt'); chk('D1 PLANT I10Y: PASS', p is not None and 'PLANT I10Y: PASS' in p)
w = txt(ev, f'BV_{S}_ws.out'); chk(f'BV WS {S} ws: DONE', w is not None and f'BV WS {S} ws: DONE' in w)
rc = txt(ev, f'BV_{S}_rc.txt'); chk('CHECK RC: PASS (recalibrated at W4)', rc is not None and 'CHECK RC: PASS' in rc)
pf = txt(ev, f'BV_{S}_pf_gates.txt') or ''
for wl, note in (('W1', ' (K-LAUNCH)'), ('W2', ''), ('W3e', ' (the R492 floor is inside the verdict, pf_gates_auspac.m:29, :752)')):
    m = re.search(r'^\s*WALL %s\s*:\s*(\S+)' % wl, pf, re.M)
    chk(f'WALL {wl} true{note}', m is not None and m.group(1).lower() == 'true', m.group(1) if m else 'absent')
def rows(path):
    d = {}
    for l in open(path, encoding='utf-8', errors='replace'):
        if l.strip().startswith('LRROW'):
            q = [x.strip() for x in l.split('|')]
            if len(q) > 10 and q[3] == 'R0': d[(q[2], q[4])] = q[-1]
    return d
bad = lambda v: not v.startswith(('PASS', 'REPORT', 'ABSENT'))
for lab, base, new in (('Q200', 'RDRL1_lr_R0_report.txt', f'BV_{S}_lr_R0_report.txt'), ('Q400', 'RDRL1_q400_R0_report.txt', f'BV_{S}_q400_R0_report.txt')):
    try:
        a = rows(os.path.join(rd, base)); b = rows(os.path.join(ev, new))
        nw = sorted(f'{k[0]}:{k[1]} {b[k][:30]}' for k in b if bad(b[k]) and k in a and not bad(a[k]))
        chk(f'{lab} R0 long run: no row newly not passing against RDRL1 (lr_diff.py convention)', bool(b) and not nw, '; '.join(nw)[:400])
    except OSError as x: chk(f'{lab} R0 long-run reports readable', False, str(x))
h = txt(ev, f'BV_{S}_hy.out'); chk(f'BV WS {S} hy: DONE', h is not None and f'BV WS {S} hy: DONE' in h)
ct = txt(ev, f'BV_{S}_class_table.txt') or ''; chk('the class table is complete (its closing CLASS TABLE PROBE line)', re.search(r'^CLASS TABLE PROBE \(', ct, re.M) is not None)
d3 = txt(ev, f'BV_{S}_diff3.txt') or ''; chk('CLASS DIFF3 measured (not NOT MEASURED)', re.search(r'^CLASS DIFF3: [0-9]', d3, re.M) is not None)
sg = txt(ev, f'BV_{S}_signs.txt') or ''; chk('SIGN LEGS: PASS (K-HY sign legs, R0 MCE HY)', 'SIGN LEGS: PASS' in sg)
sb = txt(ev, f'BV_{S}_scoreboard.txt') or ''; m = re.search(r'^\s*D1: (\S+)', sb, re.M)
chk('scoreboard D1: PASS (every standard shock solves; the set\'s own measurement)', m is not None and m.group(1) == 'PASS', m.group(0).strip()[:120] if m else 'absent')
for n, o, w in res: print(f'  {"PASS" if o else "FAIL"}  {n}' + (f'  [{w}]' if w not in ('', None) else ''))
f = [n for n, o, w in res if not o]
print(f'BV BASE CHECK {S}: ' + ('ELIGIBLE -- every mechanical condition of QUEUE.md stage D holds; the line-by-line read (pilot rows, K lines, param_diff, panel_diff, diff3 bands) stays the reader\'s' if not f else 'NOT ELIGIBLE -- ' + '; '.join(f)))
PY
  sed 's/^/    /' $F | tee -a $SL
  grep -q "^BV BASE CHECK $S: ELIGIBLE" $F
}
capled() { local f; local -a r; r=()
  for f in $EV/BV_A_ws_pilot.log $EV/BV_B_ws_pilot.log $EV/OE1_W1_pilot.log $EV/OE2W1_ws_pilot.log $EV/OE2W1NP_ws_pilot.log $EV/OE2W1M_ws_pilot.log $EV/BV3_*_ws_pilot.log(N); do
    [ -e $f ] && r+=(${f:t:r}); done
  CAPN=${#r}; say "cap ledger (QUEUE.md section 3): $CAPN of 6 workspace-pilot reads used (${r[*]:-none})"; }
owed() { grep -qE "^CANDIDATE [|] [a-z_]+ [|] $1 [|] OWED [|]" $2 2>/dev/null; }
w1read() {   # $1 = base (bv2|record), $2 = BV set (bv2 only); the W1 read of business investment
  local -a EVS; EVS=(BV3_BASE=$1); [ $1 = bv2 ] && EVS+=(BV3_BV_SET=$2); [ $1 = record ] && EVS+=(BV3_N2=1)
  if go; then aside $EV/bv3_W1.log $EV/BV3_W1_*(N); env $EVS caffeinate -ims zsh $B3/bv3_ws_read.sh W1 binv > $EV/bv3_W1.log 2>&1; fi
  show $EV/bv3_W1.log "STOP|N2|N1 and C-V|walls|R0 long run|digest|DONE"
  show $EV/BV3_W1_digest.txt "^walls|^CLAUSE 4|NEWLY|^  [A-Za-z].*STALE [1-9]|^K1|CLAUSE 5"
  fresh $EV/bv3_W1.log $EV/BV3_W1_digest.txt
  want $EV/bv3_W1.log "BV3 WS READ (W1): DONE"; want $EV/BV3_W1_digest.txt "BV3 DIGEST (W1): DONE"
  wantE $EV/BV3_W1_panel_diff.txt '^DEV PANEL DIFF:'                    # build nit: the panel diff's own summary line
  [ $1 = record ] && wantE $EV/BV3_W1_n2.txt ': PASS$'
  return 0
}

# =================================================================================================== the base
BASE=${1:-}; BS=${2:-}
case $BASE in
  bv2) [[ $BS == (A|B) ]] || halt "usage: session_3.sh bv2 <A|B> | record" ;;
  record) BS="" ;;
  *) halt "usage: session_3.sh bv2 <A|B> | record" ;;
esac
want $EV/BV3_P1.txt "BV3 NATIVES: DONE"     # session 1's B2: the record read of P1 is kept in both branches (disclosure 30)
if [ $BASE = bv2 ]; then
  bvbase $BS || halt "set $BS is not ELIGIBLE as BV3's base (evidence/OB_bv_base_check_$BS.txt): session_3.sh record"
else
  EL=""; for S in A B; do [ -s $EV/BV_${S}_ws.out ] && bvbase $S && EL="$EL $S"; done
  [ -z "$EL" ] || [ -n "${OB_BASE_NOTE:-}" ] || halt "set(s)$EL are ELIGIBLE as the BV base: taking the record needs OB_BASE_NOTE='<why the line-by-line read overrode it>'"
fi
WANTB="$BASE${BS:+ $BS}"
if [ -s $EV/OB_bv3_base.txt ]; then
  [ "$(head -1 $EV/OB_bv3_base.txt)" = "$WANTB" ] || halt "the BV3 base is already '$(head -1 $EV/OB_bv3_base.txt)' (evidence/OB_bv3_base.txt): a second base needs new labels (QUEUE.md stage E)"
else
  { print -r -- "$WANTB"; print -r -- "chosen $(date '+%Y-%m-%d %H:%M') by session_3.sh${OB_BASE_NOTE:+; note: $OB_BASE_NOTE}"; } > $EV/OB_bv3_base.txt
fi
say "BV3 base: $WANTB${OB_BASE_NOTE:+ (note: $OB_BASE_NOTE)}"
capled

if [ $BASE = bv2 ]; then
  # ================================================================================================ BV2 branch
  CAND=$EV/BV3_candidates_bv2.txt
  begin E1 41 "BV3-P2b + P1b: the form K profiles IN the workspace BV's R$([ $BS = A ] && echo 7 || echo 8) left, then the candidate rule"
  if go; then
    [ "$(git hash-object $WS/auspac/model/consumption_joint.mod)" = "$(cat $EV/BV_${BS}_ws_joint.sha 2>/dev/null)" ] \
      || halt "E1: the workspace joint is not the one BV's read of set $BS piloted (something re-synced ~/AUSPAC_devws): re-run that read (session 1 OB_FROM=D3, or session 2 OB_FROM=D5b) or take the record base"
    aside $EV/bv3_p2_bv2.log $EV/BV3_P1P2_bv2.txt $CAND
    BV3_P2_SRC=$WS BV3_P2_TAG=_bv2 caffeinate -ims zsh $B3/bv3_p2.sh > $EV/bv3_p2_bv2.log 2>&1
  fi
  show $EV/bv3_p2_bv2.log "DONE|STOP"
  fresh $EV/bv3_p2_bv2.log; want $EV/bv3_p2_bv2.log "BV3 P2: DONE (6 hosts"
  PL=$EV/BV_${BS}_ws_pilot.log; [ -s $EV/BV_${BS}_ws_pilot2.log ] && PL=$EV/BV_${BS}_ws_pilot2.log   # the pilot after an RV104 re-cut
  go && python3 $B3/bv3_natives.py --root $WS --pilot-log $PL --p2 $EV --tag _bv2 > $EV/BV3_P1P2_bv2.txt 2>&1
  show $EV/BV3_P1P2_bv2.txt "MC14/MC15 assert|C-D WARNING|STOP"
  fresh $CAND; want $CAND "BV3 CANDIDATES: DONE"; [ $CAND -nt $EV/bv3_p2_bv2.log ] || halt "E1: the candidates file is older than P2b's log"
  show $CAND "^CANDIDATE|^BV3 CANDIDATES:"
  ok
  begin E2 50 "BV3-B0 the BV base step (pilot, N2 against BV's R$([ $BS = A ] && echo 7 || echo 8) joint)"
  if ! owed W1 $CAND; then skip "business investment (W1) is not OWED in BV3_candidates_bv2.txt: B0 waits for session 6, which runs it only with a later OWED read"
  else
    if go; then aside $EV/bv3_B0.log $EV/BV3_B0_*(N); BV3_BASE=bv2 BV3_BV_SET=$BS BV3_N2=0 caffeinate -ims zsh $B3/bv3_ws_read.sh B0 > $EV/bv3_B0.log 2>&1; fi
    show $EV/bv3_B0.log "STOP|N2|B0|walls|R0 long run|DONE"
    fresh $EV/bv3_B0.log; want $EV/bv3_B0.log "BV3 WS READ (B0): DONE"; wantE $EV/BV3_B0_n2.txt "^N2 B0's pilot returns BV's R7/R8 joint .*: PASS$"
    for x in panel.csv paths.txt pf_gates.txt lr_R0_report.txt q400_R0_report.txt joint_hash.txt; do [ -s $EV/BV3_base_$x ] || halt "E2: no evidence/BV3_base_$x"; done
    ok
  fi
  begin E3 45 "BV3-W1 business investment on the BV base"
  if ! owed W1 $CAND; then skip "business investment (W1) is not OWED in BV3_candidates_bv2.txt"
  else w1read bv2 $BS; ok; fi
else
  # ================================================================================================ record branch
  CAND=$EV/BV3_candidates.txt
  begin E1r 12 "BV3-D0 the Tier D null and the planted sweep (record base only)"
  if go; then aside $EV/bv3_d0.log $EV/BV3_D0.out $EV/BV3_D0_PL1.txt $EV/BV3_D0_null.txt $EV/BV3_D0_PL1b.txt $EV/BV3_D0_paths.txt; caffeinate -ims zsh $B3/bv3_d0.sh > $EV/bv3_d0.log 2>&1; fi
  show $EV/bv3_d0.log "PL1|null|STOP|REPORT|DONE"
  fresh $EV/bv3_d0.log $EV/BV3_D0.out; want $EV/bv3_d0.log "BV3 D0: DONE"; want $EV/BV3_D0.out "DEV BV3D0: DONE"; [ -s $EV/BV3_D0_paths.txt ] || halt "E1r: no BV3_D0_paths.txt"
  ok
  begin E2r 40 "BV3-P2 the form K profiles on the record, then the candidate rule"
  if go; then aside $EV/bv3_p2.log $EV/BV3_P1P2.txt $CAND; caffeinate -ims zsh $B3/bv3_p2.sh > $EV/bv3_p2.log 2>&1; fi
  show $EV/bv3_p2.log "DONE|STOP"
  fresh $EV/bv3_p2.log; want $EV/bv3_p2.log "BV3 P2: DONE (6 hosts"
  go && python3 $B3/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log --p2 $EV > $EV/BV3_P1P2.txt 2>&1
  show $EV/BV3_P1P2.txt "MC14/MC15 assert|C-D WARNING|STOP"
  fresh $CAND; want $CAND "BV3 CANDIDATES: DONE"; [ $CAND -nt $EV/bv3_p2.log ] || halt "E2r: the candidates file is older than P2's log"
  show $CAND "^CANDIDATE|^BV3 CANDIDATES:"
  ok
  begin E3r 55 "BV3-W1 business investment on the record, N2 inside (the first read of the record base)"
  if ! owed W1 $CAND; then skip "business investment (W1) is not OWED in BV3_candidates.txt"
  else want $EV/bv3_d0.log "BV3 D0: DONE"; w1read record; ok; fi      # build nit: the record read uses D0's paths, so D0's token is required
fi
capled
say "OWED in the candidates file: $(grep -hE '^CANDIDATE [|] [a-z_]+ [|] [A-Z0-9]+ [|] OWED' $CAND | awk -F'|' '{printf "%s ", $3}')-- the reads after W1 run in session 6 (cap order of QUEUE.md section 3)"
say "NEXT: session_4.sh (rows OE1, OE2 and OE3 at Tier D)"
finish
