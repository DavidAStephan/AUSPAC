#!/bin/zsh
# runs/session_1.sh -- programme OB (register 1.-1238), RUN-1 SESSION 1 of 6 (runs/QUEUE.md section 7): stages A to D on the record b7e77fdc54fb.
#   A1 checkcode | B1 BV-R1 | B2 BV3-P1 | B3 BV-R2 | B4 BV-R3a | B5 OE3-P | B6 BV-R3 | B7 OE1-P1 (OE1_WINDOW=report) | B8 OE2-P1 + theta + devset
#   C2 OE3-N | D1 BV-R5 (planted control) | D2 BV-R6 | D3 BV-R7 (workspace pilot, cap slot 1) | D4 BV-R7b
#   About 105 minutes. D2 to D4 run only for a set A that passed B3, B4, B6 and D1 (the written rule below); otherwise they are SKIPPED BY RULE.
# Usage:  zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_1.sh
#   It re-runs itself once under ONE 'caffeinate -ims'. Log: evidence/OB_session_1.log (appended; the last line is the token).
#   OB_FROM=<step id> resumes: every step before <id> is CHECKED ONLY (its tokens must be on disk); <id> and the steps after it run.
# Refuses to start if a MATLAB (pgrep -f 'MATLAB_R20[2]6a') or a run_dev.sh is running, if another session holds evidence/.OB_session.lock, if
# 'pmset -g batt' does not say AC Power, or if the record joint is not b7e77fdc54fb. Stops at the first missing token with a 'STOP:' line.
# The last line is 'SESSION 1: DONE' ONLY when every step that ran (or was checked) has its token; a step skipped by a written rule is listed as
# 'skipped by rule'. Tokens, never exit codes. Evidence is never deleted: a step that runs again first moves its old outputs to evidence/superseded/.
# After this session: read D3 and D4 line by line (QUEUE.md stage D), then session_2.sh (set B, only if set A failed a clause) or session_3.sh.
set -u
SN=1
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
# ---- the calling shell's model switches and probe variables are cleared (a stray DEV_SET, MINI_T, AUSPAC_LK, AUSPAC_RKBB, BV_EV ... would reach the runs)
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
# ---- step machinery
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

# ---- the written rule for a set's workspace read (QUEUE.md stage D): prints nothing when set S may go on, else the reasons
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
# ---- the mechanical base check (QUEUE.md stage D): written to evidence/OB_bv_base_check_<S>.txt; returns 0 only when ELIGIBLE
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

# =================================================================================================== stage A
begin A1 2 "checkcode on the ten new .m files"
CCF=($BB/probes/bv_est.m $BB/probes/bv_pv.m $B3/bv3_pac_profile.m $B1/oe1_probe.m $B1/oe1_identity.m $B1/oe1_noshock.m \
     $B2/probes/oe2_trade_probe.m $B2/probes/oe2_comp_read.m $BO3/tools/oe3_probe.m $BO3/tools/oe3_spread_probe.m)
