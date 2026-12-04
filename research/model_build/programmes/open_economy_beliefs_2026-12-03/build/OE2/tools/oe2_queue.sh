#!/bin/zsh
# oe2_queue.sh -- PROGRAMME OB, ROW OE2 (register 1.-1238; specs/OE2_SPEC.md section 9): the row's runs IN ORDER, ONE MATLAB at a time, for the main session.
#   C0  checkcode on the two probes                         (token CHECKCODE DONE bad=0)
#   P1  oe2_trade_probe.m in the workspace's auspac/blocks   (token OE2 PROBE: DONE; needs OE1-P1's evidence/OE1_probe.txt)   ~6 min
#       then oe2_theta.py and oe2_devset.py                  (tokens OE2 THETA: DONE, OE2 DEVSET: DONE)
#   P2  oe2_comp_read.m in the workspace's auspac/model      (token OE2 COMP: DONE)                                           ~3 min
#   D0  the null, R0 + MCE, the 18 LR arms                   (token DEV OE2D0: DONE, and "(0 line(s) changed)")              ~8 min
#   D1  the planted control (au_xnr_gamma doubled), R0 panel only, no LR (token DEV OE2D1: DONE; read: eps_s exports -2.2..-1.6) ~3 min
#   D2  ONLY if P1 leaves OE2.X or OE2.M: the set (or, CONDITIONAL on OE1, D2A the OE1 pair and D2B the pair plus the set)     ~8-16 min
#   FQ  row FQ's rule at the live theta of the D3 set (D2's set, less OE2.M when M is for the principal): two weights + the control  ~5 min
#   D3  UNCONDITIONAL: that theta and its FQ weight on top of the D3 set                                                       ~8 min
#   Q4  clause 4's Q400 read, R0 only (MINI_T=400): the null, D3, and D2 when it ran (DEV_CERTS=eps_s for the panel)            ~8-12 min
#   W1  the workspace pilot (tools/oe2_w1.sh) -- run HERE only when the W1 set holds OE2.P and no OE2.X / OE2.M (OE2.P has no Tier D
#       read), or when OE2_W1=1 is set by the main session after reading D2/D3/Q4; otherwise the command is printed      ~25-35 min
# Tier D calls copy dev() and $ARMS from research/model_build/programmes/rdp_review_rows_2026-12-02/tools/rv_queue1.sh:16-18; the FQ block is that file's :23-42
# with TH read from oe2_devset.py (never typed); the W1 read is rv_post.sh part P2's pattern (tools/oe2_w1.sh).
# READS ONLY: nothing in the live tree is written; outputs go to <programme>/evidence/OE2_*. Every step is judged by its TOKEN, never by an exit code.
# Run:  caffeinate -ims zsh <this file> > <programme>/evidence/OE2_queue.out 2>&1      (power checked: AC required)
# SWITCHES (runs/QUEUE.md section 4, Q-b; fix round 2026-12-03):
#   OE2_REUSE_P1=1      P1 is NOT re-run when evidence/OE2_P1_estimates.txt ends with 'OE2 PROBE: DONE' and is newer than evidence/OE1_probe.txt (an
#                       OE1-P1 re-run after OE2-P1 voids OE2-P1, interaction I-6: STOP). C0 then checks oe2_comp_read.m only. oe2_theta.py and
#                       oe2_devset.py ALWAYS re-run (seconds, deterministic, and they re-read OE1's file).
#   OE2_NULL_FROM_OE1=1 D0 and Q4N are TAKEN from OE1-T0 / OE1-T2null (the same runs: DEV_MCE=1, the same 18 arms, no edit, the same record), each
#                       asserted: DONE token, the record hash in the run's START line and in the LR report's stamp, T=200 / T=400, the 18 arms,
#                       "(0 line(s) changed)", and for D0 the R0+MCE all-shock record panel. Saves D0 (8 min) and Q4N (4 min).
# STALE ARTEFACTS (build finding 3): every step deletes its own outputs before it runs, so a crashed step can never read as the last run's pass.
# INCOMPLETE TIER D RUNS (fix round 2, build STOPs 1 and 2): run_dev.sh prints DONE even after a variant's panel failed, so dev() judges completion
# itself (no 'did not finish' / STOP, a DEV PANEL DIFF line, the variant CSV, and an LR report this run wrote that passes lrcheck against THE RUN'S
# OWN edited joint, its horizon, the 18 arms and a SUMMARY line). An incomplete null (D0, Q4N), planted control (D1) or unconditional D3 STOPS the
# queue; an incomplete candidate read (D2, D2A, D2B, Q4D3, Q4D2) is recorded, W1 is then not run, and the last line is
# 'OE2 QUEUE: INCOMPLETE -- n incomplete read(s): ...', never DONE. Tokens: 'OE2 QUEUE: DONE' | 'OE2 QUEUE: INCOMPLETE -- ...' | 'OE2 QUEUE STOP: ...'.
# PROVISIONAL DECISION (main session 2026-12-03, OE1 S2d): OE1-P1 runs with OE1_WINDOW=report; oe2_devset.py then reads OE1's verdict / k10 / window
# line and, when OE1's form (c) is FOR THE PRINCIPAL, keeps a CONDITIONAL_OE1 OE2.M out of D3, FQ and the provisional W1 set (W1_ARGS_M is printed).
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; P=$LIVE/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$P/build/OE2; EV=$P/evidence; WS=$HOME/AUSPAC_devws
PROBES=$B/probes; TOOLS=$B/tools; LRDIFF=$LIVE/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py
mkdir -p $EV
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" | tee -a $EV/OE2_queue.log; }
stop() { say "OE2 QUEUE STOP: $*"; exit 1; }
cd $LIVE; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && stop "a MATLAB is running (one MATLAB at a time)"
pgrep -f 'run_dev[.]sh' > /dev/null && stop "a run_dev.sh is running (one chain per workspace)"
pmset -g batt | head -1 | grep -q "AC Power" || stop "not on AC power: $(pmset -g batt | head -1) -- plug in, lid open"
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)
say "OE2 QUEUE START | live joint $REC (the spec was written on b7e77fdc54fb) | $(pmset -g batt | tail -1 | cut -c1-60) | OE2_REUSE_P1=${OE2_REUSE_P1:-0} OE2_NULL_FROM_OE1=${OE2_NULL_FROM_OE1:-0}"
[ "$REC" = b7e77fdc54fb ] || say "NOTE: the live joint is not the spec's record; every comparison below is against THIS record's null (D0), which is what the spec asks"
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
MISS=()   # incomplete Tier D reads (fix round 2 of 2026-12-03, build STOP 1): any entry turns the last line into 'OE2 QUEUE: INCOMPLETE', never DONE
LRW=$WS/auspac/probes/lr_neutrality_report.txt
dev() {   # $1 label; the rest: env assignments. DEV_MCE=1 always (rv_queue1.sh:17); D1 and Q4 add DEV_REGIMES=R0.
  # Returns 0 only when the run is COMPLETE; otherwise it records a MISS and returns 1, and the CALLER decides: a null, the planted control and the
  # unconditional D3 stop the queue; a candidate read (D2, Q4D3, Q4D2) is recorded and the queue ends INCOMPLETE.
  # ⚠ run_dev.sh prints 'DEV <L>: DONE' EVEN WHEN A VARIANT'S PANEL FAILED (it prints 'variant 1 -- the dev panel did not finish', skips run_lr
  # with `continue`, then DONE: auspac/run_dev.sh:93,98), so DONE alone is not completion. Complete means: DONE; no 'did not finish', no
  # 'DEV <L>: STOP', no 'DEV_SET FAILED'; a 'DEV PANEL DIFF:' line; the variant CSV on disk; and (unless DEV_SKIP_LR=1) an LR report THIS run
  # wrote (newer than the start stamp: run_mini.sh deletes it first and the sync keeps the live file's older mtime) that passes lrcheck against
  # THIS RUN'S OWN joint (the last 'edited joint <hash>' line: lr_probe.m:77 stamps the workspace joint, which for a DEV_SET run is the edited
  # one, build STOP 2), its horizon (MINI_T, default 200), the 18 arms and a SUMMARY line (a probe that crashed part-way leaves a header only).
  local L=$1; shift
  local MK=$EV/.${L}.start T=200 SKIP=0 a V H LRC
  local -a why
  rm -f $EV/$L.out $EV/${L}_paths.txt $EV/${L}_lr_report.txt $EV/${L}_lr_report.REJECTED.txt $EV/${L}_lr_diff.txt; touch $MK
  env "$@" DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/${L}_paths.txt caffeinate -ims zsh auspac/run_dev.sh $L > $EV/$L.out 2>&1
  for a in "$@"; do case $a in MINI_T=*) T=${a#MINI_T=} ;; DEV_SKIP_LR=1) SKIP=1 ;; esac; done
  grep -q "DEV $L: DONE" $EV/$L.out || why+=("no 'DEV $L: DONE'")
  grep -qE "did not finish|DEV $L: STOP|DEV_SET FAILED" $EV/$L.out && why+=("run_dev.sh printed a panel failure or STOP")
  grep -q "DEV PANEL DIFF:" $EV/$L.out || why+=("no 'DEV PANEL DIFF:' line")
  V=$(lastlog $L); [ -n "$V" ] && [ -s ${V%.log}_v1.csv ] || why+=("no variant panel CSV")
  H=$(grep -oE 'edited joint [0-9a-f]{12}' $EV/$L.out | tail -1 | cut -d' ' -f3)
  if [ $SKIP = 0 ]; then
    if [ -f $LRW ] && [ $LRW -nt $MK ]; then
      cp -p $LRW $EV/${L}_lr_report.txt
      LRC=$(lrcheck $EV/${L}_lr_report.txt $T "${H:-NO_EDITED_JOINT_LINE}"); say "$L: $LRC"
      if [[ "$LRC" != "LRCHECK PASS"* ]]; then
        mv $EV/${L}_lr_report.txt $EV/${L}_lr_report.REJECTED.txt   # kept for reading, never diffed
        why+=("its LR report fails LRCHECK (this run's joint ${H:-?}, T=$T, the 18 arms, a SUMMARY line)")
      fi
    else
      why+=("this run wrote no LR report")
    fi
  fi
  say "$L: $(grep -E "DEV_SET |edited joint|DEV PANEL DIFF:|LR NEUTRALITY|DEV $L: (DONE|STOP)|did not finish|FAILED" $EV/$L.out | cut -c1-170 | tr '\n' '|')"
  if (( ${#why} )); then MISS+=("$L (${(j:, :)why})"); say "$L INCOMPLETE: ${(j:; :)why} (read $EV/$L.out)"; return 1; fi
  return 0
}
nullcheck() {   # a null this queue ran: its LAST 'edited joint' line (the variant's) must carry the record's hash, and no DEV_SET line
  local h=$(grep -oE 'edited joint [0-9a-f]{12}' $EV/$1.out | tail -1 | cut -d' ' -f3)
  [ "$h" = "$REC" ] && grep -q "(0 line(s) changed)" $EV/$1.out || stop "$1 is not a null: its joint $h is not the record $REC"
  grep -q "^DEV_SET " $EV/$1.out && stop "$1 carries a DEV_SET line: not a null"
  return 0
}
lastlog() { grep -h "DEV $1: DONE" $EV/$1.out 2>/dev/null | sed -E 's/.*; log (.*)$/\1/' | tail -1; }
lrcheck() {   # $1 an LR report, $2 its horizon T, $3 the joint hash its stamp must carry (default the RECORD: the nulls, and Q-b's borrowed nulls,
              # must be THIS row's null; a candidate passes its own edited joint's hash, build STOP 2), plus the 18 arms and a SUMMARY line
  python3 - "$1" "$2" "${3:-$REC}" "$ARMS" <<'PY'
import re, sys
f, T, rec, arms = sys.argv[1:5]
try:
    t = open(f).read().splitlines()
except OSError:
    print(f'LRCHECK FAIL: {f} is absent'); sys.exit(0)
st = t[1] if len(t) > 1 else ''
got = set(re.findall(r'(?m)^\s*LRARMDEF \| (\S+)', '\n'.join(t))); want = set(arms.split(','))
ok = f'consumption_joint.mod {rec}' in st and f'T={T},' in st and got == want and any(l.startswith('SUMMARY') for l in t)
print(f'LRCHECK {"PASS" if ok else "FAIL"}: {f.rsplit("/", 1)[-1]} | {st[:90]} | arms {len(got)} {"= the 18" if got == want else "DIFFER: " + ",".join(sorted(got ^ want))}')
PY
}
devset() {   # oe2_devset.py with its outputs deleted first: an uncaught exception can never leave the last run's .txt / .env to be read (finding 3)
  rm -f $EV/OE2_devset.txt $EV/OE2_devset.env
  python3 $TOOLS/oe2_devset.py "$@" > $EV/OE2_devset.log 2>&1
  [ -s $EV/OE2_devset.env ] && grep -q "^OE2 DEVSET: DONE" $EV/OE2_devset.txt 2>/dev/null || stop "oe2_devset.py $*: $(tail -2 $EV/OE2_devset.log | tr '\n' ' ' | cut -c1-240)"
}

# ---------------------------------------------------------------- P1 reuse decision (Q-b, OE2_REUSE_P1)
REUSE=0
if [ "${OE2_REUSE_P1:-0}" = 1 ]; then
  [ "$(tail -1 $EV/OE2_P1_estimates.txt 2>/dev/null)" = "OE2 PROBE: DONE" ] || stop "OE2_REUSE_P1=1 but $EV/OE2_P1_estimates.txt does not end with 'OE2 PROBE: DONE'"
  [ $EV/OE2_P1_estimates.txt -nt $EV/OE1_probe.txt ] || stop "OE2_REUSE_P1=1 but OE1_probe.txt is NEWER than OE2-P1's estimates: OE1-P1 was re-run, OE2-P1 is void (interaction I-6); re-run without the switch"
  REUSE=1; say "P1 REUSED: $EV/OE2_P1_estimates.txt ($(stat -f '%Sm' $EV/OE2_P1_estimates.txt)), newer than OE1_probe.txt"
fi
p1record() {   # RUN-1: the FRESH match allows ANSI colour codes (as session_1.sh B8). The estimates must be computed on THIS record with a FRESH model object: the probe's '# model_facts --check (status 0): model_facts: FRESH
               # mod_sha1=<git blob hash>' line (oe2_trade_probe.m:41,49; model_facts' mod_sha1 is the git blob hash, as REC). Build nit (b), fix round 2.
  grep -qE "^# model_facts --check \(status 0\): .*model_facts: FRESH.* +mod_sha1=$REC" $EV/OE2_P1_estimates.txt \
    || stop "$1: $EV/OE2_P1_estimates.txt was not computed on the record $REC with a FRESH model object ($(grep -m1 '^# model_facts --check' $EV/OE2_P1_estimates.txt | cut -c1-120)); re-run P1${2:+ $2}"
}
[ $REUSE = 1 ] && p1record "OE2_REUSE_P1=1" "without the switch"
# the provisional decision (OE1 S2d) is that OE1-P1 ran with OE1_WINDOW=report; under OE1_WINDOW=stop a probe that printed DONE has no in-window date,
# so its results are the same, but the run is not the decided one: a NOTE (oe1_probe.m:170 writes '...; OE1_WINDOW=<mode>')
grep -q "; OE1_WINDOW=report\$" $EV/OE1_probe.txt 2>/dev/null || say "NOTE: $EV/OE1_probe.txt does not record OE1_WINDOW=report (the provisional decision of 2026-12-03, OE1 S2d)"

# ---------------------------------------------------------------- C0 checkcode on the new .m files
CCF="'$PROBES/oe2_comp_read.m'"; [ $REUSE = 1 ] || CCF="'$PROBES/oe2_trade_probe.m',$CCF"
rm -f $EV/OE2_checkcode.log
caffeinate -ims $AUSPAC_MATLAB -batch "fs={$CCF}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/OE2_checkcode.log 2>&1
grep -h "CC ERROR" $EV/OE2_checkcode.log | head -5
grep -q "CHECKCODE DONE bad=0" $EV/OE2_checkcode.log || stop "checkcode (read $EV/OE2_checkcode.log)"
say "C0 checkcode: no parse error in $CCF"

# ---------------------------------------------------------------- the workspace, synced from the live tree (rv_post.sh P2's lines)
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cmp -s $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || stop "the workspace joint is not the live joint after the sync"

# ---------------------------------------------------------------- P1 the estimation probe (after OE1-P1)
grep -q "^OE1 PROBE: DONE" $EV/OE1_probe.txt 2>/dev/null || stop "OE1-P1 has not finished: $EV/OE1_probe.txt has no 'OE1 PROBE: DONE' line (OE2-P1 reads OE1's form, pair and break date)"
if [ $REUSE = 0 ]; then
  rm -f $EV/OE2_P1_estimates.txt; touch $EV/.OE2_P1.start
  ( cd $WS/auspac/blocks && env AUSPAC_ROOT=$WS caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$PROBES'); oe2_trade_probe" > $EV/OE2_P1.log 2>&1 )
  [ $EV/OE2_P1_estimates.txt -nt $EV/.OE2_P1.start ] && [ "$(tail -1 $EV/OE2_P1_estimates.txt)" = "OE2 PROBE: DONE" ] || stop "P1 did not finish (read $EV/OE2_P1.log)"
  p1record "P1" ""
fi
say "P1: $(grep -h '^SELFCHECK' $EV/OE2_P1_estimates.txt | tr '\n' '|')"
rm -f $EV/OE2_theta.txt
python3 $TOOLS/oe2_theta.py --estimates $EV/OE2_P1_estimates.txt > $EV/OE2_theta.txt 2>&1
grep -q "^OE2 THETA: DONE" $EV/OE2_theta.txt || stop "oe2_theta.py (read $EV/OE2_theta.txt)"
grep -h "^THETA\|VOID" $EV/OE2_theta.txt | cut -c1-150
devset
grep -hE "CANDIDATE|ADOPTION|date assert|^D1|^D2|^theta|^W1|kept OUT" $EV/OE2_devset.txt | cut -c1-220
source $EV/OE2_devset.env

# ---------------------------------------------------------------- P2 the composition read on the record
rm -f $EV/OE2_P2_comp.txt
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS OE2_IMPULSES=$LIVE/auspac/probes/class_table_report.txt OE2_COMP_OUT=$EV/OE2_P2_comp.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$PROBES'); oe2_comp_read" > $EV/OE2_P2.log 2>&1 )
[ "$(tail -1 $EV/OE2_P2_comp.txt 2>/dev/null)" = "OE2 COMP: DONE" ] || stop "P2 did not finish (read $EV/OE2_P2.log)"
say "P2: $(grep -h 'launch volume shares\|largest |achieved' $EV/OE2_P2_comp.txt | cut -c1-160 | tr '\n' '|')"

# ---------------------------------------------------------------- D0 the null (caches the record's R0 + MCE panel), or OE1-T0 (Q-b)
RC0=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv
if [ "${OE2_NULL_FROM_OE1:-0}" = 1 ]; then
  rm -f $EV/OE2D0_lr_report.txt $EV/OE2D0_lr_diff.txt
  grep -q "DEV OE1_T0: DONE" $EV/OE1_T0.out 2>/dev/null || stop "OE2_NULL_FROM_OE1=1 but $EV/OE1_T0.out has no 'DEV OE1_T0: DONE'"
  grep -q "^DEV OE1_T0 START .*| record $REC " $EV/OE1_T0.out || stop "OE1-T0 was not run on the record $REC (its START line)"
  grep -q "(0 line(s) changed)" $EV/OE1_T0.out || stop "OE1-T0 is not a null: no '(0 line(s) changed)'"
  grep -q "^DEV_SET " $EV/OE1_T0.out && stop "OE1-T0 carries a DEV_SET line: not a null"
  grep -qE "record dev panel (CACHED: record_${REC}_R200_M100_R0MCE_all\.csv|computed and cached \(R0,MCE, R0 T=200, MCE T=100\))" $EV/OE1_T0.out || stop "OE1-T0 did not run against the R0+MCE all-shock record panel"
  [ -s $EV/OE1_T0_panel.csv ] || stop "no $EV/OE1_T0_panel.csv (OE1's dev() copies the variant panel there)"
  [ -s $RC0 ] || stop "no cached record panel $RC0"
  LRC=$(lrcheck $EV/OE1_T0_lr_report.txt 200); say "D0 FROM OE1-T0: $LRC"
  [[ "$LRC" == "LRCHECK PASS"* ]] || stop "OE1-T0's LR report is not this row's null"
  cp -p $EV/OE1_T0_lr_report.txt $EV/OE2D0_lr_report.txt; V0=$EV/OE1_T0_panel.csv
else
  dev OE2D0 || stop "the null D0 is INCOMPLETE (${MISS[-1]}): nothing can be scored against it"
  nullcheck OE2D0
  V0=$(lastlog OE2D0); V0=${V0%.log}_v1.csv
fi

# ---------------------------------------------------------------- D1 the planted control (the same dev_panel instrument, R0 only, no LR)
dev OE2D1 DEV_REGIMES=R0 DEV_SKIP_LR=1 DEV_SET=$D1 || stop "the planted control D1 is INCOMPLETE (${MISS[-1]}): the instrument cannot be read"
grep -q "DEV_SET au_xnr_gamma:" $EV/OE2D1.out || stop "D1 printed no DEV_SET line for au_xnr_gamma"
V1=$(lastlog OE2D1); V1=${V1%.log}_v1.csv
rm -f $EV/OE2_D1_control.txt
python3 - "$V1" "$V0" "$RC0" > $EV/OE2_D1_control.txt 2>&1 <<'PY'
import csv, sys
def cell(f):
    for r in csv.DictReader(open(f)):
        if r['regime'] == 'R0' and r['cert'] == 'eps_s' and r['leg'] == 'exports_pct' and r['status'] == 'ok': return float(r['val'])
d1, d0, rec = (cell(f) for f in sys.argv[1:4])
ok1 = -2.2 <= d1 <= -1.6; ok0 = abs(d0 - rec) <= 0.005
print(f'D1 planted control: eps_s exports (R0 dev panel peak) {d1:+.4f} (pass band -2.2 .. -1.6): {"PASS" if ok1 else "FAIL"}; the null {d0:+.4f} against the record panel {rec:+.4f} (|diff| <= 0.005): {"PASS" if ok0 else "FAIL"}')
print('OE2 D1 CONTROL: ' + ('PASS' if ok1 and ok0 else 'FAIL -- the instrument is VOID (spec section 6)'))
PY
say "$(tail -2 $EV/OE2_D1_control.txt | tr '\n' '|')"
grep -q "OE2 D1 CONTROL: PASS" $EV/OE2_D1_control.txt || stop "the planted control failed: the Tier D instrument is void for this row (spec section 6)"

# ---------------------------------------------------------------- D2 (only if P1 leaves OE2.X or OE2.M)
for L in OE2D2 OE2D2A OE2D2B OE2Q4D2; do rm -f $EV/$L.out $EV/${L}_paths.txt $EV/${L}_lr_report.txt $EV/${L}_lr_diff.txt; done   # no earlier run's D2 is read
case $D2MODE in
  INDEPENDENT) dev OE2D2 DEV_SET=$D2; Q4D2=$D2 ;;
  CONDITIONAL_OE1) say "D2 CONDITIONAL on OE1's (c) form (OE2.M adoption: $M_ADOPT; OE1's date assert at its slopes: $M_DATE_ASSERT): it belongs after OE1-T1 (runs/QUEUE.md)"
                   dev OE2D2A DEV_SET=$D2A; dev OE2D2B DEV_SET=$D2B; Q4D2=$D2B ;;
  *) say "D2: not run (no OE2.X / OE2.M candidate; read $EV/OE2_devset.txt)"; Q4D2="" ;;
esac

# ---------------------------------------------------------------- FQ row FQ's rule at the theta of the D3 set (rv_queue1.sh:23-42), on the RECORD joint
cp $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod; rsync -a $LIVE/auspac/parity/ $WS/auspac/parity/; rsync -a $LIVE/auspac/probes/ $WS/auspac/probes/
rm -f $EV/OE2_FQ_w*.txt(N) $EV/OE2_FQ_w*.log(N) $EV/OE2_FQ_weight.txt
say "FQ at theta $TH (from oe2_devset.py; K7 t $THETA_T $K7)${FQSET:+ with the D3 set $FQSET}"
for W in 0.186 0; do
  ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS EXTRA_ARMS=eps_qm_trend EXTRA_SET="${FQSET:+$FQSET,}au_theta_feer=$TH,au_feer_qm=$W" EXTRA_OUT=$EV/OE2_FQ_w$W.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/OE2_FQ_w$W.log 2>&1 )
  grep -q "EXTRA ARMS PROBE: DONE" $EV/OE2_FQ_w$W.log && [ -s $EV/OE2_FQ_w$W.txt ] || stop "FQ at weight $W did not finish (read $EV/OE2_FQ_w$W.log)"
  say "mining trend +5 %, theta $TH, weight $W: $(grep -E '^  AU_NFA_GDP|^  AU_S_BAR' $EV/OE2_FQ_w$W.txt | tr -s ' ' | tr '\n' '|' | cut -c1-200)"
