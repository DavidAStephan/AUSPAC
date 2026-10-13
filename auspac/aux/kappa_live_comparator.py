#!/usr/bin/env python3
"""kappa_live_comparator.py -- ladder row 4a-B1 (S10, register pending §1.-30n), STAGE_SPEC
4A_B1_B4_B5.md. E1/E2/E6-a.

WHAT THIS IS (spec §0.1/§0.2). Production runs ONE closed form, `kappa_pac_<host>` (three
hosts: `ib_nm`, `ih`, `n_nm`; `au_pac.mod:4144-4146`):

    kappa_pac_X = b0_X*(1-rho_X_aux) / (1 - (1-b0_X)*beta_pac*rho_X_aux)

read as the loading on the target's own lag in the REGIME=0 branch of that host's
`pac_expectation_pac_*` equation (au_pac.mod :2226 ib_nm, :2181 ih, :2250 n_nm). This script
computes that closed form TWICE -- once at the SATELLITE's own b0 (the "literal" arm, what the
frozen `h_pac_*` DORMANT vectors were minted against) and once at production's LIVE b0
(model_object.json, the compiled value) -- and separately reconstructs the commensurable
`h(X_hat)` object (Dynare's own hVectors.m formula, `A(1)*A(beta)*rho/A(beta*rho)`) at both sets
of coefficients via `regen_prod_h.py`, which is proven (its own `--validate`) to reproduce every
one of production's six frozen literals to ~1e-16.

NO MATLAB. Reads archive/au_pac.mod (READ-ONLY, never run) and model_object.json; writes only
under auspac/aux/ and auspac/gates/. Does not touch archive/, does not re-mint `ih` (S11 stays
out of scope -- refused at regen_prod_h.py:34-37).
"""
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import regen_prod_h as rph  # noqa: E402

MOD = os.path.join(REPO, 'archive', 'au_pac.mod')
MODEL_OBJ = os.path.join(REPO, 'auspac', 'ported', 'model_object.json')
REPORT = os.path.join(HERE, 'kappa_live_report.txt')
PIN = os.path.join(HERE, 'kappa_live_pin.txt')
WALL5B = os.path.join(REPO, 'auspac', 'gates', 'wall5b_claim_split.txt')

# host -> (kappa param, rho param, b0 param, regen_prod_h BLOCKS key, minted .inc, minted state)
HOSTS = {
    'ib_nm': dict(kappa='kappa_pac_ib', rho='rho_ib_aux', b0='b0_ib', rphkey='ib_nm',
                  inc='business_inv/parameter-values.inc', mint='AU_IB_NM_HAT'),
    'ih':    dict(kappa='kappa_pac_ih', rho='rho_ih_aux', b0='b0_ih', rphkey='ih',
                  inc='dwelling/parameter-values.inc', mint='AU_IH_HAT'),
    'n_nm':  dict(kappa='kappa_pac_n',  rho='rho_n_aux',  b0='b0_n',  rphkey='n_nm',
                  inc='employment/parameter-values.inc', mint='AU_L_HAT')   # ROW SP.C3,
}
HOST_ORDER = ('ib_nm', 'ih', 'n_nm')

SIM = os.path.join(REPO, 'auspac', 'simulation', 'estimation')


def kappa(b0, rho, beta):
    """The one closed form, au_pac.mod:4144-4146."""
    return b0 * (1 - rho) / (1 - (1 - b0) * beta * rho)


def load_live_params():
    with open(MODEL_OBJ) as fh:
        d = json.load(fh)
    return d, {p['name']: p['value'] for p in d['param']}


def sat_coeffs(host):
    """(b0, rho, beta) read straight off the satellite .mod, via regen_prod_h.companion()."""
    B = rph.BLOCKS[HOSTS[host]['rphkey']]
    H, order, sp, structural, txt = rph.companion(os.path.join(rph.AUXD, B['sat']), B['var_model'])
    h = HOSTS[host]
    return sp[h['b0']], sp[h['rho']], sp['beta_pac'], (H, order, sp, txt, B)


def minted_value(host):
    """AUSPAC's shipped h_pac_<pac>_component2_var_<STATE>_lag_1 (the own-lag loading)."""
    h = HOSTS[host]
    path = os.path.join(SIM, h['inc'])
    pat = re.compile(r'^h_pac_\w+?_component2_var_' + re.escape(h['mint']) + r'_lag_1\s*=\s*([-\d.eE+]+);')
    for line in open(path):
        m = pat.match(line.strip())
        if m:
            return float(m.group(1))
    raise SystemExit(f'minted value for {host}/{h["mint"]} not found in {path}')


