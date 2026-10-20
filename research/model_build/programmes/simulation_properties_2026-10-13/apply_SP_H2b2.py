#!/usr/bin/env python3
"""apply_SP_H2b2.py -- ROW SP.H2b2 (RULING R290, PREREG_SP_H2b2.md): the mining VA price law's commodity elasticity ESTIMATED on the annual data. In
prices.m STAGE 1, before the law recursion: the FY OLS of the mining VA deflator's relative inflation on the law's commodity regressor; if positive and
|t| >= 1.96, (alpha0, alpha1) = s x ported, s solved so the law simulated on history has the data's FY slope (rho kept); else the ported values stay.
Re-estimated every pilot. Requires apply_SP_H2b.py. Usage: apply_SP_H2b2.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2b2: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PM = 'blocks/prices.m'
s0 = (root / PM).read_text(encoding='utf-8')
assert 'ROW SP.H2b:' in s0, 'apply_SP_H2b2: SP.H2b is not applied'
assert 'ROW SP.H2b2' not in s0, 'apply_SP_H2b2: sentinel present'
rep(PM, "piqm = nan(size(Bq)); piqm(1:i0qm) = 0;          % SS = 0, not AU_PIBAR\n",
        "% ⭐ ROW SP.H2b2 (RULING R290, register §1.-927): the commodity elasticity ESTIMATED on the ANNUAL data (R89; R240's Denton caveat does not apply to\n"
        "% FY benchmarks). [superseded 2026-10-20, row SP.H2b2] alpha0/alpha1 ported from production (1.2194 / -0.0265; annual elasticity 1.40 vs the data's 0.53).\n"
        "h2b2_y  = h2b_pi('defl_mining') - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data;\n"
        "h2b2_x0 = 100*dpcom_f + [NaN; diff(eL)] + 100*eps_id;\n"
        "h2b2_x1 = [NaN; 100*dpcom_f(1:end-1)] + [NaN; NaN; diff(eL(1:end-1))];\n"
        "h2b2_dc = [NaN; diff(pqcyc)];\n"
        "h2b2_ex = arrayfun(@(k) h2a_pick(h2b_T.extrapolated, h2b_k, k), h2a_kr) == 1;\n"
        "h2b2_yr = floor(h2a_kr/4); h2b2_q = mod(h2a_kr, 4) + 1; h2b2_fy = h2b2_yr + (h2b2_q >= 3);\n"
        "h2b2_keep = (h2b2_yr >= 1995) & ~h2b2_ex & isfinite(h2b2_y) & isfinite(h2b2_x0);\n"
        "h2b2 = h2b2_mining_scale(h2b2_y, h2b2_x0, h2b2_x1, h2b2_dc, h2b2_fy, h2b2_keep, port_pqm.au_pqm_rho, port_pqm.au_pqm_alpha0, port_pqm.au_pqm_alpha1);\n"
        "h2b2_t0 = h2b2.slope/h2b2.se; h2b2_tp = (h2b2.slope - h2b2.ported_slope)/h2b2.se;\n"
        "if h2b2.slope > 0 && abs(h2b2_t0) >= 1.96\n"
        "    port_pqm.au_pqm_alpha0 = h2b2.s*port_pqm.au_pqm_alpha0; port_pqm.au_pqm_alpha1 = h2b2.s*port_pqm.au_pqm_alpha1;\n"
        "    h2b2_tag = sprintf('ESTIMATED (ROW SP.H2b2, R290: FY slope %.4f se %.4f, t %.1f vs 0, %.1f vs the ported law''s %.3f; T %d FYs; s %.4f x ported)', ...\n"
        "                       h2b2.slope, h2b2.se, h2b2_t0, h2b2_tp, h2b2.ported_slope, h2b2.T, h2b2.s);\n"
        "else\n"
        "    h2b2_tag = sprintf('PORTED from model_object.json (ROW SP.H2b2, R290: the FY slope %.4f, t %.2f, is not adopted)', h2b2.slope, h2b2_t0);\n"
        "end\n"
        "set_param_value('au_pqm_alpha0', port_pqm.au_pqm_alpha0); set_param_value('au_pqm_alpha1', port_pqm.au_pqm_alpha1);\n"
        "fprintf('prices ROW SP.H2b2: mining commodity elasticity -- %s; data FY slope %.10f fit FY slope %.10f; alpha0 %.4f alpha1 %.4f\\n', h2b2_tag, h2b2.slope, h2b2.fit_slope, ...\n"
        "        port_pqm.au_pqm_alpha0, port_pqm.au_pqm_alpha1);\n"
        "piqm = nan(size(Bq)); piqm(1:i0qm) = 0;          % SS = 0, not AU_PIBAR\n")
rep(PM, "for nmq = {'au_pqm_rho', 'au_pqm_alpha0', 'au_pqm_alpha1'}\n"
        "    fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\\n', ...\n"
        "            nmq{1}, pval(nmq{1}));\nend\n",
        "fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\\n', 'au_pqm_rho', pval('au_pqm_rho'));\n"
        "for nmq = {'au_pqm_alpha0', 'au_pqm_alpha1'}   % ROW SP.H2b2 (R290): the live value and its tag\n"
        "    fprintf(fid, '  %-24s = %+.10f   %s\\n', nmq{1}, pval(nmq{1}), h2b2_tag);\nend\n")
src = (HERE / 'h2b2_mining_scale.m.src').read_text(encoding='utf-8')
if DRY: print('apply_SP_H2b2: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2b2: edited', root / rel)
f = root / 'blocks' / 'h2b2_mining_scale.m'; assert not f.exists(); f.write_text(src, encoding='utf-8'); print('apply_SP_H2b2: created', f)
