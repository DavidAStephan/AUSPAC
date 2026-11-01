#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
mkdir -p auspac/ledger/logs   # ROW DB7.6 (register §1.-760): runner logs live here, not at the top of auspac/
# run_unconditional.sh [T] -- ROW N1.6c (register §1.-490): THE UNCONDITIONAL SOLVE, IN ALL THREE REGIMES.
#
# Answers the principal's first property (2026-09-20): "the unconditional solve closes gaps".
#   1. CALIBRATE two steady-state-consistency scalars on the backward model (seconds a pass):
#        auspac/probes/unconditional_close.m  ->  AUSPAC_REBASE_YUP, AUSPAC_REBASE_NADD
#   2. SOLVE the no-shock path in R0, MCE and HY on the launch-rebased baseline WITH those scalars, and print every
#      regime's output, unemployment, hours, demand and FX gap at T/2 and T (lr_probe's LRBASE rows), plus the
#      productivity arm scored on that same baseline.
#
# WHAT THE BASELINE IS (auspac_baseline.m, res_carry='rebase'): each REAL DEMAND target is re-based at its launch-window
# distance from its own target, the launch output gap is removed uniformly, and NOTHING is carried on the cyclical /
# nominal hosts (employment, wages, prices) -- so the labour market, inflation, the policy rate and the exchange rate
# are the PURE model and must close on their own. The ruled default ('hosts') is untouched by any of this.
# WHY TWO SCALARS: launch is not a steady state (mining investment falls ~11 % in 20 q as the commodity gap closes), so
# targets rebased at launch cannot sum to potential in the long run, and every stabiliser in the model is PROPORTIONAL.
#
# ⛔ A DIAGNOSTIC, NEVER D0: AUSPAC_RES_CARRY downgrades the probe's token; no pin moves; no .done is written.
# ⚠ run_mini.sh rm -f's the live LR report -- this script ARCHIVES it first and RESTORES it afterwards.
set -u
# ⚠ KEEP THE MACHINE AWAKE (register §1.-505, 2026-09-21). This Mac's idle-sleep timer is ONE MINUTE (`pmset -g`: sleep 1). MEASURED: battery
#   L111A logged 35 sleep events in 3 h and woke only when someone looked at it -- its '2.5 h PF phase' was mostly SUSPENSION (solver time 24 min),
#   and a Tier 2 run lost 43 min the same way. caffeinate -dims (auspac_keepawake, RV0.4) holds the sleep assertions for exactly as long as THIS script lives.
auspac_keepawake
cd "$(dirname "$0")/.."
T=${1:-400}
M=$AUSPAC_MATLAB
DYN=$AUSPAC_DYNARE
REP=auspac/probes/lr_neutrality_report.txt
KEEP=$(mktemp -t lr_report_keep); [ -f "$REP" ] && cp "$REP" "$KEEP"

# ROW IOC2 (R397, register §1.-1101): the no-shock discrepancy share, before the calibration and again on its scalars.
sdn_path() { $M -batch "addpath('$DYN'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); sdn_share_path" > auspac/ledger/logs/SDN_path.log 2>&1
  grep -q "SDN SHARE PATH: DONE" auspac/parity/sdn_share_path.txt 2>/dev/null || { echo "⛔ no share path -- read auspac/ledger/logs/SDN_path.log"; [ -s "$KEEP" ] && cp "$KEEP" "$REP"; exit 1; }; }
sdn_path
echo "== 1. calibrating on the backward model (T=$T) =="
UC_T=$T $M -batch "addpath('$DYN'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); unconditional_close" > auspac/UNCONDITIONAL_calibrate.log 2>&1
CAL=$(grep '^CALIBRATED:' auspac/probes/unconditional_close_report.txt)
[ -z "$CAL" ] && { echo "⛔ no CALIBRATED line -- read auspac/UNCONDITIONAL_calibrate.log"; [ -s "$KEEP" ] && cp "$KEEP" "$REP"; exit 1; }
YUP=$(echo "$CAL" | sed -E 's/.*AUSPAC_REBASE_YUP=([-0-9.e+]+).*/\1/'); NADD=$(echo "$CAL" | sed -E 's/.*AUSPAC_REBASE_NADD=([-0-9.e+]+).*/\1/')
sed -n '2,12p' auspac/probes/unconditional_close_report.txt
echo "   -> AUSPAC_REBASE_YUP=$YUP  AUSPAC_REBASE_NADD=$NADD"

sdn_path
echo ""; echo "== 2. the no-shock path in R0 / MCE / HY on that baseline (T=200, R70's horizon) =="
# PF_SEED_ACCEPT_RELRES: the forward terminal seed judges a rung on the SAME 1e-10 correctness wall (ROW N1.2b's rule); without it
# pf_solve_pereq's stall rule mislabels a rung that solved to 2e-14 as non-converged and the setup aborts (measured, §1.-490).
PF_SEED_ACCEPT_RELRES=1e-10 AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YGAP=1 AUSPAC_REBASE_YUP=$YUP AUSPAC_REBASE_NADD=$NADD \
  MINI_ARMS=eps_eff_bar zsh auspac/run_mini.sh UNCONDITIONAL > auspac/ledger/logs/UNCONDITIONAL_solve.log 2>&1
if grep -q 'LRBASE |' "$REP" 2>/dev/null; then
  echo "   no-shock gaps at Q100 | Q200. ⚠ RAW UNITS: Y_GAP / YHAT_NM_DEM / H_GAP are FRACTIONS (x100 = %), U_GAP is pp, S_GAP is %."
  grep 'LRBASE |' "$REP" | grep -E 'AU_Y_GAP|AU_U_GAP|AU_H_GAP|AU_S_GAP|AU_YHAT_NM_DEM ' | cut -c1-100
  echo "   productivity arm (eps_eff_bar) scored on the SAME baseline:"
  grep 'LRROW' "$REP" | awk -F'|' '{r=$4; gsub(/ /,"",r); if ($12 ~ /FAIL|^ MOVING/) f[r]++; else if ($12 !~ /REPORT/) p[r]++} END {for (r in p) printf "     %-4s pass %d  fail %d\n", r, p[r], f[r]+0}'
  cp "$REP" auspac/probes/unconditional_three_regime_report.txt
else
  echo "⛔ no LRBASE rows -- the forward solve did not finish; read auspac/ledger/logs/UNCONDITIONAL_solve.log"
fi
[ -s "$KEEP" ] && cp "$KEEP" "$REP" && echo "" && echo "(live LR report restored)"
rm -f "$KEEP"
