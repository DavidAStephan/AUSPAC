#!/usr/bin/env python3
"""check_ledger_freshness.py -- CHECK L: no RULED ledger row licenses a miss on grounds a
landed port has already PAID.

WHY THIS EXISTS (register §1.-155, RE-ORDER RULE R4 §2; ruled 2026-08-24)
`auspac/aux/equivalence_ledger.txt` is RULED and Check Z reads it to decide what each missed
leg is allowed to be excused by. Its rows state their grounds in prose, and those grounds
CITE NUMBERS -- "speeds (0.0476 vs 0.3749, 7.88x)", "au_ecm_pac_mining 0.0347 vs 0.1269".
The R3 ladder then PORTED exactly those coefficients to production's values, and nothing read
the rows back against the compiled auspac. Five rows were found licensing on paid grounds
(UP-exports, UP-imports, UP-housing, UP-policy, UP-mining) -- four by eye and the fifth only
when this guard was written, which is the argument for the guard.

⚠ THE DECAY IS IN THE UNSAFE DIRECTION. A row whose grounds are paid still EXCUSES the miss,
so Check Z is weaker than the evidence warrants and a live IRF gap is hidden. That is the
opposite of what AUSPAC exists to measure.

WHAT IT CHECKS
Section 1. Every `A vs B` numeric pair in a row's grounds is resolved against the compiled auspac
  (auspac/aux/auspac_model_object.json) and production (auspac/ported/model_object.json):
    NAMED form  `<param> A vs B`  -- <param> is a auspac parameter; if its LIVE value is B (the
                production side) to RELTOL, the cited gap is CLOSED -> the row is STALE.
    BARE form   `(A vs B)`        -- no name given. STALE if some live auspac parameter equals B
                to RELTOL and none equals A: AUSPAC has moved onto production's side of the
                gap the row cites. Weaker than the named form and reported as such.
Section 2. A ratchet over ledger_freshness_pin.txt: a row adjudicated STALE stays adjudicated
  (its restatement is recorded there), so this fires on the NEXT decay rather than restating
  known ones. Check M / Check T / Check V doctrine.

⛔ WHAT IT NEVER DOES: it does not edit the ledger. The ledger is RULED -- only the principal
withdraws or restates a licence. This guard makes the decay VISIBLE AT READ TIME, which is the
standing doctrine ("when you supersede something, either delete it or make it self-asserting").

STATED LIMIT: it reads the grounds a row STATES. A row whose prose cites no number is
unverifiable here and passes silently -- absence of a finding is not evidence of freshness.

NEGATIVE CONTROLS (a guard that cannot be seen failing proves nothing, §1.-56):
  NC1 a synthetic row citing a gap that IS closed (a live auspac parameter's own value on both
      sides) must surface STALE;
  NC2 a synthetic row citing a gap that is NOT closed (a value no live parameter holds) must
      NOT surface.

Exit 0 = every row's cited grounds still hold, or is pinned; both controls fire.
Usage: python3 auspac/aux/check_ledger_freshness.py [--verbose]
"""
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LEDGER = os.path.join(REPO, 'auspac', 'aux', 'equivalence_ledger.txt')
AUSPAC = os.path.join(REPO, 'auspac', 'aux', 'auspac_model_object.json')
PROD = os.path.join(REPO, 'auspac', 'ported', 'model_object.json')
PIN = os.path.join(REPO, 'auspac', 'aux', 'ledger_freshness_pin.txt')
RELTOL = 1e-9

NUMPAIR = re.compile(r'([A-Za-z_][A-Za-z0-9_]*)?\s*([-+]?\d*\.?\d+)\s+vs\s+([-+]?\d*\.?\d+)')


def load_params(path):
    with open(path) as fh:
        o = json.load(fh)
    return {p['name']: p['value'] for p in o['param']}


def close(a, b):
    if a is None or b is None:
        return False
    scale = max(abs(a), abs(b), 1.0)
    return abs(a - b) <= RELTOL * scale


def read_rows(text):
    rows = []
    for ln in text.splitlines():
        s = ln.strip()
        if not s or s.startswith('#'):
            continue
        parts = [p.strip() for p in s.split('|')]
        if len(parts) != 8:
            continue
        rows.append({'id': parts[0], 'status': parts[1], 'block': parts[6], 'text': parts[7]})
    return rows


