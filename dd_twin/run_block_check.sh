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
# The PILOT is NOT run here — per §4 it runs ONCE at the end of Stage 2, deliberately,
# so that hybrids are not IRF-scored.
#
# Judge by the report tokens printed at the end, never by the exit code (§1.-66).
set -u
B=$1
S=$2
M=/Applications/MATLAB_R2026a.app/bin/matlab
cd /Users/davidstephan/Documents/AUSPAC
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
