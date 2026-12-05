#!/bin/zsh
# oos_t1_chain.sh -- programme RW (register §1.-1244). The principal 2026-12-06: "Relaunch tier + disclose". The recursive tier T2 cannot run on
# f6c35d675e6f: every origin's pilot stops on estimation walls added since October (R387 Taylor principle: the rule's long-run inflation
# response 0.43-0.80 on samples ending 2010Q1-2022Q2; R353's hours-per-worker floor at 2022Q2). So:
# (D) prove the 23 count/window walls routed through auspac_min_obs / the cut-off window count (13+2 block files, inert without a cut-off)
#     leave the record unchanged: a clone of the PATCHED tree, pilot with NO cut-off, joint byte-identical to the record. STOP otherwise.
# (B) the pre-registered relaunch tier T1 at the 58 origins + 2026Q2 (record estimates; launch and rebase calibration re-fitted at each origin),
#     the evaluation's own run_origin.sh, run set runs/rw_oos (T1/), clones removed after each origin.
# (S) the UNCHANGED scorer: score.py --runset rw_oos --tiers T1; check_c1.py on T1/2026Q2.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/fe_clones
source $REPO/auspac/aux/auspac_env.sh
if [[ "${SKIP_D:-0}" != 1 ]]; then {
D=$FE/runs/rw_oos_diag/nocut_patched; mkdir -p $D; DL=$D/diag.log
C=$SCR/nocut_p/AUSPAC; rm -rf $SCR/nocut_p; mkdir -p $C/archive
echo "(D) patched no-cut clone start $(date '+%F %T')" > $DL
rsync -a --exclude '*.log' --exclude 'ledger/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
cp $REPO/archive/au_pac.mod $C/archive/; cp -R $REPO/archive/aux $C/archive/aux
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/"
done
( cd $C && unset AUSPAC_DATA_END AUSPAC_LAUNCH && "$AUSPAC_MATLAB" -batch "run('auspac/run_pilot.m')" > $D/pilot.log 2>&1 )
grep -h '^PILOT GATE' $C/auspac/gates/pilot_gate_report.txt >> $DL 2>/dev/null
grep -c 'PILOT: ABORTED' $D/pilot.log | sed 's/^/aborted lines: /' >> $DL
# a .mat header carries its write time, so the database is compared on CONTENT (2026-12-06: a byte compare reported a false 'differs')
DBSAME=$(python3 -c "import scipy.io as s,numpy as n,sys; a=s.loadmat(sys.argv[1]); b=s.loadmat(sys.argv[2]); print(int(all(str(a[k])==str(b[k]) for k in ('NAMES__','INIT__','FREQ__','TAGS__')) and a['DATA__'].shape==b['DATA__'].shape and n.array_equal(a['DATA__'],b['DATA__'],equal_nan=True)))" $REPO/auspac/data/dbase_updated.mat $C/auspac/data/dbase_updated.mat)
if cmp -s $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod && [[ $DBSAME == 1 ]]; then
  echo "(D) PATCHED NO-CUT CLONE: joint byte-identical AND dbase_updated.mat content-identical to the record $(date '+%F %T')" >> $DL
else
  echo "(D) PATCHED NO-CUT CLONE: DIFFERS from the record (joint $(diff $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod | grep -c '^[<>]') lines; dbase content-identical $DBSAME) -- STOP $(date '+%F %T')" >> $DL
  exit 1
fi
rm -rf $SCR/nocut_p
}
fi
# wait for AC power (an 11-30 night died on battery): poll every minute
[[ "${REQUIRE_AC:-1}" == 1 ]] && until pmset -g batt | head -1 | grep -q 'AC Power'; do sleep 60; done   # REQUIRE_AC=0: the principal 2026-12-06 "do it without power cable attached"
export FE_SCRATCH=$SCR FE_RUNSET=rw_oos; unset FE_SRC FE_KEEP FE_LEGS FE_DATA
ORGS=($(python3 -c "import sys; sys.path.insert(0,'$FE/tools'); import score; print(' '.join(score.origins_all()+['2026Q2']))"))
LOG=$FE/runs/rw_oos/batch.log
echo "batch rw_oos T1 | ${#ORGS} origins | record $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | start $(date '+%F %T')" >> $LOG
for O in $ORGS; do
  zsh $FE/tools/run_origin.sh T1 $O > /dev/null 2>&1
  echo "$(date '+%F %T') T1 $O: $(grep -h '^FE_DONE' $FE/runs/rw_oos/T1/$O/walls.txt 2>/dev/null | tail -1 | cut -c1-140) | $(grep -h '^elapsed' $FE/runs/rw_oos/T1/$O/run_origin.log 2>/dev/null | tail -1)" >> $LOG
  rm -rf $SCR/T1_$O
done
echo "batch done $(date '+%F %T')" >> $LOG
( cd $FE && python3 tools/score.py --runset rw_oos --tiers T1 --out results/rw_oos > $FE/runs/rw_oos/score.log 2>&1 )
python3 $FE/tools/check_c1.py $FE/runs/rw_oos/T1/2026Q2 >> $LOG 2>&1
echo "scored $(date '+%F %T')" >> $LOG
