#!/bin/zsh
# oe2_w1.sh <label> "<apply_OE2.py arguments>" "<FQ set: the Tier D-equivalent values of the W1 set>" <theta of the set>
# PROGRAMME OB, ROW OE2, run OE2-W1 (register 1.-1238; specs/OE2_SPEC.md section 9): THE WORKSPACE PILOT READ, rv_post.sh part P2's pattern. Nothing in the live tree.
#   0  (only when the arguments carry __FQ_WEIGHT__, i.e. the set holds OE2.T) row FQ's rule at the set's theta on the RECORD joint, with the set's values
#      (rv_queue1.sh:23-42; au_pmne_w enters this read at its level, a shocked-minus-no-shock read): the weight replaces __FQ_WEIGHT__
#   1  a fresh sync of the live tree to ~/AUSPAC_devws; FOR A SET IN FORM (c) (--m-form c): OE1's build/OE1/apply_OE1c.py <ws> --date <--m-break> FIRST
#      (form c is CONDITIONAL on OE1, rule M3; the sync wipes any earlier OE1 edit); then tools/apply_OE2.py on the WORKSPACE; checkcode on the edited files
#   2  the pilot in the workspace (re-fitted constants and speeds, re-mint); its gate, read from a report THIS pilot wrote     clause 2 (first half)
#      form (c): apply_OE1c.py <ws> --post (the joint carries the step), as oe1_w1.sh:70
#   3  the recalibration (run_unconditional.sh) and Check RC in the workspace                              clause 2 (second half)
#   4  the R0 + MCE dev panel against the record's cached panel (run OE2-D0 caches it); the paths           clauses 5, K9
#   5  the forward walls W1, W2, W3e (run_pf_gates_only), read from a report THIS run wrote                 clause 3
#   6  the composition and price paths (oe2_comp_read.m) on the workspace joint                            section 5's price rows
#   7  the R0 long-run rows, eighteen arms, T = 200, diffed against OE2-D0's report                         clause 4 / K4 (a read)
#   8  row FQ's control on the workspace joint: the +5 % mining-trend arm's Q200 net foreign assets          K6 (a read)
# STOPS on: a MATLAB or run_dev.sh running, battery power, no cached record panel, an apply failure (OE1c or OE2), a checkcode error, a pilot abort
# (named as OE1's date assert when its message is in the log) or gate failure, a gate report this pilot did not write, OE1c --post failing.
# A failed WALL downstream (W1, W2, W3e) is a MEASUREMENT: recorded, not a stop; WF-2 adjudicates. A failed CHECK RC is a GAP, not a measurement:
# the reads after it (panel, walls, long run) would sit on a STALE launch calibration (the full battery does not recalibrate), so the reads still run
# but the run cannot be DONE (fix round 2: the header and RUNLIST said 'recorded, carries on', the code at step 3 recorded a GAP; the code is kept
# and the text now says what it does). A MISSING or STALE artefact downstream is also a GAP: recorded, the reads go on, and the last line is then
# 'OE2 W1 <label>: INCOMPLETE -- n gap(s)' instead of the DONE token (fix round 2026-12-03); the queue stops on it.
# Every output is deleted before its step and every report is stamp-checked (build finding 3). Tokens, never exit codes.
# Last line on success: OE2 W1 <label>: DONE
set -u
L=${1:?label}; ARGS=${2:?apply arguments}; FQ=${3:-}; TH=${4:?theta of the set}
LIVE=/Users/davidstephan/Documents/AUSPAC; P=$LIVE/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$P/build/OE2; EV=$P/evidence; WS=$HOME/AUSPAC_devws
PROBES=$B/probes; TOOLS=$B/tools; LRDIFF=$LIVE/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py; OE1C=$P/build/OE1/apply_OE1c.py
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
GAPS=()
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" | tee -a $EV/${L}_w1.log; }
stop() { say "OE2 W1 $L STOP: $*"; exit 1; }
gap() { say "   GAP (recorded, not a measurement): $*"; GAPS+=("$1"); }
mkdir -p $EV; : > $EV/${L}_w1.log   # a fresh summary log FIRST: an early STOP must never sit under the last run's DONE line
cd $LIVE; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && stop "a MATLAB is running"
pgrep -f 'run_dev[.]sh' > /dev/null && stop "a run_dev.sh is running (one chain per workspace)"
pmset -g batt | head -1 | grep -q "AC Power" || stop "not on AC power: $(pmset -g batt | head -1)"
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv
[ -s $RCSV ] || stop "no cached record panel $RCSV (run OE2-D0 first)"
# ---- form (c): the OE1 step date the set was estimated at (--m-break), applied by OE1's own script before apply_OE2.py
A=(${=ARGS}); FORMC=0; BRK=""
if (( ${A[(I)--m-form]} )) && [ "${A[${A[(i)--m-form]}+1]:-}" = c ]; then
  FORMC=1; BRK=${A[${A[(i)--m-break]}+1]:-}
  [[ "$BRK" =~ '^(19|20)[0-9][0-9]Q[1-4]$' ]] || stop "--m-form c without a --m-break YYYYQn in the arguments ($ARGS)"
  [ -f $OE1C ] || stop "OE1's $OE1C is absent: a form (c) set cannot be applied"
