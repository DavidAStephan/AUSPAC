#!/usr/bin/env python3
"""apply_SP_M2.py -- ROW SP.M2 (PREREG_SP_M2.md; RULINGS R304-R306, register §1.-952): the four tax-rate gaps on data (data/tax_rates_q.csv,
data/build_tax_rates_q.py), each law's EXISTING residual set on history (data minus the law on data lags); no declaration change.
  prices.m            AU_TAU_GST_GAP = gst_gap (within-regime, R304); res_pq_taugst
  fiscal_cit_history  AU_TAU_CIT_GAP = cit_gap (company tax / corporate GOS, R305) on the hoist's window
  fiscal.m            STEP E reads the hoisted data (C2c still asserts the two agree); res_fisc_taucit
  dwelling.m          AU_TAU_PROP_GAP = prop_gap / 4 (per QUARTER: the housing user cost is %/q / 100), AU_TAU_STAMP_GAP = stamp_gap (annual rate on the
                      stock; R306), carried flat beyond the stock's end; the identities AU_PH_EQ / AU_UC_H_GAP read them; res_AU_TAU_PROP_GAP / _STAMP_GAP
Usage: apply_SP_M2.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M2: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PR, CH, FM, DW = 'blocks/prices.m', 'blocks/fiscal_cit_history.m', 'blocks/fiscal.m', 'blocks/dwelling.m'
assert 'ROW SP.M2' not in (root / PR).read_text(encoding='utf-8'), 'apply_SP_M2: sentinel present'
READ = ("m2_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');\n"
        "m2_k = str2double(extractBefore(m2_T.date, 'Q'))*4 + str2double(extractAfter(m2_T.date, 'Q')) - 1;\n"
        "m2_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m2_kr = m2_q1(1)*4 + m2_q1(2) - 1 + (0:dbase.nobs-1)';\n"
        "m2_c = @(col) arrayfun(@(k) h2a_pick(m2_T.(col), m2_k, k), m2_kr);\n")
# --- GST (prices.m)
rep(PR, "dbase.AU_TAU_GST_GAP = dseries(tg, dbase.dates(1), 'AU_TAU_GST_GAP');\n",
        "% ⭐ ROW SP.M2 (register §1.-952/-953, R304): DATA OVERLAY -- the GST gap is the indirect-tax rate (GST + sales taxes)/nominal consumption less its\n"
        "% own mean in each tax regime (step at 2000Q3), data/tax_rates_q.csv; res_pq_taugst = data minus the law on data lags. [superseded 2026-10-22, row\n"
        "% SP.M2] the law's history (tg above, ~0 throughout).\n"
        + READ +
        "m2_g = m2_c('gst_gap'); m2_g(~isfinite(Gy)) = NaN; m2_rg = zeros(size(tg));\n"
        "assert(all(isfinite(m2_g(i0g:end))), 'prices ROW SP.M2: the GST data do not cover the window');\n"
        "tg(i0g:end) = m2_g(i0g:end);\n"
        "for t = i0g+1:numel(Gy), if fing(t-1), m2_rg(t) = tg(t) - (rho_gst*tg(t-1) + ay_gst*Gy(t-1)); else, m2_rg(t) = tg(t) - rho_gst*tg(t-1); end, end\n"
        "fprintf('prices ROW SP.M2: the GST gap on DATA (within-regime) -- sd %.5f, residual mean %+.5f sd %.5f\\n', std(tg(i0g:end)), mean(m2_rg(i0g+1:end)), std(m2_rg(i0g+1:end)));\n"
        "dbase.AU_TAU_GST_GAP = dseries(tg, dbase.dates(1), 'AU_TAU_GST_GAP');\n")
rep(PR, "dbase.res_pq_taugst  = dseries(zeros(size(tg)), dbase.dates(1), 'res_pq_taugst');\n",
        "dbase.res_pq_taugst  = dseries(m2_rg, dbase.dates(1), 'res_pq_taugst');   % ROW SP.M2\n")
# --- CIT hoist (fiscal_cit_history.m): the data on the hoist's window
rep(CH, "c24b_db.AU_TAU_CIT_GAP = dseries(c24b_t, c24b_db.dates(1), 'AU_TAU_CIT_GAP');\n",
        "% ⭐ ROW SP.M2 (register §1.-952/-953, R305): the company-tax gap is DATA on the window -- company tax / total corporations' GOS less its mean\n"
        "% (data/tax_rates_q.csv); fiscal.m STEP E reads it and sets res_fisc_taucit. [superseded 2026-10-22, row SP.M2] the law's history (c24b_t above).\n"
        "c24b_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');\n"
        "c24b_kk = str2double(extractBefore(c24b_T.date, 'Q'))*4 + str2double(extractAfter(c24b_T.date, 'Q')) - 1;\n"
        "c24b_q1 = sscanf(char(c24b_db.dates(1)), '%dQ%d'); c24b_kr = c24b_q1(1)*4 + c24b_q1(2) - 1 + (0:c24b_nT-1)';\n"
        "c24b_cd = arrayfun(@(k) h2a_pick(c24b_T.cit_gap, c24b_kk, k), c24b_kr);\n"
        "assert(all(isfinite(c24b_cd(c24b_t0-1:c24b_t1))), 'fiscal_cit_history ROW SP.M2: the company-tax data do not cover the window');\n"
        "c24b_t(c24b_t0-1:c24b_t1) = c24b_cd(c24b_t0-1:c24b_t1);\n"
        "c24b_db.AU_TAU_CIT_GAP = dseries(c24b_t, c24b_db.dates(1), 'AU_TAU_CIT_GAP');\n")
rep(CH, "clear c24b_db c24b_PJ c24b_pp c24b_in c24b_k c24b_nT c24b_ok c24b_t0 c24b_t1 c24b_rho c24b_a c24b_yg c24b_t c24b_q",
        "clear c24b_db c24b_PJ c24b_pp c24b_in c24b_k c24b_nT c24b_ok c24b_t0 c24b_t1 c24b_rho c24b_a c24b_yg c24b_t c24b_q c24b_T c24b_kk c24b_q1 c24b_kr c24b_cd")
# --- CIT in fiscal.m STEP E
rep(FM, "m1b_rt = zeros(nT,1); m1b_rb = zeros(nT,1); m1b_rw = zeros(nT,1);\n",
        "m1b_rt = zeros(nT,1); m1b_rb = zeros(nT,1); m1b_rw = zeros(nT,1);\n"
        "% ROW SP.M2 (register §1.-953, R305): the company-tax gap is the hoisted DATA (fiscal_cit_history.m); the loop sets its law's residual.\n"
        "m2_cit = dbase.AU_TAU_CIT_GAP.data; tCIT(p0) = m2_cit(p0); m2_rc = zeros(nT,1);\n")
rep(FM, "    tCIT(t) = pval('au_rho_tau_CIT')*tCIT(t-1) + pval('au_cit_ygap')*ygl;\n",
        "    m2_rc(t) = m2_cit(t) - (pval('au_rho_tau_CIT')*tCIT(t-1) + pval('au_cit_ygap')*ygl); tCIT(t) = m2_cit(t);   % ROW SP.M2: the data, its residual\n")
rep(FM, "dbase.res_fisc_taucit = dseries(zeros(nT,1), dbase.dates(1), 'res_fisc_taucit');\n",
        "dbase.res_fisc_taucit = dseries(m2_rc, dbase.dates(1), 'res_fisc_taucit');   % ROW SP.M2\n")
# --- land tax and stamp duty (dwelling.m)
rep(DW, "dbase.AU_TAU_PROP_GAP  = dseries(zeros(nT_hp,1), dbase.dates(1), 'AU_TAU_PROP_GAP');\n"
        "dbase.AU_TAU_STAMP_GAP = dseries(zeros(nT_hp,1), dbase.dates(1), 'AU_TAU_STAMP_GAP');\n",
        "% ⭐ ROW SP.M2 (register §1.-952/-953, R306): DATA -- land tax and stamp duty as rates on the household residential stock (5232), each less an\n"
        "% HP(1600) trend of its own data (data/tax_rates_q.csv); the property-tax gap PER QUARTER (/4: the housing user cost is %/q / 100), the stamp gap\n"
        "% an annual rate on the stock; carried flat beyond the stock's end; residuals = data minus each AR law. [superseded 2026-10-22, row SP.M2] zero.\n"
        + READ.replace('dbase.nobs', 'nT_hp') +
        "m2_pp = m2_c('prop_gap')/4; m2_sp = m2_c('stamp_gap');   % the /4 bridge visible\n"
        "f2 = find(isfinite(m2_pp), 1, 'last'); m2_pp(f2+1:end) = m2_pp(f2); f2 = find(isfinite(m2_sp), 1, 'last'); m2_sp(f2+1:end) = m2_sp(f2);\n"
        "assert(all(isfinite([m2_pp; m2_sp])), 'dwelling ROW SP.M2: the property-tax data do not cover the window');\n"
        "dbase.AU_TAU_PROP_GAP  = dseries(m2_pp, dbase.dates(1), 'AU_TAU_PROP_GAP');\n"
        "dbase.AU_TAU_STAMP_GAP = dseries(m2_sp, dbase.dates(1), 'AU_TAU_STAMP_GAP');\n"
        "dbase.res_AU_TAU_PROP_GAP  = dseries([0; m2_pp(2:end) - port_hp.au_rho_tau_prop*m2_pp(1:end-1)], dbase.dates(1), 'res_AU_TAU_PROP_GAP');\n"
        "dbase.res_AU_TAU_STAMP_GAP = dseries([0; m2_sp(2:end) - port_hp.au_rho_tau_stamp*m2_sp(1:end-1)], dbase.dates(1), 'res_AU_TAU_STAMP_GAP');\n"
        "fprintf('dwelling ROW SP.M2: land tax / stamp duty on DATA -- sd %.6f / %.6f\\n', std(m2_pp), std(m2_sp));\n")
rep(DW, "                - port_hp.au_theta_stamp*zeros(nT_hp-1,1);\n",
        "                - port_hp.au_theta_stamp*m2_sp(1:end-1);   % ROW SP.M2: the stamp gap is data\n")
rep(DW, "           + zeros(nT_hp-1,1) ...\n",
        "           + m2_pp(2:end) ...   % ROW SP.M2: the property-tax gap is data\n")
if DRY: print('apply_SP_M2: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M2: edited', root / rel)
