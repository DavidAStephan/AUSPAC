#!/usr/bin/env python3
"""apply_SP_LD3a.py -- ROW SP.LD3a (PROVISIONAL RULING R344, register §1.-1024; PREREG_SP_LD3.md): the baseline re-bases five more price laws at the launch
(business investment, dwellings, exports, CPI food; fuel EXCLUDED in v2: its launch quarter carries a real spike the EC should revert) -- the SP.LD2a pattern: a constant add-factor -ecm*G on each law's residual, G its
launch-quarter EC gap. auspac_baseline.m only. Usage: apply_SP_LD3a.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_LD3a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
F = 'parity/auspac_baseline.m'
t = (root / F).read_text(encoding='utf-8'); assert 'ROW SP.LD2a' in t and 'ROW SP.LD3a' not in t, 'apply_SP_LD3a: needs SP.LD2a, not yet LD3a'
a = "        fprintf('  %-14s G = %+8.4f  the non-fuel import-price star rebase (ROW SP.LD2a, launch quarter): add-factor %+.6f on res_AU_PI_M_NE\\n', 'AU_P_M_NE_L', Gm, afm);\n    end\n"
rep(F, a, a +
    "    % ⭐⭐ ROW SP.LD3a (R344, register §1.-1024; PREREG_SP_LD3.md): the SAME rule for the other price laws whose history is data and whose star carries no\n"
    "    % trend (SP.LD3 measured their launch gaps: business investment +33.5, dwellings -43.6, exports +20.2, CPI food -18.6 log points; the\n"
    "    % projected inflation jumped 2-5 %/q). FUEL is NOT re-based (v2): its launch quarter carries a real +38 % spike that the EC should revert. Each law carries -ecm*G on its own residual, G = STAR - w*P_STAR - P at the LAUNCH quarter. AUSPAC_REBASE_PLAWS=0 disables.\n"
    "    if ~strcmp(getenv('AUSPAC_REBASE_PLAWS'), '0')\n"
    "        PL = {'res_AU_PI_IB', 'au_b_ecm_pib', 'AU_P_IB_STAR_L', 'au_pib_wq', 'AU_P_IB_L';\n"
    "              'res_AU_PI_IH', 'au_b_ecm_pih', 'AU_P_IH_STAR_L', 'au_pih_wq', 'AU_P_IH_L';\n"
    "              'res_AU_PI_X', 'au_b_ecm_px', 'AU_P_X_STAR_L', '', 'AU_P_X_L';\n"
    "              'res_AU_PI_AU_FOOD', 'au_food_ecm', 'AU_P_FOOD_STAR_L', '', 'AU_P_FOOD_L'};\n"
    "        for kpl = 1:size(PL, 1)\n"
    "            jpl = find(strcmp(exon, PL{kpl, 1}), 1); assert(~isempty(jpl), 'auspac_baseline ROW SP.LD3a: %s is not exogenous', PL{kpl, 1});\n"
    "            wpl = 1; if ~isempty(PL{kpl, 4}), wpl = M_.params(strcmp(M_.param_names, PL{kpl, 4})); end\n"
    "            Gpl = dbase_full{PL{kpl, 3}}(last).data - wpl*dbase_full{'AU_P_STAR_L'}(last).data - dbase_full{PL{kpl, 5}}(last).data;\n"
    "            assert(isfinite(Gpl), 'auspac_baseline ROW SP.LD3a: no finite launch-quarter EC gap for %s', PL{kpl, 5});\n"
    "            afpl = -M_.params(strcmp(M_.param_names, PL{kpl, 2})) * Gpl; X0(:, jpl) = X0(:, jpl) + afpl;\n"
    "            fprintf('  %-14s G = %+8.4f  the price-law star rebase (ROW SP.LD3a, launch quarter): add-factor %+.6f on %s\\n', PL{kpl, 5}, Gpl, afpl, PL{kpl, 1});\n"
    "        end\n"
    "    end\n")
if DRY: print('apply_SP_LD3a: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_LD3a: edited', root / rel)
