#!/usr/bin/env python3
"""apply_F1.py -- ROW F1 (register 1.-587): the G host's growth MOMENTUM is removed, au_g_pac_L1 0.85 -> 0 (IMPOSED, disclosed).

Production's rho_g = 0.85 (au_pac.mod:1474) is a "calibrated structural device" (au_pac.mod:3090); on the auspac's own history the
momentum estimates -0.154 (t -1.44), insignificant and opposite-signed (rows/ROW_F1.md s1). With it, G's law has COMPLEX roots
(1.80, -0.85; modulus 0.922, period 28.7 q) and a one-quarter res_AU_G overshoots 32 % below baseline (P0.6, register 1.-585).
The class's G shock is an AR(1) in the level (FR-BDF 2026 s4.4, rho 0.9) or sustained (ECB-MC Fig 13). au_ecm_pac_g stays 0.05
(production's; unidentified, t -0.44) -- NOT moved by this row.

Edits auspac/blocks/fiscal.m (the port struct and the report's provenance section) and the comment map in fiscal.mod.
Usage: python3 apply_F1.py [--root <auspac dir>]   (the root is REQUIRED to be explicit for a scratch clone)."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'auspac'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW F1 (register 1.-587)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_F1: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_F1: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_F1: edited {rel} ({len(pairs)} anchors)')


edit('blocks/fiscal.m', [
    ("port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', g_bgp_n10b);",
     "% " + SENT + ": au_g_pac_L1 is IMPOSED 0, no longer production's rho_g 0.85 -- the growth momentum is data-rejected on the auspac's history\n"
     "% (-0.154, t -1.44) and it alone gives G's law complex roots (a one-quarter res_AU_G overshoots 32 % below baseline, P0.6). The class's\n"
     "% G shock is an AR(1) in the LEVEL (FR-BDF 2026 s4.4) or sustained (ECB-MC Fig 13). au_ecm_pac_g stays production's b0_g (unidentified).\n"
     "port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', 0, 'au_g_g', g_bgp_n10b);", 1, 'port struct'),
    ("fprintf(fid, '  %-24s = %+.10f   <- rho_g  on the DEVIATION (dlog G(-1) - g_g/100)\\n', 'au_g_pac_L1', pval('au_g_pac_L1'));\n",
     "", 1, 'L1 report line (moved to an imposed section below)'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n', string(port_g_ok));\n",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; ecm and g_g are production''s) : %s\\n', string(port_g_ok));\n"
     "fprintf(fid, 'imposed (disclosed):\\n');   % " + SENT + "\n"
     "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (ROW F1): production''s rho_g 0.85 is a calibrated device, data-rejected here\\n', 'au_g_pac_L1', pval('au_g_pac_L1'));\n"
     "fprintf(fid, '    (auspac history 1995Q3-2026Q1, NW(4): momentum -0.154 t -1.44; ECM -0.0054 t -0.44). With it the law had COMPLEX roots\\n');\n"
     "fprintf(fid, '    and a one-quarter res_AU_G overshot 32 %% below baseline; the class G shock is an AR(1) in the level (FR-BDF s4.4).\\n');\n"
     "fprintf(fid, 'estimated:\\n');\n", 1, 'report provenance'),
])
edit('blocks/fiscal.mod', [
    ("  //   rho_g 0.85 -> au_g_pac_L1 on the DEVIATION (dlog G(-1) - g_g/100)   1:1\n",
     "  //   rho_g 0.85 -> au_g_pac_L1 on the DEVIATION (dlog G(-1) - g_g/100)   1:1 until " + SENT + ": IMPOSED 0 since (see fiscal.m)\n", 1, 'comment map'),
])
print('apply_F1: done')
