#!/usr/bin/env python3
"""apply_R417.py -- ruling R417 (register §1.-1145; the principal, 2026-11-07: "itmes 1 and 3. do items 5 and the t3 trims"), the lean-battery
changes. Process and tooling only; no model file is touched (the battery key moves only through run_step_fast.sh).
  item 1  a one-row batch goes from its clone Tier 0 straight to the landing battery (no screen): BATTERY_TIERS.md §7, CLAUDE.md's testing line
  item 3  run_step_fast.sh reuses a landing chain's pilot (PILOT_REUSE_LOG / PILOT_REUSE_BLOB) instead of running it twice, and says so in the .done
  item 5  run_screen.sh S6 reads W3e as D5 does (auspac/aux/screen_w3e_read.py): the record's pinned miss is OPEN-KNOWN, stricter than D5
  T3      the comparator trim (research/comparators/comparator_overlays_2026-09-29/run_t3_comparator.sh, t3_comparator_select.py, merge --over),
          the optimal-control citation (auspac/scenario/oc_cite.py; Check SCN S6 accepts a CITED report), BATTERY_TIERS.md §3/§4
Usage: python3 apply_R417.py --root <tree> --scratch <dir holding screen_w3e_read.py and oc_cite.py>. Anchors asserted; nothing written unless all apply."""
import os, shutil, sys
root = sys.argv[sys.argv.index('--root') + 1]; scr = sys.argv[sys.argv.index('--scratch') + 1]
E = {}
def ed(path, old, new): E.setdefault(path, []).append((old, new))

# ---------------------------------------------------------------- item 5: run_screen.sh S6
p = 'auspac/run_screen.sh'
ed(p, 'grep -q "^PF GATES (auspac, §6.5 PF half): ALL WALLS PASS" auspac/gates/pf_gates_auspac_report.txt || stop "S6 PF gates (W3e) not ALL WALLS PASS"\n',
   '# ⚖ R417 (register §1.-1145): S6 reads W3e as D5 does -- the record\'s own pinned miss is OPEN-KNOWN, not a stop -- and is STRICTER than D5: every\n'
   '#   other wall true, the W3E-R machinery healthy, no host failing that does not fail on the record, the failing hosts\' rho1 printed against the\n'
   '#   record\'s. The record\'s report is this clone\'s committed copy (HEAD, the live record at clone time) or SCREEN_RECORD_PFG.\n'
   '#   [superseded 2026-11-07, R417] stop unless ALL WALLS PASS (six rows in a row stopped on the standing row, each read by hand).\n'
   'PFG_REC=${SCREEN_RECORD_PFG:-${OUT%.log}_pfg_record.txt}; [ -n "${SCREEN_RECORD_PFG:-}" ] || git show HEAD:auspac/gates/pf_gates_auspac_report.txt > $PFG_REC 2>/dev/null\n'
   'W3R=$(python3 auspac/aux/screen_w3e_read.py auspac/gates/pf_gates_auspac_report.txt $PFG_REC auspac/aux/three_regime_pin.txt); say "$W3R"\n'
   'echo "$W3R" | grep -qE "^S6 W3e: (PASS|OPEN-KNOWN)" || stop "S6 PF gates (${W3R#S6 W3e: })"\n')
ed(p, 'say "S6 PF gates alone: ALL WALLS PASS ($(lap))"\n', 'say "S6 PF gates alone: PASS -- ${W3R#S6 W3e: } ($(lap))"\n')
ed(p, '#   S5 R0 LR mini (9 arms)                     S6 export + pf_gates_auspac ALONE (W1-W3, W3E-R with the per-host witness, the controls) + Check MF\n',
   '#   S5 R0 LR mini (9 arms)                     S6 export + pf_gates_auspac ALONE (W1-W3, W3E-R with the per-host witness, the controls) + Check MF;\n'
   '#                                              W3e read as D5 reads it (R417, auspac/aux/screen_w3e_read.py)\n')

# ---------------------------------------------------------------- item 3: run_step_fast.sh pilot reuse
p = 'auspac/run_step_fast.sh'
ed(p, '$M -batch "run(\'auspac/run_pilot.m\')"                    > auspac/ledger/logs/${S}_pilot.log 2>&1\n',
   '# ⚡ R417 item 3 (register §1.-1145): a landing chain that ran the pilot on THIS tree just before (and judged its gate) passes PILOT_REUSE_LOG and\n'
   '#   PILOT_REUSE_BLOB; the pilot is not run a second time when ALL hold: the log reached step 10 (PAC HOST PROBE) without \'PILOT: ABORTED\', the\n'
   '#   pilot gate report reads ALL PASS, and the joint\'s blob still equals PILOT_REUSE_BLOB. The log is copied to <TAG>_pilot.log under a header\n'
   '#   line the token block prints. Anything else: the pilot runs, as before.\n'
   'if [ -n "${PILOT_REUSE_LOG:-}" ] && [ -f "$PILOT_REUSE_LOG" ] && ! grep -q "PILOT: ABORTED" "$PILOT_REUSE_LOG" && grep -q "=== PILOT step 10" "$PILOT_REUSE_LOG" \\\n'
   '   && grep -q "PAC HOST PROBE:" "$PILOT_REUSE_LOG" && grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt \\\n'
   '   && [ "$(git hash-object auspac/model/consumption_joint.mod)" = "${PILOT_REUSE_BLOB:-none}" ]; then\n'
   '  { echo "PILOT REUSED (R417): $PILOT_REUSE_LOG on joint blob $PILOT_REUSE_BLOB -- the block and gate reports predate this battery by design"; cat "$PILOT_REUSE_LOG"; } > auspac/ledger/logs/${S}_pilot.log\n'
   '  echo "PILOT REUSED (R417) from $PILOT_REUSE_LOG -- joint blob ${PILOT_REUSE_BLOB:0:12}"\n'
   'else\n'
   '  $M -batch "run(\'auspac/run_pilot.m\')"                    > auspac/ledger/logs/${S}_pilot.log 2>&1\n'
   'fi\n')
