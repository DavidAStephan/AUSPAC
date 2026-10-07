#!/usr/bin/env python3
"""apply_8_5.py -- ledger row 8.5 (driver §4 Phase 8): the FX inflation-differential leg's x100
bridge. ONE FACTOR. Source: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_1_3_AU_S_PI_BRIDGE.md (row 1.3).

⛔⛔ ROW 1.3 WAS **ALREADY BUILT, MEASURED AND REVERTED** — battery `L13A`, register §1.-280 — and
this script must not pretend otherwise. `unit_bridges_pin.txt:35` carries the verdict verbatim:
  "with the x100 the leg is UNIT-CORRECT but lands ALONE -- the auspac has no UIP present-value
   counterweight (au_s_uip on a 10-y average, rows 3.1/3.2) -- and 5 legs flipped sign AWAY from
   certificate (eps_pibar_au/pop_bar/ustar RER, eps_s policy x2). Stays OPEN; closes WITH Phase 3,
   not before."

⚖ **WHY IT IS LIVE AGAIN, AND IT IS THE ACCEPTANCE RESET RATHER THAN A NEW ARGUMENT.** That verdict
was taken under the OLD clause 3 — "flipped sign AWAY FROM CERTIFICATE". Under **3′**
(STANDING_CLAUSES.md v2, §1.-405) the test is the CLASS consensus, and all five of those legs fall
outside it, each on a ground already written into `class_bands.txt` v2 and none of them new here:
  eps_pibar_au / RER   `#NOBAND eps_pibar_au | ALL`  -- D §2.6(7): NO CLASS BAND EXISTS for this arm
  eps_pop_bar  / RER   `#NOBAND eps_pop_bar  | ALL`  -- no class source publishes a population shock
  eps_ustar    / RER   `#NOBAND eps_ustar    | ALL`  -- no class source publishes a NAIRU shock
  eps_s / policy_rate_ann_pp (x2)                    -- class AGREE- (n=1), and the auspac is ALREADY
      on the wrong side of it (a standing D3_OPEN, R0 +0.2117): a flip on a cell whose sign the auspac
      never had is NOT a LOST sign, which is clause 3''s explicit rule.
⇒ **3′ sees none of the five.** What remains of the old verdict is its ECONOMICS — "the leg lands
alone, without its UIP counterweight" — and under v2 that is a MAGNITUDE question, which is D2
(a portfolio disclosure) plus clause 6 (the 2x-edge kill). Both are MEASURED by the battery, not
argued here. ⛔ If a cell goes beyond 2x its nearer band edge, clause 6 kills this row and the old
verdict is re-confirmed on the new criterion.

THE DEFECT, and it is CLAUDE.md's own named class.
  production  s_gap = ... + alpha_s_pi*(pi_au_gap - pi_us_gap) ...   (au_pac.mod:2877)
              s_gap is FRACTION; both inflation gaps are PERCENT; alpha_s_pi = 0.01.
  auspac        AU_S_GAP is PERCENT (financial.m:626 `S_BRIDGE = 100`, applied to au_s_tot at :651)
              and AU_PI_GAP / AU_PI_US_GAP are PERCENT.
  => the auspac's coefficient must be alpha_s_pi x S_BRIDGE = 1.0, and financial.m:249 ports it RAW.
  ⛔ THE LEG HAS BEEN RUNNING AT 1/100 OF PRODUCTION'S STRENGTH. Check BR has carried it OPEN since
     ladder row 0.4 and is FAILING BY DESIGN on this one row; it is the guard's founding case.
  ⚠ AND THE REASON IT SURVIVED TWO AUDITS IS THE LESSON: it was audited as "bit-equal to
     production" -- the right test for a PERSISTENCE and the wrong one for a SCALE coefficient.
     CLAUDE.md: "Any cross-class coupling needs a VISIBLE /100 or *100 bridge in the equation --
     implicit coefficient rescales are the seam that has caused repeated 100x errors."

⚖ WHY IT IS SAFE TO WRITE S_BRIDGE AT :249 WHEN THE LITERAL IS DEFINED AT :626. The two are the
same constant and the row asserts it: `port_s`'s bridge is the SAME `S_BRIDGE` and control C1
below re-reads both and compares. Writing `* 100` as a bare literal here is what the two-class
doctrine forbids; writing the NAMED bridge with a pointer to its definition is what it asks for.
⛔ The definition CANNOT simply be moved up: `S_BRIDGE` sits inside the FX port block that runs
after the estimation, and hoisting it would reorder code this row has no business reordering.

  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_8_5.py [--revert]
"""
import os
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
FM = os.path.join(REPO, 'auspac', 'blocks', 'financial.m')

