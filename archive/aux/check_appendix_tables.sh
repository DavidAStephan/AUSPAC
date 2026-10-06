#!/usr/bin/env bash
# check_appendix_tables.sh -- Stage 3 acceptance checks for the Appendix C/D generator
# pipeline (research/paper_rdp/rdp_fix_2026-07-31/C_appendix_generators.md §4). Read-only, no Dynare
# compile, no clean-tree precondition -- a viable Tier-3 Leg F candidate. Thin wrapper: the
# actual logic is check_appendix_tables.py (kept as pure python3 for testability).
#
# Run from repo root:      archive/aux/check_appendix_tables.sh
# Falsification tests:     archive/aux/check_appendix_tables.sh --falsify
#
# Exit 0 = PASS, 2 = WARN, 1 = FAIL.
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$SCRIPT_DIR/check_appendix_tables.py" "$@"
