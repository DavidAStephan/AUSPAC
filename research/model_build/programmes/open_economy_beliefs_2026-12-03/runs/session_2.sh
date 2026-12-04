#!/bin/zsh
# runs/session_2.sh "<the clause set A failed>" -- programme OB (register 1.-1238), RUN-1 SESSION 2 of 6 (runs/QUEUE.md section 7, stage D5):
#   row BV's set B, ONLY when set A failed a clause other than K-PV or K-INS (BV RUNLIST R8) and the files admit set B.
#   D5a BV-R6 for B (Tier D, 4 min) | D5b BV-R8 set B in the workspace (pilot: cap slot 2, 45 min) | D5c BV-R8b (20 min). About 70 minutes.
#   The argument names set A's failing clause, read line by line after session 1 (for example 'K-GN UNTRACED' or 'Q200 eps_g newly FAIL');
#   it is written to evidence/OB_session2_reason.txt. Set B re-syncs ~/AUSPAC_devws, so set A's piloted workspace is lost.
# Usage:  zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_2.sh "<clause>"
#   It re-runs itself once under ONE 'caffeinate -ims'. Log: evidence/OB_session_2.log (appended; the last line is the token).
#   OB_FROM=<step id> resumes: every step before <id> is CHECKED ONLY (its tokens must be on disk); <id> and the steps after it run.
# Refuses to start if a MATLAB (pgrep -f 'MATLAB_R20[2]6a') or a run_dev.sh is running, if another session holds evidence/.OB_session.lock, if
# 'pmset -g batt' does not say AC Power, or if the record joint is not b7e77fdc54fb. Stops at the first missing token with a 'STOP:' line.
# The last line is 'SESSION 2: DONE' ONLY when every step that ran (or was checked) has its token. Tokens, never exit codes.
# After this session: read D5b/D5c line by line; if set B stands, session_3.sh bv2 B straight away (nothing may re-sync ~/AUSPAC_devws first).
set -u
SN=2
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

setwhy() {
  python3 - "$EV" "$1" <<'PY'
import json, os, sys
ev, S = sys.argv[1:3]; why = []
def rd(n):
    try: return open(os.path.join(ev, n), encoding='utf-8', errors='replace').read()
    except OSError: return None
e = rd(f'bv_est_{S}.json')
if e is None or '"status": "ESTIMATED"' not in e: why.append(f'set {S} has no ESTIMATED coefficient (row BV NOT ADOPTED on set {S})')
else:
    g = rd(f'BV_gen_{S}.out')
    if g is None or f'K-INS {S}: PASS' not in g: why.append(f'K-INS {S} did not pass')
    try:
        J = json.load(open(os.path.join(ev, f'BV_literals_{S}.json')))
        if J.get('k_pv') != 'PASS': why.append('K-PV is not PASS')
        if J.get('krkbb') not in ('PASS', 'REDERIVE'): why.append(f"K-RKBB {S}: {J.get('krkbb')} (only FAIL refuses; REDERIVE goes on, provisional decision)")
        if J.get('spectral_wall') != 'PASS': why.append(f"SPECTRAL WALL {S}: {J.get('spectral_wall')} (radius {J.get('spectral_radius')})")
    except Exception as x: why.append(f'BV_literals_{S}.json unreadable ({x})')
p = rd('BV_plant_i10y.txt')
if p is None or 'PLANT I10Y: PASS' not in p: why.append('PLANT I10Y is not PASS (R5 is the gate before R6: stop)')
print('; '.join(why))
PY
}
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

# =================================================================================================== preconditions (session 1's tokens)
WHYA_TXT=${1:-}
[ -n "$WHYA_TXT" ] || halt "name the clause set A failed (a clause other than K-PV or K-INS): zsh session_2.sh \"<clause>\""
want $EV/BV_companion.txt "PROBE BV-P2: DONE" "K-PV: PASS"
wantE $EV/BV_plant_i10y.txt '^PLANT I10Y: PASS'
WHYB=$(setwhy B); [ -z "$WHYB" ] || halt "set B is not admitted to R8: $WHYB"
grep -q "K-INS A: PASS" $EV/BV_gen_A.out 2>/dev/null || halt "set A did not pass K-INS: R8 is not owed (BV RUNLIST R8: only a clause other than K-PV or K-INS)"
go && print -r -- "$(date '+%Y-%m-%d %H:%M') set A failed: $WHYA_TXT" >> $EV/OB_session2_reason.txt
say "set A failed (the reader's line): $WHYA_TXT"

