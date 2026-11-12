#!/bin/zsh
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; S=$1
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
for V in "CTL:" "CTG:au_c_tg=0" "NRW:au_n_rw=-0.13791" "XFX:au_x_fx=0.10"; do
  L=${V%%:*}; KV=${V#*:}
  cp $LIVE/auspac/model/consumption_joint.mod $J
  if [ -n "$KV" ]; then python3 - "$J" "$KV" <<'PY'
import re, sys
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
n, v = [s.strip() for s in kv.split('=')]
rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
assert len(hits) == 1, (n, len(hits))
print('SET', n, hits[0][1].strip(), '->', v); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t); open(p, 'w').write(t)
PY
  fi
  ( cd $WS && MINI_REGIMES=MCE MINI_ARMS=eps_pibar_au zsh auspac/run_mini.sh DEV_MS_$L > $S/ms_$L.log 2>&1 )
  cp $WS/auspac/probes/lr_neutrality_report.txt $S/ms_$L.report 2>/dev/null
  echo "$L done $(date +%H:%M)" >> $S/ms_chain.out
done
echo "STRIP DONE" >> $S/ms_chain.out
