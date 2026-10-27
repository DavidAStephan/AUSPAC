#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file
# run_vintage_smoke.sh -- ROW DB7.3 (register §1.-761): the vintage smoke test, after the pilot of a new data vintage and BEFORE any battery
# (QUARTERLY_UPDATE_PROCEDURE step 5c). Runs auspac/probes/vintage_smoke.m (walls V1 finite, V2 prices inside 4 historical s.d., V3 u-gap
# inside 3 pp, V4 C-EQ on the +100 bp leg) and prints its token. Judge by the token in auspac/probes/vintage_smoke_report.txt, never the
# exit code of MATLAB; this shell exits non-zero on anything but PASS so a procedure can stop on it.
cd "$(dirname "$0")/.."
mkdir -p auspac/ledger/logs
auspac_keepawake
$AUSPAC_MATLAB -batch "addpath('auspac'); addpath('auspac/probes'); vintage_smoke" > auspac/ledger/logs/vintage_smoke.log 2>&1
tok=$(grep -h "^VINTAGE SMOKE:" auspac/probes/vintage_smoke_report.txt 2>/dev/null | tail -1)
[[ -z "$tok" ]] && { echo "VINTAGE SMOKE: NO TOKEN (the probe did not finish; read auspac/ledger/logs/vintage_smoke.log)"; exit 2; }
grep -h "^V[1-4] \|^   " auspac/probes/vintage_smoke_report.txt | head -20
echo "$tok  [$(date -r auspac/probes/vintage_smoke_report.txt '+%Y-%m-%d %H:%M')]"
[[ "$tok" == *PASS* ]]
