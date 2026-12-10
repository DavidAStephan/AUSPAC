#!/bin/zsh
# amr_glance.sh -- the glance page after row AMR (register 1.-1246): R0 lines, glance_irfs.py, make_model_glance.py
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; source auspac/aux/auspac_env.sh
H=$REPO/research/model_build/programmes/ausm_ideas_2026-12-01/row_amr; LOG=$H/amr_glance.log
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
caffeinate -ims -w $$ &
say "GLANCE START | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
say "R0: $(zsh research/comparators/comparator_overlays_2026-09-29/run_glance_r0.sh 2>&1 | tail -1)"
( cd research/comparators/comparator_overlays_2026-09-29 && python3 glance_irfs.py --auspac glance_r0/auspac_ddform_glance_r0.csv \
    --report glance_r0/comparator_arms_report_glance_r0.txt > $H/amr_glance_irfs.out 2>&1 )
say "glance_irfs.py: $(tail -1 $H/amr_glance_irfs.out)"
python3 research/model_build/programmes/simulation_properties_2026-10-13/tools/make_model_glance.py $H/auspac_at_a_glance.html > $H/amr_make_glance.out 2>&1
say "make_model_glance: $(tail -1 $H/amr_make_glance.out)"
say "GLANCE END"