fi
say "OE2 W1 $L START | record $REC | apply: $ARGS | theta $TH${BRK:+ | form (c): OE1's step from $BRK applied first}"
if [ $FORMC = 1 ]; then
  grep -q "OE1 W1 END" $EV/OE1_W1.log 2>/dev/null || say "NOTE: OE1-W1 has not ended ($EV/OE1_W1.log): the spec orders a conditional OE2-W1 AFTER OE1-W1; this read goes on"
  grep -q "^M_ADOPT='FOR_THE_PRINCIPAL'" $EV/OE2_devset.env 2>/dev/null && say "NOTE: oe2_devset.py marks OE2.M FOR THE PRINCIPAL (provisional decision S2d): this W1 is the principal's read, not a provisional adoption"
fi
# ---- 0 row FQ's rule at the set's theta (only for a set holding OE2.T)
if [[ "$ARGS" == *__FQ_WEIGHT__* ]]; then
  rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
  rm -f $EV/${L}_FQ_w*.txt(N) $EV/${L}_FQ_w*.log(N) $EV/${L}_FQ_weight.txt
  for W in 0.186 0; do
    ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS EXTRA_ARMS=eps_qm_trend EXTRA_SET="${FQ:+$FQ,}au_theta_feer=$TH,au_feer_qm=$W" EXTRA_OUT=$EV/${L}_FQ_w$W.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/${L}_FQ_w$W.log 2>&1 )
    grep -q "EXTRA ARMS PROBE: DONE" $EV/${L}_FQ_w$W.log && [ -s $EV/${L}_FQ_w$W.txt ] || stop "FQ at weight $W did not finish"
  done
  QM=$(python3 - <<PY
def q200(f):
    for l in open(f):
        if l.strip().startswith('AU_NFA_GDP'): return float(l.split()[-1])
a, b = q200('$EV/${L}_FQ_w0.186.txt'), q200('$EV/${L}_FQ_w0.txt')
print('%.4f' % (0.186 - a*(0.186 - 0.0)/(a - b)))
PY
)
  [[ "$QM" =~ "^-?[0-9.]+$" ]] || stop "the FQ weight did not compute ($QM)"
  ARGS=${ARGS//__FQ_WEIGHT__/$QM}; echo "$QM" > $EV/${L}_FQ_weight.txt
  say "0 row FQ's rule at theta $TH: au_feer_qm = $QM"
fi
# ---- 1 sync, (form c: OE1's step), apply, checkcode
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
# the sync copies the LIVE tree's reports: delete the two this run is judged by, so only a report THIS run writes can be read (finding 3)
rm -f $WS/auspac/gates/pilot_gate_report.txt $WS/auspac/gates/pf_gates_auspac_report.txt
rm -f $EV/${L}_apply_OE1c.log $EV/${L}_apply.log $EV/${L}_checkcode.log
if [ $FORMC = 1 ]; then
  python3 $OE1C $WS --date $BRK > $EV/${L}_apply_OE1c.log 2>&1
  grep -q "^OE1c APPLIED" $EV/${L}_apply_OE1c.log || stop "apply_OE1c.py --date $BRK: $(tail -1 $EV/${L}_apply_OE1c.log | cut -c1-200)"
  say "1 $(tail -1 $EV/${L}_apply_OE1c.log | cut -c1-200)"
fi
python3 $TOOLS/apply_OE2.py $WS ${=ARGS} > $EV/${L}_apply.log 2>&1
grep -q "^APPLY OE2: DONE" $EV/${L}_apply.log || stop "apply_OE2.py: $(tail -1 $EV/${L}_apply.log)"
say "1 $(tail -1 $EV/${L}_apply.log | cut -c1-200)"
CC="'$WS/auspac/blocks/exports.m','$WS/auspac/blocks/imports.m','$WS/auspac/blocks/prices.m','$WS/auspac/model/apply_review_rows.m'"
caffeinate -ims $AUSPAC_MATLAB -batch "fs={$CC}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/${L}_checkcode.log 2>&1
grep -h "CC ERROR" $EV/${L}_checkcode.log | head -5
grep -q "CHECKCODE DONE bad=0" $EV/${L}_checkcode.log || stop "checkcode on the edited workspace files (read $EV/${L}_checkcode.log)"
# ---- 2 the pilot
rm -f $EV/${L}_ws_pilot.log $EV/${L}_pilot_gate.txt $EV/${L}_ws_joint_diff.txt; touch $EV/.${L}.pilot.start
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${L}_ws_pilot.log 2>&1 )
grep -h "ROW OE2\|ROW OE1\|ROW XT non-resource\|ROW XT: the target constant\|REVIEW ROW 1.7b ships\|ROW E1-m" $EV/${L}_ws_pilot.log | sort -u | cut -c1-260
if grep -q "PILOT: ABORTED" $EV/${L}_ws_pilot.log; then
  grep -q "least-squares step date" $EV/${L}_ws_pilot.log && stop "the workspace pilot ABORTED at OE1's in-block DATE ASSERT (OE2.M's slopes move OE1's least-squares step date; oe2_devset.py's M_DATE_ASSERT pre-read): $(grep -h 'least-squares step date' $EV/${L}_ws_pilot.log | head -1 | cut -c1-260)"
  stop "the workspace pilot ABORTED (clause 2 FAILS): $(grep -h -B3 'PILOT: ABORTED' $EV/${L}_ws_pilot.log | head -8 | cut -c1-300)"
