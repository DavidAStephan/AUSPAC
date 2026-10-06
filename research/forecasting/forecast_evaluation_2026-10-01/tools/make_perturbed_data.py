#!/usr/bin/env python3
"""make_perturbed_data.py -- CONTROL C4 of the dd forecast evaluation (PREREG §9): a copy of data/ in which every numeric observation dated
AFTER the cut-off, in every CSV whose dates can be parsed, is multiplied by 1.37. A pilot run on it must be bit-identical (on quarters
<= the cut-off) to a run on the real data; any difference is a look-ahead leak. Files whose dates cannot be parsed are copied unchanged
and LISTED as not covered.

  python3 make_perturbed_data.py <cutoff YYYYQn> <dest dir>
"""
import csv, io, os, re, shutil, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
F = 1.37


def key_of(s, annual=False):
    s = s.strip().strip('"')
    m = re.match(r'^(\d{4})-(\d{2})-(\d{2})$', s)
    if m:
        y, mo = int(m.group(1)), int(m.group(2))
        return y * 4 + 3 if annual else y * 4 + (mo - 1) // 3
    m = re.match(r'^(\d{4})-?Q([1-4])$', s)
    if m: return int(m.group(1)) * 4 + int(m.group(2)) - 1
    m = re.match(r'^(\d{1,2})/(\d{1,2})/(\d{4})$', s)              # ABS D/MM/YYYY (day first)
    if m: return int(m.group(3)) * 4 + (int(m.group(2)) - 1) // 3
    m = re.match(r'^([A-Za-z]{3})-(\d{4})$', s)                    # ABS Mon-YYYY
    if m:
        mo = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'].index(m.group(1).lower()) + 1
        return int(m.group(2)) * 4 + (mo - 1) // 3
    m = re.match(r'^(\d{4})$', s)
    if m and annual: return int(m.group(1)) * 4 + 3
    return None


def perturb_value(v):
    try:
        x = float(v)
    except ValueError:
        return v, False
    if v.strip() == '' or x != x: return v, False
    return repr(x * F), True


def perturb_file(src, dst, k0):
    txt = open(src, encoding='utf-8', errors='surrogateescape').read()
    annual = 'annual' in os.path.basename(src)
    lines = txt.splitlines(keepends=True)
    out, nrow, ncell, header, dcols, nparsed = [], 0, 0, None, None, 0
    for ln in lines:
        if ln.startswith('#') or ln.strip() == '':
            out.append(ln); continue
        row = next(csv.reader([ln.rstrip('\r\n')]))
        if header is None and dcols is None:
            low = [c.strip().lower() for c in row]
            if 'year' in low and 'quarter' in low: dcols = ('yq', low.index('year'), low.index('quarter')); header = row; out.append(ln); continue
            for nm in ('date', 'q', 'time_period'):
                if nm in low: dcols = ('col', low.index(nm)); header = row; break
            if header is not None: out.append(ln); continue
            dcols = ('first',)   # ABS-format: dates in the first field, metadata rows above them
        k = None
        if dcols[0] == 'yq':
            try: k = int(row[dcols[1]]) * 4 + int(row[dcols[2]]) - 1
            except (ValueError, IndexError): k = None
        elif dcols[0] == 'col':
            k = key_of(row[dcols[1]], annual) if len(row) > dcols[1] else None
        else:
            k = key_of(row[0], annual) if row else None
        nparsed += k is not None
        if k is not None and k > k0:
            skip = {dcols[1]} if dcols[0] == 'col' else ({dcols[1], dcols[2]} if dcols[0] == 'yq' else {0})
            if header is not None:   # never touch identifier columns of long-format files
                for j, h in enumerate(header):
                    if h.strip().upper() in ('DATA_ITEM', 'MEASURE', 'TSEST', 'UNIT_MULT', 'DECIMALS', 'FREQ', 'LABOURACCT_IND', 'ASGS_2016',
                                              'EXP_IMP', 'FY', 'EXTRAPOLATED', 'COVERAGE_NLEGS'):
                        skip.add(j)
            new = list(row); hit = False
            for j, v in enumerate(row):
                if j in skip: continue
                nv, ok = perturb_value(v)
                if ok: new[j] = nv; hit = True; ncell += 1
            if hit: nrow += 1
            buf = io.StringIO(); csv.writer(buf, lineterminator='').writerow(new)
            out.append(buf.getvalue() + ('\n' if ln.endswith('\n') else ''))
        else:
            out.append(ln)
    covered = nparsed > 0
    open(dst, 'w', encoding='utf-8', errors='surrogateescape').write(''.join(out))
    return covered, nrow, ncell


def main():
    cut, dest = sys.argv[1], sys.argv[2]
    m = re.match(r'^(\d{4})Q([1-4])$', cut); k0 = int(m.group(1)) * 4 + int(m.group(2)) - 1
    src = os.path.join(REPO, 'data')
    if os.path.exists(dest): shutil.rmtree(dest)
    shutil.copytree(src, dest)
    rep = []
    for root, _, files in os.walk(dest):
        for f in files:
            p = os.path.join(root, f); rel = os.path.relpath(p, dest)
            if not f.lower().endswith('.csv'):
                rep.append(('NOT COVERED (not csv)', rel, 0, 0)); continue
            cov, nr, nc = perturb_file(os.path.join(src, rel), p, k0)
            rep.append(('perturbed' if nr else ('covered, nothing after cut' if cov else 'NOT COVERED (no parsable dates)'), rel, nr, nc))
    with open(os.path.join(os.path.dirname(dest.rstrip('/')), f'C4_perturbation_{cut}.txt'), 'w') as fo:
        fo.write(f'C4 perturbation: every numeric observation dated after {cut} multiplied by {F}\n')
        for st, rel, nr, nc in sorted(rep, key=lambda r: (r[0], r[1])):
            fo.write(f'{st:38s} {rel:70s} rows {nr:6d} cells {nc:8d}\n')
    print(f'C4 perturbed copy at {dest}; report next to it')


if __name__ == '__main__':
    main()
