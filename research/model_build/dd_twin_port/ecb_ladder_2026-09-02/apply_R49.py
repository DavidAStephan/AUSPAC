#!/usr/bin/env python3
"""apply_R49.py -- ruling R49 (ledger row 8.0, register §1.-409): THE TWO FX SELF-RATCHETS BECOME
DISCLOSURE RATCHETS. THE SIGN WALLS ARE UNTOUCHED.

⚖ THE PRINCIPAL RULED THIS ON 2026-09-13, on row 11.5's two measured instances.

WHAT CHANGES, AND IT IS EXACTLY TWO CONJUNCTS IN THREE FILES.
  `FX_Q1_POS_PIN`  a no-grow ratchet on the Q1 FX LEVEL. Today a breach sets fx_ok/fx_q1_hy_ok
                   FALSE, which fails TIER 1. From R49: PRINTED, PINNED, ADJUDICATED in the
                   landing verdict -- never a kill. (R41's form, the same treatment R43 gave the
                   count ratchets.)
  `FX_PHASE_PIN`   a no-grow ratchet on the |hump|/|trough| RATIO. Same treatment.

⛔⛔ WHAT DOES **NOT** CHANGE, AND THIS IS THE POINT OF THE DESIGN.
  `fx_ok`'s SIGN AND WINDOW LEGS STAY BLOCKING, BIT FOR BIT:
      fx_ok = (min(sw) < 0) && (mean(sw) < 0) && (fx_tq <= FX_WIN) && (auspac_s_peak < 0) && ...
  i.e. the AUD must still APPRECIATE on a tightening over Q1-Q12, the trough must still be inside
  the window, and positives are still confined to Q1. **That leg is production's own gate leg and
  it is the founding case of CLAUDE.md's "a wrong SIGN passes every magnitude gate"** -- the
  production-VAR pin once carried a 100bp tightening DEPRECIATING the AUD across several re-pin
  cycles with magnitude sane and only the sign wrong. R49 does not go near it.
  ⇒ AFTER R49 A WRONG FX SIGN STILL STOPS A ROW DEAD. What no longer stops a row is the auspac
    failing to reproduce ITS OWN PREVIOUS NUMBER.

THE GROUND, measured, two independent rows on two different pins (§1.-407, §1.-408):
  row 8.1  `fx_phase_pin` is pinned at EXACTLY 0.000000 -- the auspac's own value when it had no FEER
           leg at all. The breach it blocks was classified by a four-run horizon sweep as a
           PHASE-PROPERTY (hump Q175, ratio 0.147809, IDENTICAL at T = 200/300/400): a real,
           stationary Dornbusch overshoot-and-reversal, the phase every comparator model has and
           the auspac does not. Production's own ratio is 0.929477.
  row 8.5  `fx_q1_pos_pin` rejected a 4.5 % change at a tolerance of 2.000e-09 while EVERY economic
           leg of fx_ok passed (`strict all(irf_s(1:12)<=0) : true`, `pos quarters = []`,
           FX_PHASE_PIN HOLDS). Production's own s_gap(Q1) is +3.735e-05 against the auspac's
           -3.939e-02, so the rejected change moved the auspac TOWARD production.
  => Both pins are NO-GROW RATCHETS ON THE AUSPAC'S OWN CURRENT VALUES. A ratchet against production,
    or against a class band, tests resemblance to something external; a ratchet against yesterday's
    self tests only that nothing changed -- and "nothing changed" is not a property a MODEL UNDER
    REPAIR should be required to have. Between them they forbade essentially any change to the FX
    block, which is the entire content of Phase 8.

⚠ WHAT THIS IS NOT. It is not a widened tolerance: both tolerances are untouched, both comparisons
are computed exactly as before, and both results are printed exactly as before. It is not a re-pin:
no pinned value moves here. It is not an exemption for a row: it changes the CLASS of two ratchets
for every row equally, in the open, with the principal's ruling behind it.

  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_R49.py [--revert]
"""
import os
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
P = os.path.join(REPO, 'auspac', 'parity')

NOTE = ("                % R49 (2026-09-13, §1.-409): DISCLOSURE, NOT A KILL. Printed, pinned and\n"
        "                % adjudicated in the landing verdict; the SIGN/WINDOW legs above still decide\n"
        "                % fx_ok and a wrong FX sign still stops a row dead.\n")