fi
[ -f $WS/auspac/gates/pilot_gate_report.txt ] && [ $WS/auspac/gates/pilot_gate_report.txt -nt $EV/.${L}.pilot.start ] || stop "this pilot wrote no gate report (read $EV/${L}_ws_pilot.log): a report it did not write is not its gate"
grep -q "PILOT GATE: ALL PASS" $WS/auspac/gates/pilot_gate_report.txt || stop "the workspace pilot gate is not ALL PASS (clause 2 FAILS): $(grep -h 'FAIL' $WS/auspac/gates/pilot_gate_report.txt | head -6 | cut -c1-240)"
cp -p $WS/auspac/gates/pilot_gate_report.txt $EV/${L}_pilot_gate.txt
say "2 pilot PASS -- workspace joint $(git hash-object $WS/auspac/model/consumption_joint.mod | cut -c1-12); $(grep -E '^(au_xnr_gamma|au_xnr_tau|au_exp_tar_const|au_gamma_m_ne_w|au_gamma_m_e_w|au_imp_tar_const|au_imp_tar_shift|au_ecm_pac_m|au_m_pac_L1|au_ecm_pac_x|au_pmne_w|au_pmne_ecm|au_pmne_sr|au_theta_feer|au_feer_qm) =' $WS/auspac/model/consumption_joint.mod | cut -c1-48 | tr '\n' ' ')"
diff <(grep -v '^\s*//' auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/${L}_ws_joint_diff.txt; say "   joint diff against the record: $(grep -c '^[<>]' $EV/${L}_ws_joint_diff.txt) changed lines ($EV/${L}_ws_joint_diff.txt)"
if [ $FORMC = 1 ]; then
  rm -f $EV/${L}_OE1c_post.txt
  python3 $OE1C $WS --post > $EV/${L}_OE1c_post.txt 2>&1
  grep -q "OE1c POST: PASS" $EV/${L}_OE1c_post.txt || stop "the workspace joint does not carry OE1's step: $(tail -1 $EV/${L}_OE1c_post.txt | cut -c1-200)"
  say "2 $(tail -1 $EV/${L}_OE1c_post.txt | cut -c1-200)"
fi
# ---- 3 recalibration and Check RC
rm -f $EV/${L}_recal.log $EV/${L}_checkRC.txt
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims zsh auspac/run_unconditional.sh 200 > $EV/${L}_recal.log 2>&1 )
grep -h "⛔" $EV/${L}_recal.log | head -3 | cut -c1-200
RCX=$(cd $WS && env AUSPAC_ROOT=$WS python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); echo "$RCX" > $EV/${L}_checkRC.txt
say "3 recalibration: ${RCX:0:200}"
echo "$RCX" | grep -q "CHECK RC: PASS" || gap "Check RC did not PASS in the workspace (clause 2 recorded failing; read $EV/${L}_recal.log): the reads below run on a STALE launch calibration"
# ---- 4 the R0 + MCE panel against the record's
rm -f $EV/${L}_paths.txt $EV/${L}_panel.csv $EV/${L}_panel.log $EV/${L}_panel_diff.txt; rm -rf $WS/auspac/model/pf_setup_cache
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS PF_SETUP_CACHE=1 DEV_OUT=$EV/${L}_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= DEV_PATHS=$EV/${L}_paths.txt \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/${L}_panel.log 2>&1 )
if grep -q "DEV PANEL: DONE" $EV/${L}_panel.log && [ -s $EV/${L}_panel.csv ]; then
  python3 auspac/aux/dev_panel_diff.py $RCSV $EV/${L}_panel.csv > $EV/${L}_panel_diff.txt 2>&1; say "4 panel: $(tail -1 $EV/${L}_panel_diff.txt | cut -c1-200)"
