#!/bin/zsh
# a3_cand.sh <label> "<name=value,...>" [ga-loadings...] -- programme A3 (2026-11-18): a CANDIDATE read in the dev workspace on the pilot-built batch joint
# a3_ws_test.sh left there (kept as consumption_joint.mod.a3base by a3_cal.sh). The parameters are set on a copy of that joint, then: the forward walls
# alone (W1, W2, W3e host by host, the witness under R452), the R0 + MCE panel against the cached record panel, the R0 long-run mini on eleven arms, and
# row GA's control at each loading given. The base joint is put back at the end. A read, not a landing; the launch calibration is the landed model's.
set -u
L=${1:?label}; S=${2:-}; shift; [ $# -gt 0 ] && shift
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/cal; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
J=$WS/auspac/model/consumption_joint.mod; B=$WS/auspac/model/consumption_joint.mod.a3base
[ -f $B ] || { say "STOP: no base joint in the workspace"; exit 1; }
grep -q "X_AU_KNMREF" $B || { say "STOP: the base joint is not the investment batch's"; exit 1; }
REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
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
say "forward walls (workspace; $S; run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates_workspace.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS|^PF GATES' $EV/${L}_pf_gates_workspace.txt | tr '\n' '|' | cut -c1-700)"
grep "PE_MCE_AU_PQ_NM  \|PE_MCE_AU_HH_COR  " $EV/${L}_pf_gates_workspace.txt | cut -c1-120
say "W3e by host:"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
rm -f $EV/${L}_paths_R0_MCE.txt
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/${L}_R0_MCE_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    DEV_PATHS=$EV/${L}_paths_R0_MCE.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/${L}_panel.log 2>&1 )
say "panel: $(grep -c 'DEV PANEL: DONE' $EV/${L}_panel.log) done"
python3 $WS/auspac/aux/dev_panel_diff.py $WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv $EV/${L}_R0_MCE_panel.csv > $EV/${L}_panel_diff.txt 2>&1; say "$(tail -1 $EV/${L}_panel_diff.txt)"
grep -E "eps_i +(gdp_pct|consumption_pct|business_investment_pct|dwelling_investment_pct|cpi_inflation_yy_pp|unemployment_rate_pp) " $EV/${L}_panel_diff.txt | cut -c1-120
( cd $WS && MINI_REGIMES=R0 MINI_ARMS=eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar,eps_eff_wdr,eps_s,eps_pibar_perm,eps_tot_perm,eps_i,eps_g caffeinate -dims zsh auspac/run_mini.sh A3CAND_${L} > $EV/${L}_lr_mini.log 2>&1 )
cp $WS/auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_R0_report.txt 2>/dev/null
say "R0 long-run mini: $(grep -h 'LR NEUTRALITY PROBE' $EV/${L}_lr_mini.log | tail -1 | cut -c1-170)"; grep -hE "FAIL" $EV/${L}_lr_mini.log | grep "Q(T)" | grep "req" | sort -u | cut -c1-160
for TH in "$@"; do
  D=$EV/${L}_ga_$TH; mkdir -p $D
  ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS COMPARM_ONLY=fisc_1pct_sustained_endo COMPARM_REGIMES=R0 COMPARM_OUTDIR=$D COMPARM_SUFFIX=ws COMPARM_SET="au_ga_theta=$TH" caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); comparator_arms_probe_x" > $D/run.log 2>&1 )
  say "row GA's control, loading $TH: GDP at years 5 / 10 / 25 $(python3 -c "
import csv
d={r['h']:r['value'] for r in csv.DictReader(open('$D/auspac_ddform_ws.csv')) if r['variable']=='gdp'}
print(d.get('19'), d.get('39'), d.get('99'))")"
done
cp $B $J
say "A3 CAND END ($L)"
