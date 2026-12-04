#!/bin/zsh
# runs/land_oe.sh -- programme OB (register 1.-1238/-1240), LAND batch OE in the LIVE tree, on batch BV's record (RULINGS_MEMO.md section 4.2;
# ruling R503, the principal 2026-12-04: "go with option 1 for imports" = OE1 form (c) rule A; R504: OE2 lands nothing).
#   O0 preconditions: 'LAND BV: DONE' in evidence/LAND_BV.log; the live joint = batch BV's landed joint; no MATLAB; AC; an unused tag; Check RC PASS
#   O1 the record's OE1 reads in the WORKSPACE (synced from the live tree, byte-identical on the record files): oe1_identity record mode, oe1_noshock
#   O2 the LIVE edits: apply_OE1c.py --date <P1's dateA> (never typed); apply_OE3_labels.py --stage labels; checkcode imports.m and apply_review_rows.m
#   O3 the pilot (live): ABORTED / gate / imports report rewritten; the four imports values reproduce OE1-W1's (1e-9; the imports block reads no
#      belief state, QUEUE.md:403-404); apply_OE1c.py --post
#   O4 K8 identity, candidate mode, BEFORE the recalibration (live tree, the record's YUP/NADD/MUP)
#   O5 run_light.sh $TAG with LIGHT_PILOT_REUSE=<O3's pilot log> (export, recalibration + Check RC, class table R0/MCE/HY, check_three_regime)
#   O6 K5: oe1_noshock on the recalibrated live model against O1's record file (oe1_k5.py)
#   O7 the forward walls; the eighteen R0 long-run arms at Q200 and Q400; lr_diff against batch BV's (OBBVL1) reports
#   O8 apply_OE3_labels.py --stage pin (FRESH object after run_light's export leg)
# Usage: zsh research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/land_oe.sh   (log evidence/LAND_OE.log; last line the token)
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; EV=$P/evidence; B1=$P/build/OE1
TAG=${LAND_TAG:-OBOEL1}; BVTAG=OBBVL1; LOG=$EV/LAND_OE.log; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
cd $REPO || exit 1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" | tee -a $LOG; }
stop() { say "STOP: $*"; say "LAND OE: STOPPED"; exit 0; }
jh() { git hash-object auspac/model/consumption_joint.mod | cut -c1-12; }
unset AUSPAC_ROOT AUSPAC_REBASE_WINDOW AUSPAC_RES_DECAY AUSPAC_REBASE_SET AUSPAC_REBASE_YUP AUSPAC_REBASE_NADD AUSPAC_REBASE_MUP AUSPAC_RES_CARRY
source auspac/aux/auspac_env.sh
ML="addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$B1')"
say "LAND OE start | tag $TAG | joint $(jh) | $(pmset -g batt | head -1)"
# ---- O0
grep -q "LAND BV: DONE" $EV/LAND_BV.log || stop "batch BV has no 'LAND BV: DONE'"
BVJ=$(grep -h "L4 CONVERGES; joint" $EV/LAND_BV.log | tail -1 | sed -E 's/.*joint ([0-9a-f]{12}).*/\1/')
[ -n "$BVJ" ] && [ "$(jh)" = "$BVJ" ] || stop "the live joint $(jh) is not batch BV's landed joint '${BVJ:-?}'"
pgrep -f 'MATLAB_R20[2]6a' > /dev/null && stop "a MATLAB is running"
pgrep -f 'run_dev[.]sh' > /dev/null && stop "a run_dev.sh is running"
pmset -g batt | head -1 | grep -q "AC Power" || stop "not on AC power"
git ls-files auspac/ledger | grep -q "^auspac/ledger/$TAG\." && stop "tag $TAG is tracked"; [ -e auspac/ledger/$TAG.done ] && stop "auspac/ledger/$TAG.done exists"
python3 auspac/aux/check_rebase_calibration.py > $EV/LAND_OE_rc_record.txt 2>&1; grep -q "CHECK RC: PASS" $EV/LAND_OE_rc_record.txt || stop "Check RC on batch BV's record: $(tail -1 $EV/LAND_OE_rc_record.txt)"
TOK=$(grep -h '^OE1 PROBE: DONE' $EV/OE1_probe.txt | tail -1); DATE=$(echo "$TOK" | tr ' ' '\n' | grep '^dateA=' | cut -d= -f2)
[[ "$DATE" =~ '^(19|20)[0-9][0-9]Q[1-4]$' ]] || stop "dateA did not parse from P1's token"
CAL=$REPO/auspac/parity/rebase_calibration.txt
YUP=$(grep '^YUP=' $CAL | cut -d= -f2); NADD=$(grep '^NADD=' $CAL | cut -d= -f2); MUP=$(grep '^MUP=' $CAL | cut -d= -f2)
[ -n "$YUP" ] && [ -n "$NADD" ] && [ -n "$MUP" ] || stop "YUP/NADD/MUP did not read from $CAL"
say "O0 record $BVJ (batch BV), Check RC PASS, step date $DATE (P1's dateA), YUP $YUP NADD $NADD MUP $MUP"
# ---- O1 the record's reads in the workspace
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
for f in auspac/model/consumption_joint.mod auspac/data/dbase_updated.mat auspac/parity/auspac_baseline.m auspac/parity/rebase_calibration.txt auspac/blocks/imports.m auspac/blocks/imports.mod; do
  cmp -s $REPO/$f $WS/$f || stop "the workspace $f is not byte-identical to the live tree after the sync"
