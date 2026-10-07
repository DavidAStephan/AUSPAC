#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_2_6_pin.py -- LADDER ROW 2.6, the ADJUDICATION half (no model change, no battery).
Edits, every anchor asserted EXACTLY ONCE, DRY RUN by default, --apply to write:
  1. auspac/aux/coverage_map_pin.txt: the header gains the ABSENT relation; the two T9 tranche-2
     comment lines this stage falsifies are restated [superseded]; the row-2.6 block (88 rows) is
     appended from row26_verdicts.py.   --ports appends the five PORT rows instead (after L27A).
  2. auspac/aux/check_coverage.py: S4 prints an ABSENT bucket (by ground), asserts every ABSENT
     note starts with RULED/DESIGN/DEFERRED and that the buckets SUM to the equation count, and
     gains NC5 (a synthetic ABSENT row with no ground must be refused).
  --table prints the markdown table for the prereg and exits.
"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
PIN  = os.path.join(REPO, 'auspac', 'aux', 'coverage_map_pin.txt')
CHK  = os.path.join(REPO, 'auspac', 'aux', 'check_coverage.py')
sys.path.insert(0, HERE)
import row26_verdicts as V

APPLY = '--apply' in sys.argv
PORTS = '--ports' in sys.argv
TABLE = '--table' in sys.argv

def once(s, old):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:80]!r}'

def fmt_row(r):
    prod, auspac, rel, note = r
    return f'{prod} | {auspac} | {rel} | {note}\n'

if TABLE:
    print('| production eq (line) | auspac equation | relation | ground / one-line reason |')
    print('|---|---|---|---|')
    import csv
    inv = {x['eq_name']: x for x in csv.DictReader(open(os.path.join(REPO, 'auspac', 'aux', 'coverage_inventory.csv')))}
    for prod, auspac, rel, note in V.ROWS + V.PORTS:
        first = note.split('. ')[0]
        first = first.replace('|', '/')
        ln = inv[prod]['line'] if prod in inv else '?'
        print(f'| `{prod}` (:{ln}) | `{auspac}` | {rel} | {first[:190]} |')
    sys.exit(0)

pin = open(PIN, encoding='utf-8').read()
chk = open(CHK, encoding='utf-8').read()

if PORTS:
    block = ('\n# ---- ⭐ LADDER ROW 2.6, THE PORT TRANCHE (battery L27A, §1.-300): five reporting-only equations ----------\n'
             '# prices.mod [F3]-[F5] (the ln_MN/ln_IBN/ln_GN idiom) and [T1]-[T2] (pi_au_trad, pi_au_nontrad).\n'
             '# Written AFTER the joint model carries the names (Check C S2 refuses them before). Every one is\n'
             '# PORTED UNWIRED and REPORTING-ONLY in production too; the prediction they share is 0 of 145 legs.\n')
    for r in V.PORTS:
        assert not re.search(r'^' + re.escape(r[0]) + r'\s*\|', pin, re.M), f'{r[0]} already pinned'
        block += fmt_row(r)
    new_pin = pin + block
    print(f'[ports] would append {len(V.PORTS)} PORT rows ({len(block)} chars)')
    if APPLY:
        open(PIN, 'w', encoding='utf-8').write(new_pin); print('WRITTEN', PIN)
    sys.exit(0)

# ---- 1. the pin ------------------------------------------------------------------------------
# (a) header: the relation vocabulary
old_hdr = "#   PARTIAL  some of production's terms only; the missing ones are named in the note.\n"
new_hdr = old_hdr + ("#   DDFORM   the ll->dd rewrite folds production's equation into a named auspac equation (gate G9).\n"
                     "#   MINT     production's insulated belief VAR, reproduced in the BELIEF namespace (STAGE 8a).\n"
                     "#   ABSENT   ⭐ LADDER ROW 2.6 (2026-09-03, §1.-300): the auspac has NO EQUATION for this object. The\n"
                     "#            auspac column is EMPTY and the note's FIRST WORD is the ground -- RULED (a written\n"
                     "#            ruling forbids the faithful build, § cited), DESIGN (the dd auspac has no such object, or\n"
                     "#            a build would be a second disagreeing copy of one it has), DEFERRED (constructible; the\n"
                     "#            reason and recipe named). Check C asserts the ground. ⛔ NOT coverage, counts toward\n"
                     "#            nothing; it exists so that UNADJUDICATED means `nobody looked` and nothing else.\n")
