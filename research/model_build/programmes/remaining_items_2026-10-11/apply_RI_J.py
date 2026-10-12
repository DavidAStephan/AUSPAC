#!/usr/bin/env python3
"""apply_RI_J.py -- ROW RI.J (PREREG_RI_J.md, R208): the S_GAP law's NFA loading at the reference comparator's point estimate. financial.m
sets au_s_nfa = (1 - rho_s)*alpha with alpha = 5.0e-4 (long-run loading 0.050; the ported 8.44e-4 gave 0.084), CALIBRATED: the NFA gap is
identically zero on the dd history (R36), so the coefficient is unidentified there; the comparator (+0.050, s.e. 0.050) rejects neither.
Usage: python3 apply_RI_J.py [--root <auspac dir>] [--dry]. Anchors asserted once; a second run refuses on the sentinel ROW RI.J."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
p = root / 'blocks' / 'financial.m'; s = p.read_text(encoding='utf-8')
assert 'ROW RI.J' not in s, 'apply_RI_J: sentinel present -- refusing a second run'
R = [("set_param_value('au_s_nfa', (1 - pprod('rho_s'))*pprod('alpha_s_nfa'));   % ONE constant: production's (1-rho_s)*alpha_s_nfa\n",
      "% ⭐ ROW RI.J (register §1.-800, PREREG_RI_J.md, R208): alpha CALIBRATED at 5.0e-4, the reference's direct comparator's point estimate\n"
      "% (long-run loading 0.050, s.e. 0.050; §5.36, §1.-790); the port's 8.44e-4 (0.084) and zero are both inside that interval and the dd data\n"
      "% cannot identify it (the NFA gap is identically zero on history, R36). Zero was measured first and fails D0 (the NFA stock loses its\n"
      "% exchange-rate stabiliser); the point estimate shortens the RER's NFA-leg tail by about a third (Tier 0, evidence/ri_b).\n"
      "ri_j_alpha_s_nfa = 5.0e-4;\n"
      "set_param_value('au_s_nfa', (1 - pprod('rho_s'))*ri_j_alpha_s_nfa);   % (1-rho_s)*alpha, alpha CALIBRATED (ROW RI.J)\n"),
     ("                abs(pval('au_s_nfa') - (1 - pprod('rho_s'))*pprod('alpha_s_nfa'))]);\n",
      "                abs(pval('au_s_nfa') - (1 - pprod('rho_s'))*ri_j_alpha_s_nfa)]);   % ROW RI.J\n"),
     ("fprintf(fid, '  PORTED (LADDER ROW 3.7): alpha_s_nfa %+.6f -> au_s_nfa = (1-rho_s)*alpha_s_nfa = %+.6e on 100*(AU_NFA_GDP(-1) - AU_NFA_BAR(-1));\\n', ...\n        pprod('alpha_s_nfa'), pval('au_s_nfa'));\n",
      "fprintf(fid, '  IMPOSED (ROW RI.J, R208: calibrated at the reference comparator''s point estimate; the reference''s alpha_s_nfa %+.6f is not used): alpha %+.6f -> au_s_nfa = (1-rho_s)*alpha = %+.6e on 100*(AU_NFA_GDP(-1) - AU_NFA_BAR(-1));\\n', ...\n        pprod('alpha_s_nfa'), ri_j_alpha_s_nfa, pval('au_s_nfa'));\n")]
for a, b in R:
    n = s.count(a); assert n == 1, ('apply_RI_J: anchor found %dx' % n, a[:80]); s = s.replace(a, b)
if '--dry' in sys.argv: print('apply_RI_J: DRY -- %d anchors once' % len(R)); sys.exit(0)
p.write_text(s, encoding='utf-8'); print('apply_RI_J: edited', p)
