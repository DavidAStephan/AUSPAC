#!/bin/zsh
# gate_all_regimes.sh -- routine Blanchard-Kahn + IRF-magnitude gate for ALL THREE expectation
# regimes of au_pac.mod. Run after ANY model/parameter edit.
#
#   VAR     (REGIME=0) -> check_bk_var.m   (backward; max|eig(T)|<=1 + IRF bound)
#   HYBRID  (REGIME=2) -> check_bk.m       (forward; n_exp==nfwd + IRF bound)
#   full-MCE(REGIME=1) -> check_bk.m       (forward; n_exp==nfwd + IRF bound)
#
# Optional Tier-3 belief-sync leg (gated on env var, default OFF so fast gate stays fast):
#   AUSPAC_TIER3=1 ./gate_all_regimes.sh
# Runs archive/aux/check_tier3_sync.sh (h_pac regen + kappa_c_gn regen; ~5 min, 7 Dynare runs).
# The gate exits nonzero if any Tier-3 check FAIL. See archive/aux/check_tier3_sync.sh.
#
# WHY THIS EXISTS: full-MCE (REGIME=1) was historically NOT in the routine suite -- only R0 and
# the default R2 were gated -- which is how b9655bc's contemporaneous VA->CPI deflator silently
# broke the full-MCE forward solve (NaN ghx), letting the lead-dropping myopic IRF fallback reach
# regime_irf_MCE.csv and the paper. Gating all three closes that hole. Exits nonzero if ANY fails.
set -u
DIR=/Users/davidstephan/Documents/AUSPAC/archive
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

# C5 (2026-07-11, AUDIT_FINDINGS.md Finding 5, item ii): check_bk.m now writes a REGIME-LABELED
# report per run (check_bk_report_regime{1,2}.txt, i.e. REGIME=1 and REGIME=2 only -- REGIME=0 goes
# through check_bk_var.m, which already writes its own unambiguously-REGIME=0-only
# check_bk_var_report.txt, never a check_bk_report_regime0.txt) instead of the single
# check_bk_report.txt every regime used
# to clobber -- so there is no longer anything to `git checkout --` away. The three runs above
# leave THREE distinct, correctly-labeled evidence files on disk; commit them (`git add -f` if
# gitignored) rather than reverting them. The old revert line silently discarded the full-MCE
# (REGIME=1) run's evidence every single time this script ran -- exactly the drift the audit
# flagged. Removed.
echo "Per-regime evidence written: check_bk_var_report.txt (REGIME=0, VAR gate -- always unambiguous)"
echo "                             check_bk_report_regime1.txt (full-MCE, via check_bk.m -DREGIME=1)"
echo "                             check_bk_report_regime2.txt (HYBRID, default, via check_bk.m; also mirrored to check_bk_report.txt)"

# ---- optional Tier-3 belief-sync leg ----
if [ "${AUSPAC_TIER3:-0}" = "1" ]; then
    echo "==== Tier-3 belief-sync (AUSPAC_TIER3=1) ===="
    TIER3_SH="$DIR/aux/check_tier3_sync.sh"
    if [ ! -x "$TIER3_SH" ]; then
        echo "  >>> TIER3 ABORTED: $TIER3_SH not found or not executable"; fail=1
    else
        "$TIER3_SH"
        t3ec=$?
        grep -hE "^(TIER-3|  [+!])" "$DIR/aux/check_tier3_report.txt" 2>/dev/null | head -8 || true
        if [ $t3ec -ne 0 ]; then
            echo "  >>> Tier-3 FAILED (exit $t3ec) -- see archive/aux/check_tier3_report.txt"
            fail=1
        else
            echo "  >>> Tier-3 PASS"
        fi
    fi
    echo
fi

if [ $fail -ne 0 ]; then echo "GATE_ALL_REGIMES: FAILED"; exit 1; else echo "GATE_ALL_REGIMES: ALL THREE REGIMES PASS"; exit 0; fi