done
QM=$(python3 - <<PY
def q200(f):
    for l in open(f):
        if l.strip().startswith('AU_NFA_GDP'): return float(l.split()[-1])
a, b = q200('$EV/OE2_FQ_w0.186.txt'), q200('$EV/OE2_FQ_w0.txt')
print('%.4f' % (0.186 - a*(0.186 - 0.0)/(a - b)))   # linear in the weight (row FQ: exactly linear)
PY
)
[[ "$QM" =~ '^-?[0-9.]+$' ]] || stop "the FQ weight did not compute ($QM)"
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS EXTRA_ARMS=eps_qm_trend EXTRA_SET="${FQSET:+$FQSET,}au_theta_feer=$TH,au_feer_qm=$QM" EXTRA_OUT=$EV/OE2_FQ_w$QM.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/OE2_FQ_w$QM.log 2>&1 )
grep -q "EXTRA ARMS PROBE: DONE" $EV/OE2_FQ_w$QM.log && [ -s $EV/OE2_FQ_w$QM.txt ] || stop "the FQ control did not finish"
echo "$QM" > $EV/OE2_FQ_weight.txt
say "row FQ's rule at theta $TH: au_feer_qm = $QM; control: $(grep -E '^  AU_NFA_GDP' $EV/OE2_FQ_w$QM.txt | tr -s ' ' | cut -c1-200)"

