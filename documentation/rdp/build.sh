#!/usr/bin/env bash
# build.sh — Tectonic build script for AUSPAC RDP
# Usage: ./build.sh [--clean]
#
# Tectonic handles package downloads and BibTeX automatically.
# Output: main.pdf in the same directory as this script.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_LOG_DIR="${SCRIPT_DIR}/_build_logs"
mkdir -p "${BUILD_LOG_DIR}"

LOG_FILE="${BUILD_LOG_DIR}/build_$(date +%Y%m%dT%H%M%S).log"

echo "Building AUSPAC RDP paper..."
echo "Working directory: ${SCRIPT_DIR}"
echo "Log: ${LOG_FILE}"

# Clean option: remove cached tectonic artifacts for this document
if [[ "${1:-}" == "--clean" ]]; then
  echo "Cleaning tectonic cache entries for main.tex..."
  rm -f "${SCRIPT_DIR}/main.pdf"
fi

# Run tectonic from the rdp directory so relative \input paths resolve correctly.
cd "${SCRIPT_DIR}"

tectonic main.tex 2>&1 | tee "${LOG_FILE}"

if [[ ${PIPESTATUS[0]} -eq 0 ]]; then
  echo ""
  echo "Build successful: ${SCRIPT_DIR}/main.pdf"
else
  echo ""
  echo "Build FAILED — see ${LOG_FILE}"
  exit 1
fi
