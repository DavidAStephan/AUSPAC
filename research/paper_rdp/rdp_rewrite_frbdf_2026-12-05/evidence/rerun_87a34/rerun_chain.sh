#!/bin/zsh
# rerun_chain.sh -- programme RW: RE-RUN the paper's diagnostic follow-up runs on the model of record, joint 87a34d84bad6 (light record HML1, full
# battery HMF1; HEAD c7b0c8c37 when prepared, 2026-12-14). The paper marks each of them 'not re-measured on 87a34d84bad6'. Every output goes to
# evidence/rerun_87a34/ (this folder); no file of the 2026-12-05..10 evidence is written. Nothing under the live auspac/ is edited: the probes
# run in the Tier D workspace ~/AUSPAC_devws (synced by run_dev.sh's own rsync) or in scratch clones under ~/AUSPAC_rerun87/ (the FW/NW clone
# recipe, research/model_build/programmes/household_net_worth_2026-11-03/tools/nw_clone.sh: rsync + the register + .gitignore + git init + ONE
# commit, and one more commit after the clone's patches). The two scenario runs use the live tree as run_scenario.sh requires; their out/
# folders are moved here so Check SCN never sees them.
#
# RULES: ONE MATLAB at a time, strictly sequential (the chain STOPS if a MATLAB is running at the start, or is still running 10 minutes after a
# step); each MATLAB call is `caffeinate -ims "$AUSPAC_MATLAB" ...`; every run is judged by its report TOKEN, never the exit code; a step that
# fails is logged and the chain CONTINUES (steps that need its output are skipped, logged as SKIPPED). Nothing about mains power is required
# (the battery state is logged only).
#
# USAGE (from anywhere):   zsh research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/rerun_87a34/rerun_chain.sh
#   RR_ONLY="S03,S07"   run only these steps (S00, the preflight, always runs; a dependent step reads its input files from this folder)
#   RR_SKIP="S11,S24"   skip these steps
#   RR_RUNB_FULL=1      also run RUN B's other variants (S22: J1, J5, the singles, consumption 0.04/0.14, H_YG0, J5's 18-arm read), ~46 min
# LOG: rerun_87a34/chain.log (one timestamped START/END line per step with its token); each step's console output in rerun_87a34/steps/<ID>.out.
#
# STEPS (estimated minutes from the 2026-12-05/08 logs' timestamps; total about 5.5 h without S22):
#   S00  preflight: no MATLAB; live joint 87a34d84bad6; the coefficient values re-read from the block reports and the joint; backups   <1
#   S01  python: M4 NFA flows/dilution split on the record's baseline_paths.csv (D06b:682)                                             <1
#   S02  Tier D null RR_NULL (R0 class panel + R0 LR mini; also SYNCS the workspace to the live tree: run_dev.sh's own rsync)          3.5
#   S03  P1: fu_p1_probe (household interest-flow channel R0; business-investment mining split R0 + MCE)                               7
#   S04  RUN A: ffa_u_launch_probe (RERUN_87A34 copy: row HM's hours-per-worker law; exactness guards)                                 2
#   S05  RUN A: ffa_u_launch_multi (RERUN_87A34 copy), eight launches                                                                  2
#   S06  rw_todo_probe (A)-(G) (RERUN_87A34 copy: own report path; + the Q361-Q400 u-gap mean in (E))                                   6
#   S07  LR probe R0, T = 400, with the transition dump, in the workspace (the live lr_* files are guarded by cmp)                     3.5
#   S08  LR probe eps_c, three regimes, T = 200, with the dump (the potential-output path, D07:597)                                    10
#   S09  referee clone + M1 (fiscal u decomposition, R0)                                                                              4
#   S10  M3 (one-lead vs native order-m response, fixed point, MCE)                                                                   12
#   S11  M2 (builder switch, MCE: NONE;AU_L_MKT then the nine other items)                                                            44
#   S12  P1 MCE leg: Tier D FU_AMCE (eps_i, au_hh_kl/kd counterfactuals, R0 + MCE)                                                     18
#   S13  R1 R0: Tier D B (au_s_rho 0.87), C1, C2, A (price speed 0.0263834530, fixed weights), A' (speed only)                         17
#   S14  R1 MCE sweep (record panel computed and cached first)                                                                         37
#   S15  RUN B MCE null FFB_MCE_NULL (paths)                                                                                           7
#   S16  scenario RW_announced_q20_MCE                                                                                                 8
#   S17  R3: clone, order-m patch, dev_panel MCE one-lead (M1REC) then order-m (ORDERM)                                                21
#   S18  R1(a) re-mint: clone, NULL pilot (N2), price speed 0.0263834530, pilot                                                         14
#   S19  R1(a) re-mint Tier D R0 + MCE (the clone's joint as DEV_PATCH)                                                                 10
#   S20  RUN B J2 and J3 (J2 + policy smoothing 0.96), R0 + MCE (the re-minted price block overlaid)                                    19
#   S21  RUN B J4: clone, price 0.0263834530 + consumption 0.07 + hours AUSPAC_LK 0.162838, pilot; Tier D R0, MCE, 18-arm R0 LR        21
#   S22  (RR_RUNB_FULL=1 only) RUN B's other variants                                                                                 46
#   S23  PF gates at the native price speed in the S18 clone (W3e: the forward growth-neutrality test, W03:110 / D03:488)               27
#   S24  scenario RW_announced_q20_HY                                                                                                  18
#   S25  python: r1_tabulate, b_tabulate, lr18_compare, fu_tierd_paths_table                                                           <1
#   S26  final: the live lr_* files byte-identical to their backups (restored if not), git status auspac/ unchanged, summary           <1
set -u
REPO=/Users/davidstephan/Documents/AUSPAC
E=$REPO/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence
RR=$E/rerun_87a34; LOG=$RR/chain.log; SO=$RR/steps
WS=$HOME/AUSPAC_devws; CR=$HOME/AUSPAC_rerun87
REC=87a34d84bad6e9ff0384cc7659fa723a2254aefa; RECH=${REC:0:12}
# ---- chain options, read BEFORE the environment is cleaned
OPT_ONLY=${RR_ONLY:-}; OPT_SKIP=${RR_SKIP:-}; OPT_FULL=${RR_RUNB_FULL:-0}
# ---- the coefficients (S00 re-reads each against its source and STOPS on a mismatch)
PQ=0.0263834530                     # au_ecm_pac_pq native, prices_block_report.txt:260 (row MB's record; the 2026-12-08 runs used 0.024)
PQRER=0.0006859493019014355         # au_pq_rer at PQ: 0.001299961195188203 (joint :1815, speed 0.05) x PQ/0.05 (the rule theta_rer x speed / b0_pQ)
UC="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954"   # R1(c2): OLS 0.9293, loadings x 0.071/0.10926
C1="au_rkb_i10y=0.0546294097164383" # R1(c1): the record's au_rkb_i10y halved
COMMON="au_ecm_pac_l=0.162838,au_ecm_pac_consumption=0.07,au_s_rho=0.87,$UC"   # RUN B common set (J1/J2/J3/J5): hours native, consumption 0.07, RER-gap native
POL="au_taylor_rho=0.96,au_taylor_pi_r=0.0407706024144342"                    # J3: smoothing 0.96, pi_r keeps the long-run 1.019
ARMS18=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
FF=$E/five_fixes/runs; FU=$E/followups/runs; OI=$E/open_items/runs; RF=$E/referee_runs
DPJ=$FF/devpatch_clone_joint.py                    # Tier D DEV_PATCH: replace the workspace joint by FF_JOINT, then FF_SET (reused unchanged)
DPO=$RR/devpatch_pq_remint_overlay_87a34.py        # Tier D DEV_PATCH: overlay the re-minted price block (RR_REMINT_JOINT)
PQJ=$RR/open_items/joint_pqnat.mod; J4J=$RR/five_fixes/joint_ff_j4.mod
mkdir -p $RR $SO $RR/null $RR/followups $RR/five_fixes/logs $RR/five_fixes/clone_outputs $RR/open_items/logs $RR/open_items/clone_outputs \
         $RR/referee/mat $RR/todo $RR/lr/live_backup $RR/scen $RR/pfgn $CR

