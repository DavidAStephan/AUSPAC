#!/bin/zsh
# hh3_landing_chain.sh -- ROW HH3 (ruling R458, the principal 2026-11-20: "Land the passing design provisionally"). Applies the landing form
# (tools/a3/apply_HH3L.py) to the LIVE tree, asserts the two edited files are byte-identical to the ones the workspace test passed
# (evidence/a3/hh/hh3L/), then ONE light battery (auspac/run_light.sh HHL1), then the forward walls alone. The landing tail and the
# paperwork are separate. One MATLAB at a time; every leg judged by its token, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$REPO/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/hh/hh3L; TAG=HHL1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
grep -q "X_AU_HHNREF" auspac/model/apply_review_rows.m && { say "STOP: row HH3 is already in the live tree"; exit 1; }
python3 $P/tools/a3/apply_HH3L.py --root $REPO || { say "STOP: apply failed on the live tree"; exit 1; }
for f in auspac/model/apply_review_rows.m auspac/parity/auspac_baseline.m; do
  cmp -s $f $WS/$f || { say "STOP: the live $f differs from the tested workspace copy"; exit 1; }
done
say "applied; the two edited files are byte-identical to the tested ones"
say "LIGHT $TAG start"
caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { say "LIGHT BATTERY DID NOT CONVERGE -- WALLS NOT RUN"; exit 0; }
say "LIGHT OK; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); the forward walls alone"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "W3E-R WITNESS \(" $EV/${TAG}_pf_gates.txt | cut -c1-200
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
say "HH3 LANDING CHAIN END"