if go; then
  for f in $CCF; do [ -s $f ] || halt "A1: $f is absent"; done
  aside $EV/OB_checkcode.log
  L=""; for f in $CCF; do L="$L,'$f'"; done; L=${L#,}
  caffeinate -ims $AUSPAC_MATLAB -batch "fs={$L}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/OB_checkcode.log 2>&1
  show $EV/OB_checkcode.log "CC ERROR"
fi
fresh $EV/OB_checkcode.log; want $EV/OB_checkcode.log "CHECKCODE DONE bad=0"; ok

# =================================================================================================== stage B
begin B1 1 "BV-R1 bv_static.py (no MATLAB)"
if go; then
  aside $EV/BV_static.txt $EV/BV_record_literals.json
  python3 $BB/tools/bv_static.py > $EV/BV_static.txt 2>&1
fi
show $EV/BV_static.txt "^S[1-7]|^BV STATIC"
fresh $EV/BV_static.txt $EV/BV_record_literals.json; want $EV/BV_static.txt "BV STATIC: PASS" "BV STATIC: DONE"; [ -s $EV/BV_record_literals.json ] || halt "B1: no BV_record_literals.json"; ok

begin B2 1 "BV3-P1 natives table on the record (no MATLAB)"
if go; then aside $EV/BV3_P1.txt; python3 $B3/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log > $EV/BV3_P1.txt 2>&1; fi
show $EV/BV3_P1.txt "K3 SELF-CHECK|ex-2020-21|BV3 NATIVES"
fresh $EV/BV3_P1.txt; want $EV/BV3_P1.txt "BV3 NATIVES: DONE"; ok

begin B3 3 "BV-R2 bv_est (PROBE BV-P1)"
if go; then
  aside $EV/BV_est.txt $EV/BV_est.log $EV/bv_est_A.json $EV/bv_est_B.json $EV/bv_est_resid.mat    # build nit: no earlier report can read as this run's
  caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$BB/probes'); bv_est" > $EV/BV_est.log 2>&1
fi
fresh $EV/BV_est.txt $EV/bv_est_A.json; want $EV/BV_est.txt "PROBE BV-P1: DONE"
show $EV/BV_est.txt "PROVENANCE|CIRCULAR|SC1 PLANT|FOR THE PRINCIPAL|G-FREE|ADOPTION SET|SIGN DIFFERS"
say "B3: ESTIMATED coefficients in set A: $(grep -c '"status": "ESTIMATED"' $EV/bv_est_A.json); in set B: $(grep -c '"status": "ESTIMATED"' $EV/bv_est_B.json 2>/dev/null)"
grep -q '"status": "ESTIMATED"' $EV/bv_est_A.json || say "B3: set A has no ESTIMATED coefficient: row BV is NOT ADOPTED; D2 to D4 are skipped by rule and BV3 takes the record base"
ok

begin B4 1 "BV-R3a the generator in a scratch tree, per estimated set, with K-INS (no MATLAB)"
for S in A B; do
  if grep -q '"status": "ESTIMATED"' $EV/bv_est_$S.json 2>/dev/null; then
    if go; then
      case $S in A) aside $EV/BV_gen_A $EV/BV_gen_A.out ;; B) aside $EV/BV_gen_B $EV/BV_gen_B.out ;; esac
      python3 $BB/tools/bv_gen_scratch.py $S > $EV/BV_gen_$S.out 2>&1
    fi
    show $EV/BV_gen_$S.out "K-INS|BV GEN SCRATCH|NOTE"
    fresh $EV/BV_gen_$S.out; want $EV/BV_gen_$S.out "K-INS $S: PASS" "BV GEN SCRATCH $S: DONE"
  else say "B4: set $S has no ESTIMATED coefficient: no generator run for $S"; fi
done
ok

begin B5 3 "OE3-P the estimation probe (record only, QUEUE I-2)"
if go; then aside $EV/OE3_P.txt $EV/OE3_P.log; caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$BO3/tools'); oe3_probe" > $EV/OE3_P.log 2>&1; fi
show $EV/OE3_P.txt "^S[123] |E1 CLAUSE|P2 IDENTIFIED|P2 VERDICT|C4|OE3 PROBE"
fresh $EV/OE3_P.txt; want $EV/OE3_P.txt "OE3 PROBE: DONE" "PROBE OE3-P: DONE"; ok

begin B6 5 "BV-R3 bv_pv (PROBE BV-P2): companions, literals, K-PV, K-RKBB, the spectral wall"
if go; then
  aside $EV/BV_companion.txt $EV/BV_pv.log $EV/BV_literals_*.json(N) $EV/BV_predict_A.txt $EV/BV_predict_B.txt    # build nit: no stale literal JSON
  caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$BB/probes'); bv_pv" > $EV/BV_pv.log 2>&1
