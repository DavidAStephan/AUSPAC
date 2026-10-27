#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
mkdir -p auspac/ledger/logs   # ROW DB7.6 (register §1.-760): runner logs live here, not at the top of auspac/
# run_mini.sh — THE MINI BATTERY (principal direction 2026-09-19, register §1.-470; STANDING_CLAUSES v10).
#
# WHAT IT IS. One LR arm per wall, all three regimes, at R70's T = 200. It answers ONE question — "does this
# model converge, and to what?" — in ~10-12 minutes instead of run_step_fast.sh's ~64, so a row can be checked
# on every iteration instead of once per battery.
#
# ⛔⛔ IT IS A DIAGNOSTIC AND IT CANNOT BECOME D0. The probe downgrades its own token whenever LR_ARMS is set
#   ("LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE)"), so check_lr_neutrality.py reads NOT MEASURED and
#   exits 2, lr_pin.txt is untouched and no ratchet moves. That is BY DESIGN and was re-affirmed by the
#   principal on 2026-09-19: a fast check must not be mistakable for the wall. THIS SCRIPT WRITES NO .done
#   TOKEN for the same reason — a token is what a LANDING cites (Check O S2), and this is not a landing.
#   It runs the check at the end precisely to SHOW you it reads NOT MEASURED.
#
# ⚠ WHAT IT DOES NOT MEASURE, stated every run because the omission is the point:
#   - the 10 LR arms outside the default set (see MINI_ARMS below) — so most of LR2 and 7 of 8 LR3 arms;
#   - D1 solves, D2' plausibility, D3 class sign, D4 anticipation, D5 harness walls — ALL of them. Those are
#     the other 8 MATLAB legs of run_step_fast.sh and none of them runs here.
#   ⇒ BEFORE A ROW LANDS, or when a re-pin is due, run the FULL battery: `zsh auspac/run_step_fast.sh <TAG>`.
#
# ⚠ DEPENDENCY, so nobody deletes the input: lr_probe.m PARSES the LR3 arms' normalised impulses out of
#   auspac/probes/class_table_report.txt (lr_probe.m:84-89) while it builds the arm table — BEFORE the
#   LR_ARMS filter is applied. So the class table must EXIST even when no LR3 arm is selected. Dropping the
#   class-table leg from the iteration loop is fine; deleting its report is not.
#
# USAGE:  zsh auspac/run_mini.sh [label]
#         MINI_ARMS=eps_c,eps_eff_bar zsh auspac/run_mini.sh   # a row that needs its own arm adds it
#         MINI_T=400 zsh auspac/run_mini.sh                    # diagnosis only; R70 scores at 200
set -u
# ⚠ KEEP THE MACHINE AWAKE (register §1.-505, 2026-09-21). This Mac's idle-sleep timer is ONE MINUTE (`pmset -g`: sleep 1). MEASURED: battery
#   L111A logged 35 sleep events in 3 h and woke only when someone looked at it -- its '2.5 h PF phase' was mostly SUSPENSION (solver time 24 min),
#   and a Tier 2 run lost 43 min the same way. caffeinate -dims (auspac_keepawake, RV0.4) holds the sleep assertions for exactly as long as THIS script lives.
auspac_keepawake
cd "$(dirname "$0")/.."

L=${1:-mini}
STAMP=$(date '+%Y%m%d_%H%M%S')
OUT=auspac/ledger/logs/MINI_${L}_${STAMP}.log
M=$AUSPAC_MATLAB
REP=auspac/probes/lr_neutrality_report.txt

# ⚖ THE DEFAULT SET — ONE ARM PER WALL (principal direction, 2026-09-19).
#   LR1 eps_pop_bar_B   population +1 %
#   LR2 eps_eff_bar     labour-augmenting productivity +1 %   <- the principal's named shock
#   LR3 eps_s           the FX arm. CHOSEN, not arbitrary: §1.-462 measured the slow forward-regime mode
#                       WORST here (Q400/Q200 0.86-0.87, half-life ~1000 q), so it is the HARDEST test of
#                       R70's settled clause; and N2.1 pre-registers it first for the same reason.
#   LR4 eps_pibar_perm  inflation target +1 pp annualised, permanent
#   ⚠ N2.3's OWN subject is NOT in this set: cum_B_G blew up x42 on eps_c (MCE) and x242 on eps_pibar_au
#     (HY) (§1.-462). That row must add its arm via MINI_ARMS, and its prereg must say so.
ARMS=${MINI_ARMS:-eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm}
T=${MINI_T:-200}
# ⚡ MINI_REGIMES (2026-10-07, auspac/BATTERY_TIERS.md tier T1a): R0 alone runs the four arms in about a minute, for the iteration
#   loop of a row. The probe already downgrades its token when fewer than three regimes run (lr_probe.m REGSEL), so this cannot
#   be mistaken for the three-regime mini, let alone for D0. The full mini (all three regimes) is still owed before any claim.
REGS=${MINI_REGIMES:-R0,MCE,HY}; export LR_REGIMES="$REGS"

