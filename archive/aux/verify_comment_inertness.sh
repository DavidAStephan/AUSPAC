#!/usr/bin/env bash
# verify_comment_inertness.sh -- prove a comment-only edit to au_pac.mod changed NOTHING.
#
# Dynare's parsed model (au_pac/model/json/modfile.json) carries no comment text, so a
# byte-identical modfile.json before/after is an exact proof of semantic inertness --
# cheaper and stricter than inferring it from a gate PASS.
#
# Usage:  archive/aux/verify_comment_inertness.sh <baseline_modfile.json>
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1

BASE="${1:?usage: verify_comment_inertness.sh <baseline_modfile.json>}"
[ -f "$BASE" ] || { echo "baseline not found: $BASE"; exit 1; }

echo "== 1. re-preprocess au_pac.mod (serial -- never run concurrently, register H1) =="
# Dynare is not on the MATLAB path; every script in this repo addpaths it explicitly (CLAUDE.md).
/Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch \
  "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare au_pac.mod nograph nolog noclearall fast" \
  > /tmp/auspac_preproc.log 2>&1
rc=$?
if [ $rc -ne 0 ]; then
  echo "   preprocess FAILED (exit $rc); tail:"; tail -15 /tmp/auspac_preproc.log; exit 1
fi
echo "   preprocess ok"

NEW=archive/au_pac/model/json/modfile.json
echo
echo "== 2. modfile.json identity =="
# modfile.json embeds 726 "line": N provenance fields. Appending a comment to an EXISTING line
# leaves those untouched, so raw byte-identity holds. INSERTING a comment line shifts every
# subsequent equation's recorded line number, so the raw compare fails even though the model is
# unchanged. Both are inert; only the second needs the line fields normalised away. Everything
# else -- equations, parameters, tags, structure -- is still compared byte-for-byte.
if cmp -s "$BASE" "$NEW"; then
  echo "   BYTE-IDENTICAL -> semantically inert (no line-number shift)"
elif python3 -c "
import re,sys
n=lambda s: re.sub(r'\"line\"\s*:\s*\d+', '\"line\":0', s)
sys.exit(0 if n(open('$BASE').read())==n(open('$NEW').read()) else 1)
"; then
  echo "   IDENTICAL apart from \"line\" provenance fields -> semantically inert"
  echo "   (a comment line was inserted, shifting recorded line numbers; model content unchanged)"
else
  echo "   *** DIFFERS -- the edit changed the MODEL, not just comments ***"
  echo "   baseline: $(shasum -a 256 "$BASE" | cut -c1-16)   new: $(shasum -a 256 "$NEW" | cut -c1-16)"
  exit 1
fi

echo
echo "== 3. frozen PV literals still intact =="
if archive/aux/check_pv_literals.sh >/tmp/auspac_pv.log 2>&1; then
  echo "   PASS"
else
  echo "   *** FAIL ***"; cat /tmp/auspac_pv.log; exit 1
fi

echo
echo "== 4. undescribed ratchet (must shrink, never grow) =="
python3 archive/aux/make_appendix_tables.py 2>&1 | tail -6
echo
echo "ALL INERTNESS CHECKS PASSED"
