#!/usr/bin/env python3
"""apply_nojvm_digest.py -- Tier D design Phase 3 (2026-11-05): the nine java.security.MessageDigest sites become auspac_md(alg), the same
update/digest calls, so the code runs under `matlab -nojvm`. With the JVM auspac_md delegates to Java (byte-identical hashes). Anchors asserted."""
import pathlib, sys
R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else pathlib.Path('/Users/davidstephan/Documents/AUSPAC')
SITES = {'auspac/probes/sector_layer_probe.m': 1, 'auspac/probes/sdn_share_path.m': 1, 'auspac/probes/io_account_probe.m': 1,
         'auspac/parity/auspac_baseline.m': 2, 'auspac/probes/unconditional_close.m': 1, 'auspac/model/pf_exhibit_setup.m': 1,
         'auspac/model/pf_uref_auspac.m': 1, 'auspac/data/build_sector_layer.m': 1}
for f, n in SITES.items():
    p = R / f; t = p.read_text(); k = t.count('java.security.MessageDigest.getInstance(')
    assert k == n, f'{f}: {k} digest sites, expected {n}'
    p.write_text(t.replace('java.security.MessageDigest.getInstance(', 'auspac_md(')); print(f'{f}: {n} site(s)')
print('apply_nojvm_digest: DONE')