# ---------------------------------------------------------------- D3 (UNCONDITIONAL; K7 gates adoption, not the read)
devset --feer-qm $QM
source $EV/OE2_devset.env
dev OE2D3 DEV_SET=$D3 || stop "the UNCONDITIONAL D3 is INCOMPLETE (${MISS[-1]}): K4 cannot be read"

# ---------------------------------------------------------------- Q4 clause 4's Q400 read, R0 only
if [ "${OE2_NULL_FROM_OE1:-0}" = 1 ]; then
  rm -f $EV/OE2Q4N_lr_report.txt
  LRC=$(lrcheck $EV/OE1_T2null_lr_report.txt 400); say "Q4N FROM OE1-T2null: $LRC"
  [[ "$LRC" == "LRCHECK PASS"* ]] || stop "OE1-T2null's LR report is not this row's Q400 null"
  cp -p $EV/OE1_T2null_lr_report.txt $EV/OE2Q4N_lr_report.txt
else
  dev OE2Q4N DEV_REGIMES=R0 DEV_CERTS=eps_s MINI_T=400 || stop "the Q400 null Q4N is INCOMPLETE (${MISS[-1]}): K4b cannot be read"
  nullcheck OE2Q4N
fi
# the candidates' Q400 reads: a failure is recorded (MISS) and the queue ends INCOMPLETE. dev() has already run LRCHECK on each report against
# THAT RUN'S OWN edited joint (build STOP 2: lr_probe.m:77 stamps the workspace joint, so a candidate's report never carries the record's hash)
dev OE2Q4D3 DEV_REGIMES=R0 DEV_CERTS=eps_s MINI_T=400 DEV_SET=$D3
[ -n "$Q4D2" ] && dev OE2Q4D2 DEV_REGIMES=R0 DEV_CERTS=eps_s MINI_T=400 DEV_SET=$Q4D2

