#!/bin/zsh
# clause3_dryrun_selftest.sh -- the ENUMERATED exit paths of clause3_dryrun.sh, forced WITHOUT MATLAB
# (row T0). ⚠ "every" was claimed here twice and falsified twice by verifier reads; the claim is the LIST
# of cases below and nothing broader -- a branch not listed has not been seen to fire.
#
# WHY IT EXISTS. Three verifier reads stopped row T0 on paths the probe claimed and nobody had seen fire:
# a MATLAB that never started, a report that was not regenerated, a scored model that is not the one on
# disk, dropped legs, an interrupt, a scanner whose exit code and printed line disagree, a run that DELETES
# a snapshotted file. A path never seen to fire is a claim, not a guard. Each case here drives the probe
# with a FAKE MATLAB (once, a fake scanner) and must match BOTH its exit code AND the REASON it prints --
# a case that exits right for the wrong reason FAILS (verifier read 3: a fake that always touched both
# reports could never reach the freshness branch). After EVERY run it checks `git status`, the gitignored
# dbase_updated.mat and a gitignored *_mint.mat are exactly what they were before it.
#
# ⛔ The fake MATLAB never runs a model. The real PASS and KILL paths are exercised on real runs in row T0's
# D1 / D3 / D5. ⚠ The real STALE run was build 2 only (D3a), which still said PASS; the current exit-3
# STALE path has been forced ONLY here (S16), never on a real run. This file covers the paths a real run
# cannot be made to take on demand.
# USAGE: zsh dd_twin/probes/clause3_dryrun_selftest.sh        EXIT: 0 every case as expected, 1 otherwise
set -u
cd "$(dirname "$0")/../.." || exit 1
if pgrep -f MATLAB_R2026a >/dev/null; then echo "selftest: REFUSING -- a MATLAB process is running"; exit 1; fi
D=dd_twin/probes/clause3_dryrun.sh
W=$(mktemp -d "${TMPDIR:-/tmp}/c3self.XXXXXX")
DB=dd_twin/data/dbase_updated.mat
MM=$(git ls-files --others --ignored --exclude-standard dd_twin/blocks | grep '_mint\.mat$' | head -1)
RPT=dd_twin/blocks/wages_block_report.txt          # a TRACKED file the deletion case removes
cat > "$W/fakematlab" <<'EOF'
#!/bin/zsh
# FAKE MATLAB for clause3_dryrun_selftest.sh -- NEVER a model run. Edits only files the probe restores.
case "$*" in
  *run_pilot.m*)
    [[ -n ${FAKE_STAGEFILE:-} ]] && echo "PILOT REWROTE THIS" >> "$FAKE_STAGEFILE"
    if [[ -n ${FAKE_PILOT_RM:-} ]]; then rm -f "$MM_SELF" "$RPT_SELF"; else echo "x" >> "$MM_SELF"; fi
    [[ -n ${FAKE_PILOT_ABORT:-} ]] && echo "PILOT: ABORTED (fake)"
    # the MOST LIKELY real failure (verifier read 4): pilot_gate.m writes `PILOT GATE: FAIL` and does not
    # error, so the run exits 0 with a FRESH report and no ABORTED -- only the `ALL PASS` test can catch it
    [[ -n ${FAKE_GATE_FAIL:-} ]] && echo "PILOT GATE: FAIL (fake)" >> dd_twin/gates/pilot_gate_report.txt
    [[ -z ${FAKE_PILOT_NOTOUCH:-} ]] && touch dd_twin/gates/pilot_gate_report.txt
    exit ${FAKE_PILOT_RC:-0} ;;
  *run_equivalence_battery.m*)
    case ${FAKE_MODE:-ok} in
      sleep) sleep 8 ;;
      abort) echo "EQUIVALENCE: ABORTED (fake)" ;;
      nolegs) echo "  ⛔ NO FINITE PASS-1 RUN; this shock contributes no legs (P51 K3 class) (fake)" >> dd_twin/parity/equivalence_report.txt ;;
      mismatch) python3 - <<'P'
p='dd_twin/parity/equivalence_report.txt'; t=open(p).read().splitlines(True)
t=[('TWIN .mod: git hash-object = 0000000000000000000000000000000000000000\n' if l.startswith('TWIN .mod:') else l) for l in t]
open(p,'w').write(''.join(t))
P
      ;;
      droplegs) python3 - <<'P'
p='dd_twin/parity/biphasic_legs.csv'; t=open(p).read().splitlines(True); open(p,'w').write(''.join(t[:-1]))
P
      ;;
      kill) python3 - <<'P'
