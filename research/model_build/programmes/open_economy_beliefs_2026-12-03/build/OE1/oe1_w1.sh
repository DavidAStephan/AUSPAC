#!/bin/zsh
# oe1_w1.sh [c|b2] -- programme OB, row OE1: run W1 (the WORKSPACE PILOT) and run N1 (K5), specs/OE1_SPEC.md sections 6, 7 (K5, K8), 9. The pattern
# of research/model_build/programmes/rdp_review_rows_2026-12-02/tools/rv_post.sh part P2. ONE MATLAB at a time; tokens, never exit codes.
# Nothing in the live tree is written: every edit and run is in the Tier D workspace ($AUSPAC_DEV_WS, default ~/AUSPAC_devws), which the next
# run_dev.sh re-syncs from the live tree (rsync --delete), so the W1 edits do not outlive the next Tier D call.
#   W1-0 sync the workspace from the live tree; assert it is byte-identical on the four files the record reads need
#   W1-1 THE RECORD'S READS, on the pristine workspace (byte-identical to the live tree, asserted; so nothing is compiled in the live tree):
#        oe1_identity.m record mode (at the record's YUP/NADD/MUP, read from the live rebase_calibration.txt) and oe1_noshock.m (K5's 'before')
#   W1-2 apply_OE1c.py <ws> --date <P1 dateA> (form c, the default: also when K10 fires, the principal needs its walls) or apply_OE1b.py (form b2,
#        only when P1's token says form=b2); checkcode on the edited imports.m
#   W1-3 the pilot in the workspace; ABORTED / gate; the imports block report; apply_OE1c.py --post (form c)
#   W1-4 K8: oe1_identity.m candidate mode, BEFORE run_unconditional.sh (YUP still the record's). FAIL = STOP: the build is wrong, not the candidate
#   W1-5 run_unconditional.sh 200 and Check RC in the workspace (clause 2)
#   W1-6 N1/K5: oe1_noshock.m on the recalibrated workspace; oe1_k5.py against W1-1's record file
#   W1-7 the R0 + MCE dev panel against the cached record panel (DEV_PATHS), and K7 on its paths as a REPORT (not scored: W1 re-estimates)
#   W1-8 run_pf_gates_only in the workspace: W1, W2, W3e (clause 3)
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$P/build/OE1; EV=$P/evidence
WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; QL=$EV/OE1_W1.log
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" | tee -a $QL; }
cd $REPO; unset AUSPAC_ROOT AUSPAC_REBASE_WINDOW AUSPAC_RES_DECAY AUSPAC_REBASE_SET AUSPAC_REBASE_YUP AUSPAC_REBASE_NADD AUSPAC_REBASE_MUP AUSPAC_RES_CARRY; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
pgrep -f 'run_dev[.]sh' > /dev/null && { say "STOP: a run_dev.sh is running (one chain per workspace)"; exit 1; }
if ! pmset -g batt | grep -q "AC Power"; then [ "${OE1_ALLOW_BATTERY:-0}" = 1 ] || { say "STOP: not on AC power: $(pmset -g batt | tail -1 | cut -c1-80)"; exit 1; }; fi
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)
[ "$REC" = b7e77fdc54fb ] || { say "STOP: the record joint is $REC, not b7e77fdc54fb"; exit 1; }
RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv; [ -s $RCSV ] || { say "STOP: no cached record panel $RCSV (run oe1_queue.sh first)"; exit 1; }
TOK=$(grep -h '^OE1 PROBE: DONE' $EV/OE1_probe.txt 2>/dev/null | tail -1); [ -n "$TOK" ] || { say "STOP: no P1 token in $EV/OE1_probe.txt"; exit 1; }
kv() { echo "$TOK" | tr ' ' '\n' | grep "^$1=" | cut -d= -f2; }
FORM=${1:-$(kv form)}; DATE=$(kv dateA)
case $FORM in c|b2) ;; *) say "STOP: form '$FORM' -- P1 sent the row to no form W1 can apply (token: $TOK)"; exit 1;; esac
[ "$FORM" = b2 ] && [ "$(kv form)" != b2 ] && { say "STOP: form b2 asked, but P1's token says form=$(kv form); K3: (b2) is applied only when K1 sends the row there"; exit 1; }
[[ "$DATE" =~ '^(19|20)[0-9][0-9]Q[1-4]$' ]] || { say "STOP: dateA did not parse ($DATE)"; exit 1; }
CAL=$REPO/auspac/parity/rebase_calibration.txt
YUP=$(grep '^YUP=' $CAL | cut -d= -f2); NADD=$(grep '^NADD=' $CAL | cut -d= -f2); MUP=$(grep '^MUP=' $CAL | cut -d= -f2)
[ -n "$YUP" ] && [ -n "$NADD" ] && [ -n "$MUP" ] || { say "STOP: YUP/NADD/MUP did not read from $CAL"; exit 1; }
python3 $REPO/auspac/aux/check_rebase_calibration.py > $EV/OE1_W1_rc_record.txt 2>&1; grep -q "CHECK RC: PASS" $EV/OE1_W1_rc_record.txt || { say "STOP: the record's calibration is not fresh (Check RC): $(tail -1 $EV/OE1_W1_rc_record.txt)"; exit 1; }
say "OE1 W1 start | form $FORM | step date $DATE | record $REC | record YUP $YUP NADD $NADD MUP $MUP | $(pmset -g batt | tail -1 | cut -c1-60)"
inws() { ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && eval "$1" ) }
ML="addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$B')"
# ---------------------------------------------------------------- W1-0 sync
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
for f in auspac/model/consumption_joint.mod auspac/data/dbase_updated.mat auspac/parity/auspac_baseline.m auspac/parity/rebase_calibration.txt auspac/blocks/imports.m auspac/blocks/imports.mod; do
  cmp -s $REPO/$f $WS/$f || { say "STOP: the workspace $f is not byte-identical to the live tree after the sync"; exit 1; }
