#!/usr/bin/env bash
# check_tier3_sync.sh — Tier-3 belief-sync gate: h_pac regen + kappa_c_gn regen (non-mutating).
# ================================================================================================
# Automates the Tier-3 step documented in check_belief_sync.m as a manual procedure.
# Supersedes the manual "(Not automated here...)" notice in that file's header.
#
# Called by:
#   gate_all_regimes.sh  with AUSPAC_TIER3=1
#   .githooks/pre-commit with AUSPAC_FULL_SYNC=1 + AUSPAC_TIER3=1
#   Directly: dynare/aux/check_tier3_sync.sh
#
# What this does (NON-MUTATING — au_pac.mod and kappa_c_gn_regen.txt are restored):
#   Leg A (h_pac):       regen_hpac (6 Dynare compiles) then patch_hpac('--write') then
#                        git diff --exit-code -- au_pac.mod; captures diff if non-empty.
#   Leg B (kappa_c_gn):  regen_kappa_c_gn (1 Dynare compile), compares freshly minted value
#                        against both kappa_c_gn_regen.txt cache and au_pac.mod literal;
#                        restores kappa_c_gn_regen.txt to committed bytes afterwards.
#
# Writes: dynare/aux/check_tier3_report.txt  (PASS/FAIL, diffs, runtimes).
# Exits:  0 on PASS, 1 on FAIL or abort.
#
# Preconditions:
#   - au_pac.mod must be clean in the working tree (git diff --quiet).
#   - No prior unfinished run may have left the lockfile (see LOCKFILE below).
# ================================================================================================
set -euo pipefail

REPO="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
AUXDIR="$REPO/dynare/aux"
DYNDIR="$REPO/dynare"
MOD="$DYNDIR/au_pac.mod"
KAPPA_REGEN="$AUXDIR/kappa_c_gn_regen.txt"
REPORT="$AUXDIR/check_tier3_report.txt"
LOCKFILE="$AUXDIR/.check_tier3_sync.lock"
M=/Applications/MATLAB_R2026a.app/bin/matlab

# ---------- utility ----------
ts() { date '+%Y-%m-%d %H:%M:%S'; }
elapsed() { echo $(( $(date +%s) - $1 )); }

# ---------- precondition: no leftover lock ----------
if [ -f "$LOCKFILE" ]; then
    echo "ABORT: lockfile $LOCKFILE exists from a prior unfinished run."
    echo "If no check_tier3_sync.sh is running, remove it manually:"
    echo "  rm $LOCKFILE"
    exit 1
fi

# ---------- precondition: au_pac.mod must be clean ----------
if ! git -C "$REPO" diff --quiet -- dynare/au_pac.mod; then
    echo "ABORT: dynare/au_pac.mod has uncommitted changes."
    echo "Commit or stash before running the Tier-3 gate (it will transiently mutate au_pac.mod)."
    exit 1
fi

# ---------- EXIT trap: always restore au_pac.mod and kappa_c_gn_regen.txt, remove lock ----------
_KAPPA_BACKED_UP=0
restore_all() {
    local rc=$?
    git -C "$REPO" checkout -- dynare/au_pac.mod 2>/dev/null || true
    if [ "$_KAPPA_BACKED_UP" -eq 1 ]; then
        cp "$KAPPA_REGEN.bak" "$KAPPA_REGEN" 2>/dev/null || true
        rm -f "$KAPPA_REGEN.bak"
    fi
    rm -f "$LOCKFILE"
    # Propagate exit code
    exit $rc
}
trap restore_all EXIT

# Create lockfile
touch "$LOCKFILE"

# ---------- report accumulator ----------
declare -a OK_LINES=()
declare -a FAIL_LINES=()
HPAC_DIFF=""
RUNTIME_HPAC=""
RUNTIME_KAPPA=""

log_ok()   { OK_LINES+=("$1");   echo "  + $1"; }
log_fail() { FAIL_LINES+=("$1"); echo "  ! $1"; }

echo "=== check_tier3_sync.sh started at $(ts) ==="

# ============================================================
# LEG A: h_pac regen
# ============================================================
echo ""
echo "---- Leg A: h_pac regen (regen_hpac + patch_hpac --write + git diff) ----"
t0=$(date +%s)

# Step A1: regen_hpac — runs 6 Dynare compiles; must be -sd dynare/aux
echo "  [A1] regen_hpac  ($(ts)) ..."
if "$M" -sd "$AUXDIR" -batch "regen_hpac" > "$AUXDIR/check_tier3_regen_hpac.log" 2>&1; then
    log_ok "regen_hpac completed successfully"
else
    log_fail "regen_hpac exited nonzero — see check_tier3_regen_hpac.log"
    RUNTIME_HPAC="$(elapsed $t0)s (failed at regen step)"
    # fall through to write partial report then exit via trap
