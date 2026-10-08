#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
mkdir -p auspac/ledger/logs   # ROW DB7.6 (register §1.-760): runner logs live here, not at the top of auspac/
# run_block_check.sh <block> <tag> — the STAGE 2 per-block cycle of
# research/model_build/dd_twin_port/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md §4:
#     wire -> block compile+mint -> build_joint -> CHECK B -> record.
#
# ⭑ WHY build_joint IS IN THE LOOP AND NOT OPTIONAL. Check B reads
# auspac/model/consumption_joint.mod, which `aggregate()` regenerates. Running a block
# alone updates its cherrypicked output but NOT the joint model, so Check B would score
# the PREVIOUS wiring and report "no change" for a port that landed. That is the
# stale-artefact class this repo's guards exist for.
#
# ⛔ ONE MATLAB AT A TIME. Every leg here contends for the same Dynare install and the
# same auspac/data/dbase_updated.mat. Never run two of these concurrently.
#
# ⚠⚠⚠ AND THE HAZARD IS NOT ONLY CONCURRENCY — IT IS SEQUENTIAL RESIDUE (2026-09-01, §1.-245).
# dbase_updated.mat is built INCREMENTALLY: each block loads it, adds its series and re-saves.
# But consumption.m:45 loads `dbase.mat`, the BASE database, and :1141 saves dbase_updated.mat.
# Consumption runs FIRST in run_pilot's order (consumption -> policy -> mining -> business_inv ->
# dwelling -> employment -> prices -> wages -> exports -> imports -> fiscal), so
#     `run_block_check.sh consumption` RESETS the shared database to base+consumption
#     and DISCARDS the other ten blocks' contributions.
# ⛔ THE FILE IS GITIGNORED, so `git status` stays clean and NOTHING SHOWS. run_step.sh always
# starts with run_pilot and therefore repairs it, which is why this had never been hit — the only
# way to meet it is a single block check followed by an exercise that reads the database, and it
# then dies inside Dynare as `dseries::plus: wrong inputs`, naming nothing.
# ⇒ AFTER ANY SINGLE-BLOCK CHECK, run a FULL run_pilot before any parity/probe exercise.
#   run_parity.m now ASSERTS this precondition by name rather than failing obscurely.
# The PILOT is NOT run here — per §4 it runs ONCE at the end of Stage 2, deliberately,
# so that hybrids are not IRF-scored.
#
# Judge by the report tokens printed at the end, never by the exit code (§1.-66).
set -u
B=$1
S=$2
M=$AUSPAC_MATLAB
# ⭐⭐ ROOT DERIVED, NEVER TYPED (2026-09-01, G10 PHASE 5; register §1.-247). This line read
# `cd $AUSPAC_ROOT` until now -- the EXACT defect T1 found and fixed
# in run_step.sh (§1.-233), LEFT IN PLACE IN ITS SIBLING. In a clean clone a block check would
# have silently run against the MAIN tree, which is precisely what the clean-checkout leg
# exists to catch. BOOTSTRAP.md already states the rule -- "If a future runner needs the repo
# root, derive it; never type it" -- and this file was the counter-example to it.
# ⚠ THE CLASS, not the line: a fix applied to ONE file in a family is not applied to the
# family. run_step.sh and run_guard_sweep.sh already derive; this was the last one that did not.
cd "$(dirname "$0")/.."
rm -f auspac/ledger/${S}.blockcheck
# ⭐ THE PRECONDITION, NAMED RATHER THAN DISCOVERED INSIDE DYNARE (2026-09-01, §1.-252).
# Every block loads auspac/data/dbase_updated.mat, which only run_pilot builds -- so in a COLD
# CLONE (or any tree where the pilot has not run) the block dies inside Dynare as
# `Unable to find file or directory "../data/dbase_updated.mat"`, four frames deep and naming
# nothing about what the caller should have done. That is how this was found. ⚠ It is also the
# OTHER half of trap 63: that trap warns the file can be TRUNCATED by a single-block check;
# this says it can be ABSENT ENTIRELY, and the cure for both is the same -- run the pilot.
# ⛔ THE RUNNER DOES NOT BUILD IT SILENTLY. Building an 11-block database as a side effect of a
# one-block check would hide exactly the state trap 63 exists to make visible.
if [[ ! -f auspac/data/dbase_updated.mat ]]; then
  echo "⛔ run_block_check: auspac/data/dbase_updated.mat is ABSENT."
  echo "   Every block loads it and only run_pilot builds it, so this check cannot run yet."
  echo "   It is gitignored, so a fresh clone never has one. Run the pilot first:"
  echo "       matlab -batch \"run('auspac/run_pilot.m')\""
  echo "   (and see trap 63: after ANY single-block check, run a full run_pilot again --"
  echo "    consumption.m loads the BASE dbase.mat and re-saves, discarding ten blocks.)"
  exit 2
