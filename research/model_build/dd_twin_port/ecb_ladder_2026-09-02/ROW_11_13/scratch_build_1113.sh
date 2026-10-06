#!/bin/zsh
# scratch_build_1113.sh <SCR> -- ROW 11.13. The m4_scratch_build.sh idiom (§1.-328): cp -R dd_twin, symlink the
# read-only companions, apply row 8.3 through the SYMLINKED research/ path so apply_8_3.py's REPO resolves to
# $SCR (os.path.abspath is syntactic). NO FILE IN THE REAL REPO IS WRITTEN. Then the pilot runs inside $SCR.
set -e
SCR="$1"; [ -n "$SCR" ] || { echo "usage: $0 <SCR>" >&2; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../../../../.." && pwd)"
[ -e "$SCR" ] && { echo "ERROR: $SCR exists" >&2; exit 1; }
mkdir -p "$SCR"
cp -R "$REPO/dd_twin" "$SCR/dd_twin"
for d in dynare research data documentation; do ln -s "$REPO/$d" "$SCR/$d"; done
python3 "$SCR/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_8_3.py"
python3 "$SCR/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_8_3.py" --apply
grep -q "AU_RLONG_DIFF" "$SCR/dd_twin/blocks/financial.mod" && ! grep -q "AU_RLONG_DIFF" "$REPO/dd_twin/blocks/financial.mod"
echo "SCRATCH BUILT: 8.3 applied in \$SCR only"
