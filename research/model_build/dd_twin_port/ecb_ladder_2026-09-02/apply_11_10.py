#!/usr/bin/env python3
"""apply_11_10.py -- ledger row 11.10: C-H1's negative control asserts a property of YESTERDAY'S
PATH, not a property of the instrument, so a model that moves the FX hump into the printed window
makes it fail (2026-09-13, register §1.-415).

⚠ SEQUENCING. Row 8.4 was REVERTED FIRST, on clause 4, and verified bit-identical to HEAD, BEFORE
this script was applied (§1.-374: widening a guard to make a stage pass is forbidden even when the
guard is wrong). Same order as row 11.7, and for the same reason.

THE DEFECT. C-H1 guards one thing: that `fxp_ratio` was computed over the WHOLE printed series and
not over the eight-leg loop's `W = 1:60` sub-path. Its two clauses are

    ch1a = |ratio_indep - fxp_ratio| < 1e-12          <- THE TEST (independent whole-series recompute)
    ch1b = |ratio_W    - fxp_ratio| > 1e-12          <- "SEEN TO FAIL: must be a DIFFERENT number"

`ch1b` exists to show `ch1a` is not vacuous: if the script had wrongly used `W`, `fxp_ratio` would
equal `ratio_W`. ⛔ **But that inference holds only when the two windows actually give different
answers.** When the hump and the trough both lie inside `W`, the whole-series ratio and the sub-path
ratio are equal *for a correct script too* -- so the control cannot tell "correct script, hump inside
the window" from "buggy script using the wrong window", and it reports the correct case as a FAILURE.

MEASURED (battery L71A, row 8.4): the port moves the HY hump to **Q36**, inside `W = 1:60`, so
`ratio_W == fxp_ratio == 0.038652049799` to 0.000e+00 and `ch1b` reads false while `ch1a` reads
true. The exhibit went VOID on a control whose own real test passed. ⚠ And the direction is the
point: the control read as a failure the fact that the FX reversal moved out of the deep tail into
the near term -- the same movement that flips the exhibit's Q200 verdict to PHASE-PROPERTY.
⭐ THIRD INSTANCE OF ONE PATTERN TODAY: row 7.4's frozen model hash, row 11.7's parity-to-HEAD
conjunct, and now this -- a control whose pass condition encodes an incidental property of the
model it was written against.

THE FIX, in this file's own idiom (C-H3 and C-H4 both BUILD the failing case they need):
  - `ch1a` is unchanged -- it is the test.
  - the discriminating power moves onto a SYNTHETIC path the control constructs, whose whole-series
    and `W` ratios differ BY CONSTRUCTION (a large hump placed beyond `W`, a smaller one inside).
    The whole-series expression must return the full-path value and NOT the sub-path value. That
    fires on EVERY run, whatever the live path is doing.
  - the live-path window comparison is still computed and PRINTED, now labelled DISCRIMINATING or
    VACUOUS rather than pass/fail -- so the reader sees whether the live path happens to distinguish
    the two windows, which is real information and was the only thing `ch1b` ever carried.

CONTROL (MATLAB-free, after the edit): `ch1` must combine ch1a with the synthetic clauses and must
NOT contain the live-path `ratio_W` comparison; the synthetic must be constructed before use; and
both new report lines must be printed.
"""
import os, sys, re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
F = os.path.join(ROOT, 'dd_twin', 'parity', 'hyb_monetary_irf.m')

OLD = """ratio_W = max(max(irf.S(W)), 0) / max(abs(min(irf.S(W))), eps);
ch1b = abs(ratio_W - fxp_ratio) > 1e-12;    % SEEN TO FAIL: must be a DIFFERENT number
ch1 = ch1a && ch1b;
frep('C-H1 (independent recomputation, whole series): max(irf.S,0)/|min(irf.S)| recomputed\\n');
frep('   independently = %.12f vs script''s fxp_ratio = %.12f | |diff| = %.3e (wall 1e-12) : %s\\n', ...
     ratio_indep, fxp_ratio, abs(ratio_indep-fxp_ratio), string(ch1a));
frep('   SEEN TO FAIL on the printed W=1:60 sub-path: ratio_W = %.12f, differs from the full-path\\n', ratio_W);
frep('   ratio by %.3e (must exceed 1e-12) : %s\\n', abs(ratio_W-fxp_ratio), string(ch1b));
frep('   C-H1 : %s\\n\\n', string(ch1));"""