else gap "4 the panel did not finish (read $EV/${L}_panel.log)"; fi
# ---- 5 the forward walls (the report was deleted after the sync: only this run's can exist)
rm -f $EV/${L}_pfg.log $EV/${L}_pf_gates.txt; touch $EV/.${L}.pfg.start
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 )
if [ -f $WS/auspac/gates/pf_gates_auspac_report.txt ] && [ $WS/auspac/gates/pf_gates_auspac_report.txt -nt $EV/.${L}.pfg.start ]; then
  cp -p $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates.txt
  say "5 walls (run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${L}_pf_gates.txt | tr '\n' '|' | cut -c1-220)"
  [ "$(grep -cE 'WALL W1 |WALL W2 |WALL W3e' $EV/${L}_pf_gates.txt)" -ge 3 ] || gap "5 the wall report lacks one of the W1 / W2 / W3e lines (read $EV/${L}_pfg.log)"
else gap "5 run_pf_gates_only wrote no report in this run (read $EV/${L}_pfg.log)"; fi
# ---- 6 composition and price paths on the workspace joint
rm -f $EV/${L}_comp.txt $EV/${L}_comp.log
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS OE2_IMPULSES=$LIVE/auspac/probes/class_table_report.txt OE2_COMP_OUT=$EV/${L}_comp.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$PROBES'); oe2_comp_read" > $EV/${L}_comp.log 2>&1 )
[ "$(tail -1 $EV/${L}_comp.txt 2>/dev/null)" = "OE2 COMP: DONE" ] && say "6 composition and price paths: $EV/${L}_comp.txt" || gap "6 oe2_comp_read did not finish (read $EV/${L}_comp.log)"
# ---- 7 the R0 long-run rows, eighteen arms, T = 200
rm -f $EV/${L}_lr_report.txt $EV/${L}_lr_report.REJECTED.txt $EV/${L}_lr_diff.txt $EV/${L}_lr_mini.log; touch $EV/.${L}.lr.start
( cd $WS && env AUSPAC_ROOT=$WS MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${L}R0 > $EV/${L}_lr_mini.log 2>&1 )
WSJ=$(git hash-object $WS/auspac/model/consumption_joint.mod | cut -c1-12)
if [ $WS/auspac/probes/lr_neutrality_report.txt -nt $EV/.${L}.lr.start ]; then
  cp -p $WS/auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_report.txt
  # a probe that crashed part-way leaves a header-only report (lr_probe.m:74 opens it first): require the SUMMARY line, and the stamp of THIS
  # workspace joint at T=200 (lr_probe.m:77 stamps the joint it ran on), before the report is diffed (build nit c, fix round 2)
  if grep -q '^SUMMARY' $EV/${L}_lr_report.txt && sed -n 2p $EV/${L}_lr_report.txt | grep -q "consumption_joint.mod $WSJ | T=200,"; then
    if [ -f $EV/OE2D0_lr_report.txt ]; then python3 $LRDIFF $EV/OE2D0_lr_report.txt $EV/${L}_lr_report.txt > $EV/${L}_lr_diff.txt 2>&1
    else gap "7 no $EV/OE2D0_lr_report.txt to diff the long run against"; fi
    say "7 R0 long run: $(grep -h 'LR NEUTRALITY PROBE' $EV/${L}_lr_report.txt | tail -1 | cut -c1-160) | $(grep -h '^SUMMARY' $EV/${L}_lr_report.txt | cut -c1-80) | against OE2-D0: $(head -1 $EV/${L}_lr_diff.txt 2>/dev/null)"
  else
    mv $EV/${L}_lr_report.txt $EV/${L}_lr_report.REJECTED.txt
    gap "7 the long-run report has no SUMMARY line or is not stamped with the workspace joint $WSJ at T=200 (kept as ${L}_lr_report.REJECTED.txt; read $EV/${L}_lr_mini.log)"
  fi
else gap "7 the long-run mini did not write a report (read $EV/${L}_lr_mini.log)"; fi
# ---- 8 row FQ's control on the workspace joint
rm -f $EV/${L}_qm_trend.txt $EV/${L}_qm_trend.log
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS EXTRA_ARMS=eps_qm_trend EXTRA_OUT=$EV/${L}_qm_trend.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/${L}_qm_trend.log 2>&1 )
if grep -q "EXTRA ARMS PROBE: DONE" $EV/${L}_qm_trend.log && [ -s $EV/${L}_qm_trend.txt ]; then
  say "8 mining trend +5 %, workspace joint: $(grep -E '^  AU_NFA_GDP|^  AU_S_BAR' $EV/${L}_qm_trend.txt | tr -s ' ' | tr '\n' '|' | cut -c1-200)"
else gap "8 the mining-trend control did not finish (read $EV/${L}_qm_trend.log)"; fi
rm -f $EV/.${L}.*.start(N)
if (( ${#GAPS} )); then say "OE2 W1 $L: INCOMPLETE -- ${#GAPS} gap(s): ${(j:; :)GAPS}"; else say "OE2 W1 $L: DONE"; fi
