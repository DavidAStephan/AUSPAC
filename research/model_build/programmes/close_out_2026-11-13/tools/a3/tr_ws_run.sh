#!/bin/zsh
# tr_ws_run.sh <label> -- programme A3 group TR (spec specs/a3/TRADE.md). DRAFT, NOT RUN BY ITS AUTHOR. cl_ws_run.sh (group CL) pointed at
# tr_arm_paths.m: runs the probe on the RECORD joint and on ONE variant, both in the dev workspace (never the live tree), and prints the two tables.
#   TR_SET="p=v,..."   parameter edits for the variant (run_dev.sh's DEV_SET rule: exactly one assignment line per name)
#   TR_PATCH=<py>      a dev_patch_*.py for the variant (its own env switches pass through), applied AFTER TR_SET
#   TR_NOVARIANT=1     run the record only (a read of the record's arms; no variant needed)
#   TRA_ARMS / TRA_VARS / TRA_REGIMES / TRA_Q / TRA_RT / TRA_MT   passed to tr_arm_paths.m (see its header)
# Precondition: the workspace exists and is synced (run `zsh auspac/run_dev.sh <any label>` once first: it rsyncs auspac/, data/, archive/).
# Output: $WS/auspac/ledger/logs/TRW_<label>_{record,variant}.txt; token 'TR WS RUN: DONE'.
set -u
HERE=$(cd "$(dirname "$0")" && pwd); LIVE=$(cd "$HERE/../../../../../.." && pwd)
source $LIVE/auspac/aux/auspac_env.sh
L=${1:?label}; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; J=$WS/auspac/model/consumption_joint.mod
[ -d $WS/auspac/model ] || { echo "tr_ws_run: no workspace at $WS -- run auspac/run_dev.sh once first"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/   # the workspace = the live tree
mkdir -p $WS/auspac/ledger/logs; O=$WS/auspac/ledger/logs/TRW_${L}
VS=(record variant); [ "${TR_NOVARIANT:-0}" = 1 ] && VS=(record)
for V in $VS; do
  cp $LIVE/auspac/model/consumption_joint.mod $J
  if [ $V = variant ]; then
    if [ -n "${TR_SET:-}" ]; then
      python3 - "$J" "$TR_SET" <<'PY' || exit 1
import re, sys
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'TR_SET: {n} has {len(hits)} assignment lines'
    print(f'TR_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY
    fi
    [ -n "${TR_PATCH:-}" ] && { python3 "$TR_PATCH" "$J" || exit 1; }
    cmp -s $LIVE/auspac/model/consumption_joint.mod $J && { echo "tr_ws_run: the variant joint equals the record -- nothing to compare"; exit 1; }
  fi
  echo "tr_ws_run $L: $V joint $(git hash-object $J | cut -c1-12)"
  ( cd $WS/auspac/model && TRA_OUT=${O}_$V.txt TRA_TAG="$L $V ${TR_SET:-} ${TR_PATCH:-}" $AUSPAC_MATLAB -batch \
      "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$HERE'); addpath('../probes'); tr_arm_paths" > ${O}_$V.log 2>&1 )
  grep -q "TR ARM PATHS: DONE" ${O}_$V.txt || { echo "tr_ws_run $L: $V did not finish -- read ${O}_$V.log (judge by the token, not the exit code)"; exit 1; }
done
cp $LIVE/auspac/model/consumption_joint.mod $J   # leave the workspace on the record
for V in $VS; do cat ${O}_$V.txt; done
echo "TR WS RUN: DONE ($L)"
