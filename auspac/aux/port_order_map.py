#!/usr/bin/env python3
"""port_order_map.py -- THE PORT-ORDER MAP (completion workflow T0.2, research/model_build/dd_twin_port/lean/ROW_T0.md).

WHY IT EXISTS. The completion workflow's §E: every reverted row was a correct port that flipped legs
while the REST OF ITS BLOCK was missing. "Which equation next" was a guess. This turns it into a
topological question from two artefacts that already exist and a third that locates equations:
  auspac/aux/coverage_inventory.csv   one row per production equation: lhs, `reads`, relation,
                                       and the inventory's OWN `blocker` column (generated there)
  auspac/aux/coverage_map_pin.txt     the adjudicated mapping; ABSENT's first note word = its ground
  auspac/parity/equivalence_legs.csv  every scored leg's verdict and ATTRIBUTED(unported:<block>)
  auspac/blocks/*.mod                 [name='X'] tags -> which auspac block file carries auspac eq X

THE WORK SET: relation PARTIAL, SUBST, and ABSENT whose ground is DEFERRED. ABSENT/DESIGN and
ABSENT/RULED are excluded (T5.3: do not build); PORT, DDFORM, MINT are done.

FOR EACH WORK-SET ROW it prints: its auspac block (located by tag, or '-' for ABSENT), the scored legs
that block owns that are not INSIDE (UNPORTED = licensed by ATTRIBUTED(unported:<block>); DEFECT =
owned by the block through equivalence_battery.m's own leg->block map), the rows that READ it
(direct, and the transitive count), and the NOT-YET-FAITHFUL rows it reads. Then a topological order
over the work set (Tarjan SCCs condensed; ties broken by leverage).

⚠ STATED LIMITS. (1) A leg is attributed to a BLOCK, not an equation -- that is the granularity
equivalence_legs.csv carries, so "leverage" is per-block and every row in a block shares it. (2) An
ABSENT row has no auspac block, so its leverage is only its dependents'. (3) Edges are production's
reference graph (`reads`), lagged and contemporaneous alike: a porting order, not a solution order.

CONTROLS (exit 1 if C1 or C2 fails; C3 prints findings):
  C1  row counts by relation equal a fresh parse of coverage_map_pin.txt
  C2  every variable the inventory's `blocker` names as UPSTREAM-* is in this map's recomputed
      unavailable-input set -- two independent routes to the same fact. ⚠ A CONTAINMENT test: it
      catches a MISSING dependency, and CANNOT see a false EXTRA one the map adds (verifier read, row T0)
  C3  every block licensing an UNPORTED leg owns >= 1 work-set row; an orphan is a FINDING

USAGE:  python3 auspac/aux/port_order_map.py      -> auspac/aux/port_order_map_report.txt
"""
import csv, collections, glob, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
INV = os.path.join(HERE, 'coverage_inventory.csv')
PIN = os.path.join(HERE, 'coverage_map_pin.txt')
LEGS = os.path.join(ROOT, 'parity', 'equivalence_legs.csv')
OUT = os.path.join(HERE, 'port_order_map_report.txt')
DONE = {'PORT', 'PORT-EXACT', 'DDFORM', 'MINT'}   # R105 (register 1.-625)          # rows that are structurally done (never in the work set)
# ⛔ BUT AN INPUT IS FAITHFULLY AVAILABLE ONLY IF PORT OR DDFORM. A MINT state lives in the BELIEF
# namespace, which the joint model never cherrypicks, so a LIVE equation reading b_* has no such input.
# make_coverage_inventory.py:602-604 says the same (`pin_rel ... not in ('PORT', 'DDFORM')`). The first
# run used DONE here and C2 FIRED on pv_r_lh_gap's five b_* reads -- the control caught the map, not the
# inventory (row T0, M2).
AVAIL = {'PORT', 'PORT-EXACT', 'DDFORM'}   # R105 (register 1.-625)
# AUSPAC block FILE -> the block NAME equivalence_legs.csv uses. Design-2 variants map to their block.
FILE2BLK = [('business_inv_m', 'mining'), ('business_inv', 'ib_nm'), ('mining', 'mining'),
            ('consumption', 'consumption-remainder'), ('dwelling', 'housing'), ('housing', 'housing'),
            ('employment', 'employment'), ('pQ', 'pQ'), ('prices', 'pQ'), ('supply', 'supply'),
            ('wages', 'wages'), ('policy', 'policy'), ('financial', 'financial'),
            ('fiscal', 'fiscal'), ('exports', 'exports'), ('imports', 'imports')]
