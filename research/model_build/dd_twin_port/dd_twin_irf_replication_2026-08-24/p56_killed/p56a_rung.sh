#!/bin/zsh
# PROBE P56A rung runner. Usage: p56a_rung.sh N1|N2|N3|N4
# Edits dd_twin/model/consumption_joint.mod (the ONLY source the equivalence battery reads),
# runs run_equivalence_battery, copies the report to p56_killed/, restores the joint byte-for-byte.
set -e
R=$1
REPO=/Users/davidstephan/Documents/AUSPAC
J=$REPO/dd_twin/model/consumption_joint.mod
K=$REPO/research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/p56_killed
M=/Applications/MATLAB_R2026a.app/bin/matlab
cd $REPO
cp $J $J.p56ref
python3 - "$R" "$J" <<'EOF'
import sys,re
r,j=sys.argv[1],sys.argv[2]; s=open(j).read(); n0=s
NET='-AU_PIBAR*au_pq_ulc_sr/100'
if r in ('N1','N2'):
    assert s.count(NET)==1; s=s.replace(NET,'')
if r=='N2':
    s2=re.sub(r'^au_pq_ulc_sr = 0\.3488;$','au_pq_ulc_sr = -0.02279324834204242;',s,flags=re.M); assert s2!=s; s=s2
if r=='N3':
    s2=re.sub(r'^au_ecm_pac_pq = 0\.2577;$','au_ecm_pac_pq = 0.04908830854854945;',s,flags=re.M); assert s2!=s; s=s2
if r=='N5':
    s2=re.sub(r'^au_pq_ygap_sr = -0\.001303602058319039;$','au_pq_ygap_sr = 0;',s,flags=re.M); assert s2!=s; s=s2
    s2=re.sub(r'^au_pq_uck_sr = 0\.001878;$','au_pq_uck_sr = 0;',s,flags=re.M); assert s2!=s; s=s2
if r=='N4':
    assert s==n0
open(j,'w').write(s); print('rung',r,'edited; changed =',s!=n0)
EOF
$M -batch "run('dd_twin/parity/run_equivalence_battery.m')" > dd_twin/p56a_$R.log 2>&1 || true
sleep 5
cp dd_twin/parity/equivalence_report.txt $K/equivalence_$R.txt; cp dd_twin/parity/equivalence_legs.csv $K/equivalence_legs_$R.csv
cp $J.p56ref $J; rm $J.p56ref
echo "RUNG $R DONE: $(tail -1 $K/equivalence_$R.txt)"
echo "joint restored: $(git hash-object $J)"
