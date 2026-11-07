#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
# run_step_fast.sh <TAG> — THE LANDING BATTERY, fast tier (2026-09-17, principal direction; memory
# project_fast_battery_design_2026_09_17; ledger row FB.1). SAME legs, SAME order, SAME token block, guard sweep and scoreboard as
# run_step.sh, with three differences, each exact or record-only:
#   1. PF2_TIER=landing  — pf_phase2_probe skips ONLY its pinned historical record (staged attribution rows 1-5 + the
#      row1==row2 no-op self-check) and the REPORT-ONLY horizon ladder; every wall and every consumer-parsed line is kept.
#   2. PF_SETUP_CACHE=1  — pf_exhibit_setup's step-5 solves are cached ON DISK, keyed by every numeric input they consume;
#      cleared at the start of each battery, so a battery never reads another model's cache.
#   3. the RB3A probe leg is NOT run (a feasibility probe whose verdict has been fixed since 2026-08-22; nothing on the
#      scoreboard reads it). run_step.sh stays the RECORD battery and still runs everything.
# ⚠ Validated by an equality run against the record battery on the same model before any verdict relies on it.
export PF2_TIER=landing
# ⚡ ROW DB0.4/DB0.6 (2026-10-07, register §1.-737): the landing tier also skips pf_phase2_probe's SPIRAL CONTROL section (a closed,
#   pinned finding) and hyb_monetary_irf's runs B/C (the horizon-ladder exhibit); each prints what it did not run. run_step.sh
#   (the record tier) sets neither. PF2_WARM=1 is a MEASUREMENT switch (warm-start the 2T seed from the previous run's path).
export HYB_TIER=landing
export PF_SETUP_CACHE=1
rm -rf "$(dirname "$0")/model/pf_setup_cache"
# run_step.sh <Pnn> — the full non-sealed step sequence under REORDER_RULE_R3:
#   chain (run_pilot) -> PF battery -> RB3A -> AUSPAC-object export (the three parity legs
#   retired at P0.1, §1.-580). One MATLAB at a time. Logs in auspac/ledger/logs/<Pnn>_*.log;
#   a done-token in auspac/ledger/<Pnn>.done; tokens summarised at the end. Judge by report tokens.
S=$1
mkdir -p auspac/ledger/logs   # ROW DB7.6 (register §1.-760): runner logs live here, not at the top of auspac/
M=$AUSPAC_MATLAB
# T1 (§1.-233): derive the repo root from THIS script's location — the previous hardcoded
# `cd $AUSPAC_ROOT` made a clean-checkout battery silently run
# against the MAIN tree, which is exactly the defect the clean-checkout leg exists to catch.
cd "$(dirname "$0")/.."
# ⚠ KEEP THE MACHINE AWAKE (register §1.-505, 2026-09-21). This Mac's idle-sleep timer is ONE MINUTE (`pmset -g`: sleep 1). MEASURED: battery
#   L111A logged 35 sleep events in 3 h and woke only when someone looked at it -- its '2.5 h PF phase' was mostly SUSPENSION (solver time 24 min),
#   and a Tier 2 run lost 43 min the same way. caffeinate -dims (auspac_keepawake, RV0.4) holds the sleep assertions for exactly as long as THIS script lives.
auspac_keepawake
# ⚡ THE IDENTITY GATE (2026-10-07, lean-battery rule; auspac/BATTERY_TIERS.md §2; auspac/aux/battery_key.py). R97 says an identical
#   model owes no battery, and IR4/IR6 each spent ~55 min on a byte-identical joint because nothing measured identity. The key hashes
#   every input a leg consumes (joint .mod, .inc, block code, bridge, raw CSVs, baseline + calibration, solvers, instruments, bands).
#   Equal key => refuse and name the battery to cite. BATTERY_FORCE=1 runs anyway (say why in the register). BATTERY_CHECK_ONLY=1 asks
#   "is a battery owed?" and exits without running MATLAB.
KEY=$(python3 auspac/aux/battery_key.py --key); PREV=$(python3 auspac/aux/battery_key.py --match)
if [ -n "$PREV" ] && [ "${BATTERY_FORCE:-0}" != 1 ]; then
  echo "NO BATTERY OWED (R97): identity key $KEY equals battery $PREV -- cite auspac/ledger/$PREV.done; BATTERY_FORCE=1 to run anyway"
  exit 0
