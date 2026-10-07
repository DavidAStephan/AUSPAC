#!/usr/bin/env python3
"""check_equivalence.py -- CHECK Z: the equivalence ratchet (driver NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md
§1 criterion 1; rule research/model_build/dd_twin_port/dd_twin_irf_equiv_2026-08-24/DECISION_RULE_P51.md).

WHAT IT CHECKS
  S1  the report TOKEN is reproduced from equivalence_legs.csv (a token nobody can recompute is prose)
  S2  every ATTRIBUTED leg cites a ledger entry whose status licenses attribution
        (RATIFIED for PD-*, PORT for unported:*); a leg citing anything else FAILS
  S3  THE RATCHETS, against equivalence_pin.txt:
        DEFECT      every DEFECT leg must be pinned with a verdict; an unpinned DEFECT FAILS;
                    a pinned OPEN DEFECT keeps the guard FAILING (the driver ratchets DEFECT at ZERO --
                    the only way to a PASS is a mapping fix or a ruled adjudication naming its rule)
        UNPORTED    each block's ATTRIBUTED(unported:blk) count must not RISE above its pin
                    (monotone downward as the ports land -- driver §0's ratchet)
        TOTALGAP    DEFECT + ATTRIBUTED-UNPORTED must not RISE (register §1.-167). This is the
                    quantity the DONE criterion names, and unlike the per-block counts it is
                    monotone: a leg moving DEFECT -> ATTRIBUTED(unported) is an improvement that
                    RAISES a per-block count while leaving the sum unchanged.
  S7  row 0.7's KNIFE-EDGE guard: every FRAGILE-pinned leg (equivalence_pin.txt) still exists in
        biphasic_legs.csv and its ACTIVE/DORMANT word matches live ratio >= 0.95; any unpinned
        leg newly crossing 0.95 FAILS. PRINTED, never verdict-changing -- a crossing is still a
        real TOTALGAP/INSIDE move, re-pinned like any other (R8's precedent, applied to a 2nd class).
  Controls (--controls): three synthetic cases that must produce the stated verdicts:
        C1 a planted DEFECT row not in the pin -> FAIL ; C2 a leg citing a RATIFIED entry -> no failure ;
        C3 a leg citing an entry whose status is neither RATIFIED nor PORT -> FAIL.

Judge only by the final line: 'CHECK Z: PASS' / 'CHECK Z: FAIL'.
"""
import csv, os, re, sys, io

HERE   = os.path.dirname(os.path.abspath(__file__))
ROOT   = os.path.dirname(HERE)
REPORT = os.path.join(ROOT, 'parity', 'equivalence_report.txt')
LEGS   = os.path.join(ROOT, 'parity', 'equivalence_legs.csv')
LEDGER = os.path.join(HERE, 'equivalence_ledger.txt')
PIN    = os.path.join(HERE, 'equivalence_pin.txt')
BIP    = os.path.join(ROOT, 'parity', 'biphasic_legs.csv')

def read_ledger(path):
    L = {}
    for line in open(path, encoding='utf-8'):
        t = line.strip()
        if not t or t.startswith('#'): continue
        p = [x.strip() for x in t.split('|')]
        assert len(p) == 8, 'equivalence_ledger.txt: bad row: ' + t
        L[p[0]] = dict(status=p[1], tiers=p[2], legs=p[3], shocks=p[4], cap=p[5], block=p[6], text=p[7])
    return L

def read_pin(path):
    pin = dict(defects={}, unported={}, totalgap=None, inside=None, regressions={}, fragile={})
    if not os.path.isfile(path): return pin
    for line in open(path, encoding='utf-8'):
        t = line.strip()
        if not t or t.startswith('#'): continue
        p = [x.strip() for x in t.split('|')]
        if p[0] == 'DEFECT':   pin['defects'][(p[1], p[2])] = (p[3], p[4] if len(p) > 4 else '')
        elif p[0] == 'UNPORTED': pin['unported'][p[1]] = int(p[2])
        elif p[0] == 'TOTALGAP': pin['totalgap'] = int(p[1])
        elif p[0] == 'INSIDE':   pin['inside'] = int(p[1])
        elif p[0] == 'REGRESSION': pin['regressions'][(p[1], p[2])] = (p[3], p[4] if len(p) > 4 else '')
        elif p[0] == 'FRAGILE': pin['fragile'][(p[1], p[2])] = (float(p[3]), p[4], p[5] if len(p) > 5 else '')
    return pin

