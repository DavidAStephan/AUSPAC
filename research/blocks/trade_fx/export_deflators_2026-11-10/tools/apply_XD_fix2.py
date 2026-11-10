# apply_XD_fix2.py --root <repo> -- programme XD, pilot fix 2 (XDL2 aborted at build_joint's aggregate: "An equation tag must be followed by an
# equation" -- the Dynare 7.0 trap: any [..] on an .inc line is read as a tag, comments included). (a) identities/model.inc: the AU_EN_X comment loses
# its brackets. (b) prices.m: the XD estimates were labelled "ROW DF, R427" by df_est; they carry their own label (the provenance table reads it).
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]
def ed(rel, pairs):
    p = os.path.join(root, rel); t = open(p, encoding='utf-8').read()
    for o, n, k in pairs:
        assert t.count(o) == k, f'apply_XD_fix2: {rel}: anchor found {t.count(o)} times (want {k}): {o[:70]!r}'; t = t.replace(o, n)
    open(p, 'w', encoding='utf-8').write(t); print(f'apply_XD_fix2: {rel}')
ed('auspac/simulation/identities/model.inc', [("EXACT nominal additivity. [superseded 2026-11-10, PROGRAMME XD] AU_X*exp(", "EXACT nominal additivity; superseded 2026-11-10, PROGRAMME XD: AU_X*exp(", 1)])
ed('auspac/blocks/prices.m', [
  ("xd_n = numel(df_T); xd_dd = @(x) [NaN; diff(x)];\n",
   "xd_n = numel(df_T); xd_dd = @(x) [NaN; diff(x)];\n"
   "xd_est = @(nm, st, j, how) sprintf('  %-24s = %+.16g   <- ESTIMATED (PROGRAMME XD: %s; NW t %.2f; n %d, %s..%s)', nm, st.b(j), how, st.t(j), st.n, char(dbase.dates(st.first)), char(dbase.dates(st.last)));\n", 1),
  ("{{df_est(xd_", "{{xd_est(xd_", 0), ("{df_est(xd_", "{xd_est(xd_", 3)])
