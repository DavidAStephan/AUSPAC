#!/bin/zsh
# pg_ws_test.sh -- ROW PG's LANDING FORM (tools/a3/apply_PG.py; the principal 2026-11-21, re-opening R110) tested in the dev workspace before it
# touches the live tree. Nothing in the live tree is written but evidence (evidence/a3/pg/).
#   (1) apply in the workspace, checkcode prices.m, the workspace pilot, the joint diff and hash
#   (2) NULL: the switch at 0 -> the dev panel against the record's (must read 0 sign, 0 move: the switch at zero is the model before the row)
#   (3) the landing form (switch 1) -> the dev panel against the record's and against the Tier D prototype's (dev_patch_pg_eff.py)
#   (4) the no-shock share path rebuilt on the landing form, then the growth of every deflator over Q300 to Q400 (sdn_trend_probe.m)
#   (5) the R0 long-run rows on eighteen arms against the record's
# One MATLAB at a time; every leg judged by its token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/pg; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
PROTO=${PG_PROTO:?the Tier D prototype panel csv}; [ -s $PROTO ] || { say "STOP: no prototype panel at $PROTO"; exit 1; }
cp $PROTO $EV/PROTO.csv
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod; REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv; [ -s $RCSV ] || { say "STOP: no record panel for $REC in devcache"; exit 1; }
python3 $P/tools/a3/apply_PG.py --root $WS > $EV/apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/apply.txt; exit 1; }
$AUSPAC_MATLAB -batch "r = checkcode('$WS/auspac/blocks/prices.m'); m = {r.message}; e = m(contains(m, {'parse', 'Parse', 'invalid', 'Invalid', 'terminated', 'unbalanced', 'Unbalanced'})); fprintf('CHECKCODE: %d messages, %d parse-class\n', numel(m), numel(e)); for k = 1:numel(e), disp(e{k}); end" > $EV/checkcode.txt 2>&1
say "$(grep CHECKCODE $EV/checkcode.txt)"; grep -q "CHECKCODE: [0-9]* messages, 0 parse-class" $EV/checkcode.txt || { say "STOP: a parse-class message"; cat $EV/checkcode.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "au_pg_eff_on" $J || { say "STOP: the workspace joint does not carry the row"; grep -n "rror\|assert" $EV/pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -q "PILOT: ABORTED" $EV/pilot.log && { say "STOP: the pilot aborted"; grep -n "rror\|assert\|FIRED" $EV/pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "ROW PG" $WS/auspac/blocks/prices_block_report.txt | cut -c1-520
grep -h "ROW SP.H2b: non-market" $EV/pilot.log | sort -u | cut -c1-220
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/joint_diff.txt
say "joint diff: $(grep -c '^[<>]' $EV/joint_diff.txt) changed lines; candidate joint $(git hash-object $J | cut -c1-12)"; grep '^[<>]' $EV/joint_diff.txt | cut -c1-230
B=$J.pg; cp $J $B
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
SETJ "au_pg_eff_on=0"
say "NULL (switch 0): panel $(PANEL $EV/NULL.csv) done | vs record: $(python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/NULL.csv | tail -1)"
SETJ ""
say "LANDING FORM: panel $(PANEL $EV/LAND.csv) done | vs record: $(python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/LAND.csv | tail -1)"
python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/LAND.csv > $EV/LAND_vs_record.txt 2>&1; grep -E 'SIGN|MOVE' $EV/LAND_vs_record.txt | head -30 | cut -c1-200
say "LANDING FORM vs the Tier D prototype: $(python3 $WS/auspac/aux/dev_panel_diff.py $EV/PROTO.csv $EV/LAND.csv | tail -1)"
( cd $WS/auspac/model && SDN_T=400 caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; r=fileparts(pwd); addpath(r); addpath([r '/parity']); addpath([r '/probes']); sdn_share_path" > $EV/LAND_sdn_path.log 2>&1 )
say "share path on the landing form: $(grep -c 'SDN SHARE PATH: DONE' $WS/auspac/parity/sdn_share_path.txt) done, $(grep '^passes=' $WS/auspac/parity/sdn_share_path.txt)"
( cd $WS/auspac/model && SD_OUT=$EV/LAND_sdn_trend_T400.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$P/tools/a3'); addpath('$AUSPAC_DYNARE'); sdn_trend_probe" > $EV/LAND_sdn_trend_T400.log 2>&1 )
say "deflator growth on the landing form: $(grep -c 'SDN TREND PROBE: DONE' $EV/LAND_sdn_trend_T400.txt) done"; sed -n '/^(1)/,/AU_SDN_S/p;/^(2)/,/^imports/p' $EV/LAND_sdn_trend_T400.txt | cut -c1-120
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
( cd $WS && MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh PGLAND > $EV/LAND_lr_mini.log 2>&1 ); cp $WS/auspac/probes/lr_neutrality_report.txt $EV/LAND_lr_R0_report.txt
say "LANDING FORM R0 long-run rows: $(grep -h 'LR NEUTRALITY PROBE' $EV/LAND_lr_R0_report.txt | tail -1 | cut -c1-170)"
python3 - $P/evidence/a3/landing/HHF2_lr_report.txt $EV/PG18_eff_lr.txt $EV/LAND_lr_R0_report.txt <<'PY'
import sys
def rows(f):
    d = {}
    for l in open(f, encoding='utf-8'):
        if l.lstrip().startswith('LRROW') and '| R0 ' in l:
            c = [x.strip() for x in l.split('|')]; d[(c[1], c[2], c[4])] = (c[-1].split()[0], c[-2])
    return d
r, n, l = (rows(f) for f in sys.argv[1:4]); bad = lambda s: s in ('FAIL', 'MOVING')
print('  R0 wall rows failing: record (HHF2) %d, Tier D prototype %d, landing form %d' % tuple(sum(bad(v[0]) for v in d.values()) for d in (r, n, l)))
for nm, d in (('record', r), ('Tier D prototype', n)):
    ch = [(k, d[k], l[k]) for k in l if k in d and d[k][0] != l[k][0]]
    print('  rows whose status differs from the %s: %d' % (nm, len(ch)))
    for k, x, y in sorted(ch): print('   %-4s %-14s %-22s %-10s -> %-10s | at Q(T): %s -> %s' % (k[0], k[1], k[2], x[0], y[0], x[1], y[1]))
PY
say "PG WS TEST END"