ed(p, 'echo "--   its token describes whatever model it was last written against (trap 43)."\n',
   'echo "--   its token describes whatever model it was last written against (trap 43)."\n'
   'head -1 auspac/ledger/logs/${S}_pilot.log | grep "^PILOT REUSED"   # R417 item 3: why the block reports predate the battery\n')

# ---------------------------------------------------------------- T3: Check SCN S6 accepts a CITED optimal-control report
p = 'auspac/aux/check_scenario_tool.py'
ed(p, "    if not fresh(rt, 'record'): f.append(f\"S6 {s['name']} (record class): report is not on {whichmodel('record')}\")\n",
   "    if not fresh(rt, 'record') and not oc_cited(sp, s, rt): f.append(f\"S6 {s['name']} (record class): report is not on {whichmodel('record')}, nor CITED on it (oc_cite.py, R417)\")\n")
ed(p, "ocspecs = sorted((SC/'specs').glob('PHASE_OC_*.json'))\n",
   "ocspecs = sorted((SC/'specs').glob('PHASE_OC_*.json'))\n"
   "# R417 (register §1.-1145, the T3 trim): a PHASE_OC report solved on an older model is record-class FRESH when it carries a CITED line naming the\n"
   "# record AND oc_cite.py's test passes NOW (its inputs unchanged, its regime's class table and, for R0, the forecast of record within tolerance).\n"
   "def oc_cited(sp, s, rt):\n"
   "    if not (rec12 and re.search(r'(?m)^CITED at T3 \\S+ on the record %s ' % rec12, rt)): return False\n"
   "    import importlib.util as _iu\n"
   "    _s = _iu.spec_from_file_location('oc_cite', str(SC/'oc_cite.py')); _m = _iu.module_from_spec(_s); _s.loader.exec_module(_m)\n"
   "    return _m.check_one(str(sp), s)[0]\n")

# ---------------------------------------------------------------- BATTERY_TIERS.md and CLAUDE.md
p = 'auspac/BATTERY_TIERS.md'
ed(p, "| **T3 phase close** | T2 + all 13 examples + the full comparator re-run + `run_step.sh` (record tier) if a record is being sealed | 5–6 h, overnight | once per phase (DB9, and the end of DB1/DB3/DB5 if a model row landed) | the published artefacts are regenerated on the record |\n",
   "| **T3 phase close** | T2 + the PHASE examples (the optimal-control ones CITED where `auspac/scenario/oc_cite.py` allows, R417) + the comparator TRIMMED (`run_t3_comparator.sh <TAG>`: the sentinel, then only the MOVED families in full, the rest CITED in `comparator_provenance.txt`, R417) + `run_step.sh` (record tier) if a record is being sealed | 5–6 h at most; the trims cut it when the phase's rows are local (a phase that moves every family, e.g. one carrying RX1, re-runs everything) | once per phase, covering every row landed since the last close (R417: ONE close for RX1, FS3 and programme IS) | the published artefacts are regenerated on the record, or cited with the test that allows it |\n")
ed(p, "## 7. Tier S — the ROW SCREEN, and batched landings (ROW LS1, R284, register §1.-921; 2026-10-19)\n",
   "## 7. Tier S — the ROW SCREEN, and batched landings (ROW LS1, R284, register §1.-921; 2026-10-19)\n\n"
   "**R417 (2026-11-07, register §1.-1145).** (1) A ONE-ROW batch skips the screen: its clone Tier 0 goes straight to the landing battery, which re-runs every\n"
   "screen leg on the same joint (M9(a)'s screen M9C1 cost 29 min and told nothing ISDL1 did not). A batch of two or more rows keeps a screen per row (a\n"
   "batch kill is bisected with them). (3) A landing chain passes its pilot to the battery (`PILOT_REUSE_LOG`, `PILOT_REUSE_BLOB`; `run_step_fast.sh`).\n"
   "(5) S6 reads W3e as D5 does (`auspac/aux/screen_w3e_read.py`): the record's pinned miss is OPEN-KNOWN, a new failing host or an unhealthy W3E-R\n"
   "machinery still stops, and the failing hosts' rho1 is printed against the record's. The W3e READING itself stays the principal's (R404/R407).\n")
p = 'CLAUDE.md'
ed(p, "Only a candidate that Tier D supports goes to the\n>   screen (`run_screen.sh` in a clone, ~30 min, the pilot and PF walls) and then the landing battery, once per batch.",
   "Only a candidate that Tier D supports goes to the\n>   screen (`run_screen.sh` in a clone, ~30 min, the pilot and PF walls; a ONE-ROW batch skips it, R417) and then the landing battery, once per batch.")

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw in edits:
        c = t.count(old); assert c == 1, '%s: anchor found %d times: %r' % (path, c, old[:100]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_R417: %-36s %d edits' % (path, len(E[path])))
for src, dst in (('screen_w3e_read.py', 'auspac/aux/screen_w3e_read.py'), ('oc_cite.py', 'auspac/scenario/oc_cite.py')):
    shutil.copy(os.path.join(scr, src), os.path.join(root, dst)); print('apply_R417: %-36s new' % dst)
print('apply_R417: DONE')
