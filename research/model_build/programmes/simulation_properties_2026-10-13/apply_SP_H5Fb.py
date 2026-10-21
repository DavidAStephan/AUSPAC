#!/usr/bin/env python3
"""apply_SP_H5Fb.py -- ROW SP.H5F-b (PREREG_SP_H5F.md Addendum C): the foreign-competitor price AU_PCM_F_L and the nominal exchange rate AU_E_L on data, NET
of the steady-state inflation trends the laws carry (the PPP leg works in de-drifted prices: AU_PQ_NM_CYC is the domestic price net of the target, the PCM_F law
moves only with US inflation's deviation from pi_ss_us, the AU_E_L law has no drift):
  AU_PCM_F_L = 100*log(trading-partner price) - pi_ss_us * (quarters since the first)            (zero at the first quarter)
  AU_E_L     = -100*log(nominal TWI) - (pi_ss_au - pi_ss_us) * (quarters since i0c), at the law's own seed at i0c (B-C2 holds)
so AU_PCM_AUD_L - AU_PQ_NM_CYC - AU_S_BAR is stationary (the trends cancel; it is the data real-rate gap up to the CPI-vs-VA price level). Residuals = data minus
the law. Requires apply_SP_H5F.py --parts oil,fuel. Usage: apply_SP_H5Fb.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H5Fb: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
MM, PM = 'blocks/mining.m', 'blocks/prices.m'
sm = (root / MM).read_text(encoding='utf-8')
assert 'ROW SP.H5F' in sm and "'AU_PCM_F_L', 'pf_tp'" not in sm, 'apply_SP_H5Fb: needs SP.H5F-a (oil, fuel) and not PCM_F'
assert 'ROW SP.H5F-b' not in sm, 'apply_SP_H5Fb: sentinel present'
rep(MM, "    fprintf('mining ROW SP.H5F: %s on DATA (%s) -- residual mean %+.3f sd %.3f\\n', h5f{1}, h5f{2}, mean(h5f_res(2:end)), std(h5f_res(2:end)));\nend\n",
        "    fprintf('mining ROW SP.H5F: %s on DATA (%s) -- residual mean %+.3f sd %.3f\\n', h5f{1}, h5f{2}, mean(h5f_res(2:end)), std(h5f_res(2:end)));\nend\n"
        "% ⭐ ROW SP.H5F-b (register §1.-931, PREREG_SP_H5F Addendum C): the foreign-competitor price on data NET of pi_ss_us -- the PCM_F law moves only with US\n"
        "% inflation's DEVIATION from its steady state, so its history is the trading-partner price behind the RBA real TWI less that trend. Zero at the first quarter.\n"
        "h5fb_lv = arrayfun(@(k) h2a_pick(h5f_T.pf_tp, h5f_k, k), h5f_kr); h5fb_f2 = find(isfinite(h5fb_lv), 1, 'last');\n"
        "assert(isfinite(h5fb_lv(1)), 'mining ROW SP.H5F-b: the trading-partner price does not cover the first dbase quarter');\n"
        "h5fb_lv(h5fb_f2+1:end) = h5fb_lv(h5fb_f2); h5fb_lv = h5fb_lv - h5fb_lv(1) - pval('au_piss_us')*(0:dbase.nobs-1)';\n"
        "h5fb_res = [0; diff(h5fb_lv)] - [0; b1_pcmf_inc(2:end)];\n"
        "dbase.AU_PCM_F_L = dseries(h5fb_lv, dbase.dates(1), 'AU_PCM_F_L'); dbase.res_AU_PCM_F_L = dseries(h5fb_res, dbase.dates(1), 'res_AU_PCM_F_L');\n"
        "fprintf('mining ROW SP.H5F-b: AU_PCM_F_L on DATA net of pi_ss_us -- residual mean %+.3f sd %.3f\\n', mean(h5fb_res(2:end)), std(h5fb_res(2:end)));\n")
rep(PM, "h2c_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2c_T.(col), h2c_k, k), h2a_kr)))];\n",
        "h2c_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2c_T.(col), h2c_k, k), h2a_kr)))];\n"
        "% ⭐ ROW SP.H5F-b (register §1.-931): the nominal TWI for AU_E_L's history (data/foreign_prices_q.csv, data/build_foreign_prices_q.py).\n"
        "h5f_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'foreign_prices_q.csv'), 'TextType', 'string'), ...\n"
        "                   'foreign_prices_q.csv');\n"
        "h5f_k = str2double(extractBefore(h5f_T.date, 'Q'))*4 + str2double(extractAfter(h5f_T.date, 'Q')) - 1;\n")
rep(PM, "eL(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN;\n",
        "% ⭐ ROW SP.H5F-b (PREREG_SP_H5F Addendum C): DATA OVERLAY -- AU_E_L = -100*log nominal TWI (A$ per foreign currency) NET of the steady-state inflation\n"
        "% differential (pi_ss_au - pi_ss_us per quarter; the law has no drift and the PPP leg's domestic price is net of the target), at the law's own seed at i0c\n"
        "% (B-C2 holds); AU_PCM_AUD_L recomputed; res_AU_E_L = data minus the law on data lags. [superseded 2026-10-21, row SP.H5F-b] res_AU_E_L identically zero.\n"
        "h5f_tw = -arrayfun(@(k) h2a_pick(h5f_T.twi_nom, h5f_k, k), h2a_kr) - (pprod('pi_ss_au') - pprod('pi_ss_us'))*((1:numel(Bq))' - i0c); h5f_res_e = zeros(size(eL));\n"
        "assert(isfinite(h5f_tw(i0c)), 'prices ROW SP.H5F-b: the nominal TWI is missing at the PPP seed quarter');\n"
        "eL(i0c:end) = h5f_tw(i0c:end) - h5f_tw(i0c) + eL(i0c); pcmA(i0c:end) = pcmf(i0c:end) + eL(i0c:end);\n"
        "for t = i0c+1:numel(Bq)\n"
        "    if isfinite(eL(t)) && isfinite(eL(t-1))\n"
        "        d_sg = sgp(t) - sgp(t-1);   if ~isfinite(d_sg), d_sg = 0; end\n"
        "        d_sb = sbr(t) - sbr(t-1);   if ~isfinite(d_sb), d_sb = 0; end\n"
        "        ppp  = pcmA(t-1) - pqcyc(t-1) - sbr(t-1); if ~isfinite(ppp), ppp = 0; end\n"
        "        h5f_res_e(t) = eL(t) - (eL(t-1) + d_sg + d_sb - port_pib.au_lambda_ppp*ppp);\n"
        "    end\n"
        "end\n"
        "fprintf('prices ROW SP.H5F-b: AU_E_L on DATA (nominal TWI net of the steady-state inflation differential) -- residual mean %+.3f sd %.3f; PPP gap at launch %+.3f\\n', ...\n"
        "        mean(h5f_res_e(i0c+1:end), 'omitnan'), std(h5f_res_e(i0c+1:end), 'omitnan'), pcmA(find(isfinite(pcmA) & isfinite(pqcyc), 1, 'last')) - pqcyc(find(isfinite(pcmA) & isfinite(pqcyc), 1, 'last')) - sbr(find(isfinite(pcmA) & isfinite(pqcyc), 1, 'last')));\n"
        "eL(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN;\n")
rep(PM, "dbase.res_AU_E_L   = dseries(zeros(size(eL)), dbase.dates(1), 'res_AU_E_L');\n",
        "dbase.res_AU_E_L   = dseries(h5f_res_e, dbase.dates(1), 'res_AU_E_L');   % ROW SP.H5F-b: data minus the law\n")
if DRY: print('apply_SP_H5Fb: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H5Fb: edited', root / rel)
