#!/usr/bin/env python3
"""apply_7_6.py -- ledger row 7.6: the `+ AU_TP_GAP` term into AU_I10Y_GAP.

WHY. Driver §1.1 lists twelve arms and `eps_tp` is one of them. It does not currently reach the
economy AT ALL: `res_AU_TP` feeds `AU_TP_GAP` and **no equation reads `AU_TP_GAP`** -- row 5.1
refused the term-premium half of its ask on exactly that ground ("res_AU_TP is structurally inert,
no equation reads AU_TP_GAP", ROW_5.1.md §Object item 1). So the arm is not merely unscored, it is
unscoreable, and the auspac has no term-premium channel while production has a large one (D §2.6(8):
GDP -0.533, investment -3.365 per +1 pp of 10 y).

WHAT. Production's own term, ported, in deviation form:
    au_pac.mod:2833   i_10y_eh = pv_i + tp + cp_gap + eps_10y;
    au_pac.mod:3557   i_10y_eh = i_ss + tp_ss;            (the SS, so every constant cancels)
  => in gaps:         AU_I10Y_GAP = <the pv_i analogue> + AU_TP_GAP
The auspac's AU_I10Y_GAP is the pv_i analogue alone (financial.mod's own comment at :628-633 says so
-- "the auspac approximates by AU_I10Y_GAP (the analogue of pv_i alone)"). This adds the tp term.
`cp_gap` is NOT added: the auspac carries no sovereign-premium state and inventing one is out of
scope for a row whose object is making an existing arm reach the model.

UNITS -- NO BRIDGE, AND THE CHECK IS EXPLICIT. AU_I10Y_GAP is PERCENT (%/q, financial.mod's own
class for the rate gaps). AU_TP_GAP's live drivers are AU_USTP_GAP (PERCENT with SS = 0, ported at
M6 STAGE 5 on exactly that basis -- financial.mod:604) and res_AU_TP; its third driver
au_beta1_tp*AU_Y_GAP(-1) would need a bridge because AU_Y_GAP is FRACTION, and au_beta1_tp = 0 --
Check J's founding case, production's own "built, then never estimated, shipped inert", asserted
still-zero by financial.m. So both sides are PERCENT and a /100 or *100 here would be the error.

ANCHOR asserted ONCE; the script is idempotent-refusing (it will not apply twice).
  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_7_6.py [--revert]
"""
import os
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
TGT = os.path.join(REPO, 'auspac', 'blocks', 'financial.mod')

OLD = """  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average
  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.
  [name='AU_I10Y_GAP']
  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;
"""

NEW = """  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average
  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.
  // ⭐⭐⭐ ROW 7.6 (2026-09-12): `+ AU_TP_GAP`, PRODUCTION'S OWN TERM, PORTED.
  // ⛔ UNTIL THIS ROW `eps_tp` REACHED NOTHING. res_AU_TP fed AU_TP_GAP and NO EQUATION READ
  //    AU_TP_GAP -- row 5.1 refused the term-premium half of its ask on that exact ground
  //    ("res_AU_TP is structurally inert", ROW_5.1.md). So the arm was not unscored, it was
  //    UNSCOREABLE, and driver §1.1 needs twelve arms to score. This is Check J's own pattern
  //    one step further out: not a channel multiplied by zero, but a state READ BY NOBODY.
  // PRODUCTION, term for term (au_pac.mod:2833):
  //    i_10y_eh = pv_i + tp + cp_gap + eps_10y      with SS  i_10y_eh = i_ss + tp_ss (:3557)
  // so in DEVIATIONS every constant cancels and the EH long rate is <pv_i analogue> + tp gap.
  // The auspac's AU_I10Y_GAP was the pv_i analogue ALONE -- this file's own comment at the
  // AU_I_COE_GAP block says so ("the analogue of pv_i alone").
  // ⛔ `cp_gap` IS NOT ADDED. The auspac carries no sovereign-premium state, and minting one is a
  //    different row; its absence is a disclosed gap, not an oversight.
  // ⛔ NO BRIDGE, AND THAT IS A CLAIM ABOUT BOTH SIDES. AU_I10Y_GAP is PERCENT; AU_TP_GAP's LIVE
  //    drivers are AU_USTP_GAP (PERCENT, SS = 0 -- see the AU_TP_GAP block below) and res_AU_TP.
  //    Its third driver au_beta1_tp*AU_Y_GAP(-1) WOULD need one (AU_Y_GAP is FRACTION), and
  //    au_beta1_tp = 0 -- Check J's founding case, asserted still-zero in financial.m. A /100 or
  //    *100 on this line would be the error.
  [name='AU_I10Y_GAP']
  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + AU_TP_GAP + res_AU_I10Y;
"""


def main():
    revert = '--revert' in sys.argv[1:]
    txt = open(TGT, encoding='utf-8').read()
    frm, to = (NEW, OLD) if revert else (OLD, NEW)
    n = txt.count(frm)
    if n != 1:
        print('apply_7_6: anchor found %d times, expected exactly 1 -- REFUSING (nothing written).'
              % n)
        print('  (already applied? run with --revert, or inspect %s)' % TGT)
        return 1
    open(TGT, 'w', encoding='utf-8').write(txt.replace(frm, to))
    print('apply_7_6: %s written to %s' % ('REVERT' if revert else 'APPLY', TGT))
    return 0


if __name__ == '__main__':
    sys.exit(main())