# ---------------------------------------------------------------- the long-run rows against the null (reads; K4, K4b, K5 are WF-2's adjudication)
# the nulls and D3 MUST be there (a missing one stops; build STOP 1); a D2 / Q4D2 / Q4D3 report is absent only when dev() recorded its MISS
for F in OE2D0 OE2D3 OE2Q4N; do [ -s $EV/${F}_lr_report.txt ] || stop "$EV/${F}_lr_report.txt is absent: the Q200 / Q400 reads cannot be made"; done
for L in OE2D2 OE2D2A OE2D2B OE2D3; do
  [ -f $EV/${L}_lr_report.txt ] || { [[ "${MISS[*]}" == *"$L ("* ]] || [ ! -f $EV/$L.out ] || stop "$L ran but has no LR report and no MISS"; continue; }
  python3 $LRDIFF $EV/OE2D0_lr_report.txt $EV/${L}_lr_report.txt > $EV/${L}_lr_diff.txt 2>&1
  say "$L Q200 against the null: $(head -1 $EV/${L}_lr_diff.txt) | $(grep -h '^SUMMARY' $EV/OE2D0_lr_report.txt | cut -c1-60) -> $(grep -h '^SUMMARY' $EV/${L}_lr_report.txt | cut -c1-60)"
done
for L in OE2Q4D3 OE2Q4D2; do
  [ -f $EV/${L}_lr_report.txt ] || { [[ "${MISS[*]}" == *"$L ("* ]] || [ ! -f $EV/$L.out ] || stop "$L ran but has no LR report and no MISS"; continue; }
  python3 $LRDIFF $EV/OE2Q4N_lr_report.txt $EV/${L}_lr_report.txt > $EV/${L}_lr_diff.txt 2>&1
  say "$L Q400 against the Q400 null: $(head -1 $EV/${L}_lr_diff.txt)"
