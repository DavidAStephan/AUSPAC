#!/bin/zsh
# cl_ws_run.sh <label> -- programme A3 group CL (spec specs/a3/CL.md). DRAFT, NOT RUN BY ITS AUTHOR. Runs cl_arm_paths.m on the RECORD joint and
# on ONE variant, both in the dev workspace (never the live tree), and prints the two path tables one under the other.
#   CL_SET="p=v,..."   parameter edits for the variant (run_dev.sh's DEV_SET rule: exactly one assignment line per name)
#   CL_PATCH=<py>      a dev_patch_*.py for the variant (its own env switches pass through), applied AFTER CL_SET
#   CLA_ARMS / CLA_VARS / CLA_REGIMES / CLA_Q / CLA_RT / CLA_MT   passed to cl_arm_paths.m (see its header)
# Precondition: the workspace exists and is synced (run `zsh auspac/run_dev.sh <any label>` once first: it rsyncs auspac/, data/, archive/).
# Output: $WS/auspac/ledger/logs/CLW_<label>_{record,variant}.txt; token 'CL WS RUN: DONE'.
set -u
HERE=$(cd "$(dirname "$0")" && pwd); LIVE=$(cd "$HERE/../../../../../.." && pwd)
source $LIVE/auspac/aux/auspac_env.sh
L=${1:?label}; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; J=$WS/auspac/model/consumption_joint.mod
[ -d $WS/auspac/model ] || { echo "cl_ws_run: no workspace at $WS -- run auspac/run_dev.sh once first"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/   # the workspace = the live tree
mkdir -p $WS/auspac/ledger/logs; O=$WS/auspac/ledger/logs/CLW_${L}
for V in record variant; do
  cp $LIVE/auspac/model/consumption_joint.mod $J
  if [ $V = variant ]; then
    if [ -n "${CL_SET:-}" ]; then
      python3 - "$J" "$CL_SET" <<'PY' || exit 1
import re, sys
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'CL_SET: {n} has {len(hits)} assignment lines'
    print(f'CL_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY
    fi
    [ -n "${CL_PATCH:-}" ] && { python3 "$CL_PATCH" "$J" || exit 1; }
    cmp -s $LIVE/auspac/model/consumption_joint.mod $J && { echo "cl_ws_run: the variant joint equals the record -- nothing to compare"; exit 1; }
  fi
  echo "cl_ws_run $L: $V joint $(git hash-object $J | cut -c1-12)"
  ( cd $WS/auspac/model && CLA_OUT=${O}_$V.txt CLA_TAG="$L $V ${CL_SET:-} ${CL_PATCH:-}" $AUSPAC_MATLAB -batch \
      "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$HERE'); addpath('../probes'); cl_arm_paths" > ${O}_$V.log 2>&1 )
  grep -q "CL ARM PATHS: DONE" ${O}_$V.txt || { echo "cl_ws_run $L: $V did not finish -- read ${O}_$V.log (judge by the token, not the exit code)"; exit 1; }
done
cp $LIVE/auspac/model/consumption_joint.mod $J   # leave the workspace on the record
cat ${O}_record.txt ${O}_variant.txt
echo "CL WS RUN: DONE ($L)"
