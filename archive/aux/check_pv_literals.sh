#!/usr/bin/env bash
# check_pv_literals.sh — fast, MATLAB-free checksum guard for the five VAR-PV companion
# literal expressions hand-pasted into archive/au_pac.mod.
#
# =============================================================================
# WHAT THIS GUARDS
# =============================================================================
# Five equations in au_pac.mod carry frozen PV coefficient strings — produced by
# build_pv_var.m and pasted by hand — tagged with "belief-companion VAR-PV literal":
#
#   pv_u_gap     (near line 2706)
#   pv_yh        (near line 2842)
#   pv_r_lh_gap  (near line 2850)
#   pv_i         (near line 2890)
#   pv_i_uip     (near line 2925)
#
# Approximate line numbers only — the extractor uses EQUATION NAME + TAG, not line
# numbers, so unrelated edits to au_pac.mod do NOT trigger false-positives.
#
# A stale paste was once caught only downstream (the kappa_c_gn incident, 2026-06-21).
# This guard catches it at commit time, before downstream damage occurs.
#
# =============================================================================
# USAGE
# =============================================================================
#   archive/aux/check_pv_literals.sh                  # normal check — PASS/FAIL
#   archive/aux/check_pv_literals.sh --repin          # recompute hashes from au_pac.mod
#                                                    # and update pv_literal_hashes.txt
#   archive/aux/check_pv_literals.sh --check-file F  # check against a specific mod file
#                                                    # (used for perturbation tests)
#
# =============================================================================
# WHAT IS HASHED
# =============================================================================
# For each pv_NAME = <RHS>; // belief-companion VAR-PV literal ... line,
# the RHS (from the '=' to the ';', stripped of leading/trailing whitespace) is
# SHA-256 hashed.  The trailing comment ("// belief-companion VAR-PV ...") is NOT
# part of the hash, so purely documentary changes to the comment do not false-positive.
#
# =============================================================================
# WHERE THE PINS LIVE
# =============================================================================
# archive/aux/pv_literal_hashes.txt  — one line per PV object: <name> <sha256>
# (tracked by git via !archive/aux/pv_literal_hashes.txt in .gitignore;
#  on a fresh clone it may not exist yet — run --repin to bootstrap it;
#  update with --repin after any legitimate regeneration)
#
# =============================================================================
# INTEGRATION
# =============================================================================
# Called as Leg C by  archive/aux/check_tier3_sync.sh  (AUSPAC_TIER3=1 in gate_all_regimes.sh)
# Called as Check D by  .githooks/pre-commit  (always-on, no MATLAB, fires on au_pac.mod staged)
# Can also be run standalone at any time.
#
# =============================================================================
# REGENERATION PIPELINE (when a legitimate re-paste is needed)
# =============================================================================
#   matlab -sd archive/aux -batch "build_pv_var"      # regenerate pv_var_hvectors.txt
#   matlab -sd archive/aux -batch "patch_pv"          # splice into au_pac.mod
#   archive/aux/check_pv_literals.sh --repin          # update pinned hashes
# =============================================================================
set -euo pipefail

REPO="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
AUXDIR="$REPO/archive/aux"
MOD="$REPO/archive/au_pac.mod"
HASHFILE="$AUXDIR/pv_literal_hashes.txt"

# ---- argument parsing ----
REPIN=0
CHECK_FILE="$MOD"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --repin)       REPIN=1; shift ;;
        --check-file)  CHECK_FILE="$2"; shift 2 ;;
        *)             echo "Unknown argument: $1"; exit 1 ;;
    esac
done

# ---- main Python worker ----
# All hash extraction and comparison is done in Python to avoid bash version
# dependencies (macOS ships bash 3.2 which lacks associative arrays).
python3 - "$CHECK_FILE" "$HASHFILE" "$REPIN" << 'PYEOF'
import re, hashlib, sys, os

modfile  = sys.argv[1]
hashfile = sys.argv[2]
repin    = sys.argv[3] == '1'

PV_NAMES = ['pv_u_gap', 'pv_yh', 'pv_r_lh_gap', 'pv_i', 'pv_i_uip']
TAG      = 'belief-companion VAR-PV literal'

def extract_hashes(modpath):
    """Extract SHA-256 of the RHS of each PV literal line by name+tag (not line number)."""
    with open(modpath, encoding='utf-8') as f:
        text = f.read()
    results = {}
    missing = []
    for name in PV_NAMES:
        pat = re.compile(
            r'^[ \t]*' + re.escape(name) + r'\s*=([^;\n]*);[^\n]*' + re.escape(TAG) + r'[^\n]*',
            re.MULTILINE
        )
        m = pat.search(text)
        if m:
            rhs = m.group(1).strip()
            results[name] = hashlib.sha256(rhs.encode('utf-8')).hexdigest()
        else:
            missing.append(name)
    return results, missing

