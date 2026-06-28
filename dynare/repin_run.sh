#!/bin/zsh
# repin_run.sh -- full ground-truth re-pin against HEAD (2026-06-28 paper rewrite).
# Sequential (shared dynare workdir; MUST NOT overlap). Each step logs separately.
set -x
cd /Users/davidstephan/Documents/AUSPAC/dynare
M=/Applications/MATLAB_R2026a.app/bin/matlab
PRE="cd('/Users/davidstephan/Documents/AUSPAC/dynare');"

# 1. BK gates + dims, all three regimes ------------------------------------
unset DYN_FLAGS
"$M" -batch "$PRE check_bk_var"                 > repin_log_bk_var.txt    2>&1
export DYN_FLAGS='-DREGIME=2'; "$M" -batch "$PRE check_bk" > repin_log_bk_hybrid.txt 2>&1
export DYN_FLAGS='-DREGIME=1'; "$M" -batch "$PRE check_bk" > repin_log_bk_mce.txt    2>&1
unset DYN_FLAGS

# 2. Non-monetary peaks + IRF charts + monetary turning-point verify --------
"$M" -batch "$PRE regen_all_artifacts"          > repin_log_regen.txt     2>&1

# 3. Regime monetary IRF CSVs (VAR / MCE / HYBRID) -------------------------
export DYN_FLAGS='-DREGIME=0' OUTFILE='regime_irf_VAR.csv';    "$M" -batch "$PRE extract_regime_irfs" > repin_log_regime_var.txt    2>&1
export DYN_FLAGS='-DREGIME=1' OUTFILE='regime_irf_MCE.csv';    "$M" -batch "$PRE extract_regime_irfs" > repin_log_regime_mce.txt    2>&1
export DYN_FLAGS='-DREGIME=2' OUTFILE='regime_irf_HYBRID.csv'; "$M" -batch "$PRE extract_regime_irfs" > repin_log_regime_hybrid.txt 2>&1
unset DYN_FLAGS OUTFILE

# 4. Supply / new-block shocks (probe_shocks: lambdaN, pop, ustar, lfpstar, hstar, gprod, pQ_nm, w, y_nmk, nmk)
export DYN_FLAGS='-DREGIME=0' PROBETAG='R0'; "$M" -batch "$PRE probe_shocks" > repin_log_probe_r0.txt 2>&1
export DYN_FLAGS='-DREGIME=2' PROBETAG='R2'; "$M" -batch "$PRE probe_shocks" > repin_log_probe_r2.txt 2>&1
unset DYN_FLAGS PROBETAG

# 5. Permanent supply shocks + FX pass-through -----------------------------
"$M" -batch "$PRE probe_pop"                    > repin_log_pop.txt       2>&1
"$M" -batch "$PRE diag_supply_shocks"           > repin_log_supply.txt    2>&1
"$M" -batch "$PRE permanent_fx_irf"             > repin_log_fx.txt        2>&1

# 6. Supplementary housing/wealth/leverage/turnover/stamp/ToT --------------
"$M" -batch "$PRE repin_supp"                   > repin_log_supp.txt      2>&1

echo "REPIN_DONE_ALL"
