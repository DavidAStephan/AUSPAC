#!/usr/bin/env python3
"""apply_SP_DN7a.py -- ROW SP.DN7a (R349, register §1.-1038; PREREG_SP_D.md; SCOPE_SP_D_N7.md item 3): AU_TO_GAP, the housing turnover gap, on ABS 6432.0 Table 2 transfer COUNTS.
  AU_TO_GAP history = log of total transfers (30 series: 15 'Number of Established House Transfers' + 15 'Number of Attached Dwelling Transfers', ORIGINAL), seasonally adjusted by ONE additive X-11 pass on
  the logs (build_govt_accounts_q.py's algorithm), less an HP(1600) trend of its own span (the R293 convention): data from 2003Q3, the law before that (no ABS counts; disclosed). FIXED BEFORE THE RUN:
  the file's last quarter (2026Q2, yoy -24.9 %, incomplete: late registrations) is dropped when its year-on-year change is below -15 %, and the gap is carried FLAT to the launch (the N11 flat-tail convention).
  Coefficients unchanged (a_to_stamp = 1.50 is a CLOSED item). res_AU_TO = data minus the law on data lags. NO .mod change (res_AU_TO is already varexo): mod_sha1 is unchanged.
Edits blocks/fiscal.m only, behind AUSPAC_DN7A_TO (default ON; '0' reproduces the record, control C0): an SP.M1a-style overlay BEFORE the M1a residual loop (m1a_rd reads tog(t-1)), the residual store, and controls
(whole-window law reproduction, pre-data history untouched, C0 targets of the scope read in the block frame: res_AU_TO 2003Q4..launch mean -0.0030 sd 0.0675, TO launch -0.0457, res_AU_D2Y same window mean +0.0003
sd 0.0104, D2Y leg Q1 -0.0046, each within 1e-4).
DATA (--data only): the builder data/build_housing_turnover_q.py -> data/housing_turnover_q.csv. It reads ONLY data/abs_rba/abs_6432_643202_transfers.xlsx (already in the repo; no new raw file), finds the 30
columns by EXACT descriptor (never by position), asserts 15+15 and that they are the Tier 0's series IDs, asserts no gap in the quarters, and implements X-11 and HP exactly as tools/sp_d_n7_tier0.py (deterministic, scipy sparse HP).
The other four N7 items (AU_CG_K, AU_I_G_GAP, AU_S_H_GAP, the resource-revenue rule and twins) are closed BY DISCLOSURE: nothing is built for them.
Independent of the other SP.D scripts (fiscal.m is touched by no other SP.D row). Usage: apply_SP_DN7a.py [--root <auspac>] [--dry] [--data]."""
import sys, pathlib, subprocess
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; DATA = '--data' in sys.argv; E = {}
data_root = root.parent / 'data'
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_DN7a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM = 'blocks/fiscal.m'
assert 'ROW SP.DN7a' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_DN7a: sentinel present'
rep(FM, "m1a_rd = zeros(nT,1); m1a_rs = zeros(nT,1); m1a_rf = zeros(nT,1); m1a_rw = zeros(nT,1);\n",
        "% ⭐ ROW SP.DN7a (R349, register §1.-1038; PREREG_SP_D.md): AU_TO_GAP ON DATA -- the housing turnover gap is log SA total transfers (ABS 6432.0 Table 2 counts, 30 series, one additive X-11 pass on logs) less an\n"
        "% HP(1600) trend of its own span (data/build_housing_turnover_q.py -> data/housing_turnover_q.csv), from 2003Q3; the law's history before it (no counts). The incomplete last quarter is dropped in the builder and the gap\n"
        "% carried FLAT to the launch. Coefficients unchanged (a_to_stamp = 1.50 closed). res_AU_TO = data minus the law on data lags (the 2003Q3 residual bridges the law's history to the data). It sits BEFORE the M1a residual\n"
        "% loop because m1a_rd reads tog(t-1). [superseded 2026-10-27, row SP.DN7a] the law's history with a zero residual. AUSPAC_DN7A_TO=0 restores it (control C0).\n"
        "dn7_res = zeros(nT, 1); dn7_on = ~strcmp(getenv('AUSPAC_DN7A_TO'), '0'); dn7_tog0 = tog; dn7_t1 = NaN;\n"
        "if dn7_on\n"
        "    dn7_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'housing_turnover_q.csv'), 'TextType', 'string'), 'housing_turnover_q.csv');\n"
        "    dn7_k = str2double(extractBefore(dn7_T.date, 'Q'))*4 + str2double(extractAfter(dn7_T.date, 'Q')) - 1;\n"
        "    dn7_g = arrayfun(@(k) h2a_pick(dn7_T.to_gap, dn7_k, k), m1a_kr);\n"
        "    dn7_f2 = find(isfinite(dn7_g(1:f7t1)), 1, 'last'); dn7_g(dn7_f2+1:f7t1) = dn7_g(dn7_f2);   % the N11 flat-tail convention\n"
        "    dn7_t1 = find(isfinite(dn7_g), 1);\n"
        "    assert(~isempty(dn7_t1) && dn7_t1 > f7t0 && all(isfinite(dn7_g(dn7_t1:f7t1))), 'fiscal ROW SP.DN7a: the turnover data do not cover the window from their first quarter to the launch');\n"
        "    for t = dn7_t1:f7t1\n"
        "        dn7_res(t) = dn7_g(t) - (pval('au_rho_to')*tog(t-1) + pval('au_a_to_ph')*E2.AU_DLN_PH(t-1) ...\n"
        "                     - pval('au_a_to_stamp')*E2.AU_TAU_STAMP_GAP(t-1) - pval('au_a_to_r')*(E2.AU_I_GAP(t-1)/100));\n"
        "        tog(t) = dn7_g(t);\n"
        "    end\n"
        "end\n"
        "m1a_rd = zeros(nT,1); m1a_rs = zeros(nT,1); m1a_rf = zeros(nT,1); m1a_rw = zeros(nT,1);\n")
