#!/bin/zsh
# run_block_check.sh <block> <tag> — the STAGE 2 per-block cycle of
# research/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md §4:
#     wire -> block compile+mint -> build_joint -> CHECK B -> record.
#
# ⭑ WHY build_joint IS IN THE LOOP AND NOT OPTIONAL. Check B reads
# dd_twin/model/consumption_joint.mod, which `aggregate()` regenerates. Running a block
# alone updates its cherrypicked output but NOT the joint model, so Check B would score
# the PREVIOUS wiring and report "no change" for a port that landed. That is the
# stale-artefact class this repo's guards exist for.
#
# ⛔ ONE MATLAB AT A TIME. Every leg here contends for the same Dynare install and the
# same dd_twin/data/dbase_updated.mat. Never run two of these concurrently.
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
M=/Applications/MATLAB_R2026a.app/bin/matlab
# ⭐⭐ ROOT DERIVED, NEVER TYPED (2026-09-01, G10 PHASE 5; register §1.-247). This line read
# `cd /Users/davidstephan/Documents/AUSPAC` until now -- the EXACT defect T1 found and fixed
# in run_step.sh (§1.-233), LEFT IN PLACE IN ITS SIBLING. In a clean clone a block check would
# have silently run against the MAIN tree, which is precisely what the clean-checkout leg
# exists to catch. BOOTSTRAP.md already states the rule -- "If a future runner needs the repo
# root, derive it; never type it" -- and this file was the counter-example to it.
# ⚠ THE CLASS, not the line: a fix applied to ONE file in a family is not applied to the
# family. run_step.sh and run_guard_sweep.sh already derive; this was the last one that did not.
cd "$(dirname "$0")/.."
rm -f dd_twin/${S}.blockcheck
$M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off'); addpath('dd_twin'); addpath('dd_twin/blocks'); cd('dd_twin/blocks'); try, ${B}; catch ME, fprintf('BLOCK ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end" \
    > dd_twin/${S}_block.log 2>&1
$M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off'); addpath('dd_twin'); cd('dd_twin/model'); try, build_joint; catch ME, fprintf('JOINT ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end" \
    > dd_twin/${S}_joint.log 2>&1
python3 dd_twin/aux/check_belief_fidelity.py > dd_twin/${S}_checkB.log 2>&1
{
echo "== ${S} BLOCK CHECK (${B}) =="
grep -c "BLOCK ABORTED\|JOINT ABORTED" dd_twin/${S}_block.log dd_twin/${S}_joint.log
grep -h "build_joint: consumption_joint compiled" dd_twin/${S}_joint.log
for f in dd_twin/blocks/${B}_block_report.txt; do
  [[ -f $f ]] && printf "%-44s %s\n" "$f" "$(tail -1 $f | cut -c1-200)"
done
echo "-- CHECK B --"
sed -n '/==== SUMMARY ====/,/^  \*\* REPRODUCED/p' dd_twin/${S}_checkB.log
tail -1 dd_twin/${S}_checkB.log
} > dd_twin/${S}.blockcheck
cat dd_twin/${S}.blockcheck
