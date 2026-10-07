#!/usr/bin/env python3
"""check_unit_bridges.py -- CHECK BR: ported SCALE coefficients carry the unit-class bridge their
LHS and RHS classes imply, asserted on the COMPILED values of both models.

WHY THIS EXISTS (2026-09-02, AUSPAC ECB-audit ladder row 0.4; SYNTHESIS §3 "third guard blind
spot"). AUSPAC's AU_S_GAP is PERCENT where production's s_gap is FRACTION, so every coefficient
on that equation's LHS takes x100 (financial.m:494 S_BRIDGE). `au_s_pi` was ported RAW (0.01 =
production's alpha_s_pi) and audited twice as "bit-equal" -- the right test for a persistence
and the WRONG test for a scale coefficient. Check K and Check N S1 compare VALUES across the two
models, so a missing bridge looks exactly like a faithful port; Check J looks for zero-loaded
states, and a uniform 1/100 is not zero. Nothing asserted the PRODUCT.

WHAT IT CHECKS (registry: auspac/aux/unit_bridges_pin.txt)
  S1  every EXPECTED row: auspac_value == prod_value * factor, to RELTOL, on the compiled values
      (auspac/aux/auspac_model_object.json and auspac/ported/model_object.json -- never a .mod literal)
  S2  every OPEN row is printed with its live ratio and FAILS the guard (ratchet at zero); a
      RULED row is printed with its citation and passes
  S3  BACKLOG: PORTED-tagged live coefficients (Check V's own classification, imported) that are
      NOT in the registry are counted; the count may only FALL from the pinned value
  --controls: two synthetic cases that must fire (a wrong factor; an OPEN row)

⚠ WHAT IT DOES NOT DO: it does not derive unit classes from the .mod -- the classes are
hand-adjudicated per row, which is the Check M doctrine (adjudicate once, ratchet forever). A
coefficient absent from the registry is counted, not judged. Judge by the final line.
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); AUSPAC = os.path.dirname(HERE); REPO = os.path.dirname(AUSPAC)
PIN  = os.path.join(HERE, 'unit_bridges_pin.txt')
TJ   = os.path.join(HERE, 'auspac_model_object.json'); PJ = os.path.join(REPO, 'auspac', 'ported', 'model_object.json')
RELTOL = 1e-9
sys.path.insert(0, HERE)

def params(path):
    d = json.load(open(path, encoding='utf-8'))
    P = d.get('param') or d.get('params') or []
    return {p['name']: float(p['value']) for p in P} if isinstance(P, list) else {k: float(v) for k, v in P.items()}

def read_pin(path=PIN):
    rows, backlog = [], None
    for line in open(path, encoding='utf-8'):
        t = line.strip()
        if not t or t.startswith('#'): continue
        p = [x.strip() for x in t.split('|')]
        if p[0] == 'BACKLOG': backlog = int(p[1]); continue
        assert len(p) >= 8, 'unit_bridges_pin.txt: bad row: ' + t
        rows.append(dict(auspac=p[0], prod=p[1], tl=p[2], pl=p[3], tr=p[4], pr=p[5], factor=float(p[6]),
                         verdict=p[7], note=p[8] if len(p) > 8 else ''))
    return rows, backlog

def run(rows, backlog_pin, tp, pp, ported_names):
    fails, out = [], []
    for r in rows:
        if r['auspac'] not in tp: fails.append(f"S1 {r['auspac']}: not a compiled auspac parameter"); continue
        if r['prod'] not in pp: fails.append(f"S1 {r['prod']}: not a compiled production parameter"); continue
        tv, pv = tp[r['auspac']], pp[r['prod']]
        exp = pv * r['factor']
        ratio = (tv / pv) if pv != 0 else float('nan')
        ok = abs(tv - exp) <= RELTOL * max(1.0, abs(exp))
        line = (f"  {r['auspac']:<12} = {tv:.10g}  vs {r['prod']:<12} = {pv:.10g} x {r['factor']:g} "
                f"[{r['tl']}<-{r['tr']} vs {r['pl']}<-{r['pr']}]  live ratio {ratio:.6g}  : {r['verdict']}")
        if r['verdict'] == 'EXPECTED':
            out.append(line + (' ok' if ok else ' MISMATCH'))
            if not ok: fails.append(f"S1 {r['auspac']}: expected {exp:.10g} (= {pv:.10g} x {r['factor']:g}), live {tv:.10g}")
        elif r['verdict'] == 'OPEN':
            out.append(line + (' -- the bridge is MISSING' if not ok else ' -- now satisfied: re-adjudicate the row'))
            fails.append(f"S2 OPEN bridge defect {r['auspac']} (live ratio {ratio:.6g}, expected {r['factor']:g}): {r['note'][:120]}")
        elif r['verdict'] == 'RULED':
            out.append(line + ' (ruled: ' + r['note'][:80] + ')')
        else:
            fails.append(f"S2 {r['auspac']}: unknown verdict {r['verdict']}")
    inreg = {r['auspac'] for r in rows}
    backlog = sorted(n for n in ported_names if n not in inreg)
    out.append(f"  S3 BACKLOG: {len(backlog)} PORTED-tagged live coefficients not in the registry (pin {backlog_pin})")
    if backlog_pin is None: fails.append('S3 BACKLOG not pinned')
    elif len(backlog) > backlog_pin: fails.append(f"S3 BACKLOG ROSE {backlog_pin} -> {len(backlog)}: a newly ported coefficient must be adjudicated here")
    return fails, out, backlog

def ported_live():
    """PORTED-tagged live names via Check V's own classifier (never a second parser)."""
    try:
        import check_provenance as V
        live = V.live_set(); tags = V.classify_reports(sorted(__import__('glob').glob(os.path.join(V.REPORTS, '*_block_report.txt'))))
        return {n for n in live if any(c == 'PORTED' for c, *_ in tags.get(n, []))}
    except Exception as e:  # visible, never silent
        print(f"  ⚠ could not classify PORTED names via check_provenance: {e}"); return set()

