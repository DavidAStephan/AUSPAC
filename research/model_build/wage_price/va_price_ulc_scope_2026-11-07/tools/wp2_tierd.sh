#!/bin/zsh
# wp2_tierd.sh -- WP2 (R423): Tier D, R0 + MCE. Run A (the new target): V1 = wage correction KEPT (negative control: the 11.13 loop), V2 = the
# wage correction DROPPED (the proposal). Run B (the record's target): V3 = the wage correction dropped (negative control: real wage unanchored).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/wage_price/va_price_ulc_scope_2026-11-07; EV=$D/evidence; cd $REPO
PQ="au_ecm_pac_pq=0.06,au_pq_pac_L1=0.58,au_pq_ulc_sr=0"
DEV_MCE=1 DEV_PATCH=$D/tools/wp2_dev_patch_target.py DEV_SWEEP="$PQ;$PQ,au_ecm_pac_w=0,au_w_rw_gap=0" zsh auspac/run_dev.sh WP2A > $EV/wp2_runA.log 2>&1
DEV_MCE=1 DEV_SET="au_ecm_pac_w=0,au_w_rw_gap=0" zsh auspac/run_dev.sh WP2B > $EV/wp2_runB.log 2>&1
echo "WP2 TIER D: DONE $(date '+%H:%M:%S')"