done
inws() { ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && eval "$1" ) }
rm -f $EV/LAND_OE_identity_record.mat $EV/LAND_OE_N1_record.txt
inws "cd auspac/model && env OE1_ID_MODE=record OE1_ID_STATE=$EV/LAND_OE_identity_record.mat AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YUP=$YUP AUSPAC_REBASE_NADD=$NADD AUSPAC_REBASE_MUP=$MUP caffeinate -ims $AUSPAC_MATLAB -batch \"$ML; oe1_identity\" > $EV/LAND_OE_identity_record.log 2>&1"
grep -q "OE1 IDENTITY RECORD: DONE" $EV/LAND_OE_identity_record.log || stop "the identity record read did not finish (read $EV/LAND_OE_identity_record.log)"
inws "cd auspac/model && env OE1_NS_OUT=$EV/LAND_OE_N1_record.txt caffeinate -ims $AUSPAC_MATLAB -batch \"$ML; oe1_noshock\" > $EV/LAND_OE_N1_record.log 2>&1"
grep -q "OE1 NOSHOCK: DONE" $EV/LAND_OE_N1_record.txt 2>/dev/null || stop "the record no-shock read did not finish (read $EV/LAND_OE_N1_record.log)"
say "O1 record reads done (identity state, no-shock to Q40)"
# ---- O2 the live edits
python3 $B1/apply_OE1c.py $REPO --date $DATE > $EV/LAND_OE1c_apply.txt 2>&1; grep -q "APPLIED" $EV/LAND_OE1c_apply.txt || stop "apply_OE1c: $(tail -2 $EV/LAND_OE1c_apply.txt | tr '\n' '|')"
python3 $P/build/OE3/patches/apply_OE3_labels.py --stage labels --root $REPO --evidence $EV/OE3_P.txt > $EV/LAND_OE3_labels.txt 2>&1
grep -q "3 edits applied" $EV/LAND_OE3_labels.txt || stop "apply_OE3_labels --stage labels: $(tail -2 $EV/LAND_OE3_labels.txt | tr '\n' '|')"
caffeinate -ims $AUSPAC_MATLAB -batch "fs={'$REPO/auspac/blocks/imports.m','$REPO/auspac/model/apply_review_rows.m'}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/LAND_OE_checkcode.log 2>&1
grep -q "CHECKCODE DONE bad=0" $EV/LAND_OE_checkcode.log || stop "checkcode (read $EV/LAND_OE_checkcode.log)"
say "O2 $(head -1 $EV/LAND_OE1c_apply.txt | cut -c1-140) | $(head -1 $EV/LAND_OE3_labels.txt | cut -c1-120) | checkcode clean"
# ---- O3 the pilot
PG=auspac/gates/pilot_gate_report.txt; PL=$EV/LAND_OE_pilot.log; PMK=$EV/.LAND_OE_pilot_start; : > $PMK
( unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $PL 2>&1 )
grep -q "PILOT: ABORTED" $PL && stop "the pilot ABORTED: $(grep -h -A6 'PILOT: ABORTED' $PL | head -7 | cut -c1-250 | tr '\n' '|')"
grep -q "=== PILOT step 10" $PL || stop "the pilot never reached step 10 (read $PL)"
[ $PG -nt $PMK ] && grep -q "PILOT GATE: ALL PASS" $PG || stop "the pilot gate is not ALL PASS or was not rewritten"
[ auspac/blocks/imports_block_report.txt -nt $PMK ] || stop "imports_block_report.txt was not rewritten by this pilot"
python3 - <<EOF > $EV/LAND_OE_values.txt 2>&1
import re
t=open('$REPO/auspac/model/consumption_joint.mod').read()
want={'au_ecm_pac_m':0.3037049987822274,'au_m_pac_L1':0.0804,'au_imp_tar_const':-0.5239472263471677,'au_imp_tar_shift':0.104401732823588}
bad=0
for k,v in want.items():
    m=re.search(r'(?m)^'+k+r' = ([-+0-9.eE]+);',t); x=float(m.group(1)) if m else None
    ok = x is not None and abs(x-v) < 1e-9; bad += not ok
    print(f'{k}: landed {x} | OE1-W1 {v} | {"MATCH" if ok else "DIFFERS"}')
