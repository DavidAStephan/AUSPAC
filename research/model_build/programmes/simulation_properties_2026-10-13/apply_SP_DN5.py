#!/usr/bin/env python3
"""apply_SP_DN5.py -- ROW SP.DN5 (R349, register §1.-1038; PREREG_SP_D.md; SCOPE_SP_D_N4_N6.md N5): AU_PI_W_NMK, the non-market wage inflation that is AU_PI_G's only driver, is
the public-sector WPI (ABS 6345 THRPEB, SA, SECTOR 2 = Public: CL_SECTOR 1 Private / 2 Public / 7 Private and Public, from the ABS codelist) from 1997Q4; before it the law history stands
(smoothed AU_W, residual 0 -- 11 quarters of the 1995Q1+ window, disclosed). res_AU_PI_W_NMK = data minus the law on data lags; res_AU_PI_G recomputes (the SP.H2b loop reads pwn).
Concept (scope recommendation (a)): WPI public -- rates of pay, not earnings; (b) Labour Account COE per non-market employee is the rejected alternative (quarterly sd 1.39 vs 0.25).
DATA (built by this script ONLY with --data, never otherwise): data/abs_rba/abs_6345_wpi_sector_sa_q_2026q2_raw.csv (the ABS:WPI(1.2.0) SDMX download of 2026-10-27, copied from
evidence/sp_d_t0/raw_abs/ -- its URL is in SOURCES.txt) and the builder data/build_wpi_public_q.py -> data/wpi_public_q.csv (date YYYYQn; wpi_public, wpi_total, wpi_private).
After --data run once:  python3 data/build_wpi_public_q.py   (the apply script runs it for you under --data).  SINGLE VINTAGE: the builder reads the new raw file only. The scope's Tier 0
spliced the fetched 2026Q2 growth onto the OLDER repo vintage's level; the new file carries later SA revisions (<= 0.2 index points), so history growth differs from the Tier 0 by up to
0.18 %/q in single quarters and the 1997Q4+ mean/sd read 0.8096 / 0.2498 (Tier 0: 0.8085 / 0.2522); the prereg restates the bars on the single vintage and says so.
Edits blocks/prices.m only (overlay after the pwn loop, residual store, T13-C1 and T13-C4 restated, one report line). Switch AUSPAC_DN5_WNMK (default ON; '0' reproduces the record).
Independent of the other SP.D scripts (anchors disjoint from SP.DN4 / SP.DN6). Usage: apply_SP_DN5.py [--root <auspac>] [--dry] [--data]."""
import sys, pathlib, shutil, subprocess
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; DATA = '--data' in sys.argv; E = {}
data_root = root.parent / 'data'
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_DN5: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PM = 'blocks/prices.m'
assert 'ROW SP.DN5' not in (root / PM).read_text(encoding='utf-8'), 'apply_SP_DN5: sentinel present'
rep(PM, "pgg = nan(size(Bq)); pgg(1:g13_i0-1) = 0;\n",
        "% ⭐ ROW SP.DN5 (R349, register §1.-1038; PREREG_SP_D.md): DATA OVERLAY -- AU_PI_W_NMK is the NON-MARKET wage inflation (production's pi_w_nmk), and its data is the ABS public-sector WPI\n"
        "% (6345.0 THRPEB, SA, SECTOR 2; data/build_wpi_public_q.py -> data/wpi_public_q.csv): 100*dlog from 1997Q4. Before it the law history stands (smoothed AU_W, residual 0). The residual on\n"
        "% history = data minus the law on data lags (res_AU_PI_W_NMK; the law needs it after the overlay) and res_AU_PI_G recomputes below because the SP.H2b loop reads pwn. A wage RATE index, not\n"
        "% earnings per employee: disclosed. [superseded 2026-10-27, row SP.DN5] AU_PI_W_NMK = the AR(1) smoother of 100*dlog AU_W with a zero residual (the loop above). AUSPAC_DN5_WNMK=0 restores it.\n"
        "dn5_res = zeros(size(pwn));\n"
        "if ~strcmp(getenv('AUSPAC_DN5_WNMK'), '0')\n"
        "    dn5_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'wpi_public_q.csv'), 'TextType', 'string'), 'wpi_public_q.csv');\n"
        "    dn5_k = str2double(extractBefore(dn5_T.date, 'Q'))*4 + str2double(extractAfter(dn5_T.date, 'Q')) - 1;\n"
        "    dn5_pub = [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(dn5_T.wpi_public, dn5_k, k), h2a_kr)))];\n"
        "    dn5_i1 = find(isfinite(dn5_pub), 1); assert(~isempty(dn5_i1) && dn5_i1 > g13_i0, 'prices ROW SP.DN5: the public WPI does not start after the law history begins');\n"
        "    for t = dn5_i1:numel(Bq)\n"
        "        if g13_ok(t)\n"
        "            assert(isfinite(dn5_pub(t)), 'prices ROW SP.DN5: the public WPI is missing at %s, inside the overlay range', char(dbase.dates(t)));\n"
        "            dn5_res(t) = dn5_pub(t) - (pval('au_rho_wnmk')*pwn(t-1) + (1 - pval('au_rho_wnmk'))*g13_piw(t));\n"
        "            pwn(t) = dn5_pub(t);\n"
        "        else\n"
        "            pwn(t) = pwn(t-1);\n"
        "        end\n"
        "    end\n"
        "    dn5_ok = g13_ok & (1:numel(Bq))' >= dn5_i1;\n"
        "    assert(max(abs(pwn(dn5_ok) - dn5_pub(dn5_ok))) < 1e-10, 'prices ROW SP.DN5 (B1): AU_PI_W_NMK is not the public WPI growth from %s', char(dbase.dates(dn5_i1)));\n"
        "    fprintf('prices ROW SP.DN5: AU_PI_W_NMK on DATA (public WPI) from %s -- mean %+.4f sd %.4f %%/q (1997Q4+), launch %+.4f; residual on data lags mean %+.3f sd %.3f\\n', char(dbase.dates(dn5_i1)), ...\n"
        "        mean(pwn(dn5_ok)), std(pwn(dn5_ok)), pwn(find(dn5_ok, 1, 'last')), mean(dn5_res(dn5_ok)), std(dn5_res(dn5_ok)));\n"
        "end\n"
        "pgg = nan(size(Bq)); pgg(1:g13_i0-1) = 0;\n")
