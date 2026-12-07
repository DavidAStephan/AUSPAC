#!/bin/zsh
# R1 chain: Tier D R0 runs in sequence (one MATLAB at a time), then the DEV_MCE sweep. Run from the repo root.
cd /Users/davidstephan/Documents/AUSPAC
O=research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/open_items/runs/logs
run() { local L=$1; shift; echo "=== $L $(date '+%H:%M:%S') $*" >> $O/r1_chain.txt; env "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $O/$L.out 2>&1; tail -3 $O/$L.out >> $O/r1_chain.txt; [ "$L" != OIR1_MCE ] && cp ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt $O/${L}_r0_screen.txt; LG=$(ls -t ~/AUSPAC_devws/auspac/ledger/logs/DEV_${L}_*.log | head -1); cp ${LG%.log}* $O/ 2>/dev/null; }
run OIR1_NULL DUMMY=1
run OIR1_B_SRHO DEV_SET="au_s_rho=0.87"
run OIR1_C1_AIHALF DEV_SET="au_rkb_i10y=0.0546294097164383"
run OIR1_C2_RHO929 DEV_SET="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954"
run OIR1_A_PQ024 DEV_SET="au_ecm_pac_pq=0.024,au_pq_rer=0.00062398137369"
run OIR1_A_PQ024_RERFIX DEV_SET="au_ecm_pac_pq=0.024"
run OIR1_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_SWEEP="au_s_rho=0.775;au_s_rho=0.87;au_rkb_i10y=0.0546294097164383;au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954;au_ecm_pac_pq=0.024,au_pq_rer=0.00062398137369"
echo "R1 CHAIN DONE $(date '+%H:%M:%S')" >> $O/r1_chain.txt