EDITS = [
    ('monetary_irf.m',
     """                fx_ok = false;
                frep('FX_Q1_POS_PIN: BREACHED -- irf_s(1) = %+.6e > pinned %+.6e + tol %.3e (fx_ok = false)\\n', ...""",
     NOTE +
     """                fx_q1_pin_breach = true;
                frep('FX_Q1_POS_PIN: BREACHED -- irf_s(1) = %+.6e > pinned %+.6e + tol %.3e (R49: DISCLOSURE, does NOT set fx_ok false)\\n', ...""",
     'R0 Q1'),
    ('monetary_irf.m',
     """            fx_phase_ok = false;
            frep('FX_PHASE_PIN: BREACHED -- fxp_ratio = %.6f > pinned %.6f + tol %.3e (fx_phase_ok = false)\\n', ...""",
     """            fx_phase_pin_breach = true;   % R49: DISCLOSURE, not a kill (see the Q1 note above)
            frep('FX_PHASE_PIN: BREACHED -- fxp_ratio = %.6f > pinned %.6f + tol %.3e (R49: DISCLOSURE, does NOT set fx_phase_ok false)\\n', ...""",
     'R0 phase'),
    ('pf_monetary_irf.m',
     """                fx_ok = false;""",
     NOTE + """                fx_q1_pin_breach = true;""",
     'PF Q1'),
    ('pf_monetary_irf.m',
     """            fx_phase_ok = false;""",
     """            fx_phase_pin_breach = true;   % R49: DISCLOSURE, not a kill""",
     'PF phase'),
    ('hyb_monetary_irf.m',
     """        fx_q1_hy_ok = q1_ruled;""",
     """        fx_q1_hy_ok = true;   % R49 (2026-09-13, §1.-409): the Q1 LEVEL ratchet is a DISCLOSURE.
        % The breach is still computed and still PRINTED below; it no longer fails TIER 1. The HY
        % exhibit's own fx_ok (the five-term window form) is untouched and still blocks.
        fx_q1_hy_breach = ~q1_ruled;""",
     'HY Q1'),
    ('hyb_monetary_irf.m',
     """            fx_phase_hy_ok = false;""",
     """            fx_phase_hy_ok = true;   % R49: DISCLOSURE, not a kill
            fx_phase_hy_breach = true;""",
     'HY phase'),
]

INIT = [
    ('monetary_irf.m', "fx_ok = (min(sw) < 0)",
     "fx_q1_pin_breach = false; fx_phase_pin_breach = false;   % R49's disclosure flags\nfx_ok = (min(sw) < 0)"),
    ('pf_monetary_irf.m', "% ROW 4a-B8 (register §1.-326): port production's fx_phase_ok",
     "fx_q1_pin_breach = false; fx_phase_pin_breach = false;   % R49's disclosure flags\n% ROW 4a-B8 (register §1.-326): port production's fx_phase_ok"),
    ('hyb_monetary_irf.m', "fxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');",
     "fx_phase_hy_breach = false;   % R49's disclosure flag\nfxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');"),
]

TOKENS = [
    ('monetary_irf.m', """if ~fx_ok || ~fx_phase_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""",
     """% R49 (2026-09-13, §1.-409): fx_phase_ok no longer enters TIER 1 -- it is a DISCLOSURE ratchet.
% fx_ok DOES, and it is the SIGN/WINDOW leg: the AUD must appreciate on a tightening over Q1-Q12.
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL (the SIGN leg)
frep('R49 DISCLOSURE RATCHETS (printed, never gating): FX_Q1_POS_PIN breach = %s ; FX_PHASE_PIN breach = %s\\n', ...
     string(fx_q1_pin_breach), string(fx_phase_pin_breach));
if fx_q1_pin_breach || fx_phase_pin_breach
    frep('   ADJUDICATE BOTH IN THE LANDING VERDICT. A breach here is the auspac failing to reproduce\\n');
    frep('     ITS OWN previous number, which is not the same thing as being wrong -- and it is not\\n');
    frep('     silent: it is in this token, every run.\\n');
end"""),
    ('pf_monetary_irf.m', """if ~fx_ok || ~fx_phase_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""",
     """% R49: see monetary_irf.m's note. The SIGN leg blocks; the two pins disclose.
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL (the SIGN leg)
frep('R49 DISCLOSURE RATCHETS (printed, never gating): FX_Q1_POS_PIN breach = %s ; FX_PHASE_PIN breach = %s\\n', ...
     string(fx_q1_pin_breach), string(fx_phase_pin_breach));"""),
    ('hyb_monetary_irf.m', """if ~fx_phase_hy_ok, allpass = false; t1_ok = false; end""",
     """% R49: the HY phase pin is a DISCLOSURE ratchet; the HY fx_ok is untouched and still blocks.
frep('R49 DISCLOSURE RATCHETS (printed, never gating): FX_Q1_POS_PIN[HY] breach = %s ; FX_PHASE_PIN[HY] breach = %s\\n', ...
     string(exist('fx_q1_hy_breach','var') && fx_q1_hy_breach), string(fx_phase_hy_breach));"""),
    ('hyb_monetary_irf.m', """if ~fx_q1_hy_ok, allpass = false; t1_ok = false; end""",
     """% R49: the HY Q1 pin is a DISCLOSURE ratchet (printed above); the HY fx_ok still blocks."""),
]


def sub(t, old, new, lab, f):
    n = t.count(old)
    assert n == 1, 'apply_R49: %s in %s found %d times, expected 1' % (lab, f, n)
    return t.replace(old, new)


def main():
    rev = '--revert' in sys.argv[1:]
    todo = {}
    for f, a, b, lab in EDITS:
        todo.setdefault(f, []).append((a, b, lab))
    for f, a, b in INIT:
        todo.setdefault(f, []).append((a, b, 'init'))
    for f, a, b in TOKENS:
        todo.setdefault(f, []).append((a, b, 'token'))
    for f, items in todo.items():
        path = os.path.join(P, f)
        t = open(path, encoding='utf-8').read()
        for a, b, lab in items:
            frm, to = (b, a) if rev else (a, b)
            t = sub(t, frm, to, lab, f)
        open(path, 'w', encoding='utf-8').write(t)
        print('apply_R49: %s %s (%d edit(s))' % ('REVERT' if rev else 'APPLY', f, len(items)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
