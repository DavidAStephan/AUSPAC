#!/bin/zsh
# hh3v2_ws_test.sh -- V2 of the prototype (apply_HH3.py docstring); the household framework review: THE STOCK-FLOW DESIGN BUILT AS A PROTOTYPE in the dev workspace (tools/a3/apply_HH3.py) and read
# against the record (the principal, 2026-11-19: "transfers first then test the others"). Nothing in the live tree is written but evidence.
#   (0) the record's R0 + MCE dev panel on the live joint            (1) apply_HH3.py in the workspace, the workspace pilot, the joint diff
#   (2) the no-shock path with the stocks switch on against off (au_hh_np has no reference: not tested here)        (3) the reporting objects after +100 bp and a commodity rise (R0)
#   (4) variants, each the dev panel against the record:
#         ACC    both switches off: the account and the stocks as reporting objects (the "accounting only" path; must read 0 moves)
#         S1     the target reads the three stocks at about today's wealth sensitivity (1 cent a year per dollar on each)
#         S35    the target reads the stocks at the proposed propensities (0.035 on net financial wealth, 0.024 on housing)
#         FULL   S35 + non-property income in the target                (the design)
#         FULLR  FULL + the direct real-rate term at 0.20 % per point
#         MUE    FULL with 0.15 on liquid assets net of debt            (the Muellbauer value the data here reject; for size)
#   (5) FULL: the forward walls alone and the R0 long-run rows on eighteen arms against the record's.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/hh/hh3v2; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod; REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12); mkdir -p $WS/devcache
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
PANEL() { ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$1 DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > ${1%.csv}.log 2>&1 ); grep -c "DEV PANEL: DONE" ${1%.csv}.log; }
RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv
[ -s $RCSV ] || say "record panel on the live joint $REC: $(PANEL $RCSV) done"
cp $RCSV $EV/record_panel.csv
python3 $P/tools/a3/apply_HH3.py --root $WS > $EV/apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/apply.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "AU_HH_NLA" $J || { say "STOP: the workspace joint does not carry the row"; grep -n "rror\|assert" $EV/pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "ROW HH3" $EV/pilot.log | sort -u | cut -c1-200
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/joint_diff.txt; say "joint diff: $(grep -c '^[<>]' $EV/joint_diff.txt) changed lines"
B=$J.hh3base; cp $J $B
SETJ() { cp $B $J; python3 - "$J" "$1" <<'PY'
import re, sys
p, s = sys.argv[1], sys.argv[2]; t = open(p, encoding='utf-8').read()
for kv in [x for x in s.split(',') if x.strip()]:
    n, x = kv.split('='); t, k = re.subn(r'(?m)^(' + re.escape(n.strip()) + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + x.strip() + ';', t); assert k == 1, '%s: %d assignment lines' % (n, k)
open(p, 'w', encoding='utf-8').write(t)
PY
}
FULLS="au_hh3_on=1,au_hh_np=1"
NDV="AU_HH_COR,AU_YER,AU_HH_TARGET,AU_YH_RATIO,AU_NFA_GDP,AU_S_GAP,AU_PI_AU,AU_U_GAP,AU_HH_NLA,AU_HH_IFA,AU_HH_HA"
ND() { ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS ND_T=200 ND_VARS=$NDV ND_OUT=$EV/noshock_$1.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/noshock_$1.log 2>&1 ); }
SETJ ""; ND off; SETJ "au_hh3_on=1"; ND on
say "no-shock path, the stocks switch on against off (au_hh_np has no reference: not tested here): $(python3 - <<PY
a=[l.split() for l in open('$EV/noshock_on.txt') if l.strip() and not l.startswith('#')]; b=[l.split() for l in open('$EV/noshock_off.txt') if l.strip() and not l.startswith('#')]
out=[]
for x,y in zip(a,b):
    try: m=max(abs(float(p)-float(q))/max(1.0,abs(float(q))) for p,q in zip(x[1:],y[1:]))
    except ValueError: continue
    out.append('%s %.1e' % (x[0],m))
