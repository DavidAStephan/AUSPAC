#!/bin/zsh
# ise1_light.sh -- programme IS batch E1 (ruling R418, register §1.-1146): rows M6(a) + M9b applied to the LIVE tree, then THE LIGHT BATTERY
# (auspac/run_light.sh, tag ISEL1): pilot, recalibration, the class table in three regimes -- the test is convergence; the IRFs are read. Then M9b's
# own read: the foreign price-level arm in R0 (m9_t0.m; the record's dump is evidence/m9_t0/t0_record.csv). A backup of auspac/ (without the
# ledger) and data/ is taken first, so a batch that does not converge is restored, not hand-reverted. Judge by the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=${IS_TAG:-ISEL1}
BK=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/ise1_backup.tgz
EV=$P/evidence/ise1_light; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "ISE1: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "ISE1 START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod)"
tar czf $BK --exclude 'auspac/ledger' auspac data || stop "backup"; say "backup $BK $(du -h $BK | cut -f1)"
python3 $P/tools/apply_M6a.py --root $REPO >> $LOG 2>&1 || stop "apply_M6a"
python3 $P/tools/apply_M9b.py --root $REPO >> $LOG 2>&1 || stop "apply_M9b"
( cd data && python3 build_industry_deflators_q.py 2>/dev/null | grep -E "C1 market|C1 total|C2|C6 market|M6\(a\)|DONE" ) >> $LOG
grep -q "INDUSTRY DEFLATORS: DONE" data/au_industry_deflators_q_report.txt || stop "the deflator build"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | cut -c1-240 >> $LOG
grep -h "prices ROW M9b\|ROW M6" auspac/ledger/logs/${TAG}_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt)"
say "---- $(date '+%H:%M:%S') M9b read: the foreign price-level arm, R0"
$M -batch "addpath('$P/tools'); m9_t0('$REPO', '$EV/t0_e1.csv')" > $EV/t0_e1.log 2>&1; grep -q "M9 T0 DUMP: DONE" $EV/t0_e1.log || stop "m9_t0"
python3 - $P/evidence/m9_t0/t0_record.csv $EV/t0_e1.csv >> $LOG 2>&1 <<'PY'
import csv, sys
def rd(f):
    R = {}
    for r in csv.DictReader(open(f)): R.setdefault(r['arm'], {})[int(r['q'])] = r
    return R
for lab, f in (('record', sys.argv[1]), ('E1', sys.argv[2])):
    R = rd(f); b, s = R['base'], R['eps_pibar_us']
    pct = lambda v, q: 100 * (float(s[q][v]) / float(b[q][v]) - 1)
    print('M9b %-6s eps_pibar_us Q200: GDP %+.4f %%, consumption %+.4f %%; Q40 GDP %+.4f %%' % (lab, pct('AU_YER', 200), pct('AU_HH_COR', 200), pct('AU_YER', 40)))
PY
say "ISE1 END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