# equivalence_battery.m's OWN leg -> owning block map (its `OWN` containers.Map), for DEFECT legs,
# which carry no ATTRIBUTED(...) tag. Restated from that file; the report prints it.
OWN = {'gdp_pct': 'identity', 'consumption_pct': 'consumption-remainder', 'business_investment_pct': 'ib_nm',
       'dwelling_investment_pct': 'housing', 'govt_consumption_pct': 'fiscal', 'exports_pct': 'exports',
       'imports_pct': 'imports', 'unemployment_rate_pp': 'employment', 'unemployment_gap_pp': 'employment',
       'cpi_inflation_qtr_pp': 'pQ', 'policy_rate_ann_pp': 'policy', 'policy_rate_qtr_pp': 'policy',
       'real_exchange_rate_pct': 'financial', 'govt_investment_pct': 'fiscal', 'cpi_inflation_yy_pp': 'pQ'}


def blk_of_file(stem):
    for pre, b in FILE2BLK:
        if stem.startswith(pre):
            return b
    return None


def main():
    inv = list(csv.DictReader(open(INV, encoding='utf-8')))
    # ---- the pin, parsed fresh (C1's second route) ----
    pin_rel = collections.Counter()
    ground = {}
    for line in open(PIN, encoding='utf-8'):
        if line.lstrip().startswith('#') or '|' not in line:
            continue
        p = [x.strip() for x in line.split('|')]
        if len(p) < 3 or not p[2]:
            continue
        rel = p[2]
        if rel == 'ABSENT':
            g = (p[3].split(':')[0].split()[0] if len(p) > 3 and p[3] else '?')
            ground[p[0]] = g
            pin_rel['ABSENT/' + g] += 1
        else:
            pin_rel[rel] += 1
    # ---- AUSPAC eq -> block file ----
    eq2blk = {}
    for f in sorted(glob.glob(os.path.join(ROOT, 'blocks', '*.mod'))):
        stem = os.path.basename(f)[:-4]
        b = blk_of_file(stem)
        for m in re.finditer(r"name='([A-Za-z0-9_]+)'", open(f, encoding='utf-8').read()):
            eq2blk.setdefault(m.group(1), b)
    # ⚠ TWO MORE SOURCES (verifier read, row T0: 19 rows came back '(unlocated)'). A pinned AUSPAC name is
    # not always a [name=] tag in blocks/*.mod -- AU_M, AU_W, AU_PQ_NM are LHS variables under other tags,
    # and the pe_* / AU_YER equations live in the block pipelines' simulation/**/model.inc. So: (2) every
    # identifier on the LHS of a block equation; (3) the pipelines' own include files.
    for f in sorted(glob.glob(os.path.join(ROOT, 'blocks', '*.mod'))):
        b = blk_of_file(os.path.basename(f)[:-4])
        for m in re.finditer(r"\[name='[^']*'[^\]]*\][^\n]*\n\s*([^=;\n]+)=", open(f, encoding='utf-8').read()):
            for nm in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', m.group(1)):
                if nm not in ('diff', 'log', 'exp'):
                    eq2blk.setdefault(nm, b)
    for f in sorted(glob.glob(os.path.join(ROOT, 'simulation', '*', '*', 'model.inc'))
                    + glob.glob(os.path.join(ROOT, 'simulation', 'identities', 'model.inc'))):
        dname = os.path.basename(os.path.dirname(f))
        b = 'identity' if dname == 'identities' else blk_of_file(dname)
        for m in re.finditer(r"name='([A-Za-z0-9_]+)'", open(f, encoding='utf-8').read()):
            eq2blk.setdefault(m.group(1), b)
    # ---- legs per block ----
    legs = list(csv.DictReader(open(LEGS, encoding='utf-8')))
    unp, dfc = collections.defaultdict(list), collections.defaultdict(list)
    for r in legs:
        tag = '%s/%s' % (r['shock'], r['leg'])
        m = re.search(r'ATTRIBUTED\(unported:([^)]+)\)', r['verdict'] + ' ' + r['why'])
        if m:
            unp[m.group(1)].append(tag)
        elif r['verdict'].startswith('DEFECT'):
            dfc[OWN.get(r['leg'], '?')].append(tag)
    # ---- the work set ----
    rel_of = {}
    for r in inv:
        rel = r['relation']
        if rel == 'ABSENT':
            rel = 'ABSENT/' + ground.get(r['eq_name'], '?')
        rel_of[r['eq_name']] = rel
    W = [r for r in inv if rel_of[r['eq_name']] in ('PARTIAL', 'SUBST', 'ABSENT/DEFERRED')]
    wl = {r['lhs']: r for r in W}
    lhs_rel = {r['lhs']: rel_of[r['eq_name']] for r in inv}
    reads = {r['lhs']: set(r['reads'].split()) for r in inv}
    readers = collections.defaultdict(set)
    for r in inv:
        for v in reads[r['lhs']]:
            if v != r['lhs']:                  # a self-read is a lag, not a reader
                readers[v].add(r['lhs'])

    def blk(r):
        if rel_of[r['eq_name']].startswith('ABSENT'):
            return '-'
        names = re.findall(r'[A-Za-z0-9_]+', r['auspac_eq'])
        bs = sorted({eq2blk[n] for n in names if n in eq2blk and eq2blk[n]})
        return '+'.join(bs) if bs else '(unlocated)'

    def open_inputs(r):
        # a lagged SELF-read (dln_m reads dln_m(-1)) is not an upstream, and was once listed as one
        return sorted(v for v in reads[r['lhs']] if v != r['lhs'] and v in lhs_rel and lhs_rel[v] not in AVAIL)

    def closure(v):
        seen, st = set(), [v]
        while st:
            for w in readers[st.pop()]:
                if w not in seen:
                    seen.add(w); st.append(w)
        return seen

    L = []
    out = []
    P = out.append
    P('PORT-ORDER MAP -- completion workflow T0.2 (research/model_build/dd_twin_port/lean/ROW_T0.md). GENERATED; never hand-edited.')
    P('inputs: coverage_inventory.csv (%d rows) · coverage_map_pin.txt · equivalence_legs.csv (%d legs) · blocks/*.mod tags'
      % (len(inv), len(legs)))
    P('')
    # C1
    cnt = collections.Counter(rel_of[r['eq_name']] for r in W)
    c1 = all(cnt[k] == pin_rel[k] for k in ('PARTIAL', 'SUBST', 'ABSENT/DEFERRED'))
    P('C1 work-set counts vs a fresh parse of the pin: PARTIAL %d/%d · SUBST %d/%d · ABSENT/DEFERRED %d/%d : %s'
      % (cnt['PARTIAL'], pin_rel['PARTIAL'], cnt['SUBST'], pin_rel['SUBST'],
         cnt['ABSENT/DEFERRED'], pin_rel['ABSENT/DEFERRED'], 'PASS' if c1 else 'FAIL'))
    P('   excluded, not built (T5.3): %s' % ', '.join('%s %d' % (k, v) for k, v in sorted(pin_rel.items())
                                                     if k.startswith('ABSENT/') and k != 'ABSENT/DEFERRED'))
    # C2
    dis = []
    for r in W:
        b = r['blocker']
        for m in re.finditer(r'UPSTREAM(?:-[A-Z]+)*:([A-Za-z0-9_, ]+)', b):
            for v in re.split(r'[ ,]+', m.group(1).strip()):
                if v and v not in open_inputs(r):
                    dis.append('%s: inventory blocker names %s, recomputed open inputs %s' % (r['eq_name'], v, open_inputs(r)))
    nb = sum(1 for r in W if 'UPSTREAM' in r['blocker'])
    P('C2 recomputed open inputs cover the inventory\'s own UPSTREAM blocker on %d of %d rows that name one : %s'
      % (nb - len({d.split(':')[0] for d in dis}), nb, 'PASS' if not dis else 'FAIL'))
    for d in dis[:20]:
        P('   ✗ ' + d)
    ex = wl.get('ln_Q_ag')
    if ex:
        P('   §D example: ln_Q_ag (%s) open inputs %s ; inventory blocker "%s"' % (rel_of[ex['eq_name']], open_inputs(ex), ex['blocker']))
    # C3
    wblk = collections.Counter(blk(r) for r in W)
    orph = [b for b in sorted(unp) if not any(b in k.split('+') for k in wblk)]
    P('C3 blocks licensing UNPORTED legs with no work-set row (a FINDING, not a script failure): %s'
      % (', '.join('%s (%d legs)' % (b, len(unp[b])) for b in orph) if orph else 'none'))
    P('')
    P('LEGS NOT INSIDE, BY BLOCK (UNPORTED = ATTRIBUTED(unported:<block>) ; DEFECT = owned through equivalence_battery.m\'s OWN map)')
    for b in sorted(set(unp) | set(dfc)):
        P('  %-22s UNPORTED %3d   DEFECT %3d   work-set rows %3d' % (b, len(unp[b]), len(dfc[b]), sum(v for k, v in wblk.items() if b in k.split('+'))))
    P('')
    # ---- topological order (Tarjan over work-set edges u -> v when v reads u) ----
    idx, low, onst, st, comps, n = {}, {}, set(), [], [], [0]
    nodes = [r['lhs'] for r in W]
    succ = {u: [v for v in readers[u] if v in wl] for u in nodes}
    sys.setrecursionlimit(10000)

    def strong(u):
        idx[u] = low[u] = n[0]; n[0] += 1; st.append(u); onst.add(u)
        for v in succ[u]:
            if v not in idx:
                strong(v); low[u] = min(low[u], low[v])
            elif v in onst:
                low[u] = min(low[u], idx[v])
        if low[u] == idx[u]:
            c = []
            while True:
                w = st.pop(); onst.discard(w); c.append(w)
                if w == u:
                    break
            comps.append(c)
    for u in nodes:
        if u not in idx:
            strong(u)
    cid = {u: i for i, c in enumerate(comps) for u in c}
    indeg = collections.Counter()
    cedges = collections.defaultdict(set)
    for u in nodes:
        for v in succ[u]:
            if cid[u] != cid[v] and cid[v] not in cedges[cid[u]]:
                cedges[cid[u]].add(cid[v]); indeg[cid[v]] += 1

    def lev(r):
        b = blk(r)
        return sum(len(unp[x]) + len(dfc[x]) for x in b.split('+')) if b not in ('-', '(unlocated)') else 0
    score = {i: max(lev(wl[u]) for u in c) * 1000 + max(len(closure(u)) for u in c) for i, c in enumerate(comps)}
    ready = [i for i in range(len(comps)) if indeg[i] == 0]
    order = []
    while ready:
        ready.sort(key=lambda i: -score[i])
        i = ready.pop(0); order.append(i)
        for j in cedges[i]:
            indeg[j] -= 1
            if indeg[j] == 0:
                ready.append(j)
    cyc = [c for c in comps if len(c) > 1]
    P('TOPOLOGICAL ORDER over the %d work-set rows (%d SCCs, %d cyclic: %s)'
      % (len(W), len(comps), len(cyc), '; '.join('{' + ' '.join(sorted(c)) + '}' for c in cyc) or 'none'))
    P('  inputs NOT FAITHFULLY AVAILABLE to a live auspac equation = read rows whose relation is SUBST/PARTIAL/ABSENT,')
    P('  or MINT -- a MINT row is structurally DONE as a row (§D) but lives in the BELIEF namespace, not the simulated model')
    P('  rank  production eq            relation         auspac block            legs(U/D)  readers(direct/trans)  inputs NOT FAITHFULLY AVAILABLE')
    rank = 0
    for i in order:
        for u in sorted(comps[i]):
            r = wl[u]; rank += 1
            b = blk(r)
            u_n = sum(len(unp[x]) for x in b.split('+')) if b not in ('-', '(unlocated)') else 0
            d_n = sum(len(dfc[x]) for x in b.split('+')) if b not in ('-', '(unlocated)') else 0
            P('  %4d  %-24s %-16s %-21s %3d/%-3d    %3d/%-4d              %s'
              % (rank, r['eq_name'], rel_of[r['eq_name']], b[:21], u_n, d_n, len(readers[u]), len(closure(u)),
                 ' '.join(open_inputs(r)) or '-'))
    P('')
    ok = c1 and not dis
    P('PORT-ORDER MAP: %s -- C1 %s, C2 %s, C3 %d orphan block(s)'
      % ('PASS' if ok else 'FAIL', 'PASS' if c1 else 'FAIL', 'PASS' if not dis else 'FAIL', len(orph)))
    open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
    print('\n'.join(out[:14]))
    print('...')
    print(out[-1])
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