fi
show $EV/BV_companion.txt "^K-PV|^K-RKBB|^SPECTRAL WALL|COMPANION CONTROL|PLANTED SCALE|CONTROLS at|FILTER MISS|FOR THE PRINCIPAL|PROBE BV-P2"
fresh $EV/BV_companion.txt; want $EV/BV_companion.txt "PROBE BV-P2: DONE" "K-PV: PASS"
[ -s $EV/BV_literals_PLANT_A1.json ] || halt "B6: no BV_literals_PLANT_A1.json (R5 needs it)"
for S in A B; do
  if [ -s $EV/BV_literals_$S.json ]; then
    go && python3 $BB/tools/bv_signs.py predict $EV/BV_literals_$S.json > $EV/BV_predict_$S.txt 2>&1
    python3 -c "import json,sys; J=json.load(open('$EV/BV_literals_$S.json')); g=J.get('pv_i',{}).get('AU_BS_G_GAP'); sys.exit(0 if g is not None and g < 0 else 1)" 2>/dev/null \
      && say "B6 NOTE: set $S flips AU_PV_I's AU_BS_G_GAP loading negative: the pilot may abort at ROW MC5 on the '(-x)*' print form (build nit; a STOP with a named message, not a misread)"
  fi
done
ok

begin B7 6 "OE1-P1 the estimation probe, OE1_WINDOW=report (provisional decision 2026-12-03)"
if go; then
  aside $EV/OE1_probe.txt $EV/OE1_P1.log
  ( cd $REPO/auspac/blocks && env OE1_WINDOW=report caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B1'); oe1_probe" > $EV/OE1_P1.log 2>&1 )
fi
show $EV/OE1_probe.txt "SELF-CHECK|IDENTITY: STEP INSIDE|^K(1|2|3|9|10):|^OE1 VERDICT|PLACEBO|PLANTED"
fresh $EV/OE1_probe.txt
wantE $EV/OE1_probe.txt '^OE1 PROBE: DONE form=' "model-sha1: $RECX" '; OE1_WINDOW=report$'
say "B7 token: $(grep -h '^OE1 PROBE: DONE' $EV/OE1_probe.txt | tail -1 | cut -c1-220)"
ok

begin B8 4 "OE2-P1 the trade probe in the workspace, then oe2_theta.py and oe2_devset.py"
if go; then
  grep -q '^OE1 PROBE: DONE' $EV/OE1_probe.txt || halt "B8: OE1-P1 has no token (OE2-P1 reads its form, pair and date)"
  aside $EV/OE2_P1_estimates.txt $EV/OE2_P1.log $EV/OE2_theta.txt $EV/OE2_devset.txt $EV/OE2_devset.env $EV/OE2_devset.log
  rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
  rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
  cmp -s $REPO/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || halt "B8: the workspace joint is not the live joint after the sync"
  ( cd $WS/auspac/blocks && env AUSPAC_ROOT=$WS caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B2/probes'); oe2_trade_probe" > $EV/OE2_P1.log 2>&1 )
fi
fresh $EV/OE2_P1_estimates.txt
[ "$(tail -1 $EV/OE2_P1_estimates.txt 2>/dev/null)" = "OE2 PROBE: DONE" ] || halt "B8: the last line of OE2_P1_estimates.txt is not 'OE2 PROBE: DONE' (read OE2_P1.log)"
wantE $EV/OE2_P1_estimates.txt "^# model_facts --check \\(status 0\\): .*model_facts: FRESH.* +mod_sha1=$RECX"   # RUN-1: model_facts colours FRESH (ANSI codes)
[ $EV/OE2_P1_estimates.txt -nt $EV/OE1_probe.txt ] || halt "B8: OE1_probe.txt is newer than OE2-P1's estimates (OE2-P1 is void, interaction I-6)"
if go; then
  python3 $B2/tools/oe2_theta.py --estimates $EV/OE2_P1_estimates.txt > $EV/OE2_theta.txt 2>&1
  python3 $B2/tools/oe2_devset.py > $EV/OE2_devset.log 2>&1
fi
want $EV/OE2_theta.txt "OE2 THETA: DONE"; wantE $EV/OE2_devset.txt '^OE2 DEVSET: DONE'; [ -s $EV/OE2_devset.env ] || halt "B8: no OE2_devset.env"
show $EV/OE2_P1_estimates.txt "^SELFCHECK"
show $EV/OE2_devset.txt "CANDIDATE|ADOPTION|date assert|^theta|^W1|kept OUT|D2MODE"
ok

# =================================================================================================== stage C
begin C2 8 "OE3-N the null for OE3-A, IO, C and S"
if go; then
  [ -s $WS/devcache/record_${RECX}_R200_M100_R0MCE_all.csv ] || say "C2 NOTE: the record cache is gone: oe3_dev.sh N runs its 16-minute warm-up first"
  aside $EV/OE3_N.out $EV/oe3_dev_N.log
  caffeinate -ims zsh $BO3/tools/oe3_dev.sh N > $EV/oe3_dev_N.log 2>&1
fi
fresh $EV/oe3_dev_N.log; want $EV/oe3_dev_N.log "N DONE:" "OE3 DEV: DONE (N)"; show $EV/OE3_N.out "DEV PANEL DIFF:"; ok

# =================================================================================================== stage D
begin D1 2.5 "BV-R5 the planted control (R0 ten-year rate), the gate before R6"
SCR=$WS/auspac/probes/class_table_r0_screen.txt
if go; then
  aside $EV/BV_plant.out $EV/BV_plant_ct_r0.txt $EV/BV_plant_i10y.txt
  DEV_PATCH=$BB/patches/bv_planted_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_plant > $EV/BV_plant.out 2>&1
  want $EV/BV_plant.out "DEV BV_plant: DONE"; nofail $EV/BV_plant.out "did not finish|DEV BV_plant: STOP"
  # run_dev.sh phase 1 never deletes the screen: only a screen rewritten after this step's start is this run's
  [ -f $SCR ] && [ $SCR -nt $MK ] || halt "D1: $SCR was not rewritten by this run (a stale R0 screen must not be read)"
  cp $SCR $EV/BV_plant_ct_r0.txt
  python3 $BB/tools/bv_signs.py i10y $EV/BV_plant_ct_r0.txt $EV/BV_literals_PLANT_A1.json auspac/probes/class_table_report.txt > $EV/BV_plant_i10y.txt 2>&1
fi
show $EV/BV_plant.out "BV PLANT PREDICTION"; show $EV/BV_plant_i10y.txt "PLANT I10Y"
fresh $EV/BV_plant.out $EV/BV_plant_i10y.txt; want $EV/BV_plant.out "DEV BV_plant: DONE"; wantE $EV/BV_plant_i10y.txt '^PLANT I10Y: (PASS|FAIL)'
grep -q '^PLANT I10Y: PASS' $EV/BV_plant_i10y.txt || say "D1: PLANT I10Y FAIL -- the literal channel does not behave as derived: row BV stops before R6 (a verdict on a complete measurement)"
ok

WHYA=$(setwhy A)
begin D2 4 "BV-R6 set A's laws and literals on the old minted h (Tier D MCE)"
if [ -n "$WHYA" ]; then skip "$WHYA"
else
  if go; then
    aside $EV/BV_A_lit.out $EV/BV_A_lit_paths.txt    # build nit: dev_panel appends to DEV_PATHS
    DEV_MCE=1 BV_SET=A DEV_PATHS=$EV/BV_A_lit_paths.txt DEV_PATCH=$BB/patches/bv_lit_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_A_lit > $EV/BV_A_lit.out 2>&1
  fi
  show $EV/BV_A_lit.out "BV LIT PATCH|PREDICTED|edited joint|record dev panel|DEV PANEL DIFF|DEV BV_A_lit"
  fresh $EV/BV_A_lit.out; want $EV/BV_A_lit.out "DEV BV_A_lit: DONE" "record dev panel CACHED"; nofail $EV/BV_A_lit.out "did not finish|DEV BV_A_lit: STOP"
  ok
fi

begin D3 45 "BV-R7 set A in the workspace: apply, PILOT (cap slot 1), Check RC, K-ZERO/K-GN/K-LIT, panel, walls, eighteen R0 arms at Q200 and Q400"
if [ -n "$WHYA" ]; then skip "$WHYA"
else
  if go; then
    typeset -a AS; AS=(); for f in $EV/BV_A_*(N); do case ${f:t} in BV_A_lit*) ;; *) AS+=($f) ;; esac; done; aside $AS
    caffeinate -ims zsh $BB/tools/bv_ws.sh A ws > $EV/BV_A_ws.out 2>&1
  fi
  show $EV/BV_A_ws.out "STOP|K-(ZERO|GN|LIT)|WALL|W3E|TRACED|CHECK B|W3 |W4 |W6 |W8 |against RDRL1"
  fresh $EV/BV_A_ws.out; want $EV/BV_A_ws.out "BV WS A ws: DONE"
  if grep -qE '^[[:space:]]*WALL W1[[:space:]]*:[[:space:]]*true' $EV/BV_A_pf_gates.txt; then say "K-LAUNCH A: PASS (WALL W1 true)"
  else say "K-LAUNCH A: FAIL (WALL W1 is not true: a kill clause of BV_SPEC section 7; set A is not adopted)"; fi
  ok