# ---- environment: clear every model switch / probe variable the calling shell may carry (bv3_ws_read.sh's clean_env), then the one config file
for v in ${(k)parameters[(I)AUSPAC_*]} ${(k)parameters[(I)PF_*]} ${(k)parameters[(I)DEV_*]} ${(k)parameters[(I)MINI_*]} ${(k)parameters[(I)LR_*]} \
         ${(k)parameters[(I)NL5_*]} ${(k)parameters[(I)FF_*]} ${(k)parameters[(I)REF_*]} ${(k)parameters[(I)FU_*]} ${(k)parameters[(I)FFA_*]} \
         ${(k)parameters[(I)RW_*]} ${(k)parameters[(I)CT_*]} ${(k)parameters[(I)R3_*]} ${(k)parameters[(I)SCN_*]} ${(k)parameters[(I)RR_*]}; do
  case $v in AUSPAC_MATLAB|AUSPAC_DYNARE) ;; *) unset $v;; esac
done
cd $REPO || exit 1
source auspac/aux/auspac_env.sh      # AUSPAC_ROOT = the live repo (run_dev.sh and run_scenario.sh read it)
auspac_keepawake                     # caffeinate -ims for the life of this shell (auspac_env.sh), on top of each call's own caffeinate

# ---- logging and step control
log() { echo "[$(date '+%F %T')] $*" >> $LOG; echo "[$(date '+%F %T')] $*"; }
CUR=""; ST=""; TOKS=""
tok()  { TOKS="${TOKS:+$TOKS | }$*"; }                 # a token line for this step (the run's own words)
bad()  { ST=FAIL; TOKS="${TOKS:+$TOKS | }FAIL: $*"; }  # a failure: logged, the chain continues
skip() { ST=SKIPPED; TOKS="${TOKS:+$TOKS | }SKIPPED: $*"; }
no_matlab() { ! pgrep -f MATLAB > /dev/null; }
wait_matlab() {   # MATLAB can linger at teardown (segfault, §1.-66): wait up to 10 minutes, else STOP the chain (one MATLAB at a time)
  local n=0; while ! no_matlab; do sleep 10; n=$((n+10)); [ $n -ge 600 ] && { log "CHAIN STOP: a MATLAB process is still running 10 minutes after step $CUR ($(pgrep -fl MATLAB | head -2 | cut -c1-120 | tr '\n' ' '))"; exit 2; }; done
}
want() { local id=$1; [ "$id" = S00 ] && return 0   # the preflight (and its fresh backups) always runs
  [[ -n "$OPT_ONLY" && ",$OPT_ONLY," != *",$id,"* ]] && return 1; [[ ",$OPT_SKIP," == *",$id,"* ]] && return 1; return 0; }
run_step() {   # run_step <ID> <function> <description> <estimate minutes>
  local id=$1 fn=$2 desc=$3 est=$4; want $id || return 0
  wait_matlab; CUR=$id; ST=OK; TOKS=""; local t0=$(date +%s)
  log "$id START -- $desc (estimated $est min)"
  $fn > $SO/$id.out 2>&1
  local dt=$(( $(date +%s) - t0 )); wait_matlab
  log "$id END $ST ($((dt/60))m$((dt%60))s) -- TOKEN: ${TOKS:-<no token>}"
}
fresh() { [ -f "$1" ] && [ "$1" -nt $SO/.mark_$CUR ]; }   # a report written by THIS step
mark() { : > $SO/.mark_$CUR; sleep 1; }