fi
echo "BATTERY KEY $KEY ($(python3 auspac/aux/battery_key.py --count) files)${PREV:+ -- FORCED re-run of $PREV}"
[ "${BATTERY_CHECK_ONLY:-0}" = 1 ] && { echo "battery OWED (no recorded battery has this key); BATTERY_CHECK_ONLY=1 so not run"; exit 0; }
# ROW RV1.1 (2026-10-27, register §1.-1049): THE TAG GUARD. A battery tag must be UNUSED (memory: SPDL1 reused a 10-14 tag and
#   overwrote a tracked .done; Check PP then failed). Refuse an empty tag and any tag whose token exists, tracked or on disk, unless
#   TAG_FORCE=1 says the overwrite is deliberate. Placed before the rm so nothing is deleted on a refusal.
if [ -z "$S" ]; then echo "TAG REFUSED: no tag given (usage: $0 <TAG>)"; exit 2; fi
if [ -e "auspac/ledger/$S.done" ] || git ls-files --error-unmatch "auspac/ledger/$S.done" >/dev/null 2>&1; then
  if [ "${TAG_FORCE:-0}" != 1 ]; then echo "TAG REFUSED: auspac/ledger/$S.done already exists -- a battery tag must be UNUSED; choose a new tag (TAG_FORCE=1 overwrites deliberately)"; exit 2; fi
  echo "TAG_FORCE=1: overwriting auspac/ledger/$S.done deliberately"
fi
rm -f auspac/ledger/$S.done
# ⚡ R417 item 3 (register §1.-1145): a landing chain that ran the pilot on THIS tree just before (and judged its gate) passes PILOT_REUSE_LOG and
#   PILOT_REUSE_BLOB; the pilot is not run a second time when ALL hold: the log reached step 10 (PAC HOST PROBE) without 'PILOT: ABORTED', the
#   pilot gate report reads ALL PASS, and the joint's blob still equals PILOT_REUSE_BLOB. The log is copied to <TAG>_pilot.log under a header
#   line the token block prints. Anything else: the pilot runs, as before.
if [ -n "${PILOT_REUSE_LOG:-}" ] && [ -f "$PILOT_REUSE_LOG" ] && ! grep -q "PILOT: ABORTED" "$PILOT_REUSE_LOG" && grep -q "=== PILOT step 10" "$PILOT_REUSE_LOG" \
   && grep -q "PAC HOST PROBE:" "$PILOT_REUSE_LOG" && grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt \
   && [ "$(git hash-object auspac/model/consumption_joint.mod)" = "${PILOT_REUSE_BLOB:-none}" ]; then
  { echo "PILOT REUSED (R417): $PILOT_REUSE_LOG on joint blob $PILOT_REUSE_BLOB -- the block and gate reports predate this battery by design"; cat "$PILOT_REUSE_LOG"; } > auspac/ledger/logs/${S}_pilot.log
  echo "PILOT REUSED (R417) from $PILOT_REUSE_LOG -- joint blob ${PILOT_REUSE_BLOB:0:12}"
else
  $M -batch "run('auspac/run_pilot.m')"                    > auspac/ledger/logs/${S}_pilot.log 2>&1
