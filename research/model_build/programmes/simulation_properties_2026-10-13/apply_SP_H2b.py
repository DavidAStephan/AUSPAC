#!/usr/bin/env python3
"""apply_SP_H2b.py -- ROW SP.H2b (PREREG_SP_H2b.md; audit H2 under R272/R277): the SECTOR VALUE-ADDED price histories are the SP.P1d industry
deflators (data/au_industry_deflators_q.csv), not the ported laws run with a zero residual. H2a's pattern: each law's history is replaced by the data,
the level re-accumulates from the law's own seed, the law's residual on history = data minus the law on data lags (zero in simulation).
  mining      prices.m STAGE 1: AU_PI_Q_M = 100*dlog defl_mining - pi_ss_au - AU_PITAR_DEV; a residual res_AU_PI_Q_M is ADDED to the law (prices.mod)
  dwellings   dwelling_deflator.m (pilot 7a) and dwelling.m (its rebuild) through blocks/h2b_dwelling_overlay.m: AU_PI_Q_DW = 100*dlog defl_dwellings - AU_PIBAR
              - AU_PITAR_DEV; res_AU_PI_Q_DW = data - law
  non-market  prices.m T13: AU_PI_G = 100*dlog defl_nonmarket; res_AU_PI_G = data - law
  agriculture build_sector_layer.m + identities: VN_AG reads a time-varying add-factor AU_PADJ_AG (new exogenous) in place of AU_PADJ_NM
Usage: apply_SP_H2b.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}; NEW = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2b: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PM, PD, DD, DW, SL, IM, IX = ('blocks/prices.m', 'blocks/prices.mod', 'blocks/dwelling_deflator.m', 'blocks/dwelling.m', 'data/build_sector_layer.m',
                              'simulation/identities/model.inc', 'simulation/identities/exogenous.inc')
assert 'ROW SP.H2b' not in (root / PM).read_text(encoding='utf-8'), 'apply_SP_H2b: sentinel present'

# ---- prices.m: the industry-deflator reader, beside H2a's
rep(PM, "h2a_pi = @(col) [NaN; 100*diff(log(h2a_lv(col)))];\n",
        "h2a_pi = @(col) [NaN; 100*diff(log(h2a_lv(col)))];\n"
        "% ⭐ ROW SP.H2b (register §1.-926, audit H2): the SECTOR VA deflators the sector price laws stand for -- the SP.P1d build (5204 FY current-price\n"
        "% benchmarks on 5206 T6 SA volumes, Denton within the year; 2025Q3..2026Q2 extrapolated with the benchmark ratio held), data/au_industry_deflators_q.csv.\n"
        "h2b_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), ...\n"
        "                   'au_industry_deflators_q.csv');\n"
        "h2b_k = str2double(extractBefore(h2b_T.date, 'Q'))*4 + str2double(extractAfter(h2b_T.date, 'Q')) - 1;\n"
        "h2b_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2b_T.(col), h2b_k, k), h2a_kr)))];\n")

# ---- prices.m: MINING (STAGE 1), after the law recursion and its NaN mask
rep(PM, "nonev = ~okqm; nonev(1:i0qm) = false;     % §8.4, on the LAW's own evaluability mask\npiqm(nonev) = NaN; pqml(nonev) = NaN;\n",
        "nonev = ~okqm; nonev(1:i0qm) = false;     % §8.4, on the LAW's own evaluability mask\npiqm(nonev) = NaN; pqml(nonev) = NaN;\n"
        "% ⭐ ROW SP.H2b: DATA OVERLAY -- the mining VA deflator relative to the trend (AU_P_QM_L + AU_PTREND_L is the mining price level in\n"
        "% build_sector_layer.m, and dAU_PTREND_L = pi_ss_au + AU_PITAR_DEV); the level re-accumulates from the seed; the law (which had NO residual)\n"
        "% carries res_AU_PI_Q_M = data minus the law on data lags. [superseded 2026-10-20, row SP.H2b] the ported law with no residual.\n"
        "h2b_m = h2b_pi('defl_mining') - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data;\n"
        "h2b_res_qm = zeros(size(piqm));\n"
        "for t = i1qm:numel(Bq)\n"
        "    if okqm(t)\n"
        "        assert(isfinite(h2b_m(t)), 'prices ROW SP.H2b: the mining VA deflator is missing at %s, inside the law''s evaluable range', char(dbase.dates(t)));\n"
        "        h2b_res_qm(t) = h2b_m(t) - (port_pqm.au_pqm_rho*piqm(t-1) ...\n"
        "                + port_pqm.au_pqm_alpha0*(100*dpcom_f(t)   + eL(t)   - eL(t-1) + 100*eps_id(t)) ...\n"
        "                + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + eL(t-1) - eL(t-2)) ...\n"
        "                - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1)));\n"
        "        piqm(t) = h2b_m(t); pqml(t) = pqml(t-1) + piqm(t);\n"
        "    end\n"
        "end\n"
        "fprintf('prices ROW SP.H2b: mining VA price on DATA -- residual mean %+.3f sd %.3f %%/q (law history replaced)\\n', mean(h2b_res_qm(okqm)), std(h2b_res_qm(okqm)));\n")
rep(PM, "dbase.AU_P_QM_L = dseries(pqml, dbase.dates(1), 'AU_P_QM_L');\n",
        "dbase.AU_P_QM_L = dseries(pqml, dbase.dates(1), 'AU_P_QM_L');\n"
        "dbase.res_AU_PI_Q_M = dseries(h2b_res_qm, dbase.dates(1), 'res_AU_PI_Q_M');   % ROW SP.H2b: data minus the law\n")
rep(PM, "               - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1)) );   % ROW PM0 (register 1.-573)\n",
        "               - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1)) ) - h2b_res_qm(t);   % ROW PM0 (register 1.-573); ROW SP.H2b: + its residual\n")

# ---- prices.m: NON-MARKET (T13), after the AU_PI_G recursion, before the level accumulates
rep(PM, "pqg = nan(size(Bq)); pqg(g13_i0) = 0;          % the family's launch normalisation\n",
        "% ⭐ ROW SP.H2b: DATA OVERLAY -- AU_PI_G is production's pi_g, a unit-labour-cost law of NON-MARKET output, and AU_P_QG_L + AU_P_STAR_L is the\n"
        "% non-market VA price level (dAU_P_STAR_L = AU_PIBAR - piss), so AU_PI_G's history is the non-market VA deflator; res_AU_PI_G = data minus the law\n"
        "% on data lags. The government-consumption and public-investment EXPENDITURE deflators belong to the nominal layer (SP.H3).\n"
        "% [superseded 2026-10-20, row SP.H2b] the law with a zero residual.\n"
        "h2b_g = h2b_pi('defl_nonmarket'); h2b_res_g = zeros(size(pgg));\n"
        "for t = g13_i0:numel(Bq)\n"
        "    if g13_ok(t)\n"
        "        assert(isfinite(h2b_g(t)), 'prices ROW SP.H2b: the non-market VA deflator is missing at %s, inside the law''s range', char(dbase.dates(t)));\n"
        "        h2b_res_g(t) = h2b_g(t) - (pval('au_rho_pg')*pgg(t-1) + pval('au_alpha_pg')*(pwn(t) - pval('au_prod_pub')) ...\n"
        "                     + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*Bq(t));\n"
        "        pgg(t) = h2b_g(t);\n"
        "    else\n"
        "        pgg(t) = pgg(t-1);\n"
        "    end\n"
        "end\n"
        "fprintf('prices ROW SP.H2b: non-market VA price (AU_PI_G) on DATA -- residual mean %+.3f sd %.3f %%/q\\n', mean(h2b_res_g(g13_ok)), std(h2b_res_g(g13_ok)));\n"
        "pqg = nan(size(Bq)); pqg(g13_i0) = 0;          % the family's launch normalisation\n")
rep(PM, "dbase.res_AU_PI_G     = dseries(zeros(size(Bq)), dbase.dates(1), 'res_AU_PI_G');\n",
        "dbase.res_AU_PI_G     = dseries(h2b_res_g, dbase.dates(1), 'res_AU_PI_G');   % ROW SP.H2b: data minus the law\n")
rep(PM, "                 + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*Bq(t))));\n    end\n    if t > g13_i0 && g13_ok(t)\n",
        "                 + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*Bq(t)) - h2b_res_g(t)));   % ROW SP.H2b: + its residual\n    end\n    if t > g13_i0 && g13_ok(t)\n")
rep(PM, "assert(max(abs(dbase.res_AU_PI_W_NMK.data)) == 0 && max(abs(dbase.res_AU_PI_G.data)) == 0, ...\n"
        "    'prices T13 (C4): a cascade residual is not identically zero on history');\n",
        "% ROW SP.H2b: res_AU_PI_G now carries the data overlay (asserted to be exactly it); res_AU_PI_W_NMK stays identically zero.\n"
        "assert(max(abs(dbase.res_AU_PI_W_NMK.data)) == 0 && isequal(dbase.res_AU_PI_G.data, h2b_res_g), ...\n"
        "    'prices T13 (C4): res_AU_PI_W_NMK is not identically zero, or res_AU_PI_G is not the SP.H2b data overlay');\n")
rep(PM, "fprintf(fid, '  CONTROL T13-C4 (both new residuals are EXACTLY zero on history)             : PASS\\n');\n",
        "fprintf(fid, '  CONTROL T13-C4 (res_AU_PI_W_NMK EXACTLY zero; res_AU_PI_G = the SP.H2b overlay): PASS\\n');\n")

# ---- prices.mod: the mining law's new residual
rep(PD, "            - (au_pqm_alpha0 + au_pqm_alpha1 - 1 + au_pqm_rho)*(AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1));\n",
        "            - (au_pqm_alpha0 + au_pqm_alpha1 - 1 + au_pqm_rho)*(AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1))\n"
        "  // ROW SP.H2b (register §1.-926): the residual that carries the mining VA deflator's data on history; zero in simulation\n"
        "            + res_AU_PI_Q_M;\n")
rep(PD, "res_AU_PI_W_NMK\nres_AU_PI_G\n", "res_AU_PI_W_NMK\nres_AU_PI_G\nres_AU_PI_Q_M\n")

# ---- dwellings: pilot 7a and the block's rebuild, through ONE shared overlay
for rel, rho, phi in ((DD, 'rho_pdw', 'phi_w_pdw'), (DW, "pval('au_rho_pdw')", "pval('au_phi_w_pdw')")):
    loop_end = "    pl(t) = pl(t-1) + pq(t);\nend\n"
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); assert s.count(loop_end) == 1, rel
    rep(rel, loop_end, loop_end + "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, %s, %s, d0, d1, dbase);   %% ROW SP.H2b: the data overlay\n" % (rho, phi))
    rep(rel, "dbase.res_AU_PI_Q_DW = dseries(zeros(nT_d,1), dbase.dates(1), 'res_AU_PI_Q_DW');\n",
             "dbase.res_AU_PI_Q_DW = dseries(h2b_res_dw, dbase.dates(1), 'res_AU_PI_Q_DW');   % ROW SP.H2b: data minus the law\n")
NEW['blocks/h2b_dwelling_overlay.m'] = r"""function [pq, pl, res] = h2b_dwelling_overlay(pq, pl, pw, rho, phi, d0, d1, dbase)
% h2b_dwelling_overlay -- ROW SP.H2b (register §1.-926, PREREG_SP_H2b.md): the dwellings VA deflator's DATA overlay, shared by dwelling_deflator.m
% (pilot 7a) and dwelling.m (its rebuild), so control 2.3b-C2 still compares two builds with their own coefficient reads. On history
% dAU_P_STAR_L + dAU_PTREND_L = AU_PIBAR + AU_PITAR_DEV, so the dwellings VA inflation is AU_PI_Q_DW + AU_PIBAR (+ AU_PITAR_DEV, zero on history):
% AU_PI_Q_DW = 100*dlog defl_dwellings - AU_PIBAR - AU_PITAR_DEV, the level re-accumulates, res = data minus the law on data lags.
T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), ...
               'au_industry_deflators_q.csv');
