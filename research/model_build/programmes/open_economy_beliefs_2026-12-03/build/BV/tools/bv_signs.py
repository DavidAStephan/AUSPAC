#!/usr/bin/env python3
"""bv_signs.py -- row BV readers (BV_SPEC sections 5, 6, 7, 9). No MATLAB.
  python3 bv_signs.py signs <class_table_report.txt>
      adoption-rule item 5 / K-HY on +100 bp (eps_i), in R0, MCE (the 'PF' column) and HY: the real exchange rate appreciates (falls), unemployment
      rises, GDP, consumption and CPI inflation fall. Reads each leg's three extrema. Token 'SIGN LEGS: PASS' or 'SIGN LEGS: FAIL (...)'.
  python3 bv_signs.py i10y <class table of the variant> <BV_literals json> <record class_table_report.txt>
      run R5 (the planted model): the variant's R0 eps_i i10y_ann_pp extremum (run_dev.sh phase 1 writes it to the workspace's
      auspac/probes/class_table_r0_screen.txt as pipe-delimited 'R0SCREEN | eps_i | i10y_ann_pp | val | q | ...' rows, read by screen_leg;
      a full class-table report is read by its '-- eps_i (' block; dev_panel's R0 legs carry no ten-year) must sit at Q1 and equal 0.03 + 0.97*h_i of the JSON
      (+-0.002), and lie below the record's R0 value. Token 'PLANT I10Y: PASS' or 'PLANT I10Y: FAIL (...)'.
  python3 bv_signs.py predict <BV_literals json>
      the identity-level predictions of BV_SPEC section 5 for a set (R6 / R7 reads): the R0 ten-year at Q1, the AU_PV_FRB rate loading ratio."""
import json, re, sys

LEGS = [('gdp_pct', -1), ('consumption_pct', -1), ('unemployment_rate_pp', +1), ('cpi_inflation_yy_pp', -1), ('real_exchange_rate_pct', -1)]


def block(path, arm):
    t = open(path, encoding='utf-8').read()
    m = re.search(r'(?m)^-- %s \(.*?(?=^-- |\Z)' % re.escape(arm), t, re.S)
    assert m, 'bv_signs: no %s block in %s' % (arm, path)
    return m.group(0)


def leg(b, name, n=3, quarters=False):
    m = re.search(r'(?m)^  %s\s+.*$' % re.escape(name), b)
    assert m, 'bv_signs: no %s line' % name
    x = re.findall(r'([+-]\d+\.\d+) @Q(\d+)', m.group(0))
    assert len(x) >= n, 'bv_signs: %s carries %d regime values, expected at least %d' % (name, len(x), n)
    return [(float(v), int(q)) for v, q in x] if quarters else [float(v) for v, _ in x][:max(n, 1)]


def signs(path):
    b = block(path, 'eps_i')
    bad = []
    print('  eps_i leg                  R0         MCE        HY     required')
    for n, s in LEGS:
        v = leg(b, n)
        ok = [x * s > 0 for x in v]
        print('  %-24s %+9.4f  %+9.4f  %+9.4f   %s  %s' % (n, v[0], v[1], v[2], 'rise' if s > 0 else 'fall', 'ok' if all(ok) else 'FAIL'))
        bad += ['%s %s' % (n, r) for r, o in zip(['R0', 'MCE', 'HY'], ok) if not o]
    print('SIGN LEGS: %s' % ('PASS' if not bad else 'FAIL (%s)' % ', '.join(bad)))


def screen_leg(path, arm, name):
    """(value, quarter) of one cell of an R0 SCREEN dump (class_table_probe.m:276-284, CT_REGIMES=R0, what run_dev.sh phase 1 writes):
    'R0SCREEN | <cert><arm> | <leg> | <val> | <q> | <lead> | <leadq>' rows, no block headers. q is the probe's own argmax for a CT_ONLY leg
    such as i10y_ann_pp (no certificate column). A dump without its DONE token is a crashed run, not a measurement."""
    t = open(path, encoding='utf-8').read()
    assert 'CLASS TABLE R0 SCREEN: DONE' in t, 'bv_signs: %s has no "CLASS TABLE R0 SCREEN: DONE" token (a crashed or stale screen)' % path
    hit = []
    for ln in t.splitlines():
        if ln.startswith('R0SCREEN |'):
            p = [x.strip() for x in ln.split('|')]
            if len(p) >= 5 and p[1] == arm and p[2] == name:
                hit.append((float(p[3]), int(p[4])))
    assert len(hit) == 1, 'bv_signs: %d R0SCREEN rows for %s / %s in %s (expected 1)' % (len(hit), arm, name, path)
    return hit[0]


def i10y(vtab, jpath, ctab):
    J = json.load(open(jpath))
    h = J['pv_i']['AU_I_GAP']
    pred = 0.03 + 0.97 * h
    rec = leg(block(ctab, 'eps_i'), 'i10y_ann_pp')[0]
    # the variant: run_dev.sh phase 1's R0 SCREEN dump (pipe rows); a full class-table report is still read by its blocks
    if 'R0SCREEN |' in open(vtab, encoding='utf-8').read():
        q1, q = screen_leg(vtab, 'eps_i', 'i10y_ann_pp')
    else:
        q1, q = leg(block(vtab, 'eps_i'), 'i10y_ann_pp', 1, True)[0]
    ok = q == 1 and abs(q1 - pred) <= 0.002 and q1 < rec
    print('  R0 eps_i ten-year: measured %+.4f @Q%d, predicted at Q1 0.03 + 0.97*%.6f = %+.4f (band +-0.002), record %+.4f' % (q1, q, h, pred, rec))
    why = 'the extremum is not at Q1' if q != 1 else ('off the closed form' if abs(q1 - pred) > 0.002 else 'did not fall from the record')
    print('PLANT I10Y: %s' % ('PASS' if ok else 'FAIL (%s)' % why))


def predict(jpath):
    J = json.load(open(jpath))
    h = J['pv_i']['AU_I_GAP']
    f = J['pv_frb']['AU_I_GAP']
    print('  set %s: R0 eps_i ten-year at Q1 predicted 0.03 + 0.97*%.6f = %+.4f pp (record 0.2296; band +-0.002)' % (J.get('set'), h, 0.03 + 0.97 * h))
    print('  set %s: AU_PV_FRB loading on AU_I_GAP %.6f / record 6.240297 = %.4f -> the R0 eps_i real-exchange-rate peak (record -0.8699) predicted %+.4f (+-15 %% of the ratio)'
          % (J.get('set'), f, f / 6.240296825252, -0.8699 * f / 6.240296825252))
    print('  set %s: K-RKBB w %.6f -> %s, the set ships the user-cost literal %s (0.0442 kept on PASS; REDERIVE = the provisional decision of 2026-12-03); '
          'SPECTRAL WALL %s (radius %s)' % (J.get('set'), h, J.get('krkbb'), J.get('rkbb_ship'), J.get('spectral_wall'), J.get('spectral_radius')))


if __name__ == '__main__':
    c = sys.argv[1]
    if c == 'signs':
        signs(sys.argv[2])
    elif c == 'i10y':
        i10y(sys.argv[2], sys.argv[3], sys.argv[4])
    elif c == 'predict':
        predict(sys.argv[2])
    else:
        sys.exit('bv_signs: signs | i10y | predict')
