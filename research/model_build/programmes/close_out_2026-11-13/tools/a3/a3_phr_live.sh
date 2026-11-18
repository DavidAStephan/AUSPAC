#!/bin/zsh
# a3_phr_live.sh <loading> [<loading> ...] -- programme A3 (2026-11-18), R448 item 2: the house-price law's rate loading (au_alpha_ph_r) searched on the
# LANDED model. For each value the LIVE joint (the record, with its fresh launch calibration as the dev workspace last synced it) is copied into the dev
# workspace, the loading is set on that copy, and the forward walls run alone there (run_pf_gates_only.m). Read: W1, W2, W3e host by host, the witness.
# A read, not a landing: the live tree is not touched; the workspace joint is put back to the live joint at the end. One MATLAB at a time.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/cal; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
J=$WS/auspac/model/consumption_joint.mod; LJ=$LIVE/auspac/model/consumption_joint.mod
for F in parity/auspac_baseline.m probes/unconditional_close_report.txt; do cmp -s $LIVE/auspac/$F $WS/auspac/$F || { say "STOP: the workspace's $F is not the live tree's"; exit 1; }; done
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
for V in "$@"; do
  L=PHR_live_${V#-}; cp $LJ $J
  python3 - "$J" "$V" <<'PY'
import re, sys
p, v = sys.argv[1], sys.argv[2]
t = open(p, encoding='utf-8').read()
t, k = re.subn(r'(?m)^(au_alpha_ph_r\s*=\s*)[^;]+;', lambda m: m.group(1) + v + ';', t); assert k == 1, 'au_alpha_ph_r: %d assignment lines' % k
open(p, 'w', encoding='utf-8').write(t)
PY
  say "loading $V on the live joint $(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12): $(grep -n '^au_alpha_ph_r' $J | cut -c1-60)"
  ( cd $WS && env PF_SETUP_CACHE=1 caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates_workspace.txt
  say "forward walls (workspace, loading $V): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS \(v2|^PF GATES' $EV/${L}_pf_gates_workspace.txt | tr '\n' '|' | cut -c1-420)"
  grep "PE_MCE_AU_PQ_NM  \|PE_MCE_AU_HH_COR  " $EV/${L}_pf_gates_workspace.txt | cut -c1-120
  say "W3e by host:"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
  grep -c "STALE" $EV/${L}_pfg.log | sed 's/^/    STALE lines in the log: /'
done
cp $LJ $J
say "A3 PHR END"
