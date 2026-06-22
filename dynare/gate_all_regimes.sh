#!/bin/zsh
# gate_all_regimes.sh -- routine Blanchard-Kahn + IRF-magnitude gate for ALL THREE expectation
# regimes of au_pac.mod. Run after ANY model/parameter edit.
#
#   VAR     (REGIME=0) -> check_bk_var.m   (backward; max|eig(T)|<=1 + IRF bound)
#   HYBRID  (REGIME=2) -> check_bk.m       (forward; n_exp==nfwd + IRF bound)
#   full-MCE(REGIME=1) -> check_bk.m       (forward; n_exp==nfwd + IRF bound)
#
# WHY THIS EXISTS: full-MCE (REGIME=1) was historically NOT in the routine suite -- only R0 and
# the default R2 were gated -- which is how b9655bc's contemporaneous VA->CPI deflator silently
# broke the full-MCE forward solve (NaN ghx), letting the lead-dropping myopic IRF fallback reach
# regime_irf_MCE.csv and the paper. Gating all three closes that hole. Exits nonzero if ANY fails.
set -u
DIR=/Users/davidstephan/Documents/AUSPAC/dynare
cd "$DIR"
M=/Applications/MATLAB_R2026a.app/bin/matlab
fail=0

run_gate() {
    local name="$1" script="$2" flags="$3" log="$4"
    echo "==== $name ($script $flags) ===="
    DYN_FLAGS="$flags" "$M" -sd "$DIR" -batch "$script" > "$log" 2>&1
    local ec=$?
    grep -hE "GATE (PASS|FAIL)|GATE:|decision rule solved|100bp eps_i IRF" "$log" | tail -3
    if [ $ec -ne 0 ]; then echo "  >>> $name FAILED (exit $ec) -- see $log"; fail=1; else echo "  >>> $name OK"; fi
    echo
}

run_gate "VAR (REGIME=0)"       check_bk_var "-DREGIME=0" gate_R0.log
run_gate "HYBRID (REGIME=2)"    check_bk     "-DREGIME=2" gate_R2.log
run_gate "full-MCE (REGIME=1)"  check_bk     "-DREGIME=1" gate_R1.log

# restore the gate-report artifacts the runs overwrote (keep the working tree clean)
git checkout -- check_bk_report.txt check_bk_var_report.txt 2>/dev/null

if [ $fail -ne 0 ]; then echo "GATE_ALL_REGIMES: FAILED"; exit 1; else echo "GATE_ALL_REGIMES: ALL THREE REGIMES PASS"; exit 0; fi
