#!/usr/bin/env python3
"""check_param_shadowing.py -- CHECK D: a parameter name that CONTAINS another parameter's
name as a substring, which Dynare's `dyn_ols` parser resolves WRONGLY and SILENTLY.

WHY THIS EXISTS (M6 STAGE 5, 2026-08-28)
Dynare 7.0's OLS parser resolves a parameter node like this:

    matlab/ols/parse_ols_style_equation.m:322
    X = M_.params(not(cellfun('isempty', strfind(M_.param_names, node.name))));

`strfind` is a SUBSTRING match, not an exact one. So if the model carries BOTH `au_pi_ss`
and `au_pi_ss_us`, then every OLS equation that reads the SHORTER name gets a 2-VECTOR
where it expects a scalar. The next line is `if isnan(X) || isinf(X)`, which then dies with
"Operands to the short-circuit AND (&&) ... must be convertible to logical scalars".

⛔ THE DANGEROUS PART IS NOT THE CRASH. The crash is the lucky case: it happened only
because the shadowed parameter was read by a dyn_ols-estimated equation. A shadowed
parameter read ONLY by the .mod is resolved correctly by the preprocessor and the pair sits
there silently until somebody adds an OLS equation over it -- possibly years later, and the
symptom names neither parameter.

MEASURED: M6 STAGE 5 introduced `au_pi_ss_us` alongside the existing `au_pi_ss` and took the
WHOLE PILOT down one step after the policy block, twice, with an error message that pointed
at `isnan`. M6 STAGE 3 had already introduced `au_rho_hstar` next to `au_rho_h` and it did
NOT fire -- only because that stage had retired the block's last dyn_ols call.

WHAT IT CHECKS
Every ordered pair (a, b) of compiled auspac parameters with a != b and a contained in b.
⭑ RATCHET, not a threshold: `param_shadow_pin.txt` carries an adjudicated verdict per pair,
so the 22 pre-existing pairs are recorded once and the guard fires on the NEXT one.

⛔ STATED LIMIT: this cannot tell you whether a shadowed parameter is CURRENTLY read by an
OLS equation -- that depends on which dyn_ols calls exist and what they parse. It reports a
LATENT hazard. A pair on this list is not a bug today; it is a bug the day someone writes an
OLS equation over the shorter name.

NEGATIVE CONTROLS: NC1 a synthetic pair must be detected; NC2 two non-overlapping names
must not be.

Usage: python3 auspac/aux/check_param_shadowing.py [--controls]
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MOD  = os.path.join(ROOT, 'model', 'consumption_joint.mod')
PIN  = os.path.join(ROOT, 'aux', 'param_shadow_pin.txt')


def params_of(text):
    m = re.search(r'^parameters\b(.*?)^;', text, re.M | re.S)
    if not m:
        return set()
    body = re.sub(r'//.*', '', m.group(1))
    return set(re.findall(r'^\s*([A-Za-z_]\w*)\s*$', body, re.M))


def shadow_pairs(names):
    return sorted({(a, b) for a in names for b in names if a != b and a in b})


def load_pin():
    d = {}
    if os.path.isfile(PIN):
        for raw in open(PIN):
            if raw.strip().startswith('#') or '|' not in raw:
                continue
            p = [x.strip() for x in raw.split('|')]
            if len(p) >= 2:
                d[p[0]] = p[1]
    return d


def main():
    text = open(MOD).read()
    names = params_of(text)
    pairs = shadow_pairs(names)
    pin = load_pin()
    print('CHECK D -- parameter-name shadowing (dyn_ols resolves parameters by SUBSTRING)')
    print(f'  compiled auspac parameters: {len(names)}')
    print(f'  shadowing pairs found   : {len(pairs)}')
    unpinned = [(a, b) for a, b in pairs if f'{a}<{b}' not in pin]
    for a, b in pairs:
        key = f'{a}<{b}'
        print(f'    {"OK   " if key in pin else "NEW  "} {a:22} is a substring of {b}')
    print()
    if unpinned:
        print(f'FAIL -- {len(unpinned)} UNPINNED shadowing pair(s). Rename the NEW parameter, or')
        print('  adjudicate the pair in param_shadow_pin.txt with the reason it is safe.')
        print('  pin line format:   <short><<long> | EXPECTED | why')
        for a, b in unpinned:
            print(f'    {a}<{b} | EXPECTED | ')
    if '--controls' in sys.argv:
        print('\nNEGATIVE CONTROLS')
        c1 = shadow_pairs({'au_pi_ss', 'au_pi_ss_us'})
        print(f'  NC1 a synthetic shadowing pair IS detected      : {c1 == [("au_pi_ss", "au_pi_ss_us")]}')
        c2 = shadow_pairs({'au_alpha', 'au_beta'})
        print(f'  NC2 two non-overlapping names are NOT flagged   : {c2 == []}')
    print()
    print('CHECK D: ' + ('FAIL' if unpinned else 'PASS'))
    return 1 if unpinned else 0


if __name__ == '__main__':
    sys.exit(main())
