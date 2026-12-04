#!/bin/zsh
# oe3_dev.sh -- programme OB, row OE3 (register 1.-1238; specs/OE3_SPEC.md sections 6, 9 and 10): the Tier D reads and the R0 spread probe.
#   zsh oe3_dev.sh [STEP ...]      STEP in N A IO C S X (default: N A IO C S X, in that order; each step checks what it needs)
#   N   the NULL patch (OE3_K=1): control C1, the reference for every other run, the paths for item 3        (~12 min)
#   A   D-A (OE3_K=0): a new commodity-trend change reaches only the immediate part; item 3's counterfactual, C3 (~12 min)
#   IO  the integral-only variant (OE3_K=0, DEV_SET au_em_a=1.0): K1, K2, K3                                 (~12 min)
#   C   D-C, the control (OE3_K=1, DEV_SET au_em_a=1.0): what the integral alone adds; C5 against IO           (~12 min)
#   S   OE3-S: tools/oe3_spread_probe.m in R0 on the N, IO and C joints (C2 measured; the spread paths)       (~6 min)
#   X   the comparisons (no MATLAB): each run against N (panel and long run), C5 (IO against C), the rule decomposition on N's paths
# Every Tier D call: DEV_MCE=1, the eighteen long-run arms, DEV_PATHS ABSOLUTE (run_dev.sh's PANEL runs dev_panel with CWD $WS/auspac/model, so a
# relative path would resolve inside the workspace; dev_panel APPENDS, so the file is removed first). NOTHING in the live tree is written: the
# workspace is ~/AUSPAC_devws (run_dev.sh's own), the evidence goes to <programme>/evidence. Tokens, never exit codes. One MATLAB at a time.
# Refuses to overwrite an existing OE3_<id>.out unless OE3_FORCE=1. Refuses to run on battery unless OE3_ALLOW_BATTERY=1.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; PRG=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$PRG/build/OE3; EV=$PRG/evidence
WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; PATCH=$B/patches/oe3_pcdv_switch.py
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
mkdir -p $EV
nomatlab() { pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "OE3 DEV: STOP -- a MATLAB is running ($1)"; exit 1; }; return 0; }
nomatlab start
BATT=$(pmset -g batt | tail -1); say "power: $BATT"
if echo "$BATT" | grep -q discharging && [ "${OE3_ALLOW_BATTERY:-0}" != 1 ]; then say "OE3 DEV: STOP -- on battery (set OE3_ALLOW_BATTERY=1 to override)"; exit 1; fi
PYTHONPYCACHEPREFIX=$B/tmp/pycache python3 -m py_compile $PATCH $B/tools/oe3_lr_diff.py $B/tools/oe3_rule_decomp.py || { say "OE3 DEV: STOP -- a Python tool does not compile"; exit 1; }   # the byte code goes to tmp/, never beside the sources
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
REC=$(git hash-object auspac/model/consumption_joint.mod); REC12=${REC:0:12}
RCSV=$WS/devcache/record_${REC12}_R200_M100_R0MCE_all.csv
say "OE3 DEV start | record joint $REC12 | workspace $WS | steps: ${*:-N A IO C S X (the default)}"
# the four runs: id -> OE3_K, DEV_SET, the 'edited joint' line count run_dev.sh must print
typeset -A KK SETS NL
KK=(N 1 A 0 IO 0 C 1); SETS=(N '' A '' IO 'au_em_a=1.0' C 'au_em_a=1.0'); NL=(N 3 A 3 IO 4 C 4)

warmup() {   # spec section 9: the record panel computed WITHOUT DEV_PATHS, so no record path lands in run N's paths file
  [ -s $RCSV ] && { say "record dev panel cached: $(basename $RCSV)"; return 0; }
  say "record dev panel ABSENT ($RCSV): warm-up (DEV_MCE=1 DEV_SKIP_LR=1, no patch, DEV_PATHS unset; about 16 min: run_dev.sh computes the record panel and a null variant panel)"
  env -u DEV_PATHS -u DEV_PATCH -u DEV_SET DEV_MCE=1 DEV_SKIP_LR=1 caffeinate -ims zsh auspac/run_dev.sh OE3WARM > $EV/OE3_warmup.out 2>&1
  grep -q "DEV OE3WARM: DONE" $EV/OE3_warmup.out || { say "OE3 DEV: STOP -- the warm-up did not finish (read $EV/OE3_warmup.out)"; exit 1; }
  grep -q "edited joint $REC12 (0 line(s) changed)" $EV/OE3_warmup.out || { say "OE3 DEV: STOP -- the record panel's joint is not the record (0 lines)"; exit 1; }
  [ -s $RCSV ] || { say "OE3 DEV: STOP -- the warm-up left no cache file $RCSV"; exit 1; }
  say "warm-up done: $(grep -E 'record dev panel computed' $EV/OE3_warmup.out | cut -c1-120)"
}