once(pin, old_hdr)
pin2 = pin.replace(old_hdr, new_hdr)
# (b) the two falsified T9 tranche-2 comment lines
for old, new in V.RESTATE:
    once(pin2, old)
    pin2 = pin2.replace(old, new)
# (c) the block
for r in V.ROWS:
    assert not re.search(r'^' + re.escape(r[0]) + r'\s*\|', pin2, re.M), f'{r[0]} already pinned'
block = V.header(len(V.ROWS))
for r in V.ROWS:
    block += fmt_row(r)
pin2 = pin2 + block
print(f'[pin] header +{len(new_hdr)-len(old_hdr)} chars; {len(V.RESTATE)} restatements; block {len(V.ROWS)} rows, {len(block)} chars')

# ---- 2. check_coverage.py --------------------------------------------------------------------
old_c1 = "    una  = sum(r['relation'] == 'UNADJUDICATED' for r in rows)\n"
new_c1 = old_c1 + (
"    # ⭐⭐ LADDER ROW 2.6 (2026-09-03, §1.-300): ABSENT, the SIXTH class. The auspac has NO EQUATION for\n"
"    # the object, and somebody looked. Until now such a row was either UNADJUDICATED ('nobody\n"
"    # looked') or a verdict in a COMMENT no tool reads -- FINDINGS_M6_STAGE1.md §4.2 called that\n"
"    # 'honest but wrong-shaped'. The pin's auspac column is EMPTY and the note's first word is the\n"
"    # GROUND, which S4 asserts so the class cannot decay into a bare label:\n"
"    #   RULED     a written register ruling forbids the faithful build (the § is in the note)\n"
"    #   DESIGN    the dd auspac has no such object, or a build would be a second disagreeing copy of\n"
"    #             one it already carries (§1.-254(3)'s class: two aggregates in one model)\n"
"    #   DEFERRED  constructible, not built; the reason and the recipe are in the note\n"
"    # ⛔ NOT COVERAGE AND NOT AN ESCAPE HATCH: it adds to nothing, the UNADJUDICATED ratchet still\n"
"    # only falls, COVERAGE still only rises, and the generator still computes an ABSENT row's\n"
"    # `blocker` mechanically from its reads (make_coverage_inventory.py:580-625).\n"
"    absn = sum(r['relation'] == 'ABSENT' for r in rows)\n"
"    abs_ground = {}\n"
"    pin_notes = {}\n"
"    for raw in open(PIN, encoding='utf-8'):\n"
"        if raw.strip().startswith('#') or '|' not in raw:\n"
"            continue\n"
"        p = [x.strip() for x in raw.split('|')]\n"
"        if len(p) > 2 and p[2] == 'ABSENT':\n"
"            pin_notes[p[0]] = p[3] if len(p) > 3 else ''\n"
"    for name, note in pin_notes.items():\n"
"        g = absent_ground(note)\n"
"        if g is None:\n"
"            fails.append(f'S4: ABSENT row `{name}` carries no ground -- its note must begin RULED: / DESIGN: / DEFERRED:')\n"
"        else:\n"
"            abs_ground[g] = abs_ground.get(g, 0) + 1\n"
"    # an ABSENT row must have an EMPTY auspac column: a name there would be a SUBST/PARTIAL claim wearing\n"
"    # the wrong label, and S2 would not see it (it only checks names that ARE given)\n"
"    for raw in open(PIN, encoding='utf-8'):\n"
"        if raw.strip().startswith('#') or '|' not in raw:\n"
"            continue\n"
"        p = [x.strip() for x in raw.split('|')]\n"
"        if len(p) > 2 and p[2] == 'ABSENT' and p[1]:\n"
"            fails.append(f'S4: ABSENT row `{p[0]}` names a auspac equation `{p[1]}` -- ABSENT means NO equation; pick SUBST/PARTIAL/DDFORM or empty the column')\n"
)
once(chk, old_c1)
chk2 = chk.replace(old_c1, new_c1)