fi
$M -batch "run('auspac/probes/run_pf_battery.m')"        > auspac/ledger/logs/${S}_pf.log 2>&1
# (RB3A probe: record battery only — run_step.sh)
# ⚖ ROW P0.1 (= N0.3, register §1.-580, 2026-09-25): the production-parity object -- run_shock_battery.m,
#   run_phase_attribution.m, run_equivalence_battery.m -- is RETIRED from the battery. The charter (§1.-452) retired
#   production as the benchmark; the three legs had become permanently failing/aborting noise in every token block
#   (TIER 1 MISS 14, PHASE ATTRIBUTION ABORTED on au_x_wdr_eff since L124A, Check Z 48 / Q 31). Their last measured
#   run (L135A, model 12468d041339) is SEALED in auspac/parity/retired_parity_L135A/; the scripts stay runnable by hand.
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > auspac/ledger/logs/${S}_export.log 2>&1
# ⭐⭐ THE BGP COHERENCE PROBE IS PART OF THE BATTERY (2026-09-01, G10 close-out; §1.-247).
# WHY: the three balanced-growth walls (0.013 / 0.022 / 0.020) are the ENTIRE evidence for
# exit criterion E3, and until now the probe that produces them was in NO automated path — so
# the walls were only ever as fresh as the last time somebody remembered to run it. On
# 2026-09-01 that gap was live: the report predated the whole session and the pack had to quote
# it on an INFERENCE (the model is bit-identical to the one that produced it) rather than a
# measurement. Re-running it turned out to change exactly one line, its run stamp -- but that
# was luck, not a guarantee, and the next time it need not be.
# ⛔ THIS IS THE SAME CLASS AS §1.-244: a check kept outside automation is a check that silently
# goes stale, whether it lives in a prose driver (Check H) or in a human habit (this one).
$M -batch "run('auspac/probes/run_bgp_coherence_probe.m')" > auspac/ledger/logs/${S}_coherence.log 2>&1
# ⭐⭐⭐ S1.3 (2026-09-01, register §1.-245) — THE GUARD SWEEP IS PART OF THE BATTERY.
# WHY: until 2026-09-01 the sweep list lived only in the §E command block of a PROSE session
# driver, so `check_identity_histories` (CHECK H) was in NO automated path at all and had been
# FAILING for a day on a REAL .m/.mod replication defect while every other guard stayed green
# (§1.-244 U1). run_guard_sweep.sh put the list in code; this puts the LIST IN THE BATTERY, so
# a battery cannot be spent without the sweep being run and RECORDED in the .done token.
# ⚠ IT RUNS LAST, AND THAT ORDERING IS LOAD-BEARING: every guard here reads a report that the
# legs above regenerate, and U1 recorded a false alarm from reading `check_equivalence` while
# the equivalence leg was still writing its token (trap 43's cousin — a report is evidence only
# once the run that writes it has finished).
# ⚠ The sweep STATES the state; it does not decide whether the state is acceptable. Guards that
# are failing BY DESIGN (U and W between a landing and its re-pin) print and do not abort — so
# this never gates a battery, it only makes the battery's guard state undeniable.
# ⭐⭐⭐ THE CLASS TABLE IS PART OF THE BATTERY (2026-09-12, ledger row 7.4; driver §4 Phase 7).
# WHY: probes/class_table_probe.m is the instrument D2 and D3 — the programme's EXIT CRITERION —
# are computed from, and until this row it ran ONLY BY HAND. That is §1.-244/§1.-245's defect for
# the third time (Check H in a prose driver; the BGP probe in a human habit), and the consequence
# here is worse than staleness: check_three_regime.py compares this report's own printed bands
# against class_bands.txt and reports D2/D3 as STALE — NOT MEASURED — whenever they disagree, so a
# class table left behind does not produce a wrong score, it produces NO score.
# ⚠ IT RUNS BEFORE THE GUARD SWEEP AND BEFORE THE SCOREBOARD, and that ordering is load-bearing for
# the same reason the sweep runs last: the scoreboard reads THIS report, and a report is evidence
# only once the run that writes it has finished (trap 43's cousin).
$M -batch "run('auspac/probes/run_class_table_probe.m')" > auspac/ledger/logs/${S}_classtab.log 2>&1
# ⭐⭐⭐ D0 — THE LONG-RUN NEUTRALITY PROBE (dd-form charter §4, register §1.-452, ledger N0.1; 2026-09-16).
# WHY: nothing in this battery read a long-run LEVEL response (BGP walls growth RATES, W3 walls jumper reversion), so the charter's
# only EXACT requirement had no instrument. ⚠ ORDER IS LOAD-BEARING: it PARSES the class table's normalised impulses, so it runs
# after that leg, and before the sweep and the scoreboard, which read its report.
$M -batch "run('auspac/probes/run_lr_probe.m')" > auspac/ledger/logs/${S}_lr.log 2>&1
# ⚡ ROW DB2.7 (2026-10-07, register §1.-740): the calibrated-leg sensitivity table, R0 only (about 6 min), regenerated with every battery.
$M -batch "run('auspac/probes/run_calibrated_leg_sensitivity.m')" > auspac/ledger/logs/${S}_sens.log 2>&1
zsh auspac/aux/run_guard_sweep.sh > auspac/ledger/logs/${S}_guards.log 2>&1
{
echo "== $S TOKENS =="
# ⚡ the identity key this battery ran on (auspac/aux/battery_key.py --match reads it; the manifest names what changed next time)
echo "BATTERY KEY $(python3 auspac/aux/battery_key.py --write-manifest $S) ($(python3 auspac/aux/battery_key.py --count) files; auspac/aux/battery_key.py; manifest auspac/ledger/$S.keyfiles)"
# ⭐⭐⭐ MTIME BESIDE EVERY TOKEN (2026-09-01, G10 PHASE 0; register §1.-245). TRAP 43 SAYS
# "report mtimes are the only proof a gate ran", and until now this token block printed the
# TOKEN and not the MTIME -- so a report that did NOT regenerate printed exactly like one that
# did. MEASURED, on this very battery: `pf_monetary_irf`, `pf_e2_e3` and `pf_gates_auspac`
# DELIBERATELY REFUSE to run while pf_phase2 is not at PASS (pf_monetary_irf.m:30 asserts it --
# correct behaviour, since a PF exhibit built on a terminal condition whose derivation is in
# question would be a fabricated number). Their three tokens had therefore been printing
# UNCHANGED across THREE consecutive batteries (T16A, U1A, G0A) from files last written at
# 01:18-01:19, describing a PRE-T16 model -- including a "REGRESSION" claim that has not been
# re-measured since. Nothing was hidden and nothing was wrong; the token block simply could not
# show it. It can now: an old timestamp is visible at a glance.
for f in blocks/consumption_block_report.txt blocks/prices_block_report.txt blocks/wages_block_report.txt blocks/policy_block_report.txt blocks/employment_block_report.txt blocks/dwelling_block_report.txt blocks/business_inv_block_report.txt blocks/mining_block_report.txt blocks/exports_block_report.txt blocks/imports_block_report.txt blocks/fiscal_block_report.txt blocks/financial_block_report.txt gates/pilot_gate_report.txt probes/bgp_coherence_probe_report.txt parity/monetary_irf_report.txt parity/tot_parking_report.txt parity/govt_shock_report.txt parity/cutover_package_report.txt probes/pac_host_probe_report.txt blocks/step5_belief_layer_report.txt probes/pf_phase0_report.txt probes/pf_phase2_report.txt parity/pf_monetary_irf_report.txt parity/hyb_monetary_irf_report.txt parity/pf_e2_e3_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt probes/lr_neutrality_report.txt probes/calibrated_leg_sensitivity_report.txt; do
  printf "%-40s [%s] %s\n" "$f" "$(date -r auspac/$f '+%m-%d %H:%M' 2>/dev/null || echo '  MISSING  ')" "$(tail -1 auspac/$f | cut -c1-260)"
done
echo "-- ⚠ READ THE [mm-dd HH:MM] STAMPS. A report older than this battery DID NOT RUN in it, and"
echo "--   its token describes whatever model it was last written against (trap 43)."
head -1 auspac/ledger/logs/${S}_pilot.log | grep "^PILOT REUSED"   # R417 item 3: why the block reports predate the battery
grep -h "ABORTED\|UNREGENERATED" auspac/ledger/logs/${S}_*.log | head -5
grep -h "terminal-condition fixed point" auspac/probes/pf_phase2_report.txt | head -1
grep -h "endo " auspac/ledger/logs/${S}_export.log | head -1
# ⚡ BATTERY TIER (row DB0.5, 2026-10-07; auspac/BATTERY_TIERS.md §3-§4): Check SCN S3 keeps the PHASE_* example set fresh against the newest
#   close/record token, so a landing-tier battery never obliges the 2 h example set; a phase close runs with BATTERY_TIER=close.
echo "BATTERY TIER ${BATTERY_TIER:-landing}"
echo "== $S GUARD SWEEP (auspac/aux/run_guard_sweep.sh; ${S}_guards.log) =="
cat auspac/ledger/logs/${S}_guards.log
# ⭐⭐⭐ THE THREE-REGIME SCOREBOARD (2026-09-12, ledger row 7.2; driver §1). It is the
# programme's DEFINITION OF DONE — six D-lines, one per criterion, per regime — and it goes in
# the .done token for the same reason the guard sweep does (§1.-245): a check kept outside
# automation is a check that silently goes stale, whether it lives in a prose driver or in a
# human habit. It READS the artefacts the legs above just wrote and runs nothing itself, so it
# adds no solve time and cannot perturb a number.
# ⚠ IT NEVER GATES THE BATTERY. Like the sweep, it STATES the state; whether the state is
# acceptable is the landing verdict's judgement, and D2/D4-ordering/D6 are disclosures by
# construction (driver §2). Its exit code is deliberately ignored here.
echo "== $S THREE-REGIME SCOREBOARD (auspac/aux/check_three_regime.py; driver §1) =="
python3 auspac/aux/check_three_regime.py || true
} > auspac/ledger/$S.done
