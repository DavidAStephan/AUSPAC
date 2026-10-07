#!/usr/bin/env python3
"""apply_DH4.py -- ROW DH4.3 (PREREG_DH4 + Amendment 1): the non-mining VA price host's contemporaneous demand leg calibrated to FR-BDF's
beta2 (wp736 Table 4.4.3 p.42: 0.09 on the aggregate output gap), bridged to the auspac's share-weighted gap: au_pq_ygap_sr = 0.09/w_qn_nm.
Replaces production's wrong-signed, insignificant b2_pQ/w_qn_nm/100. One anchor in prices.m (the port_new entry) plus its report line."""
import sys, pathlib
args = sys.argv[1:]; dry = '--dry' in args
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else pathlib.Path(__file__).resolve().parents[2] / 'auspac'
P = root / 'blocks' / 'prices.m'; t = P.read_text(); PM = root / 'blocks' / 'prices.mod'; tm = PM.read_text()
if 'ROW DH4.3' in t or 'ROW DH4.3' in tm: sys.exit('apply_DH4: REFUSED -- sentinel present')
# the .mod placeholder must match the derived value to 1e-3 (prices.m:1997 asserts it) -- added after abort 1 (evidence/dh4_abort1)
EM = [("au_pq_ygap_sr = -0.001304;  // placeholder; = b2_pQ/w_qn_nm/100, derived in prices.m",
       "au_pq_ygap_sr = 0.154374;  // placeholder; ROW DH4.3 (register 1.-673): = 0.09/w_qn_nm (FR-BDF beta2, CALIBRATED), derived in prices.m")]
E = [("    'au_pq_ygap_sr', pprod('b2_pQ') / pprod('w_qn_nm') / 100, ...     % aggregate->non-mining, then percent->fraction",
      "    'au_pq_ygap_sr', 0.09 / pprod('w_qn_nm'), ...     % ROW DH4.3 (register 1.-673): FR-BDF wp736 Table 4.4.3 beta2 = 0.09 on the AGGREGATE gap, CALIBRATED (production's b2_pQ is wrong-signed and insignificant; the auspac's price speeds are unidentified); /w_qn_nm = aggregate -> the auspac's share-weighted non-mining gap; NO /100 (FR-BDF is log-fraction on both sides)"),
     ("fprintf(fid, '  %-24s = %+.12f <- b2_pQ/w_qn_nm/100   (NEW leg)\\n', ...",
      "fprintf(fid, '  %-24s = %+.12f <- 0.09/w_qn_nm (ROW DH4.3: FR-BDF beta2, CALIBRATED; was b2_pQ/w_qn_nm/100)\\n', ...")]
for o, n in E:
    c = t.count(o)
    if c != 1: sys.exit(f'apply_DH4: REFUSED -- anchor found {c}x: {o[:60]}')
for o, n in EM:
    c = tm.count(o)
    if c != 1: sys.exit(f'apply_DH4: REFUSED -- prices.mod anchor found {c}x')
print('apply_DH4: E0 PASS -- 2 + 1 anchors found exactly once')
if dry: sys.exit(0)
for o, n in E: t = t.replace(o, n, 1)
for o, n in EM: tm = tm.replace(o, n, 1)
P.write_text(t); PM.write_text(tm); print(f'apply_DH4: applied to {P} and {PM}')
