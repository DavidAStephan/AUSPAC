#!/usr/bin/env python3
"""check_length_alignment.py -- Check K: no estimator may align two differently-dated artefacts
by LENGTH.

WHY THIS EXISTS. `estimate_cpi_phillips.m` combined `archive/estimation_data.mat` (132 obs,
1993Q2-2026Q1) with `data/l2_data_layer_v2.mat` (140 obs, 1990Q1-2024Q4) like this:

    trim = T_L - T_est;            % 140 - 132 = 8
    piQ  = piQ_full(trim+1:end);   % takes 1992Q1..2024Q4
    assert(numel(piQ) == T_est);   % <- checks the length the trim just forced to match

The two artefacts END FIVE QUARTERS APART, so every L2-sourced price leg was misdated by five
quarters against the LHS and the slack. The assert could not fail: it tested a length the trim had
already imposed. Measured cost: this estimator's kappa_pi moved -0.0177 -> -0.0517 on the date fix
alone, and the wrong number was the basis of a standing repo-wide empirical claim.

The lesson generalises past this one file. A series with no date vector WILL be aligned by length,
and length alignment fails silently -- it produces a plausible regression on misdated data rather
than an error. During the 2026-08-10 adjudication the same missing date vector then defeated the
DIAGNOSTIC written to audit it, twice.

WHAT THIS CHECKS. Narrowly and mechanically: a slice whose offset is computed as a DIFFERENCE OF
TWO LENGTHS. That is the defect's signature and very little else looks like it:

    trim = numel(a) - numel(b);  x = y(trim+1:end);
    k = T_L - T_est;             x = y(k+1:end);
    x = y(numel(a)-numel(b)+1:end);

It does NOT try to judge whether an alignment is semantically right -- that needs the dates, which
a static check does not have. It catches the one construction that is never right when the two
artefacts are independently dated. Date-keyed alignment (`qkey`, `.dates`, `align_q`, per-quarter
`find`) is unaffected and is what every surviving estimator now uses.

RATCHET, not a threshold. `length_alignment_pin.txt` records adjudicated exceptions, one per line
as `<relpath>:<symbol>  <reason>`. Adding a line is an adjudication.

Run:  python3 archive/aux/check_length_alignment.py [--verbose]
Exit: 0 = PASS, 1 = FAIL.
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PIN  = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'length_alignment_pin.txt')

SCAN_DIRS = ['data', 'archive']
SKIP_PARTS = {'.git', 'au_pac', '+au_pac', 'paper_artifacts', '_inventory'}

# a length: numel(x) / length(x) / size(x,1) / a bare T_-style name
LEN = r'(?:numel\([^()]*\)|length\([^()]*\)|size\([^()]*,\s*1\)|\bT_[A-Za-z_0-9]*\b|\bnQ\b)'
# offset assigned as a difference of two lengths:  trim = numel(a) - numel(b);
ASSIGN_DIFF = re.compile(r'^\s*([A-Za-z_]\w*)\s*=\s*' + LEN + r'\s*-\s*' + LEN + r'\s*;')
# a slice using such an offset:  y(trim+1:end)  /  y(1+trim:end)
def slice_re(sym):
    return re.compile(r'\(\s*(?:' + re.escape(sym) + r'\s*\+\s*1|1\s*\+\s*' + re.escape(sym) + r')\s*:\s*end\s*\)')
# the inline form, no intermediate variable:  y(numel(a)-numel(b)+1:end)
INLINE = re.compile(r'\(\s*' + LEN + r'\s*-\s*' + LEN + r'\s*\+\s*1\s*:\s*end\s*\)')

def strip_comment(line):
    out, in_s = [], False
    for i, ch in enumerate(line):
        if ch == "'" and (i == 0 or line[i-1] not in ')]}' and not line[i-1].isalnum()):
            in_s = not in_s
        elif ch == "'" and in_s:
            in_s = False
        if not in_s and (ch == '%' or line[i:i+2] == '//'):
            break
        out.append(ch)
    return ''.join(out)

def load_pin():
    pins = {}
    if not os.path.exists(PIN):
        return pins
    for raw in open(PIN):
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        key, _, reason = line.partition('  ')
        pins[key.strip()] = reason.strip()
    return pins

def main():
    verbose = '--verbose' in sys.argv
    pins = load_pin()
    hits, used = [], set()

    for d in SCAN_DIRS:
        for dirpath, dirnames, filenames in os.walk(os.path.join(ROOT, d)):
            dirnames[:] = [x for x in dirnames if x not in SKIP_PARTS]
            for fn in filenames:
                if not fn.endswith('.m'):
                    continue
                path = os.path.join(dirpath, fn)
                rel  = os.path.relpath(path, ROOT)
                try:
                    lines = open(path, encoding='utf-8', errors='replace').read().split('\n')
                except OSError:
                    continue
                code = [strip_comment(l) for l in lines]

                offsets = {}
                for i, l in enumerate(code):
                    m = ASSIGN_DIFF.match(l)
                    if m:
                        offsets[m.group(1)] = i + 1

                for sym, decl_line in offsets.items():
                    rx = slice_re(sym)
                    for i, l in enumerate(code):
                        if rx.search(l):
                            key = f'{rel}:{sym}'
                            used.add(key)
                            if key not in pins:
                                hits.append((key, i + 1, decl_line, lines[i].strip()))

                for i, l in enumerate(code):
                    if INLINE.search(l):
                        key = f'{rel}:<inline>'
                        used.add(key)
                        if key not in pins:
                            hits.append((key, i + 1, i + 1, lines[i].strip()))

    stale = sorted(set(pins) - used)

    print('Check K -- length-based alignment between differently-dated artefacts')
    if verbose:
        print(f'  scanned {SCAN_DIRS} under {ROOT}')
        print(f'  pinned exceptions: {len(pins)}')

    for key, line, decl, text in hits:
        print(f'  ! {key}  line {line} (offset defined at line {decl})')
        print(f'      {text}')
        print('      A slice offset computed as a DIFFERENCE OF TWO LENGTHS. If the two series are')
        print('      independently dated this misdates one of them silently. Align by DATE KEY, or')
        print('      adjudicate and add a line to archive/aux/length_alignment_pin.txt.')
    for key in stale:
        print(f'  + {key}: no longer present -- pin line is stale, remove it')

    ok = not hits and not stale
    print(f'LENGTH-ALIGNMENT GUARD: {"PASS" if ok else "FAIL"}')
    return 0 if ok else 1

if __name__ == '__main__':
    sys.exit(main())