done

# ---------------------------------------------------------------- W1
if [ -n "${W1_ARGS:-}" ]; then
  if (( ${#MISS} )); then
    say "W1 NOT RUN: ${#MISS} Tier D read(s) are INCOMPLETE (below); the queue ends INCOMPLETE. When they are repaired:"
    say "    caffeinate -ims zsh $TOOLS/oe2_w1.sh OE2W1 '$W1_ARGS' '${W1_FQSET:-}' '$W1_THETA'"
  elif [ "${OE2_W1:-0}" = 1 ] || { [ "$W1_HAS_P" = 1 ] && [ "$D2MODE" = NONE ]; }; then
    say "W1: $W1_ARGS (theta $W1_THETA, K7 $W1_K7)"
    caffeinate -ims zsh $TOOLS/oe2_w1.sh OE2W1 "$W1_ARGS" "${W1_FQSET:-}" "$W1_THETA"
    grep -q "OE2 W1 OE2W1: DONE" $EV/OE2W1_w1.log 2>/dev/null || stop "W1 did not finish (read $EV/OE2W1_w1.log)"
  else
    say "W1 NOT RUN by the queue: the main session runs it only for a set that passed D2/D3/Q4 (or that holds OE2.P):"
    say "    OE2_W1=1 OE2_REUSE_P1=1 OE2_NULL_FROM_OE1=1 caffeinate -ims zsh $TOOLS/oe2_queue.sh > $EV/OE2_queue.out 2>&1   (the whole queue again, W1 at its end)"
    say "    or directly: caffeinate -ims zsh $TOOLS/oe2_w1.sh OE2W1 '$W1_ARGS' '${W1_FQSET:-}' '$W1_THETA'"
    [ -n "${W1_ARGS_NOP:-}" ] && say "    the attribution repeat without OE2.P: caffeinate -ims zsh $TOOLS/oe2_w1.sh OE2W1NP '$W1_ARGS_NOP' '${W1_FQSET_NOP:-}' '$W1_THETA_NOP'"
  fi
else
  say "W1: no provisional candidate set (read $EV/OE2_devset.txt)"
fi
[ -n "${W1_ARGS_M:-}" ] && say "W1 WITH OE2.M, FOR THE PRINCIPAL (never run here; OE2.M adoption $M_ADOPT, OE1 date assert $M_DATE_ASSERT): caffeinate -ims zsh $TOOLS/oe2_w1.sh OE2W1M '$W1_ARGS_M' '${W1_FQSET_M:-}' '$W1_THETA_M'"
rm -f $EV/.OE2*.start(N)
# never DONE after an incomplete read (build STOP 1)
if (( ${#MISS} )); then say "OE2 QUEUE: INCOMPLETE -- ${#MISS} incomplete read(s): ${(j:; :)MISS}"; exit 1; fi
say "OE2 QUEUE: DONE"
