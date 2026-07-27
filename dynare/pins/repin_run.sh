#!/bin/zsh
# repin_run.sh -- full ground-truth re-pin against HEAD (2026-06-28 paper rewrite).
# Sequential (shared dynare workdir; MUST NOT overlap). Each step logs separately.
#
# LAYOUT NOTE (2026-07-27 restructure): this script lives in dynare/pins/ but still runs with
# CWD = dynare/, because Dynare must find au_pac.mod there. All output paths below are therefore
# written relative to dynare/ and carry an explicit subfolder prefix.
#
# ⚠ PRE-EXISTING BREAKAGE (not from the 2026-07-27 cleanup): steps 4 and 5 call probe_shocks,
#   probe_pop and diag_supply_shocks, which were removed in commit c1ef051 ("chore: remove
#   non-production scratch scripts"). Those steps have failed since that commit. Recover with
#   `git checkout c1ef051^ -- dynare/probe_shocks.m dynare/probe_pop.m dynare/diag_supply_shocks.m`
#   or delete steps 4-5. Left in place deliberately so the gap stays visible.
set -x
cd /Users/davidstephan/Documents/AUSPAC/dynare
M=/Applications/MATLAB_R2026a.app/bin/matlab
PRE="cd('/Users/davidstephan/Documents/AUSPAC/dynare');"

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

# 4. Supply / new-block shocks (probe_shocks: lambdaN, pop, ustar, lfpstar, hstar, gprod, pQ_nm, w, y_nmk, nmk)
#    ⚠ probe_shocks.m absent since c1ef051 -- see header note.
export DYN_FLAGS='-DREGIME=0' PROBETAG='R0'; "$M" -batch "$PRE probe_shocks" > pins/repin_log_probe_r0.txt 2>&1
export DYN_FLAGS='-DREGIME=2' PROBETAG='R2'; "$M" -batch "$PRE probe_shocks" > pins/repin_log_probe_r2.txt 2>&1
unset DYN_FLAGS PROBETAG

# 5. Permanent supply shocks + FX pass-through -----------------------------
#    ⚠ probe_pop.m and diag_supply_shocks.m absent since c1ef051 -- see header note.
"$M" -batch "$PRE probe_pop"                    > pins/repin_log_pop.txt       2>&1
"$M" -batch "$PRE diag_supply_shocks"           > pins/repin_log_supply.txt    2>&1
"$M" -batch "$PRE permanent_fx_irf"             > pins/repin_log_fx.txt        2>&1

# 6. Supplementary housing/wealth/leverage/turnover/stamp/ToT --------------
"$M" -batch "$PRE repin_supp"                   > pins/repin_log_supp.txt      2>&1

echo "REPIN_DONE_ALL"