rep(FM, "fprintf('fiscal ROW SP.M1c: transfer income on DATA -- residual mean %+.4f sd %.4f\\n', mean(m1c_res(f7t0:f7t1)), std(m1c_res(f7t0:f7t1)));\n",
        "fprintf('fiscal ROW SP.M1c: transfer income on DATA -- residual mean %+.4f sd %.4f\\n', mean(m1c_res(f7t0:f7t1)), std(m1c_res(f7t0:f7t1)));\n"
        "if dn7_on\n"
        "    % ⭐ CONTROLS SP.DN7a (R349): (i) the WHOLE series: before the first data quarter the history is the law's, untouched, and the residual is zero; from it the history IS the data and satisfies the law with its\n"
        "    % residual to 1e-12; (ii) the scope's C0 targets in the block frame (Tier 0 ROW VARIANT: last quarter dropped, flat from 2026Q1), each within 1e-4.\n"
        "    assert(isequaln(tog(1:dn7_t1-1), dn7_tog0(1:dn7_t1-1)) && all(dn7_res(1:dn7_t1-1) == 0), 'fiscal ROW SP.DN7a (C-i): the history before the first data quarter moved');\n"
        "    dn7_chk = nan(nT, 1);\n"
        "    for t = dn7_t1:f7t1\n"
        "        dn7_chk(t) = tog(t) - (pval('au_rho_to')*tog(t-1) + pval('au_a_to_ph')*E2.AU_DLN_PH(t-1) - pval('au_a_to_stamp')*E2.AU_TAU_STAMP_GAP(t-1) - pval('au_a_to_r')*(E2.AU_I_GAP(t-1)/100)) - dn7_res(t);\n"
        "    end\n"
        "    assert(max(abs(dn7_chk(dn7_t1:f7t1))) < 1e-12, 'fiscal ROW SP.DN7a (C-i): AU_TO_GAP does not satisfy its law with its residual (max %.3e)', max(abs(dn7_chk(dn7_t1:f7t1))));\n"
        "    dn7_w = (dn7_t1+1):f7t1;\n"
        "    dn7_tg = [mean(dn7_res(dn7_w)), std(dn7_res(dn7_w)), tog(f7t1), mean(m1a_rd(dn7_w)), std(m1a_rd(dn7_w)), pval('au_a_d2y_to')*tog(f7t1)];\n"
        "    dn7_c0 = [-0.0030, 0.0675, -0.0457, +0.0003, 0.0104, -0.0046];\n"
        "    fprintf('fiscal ROW SP.DN7a: AU_TO_GAP on DATA from %s (bridge residual %+.4f) -- res_AU_TO %s..launch mean %+.4f sd %.4f; TO launch %+.4f; res_AU_D2Y mean %+.4f sd %.4f; D2Y leg Q1 %+.5f\\n', ...\n"
        "        char(dbase.dates(dn7_t1)), dn7_res(dn7_t1), char(dbase.dates(dn7_t1+1)), dn7_tg(1), dn7_tg(2), dn7_tg(3), dn7_tg(4), dn7_tg(5), dn7_tg(6));\n"
        "    % The C0 targets are the 2026Q2 vintage's numbers (the Tier 0 on the record dbase): asserted only for that launch and no AUSPAC_DATA_END; on any later vintage the line above is the report.\n"
        "    if strcmp(char(dbase.dates(f7t1)), '2026Q2') && isempty(getenv('AUSPAC_DATA_END'))\n"
        "        assert(max(abs(dn7_tg - dn7_c0)) < 1e-4, 'fiscal ROW SP.DN7a (C0): the block frame misses the scope''s Tier 0 targets (mean/sd res_AU_TO, TO launch, mean/sd res_AU_D2Y, D2Y leg) %s vs %s', mat2str(dn7_tg, 4), mat2str(dn7_c0, 4));\n"
        "    end\n"
        "end\n")
