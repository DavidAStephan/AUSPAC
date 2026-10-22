#!/usr/bin/env python3
"""apply_SP_M9.py -- ROW SP.M9 (PREREG_SP_M9.md; RULING R308, register §1.-956): the unemployment rate's history is the ABS rate. build_dbase.m: AU_U_GAP =
the OBSERVED rate less the NAIRU (so AU_U = AU_UBAR + AU_U_GAP = the ABS rate); supply.m: res_AU_U_GAP (declared, zero on history until now) = the observed
gap minus the u-gap identity, set on the dbase; control C1 INVERTED (arm A: the shipped history = the observed gap, ~0; arm B: the identity's residual, which
must now be live). The identity, its coefficients and every declaration unchanged. Usage: apply_SP_M9.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M9: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD, SU = 'data/build_dbase.m', 'blocks/supply.m'
assert 'ROW SP.M9' not in (root / SU).read_text(encoding='utf-8'), 'apply_SP_M9: sentinel present'
rep(BD, "fprintf('build_dbase ROW NL3-B1: exact vs retired u-gap max|d| %.4f pp, sd ratio %.4f\\n', ...\n"
        "    max(abs(AU_U_GAP - ugap_lin_ctl), [], 'omitnan'), std(AU_U_GAP, 'omitnan')/std(ugap_lin_ctl, 'omitnan'));\n",
        "fprintf('build_dbase ROW NL3-B1: exact vs retired u-gap max|d| %.4f pp, sd ratio %.4f\\n', ...\n"
        "    max(abs(AU_U_GAP - ugap_lin_ctl), [], 'omitnan'), std(AU_U_GAP, 'omitnan')/std(ugap_lin_ctl, 'omitnan'));\n"
        "% ⭐ ROW SP.M9 (register §1.-956/-957, R308): the unemployment GAP's history is the OBSERVED rate (AU_U still holds the ABS rate here, line 472) less the\n"
        "% NAIRU, so AU_U = AU_UBAR + AU_U_GAP below IS the ABS rate; the identity's value is kept (m9_id) and the gap between the two is res_AU_U_GAP's history\n"
        "% (supply.m). [superseded 2026-10-22, row SP.M9] the identity's value as the history (up to 0.87 pp from the ABS rate).\n"
        "m9_id = AU_U_GAP;\n"
        "AU_U_GAP = AU_U - AU_UBAR; AU_U_GAP(~isfinite(m9_id)) = NaN;   % the same finite quarters as the identity\n"
        "assert(isequal(isfinite(AU_U_GAP), isfinite(m9_id)), 'build_dbase ROW SP.M9: the observed gap does not cover the identity''s quarters');\n"
        "fprintf('build_dbase ROW SP.M9: the u-gap history is the OBSERVED gap -- minus the identity: mean %+.4f sd %.4f max|.| %.4f pp\\n', ...\n"
        "    mean(AU_U_GAP - m9_id, 'omitnan'), std(AU_U_GAP - m9_id, 'omitnan'), max(abs(AU_U_GAP - m9_id), [], 'omitnan'));\n")
rep(SU, "c1_A  = dbase.AU_U_GAP.data(c1ok) - idty;                                   % shipped\n"
        "c1_B  = (dbase.AU_U_OBS.data(c1ok) - dbase.AU_UBAR.data(c1ok)) - idty;      % retired\n",
        "% ⭐ ROW SP.M9 (register §1.-957, R308): THE ARMS INVERT -- the shipped history is now the OBSERVED gap, so arm A tests it against the observed gap\n"
        "% (~0) and arm B is the residual the identity now carries (must be live). [superseded 2026-10-22, row SP.M9] arm A shipped - identity, arm B observed -\n"
        "% identity.\n"
        "c1_A  = dbase.AU_U_GAP.data(c1ok) - (dbase.AU_U_OBS.data(c1ok) - dbase.AU_UBAR.data(c1ok));   % shipped vs observed\n"
        "c1_B  = dbase.AU_U_GAP.data(c1ok) - idty;                                                       % the identity's residual\n"
        "m9_res = zeros(dbase.nobs, 1); m9_res(c1ok) = c1_B;\n"
        "dbase.res_AU_U_GAP = dseries(m9_res, dbase.dates(1), 'res_AU_U_GAP');   % ROW SP.M9: the identity's residual on history (zero in simulation)\n")
rep(SU, "    'supply C1 arm A: the shipped AU_U_GAP history does NOT satisfy its own identity (max %.3e) — the repoint did not land', ...\n",
        "    'supply C1 arm A (ROW SP.M9): the shipped AU_U_GAP history is NOT the observed gap (max %.3e) — the R308 repoint did not land', ...\n")
rep(SU, "fprintf(fid, '  arm A  shipped history satisfies the identity : sd %.3e  max %.3e pp\\n', std(c1_A), max(abs(c1_A)));\n"
        "fprintf(fid, '  arm B  RETIRED history against the same identity: sd %.4f  max %.4f pp\\n', std(c1_B), max(abs(c1_B)));\n",
        "fprintf(fid, '  (ROW SP.M9, R308) arm A  shipped history = the OBSERVED gap : sd %.3e  max %.3e pp\\n', std(c1_A), max(abs(c1_A)));\n"
        "fprintf(fid, '  (ROW SP.M9, R308) arm B  the identity''s residual res_AU_U_GAP on history: sd %.4f  max %.4f pp\\n', std(c1_B), max(abs(c1_B)));\n")
rep(SU, "fprintf(fid, '  ⭑ Had the history been left on the observed gap, res_AU_U_GAP would have\\n');\n"
        "fprintf(fid, '  absorbed that wedge and the identity would have been decoration.\\n');\n",
        "fprintf(fid, '  ⭑ Since ROW SP.M9 (R308) the history IS the observed gap and res_AU_U_GAP carries the wedge on history (zero in simulation:\\n');\n"
        "fprintf(fid, '  the identity still determines the gap in every projection). [superseded 2026-10-22] the history was the identity''s value.\\n');\n")
rep(BD, "cand     = find(isfinite(AU_U_GAP) & isfinite(AU_K) & isfinite(L_act) & isfinite(AU_YER));\n[~, ibase] = min(abs(AU_U_GAP(cand)));  ibase = cand(ibase);\n",
        "% ROW SP.M9 (Addendum A, register §1.-958): the CES base quarter stays chosen on the IDENTITY's gap (m9_id) -- R308 ruled the unemployment HISTORY,\n"
        "% not the potential-output normalisation; on the observed gap the base would move (79 -> 132) and re-normalise potential (C-IB below would STOP).\n"
        "cand     = find(isfinite(m9_id) & isfinite(AU_K) & isfinite(L_act) & isfinite(AU_YER));\n[~, ibase] = min(abs(m9_id(cand)));  ibase = cand(ibase);\n")
if DRY: print('apply_SP_M9: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M9: edited', root / rel)