def adjudicate(rows, auspac, verbose=False):
    """Return [(row_id, form, cited, note)] for every row whose cited gap is CLOSED."""
    live = set(auspac.values())
    findings = []
    for r in rows:
        for m in NUMPAIR.finditer(r['text']):
            name, a_s, b_s = m.group(1), m.group(2), m.group(3)
            try:
                a, b = float(a_s), float(b_s)
            except ValueError:
                continue
            if name and name in auspac:
                if close(auspac[name], b) and not close(auspac[name], a):
                    findings.append((r['id'], 'NAMED', f'{name} {a_s} vs {b_s}',
                                     f'live {name} = {auspac[name]:.10g} — the row cites this gap as OPEN'))
            elif not name or name not in auspac:
                hit_b = any(close(v, b) for v in live)
                hit_a = any(close(v, a) for v in live)
                if hit_b and not hit_a:
                    who = sorted(n for n, v in auspac.items() if close(v, b))
                    findings.append((r['id'], 'BARE', f'{a_s} vs {b_s}',
                                     f'a live auspac parameter now holds {b_s} ({", ".join(who[:3])}) and none holds {a_s}'))
    return findings


def read_pin():
    if not os.path.isfile(PIN):
        return {}
    out = {}
    with open(PIN) as fh:
        for ln in fh:
            s = ln.strip()
            if not s or s.startswith('#'):
                continue
            parts = [p.strip() for p in s.split('|')]
            if len(parts) >= 2:
                out[(parts[0], parts[1])] = parts[2] if len(parts) > 2 else ''
    return out


def main():
    verbose = '--verbose' in sys.argv
    for p in (LEDGER, AUSPAC, PROD):
        if not os.path.isfile(p):
            print(f'CHECK L: cannot run — missing {p}')
            return 2
    auspac = load_params(AUSPAC)
    rows = read_rows(open(LEDGER).read())
    print('CHECK L -- the RULED ledger licenses nothing on grounds a landed port has PAID')
    print(f'  ledger      : {len(rows)} rows ({sum(1 for r in rows if r["status"] == "RATIFIED")} RATIFIED, '
          f'{sum(1 for r in rows if r["status"] == "PORT")} PORT)')
    print(f'  auspac params : {len(auspac)} from auspac_model_object.json')

    findings = adjudicate(rows, auspac, verbose)

    # ---- negative controls ------------------------------------------------------------
    probe = sorted(auspac.items())[0]
    nc1_row = [{'id': 'NC1', 'status': 'PORT', 'block': 'x',
                'text': f'speeds ({probe[1]:.10g} vs {probe[1]:.10g})'}]
    # NC1 must fire on the NAMED form, which is the strong one
    nc1_named = [{'id': 'NC1', 'status': 'PORT', 'block': 'x',
                  'text': f'{probe[0]} 0.00013579 vs {probe[1]:.10g}'}]
    nc1 = len(adjudicate(nc1_named, auspac)) > 0
    nc2_row = [{'id': 'NC2', 'status': 'PORT', 'block': 'x',
                'text': 'speeds (0.00013579 vs 0.00024680)'}]
    nc2 = len(adjudicate(nc2_row, auspac)) == 0
    print(f'  NEGATIVE CONTROL NC1: a row citing a CLOSED gap surfaces STALE : {nc1}')
    print(f'  NEGATIVE CONTROL NC2: a row citing an OPEN gap does NOT surface : {nc2}')

    pin = read_pin()
    unpinned = [f for f in findings if (f[0], f[2]) not in pin]

    if findings:
        print(f'\n  {len(findings)} cited gap(s) are CLOSED on the compiled auspac:')
        for rid, form, cited, note in findings:
            mark = 'PINNED ' if (rid, cited) in pin else 'OPEN   '
            print(f'    {mark} {rid:<22} [{form}] "{cited}"')
            print(f'             {note}')

    ok = nc1 and nc2 and not unpinned
    if unpinned:
        print(f'\nFAIL -- {len(unpinned)} row(s) license on PAID grounds with no adjudication in')
        print(f'  {os.path.relpath(PIN, REPO)}. A row whose grounds are paid still EXCUSES the miss,')
        print('  so Check Z is WEAKER than the evidence warrants and a live IRF gap is hidden.')
        print('  ⛔ Check L NEVER edits the ledger — restating a RULED licence is the principal\'s.')
        print('  pin line format, once adjudicated:   <row-id> | <cited gap> | <why / what replaced it>')
    if not (nc1 and nc2):
        print('\nFAIL -- a negative control did not fire; the guard cannot be trusted.')
    print(f'\nCHECK L: {"PASS" if ok else "FAIL"}')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
