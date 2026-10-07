#!/usr/bin/env python3
"""r1_read_probe.py — S9 STAGE R1: read one probe run's reports into a machine-comparable row.

Reads only; it never runs MATLAB and never writes into auspac/. Usage:

    python3 research/model_build/dd_twin_port/s9_2026-08-31/r1_read_probe.py <label> [--out DIR]

<label> is the probe's name (e.g. 'BASE', 'dwelling'). It writes DIR/<label>.json.

⚠ IT CHECKS ITS OWN INPUTS' FRESHNESS (trap 43/18): every report it reads must be NEWER
than the run's pilot log, or the row carries a STALE flag. A number quoted off a report
that the aborted run never rewrote is exactly the failure this stage cannot afford.
"""
import json, os, re, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
DD   = os.path.join(ROOT, 'auspac')

REPORTS = {
    'monetary'  : 'parity/monetary_irf_report.txt',
    'pilot_gate': 'gates/pilot_gate_report.txt',
    'tot'       : 'parity/tot_parking_report.txt',
    'govt'      : 'parity/govt_shock_report.txt',
    'cutover'   : 'parity/cutover_package_report.txt',
}
BLOCKS = ['dwelling', 'mining', 'employment', 'business_inv', 'fiscal', 'financial', 'policy']


def read(p):
    with open(os.path.join(DD, p), encoding='utf-8') as f:
        return f.read()


def last_token(txt):
    for line in reversed(txt.strip().splitlines()):
        if line.strip():
            return line.strip()
    return ''


def f1(pat, txt, cast=float, default=None):
    m = re.search(pat, txt)
    if not m:
        return default
    try:
        return cast(m.group(1))
    except (TypeError, ValueError):
        return default


def main():
    label = sys.argv[1]
    out   = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'probes')
    if '--out' in sys.argv:
        out = sys.argv[sys.argv.index('--out') + 1]
    os.makedirs(out, exist_ok=True)

    mon = read(REPORTS['monetary'])
    row = {'label': label, 'read_at': time.strftime('%Y-%m-%d %H:%M:%S')}

    # ---- freshness. Every report must be newer than the block reports it is supposed to
    # follow; a report older than dwelling_block_report is a leftover from a previous run.
    ref = os.path.getmtime(os.path.join(DD, 'blocks/dwelling_block_report.txt'))
    row['stale'] = sorted(k for k, p in REPORTS.items()
                          if os.path.getmtime(os.path.join(DD, p)) < ref - 1)
    row['mtimes'] = {k: time.strftime('%H:%M:%S', time.localtime(os.path.getmtime(os.path.join(DD, p))))
                     for k, p in REPORTS.items()}

    # ---- tokens
    row['tok'] = {k: last_token(read(p)) for k, p in REPORTS.items()}

    # ---- the three tiers
    row['tier1'] = f1(r'TIER 1 STRUCTURAL \(BLOCKS\):[^:]*:\s*(true|false)', mon, str)
    row['tier2'] = f1(r'TIER 2 PHASE\s+\(BLOCKS\):[^:]*:\s*(true|false)', mon, str)
    row['tier3_out'] = f1(r'TIER 3 MAGNITUDE[^\n]*\n\s*band[^\n]*|TIER 3 MAGNITUDE \(COMPARATOR, NO FLAG\): (\d+) of', mon, str)

    # ---- per-leg twin peaks (value, quarter)
    legs = {
        'consumption'  : r'AU_HH_COR peak\s+=\s*([-+0-9.eE]+) % @Q(\d+)',
        'business_inv' : r'peak\s+([-+0-9.eE]+) % @Q(\d+) against a certified ln_IB',
        'dwelling'     : r'peak\s+([-+0-9.eE]+) % @Q(\d+) against a certified ln_IH',
        'prices'       : r'inflation peak\s+([-+0-9.eE]+) %/q @Q(\d+) against a certified pi_au',
        'term_struct'  : r'peak\s+([-+0-9.eE]+) %/q @Q(\d+) = [-+0-9.eE]+ pp annualised',
        'fx'           : r'peak\s+([-+0-9.eE]+) % @Q(\d+) against a certified -1\.3200',
        'employment'   : r'AUSPAC R0 employment \(AU_N\):\s*\n\s*peak\s+([-+0-9.eE]+) % @Q(\d+)',
        'u_gap'        : r'peak\s+([-+0-9.eE]+) pp @Q(\d+) against a certified \+0\.3334',
    }
    row['peak'] = {}
    for nm, pat in legs.items():
        m = re.search(pat, mon)
        row['peak'][nm] = [float(m.group(1)), int(m.group(2))] if m else None

    # ---- the relative peak misses (COMPARATOR Pn), keyed by their P-number
    row['miss'] = {m.group(1): float(m.group(2))
                   for m in re.finditer(r'COMPARATOR (P\d+) relative peak miss = ([0-9.]+)', mon)}

    # ---- the closing MAGNITUDE table (auspac as % of certified)
    row['pct_of_cert'] = {m.group(1).strip().replace(' ', '_'): float(m.group(2))
                          for m in re.finditer(r'^\s{4}(consumption|business inv|dwelling|term struct|exchange rate|unemployment)\s+([0-9.]+)%',
                                               mon, re.M)}

    # ---- the WALL flags that BLOCK
    row['walls'] = {m.group(1): m.group(2)
                    for m in re.finditer(r'WALL (P\d+q?|P\d+)[^\n:]*:\s*(true|false)', mon)}

    # ---- per-block PORT LANDED + probe banner
    row['port_landed'] = {}
    row['probe_banner'] = {}
    for b in BLOCKS:
        try:
            t = read('blocks/%s_block_report.txt' % b)
        except OSError:
            row['port_landed'][b] = 'NO REPORT'
            continue
        m = re.search(r'PORT LANDED[^\n:]*:\s*(true|false)', t)
        row['port_landed'][b] = m.group(1) if m else 'NOT FOUND'
        row['probe_banner'][b] = 'S9 R1 PROBE ACTIVE' in t
        row.setdefault('block_tok', {})[b] = last_token(t)

    # ---- the live native/ported speed pairs, straight out of the block reports
    speeds = {
        'dwelling'    : r'au_ecm_pac_ih\s+=\s*([-+0-9.]+)',
        'mining'      : r'au_ecm_pac_mining\s+=\s*([-+0-9.]+)',
        'employment'  : r'au_ecm_pac_n\s+=\s*([-+0-9.]+)',
        'business_inv': r'au_ecm_pac_binv\s+=\s*([-+0-9.]+)',
    }
    row['live_ec'] = {}
    for b, pat in speeds.items():
        try:
            row['live_ec'][b] = f1(pat, read('blocks/%s_block_report.txt' % b))
        except OSError:
            pass

    with open(os.path.join(out, label + '.json'), 'w') as f:
        json.dump(row, f, indent=1, sort_keys=True)
    print('%-14s tier1=%s tier2=%s stale=%s' % (label, row['tier1'], row['tier2'], row['stale'] or 'none'))
    print('   tokens: ' + ' | '.join('%s: %s' % (k, v[:60]) for k, v in row['tok'].items()))
    print('   port_landed: ' + ' '.join('%s=%s' % (k, v) for k, v in row['port_landed'].items()))
    print('   pct_of_cert: ' + ' '.join('%s=%.1f' % (k, v) for k, v in sorted(row['pct_of_cert'].items())))


if __name__ == '__main__':
    main()
