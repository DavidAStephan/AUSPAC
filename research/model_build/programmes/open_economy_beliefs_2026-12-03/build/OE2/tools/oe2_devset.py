#!/usr/bin/env python3
"""oe2_devset.py -- PROGRAMME OB, ROW OE2 (register 1.-1238; specs/OE2_SPEC.md sections 2-4, 7 and 10). READS ONLY (writes its two outputs).

Turns the probe's estimates file into the Tier D DEV_SET strings of runs D1, D2 and D3, applying K1, K2, K3, rule M and K7 MECHANICALLY and
printing every decision beside its statistic. Nothing here chooses a value for its effect on a cell (K10): every value is a probe statistic.

  D1  the planted control: au_xnr_gamma doubled, with the LAUNCH-NEUTRAL constant (spec section 3).
  D2  the surviving elasticities (OE2.X, OE2.M; OE2.P only where its Tier D launch gap is under 0.5 %), launch-neutral constants, theta at 0.5895.
      Rule M3 CONDITIONAL on OE1: two variants, D2A = OE1's (c) pair alone, D2B = the pair plus the OE2 set.
  D3  always: D2's set (if any) + au_theta_feer at the live theta of that set (energy pass-through 1, oe2_theta.py) + au_feer_qm from row FQ's
      rule (--feer-qm, run OE2-FQ). K7's t is printed beside it; K7 gates adoption, not the read.
  W1  the apply_OE2.py arguments for the workspace pilot (the candidates; T only when K7 passes), and the same without P (the attribution repeat).

Fix round 2026-12-03 (build findings 1, 2; the main session's PROVISIONAL DECISION on OE1 S2d):
  - OE1's date: a `break_date = YYYYQn` line, else the dateA= token of OE1's DONE line (OE1_SPEC section 10). Never a default.
  - OE1's form (c) is adoptable provisionally only if its token says verdict=CANDIDATE and k10=PASS and OE1 printed no 'IDENTITY: STEP INSIDE THE
    WINDOW' line (OE1_WINDOW=report). Otherwise a CONDITIONAL_OE1 OE2.M is FOR_THE_PRINCIPAL (M_ADOPT): D2A / D2B still run as reads, but D3, FQ and
    the provisional W1 set leave M (and OE1's pair) out; the W1 set WITH M is printed as W1_ARGS_M for the principal and never run by the queue.
  - OE1's in-block date assert runs at OE2.M's slopes in a stacked W1 pilot; the probe's replica (I2c_lsdate / I3c_lsdate, control
    OE1_lsdate_imposed) decides M_DATE_ASSERT = HOLDS | ABORTS | VOID; ABORTS keeps M out of the provisional W1 set and D3 as above.
  - The launch-window means are written by the probe whatever the self-checks say, so D1 and D3 never depend on E1 / I1.

The launch-neutral constant: c_dev = c_record + sum over the changed slopes of (slope_record - slope_new) x (12-quarter launch-window mean of
that regressor), so the Tier D target equals the pilot's re-based target (auspac_baseline.m rebase mode 'T'); the regression's own constant is
printed beside it and goes to the pilot only.

Usage:  python3 oe2_devset.py [--estimates F] [--oe1 F] [--feer-qm W] [--env-out F] [--txt-out F]
        defaults: <programme>/evidence/OE2_P1_estimates.txt, <programme>/evidence/OE1_probe.txt, <programme>/evidence/OE2_devset.env / .txt
STOPS (exit 2) if the estimates file is incomplete, if OE1's file or its DONE line is absent, or if no break date can be read from it.
Last line of the text output: OE2 DEVSET: DONE
"""
import argparse, importlib.util, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROG = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
EV = os.path.join(PROG, 'evidence')
spec = importlib.util.spec_from_file_location('oe2_theta', os.path.join(HERE, 'oe2_theta.py')); TH = importlib.util.module_from_spec(spec); spec.loader.exec_module(TH)
Z = 1.96
OUT = []


def say(s=''):
    print(s); OUT.append(s)


def stop(msg):
    say(f'OE2 DEVSET: STOP -- {msg}'); flush(); sys.exit(2)


def flush():
    if ARGS.txt_out:
        open(ARGS.txt_out, 'w').write('\n'.join(OUT) + '\n')


def fmt(v):
    return '%.16g' % v