# ---- helpers
ws_same() {   # the workspace holds the live record's model, baseline, launch calibration, impulses and database
  local f; for f in auspac/model/consumption_joint.mod auspac/parity/auspac_baseline.m auspac/parity/rebase_calibration.txt \
      auspac/probes/class_table_report.txt auspac/probes/class_table_paths.csv auspac/data/dbase_updated.mat auspac/data/dbase.mat; do
    cmp -s $REPO/$f $WS/$f || { echo "workspace differs from live: $f"; return 1; }; done
}
ws_ready() {   # sync by the documented route only (a Tier D null run: run_dev.sh's rsync + the live joint copied in) when the workspace differs
  ws_same && return 0
  local L=RR_SYNC_$(date +%H%M%S); echo "re-syncing the workspace with a Tier D null ($L)"
  ( cd $REPO && caffeinate -ims zsh auspac/run_dev.sh $L > $RR/null/$L.out 2>&1 ); wait_matlab
  grep -q "DEV $L: DONE" $RR/null/$L.out || { echo "the sync null $L did not finish"; return 1; }
  ws_same
}
ws_matlab() {  # ws_matlab <log> <MATLAB command> [ENV=VAL ...] -- one MATLAB in the workspace tree, AUSPAC_ROOT = the workspace
  local lg=$1 cmd=$2; shift 2
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env "$@" caffeinate -ims "$AUSPAC_MATLAB" -batch "$cmd" ) > $lg 2>&1
}
tierd() {      # tierd <outdir> <label> [ENV=VAL ...] -- one Tier D call (auspac/run_dev.sh) from the repo root; copies its logs and R0 screen
  local O=$1 L=$2; shift 2; mkdir -p $O; local mk=$O/.mark_$L; : > $mk; sleep 1
  ( cd $REPO && env "$@" caffeinate -ims zsh auspac/run_dev.sh $L > $O/$L.out 2>&1 ); wait_matlab
  [ $WS/auspac/probes/class_table_r0_screen.txt -nt $mk ] && cp $WS/auspac/probes/class_table_r0_screen.txt $O/${L}_r0_screen.txt
  local LG=$(ls -t $WS/auspac/ledger/logs/DEV_${L}_*.log 2>/dev/null | head -1); [ -n "$LG" ] && [ $LG -nt $mk ] && cp ${LG%.log}* $O/ 2>/dev/null
  rm -f $mk
  local t=$(grep -h "^DEV $L: DONE\|^DEV $L: STOP" $O/$L.out | tail -1 | cut -c1-150)
  local s=$(grep -hE '^R0 SCREEN DIFF|^DEV PANEL DIFF|^LR NEUTRALITY PROBE' $O/$L.out | cut -c1-100 | tr '\n' ';')
  if [[ "$t" == "DEV $L: DONE"* ]]; then
    grep -q "did not finish" $O/$L.out && { bad "$L: DONE but a panel did not finish: $(grep -h 'did not finish' $O/$L.out | head -2 | cut -c1-120 | tr '\n' ' ')"; return 1; }
    tok "$L: $s ${t:0:30}"; return 0
  else bad "$L: ${t:-no DONE token} $s (read $O/$L.out)"; return 1; fi
}
mk_clone() {   # mk_clone <~/AUSPAC_rerun87/<name>/clone> -- the FW/NW recipe; asserts the clone's joint is the live record
  local C=$1; [[ "$C" == $CR/*/clone ]] || { echo "mk_clone: $C is not under $CR/*/clone"; return 1; }
  rm -rf $C; mkdir -p $C/archive $C/research/comparators/comparator_overlays_2026-09-29
  rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/
  rsync -a $REPO/data/ $C/data/; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
  local RD; for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
    [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
  done
  cp $REPO/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
  cp "$REPO/research/open project issues.md" $C/research/; cp $REPO/.gitignore $C/.gitignore
  ( cd $C && git init -q . && git add -A auspac research archive data > /dev/null 2>&1 && \
    git -c user.email=clone@local -c user.name=clone commit -q -m "rerun_87a34 scratch clone of live HEAD $(git -C $REPO rev-parse --short HEAD), joint $RECH" > /dev/null 2>&1 )
  [ "$(git hash-object $C/auspac/model/consumption_joint.mod)" = "$REC" ] || { echo "mk_clone: the clone's joint is not $RECH"; return 1; }
  echo "mk_clone: $C at joint $RECH, commit $(git -C $C rev-parse --short HEAD)"
}
clone_commit() { git -C $1 -c user.email=clone@local -c user.name=clone commit -qam "$2" > /dev/null 2>&1; echo "clone commit $(git -C $1 rev-parse --short HEAD): $2"; }
joint_has() {  # joint_has <joint> name=value ... -- each name has exactly one numeric assignment equal to value (relative 1e-12)
  python3 - "$@" <<'PY'
import re, sys
t = open(sys.argv[1]).read(); bad = 0
for kv in sys.argv[2:]:
    n, v = kv.split('='); m = re.findall(r'(?m)^\s*' + re.escape(n) + r'\s*=\s*([-+0-9.eE]+)\s*;', t)
    ok = len(m) == 1 and abs(float(m[0]) - float(v)) <= 1e-12 * max(1.0, abs(float(v))); bad += not ok
    print('%s = %s (want %s): %s' % (n, m, v, 'ok' if ok else 'MISMATCH'))
sys.exit(1 if bad else 0)
PY
}
pilot_ok() {   # pilot_ok <log> <clone> -- the pilot's verdict: no 'PILOT: ABORTED', a FRESH gate report reading ALL PASS
  grep -q "PILOT: ABORTED" $1 && { echo "PILOT: ABORTED $(grep -h -A3 'PILOT: ABORTED' $1 | head -4 | cut -c1-160 | tr '\n' ' ')"; return 1; }
  [ -f $2/auspac/gates/pilot_gate_report.txt ] && [ $2/auspac/gates/pilot_gate_report.txt -nt $SO/.mark_$CUR ] || { echo "no fresh pilot gate report"; return 1; }
  grep -q "PILOT GATE: ALL PASS" $2/auspac/gates/pilot_gate_report.txt || { echo "pilot gate not ALL PASS: $(grep -h 'FAIL' $2/auspac/gates/pilot_gate_report.txt | head -2 | cut -c1-160 | tr '\n' ' ')"; return 1; }
}
live_lr_guard() {   # the record's tracked lr_neutrality_report.txt / lr_transition_dump.txt must stay byte-identical to the S00 backups
  local f r=0; for f in lr_neutrality_report.txt lr_transition_dump.txt; do
    if ! cmp -s $REPO/auspac/probes/$f $RR/lr/live_backup/$f; then cp $RR/lr/live_backup/$f $REPO/auspac/probes/$f
      cmp -s $REPO/auspac/probes/$f $RR/lr/live_backup/$f && echo "live $f had CHANGED: RESTORED byte-identical" || { echo "live $f CHANGED and the restore FAILED"; r=1; }
    else echo "live $f byte-identical to its backup"; fi
  done; return $r
}

# ================================================================== the steps
s00() {
  no_matlab || { bad "a MATLAB is running"; return 1; }
  local h=$(git hash-object auspac/model/consumption_joint.mod); [ "$h" = "$REC" ] || { bad "live joint is ${h:0:12}, not $RECH"; return 1; }
  echo "live HEAD $(git rev-parse --short HEAD); joint $RECH; $(pmset -g batt 2>/dev/null | tail -1 | cut -c1-70) (logged only)"
  python3 - "$PQ" "$PQRER" <<'PY' || { bad "a coefficient does not match its source (read steps/S00.out)"; return 1; }
import re, sys
PQ, PQRER = float(sys.argv[1]), float(sys.argv[2]); R = '/Users/davidstephan/Documents/AUSPAC/auspac/'
J = open(R + 'model/consumption_joint.mod').read()
def jv(n): m = re.findall(r'(?m)^\s*' + n + r'\s*=\s*([-+0-9.eE]+)\s*;', J); assert len(m) == 1, n; return float(m[0])
def rv(f, rx): m = re.search(rx, open(R + 'blocks/' + f).read()); assert m, (f, rx); return float(m.group(1))
chk = [('au_ecm_pac_pq native (prices_block_report)', rv('prices_block_report.txt', r'au_ecm_pac_pq\s+native \+([0-9.]+)'), PQ, 1e-10),
       ('au_pq_rer record (joint)', jv('au_pq_rer'), 0.001299961195188203, 1e-18), ('au_ecm_pac_pq record (joint)', jv('au_ecm_pac_pq'), 0.05, 0),
       ('au_pq_rer at PQ', jv('au_pq_rer') * PQ / jv('au_ecm_pac_pq'), PQRER, 1e-16),
       ('au_s_rho native (financial_block_report)', rv('financial_block_report.txt', r'au_s_rho native \+([0-9.]+)'), 0.866258, 1e-6),
       ('au_rkb_ar_L1 OLS (financial_block_report)', rv('financial_block_report.txt', r'OLS au_rkb_ar_L1\s*:\s*\+([0-9.]+)'), 0.9292552489, 1e-9),
       ('au_ecm_pac_l native (employment_block_report)', rv('employment_block_report.txt', r'au_ecm_pac_l\s+native \+([0-9.]+)'), 0.1628380502, 1e-9),
       ('au_rkb_i10y record', jv('au_rkb_i10y'), 0.1092588194328766, 1e-16), ('au_rkb_ar_L1 record', jv('au_rkb_ar_L1'), 0.8907411805671234, 1e-16),
       ('au_rkb_rpk x 0.071/i10y', jv('au_rkb_rpk') * 0.071 / jv('au_rkb_i10y'), 0.175647468, 1e-9),
       ('au_rkb_cgk x 0.071/i10y', jv('au_rkb_cgk') * 0.071 / jv('au_rkb_i10y'), 0.0700486, 1e-9),
       ('au_rkb_cit x 0.071/i10y', jv('au_rkb_cit') * 0.071 / jv('au_rkb_i10y'), 0.250924954, 1e-9),
       ('au_rkb_fisher record = i10y', jv('au_rkb_fisher'), jv('au_rkb_i10y'), 0), ('au_rkb_i10y / 2 (C1)', jv('au_rkb_i10y') / 2, 0.0546294097164383, 1e-16),
       ('au_s_rho record', jv('au_s_rho'), 0.775, 0), ('au_ecm_pac_l record', jv('au_ecm_pac_l'), 0.3, 0), ('au_ecm_pac_consumption record', jv('au_ecm_pac_consumption'), 0.12, 0),
       ('au_taylor_rho record', jv('au_taylor_rho'), 0.92, 0), ('au_taylor_pi_r x 0.04/0.08 (J3)', jv('au_taylor_pi_r') * (1 - 0.96) / (1 - jv('au_taylor_rho')), 0.0407706024144342, 1e-15),
       ('au_hh_kl record (P1 null-set 0.1550)', jv('au_hh_kl'), 0.155, 0)]
bad = 0
for n, a, b, tol in chk:
    ok = abs(a - b) <= tol; bad += not ok; print('%-48s %.16g vs %.16g : %s' % (n, a, b, 'ok' if ok else 'MISMATCH'))
sys.exit(1 if bad else 0)
PY
  tok "values verified against the block reports and the joint (S00.out)"
  cp auspac/probes/lr_neutrality_report.txt auspac/probes/lr_transition_dump.txt $RR/lr/live_backup/ || { bad "backup of the live lr_* files failed"; return 1; }
  git status --porcelain auspac/ > $RR/git_status_auspac_before.txt
  tok "live lr_* backed up; git status auspac/ snapshot ($(wc -l < $RR/git_status_auspac_before.txt | tr -d ' ') lines)"
}
s01() {
  python3 $RF/m4_nfa_baseline.py > $RR/referee/M4_nfa_baseline.txt 2>&1 && grep -q "mod_sha1 $REC" $RR/referee/M4_nfa_baseline.txt \
    && tok "M4: $(grep -h 'Q0-Q200' $RR/referee/M4_nfa_baseline.txt | head -1 | tr -s ' ')" || bad "m4_nfa_baseline.py (read referee/M4_nfa_baseline.txt)"
}
s02() {
  tierd $RR/null RR_NULL || return 1
  cp $RR/null/RR_NULL_r0_screen.txt $RR/open_items/logs/ 2>/dev/null
  ws_same || bad "after the null the workspace still differs from live"
}
s03() {
  ws_ready || { bad "workspace not synced"; return 1; }; mark
  ws_matlab $RR/followups/fu_p1.log "addpath('$FU'); fu_p1_probe" FU_WS=$WS FU_LIVE_JOINT=$REPO/auspac/model/consumption_joint.mod \
      FU_OUT=$RR/followups/fu_p1_report.txt FU_OUT_CSV=$RR/followups/fu_p1_paths.csv
  fresh $RR/followups/fu_p1_report.txt && grep -q "FU P1: DONE" $RR/followups/fu_p1_report.txt && tok "$(grep -h 'FU P1: DONE' $RR/followups/fu_p1_report.txt | cut -c1-90)" \
    || bad "FU P1: $(grep -h 'FU P1: ABORTED' $RR/followups/fu_p1_report.txt 2>/dev/null | cut -c1-150)"
}
s04() {
  ws_ready || { bad "workspace not synced"; return 1; }; mark
  ws_matlab $RR/five_fixes/logs/ffa_u_launch.log "addpath('$RR/five_fixes'); ffa_u_launch_probe" FFA_WS=$WS FFA_LIVE_JOINT=$REPO/auspac/model/consumption_joint.mod \
      FFA_OUT=$RR/five_fixes/ffa_u_launch_report.txt FFA_OUT_CSV=$RR/five_fixes/ffa_u_launch_paths.csv
  fresh $RR/five_fixes/ffa_u_launch_report.txt && grep -q "FFA PROBE: DONE" $RR/five_fixes/ffa_u_launch_report.txt \
    && tok "$(grep -h 'FFA PROBE: DONE' $RR/five_fixes/ffa_u_launch_report.txt | cut -c1-90) | dU Q1 $(grep -h 'Delta AU_U (simulated)' $RR/five_fixes/ffa_u_launch_report.txt | awk '{print $NF}')" \
    || bad "FFA PROBE: $(grep -h 'FFA PROBE: ABORTED' $RR/five_fixes/ffa_u_launch_report.txt 2>/dev/null | cut -c1-170)"
}
s05() {
  ws_ready || { bad "workspace not synced"; return 1; }; mark
  ws_matlab $RR/five_fixes/logs/ffa_u_launch_multi.log "addpath('$RR/five_fixes'); ffa_u_launch_multi" FFA_WS=$WS FFA_LIVE_JOINT=$REPO/auspac/model/consumption_joint.mod \
      FFA_LAUNCHES=2023Q2,2024Q2,2024Q4,2025Q2,2025Q3,2025Q4,2026Q1,2026Q2 FFA_OUT=$RR/five_fixes/ffa_u_launch_multi_report.txt
  fresh $RR/five_fixes/ffa_u_launch_multi_report.txt && grep -q "FFA MULTI: DONE" $RR/five_fixes/ffa_u_launch_multi_report.txt && tok "FFA MULTI: DONE" \
    || bad "FFA MULTI: $(grep -h 'FFA MULTI: ABORTED' $RR/five_fixes/ffa_u_launch_multi_report.txt 2>/dev/null | cut -c1-170)"
}
s06() {
  ws_ready || { bad "workspace not synced"; return 1; }; mark
  ws_matlab $RR/todo/rw_todo_probe.log "run('$RR/todo/run_rw_todo_probe_87a34.m')" RW_ROOT=$WS RW_TODO_OUT=$RR/todo/rw_todo_probe_report.txt
  fresh $RR/todo/rw_todo_probe_report.txt && grep -q "RW TODO PROBE: DONE" $RR/todo/rw_todo_probe_report.txt \
    && tok "$(head -1 $RR/todo/rw_todo_probe_report.txt | cut -c1-60) | RW TODO PROBE: DONE" || bad "rw_todo probe: $(grep -h 'ABORTED' $RR/todo/rw_todo_probe.log | head -1 | cut -c1-170)"
}
lr_ws() {     # lr_ws <out stem> [ENV=VAL ...] -- lr_probe.m in the workspace; copies its report and dump; guards the live lr_* files
  local st=$1; shift
  ws_ready || { bad "workspace not synced"; return 1; }; mark
  ws_matlab $RR/lr/$st.log "run('auspac/probes/run_lr_probe.m')" "$@" LR_DUMP=1
  local rp=$WS/auspac/probes/lr_neutrality_report.txt dp=$WS/auspac/probes/lr_transition_dump.txt
  if fresh $rp && grep -q '^LR NEUTRALITY PROBE' $rp && grep -q "consumption_joint.mod $RECH" $rp; then
    cp $rp $RR/lr/${st}_report.txt; fresh $dp && cp $dp $RR/lr/${st}_dump.txt || bad "no fresh transition dump"
    tok "$(grep -h '^LR NEUTRALITY PROBE' $rp | tail -1 | cut -c1-120)"
  else bad "LR report missing, stale, cut short or not on $RECH (read lr/$st.log)"; fi
  local g; g=$(live_lr_guard) || bad "$g"; tok "$(echo $g | tr '\n' ';')"
}
s07() { lr_ws lr_R0_q400 LR_REGIMES=R0 LR_T=400; }
s08() { lr_ws lr_3reg_eps_c LR_ARMS=eps_c; }
s09() {
  mk_clone $CR/ref/clone || { bad "referee clone"; return 1; }; touch $RR/referee/.clone_ok; mark
  REF_WS=$CR/ref/clone zsh $RR/run_ws_87a34.sh ref_m1_fiscal_u
  fresh $RR/referee/M1_fiscal_u.txt && grep -q "REF M1: DONE" $RR/referee/M1_fiscal_u.txt && tok "REF M1: DONE ($(grep -h '^CONTROL: max|GDP' $RR/referee/M1_fiscal_u.txt | cut -c1-100))" \
    || bad "REF M1 (read referee/ref_m1_fiscal_u.log; $(grep -h '^REF M1' $RR/referee/ref_m1_fiscal_u.log | tail -1))"
}
s10() {
  [ -f $RR/referee/.clone_ok ] || { skip "no referee clone (S09)"; return 0; }; mark
  REF_WS=$CR/ref/clone REF_MT=100 REF_ITER=6 zsh $RR/run_ws_87a34.sh ref_m3_native
  fresh $RR/referee/M3_native_response.txt && grep -q "REF M3: DONE" $RR/referee/M3_native_response.txt && tok "$(grep -h 'REF M3:' $RR/referee/M3_native_response.txt | cut -c1-100)" \
    || bad "REF M3: $(grep -h 'REF M3' $RR/referee/M3_native_response.txt $RR/referee/ref_m3_native.log 2>/dev/null | tail -1 | cut -c1-120)"
}
s11() {
  [ -f $RR/referee/.clone_ok ] || { skip "no referee clone (S09)"; return 0; }
  python3 $RF/patch_builder_clone.py $CR/ref/clone/auspac/model/build_joint_mce.m || { bad "patch_builder_clone.py anchors"; return 1; }
  clone_commit $CR/ref/clone "referee M2: AUSPAC_REF_BACKWARD verb (patch_builder_clone.py)"; mark
  REF_WS=$CR/ref/clone REF_MT=100 REF_VARIANTS='NONE;AU_L_MKT' zsh $RR/run_ws_87a34.sh ref_m2_switch ref_m2_first
  wait_matlab
  REF_WS=$CR/ref/clone REF_MT=100 REF_VARIANTS='AU_HH_COR;AU_IB_NM;AU_IH;AU_IB_M;AU_PQ_NM;PVU;PIE;PVYH;AU_HH_COR,AU_IB_M,AU_IB_NM,AU_IH,AU_PQ_NM,PVYH,PIE,PVU' \
    zsh $RR/run_ws_87a34.sh ref_m2_switch ref_m2_second
  local n=$(grep -c "REF M2: DONE" $RR/referee/M2_switch.txt 2>/dev/null); [ "${n:-0}" -ge 2 ] && fresh $RR/referee/M2_switch.txt \
    && tok "REF M2: DONE x$n; $(grep -c 'FAILED\|REFUSED' $RR/referee/M2_switch.txt) FAILED/REFUSED rows" || bad "REF M2: $n of 2 DONE tokens (read referee/ref_m2_*.log)"
}
s12() {
  rm -f $RR/followups/FU_AMCE_paths.txt
  tierd $RR/followups FU_AMCE DEV_MCE=1 DEV_CERTS=eps_i DEV_SKIP_LR=1 DEV_PATHS=$RR/followups/FU_AMCE_paths.txt \
    DEV_SWEEP="au_hh_kl=0.1550;au_hh_kl=0;au_hh_kd=0;au_hh_kl=0,au_hh_kd=0"
}
s13() {
  local O=$RR/open_items/logs
  tierd $O OIR1_B_SRHO DEV_SET="au_s_rho=0.87"
  tierd $O OIR1_C1_AIHALF DEV_SET="$C1"
  tierd $O OIR1_C2_RHO929 DEV_SET="$UC"
  tierd $O OIR1_A_PQNAT DEV_SET="au_ecm_pac_pq=$PQ,au_pq_rer=$PQRER"
  tierd $O OIR1_A_PQNAT_RERFIX DEV_SET="au_ecm_pac_pq=$PQ"
  return 0
}
s14() {
  tierd $RR/open_items/logs OIR1_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_SWEEP="au_s_rho=0.775;au_s_rho=0.87;$C1;$UC;au_ecm_pac_pq=$PQ,au_pq_rer=$PQRER"
  local rc=$WS/devcache/record_${RECH}_R200_M100_R0MCE_all.csv
  [ -s $rc ] && cp $rc $RR/open_items/logs/ && cp $rc $RR/five_fixes/logs/ && tok "record panel $(basename $rc) copied" || bad "no cached record panel $rc"
}
s15() { rm -f $RR/five_fixes/logs/FFB_MCE_NULL_paths.txt; tierd $RR/five_fixes/logs FFB_MCE_NULL DEV_MCE=1 DEV_SET="au_s_rho=0.775" DEV_PATHS=$RR/five_fixes/logs/FFB_MCE_NULL_paths.txt; }
scen() {      # scen <MCE|HY>
  local N=RW_announced_q20_$1 out=$REPO/auspac/scenario/out/RW_announced_q20_$1
  [ -e $out ] && { mv $out $RR/scen/preexisting_${N}_$(date +%H%M%S); echo "a pre-existing $out was moved into scen/"; }
  mark; ( cd $REPO && zsh auspac/scenario/run_scenario.sh $E/specs/$N.json ) > $RR/scen/$N.log 2>&1
  if fresh $out/report.txt; then tok "$(head -1 $out/report.txt | cut -c1-100) | $(grep -h '^C-DISC' $RR/scen/$N.log | cut -c1-70)"
    head -1 $out/report.txt | grep -q "WALLS PASS" || bad "the report does not read WALLS PASS"
  else bad "no fresh $out/report.txt (read scen/$N.log)"; fi
  [ -d $out ] && { rm -rf $RR/scen/out_$N; mv $out $RR/scen/out_$N; }
}
s16() { scen MCE; }
s17() {
  local C=$CR/r3/clone O=$RR/open_items/logs
  mk_clone $C || { bad "R3 clone"; return 1; }
  python3 $RR/patch_orderm_clone_87a34.py $C || { bad "patch_orderm_clone_87a34.py anchors"; return 1; }
  clone_commit $C "R3: AUSPAC_REF_ORDERM switch (patch_orderm_clone_87a34.py)"
  RR_CLONE=$C RR_LOGS=$O zsh $RR/run_clone_87a34.sh panel M1REC 0; wait_matlab
  grep -q "DEV PANEL: DONE" $O/R3_M1REC.log && tok "M1REC: DEV PANEL: DONE" || bad "M1REC panel (read open_items/logs/R3_M1REC.log)"
  cp $C/auspac/model/consumption_joint_mce.mod $O/R3_mce_m1.mod
  git -C $C diff --quiet -- auspac/model/consumption_joint_mce.mod && tok "one-lead MCE build IDENTICAL to the tracked consumption_joint_mce.mod" || tok "one-lead MCE build DIFFERS from the tracked file (read the diff in the clone)"
  RR_CLONE=$C RR_LOGS=$O zsh $RR/run_clone_87a34.sh panel ORDERM 1; wait_matlab
  grep -q "DEV PANEL: DONE" $O/R3_ORDERM.log && tok "ORDERM: DEV PANEL: DONE" || bad "ORDERM panel (read open_items/logs/R3_ORDERM.log)"
  cp $C/auspac/model/consumption_joint_mce.mod $O/R3_mce_orderm.mod 2>/dev/null
}
s18() {
  local C=$CR/pq/clone O=$RR/open_items/logs; rm -f $PQJ $RR/open_items/.pq_ok
  mk_clone $C || { bad "R1(a) clone"; return 1; }; mark
  RR_CLONE=$C RR_LOGS=$O zsh $RR/run_clone_87a34.sh pilot R1A_n2_pilot; wait_matlab
  local m; if m=$(pilot_ok $O/R1A_n2_pilot.log $C); then
    local h=$(git hash-object $C/auspac/model/consumption_joint.mod)
    [ "$h" = "$REC" ] && tok "N2: the unedited clone's pilot returns $RECH byte for byte: PASS" || tok "N2 WARNING: the unedited clone's pilot returns ${h:0:12}, not $RECH (the re-mint diff then carries more than the speed)"
  else bad "N2 null pilot: $m"; fi
  python3 $RR/patch_pq_speed_clone_87a34.py $C $PQ || { bad "patch_pq_speed_clone_87a34.py anchors"; return 1; }
  clone_commit $C "R1(a): price speed $PQ (patch_pq_speed_clone_87a34.py)"; mark
  RR_CLONE=$C RR_LOGS=$O zsh $RR/run_clone_87a34.sh pilot R1A_remint_pilot; wait_matlab
  if m=$(pilot_ok $O/R1A_remint_pilot.log $C); then
    cp $C/auspac/model/consumption_joint.mod $PQJ; diff $REPO/auspac/model/consumption_joint.mod $PQJ > $RR/open_items/R1A_remint_joint_diff.txt
    cp $C/auspac/gates/pilot_gate_report.txt $C/auspac/blocks/prices_block_report.txt $RR/open_items/clone_outputs/ 2>/dev/null
    git -C $C diff --stat > $RR/open_items/clone_outputs/clone_git_diff_stat.txt 2>&1
    local nl=$(grep -c '^>' $RR/open_items/R1A_remint_joint_diff.txt)
    joint_has $PQJ au_ecm_pac_pq=$PQ au_pq_rer=$PQRER || bad "the re-minted joint does not carry the native price speed and its au_pq_rer"
    touch $RR/open_items/.pq_ok; tok "PILOT GATE: ALL PASS; joint $(git hash-object $PQJ | cut -c1-12), $nl lines differ from the record"
  else bad "R1(a) pilot: $m"; fi
}
s19() {
  [ -f $RR/open_items/.pq_ok ] || { skip "no re-minted joint (S18)"; return 0; }
  tierd $RR/open_items/logs OIR1_A_REMINT DEV_PATCH=$DPJ FF_JOINT=$PQJ FF_SET=
  tierd $RR/open_items/logs OIR1_A_REMINT_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$DPJ FF_JOINT=$PQJ FF_SET=
  return 0
}
s20() {
  [ -f $RR/open_items/.pq_ok ] || { skip "no re-minted joint (S18)"; return 0; }
  local O=$RR/five_fixes/logs; rm -f $O/FFB_J2_MCE_paths.txt $O/FFB_J3_MCE_paths.txt
  tierd $O FFB_J2_R0 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$COMMON"
  tierd $O FFB_J2_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$COMMON" DEV_PATHS=$O/FFB_J2_MCE_paths.txt
  tierd $O FFB_J3_R0 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$COMMON,$POL"
  tierd $O FFB_J3_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$COMMON,$POL" DEV_PATHS=$O/FFB_J3_MCE_paths.txt
  return 0
}
s21() {
  local C=$CR/ff/clone O=$RR/five_fixes/logs; rm -f $J4J $RR/five_fixes/.j4_ok
  mk_clone $C || { bad "J4 clone"; return 1; }
  python3 $RR/patch_pq_speed_clone_87a34.py $C $PQ && python3 $RR/patch_ff_clone_87a34.py $C 0.07 || { bad "J4 clone patch anchors"; return 1; }
  clone_commit $C "J4: price speed $PQ, consumption speed 0.07 (hours by AUSPAC_LK at the pilot)"; mark
  AUSPAC_LK=0.162838 RR_CLONE=$C RR_LOGS=$O zsh $RR/run_clone_87a34.sh pilot FFB_J4_pilot; wait_matlab
  local m; if m=$(pilot_ok $O/FFB_J4_pilot.log $C); then
    cp $C/auspac/model/consumption_joint.mod $J4J; diff $REPO/auspac/model/consumption_joint.mod $J4J > $RR/five_fixes/J4_joint_diff.txt
    cp $C/auspac/gates/pilot_gate_report.txt $C/auspac/blocks/{employment,consumption,prices}_block_report.txt $RR/five_fixes/clone_outputs/ 2>/dev/null
    git -C $C diff --stat > $RR/five_fixes/clone_outputs/clone_git_diff_stat.txt 2>&1
    joint_has $J4J au_ecm_pac_pq=$PQ au_pq_rer=$PQRER au_ecm_pac_consumption=0.07 au_ecm_pac_l=0.162838 && touch $RR/five_fixes/.j4_ok || bad "the J4 joint does not carry the three speeds (read steps/S21.out)" tok "J4 PILOT GATE: ALL PASS; joint $(git hash-object $J4J | cut -c1-12), $(grep -c '^>' $RR/five_fixes/J4_joint_diff.txt) lines differ"
  else bad "J4 pilot: $m"; return 1; fi
  [ -f $RR/five_fixes/.j4_ok ] || return 1
  rm -f $O/FFB_J4_MCE_paths.txt
  tierd $O FFB_J4_R0 DEV_PATCH=$DPJ FF_JOINT=$J4J FF_SET="au_s_rho=0.87,$UC"
  tierd $O FFB_J4_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$DPJ FF_JOINT=$J4J FF_SET="au_s_rho=0.87,$UC" DEV_PATHS=$O/FFB_J4_MCE_paths.txt
  tierd $O FFB_J4_LR18 DEV_LR_ARMS=$ARMS18 DEV_PATCH=$DPJ FF_JOINT=$J4J FF_SET="au_s_rho=0.87,$UC"
  return 0
}
s22() {
  [ "$OPT_FULL" = 1 ] || { skip "RR_RUNB_FULL is not 1"; return 0; }
  [ -f $RR/open_items/.pq_ok ] || { skip "no re-minted joint (S18)"; return 0; }
  local O=$RR/five_fixes/logs NOH="au_ecm_pac_consumption=0.07,au_s_rho=0.87,$UC"
  local C04="au_ecm_pac_l=0.162838,au_ecm_pac_consumption=0.04,au_s_rho=0.87,$UC" C14="au_ecm_pac_l=0.162838,au_ecm_pac_consumption=0.14,au_s_rho=0.87,$UC"
  rm -f $O/FFB_J1_MCE_paths.txt $O/FFB_J2C04_MCE_paths.txt $O/FFB_J2C14_MCE_paths.txt $O/FFB_J5_MCE_paths.txt
  tierd $O FFB_J1_MCE DEV_MCE=1 DEV_SET="$COMMON,au_ecm_pac_pq=$PQ,au_pq_rer=$PQRER" DEV_PATHS=$O/FFB_J1_MCE_paths.txt
  tierd $O FFB_SINGLES_MCE DEV_MCE=1 DEV_SWEEP="au_ecm_pac_l=0.162838;au_ecm_pac_consumption=0.07"
  tierd $O FFB_J2C04_MCE DEV_MCE=1 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$C04" DEV_PATHS=$O/FFB_J2C04_MCE_paths.txt
  tierd $O FFB_J2C14_MCE DEV_MCE=1 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$C14" DEV_PATHS=$O/FFB_J2C14_MCE_paths.txt
  tierd $O FFB_J5_R0 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$NOH"
  tierd $O FFB_J5_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$NOH" DEV_PATHS=$O/FFB_J5_MCE_paths.txt
  tierd $O FFB_J5_LR18 DEV_LR_ARMS=$ARMS18 DEV_PATCH=$DPO RR_REMINT_JOINT=$PQJ DEV_SET="$NOH"
  tierd $O FFB_H_YG0 DEV_SET="au_ecm_pac_l=0.162838,au_l_ygap_sr=0"
  return 0
}
s23() {
  [ -f $RR/open_items/.pq_ok ] || { skip "no re-minted clone (S18)"; return 0; }
  local C=$CR/pq/clone; [ "$(git hash-object $C/auspac/model/consumption_joint.mod)" = "$(git hash-object $PQJ)" ] || { bad "the S18 clone no longer holds the re-minted joint"; return 1; }
  cp $REPO/auspac/gates/pf_gates_auspac_report.txt $RR/pfgn/pf_gates_record_report.txt; mark
  RR_CLONE=$C RR_LOGS=$RR/pfgn zsh $RR/run_clone_87a34.sh pfgates pf_gates_pqnat; wait_matlab
  local rp=$C/auspac/gates/pf_gates_auspac_report.txt
  if fresh $rp && grep -q '^PF GATES (auspac' $rp; then cp $rp $RR/pfgn/pf_gates_pqnat_report.txt
    tok "$(grep -h '^PF GATES (auspac' $rp | cut -c1-90) | $(grep -hE 'WALL W1 |WALL W2 |WALL W3e' $rp | tr -s ' ' | tr '\n' ';')"
  else bad "no fresh, complete PF gate report (read pfgn/pf_gates_pqnat.log)"; fi
}
s24() { scen HY; }
s25() {
  ( cd $RR/open_items && python3 r1_tabulate.py $(ls $RR/open_items/logs/DEV_OIR1_A_REMINT_MCE_*_v1.csv 2>/dev/null | tail -1) > R1_tables.md 2>&1 ) && tok "R1_tables.md" || bad "r1_tabulate.py"
  ( cd $RR/five_fixes && python3 b_tabulate.py > b_tabulate.out 2>&1 ) && tok "B_tables.md" || bad "b_tabulate.py (read five_fixes/b_tabulate.out)"
  [ -f $RR/five_fixes/logs/FFB_J4_LR18.out ] && { python3 $FF/lr18_compare.py $RR/five_fixes/logs/FFB_J4_LR18.out > $RR/five_fixes/logs/FFB_J4_LR18_compare.txt 2>&1 && tok "J4 LR18: $(head -1 $RR/five_fixes/logs/FFB_J4_LR18_compare.txt)"; }
  [ -f $RR/five_fixes/logs/FFB_J5_LR18.out ] && python3 $FF/lr18_compare.py $RR/five_fixes/logs/FFB_J5_LR18.out > $RR/five_fixes/logs/FFB_J5_LR18_compare.txt 2>&1
  [ -s $RR/followups/FU_AMCE_paths.txt ] && { python3 $FU/fu_tierd_paths_table.py $RR/followups/FU_AMCE_paths.txt "null-set au_hh_kl=0.1550,au_hh_kl=0,au_hh_kd=0,kl=kd=0" consumption_pct,business_investment_pct \
      > $RR/followups/FU_AMCE_consumption_table.txt 2>&1 && tok "FU_AMCE_consumption_table.txt"; }
  return 0
}
s26() {
  local g; g=$(live_lr_guard) || bad "$g"; tok "$(echo $g | tr '\n' ';')"
  git status --porcelain auspac/ > $RR/git_status_auspac_after.txt
  cmp -s $RR/git_status_auspac_before.txt $RR/git_status_auspac_after.txt && tok "git status auspac/ unchanged" || { bad "git status auspac/ CHANGED: $(diff $RR/git_status_auspac_before.txt $RR/git_status_auspac_after.txt | grep '^>' | head -5 | tr '\n' ' ')"; }
  [ "$(git hash-object auspac/model/consumption_joint.mod)" = "$REC" ] && tok "live joint still $RECH" || bad "the live joint CHANGED"
  [ -e $REPO/auspac/scenario/out/RW_announced_q20_MCE ] || [ -e $REPO/auspac/scenario/out/RW_announced_q20_HY ] && bad "a RW_announced_q20 out/ folder is still in the live tree"
  echo "steps:"; grep -h " END " $LOG | tail -40
}

# ================================================================== run
no_matlab || { log "CHAIN STOP at start: a MATLAB is running ($(pgrep -fl MATLAB | head -2 | cut -c1-120 | tr '\n' ' '))"; exit 2; }
log "==== rerun_chain START | HEAD $(git rev-parse --short HEAD) | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | ONLY=${OPT_ONLY:-all} SKIP=${OPT_SKIP:-none} RUNB_FULL=$OPT_FULL"
run_step S00 s00 "preflight (no MATLAB; values; backups)" "<1"
if [[ "$ST" != OK ]]; then log "CHAIN STOP: the preflight failed (read $SO/S00.out)"; exit 3; fi
run_step S01 s01 "M4 NFA flows/dilution split (python)" "<1"
run_step S02 s02 "Tier D null RR_NULL (syncs the workspace)" 3.5
run_step S03 s03 "P1 fu_p1_probe (R0 + MCE)" 7
run_step S04 s04 "RUN A ffa_u_launch_probe (RERUN_87A34 copy)" 2
run_step S05 s05 "RUN A ffa_u_launch_multi (RERUN_87A34 copy)" 2
run_step S06 s06 "rw_todo_probe A-G (RERUN_87A34 copy)" 6
run_step S07 s07 "LR probe R0 T=400 with dump (workspace)" 3.5
run_step S08 s08 "LR probe eps_c three regimes T=200 with dump (workspace)" 10
run_step S09 s09 "referee clone + M1" 4
run_step S10 s10 "referee M3" 12
run_step S11 s11 "referee M2 (two runs)" 44
run_step S12 s12 "P1 MCE leg: Tier D FU_AMCE" 18
run_step S13 s13 "R1 R0 Tier D (B, C1, C2, A, A')" 17
run_step S14 s14 "R1 MCE sweep (record panel cached first)" 37
run_step S15 s15 "RUN B MCE null FFB_MCE_NULL" 7
run_step S16 s16 "scenario RW_announced_q20_MCE" 8
run_step S17 s17 "R3 order-m (clone)" 21
run_step S18 s18 "R1(a) re-mint clone: N2 null pilot + pilot at $PQ" 14
run_step S19 s19 "R1(a) re-mint Tier D R0 + MCE" 10
run_step S20 s20 "RUN B J2 + J3 Tier D" 19
run_step S21 s21 "RUN B J4 (clone pilot + Tier D R0, MCE, LR18)" 21
run_step S22 s22 "RUN B other variants (RR_RUNB_FULL=1)" 46
run_step S23 s23 "PF gates at the native price speed (S18 clone)" 27
run_step S24 s24 "scenario RW_announced_q20_HY" 18
run_step S25 s25 "tabulations (python)" "<1"
run_step S26 s26 "final checks" "<1"
log "==== rerun_chain END"