def controls():
    tp = {'x': 3.0, 'y': 0.01}; pp = {'px': 0.0003, 'py': 0.01}
    rows = [dict(auspac='x', prod='px', tl='pct', pl='frac', tr='frac', pr='pct', factor=100, verdict='EXPECTED', note='')]
    f, _, _ = run(rows, 0, tp, pp, set()); c1 = any(x.startswith('S1 x') for x in f)
    print(f"  C1 wrong factor (100 where the live ratio is 10000) -> FAIL : {c1}")
    rows = [dict(auspac='y', prod='py', tl='pct', pl='frac', tr='pct', pr='pct', factor=100, verdict='OPEN', note='synthetic')]
    f, _, _ = run(rows, 0, tp, pp, set()); c2 = any(x.startswith('S2 OPEN') for x in f)
    print(f"  C2 an OPEN row -> FAIL : {c2}")
    return c1 and c2

def main():
    print('AUSPAC CHECK BR -- unit-class bridges on ported scale coefficients (ladder row 0.4)')
    if '--controls' in sys.argv:
        ok = controls(); print('CONTROLS: ' + ('ALL FIRE' if ok else 'A CONTROL DID NOT FIRE -- the guard is not shipped'))
        if not ok: sys.exit(2)
    rows, bpin = read_pin(); tp, pp = params(TJ), params(PJ)
    fails, out, backlog = run(rows, bpin, tp, pp, ported_live())
    for l in out: print(l)
    if backlog: print('     first of the backlog: ' + ', '.join(backlog[:12]) + (' ...' if len(backlog) > 12 else ''))
    for f in fails: print('  ✗ ' + f)
    print('CHECK BR: ' + ('PASS' if not fails else f'FAIL ({len(fails)} finding(s))'))
    sys.exit(0 if not fails else 1)

if __name__ == '__main__': main()