rep(PM, "dbase.res_AU_PI_W_NMK = dseries(zeros(size(Bq)), dbase.dates(1), 'res_AU_PI_W_NMK');\n",
        "dbase.res_AU_PI_W_NMK = dseries(dn5_res, dbase.dates(1), 'res_AU_PI_W_NMK');   % ROW SP.DN5: data minus the law ([superseded 2026-10-27] identically zero)\n")
rep(PM, "        g13c1 = max(g13c1, abs(pwn(t) - (pval('au_rho_wnmk')*pwn(t-1) + (1-pval('au_rho_wnmk'))*g13_piw(t))));\n",
        "        g13c1 = max(g13c1, abs(pwn(t) - (pval('au_rho_wnmk')*pwn(t-1) + (1-pval('au_rho_wnmk'))*g13_piw(t)) - dn5_res(t)));   % ROW SP.DN5: + its residual (the law on data lags)\n")
rep(PM, "assert(max(abs(dbase.res_AU_PI_W_NMK.data)) == 0 && isequal(dbase.res_AU_PI_G.data, h2b_res_g), ...\n"
        "    'prices T13 (C4): res_AU_PI_W_NMK is not identically zero, or res_AU_PI_G is not the SP.H2b data overlay');\n",
        "% ROW SP.DN5 (R349): [superseded 2026-10-27] res_AU_PI_W_NMK identically zero -- it is now EXACTLY the data overlay residual (zero before the public WPI starts, and all zero with AUSPAC_DN5_WNMK=0).\n"
        "assert(isequal(dbase.res_AU_PI_W_NMK.data, dn5_res) && isequal(dbase.res_AU_PI_G.data, h2b_res_g) && (max(abs(dn5_res(1:g13_i0))) == 0), ...\n"
        "    'prices T13 (C4): res_AU_PI_W_NMK is not the SP.DN5 data overlay residual, or res_AU_PI_G is not the SP.H2b data overlay');\n")
rep(PM, "fprintf(fid, '  CONTROL T13-C4 (res_AU_PI_W_NMK EXACTLY zero; res_AU_PI_G = the SP.H2b overlay): PASS\\n');\n",
        "fprintf(fid, '  CONTROL T13-C4 (res_AU_PI_W_NMK = the SP.DN5 public-WPI overlay residual; res_AU_PI_G = the SP.H2b overlay): PASS   [superseded 2026-10-27] res_AU_PI_W_NMK EXACTLY zero\\n');\n")

