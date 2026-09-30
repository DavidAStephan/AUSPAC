#!/bin/zsh
# repin_run.sh -- full ground-truth re-pin against HEAD (2026-06-28 paper rewrite).
# Sequential (shared dynare workdir; MUST NOT overlap). Each step logs separately.
#
# LAYOUT NOTE (2026-07-27 restructure): this script lives in archive/pins/ but still runs with
# CWD = archive/, because Dynare must find au_pac.mod there. All output paths below are therefore
# written relative to archive/ and carry an explicit subfolder prefix.
#
# STEP 4 AND THE TWO DEAD STEP-5 CALLS WERE DELETED 2026-07-28. They invoked probe_shocks,
#   probe_pop and diag_supply_shocks, removed in c1ef051 ("chore: remove non-production scratch
#   scripts"), so they had failed silently since that commit. Verified safe to drop: their four
#   repin_log_* outputs had no consumer anywhere, and the supply-side pin coverage they nominally
#   provided is supplied independently by archive/pins/derive_supply_pins.m (permanent population
#   and trend-hours experiments), which is live and in the standing gate battery.
#   Recover if ever needed: git checkout c1ef051^ -- archive/probe_shocks.m archive/probe_pop.m \
#     archive/diag_supply_shocks.m
set -x
cd /Users/davidstephan/Documents/AUSPAC/archive
M=/Applications/MATLAB_R2026a.app/bin/matlab
PRE="cd('/Users/davidstephan/Documents/AUSPAC/archive');"

# 1. BK gates + dims, all three regimes ------------------------------------
unset DYN_FLAGS
"$M" -batch "$PRE check_bk_var"                 > pins/repin_log_bk_var.txt    2>&1
export DYN_FLAGS='-DREGIME=2'; "$M" -batch "$PRE check_bk" > pins/repin_log_bk_hybrid.txt 2>&1
export DYN_FLAGS='-DREGIME=1'; "$M" -batch "$PRE check_bk" > pins/repin_log_bk_mce.txt    2>&1
unset DYN_FLAGS

# 2. Non-monetary peaks + IRF charts + monetary turning-point verify --------
"$M" -batch "$PRE regen_all_artifacts"          > pins/repin_log_regen.txt     2>&1

# 3. Regime monetary IRF CSVs (VAR / MCE / HYBRID) -------------------------
export DYN_FLAGS='-DREGIME=0' OUTFILE='paper/regime_irf_VAR.csv';    "$M" -batch "$PRE extract_regime_irfs" > pins/repin_log_regime_var.txt    2>&1
export DYN_FLAGS='-DREGIME=1' OUTFILE='paper/regime_irf_MCE.csv';    "$M" -batch "$PRE extract_regime_irfs" > pins/repin_log_regime_mce.txt    2>&1
export DYN_FLAGS='-DREGIME=2' OUTFILE='paper/regime_irf_HYBRID.csv'; "$M" -batch "$PRE extract_regime_irfs" > pins/repin_log_regime_hybrid.txt 2>&1
unset DYN_FLAGS OUTFILE

# 4. (deleted 2026-07-28 -- probe_shocks absent since c1ef051; see header)

# 5. FX pass-through --------------------------------------------------------
#    probe_pop / diag_supply_shocks calls deleted 2026-07-28 (absent since c1ef051).
#    Supply-side pins are covered by derive_supply_pins.m in the standing battery.
"$M" -batch "$PRE permanent_fx_irf"             > pins/repin_log_fx.txt        2>&1

# 6. Supplementary housing/wealth/leverage/turnover/stamp/ToT --------------
"$M" -batch "$PRE repin_supp"                   > pins/repin_log_supp.txt      2>&1

echo "REPIN_DONE_ALL"
