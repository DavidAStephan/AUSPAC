#!/usr/bin/env bash
# check_tier3_sync.sh — Tier-3 belief-sync gate: h_pac regen + kappa_c_gn regen (non-mutating).
# ================================================================================================
# Automates the Tier-3 step documented in check_belief_sync.m as a manual procedure.
# Supersedes the manual "(Not automated here...)" notice in that file's header.
#
# Called by:
#   gate_all_regimes.sh  with AUSPAC_TIER3=1
#   .githooks/pre-commit with AUSPAC_FULL_SYNC=1 + AUSPAC_TIER3=1
#   Directly: archive/aux/check_tier3_sync.sh
#
# What this does (NON-MUTATING — au_pac.mod and kappa_c_gn_regen.txt are restored):
#   Leg A (h_pac):       regen_hpac (6 Dynare compiles) then patch_hpac('--write') then
#                        git diff --exit-code -- au_pac.mod; captures diff if non-empty.
#   Leg B (kappa_c_gn):  regen_kappa_c_gn (1 Dynare compile), compares freshly minted value
#                        against both kappa_c_gn_regen.txt cache and au_pac.mod literal;
#                        restores kappa_c_gn_regen.txt to committed bytes afterwards.
#
# Writes: archive/aux/check_tier3_report.txt  (PASS/FAIL, diffs, runtimes).
# Exits:  0 on PASS, 1 on FAIL or abort.
#
# Preconditions:
#   - au_pac.mod must be clean in the working tree (git diff --quiet).
#   - No prior unfinished run may have left the lockfile (see LOCKFILE below).
# ================================================================================================
set -euo pipefail

REPO="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
AUXDIR="$REPO/archive/aux"
DYNDIR="$REPO/archive"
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
if ! git -C "$REPO" diff --quiet -- archive/au_pac.mod; then
    echo "ABORT: archive/au_pac.mod has uncommitted changes."
    echo "Commit or stash before running the Tier-3 gate (it will transiently mutate au_pac.mod)."
    exit 1
fi