NEW = """ratio_W = max(max(irf.S(W)), 0) / max(abs(min(irf.S(W))), eps);
% ⭐⭐⭐ ROW 11.10 (2026-09-13, register §1.-415): THE "SEEN TO FAIL" CLAUSE NO LONGER RIDES ON THE
% LIVE PATH'S SHAPE. It used to be `abs(ratio_W - fxp_ratio) > 1e-12` -- "the sub-path ratio must be a
% DIFFERENT number" -- which is a valid discriminator ONLY while the hump lies BEYOND W. When the hump
% and trough both sit inside W the two ratios are equal FOR A CORRECT SCRIPT TOO, so the control could
% not tell a correct whole-series computation from a buggy W-only one, and it failed the correct case.
% MEASURED at battery L71A (row 8.4): the port moved the HY hump to Q36, inside W, ratio_W == fxp_ratio
% to 0.000e+00, ch1a TRUE, and the exhibit went VOID on a control whose own real test had passed.
% ⇒ the discrimination moves onto a SYNTHETIC path built here, exactly as C-H3 and C-H4 build theirs:
%   a LARGE hump beyond W and a SMALLER one inside it, so the whole-series and W ratios differ BY
%   CONSTRUCTION, and the whole-series expression must return the full-path value, not the sub-path
%   one. That fires on EVERY run, whatever the live path happens to be doing.
nS1   = numel(irf.S);
wEnd1 = max(W);
assert(wEnd1 + 10 <= nS1, 'C-H1 row 11.10: the printed series (%d) is too short to place a hump beyond W (%d)', nS1, wEnd1);
s_syn1                = zeros(nS1, 1);
s_syn1(5)             = -1.00;   % the trough, inside W
s_syn1(wEnd1 - 5)     = +0.25;   % a SMALLER hump, inside W
s_syn1(wEnd1 + 10)    = +0.80;   % the LARGER hump, BEYOND W  -> full-path ratio 0.80, W ratio 0.25
syn_full1 = max(max(s_syn1), 0)    / max(abs(min(s_syn1)), eps);
syn_W1    = max(max(s_syn1(W)), 0) / max(abs(min(s_syn1(W))), eps);
ch1b = abs(syn_full1 - syn_W1) > 1e-12;             % the synthetic IS discriminating (self-test)
ch1c = abs(syn_full1 - 0.80) < 1e-12 && abs(syn_W1 - 0.25) < 1e-12;   % and the whole-series form wins
ch1 = ch1a && ch1b && ch1c;
live_discrim1 = abs(ratio_W - fxp_ratio) > 1e-12;
frep('C-H1 (independent recomputation, whole series): max(irf.S,0)/|min(irf.S)| recomputed\\n');
frep('   independently = %.12f vs script''s fxp_ratio = %.12f | |diff| = %.3e (wall 1e-12) : %s\\n', ...
     ratio_indep, fxp_ratio, abs(ratio_indep-fxp_ratio), string(ch1a));
frep('   SEEN TO FAIL on a SYNTHETIC path (row 11.10; hump %.2f beyond W, %.2f inside, trough %.2f):\\n', 0.80, 0.25, -1.00);
frep('   whole-series ratio = %.12f vs W-only ratio = %.12f, differ by %.3e (must exceed 1e-12) : %s\\n', ...
     syn_full1, syn_W1, abs(syn_full1-syn_W1), string(ch1b));
frep('   and the whole-series form returns the FULL-path value (0.80), not the sub-path one (0.25) : %s\\n', string(ch1c));
frep('   [live path, PRINTED not walled] W=1:60 ratio = %.12f vs full-path %.12f -> this path is %s\\n', ...
     ratio_W, fxp_ratio, string(tern(live_discrim1, 'DISCRIMINATING', 'VACUOUS (hump inside W -- EXPECTED, not a fault)')));
frep('   C-H1 : %s\\n\\n', string(ch1));"""


def main():
    with open(F, encoding='utf-8') as h:
        t = h.read()
    assert t.count(OLD) == 1, 'apply_11_10: C-H1 block found %d times, expected 1' % t.count(OLD)
    if '--check' in sys.argv:
        print('apply_11_10 --check: anchor unique -- ready')
        return
    t = t.replace(OLD, NEW)
    m = re.search(r'^ch1 = .*?;$', t, re.M)
    expr = m.group(0)
    c = {
        'ch1 keeps the real test (ch1a)': 'ch1a' in expr,
        'ch1 uses the synthetic clauses': 'ch1b' in expr and 'ch1c' in expr,
        'ch1 DROPS the live-path window test': 'ratio_W' not in expr,
        'synthetic built before use': t.index('s_syn1                = zeros') < t.index('syn_full1 ='),
        'length assert present': 'too short to place a hump beyond W' in t,
        'live comparison still printed, labelled': 'PRINTED not walled] W=1:60 ratio' in t,
        'VACUOUS is stated as expected': 'EXPECTED, not a fault' in t,
    }
    for k, v in c.items():
        print('CONTROL %-42s %s' % (k, 'PASS' if v else 'FAIL'))
    assert all(c.values()), 'apply_11_10: control FAILED -- nothing written'
    with open(F, 'w', encoding='utf-8') as h:
        h.write(t)
    print('apply_11_10: wrote %s' % F)


if __name__ == '__main__':
    main()