fi

begin D4 20 "BV-R7b the class table in three regimes on R7's workspace (straight after D3)"
if [ -n "$WHYA" ]; then skip "$WHYA"
else
  if go; then
    [ "$(git hash-object $WS/auspac/model/consumption_joint.mod)" = "$(cat $EV/BV_A_ws_joint.sha 2>/dev/null)" ] || halt "D4: the workspace joint is not the one R7 piloted (something re-synced it): re-run from D3"
    aside $EV/BV_A_hy.out $EV/BV_A_classtab.log $EV/BV_A_class_table.txt $EV/BV_A_scoreboard.txt $EV/BV_A_signs.txt $EV/BV_A_diff3.txt
    caffeinate -ims zsh $BB/tools/bv_ws.sh A hy > $EV/BV_A_hy.out 2>&1
  fi
  show $EV/BV_A_hy.out "STOP|K-HY|D1:|SIGN LEGS|CLASS DIFF3"
  fresh $EV/BV_A_hy.out; want $EV/BV_A_hy.out "BV WS A hy: DONE"
  # build nits: a crash mid-table leaves a fresh partial report, and 'CLASS DIFF3: NOT MEASURED' also starts with 'CLASS DIFF3:'
  wantE $EV/BV_A_class_table.txt '^CLASS TABLE PROBE \('; wantE $EV/BV_A_diff3.txt '^CLASS DIFF3: [0-9]'
  ok
fi

# =================================================================================================== the base decision's inputs (a read, not a step)
say "-- the base decision for row BV3 (QUEUE.md stage D): the mechanical conditions, set by set"
BASEA=0; bvbase A && BASEA=1
if grep -q '"status": "ESTIMATED"' $EV/bv_est_B.json 2>/dev/null; then
  WHYB=$(setwhy B); say "set B for session 2 (R8): ${WHYB:-the files admit set B (K-INS, K-PV, K-RKBB PASS|REDERIVE, the spectral wall, PLANT I10Y)}"
fi
if [ $BASEA = 1 ]; then say "NEXT: read D3/D4 line by line; if set A stands, run session_3.sh bv2 A straight away (nothing may re-sync ~/AUSPAC_devws first)"
else say "NEXT: if set A failed a clause other than K-PV or K-INS and set B is admitted, session_2.sh (R8); else session_3.sh record"; fi
finish
