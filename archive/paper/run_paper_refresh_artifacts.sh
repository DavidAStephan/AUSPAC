#!/bin/zsh
# paper-refresh artifact regeneration chain (sequential; same workdir, must not overlap)
#
# LAYOUT NOTE (2026-07-27 restructure): this script lives in archive/paper/ but still runs with
# CWD = archive/, because Dynare must find au_pac.mod there. Output paths carry an explicit
# subfolder prefix so artefacts land beside the script that produces them.
set -x
cd /Users/davidstephan/Documents/AUSPAC/archive
M=/Applications/MATLAB_R2026a.app/bin/matlab
RUN() { "$M" -batch "cd('/Users/davidstephan/Documents/AUSPAC/archive'); $1" ; }

# Three expectation versions (post-2026-06-14 taxonomy): VAR / full-MCE / HYBRID(financial-forward).
export DYN_FLAGS='-DREGIME=0' OUTFILE=paper/regime_irf_VAR.csv
RUN extract_regime_irfs > paper/log_refresh_regime_VAR.txt 2>&1
export DYN_FLAGS='-DREGIME=1' OUTFILE=paper/regime_irf_MCE.csv
RUN extract_regime_irfs > paper/log_refresh_regime_MCE.txt 2>&1
export DYN_FLAGS='-DREGIME=2' OUTFILE=paper/regime_irf_HYBRID.csv
RUN extract_regime_irfs > paper/log_refresh_regime_HYBRID.txt 2>&1

export DYN_FLAGS='-DREGIME=0' OUTFILE=paper/o2_table75_VAR.txt
RUN extract_o2_table75 > paper/log_refresh_o2_VAR.txt 2>&1
export DYN_FLAGS='-DREGIME=2' OUTFILE=paper/o2_table75_HYBRID.txt
RUN extract_o2_table75 > paper/log_refresh_o2_HYBRID.txt 2>&1

unset DYN_FLAGS OUTFILE
RUN gen_var_irfs        > paper/log_refresh_gen_var_irfs.txt 2>&1
RUN gen_var_irf_charts  > paper/log_refresh_gen_var_irf_charts.txt 2>&1
RUN gen_paper_irfs      > paper/log_refresh_gen_paper_irfs.txt 2>&1
echo DONE_ALL