print('; '.join(out))
PY
)"
SETJ ""
( cd $WS/auspac/model && env RD_OUT=$EV/reads_account.csv RD_IMPULSES=$LIVE/auspac/probes/class_table_report.txt RD_CERTS=eps_i,eps_tot_perm,eps_tp RD_VARS=AU_HH_YNP,AU_HH_NLF,AU_HH_IFT,AU_HH_NLA,AU_HH_IFA,AU_HH_HA,AU_WEALTH_GAP,AU_HH_COR RD_REGIMES=R0 RD_RT=200 RD_MT=100 RD_ALLQ= RD_SETS=base \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools/a3'); addpath('../probes'); a3_reads" > $EV/reads_account.log 2>&1 )
say "account reads: $(grep -c 'A3 READS: DONE' $EV/reads_account.log) done"
ARGS=()
VAR() { SETJ "$2"; say "variant $1 ($2): panel $(PANEL $EV/$1.csv) done | $(python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/$1.csv | tail -1)"; ARGS+=("$1=$EV/$1.csv"); }
VAR ACC ""
VAR S1 "au_hh3_on=1,au_hh_gn=0.0095,au_hh_gi=0.0095,au_hh_gh=0.0095"
VAR S35 "au_hh3_on=1"
VAR FULL "$FULLS"
VAR FULLR "$FULLS,au_c_tw_i=-0.008,au_c_tw_pi=0.008,au_c_tw_i_live=-0.008,au_c_tw_pi_live=0.008"
VAR MUE "$FULLS,au_hh_gn=0.15"
python3 $P/tools/a3/hh_options_table.py $EV/record_panel.csv $ARGS > $EV/HH3_TABLE.txt 2>&1; cat $EV/HH3_TABLE.txt
SETJ "$FULLS"
( cd $WS && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/FULL_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/FULL_pf_gates.txt
say "FULL forward walls (run stamp $(grep -m1 'run stamp' $EV/FULL_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|^PF GATES' $EV/FULL_pf_gates.txt | tr '\n' '|' | cut -c1-300)"
grep -E "W3E-R WITNESS \(" $EV/FULL_pf_gates.txt | cut -c1-200
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/FULL_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
( cd $WS && MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh HH3V2FULL > $EV/FULL_lr_mini.log 2>&1 ); cp $WS/auspac/probes/lr_neutrality_report.txt $EV/FULL_lr_R0_report.txt 2>/dev/null
say "FULL R0 long-run rows: $(grep -h 'LR NEUTRALITY PROBE' $EV/FULL_lr_R0_report.txt | tail -1 | cut -c1-170)"
python3 - $LIVE/auspac/probes/lr_neutrality_report.txt $EV/FULL_lr_R0_report.txt <<'PY'
import sys
def rows(f):
    d = {}
    for l in open(f, encoding='utf-8'):
        if l.lstrip().startswith('LRROW') and '| R0 ' in l:
            c = [x.strip() for x in l.split('|')]; d[(c[1], c[2], c[4])] = (c[-1].split()[0], c[6], c[-2])
    return d
a, b = rows(sys.argv[1]), rows(sys.argv[2]); bad = lambda s: s in ('FAIL', 'MOVING')
ch = [(k, a[k], b[k]) for k in b if k in a and a[k][0] != b[k][0] and a[k][0] != 'REPORT']
print('  R0 wall rows failing (FAIL or MOVING): record %d, FULL %d | rows whose status changed: %d' % (sum(bad(v[0]) for v in a.values()), sum(bad(v[0]) for v in b.values()), len(ch)))
for k, x, y in sorted(ch, key=lambda z: (z[0][1], z[0][0])): print('   %-4s %-14s %-22s target %-10s %-10s -> %-10s | at Q(T): %s -> %s' % (k[0], k[1], k[2], x[1], x[0], y[0], x[2], y[2]))
PY
say "HH3 V2 WS TEST END"