def kv(d):
    return ','.join(f'{k}={fmt(v)}' for k, v in d.items())


def yes(b):
    return 'PASS' if b else 'FAIL'


def oe1_read(path):
    if not os.path.isfile(path):
        stop(f'OE1\'s probe output {path} is absent (OE2-P1 runs after OE1-P1; spec section 9)')
    tx = open(path).read()
    done = [ln for ln in tx.splitlines() if ln.startswith('OE1 PROBE: DONE')]
    if not done:
        stop(f'{path} carries no "OE1 PROBE: DONE" line: an incomplete artefact is not a measurement')
    last = done[-1]; tok = dict(re.findall(r'(\w+)=(\S+)', last))
    m = re.search(r'(?m)^break_date\s*=\s*(\d{4}Q[1-4])\s*$', tx)
    date, src = (m.group(1), 'the break_date line') if m else (tok.get('dateA'), 'the dateA token of the DONE line (OE1_SPEC section 10)')
    if not date or not re.fullmatch(r'\d{4}Q[1-4]', date):
        stop(f'{path}: no break_date line and no dateA token (no default date, spec section 4 I2)')
    pair = tok.get('pairA')
    # PROVISIONAL DECISION (main session 2026-12-03, OE1 S2d): OE1-P1 runs with OE1_WINDOW=report; a date of OE1's set inside the launch window makes
    # K10 FIRE and sends OE1's form (c) to the principal, NOT adopted provisionally. Read here from the token (verdict=, k10=) AND from the probe's own
    # 'IDENTITY: STEP INSIDE THE WINDOW' line, so the rule holds even if OE1's K10 does not yet count the window.
    inwin = re.search(r'(?m)^IDENTITY: STEP INSIDE THE WINDOW.*$', tx)
    why = []
    if tok.get('verdict') != 'CANDIDATE':
        why.append(f'OE1 verdict={tok.get("verdict")}')
    if tok.get('k10') == 'FIRES':
        why.append('OE1 K10 FIRES')
    if inwin:
        why.append('OE1 printed "' + inwin.group(0).strip()[:90] + '" (OE1_WINDOW=report)')
    return dict(form=tok.get('form'), verdict=tok.get('verdict'), k10=tok.get('k10'), date=date, src=src, pairA=pair, line=last,
                adoptable=(tok.get('form') == 'c' and not why), why='; '.join(why))