# ---------- EXIT trap: always restore au_pac.mod and kappa_c_gn_regen.txt, remove lock ----------
_KAPPA_BACKED_UP=0
restore_all() {
    local rc=$?
    git -C "$REPO" checkout -- archive/au_pac.mod 2>/dev/null || true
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

# Step A1: regen_hpac — runs 6 Dynare compiles; must be -sd archive/aux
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
if git -C "$REPO" diff --exit-code -- archive/au_pac.mod > "$AUXDIR/check_tier3_hpac_diff.txt" 2>&1; then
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

# Step B1: regen_kappa_c_gn — 1 Dynare compile; must be -sd archive/aux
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
# LEG D: kappa_w lambda-drift guard (A2, 2026-07-25)
# ============================================================
# Re-derives the belief-companion lambda that kappa_w=351.7 was normalised against, and asserts it
# has not drifted from the committed pin. RED FLAG semantics: a FAIL means "a human must decide
# whether to re-pin kappa_w", NOT "the model is broken".
#
# SCOPE (explicit): Leg D guards the CALIBRATION BASIS ONLY, which is REGIME-INVARIANT -- the belief
# VAR is insulated, so the companion Phi is identical under REGIME 0/1/2. Leg D therefore says
# NOTHING about any regime's realised effective slope. The measured per-regime differentials
# (R2 +14.1%, R1 -26.1% vs R0) are DOCUMENTED in kappa_w_lambda_cache.txt and are NOT gated here;
# re-measuring them costs 3 full au_pac compiles and belongs in diag_pv_u_scale_regime.m, run
# on demand after any belief regen -- not at commit time.
# DOCTRINE (adjudicated 2026-07-25, Q3_doctrine_ruling.md): 34.32 is the belief-companion-space calibration
# basis; the realised REGIME=0 MATCH6 slope ~37.50 is a consequence, not a target -- do not re-pin toward it.
echo ""
echo "---- Leg D: kappa_w lambda-drift guard (diag_pv_u_scale exact) ----"
t0=$(date +%s)
KW_CACHE="$AUXDIR/kappa_w_lambda_cache.txt"

if [ "${AUSPAC_LEGD:-1}" != "1" ]; then
    log_ok "Leg D SKIPPED (AUSPAC_LEGD=0)"
elif [ ! -f "$KW_CACHE" ]; then
    log_fail "Leg D ABORTED: $KW_CACHE not found (is it force-added? .gitignore *.txt ignores it)"
else
    lam_cache="$(sed -n 's/^lambda_companion *= *\([-0-9.eE+]*\);.*/\1/p' "$KW_CACHE" | tail -1 || true)"
    kw_lit="$(grep -E '^kappa_w[[:space:]]+=' "$MOD" | sed 's/.*= *//;s/;.*//' | head -1 || true)"
    echo "  cache lambda_companion:  $lam_cache"
    echo "  au_pac.mod kappa_w:      $kw_lit"

    "$M" -sd "$AUXDIR" -batch "diag_pv_u_scale" > "$AUXDIR/check_tier3_lambda.log" 2>&1 || true
    lam_fresh="$(sed -n 's/^LAMBDA_EXACT *= *\([-0-9.eE+]*\).*/\1/p' "$AUXDIR/check_tier3_lambda.log" | tail -1 || true)"
    echo "  fresh  lambda_exact:     $lam_fresh"

    if [ -z "$lam_fresh" ]; then
        log_fail "Leg D: could not parse LAMBDA_EXACT from check_tier3_lambda.log (diag_pv_u_scale failed?)"
    elif [ -z "$lam_cache" ] || [ -z "$kw_lit" ]; then
        log_fail "Leg D: could not parse lambda_companion from cache or kappa_w from au_pac.mod"
    else
        read -r d1_rel d2_eff d2_rel d1_verdict d2_verdict <<EOF
$(awk -v lf="$lam_fresh" -v lc="$lam_cache" -v kw="$kw_lit" 'BEGIN{
    d1 = (lf-lc)/lc; if (d1<0) d1=-d1;
    eff = kw*lf; d2 = (eff-34.32)/34.32; if (d2<0) d2=-d2;
    printf "%.3e %.6f %.5f %s %s", d1, eff, d2, (d1<1e-6?"OK":"DRIFT"), (d2<0.01?"OK":"OFFTGT");
}')
EOF
        # --- D1: drift tripwire. Estimator is deterministic -> ANY change means the companion moved.
        if [ "$d1_verdict" = "OK" ]; then
            log_ok "Leg D/D1 lambda PINNED: fresh=$lam_fresh == cache=$lam_cache (rel dev $d1_rel < 1e-6)"
        else
            log_fail "Leg D/D1 lambda DRIFT: fresh=$lam_fresh vs cache=$lam_cache (rel dev $d1_rel)"
            log_fail "  RED FLAG -- the belief companion moved (rho_u_gap / okun_coeff / w_okun_* / h-pac regen /"
            log_fail "  new belief state). kappa_w=$kw_lit is now normalised against a stale lambda."
            log_fail "  HUMAN DECISION required, one of:"
            log_fail "   (a) RE-PIN:  set kappa_w = 34.32/$lam_fresh in au_pac.mod, re-run"
            log_fail "                diag_pv_u_scale('--cache'), commit BOTH the literal and the cache,"
            log_fail "                then re-pin IRFs (repin_run.sh) -- the wage-Phillips slope moves."
            log_fail "   (b) ACCEPT:  keep kappa_w, run diag_pv_u_scale('--cache') to re-baseline the cache,"
            log_fail "                and record the new kappa_w_calib_offset + rationale in the cache header."
            log_fail "  Do NOT silently re-baseline the cache without choosing (a) or (b) on the record."
        fi

        # --- D2: calibration-consistency audit (informational; tolerant of the frozen legacy offset).
        if [ "$d2_verdict" = "OK" ]; then
            log_ok "Leg D/D2 invariant OK: kappa_w*lambda = $d2_eff vs target 34.32 (rel gap $d2_rel < 0.01)"
        else
            log_fail "Leg D/D2 invariant OFF TARGET: kappa_w*lambda = $d2_eff vs 34.32 (rel gap $d2_rel >= 0.01)"
            log_fail "  RED FLAG -- effective wage-Phillips slack slope has left its +-1% band. Human adjudication."
        fi
    fi
fi
RUNTIME_LEGD="$(elapsed $t0)s"
echo "  Leg D elapsed: $RUNTIME_LEGD"

# ============================================================
# LEG E: provenance guard (estimate claims -> checked-in artefact)
# ============================================================
# Fast, MATLAB-free, no Dynare compile. Guards the defect class documented in
# research/audits_reviews/provenance_2026-07-30/A_provenance_guard_design.md:
#   a number asserted in a comment as an ESTIMATE with no artefact reproducing it.
# E1 (hard): every @prov tag resolves to a TRACKED artefact containing that exact value,
#            and the tagged value matches the parameter's actual RHS literal.
# E2 (ratchet): the SET of untagged estimate claims may not grow. Existing backlog WARNs.
echo ""
echo "---- Leg E: provenance guard (check_provenance.sh) ----"
t0=$(date +%s)
PROV_GUARD="$AUXDIR/check_provenance.sh"
if [ "${AUSPAC_LEGE:-1}" -eq 0 ]; then
    log_ok "Leg E SKIPPED (AUSPAC_LEGE=0)"
elif [ ! -x "$PROV_GUARD" ]; then
    log_fail "Leg E ABORTED: $PROV_GUARD not found or not executable"
else
    set +e
    "$PROV_GUARD" > "$AUXDIR/check_tier3_provenance.log" 2>&1
    prov_rc=$?
    set -e
    n_tag=$(grep -c '^TAG_OK '   "$AUXDIR/check_tier3_provenance.log" 2>/dev/null || echo 0)
    n_new=$(grep -c '^NEW_UNTAGGED ' "$AUXDIR/check_tier3_provenance.log" 2>/dev/null || echo 0)
    n_bkl=$(sed -n 's/^BACKLOG_NOW  *//p'  "$AUXDIR/check_tier3_provenance.log" | tail -1)
    n_pin=$(sed -n 's/^BACKLOG_PIN  *//p'  "$AUXDIR/check_tier3_provenance.log" | tail -1)
    case "$prov_rc" in
      0) log_ok "Leg E PASS: $n_tag @prov tags resolve to tracked artefacts; \
untagged backlog ${n_bkl:-?}/${n_pin:-?} (no new claims)"
         if [ "${n_bkl:-0}" -lt "${n_pin:-0}" ]; then
            log_ok "  RATCHET: backlog shrank ${n_pin}->${n_bkl}. Run check_provenance.sh --repin and commit the pin."
         fi
         ;;
      2) log_ok "Leg E PASS (with WARN): untagged backlog at pinned ${n_bkl:-?} — see check_tier3_provenance.log"
         ;;
      *) log_fail "Leg E FAIL: provenance guard rejected (rc=$prov_rc) — see check_tier3_provenance.log"
         [ "${n_new:-0}" -gt 0 ] && log_fail "  $n_new NEW untagged estimate claim(s): add // @prov <artefact> <value>"
         log_fail "  Broken @prov tags: value missing from artefact, artefact untracked (check .gitignore),"
         log_fail "  or tagged value != the parameter's RHS literal (stale tag after a re-pin)."
         ;;
    esac
