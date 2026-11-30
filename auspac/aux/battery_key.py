#!/usr/bin/env python3
"""battery_key.py -- THE BATTERY IDENTITY KEY (2026-10-07, lean-battery rule; auspac/BATTERY_TIERS.md §2).

WHY. R97 says "identical model = no battery", but IR4 and IR6 (2026-10-06) each ran a full ~55 min battery on a joint model that was
byte-identical to the previous record, because nothing MEASURED identity: the joint .mod alone is not the battery's input (the
baseline convention, the calibration file, the estimation code and the raw data all enter every leg). This script hashes every
input a battery leg consumes and prints one key. run_step_fast.sh refuses to run when the key equals the key recorded in an earlier
.done token (unless BATTERY_FORCE=1), and prints the tag to cite instead. A row that changes none of these files owes no battery, and
now the runner says so rather than relying on a human to notice.

WHAT IS IN THE KEY (sha1 over the sorted list of (relative path, sha1 of content)):
  the compiled joint model and the cherrypicked .inc it is built from; the block estimation code (the pilot re-estimates from it);
  the bridge and get_series; the raw CSV inputs the bridge and the blocks read (E2_LOOKAHEAD_AUDIT.md §1); the baseline and its
  calibration file; the forward-regime builders and solvers; the ported reference inputs; the battery's own instruments (a probe
  change must regenerate its report, so it is an input too); the class bands.
  NOT in the key: *.mat (MATLAB writes a timestamp into every .mat header, so content hashes differ run to run with identical
  numbers), logs, reports, .done tokens, this script.

USAGE
  python3 auspac/aux/battery_key.py            # prints:  KEY <40 hex>  <n> files  (<m> listed inputs missing)
  python3 auspac/aux/battery_key.py --key      # the key only
  python3 auspac/aux/battery_key.py --count    # the file count only
  python3 auspac/aux/battery_key.py --match    # the newest auspac/ledger/<TAG>.done whose recorded key equals the live key, or ''
  python3 auspac/aux/battery_key.py --list     # every file hashed, one per line (for a diff between two trees)
  python3 auspac/aux/battery_key.py --diff TAG # files whose hash differs from the manifest recorded by battery TAG (needs its manifest)
Exit 0 always for --key/--count/--match/--list; --diff exits 1 when the manifest is absent.

A battery records `BATTERY KEY <key> (<n> files)` in its .done token (run_step_fast.sh) and writes the manifest to
auspac/ledger/<TAG>.keyfiles so --diff can name what changed between two batteries.
"""
import glob, hashlib, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
A = os.path.join(ROOT, 'auspac')

PATTERNS = [
    'auspac/model/consumption_joint.mod',
    'auspac/simulation/**/*.inc',
    'auspac/blocks/*.m', 'auspac/blocks/*.mod',
    'auspac/data/build_dbase.m', 'data/get_series.m',
    # raw inputs read by build_dbase.m and the blocks (E2_LOOKAHEAD_AUDIT.md §1)
    'data/manual_data_quarterly.csv', 'data/labour_macro_series.csv', 'data/model_data_quarterly.csv', 'data/model_data_annual.csv',
    'data/mining_investment_quarterly_cvm.csv', 'data/dwelling_data_quarterly.csv', 'data/au_domestic_deflators_q.csv',
    'data/wdr_observable_q.csv', 'data/sector_va_panel.csv', 'data/house_price_spliced_ext.csv', 'data/au_mortgage_rate_q.csv',
    'data/io_bridge_coefficients.csv', 'data/abs_rba/abs_5206_vol.csv', 'data/abs_bop_goods_exports_cvm_2026q2.csv',
    # ROW SP.M10 (register §1.-943): EVERY data/*.csv -- the list above missed the files rows SP.H2..SP.M1d added for the blocks to read
    # (household_bs_q, govt_accounts_q, deposits_q, house_price_q, ...), so a data-only change would not have re-keyed a battery.
    'data/*.csv',
    'data/abs_labour_account_emp_by_division_q.csv',
    # baseline, calibration, launch helpers
    'auspac/parity/auspac_baseline.m', 'auspac/parity/rebase_calibration.txt', 'auspac/parity/shock_legs.m',
    'auspac/parity/class_bands.txt', 'auspac/belief_partner.m', 'auspac/auspac_cut.m', 'auspac/auspac_data_end.m',
    'auspac/*.m',
    # builders and solvers
    'auspac/model/build_joint.m', 'auspac/model/build_joint_mce.m', 'auspac/model/build_joint_pf.m', 'auspac/model/pf_*.m', 'auspac/model/apply_*.m',
    'auspac/run_pilot.m', 'auspac/run_design2_mint.m',
    # ported reference inputs
    'auspac/ported/model_object.json', 'auspac/ported/CURRENT_IRF_PINS.txt',
    # the battery's own instruments
    'auspac/probes/run_pf_battery.m', 'auspac/probes/pf_phase0_probe.m', 'auspac/probes/pf_phase2_probe.m',
    'auspac/probes/class_table_probe.m', 'auspac/probes/run_class_table_probe.m', 'auspac/probes/lr_probe.m',
    'auspac/probes/run_lr_probe.m', 'auspac/probes/run_bgp_coherence_probe.m', 'auspac/probes/bgp_coherence_probe.m',
    'auspac/parity/pf_monetary_irf.m', 'auspac/parity/hyb_monetary_irf.m', 'auspac/parity/pf_e2_e3.m',
    'auspac/gates/*.m', 'auspac/aux/export_auspac_model_object.m',
]
EXCLUDE = re.compile(r'(\.mat|\.log|\.done|_report\.txt)$|/battery_key\.py$')