fi

# Step A2: patch_hpac('--write') — splices fresh h vectors into au_pac.mod
echo "  [A2] patch_hpac('--write')  ($(ts)) ..."
if "$M" -sd "$AUXDIR" -batch "patch_hpac('--write')" >> "$AUXDIR/check_tier3_regen_hpac.log" 2>&1; then
    log_ok "patch_hpac --write completed"
else
    log_fail "patch_hpac --write exited nonzero — see check_tier3_regen_hpac.log"
    RUNTIME_HPAC="$(elapsed $t0)s (failed at patch step)"
fi

# Step A3: git diff --exit-code on au_pac.mod (exit 0 = empty diff = in sync)
echo "  [A3] git diff -- au_pac.mod  ($(ts)) ..."
if git -C "$REPO" diff --exit-code -- dynare/au_pac.mod > "$AUXDIR/check_tier3_hpac_diff.txt" 2>&1; then
    HPAC_DIFF="(empty)"
    log_ok "h_pac LEG PASS: au_pac.mod diff is EMPTY (h_pac vectors are in sync)"
else
    HPAC_DIFF="$(cat "$AUXDIR/check_tier3_hpac_diff.txt")"
    # A non-empty diff is not necessarily a bug: h_pac_ib_nm_* are documented DEAD (T3 banner
    # at au_pac.mod:985-987). Capture and report; orchestrator decides whether to re-pin.
    log_fail "h_pac LEG FAIL: au_pac.mod diff NON-EMPTY after regen — see check_tier3_hpac_diff.txt"
fi

RUNTIME_HPAC="$(elapsed $t0)s"
echo "  Leg A elapsed: $RUNTIME_HPAC"
# au_pac.mod is restored by the EXIT trap (always)

# ============================================================
# LEG B: kappa_c_gn regen
# ============================================================
echo ""
echo "---- Leg B: kappa_c_gn regen (regen_kappa_c_gn + value compare) ----"
t0=$(date +%s)

# Back up tracked kappa_c_gn_regen.txt before regen_kappa_c_gn overwrites it
cp "$KAPPA_REGEN" "$KAPPA_REGEN.bak"
_KAPPA_BACKED_UP=1

# Read committed values for comparison BEFORE the regen run overwrites the file.
# Uses portable sed (no grep -P; macOS grep does not support -P).
kappa_cache_committed=""
kappa_au_literal=""
kappa_cache_committed="$(sed -n 's/^kappa_c_gn_regen = \([-0-9.eE+]*\);/\1/p' "$KAPPA_REGEN.bak" | tail -1 || true)"
kappa_au_literal="$(grep -E '^kappa_c_gn\s+=' "$MOD" | sed 's/.*= *//;s/;.*//' | head -1 || true)"

echo "  committed cache value:   $kappa_cache_committed"
echo "  au_pac.mod literal:      $kappa_au_literal"

# Step B1: regen_kappa_c_gn — 1 Dynare compile; must be -sd dynare/aux
echo "  [B1] regen_kappa_c_gn  ($(ts)) ..."
if "$M" -sd "$AUXDIR" -batch "regen_kappa_c_gn" > "$AUXDIR/check_tier3_regen_kappa.log" 2>&1; then
    log_ok "regen_kappa_c_gn completed successfully"
else
    log_fail "regen_kappa_c_gn exited nonzero — see check_tier3_regen_kappa.log"
    RUNTIME_KAPPA="$(elapsed $t0)s (failed at regen step)"
fi

# Step B2: read freshly minted value from the now-overwritten regen file
kappa_fresh=""
kappa_fresh="$(sed -n 's/^kappa_c_gn_regen = \([-0-9.eE+]*\);/\1/p' "$KAPPA_REGEN" | tail -1 || true)"
echo "  fresh regen value:       $kappa_fresh"

# Step B3: compare fresh vs committed cache
if [ -z "$kappa_fresh" ]; then
    log_fail "kappa_c_gn regen: could not parse fresh value from kappa_c_gn_regen.txt"
elif [ -z "$kappa_cache_committed" ]; then
    log_fail "kappa_c_gn regen: could not parse committed cache value"
elif [ "$kappa_fresh" = "$kappa_cache_committed" ]; then
    log_ok "kappa_c_gn cache SYNCED: fresh=$kappa_fresh == committed cache=$kappa_cache_committed"
else
    log_fail "kappa_c_gn cache DESYNC: fresh=$kappa_fresh != committed cache=$kappa_cache_committed (re-run regen_kappa_c_gn and commit cache)"
fi