def token_from_rows(rows):
    n = dict(inside=0, near=0, pd=0, up=0, null=0, defect=0); blocks = {}
    for r in rows:
        v = r['verdict']
        if v.startswith('INSIDE'): n['inside'] += 1
        elif v.startswith('ATTRIBUTED(PD'): n['pd'] += 1
        elif v.startswith('ATTRIBUTED(unported:'):
            n['up'] += 1; b = re.match(r'ATTRIBUTED\(unported:([^)]+)\)', v).group(1); blocks[b] = blocks.get(b, 0) + 1
        elif v.startswith('NULL'): n['null'] += 1
        elif v.startswith('DEFECT'): n['defect'] += 1
        if 'NEAR(chain)' in v: n['near'] += 1
    return n, blocks

def run(rows, ledger, pin, report_token, bip=None):
    fails = []; out = io.StringIO(); P = lambda *a: print(*a, file=out)
    n, blocks = token_from_rows(rows)
    # S1
    m = re.search(r'INSIDE (\d+); NEAR (\d+); ATTRIBUTED-LEDGER (\d+); ATTRIBUTED-UNPORTED (\d+) \[(.*?)\]; NULL (\d+); DEFECT (\d+)', report_token or '')
    if not m: fails.append('S1: no equivalence token in the report')
    else:
        got = tuple(int(m.group(i)) for i in (1,2,3,4,6,7))
        exp = (n['inside'], n['near'], n['pd'], n['up'], n['null'], n['defect'])
        P(f"  S1 token vs CSV: report {got} / recomputed {exp} : {'ok' if got == exp else 'MISMATCH'}")
        if got != exp: fails.append('S1: token does not reproduce from equivalence_legs.csv')
    # S2
    bad = 0
    for r in rows:
        v = r['verdict']
        mm = re.match(r'ATTRIBUTED\((PD-[^)]+|unported:[^)]+)\)', v)
        if not mm: continue
        ref = mm.group(1)
        if ref.startswith('PD-'):
            e = ledger.get(ref)
            if e is None or e['status'] != 'RATIFIED':
                bad += 1; fails.append(f"S2: {r['shock']}/{r['leg']} cites {ref} which is {'absent' if e is None else e['status']}, not RATIFIED")
        else:
            blk = ref.split(':',1)[1]
            if not any(e['status'] == 'PORT' and e['block'] == blk for e in ledger.values()):
                bad += 1; fails.append(f"S2: {r['shock']}/{r['leg']} cites unported:{blk} with no PORT row for that block")
    P(f"  S2 attribution citations: {sum(1 for r in rows if r['verdict'].startswith('ATTRIBUTED'))} checked, {bad} illegitimate")
    # S3 defects
    open_n = 0
    for r in rows:
        if not r['verdict'].startswith('DEFECT'): continue
        key = (r['shock'], r['leg'])
        if key not in pin['defects']:
            fails.append(f"S3: UNPINNED DEFECT {key[0]}/{key[1]} -- adjudicate it in equivalence_pin.txt (OPEN, or a rule that fixes it)")
        else:
            verdict, rule = pin['defects'][key]
            if verdict == 'OPEN':
                open_n += 1; fails.append(f"S3: OPEN DEFECT {key[0]}/{key[1]} -- the ratchet is at ZERO; fix or rule it")
            elif verdict == 'MAPPING-FIX-QUEUED':
                if not rule or not os.path.isfile(os.path.join(os.path.dirname(ROOT), rule)):
                    fails.append(f"S3: {key[0]}/{key[1]} is MAPPING-FIX-QUEUED but names no existing rule file ({rule})")
            elif verdict != 'RULED':
                fails.append(f"S3: {key[0]}/{key[1]} has unknown pin verdict {verdict}")
    for key in pin['defects']:
        if not any((r['shock'], r['leg']) == key and r['verdict'].startswith('DEFECT') for r in rows):
            P(f"  S3 note: pinned DEFECT {key[0]}/{key[1]} no longer appears -- retire its pin line")
    P(f"  S3 DEFECT ratchet (at ZERO): {n['defect']} DEFECT leg(s), {open_n} OPEN")
    # S3 unported
    for b, c in blocks.items():
        if b in pin['unported'] and c > pin['unported'][b]:
            fails.append(f"S3: unported:{b} ROSE {pin['unported'][b]} -> {c} (the ratchet is monotone downward)")
        elif b not in pin['unported']:
            fails.append(f"S3: unported:{b} = {c} is not pinned -- pin it (a new block on the ratchet must be introduced deliberately)")
    P(f"  S3 UNPORTED ratchet: " + ', '.join(f"{b} {c}" for b, c in sorted(blocks.items())))
    # S4 THE TOTAL GAP -- the quantity that is actually monotone (register §1.-167).
    # A leg moving DEFECT -> ATTRIBUTED(unported) is an IMPROVEMENT (its sign was paid) and yet
    # it RAISES a per-block unported count, so the per-block ratchet alone reports progress as
    # regression. Their SUM does not: it falls only when a leg reaches INSIDE or a RATIFIED
    # entry, and it RISES when a stale ledger excuse is removed -- which is correct, and is what
    # R4 (§1.-156) did. This is the ratchet the driver's DONE criterion actually names
    # (DEFECT = 0 AND ATTRIBUTED-UNPORTED = 0).
    total = n['defect'] + n['up']
    if pin.get('totalgap') is None:
        fails.append(f"S4: TOTALGAP = {total} is not pinned -- pin it (DEFECT + ATTRIBUTED-UNPORTED)")
    elif total > pin['totalgap']:
        fails.append(f"S4: TOTALGAP ROSE {pin['totalgap']} -> {total} (DEFECT {n['defect']} + UNPORTED {n['up']}); the ratchet is monotone downward")
    P(f"  S4 TOTAL GAP (DEFECT {n['defect']} + UNPORTED {n['up']}) = {total} against a pin of {pin.get('totalgap')}")
    # S5 THE INSIDE RATCHET -- added 2026-08-26 (register §1.-176) because TOTALGAP DID NOT FIRE
    # on a leg that LEFT the certificate band. TOTALGAP = DEFECT + UNPORTED is monotone in the
    # right direction but is NOT INJECTIVE: an INSIDE loss (+1) and an INSIDE gain (-1) in the
    # same pass cancel exactly, so a pass that churns five legs out of the band and five in reads
    # as NO CHANGE. That is precisely what M2 did (eps_i/consumption_pct out, eps_pibar_au/
    # unemployment_gap_pp in; TOTALGAP stayed 99 BY CANCELLATION). INSIDE is the quantity that
    # carries it, and it is monotone UPWARD -- a leg inside the band must never leave it silently.
    if pin.get('inside') is None:
        fails.append(f"S5: INSIDE = {n['inside']} is not pinned -- pin it (the band-membership ratchet)")
    elif n['inside'] < pin['inside']:
        fails.append(f"S5: INSIDE FELL {pin['inside']} -> {n['inside']} -- a leg LEFT the certificate band; the ratchet is monotone upward")
    P(f"  S5 INSIDE ratchet (monotone UPWARD): {n['inside']} against a pin of {pin.get('inside')}")
    # S6 the REGRESSION register -- printed, never suppressed, and it does NOT fail. A leg here
    # has already been adjudicated by the principal and re-pinned; S5 is what fires on the NEXT one.
    if pin.get('regressions'):
        P(f"  S6 REGRESSION register ({len(pin['regressions'])} standing, DISCLOSED not licensed):")
        for (sh, lg), (st, note) in sorted(pin['regressions'].items()):
            P(f"       {st:<6} {sh}/{lg} -- {note[:110]}")
    # S7 -- row 0.7's KNIFE-EDGE guard (informational; PREREG_0_7_KNIFE_EDGE_LABEL.md). A FRAGILE
    # line changes no verdict and no count -- TOTALGAP / INSIDE see a crossing as they see any
    # verdict move (R8's rule, equivalence_pin.txt:457-459, applied to a second class).
    frag = pin.get('fragile', {})
    bipd = bip or {}
    n_active = 0; n_dormant = 0; n_held = 0; n_crossed = 0
    for (sh, lg), (ratio_pin, sign_pin, note) in sorted(frag.items()):
        b = bipd.get((sh, lg))
        if b is None:
            fails.append(f"S7: FRAGILE pin {sh}/{lg} names a leg not in biphasic_legs.csv -- retire it")
            continue
        r = b['ratio']; is_finite = (r == r)
        rtxt = f"{r:.3f}" if is_finite else 'nan'
        should = 'ACTIVE' if (is_finite and r >= 0.95) else 'DORMANT'
        word = note.split()[0] if note else ''
        if word != should:
            fails.append(f"S7: FRAGILE {sh}/{lg} is marked {word} at live ratio {rtxt}")
        if word == 'ACTIVE': n_active += 1
        elif word == 'DORMANT': n_dormant += 1
        if word == 'ACTIVE':
            rep = b.get('reported')
            if rep is not None and rep > 0: new_sign = '+'
            elif rep is not None and rep < 0: new_sign = '-'
            else: new_sign = sign_pin
            if new_sign == sign_pin:
                n_held += 1
                P(f"  S7d {sh}/{lg}: HELD (sign {sign_pin}, ratio {rtxt})")
            else:
                n_crossed += 1
                P(f"  FRAGILE crossing, both lobes present, not a sign result -- {sh}/{lg} reported {sign_pin} -> {new_sign} at ratio {rtxt}; the TOTALGAP/INSIDE move it causes is REAL and must still be re-pinned with its reason (P51 unchanged; R8 precedent, equivalence_pin.txt:457-459).")
    new_findings = 0
    for (sh, lg), b in bipd.items():
        r = b['ratio']
        if b.get('biphasic') and (r == r) and r >= 0.95 and (sh, lg) not in frag:
            new_findings += 1
            fails.append(f"S7: unpinned KNIFE-EDGE leg {sh}/{lg} (ratio {r:.3f}) -- pin it (a new knife-edge leg enters deliberately)")
    P(f"  S7 FRAGILE (KNIFE-EDGE, informational): {len(frag)} pinned lines, {n_active} ACTIVE ({n_held} HELD, {n_crossed} crossed), {n_dormant} DORMANT, {new_findings} new findings")
    return fails, out.getvalue()

