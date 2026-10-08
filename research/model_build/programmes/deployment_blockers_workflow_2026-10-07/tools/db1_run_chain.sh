#!/bin/zsh
# db1_run_chain.sh -- ROW DB1.1: the R0 dumps for the five arms (ir_probe, class route), then control C4 (one-component host) and
# control C3 (the M7A native-MCE pulse control at the current lags). One MATLAB at a time; judge each by its own token.
set -u
cd "$(dirname "$0")/../../../../.."
REPO=$PWD; TOOLS=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools
LOG=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db1/chain.log; [ "${DUMPS_ONLY:-0}" = 1 ] || : > "$LOG"
M=/Applications/MATLAB_R2026a.app/bin/matlab
echo "DB1 CHAIN START $(date '+%H:%M:%S')" >> "$LOG"
for spec in "eps_i:" "eps_g:0.04373137" "eps_s:-9.5313587" "eps_pQ_nm:0.01" "eps_tot_perm:0.1"; do
  cert=${spec%%:*}; sc=${spec#*:}
  echo "---- $(date '+%H:%M:%S') DUMP $cert scale=${sc:-default}" >> "$LOG"
  ( cd auspac/model && IRP_ARM="class:$cert" IRP_SCALE="$sc" IRP_TAG="db1_$cert" $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath('$REPO/auspac/model'); addpath('$TOOLS'); ir_probe" >> "$LOG" 2>&1 )
  tail -1 "$TOOLS/../evidence/probe/db1_$cert/STAMP.txt" >> "$LOG" 2>&1
done
[ "${DUMPS_ONLY:-0}" = 1 ] && { echo "DB1 CHAIN END (dumps only) $(date '+%H:%M:%S')" >> "$LOG"; exit 0; }
echo "---- $(date '+%H:%M:%S') C4" >> "$LOG"
$M -batch "addpath('$TOOLS'); db1_c4_one_component" >> "$LOG" 2>&1
echo "---- $(date '+%H:%M:%S') C3 (mce_native_xcheck at the current lags)" >> "$LOG"
( cd auspac/model && $M -batch "run('$REPO/auspac/probes/run_mce_native_xcheck_probe.m')" > "$TOOLS/../evidence/db1/c3_xcheck.log" 2>&1 )
grep -h "XCHECK\|CERTIF\|PASS\|FAIL\|DISCLOS" auspac/probes/mce_native_xcheck_report.txt | tail -3 >> "$LOG"
echo "DB1 CHAIN END $(date '+%H:%M:%S')" >> "$LOG"
