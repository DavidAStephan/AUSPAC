#!/bin/zsh
# auspac_env.sh -- ROW DB7.1 (register §1.-747): THE ONE CONFIG FILE. Every runner sources this; every path literal in live code reads it.
# Set the three variables in your shell (or in a ~/.auspacrc you source first) to run on another machine; unset, the defaults below are
# the author's machine, so today's setup keeps working unchanged. zsh and bash.
#   AUSPAC_ROOT    the repository root (derived from this file's location when unset)
#   AUSPAC_MATLAB  the MATLAB executable (R2026a)
#   AUSPAC_DYNARE  Dynare's matlab/ folder (7.0)
_here="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")" && pwd)"
export AUSPAC_ROOT="${AUSPAC_ROOT:-$(cd "$_here/../.." && pwd)}"
export AUSPAC_MATLAB="${AUSPAC_MATLAB:-/Applications/MATLAB_R2026a.app/bin/matlab}"
export AUSPAC_DYNARE="${AUSPAC_DYNARE:-/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab}"
unset _here
# portable helpers for the two macOS-only calls the runners used (DB7.1): keep the machine awake if the tool exists; a file's mtime.
# ROW RV0.4 (2026-10-27): -dims, not -i: '-i' alone does not hold a lid-closed or display sleep (memory: lid-closed sleep, 10-26).
auspac_keepawake() { command -v caffeinate >/dev/null 2>&1 && caffeinate -dims -w $$ & }
auspac_mtime() { stat -f %m "$1" 2>/dev/null || stat -c %Y "$1"; }
