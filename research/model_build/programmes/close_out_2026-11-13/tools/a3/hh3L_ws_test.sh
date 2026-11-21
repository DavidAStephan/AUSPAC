#!/bin/zsh
# hh3L_ws_test.sh -- ROW HH3's LANDING FORM (tools/a3/apply_HH3L.py; ruling R458, the principal 2026-11-20) tested in the dev workspace before
# it touches the live tree. Nothing in the live tree is written but evidence (evidence/a3/hh/hh3L/).
#   (1) apply in the workspace, checkcode the two edited .m files, the workspace pilot, the joint diff and hash
#   (2) NULL: both switches 0 -> the dev panel against the record's (must read 0 sign, 0 move: the switches at zero are the model before the row)
#   (3) the landing form (switches 1, 0.0095 x 3) -> the dev panel against the record's AND against the tested prototype's NPLOW panel
#   (4) the no-shock path, switches on against off (gap form: must not move)
#   (5) the R0 long-run rows on eighteen arms against the prototype's NPLOW rows
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/hh/hh3L; V2=$P/evidence/a3/hh/hh3v2; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod; REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv; [ -s $RCSV ] || { say "STOP: no record panel for $REC in devcache"; exit 1; }
python3 $P/tools/a3/apply_HH3L.py --root $WS > $EV/apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/apply.txt; exit 1; }
$AUSPAC_MATLAB -batch "r = [checkcode('$WS/auspac/model/apply_review_rows.m'); checkcode('$WS/auspac/parity/auspac_baseline.m')]; m = {r.message}; e = m(contains(m, {'parse', 'Parse', 'invalid', 'Invalid', 'terminated', 'unbalanced', 'Unbalanced'})); fprintf('CHECKCODE: %d messages, %d parse-class\n', numel(m), numel(e)); fprintf('  %s\n', e{:});" > $EV/checkcode.txt 2>&1
say "$(grep CHECKCODE $EV/checkcode.txt)"; grep -q "CHECKCODE: [0-9]* messages, 0 parse-class" $EV/checkcode.txt || { say "STOP: a parse-class message"; cat $EV/checkcode.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "X_AU_HHWREF" $J || { say "STOP: the workspace joint does not carry the row"; grep -n "rror\|assert" $EV/pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "ROW HH3" $EV/pilot.log | sort -u | cut -c1-220
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/joint_diff.txt
say "joint diff: $(grep -c '^[<>]' $EV/joint_diff.txt) changed lines; candidate joint $(git hash-object $J | cut -c1-12)"
B=$J.hh3L; cp $J $B
SETJ() { cp $B $J; [ -z "$1" ] && return; python3 - "$J" "$1" <<'PY'
import re, sys
p, s = sys.argv[1], sys.argv[2]; t = open(p, encoding='utf-8').read()
for kv in [x for x in s.split(',') if x.strip()]:
    n, x = kv.split('='); t, k = re.subn(r'(?m)^(' + re.escape(n.strip()) + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + x.strip() + ';', t); assert k == 1, '%s: %d assignment lines' % (n, k)
open(p, 'w', encoding='utf-8').write(t)
PY
}
PANEL() { ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$1 DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > ${1%.csv}.log 2>&1 ); grep -c "DEV PANEL: DONE" ${1%.csv}.log; }
SETJ "au_hh3_on=0,au_hh_np=0"
say "NULL (switches 0): panel $(PANEL $EV/NULL.csv) done | vs record: $(python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/NULL.csv | tail -1)"
SETJ ""
say "LANDING FORM: panel $(PANEL $EV/LAND.csv) done | vs record: $(python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/LAND.csv | tail -1)"
say "LANDING FORM vs the prototype NPLOW: $(python3 $WS/auspac/aux/dev_panel_diff.py $V2/NPLOW.csv $EV/LAND.csv | tail -1)"
python3 - $V2/NPLOW.csv $EV/LAND.csv <<'PY'
import csv, sys
def rd(f):
    d = {}
    for r in csv.DictReader(open(f)):
        try: d[(r['regime'], r['cert'], r['arm'], r['leg'])] = float(r['val'])
        except (ValueError, TypeError): pass
    return d
a, b = rd(sys.argv[1]), rd(sys.argv[2]); ks = [k for k in a if k in b]
m = max((abs(a[k] - b[k]), k) for k in ks) if ks else (float('nan'), None)
print('  largest cell difference, landing form vs NPLOW: %.3g at %s (%d cells)' % (m[0], m[1], len(ks)))
PY
python3 $P/tools/a3/hh_options_table.py $RCSV NPLOW=$V2/NPLOW.csv LAND=$EV/LAND.csv > $EV/HH3L_TABLE.txt 2>&1; cat $EV/HH3L_TABLE.txt
NDV="AU_HH_COR,AU_YER,AU_HH_TARGET,AU_YH_DIS_REP,AU_YH_RATIO,AU_NFA_GDP,AU_S_GAP,AU_PI_AU,AU_U_GAP,AU_WEALTH_GAP"
ND() { ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS ND_T=200 ND_VARS=$NDV ND_OUT=$EV/noshock_$1.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/noshock_$1.log 2>&1 ); }
SETJ "au_hh3_on=0,au_hh_np=0"; ND off; SETJ ""; ND on
say "no-shock path, switches on against off (largest relative difference per variable): $(python3 - <<PY
a=[l.split() for l in open('$EV/noshock_on.txt') if l.strip() and not l.startswith('#')]; b=[l.split() for l in open('$EV/noshock_off.txt') if l.strip() and not l.startswith('#')]
out=[]
for x,y in zip(a,b):
    try: m=max(abs(float(p)-float(q))/max(1.0,abs(float(q))) for p,q in zip(x[1:],y[1:]))
    except ValueError: continue
    out.append('%s %.1e' % (x[0],m))