{
echo "=============================================================================="
echo "MINI BATTERY '$L'  —  $(date '+%Y-%m-%d %H:%M:%S')"
echo "  arms : $ARMS"
echo "  regimes: $REGS   (fewer than three = tier T1a iteration check, NOT the mini)"
echo "  T    : $T   (R70: 200 is the only SCOREABLE horizon; this is a diagnostic either way)"
echo "  model: $(git --no-pager hash-object auspac/model/consumption_joint.mod | cut -c1-12) (git blob hash, as the probe stamps it)"
echo "  swap : $(sysctl -n vm.swapusage)"
echo "=============================================================================="
} | tee "$OUT"

rm -f "$REP"
t0=$(date +%s)
if [ "$T" = "200" ]; then
  LR_ARMS="$ARMS" $M -batch "run('auspac/probes/run_lr_probe.m')" >> "$OUT" 2>&1
else
  LR_ARMS="$ARMS" LR_T="$T" $M -batch "run('auspac/probes/run_lr_probe.m')" >> "$OUT" 2>&1
fi
t1=$(date +%s)
# ⚠ MATLAB may exit "fatal error" at TEARDOWN after a PF run (§1.-66). Judge by the report token, never the
#   exit code — that is why $? is not tested here.

echo ""                                                              | tee -a "$OUT"
echo "== MINI '$L': $(( t1 - t0 )) s wall clock =="                  | tee -a "$OUT"
if [ ! -f "$REP" ]; then
  echo "⛔ NO REPORT WRITTEN — the probe did not start. Read $OUT."  | tee -a "$OUT"
  exit 1
fi
{
echo ""
echo "-- solve --"
grep -E 'solved \(|REFERENCE at' "$REP"
echo ""
echo "-- verdicts per regime (wall rows only) --"
for r in R0 MCE HY; do
  printf "  %-4s " "$r"
  grep 'LRROW |' "$REP" | grep "| $r " | grep -v 'REPORT' \
    | awk -F'|' '{print $12}' | sed 's/^ *//;s/ *$//' | sort | uniq -c | tr '\n' ' '
  echo ""
done
echo ""
echo "-- ⭐ MOVING rows (R70's settled leg: inside the band but still travelling = FAIL) --"
grep 'LRROW |' "$REP" | grep MOVING \
  | awk -F'|' '{printf "  %-5s %-14s %-22s Q(T/2)%11s Q(T-40)%11s Q(T)%11s  %s\n",$4,$3,$5,$9,$10,$11,$12}' \
  || echo "  (none)"
echo ""
echo "-- FAIL rows --"
grep 'LRROW |' "$REP" | grep -E '\| *FAIL' \
  | awk -F'|' '{printf "  %-5s %-14s %-22s req%9s tol%9s  Q(T)%11s  %s\n",$4,$3,$5,$7,$8,$11,$12}'
echo ""
echo "-- token --"
tail -2 "$REP" | grep 'PROBE'
} | tee -a "$OUT"

{
echo ""
echo "=============================================================================="
echo "⛔ THIS IS A DIAGNOSTIC, NOT D0. The scoreboard is run below to SHOW you that:"
echo "=============================================================================="
} | tee -a "$OUT"
python3 auspac/aux/check_lr_neutrality.py 2>&1 | tee -a "$OUT"
echo "   (exit 2 = cannot read / not measured, as intended)"                          | tee -a "$OUT"
{
echo ""
echo "⚠ NOT MEASURED BY THIS RUN: the 10 LR arms outside '$ARMS'; and D1 solves, D2' plausibility,"
echo "  D3 class sign, D4 anticipation, D5 harness walls — every one of run_step_fast.sh's other 8 legs."
echo "  BEFORE A LANDING OR A RE-PIN:  zsh auspac/run_step_fast.sh <TAG>"
echo ""
echo "log: $OUT"
} | tee -a "$OUT"
