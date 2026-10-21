#!/usr/bin/env python3
"""apply_SP_H5F.py -- ROW SP.H5F (PREREG_SP_H5F.md; R291 item 3, audit H5 remainder): the oil, fuel and foreign-competitor price levels (mining.m B1) and the
nominal exchange rate AU_E_L (prices.m PHASE B) on data (data/foreign_prices_q.csv, data/build_foreign_prices_q.py). Levels zero at the first quarter
(the accumulators) / at the law's own seed (AU_E_L, so B-C2 holds); residuals on history = data minus the law; res_AU_P_OIL_USD_L ADDED (mining.mod).
Usage: apply_SP_H5F.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
PARTS = set(sys.argv[sys.argv.index('--parts') + 1].split(',')) if '--parts' in sys.argv else {'oil', 'fuel', 'pcmf', 'el'}   # Addendum B: per-object split
assert PARTS <= {'oil', 'fuel', 'pcmf', 'el'}, PARTS
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H5F: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
MM, MD, PM = 'blocks/mining.m', 'blocks/mining.mod', 'blocks/prices.m'
assert 'ROW SP.H5F' not in (root / MM).read_text(encoding='utf-8'), 'apply_SP_H5F: sentinel present'
assert 'h2c_pi = @(col)' in (root / PM).read_text(encoding='utf-8'), 'apply_SP_H5F: SP.H2c is not applied'

rep(MM, "dbase.res_AU_PCM_F_L      = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_PCM_F_L');\n",
        "dbase.res_AU_PCM_F_L      = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_PCM_F_L');\n"
        "% ⭐ ROW SP.H5F (register §1.-931, audit H5 remainder): the three foreign price LEVELS on data (data/foreign_prices_q.csv): oil = real Brent, fuel = the\n"
        "% 6457 fuel import price in real US$, PCM_F = the trading-partner price behind the RBA real TWI. Zero at the first quarter (this accumulator family's\n"
        "% convention), carried flat beyond the data; residuals on history = the data's change minus the law's increment. On history the laws' increments\n"
        "% double-count the commodity change (AU_DPCOM = dAU_PCOM_L and dAU_PCOM_BAR = dAU_PCOM_L, register §1.-930); the residuals absorb it.\n"
        "% [superseded 2026-10-21, row SP.H5F] the cumulated law increments above.\n"
        "h5f_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'foreign_prices_q.csv'), 'TextType', 'string'), 'foreign_prices_q.csv');\n"
        "h5f_k = str2double(extractBefore(h5f_T.date, 'Q'))*4 + str2double(extractAfter(h5f_T.date, 'Q')) - 1;\n"
        "h5f_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); h5f_kr = h5f_q1(1)*4 + h5f_q1(2) - 1 + (0:dbase.nobs-1)';\n"
        "for h5f_c = {" + ', '.join(c for p, c in (('oil', "{'AU_P_OIL_USD_L', 'oil_usd_real', b1_oil_inc, 'res_AU_P_OIL_USD_L'}"), ('fuel', "{'AU_P_FUEL_USD_L', 'fuel_usd_real', b1_fuel_inc, 'res_AU_P_FUEL_USD_L'}"), ('pcmf', "{'AU_PCM_F_L', 'pf_tp', b1_pcmf_inc, 'res_AU_PCM_F_L'}")) if p in PARTS) + "}\n"
        "    h5f = h5f_c{1}; h5f_lv = arrayfun(@(k) h2a_pick(h5f_T.(h5f{2}), h5f_k, k), h5f_kr);\n"
        "    h5f_f1 = find(isfinite(h5f_lv), 1); h5f_f2 = find(isfinite(h5f_lv), 1, 'last');\n"
        "    assert(~isempty(h5f_f1) && h5f_f1 == 1, 'mining ROW SP.H5F: %s does not cover the first dbase quarter', h5f{2});\n"
        "    h5f_lv(h5f_f2+1:end) = h5f_lv(h5f_f2); h5f_lv = h5f_lv - h5f_lv(1);\n"
        "    h5f_res = [0; diff(h5f_lv)] - [0; h5f{3}(2:end)];\n"
        "    dbase.(h5f{1}) = dseries(h5f_lv, dbase.dates(1), h5f{1}); dbase.(h5f{4}) = dseries(h5f_res, dbase.dates(1), h5f{4});\n"
        "    fprintf('mining ROW SP.H5F: %s on DATA (%s) -- residual mean %+.3f sd %.3f\\n', h5f{1}, h5f{2}, mean(h5f_res(2:end)), std(h5f_res(2:end)));\n"
        "end\n")
rep(MD, "  AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)\n                 + 100*AU_DPCOM\n                 + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1));\n",
        "  AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)\n                 + 100*AU_DPCOM\n                 + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))\n"
        "  // ROW SP.H5F (register §1.-931): the residual that carries real Brent on history; zero in simulation\n"
        "                 + res_AU_P_OIL_USD_L;\n")
rep(MD, "res_AU_P_FUEL_USD_L    // production's eps_pfuel  (au_pac.mod:2657)\n",
        "res_AU_P_FUEL_USD_L    // production's eps_pfuel  (au_pac.mod:2657)\nres_AU_P_OIL_USD_L\n")

if 'el' in PARTS: rep(PM, "h2c_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2c_T.(col), h2c_k, k), h2a_kr)))];\n",
        "h2c_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2c_T.(col), h2c_k, k), h2a_kr)))];\n"
        "% ⭐ ROW SP.H5F (register §1.-931): the nominal TWI for AU_E_L's history (data/foreign_prices_q.csv, data/build_foreign_prices_q.py).\n"
        "h5f_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'foreign_prices_q.csv'), 'TextType', 'string'), ...\n"
        "                   'foreign_prices_q.csv');\n"
        "h5f_k = str2double(extractBefore(h5f_T.date, 'Q'))*4 + str2double(extractAfter(h5f_T.date, 'Q')) - 1;\n")
if 'el' in PARTS: rep(PM, "eL(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN;\n",
        "% ⭐ ROW SP.H5F: DATA OVERLAY -- AU_E_L = -100*log nominal TWI (A$ per foreign currency, the PPP leg's convention), shifted to the law's own seed at\n"
        "% i0c (so B-C2, the PPP disequilibrium exactly zero there, holds); AU_PCM_AUD_L recomputed; res_AU_E_L = data minus the law on data lags.\n"
        "% [superseded 2026-10-21, row SP.H5F] the law history with res_AU_E_L identically zero.\n"
        "h5f_tw = -arrayfun(@(k) h2a_pick(h5f_T.twi_nom, h5f_k, k), h2a_kr); h5f_res_e = zeros(size(eL));\n"
        "assert(isfinite(h5f_tw(i0c)), 'prices ROW SP.H5F: the nominal TWI is missing at the PPP seed quarter');\n"
        "eL(i0c:end) = h5f_tw(i0c:end) - h5f_tw(i0c) + eL(i0c); pcmA(i0c:end) = pcmf(i0c:end) + eL(i0c:end);\n"
        "for t = i0c+1:numel(Bq)\n"
        "    if isfinite(eL(t)) && isfinite(eL(t-1))\n"
        "        d_sg = sgp(t) - sgp(t-1);   if ~isfinite(d_sg), d_sg = 0; end\n"
        "        d_sb = sbr(t) - sbr(t-1);   if ~isfinite(d_sb), d_sb = 0; end\n"
        "        ppp  = pcmA(t-1) - pqcyc(t-1) - sbr(t-1); if ~isfinite(ppp), ppp = 0; end\n"
        "        h5f_res_e(t) = eL(t) - (eL(t-1) + d_sg + d_sb - port_pib.au_lambda_ppp*ppp);\n"
        "    end\n"
        "end\n"
        "fprintf('prices ROW SP.H5F: AU_E_L on DATA (nominal TWI) -- residual mean %+.3f sd %.3f\\n', mean(h5f_res_e(i0c+1:end), 'omitnan'), std(h5f_res_e(i0c+1:end), 'omitnan'));\n"
        "eL(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN;\n")
if 'el' in PARTS: rep(PM, "dbase.res_AU_E_L   = dseries(zeros(size(eL)), dbase.dates(1), 'res_AU_E_L');\n",
        "dbase.res_AU_E_L   = dseries(h5f_res_e, dbase.dates(1), 'res_AU_E_L');   % ROW SP.H5F: data minus the law\n")
if DRY: print('apply_SP_H5F: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H5F: edited', root / rel)