print('; '.join(out))
PY
)"
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS TP_OUT=$EV/term_probe.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools/a3'); hh3_term_probe" > $EV/term_probe.log 2>&1 )
say "each switched term on the no-shock path (object less reference; must be 0): $(grep -c 'TERM PROBE: DONE' $EV/term_probe.log) done"; cat $EV/term_probe.txt
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
( cd $WS && MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh HH3LAND > $EV/LAND_lr_mini.log 2>&1 ); cp $WS/auspac/probes/lr_neutrality_report.txt $EV/LAND_lr_R0_report.txt
say "LANDING FORM R0 long-run rows: $(grep -h 'LR NEUTRALITY PROBE' $EV/LAND_lr_R0_report.txt | tail -1 | cut -c1-170)"
python3 - $LIVE/auspac/probes/lr_neutrality_report.txt $V2/NPLOW_lr_R0_report.txt $EV/LAND_lr_R0_report.txt <<'PY'
import sys
def rows(f):
    d = {}
    for l in open(f, encoding='utf-8'):
        if l.lstrip().startswith('LRROW') and '| R0 ' in l:
            c = [x.strip() for x in l.split('|')]; d[(c[1], c[2], c[4])] = (c[-1].split()[0], c[-2])
    return d
r, n, l = (rows(f) for f in sys.argv[1:4]); bad = lambda s: s in ('FAIL', 'MOVING')
print('  R0 wall rows failing: record %d, NPLOW %d, landing form %d' % tuple(sum(bad(v[0]) for v in d.values()) for d in (r, n, l)))
ch = [(k, n[k], l[k]) for k in l if k in n and n[k][0] != l[k][0]]
print('  rows whose status differs from NPLOW: %d' % len(ch))
for k, x, y in sorted(ch): print('   %-4s %-14s %-22s %-10s -> %-10s | at Q(T): %s -> %s' % (k[0], k[1], k[2], x[0], y[0], x[1], y[1]))
PY
say "HH3L WS TEST END"