run1() {   # $1 = N | A | IO | C
  local id=$1 k=${KK[$1]} set=${SETS[$1]} nl=${NL[$1]} out=$EV/OE3_$1.out pth=$EV/OE3_$1_paths.txt
  nomatlab "before $id"
  [ -e $out ] && [ "${OE3_FORCE:-0}" != 1 ] && { say "OE3 DEV: STOP -- $out exists (OE3_FORCE=1 to overwrite)"; exit 1; }
  [ "$id" != N ] && [ ! -s $EV/OE3_N_lr_report.txt ] && { say "OE3 DEV: STOP -- run N first (no $EV/OE3_N_lr_report.txt)"; exit 1; }
  warmup
  rm -f $pth $EV/OE3_${id}_{lr_report.txt,panel.csv,panel.log,joint.txt}   # no earlier copy can pass this run's checks (nit a, fixer pass 2)
  say "$id: OE3_K=$k DEV_SET='${set}' (expected $nl edited line(s))"
  env OE3_K=$k DEV_SET="$set" DEV_PATCH=$PATCH DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$pth caffeinate -ims zsh auspac/run_dev.sh OE3$id > $out 2>&1
  grep -q "DEV OE3$id: DONE" $out || { say "OE3 DEV: STOP -- run $id did not finish (read $out)"; exit 1; }
  grep -q "the dev panel did not finish" $out && { say "OE3 DEV: STOP -- run $id: the variant dev panel did not finish (read $out)"; exit 1; }
  grep -q "PATCH oe3_pcdv_switch: 3 anchors, au_oe3_k = $k" $out || { say "OE3 DEV: STOP -- run $id: the patch line with au_oe3_k = $k is not in $out"; exit 1; }
  [ -n "$set" ] && ! grep -q "DEV_SET au_em_a: 0 -> 1.0" $out && { say "OE3 DEV: STOP -- run $id: DEV_SET au_em_a was not applied from 0"; exit 1; }
  local ej=$(grep -o "edited joint [0-9a-f]* ([0-9]* line(s) changed)" $out | tail -1)
  local eh=$(echo $ej | awk '{print $3}') en=$(echo $ej | sed 's/.*(\([0-9]*\) line.*/\1/')
  [ "$en" = "$nl" ] || { say "OE3 DEV: STOP -- run $id changed $en line(s), expected $nl ($ej)"; exit 1; }
  echo "$eh $en" > $EV/OE3_${id}_joint.txt
  local lg=$(grep -o "log [^ ]*\.log" $out | tail -1 | cut -c5-)
  local vcsv=${lg%.log}_v1.csv
  grep -q "DEV PANEL: DONE" ${vcsv%.csv}.log 2>/dev/null || { say "OE3 DEV: STOP -- run $id: no 'DEV PANEL: DONE' in ${vcsv%.csv}.log"; exit 1; }
  cp $vcsv $EV/OE3_${id}_panel.csv && cp ${vcsv%.csv}.log $EV/OE3_${id}_panel.log || { say "OE3 DEV: STOP -- run $id: the variant panel could not be copied ($vcsv)"; exit 1; }
  [ -s $pth ] || { say "OE3 DEV: STOP -- run $id: the paths file $pth is missing or empty"; exit 1; }
  cp $WS/auspac/probes/lr_neutrality_report.txt $EV/OE3_${id}_lr_report.txt || { say "OE3 DEV: STOP -- run $id: no LR report in the workspace"; exit 1; }
  grep -q "consumption_joint.mod $eh" $EV/OE3_${id}_lr_report.txt || { say "OE3 DEV: STOP -- run $id: the LR report is not of the edited joint $eh (stale report)"; exit 1; }
  grep -q "^LR NEUTRALITY PROBE (" $EV/OE3_${id}_lr_report.txt || { say "OE3 DEV: STOP -- run $id: the LR report has no closing line"; exit 1; }
  say "$id DONE: joint $eh ($en lines) | $(grep -h 'DEV PANEL DIFF:' $out | tail -1 | cut -c1-120) [against the record] | $(grep -h 'LR NEUTRALITY PROBE (' $EV/OE3_${id}_lr_report.txt | tail -1 | cut -c1-140)"
}

