#!/bin/zsh
# refresh_before.sh <BATTERY_TAG> <NOTE>  -- refresh the R-B3(a) probe's OFF-state reference archive
# (before/) to the CURRENT auspac vintage, and rewrite MANIFEST.txt with the vintage line and sha256s.
#
# WHY A SCRIPT (2026-09-03, ladder row 2.1): the archive is PER VINTAGE (row 0.5, §1.-276(3)) --
# every model-changing stage makes K0 fail until it is refreshed, and the refresh was done BY HAND
# after rows 1.1-1.7. A hand procedure is the class of thing that silently goes stale (§1.-244);
# this is the procedure in code. Run it AFTER a green landing battery and BEFORE the closing pass.
#
# ⚠ model/consumption_joint_mce.mod must be the OFF build written EXPLICITLY by
#   build_joint_mce(struct('fin',false)) -- the working file after a battery is the probe's ON
#   build, written last (the trap recorded 2026-09-02 in the manifest).
# ⚠ One MATLAB at a time: do not run while a battery is running.
set -e
TAG=$1; NOTE=$2
[ -n "$TAG" ] || { echo "usage: refresh_before.sh <BATTERY_TAG> <NOTE>"; exit 1; }
ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
RD="$ROOT/research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22"
TW="$ROOT/auspac"
M=/Applications/MATLAB_R2026a.app/bin/matlab
cd "$ROOT"
# (1) the OFF build, explicitly
$M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); root='$TW'; addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model')); cd(fullfile(root,'model')); b = build_joint_mce(struct('fin', false)); copyfile(b.file, '$RD/before/model/consumption_joint_mce.mod'); disp(['OFF build archived from ' b.file])" 2>&1 | grep -v "License" | tail -3
# (2) the ten OFF-state reports of the same vintage
for f in gates/pf_gates_auspac_report.txt gates/pilot_gate_report.txt parity/cutover_package_report.txt parity/govt_shock_report.txt parity/monetary_irf_report.txt parity/pf_e2_e3_report.txt parity/pf_monetary_irf_report.txt parity/tot_parking_report.txt probes/pf_phase0_report.txt probes/pf_phase2_report.txt; do
  cp "$TW/$f" "$RD/before/$f"
done
# (3) the vintage line, READ from the battery's export log (never typed)
VINT=$(grep -h "endo " "$TW/${TAG}_export.log" | head -1 | sed 's/^ *//')
HEAD=$(git -C "$ROOT" rev-parse --short HEAD)
DIRTY=$([ -n "$(git -C "$ROOT" status --porcelain)" ] && echo "tree dirty" || echo "tree clean")
{
  echo "# before/MANIFEST.txt -- the R-B3(a) probe's OFF-state reference archive, REFRESHED $(date '+%Y-%m-%d') by refresh_before.sh."
  echo "# vintage: auspac ${VINT} | repo head ${HEAD} (${DIRTY}) | battery ${TAG} ($(date '+%Y-%m-%d'); ${NOTE}) | FIN_DEFAULT = false | model/ = the OFF build written by build_joint_mce(struct(fin,false)) explicitly (the working file after a battery is the probe's ON build, written last -- trap recorded 2026-09-02)"
  echo "# WHY: the 2026-08-22 archive (kept verbatim in ../before_2026-08-22/) was the auspac at endo 137 in MCE form; the probe's K0"
  echo "#      compared the CURRENT OFF-generator output to it byte-for-byte, so K0 could never pass again after the first landing and"
  echo "#      R-B3(a) was killed on a STALE ARCHIVE, not on its economics (SYNTHESIS §7.1 row 0.5). Every file here is the OFF-state"
  echo "#      artefact of the SAME vintage the ON build is compared against. The probe prints this manifest's vintage line."
  echo "# sha256:"
  (cd "$RD/before" && find . -type f ! -name MANIFEST.txt | sort | xargs shasum -a 256)
} > "$RD/before/MANIFEST.txt"
sed -n 1,2p "$RD/before/MANIFEST.txt"
