#!/usr/bin/env python3
"""apply_SP_M4.py -- ROW SP.M4 (PREREG_SP_M4.md; R291 item 4, audit M4): the cash rate's level history equals the data. build_dbase.m SAVES its anchor path
AU_IBAR (the anchor law's own path from the early-1990s level, against which AU_I_GAP is built); financial.m KEEPS it (asserting the law with a zero residual)
instead of overwriting it with the constant au_iss_dom, so AU_I_AU = AU_I_GAP + AU_IBAR is the data. Usage: apply_SP_M4.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD, FM = 'data/build_dbase.m', 'blocks/financial.m'
assert 'ROW SP.M4' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_M4: sentinel present'
rep(BD, "         'AU_PITAR_EFF', ...   % ROW N3.4\n",
        "         'AU_PITAR_EFF', ...   % ROW N3.4\n"
        "         'AU_IBAR', ...        % ROW SP.M4 (register §1.-932): the anchor path AU_I_GAP is built against, saved so AU_I_AU = AU_I_GAP + AU_IBAR is the data\n")
rep(BD, "                 AU_PITAR_EFF ...   % ROW N3.4\n",
        "                 AU_PITAR_EFF ...   % ROW N3.4\n                 AU_IBAR ...        % ROW SP.M4: the matrix column for the name above\n")
rep(FM, "dbase.AU_IBAR     = anch(port_f.au_iss_dom);       dbase.AU_IBAR.rename_('AU_IBAR');\n",
        "% ⭐ ROW SP.M4 (register §1.-932, audit M4): AU_IBAR's history is build_dbase's anchor path -- the one AU_I_GAP is built against -- so the level\n"
        "% AU_I_AU = AU_I_GAP + AU_IBAR (below) is the data cash rate. It IS the anchor law's own path (production i_ss = au_iss_dom, lambda_ibar = au_lam_ibar_dom),\n"
        "% asserted here with a ZERO residual. [superseded 2026-10-21, row SP.M4] dbase.AU_IBAR = anch(port_f.au_iss_dom), which put the level 0.25 %/q below the\n"
        "% data in 1993.\n"
        "assert(any(strcmp(dbase.name, 'AU_IBAR')) && all(isfinite(dbase.AU_IBAR.data)), 'financial ROW SP.M4: build_dbase did not save the anchor path AU_IBAR');\n"
        "m4_ib = dbase.AU_IBAR.data; m4_res = m4_ib(2:end) - (port_f.au_lam_ibar_dom*m4_ib(1:end-1) + (1 - port_f.au_lam_ibar_dom)*port_f.au_iss_dom);\n"
        "assert(max(abs(m4_res)) < 1e-12, 'financial ROW SP.M4: the saved AU_IBAR does not satisfy the anchor law (max residual %.3e)', max(abs(m4_res)));\n"
        "fprintf('financial ROW SP.M4: AU_IBAR history = the anchor law''s path, %.4f (first) -> %.4f (launch) %%/q, law residual %.1e\\n', m4_ib(1), m4_ib(end), max(abs(m4_res)));\n")
if DRY: print('apply_SP_M4: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M4: edited', root / rel)