# Step B4: compare fresh vs au_pac.mod literal
if [ -n "$kappa_fresh" ] && [ -n "$kappa_au_literal" ]; then
    if [ "$kappa_fresh" = "$kappa_au_literal" ]; then
        log_ok "kappa_c_gn au_pac.mod literal SYNCED: fresh=$kappa_fresh == literal=$kappa_au_literal"
    else
        log_fail "kappa_c_gn au_pac.mod literal DESYNC: fresh=$kappa_fresh != literal=$kappa_au_literal (orchestrator must decide re-pin)"
    fi
elif [ -z "$kappa_au_literal" ]; then
    log_fail "kappa_c_gn regen: could not parse kappa_c_gn literal from au_pac.mod"
fi

RUNTIME_KAPPA="$(elapsed $t0)s"
echo "  Leg B elapsed: $RUNTIME_KAPPA"
# kappa_c_gn_regen.txt restored by the EXIT trap (always)

# ============================================================
# LEG C: PV-literal checksum guard (A5-pv-literal-guard, 2026-07-23)
# ============================================================
# Fast, MATLAB-free: extracts each of the five VAR-PV companion literal expressions
# by equation name+tag (NOT line number), hashes the RHS, compares against pinned
# hashes in pv_literal_hashes.txt. Detects stale pastes immediately, before
# Dynare compile reveals them downstream. Runs < 1 second.
echo ""
echo "---- Leg C: PV-literal checksum guard (check_pv_literals.sh) ----"
t0=$(date +%s)
PV_GUARD="$AUXDIR/check_pv_literals.sh"
if [ ! -x "$PV_GUARD" ]; then
    log_fail "Leg C ABORTED: $PV_GUARD not found or not executable"
else
    # Use || true so set -e doesn't kill the script; we capture exit code explicitly
    pv_guard_out="$("$PV_GUARD" 2>&1)" && pv_ec=0 || pv_ec=$?
    echo "$pv_guard_out" | sed 's/^/  /'
    if [ "$pv_ec" -eq 0 ]; then
        log_ok "PV-literal Leg C PASS: all 5 literal expressions match pinned hashes"
    else
        log_fail "PV-literal Leg C FAIL: one or more PV literals do not match pinned hashes"
        log_fail "  Fix: see messages above; then run check_pv_literals.sh --repin to update pins"
    fi
fi
RUNTIME_PV="$(elapsed $t0)s"
echo "  Leg C elapsed: $RUNTIME_PV"

# ============================================================
# Write report
# ============================================================
N_OK="${#OK_LINES[@]}"
N_FAIL="${#FAIL_LINES[@]}"
STATUS="PASS"
[ "$N_FAIL" -gt 0 ] && STATUS="FAIL"

{
printf 'TIER-3 BELIEF-SYNC GATE — %s\n' "$STATUS"
printf 'Run: %s\n' "$(ts)"
printf 'Leg A (h_pac) elapsed:        %s\n' "$RUNTIME_HPAC"
printf 'Leg B (kappa_c_gn) elapsed:   %s\n' "$RUNTIME_KAPPA"
printf 'Leg C (pv-literal hash) elapsed: %s\n' "${RUNTIME_PV:-n/a}"
printf '\n== OK (%d) ==\n' "$N_OK"
[ "${#OK_LINES[@]}" -gt 0 ] && for l in "${OK_LINES[@]}"; do printf '  + %s\n' "$l"; done
printf '\n== FAIL (%d) ==\n' "$N_FAIL"
[ "${#FAIL_LINES[@]}" -gt 0 ] && for l in "${FAIL_LINES[@]}"; do printf '  ! %s\n' "$l"; done
printf '\n== au_pac.mod diff (Leg A) ==\n'
printf '%s\n' "$HPAC_DIFF"
printf '\n== Notes ==\n'
printf '  h_pac_ib_nm_* are DEAD belief-vintage records (T3 banner at au_pac.mod:985-987);\n'
printf '  a non-empty diff for those parameters is expected and is NOT a bug.\n'
printf '  kappa_c_gn desync: the decision to re-pin belongs to the orchestrator.\n'
printf '  au_pac.mod and kappa_c_gn_regen.txt were restored to committed bytes.\n'
printf '  Leg C (pv-literal): on FAIL, run check_pv_literals.sh --repin after legitimate regen,\n'
printf '  or restore au_pac.mod from pv_var_hvectors.txt if the edit was accidental.\n'
} > "$REPORT"

echo ""
echo "==== Tier-3 gate: $STATUS  (OK=$N_OK  FAIL=$N_FAIL) ===="
echo "  report -> $REPORT"
[ "${#FAIL_LINES[@]}" -gt 0 ] && for l in "${FAIL_LINES[@]}"; do echo "  ! $l"; done

[ "$N_FAIL" -gt 0 ] && exit 1 || exit 0
