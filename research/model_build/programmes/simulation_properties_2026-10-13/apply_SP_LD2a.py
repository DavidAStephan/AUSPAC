#!/usr/bin/env python3
"""apply_SP_LD2a.py -- ROW SP.LD2a (RULING R343, register §1.-1021; PREREG_SP_LD2a.md): the baseline re-bases the non-fuel import-price law's star at the
launch -- a constant add-factor res_AU_PI_M_NE = -au_pmne_ecm * G on the projection, G the launch-quarter EC gap. auspac_baseline.m only.
Usage: apply_SP_LD2a.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_LD2a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
F = 'parity/auspac_baseline.m'
assert 'ROW SP.LD2a' not in (root / F).read_text(encoding='utf-8'), 'apply_SP_LD2a: already applied'
a = "        fprintf('  %-14s D = %+8.4f  the price-level rebase (ROW RW1c, launch quarter) on res_AU_PQ_O\\n', 'AU_PQ_NM', Dp);\n    end\n"
rep(F, a, a +
    "    % ⭐⭐ ROW SP.LD2a (R343, register §1.-1021; PREREG_SP_LD2a.md): the NON-FUEL IMPORT-PRICE STAR joins the launch rebase. On the data (SP.H2aR5) the\n"
    "    % non-fuel import price sits ~56 % below its ported star -- the relative price trends down and the star carries no trend; the history's law residual\n"
    "    % absorbs the gap, so zeroed at the launch the EC term lifted non-fuel import inflation to +5.6 %/q and imports collapsed (SP.LD2, §1.-1020). The star\n"
    "    % has no residual (an identity), so the HOST carries the add-factor, as res_AU_IG does ('H' mode): -ecm * G with G the LAUNCH-QUARTER EC gap\n"
    "    % (RW1c's convention). OUTSIDE the demand loop: YUP must not move a price law. AUSPAC_REBASE_PMNE=0 disables it.\n"
    "    jpm = find(strcmp(exon, 'res_AU_PI_M_NE'), 1);\n"
    "    if ~isempty(jpm) && ~strcmp(getenv('AUSPAC_REBASE_PMNE'), '0')\n"
    "        Gm = dbase_full{'AU_P_M_NE_STAR_L'}(last).data - dbase_full{'AU_P_STAR_L'}(last).data - dbase_full{'AU_P_M_NE_L'}(last).data;\n"
    "        assert(isfinite(Gm), 'auspac_baseline ROW SP.LD2a: no finite launch-quarter non-fuel import-price EC gap');\n"
    "        afm = -M_.params(strcmp(M_.param_names, 'au_pmne_ecm')) * Gm; X0(:, jpm) = X0(:, jpm) + afm;\n"
    "        fprintf('  %-14s G = %+8.4f  the non-fuel import-price star rebase (ROW SP.LD2a, launch quarter): add-factor %+.6f on res_AU_PI_M_NE\\n', 'AU_P_M_NE_L', Gm, afm);\n"
    "    end\n")
if DRY: print('apply_SP_LD2a: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_LD2a: edited', root / rel)
