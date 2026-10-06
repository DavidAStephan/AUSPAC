#!/bin/zsh
# m4_scratch_build.sh -- LADDER ROW M4 (PARKED-PHASE MEASUREMENT). Builds the SCRATCH clone PART
# (b) of the twin probe runs against, rebuilt to the L35B model (mod_sha1
# 74ec895497d317f25150ffd14ae47476e6f8ed55). NO FILE IN THE REAL REPO IS EVER WRITTEN by this
# script. This script is for the ORCHESTRATOR to run -- the coder does not run it.
#
# Usage:
#   zsh research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh <SCR>
# e.g.
#   zsh research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh /path/to/scratchpad/M4
#
# Prereg: PREREG_M4_SGAP_LEGS_PERMANENT.md. Spec: STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md Sec1
# PART (b), "Scratch construction".
#
# PATH-RESOLUTION FINDING (verified empirically before writing this script, not assumed):
# apply_3_1_3_2_joint.py and apply_3_3_rlong.py both resolve their repo root as
#   HERE = os.path.dirname(os.path.abspath(__file__))
#   REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
# `os.path.abspath`/`normpath` are PURELY SYNTACTIC (string arithmetic on the path as given --
# they never call realpath or resolve symlinks). So invoking either script AT THE PATH
# "$SCR/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_X.py" makes Python compute REPO = "$SCR" exactly,
# even though $SCR/research is a SYMLINK to the real repo's research/ -- verified with a throwaway
# symlink+script test (a real symlinked dir, `os.path.abspath(__file__)` returns the path AS
# INVOKED, not the realpath'd target). Consequence: NEITHER SCRIPT NEEDS TO BE COPIED. A single
# whole-directory symlink of research/ into $SCR is sufficient; invoking the scripts through
# that symlinked path makes every FMOD/FM/etc write land under $SCR/dd_twin (the scratch's own,
# INDEPENDENT cp -R'd copy from step 1), and every research/-relative READ (snapshot files,
# standard_shocks csvs, L35B_reports archive) resolves through the symlink to the real repo's
# actual content -- exactly the "repo-relative reads resolve" behaviour the spec describes.
# run_pilot.m needs no such argument at all: it resolves root via
# `root = fileparts(mfilename('fullpath'))` (dd_twin/run_pilot.m:98), i.e. it is fully
# self-contained and correct whether run in place or copied into $SCR.

set -e

SCR="$1"
if [ -z "$SCR" ]; then
  echo "usage: $0 <SCR>" >&2
  exit 1
fi

HERE="$(cd "$(dirname "$0")" && pwd)"          # research/model_build/dd_twin_port/ecb_ladder_2026-09-02/
REPO="$(cd "$HERE/../../../.." && pwd)"              # repo root

echo "=== m4_scratch_build: SCR=$SCR REPO=$REPO ==="

if [ -e "$SCR" ]; then
  echo "ERROR: $SCR already exists -- refusing to overwrite. Remove it or choose a fresh SCR." >&2
  exit 1
fi
mkdir -p "$SCR"

# ---- 1. cp -R the whole dd_twin tree (excluding nothing) -- an INDEPENDENT copy, not a symlink,
# because the two apply scripts and run_pilot.m must be able to write into it without ever
# touching the real repo's dd_twin/ ----
cp -R "$REPO/dd_twin" "$SCR/dd_twin"
echo "[1/5] cp -R dd_twin -> $SCR/dd_twin  ($(du -sh "$SCR/dd_twin" | cut -f1))"

# ---- 2. symlink the read-only companions, each as ONE whole-directory symlink (see the
# PATH-RESOLUTION FINDING above for why this is sufficient and safe) ----
for d in dynare research data documentation; do
  ln -s "$REPO/$d" "$SCR/$d"
done
echo "[2/5] symlinked dynare, research, data, documentation -> $REPO/{dynare,research,data,documentation}"

# ---- 3. restore the fifteen files of snapshot_pre_3_1_3_2_3_3/ over the scratch's dd_twin copy,
# so the two apply scripts' anchors match the PRE-3.1/3.2/3.3 text (step 1's cp -R copied the
# CURRENT shipped/L35R state, which is POST-revert and does not carry the anchors) ----
SNAP="$SCR/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/snapshot_pre_3_1_3_2_3_3"
if [ ! -d "$SNAP" ]; then
  echo "ERROR: snapshot dir not found via the symlink: $SNAP" >&2
  exit 1