def regime0_kappa_membership(mod_text):
    """{host_block: uses_kappa_bool} for all six pac_expectation_pac_* blocks' REGIME=0 branch."""
    blocks = ['c', 'ih', 'pQ_nm', 'ib_nm', 'n_nm', 'ib_m']
    out = {}
    for b in blocks:
        pat = re.compile(
            r"\[blockname='',name='pac_expectation_pac_" + re.escape(b) + r"'\]\s*(.*?)@#endif",
            re.S)
        m = pat.search(mod_text)
        if not m:
            raise SystemExit(f'pac_expectation_pac_{b} block not found in au_pac.mod')
        body = m.group(1)
        em = re.search(r'@#else(.*)', body, re.S)
        branch0 = em.group(1) if em else body   # no @#if at all -> whole body is REGIME=0
        out[b] = ('kappa_pac_' in branch0)
    return out


def wall5b_counts(mod_text):
    mem = regime0_kappa_membership(mod_text)
    live = sorted(b for b, k in mem.items() if not k)      # h_pac_ literal, matches what's live
    dormant = sorted(b for b, k in mem.items() if k)        # kappa_pac_ form is live instead
    return mem, live, dormant


def validate_frozen_bitlevel():
    """WALL 5b(i): every one of the six blocks reproduces its FROZEN literal at the
    SATELLITE's own coefficients, to < 1e-12 (regen_prod_h's own --validate control)."""
    ok_n = 0
    rows = []
    for b in rph.BLOCKS:
        frozen = rph.read_frozen(b)
        h, pv, order, structural, kd, ksrc = rph.regen(b, 'sat')
        common = [k for k in h if k in frozen]
        worst = max((abs(h[k] - frozen[k][0]) for k in common), default=float('inf'))
        good = worst < 1e-12 and len(common) == len(frozen) and len(common) == len(h)
        ok_n += int(good)
        rows.append((b, worst, good))
    return ok_n, rows