k = str2double(extractBefore(T.date, 'Q'))*4 + str2double(extractAfter(T.date, 'Q')) - 1;
q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); kr = q1(1)*4 + q1(2) - 1 + (0:dbase.nobs-1)';
lv = arrayfun(@(kk) h2a_pick(T.defl_dwellings, k, kk), kr);
dat = [NaN; 100*diff(log(lv))] - dbase.AU_PIBAR.data - dbase.AU_PITAR_DEV.data;
res = zeros(size(pq));
for t = max(d0, 2):d1
    assert(isfinite(dat(t)), 'h2b_dwelling_overlay: the dwellings VA deflator (or AU_PIBAR) is missing at %s, inside the law''s range', char(dbase.dates(t)));
    res(t) = dat(t) - (rho*pq(t-1) + phi*pw(t));
    pq(t) = dat(t); pl(t) = pl(t-1) + pq(t);
end
end
"""

# ---- agriculture: a time-varying price add-factor (the IG7a pattern)
rep(SL, "px = @(f) exp((PL.(f) + PA.(f))/100);\n",
        "% ⭐ ROW SP.H2b (register §1.-926): agriculture has no price LAW; its VA price history is the SP.P1d agriculture deflator through a TIME-VARYING\n"
        "% add-factor AU_PADJ_AG on the market price (the IG7a pattern of AU_PADJ_C): 100*log defl_agriculture - its reference-year mean - AU_P_QNM_L, carried\n"
        "% flat beyond the data and held on the projection, where the farm price moves with the market price. [superseded 2026-10-20, row SP.H2b] VN_AG\n"
        "% priced at the market deflator (AU_PADJ_NM).\n"
        "h2b_T = auspac_cut(readtable(fullfile(root, '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), 'au_industry_deflators_q.csv');\n"
        "[h2b_tf, h2b_lo] = ismember(dq, h2b_T.date); h2b_ag = nan(n, 1); h2b_ag(h2b_tf) = 100*log(h2b_T.defl_agriculture(h2b_lo(h2b_tf)));\n"
        "assert(all(isfinite(h2b_ag(rw))), 'build_sector_layer ROW SP.H2b: the agriculture deflator does not cover the reference year');\n"
        "pa_ag = h2b_ag - mean(h2b_ag(rw)) - PL.NM; f1_ag = find(isfinite(pa_ag), 1); f2_ag = find(isfinite(pa_ag), 1, 'last');\n"
        "assert(~isempty(f1_ag) && f2_ag - f1_ag > auspac_min_obs(100), 'build_sector_layer ROW SP.H2b: the agriculture deflator and the market price overlap in too few quarters');\n"
        "pa_ag(1:f1_ag-1) = pa_ag(f1_ag); pa_ag(f2_ag+1:end) = pa_ag(f2_ag);\n"
        "PL.AG = PL.NM; PA.AG = pa_ag; dbase.AU_PADJ_AG = dseries(pa_ag, d0, 'AU_PADJ_AG');\n"
        "fprintf('build_sector_layer ROW SP.H2b: AU_PADJ_AG time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\\n', char(dq(f1_ag)), char(dq(f2_ag)), min(pa_ag), max(pa_ag), pa_ag(end));\n"
        "px = @(f) exp((PL.(f) + PA.(f))/100);\n")
rep(SL, "QDW.*px('DW'), QAG.*px('NM')];", "QDW.*px('DW'), QAG.*px('AG')];")
rep(SL, "fprintf('  ⚠ DISCLOSED: the model-law mining and export price LEVELS run far ahead of any plausible data history (AU_P_QM_L %+.0f, AU_P_X_L %+.0f log points since 1993), so nominal shares are anchored at the REFERENCE YEAR and are not a historical record before it.\\n', dbase.AU_P_QM_L.data(iL), dbase.AU_P_X_L.data(iL));",
        "fprintf('  (ROW SP.H2b) the export (SP.H2a) and mining, dwellings, non-market and farm (SP.H2b) VA price histories are DATA; business investment and imports still run their laws (register §1.-918), and the government expenditure prices are the non-market VA price (SP.H3). [superseded 2026-10-20] the model-law mining and export price LEVELS ran far ahead of the data. AU_P_QM_L %+.0f, AU_P_X_L %+.0f log points since 1993.\\n', dbase.AU_P_QM_L.data(iL), dbase.AU_P_X_L.data(iL));")
rep(IM, "AU_VN_AG = AU_Q_AG*exp((AU_P_QNM_L + AU_PADJ_NM)/100);   // farm nominal VA at the MARKET sector's deflator -- agriculture has no deflator of its own, as in production (disclosed)\n",
        "AU_VN_AG = AU_Q_AG*exp((AU_P_QNM_L + AU_PADJ_AG)/100);   // ROW SP.H2b: farm nominal VA at the market price plus a time-varying add-factor = the farm deflator on history, held on the projection\n")
rep(IX, "\tAU_PADJ_DW\n", "\tAU_PADJ_DW\n\tAU_PADJ_AG\n")

if DRY: print('apply_SP_H2b: DRY -- all anchors found once; %s; new %s' % (', '.join(sorted(E)), ', '.join(NEW))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2b: edited', root / rel)
for rel, s in NEW.items():
    assert not (root / rel).exists(), rel; (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2b: created', root / rel)
