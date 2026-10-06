#!/bin/zsh
# run_k7k8_fin_on.sh -- LADDER ROW 4b-M1: K7 and K8 with the R-B3(a) financial/FX extension ON,
# READ-ONLY, under R1 (§1.-343) which authorises exactly that and forbids flipping FIN_DEFAULT.
#
# ⛔ READ-ONLY IS ENFORCED HERE, NOT PROMISED. The battery rewrites tracked reports; this script
# records the tracked set BEFORE the run, archives the FIN-ON outputs into after_FIN_ON/ so the
# evidence is an ARTEFACT and not prose, then RESTORES every tracked file the run touched from
# HEAD by file copy (never git checkout/restore/stash -- §6.10) and VERIFIES the tree is back.
#
# ⚠ THE REFERENCE MUST BE REFRESHED FIRST. before/ is per-vintage (row 0.5, §1.-276(3)); run
#   refresh_before.sh <TAG> <NOTE> before this, or K8 fires on its own bookkeeping.
# ⚠ DD_TWIN_FIN=1 CHANGES THE DEFAULT PATH, so C-H8 (hyb_monetary_irf's inertness self-test)
#   CORRECTLY reports false and VOIDS the hybrid leg. That leg's numbers must not be read.
set -e
ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
RD="$ROOT/research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22"
AFT="$RD/after_FIN_ON"
FILES=(gates/pf_gates_twin_report.txt gates/pilot_gate_report.txt parity/cutover_package_report.txt \
       parity/govt_shock_report.txt parity/monetary_irf_report.txt parity/pf_e2_e3_report.txt \
       parity/pf_monetary_irf_report.txt parity/tot_parking_report.txt \
       probes/pf_phase0_report.txt probes/pf_phase2_report.txt parity/hyb_monetary_irf_report.txt)
cd "$ROOT"
mkdir -p "$AFT"/{gates,parity,probes}
git status --porcelain | awk '$1=="M"{print $2}' | sort > /tmp/rb3a_pre.txt
# ⛔⛔ K7 AND K8 ARE DIFFERENT RUNNERS, AND THE FIRST VERSION OF THIS SCRIPT RAN ONLY K7.
# run_pf_battery does NOT write pilot_gate/monetary_irf/tot_parking/govt_shock/cutover_package --
# it never touched them, so their "0 differing lines" was evidence THAT THEY WERE NOT RE-RUN, not
# evidence of no leak. Caught before the verdict. K8 is run_gate_only + run_parity, and both run
# here, with DD_TWIN_FIN=1, so the content-identity test has something to compare.
DD_TWIN_FIN=1 /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_battery.m')" \
  > "$AFT/run_pf_battery_FIN_ON.log" 2>&1 || true
# ⛔ AND run_parity NEEDS run_pilot BEFORE IT. Run 2 of this script skipped the pilot and
# run_parity died inside twin_baseline ("Dot indexing ... M_.fname") after writing a TRUNCATED
# monetary_irf_report -- 232 lines DELETED, which a line-count diff would have read as a huge
# K8 leak. It was a missing compile. run_step.sh's own order is pilot -> ... ; K8 follows it.
DD_TWIN_FIN=1 /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')" \
  > "$AFT/run_pilot_FIN_ON.log" 2>&1 || true
DD_TWIN_FIN=1 /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/gates/run_gate_only.m')" \
  > "$AFT/run_gate_only_FIN_ON.log" 2>&1 || true
# ⛔ AND run_parity IS NOT THE RUNNER. run_pilot.m:203-210 writes ALL FIVE K8 reports itself, and
# run_parity is not in run_step.sh's sequence at all: run 3 of this script ran it anyway, it died
# in twin_baseline, and it CLOBBERED the pilot's good FIN-ON monetary_irf_report with a truncated
# one 232 lines short -- which a line-count diff reads as a huge leak. Dropped. Three defects in
# this one runner, every one a question about WHICH SCRIPT PRODUCES THE EVIDENCE.
for f in $FILES; do cp "$ROOT/dd_twin/$f" "$AFT/$f"; done
printf '# after_FIN_ON/ -- the FIN-ON outputs of row 4b-M1, archived so K7/K8 quote an artefact.\n' > "$AFT/MANIFEST.txt"
printf '# produced: %s | DD_TWIN_FIN=1 | FIN_DEFAULT still false | repo head %s\n' \
       "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(git rev-parse --short HEAD)" >> "$AFT/MANIFEST.txt"
printf '# ⚠ hyb_monetary_irf_report.txt is VOID by C-H8 (the env var changes the default path,\n#   which is exactly what C-H8 tests) -- archived for the record, never read as evidence.\n' >> "$AFT/MANIFEST.txt"
# restore every tracked file the run touched, beyond the set that was already modified
git status --porcelain | awk '$1=="M"{print $2}' | sort > /tmp/rb3a_post.txt
comm -13 /tmp/rb3a_pre.txt /tmp/rb3a_post.txt > /tmp/rb3a_restore.txt
while read f; do [ -n "$f" ] && git show "HEAD:$f" > "$f"; done < /tmp/rb3a_restore.txt
git status --porcelain | awk '$1=="M"{print $2}' | sort > /tmp/rb3a_final.txt
LEFT=$(comm -13 /tmp/rb3a_pre.txt /tmp/rb3a_final.txt | wc -l | tr -d ' ')
echo "restored $(wc -l < /tmp/rb3a_restore.txt | tr -d ' ') file(s); tracked files still modified beyond the pre-run set: $LEFT"
[ "$LEFT" = "0" ] || { echo "⛔ READ-ONLY VIOLATED -- $LEFT file(s) not restored"; exit 1; }
