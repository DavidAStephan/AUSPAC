#!/bin/bash
# Serialized landing chain v2 — weight-closure rescale (RUNBOOK steps 2-5, REORDERED).
# v1 finding (LANDING_RUN_2026-08-03.log): export_model_object does NOT compile — it exports
# params from the LAST compiled model while stamping the CURRENT .mod sha1, so it must run
# AFTER a post-patch compile. check_bk_var (REGIME=0, matching the exporter's flags) is that
# compile. Gates share dynare/au_pac/ and MUST run one at a time; this script is the serialization.
set -u
cd /Users/davidstephan/Documents/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab

step() { echo; echo "===== [$(date '+%H:%M:%S')] $1 ====="; }

step "STEP 1: BK gate 1/3 — check_bk_var (REGIME=0; ALSO the post-patch compile the exporter reads)"
$M -sd dynare -batch "check_bk_var" 2>&1 | tail -15

step "STEP 2: export_model_object (repo root; now exports the POST-patch compile)"
$M -batch "addpath('dynare/paper'); export_model_object" 2>&1 | tail -4 || { echo "ABORT: export_model_object failed"; exit 1; }

step "STEP 3a: check_weight_closure.py --explain (must exit 0, 8/8 PASS)"
python3 dynare/aux/check_weight_closure.py --explain
rc=$?
if [ $rc -ne 0 ]; then echo "ABORT: checker rc=$rc — STOP per runbook step 3; remaining gates not run, Check H not wired"; exit 1; fi

step "STEP 3b: check_provenance.sh (expect EXEMPT_COUNT 0 -> 1, n_c sole entry)"
bash dynare/aux/check_provenance.sh 2>&1 | tail -25

step "STEP 4b: BK gate 2/3 — check_bk (HYBRID)"
$M -sd dynare -batch "check_bk" 2>&1 | tail -15

step "STEP 4c: BK gate 3/3 — check_bk (full-MCE, REGIME=1)"
DYN_FLAGS="-DREGIME=1" $M -sd dynare -batch "check_bk" 2>&1 | tail -15

step "STEP 4d: check_identities post-patch (E14 hard assert live; std(sd_gap) after-pair)"
$M -sd dynare -batch "check_identities" 2>&1 | tail -32

step "STEP 5: check_trend_consistency — first-ever run (post-rescale BASE + THETA0 matrix)"
$M -sd dynare -batch "check_trend_consistency" 2>&1 | tail -45

step "CHAIN COMPLETE"
