#!/usr/bin/env python3
"""apply_DP5.py -- ROW DP5 (R142, PREREG_DP5.md): the market employment host's short-run growth leg reads MARKET GVA growth,
diff(log(AU_Q_NM)) -- the host's own coverage -- instead of total GDP growth, and au_n_dy / au_n_pac_L1 are RE-ESTIMATED by the SAME
conditional NLS path as ROW L1 (employment.m; EC speed fixed at b0_n). R89: adopted iff |t| >= 1.96 -- the PREREG makes an insignificant
au_n_dy a REVERT, not a landing at 0.
  A blocks/employment.mod : varexo AU_YER -> AU_Q_NM (its only reader was this leg; a declared-but-unread exogenous is a Dynare error);
                            the host leg au_n_dy*diff(log(AU_YER)) -> au_n_dy*diff(log(AU_Q_NM)).
  B blocks/employment.m   : the estimation mask also requires AU_Q_NM; the dy tag names the regressor; a report line prints it.
  C data/build_dbase.m    : AU_Q_NM on the dbase BEFORE the employment block -- the ABS sector panel's q_market column ($bn), the SAME
                            column build_sector_layer.m reads (the E4c precedent: an identity's history reconstructed once).
  D data/build_sector_layer.m : CONTROL C-DP5 -- where the dbase already carries AU_Q_NM, the layer's series equals it to 1e-10 on every
                            quarter both are finite (the pre-block history IS the layer's).
Every anchor asserted exactly once; a sentinel refuses a second run. Usage: apply_DP5.py [--root <dd_twin dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
SENT = 'ROW DP5 (R142'
F = {'mod': root/'blocks'/'employment.mod', 'm': root/'blocks'/'employment.m', 'db': root/'data'/'build_dbase.m', 'sl': root/'data'/'build_sector_layer.m'}
T = {k: p.read_text() for k, p in F.items()}
if any(SENT in t for t in T.values()): sys.exit('apply_DP5: REFUSED -- sentinel present (already applied)')
E = {
 'mod': [
  ("AU_NSTAR_MKT_L   // ROW IG5: labour-supply-consistent market employment (simulation/identities), the O-target driver\nAU_YER\n",
   "AU_NSTAR_MKT_L   // ROW IG5: labour-supply-consistent market employment (simulation/identities), the O-target driver\n"
   "AU_Q_NM   // ROW DP5 (R142, register 1.-683): MARKET GVA, the host's own coverage (was AU_YER, whose only reader was the growth leg)\n"),
  ("  + au_n_dy*diff(log(AU_YER))\n",
   "  + au_n_dy*diff(log(AU_Q_NM))   // ROW DP5 (R142, register 1.-683): market GVA growth, not total GDP -- the government's own production employs AU_N_NMK, not this host\n"),
 ],
 'm': [
  ("ok       = find(isfinite(dbase.AU_N_MKT.data) & isfinite(dbase.AU_YER.data) ...\n",
   "ok       = find(isfinite(dbase.AU_N_MKT.data) & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_Q_NM.data) ...   % ROW DP5 (R142): the growth leg's regressor is market GVA\n"),
  ("dy_live = 0; dy_tag = sprintf('IMPOSED 0 (ROW L1: conditional NLS %+.4f, t %.2f < 1.96)', cdy, tdy);\n"
   "if abs(tdy) >= 1.96, dy_live = cdy; dy_tag = sprintf('ESTIMATED (ROW L1, R89: NLS conditional on the fixed EC speed, t %.2f)', tdy); end\n",
   "dy_live = 0; dy_tag = sprintf('IMPOSED 0 (ROW L1: conditional NLS %+.4f, t %.2f < 1.96; ROW DP5 R142: regressor dlog AU_Q_NM)', cdy, tdy);\n"
   "if abs(tdy) >= 1.96, dy_live = cdy; dy_tag = sprintf('ESTIMATED (ROW L1, R89: NLS conditional on the fixed EC speed, t %.2f; ROW DP5 R142: regressor dlog AU_Q_NM, market GVA)', tdy); end\n"
   "fprintf('employment ROW DP5 (R142): growth leg on dlog AU_Q_NM; conditional NLS au_n_dy %+.6f (t %.2f), au_n_pac_L1 %+.6f (t %.2f); rangePAC %s..%s\\n', cdy, tdy, cL1, tL1, char(rangePAC(1)), char(rangePAC(end)));\n"),
 ],
 'db': [
  ("fprintf('build_dbase IG5-D at %s: employment shares (ABS Labour Account) mining %.4f | non-market %.4f | farm %.4f | market %.4f\\n', char(dbase.dates(iE)), es.m(iE), es.nmk(iE), es.ag(iE), es.mkt(iE));\n",
   "fprintf('build_dbase IG5-D at %s: employment shares (ABS Labour Account) mining %.4f | non-market %.4f | farm %.4f | market %.4f\\n', char(dbase.dates(iE)), es.m(iE), es.nmk(iE), es.ag(iE), es.mkt(iE));\n"
   "% ROW DP5 (R142, register 1.-683): MARKET GVA on the dbase BEFORE the employment block, whose host's growth leg reads it at PILOT step 7b\n"
   "% (the sector layer runs at 6y/6z). The ABS panel's q_market column, the SAME column build_sector_layer.m reads; its CONTROL C-DP5\n"
   "% asserts the layer's series equals this one to 1e-10 wherever both are finite.\n"
   "QNM5 = align_on(sk3, SP3.q_market, mk) / M_PER_BN;\n"
   "assert(sum(isfinite(QNM5)) >= 100 && all(QNM5(isfinite(QNM5)) > 0), 'build_dbase ROW DP5: market GVA is not a positive $bn series with >= 100 quarters');\n"
   "dbase.AU_Q_NM = dseries(QNM5, dbase.dates(1), 'AU_Q_NM');\n"),
 ],
 'sl': [
  ("tot = zeros(n, 1);\nfprintf('build_sector_layer: sector | finite quarters",
   "% ROW DP5 (R142, register 1.-683) CONTROL C-DP5: build_dbase.m put AU_Q_NM on the dbase for the employment block (PILOT 7b); the\n"
   "% layer's series (the same panel column) must equal it wherever both are finite, or the host was estimated on a different object.\n"
   "if any(strcmp(dbase.name, 'AU_Q_NM'))\n"
   "    qpre5 = dbase.AU_Q_NM.data; ok5 = isfinite(qpre5) & isfinite(QNM);\n"
   "    assert(sum(ok5) >= 100 && max(abs(qpre5(ok5) - QNM(ok5))) < 1e-10, 'build_sector_layer ROW DP5 C-DP5: the pre-block AU_Q_NM (build_dbase) differs from the layer''s (max %.3e over %d q)', max(abs(qpre5(ok5) - QNM(ok5))), sum(ok5));\n"
   "    fprintf('build_sector_layer ROW DP5 C-DP5: pre-block AU_Q_NM = the layer''s to %.1e over %d quarters\\n', max(abs(qpre5(ok5) - QNM(ok5))), sum(ok5));\n"
   "end\n"
   "tot = zeros(n, 1);\nfprintf('build_sector_layer: sector | finite quarters"),
 ],
}
for k, ed in E.items():
    for old, new in ed:
        n = T[k].count(old)
        if n != 1: sys.exit(f'apply_DP5: REFUSED -- anchor found {n}x in {F[k].name}: {old[:80]!r}')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for ed in E.values():
    for _, new in ed:
        if BAD.search(new): sys.exit('apply_DP5: REFUSED -- a new line carries a Check T claim phrase')
print('apply_DP5: E0 PASS -- 2 + 2 + 1 + 1 anchors found exactly once; no Check T phrase in the new text')
if dry: sys.exit(0)
for k, ed in E.items():
    for old, new in ed: T[k] = T[k].replace(old, new, 1)
    F[k].write_text(T[k])
print('apply_DP5: applied to ' + ', '.join(str(p) for p in F.values()))