import csv, io
p='dd_twin/parity/biphasic_legs.csv'; rows=list(csv.DictReader(open(p))); f=list(rows[0].keys())
for r in rows:
    if r['shock']=='eps_s' and r['leg']=='imports_pct':
        r.update(t1b_sign_ok='0', t1_label='INVERTED', twin_at_cert_peak='-1.0', reported='-1.0')
b=io.StringIO(); w=csv.DictWriter(b, fieldnames=f, lineterminator='\n'); w.writeheader(); w.writerows(rows)
open(p,'w').write(b.getvalue())
P
      ;;
    esac
    [[ ${FAKE_MODE:-ok} != notouch ]] && touch dd_twin/parity/equivalence_report.txt dd_twin/parity/biphasic_legs.csv
    exit ${FAKE_EQUIV_RC:-0} ;;
  *_probe.m*)
    # ROW M11: the --probe hook's run-file. Never a model run.
    echo "FAKE PROBE ran"
    [[ -n ${FAKE_PROBE_ABORT:-} ]] && echo "M11 PROBE: ABORTED (fake)"
    exit ${FAKE_PROBE_RC:-0} ;;
esac
exit 0
EOF
cat > "$W/fakescanner.py" <<'EOF'
# FAKE SCANNER for the disagreement path: prints a PASS line and exits 1.
import sys
print('  legs: 135 pre, 135 post'); print('CLAUSE 3: PASS -- no kill'); sys.exit(1)
EOF
cat > "$W/fakescanner2.py" <<'EOF'
# FAKE SCANNER 2: a consistent PASS that prints NO `legs:` line -- the leg gate must refuse an unread count.
print('CLAUSE 3: PASS -- no kill')
EOF
chmod +x "$W/fakematlab"
state() { echo "$(git status --porcelain | md5 -q) $(md5 -q $DB 2>/dev/null) $(md5 -q $MM 2>/dev/null)"; }
BASE=$(state)
OK=1; N=0
# run <id> <expected exit> <REASON regex, matched against the whole output> <description> <command...>
run() {
  local id=$1 want=$2 why=$3 desc=$4; shift 4
  env MM_SELF="$MM" RPT_SELF="$RPT" C3DRY_MATLAB="$W/fakematlab" C3DRY_OUT="$W/$id" "$@" > "$W/$id.txt" 2>&1; local got=$?
  judge $id $want "$why" "$desc" $got
}
judge() {
  local id=$1 want=$2 why=$3 desc=$4 got=$5 after; after=$(state)
  local rsn=0; grep -qE -e "$why" "$W/$id.txt" && rsn=1   # -e: a reason may begin with '-' (row M11, S25)
  local good=0; [[ $got == $want && $after == $BASE && $rsn == 1 ]] && good=1
  (( good )) || OK=0; N=$((N+1))
  printf "  %-4s %-46s exit %s/%s  reason %s  tree+dbase+mint %s  %s\n" $id "$desc" $got $want \
    $([[ $rsn == 1 ]] && echo SEEN || echo ⛔MISSING) $([[ $after == $BASE ]] && echo SAME || echo ⛔CHANGED) \
    $([[ $good == 1 ]] && echo PASS || echo ⛔FAIL)
}
echo "=== clause3_dryrun SELF-TEST (fake MATLAB; no model is run) -- work dir $W ==="
echo "  baseline: git status / $DB / $MM"
run S1  2 "unknown argument --bogus"                     "bad argument"                          zsh $D --bogus
( exec -a MATLAB_R2026a_selftest_dummy sleep 20 ) & DUMMY=$!; sleep 1
run S2  2 "REFUSING -- a MATLAB process is already"      "a MATLAB process is already running"   zsh $D
kill $DUMMY 2>/dev/null; wait $DUMMY 2>/dev/null
run S3  0 "DRY RUN: PASS .*scanner exit 0"               "fresh fake run, nothing moved -> PASS" zsh $D
run S4  1 "DRY RUN: KILL .*eps_s/imports_pct"            "scored flip -> KILL"                   env FAKE_MODE=kill zsh $D
run S5  3 "matlab exit 1 ; gate report regenerated"      "pilot exit status 1 -> NO VERDICT"     env FAKE_PILOT_RC=1 zsh $D
run S6  3 "gate report regenerated by this run: 0"       "pilot report NOT regenerated (fresh=0)" env FAKE_PILOT_NOTOUCH=1 zsh $D
run S7  3 "matlab exit 0 ; gate report regenerated by this run: 1 ; .*ABORTED" "pilot printed ABORTED, exit 0, fresh" env FAKE_PILOT_ABORT=1 zsh $D
run S8  3 "report \+ biphasic csv regenerated by this run: 0" "equivalence NOT regenerated (fresh=0)" env FAKE_MODE=notouch zsh $D
run S9  3 "matlab exit 0 ; report \+ biphasic csv regenerated by this run: 1.*" "equivalence printed ABORTED, exit 0, fresh" env FAKE_MODE=abort zsh $D
run S10 3 "scored a .mod other than the one on disk"     "scored .mod != disk -> MISMATCH"       env FAKE_MODE=mismatch zsh $D
run S11 3 "LEG COUNT: 135 pre, 134 post"                 "a leg dropped from the csv"            env FAKE_MODE=droplegs zsh $D
run S12 3 "shocks that contributed no legs: 1"           "a shock contributed no legs"           env FAKE_MODE=nolegs zsh $D
run S13 3 "scanner exit 1 vs its own line"               "scanner exit vs its own line"          env C3DRY_SCANNER="$W/fakescanner.py" zsh $D
run S14 0 "DRY RUN: PASS"                                "run DELETES a tracked file + an ignored .mat" env FAKE_PILOT_RM=1 zsh $D
run S18 3 "matlab exit 0 ; gate report regenerated by this run: 1 ; \[PILOT GATE: FAIL" "gate writes FAIL, exit 0, fresh" env FAKE_GATE_FAIL=1 zsh $D
run S19 3 "matlab exit 1 ; report \+ biphasic csv regenerated by this run: 1" "equivalence exit 1 while fresh" env FAKE_EQUIV_RC=1 zsh $D
run S20 2 "snapshot tar FAILED"                          "the pre-run snapshot cannot be written" env C3DRY_OUT=/dev/null/c3self zsh $D
run S21 3 "LEG COUNT: \? pre, \? post"                   "scanner prints no legs line"           env C3DRY_SCANNER="$W/fakescanner2.py" zsh $D
# ROW M11: the --probe hook -- it runs, a failure ends with NO VERDICT, an aborted probe too, a missing file is refused
PF=dd_twin/probes/run_w12_fxq1_probe.m     # any EXISTING run-file: the fake MATLAB never executes it
run S22 0 "PROBE: $PF ran \(matlab exit 0\)"             "--probe runs after the pilot -> PASS"  zsh $D --probe $PF
run S23 3 "PROBE FAILED: .*matlab exit 1"                "--probe exits 1 -> NO VERDICT"         env FAKE_PROBE_RC=1 zsh $D --probe $PF
run S24 3 "PROBE FAILED: .*matlab exit 0 ; M11 PROBE: ABORTED" "--probe prints ABORTED, exit 0 -> NO VERDICT" env FAKE_PROBE_ABORT=1 zsh $D --probe $PF
run S25 2 "probe file not found: dd_twin/probes/_no_such_probe.m" "--probe on a missing file -> refused" zsh $D --probe dd_twin/probes/_no_such_probe.m
# S15 -- INTERRUPTED: TERM mid-run; the probe must restore and exit 3
env MM_SELF="$MM" RPT_SELF="$RPT" FAKE_MODE=sleep C3DRY_MATLAB="$W/fakematlab" C3DRY_OUT="$W/S15" zsh $D > "$W/S15.txt" 2>&1 &
P15=$!; sleep 3; kill -TERM $P15; wait $P15; judge S15 3 "INTERRUPTED -- restoring" "TERM mid-run -> restored" $?
# S16 -- STALE: an untracked file in blocks/ makes the source dirty; --equiv-only must refuse
echo "selftest" > dd_twin/blocks/_c3_selftest_dirty.txt; BASE=$(state)
run S16 3 "STALE -- NO VERDICT"                          "--equiv-only with a dirty block -> STALE" zsh $D --equiv-only
# S17 -- a STAGE's own untracked file that the pilot rewrites must come back byte-identical
echo "STAGE CONTENT" > dd_twin/blocks/_c3_selftest_stage.txt; BASE=$(state); h0=$(md5 -q dd_twin/blocks/_c3_selftest_stage.txt)
run S17 0 "DRY RUN: PASS"                                "stage's untracked file rewritten -> restored" env FAKE_STAGEFILE=dd_twin/blocks/_c3_selftest_stage.txt zsh $D
if [[ $(md5 -q dd_twin/blocks/_c3_selftest_stage.txt) == $h0 ]]; then echo "       S17 stage file md5 identical after the run"
else echo "       ⛔ S17 stage file CHANGED"; OK=0; fi
rm -f dd_twin/blocks/_c3_selftest_dirty.txt dd_twin/blocks/_c3_selftest_stage.txt
echo ""
echo "CLAUSE3_DRYRUN SELF-TEST: $([[ $OK == 1 ]] && echo PASS || echo FAIL) -- $N cases, each on exit code AND printed reason"
exit $(( 1 - OK ))
