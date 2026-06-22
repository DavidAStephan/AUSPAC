#!/bin/zsh
# paper-refresh artifact regeneration chain (sequential; same workdir, must not overlap)
set -x
cd /Users/davidstephan/Documents/AUSPAC/dynare
M=/Applications/MATLAB_R2026a.app/bin/matlab
RUN() { "$M" -batch "cd('/Users/davidstephan/Documents/AUSPAC/dynare'); $1" ; }

# Three expectation versions (post-2026-06-14 taxonomy): VAR / full-MCE / HYBRID(financial-forward).
export DYN_FLAGS='-DREGIME=0' OUTFILE=regime_irf_VAR.csv
RUN extract_regime_irfs > log_refresh_regime_VAR.txt 2>&1
export DYN_FLAGS='-DREGIME=1' OUTFILE=regime_irf_MCE.csv
RUN extract_regime_irfs > log_refresh_regime_MCE.txt 2>&1
export DYN_FLAGS='-DREGIME=2' OUTFILE=regime_irf_HYBRID.csv
RUN extract_regime_irfs > log_refresh_regime_HYBRID.txt 2>&1

export DYN_FLAGS='-DREGIME=0' OUTFILE=o2_table75_VAR.txt
RUN extract_o2_table75 > log_refresh_o2_VAR.txt 2>&1
export DYN_FLAGS='-DREGIME=2' OUTFILE=o2_table75_HYBRID.txt
RUN extract_o2_table75 > log_refresh_o2_HYBRID.txt 2>&1

unset DYN_FLAGS OUTFILE
RUN gen_var_irfs        > log_refresh_gen_var_irfs.txt 2>&1
RUN gen_var_irf_charts  > log_refresh_gen_var_irf_charts.txt 2>&1
RUN gen_paper_irfs      > log_refresh_gen_paper_irfs.txt 2>&1
echo DONE_ALL
