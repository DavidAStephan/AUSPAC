#!/bin/zsh
# sp_h2a_family_variants.sh -- R281 (PREREG_SP_H2a.md Addendum D): one deflator family on data at a time, each in a FRESH clone of the record, with its own
# downstream re-estimates (as a landing would); pilot -> recalibration -> export -> PF leg; prints the per-host W3e witness. One MATLAB at a time.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2a_fam; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2/family_variants; mkdir -p $EV; LOG=$EV/family_variants.log; : > $LOG
say() { echo "$*" >> $LOG; }
for FAM in ${(s:,:)${1:-IB,IH,X,M}}; do
  say "== family $FAM $(date +%H:%M:%S) | record blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
  rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
  rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
  rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
  for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
    [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
  done
  cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
  python3 $P/apply_SP_H2a.py --root $C/auspac --families $FAM >> $LOG 2>&1 || { say "apply FAILED"; continue; }
  python3 - $C/auspac/gates/pf_gates_auspac.m <<'PY'
import sys
f=sys.argv[1]; s=open(f).read()
a="         w3h{w3k}, w3ec(w3k), w3rho(1,w3k,1), w3rho(1,w3k,2), w3E(1,w3k,1), w3E(1,w3k,2), w3E(1,w3k,3), w3n2, w3v);\nend\n"
b=a[:-4]+"    frep('      witness %-12s dust %d/%d  E(T*) %.3e %.3e %.3e  E(T*+60) %.3e %.3e %.3e  rel move %.3e\\n', w3h{w3k}, w3dust(1,w3k), w3dust(2,w3k), squeeze(w3E(1,w3k,:)), squeeze(w3E(2,w3k,:)), max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))));\nend\n"
assert s.count(a)==1; open(f,'w').write(s.replace(a,b))
PY
  ( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/fam_${FAM}_pilot.log 2>&1 )
  grep -q "PILOT: ABORTED" $EV/fam_${FAM}_pilot.log && { grep -A3 "PILOT: ABORTED" $EV/fam_${FAM}_pilot.log | head -5 >> $LOG; continue; }
  grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG
  python3 - $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod <<'PY' >> $LOG
import re, sys
a = dict(re.findall(r'(?m)^(\w+) = ([^;]+);', open(sys.argv[1]).read())); b = dict(re.findall(r'(?m)^(\w+) = ([^;]+);', open(sys.argv[2]).read()))
for k in a:
    if k in b and not k.startswith('h_pac'):
        try:
            x, y = float(a[k]), float(b[k])
            if abs(y - x) > 1e-6 * max(abs(x), 1e-9): print(f'  moved {k:24s} {x:+.6g} -> {y:+.6g}')
        except ValueError: pass
PY
  ( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/fam_${FAM}_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py | tail -1 | cut -c1-140 ) >> $LOG
  ( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/fam_${FAM}_export.log 2>&1 )
  ( cd $C && env PF2_TIER=landing HYB_TIER=landing PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_battery.m')" > $EV/fam_${FAM}_pf.log 2>&1 )
  grep -h "witness AU_\|W3E-R WITNESS\|^PF GATES\|^HYB PARITY" $C/auspac/gates/pf_gates_auspac_report.txt $C/auspac/parity/hyb_monetary_irf_report.txt 2>/dev/null | cut -c1-200 >> $LOG
  say "== end $FAM $(date +%H:%M:%S)"
done
say "FAMILY VARIANTS END $(date +%H:%M:%S)"