# =================================================================================================== stage D5
begin D5a 4 "BV-R6 for set B (optional in the RUNLIST; Tier D MCE, old minted h)"
if go; then
  aside $EV/BV_B_lit.out $EV/BV_B_lit_paths.txt
  DEV_MCE=1 BV_SET=B DEV_PATHS=$EV/BV_B_lit_paths.txt DEV_PATCH=$BB/patches/bv_lit_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_B_lit > $EV/BV_B_lit.out 2>&1
fi
show $EV/BV_B_lit.out "BV LIT PATCH|PREDICTED|edited joint|record dev panel|DEV PANEL DIFF|DEV BV_B_lit"
fresh $EV/BV_B_lit.out; want $EV/BV_B_lit.out "DEV BV_B_lit: DONE" "record dev panel CACHED"; nofail $EV/BV_B_lit.out "did not finish|DEV BV_B_lit: STOP"; ok

begin D5b 45 "BV-R8 set B in the workspace: apply, PILOT (cap slot 2), Check RC, K lines, panel, walls, eighteen R0 arms at Q200 and Q400"
if go; then
  typeset -a AS; AS=(); for f in $EV/BV_B_*(N); do case ${f:t} in BV_B_lit*) ;; *) AS+=($f) ;; esac; done; aside $AS
  caffeinate -ims zsh $BB/tools/bv_ws.sh B ws > $EV/BV_B_ws.out 2>&1
fi
show $EV/BV_B_ws.out "STOP|K-(ZERO|GN|LIT)|WALL|W3E|TRACED|CHECK B|W3 |W4 |W6 |W8 |against RDRL1"
fresh $EV/BV_B_ws.out; want $EV/BV_B_ws.out "BV WS B ws: DONE"
if grep -qE '^[[:space:]]*WALL W1[[:space:]]*:[[:space:]]*true' $EV/BV_B_pf_gates.txt; then say "K-LAUNCH B: PASS (WALL W1 true)"
else say "K-LAUNCH B: FAIL (WALL W1 is not true: a kill clause of BV_SPEC section 7; set B is not adopted)"; fi
ok

begin D5c 20 "BV-R8b the class table in three regimes on R8's workspace (straight after D5b)"
if go; then
  [ "$(git hash-object $WS/auspac/model/consumption_joint.mod)" = "$(cat $EV/BV_B_ws_joint.sha 2>/dev/null)" ] || halt "D5c: the workspace joint is not the one R8 piloted: re-run from D5b"
  aside $EV/BV_B_hy.out $EV/BV_B_classtab.log $EV/BV_B_class_table.txt $EV/BV_B_scoreboard.txt $EV/BV_B_signs.txt $EV/BV_B_diff3.txt
  caffeinate -ims zsh $BB/tools/bv_ws.sh B hy > $EV/BV_B_hy.out 2>&1
fi
show $EV/BV_B_hy.out "STOP|K-HY|D1:|SIGN LEGS|CLASS DIFF3"
fresh $EV/BV_B_hy.out; want $EV/BV_B_hy.out "BV WS B hy: DONE"
wantE $EV/BV_B_class_table.txt '^CLASS TABLE PROBE \('; wantE $EV/BV_B_diff3.txt '^CLASS DIFF3: [0-9]'
ok

say "-- the base decision for row BV3 on set B (QUEUE.md stage D)"
if bvbase B; then say "NEXT: read D5b/D5c line by line; if set B stands, run session_3.sh bv2 B straight away (nothing may re-sync ~/AUSPAC_devws first)"
else say "NEXT: set B is not eligible as BV3's base: session_3.sh record"; fi
finish
