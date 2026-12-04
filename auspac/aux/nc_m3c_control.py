#!/usr/bin/env python3
"""nc_m3c_control.py -- NC-M3C, the pre-run control for M3 STAGE C.

WHY IT EXISTS (DECISION_RULE_M3C.md §4). STAGE C replaces `blocks/consumption.mod`'s five
hand-rolled duplicate core laws with `belief_core_eqns.inc`. That is only a *distribution*
change if the core's un-collapsed laws are ALGEBRAICALLY IDENTICAL to the collapsed duplicates
when the sector gaps are equal and the legs consumption dropped are zero. The weights make that
checkable: w_qn_m + w_qn_nm + w_qn_ag + w_qn_nmk + w_qn_dw = 1 and
w_okun_m + w_okun_nm + w_okun_nmk = 1, both EXACTLY.

⛔ IT MUST BE ABLE TO FAIL. `--negative-control` corrupts one VA weight by 1e-6 and the run must
turn RED. A control that cannot visibly fail proves nothing (register §1.-56).

⭑ MATLAB-FREE and run BEFORE any edit: it reads the coefficients out of
`auspac/blocks/belief_core_vals.inc` (generated from the compiled production model) and
`auspac/ported/model_object.json`, and evaluates the two forms on random state draws.

STATED LIMIT: this proves the two ENCODINGS agree at the equal-gaps point. It does NOT prove
the un-collapsed form is what production runs -- that is `belief_core_eqns.inc`'s own citation
to au_pac.mod:2103/:2106, checked at STAGE B.
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
VALS = os.path.join(ROOT, 'auspac', 'blocks', 'belief_core_vals.inc')
EQNS = os.path.join(ROOT, 'auspac', 'blocks', 'belief_core_eqns.inc')
CMOD = os.path.join(ROOT, 'auspac', 'blocks', 'consumption.mod')
PJ   = os.path.join(ROOT, 'auspac', 'ported', 'model_object.json')

TOL = 1e-12


def core_vals():
    txt = open(VALS).read()
    return {m.group(1): float(m.group(2))
            for m in re.finditer(r'^\s*(bc_[A-Za-z0-9_]+)\s*=\s*(-?[\d.]+(?:[eE][-+]?\d+)?)\s*;',
                                 txt, re.M)}


EST  = os.path.join(ROOT, 'auspac', 'blocks', 'belief_core_est.json')


def prod_params():
    # ROW BV2 (programme OB, register 1.-1240): consumption.m sets the belief coefficients from the adopted table (bcsrc,
    # consumption.m:378), i.e. the reference's values with belief_core_est.json's estimates overlaid -- the same overlay
    # make_belief_core.py applies. Without the file this is the reference's object, as before.
    J = json.load(open(PJ))
    P = {p['name']: p['value'] for p in J['param']}
    if os.path.exists(EST):
        for e in json.load(open(EST)).get('estimates', []):
            assert e['name'] in P, f"nc_m3c_control: the estimate {e['name']} is not a reference parameter"
            P[e['name']] = float(e['value'])
    return P


def draws(n, seed=20260827):
    """Deterministic pseudo-random state draws -- no numpy, no Date/rand dependence."""
    out, x = [], seed
    for _ in range(n):
        v = []
        for _ in range(8):
            x = (1103515245 * x + 12345) % (2 ** 31)
            v.append((x / 2 ** 31) * 2.0 - 1.0)
        out.append(v)
    return out


def main():
    neg = '--negative-control' in sys.argv
    bc = core_vals()
    P = prod_params()
    if neg:
        bc = dict(bc, bc_w_qn_nmk=bc['bc_w_qn_nmk'] + 1e-6)

    print("==== NC-M3C -- the equal-gaps control for the consumption/core migration ====")
    print(f"     core literals : auspac/blocks/belief_core_vals.inc ({len(bc)} bc_* values)")
    print(f"     block form    : auspac/blocks/consumption.mod (the five duplicate laws)")
    if neg:
        print("     ⚠ NEGATIVE CONTROL ACTIVE: bc_w_qn_nmk perturbed by +1e-6. THIS MUST FAIL.\n")
    else:
        print()

    findings = []

    # ---- LEG 1: the weight sums, which are what make the two forms equivalent -------------
    sqn = bc['bc_w_qn_m'] + bc['bc_w_qn_nm'] + bc['bc_w_qn_ag'] + bc['bc_w_qn_nmk'] + bc['bc_w_qn_dw']
    sok = bc['bc_w_okun_m'] + bc['bc_w_okun_nm'] + bc['bc_w_okun_nmk']
    print(f"  L1 Sigma w_qn_*  = {sqn:.16f}   (|diff from 1| = {abs(sqn-1):.3e})")
    print(f"     Sigma w_okun_*= {sok:.16f}   (|diff from 1| = {abs(sok-1):.3e})")
    if abs(sqn - 1) > TOL:
        findings.append(f"the five VA weights do not sum to 1 (|diff| {abs(sqn-1):.3e}) -- "
                        "the un-collapse would RE-SCALE kappa_pi_belief, not redistribute it")
    if abs(sok - 1) > TOL:
        findings.append(f"the three Okun weights do not sum to 1 (|diff| {abs(sok-1):.3e}) -- "
                        "the un-collapse would RE-SCALE okun_map, not redistribute it")

    # ---- LEG 2: the block's own collapsed coefficients must equal the core's --------------
    # consumption.m sets these from model_object.json; belief_core_vals.inc is generated from
    # the same object. If they differ, the migration changes the block's dynamics for a reason
    # OTHER than the un-collapse, and the measurement would be unattributable.
    pairs = [('bc_lambda_q', P['lambda_q']), ('bc_sigma_q', P['sigma_q']),
             ('bc_a1_i', P['a1_i']), ('bc_a2_i', P['a2_i']),
             ('bc_alpha_i_belief', P['alpha_i_belief']),
             ('bc_beta_u_belief', P['beta_u_belief']),
             ('bc_lambda_pi_belief', P['lambda_pi_belief']),
             ('bc_kappa_pi_belief', P['kappa_pi_belief']),
             ('bc_rho_u_gap', P['rho_u_gap']),
             ('bc_okun_map', P['okun_coeff'] * (P['w_okun_m'] + P['w_okun_nm'] + P['w_okun_nmk']) * 100)]
    print("\n  L2 the ten coefficients consumption.m sets today vs the core's literals:")
    worst2 = 0.0
    for nm, pv in pairs:
        d = abs(bc[nm] - pv)
        worst2 = max(worst2, d)
        print(f"     {nm:24} core {bc[nm]:+.10f}  block {pv:+.10f}  |diff| {d:.2e}")
        if d > TOL:
            findings.append(f"{nm}: core literal {bc[nm]!r} != the value consumption.m sets {pv!r}")

    # ---- LEG 3: the equal-gaps evaluation, both forms, on random draws --------------------
    # State vector: Y, I, ILAG, PI, U, QM, NMK, DW.  Equal gaps => QM = NMK = DW = Y, and the
    # legs consumption dropped (yhat_us, g_gap, dln_pcom) are set to ZERO.
    print("\n  L3 equal-gaps evaluation of the five migrated laws, 200 draws:")
    worst = {k: 0.0 for k in ('AU_Y_GAP', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP')}
    for v in draws(200):
        Y, I, ILAG, PIg, U = v[0], v[1], v[2], v[3], v[4]
        QM = NMK = DW = Y                        # equal gaps
        US = G = DPC = 0.0                       # the legs the block dropped, nulled

        # --- core form (belief_core_eqns.inc), transcribed term for term
        core_Y  = bc['bc_lambda_q'] * Y - bc['bc_sigma_q'] * (I - PIg) \
                  + bc['bc_delta'] * (US / 100) + bc['bc_phi_g_belief'] * G
        core_I  = bc['bc_a1_i'] * I + bc['bc_a2_i'] * ILAG + bc['bc_alpha_i_belief'] * PIg \
                  - bc['bc_beta_u_belief'] * U
        core_IL = I
        core_PI = bc['bc_lambda_pi_belief'] * PIg \
                  + bc['bc_kappa_pi_belief'] * (bc['bc_w_qn_m'] * QM
                                                + (bc['bc_w_qn_nm'] + bc['bc_w_qn_ag']) * Y
                                                + bc['bc_w_qn_nmk'] * NMK
                                                + bc['bc_w_qn_dw'] * DW) \
                  + bc['bc_gamma_oil_belief'] * (100 * DPC)
        core_U  = bc['bc_rho_u_gap'] * U + bc['bc_okun_map'] * (bc['bc_w_okun_m'] * QM
                                                                + bc['bc_w_okun_nm'] * Y
                                                                + bc['bc_w_okun_nmk'] * NMK)

        # --- block form (consumption.mod's five duplicates), at consumption.m's values
        blk_Y  = P['lambda_q'] * Y - P['sigma_q'] * (I - PIg)
        blk_I  = P['a1_i'] * I + P['a2_i'] * ILAG + P['alpha_i_belief'] * PIg \
                 - P['beta_u_belief'] * U
        blk_IL = I
        blk_PI = P['lambda_pi_belief'] * PIg + P['kappa_pi_belief'] * Y
        blk_U  = P['rho_u_gap'] * U \
                 + P['okun_coeff'] * (P['w_okun_m'] + P['w_okun_nm'] + P['w_okun_nmk']) * 100 * Y

        for k, a, b in (('AU_Y_GAP', core_Y, blk_Y), ('AU_I_GAP', core_I, blk_I),
                        ('AU_I_GAP_LAG', core_IL, blk_IL), ('AU_PI_GAP', core_PI, blk_PI),
                        ('AU_U_GAP', core_U, blk_U)):
            worst[k] = max(worst[k], abs(a - b))
    for k, w in worst.items():
        print(f"     {k:16} worst |core - block| = {w:.3e}")
        if w > TOL:
            findings.append(f"{k}: the core form and the block's duplicate DISAGREE at the "
                            f"equal-gaps point by {w:.3e} -- a weight or a bridge is wrong")

    # ---- LEG 4: the dropped-leg ledger ---------------------------------------------------
    # Every core term that SURVIVES the nulling above must be one consumption.mod explicitly
    # discloses as dropped. A term on neither list is an unaccounted change.
    print("\n  L4 the core terms that are NOT in the block's duplicates, and their disclosure:")
    ledger = [('bc_delta * AU_YHAT_US',        'consumption.mod: "delta*b_yhat_us ... DROPPED, disclosed"'),
              ('bc_phi_g_belief * AU_G_GAP',   'consumption.mod: "phi_g_belief*b_g_gap legs are DROPPED"'),
              ('bc_gamma_oil_belief * AU_DPCOM','consumption.mod: "alpha_pc/beta_pc_m/gamma_oil legs ... DROPPED"'),
              ('the four-sector VA distribution', 'consumption.mod: "exact in the aggregate, industry distribution lost (disclosed)"'),
              ('the three-sector Okun distribution', 'consumption.mod: "au_okun_map = okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100"'),
              ('res_bc_i_gap_lag',             'a residual the block\'s pure-lag copy did not carry')]
    # The check is on the SPECIFIC disclosure sentences, not on a word count: a count is
    # satisfied by any three uses of the word and would not notice the wrong leg being cited.
    #
    # ⚠ AMENDED AFTER THE MIGRATION LANDED, and recorded as an amendment rather than presented as
    # the original. The PASS that authorised the M3 STAGE C edit was taken on the PRE-EDIT
    # consumption.mod, where each surviving core term was disclosed by the duplicate law it
    # replaces. The migration deletes those five laws, so the pre-edit phrasing is gone BY
    # DESIGN and L4 would have failed for its own reasons -- the trap the driver's §6.3 names.
    # Each row now accepts EITHER wording, so the control stays RE-RUNNABLE and the obligation
    # is unchanged: every core term that survives the equal-gaps nulling must be named in
    # consumption.mod, before or after the migration.
    cmod = open(CMOD).read()
    probes = [('bc_delta * AU_YHAT_US',
               ['delta*b_yhat_us and phi_g_belief*b_g_gap legs are DROPPED',
                'bc_delta*AU_YHAT_US and bc_phi_g_belief*AU_G_GAP legs the duplicate']),
              ('bc_gamma_oil_belief * AU_DPCOM',
               ['alpha_pc/beta_pc_m/gamma_oil legs read piQ/pi_m/pcom states this companion',
                'bc_gamma_oil_belief*AU_DPCOM leg the duplicate dropped']),
              ('the four-sector VA distribution',
               ['industry distribution lost (disclosed)',
                'FOUR-SECTOR and THREE-SECTOR VA-weighted gap'])]
    for term, cite in ledger:
        print(f"     + {term:38} <- {cite[:80]}")
    for term, alts in probes:
        which = next((i for i, a in enumerate(alts) if a in cmod), None)
        tag = 'absent' if which is None else ('pre-migration wording' if which == 0
                                              else 'post-migration wording')
        print(f"     disclosure {('MISSING' if which is None else 'present'):7} ({tag:21}) | {term}")
        if which is None:
            findings.append(f"consumption.mod discloses NEITHER wording for `{term}` -- a core "
                            "term that survives the equal-gaps nulling is unaccounted for")

    print()
    if findings:
        for f in findings:
            print("  X " + f)
        print(f"\nNC-M3C: FAIL ({len(findings)} finding(s))")
        return 1
    print("NC-M3C: PASS -- the migration is a DISTRIBUTION change, weight-preserving to 1e-12")
    return 0


if __name__ == '__main__':
    sys.exit(main())