sstop() {   # a STOP inside S: leave the workspace joint pristine first (the patched copy must not outlive the step)
  cp $REPO/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod 2>/dev/null
  say "OE3 DEV: STOP -- S: $*"; exit 1
}

spread() {   # OE3-S on N, IO, C: re-apply each run's edit to the workspace joint, assert its hash, run the probe in R0
  nomatlab "before S"
  rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/   # as run_dev.sh's SYNC
  rsync -a --delete $REPO/data/ $WS/data/
  for id in N IO C; do
    [ -s $EV/OE3_${id}_joint.txt ] || sstop "run $id has no recorded joint hash ($EV/OE3_${id}_joint.txt)"
    local want=$(awk '{print $1}' $EV/OE3_${id}_joint.txt) J=$WS/auspac/model/consumption_joint.mod
    cp $REPO/auspac/model/consumption_joint.mod $J
    if [ -n "${SETS[$id]}" ]; then
      python3 - "$J" "${SETS[$id]}" <<'PY' || sstop "DEV_SET failed for $id"
import re, sys   # run_dev.sh:37-46's DEV_SET, copied: exactly one assignment line per name
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'DEV_SET: {n} has {len(hits)} assignment lines in the joint (expected 1)'
    print(f'DEV_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY
    fi
    OE3_K=${KK[$id]} python3 $PATCH $J || sstop "the patch failed for $id"
    local got=$(git hash-object $J | cut -c1-12)
    [ "$got" = "$want" ] || sstop "the re-applied joint for $id is $got, run $id ran $want"
    [ "$id" = N ] && rm -f $EV/OE3_S_N_noshock.mat
    rm -f $EV/OE3_S_${id}.txt
    ( cd $WS/auspac/model && env OE3_ID=$id OE3_EV=$EV OE3_IMPULSES=$REPO/auspac/probes/class_table_report.txt \
        caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$B/tools'); oe3_spread_probe" > $EV/OE3_S_${id}.log 2>&1 )
    local sf=$EV/OE3_S_${id}.txt
    # a C2 failure or an arm without paths ends the probe in STOP with no DONE (fixer pass 2); name it before the generic 'did not finish'
    grep -q "^OE3 SPREAD PROBE: STOP C2 FAIL $id" $sf 2>/dev/null && sstop "C2 FAILED for $id -- the no-shock identity does not hold, the R0 reads of run $id are VOID: $(grep -h '  C2 .*FAIL' $sf | tr -s ' ' | tr '\n' '|' | cut -c1-240) (read $sf)"
    grep -q "^OE3 SPREAD PROBE: STOP ARM FAIL $id" $sf 2>/dev/null && sstop "an arm has no paths for $id: $(grep -h '^OE3 SPREAD PROBE: STOP' $sf | cut -c1-200) (read $sf)"
    grep -q "^OE3 SPREAD PROBE: DONE $id (C2 PASS" $sf 2>/dev/null && grep -q "^PROBE OE3-S-$id: DONE" $sf || sstop "the spread probe did not finish for $id (read $EV/OE3_S_${id}.log)"
    grep -q "^OE3-S C2 ($id): PASS" $sf || sstop "no 'OE3-S C2 ($id): PASS' line in $sf"
    grep -q "| joint $want" $sf || sstop "$sf is not of the joint $want (stale file?)"
    say "S $id: $(grep -h 'OE3-S C2' $EV/OE3_S_${id}.txt) | $(grep -h '^ARM eps_tot_perm' $EV/OE3_S_${id}.txt | cut -c1-150)"
  done
  cp $REPO/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod   # leave the workspace joint pristine
}

# ---- X: every comparison must run, close with its own line and pass its control, or the step STOPS before its DONE (fixer pass 2, 2026-12-03:
# before it compare() tested no status and no verdict, skipped a missing panel with `continue`, and printed DONE after 'C3: FAIL' and 'C5 ...: FAIL').
# K1, K2 and the K3 exchange-rate leg are VERDICTS (a KILL is a result, printed and gated at OE3-W), not controls: they never stop X.
# C3 (run A) and C5 (runs IO and C) are CONTROLS: a FAIL stops X. OE3_X_RUNS names a subset of A IO C (default all three); a control whose runs are
# not in the subset reads NOT RUN in OE3_X_controls.txt, and oe3_walls.sh then refuses.
xstop() { say "OE3 DEV: STOP -- X: $*"; exit 1; }
XRC=0
xrun() {   # $1 = the output file, then the command: run it, keep its status in XRC, STOP on a Python Traceback
  local f=$1; shift
  rm -f $f; "$@" > $f 2>&1; XRC=$?
  grep -q 'Traceback' $f && xstop "$(basename $f) carries a Python Traceback (read $f)"
  return 0
}
xok() {   # $1 = the file, $2 = its closing-line ERE: STOP on a non-zero status or a missing closing line
  [ $XRC -eq 0 ] || xstop "$(basename $1): the command returned $XRC (read $1)"
  grep -qE "$2" $1 || xstop "$(basename $1) lacks its closing line /$2/ (read $1)"
}
xpanel() {   # $1 = a dev_panel_diff.py output: STOP on a one-sided cell or zero cells (a panel missing or unreadable on one side reads
             # '0 sign, 0 move, ..., 403 one-sided | 0 cells' and would otherwise pass as no change; fixer pass 3, tested on a planted garbage CSV)
  local cl=$(grep -E '^DEV PANEL DIFF: ' $1 | tail -1)
  local os=$(echo "$cl" | sed -nE 's/.* ([0-9]+) one-sided.*/\1/p') nc=$(echo "$cl" | sed -nE 's/.*\| ([0-9]+) cells.*/\1/p')
  [[ -n "$os" && -n "$nc" ]] || xstop "$(basename $1): the closing line did not parse ($cl)"
  (( os == 0 && nc > 0 )) || xstop "$(basename $1): $os one-sided cell(s), $nc cells compared -- a panel is missing cells on one side (read $1)"
}

compare() {   # no MATLAB
  local T=$B/tools id f
  local -a XR SL
  XR=(${=${OE3_X_RUNS:-A IO C}})
  (( ${#XR} )) || xstop "OE3_X_RUNS is empty"
  for id in "${XR[@]}"; do case $id in A|IO|C) ;; *) xstop "OE3_X_RUNS names '$id' (only A, IO and C)" ;; esac; done
  rm -f $EV/OE3_X_controls.txt
  for f in panel.csv lr_report.txt paths.txt joint.txt; do [ -s $EV/OE3_N_$f ] || xstop "run N's OE3_N_$f is missing (run oe3_dev.sh N)"; done
  for id in "${XR[@]}"; do
    for f in panel.csv lr_report.txt paths.txt joint.txt; do
      [ -s $EV/OE3_${id}_$f ] || xstop "run $id's OE3_${id}_$f is missing (run oe3_dev.sh $id, or name a subset in OE3_X_RUNS)"
    done
  done
  for id in "${XR[@]}"; do
    f=$EV/OE3_${id}_vsN_panel_diff.txt
    xrun $f python3 auspac/aux/dev_panel_diff.py $EV/OE3_N_panel.csv $EV/OE3_${id}_panel.csv; xok $f '^DEV PANEL DIFF: '; xpanel $f
    f=$EV/OE3_${id}_vsN_lr_diff.txt
    xrun $f python3 $T/oe3_lr_diff.py $EV/OE3_N_lr_report.txt $EV/OE3_${id}_lr_report.txt --label $id; xok $f "^OE3 LR DIFF \\($id\\): "
    say "$id against N: $(tail -1 $EV/OE3_${id}_vsN_panel_diff.txt | cut -c1-110) | $(grep -h '^OE3 LR DIFF (' $f | cut -c1-140)"
    grep -hE '^K[12] ' $f
  done
  local c3v="NOT RUN (A is not in this call)" c5v="NOT RUN (IO and C are not both in this call)"
  if (( ${XR[(Ie)IO]} && ${XR[(Ie)C]} )); then   # C5, a CONTROL
    f=$EV/OE3_C5_panel_diff.txt
    xrun $f python3 auspac/aux/dev_panel_diff.py $EV/OE3_C_panel.csv $EV/OE3_IO_panel.csv; xok $f '^DEV PANEL DIFF: '; xpanel $f
    f=$EV/OE3_C5_lr_pair.txt
    xrun $f python3 $T/oe3_lr_diff.py --pair $EV/OE3_IO_lr_report.txt $EV/OE3_C_lr_report.txt --null $EV/OE3_N_lr_report.txt \
        --panel-pair $EV/OE3_IO_panel.csv $EV/OE3_C_panel.csv
    grep -qE '^C5 (LR|PANEL): FAIL' $f && xstop "C5 FAILED -- au_oe3_k reaches something other than the commodity trend's change: $(grep -hE '^C5 ' $f | tr '\n' '|' | cut -c1-240) (read $f)"
    xok $f '^OE3 C5 PAIR: DONE \(C5 LR PASS, C5 PANEL PASS\)'
    grep -q '^C5 LR: PASS' $f && grep -q '^C5 PANEL: PASS' $f || xstop "C5: the two PASS lines are not both in $f"
    c5v="PASS (C5 LR PASS, C5 PANEL PASS; $(basename $f))"
    say "C5: $(tail -1 $EV/OE3_C5_panel_diff.txt | cut -c1-110) | $(grep -h '^C5 ' $f | tr '\n' '|' | cut -c1-220)"
  fi
  f=$EV/OE3_R.txt   # item 3 on N's paths (a read)
  xrun $f python3 $T/oe3_rule_decomp.py $EV/OE3_N_paths.txt; xok $f '^OE3 RULE DECOMP \(N\): DONE'
  say "OE3-R: $(grep -h '^OE3 RULE DECOMP' $f | tail -1)"
  SL=(N); for id in IO C; do (( ${XR[(Ie)$id]} )) && SL+=($id); done
  for id in "${SL[@]}"; do   # adoption item 5 and K3's exchange-rate leg on eps_i, in R0 and MCE, from each run's own panel and paths (VERDICTS)
    f=$EV/OE3_${id}_signlegs.txt
    xrun $f python3 $T/oe3_rule_decomp.py $EV/OE3_${id}_paths.txt --label $id --signlegs $EV/OE3_${id}_panel.csv; xok $f "^OE3 RULE DECOMP \\($id\\): DONE"
    grep -qE '^K3 exchange-rate leg .*: (PASS|KILL) ' $f || xstop "$(basename $f) has no K3 exchange-rate leg verdict"
    say "sign legs $id: K3 exchange-rate leg $(grep -h '^K3 ' $f | grep -oE ': (PASS|KILL) ' | cut -c3-6) | $(grep -hc 'HOLDS' $f) of 12 legs hold"
  done
  if (( ${XR[(Ie)A]} )); then   # item 3 on D-A, and C3, a CONTROL
    f=$EV/OE3_R_A.txt
    xrun $f python3 $T/oe3_rule_decomp.py $EV/OE3_A_paths.txt --label A --c3 $EV/OE3_A_vsN_panel_diff.txt --lr-diff $EV/OE3_A_vsN_lr_diff.txt
    grep -qE '^C3: FAIL' $f && xstop "C3 FAILED -- D-A moves another arm (the switch is in the wrong place) or misses the immediate part: $(grep -hE '^C3 ' $f | tr '\n' '|' | cut -c1-240) (read $f)"
    xok $f '^OE3 RULE DECOMP \(A\): DONE'
    grep -q '^C3: PASS' $f || xstop "no 'C3: PASS' line in $f"
    c3v="PASS ($(basename $f))"
    say "OE3-R A: $(grep -h '^C3 ' $f | tr '\n' '|' | cut -c1-240)"
  fi
  {   # the step's own record, read by oe3_walls.sh (it refuses without C3 and C5 PASS here, of the IO joint it is about to re-apply)
    print -r -- "OE3-X CONTROLS $(date '+%Y-%m-%d %H:%M:%S') | runs ${XR[*]} | joints: $(for id in N "${XR[@]}"; do print -rn -- "$id $(awk '{print $1}' $EV/OE3_${id}_joint.txt) "; done)"
    print -r -- "OE3-X C3: $c3v"
    print -r -- "OE3-X C5: $c5v"
    for id in "${XR[@]}"; do print -r -- "OE3-X LR ($id): $(grep -h '^OE3 LR DIFF (' $EV/OE3_${id}_vsN_lr_diff.txt)"; done
    for id in "${SL[@]}"; do print -r -- "OE3-X K3 exchange-rate leg ($id): $(grep -h '^K3 ' $EV/OE3_${id}_signlegs.txt | grep -oE ': (PASS|KILL) ' | cut -c3-6)"; done
    print -r -- "OE3-X: DONE"
  } > $EV/OE3_X_controls.txt
  say "X controls: C3 $c3v | C5 $c5v (written to $EV/OE3_X_controls.txt)"
}

# an explicit array (zsh does not word-split an unquoted ${@:-...} default: it was ONE element 'N A IO C S X', build finding OE3.1)
if (( $# )); then STEPS=("$@"); else STEPS=(N A IO C S X); fi
for s in "${STEPS[@]}"; do
  case $s in
    N|A|IO|C) run1 $s ;;
    S) spread ;;
    X) compare ;;
    *) say "OE3 DEV: STOP -- unknown step $s"; exit 1 ;;
  esac
done
say "OE3 DEV: DONE (${STEPS[*]})"
