#!/bin/zsh
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; S=$1
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod; P=$WS/auspac/probes/lr_probe.m
# variant INSTR: the probe's old terminal convention (T/2 setup, oo2T0 guess), model unchanged
python3 - "$P" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
a = "S0 = pf_exhibit_setup(T);  "; assert t.count(a) == 1; t = t.replace(a, "S0 = pf_exhibit_setup(T/2);")
b = "b0.guess = S0.ooT0.endo_simul;"; assert t.count(b) == 1; t = t.replace(b, "b0.guess = S0.oo2T0.endo_simul;")
open(p, 'w').write(t)
PY
( cd $WS && MINI_REGIMES=MCE MINI_ARMS=eps_pibar_au zsh auspac/run_mini.sh DEV_MS_INSTR > $S/ms_INSTR.log 2>&1 )
cp $WS/auspac/probes/lr_neutrality_report.txt $S/ms_INSTR.report; echo "INSTR done $(date +%H:%M)" >> $S/ms_chain.out
cp $LIVE/auspac/probes/lr_probe.m $P
python3 - "$J" <<'PY'
import re, sys
p = sys.argv[1]; t = open(p).read()
rx = re.compile(r'^(\s*au_rkb_wcash\s*=\s*)([^;]+)(;)', re.M); assert len(rx.findall(t)) == 1
t = rx.sub(lambda m: m.group(1) + '0' + m.group(3), t); open(p, 'w').write(t)
PY
( cd $WS && MINI_REGIMES=MCE MINI_ARMS=eps_pibar_au zsh auspac/run_mini.sh DEV_MS_WCASH > $S/ms_WCASH.log 2>&1 )
cp $WS/auspac/probes/lr_neutrality_report.txt $S/ms_WCASH.report; echo "WCASH done $(date +%H:%M)" >> $S/ms_chain.out
cp $LIVE/auspac/model/consumption_joint.mod $J
echo "STRIP2 DONE" >> $S/ms_chain.out