def files():
    seen = set()
    for p in PATTERNS:
        for f in sorted(glob.glob(os.path.join(ROOT, p), recursive=True)):
            if os.path.isfile(f) and not EXCLUDE.search(f):
                seen.add(os.path.relpath(f, ROOT))
    return sorted(seen)


def manifest():
    m = []
    for rel in files():
        h = hashlib.sha1()
        with open(os.path.join(ROOT, rel), 'rb') as fh:
            h.update(fh.read())
        m.append((rel, h.hexdigest()))
    return m


def key_of(m):
    h = hashlib.sha1()
    for rel, hx in m:
        h.update(f'{rel}\0{hx}\n'.encode())
    return h.hexdigest()


def missing():
    out = []
    for p in PATTERNS:
        if any(c in p for c in '*?[') : continue
        if not os.path.isfile(os.path.join(ROOT, p)): out.append(p)
    return out


def recorded_keys():
    """(mtime, TAG, key) for every .done that carries a BATTERY KEY line, newest first."""
    rows = []
    for f in glob.glob(os.path.join(A, 'ledger', '*.done')):
        try:
            t = open(f, errors='replace').read()
        except OSError:
            continue
        mm = re.search(r'^BATTERY KEY ([0-9a-f]{40})', t, re.M)
        if mm:
            rows.append((os.path.getmtime(f), os.path.basename(f)[:-5], mm.group(1)))
    return sorted(rows, reverse=True)


def main(argv):
    m = manifest(); k = key_of(m)
    if '--key' in argv:
        print(k); return 0
    if '--count' in argv:
        print(len(m)); return 0
    if '--list' in argv:
        for rel, hx in m: print(f'{hx}  {rel}')
        return 0
    if '--match' in argv:
        for _, tag, kk in recorded_keys():
            if kk == k:
                print(tag); return 0
        print(''); return 0
    if '--write-manifest' in argv:
        tag = argv[argv.index('--write-manifest') + 1]
        with open(os.path.join(A, 'ledger', f'{tag}.keyfiles'), 'w') as fh:
            fh.write(f'# battery {tag} key {k}\n')
            for rel, hx in m: fh.write(f'{hx}  {rel}\n')
        print(k); return 0
    if '--diff' in argv:
        tag = argv[argv.index('--diff') + 1]
        mf = os.path.join(A, 'ledger', f'{tag}.keyfiles')
        if not os.path.isfile(mf):
            print(f'no manifest for {tag} ({mf}); batteries before 2026-10-07 recorded no key', file=sys.stderr); return 1
        old = dict(l.split(None, 1)[::-1] for l in open(mf).read().splitlines() if l and not l.startswith('#'))
        old = {v.strip(): kx for kx, v in [(a, b) for b, a in old.items()]}
        cur = dict(m)
        ch = [r for r in sorted(set(cur) | set(old)) if cur.get(r) != old.get(r)]
        for r in ch: print(('CHANGED ' if r in cur and r in old else 'ADDED   ' if r in cur else 'REMOVED ') + r)
        print(f'{len(ch)} file(s) differ from battery {tag}')
        return 0
    miss = missing()
    print(f'KEY {k}  {len(m)} files' + (f'  ({len(miss)} listed inputs missing: {", ".join(miss)})' if miss else ''))
    for _, tag, kk in recorded_keys()[:3]:
        print(f'  recorded: {tag} {kk[:12]}' + ('  <- IDENTICAL' if kk == k else ''))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