def load_rows(path):
    return list(csv.DictReader(open(path, encoding='utf-8')))

def load_bip(path):
    # row 0.7's S7 reads biphasic_legs.csv for the SAME auspac_lobe_ratio the harness already wrote;
    # an absent file prints a note rather than failing silently (E12: 'load bip ... else a printed note').
    bip = {}
    if not os.path.isfile(path):
        print('S7: biphasic_legs.csv not found')
        return bip
    for r in csv.DictReader(open(path, encoding='utf-8')):
        try: ratio = float(r.get('auspac_lobe_ratio', ''))
        except ValueError: ratio = float('nan')
        try: rep = float(r.get('reported', ''))
        except ValueError: rep = None
        bip[(r['shock'], r['leg'])] = dict(
            biphasic=(r.get('biphasic', '0').strip() in ('1', '1.0', 'True', 'true')),
            ratio=ratio, reported=rep)
    return bip

def report_token(path):
    if not os.path.isfile(path): return ''
    for line in open(path, encoding='utf-8'):
        if line.startswith('EQUIVALENCE ('): return line.strip()
    return ''

def controls(ledger, pin):
    ok = True
    base = [dict(shock='eps_c', leg='gdp_pct', verdict='INSIDE')]
    tok = lambda rows: 'EQUIVALENCE (DIAGNOSTIC): INSIDE %d; NEAR %d; ATTRIBUTED-LEDGER %d; ATTRIBUTED-UNPORTED %d [x]; NULL %d; DEFECT %d' % (
        lambda n: (n['inside'], n['near'], n['pd'], n['up'], n['null'], n['defect']))(token_from_rows(rows)[0])
    # C1 planted DEFECT, not pinned
    rows = base + [dict(shock='eps_zz', leg='planted_leg', verdict='DEFECT')]
    f, _ = run(rows, ledger, pin, tok(rows)); c1 = any('UNPINNED DEFECT eps_zz/planted_leg' in x for x in f)
    print(f"  C1 planted unpinned DEFECT -> FAIL : {c1}"); ok &= c1
    # C2 ratified entry -> no failure
    pd = next((k for k, e in ledger.items() if e['status'] == 'RATIFIED'), None)
    rows = base + [dict(shock='eps_c', leg='consumption_pct', verdict=f'ATTRIBUTED({pd}) [{pd}]')]
    f, _ = run(rows, ledger, pin, tok(rows)); c2 = not any(x.startswith('S2') for x in f)
    print(f"  C2 leg citing RATIFIED {pd} -> no S2 failure : {c2}"); ok &= c2
    # C3 entry with a non-licensing status
    L2 = dict(ledger); L2['PD-X'] = dict(status='PROPOSED', tiers='3', legs='*', shocks='*', cap='', block='', text='synthetic')
    rows = base + [dict(shock='eps_c', leg='consumption_pct', verdict='ATTRIBUTED(PD-X) [PD-X]')]
    f, _ = run(rows, L2, pin, tok(rows)); c3 = any('cites PD-X which is PROPOSED' in x for x in f)
    print(f"  C3 leg citing a PROPOSED entry -> FAIL : {c3}"); ok &= c3
    # C4/C5 the TOTALGAP ratchet (§1.-167). A ratchet nobody has watched fail is not shipped.
    P4 = dict(pin); P4['totalgap'] = 1
    rows = base + [dict(shock='eps_zz', leg='l1', verdict='DEFECT'), dict(shock='eps_zz', leg='l2', verdict='DEFECT')]
    P4 = dict(defects={**pin['defects'], ('eps_zz','l1'):('RULED',''), ('eps_zz','l2'):('RULED','')},
              unported=pin['unported'], totalgap=1)
    f, _ = run(rows, ledger, P4, tok(rows)); c4 = any(x.startswith('S4: TOTALGAP ROSE 1 -> 2') for x in f)
    print(f"  C4 TOTALGAP 2 against a pin of 1 -> FAIL : {c4}"); ok &= c4
    P5 = dict(defects=P4['defects'], unported=pin['unported'], totalgap=None)
    f, _ = run(rows, ledger, P5, tok(rows)); c5 = any('TOTALGAP = 2 is not pinned' in x for x in f)
    print(f"  C5 TOTALGAP unpinned -> FAIL : {c5}"); ok &= c5
    # C6/C7 the INSIDE ratchet (§1.-176). A ratchet nobody has watched fail is not shipped, and
    # THIS one exists because its absence hid a live regression -- so it gets the same treatment.
    P6 = dict(defects=pin['defects'], unported=pin['unported'], totalgap=None,
              inside=5, regressions={})
    f, _ = run(base, ledger, P6, tok(base))   # base has exactly ONE INSIDE leg, pinned at 5
    c6 = any(x.startswith('S5: INSIDE FELL 5 -> 1') for x in f)
    print(f"  C6 INSIDE 1 against a pin of 5 -> FAIL : {c6}"); ok &= c6
    P7 = dict(P6); P7['inside'] = None
    f, _ = run(base, ledger, P7, tok(base)); c7 = any('INSIDE = 1 is not pinned' in x for x in f)
    print(f"  C7 INSIDE unpinned -> FAIL : {c7}"); ok &= c7
    # C8-C11 -- row 0.7's S7 guard (§0: THE ROW IS CONFINED -- a FRAGILE crossing is informational,
    # NOT a ratchet waiver; TOTALGAP/INSIDE must still fire on it, exactly as R8's precedent requires).
    # two synthetic DEFECT legs (C4's own pattern) so TOTALGAP genuinely rises 1 -> 2; 'nonfrag' is
    # the one a FRAGILE pin will attach to in C9, 'other' just carries the second unit of the rise.
    rows8 = base + [dict(shock='eps_zz', leg='other', verdict='DEFECT'), dict(shock='eps_zz', leg='nonfrag', verdict='DEFECT')]
    P8 = dict(defects={**pin['defects'], ('eps_zz','other'):('RULED',''), ('eps_zz','nonfrag'):('RULED','')},
              unported=pin['unported'], totalgap=1, fragile={})
    f8, txt8 = run(rows8, ledger, P8, tok(rows8), {})
    c8 = any(x.startswith('S4: TOTALGAP ROSE 1 -> 2') for x in f8) and 'FRAGILE crossing' not in txt8
    print(f"  C8 negative control (DEFECT, no FRAGILE pin) -> TOTALGAP fires, no FRAGILE text : {c8}"); ok &= c8
    # C9 THE CONFINEMENT CONTROL: the SAME rows, now WITH a FRAGILE pin that crosses -- both the
    # crossing note AND the TOTALGAP failure must fire (neither suppresses the other: §0's ruling).
    P9 = dict(P8); P9['fragile'] = {('eps_zz','nonfrag'): (0.99, '-', 'ACTIVE synthetic')}
    bip9 = {('eps_zz','nonfrag'): dict(biphasic=True, ratio=0.99, reported=0.5)}   # reports '+' -> crosses '-'
    f9, txt9 = run(rows8, ledger, P9, tok(rows8), bip9)
    c9 = any(x.startswith('S4: TOTALGAP ROSE 1 -> 2') for x in f9) and 'FRAGILE crossing' in txt9
    print(f"  C9 confinement control (FRAGILE crossing prints AND TOTALGAP still fires) : {c9}"); ok &= c9
    # C10 a FRAGILE pin naming a leg absent from bip -> FAIL (S7a)
    P10 = dict(defects=pin['defects'], unported=pin['unported'], totalgap=pin['totalgap'], inside=pin['inside'],
               fragile={('eps_zz','absent_leg'): (0.99, '-', 'ACTIVE synthetic')})
    f10, _ = run(base, ledger, P10, tok(base), {})
    c10 = any('names a leg not in biphasic_legs.csv' in x for x in f10)
    print(f"  C10 FRAGILE pin naming an absent leg -> FAIL (S7a) : {c10}"); ok &= c10
    # C11 a FRAGILE pin marked ACTIVE at live ratio 0.42 -> FAIL (S7b)
    P11 = dict(defects=pin['defects'], unported=pin['unported'], totalgap=pin['totalgap'], inside=pin['inside'],
               fragile={('eps_zz','lowratio'): (0.99, '-', 'ACTIVE synthetic')})
    bip11 = {('eps_zz','lowratio'): dict(biphasic=True, ratio=0.42, reported=-0.1)}
    f11, _ = run(base, ledger, P11, tok(base), bip11)
    c11 = any('is marked ACTIVE at live ratio 0.420' in x for x in f11)
    print(f"  C11 FRAGILE pin marked ACTIVE at ratio 0.42 -> FAIL (S7b) : {c11}"); ok &= c11
    return ok

def main():
    print('AUSPAC CHECK Z -- the equivalence ratchet (rule P51)')
    ledger = read_ledger(LEDGER); pin = read_pin(PIN)
    if '--controls' in sys.argv:
        print('CONTROLS (each must fire as stated):')
        c = controls(ledger, pin); print('CONTROLS: ' + ('ALL FIRE' if c else 'A CONTROL DID NOT FIRE -- the guard is not shipped'))
        if not c: sys.exit(2)
    if not os.path.isfile(LEGS):
        print('CHECK Z: FAIL -- equivalence_legs.csv not found (run the equivalence battery)'); sys.exit(1)
    rows = load_rows(LEGS)
    bip = load_bip(BIP)
    fails, txt = run(rows, ledger, pin, report_token(REPORT), bip); print(txt, end='')
    for f in fails: print('  ✗ ' + f)
    print('CHECK Z: ' + ('PASS' if not fails else f'FAIL ({len(fails)} finding(s))'))
    sys.exit(0 if not fails else 1)

if __name__ == '__main__': main()