done
say "W1-0 workspace synced and byte-identical on the record files"
# ---------------------------------------------------------------- W1-1 the record's reads (pristine workspace)
rm -f $EV/OE1_W1_identity_record.mat $EV/OE1_N1_record.txt
inws "cd auspac/model && env OE1_ID_MODE=record OE1_ID_STATE=$EV/OE1_W1_identity_record.mat AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YUP=$YUP AUSPAC_REBASE_NADD=$NADD AUSPAC_REBASE_MUP=$MUP caffeinate -ims $AUSPAC_MATLAB -batch \"$ML; oe1_identity\" > $EV/OE1_W1_identity_record.log 2>&1"
grep -q "OE1 IDENTITY RECORD: DONE" $EV/OE1_W1_identity_record.log || { say "STOP: the identity record read did not finish (read $EV/OE1_W1_identity_record.log)"; exit 1; }
inws "cd auspac/model && env OE1_NS_OUT=$EV/OE1_N1_record.txt caffeinate -ims $AUSPAC_MATLAB -batch \"$ML; oe1_noshock\" > $EV/OE1_N1_record.log 2>&1"
grep -q "OE1 NOSHOCK: DONE" $EV/OE1_N1_record.txt 2>/dev/null || { say "STOP: the record no-shock read did not finish (read $EV/OE1_N1_record.log)"; exit 1; }
say "W1-1 record reads: $(grep -h 'af res_AU_M_O' $EV/OE1_W1_identity_record.log | head -1 | tr -s ' ') | no-shock to Q40 written"
# ---------------------------------------------------------------- W1-2 apply
if [ $FORM = c ]; then python3 $B/apply_OE1c.py $WS --date $DATE > $EV/OE1_W1_apply.txt 2>&1; else python3 $B/apply_OE1b.py $WS > $EV/OE1_W1_apply.txt 2>&1; fi
grep -q "APPLIED" $EV/OE1_W1_apply.txt || { say "STOP: the apply script refused or failed: $(tail -2 $EV/OE1_W1_apply.txt | tr '\n' '|')"; exit 1; }
diff $REPO/auspac/blocks/imports.m $WS/auspac/blocks/imports.m > $EV/OE1_W1_blocks_diff.txt; diff $REPO/auspac/blocks/imports.mod $WS/auspac/blocks/imports.mod >> $EV/OE1_W1_blocks_diff.txt
rm -f $EV/OE1_W1_checkcode.log
caffeinate -ims $AUSPAC_MATLAB -batch "r=checkcode('$WS/auspac/blocks/imports.m','-id'); bad=0; for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %d %s\n',r(j).line,m); bad=1; end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/OE1_W1_checkcode.log 2>&1
grep -q "CHECKCODE DONE bad=0" $EV/OE1_W1_checkcode.log || { say "STOP: checkcode on the edited imports.m (read $EV/OE1_W1_checkcode.log)"; exit 1; }
say "W1-2 $(head -1 $EV/OE1_W1_apply.txt | cut -c1-160)"
# ---------------------------------------------------------------- W1-3 the pilot
# The W1-0 sync copied the RECORD's tracked pilot_gate_report.txt (ALL PASS) and imports_block_report.txt into the workspace: delete both and
# require each to be rewritten after this mark, so a MATLAB that dies hard between build_joint and pilot_gate (no 'PILOT: ABORTED') cannot read as
# this pilot's pass (rsync -a keeps the live files' older mtimes, so the -nt test cannot pass on a synced copy either).
PG=$WS/auspac/gates/pilot_gate_report.txt; IBR=$WS/auspac/blocks/imports_block_report.txt
rm -f $PG $IBR $EV/OE1_W1_pilot.log $EV/OE1_W1_imports_block_report.txt; PMK=$EV/.OE1_W1_pilot_start; : > $PMK
inws "caffeinate -ims $AUSPAC_MATLAB -batch \"run('auspac/run_pilot.m')\" > $EV/OE1_W1_pilot.log 2>&1"
grep -q "PILOT: ABORTED" $EV/OE1_W1_pilot.log && { say "STOP: the workspace pilot ABORTED: $(grep -h -A4 'PILOT: ABORTED' $EV/OE1_W1_pilot.log | head -6 | cut -c1-250 | tr '\n' '|')"; exit 1; }
grep -q "PILOT step 8: gates" $EV/OE1_W1_pilot.log || { say "STOP: the workspace pilot never reached step 8 (the gate) and printed no ABORTED: a hard crash (read $EV/OE1_W1_pilot.log)"; exit 1; }
[ -s $PG ] && [ $PG -nt $PMK ] || { say "STOP: the workspace pilot gate report was not rewritten by this pilot (a hard crash at or before the gate; read $EV/OE1_W1_pilot.log)"; exit 1; }
[ -s $IBR ] && [ $IBR -nt $PMK ] || { say "STOP: imports_block_report.txt was not rewritten by this pilot (read $EV/OE1_W1_pilot.log)"; exit 1; }
grep -q "PILOT GATE: ALL PASS" $PG || { say "STOP: the workspace pilot gate is not ALL PASS: $(grep -h 'FAIL' $PG | head -4 | cut -c1-200 | tr '\n' '|')"; exit 1; }
cp $IBR $EV/OE1_W1_imports_block_report.txt
say "W1-3 pilot PASS; $(grep -E '^(au_ecm_pac_m|au_m_pac_L1|au_imp_tar_const|au_imp_tar_shift) =' $WS/auspac/model/consumption_joint.mod | tr '\n' ' ' | cut -c1-220)"
grep -h "OLS (ROW E1-m)" $EV/OE1_W1_imports_block_report.txt | cut -c1-220 | tee -a $QL
diff <(grep -v '^\s*//' $REPO/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/OE1_W1_joint_diff.txt; say "W1-3 joint diff against the record: $(grep -c '^[<>]' $EV/OE1_W1_joint_diff.txt) changed lines (evidence/OE1_W1_joint_diff.txt)"
# K8 (ii) reads the other eight re-base rows to 1e-12, so it assumes the pilot reproduces every other block bit for bit [inferred]. Name every
# parameter the pilot moved OUTSIDE the imports block, so a (ii)-only FAIL at W1-4 can be read as pilot non-determinism or as a build error.
# Only the parameter-assignment section (the lines before 'model;') is read: an equation line (e.g. AU_M_O, which form c edits) is not a parameter.
prm() { grep -v '^\s*//' $1 | awk '/^model;/{exit} {print}'; }
OTH=$(diff <(prm $REPO/auspac/model/consumption_joint.mod) <(prm $WS/auspac/model/consumption_joint.mod) | grep -E '^[<>][[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=' | sed -E 's/^[<>][[:space:]]*([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort -u | grep -vxE 'au_ecm_pac_m|au_m_pac_L1|au_imp_tar_const|au_imp_tar_shift' | tr '\n' ' ')
echo "${OTH:-none}" > $EV/OE1_W1_joint_other_params.txt
say "W1-3 parameters the pilot moved outside the imports block (K8 (ii) read): ${OTH:-none}"
if [ $FORM = c ]; then python3 $B/apply_OE1c.py $WS --post > $EV/OE1_W1_post.txt 2>&1; grep -q "OE1c POST: PASS" $EV/OE1_W1_post.txt || { say "STOP: $(tail -1 $EV/OE1_W1_post.txt)"; exit 1; }; say "W1-3 $(tail -1 $EV/OE1_W1_post.txt)"; fi
# ---------------------------------------------------------------- W1-4 K8, the identity control, BEFORE the recalibration
inws "cd auspac/model && env OE1_ID_MODE=candidate OE1_ID_STATE=$EV/OE1_W1_identity_record.mat AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YUP=$YUP AUSPAC_REBASE_NADD=$NADD AUSPAC_REBASE_MUP=$MUP caffeinate -ims $AUSPAC_MATLAB -batch \"$ML; oe1_identity\" > $EV/OE1_W1_identity.log 2>&1"
ID=$(grep -h '^OE1 IDENTITY: ' $EV/OE1_W1_identity.log | tail -1); say "W1-4 K8: ${ID:-no identity token (read $EV/OE1_W1_identity.log)}"
if [[ "$ID" != "OE1 IDENTITY: PASS"* ]]; then
  if [[ "$ID" == *" fail=ii" ]]; then
    say "STOP (K8): leg (ii) ALONE failed (others_max in the token). Before calling it a build error read the per-row diffs in $EV/OE1_W1_identity.log and the non-imports parameters above ($EV/OE1_W1_joint_other_params.txt): a round-off-sized diff with other blocks moved is pilot non-determinism, not the OE1 edit"
  else
    say "STOP (K8): the identity control did not pass -- the build is wrong, not the candidate"
  fi
  exit 1
fi
# ---------------------------------------------------------------- W1-5 recalibration and Check RC
inws "caffeinate -ims zsh auspac/run_unconditional.sh 200 > $EV/OE1_W1_recal.log 2>&1"
RC=$(python3 $WS/auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); echo "$RC" > $EV/OE1_W1_rc.txt; say "W1-5 ${RC:0:200}"
[[ "$RC" == "CHECK RC: PASS"* ]] || { say "STOP (clause 2): Check RC does not pass in the workspace after run_unconditional.sh"; exit 1; }
# ---------------------------------------------------------------- W1-6 N1 / K5
rm -f $EV/OE1_N1_candidate.txt
inws "cd auspac/model && env OE1_NS_OUT=$EV/OE1_N1_candidate.txt caffeinate -ims $AUSPAC_MATLAB -batch \"$ML; oe1_noshock\" > $EV/OE1_N1_candidate.log 2>&1"
MISS=()
grep -q "OE1 NOSHOCK: DONE" $EV/OE1_N1_candidate.txt 2>/dev/null || { MISS+=("N1:no_candidate_token"); say "W1-6 the candidate no-shock read did not finish (read $EV/OE1_N1_candidate.log)"; }
python3 $B/oe1_k5.py $EV/OE1_N1_record.txt $EV/OE1_N1_candidate.txt > $EV/OE1_K5.txt 2>&1; say "W1-6 $(tail -1 $EV/OE1_K5.txt)"
grep -qE '^OE1 K5: (PASS|FOR_THE_PRINCIPAL)' $EV/OE1_K5.txt || MISS+=("K5:void")
# ---------------------------------------------------------------- W1-7 the R0 + MCE panel against the cached record
rm -f $EV/OE1_W1_paths.txt $EV/OE1_W1_panel.csv
inws "cd auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/OE1_W1_panel.csv DEV_IMPULSES=$REPO/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= DEV_PATHS=$EV/OE1_W1_paths.txt caffeinate -ims $AUSPAC_MATLAB -batch \"addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel\" > $EV/OE1_W1_panel.log 2>&1"
if grep -q "DEV PANEL: DONE" $EV/OE1_W1_panel.log; then
  python3 $REPO/auspac/aux/dev_panel_diff.py $RCSV $EV/OE1_W1_panel.csv > $EV/OE1_W1_panel_diff.txt 2>&1; say "W1-7 $(tail -1 $EV/OE1_W1_panel_diff.txt)"
  [ -s $EV/OE1_T0_paths.txt ] && python3 $B/oe1_k7.py --null $EV/OE1_T0_paths.txt --control W1=$EV/OE1_W1_paths.txt --out $EV/OE1_W1_K7_report.txt > /dev/null 2>&1 && say "W1-7 $(grep -h '^K7 W1' $EV/OE1_W1_K7_report.txt)"
else say "W1-7 the panel did not finish (read $EV/OE1_W1_panel.log); continuing to the walls"; MISS+=("W1-7:panel"); fi
# ---------------------------------------------------------------- W1-8 the forward walls
rm -f $WS/auspac/gates/pf_gates_auspac_report.txt $EV/OE1_W1_pf_gates.txt   # the evidence copy too: a failed cp must not leave an older run's walls
inws "env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch \"run('auspac/probes/run_pf_gates_only.m')\" > $EV/OE1_W1_pfg.log 2>&1"
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/OE1_W1_pf_gates.txt 2>/dev/null || { say "W1-8 NO WALL REPORT (read $EV/OE1_W1_pfg.log): an incomplete artefact is not a measurement"; MISS+=("W1-8:no_wall_report"); }
[ -s $EV/OE1_W1_pf_gates.txt ] && say "W1-8 walls (run stamp $(grep -m1 'run stamp' $EV/OE1_W1_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/OE1_W1_pf_gates.txt | tr '\n' '|' | cut -c1-220)"
for w in 'WALL W1 ' 'WALL W2 ' 'WALL W3e'; do grep -q "$w" $EV/OE1_W1_pf_gates.txt 2>/dev/null || MISS+=("W1-8:no_${w// /_}line"); done
if [ ${#MISS} -eq 0 ]; then say "OE1 W1 END"
else say "OE1 W1 NO END: ${MISS[*]} (a missing artefact: an incomplete read is not a measurement)"; exit 1; fi
