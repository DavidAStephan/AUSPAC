#!/bin/zsh
# todo_chain_a.sh -- programme RW, Stage 5 TODOs (register §1.-1244): the existing probes re-run on the model of record, one MATLAB at a time.
# Order: (1) LR probe R0 at T=400 with the transition dump (diagnostic; its report is copied to evidence/ before (2) overwrites it);
#        (2) LR probe, three regimes, T=200 (the scoreable run; its report stays as the record's lr_neutrality_report.txt);
#        (3) calibrated-leg sensitivity; (4) BGP coherence probe. Judge each by its report token, never the exit code.
cd "$(dirname "$0")/../../../.." || exit 1
source auspac/aux/auspac_env.sh
EV=research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence; mkdir -p "$EV"
M="$AUSPAC_MATLAB"
echo "chain A start $(date '+%F %T') model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"

echo "(1) LR R0 T=400 $(date '+%T')"
LR_REGIMES=R0 LR_T=400 LR_DUMP=1 "$M" -batch "run('auspac/probes/run_lr_probe.m')" > "$EV/lr_R0_q400.log" 2>&1
cp auspac/probes/lr_neutrality_report.txt "$EV/lr_R0_q400_report.txt"; cp auspac/probes/lr_transition_dump.txt "$EV/lr_R0_q400_dump.txt"
tail -1 "$EV/lr_R0_q400_report.txt"

echo "(2) LR three regimes T=200 $(date '+%T')"
LR_DUMP=1 "$M" -batch "run('auspac/probes/run_lr_probe.m')" > "$EV/lr_3reg.log" 2>&1
cp auspac/probes/lr_neutrality_report.txt "$EV/lr_3reg_report.txt"; cp auspac/probes/lr_transition_dump.txt "$EV/lr_3reg_dump.txt"
tail -1 "$EV/lr_3reg_report.txt"

echo "(3) calibrated-leg sensitivity $(date '+%T')"
"$M" -batch "run('auspac/probes/run_calibrated_leg_sensitivity.m')" > "$EV/sens.log" 2>&1
tail -1 auspac/probes/calibrated_leg_sensitivity_report.txt

echo "(4) BGP coherence $(date '+%T')"
"$M" -batch "run('auspac/probes/run_bgp_coherence_probe.m')" > "$EV/coherence.log" 2>&1
tail -1 auspac/probes/bgp_coherence_probe_report.txt
echo "chain A end $(date '+%F %T')"
