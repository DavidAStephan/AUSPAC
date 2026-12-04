#!/bin/zsh
# oe3_walls.sh -- programme OB, row OE3, run OE3-W (specs/OE3_SPEC.md sections 7 K4 and 9; register 1.-1238). ONLY IF IO PASSES K1 TO K3.
# The forward walls on the IO-patched WORKSPACE joint: rdp_review_rows_2026-12-02/tools/rv_post.sh part P2 WITHOUT the pilot (IO changes no
# estimate, so nothing re-estimates or re-mints): a fresh sync of the live tree to ~/AUSPAC_devws, the IO edit re-applied to the workspace joint
# (run_dev.sh's DEV_SET au_em_a=1.0, then patches/oe3_pcdv_switch.py with OE3_K=0) and its hash asserted equal to run IO's, then
# run_pf_gates_only in the workspace. The report is copied to evidence/OE3_IO_pf_gates.txt and proved NEW by its run stamp. NOTHING in the
# live tree is written. K4 is printed mechanically where the report states it: W1 or W2 FALSE, the report's verdict WALLS MISS, W3e FALSE, the
# witness not INVARIANT, or AU_PQ_NM's E(L2) at or over the R492 floor -> KILL; a VOID report, a missing leg or 'PF GATES: ABORTED' -> STOP, no DONE. Not determined at build time (spec, 'What I could not determine'): whether run_pf_gates_only accepts a
# patched joint with the RECORD's pilot side files; the workspace carries the record's, which is what Tier D's MCE panel also uses.
# GATE: K1 and K2 are read from evidence/OE3_IO_vsN_lr_diff.txt; the controls C3, C5 (OE3_X_controls.txt, OE3_C5_lr_pair.txt), C2 on IO
# (OE3_S_IO.txt) and IO's mechanical K3 exchange-rate leg must read PASS, of IO's joint; the rest of K3 is the adjudicator's read (spec section 7), so the caller states it:
#   OE3_K3=PASS caffeinate -ims zsh oe3_walls.sh > evidence/oe3_walls.log 2>&1        (~25 min; one MATLAB at a time; tokens, never exit codes)
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; PRG=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$PRG/build/OE3; EV=$PRG/evidence
WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; PATCH=$B/patches/oe3_pcdv_switch.py
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "OE3-W: STOP -- a MATLAB is running"; exit 1; }
BATT=$(pmset -g batt | tail -1); say "power: $BATT"
if echo "$BATT" | grep -q discharging && [ "${OE3_ALLOW_BATTERY:-0}" != 1 ]; then say "OE3-W: STOP -- on battery (OE3_ALLOW_BATTERY=1 to override)"; exit 1; fi
LRD=$EV/OE3_IO_vsN_lr_diff.txt
[ -s $LRD ] || { say "OE3-W: STOP -- no $LRD (run oe3_dev.sh IO and X first)"; exit 1; }
grep -q "; K1 PASS; K2 PASS" $LRD || { say "OE3-W: STOP -- K1 or K2 is not PASS: $(grep -h '^OE3 LR DIFF' $LRD)"; exit 1; }
[ "${OE3_K3:-}" = PASS ] || { say "OE3-W: STOP -- K3 (the D3-class sign read and the eps_i exchange-rate leg) must be adjudicated PASS first: set OE3_K3=PASS"; exit 1; }
[ -s $EV/OE3_IO_joint.txt ] || { say "OE3-W: STOP -- no $EV/OE3_IO_joint.txt"; exit 1; }
WANT=$(awk '{print $1}' $EV/OE3_IO_joint.txt)
# ---- the controls IO's reads rest on (fixer pass 3, 2026-12-04; before it OE3-W could be launched after C3, C5 or C2 had FAILED, because the gate read
# only K1, K2 and the stated K3). Each is read from the file the step that measured it wrote, and must be of the IO joint about to be re-applied.
XC=$EV/OE3_X_controls.txt
[ -s $XC ] && grep -q '^OE3-X: DONE' $XC || { say "OE3-W: STOP -- no complete $XC (run oe3_dev.sh X on A, IO and C first)"; exit 1; }
grep -q "^OE3-X CONTROLS .* IO $WANT " $XC || { say "OE3-W: STOP -- $XC is not of the IO joint $WANT: $(head -1 $XC | cut -c1-200)"; exit 1; }
grep -q '^OE3-X C3: PASS' $XC || { say "OE3-W: STOP -- C3 (the planted control: the switch in the right place) is not PASS: $(grep -h '^OE3-X C3' $XC)"; exit 1; }
grep -q '^OE3-X C5: PASS' $XC || { say "OE3-W: STOP -- C5 (IO equals D-C off the commodity arm) is not PASS: $(grep -h '^OE3-X C5' $XC)"; exit 1; }
C5F=$EV/OE3_C5_lr_pair.txt
grep -q '^C5 LR: PASS' $C5F 2>/dev/null && grep -q '^C5 PANEL: PASS' $C5F && grep -q '^OE3 C5 PAIR: DONE (C5 LR PASS, C5 PANEL PASS)' $C5F || { say "OE3-W: STOP -- $C5F lacks both C5 PASS lines and its DONE line"; exit 1; }
grep -q '^OE3-X K3 exchange-rate leg (IO): PASS' $XC || { say "OE3-W: STOP -- the mechanical K3 exchange-rate leg of IO is not PASS: $(grep -h '^OE3-X K3 exchange-rate leg (IO)' $XC)"; exit 1; }
SIO=$EV/OE3_S_IO.txt
grep -q '^OE3-S C2 (IO): PASS' $SIO 2>/dev/null && grep -q '^PROBE OE3-S-IO: DONE' $SIO && grep -q "| joint $WANT" $SIO || { say "OE3-W: STOP -- $SIO lacks 'OE3-S C2 (IO): PASS', its DONE token, or is not of the joint $WANT (run oe3_dev.sh S)"; exit 1; }
say "OE3-W: controls read -- C3 PASS, C5 PASS (LR and panel), C2 (IO) PASS, K1 PASS, K2 PASS, K3 exchange-rate leg PASS, K3 adjudicated PASS (OE3_K3); IO joint $WANT"
# ---- the workspace: a fresh sync (rv_post.sh P2), then the IO edit
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod
python3 - "$J" "au_em_a=1.0" <<'PY' || { say "OE3-W: STOP -- DEV_SET failed"; exit 1; }
import re, sys   # run_dev.sh:37-46's DEV_SET, copied
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'DEV_SET: {n} has {len(hits)} assignment lines in the joint (expected 1)'
    print(f'DEV_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY
OE3_K=0 python3 $PATCH $J || { say "OE3-W: STOP -- the patch failed"; exit 1; }
GOT=$(git hash-object $J | cut -c1-12)
[ "$GOT" = "$WANT" ] || { cp $REPO/auspac/model/consumption_joint.mod $J; say "OE3-W: STOP -- the workspace joint is $GOT, run IO ran $WANT (workspace joint restored)"; exit 1; }
say "OE3-W: workspace joint $GOT = run IO's; $(diff $REPO/auspac/model/consumption_joint.mod $J | grep -c '^>') line(s) differ from the record"
# ---- the walls
T0=$(date '+%Y-%m-%d %H:%M:%S')
( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/OE3_IO_pfg.log 2>&1 )
cp $REPO/auspac/model/consumption_joint.mod $J   # leave the workspace joint pristine BEFORE any exit (nit b, fixer pass 3: the ABORTED exit left it patched)
grep -q "PF GATES: ABORTED" $EV/OE3_IO_pfg.log && { say "OE3-W: STOP -- the gate ABORTED (no K4 verdict; read by hand whether the forward solve failed, a KILL, or the setup did): $(grep -h -A4 'PF GATES: ABORTED' $EV/OE3_IO_pfg.log | head -6 | cut -c1-250)"; exit 1; }
R=$WS/auspac/gates/pf_gates_auspac_report.txt
rm -f $EV/OE3_IO_pf_gates.txt   # an earlier copy must never be read as this run's
ST=$(grep -m1 '^run stamp:' $R 2>/dev/null | cut -c12-30)
[[ -n "$ST" && ! "$ST" < "$T0" ]] || { say "OE3-W: STOP -- the gate report is not new (stamp '$ST', run started $T0): read $EV/OE3_IO_pfg.log"; exit 1; }
cp $R $EV/OE3_IO_pf_gates.txt
say "OE3-W walls (run stamp $ST): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/OE3_IO_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|W3E-R WARN|W3E-R SMALL|W3E-R NC-R|^PF GATES" $EV/OE3_IO_pf_gates.txt | cut -c1-260
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/OE3_IO_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
# ---- K4, mechanically
python3 - $EV/OE3_IO_pf_gates.txt <<'PY'
import re, sys
t = open(sys.argv[1], encoding='utf-8', errors='replace').read()
w3e = re.search(r'WALL W3e\s*:\s*(\w+)', t); wit = re.search(r'W3E-R WITNESS \(v2[^\n]*-- (\w+)', t)
fl = re.search(r'E\(L2\) under the floor ([0-9.eE+-]+)', t); pq = re.search(r'(?m)^\s+AU_PQ_NM\s+ec [0-9.]+ rho1 [^\n]*?E\(L2\) ([0-9.eE+-]+) N2', t)
w3 = w3e.group(1) if w3e else None; wv = wit.group(1) if wit else None
floor = float(fl.group(1)) if fl else None; el2 = float(pq.group(1)) if pq else None
# a leg whose line the regex does not find is ABSENT, never KILL (build finding OE3.2a): the row must be read by hand before any verdict
# W1, W2 and the report's own verdict line are legs since fixer pass 3 (nit c: adoption clause (2) needs W1, W2 and W3e TRUE, and D5 does not read W1)
w1 = re.search(r'(?m)^WALL W1\s*:\s*(\w+)', t); w2 = re.search(r'(?m)^WALL W2\s*:\s*(\w+)', t)
fin = re.search(r'(?m)^PF GATES \(auspac[^)]*\): (ALL WALLS PASS|WALLS MISS|VOID)', t)
if fin and fin.group(1) == 'VOID':
    print('OE3-W K4: VOID -- the gate report says a correctness leg failed or a control did not fire; nothing is adjudicated from this run')
    sys.exit(3)
k = []
k.append(('W1', None if w1 is None else w1.group(1) == 'true', f'WALL W1 : {w1.group(1) if w1 else "ABSENT (no WALL W1 line)"}'))
k.append(('W2', None if w2 is None else w2.group(1) == 'true', f'WALL W2 : {w2.group(1) if w2 else "ABSENT (no WALL W2 line)"}'))
k.append(('verdict', None if fin is None else fin.group(1) == 'ALL WALLS PASS', f'report verdict {fin.group(1) if fin else "ABSENT (no PF GATES (auspac ...) closing line)"}'))
k.append(('W3e', None if w3 is None else w3 == 'true', f'WALL W3e : {w3 or "ABSENT (no WALL W3e line)"}'))
k.append(('witness', None if wv is None else wv == 'INVARIANT', f'witness {wv or "ABSENT (no W3E-R WITNESS (v2 line)"}'))
k.append(('AU_PQ_NM', None if (el2 is None or floor is None) else el2 < floor,
          f'AU_PQ_NM E(L2) {"ABSENT (no AU_PQ_NM host row)" if el2 is None else f"{el2:.3e}"} against the floor '
          f'{"ABSENT (no floor line)" if floor is None else f"{floor:.3e}"} (the record 8.21e-06)'))
for n, ok, s in k:
    print(f'K4 {n}: {s} -> {"ABSENT" if ok is None else ("PASS" if ok else "KILL")}')
miss = [n for n, ok, _ in k if ok is None]
if miss:
    print(f'OE3-W K4: INCOMPLETE -- {", ".join(miss)} not found in the report; read those rows by hand, no K4 verdict is printed')
    sys.exit(2)
allok = all(ok for _, ok, _ in k)
print(f'OE3-W K4: {"PASS (an IO pass is FOR THE PRINCIPAL, K5; it is not adoption-complete)" if allok else "KILL (the legs marked KILL above)"}')
PY
K4RC=$?
[ $K4RC -eq 0 ] || { say "OE3-W: STOP -- K4 not read in full or VOID (the parser returned $K4RC: 2 INCOMPLETE, 3 VOID; read $EV/OE3_IO_pf_gates.txt by hand)"; exit 1; }
say "OE3-W: DONE"
