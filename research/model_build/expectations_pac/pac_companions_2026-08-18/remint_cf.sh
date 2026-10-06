#!/bin/bash
# remint_cf.sh -- counterfactual h-vector re-mints for the five OPEN companion divergences.
#
# For each counterfactual: edit the satellite IN PLACE, regenerate its h-vector with Dynare,
# capture the resulting pac_*-parameters.inc, then RESTORE the satellite from git.
# au_pac.mod is never touched. The tree must be clean for the restore to be safe.
#
# Usage: bash research/model_build/expectations_pac/pac_companions_2026-08-18/remint_cf.sh
set -euo pipefail
cd "$(dirname "$0")/../../../.."          # repo root
ROOT="$PWD"
OUT="$ROOT/research/model_build/expectations_pac/pac_companions_2026-08-18/inc"
MATLAB=/Applications/MATLAB_R2026a.app/bin/matlab
mkdir -p "$OUT"

# refuse to run on a dirty satellite tree -- the restore below is `git checkout --`
if ! git diff --quiet -- dynare/aux/aux_consumption.mod dynare/aux/aux_employment_nm.mod; then
  echo "FATAL: satellites are dirty; refusing to run (restore is git checkout)." >&2; exit 1
fi

regen () {   # regen <aux_name> <pac_name> <tag>
  local aux=$1 pac=$2 tag=$3
  ( cd "$ROOT/dynare/aux" && "$MATLAB" -batch \
      "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare ${aux}.mod nograph nolog" ) >"$OUT/${tag}.log" 2>&1
  cp "$ROOT/dynare/aux/${aux}/model/pac-expectations/${pac}-parameters.inc" "$OUT/${tag}.inc"
  echo "  -> $OUT/${tag}.inc"
}

restore () { git checkout -- dynare/aux/aux_consumption.mod dynare/aux/aux_employment_nm.mod; }

echo "=== BASE: aux_consumption (as committed) ==="
regen aux_consumption pac_c base_c

echo "=== BASE: aux_employment_nm (as committed) ==="
regen aux_employment_nm pac_n_nm base_n

# ---------------- CF-A (item 3b): sync the stale wt_H law to live (B9, 2026-07-24) ----------
echo "=== CF-A: rho_wtH 0.50 -> 0.766 ; alpha_wtH_u 0.30 -> 0.0 ==="
perl -pi -e 's/rho_wtH\s*=\s*0\.50;/rho_wtH         = 0.766;/; s/alpha_wtH_u\s*=\s*0\.30;/alpha_wtH_u     = 0.0;/' dynare/aux/aux_consumption.mod
grep -nE "rho_wtH|alpha_wtH_u" dynare/aux/aux_consumption.mod | head -3
regen aux_consumption pac_c cfA_wtH
restore

# ---------------- CF-B (item 1): sync rho_pop to live (fix fleet, 2026-07-23) ---------------
echo "=== CF-B: rho_pop 0.95 -> 0.5579 ==="
perl -pi -e 's/rho_pop\s*=\s*0\.95;/rho_pop         = 0.5579;/' dynare/aux/aux_employment_nm.mod
grep -nE "rho_pop" dynare/aux/aux_employment_nm.mod | head -2
regen aux_employment_nm pac_n_nm cfB_rhopop
restore

# ---------------- CF-C (item 2): activate the zeroed income aggregation --------------------
# live effective loading on the income base is a_c_y/norm_c_inc = 1.0/0.80121340616172
echo "=== CF-C: a_c_y 0.0 -> 1.2481 (= 1/norm_c_inc) ==="
perl -pi -e 's/a_c_y\s*=\s*0\.0;/a_c_y           = 1.2481071;/' dynare/aux/aux_consumption.mod
grep -nE "a_c_y" dynare/aux/aux_consumption.mod | head -2
regen aux_consumption pac_c cfC_acy
restore

echo
echo "=== tree restored ==="
git status --porcelain -- dynare/aux/aux_consumption.mod dynare/aux/aux_employment_nm.mod
echo "(empty above = satellites restored)"