old_c2 = "    P(f'  S4 UNADJUDICATED {una} ; PORTABLE NOW (all reads exist in the auspac) {now}')\n"
new_c2 = (
"    P(f'  S4   NOT coverage, reported beside it: ABSENT {absn} -- the auspac has NO EQUATION for the object,')\n"
"    P(f'  S4   and somebody looked: ' + ', '.join(f'{k} {v}' for k, v in sorted(abs_ground.items())) + '  (row 2.6, §1.-300)')\n"
"    # ⭐ THE SUM CONTROL: every equation is in exactly one bucket. A relation outside the vocabulary\n"
"    # (a typo, a new class added without this line) would otherwise vanish from every printed count\n"
"    # while UNADJUDICATED fell -- the silent-default failure this whole file exists to prevent.\n"
"    tot = port + sub + par + ddf + mnt + mntp + absn + una\n"
"    P(f'  S4 ⭑ SUM CONTROL: PORT + SUBST + PARTIAL + DDFORM + MINT(+P) + ABSENT + UNADJUDICATED = {tot} of {n} : {tot == n}')\n"
"    if tot != n:\n"
"        odd = sorted({r['relation'] for r in rows} - {'PORT','UNADJUDICATED','ABSENT'} - {x for x in {r['relation'] for r in rows} if x.startswith(('SUBST','PARTIAL','DDFORM','MINT'))})\n"
"        fails.append(f'S4: the relation buckets sum to {tot}, not {n} -- a relation outside the vocabulary: {odd}')\n"
) + old_c2
once(chk2, old_c2)
chk2 = chk2.replace(old_c2, new_c2)

# the ground classifier as a module-level function (so NC5 can call it), placed before main()
old_c3 = "def main():\n    fails = []\n"
new_c3 = (
"ABSENT_GROUNDS = ('RULED', 'DESIGN', 'DEFERRED')\n"
"def absent_ground(note):\n"
"    \"\"\"The ground an ABSENT row's note declares in its first word, or None.\"\"\"\n"
"    m = re.match(r'\\s*(RULED|DESIGN|DEFERRED)\\s*:', note or '')\n"
"    return m.group(1) if m else None\n\n"
) + old_c3
once(chk2, old_c3)
chk2 = chk2.replace(old_c3, new_c3)
# `re` is imported inside main() today; the classifier needs it at module level
old_c4 = "import csv, os, subprocess, sys\n"
new_c4 = "import csv, os, re, subprocess, sys\n"
once(chk2, old_c4)
chk2 = chk2.replace(old_c4, new_c4)

old_c5 = "    if not nc3:\n        fails.append('CONTROL NC3: the belief-core name set accepts anything -- MINT cannot be trusted')\n"
new_c5 = old_c5 + (
"    # ⭐ NC5 (row 2.6): the ABSENT ground classifier must REFUSE a note with no ground and ACCEPT each\n"
"    # of the three -- a guard that cannot be seen failing proves nothing (§1.-56).\n"
"    nc5 = (absent_ground('the auspac has no such object') is None\n"
"           and absent_ground('DEFERRED: constructible') == 'DEFERRED'\n"
"           and absent_ground('RULED: §1.-254(3)') == 'RULED'\n"
"           and absent_ground('DESIGN: one host') == 'DESIGN')\n"
"    P(f'  NEGATIVE CONTROL NC5: an ABSENT note without a ground is REFUSED, each ground ACCEPTED   : {nc5}')\n"
"    if not nc5:\n"
"        fails.append('CONTROL NC5: the ABSENT ground classifier does not discriminate -- ABSENT cannot be trusted')\n"
)
once(chk2, old_c5)
chk2 = chk2.replace(old_c5, new_c5)
print(f'[check_coverage] 5 anchors, +{len(chk2)-len(chk)} chars')

if APPLY:
    open(PIN, 'w', encoding='utf-8').write(pin2)
    open(CHK, 'w', encoding='utf-8').write(chk2)
    print('WRITTEN', PIN); print('WRITTEN', CHK)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
