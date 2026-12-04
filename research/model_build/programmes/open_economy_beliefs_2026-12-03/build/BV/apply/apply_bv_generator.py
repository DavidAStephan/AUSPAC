#!/usr/bin/env python3
"""apply_bv_generator.py -- row BV2 (programme OB, register 1.-1238; specs/BV_SPEC.md section 10): make_belief_core.py learns to read the
dd-frame estimates. Usage:  python3 apply_bv_generator.py --root <tree> --set <A|B|null> [--ev <evidence>]   |   --check

Edits auspac/aux/make_belief_core.py (every anchor a literal, asserted once; refused if 'ROW BV2' is already there):
  * ESTIMABLE (the reference names an estimate may replace; anything else is REFUSED by the generator) and EST_FILE
    (auspac/blocks/belief_core_est.json, or $AUSPAC_BC_EST) after SAT_PARAMS;
  * the OVERLAY right after the satellite reads (`par = dict(par, **sat)`): each estimate replaces the reference's value; okun_map stays
    DERIVED from okun_coeff by the generator's own formula; a PORTED / ESTIMATED line is printed for every value;
  * the banner of all five .inc files gains the overlay's note (set, names, reference values) ONLY when an estimate is present, and each
    estimated value's line in belief_core_vals.inc carries '// ESTIMATED (ROW BV2); reference <value>' -- so with no estimate file the five
    files are BYTE-IDENTICAL to today's (the generator null of run R1, tools/bv_gen_scratch.py null).
Creates auspac/blocks/belief_core_est.json from evidence/bv_est_<set>.json: the ESTIMATED entries only (KEPT ones are the reference's anyway),
names without the bc_ prefix. --set null patches the generator and writes no estimate file."""
import datetime, hashlib, json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L
import bv_apply

NAME = 'apply_bv_generator'
MARKER = 'ROW BV2'
GEN = os.path.join('auspac', 'aux', 'make_belief_core.py')
EST_REL = os.path.join('auspac', 'blocks', 'belief_core_est.json')

A_PAR = "    par = {p['name']: p['value'] for p in d['param']}\n"
A_SAT = "SAT_PARAMS = ['rho_pm', 'b_pm_s_belief']\n"
A_MERGE = "    par = dict(par, **sat)\n"
A_DECL = '    # ---- declarations ---------------------------------------------------------------\n    decl = [hdr, "\\nvar"]\n'
A_VAL = '        vals.append(f"bc_{n:22} = {par[n]!r};")\n'
A_SATVAL = '        vals.append(f"bc_{n:22} = {par[n]!r};{note}")\n'
A_CALL = '    emit_belief_states(par, stamp)\n'
A_DEF = 'def emit_belief_states(par, stamp):\n'
A_BSDECL = '    decl = [hdr, "\\nvar"]\n    for pn, tn, _ in BS:\n'

