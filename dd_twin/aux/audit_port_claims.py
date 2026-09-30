#!/usr/bin/env python3
"""audit_port_claims.py -- FLAG `PORT` rows in coverage_map_pin.txt whose production coefficients
have no counterpart among the twin's compiled parameter VALUES.

WHY THIS EXISTS (M6 STAGE 8 DEEP PUSH A3, 2026-08-30; method from STEP 1, §1.-205).
`COVERAGE` counts `relation = PORT`, and a `PORT` claim says the twin reproduces production's
equation WITH PRODUCTION'S COEFFICIENTS. STEP 1 audited the 28 rows whose pin note was under 80
characters and found EIGHT FALSE -- COVERAGE 112 -> 104. The remaining rows were never audited, and
a note-length heuristic cannot audit them: it reads TEXT, not VALUES, which is this programme's
documented dominant error class.

⛔⛔ WHAT THIS TOOL IS NOT. **ITS OUTPUT IS A FLAG, NOT A VERDICT.** The twin systematically RENAMES
and PRE-MULTIPLIES production's coefficients:
    lambda_i = 0.9576                    -> au_taylor_rho          (renamed, exact)
    (1-lambda_i)*alpha_i_live            -> au_taylor_pi_r         (pre-multiplied, exact to 8 dp)
    b5_n / w_qn_nm                       -> au_n_ygap_sr           (pre-divided, exact)
    b3_ib / w_qn_nm                      -> au_binv_ygap           (pre-divided, exact)
So a genuinely ported coefficient can be VALUE-ABSENT because it only ever appears inside a product.
An unmatched parameter means "GO READ THIS EQUATION", never "this row is false". Applied
mechanically as a disproof it would have caused SIX false downgrades on 2026-08-30 (§6.2 of the
deep-push driver). ⭐ Name-absence proves absence ONLY when no twin parameter holds the value either
-- that is the form in which it killed `rKB_hat` and `ln_lambdaN`.

⛔ AN EXACTLY-ZERO PRODUCTION PARAMETER IS REPORTED SEPARATELY AND NEVER COUNTED AS MATCHED. The
twin certainly holds some zero, so a zero "match" carries no information at all.

⚠ THE UNIT BRIDGE IS SEARCHED, AND THAT IS NOT A LICENCE. The twin has two unit classes (percent
and fraction) and a legitimate port can carry x100 or /100. Those are reported as MATCH(x100) so
the reader can see the bridge was needed -- a bridge that is not visible in the equation is the seam
that has caused repeated 100x errors, so a MATCH(x100) here is itself something to go and look at.
"""
import json, os, re, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROD = os.path.join(REPO, 'archive', 'au_pac.mod')
PIN  = os.path.join(REPO, 'dd_twin', 'aux', 'coverage_map_pin.txt')
POBJ = os.path.join(REPO, 'dd_twin', 'ported', 'model_object.json')
TOBJ = os.path.join(REPO, 'dd_twin', 'aux', 'twin_model_object.json')

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_coverage_inventory as MCI          # reuse the audited preprocessor + equation parser

REL = 1e-9


def _match(v, tvals):
    """(verdict, twin name) -- exact first, then the two documented unit bridges."""
    for scale, tag in ((1.0, ''), (100.0, ' x100'), (0.01, ' /100')):
        w = v * scale
        for name, tv in tvals:
            if tv == w or (w != 0 and abs(tv - w) <= REL * abs(w)):
                return ('MATCH' + tag, name)
    return ('UNMATCHED', '')


