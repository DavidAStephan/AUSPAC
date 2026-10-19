#!/usr/bin/env python3
"""apply_K5_AUD.py -- R285 (principal: "Re-derive K5 for an A$ target"; reopens R207's K5 premise; PREREG_K5_AUD.md; register §1.-922): W3E-R's K5
known-answer control, re-derived so it holds whether the mining target reads the US$ commodity price (the record) or the real A$ price (SP.H5).
K5's purpose (SPEC_W3E_R §133/§258): the root instrument reads the RIGHT host's target and recovers an EXACT root. Re-derived as:
  K5a      the instrument's AU_IB_M target path equals its reconstruction from the solved paths through the live target formula,
           cf_load*(1 - s_rent)*(dev AU_PCOM_L + dev AU_S_GAP/100 [the A$ term, only when AU_PCOM_AUD_L is in the model]) -- 1e-10 relative;
  K5a-neg  (A$ target only) dropping the exchange-rate term breaks the match by > 1e-6 relative -- the control SEES that channel;
  K5a-idx  the reconstruction does NOT match another host's target (AU_IB_NM) -- a wrong index is separated (the purpose SPEC §133 names);
  K5b      the same root measure on the COMMODITY component alone is 1 - au_lambda_pcom within 1e-3 (the exact root), ELS undisturbed;
  K5-neg   unchanged (level-fed > 0.999).
On the record (no A$ term) K5a + K5b reduce to the old K5 (the target IS the commodity component). Usage: [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_K5_AUD: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PG = 'gates/pf_gates_auspac.m'
assert 'R285' not in (root / PG).read_text(encoding='utf-8'), 'apply_K5_AUD: sentinel present'
rep(PG, "w3gk = w3G{w3kb}; w3lk = w3LV{w3kb};\n"
        "w3r5 = (max(abs(w3gk(56:60))) / max(abs(w3gk(21:60))))^(1/35);\n"
        "w3k5 = abs(w3r5 - (1 - pval('au_lambda_pcom'))) <= 1e-3 && w3del < 1e-12;\n",
        "w3gk = w3G{w3kb}; w3lk = w3LV{w3kb};\n"
        "% ⚖ R285 (register §1.-922, PREREG_K5_AUD.md): K5 RE-DERIVED for a target that may read the real A$ commodity price (SP.H5). [superseded 2026-10-19,\n"
        "% R285] K5 measured the root of AU_IB_M's target directly against 1 - au_lambda_pcom, which assumes the target is the commodity component ALONE.\n"
        "w3cf = pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')); w3dvx = @(nm) w3sol{1,3}(strcmp(M_.endo_names, nm), S.mlP+(1:W3R_T)) - w3sol{1,2}(strcmp(M_.endo_names, nm), S.mlP+(1:W3R_T));\n"
        "w3aud = any(strcmp(M_.endo_names, 'AU_PCOM_AUD_L'));\n"
        "w3cP = w3cf*w3dvx('AU_PCOM_L'); w3cS = 0*w3cP; if w3aud, w3cS = w3cf*w3dvx('AU_S_GAP')/100; end\n"
        "w3rec = w3cP + w3cS; w3sc = max(abs(w3lk));\n"
        "w3k5a = max(abs(w3lk - w3rec)) <= 1e-10*w3sc;                                      % K5a: the target IS the formula's reconstruction\n"
        "w3k5an = ~w3aud || max(abs(w3lk - w3cP)) > 1e-6*w3sc;                                % K5a-neg (A$ only): dropping the FX term breaks it\n"
        "w3kn = find(strcmp(w3h, 'AU_IB_NM'), 1); w3k5ai = max(abs(w3LV{w3kn} - w3rec)) > 1e-6*w3sc;   % K5a-idx: another host's target does not match\n"
        "w3gP = [w3cP(1), diff(w3cP)];\n"
        "w3r5 = (max(abs(w3gP(56:60))) / max(abs(w3gP(21:60))))^(1/35);                       % K5b: the commodity component's root\n"
        "w3k5 = w3k5a && w3k5an && w3k5ai && abs(w3r5 - (1 - pval('au_lambda_pcom'))) <= 1e-3 && w3del < 1e-12;\n"
        "frep('  W3E-R K5a target = reconstruction %.1e (rel) -- %s | K5a-neg (A$ term dropped) %s | K5a-idx (AU_IB_NM) %s\\n', max(abs(w3lk - w3rec))/w3sc, ...\n"
        "     strrep(strrep(char(string(w3k5a)), 'true', 'PASS'), 'false', 'FAILS'), ternary_s(w3aud, w3k5an, 'FIRES', 'DOES NOT FIRE', 'n/a (no A$ term)'), ...\n"
        "     strrep(strrep(char(string(w3k5ai)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));\n")
rep(PG, "frep('  W3E-R K5 known root AU_IB_M %.5f vs %.5f (max|dev AU_ELS_L| %.1e) -- %s | level-fed (arithmetic sanity) %.5f -- %s\\n', ...\n",
        "frep('  W3E-R K5 known root (commodity component of AU_IB_M''s target) %.5f vs %.5f (max|dev AU_ELS_L| %.1e) -- %s | level-fed (arithmetic sanity) %.5f -- %s\\n', ...\n")
if DRY: print('apply_K5_AUD: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_K5_AUD: edited', root / rel)
(root / 'gates' / 'ternary_s.m').write_text(
    "function s = ternary_s(applies, flag, yes, no, na)\n"
    "% ternary_s -- R285 (register §1.-922): the K5a-neg print -- na when the test does not apply, else yes/no on flag.\n"
    "if ~applies, s = na; elseif flag, s = yes; else, s = no; end\n"
    "end\n", encoding='utf-8')
print('apply_K5_AUD: wrote', root / 'gates' / 'ternary_s.m')