N_PAR = A_PAR + "    # ROW BV2 (programme OB, register 1.-1238): the dd-frame estimates are overlaid below, AFTER the satellite reads (par = dict(par, **sat)).\n"
N_SAT = A_SAT + '''# ⭑ ROW BV2 (programme OB, register 1.-1238; research/model_build/programmes/open_economy_beliefs_2026-12-03/specs/BV_SPEC.md). THE ESTIMATE
# OVERLAY. auspac/blocks/belief_core_est.json (or $AUSPAC_BC_EST) carries the belief-core coefficients re-estimated in the dd frame (row BV1,
# build/BV/probes/bv_est.m) that passed the programme's pre-registered adoption rule; each REPLACES the reference's value and every other value
# stays the reference's. ESTIMABLE is the whole list an estimate may touch: NOT the fiscal pair (the AU_G_GAP frozen-state verdict), a1_i
# (imposed), a2_i / psi_qm (zero restrictions), the weights (shares), lambda_pibar and the constants (anchors), the US block. With no file the
# five .inc files are byte-identical to the reference's (the null control).
ESTIMABLE = ['lambda_q', 'sigma_q', 'delta', 'rho_s_belief', 'rho_qm_belief', 'psi_qm_wd_belief', 'alpha_i_belief', 'beta_u_belief',
             'lambda_pi_belief', 'kappa_pi_belief', 'gamma_oil_belief', 'beta_pc_m_belief', 'rho_u_gap', 'okun_coeff',
             'lambda_q_us_belief', 'rho_nmk', 'beta_nmk_xed', 'beta_nmk_c', 'rho_dw', 'rho_pcom', 'rho_pm', 'b_pm_s_belief']
EST_FILE = os.environ.get('AUSPAC_BC_EST') or os.path.join(OUT, 'belief_core_est.json')
'''
N_MERGE = A_MERGE + '''    # ⭑ ROW BV2: THE ESTIMATE OVERLAY (see ESTIMABLE above). Refused, never defaulted: a name outside ESTIMABLE, a name the model does not
    # carry, a name given twice, a value that is not finite.
    est_note, est_names, est_ported, est_set = '', [], {}, None
    if os.path.exists(EST_FILE):
        ej = json.load(open(EST_FILE))
        est_set = ej.get('set', '?')
        for e in ej.get('estimates', []):
            n, v = e['name'], float(e['value'])
            if n not in ESTIMABLE or n not in par or n in est_ported or v != v or abs(v) == float('inf'):
                print(f"make_belief_core: ROW BV2: the estimate {n} = {v!r} is refused (not estimable, not carried, repeated or not finite)",
                      file=sys.stderr)
                return 1
            est_ported[n] = par[n]
            par[n] = v
            est_names.append(n)
        if est_names:
            est_note = (f"// ROW BV2 ESTIMATE OVERLAY (set {est_set}, {os.path.relpath(EST_FILE, ROOT)}): {len(est_names)} value(s) re-estimated in\\n"
                        "//   the dd frame (row BV1, bv_est.m; programme OB's adoption rule) REPLACE the reference's; every other value is the reference's:\\n" +
                        "".join(f"//   {n:22} {par[n]!r}   (reference {est_ported[n]!r})\\n" for n in est_names))
    print(f"make_belief_core: ROW BV2 provenance ({'set ' + str(est_set) if est_names else 'no estimate file: every value PORTED'}):")
    for n in PARAMS + SAT_PARAMS:
        print(f"  {n:22} {'ESTIMATED' if n in est_ported else 'PORTED   '} {par[n]!r}")
'''
N_DECL = '    hdr += est_note   # ROW BV2: empty when no estimate is overlaid (byte-identical files)\n' + A_DECL
N_VAL = '        vals.append(f"bc_{n:22} = {par[n]!r};" + (f"  // ESTIMATED (ROW BV2); reference {est_ported[n]!r}" if n in est_ported else ""))\n'
N_SATVAL = '        vals.append(f"bc_{n:22} = {par[n]!r};{note}" + (f"; ESTIMATED (ROW BV2), reference {est_ported[n]!r}" if n in est_ported else ""))\n'
N_CALL = '    emit_belief_states(par, stamp, est_note)   # ROW BV2: the overlay note reaches the simulated copy\'s banner too\n'
N_DEF = "def emit_belief_states(par, stamp, est_note=''):\n"
N_BSDECL = '    hdr += est_note   # ROW BV2\n' + A_BSDECL


def anchors(root=None):
    return [(GEN, a) for a in [A_PAR, A_SAT, A_MERGE, A_DECL, A_VAL, A_SATVAL, A_CALL, A_DEF, A_BSDECL]]


def build(root, S, ev):
    edits = [(GEN, A_PAR, N_PAR), (GEN, A_SAT, N_SAT), (GEN, A_MERGE, N_MERGE), (GEN, A_DECL, N_DECL), (GEN, A_VAL, N_VAL),
             (GEN, A_SATVAL, N_SATVAL), (GEN, A_CALL, N_CALL), (GEN, A_DEF, N_DEF), (GEN, A_BSDECL, N_BSDECL)]
    new = {}
    if S != 'null':
        src = os.path.join(ev, 'bv_est_%s.json' % S)
        est = L.estimated_entries(S, ev)
        assert est, 'apply_bv_generator: set %s adopts no estimate -- nothing to apply' % S
        new[EST_REL] = json.dumps({
            'set': S,
            'source': os.path.relpath(src, L.REPO),
            'source_sha1': hashlib.sha1(open(src, 'rb').read()).hexdigest(),
            'written': datetime.date.today().isoformat(),
            'rule': 'programme OB adoption rule (DESIGN.md); per coefficient R89: |t0| >= 1.96 -> the estimate, else the reference value kept',
            'estimates': est}, indent=1) + '\n'
    return edits, new


if __name__ == '__main__':
    sys.exit(bv_apply.main(sys.modules[__name__]))