rep(FM, "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n",
        "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n"
        "dbase.res_AU_TO = dseries(dn7_res, dbase.dates(1), 'res_AU_TO');   % ROW SP.DN7a: data minus the law ([superseded 2026-10-27] zeros)\n")

BUILDER = r'''#!/usr/bin/env python3
"""build_housing_turnover_q.py -- ROW SP.DN7a (R349, register 1.-1038): the HOUSING TURNOVER GAP on ABS 6432.0 (Total Value of Dwellings) Table 2 transfer COUNTS.
RAW file only: data/abs_rba/abs_6432_643202_transfers.xlsx, sheet Data1 (ORIGINAL, quarterly). The 30 columns are found by EXACT descriptor prefix ('Number of Established House Transfers' /
'Number of Attached Dwelling Transfers'), 15 each, never by position; their series IDs are asserted equal to the Tier 0's lists. Total = the sum of the 30 over the quarters ALL of them cover (2003Q3..).
Method (the Tier 0, tools/sp_d_n7_tier0.py): log total -> ONE additive classical X-11 pass on the logs (build_govt_accounts_q.py's algorithm) -> minus an HP(1600) trend of its own span (R293 convention;
data/build_household_bs_q.py's sparse solve). FIXED BEFORE THE RUN: the last quarter is DROPPED when its year-on-year change is below -15 % (late registrations; 2026Q2 is -24.9 %) and the series is
carried flat to the launch by the block. Writes data/housing_turnover_q.csv (date YYYYQn; to_gap, sa_log, transfers). Token 'HOUSING TURNOVER: DONE'. Run from anywhere."""
import csv, datetime, pathlib
import numpy as np, openpyxl, scipy.sparse as sp, scipy.sparse.linalg as spl
HERE = pathlib.Path(__file__).resolve().parent
SRC = HERE / 'abs_rba' / 'abs_6432_643202_transfers.xlsx'
HOUSES = ['A83728543L', 'A83728575F', 'A83728547W', 'A83728579R', 'A83728551L', 'A83728583F', 'A83728555W', 'A83728587R', 'A83728559F', 'A83728591F', 'A83728563W', 'A83728595R', 'A83728567F', 'A83728599X', 'A83728571W']
ATTACHED = ['A83728544R', 'A83728576J', 'A83728548X', 'A83728580X', 'A83728552R', 'A83728584J', 'A83728556X', 'A83728588T', 'A83728560R', 'A83728592J', 'A83728564X', 'A83728596T', 'A83728568J', 'A83728600W', 'A83728572X']
rows = list(openpyxl.load_workbook(SRC, read_only=True, data_only=True)['Data1'].iter_rows(values_only=True))
desc, typ, unit, ids = rows[0], rows[2], rows[1], list(rows[9])
assert ids[0] == 'Series ID' and typ[1] == 'Original'
pick = lambda prefix: [ids[j] for j in range(1, len(ids)) if isinstance(desc[j], str) and desc[j].startswith(prefix) and typ[j] == 'Original' and unit[j] == 'Number']
fh, fa = pick('Number of Established House Transfers'), pick('Number of Attached Dwelling Transfers')
assert len(fh) == 15 and len(fa) == 15, 'C1: %d house / %d attached transfer columns (need 15 / 15)' % (len(fh), len(fa))
assert sorted(fh) == sorted(HOUSES) and sorted(fa) == sorted(ATTACHED), 'C1: the descriptor-found columns are not the Tier 0 series IDs'
body = [r for r in rows[10:] if isinstance(r[0], datetime.datetime)]
key = lambda d: d.year * 4 + (d.month - 1) // 3
ser = {i: {key(r[0]): float(r[ids.index(i)]) for r in body if r[ids.index(i)] not in (None, '')} for i in fh + fa}
ks = sorted(set.intersection(*[set(v) for v in ser.values()])); assert ks == list(range(ks[0], ks[-1] + 1)), 'C2: gap in the quarters'
tot = np.array([sum(ser[i][k] for i in fh + fa) for k in ks])
yoy = tot[-1] / tot[-5] - 1; drop = yoy < -0.15
if drop: ks, tot = ks[:-1], tot[:-1]
def hp(y, lam=1600.0):
    n = len(y); Dm = sp.diags([1.0, -2.0, 1.0], [0, 1, 2], shape=(n - 2, n))
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (Dm.T @ Dm)).tocsc(), y)
    foc = (tau - y) + lam * (Dm.T @ (Dm @ tau)); assert np.max(np.abs(foc)) < 1e-8, 'HP first-order condition'
    return tau
def x11_additive(y):
    n = len(y); kq = np.arange(n) % 4
    def ma2x4(x):
        o = np.full(len(x), np.nan)
        for t in range(2, len(x) - 2): o[t] = (0.5 * x[t-2] + x[t-1] + x[t] + x[t+1] + 0.5 * x[t+2]) / 4.0
        return o
    Tr = ma2x4(y); SI = y - Tr; w = np.array([1, 2, 3, 3, 3, 2, 1]) / 15.0; S1 = np.full(n, np.nan)
    for q in range(4):
        idx = np.array([t for t in range(n) if kq[t] == q and np.isfinite(SI[t])]); v = SI[idx]; s = np.full(len(v), np.nan)
        for i in range(3, len(v) - 3): s[i] = np.dot(w, v[i-3:i+4])
        g = np.where(np.isfinite(s))[0]; s[:g[0]] = s[g[0]]; s[g[-1]+1:] = s[g[-1]]; S1[idx] = s
        for t in range(n):
            if kq[t] == q and not np.isfinite(S1[t]): S1[t] = s[0] if t < idx[0] else s[-1]
    M = ma2x4(S1)
    for t in range(n):
        if not np.isfinite(M[t]): lo = min(max(t - 2, 0), n - 4); M[t] = S1[lo:lo+4].mean()
    return y - (S1 - M)
y = np.log(tot); ysa = x11_additive(y); gap = ysa - hp(ysa)
assert abs(gap.mean()) < 0.05 and 0.05 < gap.std(ddof=1) < 0.2, 'C3: the gap has implausible moments (mean %.4f sd %.4f)' % (gap.mean(), gap.std(ddof=1))
with open(HERE / 'housing_turnover_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'to_gap', 'sa_log', 'transfers'])
    for k, g, s_, t_ in zip(ks, gap, ysa, tot): w.writerow(['%dQ%d' % (k // 4, k % 4 + 1), '%.10f' % g, '%.10f' % s_, '%d' % t_])
print('HOUSING TURNOVER | %dQ%d..%dQ%d (%d q); last quarter %s (yoy %+.1f %%); gap sd %.4f' % (ks[0] // 4, ks[0] % 4 + 1, ks[-1] // 4, ks[-1] % 4 + 1, len(ks), 'DROPPED' if drop else 'kept', 100 * yoy, gap.std(ddof=1)))
print('HOUSING TURNOVER: DONE')
'''
compile(BUILDER, 'build_housing_turnover_q.py', 'exec')
assert (data_root / 'abs_rba' / 'abs_6432_643202_transfers.xlsx').exists(), 'apply_SP_DN7a: the raw ABS 6432 transfers workbook is missing under %s' % data_root
if DRY:
    print('apply_SP_DN7a: DRY -- all anchors found once; %s%s' % (', '.join(sorted(E)), ('; --data would write data/build_housing_turnover_q.py and data/housing_turnover_q.csv' if DATA else '')))
    sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_DN7a: edited', root / rel)
if DATA:
    (data_root / 'build_housing_turnover_q.py').write_text(BUILDER, encoding='utf-8')
    print(subprocess.run([sys.executable, str(data_root / 'build_housing_turnover_q.py')], capture_output=True, text=True, check=True).stdout.strip())
else:
    print('apply_SP_DN7a: data NOT built (run with --data, or write the builder and run it); fiscal.m needs data/housing_turnover_q.csv')