BUILDER = r'''#!/usr/bin/env python3
"""build_wpi_public_q.py -- ROW SP.DN5 (R349, register 1.-1038): the ABS Wage Price Index, total hourly rates of pay excluding bonuses (THRPEB), seasonally adjusted (TSEST 20), Australia,
by SECTOR: 1 Private, 2 Public, 7 Private and Public (codelist CL_SECTOR of ABS:WPI(1.2.0), read from the ABS structure download, not typed from memory).
RAW file only: data/abs_rba/abs_6345_wpi_sector_sa_q_2026q2_raw.csv (SDMX download of 2026-10-27,
https://data.api.abs.gov.au/rest/data/ABS,WPI,1.2.0/1.THRPEB.1+2+7.TOT.20.AUS.Q?format=csvfile). Writes data/wpi_public_q.csv (date YYYYQn; wpi_public, wpi_total, wpi_private; index levels).
CONTROLS: C1 (the OLD vintage) SECTOR 7 of data/abs_6345_wpi_sector_public_private_sa.csv equals data/abs_rba/abs_6345_wpi_total_sa.csv exactly, so 7 is the total and 2 is public;
C2 the new vintage vs the old on the overlap: max level revision <= 0.25 index points (SA revisions; reported); C3 quarters contiguous, no gaps; C4 private and public growth bracket the total.
Token 'WPI PUBLIC: DONE'. Run from anywhere."""
import csv, pathlib, math
HERE = pathlib.Path(__file__).resolve().parent
RAW = HERE / 'abs_rba' / 'abs_6345_wpi_sector_sa_q_2026q2_raw.csv'
qk = lambda s: (lambda y, q: (int(y), int(q)))(*s.split('-Q'))
def load(path, sector=None):
    s = {}
    for r in csv.DictReader(open(path)):
        if r['INDEX'] != 'THRPEB' or r['TSEST'] != '20' or r['INDUSTRY'] != 'TOT' or r['REGION'] != 'AUS' or r['FREQ'] != 'Q' or not r['OBS_VALUE']: continue
        if sector is None or r['SECTOR'] == sector: s.setdefault(r['SECTOR'], {})[qk(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
    return s
new = load(RAW); assert set(new) == {'1', '2', '7'}, sorted(new)
old = load(HERE / 'abs_6345_wpi_sector_public_private_sa.csv')
tot = {qk(r['TIME_PERIOD']): float(r['OBS_VALUE']) for r in csv.DictReader(open(HERE / 'abs_rba' / 'abs_6345_wpi_total_sa.csv')) if r['OBS_VALUE']}
c1 = max(abs(tot[k] - old['7'][k]) for k in old['7'] if k in tot); n1 = sum(k in tot for k in old['7'])
assert c1 == 0 and n1 >= 100, 'C1: sector 7 is not the total file (max diff %.3f over %d q)' % (c1, n1)
c2 = max(abs(old[s][k] - new[s][k]) for s in ('2', '7') for k in old[s] if k in new[s])
assert c2 <= 0.25, 'C2: revision %.3f index points exceeds 0.25' % c2
ks = sorted(new['2']); idx = [y * 4 + q - 1 for y, q in ks]
assert all(b - a == 1 for a, b in zip(idx, idx[1:])) and set(new['1']) == set(new['2']) == set(new['7']), 'C3: gap in the quarters or sectors differ'
g = lambda s, i: math.log(new[s][ks[i]] / new[s][ks[i - 1]])
c4 = sum(1 for i in range(1, len(ks)) if not (min(g('1', i), g('2', i)) - 0.003 <= g('7', i) <= max(g('1', i), g('2', i)) + 0.003))
assert c4 <= 3, 'C4: the total is outside the private/public bracket in %d quarters' % c4
with open(HERE / 'wpi_public_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'wpi_public', 'wpi_total', 'wpi_private'])
    for k in ks: w.writerow(['%dQ%d' % k, new['2'][k], new['7'][k], new['1'][k]])
print('WPI PUBLIC | %dQ%d..%dQ%d (%d q); C1 sector 7 == total file (%d q, max %.3f); C2 revision vs the old vintage max %.2f index pts; C3 contiguous; C4 %d bracket misses' % (*ks[0], *ks[-1], len(ks), n1, c1, c2, c4))
print('WPI PUBLIC: DONE')
'''
compile(BUILDER, 'build_wpi_public_q.py', 'exec')
RAWSRC = HERE / 'evidence' / 'sp_d_t0' / 'raw_abs' / 'abs_wpi_1.2.0_sector_sa_q_raw.csv'
assert RAWSRC.exists(), 'apply_SP_DN5: the raw ABS file is missing: %s' % RAWSRC
if DRY:
    print('apply_SP_DN5: DRY -- all anchors found once; %s%s' % (', '.join(sorted(E)), ('; --data would write data/abs_rba/abs_6345_wpi_sector_sa_q_2026q2_raw.csv, data/build_wpi_public_q.py, data/wpi_public_q.csv' if DATA else '')))
    sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_DN5: edited', root / rel)
if DATA:
    (data_root / 'abs_rba').mkdir(parents=True, exist_ok=True)
    shutil.copyfile(RAWSRC, data_root / 'abs_rba' / 'abs_6345_wpi_sector_sa_q_2026q2_raw.csv')
    (data_root / 'build_wpi_public_q.py').write_text(BUILDER, encoding='utf-8')
    print(subprocess.run([sys.executable, str(data_root / 'build_wpi_public_q.py')], capture_output=True, text=True, check=True).stdout.strip())
else:
    print('apply_SP_DN5: data NOT built (run with --data, or: copy the raw file and run data/build_wpi_public_q.py); prices.m needs data/wpi_public_q.csv')