def load_pinned(hashpath):
    """Load pinned hashes from pv_literal_hashes.txt."""
    pinned = {}
    if not os.path.isfile(hashpath):
        return pinned
    with open(hashpath, encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith('#'):
                continue
            parts = line.split()
            if len(parts) >= 2:
                pinned[parts[0]] = parts[1]
    return pinned

# ---- extract fresh hashes ----
fresh, missing = extract_hashes(modfile)
if missing:
    for name in missing:
        print(f'EXTRACTION FAIL: {name} — no line matching:')
        print(f'  {name} = ...; // {TAG} ...')
        print(f'  in {modfile}')
    print('\nPV-LITERAL GUARD: FAIL (extraction error)')
    sys.exit(1)

# ---- repin mode ----
if repin:
    print(f'=== check_pv_literals.sh --repin: recomputing hashes from {modfile} ===')
    if os.path.isfile(hashfile):
        with open(hashfile, encoding='utf-8') as f:
            lines = f.readlines()
        # Keep header comment lines; replace data lines
        header = [l for l in lines if l.startswith('#') or l.strip() == '']
    else:
        # Bootstrap scenario: hashfile does not yet exist — create from scratch
        header = [
            '# pv_literal_hashes.txt — pinned SHA-256 hashes for the five VAR-PV companion\n',
            '# literal expressions in archive/au_pac.mod (belief-companion VAR-PV literal tag).\n',
            '# Generated / updated by: archive/aux/check_pv_literals.sh --repin\n',
            '# Do not edit by hand. Commit after any legitimate regeneration.\n',
            '#\n',
        ]
    data = [f'{name:<12} {fresh[name]}\n' for name in PV_NAMES]
    with open(hashfile, 'w', encoding='utf-8') as f:
        f.writelines(header)
        f.writelines(data)
    print(f'pv_literal_hashes.txt updated ({len(data)} hashes):')
    for d in data:
        print(f'  {d.rstrip()}')
    sys.exit(0)

# ---- normal check mode ----
print(f'=== check_pv_literals.sh: checking PV literal hashes ({__import__("datetime").datetime.now().strftime("%Y-%m-%d %H:%M:%S")}) ===')
print(f'    mod file:  {modfile}')
print(f'    hash pins: {hashfile}')
print()

if not os.path.isfile(hashfile):
    print(f'FAIL: pv_literal_hashes.txt not found at {hashfile}')
    print('  Run: archive/aux/check_pv_literals.sh --repin  to create it.')
    sys.exit(1)

pinned = load_pinned(hashfile)
pass_count = 0
fail_msgs  = []

for name in PV_NAMES:
    fh = fresh[name]
    ph = pinned.get(name, '')
    if not ph:
        fail_msgs.append(f'  ! {name}: no pinned hash found in pv_literal_hashes.txt')
    elif fh == ph:
        print(f'  + PASS  {name}')
        pass_count += 1
    else:
        fail_msgs.append(f'  ! STALE {name}')
        fail_msgs.append(f'      pinned: {ph}')
        fail_msgs.append(f'      found:  {fh}')
        fail_msgs.append(f'      The VAR-PV literal for {name} in au_pac.mod does not match the')
        fail_msgs.append(f'      pinned checksum. Fix by one of:')
        fail_msgs.append(f'        (a) Accidental digit edit in au_pac.mod — restore from')
        fail_msgs.append(f'              archive/aux/pv_var_hvectors.txt, then:')
        fail_msgs.append(f'                matlab -sd archive/aux -batch "patch_pv"')
        fail_msgs.append(f'        (b) Legitimate regen (new VAR vintage) — update pins:')
        fail_msgs.append(f'                matlab -sd archive/aux -batch "build_pv_var"')
        fail_msgs.append(f'                matlab -sd archive/aux -batch "patch_pv"')
        fail_msgs.append(f'                archive/aux/check_pv_literals.sh --repin')

print()
if fail_msgs:
    fail_count = len(PV_NAMES) - pass_count
    print(f'PV-LITERAL GUARD: FAIL  (PASS={pass_count}  FAIL={fail_count})')
    for m in fail_msgs:
        print(m)
    sys.exit(1)
else:
    print(f'PV-LITERAL GUARD: PASS  ({pass_count}/5 expressions match pinned hashes)')
    sys.exit(0)
PYEOF