def main():
    E, SC = TH.read_estimates(ARGS.estimates)
    I0 = TH.live_inputs(ARGS.root)
    P = TH.params(os.path.join(ARGS.root, 'auspac', 'aux', 'auspac_model_object.json'))
    say(f'OE2 DEVSET  estimates {ARGS.estimates}')
    say('self-checks: ' + ', '.join(f'{k} {SC.get(k, "ABSENT")}' for k in ('E1', 'I1', 'OE1_date', 'T1')))
    oe1 = oe1_read(ARGS.oe1)
    say(f'OE1: form={oe1["form"]} verdict={oe1["verdict"]} k10={oe1["k10"]} date {oe1["date"]} ({oe1["src"]}) pairA={oe1["pairA"]}; OE1 form (c) '
        + ('adoptable provisionally' if oe1['adoptable'] else f'NOT adoptable provisionally ({oe1["why"] or "form is not c"}): FOR THE PRINCIPAL'))
    if SC.get('OE1_date') == 'PASS' and E.get('OE1_break_date') not in (None, oe1['date']):
        stop(f'the probe read the break date {E.get("OE1_break_date")}, OE1\'s file now says {oe1["date"]}: re-run OE2-P1')
    env = {}

    # ------------------------------------------------------------------ D1: the planted control
    g_rec, c_rec, tau_rec = P['au_xnr_gamma'], P['au_exp_tar_const'], P['au_xnr_tau']
    if 'win12_AU_RER_PQ_GAP' not in E:
        stop('the estimates file carries no export launch window (E1 self-check FAILED?): D1 cannot be built')
    g1 = 2 * g_rec; c1 = c_rec + (g_rec - g1) * E['win12_AU_RER_PQ_GAP']
    D1 = {'au_xnr_gamma': g1, 'au_exp_tar_const': c1}
    say(f'D1 planted control: au_xnr_gamma {fmt(g_rec)} -> {fmt(g1)}; launch-neutral au_exp_tar_const {fmt(c_rec)} -> {fmt(c1)} '
        f'(window mean of AU_RER_PQ_GAP {E["win12_AU_RER_PQ_GAP"]:+.6f})')
    env['D1'] = kv(D1)

    # ------------------------------------------------------------------ OE2.X
    say(); say('--- OE2.X: the non-resource export elasticity (dynamic OLS, E4) ---')
    xk1 = SC.get('E1') == 'PASS'
    x = dict(K1=xk1)
    if xk1:
        x['K2'] = E['E4_gamma'] > 0 and abs(E['E4_gamma_t0']) >= Z
        x['differs'] = abs(E['E4_gamma_t_rec']) >= Z
        x['K3'] = E['E5_E1_reject'] == 1
        x['tau'] = abs(E['E4_tau_t']) >= Z
        say(f'  K1 E1 self-check {yes(xk1)}; K2 gamma_DOLS {E["E4_gamma"]:+.4f} t {E["E4_gamma_t0"]:.2f} {yes(x["K2"])}; '
            f'differs from {g_rec:.6f} at 1.96: t {E["E4_gamma_t_rec"]:+.2f} {yes(x["differs"])}; K3 E5 on E1\'s residual ADF {E["E5_E1_adf"]:.2f} '
            f'against 5 % {E["E5_E1_cv5"]:.2f} {yes(x["K3"])}; the block\'s trend assert |t| {abs(E["E4_tau_t"]):.2f} {yes(x["tau"])}')
    else:
        say('  K1 E1 self-check FAILED: no OE2.X candidate')
    X_ok = all(x.values())
    say(f'  OE2.X CANDIDATE: {"YES" if X_ok else "NO"}')
    Xset = {}
    if X_ok:
        gn, tn = E['E4_gamma'], E['E4_tau']
        cdev = c_rec + (g_rec - gn) * E['win12_AU_RER_PQ_GAP'] + (tau_rec - tn) * E['win12_AU_XNR_TR']
        Xset = {'au_xnr_gamma': gn, 'au_xnr_tau': tn, 'au_exp_tar_const': cdev}
        say(f'  values: gamma {fmt(gn)}, tau {fmt(tn)}; Tier D launch-neutral constant {fmt(cdev)} (the DOLS constant {fmt(E["E4_c"])} goes to the pilot only)')

    # ------------------------------------------------------------------ OE2.M, rule M
    say(); say('--- OE2.M: the two import price elasticities (I2 / I3), rule M ---')
    Mset, M_mode, M_form, M_comp = {}, 'NONE', None, False
    if SC.get('I1') != 'PASS':
        say('  K1 I1 self-check FAILED: no OE2.M candidate')
    else:
        forms = ['s'] + (['c'] if SC.get('OE1_date') == 'PASS' and 'I2c_bne' in E else [])
        if forms == ['s']:
            say('  form (c) VOID (no OE1 date in the probe): M1 is read on form (s) only and M3 can take (s) only')
        pat, raw, m1, comp = {}, {}, {}, {}
        for f in forms:
            bne, tne, be, te = E[f'I2{f}_bne'], E[f'I2{f}_bne_t0'], E[f'I2{f}_be'], E[f'I2{f}_be_t0']
            raw[f] = (bne < 0, abs(tne) >= Z, be < 0, abs(te) >= Z)
            comp[f] = not (be < 0 and abs(te) >= Z)              # I3: energy slope insignificant or positive -> the composite is the candidate
            # M1's comparison is on the slopes M1 reads: the non-energy slope, and the energy slope or (when it routes there) the composite
            pat[f] = (bne < 0, abs(tne) >= Z, 'composite' if comp[f] else 'two slopes',
                      (E[f'I3{f}_bc'] < 0, abs(E[f'I3{f}_bc_t0']) >= Z) if comp[f] else (be < 0, abs(te) >= Z))
            if comp[f]:
                bc, tc = E[f'I3{f}_bc'], E[f'I3{f}_bc_t0']; m1[f] = bne < 0 and abs(tne) >= Z and bc < 0 and abs(tc) >= Z
                say(f'  form ({f}): non-energy {bne:+.4f} (t {tne:.2f}), energy {be:+.4f} (t {te:.2f}) -> energy slope insignificant or positive: the COMPOSITE '
                    f'(I3) slope {bc:+.4f} (t {tc:.2f}); M1 {yes(m1[f])}')
            else:
                m1[f] = bne < 0 and abs(tne) >= Z
                say(f'  form ({f}): non-energy {bne:+.4f} (t {tne:.2f}), energy {be:+.4f} (t {te:.2f}) -> two slopes; M1 {yes(m1[f])}')
        same = len(set(pat.values())) == 1
        if len(forms) == 2:
            say(f'  M1 sign and significance of the slopes M1 reads, the same in both forms: {yes(same)}' + ('' if same else ' -> the price slope is absorbing the import-share shift: NO candidate'))
            if same and raw['s'] != raw['c']:
                say(f'  M1 NOTE (disclosed, not a kill by this reading): the raw energy slope differs between the forms (s: negative {raw["s"][2]}, |t|>=1.96 {raw["s"][3]}; '
                    f'c: negative {raw["c"][2]}, |t|>=1.96 {raw["c"][3]}) while both route to the same slope set')
        if all(m1.values()) and same:
            def rej(f):
                k = f'I4{f}3' if comp[f] else f'I4{f}'
                return E[f'{k}_reject'] == 1, f'{k} ADF {E[f"{k}_adf"]:.2f} against 5 % {E[f"{k}_cv5"]:.2f}'
            rs, ts = rej('s'); say(f'  M2/M3 form (s): {ts}: {"REJECTS" if rs else "does not reject"}')
            if rs:
                M_mode, M_form = 'INDEPENDENT', 's'
            elif 'c' in forms:
                rc, tc_ = rej('c'); say(f'  M2/M3 form (c): {tc_}: {"REJECTS" if rc else "does not reject"}')
                if rc:
                    if oe1['form'] == 'c' and oe1['pairA']:
                        M_mode, M_form = 'CONDITIONAL_OE1', 'c'
                    else:
                        say(f'  form (c) qualifies but OE1\'s probe carries form={oe1["form"]} pairA={oe1["pairA"]}: the conditional candidate has no OE1 partner: NO candidate')
            if E.get('I4r_adf') is not None:
                say(f'  robustness (2019Q4, reported only): non-energy {E["I2r_bne"]:+.4f} (t {E["I2r_bne_t0"]:.2f}), energy {E["I2r_be"]:+.4f} (t {E["I2r_be_t0"]:.2f}); '
                    f'a sign change against the primary sample is disclosed')
        if M_form:
            f = M_form; M_comp = comp[f]
            if M_comp:
                w = E['rec_au_wm_ne']; b = E[f'I3{f}_bc']; gne, ge, creg = b * w, b * (1 - w), E[f'I3{f}_const']
            else:
                gne, ge, creg = E[f'I2{f}_bne'], E[f'I2{f}_be'], E[f'I2{f}_const']
            gne_r, ge_r, ci_r = P['au_gamma_m_ne_w'], P['au_gamma_m_e_w'], P['au_imp_tar_const']
            cdev = ci_r + (gne_r - gne) * E['win12_AU_RPM_NE_GAP'] + (ge_r - ge) * E['win12_AU_RPM_E_GAP']
            Mset = {'au_gamma_m_ne_w': gne, 'au_gamma_m_e_w': ge, 'au_imp_tar_const': cdev}
            say(f'  values (form {f}, {"composite" if M_comp else "two slopes"}): au_gamma_m_ne_w {fmt(gne)} (record {fmt(gne_r)}), au_gamma_m_e_w {fmt(ge)} '
                f'(record {fmt(ge_r)}); Tier D launch-neutral constant {fmt(cdev)} (the regression constant {fmt(creg)} goes to the pilot only)')
            if M_comp:
                say(f'  t against the carried values (provenance change, K2): composite slope {E[f"I3{f}_bc_trec"]:+.2f} against the reference non-energy elasticity')
            else:
                say(f'  t against the carried values (provenance change, K2): non-energy {E[f"I2{f}_bne_trec"]:+.2f}, energy {E[f"I2{f}_be_trec"]:+.2f}')
    if M_mode == 'CONDITIONAL_OE1':
        # fix round 2026-12-03 (build finding 1): stacked in the W1 pilot, OE1's in-block date assert re-searches the step date AT OE2.M's slopes
        # (imports.m sets them before PASS 1). The probe replicates that assert; its control is the same search at the imposed slopes.
        k = 'I3c_lsdate' if M_comp else 'I2c_lsdate'; ctl = E.get('OE1_lsdate_imposed'); got = E.get(k)
        if ctl != oe1['date'] or got is None:
            M_DATE = 'VOID'
            say(f'  OE1 date assert pre-read VOID: the replica at the imposed slopes gives {ctl} against OE1\'s {oe1["date"]} (or {k} is absent): '
                f'a W1 pilot with M in form (c) may abort at OE1\'s assert; grep its log for "least-squares step date"')
        else:
            M_DATE = 'HOLDS' if got == oe1['date'] else 'ABORTS'
            say(f'  OE1 date assert at OE2.M\'s slopes ({k}): least-squares date {got} against OE1\'s {oe1["date"]} (control at the imposed slopes {ctl}): {M_DATE}'
                + (' -- a W1 pilot stacking OE1 (c) with these slopes ABORTS at that assert: M is kept out of W1, FOR THE PRINCIPAL' if M_DATE == 'ABORTS' else ''))
        M_ADOPT = 'PROVISIONAL_WITH_OE1' if oe1['adoptable'] else 'FOR_THE_PRINCIPAL'
        say(f'  OE2.M ADOPTION: {M_ADOPT} (rule M3: falls with OE1\'s form (c); '
            + ('OE1 (c) is adoptable provisionally)' if oe1['adoptable'] else f'OE1 (c) is FOR THE PRINCIPAL, provisional decision S2d: {oe1["why"]}); D2A / D2B still run as reads'))
    elif M_mode == 'INDEPENDENT':
        M_ADOPT, M_DATE = 'PROVISIONAL', 'NA'
    else:
        M_ADOPT, M_DATE = 'NONE', 'NA'
    say(f'  OE2.M CANDIDATE: {M_mode}')

    # ------------------------------------------------------------------ OE2.P
    say(); say('--- OE2.P: the long-run pass-through into the non-energy import deflator (T2 / T4 form p) ---')
    P_ok, P_tierd, Pset = False, False, {}
    if SC.get('T1') != 'PASS' or 'T2_b' not in E:
        say('  K1 T1 self-check FAILED: no OE2.P candidate')
    else:
        b, tb = E['T2_b'], E['T2_b_t0']
        k2 = 0 < b <= 1 and abs(tb) >= Z; k3 = E['T4p_reject'] == 1; t3 = E['T3_pmne_ecm'] > 0 and abs(E['T3_pmne_ecm_t']) >= Z
        P_ok = k2 and k3 and t3
        say(f'  K2 b {b:+.4f} in (0, 1] with |t| {abs(tb):.2f}: {yes(k2)}; K3 T4 form (p) ADF {E["T4p_adf"]:.2f} against 5 % {E["T4p_cv5"]:.2f}: {yes(k3)} '
            f'(form (n) {E["T4n_adf"]:.2f} against {E["T4n_cv5"]:.2f}, a read); T3 ecm {E["T3_pmne_ecm"]:+.4f} (t {E["T3_pmne_ecm_t"]:.2f}): {yes(t3)}; '
            f't against the carried {E["rec_pt_ne"]:.2f}: {E["T2_b_trec"]:+.2f} (reported)')
        if P_ok:
            gap = E['T2_launch_gap_pct']; P_tierd = abs(gap) < 0.5
            say(f'  Tier D launch gap {gap:+.3f} %: {"under 0.5 %, read at Tier D in D2" if P_tierd else "0.5 % or more: NOT read at Tier D, the workspace pilot (W1) only"}')
            if P_tierd:
                Pset = {'au_pmne_w': 1 - b}
    say(f'  OE2.P CANDIDATE: {"YES" if P_ok else "NO"}{" (Tier D)" if P_tierd else (" (W1 only)" if P_ok else "")}')

    # ------------------------------------------------------------------ D2, theta, D3, W1
    say(); say('--- the runs ---')
    if Pset and not (Xset or Mset):   # spec section 9: D2 runs ONLY if P1 leaves OE2.X or OE2.M; OE2.P alone is read in the workspace pilot
        say('OE2.P alone (no OE2.X / OE2.M): D2 does not run; OE2.P is read in W1'); Pset = {}
    oe2set = {**Xset, **Mset, **Pset}
    moves = set(k for k, s in (('X', Xset), ('M', Mset), ('P', Pset)) if s)
    D2, D2A, D2B, FQSET = '', '', '', ''
    if M_mode == 'CONDITIONAL_OE1':
        sp, lg = oe1['pairA'].split(',')
        pairset = {'au_ecm_pac_m': float(sp), 'au_m_pac_L1': float(lg)}
        D2A, D2B = kv(pairset), kv({**pairset, **oe2set}); FQSET = D2B; mode = 'CONDITIONAL_OE1'
        say(f'D2 (CONDITIONAL on OE1, two variants; after OE1-T1): D2A = {D2A}')
        say(f'                                                   D2B = {D2B}')
    elif oe2set:
        D2 = kv(oe2set); FQSET = D2; mode = 'INDEPENDENT'
        say(f'D2 (INDEPENDENT): {D2}')
    else:
        mode = 'NONE'; say('D2: NOT RUN -- no OE2.X or OE2.M candidate and no Tier D OE2.P')
    r = TH.set_inputs(I0, E, moves, M_form, M_comp)
    k7 = abs(r['t']) >= Z; k8 = r['den'] > 0 and 0.1 < r['theta'] < 3
    say(f'theta for the D2 set ({"+".join(sorted(moves)) or "no elasticity moves"}; energy pass-through 1): {r["theta"]:.10f}, denominator {r["den"]:.6f}, '
        f'delta-method s.e. {r["se"]:.4f}, t against {TH.REF_THETA:.10f}: {r["t"]:+.2f} -> K7 {yes(k7)} (gates adoption, not the read); K8 {yes(k8)}')
    if not k8:
        stop('K8: feer_theta\'s asserts fail for the D2 set')
    # D3 (and FQ before it) reads the set that CAN land provisionally. When OE2.M is out of it (provisional decision S2d: OE1 (c) FOR THE PRINCIPAL;
    # or OE1's date assert ABORTS at its slopes), D3 sits on D2's set less M and less OE1's pair, at THAT set's theta; D2A / D2B stay as reads.
    m_out = M_mode != 'NONE' and (M_ADOPT == 'FOR_THE_PRINCIPAL' or M_DATE == 'ABORTS')
    if m_out:
        d3moves = moves - {'M'}; d3base = kv({**Xset, **Pset}); r3 = TH.set_inputs(I0, E, d3moves, None, False)
        k7 = abs(r3['t']) >= Z
        if not (r3['den'] > 0 and 0.1 < r3['theta'] < 3):
            stop('K8: feer_theta\'s asserts fail for the D3 set')
        say(f'theta for the D3 set (OE2.M out: {"+".join(sorted(d3moves)) or "no elasticity moves"}): {r3["theta"]:.10f}, t {r3["t"]:+.2f} -> K7 {yes(k7)}; '
            f'the D2 set\'s theta above is the principal\'s (D3 on it is not run)')
    else:
        d3base, r3 = (D2B if mode == 'CONDITIONAL_OE1' else D2), r
    FQSET = d3base
    env.update(D2MODE=mode, D2=D2, D2A=D2A, D2B=D2B, FQSET=FQSET, TH=fmt(r3['theta']), THETA_T='%.4f' % r3['t'], K7=yes(k7))
    if ARGS.feer_qm is not None:
        D3 = (d3base + ',' if d3base else '') + f'au_theta_feer={fmt(r3["theta"])},au_feer_qm={fmt(ARGS.feer_qm)}'
        env['D3'] = D3; say(f'D3: {D3}   (K7 t {r3["t"]:+.2f})')
    else:
        say('D3: needs --feer-qm (run OE2-FQ first); the theta it will carry is TH above')
    rows = [k for k, ok in (('X', X_ok), ('M', bool(M_form)), ('P', P_ok)) if ok]
    P_all = {'au_pmne_w': 1 - E['T2_b']} if P_ok else {}
    pair_w1 = {}
    if M_mode == 'CONDITIONAL_OE1':
        sp, lg = oe1['pairA'].split(','); pair_w1 = {'au_ecm_pac_m': float(sp), 'au_m_pac_L1': float(lg)}

    def w1(rws, suffix):
        """the apply_OE2.py arguments of a W1 set, its theta / K7, and its Tier D-equivalent set for row FQ's rule (run by oe2_w1.sh before the pilot;
        au_pmne_w enters that FQ read at its level even where its Tier D launch gap is large: the FQ arm is a shocked-minus-no-shock read, disclosed)"""
        th = TH.set_inputs(I0, E, set(rws), M_form, M_comp); k7_ = abs(th['t']) >= Z
        a = ['--rows', ','.join(rws + (['T'] if k7_ else []))]
        if 'M' in rws:
            a += ['--m-form', M_form] + (['--m-composite'] if M_comp else []) + (['--m-break', oe1['date']] if M_form == 'c' else [])
        if k7_:
            a += ['--feer-qm', '__FQ_WEIGHT__']
        fq = {**(pair_w1 if 'M' in rws else {}), **(Xset if 'X' in rws else {}), **(Mset if 'M' in rws else {}), **(P_all if 'P' in rws else {})}
        env['W1_ARGS' + suffix] = ' '.join(a); env['W1_THETA' + suffix] = fmt(th['theta']); env['W1_K7' + suffix] = yes(k7_); env['W1_FQSET' + suffix] = kv(fq)
        say(f'W1{suffix} candidates {",".join(rws) or "none"} (theta of that set {th["theta"]:.6f}, K7 t {th["t"]:+.2f} {yes(k7_)}): apply_OE2.py <root> {env["W1_ARGS" + suffix]}'
            + ('   (__FQ_WEIGHT__: oe2_w1.sh runs row FQ\'s rule at that theta first)' if k7_ else ''))
        return k7_
    env.update(M_ADOPT=M_ADOPT, M_DATE_ASSERT=M_DATE)
    m_out = m_out and 'M' in rows
    rows_all = list(rows)
    if m_out:   # provisional decision S2d / the OE1 date assert: M is not in the provisional W1 set; its W1 is printed FOR THE PRINCIPAL (W1_ARGS_M)
        rows = [r_ for r_ in rows if r_ != 'M']
        say(f'W1: OE2.M is kept OUT of the provisional W1 set ({"OE1 (c) FOR THE PRINCIPAL" if M_ADOPT == "FOR_THE_PRINCIPAL" else ""}'
            f'{"; " if M_ADOPT == "FOR_THE_PRINCIPAL" and M_DATE == "ABORTS" else ""}{"OE1 date assert ABORTS at its slopes" if M_DATE == "ABORTS" else ""})')
    env['W1_HAS_P'] = '1' if 'P' in rows else '0'
    env['W1_ARGS_M'] = ''
    k7_w1 = abs(TH.set_inputs(I0, E, set(rows), M_form, M_comp)['t']) >= Z   # the W1 set's own K7 (T joins W1 only through it)
    if rows or k7_w1:
        w1(rows, '')
        if 'P' in rows and len(rows) > 1:
            w1([r_ for r_ in rows if r_ != 'P'], '_NOP')
        say('   W1 runs ONLY for a set that passed its Tier D runs, or that holds OE2.P (no Tier D read); the main session decides on D2/D3/Q4.')
    else:
        env['W1_ARGS'] = ''; say('W1: no candidate')
    if m_out:
        w1(rows_all, '_M'); say('   W1_M (with OE2.M, stacked on OE1 (c)): FOR THE PRINCIPAL; the queue never runs it')
    with open(ARGS.env_out, 'w') as fh:
        for k, v in env.items():
            assert "'" not in str(v), f'env value {k} carries a quote'
            fh.write(f"{k}='{v}'\n")
    say(f'env file: {ARGS.env_out}')
    say('OE2 DEVSET: DONE'); flush()


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description='OE2 DEV_SET strings from the probe (reads only)')
    ap.add_argument('--estimates', default=os.path.join(EV, 'OE2_P1_estimates.txt'))
    ap.add_argument('--oe1', default=os.path.join(EV, 'OE1_probe.txt'))
    ap.add_argument('--feer-qm', type=float, default=None)
    ap.add_argument('--env-out', default=os.path.join(EV, 'OE2_devset.env'))
    ap.add_argument('--txt-out', default=os.path.join(EV, 'OE2_devset.txt'))
    ap.add_argument('--root', default=TH.REPO)
    ARGS = ap.parse_args()
    main()
