#!/bin/zsh
# bv3_bv_base.sh -- row BV3's DEFAULT BV3_BASE_CMD (fix round 2026-12-03). PROVISIONAL DECISION of the main session (2026-12-03): "the speed reads run
# on the BV-re-minted base if BV is adopted, else on the record; build both paths". This is the BV-base path: it applies row BV's set to the synced
# workspace $WS exactly as build/BV/tools/bv_ws.sh step W2 does, with the same token checks, and runs NO pilot (bv3_ws_read.sh runs it, and repairs a
# print-form RV104 abort once with build/BV/tools/bv_pin_recut.py, as bv_ws.sh W3 does).
#   WS           exported by bv3_ws_read.sh (the synced workspace; never inside the repository)
#   BV3_BV_SET   A (default) or B: the BV set the QUEUE's stage D took as the base (D3 for A, D5 for B)
# Preconditions: BV's R7/R8 for the set passed (evidence/BV_<S>_ws_joint.sha), and its scratch generation evidence/BV_gen_<S>/ exists.
# The K-RKBB re-derivation (BV's provisional decision of 2026-12-03: outside [0.1521, 0.2371] business_inv.m:56's 0.0442 literal and
# apply_review_rows.m's rkbb_ship are RE-DERIVED from the new companion) IS covered: it lives inside BV's own apply scripts, which this script runs
# (apply_bv_blocks.py:213-218 types business_inv.m:56 from BV_literals_<S>.json's rkbb_ship; apply_bv_review_rows.py:178-185 follows with rkbb_ship
# and the ROW MC5 comment), on K-RKBB REDERIVE only (fix round 2, 2026-12-04: the earlier text said it was not known here, which was wrong).
# What this script cannot see: a NEW step row BV adds to bv_ws.sh W2 outside those scripts after 2026-12-03. bv3_ws_read.sh's B0 therefore asserts
# that its pilot returns R7's joint (evidence/BV_<S>_ws_joint.sha) byte for byte; a missing step fails that N2. bv_ws.sh W2's checkcode on the edited
# .m files is not repeated here (a parse error aborts the pilot that follows, which bv3_ws_read.sh reads as a STOP).
# Token 'BV3 BV BASE: DONE (set <S>)'; any failed step prints 'BV3 BV BASE: STOP <why>' and no DONE.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; PR=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; EV=$PR/evidence; BB=$PR/build/BV
S=${BV3_BV_SET:-A}; WS=${WS:-}
stop() { echo "BV3 BV BASE: STOP $*"; exit 1; }
[ -n "$WS" ] || stop "WS is not exported (run through bv3_ws_read.sh)"
case "${WS:A}" in ${REPO:A}*) stop "the workspace $WS may not be inside the repository";; esac
case $S in A|B) ;; *) stop "BV3_BV_SET must be A or B (got $S)";; esac
[ -s $EV/BV_${S}_ws_joint.sha ] || stop "row BV's workspace read for set $S has not passed (no evidence/BV_${S}_ws_joint.sha): the BV base is not taken"
[ -s $EV/BV_gen_$S/belief_core_vals.inc ] || stop "evidence/BV_gen_$S/ is absent (BV's R3a)"
cmp -s $REPO/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || stop "the workspace joint is not the record after the sync"
echo "BV3 BV BASE: applying row BV set $S to $WS (bv_ws.sh W2)"
o=$(python3 $BB/apply/apply_bv_generator.py --root $WS --set $S 2>&1); print -r -- "$o"
[[ $o == *"APPLY apply_bv_generator: DONE"* ]] || stop "apply_bv_generator"
o=$( ( cd $WS && AUSPAC_SAT_FILE=$WS/archive/aux/aux_consumption.mod python3 auspac/aux/make_belief_core.py ) 2>&1 ); print -r -- "$o"
for f in belief_core_decl.inc belief_core_vals.inc belief_core_eqns.inc belief_state_decl.inc belief_state_eqns.inc; do
  cmp -s $WS/auspac/blocks/$f $EV/BV_gen_$S/$f || stop "the workspace $f is not BV_gen_$S/$f (the generator did not reproduce BV's scratch regeneration)"
done
o=$(python3 $BB/apply/apply_bv_blocks.py --root $WS --set $S 2>&1); print -r -- "$o"
[[ $o == *"APPLY apply_bv_blocks: DONE"* ]] || stop "apply_bv_blocks"
o=$(python3 $BB/apply/apply_bv_review_rows.py --root $WS --set $S 2>&1); print -r -- "$o"
[[ $o == *"APPLY apply_bv_review_rows: DONE"* ]] || stop "apply_bv_review_rows"
cmp -s $REPO/auspac/belief_partner.m $WS/auspac/belief_partner.m || stop "K-INS: auspac/belief_partner.m changed in the workspace"
echo "BV3 BV BASE: DONE (set $S)"
