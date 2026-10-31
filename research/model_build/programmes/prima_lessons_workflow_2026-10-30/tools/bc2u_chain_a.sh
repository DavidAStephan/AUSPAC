#!/bin/zsh
# bc2u_chain_a.sh -- row BC2.U (R393, PREREG_BC2U_ROW.md), PART A, derived from rvx2_chain.sh: clone -> apply_BC2U -> syntax -> ROW SCREEN -> C1 ->
# launch trigger, then STOP WITHOUT TOUCHING THE LIVE TREE: the IRFs are read before any live apply. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/prima_lessons_workflow_2026-10-30
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=BCUL1
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/bc2u; C=$SCR/AUSPAC
EV=$P/evidence/bc2u_row; mkdir -p $EV; LOG=$EV/chain_a.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "BC2U CHAIN A: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "BC2U CHAIN A START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
# ---------------- clone
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' --exclude 'auspac_ddform*.csv' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
cp $REPO/auspac/model/consumption_joint.mod $EV/record_joint.mod; cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
python3 $P/apply_BC2U.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
# syntax: every .m the apply changed must parse (checkcode SYNER/NOPAR/PRNBR/EOFER), before any MATLAB run (RVE2 Addendum A)
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
if [ -n "$CHG" ]; then $M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('SYNTAX %s L%d %s\\n', fs{i}, e(j).line, e(j).message); end, n=n+numel(e); end, fprintf('SYNTAX CHECK: %d issue(s) in %d file(s)\\n', n, numel(fs))" > $EV/syntax.log 2>&1
  grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check (read syntax.log)"; fi
say "---- $(date '+%H:%M:%S') ROW SCREEN in the clone (S1 pilot .. S6 PF gates)"
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh BC2U > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG
grep -h "WALL 7" $C/auspac/gates/pilot_gate_report.txt | cut -c1-240 >> $LOG
cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/clone_pf_gates_report.txt 2>/dev/null
python3 $REPO/research/model_build/programmes/simulation_properties_2026-10-13/tools/decl_diff.py $EV/record_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt | head -4 >> $LOG
grep -q "ROW SCREEN BC2U: PASS" $EV/screen.log || stop "the row screen did not PASS (read screen.log)"
python3 - $EV/c1_decl_diff.txt >> $LOG 2>&1 <<'PY' || stop "C1: the declaration sets are not the prereg's"
import sys, re, ast
t = open(sys.argv[1]).read(); ok = True
for k, add, rem in [('var', {'AU_UC_H','AU_RENT_L'}, {'AU_UC_TREND'}), ('varexo', set(), {'res_AU_UC_TREND'}), ('parameters', {'au_rho_ph2','au_rho_ph3','au_uc_wedge','au_uc_ss','au_uc_fl','au_rent_rho'}, {'au_rho_uc_tr','au_theta_uc'})]:
    m = re.search(r'^C1 %s\s+record (\d+) clone (\d+) \| added (\[.*?\]) \| removed (\[.*?\])' % k, t, re.M)
    a, r = set(ast.literal_eval(m.group(3))), set(ast.literal_eval(m.group(4)))
    good = (a == add) and (r == rem); ok &= good
    print('C1 %-10s added %s removed %s -> %s' % (k, sorted(a), sorted(r), 'PASS' if good else 'FAIL'))
print('C1 BC2U: %s' % ('PASS' if ok else 'FAIL')); sys.exit(0 if ok else 1)
PY
CB=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); say "C1 PASS; clone joint blob $CB"
cp $C/auspac/probes/class_table_r0_screen.txt $EV/ 2>/dev/null
say "---- $(date '+%H:%M:%S') LAUNCH TRIGGER (record = live, clone = BC2.U)"
LD=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/tools/launchdiag
DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
( cd $REPO && $M -batch "addpath('$DYN'); dynare_config; cd('$REPO/auspac/model'); addpath('$LD'); launch_comp" > $EV/launch_record.log 2>&1 )
( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('$C/auspac/model'); addpath('$LD'); launch_comp" > $EV/launch_clone.log 2>&1 )
for f in launch_record launch_clone; do grep -q '^LC AU_YER' $EV/$f.log || stop "launch instrument INCOMPLETE ($f.log has no LC rows) -- not a measurement"; done
python3 - $EV/launch_record.log $EV/launch_clone.log $REPO/auspac/parity/rebase_calibration.txt $C/auspac/parity/rebase_calibration.txt >> $LOG 2>&1 <<'PY' || stop "LAUNCH TRIGGER fired -- STOP to the principal"
import sys, re
def lc(f):
    d = {}
    for l in open(f):
        m = re.match(r'LC (\S+)\s+(.*?)\s+\| dlog', l)
        if m: d[m.group(1)] = [float(x) for x in m.group(2).split()]
    return d
def yup(f): return float(re.search(r'^YUP=([-+0-9.eE]+)', open(f).read(), re.M).group(1))
a, b = lc(sys.argv[1]), lc(sys.argv[2]); ya, yb = yup(sys.argv[3]), yup(sys.argv[4]); ok = abs(yb) <= 2*abs(ya)
print('LAUNCH YUP record %+.6f clone %+.6f -> %s' % (ya, yb, 'ok' if ok else 'FIRES'))
for v in ['AU_YER', 'AU_HH_COR']:
    mv = [100*(bb/aa - 1) for aa, bb in zip(a[v][2:6], b[v][2:6])]   # rows lastB-1, lastB, Q1..Q5 -> Q1..Q4 = cols 2..5
    ok &= max(abs(x) for x in mv) <= 1.0
    print('LAUNCH %-9s Q1-Q4 level vs record (%%): %s' % (v, ' '.join('%+.3f' % x for x in mv)))
for v in ['AU_IB_M', 'AU_IB_NM', 'AU_M', 'AU_X']:
    if v in a and v in b: print('LAUNCH %-9s Q1-Q4 level vs record (%%): %s' % (v, ' '.join('%+.3f' % (100*(bb/aa - 1)) for aa, bb in zip(a[v][2:6], b[v][2:6]))))
print('LAUNCH TRIGGER: %s' % ('PASS' if ok else 'FIRES')); sys.exit(0 if ok else 1)
PY
say "BC2U CHAIN A END $(date '+%m-%d %H:%M:%S') -- nothing on the live tree changed; read the screen"
