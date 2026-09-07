#!/usr/bin/env python3
"""fx_q1_object.py -- ROW 3.1b: WHAT IS FX_Q1_POS_PIN PINNED ON? -- AND WHY THE CROSS-MODEL
COMPARISON THIS SCRIPT FIRST MADE IS NOT AVAILABLE.

⛔⛔ READ THIS FIRST. The first version of this script compared production's s_gap(Q1) with the
twin's irf_s(1) and reported the twin's ported Q1 as "1106x closer to production's own". BOTH
HALVES OF THAT WERE BROKEN, and the verifier caught both:

  (1) UNIT CLASS. financial.mod:284-286 says it in terms -- "production's `s_gap` is FRACTION (a
      log deviation) and the twin's AU_S_GAP is PERCENT (100*log) ... Two-class doctrine, no
      implicit rescales." The script subtracted them RAW. In one class the ratio is ~12x, not
      1106x -- the headline was off by ~92x. This is the exact 100x seam CLAUDE.md names as this
      repo's repeated failure mode, made in a script whose whole purpose was to size a number.
  (2) OBJECT. monetary_irf_report.txt:115-117, four lines below the number quoted: "OBJECT
      MISMATCH, disclosed: the twin's is a NOMINAL TWI gap, production's a REAL exchange rate
      gap. The sign and phase legs are unaffected by that; the MAGNITUDE leg is NOT STRICTLY
      COMPARABLE and is reported rather than leaned on." The comparison is a magnitude leg.

⇒ THE CROSS-MODEL DISTANCE IS NOT A MEASUREMENT AND IS NOT COMPUTED HERE ANY MORE. Both numbers
are printed, in ONE unit class, with the mismatch stated -- as a DISCLOSURE, never a ranking.

WHAT SURVIVES, because it is TWIN-INTERNAL and needs no cross-model comparison: the twin's entire
Q1 FX response is ONE term, -au_s_uip*AU_I10Y_GAP(1) = -0.3400358480 * 0.121351 = -4.126369e-02
against a measured s_gap(1) of -0.041246 (M1 run 6 PART (c)) -- and that term is the disclosed
"ESTIMATED (not ported)" approximation (financial.mod:289) which rows 3.1/3.2 replace. So the pin
IS set on an un-ported term. What CANNOT be said from these artefacts is whether removing it moves
the twin toward or away from production.

⚠ PROVENANCE, CORRECTED. The row first said production's Q1 was "quoted from the live report
instead" of the M1: FAIL probe. FALSE: monetary_irf.m:373-376 REGEXES the number out of
m1_prestage_report_RUN6.txt itself, so the live report is a CONDUIT, not an independent source.
The FAIL is confined to that probe's RUN2 control and PART (d) recompute -- neither is PART (a)'s
production solve -- and that, not a second source, is the ground for using the number at all.

USAGE: python3 dd_twin/aux/fx_q1_object.py   EXIT: 0 (a disclosure; it asserts no ranking).
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
REPO = os.path.dirname(ROOT)
MIRF = os.path.join(ROOT, 'parity', 'monetary_irf_report.txt')
PIN = os.path.join(HERE, 'fx_q1_pos_pin.txt')

R31_Q1 = 2.361594e-08        # row 3.1's measured Q1 (L54A)


def live_report_prod_q1():
    """READ production's Q1 out of the LIVE battery report, not out of the probe that first
    measured it -- that probe's own token is `M1: FAIL` (on its RUN2 control and on PART (d)'s
    recompute, neither of which is PART (a)'s production solve), and a number quoted only from a
    failing report is a number with a provenance problem. It is carried here by monetary_irf.m,
    whose battery is PILOT ALL PASS."""
    m = re.search(r'production s_gap\(Q1\) REGIME=0 = ([-+0-9.e]+)', open(MIRF, encoding='utf-8').read())
    assert m, 'fx_q1_object: the live monetary_irf report does not carry production s_gap(Q1)'
    return float(m.group(1))


def pinned_q1():
    for line in open(PIN, encoding='utf-8'):
        t = line.strip()
        if t.startswith('R0') or (t and not t.startswith('#') and '|' in t and ' R0 ' in ' %s ' % t.split('|')[0]):
            p = [x.strip() for x in t.split('|')]
            for f in p:
                m = re.fullmatch(r'[-+]?\d\.\d+e[-+]\d+', f)
                if m:
                    return float(f)
    return None


def main():
    prod = live_report_prod_q1()
    pin = pinned_q1()
    out = []
    p = out.append
    # ⛔ ONE UNIT CLASS, AND THE BRIDGE IS VISIBLE (financial.mod:284-286): production's s_gap is
    # FRACTION, the twin's AU_S_GAP is PERCENT = 100*log. x100 on the production side, printed.
    prod_pct = prod * 100.0
    for line in [
        "FX_Q1 OBJECT -- ROW 3.1b: what is FX_Q1_POS_PIN a number OF?",
        "",
        "  TWIN-INTERNAL (this is what the row can say):",
        "    the twin's pinned Q1 (fx_q1_pos_pin.txt, R0)      : %s"
        % (('%+.6e %%' % pin) if pin is not None else '(not parsed -- see the pin file)'),
        "    DECOMPOSED (M1 run 6 PART (c)): -au_s_uip*AU_I10Y_GAP(1)",
        "      = -0.3400358480 * 0.121351 = -4.126369e-02 against a measured s_gap(1) of -0.041246",
        "      => the twin's ENTIRE Q1 FX response is that ONE term, and financial.mod:289 calls it",
        "         'ESTIMATED (not ported)'. The pin IS set on an un-ported approximation.",
        "",
        "  CROSS-MODEL (a DISCLOSURE, never a ranking -- see the header):",
        "    production s_gap(Q1) REGIME=0, FRACTION as measured : %+.6e" % prod,
        "    the same in the twin's PERCENT class (x100)         : %+.6e %%" % prod_pct,
        "    row 3.1's ported Q1 (L54A), PERCENT                 : %+.6e %%" % R31_Q1,
        "    ⛔ NO DISTANCE IS COMPUTED. monetary_irf_report.txt:115-117 discloses an OBJECT",
        "       MISMATCH -- the twin's is a NOMINAL TWI gap, production's a REAL exchange rate",
        "       gap -- and says the MAGNITUDE leg 'is not strictly comparable and is reported",
        "       rather than leaned on'. A distance between them would be leaning on it.",
        "",
        "  => WHAT THE ROW MAY SAY: the pin is set on a term the twin's own source calls",
        "     un-ported, and rows 3.1/3.2 replace that term. WHAT IT MAY NOT SAY: whether the",
        "     ported value is nearer production's, because the two are neither the same unit",
        "     class as first compared nor the same object.",
        "FX_Q1 OBJECT: DISCLOSED (no ranking asserted)",
    ]:
        p(line)
    txt = '\n'.join(out) + '\n'
    open(os.path.join(HERE, 'fx_q1_object_report.txt'), 'w', encoding='utf-8').write(txt)
    print(txt)
    return 0


if __name__ == '__main__':
    sys.exit(main())
