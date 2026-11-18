#!/bin/zsh
# a3_cal.sh -- programme A3 (2026-11-18): the two calibrations R448 puts after the audit's fixes, read on the BATCH's model as a3_ws_test.sh left it in the
# dev workspace (pilot-built; no recalibration of the launch). Not a landing; one MATLAB at a time; evidence in evidence/a3/cal/.
#   a3_cal.sh ga  <theta> [<theta> ...]   row GA's control arm (sustained +1 % of GDP of government consumption, R0) at each loading: GDP at year 25 (R435's rule: zero)
#   a3_cal.sh phr <label> <loading> [<ga_theta>]   the forward walls alone with the house-price law's rate loading set on the workspace joint; W3e host by host
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/cal; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
J=$WS/auspac/model/consumption_joint.mod; B=$WS/auspac/model/consumption_joint.mod.a3base
[ -f $B ] || cp $J $B     # the batch's joint as the workspace test left it
grep -q "X_AU_KNMREF" $B || { say "STOP: the workspace joint is not the batch's (no X_AU_KNMREF)"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
M=$1; shift
if [ $M = ga ]; then
  cp $B $J
  for TH in "$@"; do
    D=$EV/ga_$TH; mkdir -p $D
    ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS COMPARM_ONLY=fisc_1pct_sustained_endo COMPARM_REGIMES=R0 COMPARM_OUTDIR=$D COMPARM_SUFFIX=ws COMPARM_SET="au_ga_theta=$TH${A3_CAL_SET:+,$A3_CAL_SET}" caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); comparator_arms_probe_x" > $D/run.log 2>&1 )
    say "au_ga_theta $TH: GDP at years 5 / 10 / 25 $(python3 -c "
import csv
d={r['h']:r['value'] for r in csv.DictReader(open('$D/auspac_ddform_ws.csv')) if r['variable']=='gdp'}
print(d.get('19'), d.get('39'), d.get('99'))")"
  done
elif [ $M = phr ]; then
  L=$1; V=$2; TH=${3:-}
  cp $B $J
  python3 - "$J" "$V" "$TH" <<'PY'
import re, sys
p, v, th = sys.argv[1], sys.argv[2], sys.argv[3]
t = open(p, encoding='utf-8').read()
def setp(t, n, x):
    t2, k = re.subn(r'(?m)^(' + n + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + x + ';', t); assert k == 1, '%s: %d assignment lines' % (n, k); return t2
t = setp(t, 'au_alpha_ph_r', v)
if th: t = setp(t, 'au_ga_theta', th)
open(p, 'w', encoding='utf-8').write(t)
PY
  grep -n "^au_alpha_ph_r\|^au_ga_theta" $J | cut -c1-60 | tr '\n' ' '; echo
  ( cd $WS && env PF_SETUP_CACHE=1 caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates_workspace.txt
  say "forward walls (workspace, loading $V): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS \(v2|^PF GATES' $EV/${L}_pf_gates_workspace.txt | tr '\n' '|' | cut -c1-420)"
  say "W3e by host:"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
  cp $B $J
elif [ $M = pfg ]; then   # a3_cal.sh pfg <label> "<name=value,name=value,...>": the forward walls alone with those parameters set on the batch's workspace joint
  L=$1; S=${2:-}
  cp $B $J
  python3 - "$J" "$S" <<'PY'
import re, sys
p, s = sys.argv[1], sys.argv[2]
t = open(p, encoding='utf-8').read()
for kv in [x for x in s.split(',') if x.strip()]:
    n, x = kv.split('=')
    t, k = re.subn(r'(?m)^(' + re.escape(n.strip()) + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + x.strip() + ';', t); assert k == 1, '%s: %d assignment lines' % (n, k)
    print('set %s = %s' % (n.strip(), x.strip()))
open(p, 'w', encoding='utf-8').write(t)
PY
  ( cd $WS && env PF_SETUP_CACHE=1 caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates_workspace.txt
  say "forward walls (workspace; $S): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS \(v2|^PF GATES' $EV/${L}_pf_gates_workspace.txt | tr '\n' '|' | cut -c1-420)"
  grep "PE_MCE_AU_PQ_NM  \|PE_MCE_AU_HH_COR  " $EV/${L}_pf_gates_workspace.txt | cut -c1-120
  say "W3e by host:"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $9, $11, $13, $NF}'
  cp $B $J
fi
say "A3 CAL END ($M)"
