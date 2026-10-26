#!/usr/bin/env python3
"""apply_SP_LD5a.py -- ROW SP.LD5a (RULING R346, register §1.-1031; PREREG_SP_LD5a.md): the baseline holds the launch real exchange rate -- add-factors
(1-rho_s)*S_GAP on res_AU_S_GAP and lambda_ppp*G_ppp on res_AU_E_L at the launch. auspac_baseline.m only. Usage: apply_SP_LD5a.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_LD5a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
F = 'parity/auspac_baseline.m'
t = (root / F).read_text(encoding='utf-8'); assert 'ROW SP.LD3a' in t and 'ROW SP.LD5a' not in t, 'apply_SP_LD5a: needs SP.LD3a, not yet LD5a'
a = ("            fprintf('  %-14s G = %+8.4f  the price-law star rebase (ROW SP.LD3a, launch quarter): add-factor %+.6f on %s\\n', PL{kpl, 5}, Gpl, afpl, PL{kpl, 1});\n"
     "        end\n    end\n")
rep(F, a, a +
    "    % ⭐⭐ ROW SP.LD5a (R346, register §1.-1031; PREREG_SP_LD5a.md): THE LAUNCH REAL EXCHANGE RATE IS HELD, DECAYING (v2, R347) -- the SP.LD2a/LD3a rule and the RBA's forecast\n"
    "    % convention (the exchange rate unchanged). On the real-TWI history the gap is ~ -22.5 at the launch; zeroed at the launch it decayed at rho_s 0.775 and\n"
    "    % the A$ fell ~17 % in six quarters (SP.LD4, §1.-1030). Two constant add-factors: (1-rho_s)*S_GAP_launch on res_AU_S_GAP (the gap holds its launch\n"
    "    % value absent shocks) and lambda_ppp*G_ppp on res_AU_E_L (the PPP leg's launch gap). AUSPAC_REBASE_RER=0 disables.\n"
    "    if ~strcmp(getenv('AUSPAC_REBASE_RER'), '0')\n"
    "        jsg = find(strcmp(exon, 'res_AU_S_GAP'), 1); jel = find(strcmp(exon, 'res_AU_E_L'), 1);\n"
    "        assert(~isempty(jsg) && ~isempty(jel), 'auspac_baseline ROW SP.LD5a: res_AU_S_GAP / res_AU_E_L not exogenous');\n"
    "        Gsg = dbase_full{'AU_S_GAP'}(last).data;\n"
    "        Gpp = dbase_full{'AU_PCM_AUD_L'}(last).data - dbase_full{'AU_PQ_NM_CYC'}(last).data - dbase_full{'AU_S_BAR'}(last).data;\n"
    "        assert(isfinite(Gsg) && isfinite(Gpp), 'auspac_baseline ROW SP.LD5a: no finite launch-quarter exchange-rate gap');\n"
    "        afsg = (1 - M_.params(strcmp(M_.param_names, 'au_s_rho')))*Gsg; afel = M_.params(strcmp(M_.param_names, 'au_lambda_ppp'))*Gpp;\n"
    "        dcy = 0.92 .^ ((1:size(X0, 1))' - 1);   % v2 (R347): the hold DECAYS at 0.92 a quarter (half-life ~8 q, the RBA forecast horizon); the long run is the model's own\n"
    "        X0(:, jsg) = X0(:, jsg) + afsg*dcy; X0(:, jel) = X0(:, jel) + afel*dcy;\n"
    "        fprintf('  %-14s G = %+8.4f  the real exchange rate held, decaying 0.92 (ROW SP.LD5a v2): add-factor at Q1 %+.6f on res_AU_S_GAP; PPP gap %+.4f, add-factor %+.6f on res_AU_E_L\\n', 'AU_S_GAP', Gsg, afsg, Gpp, afel);\n"
    "    end\n")
if DRY: print('apply_SP_LD5a: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_LD5a: edited', root / rel)