print('VALUES: ' + ('MATCH' if bad == 0 else f'{bad} DIFFER'))
EOF
cat $EV/LAND_OE_values.txt | tee -a $LOG
grep -q "^VALUES: MATCH" $EV/LAND_OE_values.txt || stop "the landed imports values differ from OE1-W1's (read $EV/LAND_OE_values.txt; the imports block was expected not to read the belief state)"
python3 $B1/apply_OE1c.py $REPO --post > $EV/LAND_OE1c_post.txt 2>&1; grep -q "OE1c POST: PASS" $EV/LAND_OE1c_post.txt || stop "$(tail -1 $EV/LAND_OE1c_post.txt)"
say "O3 pilot PASS; joint $(jh); $(tail -1 $EV/LAND_OE1c_post.txt | cut -c1-160)"
# ---- O4 K8 before the recalibration
( cd auspac/model && env OE1_ID_MODE=candidate OE1_ID_STATE=$EV/LAND_OE_identity_record.mat AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YUP=$YUP AUSPAC_REBASE_NADD=$NADD AUSPAC_REBASE_MUP=$MUP caffeinate -ims $AUSPAC_MATLAB -batch "$ML; oe1_identity" > $EV/LAND_OE_identity.log 2>&1 )
ID=$(grep -h '^OE1 IDENTITY: ' $EV/LAND_OE_identity.log | tail -1); say "O4 K8: ${ID:-no identity token (read $EV/LAND_OE_identity.log)}"
[[ "$ID" == "OE1 IDENTITY: PASS"* ]] || stop "K8: the identity control did not pass"
# ---- O5 the light battery (pilot reused)
say "O5 LIGHT $TAG start (pilot reused from $PL)"
LIGHT_PILOT_REUSE=$PL BATTERY_FORCE=1 caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/LAND_$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null | cut -c1-220 | tee -a $LOG
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || stop "LIGHT BATTERY DID NOT CONVERGE (read auspac/ledger/$TAG.done and $EV/LAND_$TAG.out)"
grep -q "D3 KILL" auspac/ledger/$TAG.done 2>/dev/null && stop "D3 KILL: $(grep -h 'D3' auspac/ledger/$TAG.done | head -4 | cut -c1-300)"
say "O5 CONVERGES; joint $(jh)"
grep -h "STALE" auspac/ledger/logs/${TAG}_* 2>/dev/null | sort -u | head -3 | tee -a $LOG
python3 auspac/aux/check_three_regime.py 2>&1 | grep "⛔ \(R0\|MCE\|HY\)\|D3:\|THREE-REGIME\|D0\|D1\|D2\|D4\|D5" | head -20 | cut -c1-220 | tee -a $LOG
cp auspac/probes/class_table_report.txt $EV/LAND_${TAG}_class_table.txt
# ---- O6 K5 on the recalibrated model
rm -f $EV/LAND_OE_N1_candidate.txt
( cd auspac/model && env OE1_NS_OUT=$EV/LAND_OE_N1_candidate.txt caffeinate -ims $AUSPAC_MATLAB -batch "$ML; oe1_noshock" > $EV/LAND_OE_N1_candidate.log 2>&1 )
python3 $B1/oe1_k5.py $EV/LAND_OE_N1_record.txt $EV/LAND_OE_N1_candidate.txt > $EV/LAND_OE_K5.txt 2>&1; say "O6 $(tail -1 $EV/LAND_OE_K5.txt)"
# ---- O7 walls and long run
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/LAND_${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/LAND_${TAG}_pf_gates.txt
say "O7 walls (run stamp $(grep -m1 'run stamp' $EV/LAND_${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/LAND_${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|W3E-R WARN|W3E-R SMALL|^PF GATES" $EV/LAND_${TAG}_pf_gates.txt | cut -c1-220 | tee -a $LOG
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
cp auspac/probes/lr_neutrality_report.txt $EV/LAND_${TAG}_lr_report_keep.txt
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/LAND_${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/LAND_${TAG}_lr_R0_report.txt
say "O7 R0 long run, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/LAND_${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/LAND_${TAG}_q400_R0.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/LAND_${TAG}_q400_R0_report.txt
say "O7 the same at 400 quarters: $(grep -h 'LR NEUTRALITY PROBE' $EV/LAND_${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
cp $EV/LAND_${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
LRD=$REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py
python3 $LRD $EV/LAND_${BVTAG}_lr_R0_report.txt $EV/LAND_${TAG}_lr_R0_report.txt > $EV/LAND_${TAG}_lr_diff.txt 2>&1; say "O7 Q200 against batch BV: $(head -1 $EV/LAND_${TAG}_lr_diff.txt)"
python3 $LRD $EV/LAND_${BVTAG}_q400_R0_report.txt $EV/LAND_${TAG}_q400_R0_report.txt > $EV/LAND_${TAG}_q400_diff.txt 2>&1; say "O7 Q400 against batch BV: $(head -1 $EV/LAND_${TAG}_q400_diff.txt)"
# ---- O8 the provenance pin
python3 $P/build/OE3/patches/apply_OE3_labels.py --stage pin --root $REPO > $EV/LAND_OE3_pin.txt 2>&1; say "O8 $(tail -1 $EV/LAND_OE3_pin.txt | cut -c1-200)"
say "LAND OE: DONE (O0-O8; the tail -- disclosures, generated records, glance, guard sweep, register -- is the main session's)"