fi
$M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; set(0,'DefaultFigureVisible','off'); addpath('auspac'); addpath('auspac/blocks'); cd('auspac/blocks'); try, ${B}; catch ME, fprintf('BLOCK ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end" \
    > auspac/ledger/logs/${S}_block.log 2>&1
$M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; set(0,'DefaultFigureVisible','off'); addpath('auspac'); cd('auspac/model'); try, build_joint; catch ME, fprintf('JOINT ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end" \
    > auspac/ledger/logs/${S}_joint.log 2>&1
python3 auspac/aux/check_belief_fidelity.py > auspac/ledger/logs/${S}_checkB.log 2>&1
# ⭐⭐⭐ ABORTS ARE NAMED AND STAMPS ARE PRINTED (2026-09-01, §1.-252). MEASURED DEFECT, in a
# COLD CLONE: `run_block_check.sh prices` had its block ABORT on a missing dbase_updated.mat,
# the runner still EXITED 0, and the summary printed
#     auspac/CLONEBC_block.log:1
#     auspac/blocks/prices_block_report.txt   PRICES BLOCK: PORTED
# The abort WAS detected -- but as an unlabelled `grep -c` line reading `<file>:1`, directly
# above a token that came from GIT, not from the run: the report was byte-identical to its
# committed version and its own run stamp named a DIFFERENT tree's battery.
# ⛔ THE TWO TOGETHER READ GREEN. Trap 43 -- "report mtimes are the only proof a gate ran" --
# and the §1.-244 class, in the ONE runner run_step.sh's own fix never reached: run_step.sh
# gained `[mm-dd HH:MM]` beside every token on 2026-09-01 and this file did not.
# ⚠ THE LESSON IS THE CLASS AGAIN, and it is the SECOND time this exact file has been the
# family's straggler (§1.-247(3) fixed its hardcoded repo root for the same reason). A fix
# applied to one file in a family is not applied to the family.
{
echo "== ${S} BLOCK CHECK (${B}) =="
NAB=$(grep -c "BLOCK ABORTED" auspac/ledger/logs/${S}_block.log)
NAJ=$(grep -c "JOINT ABORTED" auspac/ledger/logs/${S}_joint.log)
if [[ $NAB -gt 0 || $NAJ -gt 0 ]]; then
  echo "⛔⛔ ABORTED — block $NAB, joint $NAJ. ANY TOKEN BELOW IS FROM A PREVIOUS RUN, NOT THIS ONE."
  grep -m1 -A3 "BLOCK ABORTED\|JOINT ABORTED" auspac/ledger/logs/${S}_block.log auspac/ledger/logs/${S}_joint.log | head -8
else
  echo "aborts: block 0, joint 0"
fi
grep -h "build_joint: consumption_joint compiled" auspac/ledger/logs/${S}_joint.log
for f in auspac/blocks/${B}_block_report.txt; do
  # ⚠ THE STAMP IS THE POINT. A report older than this run DID NOT COME FROM IT.
  [[ -f $f ]] && printf "%-44s [%s] %s\n" "$f" "$(date -r "$f" '+%m-%d %H:%M')" "$(tail -1 $f | cut -c1-200)"
done
echo "   ⚠ compare the [mm-dd HH:MM] stamp above against this run's own clock: a token whose"
echo "     report predates this run is EVIDENCE OF A PREVIOUS RUN (trap 43)."
echo "   this run started: [$(date -r auspac/ledger/logs/${S}_block.log '+%m-%d %H:%M')]"
echo "-- CHECK B --"
sed -n '/==== SUMMARY ====/,/^  \*\* REPRODUCED/p' auspac/ledger/logs/${S}_checkB.log
tail -1 auspac/ledger/logs/${S}_checkB.log
} > auspac/ledger/${S}.blockcheck
cat auspac/ledger/${S}.blockcheck
