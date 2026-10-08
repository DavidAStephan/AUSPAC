#!/bin/zsh
# db73_db41_postclose.sh -- after the DB1 phase close: (1) DB7.3's smoke test on the RECORD vintage (must PASS); (2) the 2022Q2 T2 re-fit in a
# scratch clone (run_origin.sh T2, kept) and the smoke test inside it (must FAIL: the bars' control); (3) the DB4.1 diagnosis material: the
# clone's block reports against the record's (which estimate moved) and the clone's no-shock price path. One MATLAB at a time.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01; M=/Applications/MATLAB_R2026a.app/bin/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/fe_db41
LOG=$DB/evidence/db4/db73_db41_chain.log; mkdir -p $DB/evidence/db4 $DB/evidence/db7; : > "$LOG"
cd "$REPO"
echo "DB7.3/DB4.1 START $(date '+%H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (1) vintage smoke on the record" >> "$LOG"
zsh auspac/run_vintage_smoke.sh >> "$LOG" 2>&1; echo "runner exit $?" >> "$LOG"; cp auspac/probes/vintage_smoke_report.txt $DB/evidence/db7/vintage_smoke_record.txt
echo "---- $(date '+%H:%M:%S') (2) the 2022Q2 T2 re-fit clone (run_origin.sh T2 2022Q2, kept)" >> "$LOG"
FE_SCRATCH=$SCR FE_KEEP=1 FE_RUNSET=db41 zsh $FE/tools/run_origin.sh T2 2022Q2 $DB/evidence/db4/t2_2022Q2 >> "$LOG" 2>&1
C=$SCR/T2_2022Q2/AUSPAC; echo "clone: $C | blob $(cd $C && git hash-object auspac/model/consumption_joint.mod 2>/dev/null)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (2b) vintage smoke in the 2022Q2 clone (the control: must FAIL)" >> "$LOG"
( cd "$C" && AUSPAC_DATA_END=2022Q2 $M -batch "addpath('$C/auspac'); addpath('$C/auspac/probes'); vintage_smoke" > $DB/evidence/db7/vintage_smoke_2022Q2.log 2>&1 )
cp $C/auspac/probes/vintage_smoke_report.txt $DB/evidence/db7/vintage_smoke_2022Q2.txt 2>/dev/null; grep -h "^V[1-4]\|^VINTAGE SMOKE\|^   AU_" $DB/evidence/db7/vintage_smoke_2022Q2.txt >> "$LOG" 2>&1
echo "---- $(date '+%H:%M:%S') (3) DB4.1 material: block-report estimates, clone vs record" >> "$LOG"
python3 - "$C" "$DB" <<'PY' >> "$LOG" 2>&1
import sys, os, re, glob
C, DB = sys.argv[1], sys.argv[2]; R = '/Users/davidstephan/Documents/AUSPAC'
out = ['<!-- DB4.1 material, written by db73_db41_postclose.sh: the 2022Q2 T2 re-fit (run_origin.sh T2 2022Q2) against the record 8234b53d3a93 -->',
       '# DB4.1 -- the post-COVID re-fit (2022Q2): which estimates moved, and the no-shock price path', '',
       '| block | line (record) | line (2022Q2 re-fit) |', '|---|---|---|']
pat = re.compile(r'^\s*(au_\w+)\s*=\s*([-+0-9.eE]+)\s*<-\s*(ESTIMATED|ported|HELD|IMPOSED|CALIBRATED)[^\n]*', re.M)
for rep in sorted(glob.glob(os.path.join(R, 'auspac/blocks/*_block_report.txt'))):
    b = os.path.basename(rep).replace('_block_report.txt', ''); cr = os.path.join(C, 'auspac/blocks', os.path.basename(rep))
    if not os.path.isfile(cr): out.append(f'| {b} | (no clone report) | |'); continue
    A = {m.group(1): (float(m.group(2)), m.group(0).strip()) for m in pat.finditer(open(rep).read())}
    Bc = {m.group(1): (float(m.group(2)), m.group(0).strip()) for m in pat.finditer(open(cr).read())}
    for k in A:
        if k in Bc and (abs(A[k][0] - Bc[k][0]) > 1e-6 * max(1, abs(A[k][0])) or ('ESTIMATED' in A[k][1]) != ('ESTIMATED' in Bc[k][1])):
            out.append(f'| {b} | {A[k][1][:110]} | {Bc[k][1][:110]} |')
sm = os.path.join(DB, 'evidence/db7/vintage_smoke_2022Q2.txt')
if os.path.isfile(sm): out += ['', '## The 2022Q2 clone no-shock path (vintage_smoke in the clone)', '```'] + open(sm).read().split('\n')[:30] + ['```']
open(os.path.join(DB, 'evidence/db4/postcovid_divergence.md'), 'w').write('\n'.join(out) + '\n'); print('wrote evidence/db4/postcovid_divergence.md with', sum(1 for l in out if l.startswith('| ') and 'block |' not in l), 'moved lines')
PY
echo "DB7.3/DB4.1 END $(date '+%H:%M:%S')" >> "$LOG"