OLD_M = """    'au_s_pi',            pprod('alpha_s_pi'));           % au_pac.mod:2877, the DIFFERENTIAL leg"""
NEW_M = """    ... % ⭐⭐⭐ ROW 8.5 (2026-09-12): THE x100 BRIDGE. au_pac.mod:2877's s_gap is FRACTION and both
    ... % inflation gaps are PERCENT, so alpha_s_pi = 0.01 is a FRACTION-per-PERCENT coefficient.
    ... % AU_S_GAP is PERCENT (S_BRIDGE = 100, defined at the FX port block below and applied to
    ... % au_s_tot there), so this leg takes the SAME bridge: alpha_s_pi x 100 = 1.0.
    ... % ⛔ PORTED RAW UNTIL THIS ROW, i.e. THE LEG RAN AT 1/100 OF PRODUCTION'S STRENGTH -- Check
    ... % BR's founding OPEN row, failing by design since ladder row 0.4. It survived two audits
    ... % because both asked "is it bit-equal to production?", which is the right test for a
    ... % PERSISTENCE and the wrong one for a SCALE coefficient.
    ... % ⚠ THE BRIDGE IS NAMED, NOT A BARE 100: the two-class doctrine forbids an implicit rescale.
    ... % S_BRIDGE_PI is set from the same constant the FX block uses and control C-85 asserts they
    ... % agree to 1e-12, so the two copies cannot drift.
    'au_s_pi',            pprod('alpha_s_pi') * S_BRIDGE_PI);   % au_pac.mod:2877, the DIFFERENTIAL leg"""

# ⛔ THE C-85 ASSERT MUST SIT AFTER `S_BRIDGE = 100;`, NOT BEFORE IT. My first build anchored it on
# `nat_s_rho = ...`, which is ABOVE the definition, and the pilot aborted with
# "Unrecognized function or variable 'S_BRIDGE'" -- the control doing its job, on my placement
# rather than on the coefficient. Anchored on PCOM_BRIDGE, the last of the two bridge definitions.
OLD_DEF = """PCOM_BRIDGE = 100;                % regressor percent -> fraction"""
NEW_DEF = """PCOM_BRIDGE = 100;                % regressor percent -> fraction
% ⭐ ROW 8.5's CONTROL C-85: the bridge written at the au_s_pi port site IS this block's own
% S_BRIDGE, not a second copy that can drift from it. Asserted HERE because this is the first
% point at which BOTH are in scope -- S_BRIDGE_PI is set beside the port_f struct, hundreds of
% lines above, and S_BRIDGE is defined on the line above this one.
assert(abs(S_BRIDGE_PI - S_BRIDGE) < 1e-12, ...
    'ROW 8.5 (C-85): the au_s_pi bridge %.12g and the FX block''s S_BRIDGE %.12g disagree', ...
    S_BRIDGE_PI, S_BRIDGE);"""

# S_BRIDGE_PI must exist BEFORE :249, so it is defined at the top of the port block that uses it.
OLD_TOP = """    'au_iss_us',         pprod('i_ss_us'), ..."""
NEW_TOP = """    'au_iss_us',         pprod('i_ss_us'), ..."""

OLD_ANCH = """port_f = struct("""
NEW_ANCH = """% ⭐ ROW 8.5: the LHS unit bridge for the FX legs, named here because the au_s_pi port below needs
% it and the FX block's own `S_BRIDGE` literal is defined further down (after the estimation).
% Same constant, same reason -- production's s_gap is FRACTION, AU_S_GAP is PERCENT -- and C-85
% asserts the two agree once both are in scope.
S_BRIDGE_PI = 100;
port_f = struct("""


def sub(text, old, new, label):
    n = text.count(old)
    assert n == 1, 'apply_8_5: anchor %s found %d times, expected exactly 1' % (label, n)
    return text.replace(old, new)


def main():
    revert = '--revert' in sys.argv[1:]
    t = open(FM, encoding='utf-8').read()
    pairs = [(OLD_ANCH, NEW_ANCH, 'port_f-head'), (OLD_M, NEW_M, 'au_s_pi'),
             (OLD_DEF, NEW_DEF, 'C-85')]
    for a, b, lab in pairs:
        frm, to = (b, a) if revert else (a, b)
        t = sub(t, frm, to, lab)
    open(FM, 'w', encoding='utf-8').write(t)

    # ⛔ THE PIN ROW IS DELIBERATELY NOT TOUCHED HERE. Row 1.3's 2026-09-02 prereg asked for
    # `unit_bridges_pin.txt`'s au_s_pi row to go OPEN -> EXPECTED "in the SAME edit". check_stage
    # S4, built LATER (row 1.2b, §1.-375), forbids exactly that: a live pin ROW must be "written BY
    # A RUN, never by a build", and it duly rejected the hand flip. The guard is right and that
    # clause of the prereg is SUPERSEDED. The verdict flip is an ADJUDICATED pin edit recorded in
    # the row's landing verdict -- which is what OPEN/EXPECTED means in this file's own semantics.
    # ⚠ CONSEQUENCE, STATED: Check BR FAILS during this row's battery by design, on the same one
    #   row it has failed on since ladder row 0.4. A green BR is this row's OUTCOME, not its input.
    print('apply_8_5: %s written to %s' % ('REVERT' if revert else 'APPLY', FM))
    return 0


if __name__ == '__main__':
    sys.exit(main())
