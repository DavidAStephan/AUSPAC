#!/bin/zsh
# R1(a) re-mint: Tier D R0 then DEV_MCE with the clone-built joint (price speed 0.024, re-minted) as a DEV_PATCH. Run from anywhere.
H="$(cd "$(dirname "$0")" && pwd)"; cd /Users/davidstephan/Documents/AUSPAC
unset AUSPAC_DEV_WS AUSPAC_ROOT
P=$H/devpatch_use_remint_joint.py
DEV_PATCH=$P caffeinate -dims zsh auspac/run_dev.sh OIR1_A_REMINT > $H/logs/OIR1_A_REMINT.out 2>&1
cp ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt $H/logs/OIR1_A_REMINT_r0_screen.txt
DEV_PATCH=$P DEV_MCE=1 DEV_SKIP_LR=1 caffeinate -dims zsh auspac/run_dev.sh OIR1_A_REMINT_MCE > $H/logs/OIR1_A_REMINT_MCE.out 2>&1
cp ~/AUSPAC_devws/auspac/ledger/logs/DEV_OIR1_A_REMINT_* $H/logs/
echo "R1A REMINT CHAIN DONE"
