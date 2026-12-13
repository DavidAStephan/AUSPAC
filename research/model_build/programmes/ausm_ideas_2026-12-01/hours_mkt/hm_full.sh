#!/bin/zsh
# Full battery HMF1 on the light record HML1 (joint 87a34d84bad6), reusing HML1's pilot (R417; Check RC PASS before launch).
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
export REQUIRE_AC=0
export BATTERY_FORCE=1   # R97 skip: the identity key equals the LIGHT battery HML1; the principal asked for a FULL battery (2026-12-13)
export PILOT_REUSE_LOG=auspac/ledger/logs/HML1_pilot.log
export PILOT_REUSE_BLOB=$(git hash-object auspac/model/consumption_joint.mod)
echo "HMF1 START $(date '+%m-%d %H:%M:%S') blob ${PILOT_REUSE_BLOB:0:12}"
caffeinate -ims zsh auspac/run_step_fast.sh HMF1
echo "HMF1 END $(date '+%m-%d %H:%M:%S')"
