#!/usr/bin/env python3
"""ROW N2.2b -- shorten the MCE wage-slack anchor. Edits build_joint_mce.m ONLY.

  rho_pv_anchor_w = 0.9885  (half-life 59.9 q, 90.1% extracted by R70's Q200)

⚠ rho_pv_anchor drives TWO anchors in this builder. This row changes the WAGE one only;
  AU_PV_ANCHOR_UIP keeps production's 0.995 untouched (its FX pins are kill-clause objects).
⚠ dynare/au_pac.mod is READ-ONLY and is not touched.
⚠ consumption_joint_mce.mod is GENERATED -- rebuild after applying.

Usage: python3 apply_N2_2b.py --root <repo-root> [--revert] [--dry-run]
"""
import argparse, sys, os

RHO_W = '0.9885'

A1_OLD = """        rho_pv_anchor = str2double(tkr2{1}{1});
    end
"""
A1_NEW = """        rho_pv_anchor = str2double(tkr2{1}{1});
    end
    % ⭐⭐⭐ ROW N2.2b (2026-09-19, register §1.-476 + the principal's "take it, value on R70 grounds"):
    % the WAGE anchor gets its OWN rho. Production's rho_pv_anchor = 0.995 is CALIBRATED on two clauses
    % (au_pac.mod:1938) -- (a) slow enough to leave <=40q cyclical pricing intact, (b) fast enough that
    % parked components are fully extracted AT ANY FIXED POINT. R70 (§1.-468) makes Q200 the ONLY
    % scoreable horizon, where 0.995 is 63.3% extracted -- so clause (b) no longer holds where the model
    % is judged, and the two clauses are over-determined at that horizon.
    % THE RULE (fixed BEFORE the value, and it is not a wall-clearing search): rho_w is the SLOWEST value
    % extracting >=90% of a parked component within Q200 => rho_w <= 0.10^(1/200) = 0.988553 => 0.9885
    % (half-life 59.9 q, 90.1% extracted, 1.50x the 40q cycle vs production's 3.46x).
    % ⚠ Clause (a) IS weakened, disclosed not discovered: D2/D3 class cells measure the cost (P5).
    % ⚠ AU_PV_ANCHOR_UIP (ROW 9.2 above) DELIBERATELY KEEPS production's rho_pv_anchor: a global change
    % would move the FX anchor, whose fx_phase_pin / fx_q1_pos_pin are kill-clause objects.
    % ⛔ If P1 fails at this value the row REVERTS; a faster rho would be tuning toward the wall (§1.-339).
    rho_pv_anchor_w = getenv('DD_TWIN_WAGEPV_RHO');
    if isempty(rho_pv_anchor_w); rho_pv_anchor_w = %RHO_W%; else; rho_pv_anchor_w = str2double(rho_pv_anchor_w); end
    assert(isscalar(rho_pv_anchor_w) && rho_pv_anchor_w > 0 && rho_pv_anchor_w < 1, ...
           'build_joint_mce ROW N2.2b: rho_pv_anchor_w out of range');
""".replace('%RHO_W%', RHO_W)

A2_OLD = "'+(1-%.16g)*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;\\n'], rho_pv_anchor, rho_pv_anchor)}];"
A2_NEW = "'+(1-%.16g)*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;\\n'], rho_pv_anchor_w, rho_pv_anchor_w)}];"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True)
    ap.add_argument('--revert', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args()
    p = os.path.join(a.root, 'dd_twin', 'model', 'build_joint_mce.m')
    if not os.path.isfile(p):
        sys.exit(f'FATAL: not found: {p}')
    s = open(p, encoding='utf-8').read()

    pairs = [(A1_OLD, A1_NEW), (A2_OLD, A2_NEW)]
    if a.revert:
        pairs = [(b, x) for x, b in pairs]

    for i, (old, new) in enumerate(pairs, 1):
        n = s.count(old)
        if n != 1:
            sys.exit(f'FATAL anchor {i}: expected exactly 1 occurrence, found {n}. Aborted, nothing written.')
        s = s.replace(old, new)

    if a.dry_run:
        print(f'DRY RUN ok: {len(pairs)} anchors matched exactly once each'
              + ('' if a.revert else f'; rho_pv_anchor_w = {RHO_W}'))
        return
    open(p, 'w', encoding='utf-8').write(s)
    print(('REVERTED ' if a.revert else 'APPLIED ') + p)

if __name__ == '__main__':
    main()