fi
cp "$SNAP/financial.mod"            "$SCR/dd_twin/blocks/financial.mod"
cp "$SNAP/financial.m"              "$SCR/dd_twin/blocks/financial.m"
cp "$SNAP/build_joint_mce.m"        "$SCR/dd_twin/model/build_joint_mce.m"
cp "$SNAP/monetary_irf.m"           "$SCR/dd_twin/parity/monetary_irf.m"
cp "$SNAP/pf_monetary_irf.m"        "$SCR/dd_twin/parity/pf_monetary_irf.m"
cp "$SNAP/rkb_channel_probe.m"      "$SCR/dd_twin/probes/rkb_channel_probe.m"
cp "$SNAP/fragility_probe.m"        "$SCR/dd_twin/probes/fragility_probe.m"
cp "$SNAP/convention_irf_probe.m"   "$SCR/dd_twin/probes/convention_irf_probe.m"
cp "$SNAP/rb3a_probe.m"             "$SCR/dd_twin/probes/rb3a_probe.m"
cp "$SNAP/coverage_map_pin.txt"     "$SCR/dd_twin/aux/coverage_map_pin.txt"
cp "$SNAP/coverage_pin.txt"         "$SCR/dd_twin/aux/coverage_pin.txt"
cp "$SNAP/equivalence_pin.txt"      "$SCR/dd_twin/aux/equivalence_pin.txt"
cp "$SNAP/fx_q1_pos_pin.txt"        "$SCR/dd_twin/aux/fx_q1_pos_pin.txt"
cp "$SNAP/identity_history_pin.txt" "$SCR/dd_twin/aux/identity_history_pin.txt"
cp "$SNAP/unit_bridges_pin.txt"     "$SCR/dd_twin/aux/unit_bridges_pin.txt"
echo "[3/5] restored 15 snapshot_pre_3_1_3_2_3_3/ files into \$SCR/dd_twin/{blocks,model,parity,probes,aux}"
echo "      (destinations are the scratch's OWN copy, never the real repo, since these are plain"
echo "       cp targets under \$SCR/dd_twin -- not reached through any symlink)"

APPLY1="$SCR/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_1_3_2_joint.py"
APPLY2="$SCR/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_3_rlong.py"

# ---- 4. dry run + apply both scripts, IN ORDER, asserting every anchor count = 1 before
# writing. Each script's own sub()/idempotent-sub() helper does this assertion internally and
# raises (nonzero exit, `set -e` above) if any anchor is not found EXACTLY once -- STOP and
# report if either dry run (or the --apply that follows it) fails; do not retry with a widened
# anchor. Script 2 MUST run after script 1's --apply (its own docstring: "every anchor below is
# verified against the tree AS SCRIPT 1 LEAVES IT"), so script 2's dry run is only meaningful
# after script 1 has been applied. ----
echo "--- dry run: apply_3_1_3_2_joint.py (anchors against the restored pre-stage tree) ---"
python3 "$APPLY1"
echo "--- applying apply_3_1_3_2_joint.py --apply ---"
python3 "$APPLY1" --apply

echo "--- dry run: apply_3_3_rlong.py (anchors against the SCRIPT-1-landed tree) ---"
python3 "$APPLY2"
echo "--- applying apply_3_3_rlong.py --apply ---"
python3 "$APPLY2" --apply

echo "[4/5] both scripts applied (dry run then --apply for each, in order). Any anchor"
echo "      assertion failure above would already have exited this script (set -e)."

# ---- 5. print the commands the ORCHESTRATOR runs next -- THIS SCRIPT DOES NOT RUN MATLAB ----
echo ""
echo "[5/5] scratch build complete. The orchestrator now runs (NOT this script):"
echo ""
echo "  1) the pilot, to regenerate \$SCR/dd_twin/model/consumption_joint.mod and"
echo "     \$SCR/dd_twin/data/dbase_updated.mat (run_pilot.m is SELF-CONTAINED -- it resolves"
echo "     its own root via mfilename('fullpath'), so this needs no repo-root argument):"
echo ""
echo "     cd $SCR/dd_twin && /Applications/MATLAB_R2026a.app/bin/matlab -batch \"run('$SCR/dd_twin/run_pilot.m')\""
echo ""
echo "  2) verify the rebuilt model hash matches L35B (P0):"
echo ""
echo "     git hash-object $SCR/dd_twin/model/consumption_joint.mod"
echo "     expected: 74ec895497d317f25150ffd14ae47476e6f8ed55"
echo "     (git hash-object works on any file, tracked or not, and \$SCR is not itself a git"
echo "     repo -- this is a content-hash check, not a git-status check)"
echo ""
echo "  3) run PART (b)'s twin probe against the scratch:"
echo ""
echo "     cd $SCR/dd_twin/model && /Applications/MATLAB_R2026a.app/bin/matlab -batch \"run('$SCR/dd_twin/probes/run_m4_twin_sgap_legs_probe.m')\""
echo ""
echo "PART (a) (production) needs no scratch at all and should be run FIRST, against the REAL"
echo "repo, BEFORE this script (PART (b)'s T7 reads PART (a)'s report from the real repo):"
echo ""
echo "  cd $REPO && /Applications/MATLAB_R2026a.app/bin/matlab -batch \"run('dd_twin/probes/run_m4_prod_sgap_legs_probe.m')\""