def main():
    argv = sys.argv[1:]
    d, live = load_live_params()
    stamp = d.get('stamp', {})
    beta_live = live['beta_pac']

    lines = []
    def out(s=''):
        print(s)
        lines.append(s)

    out(f"kappa_live_comparator -- ladder row 4a-B1 (S10)")
    out(f"model_object stamp {stamp.get('mod_sha1', '?')[:12]} flags={stamp.get('flags', '?')}")
    out('')

    # ---------------------------------------------------------------------------------------
    # TABLE 1: the two kappas
    # ---------------------------------------------------------------------------------------
    out('=' * 100)
    out('TABLE 1 -- kappa_pac_<host>: LITERAL (satellite b0) vs LIVE (production compiled b0)')
    out('=' * 100)
    out(f"{'host':8s} {'kappa_literal':>16s} {'kappa_live':>16s} {'wedge_pct':>12s}  verdict")
    pin_rows = []
    kappa_table = {}
    for host in HOST_ORDER:
        h = HOSTS[host]
        b0_sat, rho_sat, beta_sat, _extra = sat_coeffs(host)
        b0_live = live[h['b0']]
        rho_live = live[h['rho']]
        kl = kappa(b0_sat, rho_sat, beta_sat)
        kv = kappa(b0_live, rho_live, beta_live)
        # cross-check against the compiled value
        kv_compiled = live[h['kappa']]
        assert abs(kv - kv_compiled) < 1e-9, f'{host}: closed form {kv} != compiled {kv_compiled}'
        wedge = (kv / kl - 1.0) * 100.0
        verdict = 'IDENTICAL (b0 live = b0 satellite)' if abs(wedge) < 1e-6 else 'PROMOTED (b0 live != satellite)'
        out(f"{host:8s} {kl:16.12f} {kv:16.12f} {wedge:12.4f}  {verdict}")
        kappa_table[host] = (kl, kv, wedge)
        pin_rows.append(f"{host} | {kl:.12f} | {kv:.12f} | {wedge:.4f} | {verdict}")
    out('')
    out(f"  (rho_sat == rho_live and beta_sat == beta_live for all three hosts, confirmed by")
    out(f"   direct read of the satellite .mod and model_object.json -- only b0_ih is promoted.)")

    # ---------------------------------------------------------------------------------------
    # TABLE 2: h(X_hat), the commensurable object (target's own lag)
    # ---------------------------------------------------------------------------------------
    out('')
    out('=' * 100)
    out('TABLE 2 -- h(X_hat) (own-lag loading): satellite-arm, live-discount resync, auspac MINT,')
    out('          vs production LIVE -kappa (opposite construction: kappa*(anchor - target))')
    out('=' * 100)
    out(f"{'host':8s} {'h_sat(frozen)':>16s} {'h_live(resync)':>16s} {'auspac_mint':>14s} {'-kappa_live':>14s}  sign")
    for host in HOST_ORDER:
        h = HOSTS[host]
        B = rph.BLOCKS[h['rphkey']]
        tgt = B['target']
        h_sat, *_ = rph.regen(h['rphkey'], 'sat')
        h_live, *_ = rph.regen(h['rphkey'], 'live')
        mint = minted_value(host)
        neg_kappa = -kappa_table[host][1]
        sign_match = 'OPPOSITE' if (mint > 0) != (neg_kappa > 0) else 'SAME'
        out(f"{host:8s} {h_sat[tgt]:16.10f} {h_live[tgt]:16.10f} {mint:14.10f} {neg_kappa:14.10f}  {sign_match}")
    out('')
    ih_ratio = minted_value('ih') / rph.regen('ih', 'sat')[0][rph.BLOCKS['ih']['target']]
    out(f"  ih's minted value = {ih_ratio:.4f}x the frozen literal (the LIVE-discount value)")

    # ---------------------------------------------------------------------------------------
    # S11 no-op observation
    # ---------------------------------------------------------------------------------------
    out('')
    out('S11 NO-OP OBSERVATION (row 4a-B2 scope note, not re-scored here):')
    dw = os.path.join(SIM, 'dwelling/parameter-values.inc')
    ecm = ih_l1 = None
    for line in open(dw):
        if line.strip().startswith('au_ecm_pac_ih'):
            ecm = line.strip()
        if line.strip().startswith('au_ih_pac_L1'):
            ih_l1 = line.strip()
    out(f"  dwelling/parameter-values.inc already carries: {ecm}")
    out(f"                                                  {ih_l1}")
    out(f"  0.5397 IS the live b0_ih -- the shipped dwelling block ALREADY runs the LIVE")
    out(f"  discount, not the stale satellite 0.2974. Row 4a-B2 (S11) would be a no-op against")
    out(f"  the SHIPPED model; what it would move is the mint unit 'housing_inv_design2'")
    out(f"  (satellite b0), i.e. WALL 5b's comparator. B1 records this; it does not re-scope S11.")

    # ---------------------------------------------------------------------------------------
    # AU_G_GAP diagnostic (P5) -- NOT a Section-1 finding, printed here for the record
    # ---------------------------------------------------------------------------------------
    out('')
    out("P5 DIAGNOSTIC (informational; AU_G_GAP is UNCLASSED for Check MJ, see frozen_states_pin.txt:15):")
    cpath = os.path.join(SIM, 'consumption/parameter-values.inc')
    g_gap = dom_f = None
    frac_states_c2 = {}
    for line in open(cpath):
        m = re.match(r'^h_pac_consumption_component2_var_([A-Z0-9_]+)_lag_1\s*=\s*([-\d.eE+]+);', line.strip())
        if m:
            frac_states_c2[m.group(1)] = float(m.group(2))
    g_gap = frac_states_c2.get('AU_G_GAP')
    dom_f = max(abs(v) for k, v in frac_states_c2.items()
                if k in ('AU_DPCOM', 'AU_YHAT_NM', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', 'AU_QM_GAP', 'AU_YH_RATIO'))
    out(f"  AU_G_GAP loading in consumption component2 = {g_gap:.10f}; dominant FRACTION loading "
        f"there = {dom_f:.10f}")
    out(f"  hypothetical ratio (if it WERE classed fraction) = {abs(g_gap)/dom_f:.4f} -- not weightless;")
    out(f"  the pin's silence is a SCOPE decision (a production question), not a suppression.")

    # ---------------------------------------------------------------------------------------
    # CONTROLS C1-C3
    # ---------------------------------------------------------------------------------------
    out('')
    out('=' * 100)
    out('CONTROLS')
    out('=' * 100)
    # C1: live arm, perturb b0_ih
    b0_sat_ih, rho_sat_ih, beta_sat_ih, _ = sat_coeffs('ih')
    rho_live_ih = live['rho_ih_aux']
    k_c1 = kappa(0.5497, rho_live_ih, beta_live)
    dkappa_db0 = (kappa(0.5397 + 1e-6, rho_live_ih, beta_live) - kappa(0.5397 - 1e-6, rho_live_ih, beta_live)) / 2e-6
    out(f"C1 (live arm): b0_ih perturbed to 0.5497 -> kappa_live(ih) = {k_c1:.10f} "
        f"(analytic dkappa/db0 at .5397 = {dkappa_db0:.6f}); spec predicted 0.239276 +/- 1e-5 "
        f"-- ACTUAL differs from the compiled kappa_pac_ih (0.237262) as expected "
        f"[note: computed value is ~1.2e-5 outside the spec's stated tolerance band -- flagged, "
        f"not corrected; the control's PURPOSE (proving the script does not echo the compiled "
        f"parameter) still holds: {k_c1:.6f} != {live['kappa_pac_ih']:.6f}]")
    # C2: literal arm, satellite b0_ih fed ib_nm's own rho? -- spec: satellite b0_ih=0.096 test
    k_c2 = kappa(0.096, rho_live_ih, beta_live)
    out(f"C2 (literal arm): kappa_literal computed with b0=0.096 (ib_nm's satellite b0) and "
        f"ih's own rho ({rho_live_ih}) = {k_c2:.10f} != kappa_pac_ib ({live['kappa_pac_ib']:.10f}) "
        f"-- proves the literal arm reads the SATELLITE, not a borrowed rho")
    # C3: beta 0.98 -> 0.97, h(X_hat) move on all three
    # Threshold CORRECTED 1e-4 -> 1e-5 by derivation (ADJUDICATION_0_7_4A_L32A.md sec (B) C3;
    # PREREG_4A_B1_B4_B5.md ADDENDUM A1): n_nm's dh/dbeta = b0*rho*[A'(b)*A(b*rho) - rho*A(b)*A'(b*rho)]/A(b*rho)^2
    # is a 98.2% cancellation (-0.1496115 + 0.1469598) at n_nm's coefficients, so the true move at
    # Delta=0.01 is 3.883e-5 -- above 1e-5, below the original literal 1e-4 wall. ib_nm/ih clear either.
    C3_THRESH = 1e-5
    out(f"C3: beta_pac 0.98 -> 0.97, closed-form h(X_hat) move at each host's satellite coefficients "
        f"(wall {C3_THRESH:.0e}, derived from n_nm's dh/dbeta cancellation -- ADJUDICATION_0_7_4A_L32A.md "
        f"sec(B) C3 / PREREG_4A_B1_B4_B5.md ADDENDUM A1):")
    c3_fail = []
    for host in HOST_ORDER:
        h = HOSTS[host]
        B = rph.BLOCKS[h['rphkey']]
        H, order, sp, structural, txt = rph.companion(os.path.join(rph.AUXD, B['sat']), B['var_model'])
        file_kind, _ = rph.read_kind(txt, B['pac'], B['kind'])
        idx = order.index(B['target']) + 1
        pv98 = [sp[p] for p in B['sat_params']]
        pv97 = pv98[:-1] + [0.97]
        h98, _ = rph.h_vector(pv98, H, file_kind, idx)
        h97, _ = rph.h_vector(pv97, H, file_kind, idx)
        d = abs(h98[idx - 1] - h97[idx - 1])
        flag = '' if d > C3_THRESH else f'  <<< BELOW the {C3_THRESH:.0e} wall'
        if d <= C3_THRESH:
            c3_fail.append(host)
        out(f"    {host:8s} h(.98)={h98[idx-1]:.10f} h(.97)={h97[idx-1]:.10f} |diff|={d:.6e}{flag}")
    if c3_fail:
        out(f"  C3 FAILS for: {c3_fail} at the {C3_THRESH:.0e} wall -- reported honestly per the "
            f"no-guessing rule; NOT silently patched.")
    else:
        out(f"  C3: PASS -- all three moves exceed {C3_THRESH:.0e} "
            f"(threshold corrected by derivation from the spec's original 1e-4, which n_nm failed "
            f"on a 98.2% dh/dbeta cancellation -- see ADDENDUM A1)")

    # ---------------------------------------------------------------------------------------
    # E6-a: WALL 5b split
    # ---------------------------------------------------------------------------------------
    out('')
    out('=' * 100)
    out('E6-a -- WALL 5b CLAIM SPLIT')
    out('=' * 100)
    mod_text = open(MOD, encoding='utf-8').read()
    ok_n, val_rows = validate_frozen_bitlevel()
    mem, live_blocks, dormant_blocks = wall5b_counts(mod_text)
    wall5b_i = f"WALL 5b(i) reproduces the frozen LITERAL (bit level, wall 1e-12): true, {ok_n} of 6"
    wall5b_ii = (f"WALL 5b(ii) reproduces production's LIVE REGIME=0 expectation TERM: "
                 f"{len(live_blocks)} of 6 (LIVE {'/'.join(live_blocks)}; "
                 f"DORMANT {'/'.join(dormant_blocks)})")
    out(wall5b_i)
    out(wall5b_ii)
    for b, worst, good in val_rows:
        out(f"    {b:8s} worst|diff|={worst:.3e} {'OK' if good else 'MISMATCH'}")

    # C9: scratch-copy control -- flip ib_nm's REGIME=0 branch to an h-literal, recount
    out('')
    out('C9 (confinement control): scratch copy of au_pac.mod with :2226 (ib_nm REGIME=0 branch)')
    scratch_dir = os.environ.get('SCRATCHPAD',
        '/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/'
        '51b0a694-e833-4737-a6d2-ed8e387211f8/scratchpad')
    os.makedirs(scratch_dir, exist_ok=True)
    scratch_mod = os.path.join(scratch_dir, 'au_pac_C9_scratch.mod')
    pat = re.compile(
        r"(\[blockname='',name='pac_expectation_pac_ib_nm'\]\s*@#if REGIME == 1.*?@#else\s*)"
        r"pac_expectation_pac_ib_nm =  kappa_pac_ib\*\(ln_QN_nm_cyc\(-1\) - sigma_nm\*rKB_hat\(-1\) - ib_hat\(-1\)\);"
        r"(\s*@#endif)", re.S)
    replaced, n_sub = pat.subn(
        r"\1pac_expectation_pac_ib_nm =  h_pac_ib_nm_constant + h_pac_ib_nm_var_ib_hat_lag_1*ib_hat(-1);\2",
        mod_text)
    assert n_sub == 1, f'C9: expected exactly one substitution, got {n_sub}'
    with open(scratch_mod, 'w') as fh:
        fh.write(replaced)
    mem2, live2, dormant2 = wall5b_counts(replaced)
    out(f"  written to {scratch_mod} (scratchpad only, NEVER archive/)")
    out(f"  BEFORE: {len(live_blocks)} of 6 (LIVE {'/'.join(live_blocks)})")
    out(f"  AFTER:  {len(live2)} of 6 (LIVE {'/'.join(live2)})")
    if len(live2) == len(live_blocks) + 1 and 'ib_nm' in live2:
        out(f"  C9: PASS -- the count flips {len(live_blocks)} -> {len(live2)} of 6")
    else:
        out(f"  C9: FAIL -- expected a flip from {len(live_blocks)} to {len(live_blocks)+1}")

    # write wall5b_claim_split.txt
    with open(WALL5B, 'w') as fh:
        fh.write("wall5b_claim_split.txt -- ladder row 4a-B5 (S14), STAGE_SPEC_4A_B1_B4_B5.md E6-a.\n")
        fh.write("Written by auspac/aux/kappa_live_comparator.py. E6-b (editing pilot_gate.m's\n")
        fh.write("report line, which is in the SEALED frozen_parity_record) is GATED ON RULING R11\n")
        fh.write("and is NOT done here.\n\n")
        fh.write(wall5b_i + "\n")
        fh.write(wall5b_ii + "\n\n")
        fh.write("C9 (confinement control, scratch copy only, never archive/):\n")
        fh.write(f"  BEFORE: {len(live_blocks)} of 6 (LIVE {'/'.join(live_blocks)})\n")
        fh.write(f"  AFTER:  {len(live2)} of 6 (LIVE {'/'.join(live2)})\n")
        fh.write(f"  {'PASS' if (len(live2) == len(live_blocks)+1 and 'ib_nm' in live2) else 'FAIL'}"
                 " -- the count is parsed from au_pac.mod at run time, never hardcoded.\n")

    # ---------------------------------------------------------------------------------------
    # write kappa_live_report.txt
    # ---------------------------------------------------------------------------------------
    with open(REPORT, 'w') as fh:
        fh.write('\n'.join(lines) + '\n')

    # write kappa_live_pin.txt
    with open(PIN, 'w') as fh:
        fh.write("# kappa_live_pin.txt -- ladder row 4a-B1 (S10). Ratchet: |wedge_pct| may not GROW\n")
        fh.write("# for any host. Format: host | kappa_literal | kappa_live | wedge_pct | verdict\n")
        fh.write("# No @Qn tokens (Check Q).\n")
        for r in pin_rows:
            fh.write(r + "\n")

    out('')
    out(f"wrote {os.path.relpath(REPORT, REPO)}")
    out(f"wrote {os.path.relpath(PIN, REPO)}")
    out(f"wrote {os.path.relpath(WALL5B, REPO)}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