def main():
    pobj = json.load(open(POBJ))
    tobj = json.load(open(TOBJ))
    pval = {p['name']: p['value'] for p in pobj['param']}
    tvals = [(p['name'], p['value']) for p in tobj['param']]

    pl = open(PROD).read().splitlines()
    plive = MCI.preprocess(pl)
    pnames = MCI.declared(pl, plive)
    peqs = {e['name']: e for e in MCI.equations(pl, plive, pnames)}

    # equation bodies, to pick out PARAMETER tokens (equations() keeps only declared VARIABLES)
    bodies, i, in_decl = {}, 0, False
    while i < len(pl):
        code = MCI.strip_comment(pl[i])
        if MCI.DECL_RE.match(code):
            in_decl = True
        if in_decl:
            if ';' in code:
                in_decl = False
            i += 1
            continue
        m = MCI.TAG_RE.search(code)
        if m and plive[i]:
            body, j = '', i + 1
            while j < len(pl) and j < i + 60:
                c = MCI.strip_comment(pl[j])
                if plive[j]:
                    body += ' ' + c
                if plive[j] and ';' in c:
                    break
                j += 1
            bodies[m.group(1)] = body
            i = j + 1
            continue
        i += 1

    pin = []
    for ln, raw in enumerate(open(PIN), 1):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if len(p) >= 3 and p[0]:
            pin.append((ln, p[0], p[1], p[2], p[3] if len(p) > 3 else ''))

    # ---- NC-D positive control: a coefficient ported under a DIFFERENT NAME must be found -------
    nc_d = _match(pval['lambda_i'], tvals)
    print("NEGATIVE/POSITIVE CONTROLS")
    print(f"  NC-D  lambda_i = {pval['lambda_i']} found by VALUE under a different name : "
          f"{nc_d[0]} -> {nc_d[1] or '(none)'}")
    bogus = _match(1.2345678901234e-7, tvals)
    print(f"  NC-D' a bogus value is NOT found                                         : "
          f"{bogus[0]}")
    if nc_d[0] != 'MATCH' or bogus[0] != 'UNMATCHED':
        print("  ⛔ CONTROL FAILED -- the instrument is not usable. Stop.")
        return 2
    print()

    flagged, clean, noparam = [], [], []
    for ln, pname, teq, rel, note in pin:
        if rel != 'PORT':   # R105 (register 1.-625): PORT-EXACT rows are audited by their own row controls, not here (an exact form can
            continue        # absorb production's coefficient names, e.g. AU_KDW_L = log(AU_KH))
        body = bodies.get(pname, '')
        params = sorted({t for t in re.findall(r'[A-Za-z_]\w*', body)
                         if t in pval and t not in pnames})
        if not params:
            noparam.append((ln, pname, teq))
            continue
        rows = []
        for q in params:
            v = pval[q]
            if v == 0:
                rows.append((q, v, 'ZERO', ''))
                continue
            verdict, tn = _match(v, tvals)
            rows.append((q, v, verdict, tn))
        un = [r for r in rows if r[2] == 'UNMATCHED']
        (flagged if un else clean).append((ln, pname, teq, rows, un))

    print(f"`PORT` rows audited by VALUE: {len(flagged) + len(clean) + len(noparam)}")
    print(f"  every non-zero coefficient found in the twin : {len(clean)}")
    print(f"  ⚠ at least one UNMATCHED non-zero coefficient : {len(flagged)}  <- GO READ THESE")
    print(f"  equation carries no production parameter at all: {len(noparam)}"
          f"   (an identity or a pure accumulation; nothing to match)")
    print()
    print("⚠ UNMATCHED IS A FLAG, NOT A VERDICT. The twin pre-multiplies; a ported coefficient can")
    print("  be value-absent because it only ever appears inside a product. Read the equation.")
    print()
    for ln, pname, teq, rows, un in sorted(flagged, key=lambda r: -len(r[4])):
        print(f"--- pin L{ln}  {pname}  ->  {teq}   ({len(un)} of "
              f"{sum(1 for r in rows if r[2] != 'ZERO')} non-zero coefficients unmatched)")
        for q, v, verdict, tn in rows:
            if verdict == 'UNMATCHED':
                print(f"      ⚠ {q:<24} = {v!r:<24} UNMATCHED")
        z = [r[0] for r in rows if r[2] == 'ZERO']
        if z:
            print(f"        (exactly zero, not counted: {' '.join(z)})")
    return 0


if __name__ == '__main__':
    sys.exit(main())