fi
RUNTIME_LEGE="$(elapsed $t0)s"
echo "  Leg E elapsed: $RUNTIME_LEGE"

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
printf 'Leg D (kappa_w lambda) elapsed: %s\n' "${RUNTIME_LEGD:-n/a}"
printf 'Leg E (provenance) elapsed:   %s\n' "${RUNTIME_LEGE:-n/a}"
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
printf '  Leg D (kappa_w lambda): D1 is an exact-reproduction tripwire on the belief-companion lambda;\n'
printf '  D2 audits kappa_w*lambda against 34.32 with a 1%% band (current gap +0.43%% is frozen legacy MC\n'
printf '  noise in the 2026-07-04 pin -- documented in kappa_w_lambda_cache.txt, NOT drift).\n'
printf '  Leg D is REGIME-INVARIANT (insulated belief VAR) and guards the calibration basis only.\n'
printf '  Per-regime realised slopes: run diag_pv_u_scale_regime.m on demand (3 compiles, ~60s).\n'
printf '  Leg E (provenance): FAIL = a NEW untagged estimate claim, or a broken @prov tag.\n'
printf '    Fix by adding  // @prov <repo-relative-artefact> <value>  and committing the artefact.\n'
printf '    Pre-existing untagged claims WARN only and are pinned in provenance_backlog.txt;\n'
printf '    that pin may only shrink (check_provenance.sh --repin).\n'
} > "$REPORT"

echo ""
echo "==== Tier-3 gate: $STATUS  (OK=$N_OK  FAIL=$N_FAIL) ===="
echo "  report -> $REPORT"
[ "${#FAIL_LINES[@]}" -gt 0 ] && for l in "${FAIL_LINES[@]}"; do echo "  ! $l"; done

[ "$N_FAIL" -gt 0 ] && exit 1 || exit 0
